// level.texture (tools/common/src/level_texture.cpp): the skeleton, the build, determinism, regenerate, the options sheet and its pick,
// undo and the errors. A level with a room, a door and stairs; small textures (8 texels per metre) so every test is fast.
#include <doctest.h>

#include <filesystem>
#include <set>
#include <string>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/scene/level_doc.h"
#include "fa/tooling/level_texture.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"

using namespace fa;
using namespace fa::testing;
namespace stdfs = std::filesystem;

namespace {

struct Fixture {
    ScratchShareHome home;
    TempDir tmp;
    std::string dir;
    CommandRegistry reg;
    Fixture() {
        dir = tmp.str();
        REQUIRE(create_project(dir, "2d-empty").ok());
        register_tooling_commands(reg, dir);
        write_level(room());
    }
    stdfs::path file(const std::string& rel) const {
        return stdfs::path(dir) / stdfs::path(std::u8string(rel.begin(), rel.end()));
    }
    static LevelBrush brush(const char* id, LevelBrushKind kind, Vec3 pos, Vec3 size,
                            LevelBrushMode mode = LevelBrushMode::Add) {
        LevelBrush b;
        b.id = id;
        b.kind = kind;
        b.mode = mode;
        b.position = pos;
        b.size = size;
        return b;
    }
    static LevelDoc room() {
        LevelDoc d = make_level_doc();
        d.texelsPerMetre = 8.0f;
        d.brushes.push_back(brush("block", LevelBrushKind::Box, {0, 0, 0}, {10, 4, 10}));
        d.brushes.push_back(brush("room", LevelBrushKind::Box, {0, 0, 0}, {8, 3, 8}, LevelBrushMode::Subtract));
        d.brushes.push_back(brush("door", LevelBrushKind::Box, {0, -0.25, 4.5}, {2, 2.5, 2}, LevelBrushMode::Subtract));
        LevelBrush stairs = brush("stairs", LevelBrushKind::Stairs, {0, -0.5, -2}, {2, 2, 2});
        stairs.steps = 4;
        d.brushes.push_back(stairs);
        return d;
    }
    void write_level(const LevelDoc& d, const char* rel = "levels/hall.level.json") {
        write_all(file(rel), level_doc_to_json(d).dump(2) + "\n");
    }
    std::string text(const std::string& rel) const { return read_all(file(rel)); }
    Json ok(const std::string& name, const Json& args) const {
        CommandResult r = reg.call(name, args);
        REQUIRE_MESSAGE(r.ok, name << ": " << r.error.dump());
        return r.result;
    }
    std::string err(const std::string& name, const Json& args) const {
        CommandResult r = reg.call(name, args);
        REQUIRE_FALSE_MESSAGE(r.ok, name);
        return r.error.dump();
    }
};

const char* kLevel = "levels/hall.level.json";

Json wall_plan() {
    return Json::parse(R"({"seed": 3, "roles": {
        "wall": {"preset": "brick", "color": "#a05030", "lowMask": {"height": 0.9, "blend": 0.3, "preset": "concrete"}},
        "floor": {"preset": "tiles"}},
      "trims": {"skirting": {"preset": "concrete", "height": 0.15}}})");
}

}  // namespace

TEST_CASE("level.texture without a plan returns the skeleton and writes nothing") {
    Fixture f;
    const std::string before = f.text(kLevel);
    const Json r = f.ok("level.texture", Json{{"path", kLevel}, {"brief", "a damp cellar"}});
    CHECK(f.text(kLevel) == before);
    CHECK(r["stage"] == "skeleton");
    CHECK(r["brief"] == "a damp cellar");
    CHECK(r["texelsPerMetre"].get<double>() == doctest::Approx(8.0));
    for (const char* role : {"wall", "floor", "tread", "riser", "ground", "ceiling"}) {
        if (std::string(role) == "ceiling") continue;  // the room has no ceiling brush
        REQUIRE_MESSAGE(r["roles"].contains(role), role);
        CHECK(r["roles"][role]["faces"].get<int>() > 0);
        CHECK(r["roles"][role]["area"].get<double>() > 0.0);
        CHECK(r["roles"][role]["suggestedMetresPerTile"].get<double>() > 0.0);
    }
    // the presets come from assets.generate_texture, not from a copy
    const CommandInfo* gen = f.reg.info("assets.generate_texture");
    REQUIRE(gen != nullptr);
    CHECK(r["presets"] == gen->inputSchema["properties"]["preset"]["enum"]);
    CHECK(r["presetKeys"].contains("color"));
    CHECK_FALSE(r["presetKeys"].contains("width"));
    CHECK(r["trims"]["skirting"]["count"].get<int>() > 0);
    CHECK(r["trims"]["openingFrame"]["count"].get<int>() > 0);
    CHECK(r["slots"].size() == 1);
    CHECK(r["planShape"].contains("roles"));
    CHECK(r["example"]["roles"].contains("wall"));
    // the example is a plan the command accepts
    const Json dry = f.ok("level.texture", Json{{"path", kLevel}, {"plan", r["example"]}, {"dryRun", true}});
    CHECK(dry["dryRun"] == true);
    CHECK(f.text(kLevel) == before);
    CHECK_FALSE(stdfs::exists(f.file("assets/textures/levels/hall")));
}

TEST_CASE(
    "level.texture builds materials, textures, slots and the texturing record; the same plan gives the same bytes") {
    Fixture f;
    const Json r = f.ok("level.texture", Json{{"path", kLevel}, {"brief", "brick cellar"}, {"plan", wall_plan()}});
    CHECK(r["stage"] == "build");
    const std::string folder = "assets/textures/levels/hall";
    CHECK(r["folder"] == folder);
    for (const char* name : {"wall.png", "wall_overlay.png", "wall.material.json", "wall.surface.glsl", "floor.png",
                             "floor.material.json", "trim_skirting.png", "trim_skirting.material.json"})
        CHECK_MESSAGE(stdfs::exists(f.file(folder + "/" + name)), name);
    // one texel density: 8 texels per metre, 2 m per tile = 16 px
    const Image wall = read_png(f.file(folder + "/wall.png"));
    CHECK(wall.width == 16);
    CHECK(wall.height == 16);
    CHECK(r["roles"]["wall"]["metresPerTile"].get<double>() == doctest::Approx(2.0));
    // the mask graph is in the material and valid
    const Json mat = parse_json(f.text(folder + "/wall.material.json"), "wall").value();
    std::set<std::string> types;
    for (const Json& n : mat["graph"]["nodes"]) types.insert(n["type"].get<std::string>());
    CHECK(types.count("position.world") == 1);
    CHECK(types.count("math.smoothstep") == 1);
    CHECK(types.count("math.oneminus") == 1);  // lowMask: the overlay is below the height
    CHECK(types.count("math.lerp") == 1);
    CHECK(mat["textures"].contains("overlayTex"));
    const Json valid = f.ok("material.graph.validate", Json{{"material", folder + "/wall.material.json"}});
    CHECK(valid["ok"] == true);
    // the slots point at the materials and the faces use them
    auto doc = parse_level_doc(parse_json(f.text(kLevel), kLevel).value(), kLevel);
    REQUIRE(doc.ok());
    const int wallSlot = level_material_index(*doc, "wall");
    REQUIRE(wallSlot >= 0);
    CHECK(doc->materials[std::size_t(wallSlot)].material == folder + "/wall.material.json");
    CHECK(level_material_index(*doc, "trim_skirting") >= 0);
    CHECK(level_material_index(*doc, "floor") >= 0);
    bool used = false;
    for (const LevelBrush& b : doc->brushes)
        for (const auto& [face, slot] : b.faceMaterials) used = used || slot == "wall";
    CHECK(used);
    // the recipe
    REQUIRE(doc->texturing.is_object());
    CHECK(doc->texturing["brief"] == "brick cellar");
    CHECK(doc->texturing["texelsPerMetre"].get<double>() == doctest::Approx(8.0));
    CHECK(doc->texturing["plan"] == wall_plan());
    CHECK(doc->texturing["roles"]["wall"]["slot"] == "wall");
    CHECK(doc->texturing["trims"]["skirting"]["count"].get<int>() > 0);
    CHECK(r.contains("restore"));

    // same plan, same bytes
    const std::string level1 = f.text(kLevel), png1 = f.text(folder + "/wall.png"),
                      over1 = f.text(folder + "/wall_overlay.png"), mat1 = f.text(folder + "/wall.material.json"),
                      glsl1 = f.text(folder + "/wall.surface.glsl");
    f.ok("level.texture", Json{{"path", kLevel}, {"brief", "brick cellar"}, {"plan", wall_plan()}});
    CHECK(f.text(kLevel) == level1);
    CHECK(f.text(folder + "/wall.png") == png1);
    CHECK(f.text(folder + "/wall_overlay.png") == over1);
    CHECK(f.text(folder + "/wall.material.json") == mat1);
    CHECK(f.text(folder + "/wall.surface.glsl") == glsl1);

    // assets.regenerate remakes a texture from the recipe assets.generate_texture kept
    write_all(f.file(folder + "/wall.png"), "spoiled");
    const CommandResult regen = f.reg.call("assets.regenerate", Json{{"path", folder + "/wall.png"}});
    REQUIRE_MESSAGE(regen.ok, regen.error.dump());
    CHECK(f.text(folder + "/wall.png") == png1);
}

TEST_CASE("level.texture: the restore of a build is the old document, and a dry run writes nothing") {
    Fixture f;
    const LevelDoc old = Fixture::room();
    const Json dry = f.ok("level.texture", Json{{"path", kLevel}, {"plan", wall_plan()}, {"dryRun", true}});
    CHECK(dry["files"].size() >= 8);
    CHECK_FALSE(stdfs::exists(f.file("assets/textures/levels/hall")));
    const Json r = f.ok("level.texture", Json{{"path", kLevel}, {"plan", wall_plan()}});
    REQUIRE(r["restore"].is_object());
    CHECK(r["restore"]["command"] == "level.restore");
    CHECK(r["restore"]["args"]["path"] == kLevel);
    CHECK(r["restore"]["args"]["doc"] == level_doc_to_json(old));
}

TEST_CASE("level.texture with options makes N swatches per role and review.pick rewrites the slot") {
    Fixture f;
    const std::string before = f.text(kLevel);
    const Json plan =
        Json::parse(R"({"roles": {"wall": {"preset": "plaster", "color": "#c0b090"}, "floor": {"preset": "tiles"}}})");
    const Json r = f.ok("level.texture", Json{{"path", kLevel}, {"plan", plan}, {"options", 3}});
    CHECK(r["stage"] == "options");
    CHECK(f.text(kLevel) == before);  // nothing changes until a pick
    REQUIRE(r["items"].size() == 6);
    CHECK(r["manifest"].is_string());
    const std::string manifest = f.text(r["manifest"].get<std::string>());
    CHECK(manifest.find(kLevelTextureSheetKind) != std::string::npos);
    CHECK(stdfs::exists(f.file("assets/textures/levels/hall/options/wall_2.png")));
    CHECK(stdfs::exists(f.file("assets/textures/levels/hall/options/floor_3.material.json")));
    CHECK_FALSE(stdfs::exists(f.file("assets/textures/levels/hall/wall.png")));  // only the variants are written

    const Json pick = f.ok("review.pick", Json{{"sheet", "latest"}, {"n", 2}});
    CHECK(pick["step"]["role"] == "wall");
    CHECK(pick["step"]["slot"] == "wall");
    auto doc = parse_level_doc(parse_json(f.text(kLevel), kLevel).value(), kLevel);
    REQUIRE(doc.ok());
    const int slot = level_material_index(*doc, "wall");
    REQUIRE(slot >= 0);
    CHECK(doc->materials[std::size_t(slot)].material == "assets/textures/levels/hall/options/wall_2.material.json");
    CHECK(level_material_index(*doc, "floor") < 0);  // the other role was not picked
    REQUIRE(doc->texturing.is_object());
    CHECK(doc->texturing["roles"]["wall"]["variant"] == 2);
}

TEST_CASE("level.texture pick: the next step names the slot; an old sheet, a deleted level and a changed level") {
    Fixture f;
    const Json plan = Json::parse(
        R"({"roles": {"wall": {"preset": "plaster", "color": "#c0b090"}}, "trims": {"skirting": {"preset": "concrete"}}})");
    const Json first = f.ok("level.texture", Json{{"path", kLevel}, {"plan", plan}, {"options", 2}});
    bool trimWarned = false;
    for (const Json& w : first["warnings"])
        trimWarned = trimWarned || w.get<std::string>().find("trims and decals") != std::string::npos;
    CHECK(trimWarned);
    // the same folder made again: the first sheet is out of date and refuses, the newest works
    const Json plan2 = Json::parse(R"({"seed": 9, "roles": {"wall": {"preset": "concrete"}}})");
    const Json second = f.ok("level.texture", Json{{"path", kLevel}, {"plan", plan2}, {"options", 2}});
    REQUIRE(first["manifest"].is_string());
    REQUIRE(second["manifest"].is_string());
    if (first["manifest"] != second["manifest"] &&
        first["manifest"].get<std::string>().find("sheet-0001") != std::string::npos) {
        const std::string e = f.err("review.pick", Json{{"sheet", "sheet-0001"}, {"n", 1}});
        CHECK_MESSAGE(e.find("out of date") != std::string::npos, e);
    }
    // a level deleted after the sheet: nothing is applied
    const std::string before = f.text(kLevel);
    stdfs::remove(f.file(kLevel));
    const std::string gone = f.err("review.pick", Json{{"sheet", "latest"}, {"n", 1}});
    CHECK(gone.find("does not exist") != std::string::npos);
    f.write_level(Fixture::room());
    // a level that changed since is fine: the slot is set on what the level is now
    LevelDoc changed = Fixture::room();
    changed.brushes.push_back(Fixture::brush("pillar", LevelBrushKind::Box, {2, 0, 2}, {1, 3, 1}));
    f.write_level(changed);
    const Json pick = f.ok("review.pick", Json{{"sheet", "latest"}, {"n", 2}});
    REQUIRE(pick["nextSteps"].size() >= 1);
    CHECK(pick["nextSteps"][0].get<std::string>().find("now uses the chosen look") != std::string::npos);
    (void)before;
}

TEST_CASE("level.texture: a plan of other roles adds to the record, its seed is the plan's, and an existing material "
          "is a role") {
    Fixture f;
    write_all(f.file("assets/ext.material.json"), "{}");
    Json plan = Json::parse(
        R"({"seed": 7, "roles": {"wall": {"preset": "plaster"}}, "decals": [{"name": "stain", "on": "wall", "preset": "dirt", "size": [1, 0.6]}]})");
    f.ok("level.texture", Json{{"path", kLevel}, {"plan", plan}, {"brief", "a cellar"}});
    plan = Json::parse(R"({"roles": {"floor": {"material": "assets/ext.material.json"}}})");
    f.ok("level.texture", Json{{"path", kLevel}, {"plan", plan}});
    auto doc = parse_level_doc(parse_json(f.text(kLevel), kLevel).value(), kLevel);
    REQUIRE(doc.ok());
    const Json& t = doc->texturing;
    REQUIRE(t.is_object());
    CHECK(t["roles"].contains("wall"));
    CHECK(t["roles"].contains("floor"));
    CHECK(t["plan"]["roles"].contains("wall"));
    CHECK(t["plan"]["roles"].contains("floor"));
    CHECK(t["decals"].size() == 1);
    CHECK(t["brief"] == "a cellar");
    CHECK(t["seed"] == 1);  // the second call had no plan seed: the argument's 1
    bool hasDecalFile = false;
    for (const Json& file : t["files"])
        hasDecalFile = hasDecalFile || file.get<std::string>().find("decal_stain") != std::string::npos;
    CHECK(hasDecalFile);
    const int floorSlot = level_material_index(*doc, "floor");
    REQUIRE(floorSlot >= 0);
    CHECK(doc->materials[std::size_t(floorSlot)].material == "assets/ext.material.json");
}

TEST_CASE("level.texture: bad texture values and decal names are pointer errors even in a dry run; two levels do not "
          "share a folder") {
    Fixture f;
    std::string e = f.err("level.texture",
                          Json{{"path", kLevel},
                               {"dryRun", true},
                               {"plan", Json::parse(R"({"roles": {"wall": {"preset": "brick", "bond": "zigzag"}}})")}});
    CHECK(e.find("/plan/roles/wall") != std::string::npos);
    CHECK(e.find("bond") != std::string::npos);
    e = f.err(
        "level.texture",
        Json{{"path", kLevel},
             {"dryRun", true},
             {"plan", Json::parse(R"({"decals": [{"name": 5, "on": "wall", "preset": "dirt", "size": [1, 1]}]})")}});
    CHECK(e.find("/plan/decals/0/name") != std::string::npos);
    e = f.err(
        "level.texture",
        Json{
            {"path", kLevel},
            {"dryRun", true},
            {"plan",
             Json::parse(
                 R"({"decals": [{"name": "Stain", "on": "wall", "preset": "dirt", "size": [1, 1]}, {"name": "stain", "on": "wall", "preset": "dirt", "size": [1, 1]}]})")}});
    CHECK(e.find("/plan/decals/1/name") != std::string::npos);
    CHECK_FALSE(stdfs::exists(f.file("assets/textures/levels/hall")));

    // another level with the same file name, in another folder, once the first keeps its textures there
    f.ok("level.texture",
         Json{{"path", kLevel}, {"plan", Json::parse(R"({"roles": {"wall": {"preset": "plaster"}}})")}});
    f.write_level(Fixture::room(), "maps/hall.level.json");
    e = f.err("level.texture", Json{{"path", "maps/hall.level.json"},
                                    {"plan", Json::parse(R"({"roles": {"wall": {"preset": "plaster"}}})")}});
    CHECK(e.find("overwrite each other") != std::string::npos);
    CHECK(e.find("levels/hall.level.json") != std::string::npos);
}

TEST_CASE("level.texture errors name the pointer, suggest the nearest name and teach") {
    Fixture f;
    const auto plan_err = [&](const char* planText) {
        return f.err("level.texture", Json{{"path", kLevel}, {"plan", Json::parse(planText)}});
    };
    std::string e = plan_err(R"({"roles": {"wal": {"preset": "brick"}}})");
    CHECK(e.find("/plan/roles/wal") != std::string::npos);
    CHECK(e.find("wall") != std::string::npos);
    e = plan_err(R"({"roles": {"wall": {"preset": "brik"}}})");
    CHECK(e.find("/plan/roles/wall/preset") != std::string::npos);
    CHECK(e.find("brick") != std::string::npos);
    e = plan_err(R"({"roles": {"wall": {"preset": "brick", "colour": "#fff"}}})");
    CHECK(e.find("/plan/roles/wall/colour") != std::string::npos);
    CHECK(e.find("color") != std::string::npos);
    e = plan_err(R"({"roles": {"wall": {"preset": "brick", "width": 64}}})");
    CHECK(e.find("/plan/roles/wall/width") != std::string::npos);
    CHECK(e.find("density") != std::string::npos);
    e = plan_err(R"({"roles": {"wall": {"preset": "brick", "material": "assets/x.material.json"}}})");
    CHECK(e.find("/plan/roles/wall") != std::string::npos);
    e = plan_err(
        R"({"roles": {"wall": {"preset": "brick", "lowMask": {"height": 1, "preset": "dirt"}, "heightMask": {"height": 1, "preset": "dirt"}}}})");
    CHECK(e.find("/plan/roles/wall/heightMask") != std::string::npos);
    e = plan_err(R"({"trims": {"skirtng": {"preset": "wood"}}})");
    CHECK(e.find("skirting") != std::string::npos);
    e = plan_err(R"({"roles": {}})");
    CHECK(e.find("/plan") != std::string::npos);
    // arguments
    e = f.err("level.texture", Json{{"path", kLevel}, {"options", 3}});
    CHECK(e.find("/options") != std::string::npos);
    CHECK(e.find("without `plan`") != std::string::npos);
    e = f.err("level.texture", Json{{"path", kLevel}, {"plan", wall_plan()}, {"options", 9}});
    CHECK(e.find("/options") != std::string::npos);
    e = f.err("level.texture", Json{{"path", "levels/none.level.json"}});
    CHECK(e.find("does not exist") != std::string::npos);
    e = f.err("level.texture", Json{{"path", "levels/hall.json"}});
    CHECK(e.find(".level.json") != std::string::npos);
    // nothing was written by any of the failures
    CHECK_FALSE(stdfs::exists(f.file("assets/textures/levels/hall")));
}

TEST_CASE("level.texture refuses a plan that needs more than 64 slots") {
    Fixture f;
    LevelDoc d = Fixture::room();
    for (int i = 0; i < 62; ++i) {
        LevelMaterial m;
        m.name = "m" + std::to_string(i);
        d.materials.push_back(m);
    }
    f.write_level(d);
    const std::string before = f.text(kLevel);
    const std::string e =
        f.err("level.texture", Json{{"path", kLevel}, {"plan", wall_plan()}});  // wall, floor and trim_skirting: 3 new
    CHECK(e.find("64") != std::string::npos);
    CHECK(e.find("/plan") != std::string::npos);
    CHECK(f.text(kLevel) == before);
}
