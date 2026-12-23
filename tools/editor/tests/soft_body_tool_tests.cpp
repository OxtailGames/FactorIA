// The soft body tool's maths (soft_body_tool_model.h): what the mouse is over, the edits of the outline and what keeps the rest
// of the entity in place. No window, renderer or ImGui.
#include <cmath>
#include <limits>

#include "doctest.h"
#include "fa/scene/world.h"
#include "soft_body_tool_model.h"

using namespace fa;
using namespace fa::editor;

namespace {

std::vector<Vec2> square() { return {{-10, -10}, {10, -10}, {10, 10}, {-10, 10}}; }

}  // namespace

TEST_CASE("soft body tool: points are hit before edges") {
    const std::vector<Vec2> s = square();
    SoftToolHit h = soft_tool_hit(s, {-9, -8}, 7);
    CHECK(h.kind == SoftToolHitKind::Point);
    CHECK(h.index == 0);
    CHECK(h.at == Vec2{-10, -10});
    h = soft_tool_hit(s, {12, 1}, 7);
    CHECK(h.kind == SoftToolHitKind::Edge);
    CHECK(h.index == 1);
    CHECK(h.at == Vec2{10, 1});
    h = soft_tool_hit(s, {-11, 0}, 7);  // the closing edge
    CHECK(h.kind == SoftToolHitKind::Edge);
    CHECK(h.index == 3);
    CHECK_FALSE(soft_tool_hit(s, {0, 0}, 7));
}

TEST_CASE("soft body tool: move, insert and remove keep a usable outline") {
    const auto moved = soft_tool_move(square(), 2, {20.004f, 15.0f});
    REQUIRE(moved);
    CHECK((*moved)[2] == Vec2{20.0f, 15.0f});
    const auto inserted = soft_tool_insert(square(), 3, {-12, 0});
    REQUIRE(inserted);
    REQUIRE(inserted->size() == 5);
    CHECK((*inserted)[4] == Vec2{-12, 0});  // after the last point: on the closing edge
    const auto removed = soft_tool_remove(square(), 0);
    REQUIRE(removed);
    CHECK(removed->size() == 3);
    CHECK_FALSE(soft_tool_remove(*removed, 0));         // at least 3 points
    CHECK_FALSE(soft_tool_move(*removed, 0, {0, 10}));  // all on one line: no area
    CHECK_FALSE(soft_tool_move(square(), 0, {std::numeric_limits<float>::quiet_NaN(), 0}));
    CHECK_FALSE(soft_tool_move(square(), 9, {0, 0}));
    std::vector<Vec2> full;
    for (int i = 0; i < kSoftBody2DMaxPoints; ++i)
        full.push_back({std::cos(float(i) * 0.098f) * 100, std::sin(float(i) * 0.098f) * 100});
    CHECK_FALSE(soft_tool_insert(full, 0, {100, 1}));
    CHECK(soft_tool_flat(square()).size() == 8);
}

TEST_CASE("soft body tool: a ready shape gives its outline, a polygon its own order") {
    SoftBody2D body;
    body.shape = SoftBody2DShape::Box;
    body.size = {40, 20};
    body.pointCount = 12;
    CHECK(soft_tool_points(body).size() == 12);
    body.shape = SoftBody2DShape::Polygon;
    const std::vector<float> flat{0, 0, 0, 10, 10, 0};  // clockwise: kept as written
    body.points.assign(flat);
    const std::vector<Vec2> pts = soft_tool_points(body);
    REQUIRE(pts.size() == 3);
    CHECK(pts[1] == Vec2{0, 10});
    CHECK(soft_tool_mean(pts).x == doctest::Approx(10.0 / 3));
}

TEST_CASE("soft body tool: what moves so that nothing moves") {
    Transform t;
    t.position = {100, 50, 2};
    t.rotation = {0, 0, 90};
    t.scale = {2, 1, 1};
    const Vec3 at = soft_tool_position(t, {3, 4});  // scaled to (6, 4), turned to (-4, 6)
    CHECK(at.x == doctest::Approx(96));
    CHECK(at.y == doctest::Approx(56));
    CHECK(at.z == 2.0f);
    const Vec2 pivot = soft_tool_pivot({0.5f, 0.5f}, {40, 20}, {4, -5});
    CHECK(pivot.x == doctest::Approx(0.6));
    CHECK(pivot.y == doctest::Approx(0.25));
    const std::vector<Vec2> s = square();
    CHECK(soft_tool_contains(s, {0, 0}));
    CHECK_FALSE(soft_tool_contains(s, {11, 0}));
}

TEST_CASE("soft body tool: the outline in the world follows the transform") {
    World w;
    const Entity e = w.create("blob");
    CHECK(soft_body_world_outline(w, e).empty());
    SoftBody2D& body = w.add<SoftBody2D>(e);
    body.shape = SoftBody2DShape::Box;
    body.size = {20, 10};
    w.get<Transform>(e)->position = {100, 40, 0};
    const std::vector<Vec2> outline = soft_body_world_outline(w, e);
    REQUIRE_FALSE(outline.empty());
    CHECK(soft_tool_contains(outline, {108, 43}));
    CHECK_FALSE(soft_tool_contains(outline, {112, 40}));
}
