// An OpenXR runtime opened by the engine: its library, the negotiation and one instance.
#pragma once

#include <cstddef>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"
#include "fa/platform/openxr.h"

namespace fa::xr {

struct Manifest;  // a runtime's manifest (private to fa_platform: the engine finds it)
namespace sys {
class Library;  // private to fa_platform
}

// Every function of the runtime the engine calls, looked up with its xrGetInstanceProcAddr.
struct Api {
#define FA_XR_MEMBER(name, params) openxr::PFN_##name name = nullptr;
    FA_XR_GLOBAL_FUNCTIONS(FA_XR_MEMBER)
    FA_XR_INSTANCE_FUNCTIONS(FA_XR_MEMBER)
#undef FA_XR_MEMBER
};

// Android: the process's Java VM and activity, which the runtime needs before anything (XR_KHR_loader_init) and in the
// instance (XR_KHR_android_create_instance).
struct AndroidHost {
    void* vm = nullptr;        // JavaVM*
    void* activity = nullptr;  // jobject
};

struct RuntimeRequest {
    std::string applicationName = "FactorIA";
    u32 applicationVersion = 1;
    std::vector<std::string> required;  // instance extensions: without one, no instance
    std::vector<std::string> optional;  // enabled when the runtime has them
    // XrInstanceCreateInfo::next, for the structures a platform adds (Android's XrInstanceCreateInfoAndroidKHR).
    const void* instanceNext = nullptr;
    std::optional<AndroidHost> android;  // set on Android; a test sets it to walk that path on its host
};

// Text a runtime wrote into a fixed array: cut at the array's end, and only well-formed UTF-8 (bytes that are not
// become "?"), so it can go into JSON.
std::string runtime_text(const char* data, std::size_t capacity);

const char* result_code_name(openxr::XrResult result);  // "XR_ERROR_SESSION_LOST"; "" for a code the engine has not

// The session or the instance is gone: nothing can be done with its handles but destroy them.
bool is_loss(openxr::XrResult result);

class Runtime {
public:
    // Loads the manifest's library, negotiates with it and creates an instance.
    static Result<std::unique_ptr<Runtime>> open(const Manifest& manifest, const RuntimeRequest& request);
    ~Runtime();  // destroys the instance, then unloads the library
    Runtime(const Runtime&) = delete;
    Runtime& operator=(const Runtime&) = delete;

    Api api;
    openxr::XrInstance instance{};
    std::string name;                    // "" until the instance says
    std::string version;                 // of the runtime, "x.y.z"
    openxr::XrVersion apiVersion = 0;    // of the instance
    std::vector<std::string> available;  // every extension the runtime offers, sorted
    std::vector<std::string> enabled;    // the ones of the instance

    bool has(std::string_view extension) const;  // enabled
    // A function of an enabled extension (a graphics API's, an input's); null when the runtime has not it.
    openxr::PFN_xrVoidFunction lookup(const char* function) const;
    // Android: tells the runtime that the calling thread draws the frames (XR_KHR_android_thread_settings), so the
    // system schedules it as one. Nothing when the instance has not the extension.
    void name_render_thread(openxr::XrSession session) const;
    // "<call> failed in the OpenXR runtime <name>: <result>".
    Error failure(std::string_view call, openxr::XrResult result) const;

private:
    Runtime() = default;
    std::unique_ptr<sys::Library> library_;
    openxr::PFN_xrGetInstanceProcAddr getInstanceProcAddr_ = nullptr;
};

}  // namespace fa::xr
