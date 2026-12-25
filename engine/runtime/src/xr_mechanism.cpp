// XRMechanism: a jointed body that hands, fingers and scripts move through its joint's motor, within its limits.
#include <algorithm>

#include "fa/core/det_math.h"
#include "fa/core/log.h"
#include "fa/physics/physics.h"
#include "fa/platform/input.h"
#include "xr_interaction_common.h"

namespace fa::xrkit {
namespace {

float wrapped(float degreesDelta) { return std::remainder(degreesDelta, 360.0f); }

// Where the hand is along the joint: an angle about a hinge's axis, a distance along a slider's.
float along(const Physics::JointFrame3D& joint, Vec3 hand) {
    const Vec3 p = hand - joint.connectedAnchor;  // the point that stays where it is
    const Vec3 axis = joint.referenceAxis;
    if (joint.type == JointType3D::Slider) return dot(p, axis);
    // Angle 0 of the joint turns with the body it hangs from, so a hinge on a vehicle reads the same as it turns.
    const Vec3 u = length(joint.zero) > 0.5f ? joint.zero : normalize(cross(axis, std::fabs(axis.y) < 0.9f ? Vec3{0, 1, 0}
                                                                                            : Vec3{1, 0, 0}));
    const Vec3 v = cross(axis, u);
    return degrees(det::atan2(dot(p, v), dot(p, u)));
}

}  // namespace

void step_mechanisms(Frame& frame) {
    World& world = frame.ctx.world;
    const World& read = world;
    if (!read.any<XRMechanism>()) return;
    const float dt = frame.ctx.dt;
    std::vector<Entity> all = read.entities_with<XRMechanism>();
    std::sort(all.begin(), all.end(), [](Entity a, Entity b) { return a.bits() < b.bits(); });
    for (Entity e : all) {
        const XRMechanism& now = *read.get<XRMechanism>(e);
        if (!now.enabled || !read.active_in_hierarchy(e)) {
            if (!now.motorOn) continue;  // switched off: the motor stops once, friction stays
            if (read.get<Joint3D>(e)) {
                const float friction = now.friction;
                Joint3D& motor = *world.get<Joint3D>(e);
                motor.motorSpeed = 0.0f;
                motor.maxMotorTorque = friction;
            }
            world.get<XRMechanism>(e)->motorOn = false;
            continue;
        }
        const std::optional<Physics::JointFrame3D> joint = frame.ctx.physics.joint_frame3d(read, e);
        const bool hinge = joint && joint->type == JointType3D::Hinge;
        if (!joint || (!hinge && joint->type != JointType3D::Slider) || !read.get<Joint3D>(e)) continue;
        XRMechanism& m = *world.get<XRMechanism>(e);
        const float x = hinge ? joint->angle : joint->translation;
        const float low = joint->useLimits ? joint->lower : 0.0f;
        float span = joint->useLimits ? joint->upper - joint->lower : hinge ? 360.0f : 1.0f;
        if (!(std::fabs(span) > 1e-5f)) span = 1.0f;
        const bool button = m.kind == XrMechanismKind::Button;

        // Someone else wrote `value` (a script, a command, the scene file at the first step): go there.
        const bool first = m.shown == -1000.0f;
        if (first ? m.value != -1.0f : m.value != m.shown) {
            m.target = joint->useLimits ? clamp(m.value, 0.0f, 1.0f) : m.value;
            m.driving = true;
        }

        std::vector<std::pair<Entity, int>> touching;  // grabber, hand
        float wanted = 0.0f, pushed = 0.0f;            // by the hands; by the deepest finger, along the travel
        int holding = 0;
        bool pressed = false;
        for (const auto& [grabber, hand] : frame.hands) {
            const XRGrabber& g = *read.get<XRGrabber>(grabber);
            if (holds(g, e) && hand.present) {
                touching.emplace_back(grabber, hand.side);
                if (button) {  // taken by the ray: used
                    pressed = true;
                    pushed = std::fabs(span);
                } else {
                    XRGrabber& mine = *world.get<XRGrabber>(grabber);
                    if (mine.memory.size() > memory::kJointOffset) {
                        const float at = along(*joint, hand.position);
                        float turned = at;
                        const int flags = grabber_flags(g);
                        if (flags & memory::kFresh) {
                            mine.memory[memory::kJointOffset] = x - at;
                            mine.memory[memory::kFlags] = static_cast<float>(flags & ~memory::kFresh);
                        } else if (hinge) {
                            const float before = memory_value(g, memory::kScale);
                            turned = before + wrapped(at - before);
                        }
                        mine.memory[memory::kScale] = turned;
                        wanted += turned + memory_value(g, memory::kJointOffset);
                        ++holding;
                    }
                }
            } else if (button && !hinge && g.enabled && hand.present && hand.side >= 0) {
                const float depth = finger_depth(read, e, joint->referenceAxis, x - low, hand.poke);
                if (depth <= 0.0f || depth > std::fabs(span) + 0.04f) continue;
                touching.emplace_back(grabber, hand.side);
                pressed = true;
                pushed = std::max(pushed, std::min(depth, std::fabs(span)));
            }
        }

        const float rate = std::max(m.speed, 0.0f) * std::fabs(span);
        const auto towards = [&](float place) { return x + clamp(place - x, -rate * dt, rate * dt); };
        float goal = x, force = m.friction;
        bool moving = false;
        if (holding > 0) {
            goal = wanted / static_cast<float>(holding);
            force = m.strength;
            moving = true;
            m.driving = false;
        } else if (pressed) {
            goal = low + pushed;
            force = m.strength;
            moving = true;
            m.driving = false;
        } else if (m.driving) {
            const float place = low + m.target * span;
            goal = towards(place);
            force = m.strength;
            moving = true;
            if (std::fabs(place - x) < 0.004f * std::fabs(span)) m.driving = false;
        } else if (m.returns || button) {
            goal = towards(low + m.rest * span);
            force = m.strength;
            moving = std::fabs(low + m.rest * span - x) > 0.002f * std::fabs(span);
        } else if (m.kind == XrMechanismKind::Dial && m.steps > 1) {
            const float ratio = static_cast<float>(m.steps - 1);
            const float place = low + std::round(clamp((x - low) / span, 0.0f, 1.0f) * ratio) / ratio * span;
            if (std::fabs(place - x) > 0.002f * std::fabs(span)) {
                goal = towards(place);
                force = std::max(m.friction, m.strength * 0.2f);
                moving = true;
            }
        }
        if (joint->useLimits) goal = clamp(goal, joint->lower, joint->upper);

        {
            const float most = hinge ? 720.0f : 5.0f;
            // Half the way to a hand each step (it trembles); the whole step of a movement at a set speed.
            const float gain = holding > 0 || pressed ? 0.5f : 1.0f;
            const float speed = moving ? clamp((goal - x) / dt * gain, -most, most) : 0.0f;
            const Joint3D& j = *read.get<Joint3D>(e);
            if (!j.useMotor || j.motorSpeed != speed || j.maxMotorTorque != force) {
                Joint3D& motor = *world.get<Joint3D>(e);
                motor.useMotor = true;
                motor.motorSpeed = speed;
                motor.maxMotorTorque = force;
            }
            if (!m.motorOn) m.motorOn = true;
        }

        // The value moves in steps of its own: a joint at rest trembles below what is shown.
        const float measured = round_to((x - low) / span, 0.001f);
        const float before = first ? 0.0f : m.shown;
        const float value = first || std::fabs(measured - before) >= 0.0019f ? measured : before;
        const std::int32_t step =
            m.steps > 1
                ? static_cast<std::int32_t>(std::round(clamp(value, 0.0f, 1.0f) * static_cast<float>(m.steps - 1)))
                : 0;
        const bool changed = !first && (value != before || step != m.step);
        const bool ticked =
            m.steps > 1 ? step != m.step : m.tick > 0.0f && std::floor(value / m.tick) != std::floor(before / m.tick);
        m.value = value;
        m.shown = value;
        m.step = step;
        const auto feel = [&](float amplitude) {
            for (const auto& [grabber, side] : touching) buzz(frame.ctx.input, side, amplitude, 0.012f);
        };
        if (changed) {
            notify(world, "onValue", "value", e, kNullEntity, static_cast<double>(value));
            if (ticked) feel(m.haptics);
        }
        // (a releaseAt above pressAt counts as pressAt: it must not press and release in turns)
        const bool isPressed = value >= m.pressAt || (m.pressed && value > m.releaseAt);
        if (isPressed != m.pressed) {
            m.pressed = isPressed;
            notify(world, "onPress", "press", e, touching.empty() ? kNullEntity : touching.front().first, isPressed);
            feel(std::min(m.haptics * 2.0f, 1.0f));
        }
    }
}

}  // namespace fa::xrkit
