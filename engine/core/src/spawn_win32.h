// Private to the Windows runners (process_win32.cpp, child_process_win32.cpp): CreateProcessW whose program inherits its
// three standard handles and nothing else.
#pragma once
#ifdef _WIN32
#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>

#include <string>

namespace fa::detail {

// The program starts suspended, with no window. `in`, `out` and `err` are inheritable handles (`in` may be
// INVALID_HANDLE_VALUE). Every other inheritable handle of this process stays here: a server the program leaves running
// (`adb start-server`) would keep it open, and whoever reads the other end of this process's output (a terminal, CTest)
// would wait for that server and not for us. On false, GetLastError() says why.
bool spawn_with_std_handles(const std::wstring& commandLine, std::wstring& environment, const std::wstring& workingDir,
                            HANDLE in, HANDLE out, HANDLE err, PROCESS_INFORMATION& pi);

}  // namespace fa::detail
#endif
