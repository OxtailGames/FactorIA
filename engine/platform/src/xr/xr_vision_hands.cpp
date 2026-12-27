// ARKit's hands, the system's pinches and spatial controllers as the engine's hands (xr_vision.h).
#include <algorithm>
#include <cmath>
#include <utility>

#include "fa/platform/xr_hands.h"
#include "xr/xr_vision.h"

namespace fa::xr::vision {
namespace {

// Where the grip of a pinch with a ray and nothing else is: this far along the ray from where it starts.
constexpr float kBlindReach = 0.45f;
constexpr std::uint64_t kCancelAll = ~std::uint64_t{0};
constexpr std::size_t kMaxEvents = 256;
constexpr std::size_t kMaxCut = 16;

bool finite(Vec3 v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }
bool finite(const Mat4& m) {
    return std::all_of(std::begin(m.m), std::end(m.m), [](float v) { return std::isfinite(v); });
}

Pose valid_pose(Vec3 position, Quat orientation) {
    Pose pose;
    pose.position = position;
    pose.orientation = orientation;
    pose.positionValid = pose.orientationValid = pose.tracked = true;
    return pose;
}

Pose pose_from(const Mat4& m, Vec3 centre) {
    return valid_pose(Vec3{m.at(3, 0), m.at(3, 1), m.at(3, 2)} - centre, rotation_of(m));
}

// Metres from the joint to the skin, of an adult hand: ARKit does not measure them.
float radius_of(int joint) {
    if (joint == kPalm) return 0.025f;
    if (joint == kWrist) return 0.022f;
    if (joint < finger_first_joint(1)) {
        constexpr float kThumb[4] = {0.019f, 0.015f, 0.012f, 0.009f};
        return kThumb[joint - finger_first_joint(0)];
    }
    constexpr float kFinger[5] = {0.019f, 0.012f, 0.009f, 0.008f, 0.007f};
    const int along = (joint - finger_first_joint(1)) % 5;
    const bool little = joint >= finger_first_joint(4);
    return kFinger[along] * (little ? 0.9f : 1.0f);
}

}  // namespace

Quat rotation_of(const Mat4& m) {
    const float r00 = m.at(0, 0), r01 = m.at(1, 0), r02 = m.at(2, 0);
    const float r10 = m.at(0, 1), r11 = m.at(1, 1), r12 = m.at(2, 1);
    const float r20 = m.at(0, 2), r21 = m.at(1, 2), r22 = m.at(2, 2);
    const auto twice_root = [](float v) { return 2.0f * std::sqrt(std::max(v, 1e-12f)); };
    if (const float trace = r00 + r11 + r22; trace > 0) {
        const float s = twice_root(trace + 1.0f);
        return normalize(Quat{(r21 - r12) / s, (r02 - r20) / s, (r10 - r01) / s, 0.25f * s});
    }
    if (r00 > r11 && r00 > r22) {
        const float s = twice_root(1.0f + r00 - r11 - r22);
        return normalize(Quat{0.25f * s, (r01 + r10) / s, (r02 + r20) / s, (r21 - r12) / s});
    }
    if (r11 > r22) {
        const float s = twice_root(1.0f + r11 - r00 - r22);
        return normalize(Quat{(r01 + r10) / s, 0.25f * s, (r12 + r21) / s, (r02 - r20) / s});
    }
    const float s = twice_root(1.0f + r22 - r00 - r11);
    return normalize(Quat{(r02 + r20) / s, (r12 + r21) / s, 0.25f * s, (r10 - r01) / s});
}

Quat look(Vec3 forward, Vec3 up) {
    if (!finite(forward) || !(length(forward) > 1e-6f)) return Quat{};
    const Vec3 z = normalize(forward * -1.0f);
    Vec3 x = cross(up, z);
    if (!(length(x) > 1e-5f)) x = cross(std::fabs(z.x) < 0.9f ? Vec3{1, 0, 0} : Vec3{0, 0, 1}, z);
    x = normalize(x);
    const Vec3 y = cross(z, x);
    Mat4 basis = Mat4::identity();
    const Vec3 columns[3] = {x, y, z};
    for (int c = 0; c < 3; ++c) {
        basis.m[c * 4] = columns[c].x;
        basis.m[c * 4 + 1] = columns[c].y;
        basis.m[c * 4 + 2] = columns[c].z;
    }
    return rotation_of(basis);
}

HandJoints hand_joints(const RawHand& raw, Hand side, Vec3 centre) {
    HandJoints out;
    if (!raw.present || !finite(raw.originFromAnchor) ||
        !std::all_of(raw.joints.begin(), raw.joints.end(), [](Vec3 v) { return finite(v); }))
        return out;
    std::array<Vec3, kHandJoints> at{};
    const auto from = [&](int arkit) {
        return raw.originFromAnchor.transform_point(raw.joints[static_cast<std::size_t>(arkit)]) - centre;
    };
    const auto joint = [&at](int i) -> Vec3& { return at[static_cast<std::size_t>(i)]; };
    joint(kWrist) = from(kArkitWrist);
    for (int i = 0; i < finger_joint_count(0); ++i) joint(finger_first_joint(0) + i) = from(kArkitThumbKnuckle + i);
    for (int f = 1; f < kFingers; ++f)
        for (int i = 0; i < finger_joint_count(f); ++i)
            joint(finger_first_joint(f) + i) = from(kArkitIndexMetacarpal + (f - 1) * 5 + i);
    const int middle = finger_first_joint(2);
    joint(kPalm) = lerp(joint(middle), joint(middle + 1), 0.5f);

    // Out of the back of the hand: across the knuckles by along the middle finger's first bone.
    const Vec3 along = joint(middle + 1) - joint(middle);
    const Vec3 across = joint(finger_first_joint(4) + 1) - joint(finger_first_joint(1) + 1);
    const Vec3 up = cross(across, along) * (side == Hand::Right ? 1.0f : -1.0f);
    const auto turn = [&](int i, Vec3 bone) {
        Joint& j = out.joints[static_cast<std::size_t>(i)];
        j.position = joint(i);
        j.orientation = look(bone, up);
        j.radius = radius_of(i);
    };
    turn(kPalm, along);
    turn(kWrist, joint(middle + 1) - joint(kWrist));
    for (int f = 0; f < kFingers; ++f) {
        const int first = finger_first_joint(f), last = first + finger_joint_count(f) - 1;
        for (int i = first; i <= last; ++i) turn(i, i < last ? joint(i + 1) - joint(i) : joint(i) - joint(i - 1));
    }
    out.active = true;
    return out;
}

void PinchQueue::push(const PinchEvent& event) {
    std::lock_guard lock(mutex_);
    // Of a held pinch the first event matters (where it began) and the newest one: those between are not kept, but for
    // a ray or a pose that the newest lacks.
    const auto held = [&](const PinchEvent& e) { return e.id == event.id && e.phase == PinchEvent::Phase::Active; };
    const std::size_t n = events_.size();
    if (n >= 2 && event.phase == PinchEvent::Phase::Active && held(events_[n - 1]) && held(events_[n - 2])) {
        const PinchEvent last = std::exchange(events_.back(), event);
        PinchEvent& now = events_.back();
        if (last.hasRay && !now.hasRay) {
            now.hasRay = true;
            now.rayOrigin = last.rayOrigin;
            now.rayDirection = last.rayDirection;
        }
        if (last.hasPose && !now.hasPose) {
            now.hasPose = true;
            now.position = last.position;
            now.orientation = last.orientation;
        }
        return;
    }
    if (events_.size() >= kMaxEvents) {
        events_.clear();
        overflowed_ = true;
    }
    events_.push_back(event);
}

std::vector<PinchEvent> PinchQueue::take() {
    std::lock_guard lock(mutex_);
    std::vector<PinchEvent> out = std::move(events_);
    events_.clear();
    if (overflowed_) {
        PinchEvent cancel;
        cancel.id = kCancelAll;
        cancel.phase = PinchEvent::Phase::Cancelled;
        out.insert(out.begin(), cancel);
        overflowed_ = false;
    }
    return out;
}

PinchQueue& pinch_queue() {
    static PinchQueue queue;
    return queue;
}

void Hands::reset() {
    slots_ = {};
    pending_.clear();
    cut_.clear();
}

// The system may still tell of a pinch that was let go: a late end must not click, nor its next event be a new pinch.
void Hands::forget(std::uint64_t id) {
    if (std::find(cut_.begin(), cut_.end(), id) != cut_.end()) return;
    if (cut_.size() >= kMaxCut) cut_.pop_front();
    cut_.push_back(id);
}

void Hands::let_go() {
    for (const PinchEvent& e : pending_) {
        if (e.id == kCancelAll) continue;
        if (e.phase == PinchEvent::Phase::Active)
            forget(e.id);
        else
            std::erase(cut_, e.id);
    }
    pending_.clear();
    PinchEvent cancel;
    cancel.id = kCancelAll;
    cancel.phase = PinchEvent::Phase::Cancelled;
    pending_.push_back(cancel);
}

void Hands::push(const std::vector<PinchEvent>& events) {
    for (const PinchEvent& e : events) {
        if (pending_.size() >= kMaxEvents) {  // nobody read them for long: nothing of them can be trusted
            reset();
            return;
        }
        pending_.push_back(e);
    }
}

void Hands::update(Slot& slot, const PinchEvent& e) {
    if (e.hasRay && !slot.hasRay && finite(e.rayOrigin) && finite(e.rayDirection) && length(e.rayDirection) > 1e-6f) {
        slot.hasRay = true;  // the first one stays: it is where the eyes were when the fingers met
        slot.rayOrigin = e.rayOrigin;
        slot.rayDirection = normalize(e.rayDirection);
    }
    if (e.hasPose && finite(e.position)) {
        if (!slot.hasPose) slot.start = e.position;
        slot.hasPose = true;
        slot.position = e.position;
        slot.orientation = normalize(e.orientation);
    }
}

// Takes the queued events in order, up to the first that would change a hand twice in one frame: so a pinch that began
// and ended between two frames is held for one and released on the next.
void Hands::apply_events(const std::array<RawController, 2>& controllers, const Pose& head, Vec3 centre) {
    for (Slot& s : slots_)
        if (s.ending) s = {};
    bool changed[2] = {false, false};
    while (!pending_.empty()) {
        const PinchEvent e = pending_.front();
        if (e.id == kCancelAll && e.phase == PinchEvent::Phase::Cancelled) {
            for (Slot& s : slots_)
                if (s.active) {
                    if (!s.ending) forget(s.id);
                    s.ending = true;
                    s.hasRay = false;
                }
            pending_.pop_front();
            continue;
        }
        if (std::find(cut_.begin(), cut_.end(), e.id) != cut_.end()) {
            if (e.phase != PinchEvent::Phase::Active) std::erase(cut_, e.id);
            pending_.pop_front();
            continue;
        }
        int side = -1;
        for (int i = 0; i < 2; ++i)
            if (slots_[static_cast<std::size_t>(i)].active && slots_[static_cast<std::size_t>(i)].id == e.id) side = i;
        if (side < 0) {
            if (e.phase == PinchEvent::Phase::Cancelled) {
                pending_.pop_front();
                continue;
            }
            if (e.chirality == 1 || e.chirality == 2) {
                side = e.chirality - 1;
            } else {  // by which side of the head it is on
                const Vec3 where = (e.hasPose ? e.position : e.rayOrigin + e.rayDirection) - centre;
                const Quat facing = head.orientationValid ? head.orientation : Quat{};
                const Vec3 local = facing.conjugate().rotate(where - (head.positionValid ? head.position : Vec3{}));
                side = local.x < 0 ? 0 : 1;
                const Slot& other = slots_[static_cast<std::size_t>(1 - side)];
                if (slots_[static_cast<std::size_t>(side)].active && !other.active) side = 1 - side;
                // The hand that holds a controller is not the one pinching.
                if (controllers[static_cast<std::size_t>(side)].present &&
                    !controllers[static_cast<std::size_t>(1 - side)].present)
                    side = 1 - side;
            }
            Slot& free = slots_[static_cast<std::size_t>(side)];
            if (free.active) {
                const bool soon =
                    free.ending || (e.chirality == 0 && slots_[static_cast<std::size_t>(1 - side)].ending);
                if (soon) break;
                pending_.pop_front();  // a hand pinches once
                continue;
            }
            free = {};
            free.active = true;
            free.id = e.id;
            update(free, e);
            changed[side] = true;
            if (e.phase != PinchEvent::Phase::Ended) pending_.pop_front();  // else it ends on the next frame
            continue;
        }
        Slot& s = slots_[static_cast<std::size_t>(side)];
        if (e.phase == PinchEvent::Phase::Active) {
            if (!s.ending) update(s, e);
            pending_.pop_front();
            continue;
        }
        if (changed[side]) break;
        changed[side] = true;
        update(s, e);
        s.ending = true;
        if (e.phase == PinchEvent::Phase::Cancelled) s.hasRay = false;  // no ray: nothing is clicked
        pending_.pop_front();
    }
}

std::array<HandState, 2> Hands::frame(const std::array<RawHand, 2>& raw,
                                      const std::array<RawController, 2>& controllers, const Pose& head, Vec3 centre) {
    apply_events(controllers, head, centre);
    std::array<HandState, 2> out;
    for (std::size_t i = 0; i < 2; ++i) {
        const Hand side = i == 0 ? Hand::Left : Hand::Right;
        HandState& hand = out[i];
        const RawController& held = controllers[i];
        if (held.present && finite(held.originFromGrip) && finite(held.originFromAim)) {
            hand.source = HandSource::Controller;
            hand.controls = held.controls;
            hand.grip.pose = pose_from(held.originFromGrip, centre);
            hand.aim.pose = pose_from(held.originFromAim, centre);
            if (held.velocityValid && finite(held.velocity) && finite(held.angularVelocity)) {
                hand.grip.velocity = hand.aim.velocity = held.velocity;
                hand.grip.angularVelocity = hand.aim.angularVelocity = held.angularVelocity;
                hand.grip.velocityValid = hand.aim.velocityValid = true;
                hand.grip.angularValid = hand.aim.angularValid = true;
            }
            continue;
        }
        Slot& slot = slots_[i];
        const HandJoints joints = hand_joints(raw[i], side, centre);
        if (!joints.active && !slot.active) continue;
        hand.source = HandSource::Hand;
        hand.joints = joints;
        hand.pinch = kPinchSystem;
        if (!slot.active) continue;
        if (!slot.ending) hand.pinch |= kPinchHeld;
        const Vec3 moved = slot.hasPose ? slot.position - slot.start : Vec3{};
        if (slot.hasRay) {
            hand.pinch |= kPinchRay;
            hand.aim.pose = valid_pose(slot.rayOrigin + moved - centre, look(slot.rayDirection));
        }
        const Vec3 fingers = slot.position - centre;
        if (joints.active) {
            // complete_hand makes the grip from the palm; how it lies from the fingers is kept for when they are lost.
            const Joint& palm = joints.joints[kPalm];
            const Pose grip = grip_from_palm(side, valid_pose(palm.position, palm.orientation), palm.radius);
            if (slot.hasPose) slot.gripOffset = grip.position - fingers;
        } else if (slot.hasPose) {
            hand.grip.pose = valid_pose(fingers + slot.gripOffset, slot.orientation);
        } else if (slot.hasRay) {
            hand.grip.pose =
                valid_pose(slot.rayOrigin + slot.rayDirection * kBlindReach - centre, look(slot.rayDirection));
        }
    }
    return out;
}

}  // namespace fa::xr::vision
