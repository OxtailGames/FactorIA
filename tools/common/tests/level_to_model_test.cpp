// level.to_model (docs/modeling/MODELING_LEVELS.md, "From greybox to a model"): a room with a door cut, stairs, an arch, a clipped wedge
// and two material slots become a model document that evaluates to the level's own solid, with parts per slot, the level's uvs, an
// optional bevel and wear, a group restriction, teaching errors and the same bytes on every run.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <set>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/scene/level_brush.h"
#include "fa/scene/level_doc.h"
#include "fa/scene/model_doc.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"

using namespace fa;
using namespace fa::testing;
namespace stdfs = std::filesystem;

namespace {

LevelBrush brush(const char* id, LevelBrushKind kind, LevelBrushMode mode, Vec3 pos, Vec3 size,
                 const char* material = "default") {
    LevelBrush b;
    b.id = id;
    b.kind = kind;
    b.mode = mode;
    b.position = pos;
    b.size = size;
    b.material = material;
    return b;
}

LevelDoc room_level() {
    LevelDoc d = make_level_doc();
    LevelMaterial brick;
    brick.name = "brick";
    brick.color = {180, 80, 60, 255};
    brick.metresPerTile = 1.5f;
    d.materials.insert(d.materials.begin(), brick);
    d.groups.push_back(LevelGroup{"hall", "Hall", "", true, false});
    LevelBrush shell = brush("shell", LevelBrushKind::Box, LevelBrushMode::Add, {0, 1.5f, 0}, {8, 3, 6}, "brick");
    shell.faceMaterials = {{"+y", "default"}};
    shell.group = "hall";
    LevelBrush inner =
        brush("inner", LevelBrushKind::Box, LevelBrushMode::Subtract, {0, 1.5f, 0}, {7.5f, 2.5f, 5.5f}, "brick");
    inner.group = "hall";
    LevelBrush door = brush("door", LevelBrushKind::Box, LevelBrushMode::Subtract, {0, 1.0f, 3}, {1.5f, 2, 1}, "brick");
    door.group = "hall";
    d.brushes = {shell, inner, door};
    LevelBrush stairs = brush("stairs", LevelBrushKind::Stairs, LevelBrushMode::Add, {12, 1, 0}, {2, 2, 4}, "default");
    stairs.steps = 5;
    LevelBrush arch = brush("arch", LevelBrushKind::Arch, LevelBrushMode::Add, {12, 1.5f, 10}, {4, 3, 0.5f}, "brick");
    arch.openingWidth = 1.5f;
    arch.openingHeight = 2.2f;
    LevelBrush wedge = brush("wedge", LevelBrushKind::Wedge, LevelBrushMode::Add, {-12, 1, 0}, {3, 2, 4}, "default");
    wedge.clips.push_back(LevelClip{Vec3{1, 0, 0}, 0.5f});
    d.brushes.push_back(stairs);
    d.brushes.push_back(arch);
    d.brushes.push_back(wedge);
    return d;
}

struct LevelProject {
    ScratchShareHome home;
    TempDir tmp;
    std::string dir;
    CommandRegistry reg;
    LevelProject() {
        dir = tmp.str();
        REQUIRE(create_project(dir, "3d-empty").ok());
        register_tooling_commands(reg, dir);
    }
    stdfs::path file(const std::string& rel) const {
        return stdfs::path(dir) / stdfs::path(std::u8string(rel.begin(), rel.end()));
    }
    void write(const std::string& rel, const std::string& text) const { write_all(file(rel), text); }
    void write_level(const std::string& rel, const LevelDoc& d) const { write(rel, level_doc_to_json(d).dump(2)); }
    bool exists(const std::string& rel) const { return stdfs::exists(file(rel)); }
    CommandResult call(const Json& args) const { return reg.call("level.to_model", args); }
    Json ok(const Json& args) const {
        CommandResult r = call(args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
};

struct RootGuard {  // the VFS project root while a document is loaded
    stdfs::path saved = fs::project_root();
    explicit RootGuard(const std::string& dir) { fs::set_project_root(dir); }
    ~RootGuard() { fs::set_project_root(saved); }
};

Json args(const char* level, const char* out) { return Json::object({{"path", level}, {"out", out}}); }

bool has(const std::string& s, const std::string& needle) { return s.find(needle) != std::string::npos; }

double fold_volume(const LevelDoc& d, const LevelDoc& slots, std::size_t first = 0,
                   std::size_t last = std::size_t(-1)) {
    std::vector<LevelFoldItem> items;
    for (std::size_t i = first; i < d.brushes.size() && i < last; ++i) {
        auto m = brush_mesh(d, i);
        REQUIRE(m.ok());
        items.push_back({i, d.brushes[i].mode, std::move(*m)});
    }
    (void)slots;
    auto f = level_fold(items);
    REQUIRE(f.ok());
    return model_mesh_stats(*f).volume;
}

}  // namespace

TEST_CASE("level.to_model: the model is the level's solid, with parts per slot") {
    LevelProject p;
    const LevelDoc level = room_level();
    p.write_level("assets/levels/hall.level.json", level);
    Json a = args("assets/levels/hall.level.json", "assets/models/hall.model.json");
    a["bevel"] = false;
    a["wear"] = false;
    const Json r = p.ok(a);
    CHECK(r["baked"].get<bool>());
    CHECK(r["brushes"].get<int>() == 6);
    CHECK(r["parts"].size() == 2);
    CHECK(p.exists("assets/models/hall.model.json"));
    CHECK(p.exists("assets/models/hall.glb"));
    CHECK(p.exists("assets/models/hall.brushes/0000.glb"));

    // the same volume and about the same triangles as the level's own fold
    const double levelVolume = fold_volume(level, level);
    CHECK(std::abs(r["model"]["volume"].get<double>() - levelVolume) <= 1e-3 * std::abs(levelVolume));
    CHECK(std::abs(r["levelSolid"]["volume"].get<double>() - levelVolume) <= 1e-3 * std::abs(levelVolume));
    CHECK(r["model"]["volumeDifference"].get<double>() < 1e-3);
    const double levelTris = r["levelSolid"]["triangles"].get<double>(),
                 modelTris = r["model"]["triangles"].get<double>();
    CHECK(std::abs(modelTris - levelTris) <= 0.05 * levelTris);
    CHECK(r["model"]["closed"].get<bool>());

    // parts = the slots, and the document is an ordinary model that parses and evaluates again
    RootGuard root(p.dir);
    auto doc = load_model_doc("assets/models/hall.model.json");
    REQUIRE(doc.ok());
    auto built = evaluate_model(*doc);
    REQUIRE(built.ok());
    std::set<std::string> parts;
    for (const ModelPartInfo& part : built->parts) parts.insert(part.part);
    CHECK(parts == std::set<std::string>{"brick", "default"});
    CHECK(doc->materials.size() == 2);

    // the uvs are the level's: every vertex that has a twin (same place, same normal) in the level's folded mesh has its uv
    std::vector<LevelFoldItem> items;
    for (std::size_t i = 0; i < level.brushes.size(); ++i)
        items.push_back({i, level.brushes[i].mode, *brush_mesh(level, i)});
    auto folded = level_fold(items);
    REQUIRE(folded.ok());
    REQUIRE(level_world_uv(*folded, level.materials).ok());
    const MeshData& d = built->data;
    std::size_t matched = 0, mismatched = 0;
    for (std::size_t v = 0; v < d.vertex_count(); ++v) {
        const Vec3 pos{d.positions[v * 3], d.positions[v * 3 + 1], d.positions[v * 3 + 2]};
        const Vec3 n{d.normals[v * 3], d.normals[v * 3 + 1], d.normals[v * 3 + 2]};
        if (std::abs(n.y) < 0.99f && std::abs(n.x) < 0.99f && std::abs(n.z) < 0.99f) continue;  // flat faces only
        for (std::size_t w = 0; w < folded->positions.size(); ++w) {
            const Vec3 q = folded->positions[w], m = folded->normals[w];
            if (std::abs(q.x - pos.x) > 1e-3f || std::abs(q.y - pos.y) > 1e-3f || std::abs(q.z - pos.z) > 1e-3f)
                continue;
            if (n.x * m.x + n.y * m.y + n.z * m.z < 0.99f) continue;
            if (std::abs(folded->uvs[w].x - d.uvs[v * 2]) < 1e-3f &&
                std::abs(folded->uvs[w].y - d.uvs[v * 2 + 1]) < 1e-3f)
                ++matched;
            else
                ++mismatched;
            break;
        }
    }
    CHECK(matched > 20);
    CHECK(mismatched == 0);
}

TEST_CASE("level.to_model: bevel changes the edges, not the volume much") {
    LevelProject p;
    LevelDoc level = make_level_doc();
    level.brushes.push_back(brush("a", LevelBrushKind::Box, LevelBrushMode::Add, {0, 1, 0}, {4, 2, 3}));
    level.brushes.push_back(brush("b", LevelBrushKind::Box, LevelBrushMode::Subtract, {1.5f, 1, 0}, {1, 1, 1}));
    p.write_level("assets/levels/box.level.json", level);
    Json plain = args("assets/levels/box.level.json", "assets/models/plain.model.json");
    plain["bevel"] = false;
    plain["wear"] = false;
    Json beveled = args("assets/levels/box.level.json", "assets/models/bevel.model.json");
    beveled["bevel"] = Json::object({{"width", 0.05}});
    beveled["wear"] = false;
    const Json a = p.ok(plain), b = p.ok(beveled);
    CHECK(a["bevel"] == false);
    CHECK(b["bevel"]["width"].get<double>() == doctest::Approx(0.05));
    CHECK(b["model"]["triangles"].get<int>() > a["model"]["triangles"].get<int>());
    const double va = a["model"]["volume"].get<double>(), vb = b["model"]["volume"].get<double>();
    CHECK(vb < va);
    CHECK(vb > 0.97 * va);
    CHECK(has(read_all(p.file("assets/models/bevel.model.json")), "\"op\": \"bevel\""));
    CHECK_FALSE(has(read_all(p.file("assets/models/plain.model.json")), "\"op\": \"bevel\""));
}

TEST_CASE("level.to_model: the wear section parses and bakes") {
    LevelProject p;
    LevelDoc level = make_level_doc();
    level.brushes.push_back(brush("a", LevelBrushKind::Box, LevelBrushMode::Add, {0, 0.5f, 0}, {1, 1, 1}));
    p.write_level("assets/levels/crate.level.json", level);
    Json a = args("assets/levels/crate.level.json", "assets/models/crate.model.json");
    a["wear"] = Json::object({{"dust", false}});
    const Json r = p.ok(a);
    CHECK(r["wear"]["dust"] == false);
    CHECK(r["wear"]["edges"] == true);
    RootGuard root(p.dir);
    auto doc = load_model_doc("assets/models/crate.model.json");
    REQUIRE(doc.ok());
    REQUIRE(doc->texturing.has_value());
    REQUIRE(doc->texturing->wear.size() == 2);
    CHECK(doc->texturing->wear[0].mask == "edges");
    CHECK(doc->texturing->wear[1].mask == "cavity");
    REQUIRE(doc->uv.has_value());
    CHECK(model_bake_status(p.dir, "assets/models/crate.model.json").state == ModelBakeState::Fresh);
    CHECK(r.contains("texture"));
}

TEST_CASE("level.to_model: primitives write plain boxes as box nodes") {
    LevelProject p;
    LevelDoc level = make_level_doc();
    level.brushes.push_back(brush("a", LevelBrushKind::Box, LevelBrushMode::Add, {0, 1, 0}, {2, 2, 2}));
    level.brushes.push_back(brush("c", LevelBrushKind::Cylinder, LevelBrushMode::Add, {3, 1, 0}, {2, 2, 2}));
    p.write_level("assets/levels/mix.level.json", level);
    Json a = args("assets/levels/mix.level.json", "assets/models/mix.model.json");
    a["primitives"] = true;
    a["bevel"] = false;
    a["wear"] = false;
    const Json r = p.ok(a);
    CHECK(r["meshFiles"].get<int>() == 1);
    const std::string text = read_all(p.file("assets/models/mix.model.json"));
    CHECK(has(text, "\"op\": \"box\""));
    CHECK(has(text, "\"op\": \"mesh\""));
}

TEST_CASE("level.to_model: group restricts the brushes") {
    LevelProject p;
    p.write_level("assets/levels/hall.level.json", room_level());
    Json a = args("assets/levels/hall.level.json", "assets/models/hall_only.model.json");
    a["group"] = "hall";
    a["bevel"] = false;
    a["wear"] = false;
    const Json r = p.ok(a);
    CHECK(r["brushes"].get<int>() == 3);
    const LevelDoc level = room_level();
    const double expected = fold_volume(level, level, 0, 3);
    CHECK(std::abs(r["model"]["volume"].get<double>() - expected) <= 1e-3 * std::abs(expected));
}

TEST_CASE("level.to_model: errors teach") {
    LevelProject p;
    p.write_level("assets/levels/hall.level.json", room_level());
    p.write("assets/models/notes.model.json", "{\"hello\": 1}");
    p.write("assets/models/existing.model.json", "{\"format\": \"factoria.model/1\", \"nodes\": []}");

    CommandResult r = p.call(args("assets/levels/hall.level.json", "assets/models/hall.txt"));
    CHECK_FALSE(r.ok);
    CHECK(has(r.error.dump(), "/out"));
    CHECK(has(r.error.dump(), ".model.json"));

    r = p.call(args("assets/levels/hall.level.json", "../escape.model.json"));
    CHECK_FALSE(r.ok);

    r = p.call(args("assets/levels/hall.level.json", "assets/models/notes.model.json"));
    CHECK_FALSE(r.ok);
    CHECK(has(r.error.dump(), "not a model document"));
    CHECK(read_all(p.file("assets/models/notes.model.json")) == "{\"hello\": 1}");

    r = p.call(args("assets/levels/hall.level.json", "assets/models/existing.model.json"));
    CHECK_FALSE(r.ok);
    CHECK(has(r.error.dump(), "overwrite"));

    Json g = args("assets/levels/hall.level.json", "assets/models/g.model.json");
    g["group"] = "hal";
    r = p.call(g);
    CHECK_FALSE(r.ok);
    CHECK(has(r.error.dump(), "/group"));
    CHECK(has(r.error.dump(), "hall"));
    CHECK_FALSE(p.exists("assets/models/g.model.json"));

    Json w = args("assets/levels/hall.level.json", "assets/models/w.model.json");
    w["wear"] = Json::object({{"edgs", true}});
    r = p.call(w);
    CHECK_FALSE(r.ok);
    CHECK(has(r.error.dump(), "edges"));

    r = p.call(args("assets/levels/missing.level.json", "assets/models/m.model.json"));
    CHECK_FALSE(r.ok);
    CHECK(has(r.error.dump(), "/path"));
}

TEST_CASE("level.to_model: too many alternating runs name group as the way out") {
    LevelProject p;
    LevelDoc level = make_level_doc();
    for (int i = 0; i < 40; ++i) {
        const std::string id = "b" + std::to_string(i);
        level.brushes.push_back(brush(id.c_str(), LevelBrushKind::Box,
                                      i % 2 == 0 ? LevelBrushMode::Add : LevelBrushMode::Subtract,
                                      {0.0f, 1.0f, float(i) * 0.01f}, {4, 2, 4 - float(i) * 0.05f}));
    }
    p.write_level("assets/levels/deep.level.json", level);
    Json a = args("assets/levels/deep.level.json", "assets/models/deep.model.json");
    a["bevel"] = false;
    a["wear"] = false;
    CommandResult r = p.call(a);
    CHECK_FALSE(r.ok);
    CHECK(has(r.error.dump(), "group"));
    CHECK_FALSE(p.exists("assets/models/deep.model.json"));
}

TEST_CASE("level.to_model: the same level gives the same bytes, and overwrite replaces") {
    LevelProject p;
    p.write_level("assets/levels/hall.level.json", room_level());
    Json a = args("assets/levels/hall.level.json", "assets/models/hall.model.json");
    a["wear"] = false;
    a["bake"] = false;
    p.ok(a);
    const std::string first = read_all(p.file("assets/models/hall.model.json"));
    const std::string firstMesh = read_all(p.file("assets/models/hall.brushes/0003.glb"));
    a["overwrite"] = true;
    p.ok(a);
    CHECK(read_all(p.file("assets/models/hall.model.json")) == first);
    CHECK(read_all(p.file("assets/models/hall.brushes/0003.glb")) == firstMesh);
    CHECK_FALSE(p.exists("assets/models/hall.glb"));  // bake: false

    Json dry = a;
    dry["dryRun"] = true;
    dry["out"] = "assets/models/dry.model.json";
    const Json r = p.ok(dry);
    CHECK(r["dryRun"].get<bool>());
    CHECK_FALSE(p.exists("assets/models/dry.model.json"));
    CHECK_FALSE(p.exists("assets/models/dry.brushes/0000.glb"));
}

TEST_CASE("level.to_model: the defaults bevel and wear the whole room") {
    LevelProject p;
    p.write_level("assets/levels/hall.level.json", room_level());
    const Json r = p.ok(args("assets/levels/hall.level.json", "assets/models/hall.model.json"));
    CHECK(r["baked"].get<bool>());
    CHECK(r["bevel"]["width"].get<double>() == doctest::Approx(0.03));
    CHECK(r["wear"]["edges"] == true);
    CHECK(r["model"]["closed"].get<bool>());
    CHECK(r["model"]["volumeDifference"].get<double>() < 0.05);
    CHECK(r["notes"].size() >= 2);
    CHECK(model_bake_status(p.dir, "assets/models/hall.model.json").state == ModelBakeState::Fresh);
}

TEST_CASE("level.to_model: twelve hollowed rooms stay shallow and match the level's fold") {
    LevelProject p;
    LevelDoc level = make_level_doc();
    for (int i = 0; i < 12; ++i) {  // what level.hollow makes: each room's subtract right after its add
        const float x = float(i) * 10.0f;
        level.brushes.push_back(brush(("room" + std::to_string(i)).c_str(), LevelBrushKind::Box, LevelBrushMode::Add,
                                      {x, 1.5f, 0}, {6, 3, 6}));
        level.brushes.push_back(brush(("hole" + std::to_string(i)).c_str(), LevelBrushKind::Box,
                                      LevelBrushMode::Subtract, {x, 1.5f, 0}, {5, 2.5f, 5}));
    }
    p.write_level("assets/levels/rooms.level.json", level);
    Json a = args("assets/levels/rooms.level.json", "assets/models/rooms.model.json");
    a["wear"] = false;  // the default bevel stays on
    const Json r = p.ok(a);
    CHECK(r["brushes"].get<int>() == 24);
    const double levelVolume = fold_volume(level, level);
    CHECK(std::abs(r["levelSolid"]["volume"].get<double>() - levelVolume) <= 1e-3 * std::abs(levelVolume));
    CHECK(r["model"]["volumeDifference"].get<double>() < 0.05);
    CHECK(r["model"]["closed"].get<bool>());
}

TEST_CASE("level.to_model: connected hollowed rooms (one cluster) pass the nesting cap with the default bevel") {
    LevelProject p;
    LevelDoc level = make_level_doc();
    for (int i = 0; i < 12; ++i) {  // rooms side by side: each outer wall meets the next room's, the holes stay apart
        const float x = float(i) * 6.0f;
        level.brushes.push_back(brush(("room" + std::to_string(i)).c_str(), LevelBrushKind::Box, LevelBrushMode::Add,
                                      {x, 1.5f, 0}, {6, 3, 6}));
        level.brushes.push_back(brush(("hole" + std::to_string(i)).c_str(), LevelBrushKind::Box,
                                      LevelBrushMode::Subtract, {x, 2.0f, 0},
                                      {5, 3, 5}));  // open at the top: no closed cavity
    }
    // A pillar added into the second hole, after its subtract: it refills the hole, so it must stay after that subtract (it floats
    // in the hole, touching no wall, so the test is about the order and not about faces that coincide).
    level.brushes.push_back(brush("pillar", LevelBrushKind::Box, LevelBrushMode::Add, {6, 1.5f, 0}, {1, 1.5f, 1}));
    p.write_level("assets/levels/town.level.json", level);
    Json a = args("assets/levels/town.level.json", "assets/models/town.model.json");
    a["wear"] = false;  // the default bevel stays on
    const Json r = p.ok(a);
    CHECK(r["brushes"].get<int>() == 25);
    const double levelVolume = fold_volume(level, level);
    CHECK(std::abs(r["levelSolid"]["volume"].get<double>() - levelVolume) <= 1e-3 * std::abs(levelVolume));
    CHECK(r["model"]["volumeDifference"].get<double>() < 0.05);
    CHECK(r["model"]["closed"].get<bool>());
    CHECK(has(r["notes"].dump(), "first union"));

    // Without the bevel the model is the level's solid exactly (the bevel takes some volume off the edges): a pillar unioned before
    // the subtract that empties its hole would be 1.5 m3 less in about 400 and show here.
    a["bevel"] = false;
    a["out"] = "assets/models/town_sharp.model.json";
    const Json sharp = p.ok(a);
    CHECK(std::abs(sharp["model"]["volume"].get<double>() - levelVolume) <= 1e-3 * std::abs(levelVolume));
    CHECK(sharp["model"]["volumeDifference"].get<double>() < 1e-3);

    // The pillar is a real part of the solid: without it the level is smaller by its volume.
    LevelDoc without = level;
    without.brushes.pop_back();
    CHECK(levelVolume - fold_volume(without, without) == doctest::Approx(1.0 * 1.5 * 1.0).epsilon(0.01));
}

TEST_CASE("level.to_model: a pillar inside a hollowed room, and a box inside a box void, keep the level's solid") {
    for (const bool bevel : {false, true}) {
        LevelProject p;
        LevelDoc level = make_level_doc();
        // a closed hollow room with a pillar standing in its cavity
        level.brushes.push_back(brush("room", LevelBrushKind::Box, LevelBrushMode::Add, {0, 2, 0}, {8, 4, 8}));
        level.brushes.push_back(brush("hole", LevelBrushKind::Box, LevelBrushMode::Subtract, {0, 2, 0}, {7, 3, 7}));
        level.brushes.push_back(brush("pillar", LevelBrushKind::Box, LevelBrushMode::Add, {0, 1.5f, 0}, {1, 2.5f, 1}));
        // a second room: a solid block, a void in it, and a box floating in the void (nested shells)
        level.brushes.push_back(brush("block", LevelBrushKind::Box, LevelBrushMode::Add, {30, 3, 0}, {10, 6, 10}));
        level.brushes.push_back(brush("void", LevelBrushKind::Box, LevelBrushMode::Subtract, {30, 3, 0}, {6, 4, 6}));
        level.brushes.push_back(brush("crate", LevelBrushKind::Box, LevelBrushMode::Add, {30, 3, 0}, {2, 2, 2}));
        p.write_level("assets/levels/cavity.level.json", level);
        Json a = args("assets/levels/cavity.level.json", "assets/models/cavity.model.json");
        a["wear"] = false;
        a["bevel"] = bevel;
        const CommandResult r = p.call(a);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        std::vector<LevelFoldItem> items;
        for (std::size_t i = 0; i < level.brushes.size(); ++i) {
            auto m = brush_mesh(level, i);
            REQUIRE(m.ok());
            items.push_back({i, level.brushes[i].mode, std::move(*m)});
        }
        auto folded = level_fold(items);
        REQUIRE_MESSAGE(folded.ok(), folded.error().message);
        const ModelMeshStats levelStats = model_mesh_stats(*folded);
        const double levelVolume = r.result["levelSolid"]["volume"].get<double>();
        CHECK(std::abs(levelVolume - levelStats.volume) <= 1e-3 * levelStats.volume);
        // four shells in the solid: the room, its cavity, the block, its void... plus the pillar and the crate
        CHECK(r.result["levelSolid"]["closed"].get<bool>());
        CHECK(r.result["model"]["closed"].get<bool>());
        if (!bevel) {  // the sharp model is the level's solid, the pillar and the crate included
            CHECK(std::abs(r.result["model"]["volume"].get<double>() - levelStats.volume) <= 1e-3 * levelStats.volume);
            CHECK(r.result["model"]["volumeDifference"].get<double>() < 1e-3);
        } else {
            CHECK(r.result["model"]["volumeDifference"].get<double>() < 0.05);
        }
    }
}

TEST_CASE("level.to_model: a deep single cluster fails early and names group") {
    LevelProject p;
    LevelDoc level = make_level_doc();
    for (int i = 0; i < 40; ++i)
        level.brushes.push_back(brush(("n" + std::to_string(i)).c_str(), LevelBrushKind::Box,
                                      i % 2 == 0 ? LevelBrushMode::Add : LevelBrushMode::Subtract, {0, 1, 0},
                                      {4 - float(i) * 0.05f, 2, 4}));
    p.write_level("assets/levels/deep.level.json", level);
    const CommandResult r = p.call(args("assets/levels/deep.level.json", "assets/models/deep.model.json"));
    CHECK_FALSE(r.ok);
    CHECK(has(r.error.dump(), "group"));
    CHECK(has(r.error.dump(), "n0"));
    CHECK_FALSE(p.exists("assets/models/deep.model.json"));
}

TEST_CASE("level.to_model: a file the command did not make is never replaced") {
    LevelProject p;
    LevelDoc level = make_level_doc();
    level.brushes.push_back(brush("a", LevelBrushKind::Cylinder, LevelBrushMode::Add, {0, 1, 0}, {2, 2, 2}));
    p.write_level("assets/levels/a.level.json", level);
    Json a = args("assets/levels/a.level.json", "assets/models/a.model.json");
    a["wear"] = false;
    a["overwrite"] = true;

    p.write("assets/models/a.glb", "mine");  // a foreign .glb next to the document, with and without overwrite
    CommandResult r = p.call(a);
    CHECK_FALSE(r.ok);
    CHECK(has(r.error.dump(), "a.glb"));
    CHECK_FALSE(p.exists("assets/models/a.model.json"));
    CHECK_FALSE(p.exists("assets/models/a.brushes/0000.glb"));
    CHECK(read_all(p.file("assets/models/a.glb")) == "mine");
    Json dry = a;
    dry["dryRun"] = true;
    CHECK_FALSE(p.call(dry).ok);
    stdfs::remove(p.file("assets/models/a.glb"));

    p.write("assets/models/a.brushes/0000.glb", "mine");  // a foreign brush file
    r = p.call(a);
    CHECK_FALSE(r.ok);
    CHECK(has(r.error.dump(), "0000.glb"));
    CHECK(read_all(p.file("assets/models/a.brushes/0000.glb")) == "mine");
    CHECK_FALSE(p.exists("assets/models/a.model.json"));
    stdfs::remove(p.file("assets/models/a.brushes/0000.glb"));

    p.ok(a);  // a run of its own, then again: its own files are replaced
    CHECK(p.exists("assets/models/a.glb"));
    p.ok(a);
}

TEST_CASE("level.to_model: a .glb another model document baked is not replaced; a case or ./ difference in a source is "
          "not foreign") {
    LevelProject p;
    LevelDoc level = make_level_doc();
    level.brushes.push_back(brush("a", LevelBrushKind::Box, LevelBrushMode::Add, {0, 1, 0}, {2, 2, 2}));
    p.write_level("assets/levels/a.level.json", level);
    Json a = args("assets/levels/a.level.json", "assets/models/a.model.json");
    a["wear"] = false;
    a["overwrite"] = true;
    p.ok(a);
    // a "./" and a back slash in the sources of the document: still its own brush files
    std::string doc = read_all(p.file("assets/models/a.model.json"));
    for (std::size_t at = doc.find("assets/models/a.brushes/"); at != std::string::npos;
         at = doc.find("assets/models/a.brushes/", at + 4))
        doc.insert(at, "./");
    write_all(p.file("assets/models/a.model.json"), doc);
    p.ok(a);
    // the .glb now says another document made it
    std::string records = read_all(p.file("assets.json"));
    const std::string mine = "\"path\": \"assets/models/a.model.json\"";
    const std::size_t at = records.find(mine);
    REQUIRE(at != std::string::npos);
    records.replace(at, mine.size(), "\"path\": \"assets/models/z.model.json\"");
    write_all(p.file("assets.json"), records);
    const CommandResult r = p.call(a);
    CHECK_FALSE(r.ok);
    CHECK(has(r.error.dump(), "not baked from"));
}

TEST_CASE("level.to_model: a dry run with an existing document and no overwrite fails like the real run") {
    LevelProject p;
    LevelDoc level = make_level_doc();
    level.brushes.push_back(brush("a", LevelBrushKind::Box, LevelBrushMode::Add, {0, 1, 0}, {2, 2, 2}));
    p.write_level("assets/levels/a.level.json", level);
    Json a = args("assets/levels/a.level.json", "assets/models/a.model.json");
    a["wear"] = false;
    p.ok(a);
    a["dryRun"] = true;
    CHECK_FALSE(p.call(a).ok);
}

TEST_CASE("level.to_model: a face material picks a slot no brush default uses") {
    LevelProject p;
    LevelDoc level = room_level();
    level.materials.push_back(LevelMaterial{});
    level.materials.back().name = "trim";
    level.brushes[3].faceMaterials = {{"tread0", "trim"}};  // the stairs: default everywhere, trim on a tread
    p.write_level("assets/levels/trim.level.json", level);
    Json a = args("assets/levels/trim.level.json", "assets/models/trim.model.json");
    a["bevel"] = false;
    a["wear"] = false;
    const Json r = p.ok(a);
    bool trim = false;
    for (const Json& part : r["parts"])
        if (part == "trim") trim = true;
    CHECK(trim);
    CHECK(r["parts"].size() == 3);
}
