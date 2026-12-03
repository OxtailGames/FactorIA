// Private files on POSIX: mode 0600 from the moment the file exists (open with O_EXCL and the mode, no chmod afterwards).
#include <algorithm>
#include <cerrno>
#include <iterator>
#include <cstring>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

#include "private_file_os.h"

namespace fa::detail {

std::string create_private_file(const std::filesystem::path& file, std::string_view bytes) {
    int fd;
    do {
        fd = ::open(file.c_str(), O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC, 0600);
    } while (fd < 0 && errno == EINTR);
    if (fd < 0) return std::strerror(errno);
    std::size_t done = 0;
    while (done < bytes.size()) {
        const ssize_t n = ::write(fd, bytes.data() + done, bytes.size() - done);
        if (n < 0 && errno == EINTR) continue;
        if (n <= 0) {
            const int e = n < 0 ? errno : ENOSPC;
            ::close(fd);
            return std::strerror(e);
        }
        done += static_cast<std::size_t>(n);
    }
    if (::close(fd) != 0) return std::strerror(errno);
    return {};
}

std::string restrict_to_owner(const std::filesystem::path& file) {
    if (::chmod(file.c_str(), S_IRUSR | S_IWUSR) != 0) return std::strerror(errno);
    return {};
}

namespace {

// The new name reaches the disk too: fsync of the folder that holds it (best effort; some file systems refuse it).
void sync_folder(const std::filesystem::path& target) {
    const std::filesystem::path folder = target.has_parent_path() ? target.parent_path() : std::filesystem::path(".");
    int fd;
    do {
        fd = ::open(folder.c_str(), O_RDONLY | O_DIRECTORY | O_CLOEXEC);
    } while (fd < 0 && errno == EINTR);
    if (fd < 0) return;
    (void)::fsync(fd);
    ::close(fd);
}

}  // namespace

std::string publish_new(const std::filesystem::path& tmp, const std::filesystem::path& target) {
    // The bytes reach the disk before the name does: a crash never leaves a target with missing bytes.
    int fd;
    do {
        fd = ::open(tmp.c_str(), O_RDONLY | O_CLOEXEC);
    } while (fd < 0 && errno == EINTR);
    if (fd < 0) return std::strerror(errno);
    const bool synced = ::fsync(fd) == 0;
    const int syncError = errno;
    ::close(fd);
    if (!synced && syncError != EINVAL && syncError != EROFS) return std::strerror(syncError);
    if (::link(tmp.c_str(), target.c_str()) == 0) {
        ::unlink(tmp.c_str());
        sync_folder(target);
        return {};
    }
    const int e = errno;
    if (e == EEXIST) return "a file is there already";
    // A file system without hard links (some FUSE and network mounts, the browser's MEMFS): rename when the name is free.
    // Not atomic against another writer between the check and the rename, which those systems rarely have.
    // A list, not a chain of ==: ENOTSUP and EOPNOTSUPP are the same number on Linux and differ on macOS.
    constexpr int kNoHardLink[] = {EPERM, ENOTSUP, EOPNOTSUPP, ENOSYS, EMLINK, EXDEV};
    if (std::find(std::begin(kNoHardLink), std::end(kNoHardLink), e) != std::end(kNoHardLink)) {
        struct stat st{};
        if (::lstat(target.c_str(), &st) == 0) return "a file is there already";
        if (::rename(tmp.c_str(), target.c_str()) == 0) {
            sync_folder(target);
            return {};
        }
        return std::strerror(errno);
    }
    return std::strerror(e);
}

}  // namespace fa::detail
