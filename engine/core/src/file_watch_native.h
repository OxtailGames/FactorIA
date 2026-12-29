// The part of a FileWatcher that the operating system provides: it says which paths may have changed. file_watch.cpp looks
// at them; a backend never reads the files.
#pragma once

#include <atomic>
#include <cstddef>
#include <filesystem>
#include <functional>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/file_watch.h"

namespace fa::watch {

struct Dirty {
    std::string path;        // relative to the root, forward slashes; "" is the root itself
    bool recursive = false;  // when it is a folder, everything below it may have changed (moved in, events lost)
    bool renamed = false;    // a rename named it: where case does not count, the old spelling still opens
};

class Notifier {
public:
    virtual ~Notifier() = default;
    // Blocks until something changed, interrupt() was called or `seconds` passed (< 0: no limit), and appends to `out`.
    // False: it cannot go on (the root went away, the watch limit), and the caller polls instead.
    virtual bool wait(double seconds, std::vector<Dirty>& out) = 0;
    virtual void interrupt() = 0;  // any thread
    virtual const char* name() const = 0;
};

// Null where there are no notifications, on a network drive, or when the system refuses (the caller polls); `why` then
// says the cause and what can be done. `root` is an existing folder. `skipTop` as WatchOptions::skipTop: not watched
// where the system watches folder by folder. `stop` is looked at where setting up takes a walk of the tree.
std::unique_ptr<Notifier> make_notifier(const std::filesystem::path& root, const std::vector<std::string>& skipTop,
                                        const std::atomic<bool>& stop, std::string& why);

// True for a top-level folder name that is not looked at.
bool skipped_folder(const std::string& name, const std::vector<std::string>& skipTop);

// Seconds between two walks of a tree that is polled: `base` at least, 200 times what the last walk took, two minutes at most.
double poll_interval(double base, double lastScanSeconds);

// For tests: a watcher that is told of changes by `notifier` (null: the system's), whose thread calls `begin` before
// anything else, and the folders it has listed so far (`watcher` is one of FileWatcher::start or of this).
std::unique_ptr<FileWatcher> start_with(WatchOptions options, std::unique_ptr<Notifier> notifier,
                                        std::function<void()> begin = {});
std::size_t folder_scans(const FileWatcher& watcher);

}  // namespace fa::watch
