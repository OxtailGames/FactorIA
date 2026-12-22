// Leaks, slivers and reach of a level (level_check.h). Geometry is compared with tolerances.
#include <doctest.h>

#include <string>
#include <vector>

#include "fa/scene/level_check.h"

using namespace fa;

namespace {

LevelBrush brush(const char* id, LevelBrushKind kind, Vec3 pos, Vec3 size, LevelBrushMode mode = LevelBrushMode::Add) {
    LevelBrush b;
    b.id = id;
    b.kind = kind;
    b.mode = mode;
    b.position = pos;
    b.size = size;
    return b;
}
LevelBrush box(const char* id, Vec3 pos, Vec3 size, LevelBrushMode mode = LevelBrushMode::Add) {
    return brush(id, LevelBrushKind::Box, pos, size, mode);
}

LevelCheckReport run(const LevelDoc& d, const LevelCheckOptions& o) {
    auto r = level_check(d, o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return std::move(*r);
}

std::size_t count(const LevelCheckReport& r, LevelCheckKind k) {
    std::size_t n = 0;
    for (const LevelFinding& f : r.findings) n += f.kind == k ? 1 : 0;
    return n;
}
const LevelFinding* first(const LevelCheckReport& r, LevelCheckKind k) {
    for (const LevelFinding& f : r.findings)
        if (f.kind == k) return &f;
    return nullptr;
}

LevelCheckOptions only(bool leaks, bool slivers, bool reach) {
    LevelCheckOptions o;
    o.leaks = leaks;
    o.slivers = slivers;
    o.reach_ = reach;
    return o;
}

// A 10 x 4 x 10 block with an 8 x 3 x 8 room cut out of it (0.5 m floor and ceiling, 1 m walls).
LevelDoc room_doc() {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("block", {0, 0, 0}, {10, 4, 10}));
    d.brushes.push_back(box("room", {0, 0, 0}, {8, 3, 8}, LevelBrushMode::Subtract));
    return d;
}

// A small closed room: 2 x 2 x 2 inside a 4 x 2.6 x 4 block, floor top at y = 0.
LevelDoc small_room() {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("block", {0, 1, 0}, {4, 2.6f, 4}));
    d.brushes.push_back(box("room", {0, 1, 0}, {2, 2, 2}, LevelBrushMode::Subtract));
    return d;
}

LevelCheckOptions fine_leak_options() {
    LevelCheckOptions o = only(true, false, false);
    o.radius = 0.2f;
    o.voxelSize = 0.03f;
    return o;
}

// Two floors halves split by a wall at x = 0 with a doorway `doorHeight` high, 2 m wide.
LevelDoc wall_doc(float doorHeight) {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("wall", {0, 1.45f, 0}, {0.4f, 3.1f, 6}));
    d.brushes.push_back(
        box("door", {0, -0.1f + (doorHeight + 0.1f) * 0.5f, 0}, {1, doorHeight + 0.1f, 2}, LevelBrushMode::Subtract));
    d.brushes.push_back(box("floor", {0, -0.2f, 0}, {12, 0.4f, 6}));
    return d;
}

}  // namespace

TEST_CASE("level check: a closed room has no leak") {
    const LevelCheckReport r = run(room_doc(), only(true, false, false));
    CHECK(count(r, LevelCheckKind::Leak) == 0);
    CHECK(r.errors == 0);
    CHECK(r.voxelSize == doctest::Approx(0.2f));
}

TEST_CASE("level check: a 5 cm gap in a wall is a leak, located at the wall") {
    LevelDoc d = small_room();
    d.brushes.push_back(box("slot", {1.5f, 1, 0}, {1.3f, 1, 0.05f}, LevelBrushMode::Subtract));
    const LevelCheckReport r = run(d, fine_leak_options());
    REQUIRE(count(r, LevelCheckKind::Leak) == 1);
    const LevelFinding* f = first(r, LevelCheckKind::Leak);
    CHECK(f->severity == "error");
    CHECK(f->position.x > 0.9f);
    CHECK(f->position.x < 2.1f);
    CHECK(std::abs(f->position.z) < 0.1f);
    CHECK(f->position.y > 0.4f);
    CHECK(f->position.y < 1.6f);
    CHECK_FALSE(f->brushes.empty());
    CHECK_FALSE(f->hint.empty());
    CHECK(f->message.find("Leak") != std::string::npos);
    CHECK(f->message.find("measured on the grid") != std::string::npos);
    CHECK(r.errors == 1);
    // the same room without the slot is sealed
    CHECK(count(run(small_room(), fine_leak_options()), LevelCheckKind::Leak) == 0);
}

TEST_CASE("level check: a room with a doorway to a roofless courtyard is not a leak") {
    LevelDoc d = room_doc();
    d.brushes.push_back(box("door", {4.5f, -0.6f, 0}, {2, 1.8f, 1.5f}, LevelBrushMode::Subtract));
    const LevelCheckReport r = run(d, only(true, false, false));
    CHECK(count(r, LevelCheckKind::Leak) == 0);
}

TEST_CASE("level check: a 1 cm wall is a sliver") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("floor", {0, -0.25f, 0}, {6, 0.5f, 6}));
    d.brushes.push_back(box("film", {0, 1.5f, 0}, {4, 3, 0.01f}));
    const LevelCheckReport r = run(d, only(false, true, false));
    REQUIRE(count(r, LevelCheckKind::ThinWall) >= 1);
    const LevelFinding* f = first(r, LevelCheckKind::ThinWall);
    CHECK(f->measure == doctest::Approx(1.0).epsilon(0.05));
    REQUIRE_FALSE(f->brushes.empty());
    CHECK(f->brushes[0] == "film");
    CHECK(f->position.z == doctest::Approx(0.0f).epsilon(0.01));
    // a 20 cm wall is not
    d.brushes[1].size.z = 0.2f;
    CHECK(count(run(d, only(false, true, false)), LevelCheckKind::ThinWall) == 0);
}

TEST_CASE("level check: a doorway lower than the character is too tight") {
    LevelCheckOptions o = only(false, false, true);
    o.start = Vec3{-3, 0, 0};
    const LevelCheckReport r = run(wall_doc(1.5f), o);
    REQUIRE(count(r, LevelCheckKind::TooTight) >= 1);
    const LevelFinding* f = first(r, LevelCheckKind::TooTight);
    CHECK(f->measure == doctest::Approx(1.5).epsilon(0.1));
    CHECK(std::abs(f->position.x) < 1.0f);
    CHECK(f->message.find("low") != std::string::npos);
    CHECK(count(r, LevelCheckKind::Unreachable) >= 1);
    // a character 1.4 m tall walks through it
    o.height = 1.4f;
    const LevelCheckReport ok = run(wall_doc(1.5f), o);
    CHECK(count(ok, LevelCheckKind::TooTight) == 0);
    CHECK(count(ok, LevelCheckKind::Unreachable) == 0);
    CHECK(ok.reachablePlaces == ok.standingPlaces);
}

TEST_CASE("level check: a ledge is reachable only within the jump height") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("floor", {0, -0.2f, 0}, {12, 0.4f, 6}));
    d.brushes.push_back(box("ledge", {4, 0.5f, 0}, {4, 1, 6}));
    LevelCheckOptions o = only(false, false, true);
    o.start = Vec3{-3, 0, 0};
    o.jumpHeight = 0.8f;
    const LevelCheckReport low = run(d, o);
    REQUIRE(count(low, LevelCheckKind::Unreachable) == 1);
    const LevelFinding* f = first(low, LevelCheckKind::Unreachable);
    CHECK(f->position.x > 2.0f);
    CHECK(f->position.y == doctest::Approx(1.0f).epsilon(0.05));
    CHECK(f->measure > 5.0);
    CHECK(f->severity == "warning");
    o.jumpHeight = 1.2f;
    CHECK(count(run(d, o), LevelCheckKind::Unreachable) == 0);
}

TEST_CASE("level check: stairs within the step height are walked") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("floor", {0, -0.2f, 0}, {12, 0.4f, 4}));
    for (int k = 0; k < 4; ++k) {
        const std::string id = "step" + std::to_string(k);
        d.brushes.push_back(box(id.c_str(), {1.5f + float(k), 0.1f * float(k + 1), 0}, {1, 0.2f * float(k + 1), 4}));
    }
    LevelCheckOptions o = only(false, false, true);
    o.start = Vec3{-3, 0, 0};
    o.jumpHeight = 0;
    o.reach = 0;
    const LevelCheckReport r = run(d, o);
    CHECK(count(r, LevelCheckKind::Unreachable) == 0);
    CHECK(r.reachablePlaces > 0);
}

TEST_CASE("level check: a start in the air is an error finding") {
    LevelCheckOptions o = only(false, false, true);
    o.start = Vec3{0, 0, 0};
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("floor", {20, -0.2f, 0}, {4, 0.4f, 4}));
    const LevelCheckReport r = run(d, o);
    REQUIRE(count(r, LevelCheckKind::StartNotOnFloor) == 1);
    CHECK(first(r, LevelCheckKind::StartNotOnFloor)->severity == "error");
}

TEST_CASE("level check: the same level gives the same report") {
    LevelDoc d = wall_doc(1.5f);
    d.brushes.push_back(box("film", {3, 1.5f, 0}, {1, 3, 0.01f}));
    const LevelCheckOptions o;
    const LevelCheckReport a = run(d, o), b = run(d, o);
    REQUIRE(a.findings.size() == b.findings.size());
    for (std::size_t i = 0; i < a.findings.size(); ++i) {
        CHECK(a.findings[i].message == b.findings[i].message);
        CHECK(a.findings[i].position.x == b.findings[i].position.x);
        CHECK(a.findings[i].brushes == b.findings[i].brushes);
    }
    CHECK(a.voxels == b.voxels);
}

TEST_CASE("level check: options and size limits are errors that say what to change") {
    LevelCheckOptions o;
    o.height = 0;
    auto bad = level_check(room_doc(), o);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("height") != std::string::npos);

    LevelCheckOptions fine;
    fine.voxelSize = 0.01f;
    auto big = level_check(room_doc(), fine);
    REQUIRE_FALSE(big.ok());
    CHECK(big.error().hint.find("voxelSize") != std::string::npos);

    LevelCheckOptions small;
    small.radius = 5;
    small.voxelSize = 0.01f;
    auto tiny = level_check(room_doc(), small);
    REQUIRE_FALSE(tiny.ok());
    CHECK(tiny.error().hint.find("voxelSize") != std::string::npos);

    // an empty level has nothing to check
    auto empty = level_check(make_level_doc(), LevelCheckOptions{});
    REQUIRE(empty.ok());
    CHECK(empty->findings.size() == 1);
    CHECK(empty->findings[0].kind == LevelCheckKind::Skipped);
}

namespace {

// A 10 x 4 x 10 block with a room cut out of it whose walls are `wall` thick, and a door of `width` metres, 2.2 m tall, in the +x wall.
LevelDoc door_room(float wall, float width) {
    LevelDoc d = make_level_doc();
    const float inner = 10.0f - 2.0f * wall;
    d.brushes.push_back(box("block", {0, 0, 0}, {10, 4, 10}));
    d.brushes.push_back(box("room", {0, 0, 0}, {inner, 3, inner}, LevelBrushMode::Subtract));
    d.brushes.push_back(box("door", {5 - wall * 0.5f, -0.4f, 0}, {wall + 1.0f, 2.2f, width}, LevelBrushMode::Subtract));
    return d;
}

}  // namespace

TEST_CASE(
    "level check: a doorway leaks below the body's width and is an entrance above it, in a thin or a thick wall") {
    for (float wall : {0.3f, 0.5f})
        for (float voxel : {0.0f, 0.1f}) {
            CAPTURE(wall);
            CAPTURE(voxel);
            LevelCheckOptions o = only(true, false, false);  // radius 0.4: the body is 0.8 m wide
            o.voxelSize = voxel;
            CHECK(count(run(door_room(wall, 0.5f), o), LevelCheckKind::Leak) == 1);
            CHECK(count(run(door_room(wall, 0.7f), o), LevelCheckKind::Leak) == 1);
            CHECK(count(run(door_room(wall, 1.2f), o), LevelCheckKind::Leak) == 0);
            CHECK(count(run(door_room(wall, 2.0f), o), LevelCheckKind::Leak) == 0);
        }
}

TEST_CASE("level check: a crack in a thin wall is a leak at a fine voxel size") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("block", {0, 1, 0}, {4, 2.6f, 4}));
    d.brushes.push_back(box("room", {0, 1, 0}, {3.8f, 2, 3.8f}, LevelBrushMode::Subtract));
    d.brushes.push_back(box("crack", {1.95f, 1, 0}, {0.6f, 1, 0.2f}, LevelBrushMode::Subtract));
    LevelCheckOptions o = only(true, false, false);
    o.radius = 0.2f;
    o.voxelSize = 0.05f;
    const LevelCheckReport r = run(d, o);
    REQUIRE(count(r, LevelCheckKind::Leak) == 1);
    CHECK(first(r, LevelCheckKind::Leak)->position.x > 1.5f);
}

TEST_CASE("level check: the way down through a roof does not reach the sealed room under it") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("ground", {0, -0.5f, 0}, {40, 1, 40}));
    d.brushes.push_back(box("hall", {0, 1.5f, 0}, {12, 3, 12}));
    for (int k = 0; k < 12; ++k) {
        const std::string id = "s" + std::to_string(k);
        d.brushes.push_back(
            box(id.c_str(), {-13.0f + 0.6f * float(k), 0.125f * float(k + 1), 0}, {0.6f, 0.25f * float(k + 1), 3}));
    }
    d.brushes.push_back(box("inner", {0, 1.5f, 0}, {11.4f, 2.8f, 11.4f}, LevelBrushMode::Subtract));
    LevelCheckOptions o = only(false, false, true);
    o.start = Vec3{-16, 0, 0};
    const LevelCheckReport r = run(d, o);
    // the roof is reached by the stairs, the room under it is not
    REQUIRE(count(r, LevelCheckKind::Unreachable) == 1);
    CHECK(first(r, LevelCheckKind::Unreachable)->position.y < 1.0f);
}

TEST_CASE("level check: with no start the room's floor is the start, not the roof over it") {
    const LevelCheckReport r = run(room_doc(), only(false, false, true));
    REQUIRE(r.start.has_value());
    CHECK(r.start->y < 0.0f);
    const LevelCheckReport again = run(room_doc(), only(false, false, true));
    CHECK(again.start->x == r.start->x);
    CHECK(again.start->z == r.start->z);
}

TEST_CASE("level check: a start brush tagged spawn is where the reach starts") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("big", {-8, -0.2f, 0}, {10, 0.4f, 10}));
    d.brushes.push_back(box("island", {10, -0.2f, 0}, {4, 0.4f, 4}));
    LevelCheckOptions o = only(false, false, true);
    o.jumpHeight = 0;
    o.reach = 0;
    const LevelCheckReport plain = run(d, o);  // the largest floor
    REQUIRE(plain.start.has_value());
    CHECK(plain.start->x < 0.0f);
    LevelBrush spawn = box("spawn", {10, -0.1f, 0}, {1, 0.2f, 1});
    spawn.tags.push_back(kLevelSpawnTag);
    d.brushes.push_back(spawn);
    const LevelCheckReport tagged = run(d, o);
    REQUIRE(tagged.start.has_value());
    CHECK(tagged.start->x > 8.0f);
    CHECK(count(tagged, LevelCheckKind::Unreachable) == 1);
}

TEST_CASE("level check: a ramp steeper than the slope limit is not walked") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("floor", {0, -0.2f, 0}, {20, 0.4f, 6}));
    d.brushes.push_back(box("platform", {8, 0.75f, 0}, {4, 1.5f, 6}));
    LevelBrush ramp = box("ramp", {4.7f, 0.75f, 0}, {3.0f, 0.2f, 4});
    ramp.rotation = Vec3{0, 0, 30};
    d.brushes.push_back(ramp);
    LevelCheckOptions o = only(false, false, true);
    o.start = Vec3{-6, 0, 0};
    o.jumpHeight = 0;
    o.reach = 0;
    o.slopeLimit = 45;
    CHECK(count(run(d, o), LevelCheckKind::Unreachable) == 0);
    o.slopeLimit = 20;
    CHECK(count(run(d, o), LevelCheckKind::Unreachable) == 1);
}

TEST_CASE("level check: a doorway narrower than the body is tooTight, by its width") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("wall", {0, 1.45f, 0}, {0.4f, 3.1f, 6}));
    d.brushes.push_back(box("door", {0, 1.0f, 0}, {1, 2.2f, 0.3f}, LevelBrushMode::Subtract));
    d.brushes.push_back(box("floor", {0, -0.2f, 0}, {12, 0.4f, 6}));
    LevelCheckOptions o = only(false, false, true);
    o.start = Vec3{-3, 0, 0};
    o.jumpHeight = 0;
    o.reach = 0;
    const LevelCheckReport r = run(d, o);
    CHECK(count(r, LevelCheckKind::Unreachable) == 1);
    REQUIRE(count(r, LevelCheckKind::TooTight) >= 1);
    CHECK(first(r, LevelCheckKind::TooTight)->message.find("narrow") != std::string::npos);
}

TEST_CASE("level check: the top of a high wall is info, a ledge or a mezzanine stays a warning") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("floor", {0, -0.2f, 0}, {14, 0.4f, 8}));
    d.brushes.push_back(box("wall", {3, 2, 0}, {1.5f, 4, 8}));  // top at y = 4, more than a step and a jump up
    LevelCheckOptions o = only(false, false, true);
    o.start = Vec3{-4, 0, 0};
    const LevelCheckReport r = run(d, o);
    // the floor behind the wall is a warning; the top of the wall is info
    REQUIRE(count(r, LevelCheckKind::Unreachable) == 2);
    const LevelFinding* top = nullptr;
    for (const LevelFinding& f : r.findings)
        if (f.kind == LevelCheckKind::Unreachable) {
            if (f.position.y > 3.0f)
                top = &f;
            else
                CHECK(f.severity == "warning");
        }
    REQUIRE(top);
    CHECK(top->severity == "info");
    CHECK(top->message.find("roof or a wall") != std::string::npos);
    CHECK(top->position.y == doctest::Approx(4.0f).epsilon(0.05));

    // a platform inside a room has a ceiling over it: still a warning
    LevelDoc room = make_level_doc();
    room.brushes.push_back(box("floor", {0, -0.2f, 0}, {14, 0.4f, 10}));
    room.brushes.push_back(box("ceiling", {0, 6.2f, 0}, {14, 0.4f, 10}));
    room.brushes.push_back(box("wallW", {-6.5f, 3, 0}, {1, 6, 10}));
    room.brushes.push_back(box("wallE", {6.5f, 3, 0}, {1, 6, 10}));
    room.brushes.push_back(box("wallN", {0, 3, -4.5f}, {12, 6, 1}));
    room.brushes.push_back(box("wallS", {0, 3, 4.5f}, {12, 6, 1}));
    room.brushes.push_back(box("mezzanine", {3, 3.0f, 0}, {3, 0.4f, 6}));
    LevelCheckOptions ro = only(false, false, true);
    ro.start = Vec3{-4, 0.1f, 0};
    const LevelCheckReport rr = run(room, ro);
    int onMezzanine = 0;
    for (const LevelFinding& g : rr.findings)
        if (g.kind == LevelCheckKind::Unreachable && g.position.y > 2.5f && g.position.y < 4.5f) {
            CHECK(g.severity == "warning");
            ++onMezzanine;
        }
    CHECK(onMezzanine == 1);
}

TEST_CASE("level check: a voxelSize of 0.01 is accepted, and a leak says its width is measured on the grid") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(box("floor", {0, -0.1f, 0}, {1, 0.2f, 1}));
    LevelCheckOptions o = only(false, true, false);
    o.voxelSize = 0.01f;  // the float 0.01f is a hair under the double 0.01
    CHECK(level_check(d, o).ok());
    o.voxelSize = 0.009f;
    auto bad = level_check(d, o);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("voxelSize") != std::string::npos);
}
