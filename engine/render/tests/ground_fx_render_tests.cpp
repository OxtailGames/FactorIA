// M122 on a GPU: the skid marks and wheel sprays of World::ground_fx() are drawn (the simulation half is in
// engine/runtime/tests/vehicle_feel_tests.cpp).
#include "test_util.h"

#include <cmath>
#include <memory>
#include <utility>

#include "fa/scene/ground_fx.h"
#include "fa/scene/mesh_store.h"

using namespace fa;
using namespace fa::test;

namespace {

// A camera 8 m over the origin looking straight down on a pale ground.
Entity make_yard(World& w) {
    Entity cam = make(w, "cam", {0, 8, 0});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    w.get<Transform>(cam)->rotation = {-90, 0, 0};
    w.settings().ambientLight = Color{0.8f, 0.8f, 0.8f, 1};
    Entity ground = make(w, "plane", {0, 0, 0});
    w.get<Transform>(ground)->scale = {20, 1, 20};
    auto& m = w.add<MeshRenderer>(ground);
    m.mesh = "plane";
    m.color = Color::hex(0xd0d0d0);
    return make(w, "car", {0, 0, 0});
}

// A black strip 4 m long along X and 1 m wide, as the vehicles make them.
void add_mark(World& w, Entity owner) {
    MeshInput in;
    for (const float x : {-2.0f, 2.0f})
        for (const float z : {-0.5f, 0.5f}) {
            in.positions.insert(in.positions.end(), {x, 0.02f, z});
            in.normals.insert(in.normals.end(), {0.0f, 1.0f, 0.0f});
            in.colors.insert(in.colors.end(), {0.02f, 0.02f, 0.02f, 0.9f});
            in.tangents.insert(in.tangents.end(), {1.0f, 0.0f, 0.0f, 1.0f});
        }
    in.indices = {0, 1, 3, 0, 3, 2};
    in.hasIndices = true;
    MeshSubmesh sm;
    sm.material.blend = true;
    sm.material.doubleSided = true;
    sm.count = kSubmeshToEnd;
    in.submeshes.push_back(std::move(sm));
    auto mark = std::make_unique<GroundMark>();
    mark->owner = owner;
    auto id = w.meshes().create_hidden(in);
    REQUIRE(id.ok());
    mark->mesh = *id;
    w.ground_fx().marks.push_back(std::move(mark));
}

float light(const Image& img, int x, int y) {
    const Color c = img.pixel(x, y);
    return (c.r + c.g + c.b) / 3.0f;
}

}  // namespace

TEST_CASE("ground fx: a skid mark darkens the ground under it and nothing else, and goes with its owner") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    const Entity car = make_yard(w);
    const Image before = g.render(w);
    add_mark(w, car);
    const Image after = g.render(w);
    const int cx = after.width / 2, cy = after.height / 2;
    for (const int dx : {-20, 0, 20}) CHECK(light(after, cx + dx, cy) < light(before, cx + dx, cy) - 0.25f);
    for (const int dy : {-40, 40}) CHECK(std::fabs(light(after, cx, cy + dy) - light(before, cx, cy + dy)) < 0.02f);
    w.destroy(car);
    const Image gone = g.render(w);
    CHECK(std::fabs(light(gone, cx, cy) - light(before, cx, cy)) < 0.02f);
}

TEST_CASE("ground fx: a wheel's spray is drawn") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    const Entity car = make_yard(w);
    const Image before = g.render(w);
    auto spray = std::make_unique<GroundSpray>();
    spray->owner = car;
    spray->emitter.is3D = true;
    spray->emitter.worldSpace = true;
    spray->emitter.rate = 200.0f;
    spray->emitter.speed = 0.3f;
    spray->emitter.startSize = spray->emitter.endSize = 0.6f;
    spray->emitter.startColor = spray->emitter.endColor = Color{0.05f, 0.05f, 0.05f, 1.0f};
    spray->emitter.gravity = {0, 0, 0};
    spray->state.sim.seed(7);
    ParticleEnv env;
    env.is3D = true;
    env.emitter = Mat4::trs({0, 0.5f, 0}, {0, 0, 0}, {1, 1, 1});
    for (int i = 0; i < 20; ++i) spray->state.sim.step(spray->emitter, env, 1.0f / 60.0f);
    w.ground_fx().sprays.push_back(std::move(spray));
    const Image after = g.render(w);
    CHECK(light(after, after.width / 2, after.height / 2) < light(before, after.width / 2, after.height / 2) - 0.2f);
}
