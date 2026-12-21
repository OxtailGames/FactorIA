// Surface roles, wall spans, openings, trims and texel density of a level (level_roles.h). Geometry is compared with tolerances.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <string>
#include <vector>

#include "fa/scene/level_roles.h"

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

// A 10 x 4 x 10 block with an 8 x 3 x 8 room cut out of it: 0.5 m of floor and ceiling, 1 m walls.
LevelDoc room_doc() {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(brush("block", LevelBrushKind::Box, {0, 0, 0}, {10, 4, 10}));
    d.brushes.push_back(brush("room", LevelBrushKind::Box, {0, 0, 0}, {8, 3, 8}, LevelBrushMode::Subtract));
    return d;
}

LevelRoles roles_of(const LevelDoc& d) {
    auto r = level_surface_roles(d);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return std::move(*r);
}

std::size_t count_regions(const LevelRoles& r, LevelRole role) {
    std::size_t n = 0;
    for (const LevelRegion& g : r.regions) n += g.role == role ? 1 : 0;
    return n;
}

const LevelSurface* find_surface(const LevelRoles& r, const std::string& brushId, const std::string& key) {
    for (const LevelSurface& s : r.surfaces)
        if (s.brushId == brushId && s.faceKey == key) return &s;
    return nullptr;
}

std::size_t count_trims(const LevelRoles& r, LevelTrimKind kind) {
    std::size_t n = 0;
    for (const LevelTrim& t : r.trims) n += t.kind == kind ? 1 : 0;
    return n;
}

}  // namespace

TEST_CASE("level roles: a room has a floor, a ceiling and four walls inside, and the block's outside") {
    const LevelDoc d = room_doc();
    const LevelRoles r = roles_of(d);
    // inside the room: the cutter's faces
    const LevelSurface* floorS = find_surface(r, "room", "-y");
    const LevelSurface* ceilS = find_surface(r, "room", "+y");
    REQUIRE(floorS != nullptr);
    REQUIRE(ceilS != nullptr);
    CHECK(floorS->role == LevelRole::Floor);
    CHECK(floorS->area == doctest::Approx(64.0).epsilon(1e-3));
    CHECK(ceilS->role == LevelRole::Ceiling);
    for (const char* key : {"+x", "-x", "+z", "-z"}) {
        const LevelSurface* w = find_surface(r, "room", key);
        REQUIRE_MESSAGE(w != nullptr, key);
        CHECK_MESSAGE(w->role == LevelRole::Wall, key);
        CHECK_MESSAGE(w->area == doctest::Approx(24.0).epsilon(1e-3), key);
        CHECK_MESSAGE(w->heightAboveFloor.value_or(-1) == doctest::Approx(0.0).epsilon(1e-3), key);
    }
    // the top of the block has open sky above it; its underside faces down
    const LevelSurface* top = find_surface(r, "block", "+y");
    REQUIRE(top != nullptr);
    CHECK(top->role == LevelRole::Ground);
    CHECK(find_surface(r, "block", "-y")->role == LevelRole::Ceiling);
    CHECK(count_regions(r, LevelRole::Floor) == 1);
    CHECK(count_regions(r, LevelRole::Ground) == 1);
    CHECK(count_regions(r, LevelRole::Ceiling) == 2);
    CHECK(r.spans.size() == 8);  // four inside, four outside
    std::size_t inside = 0;
    for (const LevelWallSpan& s : r.spans) {
        CHECK(s.openings.empty());
        CHECK(std::fabs(s.normal.y) < 1e-4f);
        CHECK(std::fabs(length(s.normal) - 1.0f) < 1e-3f);
        if (std::fabs(s.length - 8.0) < 1e-3 && std::fabs(s.height - 3.0) < 1e-3) ++inside;
    }
    CHECK(inside == 4);
    // trims: skirting and crown along the four inside walls, a corner strip on each outer corner of the block
    CHECK(count_trims(r, LevelTrimKind::Skirting) == 4);
    CHECK(count_trims(r, LevelTrimKind::Crown) == 4);
    CHECK(count_trims(r, LevelTrimKind::OuterCorner) == 4);
    for (const LevelTrim& t : r.trims) {
        if (t.kind == LevelTrimKind::Skirting) CHECK(t.length == doctest::Approx(8.0).epsilon(1e-3));
        if (t.kind == LevelTrimKind::OuterCorner) CHECK(t.length == doctest::Approx(4.0).epsilon(1e-3));
        CHECK(std::fabs(t.facing.y) < 1e-4f);
    }
    std::size_t innerCorners = 0, outerCorners = 0;
    for (const LevelCorner& c : r.corners) {
        (c.kind == LevelCornerKind::Inner ? innerCorners : outerCorners) += 1;
        CHECK(c.spanA < c.spanB);
    }
    CHECK(innerCorners == 4);
    CHECK(outerCorners == 4);
}

TEST_CASE("level roles: a door cut through a wall is an opening of its span with frame trims") {
    LevelDoc d = room_doc();
    // 2 m wide, from the floor up 2.5 m, through the +z wall
    d.brushes.push_back(brush("door", LevelBrushKind::Box, {0, -0.25, 4.5}, {2, 2.5, 2}, LevelBrushMode::Subtract));
    const LevelRoles r = roles_of(d);
    const LevelSurface* wall = find_surface(r, "room", "+z");
    REQUIRE(wall != nullptr);
    REQUIRE(wall->span >= 0);
    const LevelWallSpan& span = r.spans[std::size_t(wall->span)];
    REQUIRE(span.openings.size() == 1);
    const LevelOpening& op = span.openings[0];
    CHECK(op.door);
    CHECK(op.width() == doctest::Approx(2.0).epsilon(1e-3));
    CHECK(op.height() == doctest::Approx(2.5).epsilon(1e-3));
    CHECK(wall->nearOpening);
    std::size_t frames = 0;
    for (const LevelTrim& t : r.trims)
        if (t.kind == LevelTrimKind::OpeningFrame && t.span == std::size_t(wall->span)) {
            CHECK(t.opening == 0);
            ++frames;
        }
    CHECK(frames == 3);  // two jambs and a lintel
    // the skirting of that wall is split by the door
    std::size_t skirts = 0;
    double skirtLength = 0;
    for (const LevelTrim& t : r.trims)
        if (t.kind == LevelTrimKind::Skirting && t.span == std::size_t(wall->span)) {
            ++skirts;
            skirtLength += t.length;
        }
    CHECK(skirts == 2);
    CHECK(skirtLength == doctest::Approx(6.0).epsilon(1e-3));
}

TEST_CASE("level roles: stairs have treads and risers; a plain low step is found by its geometry") {
    LevelDoc d = make_level_doc();
    LevelBrush stairs = brush("stairs", LevelBrushKind::Stairs, {0, 1, 0}, {4, 2, 4});
    stairs.steps = 4;
    d.brushes.push_back(stairs);
    LevelRoles r = roles_of(d);
    for (int i = 0; i < 4; ++i) {
        const LevelSurface* t = find_surface(r, "stairs", "tread" + std::to_string(i));
        const LevelSurface* ri = find_surface(r, "stairs", "riser" + std::to_string(i));
        REQUIRE(t != nullptr);
        REQUIRE(ri != nullptr);
        CHECK(t->role == LevelRole::Tread);
        CHECK(ri->role == LevelRole::Riser);
    }
    CHECK(find_surface(r, "stairs", "-z")->role == LevelRole::Wall);

    LevelDoc e = make_level_doc();
    e.brushes.push_back(brush("slab", LevelBrushKind::Box, {0, -0.5, 0}, {10, 1, 10}));
    e.brushes.push_back(brush("step", LevelBrushKind::Box, {0, 0.15f, 0}, {2, 0.3f, 2}));
    r = roles_of(e);
    CHECK(find_surface(r, "step", "+y")->role == LevelRole::Tread);
    for (const char* key : {"+x", "-x", "+z", "-z"}) CHECK(find_surface(r, "step", key)->role == LevelRole::Riser);
    CHECK(find_surface(r, "slab", "+y")->role == LevelRole::Ground);
    // a 1 m block is a wall, not a step
    LevelDoc f = make_level_doc();
    f.brushes.push_back(brush("slab", LevelBrushKind::Box, {0, -0.5, 0}, {10, 1, 10}));
    f.brushes.push_back(brush("crate", LevelBrushKind::Box, {0, 0.5, 0}, {2, 1, 2}));
    r = roles_of(f);
    CHECK(find_surface(r, "crate", "+x")->role == LevelRole::Wall);
}

TEST_CASE("level roles: a wedge over the slope limit is a wall, under it a floor") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(brush("gentle", LevelBrushKind::Wedge, {0, 1, 0}, {4, 2, 4}));  // 26.6 degrees
    d.brushes.push_back(brush("steep", LevelBrushKind::Wedge, {20, 2, 0}, {4, 4, 2}));  // 63.4 degrees
    d.brushes.push_back(brush("limit", LevelBrushKind::Wedge, {40, 2, 0}, {4, 4, 4}));  // exactly 45 degrees
    const LevelRoles r = roles_of(d);
    CHECK(find_surface(r, "gentle", "slope")->role == LevelRole::Ground);
    CHECK(find_surface(r, "steep", "slope")->role == LevelRole::Wall);
    CHECK(find_surface(r, "limit", "slope")->role == LevelRole::Ground);
    // a stricter limit turns the 45 degree slope into a wall
    LevelRoleOptions strict;
    strict.slopeLimitDeg = 30.0f;
    auto s = level_surface_roles(d, strict);
    REQUIRE(s.ok());
    CHECK(find_surface(*s, "limit", "slope")->role == LevelRole::Wall);
    CHECK(find_surface(*s, "gentle", "slope")->role == LevelRole::Ground);
    LevelRoleOptions bad;
    bad.slopeLimitDeg = 95.0f;
    CHECK_FALSE(level_surface_roles(d, bad).ok());
}

TEST_CASE("level roles: faces inside another brush are hidden, a trim tag gives the trim role") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(brush("big", LevelBrushKind::Box, {0, 0, 0}, {10, 10, 10}));
    d.brushes.push_back(brush("inner", LevelBrushKind::Box, {0, 0, 0}, {2, 2, 2}));
    LevelBrush strip = brush("strip", LevelBrushKind::Box, {20, 0, 0}, {4, 0.2f, 0.2f});
    strip.tags = {"trim"};
    d.brushes.push_back(strip);
    const LevelRoles r = roles_of(d);
    const std::vector<LevelFaceRole> faces = level_face_roles(d, r);
    std::size_t hidden = 0, trims = 0;
    for (const LevelFaceRole& f : faces) {
        if (f.brushId == "inner") {
            CHECK(f.area == 0.0);
            CHECK_FALSE(f.role.has_value());
            ++hidden;
        }
        if (f.brushId == "strip") {
            REQUIRE(f.role.has_value());
            CHECK(*f.role == LevelRole::Trim);
            ++trims;
        }
        if (f.brushId == "big") CHECK(f.area == doctest::Approx(100.0).epsilon(1e-3));
    }
    CHECK(hidden == 6);
    CHECK(trims == 6);
}

TEST_CASE("level roles: the same document gives the same analysis twice") {
    LevelDoc d = room_doc();
    d.brushes.push_back(brush("door", LevelBrushKind::Box, {0, -0.25, 4.5}, {2, 2.5, 2}, LevelBrushMode::Subtract));
    const LevelRoles a = roles_of(d), b = roles_of(d);
    REQUIRE(a.surfaces.size() == b.surfaces.size());
    for (std::size_t i = 0; i < a.surfaces.size(); ++i) {
        CHECK(a.surfaces[i].faceKey == b.surfaces[i].faceKey);
        CHECK(a.surfaces[i].role == b.surfaces[i].role);
        CHECK(a.surfaces[i].area == b.surfaces[i].area);
    }
    CHECK(a.trims.size() == b.trims.size());
    CHECK(a.spans.size() == b.spans.size());
}

TEST_CASE("level roles: a mesh with a bad face id is a teaching error") {
    LevelDoc d = room_doc();
    auto rm = level_role_fold(d);
    REQUIRE(rm.ok());
    rm->mesh.triParts[0] = 9999;
    auto r = level_analyze_roles(d, *rm);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("face id") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());
}

TEST_CASE("level texel density: one target for the level, a scale or tile size that reaches it") {
    LevelDoc d = make_level_doc();
    CHECK(level_texel_target(d) == 128.0f);
    CHECK(level_texel_target(d, 64.0) == 64.0f);  // the style guide, when the document keeps the default
    d.texelsPerMetre = 256.0f;
    CHECK(level_texel_target(d, 64.0) == 256.0f);  // the document wins when it sets one

    d.texelsPerMetre = 128.0f;
    LevelMaterial ok;
    ok.name = "ok";
    ok.metresPerTile = 2.0f;  // 256 px / 2 m = 128
    LevelMaterial dense;
    dense.name = "dense";
    dense.metresPerTile = 1.0f;  // 256 px / 1 m = 256
    LevelMaterial mirrored;
    mirrored.name = "mirrored";
    mirrored.metresPerTile = 2.0f;
    mirrored.scale = {-2.0f, 1.0f};  // u: 256 / (2 * 2) = 64
    LevelMaterial plain;
    plain.name = "plain";  // no texture size: skipped
    d.materials = {ok, dense, mirrored, plain, d.materials.back()};
    const LevelTextureSizeOf sizeOf = [](const LevelMaterial& m) -> std::optional<LevelTextureSize> {
        if (m.name == "plain" || m.name == "default") return std::nullopt;
        return LevelTextureSize{256, 256};
    };
    const auto issues = level_density_issues(d, sizeOf, 128.0f);
    REQUIRE(issues.size() == 2);
    CHECK(issues[0].slot == "dense");
    CHECK(issues[0].texelsU == doctest::Approx(256.0));
    CHECK(issues[0].suggestedMetresPerTile == doctest::Approx(2.0f));
    CHECK(issues[0].suggestedScale.x == doctest::Approx(2.0f));
    CHECK(issues[0].message.find("/materials/1") != std::string::npos);
    CHECK_FALSE(issues[0].hint.empty());
    CHECK(issues[1].slot == "mirrored");
    CHECK(issues[1].texelsU == doctest::Approx(64.0));
    CHECK(issues[1].texelsV == doctest::Approx(128.0));
    CHECK(issues[1].suggestedScale.x == doctest::Approx(-1.0f));  // the mirror is kept
    CHECK(issues[1].suggestedScale.y == doctest::Approx(1.0f));
    // applying the suggestion removes the issue
    d.materials[1].scale = issues[0].suggestedScale;
    d.materials[2].scale = issues[1].suggestedScale;
    CHECK(level_density_issues(d, sizeOf, 128.0f).empty());
}

namespace {

struct TrimCounts {
    std::size_t skirting = 0, crown = 0, outer = 0, frame = 0, innerCorners = 0, outerCorners = 0;
    std::vector<double> frameLengths;  // sorted
};

TrimCounts count_all(const LevelRoles& r) {
    TrimCounts c;
    c.skirting = count_trims(r, LevelTrimKind::Skirting);
    c.crown = count_trims(r, LevelTrimKind::Crown);
    c.outer = count_trims(r, LevelTrimKind::OuterCorner);
    c.frame = count_trims(r, LevelTrimKind::OpeningFrame);
    for (const LevelCorner& k : r.corners) (k.kind == LevelCornerKind::Inner ? c.innerCorners : c.outerCorners) += 1;
    for (const LevelTrim& t : r.trims)
        if (t.kind == LevelTrimKind::OpeningFrame) c.frameLengths.push_back(t.length);
    std::sort(c.frameLengths.begin(), c.frameLengths.end());
    return c;
}

std::size_t count_reveals(const LevelRoles& r) {
    std::size_t n = 0;
    for (const LevelWallSpan& s : r.spans) n += s.reveal ? 1 : 0;
    return n;
}

}  // namespace

TEST_CASE("level roles: a window is a closed opening; its reveals get frame strips only") {
    LevelDoc d = room_doc();
    // 2 m wide, 1 m high, from 1 m above the floor, through the +z wall (the inside and the outside face)
    d.brushes.push_back(brush("window", LevelBrushKind::Box, {0, 0, 4.5}, {2, 1, 2}, LevelBrushMode::Subtract));
    const LevelRoles r = roles_of(d);
    const LevelSurface* wall = find_surface(r, "room", "+z");
    REQUIRE(wall != nullptr);
    const LevelWallSpan& span = r.spans[std::size_t(wall->span)];
    REQUIRE(span.openings.size() == 1);
    const LevelOpening& op = span.openings[0];
    CHECK_FALSE(op.door);
    CHECK(op.width() == doctest::Approx(2.0).epsilon(1e-3));
    CHECK(op.height() == doctest::Approx(1.0).epsilon(1e-3));
    CHECK(op.yMin == doctest::Approx(1.0).epsilon(1e-3));  // above origin.y: the floor is 1 m below the sill
    CHECK(span.bmin.y == doctest::Approx(span.origin.y).epsilon(1e-3));
    // the frame of that window: two jambs, a sill and a lintel, each one straight strip (not split at the loop's start)
    std::vector<double> inside;
    for (const LevelTrim& t : r.trims)
        if (t.kind == LevelTrimKind::OpeningFrame && t.span == std::size_t(wall->span)) inside.push_back(t.length);
    std::sort(inside.begin(), inside.end());
    REQUIRE(inside.size() == 4);
    CHECK(inside[0] == doctest::Approx(1.0).epsilon(1e-3));
    CHECK(inside[1] == doctest::Approx(1.0).epsilon(1e-3));
    CHECK(inside[2] == doctest::Approx(2.0).epsilon(1e-3));
    CHECK(inside[3] == doctest::Approx(2.0).epsilon(1e-3));
    const TrimCounts c = count_all(r);
    CHECK(c.frame == 8);  // the inside window and the same hole in the outside face
    CHECK(c.skirting == 4);
    CHECK(c.crown == 4);
    CHECK(c.outer == 4);
    CHECK(c.innerCorners == 4);
    CHECK(c.outerCorners == 4);
    CHECK(count_reveals(r) == 2);  // the two jambs; the sill and the lintel are floor and ceiling regions
    // a trim is never on a reveal
    for (const LevelTrim& t : r.trims)
        if (t.kind != LevelTrimKind::OpeningFrame) {
            CHECK_FALSE(r.spans[t.span].reveal);
            if (t.otherSpan >= 0) CHECK_FALSE(r.spans[std::size_t(t.otherSpan)].reveal);
        }
    for (const LevelCorner& k : r.corners) {
        CHECK_FALSE(r.spans[k.spanA].reveal);
        CHECK_FALSE(r.spans[k.spanB].reveal);
    }
}

TEST_CASE("level roles: a door and a window together, exact trim counts") {
    LevelDoc d = room_doc();
    d.brushes.push_back(brush("door", LevelBrushKind::Box, {0, -0.25, 4.5}, {2, 2.5, 2}, LevelBrushMode::Subtract));
    d.brushes.push_back(brush("window", LevelBrushKind::Box, {-4.5, 0, 0}, {2, 1, 2}, LevelBrushMode::Subtract));
    const TrimCounts c = count_all(roles_of(d));
    CHECK(c.skirting == 5);  // four walls, the +z one split by the door
    CHECK(c.crown == 4);
    CHECK(c.outer == 4);
    CHECK(c.innerCorners == 4);
    CHECK(c.outerCorners == 4);
    CHECK(c.frame ==
          3 + 4 + 4 + 4);  // door inside (2 jambs, lintel), the same hole outside (4), window inside and outside
}

TEST_CASE("level roles: an opening's strips are whole straight runs wherever the loop starts") {
    // the same door in each of the four walls and the same window off centre: the triangle order differs, the strips do not
    const Vec3 spots[] = {
        {0, -0.25f, 4.5f}, {0, -0.25f, -4.5f}, {4.5f, -0.25f, 0}, {-4.5f, -0.25f, 0}, {2.3f, -0.25f, 4.5f}};
    for (const Vec3& at : spots) {
        LevelDoc d = room_doc();
        const bool alongZ = std::fabs(at.z) > 4.0;
        d.brushes.push_back(brush("door", LevelBrushKind::Box, at, alongZ ? Vec3{2, 2.5, 2} : Vec3{2, 2.5, 2},
                                  LevelBrushMode::Subtract));
        const LevelRoles r = roles_of(d);
        std::vector<double> inside;
        for (const LevelTrim& t : r.trims)
            if (t.kind == LevelTrimKind::OpeningFrame && r.spans[t.span].openings.size() == 1 &&
                r.spans[t.span].openings[0].door)
                inside.push_back(t.length);
        std::sort(inside.begin(), inside.end());
        REQUIRE_MESSAGE(inside.size() == 3, at.x << "," << at.z);
        CHECK(inside[0] == doctest::Approx(2.0).epsilon(1e-3));
        CHECK(inside[1] == doctest::Approx(2.5).epsilon(1e-3));
        CHECK(inside[2] == doctest::Approx(2.5).epsilon(1e-3));
        const TrimCounts c = count_all(r);
        CHECK(c.outer == 4);
        CHECK(c.outerCorners == 4);
    }
    // a window on a rotated room: same strips
    for (float yaw : {17.0f, 90.0f, 133.0f}) {
        LevelDoc d = make_level_doc();
        LevelBrush block = brush("block", LevelBrushKind::Box, {0, 0, 0}, {10, 4, 10});
        LevelBrush room = brush("room", LevelBrushKind::Box, {0, 0, 0}, {8, 3, 8}, LevelBrushMode::Subtract);
        LevelBrush win = brush("window", LevelBrushKind::Box, {0, 0, 4.5}, {2, 1, 2}, LevelBrushMode::Subtract);
        for (LevelBrush* b : {&block, &room, &win}) {
            b->rotation = {0, yaw, 0};
        }
        // the window's offset rotates with the room
        const float a = yaw * 3.14159265f / 180.0f;
        win.position = {4.5f * std::sin(a), 0, 4.5f * std::cos(a)};
        d.brushes = {block, room, win};
        const LevelRoles r = roles_of(d);
        const TrimCounts c = count_all(r);
        CHECK_MESSAGE(c.skirting == 4, yaw);
        CHECK_MESSAGE(c.crown == 4, yaw);
        CHECK_MESSAGE(c.outer == 4, yaw);
        CHECK_MESSAGE(c.innerCorners == 4, yaw);
        CHECK_MESSAGE(c.outerCorners == 4, yaw);
        CHECK_MESSAGE(c.frame == 8, yaw);
        CHECK_MESSAGE(r.spans.size() >= 8, yaw);
    }
}

TEST_CASE("level roles: a doorway that reaches the ceiling splits the wall into two spans, with no opening") {
    LevelDoc d = room_doc();
    d.brushes.push_back(brush("door", LevelBrushKind::Box, {0, 0, 4.5}, {2, 3, 2}, LevelBrushMode::Subtract));
    const LevelRoles r = roles_of(d);
    std::vector<std::size_t> spansOfWall;
    for (const LevelSurface& s : r.surfaces)
        if (s.brushId == "room" && s.faceKey == "+z") {
            REQUIRE(s.span >= 0);
            CHECK(r.spans[std::size_t(s.span)].openings.empty());
            spansOfWall.push_back(std::size_t(s.span));
        }
    REQUIRE(spansOfWall.size() == 2);
    CHECK(spansOfWall[0] != spansOfWall[1]);
    CHECK(r.spans[spansOfWall[0]].length == doctest::Approx(3.0).epsilon(1e-3));
    CHECK(r.spans[spansOfWall[1]].length == doctest::Approx(3.0).epsilon(1e-3));
}

TEST_CASE("level roles: a floor under a steep roof is not ground; a level with no ceiling is all ground") {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(brush("floor", LevelBrushKind::Box, {0, -0.5, 0}, {2, 1, 2}));
    LevelBrush roof = brush("roof", LevelBrushKind::Box, {0, 3, 0}, {6, 0.2f, 6});
    roof.rotation = {0, 0, 70};  // its underside is steeper than the slope limit: a wall, but still a cover
    d.brushes.push_back(roof);
    LevelRoles r = roles_of(d);
    CHECK(find_surface(r, "roof", "-y")->role == LevelRole::Wall);
    CHECK(find_surface(r, "floor", "+y")->role == LevelRole::Floor);

    LevelDoc e = make_level_doc();
    e.brushes.push_back(brush("floor", LevelBrushKind::Box, {0, -0.5, 0}, {8, 1, 8}));
    e.brushes.push_back(brush("wallA", LevelBrushKind::Box, {0, 1, 4}, {8, 2, 0.5f}));
    r = roles_of(e);
    CHECK(find_surface(r, "floor", "+y")->role == LevelRole::Ground);
    for (const LevelRegion& g : r.regions)
        CHECK_FALSE((g.role == LevelRole::Ceiling && g.bmin.y > 0.0f));  // nothing is a roof
}

TEST_CASE("level roles: a door against a corner leaves the perpendicular wall its skirting and corners") {
    LevelDoc d = room_doc();
    // 2 m wide, x 2..4: its right side is in the plane of the +x wall's inside face, so that jamb is one face with that wall
    d.brushes.push_back(brush("door", LevelBrushKind::Box, {3, -0.25, 4.5}, {2, 2.5, 2}, LevelBrushMode::Subtract));
    const LevelRoles r = roles_of(d);
    const LevelSurface* side = find_surface(r, "room", "+x");
    REQUIRE(side != nullptr);
    REQUIRE(side->span >= 0);
    const LevelWallSpan& sideSpan = r.spans[std::size_t(side->span)];
    CHECK_FALSE(sideSpan.reveal);  // the big wall is not a jamb because a door ends at it
    std::size_t skirts = 0;
    double skirtLength = 0;
    for (const LevelTrim& t : r.trims)
        if (t.kind == LevelTrimKind::Skirting && t.span == std::size_t(side->span)) {
            ++skirts;
            skirtLength += t.length;
        }
    CHECK(skirts >= 1);
    CHECK(skirtLength >= 8.0 - 1e-3);  // the 8 m of the wall, at least (the jamb's foot may be part of the same run)
    // the other three walls are as before
    for (const char* key : {"-x", "-z"}) {
        const LevelSurface* w = find_surface(r, "room", key);
        REQUIRE(w != nullptr);
        CHECK_FALSE(r.spans[std::size_t(w->span)].reveal);
    }
}

TEST_CASE("level roles: two doors side by side with a pier between them, and a door that starts at the floor") {
    LevelDoc d = room_doc();
    d.brushes.push_back(brush("doorA", LevelBrushKind::Box, {-2, -0.25, 4.5}, {2, 2.5, 2}, LevelBrushMode::Subtract));
    d.brushes.push_back(brush("doorB", LevelBrushKind::Box, {1, -0.25, 4.5}, {2, 2.5, 2}, LevelBrushMode::Subtract));
    const LevelRoles r = roles_of(d);
    const LevelSurface* wall = find_surface(r, "room", "+z");
    REQUIRE(wall != nullptr);
    const LevelWallSpan& span = r.spans[std::size_t(wall->span)];
    REQUIRE(span.openings.size() == 2);
    CHECK(span.openings[0].door);  // a hole that reaches the floor is a door, not a window
    CHECK(span.openings[1].door);
    CHECK(count_reveals(r) >= 4);  // every jamb, including the two sides of the pier
    // the skirting of the +z wall is three pieces: left of door A, the pier, right of door B
    std::size_t skirts = 0;
    for (const LevelTrim& t : r.trims)
        if (t.kind == LevelTrimKind::Skirting && t.span == std::size_t(wall->span)) ++skirts;
    CHECK(skirts == 3);
}
