// Fitting a modular kit to a greybox level (level_kit.h). Geometry is compared with tolerances.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <string>
#include <vector>

#include "fa/scene/level_kit.h"

using namespace fa;

namespace {

LevelBrush brush(const char* id, Vec3 pos, Vec3 size, LevelBrushMode mode = LevelBrushMode::Add) {
    LevelBrush b;
    b.id = id;
    b.mode = mode;
    b.position = pos;
    b.size = size;
    return b;
}

// An 8 x 8 m room (3 m high) cut out of a block, with a doorway 1 m wide and 2 m high in one wall.
LevelDoc room_doc() {
    LevelDoc d = make_level_doc();
    d.brushes.push_back(brush("block", {0, 0, 0}, {10, 4, 10}));
    d.brushes.push_back(brush("room", {0, 0, 0}, {8, 3, 8}, LevelBrushMode::Subtract));
    d.brushes.push_back(brush("door", {0.5f, -0.5f, 4.5f}, {1, 2, 2}, LevelBrushMode::Subtract));
    return d;
}

KitPiece piece(const char* name, Vec3 bmin, Vec3 bmax, const char* tag) {
    return make_kit_piece(name, bmin, bmax, tag ? std::vector<std::string>{tag} : std::vector<std::string>{});
}

KitPiece wall(const char* name, float length) { return piece(name, {0, 0, -0.2f}, {length, 3, 0}, "wall"); }

std::vector<KitPiece> full_kit() {
    return {wall("wall2", 2), wall("wall1", 1), piece("corner", {-1, 0, -1}, {0, 3, 0}, "corner"),
            piece("door", {0, 0, -0.2f}, {1, 2, 0}, "door"), piece("floor", {0, -0.2f, 0}, {2, 0, 2}, "floor")};
}

std::size_t count_role(const LevelKitResult& r, const std::string& role) {
    return std::size_t(
        std::count_if(r.placements.begin(), r.placements.end(), [&](const KitPlacement& p) { return p.role == role; }));
}

// A hand-made analysis of one wall span standing on a floor, `length` long, `height` high, facing `normal`.
LevelRoles one_span(double length, double height, Vec3 along, Vec3 origin) {
    LevelRoles r;
    LevelSurface s;
    s.role = LevelRole::Wall;
    s.brushId = "w";
    s.heightAboveFloor = 0.0;
    r.surfaces.push_back(s);
    LevelWallSpan sp;
    sp.surfaces = {0};
    sp.along = along;
    sp.normal = Vec3{-along.z, 0, along.x};
    sp.origin = origin;
    sp.length = length;
    sp.height = height;
    r.spans.push_back(sp);
    return r;
}

}  // namespace

TEST_CASE("the kit piece kind comes from the tags, then from the shape") {
    CHECK(piece("a", {0, 0, 0}, {2, 3, 0.2f}, "Wall-2m").kind == KitPieceKind::Wall);
    CHECK(piece("a", {0, 0, 0}, {2, 3, 0.2f}, "Wall-2m").kindSource == "tag");
    CHECK(piece("a", {0, 0, 0}, {1, 2, 0.2f}, "doorway").kind == KitPieceKind::Door);
    const KitPiece c = piece("c", {0, 0, 0}, {1, 3, 1}, "outer_corner");
    CHECK(c.kind == KitPieceKind::Corner);
    CHECK(c.outer);
    CHECK_FALSE(c.inner);
    const KitPiece w = piece("w", {0, 0, 0}, {2, 3, 0.2f}, nullptr);
    CHECK(w.kind == KitPieceKind::Wall);
    CHECK(w.kindSource == "shape");
    CHECK(piece("f", {0, 0, 0}, {2, 0.2f, 2}, nullptr).kind == KitPieceKind::Floor);
    CHECK(piece("x", {0, 0, 0}, {1, 1, 1}, nullptr).kind == KitPieceKind::Other);
    CHECK(piece("t", {0, 0, 0}, {2, 3, 0.2f}, "decor").kind ==
          KitPieceKind::Wall);  // a tag that is no kind falls back to the shape
}

TEST_CASE("a room with a door fits a kit exactly") {
    const LevelDoc doc = room_doc();
    auto roles = level_surface_roles(doc);
    REQUIRE_MESSAGE(roles.ok(), (roles.ok() ? std::string() : roles.error().to_string()));
    auto fit = level_kit_fit(doc, *roles, full_kit());
    REQUIRE_MESSAGE(fit.ok(), (fit.ok() ? std::string() : fit.error().to_string()));
    for (const KitFinding& f : fit->findings) MESSAGE(f.kind << ": " << f.message);
    CHECK(fit->findingCount == 0);
    CHECK(count_role(*fit, "door") == 1);
    CHECK(count_role(*fit, "floor") == 16);
    CHECK(count_role(*fit, "corner") == 4);
    CHECK(count_role(*fit, "wall") == 12);  // three spans of 6 m (3 x 2 m) and one of 3 m + 2 m (2 + 1 and 2)
    CHECK(fit->wallRuns == fit->wallRunsFit);
    // every wall stands on the floor (y = -1.5) and every floor tile has its top on it
    for (const KitPlacement& p : fit->placements) {
        if (p.role == "wall") CHECK(p.position.y == doctest::Approx(-1.5f).epsilon(1e-3));
        if (p.role == "floor") CHECK(p.position.y == doctest::Approx(-1.5f).epsilon(1e-3));
        CHECK(p.yaw == doctest::Approx(std::round(p.yaw / 90.0) * 90.0).epsilon(1e-3));
        CHECK_FALSE(p.turned);
        CHECK_FALSE(p.brushes.empty());
    }
    // the doorway piece sits in the opening: inside the room's wall at z = 4
    for (const KitPlacement& p : fit->placements)
        if (p.role == "door") CHECK(std::fabs(p.position.z) > 3.4f);
    // the exterior of the block is left out, and the answer says so
    CHECK(fit->spansSkipped > 0);
    CHECK_FALSE(fit->notes.empty());
}

TEST_CASE("a wall that the pieces do not divide is a finding with the gap") {
    const LevelRoles roles = one_span(5.0, 3.0, {1, 0, 0}, {0, 0, 0});
    LevelDoc doc = make_level_doc();
    auto fit = level_kit_fit(doc, roles, {wall("wall2", 2)});
    REQUIRE(fit.ok());
    CHECK(count_role(*fit, "wall") == 2);
    REQUIRE(fit->findings.size() == 1);
    const KitFinding& f = fit->findings[0];
    CHECK(f.kind == "wall_gap");
    CHECK(f.misses == doctest::Approx(1.0).epsilon(1e-3));
    CHECK(f.needWidth == doctest::Approx(5.0).epsilon(1e-3));
    CHECK(f.closest == "wall2");
    CHECK(f.from.x == doctest::Approx(4.0f).epsilon(1e-3));
    CHECK(f.to.x == doctest::Approx(5.0f).epsilon(1e-3));
    CHECK(f.message.find("short by 1.00 m") != std::string::npos);
    CHECK(f.hint.find("add a wall piece") != std::string::npos);
    CHECK(f.brushes == std::vector<std::string>{"w"});
    // a bigger tolerance does not close a 1 m gap, and a wall piece of 1 m does
    LevelKitOptions big;
    big.tolerance = 0.5f;
    CHECK(level_kit_fit(doc, roles, {wall("wall2", 2)}, big)->findingCount == 1);
    CHECK(level_kit_fit(doc, roles, {wall("wall2", 2), wall("wall1", 1)})->findingCount == 0);
}

TEST_CASE("scale closes a small error, and without it the error stays a gap") {
    const LevelRoles roles = one_span(4.04, 3.0, {1, 0, 0}, {0, 0, 0});
    LevelDoc doc = make_level_doc();
    auto plain = level_kit_fit(doc, roles, {wall("wall2", 2)});
    REQUIRE(plain.ok());
    CHECK(plain->findingCount == 0);  // 0.04 m is inside the 0.05 m tolerance
    CHECK(plain->placements[0].scale.x == 1.0f);
    LevelKitOptions o;
    o.scale = true;
    auto scaled = level_kit_fit(doc, roles, {wall("wall2", 2)}, o);
    REQUIRE(scaled.ok());
    CHECK(scaled->findingCount == 0);
    REQUIRE(scaled->placements.size() == 2);
    CHECK(scaled->placements[0].scale.x == doctest::Approx(1.01f).epsilon(1e-3));
    // the second piece starts where the first ends
    CHECK(scaled->placements[1].position.x == doctest::Approx(2.02f).epsilon(1e-3));
}

TEST_CASE("a span at 45 degrees is placed at its own yaw and says so") {
    const double s = std::sqrt(0.5);
    const Vec3 along{float(s), 0, float(-s)};  // yaw = atan2(-along.z, along.x) = 45
    const LevelRoles roles = one_span(4.0, 3.0, along, {1, 2, 3});
    LevelDoc doc = make_level_doc();
    const KitPiece w = piece("wall2", {-1, 0, -0.2f}, {1, 3, 0.2f}, "wall");
    auto fit = level_kit_fit(doc, roles, {w});
    REQUIRE(fit.ok());
    CHECK(fit->findingCount == 0);
    REQUIRE(fit->placements.size() == 2);
    for (const KitPlacement& p : fit->placements) {
        CHECK(p.yaw == doctest::Approx(45.0));
        CHECK(p.turned);
    }
    // the prefab's front-left bottom corner (-1, 0, 0.2) lands on the span, 0 m and 2 m along it
    for (int i = 0; i < 2; ++i) {
        const KitPlacement& p = fit->placements[std::size_t(i)];
        const double a = 45.0 * 3.14159265358979323846 / 180.0;
        const double px = -1.0, pz = 0.2;
        const double wx = p.position.x + std::cos(a) * px + std::sin(a) * pz;
        const double wz = p.position.z - std::sin(a) * px + std::cos(a) * pz;
        CHECK(wx == doctest::Approx(1.0 + s * 2.0 * i).epsilon(1e-3));
        CHECK(wz == doctest::Approx(3.0 - s * 2.0 * i).epsilon(1e-3));
        CHECK(p.position.y == doctest::Approx(2.0f).epsilon(1e-3));
    }
}

TEST_CASE("a z-long wall piece is turned to run along the span") {
    const LevelRoles roles = one_span(2.0, 3.0, {1, 0, 0}, {0, 0, 0});
    LevelDoc doc = make_level_doc();
    auto fit = level_kit_fit(doc, roles, {piece("wall2z", {0, 0, 0}, {0.2f, 3, 2}, "wall")});
    REQUIRE(fit.ok());
    REQUIRE(fit->placements.size() == 1);
    CHECK(fit->placements[0].yaw == doctest::Approx(90.0));
    CHECK(fit->placements[0].position.x == doctest::Approx(0.0f).epsilon(1e-3));
    CHECK(fit->findingCount == 0);
}

TEST_CASE("walls of the wrong height, openings and corners with no piece are findings") {
    LevelRoles roles = one_span(4.0, 2.5, {1, 0, 0}, {0, 0, 0});
    LevelOpening d;
    d.door = true;
    d.uMin = 1;
    d.uMax = 2;
    d.yMin = 0;
    d.yMax = 2;
    roles.spans[0].openings.push_back(d);
    LevelDoc doc = make_level_doc();
    auto fit = level_kit_fit(doc, roles, {wall("wall2", 2), piece("door", {0, 0, -0.2f}, {0.8f, 2, 0}, "door")});
    REQUIRE(fit.ok());
    std::vector<std::string> kinds;
    for (const KitFinding& f : fit->findings) kinds.push_back(f.kind);
    CHECK(std::find(kinds.begin(), kinds.end(), "wall_height") != kinds.end());
    const auto open = std::find(kinds.begin(), kinds.end(), "opening_unfit");
    REQUIRE(open != kinds.end());
    const KitFinding& f = fit->findings[std::size_t(open - kinds.begin())];
    CHECK(f.closest == "door");
    CHECK(f.misses == doctest::Approx(0.2).epsilon(1e-2));
    CHECK(f.hint.find("add a door piece 1.00 m wide and 2.00 m high") != std::string::npos);

    // no wall piece at all is an error that teaches
    auto none = level_kit_fit(doc, roles, {piece("door", {0, 0, 0}, {1, 2, 0.2f}, "door")});
    REQUIRE_FALSE(none.ok());
    CHECK(none.error().message.find("no wall piece") != std::string::npos);
    CHECK_FALSE(none.error().hint.empty());
    LevelKitOptions bad;
    bad.tolerance = 3.0f;
    CHECK_FALSE(level_kit_fit(doc, roles, {wall("w", 2)}, bad).ok());
}

TEST_CASE("the fit is deterministic") {
    const LevelDoc doc = room_doc();
    auto roles = level_surface_roles(doc);
    REQUIRE(roles.ok());
    auto a = level_kit_fit(doc, *roles, full_kit());
    auto b = level_kit_fit(doc, *roles, full_kit());
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    REQUIRE(a->placements.size() == b->placements.size());
    for (std::size_t i = 0; i < a->placements.size(); ++i) {
        CHECK(a->placements[i].prefab == b->placements[i].prefab);
        CHECK(a->placements[i].position.x == b->placements[i].position.x);
        CHECK(a->placements[i].position.z == b->placements[i].position.z);
        CHECK(a->placements[i].yaw == b->placements[i].yaw);
    }
}

namespace {

struct Foot {
    double x0, x1, z0, z1;
};

// The ground-plan box of a placement of `kit_piece` (its box turned by the placement's yaw about y, then moved).
Foot footprint(const KitPlacement& p, const KitPiece& kp) {
    const double a = double(p.yaw) * 3.14159265358979323846 / 180.0;
    const double c = std::cos(a), s = std::sin(a);
    Foot f{1e9, -1e9, 1e9, -1e9};
    for (const double x : {double(kp.bmin.x) * p.scale.x, double(kp.bmax.x) * p.scale.x})
        for (const double z : {double(kp.bmin.z) * p.scale.z, double(kp.bmax.z) * p.scale.z}) {
            const double wx = p.position.x + c * x + s * z, wz = p.position.z - s * x + c * z;
            f.x0 = std::min(f.x0, wx);
            f.x1 = std::max(f.x1, wx);
            f.z0 = std::min(f.z0, wz);
            f.z1 = std::max(f.z1, wz);
        }
    return f;
}

double overlap_area(const Foot& a, const Foot& b) {
    const double w = std::min(a.x1, b.x1) - std::max(a.x0, b.x0), h = std::min(a.z1, b.z1) - std::max(a.z0, b.z0);
    return w > 0 && h > 0 ? w * h : 0.0;
}

// Footprints of the corner and wall placements of `fit`, and what must hold for every corner of a convex or concave joint.
void check_corners(const LevelKitResult& fit, const std::vector<KitPiece>& kit, double half, bool inner) {
    std::vector<Foot> corners, walls;
    for (const KitPlacement& p : fit.placements) {
        if (p.role == "corner") corners.push_back(footprint(p, kit[std::size_t(p.piece)]));
        if (p.role == "wall") walls.push_back(footprint(p, kit[std::size_t(p.piece)]));
    }
    REQUIRE(corners.size() == 4);
    double wallArea = 0, cornerArea = 0;
    for (const Foot& c : corners) {
        // inside the room (inner) or inside the solid block (outer), with one vertex on the level's corner
        CHECK(c.x0 >= -half - 1e-3);
        CHECK(c.x1 <= half + 1e-3);
        CHECK(c.z0 >= -half - 1e-3);
        CHECK(c.z1 <= half + 1e-3);
        CHECK((std::fabs(std::fabs(c.x0) - half) < 1e-3 || std::fabs(std::fabs(c.x1) - half) < 1e-3));
        CHECK((std::fabs(std::fabs(c.z0) - half) < 1e-3 || std::fabs(std::fabs(c.z1) - half) < 1e-3));
        cornerArea += (c.x1 - c.x0) * (c.z1 - c.z0);
        for (const Foot& w : walls) CHECK(overlap_area(c, w) < 1e-3);
        if (inner) {
            // the room side: the piece is off the wall thickness (0.2 m), a 1 x 1 m box touching two room walls
            CHECK((c.x1 - c.x0) == doctest::Approx(1.0).epsilon(1e-3));
            CHECK((c.z1 - c.z0) == doctest::Approx(1.0).epsilon(1e-3));
        }
    }
    for (const Foot& w : walls) wallArea += (w.x1 - w.x0) * (w.z1 - w.z0);
    CHECK(wallArea > 0);
    CHECK(cornerArea == doctest::Approx(4.0).epsilon(1e-3));
}

}  // namespace

TEST_CASE("the corner pieces of a room (inner corners) stand on the room side and the walls stop where they begin") {
    const LevelDoc doc = room_doc();
    auto roles = level_surface_roles(doc);
    REQUIRE(roles.ok());
    const auto kit = full_kit();
    auto fit = level_kit_fit(doc, *roles, kit);
    REQUIRE(fit.ok());
    CHECK(fit->findingCount == 0);
    check_corners(*fit, kit, 4.0, true);
    // the room's four walls are covered: 8 m each = the wall pieces of that side + the two corner arms (door wall: + the doorway)
    double covered = 0;
    for (const KitPlacement& p : fit->placements)
        if (p.role == "wall") {
            const Foot f = footprint(p, kit[std::size_t(p.piece)]);
            covered += std::max(f.x1 - f.x0, f.z1 - f.z0);
        }
    CHECK(covered ==
          doctest::Approx(4 * 6.0 - 1.0 - 0.0).epsilon(1e-2));  // 4 sides x (8 - 2 arms), less the 1 m doorway
}

TEST_CASE("the corner pieces of a block seen from outside (outer corners, exterior on) stand in the solid") {
    LevelDoc doc = make_level_doc();
    doc.brushes.push_back(brush("pillar", {0, 0, 0}, {4, 3, 4}));
    auto roles = level_surface_roles(doc);
    REQUIRE(roles.ok());
    const auto kit = full_kit();
    LevelKitOptions opt;
    opt.exterior = true;
    auto fit = level_kit_fit(doc, *roles, kit, opt);
    REQUIRE_MESSAGE(fit.ok(), (fit.ok() ? std::string() : fit.error().to_string()));
    check_corners(*fit, kit, 2.0, false);
}
