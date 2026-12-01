// fa/core/dll_search.h on Windows: a library of Windows comes from System32 only, and once the search is restricted a DLL
// dropped into the current folder is not loaded by its bare name.
//
// restrict_dll_search cannot be undone: this case leaves the rest of fa_test_core running with the restricted search, as
// factoria and the player run (no other case of this runner loads a library by a bare name outside System32).
#include <doctest.h>

#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>

#include <filesystem>
#include <string>
#include <system_error>

#include "fa/core/dll_search.h"
#include "fa/core/fs.h"

namespace stdfs = std::filesystem;

namespace {

bool running_under_wine() {
    const HMODULE ntdll = GetModuleHandleW(L"ntdll.dll");
    return ntdll != nullptr && GetProcAddress(ntdll, "wine_get_version") != nullptr;
}

stdfs::path system_folder() {
    wchar_t buffer[MAX_PATH];
    const UINT n = GetSystemDirectoryW(buffer, MAX_PATH);
    return n > 0 && n < MAX_PATH ? stdfs::path(std::wstring(buffer, n)) : stdfs::path();
}

}  // namespace

TEST_CASE("load_system_library takes a bare name and loads it from System32 only") {
    std::string why;
    CHECK(fa::load_system_library("kernel32.dll", &why) != nullptr);
    CHECK(fa::load_system_library("d3dcompiler_47.dll", &why) !=
          nullptr);  // part of Windows 10 and later (and of Wine)

    for (const char* name : {"C:\\Windows\\System32\\kernel32.dll", "sub/x.dll", "c:x.dll", ""}) {
        why.clear();
        CHECK_MESSAGE(fa::load_system_library(name, &why) == nullptr, name);
        CHECK_MESSAGE(why.find("bare file name") != std::string::npos, why);
    }
    CHECK(fa::load_system_library(nullptr, &why) == nullptr);
}

TEST_CASE("a DLL in the current folder is not loaded by its bare name once the search is restricted") {
    const stdfs::path system = system_folder();
    REQUIRE_FALSE(system.empty());
    const stdfs::path dir = fa::fs::make_temp_dir("fa_dll_search").value();
    // Any real library of Windows, under a name no system folder has: version.dll is small and its DllMain does nothing.
    const stdfs::path planted = dir / L"fa_planted_test.dll";
    std::error_code ec;
    stdfs::copy_file(system / L"version.dll", planted, ec);
    REQUIRE_MESSAGE(!ec, ec.message());

    const stdfs::path before = stdfs::current_path(ec);
    REQUIRE(!ec);
    stdfs::current_path(dir, ec);
    REQUIRE(!ec);

    std::string why;
    CHECK(fa::load_system_library("fa_planted_test.dll", &why) == nullptr);  // the current folder is not System32
    CHECK_MESSAGE(why.find("System32") != std::string::npos, why);

    why.clear();
    CHECK_MESSAGE(fa::restrict_dll_search(&why), why);
    HMODULE byName = LoadLibraryW(L"fa_planted_test.dll");
    CHECK(byName == nullptr);
    if (byName) FreeLibrary(byName);
    HMODULE byNameEx = LoadLibraryExW(L"fa_planted_test.dll", nullptr, 0);
    CHECK(byNameEx == nullptr);
    if (byNameEx) FreeLibrary(byNameEx);

    // The control: the same file by its full path loads, so the refusals above were the search and not a broken file.
    // (Wine's System32 holds placeholder DLLs that may not load under another name.)
    if (!running_under_wine()) {
        stdfs::path full = planted;
        full.make_preferred();
        HMODULE byPath =
            LoadLibraryExW(full.c_str(), nullptr, LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR | LOAD_LIBRARY_SEARCH_DEFAULT_DIRS);
        const DWORD byPathError = GetLastError();  // before anything else can change it
        CHECK_MESSAGE(byPath != nullptr, "Windows error " << byPathError);
        if (byPath) FreeLibrary(byPath);
    }

    stdfs::current_path(before, ec);
    CHECK(!ec);
    stdfs::remove_all(dir, ec);  // best effort: a scanner may still hold the copy
}
