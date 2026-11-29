// file_stamp on Windows (file_stamp.h): the handle is opened for its attributes only and shares everything, so another
// program that writes, renames or deletes the file is never blocked by the look.
#ifndef _WIN32_WINNT
#define _WIN32_WINNT                                                                                                   \
    0x0A00  // FILE_ID_INFO and GetSystemTimePreciseAsFileTime (Windows 8); MSVC and MinGW-w64 default to it
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>

#include <cstring>
#include <system_error>

#include "fa/core/fs.h"
#include "file_stamp.h"

namespace fa::tooling_detail {

namespace {

// FILETIME / LARGE_INTEGER ticks (100 ns since 1601) -> ns since 1970.
constexpr std::int64_t kEpochDiffTicks = 116444736000000000LL;

std::int64_t ns_of_ticks(std::int64_t ticks) { return (ticks - kEpochDiffTicks) * 100; }

struct Handle {
    HANDLE h = INVALID_HANDLE_VALUE;
    ~Handle() {
        if (h != INVALID_HANDLE_VALUE) CloseHandle(h);
    }
};

std::string last_error_text() { return std::system_category().message(static_cast<int>(GetLastError())); }

}  // namespace

bool file_stamp(const std::filesystem::path& file, FileStamp& out, std::string& error) {
    Handle f;
    const std::filesystem::path native = fs::os_path(file);  // the \\?\ form: a path over 260 characters opens too
    f.h = CreateFileW(native.c_str(), FILE_READ_ATTRIBUTES, FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE,
                      nullptr, OPEN_EXISTING, FILE_FLAG_BACKUP_SEMANTICS, nullptr);
    if (f.h == INVALID_HANDLE_VALUE) {
        error = last_error_text();
        return false;
    }
    FILE_BASIC_INFO basic{};
    FILE_STANDARD_INFO standard{};
    if (!GetFileInformationByHandleEx(f.h, FileBasicInfo, &basic, sizeof(basic)) ||
        !GetFileInformationByHandleEx(f.h, FileStandardInfo, &standard, sizeof(standard))) {
        error = last_error_text();
        return false;
    }
    out = FileStamp{};
    out.size = static_cast<std::uint64_t>(standard.EndOfFile.QuadPart);
    out.modifiedNs = ns_of_ticks(basic.LastWriteTime.QuadPart);
    out.changedNs = ns_of_ticks(basic.ChangeTime.QuadPart);
    FILE_ID_INFO id{};
    if (GetFileInformationByHandleEx(f.h, FileIdInfo, &id, sizeof(id))) {
        out.device = id.VolumeSerialNumber;
        static_assert(sizeof(id.FileId.Identifier) == 16);
        std::memcpy(&out.idLow, id.FileId.Identifier, 8);
        std::memcpy(&out.idHigh, id.FileId.Identifier + 8, 8);
    } else {  // a file system without 128-bit ids (FAT, some network shares): the 64-bit file index
        BY_HANDLE_FILE_INFORMATION info{};
        if (!GetFileInformationByHandle(f.h, &info)) {
            error = last_error_text();
            return false;
        }
        out.device = info.dwVolumeSerialNumber;
        out.idLow = (static_cast<std::uint64_t>(info.nFileIndexHigh) << 32) | info.nFileIndexLow;
    }
    return true;
}

std::int64_t file_stamp_now_ns() {
    FILETIME ft{};
    GetSystemTimePreciseAsFileTime(&ft);
    ULARGE_INTEGER u{};
    u.LowPart = ft.dwLowDateTime;
    u.HighPart = ft.dwHighDateTime;
    return ns_of_ticks(static_cast<std::int64_t>(u.QuadPart));
}

}  // namespace fa::tooling_detail
