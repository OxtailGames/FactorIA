// The character guides of the Level tool (level_guides.h): which body they use, the capsule under a ceiling, the slope, the jump arc,
// the floor edge. No window and no Engine: the "level" is a function that answers rays.
#include <cmath>
#include <optional>

#include "doctest.h"
#include "fa/scene/components.h"
#include "fa/scene/level_doc.h"
#include "fa/scene/world.h"
#include "level_guides.h"
#include "surface_pick.h"

using namespace fa;
using namespace fa::editor;

namespace {

// A floor at y = 0 (for x < `floorEnd`, everywhere when it is large) and a ceiling at y = `ceiling` (none when 0).
LevelRayCast flat_level(float ceiling, float floorEnd = 1.0e9f) {
    return [=](Vec3 o, Vec3 d) -> std::optional<float> {
        std::optional<float> best;
        auto take = [&](float t) {
            if (t >= 0.0f && (!best || t < *best)) best = t;
        };
        if (std::fabs(d.y) > 1.0e-6f) {
            const float tf = (0.0f - o.y) / d.y;
            if (o.x + d.x * tf < floorEnd) take(tf);
            if (ceiling > 0.0f) take((ceiling - o.y) / d.y);
        }
        return best;
    };
}

LevelCharacterBody character(const char* name, float h, float r, float step, float slope) {
    LevelCharacterBody b;
    b.entity = name;
    b.height = h;
    b.radius = r;
    b.stepHeight = step;
    b.slopeLimit = slope;
    return b;
}

}  // namespace

TEST_CASE("level guides: the body takes each number from the document, then the guide entity, the first character, the "
          "default") {
    LevelDoc doc;
    LevelBody none = level_guide_body(doc, std::nullopt, std::nullopt);
    CHECK(none.height == doctest::Approx(1.8f));
    CHECK(none.heightFrom == LevelBodySource::Default);
    CHECK(none.jumpHeight == doctest::Approx(1.2f));
    CHECK(none.reach == doctest::Approx(4.0f));
    CHECK(none.reachFrom == LevelBodySource::Default);

    const auto first = character("Second", 1.5f, 0.3f, 0.2f, 30.0f);
    const auto guide = character("Hero", 2.0f, 0.5f, 0.4f, 50.0f);
    LevelBody b = level_guide_body(doc, std::nullopt, first);
    CHECK(b.height == doctest::Approx(1.5f));
    CHECK(b.heightFrom == LevelBodySource::FirstCharacter);
    b = level_guide_body(doc, guide, first);
    CHECK(b.height == doctest::Approx(2.0f));
    CHECK(b.heightFrom == LevelBodySource::GuideEntity);
    CHECK(b.guideEntity == "Hero");

    LevelGuides g;
    g.height = 1.1f;
    g.jumpHeight = 2.5f;
    g.reach = 7.0f;
    doc.guides = g;
    b = level_guide_body(doc, guide, first);
    CHECK(b.height == doctest::Approx(1.1f));
    CHECK(b.heightFrom == LevelBodySource::Document);
    CHECK(b.radius == doctest::Approx(0.5f));  // not in the document: the guide entity's
    CHECK(b.radiusFrom == LevelBodySource::GuideEntity);
    CHECK(b.jumpHeight == doctest::Approx(2.5f));
    CHECK(b.reach == doctest::Approx(7.0f));
    CHECK(b.jumpHeightFrom == LevelBodySource::Document);
    CHECK(level_body_source_text(b, b.radiusFrom).find("Hero") != std::string::npos);

    const LevelCheckOptions o = level_check_options_for(b);
    CHECK(o.height == doctest::Approx(1.1f));
    CHECK(o.radius == doctest::Approx(0.5f));
    CHECK(o.reach == doctest::Approx(7.0f));
}

TEST_CASE("level guides: a character outside the ranges of level.check is clamped") {
    const auto wild = character("Giant", 500.0f, 0.0f, -1.0f, 120.0f);
    const LevelBody b = level_guide_body(LevelDoc{}, wild, std::nullopt);
    CHECK(b.height == doctest::Approx(100.0f));
    CHECK(b.radius == doctest::Approx(0.01f));
    CHECK(b.stepHeight == doctest::Approx(0.01f));
    CHECK(b.slopeLimit == doctest::Approx(89.0f));
}

TEST_CASE("level guides: level_set_guide changes one number, clamps it and clears an optional one") {
    LevelDoc doc;
    LevelDoc a = level_set_guide(doc, "height", 2.2f);
    REQUIRE(a.guides.has_value());
    CHECK(*a.guides->height == doctest::Approx(2.2f));
    CHECK(a.guides->jumpHeight == doctest::Approx(1.2f));
    CHECK_FALSE(doc.guides.has_value());  // the input is untouched
    a = level_set_guide(a, "reach", 500.0f);
    CHECK(a.guides->reach == doctest::Approx(100.0f));
    a = level_set_guide(a, "slopeLimit", 0.0f);
    CHECK(*a.guides->slopeLimit == doctest::Approx(0.1f));
    a = level_set_guide(a, "height", std::nullopt);
    CHECK_FALSE(a.guides->height.has_value());
    a = level_set_guide(a, "jumpHeight", std::nullopt);  // a required number keeps its value
    CHECK(a.guides->jumpHeight == doctest::Approx(1.2f));
}

TEST_CASE("level guides: the capsule fits under a 2 m ceiling and not under a 1.5 m one") {
    LevelBody body;  // 1.8 high, 0.4 radius
    const Vec3 feet{0, 0, 0};
    const LevelCapsuleFit open = level_capsule_fit(flat_level(0.0f), feet, body);
    CHECK(open.fits);
    CHECK(open.headroom == doctest::Approx(1.8f));
    const LevelCapsuleFit roomy = level_capsule_fit(flat_level(2.0f), feet, body);
    CHECK(roomy.fits);
    CHECK(roomy.headroom == doctest::Approx(2.0f).epsilon(0.01));
    const LevelCapsuleFit low = level_capsule_fit(flat_level(1.5f), feet, body);
    CHECK_FALSE(low.fits);
    CHECK(low.headroom == doctest::Approx(1.5f).epsilon(0.01));
    CHECK(low.blockedAt.y == doctest::Approx(1.5f).epsilon(0.01));
}

TEST_CASE("level guides: a low ceiling over one side of the footprint stops the capsule") {
    // A ceiling at 1.5 m only where x > 0.2: the centre ray is clear, the +x ray (0.36 m out) is blocked.
    LevelRayCast cast = [](Vec3 o, Vec3 d) -> std::optional<float> {
        if (d.y > 0.5f && o.x > 0.2f) return 1.5f - o.y;
        if (d.y < -0.5f) return o.y;  // the floor at 0
        return std::nullopt;
    };
    CHECK_FALSE(level_capsule_fit(cast, Vec3{0, 0, 0}, LevelBody{}).fits);
    LevelBody thin;
    thin.radius = 0.1f;  // the footprint stays under x = 0.2
    CHECK(level_capsule_fit(cast, Vec3{0, 0, 0}, thin).fits);
}

TEST_CASE("level guides: the capsule wireframe is a closed shape of the right height and width") {
    const auto lines = level_capsule_lines(Vec3{1, 2, 3}, 1.8f, 0.4f, 16);
    REQUIRE_FALSE(lines.empty());
    float lo = 1.0e9f, hi = -1.0e9f, xlo = 1.0e9f, xhi = -1.0e9f;
    for (const LevelSegment& s : lines)
        for (const Vec3& p : {s.a, s.b}) {
            lo = std::min(lo, p.y);
            hi = std::max(hi, p.y);
            xlo = std::min(xlo, p.x);
            xhi = std::max(xhi, p.x);
        }
    CHECK(lo == doctest::Approx(2.0f).epsilon(0.001));
    CHECK(hi == doctest::Approx(3.8f).epsilon(0.001));
    CHECK(xhi - xlo == doctest::Approx(0.8f).epsilon(0.01));
    // a capsule shorter than its diameter does not blow up
    CHECK_FALSE(level_capsule_lines(Vec3{0, 0, 0}, 0.2f, 0.5f).empty());
}

TEST_CASE("level guides: the slope of a normal against a limit") {
    CHECK(level_slope_degrees(Vec3{0, 1, 0}) == doctest::Approx(0.0f));
    CHECK(level_slope_degrees(Vec3{1, 0, 0}) == doctest::Approx(90.0f));
    CHECK(level_slope_degrees(Vec3{0, 0, 0}) == doctest::Approx(90.0f));
    CHECK(level_slope_degrees(Vec3{1, 1, 0}) == doctest::Approx(45.0f).epsilon(0.001));
    CHECK(level_slope_walkable(Vec3{1, 1, 0}, 46.0f));
    CHECK_FALSE(level_slope_walkable(Vec3{1, 1, 0}, 44.0f));
    CHECK_FALSE(level_slope_walkable(Vec3{0, -1, 0}, 45.0f));  // a ceiling
}

TEST_CASE("level guides: the jump arc peaks at the jump height halfway and lands at the reach") {
    const auto arc = level_jump_arc(Vec3{1, 2, 3}, Vec3{0, 0, 1}, 1.2f, 4.0f, 24);
    REQUIRE(arc.size() == 25);
    CHECK(arc.front().z == doctest::Approx(3.0f));
    CHECK(arc.front().y == doctest::Approx(2.0f));
    CHECK(arc[12].z == doctest::Approx(5.0f));
    CHECK(arc[12].y == doctest::Approx(3.2f));
    CHECK(arc.back().z == doctest::Approx(7.0f));
    CHECK(arc.back().y == doctest::Approx(2.0f).epsilon(0.001));
    for (const Vec3& p : arc) CHECK(p.y <= 3.2f + 1.0e-4f);
}

TEST_CASE("level guides: the floor edge is where the floor ends, and a wall ends the search") {
    const LevelRayCast ledge = flat_level(0.0f, 3.0f);  // floor for x < 3
    const auto e = level_find_floor_edge(ledge, Vec3{0, 0, 0}, Vec3{1, 0, 0}, 10.0f, 0.3f);
    REQUIRE(e.has_value());
    CHECK(e->point.x == doctest::Approx(3.0f).epsilon(0.07));
    CHECK(e->point.y == doctest::Approx(0.0f));
    CHECK_FALSE(
        level_find_floor_edge(flat_level(0.0f), Vec3{0, 0, 0}, Vec3{1, 0, 0}, 10.0f, 0.3f).has_value());  // no edge
    // a wall at x = 2 (a horizontal ray along +x meets it)
    LevelRayCast walled = [](Vec3 o, Vec3 d) -> std::optional<float> {
        if (d.y < -0.5f) return o.x < 6.0f ? std::optional<float>(o.y) : std::nullopt;
        if (d.x > 0.5f && o.x < 2.0f) return 2.0f - o.x;
        return std::nullopt;
    };
    CHECK_FALSE(level_find_floor_edge(walled, Vec3{0, 0, 0}, Vec3{1, 0, 0}, 10.0f, 0.3f).has_value());
}

TEST_CASE("level guides: the origin of a character sits above its feet, and the yaw faces a direction") {
    CHECK(level_character_origin_height(1.8f, 0.0f, 1.0f) == doctest::Approx(0.9f));  // centred on the origin
    CHECK(level_character_origin_height(1.8f, 0.9f, 1.0f) == doctest::Approx(0.0f));  // origin at the feet
    CHECK(level_character_origin_height(1.8f, 0.0f, 2.0f) == doctest::Approx(1.8f));
    CHECK(level_yaw_for_direction(Vec3{0, 0, -1}) == doctest::Approx(0.0f).epsilon(0.001));
    CHECK(level_yaw_for_direction(Vec3{-1, 0, 0}) == doctest::Approx(90.0f));
    CHECK(level_yaw_for_direction(Vec3{0, -1, 0}, 33.0f) == doctest::Approx(33.0f));
}

TEST_CASE("surface pick: a ray meets the surface of a mesh entity and the normal faces the ray") {
    World world;
    const Entity floor = world.create("Floor");
    MeshRenderer mr;
    mr.mesh = "cube";
    world.set<MeshRenderer>(floor, mr);
    Transform* t = world.get<Transform>(floor);
    REQUIRE(t != nullptr);
    t->position = Vec3{0, -0.5f, 0};
    t->scale = Vec3{10, 1, 10};
    const SurfaceScene scene = collect_surface_scene(world, kNullEntity);
    REQUIRE(scene.items.size() == 1);
    const auto hit = cast_surface_scene(scene, Vec3{1, 5, 1}, Vec3{0, -1, 0});
    REQUIRE(hit.has_value());
    CHECK(hit->point.y == doctest::Approx(0.0f).epsilon(0.001));
    CHECK(hit->normal.y == doctest::Approx(1.0f));
    CHECK(hit->entity == floor);
    CHECK_FALSE(cast_surface_scene(scene, Vec3{50, 5, 1}, Vec3{0, -1, 0}).has_value());
    // from below the normal turns to face the ray
    const auto under = cast_surface_scene(scene, Vec3{1, -5, 1}, Vec3{0, 1, 0});
    REQUIRE(under.has_value());
    CHECK(under->normal.y == doctest::Approx(-1.0f));
    // an inactive entity is not in the scene
    world.set_active(floor, false);
    CHECK(collect_surface_scene(world, kNullEntity).items.empty());
}
