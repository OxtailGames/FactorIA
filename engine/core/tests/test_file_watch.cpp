// fa::FileWatcher: what changed on disk, told once per batch, with the system's notifications and with the plain poll.
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <filesystem>
#include <fstream>
#include <future>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

#include <doctest.h>

#include "fa/core/file_watch.h"
#include "fa/core/fs.h"

#include "../src/file_watch_native.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct Tree {
    stdfs::path dir = fs::make_temp_dir("fa_watch").value();
    ~Tree() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    stdfs::path at(const char* rel) const { return dir / fs::path_from_utf8(rel); }
    void write(const char* rel, const std::string& text) const {
        stdfs::create_directories(at(rel).parent_path());
        std::ofstream(at(rel), std::ios::binary) << text;
    }
};

// Takes batches until every path of `want` was seen with its expected presence. The limit is only reached by a failure: the
// poll waits 200 times what its last look took (watch::poll_interval), two minutes at most, so one look that a loaded
// machine stops for 60 ms puts the next one 12 s away.
std::map<std::string, bool> seen_until(FileWatcher& w, const std::map<std::string, bool>& want) {
    std::map<std::string, bool> seen;  // path -> exists
    const auto limit = std::chrono::steady_clock::now() + std::chrono::seconds(130);
    for (;;) {
        for (const FileChange& c : w.take()) seen[c.path] = c.time >= 0;
        bool all = true;
        for (const auto& [path, exists] : want) {
            const auto it = seen.find(path);
            all = all && it != seen.end() && it->second == exists;
        }
        if (all || std::chrono::steady_clock::now() > limit) return seen;
        std::this_thread::sleep_for(std::chrono::milliseconds(10));
    }
}

void check_seen(FileWatcher& w, const std::map<std::string, bool>& want) {
    const std::map<std::string, bool> seen = seen_until(w, want);
    for (const auto& [path, exists] : want) {
        CAPTURE(path);
        REQUIRE(seen.count(path) == 1);
        CHECK(seen.at(path) == exists);
    }
}

// The first scan and the notifications start on the watcher's thread: a file written before them would be part of the
// scan and never reported. Waits for the backend (10 s: far above what a system takes), then scans here.
void ready(FileWatcher& w, const char* backend) {
    const auto limit = std::chrono::steady_clock::now() + std::chrono::seconds(10);
    while (std::string(w.backend()) != backend && std::chrono::steady_clock::now() < limit)
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
    CHECK(std::string(w.backend()) == backend);
    w.flush();
}

const char* system_backend() {
#if defined(__APPLE__)
    return "fsevents";
#elif defined(_WIN32)
    return "windows";
#else
    return "inotify";
#endif
}

// Windows refuses to rename a folder while something lists it (the poll does, now and then).
void rename_when_free(const stdfs::path& from, const stdfs::path& to) {
    const auto limit = std::chrono::steady_clock::now() + std::chrono::seconds(10);
    std::error_code ec;
    for (stdfs::rename(from, to, ec); ec && std::chrono::steady_clock::now() < limit; stdfs::rename(from, to, ec))
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
    REQUIRE(!ec);
}

// Says what a test gives it.
class GivenNotices final : public watch::Notifier {
public:
    struct Box {
        std::mutex mutex;
        std::condition_variable changed;
        std::vector<watch::Dirty> dirty;
        bool interrupted = false;
        void give(std::vector<watch::Dirty> batch) {
            {
                std::lock_guard<std::mutex> lock(mutex);
                dirty = std::move(batch);
            }
            changed.notify_all();
        }
    };
    explicit GivenNotices(std::shared_ptr<Box> box) : box_(std::move(box)) {}
    bool wait(double seconds, std::vector<watch::Dirty>& out) override {
        std::unique_lock<std::mutex> lock(box_->mutex);
        const auto told = [this] { return box_->interrupted || !box_->dirty.empty(); };
        if (seconds < 0.0)
            box_->changed.wait(lock, told);
        else
            box_->changed.wait_for(lock, std::chrono::duration<double>(seconds), told);
        out.insert(out.end(), box_->dirty.begin(), box_->dirty.end());
        box_->dirty.clear();
        return true;
    }
    void interrupt() override {
        {
            std::lock_guard<std::mutex> lock(box_->mutex);
            box_->interrupted = true;
        }
        box_->changed.notify_all();
    }
    const char* name() const override { return "given"; }

private:
    std::shared_ptr<Box> box_;
};

void exercise(bool poll) {
    Tree t;
    t.write("scripts/a.js", "1");
    t.write("scenes/old/deep/x.scene.json", "{}");
    t.write("build/out.txt", "1");
    Tree elsewhere;
    elsewhere.write("moved/one.txt", "1");
    elsewhere.write("moved/sub/two.txt", "2");

    std::atomic<int> wakes{0};
    WatchOptions o;
    o.root = t.dir;
    o.skipTop = {"build"};
    o.forcePoll = poll;
    o.pollSeconds = 0.05;
    o.wake = [&] { ++wakes; };
    auto w = FileWatcher::start(o);
    ready(*w, poll ? "poll" : system_backend());
    CHECK_FALSE(w->pending());  // what was there is not a change
    CHECK(wakes.load() == 0);

    // Create, in a folder that did not exist.
    t.write("assets/new/b.png", "png");
    check_seen(*w, {{"assets/new/b.png", true}});
    CHECK(wakes.load() >= 1);
    // Change (the size changes too, whatever the clock's steps).
    std::this_thread::sleep_for(std::chrono::milliseconds(40));
    t.write("scripts/a.js", "22");
    check_seen(*w, {{"scripts/a.js", true}});
    // Delete.
    stdfs::remove(t.at("scripts/a.js"));
    check_seen(*w, {{"scripts/a.js", false}});
    // A save by rename: the temporary file is never part of the picture at the end.
    t.write("scripts/c.js.tmp", "3");
    stdfs::rename(t.at("scripts/c.js.tmp"), t.at("scripts/c.js"));
    check_seen(*w, {{"scripts/c.js", true}});
    // Rename of a file.
    stdfs::rename(t.at("scripts/c.js"), t.at("scripts/d.js"));
    check_seen(*w, {{"scripts/c.js", false}, {"scripts/d.js", true}});
    // A rename of the case alone tells both spellings.
    t.write("scripts/Case.js", "1");
    check_seen(*w, {{"scripts/Case.js", true}});
    stdfs::rename(t.at("scripts/Case.js"), t.at("scripts/case.js"));
    check_seen(*w, {{"scripts/Case.js", false}, {"scripts/case.js", true}});
    // A folder moved in from outside, with its subfolder.
    rename_when_free(elsewhere.at("moved"), t.at("assets/moved"));
    check_seen(*w, {{"assets/moved/one.txt", true}, {"assets/moved/sub/two.txt", true}});
    // What appears below it afterwards is seen too (the new folders are watched).
    t.write("assets/moved/sub/three.txt", "3");
    check_seen(*w, {{"assets/moved/sub/three.txt", true}});
    // A folder renamed, then a folder removed.
    rename_when_free(t.at("scenes/old"), t.at("scenes/renamed"));
    check_seen(*w, {{"scenes/old/deep/x.scene.json", false}, {"scenes/renamed/deep/x.scene.json", true}});
    stdfs::remove_all(t.at("scenes/renamed"));
    check_seen(*w, {{"scenes/renamed/deep/x.scene.json", false}});
    // The skipped folder and a dot folder say nothing.
    w->take();
    const int before = wakes.load();
    t.write("build/more.txt", "1");
    t.write(".git/index", "1");
    w->flush();
    CHECK_FALSE(w->pending());
    CHECK(wakes.load() == before);
}

}  // namespace

TEST_CASE("file watcher: create, change, delete, rename and moved folders with the poll") { exercise(true); }

TEST_CASE("file watcher: the same with the system's notifications") { exercise(false); }

TEST_CASE("file watcher: 10,000 files at once arrive, each once, in few batches") {
    Tree t;
    t.write("assets/keep.txt", "1");
    std::atomic<int> wakes{0};
    WatchOptions o;
    o.root = t.dir;
    o.wake = [&] { ++wakes; };
    auto w = FileWatcher::start(o);
    ready(*w, system_backend());
    stdfs::create_directories(t.at("assets/many"));
    constexpr int kFiles = 10000;
    for (int i = 0; i < kFiles; ++i) std::ofstream(t.dir / "assets" / "many" / (std::to_string(i) + ".txt")) << "x";
    std::map<std::string, bool> seen;
    const auto limit = std::chrono::steady_clock::now() + std::chrono::seconds(60);
    while (seen.size() < kFiles && std::chrono::steady_clock::now() < limit) {
        for (const FileChange& c : w->take()) seen[c.path] = c.time >= 0;
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
    }
    CHECK(seen.size() == kFiles);
    // One wake per batch, not one per file: a batch lasts 1 s at most, and writing them takes a few seconds at worst.
    CHECK(wakes.load() < kFiles / 100);
}

TEST_CASE("file watcher: a baseline reports what differs from it, and flush() looks now") {
    Tree t;
    t.write("scripts/a.js", "1");
    t.write("scripts/b.js", "1");
    WatchOptions o;
    o.root = t.dir;
    o.forcePoll = true;
    o.pollSeconds = 3600;  // only the first look and flush()
    o.filePollSeconds = 3600;
    o.baseline = std::map<std::string, std::int64_t>{{"scripts/a.js", fs::host_modified_time(t.at("scripts/a.js"))},
                                                     {"scripts/gone.js", 5}};
    auto w = FileWatcher::start(o);
    check_seen(*w, {{"scripts/b.js", true}, {"scripts/gone.js", false}});
    t.write("scripts/c.js", "1");
    w->flush();
    const std::vector<FileChange> changes = w->take();
    REQUIRE(changes.size() == 1);
    CHECK(changes[0].path == "scripts/c.js");
}

TEST_CASE("file watcher: a baseline of some folders says nothing about the rest") {
    Tree t;
    t.write("factoria.json", "{}");
    t.write("docs/a.md", "1");
    t.write("scripts/b.js", "1");
    WatchOptions o;
    o.root = t.dir;
    o.forcePoll = true;
    o.pollSeconds = 3600;
    o.filePollSeconds = 3600;
    o.baseline = std::map<std::string, std::int64_t>{};
    o.baselineFolders = {"scripts"};
    auto w = FileWatcher::start(o);
    check_seen(*w, {{"scripts/b.js", true}});
    t.write("docs/a.md", "22");  // remembered by the first look: a change of it is one
    stdfs::last_write_time(t.at("docs/a.md"), stdfs::file_time_type::clock::now() + std::chrono::seconds(30));
    w->flush();
    const std::vector<FileChange> changes = w->take();
    REQUIRE(changes.size() == 1);
    CHECK(changes[0].path == "docs/a.md");
}

TEST_CASE("file watcher: single files outside a tree, and a missing root") {
    Tree t;
    t.write("settings.json", "{}");
    WatchOptions o;
    o.files = {t.at("settings.json"), t.at("later.json")};
    o.filePollSeconds = 0.05;
    auto w = FileWatcher::start(o);
    w->flush();
    CHECK_FALSE(w->pending());
    t.write("later.json", "{}");
    const std::string later = fs::path_to_utf8(t.at("later.json"));
    check_seen(*w, {{later, true}});

    WatchOptions none;
    none.root = t.at("not-there");
    none.pollSeconds = 0.05;
    auto n = FileWatcher::start(none);
    n->flush();
    CHECK(std::string(n->backend()) == "poll");
    t.write("not-there/x.txt", "1");  // the folder appears
    check_seen(*n, {{"x.txt", true}});
}

TEST_CASE("file watcher: a folder named by every notice of a batch is listed once") {
    Tree t;
    constexpr int kFiles = 10000;
    stdfs::create_directories(t.at("assets/many"));
    for (int i = 0; i < kFiles; ++i) std::ofstream(t.dir / "assets" / "many" / (std::to_string(i) + ".txt")) << "x";
    auto box = std::make_shared<GivenNotices::Box>();
    WatchOptions o;
    o.root = t.dir;
    auto w = watch::start_with(o, std::make_unique<GivenNotices>(box));
    w->flush();
    t.write("assets/many/new.txt", "1");
    const std::size_t before = watch::folder_scans(*w);
    // What Windows says when every file of a folder is written: the folder once per file, and the files.
    std::vector<watch::Dirty> batch;
    for (int i = 0; i < kFiles; ++i) {
        batch.push_back({"assets/many", false});
        batch.push_back({"assets/many/" + std::to_string(i) + ".txt", false});
    }
    box->give(std::move(batch));
    check_seen(*w, {{"assets/many/new.txt", true}});
    CHECK(watch::folder_scans(*w) == before + 1);

    // A walk of the whole tree covers everything else the batch names.
    t.write("assets/many/other.txt", "1");
    const std::size_t again = watch::folder_scans(*w);
    box->give({{"assets/many", false}, {"", true}, {"assets", true}, {"assets/many/1.txt", false}});
    check_seen(*w, {{"assets/many/other.txt", true}});
    CHECK(watch::folder_scans(*w) == again + 3);  // "", assets, assets/many
}

TEST_CASE("file watcher: a change between an early flush() and the start of the notifications is told") {
    Tree t;
    t.write("a.txt", "1");
    std::promise<void> gate;
    WatchOptions o;
    o.root = t.dir;
    o.pollSeconds = 0.05;  // where there are no notifications, the next walk finds it
    auto w = watch::start_with(o, nullptr, [ready = gate.get_future().share()] { ready.wait(); });
    w->flush();                // the first look, while the thread has not begun
    t.write("late.txt", "1");  // seen by no scan and told by no notification
    // macOS also tells what happened just before the notifications start: far enough back that it does not.
    std::this_thread::sleep_for(std::chrono::milliseconds(500));
    gate.set_value();
    check_seen(*w, {{"late.txt", true}});
}

TEST_CASE("file watcher: a root deleted and made again is watched again") {
    Tree t;
    t.write("project/a.txt", "1");
    WatchOptions o;
    o.root = t.at("project");
    o.pollSeconds = 0.05;
    o.retrySeconds = 0.05;
    auto w = FileWatcher::start(o);
    ready(*w, system_backend());
    std::error_code ec;
    stdfs::remove_all(o.root, ec);
    check_seen(*w, {{"a.txt", false}});
    // Windows keeps a deleted folder's name until the last handle to it (the watcher's) is closed.
    const auto limit = std::chrono::steady_clock::now() + std::chrono::seconds(10);
    for (stdfs::create_directories(o.root, ec); ec && std::chrono::steady_clock::now() < limit;
         stdfs::create_directories(o.root, ec))
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
    REQUIRE(!ec);
    t.write("project/b.txt", "1");
    check_seen(*w, {{"b.txt", true}});
    ready(*w, system_backend());
    t.write("project/c.txt", "1");
    check_seen(*w, {{"c.txt", true}});
}

TEST_CASE("file watcher: a polled tree is walked less often the longer a walk takes") {
    CHECK(watch::poll_interval(0.25, 0.0) == doctest::Approx(0.25));
    CHECK(watch::poll_interval(0.25, 0.01) == doctest::Approx(2.0));
    CHECK(watch::poll_interval(0.25, 30.0) == doctest::Approx(120.0));
    CHECK(watch::poll_interval(30.0, 0.1) == doctest::Approx(30.0));  // a slower base is kept
}
