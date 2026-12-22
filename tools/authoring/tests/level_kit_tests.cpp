// level.kit_fit (tools/authoring/src/level_kit_commands.cpp): the report, apply "scene" (one group, a second run replaces it, other
// entities untouched) and the errors that teach. The fit itself is tested in engine/scene/tests/test_level_kit.cpp.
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
        dir = fs::make_temp_dir("fa_levkit_test").value();
        std::ofstream(dir / "factoria.json", std::ios::binary) << R"({
  "format": "factoria.project/1", "name": "Level Kit Test", "id": "com.example.levkit",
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

LevelDoc room_doc() {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(brush("block", {0, 0, 0}, {10, 4, 10}));
    d.brushes.push_back(brush("room", {0, 0, 0}, {8, 3, 8}, LevelBrushMode::Subtract));
    d.brushes.push_back(brush("door", {0.5f, -0.5f, 4.5f}, {1, 2, 2}, LevelBrushMode::Subtract));
    return d;
}

std::string prefab(const char* id, const char* lo, const char* hi, const char* tag) {
    return std::string(R"({"format":"factoria.prefab/1","entity":{"id":")") + id +
           R"(","components":{"Transform":{"position":[5,5,5]},"LevelPiece":{"autoBounds":false,"boundsMin":)" + lo +
           ",\"boundsMax\":" + hi + ",\"tags\":[\"" + tag + "\"]}}}}";
}

void write_kit(const Fixture& f, bool withWall = true, const char* doorHi = "[1,2,0]") {
    if (withWall) {
        f.p.write("prefabs/kit/wall2.prefab.json", prefab("wall2", "[0,0,-0.2]", "[2,3,0]", "wall"));
        f.p.write("prefabs/kit/wall1.prefab.json", prefab("wall1", "[0,0,-0.2]", "[1,3,0]", "wall"));
    }
    f.p.write("prefabs/kit/corner.prefab.json", prefab("corner", "[-1,0,-1]", "[0,3,0]", "corner"));
    f.p.write("prefabs/kit/door.prefab.json", prefab("door", "[0,0,-0.2]", doorHi, "door"));
    f.p.write("prefabs/kit/floor.prefab.json", prefab("floor", "[0,-0.2,0]", "[2,0,2]", "floor"));
}

const char* kLevel = "levels/hall.level.json";

std::size_t count_named(Engine& e, const char* name) {
    std::size_t n = 0;
    for (Entity en : e.world().entities())
        if (e.world().info(en).name == name) ++n;
    return n;
}

}  // namespace

TEST_CASE("level.kit_fit reports the fit of a kit, writes nothing and changes nothing") {
    Fixture f;
    const CommandInfo* info = f.e.commands().info("level.kit_fit");
    REQUIRE(info != nullptr);
    CHECK(info->description.find("Example") != std::string::npos);
    CHECK(info->inputSchema["additionalProperties"] == false);
    for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
        CHECK_MESSAGE(it.value().contains("description"), it.key());
    CHECK(info->capabilities.has(Capability::State));
    CHECK(info->capabilities.has(Capability::WriteProject));
    // review.sheet lives in tooling, above authoring: a stand-in with the real label rule (at most 80 characters)
    CommandInfo sheet;
    sheet.name = "review.sheet";
    sheet.summary = "test stand-in";
    sheet.description = "test stand-in";
    sheet.readOnly = false;
    sheet.inputSchema = Json::object({{"type", "object"}});
    f.e.commands().add(sheet, [](const Json& a) -> Json {
        for (const Json& it : a["items"])
            if (it.contains("label") && it["label"].get<std::string>().size() > 80)
                throw CommandError("invalid_argument", "label too long", "shorten");
        return Json::object({{"sheet", ".factoria/review/sheet-0001"}, {"items", a["items"].size()}});
    });
    f.p.write(kLevel, level_doc_to_json(room_doc()).dump(2));
    write_kit(f);
    const std::string before = f.p.text(kLevel);
    const std::size_t entities = f.e.world().entities().size();
    auto r = f.ok("level.kit_fit", Json{{"path", kLevel}, {"kit", "prefabs/kit"}});
    CHECK(f.p.text(kLevel) == before);
    CHECK(f.e.world().entities().size() == entities);
    const Json& j = r.result;
    CHECK(j["apply"] == "none");
    CHECK(j["fits"] == true);
    CHECK(j["findingCount"] == 0);
    CHECK(j["kitPieces"].size() == 5);
    CHECK(j["kitPieces"][0]["kindSource"] == "tag");
    CHECK(j["placementsByRole"]["door"] == 1);
    CHECK(j["placementsByRole"]["corner"] == 4);
    CHECK(j["placementsByRole"]["wall"] == 12);
    CHECK(j["placementsByRole"]["floor"] == 16);
    CHECK_FALSE(j.contains("group"));

    // a list of prefabs works like the folder; a door piece 1.2 m wide does not fit the 1 m doorway
    write_kit(f, true, "[1.2,2,0]");
    auto list = f.ok("level.kit_fit",
                     Json{{"path", kLevel},
                          {"kit", Json::array({"prefabs/kit/wall2.prefab.json", "prefabs/kit/wall1.prefab.json",
                                               "prefabs/kit/corner.prefab.json", "prefabs/kit/door.prefab.json",
                                               "prefabs/kit/floor.prefab.json"})},
                          {"review", true}});
    CHECK(list.result["fits"] == false);
    REQUIRE(list.result["findings"].size() >= 1);
    CHECK(list.result["findings"][0]["kind"] == "opening_unfit");
    CHECK(list.result["findings"][0]["hint"].get<std::string>().find("door piece") != std::string::npos);
    CHECK_MESSAGE(list.result["review"]["made"] == true, list.result["review"].dump());
    CHECK(f.p.text("levels/hall.kitfit/gap1.png").size() > 100);
}

TEST_CASE("level.kit_fit apply scene puts one group in the scene and a second run replaces it") {
    Fixture f;
    f.p.write(kLevel, level_doc_to_json(room_doc()).dump(2));
    write_kit(f);
    Entity bystander = f.e.world().create("bystander");
    auto first = f.ok("level.kit_fit", Json{{"path", kLevel}, {"kit", "prefabs/kit"}, {"apply", "scene"}});
    const Json& g = first.result["group"];
    CHECK(g["pieces"] == 33);
    CHECK(g["replaced"] == 0);
    CHECK(count_named(f.e, "hall kit") == 1);
    const Entity group = f.e.world().find("hall kit");
    REQUIRE(group);
    CHECK(f.e.world().children(group).size() == 33);
    // the piece's own root transform is replaced by the placement
    for (Entity c : f.e.world().children(group)) {
        const Transform* t = f.e.world().get<Transform>(c);
        REQUIRE(t != nullptr);
        CHECK(std::fabs(t->position.y - 5.0f) > 0.5f);
    }
    const std::size_t total = f.e.world().entities().size();

    auto second = f.ok("level.kit_fit", Json{{"path", kLevel}, {"kit", "prefabs/kit"}, {"apply", "scene"}});
    CHECK(second.result["group"]["replaced"] == 1);
    CHECK(count_named(f.e, "hall kit") == 1);
    CHECK(f.e.world().entities().size() == total);
    CHECK(f.e.world().alive(bystander));

    // a parent that does not exist is refused before anything is touched
    const std::string e = f.err(
        "level.kit_fit", Json{{"path", kLevel}, {"kit", "prefabs/kit"}, {"apply", "scene"}, {"parent", "nobody"}});
    CHECK(e.find("/parent") != std::string::npos);
    CHECK(count_named(f.e, "hall kit") == 1);
}

TEST_CASE("level.kit_fit apply scene: a kit prefab with a bad child is refused before anything changes") {
    Fixture f;
    f.p.write(kLevel, level_doc_to_json(room_doc()).dump(2));
    write_kit(f);
    f.ok("level.kit_fit", Json{{"path", kLevel}, {"kit", "prefabs/kit"}, {"apply", "scene"}});
    const std::size_t total = f.e.world().entities().size();
    const Entity before = f.e.world().find("hall kit");
    REQUIRE(before);
    f.p.write("prefabs/kit/door.prefab.json",
              R"({"format":"factoria.prefab/1","entity":{"id":"door","components":{"Transform":{"position":[5,5,5]},)"
              R"("LevelPiece":{"autoBounds":false,"boundsMin":[0,0,-0.2],"boundsMax":[1,2,0],"tags":["door"]}},)"
              R"("children":[{"id":"bad","components":{"NoSuchComponent":{}}}]}})");
    const std::string e = f.err("level.kit_fit", Json{{"path", kLevel}, {"kit", "prefabs/kit"}, {"apply", "scene"}});
    CHECK(e.find("door.prefab.json") != std::string::npos);
    CHECK(e.find("Nothing was changed") != std::string::npos);
    CHECK(count_named(f.e, "hall kit") == 1);
    CHECK(f.e.world().alive(before));  // the earlier group is still there
    CHECK(f.e.world().entities().size() == total);
}

TEST_CASE("level.kit_fit errors name the argument, say what is wrong and how to fix it") {
    Fixture f;
    f.p.write(kLevel, level_doc_to_json(room_doc()).dump(2));
    stdfs::create_directories(f.p.dir / "prefabs" / "empty");
    std::string e = f.err("level.kit_fit", Json{{"path", kLevel}, {"kit", "prefabs/empty"}});
    CHECK(e.find("/kit") != std::string::npos);
    CHECK(e.find("holds no *.prefab.json") != std::string::npos);

    f.p.write("prefabs/bad/broken.prefab.json", "{ not json");
    e = f.err("level.kit_fit", Json{{"path", kLevel}, {"kit", "prefabs/bad"}});
    CHECK(e.find("broken.prefab.json") != std::string::npos);
    CHECK(e.find("did not load") != std::string::npos);

    write_kit(f, false);
    e = f.err("level.kit_fit", Json{{"path", kLevel}, {"kit", "prefabs/kit"}});
    CHECK(e.find("no wall piece") != std::string::npos);

    write_kit(f);
    e = f.err("level.kit_fit", Json{{"path", kLevel}, {"kit", Json::array({"prefabs/kit/wal2.prefab.json"})}});
    CHECK(e.find("/kit/0") != std::string::npos);
    CHECK(e.find("wall2") != std::string::npos);  // did you mean
    e = f.err("level.kit_fit", Json{{"path", kLevel}, {"kit", "prefabs/kt"}});
    CHECK(e.find("does not exist") != std::string::npos);
    CHECK(e.find("prefabs/kit") != std::string::npos);
    e = f.err("level.kit_fit", Json{{"path", kLevel}, {"kit", "prefabs/kit/wall2.prefab.json"}});
    CHECK(e.find("is a file") != std::string::npos);
    e = f.err("level.kit_fit", Json{{"path", kLevel}, {"kit", "prefabs/kit"}, {"tolerance", 5}});
    CHECK(e.find("/tolerance") != std::string::npos);
    e = f.err("level.kit_fit", Json{{"path", kLevel}, {"kit", "prefabs/kit"}, {"apply", "file"}});
    CHECK(e.find("/apply") != std::string::npos);
    e = f.err("level.kit_fit", Json{{"path", kLevel}, {"kit", "prefabs/kit"}, {"tolerence", 0.1}});
    CHECK(e.find("tolerance") != std::string::npos);
    e = f.err("level.kit_fit", Json{{"path", "levels/none.level.json"}, {"kit", "prefabs/kit"}});
    CHECK(e.find("does not exist") != std::string::npos);
}
