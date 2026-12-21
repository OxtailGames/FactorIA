// level.roles (tools/authoring/src/level_roles_command.cpp): the surface roles, wall spans, openings, trims and texel density of a
// level document, read-only. The analysis itself is tested in engine/scene/tests/test_level_roles.cpp.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>
#include <sstream>

#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"
#include "fa/scene/level_doc.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct TempProject {
    stdfs::path dir;
    TempProject() {
        dir = fs::make_temp_dir("fa_levroles_test").value();
        std::ofstream(dir / "factoria.json", std::ios::binary) << R"({
  "format": "factoria.project/1", "name": "Level Roles Test", "id": "com.example.levroles",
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

LevelDoc room_with_door() {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(brush("block", {0, 0, 0}, {10, 4, 10}));
    d.brushes.push_back(brush("room", {0, 0, 0}, {8, 3, 8}, LevelBrushMode::Subtract));
    d.brushes.push_back(brush("door", {0, -0.25, 4.5}, {2, 2.5, 2}, LevelBrushMode::Subtract));
    return d;
}

const char* kLevel = "levels/hall.level.json";

}  // namespace

TEST_CASE("level.roles reports the roles, spans, openings and trims of a level and writes nothing") {
    Fixture f;
    const CommandInfo* info = f.e.commands().info("level.roles");
    REQUIRE(info != nullptr);
    CHECK(info->description.find("Example") != std::string::npos);
    CHECK(info->inputSchema["additionalProperties"] == false);
    for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
        CHECK_MESSAGE(it.value().contains("description"), it.key());
    f.p.write(kLevel, level_doc_to_json(room_with_door()).dump(2));
    const std::string before = f.p.text(kLevel);
    auto r = f.ok("level.roles", Json{{"path", kLevel}});
    CHECK(f.p.text(kLevel) == before);
    const Json& j = r.result;
    CHECK(j["areaByRole"]["floor"].get<double>() > 60.0);
    CHECK(j["areaByRole"]["ground"].get<double>() == doctest::Approx(100.0).epsilon(1e-2));
    CHECK(j["areaByRole"]["wall"].get<double>() > 100.0);
    CHECK(j["texelsPerMetre"].get<double>() == 128.0);
    CHECK(j["densityIssues"].empty());
    bool door = false;
    for (const Json& s : j["wallSpans"])
        for (const Json& o : s["openings"])
            if (o["kind"] == "door") {
                door = true;
                CHECK(o["width"].get<double>() == doctest::Approx(2.0).epsilon(1e-3));
                CHECK(o["height"].get<double>() == doctest::Approx(2.5).epsilon(1e-3));
            }
    CHECK(door);
    std::size_t frames = 0, skirting = 0;
    for (const Json& t : j["trims"]) {
        frames += t["kind"] == "openingFrame" ? 1 : 0;
        skirting += t["kind"] == "skirting" ? 1 : 0;
    }
    CHECK(frames == 7);  // inside: two jambs and a lintel; the same hole in the outside face: four
    CHECK(j["brushCount"] == 3);
    CHECK(j["slopeLimitDeg"] == 45.0);
    CHECK(skirting == 5);  // three walls and the fourth split by the door: the reveals of the doorway get none
    CHECK(j["trimCount"].get<std::size_t>() == j["trims"].size());
    // every face of every brush is listed, and the cut's faces inside another cut are hidden
    REQUIRE(j["brushes"].size() == 3);
    CHECK(j["brushes"][0]["faces"].size() == 6);
    // the same call twice gives the same answer
    CHECK(f.ok("level.roles", Json{{"path", kLevel}}).result == r.result);

    // `brushes` limits the faces and surfaces
    auto some = f.ok("level.roles", Json{{"path", kLevel}, {"brushes", Json::array({"room"})}});
    REQUIRE(some.result["brushes"].size() == 1);
    CHECK(some.result["brushes"][0]["id"] == "room");
    for (const Json& s : some.result["surfaces"]) CHECK(s["brush"] == "room");
    CHECK(some.result["wallSpanCount"] == j["wallSpanCount"]);
}

TEST_CASE("level.roles errors name the argument and teach") {
    Fixture f;
    f.p.write(kLevel, level_doc_to_json(room_with_door()).dump(2));
    CHECK(f.err("level.roles", Json{{"path", "levels/none.level.json"}}).find("does not exist") != std::string::npos);
    CHECK(f.err("level.roles", Json{{"path", "levels/hall.json"}}).find(".level.json") != std::string::npos);
    const std::string unknown = f.err("level.roles", Json{{"path", kLevel}, {"brushes", Json::array({"romo"})}});
    CHECK(unknown.find("/brushes/0") != std::string::npos);
    CHECK(unknown.find("room") != std::string::npos);
    const std::string notNumber = f.err("level.roles", Json{{"path", kLevel}, {"stepMaxHeight", "tall"}});
    CHECK(notNumber.find("/stepMaxHeight") != std::string::npos);
    CHECK(notNumber.find("hint") != std::string::npos);
    CHECK(notNumber.find("\"hint\":\"\"") == std::string::npos);
    CHECK(f.ok("level.roles", Json{{"path", kLevel}, {"slopeLimitDeg", 33.6}}).result["slopeLimitDeg"] == 33.6);
    CHECK(f.err("level.roles", Json{{"path", kLevel}, {"slopeLimitDeg", 120}}).find("/slopeLimitDeg") !=
          std::string::npos);
    f.p.write("levels/broken.level.json", "{\"format\": \"nope\"}");
    CHECK(f.err("level.roles", Json{{"path", "levels/broken.level.json"}}).find("format") != std::string::npos);
}

TEST_CASE("level.roles reports the slots whose texel density is off") {
    Fixture f;
    LevelDoc d = make_level_doc();
    d.brushes.push_back(brush("floor", {0, 0, 0}, {4, 1, 4}));
    LevelMaterial brick;
    brick.name = "brick";
    brick.texture = "assets/brick.png";
    brick.metresPerTile = 1.0f;  // a 256 px texture over 1 m: 256 texels per metre against the 128 asked for
    d.materials.insert(d.materials.begin(), brick);
    f.p.write(kLevel, level_doc_to_json(d).dump(2));
    Image img;
    img.width = img.height = 256;
    img.rgba.assign(256 * 256 * 4, 255);
    const auto png = encode_png(img);
    f.p.write("assets/brick.png", std::string(png.begin(), png.end()));
    auto r = f.ok("level.roles", Json{{"path", kLevel}});
    REQUIRE(r.result["densityIssues"].size() == 1);
    const Json& is = r.result["densityIssues"][0];
    CHECK(is["slot"] == "brick");
    CHECK(is["texelsU"].get<double>() == doctest::Approx(256.0));
    CHECK(is["suggestedMetresPerTile"].get<double>() == doctest::Approx(2.0));
    CHECK(is["message"].get<std::string>().find("/materials/0") != std::string::npos);
    CHECK_FALSE(is["hint"].get<std::string>().empty());
}
