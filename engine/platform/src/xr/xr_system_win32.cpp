// The Windows side of xr_system.h.
#include "xr/xr_system.h"

#include <windows.h>

#include <string>
#include <vector>

#include "fa/core/fs.h"

namespace fa::xr::sys {

bool process_is_elevated() {
    HANDLE token = nullptr;
    if (!OpenProcessToken(GetCurrentProcess(), TOKEN_QUERY, &token)) return true;  // unknown: trust nothing
    DWORD size = 0;
    GetTokenInformation(token, TokenIntegrityLevel, nullptr, 0, &size);
    std::vector<unsigned char> buffer(size ? size : 1);
    bool high = true;
    if (GetTokenInformation(token, TokenIntegrityLevel, buffer.data(), size, &size)) {
        const auto* label = reinterpret_cast<const TOKEN_MANDATORY_LABEL*>(buffer.data());
        const DWORD count = *GetSidSubAuthorityCount(label->Label.Sid);
        high = count > 0 && *GetSidSubAuthority(label->Label.Sid, count - 1) > SECURITY_MANDATORY_MEDIUM_RID;
    }
    CloseHandle(token);
    return high;
}

std::optional<std::filesystem::path> environment_path(const char* name) {
    const std::wstring wide(name, name + std::char_traits<char>::length(name));  // the names are ASCII
    const DWORD needed = GetEnvironmentVariableW(wide.c_str(), nullptr, 0);
    if (needed <= 1) return std::nullopt;
    std::wstring value(needed, L'\0');
    const DWORD written = GetEnvironmentVariableW(wide.c_str(), value.data(), needed);
    if (written == 0 || written >= needed) return std::nullopt;
    value.resize(written);
    return std::filesystem::path(value);
}

std::optional<AndroidHost> android_host() { return std::nullopt; }

std::uint32_t thread_id() { return 0; }

const char* clock_extension() { return openxr::XR_KHR_WIN32_CONVERT_PERFORMANCE_COUNTER_TIME_EXTENSION_NAME; }
const char* clock_function() { return "xrConvertWin32PerformanceCounterToTimeKHR"; }

std::optional<std::int64_t> runtime_now(openxr::PFN_xrVoidFunction convert, openxr::XrInstance instance) {
    using Convert = openxr::XrResult(FA_XRAPI_PTR*)(openxr::XrInstance, const LARGE_INTEGER*, openxr::XrTime*);
    LARGE_INTEGER at{};
    openxr::XrTime time = 0;
    if (!convert || !QueryPerformanceCounter(&at) ||
        !openxr::succeeded(reinterpret_cast<Convert>(convert)(instance, &at, &time)))
        return std::nullopt;
    return time;
}

std::optional<std::filesystem::path> registry_active_runtime() {
    const wchar_t* key = L"SOFTWARE\\Khronos\\OpenXR\\1";
    DWORD bytes = 0;
    if (RegGetValueW(HKEY_LOCAL_MACHINE, key, L"ActiveRuntime", RRF_RT_REG_SZ, nullptr, nullptr, &bytes) !=
            ERROR_SUCCESS ||
        bytes < sizeof(wchar_t) * 2 || bytes > 64 * 1024)
        return std::nullopt;
    std::wstring value(bytes / sizeof(wchar_t), L'\0');
    if (RegGetValueW(HKEY_LOCAL_MACHINE, key, L"ActiveRuntime", RRF_RT_REG_SZ, nullptr, value.data(), &bytes) !=
        ERROR_SUCCESS)
        return std::nullopt;
    value.resize(std::char_traits<wchar_t>::length(value.c_str()));
    if (value.empty()) return std::nullopt;
    return std::filesystem::path(value);
}

Result<Library> Library::open(const std::filesystem::path& path, bool bareName) {
    std::filesystem::path native = path;
    native.make_preferred();
    // Neither the current directory nor PATH is searched: a runtime's library is where its manifest says, or in the
    // system's folders.
    const DWORD flags = bareName ? LOAD_LIBRARY_SEARCH_DEFAULT_DIRS
                                 : (LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR | LOAD_LIBRARY_SEARCH_DEFAULT_DIRS);
    Library library;
    library.handle_ = LoadLibraryExW(native.c_str(), nullptr, flags);
    if (!library.handle_) {
        const DWORD code = GetLastError();
        return Error{"cannot load the OpenXR runtime library " + fs::path_to_utf8(path) + ": Windows error " +
                         std::to_string(code),
                     "reinstall the headset's software, or choose another active OpenXR runtime"};
    }
    return library;
}

void* Library::symbol(const char* name) const {
    if (!handle_) return nullptr;
    return reinterpret_cast<void*>(GetProcAddress(static_cast<HMODULE>(handle_), name));
}

void Library::close() {
    if (handle_) FreeLibrary(static_cast<HMODULE>(handle_));
    handle_ = nullptr;
}

}  // namespace fa::xr::sys
