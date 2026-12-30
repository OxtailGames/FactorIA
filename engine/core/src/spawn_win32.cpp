#include "spawn_win32.h"

#include <algorithm>
#include <array>
#include <cstddef>
#include <vector>

namespace fa::detail {

bool spawn_with_std_handles(const std::wstring& commandLine, std::wstring& environment, const std::wstring& workingDir,
                            HANDLE in, HANDLE out, HANDLE err, PROCESS_INFORMATION& pi) {
    // The list takes each handle once, and only real ones.
    std::array<HANDLE, 3> handles{};
    std::size_t count = 0;
    for (HANDLE h : {in, out, err}) {
        const auto end = handles.begin() + static_cast<std::ptrdiff_t>(count);
        if (h && h != INVALID_HANDLE_VALUE && std::find(handles.begin(), end, h) == end) handles[count++] = h;
    }
    SIZE_T bytes = 0;
    InitializeProcThreadAttributeList(nullptr, 1, 0, &bytes);  // fails by design: it only says the size
    std::vector<std::byte> room(bytes);
    auto* list = reinterpret_cast<LPPROC_THREAD_ATTRIBUTE_LIST>(room.data());
    if (!InitializeProcThreadAttributeList(list, 1, 0, &bytes)) return false;

    BOOL ok = UpdateProcThreadAttribute(list, 0, PROC_THREAD_ATTRIBUTE_HANDLE_LIST, handles.data(),
                                        count * sizeof(HANDLE), nullptr, nullptr);
    if (ok) {
        STARTUPINFOEXW si{};
        si.StartupInfo.cb = sizeof si;
        si.StartupInfo.dwFlags = STARTF_USESTDHANDLES;
        si.StartupInfo.hStdInput = in;
        si.StartupInfo.hStdOutput = out;
        si.StartupInfo.hStdError = err;
        si.lpAttributeList = list;
        std::vector<wchar_t> line(commandLine.begin(), commandLine.end());  // CreateProcessW may write to it
        line.push_back(L'\0');
        ok = CreateProcessW(
            nullptr, line.data(), nullptr, nullptr, TRUE,
            CREATE_UNICODE_ENVIRONMENT | CREATE_NO_WINDOW | CREATE_SUSPENDED | EXTENDED_STARTUPINFO_PRESENT,
            environment.data(), workingDir.empty() ? nullptr : workingDir.c_str(), &si.StartupInfo, &pi);
    }
    const DWORD why = GetLastError();
    DeleteProcThreadAttributeList(list);
    SetLastError(why);
    return ok != FALSE;
}

}  // namespace fa::detail
