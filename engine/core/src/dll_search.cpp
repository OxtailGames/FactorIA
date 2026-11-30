// fa/core/dll_search.h: the DLL search of a Windows process. Nothing on the other platforms.
#include "fa/core/dll_search.h"

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#endif

#include <cstring>
#include <string>

namespace fa {

#if defined(_WIN32)

bool restrict_dll_search(std::string* why) {
    // The default set for every load without search flags: the executable's folder, AddDllDirectory's folders, System32.
    if (!SetDefaultDllDirectories(LOAD_LIBRARY_SEARCH_DEFAULT_DIRS)) {
        const DWORD error = GetLastError();  // before anything that allocates can change it
        if (why)
            *why = "Windows refused SetDefaultDllDirectories (error " + std::to_string(error) +
                   "): libraries are still searched in the current folder and on PATH";
        return false;
    }
    // The classic order without the current folder (what a LOAD_WITH_ALTERED_SEARCH_PATH load by a library the process
    // uses would follow; the engine's own loads use explicit flags). Not fatal: the default set above already covers
    // every load without flags.
    if (!SetDllDirectoryW(L"")) {
        const DWORD error = GetLastError();
        if (why)
            *why = "Windows refused SetDllDirectoryW (error " + std::to_string(error) +
                   "): the classic search order, which a library loaded with LOAD_WITH_ALTERED_SEARCH_PATH follows, "
                   "still includes the current folder";
        return false;
    }
    return true;
}

void* load_system_library(const char* fileName, std::string* why) {
    if (!fileName || !*fileName || std::strpbrk(fileName, "/\\:")) {
        if (why)
            *why = std::string("load_system_library takes the bare file name of a library of Windows, not \"") +
                   (fileName ? fileName : "") + "\"";
        return nullptr;
    }
    std::wstring wide;
    for (const char* c = fileName; *c; ++c) wide.push_back(wchar_t(static_cast<unsigned char>(*c)));  // names are ASCII
    HMODULE module = LoadLibraryExW(wide.c_str(), nullptr, LOAD_LIBRARY_SEARCH_SYSTEM32);
    if (!module) {
        const DWORD error = GetLastError();  // before the message below allocates
        if (why)
            *why = std::string(fileName) + " could not be loaded from System32 (Windows error " +
                   std::to_string(error) + ")";
        return nullptr;
    }
    return reinterpret_cast<void*>(module);
}

#else

bool restrict_dll_search(std::string*) { return true; }

void* load_system_library(const char* fileName, std::string* why) {
    if (why) *why = std::string(fileName ? fileName : "") + ": libraries of Windows are loaded on Windows only";
    return nullptr;
}

#endif

}  // namespace fa
