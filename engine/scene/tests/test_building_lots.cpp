// M110 P6b: lots along a road (fa/scene/model_modifiers.h, building_lots): the count per side, the frame of a lot, the lots a bend
// leaves out, the narrower last lot, determinism and the errors.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <string>
#include <vector>

#include "fa/scene/model_modifiers.h"
#include "fa/scene/spline.h"

using namespace fa;

namespace {

SplineCurve road_of(const char* points, bool closed = false, float width = 6.0f,
                    SplineSpace space = SplineSpace::Space3D) {
    return build_spline_curve(spline_points_from_json(Json::parse(points), width), closed, space, {0, 1, 0});
}

const char* kStraight = R"([{"position":[0,0,0],"mode":"corner"},{"position":[100,0,0],"mode":"corner"}])";
// A circle of radius 20 as four Bezier points (handle 0.5523 r).
const char* kCircle20 = R"([
  {"position":[20,0,0],  "mode":"bezier","tangentIn":[0,0,-11.046], "tangentOut":[0,0,11.046]},
  {"position":[0,0,20],  "mode":"bezier","tangentIn":[11.046,0,0],  "tangentOut":[-11.046,0,0]},
  {"position":[-20,0,0], "mode":"bezier","tangentIn":[0,0,11.046],  "tangentOut":[0,0,-11.046]},
  {"position":[0,0,-20], "mode":"bezier","tangentIn":[-11.046,0,0], "tangentOut":[11.046,0,0]}])";

BuildingLots lots_of(const SplineCurve& curve, const BuildingLotParams& p) {
    auto r = building_lots(curve, p);
    REQUIRE_MESSAGE(r.ok(), r.error().message);
    return r.value();
}

int count_side(const BuildingLots& l, BuildingLotSide side) {
    return int(std::count_if(l.lots.begin(), l.lots.end(), [&](const BuildingLot& x) { return x.side == side; }));
}

// How deep two convex quads overlap (negative: apart), by the separating axes of their edges.
float overlap_depth(const BuildingLot& a, const BuildingLot& b) {
    float depth = 1.0e30f;
    for (const BuildingLot* q : {&a, &b}) {
        for (int k = 0; k < 4; ++k) {
            Vec2 e = q->corners[(k + 1) % 4] - q->corners[k];
            Vec2 n{-e.y, e.x};
            const float l = std::sqrt(n.x * n.x + n.y * n.y);
            n = {n.x / l, n.y / l};
            float aMin = 1e30f, aMax = -1e30f, bMin = 1e30f, bMax = -1e30f;
            for (int c = 0; c < 4; ++c) {
                const float pa = a.corners[c].x * n.x + a.corners[c].y * n.y,
                            pb = b.corners[c].x * n.x + b.corners[c].y * n.y;
                aMin = std::min(aMin, pa);
                aMax = std::max(aMax, pa);
                bMin = std::min(bMin, pb);
                bMax = std::max(bMax, pb);
            }
            depth = std::min(depth, std::min(aMax, bMax) - std::max(aMin, bMin));
        }
    }
    return depth;
}

float area_of(const BuildingLot& l) {
    float a = 0;
    for (int k = 0; k < 4; ++k) {
        const Vec2 p = l.corners[k], q = l.corners[(k + 1) % 4];
        a += p.x * q.y - q.x * p.y;
    }
    return a * 0.5f;
}

bool same_bytes(const BuildingLots& a, const BuildingLots& b) {
    if (a.lots.size() != b.lots.size()) return false;
    return a.lots.empty() || std::memcmp(a.lots.data(), b.lots.data(), a.lots.size() * sizeof(BuildingLot)) == 0;
}

}  // namespace

TEST_CASE("building_lots: a straight road, both sides") {
    BuildingLotParams p;  // 12 x 16, setback 2, gap 1
    const BuildingLots l = lots_of(road_of(kStraight), p);
    CHECK(count_side(l, BuildingLotSide::Left) == 7);  // floor(100 / 13)
    CHECK(count_side(l, BuildingLotSide::Right) == 7);
    CHECK(l.skippedOverlap == 0);
    CHECK(l.skippedRoad == 0);
    for (const BuildingLot& a : l.lots) {
        CHECK(area_of(a) == doctest::Approx(12.0f * 16.0f).epsilon(1e-4));
        // The lot's centre is 3 m (half the road) + 2 m (the setback) + 8 m (half the depth) from the centre line.
        CHECK(std::fabs(a.position.z) == doctest::Approx(13.0f).epsilon(1e-4));
        // Local +Z faces the road.
        const Vec3 front = Mat4::rotate_y_deg(a.yaw).transform_dir({0, 0, 1});
        CHECK(front.z == doctest::Approx(a.side == BuildingLotSide::Right ? -1.0f : 1.0f).epsilon(1e-4));
        CHECK(a.position.x == doctest::Approx(6.5f + 13.0f * float(a.index)).epsilon(1e-4));
        CHECK((a.side == BuildingLotSide::Right ? a.position.z > 0 : a.position.z < 0));
    }
    for (std::size_t i = 0; i < l.lots.size(); ++i)
        for (std::size_t j = i + 1; j < l.lots.size(); ++j) CHECK(overlap_depth(l.lots[i], l.lots[j]) <= 0.001f);
}

TEST_CASE("building_lots: one side, the gap, the narrower last lot") {
    const SplineCurve road = road_of(kStraight);
    BuildingLotParams p;
    p.side = BuildingLotSide::Left;
    CHECK(count_side(lots_of(road, p), BuildingLotSide::Right) == 0);
    p.side = BuildingLotSide::Right;
    BuildingLots r = lots_of(road, p);
    CHECK(r.lots.size() == 7);
    p.minLength = 5.0f;  // 100 - 7 * 13 = 9 m left, 8 m of lot after the gap
    r = lots_of(road, p);
    REQUIRE(r.lots.size() == 8);
    CHECK(r.lots.back().width == doctest::Approx(8.0f));
    CHECK(r.lots.back().position.x == doctest::Approx(91.5f + 4.0f).epsilon(1e-4));
    p.minLength = 9.0f;  // longer than the 8 m that are left
    CHECK(lots_of(road, p).lots.size() == 7);
    p.minLength = 0.0f;
    p.gap = 0.0f;  // lots touch
    r = lots_of(road, p);
    CHECK(r.lots.size() == 8);  // floor(100 / 12)
    for (std::size_t i = 1; i < r.lots.size(); ++i) CHECK(overlap_depth(r.lots[i - 1], r.lots[i]) <= 0.001f);
}

TEST_CASE("building_lots: a tight bend leaves out the lots of its inside") {
    const SplineCurve circle = road_of(kCircle20, true);
    BuildingLotParams p;  // lots 16 m deep inside a circle of radius 20 and a road 6 m wide: they run into each other
    const BuildingLots l = lots_of(circle, p);
    const int nl = count_side(l, BuildingLotSide::Left), nr = count_side(l, BuildingLotSide::Right);
    const int cells = int(circle.length / 13.0);
    CHECK(std::max(nl, nr) == cells);  // the outside keeps every lot
    CHECK(std::min(nl, nr) < cells);
    CHECK(l.skippedOverlap + l.skippedRoad > 0);
    CHECK(l.skippedOverlap + l.skippedRoad + int(l.lots.size()) == 2 * cells);
    for (std::size_t i = 0; i < l.lots.size(); ++i)
        for (std::size_t j = i + 1; j < l.lots.size(); ++j) CHECK(overlap_depth(l.lots[i], l.lots[j]) <= 0.03f);
    // A lot never stands on the road: its corners keep 3 m from the circle.
    for (const BuildingLot& a : l.lots)
        for (int k = 0; k < 4; ++k) CHECK(std::fabs(std::hypot(a.corners[k].x, a.corners[k].y) - 20.0f) > 2.9f);
    // Small lots with a wide gap fit on both sides of the bend.
    p.lotWidth = 3.0f;
    p.lotDepth = 2.0f;
    p.gap = 2.0f;
    p.setback = 1.0f;
    const BuildingLots small = lots_of(circle, p);
    CHECK(small.skippedOverlap == 0);
    CHECK(small.skippedRoad == 0);
    CHECK(small.lots.size() == std::size_t(2 * int(circle.length / 5.0)));
}

TEST_CASE("building_lots: deterministic, the seed only changes the lot seeds") {
    const SplineCurve circle = road_of(kCircle20, true);
    BuildingLotParams p;
    p.lotDepth = 8.0f;
    const BuildingLots a = lots_of(circle, p), b = lots_of(circle, p);
    CHECK(same_bytes(a, b));
    p.seed = 99;
    const BuildingLots c = lots_of(circle, p);
    REQUIRE(c.lots.size() == a.lots.size());
    bool anyDifferent = false;
    for (std::size_t i = 0; i < a.lots.size(); ++i) {
        CHECK(a.lots[i].position.x == c.lots[i].position.x);
        CHECK(a.lots[i].yaw == c.lots[i].yaw);
        anyDifferent = anyDifferent || a.lots[i].seed != c.lots[i].seed;
    }
    CHECK(anyDifferent);
    for (std::size_t i = 0; i < a.lots.size(); ++i)
        for (std::size_t j = i + 1; j < a.lots.size(); ++j) CHECK(a.lots[i].seed != a.lots[j].seed);
}

TEST_CASE("building_lots: errors teach") {
    const SplineCurve road = road_of(kStraight);
    BuildingLotParams p;
    p.lotWidth = 0.0f;
    auto r = building_lots(road, p);
    REQUIRE(!r.ok());
    CHECK(r.error().message.find("lotWidth") != std::string::npos);
    CHECK(!r.error().hint.empty());
    p = {};
    p.gap = -1.0f;
    CHECK(!building_lots(road, p).ok());
    p = {};
    p.lotDepth = std::nanf("");
    CHECK(!building_lots(road, p).ok());
    p = {};
    r = building_lots(road_of(kStraight, false, 6.0f, SplineSpace::Space2D), p);
    REQUIRE(!r.ok());
    CHECK(r.error().message.find("2D") != std::string::npos);
    r = building_lots(road_of(R"([{"position":[0,0,0]}])"), p);
    REQUIRE(!r.ok());
    CHECK(r.error().message.find("no length") != std::string::npos);
    p.lotWidth = 0.1f;
    p.gap = 0.0f;  // 1000 lots per side on 100 m: 2000 is the cap, 1001 per side is over it
    r = building_lots(road_of(R"([{"position":[0,0,0],"mode":"corner"},{"position":[101,0,0],"mode":"corner"}])"), p);
    REQUIRE(!r.ok());
    CHECK(r.error().message.find("do not fit") != std::string::npos);
}

TEST_CASE("building_lots: a narrow road that crosses the edge of a lot, between its corners, takes the lot out") {
    // The main road runs along +X; a loop brings it back along x = 6.5 from z = 30 down to z = 14, through the outer edge of the first
    // right-hand lot (z from 2.5 to 18.5, x from 0.5 to 12.5) and ending before its centre (z = 10.5). Road 1 m wide: no corner of
    // the lot, nor its centre, is on it.
    const SplineCurve road = road_of(R"([{"position":[0,0,0],"mode":"corner"},{"position":[100,0,0],"mode":"corner"},
                    {"position":[100,0,30],"mode":"corner"},{"position":[6.5,0,30],"mode":"corner"},
                    {"position":[6.5,0,14],"mode":"corner"}])",
                                     false, 1.0f);
    BuildingLotParams p;
    p.side = BuildingLotSide::Right;
    p.setback = 2.0f;
    const BuildingLots r = lots_of(road, p);
    CHECK(r.skippedRoad >= 1);
    for (const BuildingLot& l : r.lots) CHECK(l.index != 0);
    CHECK(r.lots.size() >= 4);
}
