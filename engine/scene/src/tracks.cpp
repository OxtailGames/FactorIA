#include "fa/scene/tracks.h"

#include <algorithm>
#include <cmath>

#include "fa/core/det_math.h"
#include "fa/scene/components.h"

namespace fa {

namespace {

constexpr float kTurnPull = 5.0f;  // m/s^2 sideways: what a turn at speed is held to
constexpr int kArc = 8;            // segments of the half turn round an end wheel

float finite(float v) { return std::isfinite(v) ? v : 0.0f; }

}  // namespace

float track_yaw_rate(float steer, float turnRate, float speed) {
    const float rate = clamp(finite(steer), -1.0f, 1.0f) * std::max(finite(turnRate), 0.0f) * kDegToRad;
    const float most = kTurnPull / std::max(std::fabs(finite(speed)), 1.0f);
    return clamp(rate, -most, most);
}

float track_wheel_difference(float yawRate, float width, float radius) {
    if (!(radius > 1e-3f)) return 0.0f;
    return finite(yawRate * std::max(finite(width), 0.0f) / radius);
}

float track_side_grip(float lateralGrip, float turnGrip, float steer) {
    const float turning = std::min(std::fabs(finite(steer)), 1.0f);
    return std::max(finite(lateralGrip), 0.0f) * (1.0f + (clamp(finite(turnGrip), 0.0f, 1.0f) - 1.0f) * turning);
}

std::vector<Vec2> track_outline(std::span<const TrackWheel> wheels, float thickness) {
    std::vector<Vec2> out;
    if (wheels.empty()) return out;
    const float half = 0.5f * std::max(finite(thickness), 0.0f);
    const TrackWheel &rear = wheels.front(), &front = wheels.back();
    // Half a turn clockwise round `w` from the angle `from` (degrees), without its first point.
    auto arc = [&](const TrackWheel& w, float from, int count) {
        for (int i = 1; i <= count; ++i) {
            float s = 0.0f, c = 1.0f;
            det::sin_cos((from - 180.0f * static_cast<float>(i) / kArc) * kDegToRad, s, c);
            out.push_back({w.along + (w.radius + half) * c, w.up + (w.radius + half) * s});
        }
    };
    out.push_back({rear.along, rear.up + rear.radius + half});
    out.push_back({front.along, front.up + front.radius + half});
    arc(front, 90.0f, kArc);
    for (std::size_t i = wheels.size() - 1; i-- > 0;)
        out.push_back({wheels[i].along, wheels[i].up - wheels[i].radius - half});
    arc(rear, -90.0f, kArc - 1);  // the last point would be the first one again
    return out;
}

float track_length(std::span<const Vec2> outline) {
    float total = 0.0f;
    for (std::size_t i = 0; i < outline.size(); ++i) total += length(outline[(i + 1) % outline.size()] - outline[i]);
    return total;
}

TrackPoint track_point(std::span<const Vec2> outline, float distance) {
    TrackPoint out;
    const float total = track_length(outline);
    if (outline.empty()) return out;
    out.at = outline.front();
    if (!(total > 1e-6f)) return out;
    float left = std::fmod(finite(distance), total);
    if (left < 0.0f) left += total;
    for (std::size_t i = 0; i < outline.size(); ++i) {
        const Vec2 a = outline[i], step = outline[(i + 1) % outline.size()] - a;
        const float len = length(step);
        if (!(len > 1e-6f)) continue;
        out.direction = step * (1.0f / len);
        out.at = a + out.direction * std::min(left, len);
        if (left <= len) return out;
        left -= len;
    }
    return out;
}

void track_scene_problems(std::vector<VehicleSceneProblem>& out, const World& world) {
    for (Entity e : world.entities()) {
        if (!world.get<Tracks>(e)) continue;
        const Vehicle* v = world.get<Vehicle>(e);
        if (!v || v->kind != VehicleKind::Wheeled) {
            out.push_back({false, world.id_of(e), "Tracks does nothing without a wheeled Vehicle on the same entity",
                           "Put it on the entity with the Vehicle (kind \"wheeled\") and its Wheel children."});
            continue;
        }
        int left = 0, right = 0;
        std::vector<Entity> open{e};
        std::vector<float> across;
        const Mat4 frame = world.world_matrix(e);
        const Vec3 origin = world.world_position(e);
        const Vec3 x = normalize(frame.transform_dir({1.0f, 0.0f, 0.0f}));
        for (std::size_t i = 0; i < open.size(); ++i)
            for (Entity child : world.children(open[i])) {
                if (world.get<Vehicle>(child)) continue;
                open.push_back(child);
                if (world.get<Wheel>(child)) across.push_back(dot(world.world_position(child) - origin, x));
            }
        float middle = 0.0f;
        for (float a : across) middle += a / static_cast<float>(across.size());
        for (float a : across) (a < middle - 0.05f ? left : right) += 1;
        if (!across.empty() && (left == 0 || right == 0))
            out.push_back({false, world.id_of(e), "Tracks needs Wheel children on both sides",
                           "Place wheels to the left (x < 0) and to the right (x > 0) of the body."});
    }
}

void register_track_components(TypeRegistry& r, FeatureSet fs) {
    if (!feature_on(fs, Feature::Physics3D)) return;
    r.add<Tracks>(
         "Tracks",
         "Makes the Vehicle on this entity a tracked one (a tank, an excavator): the Wheel children of each side turn "
         "as one under a track, none of them steers, and the vehicle turns by the difference of the two speeds, on the "
         "spot too. Engine, gearbox, suspension and brakes are those of Vehicle and Wheel; differentials, "
         "Wheel.steered "
         "and the stability, traction and ABS aids do not apply. docs/VEHICLES.md, \"Tracked vehicles\".",
         "3D")
        .enum_field("steering", &Tracks::steering, {"difference", "brake"},
                    "`difference`: one side is driven faster than the other, so it pivots standing still. `brake`: "
                    "going, the inner side is braked; standing still it pivots all the same.")
        .field("turnRate", &Tracks::turnRate,
               "Degrees a second it yaws at full Vehicle.steer; at speed less, so that the turn pulls at most 5 m/s^2.")
        .range(0, 360)
        .field("steerTorque", &Tracks::steerTorque,
               "The most torque, Nm, the steering moves from one side to the other. 0 = the weight times the radius of "
               "a wheel.")
        .range(0, 100000000)
        .field(
            "lateralGrip", &Tracks::lateralGrip,
            "Factor on the sideways grip of the wheels' tyres while going straight: how hard it is to push sideways.")
        .range(0, 10)
        .field("turnGrip", &Tracks::turnGrip,
               "Share of lateralGrip left at full steer: the tracks scrub sideways. Lower turns more freely.")
        .range(0, 1)
        .field("hold", &Tracks::hold,
               "true: standing with no pedal and no steer it brakes itself, so it stays parked on a slope.")
        .field(
            "draw", &Tracks::draw,
            "Draw a track over the wheels of each side while the game runs. It follows the suspension and runs at the "
            "wheels' speed; it is not saved and no entity.")
        .field("width", &Tracks::width, "Width of the drawn track, m. 0 = that of the wheels.")
        .range(0, 20)
        .field("linkLength", &Tracks::linkLength, "Length of one link, m: how often the pattern repeats.")
        .range(0.02f, 10)
        .field("thickness", &Tracks::thickness, "Thickness of the drawn track, m.")
        .range(0, 2)
        .field("color", &Tracks::color, "Colour of the drawn links (a texture band or a linkMesh keeps its own).")
        .asset_field("texture", &Tracks::texture, "texture",
                     "A band with this texture, repeating once a link along it, instead of separate links.")
        .asset_field("linkMesh", &Tracks::linkMesh, "mesh",
                     "One link, drawn once every linkLength: .glb/.gltf or a built-in shape, in metres, its +Y out of "
                     "the track and its Z along it. Empty = links made by the engine.");
}

}  // namespace fa
