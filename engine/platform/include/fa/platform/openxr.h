// The part of the OpenXR API the engine calls, declared here by hand from the public specification
// (registry.khronos.org/OpenXR): no header or loader of the OpenXR SDK is part of the engine. Only what is used is
// declared; whoever calls one more function adds its types, its value of XrStructureType and its layout checks here.
//
// The names are those of the specification, inside fa::openxr so that they never meet the SDK's own. Every structure has
// its size checked for 64-bit and for 32-bit targets (Android armeabi-v7a, wasm32): a member out of place here would be
// memory corrupted by the runtime. The layout checks of 32 bits assume 64-bit integers aligned to 8 bytes, which is so
// on ARM, wasm32 and Windows; where it is not (32-bit x86 System V) only the runtime's own ABI decides, and it follows
// the same compiler.
#pragma once

#include <cstddef>
#include <cstdint>

#if defined(_WIN32)
#define FA_XRAPI_ATTR
#define FA_XRAPI_CALL __stdcall
#define FA_XRAPI_PTR __stdcall
#elif defined(__ANDROID__) && defined(__ARM_ARCH) && __ARM_ARCH >= 7 && defined(__ARM_32BIT_STATE)
#define FA_XRAPI_ATTR __attribute__((pcs("aapcs-vfp")))
#define FA_XRAPI_CALL
#define FA_XRAPI_PTR FA_XRAPI_ATTR
#else
#define FA_XRAPI_ATTR
#define FA_XRAPI_CALL
#define FA_XRAPI_PTR
#endif

namespace fa::openxr {

// ---------------------------------------------------------------------------
// Base types and handles
// ---------------------------------------------------------------------------
using XrVersion = std::uint64_t;
using XrFlags64 = std::uint64_t;
using XrBool32 = std::uint32_t;
using XrTime = std::int64_t;      // nanoseconds, in the runtime's own clock
using XrDuration = std::int64_t;  // nanoseconds
using XrSystemId = std::uint64_t;
using XrPath = std::uint64_t;

// A handle is a pointer where pointers have 64 bits and a 64-bit integer elsewhere. `XrSession{}` is the null handle.
#if UINTPTR_MAX > 0xffffffffu
#define FA_XR_HANDLE(name) using name = struct name##_T*
#else
#define FA_XR_HANDLE(name) using name = std::uint64_t
#endif
FA_XR_HANDLE(XrInstance);
FA_XR_HANDLE(XrSession);
FA_XR_HANDLE(XrSpace);
FA_XR_HANDLE(XrSwapchain);
#undef FA_XR_HANDLE

inline constexpr XrVersion make_version(std::uint32_t major, std::uint32_t minor, std::uint32_t patch) {
    return ((XrVersion(major) & 0xffffu) << 48) | ((XrVersion(minor) & 0xffffu) << 32) | XrVersion(patch);
}
inline constexpr std::uint32_t version_major(XrVersion v) { return std::uint32_t((v >> 48) & 0xffffu); }
inline constexpr std::uint32_t version_minor(XrVersion v) { return std::uint32_t((v >> 32) & 0xffffu); }
inline constexpr std::uint32_t version_patch(XrVersion v) { return std::uint32_t(v & 0xffffffffu); }

inline constexpr XrDuration XR_INFINITE_DURATION = 0x7fffffffffffffffLL;
inline constexpr XrSystemId XR_NULL_SYSTEM_ID = 0;

inline constexpr std::size_t XR_MAX_EXTENSION_NAME_SIZE = 128;
inline constexpr std::size_t XR_MAX_APPLICATION_NAME_SIZE = 128;
inline constexpr std::size_t XR_MAX_ENGINE_NAME_SIZE = 128;
inline constexpr std::size_t XR_MAX_RUNTIME_NAME_SIZE = 128;
inline constexpr std::size_t XR_MAX_SYSTEM_NAME_SIZE = 256;
inline constexpr std::size_t XR_MAX_RESULT_STRING_SIZE = 64;

inline constexpr const char* XR_EXT_LOCAL_FLOOR_EXTENSION_NAME = "XR_EXT_local_floor";
inline constexpr const char* XR_MND_HEADLESS_EXTENSION_NAME = "XR_MND_headless";

// ---------------------------------------------------------------------------
// Enumerations. Each has a 32-bit underlying type, as the C ones have.
// ---------------------------------------------------------------------------
enum XrResult : std::int32_t {
    XR_SUCCESS = 0,
    XR_TIMEOUT_EXPIRED = 1,
    XR_SESSION_LOSS_PENDING = 3,
    XR_EVENT_UNAVAILABLE = 4,
    XR_SPACE_BOUNDS_UNAVAILABLE = 7,
    XR_SESSION_NOT_FOCUSED = 8,
    XR_FRAME_DISCARDED = 9,
    XR_ERROR_VALIDATION_FAILURE = -1,
    XR_ERROR_RUNTIME_FAILURE = -2,
    XR_ERROR_OUT_OF_MEMORY = -3,
    XR_ERROR_API_VERSION_UNSUPPORTED = -4,
    XR_ERROR_INITIALIZATION_FAILED = -6,
    XR_ERROR_FUNCTION_UNSUPPORTED = -7,
    XR_ERROR_FEATURE_UNSUPPORTED = -8,
    XR_ERROR_EXTENSION_NOT_PRESENT = -9,
    XR_ERROR_LIMIT_REACHED = -10,
    XR_ERROR_SIZE_INSUFFICIENT = -11,
    XR_ERROR_HANDLE_INVALID = -12,
    XR_ERROR_INSTANCE_LOST = -13,
    XR_ERROR_SESSION_RUNNING = -14,
    XR_ERROR_SESSION_NOT_RUNNING = -16,
    XR_ERROR_SESSION_LOST = -17,
    XR_ERROR_SYSTEM_INVALID = -18,
    XR_ERROR_LAYER_INVALID = -23,
    XR_ERROR_SWAPCHAIN_FORMAT_UNSUPPORTED = -26,
    XR_ERROR_SESSION_NOT_READY = -28,
    XR_ERROR_SESSION_NOT_STOPPING = -29,
    XR_ERROR_TIME_INVALID = -30,
    XR_ERROR_REFERENCE_SPACE_UNSUPPORTED = -31,
    XR_ERROR_FORM_FACTOR_UNSUPPORTED = -34,
    XR_ERROR_FORM_FACTOR_UNAVAILABLE = -35,
    XR_ERROR_CALL_ORDER_INVALID = -37,
    XR_ERROR_GRAPHICS_DEVICE_INVALID = -38,
    XR_ERROR_POSE_INVALID = -39,
    XR_ERROR_VIEW_CONFIGURATION_TYPE_UNSUPPORTED = -41,
    XR_ERROR_ENVIRONMENT_BLEND_MODE_UNSUPPORTED = -42,
    XR_ERROR_GRAPHICS_REQUIREMENTS_CALL_MISSING = -50,
    XR_ERROR_RUNTIME_UNAVAILABLE = -51,
    XR_RESULT_MAX_ENUM = 0x7FFFFFFF,
};

inline constexpr bool succeeded(XrResult r) { return static_cast<std::int32_t>(r) >= 0; }

enum XrStructureType : std::int32_t {
    XR_TYPE_UNKNOWN = 0,
    XR_TYPE_EXTENSION_PROPERTIES = 2,
    XR_TYPE_INSTANCE_CREATE_INFO = 3,
    XR_TYPE_SYSTEM_GET_INFO = 4,
    XR_TYPE_SYSTEM_PROPERTIES = 5,
    XR_TYPE_VIEW_LOCATE_INFO = 6,
    XR_TYPE_VIEW = 7,
    XR_TYPE_SESSION_CREATE_INFO = 8,
    XR_TYPE_SWAPCHAIN_CREATE_INFO = 9,
    XR_TYPE_SESSION_BEGIN_INFO = 10,
    XR_TYPE_VIEW_STATE = 11,
    XR_TYPE_FRAME_END_INFO = 12,
    XR_TYPE_EVENT_DATA_BUFFER = 16,
    XR_TYPE_EVENT_DATA_INSTANCE_LOSS_PENDING = 17,
    XR_TYPE_EVENT_DATA_SESSION_STATE_CHANGED = 18,
    XR_TYPE_INSTANCE_PROPERTIES = 32,
    XR_TYPE_FRAME_WAIT_INFO = 33,
    XR_TYPE_COMPOSITION_LAYER_PROJECTION = 35,
    XR_TYPE_COMPOSITION_LAYER_QUAD = 36,
    XR_TYPE_REFERENCE_SPACE_CREATE_INFO = 37,
    XR_TYPE_EVENT_DATA_REFERENCE_SPACE_CHANGE_PENDING = 40,
    XR_TYPE_VIEW_CONFIGURATION_VIEW = 41,
    XR_TYPE_SPACE_LOCATION = 42,
    XR_TYPE_FRAME_STATE = 44,
    XR_TYPE_VIEW_CONFIGURATION_PROPERTIES = 45,
    XR_TYPE_FRAME_BEGIN_INFO = 46,
    XR_TYPE_COMPOSITION_LAYER_PROJECTION_VIEW = 48,
    XR_TYPE_EVENT_DATA_EVENTS_LOST = 49,
    XR_TYPE_SWAPCHAIN_IMAGE_ACQUIRE_INFO = 55,
    XR_TYPE_SWAPCHAIN_IMAGE_WAIT_INFO = 56,
    XR_TYPE_SWAPCHAIN_IMAGE_RELEASE_INFO = 57,
    XR_TYPE_INSTANCE_CREATE_INFO_ANDROID_KHR = 1000008000,
    XR_TYPE_COMPOSITION_LAYER_DEPTH_INFO_KHR = 1000010000,
    XR_TYPE_COMPOSITION_LAYER_CYLINDER_KHR = 1000017000,
    XR_TYPE_LOADER_INIT_INFO_ANDROID_KHR = 1000089000,
    // The graphics APIs (their structures are in openxr_graphics.h).
    XR_TYPE_GRAPHICS_BINDING_OPENGL_WIN32_KHR = 1000023000,
    XR_TYPE_GRAPHICS_BINDING_OPENGL_XLIB_KHR = 1000023001,
    XR_TYPE_SWAPCHAIN_IMAGE_OPENGL_KHR = 1000023004,
    XR_TYPE_GRAPHICS_REQUIREMENTS_OPENGL_KHR = 1000023005,
    XR_TYPE_GRAPHICS_BINDING_OPENGL_ES_ANDROID_KHR = 1000024001,
    XR_TYPE_SWAPCHAIN_IMAGE_OPENGL_ES_KHR = 1000024002,
    XR_TYPE_GRAPHICS_REQUIREMENTS_OPENGL_ES_KHR = 1000024003,
    XR_TYPE_GRAPHICS_BINDING_VULKAN_KHR = 1000025000,
    XR_TYPE_SWAPCHAIN_IMAGE_VULKAN_KHR = 1000025001,
    XR_TYPE_GRAPHICS_REQUIREMENTS_VULKAN_KHR = 1000025002,
    XR_TYPE_GRAPHICS_BINDING_D3D11_KHR = 1000027000,
    XR_TYPE_SWAPCHAIN_IMAGE_D3D11_KHR = 1000027001,
    XR_TYPE_GRAPHICS_REQUIREMENTS_D3D11_KHR = 1000027002,
    XR_TYPE_GRAPHICS_BINDING_D3D12_KHR = 1000028000,
    XR_TYPE_SWAPCHAIN_IMAGE_D3D12_KHR = 1000028001,
    XR_TYPE_GRAPHICS_REQUIREMENTS_D3D12_KHR = 1000028002,
    XR_TYPE_VULKAN_INSTANCE_CREATE_INFO_KHR = 1000090000,
    XR_TYPE_VULKAN_DEVICE_CREATE_INFO_KHR = 1000090001,
    XR_TYPE_VULKAN_GRAPHICS_DEVICE_GET_INFO_KHR = 1000090003,
    XR_TYPE_MAX_ENUM = 0x7FFFFFFF,
    XR_TYPE_EVENT_DATA_DISPLAY_REFRESH_RATE_CHANGED_FB = 1000101000,
};

enum XrFormFactor : std::int32_t {
    XR_FORM_FACTOR_HEAD_MOUNTED_DISPLAY = 1,
    XR_FORM_FACTOR_MAX_ENUM = 0x7FFFFFFF,
};

enum XrViewConfigurationType : std::int32_t {
    XR_VIEW_CONFIGURATION_TYPE_NONE = 0,  // ignored by a headless session (XR_MND_headless)
    XR_VIEW_CONFIGURATION_TYPE_PRIMARY_MONO = 1,
    XR_VIEW_CONFIGURATION_TYPE_PRIMARY_STEREO = 2,
    XR_VIEW_CONFIGURATION_TYPE_MAX_ENUM = 0x7FFFFFFF,
};

enum XrEnvironmentBlendMode : std::int32_t {
    XR_ENVIRONMENT_BLEND_MODE_OPAQUE = 1,
    XR_ENVIRONMENT_BLEND_MODE_ADDITIVE = 2,
    XR_ENVIRONMENT_BLEND_MODE_ALPHA_BLEND = 3,
    XR_ENVIRONMENT_BLEND_MODE_MAX_ENUM = 0x7FFFFFFF,
};

enum XrReferenceSpaceType : std::int32_t {
    XR_REFERENCE_SPACE_TYPE_VIEW = 1,
    XR_REFERENCE_SPACE_TYPE_LOCAL = 2,
    XR_REFERENCE_SPACE_TYPE_STAGE = 3,
    XR_REFERENCE_SPACE_TYPE_LOCAL_FLOOR = 1000426000,  // OpenXR 1.1 or XR_EXT_local_floor
    XR_REFERENCE_SPACE_TYPE_MAX_ENUM = 0x7FFFFFFF,
};

enum XrSessionState : std::int32_t {
    XR_SESSION_STATE_UNKNOWN = 0,
    XR_SESSION_STATE_IDLE = 1,
    XR_SESSION_STATE_READY = 2,
    XR_SESSION_STATE_SYNCHRONIZED = 3,
    XR_SESSION_STATE_VISIBLE = 4,
    XR_SESSION_STATE_FOCUSED = 5,
    XR_SESSION_STATE_STOPPING = 6,
    XR_SESSION_STATE_LOSS_PENDING = 7,
    XR_SESSION_STATE_EXITING = 8,
    XR_SESSION_STATE_MAX_ENUM = 0x7FFFFFFF,
};

enum XrEyeVisibility : std::int32_t {
    XR_EYE_VISIBILITY_BOTH = 0,
    XR_EYE_VISIBILITY_LEFT = 1,
    XR_EYE_VISIBILITY_RIGHT = 2,
    XR_EYE_VISIBILITY_MAX_ENUM = 0x7FFFFFFF,
};

inline constexpr XrFlags64 XR_SPACE_LOCATION_ORIENTATION_VALID_BIT = 1;
inline constexpr XrFlags64 XR_SPACE_LOCATION_POSITION_VALID_BIT = 2;
inline constexpr XrFlags64 XR_SPACE_LOCATION_ORIENTATION_TRACKED_BIT = 4;
inline constexpr XrFlags64 XR_SPACE_LOCATION_POSITION_TRACKED_BIT = 8;
// The same four bits, for XrViewState.
inline constexpr XrFlags64 XR_VIEW_STATE_ORIENTATION_VALID_BIT = 1;
inline constexpr XrFlags64 XR_VIEW_STATE_POSITION_VALID_BIT = 2;
inline constexpr XrFlags64 XR_VIEW_STATE_ORIENTATION_TRACKED_BIT = 4;
inline constexpr XrFlags64 XR_VIEW_STATE_POSITION_TRACKED_BIT = 8;

inline constexpr XrFlags64 XR_SWAPCHAIN_USAGE_COLOR_ATTACHMENT_BIT = 0x1;
inline constexpr XrFlags64 XR_SWAPCHAIN_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT = 0x2;
inline constexpr XrFlags64 XR_SWAPCHAIN_USAGE_SAMPLED_BIT = 0x20;

// XrCompositionLayerFlags. Without UNPREMULTIPLIED the runtime takes the colour as premultiplied by the alpha.
inline constexpr XrFlags64 XR_COMPOSITION_LAYER_BLEND_TEXTURE_SOURCE_ALPHA_BIT = 0x2;
inline constexpr XrFlags64 XR_COMPOSITION_LAYER_UNPREMULTIPLIED_ALPHA_BIT = 0x4;

// XR_KHR_composition_layer_cylinder, XR_KHR_composition_layer_depth
inline constexpr const char* XR_KHR_COMPOSITION_LAYER_CYLINDER_EXTENSION_NAME = "XR_KHR_composition_layer_cylinder";
inline constexpr const char* XR_KHR_COMPOSITION_LAYER_DEPTH_EXTENSION_NAME = "XR_KHR_composition_layer_depth";

// ---------------------------------------------------------------------------
// Structures
// ---------------------------------------------------------------------------
struct XrExtensionProperties {
    XrStructureType type;
    void* next;
    char extensionName[XR_MAX_EXTENSION_NAME_SIZE];
    std::uint32_t extensionVersion;
};

struct XrApplicationInfo {
    char applicationName[XR_MAX_APPLICATION_NAME_SIZE];
    std::uint32_t applicationVersion;
    char engineName[XR_MAX_ENGINE_NAME_SIZE];
    std::uint32_t engineVersion;
    XrVersion apiVersion;
};

struct XrInstanceCreateInfo {
    XrStructureType type;
    const void* next;
    XrFlags64 createFlags;
    XrApplicationInfo applicationInfo;
    std::uint32_t enabledApiLayerCount;
    const char* const* enabledApiLayerNames;
    std::uint32_t enabledExtensionCount;
    const char* const* enabledExtensionNames;
};

struct XrInstanceProperties {
    XrStructureType type;
    void* next;
    XrVersion runtimeVersion;
    char runtimeName[XR_MAX_RUNTIME_NAME_SIZE];
};

// The head every event shares.
struct XrEventDataBaseHeader {
    XrStructureType type;
    const void* next;
};

// Room for any event: xrPollEvent writes one into it.
struct XrEventDataBuffer {
    XrStructureType type;
    const void* next;
    std::uint8_t varying[4000];
};

struct XrEventDataSessionStateChanged {
    XrStructureType type;
    const void* next;
    XrSession session;
    XrSessionState state;
    XrTime time;
};

struct XrEventDataInstanceLossPending {
    XrStructureType type;
    const void* next;
    XrTime lossTime;
};

struct XrQuaternionf {
    float x, y, z, w;
};
struct XrVector2f {
    float x, y;
};
struct XrVector3f {
    float x, y, z;
};
struct XrPosef {
    XrQuaternionf orientation;
    XrVector3f position;
};
struct XrFovf {
    float angleLeft, angleRight, angleUp, angleDown;  // radians; left and down are negative in a symmetric view
};
struct XrExtent2Df {
    float width, height;
};
struct XrOffset2Di {
    std::int32_t x, y;
};
struct XrExtent2Di {
    std::int32_t width, height;
};
struct XrRect2Di {
    XrOffset2Di offset;
    XrExtent2Di extent;
};

struct XrEventDataReferenceSpaceChangePending {
    XrStructureType type;
    const void* next;
    XrSession session;
    XrReferenceSpaceType referenceSpaceType;
    XrTime changeTime;
    XrBool32 poseValid;
    XrPosef poseInPreviousSpace;
};

struct XrEventDataEventsLost {
    XrStructureType type;
    const void* next;
    std::uint32_t lostEventCount;
};

struct XrSystemGetInfo {
    XrStructureType type;
    const void* next;
    XrFormFactor formFactor;
};

struct XrSystemGraphicsProperties {
    std::uint32_t maxSwapchainImageHeight;
    std::uint32_t maxSwapchainImageWidth;
    std::uint32_t maxLayerCount;
};

struct XrSystemTrackingProperties {
    XrBool32 orientationTracking;
    XrBool32 positionTracking;
};

struct XrSystemProperties {
    XrStructureType type;
    void* next;
    XrSystemId systemId;
    std::uint32_t vendorId;
    char systemName[XR_MAX_SYSTEM_NAME_SIZE];
    XrSystemGraphicsProperties graphicsProperties;
    XrSystemTrackingProperties trackingProperties;
};

struct XrViewConfigurationView {
    XrStructureType type;
    void* next;
    std::uint32_t recommendedImageRectWidth;
    std::uint32_t maxImageRectWidth;
    std::uint32_t recommendedImageRectHeight;
    std::uint32_t maxImageRectHeight;
    std::uint32_t recommendedSwapchainSampleCount;
    std::uint32_t maxSwapchainSampleCount;
};

struct XrSessionCreateInfo {
    XrStructureType type;
    const void* next;  // the graphics binding; nothing in a headless session
    XrFlags64 createFlags;
    XrSystemId systemId;
};

struct XrSessionBeginInfo {
    XrStructureType type;
    const void* next;
    XrViewConfigurationType primaryViewConfigurationType;
};

struct XrReferenceSpaceCreateInfo {
    XrStructureType type;
    const void* next;
    XrReferenceSpaceType referenceSpaceType;
    XrPosef poseInReferenceSpace;
};

struct XrSpaceLocation {
    XrStructureType type;
    void* next;
    XrFlags64 locationFlags;
    XrPosef pose;
};

struct XrViewLocateInfo {
    XrStructureType type;
    const void* next;
    XrViewConfigurationType viewConfigurationType;
    XrTime displayTime;
    XrSpace space;
};

struct XrViewState {
    XrStructureType type;
    void* next;
    XrFlags64 viewStateFlags;
};

struct XrView {
    XrStructureType type;
    void* next;
    XrPosef pose;
    XrFovf fov;
};

struct XrFrameWaitInfo {
    XrStructureType type;
    const void* next;
};

struct XrFrameState {
    XrStructureType type;
    void* next;
    XrTime predictedDisplayTime;
    XrDuration predictedDisplayPeriod;
    XrBool32 shouldRender;
};

struct XrFrameBeginInfo {
    XrStructureType type;
    const void* next;
};

struct XrCompositionLayerBaseHeader {
    XrStructureType type;
    const void* next;
    XrFlags64 layerFlags;
    XrSpace space;
};

struct XrFrameEndInfo {
    XrStructureType type;
    const void* next;
    XrTime displayTime;
    XrEnvironmentBlendMode environmentBlendMode;
    std::uint32_t layerCount;
    const XrCompositionLayerBaseHeader* const* layers;
};

struct XrSwapchainSubImage {
    XrSwapchain swapchain;
    XrRect2Di imageRect;
    std::uint32_t imageArrayIndex;
};

struct XrCompositionLayerProjectionView {
    XrStructureType type;
    const void* next;
    XrPosef pose;
    XrFovf fov;
    XrSwapchainSubImage subImage;
};

struct XrCompositionLayerProjection {
    XrStructureType type;
    const void* next;
    XrFlags64 layerFlags;
    XrSpace space;
    std::uint32_t viewCount;
    const XrCompositionLayerProjectionView* views;
};

// A flat picture in space: `pose` is the middle of it, its front faces +Z, `size` in metres.
struct XrCompositionLayerQuad {
    XrStructureType type;
    const void* next;
    XrFlags64 layerFlags;
    XrSpace space;
    XrEyeVisibility eyeVisibility;
    XrSwapchainSubImage subImage;
    XrPosef pose;
    XrExtent2Df size;
};

// A picture bent round the axis through `pose` (the player sees it from inside, towards -Z).
struct XrCompositionLayerCylinderKHR {
    XrStructureType type;
    const void* next;
    XrFlags64 layerFlags;
    XrSpace space;
    XrEyeVisibility eyeVisibility;
    XrSwapchainSubImage subImage;
    XrPosef pose;
    float radius;
    float centralAngle;
    float aspectRatio;  // width over height of the arc
};

// Chained to a projection view: the depth of its picture. `nearZ`/`farZ` are metres at `minDepth`/`maxDepth`.
struct XrCompositionLayerDepthInfoKHR {
    XrStructureType type;
    const void* next;
    XrSwapchainSubImage subImage;
    float minDepth;
    float maxDepth;
    float nearZ;
    float farZ;
};

struct XrSwapchainCreateInfo {
    XrStructureType type;
    const void* next;
    XrFlags64 createFlags;
    XrFlags64 usageFlags;
    std::int64_t format;  // the graphics API's own format number
    std::uint32_t sampleCount;
    std::uint32_t width;
    std::uint32_t height;
    std::uint32_t faceCount;
    std::uint32_t arraySize;
    std::uint32_t mipCount;
};

// The head of every XrSwapchainImage*KHR of a graphics API.
struct XrSwapchainImageBaseHeader {
    XrStructureType type;
    void* next;
};

struct XrSwapchainImageAcquireInfo {
    XrStructureType type;
    const void* next;
};
struct XrSwapchainImageWaitInfo {
    XrStructureType type;
    const void* next;
    XrDuration timeout;
};
struct XrSwapchainImageReleaseInfo {
    XrStructureType type;
    const void* next;
};

// ---------------------------------------------------------------------------
// The negotiation between a loader and a runtime ("Loader and Runtime Negotiation"). The engine is the loader here.
// ---------------------------------------------------------------------------
enum XrLoaderInterfaceStructs : std::int32_t {
    XR_LOADER_INTERFACE_STRUCT_UNINTIALIZED = 0,  // (sic: the specification's spelling)
    XR_LOADER_INTERFACE_STRUCT_LOADER_INFO = 1,
    XR_LOADER_INTERFACE_STRUCT_RUNTIME_REQUEST = 3,
    XR_LOADER_INTERFACE_STRUCTS_MAX_ENUM = 0x7FFFFFFF,
};

inline constexpr std::uint32_t XR_LOADER_INFO_STRUCT_VERSION = 1;
inline constexpr std::uint32_t XR_RUNTIME_INFO_STRUCT_VERSION = 1;
inline constexpr std::uint32_t XR_CURRENT_LOADER_RUNTIME_VERSION = 1;

using PFN_xrVoidFunction = void(FA_XRAPI_PTR*)();
using PFN_xrGetInstanceProcAddr = XrResult(FA_XRAPI_PTR*)(XrInstance, const char*, PFN_xrVoidFunction*);

struct XrNegotiateLoaderInfo {
    XrLoaderInterfaceStructs structType;
    std::uint32_t structVersion;
    std::size_t structSize;
    std::uint32_t minInterfaceVersion;
    std::uint32_t maxInterfaceVersion;
    XrVersion minApiVersion;
    XrVersion maxApiVersion;
};

struct XrNegotiateRuntimeRequest {
    XrLoaderInterfaceStructs structType;
    std::uint32_t structVersion;
    std::size_t structSize;
    std::uint32_t runtimeInterfaceVersion;
    XrVersion runtimeApiVersion;
    PFN_xrGetInstanceProcAddr getInstanceProcAddr;
};

using PFN_xrNegotiateLoaderRuntimeInterface = XrResult(FA_XRAPI_PTR*)(const XrNegotiateLoaderInfo*,
                                                                      XrNegotiateRuntimeRequest*);
inline constexpr const char* XR_NEGOTIATE_FUNCTION_NAME = "xrNegotiateLoaderRuntimeInterface";

// ---------------------------------------------------------------------------
// Android: XR_KHR_loader_init(_android), XR_KHR_android_create_instance, XR_KHR_android_thread_settings
// ---------------------------------------------------------------------------
inline constexpr const char* XR_INITIALIZE_LOADER_FUNCTION_NAME = "xrInitializeLoaderKHR";
inline constexpr const char* XR_KHR_ANDROID_CREATE_INSTANCE_EXTENSION_NAME = "XR_KHR_android_create_instance";
inline constexpr const char* XR_KHR_ANDROID_THREAD_SETTINGS_EXTENSION_NAME = "XR_KHR_android_thread_settings";

struct XrLoaderInitInfoAndroidKHR {
    XrStructureType type;
    const void* next;
    void* applicationVM;       // JavaVM*
    void* applicationContext;  // an android.content.Context (the activity)
};
struct XrInstanceCreateInfoAndroidKHR {
    XrStructureType type;
    const void* next;
    void* applicationVM;        // JavaVM*
    void* applicationActivity;  // the android.app.Activity
};
// The specification passes the base of XrLoaderInitInfoAndroidKHR; on Android that is the only one.
using PFN_xrInitializeLoaderKHR = XrResult(FA_XRAPI_PTR*)(const XrLoaderInitInfoAndroidKHR*);

enum XrAndroidThreadTypeKHR : std::int32_t {
    XR_ANDROID_THREAD_TYPE_APPLICATION_MAIN_KHR = 1,
    XR_ANDROID_THREAD_TYPE_APPLICATION_WORKER_KHR = 2,
    XR_ANDROID_THREAD_TYPE_RENDERER_MAIN_KHR = 3,
    XR_ANDROID_THREAD_TYPE_RENDERER_WORKER_KHR = 4,
    XR_ANDROID_THREAD_TYPE_MAX_ENUM_KHR = 0x7FFFFFFF,
};
using PFN_xrSetAndroidApplicationThreadKHR = XrResult(FA_XRAPI_PTR*)(XrSession, XrAndroidThreadTypeKHR, std::uint32_t);

// ---------------------------------------------------------------------------
// XR_FB_display_refresh_rate, XR_EXT_performance_settings
// ---------------------------------------------------------------------------
inline constexpr const char* XR_FB_DISPLAY_REFRESH_RATE_EXTENSION_NAME = "XR_FB_display_refresh_rate";
inline constexpr const char* XR_EXT_PERFORMANCE_SETTINGS_EXTENSION_NAME = "XR_EXT_performance_settings";
// The system's monotonic clock as an XrTime: Linux, Android and Apple by timespec, Windows by its performance counter.
inline constexpr const char* XR_KHR_CONVERT_TIMESPEC_TIME_EXTENSION_NAME = "XR_KHR_convert_timespec_time";
inline constexpr const char* XR_KHR_WIN32_CONVERT_PERFORMANCE_COUNTER_TIME_EXTENSION_NAME =
    "XR_KHR_win32_convert_performance_counter_time";

struct XrEventDataDisplayRefreshRateChangedFB {
    XrStructureType type;
    const void* next;
    float fromDisplayRefreshRate;
    float toDisplayRefreshRate;
};
using PFN_xrEnumerateDisplayRefreshRatesFB = XrResult(FA_XRAPI_PTR*)(XrSession, std::uint32_t, std::uint32_t*, float*);
using PFN_xrGetDisplayRefreshRateFB = XrResult(FA_XRAPI_PTR*)(XrSession, float*);
using PFN_xrRequestDisplayRefreshRateFB = XrResult(FA_XRAPI_PTR*)(XrSession, float);

enum XrPerfSettingsDomainEXT : std::int32_t {
    XR_PERF_SETTINGS_DOMAIN_CPU_EXT = 1,
    XR_PERF_SETTINGS_DOMAIN_GPU_EXT = 2,
    XR_PERF_SETTINGS_DOMAIN_MAX_ENUM_EXT = 0x7FFFFFFF,
};
enum XrPerfSettingsLevelEXT : std::int32_t {
    XR_PERF_SETTINGS_LEVEL_POWER_SAVINGS_EXT = 0,
    XR_PERF_SETTINGS_LEVEL_SUSTAINED_LOW_EXT = 25,
    XR_PERF_SETTINGS_LEVEL_SUSTAINED_HIGH_EXT = 50,
    XR_PERF_SETTINGS_LEVEL_BOOST_EXT = 75,
    XR_PERF_SETTINGS_LEVEL_MAX_ENUM_EXT = 0x7FFFFFFF,
};
using PFN_xrPerfSettingsSetPerformanceLevelEXT = XrResult(FA_XRAPI_PTR*)(XrSession, XrPerfSettingsDomainEXT,
                                                                         XrPerfSettingsLevelEXT);

// XR_FB_passthrough: the cameras' picture as a layer under the game's, for runtimes with no see-through blend mode.
inline constexpr const char* XR_FB_PASSTHROUGH_EXTENSION_NAME = "XR_FB_passthrough";
inline constexpr XrStructureType XR_TYPE_SYSTEM_PASSTHROUGH_PROPERTIES_FB = static_cast<XrStructureType>(1000118000);
inline constexpr XrStructureType XR_TYPE_PASSTHROUGH_CREATE_INFO_FB = static_cast<XrStructureType>(1000118001);
inline constexpr XrStructureType XR_TYPE_PASSTHROUGH_LAYER_CREATE_INFO_FB = static_cast<XrStructureType>(1000118002);
inline constexpr XrStructureType XR_TYPE_COMPOSITION_LAYER_PASSTHROUGH_FB = static_cast<XrStructureType>(1000118003);
inline constexpr XrFlags64 XR_PASSTHROUGH_IS_RUNNING_AT_CREATION_BIT_FB = 1;
inline constexpr XrFlags64 XR_COMPOSITION_LAYER_BLEND_TEXTURE_SOURCE_ALPHA_BIT = 2;
enum XrPassthroughLayerPurposeFB : std::int32_t {
    XR_PASSTHROUGH_LAYER_PURPOSE_RECONSTRUCTION_FB = 0,
    XR_PASSTHROUGH_LAYER_PURPOSE_MAX_ENUM_FB = 0x7FFFFFFF,
};
#if UINTPTR_MAX > 0xffffffffu
using XrPassthroughFB = struct XrPassthroughFB_T*;
using XrPassthroughLayerFB = struct XrPassthroughLayerFB_T*;
#else
using XrPassthroughFB = std::uint64_t;
using XrPassthroughLayerFB = std::uint64_t;
#endif
struct XrSystemPassthroughPropertiesFB {  // chained to XrSystemProperties
    XrStructureType type;
    const void* next;
    XrBool32 supportsPassthrough;
};
struct XrPassthroughCreateInfoFB {
    XrStructureType type;
    const void* next;
    XrFlags64 flags;
};
struct XrPassthroughLayerCreateInfoFB {
    XrStructureType type;
    const void* next;
    XrPassthroughFB passthrough;
    XrFlags64 flags;
    XrPassthroughLayerPurposeFB purpose;
};
struct XrCompositionLayerPassthroughFB {
    XrStructureType type;
    const void* next;
    XrFlags64 flags;
    XrSpace space;
    XrPassthroughLayerFB layerHandle;
};
using PFN_xrCreatePassthroughFB = XrResult(FA_XRAPI_PTR*)(XrSession, const XrPassthroughCreateInfoFB*,
                                                          XrPassthroughFB*);
using PFN_xrDestroyPassthroughFB = XrResult(FA_XRAPI_PTR*)(XrPassthroughFB);
using PFN_xrPassthroughStartFB = XrResult(FA_XRAPI_PTR*)(XrPassthroughFB);
using PFN_xrPassthroughPauseFB = XrResult(FA_XRAPI_PTR*)(XrPassthroughFB);
using PFN_xrCreatePassthroughLayerFB = XrResult(FA_XRAPI_PTR*)(XrSession, const XrPassthroughLayerCreateInfoFB*,
                                                               XrPassthroughLayerFB*);
using PFN_xrDestroyPassthroughLayerFB = XrResult(FA_XRAPI_PTR*)(XrPassthroughLayerFB);
using PFN_xrPassthroughLayerPauseFB = XrResult(FA_XRAPI_PTR*)(XrPassthroughLayerFB);
using PFN_xrPassthroughLayerResumeFB = XrResult(FA_XRAPI_PTR*)(XrPassthroughLayerFB);

// XR_META_environment_depth: how far the real surroundings are from each eye, as a depth image of the graphics API with
// a layer per view, new in every frame it is acquired in.
inline constexpr const char* XR_META_ENVIRONMENT_DEPTH_EXTENSION_NAME = "XR_META_environment_depth";
inline constexpr XrStructureType XR_TYPE_ENVIRONMENT_DEPTH_PROVIDER_CREATE_INFO_META =
    static_cast<XrStructureType>(1000291000);
inline constexpr XrStructureType XR_TYPE_ENVIRONMENT_DEPTH_SWAPCHAIN_CREATE_INFO_META =
    static_cast<XrStructureType>(1000291001);
inline constexpr XrStructureType XR_TYPE_ENVIRONMENT_DEPTH_SWAPCHAIN_STATE_META =
    static_cast<XrStructureType>(1000291002);
inline constexpr XrStructureType XR_TYPE_ENVIRONMENT_DEPTH_IMAGE_ACQUIRE_INFO_META =
    static_cast<XrStructureType>(1000291003);
inline constexpr XrStructureType XR_TYPE_ENVIRONMENT_DEPTH_IMAGE_VIEW_META = static_cast<XrStructureType>(1000291004);
inline constexpr XrStructureType XR_TYPE_ENVIRONMENT_DEPTH_IMAGE_META = static_cast<XrStructureType>(1000291005);
inline constexpr XrStructureType XR_TYPE_ENVIRONMENT_DEPTH_HAND_REMOVAL_SET_INFO_META =
    static_cast<XrStructureType>(1000291006);
inline constexpr XrStructureType XR_TYPE_SYSTEM_ENVIRONMENT_DEPTH_PROPERTIES_META =
    static_cast<XrStructureType>(1000291007);
// A success: the runtime has no depth picture yet.
inline constexpr XrResult XR_ENVIRONMENT_DEPTH_NOT_AVAILABLE_META = static_cast<XrResult>(1000291000);

#if UINTPTR_MAX > 0xffffffffu
using XrEnvironmentDepthProviderMETA = struct XrEnvironmentDepthProviderMETA_T*;
using XrEnvironmentDepthSwapchainMETA = struct XrEnvironmentDepthSwapchainMETA_T*;
#else
using XrEnvironmentDepthProviderMETA = std::uint64_t;
using XrEnvironmentDepthSwapchainMETA = std::uint64_t;
#endif

struct XrSystemEnvironmentDepthPropertiesMETA {  // chained to XrSystemProperties
    XrStructureType type;
    void* next;
    XrBool32 supportsEnvironmentDepth;
    XrBool32 supportsHandRemoval;
};
struct XrEnvironmentDepthProviderCreateInfoMETA {
    XrStructureType type;
    const void* next;
    XrFlags64 createFlags;
};
struct XrEnvironmentDepthSwapchainCreateInfoMETA {
    XrStructureType type;
    const void* next;
    XrFlags64 createFlags;
};
struct XrEnvironmentDepthSwapchainStateMETA {
    XrStructureType type;
    void* next;
    std::uint32_t width;
    std::uint32_t height;
};
struct XrEnvironmentDepthImageAcquireInfoMETA {
    XrStructureType type;
    const void* next;
    XrSpace space;
    XrTime displayTime;
};
struct XrEnvironmentDepthImageViewMETA {
    XrStructureType type;
    const void* next;
    XrFovf fov;
    XrPosef pose;
};
struct XrEnvironmentDepthImageMETA {
    XrStructureType type;
    const void* next;
    std::uint32_t swapchainIndex;
    float nearZ;
    float farZ;  // at most nearZ: no far plane
    XrEnvironmentDepthImageViewMETA views[2];
};
struct XrEnvironmentDepthHandRemovalSetInfoMETA {
    XrStructureType type;
    const void* next;
    XrBool32 enabled;
};
using PFN_xrCreateEnvironmentDepthProviderMETA = XrResult(FA_XRAPI_PTR*)(
    XrSession, const XrEnvironmentDepthProviderCreateInfoMETA*, XrEnvironmentDepthProviderMETA*);
using PFN_xrDestroyEnvironmentDepthProviderMETA = XrResult(FA_XRAPI_PTR*)(XrEnvironmentDepthProviderMETA);
using PFN_xrStartEnvironmentDepthProviderMETA = XrResult(FA_XRAPI_PTR*)(XrEnvironmentDepthProviderMETA);
using PFN_xrStopEnvironmentDepthProviderMETA = XrResult(FA_XRAPI_PTR*)(XrEnvironmentDepthProviderMETA);
using PFN_xrCreateEnvironmentDepthSwapchainMETA = XrResult(FA_XRAPI_PTR*)(
    XrEnvironmentDepthProviderMETA, const XrEnvironmentDepthSwapchainCreateInfoMETA*, XrEnvironmentDepthSwapchainMETA*);
using PFN_xrDestroyEnvironmentDepthSwapchainMETA = XrResult(FA_XRAPI_PTR*)(XrEnvironmentDepthSwapchainMETA);
using PFN_xrEnumerateEnvironmentDepthSwapchainImagesMETA = XrResult(FA_XRAPI_PTR*)(XrEnvironmentDepthSwapchainMETA,
                                                                                   std::uint32_t, std::uint32_t*,
                                                                                   XrSwapchainImageBaseHeader*);
using PFN_xrGetEnvironmentDepthSwapchainStateMETA = XrResult(FA_XRAPI_PTR*)(XrEnvironmentDepthSwapchainMETA,
                                                                            XrEnvironmentDepthSwapchainStateMETA*);
using PFN_xrAcquireEnvironmentDepthImageMETA = XrResult(FA_XRAPI_PTR*)(XrEnvironmentDepthProviderMETA,
                                                                       const XrEnvironmentDepthImageAcquireInfoMETA*,
                                                                       XrEnvironmentDepthImageMETA*);
using PFN_xrSetEnvironmentDepthHandRemovalMETA =
    XrResult(FA_XRAPI_PTR*)(XrEnvironmentDepthProviderMETA, const XrEnvironmentDepthHandRemovalSetInfoMETA*);

// XR_EXT_plane_detection: the flat surfaces of the player's room, asked for and answered some frames later.
inline constexpr const char* XR_EXT_PLANE_DETECTION_EXTENSION_NAME = "XR_EXT_plane_detection";
inline constexpr XrStructureType XR_TYPE_PLANE_DETECTOR_CREATE_INFO_EXT = static_cast<XrStructureType>(1000429001);
inline constexpr XrStructureType XR_TYPE_PLANE_DETECTOR_BEGIN_INFO_EXT = static_cast<XrStructureType>(1000429002);
inline constexpr XrStructureType XR_TYPE_PLANE_DETECTOR_GET_INFO_EXT = static_cast<XrStructureType>(1000429003);
inline constexpr XrStructureType XR_TYPE_PLANE_DETECTOR_LOCATIONS_EXT = static_cast<XrStructureType>(1000429004);
inline constexpr XrStructureType XR_TYPE_PLANE_DETECTOR_LOCATION_EXT = static_cast<XrStructureType>(1000429005);
inline constexpr XrStructureType XR_TYPE_PLANE_DETECTOR_POLYGON_BUFFER_EXT = static_cast<XrStructureType>(1000429006);
inline constexpr XrStructureType XR_TYPE_SYSTEM_PLANE_DETECTION_PROPERTIES_EXT =
    static_cast<XrStructureType>(1000429007);
inline constexpr XrResult XR_ERROR_SPACE_NOT_LOCATABLE_EXT = static_cast<XrResult>(-1000429000);
inline constexpr XrResult XR_ERROR_PLANE_DETECTION_PERMISSION_DENIED_EXT = static_cast<XrResult>(-1000429001);
#if UINTPTR_MAX > 0xffffffffu
using XrPlaneDetectorEXT = struct XrPlaneDetectorEXT_T*;
#else
using XrPlaneDetectorEXT = std::uint64_t;
#endif
inline constexpr XrFlags64 XR_PLANE_DETECTION_CAPABILITY_PLANE_DETECTION_BIT_EXT = 1;
inline constexpr XrFlags64 XR_PLANE_DETECTOR_ENABLE_CONTOUR_BIT_EXT = 1;
enum XrPlaneDetectorOrientationEXT : std::int32_t {
    XR_PLANE_DETECTOR_ORIENTATION_HORIZONTAL_UPWARD_EXT = 0,
    XR_PLANE_DETECTOR_ORIENTATION_HORIZONTAL_DOWNWARD_EXT = 1,
    XR_PLANE_DETECTOR_ORIENTATION_VERTICAL_EXT = 2,
    XR_PLANE_DETECTOR_ORIENTATION_ARBITRARY_EXT = 3,
    XR_PLANE_DETECTOR_ORIENTATION_MAX_ENUM_EXT = 0x7FFFFFFF,
};
enum XrPlaneDetectorSemanticTypeEXT : std::int32_t {
    XR_PLANE_DETECTOR_SEMANTIC_TYPE_UNDEFINED_EXT = 0,
    XR_PLANE_DETECTOR_SEMANTIC_TYPE_CEILING_EXT = 1,
    XR_PLANE_DETECTOR_SEMANTIC_TYPE_FLOOR_EXT = 2,
    XR_PLANE_DETECTOR_SEMANTIC_TYPE_WALL_EXT = 3,
    XR_PLANE_DETECTOR_SEMANTIC_TYPE_PLATFORM_EXT = 4,
    XR_PLANE_DETECTOR_SEMANTIC_TYPE_MAX_ENUM_EXT = 0x7FFFFFFF,
};
enum XrPlaneDetectionStateEXT : std::int32_t {
    XR_PLANE_DETECTION_STATE_NONE_EXT = 0,
    XR_PLANE_DETECTION_STATE_PENDING_EXT = 1,
    XR_PLANE_DETECTION_STATE_DONE_EXT = 2,
    XR_PLANE_DETECTION_STATE_ERROR_EXT = 3,
    XR_PLANE_DETECTION_STATE_FATAL_EXT = 4,
    XR_PLANE_DETECTION_STATE_MAX_ENUM_EXT = 0x7FFFFFFF,
};
struct XrSystemPlaneDetectionPropertiesEXT {  // chained to XrSystemProperties
    XrStructureType type;
    void* next;
    XrFlags64 supportedFeatures;
};
struct XrPlaneDetectorCreateInfoEXT {
    XrStructureType type;
    const void* next;
    XrFlags64 flags;
};
struct XrExtent3DfEXT {
    float width, height, depth;
};
struct XrPlaneDetectorBeginInfoEXT {
    XrStructureType type;
    const void* next;
    XrSpace baseSpace;
    XrTime time;
    std::uint32_t orientationCount;
    const XrPlaneDetectorOrientationEXT* orientations;
    std::uint32_t semanticTypeCount;
    const XrPlaneDetectorSemanticTypeEXT* semanticTypes;
    std::uint32_t maxPlanes;
    float minArea;
    XrPosef boundingBoxPose;
    XrExtent3DfEXT boundingBoxExtent;
};
struct XrPlaneDetectorGetInfoEXT {
    XrStructureType type;
    const void* next;
    XrSpace baseSpace;
    XrTime time;
};
struct XrPlaneDetectorLocationEXT {
    XrStructureType type;
    void* next;
    std::uint64_t planeId;
    XrFlags64 locationFlags;
    XrPosef pose;  // the plane lies in its XY, +Z is the normal
    XrExtent2Df extents;
    XrPlaneDetectorOrientationEXT orientation;
    XrPlaneDetectorSemanticTypeEXT semanticType;
    std::uint32_t polygonBufferCount;
};
struct XrPlaneDetectorLocationsEXT {
    XrStructureType type;
    void* next;
    std::uint32_t planeLocationCapacityInput;
    std::uint32_t planeLocationCountOutput;
    XrPlaneDetectorLocationEXT* planeLocations;
};
struct XrPlaneDetectorPolygonBufferEXT {
    XrStructureType type;
    void* next;
    std::uint32_t vertexCapacityInput;
    std::uint32_t vertexCountOutput;
    XrVector2f* vertices;
};
using PFN_xrCreatePlaneDetectorEXT = XrResult(FA_XRAPI_PTR*)(XrSession, const XrPlaneDetectorCreateInfoEXT*,
                                                             XrPlaneDetectorEXT*);
using PFN_xrDestroyPlaneDetectorEXT = XrResult(FA_XRAPI_PTR*)(XrPlaneDetectorEXT);
using PFN_xrBeginPlaneDetectionEXT = XrResult(FA_XRAPI_PTR*)(XrPlaneDetectorEXT, const XrPlaneDetectorBeginInfoEXT*);
using PFN_xrGetPlaneDetectionStateEXT = XrResult(FA_XRAPI_PTR*)(XrPlaneDetectorEXT, XrPlaneDetectionStateEXT*);
using PFN_xrGetPlaneDetectionsEXT = XrResult(FA_XRAPI_PTR*)(XrPlaneDetectorEXT, const XrPlaneDetectorGetInfoEXT*,
                                                            XrPlaneDetectorLocationsEXT*);
using PFN_xrGetPlanePolygonBufferEXT = XrResult(FA_XRAPI_PTR*)(XrPlaneDetectorEXT, std::uint64_t, std::uint32_t,
                                                               XrPlaneDetectorPolygonBufferEXT*);

// ---------------------------------------------------------------------------
// XR_FB_spatial_entity, XR_FB_spatial_entity_storage and XR_FB_spatial_entity_query: anchors a headset keeps.
// ---------------------------------------------------------------------------
inline constexpr const char* XR_FB_SPATIAL_ENTITY_EXTENSION_NAME = "XR_FB_spatial_entity";
inline constexpr const char* XR_FB_SPATIAL_ENTITY_STORAGE_EXTENSION_NAME = "XR_FB_spatial_entity_storage";
inline constexpr const char* XR_FB_SPATIAL_ENTITY_QUERY_EXTENSION_NAME = "XR_FB_spatial_entity_query";

inline constexpr XrStructureType XR_TYPE_SPACE_COMPONENT_STATUS_FB = static_cast<XrStructureType>(1000113001);
inline constexpr XrStructureType XR_TYPE_SPATIAL_ANCHOR_CREATE_INFO_FB = static_cast<XrStructureType>(1000113003);
inline constexpr XrStructureType XR_TYPE_SYSTEM_SPATIAL_ENTITY_PROPERTIES_FB = static_cast<XrStructureType>(1000113004);
inline constexpr XrStructureType XR_TYPE_EVENT_DATA_SPATIAL_ANCHOR_CREATE_COMPLETE_FB =
    static_cast<XrStructureType>(1000113005);
inline constexpr XrStructureType XR_TYPE_EVENT_DATA_SPACE_SET_STATUS_COMPLETE_FB =
    static_cast<XrStructureType>(1000113006);
inline constexpr XrStructureType XR_TYPE_SPACE_COMPONENT_STATUS_SET_INFO_FB = static_cast<XrStructureType>(1000113007);
inline constexpr XrStructureType XR_TYPE_SPACE_QUERY_INFO_FB = static_cast<XrStructureType>(1000156001);
inline constexpr XrStructureType XR_TYPE_SPACE_QUERY_RESULTS_FB = static_cast<XrStructureType>(1000156002);
inline constexpr XrStructureType XR_TYPE_SPACE_UUID_FILTER_INFO_FB = static_cast<XrStructureType>(1000156054);
inline constexpr XrStructureType XR_TYPE_EVENT_DATA_SPACE_QUERY_RESULTS_AVAILABLE_FB =
    static_cast<XrStructureType>(1000156103);
inline constexpr XrStructureType XR_TYPE_EVENT_DATA_SPACE_QUERY_COMPLETE_FB = static_cast<XrStructureType>(1000156104);
inline constexpr XrStructureType XR_TYPE_SPACE_SAVE_INFO_FB = static_cast<XrStructureType>(1000158000);
inline constexpr XrStructureType XR_TYPE_SPACE_ERASE_INFO_FB = static_cast<XrStructureType>(1000158001);
inline constexpr XrStructureType XR_TYPE_EVENT_DATA_SPACE_SAVE_COMPLETE_FB = static_cast<XrStructureType>(1000158106);
inline constexpr XrStructureType XR_TYPE_EVENT_DATA_SPACE_ERASE_COMPLETE_FB = static_cast<XrStructureType>(1000158107);
inline constexpr XrResult XR_ERROR_SPACE_COMPONENT_STATUS_ALREADY_SET_FB = static_cast<XrResult>(-1000113003);

using XrAsyncRequestIdFB = std::uint64_t;
inline constexpr std::size_t XR_UUID_SIZE = 16;
struct XrUuidEXT {
    std::uint8_t data[XR_UUID_SIZE];
};

enum XrSpaceComponentTypeFB : std::int32_t {
    XR_SPACE_COMPONENT_TYPE_LOCATABLE_FB = 0,
    XR_SPACE_COMPONENT_TYPE_STORABLE_FB = 1,
};
enum XrSpaceStorageLocationFB : std::int32_t { XR_SPACE_STORAGE_LOCATION_LOCAL_FB = 1 };
enum XrSpacePersistenceModeFB : std::int32_t { XR_SPACE_PERSISTENCE_MODE_INDEFINITE_FB = 1 };
enum XrSpaceQueryActionFB : std::int32_t { XR_SPACE_QUERY_ACTION_LOAD_FB = 0 };

struct XrSystemSpatialEntityPropertiesFB {  // chained to XrSystemProperties
    XrStructureType type;
    void* next;
    XrBool32 supportsSpatialEntity;
};
struct XrSpatialAnchorCreateInfoFB {
    XrStructureType type;
    const void* next;
    XrSpace space;
    XrPosef poseInSpace;
    XrTime time;
};
struct XrSpaceComponentStatusSetInfoFB {
    XrStructureType type;
    const void* next;
    XrSpaceComponentTypeFB componentType;
    XrBool32 enabled;
    XrDuration timeout;
};
struct XrSpaceComponentStatusFB {
    XrStructureType type;
    void* next;
    XrBool32 enabled;
    XrBool32 changePending;
};
struct XrEventDataSpatialAnchorCreateCompleteFB {
    XrStructureType type;
    const void* next;
    XrAsyncRequestIdFB requestId;
    XrResult result;
    XrSpace space;
    XrUuidEXT uuid;
};
struct XrEventDataSpaceSetStatusCompleteFB {
    XrStructureType type;
    const void* next;
    XrAsyncRequestIdFB requestId;
    XrResult result;
    XrSpace space;
    XrUuidEXT uuid;
    XrSpaceComponentTypeFB componentType;
    XrBool32 enabled;
};
struct XrSpaceSaveInfoFB {
    XrStructureType type;
    const void* next;
    XrSpace space;
    XrSpaceStorageLocationFB location;
    XrSpacePersistenceModeFB persistenceMode;
};
struct XrSpaceEraseInfoFB {
    XrStructureType type;
    const void* next;
    XrSpace space;
    XrSpaceStorageLocationFB location;
};
struct XrEventDataSpaceSaveCompleteFB {
    XrStructureType type;
    const void* next;
    XrAsyncRequestIdFB requestId;
    XrResult result;
    XrSpace space;
    XrUuidEXT uuid;
    XrSpaceStorageLocationFB location;
};
struct XrEventDataSpaceEraseCompleteFB {
    XrStructureType type;
    const void* next;
    XrAsyncRequestIdFB requestId;
    XrResult result;
    XrSpace space;
    XrUuidEXT uuid;
    XrSpaceStorageLocationFB location;
};
struct XrSpaceQueryInfoBaseHeaderFB {
    XrStructureType type;
    const void* next;
};
struct XrSpaceFilterInfoBaseHeaderFB {
    XrStructureType type;
    const void* next;
};
struct XrSpaceUuidFilterInfoFB {
    XrStructureType type;
    const void* next;
    std::uint32_t uuidCount;
    XrUuidEXT* uuids;
};
struct XrSpaceQueryInfoFB {
    XrStructureType type;
    const void* next;
    XrSpaceQueryActionFB queryAction;
    std::uint32_t maxResultCount;
    XrDuration timeout;
    const XrSpaceFilterInfoBaseHeaderFB* filter;
    const XrSpaceFilterInfoBaseHeaderFB* excludeFilter;
};
struct XrSpaceQueryResultFB {
    XrSpace space;
    XrUuidEXT uuid;
};
struct XrSpaceQueryResultsFB {
    XrStructureType type;
    void* next;
    std::uint32_t resultCapacityInput;
    std::uint32_t resultCountOutput;
    XrSpaceQueryResultFB* results;
};
struct XrEventDataSpaceQueryResultsAvailableFB {
    XrStructureType type;
    const void* next;
    XrAsyncRequestIdFB requestId;
};
struct XrEventDataSpaceQueryCompleteFB {
    XrStructureType type;
    const void* next;
    XrAsyncRequestIdFB requestId;
    XrResult result;
};

using PFN_xrCreateSpatialAnchorFB = XrResult(FA_XRAPI_PTR*)(XrSession, const XrSpatialAnchorCreateInfoFB*,
                                                            XrAsyncRequestIdFB*);
using PFN_xrGetSpaceComponentStatusFB = XrResult(FA_XRAPI_PTR*)(XrSpace, XrSpaceComponentTypeFB,
                                                                XrSpaceComponentStatusFB*);
using PFN_xrSetSpaceComponentStatusFB = XrResult(FA_XRAPI_PTR*)(XrSpace, const XrSpaceComponentStatusSetInfoFB*,
                                                                XrAsyncRequestIdFB*);
using PFN_xrSaveSpaceFB = XrResult(FA_XRAPI_PTR*)(XrSession, const XrSpaceSaveInfoFB*, XrAsyncRequestIdFB*);
using PFN_xrEraseSpaceFB = XrResult(FA_XRAPI_PTR*)(XrSession, const XrSpaceEraseInfoFB*, XrAsyncRequestIdFB*);
using PFN_xrQuerySpacesFB = XrResult(FA_XRAPI_PTR*)(XrSession, const XrSpaceQueryInfoBaseHeaderFB*,
                                                    XrAsyncRequestIdFB*);
using PFN_xrRetrieveSpaceQueryResultsFB = XrResult(FA_XRAPI_PTR*)(XrSession, XrAsyncRequestIdFB,
                                                                  XrSpaceQueryResultsFB*);

// ---------------------------------------------------------------------------
// Layout checks
// ---------------------------------------------------------------------------
namespace layout {
struct Align64Probe {
    char c;
    std::uint64_t v;
};
inline constexpr bool k64 = sizeof(void*) == 8;
// The 32-bit sizes below hold where a 64-bit integer is aligned to 8 bytes.
inline constexpr bool k32 = sizeof(void*) == 4 && offsetof(Align64Probe, v) == 8;
}  // namespace layout

#define FA_XR_SIZE(type, size64, size32)                                                                               \
    static_assert((!layout::k64 || sizeof(type) == size64) && (!layout::k32 || sizeof(type) == size32),                \
                  #type " does not have the layout of the specification")
#define FA_XR_AT(type, member, at64, at32)                                                                             \
    static_assert((!layout::k64 || offsetof(type, member) == at64) &&                                                  \
                      (!layout::k32 || offsetof(type, member) == at32),                                                \
                  #type "::" #member " is not where the specification puts it")

FA_XR_SIZE(XrExtensionProperties, 152, 140);
FA_XR_SIZE(XrApplicationInfo, 272, 272);
FA_XR_AT(XrApplicationInfo, apiVersion, 264, 264);
FA_XR_SIZE(XrInstanceCreateInfo, 328, 304);
FA_XR_AT(XrInstanceCreateInfo, applicationInfo, 24, 16);
FA_XR_AT(XrInstanceCreateInfo, enabledExtensionNames, 320, 300);
FA_XR_SIZE(XrInstanceProperties, 152, 144);
FA_XR_AT(XrInstanceProperties, runtimeName, 24, 16);
FA_XR_SIZE(XrEventDataBaseHeader, 16, 8);
FA_XR_SIZE(XrEventDataBuffer, 4016, 4008);
FA_XR_SIZE(XrEventDataSessionStateChanged, 40, 32);
FA_XR_AT(XrEventDataSessionStateChanged, state, 24, 16);
FA_XR_SIZE(XrEventDataInstanceLossPending, 24, 16);
FA_XR_SIZE(XrEventDataDisplayRefreshRateChangedFB, 24, 16);
FA_XR_SIZE(XrPosef, 28, 28);
FA_XR_AT(XrPosef, position, 16, 16);
FA_XR_SIZE(XrFovf, 16, 16);
FA_XR_SIZE(XrRect2Di, 16, 16);
FA_XR_SIZE(XrEventDataReferenceSpaceChangePending, 72, 64);
FA_XR_AT(XrEventDataReferenceSpaceChangePending, poseInPreviousSpace, 44, 36);
FA_XR_SIZE(XrEventDataEventsLost, 24, 12);
FA_XR_SIZE(XrSystemGetInfo, 24, 12);
FA_XR_SIZE(XrSystemProperties, 304, 296);
FA_XR_AT(XrSystemProperties, systemName, 28, 20);
FA_XR_AT(XrSystemProperties, graphicsProperties, 284, 276);
FA_XR_SIZE(XrViewConfigurationView, 40, 32);
FA_XR_SIZE(XrSessionCreateInfo, 32, 24);
FA_XR_SIZE(XrLoaderInitInfoAndroidKHR, 32, 16);
FA_XR_SIZE(XrInstanceCreateInfoAndroidKHR, 32, 16);
FA_XR_AT(XrSessionCreateInfo, systemId, 24, 16);
FA_XR_SIZE(XrSessionBeginInfo, 24, 12);
FA_XR_SIZE(XrReferenceSpaceCreateInfo, 48, 40);
FA_XR_AT(XrReferenceSpaceCreateInfo, poseInReferenceSpace, 20, 12);
FA_XR_SIZE(XrSpaceLocation, 56, 48);
FA_XR_AT(XrSpaceLocation, pose, 24, 16);
FA_XR_SIZE(XrViewLocateInfo, 40, 32);
FA_XR_AT(XrViewLocateInfo, space, 32, 24);
FA_XR_SIZE(XrViewState, 24, 16);
FA_XR_SIZE(XrView, 64, 52);
FA_XR_AT(XrView, fov, 44, 36);
FA_XR_SIZE(XrFrameWaitInfo, 16, 8);
FA_XR_SIZE(XrFrameState, 40, 32);
FA_XR_AT(XrFrameState, shouldRender, 32, 24);
FA_XR_SIZE(XrFrameBeginInfo, 16, 8);
FA_XR_SIZE(XrCompositionLayerBaseHeader, 32, 24);
FA_XR_SIZE(XrFrameEndInfo, 40, 32);
FA_XR_AT(XrFrameEndInfo, layers, 32, 24);
FA_XR_SIZE(XrSwapchainSubImage, 32, 32);
FA_XR_AT(XrSwapchainSubImage, imageArrayIndex, 24, 24);
FA_XR_SIZE(XrCompositionLayerProjectionView, 96, 88);
FA_XR_AT(XrCompositionLayerProjectionView, subImage, 64, 56);
FA_XR_SIZE(XrCompositionLayerProjection, 48, 32);
FA_XR_AT(XrCompositionLayerProjection, views, 40, 28);
FA_XR_SIZE(XrCompositionLayerQuad, 112, 104);
FA_XR_AT(XrCompositionLayerQuad, subImage, 40, 32);
FA_XR_AT(XrCompositionLayerQuad, pose, 72, 64);
FA_XR_AT(XrCompositionLayerQuad, size, 100, 92);
FA_XR_SIZE(XrCompositionLayerCylinderKHR, 112, 104);
FA_XR_AT(XrCompositionLayerCylinderKHR, pose, 72, 64);
FA_XR_AT(XrCompositionLayerCylinderKHR, aspectRatio, 108, 100);
FA_XR_SIZE(XrCompositionLayerDepthInfoKHR, 64, 56);
FA_XR_AT(XrCompositionLayerDepthInfoKHR, subImage, 16, 8);
FA_XR_AT(XrCompositionLayerDepthInfoKHR, minDepth, 48, 40);
FA_XR_SIZE(XrSwapchainCreateInfo, 64, 56);
FA_XR_AT(XrSwapchainCreateInfo, format, 32, 24);
FA_XR_SIZE(XrSwapchainImageBaseHeader, 16, 8);
FA_XR_SIZE(XrSwapchainImageAcquireInfo, 16, 8);
FA_XR_SIZE(XrSwapchainImageWaitInfo, 24, 16);
FA_XR_SIZE(XrSwapchainImageReleaseInfo, 16, 8);
FA_XR_SIZE(XrSystemSpatialEntityPropertiesFB, 24, 12);
FA_XR_SIZE(XrSpatialAnchorCreateInfoFB, 64, 56);
FA_XR_SIZE(XrSpaceComponentStatusSetInfoFB, 32, 24);
FA_XR_SIZE(XrSpaceComponentStatusFB, 24, 16);
FA_XR_SIZE(XrEventDataSpatialAnchorCreateCompleteFB, 56, 48);
FA_XR_SIZE(XrEventDataSpaceSetStatusCompleteFB, 64, 56);
FA_XR_SIZE(XrSpaceSaveInfoFB, 32, 24);
FA_XR_SIZE(XrSpaceEraseInfoFB, 32, 24);
FA_XR_SIZE(XrEventDataSpaceSaveCompleteFB, 64, 56);
FA_XR_SIZE(XrEventDataSpaceEraseCompleteFB, 64, 56);
FA_XR_SIZE(XrSpaceUuidFilterInfoFB, 32, 16);
FA_XR_SIZE(XrSpaceQueryInfoFB, 48, 32);
FA_XR_SIZE(XrSpaceQueryResultFB, 24, 24);
FA_XR_SIZE(XrSpaceQueryResultsFB, 32, 20);
FA_XR_SIZE(XrEventDataSpaceQueryResultsAvailableFB, 24, 16);
FA_XR_SIZE(XrEventDataSpaceQueryCompleteFB, 32, 24);
FA_XR_SIZE(XrSystemPlaneDetectionPropertiesEXT, 24, 16);
FA_XR_SIZE(XrPlaneDetectorCreateInfoEXT, 24, 16);
FA_XR_SIZE(XrPlaneDetectorBeginInfoEXT, 112, 88);
FA_XR_SIZE(XrPlaneDetectorGetInfoEXT, 32, 24);
FA_XR_SIZE(XrPlaneDetectorLocationEXT, 80, 72);
FA_XR_SIZE(XrPlaneDetectorLocationsEXT, 32, 20);
FA_XR_SIZE(XrPlaneDetectorPolygonBufferEXT, 32, 20);
FA_XR_SIZE(XrSystemPassthroughPropertiesFB, 24, 12);
FA_XR_SIZE(XrPassthroughCreateInfoFB, 24, 16);
FA_XR_SIZE(XrPassthroughLayerCreateInfoFB, 40, 32);
FA_XR_SIZE(XrCompositionLayerPassthroughFB, 40, 32);
FA_XR_SIZE(XrSystemEnvironmentDepthPropertiesMETA, 24, 16);
FA_XR_SIZE(XrEnvironmentDepthProviderCreateInfoMETA, 24, 16);
FA_XR_SIZE(XrEnvironmentDepthSwapchainCreateInfoMETA, 24, 16);
FA_XR_SIZE(XrEnvironmentDepthSwapchainStateMETA, 24, 16);
FA_XR_SIZE(XrEnvironmentDepthImageAcquireInfoMETA, 32, 24);
FA_XR_SIZE(XrEnvironmentDepthImageViewMETA, 64, 52);
FA_XR_SIZE(XrEnvironmentDepthImageMETA, 160, 124);
FA_XR_AT(XrEnvironmentDepthImageMETA, views, 32, 20);
FA_XR_SIZE(XrEnvironmentDepthHandRemovalSetInfoMETA, 24, 12);
FA_XR_SIZE(XrNegotiateLoaderInfo, 40, 40);
FA_XR_AT(XrNegotiateLoaderInfo, minApiVersion, 24, 24);
FA_XR_SIZE(XrNegotiateRuntimeRequest, 40, 32);
FA_XR_AT(XrNegotiateRuntimeRequest, getInstanceProcAddr, 32, 24);

#undef FA_XR_SIZE
#undef FA_XR_AT

// ---------------------------------------------------------------------------
// The functions, each as X(name, parameters). The dispatch table of the engine and the lookup of the simulated runtime
// are both written from this list.
// ---------------------------------------------------------------------------
#define FA_XR_INSTANCE_FUNCTIONS(X)                                                                                    \
    X(xrDestroyInstance, (XrInstance))                                                                                 \
    X(xrGetInstanceProperties, (XrInstance, XrInstanceProperties*))                                                    \
    X(xrPollEvent, (XrInstance, XrEventDataBuffer*))                                                                   \
    X(xrResultToString, (XrInstance, XrResult, char*))                                                                 \
    X(xrGetSystem, (XrInstance, const XrSystemGetInfo*, XrSystemId*))                                                  \
    X(xrGetSystemProperties, (XrInstance, XrSystemId, XrSystemProperties*))                                            \
    X(xrEnumerateViewConfigurations,                                                                                   \
      (XrInstance, XrSystemId, std::uint32_t, std::uint32_t*, XrViewConfigurationType*))                               \
    X(xrEnumerateViewConfigurationViews,                                                                               \
      (XrInstance, XrSystemId, XrViewConfigurationType, std::uint32_t, std::uint32_t*, XrViewConfigurationView*))      \
    X(xrEnumerateEnvironmentBlendModes,                                                                                \
      (XrInstance, XrSystemId, XrViewConfigurationType, std::uint32_t, std::uint32_t*, XrEnvironmentBlendMode*))       \
    X(xrCreateSession, (XrInstance, const XrSessionCreateInfo*, XrSession*))                                           \
    X(xrDestroySession, (XrSession))                                                                                   \
    X(xrBeginSession, (XrSession, const XrSessionBeginInfo*))                                                          \
    X(xrEndSession, (XrSession))                                                                                       \
    X(xrRequestExitSession, (XrSession))                                                                               \
    X(xrEnumerateReferenceSpaces, (XrSession, std::uint32_t, std::uint32_t*, XrReferenceSpaceType*))                   \
    X(xrCreateReferenceSpace, (XrSession, const XrReferenceSpaceCreateInfo*, XrSpace*))                                \
    X(xrGetReferenceSpaceBoundsRect, (XrSession, XrReferenceSpaceType, XrExtent2Df*))                                  \
    X(xrDestroySpace, (XrSpace))                                                                                       \
    X(xrLocateSpace, (XrSpace, XrSpace, XrTime, XrSpaceLocation*))                                                     \
    X(xrLocateViews, (XrSession, const XrViewLocateInfo*, XrViewState*, std::uint32_t, std::uint32_t*, XrView*))       \
    X(xrWaitFrame, (XrSession, const XrFrameWaitInfo*, XrFrameState*))                                                 \
    X(xrBeginFrame, (XrSession, const XrFrameBeginInfo*))                                                              \
    X(xrEndFrame, (XrSession, const XrFrameEndInfo*))                                                                  \
    X(xrEnumerateSwapchainFormats, (XrSession, std::uint32_t, std::uint32_t*, std::int64_t*))                          \
    X(xrCreateSwapchain, (XrSession, const XrSwapchainCreateInfo*, XrSwapchain*))                                      \
    X(xrDestroySwapchain, (XrSwapchain))                                                                               \
    X(xrEnumerateSwapchainImages, (XrSwapchain, std::uint32_t, std::uint32_t*, XrSwapchainImageBaseHeader*))           \
    X(xrAcquireSwapchainImage, (XrSwapchain, const XrSwapchainImageAcquireInfo*, std::uint32_t*))                      \
    X(xrWaitSwapchainImage, (XrSwapchain, const XrSwapchainImageWaitInfo*))                                            \
    X(xrReleaseSwapchainImage, (XrSwapchain, const XrSwapchainImageReleaseInfo*))

// The two that are looked up before an instance exists.
#define FA_XR_GLOBAL_FUNCTIONS(X)                                                                                      \
    X(xrEnumerateInstanceExtensionProperties, (const char*, std::uint32_t, std::uint32_t*, XrExtensionProperties*))    \
    X(xrCreateInstance, (const XrInstanceCreateInfo*, XrInstance*))

#define FA_XR_DECLARE_PFN(name, params) using PFN_##name = XrResult(FA_XRAPI_PTR*) params;
FA_XR_GLOBAL_FUNCTIONS(FA_XR_DECLARE_PFN)
FA_XR_INSTANCE_FUNCTIONS(FA_XR_DECLARE_PFN)
#undef FA_XR_DECLARE_PFN

}  // namespace fa::openxr
