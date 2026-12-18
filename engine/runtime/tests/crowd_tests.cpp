// The crowd system through the whole engine (docs/NAVIGATION.md, "Crowds"): agents walk to their goal around static colliders, do not
// pile into each other, are the same bit for bit on a second run, obey the graphics preset's caps and tiers, and answer the crowd.* commands.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <format>
#include <string>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/scene/state_hash.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Crowd Test", "id": "com.example.crowd", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }, "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

struct ProfileScope {
    explicit ProfileScope(const FeatureSet& fs) { set = set_player_features(fs); }
    ~ProfileScope() { set_player_features(FeatureSet::full()); }
    bool set = false;
};

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const std::string& sceneText) {
        dir = fs::make_temp_dir("fa_crowd_test").value();
        put("factoria.json", kProject);
        put("scenes/main.scene.json", sceneText);
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config() const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        return c;
    }
};

// One Crowd entity "crowd" (`fields` are more fields of the component) and `extra` more entities (", {...}").
std::string scene(const std::string& fields, const std::string& extra = "") {
    return R"({ "format": "factoria.scene/1", "entities": [
      { "id": "crowd", "components": { "Transform": { "position": [0, 0, 0] }, "Crowd": { )" +
           fields + R"( } } })" + extra + " ] }";
}

// A wall (static box) of `size` at `pos`.
std::string wall(const std::string& id, const std::string& pos, const std::string& size) {
    return R"(, { "id": ")" + id + R"(", "components": { "Transform": { "position": )" + pos + R"( },
        "Collider3D": { "shape": "box", "size": )" +
           size + R"( } } })";
}

Crowd& crowd_of(Engine& e) {
    const Entity c = e.world().find("crowd");
    REQUIRE(c);
    Crowd* crowd = e.world().get<Crowd>(c);
    REQUIRE(crowd != nullptr);
    return *crowd;
}

int warnings_about(std::uint64_t afterSeq, const std::string& what) {
    int n = 0;
    for (const LogEntry& l : recent_logs(4096, LogLevel::Warn, afterSeq))
        if (l.category == "crowd" && l.message.find(what) != std::string::npos) ++n;
    return n;
}

float closest_pair(const Crowd& c) {
    float best = 1.0e9f;
    for (std::size_t i = 0; i < c.rt.position.size(); ++i)
        for (std::size_t j = i + 1; j < c.rt.position.size(); ++j) {
            const float dx = c.rt.position[i].x - c.rt.position[j].x, dz = c.rt.position[i].z - c.rt.position[j].z;
            best = std::min(best, std::sqrt(dx * dx + dz * dz));
        }
    return best;
}

const std::string kBox =
    R"("spawnArea": {"min": [-8, 0, -1], "max": [-6, 0, 1]}, "bounds": {"min": [-12, 0, -10], "max": [12, 0, 10]},
        "goal": [8, 0, 0], "cellSize": 0.5, "seed": 7)";

}  // namespace

TEST_CASE("crowd: agents walk around a wall to their goal and never stand inside it") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree does not register Crowd
    TempProject p(scene(kBox + R"(, "count": 20)", wall("wall", "[0, 1.5, 0]", "[1, 3, 12]")));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(2);
    REQUIRE(crowd_of(e).rt.position.size() == 20);
    int inside = 0;
    for (int i = 0; i < 60 * 45; i += 30) {
        e.step(30);
        for (const Vec3& a : crowd_of(e).rt.position)
            if (std::fabs(a.x) < 0.45f && std::fabs(a.z) < 5.9f) ++inside;
    }
    CHECK(inside == 0);
    int arrived = 0;
    for (const Vec3& a : crowd_of(e).rt.position) {
        if (std::fabs(a.x - 8.0f) < 2.5f && std::fabs(a.z) < 2.5f) ++arrived;
        CHECK(a.y == doctest::Approx(0.0f));
    }
    CHECK(arrived == 20);
    e.shutdown();
}

TEST_CASE("crowd: agents in a narrow corridor do not pile into each other") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree does not register Crowd
    const std::string walls = wall("n", "[0, 1.5, 2]", "[10, 3, 2]") + wall("s", "[0, 1.5, -2]", "[10, 3, 2]");
    TempProject p(scene(
        R"("spawnArea": {"min": [-9, 0, -2.5], "max": [-6, 0, 2.5]}, "bounds": {"min": [-12, 0, -8], "max": [12, 0, 8]},
        "goal": [9, 0, 0], "cellSize": 0.25, "seed": 3, "count": 40)",
        walls));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(2);
    float worst = 1.0e9f;
    for (int i = 0; i < 60 * 30; i += 20) {
        e.step(20);
        if (i > 120) worst = std::min(worst, closest_pair(crowd_of(e)));
    }
    // Two radii of 0.3 m are 0.6 m: a soft crowd may squeeze, but never more than a third of the way into each other.
    CHECK(worst > 0.4f);
    e.shutdown();
}

TEST_CASE("crowd: the same scene gives the same agents on a second run, a different seed gives others") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree does not register Crowd
    auto run = [](int seed) {
        std::string text = scene(kBox + R"(, "count": 30)", wall("wall", "[0, 1.5, 0]", "[1, 3, 12]"));
        const std::size_t at = text.find("\"seed\": 7");
        REQUIRE(at != std::string::npos);
        text.replace(at, 9, std::format("\"seed\": {}", seed));
        TempProject p(text);
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
        e.step(400);
        const std::uint64_t h = world_state_hash(e.world()).hash;
        e.shutdown();
        return h;
    };
    const std::uint64_t a = run(7), b = run(7), c = run(8);
    CHECK(a == b);
    CHECK(a != c);
}

TEST_CASE("crowd: every agent's position, speed and arrival are in the state hash") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree does not register Crowd
    TempProject p(scene(kBox + R"(, "count": 12)"));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(30);
    CrowdRuntime& rt = crowd_of(e).rt;
    REQUIRE(rt.position.size() == 12);
    REQUIRE(rt.speedFactor.size() == 12);
    REQUIRE(rt.arrived.size() == 12);
    const std::uint64_t base = world_state_hash(e.world()).hash;
    CHECK(world_state_hash(e.world()).hash == base);  // hashing changes nothing
    rt.position[3].x += 0.25f;
    const std::uint64_t moved = world_state_hash(e.world()).hash;
    CHECK(moved != base);
    rt.position[3].x -= 0.25f;
    CHECK(world_state_hash(e.world()).hash == base);
    rt.speedFactor[5] += 0.05f;
    CHECK(world_state_hash(e.world()).hash != base);
    rt.speedFactor[5] -= 0.05f;
    rt.arrived[7] = rt.arrived[7] ? 0 : 1;
    CHECK(world_state_hash(e.world()).hash != base);
    e.shutdown();
}

TEST_CASE("crowd: prevPosition and prevFacing are where the agent was one step ago, and the same at spawn and after a "
          "teleport") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree does not register Crowd
    TempProject p(scene(kBox + R"(, "count": 10)"));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(1);
    CrowdRuntime& rt = crowd_of(e).rt;
    REQUIRE(rt.position.size() == 10);
    REQUIRE(rt.prevPosition.size() == 10);
    REQUIRE(rt.prevFacing.size() == 10);
    e.step(29);
    const std::vector<Vec3> before = rt.position;
    const std::vector<float> facingBefore = rt.facing;
    e.step(1);
    int moved = 0;
    for (std::size_t i = 0; i < 10; ++i) {
        CHECK(rt.prevPosition[i].x == before[i].x);
        CHECK(rt.prevPosition[i].z == before[i].z);
        CHECK(rt.prevFacing[i] == facingBefore[i]);
        if (rt.position[i].x != before[i].x || rt.position[i].z != before[i].z) ++moved;
    }
    CHECK(moved > 0);
    // A new agent has no motion of its own: its previous place is its place.
    auto r = e.commands().call("crowd.spawn", Json{{"entity", "crowd"}, {"count", 4}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(rt.position.size() == 14);
    REQUIRE(rt.prevPosition.size() == 14);
    REQUIRE(rt.prevFacing.size() == 14);
    for (std::size_t i = 10; i < 14; ++i) {
        CHECK(rt.prevPosition[i].x == rt.position[i].x);
        CHECK(rt.prevPosition[i].z == rt.position[i].z);
        CHECK(rt.prevFacing[i] == rt.facing[i]);
    }
    // A position written from outside (a teleport) is not a step of motion: the next step starts from it.
    rt.position[2] = {-7.0f, 0.0f, 0.5f};
    e.step(1);
    CHECK(std::fabs(rt.prevPosition[2].x + 7.0f) < 1.0e-4f);
    CHECK(std::fabs(rt.position[2].x - rt.prevPosition[2].x) < 0.1f);  // one step at most 3 m/s is 0.05 m
    e.shutdown();
}

TEST_CASE("crowd: a spawn area, bounds or goal that cannot be read is named in one warning, an empty one is not") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree does not register Crowd
    TempProject p(scene(R"("count": 4, "spawnArea": {"min": [0, 0, 0]}, "bounds": 5, "goals": [[1, 0], [3, 0, 3]],
        "goal": [0, 0, 0], "seed": 2)"));
    Engine e;
    std::string err;
    const std::uint64_t seq = log_last_seq();
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(30);
    CHECK(warnings_about(seq, "`spawnArea`") == 1);
    CHECK(warnings_about(seq, "`bounds`") == 1);
    CHECK(warnings_about(seq, "`goals`/0") == 1);
    CHECK(warnings_about(seq, "`goals`/1") == 0);  // the good goal is not blamed
    CHECK(crowd_of(e).rt.position.size() == 4);
    e.shutdown();

    TempProject q(scene(R"("count": 4, "seed": 2)"));  // every box left empty: the documented defaults, no warning
    Engine f;
    const std::uint64_t seq2 = log_last_seq();
    REQUIRE_MESSAGE(f.init(q.config(), nullptr, &err), err);
    f.step(30);
    CHECK(warnings_about(seq2, "`spawnArea`") == 0);
    CHECK(warnings_about(seq2, "`bounds`") == 0);
    CHECK(warnings_about(seq2, "`goal") == 0);
    f.shutdown();
}

TEST_CASE("crowd: the agents are not saved, a scene that loads again spawns them again from count") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree does not register Crowd
    TempProject p(scene(kBox + R"(, "count": 25)"));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(120);
    REQUIRE(crowd_of(e).rt.position.size() == 25);
    const Vec3 first = crowd_of(e).rt.position[0];
    e.reload_scene();
    CHECK(crowd_of(e).rt.position.empty());  // a fresh component
    e.step(1);
    REQUIRE(crowd_of(e).rt.position.size() == 25);
    for (const Vec3& a : crowd_of(e).rt.position) {
        CHECK(a.x >= -8.5f);
        CHECK(a.x <= -5.5f);
    }
    (void)first;
    e.shutdown();
}

TEST_CASE("crowd: the work of a step is a count of near agents, not all pairs") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree does not register Crowd
    TempProject p(scene(
        R"("spawnArea": {"min": [-45, 0, -45], "max": [45, 0, 45]}, "bounds": {"min": [-50, 0, -50], "max": [50, 0, 50]},
        "goal": [0, 0, 0], "cellSize": 1, "seed": 1, "count": 2000)"));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(5);
    REQUIRE(crowd_of(e).rt.position.size() == 2000);
    const CrowdSystem& cs = e.runtime_impl().crowds;
    REQUIRE(cs.last_agents() >= 2000);
    // 2000 agents on 8100 m^2 with a 3 m look: about 16 in the nine cells around one; all pairs would be 2000 per agent.
    CHECK(double(cs.last_candidates()) / double(cs.last_agents()) < 120.0);
    e.shutdown();
}

TEST_CASE("crowd: maxCrowdAgents of the graphics preset caps the agents, with one warning") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree does not register Crowd
    TempProject p(scene(kBox + R"(, "count": 500)"));
    Engine e;
    std::string err;
    const std::uint64_t seq = log_last_seq();
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.runtime_impl().graphicsLimits.maxCrowdAgents = 60;
    e.step(20);
    CHECK(crowd_of(e).rt.position.size() == 60);
    CHECK(warnings_about(seq, "at most 60") == 1);
    auto r = e.commands().call("crowd.spawn", Json{{"entity", "crowd"}, {"count", 10}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["spawned"] == 0);
    CHECK(r.result["capped"] == true);
    CHECK(r.result["cap"] == 60);
    CHECK(warnings_about(seq, "at most 60") == 1);
    e.shutdown();
}

TEST_CASE("crowd: the tier of an agent follows its distance to the camera and the preset") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree does not register Crowd
    const std::string camera = R"(, { "id": "cam", "components": { "Transform": { "position": [-7, 1.7, 30] },
        "Camera": { "projection": "perspective", "fov": 60 } } })";
    TempProject p(scene(kBox + R"(, "count": 40, "impostor": "far.atlas.json")", camera));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    auto tiers = [&] {
        auto r = e.commands().call("crowd.info", Json{{"entity", "crowd"}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    };
    render::QualityLimits& q = e.runtime_impl().graphicsLimits;
    q.animationFullRateDistance = 40.0f;  // the camera is about 30 m away
    q.animatedImpostorDistance = 80.0f;
    e.step(3);
    CHECK(tiers()["full"] == 40);
    q.animationFullRateDistance = 20.0f;
    e.step(1);
    CHECK(tiers()["baked"] == 40);
    q.animatedImpostorDistance = 25.0f;
    e.step(1);
    CHECK(tiers()["impostor"] == 40);
    // The camera turns its back on the crowd: nothing is drawn.
    e.world().get<Transform>(e.world().find("cam"))->rotation = {0, 180, 0};
    e.step(1);
    CHECK(tiers()["culled"] == 40);
    // A cap on the agents a frame draws keeps the nearest.
    e.world().get<Transform>(e.world().find("cam"))->rotation = {0, 0, 0};
    q.maxCrowdAgents = 15;
    e.step(1);
    Json t = tiers();
    CHECK(t["culled"] == 25);
    CHECK(t["agents"] == 40);
    e.shutdown();
}

TEST_CASE("crowd: without a camera every agent is a full one") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree does not register Crowd
    TempProject p(scene(kBox + R"(, "count": 10)"));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.runtime_impl().graphicsLimits.animationFullRateDistance = 1.0f;
    e.step(3);
    auto r = e.commands().call("crowd.info", Json{{"entity", "crowd"}});
    REQUIRE(r.ok);
    CHECK(r.result["full"] == 10);
    e.shutdown();
}

TEST_CASE("crowd: crowd.spawn, crowd.clear, crowd.set_goal and crowd.info") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree does not register Crowd
    TempProject p(scene(kBox + R"(, "count": 5)"));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(2);
    auto call = [&](const char* name, Json args) { return e.commands().call(name, args); };

    auto r =
        call("crowd.spawn", Json{{"entity", "crowd"},
                                 {"count", 7},
                                 {"area", Json{{"min", Json::array({2, 0, 2})}, {"max", Json::array({3, 0, 3})}}}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["spawned"] == 7);
    CHECK(r.result["total"] == 12);
    const Crowd& c = crowd_of(e);
    REQUIRE(c.rt.position.size() == 12);
    for (std::size_t i = 5; i < 12; ++i) {
        CHECK(c.rt.position[i].x >= 1.99f);
        CHECK(c.rt.position[i].x <= 3.01f);
    }

    r = call("crowd.set_goal", Json{{"entity", "crowd"},
                                    {"goals", Json::array({Json::array({1, 0, 2}), Json::array({3, 0, 4})})},
                                    {"run", true}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(c.goals.size() == 2);
    r = call("crowd.set_goal", Json{{"entity", "crowd"}, {"goal", Json::array({-9, 0, 9})}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(c.goals.empty());
    CHECK(c.goal.x == doctest::Approx(-9.0f));
    // Running: after a few seconds the agents move faster than their walking speed 1.4.
    r = call("crowd.set_goal", Json{{"entity", "crowd"}, {"goal", Json::array({40, 0, 0})}, {"run", true}});
    REQUIRE(r.ok);
    e.step(180);
    r = call("crowd.info", Json{{"entity", "crowd"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["agents"] == 12);
    CHECK(r.result["running"] == true);
    CHECK(r.result["meanSpeed"].get<double>() > 2.0);
    CHECK(r.result["grid"]["columns"] == 48);
    CHECK(r.result["grid"]["rows"] == 40);
    CHECK(r.result["goals"] == 1);

    r = call("crowd.clear", Json{{"entity", "crowd"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["removed"] == 12);
    e.step(10);
    CHECK(crowd_of(e).rt.position.empty());  // clear does not spawn `count` again

    // Errors teach.
    r = call(
        "crowd.set_goal",
        Json{{"entity", "crowd"}, {"goal", Json::array({1, 0, 1})}, {"goals", Json::array({Json::array({1, 0, 1})})}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("not both") != std::string::npos);
    r = call("crowd.set_goal", Json{{"entity", "crowd"}, {"goal", Json::array({1, 0})}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("/goal") != std::string::npos);
    r = call("crowd.info", Json{{"entity", "crwd"}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("crowd") != std::string::npos);
    r = call("crowd.spawn", Json{{"entity", "crowd"}, {"count", -3}});
    CHECK_FALSE(r.ok);
    r = call("crowd.spawn", Json{{"entity", "crowd"}, {"count", 1.7}});
    CHECK_FALSE(r.ok);
    // The schema says "expected integer" first; the handler's own "whole number" check holds for a caller that skips the schema.
    CHECK(r.error["message"].get<std::string>().find("/count") != std::string::npos);
    CHECK(crowd_of(e).rt.position.empty());  // nothing was added
    e.shutdown();
}

TEST_CASE(
    "crowd: a crowd with an unreachable goal waits and nothing breaks; a goal outside the bounds is the nearest cell") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree does not register Crowd
    // The goal sits inside a closed box of walls.
    std::string walls = wall("a", "[8, 1.5, 3]", "[6, 3, 1]") + wall("b", "[8, 1.5, -3]", "[6, 3, 1]") +
                        wall("c", "[5, 1.5, 0]", "[1, 3, 6]") + wall("d", "[11, 1.5, 0]", "[1, 3, 6]");
    TempProject p(scene(kBox + R"(, "count": 10)", walls));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(60 * 10);
    for (const Vec3& a : crowd_of(e).rt.position) {
        CHECK(std::isfinite(a.x));
        CHECK(a.x < 4.6f);  // none got through the wall
    }
    CHECK(e.commands().call("crowd.set_goal", Json{{"entity", "crowd"}, {"goal", Json::array({500, 0, 0})}}).ok);
    e.step(60 * 20);
    for (const Vec3& a : crowd_of(e).rt.position) {
        CHECK(a.x <= 12.01f);
        CHECK(std::isfinite(a.z));
    }
    e.shutdown();
}

TEST_CASE("crowd: the small player profile has no Mesh3D: the crowd does not move") {
    // A playable tree does not register Crowd at all: the scene loads without it and nothing is built.
    const bool registered = player_features().has(Feature::Mesh3D);
    ProfileScope scope(FeatureSet::playable());
    REQUIRE((scope.set || !registered));  // a playable tree's profile is fixed, and already this one
    TempProject p(scene(kBox + R"(, "count": 10)"));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(30);
    if (registered) CHECK(crowd_of(e).rt.position.empty());
    CHECK(e.runtime_impl().crowds.grid_builds() == 0);
    e.shutdown();
}
