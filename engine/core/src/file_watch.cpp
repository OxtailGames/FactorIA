#include "fa/core/file_watch.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <mutex>
#include <set>
#include <system_error>
#include <thread>
#include <utility>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "file_watch_native.h"

namespace fa {

namespace stdfs = std::filesystem;

namespace watch {
bool skipped_folder(const std::string& name, const std::vector<std::string>& skipTop) {
    if (!name.empty() && name[0] == '.') return true;
    return std::find(skipTop.begin(), skipTop.end(), name) != skipTop.end();
}

double poll_interval(double base, double lastScanSeconds) {
    // 0.5 % of one CPU; two minutes at most, however slow the disk.
    return std::min(std::max(base, 200.0 * lastScanSeconds), std::max(base, 120.0));
}
}  // namespace watch

#if !defined(__APPLE__) && !(defined(__linux__) && !defined(__ANDROID__)) && !defined(_WIN32)
namespace watch {
std::unique_ptr<Notifier> make_notifier(const stdfs::path&, const std::vector<std::string>&, const std::atomic<bool>&,
                                        std::string& why) {
    why = "this system has no file notifications";
    return nullptr;
}
}  // namespace watch
#endif

namespace {

using Clock = std::chrono::steady_clock;

double seconds_between(Clock::time_point from, Clock::time_point to) {
    return std::chrono::duration<double>(to - from).count();
}

// A symbolic link, or a Windows junction: symlink_status of a plain file or folder names it as itself.
bool is_link(const stdfs::directory_entry& entry) {
    std::error_code ec;
    const stdfs::file_type type = entry.symlink_status(ec).type();
    return !ec && type != stdfs::file_type::directory && type != stdfs::file_type::regular;
}

// A folder of `root` that is a link: fs::list enters it, and the system's notifications do not see what is behind it.
bool has_linked_folder(const stdfs::path& root, const std::vector<std::string>& skipTop) {
    std::error_code ec;
    for (stdfs::directory_iterator it(fs::os_path(root), ec); !ec && it != stdfs::directory_iterator();
         it.increment(ec)) {
        std::error_code type;
        if (it->is_directory(type) && is_link(*it) &&
            !watch::skipped_folder(fs::path_to_utf8(it->path().filename()), skipTop))
            return true;
    }
    return false;
}

constexpr int kMaxDepth = 64;  // a junction the check above misses ends here, not in a loop

// One look per path: a folder named many times (Windows names it for every file written in it) is listed once, and what
// lies below a path that is walked whole anyway is not looked at by itself.
std::vector<watch::Dirty> joined(const std::vector<watch::Dirty>& batch) {
    std::map<std::string, watch::Dirty> paths;
    for (const watch::Dirty& d : batch) {
        const auto [it, added] = paths.emplace(d.path, d);
        if (added) continue;
        it->second.recursive = it->second.recursive || d.recursive;
        it->second.renamed = it->second.renamed || d.renamed;
    }
    if (const auto top = paths.find(std::string()); top != paths.end() && top->second.recursive) return {top->second};
    std::vector<watch::Dirty> out;
    out.reserve(paths.size());
    for (const auto& [path, d] : paths) {
        bool covered = false;
        for (std::size_t at = path.find('/'); at != std::string::npos && !covered; at = path.find('/', at + 1)) {
            const auto above = paths.find(path.substr(0, at));
            covered = above != paths.end() && above->second.recursive;
        }
        if (!covered) out.push_back(d);
    }
    return out;
}

// What the looks of one batch share.
struct Batch {
    std::map<std::string, std::set<std::string>> listings;  // folder -> the names in it, as spelled
    std::set<std::string> relisted;                         // folders walked again for a spelling that is gone
};

// What is on disk, as the watcher last saw it. All of it is relative to the root, forward slashes.
struct Snapshot {
    std::map<std::string, std::int64_t> files;
    std::set<std::string> folders;
    std::set<std::string> links;  // files that are links: the system says nothing when what they point at changes
};

class Watcher final : public FileWatcher {
public:
    explicit Watcher(WatchOptions options, std::unique_ptr<watch::Notifier> given = nullptr,
                     std::function<void()> begin = {})
        : o_(std::move(options)), begin_(std::move(begin)) {
        if (o_.baseline) snapshot_.files = *o_.baseline;
        if (given) set_notifier(std::move(given));
    }

    ~Watcher() override {
        {
            std::lock_guard<std::mutex> lock(sleepMutex_);  // so the poll's wait does not miss it
            stop_ = true;
        }
        sleep_.notify_all();
        {
            std::lock_guard<std::mutex> lock(notifierMutex_);
            if (notifier_) notifier_->interrupt();
        }
        if (thread_.joinable()) thread_.join();
    }

    void run_thread() {
        thread_ = std::thread([this] { run(); });
    }

    bool pending() const override { return pending_.load(std::memory_order_acquire); }

    std::vector<FileChange> take() override {
        std::lock_guard<std::mutex> lock(outMutex_);
        pending_.store(false, std::memory_order_release);
        std::vector<FileChange> out;
        out.reserve(changes_.size());
        for (auto& [path, time] : changes_) out.push_back({path, time});
        changes_.clear();
        return out;
    }

    void flush() override {
        std::lock_guard<std::mutex> lock(scanMutex_);
        start_scan_locked();
        std::map<std::string, std::int64_t> found;
        scan_all(found);
        poll_files(found, false);
        publish(found);
    }

    const char* backend() const override { return backend_.load(std::memory_order_acquire); }

    std::size_t scans() const { return scans_.load(std::memory_order_acquire); }

private:
    // ---------------------------------------------------------------------------------------- scanning (scanMutex_ held)
    // The first scan remembers what is there; with a baseline it also reports what differs from it.
    void start_scan_locked() {
        if (started_) return;
        started_ = true;
        std::map<std::string, std::int64_t> found;
        poll_files(found, true);  // the files of `files` have no baseline: the first look remembers them
        scan_all(found);
        if (!o_.baseline) return;
        if (!o_.baselineFolders.empty()) {
            for (auto it = found.begin(); it != found.end();) {
                const std::string top = it->first.substr(0, it->first.find('/'));
                const bool known =
                    top.size() < it->first.size() &&
                    std::find(o_.baselineFolders.begin(), o_.baselineFolders.end(), top) != o_.baselineFolders.end();
                it = known ? std::next(it) : found.erase(it);
            }
        }
        publish(found);
    }

    stdfs::path host(const std::string& rel) const { return rel.empty() ? o_.root : o_.root / fs::path_from_utf8(rel); }

    static std::string child(const std::string& dir, const std::string& name) {
        return dir.empty() ? name : dir + "/" + name;
    }

    void set_file(const std::string& rel, std::int64_t time, std::map<std::string, std::int64_t>& found) {
        auto [it, added] = snapshot_.files.emplace(rel, time);
        if (!added && it->second == time) return;
        it->second = time;
        found[rel] = time;
    }

    void drop_file(const std::string& rel, std::map<std::string, std::int64_t>& found) {
        snapshot_.links.erase(rel);
        if (snapshot_.files.erase(rel)) found[rel] = -1;
    }

    // Everything known under `dir` ("" the whole tree) is gone.
    void drop_tree(const std::string& dir, std::map<std::string, std::int64_t>& found) {
        const std::string prefix = dir.empty() ? std::string() : dir + "/";
        for (auto it = snapshot_.files.lower_bound(prefix);
             it != snapshot_.files.end() && it->first.compare(0, prefix.size(), prefix) == 0;) {
            found[it->first] = -1;
            snapshot_.links.erase(it->first);
            it = snapshot_.files.erase(it);
        }
        for (auto it = snapshot_.folders.lower_bound(prefix);
             it != snapshot_.folders.end() && it->compare(0, prefix.size(), prefix) == 0;)
            it = snapshot_.folders.erase(it);
        if (!dir.empty()) snapshot_.folders.erase(dir);
    }

    // The direct content of `dir`; folders not seen before are scanned whole, `deep` scans every one of them.
    void scan_folder(const std::string& dir, bool deep, std::map<std::string, std::int64_t>& found) {
        if (stopping()) return;  // closing does not wait for the whole tree; nothing of a cut walk is published
        scans_.fetch_add(1, std::memory_order_release);
        std::error_code ec;
        stdfs::directory_iterator it(fs::os_path(host(dir)), stdfs::directory_options::skip_permission_denied, ec);
        if (ec) {
            drop_tree(dir, found);
            return;
        }
        if (!dir.empty()) snapshot_.folders.insert(dir);
        std::set<std::string> files, folders;
        for (; !ec && it != stdfs::directory_iterator(); it.increment(ec)) {
            const stdfs::directory_entry& entry = *it;
            const std::string name = fs::path_to_utf8(entry.path().filename());
            const std::string rel = child(dir, name);
            std::error_code type;
            if (entry.is_directory(type)) {
                // A folder of the root that is a link is entered, as fs::list does; one further down is not.
                if (dir.empty() ? watch::skipped_folder(name, o_.skipTop) : is_link(entry)) continue;
                if (std::count(rel.begin(), rel.end(), '/') >= kMaxDepth) continue;
                folders.insert(rel);
                if (deep || !snapshot_.folders.count(rel)) scan_folder(rel, true, found);
                continue;
            }
            if (!entry.is_regular_file(type)) continue;
            files.insert(rel);
            if (is_link(entry))
                snapshot_.links.insert(rel);
            else
                snapshot_.links.erase(rel);
            set_file(rel, fs::host_modified_time(entry.path()), found);
        }
        // What was there and is not: the direct files, then the folders with all below them.
        const std::string prefix = dir.empty() ? std::string() : dir + "/";
        std::vector<std::string> gone;
        for (auto f = snapshot_.files.lower_bound(prefix);
             f != snapshot_.files.end() && f->first.compare(0, prefix.size(), prefix) == 0; ++f)
            if (f->first.find('/', prefix.size()) == std::string::npos && !files.count(f->first))
                gone.push_back(f->first);
        for (const std::string& f : gone) drop_file(f, found);
        gone.clear();
        for (auto f = snapshot_.folders.lower_bound(prefix);
             f != snapshot_.folders.end() && f->compare(0, prefix.size(), prefix) == 0; ++f)
            if (f->find('/', prefix.size()) == std::string::npos && !folders.count(*f)) gone.push_back(*f);
        for (const std::string& f : gone) drop_tree(f, found);
    }

    void scan_all(std::map<std::string, std::int64_t>& found) {
        if (o_.root.empty()) return;
        // A baseline knows files and no folders: the deep scan finds them all, and drops what the baseline had and is not there.
        std::map<std::string, std::int64_t> before = snapshot_.files;
        scan_folder("", true, found);
        // Files of a baseline under a folder that no longer exists were never listed as folders.
        for (const auto& [rel, time] : before) {
            if (stopping()) return;
            std::error_code ec;
            if (snapshot_.files.count(rel) && !stdfs::is_regular_file(fs::os_path(host(rel)), ec))
                drop_file(rel, found);
        }
    }

    static std::string parent_of(const std::string& rel) {
        const std::size_t slash = rel.rfind('/');
        return slash == std::string::npos ? std::string() : rel.substr(0, slash);
    }

    // Whether the folder lists the path's last name as written: after a rename of its case alone, the old name still
    // opens on macOS and Windows.
    bool spelled(const std::string& rel, Batch& batch) const {
        const std::string dir = parent_of(rel);
        auto found = batch.listings.find(dir);
        if (found == batch.listings.end()) {
            std::set<std::string> names;
            std::error_code ec;
            for (stdfs::directory_iterator it(fs::os_path(host(dir)), ec); !ec && it != stdfs::directory_iterator();
                 it.increment(ec))
                names.insert(fs::path_to_utf8(it->path().filename()));
            if (ec) return true;  // cannot tell: looked at as usual
            found = batch.listings.emplace(dir, std::move(names)).first;
        }
        return found->second.count(rel.substr(dir.empty() ? 0 : dir.size() + 1)) != 0;
    }

    void look_at(const watch::Dirty& d, Batch& batch, std::map<std::string, std::int64_t>& found) {
        if (!d.path.empty()) {
            const std::string top = d.path.substr(0, d.path.find('/'));
            // Only a folder is skipped by its name: a file of that name at the top is watched.
            std::error_code ec;
            if (watch::skipped_folder(top, o_.skipTop) &&
                (top.size() < d.path.size() || stdfs::is_directory(fs::os_path(host(top)), ec)))
                return;
        }
        std::error_code ec;
        const stdfs::path file = fs::os_path(host(d.path));
        const stdfs::file_status status = stdfs::status(file, ec);
        if (d.renamed && !d.path.empty() && stdfs::exists(status) && !spelled(d.path, batch)) {
            const std::string dir = parent_of(d.path);
            if (batch.relisted.insert(dir).second) scan_folder(dir, false, found);
            return;
        }
        if (stdfs::is_directory(status)) {
            std::error_code link;
            if (!d.path.empty() && stdfs::is_symlink(file, link)) return;
            if (snapshot_.files.count(d.path)) drop_file(d.path, found);
            // A folder whose parents are not known yet: scanned whole, so nothing in it is missed.
            const bool known = d.path.empty() || snapshot_.folders.count(d.path);
            scan_folder(d.path, d.recursive || !known, found);
        } else if (stdfs::is_regular_file(status)) {
            std::error_code link;
            if (stdfs::is_symlink(file, link))
                snapshot_.links.insert(d.path);
            else
                snapshot_.links.erase(d.path);
            if (snapshot_.folders.count(d.path)) drop_tree(d.path, found);
            set_file(d.path, fs::host_modified_time(host(d.path)), found);
        } else {
            drop_file(d.path, found);
            drop_tree(d.path, found);
        }
    }

    // The files watched one by one, and the links of the tree.
    void poll_files(std::map<std::string, std::int64_t>& found, bool remember) {
        for (const stdfs::path& f : o_.files) {
            const std::string name = fs::path_to_utf8(f);
            const std::int64_t time = fs::host_modified_time(f);
            auto [it, added] = outside_.emplace(name, time);
            if (!added && it->second == time) continue;
            it->second = time;
            if (!remember) found[name] = time;
        }
        if (remember) return;
        std::vector<std::string> gone;
        for (const std::string& rel : snapshot_.links) {
            const std::int64_t time = fs::host_modified_time(host(rel));
            if (time < 0)
                gone.push_back(rel);
            else
                set_file(rel, time, found);
        }
        for (const std::string& rel : gone) drop_file(rel, found);
    }

    void publish(const std::map<std::string, std::int64_t>& found) {
        if (found.empty() || stopping()) return;
        {
            std::lock_guard<std::mutex> lock(outMutex_);
            for (const auto& [path, time] : found) changes_[path] = time;
            pending_.store(true, std::memory_order_release);
        }
        if (o_.wake) o_.wake();
    }

    // ------------------------------------------------------------------------------------------------------- the thread
    void set_notifier(std::unique_ptr<watch::Notifier> n) {
        std::lock_guard<std::mutex> lock(notifierMutex_);
        notifier_ = std::move(n);
        backend_.store(notifier_ ? notifier_->name() : "poll", std::memory_order_release);
    }

    bool stopping() const { return stop_.load(std::memory_order_acquire); }

    // The system's notifications for the root, when they can be had. `why` stays empty while there is no root.
    std::unique_ptr<watch::Notifier> open_notifier(std::string& why) const {
        std::error_code ec;
        if (!stdfs::is_directory(o_.root, ec)) return nullptr;
        if (has_linked_folder(o_.root, o_.skipTop)) {
            why = "a folder in it is a link, which notifications do not follow";
            return nullptr;
        }
        return watch::make_notifier(o_.root, o_.skipTop, stop_, why);
    }

    void run() {
        const bool mayNotify = !o_.forcePoll && !o_.root.empty();
        double retryAfter = o_.retrySeconds;
        Clock::time_point tried{};
        bool told = false;  // why it polls is said once
        int refusals = 0;   // in a row
        auto try_notifier = [&] {
            const Clock::time_point began = Clock::now();
            std::string why;
            std::unique_ptr<watch::Notifier> n = open_notifier(why);
            tried = Clock::now();
            // Twice as long after each refusal, five minutes at most: a try walks the tree, and on Linux it takes the
            // watches that are left from every other program meanwhile.
            ++refusals;
            retryAfter = std::clamp(std::max(o_.retrySeconds * double(1 << std::clamp(refusals - 1, 0, 16)),
                                             200.0 * seconds_between(began, tried)),
                                    o_.retrySeconds, std::max(o_.retrySeconds, 300.0));
            if (n) {
                refusals = 0;
                set_notifier(std::move(n));
                return true;
            }
            if (!why.empty() && !told && !stopping()) {
                FA_WARN("watch", "Looking at the files of {} again and again to see changes, which costs more: {}",
                        fs::path_to_utf8(o_.root), why);
                told = true;
            }
            return false;
        };
        // The notifier starts before the first scan: a change in between is told, not lost.
        if (begin_) begin_();
        const bool opened = mayNotify && !notifier_ && try_notifier();
        double interval = o_.pollSeconds;
        {
            std::lock_guard<std::mutex> lock(scanMutex_);
            const Clock::time_point began = Clock::now();
            const bool flushed = started_;
            start_scan_locked();
            if (flushed && opened) {
                // A flush() did the first scan before there were notifications: a change in between is told by neither.
                std::map<std::string, std::int64_t> found;
                scan_all(found);
                publish(found);
            }
            interval = watch::poll_interval(o_.pollSeconds, seconds_between(began, Clock::now()));
        }
        std::vector<watch::Dirty> dirty;
        Clock::time_point first{}, last{}, polled = Clock::now(), walked = Clock::now();
        while (!stopping()) {
            bool extra = !o_.files.empty();
            {
                std::lock_guard<std::mutex> lock(scanMutex_);
                extra = extra || !snapshot_.links.empty();
            }
            if (notifier_) {
                double timeout = -1.0;
                const Clock::time_point now = Clock::now();
                if (!dirty.empty())
                    timeout = std::max(0.0, std::min(o_.quietSeconds - seconds_between(last, now),
                                                     o_.maxSeconds - seconds_between(first, now)));
                if (extra) {
                    const double next = std::max(0.0, o_.filePollSeconds - seconds_between(polled, now));
                    timeout = timeout < 0.0 ? next : std::min(timeout, next);
                }
                const std::size_t before = dirty.size();
                if (!notifier_->wait(timeout, dirty)) {
                    if (stopping()) break;
                    FA_WARN("watch", "The system's file notifications stopped for {}: looking at the files instead",
                            fs::path_to_utf8(o_.root));
                    set_notifier(nullptr);
                    dirty.clear();
                    tried = Clock::now();
                    retryAfter = o_.retrySeconds;
                    continue;
                }
                if (stopping()) break;
                const Clock::time_point woke = Clock::now();
                if (dirty.size() > before) {
                    if (before == 0) first = woke;
                    last = woke;
                }
                const bool batchDone = !dirty.empty() && (seconds_between(last, woke) >= o_.quietSeconds ||
                                                          seconds_between(first, woke) >= o_.maxSeconds);
                const bool pollDue = extra && seconds_between(polled, woke) >= o_.filePollSeconds;
                if (!batchDone && !pollDue) continue;
                std::lock_guard<std::mutex> lock(scanMutex_);
                std::map<std::string, std::int64_t> found;
                if (batchDone) {
                    Batch batch;
                    for (const watch::Dirty& d : joined(dirty)) look_at(d, batch, found);
                    dirty.clear();
                }
                if (pollDue) {
                    polled = woke;
                    poll_files(found, false);
                }
                publish(found);
            } else {
                double step = o_.root.empty() ? o_.filePollSeconds : interval;
                if (extra) step = std::min(step, o_.filePollSeconds);
                if (mayNotify) step = std::min(step, std::max(0.0, retryAfter - seconds_between(tried, Clock::now())));
                {
                    std::unique_lock<std::mutex> lock(sleepMutex_);
                    if (sleep_.wait_for(lock, std::chrono::duration<double>(step), [this] { return stopping(); }))
                        break;
                }
                // Notifications that came back miss what happened before them: one walk now covers it.
                const bool back = mayNotify && seconds_between(tried, Clock::now()) >= retryAfter && try_notifier();
                std::lock_guard<std::mutex> lock(scanMutex_);
                std::map<std::string, std::int64_t> found;
                const Clock::time_point now = Clock::now();
                if (seconds_between(polled, now) >= o_.filePollSeconds * 0.9) {
                    polled = now;
                    poll_files(found, false);
                }
                if (back || seconds_between(walked, now) >= interval * 0.9) {
                    scan_all(found);
                    walked = Clock::now();
                    interval = watch::poll_interval(o_.pollSeconds, seconds_between(now, walked));
                }
                publish(found);
            }
        }
        set_notifier(nullptr);
    }

    WatchOptions o_;
    std::function<void()> begin_;  // tests: what the thread does first
    std::thread thread_;
    std::mutex scanMutex_;  // snapshot_, outside_, started_
    Snapshot snapshot_;
    std::map<std::string, std::int64_t> outside_;
    bool started_ = false;
    std::mutex outMutex_;  // changes_
    std::map<std::string, std::int64_t> changes_;
    std::atomic<bool> pending_{false};
    std::mutex notifierMutex_;  // notifier_ against interrupt()
    std::unique_ptr<watch::Notifier> notifier_;
    std::atomic<const char*> backend_{"poll"};
    std::mutex sleepMutex_;
    std::condition_variable sleep_;
    std::atomic<bool> stop_{false};
    std::atomic<std::size_t> scans_{0};  // folders listed by a walk
};

}  // namespace

std::unique_ptr<FileWatcher> watch::start_with(WatchOptions options, std::unique_ptr<Notifier> notifier,
                                               std::function<void()> begin) {
    auto watcher = std::make_unique<Watcher>(std::move(options), std::move(notifier), std::move(begin));
    watcher->run_thread();
    return watcher;
}

std::size_t watch::folder_scans(const FileWatcher& watcher) { return static_cast<const Watcher&>(watcher).scans(); }

std::unique_ptr<FileWatcher> FileWatcher::start(WatchOptions options) {
    auto watcher = std::make_unique<Watcher>(std::move(options));
    watcher->run_thread();
    return watcher;
}

}  // namespace fa
