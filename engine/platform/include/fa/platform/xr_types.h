// The values of a headset that the rest of the engine passes around (docs/design/XR.md): what a session is doing, a
// pose, and what one frame of a game knows of the headset. fa/platform/xr.h has the session that produces them.
//
// Space: metres, right handed, +Y up, -Z forward, the engine's own axes (fa/core/math.h).
#pragma once

#include <string_view>

#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa::xr {

// What a session is doing, as the game sees it.
enum class SessionState : u8 {
    Off,       // no session
    Waiting,   // there is a session and the headset shows nothing of the game yet (or any more: it is asleep)
    Visible,   // the game is on the display but does not have the input (a system menu is over it)
    Focused,   // the game is on the display and has the input
    Stopping,  // the runtime, or stop(), is ending the session
    Lost,      // the runtime or the headset went away; start() may be called again
    Error,     // the session failed; error() says why and start() may be called again
};
std::string_view to_string(SessionState state);  // "off", "waiting", "visible", ...
bool session_state_from_string(std::string_view text, SessionState& out);

struct Pose {
    Vec3 position{};  // metres from the origin
    Quat orientation{};
    bool positionValid = false;
    bool orientationValid = false;
    bool tracked = false;  // both come from tracking now, not from a guess
};

// What one frame of the game knows of the headset. It is an input like a key or a stick: fa::Input holds it
// (Input::xr_tracking), the recorder writes it into a replay, and a snapshot of the game keeps it. Simulation reads
// this and nothing else of the headset, so a replay runs the same with no headset at all.
struct Tracking {
    SessionState state = SessionState::Off;
    bool floorOrigin = false;      // y = 0 of the poses is the floor under the player
    bool closedByRuntime = false;  // the session ended from the headset's menu, not by the game
    Pose head;                     // local to the origin
    float boundsWidth = 0;         // the room the player marked, metres (0: the runtime has none)
    float boundsDepth = 0;
    u32 recentred = 0;  // times the player (or xr.recenter) recentred since the headset started
};
bool operator==(const Tracking& a, const Tracking& b);
inline bool operator!=(const Tracking& a, const Tracking& b) { return !(a == b); }

}  // namespace fa::xr
