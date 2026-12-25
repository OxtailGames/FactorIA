#include "xr/xr_input.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <string>
#include <vector>

#include "fa/core/log.h"
#include "fa/platform/xr_hands.h"

namespace fa::xr {

using namespace fa::openxr;

namespace {

float finite_or_zero(float v) { return std::isfinite(v) ? v : 0.0f; }
float unit(float v) { return std::clamp(finite_or_zero(v), 0.0f, 1.0f); }
float axis(float v) { return std::clamp(finite_or_zero(v), -1.0f, 1.0f); }
Vec3 vec(const XrVector3f& v) { return {finite_or_zero(v.x), finite_or_zero(v.y), finite_or_zero(v.z)}; }

template <std::size_t N>
void copy_name(char (&out)[N], const char* text) {
    std::strncpy(out, text, N - 1);
    out[N - 1] = '\0';
}

// Which hands a suggested binding is for.
constexpr int kLeft = 1, kRight = 2, kBoth = 3;

struct Suggestion {
    int action;
    const char* component;  // after /user/hand/<side>
    int hands;
};

}  // namespace

Pose pose_from(const XrPosef& p, XrFlags64 flags) {
    Pose pose;
    const Vec3 position{p.position.x, p.position.y, p.position.z};
    const Quat orientation{p.orientation.x, p.orientation.y, p.orientation.z, p.orientation.w};
    const float length = orientation.x * orientation.x + orientation.y * orientation.y + orientation.z * orientation.z +
                         orientation.w * orientation.w;
    if ((flags & XR_SPACE_LOCATION_POSITION_VALID_BIT) != 0 && std::isfinite(position.x) && std::isfinite(position.y) &&
        std::isfinite(position.z)) {
        pose.position = position;
        pose.positionValid = true;
    }
    // Runtimes give quaternions that are a little off unit length, which would scale what is turned by them.
    if ((flags & XR_SPACE_LOCATION_ORIENTATION_VALID_BIT) != 0 && std::isfinite(length) && length > 0.5f) {
        pose.orientation = normalize(orientation);
        pose.orientationValid = true;
    }
    pose.tracked = pose.positionValid && pose.orientationValid &&
                   (flags & XR_SPACE_LOCATION_ORIENTATION_TRACKED_BIT) != 0 &&
                   (flags & XR_SPACE_LOCATION_POSITION_TRACKED_BIT) != 0;
    return pose;
}

void SessionInput::add_extensions(const SessionOptions& options, std::vector<std::string>& optional) {
    if (options.handTracking) {
        optional.emplace_back(XR_EXT_HAND_TRACKING_EXTENSION_NAME);
        optional.emplace_back(XR_EXT_HAND_TRACKING_DATA_SOURCE_EXTENSION_NAME);
    }
    if (options.eyeGaze) optional.emplace_back(XR_EXT_EYE_GAZE_EXTENSION_NAME);
    optional.emplace_back(XR_FB_TOUCH_PRO_EXTENSION_NAME);
    optional.emplace_back(XR_META_TOUCH_PLUS_EXTENSION_NAME);
}

bool SessionInput::load(Runtime& rt) {
    bool all = true;
#define FA_XR_LOAD(name, params)                                                                                       \
    fn_.name = reinterpret_cast<PFN_##name>(rt.lookup(#name));                                                         \
    all = all && fn_.name != nullptr;
    FA_XR_INPUT_FUNCTIONS(FA_XR_LOAD)
#undef FA_XR_LOAD
    return all;
}

void SessionInput::create(Runtime& rt, XrSession session, XrSystemId system, const SessionOptions& options,
                          Info& info) {
    session_ = session;
    if (!load(rt)) {
        info.inputProblem = "the OpenXR runtime " + rt.name + " lacks the functions of its actions";
        FA_WARN("xr", "{}", info.inputProblem);
        return;
    }

    // What the headset itself can do, past what the runtime's extensions offer.
    const bool handsOffered = options.handTracking && rt.has(XR_EXT_HAND_TRACKING_EXTENSION_NAME);
    const bool eyesOffered = options.eyeGaze && rt.has(XR_EXT_EYE_GAZE_EXTENSION_NAME);
#if defined(__ANDROID__)
    ask_headset_permissions(handsOffered, eyesOffered);
#endif
    XrSystemHandTrackingPropertiesEXT handProperties{XR_TYPE_SYSTEM_HAND_TRACKING_PROPERTIES_EXT, nullptr, 0};
    XrSystemEyeGazeInteractionPropertiesEXT eyeProperties{XR_TYPE_SYSTEM_EYE_GAZE_PROPERTIES_EXT, nullptr, 0};
    XrSystemProperties properties{};
    properties.type = XR_TYPE_SYSTEM_PROPERTIES;
    void** next = &properties.next;
    if (handsOffered) {
        *next = &handProperties;
        next = &handProperties.next;
    }
    if (eyesOffered) *next = &eyeProperties;
    if (handsOffered || eyesOffered) {
        const XrResult r = rt.api.xrGetSystemProperties(rt.instance, system, &properties);
        if (!succeeded(r)) FA_WARN("xr", "{}", rt.failure("xrGetSystemProperties", r).message);
    }
    eyes_ = eyesOffered && eyeProperties.supportsEyeGazeInteraction != 0;
    if (options.eyeGaze && !eyes_)
        info.eyeGazeProblem = eyesOffered
                                  ? "the headset does not follow the eyes, or the player has not allowed it"
                                  : "the OpenXR runtime " + rt.name + " has no eye gaze (XR_EXT_eye_gaze_interaction)";

    if (!create_actions(rt, info)) {
        destroy(rt);
        return;
    }
    suggest(rt);

    XrSessionActionSetsAttachInfo attach{XR_TYPE_SESSION_ACTION_SETS_ATTACH_INFO, nullptr, 1, &set_};
    XrResult r = fn_.xrAttachSessionActionSets(session_, &attach);
    if (!succeeded(r)) {
        info.inputProblem = rt.failure("xrAttachSessionActionSets", r).message;
        FA_WARN("xr", "{}", info.inputProblem);
        destroy(rt);
        return;
    }
    attached_ = true;

    const auto make_space = [&](XrAction action, XrPath subaction, XrSpace& out) {
        XrActionSpaceCreateInfo create{};
        create.type = XR_TYPE_ACTION_SPACE_CREATE_INFO;
        create.action = action;
        create.subactionPath = subaction;
        create.poseInActionSpace.orientation.w = 1;
        const XrResult made = fn_.xrCreateActionSpace(session_, &create, &out);
        if (!succeeded(made)) {
            out = XrSpace{};
            FA_WARN("xr", "{}", rt.failure("xrCreateActionSpace", made).message);
        }
    };
    for (int hand = 0; hand < kHandCount; ++hand) {
        const auto i = static_cast<std::size_t>(hand);
        make_space(actions_[kGripPose], handPaths_[i], gripSpaces_[i]);
        make_space(actions_[kAimPose], handPaths_[i], aimSpaces_[i]);
    }
    if (eyes_) make_space(actions_[kGazePose], XR_NULL_PATH, gazeSpace_);
    info.eyeGaze = eyes_ && gazeSpace_ != XrSpace{};

    if (handsOffered && handProperties.supportsHandTracking != 0) create_hand_trackers(rt, info);
    read_profiles(rt, info);
}

bool SessionInput::create_actions(Runtime& rt, Info& info) {
    const auto failed = [&](const char* call, XrResult r) {
        info.inputProblem = rt.failure(call, r).message;
        FA_WARN("xr", "{}", info.inputProblem);
        return false;
    };
    for (int hand = 0; hand < kHandCount; ++hand) {
        const char* path = hand == 0 ? "/user/hand/left" : "/user/hand/right";
        const XrResult r = fn_.xrStringToPath(rt.instance, path, &handPaths_[static_cast<std::size_t>(hand)]);
        if (!succeeded(r)) return failed("xrStringToPath", r);
    }
    XrActionSetCreateInfo set{};
    set.type = XR_TYPE_ACTION_SET_CREATE_INFO;
    copy_name(set.actionSetName, "factoria");
    copy_name(set.localizedActionSetName, "Game");
    XrResult r = fn_.xrCreateActionSet(rt.instance, &set, &set_);
    if (!succeeded(r)) return failed("xrCreateActionSet", r);

    struct Spec {
        const char* name;
        const char* label;  // what the runtime's own rebinding screen shows
        XrActionType type;
    };
    constexpr XrActionType kBool = XR_ACTION_TYPE_BOOLEAN_INPUT, kFloat = XR_ACTION_TYPE_FLOAT_INPUT,
                           kVector = XR_ACTION_TYPE_VECTOR2F_INPUT, kPose = XR_ACTION_TYPE_POSE_INPUT;
    static constexpr Spec kSpecs[kActionCount] = {
        {"trigger", "Trigger", kFloat},
        {"trigger_touch", "Finger on the trigger", kBool},
        {"grip", "Grip", kFloat},
        {"stick", "Thumbstick", kVector},
        {"stick_click", "Thumbstick click", kBool},
        {"stick_touch", "Thumb on the thumbstick", kBool},
        {"pad", "Trackpad", kVector},
        {"pad_click", "Trackpad click", kBool},
        {"pad_touch", "Thumb on the trackpad", kBool},
        {"primary", "Primary button", kBool},
        {"primary_touch", "Thumb on the primary button", kBool},
        {"secondary", "Secondary button", kBool},
        {"secondary_touch", "Thumb on the secondary button", kBool},
        {"menu", "Menu", kBool},
        {"thumbrest_touch", "Thumb on the thumb rest", kBool},
        {"grip_pose", "Hand", kPose},
        {"aim_pose", "Pointer", kPose},
        {"haptic", "Vibration", XR_ACTION_TYPE_VIBRATION_OUTPUT},
        {"gaze_pose", "Eye gaze", kPose},
    };
    for (int a = 0; a < kActionCount; ++a) {
        if (a == kGazePose && !eyes_) continue;
        XrActionCreateInfo action{};
        action.type = XR_TYPE_ACTION_CREATE_INFO;
        copy_name(action.actionName, kSpecs[a].name);
        copy_name(action.localizedActionName, kSpecs[a].label);
        action.actionType = kSpecs[a].type;
        if (a != kGazePose) {
            action.countSubactionPaths = kHandCount;
            action.subactionPaths = handPaths_.data();
        }
        r = fn_.xrCreateAction(set_, &action, &actions_[static_cast<std::size_t>(a)]);
        if (!succeeded(r)) return failed("xrCreateAction", r);
    }
    return true;
}

// The bindings of each interaction profile, from the specification's tables. A runtime refuses a whole profile for one
// path the profile does not have, so a path is only written where the specification lists it.
void SessionInput::suggest(Runtime& rt) {
    const std::vector<Suggestion> poses = {{kGripPose, "/input/grip/pose", kBoth},
                                           {kAimPose, "/input/aim/pose", kBoth},
                                           {kHaptic, "/output/haptic", kBoth}};
    const std::vector<Suggestion> touch = {{kTrigger, "/input/trigger/value", kBoth},
                                           {kTriggerTouch, "/input/trigger/touch", kBoth},
                                           {kGrip, "/input/squeeze/value", kBoth},
                                           {kStick, "/input/thumbstick", kBoth},
                                           {kStickClick, "/input/thumbstick/click", kBoth},
                                           {kStickTouch, "/input/thumbstick/touch", kBoth},
                                           {kPrimary, "/input/x/click", kLeft},
                                           {kPrimaryTouch, "/input/x/touch", kLeft},
                                           {kSecondary, "/input/y/click", kLeft},
                                           {kSecondaryTouch, "/input/y/touch", kLeft},
                                           {kPrimary, "/input/a/click", kRight},
                                           {kPrimaryTouch, "/input/a/touch", kRight},
                                           {kSecondary, "/input/b/click", kRight},
                                           {kSecondaryTouch, "/input/b/touch", kRight},
                                           {kMenu, "/input/menu/click", kLeft},
                                           {kThumbrestTouch, "/input/thumbrest/touch", kBoth}};
    struct Profile {
        const char* path;
        const char* extension;  // null: in the core
        std::vector<Suggestion> bindings;
    };
    const std::vector<Profile> profiles = {
        {"/interaction_profiles/khr/simple_controller",
         nullptr,
         {{kTrigger, "/input/select/click", kBoth}, {kMenu, "/input/menu/click", kBoth}}},
        {"/interaction_profiles/oculus/touch_controller", nullptr, touch},
        {"/interaction_profiles/valve/index_controller",
         nullptr,
         {{kTrigger, "/input/trigger/value", kBoth},
          {kTriggerTouch, "/input/trigger/touch", kBoth},
          {kGrip, "/input/squeeze/value", kBoth},
          {kStick, "/input/thumbstick", kBoth},
          {kStickClick, "/input/thumbstick/click", kBoth},
          {kStickTouch, "/input/thumbstick/touch", kBoth},
          {kPad, "/input/trackpad", kBoth},
          {kPadClick, "/input/trackpad/force", kBoth},
          {kPadTouch, "/input/trackpad/touch", kBoth},
          {kPrimary, "/input/a/click", kBoth},
          {kPrimaryTouch, "/input/a/touch", kBoth},
          {kSecondary, "/input/b/click", kBoth},
          {kSecondaryTouch, "/input/b/touch", kBoth}}},
        {"/interaction_profiles/htc/vive_controller",
         nullptr,
         {{kTrigger, "/input/trigger/value", kBoth},
          {kGrip, "/input/squeeze/click", kBoth},
          {kPad, "/input/trackpad", kBoth},
          {kPadClick, "/input/trackpad/click", kBoth},
          {kPadTouch, "/input/trackpad/touch", kBoth},
          {kMenu, "/input/menu/click", kBoth}}},
        {"/interaction_profiles/microsoft/motion_controller",
         nullptr,
         {{kTrigger, "/input/trigger/value", kBoth},
          {kGrip, "/input/squeeze/click", kBoth},
          {kStick, "/input/thumbstick", kBoth},
          {kStickClick, "/input/thumbstick/click", kBoth},
          {kPad, "/input/trackpad", kBoth},
          {kPadClick, "/input/trackpad/click", kBoth},
          {kPadTouch, "/input/trackpad/touch", kBoth},
          {kMenu, "/input/menu/click", kBoth}}},
        {"/interaction_profiles/facebook/touch_controller_pro", XR_FB_TOUCH_PRO_EXTENSION_NAME, touch},
        {"/interaction_profiles/meta/touch_controller_plus", XR_META_TOUCH_PLUS_EXTENSION_NAME, touch},
    };

    const auto path_of = [&](const std::string& text, XrPath& out) {
        return succeeded(fn_.xrStringToPath(rt.instance, text.c_str(), &out));
    };
    const auto send = [&](const char* profile, const std::vector<XrActionSuggestedBinding>& bindings) {
        XrInteractionProfileSuggestedBinding suggestion{};
        suggestion.type = XR_TYPE_INTERACTION_PROFILE_SUGGESTED_BINDING;
        if (!path_of(profile, suggestion.interactionProfile)) return;
        suggestion.countSuggestedBindings = static_cast<std::uint32_t>(bindings.size());
        suggestion.suggestedBindings = bindings.data();
        const XrResult r = fn_.xrSuggestInteractionProfileBindings(rt.instance, &suggestion);
        if (!succeeded(r))
            FA_WARN("xr", "{} (the controllers of {} are not used)",
                    rt.failure("xrSuggestInteractionProfileBindings", r).message, profile);
    };

    std::vector<XrActionSuggestedBinding> bindings;
    for (const Profile& profile : profiles) {
        if (profile.extension && !rt.has(profile.extension)) continue;
        bindings.clear();
        std::vector<Suggestion> list = profile.bindings;
        list.insert(list.end(), poses.begin(), poses.end());
        for (const Suggestion& s : list)
            for (int hand = 0; hand < kHandCount; ++hand) {
                if ((s.hands & (1 << hand)) == 0) continue;
                const std::string text = std::string(hand == 0 ? "/user/hand/left" : "/user/hand/right") + s.component;
                XrPath path = XR_NULL_PATH;
                if (path_of(text, path)) bindings.push_back({actions_[static_cast<std::size_t>(s.action)], path});
            }
        send(profile.path, bindings);
    }
    if (eyes_) {
        XrPath path = XR_NULL_PATH;
        if (path_of("/user/eyes_ext/input/gaze_ext/pose", path)) {
            bindings.assign(1, {actions_[kGazePose], path});
            send("/interaction_profiles/ext/eye_gaze_interaction", bindings);
        }
    }
}

void SessionInput::create_hand_trackers(Runtime& rt, Info& info) {
    bool all = true;
#define FA_XR_LOAD(name, params)                                                                                       \
    fn_.name = reinterpret_cast<PFN_##name>(rt.lookup(#name));                                                         \
    all = all && fn_.name != nullptr;
    FA_XR_HAND_FUNCTIONS(FA_XR_LOAD)
#undef FA_XR_LOAD
    if (!all) return;
    for (int hand = 0; hand < kHandCount; ++hand) {
        XrHandTrackerCreateInfoEXT create{XR_TYPE_HAND_TRACKER_CREATE_INFO_EXT, nullptr,
                                          hand == 0 ? XR_HAND_LEFT_EXT : XR_HAND_RIGHT_EXT,
                                          XR_HAND_JOINT_SET_DEFAULT_EXT};
        XrHandTrackerEXT& tracker = trackers_[static_cast<std::size_t>(hand)];
        // Asking for both kinds of source keeps what a runtime estimates from a controller, and has it say which is which.
        XrHandTrackingDataSourceEXT sources[] = {XR_HAND_TRACKING_DATA_SOURCE_UNOBSTRUCTED_EXT,
                                                 XR_HAND_TRACKING_DATA_SOURCE_CONTROLLER_EXT};
        XrHandTrackingDataSourceInfoEXT source{XR_TYPE_HAND_TRACKING_DATA_SOURCE_INFO_EXT, nullptr, 2, sources};
        bool& sourced = sourced_[static_cast<std::size_t>(hand)];
        sourced = rt.has(XR_EXT_HAND_TRACKING_DATA_SOURCE_EXTENSION_NAME);
        if (sourced) create.next = &source;
        XrResult r = fn_.xrCreateHandTrackerEXT(session_, &create, &tracker);
        if (!succeeded(r) &&
            sourced) {  // a runtime may refuse the request: the tracker it gives without it still works
            sourced = false;
            create.next = nullptr;
            r = fn_.xrCreateHandTrackerEXT(session_, &create, &tracker);
        }
        if (!succeeded(r)) {
            tracker = XrHandTrackerEXT{};
            FA_WARN("xr", "{}", rt.failure("xrCreateHandTrackerEXT", r).message);
            continue;
        }
        info.handTracking = true;
    }
}

void SessionInput::destroy(Runtime& rt) {
    for (XrHandTrackerEXT& tracker : trackers_)
        if (tracker != XrHandTrackerEXT{} && fn_.xrDestroyHandTrackerEXT) {
            fn_.xrDestroyHandTrackerEXT(tracker);
            tracker = XrHandTrackerEXT{};
        }
    for (auto* spaces : {&gripSpaces_, &aimSpaces_})
        for (XrSpace& space : *spaces)
            if (space != XrSpace{}) {
                rt.api.xrDestroySpace(space);
                space = XrSpace{};
            }
    if (gazeSpace_ != XrSpace{}) rt.api.xrDestroySpace(gazeSpace_);
    gazeSpace_ = XrSpace{};
    if (set_ != XrActionSet{}) fn_.xrDestroyActionSet(set_);  // its actions go with it
    set_ = XrActionSet{};
    actions_ = {};
    session_ = XrSession{};
    simpleProfile_ = {};
    sourced_ = {};
    attached_ = eyes_ = false;
}

void SessionInput::read_profiles(Runtime& rt, Info& info) {
    if (!attached_) return;
    for (int hand = 0; hand < kHandCount; ++hand) {
        const auto i = static_cast<std::size_t>(hand);
        XrInteractionProfileState state{};
        state.type = XR_TYPE_INTERACTION_PROFILE_STATE;
        std::string name;
        if (succeeded(fn_.xrGetCurrentInteractionProfile(session_, handPaths_[i], &state)) &&
            state.interactionProfile != XR_NULL_PATH) {
            char text[XR_MAX_PATH_LENGTH] = {};
            std::uint32_t count = 0;
            if (succeeded(fn_.xrPathToString(rt.instance, state.interactionProfile, XR_MAX_PATH_LENGTH, &count, text)))
                name = runtime_text(text, XR_MAX_PATH_LENGTH);
        }
        simpleProfile_[i] = name.empty() || name == "/interaction_profiles/khr/simple_controller";
        info.profiles[i] = std::move(name);
    }
}

ControllerState SessionInput::controls(int hand, bool& active) const {
    ControllerState out;
    XrActionStateGetInfo get{};
    get.type = XR_TYPE_ACTION_STATE_GET_INFO;
    get.subactionPath = handPaths_[static_cast<std::size_t>(hand)];
    const auto number = [&](Action action) {
        XrActionStateFloat state{};
        state.type = XR_TYPE_ACTION_STATE_FLOAT;
        get.action = actions_[action];
        if (!succeeded(fn_.xrGetActionStateFloat(session_, &get, &state)) || !state.isActive) return 0.0f;
        active = true;
        return unit(state.currentState);
    };
    const auto stick = [&](Action action) {
        XrActionStateVector2f state{};
        state.type = XR_TYPE_ACTION_STATE_VECTOR2F;
        get.action = actions_[action];
        if (!succeeded(fn_.xrGetActionStateVector2f(session_, &get, &state)) || !state.isActive) return Vec2{};
        active = true;
        return Vec2{axis(state.currentState.x), axis(state.currentState.y)};
    };
    const auto button = [&](Action action, Button bit) {
        XrActionStateBoolean state{};
        state.type = XR_TYPE_ACTION_STATE_BOOLEAN;
        get.action = actions_[action];
        if (!succeeded(fn_.xrGetActionStateBoolean(session_, &get, &state)) || !state.isActive) return;
        active = true;
        if (state.currentState) out.buttons |= button_bit(bit);
    };
    out.trigger = number(kTrigger);
    out.grip = number(kGrip);
    out.stick = stick(kStick);
    out.pad = stick(kPad);
    button(kTriggerTouch, Button::TriggerTouch);
    button(kStickClick, Button::StickClick);
    button(kStickTouch, Button::StickTouch);
    button(kPadClick, Button::PadClick);
    button(kPadTouch, Button::PadTouch);
    button(kPrimary, Button::Primary);
    button(kPrimaryTouch, Button::PrimaryTouch);
    button(kSecondary, Button::Secondary);
    button(kSecondaryTouch, Button::SecondaryTouch);
    button(kMenu, Button::Menu);
    button(kThumbrestTouch, Button::ThumbrestTouch);
    return out;
}

bool SessionInput::locate(Runtime& rt, XrSpace space, XrSpace origin, XrTime time, MovingPose& out,
                          XrResult& lost) const {
    out = MovingPose{};
    if (space == XrSpace{}) return true;
    XrSpaceVelocity velocity{};
    velocity.type = XR_TYPE_SPACE_VELOCITY;
    XrSpaceLocation location{};
    location.type = XR_TYPE_SPACE_LOCATION;
    location.next = &velocity;
    const XrResult r = rt.api.xrLocateSpace(space, origin, time, &location);
    if (is_loss(r)) {
        lost = r;
        return false;
    }
    if (!succeeded(r)) return true;
    out.pose = pose_from(location.pose, location.locationFlags);
    out.velocityValid = out.pose.positionValid && (velocity.velocityFlags & XR_SPACE_VELOCITY_LINEAR_VALID_BIT) != 0;
    out.angularValid = out.pose.orientationValid && (velocity.velocityFlags & XR_SPACE_VELOCITY_ANGULAR_VALID_BIT) != 0;
    if (out.velocityValid) out.velocity = vec(velocity.linearVelocity);
    if (out.angularValid) out.angularVelocity = vec(velocity.angularVelocity);
    return true;
}

bool SessionInput::locate_joints(Runtime& rt, int hand, XrSpace origin, XrTime time, HandState& out,
                                 bool& fromController, XrResult& lost) const {
    static_assert(kHandJoints == XR_HAND_JOINT_COUNT_EXT);
    const XrHandTrackerEXT tracker = trackers_[static_cast<std::size_t>(hand)];
    if (tracker == XrHandTrackerEXT{}) return true;
    std::array<XrHandJointLocationEXT, kHandJoints> joints{};
    std::array<XrHandJointVelocityEXT, kHandJoints> velocities{};
    XrHandJointVelocitiesEXT moving{XR_TYPE_HAND_JOINT_VELOCITIES_EXT, nullptr, XR_HAND_JOINT_COUNT_EXT,
                                    velocities.data()};
    XrHandTrackingDataSourceStateEXT source{XR_TYPE_HAND_TRACKING_DATA_SOURCE_STATE_EXT, nullptr, 0,
                                            XR_HAND_TRACKING_DATA_SOURCE_UNOBSTRUCTED_EXT};
    if (sourced_[static_cast<std::size_t>(hand)]) moving.next = &source;
    XrHandJointLocationsEXT located{XR_TYPE_HAND_JOINT_LOCATIONS_EXT, &moving, 0, XR_HAND_JOINT_COUNT_EXT,
                                    joints.data()};
    XrHandJointsLocateInfoEXT locate{XR_TYPE_HAND_JOINTS_LOCATE_INFO_EXT, nullptr, origin, time};
    const XrResult r = fn_.xrLocateHandJointsEXT(tracker, &locate, &located);
    if (is_loss(r)) {
        lost = r;
        return false;
    }
    if (!succeeded(r) || !located.isActive) return true;
    constexpr XrFlags64 kPlaced = XR_SPACE_LOCATION_POSITION_VALID_BIT | XR_SPACE_LOCATION_ORIENTATION_VALID_BIT;
    // A hand with its palm or wrist unplaced says nothing a game could use.
    if ((joints[0].locationFlags & kPlaced) != kPlaced || (joints[1].locationFlags & kPlaced) != kPlaced) return true;
    fromController = source.isActive != 0 && source.dataSource == XR_HAND_TRACKING_DATA_SOURCE_CONTROLLER_EXT;
    out.joints.active = true;
    for (std::size_t i = 0; i < joints.size(); ++i) {
        const Pose pose = pose_from(joints[i].pose, joints[i].locationFlags);
        Joint& joint = out.joints.joints[i];
        // A joint the runtime cannot place stays on the wrist, so no finger flies to the origin.
        joint.position = pose.positionValid ? pose.position : vec(joints[1].pose.position);
        joint.orientation = pose.orientation;
        joint.radius = std::clamp(finite_or_zero(joints[i].radius), 0.0f, 0.1f);
    }
    MovingPose& grip = out.grip;
    if (!grip.pose.positionValid) {  // no controller places the hand: the palm does
        grip.pose = grip_from_palm(hand == 0 ? Hand::Left : Hand::Right,
                                   pose_from(joints[0].pose, joints[0].locationFlags), out.joints.joints[0].radius);
        grip.velocityValid = (velocities[0].velocityFlags & XR_SPACE_VELOCITY_LINEAR_VALID_BIT) != 0;
        grip.angularValid = (velocities[0].velocityFlags & XR_SPACE_VELOCITY_ANGULAR_VALID_BIT) != 0;
        grip.velocity = grip.velocityValid ? vec(velocities[0].linearVelocity) : Vec3{};
        grip.angularVelocity = grip.angularValid ? vec(velocities[0].angularVelocity) : Vec3{};
    }
    return true;
}

bool SessionInput::sample(Runtime& rt, XrSpace origin, XrTime time, FrameData& data, XrResult& lost) {
    if (!attached_) return true;
    XrActiveActionSet active{set_, XR_NULL_PATH};
    XrActionsSyncInfo sync{XR_TYPE_ACTIONS_SYNC_INFO, nullptr, 1, &active};
    const XrResult synced = fn_.xrSyncActions(session_, &sync);
    if (is_loss(synced)) {
        lost = synced;
        return false;
    }
    // XR_SESSION_NOT_FOCUSED is a success: every action then reads as inactive, and nothing stays held.
    if (synced != XR_SUCCESS) return true;
    for (int hand = 0; hand < kHandCount; ++hand) {
        const auto i = static_cast<std::size_t>(hand);
        HandState& state = data.hands[i];
        bool controller = false;
        state.controls = controls(hand, controller);
        XrActionStateGetInfo get{};
        get.type = XR_TYPE_ACTION_STATE_GET_INFO;
        get.action = actions_[kGripPose];
        get.subactionPath = handPaths_[i];
        XrActionStatePose posed{};
        posed.type = XR_TYPE_ACTION_STATE_POSE;
        if (succeeded(fn_.xrGetActionStatePose(session_, &get, &posed)) && posed.isActive) controller = true;
        if (controller) {
            if (!locate(rt, gripSpaces_[i], origin, time, state.grip, lost)) return false;
            if (!locate(rt, aimSpaces_[i], origin, time, state.aim, lost)) return false;
        }
        bool fromController = false;
        if (!locate_joints(rt, hand, origin, time, state, fromController, lost)) return false;
        // Bare hands win over the "simple controller" some runtimes invent for them; a real controller wins over the
        // joints a runtime estimates from it, also a simple one where the runtime says that is what they are.
        if (state.joints.active && (!controller || (simpleProfile_[i] && !fromController)))
            state.source = HandSource::Hand;
        else if (controller)
            state.source = HandSource::Controller;
    }
    if (gazeSpace_ != XrSpace{}) {
        MovingPose gaze;
        if (!locate(rt, gazeSpace_, origin, time, gaze, lost)) return false;
        data.gaze = gaze.pose;
    }
    return true;
}

void SessionInput::haptic(Runtime& rt, Hand hand, float amplitude, float seconds, float frequency) {
    if (!attached_) return;
    XrHapticActionInfo info{XR_TYPE_HAPTIC_ACTION_INFO, nullptr, actions_[kHaptic],
                            handPaths_[static_cast<std::size_t>(hand)]};
    XrHapticVibration vibration{};
    vibration.type = XR_TYPE_HAPTIC_VIBRATION;
    const double length = std::clamp(static_cast<double>(finite_or_zero(seconds)), 0.0, 10.0);
    // To the microsecond: a float's 0.1 is not 100000001 ns.
    vibration.duration =
        length > 0 ? static_cast<XrDuration>(std::llround(length * 1e6)) * 1000 : XR_MIN_HAPTIC_DURATION;
    vibration.frequency = std::max(finite_or_zero(frequency), 0.0f);
    vibration.amplitude = unit(amplitude);
    const XrResult r =
        fn_.xrApplyHapticFeedback(session_, &info, reinterpret_cast<const XrHapticBaseHeader*>(&vibration));
    if (!succeeded(r)) FA_WARN("xr", "{}", rt.failure("xrApplyHapticFeedback", r).message);
}

void SessionInput::stop_haptics(Runtime& rt, Hand hand) {
    if (!attached_) return;
    XrHapticActionInfo info{XR_TYPE_HAPTIC_ACTION_INFO, nullptr, actions_[kHaptic],
                            handPaths_[static_cast<std::size_t>(hand)]};
    const XrResult r = fn_.xrStopHapticFeedback(session_, &info);
    if (!succeeded(r)) FA_WARN("xr", "{}", rt.failure("xrStopHapticFeedback", r).message);
}

}  // namespace fa::xr
