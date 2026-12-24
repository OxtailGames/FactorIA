// The input half of the OpenXR API the engine calls (actions, interaction profiles, haptics, hand tracking, eye gaze),
// declared by hand like fa/platform/openxr.h, with the same layout checks. The engine's input code uses it, and the
// simulated runtime of the tests includes it to speak the same structures.
#pragma once

#include "fa/platform/openxr.h"

namespace fa::openxr {

#if UINTPTR_MAX > 0xffffffffu
#define FA_XR_INPUT_HANDLE(name) using name = struct name##_T*
#else
#define FA_XR_INPUT_HANDLE(name) using name = std::uint64_t
#endif
FA_XR_INPUT_HANDLE(XrActionSet);
FA_XR_INPUT_HANDLE(XrAction);
FA_XR_INPUT_HANDLE(XrHandTrackerEXT);
#undef FA_XR_INPUT_HANDLE

inline constexpr std::size_t XR_MAX_ACTION_SET_NAME_SIZE = 64;
inline constexpr std::size_t XR_MAX_LOCALIZED_ACTION_SET_NAME_SIZE = 128;
inline constexpr std::size_t XR_MAX_ACTION_NAME_SIZE = 64;
inline constexpr std::size_t XR_MAX_LOCALIZED_ACTION_NAME_SIZE = 128;
inline constexpr std::size_t XR_MAX_PATH_LENGTH = 256;
inline constexpr XrPath XR_NULL_PATH = 0;
inline constexpr XrDuration XR_MIN_HAPTIC_DURATION = -1;
inline constexpr float XR_FREQUENCY_UNSPECIFIED = 0.0f;

inline constexpr const char* XR_EXT_HAND_TRACKING_EXTENSION_NAME = "XR_EXT_hand_tracking";
inline constexpr const char* XR_EXT_HAND_TRACKING_DATA_SOURCE_EXTENSION_NAME = "XR_EXT_hand_tracking_data_source";
inline constexpr const char* XR_EXT_EYE_GAZE_EXTENSION_NAME = "XR_EXT_eye_gaze_interaction";
inline constexpr const char* XR_FB_TOUCH_PRO_EXTENSION_NAME = "XR_FB_touch_controller_pro";
inline constexpr const char* XR_META_TOUCH_PLUS_EXTENSION_NAME = "XR_META_touch_controller_plus";

// Values of XrStructureType that only the input half uses (openxr.h keeps the enum of the rest).
inline constexpr XrStructureType xr_type(std::int32_t value) { return static_cast<XrStructureType>(value); }
inline constexpr XrStructureType XR_TYPE_HAPTIC_VIBRATION = xr_type(13);
inline constexpr XrStructureType XR_TYPE_ACTION_STATE_BOOLEAN = xr_type(23);
inline constexpr XrStructureType XR_TYPE_ACTION_STATE_FLOAT = xr_type(24);
inline constexpr XrStructureType XR_TYPE_ACTION_STATE_VECTOR2F = xr_type(25);
inline constexpr XrStructureType XR_TYPE_ACTION_STATE_POSE = xr_type(27);
inline constexpr XrStructureType XR_TYPE_ACTION_SET_CREATE_INFO = xr_type(28);
inline constexpr XrStructureType XR_TYPE_ACTION_CREATE_INFO = xr_type(29);
inline constexpr XrStructureType XR_TYPE_ACTION_SPACE_CREATE_INFO = xr_type(38);
inline constexpr XrStructureType XR_TYPE_SPACE_VELOCITY = xr_type(43);
inline constexpr XrStructureType XR_TYPE_INTERACTION_PROFILE_SUGGESTED_BINDING = xr_type(51);
inline constexpr XrStructureType XR_TYPE_EVENT_DATA_INTERACTION_PROFILE_CHANGED = xr_type(52);
inline constexpr XrStructureType XR_TYPE_INTERACTION_PROFILE_STATE = xr_type(53);
inline constexpr XrStructureType XR_TYPE_ACTION_STATE_GET_INFO = xr_type(58);
inline constexpr XrStructureType XR_TYPE_HAPTIC_ACTION_INFO = xr_type(59);
inline constexpr XrStructureType XR_TYPE_SESSION_ACTION_SETS_ATTACH_INFO = xr_type(60);
inline constexpr XrStructureType XR_TYPE_ACTIONS_SYNC_INFO = xr_type(61);
inline constexpr XrStructureType XR_TYPE_SYSTEM_EYE_GAZE_PROPERTIES_EXT = xr_type(1000030000);
inline constexpr XrStructureType XR_TYPE_SYSTEM_HAND_TRACKING_PROPERTIES_EXT = xr_type(1000051000);
inline constexpr XrStructureType XR_TYPE_HAND_TRACKER_CREATE_INFO_EXT = xr_type(1000051001);
inline constexpr XrStructureType XR_TYPE_HAND_JOINTS_LOCATE_INFO_EXT = xr_type(1000051002);
inline constexpr XrStructureType XR_TYPE_HAND_JOINT_LOCATIONS_EXT = xr_type(1000051003);
inline constexpr XrStructureType XR_TYPE_HAND_JOINT_VELOCITIES_EXT = xr_type(1000051004);
inline constexpr XrStructureType XR_TYPE_HAND_TRACKING_DATA_SOURCE_INFO_EXT = xr_type(1000428000);
inline constexpr XrStructureType XR_TYPE_HAND_TRACKING_DATA_SOURCE_STATE_EXT = xr_type(1000428001);

enum XrActionType : std::int32_t {
    XR_ACTION_TYPE_BOOLEAN_INPUT = 1,
    XR_ACTION_TYPE_FLOAT_INPUT = 2,
    XR_ACTION_TYPE_VECTOR2F_INPUT = 3,
    XR_ACTION_TYPE_POSE_INPUT = 4,
    XR_ACTION_TYPE_VIBRATION_OUTPUT = 100,
    XR_ACTION_TYPE_MAX_ENUM = 0x7FFFFFFF,
};

enum XrHandEXT : std::int32_t {
    XR_HAND_LEFT_EXT = 1,
    XR_HAND_RIGHT_EXT = 2,
    XR_HAND_MAX_ENUM_EXT = 0x7FFFFFFF,
};

enum XrHandJointSetEXT : std::int32_t {
    XR_HAND_JOINT_SET_DEFAULT_EXT = 0,
    XR_HAND_JOINT_SET_MAX_ENUM_EXT = 0x7FFFFFFF,
};
inline constexpr std::uint32_t XR_HAND_JOINT_COUNT_EXT = 26;

// XR_EXT_hand_tracking_data_source: what a hand's joints are worked out from.
enum XrHandTrackingDataSourceEXT : std::int32_t {
    XR_HAND_TRACKING_DATA_SOURCE_UNOBSTRUCTED_EXT = 1,  // the hand itself, seen
    XR_HAND_TRACKING_DATA_SOURCE_CONTROLLER_EXT = 2,    // estimated from the controller it holds
    XR_HAND_TRACKING_DATA_SOURCE_MAX_ENUM_EXT = 0x7FFFFFFF,
};

inline constexpr XrFlags64 XR_SPACE_VELOCITY_LINEAR_VALID_BIT = 1;
inline constexpr XrFlags64 XR_SPACE_VELOCITY_ANGULAR_VALID_BIT = 2;

struct XrVector2f {
    float x, y;
};

struct XrActionSetCreateInfo {
    XrStructureType type;
    const void* next;
    char actionSetName[XR_MAX_ACTION_SET_NAME_SIZE];
    char localizedActionSetName[XR_MAX_LOCALIZED_ACTION_SET_NAME_SIZE];
    std::uint32_t priority;
};

struct XrActionCreateInfo {
    XrStructureType type;
    const void* next;
    char actionName[XR_MAX_ACTION_NAME_SIZE];
    XrActionType actionType;
    std::uint32_t countSubactionPaths;
    const XrPath* subactionPaths;
    char localizedActionName[XR_MAX_LOCALIZED_ACTION_NAME_SIZE];
};

struct XrActionSuggestedBinding {
    XrAction action;
    XrPath binding;
};

struct XrInteractionProfileSuggestedBinding {
    XrStructureType type;
    const void* next;
    XrPath interactionProfile;
    std::uint32_t countSuggestedBindings;
    const XrActionSuggestedBinding* suggestedBindings;
};

struct XrSessionActionSetsAttachInfo {
    XrStructureType type;
    const void* next;
    std::uint32_t countActionSets;
    const XrActionSet* actionSets;
};

struct XrActiveActionSet {
    XrActionSet actionSet;
    XrPath subactionPath;
};

struct XrActionsSyncInfo {
    XrStructureType type;
    const void* next;
    std::uint32_t countActiveActionSets;
    const XrActiveActionSet* activeActionSets;
};

struct XrActionStateGetInfo {
    XrStructureType type;
    const void* next;
    XrAction action;
    XrPath subactionPath;
};

struct XrActionStateBoolean {
    XrStructureType type;
    void* next;
    XrBool32 currentState;
    XrBool32 changedSinceLastSync;
    XrTime lastChangeTime;
    XrBool32 isActive;
};

struct XrActionStateFloat {
    XrStructureType type;
    void* next;
    float currentState;
    XrBool32 changedSinceLastSync;
    XrTime lastChangeTime;
    XrBool32 isActive;
};

struct XrActionStateVector2f {
    XrStructureType type;
    void* next;
    XrVector2f currentState;
    XrBool32 changedSinceLastSync;
    XrTime lastChangeTime;
    XrBool32 isActive;
};

struct XrActionStatePose {
    XrStructureType type;
    void* next;
    XrBool32 isActive;
};

struct XrActionSpaceCreateInfo {
    XrStructureType type;
    const void* next;
    XrAction action;
    XrPath subactionPath;
    XrPosef poseInActionSpace;
};

struct XrHapticActionInfo {
    XrStructureType type;
    const void* next;
    XrAction action;
    XrPath subactionPath;
};

struct XrHapticBaseHeader {
    XrStructureType type;
    const void* next;
};

struct XrHapticVibration {
    XrStructureType type;
    const void* next;
    XrDuration duration;
    float frequency;
    float amplitude;
};

struct XrInteractionProfileState {
    XrStructureType type;
    void* next;
    XrPath interactionProfile;
};

struct XrEventDataInteractionProfileChanged {
    XrStructureType type;
    const void* next;
    XrSession session;
};

struct XrSpaceVelocity {
    XrStructureType type;
    void* next;
    XrFlags64 velocityFlags;
    XrVector3f linearVelocity;
    XrVector3f angularVelocity;
};

struct XrHandTrackerCreateInfoEXT {
    XrStructureType type;
    const void* next;
    XrHandEXT hand;
    XrHandJointSetEXT handJointSet;
};

struct XrHandJointsLocateInfoEXT {
    XrStructureType type;
    const void* next;
    XrSpace baseSpace;
    XrTime time;
};

struct XrHandJointLocationEXT {
    XrFlags64 locationFlags;  // the XR_SPACE_LOCATION_* bits
    XrPosef pose;
    float radius;
};

struct XrHandJointVelocityEXT {
    XrFlags64 velocityFlags;
    XrVector3f linearVelocity;
    XrVector3f angularVelocity;
};

struct XrHandJointLocationsEXT {
    XrStructureType type;
    void* next;
    XrBool32 isActive;
    std::uint32_t jointCount;
    XrHandJointLocationEXT* jointLocations;
};

struct XrHandJointVelocitiesEXT {
    XrStructureType type;
    void* next;
    std::uint32_t jointCount;
    XrHandJointVelocityEXT* jointVelocities;
};

struct XrHandTrackingDataSourceInfoEXT {  // chained to XrHandTrackerCreateInfoEXT
    XrStructureType type;
    const void* next;
    std::uint32_t requestedDataSourceCount;
    XrHandTrackingDataSourceEXT* requestedDataSources;
};

struct
    XrHandTrackingDataSourceStateEXT {  // chained to XrHandJointLocationsEXT, only of a tracker created with the above
    XrStructureType type;
    void* next;
    XrBool32 isActive;
    XrHandTrackingDataSourceEXT dataSource;
};

// Chained to XrSystemProperties::next.
struct XrSystemHandTrackingPropertiesEXT {
    XrStructureType type;
    void* next;
    XrBool32 supportsHandTracking;
};

struct XrSystemEyeGazeInteractionPropertiesEXT {
    XrStructureType type;
    void* next;
    XrBool32 supportsEyeGazeInteraction;
};

#define FA_XR_SIZE(type, size64, size32)                                                                               \
    static_assert((!layout::k64 || sizeof(type) == size64) && (!layout::k32 || sizeof(type) == size32),                \
                  #type " does not have the layout of the specification")
#define FA_XR_AT(type, member, at64, at32)                                                                             \
    static_assert((!layout::k64 || offsetof(type, member) == at64) &&                                                  \
                      (!layout::k32 || offsetof(type, member) == at32),                                                \
                  #type "::" #member " is not where the specification puts it")

FA_XR_SIZE(XrActionSetCreateInfo, 216, 204);
FA_XR_AT(XrActionSetCreateInfo, priority, 208, 200);
FA_XR_SIZE(XrActionCreateInfo, 224, 212);
FA_XR_AT(XrActionCreateInfo, subactionPaths, 88, 80);
FA_XR_AT(XrActionCreateInfo, localizedActionName, 96, 84);
FA_XR_SIZE(XrActionSuggestedBinding, 16, 16);
FA_XR_SIZE(XrInteractionProfileSuggestedBinding, 40, 24);
FA_XR_SIZE(XrSessionActionSetsAttachInfo, 32, 16);
FA_XR_SIZE(XrActiveActionSet, 16, 16);
FA_XR_SIZE(XrActionsSyncInfo, 32, 16);
FA_XR_SIZE(XrActionStateGetInfo, 32, 24);
FA_XR_SIZE(XrActionStateBoolean, 40, 32);
FA_XR_AT(XrActionStateBoolean, isActive, 32, 24);
FA_XR_SIZE(XrActionStateFloat, 40, 32);
FA_XR_AT(XrActionStateFloat, isActive, 32, 24);
FA_XR_SIZE(XrActionStateVector2f, 48, 40);
FA_XR_AT(XrActionStateVector2f, isActive, 40, 32);
FA_XR_SIZE(XrActionStatePose, 24, 12);
FA_XR_SIZE(XrActionSpaceCreateInfo, 64, 56);
FA_XR_AT(XrActionSpaceCreateInfo, poseInActionSpace, 32, 24);
FA_XR_SIZE(XrHapticActionInfo, 32, 24);
FA_XR_SIZE(XrHapticVibration, 32, 24);
FA_XR_SIZE(XrInteractionProfileState, 24, 16);
FA_XR_SIZE(XrEventDataInteractionProfileChanged, 24, 16);
FA_XR_SIZE(XrSpaceVelocity, 48, 40);
FA_XR_AT(XrSpaceVelocity, linearVelocity, 24, 16);
FA_XR_SIZE(XrHandTrackerCreateInfoEXT, 24, 16);
FA_XR_SIZE(XrHandJointsLocateInfoEXT, 32, 24);
FA_XR_SIZE(XrHandJointLocationEXT, 40, 40);
FA_XR_SIZE(XrHandJointVelocityEXT, 32, 32);
FA_XR_SIZE(XrHandJointLocationsEXT, 32, 20);
FA_XR_SIZE(XrHandJointVelocitiesEXT, 32, 16);
FA_XR_SIZE(XrSystemHandTrackingPropertiesEXT, 24, 12);
FA_XR_SIZE(XrSystemEyeGazeInteractionPropertiesEXT, 24, 12);
FA_XR_SIZE(XrHandTrackingDataSourceInfoEXT, 32, 16);
FA_XR_SIZE(XrHandTrackingDataSourceStateEXT, 24, 16);
#undef FA_XR_SIZE
#undef FA_XR_AT

// Looked up one by one: an extension's are null without it.
#define FA_XR_INPUT_FUNCTIONS(X)                                                                                       \
    X(xrStringToPath, (XrInstance, const char*, XrPath*))                                                              \
    X(xrPathToString, (XrInstance, XrPath, std::uint32_t, std::uint32_t*, char*))                                      \
    X(xrCreateActionSet, (XrInstance, const XrActionSetCreateInfo*, XrActionSet*))                                     \
    X(xrDestroyActionSet, (XrActionSet))                                                                               \
    X(xrCreateAction, (XrActionSet, const XrActionCreateInfo*, XrAction*))                                             \
    X(xrSuggestInteractionProfileBindings, (XrInstance, const XrInteractionProfileSuggestedBinding*))                  \
    X(xrAttachSessionActionSets, (XrSession, const XrSessionActionSetsAttachInfo*))                                    \
    X(xrGetCurrentInteractionProfile, (XrSession, XrPath, XrInteractionProfileState*))                                 \
    X(xrSyncActions, (XrSession, const XrActionsSyncInfo*))                                                            \
    X(xrGetActionStateBoolean, (XrSession, const XrActionStateGetInfo*, XrActionStateBoolean*))                        \
    X(xrGetActionStateFloat, (XrSession, const XrActionStateGetInfo*, XrActionStateFloat*))                            \
    X(xrGetActionStateVector2f, (XrSession, const XrActionStateGetInfo*, XrActionStateVector2f*))                      \
    X(xrGetActionStatePose, (XrSession, const XrActionStateGetInfo*, XrActionStatePose*))                              \
    X(xrCreateActionSpace, (XrSession, const XrActionSpaceCreateInfo*, XrSpace*))                                      \
    X(xrApplyHapticFeedback, (XrSession, const XrHapticActionInfo*, const XrHapticBaseHeader*))                        \
    X(xrStopHapticFeedback, (XrSession, const XrHapticActionInfo*))

#define FA_XR_HAND_FUNCTIONS(X)                                                                                        \
    X(xrCreateHandTrackerEXT, (XrSession, const XrHandTrackerCreateInfoEXT*, XrHandTrackerEXT*))                       \
    X(xrDestroyHandTrackerEXT, (XrHandTrackerEXT))                                                                     \
    X(xrLocateHandJointsEXT, (XrHandTrackerEXT, const XrHandJointsLocateInfoEXT*, XrHandJointLocationsEXT*))

#define FA_XR_DECLARE_PFN(name, params) using PFN_##name = XrResult(FA_XRAPI_PTR*) params;
FA_XR_INPUT_FUNCTIONS(FA_XR_DECLARE_PFN)
FA_XR_HAND_FUNCTIONS(FA_XR_DECLARE_PFN)
#undef FA_XR_DECLARE_PFN

}  // namespace fa::openxr
