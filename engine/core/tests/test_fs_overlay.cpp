// fa::fs's memory overlay (fa/core/fs_overlay.h): over a loose project folder and over a mounted pack, also while other
// threads read.
#include <doctest.h>

#include <atomic>
#include <filesystem>
#include <fstream>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/fs_overlay.h"
#include "fa/core/pack.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

std::vector<std::uint8_t> bytes_of(const std::string& s) { return {s.begin(), s.end()}; }

struct Scratch {
    stdfs::path oldRoot, dir;
    Scratch() : oldRoot(fs::project_root()), dir(fs::make_temp_dir("fa_test_overlay").value()) {
        stdfs::create_directories(dir / "game" / "scripts");
        std::ofstream(dir / "game" / "scripts" / "player.js", std::ios::binary) << "below";
        std::ofstream(dir / "game" / "scripts" / "enemy.js", std::ios::binary) << "enemy";
        fs::set_project_root(dir / "game");
    }
    ~Scratch() {
        fs::overlay_clear();
        fs::unmount_pack();
        fs::set_project_root(oldRoot);
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
};

// What every read function says about the overlay's changes, whatever is below.
void check_overlay() {
    const std::int64_t before = fs::modified_time("scripts/player.js");
    REQUIRE(fs::overlay_put("./scripts//player.js", bytes_of("above")).ok());
    CHECK(fs::read_text("scripts/player.js").value() == "above");
    CHECK(fs::read_bytes("scripts/player.js").value() == bytes_of("above"));
    CHECK(fs::read_view("scripts/player.js").value().text() == "above");
    CHECK(fs::file_size("scripts/player.js") == 5);
    const std::int64_t first = fs::modified_time("scripts/player.js");
    CHECK(first != before);
    REQUIRE(fs::overlay_put("scripts/player.js", bytes_of("again")).ok());
    CHECK(fs::modified_time("scripts/player.js") > first);

    // A file only the overlay has, in a folder only the overlay has.
    CHECK(!fs::exists("new/deep/file.json"));
    REQUIRE(fs::overlay_put("new/deep/file.json", bytes_of("{}")).ok());
    CHECK(fs::exists("new/deep/file.json"));
    CHECK(fs::exists("new"));
    CHECK(fs::is_directory("new/deep"));
    CHECK(!fs::is_directory("new/deep/file.json"));
    CHECK(fs::file_size("new") == -1);
    CHECK(fs::modified_time("new") > 0);
    CHECK(fs::list("new") == std::vector<std::string>{"new/deep/file.json"});
    CHECK(fs::list("new", false).empty());

    // A deletion hides what is below.
    REQUIRE(fs::overlay_remove("scripts/enemy.js").ok());
    CHECK(!fs::exists("scripts/enemy.js"));
    CHECK(!fs::read_text("scripts/enemy.js").ok());
    CHECK(!fs::read_view("scripts/enemy.js").ok());
    CHECK(fs::file_size("scripts/enemy.js") == -1);
    CHECK(fs::modified_time("scripts/enemy.js") == -1);
    CHECK(fs::list("scripts") == std::vector<std::string>{"scripts/player.js"});
    CHECK(fs::list("", true, "json") == std::vector<std::string>{"new/deep/file.json"});

    const auto held = fs::overlay_files();
    REQUIRE(held.size() == 3);
    CHECK(held[0].path == "new/deep/file.json");
    CHECK(held[1].path == "scripts/enemy.js");
    CHECK(held[1].deleted);
    CHECK(held[2].size == 5);
    CHECK(fs::overlay_bytes() == 7);

    fs::overlay_clear();
    CHECK(fs::read_text("scripts/enemy.js").value() == "enemy");
    CHECK(fs::read_text("scripts/player.js").value() == "below");
    CHECK(!fs::exists("new"));
    CHECK(fs::overlay_bytes() == 0);
}

}  // namespace

TEST_CASE("fs overlay: in front of a loose project folder") {
    Scratch s;
    // A file read ahead (warm) does not answer for what the overlay changed afterwards, and a view keeps its bytes.
    REQUIRE(fs::warm("scripts/player.js").ok());
    REQUIRE(fs::overlay_put("scripts/player.js", bytes_of("fresh")).ok());
    auto view = fs::read_view("scripts/player.js").value();
    CHECK(fs::read_text("scripts/player.js").value() == "fresh");
    REQUIRE(fs::overlay_put("scripts/player.js", bytes_of("later")).ok());
    CHECK(view.text() == "fresh");
    fs::overlay_clear();
    fs::unwarm_all();
    check_overlay();
}

TEST_CASE("fs overlay: in front of a mounted pack") {
    Scratch s;
    PackWriter w;
    REQUIRE(w.add_bytes("scripts/player.js", bytes_of("below")).ok());
    REQUIRE(w.add_bytes("scripts/enemy.js", bytes_of("enemy")).ok());
    REQUIRE(w.write(s.dir / "game.pak").ok());
    REQUIRE(fs::mount_pack(s.dir / "game.pak").ok());
    check_overlay();
}

TEST_CASE("fs overlay: what the game writes and deletes is not read back from the copy held before") {
    Scratch s;
    REQUIRE(fs::overlay_put("scripts/player.js", bytes_of("held")).ok());
    REQUIRE(fs::overlay_put("scripts/enemy.js", bytes_of("held too")).ok());

    const std::int64_t before = fs::modified_time("scripts/player.js");
    REQUIRE(fs::write_text("scripts/player.js", "written").ok());
    CHECK(fs::read_text("scripts/player.js").value() == "written");
    CHECK(fs::modified_time("scripts/player.js") > before);
    REQUIRE(fs::write_text(fs::path_to_utf8(s.dir / "game" / "scripts" / "player.js"), "by its whole path").ok());
    CHECK(fs::read_text("scripts/player.js").value() == "by its whole path");

    // A file the overlay never held stays on disk only.
    REQUIRE(fs::write_text("levels/new.json", "{}").ok());
    CHECK(fs::overlay_files().size() == 2);

    std::error_code ec;
    CHECK(fs::remove_file(s.dir / "game" / "scripts" / "player.js", ec));
    CHECK(!fs::exists("scripts/player.js"));
    CHECK(!fs::read_text("scripts/player.js").ok());

    // A file only the overlay holds is deleted too, once.
    REQUIRE(fs::overlay_put("scripts/sent.js", bytes_of("sent")).ok());
    CHECK(fs::remove_file(s.dir / "game" / "scripts" / "sent.js", ec));
    CHECK(!fs::exists("scripts/sent.js"));
    CHECK(!fs::remove_file(s.dir / "game" / "scripts" / "sent.js", ec));
    CHECK(!ec);

    fs::remove_tree(s.dir / "game" / "scripts", ec);
    CHECK(!ec);
    CHECK(!fs::exists("scripts/enemy.js"));
    CHECK(!fs::exists("scripts"));
}

TEST_CASE("fs overlay: refuses paths outside the project") {
    Scratch s;
    CHECK(!fs::overlay_put("../outside.js", bytes_of("x")).ok());
    CHECK(!fs::overlay_put("scripts/../../outside.js", bytes_of("x")).ok());
    CHECK(!fs::overlay_put("", bytes_of("x")).ok());
    CHECK(!fs::overlay_remove("../outside.js").ok());
    CHECK(!fs::overlay_put(fs::path_to_utf8(s.dir / "elsewhere.js"), bytes_of("x")).ok());
    CHECK(fs::overlay_files().empty());
}

TEST_CASE("fs overlay: loader threads read while it changes") {
    Scratch s;
    const std::string a(4096, 'a'), b(9000, 'b');
    REQUIRE(fs::overlay_put("scripts/player.js", bytes_of(a)).ok());
    std::atomic<bool> stop{false};
    std::atomic<int> torn{0}, reads{0};
    std::vector<std::thread> readers;
    for (int i = 0; i < 3; ++i)
        readers.emplace_back([&] {
            while (!stop.load()) {
                auto view = fs::read_view("scripts/player.js");
                if (!view.ok() || (view.value().text() != a && view.value().text() != b)) torn++;
                (void)fs::list("scripts");
                (void)fs::exists("scripts/player.js");
                reads++;
            }
        });
    for (int i = 0; i < 300 || reads.load() < 30; ++i) {
        REQUIRE(fs::overlay_put("scripts/player.js", bytes_of(i % 2 ? a : b)).ok());
        std::this_thread::yield();
    }
    stop = true;
    for (auto& t : readers) t.join();
    CHECK(torn.load() == 0);
}
