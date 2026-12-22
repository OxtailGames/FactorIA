// SoftBody2D in scenes (soft_body2d.cpp, serialize.cpp): save and load, what a scene may not hold, the state hash and the
// floating origin. The simulation is tested in engine/physics/tests/test_soft_body2d.cpp.
#include <doctest.h>

#include <string>

#include "fa/scene/bones2d.h"
#include "fa/scene/bounds.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/soft_body2d.h"
#include "fa/scene/soft_body2d_draw.h"
#include "fa/scene/state_hash.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

Json soft_scene(const char* components) {
    return Json::parse(
        std::string(R"({"format": "factoria.scene/1", "entities": [{"id": "blob", "name": "blob", "components": )") +
        components + "}]}");
}

bool mentions(const LoadReport& report, const std::string& pointer, const std::string& text) {
    for (const LoadMessage& m : report.messages)
        if (m.pointer.find(pointer) != std::string::npos && (m.message + " " + m.hint).find(text) != std::string::npos)
            return true;
    return false;
}

}  // namespace

TEST_CASE("SoftBody2D is saved and loaded with its dents and velocity") {
    World w;
    const Entity e = w.create("blob", "blob");
    SoftBody2D& body = w.add<SoftBody2D>(e);
    body.preset = SoftBody2DPreset::Slime;
    body.shape = SoftBody2DShape::Polygon;
    const float square[] = {-20, -20, 20, -20, 20, 20, -20, 20};
    body.points.assign(square, 8);
    body.velocity = {30, -40};
    const float dents[] = {0, 0, 0, 0, -2, -3, 0, 0};
    body.dents.assign(dents, 8);
    body.stiffness = 0.75f;
    body.layer = 3;
    body.rt.points = {{1, 2}};  // runtime state is not part of a scene

    const Json saved = save_scene(w);
    CHECK(saved.dump().find("\"rt\"") == std::string::npos);
    World other;
    const LoadReport report = load_scene(other, saved, "<memory>");
    CHECK_MESSAGE(report.ok(), report.summary());
    const Entity loaded = other.find("blob");
    REQUIRE(other.has<SoftBody2D>(loaded));
    const SoftBody2D& read = *other.get<SoftBody2D>(loaded);
    CHECK(read.preset == SoftBody2DPreset::Slime);
    CHECK(read.shape == SoftBody2DShape::Polygon);
    CHECK(read.points.size() == 8);
    CHECK(read.dents.size() == 8);
    CHECK(read.dents.data()[5] == -3.0f);
    CHECK(read.velocity.x == 30.0f);
    CHECK(read.stiffness == 0.75f);
    CHECK(read.layer == 3);
    CHECK_FALSE(read.rt.built());
}

TEST_CASE("SoftBody2D refuses a second body on its entity and a joint") {
    for (const char* other : {"RigidBody2D", "Collider2D", "Joint2D"}) {
        World w;
        const std::string components = std::string(R"({"SoftBody2D": {}, ")") + other + "\": {}}";
        const LoadReport report = load_scene(w, soft_scene(components.c_str()), "<memory>");
        CHECK_FALSE(report.ok());
        CHECK_MESSAGE(mentions(report, std::string("/components/") + other, "Remove"), report.summary());
    }
}

TEST_CASE("SoftBody2D outlines that cannot be used are reported with their pointer") {
    World w;
    const LoadReport report = load_scene(
        w, soft_scene(R"({"SoftBody2D": {"shape": "polygon", "points": [-10, -10, 10, 10, 10, -10, -10, 30]}})"),
        "<memory>");
    CHECK_MESSAGE(mentions(report, "/components/SoftBody2D/points", "cross"), report.summary());
}

TEST_CASE("SoftBody2D runtime state is hashed") {
    World w;
    const Entity e = w.create("blob", "blob");
    SoftBody2D& body = w.add<SoftBody2D>(e);
    body.rt.points = {{0, 0}, {10, 0}, {0, 10}};
    body.rt.velocities = {{0, 0}, {0, 0}, {0, 0}};
    const std::uint64_t before = world_state_hash(w).hash;
    CHECK(world_state_hash(w).hash == before);
    body.rt.points[1].x = 11;
    CHECK(world_state_hash(w).hash != before);
}

TEST_CASE("SoftBody2D runtime state moves with the floating origin") {
    World w;
    const Entity e = w.create("blob", "blob");
    SoftBody2D& body = w.add<SoftBody2D>(e);
    body.rt.points = {{1024, 0}, {1034, 0}, {1024, 10}};
    body.rt.previous = body.rt.points;
    body.rt.center = {1027, 3};
    w.rebase({1024, 0, 0});
    const SoftBody2DRuntime& rt = w.get<SoftBody2D>(e)->rt;
    CHECK(rt.points[0].x == 0.0f);
    CHECK(rt.previous[1].x == 10.0f);
    CHECK(rt.center.x == 3.0f);
}

namespace {

// A 64 x 64 square body at `position`, its points in the order written.
Entity square_body(World& w, Vec2 position = {}) {
    const Entity e = w.create("blob", "blob");
    w.get<Transform>(e)->position = {position.x, position.y, 0};
    SoftBody2D& body = w.add<SoftBody2D>(e);
    body.shape = SoftBody2DShape::Polygon;
    const float square[] = {-32, -32, 32, -32, 32, 32, -32, 32};
    body.points.assign(square, 8);
    return e;
}

// What the simulation would leave after building the body where it is.
void build_runtime(World& w, Entity e) {
    SoftBody2D& body = *w.get<SoftBody2D>(e);
    const Vec3 at = w.get<Transform>(e)->position;
    SoftBody2DRuntime& rt = body.rt;
    rt.owner = e.bits();
    rt.rest = soft_body2d_outline(body);
    rt.plastic = rt.rest;
    rt.center = rt.previousCenter = {at.x, at.y};
    rt.points.clear();
    for (const Vec2& p : rt.rest) rt.points.push_back(rt.center + p);
    rt.previous = rt.points;
    rt.velocities.assign(rt.points.size(), Vec2{});
    rt.lastPos = at;
}

}  // namespace

TEST_CASE("SoftBody2D drawing: a point's weights give the point back, inside the outline and on it") {
    const std::vector<Vec2> shape = {{-30, -30}, {30, -30}, {30, 30}, {0, 0}, {-30, 30}};  // concave
    for (const Vec2 p : {Vec2{0, -15}, Vec2{-20, 10}, Vec2{30, 0}, Vec2{0, 0}, Vec2{-30, -30}}) {
        float weights[5] = {};
        soft_body2d_weights(shape, p, weights);
        float sum = 0;
        Vec2 back{};
        for (std::size_t i = 0; i < shape.size(); ++i) {
            sum += weights[i];
            back += shape[i] * weights[i];
        }
        CHECK(sum == doctest::Approx(1.0f).epsilon(0.001));
        CHECK(back.x == doctest::Approx(p.x).epsilon(0.001));
        CHECK(back.y == doctest::Approx(p.y).epsilon(0.001));
    }
}

TEST_CASE("SoftBody2D drawing: at rest from the fields, then the runtime's points, blended from the step before") {
    World w;
    const Entity e = square_body(w, {100, 50});
    const SoftBody2D& body = *w.get<SoftBody2D>(e);
    SoftBody2DPose pose;
    REQUIRE(soft_body2d_pose(w, e, body, 1.0f, pose));
    CHECK_FALSE(pose.deformed);
    CHECK(pose.now.size() == 4);
    CHECK(pose.now[2].x == 32.0f);

    build_runtime(w, e);
    SoftBody2DRuntime& rt = w.get<SoftBody2D>(e)->rt;
    rt.points[2].y += 20;  // one corner pulled up during the latest step
    REQUIRE(soft_body2d_pose(w, e, body, 1.0f, pose));
    CHECK(pose.deformed);
    CHECK(pose.now[2].y == doctest::Approx(52.0f));
    CHECK(pose.rest[2].y == doctest::Approx(32.0f));
    REQUIRE(soft_body2d_pose(w, e, body, 0.25f, pose));
    CHECK(pose.now[2].y == doctest::Approx(37.0f));

    // A teleport since the last step moves the drawn body whole: nothing is smeared from where it was.
    w.get<Transform>(e)->position = {500, 50, 0};
    REQUIRE(soft_body2d_pose(w, e, body, 0.25f, pose));
    CHECK(pose.now[0].x == doctest::Approx(-32.0f));
    CHECK(pose.now[2].y == doctest::Approx(52.0f));
    w.get<Transform>(e)->position = {100, 50, 0};

    // Fields that no longer match the built body (an edit): drawn from the fields.
    w.get<Transform>(e)->scale = {2, 2, 1};
    REQUIRE(soft_body2d_pose(w, e, body, 1.0f, pose));
    CHECK_FALSE(pose.deformed);
}

TEST_CASE("SoftBody2D drawing: a sprite's mesh and the bounds follow the points") {
    World w;
    const Entity e = square_body(w);
    Sprite& s = w.add<Sprite>(e);
    s.size = {64, 64};
    s.meshColumns = 2;
    s.meshRows = 2;
    const SkinBox box{-32, -32, 32, 32};
    SkinMesh mesh;
    std::string problem;
    CHECK_FALSE(build_skin_mesh(w, e, s, box, mesh, &problem));  // at rest the plain sprite is drawn
    CHECK(problem.empty());
    Rect rest = *entity_world_rect(w, e);
    CHECK(rest.h == doctest::Approx(64.0f));

    w.get<SoftBody2D>(e)->dents.assign(std::vector<float>{0, 0, 0, 0, 0, 20, 0, 20}.data(), 8);
    REQUIRE(build_skin_mesh(w, e, s, box, mesh, &problem));
    REQUIRE(mesh.position.size() == 9);
    CHECK(mesh.quads.size() == 4);
    CHECK(mesh.position[0].y == doctest::Approx(52.0f));   // top row
    CHECK(mesh.position[4].y == doctest::Approx(10.0f));   // the middle moves half of it
    CHECK(mesh.position[7].y == doctest::Approx(-32.0f));  // the bottom stays
    CHECK(mesh.uv[0].y == 0.0f);
    Rect bent = *entity_world_rect(w, e);
    CHECK(bent.y == doctest::Approx(rest.y));
    CHECK(bent.h == doctest::Approx(84.0f));

    w.remove<Sprite>(e);
    w.add<Shape2D>(e).size = {8, 8};  // the shape's own size is not what is drawn
    Rect shape = *entity_world_rect(w, e);
    CHECK(shape.w == doctest::Approx(64.0f));
    CHECK(shape.h == doctest::Approx(84.0f));
}
