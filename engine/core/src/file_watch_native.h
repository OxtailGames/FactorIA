// The part of a FileWatcher that the operating system provides: it says which paths may have changed. file_watch.cpp looks
// at them; a backend never reads the files.
#pragma once

#include <filesystem>
#include <memory>
#include <string>
#include <vector>

namespace fa::watch {

struct Dirty {
    std::string path;        // relative to the root, forward slashes; "" is the root itself
    bool recursive = false;  // when it is a folder, everything below it may have changed (moved in, events lost)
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

// Null where there are no notifications, on a network drive, or when the system refuses (the caller polls).
// `root` is an existing folder. `skipTop` as WatchOptions::skipTop: not watched where the system watches folder by folder.
std::unique_ptr<Notifier> make_notifier(const std::filesystem::path& root, const std::vector<std::string>& skipTop);

// True for a top-level folder name that is not looked at.
bool skipped_folder(const std::string& name, const std::vector<std::string>& skipTop);

}  // namespace fa::watch
