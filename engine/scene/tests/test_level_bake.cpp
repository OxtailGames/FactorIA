// The record of a baked level (fa/scene/level_bake.h): file names, the hash a column is judged by, the manifest's text and its
// teaching errors, and the freshness check against files on disk.
#include <doctest.h>

#include <filesystem>
#include <string>

#include "fa/core/fs.h"
#include "fa/scene/level_bake.h"
#include "fa/scene/lightmap_uv.h"

using namespace fa;

namespace {

LevelBrush box(const char* id, Vec3 pos, Vec3 size) {
    LevelBrush b;
    b.id = id;
    b.kind = LevelBrushKind::Box;
    b.position = pos;
    b.size = size;
    return b;
}

LevelDoc two_floors() {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("a", {8, -0.25f, 8}, {16, 0.5f, 16}));
    d.brushes.push_back(box("b", {24, -0.25f, 8}, {16, 0.5f, 16}));
    d.brushes.push_back(box("tower", {24, 1.5f, 8}, {2, 3, 2}));
    return d;
}

std::vector<LevelCell> cells_of(const LevelDoc& d) {
    auto c = level_cells_of(d);
    REQUIRE(c.ok());
    return *c;
}

struct Baked {
    std::filesystem::path dir = fs::make_temp_dir("fa_levelbake_test").value();
    std::string folder = (dir / "bake").generic_string();
    LevelBakeManifest manifest;
    ~Baked() {
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
    explicit Baked(const LevelDoc& d) {
        manifest.document = "assets/levels/town.level.json";
        manifest.cellSize = d.cellSize;
        manifest.lightmapUvVersion = kLightmapUvVersion;
        manifest.docHash = level_bake_doc_hash(d);
        for (const LevelCell& c : cells_of(d)) {
            LevelBakeCell bc;
            bc.x = c.coord.x;
            bc.z = c.coord.z;
            bc.file = level_bake_cell_file(c.coord);
            bc.inputHash = level_bake_cell_hash(d, c);
            bc.bytes = 10;
            bc.sha256 = std::string(64, 'a');
            REQUIRE(fs::write_text(level_bake_file_path(folder, bc.file), std::string(10, 'x')).ok());
            manifest.cells.push_back(bc);
        }
    }
};

bool has(const std::string& text, const char* needle) { return text.find(needle) != std::string::npos; }

}  // namespace

TEST_CASE("level bake: file names and folders") {
    CHECK(level_bake_cell_file({0, 0}) == "cell_0_0.glb");
    CHECK(level_bake_cell_file({-1, 3}) == "cell_-1_3.glb");
    CHECK(level_bake_doc_name("assets/levels/town.level.json") == "town");
    CHECK(level_bake_default_folder("assets/levels/town.level.json") == "assets/levels/town");
    CHECK(level_bake_manifest_path("assets/levels/town", "assets/levels/town.level.json") ==
          "assets/levels/town/town.levelbake.json");
    CHECK(level_bake_file_path("assets/levels/town/", "cell_0_0.glb") == "assets/levels/town/cell_0_0.glb");
}

TEST_CASE("level bake: a column's hash follows its geometry, not names, and not another column's brushes") {
    LevelDoc d = two_floors();
    const auto cells = cells_of(d);
    REQUIRE(cells.size() == 2);
    const std::string a = level_bake_cell_hash(d, cells[0]), b = level_bake_cell_hash(d, cells[1]);
    CHECK(a.size() == 64);
    CHECK(a != b);
    LevelDoc renamed = d;
    renamed.brushes[0].name = "the floor";
    renamed.brushes[0].tags = {"x"};
    renamed.brushes[0].locked = true;
    CHECK(level_bake_cell_hash(renamed, cells_of(renamed)[0]) == a);
    LevelDoc moved = d;
    moved.brushes[2].size = {2, 5, 2};
    const auto movedCells = cells_of(moved);
    CHECK(level_bake_cell_hash(moved, movedCells[0]) == a);
    CHECK(level_bake_cell_hash(moved, movedCells[1]) != b);
    LevelDoc material = d;
    material.materials[0].roughness = 0.1f;
    CHECK(level_bake_cell_hash(material, cells_of(material)[0]) != a);
}

TEST_CASE("level bake: the manifest round-trips and a bad one is refused at its pointer with the fix") {
    LevelDoc d = two_floors();
    Baked b(d);
    const Json json = level_bake_manifest_to_json(b.manifest);
    CHECK(json["format"] == kLevelBakeFormat);
    auto back = parse_level_bake_manifest(json, "town.levelbake.json");
    REQUIRE_MESSAGE(back.ok(), back.error().message);
    CHECK(level_bake_manifest_to_json(*back) == json);
    CHECK(back->find(1, 0) != nullptr);
    CHECK(back->find(5, 5) == nullptr);

    Json wrongFormat = json;
    wrongFormat["format"] = "factoria.levelbake/9";
    auto r1 = parse_level_bake_manifest(wrongFormat, "town.levelbake.json");
    REQUIRE_FALSE(r1.ok());
    CHECK(has(r1.error().message, "/format"));
    CHECK(has(r1.error().message, "town.levelbake.json"));
    CHECK_FALSE(r1.error().hint.empty());

    Json escaping = json;
    escaping["cells"][std::size_t(1)]["file"] = "../x.glb";
    auto r2 = parse_level_bake_manifest(escaping, "town.levelbake.json");
    REQUIRE_FALSE(r2.ok());
    CHECK(has(r2.error().message, "/cells/1/file"));

    // A hand-edited name that is not the column's own (or "") could aim level.bake's cleanup at another file of the folder.
    for (const char* name : {"town.levelbake.json", "town.level.json", "CELL_1_0.GLB", "cell_1_0.glb.", "cell_1_0.glb ",
                             "cell_0_0.glb", "a:b", "cell_1_0.glb:stream", ".", ""}) {
        Json crafted = json;
        crafted["cells"][std::size_t(1)]["file"] = name;
        auto r = parse_level_bake_manifest(crafted, "town.levelbake.json");
        const std::string own = level_bake_cell_file({b.manifest.cells[1].x, b.manifest.cells[1].z});
        if (std::string(name).empty()) {
            CHECK(r.ok());
        } else {
            REQUIRE_MESSAGE(!r.ok(), name);
            CHECK(has(r.error().message, "/cells/1/file"));
            CHECK(has(r.error().message, own.c_str()));
        }
    }
    Json notAString = json;
    notAString["cells"][std::size_t(1)]["file"] = 5;
    CHECK_FALSE(parse_level_bake_manifest(notAString, "town.levelbake.json").ok());

    auto missing = load_level_bake_manifest((b.dir / "none.levelbake.json").generic_string());
    REQUIRE_FALSE(missing.ok());
    CHECK(has(missing.error().message, "none.levelbake.json"));
}

TEST_CASE("level bake: a check tells fresh, stale, missing and removed columns apart") {
    LevelDoc d = two_floors();
    Baked b(d);
    auto cells = cells_of(d);
    LevelBakeCheck ok = level_bake_check(d, cells, &b.manifest, b.folder);
    CHECK(ok.fresh);
    CHECK(ok.reason.empty());
    CHECK(ok.count(LevelBakeCellState::Fresh) == 2);

    LevelBakeCheck none = level_bake_check(d, cells, nullptr, b.folder);
    CHECK_FALSE(none.fresh);
    CHECK_FALSE(none.manifestFound);
    CHECK_FALSE(none.reason.empty());

    LevelDoc edited = d;
    edited.brushes[2].size = {2, 5, 2};
    LevelBakeCheck stale = level_bake_check(edited, cells_of(edited), &b.manifest, b.folder);
    CHECK_FALSE(stale.fresh);
    CHECK(stale.count(LevelBakeCellState::Stale) == 1);
    CHECK(stale.count(LevelBakeCellState::Fresh) == 1);

    LevelDoc more = d;
    more.brushes.push_back(box("c", {8, -0.25f, 24}, {16, 0.5f, 16}));
    LevelBakeCheck miss = level_bake_check(more, cells_of(more), &b.manifest, b.folder);
    CHECK_FALSE(miss.fresh);
    CHECK(miss.count(LevelBakeCellState::Missing) == 1);

    LevelDoc fewer = d;
    fewer.brushes.pop_back();  // the tower
    fewer.brushes.pop_back();  // the second floor
    LevelBakeCheck gone = level_bake_check(fewer, cells_of(fewer), &b.manifest, b.folder);
    CHECK_FALSE(gone.fresh);
    CHECK(gone.count(LevelBakeCellState::Removed) == 1);

    // A file that lost bytes (or is gone) is not fresh.
    REQUIRE(fs::write_text(level_bake_file_path(b.folder, "cell_0_0.glb"), "x").ok());
    CHECK_FALSE(level_bake_check(d, cells, &b.manifest, b.folder).fresh);
    std::filesystem::remove(b.dir / "bake" / "cell_1_0.glb");
    CHECK(level_bake_check(d, cells, &b.manifest, b.folder).count(LevelBakeCellState::Missing) == 1);

    // Another version of the unwrap is stale whatever the files say.
    Baked v(d);
    v.manifest.lightmapUvVersion += 1;
    CHECK_FALSE(level_bake_check(d, cells, &v.manifest, v.folder).fresh);
}
