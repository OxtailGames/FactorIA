// Trailers (docs/VEHICLES.md, "Trailers"): a Vehicle with no engine takes the pedals of the vehicle its joint leads
// to, and vehicle.hitch / vehicle.unhitch couple and uncouple in play. The joints say who pulls whom: there is no
// link field. What outlives a step (the joint, its anchor, Vehicle.couplingGap) is in the components.
#include <algorithm>
#include <cmath>
#include <format>
#include <map>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/physics/physics.h"
#include "fa/runtime/vehicle.h"
#include "fa/scene/components.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/vehicle_math.h"

namespace fa {
namespace {

constexpr float kReelSpeed = 0.25f;  // m/s: how fast a fresh coupling point slides onto its hitch
constexpr float kClaim = 1.5f;       // m: a coupling this close to a hitch point occupies it
constexpr float kTurnSlack = 1.0f;   // degrees a trailer may be past a limit of its joint and still couple

bool engineless(const Vehicle& v) { return !(v.torqueCurve.is_array() && !v.torqueCurve.empty()); }

// The vehicle that `e` is jointed to by its own Joint3D, or null.
Entity coupled_to(const World& world, Entity e) {
    const Joint3D* j = world.get<Joint3D>(e);
    if (!j || j->broken || j->connected.is_null() || j->connected == e) return kNullEntity;
    if (!world.alive(j->connected) || !world.get<Vehicle>(j->connected)) return kNullEntity;
    return j->connected;
}

// The vehicles of the scene sorted by id, and who is jointed to whom.
struct Links {
    std::vector<Entity> vehicles;
    std::map<std::uint64_t, std::vector<Entity>> joined;

    explicit Links(const World& world) {
        std::vector<std::pair<std::string, Entity>> all;
        for (const Entity e : world.entities_with<Vehicle>())
            if (world.active_in_hierarchy(e) && !world.pending_destroy(e)) all.emplace_back(world.id_of(e), e);
        std::sort(all.begin(), all.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
        for (const auto& [id, e] : all) vehicles.push_back(e);
        for (const Entity e : vehicles) {
            const Entity other = coupled_to(world, e);
            if (other.is_null()) continue;
            joined[e.bits()].push_back(other);
            joined[other.bits()].push_back(e);
        }
    }
    const std::vector<Entity>& of(Entity e) const {
        static const std::vector<Entity> none;
        const auto it = joined.find(e.bits());
        return it != joined.end() ? it->second : none;
    }
    // `e` and everything coupled to it, however far.
    std::vector<Entity> group(Entity e) const {
        std::vector<Entity> out{e};
        std::set<std::uint64_t> seen{e.bits()};
        for (std::size_t i = 0; i < out.size(); ++i)
            for (const Entity n : of(out[i]))
                if (seen.insert(n.bits()).second) out.push_back(n);
        return out;
    }
};

// The vehicle with an engine whose pedals each engine-less one takes: the nearest along the joints.
std::map<std::uint64_t, Entity> leaders(const World& world, const Links& links) {
    std::map<std::uint64_t, Entity> out;
    std::vector<std::pair<Entity, Entity>> open;  // (vehicle, its leader)
    for (const Entity e : links.vehicles)
        if (!engineless(*world.get<Vehicle>(e))) open.emplace_back(e, e);
    for (std::size_t i = 0; i < open.size(); ++i) {
        const auto [at, lead] = open[i];
        for (const Entity n : links.of(at)) {
            const Vehicle* v = world.get<Vehicle>(n);
            if (!v || !engineless(*v) || !out.emplace(n.bits(), lead).second) continue;
            open.emplace_back(n, lead);
        }
    }
    return out;
}

// The entities below `vehicle` (not below another vehicle) with this name or the tag "vehicle:<name>".
std::vector<Entity> points_of(const World& world, Entity vehicle, const char* name) {
    std::vector<Entity> out, open{vehicle};
    const std::string tag = std::string("vehicle:") + name;
    for (std::size_t i = 0; i < open.size(); ++i)
        for (const Entity child : world.children(open[i])) {
            if (world.get<Vehicle>(child)) continue;
            if (world.info(child).name == name || world.has_tag(child, tag)) out.push_back(child);
            open.push_back(child);
        }
    return out;
}

Vec3 point_of(const World& world, Entity e) { return world.world_matrix(e).translation(); }

// Where the two points of a live coupling are held together, world.
Vec3 joint_point(const World& world, Entity holder, const Joint3D& j) {
    return j.autoAnchor ? world.world_matrix(holder).transform_point(j.anchor)
                        : world.world_matrix(j.connected).transform_point(j.connectedAnchor);
}

// The hitch points a coupling already sits on, the one of `except` aside. A disabled trailer keeps its place.
std::set<std::uint64_t> taken_hitches(const World& world, Entity except = kNullEntity) {
    std::set<std::uint64_t> out;
    for (const Entity e : world.entities_with<Vehicle>()) {
        if (e == except || world.pending_destroy(e)) continue;
        const Entity other = coupled_to(world, e);
        if (other.is_null()) continue;
        const Vec3 at = joint_point(world, e, *world.get<Joint3D>(e));
        Entity best = kNullEntity;
        float distance = kClaim;
        for (const Entity side : {other, e})
            for (const Entity h : points_of(world, side, "hitch")) {
                const float d = length(point_of(world, h) - at);
                if (d <= distance) best = h, distance = d;
            }
        if (!best.is_null()) out.insert(best.bits());
    }
    return out;
}

// A vehicle's coupling point: the anchor of its ball or sixDof joint, or the child named `coupling`.
bool coupling_of(const World& world, Entity e, Vec3& at) {
    if (const Joint3D* j = world.get<Joint3D>(e)) {
        if (j->type != JointType3D::Ball && j->type != JointType3D::SixDof) return false;
        at = world.world_matrix(e).transform_point(j->anchor);
        return true;
    }
    const std::vector<Entity> children = points_of(world, e, "coupling");
    if (children.empty()) return false;
    at = point_of(world, children.front());
    return true;
}

bool free_coupling(const World& world, Entity e) {
    const Joint3D* j = world.get<Joint3D>(e);
    return !j || j->broken || j->connected.is_null() || !world.alive(j->connected);
}

// The joint a child named `coupling` gets: yaw up to a right angle, a little pitch and roll.
Joint3D default_coupling() {
    Joint3D j;
    j.type = JointType3D::Ball;
    j.axis = {0, 0, -1};
    j.swingAxis = {0, 1, 0};
    j.swingLimit = 90.0f;
    j.swingLimit2 = 25.0f;
    j.twistLowerLimit = -15.0f;
    j.twistUpperLimit = 15.0f;
    return j;
}

// How many degrees `trailer` is turned from `tractor` past what `j` allows (0 within its limits).
float past_limits(const World& world, Entity trailer, Entity tractor, const Joint3D& j) {
    const Mat4 a = world.world_matrix(trailer), b = world.world_matrix(tractor);
    const Vec3 bx = normalize(b.transform_dir({1, 0, 0})), by = normalize(b.transform_dir({0, 1, 0})),
               bz = normalize(b.transform_dir({0, 0, 1}));
    // A direction of the trailer, in the tractor's frame.
    const auto turned = [&](Vec3 v) {
        const Vec3 w = normalize(a.transform_dir(v));
        return Vec3{dot(bx, w), dot(by, w), dot(bz, w)};
    };
    Vec3 axis = normalize(j.axis);
    if (!(length_sq(axis) >= 0.5f)) axis = {0, 0, 1};
    Vec3 side = j.swingAxis - axis * dot(j.swingAxis, axis);
    if (!(length_sq(side) > 1e-8f)) side = cross(axis, std::fabs(axis.y) < 0.6f ? Vec3{0, 1, 0} : Vec3{1, 0, 0});
    side = normalize(side);
    const Vec3 third = cross(axis, side);
    const Vec3 axisNow = turned(axis);
    const Vec3 hinge = cross(axis, axisNow);
    const float sine = length(hinge);
    const float swing = degrees(det::atan2(sine, dot(axis, axisNow)));
    const Vec3 about = sine > 1e-5f ? hinge * (1.0f / sine) : side;
    // The twist: what is left once the swing is taken back.
    const Quat back = Quat::axis_angle_deg(about, -swing);
    const Vec3 sideNow = back.rotate(turned(side));
    const float twist = degrees(det::atan2(dot(cross(side, sideNow), axis), dot(side, sideNow)));

    float over = 0.0f;
    if (j.type == JointType3D::Ball) {
        const float l1 = std::max(j.swingLimit, 0.0f);
        const float l2 = j.swingLimit2 > 0.0f ? j.swingLimit2 : l1;
        const float r1 = dot(about, side) / std::max(l1, 0.01f), r2 = dot(about, third) / std::max(l2, 0.01f);
        const float sum = r1 * r1 + r2 * r2;
        if ((l1 < 180.0f || l2 < 180.0f) && sum > 0.0f) over = std::max(over, swing - 1.0f / std::sqrt(sum));
        if (j.twistLowerLimit > -180.0f) over = std::max(over, j.twistLowerLimit - twist);
        if (j.twistUpperLimit < 180.0f) over = std::max(over, twist - j.twistUpperLimit);
    } else {
        const float value[3] = {swing * dot(about, side), swing * dot(about, third), twist};
        const JointMotion3D motion[3] = {j.angularX, j.angularY, j.angularZ};
        const float lower[3] = {j.angularLower.x, j.angularLower.y, j.angularLower.z};
        const float upper[3] = {j.angularUpper.x, j.angularUpper.y, j.angularUpper.z};
        for (int i = 0; i < 3; ++i) {
            if (motion[i] == JointMotion3D::Free) continue;
            const bool limited = motion[i] == JointMotion3D::Limited;
            const float low = limited ? std::min(lower[i], upper[i]) : -5.0f;
            const float high = limited ? std::max(lower[i], upper[i]) : 5.0f;
            over = std::max({over, low - value[i], value[i] - high});
        }
    }
    return over;
}

class TrailerFamily final : public VehicleFamily {
public:
    void before_step(const VehicleContext& context, std::vector<WheelConstraint>&) override {
        World& world = context.world;
        const World& read = world;
        const Links links(read);
        const std::map<std::uint64_t, Entity> lead = leaders(read, links);
        for (const Entity e : links.vehicles) {
            if (read.get<Vehicle>(e)->couplingGap > 0.0f) reel(world, e, context.dt);
            if (!engineless(*read.get<Vehicle>(e))) continue;
            Vehicle& v = *world.get<Vehicle>(e);
            // No engine, no gearbox: an automatic would take a brake held standing for a wish to reverse.
            v.gear = 0;
            const auto it = lead.find(e.bits());
            if (it == lead.end()) continue;
            const Vehicle& from = *read.get<Vehicle>(it->second);
            GearboxSettings box;
            box.transmission = from.transmission;
            box.autoReverse = from.autoReverse;
            v.brake = gear_pedals(box, from.currentGear, from.gear, from.throttle, from.brake).brake;
            v.handbrake = from.handbrake;
            v.throttle = 0.0f;
        }
    }

    void after_step(const VehicleContext&) override {}

    bool describe(const World& world, const Physics&, Entity e, Json& out) const override {
        const Vehicle* v = world.get<Vehicle>(e);
        if (!v) return false;
        const Links links(world);
        const Entity to = coupled_to(world, e);
        if (!to.is_null()) out["coupledTo"] = world.id_of(to);
        Json trailers = Json::array();
        for (const Entity n : links.of(e))
            if (coupled_to(world, n) == e) trailers.push_back(world.id_of(n));
        if (!trailers.empty()) out["trailers"] = std::move(trailers);
        if (engineless(*v)) {
            const std::map<std::uint64_t, Entity> lead = leaders(world, links);
            if (const auto it = lead.find(e.bits()); it != lead.end()) out["follows"] = world.id_of(it->second);
        }
        if (v->couplingGap > 0.0f) out["couplingGap"] = std::round(v->couplingGap * 1000.0f) / 1000.0f;
        return !to.is_null();
    }

private:
    // Slides the tractor's side of a fresh coupling onto the hitch, so coupling moves nothing with a jolt.
    static void reel(World& world, Entity e, float dt) {
        const World& read = world;
        Vehicle& v = *world.get<Vehicle>(e);
        const Entity tractor = coupled_to(read, e);
        if (tractor.is_null()) {
            v.couplingGap = 0.0f;
            return;
        }
        const Joint3D& joint = *read.get<Joint3D>(e);
        const Mat4 frame = read.world_matrix(tractor);
        const Vec3 now = frame.transform_point(joint.connectedAnchor);
        const std::set<std::uint64_t> taken = taken_hitches(read, e);
        Vec3 target{};
        float distance = -1.0f;
        for (const Entity h : points_of(read, tractor, "hitch")) {
            if (taken.contains(h.bits())) continue;
            const float d = length(point_of(read, h) - now);
            if (distance < 0.0f || d < distance) target = point_of(read, h), distance = d;
        }
        if (distance < 0.0f) {
            v.couplingGap = 0.0f;
            return;
        }
        const float step = kReelSpeed * dt;
        const bool home = distance <= step;
        const Vec3 next = home ? target : now + (target - now) * (step / distance);
        move_joint3d_anchor(*world.get<Joint3D>(e), frame.inverse().transform_point(next));
        v.couplingGap = home ? 0.0f : distance - step;
    }
};

Error no_body(const World& world, Entity e) {
    return Error{std::format("'{}' cannot be coupled: it needs a dynamic RigidBody3D and a Collider3D", world.id_of(e)),
                 "Add both to the vehicle's entity (vehicle.create does)."};
}

bool has_body(const World& world, Entity e) {
    const RigidBody3D* rb = world.get<RigidBody3D>(e);
    return rb && rb->type == BodyType::Dynamic && world.get<Collider3D>(e);
}

}  // namespace

std::unique_ptr<VehicleFamily> make_trailer_vehicle_family() { return std::make_unique<TrailerFamily>(); }

Result<VehicleCoupling> vehicle_hitch(World& world, Entity e, Entity other, float range) {
    const World& read = world;
    for (const Entity v : {e, other})
        if (!v.is_null() && !(read.alive(v) && read.get<Vehicle>(v)))
            return Error{std::format("'{}' has no Vehicle component", read.alive(v) ? read.id_of(v) : "?"),
                         "Name a trailer or a tractor: an entity with a Vehicle."};
    for (const Entity v : {e, other})
        if (!v.is_null() && !read.active_in_hierarchy(v))
            return Error{std::format("'{}' is disabled", read.id_of(v)), "Enable it (and its parents) first."};
    if (e == other) return Error{"a vehicle cannot be coupled to itself", "Name another vehicle, or leave it out."};
    const Links links(read);
    const std::set<std::uint64_t> taken = taken_hitches(read);
    const std::vector<Entity> own = links.group(e);
    const auto together = [&](Entity v) { return std::find(own.begin(), own.end(), v) != own.end(); };

    VehicleCoupling best;
    float distance = -1.0f;
    const auto consider = [&](Entity trailer, Entity tractor) {
        Vec3 at;
        if (!free_coupling(read, trailer) || !coupling_of(read, trailer, at)) return;
        for (const Entity h : points_of(read, tractor, "hitch")) {
            if (taken.contains(h.bits())) continue;
            const float d = length(point_of(read, h) - at);
            if (distance < 0.0f || d < distance) best = {trailer, tractor, h, d}, distance = d;
        }
    };
    for (const Entity v : links.vehicles) {
        if (v == e || (!other.is_null() && v != other) || together(v)) continue;
        consider(e, v);
        consider(v, e);
    }

    const std::string id = read.id_of(e);
    if (distance < 0.0f) {
        if (const Entity to = coupled_to(read, e); !to.is_null() && points_of(read, e, "hitch").empty())
            return Error{std::format("'{}' is already coupled to '{}'", id, read.id_of(to)),
                         "Uncouple it first: vehicle.unhitch."};
        if (!other.is_null() && together(other))
            return Error{std::format("'{}' and '{}' are already coupled", id, read.id_of(other)),
                         "Uncouple them first: vehicle.unhitch."};
        return Error{
            std::format("there is no free pair of coupling and hitch for '{}'{}", id,
                        other.is_null() ? "" : " and '" + read.id_of(other) + "'"),
            "The tractor needs a child entity named 'hitch' that no coupling sits on; the trailer a Joint3D (ball or "
            "sixDof) that is broken or connected to nothing, or a child entity named 'coupling'."};
    }
    if (!(distance <= range))
        return Error{
            std::format("the nearest free hitch is {:.2f} m away ('{}' at '{}'), more than the range of {:.2f} m",
                        distance, read.id_of(best.trailer), read.id_of(best.tractor), range),
            "Back the tractor up to the trailer, or pass a larger `range`."};
    if (!has_body(read, best.trailer)) return no_body(read, best.trailer);
    if (!has_body(read, best.tractor)) return no_body(read, best.tractor);

    const Joint3D* existing = read.get<Joint3D>(best.trailer);
    Joint3D next = existing ? *existing : default_coupling();
    if (const float over = past_limits(read, best.trailer, best.tractor, next); over > kTurnSlack)
        return Error{std::format("'{}' is turned {:.0f} degrees past a limit of its joint as seen from '{}'",
                                 read.id_of(best.trailer), over, read.id_of(best.tractor)),
                     "Line the two up (vehicle.set yaw) or widen the joint's limits."};
    Vec3 at;
    coupling_of(read, best.trailer, at);
    if (!existing) next.anchor = read.world_matrix(best.trailer).inverse().transform_point(at);
    next.connected = best.tractor;
    next.autoAnchor = false;
    next.connectedAnchor = read.world_matrix(best.tractor).inverse().transform_point(at);
    next.broken = false;
    next.collideConnected = false;
    next.reactionForce = next.reactionTorque = {};
    write_joint3d_reference(next, Quat{});  // limits are measured from the two standing in line
    if (existing)
        *world.get<Joint3D>(best.trailer) = next;
    else
        world.add<Joint3D>(best.trailer) = next;
    world.get<Vehicle>(best.trailer)->couplingGap = distance;
    return best;
}

Result<std::vector<Entity>> vehicle_unhitch(World& world, Entity e) {
    const World& read = world;
    if (!read.alive(e) || !read.get<Vehicle>(e))
        return Error{"the entity has no Vehicle component", "Name a trailer or a tractor: an entity with a Vehicle."};
    std::vector<Entity> loose;
    if (!coupled_to(read, e).is_null())
        loose.push_back(e);
    else
        for (const Entity v : Links(read).vehicles)
            if (coupled_to(read, v) == e) loose.push_back(v);
    if (loose.empty())
        return Error{std::format("nothing is coupled to '{}'", read.id_of(e)),
                     "vehicle.info says what a vehicle is coupled to (coupledTo, trailers)."};
    for (const Entity trailer : loose) {
        Joint3D& j = *world.get<Joint3D>(trailer);
        j.broken = true;
        j.connected = kNullEntity;
        j.referenceBody = kNullEntity;
        j.reference = ArrayF32{};
        j.reactionForce = j.reactionTorque = {};
        world.get<Vehicle>(trailer)->couplingGap = 0.0f;
    }
    // What is left without an engine holds its handbrake, so it stays where it was left.
    const Links links(read);
    for (const Entity trailer : loose) {
        const std::vector<Entity> group = links.group(trailer);
        if (std::any_of(group.begin(), group.end(), [&](Entity v) { return !engineless(*read.get<Vehicle>(v)); }))
            continue;
        for (const Entity v : group) world.get<Vehicle>(v)->handbrake = 1.0f;
    }
    return loose;
}

}  // namespace fa
