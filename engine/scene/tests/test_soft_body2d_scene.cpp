// SoftBody2D in scenes (soft_body2d.cpp, serialize.cpp): save and load, what a scene may not hold, the state hash and the
// floating origin. The simulation is tested in engine/physics/tests/test_soft_body2d.cpp.
#include <doctest.h>

#include <string>

#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/soft_body2d.h"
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
