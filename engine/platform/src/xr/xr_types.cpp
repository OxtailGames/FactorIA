#include "fa/platform/xr_types.h"

namespace fa::xr {

std::string_view to_string(SessionState state) {
    switch (state) {
        case SessionState::Off: return "off";
        case SessionState::Waiting: return "waiting";
        case SessionState::Visible: return "visible";
        case SessionState::Focused: return "focused";
        case SessionState::Stopping: return "stopping";
        case SessionState::Lost: return "lost";
        case SessionState::Error: return "error";
    }
    return "off";
}

bool session_state_from_string(std::string_view text, SessionState& out) {
    for (int i = 0; i <= static_cast<int>(SessionState::Error); ++i) {
        const auto state = static_cast<SessionState>(i);
        if (to_string(state) == text) {
            out = state;
            return true;
        }
    }
    return false;
}

std::string_view to_string(Button button) {
    static constexpr std::string_view kNames[static_cast<int>(Button::Count)] = {
        "triggerTouch", "stickClick", "stickTouch",     "padClick", "padTouch",      "primary",
        "primaryTouch", "secondary",  "secondaryTouch", "menu",     "thumbrestTouch"};
    return button < Button::Count ? kNames[static_cast<std::size_t>(button)] : std::string_view();
}

std::string_view to_string(Hand hand) { return hand == Hand::Left ? "left" : "right"; }

std::string_view to_string(HandSource source) {
    switch (source) {
        case HandSource::None: return "none";
        case HandSource::Controller: return "controller";
        case HandSource::Hand: return "hand";
    }
    return "none";
}

bool hand_source_from_string(std::string_view text, HandSource& out) {
    for (int i = 0; i <= static_cast<int>(HandSource::Hand); ++i) {
        const auto source = static_cast<HandSource>(i);
        if (to_string(source) == text) {
            out = source;
            return true;
        }
    }
    return false;
}

std::string_view hand_joint_name(int joint) {
    static constexpr std::string_view kNames[kHandJoints] = {"palm",
                                                             "wrist",
                                                             "thumbMetacarpal",
                                                             "thumbProximal",
                                                             "thumbDistal",
                                                             "thumbTip",
                                                             "indexMetacarpal",
                                                             "indexProximal",
                                                             "indexIntermediate",
                                                             "indexDistal",
                                                             "indexTip",
                                                             "middleMetacarpal",
                                                             "middleProximal",
                                                             "middleIntermediate",
                                                             "middleDistal",
                                                             "middleTip",
                                                             "ringMetacarpal",
                                                             "ringProximal",
                                                             "ringIntermediate",
                                                             "ringDistal",
                                                             "ringTip",
                                                             "littleMetacarpal",
                                                             "littleProximal",
                                                             "littleIntermediate",
                                                             "littleDistal",
                                                             "littleTip"};
    return joint >= 0 && joint < kHandJoints ? kNames[joint] : std::string_view();
}

namespace {

bool same(const Vec2& a, const Vec2& b) { return a.x == b.x && a.y == b.y; }
bool same(const Vec3& a, const Vec3& b) { return a.x == b.x && a.y == b.y && a.z == b.z; }
bool same(const Quat& a, const Quat& b) { return a.x == b.x && a.y == b.y && a.z == b.z && a.w == b.w; }
bool same(const Pose& a, const Pose& b) {
    return same(a.position, b.position) && same(a.orientation, b.orientation) && a.positionValid == b.positionValid &&
           a.orientationValid == b.orientationValid && a.tracked == b.tracked;
}

}  // namespace

bool operator==(const ControllerState& a, const ControllerState& b) {
    return a.buttons == b.buttons && a.trigger == b.trigger && a.grip == b.grip && same(a.stick, b.stick) &&
           same(a.pad, b.pad);
}

bool operator==(const MovingPose& a, const MovingPose& b) {
    return same(a.pose, b.pose) && same(a.velocity, b.velocity) && same(a.angularVelocity, b.angularVelocity) &&
           a.velocityValid == b.velocityValid && a.angularValid == b.angularValid;
}

bool operator==(const HandJoints& a, const HandJoints& b) {
    if (a.active != b.active) return false;
    if (!a.active) return true;  // the joints of a hand nobody sees say nothing
    for (std::size_t i = 0; i < a.joints.size(); ++i) {
        const Joint &x = a.joints[i], &y = b.joints[i];
        if (!same(x.position, y.position) || !same(x.orientation, y.orientation) || x.radius != y.radius) return false;
    }
    return true;
}

bool operator==(const HandState& a, const HandState& b) {
    return a.source == b.source && a.pinch == b.pinch && a.controls == b.controls && a.grip == b.grip && a.aim == b.aim &&
           a.joints == b.joints;
}

namespace {

constexpr std::string_view kNeeds[] = {"room", "anchors"};
constexpr std::string_view kAccesses[] = {"notAsked", "asking", "granted", "refused", "unavailable"};

}  // namespace

std::string_view to_string(Need need) { return kNeeds[static_cast<std::size_t>(need)]; }
std::string_view to_string(Access access) { return kAccesses[static_cast<std::size_t>(access)]; }

bool need_from_string(std::string_view text, Need& out) {
    for (std::size_t i = 0; i < std::size(kNeeds); ++i)
        if (text == kNeeds[i]) {
            out = static_cast<Need>(i);
            return true;
        }
    return false;
}

bool access_from_string(std::string_view text, Access& out) {
    for (std::size_t i = 0; i < std::size(kAccesses); ++i)
        if (text == kAccesses[i]) {
            out = static_cast<Access>(i);
            return true;
        }
    return false;
}

bool operator==(const Tracking& a, const Tracking& b) {
    return a.state == b.state && a.floorOrigin == b.floorOrigin && a.closedByRuntime == b.closedByRuntime &&
           same(a.head, b.head) && a.boundsWidth == b.boundsWidth && a.boundsDepth == b.boundsDepth &&
           a.recentred == b.recentred && a.access == b.access && a.hands[0] == b.hands[0] && a.hands[1] == b.hands[1] &&
           same(a.gaze, b.gaze);
}

}  // namespace fa::xr
