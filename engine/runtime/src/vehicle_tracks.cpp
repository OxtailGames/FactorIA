// Tracked vehicles (docs/VEHICLES.md, "Tracked vehicles"): the wheeled family drives the Vehicle as ever (inputs, engine,
// gearbox, suspension, one constraint per wheel) and this family, which runs after it, turns the wheels of each side
// into a track: they spin as one, they do not steer, the side friction drops while turning and a differential between
// the two sides holds the difference of speeds the steering asks for. The same file makes the track that is drawn. The
// pure formulas are in fa/scene/tracks.h.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <span>
#include <utility>
#include <vector>

#include "fa/physics/physics.h"
#include "fa/runtime/vehicle.h"
#include "fa/scene/components.h"
#include "fa/scene/ground_fx.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/tracks.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/vehicle_math.h"

namespace fa {
namespace {

constexpr float kMiddle = 0.05f;     // m from the middle across under which a wheel is under neither track
constexpr float kPedal = 0.01f;      // a pedal or the stick under this is not pressed
constexpr float kStanding = 0.5f;    // m/s under which `hold` brakes
constexpr float kPivotHold = 3.0f;   // 1/s: how fast a drift while pivoting dies
constexpr float kPivotMost = 0.2f;   // of its weight: the most the pivot holds with
constexpr float kGoing = 1.0f;       // m/s from which `brake` steering brakes a side instead of pivoting
constexpr float kBrakeSteer = 0.5f;  // of the weight, what `brake` steering puts on the inner side at full lock
constexpr int kMaxLinks = 400;       // of one track

float finite_or_zero(float v) { return std::isfinite(v) ? v : 0.0f; }

// The wheels of one side among the constraints of a vehicle.
struct Side {
    WheelConstraint* lead = nullptr;
    float x = 0.0f, radius = 0.0f;  // sums
    int count = 0;
};

// Returns whether the vehicle is turning on the spot.
bool drive_tracks(const World& world, const Tracks& tracks, const Vehicle& v, std::span<WheelConstraint> wheels) {
    const Entity chassis = wheels.front().chassis;
    const RigidBody3D* body = world.get<RigidBody3D>(chassis);
    const float mass = body && std::isfinite(body->mass) ? std::max(body->mass, 0.001f) : 1.0f;
    const float steer = clamp(finite_or_zero(v.steerInput), -1.0f, 1.0f);
    const float speed = finite_or_zero(v.speed);
    const float grip = std::max(finite_or_zero(track_side_grip(tracks.lateralGrip, tracks.turnGrip, steer)), 0.0f);

    float middle = 0.0f;
    for (const WheelConstraint& c : wheels) middle += c.anchor.x / static_cast<float>(wheels.size());
    std::array<Side, 2> sides;  // left, right
    float drive = 0.0f, radius = 0.0f;
    for (WheelConstraint& c : wheels) {
        c.forward = {0.0f, 0.0f, -1.0f};
        c.lockPartner = kNullEntity;
        c.lockTorque = 0.0f;
        c.lockSum = false;
        c.antiLockSlip = c.tractionSlip = 0.0f;
        drive += c.driveTorque;
        c.driveTorque = 0.0f;
        radius += c.radius / static_cast<float>(wheels.size());
        const float across = c.anchor.x - middle;
        if (!(std::fabs(across) > kMiddle)) continue;
        Side& s = sides[across > 0.0f ? 1 : 0];
        if (!s.lead) s.lead = &c;
        s.x += c.anchor.x;
        s.radius += c.radius;
        ++s.count;
        c.spinPartner = s.lead->wheel;
        for (Vec2& p : c.tyre.lateral) p.y *= grip;
    }
    const int present = (sides[0].lead ? 1 : 0) + (sides[1].lead ? 1 : 0);
    // Turning on the spot: the idling engine does not push, and the tracks run against each other at one speed.
    const bool pivot =
        std::fabs(steer) >= kPedal && v.throttle < kPedal && v.brake < kPedal && std::fabs(speed) < kGoing;
    if (pivot) drive = 0.0f;
    for (const Side& s : sides)
        if (s.lead) s.lead->driveTorque = drive / static_cast<float>(present);
    if (present < 2) return false;

    const float weight = mass * kVehicleGravity * radius;  // Nm: the weight at the radius of a wheel
    const bool steering = std::fabs(steer) >= kPedal;
    if (tracks.steering == TrackSteering::Brake && steering && std::fabs(speed) >= kGoing) {
        // The side that has to turn slower: the right one to yaw right going forwards, the left one in reverse.
        const Side& inner = sides[(steer > 0.0f) == (speed >= 0.0f) ? 1 : 0];
        inner.lead->brakeTorque += std::fabs(steer) * weight * kBrakeSteer;
    } else {
        const float width =
            sides[1].x / static_cast<float>(sides[1].count) - sides[0].x / static_cast<float>(sides[0].count);
        const float wheel = (sides[0].radius + sides[1].radius) / static_cast<float>(sides[0].count + sides[1].count);
        const float most = finite_or_zero(tracks.steerTorque);
        sides[0].lead->lockPartner = sides[1].lead->wheel;
        sides[0].lead->lockTorque = most > 0.0f ? most : weight;
        sides[0].lead->lockSpeed =
            track_wheel_difference(track_yaw_rate(steer, tracks.turnRate, std::fabs(speed)), width, wheel);
        if (pivot) {
            // The lock above holds the difference of the two speeds; this one holds their sum at nothing, or the
            // vehicle walks off while it turns.
            sides[1].lead->lockPartner = sides[0].lead->wheel;
            sides[1].lead->lockTorque = sides[0].lead->lockTorque;
            sides[1].lead->lockSum = true;
        }
    }
    if (tracks.hold && !steering && v.throttle < kPedal && v.brake < kPedal && std::fabs(speed) < kStanding)
        for (const Side& s : sides) s.lead->brakeTorque += weight;
    return pivot;
}

// Turning on the spot every link slides, and sliding friction does not resist a small drift of the whole vehicle (it
// is as strong one way as the other): this takes the drift away, so the pivot stays where it is.
void hold_pivot(const VehicleContext& context, Entity e, std::span<const WheelConstraint> wheels) {
    const World& read = context.world;
    const RigidBody3D* body = read.get<RigidBody3D>(e);
    if (!body || !std::isfinite(body->mass)) return;
    const bool grounded = std::any_of(wheels.begin(), wheels.end(), [&](const WheelConstraint& c) {
        const Wheel* w = read.get<Wheel>(c.wheel);
        return w && w->grounded;
    });
    if (!grounded) return;
    const Vec3 up = normalize(read.world_matrix(e).transform_dir({0.0f, 1.0f, 0.0f}));
    Vec3 push = (body->velocity - up * dot(body->velocity, up)) * (-kPivotHold);
    const float most = kPivotMost * kVehicleGravity, asked = length(push);
    if (!std::isfinite(asked)) return;
    if (asked > most) push = push * (most / asked);
    context.physics.apply_force(context.world, e, push * std::max(body->mass, 0.001f));
}

// ---- the track that is drawn ---------------------------------------------------------------------------------------------

// A wheel under a track as it is drawn: metres in the vehicle's axes.
struct DrawnWheel {
    TrackWheel shape;
    float x = 0.0f, width = 0.0f, omega = 0.0f;
    std::uint64_t id = 0;
};

// The band of a track with a texture: one surface round the outline, `u` counting links so that it runs.
void build_band(World& world, TrackBelt& belt, const std::vector<Vec2>& outline, const Tracks& tracks, float x,
                float width, float pitch, Vec3 scale) {
    MeshInput in;
    float run = 0.0f;
    for (std::size_t i = 0; i <= outline.size(); ++i) {
        const Vec2 at = outline[i % outline.size()];
        if (i > 0) run += length(at - outline[i - 1]);
        const float u = (run - belt.travel) / pitch;
        for (int edge = 0; edge < 2; ++edge) {
            in.positions.insert(in.positions.end(),
                                {(x + (edge ? 0.5f : -0.5f) * width) / scale.x, at.y / scale.y, -at.x / scale.z});
            in.uvs.insert(in.uvs.end(), {u, static_cast<float>(edge)});
        }
        if (i == 0) continue;
        const auto b = static_cast<std::uint32_t>(2 * i);
        in.indices.insert(in.indices.end(), {b - 2, b - 1, b + 1, b - 2, b + 1, b});
    }
    in.hasIndices = true;
    MeshSubmesh sm;
    sm.material.texture = tracks.texture;
    sm.material.doubleSided = true;
    sm.material.metallic = 0.0f;
    sm.material.roughness = 0.9f;
    sm.count = kSubmeshToEnd;
    in.submeshes.push_back(std::move(sm));
    std::vector<float> laid = in.positions;
    laid.insert(laid.end(), in.uvs.begin(), in.uvs.end());
    const auto close = [](float a, float b) { return std::fabs(a - b) < 1e-4f; };
    if (!belt.mesh.empty() && belt.laidTexture == tracks.texture &&
        std::equal(laid.begin(), laid.end(), belt.laid.begin(), belt.laid.end(), close))
        return;
    belt.laid = std::move(laid);
    belt.laidTexture = tracks.texture;
    if (belt.mesh.empty()) {
        if (auto id = world.meshes().create_hidden(in)) belt.mesh = *id;
    } else {
        (void)world.meshes().update(belt.mesh, in);
    }
}

// The links of a track: where each one is, in the vehicle entity's space (+Y out of the track, +X to its right).
void place_links(TrackBelt& belt, const std::vector<Vec2>& outline, int count, float pitch, float x, Vec3 size,
                 Vec3 scale) {
    belt.links.resize(static_cast<std::size_t>(count));
    for (int i = 0; i < count; ++i) {
        const TrackPoint p = track_point(outline, static_cast<float>(i) * pitch + belt.travel);
        const Vec2 d = p.direction;  // (along, up)
        const std::array<Vec3, 4> columns{Vec3{size.x, 0.0f, 0.0f}, Vec3{0.0f, d.x, d.y} * size.y,
                                          Vec3{0.0f, -d.y, d.x} * size.z, Vec3{x, p.at.y, -p.at.x}};
        Mat4& m = belt.links[static_cast<std::size_t>(i)];
        for (int c = 0; c < 4; ++c) {
            const Vec3 v = columns[static_cast<std::size_t>(c)];
            m.at(c, 0) = v.x / scale.x;
            m.at(c, 1) = v.y / scale.y;
            m.at(c, 2) = v.z / scale.z;
        }
    }
}

void drop_belt_mesh(World& world, TrackBelt& belt) {
    if (!belt.mesh.empty()) (void)world.meshes().destroy(belt.mesh);
    belt.mesh.clear();
}

// Lays one side's track over `wheels` (rear to front).
void lay_track(World& world, TrackBelt& belt, const Tracks& tracks, const std::vector<DrawnWheel>& wheels, Vec3 scale,
               float dt) {
    std::vector<TrackWheel> shapes;
    float x = 0.0f, wide = 0.0f, speed = 0.0f;
    const auto count = static_cast<float>(wheels.size());
    for (const DrawnWheel& w : wheels) {
        shapes.push_back(w.shape);
        x += w.x / count;
        wide += w.width / count;
        speed += w.omega * w.shape.radius / count;
    }
    const float thickness = std::max(finite_or_zero(tracks.thickness), 0.005f);
    const float width = tracks.width > 0.0f ? tracks.width : std::max(wide, 0.05f);
    const std::vector<Vec2> outline = track_outline(shapes, thickness);
    const float total = track_length(outline);
    const float wanted = total / std::max(finite_or_zero(tracks.linkLength), 0.02f);
    if (!(wanted > 0.0f) || !std::isfinite(wanted)) return;
    // The number of links keeps through the small changes of length the suspension makes, so none pops in and out.
    int links = static_cast<int>(belt.links.size());
    if (links == 0 || std::fabs(wanted - static_cast<float>(links)) > 0.75f)
        links = static_cast<int>(clamp(std::round(wanted), 3.0f, static_cast<float>(kMaxLinks)));
    const float pitch = total / static_cast<float>(links);
    belt.travel = std::fmod(belt.travel + speed * dt, pitch);
    if (!std::isfinite(belt.travel)) belt.travel = 0.0f;
    if (belt.travel < 0.0f) belt.travel += pitch;

    belt.look.color = tracks.color;
    belt.linkMesh.clear();
    if (!tracks.linkMesh.empty()) {
        belt.linkMesh = tracks.linkMesh;
        belt.look.color = {1.0f, 1.0f, 1.0f, 1.0f};
        drop_belt_mesh(world, belt);
        place_links(belt, outline, links, pitch, x, {1.0f, 1.0f, 1.0f}, scale);
    } else if (tracks.texture.empty()) {
        belt.linkMesh = "cube";
        drop_belt_mesh(world, belt);
        place_links(belt, outline, links, pitch, x, {width, thickness, pitch * 0.85f}, scale);
    } else {
        belt.look.color = {1.0f, 1.0f, 1.0f, 1.0f};
        belt.links.assign(static_cast<std::size_t>(links), Mat4{});  // only their number is kept
        build_band(world, belt, outline, tracks, x, width, pitch, scale);
    }
}

// Makes the belts of the step: one for each side of each tracked vehicle with `draw`, and none of the others.
void draw_tracks(const VehicleContext& context) {
    World& world = context.world;
    const World& read = world;
    GroundFx& fx = world.ground_fx();
    std::vector<std::unique_ptr<TrackBelt>> kept;
    const auto wheels = context.wheels;
    for (std::size_t first = 0, last = 0; first < wheels.size(); first = last) {
        const Entity e = wheels[first].chassis;
        for (last = first + 1; last < wheels.size() && wheels[last].chassis == e;) ++last;
        if (!read.alive(e)) continue;
        const Tracks* tracks = read.get<Tracks>(e);
        const Vehicle* v = read.get<Vehicle>(e);
        if (!tracks || !tracks->draw || !v || v->kind != VehicleKind::Wheeled) continue;
        const Mat4 at = read.world_matrix(e);
        const Vec3 origin = at.transform_point({});
        const Vec3 scale{std::max(length(at.transform_point({1, 0, 0}) - origin), 1e-3f),
                         std::max(length(at.transform_point({0, 1, 0}) - origin), 1e-3f),
                         std::max(length(at.transform_point({0, 0, 1}) - origin), 1e-3f)};
        float middle = 0.0f;
        for (std::size_t i = first; i < last; ++i) middle += wheels[i].anchor.x / static_cast<float>(last - first);
        std::array<std::vector<DrawnWheel>, 2> sides;
        for (std::size_t i = first; i < last; ++i) {
            const WheelConstraint& c = wheels[i];
            const float across = c.anchor.x - middle;
            const Wheel* w = read.alive(c.wheel) ? read.get<Wheel>(c.wheel) : nullptr;
            if (!w || !(std::fabs(across) > kMiddle)) continue;
            DrawnWheel d;
            d.shape = {-c.anchor.z, c.anchor.y - c.restLength + finite_or_zero(w->compression), c.radius};
            d.x = c.anchor.x;
            d.width = std::max(finite_or_zero(w->width), 0.0f) * scale.x;
            d.omega = finite_or_zero(w->angularSpeed);
            d.id = c.wheel.bits();
            sides[across > 0.0f ? 1 : 0].push_back(d);
        }
        for (std::int32_t side = 0; side < 2; ++side) {
            std::vector<DrawnWheel>& on = sides[static_cast<std::size_t>(side)];
            if (on.empty()) continue;
            std::sort(on.begin(), on.end(), [](const DrawnWheel& a, const DrawnWheel& b) {
                return a.shape.along != b.shape.along ? a.shape.along < b.shape.along : a.id < b.id;
            });
            std::unique_ptr<TrackBelt> belt;
            for (auto& old : fx.belts)
                if (old && old->owner == e && old->side == side) belt = std::move(old);
            const bool fresh = !belt;
            if (fresh) {
                belt = std::make_unique<TrackBelt>();
                belt->owner = e;
                belt->side = side;
            }
            // A teleport (vehicle.set) is not motion: no motion vectors from the old place.
            const std::uint32_t teleports = read.teleport_count(e);
            belt->before = fresh || belt->teleports != teleports ? at : belt->now;
            belt->teleports = teleports;
            belt->now = at;
            lay_track(world, *belt, *tracks, on, scale, context.dt);
            kept.push_back(std::move(belt));
        }
    }
    for (auto& old : fx.belts)
        if (old) drop_belt_mesh(world, *old);
    fx.belts = std::move(kept);
}

class TrackedFamily final : public VehicleFamily {
public:
    void before_step(const VehicleContext& context, std::vector<WheelConstraint>& wheels) override {
        const World& read = context.world;
        for (std::size_t first = 0, last = 0; first < wheels.size(); first = last) {
            const Entity e = wheels[first].chassis;
            for (last = first + 1; last < wheels.size() && wheels[last].chassis == e;) ++last;
            const Tracks* tracks = read.get<Tracks>(e);
            const Vehicle* v = read.get<Vehicle>(e);
            if (!tracks || !v || v->kind != VehicleKind::Wheeled) continue;
            const auto own = std::span(wheels).subspan(first, last - first);
            if (drive_tracks(read, *tracks, *v, own)) hold_pivot(context, e, own);
            if (v->steerAssistActive) context.world.get<Vehicle>(e)->steerAssistActive = false;
        }
    }

    void after_step(const VehicleContext& context) override {
        if (context.drawn) draw_tracks(context);
    }

    bool describe(const World& world, const Physics&, Entity e, Json& out) const override {
        const Tracks* tracks = world.get<Tracks>(e);
        const Vehicle* v = world.get<Vehicle>(e);
        if (!tracks || !v || v->kind != VehicleKind::Wheeled) return false;
        std::vector<Entity> open{e};
        std::vector<std::pair<float, float>> wheels;  // across, rad/s
        const Mat4 frame = world.world_matrix(e);
        const Vec3 origin = world.world_position(e);
        const Vec3 right = normalize(frame.transform_dir({1.0f, 0.0f, 0.0f}));
        float middle = 0.0f;
        for (std::size_t i = 0; i < open.size(); ++i)
            for (const Entity child : world.children(open[i])) {
                if (world.get<Vehicle>(child)) continue;
                open.push_back(child);
                if (const Wheel* w = world.get<Wheel>(child))
                    wheels.emplace_back(dot(world.world_position(child) - origin, right), w->angularSpeed);
            }
        for (const auto& w : wheels) middle += w.first / static_cast<float>(wheels.size());
        std::array<float, 2> speed{};
        std::array<int, 2> count{};
        for (const auto& w : wheels) {
            if (!(std::fabs(w.first - middle) > kMiddle)) continue;
            const std::size_t side = w.first > middle ? 1 : 0;
            speed[side] += finite_or_zero(w.second);
            ++count[side];
        }
        const auto mean = [&](std::size_t i) {
            return count[i] ? std::round(static_cast<double>(speed[i]) / count[i] * 1000.0) / 1000.0 : 0.0;
        };
        out["kind"] = "tracked";
        out["tracks"] = {
            {"leftWheels", count[0]}, {"rightWheels", count[1]}, {"leftSpeed", mean(0)}, {"rightSpeed", mean(1)}};
        return true;
    }
};

}  // namespace

std::unique_ptr<VehicleFamily> make_tracked_vehicle_family() { return std::make_unique<TrackedFamily>(); }

}  // namespace fa
