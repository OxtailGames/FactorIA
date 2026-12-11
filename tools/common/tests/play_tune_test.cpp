// play.tune (fa/tooling/play_tune.h): argument errors, the temporary copy, the win rate per combination and the best fit. The runner is a
// function that plays the "game": a scene whose `difficulty` field decides whether the bot wins.
#include <doctest.h>

#include <atomic>
#include <chrono>
#include <filesystem>
#include <fstream>

#ifndef _WIN32
#include <sys/stat.h>
#include <unistd.h>
#endif

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/tooling/play_tune.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
using fa::testing::TempDir;
namespace stdfs = std::filesystem;

namespace {

const char* kProject =
    R"({"format":"factoria.project/1","name":"Tune","id":"com.example.tune","mainScene":"scenes/main.scene.json"})";
const char* kScene =
    R"({"format":"factoria.scene/1","entities":[{"id":"boss","components":{"Health":{"max":100,"name":"boss"}}}]})";

struct Tune {
    TempDir dir;
    Tune() {
        write("factoria.json", kProject);
        write("scenes/main.scene.json", kScene);
        write("export/big.bin", "not copied");
    }
    void write(const std::string& rel, const std::string& text) const {
        REQUIRE(fs::write_text((dir.path / rel).generic_string(), text).ok());
    }
    Json run(const Json& args, const PlayTuneRunner& runner) const { return run_play_tune(args, dir.str(), runner); }
    std::string error(const Json& args, const PlayTuneRunner& runner, std::string* code = nullptr) const {
        try {
            run(args, runner);
        } catch (const CommandError& e) {
            if (code) *code = e.code;
            return std::string(e.what()) + " " + e.hint;
        }
        return {};
    }
};

// The bot wins when the boss has at most 100 health and the seed is odd or health <= 50: health 50 always wins, 100 wins half, 200 never.
Json game(const std::string& dir, const Json& args, const CancelFlag*) {
    auto text = fs::read_text((stdfs::path(dir) / "scenes/main.scene.json").generic_string());
    REQUIRE(text.ok());
    const Json scene = Json::parse(text.value());
    const double hp = scene["entities"][0]["components"]["Health"]["max"].get<double>();
    const long seed = args["seed"].get<long>();
    const bool won = hp <= 50 || (hp <= 100 && seed % 2 == 1);
    return Json::object({{"ended", won ? "won" : "timeout"}, {"gameSeconds", won ? hp / 10.0 : 20.0}, {"score", 5}});
}

bool contains(const std::string& text, const std::string& part) { return text.find(part) != std::string::npos; }

Json knob(const std::string& path, Json values) { return Json::object({{"path", path}, {"values", values}}); }
const char* kHp = "scenes/main.scene.json#/entities/0/components/Health/max";

}  // namespace

TEST_CASE("play.tune: the win rate of each value, the best fit, and the project is left alone") {
    Tune t;
    std::vector<std::string> dirs;
    const Json r = t.run(Json::object({{"knobs", Json::array({knob(kHp, Json::array({50, 100, 200}))})},
                                       {"seeds", 4},
                                       {"seconds", 30},
                                       {"target", Json::object({{"winRate", Json::array({0.4, 0.6})}})}}),
                         [&](const std::string& dir, const Json& a, const CancelFlag* c) {
                             dirs.push_back(dir);
                             CHECK_FALSE(stdfs::exists(stdfs::path(dir) / "export"));  // only what play needs
                             CHECK(a["screenshots"] == false);
                             return game(dir, a, c);
                         });
    REQUIRE(r["combinations"].size() == 3);
    CHECK(r["combinations"][0]["winRate"] == 1.0);
    CHECK(r["combinations"][1]["winRate"] == 0.5);
    CHECK(r["combinations"][2]["winRate"] == 0.0);
    CHECK(r["combinations"][1]["timeToWin"] == 10.0);
    CHECK(r["combinations"][2]["timeToWin"].is_null());
    CHECK(r["fits"] == true);
    CHECK(r["best"]["index"] == 1);
    CHECK(r["best"]["edits"][0]["file"] == "scenes/main.scene.json");
    CHECK(r["best"]["edits"][0]["pointer"] == "/entities/0/components/Health/max");
    CHECK(r["best"]["edits"][0]["value"] == 100);
    CHECK(dirs.size() == 12);
    // The project is untouched and the copy is gone.
    CHECK(fs::read_text((t.dir.path / "scenes/main.scene.json").generic_string()).value() == kScene);
    CHECK_FALSE(stdfs::exists(stdfs::path(dirs[0])));
    CHECK(contains(dirs[0], ".factoria"));
}

TEST_CASE("play.tune: a range, two knobs in a fixed order, and the closest one when nothing fits") {
    Tune t;
    Json range = Json::object({{"min", 50}, {"max", 200}, {"steps", 4}});
    const Json r = t.run(
        Json::object(
            {{"knobs", Json::array({knob(kHp, range), knob("scenes/main.scene.json#/entities/0/components/Health/name",
                                                           Json::array({"a", "b"}))})},
             {"seeds", 1},
             {"target", Json::object({{"winRate", Json::array({0.3, 0.4})}, {"timeToWin", Json::array({1, 2})}})}}),
        game);
    REQUIRE(r["combinations"].size() == 8);
    CHECK(r["combinations"][0]["values"][0]["value"] == 50);
    CHECK(r["combinations"][0]["values"][1]["value"] == "a");
    CHECK(r["combinations"][1]["values"][1]["value"] == "b");
    CHECK(r["combinations"][2]["values"][0]["value"] == 100);
    CHECK(r["combinations"][6]["values"][0]["value"] == 200);
    CHECK(r["fits"] == false);
    CHECK(r["best"]["fitsTarget"] == false);
}

TEST_CASE("play.tune: argument errors name the pointer") {
    Tune t;
    const Json target = Json::object({{"winRate", Json::array({0.4, 0.6})}});
    auto args = [&](Json k) { return Json::object({{"knobs", Json::array({k})}, {"target", target}}); };
    std::string code;
    std::string e = t.error(args(knob("nope.json#/a", Json::array({1}))), game, &code);
    CHECK(code == "invalid_argument");
    CHECK(contains(e, "/knobs/0/path"));
    CHECK(contains(e, "does not exist"));
    CHECK(contains(t.error(args(knob("scenes/main.scene.json#/entities/0/zzz", Json::array({1}))), game),
                   "nothing at /entities/0/zzz"));
    CHECK(contains(t.error(args(knob("../outside.json#/a", Json::array({1}))), game), "not inside the project"));
    CHECK(contains(t.error(args(knob("scenes/main.scene.json", Json::array({1}))), game), "<file>#/json/pointer"));
    for (const char* escape : {"/x.json#/a", "\\x.json#/a", "\\\\host\\x.json#/a", "C:/x.json#/a",
                               "scenes/../../x.json#/a", "a\\..\\..\\x.json#/a"})
        CHECK(contains(t.error(args(knob(escape, Json::array({1}))), game), "not inside the project"));
    CHECK(contains(t.error(Json::object({{"knobs", Json::array({knob(kHp, Json::array({1}))})},
                                         {"scene", "/etc/x.scene.json"},
                                         {"target", target}}),
                           game),
                   "/scene"));
    {  // one pointer inside another, and the same file in another case
        std::string e2 =
            t.error(Json::object({{"knobs", Json::array({knob("scenes/main.scene.json#/entities/0/components/Health",
                                                              Json::array({Json::object({{"max", 1}})})),
                                                         knob(kHp, Json::array({1}))})},
                                  {"target", target}}),
                    game);
        CHECK(contains(e2, "one inside the other"));
    }
    e = t.error(args(knob(kHp, Json::array({"text"}))), game);
    CHECK(contains(e, "/knobs/0/values/0"));
    CHECK(contains(t.error(args(knob(kHp, Json::object({{"min", 5}, {"max", 1}, {"steps", 3}}))), game),
                   "min must be less than max"));
    CHECK(contains(t.error(Json::object({{"knobs", Json::array({knob(kHp, Json::array({1}))})}}), game), "/target"));
    CHECK(contains(t.error(Json::object({{"knobs", Json::array({knob(kHp, Json::array({1}))})},
                                         {"target", Json::object({{"winRate", Json::array({0.8, 0.2})}})}}),
                           game),
                   "/target/winRate"));
    CHECK(contains(
        t.error(Json::object({{"knobs", Json::array({knob(kHp, Json::array({1}))})}, {"target", target}, {"seeds", 0}}),
                game),
        "/seeds"));
    CHECK_FALSE(stdfs::exists(t.dir.path / ".factoria" / "tune" / "run-1"));  // nothing was copied for a wrong argument
}

TEST_CASE("play.tune: too many combinations and runs are refused before any play") {
    Tune t;
    int plays = 0;
    auto counting = [&](const std::string& d, const Json& a, const CancelFlag* c) {
        ++plays;
        return game(d, a, c);
    };
    Json values = Json::object({{"min", 1}, {"max", 100}, {"steps", 10}});
    Json k2 = knob("scenes/main.scene.json#/entities/0/components/Health/name",
                   Json::array({"a", "b", "c", "d", "e", "f", "g", "h"}));
    const Json target = Json::object({{"winRate", Json::array({0.4, 0.6})}});
    const std::string e =
        t.error(Json::object({{"knobs", Json::array({knob(kHp, values), k2})}, {"target", target}}), counting);
    CHECK(contains(e, "80 combinations"));
    CHECK(contains(e, "most is 64"));
    const std::string e3 = t.error(
        Json::object({{"knobs", Json::array({knob(kHp, Json::object({{"min", 1}, {"max", 99}, {"steps", 32}}))})},
                      {"target", target},
                      {"seeds", 20}}),
        counting);
    CHECK(contains(e3, "640 runs"));
    CHECK(plays == 0);
}

TEST_CASE("play.tune: a game with no end gets an error that says what play.auto needs") {
    Tune t;
    std::string code;
    const std::string e = t.error(
        Json::object({{"knobs", Json::array({knob(kHp, Json::array({10, 20}))})},
                      {"seeds", 2},
                      {"target", Json::object({{"winRate", Json::array({0.4, 0.6})}})}}),
        [](const std::string&, const Json&, const CancelFlag*) {
            return Json::object({{"ended", "timeout"}, {"gameSeconds", 60}});
        },
        &code);
    CHECK(code == "failed");
    CHECK(contains(e, "none of the 4 runs ended"));
    CHECK(contains(e, "game.phase"));
    CHECK_FALSE(stdfs::exists(t.dir.path / ".factoria" / "tune" / "run-1"));
}

TEST_CASE("play.tune: a cancelled tuning stops, says so and removes the copy") {
    Tune t;
    CancelFlag flag{false};
    CommandCancelScope scope(&flag);
    int plays = 0;
    std::string code;
    try {
        t.run(Json::object({{"knobs", Json::array({knob(kHp, Json::array({1, 2}))})},
                            {"target", Json::object({{"winRate", Json::array({0, 1})}})}}),
              [&](const std::string& d, const Json& a, const CancelFlag* c) {
                  ++plays;
                  flag = true;  // the user cancels during the first run
                  return game(d, a, c);
              });
    } catch (const CommandError& e) {
        code = e.code;
    }
    CHECK(code == "cancelled");
    CHECK(plays == 1);
    CHECK_FALSE(stdfs::exists(t.dir.path / ".factoria" / "tune" / "run-1"));
}

namespace {

Json one_knob_args() {
    return Json::object({{"knobs", Json::array({knob(kHp, Json::array({1}))})},
                         {"target", Json::object({{"winRate", Json::array({0, 1})}})}});
}

void set_age_hours(const stdfs::path& dir, double hours) {
    std::error_code ec;
    stdfs::last_write_time(
        dir, stdfs::file_time_type::clock::now() - std::chrono::seconds(static_cast<long long>(hours * 3600)), ec);
    REQUIRE_FALSE(ec);
}

}  // namespace

TEST_CASE("play.tune: a component of dots and spaces is outside the project, whatever Win32 would trim it to") {
    Tune t;
    const Json target = Json::object({{"winRate", Json::array({0.4, 0.6})}});
    for (const char* bad :
         {"scenes/.../main.scene.json#/a", "scenes/.. /main.scene.json#/a", "scenes/. ./main.scene.json#/a",
          "scenes\\... \\main.scene.json#/a", " /main.scene.json#/a"})
        CHECK_MESSAGE(
            contains(t.error(Json::object({{"knobs", Json::array({knob(bad, Json::array({1}))})}, {"target", target}}),
                             game),
                     "not inside the project"),
            bad);
    // "." and a doubled separator are plain spellings of a folder inside the project.
    CHECK_FALSE(contains(
        t.error(
            Json::object({{"knobs", Json::array({knob("./scenes//main.scene.json#/entities/0/zzz", Json::array({1}))})},
                          {"target", target}}),
            game),
        "not inside the project"));
}

TEST_CASE("play.tune: the sweep removes only copies older than any run can be, whatever this run's budget") {
    Tune t;
    const stdfs::path tune = t.dir.path / ".factoria" / "tune";
    for (const char* name : {"run-90", "run-91", "run-92", "other"}) {
        stdfs::create_directories(tune / name);
        t.write(std::string(".factoria/tune/") + name + "/marker.txt", "x");
    }
    set_age_hours(tune / "run-90", 30);  // older than the longest budget plus an hour: nothing runs it any more
    set_age_hours(tune / "run-91", 3);   // another play.tune with a long budget may still be playing this copy
    set_age_hours(tune / "other", 30);   // not a run folder: never touched
    Json a = one_knob_args();
    a["budgetSeconds"] = 60;  // a short budget must not sweep what a longer one keeps
    t.run(a, game);
    CHECK_FALSE(stdfs::exists(tune / "run-90"));
    CHECK(stdfs::exists(tune / "run-91" / "marker.txt"));
    CHECK(stdfs::exists(tune / "run-92" / "marker.txt"));
    CHECK(stdfs::exists(tune / "other" / "marker.txt"));
}

TEST_CASE("play.tune: a link at .factoria/tune is refused and what it points to is left alone") {
    Tune t;
    const TempDir elsewhere;
    stdfs::create_directories(elsewhere.path / "run-1");
    REQUIRE(fs::write_text((elsewhere.path / "run-1" / "keep.txt").generic_string(), "x").ok());
    set_age_hours(elsewhere.path / "run-1", 30);
    stdfs::create_directories(t.dir.path / ".factoria");
    std::error_code ec;
    stdfs::create_directory_symlink(elsewhere.path, t.dir.path / ".factoria" / "tune", ec);
    if (ec) return;  // no right to make a link here (Windows without developer mode)
    std::string code;
    const std::string e = t.error(one_knob_args(), game, &code);
    CHECK(code == "failed");
    CHECK(contains(e, ".factoria/tune is a link"));
    CHECK(stdfs::exists(elsewhere.path / "run-1" / "keep.txt"));
}

TEST_CASE("play.tune: the copy leaves out exports, builds, sessions and caches in any letter case") {
    Tune t;
    t.write("Export/a.bin", "x");
    t.write("BUILD/b.bin", "x");
    t.write("Node_Modules/c.js", "x");
    t.write(".Factoria/Sessions/s/session.json", "{}");
    t.write(".factoria/CACHE/d.bin", "x");
    t.write("assets/keep.txt", "x");
    bool checked = false;
    t.run(one_knob_args(), [&](const std::string& d, const Json& a, const CancelFlag* c) {
        const stdfs::path copy(d);
        CHECK(stdfs::exists(copy / "assets" / "keep.txt"));
        for (const char* gone : {"Export", "export", "BUILD", "Node_Modules", ".Factoria/Sessions", ".factoria/CACHE"})
            CHECK_MESSAGE(!stdfs::exists(copy / gone), gone);
        checked = true;
        return game(d, a, c);
    });
    CHECK(checked);
}

TEST_CASE("play.tune: a copy that cannot be removed is named in `leftover`, and a later run sweeps it once it is old") {
#ifndef _WIN32
    if (geteuid() == 0) return;  // root can remove a folder whatever its mode
#endif
    Tune t;
#ifdef _WIN32
    std::ifstream held;  // a file that is open cannot be deleted on Windows
#endif
    const Json out = t.run(one_knob_args(), [&](const std::string& d, const Json& a, const CancelFlag* c) {
#ifdef _WIN32
        if (!held.is_open()) held.open(stdfs::path(d) / "factoria.json", std::ios::binary);
#else
        const stdfs::path locked = stdfs::path(d) / "locked";  // a folder that cannot be emptied (the runner plays more than once)
        if (!stdfs::exists(locked)) {
            stdfs::create_directories(locked);
            REQUIRE(fs::write_text((locked / "f.txt").generic_string(), "x").ok());
            chmod(locked.c_str(), 0555);
        }
#endif
        return game(d, a, c);
    });
    REQUIRE(out.contains("leftover"));
    CHECK(out["leftover"].get<std::string>() == ".factoria/tune/run-1");
    const stdfs::path left = t.dir.path / ".factoria" / "tune" / "run-1";
    CHECK(stdfs::exists(left));
#ifdef _WIN32
    held.close();
#else
    chmod((left / "locked").c_str(), 0755);
#endif
    set_age_hours(left, 30);
    t.run(one_knob_args(), game);
    CHECK_FALSE(
        stdfs::exists(left / "locked"));  // swept (the new run took the freed name, and removed its own copy again)
    CHECK_FALSE(stdfs::exists(t.dir.path / ".factoria" / "tune"));
}

TEST_CASE("play.tune: the command is registered") {
    Tune t;
    CommandRegistry reg;
    register_tooling_commands(reg, t.dir.str());
    CHECK(reg.has("play.tune"));
}
