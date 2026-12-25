// The values of a headset that the rest of the engine passes around (docs/design/XR.md): what a session is doing, a
// pose, and what one frame of a game knows of the headset. fa/platform/xr.h has the session that produces them.
//
// Space: metres, right handed, +Y up, -Z forward, the engine's own axes (fa/core/math.h).
#pragma once

#include <array>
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

// ---------------------------------------------------------------------------
// Controllers, hands and gaze (docs/XR.md, "Controllers and hands")
// ---------------------------------------------------------------------------
enum class Hand : u8 { Left, Right };
inline constexpr int kHandCount = 2;
std::string_view to_string(Hand hand);  // "left", "right"

// The digital controls of a controller, as bits of ControllerState::buttons.
enum class Button : u8 {
    TriggerTouch,  // a finger rests on the trigger
    StickClick,
    StickTouch,
    PadClick,  // the trackpad
    PadTouch,
    Primary,  // the lower face button (X on the left, A on the right)
    PrimaryTouch,
    Secondary,  // the upper face button (Y on the left, B on the right)
    SecondaryTouch,
    Menu,
    ThumbrestTouch,
    Count
};
inline constexpr u32 button_bit(Button b) { return 1u << static_cast<u32>(b); }
std::string_view to_string(Button button);  // "triggerTouch", "stickClick", ... "thumbrestTouch"; "" out of range

// What one hand's controller (or tracked hand) says. A control the device has not reads as zero.
struct ControllerState {
    u32 buttons = 0;    // button_bit() of each held or touched
    float trigger = 0;  // 0..1
    float grip = 0;     // 0..1
    Vec2 stick;         // -1..1, +y up (away from the player)
    Vec2 pad;           // the trackpad, -1..1, +y up

    bool down(Button b) const { return (buttons & button_bit(b)) != 0; }
};
bool operator==(const ControllerState& a, const ControllerState& b);

// A pose with how fast it moves (throwing needs it).
struct MovingPose {
    Pose pose;
    Vec3 velocity{};         // metres per second
    Vec3 angularVelocity{};  // radians per second, around the origin's axes
    bool velocityValid = false;
    bool angularValid = false;
};
bool operator==(const MovingPose& a, const MovingPose& b);

// The joints of a tracked hand, in the order of XR_EXT_hand_tracking: palm, wrist, thumb (metacarpal, proximal,
// distal, tip), then index, middle, ring and little (metacarpal, proximal, intermediate, distal, tip).
inline constexpr int kHandJoints = 26;
std::string_view hand_joint_name(int joint);  // "palm", "wrist", "thumbMetacarpal", ... "littleTip"; "" out of range

struct Joint {
    Vec3 position{};  // metres from the origin
    Quat orientation{};
    float radius = 0;  // metres
};

struct HandJoints {
    bool active = false;  // the runtime sees the hand; false: `joints` says nothing
    std::array<Joint, kHandJoints> joints{};
};
bool operator==(const HandJoints& a, const HandJoints& b);

// What gives a hand its controls and poses now.
enum class HandSource : u8 {
    None,        // nothing: no controller in the hand (or it sleeps) and no hand seen
    Controller,  // a controller
    Hand,        // the hand itself (hand tracking): the trigger is the pinch and the grip the closed hand
};
std::string_view to_string(HandSource source);  // "none", "controller", "hand"
bool hand_source_from_string(std::string_view text, HandSource& out);

// A system with its own pinch gesture (visionOS's look and pinch) says when a bare hand presses, in HandState::pinch:
// the joints then press nothing, so one pinch is never taken twice. kPinchSystem: it does (0: the joints say, as with
// every other provider). kPinchHeld: it is pinched now. kPinchRay: `aim` is the ray of that pinch, moved by the hand
// since it began; without it there is no far ray, and so no hover before a pinch. It stays on the frame the pinch ends.
inline constexpr u8 kPinchSystem = 1, kPinchHeld = 2, kPinchRay = 4;

struct HandState {
    HandSource source = HandSource::None;
    u8 pinch = 0;  // kPinch* bits
    ControllerState controls;
    MovingPose grip;    // where the hand holds: the pose of an object in the fist
    MovingPose aim;     // where the hand points: -Z of the pose is the ray
    HandJoints joints;  // only with hand tracking
};
bool operator==(const HandState& a, const HandState& b);

// What of the player's room a game needs their permission for, and where that stands (docs/XR_MIXED_REALITY.md,
// "Permissions"). NotAsked: the game has not used it, so the player was asked nothing.
enum class Need : u8 { Room, Anchors };
inline constexpr std::size_t kNeedCount = 2;
enum class Access : u8 { NotAsked, Asking, Granted, Refused, Unavailable };
std::string_view to_string(Need need);      // "room", "anchors"
std::string_view to_string(Access access);  // "notAsked", "asking", "granted", "refused", "unavailable"
bool need_from_string(std::string_view text, Need& out);
bool access_from_string(std::string_view text, Access& out);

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
    u32 recentred = 0;                          // times the player (or xr.recenter) recentred since the headset started
    std::array<Access, kNeedCount> access{};    // by Need
    std::array<HandState, kHandCount> hands{};  // left, right
    Pose
        gaze;  // where the eyes look (factoria.json "xr": {"eyeGaze"}): from the head along -Z. Never saved in a replay
};
bool operator==(const Tracking& a, const Tracking& b);
inline bool operator!=(const Tracking& a, const Tracking& b) { return !(a == b); }

}  // namespace fa::xr
