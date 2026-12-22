// level.check (tools/authoring/src/level_check_command.cpp): the shape of the answer, rounding and the errors. The measuring is tested
// in engine/scene/tests/test_level_check.cpp.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>
#include <sstream>

#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/level_doc.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct TempProject {
    stdfs::path dir;
    TempProject() {
        dir = fs::make_temp_dir("fa_levcheck_test").value();
        std::ofstream(dir / "factoria.json", std::ios::binary) << R"({
  "format": "factoria.project/1", "name": "Level Check Test", "id": "com.example.levcheck",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }
})";
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void write(const std::string& rel, const std::string& bytes) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << bytes;
    }
    std::string text(const std::string& rel) const {
        std::ifstream in(dir / rel, std::ios::binary);
        std::stringstream ss;
        ss << in.rdbuf();
        return ss.str();
    }
};

struct Fixture {
    TempProject p;
    Engine e;
    Fixture() {
        EngineConfig c;
        c.projectDir = p.dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    CommandResult call(const char* name, Json args) { return e.commands().call(name, args); }
    CommandResult ok(const char* name, Json args) {
        auto r = call(name, std::move(args));
        REQUIRE_MESSAGE(r.ok, name << ": " << r.error.dump());
        return r;
    }
    std::string err(const char* name, Json args) {
        auto r = call(name, std::move(args));
        REQUIRE_FALSE_MESSAGE(r.ok, name);
        return r.error.dump();
    }
};

LevelBrush brush(const char* id, Vec3 pos, Vec3 size, LevelBrushMode mode = LevelBrushMode::Add) {
    LevelBrush b;
    b.id = id;
    b.mode = mode;
    b.position = pos;
    b.size = size;
    return b;
}

// A floor with a 1 cm film standing on it: one thinWall finding.
LevelDoc floor_with_film() {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(brush("floor", {0, -0.25, 0}, {8, 0.5, 8}));
    d.brushes.push_back(brush("film", {0, 1.5, 0}, {4, 3, 0.01f}));
    return d;
}

const char* kLevel = "levels/hall.level.json";

bool has(const std::string& text, const char* needle) { return text.find(needle) != std::string::npos; }

}  // namespace

TEST_CASE("level.check reports the findings of a level and writes nothing") {
    Fixture f;
    const CommandInfo* info = f.e.commands().info("level.check");
    REQUIRE(info != nullptr);
    CHECK(has(info->description, "Example"));
    CHECK(has(info->description, "project.validate"));
    CHECK(info->inputSchema["additionalProperties"] == false);
    for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
        CHECK_MESSAGE(it.value().contains("description"), it.key());
    f.p.write(kLevel, level_doc_to_json(floor_with_film()).dump(2));
    const std::string before = f.p.text(kLevel);
    auto r = f.ok("level.check", Json{{"path", kLevel}, {"kinds", Json::array({"slivers"})}});
    CHECK(f.p.text(kLevel) == before);
    const Json& j = r.result;
    CHECK(j["path"] == kLevel);
    CHECK(j["ok"] == true);  // warnings only
    CHECK(j["warningCount"].get<std::size_t>() >= 1);
    CHECK(j["errorCount"] == 0);
    CHECK(j["findingCount"].get<std::size_t>() == j["findings"].size());
    CHECK(j["countByKind"]["thinWall"].get<std::size_t>() >= 1);
    const Json& first = j["findings"][0];
    CHECK(first["kind"] == "thinWall");
    CHECK(first["severity"] == "warning");
    CHECK_FALSE(first["message"].get<std::string>().empty());
    CHECK_FALSE(first["hint"].get<std::string>().empty());
    CHECK(first["brushes"][0] == "film");
    CHECK(first["position"].size() == 3);
    CHECK(first["bounds"]["min"].size() == 3);
    // floats are rounded to millimetres
    for (const Json& v : first["position"])
        CHECK(std::fabs(v.get<double>() * 1000.0 - std::round(v.get<double>() * 1000.0)) < 1e-6);
    CHECK(j["settings"]["height"] == 1.8);
    CHECK(j["settings"]["radius"] == 0.4);
    CHECK(j["settings"]["stepHeight"] == 0.3);
    CHECK(j["settings"]["slopeLimit"] == 45.0);
    CHECK_FALSE(j.contains("standingPlaces"));  // the reach group did not run
    // the same arguments, the same answer
    auto again = f.ok("level.check", Json{{"path", kLevel}, {"kinds", Json::array({"slivers"})}});
    CHECK(again.result.dump() == j.dump());
}

TEST_CASE("level.check reads the body from guides and an argument overrides it") {
    Fixture f;
    LevelDoc d = floor_with_film();
    d.guides = LevelGuides{};
    d.guides->height = 2.2f;
    d.guides->radius = 0.3f;
    f.p.write(kLevel, level_doc_to_json(d).dump(2));
    auto r = f.ok("level.check",
                  Json{{"path", kLevel}, {"kinds", Json::array({"reach"})}, {"start", Json::array({-3, 0, -3})}});
    CHECK(r.result["settings"]["height"] == doctest::Approx(2.2));
    CHECK(r.result["settings"]["radius"] == doctest::Approx(0.3));
    CHECK(r.result["standingPlaces"].get<std::size_t>() > 0);
    CHECK(r.result["start"].size() == 3);
    auto o = f.ok("level.check", Json{{"path", kLevel}, {"kinds", Json::array({"reach"})}, {"radius", 0.5}});
    CHECK(o.result["settings"]["radius"] == doctest::Approx(0.5));
}

TEST_CASE("level.check errors name the argument and what to pass") {
    Fixture f;
    f.p.write(kLevel, level_doc_to_json(floor_with_film()).dump(2));
    CHECK(has(f.err("level.check", Json{{"path", "levels/none.level.json"}}), "does not exist"));
    CHECK(has(f.err("level.check", Json{{"path", "/etc/hosts.level.json"}}), "/path"));
    CHECK(has(f.err("level.check", Json{{"path", "levels/hall.json"}}), ".level.json"));
    const std::string kinds = f.err("level.check", Json{{"path", kLevel}, {"kinds", Json::array({"leak"})}});
    CHECK(has(kinds, "/kinds/0"));
    CHECK(has(kinds, "leaks"));  // did you mean
    CHECK(has(f.err("level.check", Json{{"path", kLevel}, {"kinds", Json::array()}}), "/kinds"));
    CHECK(has(f.err("level.check", Json{{"path", kLevel}, {"start", Json::array({1, 2})}}), "/start"));
    CHECK(has(f.err("level.check", Json{{"path", kLevel}, {"start", Json::array({1, "a", 3})}}), "/start/1"));
    CHECK(has(f.err("level.check", Json{{"path", kLevel}, {"height", 0}}), "/height"));
    CHECK(
        has(f.err("level.check", Json{{"path", kLevel}, {"height", 0}}), "/height: value 0 is below the minimum 0.01"));
    CHECK(has(f.err("level.check", Json{{"path", kLevel}, {"radius", "wide"}}), "/radius"));
    CHECK(has(f.err("level.check", Json{{"path", kLevel}, {"voxelSize", 0.001}}), "/voxelSize"));
    // a grid that is too fine for the level says which size to use
    LevelDoc big = make_level_doc();
    big.brushes.push_back(brush("floor", {0, -0.25, 0}, {40, 0.5, 40}));
    f.p.write("levels/big.level.json", level_doc_to_json(big).dump(2));
    CHECK(has(f.err("level.check", Json{{"path", "levels/big.level.json"}, {"voxelSize", 0.02}}), "Raise voxelSize"));
}

TEST_CASE("level.check only reads: the capability set has no writes") {
    Fixture f;
    const CommandInfo* info = f.e.commands().info("level.check");
    REQUIRE(info != nullptr);
    CHECK(info->capabilities == capability_sets::reads());
}
