// The controllers, hands and gaze of one OpenXR session (docs/design/XR.md, "Controllers, hands and gaze"): one action
// set made from the controls the engine knows (never from the game's action names, so a rebinding needs no new
// session), suggested bindings for the common controllers, and hand and eye tracking where the headset has them.
#pragma once

#include <array>

#include "fa/platform/openxr_input.h"
#include "fa/platform/xr.h"
#include "fa/platform/xr_runtime.h"

namespace fa::xr {

// The pose of a location or a view: what a runtime does not call valid, or what is not finite, stays at identity.
Pose pose_from(const openxr::XrPosef& pose, openxr::XrFlags64 flags);

class SessionInput {
public:
    // The instance extensions this uses when the runtime has them.
    static void add_extensions(const SessionOptions& options, std::vector<std::string>& optional);
    // Creates the actions, suggests the bindings, attaches them (once per session) and starts hand and eye tracking.
    // A runtime that refuses any of it leaves the session without that part: Info says which and why.
    void create(Runtime& rt, openxr::XrSession session, openxr::XrSystemId system, const SessionOptions& options,
                Info& info);
    void destroy(Runtime& rt);  // before the session and the instance go
    // What the hands and the eyes do at `time`, in the space `origin`. Without the input focus every control reads as
    // zero and every pose as lost. False when the session or the instance is gone (`lost` says which call found out).
    bool sample(Runtime& rt, openxr::XrSpace origin, openxr::XrTime time, FrameData& data, openxr::XrResult& lost);
    void read_profiles(Runtime& rt, Info& info);  // after XrEventDataInteractionProfileChanged
    void haptic(Runtime& rt, Hand hand, float amplitude, float seconds, float frequency);
    void stop_haptics(Runtime& rt, Hand hand);

private:
    enum Action : int {
        kTrigger,
        kTriggerTouch,
        kGrip,
        kStick,
        kStickClick,
        kStickTouch,
        kPad,
        kPadClick,
        kPadTouch,
        kPrimary,
        kPrimaryTouch,
        kSecondary,
        kSecondaryTouch,
        kMenu,
        kThumbrestTouch,
        kGripPose,
        kAimPose,
        kHaptic,
        kGazePose,
        kActionCount
    };
    struct Functions {
#define FA_XR_MEMBER(name, params) openxr::PFN_##name name = nullptr;
        FA_XR_INPUT_FUNCTIONS(FA_XR_MEMBER)
        FA_XR_HAND_FUNCTIONS(FA_XR_MEMBER)
#undef FA_XR_MEMBER
    };

    bool load(Runtime& rt);
    bool create_actions(Runtime& rt, Info& info);
    void suggest(Runtime& rt);
    void create_hand_trackers(Runtime& rt, Info& info);
    ControllerState controls(int hand, bool& active) const;
    bool locate(Runtime& rt, openxr::XrSpace space, openxr::XrSpace origin, openxr::XrTime time, MovingPose& out,
                openxr::XrResult& lost) const;
    // `fromController`: the runtime says it worked the joints out from the controller the hand holds.
    bool locate_joints(Runtime& rt, int hand, openxr::XrSpace origin, openxr::XrTime time, HandState& out,
                       bool& fromController, openxr::XrResult& lost) const;

    Functions fn_;
    openxr::XrSession session_{};
    openxr::XrActionSet set_{};
    std::array<openxr::XrAction, kActionCount> actions_{};
    std::array<openxr::XrPath, kHandCount> handPaths_{};
    std::array<openxr::XrSpace, kHandCount> gripSpaces_{}, aimSpaces_{};
    openxr::XrSpace gazeSpace_{};
    std::array<openxr::XrHandTrackerEXT, kHandCount> trackers_{};
    std::array<bool, kHandCount> sourced_{};  // the tracker says what its joints come from
    std::array<bool, kHandCount>
        simpleProfile_{};  // the runtime binds the hand to the simple controller, or to nothing
    bool attached_ = false, eyes_ = false;
};

#if defined(__ANDROID__)
// Asks the player for the permissions of the hand joints (`hands`) and of the eye gaze (`eyes`) that the manifest
// declares and the app does not have yet. The answer counts from the next session on where the runtime reads it at the
// session's start.
void ask_headset_permissions(bool hands, bool eyes);
// The same for the room or the anchors: asks the first time and says where the answer stands, read about once a second.
// Refused is the player's "no", or no answer for a minute; a later grant in the system's settings is still seen.
Access headset_access(Need need);
#endif

}  // namespace fa::xr
