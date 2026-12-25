#include "fa/platform/xr_hands.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>

#include "fa/core/pubkey.h"

namespace fa::xr {

namespace {

constexpr float kPinchClosed = 0.015f, kPinchOpen = 0.05f;  // metres between the two tips
constexpr float kStraight = 0.85f, kFolded = 0.45f;         // a finger's end-to-end length over its bones' length

float unit(float v) { return v > 0.0f ? std::min(v, 1.0f) : 0.0f; }  // a NaN is 0

// The strengths at which a bare hand's gesture starts and ends, and under which the hand is relaxed.
struct Gate {
    float rest, leave, enter;
};
constexpr Gate kPinchGate{0.45f, 0.6f, 0.85f};  // the tips 3.4, 2.9 and 2 cm apart
constexpr Gate kGrabGate{0.35f, 0.55f, 0.8f};
constexpr float kTouchLeave = 0.45f, kTouchEnter = 0.6f;  // of the pinch
// A hand whose system says when it presses: its trigger otherwise stays under the release of every control.
constexpr float kBelowSystemPress = 0.39f;

// The control a strength makes: 0 relaxed, and 0.5 (what presses an action) or more only while the gesture is held.
float gated(const Gate& gate, float strength, bool& held) {
    held = strength >= (held ? gate.leave : gate.enter);
    if (held) return 0.5f + 0.5f * unit((strength - gate.leave) / (1.0f - gate.leave));
    return 0.49f * unit((strength - gate.rest) / (gate.enter - gate.rest));
}

// What turns a palm joint's axes into the grip pose's: +X becomes +Y (right hand) or -Y (left), +Y becomes +Z.
Quat palm_to_grip(Hand side) {
    const float mirror = side == Hand::Right ? 1.0f : -1.0f;
    return Quat::axis_angle_deg({0, 0, 1}, 90.0f * mirror) * Quat::axis_angle_deg({1, 0, 0}, 90.0f);
}

float round_to(float v, double steps) {
    if (!std::isfinite(v)) return 0.0f;
    return static_cast<float>(std::round(static_cast<double>(v) * steps) / steps);
}

std::int16_t to_i16(double v) {
    if (!std::isfinite(v)) return 0;
    return static_cast<std::int16_t>(std::clamp(std::round(v), -32767.0, 32767.0));
}

void put16(crypto::Bytes& out, std::uint16_t v) {
    out.push_back(static_cast<std::uint8_t>(v & 0xffu));
    out.push_back(static_cast<std::uint8_t>(v >> 8));
}
std::uint16_t get16(const crypto::Bytes& in, std::size_t at) {
    return static_cast<std::uint16_t>(in[at] | (static_cast<std::uint16_t>(in[at + 1]) << 8));
}
void put32(crypto::Bytes& out, float v) {
    std::uint32_t bits = 0;
    std::memcpy(&bits, &v, sizeof(bits));
    put16(out, static_cast<std::uint16_t>(bits & 0xffffu));
    put16(out, static_cast<std::uint16_t>(bits >> 16));
}
float get32(const crypto::Bytes& in, std::size_t at) {
    const std::uint32_t bits = get16(in, at) | (static_cast<std::uint32_t>(get16(in, at + 2)) << 16);
    float v = 0;
    std::memcpy(&v, &bits, sizeof(v));
    return v;
}

constexpr std::size_t kJointBytes = 14;  // position 3 x int16, orientation 4 x int16
constexpr std::size_t kBlobBytes = 12 + kJointBytes * kHandJoints;
constexpr float kPositionStep = 1e-4f;  // metres
constexpr float kRadiusSteps = 1e5f;    // of a metre

}  // namespace

int finger_first_joint(int finger) { return finger <= 0 ? 2 : 6 + (std::min(finger, kFingers - 1) - 1) * 5; }
int finger_joint_count(int finger) { return finger <= 0 ? 4 : 5; }

std::string_view finger_name(int finger) {
    static constexpr std::string_view kNames[kFingers] = {"thumb", "index", "middle", "ring", "little"};
    return finger >= 0 && finger < kFingers ? kNames[finger] : std::string_view();
}

float pinch_strength(const HandJoints& hand, int finger) {
    if (!hand.active || finger < 1 || finger >= kFingers) return 0.0f;
    const int tip = finger_first_joint(finger) + finger_joint_count(finger) - 1;
    const float apart = distance(hand.joints[kThumbTip].position, hand.joints[static_cast<std::size_t>(tip)].position);
    return unit((kPinchOpen - apart) / (kPinchOpen - kPinchClosed));
}

float finger_curl(const HandJoints& hand, int finger) {
    if (!hand.active || finger < 0 || finger >= kFingers) return 0.0f;
    const auto first = static_cast<std::size_t>(finger_first_joint(finger));
    const auto last = first + static_cast<std::size_t>(finger_joint_count(finger)) - 1;
    float bones = 0;
    for (std::size_t i = first; i < last; ++i) bones += distance(hand.joints[i].position, hand.joints[i + 1].position);
    if (!(bones > 1e-4f)) return 0.0f;
    const float reach = distance(hand.joints[first].position, hand.joints[last].position) / bones;
    return unit((kStraight - reach) / (kStraight - kFolded));
}

float grab_strength(const HandJoints& hand) {
    if (!hand.active) return 0.0f;
    const float others = (finger_curl(hand, 2) + finger_curl(hand, 3) + finger_curl(hand, 4)) / 3.0f;
    return std::min(finger_curl(hand, 1), others);
}

Pose hand_aim(const HandJoints& hand) {
    Pose pose;
    if (!hand.active) return pose;
    pose.position = hand.joints[kIndexProximal].position;
    pose.orientation = normalize(hand.joints[kPalm].orientation);
    pose.positionValid = pose.orientationValid = pose.tracked = true;
    return pose;
}

Pose hand_poke(const HandJoints& hand) {
    Pose pose;
    if (!hand.active) return pose;
    pose.position = hand.joints[kIndexTip].position;
    pose.orientation = normalize(hand.joints[kIndexTip].orientation);
    pose.positionValid = pose.orientationValid = pose.tracked = true;
    return pose;
}

std::string_view to_string(Gesture gesture) {
    static constexpr std::string_view kNames[] = {"open", "pinch", "fist", "point"};
    return kNames[static_cast<std::size_t>(gesture) & 3u];
}

Pose grip_from_palm(Hand side, const Pose& palm, float radius) {
    Pose out = palm;
    const Quat turned = normalize(palm.orientation);
    if (palm.positionValid && palm.orientationValid) out.position += turned.rotate(Vec3{0, -radius, 0});
    if (palm.orientationValid) out.orientation = normalize(turned * palm_to_grip(side));
    return out;
}

HandJoints make_hand(Hand side, const Pose& grip, Gesture gesture, float amount) {
    // Built palm down with the fingers towards -Z, around its palm joint, which the grip pose places and turns.
    const float mirror = side == Hand::Right ? 1.0f : -1.0f;
    const Quat frame = normalize(grip.orientation * palm_to_grip(side).conjugate());
    const float t = unit(amount);
    // How far each finger bends (1: 85 degrees at each of its joints): thumb unused, index, middle, ring, little.
    float curl[kFingers] = {0, 0.1f, 0.1f, 0.12f, 0.15f};
    if (gesture == Gesture::Pinch) curl[1] += t * 0.4f;
    if (gesture == Gesture::Fist)
        for (int f = 1; f < kFingers; ++f) curl[f] += t * (1.0f - curl[f]);
    if (gesture == Gesture::Point)
        for (int f = 2; f < kFingers; ++f) curl[f] += t * (1.0f - curl[f]);

    HandJoints hand;
    hand.active = true;
    constexpr float kPalmRadius = 0.028f;
    const Vec3 palm{-0.003f * mirror, 0, 0.006f};
    const auto place = [&](int joint, const Vec3& local, const Quat& turn, float radius) {
        Joint& out = hand.joints[static_cast<std::size_t>(joint)];
        out.position = grip.position + frame.rotate(local - palm + Vec3{0, kPalmRadius, 0});
        out.orientation = normalize(frame * turn);
        out.radius = radius;
    };
    // Per finger (index to little): the metacarpal's x and the three bone lengths past the knuckle.
    constexpr float kAcross[4] = {-0.022f, -0.003f, 0.016f, 0.033f};
    constexpr float kBones[4][3] = {
        {0.040f, 0.025f, 0.022f}, {0.045f, 0.028f, 0.023f}, {0.042f, 0.027f, 0.023f}, {0.033f, 0.021f, 0.021f}};
    Vec3 indexTip{};
    for (int f = 1; f < kFingers; ++f) {
        const int first = finger_first_joint(f);
        const float x = kAcross[f - 1] * mirror;
        place(first, {x * 0.6f, 0, 0.04f}, Quat{}, 0.016f);
        Vec3 at{x, 0, -0.028f};
        float bent = 0;
        for (int bone = 0; bone < 3; ++bone) {
            bent += curl[f] * 85.0f;
            const Quat turn = Quat::axis_angle_deg({1, 0, 0}, -bent);
            place(first + 1 + bone, at, turn, 0.011f - 0.0015f * static_cast<float>(bone));
            at = at + turn.rotate(Vec3{0, 0, -kBones[f - 1][bone]});
        }
        place(first + 4, at, Quat::axis_angle_deg({1, 0, 0}, -bent), 0.007f);
        if (f == 1) indexTip = at;
    }
    // The thumb, from its root out to the side; a pinch brings its tip to the index's.
    const Vec3 root{-0.025f * mirror, -0.008f, 0.035f};
    Vec3 tip = root + Vec3{-0.060f * mirror, -0.012f, -0.060f};
    if (gesture == Gesture::Pinch) tip = lerp(tip, indexTip + Vec3{-0.006f * mirror, 0, 0.004f}, t);
    if (gesture == Gesture::Fist) tip = lerp(tip, Vec3{-0.012f * mirror, -0.038f, -0.030f}, t);
    const Vec3 along = tip - root;
    const float yaw = degrees(det::atan2(-along.x, -along.z));
    const float pitch = degrees(det::atan2(along.y, std::sqrt(along.x * along.x + along.z * along.z)));
    const Quat turn = Quat::from_euler_deg({pitch, yaw, 0});
    constexpr float kThumbAt[4] = {0.0f, 0.45f, 0.75f, 1.0f};
    for (int i = 0; i < 4; ++i)
        place(finger_first_joint(0) + i, lerp(root, tip, kThumbAt[i]), turn, 0.018f - 0.0035f * static_cast<float>(i));
    place(kWrist, {0, 0, 0.065f}, Quat{}, 0.024f);
    place(kPalm, palm, Quat{}, kPalmRadius);
    return hand;
}

void complete_hand(HandState& hand, Hand side, bool asControllers, HandGestures& gestures) {
    if (hand.source != HandSource::Hand || !asControllers) gestures = {};
    if (hand.source != HandSource::Hand) return;
    const bool system = (hand.pinch & kPinchSystem) != 0, held = (hand.pinch & kPinchHeld) != 0;
    hand.controls = ControllerState{};
    if (asControllers) {
        const float pinch = pinch_strength(hand.joints, 1);
        hand.controls.trigger = gated(kPinchGate, pinch, gestures.pinching);
        if (system) {
            // The joints only say how near the pinch is, below what presses and what keeps a panel pressed.
            gestures.pinching = false;
            hand.controls.trigger = held ? 1.0f : kBelowSystemPress * unit(pinch);
        }
        hand.controls.grip = gated(kGrabGate, grab_strength(hand.joints), gestures.grabbing);
        gestures.touching = held || pinch >= (gestures.touching ? kTouchLeave : kTouchEnter);
        if (gestures.touching) hand.controls.buttons |= button_bit(Button::TriggerTouch);
    }
    if (!hand.grip.pose.positionValid && hand.joints.active) {
        const Joint& palm = hand.joints.joints[kPalm];
        hand.grip.pose = grip_from_palm(side, {palm.position, palm.orientation, true, true, true}, palm.radius);
    }
    if (!hand.aim.pose.positionValid) hand.aim.pose = hand_aim(hand.joints);
}

Pose quantised(const Pose& pose) {
    Pose out = pose;
    // What is not valid says nothing: zero, so that a recording has no need to keep it.
    if (!pose.positionValid) out.position = {};
    if (!pose.orientationValid) out.orientation = {};
    out.position = {round_to(out.position.x, 1e5), round_to(out.position.y, 1e5), round_to(out.position.z, 1e5)};
    out.orientation = {round_to(out.orientation.x, 1e5), round_to(out.orientation.y, 1e5),
                       round_to(out.orientation.z, 1e5), round_to(out.orientation.w, 1e5)};
    return out;
}

void quantise_hand(HandState& hand) {
    ControllerState& c = hand.controls;
    c.trigger = round_to(c.trigger, 1e4);
    c.grip = round_to(c.grip, 1e4);
    c.stick = {round_to(c.stick.x, 1e4), round_to(c.stick.y, 1e4)};
    c.pad = {round_to(c.pad.x, 1e4), round_to(c.pad.y, 1e4)};
    for (MovingPose* moving : {&hand.grip, &hand.aim}) {
        moving->pose = quantised(moving->pose);
        if (!moving->velocityValid) moving->velocity = {};
        if (!moving->angularValid) moving->angularVelocity = {};
        for (Vec3* v : {&moving->velocity, &moving->angularVelocity})
            *v = {round_to(v->x, 1e4), round_to(v->y, 1e4), round_to(v->z, 1e4)};
    }
    if (hand.joints.active) {
        const std::string radii = encode_radii(hand.joints);
        const std::string joints = encode_joints(hand.joints);
        decode_joints(joints, hand.joints);
        decode_radii(radii, hand.joints);
    } else {
        hand.joints = HandJoints{};
    }
}

std::string encode_joints(const HandJoints& hand) {
    crypto::Bytes out;
    out.reserve(kBlobBytes);
    const Vec3 at = hand.joints[kWrist].position;
    const Vec3 wrist{round_to(at.x, 1e5), round_to(at.y, 1e5), round_to(at.z, 1e5)};
    put32(out, wrist.x);
    put32(out, wrist.y);
    put32(out, wrist.z);
    for (const Joint& joint : hand.joints) {
        for (float d : {joint.position.x - wrist.x, joint.position.y - wrist.y, joint.position.z - wrist.z})
            put16(out, static_cast<std::uint16_t>(to_i16(static_cast<double>(d) / static_cast<double>(kPositionStep))));
        for (float q : {joint.orientation.x, joint.orientation.y, joint.orientation.z, joint.orientation.w})
            put16(out, static_cast<std::uint16_t>(to_i16(static_cast<double>(q) * 32767.0)));
    }
    return crypto::base64url_encode(out);
}

bool decode_joints(std::string_view text, HandJoints& hand) {
    if (text.size() > kBlobBytes * 2) return false;
    const Result<crypto::Bytes> bytes = crypto::base64url_decode(text);
    if (!bytes || bytes->size() != kBlobBytes) return false;
    const Vec3 wrist{get32(*bytes, 0), get32(*bytes, 4), get32(*bytes, 8)};
    if (!(std::abs(wrist.x) < 1e5f && std::abs(wrist.y) < 1e5f && std::abs(wrist.z) < 1e5f)) return false;
    for (std::size_t i = 0; i < hand.joints.size(); ++i) {
        const std::size_t at = 12 + i * kJointBytes;
        const auto number = [&](std::size_t k) {
            return static_cast<float>(static_cast<std::int16_t>(get16(*bytes, at + k * 2)));
        };
        Joint& joint = hand.joints[i];
        joint.position = {wrist.x + number(0) * kPositionStep, wrist.y + number(1) * kPositionStep,
                          wrist.z + number(2) * kPositionStep};
        joint.orientation = {number(3) / 32767.0f, number(4) / 32767.0f, number(5) / 32767.0f, number(6) / 32767.0f};
    }
    hand.active = true;
    return true;
}

std::string encode_radii(const HandJoints& hand) {
    crypto::Bytes out;
    out.reserve(kHandJoints * 2);
    for (const Joint& joint : hand.joints) {
        const float r = std::isfinite(joint.radius) ? std::clamp(joint.radius, 0.0f, 0.5f) : 0.0f;
        put16(out, static_cast<std::uint16_t>(std::round(r * kRadiusSteps)));
    }
    return crypto::base64url_encode(out);
}

bool decode_radii(std::string_view text, HandJoints& hand) {
    if (text.size() > kHandJoints * 4) return false;
    const Result<crypto::Bytes> bytes = crypto::base64url_decode(text);
    if (!bytes || bytes->size() != kHandJoints * 2) return false;
    for (std::size_t i = 0; i < hand.joints.size(); ++i)
        hand.joints[i].radius = static_cast<float>(get16(*bytes, i * 2)) / kRadiusSteps;
    return true;
}

}  // namespace fa::xr
