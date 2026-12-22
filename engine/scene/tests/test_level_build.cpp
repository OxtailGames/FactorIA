// The cells of a level document (M113.1b): which brushes touch which column, the mesh of one column and which columns an edit makes
// stale. Geometry is compared with tolerances and counts, never by exact float bits.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <string>
#include <vector>

#include "fa/scene/level_build.h"
#include "fa/scene/level_brush.h"

using namespace fa;

namespace {

LevelBrush box(const char* id, Vec3 pos, Vec3 size, LevelBrushMode mode = LevelBrushMode::Add) {
    LevelBrush b;
    b.id = id;
    b.kind = LevelBrushKind::Box;
    b.mode = mode;
    b.position = pos;
    b.size = size;
    return b;
}

LevelDoc doc_of(std::vector<LevelBrush> brushes, float cellSize = 16.0f) {
    LevelDoc d = make_level_doc();
    d.cellSize = cellSize;
    d.brushes = std::move(brushes);
    return d;
}

bool has_cell(const std::vector<LevelCell>& cells, int x, int z) {
    return std::any_of(cells.begin(), cells.end(),
                       [&](const LevelCell& c) { return c.coord.x == x && c.coord.z == z; });
}

bool has_coord(const std::vector<LevelCellCoord>& cells, int x, int z) {
    return std::find(cells.begin(), cells.end(), LevelCellCoord{x, z}) != cells.end();
}

LevelCellMesh build(const LevelDoc& d, int x, int z) {
    auto cells = level_cells_of(d);
    REQUIRE_MESSAGE(cells.ok(), (cells.ok() ? std::string() : cells.error().to_string()));
    for (const LevelCell& c : *cells)
        if (c.coord.x == x && c.coord.z == z) {
            auto m = level_build_cell(d, c);
            REQUIRE_MESSAGE(m.ok(), (m.ok() ? std::string() : m.error().to_string()));
            return std::move(*m);
        }
    FAIL("the level has no column (" << x << ", " << z << ")");
    return {};
}

Vec3 vertex(const MeshInput& m, std::uint32_t i) {
    return {m.positions[i * 3], m.positions[i * 3 + 1], m.positions[i * 3 + 2]};
}

// The unit normal and the area of triangle t, from the positions (not from the stored normals).
Vec3 tri_normal(const MeshInput& m, std::size_t t) {
    const Vec3 a = vertex(m, m.indices[t * 3]), b = vertex(m, m.indices[t * 3 + 1]),
               c = vertex(m, m.indices[t * 3 + 2]);
    return normalize(cross(b - a, c - a));
}

// How many triangles lie in the plane `axis` = `value` (axis 0 x, 1 y, 2 z) and face along `sign` of it.
int faces_in_plane(const MeshInput& m, int axis, float value, float sign) {
    int n = 0;
    for (std::size_t t = 0; t < m.indices.size() / 3; ++t) {
        bool inPlane = true;
        for (int k = 0; k < 3; ++k)
            inPlane = inPlane && std::fabs(m.positions[m.indices[t * 3 + k] * 3 + axis] - value) < 1e-3f;
        const Vec3 nrm = tri_normal(m, t);
        const float c = axis == 0 ? nrm.x : axis == 1 ? nrm.y : nrm.z;
        if (inPlane && c * sign > 0.9f) ++n;
    }
    return n;
}

}  // namespace

TEST_CASE("level cells: a column is listed when an additive brush belongs to it, with every brush that touches it") {
    LevelDoc d =
        doc_of({box("a", {8, 1, 8}, {4, 2, 4}),   // inside column (0, 0)
                box("b", {40, 1, 8}, {4, 2, 4}),  // inside column (2, 0)
                box("c", {16, 1, 8}, {8, 2, 4}),  // across the border of (0, 0) and (1, 0)
                box("hole", {8, 1, 8}, {1, 1, 1}, LevelBrushMode::Subtract)});  // a subtract is not listed on its own
    auto cells = level_cells_of(d);
    REQUIRE_MESSAGE(cells.ok(), (cells.ok() ? std::string() : cells.error().to_string()));
    CHECK(cells->size() == 3);
    CHECK(has_cell(*cells, 0, 0));
    CHECK(has_cell(*cells, 1, 0));
    CHECK(has_cell(*cells, 2, 0));
    CHECK_FALSE(has_cell(*cells, 0, 1));
    // sorted row by row
    CHECK(std::is_sorted(cells->begin(), cells->end(),
                         [](const LevelCell& a, const LevelCell& b) { return a.coord < b.coord; }));
    for (const LevelCell& c : *cells) {
        CHECK(std::is_sorted(c.brushes.begin(), c.brushes.end()));
        if (c.coord.x == 0) CHECK(c.brushes == std::vector<std::uint32_t>{0, 2, 3});
        if (c.coord.x == 2) CHECK(c.brushes == std::vector<std::uint32_t>{1});
    }
    // a level with no additive brush has nothing to build
    LevelDoc empty = doc_of({box("hole", {8, 1, 8}, {1, 1, 1}, LevelBrushMode::Subtract)});
    auto none = level_cells_of(empty);
    REQUIRE(none.ok());
    CHECK(none->empty());
}

TEST_CASE("level cells: a level wider than the cap of columns is a teaching error that names the brush") {
    LevelDoc d =
        doc_of({box("a", {0, 1, 0}, {1, 1, 1}), box("far", {2000, 1, 2000}, {1, 1, 1})}, 1.0f);  // 2000 x 2000 columns
    auto cells = level_cells_of(d);
    REQUIRE_FALSE(cells.ok());
    CHECK(cells.error().message.find("columns") != std::string::npos);
    CHECK_FALSE(cells.error().hint.empty());
}

TEST_CASE(
    "level build: one box is one closed column mesh with a submesh, world UVs and an occluder of its large faces") {
    LevelDoc d = doc_of({box("room", {8, 2, 8}, {4, 4, 4})});
    const LevelCellMesh m = build(d, 0, 0);
    CHECK(m.triangles == 12);
    CHECK(m.vertices == 24);
    REQUIRE(m.render.submeshes.size() == 1);
    CHECK(m.render.submeshes[0].count == 36);
    CHECK(m.render.submeshes[0].part == "default");
    CHECK(m.render.positions.size() == m.vertices * 3);
    CHECK(m.render.normals.size() == m.vertices * 3);
    CHECK(m.render.uvs.size() == m.vertices * 2);
    // every face is 16 m2: all of them are in the occluder
    CHECK(m.occluderTriangles == 12);
    CHECK(m.occluder.indices.size() == 36);
    CHECK(m.occluder.normals.empty());
    // a tiny box has no occluder
    LevelDoc small = doc_of({box("pillar", {8, 0.5f, 8}, {0.5f, 1, 0.5f})});
    const LevelCellMesh s = build(small, 0, 0);
    CHECK(s.triangles == 12);
    CHECK(s.occluderTriangles == 0);
    CHECK(s.occluder.indices.empty());
}

TEST_CASE("level build: the submeshes follow the slots, in the order of the table") {
    LevelDoc d = make_level_doc();
    LevelMaterial wall;
    wall.name = "wall";
    d.materials.insert(d.materials.begin(), wall);
    d.brushes.push_back(box("a", {4, 1, 4}, {2, 2, 2}));
    d.brushes.push_back(box("b", {10, 1, 4}, {2, 2, 2}));
    d.brushes[1].material = "wall";
    const LevelCellMesh m = build(d, 0, 0);
    REQUIRE(m.render.submeshes.size() == 2);
    CHECK(m.render.submeshes[0].part == "wall");
    CHECK(m.render.submeshes[1].part == "default");
    CHECK(m.render.submeshes[0].start == 0);
    CHECK(m.render.submeshes[1].start == m.render.submeshes[0].count);
    CHECK(m.render.submeshes[0].count + m.render.submeshes[1].count == m.render.indices.size());
}

TEST_CASE("level build: two boxes that meet at a column border give no inner face, and a wall that ends there keeps "
          "its face") {
    // [12, 16] and [16, 20] along x: one 8 m long room that the border of the columns cuts in two
    LevelDoc d = doc_of({box("left", {14, 1, 8}, {4, 2, 4}), box("right", {18, 1, 8}, {4, 2, 4})});
    const LevelCellMesh left = build(d, 0, 0);
    const LevelCellMesh right = build(d, 1, 0);
    REQUIRE_FALSE(left.empty());
    REQUIRE_FALSE(right.empty());
    // no face stands at the border x = 16 (the overlap is 1.4 cm: the inner faces of both boxes are gone, the caps are dropped)
    CHECK(faces_in_plane(left.render, 0, 16.0f, 1.0f) == 0);
    CHECK(faces_in_plane(left.render, 0, 16.0f, -1.0f) == 0);
    CHECK(faces_in_plane(right.render, 0, 16.0f, 1.0f) == 0);
    CHECK(faces_in_plane(right.render, 0, 16.0f, -1.0f) == 0);
    // no triangle of the left column faces the cut plane: the only +x faces are the ones of the level (none: the room goes on)
    for (std::size_t t = 0; t < left.render.indices.size() / 3; ++t) CHECK(tri_normal(left.render, t).x < 0.9f);
    // the outer faces are there
    CHECK(faces_in_plane(left.render, 0, 12.0f, -1.0f) == 2);
    CHECK(faces_in_plane(right.render, 0, 20.0f, 1.0f) == 2);
    // a single wall whose end lies exactly on the border keeps its end face
    LevelDoc wall = doc_of({box("wall", {14, 1, 8}, {4, 2, 4})});
    const LevelCellMesh w = build(wall, 0, 0);
    CHECK(w.triangles == 12);
    CHECK(faces_in_plane(w.render, 0, 16.0f, 1.0f) == 2);
}

TEST_CASE("level build: a subtract brush cuts a column and a column with everything cut away is empty") {
    LevelDoc d =
        doc_of({box("room", {8, 2, 8}, {4, 4, 4}), box("door", {8, 2, 8}, {8, 8, 8}, LevelBrushMode::Subtract)});
    const LevelCellMesh m = build(d, 0, 0);
    CHECK(m.empty());
    CHECK(m.triangles == 0);
    LevelDoc dent =
        doc_of({box("room", {8, 2, 8}, {4, 4, 4}), box("niche", {8, 2, 10}, {1, 1, 1}, LevelBrushMode::Subtract)});
    const LevelCellMesh n = build(dent, 0, 0);
    CHECK(n.triangles > 12);
}

TEST_CASE("level build: the same document builds the same mesh twice") {
    LevelDoc d = doc_of({box("a", {14, 1, 8}, {6, 2, 4}), box("b", {10, 1, 8}, {1, 2, 1}, LevelBrushMode::Subtract)});
    const LevelCellMesh a = build(d, 0, 0), b = build(d, 0, 0);
    CHECK(a.render.positions == b.render.positions);
    CHECK(a.render.indices == b.render.indices);
    CHECK(a.render.uvs == b.render.uvs);
    CHECK(a.occluder.indices == b.occluder.indices);
}

TEST_CASE("level dirty cells: the columns an edit touches, before and after") {
    LevelDoc a = doc_of({box("a", {8, 1, 8}, {4, 2, 4}), box("b", {40, 1, 8}, {4, 2, 4})});
    CHECK(level_dirty_cells(a, a).empty());
    // moving a brush from column (0, 0) to column (1, 0) dirties both and nothing else
    LevelDoc moved = a;
    moved.brushes[0].position = {24, 1, 8};
    auto dirty = level_dirty_cells(a, moved);
    CHECK(dirty.size() == 2);
    CHECK(has_coord(dirty, 0, 0));
    CHECK(has_coord(dirty, 1, 0));
    CHECK_FALSE(has_coord(dirty, 2, 0));
    // only a name, a tag, a group or the lock: nothing is stale
    LevelDoc renamed = a;
    renamed.brushes[0].name = "start room";
    renamed.brushes[0].tags = {"room"};
    renamed.brushes[0].locked = true;
    CHECK(level_dirty_cells(a, renamed).empty());
    // a material of a face is geometry
    LevelDoc painted = a;
    painted.brushes[1].material = "default";
    painted.brushes[1].faceMaterials = {{"+y", "default"}};
    dirty = level_dirty_cells(a, painted);
    CHECK(dirty.size() == 1);
    CHECK(has_coord(dirty, 2, 0));
    // an added and a removed brush
    LevelDoc added = a;
    added.brushes.push_back(box("c", {8, 1, 24}, {2, 2, 2}));
    dirty = level_dirty_cells(a, added);
    CHECK(dirty == std::vector<LevelCellCoord>{{0, 1}});
    dirty = level_dirty_cells(added, a);
    CHECK(dirty == std::vector<LevelCellCoord>{{0, 1}});
    // a brush that crosses a border dirties both columns
    LevelDoc wide = a;
    wide.brushes[0].size = {20, 2, 4};
    dirty = level_dirty_cells(a, wide);
    CHECK(has_coord(dirty, 0, 0));
    CHECK(has_coord(dirty, 1, 0));
    // another cell size or another slot table: every column
    LevelDoc bigger = a;
    bigger.cellSize = 32.0f;
    CHECK(level_dirty_cells(a, bigger).size() == std::size_t(level_cell_range(bigger).count()));
    LevelDoc slots = a;
    LevelMaterial extra;
    extra.name = "extra";
    slots.materials.insert(slots.materials.begin(), extra);
    CHECK(level_dirty_cells(a, slots).size() == std::size_t(level_cell_range(slots).count()));
    // a different build order of the brushes that stay: every column (a subtract cuts what is before it)
    LevelDoc swapped = a;
    std::swap(swapped.brushes[0], swapped.brushes[1]);
    CHECK(level_dirty_cells(a, swapped).size() == std::size_t(level_cell_range(swapped).count()));
}
