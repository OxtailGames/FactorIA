// fa::FileWatcher: what changed on disk, told once per batch, with the system's notifications and with the plain poll.
#include <atomic>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <map>
#include <string>
#include <thread>
#include <vector>

#include <doctest.h>

#include "fa/core/file_watch.h"
#include "fa/core/fs.h"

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

// Takes batches until every path of `want` was seen with its expected presence (10 s: far above what a system takes).
std::map<std::string, bool> seen_until(FileWatcher& w, const std::map<std::string, bool>& want) {
    std::map<std::string, bool> seen;  // path -> exists
    const auto limit = std::chrono::steady_clock::now() + std::chrono::seconds(10);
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

// The first scan happens on the watcher's thread: a file written before it would be part of it and never reported.
void settle() { std::this_thread::sleep_for(std::chrono::milliseconds(300)); }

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
    settle();
    CHECK_FALSE(w->pending());  // what was there is not a change
    CHECK(wakes.load() == 0);
    if (poll) CHECK(std::string(w->backend()) == "poll");
#if defined(__APPLE__)
    if (!poll) CHECK(std::string(w->backend()) == "fsevents");
#endif
#if defined(_WIN32)
    if (!poll) CHECK(std::string(w->backend()) == "windows");
#endif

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
    // A folder moved in from outside, with its subfolder.
    stdfs::rename(elsewhere.at("moved"), t.at("assets/moved"));
    check_seen(*w, {{"assets/moved/one.txt", true}, {"assets/moved/sub/two.txt", true}});
    // What appears below it afterwards is seen too (the new folders are watched).
    t.write("assets/moved/sub/three.txt", "3");
    check_seen(*w, {{"assets/moved/sub/three.txt", true}});
    // A folder renamed, then a folder removed.
    stdfs::rename(t.at("scenes/old"), t.at("scenes/renamed"));
    check_seen(*w, {{"scenes/old/deep/x.scene.json", false}, {"scenes/renamed/deep/x.scene.json", true}});
    stdfs::remove_all(t.at("scenes/renamed"));
    check_seen(*w, {{"scenes/renamed/deep/x.scene.json", false}});
    // The skipped folder and a dot folder say nothing.
    w->take();
    const int before = wakes.load();
    t.write("build/more.txt", "1");
    t.write(".git/index", "1");
    settle();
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
    settle();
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
    settle();
    CHECK_FALSE(w->pending());
    t.write("later.json", "{}");
    const std::string later = fs::path_to_utf8(t.at("later.json"));
    check_seen(*w, {{later, true}});

    WatchOptions none;
    none.root = t.at("not-there");
    none.pollSeconds = 0.05;
    auto n = FileWatcher::start(none);
    settle();
    CHECK(std::string(n->backend()) == "poll");
    t.write("not-there/x.txt", "1");  // the folder appears
    check_seen(*n, {{"x.txt", true}});
}
