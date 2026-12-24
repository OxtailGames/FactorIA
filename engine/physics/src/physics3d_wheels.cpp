// Wheels of the 3D solver (fa/physics/wheels.h): the cast under each wheel, the suspension and friction rows of a
// sub-step with the wheel's spin solved along with them, and what wakes a sleeping vehicle. Everything walks `wheels_`,
// which is in id order.
#include <algorithm>
#include <cmath>

#include "joint_rows.h"
#include "physics_internal.h"

namespace fa::detail {
namespace {

constexpr float kDeg = 3.14159265358979323846f / 180.0f;  // radians per degree
constexpr float kInvDeg = 180.0f / 3.14159265358979323846f;
constexpr int kWheelIterations = 8;
constexpr float kMinGroundCos = 0.3f;  // a surface further than this from facing up the suspension axis is a wall
constexpr float kStickSpeed = 0.2f;    // m/s of ground speed below which friction is static: no slip, no creep
constexpr float kMaxPushSpeed = 3.0f;  // m/s the suspension may push apart: a kerb or a deep landing does not launch
constexpr float kMaxSpin = 1e4f;       // rad/s
constexpr float kWheelRest = 0.05f;    // m/s of tyre surface below which a wheel is at rest
constexpr float kCastMargin = 0.02f;   // m past the full extension the cast looks
constexpr float kAidSpeed = 1.5f;      // m/s below which the anti-lock brake lets go, so a car can stop and hold
constexpr float kAidSideShare = 0.6f;  // of its side grip a limited tyre gives to steering before braking or driving

// `v` towards 0 by at most `step`, never past it.
float toward_zero(float v, float step) { return v > 0.0f ? std::max(v - step, 0.0f) : std::min(v + step, 0.0f); }

bool direction(Vec3 v, Vec3& out) {
    if (!std::isfinite(v.x) || !std::isfinite(v.y) || !std::isfinite(v.z)) return false;
    const float len = length(v);
    if (!(len > 1e-6f) || !std::isfinite(len)) return false;
    out = v * (1.0f / len);
    return true;
}

// The input with everything in range. False: the wheel cannot be simulated.
bool sanitize(const WheelConstraint& in, WheelConstraint& out) {
    out = in;
    if (!direction(in.up, out.up) || !direction(in.forward, out.forward)) return false;
    if (std::fabs(dot(out.up, out.forward)) > 0.99f) return false;
    out.anchor = {bounded_signed(in.anchor.x, 1e4f), bounded_signed(in.anchor.y, 1e4f),
                  bounded_signed(in.anchor.z, 1e4f)};
    out.radius = clamp(finite_or(in.radius, 0.32f), 0.01f, 100.0f);
    out.restLength = bounded(in.restLength, 100.0f);
    out.cast = in.cast == WheelCast::Sphere ? WheelCast::Sphere : WheelCast::Ray;
    Suspension& s = out.suspension;
    s.stiffness = bounded(s.stiffness, 1e12f);
    s.bumpDamping = bounded(s.bumpDamping, 1e12f);
    s.reboundDamping = bounded(s.reboundDamping, 1e12f);
    s.travel = bounded(s.travel, 100.0f);
    s.bumpStop = std::min(bounded(s.bumpStop, 100.0f), s.travel);
    s.sag = bounded(s.sag, 100.0f);
    out.antiRollStiffness = bounded(in.antiRollStiffness, 1e12f);
    out.lockTorque = bounded(in.lockTorque, 1e9f);
    out.lockSpeed = bounded_signed(in.lockSpeed, kMaxSpin);
    out.lockSum = in.lockSum;
    out.driveTorque = bounded_signed(in.driveTorque, 1e9f);
    out.brakeTorque = bounded(in.brakeTorque, 1e9f);
    out.inertia = clamp(finite_or(in.inertia, 1.0f), 1e-3f, 1e9f);
    out.angularSpeed = bounded_signed(in.angularSpeed, kMaxSpin);
    out.nominalLoad = bounded(in.nominalLoad, 1e12f);
    out.grip = bounded(in.grip, 100.0f);
    out.antiLockSlip = bounded(in.antiLockSlip, 1.0f);
    out.tractionSlip = bounded(in.tractionSlip, 1.0f);
    return true;
}

bool same(float a, float b) { return std::fabs(a - b) <= 1e-4f * std::max(1.0f, std::fabs(a)); }
bool same(Vec3 a, Vec3 b) { return same(a.x, b.x) && same(a.y, b.y) && same(a.z, b.z); }

bool same_curve(const std::vector<Vec2>& a, const std::vector<Vec2>& b) {
    return a.size() == b.size() && std::equal(a.begin(), a.end(), b.begin());
}

// Whether what a sleeping vehicle is handed differs enough from what it fell asleep with to wake it.
bool input_changed(const WheelConstraint& a, const WheelConstraint& b) {
    if (std::fabs(b.driveTorque - a.driveTorque) > 1e-3f) return true;
    if (std::fabs(b.brakeTorque - a.brakeTorque) > 0.5f + 0.01f * a.brakeTorque) return true;
    if (std::fabs(b.angularSpeed) * b.radius > kWheelRest) return true;
    if (std::fabs(b.grip - a.grip) > 1e-3f || std::fabs(b.lockSpeed - a.lockSpeed) > 1e-3f) return true;
    if (b.lockSum != a.lockSum) return true;
    if (length_sq(b.up - a.up) > 1e-6f || length_sq(b.forward - a.forward) > 1e-6f) return true;
    const Suspension &s = a.suspension, &t = b.suspension;
    return !same(a.anchor, b.anchor) || !same(a.radius, b.radius) || !same(a.restLength, b.restLength) ||
           a.cast != b.cast || !same(s.stiffness, t.stiffness) || !same(s.bumpDamping, t.bumpDamping) ||
           !same(s.reboundDamping, t.reboundDamping) || !same(s.travel, t.travel) || !same(s.bumpStop, t.bumpStop) ||
           !same(a.antiRollStiffness, b.antiRollStiffness) || !same_curve(a.tyre.longitudinal, b.tyre.longitudinal) ||
           !same_curve(a.tyre.lateral, b.tyre.lateral);
}

float friction_at(const std::vector<Vec2>& curve, float slip) { return bounded(tyre_curve_at(curve, slip), 100.0f); }

// Friction per unit of slip at the start of a curve.
float initial_slope(const std::vector<Vec2>& curve) {
    for (const Vec2& p : curve)
        if (p.x > 0.0f && p.y > 0.0f) return clamp(finite_or(p.y / p.x, 10.0f), 1e-3f, 1e4f);
    return 10.0f;
}

}  // namespace

void Physics3D::set_wheels(std::span<const WheelConstraint> wheels) {
    const std::size_t n = std::min(wheels.size(), kMaxWheelConstraints);
    wheelInput_.resize(n);  // element by element, so the curves keep their storage from step to step
    for (std::size_t i = 0; i < n; ++i) wheelInput_[i] = wheels[i];
    wheelsHanded_ = true;
}

const std::vector<WheelState>& Physics3D::wheel_states() const { return wheelStates_; }

// The wheels of this step from what was handed over: the state of those that stay is kept, the list is put in id order.
void Physics3D::adopt_wheels(const World& world) {
    if (!wheelsHanded_) wheelInput_.clear();
    wheelsHanded_ = false;
    bool sameSet = wheelInput_.size() == wheelSeen_.size();
    for (std::size_t i = 0; sameSet && i < wheelInput_.size(); ++i) {
        const WheelConstraint& in = wheelInput_[i];
        sameSet = wheelSeen_[i].first == in.wheel.bits() && wheelSeen_[i].second == in.chassis.bits() &&
                  world.alive(in.wheel) && world.alive(in.chassis);
    }
    if (sameSet) return;

    std::unordered_map<std::uint64_t, std::size_t> old;  // wheel entity -> index in wheels_
    for (std::size_t i = 0; i < wheels_.size(); ++i) old[wheels_[i].entity.bits()] = i;
    std::vector<Wheel3D> next;
    std::unordered_set<std::uint64_t> taken;
    std::vector<char> kept(wheels_.size(), 0);
    std::vector<Entity> changed;  // the chassis that gained or lost a wheel: they wake
    wheelSeen_.clear();
    for (std::size_t i = 0; i < wheelInput_.size(); ++i) {
        const WheelConstraint& in = wheelInput_[i];
        wheelSeen_.emplace_back(in.wheel.bits(), in.chassis.bits());
        if (!world.alive(in.wheel) || !world.alive(in.chassis) || !taken.insert(in.wheel.bits()).second) continue;
        Wheel3D w;
        const auto it = old.find(in.wheel.bits());
        if (it != old.end() && wheels_[it->second].chassisEntity == in.chassis) {
            kept[it->second] = 1;
            w = std::move(wheels_[it->second]);
        } else {
            w.entity = in.wheel;
            w.chassisEntity = in.chassis;
            w.key = world.id_of(in.wheel);
            changed.push_back(in.chassis);
        }
        w.input = i;
        next.push_back(std::move(w));
    }
    for (std::size_t i = 0; i < wheels_.size(); ++i)
        if (!kept[i] && !wheels_[i].key.empty()) changed.push_back(wheels_[i].chassisEntity);
    std::stable_sort(next.begin(), next.end(), [](const Wheel3D& a, const Wheel3D& b) { return a.key < b.key; });
    wheels_ = std::move(next);
    wheelByEntity_.clear();
    for (std::size_t i = 0; i < wheels_.size(); ++i) wheelByEntity_.emplace_back(wheels_[i].entity.bits(), i);
    std::sort(wheelByEntity_.begin(), wheelByEntity_.end());
    for (const Entity e : changed)
        if (const auto it = index_.find(e.bits()); it != index_.end()) wake(bodies_[it->second]);
}

// Start of a step: adopt the new set, find the bodies, and wake the vehicles something changed for.
void Physics3D::wheels_begin(const World& world) {
    if (!wheelsHanded_ && wheels_.empty() && wheeledBodies_.empty()) return;
    adopt_wheels(world);
    for (const std::uint64_t bits : wheeledBodies_)
        if (const auto it = index_.find(bits); it != index_.end()) bodies_[it->second].wheels = 0;
    wheeledBodies_.clear();

    for (Wheel3D& w : wheels_) {
        const WheelConstraint& in = wheelInput_[w.input];
        w.usable = sanitize(in, w.next);
        w.cast = w.hit = w.live = false;
        w.ground = kNoBody;
        w.sumForce = {};
        w.sumLoad = w.sumLong = w.sumLat = 0.0f;
        w.antiLock = w.traction = false;
        const auto it = index_.find(w.chassisEntity.bits());
        w.chassis = it == index_.end() ? kNoBody : it->second;
        if (w.chassis != kNoBody) {
            Body& a = bodies_[w.chassis];
            if (a.type != BodyType::Dynamic || !a.enabled || !w.usable) {
                w.chassis = kNoBody;
            } else {
                if (a.wheels++ == 0) wheeledBodies_.push_back(w.chassisEntity.bits());
            }
        }
        if (w.chassis == kNoBody) {  // nothing is simulated: it is in the air and keeps the spin it was given
            WheelState out;
            out.wheel = w.entity;
            out.chassis = w.chassisEntity;
            out.angularSpeed = w.usable ? w.next.angularSpeed : 0.0f;
            w.out = out;
            w.lambdaN = w.lambdaF = w.lambdaS = 0.0f;
        }
    }
    // What wakes a sleeping vehicle. Before anything is taken over: waking one wheel's chassis wakes it for all of them.
    for (const Wheel3D& w : wheels_) {
        if (w.chassis == kNoBody || !bodies_[w.chassis].asleep) continue;
        bool wakes = input_changed(w.in, w.next) || std::fabs(w.next.driveTorque) > 1e-3f;
        if (!wakes && w.out.grounded) {
            const auto it = index_.find(w.out.ground.bits());
            if (it == index_.end()) {
                wakes = true;
            } else {
                const Body& g = bodies_[it->second];
                wakes = !g.enabled || !g.hasShape || length_sq(g.center - w.groundCenter) > 1e-8f;
                for (int i = 0; !wakes && i < 3; ++i) wakes = length_sq(g.rot[i] - w.groundRot[i]) > 1e-8f;
                if (!wakes && g.type == BodyType::Kinematic) wakes = g.vel != Vec3{} || g.angVel != Vec3{};
                if (!wakes && g.type == BodyType::Dynamic)
                    wakes = !g.asleep && length_sq(g.vel) > kWheelRest * kWheelRest;
            }
        }
        if (wakes) wake(bodies_[w.chassis]);
    }
    for (Wheel3D& w : wheels_) {
        if (w.chassis != kNoBody && bodies_[w.chassis].asleep) continue;
        std::swap(w.in, w.next);
        w.omega = w.in.angularSpeed;
    }
    // Every wheel, asleep ones too: a vehicle woken later in this step is solved with these, and a set that changed has
    // moved the wheels in the list. From `in`, which a sleeping wheel keeps as it fell asleep with it.
    for (Wheel3D& w : wheels_) {
        w.siblings = w.chassis == kNoBody ? 1 : static_cast<int>(bodies_[w.chassis].wheels);
        w.partner = kNoBody;
        const std::pair<std::uint64_t, std::size_t> wanted{w.in.antiRollPartner.bits(), 0};
        const auto p = std::lower_bound(wheelByEntity_.begin(), wheelByEntity_.end(), wanted);
        if (p != wheelByEntity_.end() && p->first == wanted.first && p->first != w.entity.bits() &&
            wheels_[p->second].chassisEntity == w.chassisEntity)
            w.partner = p->second;
        w.lock = kNoBody;
        const std::pair<std::uint64_t, std::size_t> tied{w.in.lockPartner.bits(), 0};
        const auto q = std::lower_bound(wheelByEntity_.begin(), wheelByEntity_.end(), tied);
        if (w.in.lockTorque > 0.0f && q != wheelByEntity_.end() && q->first == tied.first &&
            q->first != w.entity.bits() && wheels_[q->second].chassisEntity == w.chassisEntity)
            w.lock = q->second;
        else
            w.lambdaL = 0.0f;
        w.spin = kNoBody;
        const std::pair<std::uint64_t, std::size_t> turns{w.in.spinPartner.bits(), 0};
        const auto g = std::lower_bound(wheelByEntity_.begin(), wheelByEntity_.end(), turns);
        if (g != wheelByEntity_.end() && g->first == turns.first &&
            wheels_[g->second].chassisEntity == w.chassisEntity &&
            wheels_[g->second].in.spinPartner == w.in.spinPartner)
            w.spin = g->second;
    }
}

// The one cast of the step under a wheel: the nearest surface that faces up the suspension axis.
void Physics3D::cast_wheel(const World& world, Wheel3D& w, float dt) {
    w.cast = true;
    w.hit = false;
    const Body& a = bodies_[w.chassis];
    const WheelConstraint& in = w.in;
    const Vec3 up = frame_to_world(a.rot, in.up), down = -up;
    const Vec3 anchor = a.center - a.offset + frame_to_world(a.rot, in.anchor);
    const float lift = in.radius;
    const Vec3 origin = anchor + up * lift;
    const float closing = std::max(0.0f, dot(point_velocity(a, anchor - a.com()), down));
    const bool ball = in.cast == WheelCast::Sphere;
    const float length3 = lift + in.restLength + (ball ? 0.0f : in.radius) + closing * dt + kCastMargin;
    Body probe;
    probe.hasShape = true;
    probe.enabled = true;
    probe.kind = Body::Kind::Sphere;
    probe.radius = in.radius;
    probe.half = Vec3{in.radius};
    probe.center = origin;
    const Vec3 end = origin + down * length3, grow{ball ? in.radius : 0.01f};
    std::vector<std::uint32_t>& near = wheelNear_;
    query_candidates({min(origin, end) - grow, max(origin, end) + grow}, near);
    float best = 0.0f;
    std::size_t found = kNoBody;
    Vec3 point, normal;
    for (const std::uint32_t k : near) {
        Body& b = bodies_[k];
        if (k == w.chassis || !b.enabled || !b.hasShape || b.trigger || !live(world, b.e) || !filters_pass(a, b))
            continue;
        if (entity_or_ancestor_is(world, b.e, w.chassisEntity)) continue;
        float t = 0.0f;
        Vec3 p, n;
        // A ball gets only the deepest contact of a body. When that one is a wall, the floor of the same body (a track
        // mesh with its sides) is found by a ray down the axis, told as the ball's travel `t` onto that surface.
        auto floor_under = [&] {
            float at = 0.0f;
            if (!ray_vs_body(b, origin, down, length3 + in.radius / kMinGroundCos, at, n)) return false;
            const float facing = dot(n, up);
            if (facing < kMinGroundCos) return false;
            t = at - in.radius / facing;
            p = origin + down * at;
            return t <= length3;
        };
        if (!ball) {
            if (!ray_vs_body(b, origin, down, length3, t, n)) continue;
            p = origin + down * t;
        } else {
            Contact c = collide(b, probe, 0.0f);  // normal: collider -> ball
            const bool touching = c.hit && c.depth >= 0.0f;
            if (!touching) {
                float at = 0.0f;
                if (!sweep(probe, down * length3, {}, b, {}, at)) continue;
                probe.center = origin + down * (length3 * at);
                c = collide(b, probe, 0.005f);
                probe.center = origin;
                if (!c.hit) continue;
                t = length3 * at;
            }
            const float facing = dot(c.normal, up);
            if (facing >= kMinGroundCos) {
                if (touching) t = -c.depth / facing;
                p = c.point;
                n = c.normal;
            } else if (!floor_under()) {
                continue;
            }
        }
        if (dot(n, up) < kMinGroundCos) continue;
        if (found == kNoBody || t < best) {
            best = t;
            found = k;
            point = p;
            normal = n;
        }
    }
    if (found == kNoBody) return;
    w.hit = true;
    w.ground = found;
    w.planePoint = point;
    w.planeNormal = normal;
    // (only a sleeping one: waking an awake body every step would keep it from ever resting)
    if (bodies_[found].type == BodyType::Dynamic && bodies_[found].asleep) wake(bodies_[found]);
}

Vec3 Physics3D::ground_velocity(std::size_t ground, Vec3 p) const {
    if (ground == kNoBody) return {};
    const Body& g = bodies_[ground];
    if (g.type == BodyType::Dynamic) return point_velocity(g, p - g.com());
    if (g.type == BodyType::Kinematic) return g.vel + cross(g.angVel * kDeg, p - g.center);
    return {};
}

// Inverse effective mass along `d` of a push at the wheel's contact, the ground's included when it is free to move.
float Physics3D::wheel_mass(const Wheel3D& w, Vec3 d) const {
    auto term = [&](const Body& b, Vec3 r) {
        const Vec3 rd = cross(r, d);
        return b.invMass + dot(rd, inv_inertia_mul(b, rd));
    };
    float k = term(bodies_[w.chassis], w.ra);
    if (w.ground != kNoBody && bodies_[w.ground].type == BodyType::Dynamic && !bodies_[w.ground].asleep)
        k += term(bodies_[w.ground], w.rb);
    return k;
}

void Physics3D::wheel_push(const Wheel3D& w, Vec3 impulse) {
    Body& a = bodies_[w.chassis];
    a.vel += impulse * a.invMass;
    a.angVel += inv_inertia_mul(a, cross(w.ra, impulse)) * kInvDeg;
    if (w.ground == kNoBody) return;
    Body& g = bodies_[w.ground];
    if (g.type != BodyType::Dynamic || g.asleep) return;
    g.vel -= impulse * g.invMass;
    g.angVel -= inv_inertia_mul(g, cross(w.rb, impulse)) * kInvDeg;
}

// A sub-step, before the contacts: where every wheel is over its ground, what its spring asks for, and the impulses of
// the last sub-step applied again as the starting point.
void Physics3D::wheels_prepare(const World& world, Vec3 gravity, float dt, float h) {
    for (Wheel3D& w : wheels_) {
        w.live = false;
        if (w.chassis == kNoBody) continue;
        Body& a = bodies_[w.chassis];
        if (a.asleep) continue;
        const WheelConstraint& in = w.in;
        if (!w.cast) cast_wheel(world, w, dt);
        w.x = 0.0f;
        w.omegaFree = bounded_signed(w.omega + in.driveTorque * h / in.inertia, kMaxSpin);
        const Vec3 up = frame_to_world(a.rot, in.up);
        const Vec3 n = w.planeNormal;
        const float facing = w.hit ? dot(up, n) : 0.0f;
        if (facing >= kMinGroundCos * 0.5f) {
            const Vec3 origin = a.center - a.offset + frame_to_world(a.rot, in.anchor) + up * in.radius;
            const float height = dot(origin - w.planePoint, n);
            // How far down the axis the wheel's centre is when it touches the ground's plane.
            const float centre =
                in.cast == WheelCast::Sphere ? (height - in.radius) / facing : height / facing - in.radius;
            const float x = std::min(in.restLength + in.radius - centre, in.restLength + 2.0f * in.radius);
            if (x > 0.0f && std::isfinite(x)) {
                w.x = x;
                w.live = true;
                const Vec3 p = in.cast == WheelCast::Sphere ? origin - up * centre - n * in.radius
                                                            : origin - up * (centre + in.radius);
                w.ra = p - a.com();
                w.rb = w.ground == kNoBody ? Vec3{} : p - bodies_[w.ground].com();
                w.n = n;
            }
        }
        if (!w.live) {  // in the air: the wheel spins on its own, and the brake stops it
            w.lambdaN = w.lambdaF = w.lambdaS = 0.0f;
            if (w.spin == kNoBody) w.omega = toward_zero(w.omegaFree, in.brakeTorque * h / in.inertia);
        }
    }
    // Wheels that turn as one (in id order, so the sums are the same on every run).
    bool groups = false;
    auto grouped = [&](const Wheel3D& w) {
        return w.spin != kNoBody && w.chassis != kNoBody && !bodies_[w.chassis].asleep;
    };
    for (Wheel3D& w : wheels_) {
        w.groupInertia = w.groupFree = w.groupBrake = w.groupReaction = 0.0f;
        groups = groups || grouped(w);
    }
    if (groups) {
        for (const Wheel3D& w : wheels_) {
            if (!grouped(w)) continue;
            Wheel3D& lead = wheels_[w.spin];
            lead.groupInertia += w.in.inertia;
            lead.groupFree += w.omega * w.in.inertia + w.in.driveTorque * h;
            lead.groupBrake += w.in.brakeTorque;
            lead.groupReaction += w.live ? w.lambdaF * w.in.radius : 0.0f;
        }
        for (std::size_t i = 0; i < wheels_.size(); ++i) {
            Wheel3D& w = wheels_[i];
            if (!grouped(w) || w.spin != i) continue;
            w.groupFree = bounded_signed(w.groupFree / w.groupInertia, kMaxSpin);
            group_spin(w, h);
        }
    }
    // A differential starts from what it passed across the last sub-step.
    for (Wheel3D& w : wheels_) {
        if (w.lock == kNoBody || w.chassis == kNoBody || bodies_[w.chassis].asleep) continue;
        const float most = w.in.lockTorque * h;
        const float before = clamp(w.lambdaL, -most, most);
        w.lambdaL = 0.0f;
        wheel_differential(w, before, h);
    }
    for (Wheel3D& w : wheels_) {
        if (!w.live) continue;
        Body& a = bodies_[w.chassis];
        const WheelConstraint& in = w.in;
        const Entity under = bodies_[w.ground].e;
        if (under != w.warmGround) w.lambdaF = w.lambdaS = w.lambdaN = 0.0f;
        w.warmGround = under;
        const Vec3 p = a.com() + w.ra;
        const Vec3 forward = frame_to_world(a.rot, in.forward);
        const Vec3 flat = forward - w.n * dot(forward, w.n);
        const bool rolls = length_sq(flat) > 1e-4f;
        w.f = rolls ? normalize(flat) : Vec3{};
        w.s = rolls ? cross(w.f, w.n) : Vec3{};  // the wheel's right
        // The ground speed without what this sub-step's forces just added, so a standing car reads as standing.
        const Vec3 added = (gravity * a.gravityScale + a.force * a.invMass) * h;
        const Vec3 rel = point_velocity(a, w.ra) - ground_velocity(w.ground, p);
        const float closing = -dot(rel - added, w.n);
        w.vgf = dot(rel - added, w.f);
        w.vgs = dot(rel - added, w.s);
        w.kn = wheel_mass(w, w.n);
        w.kf = rolls ? wheel_mass(w, w.f) : 0.0f;
        w.ks = rolls ? wheel_mass(w, w.s) : 0.0f;

        // Spring, anti-roll bar and bump stop. A spring and bar too stiff for the step are softened rather than left to
        // blow up, and the stop then adds only the stiffness that is left: the force has no step where the stop begins
        // and never falls as the wheel goes up.
        const Suspension& s = in.suspension;
        const float limit = w.kn > 1e-12f ? 1.0f / (h * h * w.kn * static_cast<float>(w.siblings)) : 0.0f;
        float force = s.stiffness * w.x, stiffness = s.stiffness;
        if (w.partner != kNoBody && in.antiRollStiffness > 0.0f) {
            const Wheel3D& other = wheels_[w.partner];
            force += in.antiRollStiffness * (w.x - (other.live ? other.x : 0.0f));
            stiffness += in.antiRollStiffness;
        }
        if (stiffness > limit && stiffness > 0.0f) {
            force *= limit / stiffness;
            stiffness = limit;
        }
        const float stop = w.x - (s.travel - s.bumpStop);
        if (stop > 0.0f) force += std::min(5.0f * s.stiffness, std::max(0.0f, limit - stiffness)) * stop;
        force = std::max(force, 0.0f);
        w.spring = h * force;
        w.damping = h * (closing > 0.0f ? s.bumpDamping : s.reboundDamping);

        // The friction the tyre offers at its present slip (never less than the peak's before it is reached).
        float peakLong = tyre_curve_peak(in.tyre.longitudinal), peakLat = tyre_curve_peak(in.tyre.lateral);
        if (!(peakLong > 0.0f)) peakLong = 0.1f;
        if (!(peakLat > 0.0f)) peakLat = 8.0f;
        const float sx = clamp(slip_ratio(w.omega * in.radius, w.vgf) / peakLong, -1e4f, 1e4f);
        const float sy = clamp(slip_angle(w.vgf, w.vgs) / peakLat, -1e4f, 1e4f);
        const float slip = std::max(1.0f, std::sqrt(sx * sx + sy * sy));
        w.muLong = friction_at(in.tyre.longitudinal, slip * peakLong) * in.grip;
        w.muLat = friction_at(in.tyre.lateral, slip * peakLat) * in.grip;
        w.slopeLong = initial_slope(in.tyre.longitudinal);
        w.slopeLat = initial_slope(in.tyre.lateral) * kInvDeg;  // per radian of slip angle
    }
    for (const Wheel3D& w : wheels_)
        if (w.live) wheel_push(w, w.n * w.lambdaN + w.f * w.lambdaF + w.s * w.lambdaS);
    if (!groups) return;
    // (again: a wheel on other ground than before has just let go of its impulse)
    for (Wheel3D& w : wheels_) w.groupReaction = 0.0f;
    for (const Wheel3D& w : wheels_)
        if (grouped(w) && w.live) wheels_[w.spin].groupReaction += w.lambdaF * w.in.radius;
    for (std::size_t i = 0; i < wheels_.size(); ++i)
        if (grouped(wheels_[i]) && wheels_[i].spin == i) group_spin(wheels_[i], h);
    for (Wheel3D& w : wheels_)
        if (grouped(w)) w.omega = wheels_[w.spin].groupOmega;
}

// The wheel's spin with `friction` (impulse along it) acting on it: the drive, the friction's reaction and the brake
// against it, inside what ABS and traction control allow.
float Physics3D::wheel_spin(Wheel3D& w, float friction, float h) {
    const WheelConstraint& in = w.in;
    const float unbraked = w.omegaFree - friction * in.radius / in.inertia;
    float omega = toward_zero(unbraked, in.brakeTorque * h / in.inertia);
    if (w.live && in.antiLockSlip > 0.0f && std::fabs(w.vgf) > kAidSpeed) {
        // The brake lets off so far that the wheel keeps turning with the ground.
        const float way = w.vgf > 0.0f ? 1.0f : -1.0f;
        const float least = std::min(std::fabs(w.vgf) * (1.0f - in.antiLockSlip) / in.radius, way * unbraked);
        if (way * omega < least) {
            omega = way * least;
            w.antiLock = true;
        }
    }
    if (w.live && in.tractionSlip > 0.0f && in.driveTorque != 0.0f) {
        // The engine gets no more of the wheel's spin than this.
        const float way = in.driveTorque > 0.0f ? 1.0f : -1.0f;
        const float most =
            (std::max(way * w.vgf, 0.0f) + in.tractionSlip * std::max(std::fabs(w.vgf), 1.0f)) / in.radius;
        if (way * omega > most) {
            omega = way * most;
            w.traction = true;
        }
    }
    return bounded_signed(omega, kMaxSpin);
}

void Physics3D::group_spin(Wheel3D& lead, float h) {
    const float unbraked = lead.groupFree - lead.groupReaction / lead.groupInertia;
    lead.groupOmega = bounded_signed(toward_zero(unbraked, lead.groupBrake * h / lead.groupInertia), kMaxSpin);
}

// Moves `impulse` (torque x time) more from the wheel `w` to the one its differential ties it to.
void Physics3D::wheel_differential(Wheel3D& w, float impulse, float h) {
    Wheel3D& other = wheels_[w.lock];
    w.lambdaL += impulse;
    auto move = [&](Wheel3D& t, float by) {
        if (t.spin == kNoBody) {
            t.omegaFree += by / t.in.inertia;
            t.omega = wheel_spin(t, t.live ? t.lambdaF : 0.0f, h);
            return;
        }
        Wheel3D& lead = wheels_[t.spin];
        lead.groupFree += by / lead.groupInertia;
        group_spin(lead, h);
        t.omega = lead.groupOmega;
    };
    move(w, -impulse);
    move(other, w.in.lockSum ? -impulse : impulse);
}

// The sub-step's iterations, before its motion, so a tyre that holds leaves no speed for the motion to carry.
void Physics3D::wheels_solve(float h) {
    bool any = false;
    for (const Wheel3D& w : wheels_) any = any || w.live || w.lock != kNoBody;
    if (!any) return;
    const std::size_t n = wheels_.size();
    for (int it = 0; it < kWheelIterations; ++it) {
        for (std::size_t wi = 0; wi < n; ++wi) {
            Wheel3D& w = wheels_[(it & 1) ? n - 1 - wi : wi];
            if (!w.live) continue;
            const Body& a = bodies_[w.chassis];
            const WheelConstraint& in = w.in;
            const Vec3 p = a.com() + w.ra;
            // Suspension: an implicit damper beside the spring, never pulling.
            Vec3 rel = point_velocity(a, w.ra) - ground_velocity(w.ground, p);
            if (w.kn > 1e-12f) {
                const float closing = -dot(rel, w.n), before = closing + w.kn * w.lambdaN;
                float lambda = (w.spring + w.damping * before) / (1.0f + w.damping * w.kn);
                lambda = clamp(lambda, 0.0f, std::max(0.0f, (before + kMaxPushSpeed) / w.kn));
                const float delta = lambda - w.lambdaN;
                w.lambdaN = lambda;
                wheel_push(w, w.n * delta);
                rel = point_velocity(a, w.ra) - ground_velocity(w.ground, p);
            }

            // Friction: what the slip asks for, inside the ellipse the load allows.
            const float load = w.lambdaN / h;
            float press = w.lambdaN;
            if (in.nominalLoad > 0.0f)
                press *=
                    clamp(1.0f - bounded(in.tyre.loadSensitivity, 100.0f) * (load / in.nominalLoad - 1.0f), 0.5f, 1.5f);
            // Alone, the wheel's own spin; with others, the group's, without what this wheel's own grip takes of it.
            Wheel3D* lead = w.spin == kNoBody ? nullptr : &wheels_[w.spin];
            const float inertia = lead ? lead->groupInertia : in.inertia;
            const float spinFree =
                lead ? lead->groupFree - (lead->groupReaction - w.lambdaF * in.radius) / inertia : w.omegaFree;
            const float brake = (lead ? lead->groupBrake : in.brakeTorque) * h;
            float lambdaF = 0.0f, lambdaS = 0.0f;
            if (press > 0.0f && w.kf > 1e-12f) {
                const float slide = std::max(0.0f, std::fabs(w.vgf) - kStickSpeed);
                const float softF = slide / (w.slopeLong * w.lambdaN), softS = slide / (w.slopeLat * w.lambdaN);
                const float v = dot(rel, w.f), r = in.radius;
                // A locked wheel, if the brake can hold it; else the wheel turns with the brake's torque against it.
                lambdaF = (w.kf * w.lambdaF - v) / (w.kf + softF);
                const float hold = lambdaF * r - inertia * spinFree;
                if (std::fabs(hold) > brake) {
                    const float beta = hold > 0.0f ? brake : -brake;
                    lambdaF =
                        (w.kf * w.lambdaF - v + r * (spinFree + beta / inertia)) / (w.kf + r * r / inertia + softF);
                }
                lambdaS = (w.ks * w.lambdaS - dot(rel, w.s)) / (w.ks + softS);
                const float maxF = press * w.muLong, maxS = press * w.muLat;
                const float u = maxF > 0.0f ? lambdaF / maxF : 0.0f, t = maxS > 0.0f ? lambdaS / maxS : 0.0f;
                if (maxF <= 0.0f) lambdaF = 0.0f;
                if (maxS <= 0.0f) lambdaS = 0.0f;
                const float over = u * u + t * t;
                if (lead) {  // a track: along and across each grip to their own limit
                    lambdaF = clamp(lambdaF, -maxF, maxF);
                    lambdaS = clamp(lambdaS, -maxS, maxS);
                } else if (over > 1.0f) {
                    // A brake or an engine that asks for much of what the tyre has, with an aid limiting it: the side
                    // comes first, up to its share, so the car still steers.
                    const float much = 0.5f * maxF * r;
                    const bool aided = (in.antiLockSlip > 0.0f && brake > much && std::fabs(w.vgf) > kAidSpeed &&
                                        lambdaF * w.vgf < 0.0f) ||
                                       (in.tractionSlip > 0.0f && std::fabs(in.driveTorque) * h > much &&
                                        lambdaF * in.driveTorque > 0.0f);
                    if (aided) {
                        const float side =
                            std::min(std::fabs(t), std::max(kAidSideShare, std::sqrt(std::max(0.0f, 1.0f - u * u))));
                        lambdaS = std::copysign(side * maxS, t);
                        lambdaF = std::copysign(std::min(std::fabs(u), std::sqrt(1.0f - side * side)) * maxF, u);
                    } else {
                        const float scale = 1.0f / std::sqrt(over);
                        lambdaF *= scale;
                        lambdaS *= scale;
                    }
                }
            }
            const Vec3 push = w.f * (lambdaF - w.lambdaF) + w.s * (lambdaS - w.lambdaS);
            if (lead) lead->groupReaction += (lambdaF - w.lambdaF) * in.radius;
            w.lambdaF = lambdaF;
            w.lambdaS = lambdaS;
            wheel_push(w, push);
            if (lead) {
                group_spin(*lead, h);
                w.omega = lead->groupOmega;
            } else {
                w.omega = wheel_spin(w, lambdaF, h);
            }
        }
        // Differentials: the torque that would make the two turn alike, inside what each can pass.
        for (Wheel3D& w : wheels_) {
            if (w.lock == kNoBody || w.chassis == kNoBody || bodies_[w.chassis].asleep) continue;
            const Wheel3D& other = wheels_[w.lock];
            const float mine = w.spin == kNoBody ? w.in.inertia : wheels_[w.spin].groupInertia;
            const float theirs = other.spin == kNoBody ? other.in.inertia : wheels_[other.spin].groupInertia;
            const float reduced = mine * theirs / (mine + theirs);
            const float most = w.in.lockTorque * h;
            const float theirSpin = other.spin == kNoBody ? other.omega : wheels_[other.spin].groupOmega;
            const float apart =
                (w.spin == kNoBody ? w.omega : wheels_[w.spin].groupOmega) + (w.in.lockSum ? theirSpin : -theirSpin);
            const float wanted = clamp(w.lambdaL + (apart - w.in.lockSpeed) * reduced, -most, most);
            wheel_differential(w, wanted - w.lambdaL, h);
        }
    }
    for (Wheel3D& w : wheels_) {
        if (w.spin != kNoBody && w.chassis != kNoBody && !bodies_[w.chassis].asleep)
            w.omega = wheels_[w.spin].groupOmega;
        if (!w.live) continue;
        w.sumForce += w.n * w.lambdaN + w.f * w.lambdaF + w.s * w.lambdaS;
        w.sumLoad += w.lambdaN;
        w.sumLong += w.lambdaF;
        w.sumLat += w.lambdaS;
        // The plane under the wheel goes with a moving ground for the sub-steps left.
        w.planePoint += ground_velocity(w.ground, w.planePoint) * h;
    }
}

// Vehicles in the islands: one on a dynamic body sleeps and wakes with it, one that is driven or on a moving platform
// does not sleep.
void Physics3D::wheels_sleep_links(float restSpeed) {
    StepScratch& S = sc_;
    for (const Wheel3D& w : wheels_) {
        if (w.chassis == kNoBody) continue;
        const Body& a = bodies_[w.chassis];
        if (a.asleep) continue;
        if (std::fabs(w.in.driveTorque) > 1e-3f || w.in.lockSpeed != 0.0f ||
            std::fabs(w.omega) * w.in.radius > restSpeed)
            S.hold[w.chassis] = 1;
        if (!w.live) continue;
        S.supported[w.chassis] = 1;
        const Body& g = bodies_[w.ground];
        if (g.type == BodyType::Dynamic && !g.asleep) S.links.push_back({w.chassis, w.ground});
        if (g.type == BodyType::Kinematic && (g.vel != Vec3{} || g.angVel != Vec3{})) S.hold[w.chassis] = 1;
    }
}

// End of a step: what each wheel did.
void Physics3D::wheels_end(float dt) {
    wheelStates_.clear();
    for (Wheel3D& w : wheels_) {
        // (no cast: the chassis slept through the step, so the wheel keeps what it had)
        if (w.chassis != kNoBody && w.cast) {
            WheelState out;
            out.wheel = w.entity;
            out.chassis = w.chassisEntity;
            out.angularSpeed = w.omega;
            if (w.live) {
                const Body& a = bodies_[w.chassis];
                const Body& g = bodies_[w.ground];
                out.grounded = true;
                out.ground = g.e;
                out.point = a.com() + w.ra;
                out.normal = w.n;
                out.compression = w.x;
                out.slipRatio = slip_ratio(w.omega * w.in.radius, w.vgf);
                out.slipAngle = slip_angle(w.vgf, w.vgs);
                out.antiLock = w.antiLock;
                out.traction = w.traction;
                w.groundCenter = g.center;
                for (int i = 0; i < 3; ++i) w.groundRot[i] = g.rot[i];
            }
            if (dt > 0.0f) {
                out.load = w.sumLoad / dt;
                out.longitudinal = w.sumLong / dt;
                out.lateral = w.sumLat / dt;
                out.force = w.sumForce * (1.0f / dt);
            }
            w.out = out;
        }
        if (w.chassis != kNoBody && bodies_[w.chassis].asleep) w.out.angularSpeed = w.omega = 0.0f;
        wheelStates_.push_back(w.out);
    }
}

// Ground that was edited (terrain, voxels) wakes the vehicles standing in `box`.
void Physics3D::wheels_wake_near(const Aabb3& box) {
    for (const Wheel3D& w : wheels_) {
        if (!w.out.grounded) continue;
        const Aabb3 near = aabb_grow(box, w.in.radius);
        if (!aabb_contains(near, Aabb3{w.out.point, w.out.point})) continue;
        if (const auto it = index_.find(w.chassisEntity.bits()); it != index_.end()) wake(bodies_[it->second]);
    }
}

void Physics3D::wheels_origin_shifted(Vec3 offset) {
    for (Wheel3D& w : wheels_) {
        w.planePoint -= offset;
        w.out.point -= offset;
        w.groundCenter -= offset;
    }
    for (WheelState& s : wheelStates_) s.point -= offset;
}

void Physics3D::wheels_reset() {
    wheels_.clear();
    wheelInput_.clear();
    wheelStates_.clear();
    wheelSeen_.clear();
    wheelByEntity_.clear();
    wheeledBodies_.clear();
    wheelsHanded_ = false;
}

}  // namespace fa::detail
