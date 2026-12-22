// level.bake: a level document baked into one .glb per column with a lightmap unwrap, the manifest, the recipe, staleness, dryRun,
// determinism, the errors and the validate warning (tools/common/src/level_bake.cpp). The cells are built by level_build_cell
// (engine/scene/tests); the rules of the manifest are tested by engine/scene/tests/level_bake_tests.cpp.
#include <doctest.h>

#include <algorithm>
#include <cstring>
#include <set>

#include "asset_test_helpers.h"
#include "fa/authoring/authoring.h"
#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/runtime/engine.h"
#include "fa/scene/lightmap_manifest.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/level_bake.h"
#include "fa/scene/level_doc.h"
#include "fa/tooling/level_bake.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"
#include "fa/tooling/validate.h"
#include "test_helpers.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kDoc = "assets/levels/town.level.json";
const char* kFolder = "assets/levels/town";
const char* kManifest = "assets/levels/town/town.levelbake.json";

LevelBrush box(const char* id, Vec3 pos, Vec3 size, const char* material = "default") {
    LevelBrush b;
    b.id = id;
    b.kind = LevelBrushKind::Box;
    b.position = pos;
    b.size = size;
    b.material = material;
    return b;
}

// Two 16 m floors side by side (columns (0, 0) and (1, 0)) and a tower on the second one; two slots.
LevelDoc town() {
    LevelDoc d = make_level_doc();
    LevelMaterial brick;
    brick.name = "brick";
    d.materials.push_back(brick);
    d.brushes.push_back(box("floorA", {8, -0.25f, 8}, {16, 0.5f, 16}));
    d.brushes.push_back(box("floorB", {24, -0.25f, 8}, {16, 0.5f, 16}));
    d.brushes.push_back(box("tower", {24, 1.5f, 8}, {2, 3, 2}, "brick"));
    return d;
}

void write_doc(const AssetsProject& p, const LevelDoc& doc, const std::string& rel = kDoc) {
    write_all(p.file(rel), dump_json(level_doc_to_json(doc)));
}

Json args(Json extra = Json::object()) {
    extra["path"] = kDoc;
    return extra;
}

const Json* cell_of(const Json& result, int x, int z) {
    for (const Json& c : result["cells"])
        if (c["x"] == x && c["z"] == z) return &c;
    return nullptr;
}

// The JSON chunk and the binary chunk of a .glb.
struct Glb {
    Json json;
    std::string bin;
};
Glb parse_glb(const std::string& bytes) {
    Glb g;
    REQUIRE(bytes.size() > 28);
    REQUIRE(bytes.compare(0, 4, "glTF") == 0);
    std::uint32_t jsonLen = 0;
    std::memcpy(&jsonLen, bytes.data() + 12, 4);
    g.json = parse_json(bytes.substr(20, jsonLen), "glb").value();
    std::uint32_t binLen = 0;
    const std::size_t binAt = 20 + jsonLen;
    REQUIRE(bytes.size() >= binAt + 8);
    std::memcpy(&binLen, bytes.data() + binAt, 4);
    g.bin = bytes.substr(binAt + 8, binLen);
    return g;
}

// The values of a VEC2 float accessor.
std::vector<float> read_vec2(const Glb& g, int accessor) {
    const Json& a = g.json["accessors"][std::size_t(accessor)];
    const Json& v = g.json["bufferViews"][std::size_t(a["bufferView"].get<int>())];
    const std::size_t at = v.contains("byteOffset") ? v["byteOffset"].get<std::size_t>() : 0;
    const std::size_t n = a["count"].get<std::size_t>();
    std::vector<float> out(n * 2);
    REQUIRE(g.bin.size() >= at + n * 8);
    std::memcpy(out.data(), g.bin.data() + at, n * 8);
    return out;
}

}  // namespace

TEST_CASE("level.bake: a two column level bakes to one .glb per column, a manifest and provenance, in one call") {
    AssetsProject p;
    write_doc(p, town());
    const Json r = p.ok("level.bake", args());
    CHECK(r["folder"] == kFolder);
    CHECK(r["manifest"] == kManifest);
    CHECK(r["written"] == true);
    CHECK(r["stateBefore"] == "missing");
    CHECK(r["cellsBuilt"] == 2);
    CHECK(r["cellsWritten"] == 2);
    REQUIRE(r["cells"].size() == 2);
    const Json* a = cell_of(r, 0, 0);
    const Json* b = cell_of(r, 1, 0);
    REQUIRE(a);
    REQUIRE(b);
    CHECK((*a)["file"] == "assets/levels/town/cell_0_0.glb");
    CHECK((*b)["file"] == "assets/levels/town/cell_1_0.glb");
    CHECK(p.exists("assets/levels/town/cell_0_0.glb"));
    CHECK(p.exists("assets/levels/town/cell_1_0.glb"));
    CHECK(p.exists(kManifest));
    CHECK((*b)["triangles"].get<int>() > (*a)["triangles"].get<int>());  // the tower adds faces

    // The files read back like any model, and meshRenderers names what to draw.
    auto mesh = read_gltf_mesh(p.file("assets/levels/town/cell_1_0.glb").generic_string());
    REQUIRE_MESSAGE(mesh.ok(), (mesh.ok() ? "" : mesh.error().to_string()));
    CHECK(mesh->data.triangle_count() == (*b)["triangles"].get<std::size_t>());
    REQUIRE(r["meshRenderers"].size() == 2);

    // assets.json: provenance for each column and the manifest, one recipe (on the manifest).
    const Json m = p.manifest();
    const std::string dump = m.dump();
    CHECK(dump.find("assets/levels/town/cell_0_0.glb") != std::string::npos);
    CHECK(dump.find("assets/levels/town/cell_1_0.glb") != std::string::npos);
    CHECK(dump.find("town.levelbake.json") != std::string::npos);
    CHECK(dump.find("level.bake") != std::string::npos);
}

TEST_CASE(
    "level.bake: every column has TEXCOORD_1 inside 0..1, a primitive per slot, and the same bytes on a rebuild") {
    AssetsProject p;
    write_doc(p, town());
    p.ok("level.bake", args());
    const std::string first = read_all(p.file("assets/levels/town/cell_1_0.glb"));
    const Glb g = parse_glb(first);
    const Json& prims = g.json["meshes"][std::size_t(0)]["primitives"];
    CHECK(prims.size() == 2);
    for (const Json& prim : prims) {
        REQUIRE(prim["attributes"].contains("TEXCOORD_0"));
        REQUIRE(prim["attributes"].contains("TEXCOORD_1"));
        const std::vector<float> uv1 = read_vec2(g, prim["attributes"]["TEXCOORD_1"].get<int>());
        CHECK(uv1.size() > 8);
        for (float v : uv1) {
            CHECK(v >= -1e-4f);
            CHECK(v <= 1.0001f);
        }
    }
    // Remove everything and bake again: the same document gives the same files.
    std::error_code ec;
    std::filesystem::remove_all(p.file(kFolder), ec);
    p.ok("level.bake", args());
    CHECK(read_all(p.file("assets/levels/town/cell_1_0.glb")) == first);
}

TEST_CASE("level.bake: after an edit only the columns whose brushes changed are built and written again") {
    AssetsProject p;
    LevelDoc doc = town();
    write_doc(p, doc);
    p.ok("level.bake", args());
    const std::string a0 = read_all(p.file("assets/levels/town/cell_0_0.glb"));
    const std::string b0 = read_all(p.file("assets/levels/town/cell_1_0.glb"));

    // Nothing changed: nothing built, nothing written.
    const Json same = p.ok("level.bake", args());
    CHECK(same["stateBefore"] == "fresh");
    CHECK(same["cellsBuilt"] == 0);
    CHECK(same["cellsWritten"] == 0);

    // The tower grows: only column (1, 0) changes.
    for (LevelBrush& b : doc.brushes)
        if (b.id == "tower") {
            b.size = {2, 4, 2};
            b.position = {24, 2.0f, 8};
        }
    write_doc(p, doc);
    const Json r = p.ok("level.bake", args());
    CHECK(r["stateBefore"] == "stale");
    CHECK(r["cellsBuilt"] == 1);
    CHECK(r["cellsWritten"] == 1);
    CHECK(read_all(p.file("assets/levels/town/cell_0_0.glb")) == a0);
    CHECK(read_all(p.file("assets/levels/town/cell_1_0.glb")) != b0);

    // A rename of a brush is not a change of the geometry.
    for (LevelBrush& b : doc.brushes)
        if (b.id == "tower") b.name = "the tower";
    write_doc(p, doc);
    CHECK(p.ok("level.bake", args())["cellsBuilt"] == 0);
}

TEST_CASE("level.bake: the files of a column the document lost are deleted, and only those the old manifest lists") {
    AssetsProject p;
    LevelDoc doc = town();
    write_doc(p, doc);
    p.ok("level.bake", args());
    write_all(p.file("assets/levels/town/notes.txt"), "mine");
    doc.brushes.pop_back();                      // the tower
    doc.brushes.erase(doc.brushes.begin() + 1);  // floorB
    write_doc(p, doc);
    const Json r = p.ok("level.bake", args());
    REQUIRE(r["removed"].size() == 1);
    CHECK(r["removed"][std::size_t(0)] == "assets/levels/town/cell_1_0.glb");
    CHECK_FALSE(p.exists("assets/levels/town/cell_1_0.glb"));
    CHECK(p.exists("assets/levels/town/cell_0_0.glb"));
    CHECK(p.exists("assets/levels/town/notes.txt"));
    CHECK(level_bake_status(p.dir, kDoc).state == LevelBakeState::Fresh);
}

TEST_CASE("level.bake: dryRun builds and reports but writes nothing, not even assets.json") {
    AssetsProject p;
    write_doc(p, town());
    const Json r = p.ok("level.bake", args({{"dryRun", true}}));
    CHECK(r["dryRun"] == true);
    CHECK(r["written"] == false);
    CHECK(r["cells"].size() == 2);
    CHECK_FALSE(p.exists(kFolder));
    CHECK_FALSE(p.exists("assets.json"));
}

TEST_CASE(
    "level.bake: a file no bake of this level made is not replaced without overwrite; a bad path says what to do") {
    AssetsProject p;
    write_doc(p, town());
    write_all(p.file("assets/levels/town/cell_0_0.glb"), "not mine");
    const CommandResult r = p.call("level.bake", args());
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("overwrite") != std::string::npos);
    CHECK(read_all(p.file("assets/levels/town/cell_0_0.glb")) == "not mine");
    CHECK_FALSE(p.exists(kManifest));
    p.ok("level.bake", args({{"overwrite", true}}));
    CHECK(read_all(p.file("assets/levels/town/cell_0_0.glb")) != "not mine");

    const CommandResult notLevel = p.call("level.bake", Json::object({{"path", "assets/levels/town.json"}}));
    REQUIRE_FALSE(notLevel.ok);
    CHECK(notLevel.error.dump().find("/path") != std::string::npos);
    const CommandResult typo = p.call("level.bake", Json::object({{"path", "assets/levels/tonw.level.json"}}));
    REQUIRE_FALSE(typo.ok);
    CHECK(typo.error.dump().find(kDoc) != std::string::npos);  // did you mean
    const CommandResult outside = p.call("level.bake", args({{"out", "scenes/town"}}));
    REQUIRE_FALSE(outside.ok);
    CHECK(outside.error.dump().find("/out") != std::string::npos);
    const CommandResult extra = p.call("level.bake", args({{"dryrun", true}}));
    REQUIRE_FALSE(extra.ok);
}

TEST_CASE("level.bake: a slot that names a material file is listed in the warnings and the manifest") {
    AssetsProject p;
    LevelDoc doc = town();
    doc.materials.back().material = "assets/materials/brick.material.json";
    write_doc(p, doc);
    const Json r = p.ok("level.bake", args());
    REQUIRE(r.contains("warnings"));
    CHECK(r["warnings"].dump().find("brick") != std::string::npos);
    const Json m = parse_json(read_all(p.file(kManifest)), "manifest").value();
    CHECK(m["slotsWithMaterialFile"].size() == 1);
}

TEST_CASE("level_bake_status: never baked is missing, a changed document is stale, a deleted file is missing again") {
    AssetsProject p;
    LevelDoc doc = town();
    write_doc(p, doc);
    LevelBakeStatus s = level_bake_status(p.dir, kDoc);
    CHECK(s.state == LevelBakeState::Missing);
    CHECK_FALSE(s.recorded);
    CHECK_FALSE(s.hint.empty());
    p.ok("level.bake", args());
    CHECK(level_bake_status(p.dir, kDoc).state == LevelBakeState::Fresh);
    std::error_code ec;
    std::filesystem::remove(p.file("assets/levels/town/cell_0_0.glb"), ec);
    s = level_bake_status(p.dir, kDoc);
    CHECK(s.state == LevelBakeState::Missing);
    CHECK(s.recorded);
    CHECK(s.missing == 1);
    p.ok("level.bake", args());
    doc.brushes[0].size = {16, 1, 16};
    write_doc(p, doc);
    s = level_bake_status(p.dir, kDoc);
    CHECK(s.state == LevelBakeState::Stale);
    write_all(p.file(kDoc), "{ nope");
    CHECK(level_bake_status(p.dir, kDoc).state == LevelBakeState::Broken);
}

TEST_CASE("level_bake_status: a file swapped for another of the same size is stale (the tools compare the hash), and "
          "level.bake writes it again") {
    AssetsProject p;
    write_doc(p, town());
    p.ok("level.bake", args());
    const std::string original = read_all(p.file("assets/levels/town/cell_0_0.glb"));
    std::string other = original;
    other.back() = char(other.back() ^ 0x55);  // the same size, other bytes
    write_all(p.file("assets/levels/town/cell_0_0.glb"), other);
    const LevelBakeStatus s = level_bake_status(p.dir, kDoc);
    CHECK(s.state == LevelBakeState::Stale);
    CHECK(s.stale == 1);
    CHECK(s.reason.find("hash") != std::string::npos);
    const Json r = p.ok("level.bake", args());
    CHECK(r["cellsWritten"] == 1);
    CHECK(read_all(p.file("assets/levels/town/cell_0_0.glb")) == original);
    CHECK(level_bake_status(p.dir, kDoc).state == LevelBakeState::Fresh);
}

TEST_CASE("level.bake: a file of a lost column that cannot be deleted is a warning and keeps its assets.json entry") {
    const bool rulesBefore = fs::windows_rules();
    fs::set_windows_rules(true);
    struct Restore {
        bool on;
        ~Restore() { fs::set_windows_rules(on); }
    } restoreRules{rulesBefore};
    AssetsProject p;
    LevelDoc doc = town();
    write_doc(p, doc);
    p.ok("level.bake", args());
    doc.brushes.pop_back();                      // the tower
    doc.brushes.erase(doc.brushes.begin() + 1);  // floorB
    write_doc(p, doc);
    Json r;
    {
        fs::ReadStream open(p.file("assets/levels/town/cell_1_0.glb"), std::ios::binary);  // open elsewhere
        REQUIRE(open);
        r = p.ok("level.bake", args());
    }
    CHECK(r["removed"].empty());
    bool warned = false;
    for (const Json& w : r["warnings"])
        warned = warned || w.get<std::string>().find("could not be deleted") != std::string::npos;
    CHECK(warned);
    CHECK(p.exists("assets/levels/town/cell_1_0.glb"));
    CHECK(read_text(p.file("assets.json")).find("cell_1_0.glb") != std::string::npos);
}

TEST_CASE("bake_level_documents_if_needed: a level bake record outside assets/ is a warning, not an error") {
    AssetsProject p;
    write_doc(p, town());
    p.ok("level.bake", args());
    write_all(p.file("extra/town.levelbake.json"), read_all(p.file(kManifest)));
    std::vector<std::string> warnings;
    auto r = bake_level_documents_if_needed(p.dir, &warnings);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    REQUIRE(warnings.size() == 1);
    CHECK(warnings[0].find("extra/town.levelbake.json") != std::string::npos);
    CHECK(warnings[0].find("outside assets/") != std::string::npos);
}

TEST_CASE("bake_level_documents_if_needed: rebakes a stale level, leaves a fresh one and a level never baked alone") {
    AssetsProject p;
    LevelDoc doc = town();
    write_doc(p, doc);
    write_doc(p, doc, "assets/levels/never.level.json");
    p.ok("level.bake", args());
    auto none = bake_level_documents_if_needed(p.dir);
    REQUIRE(none.ok());
    CHECK(none->empty());
    doc.brushes[2].size = {2, 5, 2};
    write_doc(p, doc);
    auto some = bake_level_documents_if_needed(p.dir);
    REQUIRE_MESSAGE(some.ok(), (some.ok() ? "" : some.error().to_string()));
    REQUIRE(some->size() == 1);
    CHECK((*some)[0].document == kDoc);
    CHECK(level_bake_status(p.dir, kDoc).state == LevelBakeState::Fresh);
    CHECK_FALSE(p.exists("assets/levels/never"));
}

TEST_CASE("validate: a LevelGeometry.baked that is stale or missing is a warning with the command that fixes it") {
    AssetsProject p;
    REQUIRE(create_project(p.dir, "3d-empty").ok());
    write_doc(p, town());
    const std::string scene =
        std::string(
            R"({"format":"factoria.scene/1","entities":[{"id":"lvl","components":{"LevelGeometry":{"document":")") +
        kDoc + R"(","baked":")" + kFolder + R"("}}}]})";
    write_all(p.file("scenes/lvl.scene.json"), scene);
    const std::string ptr = "/entities/0/components/LevelGeometry/baked";
    auto find = [&](const ValidationReport& r) -> const ValidationIssue* {
        for (const auto& i : r.warnings)
            if (i.file == "scenes/lvl.scene.json" && i.pointer == ptr) return &i;
        return nullptr;
    };
    const ValidationReport before = validate_project(p.dir);  // `missing` points into it
    const ValidationIssue* missing = find(before);
    REQUIRE(missing);
    CHECK_MESSAGE(missing->hint.find("level.bake") != std::string::npos, missing->message << " / " << missing->hint);
    p.ok("level.bake", args());
    CHECK(find(validate_project(p.dir)) == nullptr);
    LevelDoc doc = town();
    doc.brushes[2].size = {2, 5, 2};
    write_doc(p, doc);
    const ValidationReport stale = validate_project(p.dir);
    CHECK(find(stale) != nullptr);
}

TEST_CASE("lightmap.bake takes a baked level column: its TEXCOORD_1 is the lightmap unwrap") {
    ScratchShareHome home;
    TempDir tmp;
    REQUIRE(create_project(tmp.str(), "3d-empty").ok());
    authoring::install();
    Engine e;
    EngineConfig c;
    c.projectDir = tmp.str();
    c.headless = true;
    c.hotReload = false;
    c.memoryStorage = true;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    register_tooling_commands(e.commands(), tmp.str());

    write_all(std::filesystem::path(tmp.str()) / kDoc, dump_json(level_doc_to_json(town())));
    auto baked = e.commands().call("level.bake", args());
    REQUIRE_MESSAGE(baked.ok, baked.error.dump());
    auto spawn = e.commands().call(
        "scene.spawn",
        Json::parse(R"({"id":"cell","components":{"MeshRenderer":{"mesh":"assets/levels/town/cell_0_0.glb"}}})"));
    REQUIRE_MESSAGE(spawn.ok, spawn.error.dump());
    auto sun = e.commands().call("scene.spawn",
                                 Json::parse(R"({"id":"sun","components":{"Transform":{"rotation":[-50,30,0]},)"
                                             R"("Light":{"type":"directional","intensity":2,"mode":"baked"}}})"));
    REQUIRE_MESSAGE(sun.ok, sun.error.dump());

    auto lm = e.commands().call(
        "lightmap.bake",
        Json::parse(R"({"texelsPerMeter":1,"samples":4,"shadowSamples":2,"denoiseRadius":0,"maxPageSize":256})"));
    REQUIRE_MESSAGE(lm.ok, lm.error.dump());
    auto manifest = load_lightmap_manifest(lm.result["manifest"].get<std::string>());
    REQUIRE_MESSAGE(manifest.ok(), manifest.error().message);
    const LightmapEntry* en = manifest->find(e.world().id_of(e.world().find("cell")));
    REQUIRE(en);
    CHECK(en->mesh == "assets/levels/town/cell_0_0.glb");
    CHECK(en->uv == "gltf");
    e.shutdown();
}
