// macOS: FSEvents with one event per file, delivered on a queue of its own. iOS has no FSEvents: the watcher polls there.
#include <TargetConditionals.h>

#include "file_watch_native.h"

#if TARGET_OS_OSX

#include <CoreServices/CoreServices.h>
#include <dispatch/dispatch.h>
#include <sys/mount.h>
#include <sys/param.h>

#include <chrono>
#include <condition_variable>
#include <mutex>
#include <system_error>

#include "fa/core/fs.h"

namespace fa::watch {

namespace {

class FsEvents final : public Notifier {
public:
    explicit FsEvents(std::string root) : root_(std::move(root)) {}

    ~FsEvents() override {
        if (stream_) {
            FSEventStreamStop(stream_);
            FSEventStreamInvalidate(stream_);
            FSEventStreamRelease(stream_);
        }
        if (queue_) {
            dispatch_sync(queue_, ^{
                          });  // a callback that was running is over before `this` goes
            dispatch_release(queue_);
        }
    }

    bool open() {
        CFStringRef path = CFStringCreateWithCString(kCFAllocatorDefault, root_.c_str(), kCFStringEncodingUTF8);
        if (!path) return false;
        const void* paths[] = {path};
        CFArrayRef list = CFArrayCreate(kCFAllocatorDefault, paths, 1, &kCFTypeArrayCallBacks);
        CFRelease(path);
        if (!list) return false;
        FSEventStreamContext context{};
        context.info = this;
        stream_ = FSEventStreamCreate(
            kCFAllocatorDefault, &FsEvents::on_events, &context, list, kFSEventStreamEventIdSinceNow, 0.05,
            kFSEventStreamCreateFlagFileEvents | kFSEventStreamCreateFlagNoDefer | kFSEventStreamCreateFlagWatchRoot);
        CFRelease(list);
        if (!stream_) return false;
        queue_ = dispatch_queue_create("fa.watch", DISPATCH_QUEUE_SERIAL);
        FSEventStreamSetDispatchQueue(stream_, queue_);
        if (FSEventStreamStart(stream_)) return true;
        FSEventStreamInvalidate(stream_);
        FSEventStreamRelease(stream_);
        stream_ = nullptr;
        return false;
    }

    bool wait(double seconds, std::vector<Dirty>& out) override {
        std::unique_lock<std::mutex> lock(mutex_);
        const auto ready = [this] { return interrupted_ || broken_ || !dirty_.empty(); };
        if (seconds < 0.0)
            changed_.wait(lock, ready);
        else
            changed_.wait_for(lock, std::chrono::duration<double>(seconds), ready);
        out.insert(out.end(), dirty_.begin(), dirty_.end());
        dirty_.clear();
        interrupted_ = false;
        return !broken_;
    }

    void interrupt() override {
        {
            std::lock_guard<std::mutex> lock(mutex_);
            interrupted_ = true;
        }
        changed_.notify_all();
    }

    const char* name() const override { return "fsevents"; }

private:
    static void on_events(ConstFSEventStreamRef, void* info, std::size_t count, void* paths,
                          const FSEventStreamEventFlags flags[], const FSEventStreamEventId[]) {
        static_cast<FsEvents*>(info)->add(count, static_cast<char**>(paths), flags);
    }

    void add(std::size_t count, char** paths, const FSEventStreamEventFlags flags[]) {
        {
            std::lock_guard<std::mutex> lock(mutex_);
            for (std::size_t i = 0; i < count; ++i) {
                const FSEventStreamEventFlags f = flags[i];
                if (f & kFSEventStreamEventFlagRootChanged) {
                    broken_ = true;
                    continue;
                }
                std::string path = paths[i];
                while (path.size() > 1 && path.back() == '/') path.pop_back();
                Dirty d;
                // Events lost, or a path that is not below the root as it was written: everything is looked at again.
                const bool lost = f & (kFSEventStreamEventFlagUserDropped | kFSEventStreamEventFlagKernelDropped);
                const bool under = path.size() >= root_.size() && path.compare(0, root_.size(), root_) == 0 &&
                                   (path.size() == root_.size() || path[root_.size()] == '/');
                if (lost || !under) {
                    d.recursive = true;
                } else {
                    d.path = path.size() == root_.size() ? std::string() : path.substr(root_.size() + 1);
                    d.recursive =
                        (f & kFSEventStreamEventFlagMustScanSubDirs) != 0 ||
                        ((f & kFSEventStreamEventFlagItemIsDir) != 0 &&
                         (f & (kFSEventStreamEventFlagItemCreated | kFSEventStreamEventFlagItemRenamed)) != 0);
                    d.renamed = (f & kFSEventStreamEventFlagItemRenamed) != 0;
                }
                dirty_.push_back(std::move(d));
            }
        }
        changed_.notify_all();
    }

    std::string root_;  // the real path, as FSEvents reports it
    FSEventStreamRef stream_ = nullptr;
    dispatch_queue_t queue_ = nullptr;
    std::mutex mutex_;
    std::condition_variable changed_;
    std::vector<Dirty> dirty_;
    bool interrupted_ = false;
    bool broken_ = false;
};

}  // namespace

std::unique_ptr<Notifier> make_notifier(const std::filesystem::path& root, const std::vector<std::string>&,
                                        const std::atomic<bool>&, std::string& why) {
    std::error_code ec;
    const std::filesystem::path real = std::filesystem::canonical(root, ec);
    if (ec) {
        why = "its real path cannot be read: " + ec.message();
        return nullptr;
    }
    struct statfs disk{};
    if (statfs(real.c_str(), &disk) != 0 || !(disk.f_flags & MNT_LOCAL)) {
        why = "it is on a network drive, where another machine's changes are not told";
        return nullptr;
    }
    auto n = std::make_unique<FsEvents>(fs::path_to_utf8(real));
    if (!n->open()) {
        why = "FSEvents did not start";
        return nullptr;
    }
    return n;
}

}  // namespace fa::watch

#else

namespace fa::watch {
std::unique_ptr<Notifier> make_notifier(const std::filesystem::path&, const std::vector<std::string>&,
                                        const std::atomic<bool>&, std::string& why) {
    why = "this system has no file notifications";
    return nullptr;
}
}  // namespace fa::watch

#endif
