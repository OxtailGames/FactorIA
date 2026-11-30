// Where Windows looks for the libraries (DLLs) a process loads, so that a DLL someone drops into the current folder, a folder
// on PATH or (for the libraries of Windows) next to the game is never picked up in place of the real one (DLL planting).
// docs/design/ARCHITECTURE_FILES.md, "Libraries on Windows". On every other platform both functions do nothing.
#pragma once

#include <string>

namespace fa {

// Windows: sets the search of the whole process for every library loaded WITHOUT a full path or search flags (a plain
// LoadLibrary, and the libraries such a library needs) to the executable's folder, the folders added with AddDllDirectory
// and System32, in that order (SetDefaultDllDirectories(LOAD_LIBRARY_SEARCH_DEFAULT_DIRS)): the current folder, the
// Windows folder and PATH are no longer searched. It also takes the current folder out of the classic search order, which a
// load with LOAD_WITH_ALTERED_SEARCH_PATH (none of the engine's own loads is one, but a library it uses may make one) may
// still follow (SetDllDirectoryW(L"")); programs this process starts inherit that.
// It cannot be undone: factoria and the player call it once, first thing in main (FactorIA-Editor makes the same two calls
// itself). The libraries in the executable's import table were found before main ran (see the doc section above).
// Returns false and says which call Windows refused, with its error number: when the first one is refused the search stays
// the classic one; when only the second is, the classic order (what a LOAD_WITH_ALTERED_SEARCH_PATH load of a library
// the process uses follows) keeps the current folder.
// (Windows 10 and later, the only systems the engine starts on, do not refuse them; the warning is for an odd system.)
// Elsewhere: returns true and does nothing.
bool restrict_dll_search(std::string* why = nullptr);

// Windows: opens a library that ships with Windows by its bare file name ("d3dcompiler_47.dll") from System32 only
// (LOAD_LIBRARY_SEARCH_SYSTEM32), never from the executable's folder, the current folder or PATH. A name with a folder in
// it ('/', '\\' or ':') is refused. Returns the module (an HMODULE: the caller casts it) or nullptr, and then `why` says
// what failed ("d3dcompiler_47.dll could not be loaded from System32 (Windows error 126)"). The module is never freed by
// this function: keep the handle for the life of the process or FreeLibrary it yourself.
// Elsewhere: returns nullptr ("Windows only").
void* load_system_library(const char* fileName, std::string* why = nullptr);

}  // namespace fa
