// M113.1c: the edit operations of a level document (level_ops.h): brushes, move, clip, hollow, mirror, array, groups and materials.
// Every result is checked to be a valid document that survives a write and a read unchanged.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <string>
#include <vector>

#include "fa/scene/level_brush.h"
#include "fa/scene/level_doc.h"
#include "fa/scene/level_ops.h"

using namespace fa;

namespace {

LevelBrush box(const std::string& id, Vec3 position, Vec3 size) {
    LevelBrush b;
    b.id = id;
    b.position = position;
    b.size = size;
    return b;
}

LevelDoc room_doc() {
    LevelDoc doc = make_level_doc();
    REQUIRE(level_add_brush(doc, box("a", {0, 1, 0}, {4, 2, 4})));
    REQUIRE(level_add_brush(doc, box("b", {10, 1, 0}, {2, 2, 2})));
    return doc;
}

void check_round_trip(const LevelDoc& doc) {
    CHECK(level_doc_issues(doc).empty());
    auto parsed = parse_level_doc(level_doc_to_json(doc), "t.level.json");
    REQUIRE(parsed);
    CHECK(*parsed == doc);
}

bool near(float a, float b, float eps = 1e-3f) { return std::fabs(a - b) <= eps; }

}  // namespace

TEST_CASE("level ops: add, replace and remove brushes") {
    LevelDoc doc = make_level_doc();
    auto first = level_add_brush(doc, box("", {0.123456f, 0, 0}, {1, 1, 1}));
    REQUIRE(first);
    CHECK(*first == 0);
    CHECK(doc.brushes[0].id == "b1");
    CHECK(doc.brushes[0].position.x == doctest::Approx(0.1235f));  // kept to 4 decimals
    auto second = level_add_brush(doc, box("x", {1, 0, 0}, {1, 1, 1}), 0);
    REQUIRE(second);
    CHECK(doc.brushes[0].id == "x");
    // a duplicate id is refused and the document is unchanged
    const LevelDoc before = doc;
    auto dup = level_add_brush(doc, box("x", {2, 0, 0}, {1, 1, 1}));
    REQUIRE_FALSE(dup);
    CHECK(dup.error().message.find("/brushes/") != std::string::npos);
    CHECK(doc == before);
    // a size outside the rules is refused with its pointer
    auto huge = level_add_brush(doc, box("h", {0, 0, 0}, {20000, 1, 1}));
    REQUIRE_FALSE(huge);
    CHECK(huge.error().message.find("/size/0") != std::string::npos);
    CHECK(doc == before);
    LevelBrush replaced = box("x", {5, 0, 0}, {3, 1, 1});
    REQUIRE(level_replace_brush(doc, 0, replaced));
    CHECK(doc.brushes[0].size.x == 3.0f);
    const std::size_t gone[] = {0, 1};
    REQUIRE(level_remove_brushes(doc, gone));
    CHECK(doc.brushes.empty());
    check_round_trip(doc);
}

TEST_CASE("level ops: select by ids and group, with did you mean") {
    LevelDoc doc = room_doc();
    LevelGroupEdit g;
    g.id = "outer";
    const std::size_t one[] = {1};
    REQUIRE(level_edit_group(doc, g, one));
    LevelGroupEdit inner;
    inner.id = "inner";
    inner.parent = std::string("outer");
    const std::size_t zero[] = {0};
    REQUIRE(level_edit_group(doc, inner, zero));
    auto byGroup = level_select_brushes(doc, {}, "outer");
    REQUIRE(byGroup);
    CHECK(*byGroup == std::vector<std::size_t>{0, 1});  // the child group is included
    const std::string ids[] = {"zz"};
    auto bad = level_select_brushes(doc, ids);
    REQUIRE_FALSE(bad);
    CHECK(bad.error().message.find("/ids/0") != std::string::npos);
    const std::string typo[] = {"c"};
    CHECK(level_select_brushes(doc, typo).error().hint.find("Did you mean") != std::string::npos);
    auto noGroup = level_select_brushes(doc, {}, "outr");
    REQUIRE_FALSE(noGroup);
    CHECK(noGroup.error().hint.find("outer") != std::string::npos);
}

TEST_CASE("level ops: move rotates around a pivot and composes the brush's own rotation") {
    LevelDoc doc = room_doc();
    const std::size_t one[] = {1};
    LevelTransform t;
    t.rotate = {0, 90, 0};
    t.pivot = {0, 0, 0};
    REQUIRE(level_transform_brushes(doc, one, t));
    // Ry(90) turns +x to -z
    CHECK(near(doc.brushes[1].position.x, 0.0f));
    CHECK(near(doc.brushes[1].position.z, -10.0f));
    CHECK(near(doc.brushes[1].position.y, 1.0f));
    CHECK(near(doc.brushes[1].rotation.y, 90.0f));
    // turning back restores it
    t.rotate = {0, -90, 0};
    REQUIRE(level_transform_brushes(doc, one, t));
    CHECK(near(doc.brushes[1].position.x, 10.0f));
    CHECK(near(doc.brushes[1].position.z, 0.0f));
    CHECK(near(doc.brushes[1].rotation.y, 0.0f));
    LevelTransform move;
    move.translate = {1, 2, 3};
    REQUIRE(level_transform_brushes(doc, one, move));
    CHECK(near(doc.brushes[1].position.x, 11.0f));
    CHECK(near(doc.brushes[1].position.y, 3.0f));
    CHECK(near(doc.brushes[1].position.z, 3.0f));
    check_round_trip(doc);
}

TEST_CASE("level ops: scale is uniform, or per axis only on an axis-aligned brush") {
    LevelDoc doc = room_doc();
    const std::size_t zero[] = {0};
    LevelTransform t;
    t.scale = {2, 2, 2};
    REQUIRE(level_transform_brushes(doc, zero, t));
    CHECK(near(doc.brushes[0].size.x, 8.0f));
    CHECK(near(doc.brushes[0].position.y, 2.0f));
    LevelTransform stretch;
    stretch.scale = {1, 3, 1};
    REQUIRE(level_transform_brushes(doc, zero, stretch));
    CHECK(near(doc.brushes[0].size.y, 12.0f));
    // a turned brush would shear
    LevelTransform turn;
    turn.rotate = {0, 30, 0};
    REQUIRE(level_transform_brushes(doc, zero, turn));
    const LevelDoc before = doc;
    auto sheared = level_transform_brushes(doc, zero, stretch);
    REQUIRE_FALSE(sheared);
    CHECK(sheared.error().message.find("/scale") != std::string::npos);
    CHECK(doc == before);
    LevelTransform negative;
    negative.scale = {-1, 1, 1};
    CHECK_FALSE(level_transform_brushes(doc, zero, negative));
    // a quarter turn swaps the local axes
    LevelDoc d2 = room_doc();
    d2.brushes[0].size = {4, 2, 6};
    d2.brushes[0].rotation = {0, 90, 0};
    LevelTransform along;
    along.scale = {2, 1, 1};  // the world x is the brush's local z
    REQUIRE(level_transform_brushes(d2, zero, along));
    CHECK(near(d2.brushes[0].size.z, 12.0f));
    CHECK(near(d2.brushes[0].size.x, 4.0f));
}

TEST_CASE("level ops: clip keeps a side, both halves, and refuses a plane that misses") {
    LevelDoc doc = room_doc();
    // a horizontal cut at y = 1 through the box a (y 0..2): keep the part below
    auto below = level_clip_brush(doc, 0, {0, 1, 0}, 1.0f, LevelClipKeep::Below);
    REQUIRE(below);
    REQUIRE(doc.brushes[0].clips.size() == 1);
    CHECK(near(doc.brushes[0].clips[0].normal.y, 1.0f));
    CHECK(near(doc.brushes[0].clips[0].offset, 0.0f));  // the local frame has the box centre at y = 1
    check_round_trip(doc);
    // keep above: the plane is turned round
    LevelDoc up = room_doc();
    REQUIRE(level_clip_brush(up, 0, {0, 1, 0}, 1.0f, LevelClipKeep::Above));
    CHECK(near(up.brushes[0].clips[0].normal.y, -1.0f));
    // both halves
    LevelDoc both = room_doc();
    auto halves = level_clip_brush(both, 0, {1, 0, 0}, 1.0f, LevelClipKeep::Both);
    REQUIRE(halves);
    CHECK(*halves == std::vector<std::size_t>{0, 1});
    CHECK(both.brushes.size() == 3);
    CHECK(both.brushes[1].clips[0].normal.x == doctest::Approx(-1.0f));
    CHECK(both.brushes[1].id != both.brushes[0].id);
    check_round_trip(both);
    // a plane beyond the brush, or under all of it
    LevelDoc miss = room_doc();
    auto beyond = level_clip_brush(miss, 0, {0, 1, 0}, 5.0f, LevelClipKeep::Below);
    REQUIRE_FALSE(beyond);
    CHECK(beyond.error().message.find("/offset") != std::string::npos);
    auto all = level_clip_brush(miss, 0, {0, 1, 0}, -3.0f, LevelClipKeep::Below);
    REQUIRE_FALSE(all);
    CHECK_FALSE(level_clip_brush(miss, 0, {0, 0, 0}, 0.0f, LevelClipKeep::Below));
    // a turned brush: the plane is expressed in its local frame
    LevelDoc turned = make_level_doc();
    LevelBrush t = box("t", {0, 0, 0}, {2, 2, 2});
    t.rotation = {0, 90, 0};
    REQUIRE(level_add_brush(turned, t));
    REQUIRE(level_clip_brush(turned, 0, {1, 0, 0}, 0.5f, LevelClipKeep::Below));
    // the world x is the local -z... (Ry(90) maps local z to world x), so the local normal is along z
    CHECK(near(std::fabs(turned.brushes[0].clips[0].normal.z), 1.0f));
}

TEST_CASE("level ops: the ninth clip plane is refused") {
    LevelDoc doc = make_level_doc();
    REQUIRE(level_add_brush(doc, box("a", {0, 0, 0}, {20, 20, 20})));
    for (int i = 0; i < kLevelMaxClips; ++i)
        REQUIRE(level_clip_brush(doc, 0, {0, 1, 0}, 9.0f - float(i), LevelClipKeep::Below));
    auto more = level_clip_brush(doc, 0, {0, 1, 0}, 0.0f, LevelClipKeep::Below);
    REQUIRE_FALSE(more);
    CHECK(more.error().message.find("clip planes") != std::string::npos);
}

TEST_CASE("level ops: a clip is measured against the shape of a round brush, not its bounds") {
    LevelDoc doc = make_level_doc();
    LevelBrush round = box("c", {0, 0, 0}, {4, 4, 4});
    round.kind = LevelBrushKind::Cylinder;
    round.sides = 16;
    REQUIRE(level_add_brush(doc, round));
    // The plane x + z = 3 cuts the corner of the 4 x 4 bounds (their far corner is at 4) but never touches the cylinder (radius 2,
    // so it reaches 2 * sqrt(2) = 2.83 along that diagonal): the clip would cut nothing and use up one of the eight.
    const LevelDoc before = doc;
    auto useless = level_clip_brush(doc, 0, {1, 0, 1}, 3.0f, LevelClipKeep::Below);
    REQUIRE_FALSE(useless);
    CHECK(useless.error().message.find("/offset") != std::string::npos);
    CHECK(doc == before);
    // A plane that really cuts it works.
    REQUIRE(level_clip_brush(doc, 0, {1, 0, 1}, 2.0f, LevelClipKeep::Below));
    CHECK(doc.brushes[0].clips.size() == 1);
}

TEST_CASE("level ops: hollow keeps the clip planes of a box, moved in by the wall") {
    LevelDoc doc = room_doc();
    REQUIRE(level_clip_brush(doc, 0, {1, 0, 0}, 1.0f, LevelClipKeep::Below));  // x <= 1
    LevelHollowOptions opt;
    opt.thickness = 0.5f;
    REQUIRE(level_hollow_brush(doc, 0, opt));
    const LevelBrush& in = doc.brushes[1];
    REQUIRE(in.clips.size() == 1);
    CHECK(near(in.clips[0].normal.x, 1.0f));
    CHECK(near(in.clips[0].offset, 0.5f));  // x <= 0.5: the wall is 0.5 inside the cut face
    check_round_trip(doc);
    auto mesh = brush_mesh(doc, 1);
    REQUIRE(mesh.ok());
    float hiX = -1e9f;
    for (const Vec3& p : mesh->positions) hiX = std::max(hiX, p.x);
    CHECK(near(hiX, 0.5f));
    // With the +x side open the inner brush is not centred on the outer one: its plane is moved by that shift too, and still
    // lands 0.5 inside the cut face.
    LevelDoc openDoc = room_doc();
    REQUIRE(level_clip_brush(openDoc, 0, {1, 0, 0}, 1.0f, LevelClipKeep::Below));
    opt.open = {"+x"};
    REQUIRE(level_hollow_brush(openDoc, 0, opt));
    auto openMesh = brush_mesh(openDoc, 1);
    REQUIRE(openMesh.ok());
    hiX = -1e9f;
    for (const Vec3& p : openMesh->positions) hiX = std::max(hiX, p.x);
    CHECK(near(hiX, 0.5f));
    // A wall that eats the whole inside of the cut brush is an error that says so, and changes nothing.
    LevelDoc thin = room_doc();
    REQUIRE(level_clip_brush(thin, 0, {1, 0, 0}, -1.4f,
                             LevelClipKeep::Below));  // x <= -1.4: a 0.6 m slab left of the -2 face
    const LevelDoc beforeThin = thin;
    opt.open.clear();
    opt.thickness = 0.45f;
    CHECK_FALSE(level_hollow_brush(thin, 0, opt));
    CHECK(thin == beforeThin);
}

TEST_CASE("level ops: hollow adds one subtract brush inside, with open sides") {
    LevelDoc doc = room_doc();
    LevelHollowOptions opt;
    opt.thickness = 0.5f;
    auto inner = level_hollow_brush(doc, 0, opt);
    REQUIRE(inner);
    CHECK(*inner == 1);
    CHECK(doc.brushes.size() == 3);
    const LevelBrush& in = doc.brushes[1];
    CHECK(in.mode == LevelBrushMode::Subtract);
    CHECK(near(in.size.x, 3.0f));
    CHECK(near(in.size.y, 1.0f));
    CHECK(near(in.size.z, 3.0f));
    CHECK(near(in.position.y, 1.0f));
    CHECK(doc.brushes[2].id == "b");  // the rest keeps its order
    check_round_trip(doc);
    // the roof open: the inner solid reaches the top
    LevelDoc roofless = room_doc();
    opt.open = {"+y"};
    REQUIRE(level_hollow_brush(roofless, 0, opt));
    CHECK(near(roofless.brushes[1].size.y, 1.5f));
    CHECK(near(roofless.brushes[1].position.y, 1.25f));
    check_round_trip(roofless);
    // a wall that leaves nothing, an unknown side, a kind that cannot be hollowed
    LevelDoc thin = room_doc();
    opt.open.clear();
    opt.thickness = 1.0f;
    auto tooThick = level_hollow_brush(thin, 0, opt);
    REQUIRE_FALSE(tooThick);
    CHECK(tooThick.error().message.find("/thickness") != std::string::npos);
    opt.thickness = 0.25f;
    opt.open = {"up"};
    auto bad = level_hollow_brush(thin, 0, opt);
    REQUIRE_FALSE(bad);
    CHECK(bad.error().message.find("/open/0") != std::string::npos);
    LevelBrush wedge = box("w", {0, 0, 5}, {2, 2, 2});
    wedge.kind = LevelBrushKind::Wedge;
    REQUIRE(level_add_brush(thin, wedge));
    opt.open.clear();
    auto notBox = level_hollow_brush(thin, 2, opt);
    REQUIRE_FALSE(notBox);
    CHECK(notBox.error().message.find("wedge") != std::string::npos);
}

TEST_CASE("level ops: mirror flips an axis and copies keep the original") {
    LevelDoc doc = room_doc();
    doc.brushes[1].rotation = {0, 30, 0};
    const std::size_t one[] = {1};
    auto copies = level_mirror_brushes(doc, one, 0, 0.0f, true);
    REQUIRE(copies);
    REQUIRE(doc.brushes.size() == 3);
    const LevelBrush& m = doc.brushes[2];
    CHECK(near(m.position.x, -10.0f));
    CHECK(m.flip[0]);
    CHECK(near(m.rotation.y, -30.0f));
    CHECK(m.id != "b");
    // mirroring twice gives the original back
    auto back = level_mirrored_brush(m, 0, 0.0f);
    REQUIRE(back);
    CHECK(near(back->position.x, 10.0f));
    CHECK(near(back->rotation.y, 30.0f));
    CHECK_FALSE(back->flip[0]);
    // in place across z = 2
    LevelDoc inPlace = room_doc();
    const std::size_t zero[] = {0};
    REQUIRE(level_mirror_brushes(inPlace, zero, 2, 2.0f, false));
    CHECK(inPlace.brushes.size() == 2);
    CHECK(near(inPlace.brushes[0].position.z, 4.0f));
    CHECK(inPlace.brushes[0].flip[2]);
    CHECK_FALSE(level_mirror_brushes(inPlace, zero, 3, 0.0f, true));
    check_round_trip(doc);
    check_round_trip(inPlace);
}

TEST_CASE("level ops: mirror of a pitched brush keeps the shape in the world") {
    // A wedge pitched 20 degrees, mirrored across y: its world matrix is the reflection of the original.
    LevelDoc doc = make_level_doc();
    LevelBrush w = box("w", {1, 2, 3}, {2, 1, 4});
    w.rotation = {20, 40, 10};
    REQUIRE(level_add_brush(doc, w));
    auto m = level_mirrored_brush(doc.brushes[0], 1, 0.0f);
    REQUIRE(m);
    const Mat4 a = level_brush_matrix(doc.brushes[0]);
    const Mat4 b = level_brush_matrix(*m);
    const Vec3 samples[] = {{1, 0, 0}, {0, 1, 0}, {0.3f, -0.2f, 0.7f}};
    for (const Vec3& p : samples) {
        const Vec3 pa = a.transform_point(p);
        const Vec3 pb = b.transform_point(p);
        CHECK(near(pa.x, pb.x, 2e-3f));
        CHECK(near(-pa.y, pb.y, 2e-3f));
        CHECK(near(pa.z, pb.z, 2e-3f));
    }
}

TEST_CASE("level ops: array repeats with a step and puts the copies in a group") {
    LevelDoc doc = room_doc();
    const std::size_t zero[] = {0};
    LevelTransform step;
    step.translate = {0, 0, 5};
    auto copies = level_array_brushes(doc, zero, 3, step, "row");
    REQUIRE(copies);
    CHECK(copies->size() == 3);
    CHECK(doc.brushes.size() == 5);
    CHECK(near(doc.brushes[4].position.z, 15.0f));
    CHECK(doc.brushes[4].group == "row");
    CHECK(doc.groups.size() == 1);
    CHECK(doc.brushes[0].group.empty());
    check_round_trip(doc);
    // a ring: 4 copies, 90 degrees each, around the origin
    LevelDoc ring = room_doc();
    const std::size_t one[] = {1};
    LevelTransform turn;
    turn.rotate = {0, 90, 0};
    REQUIRE(level_array_brushes(ring, one, 3, turn));
    CHECK(near(ring.brushes[3].position.x, -10.0f));  // the second copy: 180 degrees
    CHECK(near(std::fabs(ring.brushes[3].rotation.y), 180.0f));
    // limits
    CHECK_FALSE(level_array_brushes(ring, one, 0, step));
    auto many = level_array_brushes(ring, one, kLevelMaxArrayCount + 1, step);
    REQUIRE_FALSE(many);
    CHECK(many.error().message.find("/count") != std::string::npos);
    LevelTransform two;
    two.rotate = {10, 10, 0};
    CHECK_FALSE(level_array_brushes(ring, one, 2, two));
}

TEST_CASE("level ops: the array stops at the brush limit before it allocates") {
    LevelDoc doc = make_level_doc();
    REQUIRE(level_add_brush(doc, box("a", {0, 0, 0}, {1, 1, 1})));
    const std::size_t zero[] = {0};
    LevelTransform step;
    step.translate = {1, 0, 0};
    for (int i = 0; i < 31; ++i) REQUIRE(level_array_brushes(doc, zero, kLevelMaxArrayCount, step));
    CHECK(doc.brushes.size() == std::size_t(1 + 31 * kLevelMaxArrayCount));
    const std::size_t before = doc.brushes.size();
    auto over = level_array_brushes(doc, zero, kLevelMaxArrayCount, step);
    REQUIRE_FALSE(over);
    CHECK(over.error().message.find("/brushes") != std::string::npos);
    CHECK(doc.brushes.size() == before);
}

TEST_CASE("level ops: groups are made, updated, assigned and dissolved") {
    LevelDoc doc = room_doc();
    LevelGroupEdit e;
    e.id = "rooms";
    e.name = std::string("Rooms");
    const std::size_t both[] = {0, 1};
    auto created = level_edit_group(doc, e, both);
    REQUIRE(created);
    CHECK(*created);
    CHECK(doc.brushes[0].group == "rooms");
    LevelGroupEdit child;
    child.id = "inner";
    child.parent = std::string("rooms");
    child.locked = true;
    const std::size_t one[] = {1};
    REQUIRE(level_edit_group(doc, child, one));
    CHECK(doc.brushes[1].group == "inner");
    // a parent that does not exist, or one that comes later
    LevelGroupEdit orphan;
    orphan.id = "x";
    orphan.parent = std::string("roms");
    auto bad = level_edit_group(doc, orphan);
    REQUIRE_FALSE(bad);
    CHECK(bad.error().message.find("/parent") != std::string::npos);
    CHECK(bad.error().hint.find("rooms") != std::string::npos);
    CHECK(doc.groups.size() == 2);
    LevelGroupEdit loop;
    loop.id = "rooms";
    loop.parent = std::string("inner");
    CHECK_FALSE(level_edit_group(doc, loop));
    // dissolve the parent: the child group and the brush move up
    REQUIRE(level_ungroup(doc, "rooms"));
    CHECK(doc.groups.size() == 1);
    CHECK(doc.groups[0].parent.empty());
    CHECK(doc.brushes[0].group.empty());
    CHECK(doc.brushes[1].group == "inner");
    auto missing = level_ungroup(doc, "nope");
    REQUIRE_FALSE(missing);
    check_round_trip(doc);
}

TEST_CASE("level ops: the group moves as one around its pivot") {
    LevelDoc doc = room_doc();
    LevelGroupEdit e;
    e.id = "all";
    const std::size_t both[] = {0, 1};
    REQUIRE(level_edit_group(doc, e, both));
    auto picked = level_select_brushes(doc, {}, "all");
    REQUIRE(picked);
    LevelTransform t;
    t.rotate = {0, 180, 0};
    t.pivot = {5, 0, 0};
    REQUIRE(level_transform_brushes(doc, *picked, t));
    CHECK(near(doc.brushes[0].position.x, 10.0f));
    CHECK(near(doc.brushes[1].position.x, 0.0f));
    CHECK(near(std::fabs(doc.brushes[0].rotation.y), 180.0f));
}

TEST_CASE("level ops: face materials, whole-brush material, and slot edits") {
    LevelDoc doc = room_doc();
    LevelMaterial brick;
    brick.name = "brick";
    brick.color = {200, 60, 40, 255};
    REQUIRE(level_set_material_slot(doc, brick));
    REQUIRE(doc.materials.size() == 2);
    const std::string top[] = {"+y"};
    REQUIRE(level_assign_face_material(doc, 0, top, "brick"));
    CHECK(level_face_material(doc.brushes[0], "+y") == "brick");
    CHECK(level_face_material(doc.brushes[0], "-y") == "default");
    REQUIRE(level_assign_face_material(doc, 1, {}, "brick"));
    CHECK(doc.brushes[1].material == "brick");
    // wildcards, and an unknown face or slot with a suggestion
    LevelBrush cyl = box("c", {0, 0, 8}, {2, 2, 2});
    cyl.kind = LevelBrushKind::Cylinder;
    REQUIRE(level_add_brush(doc, cyl));
    const std::string sides[] = {"side"};
    REQUIRE(level_assign_face_material(doc, 2, sides, "brick"));
    const std::string typo[] = {"+yy"};
    auto badFace = level_assign_face_material(doc, 0, typo, "brick");
    REQUIRE_FALSE(badFace);
    CHECK(badFace.error().message.find("/faces/0") != std::string::npos);
    auto badSlot = level_assign_face_material(doc, 0, top, "brik");
    REQUIRE_FALSE(badSlot);
    CHECK(badSlot.error().hint.find("brick") != std::string::npos);
    // an empty slot clears a face entry
    REQUIRE(level_assign_face_material(doc, 0, top, ""));
    CHECK(level_face_material(doc.brushes[0], "+y") == "default");
    check_round_trip(doc);
    // replacing a slot in place keeps the table order
    brick.roughness = 0.1f;
    REQUIRE(level_set_material_slot(doc, brick));
    CHECK(doc.materials.size() == 2);
    CHECK(near(doc.materials[1].roughness, 0.1f));
    // rename updates the uses
    REQUIRE(level_rename_material_slot(doc, "brick", "wall"));
    CHECK(doc.brushes[1].material == "wall");
    CHECK(level_face_material(doc.brushes[2], "side0") == "wall");
    CHECK_FALSE(level_rename_material_slot(doc, "default", "x"));
    CHECK_FALSE(level_rename_material_slot(doc, "wall", "default"));
    // a slot in use cannot be removed unless something takes its place
    auto inUse = level_remove_material_slot(doc, "wall");
    REQUIRE_FALSE(inUse);
    CHECK(inUse.error().message.find("b") != std::string::npos);
    CHECK(inUse.error().hint.find("replaceWith") != std::string::npos);
    CHECK_FALSE(level_remove_material_slot(doc, "default", "wall"));
    REQUIRE(level_remove_material_slot(doc, "wall", "default"));
    CHECK(doc.materials.size() == 1);
    CHECK(doc.brushes[1].material == "default");
    check_round_trip(doc);
}
