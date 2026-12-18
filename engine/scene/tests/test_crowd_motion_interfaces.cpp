// M115 package P0: the Crowd and MotionMatcher components (registered, saved, runtime dropped), the crowd hand-off to the renderer
// and the layout of the motion feature. The systems themselves come with the later packages.
#include <doctest.h>

#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/reflect.h"
#include "fa/scene/anim3d_motion_db.h"
#include "fa/scene/crowd_render.h"
#include "fa/scene/motion_match.h"
#include "fa/scene/serialize.h"

using namespace fa;

namespace {

bool components_available() {
    ensure_builtin_components();
    return TypeRegistry::global().find("Crowd") != nullptr && TypeRegistry::global().find("MotionMatcher") != nullptr;
}

// Three agents in the order the test wants to find them: a live one, a culled one and a free slot.
void fill_agents(Crowd& c, float x) {
    CrowdRuntime& rt = c.rt;
    rt.position = {Vec3{x, 0, 0}, Vec3{x + 1, 0, 0}, Vec3{x + 2, 0, 0}, Vec3{x + 3, 0, 0}};
    rt.velocity.assign(4, Vec3{0, 0, 1});
    rt.facing = {0.0f, 0.5f, 1.0f, 1.5f};
    rt.phase = {0.1f, 0.2f, 0.3f, 0.4f};
    rt.clipIndex = {0, 1, 2, 1};
    rt.tint = {0xFFFFFFu, 0x102030u, 0xFFFFFFu, 0x405060u};
    rt.tier = {CrowdTier::Full, CrowdTier::Culled, CrowdTier::Baked, CrowdTier::Impostor};
    rt.alive = {1, 1, 0, 1};
}

}  // namespace

TEST_CASE("Crowd and MotionMatcher: registered under Mesh3D with a doc on every field") {
    if (!components_available()) return;  // a playable tree leaves both out: fa_test_scene_playable checks that half
    for (const char* name : {"Crowd", "MotionMatcher"}) {
        const TypeInfo* t = TypeRegistry::global().find(name);
        REQUIRE(t);
        CHECK_FALSE(t->doc.empty());
        for (const FieldInfo& f : t->fields) CHECK_MESSAGE(!f.doc.empty(), name, ".", f.name, " has no doc string");
    }
}

TEST_CASE("Crowd: the scene JSON keeps the configuration and drops the runtime data") {
    if (!components_available()) return;
    World a;
    const Entity e = a.create("crowd");
    Crowd& c = a.add<Crowd>(e);
    c.model = "models/person.glb";
    c.clips = Json::parse(R"({"idle":"Idle","walk":"Walk","run":"Run"})");
    c.count = 250;
    c.spawnArea = Json::parse(R"({"min":[-5,0,-5],"max":[5,0,5]})");
    c.goal = Vec3{20, 0, 3};
    c.goals = Json::parse("[[1,0,2],[3,0,4]]");
    c.maxNeighbours = 5;
    c.seed = 77;
    c.tint = 0.25f;
    fill_agents(c, 0.0f);

    const Json saved = save_scene(a);
    const Json& j = saved["entities"][0]["components"]["Crowd"];
    CHECK(j["model"] == "models/person.glb");
    CHECK(j["count"] == 250);
    CHECK(j["clips"]["walk"] == "Walk");
    CHECK(j["goals"].size() == 2);
    CHECK_FALSE(j.contains("rt"));
    CHECK_FALSE(j.contains("position"));
    CHECK_FALSE(j.contains("alive"));

    World b;
    REQUIRE(load_scene(b, saved, "crowd").ok());
    const Crowd* r = b.get<Crowd>(b.entities_with<Crowd>().at(0));
    REQUIRE(r);
    CHECK(r->count == 250);
    CHECK(r->maxNeighbours == 5);
    CHECK(r->seed == 77);
    CHECK(r->goal.x == doctest::Approx(20.0f));
    CHECK(r->spawnArea["max"][2] == 5);
    CHECK(r->rt.position.empty());
    CHECK(r->rt.version == 0);
    CHECK(save_scene(b) == saved);
}

TEST_CASE("MotionMatcher: the scene JSON keeps the configuration and drops the runtime data") {
    if (!components_available()) return;
    World a;
    const Entity e = a.create("hero");
    MotionMatcher& m = a.add<MotionMatcher>(e);
    m.database = "anim/hero.motiondb.json";
    m.weights = Json::parse(R"({"trajectory":2,"feet":0.5})");
    m.searchInterval = 0.25f;
    m.blendTime = 0.5f;
    m.footLock = false;
    m.followController = false;
    m.desiredVelocity = Vec3{1, 0, 2};
    m.desiredFacing = 0.5f;
    m.mirror = false;
    m.rt.entry = 12;
    m.rt.costTotal = 3.0f;

    const Json saved = save_scene(a);
    const Json& j = saved["entities"][0]["components"]["MotionMatcher"];
    CHECK(j["database"] == "anim/hero.motiondb.json");
    CHECK(j["weights"]["trajectory"] == 2);
    CHECK(j["footLock"] == false);
    CHECK(j["mirror"] == false);
    CHECK_FALSE(j.contains("rt"));
    CHECK_FALSE(j.contains("entry"));

    World b;
    REQUIRE(load_scene(b, saved, "mm").ok());
    const MotionMatcher* r = b.get<MotionMatcher>(b.entities_with<MotionMatcher>().at(0));
    REQUIRE(r);
    CHECK(r->searchInterval == doctest::Approx(0.25f));
    CHECK(r->blendTime == doctest::Approx(0.5f));
    CHECK(r->desiredVelocity.z == doctest::Approx(2.0f));
    CHECK(r->rt.entry == -1);
    CHECK(save_scene(b) == saved);
}

TEST_CASE("Crowd: a value out of its range is refused with the field named") {
    if (!components_available()) return;
    const TypeInfo& t = *TypeRegistry::global().find("Crowd");
    Crowd c;
    const Result<void> r = object_patch_from_json(t, &c, Json::parse(R"({"count": 100001})"));
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("count") != std::string::npos);
    CHECK(c.count == 0);
}

TEST_CASE("collect_crowd_instances: live agents that are drawn, by entity then by agent index") {
    if (!components_available()) return;
    World w;
    const Entity first = w.create("first");
    const Entity second = w.create("second");
    // The second Crowd is added first: the order of the list is by entity, not by insertion.
    fill_agents(w.add<Crowd>(second), 100.0f);
    fill_agents(w.add<Crowd>(first), 0.0f);

    std::vector<CrowdInstance> out;
    collect_crowd_instances(w, out);
    REQUIRE(out.size() == 4);  // 2 per crowd: the culled agent and the free slot are left out
    CHECK(out[0].position.x == doctest::Approx(0.0f));
    CHECK(out[0].tier == 0);
    CHECK(out[0].crowd == first);  // each instance names its Crowd: crowds of different models share the list
    CHECK(out[2].crowd == second);
    CHECK(out[1].position.x == doctest::Approx(3.0f));
    CHECK(out[1].tier == 2);
    CHECK(out[1].tint == 0x405060u);
    CHECK(out[1].clipIndex == 1);
    CHECK(out[1].clipTime == doctest::Approx(0.4f));
    CHECK(out[1].yaw == doctest::Approx(1.5f));
    CHECK(out[2].position.x == doctest::Approx(100.0f));
    CHECK(out[3].position.x == doctest::Approx(103.0f));

    collect_crowd_instances(w, out);  // appends: nothing is cleared
    CHECK(out.size() == 8);
}

TEST_CASE("collect_crowd_instances: vectors of different sizes never read past the shortest") {
    if (!components_available()) return;
    World w;
    Crowd& c = w.add<Crowd>(w.create("c"));
    fill_agents(c, 0.0f);
    c.rt.alive.resize(1);  // a damaged runtime: one live flag for four positions
    std::vector<CrowdInstance> out;
    collect_crowd_instances(w, out);
    CHECK(out.size() == 1);
}

TEST_CASE("motion feature: 27 floats, trajectory then feet then hips") {
    static_assert(kMotionFeatureFloats == 27);
    const MotionDb db;
    for (float s : db.scale) CHECK(s == 1.0f);  // an empty database compares raw distances
    static_assert(sizeof(MotionFeature) == 27 * sizeof(float));
    MotionFeature f;
    for (std::size_t i = 0; i < f.trajectory.size(); ++i) f.trajectory[i] = static_cast<float>(i);
    for (std::size_t i = 0; i < f.feet.size(); ++i) f.feet[i] = static_cast<float>(100 + i);
    for (std::size_t i = 0; i < f.hips.size(); ++i) f.hips[i] = static_cast<float>(200 + i);
    const auto flat = f.flat();
    CHECK(flat[0] == 0.0f);
    CHECK(flat[11] == 11.0f);
    CHECK(flat[12] == 100.0f);
    CHECK(flat[23] == 111.0f);
    CHECK(flat[24] == 200.0f);
    CHECK(flat[26] == 202.0f);
    const MotionFeature back = MotionFeature::from_flat(flat);
    CHECK(back.trajectory == f.trajectory);
    CHECK(back.feet == f.feet);
    CHECK(back.hips == f.hips);
    CHECK(kMotionTrajectoryTimes.size() * 4 == kMotionTrajectoryFloats);
}
