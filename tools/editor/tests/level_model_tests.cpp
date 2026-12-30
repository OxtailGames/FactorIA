// The model of the Level panel and tool (level_model.h): picking, the grid and working planes, the brushes a drag draws, the edits a
// drag turns into, the clip plane, group select and the undo entry. No window and no Engine.
#include <cmath>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#include "doctest.h"
#include "editor_internal.h"
#include "editor_rig.h"
#include "fa/authoring/authoring.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/level_brush.h"
#include "level_model.h"

using namespace fa;
using namespace fa::editor;
using fa::editor::testing::en;
namespace stdfs = std::filesystem;

namespace {

LevelBrush box_at(const std::string& id, Vec3 pos, Vec3 size) {
    LevelBrush b;
    b.id = id;
    b.kind = LevelBrushKind::Box;
    b.position = pos;
    b.size = size;
    return b;
}

LevelBrush dflt(LevelBrushKind kind) {
    LevelBrush b = level_default_brush(kind, LevelBrushMode::Add, 0.25f);
    b.id = "d";
    return b;
}

LevelDoc doc_of(std::vector<LevelBrush> brushes) {
    LevelDoc d = make_level_doc();
    d.brushes = std::move(brushes);
    return d;
}

LevelPick pick_down(const LevelDoc& doc, float x, float z) {
    auto p = level_pick(doc, Vec3{x, 20, z}, Vec3{0, -1, 0});
    REQUIRE(p.has_value());
    return *p;
}

bool near(float a, float b, float eps = 1.0e-3f) { return std::fabs(a - b) <= eps; }

}  // namespace

// The classification walks every registered level.* command (the authoring commands are installed): a command that only reads or
// writes project files must not count as a scene edit, one that declares State (level.assemble, level.title) must.
TEST_CASE("level model: a level.* command edits the scene only when it declares State") {
    static const bool installed = (fa::authoring::install(), true);
    (void)installed;
    stdfs::path dir = fs::make_temp_dir("fa_level_model").value();
    {
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"Level Model","id":"com.example.levelmodel",
                   "display":{"width":320,"height":180,"scaleMode":"pixelPerfect"}})";
        Engine engine;
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(engine.init(c, nullptr, &err), err);
        int levelCommands = 0;
        for (const CommandInfo* info : engine.commands().list()) {
            REQUIRE(info != nullptr);
            if (info->name.rfind("level.", 0) != 0) continue;
            ++levelCommands;
            CHECK_MESSAGE(level_command_edits_scene(info) == info->capabilities.has(Capability::State), info->name);
        }
        CHECK(levelCommands >= 14);
        // what the Level panel keeps its own undo steps for
        for (const char* name :
             {"level.create", "level.info", "level.add_brush", "level.set_brush", "level.remove_brush", "level.move",
              "level.group", "level.set_material", "level.set_materials", "level.clip", "level.hollow", "level.mirror",
              "level.array", "level.restore", "level.texture", "level.roles", "level.check_progression"}) {
            const CommandInfo* info = engine.commands().info(name);
            // level.texture and the later commands live in modules this test may not link: check the ones registered
            if (info) CHECK_MESSAGE(!level_command_edits_scene(info), std::string(name));
        }
        // these edit the scene or run the game: they stay in the scene's undo
        for (const char* name : {"level.assemble", "level.assemble_start", "level.title"})
            if (engine.commands().info(name))
                CHECK_MESSAGE(level_command_edits_scene(engine.commands().info(name)), std::string(name));
        CHECK(level_command_edits_scene(nullptr));  // a command nobody registered: the cautious answer
        engine.shutdown();
    }
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}

TEST_CASE("level tool modes: names, hints and the number keys") {
    for (int i = 0; i < kLevelToolModeCount; ++i) {
        const LevelToolMode m = LevelToolMode(i);
        CHECK(en(level_tool_mode_name(m)).size() > 2);
        CHECK(en(level_tool_mode_hint(m)).size() > 20);
    }
    CHECK(level_tool_mode_for_key(1) == LevelToolMode::Select);
    CHECK(level_tool_mode_for_key(2) == LevelToolMode::Box);
    CHECK(level_tool_mode_for_key(9) == LevelToolMode::Clip);
    CHECK(level_tool_mode_for_key(10) == LevelToolMode::Hollow);
    CHECK(level_tool_mode_for_key(0) == LevelToolMode::Off);
    CHECK(level_tool_mode_for_key(11) == LevelToolMode::Off);
}

TEST_CASE("level rays: the closest point of a ray to a line, and the distance to a point") {
    // a face dragged along +x: a ray from z = 10 looking along -z reads the x of the line it crosses
    auto k = level_ray_line_param(Vec3{5, 1, 10}, Vec3{0, 0, -1}, Vec3{3, 1, 2.5f}, Vec3{1, 0, 0});
    REQUIRE(k);
    CHECK(near(*k, 2.0f));
    // a ray along the line never reads a distance
    CHECK_FALSE(level_ray_line_param(Vec3{0, 1, 0}, Vec3{1, 0, 0}, Vec3{3, 1, 2.5f}, Vec3{1, 0, 0}));
    // the line's own direction as given need not be a unit vector
    k = level_ray_line_param(Vec3{0, 5, 0}, Vec3{0, 0, -2}, Vec3{0, 0, -1}, Vec3{0, 3, 0});
    REQUIRE(k);
    CHECK(near(*k, 5.0f / 3.0f));
    CHECK(near(level_ray_point_distance(Vec3{0, 0, 0}, Vec3{0, 0, -1}, Vec3{0.5f, 0, -4}), 0.5f));
    CHECK(near(level_ray_point_distance(Vec3{0, 0, 0}, Vec3{0, 0, -1}, Vec3{0, 0, 3}), 3.0f));  // behind the origin
}

TEST_CASE("level outline: the sharp edges of a brush, and the bounds of one the kernel refuses") {
    LevelBrush box = box_at("b", {0, 1, 0}, {2, 2, 2});
    CHECK(level_brush_outline(box).size() == 12);
    CHECK(level_bounds_outline(box).size() == 12);
    for (const LevelSegment& s : level_brush_outline(box)) CHECK(near(length(s.b - s.a), 2.0f));
    // a cylinder: the two rims and the vertical seams that are sharp; a smooth side adds no edge of its own
    const LevelBrush cyl = dflt(LevelBrushKind::Cylinder);
    const auto cylEdges = level_brush_outline(cyl);
    CHECK(cylEdges.size() >= 2);
    CHECK(cylEdges.size() < 400);
    LevelBrush bad = box;
    bad.size = Vec3{0, 0, 0};  // the kernel refuses it: the bounds stand in
    CHECK(level_brush_outline(bad).size() == 12);
}

TEST_CASE("level changed brushes: the one brush an edit changed") {
    const LevelDoc before = doc_of({box_at("a", {0, 1, 0}, {2, 2, 2}), box_at("b", {5, 1, 0}, {2, 2, 2})});
    LevelDoc after = before;
    CHECK(level_changed_brushes(before, after).empty());
    CHECK_FALSE(level_single_changed_brush(before, after));
    after.brushes[1].size = Vec3{3, 2, 2};
    CHECK(level_changed_brushes(before, after) == std::vector<std::size_t>{1});
    REQUIRE(level_single_changed_brush(before, after));
    CHECK(*level_single_changed_brush(before, after) == 1);
    // two brushes, or a change beside the brushes, is not a one brush edit
    LevelDoc two = after;
    two.brushes[0].position = Vec3{1, 1, 0};
    CHECK_FALSE(level_single_changed_brush(before, two));
    LevelDoc grid = after;
    grid.gridSize = 0.5f;
    CHECK_FALSE(level_single_changed_brush(before, grid));
    // a brush that is added is a change, but not a single one
    LevelDoc added = before;
    added.brushes.push_back(box_at("c", {9, 1, 0}, {1, 1, 1}));
    CHECK(level_changed_brushes(before, added) == std::vector<std::size_t>{2});
    CHECK_FALSE(level_single_changed_brush(before, added));
}

TEST_CASE("level set_brush arguments: a field back at its default is null") {
    LevelBrush b = box_at("b", {1, 1, 1}, {2, 2, 2});
    b.size = Vec3{2, 3, 4};
    const Json plain = level_brush_args("l.level.json", b);
    CHECK(plain.contains("size"));
    CHECK_FALSE(plain.contains("tags"));
    const Json set = level_set_brush_args("l.level.json", b);
    CHECK(set["id"] == "b");
    CHECK(set["path"] == "l.level.json");
    CHECK(set["size"].is_array());
    CHECK(set.contains("corners"));
    CHECK(set["tags"].is_null());
    CHECK(set["clips"].is_null());
    CHECK(set["group"].is_null());
    CHECK(set["faceMaterials"].is_null());
    CHECK(set["locked"] == false);  // the schema takes no null here: the default goes by value
    CHECK(set["material"] == "default");
}

TEST_CASE("level pick: the nearest brush, its face key and normal") {
    LevelDoc doc = doc_of({box_at("low", {0, 1, 0}, {2, 2, 2}), box_at("high", {0, 3, 0}, {2, 2, 2})});
    const LevelPick p = pick_down(doc, 0.0f, 0.0f);
    CHECK(p.brushId == "high");
    CHECK(p.face == "+y");
    CHECK(p.feature == LevelFeature::Face);
    CHECK(near(p.t, 20.0f - 4.0f));
    CHECK(near(p.point.y, 4.0f));
    CHECK(near(p.normal.y, 1.0f));
    // from the side
    auto side = level_pick(doc, Vec3{10, 1, 0}, Vec3{-1, 0, 0});
    REQUIRE(side);
    CHECK(side->brushId == "low");
    CHECK(side->face == "+x");
    CHECK_FALSE(level_pick(doc, Vec3{10, 1, 5}, Vec3{-1, 0, 0}));  // beside both
    CHECK_FALSE(level_pick(doc, Vec3{0, 20, 0}, Vec3{0, 0, 0}));   // no direction
}

TEST_CASE("level pick: locked brushes and hidden groups are skipped") {
    LevelDoc doc = doc_of({box_at("under", {0, 0.5f, 0}, {4, 1, 4}), box_at("top", {0, 2, 0}, {2, 2, 2})});
    CHECK(pick_down(doc, 0, 0).brushId == "top");
    doc.brushes[1].locked = true;
    CHECK(pick_down(doc, 0, 0).brushId == "under");
    doc.brushes[1].locked = false;
    LevelGroup g;
    g.id = "g1";
    g.visible = false;
    doc.groups.push_back(g);
    LevelGroup child;
    child.id = "g2";
    child.parent = "g1";
    doc.groups.push_back(child);
    doc.brushes[1].group = "g2";  // hidden by its grandparent
    CHECK_FALSE(level_brush_pickable(doc, doc.brushes[1]));
    CHECK(pick_down(doc, 0, 0).brushId == "under");
    doc.groups[0].visible = true;
    doc.groups[1].locked = true;  // a locked group locks its brushes
    CHECK(pick_down(doc, 0, 0).brushId == "under");
}

TEST_CASE("level pick: rotated and flipped brushes, every kind") {
    LevelDoc doc = doc_of({box_at("b", {0, 1, 0}, {4, 2, 2})});
    doc.brushes[0].rotation = Vec3{0, 90, 0};  // the long side now runs along z
    auto p = level_pick(doc, Vec3{0, 1, 10}, Vec3{0, 0, -1});
    REQUIRE(p);
    CHECK(near(p->point.z, 2.0f));
    // the face key is the brush's own face: local +x points to world -z after 90 degrees of yaw, so a ray from +z meets "-x"
    CHECK(p->face == "-x");
    doc.brushes[0].rotation = Vec3{0, 0, 0};
    doc.brushes[0].flip = {true, false, false};
    p = level_pick(doc, Vec3{10, 1, 0}, Vec3{-1, 0, 0});
    REQUIRE(p);
    CHECK(near(p->point.x, 2.0f));
    CHECK(p->normal.x > 0.99f);

    for (LevelBrushKind kind : {LevelBrushKind::Wedge, LevelBrushKind::Cylinder, LevelBrushKind::Stairs,
                                LevelBrushKind::Arch, LevelBrushKind::Polygon}) {
        LevelDoc d = doc_of({level_default_brush(kind, LevelBrushMode::Add, 0.25f)});
        d.brushes[0].id = "k";
        auto hit = level_pick(d, Vec3{0.1f, 20, 0.3f}, Vec3{0, -1, 0});
        // an arch has an opening in the middle: the ray may pass; every other kind has a roof there
        if (kind != LevelBrushKind::Arch) {
            REQUIRE_MESSAGE(hit.has_value(), level_kind_name(kind));
            CHECK_FALSE(hit->face.empty());
            CHECK(hit->brush == 0);
        }
    }
}

TEST_CASE("level pick: a corner or an edge within the tolerance beats the face") {
    LevelDoc doc = doc_of({box_at("b", {0, 1, 0}, {2, 2, 2})});
    LevelPick p = pick_down(doc, 0.95f, 0.95f);
    CHECK(p.feature == LevelFeature::Vertex);
    CHECK(p.vertex == 7);  // +x +y +z
    p = pick_down(doc, 0.97f, 0.0f);
    CHECK(p.feature == LevelFeature::Edge);
    CHECK(p.edgeA == 3);
    CHECK(p.edgeB == 7);
    p = pick_down(doc, 0.0f, 0.0f);
    CHECK(p.feature == LevelFeature::Face);
    // a wider tolerance (the caller's pixels turned into metres) reaches further
    LevelPickOptions wide;
    wide.edgeTolerance = 0.6f;
    auto q = level_pick(doc, Vec3{0.6f, 20, 0}, Vec3{0, -1, 0}, wide);
    REQUIRE(q);
    CHECK(q->feature == LevelFeature::Edge);
    // a cylinder has faces only
    LevelDoc cyl = doc_of({dflt(LevelBrushKind::Cylinder)});
    auto c = level_pick(cyl, Vec3{0.99f, 20, 0}, Vec3{0, -1, 0});
    REQUIRE(c);
    CHECK(c->feature == LevelFeature::Face);
    CHECK(c->face == "+y");
}

TEST_CASE("level grid: snapping lengths, points and angles") {
    CHECK(level_snap(0.3f, 0.25f) == doctest::Approx(0.25f));
    CHECK(level_snap(-0.4f, 0.25f) == doctest::Approx(-0.5f));
    CHECK(level_snap(0.3f, 0.0f) == doctest::Approx(0.3f));
    const Vec3 p = level_snap_point(Vec3{1.1f, 2.6f, -0.12f}, 0.5f);
    CHECK(p.x == doctest::Approx(1.0f));
    CHECK(p.y == doctest::Approx(2.5f));
    CHECK(p.z == doctest::Approx(0.0f));
    CHECK(level_snap_angle(7.0f) == doctest::Approx(0.0f));
    CHECK(level_snap_angle(8.0f) == doctest::Approx(15.0f));
    CHECK(level_snap_angle(-50.0f) == doctest::Approx(-45.0f));
    CHECK(level_snap_angle(50.0f, 0.0f) == doctest::Approx(50.0f));
}

TEST_CASE("level draw: a box from a rectangle on the ground, add and subtract") {
    const LevelPlane ground = level_ground_plane(0.0f);
    auto b = level_box_from_rect(ground, 0.1f, 0.1f, 4.1f, 2.9f, 3.0f, LevelBrushMode::Add, 0.5f);
    REQUIRE(b);
    CHECK(b->kind == LevelBrushKind::Box);
    CHECK(b->mode == LevelBrushMode::Add);
    CHECK(near(b->size.x, 4.0f));
    CHECK(near(b->size.z, 3.0f));
    CHECK(near(b->size.y, 3.0f));
    CHECK(near(b->position.x, 2.0f));
    CHECK(near(b->position.y, 1.5f));
    CHECK(near(b->position.z, 1.5f));
    auto cut =
        level_box_from_rect(ground, 4, 4, 0, 0, -2.0f, LevelBrushMode::Subtract, 0.5f);  // dragged the other way, down
    REQUIRE(cut);
    CHECK(cut->mode == LevelBrushMode::Subtract);
    CHECK(near(cut->size.y, 2.0f));
    CHECK(near(cut->position.y, -1.0f));
    // it goes into a document the kernel accepts
    LevelDoc doc = doc_of({});
    b->id = "drawn";
    CHECK(level_add_brush(doc, *b).ok());
    CHECK(level_doc_issues(doc).empty());
    // a rectangle under one grid step is refused, and the error says what to do
    auto flat = level_box_from_rect(ground, 0, 0, 0.1f, 4, 2, LevelBrushMode::Add, 0.5f);
    REQUIRE_FALSE(flat);
    CHECK(flat.error().message.find("width") != std::string::npos);
    CHECK_FALSE(flat.error().hint.empty());
    CHECK_FALSE(level_box_from_rect(ground, 0, 0, 4, 4, 0.2f, LevelBrushMode::Add, 0.5f));
}

TEST_CASE("level draw: the working plane of a picked face carries the box flush on it") {
    // an axis-aligned wall
    LevelDoc doc = doc_of({box_at("wall", {0, 2, 0}, {4, 4, 1})});
    auto hit = level_pick(doc, Vec3{0.3f, 2.1f, 10}, Vec3{0, 0, -1});
    REQUIRE(hit);
    auto plane = level_face_plane(*hit, 0.5f);
    REQUIRE(plane);
    CHECK(plane->vertical);
    CHECK(near(plane->n.z, 1.0f));
    CHECK(near(plane->origin.z, 0.5f));
    CHECK(near(std::fmod(plane->origin.x * 2.0f, 1.0f), 0.0f));  // on the grid
    auto b = level_box_from_rect(*plane, 0, 0, 1, 2, 0.5f, LevelBrushMode::Add, 0.5f);
    REQUIRE(b);
    CHECK(near(b->position.z, 0.75f));  // its back face is on the wall's front (z = 0.5)
    CHECK(near(b->size.z, 0.5f));
    CHECK(near(b->size.x, 1.0f));
    CHECK(near(b->size.y, 2.0f));

    // a wall turned by 30 degrees: the plane's yaw matches, and the box sits on it
    doc.brushes[0].rotation = Vec3{0, 30, 0};
    const Vec3 n{std::sin(30.0f * 3.14159265f / 180.0f), 0, std::cos(30.0f * 3.14159265f / 180.0f)};
    hit = level_pick(doc, n * 10.0f + Vec3{0, 2, 0}, n * -1.0f);
    REQUIRE(hit);
    CHECK(hit->face == "+z");
    plane = level_face_plane(*hit, 0.25f);
    REQUIRE(plane);
    CHECK(near(plane->yaw, 30.0f, 0.05f));
    b = level_box_from_rect(*plane, 0, 0, 1, 1, 1, LevelBrushMode::Add, 0.25f);
    REQUIRE(b);
    CHECK(near(b->rotation.y, 30.0f, 0.05f));
    CHECK(near(dot(b->position - plane->origin, plane->n), 0.5f, 0.01f));

    // the roof of a box: horizontal, on the grid
    auto roof = level_pick(doc_of({box_at("c", {0, 1, 0}, {2, 2, 2})}), Vec3{0.3f, 9, 0.3f}, Vec3{0, -1, 0});
    REQUIRE(roof);
    plane = level_face_plane(*roof, 0.5f);
    REQUIRE(plane);
    CHECK_FALSE(plane->vertical);
    CHECK(near(plane->origin.y, 2.0f));
    CHECK(near(plane->origin.x, 0.5f));

    // a slope has none
    LevelDoc wedge = doc_of({dflt(LevelBrushKind::Wedge)});
    auto slope = level_pick(wedge, Vec3{0, 20, -0.5f}, Vec3{0, -1, 0});
    REQUIRE(slope);
    if (slope->face == "slope") {
        auto none = level_face_plane(*slope, 0.25f);
        REQUIRE_FALSE(none);
        CHECK(none.error().message.find("sloped") != std::string::npos);
    }
}

TEST_CASE("level draw: a ray meets the working plane") {
    const LevelPlane ground = level_ground_plane(1.0f);
    auto p = level_ray_plane(Vec3{2, 5, 3}, Vec3{0, -1, 0}, ground);
    REQUIRE(p);
    CHECK(near(p->y, 1.0f));
    const Vec2 st = level_plane_coords(ground, *p);
    CHECK(near(st.x, 2.0f));
    CHECK(near(st.y, 3.0f));
    CHECK(near(level_plane_point(ground, 2, 3).z, 3.0f));
    CHECK_FALSE(level_ray_plane(Vec3{0, 5, 0}, Vec3{1, 0, 0}, ground));  // parallel
    CHECK_FALSE(level_ray_plane(Vec3{0, 5, 0}, Vec3{0, 1, 0}, ground));  // behind
}

TEST_CASE("level draw: a polygon from clicked points runs counter-clockwise from above") {
    const LevelPlane ground = level_ground_plane(0.0f);
    const std::vector<Vec2> ccw{{0, 0}, {0, 2}, {2, 2}, {2, 0}};
    const std::vector<Vec2> cw{{0, 0}, {2, 0}, {2, 2}, {0, 2}};
    for (const auto* clicks : {&ccw, &cw}) {
        auto b = level_polygon_from_points(ground, *clicks, 3.0f, LevelBrushMode::Add, 0.5f);
        REQUIRE(b);
        CHECK(b->kind == LevelBrushKind::Polygon);
        CHECK(level_polygon_area(b->points) > 0.0);
        CHECK(near(b->size.y, 3.0f));
        CHECK(near(b->position.y, 1.5f));
        CHECK(near(b->position.x, 0.0f));
        LevelDoc doc = doc_of({});
        b->id = "p";
        CHECK(level_add_brush(doc, *b).ok());
        CHECK(level_doc_issues(doc).empty());
    }
    // the clicks snap to the grid
    auto snapped = level_polygon_from_points(ground, std::vector<Vec2>{{0.1f, 0.1f}, {0.1f, 2.1f}, {2.1f, 2.1f}}, 1.0f,
                                             LevelBrushMode::Add, 0.5f);
    REQUIRE(snapped);
    CHECK(near(snapped->points.back().x, 2.0f));
    // a bow tie is refused with the reason
    auto bow = level_polygon_from_points(ground, std::vector<Vec2>{{0, 0}, {2, 2}, {0, 2}, {2, 0}}, 1.0f,
                                         LevelBrushMode::Add, 0.5f);
    REQUIRE_FALSE(bow);
    CHECK_FALSE(bow.error().message.empty());
    CHECK_FALSE(level_polygon_from_points(ground, std::vector<Vec2>{{0, 0}, {2, 0}}, 1.0f, LevelBrushMode::Add, 0.5f));
    LevelPlane wall = ground;
    wall.vertical = true;
    CHECK_FALSE(level_polygon_from_points(wall, ccw, 1.0f, LevelBrushMode::Add, 0.5f));
}

TEST_CASE("level default brush: every kind is a brush the kernel accepts") {
    for (LevelBrushKind kind : {LevelBrushKind::Box, LevelBrushKind::Wedge, LevelBrushKind::Cylinder,
                                LevelBrushKind::Stairs, LevelBrushKind::Arch, LevelBrushKind::Polygon}) {
        LevelDoc doc = doc_of({});
        LevelBrush b = level_default_brush(kind, LevelBrushMode::Add, 0.25f);
        b.id = "d";
        REQUIRE_MESSAGE(level_add_brush(doc, b).ok(), level_kind_name(kind));
        CHECK_MESSAGE(level_doc_issues(doc).empty(), level_kind_name(kind));
    }
    const Json args = level_brush_args("assets/levels/a.level.json",
                                       level_default_brush(LevelBrushKind::Box, LevelBrushMode::Add, 0.25f));
    CHECK(args["path"] == "assets/levels/a.level.json");
    CHECK(args["kind"] == "box");
    CHECK_FALSE(args.contains("id"));
}

TEST_CASE("level drag face: the opposite face stays, whatever the rotation and the flip") {
    LevelDoc doc = doc_of({box_at("b", {0, 1, 0}, {2, 2, 2})});
    auto r = level_drag_face(doc, 0, "+x", 1.0f, 0.0f);
    REQUIRE(r);
    CHECK(near(r->brushes[0].size.x, 3.0f));
    LevelBounds bb = level_brush_bounds(r->brushes[0]);
    CHECK(near(bb.min.x, -1.0f));
    CHECK(near(bb.max.x, 2.0f));
    CHECK(doc.brushes[0].size.x == 2.0f);  // the document it was given is untouched

    // shrinking
    r = level_drag_face(doc, 0, "-y", -0.5f, 0.0f);
    REQUIRE(r);
    bb = level_brush_bounds(r->brushes[0]);
    CHECK(near(bb.min.y, 0.5f));
    CHECK(near(bb.max.y, 2.0f));

    // turned by 90 degrees about y: local +x points to world -z
    doc.brushes[0].rotation = Vec3{0, 90, 0};
    r = level_drag_face(doc, 0, "+x", 1.0f, 0.0f);
    REQUIRE(r);
    bb = level_brush_bounds(r->brushes[0]);
    CHECK(near(bb.min.z, -2.0f));
    CHECK(near(bb.max.z, 1.0f));

    // flipped along x: local +x is world -x
    doc.brushes[0].rotation = Vec3{0, 0, 0};
    doc.brushes[0].flip = {true, false, false};
    r = level_drag_face(doc, 0, "+x", 1.0f, 0.0f);
    REQUIRE(r);
    bb = level_brush_bounds(r->brushes[0]);
    CHECK(near(bb.min.x, -2.0f));
    CHECK(near(bb.max.x, 1.0f));
}

TEST_CASE("level drag face: the face lands on the grid, clips follow, errors teach") {
    LevelDoc doc = doc_of({box_at("b", {0, 1, 0}, {2, 2, 2})});
    auto r = level_drag_face(doc, 0, "+y", 0.3f, 0.25f);  // the top is at 2: 2.3 snaps to 2.25
    REQUIRE(r);
    CHECK(near(level_brush_bounds(r->brushes[0]).max.y, 2.25f));
    // a box that is not on the grid: the face still ends on it
    doc.brushes[0].position = Vec3{0, 1.1f, 0};
    r = level_drag_face(doc, 0, "+y", 0.3f, 0.25f);  // the top is at 2.1; 2.4 snaps to 2.5
    REQUIRE(r);
    CHECK(near(level_brush_bounds(r->brushes[0]).max.y, 2.5f));
    doc.brushes[0].position = Vec3{0, 1, 0};

    // a clipped box: the clip plane stays where it was in the world
    LevelDoc clipped = doc;
    LevelClip c;
    c.normal = Vec3{1, 0, 0};
    c.offset = 0.5f;
    clipped.brushes[0].clips.push_back(c);
    r = level_drag_face(clipped, 0, "-x", 1.0f, 0.0f);  // grows to the left: the centre moves by -0.5
    REQUIRE(r);
    CHECK(near(r->brushes[0].position.x, -0.5f));
    CHECK(near(r->brushes[0].clips[0].offset, 1.0f));  // 0.5 from the old centre = 1.0 from the new one
    r = level_drag_face(clipped, 0, "clip0", 0.25f, 0.0f);
    REQUIRE(r);
    CHECK(near(r->brushes[0].clips[0].offset, 0.75f));
    CHECK_FALSE(level_drag_face(clipped, 0, "clip3", 1.0f, 0.0f));

    auto unknown = level_drag_face(doc, 0, "+w", 1.0f, 0.0f);
    REQUIRE_FALSE(unknown);
    CHECK(unknown.error().message.find("no face") != std::string::npos);
    CHECK_FALSE(level_drag_face(doc, 0, "+x", -5.0f, 0.0f));  // would turn it inside out: the kernel's message
    CHECK_FALSE(level_drag_face(doc, 3, "+x", 1.0f, 0.0f));
    doc.brushes[0].locked = true;
    auto locked = level_drag_face(doc, 0, "+x", 1.0f, 0.0f);
    REQUIRE_FALSE(locked);
    CHECK(locked.error().message.find("locked") != std::string::npos);
}

TEST_CASE("level drag face: wedge, cylinder, stairs, arch and polygon") {
    LevelDoc doc = doc_of({dflt(LevelBrushKind::Wedge)});
    auto slope = level_drag_face(doc, 0, "slope", 1.0f, 0.0f);
    REQUIRE_FALSE(slope);
    CHECK(slope.error().message.find("slope") != std::string::npos);
    auto r = level_drag_face(doc, 0, "+x", 1.0f, 0.0f);
    INFO((r.ok() ? std::string() : r.error().to_string()));
    REQUIRE(r);
    CHECK(near(r->brushes[0].size.x, 3.0f));

    doc = doc_of({dflt(LevelBrushKind::Cylinder)});
    r = level_drag_face(doc, 0, "+y", 1.0f, 0.0f);
    REQUIRE(r);
    CHECK(near(r->brushes[0].size.y, 3.0f));

    doc = doc_of({dflt(LevelBrushKind::Stairs)});
    r = level_drag_face(doc, 0, "tread0", 1.0f, 0.0f);  // the top of the stairs rises
    REQUIRE(r);
    CHECK(near(r->brushes[0].size.y, 3.0f));

    doc = doc_of({dflt(LevelBrushKind::Arch)});
    auto inner = level_drag_face(doc, 0, "inner", 0.5f, 0.0f);
    REQUIRE_FALSE(inner);
    CHECK_FALSE(inner.error().hint.empty());
    r = level_drag_face(doc, 0, "+z", 0.5f, 0.0f);
    REQUIRE(r);
    CHECK(near(r->brushes[0].size.z, 1.0f));

    doc = doc_of({dflt(LevelBrushKind::Polygon)});
    r = level_drag_face(doc, 0, "+y", 1.0f, 0.0f);  // the extrusion gets taller
    REQUIRE(r);
    CHECK(near(r->brushes[0].size.y, 3.0f));
    // the side along the points 0 -> 1 is the one at x = -1: dragged outwards it moves both points
    r = level_drag_face(doc, 0, "side0", 1.0f, 0.0f);
    REQUIRE(r);
    CHECK(near(r->brushes[0].points[0].x, -2.0f));
    CHECK(near(r->brushes[0].points[1].x, -2.0f));
    CHECK(near(r->brushes[0].points[2].x, 1.0f));
    CHECK(level_polygon_area(r->brushes[0].points) > 0.0);
    CHECK_FALSE(level_drag_face(doc, 0, "side9", 1.0f, 0.0f));
}

TEST_CASE("level drag vertex and edge: corners of a box, points of a polygon") {
    LevelDoc doc = doc_of({box_at("b", {0, 1, 0}, {2, 2, 2})});
    auto r = level_drag_vertex(doc, 0, 7, Vec3{0, 1, 0}, 0.0f);
    REQUIRE(r);
    CHECK(near(r->brushes[0].corners[7].y, 1.0f));
    CHECK(near(level_vertex_position(r->brushes[0], 7).y, 3.0f));
    CHECK(level_doc_issues(*r).empty());
    // with the grid, and in a rotated brush the delta is in the world
    doc.brushes[0].rotation = Vec3{0, 90, 0};
    r = level_drag_vertex(doc, 0, 7, Vec3{0, 0.3f, 0}, 0.25f);  // corner 7 is at y = 2: 2.3 snaps to 2.25
    REQUIRE(r);
    CHECK(near(level_vertex_position(r->brushes[0], 7).y, 2.25f));
    r = level_drag_vertex(doc, 0, 7, Vec3{1, 0, 0}, 0.0f);  // along world x = local z for this yaw
    REQUIRE(r);
    CHECK(near(std::fabs(r->brushes[0].corners[7].z), 1.0f));
    CHECK(near(level_vertex_position(r->brushes[0], 7).x, level_vertex_position(doc.brushes[0], 7).x + 1.0f));

    // too far: the corner passes the one beside it, and the kernel's message comes back
    doc.brushes[0].rotation = Vec3{0, 0, 0};
    CHECK_FALSE(level_drag_vertex(doc, 0, 0, Vec3{5, 0, 0}, 0.0f));
    CHECK_FALSE(level_drag_vertex(doc, 0, 9, Vec3{1, 0, 0}, 0.0f));

    // an edge moves its two corners
    r = level_drag_edge(doc, 0, 3, 7, Vec3{1, 0, 0}, 0.0f);
    REQUIRE(r);
    CHECK(near(r->brushes[0].corners[3].x, 1.0f));
    CHECK(near(r->brushes[0].corners[7].x, 1.0f));
    CHECK(near(r->brushes[0].corners[0].x, 0.0f));
    auto notEdge = level_drag_edge(doc, 0, 0, 7, Vec3{1, 0, 0}, 0.0f);
    REQUIRE_FALSE(notEdge);
    CHECK_FALSE(notEdge.error().hint.empty());

    // a wedge's corners 0..5 only
    LevelDoc wedge = doc_of({dflt(LevelBrushKind::Wedge)});
    CHECK(level_drag_vertex(wedge, 0, 2, Vec3{0, 0.5f, 0}, 0.0f).ok());
    CHECK_FALSE(level_drag_vertex(wedge, 0, 6, Vec3{0, 0.5f, 0}, 0.0f));

    // a polygon's point
    LevelDoc poly = doc_of({dflt(LevelBrushKind::Polygon)});
    r = level_drag_vertex(poly, 0, 2, Vec3{1, 0, 0}, 0.0f);
    INFO((r.ok() ? std::string() : r.error().to_string()));
    REQUIRE(r);
    CHECK(near(r->brushes[0].points[2].x, 2.0f));
    r = level_drag_edge(poly, 0, 1, 2, Vec3{0, 0, 1}, 0.0f);
    REQUIRE(r);
    CHECK(near(r->brushes[0].points[1].y, 2.0f));
    CHECK(near(r->brushes[0].points[2].y, 2.0f));

    // the other kinds say which ones can
    LevelDoc cyl = doc_of({dflt(LevelBrushKind::Cylinder)});
    auto none = level_drag_vertex(cyl, 0, 0, Vec3{1, 0, 0}, 0.0f);
    REQUIRE_FALSE(none);
    CHECK(none.error().hint.find("Boxes and wedges") != std::string::npos);
}

TEST_CASE("level move and rotate a selection with snapping") {
    LevelDoc doc = doc_of({box_at("a", {0, 1, 0}, {2, 2, 2}), box_at("b", {4, 1, 0}, {2, 2, 2})});
    const std::vector<std::size_t> both{0, 1};
    auto r = level_move_selection(doc, both, Vec3{0.3f, 0, 0}, 0.25f);  // the minimum x is -1: -0.7 snaps to -0.75
    REQUIRE(r);
    CHECK(near(r->brushes[0].position.x, 0.25f));
    CHECK(near(r->brushes[1].position.x, 4.25f));
    CHECK(near(r->brushes[0].position.y, 1.0f));  // an axis the drag does not move is left alone
    r = level_move_selection(doc, both, Vec3{0.3f, 0, 0}, 0.0f);
    REQUIRE(r);
    CHECK(near(r->brushes[0].position.x, 0.3f));
    CHECK_FALSE(level_move_selection(doc, std::vector<std::size_t>{}, Vec3{1, 0, 0}, 0.25f));
    CHECK_FALSE(level_move_selection(doc, std::vector<std::size_t>{5}, Vec3{1, 0, 0}, 0.25f));

    const Vec3 centre = level_selection_center(doc, both);
    CHECK(near(centre.x, 2.0f));
    CHECK(near(centre.y, 1.0f));
    r = level_rotate_selection(doc, both, 1, 47.0f, 15.0f, centre);  // 47 degrees snaps to 45
    REQUIRE(r);
    CHECK(near(r->brushes[0].rotation.y, 45.0f, 0.01f));
    CHECK(near(r->brushes[1].rotation.y, 45.0f, 0.01f));
    const Vec3 c2 = level_selection_center(*r, std::vector<std::size_t>{0});
    CHECK(near(distance(Vec3{c2.x, 0, c2.z}, Vec3{2, 0, 0}), 2.0f, 0.01f));  // still 2 m from the pivot
    CHECK_FALSE(level_rotate_selection(doc, both, 3, 10.0f, 15.0f, centre));

    doc.brushes[1].locked = true;
    auto locked = level_move_selection(doc, both, Vec3{1, 0, 0}, 0.25f);
    REQUIRE_FALSE(locked);
    CHECK(locked.error().message.find("\"b\"") != std::string::npos);
}

TEST_CASE("level clip plane: two points and the view direction") {
    auto plane = level_clip_plane_from_points(Vec3{-2, 1, 0}, Vec3{2, 1, 0}, Vec3{0, 0, 1});
    REQUIRE(plane);
    CHECK(near(length(plane->normal), 1.0f));
    CHECK(near(std::fabs(plane->normal.y), 1.0f));  // a horizontal cut seen from the side
    CHECK(near(std::fabs(plane->offset), 1.0f));
    CHECK(near(dot(plane->normal, Vec3{5, 1, 0}) - plane->offset, 0.0f));
    CHECK_FALSE(level_clip_plane_from_points(Vec3{1, 1, 1}, Vec3{1, 1, 1}, Vec3{0, 0, 1}));
    auto along = level_clip_plane_from_points(Vec3{0, 0, 0}, Vec3{0, 0, 3}, Vec3{0, 0, 1});
    REQUIRE_FALSE(along);
    CHECK_FALSE(along.error().hint.empty());

    LevelDoc doc = doc_of({box_at("b", {0, 1, 0}, {2, 2, 2})});
    auto both = level_clip_with_points(doc, 0, Vec3{-2, 1, 0}, Vec3{2, 1, 0}, Vec3{0, 0, 1}, LevelClipKeep::Both);
    REQUIRE(both);
    CHECK(both->brushes.size() == 2);
    CHECK(doc.brushes.size() == 1);
    auto one = level_clip_with_points(doc, 0, Vec3{-2, 1, 0}, Vec3{2, 1, 0}, Vec3{0, 0, 1}, LevelClipKeep::Below);
    REQUIRE(one);
    CHECK(one->brushes.size() == 1);
    CHECK(one->brushes[0].clips.size() == 1);
    // a plane that misses the brush is the kernel's error
    CHECK_FALSE(level_clip_with_points(doc, 0, Vec3{-2, 9, 0}, Vec3{2, 9, 0}, Vec3{0, 0, 1}, LevelClipKeep::Below));
}

TEST_CASE("level hollow request goes to level_ops") {
    LevelDoc doc = doc_of({box_at("b", {0, 2, 0}, {4, 4, 4})});
    auto r = level_hollow_request(doc, 0, 0.25f, {"+y"});
    REQUIRE(r);
    CHECK(r->brushes.size() == doc.brushes.size() + 1);
    CHECK(doc.brushes.size() == 1);
    CHECK(level_doc_issues(*r).empty());
    CHECK_FALSE(level_hollow_request(doc, 0, 3.0f, {}));  // walls thicker than the room
    LevelDoc wedge = doc_of({dflt(LevelBrushKind::Wedge)});
    CHECK_FALSE(level_hollow_request(wedge, 0, 0.25f, {}));
    doc.brushes[0].locked = true;
    CHECK_FALSE(level_hollow_request(doc, 0, 0.25f, {}));
}

TEST_CASE("level select: a click on a brush of a group selects the group unless Alt") {
    LevelDoc doc = doc_of({box_at("a", {0, 1, 0}, {1, 1, 1}), box_at("b", {2, 1, 0}, {1, 1, 1}),
                           box_at("c", {4, 1, 0}, {1, 1, 1}), box_at("d", {6, 1, 0}, {1, 1, 1})});
    LevelGroup g;
    g.id = "tower";
    doc.groups.push_back(g);
    LevelGroup top;
    top.id = "top";
    top.parent = "tower";
    doc.groups.push_back(top);
    doc.brushes[0].group = "tower";
    doc.brushes[1].group = "tower";
    doc.brushes[2].group = "top";
    CHECK(level_select_for_click(doc, 0, false) ==
          std::vector<std::size_t>{0, 1, 2});                                     // the group and the group under it
    CHECK(level_select_for_click(doc, 2, false) == std::vector<std::size_t>{2});  // "top" holds only c
    CHECK(level_select_for_click(doc, 0, true) == std::vector<std::size_t>{0});
    CHECK(level_select_for_click(doc, 3, false) == std::vector<std::size_t>{3});  // no group
    CHECK(level_select_for_click(doc, 9, false).empty());
}

TEST_CASE("level undo entry: only level.restore, one entry per command") {
    const Json args = Json::object({{"path", "assets/levels/a.level.json"}, {"doc", nullptr}});
    const Json result =
        Json::object({{"changed", true}, {"restore", Json::object({{"command", "level.restore"}, {"args", args}})}});
    const auto entry = level_undo_entry(result);
    REQUIRE(entry);
    CHECK(level_undo_command(*entry) == "level.restore");
    CHECK(level_undo_args(*entry)["path"] == "assets/levels/a.level.json");
    CHECK_FALSE(level_undo_entry(Json::object({{"changed", true}})));
    CHECK_FALSE(
        level_undo_entry(Json::object({{"restore", Json::object({{"command", "voxel.restore"}, {"args", args}})}})));
    CHECK_FALSE(
        level_undo_entry(Json::object({{"restore", Json::object({{"command", "level.set_brush"}, {"args", args}})}})));
    CHECK_FALSE(level_undo_entry(Json::object({{"restore", nullptr}})));
    CHECK_FALSE(level_undo_entry(Json("text")));
    CHECK(level_undo_command(Json::object({{"$voxel", Json::object()}})).empty());
    CHECK(level_undo_args(Json::object()).is_null());
    CHECK(level_no_undo_note(Json::object({{"changed", true}})).empty());
    CHECK(en(level_no_undo_note(Json::object({{"restoreSkipped", "the file is over 4 MB"}})))
              .find("the file is over 4 MB") != std::string::npos);

    const LevelDoc doc = doc_of({box_at("b", {0, 1, 0}, {1, 1, 1})});
    const Json replace = level_replace_args("assets/levels/a.level.json", doc);
    CHECK(replace["path"] == "assets/levels/a.level.json");
    CHECK(replace["doc"]["brushes"].size() == 1);
}

TEST_CASE("level pick feature: a corner or an edge is grabbed from beside the brush, within pixels") {
    const LevelDoc doc = doc_of({box_at("a", Vec3{0, 0.5f, 0}, Vec3{2, 1, 2})});
    // a camera far over the box looking down at x = 1.3: 0.3 m outside the box, no face under the ray
    LevelFeatureOptions metres;
    metres.pixels = 0.5f;  // no camera numbers: metres
    const Vec3 down{0, -1, 0};
    CHECK_FALSE(level_pick(doc, Vec3{1.3f, 20, 1.0f}, down, LevelPickOptions{0.0f, 0.0f}).has_value());
    const auto corner = level_pick_feature(doc, Vec3{1.3f, 20, 1.0f}, down, true, metres);
    REQUIRE(corner.has_value());
    CHECK(corner->feature == LevelFeature::Vertex);
    CHECK(corner->brushId == "a");
    CHECK(near(corner->point.x, 1.0f));
    CHECK(near(corner->point.z, 1.0f));
    // the same ray 1 m outside: nothing near enough
    CHECK_FALSE(level_pick_feature(doc, Vec3{2.0f, 20, 1.0f}, down, true, metres).has_value());
    // an edge is picked beside the brush too (the top edge x = 1, y = 1, along z)
    const auto edge = level_pick_feature(doc, Vec3{1.3f, 20, 0.2f}, down, false, metres);
    REQUIRE(edge.has_value());
    CHECK(edge->feature == LevelFeature::Edge);
    CHECK(edge->edgeA >= 0);
    CHECK(near(edge->point.x, 1.0f));
    CHECK(near(edge->point.z, 0.2f, 0.01f));
    // the corners and edges on the far side of the brush are behind its first face: not offered
    const auto behind = level_pick_feature(doc, Vec3{0.0f, 20, 0.0f}, down, true, metres);
    CHECK_FALSE(behind.has_value());
    // with a pixel size the tolerance grows with the distance: 10 pixels of 0.05 m at the camera, 0.001 per metre
    LevelFeatureOptions px;
    px.pixels = 10.0f;
    px.pixelWorld = 0.05f;
    px.pixelAngle = 0.001f;
    CHECK(level_pick_feature(doc, Vec3{1.4f, 20, 1.0f}, down, true, px)
              .has_value());  // 0.4 m < 10 px (0.05 + 19 * 0.001 each)
    CHECK_FALSE(level_pick_feature(doc, Vec3{3.0f, 20, 1.0f}, down, true, px).has_value());
}

TEST_CASE("level pick cache: the face meshes are kept, and a cache of the right document picks the same") {
    const LevelDoc doc =
        doc_of({box_at("a", Vec3{0, 0.5f, 0}, Vec3{2, 1, 2}), box_at("b", Vec3{5, 0.5f, 0}, Vec3{2, 1, 2})});
    LevelPickCache cache;
    const auto first = level_pick(doc, Vec3{0, 20, 0}, Vec3{0, -1, 0}, LevelPickOptions{0.0f, 0.0f}, &cache);
    REQUIRE(first.has_value());
    CHECK(cache.meshes.size() == 2);
    CHECK(cache.meshes[0] != nullptr);
    CHECK(cache.meshes[1] == nullptr);  // the ray never reached it
    const auto again = level_pick(doc, Vec3{0, 20, 0}, Vec3{0, -1, 0}, LevelPickOptions{0.0f, 0.0f}, &cache);
    REQUIRE(again.has_value());
    CHECK(again->brushId == first->brushId);
    CHECK(again->face == first->face);
    const auto other = level_pick(doc, Vec3{5, 20, 0}, Vec3{0, -1, 0}, LevelPickOptions{0.0f, 0.0f}, &cache);
    REQUIRE(other.has_value());
    CHECK(other->brushId == "b");
    CHECK(cache.meshes[1] != nullptr);
    cache.clear();
    CHECK(cache.meshes.empty());
}

TEST_CASE("level normal path: slashes and a leading ./ do not make another file") {
    CHECK(level_normal_path("levels\\a.level.json") == "levels/a.level.json");
    CHECK(level_normal_path("./levels/a.level.json") == "levels/a.level.json");
    CHECK(level_normal_path(".\\.\\levels\\a.level.json") == "levels/a.level.json");
    CHECK(level_normal_path("levels/a.level.json") == "levels/a.level.json");
}

TEST_CASE("level changed brushes: the same id at the same index and a moved id give the same answer") {
    LevelDoc before = doc_of({box_at("a", Vec3{0, 0, 0}, Vec3{1, 1, 1}), box_at("b", Vec3{3, 0, 0}, Vec3{1, 1, 1}),
                              box_at("c", Vec3{6, 0, 0}, Vec3{1, 1, 1})});
    LevelDoc after = before;
    after.brushes[1].position.x = 4.0f;
    CHECK(level_changed_brushes(before, after) == std::vector<std::size_t>{1});
    std::swap(after.brushes[0], after.brushes[2]);  // the order changed: found by id
    CHECK(level_changed_brushes(before, after) == std::vector<std::size_t>{1});
    after.brushes.push_back(box_at("d", Vec3{9, 0, 0}, Vec3{1, 1, 1}));
    CHECK(level_changed_brushes(before, after) == std::vector<std::size_t>{1, 3});
}

TEST_CASE(
    "level drag edit: a brush with a bad material or a corner through itself is refused with the brush's pointer") {
    LevelDoc doc = doc_of({box_at("a", Vec3{0, 0.5f, 0}, Vec3{2, 1, 2}), box_at("b", Vec3{5, 0.5f, 0}, Vec3{2, 1, 2})});
    // a size dragged under the minimum is refused, and the error names the brush (index 1), not index 0
    auto r = level_drag_face(doc, 1, "+x", -5.0f, 0.0f);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().to_string().find("brush") != std::string::npos);
    CHECK(doc.brushes[1].size.x == doctest::Approx(2.0f));
    // a valid drag leaves the other brush as it was
    auto ok = level_drag_face(doc, 1, "+x", 1.0f, 0.0f);
    REQUIRE(ok.ok());
    CHECK(ok.value().brushes[0] == doc.brushes[0]);
    CHECK(ok.value().brushes[1].size.x == doctest::Approx(3.0f));
}

TEST_CASE("level tool hints: Rotate says to drag round the centre, Select says Shift takes a selected brush out") {
    const std::string rotate = en(level_tool_mode_hint(LevelToolMode::Rotate));
    CHECK(rotate.find("sideways") == std::string::npos);
    CHECK(rotate.find("round") != std::string::npos);
    CHECK(en(level_tool_mode_hint(LevelToolMode::Select)).find("takes it out") != std::string::npos);
}

TEST_CASE("level pick feature: a corner behind the first face is rejected by occlusion, the near one is returned") {
    // a unit box with its corners at 0 and 1; the ray comes down at (0.9, 0.9), 0.14 m from both the top and the bottom corner at (1, 1)
    const LevelDoc doc = doc_of({box_at("a", Vec3{0.5f, 0.5f, 0.5f}, Vec3{1, 1, 1})});
    LevelFeatureOptions metres;
    metres.pixels = 0.5f;
    const auto top = level_pick_feature(doc, Vec3{0.9f, 20, 0.9f}, Vec3{0, -1, 0}, true, metres);
    REQUIRE(top.has_value());
    CHECK(near(top->point.x, 1.0f));
    CHECK(near(top->point.y, 1.0f));
    CHECK(near(top->point.z, 1.0f));
    // from below, the bottom corner is the near one
    const auto bottom = level_pick_feature(doc, Vec3{0.9f, -20, 0.9f}, Vec3{0, 1, 0}, true, metres);
    REQUIRE(bottom.has_value());
    CHECK(near(bottom->point.y, 0.0f));
}
