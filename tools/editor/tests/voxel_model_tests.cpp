// The model of the Voxel panel (voxel_model.h): the slice hit maths, the stroke and the arguments it builds, the arguments of the other
// commands and the shape of the undo entry. No window and no Engine.
#include <cstdlib>
#include <string>

#include "doctest.h"
#include "voxel_model.h"

using namespace fa;
using namespace fa::editor;

TEST_CASE("voxel slice: the cell under the mouse") {
    const VoxelSliceGeom g{100.0f, 50.0f, 10.0f, 4, 3};
    auto h = voxel_slice_hit(g, 100.0f, 50.0f);
    REQUIRE(h);
    CHECK(*h == VoxelSliceHit{0, 0});
    h = voxel_slice_hit(g, 139.9f, 79.9f);
    REQUIRE(h);
    CHECK(*h == VoxelSliceHit{3, 2});
    h = voxel_slice_hit(g, 115.0f, 65.0f);
    REQUIRE(h);
    CHECK(*h == VoxelSliceHit{1, 1});
    CHECK_FALSE(voxel_slice_hit(g, 99.9f, 60.0f));   // left of the grid
    CHECK_FALSE(voxel_slice_hit(g, 140.0f, 60.0f));  // the right edge is outside
    CHECK_FALSE(voxel_slice_hit(g, 110.0f, 80.0f));  // below
    CHECK_FALSE(voxel_slice_hit({0, 0, 0.0f, 4, 3}, 1.0f, 1.0f));
    float x = 0, y = 0;
    voxel_slice_cell_min(g, 2, 1, x, y);
    CHECK(x == 120.0f);
    CHECK(y == 60.0f);
}

TEST_CASE("voxel slice: a line has no holes") {
    const auto line = voxel_line({0, 0}, {5, 2});
    REQUIRE(line.size() == 6);
    CHECK(line.front() == VoxelSliceHit{0, 0});
    CHECK(line.back() == VoxelSliceHit{5, 2});
    for (std::size_t i = 1; i < line.size(); ++i) {
        CHECK(std::abs(line[i].x - line[i - 1].x) <= 1);
        CHECK(std::abs(line[i].z - line[i - 1].z) <= 1);
    }
    CHECK(voxel_line({3, 3}, {3, 3}).size() == 1);
    CHECK(voxel_line({4, 1}, {1, 1}).size() == 4);
}

TEST_CASE("voxel stroke: one voxel.set with every cell once") {
    VoxelStroke s;
    CHECK_FALSE(s.active());
    s.begin(1, 2, 7, 3, {0, 0}, 8, 8);
    CHECK(s.active());
    s.add({3, 0});
    s.add({0, 0});  // the way back crosses cells again: they are not listed twice
    CHECK(s.cells().size() == 4);
    CHECK(s.preview_at(2, 0) == 3);
    CHECK(s.preview_at(2, 1) == -1);
    const Json a = s.finish("assets/voxels/a.voxel.json");
    CHECK_FALSE(s.active());
    CHECK(s.cells().empty());
    CHECK(a["path"] == "assets/voxels/a.voxel.json");
    CHECK(a["layer"] == 1);
    CHECK(a["frame"] == 2);
    REQUIRE(a["cells"].size() == 4);
    CHECK(a["cells"][0] == Json::array({0, 7, 0, 3}));
    CHECK(a["cells"][3] == Json::array({3, 7, 0, 3}));
}

TEST_CASE("voxel stroke: erasing writes 0, cells outside are skipped, cancel and an empty finish give nothing") {
    VoxelStroke s;
    s.begin(0, 0, 0, 0, {0, 1}, 2, 2);
    s.add({5, 1});  // beyond the grid: only the cells inside are kept
    CHECK(s.cells().size() == 2);
    for (const VoxelStrokeCell& c : s.cells()) CHECK(int(c.color) == 0);
    s.cancel();
    CHECK_FALSE(s.active());
    CHECK(s.finish("p").is_null());
    s.add({0, 0});  // not active: nothing happens
    CHECK(s.cells().empty());
}

TEST_CASE("voxel selection: clamped to the document") {
    auto made = make_voxel_doc({4, 6, 5});
    REQUIRE(made.ok());
    VoxelSelection sel;
    sel.layer = 9;
    sel.frame = -3;
    sel.color = 0;
    sel.sliceY = 40;
    sel.clamp(*made);
    CHECK(sel.layer == 0);
    CHECK(sel.frame == 0);
    CHECK(sel.color == 1);
    CHECK(sel.sliceY == 5);
}

TEST_CASE("voxel model: palette count, hex and the ghost slice") {
    auto made = make_voxel_doc({3, 2, 2});
    REQUIRE(made.ok());
    VoxelDoc doc = *made;
    CHECK(voxel_palette_count(doc) == 1);
    doc.palette[3] = {255, 0, 16, 255};
    doc.materials[5].emissive = 0.5f;
    CHECK(voxel_palette_count(doc) == 5);
    CHECK(voxel_hex(doc.palette[3]) == "#ff0010");
    CHECK(voxel_hex({1, 2, 3, 0x80}) == "#01020380");

    doc.layers.push_back({"top", true});
    doc.grids.clear();
    for (std::size_t i = 0; i < 2; ++i) doc.grids.emplace_back(3, 2, 2);
    doc.grids[0].set(1, 0, 1, 2);
    doc.grids[1].set(1, 0, 1, 4);
    doc.grids[1].set(2, 0, 0, 3);
    const auto ghost = voxel_ghost_slice(doc, 0, 0, 0);  // the neighbours of layer 0
    REQUIRE(ghost.size() == 6);
    CHECK(int(ghost[1 + 3 * 1]) == 4);
    CHECK(int(ghost[2]) == 3);
    doc.layers[1].visible = false;
    CHECK(int(voxel_ghost_slice(doc, 0, 0, 0)[2]) == 0);
    CHECK(voxel_ghost_slice(doc, 5, 0, 0).size() == 6);  // a frame that does not exist: all empty
}

TEST_CASE("voxel model: the arguments of the commands") {
    const std::string p = "assets/voxels/a.voxel.json";
    CHECK(voxel_palette_color_args(p, 4, {255, 0, 0, 255}) ==
          Json::parse(R"({"path":")" + p + R"(","colors":{"4":"#ff0000"}})"));
    VoxelMaterial m;
    m.emissive = 0.5f;
    const Json mat = voxel_palette_material_args(p, 2, m);
    CHECK(mat["materials"]["2"]["emissive"] == 0.5);
    CHECK(mat["materials"]["2"].contains("roughness"));
    CHECK_FALSE(voxel_add_layer_args(p, "").contains("name"));
    CHECK(voxel_add_layer_args(p, "leaves")["name"] == "leaves");
    CHECK_FALSE(voxel_add_frame_args(p, -1, 0.2f).contains("copyFrom"));
    CHECK(voxel_add_frame_args(p, 1, 0.2f)["copyFrom"] == 1);
    CHECK(voxel_remove_layer_args(p, 2) == Json::object({{"path", p}, {"layer", 2}}));
    CHECK(voxel_remove_frame_args(p, 1) == Json::object({{"path", p}, {"frame", 1}}));
    const Json hide = voxel_set_layer_args(p, 1, "", 0);
    CHECK(hide["visible"] == false);
    CHECK_FALSE(hide.contains("name"));
    const Json rename = voxel_set_layer_args(p, 1, "crown", -1);
    CHECK(rename["name"] == "crown");
    CHECK_FALSE(rename.contains("visible"));
    CHECK(voxel_set_frame_args(p, 2, 0.5f)["duration"] == 0.5);
    CHECK(voxel_bake_args(p) == Json::object({{"path", p}}));
}

TEST_CASE("voxel undo: the entry is {$voxel: restore}") {
    const Json restore =
        Json::object({{"command", "voxel.restore"}, {"args", Json::object({{"path", "a"}, {"removeLayer", 1}})}});
    const Json result = Json::object({{"changed", 1}, {"restore", restore}});
    const auto entry = voxel_undo_entry(result);
    REQUIRE(entry);
    CHECK((*entry)["$voxel"] == restore);
    CHECK(voxel_undo_args(*entry) == restore["args"]);
    CHECK(voxel_no_undo_note(result).empty());

    CHECK_FALSE(voxel_undo_entry(Json::object({{"restore", nullptr}})));  // a dry run or no change
    CHECK_FALSE(voxel_undo_entry(Json::object({{"changed", 0}})));
    CHECK_FALSE(voxel_undo_entry(Json::object({{"restore", Json::object({{"command", "scene.save"}})}})));
    CHECK(voxel_undo_args(Json::object({{"$voxel", 3}})).is_null());

    const Json skipped = Json::object({{"restore", nullptr}, {"restoreSkipped", "the old file is over 8 MiB."}});
    CHECK(voxel_no_undo_note(skipped) == "This edit cannot be undone: the old file is over 8 MiB.");
}
