// What the discovery and the runtime loader need of the operating system (xr_system_posix.cpp, xr_system_win32.cpp).
#pragma once

#include <filesystem>
#include <optional>

#include "fa/core/types.h"
#include "fa/platform/xr_runtime.h"

namespace fa::xr::sys {

// The process runs with more rights than the user who started it (setuid, setgid, file capabilities) or, on Windows,
// at high integrity: the environment variables that name code to load are then not to be trusted.
bool process_is_elevated();

// An environment variable as a path, without a trip through the ANSI code page on Windows. Nothing when it is not set
// or empty.
std::optional<std::filesystem::path> environment_path(const char* name);

// HKEY_LOCAL_MACHINE\SOFTWARE\Khronos\OpenXR\1, value ActiveRuntime (a 32-bit process reads its own view). Nothing
// on other systems.
std::optional<std::filesystem::path> registry_active_runtime();

// Android: the VM and the activity of this program. Nothing on other systems.
std::optional<AndroidHost> android_host();

// The system's id of this thread, as XR_KHR_android_thread_settings takes it (0 where the system has none to give).
std::uint32_t thread_id();

// The instance extension that converts this system's monotonic clock into a runtime's time, and its function.
const char* clock_extension();
const char* clock_function();
// Now on the runtime's clock, by `convert` (clock_function() of `instance`); nothing without it or when it fails.
std::optional<std::int64_t> runtime_now(openxr::PFN_xrVoidFunction convert, openxr::XrInstance instance);

// A loaded dynamic library, unloaded by the destructor.
class Library {
public:
    Library() = default;
    Library(Library&& other) noexcept : handle_(other.handle_) { other.handle_ = nullptr; }
    Library& operator=(Library&& other) noexcept {
        if (this != &other) {
            close();
            handle_ = other.handle_;
            other.handle_ = nullptr;
        }
        return *this;
    }
    Library(const Library&) = delete;
    Library& operator=(const Library&) = delete;
    ~Library() { close(); }

    // `path` is a full path, or, with `bareName`, a file name for the system to search.
    static Result<Library> open(const std::filesystem::path& path, bool bareName);
    void* symbol(const char* name) const;  // null when the library has no such export

private:
    void close();
    void* handle_ = nullptr;
};

}  // namespace fa::xr::sys
