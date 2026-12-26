#include "fa/platform/xr_runtime.h"

#include <algorithm>
#include <cstring>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "xr/xr_discovery.h"
#include "xr/xr_system.h"

namespace fa::xr {

using namespace openxr;

namespace {

constexpr std::uint32_t kMaxExtensions = 1024;

bool contains(const std::vector<std::string>& list, std::string_view value) {
    return std::find(list.begin(), list.end(), value) != list.end();
}

// Copies into a fixed array, never splitting a UTF-8 character.
template <std::size_t N>
void copy_name(char (&out)[N], std::string_view text) {
    std::size_t n = std::min(text.size(), N - 1);
    while (n > 0 && n < text.size() && (static_cast<unsigned char>(text[n]) & 0xC0) == 0x80) --n;
    std::memcpy(out, text.data(), n);
    out[n] = '\0';
}

std::string version_text(XrVersion v) {
    return std::to_string(version_major(v)) + "." + std::to_string(version_minor(v)) + "." +
           std::to_string(version_patch(v));
}

}  // namespace

std::string runtime_text(const char* data, std::size_t capacity) {
    const void* end = std::memchr(data, '\0', capacity);
    std::string text(data, end ? static_cast<const char*>(end) : data + capacity);
    if (!is_valid_utf8(text))
        for (char& c : text)
            if (static_cast<unsigned char>(c) >= 0x80) c = '?';
    return text;
}

const char* result_code_name(XrResult result) {
    switch (result) {
#define FA_XR_NAME(value)                                                                                              \
    case value: return #value;
        FA_XR_NAME(XR_SUCCESS)
        FA_XR_NAME(XR_TIMEOUT_EXPIRED)
        FA_XR_NAME(XR_SESSION_LOSS_PENDING)
        FA_XR_NAME(XR_ERROR_VALIDATION_FAILURE)
        FA_XR_NAME(XR_ERROR_RUNTIME_FAILURE)
        FA_XR_NAME(XR_ERROR_OUT_OF_MEMORY)
        FA_XR_NAME(XR_ERROR_API_VERSION_UNSUPPORTED)
        FA_XR_NAME(XR_ERROR_INITIALIZATION_FAILED)
        FA_XR_NAME(XR_ERROR_FUNCTION_UNSUPPORTED)
        FA_XR_NAME(XR_ERROR_FEATURE_UNSUPPORTED)
        FA_XR_NAME(XR_ERROR_EXTENSION_NOT_PRESENT)
        FA_XR_NAME(XR_ERROR_LIMIT_REACHED)
        FA_XR_NAME(XR_ERROR_SIZE_INSUFFICIENT)
        FA_XR_NAME(XR_ERROR_HANDLE_INVALID)
        FA_XR_NAME(XR_ERROR_INSTANCE_LOST)
        FA_XR_NAME(XR_ERROR_SESSION_RUNNING)
        FA_XR_NAME(XR_ERROR_SESSION_NOT_RUNNING)
        FA_XR_NAME(XR_ERROR_SESSION_LOST)
        FA_XR_NAME(XR_ERROR_SYSTEM_INVALID)
        FA_XR_NAME(XR_ERROR_LAYER_INVALID)
        FA_XR_NAME(XR_ERROR_SWAPCHAIN_FORMAT_UNSUPPORTED)
        FA_XR_NAME(XR_ERROR_SESSION_NOT_READY)
        FA_XR_NAME(XR_ERROR_SESSION_NOT_STOPPING)
        FA_XR_NAME(XR_ERROR_TIME_INVALID)
        FA_XR_NAME(XR_ERROR_REFERENCE_SPACE_UNSUPPORTED)
        FA_XR_NAME(XR_ERROR_FORM_FACTOR_UNSUPPORTED)
        FA_XR_NAME(XR_ERROR_FORM_FACTOR_UNAVAILABLE)
        FA_XR_NAME(XR_ERROR_CALL_ORDER_INVALID)
        FA_XR_NAME(XR_ERROR_GRAPHICS_DEVICE_INVALID)
        FA_XR_NAME(XR_ERROR_POSE_INVALID)
        FA_XR_NAME(XR_ERROR_VIEW_CONFIGURATION_TYPE_UNSUPPORTED)
        FA_XR_NAME(XR_ERROR_ENVIRONMENT_BLEND_MODE_UNSUPPORTED)
        FA_XR_NAME(XR_ERROR_GRAPHICS_REQUIREMENTS_CALL_MISSING)
        FA_XR_NAME(XR_ERROR_RUNTIME_UNAVAILABLE)
#undef FA_XR_NAME
        default: return "";
    }
}

bool is_loss(XrResult result) {
    return result == XR_ERROR_SESSION_LOST || result == XR_ERROR_INSTANCE_LOST ||
           result == XR_ERROR_RUNTIME_UNAVAILABLE;
}

Error Runtime::failure(std::string_view call, XrResult result) const {
    std::string what = result_code_name(result);
    if (what.empty() && instance != XrInstance{} && api.xrResultToString) {
        char buffer[XR_MAX_RESULT_STRING_SIZE] = {};
        if (succeeded(api.xrResultToString(instance, result, buffer)))
            what = runtime_text(buffer, XR_MAX_RESULT_STRING_SIZE);
    }
    if (what.empty()) what = "result " + std::to_string(static_cast<std::int32_t>(result));
    std::string hint = "restart the headset's software and try again";
    if (result == XR_ERROR_RUNTIME_UNAVAILABLE) hint = "start the headset's software and try again";
    if (result == XR_ERROR_LIMIT_REACHED)
        hint = "the runtime takes one instance per program: close the other one first";
    if (result == XR_ERROR_GRAPHICS_DEVICE_INVALID)
        hint = "the game has to draw with the graphics device the headset is connected to";
    return Error{std::string(call) + " failed in the OpenXR runtime " + (name.empty() ? "of this machine" : name) +
                     ": " + what,
                 hint};
}

bool Runtime::has(std::string_view extension) const { return contains(enabled, extension); }

PFN_xrVoidFunction Runtime::lookup(const char* function) const {
    PFN_xrVoidFunction found = nullptr;
    if (!getInstanceProcAddr_ || !succeeded(getInstanceProcAddr_(instance, function, &found))) return nullptr;
    return found;
}

void Runtime::name_render_thread(XrSession session) const {
    if (!has(XR_KHR_ANDROID_THREAD_SETTINGS_EXTENSION_NAME)) return;
    const auto set = reinterpret_cast<PFN_xrSetAndroidApplicationThreadKHR>(lookup("xrSetAndroidApplicationThreadKHR"));
    if (!set) return;
    // The engine's thread runs the game and draws it: the renderer's main thread is the class that must not be late.
    const XrResult r = set(session, XR_ANDROID_THREAD_TYPE_RENDERER_MAIN_KHR, sys::thread_id());
    if (!succeeded(r)) FA_WARN("xr", "{}", failure("xrSetAndroidApplicationThreadKHR", r).message);
}

Runtime::~Runtime() {
    if (instance != XrInstance{} && api.xrDestroyInstance) api.xrDestroyInstance(instance);
}

namespace {

// XR_KHR_loader_init: what the runtime needs of an Android program before it is asked anything else.
Result<void> initialize_loader(PFN_xrInitializeLoaderKHR initialize, const AndroidHost& host,
                               const std::string& runtime) {
    XrLoaderInitInfoAndroidKHR info{};
    info.type = XR_TYPE_LOADER_INIT_INFO_ANDROID_KHR;
    info.applicationVM = host.vm;
    info.applicationContext = host.activity;
    const XrResult r = initialize(&info);
    if (succeeded(r)) return {};
    return Error{"xrInitializeLoaderKHR failed in the OpenXR runtime " + runtime + ": " +
                     (result_code_name(r)[0] ? std::string(result_code_name(r))
                                             : "result " + std::to_string(static_cast<std::int32_t>(r))),
                 "restart the headset; if it goes on, send this message with `factoria feedback`"};
}

}  // namespace

Result<std::unique_ptr<Runtime>> Runtime::open(const Manifest& chosen, const RuntimeRequest& request) {
    // The library the runtime's manifest (or broker) names first; on Android a broker may name further ones.
    Result<sys::Library> library = sys::Library::open(chosen.library, chosen.bareName);
    const Manifest* loaded = &chosen;
    for (std::size_t i = 0; !library && i < chosen.others.size(); ++i) {
        Result<sys::Library> next = sys::Library::open(chosen.others[i].library, chosen.others[i].bareName);
        if (!next) continue;
        library = std::move(next);
        loaded = &chosen.others[i];
    }
    if (!library) return library.error();
    const Manifest& manifest = *loaded;
    std::unique_ptr<Runtime> rt(new Runtime());
    rt->library_ = std::make_unique<sys::Library>(std::move(library).value());
    rt->name = manifest.name;

    const std::string shown = fs::path_to_utf8(manifest.library);
    const char* reinstall = "reinstall the headset's software, or choose another active OpenXR runtime";
    const auto negotiate = reinterpret_cast<PFN_xrNegotiateLoaderRuntimeInterface>(
        rt->library_->symbol(manifest.negotiateFunction.c_str()));
    if (!negotiate)
        return Error{shown + " is not an OpenXR runtime: it exports no " + manifest.negotiateFunction, reinstall};

    // Before the negotiation when the runtime names the function in its manifest, else after it.
    if (request.android && !manifest.initFunction.empty()) {
        const auto initialize =
            reinterpret_cast<PFN_xrInitializeLoaderKHR>(rt->library_->symbol(manifest.initFunction.c_str()));
        if (!initialize)
            return Error{shown + " is not the OpenXR runtime its manifest describes: it exports no " +
                             manifest.initFunction,
                         reinstall};
        if (Result<void> r = initialize_loader(initialize, *request.android, shown); !r) return r.error();
    }

    XrNegotiateLoaderInfo loader{};
    loader.structType = XR_LOADER_INTERFACE_STRUCT_LOADER_INFO;
    loader.structVersion = XR_LOADER_INFO_STRUCT_VERSION;
    loader.structSize = sizeof(loader);
    loader.minInterfaceVersion = 1;
    loader.maxInterfaceVersion = XR_CURRENT_LOADER_RUNTIME_VERSION;
    loader.minApiVersion = make_version(1, 0, 0);
    loader.maxApiVersion = make_version(1, 0x3ff, 0xfff);
    XrNegotiateRuntimeRequest answer{};
    answer.structType = XR_LOADER_INTERFACE_STRUCT_RUNTIME_REQUEST;
    answer.structVersion = XR_RUNTIME_INFO_STRUCT_VERSION;
    answer.structSize = sizeof(answer);
    const XrResult negotiated = negotiate(&loader, &answer);
    if (!succeeded(negotiated) && request.android)
        return Error{"the OpenXR runtime " + shown + " refused to talk to the engine (" +
                         std::string(result_code_name(negotiated)) +
                         "). The engine opens a headset's runtime itself, without the OpenXR loader library, and this "
                         "headset may only answer that library",
                     "send this message and the headset's model and system version with `factoria feedback`"};
    if (!succeeded(negotiated))
        return Error{"the OpenXR runtime " + shown + " refused to talk to the engine (" +
                         std::string(result_code_name(negotiated)) + ")",
                     "update the headset's software: the engine needs a runtime of OpenXR 1.x"};
    if (!answer.getInstanceProcAddr || answer.runtimeInterfaceVersion != XR_CURRENT_LOADER_RUNTIME_VERSION ||
        version_major(answer.runtimeApiVersion) != 1)
        return Error{"the OpenXR runtime " + shown + " answered with interface version " +
                         std::to_string(answer.runtimeInterfaceVersion) + " and OpenXR " +
                         version_text(answer.runtimeApiVersion) + "; the engine speaks interface 1 and OpenXR 1.x",
                     "update the engine or the headset's software"};

    rt->getInstanceProcAddr_ = answer.getInstanceProcAddr;
    const auto missing = [&](const char* function) {
        return Error{"the OpenXR runtime " + (rt->name.empty() ? shown : rt->name) + " has no " + function, reinstall};
    };
#define FA_XR_LOOK_UP(fn, params)                                                                                      \
    rt->api.fn = reinterpret_cast<PFN_##fn>(rt->lookup(#fn));                                                          \
    if (!rt->api.fn) return missing(#fn);
    if (request.android && manifest.initFunction.empty()) {
        // A runtime without the function needs no initialization.
        if (const auto initialize =
                reinterpret_cast<PFN_xrInitializeLoaderKHR>(rt->lookup(XR_INITIALIZE_LOADER_FUNCTION_NAME)))
            if (Result<void> r = initialize_loader(initialize, *request.android, shown); !r) return r.error();
    }
    FA_XR_GLOBAL_FUNCTIONS(FA_XR_LOOK_UP)

    std::uint32_t count = 0;
    XrResult r = rt->api.xrEnumerateInstanceExtensionProperties(nullptr, 0, &count, nullptr);
    if (!succeeded(r)) return rt->failure("xrEnumerateInstanceExtensionProperties", r);
    XrExtensionProperties blank{};
    blank.type = XR_TYPE_EXTENSION_PROPERTIES;
    std::vector<XrExtensionProperties> properties(std::min(count, kMaxExtensions), blank);
    const auto capacity = static_cast<std::uint32_t>(properties.size());
    if (capacity > 0) {
        r = rt->api.xrEnumerateInstanceExtensionProperties(nullptr, capacity, &count, properties.data());
        if (!succeeded(r)) return rt->failure("xrEnumerateInstanceExtensionProperties", r);
    }
    properties.resize(std::min(count, capacity));
    for (const XrExtensionProperties& p : properties)
        rt->available.push_back(runtime_text(p.extensionName, XR_MAX_EXTENSION_NAME_SIZE));
    std::sort(rt->available.begin(), rt->available.end());

    const auto enable = [&](const std::string& extension) {
        if (contains(rt->available, extension) && !contains(rt->enabled, extension)) rt->enabled.push_back(extension);
    };
    for (const std::vector<std::string>* wanted : {&request.required, &request.optional})
        for (const std::string& extension : *wanted) enable(extension);
    if (request.android) {
        enable(XR_KHR_ANDROID_CREATE_INSTANCE_EXTENSION_NAME);
        enable(XR_KHR_ANDROID_THREAD_SETTINGS_EXTENSION_NAME);
    }
    std::vector<const char*> names;
    names.reserve(rt->enabled.size());
    for (const std::string& extension : rt->enabled) names.push_back(extension.c_str());

    XrInstanceCreateInfo create{};
    create.type = XR_TYPE_INSTANCE_CREATE_INFO;
    create.next = request.instanceNext;
    XrInstanceCreateInfoAndroidKHR android{};
    if (request.android && rt->has(XR_KHR_ANDROID_CREATE_INSTANCE_EXTENSION_NAME)) {
        android.type = XR_TYPE_INSTANCE_CREATE_INFO_ANDROID_KHR;
        android.next = request.instanceNext;
        android.applicationVM = request.android->vm;
        android.applicationActivity = request.android->activity;
        create.next = &android;
    }
    copy_name(create.applicationInfo.applicationName, request.applicationName);
    create.applicationInfo.applicationVersion = request.applicationVersion;
    copy_name(create.applicationInfo.engineName, "FactorIA");
    create.applicationInfo.engineVersion = 1;
    create.enabledExtensionCount = static_cast<std::uint32_t>(names.size());
    create.enabledExtensionNames = names.empty() ? nullptr : names.data();
    // 1.1 when the runtime has it (it brings LOCAL_FLOOR), else 1.0, which is all the engine needs.
    rt->apiVersion = make_version(1, version_minor(answer.runtimeApiVersion) >= 1 ? 1 : 0, 0);
    create.applicationInfo.apiVersion = rt->apiVersion;
    XrInstance made{};
    r = rt->api.xrCreateInstance(&create, &made);
    if (r == XR_ERROR_API_VERSION_UNSUPPORTED && version_minor(rt->apiVersion) != 0) {
        rt->apiVersion = make_version(1, 0, 0);
        create.applicationInfo.apiVersion = rt->apiVersion;
        r = rt->api.xrCreateInstance(&create, &made);
    }
    if (!succeeded(r)) return rt->failure("xrCreateInstance", r);
    rt->instance = made;

    // xrDestroyInstance first: from here on the destructor can undo the instance.
    rt->api.xrDestroyInstance = reinterpret_cast<PFN_xrDestroyInstance>(rt->lookup("xrDestroyInstance"));
    if (!rt->api.xrDestroyInstance) return missing("xrDestroyInstance");
    FA_XR_INSTANCE_FUNCTIONS(FA_XR_LOOK_UP)
#undef FA_XR_LOOK_UP

    XrInstanceProperties about{};
    about.type = XR_TYPE_INSTANCE_PROPERTIES;
    r = rt->api.xrGetInstanceProperties(made, &about);
    if (!succeeded(r)) return rt->failure("xrGetInstanceProperties", r);
    if (std::string said = runtime_text(about.runtimeName, XR_MAX_RUNTIME_NAME_SIZE); !said.empty())
        rt->name = std::move(said);
    rt->version = version_text(about.runtimeVersion);

    for (const std::string& extension : request.required)
        if (!contains(rt->enabled, extension))
            return Error{"the OpenXR runtime " + rt->name + " has not the extension " + extension +
                             ", which this game needs",
                         "update the headset's software, or make a runtime that has it the active one"};
    return rt;
}

}  // namespace fa::xr
