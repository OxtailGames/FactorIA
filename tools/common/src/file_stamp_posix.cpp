// file_stamp on Linux and macOS (file_stamp.h).
#include <sys/stat.h>

#include <cerrno>
#include <chrono>
#include <cstring>

#include "file_stamp.h"

namespace fa::tooling_detail {

namespace {

std::int64_t ns_of(const struct timespec& t) {
    return static_cast<std::int64_t>(t.tv_sec) * 1000000000LL + static_cast<std::int64_t>(t.tv_nsec);
}

}  // namespace

bool file_stamp(const std::filesystem::path& file, FileStamp& out, std::string& error) {
    struct stat st{};
    if (::stat(file.c_str(), &st) != 0) {
        error = std::strerror(errno);
        return false;
    }
    out = FileStamp{};
    out.size = static_cast<std::uint64_t>(st.st_size);
#ifdef __APPLE__
    out.modifiedNs = ns_of(st.st_mtimespec);
    out.changedNs = ns_of(st.st_ctimespec);
#else
    out.modifiedNs = ns_of(st.st_mtim);
    out.changedNs = ns_of(st.st_ctim);
#endif
    out.device = static_cast<std::uint64_t>(st.st_dev);
    out.idLow = static_cast<std::uint64_t>(st.st_ino);
    return true;
}

std::int64_t file_stamp_now_ns() {
    return std::chrono::duration_cast<std::chrono::nanoseconds>(std::chrono::system_clock::now().time_since_epoch())
        .count();
}

}  // namespace fa::tooling_detail
