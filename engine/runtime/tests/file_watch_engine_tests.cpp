// Hot reload through a FileWatcher (EngineConfig::fileWatcher): the same files are read again as with the look inside the
// frame, and a game without hot reload opens none.
#include <chrono>
#include <filesystem>
#include <string>
#include <thread>

#include <doctest.h>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct WatchedGame {
    stdfs::path dir = fs::make_temp_dir("fa_watch_engine").value();
    Engine engine;

    WatchedGame() {
        put("factoria.json",
            R"({"format":"factoria.project/1","name":"Watch Test","id":"com.example.watch","mainScene":"scenes/main.scene.json"})");
        put("scenes/main.scene.json", R"({"format":1,"name":"main","entities":[]})");
        put("scripts/a.js", "export function onStart() {}");
        put("assets/data/items.table.json",
            R"({"format":1,"columns":[{"name":"id","type":"id"}],"rows":[{"id":"a"}]})");
    }
    ~WatchedGame() {
        engine.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / fs::path_from_utf8(rel)).parent_path());
        REQUIRE(fs::write_text(fs::path_to_utf8(dir / fs::path_from_utf8(rel)), text).ok());
    }
    void start(bool hot, bool assets, std::optional<bool> watcher) {
        EngineConfig c;
        c.projectDir = fs::path_to_utf8(dir);
        c.headless = true;
        c.hotReload = hot;
        c.hotReloadAssets = assets;
        c.fileWatcher = watcher;
        std::string err;
        REQUIRE_MESSAGE(engine.init(c, nullptr, &err), err);
    }
    // Frames and real time go on until `done` (10 s: far above what a system's notification takes).
    bool until(const std::function<bool()>& done) {
        const auto limit = std::chrono::steady_clock::now() + std::chrono::seconds(10);
        while (std::chrono::steady_clock::now() < limit) {
            engine.step(1);
            if (done()) return true;
            std::this_thread::sleep_for(std::chrono::milliseconds(10));
        }
        return false;
    }
    bool has_table(const std::string& name) {
        return engine.commands().call("data.list", Json::object({{"table", name}})).ok;
    }
};

}  // namespace

TEST_CASE("hot reload with a file watcher: a table that appears, changes and goes is read as with the look") {
    WatchedGame g;
    g.start(true, false, true);
    CHECK(std::string(g.engine.file_watcher()) != "");
    const std::uint64_t before = g.engine.files_revision();
    g.engine.step(5);
    CHECK(g.engine.files_revision() == before);  // nothing changed: nothing read
    CHECK(g.has_table("items"));

    g.put("assets/data/more.table.json", R"({"format":1,"columns":[{"name":"id","type":"id"}],"rows":[{"id":"x"}]})");
    // (data.list looks at the folder itself after a while: the revision is what says the watcher told the engine)
    CHECK(g.until([&] { return g.engine.files_revision() > before; }));
    CHECK(g.has_table("more"));

    const std::uint64_t added = g.engine.files_revision();
    stdfs::remove(g.dir / "assets" / "data" / "more.table.json");
    CHECK(g.until([&] { return g.engine.files_revision() > added && !g.has_table("more"); }));

    // A file outside the folders of hot reload changes the revision and reloads nothing.
    const std::uint64_t at = g.engine.files_revision();
    g.put("factoria_notes.json", "{}");
    CHECK(g.until([&] { return g.engine.files_revision() > at; }));
}

TEST_CASE("hot reload with a file watcher: none for a headless engine, nor without hot reload") {
    {
        WatchedGame g;
        g.start(true, false, std::nullopt);  // headless: the look inside the frame, as before
        CHECK(std::string(g.engine.file_watcher()) == "");
    }
    {
        WatchedGame g;
        g.start(false, false, true);  // a shipped game
        CHECK(std::string(g.engine.file_watcher()) == "");
    }
}
