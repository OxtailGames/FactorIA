// The POSIX side of xr_system.h. On the web there is no OpenXR runtime to load.
#include "xr/xr_system.h"

#include <cstdlib>
#include <ctime>
#include <string>

#include "fa/core/fs.h"
#if defined(__ANDROID__)
#include "android_jni.h"
#endif

#if !defined(__EMSCRIPTEN__)
#include <dlfcn.h>
#include <unistd.h>
#if defined(__linux__)
#include <sys/auxv.h>
#endif
#endif

namespace fa::xr::sys {

bool process_is_elevated() {
#if defined(__EMSCRIPTEN__)
    return false;
#elif defined(__linux__)
    return getauxval(AT_SECURE) != 0 || geteuid() != getuid() || getegid() != getgid();
#elif defined(__APPLE__)
    return issetugid() != 0 || geteuid() != getuid() || getegid() != getgid();
#else
    return geteuid() != getuid() || getegid() != getgid();
#endif
}

std::optional<std::filesystem::path> environment_path(const char* name) {
    const char* value = std::getenv(name);
    if (!value || !*value) return std::nullopt;
    return std::filesystem::path(value);
}

std::optional<std::filesystem::path> registry_active_runtime() { return std::nullopt; }

const char* clock_extension() { return openxr::XR_KHR_CONVERT_TIMESPEC_TIME_EXTENSION_NAME; }
const char* clock_function() { return "xrConvertTimespecTimeToTimeKHR"; }

std::optional<std::int64_t> runtime_now(openxr::PFN_xrVoidFunction convert, openxr::XrInstance instance) {
#if defined(__EMSCRIPTEN__)
    (void)convert;
    (void)instance;
    return std::nullopt;
#else
    using Convert = openxr::XrResult(FA_XRAPI_PTR*)(openxr::XrInstance, const timespec*, openxr::XrTime*);
    timespec at{};
    openxr::XrTime time = 0;
    if (!convert || clock_gettime(CLOCK_MONOTONIC, &at) != 0 ||
        !openxr::succeeded(reinterpret_cast<Convert>(convert)(instance, &at, &time)))
        return std::nullopt;
    return time;
#endif
}

std::uint32_t thread_id() {
#if defined(__linux__)
    return static_cast<std::uint32_t>(gettid());
#else
    return 0;
#endif
}

std::optional<AndroidHost> android_host() {
#if defined(__ANDROID__)
    const ANativeActivity* activity = android_activity();
    if (activity && activity->vm && activity->clazz) return AndroidHost{activity->vm, activity->clazz};
#endif
    return std::nullopt;
}

Result<Library> Library::open(const std::filesystem::path& path, bool bareName) {
    const std::string shown = fs::path_to_utf8(path);
#if defined(__EMSCRIPTEN__)
    return Error{"cannot load " + shown + ": the web has no OpenXR runtime", "a browser's headset is reached by WebXR"};
#else
    Library library;
    library.handle_ = dlopen(path.c_str(), RTLD_NOW | RTLD_LOCAL);
    if (!library.handle_) {
        const char* why = dlerror();
        return Error{"cannot load the OpenXR runtime library " + shown + ": " + (why ? why : "unknown error"),
                     bareName ? "the manifest names a library by file name only: it has to be where the system looks "
                                "for libraries; reinstall the headset's software"
                              : "reinstall the headset's software, or choose another active OpenXR runtime"};
    }
    return library;
#endif
}

void* Library::symbol(const char* name) const {
#if defined(__EMSCRIPTEN__)
    (void)name;
    return nullptr;
#else
    return handle_ ? dlsym(handle_, name) : nullptr;
#endif
}

void Library::close() {
#if !defined(__EMSCRIPTEN__)
    if (handle_) dlclose(handle_);
#endif
    handle_ = nullptr;
}

}  // namespace fa::xr::sys
