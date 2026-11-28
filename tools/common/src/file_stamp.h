// What says a file was written, for the project trust's hash cache (project_trust.cpp): its size, its modification time, its
// change time (which no tool can set back: an archive extract or `cp -p` that restores the modification time still moves
// it) and its identity (device and inode; on Windows the volume and the file id). file_stamp_posix.cpp, file_stamp_win32.cpp.
#pragma once

#include <cstdint>
#include <filesystem>
#include <string>

namespace fa::tooling_detail {

struct FileStamp {
    std::uint64_t size = 0;
    std::int64_t modifiedNs = 0;  // since 1970, UTC
    std::int64_t changedNs = 0;   // since 1970, UTC: st_ctime / ChangeTime (the metadata or the content changed)
    std::uint64_t device = 0;     // st_dev / the volume serial number
    std::uint64_t idLow = 0, idHigh = 0;  // st_ino / the 128-bit FILE_ID_INFO (or the 64-bit file index)

    bool operator==(const FileStamp&) const = default;
};

// false (and `error`) when the file cannot be looked at. On Windows the file is opened for its attributes only, sharing
// read, write and delete, so the look never blocks another program that writes, renames or deletes it.
bool file_stamp(const std::filesystem::path& file, FileStamp& out, std::string& error);

// Now, in the clock of FileStamp's times (ns since 1970, UTC).
std::int64_t file_stamp_now_ns();

}  // namespace fa::tooling_detail
