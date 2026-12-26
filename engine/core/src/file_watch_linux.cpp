// Linux: inotify watches one folder at a time, so every folder of the tree has a watch; new ones get theirs as they appear.
#include "file_watch_native.h"

#if defined(__linux__) && !defined(__ANDROID__)

#include <poll.h>
#include <sys/eventfd.h>
#include <sys/inotify.h>
#include <sys/vfs.h>
#include <unistd.h>

#include <algorithm>
#include <cerrno>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <map>
#include <system_error>

#include "fa/core/fs.h"

namespace fa::watch {

namespace {

constexpr std::uint32_t kMask = IN_CREATE | IN_DELETE | IN_MODIFY | IN_CLOSE_WRITE | IN_ATTRIB | IN_MOVED_FROM |
                                IN_MOVED_TO | IN_DELETE_SELF | IN_MOVE_SELF | IN_ONLYDIR | IN_DONT_FOLLOW;

class Inotify final : public Notifier {
public:
    Inotify(std::filesystem::path root, std::vector<std::string> skipTop, const std::atomic<bool>& stop)
        : root_(std::move(root)), skipTop_(std::move(skipTop)), halt_(stop) {}

    ~Inotify() override {
        if (fd_ >= 0) close(fd_);
        if (stop_ >= 0) close(stop_);
    }

    bool open(std::string& why) {
        fd_ = inotify_init1(IN_NONBLOCK | IN_CLOEXEC);
        if (fd_ < 0) {
            why = errno == EMFILE ? "the system's limit of watchers is reached: raise fs.inotify.max_user_instances"
                                  : std::string("inotify: ") + std::strerror(errno);
            return false;
        }
        stop_ = eventfd(0, EFD_NONBLOCK | EFD_CLOEXEC);
        if (stop_ >= 0 && watch_tree("")) return true;
        if (!halt_.load())
            why = errno == ENOSPC
                      ? "the system's limit of watched folders is reached: raise fs.inotify.max_user_watches"
                      : std::string("inotify: ") + std::strerror(errno);
        return false;
    }

    bool wait(double seconds, std::vector<Dirty>& out) override {
        pollfd fds[2] = {{fd_, POLLIN, 0}, {stop_, POLLIN, 0}};
        const int ms = seconds < 0.0 ? -1 : static_cast<int>(std::ceil(std::min(seconds, 3600.0) * 1000.0));
        if (::poll(fds, 2, ms) < 0) return errno == EINTR;
        if (fds[1].revents & POLLIN) {
            std::uint64_t n = 0;
            if (read(stop_, &n, sizeof(n)) < 0 && errno != EAGAIN) return false;
        }
        if (!(fds[0].revents & POLLIN)) return true;
        alignas(inotify_event) char buffer[16 * 1024];
        for (;;) {
            const ssize_t got = read(fd_, buffer, sizeof(buffer));
            if (got <= 0) return got == 0 || errno == EAGAIN || errno == EINTR;
            for (ssize_t at = 0; at + static_cast<ssize_t>(sizeof(inotify_event)) <= got;) {
                inotify_event event{};
                std::memcpy(&event, buffer + at, sizeof(event));
                const char* name = event.len ? buffer + at + sizeof(event) : "";
                at += static_cast<ssize_t>(sizeof(event) + event.len);
                if (!on_event(event, name, out)) return false;
            }
        }
    }

    void interrupt() override {
        const std::uint64_t one = 1;
        if (write(stop_, &one, sizeof(one)) < 0) return;  // full: a wake is on its way
    }

    const char* name() const override { return "inotify"; }

private:
    std::filesystem::path host(const std::string& rel) const {
        return rel.empty() ? root_ : root_ / fs::path_from_utf8(rel);
    }

    // Watches `rel` and every folder below it. False: the system's watch limit, or the root is not there.
    bool watch_tree(const std::string& rel) {
        if (halt_.load()) return false;
        const int wd = inotify_add_watch(fd_, host(rel).c_str(), kMask);
        if (wd < 0) return !rel.empty() && (errno == ENOENT || errno == ENOTDIR || errno == EACCES);
        folders_[wd] = rel;
        std::error_code ec;
        for (std::filesystem::directory_iterator it(host(rel), ec); !ec && it != std::filesystem::directory_iterator();
             it.increment(ec)) {
            std::error_code type;
            if (it->symlink_status(type).type() != std::filesystem::file_type::directory) continue;
            const std::string name = fs::path_to_utf8(it->path().filename());
            if (rel.empty() && skipped_folder(name, skipTop_)) continue;
            if (!watch_tree(rel.empty() ? name : rel + "/" + name)) return false;
        }
        return true;
    }

    bool on_event(const inotify_event& event, const char* name, std::vector<Dirty>& out) {
        if (event.mask & IN_Q_OVERFLOW) {  // events were lost: look at everything, and watch what appeared meanwhile
            out.push_back({"", true});
            return watch_tree("");
        }
        const auto found = folders_.find(event.wd);
        if (found == folders_.end()) return true;
        const std::string dir = found->second;
        if (event.mask & IN_IGNORED) {
            folders_.erase(found);
            return true;
        }
        if (event.mask & (IN_DELETE_SELF | IN_MOVE_SELF)) {
            if (dir.empty()) return false;  // the root itself went away
            return true;                    // its parent's event names it
        }
        if (!*name) return true;
        const std::string rel = dir.empty() ? std::string(name) : dir + "/" + name;
        const bool folder = event.mask & IN_ISDIR;
        if (dir.empty() && folder && skipped_folder(name, skipTop_)) return true;
        if (folder && (event.mask & IN_MOVED_FROM)) forget(rel);
        if (folder && (event.mask & (IN_CREATE | IN_MOVED_TO)) && !watch_tree(rel)) return false;
        out.push_back({rel, folder && (event.mask & (IN_CREATE | IN_MOVED_TO)) != 0,
                       (event.mask & (IN_MOVED_FROM | IN_MOVED_TO)) != 0});
        return true;
    }

    // A folder that moved away keeps its watch under its old name: removed, so it is not reported as if it were here.
    void forget(const std::string& rel) {
        const std::string prefix = rel + "/";
        for (auto it = folders_.begin(); it != folders_.end();) {
            if (it->second == rel || it->second.compare(0, prefix.size(), prefix) == 0) {
                inotify_rm_watch(fd_, it->first);
                it = folders_.erase(it);
            } else {
                ++it;
            }
        }
    }

    std::filesystem::path root_;
    std::vector<std::string> skipTop_;
    const std::atomic<bool>& halt_;       // the watcher is going away
    std::map<int, std::string> folders_;  // watch descriptor -> folder
    int fd_ = -1;
    int stop_ = -1;
};

// NFS, SMB, CIFS, FUSE: changes made by another machine raise no event.
bool network_drive(const std::filesystem::path& root) {
    struct statfs disk{};
    if (statfs(root.c_str(), &disk) != 0) return true;
    switch (static_cast<std::uint32_t>(disk.f_type)) {
        case 0x6969u:      // NFS
        case 0x517Bu:      // SMB
        case 0xFF534D42u:  // CIFS
        case 0xFE534D42u:  // SMB2
        case 0x65735546u:  // FUSE
        case 0x01021997u:  // 9p (WSL's Windows drives)
            return true;
        default: return false;
    }
}

}  // namespace

std::unique_ptr<Notifier> make_notifier(const std::filesystem::path& root, const std::vector<std::string>& skipTop,
                                        const std::atomic<bool>& stop, std::string& why) {
    // The real folder: a watch does not follow a link (IN_DONT_FOLLOW), and a project may be opened through one.
    std::error_code ec;
    const std::filesystem::path real = std::filesystem::canonical(root, ec);
    if (ec) {
        why = "its real path cannot be read: " + ec.message();
        return nullptr;
    }
    if (network_drive(real)) {
        why = "it is on a network drive, where another machine's changes are not told";
        return nullptr;
    }
    auto n = std::make_unique<Inotify>(real, skipTop, stop);
    if (!n->open(why)) return nullptr;
    return n;
}

}  // namespace fa::watch

#endif
