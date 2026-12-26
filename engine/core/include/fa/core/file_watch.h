// Tells that files changed, without the caller looking at them: FSEvents (macOS), inotify (Linux) or ReadDirectoryChangesW
// (Windows) on a thread of its own, and a plain poll on that same thread where there is none (web, mobile, a network drive,
// a watch limit). The caller takes the changes when it wants them and is told once per batch (`wake`). Nothing here runs on
// the caller's thread but take(), pending() and flush().
#pragma once

#include <cstdint>
#include <filesystem>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <vector>

namespace fa {

struct FileChange {
    std::string
        path;  // relative to `WatchOptions::root` with forward slashes; a file of `files` keeps its absolute path
    std::int64_t time = 0;  // fs::host_modified_time of the file; -1: it is gone
};

struct WatchOptions {
    // Every file below it; empty: only `files`. A link to a folder is entered at the first level only (the tree is then
    // polled), one further down is not.
    std::filesystem::path root;
    // Folders directly under `root` that are not looked at, besides the ones whose name starts with a dot.
    std::vector<std::string> skipTop;
    // Single files anywhere else (user settings, the installed program). They are polled every `filePollSeconds`.
    std::vector<std::filesystem::path> files;
    // What the caller knows already (relative path -> time). The first scan reports what differs from it; unset: the
    // first scan reports nothing.
    std::optional<std::map<std::string, std::int64_t>> baseline;
    // With a baseline that lists only some folders directly under `root`: their names. What is elsewhere is remembered
    // by the first scan and not reported. Empty: the baseline speaks for the whole tree.
    std::vector<std::string> baselineFolders;
    std::function<void()> wake;  // any thread, after a batch of changes is ready for take()
    bool forcePoll = false;      // no system notifications (tests; also the fallback)
    double quietSeconds = 0.1;   // a batch ends when nothing more changed for this long
    double maxSeconds = 1.0;     // and at the latest this long after its first change
    double pollSeconds = 0.25;   // the poll of the whole tree where there are no notifications, at its fastest
    double filePollSeconds = 0.25;
    double retrySeconds =
        5.0;  // without notifications they are asked for again after this, then twice as long each time
};

class FileWatcher {
public:
    // Starts the thread. It never fails: without notifications it polls.
    static std::unique_ptr<FileWatcher> start(WatchOptions options);
    virtual ~FileWatcher() = default;  // stops the thread

    // True when take() has something. Cheap (an atomic): a loop may ask every frame.
    virtual bool pending() const = 0;
    // The changes since the last take(), sorted by path, one per path (the latest state).
    virtual std::vector<FileChange> take() = 0;
    // Scans everything now on the calling thread, so what changed is in take() when this returns (tests, "reload now").
    virtual void flush() = 0;
    // "fsevents", "inotify", "windows" or "poll": what tells it of changes now.
    virtual const char* backend() const = 0;
};

}  // namespace fa
