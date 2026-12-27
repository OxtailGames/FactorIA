// A simulated OpenXR runtime for the tests, built as a shared library with its manifest and never shipped. It does what
// the engine calls, keeps the session states of the specification, and writes down every call the specification does not
// allow (Control::violations). Single threaded like the tests that drive it, behind one lock. It links nothing of the
// engine: only the engine's declarations of the OpenXR types.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <ctime>
#include <deque>
#include <limits>
#include <map>
#include <mutex>
#include <optional>
#include <set>
#include <string>
#include <type_traits>
#include <vector>

#include "fake_runtime.h"
#include "fa/platform/openxr.h"
#include "fa/platform/openxr_graphics.h"
#include "fake_input_state.h"

#if defined(_WIN32)
union _LARGE_INTEGER;  // what xrConvertWin32PerformanceCounterToTimeKHR takes
using ClockReading = _LARGE_INTEGER;
#define FA_XR_FAKE_EXPORT extern "C" __declspec(dllexport)
#else
using ClockReading = timespec;
#define FA_XR_FAKE_EXPORT extern "C" __attribute__((visibility("default")))
#endif

using namespace fa::openxr;

namespace {

constexpr XrDuration kPeriod = 11'111'111;  // 90 Hz
constexpr XrTime kStartTime = 1'000'000'000;
constexpr float kEyeHeight = 1.6f;
constexpr std::uint32_t kImages = 3;

enum class Kind {
    Instance,
    Session,
    Space,
    Swapchain,
    ActionSet,
    Action,
    HandTracker,
    PlaneDetector,
    DepthProvider,
    DepthSwapchain
};

struct Object {
    Kind kind = Kind::Instance;
    XrReferenceSpaceType space = XR_REFERENCE_SPACE_TYPE_LOCAL;
    // Of a swapchain.
    std::uint32_t width = 0, height = 0, layers = 0, next = 0;
    int acquired = -1, last = -1;  // last: the image released last
    bool waited = false, released = false;
    std::int64_t format = 0;
    std::vector<std::uint64_t> images;  // handles, in the order enumerated
    // Of an action space (its action) and of a hand tracker: 0 left, 1 right, 2 the eyes; -1 neither.
    std::uint64_t action = 0;
    int hand = -1;
    bool sourced = false;  // a hand tracker that was told which data sources the application takes
};

// The API of a session: none (headless), the fake one or a real one.
enum class Api { None, Fake, D3d11, D3d12, Vulkan, OpenGL };

struct Scheduled {
    int frames = 0;
    std::string what;
    int value = 0;
};

struct Failure {
    int result = 0, skip = 0, count = 0;
};

// A spatial anchor's space, by its handle.
struct FakeAnchor {
    XrPosef pose{};
    std::string uuid;  // its 16 bytes
    bool locatable = false, storable = false;
};

struct State {
    // The script.
    std::map<std::string, int> options;
    std::set<std::string> extensions{"XR_MND_headless", "XR_EXT_local_floor", "XR_EXT_hand_tracking"};
    std::map<std::string, Failure> failures;
    std::vector<Scheduled> scheduled;
    float position[3] = {0, kEyeHeight, 0}, perFrame[3] = {0, 0, 0};
    float yaw = 0, yawPerFrame = 0;
    float boundsWidth = 3.0f, boundsDepth = 2.5f;

    // The runtime.
    std::map<std::uint64_t, Object> objects;
    std::uint64_t nextHandle = 1;
    std::set<std::string> enabled;
    std::deque<XrEventDataBuffer> events;
    XrVersion apiVersion = 0;
    std::uint64_t instance = 0, session = 0;
    XrSessionState sessionState = XR_SESSION_STATE_UNKNOWN;
    bool running = false, exitRequested = false, lost = false, instanceLost = false;
    bool requirementsAsked = false, headless = false;
    bool frameWaited = false, frameBegun = false;
    XrTime predicted = 0;
    Api api = Api::None;
    XrAdapterLuid adapter{};
    std::vector<std::int64_t> formats;
    fa_xr_fake::SwapchainImageMaker makeImage = nullptr;
    void* makeContext = nullptr;
    std::uint64_t shown[2] = {0, 0};
    std::optional<std::array<XrPosef, 2>> layerPoses;            // of the last frame's projection layer
    std::vector<fa_xr_fake::LayerInfo> layers;                   // of the last frame
    std::array<std::optional<fa_xr_fake::DepthInfo>, 2> depths;  // of its projection views
    std::string vulkanInstanceExtensions, vulkanDeviceExtensions;
    void* vulkanPhysicalDevice = nullptr;
    PFN_fa_vkVoidFunction vulkanLoader = nullptr;  // vkGetInstanceProcAddr of the instance made through the runtime
    int frames = 0;                                // xrWaitFrame calls of this session

    std::map<std::uint64_t, FakeAnchor> anchors;
    std::map<std::string, XrPosef> savedAnchors;
    std::map<std::uint64_t, std::string> anchorQueries;

    // What the test reads.
    std::string violations, history, applicationName;
    std::map<std::string, int> calls;
    std::int64_t requestedApiVersion = 0;
    fa_xr_fake::InputState input;
};

State g;
std::recursive_mutex g_mutex;

int option(const char* key, int fallback) {
    const auto it = g.options.find(key);
    return it == g.options.end() ? fallback : it->second;
}

void violation(const std::string& what) { g.violations += what + "\n"; }

template <class H>
H to_handle(std::uint64_t id) {
    if constexpr (std::is_pointer_v<H>)
        return reinterpret_cast<H>(static_cast<std::uintptr_t>(id));
    else
        return static_cast<H>(id);
}
template <class H>
std::uint64_t to_id(H handle) {
    if constexpr (std::is_pointer_v<H>)
        return static_cast<std::uint64_t>(reinterpret_cast<std::uintptr_t>(handle));
    else
        return static_cast<std::uint64_t>(handle);
}

Object* find(std::uint64_t id, Kind kind, const char* function) {
    const auto it = g.objects.find(id);
    if (it == g.objects.end() || it->second.kind != kind) {
        violation(std::string("handle_invalid:") + function);
        return nullptr;
    }
    return &it->second;
}

std::uint64_t make_object(Kind kind) {
    const std::uint64_t id = g.nextHandle++;
    g.objects[id].kind = kind;
    return id;
}

// Counts the call; the XrResult the script wants it to return, or XR_SUCCESS to run it.
XrResult enter(const char* function, bool logged = true) {
    ++g.calls[function];
    if (logged) g.history += std::string(function) + "\n";
    const auto it = g.failures.find(function);
    if (it == g.failures.end() || it->second.count <= 0) return XR_SUCCESS;
    if (it->second.skip > 0) {
        --it->second.skip;
        return XR_SUCCESS;
    }
    --it->second.count;
    const auto result = static_cast<XrResult>(it->second.result);
    if (result == XR_ERROR_SESSION_LOST || result == XR_ERROR_INSTANCE_LOST || result == XR_ERROR_RUNTIME_UNAVAILABLE)
        g.lost = true;  // as a real runtime: what is lost stays lost until it is destroyed
    return result;
}

#define FA_XR_ENTER(name)                                                                                              \
    std::lock_guard lock(g_mutex);                                                                                     \
    if (const XrResult injected = enter(name); injected != 0) return injected

bool typed(XrStructureType type, XrStructureType wanted, const char* what) {
    if (type == wanted) return true;
    violation(std::string("type_wrong:") + what);
    return false;
}

XrResult lost_result() { return g.instanceLost ? XR_ERROR_INSTANCE_LOST : XR_ERROR_SESSION_LOST; }

#include "fake_planes.inl"
#include "fake_depth.inl"

// ---------------------------------------------------------------------------
// Events and session states
// ---------------------------------------------------------------------------
template <class T>
void push_event(const T& event) {
    XrEventDataBuffer buffer{};
    static_assert(sizeof(T) <= sizeof(buffer));
    std::memcpy(&buffer, &event, sizeof(T));
    g.events.push_back(buffer);
}

void push_state(XrSessionState state) {
    if (g.session == 0) return;
    XrEventDataSessionStateChanged event{};
    event.type = XR_TYPE_EVENT_DATA_SESSION_STATE_CHANGED;
    event.session = to_handle<XrSession>(g.session);
    event.state = state;
    event.time = g.predicted;
    push_event(event);
}

void act(const std::string& what, int value) {
    if (what == "state") {
        push_state(static_cast<XrSessionState>(value));
    } else if (what == "sleep") {
        push_state(XR_SESSION_STATE_SYNCHRONIZED);
        push_state(XR_SESSION_STATE_STOPPING);
    } else if (what == "wake") {
        push_state(XR_SESSION_STATE_READY);
    } else if (what == "quit") {
        g.exitRequested = true;
        push_state(XR_SESSION_STATE_SYNCHRONIZED);
        push_state(XR_SESSION_STATE_STOPPING);
    } else if (what == "lossPending") {
        push_state(XR_SESSION_STATE_LOSS_PENDING);
    } else if (what == "instanceLoss") {
        g.instanceLost = g.lost = true;
        XrEventDataInstanceLossPending event{};
        event.type = XR_TYPE_EVENT_DATA_INSTANCE_LOSS_PENDING;
        event.lossTime = g.predicted;
        push_event(event);
    } else if (what == "recentre") {
        XrEventDataReferenceSpaceChangePending event{};
        event.type = XR_TYPE_EVENT_DATA_REFERENCE_SPACE_CHANGE_PENDING;
        event.session = to_handle<XrSession>(g.session);
        event.referenceSpaceType = XR_REFERENCE_SPACE_TYPE_LOCAL;
        event.changeTime = g.predicted;
        event.poseInPreviousSpace.orientation.w = 1.0f;
        push_event(event);
    } else {
        violation("test_unknown_action:" + what);
    }
}

void forget_session() {
    g.session = 0;
    g.sessionState = XR_SESSION_STATE_UNKNOWN;
    g.running = g.exitRequested = g.frameWaited = g.frameBegun = g.headless = false;
    g.api = Api::None;
    g.shown[0] = g.shown[1] = 0;
    g.events.clear();
    g.frames = 0;
    g.input.attached = g.input.synced = false;  // what the program suggested belongs to the instance
}

void forget_instance() {
    forget_session();
    g.instance = 0;
    g.enabled.clear();
    g.lost = g.instanceLost = g.requirementsAsked = false;
    g.input.paths.clear();
    g.input.actions.clear();
    g.input.suggested.clear();
}

// ---------------------------------------------------------------------------
// Poses
// ---------------------------------------------------------------------------
// "quatPercent" (100): the length of every quaternion located, since a runtime's are not quite of length 1.
XrQuaternionf sized(const XrQuaternionf& q) {
    const float s = static_cast<float>(option("quatPercent", 100)) / 100.0f;
    return {q.x * s, q.y * s, q.z * s, q.w * s};
}

XrPosef head_in_space(XrReferenceSpaceType space) {
    const float frame = static_cast<float>(g.frames > 0 ? g.frames - 1 : 0);
    const float yaw = (g.yaw + g.yawPerFrame * frame) * 3.14159265f / 180.0f;
    XrPosef pose{};
    pose.orientation = sized({0.0f, std::sin(yaw * 0.5f), 0.0f, std::cos(yaw * 0.5f)});
    pose.position = {g.position[0] + g.perFrame[0] * frame, g.position[1] + g.perFrame[1] * frame,
                     g.position[2] + g.perFrame[2] * frame};
    if (space == XR_REFERENCE_SPACE_TYPE_LOCAL) pose.position.y -= kEyeHeight;  // the origin is where the head began
    if (option("badPose", 0) != 0) {
        pose.position.x = std::numeric_limits<float>::quiet_NaN();
        pose.orientation = {0, 0, 0, 0};
    }
    return pose;
}

XrFlags64 pose_flags() {
    XrFlags64 flags = XR_SPACE_LOCATION_ORIENTATION_VALID_BIT | XR_SPACE_LOCATION_POSITION_VALID_BIT;
    if (option("tracked", 1) != 0)
        flags |= XR_SPACE_LOCATION_ORIENTATION_TRACKED_BIT | XR_SPACE_LOCATION_POSITION_TRACKED_BIT;
    return flags;
}

#include "fake_anchors.inl"
#include "fake_input.inl"

// The two-call idiom.
template <class T>
XrResult enumerate(const std::vector<T>& values, std::uint32_t capacity, std::uint32_t* count, T* out) {
    if (!count) return XR_ERROR_VALIDATION_FAILURE;
    *count = static_cast<std::uint32_t>(values.size());
    if (capacity == 0) return XR_SUCCESS;
    if (capacity < values.size()) return XR_ERROR_SIZE_INSUFFICIENT;
    std::copy(values.begin(), values.end(), out);
    return XR_SUCCESS;
}

// ---------------------------------------------------------------------------
// The functions
// ---------------------------------------------------------------------------
XrResult FA_XRAPI_CALL fakeEnumerateInstanceExtensionProperties(const char* layer, std::uint32_t capacity,
                                                                std::uint32_t* count, XrExtensionProperties* out) {
    FA_XR_ENTER("xrEnumerateInstanceExtensionProperties");
    if (layer || !count) return XR_ERROR_VALIDATION_FAILURE;
    *count = static_cast<std::uint32_t>(g.extensions.size());
    if (capacity == 0) return XR_SUCCESS;
    if (capacity < g.extensions.size()) return XR_ERROR_SIZE_INSUFFICIENT;
    std::size_t i = 0;
    for (const std::string& name : g.extensions) {
        typed(out[i].type, XR_TYPE_EXTENSION_PROPERTIES, "XrExtensionProperties");
        std::snprintf(out[i].extensionName, XR_MAX_EXTENSION_NAME_SIZE, "%s", name.c_str());
        out[i].extensionVersion = 1;
        ++i;
    }
    return XR_SUCCESS;
}

// XR_KHR_loader_init of an Android runtime (the option "loaderInit" offers it through xrGetInstanceProcAddr).
XrResult FA_XRAPI_CALL fakeInitializeLoader(const XrLoaderInitInfoAndroidKHR* info) {
    FA_XR_ENTER("xrInitializeLoaderKHR");
    if (!info || !info->applicationVM || !info->applicationContext) return XR_ERROR_VALIDATION_FAILURE;
    typed(info->type, XR_TYPE_LOADER_INIT_INFO_ANDROID_KHR, "XrLoaderInitInfoAndroidKHR");
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeSetAndroidApplicationThread(XrSession session, XrAndroidThreadTypeKHR type, std::uint32_t) {
    FA_XR_ENTER("xrSetAndroidApplicationThreadKHR");
    if (!find(to_id(session), Kind::Session, "xrSetAndroidApplicationThreadKHR")) return XR_ERROR_HANDLE_INVALID;
    if (type != XR_ANDROID_THREAD_TYPE_RENDERER_MAIN_KHR) violation("thread_type_unexpected");
    return XR_SUCCESS;
}

// XR_FB_display_refresh_rate: a display of 72, 90 and 120 Hz; the option "rate" is the one in use.
XrResult FA_XRAPI_CALL fakeEnumerateDisplayRefreshRates(XrSession session, std::uint32_t capacity, std::uint32_t* count,
                                                        float* rates) {
    FA_XR_ENTER("xrEnumerateDisplayRefreshRatesFB");
    if (!find(to_id(session), Kind::Session, "xrEnumerateDisplayRefreshRatesFB") || !count)
        return XR_ERROR_HANDLE_INVALID;
    *count = 3;
    if (capacity == 0) return XR_SUCCESS;
    if (capacity < 3 || !rates) return XR_ERROR_SIZE_INSUFFICIENT;
    rates[0] = 72.0f;
    rates[1] = 90.0f;
    rates[2] = 120.0f;
    return XR_SUCCESS;
}
XrResult FA_XRAPI_CALL fakeGetDisplayRefreshRate(XrSession session, float* rate) {
    FA_XR_ENTER("xrGetDisplayRefreshRateFB");
    if (!find(to_id(session), Kind::Session, "xrGetDisplayRefreshRateFB") || !rate) return XR_ERROR_HANDLE_INVALID;
    *rate = static_cast<float>(option("rate", 72));
    return XR_SUCCESS;
}
XrResult FA_XRAPI_CALL fakeRequestDisplayRefreshRate(XrSession session, float rate) {
    FA_XR_ENTER("xrRequestDisplayRefreshRateFB");
    if (!find(to_id(session), Kind::Session, "xrRequestDisplayRefreshRateFB")) return XR_ERROR_HANDLE_INVALID;
    if (rate != 0.0f && rate != 72.0f && rate != 90.0f && rate != 120.0f) violation("refresh_rate_not_offered");
    g.options["rate"] = static_cast<int>(rate);
    return XR_SUCCESS;
}
XrResult FA_XRAPI_CALL fakeSetPerformanceLevel(XrSession session, XrPerfSettingsDomainEXT domain,
                                               XrPerfSettingsLevelEXT level) {
    FA_XR_ENTER("xrPerfSettingsSetPerformanceLevelEXT");
    if (!find(to_id(session), Kind::Session, "xrPerfSettingsSetPerformanceLevelEXT")) return XR_ERROR_HANDLE_INVALID;
    g.history +=
        "level " + std::to_string(static_cast<int>(domain)) + " " + std::to_string(static_cast<int>(level)) + "\n";
    return XR_SUCCESS;
}

// XR_FB_passthrough: one set of cameras and one layer. The history says what became of them.
XrResult FA_XRAPI_CALL fakeCreatePassthrough(XrSession session, const XrPassthroughCreateInfoFB* info,
                                             XrPassthroughFB* out) {
    FA_XR_ENTER("xrCreatePassthroughFB");
    if (!find(to_id(session), Kind::Session, "xrCreatePassthroughFB") || !out) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_PASSTHROUGH_CREATE_INFO_FB, "XrPassthroughCreateInfoFB");
    *out = reinterpret_cast<XrPassthroughFB>(static_cast<std::uintptr_t>(0x51));
    g.history += "passthrough created\n";
    return XR_SUCCESS;
}
XrResult FA_XRAPI_CALL fakeDestroyPassthrough(XrPassthroughFB) {
    FA_XR_ENTER("xrDestroyPassthroughFB");
    g.history += "passthrough destroyed\n";
    return XR_SUCCESS;
}
XrResult FA_XRAPI_CALL fakeStartPassthrough(XrPassthroughFB) {
    FA_XR_ENTER("xrPassthroughStartFB");
    g.history += "passthrough started\n";
    return XR_SUCCESS;
}
XrResult FA_XRAPI_CALL fakePausePassthrough(XrPassthroughFB) {
    FA_XR_ENTER("xrPassthroughPauseFB");
    g.history += "passthrough paused\n";
    return XR_SUCCESS;
}
XrResult FA_XRAPI_CALL fakeCreatePassthroughLayer(XrSession session, const XrPassthroughLayerCreateInfoFB* info,
                                                  XrPassthroughLayerFB* out) {
    FA_XR_ENTER("xrCreatePassthroughLayerFB");
    if (!find(to_id(session), Kind::Session, "xrCreatePassthroughLayerFB") || !out) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_PASSTHROUGH_LAYER_CREATE_INFO_FB, "XrPassthroughLayerCreateInfoFB");
    *out = reinterpret_cast<XrPassthroughLayerFB>(static_cast<std::uintptr_t>(0x52));
    g.history += "passthrough layer created\n";
    return XR_SUCCESS;
}
XrResult FA_XRAPI_CALL fakeDestroyPassthroughLayer(XrPassthroughLayerFB) {
    FA_XR_ENTER("xrDestroyPassthroughLayerFB");
    g.history += "passthrough layer destroyed\n";
    return XR_SUCCESS;
}
XrResult FA_XRAPI_CALL fakePausePassthroughLayer(XrPassthroughLayerFB) {
    FA_XR_ENTER("xrPassthroughLayerPauseFB");
    return XR_SUCCESS;
}
XrResult FA_XRAPI_CALL fakeResumePassthroughLayer(XrPassthroughLayerFB) {
    FA_XR_ENTER("xrPassthroughLayerResumeFB");
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeCreateInstance(const XrInstanceCreateInfo* info, XrInstance* out) {
    FA_XR_ENTER("xrCreateInstance");
    if (!info || !out) return XR_ERROR_VALIDATION_FAILURE;
    typed(info->type, XR_TYPE_INSTANCE_CREATE_INFO, "XrInstanceCreateInfo");
    if (g.instance != 0) {
        violation("instance_second");
        return XR_ERROR_LIMIT_REACHED;
    }
    const XrApplicationInfo& app = info->applicationInfo;
    if (app.applicationName[0] == '\0') violation("application_name_empty");
    const std::uint32_t minor = version_minor(app.apiVersion);
    if (version_major(app.apiVersion) != 1 || minor > static_cast<std::uint32_t>(option("apiMinor", 1)) ||
        (minor == 1 && option("rejectApi11", 0) != 0))
        return XR_ERROR_API_VERSION_UNSUPPORTED;
    for (std::uint32_t i = 0; i < info->enabledExtensionCount; ++i) {
        if (g.extensions.count(info->enabledExtensionNames[i]) == 0) return XR_ERROR_EXTENSION_NOT_PRESENT;
        g.enabled.insert(info->enabledExtensionNames[i]);
    }
    if (g.enabled.count(XR_KHR_ANDROID_CREATE_INSTANCE_EXTENSION_NAME) != 0) {
        const auto* android = static_cast<const XrInstanceCreateInfoAndroidKHR*>(info->next);
        if (!android || android->type != XR_TYPE_INSTANCE_CREATE_INFO_ANDROID_KHR || !android->applicationVM ||
            !android->applicationActivity) {
            violation("android_instance_info_missing");
            return XR_ERROR_VALIDATION_FAILURE;
        }
    }
    g.apiVersion = app.apiVersion;
    g.requestedApiVersion = static_cast<std::int64_t>(app.apiVersion);
    g.applicationName.assign(app.applicationName, strnlen(app.applicationName, XR_MAX_APPLICATION_NAME_SIZE));
    g.instance = make_object(Kind::Instance);
    *out = to_handle<XrInstance>(g.instance);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeDestroyInstance(XrInstance instance) {
    FA_XR_ENTER("xrDestroyInstance");
    if (!find(to_id(instance), Kind::Instance, "xrDestroyInstance")) return XR_ERROR_HANDLE_INVALID;
    if (g.objects.size() > 1) violation("instance_destroyed_with_children");
    g.objects.clear();
    forget_instance();
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeGetInstanceProperties(XrInstance instance, XrInstanceProperties* out) {
    FA_XR_ENTER("xrGetInstanceProperties");
    if (!find(to_id(instance), Kind::Instance, "xrGetInstanceProperties")) return XR_ERROR_HANDLE_INVALID;
    typed(out->type, XR_TYPE_INSTANCE_PROPERTIES, "XrInstanceProperties");
    out->runtimeVersion = make_version(2, 5, 1);
    std::snprintf(out->runtimeName, XR_MAX_RUNTIME_NAME_SIZE, "%s", "FactorIA simulated runtime");
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakePollEvent(XrInstance instance, XrEventDataBuffer* out) {
    std::lock_guard lock(g_mutex);
    if (const XrResult injected = enter("xrPollEvent", false); injected != 0) return injected;
    if (!find(to_id(instance), Kind::Instance, "xrPollEvent")) return XR_ERROR_HANDLE_INVALID;
    typed(out->type, XR_TYPE_EVENT_DATA_BUFFER, "XrEventDataBuffer");
    if (g.events.empty()) return XR_EVENT_UNAVAILABLE;
    *out = g.events.front();
    g.events.pop_front();
    if (out->type == XR_TYPE_EVENT_DATA_SESSION_STATE_CHANGED) {
        XrEventDataSessionStateChanged event{};
        std::memcpy(&event, out, sizeof(event));
        g.sessionState = event.state;
        if (event.state == XR_SESSION_STATE_LOSS_PENDING) g.lost = true;
    }
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeResultToString(XrInstance instance, XrResult value, char* buffer) {
    FA_XR_ENTER("xrResultToString");
    if (!find(to_id(instance), Kind::Instance, "xrResultToString")) return XR_ERROR_HANDLE_INVALID;
    std::snprintf(buffer, XR_MAX_RESULT_STRING_SIZE, "XR_UNKNOWN_FAILURE_%d", static_cast<int>(value));
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeGetSystem(XrInstance instance, const XrSystemGetInfo* info, XrSystemId* out) {
    FA_XR_ENTER("xrGetSystem");
    if (!find(to_id(instance), Kind::Instance, "xrGetSystem")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_SYSTEM_GET_INFO, "XrSystemGetInfo");
    if (info->formFactor != XR_FORM_FACTOR_HEAD_MOUNTED_DISPLAY) return XR_ERROR_FORM_FACTOR_UNSUPPORTED;
    if (option("headset", 1) == 0) return XR_ERROR_FORM_FACTOR_UNAVAILABLE;
    *out = 7;
    return XR_SUCCESS;
}

bool system_ok(XrInstance instance, XrSystemId system, const char* function) {
    if (!find(to_id(instance), Kind::Instance, function)) return false;
    if (system == 7) return true;
    violation(std::string("system_invalid:") + function);
    return false;
}

XrResult FA_XRAPI_CALL fakeGetSystemProperties(XrInstance instance, XrSystemId system, XrSystemProperties* out) {
    FA_XR_ENTER("xrGetSystemProperties");
    if (!system_ok(instance, system, "xrGetSystemProperties")) return XR_ERROR_SYSTEM_INVALID;
    typed(out->type, XR_TYPE_SYSTEM_PROPERTIES, "XrSystemProperties");
    out->systemId = system;
    out->vendorId = 4242;
    std::snprintf(out->systemName, XR_MAX_SYSTEM_NAME_SIZE, "%s", "Simulated headset");
    out->graphicsProperties = {4096, 4096, 16};
    out->trackingProperties = {1, 1};
    fill_system_chain(out->next);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeEnumerateViewConfigurations(XrInstance instance, XrSystemId system, std::uint32_t capacity,
                                                       std::uint32_t* count, XrViewConfigurationType* out) {
    FA_XR_ENTER("xrEnumerateViewConfigurations");
    if (!system_ok(instance, system, "xrEnumerateViewConfigurations")) return XR_ERROR_SYSTEM_INVALID;
    std::vector<XrViewConfigurationType> types{XR_VIEW_CONFIGURATION_TYPE_PRIMARY_MONO};
    if (option("mono", 0) == 0) types.insert(types.begin(), XR_VIEW_CONFIGURATION_TYPE_PRIMARY_STEREO);
    return enumerate(types, capacity, count, out);
}

XrResult FA_XRAPI_CALL fakeEnumerateViewConfigurationViews(XrInstance instance, XrSystemId system,
                                                           XrViewConfigurationType type, std::uint32_t capacity,
                                                           std::uint32_t* count, XrViewConfigurationView* out) {
    FA_XR_ENTER("xrEnumerateViewConfigurationViews");
    if (!system_ok(instance, system, "xrEnumerateViewConfigurationViews")) return XR_ERROR_SYSTEM_INVALID;
    if (type != XR_VIEW_CONFIGURATION_TYPE_PRIMARY_STEREO) return XR_ERROR_VIEW_CONFIGURATION_TYPE_UNSUPPORTED;
    for (std::uint32_t i = 0; i < std::min(capacity, 2u); ++i)
        typed(out[i].type, XR_TYPE_VIEW_CONFIGURATION_VIEW, "XrViewConfigurationView");
    XrViewConfigurationView view{};
    view.type = XR_TYPE_VIEW_CONFIGURATION_VIEW;
    view.recommendedImageRectWidth = static_cast<std::uint32_t>(option("eyeWidth", 1440));
    view.maxImageRectWidth = 2 * view.recommendedImageRectWidth;
    view.recommendedImageRectHeight = static_cast<std::uint32_t>(option("eyeHeight", 1600));
    view.maxImageRectHeight = 2 * view.recommendedImageRectHeight;
    view.recommendedSwapchainSampleCount = 1;
    view.maxSwapchainSampleCount = 4;
    return enumerate(std::vector<XrViewConfigurationView>(2, view), capacity, count, out);
}

XrResult FA_XRAPI_CALL fakeEnumerateEnvironmentBlendModes(XrInstance instance, XrSystemId system,
                                                          XrViewConfigurationType, std::uint32_t capacity,
                                                          std::uint32_t* count, XrEnvironmentBlendMode* out) {
    FA_XR_ENTER("xrEnumerateEnvironmentBlendModes");
    if (!system_ok(instance, system, "xrEnumerateEnvironmentBlendModes")) return XR_ERROR_SYSTEM_INVALID;
    std::vector<XrEnvironmentBlendMode> modes{XR_ENVIRONMENT_BLEND_MODE_ADDITIVE};
    if (option("additive", 0) == 0) modes.insert(modes.begin(), XR_ENVIRONMENT_BLEND_MODE_OPAQUE);
    if (option("alpha", 0) != 0) modes.push_back(XR_ENVIRONMENT_BLEND_MODE_ALPHA_BLEND);
    return enumerate(modes, capacity, count, out);
}

XrResult FA_XRAPI_CALL fakeGetFakeGraphicsRequirements(XrInstance instance, XrSystemId system) {
    FA_XR_ENTER("xrGetFakeGraphicsRequirementsFA");
    if (!system_ok(instance, system, "xrGetFakeGraphicsRequirementsFA")) return XR_ERROR_SYSTEM_INVALID;
    g.requirementsAsked = true;
    return XR_SUCCESS;
}

// ---------------------------------------------------------------------------
// Real graphics APIs
// ---------------------------------------------------------------------------
// One function per name, so that calls() and fail() tell them apart.
constexpr char kD3d11Requirements[] = "xrGetD3D11GraphicsRequirementsKHR";
constexpr char kD3d12Requirements[] = "xrGetD3D12GraphicsRequirementsKHR";
constexpr char kVulkanRequirements[] = "xrGetVulkanGraphicsRequirementsKHR";
constexpr char kVulkan2Requirements[] = "xrGetVulkanGraphicsRequirements2KHR";
constexpr char kGlRequirements[] = "xrGetOpenGLGraphicsRequirementsKHR";
constexpr char kGlesRequirements[] = "xrGetOpenGLESGraphicsRequirementsKHR";

template <const char* Name>
XrResult FA_XRAPI_CALL fakeGetD3DRequirements(XrInstance instance, XrSystemId system, void* requirements) {
    FA_XR_ENTER(Name);
    if (!system_ok(instance, system, Name)) return XR_ERROR_SYSTEM_INVALID;
    auto* out = static_cast<XrGraphicsRequirementsD3DKHR*>(requirements);
    out->adapterLuid = g.adapter;
    out->minFeatureLevel = 0xb000;
    g.requirementsAsked = true;
    return XR_SUCCESS;
}

// Vulkan (and OpenGL, of the same layout): a lowest version and no highest.
template <const char* Name>
XrResult FA_XRAPI_CALL fakeGetVersionRequirements(XrInstance instance, XrSystemId system, void* requirements) {
    FA_XR_ENTER(Name);
    if (!system_ok(instance, system, Name)) return XR_ERROR_SYSTEM_INVALID;
    auto* out = static_cast<XrGraphicsRequirementsVulkanKHR*>(requirements);
    out->minApiVersionSupported = make_version(1, static_cast<std::uint32_t>(option("vulkanMinMinor", 0)), 0);
    out->maxApiVersionSupported = make_version(9, 0, 0);
    g.requirementsAsked = true;
    return XR_SUCCESS;
}

XrResult give_text(const std::string& text, std::uint32_t capacity, std::uint32_t* count, char* names) {
    *count = static_cast<std::uint32_t>(text.size() + 1);
    if (capacity == 0) return XR_SUCCESS;
    if (capacity < text.size() + 1) return XR_ERROR_SIZE_INSUFFICIENT;
    std::memcpy(names, text.c_str(), text.size() + 1);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeGetVulkanInstanceExtensions(XrInstance, XrSystemId, std::uint32_t capacity,
                                                       std::uint32_t* count, char* names) {
    FA_XR_ENTER("xrGetVulkanInstanceExtensionsKHR");
    return give_text(g.vulkanInstanceExtensions, capacity, count, names);
}
XrResult FA_XRAPI_CALL fakeGetVulkanDeviceExtensions(XrInstance, XrSystemId, std::uint32_t capacity,
                                                     std::uint32_t* count, char* names) {
    FA_XR_ENTER("xrGetVulkanDeviceExtensionsKHR");
    return give_text(g.vulkanDeviceExtensions, capacity, count, names);
}

// The few Vulkan calls the runtime makes, declared as the loader takes them.
using VkGetProc = PFN_fa_vkVoidFunction(FA_XRAPI_PTR*)(const void* instance, const char* name);
using VkCreateInstance = std::int32_t(FA_XRAPI_PTR*)(const void* info, const void* allocator, void** instance);
using VkCreateDevice = std::int32_t(FA_XRAPI_PTR*)(void* physical, const void* info, const void* allocator,
                                                   void** device);
using VkEnumeratePhysicalDevices = std::int32_t(FA_XRAPI_PTR*)(void* instance, std::uint32_t* count, void** devices);

template <class F>
F vk_function(const void* instance, const char* name) {
    return reinterpret_cast<F>(reinterpret_cast<VkGetProc>(g.vulkanLoader)(instance, name));
}

void* g_vulkanInstance = nullptr;  // the one the runtime made

XrResult FA_XRAPI_CALL fakeCreateVulkanInstance(XrInstance instance, const XrVulkanInstanceCreateInfoKHR* info,
                                                void** out, std::int32_t* result) {
    FA_XR_ENTER("xrCreateVulkanInstanceKHR");
    if (!system_ok(instance, info->systemId, "xrCreateVulkanInstanceKHR")) return XR_ERROR_SYSTEM_INVALID;
    typed(info->type, XR_TYPE_VULKAN_INSTANCE_CREATE_INFO_KHR, "XrVulkanInstanceCreateInfoKHR");
    if (!g.requirementsAsked) violation("requirements_missing");
    g.vulkanLoader = info->pfnGetInstanceProcAddr;
    const auto create = vk_function<VkCreateInstance>(nullptr, "vkCreateInstance");
    if (!create) return XR_ERROR_VALIDATION_FAILURE;
    *result = create(info->vulkanCreateInfo, info->vulkanAllocator, out);
    g_vulkanInstance = *result == 0 ? *out : nullptr;
    return XR_SUCCESS;
}

void* first_physical_device(void* instance) {
    if (g.vulkanPhysicalDevice) return g.vulkanPhysicalDevice;
    if (!g.vulkanLoader) return nullptr;
    const auto enumerate_devices = vk_function<VkEnumeratePhysicalDevices>(instance, "vkEnumeratePhysicalDevices");
    std::uint32_t count = 0;
    if (!enumerate_devices || enumerate_devices(instance, &count, nullptr) < 0 || count == 0) return nullptr;
    std::vector<void*> devices(count, nullptr);
    if (enumerate_devices(instance, &count, devices.data()) < 0) return nullptr;
    return devices[0];
}

XrResult FA_XRAPI_CALL fakeGetVulkanGraphicsDevice(XrInstance, XrSystemId, void* vkInstance, void** out) {
    FA_XR_ENTER("xrGetVulkanGraphicsDeviceKHR");
    *out = first_physical_device(vkInstance);
    return *out ? XR_SUCCESS : XR_ERROR_RUNTIME_FAILURE;
}
XrResult FA_XRAPI_CALL fakeGetVulkanGraphicsDevice2(XrInstance, const XrVulkanGraphicsDeviceGetInfoKHR* info,
                                                    void** out) {
    FA_XR_ENTER("xrGetVulkanGraphicsDevice2KHR");
    typed(info->type, XR_TYPE_VULKAN_GRAPHICS_DEVICE_GET_INFO_KHR, "XrVulkanGraphicsDeviceGetInfoKHR");
    *out = first_physical_device(info->vulkanInstance);
    return *out ? XR_SUCCESS : XR_ERROR_RUNTIME_FAILURE;
}

XrResult FA_XRAPI_CALL fakeCreateVulkanDevice(XrInstance, const XrVulkanDeviceCreateInfoKHR* info, void** out,
                                              std::int32_t* result) {
    FA_XR_ENTER("xrCreateVulkanDeviceKHR");
    typed(info->type, XR_TYPE_VULKAN_DEVICE_CREATE_INFO_KHR, "XrVulkanDeviceCreateInfoKHR");
    const auto create = vk_function<VkCreateDevice>(g_vulkanInstance, "vkCreateDevice");
    if (!create) return XR_ERROR_VALIDATION_FAILURE;
    *result = create(info->vulkanPhysicalDevice, info->vulkanCreateInfo, info->vulkanAllocator, out);
    return XR_SUCCESS;
}

// The session's API from its binding structure; None when it is not one of an enabled extension.
Api binding_api(const void* next) {
    const XrStructureType type = *static_cast<const XrStructureType*>(next);
    const auto enabled = [](const char* name) { return g.enabled.count(name) != 0; };
    if (type == XR_TYPE_GRAPHICS_BINDING_D3D11_KHR && enabled(XR_KHR_D3D11_ENABLE_EXTENSION_NAME))
        // "bareDevice": the test draws with OpenGL, which has no device object to put here.
        return static_cast<const XrGraphicsBindingD3D11KHR*>(next)->device || option("bareDevice", 0) != 0 ? Api::D3d11
                                                                                                           : Api::None;
    if (type == XR_TYPE_GRAPHICS_BINDING_D3D12_KHR && enabled(XR_KHR_D3D12_ENABLE_EXTENSION_NAME)) {
        const auto* binding = static_cast<const XrGraphicsBindingD3D12KHR*>(next);
        return binding->device && binding->queue ? Api::D3d12 : Api::None;
    }
    if (type == XR_TYPE_GRAPHICS_BINDING_VULKAN_KHR &&
        (enabled(XR_KHR_VULKAN_ENABLE_EXTENSION_NAME) || enabled(XR_KHR_VULKAN_ENABLE2_EXTENSION_NAME))) {
        const auto* binding = static_cast<const XrGraphicsBindingVulkanKHR*>(next);
        return binding->instance && binding->physicalDevice && binding->device ? Api::Vulkan : Api::None;
    }
    if ((type == XR_TYPE_GRAPHICS_BINDING_OPENGL_WIN32_KHR || type == XR_TYPE_GRAPHICS_BINDING_OPENGL_XLIB_KHR) &&
        enabled(XR_KHR_OPENGL_ENABLE_EXTENSION_NAME))
        return Api::OpenGL;
    return Api::None;
}

std::vector<std::int64_t> session_formats() {
    if (g.api == Api::None) return {};
    if (g.api == Api::Fake) return {fa_xr_fake::kSwapchainFormat};
    if (!g.formats.empty()) return g.formats;
    switch (g.api) {
        case Api::D3d11:
        case Api::D3d12: return {28, 29, 40};
        case Api::Vulkan: return {37, 43, 126};
        default: return {0x8058, 0x8C43, 0x8CAC};
    }
}

XrResult FA_XRAPI_CALL fakeCreateSession(XrInstance instance, const XrSessionCreateInfo* info, XrSession* out) {
    FA_XR_ENTER("xrCreateSession");
    if (!find(to_id(instance), Kind::Instance, "xrCreateSession")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_SESSION_CREATE_INFO, "XrSessionCreateInfo");
    if (info->systemId != 7) return XR_ERROR_SYSTEM_INVALID;
    if (g.session != 0) {
        violation("session_second");
        return XR_ERROR_LIMIT_REACHED;
    }
    bool headless = false;
    Api api = Api::Fake;
    if (info->next == nullptr) {
        if (g.enabled.count("XR_MND_headless") == 0) {
            violation("session_without_binding");
            return XR_ERROR_GRAPHICS_DEVICE_INVALID;
        }
        headless = true;
        api = Api::None;
    } else if (*static_cast<const XrStructureType*>(info->next) !=
               static_cast<XrStructureType>(fa_xr_fake::kGraphicsBindingType)) {
        api = binding_api(info->next);
        if (api == Api::None) {
            violation("session_binding_wrong");
            return XR_ERROR_GRAPHICS_DEVICE_INVALID;
        }
        if (!g.requirementsAsked) {
            violation("requirements_missing");
            return XR_ERROR_GRAPHICS_REQUIREMENTS_CALL_MISSING;
        }
    } else {
        const auto* binding = static_cast<const fa_xr_fake::GraphicsBindingFake*>(info->next);
        if (binding->type != fa_xr_fake::kGraphicsBindingType || g.enabled.count(fa_xr_fake::kGraphicsExtension) == 0) {
            violation("session_binding_wrong");
            return XR_ERROR_GRAPHICS_DEVICE_INVALID;
        }
        if (!g.requirementsAsked) {
            violation("requirements_missing");
            return XR_ERROR_GRAPHICS_REQUIREMENTS_CALL_MISSING;
        }
    }
    g.session = make_object(Kind::Session);
    g.headless = headless;
    g.api = api;
    *out = to_handle<XrSession>(g.session);
    if (option("auto", 1) != 0) {
        push_state(XR_SESSION_STATE_IDLE);
        push_state(XR_SESSION_STATE_READY);
    }
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeDestroySession(XrSession session) {
    FA_XR_ENTER("xrDestroySession");
    if (!find(to_id(session), Kind::Session, "xrDestroySession")) return XR_ERROR_HANDLE_INVALID;
    if (g.frameBegun && !g.lost) violation("session_destroyed_with_frame_open");
    // Spaces and swapchains go with it; the engine destroys them itself, first.
    for (auto it = g.objects.begin(); it != g.objects.end();) {
        if (it->second.kind == Kind::Space || it->second.kind == Kind::Swapchain ||
            it->second.kind == Kind::HandTracker) {
            violation("session_destroyed_with_children");
            it = g.objects.erase(it);
        } else {
            ++it;
        }
    }
    g.objects.erase(g.session);
    forget_session();
    return XR_SUCCESS;
}

bool session_ok(XrSession session, const char* function) {
    return find(to_id(session), Kind::Session, function) != nullptr;
}

XrResult FA_XRAPI_CALL fakeBeginSession(XrSession session, const XrSessionBeginInfo* info) {
    FA_XR_ENTER("xrBeginSession");
    if (!session_ok(session, "xrBeginSession")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_SESSION_BEGIN_INFO, "XrSessionBeginInfo");
    if (g.lost) return lost_result();
    if (g.running) {
        violation("begin_session_running");
        return XR_ERROR_SESSION_RUNNING;
    }
    if (g.sessionState != XR_SESSION_STATE_READY) {
        violation("begin_session_not_ready");
        return XR_ERROR_SESSION_NOT_READY;
    }
    if (!g.headless && info->primaryViewConfigurationType != XR_VIEW_CONFIGURATION_TYPE_PRIMARY_STEREO)
        violation("begin_session_view_type");
    g.running = true;
    if (option("auto", 1) != 0) {
        push_state(XR_SESSION_STATE_SYNCHRONIZED);
        push_state(XR_SESSION_STATE_VISIBLE);
        push_state(XR_SESSION_STATE_FOCUSED);
    }
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeEndSession(XrSession session) {
    FA_XR_ENTER("xrEndSession");
    if (!session_ok(session, "xrEndSession")) return XR_ERROR_HANDLE_INVALID;
    if (g.lost) return lost_result();
    if (!g.running) {
        violation("end_session_not_running");
        return XR_ERROR_SESSION_NOT_RUNNING;
    }
    if (g.sessionState != XR_SESSION_STATE_STOPPING) {
        violation("end_session_not_stopping");
        return XR_ERROR_SESSION_NOT_STOPPING;
    }
    if (g.frameBegun) violation("end_session_with_frame_open");
    g.running = g.frameWaited = g.frameBegun = false;
    if (option("auto", 1) != 0) {
        push_state(XR_SESSION_STATE_IDLE);
        if (g.exitRequested) push_state(XR_SESSION_STATE_EXITING);
    }
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeRequestExitSession(XrSession session) {
    FA_XR_ENTER("xrRequestExitSession");
    if (!session_ok(session, "xrRequestExitSession")) return XR_ERROR_HANDLE_INVALID;
    if (g.lost) return lost_result();
    if (!g.running) {
        violation("request_exit_not_running");
        return XR_ERROR_SESSION_NOT_RUNNING;
    }
    if (option("auto", 1) != 0) act("quit", 0);
    g.exitRequested = true;
    return XR_SUCCESS;
}

bool has_local_floor() { return version_minor(g.apiVersion) >= 1 || g.enabled.count("XR_EXT_local_floor") != 0; }

std::vector<XrReferenceSpaceType> spaces() {
    std::vector<XrReferenceSpaceType> types{XR_REFERENCE_SPACE_TYPE_VIEW, XR_REFERENCE_SPACE_TYPE_LOCAL};
    if (option("stage", 1) != 0) types.push_back(XR_REFERENCE_SPACE_TYPE_STAGE);
    if (has_local_floor()) types.push_back(XR_REFERENCE_SPACE_TYPE_LOCAL_FLOOR);
    return types;
}

XrResult FA_XRAPI_CALL fakeEnumerateReferenceSpaces(XrSession session, std::uint32_t capacity, std::uint32_t* count,
                                                    XrReferenceSpaceType* out) {
    FA_XR_ENTER("xrEnumerateReferenceSpaces");
    if (!session_ok(session, "xrEnumerateReferenceSpaces")) return XR_ERROR_HANDLE_INVALID;
    return enumerate(spaces(), capacity, count, out);
}

XrResult FA_XRAPI_CALL fakeCreateReferenceSpace(XrSession session, const XrReferenceSpaceCreateInfo* info,
                                                XrSpace* out) {
    FA_XR_ENTER("xrCreateReferenceSpace");
    if (!session_ok(session, "xrCreateReferenceSpace")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_REFERENCE_SPACE_CREATE_INFO, "XrReferenceSpaceCreateInfo");
    const std::vector<XrReferenceSpaceType> types = spaces();
    if (std::find(types.begin(), types.end(), info->referenceSpaceType) == types.end()) {
        violation("space_unsupported");
        return XR_ERROR_REFERENCE_SPACE_UNSUPPORTED;
    }
    const XrQuaternionf& q = info->poseInReferenceSpace.orientation;
    if (std::fabs(q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w - 1.0f) > 0.01f) {
        violation("space_pose_invalid");
        return XR_ERROR_POSE_INVALID;
    }
    const std::uint64_t id = make_object(Kind::Space);
    g.objects[id].space = info->referenceSpaceType;
    *out = to_handle<XrSpace>(id);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeGetReferenceSpaceBoundsRect(XrSession session, XrReferenceSpaceType, XrExtent2Df* out) {
    FA_XR_ENTER("xrGetReferenceSpaceBoundsRect");
    if (!session_ok(session, "xrGetReferenceSpaceBoundsRect")) return XR_ERROR_HANDLE_INVALID;
    if (g.boundsWidth <= 0 || g.boundsDepth <= 0) {
        *out = {0, 0};
        return XR_SPACE_BOUNDS_UNAVAILABLE;
    }
    *out = {g.boundsWidth, g.boundsDepth};
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeDestroySpace(XrSpace space) {
    FA_XR_ENTER("xrDestroySpace");
    if (!find(to_id(space), Kind::Space, "xrDestroySpace")) return XR_ERROR_HANDLE_INVALID;
    g.objects.erase(to_id(space));
    g.anchors.erase(to_id(space));
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeLocateSpace(XrSpace space, XrSpace base, XrTime time, XrSpaceLocation* out) {
    FA_XR_ENTER("xrLocateSpace");
    const Object* what = find(to_id(space), Kind::Space, "xrLocateSpace");
    const Object* origin = find(to_id(base), Kind::Space, "xrLocateSpace");
    if (!what || !origin) return XR_ERROR_HANDLE_INVALID;
    typed(out->type, XR_TYPE_SPACE_LOCATION, "XrSpaceLocation");
    if (time <= 0) {
        violation("locate_time");
        return XR_ERROR_TIME_INVALID;
    }
    if (g.lost) return lost_result();
    if (const auto anchor = g.anchors.find(to_id(space)); anchor != g.anchors.end()) {
        locate_anchor(anchor->second, *out);
        return XR_SUCCESS;
    }
    if (what->action != 0) {
        locate_action_space(*what, *out);
        return XR_SUCCESS;
    }
    if (what->space != XR_REFERENCE_SPACE_TYPE_VIEW) violation("test_only_locates_view");
    out->locationFlags = pose_flags();
    out->pose = head_in_space(origin->space);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeLocateViews(XrSession session, const XrViewLocateInfo* info, XrViewState* state,
                                       std::uint32_t capacity, std::uint32_t* count, XrView* out) {
    FA_XR_ENTER("xrLocateViews");
    if (!session_ok(session, "xrLocateViews")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_VIEW_LOCATE_INFO, "XrViewLocateInfo");
    typed(state->type, XR_TYPE_VIEW_STATE, "XrViewState");
    const Object* origin = find(to_id(info->space), Kind::Space, "xrLocateViews");
    if (!origin) return XR_ERROR_HANDLE_INVALID;
    if (info->displayTime <= 0) {
        violation("locate_time");
        return XR_ERROR_TIME_INVALID;
    }
    if (g.lost) return lost_result();
    *count = 2;
    if (capacity == 0) return XR_SUCCESS;
    if (capacity < 2) return XR_ERROR_SIZE_INSUFFICIENT;
    state->viewStateFlags = pose_flags();  // the view state's bits are the space location's
    const XrPosef head = head_in_space(origin->space);
    const float w = head.orientation.w, y = head.orientation.y;
    const float cosYaw = w * w - y * y, sinYaw = 2 * w * y;
    for (int i = 0; i < 2; ++i) {
        typed(out[i].type, XR_TYPE_VIEW, "XrView");
        const float side = i == 0 ? -0.032f : 0.032f;  // 64 mm between the eyes, along the head's x
        out[i].pose = head;
        out[i].pose.position.x += side * cosYaw;
        out[i].pose.position.z += -side * sinYaw;
        out[i].fov = i == 0 ? XrFovf{-0.9f, 0.8f, 0.85f, -0.85f} : XrFovf{-0.8f, 0.9f, 0.85f, -0.85f};
    }
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeWaitFrame(XrSession session, const XrFrameWaitInfo* info, XrFrameState* out) {
    FA_XR_ENTER("xrWaitFrame");
    if (!session_ok(session, "xrWaitFrame")) return XR_ERROR_HANDLE_INVALID;
    if (info) typed(info->type, XR_TYPE_FRAME_WAIT_INFO, "XrFrameWaitInfo");
    typed(out->type, XR_TYPE_FRAME_STATE, "XrFrameState");
    if (g.lost) return lost_result();
    if (!g.running) {
        violation("wait_frame_not_running");
        return XR_ERROR_SESSION_NOT_RUNNING;
    }
    if (g.frameWaited) violation("wait_without_begin");  // a real runtime would block here forever
    g.frameWaited = true;
    ++g.frames;
    g.predicted = kStartTime + g.frames * kPeriod;
    out->predictedDisplayTime = g.predicted;
    out->predictedDisplayPeriod = kPeriod;
    out->shouldRender =
        !g.headless && (g.sessionState == XR_SESSION_STATE_VISIBLE || g.sessionState == XR_SESSION_STATE_FOCUSED);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeBeginFrame(XrSession session, const XrFrameBeginInfo*) {
    FA_XR_ENTER("xrBeginFrame");
    if (!session_ok(session, "xrBeginFrame")) return XR_ERROR_HANDLE_INVALID;
    if (g.lost) return lost_result();
    if (!g.running) return XR_ERROR_SESSION_NOT_RUNNING;
    if (!g.frameWaited) {
        violation("begin_frame_without_wait");
        return XR_ERROR_CALL_ORDER_INVALID;
    }
    g.frameWaited = false;
    if (g.frameBegun) {
        violation("frame_not_ended");
        return XR_FRAME_DISCARDED;
    }
    g.frameBegun = true;
    return XR_SUCCESS;
}

// The depth chained to projection view `index`; false (with a violation) when it may not be submitted.
bool check_depth(const XrCompositionLayerDepthInfoKHR& info, std::uint32_t index) {
    if (g.enabled.count(XR_KHR_COMPOSITION_LAYER_DEPTH_EXTENSION_NAME) == 0) {
        violation("layer_extension_not_enabled");
        return false;
    }
    const Object* swapchain = find(to_id(info.subImage.swapchain), Kind::Swapchain, "xrEndFrame");
    if (!swapchain) return false;
    if (!swapchain->released || swapchain->acquired >= 0) {
        violation("layer_swapchain_not_released");
        return false;
    }
    const XrRect2Di& rect = info.subImage.imageRect;
    if (rect.offset.x < 0 || rect.offset.y < 0 || rect.extent.width <= 0 || rect.extent.height <= 0 ||
        static_cast<std::uint32_t>(rect.offset.x + rect.extent.width) > swapchain->width ||
        static_cast<std::uint32_t>(rect.offset.y + rect.extent.height) > swapchain->height ||
        info.subImage.imageArrayIndex >= swapchain->layers) {
        violation("layer_rect");
        return false;
    }
    if (!(info.minDepth >= 0 && info.minDepth <= info.maxDepth && info.maxDepth <= 1) || info.nearZ == info.farZ) {
        violation("layer_depth_range");
        return false;
    }
    fa_xr_fake::DepthInfo seen;
    seen.minDepth = info.minDepth;
    seen.maxDepth = info.maxDepth;
    seen.nearZ = info.nearZ;
    seen.farZ = info.farZ;
    seen.rectWidth = rect.extent.width;
    seen.rectHeight = rect.extent.height;
    seen.format = swapchain->format;
    if (swapchain->last >= 0 && static_cast<std::size_t>(swapchain->last) < swapchain->images.size())
        seen.image = swapchain->images[static_cast<std::size_t>(swapchain->last)];
    if (index < g.depths.size()) g.depths[index] = seen;
    return true;
}

XrResult check_projection(const XrCompositionLayerProjection& layer) {
    if (!find(to_id(layer.space), Kind::Space, "xrEndFrame") || layer.viewCount != 2 || !layer.views) {
        violation("layer_views");
        return XR_ERROR_LAYER_INVALID;
    }
    for (std::uint32_t i = 0; i < layer.viewCount; ++i) {
        const XrCompositionLayerProjectionView& view = layer.views[i];
        typed(view.type, XR_TYPE_COMPOSITION_LAYER_PROJECTION_VIEW, "XrCompositionLayerProjectionView");
        const Object* swapchain = find(to_id(view.subImage.swapchain), Kind::Swapchain, "xrEndFrame");
        if (!swapchain) return XR_ERROR_LAYER_INVALID;
        if (!swapchain->released || swapchain->acquired >= 0) {
            violation("layer_swapchain_not_released");
            return XR_ERROR_LAYER_INVALID;
        }
        const XrRect2Di& rect = view.subImage.imageRect;
        if (rect.offset.x < 0 || rect.offset.y < 0 || rect.extent.width <= 0 || rect.extent.height <= 0 ||
            static_cast<std::uint32_t>(rect.offset.x + rect.extent.width) > swapchain->width ||
            static_cast<std::uint32_t>(rect.offset.y + rect.extent.height) > swapchain->height ||
            view.subImage.imageArrayIndex >= swapchain->layers) {
            violation("layer_rect");
            return XR_ERROR_LAYER_INVALID;
        }
        for (const void* next = view.next; next != nullptr;) {
            const auto& chained = *static_cast<const XrCompositionLayerDepthInfoKHR*>(next);
            if (chained.type != XR_TYPE_COMPOSITION_LAYER_DEPTH_INFO_KHR) break;
            if (!check_depth(chained, i)) return XR_ERROR_LAYER_INVALID;
            next = chained.next;
        }
    }
    return XR_SUCCESS;
}

// A quad or cylinder layer's image and place; false (with a violation) when it may not be submitted.
bool check_flat(XrSpace space, const XrSwapchainSubImage& sub, const XrPosef& pose, fa_xr_fake::LayerInfo& out) {
    if (!find(to_id(space), Kind::Space, "xrEndFrame")) return false;
    const Object* swapchain = find(to_id(sub.swapchain), Kind::Swapchain, "xrEndFrame");
    if (!swapchain) return false;
    if (!swapchain->released || swapchain->acquired >= 0) {
        violation("layer_swapchain_not_released");
        return false;
    }
    const XrRect2Di& rect = sub.imageRect;
    if (rect.offset.x < 0 || rect.offset.y < 0 || rect.extent.width <= 0 || rect.extent.height <= 0 ||
        static_cast<std::uint32_t>(rect.offset.x + rect.extent.width) > swapchain->width ||
        static_cast<std::uint32_t>(rect.offset.y + rect.extent.height) > swapchain->height ||
        sub.imageArrayIndex >= swapchain->layers) {
        violation("layer_rect");
        return false;
    }
    const XrQuaternionf& q = pose.orientation;
    if (std::abs(q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w - 1.0f) > 0.01f) {
        violation("layer_orientation");
        return false;
    }
    out.position[0] = pose.position.x;
    out.position[1] = pose.position.y;
    out.position[2] = pose.position.z;
    out.orientation[0] = q.x;
    out.orientation[1] = q.y;
    out.orientation[2] = q.z;
    out.orientation[3] = q.w;
    out.rectWidth = rect.extent.width;
    out.rectHeight = rect.extent.height;
    if (swapchain->last >= 0 && static_cast<std::size_t>(swapchain->last) < swapchain->images.size())
        out.image = swapchain->images[static_cast<std::size_t>(swapchain->last)];
    return true;
}

XrResult FA_XRAPI_CALL fakeEndFrame(XrSession session, const XrFrameEndInfo* info) {
    FA_XR_ENTER("xrEndFrame");
    if (!session_ok(session, "xrEndFrame")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_FRAME_END_INFO, "XrFrameEndInfo");
    if (g.lost) return lost_result();
    if (!g.running) return XR_ERROR_SESSION_NOT_RUNNING;
    if (!g.frameBegun) {
        violation("end_frame_without_begin");
        return XR_ERROR_CALL_ORDER_INVALID;
    }
    g.frameBegun = false;
    if (info->displayTime != g.predicted) violation("end_frame_wrong_time");
    const int blend = static_cast<int>(info->environmentBlendMode);
    // What the engine asks for, or for a frame that shows the real world a mode of the headset that sees through.
    const bool sees = (blend == 2) || (blend == 3 && option("alpha", 0) != 0);
    if (blend != (option("additive", 0) != 0 ? 2 : 1) && !sees) violation("end_frame_blend_mode");
    if (sees) ++g.calls["seeThroughFrame" + std::to_string(blend)];
    if (info->layerCount > 0 && info->layers[0]->type == XR_TYPE_COMPOSITION_LAYER_PASSTHROUGH_FB)
        ++g.calls["passthroughUnder"];
    g.shown[0] = g.shown[1] = 0;
    g.layerPoses.reset();
    g.layers.clear();
    g.depths = {};
    if (info->layerCount > 16) {
        violation("layer_count");
        return XR_ERROR_LAYER_INVALID;
    }
    for (std::uint32_t i = 0; i < info->layerCount; ++i) {
        ++g.calls["layer"];
        fa_xr_fake::LayerInfo seen;
        seen.type = static_cast<int>(info->layers[i]->type);
        seen.flags = info->layers[i]->layerFlags;
        if (info->layers[i]->type == XR_TYPE_COMPOSITION_LAYER_QUAD) {
            const auto& quad = *reinterpret_cast<const XrCompositionLayerQuad*>(info->layers[i]);
            if (!check_flat(quad.space, quad.subImage, quad.pose, seen)) return XR_ERROR_LAYER_INVALID;
            seen.eyeVisibility = static_cast<int>(quad.eyeVisibility);
            seen.width = quad.size.width;
            seen.height = quad.size.height;
            ++g.calls["quadLayer"];
        }
        if (info->layers[i]->type == XR_TYPE_COMPOSITION_LAYER_CYLINDER_KHR) {
            if (g.enabled.count(XR_KHR_COMPOSITION_LAYER_CYLINDER_EXTENSION_NAME) == 0) {
                violation("layer_extension_not_enabled");
                return XR_ERROR_LAYER_INVALID;
            }
            const auto& bent = *reinterpret_cast<const XrCompositionLayerCylinderKHR*>(info->layers[i]);
            if (!check_flat(bent.space, bent.subImage, bent.pose, seen)) return XR_ERROR_LAYER_INVALID;
            seen.eyeVisibility = static_cast<int>(bent.eyeVisibility);
            seen.radius = bent.radius;
            seen.centralAngle = bent.centralAngle;
            seen.aspectRatio = bent.aspectRatio;
            ++g.calls["cylinderLayer"];
        }
        g.layers.push_back(seen);
        if (info->layers[i]->type != XR_TYPE_COMPOSITION_LAYER_PROJECTION) continue;
        ++g.calls["projectionLayer"];
        const auto& layer = *reinterpret_cast<const XrCompositionLayerProjection*>(info->layers[i]);
        const XrResult r = check_projection(layer);
        if (r != XR_SUCCESS) return r;
        if ((layer.layerFlags & XR_COMPOSITION_LAYER_BLEND_TEXTURE_SOURCE_ALPHA_BIT) != 0) ++g.calls["alphaLayer"];
        g.layerPoses = std::array<XrPosef, 2>{layer.views[0].pose, layer.views[1].pose};
        for (std::uint32_t v = 0; v < layer.viewCount && v < 2; ++v) {
            const auto it = g.objects.find(to_id(layer.views[v].subImage.swapchain));
            if (it == g.objects.end() || it->second.last < 0) continue;
            const Object& chain = it->second;
            if (static_cast<std::size_t>(chain.last) < chain.images.size())
                g.shown[v] = chain.images[static_cast<std::size_t>(chain.last)];
        }
    }
    for (auto it = g.scheduled.begin(); it != g.scheduled.end();) {
        if (--it->frames > 0) {
            ++it;
            continue;
        }
        act(it->what, it->value);
        it = g.scheduled.erase(it);
    }
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeEnumerateSwapchainFormats(XrSession session, std::uint32_t capacity, std::uint32_t* count,
                                                     std::int64_t* out) {
    FA_XR_ENTER("xrEnumerateSwapchainFormats");
    if (!session_ok(session, "xrEnumerateSwapchainFormats")) return XR_ERROR_HANDLE_INVALID;
    return enumerate(session_formats(), capacity, count, out);
}

XrResult FA_XRAPI_CALL fakeCreateSwapchain(XrSession session, const XrSwapchainCreateInfo* info, XrSwapchain* out) {
    FA_XR_ENTER("xrCreateSwapchain");
    if (!session_ok(session, "xrCreateSwapchain")) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_SWAPCHAIN_CREATE_INFO, "XrSwapchainCreateInfo");
    const std::vector<std::int64_t> formats = session_formats();
    if (std::find(formats.begin(), formats.end(), info->format) == formats.end())
        return XR_ERROR_SWAPCHAIN_FORMAT_UNSUPPORTED;
    if (info->width == 0 || info->width > 4096 || info->height == 0 || info->height > 4096 || info->faceCount != 1 ||
        info->arraySize == 0 || info->mipCount != 1 || info->sampleCount != 1) {
        violation("swapchain_size");
        return XR_ERROR_VALIDATION_FAILURE;
    }
    const bool depth = info->format == 40 || info->format == 126 || info->format == 0x8CAC;
    if (depth && g.api != Api::Fake && (info->usageFlags & XR_SWAPCHAIN_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT) == 0) {
        violation("swapchain_usage");
        return XR_ERROR_VALIDATION_FAILURE;
    }
    const std::uint64_t id = make_object(Kind::Swapchain);
    Object& made = g.objects[id];
    made.format = info->format;
    made.width = info->width;
    made.height = info->height;
    made.layers = info->arraySize;
    for (std::uint32_t i = 0; i < kImages; ++i)
        made.images.push_back(g.makeImage ? g.makeImage(g.makeContext, info->format, info->width, info->height)
                                          : 100 + i);
    *out = to_handle<XrSwapchain>(id);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeDestroySwapchain(XrSwapchain swapchain) {
    FA_XR_ENTER("xrDestroySwapchain");
    if (!find(to_id(swapchain), Kind::Swapchain, "xrDestroySwapchain")) return XR_ERROR_HANDLE_INVALID;
    g.objects.erase(to_id(swapchain));
    return XR_SUCCESS;
}

// Fills the images the caller typed, in the structure of the session's API.
template <class Structure, class Fill>
XrResult give_images(XrSwapchainImageBaseHeader* out, XrStructureType type, const Object& chain, Fill fill) {
    auto* images = reinterpret_cast<Structure*>(out);
    for (std::size_t i = 0; i < chain.images.size(); ++i) {
        if (static_cast<XrStructureType>(images[i].type) != type) {
            violation("type_wrong:SwapchainImage");
            return XR_ERROR_VALIDATION_FAILURE;
        }
        fill(images[i], chain.images[i]);
    }
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeEnumerateSwapchainImages(XrSwapchain swapchain, std::uint32_t capacity, std::uint32_t* count,
                                                    XrSwapchainImageBaseHeader* out) {
    FA_XR_ENTER("xrEnumerateSwapchainImages");
    const Object* object = find(to_id(swapchain), Kind::Swapchain, "xrEnumerateSwapchainImages");
    if (!object) return XR_ERROR_HANDLE_INVALID;
    *count = kImages;
    if (capacity == 0) return XR_SUCCESS;
    if (capacity < kImages) return XR_ERROR_SIZE_INSUFFICIENT;
    const auto pointer = [](auto& image, std::uint64_t handle) {
        image.texture = reinterpret_cast<void*>(static_cast<std::uintptr_t>(handle));
    };
    const auto number = [](auto& image, std::uint64_t handle) {
        image.image = static_cast<decltype(image.image)>(handle);
    };
    switch (g.api) {
        case Api::D3d11:
            return give_images<XrSwapchainImageD3D11KHR>(out, XR_TYPE_SWAPCHAIN_IMAGE_D3D11_KHR, *object, pointer);
        case Api::D3d12:
            return give_images<XrSwapchainImageD3D12KHR>(out, XR_TYPE_SWAPCHAIN_IMAGE_D3D12_KHR, *object, pointer);
        case Api::Vulkan:
            return give_images<XrSwapchainImageVulkanKHR>(out, XR_TYPE_SWAPCHAIN_IMAGE_VULKAN_KHR, *object, number);
        case Api::OpenGL:
            return give_images<XrSwapchainImageOpenGLKHR>(out, XR_TYPE_SWAPCHAIN_IMAGE_OPENGL_KHR, *object, number);
        case Api::None:
        case Api::Fake: break;
    }
    return give_images<fa_xr_fake::SwapchainImageFake>(
        out, static_cast<XrStructureType>(fa_xr_fake::kSwapchainImageType), *object, number);
}

XrResult FA_XRAPI_CALL fakeAcquireSwapchainImage(XrSwapchain swapchain, const XrSwapchainImageAcquireInfo*,
                                                 std::uint32_t* index) {
    FA_XR_ENTER("xrAcquireSwapchainImage");
    Object* object = find(to_id(swapchain), Kind::Swapchain, "xrAcquireSwapchainImage");
    if (!object) return XR_ERROR_HANDLE_INVALID;
    if (object->acquired >= 0) {
        violation("swapchain_acquired_twice");
        return XR_ERROR_CALL_ORDER_INVALID;
    }
    object->acquired = static_cast<int>(object->next);
    object->next = (object->next + 1) % kImages;
    object->waited = false;
    *index = static_cast<std::uint32_t>(object->acquired);
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeWaitSwapchainImage(XrSwapchain swapchain, const XrSwapchainImageWaitInfo* info) {
    FA_XR_ENTER("xrWaitSwapchainImage");
    Object* object = find(to_id(swapchain), Kind::Swapchain, "xrWaitSwapchainImage");
    if (!object) return XR_ERROR_HANDLE_INVALID;
    typed(info->type, XR_TYPE_SWAPCHAIN_IMAGE_WAIT_INFO, "XrSwapchainImageWaitInfo");
    if (object->acquired < 0 || object->waited) {
        violation("swapchain_wait_order");
        return XR_ERROR_CALL_ORDER_INVALID;
    }
    object->waited = true;
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeReleaseSwapchainImage(XrSwapchain swapchain, const XrSwapchainImageReleaseInfo*) {
    FA_XR_ENTER("xrReleaseSwapchainImage");
    Object* object = find(to_id(swapchain), Kind::Swapchain, "xrReleaseSwapchainImage");
    if (!object) return XR_ERROR_HANDLE_INVALID;
    if (object->acquired < 0 || !object->waited) {
        violation("swapchain_release_order");
        return XR_ERROR_CALL_ORDER_INVALID;
    }
    object->last = object->acquired;
    object->acquired = -1;
    object->released = true;
    return XR_SUCCESS;
}

// Whether `clock` was just read from the clock its extension names: CLOCK_MONOTONIC, or the performance counter (of
// which only that it runs is looked at).
bool clock_is_now(const ClockReading* clock) {
#if defined(_WIN32)
    std::int64_t count = 0;
    std::memcpy(&count, static_cast<const void*>(clock), sizeof count);
    return count > 0;
#else
    timespec now{};
    if (clock_gettime(CLOCK_MONOTONIC, &now) != 0) return false;
    const auto apart = static_cast<std::int64_t>(now.tv_sec) - static_cast<std::int64_t>(clock->tv_sec);
    return apart >= 0 && apart <= 10;
#endif
}

// xrConvertTimespecTimeToTimeKHR and xrConvertWin32PerformanceCounterToTimeKHR.
XrResult FA_XRAPI_CALL fakeConvertTime(XrInstance instance, const ClockReading* clock, XrTime* out) {
    FA_XR_ENTER("xrConvertTime");
    if (!find(to_id(instance), Kind::Instance, "xrConvertTime")) return XR_ERROR_HANDLE_INVALID;
    if (!clock || !out) return XR_ERROR_VALIDATION_FAILURE;
    if (!clock_is_now(clock)) {
        violation("convert_time_clock");
        return XR_ERROR_TIME_INVALID;
    }
    *out = g.predicted - static_cast<XrTime>(option("poseAgeUs", 25000)) * 1000;
    return XR_SUCCESS;
}

XrResult FA_XRAPI_CALL fakeGetInstanceProcAddr(XrInstance instance, const char* name, PFN_xrVoidFunction* out) {
    std::lock_guard lock(g_mutex);
    ++g.calls["xrGetInstanceProcAddr"];
    if (!name || !out) return XR_ERROR_VALIDATION_FAILURE;
    *out = nullptr;
    const std::string wanted = name;
    if (const auto it = g.failures.find("missing:" + wanted); it != g.failures.end() && it->second.count > 0)
        return XR_ERROR_FUNCTION_UNSUPPORTED;
    const bool global = wanted == "xrEnumerateInstanceExtensionProperties" || wanted == "xrCreateInstance";
    if (wanted == XR_INITIALIZE_LOADER_FUNCTION_NAME && option("loaderInit", 0) != 0) {
        *out = reinterpret_cast<PFN_xrVoidFunction>(&fakeInitializeLoader);
        return XR_SUCCESS;
    }
    if (instance == XrInstance{} && !global) {
        violation("proc_addr_without_instance:" + wanted);
        return XR_ERROR_HANDLE_INVALID;
    }
    if (instance != XrInstance{} && !find(to_id(instance), Kind::Instance, "xrGetInstanceProcAddr"))
        return XR_ERROR_HANDLE_INVALID;
#define FA_XR_GIVE(function)                                                                                           \
    if (wanted == "xr" #function) {                                                                                    \
        const PFN_xr##function typedFunction = &fake##function; /* checks the signature */                             \
        *out = reinterpret_cast<PFN_xrVoidFunction>(typedFunction);                                                    \
        return XR_SUCCESS;                                                                                             \
    }
    FA_XR_GIVE(EnumerateInstanceExtensionProperties)
    FA_XR_GIVE(CreateInstance)
    FA_XR_GIVE(DestroyInstance)
    FA_XR_GIVE(GetInstanceProperties)
    FA_XR_GIVE(PollEvent)
    FA_XR_GIVE(ResultToString)
    FA_XR_GIVE(GetSystem)
    FA_XR_GIVE(GetSystemProperties)
    FA_XR_GIVE(EnumerateViewConfigurations)
    FA_XR_GIVE(EnumerateViewConfigurationViews)
    FA_XR_GIVE(EnumerateEnvironmentBlendModes)
    FA_XR_GIVE(CreateSession)
    FA_XR_GIVE(DestroySession)
    FA_XR_GIVE(BeginSession)
    FA_XR_GIVE(EndSession)
    FA_XR_GIVE(RequestExitSession)
    FA_XR_GIVE(EnumerateReferenceSpaces)
    FA_XR_GIVE(CreateReferenceSpace)
    FA_XR_GIVE(GetReferenceSpaceBoundsRect)
    FA_XR_GIVE(DestroySpace)
    FA_XR_GIVE(LocateSpace)
    FA_XR_GIVE(LocateViews)
    FA_XR_GIVE(WaitFrame)
    FA_XR_GIVE(BeginFrame)
    FA_XR_GIVE(EndFrame)
    FA_XR_GIVE(EnumerateSwapchainFormats)
    FA_XR_GIVE(CreateSwapchain)
    FA_XR_GIVE(DestroySwapchain)
    FA_XR_GIVE(EnumerateSwapchainImages)
    FA_XR_GIVE(AcquireSwapchainImage)
    FA_XR_GIVE(WaitSwapchainImage)
    FA_XR_GIVE(ReleaseSwapchainImage)
    FA_XR_GIVE(StringToPath)
    FA_XR_GIVE(PathToString)
    FA_XR_GIVE(CreateActionSet)
    FA_XR_GIVE(DestroyActionSet)
    FA_XR_GIVE(CreateAction)
    FA_XR_GIVE(SuggestInteractionProfileBindings)
    FA_XR_GIVE(AttachSessionActionSets)
    FA_XR_GIVE(GetCurrentInteractionProfile)
    FA_XR_GIVE(SyncActions)
    FA_XR_GIVE(GetActionStateBoolean)
    FA_XR_GIVE(GetActionStateFloat)
    FA_XR_GIVE(GetActionStateVector2f)
    FA_XR_GIVE(GetActionStatePose)
    FA_XR_GIVE(CreateActionSpace)
    FA_XR_GIVE(ApplyHapticFeedback)
    FA_XR_GIVE(StopHapticFeedback)
    if (g.enabled.count("XR_EXT_hand_tracking") != 0) {
        FA_XR_GIVE(CreateHandTrackerEXT)
        FA_XR_GIVE(DestroyHandTrackerEXT)
        FA_XR_GIVE(LocateHandJointsEXT)
    }
#undef FA_XR_GIVE
    // The time conversions: "now" is poseAgeUs before the frame's predicted display time, whatever the system's clock.
    if ((wanted == "xrConvertTimespecTimeToTimeKHR" &&
         g.enabled.count(XR_KHR_CONVERT_TIMESPEC_TIME_EXTENSION_NAME) != 0) ||
        (wanted == "xrConvertWin32PerformanceCounterToTimeKHR" &&
         g.enabled.count(XR_KHR_WIN32_CONVERT_PERFORMANCE_COUNTER_TIME_EXTENSION_NAME) != 0)) {
        *out = reinterpret_cast<PFN_xrVoidFunction>(&fakeConvertTime);
        return XR_SUCCESS;
    }
    // The extension functions of the real graphics APIs, given when their extension is enabled.
    const auto give = [&](const char* extension, const char* function, auto* made) {
        if (wanted != function || g.enabled.count(extension) == 0) return false;
        *out = reinterpret_cast<PFN_xrVoidFunction>(made);
        return true;
    };
    const char* d3d11 = XR_KHR_D3D11_ENABLE_EXTENSION_NAME;
    const char* d3d12 = XR_KHR_D3D12_ENABLE_EXTENSION_NAME;
    const char* vulkan1 = XR_KHR_VULKAN_ENABLE_EXTENSION_NAME;
    const char* vulkan2 = XR_KHR_VULKAN_ENABLE2_EXTENSION_NAME;
    const char* gl = XR_KHR_OPENGL_ENABLE_EXTENSION_NAME;
    const char* gles = XR_KHR_OPENGL_ES_ENABLE_EXTENSION_NAME;
    const char* planes = XR_EXT_PLANE_DETECTION_EXTENSION_NAME;
    if (give(planes, "xrCreatePlaneDetectorEXT", &fakeCreatePlaneDetector) ||
        give(planes, "xrDestroyPlaneDetectorEXT", &fakeDestroyPlaneDetector) ||
        give(planes, "xrBeginPlaneDetectionEXT", &fakeBeginPlaneDetection) ||
        give(planes, "xrGetPlaneDetectionStateEXT", &fakeGetPlaneDetectionState) ||
        give(planes, "xrGetPlaneDetectionsEXT", &fakeGetPlaneDetections) ||
        give(planes, "xrGetPlanePolygonBufferEXT", &fakeGetPlanePolygonBuffer))
        return XR_SUCCESS;
    const char* depth = XR_META_ENVIRONMENT_DEPTH_EXTENSION_NAME;
    if (give(depth, "xrCreateEnvironmentDepthProviderMETA", &fakeCreateDepthProvider) ||
        give(depth, "xrDestroyEnvironmentDepthProviderMETA", &fakeDestroyDepthProvider) ||
        give(depth, "xrStartEnvironmentDepthProviderMETA", &fakeStartDepth) ||
        give(depth, "xrStopEnvironmentDepthProviderMETA", &fakeStopDepth) ||
        give(depth, "xrCreateEnvironmentDepthSwapchainMETA", &fakeCreateDepthSwapchain) ||
        give(depth, "xrDestroyEnvironmentDepthSwapchainMETA", &fakeDestroyDepthSwapchain) ||
        give(depth, "xrGetEnvironmentDepthSwapchainStateMETA", &fakeGetDepthSwapchainState) ||
        give(depth, "xrEnumerateEnvironmentDepthSwapchainImagesMETA", &fakeEnumerateDepthImages) ||
        give(depth, "xrAcquireEnvironmentDepthImageMETA", &fakeAcquireDepthImage) ||
        give(depth, "xrSetEnvironmentDepthHandRemovalMETA", &fakeSetDepthHandRemoval))
        return XR_SUCCESS;
    const char* entity = XR_FB_SPATIAL_ENTITY_EXTENSION_NAME;
    const char* storage = XR_FB_SPATIAL_ENTITY_STORAGE_EXTENSION_NAME;
    const char* query = XR_FB_SPATIAL_ENTITY_QUERY_EXTENSION_NAME;
    if (give(entity, "xrCreateSpatialAnchorFB", &fakeCreateSpatialAnchor) ||
        give(entity, "xrGetSpaceComponentStatusFB", &fakeGetSpaceComponentStatus) ||
        give(entity, "xrSetSpaceComponentStatusFB", &fakeSetSpaceComponentStatus) ||
        give(storage, "xrSaveSpaceFB", &fakeSaveSpace) || give(storage, "xrEraseSpaceFB", &fakeEraseSpace) ||
        give(query, "xrQuerySpacesFB", &fakeQuerySpaces) ||
        give(query, "xrRetrieveSpaceQueryResultsFB", &fakeRetrieveSpaceQueryResults))
        return XR_SUCCESS;
    const char* real = XR_FB_PASSTHROUGH_EXTENSION_NAME;
    if (give(real, "xrCreatePassthroughFB", &fakeCreatePassthrough) ||
        give(real, "xrDestroyPassthroughFB", &fakeDestroyPassthrough) ||
        give(real, "xrPassthroughStartFB", &fakeStartPassthrough) ||
        give(real, "xrPassthroughPauseFB", &fakePausePassthrough) ||
        give(real, "xrCreatePassthroughLayerFB", &fakeCreatePassthroughLayer) ||
        give(real, "xrDestroyPassthroughLayerFB", &fakeDestroyPassthroughLayer) ||
        give(real, "xrPassthroughLayerPauseFB", &fakePausePassthroughLayer) ||
        give(real, "xrPassthroughLayerResumeFB", &fakeResumePassthroughLayer))
        return XR_SUCCESS;
    if (give(d3d11, kD3d11Requirements, &fakeGetD3DRequirements<kD3d11Requirements>) ||
        give(d3d12, kD3d12Requirements, &fakeGetD3DRequirements<kD3d12Requirements>) ||
        give(gl, kGlRequirements, &fakeGetVersionRequirements<kGlRequirements>) ||
        give(gles, kGlesRequirements, &fakeGetVersionRequirements<kGlesRequirements>) ||
        give(vulkan1, kVulkanRequirements, &fakeGetVersionRequirements<kVulkanRequirements>) ||
        give(vulkan1, "xrGetVulkanInstanceExtensionsKHR", &fakeGetVulkanInstanceExtensions) ||
        give(vulkan1, "xrGetVulkanDeviceExtensionsKHR", &fakeGetVulkanDeviceExtensions) ||
        give(vulkan1, "xrGetVulkanGraphicsDeviceKHR", &fakeGetVulkanGraphicsDevice) ||
        give(vulkan2, kVulkan2Requirements, &fakeGetVersionRequirements<kVulkan2Requirements>) ||
        give(vulkan2, "xrCreateVulkanInstanceKHR", &fakeCreateVulkanInstance) ||
        give(vulkan2, "xrCreateVulkanDeviceKHR", &fakeCreateVulkanDevice) ||
        give(vulkan2, "xrGetVulkanGraphicsDevice2KHR", &fakeGetVulkanGraphicsDevice2))
        return XR_SUCCESS;
    if (give(XR_KHR_ANDROID_THREAD_SETTINGS_EXTENSION_NAME, "xrSetAndroidApplicationThreadKHR",
             &fakeSetAndroidApplicationThread))
        return XR_SUCCESS;
    const char* rates = XR_FB_DISPLAY_REFRESH_RATE_EXTENSION_NAME;
    if (give(rates, "xrEnumerateDisplayRefreshRatesFB", &fakeEnumerateDisplayRefreshRates) ||
        give(rates, "xrGetDisplayRefreshRateFB", &fakeGetDisplayRefreshRate) ||
        give(rates, "xrRequestDisplayRefreshRateFB", &fakeRequestDisplayRefreshRate) ||
        give(XR_EXT_PERFORMANCE_SETTINGS_EXTENSION_NAME, "xrPerfSettingsSetPerformanceLevelEXT",
             &fakeSetPerformanceLevel))
        return XR_SUCCESS;
    if (wanted == fa_xr_fake::kRequirementsFunction && g.enabled.count(fa_xr_fake::kGraphicsExtension) != 0) {
        *out = reinterpret_cast<PFN_xrVoidFunction>(&fakeGetFakeGraphicsRequirements);
        return XR_SUCCESS;
    }
    return XR_ERROR_FUNCTION_UNSUPPORTED;
}

// ---------------------------------------------------------------------------
// The test's side
// ---------------------------------------------------------------------------
void control_reset() {
    std::lock_guard lock(g_mutex);
    g = State{};
}
void control_set(const char* key, int value) {
    std::lock_guard lock(g_mutex);
    g.options[key] = value;
}
void control_extension(const char* name, int offered) {
    std::lock_guard lock(g_mutex);
    if (offered)
        g.extensions.insert(name);
    else
        g.extensions.erase(name);
}
void control_act(const char* what, int value) {
    std::lock_guard lock(g_mutex);
    act(what, value);
}
void control_act_after_frames(int frames, const char* what, int value) {
    std::lock_guard lock(g_mutex);
    g.scheduled.push_back({frames, what, value});
}
void control_fail(const char* function, int result, int skip, int count) {
    std::lock_guard lock(g_mutex);
    g.failures[function] = {result, skip, count};
}
void control_head(const float position[3], float yaw, const float perFrame[3], float yawPerFrame) {
    std::lock_guard lock(g_mutex);
    std::copy(position, position + 3, g.position);
    std::copy(perFrame, perFrame + 3, g.perFrame);
    g.yaw = yaw;
    g.yawPerFrame = yawPerFrame;
}
void control_bounds(float width, float depth) {
    std::lock_guard lock(g_mutex);
    g.boundsWidth = width;
    g.boundsDepth = depth;
}
void control_adapter(std::uint32_t low, std::int32_t high) {
    std::lock_guard lock(g_mutex);
    g.adapter = {low, high};
}
void control_formats(const std::int64_t* list, int count) {
    std::lock_guard lock(g_mutex);
    g.formats.assign(list, list + count);
}
void control_images(fa_xr_fake::SwapchainImageMaker make, void* context) {
    std::lock_guard lock(g_mutex);
    g.makeImage = make;
    g.makeContext = context;
}
std::uint64_t control_shown(int view) {
    std::lock_guard lock(g_mutex);
    return view == 0 || view == 1 ? g.shown[view] : 0;
}
bool control_layer_pose(int view, float position[3], float orientation[4]) {
    std::lock_guard lock(g_mutex);
    if (!g.layerPoses || view < 0 || view > 1) return false;
    const XrPosef& pose = (*g.layerPoses)[static_cast<std::size_t>(view)];
    const float p[3] = {pose.position.x, pose.position.y, pose.position.z};
    const float q[4] = {pose.orientation.x, pose.orientation.y, pose.orientation.z, pose.orientation.w};
    std::copy(p, p + 3, position);
    std::copy(q, q + 4, orientation);
    return true;
}
int control_layer_count() {
    std::lock_guard lock(g_mutex);
    return static_cast<int>(g.layers.size());
}
bool control_depth(int view, fa_xr_fake::DepthInfo* out) {
    std::lock_guard lock(g_mutex);
    if (view < 0 || view > 1 || !g.depths[static_cast<std::size_t>(view)]) return false;
    *out = *g.depths[static_cast<std::size_t>(view)];
    return true;
}
bool control_layer(int index, fa_xr_fake::LayerInfo* out) {
    std::lock_guard lock(g_mutex);
    if (index < 0 || static_cast<std::size_t>(index) >= g.layers.size()) return false;
    *out = g.layers[static_cast<std::size_t>(index)];
    return true;
}
void control_vulkan_extensions(const char* instance, const char* device) {
    std::lock_guard lock(g_mutex);
    g.vulkanInstanceExtensions = instance;
    g.vulkanDeviceExtensions = device;
}
void control_vulkan_physical_device(void* device) {
    std::lock_guard lock(g_mutex);
    g.vulkanPhysicalDevice = device;
}
const char* control_violations() {
    static std::string out;
    std::lock_guard lock(g_mutex);
    out = g.violations;
    return out.c_str();
}
int control_calls(const char* function) {
    std::lock_guard lock(g_mutex);
    const auto it = g.calls.find(function);
    return it == g.calls.end() ? 0 : it->second;
}
const char* control_history() {
    static std::string out;
    std::lock_guard lock(g_mutex);
    out = g.history;
    return out.c_str();
}
int control_live_handles() {
    std::lock_guard lock(g_mutex);
    return static_cast<int>(g.objects.size());
}
const char* control_application_name() {
    static std::string out;
    std::lock_guard lock(g_mutex);
    out = g.applicationName;
    return out.c_str();
}
std::int64_t control_requested_api_version() {
    std::lock_guard lock(g_mutex);
    return g.requestedApiVersion;
}

}  // namespace

FA_XR_FAKE_EXPORT XrResult FA_XRAPI_CALL xrNegotiateLoaderRuntimeInterface(const XrNegotiateLoaderInfo* loader,
                                                                           XrNegotiateRuntimeRequest* request) {
    std::lock_guard lock(g_mutex);
    ++g.calls["xrNegotiateLoaderRuntimeInterface"];
    if (!loader || !request || loader->structType != XR_LOADER_INTERFACE_STRUCT_LOADER_INFO ||
        loader->structVersion != XR_LOADER_INFO_STRUCT_VERSION || loader->structSize != sizeof(XrNegotiateLoaderInfo) ||
        request->structType != XR_LOADER_INTERFACE_STRUCT_RUNTIME_REQUEST ||
        request->structVersion != XR_RUNTIME_INFO_STRUCT_VERSION ||
        request->structSize != sizeof(XrNegotiateRuntimeRequest) || loader->minInterfaceVersion > 1 ||
        loader->maxInterfaceVersion < 1 || loader->minApiVersion > make_version(1, 0, 0) ||
        loader->maxApiVersion < make_version(1, 1, 0)) {
        violation("negotiate_bad_info");
        return XR_ERROR_INITIALIZATION_FAILED;
    }
    if (const int refused = option("negotiate", 0); refused != 0) return static_cast<XrResult>(refused);
    request->runtimeInterfaceVersion = static_cast<std::uint32_t>(option("interfaceVersion", 1));
    request->runtimeApiVersion = make_version(static_cast<std::uint32_t>(option("runtimeApiMajor", 1)),
                                              static_cast<std::uint32_t>(option("apiMinor", 1)), 0);
    request->getInstanceProcAddr = &fakeGetInstanceProcAddr;
    return XR_SUCCESS;
}

// The function under another name, as a manifest or a broker renames it.
FA_XR_FAKE_EXPORT XrResult FA_XRAPI_CALL fa_fake_initialize_loader(const XrLoaderInitInfoAndroidKHR* info) {
    return fakeInitializeLoader(info);
}

FA_XR_FAKE_EXPORT const fa_xr_fake::Control* fa_xr_fake_control() {
    static const fa_xr_fake::Control control{control_reset,
                                             control_set,
                                             control_extension,
                                             control_act,
                                             control_act_after_frames,
                                             control_fail,
                                             control_head,
                                             control_bounds,
                                             control_violations,
                                             control_calls,
                                             control_history,
                                             control_live_handles,
                                             control_application_name,
                                             control_requested_api_version,
                                             control_adapter,
                                             control_formats,
                                             control_images,
                                             control_shown,
                                             control_vulkan_extensions,
                                             control_vulkan_physical_device,
                                             control_layer_pose,
                                             control_layer_count,
                                             control_layer,
                                             control_depth,
                                             control_profile,
                                             control_input,
                                             control_pose,
                                             control_joints,
                                             control_haptics,
                                             control_suggested};
    return &control;
}
