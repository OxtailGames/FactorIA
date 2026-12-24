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

namespace {

bool same(const Vec3& a, const Vec3& b) { return a.x == b.x && a.y == b.y && a.z == b.z; }
bool same(const Quat& a, const Quat& b) { return a.x == b.x && a.y == b.y && a.z == b.z && a.w == b.w; }

}  // namespace

bool operator==(const Tracking& a, const Tracking& b) {
    return a.state == b.state && a.floorOrigin == b.floorOrigin && a.closedByRuntime == b.closedByRuntime &&
           same(a.head.position, b.head.position) && same(a.head.orientation, b.head.orientation) &&
           a.head.positionValid == b.head.positionValid && a.head.orientationValid == b.head.orientationValid &&
           a.head.tracked == b.head.tracked && a.boundsWidth == b.boundsWidth && a.boundsDepth == b.boundsDepth &&
           a.recentred == b.recentred;
}

}  // namespace fa::xr
