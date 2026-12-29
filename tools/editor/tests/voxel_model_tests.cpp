// The model of the Voxel panel (voxel_model.h): the slice hit maths, the stroke and the arguments it builds, the arguments of the other
// commands and the shape of the undo entry. No window and no Engine.
#include <cstdlib>
#include <string>

#include "editor_rig.h"
#include "doctest.h"
#include "fa/scene/voxel_mesh.h"
#include "voxel_model.h"

using namespace fa;
using namespace fa::editor;
using fa::editor::testing::en;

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
    CHECK(en(voxel_no_undo_note(skipped)) == "This edit cannot be undone: the old file is over 8 MiB.");
}

// ---- the viewport tool

TEST_CASE("voxel pick: a ray down onto a voxel gives its top face, the cell before it and a miss goes to the ground") {
    VoxelGrid g(4, 4, 4);
    g.set(1, 0, 1, 2);
    // voxelSize 0.5, pivot (0, 0, 0): cell (1, 0, 1) is the box [0.5, 1] x [0, 0.5] x [0.5, 1] in the world
    const VoxelPick top = voxel_pick(g, 0.5f, {0, 0, 0}, {0.75f, 3.0f, 0.75f}, {0, -1, 0});
    REQUIRE(top.valid);
    CHECK_FALSE(top.ground);
    CHECK(top.cell == VoxelCoord{1, 0, 1});
    CHECK(top.normal == VoxelCoord{0, 1, 0});
    CHECK(top.before == VoxelCoord{1, 1, 1});

    // the side: a ray along +x from x = -1 enters through the -x face
    const VoxelPick side = voxel_pick(g, 0.5f, {0, 0, 0}, {-1.0f, 0.25f, 0.75f}, {1, 0, 0});
    REQUIRE(side.valid);
    CHECK(side.cell == VoxelCoord{1, 0, 1});
    CHECK(side.normal == VoxelCoord{-1, 0, 0});
    CHECK(side.before == VoxelCoord{0, 0, 1});

    // an empty cell column next to it: the ground row (y = floor(pivot.y) = 0), the face is +y
    const VoxelPick ground = voxel_pick(g, 0.5f, {0, 0, 0}, {1.75f, 3.0f, 0.25f}, {0, -1, 0});
    REQUIRE(ground.valid);
    CHECK(ground.ground);
    CHECK(ground.cell == VoxelCoord{3, 0, 0});
    CHECK(ground.before == ground.cell);
    CHECK(ground.normal == VoxelCoord{0, 1, 0});

    // outside the footprint, upwards and a zero direction: nothing
    CHECK_FALSE(voxel_pick(g, 0.5f, {0, 0, 0}, {5.0f, 3.0f, 5.0f}, {0, -1, 0}).valid);
    CHECK_FALSE(voxel_pick(g, 0.5f, {0, 0, 0}, {0.75f, 3.0f, 0.75f}, {0, 1, 0}).valid);
    CHECK_FALSE(voxel_pick(g, 0.5f, {0, 0, 0}, {0.75f, 3.0f, 0.75f}, {0, 0, 0}).valid);
}

TEST_CASE("voxel pick: the pivot moves the document and the ground; a voxel in front of the ground wins") {
    VoxelGrid g(4, 4, 4);
    g.set(2, 1, 2, 1);
    // pivot (2, 1, 2) at voxelSize 1: cell (2, 1, 2) is the box [0, 1]^3 of the world, the ground y = 0 is the row y = 1
    const VoxelPick hit = voxel_pick(g, 1.0f, {2, 1, 2}, {0.5f, 5.0f, 0.5f}, {0, -1, 0});
    REQUIRE(hit.valid);
    CHECK_FALSE(hit.ground);
    CHECK(hit.cell == VoxelCoord{2, 1, 2});
    const VoxelPick ground = voxel_pick(g, 1.0f, {2, 1, 2}, {-1.5f, 5.0f, -1.5f}, {0, -1, 0});
    REQUIRE(ground.valid);
    CHECK(ground.ground);
    CHECK(ground.cell == VoxelCoord{0, 1, 0});
    // a pivot below the grid has no ground row
    CHECK_FALSE(voxel_pick(g, 1.0f, {2, -3, 2}, {-1.5f, 5.0f, -1.5f}, {0, -1, 0}).valid);
    // a slanted ray that meets the ground before a voxel farther along takes the ground
    VoxelGrid wall(8, 4, 1);
    wall.set(7, 0, 0, 1);
    const VoxelPick slanted = voxel_pick(wall, 1.0f, {0, 0, 0}, {1.5f, 2.0f, 0.5f}, {0.2f, -1, 0});
    REQUIRE(slanted.valid);
    CHECK(slanted.ground);
}

TEST_CASE("voxel pick: the target cell of each mode") {
    VoxelGrid g(3, 3, 3);
    g.set(1, 0, 1, 2);
    const VoxelPick top = voxel_pick(g, 1.0f, {0, 0, 0}, {1.5f, 5.0f, 1.5f}, {0, -1, 0});
    REQUIRE(top.valid);
    VoxelCoord at;
    CHECK(voxel_pick_target(top, VoxelToolMode::Add, false, g, at));
    CHECK(at == VoxelCoord{1, 1, 1});
    CHECK(voxel_pick_target(top, VoxelToolMode::Remove, false, g, at));
    CHECK(at == VoxelCoord{1, 0, 1});
    CHECK(voxel_pick_target(top, VoxelToolMode::Add, true, g, at));  // Shift: Add removes
    CHECK(at == VoxelCoord{1, 0, 1});
    CHECK(voxel_pick_target(top, VoxelToolMode::Remove, true, g, at));  // and Remove adds
    CHECK(at == VoxelCoord{1, 1, 1});
    CHECK(voxel_pick_target(top, VoxelToolMode::Paint, false, g, at));
    CHECK(at == VoxelCoord{1, 0, 1});
    CHECK(voxel_pick_target(top, VoxelToolMode::Box, false, g, at));  // a box starts in the air in front of the face
    CHECK(at == VoxelCoord{1, 1, 1});
    CHECK(voxel_pick_target(top, VoxelToolMode::Box, true, g, at));  // a carving box starts on the voxel
    CHECK(at == VoxelCoord{1, 0, 1});
    CHECK(voxel_pick_target(top, VoxelToolMode::Extrude, false, g, at));
    CHECK(at == VoxelCoord{1, 0, 1});
    CHECK_FALSE(voxel_pick_target(top, VoxelToolMode::Off, false, g, at));

    // the top row of the grid: the cell in front of its top face lies outside, so Add has no target there
    g.set(1, 2, 1, 3);
    const VoxelPick roof = voxel_pick(g, 1.0f, {0, 0, 0}, {1.5f, 9.0f, 1.5f}, {0, -1, 0});
    REQUIRE(roof.valid);
    CHECK(roof.cell == VoxelCoord{1, 2, 1});
    CHECK_FALSE(voxel_pick_target(roof, VoxelToolMode::Add, false, g, at));
    CHECK(voxel_pick_target(roof, VoxelToolMode::Remove, false, g, at));

    // the ground: Add and a filling box have a target, the others do not
    const VoxelPick ground = voxel_pick(g, 1.0f, {0, 0, 0}, {0.5f, 5.0f, 0.5f}, {0, -1, 0});
    REQUIRE(ground.valid);
    REQUIRE(ground.ground);
    CHECK(voxel_pick_target(ground, VoxelToolMode::Add, false, g, at));
    CHECK(at == VoxelCoord{0, 0, 0});
    CHECK_FALSE(voxel_pick_target(ground, VoxelToolMode::Remove, false, g, at));
    CHECK_FALSE(voxel_pick_target(ground, VoxelToolMode::Paint, false, g, at));
    CHECK_FALSE(voxel_pick_target(ground, VoxelToolMode::Extrude, false, g, at));
    CHECK_FALSE(voxel_pick_target(VoxelPick{}, VoxelToolMode::Add, false, g, at));

    // a ray that starts inside a voxel has no face: nothing to build on or push
    VoxelPick inside = top;
    inside.normal = {0, 0, 0};
    inside.before = inside.cell;
    CHECK_FALSE(voxel_pick_target(inside, VoxelToolMode::Add, false, g, at));
}

TEST_CASE("voxel tool: face names and box sizes") {
    CHECK(voxel_face_name({1, 0, 0}) == "+x");
    CHECK(voxel_face_name({0, -1, 0}) == "-y");
    CHECK(voxel_face_name({0, 0, 1}) == "+z");
    CHECK(voxel_face_name({0, 0, 0}).empty());
    CHECK(voxel_face_name({1, 1, 0}).empty());
    CHECK(voxel_box_cell_count({0, 0, 0}, {0, 0, 0}) == 1);
    CHECK(voxel_box_cell_count({3, 1, 0}, {0, 2, 1}) == 4 * 2 * 2);  // corners in any order
    CHECK(voxel_box_cell_count({0, 0, 0}, {1000000, 1000000, 1000000}) == (std::uint64_t(1000001) * 1000001 * 1000001));
    CHECK(voxel_tool_has_opposite(VoxelToolMode::Add));
    CHECK_FALSE(voxel_tool_has_opposite(VoxelToolMode::Paint));
    CHECK_FALSE(voxel_tool_has_opposite(VoxelToolMode::Off));
}

TEST_CASE("voxel tool stroke: add, remove and paint send one voxel.set with each cell once") {
    VoxelToolStroke s;
    s.begin(VoxelToolMode::Add, false, 1, 2, 7);
    CHECK(s.active());
    CHECK(s.add_cell({1, 0, 1}));
    CHECK(s.add_cell({2, 0, 1}));
    CHECK_FALSE(s.add_cell({1, 0, 1}));  // crossed again
    const VoxelToolCall add = s.call("a.voxel.json");
    CHECK(add.command == "voxel.set");
    CHECK(add.args["layer"] == 1);
    CHECK(add.args["frame"] == 2);
    REQUIRE(add.args["cells"].size() == 2);
    CHECK(add.args["cells"][0] == Json::array({1, 0, 1, 7}));
    CHECK(add.args["cells"][1] == Json::array({2, 0, 1, 7}));
    CHECK(s.active());  // call() does not end it
    CHECK(s.finish("a.voxel.json").command == "voxel.set");
    CHECK_FALSE(s.active());
    CHECK(s.finish("a.voxel.json").command.empty());

    s.begin(VoxelToolMode::Remove, false, 0, 0, 7);
    s.add_cell({3, 3, 3});
    CHECK(s.call("p").args["cells"][0] == Json::array({3, 3, 3, 0}));
    s.begin(VoxelToolMode::Remove, true, 0, 0, 7);  // Shift: Remove adds
    s.add_cell({3, 3, 3});
    CHECK(s.call("p").args["cells"][0] == Json::array({3, 3, 3, 7}));
    s.begin(VoxelToolMode::Add, true, 0, 0, 7);  // Shift: Add removes
    s.add_cell({3, 3, 3});
    CHECK(s.call("p").args["cells"][0] == Json::array({3, 3, 3, 0}));
    s.begin(VoxelToolMode::Paint, true, 0, 0, 4);  // Paint has no opposite
    s.add_cell({0, 0, 0});
    CHECK_FALSE(s.opposite());
    CHECK(s.call("p").args["cells"][0] == Json::array({0, 0, 0, 4}));
    s.cancel();
    CHECK(s.call("p").command.empty());
    CHECK_FALSE(s.add_cell({0, 0, 0}));  // not active
}

TEST_CASE("voxel tool stroke: box corners in any order and extrude with its face") {
    VoxelToolStroke s;
    s.begin(VoxelToolMode::Box, false, 0, 0, 3);
    CHECK(s.empty());
    s.set_corner_a({4, 0, 2});
    CHECK_FALSE(s.empty());  // a click without a drag is a box of one cell
    CHECK(s.call("p").args["from"] == Json::array({4, 0, 2}));
    CHECK(s.call("p").args["to"] == Json::array({4, 0, 2}));
    s.set_corner_b({1, 2, 2});
    CHECK(s.has_corner_b());
    const VoxelToolCall box = s.finish("p");
    CHECK(box.command == "voxel.box");
    CHECK(box.args["from"] == Json::array({4, 0, 2}));
    CHECK(box.args["to"] == Json::array({1, 2, 2}));
    CHECK(box.args["color"] == 3);
    CHECK_FALSE(box.args.contains("cells"));

    s.begin(VoxelToolMode::Box, true, 0, 0, 3);  // Shift: carve
    s.set_corner_a({0, 0, 0});
    CHECK(s.call("p").args["color"] == 0);

    s.begin(VoxelToolMode::Extrude, false, 2, 1, 3);
    CHECK(s.empty());
    s.set_face({1, 0, 1}, {0, 1, 0});
    const VoxelToolCall up = s.finish("p");
    CHECK(up.command == "voxel.extrude_face");
    CHECK(up.args["cell"] == Json::array({1, 0, 1}));
    CHECK(up.args["face"] == "+y");
    CHECK(up.args["layers"] == 1);
    CHECK(up.args["layer"] == 2);
    s.begin(VoxelToolMode::Extrude, true, 0, 0, 3);
    s.set_face({1, 0, 1}, {-1, 0, 0});
    const VoxelToolCall in = s.finish("p");
    CHECK(in.args["face"] == "-x");
    CHECK(in.args["layers"] == -1);

    s.begin(VoxelToolMode::Box, false, 0, 0, 3);
    CHECK_FALSE(s.add_cell({0, 0, 0}));  // a box has no cell list
}

TEST_CASE("voxel preview: the greedy mesh of the visible layers, with the colours of the palette") {
    auto made = make_voxel_doc({4, 4, 4});
    REQUIRE(made.ok());
    VoxelDoc doc = *made;
    doc.voxelSize = 0.5f;
    doc.pivot = {2, 0, 2};
    doc.palette[1] = {200, 10, 10, 255};
    doc.palette[2] = {10, 200, 10, 255};
    doc.layers.push_back({"hidden", false});
    doc.grids.clear();
    for (std::size_t i = 0; i < 2; ++i) doc.grids.emplace_back(4, 4, 4);
    doc.grids[0].set(0, 0, 0, 1);
    doc.grids[1].set(3, 3, 3, 2);  // on a hidden layer: neither drawn nor picked
    const VoxelPreview p = voxel_preview_build(doc, 0, 5);
    CHECK(p.version == 5);
    CHECK(p.frame == 0);
    CHECK_FALSE(p.tooBig);
    CHECK(p.triangles() == 12);  // one cube: six quads
    REQUIRE(p.colors.size() == 12);
    for (const VoxelColor& c : p.colors) CHECK(c == doc.palette[1]);
    CHECK(p.visible.get(3, 3, 3) == 0);
    CHECK(p.visible.get(0, 0, 0) == 1);
    CHECK(p.boundsMin.x == doctest::Approx(-1.0f));
    CHECK(p.boundsMax.x == doctest::Approx(1.0f));
    CHECK(p.boundsMax.y == doctest::Approx(2.0f));
    for (const Vec3& n : p.normals) CHECK(length(n) == doctest::Approx(1.0f));
    // the cell (0, 0, 0) is the box from (-1, 0, -1) to (-0.5, 0.5, -0.5): every vertex is on it
    for (const Vec3& v : p.positions) {
        CHECK(v.x >= -1.0f - 1e-5f);
        CHECK(v.x <= -0.5f + 1e-5f);
    }
    CHECK(voxel_index_of_uv(voxel_palette_uv(0)) == 0);
    CHECK(voxel_index_of_uv(voxel_palette_uv(37)) == 37);
    CHECK(voxel_index_of_uv(voxel_palette_uv(255)) == 255);

    // an empty frame gives no triangles; a frame that does not exist gives an empty grid
    CHECK(voxel_preview_build(doc, 9, 6).triangles() == 0);
}

TEST_CASE("voxel ghost: the reads one Y costs, in 64 bits") {
    auto made = make_voxel_doc({8, 4, 5});
    REQUIRE(made.ok());
    VoxelDoc doc = *made;
    CHECK(voxel_ghost_cost(doc, 0) == 0);  // one layer: no neighbours
    doc.layers.push_back({"b", true});
    doc.layers.push_back({"c", false});
    CHECK(voxel_ghost_cost(doc, 0) == 8 * 5);  // the hidden layer is not read
    CHECK(voxel_ghost_cost(doc, 1) == 8 * 5);
    doc.size = {1 << 20, 4, 1 << 20};  // 2^40 cells a layer: a 32-bit product would wrap
    CHECK(voxel_ghost_cost(doc, 0) == (std::uint64_t{1} << 40));
    CHECK(voxel_ghost_cost(doc, 0) > kVoxelGhostDragCost);
}

TEST_CASE("voxel tool: the number keys pick the modes and [ ] step the palette entry") {
    CHECK(voxel_tool_mode_for_key(1) == VoxelToolMode::Add);
    CHECK(voxel_tool_mode_for_key(2) == VoxelToolMode::Remove);
    CHECK(voxel_tool_mode_for_key(3) == VoxelToolMode::Paint);
    CHECK(voxel_tool_mode_for_key(4) == VoxelToolMode::Box);
    CHECK(voxel_tool_mode_for_key(5) == VoxelToolMode::Extrude);
    CHECK(voxel_tool_mode_for_key(0) == VoxelToolMode::Off);
    CHECK(voxel_tool_mode_for_key(6) == VoxelToolMode::Off);
    CHECK(voxel_tool_mode_for_key(-1) == VoxelToolMode::Off);
    CHECK(voxel_tool_step_color(3, -1, 8) == 2);
    CHECK(voxel_tool_step_color(1, -1, 8) == 1);  // never index 0 (no cell)
    CHECK(voxel_tool_step_color(8, 1, 8) == 8);
    CHECK(voxel_tool_step_color(5, 1, 0) == 1);  // an empty palette still leaves index 1
}

TEST_CASE("voxel undo: a light restore is the command itself with the old values") {
    const Json restore = Json::object(
        {{"command", "voxel.set_layer"},
         {"args", Json::object({{"path", "a.voxel.json"}, {"layer", 2}, {"name", "old"}, {"visible", true}})}});
    const auto entry = voxel_undo_entry(Json::object({{"changed", 1}, {"restore", restore}}));
    REQUIRE(entry);
    CHECK(voxel_undo_command(*entry) == "voxel.set_layer");  // what voxel_apply_undo runs
    CHECK(voxel_undo_args(*entry) == restore["args"]);
    CHECK(voxel_undo_command(Json::object({{"$voxel", restore}})) == "voxel.set_layer");
    const Json full = Json::object({{"command", "voxel.restore"}, {"args", Json::object({{"path", "a"}})}});
    CHECK(voxel_undo_command(*voxel_undo_entry(Json::object({{"restore", full}}))) == "voxel.restore");
    CHECK(voxel_undo_command(Json::object({{"$voxel", 3}})).empty());
    CHECK_FALSE(
        voxel_undo_entry(Json::object({{"restore", Json::object({{"command", "voxel."}, {"args", Json::object()}})}})));
    CHECK_FALSE(voxel_undo_entry(
        Json::object({{"restore", Json::object({{"command", "voxel.bake"}, {"args", Json::object()}})}})));
    CHECK_FALSE(voxel_undo_entry(
        Json::object({{"restore", Json::object({{"command", "scene.save"}, {"args", Json::object()}})}})));
}
