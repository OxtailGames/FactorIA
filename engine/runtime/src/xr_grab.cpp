// XRGrabber on XRGrabbable: what a hand would take, taking it, holding it against the world and throwing it.
#include <algorithm>
#include <array>

#include "fa/core/det_math.h"
#include "fa/physics/physics.h"
#include "fa/platform/input.h"
#include "fa/scene/networked.h"
#include "fa/scene/world_canvas.h"
#include "fa/scene/xr_origin.h"
#include "xr_interaction_common.h"

namespace fa::xrkit {
namespace {

using namespace memory;
using Memory = std::array<float, kSize>;

Memory load(const XRGrabber& g) {
    Memory m{};
    for (std::size_t i = 0; i < kSize; ++i) m[i] = memory_value(g, i);
    m[kFlags] = static_cast<float>(grabber_flags(g));
    m[kCount] = clamp(m[kCount], 0.0f, 1e9f);
    return m;
}

void store(XRGrabber& g, const Memory& m) {
    if (g.held != kNullEntity)
        g.memory.assign(m.data(), m.size());
    else if (m[kWasDown] != 0.0f)
        g.memory.assign(m.data(), 1);
    else
        g.memory.clear();
}

int flags(const Memory& m) { return static_cast<int>(m[kFlags]); }
void set_flag(Memory& m, int flag, bool on) { m[kFlags] = static_cast<float>(on ? flags(m) | flag : flags(m) & ~flag); }

Vec3 vec_at(const Memory& m, std::size_t i) { return {m[i], m[i + 1], m[i + 2]}; }
void put(Memory& m, std::size_t i, Vec3 v) { m[i] = v.x, m[i + 1] = v.y, m[i + 2] = v.z; }

bool is_thing(const World& world, Entity e) {
    if (!world.alive(e) || !world.active_in_hierarchy(e)) return false;
    if (const XRGrabbable* g = world.get<XRGrabbable>(e)) return g->enabled;
    const XRMechanism* m = world.get<XRMechanism>(e);
    return m && m->enabled;
}

bool climbs(const World& world, Entity e) {
    const XRGrabbable* g = world.get<XRGrabbable>(e);
    return g && g->mode == XrGrabMode::Climb;
}

bool is_mechanism(const World& world, Entity e) { return world.get<XRMechanism>(e) != nullptr; }

bool dynamic_body(const World& world, Entity e) {
    const RigidBody3D* rb = world.get<RigidBody3D>(e);
    return rb && rb->type == BodyType::Dynamic && world.get<Collider3D>(e);
}

// A body the hand pulls by force (the rest follow it exactly, or do not move).
bool pulled(const World& world, Entity e) {
    const XRGrabbable* g = world.get<XRGrabbable>(e);
    if (!g || g->mode == XrGrabMode::Kinematic || g->mode == XrGrabMode::Climb || is_mechanism(world, e)) return false;
    return dynamic_body(world, e);
}

// The moment of inertia a torque works against: a solid ball of the shape's radius, never next to nothing.
float inertia_of(float mass, float radius) { return std::max(mass * radius * radius * 0.4f, 0.0005f * mass + 1e-6f); }

std::vector<Entity> things(const World& world) {
    std::vector<Entity> out = world.entities_with<XRGrabbable>();
    for (Entity e : world.entities_with<XRMechanism>())
        if (!world.get<XRGrabbable>(e)) out.push_back(e);
    std::sort(out.begin(), out.end(), [](Entity a, Entity b) { return a.bits() < b.bits(); });
    return out;
}

// What a grab now would take: something in reach first, else what the ray points at with nothing in front.
Entity best(const Frame& frame, const std::vector<Entity>& all, Entity grabber, const XRGrabber& g, const Hand& hand,
            bool& byRay) {
    const World& world = frame.ctx.world;
    const Entity own = body_of(world, grabber);
    byRay = false;
    Entity reach = kNullEntity;
    float reachScore = 1e30f;
    std::vector<std::pair<float, Entity>> pointed;
    // A ray that stops on a panel of the UI in the world does not take what stands behind it.
    const float uiLimit = canvas_ray_limit(world, hand.rayOrigin, hand.rayDirection, 1.0e9f);
    for (Entity e : all) {
        if (!is_thing(world, e) || is_below(world, grabber, e) || e == own) continue;
        const XRGrabbable* what = world.get<XRGrabbable>(e);
        const XRMechanism* mechanism = world.get<XRMechanism>(e);
        const bool button = mechanism && mechanism->kind == XrMechanismKind::Button;
        const Vec3 centre = centre_of(world, e);
        // A button is pressed by the finger, not taken by hand (without a headset hand, the ray "uses" it).
        if ((what ? what->nearGrab : !button) && hand.side >= 0) {
            const float d = distance_to(world, e, hand.position);
            if (d <= g.radius) {
                const Vec3 to = centre - hand.position;
                const float facing = length(to) > 1e-4f ? dot(normalize(to), hand.rayDirection) : 1.0f;
                const float score = d - 0.05f * facing;
                if (score < reachScore) reach = e, reachScore = score;
            }
        }
        if (hand.far && g.distance > 0.0f && (what ? what->farGrab : true) && !climbs(world, e)) {
            const Vec3 to = centre - hand.rayOrigin;
            const float d = length(to), r = radius_of(world, e);
            if (d > g.distance + r || d < 1e-4f || d > uiLimit) continue;
            const float angle = degrees(det::acos(clamp(dot(to * (1.0f / d), hand.rayDirection), -1.0f, 1.0f)));
            const float width = degrees(det::asin(clamp(r / d, 0.0f, 1.0f)));
            if (std::max(angle - width, 0.0f) > g.angle) continue;
            pointed.emplace_back(angle - 0.5f * width + 0.1f * d, e);
        }
    }
    if (reach != kNullEntity) return reach;
    std::stable_sort(pointed.begin(), pointed.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
    for (std::size_t i = 0; i < std::min<std::size_t>(pointed.size(), 4); ++i) {
        const Entity e = pointed[i].second;
        const Vec3 to = centre_of(world, e) - hand.rayOrigin;
        RaycastOptions options;
        options.ignore = own;
        const auto hit =
            frame.ctx.physics.raycast3d(frame.ctx.world, hand.rayOrigin, normalize(to), length(to), options);
        if (!hit || is_below(world, hit->entity, e)) {
            byRay = true;
            return e;
        }
    }
    return kNullEntity;
}

const Hand* hand_for(const Frame& frame, Entity grabber) {
    for (const auto& [e, hand] : frame.hands)
        if (e == grabber) return &hand;
    return nullptr;
}

// The grabber that helps with `thing` as a second hand, or null.
Entity second_of(const World& world, Entity thing) {
    Entity found = kNullEntity;
    for (Entity e : world.entities_with<XRGrabber>()) {
        const XRGrabber& g = *world.get<XRGrabber>(e);
        if (!holds(g, thing) || (grabber_flags(g) & kSecond) == 0 || network_elsewhere(world, e)) continue;
        if (found == kNullEntity || e.bits() < found.bits()) found = e;
    }
    return found;
}

// The pose of `thing` in the hand's frame, as it is now.
void as_held(const World& world, XRGrabber& g, const Hand& hand, Entity thing) {
    const Quat inverse = hand.rotation.conjugate();
    g.heldPosition = inverse.rotate(world.world_position(thing) - hand.position);
    g.heldRotation = normalize(inverse * world_rotation(world, thing)).to_euler_deg();
}

// A second hand becomes the one that holds: from where the thing is in it now, or once it has a pose again.
void promote(const Frame& frame, Entity grabber, XRGrabber& g, Memory& m) {
    set_flag(m, kSecond, false);
    m[kHasPrevious] = 0.0f, m[kCount] = 0.0f;
    const Hand* hand = hand_for(frame, grabber);
    if (hand && hand->present)
        as_held(frame.ctx.world, g, *hand, g.held);
    else
        set_flag(m, kRegrip, true);
}

// Gives a pulled body the speed of the swing, as far as the hand's force and torque could in that time: a heavy
// thing keeps most of the motion it really had.
void fling(Frame& frame, const XRGrabber& g, const Memory& m, Entity thing) {
    World& world = frame.ctx.world;
    const int count = static_cast<int>(m[kCount]);
    // The fastest of the last steps with its neighbours: the hand slows as it opens.
    const int have = std::min(count, static_cast<int>(kSampleCount));
    const auto sample = [&](int age, std::size_t offset) {  // age 0 = the newest
        const std::size_t slot = static_cast<std::size_t>(count - 1 - age) % kSampleCount;
        return vec_at(m, kSamples + slot * 6 + offset);
    };
    int peak = 0;
    for (int age = 1; age < have; ++age)
        if (length(sample(age, 0)) > length(sample(peak, 0))) peak = age;
    Vec3 velocity{}, angular{};
    int used = 0;
    for (int age = std::max(peak - 1, 0); age <= std::min(peak + 1, have - 1); ++age, ++used) {
        velocity += sample(age, 0);
        angular += sample(age, 3);
    }
    const float scale =
        g.throwScale * std::as_const(world).get<XRGrabbable>(thing)->throwScale / static_cast<float>(used);
    const float time = static_cast<float>(have) * frame.ctx.dt;
    const float radius = radius_of(world, thing);
    RigidBody3D& rb = *world.get<RigidBody3D>(thing);
    const float mass = std::max(rb.mass, 0.001f);
    const Vec3 wanted = capped(velocity * scale, 40.0f);
    rb.velocity = rb.velocity + capped(wanted - rb.velocity, std::max(g.strength, 0.0f) / mass * time);
    const Vec3 spin = capped(angular * scale, 40.0f) * (180.0f / kPi);
    const float most = std::max(g.torque, 0.0f) / inertia_of(mass, radius) * (180.0f / kPi) * time;
    rb.angularVelocity = rb.angularVelocity + capped(spin - rb.angularVelocity, most);
}

void release(Frame& frame, Entity grabber, XRGrabber& g, Memory& m, bool throwIt) {
    World& world = frame.ctx.world;
    const Entity thing = g.held;
    if (thing == kNullEntity) return;
    g.held = kNullEntity;
    const Memory had = m;
    m = Memory{{had[kWasDown]}};
    // One that was only asked for was never had: nothing happens.
    if ((flags(had) & kAsking) || !world.alive(thing)) return;
    const bool wasSecond = (flags(had) & kSecond) != 0;
    bool passed = false;
    if (!wasSecond) {
        const Entity other = second_of(world, thing);
        if (other != kNullEntity) {  // the second hand has it now
            XRGrabber& next = *world.get<XRGrabber>(other);
            Memory theirs = load(next);
            promote(frame, other, next, theirs);
            // What the swing gathered goes along: both hands may open in the same step.
            std::copy(had.begin() + kCount, had.end(), theirs.begin() + kCount);
            store(next, theirs);
            passed = true;
        }
    }
    if (!passed && !wasSecond && throwIt && pulled(world, thing) && static_cast<int>(had[kCount]) > 0)
        fling(frame, g, had, thing);
    // It may still be inside the body of who held it (step_grab keeps the two apart until they part).
    if (!is_mechanism(world, thing) && !climbs(world, thing) && overlaps(world, body_of(world, grabber), thing))
        g.released = thing;
    const Hand* hand = hand_for(frame, grabber);
    buzz(frame.ctx.input, hand ? hand->side : -1, g.haptics * 0.5f, 0.02f);
    notify(world, "onRelease", "release", thing, grabber);
    notify(world, "onRelease", "release", grabber, thing);
}

// Whether the hand of `grabber` may have `thing` as things are now.
bool may_take(const World& world, Entity grabber, Entity thing) {
    if (kept_by_socket(world, thing)) return false;
    if (is_mechanism(world, thing) || climbs(world, thing)) return true;
    const Entity other = holder_of(world, thing, grabber);
    return other == kNullEntity || world.get<XRGrabbable>(thing)->secondHand != XrSecondHand::None;
}

// The thing is this hand's: everything that taking it changes. False = it can no longer be had.
// `waited`: the answer came later, so it is held by the point the hand closed on, not by where the hand is now.
bool commit(Frame& frame, Entity grabber, XRGrabber& g, Memory& m, const Hand& hand, bool waited) {
    World& world = frame.ctx.world;
    const Entity thing = g.held;
    const bool byRay = (flags(m) & kFar) != 0;
    set_flag(m, kAsking, false);
    set_flag(m, kFar, false);
    store(g, m);
    if (!may_take(world, grabber, thing)) {
        g.held = kNullEntity;
        m = Memory{{m[kWasDown]}};
        return false;
    }
    take_from_socket(world, thing);
    const XRGrabbable* what = std::as_const(world).get<XRGrabbable>(thing);
    const Entity other =
        is_mechanism(world, thing) || climbs(world, thing) ? kNullEntity : holder_of(world, thing, grabber);
    const Vec3 at = world.world_position(thing);
    const Quat turn = world_rotation(world, thing);
    if (is_mechanism(world, thing)) {
        set_flag(m, kFresh, true);
    } else if (climbs(world, thing)) {
        g.heldPosition = hand.position;  // the point of the world the hand stays on
        g.heldRotation = {};
    } else if (other != kNullEntity && what->secondHand != XrSecondHand::HandOver) {
        set_flag(m, kSecond, true);
        g.heldPosition = turn.conjugate().rotate(hand.position - at);  // the point of the thing under this hand
        g.heldRotation = {};
        const Hand* first = hand_for(frame, other);
        m[kDistance] = first ? std::max(length(hand.position - first->position), 0.01f) : 1.0f;
        const float size = std::as_const(world).get<Transform>(thing)->scale.x;
        m[kScale] = size;
        if (what->secondHand == XrSecondHand::Scale && what->originalScale == 0.0f)
            world.get<XRGrabbable>(thing)->originalScale = size;
    } else {
        if (other != kNullEntity) {  // hand over
            XRGrabber& theirs = *world.get<XRGrabber>(other);
            Memory before = load(theirs);
            release(frame, other, theirs, before, false);
            store(theirs, before);
        }
        const Vec3 size = world_scale(world, thing);
        if (what->attach) {
            Vec3 point = what->attachPosition, angles = what->attachRotation;
            if (hand.side == 0) {
                if (what->leftAttach)
                    point = what->leftAttachPosition, angles = what->leftAttachRotation;
                else
                    point.x = -point.x, angles.y = -angles.y, angles.z = -angles.z;
            }
            const Quat inverse = Quat::from_euler_deg(angles).conjugate();
            g.heldRotation = inverse.to_euler_deg();
            g.heldPosition = -inverse.rotate(point * size);
        } else {
            if (!waited) as_held(world, g, hand, thing);
            if (byRay && g.farGrab == XrFarGrab::Pull) {
                const Collider3D* c = std::as_const(world).get<Collider3D>(thing);
                g.heldPosition = -Quat::from_euler_deg(g.heldRotation).rotate(c ? c->offset * size : Vec3{});
            }
        }
    }
    buzz(frame.ctx.input, hand.side, g.haptics, 0.03f);
    notify(world, "onGrab", "grab", thing, grabber);
    notify(world, "onGrab", "grab", grabber, thing);
    return true;
}

bool take(Frame& frame, Entity grabber, XRGrabber& g, Memory& m, const Hand& hand, Entity thing, bool byRay) {
    World& world = frame.ctx.world;
    if (!is_thing(world, thing) || !hand.present || !may_take(world, grabber, thing)) return false;
    XrOwnership::Answer answer = XrOwnership::Answer::Mine;
    if (frame.ctx.ownership) answer = frame.ctx.ownership->request(world, thing);
    if (answer == XrOwnership::Answer::Refused) return false;
    release(frame, grabber, g, m, false);
    g.held = thing;
    set_flag(m, kAsking, answer == XrOwnership::Answer::Asked);
    set_flag(m, kFar, byRay);
    if (answer == XrOwnership::Answer::Asked) as_held(world, g, hand, thing);
    store(g, m);
    // Until the answer is here the hand only shows it: commit() is what changes the world.
    return answer == XrOwnership::Answer::Asked || commit(frame, grabber, g, m, hand, false);
}

Quat from_to(Vec3 a, Vec3 b) {
    const float la = length(a), lb = length(b);
    if (la < 1e-5f || lb < 1e-5f) return {};
    a = a * (1.0f / la), b = b * (1.0f / lb);
    const float c = dot(a, b);
    if (c < -0.999999f) return {};  // exactly opposite: no one turn is better than another
    const Vec3 axis = cross(a, b);
    return normalize(Quat{axis.x, axis.y, axis.z, 1.0f + c});
}

// The turn from `a` to `b` as axis times radians.
Vec3 turn_between(Quat a, Quat b) {
    Quat q = b * a.conjugate();
    if (q.w < 0.0f) q = {-q.x, -q.y, -q.z, -q.w};
    const Vec3 v{q.x, q.y, q.z};
    const float s = length(v);
    return s < 1e-6f ? v * 2.0f : v * (2.0f * det::atan2(s, q.w) / s);
}

// Pulls a dynamic body to the pose with no more than the hands' force and torque: contacts stop it, mass is felt.
void drive(Frame& frame, Entity thing, Vec3 at, Quat turn, float strength, float torque) {
    World& world = frame.ctx.world;
    const float dt = frame.ctx.dt;
    RigidBody3D& rb = *world.get<RigidBody3D>(thing);
    const Collider3D& c = *std::as_const(world).get<Collider3D>(thing);
    const float mass = std::max(rb.mass, 0.001f);
    const Vec3 centre = (c.offset + rb.centerOfMass) * world_scale(world, thing);
    const Quat now = world_rotation(world, thing);
    const Vec3 delta = at + turn.rotate(centre) - (world.world_position(thing) + now.rotate(centre));
    // Capped, so that a light thing pushed against a wall does not dig into it.
    const float d = length(delta), most = std::min(strength / mass, 80.0f);
    const Vec3 wanted = d > 1e-6f ? delta * (std::min({d / dt, std::sqrt(2.0f * most * d), 12.0f}) / d) : Vec3{};
    const Vec3 gravity = world.settings().gravity3D * rb.gravityScale;
    rb.velocity = rb.velocity + capped(wanted - rb.velocity - gravity * dt, most * dt);

    const float alpha = std::min(torque / inertia_of(mass, radius_of(world, thing)), 400.0f);
    const Vec3 error = turn_between(now, turn);
    const float angle = length(error);
    const Vec3 spin =
        angle > 1e-6f ? error * (std::min({angle / dt, std::sqrt(2.0f * alpha * angle), 30.0f}) / angle) : Vec3{};
    const Vec3 current = rb.angularVelocity * (kPi / 180.0f);
    rb.angularVelocity = (current + capped(spin - current, alpha * dt)) * (180.0f / kPi);
}

// A body that is told where to be: what gravity would add in the step is taken off.
void stay_put(Frame& frame, Entity thing) {
    World& world = frame.ctx.world;
    if (!dynamic_body(world, thing)) return;
    RigidBody3D& rb = *world.get<RigidBody3D>(thing);
    rb.velocity = world.settings().gravity3D * (-rb.gravityScale * frame.ctx.dt);
    rb.angularVelocity = {};
}

void hold(Frame& frame, Entity grabber, XRGrabber& g, Memory& m, const Hand& hand) {
    World& world = frame.ctx.world;
    const Entity thing = g.held;
    const float dt = frame.ctx.dt;
    if (flags(m) & kAsking) {
        if (!hand.present) return;  // taken once there is a hand to take it with
        const XrOwnership::Answer answer =
            frame.ctx.ownership ? frame.ctx.ownership->request(world, thing) : XrOwnership::Answer::Mine;
        if (answer == XrOwnership::Answer::Refused) release(frame, grabber, g, m, false);
        if (answer != XrOwnership::Answer::Mine || !commit(frame, grabber, g, m, hand, true)) return;
    }
    if (!is_mechanism(world, thing) && !climbs(world, thing))
        frame.ignored.emplace_back(body_of(world, grabber), thing);
    if (climbs(world, thing)) {
        m[kCount] += 1.0f;  // steps held: the newest hold is the one that climbs
        return;
    }
    if (is_mechanism(world, thing) || (flags(m) & kSecond)) return;
    if (!hand.present) {  // kept where it is until the hand is back, as far as the hand is strong enough
        if (pulled(world, thing)) {
            const RigidBody3D& rb = *std::as_const(world).get<RigidBody3D>(thing);
            const Vec3 rise = world.settings().gravity3D * (-rb.gravityScale * dt);
            const float mass = std::max(rb.mass, 0.001f);
            const float turn =
                std::max(g.torque, 0.0f) / inertia_of(mass, radius_of(world, thing)) * dt * (180.0f / kPi);
            RigidBody3D& slowed = *world.get<RigidBody3D>(thing);
            slowed.velocity += capped(rise - slowed.velocity, std::max(g.strength, 0.0f) / mass * dt);
            slowed.angularVelocity += capped(-slowed.angularVelocity, turn);
        } else {
            stay_put(frame, thing);
        }
        m[kHasPrevious] = 0.0f, m[kCount] = 0.0f;  // where it comes back is not a swing, and the last one is over
        return;
    }
    if (flags(m) & kRegrip) {
        as_held(world, g, hand, thing);
        set_flag(m, kRegrip, false);
    }

    Quat turn = hand.rotation * Quat::from_euler_deg(g.heldRotation);
    Vec3 at = hand.position + hand.rotation.rotate(g.heldPosition);
    float hands = 1.0f;
    const XRGrabbable& what = *std::as_const(world).get<XRGrabbable>(thing);
    if (const Entity other = second_of(world, thing); other != kNullEntity) {
        XRGrabber& two = *world.get<XRGrabber>(other);
        const Hand* second = hand_for(frame, other);
        if (second && second->present) {
            hands = 2.0f;
            const Vec3 line = second->position - hand.position;
            if (what.secondHand == XrSecondHand::Steer) {
                const Quat offset = Quat::from_euler_deg(g.heldRotation);
                const Vec3 first = offset.conjugate().rotate(-g.heldPosition);
                const Quat steer = from_to(turn.rotate(two.heldPosition - first), line);
                at = hand.position + steer.rotate(at - hand.position);
                turn = normalize(steer * turn);
            } else if (what.secondHand == XrSecondHand::Scale) {
                const Memory theirs = load(two);
                // Within minScale..maxScale of the size before two hands first changed it, however often they do.
                const float original = std::fabs(what.originalScale != 0.0f ? what.originalScale : theirs[kScale]);
                const float low = original * what.minScale, high = std::max(original * what.maxScale, low);
                const float size =
                    clamp(std::fabs(theirs[kScale]) * length(line) / std::max(theirs[kDistance], 0.01f), low, high);
                const float wanted = std::copysign(size, theirs[kScale]);
                const float current = std::as_const(world).get<Transform>(thing)->scale.x;
                if (current != 0.0f && std::fabs(wanted - current) > 1e-4f) {
                    Transform& t = *world.get<Transform>(thing);
                    const float ratio = wanted / current;
                    t.scale = t.scale * ratio;
                    g.heldPosition = g.heldPosition * ratio;
                    two.heldPosition = two.heldPosition * ratio;
                    at = hand.position + hand.rotation.rotate(g.heldPosition);
                }
            }
        }
    }

    // What a throw would be now.
    Vec3 velocity{}, angular{};
    if (m[kHasPrevious] != 0.0f) {
        velocity = (at - vec_at(m, kPreviousAt)) * (1.0f / dt);
        const Quat previous{m[kPreviousTurn], m[kPreviousTurn + 1], m[kPreviousTurn + 2], m[kPreviousTurn + 3]};
        angular = turn_between(previous, turn) * (1.0f / dt);
    }
    if (hand.velocityValid) {
        velocity = hand.velocity + cross(hand.angular, at - hand.position) + frame.carried;
        angular = hand.angular;
    }
    if (length(velocity) > 50.0f) velocity = {}, angular = {};  // a teleport, not a swing
    if (m[kHasPrevious] != 0.0f || hand.velocityValid) {
        const std::size_t slot = static_cast<std::size_t>(m[kCount]) % kSampleCount;
        put(m, kSamples + slot * 6, velocity);
        put(m, kSamples + slot * 6 + 3, angular);
        m[kCount] += 1.0f;
    }
    put(m, kPreviousAt, at);
    m[kPreviousTurn] = turn.x, m[kPreviousTurn + 1] = turn.y, m[kPreviousTurn + 2] = turn.z,
    m[kPreviousTurn + 3] = turn.w;
    m[kHasPrevious] = 1.0f;

    if (pulled(world, thing)) {
        const float away = length(at - world.world_position(thing));
        if (away < 0.3f) set_flag(m, kArrived, true);
        if ((flags(m) & kArrived) && g.breakDistance > 0.0f && away > g.breakDistance) {
            release(frame, grabber, g, m, false);
            return;
        }
        drive(frame, thing, at, turn, g.strength * hands, g.torque * hands);
        return;
    }
    // Followed exactly; a far one comes over instead of jumping.
    if (!(flags(m) & kArrived)) {
        const Vec3 from = world.world_position(thing);
        const float away = length(at - from);
        const float step = 12.0f * dt;
        if (away > step)
            at = from + (at - from) * (step / away);
        else
            set_flag(m, kArrived, true);
    }
    set_world_pose(world, thing, at, turn);
    stay_put(frame, thing);
}

void hover(Frame& frame, Entity grabber, XRGrabber& g, Entity target, int side) {
    World& world = frame.ctx.world;
    if (target == g.hovered) return;
    if (g.hovered != kNullEntity && world.alive(g.hovered))
        notify(world, "onHover", "hover", g.hovered, grabber, false);
    if (target != kNullEntity) {
        notify(world, "onHover", "hover", target, grabber, true);
        buzz(frame.ctx.input, side, g.haptics * 0.3f, 0.015f);
    }
    g.hovered = target;
}

// An inactive grabber whose pose was lost: the engine hid it (XRHand, XRTracked), the game switched nothing off.
bool lost_pose(const World& world, Entity e) {
    for (Entity p = e; p != kNullEntity; p = world.parent(p))
        if (!world.info(p).active && !xr_hid(world, p)) return false;
    return true;
}

}  // namespace

// Whether `thing` is still inside the body of who held it (a capsule, else a collider).
bool overlaps(const World& world, Entity body, Entity thing) {
    if (const CharacterController3D* c = world.get<CharacterController3D>(body)) {
        const Vec3 scale = world_scale(world, body);
        const float radius = c->radius * std::max(scale.x, scale.z);
        const float half = std::max(c->height * scale.y * 0.5f - radius, 0.0f);
        const Vec3 centre = world.world_position(body) + world_rotation(world, body).rotate(c->center * scale);
        const int points = 2 + static_cast<int>(std::min(std::ceil(half * 8.0f / std::max(radius, 0.01f)), 64.0f));
        for (int i = 0; i < points; ++i) {
            const float along = -half + 2.0f * half * static_cast<float>(i) / static_cast<float>(points - 1);
            if (distance_to(world, thing, centre + Vec3{0, along, 0}) <= radius + 0.01f) return true;
        }
        return false;
    }
    if (!world.get<Collider3D>(body)) return false;
    return distance_to(world, thing, centre_of(world, body)) <= radius_of(world, body);
}

Entity holder_of(const World& world, Entity thing, Entity except) {
    Entity found = kNullEntity;
    for (Entity e : world.entities_with<XRGrabber>()) {
        const XRGrabber& g = *world.get<XRGrabber>(e);
        // Another player's hand is the session's to arbitrate (XrOwnership), not this machine's to take from.
        if (e == except || !holds(g, thing) || (grabber_flags(g) & kSecond) != 0 || network_elsewhere(world, e))
            continue;
        if (found == kNullEntity || e.bits() < found.bits()) found = e;
    }
    return found;
}

void step_grab(Frame& frame) {
    World& world = frame.ctx.world;
    const World& read = world;
    if (!read.any<XRGrabber>()) return;
    std::vector<Entity> grabbers = read.entities_with<XRGrabber>();
    // Another player's rig is left as its own machine says it is.
    std::erase_if(grabbers, [&](Entity e) { return network_elsewhere(read, e); });
    std::sort(grabbers.begin(), grabbers.end(), [](Entity a, Entity b) { return a.bits() < b.bits(); });
    const auto off = [&](Entity e) { return !read.active_in_hierarchy(e) && !lost_pose(read, e); };
    // A hand the game switched off lets go where it is, without a throw.
    for (Entity grabber : grabbers) {
        const XRGrabber& now = *read.get<XRGrabber>(grabber);
        if (now.enabled && !off(grabber)) continue;
        if (now.held == kNullEntity && now.hovered == kNullEntity && now.give == kNullEntity && !now.drop) continue;
        XRGrabber& g = *world.get<XRGrabber>(grabber);
        Memory m = load(g);
        if (const Hand* hand = hand_for(frame, grabber); hand && hand->present) m[kWasDown] = hand->down ? 1.0f : 0.0f;
        release(frame, grabber, g, m, false);
        hover(frame, grabber, g, kNullEntity, -1);
        g.give = kNullEntity;
        g.drop = false;
        store(g, m);
    }
    // A second hand whose first one is gone, however it went, has the thing now.
    for (Entity grabber : grabbers) {
        const XRGrabber& now = *read.get<XRGrabber>(grabber);
        if (!holds(now, now.held) || (grabber_flags(now) & kSecond) == 0 || !read.alive(now.held) ||
            holder_of(read, now.held) != kNullEntity)
            continue;
        XRGrabber& g = *world.get<XRGrabber>(grabber);
        Memory m = load(g);
        promote(frame, grabber, g, m);
        store(g, m);
    }
    std::vector<Entity> all;
    bool listed = false;
    for (Entity grabber : grabbers) {
        if (off(grabber)) continue;
        const Hand* found = hand_for(frame, grabber);
        const Hand hand = found ? *found : Hand{};
        XRGrabber& g = *world.get<XRGrabber>(grabber);
        Memory m = load(g);
        const bool pressed = g.enabled && hand.down && m[kWasDown] == 0.0f;
        const bool let = !hand.down && m[kWasDown] != 0.0f;
        // A hand whose pose is lost keeps its button too: nothing is dropped by a moment of no tracking.
        if (hand.present) m[kWasDown] = hand.down ? 1.0f : 0.0f;
        if (g.held != kNullEntity && !is_thing(world, g.held)) release(frame, grabber, g, m, false);
        if (g.held != kNullEntity && (flags(m) & kAsking) == 0 && frame.ctx.ownership &&
            frame.ctx.ownership->lost(world, g.held))
            release(frame, grabber, g, m, false);
        if (g.drop || !g.enabled) {
            release(frame, grabber, g, m, false);
            g.drop = false;
        }
        if (g.give != kNullEntity) {
            const Entity wanted = g.give;
            g.give = kNullEntity;
            if (g.enabled && wanted != g.held) take(frame, grabber, g, m, hand, wanted, true);
        }
        const bool releases = hand.present && (g.toggle ? pressed && g.held != kNullEntity : let);
        Entity target = kNullEntity;
        bool byRay = false;
        if (g.enabled && g.held == kNullEntity && hand.present) {
            if (!listed) all = things(world), listed = true;
            target = best(frame, all, grabber, g, hand, byRay);
        }
        hover(frame, grabber, g, target, hand.side);
        // Press, then hold in the same step; a release throws with what the steps before gathered.
        if (releases && g.held != kNullEntity) {
            hold(frame, grabber, g, m, hand);
            release(frame, grabber, g, m, true);
        } else {
            if (pressed && g.held == kNullEntity && target != kNullEntity)
                take(frame, grabber, g, m, hand, target, byRay);
            if (g.held != kNullEntity) hold(frame, grabber, g, m, hand);
        }
        store(g, m);
    }
    // Let go inside the holder's body: the two keep passing until they part, or the thing would be thrown out of it.
    for (Entity grabber : grabbers) {
        const XRGrabber& now = *read.get<XRGrabber>(grabber);
        if (now.released == kNullEntity) continue;
        const Entity body = body_of(read, grabber);
        if (now.released != now.held && read.alive(now.released) && overlaps(read, body, now.released))
            frame.ignored.emplace_back(body, now.released);
        else
            world.get<XRGrabber>(grabber)->released = kNullEntity;
    }
}

}  // namespace fa::xrkit
