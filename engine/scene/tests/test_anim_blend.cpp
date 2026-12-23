// Blend states of the 3D Animator (M120): the weights of the blend spaces, the shared phase measured between sync
// markers, events and root motion of a blend, saving in the middle of one, hot reload and hostile parameters.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <format>
#include <limits>
#include <set>
#include <string>
#include <vector>

#include "../../audio/tests/alloc_counter.h"
#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/core/log.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim_blend.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/animation.h"
#include "fa/scene/serialize.h"
#include "fa/scene/state_hash.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

constexpr float kDt = 1.0f / 60.0f;

struct TempProject {
    std::filesystem::path dir, old;
    TempProject() {
        ensure_builtin_components();
        old = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_anim_blend_" + std::to_string(std::uintptr_t(this) % 1000000));
        std::filesystem::remove_all(dir);
        std::filesystem::create_directories(dir);
        fs::set_project_root(dir);
        clear_anim3d_cache();
        clear_anim_graph_cache();
        std::error_code ec;
        std::filesystem::copy_file(std::filesystem::path(FA_REPO_ROOT) /
                                       "engine/render/tests/data/skinned_two_bone.gltf",
                                   dir / "rig.gltf", ec);
        REQUIRE_FALSE(ec);
        write_clips();
    }
    ~TempProject() {
        fs::set_project_root(old);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
    static void write(const std::string& path, const std::string& text) { REQUIRE(fs::write_text(path, text).ok()); }

    // "Tip" rises and falls like a foot: down at each marker, 0.1 high between footL and footR and 0.3 high between footR
    // and footL, in both clips. The run starts on the other foot, so only the marker names bring the two in step.
    static void write_clips() {
        write("idle.anim.json", R"({"format":"factoria.anim3d/1","duration":2,"loop":true,"tracks":[
            {"bone":"Tip","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,0,5]},
                                                       {"t":2,"value":[0,0,0]}]}]})");
        write("walk.anim.json", R"({"format":"factoria.anim3d/1","duration":1.2,"loop":true,"tracks":[
            {"bone":"Tip","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":0.3,"value":[0,0.1,0]},
                {"t":0.6,"value":[0,0,0]},{"t":0.9,"value":[0,0.3,0]},{"t":1.2,"value":[0,0,0]}]},
            {"bone":"Root","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":1.2,"value":[0,0,1.68]}]}],
            "markers":[{"name":"footL","time":0},{"name":"footR","time":0.6}],
            "events":[{"t":0.3,"name":"walk.step"},{"t":0.9,"name":"walk.all","blend":"all"}]})");
        write("run.anim.json", R"({"format":"factoria.anim3d/1","duration":0.7,"loop":true,"tracks":[
            {"bone":"Tip","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":0.175,"value":[0,0.3,0]},
                {"t":0.35,"value":[0,0,0]},{"t":0.525,"value":[0,0.1,0]},{"t":0.7,"value":[0,0,0]}]},
            {"bone":"Root","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":0.7,"value":[0,0,2.8]}]}],
            "markers":[{"name":"footR","time":0},{"name":"footL","time":0.35}],
            "events":[{"t":0.175,"name":"run.step"},{"t":0.525,"name":"run.all","blend":"all"}]})");
    }
};

const char* kClips = R"("idle":"idle.anim.json","walk":"walk.anim.json","run":"run.anim.json")";

// An Animator on the rig with a "move" blend of idle, walk and run by `speed`.
std::string moving(bool sync, float speed, const std::string& extra = "", float walkAt = 1.4f, float runAt = 4.0f) {
    return std::format(R"j({{"clips":{{{}}},"params":{{"speed":{}}},{}"states":{{"move":{{"blend":{{"type":"1d",
        "x":"speed","sync":{},"points":[{{"clip":"idle","at":0}},{{"clip":"walk","at":{}}},{{"clip":"run","at":{}}}]}}}}}}}})j",
                       kClips, speed, extra, sync ? "true" : "false", walkAt, runAt);
}

Entity add_animator(World& w, const std::string& id, const std::string& fields) {
    Entity e = w.create(id, id);
    w.add<MeshRenderer>(e).mesh = "rig.gltf";
    Animator& a = w.add<Animator>(e);
    REQUIRE(object_patch_from_json(*TypeRegistry::global().find("Animator"), &a, Json::parse(fields)).ok());
    return e;
}

void step(World& w, std::vector<std::string>* events = nullptr) {
    w.events().clear();
    update_animators(w, kDt);
    if (events)
        for (const GameEvent& g : w.events().game) events->push_back(g.name);
    w.advance_clock(kDt);
    w.flush();
}

int count_of(const std::vector<std::string>& list, const std::string& name) {
    return int(std::count(list.begin(), list.end(), name));
}

float weight_of(const Animator& a, const char* clip) {
    const auto it = a.blendWeights.find(clip);
    return it == a.blendWeights.end() ? -1.0f : it->get<float>();
}

double shared_phase(const Animator& a) {
    REQUIRE(a.blendState.contains("layers"));
    return a.blendState.find("layers")->back().find("phase")->get<double>();
}

float tip_height(const Animator& a) {
    const int tip = a.rt.skeleton->find_node("Tip");
    REQUIRE(tip >= 0);
    REQUIRE_FALSE(a.rt.pose.translation.empty());
    return a.rt.pose.translation[std::size_t(tip)].y - a.rt.skeleton->nodes[std::size_t(tip)].translation.y;
}

std::vector<float> weights(const char* blend, float x, float y = 0.0f) {
    AnimBlendDef def;
    REQUIRE(read_anim_blend(Json::parse(blend), "/blend", def).empty());
    std::vector<float> out(def.points.size());
    anim_blend_weights(def, x, y, out.data());
    float sum = 0.0f;
    for (float v : out) {
        CHECK(v >= 0.0f);
        sum += v;
    }
    CHECK(sum == doctest::Approx(1.0f).epsilon(1e-5));
    return out;
}

void check_weights(const std::vector<float>& got, const std::vector<float>& want) {
    REQUIRE(got.size() == want.size());
    for (std::size_t i = 0; i < got.size(); ++i) {
        INFO("point " << i);
        CHECK(got[i] == doctest::Approx(want[i]).epsilon(1e-5));
    }
}

}  // namespace

TEST_CASE("anim blend: 1d weights are linear between neighbours and clamped at the ends") {
    const char* blend =
        R"({"type":"1d","x":"v","points":[{"clip":"a","at":0},{"clip":"b","at":2},{"clip":"c","at":6}]})";
    check_weights(weights(blend, 0), {1, 0, 0});
    check_weights(weights(blend, 0.5f), {0.75f, 0.25f, 0});
    check_weights(weights(blend, 2), {0, 1, 0});
    check_weights(weights(blend, 5), {0, 0.25f, 0.75f});
    check_weights(weights(blend, -10), {1, 0, 0});
    check_weights(weights(blend, 100), {0, 0, 1});
    check_weights(weights(blend, std::numeric_limits<float>::quiet_NaN()), {1, 0, 0});  // counts as 0
    check_weights(weights(R"({"type":"1d","x":"v","points":[{"clip":"a","at":3}]})", -7), {1});
}

TEST_CASE("anim blend: 2d cartesian and directional weights") {
    const char* square = R"({"type":"2d","x":"x","y":"y","points":[{"clip":"a","at":[0,0]},{"clip":"b","at":[1,0]},
        {"clip":"c","at":[0,1]},{"clip":"d","at":[1,1]}]})";
    check_weights(weights(square, 0, 0), {1, 0, 0, 0});
    check_weights(weights(square, 1, 1), {0, 0, 0, 1});
    check_weights(weights(square, 0.5f, 0.5f), {0.25f, 0.25f, 0.25f, 0.25f});
    check_weights(weights(square, 0.5f, 0), {0.5f, 0.5f, 0, 0});

    const char* strafe = R"({"type":"2d","x":"x","y":"y","space":"directional","points":[{"clip":"idle","at":[0,0]},
        {"clip":"fwd","at":[0,1]},{"clip":"right","at":[1,0]},{"clip":"back","at":[0,-1]},{"clip":"left","at":[-1,0]}]})";
    check_weights(weights(strafe, 0, 0), {1, 0, 0, 0, 0});
    check_weights(weights(strafe, 0, 1), {0, 1, 0, 0, 0});
    check_weights(weights(strafe, -1, 0), {0, 0, 0, 0, 1});
    const float d = std::sqrt(0.5f);
    check_weights(weights(strafe, d, d), {0, 0.5f, 0.5f, 0, 0});  // half way round, at the points' own length
    // continuous: a small move changes no weight much, all round the origin and out past the points
    for (const char* blend : {square, strafe}) {
        std::vector<float> last;
        for (int ring = 0; ring < 6; ++ring) {
            last.clear();
            for (int i = 0; i <= 720; ++i) {
                const float angle = float(i) * 3.14159265f / 360.0f, r = 0.1f + 0.3f * float(ring);
                const std::vector<float> now = weights(blend, r * std::cos(angle), r * std::sin(angle));
                for (std::size_t k = 0; k < last.size(); ++k) CHECK(std::fabs(now[k] - last[k]) < 0.05f);
                last = now;
            }
        }
    }
}

TEST_CASE("anim blend: a 2d grid blends bilinearly inside its cells and refuses a grid with a hole") {
    const char* grid = R"({"type":"2d","x":"x","y":"y","space":"grid","points":[{"clip":"a","at":[-2,0]},
        {"clip":"b","at":[0,0]},{"clip":"c","at":[4,0]},{"clip":"d","at":[-2,1]},{"clip":"e","at":[0,1]},
        {"clip":"f","at":[4,1]}]})";
    check_weights(weights(grid, 0, 0), {0, 1, 0, 0, 0, 0});
    check_weights(weights(grid, 1, 0.25f), {0, 0.5625f, 0.1875f, 0, 0.1875f, 0.0625f});
    check_weights(weights(grid, -1, 1), {0, 0, 0, 0.5f, 0.5f, 0});
    check_weights(weights(grid, 100, -100), {0, 0, 1, 0, 0, 0});  // clamped to the outer points
    AnimBlendDef def;
    const auto issues = read_anim_blend(Json::parse(R"({"type":"2d","x":"x","y":"y","space":"grid","points":[
        {"clip":"a","at":[0,0]},{"clip":"b","at":[1,0]},{"clip":"c","at":[0,1]}]})"),
                                        "/blend", def);
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].pointer == "/blend/points");
    CHECK(issues[0].message.find("[1, 1]") != std::string::npos);
}

TEST_CASE("anim blend: the clip, the time and the weights of a blend state") {
    TempProject project;
    World w;
    const Entity e = add_animator(w, "hero", moving(false, 2.0f, "", 1.0f, 3.0f));
    Animator& a = *w.get<Animator>(e);
    step(w);
    CHECK(a.state == "move");
    CHECK(weight_of(a, "idle") == 0.0f);
    CHECK(weight_of(a, "walk") == 0.5f);
    CHECK(weight_of(a, "run") == 0.5f);
    CHECK(a.clip == "walk");  // a tie goes to the first point
    CHECK(a.time == doctest::Approx(kDt));
    a.values["speed"] = 2.5;
    step(w);
    CHECK(a.clip == "run");
    CHECK(a.time == doctest::Approx(2 * kDt));  // without sync each clip keeps its own time
    // the clip's own name is not a change; another one replaces the blend
    a.clip = "run";
    step(w);
    CHECK_FALSE(a.blendWeights.empty());
    a.clip = "idle";
    step(w);
    CHECK(a.blendWeights.empty());
    CHECK(a.clip == "idle");
    REQUIRE(animator_stop(w, e).ok());
    CHECK(a.blendState.empty());
}

TEST_CASE("anim blend: animator.play of the heaviest clip replaces the blend") {
    TempProject project;
    World w;
    const Entity e = add_animator(w, "hero", moving(true, 1.4f));
    Animator& a = *w.get<Animator>(e);
    step(w);
    REQUIRE(a.clip == "walk");
    REQUIRE(animator_play(w, e, "walk", 0.0f).ok());
    CHECK(a.blendWeights.empty());
    CHECK(a.blendState.empty());
    CHECK(a.time == 0.0f);
    step(w);
    CHECK(a.time == doctest::Approx(kDt));
    CHECK(a.blendWeights.empty());
}

TEST_CASE("anim blend: with sync the feet of walk and run land together at every weight") {
    TempProject project;
    World w;
    const Entity e = add_animator(w, "hero", moving(true, 1.4f));
    Animator& a = *w.get<Animator>(e);
    float worst = 0.0f, lowest = 1.0f;
    for (int i = 0; i < 600; ++i) {
        a.values["speed"] = 1.4 + 2.6 * double(i) / 600.0;  // walk all the way to run
        step(w);
        const double pos = shared_phase(a) * 2.0;  // two segments: footL..footR and footR..footL
        const int segment = std::min(1, int(pos));
        const float f = float(pos - segment), tri = 1.0f - std::fabs(2.0f * f - 1.0f);
        const float want = (segment == 0 ? 0.1f : 0.3f) * tri;
        worst = std::max(worst, std::fabs(tip_height(a) - want));
        lowest = std::min(lowest, tip_height(a));
    }
    CHECK(worst < 1e-3f);
    CHECK(lowest < 0.01f);
    CHECK(a.clip == "run");
}

TEST_CASE("anim blend: the shared phase after 10,000 steps, weighted cycle and root distance") {
    TempProject project;
    World w;
    const Entity e = add_animator(w, "hero", moving(true, 2.0f, R"("rootMotion":"planar",)", 1.0f, 3.0f));
    Animator& a = *w.get<Animator>(e);
    const double cycle = 0.5 * double(1.2f) + 0.5 * double(0.7f);
    double distance = 0.0;
    for (int i = 0; i < 10000; ++i) {
        step(w);
        distance += double(a.rootDelta.z);
    }
    const double cycles = 10000.0 * double(kDt) / cycle;
    CHECK(shared_phase(a) == doctest::Approx(cycles - std::floor(cycles)).epsilon(1e-6));
    CHECK(distance == doctest::Approx(cycles * (0.5 * 1.68 + 0.5 * 2.8)).epsilon(1e-4));
    CHECK(tip_height(a) >= -1e-4f);
}

TEST_CASE("anim blend: events come from the heaviest clip, once, and `all` ones from every clip that weighs") {
    TempProject project;
    World w;
    const Entity e = add_animator(w, "hero",
                                  moving(true, 2.0f,
                                         R"("events":[{"clip":"walk","time":0,"name":"inline.walk"},
                                        {"clip":"run","time":0.1,"name":"inline.run"},
                                        {"clip":"run","time":0.1,"name":"inline.run.all","blend":"all"}],)"));
    Animator& a = *w.get<Animator>(e);
    std::vector<std::string> events;
    const int n = 2000;
    for (int i = 0; i < n; ++i) step(w, &events);
    REQUIRE(a.clip == "walk");
    const float run = weight_of(a, "run");
    REQUIRE(run > 0.01f);
    const double cycle = double(1.0f - run) * 1.2 + double(run) * 0.7;
    const double cycles = n * double(kDt) / cycle;
    // how often the shared phase passed `p`, from 0
    const auto passed = [&](double p) { return int(std::floor(cycles - p)) + 1; };
    CHECK(count_of(events, "walk.step") == passed(0.25));
    CHECK(count_of(events, "walk.all") == passed(0.75));
    CHECK(count_of(events, "inline.walk") == passed(0.0));
    CHECK(count_of(events, "run.step") == 0);
    CHECK(count_of(events, "inline.run") == 0);
    // the run's clip starts half a cycle later: its 0.525 s is the walk's first quarter, its 0.1 s is at 0.5 + 1/7
    CHECK(count_of(events, "run.all") == passed(0.25));
    CHECK(count_of(events, "inline.run.all") == passed(0.5 + 0.1 / 0.7));

    // too light to count
    events.clear();
    a.values["speed"] = 1.405;
    for (int i = 0; i < 200; ++i) step(w, &events);
    CHECK(count_of(events, "walk.step") > 0);
    CHECK(count_of(events, "run.all") == 0);
}

TEST_CASE("anim blend: a transition with sync starts the new state at the same marker") {
    TempProject project;
    for (const bool sync : {true, false}) {
        CAPTURE(sync);
        World w;
        const std::string fields = std::format(
            R"j({{"clips":{{{}}},"params":{{"go":false}},"states":{{"a":{{"clip":"walk"}},"b":{{"blend":{{"type":"1d",
                "x":"go","sync":true,"points":[{{"clip":"run","at":1}}]}}}},"c":{{"clip":"walk"}}}},
                "transitions":[{{"from":"a","to":"b","when":"go","fade":0.2,"sync":{}}},
                               {{"from":"b","to":"c","when":"!go","fade":0.2,"sync":{}}}]}})j",
            kClips, sync, sync);
        const Entity e = add_animator(w, "hero", fields);
        Animator& a = *w.get<Animator>(e);
        for (int i = 0; i < 27; ++i) step(w);  // 0.45 s: the walk is 3/4 of the way from footL to footR
        a.values["go"] = true;
        step(w);
        REQUIRE(a.state == "b");
        // in the run, footL is at 0.35 s and footR at 0.7: 3/4 of the way is 0.6125 s, plus this step
        CHECK(a.time == doctest::Approx(sync ? 0.6125f + kDt : kDt).epsilon(0.02));
        for (int i = 0; i < 6; ++i) step(w);
        const float at = a.time;
        a.values["go"] = false;
        step(w);
        REQUIRE(a.state == "c");
        const float run = at + kDt >= 0.7f ? at + kDt - 0.7f : at + kDt;
        CHECK(run < 0.35f);  // past footR (run 0): the walk goes on from its own footR
        CHECK(a.time == doctest::Approx(sync ? 0.6f + (at / 0.35f) * 0.6f + kDt : kDt).epsilon(0.05));
    }
}

TEST_CASE("anim blend: a save in the middle of a fade and a blend goes on bit for bit") {
    TempProject project;
    const std::string fields = std::format(
        R"j({{"clips":{{{}}},"rootMotion":"planar","params":{{"speed":0}},"states":{{"idle":{{"clip":"idle"}},
            "move":{{"blend":{{"type":"1d","x":"speed","sync":true,"points":[{{"clip":"walk","at":1.4}},
            {{"clip":"run","at":4}}]}}}},"free":{{"blend":{{"type":"2d","x":"speed","y":"speed","points":[
            {{"clip":"walk","at":[0,0]}},{{"clip":"run","at":[4,0]}},{{"clip":"idle","at":[0,4]}}]}}}}}},
            "transitions":[{{"from":"idle","to":"move","when":"speed > 1","fade":0.4}},
                           {{"from":"move","to":"free","when":"speed > 3","fade":0.4}},
                           {{"from":"free","to":"idle","when":"speed < 1","fade":0.4}}]}})j",
        kClips);
    for (const int saveAt : {1, 12, 40, 55, 100, 125}) {
        CAPTURE(saveAt);
        const auto speed = [](int i) { return i < 10 ? 0.0 : i < 50 ? 2.0 : i < 120 ? 3.5 : 0.5; };
        World w1;
        const Entity e1 = add_animator(w1, "hero", fields);
        Animator& a = *w1.get<Animator>(e1);
        for (int i = 0; i < saveAt; ++i) {
            a.values["speed"] = speed(i);
            step(w1);
        }
        Json save = Json::object();
        save["clip"] = a.clip;
        save["state"] = a.state;
        save["time"] = a.time;
        save["values"] = a.values;
        save["playing"] = a.playing;
        save["loop"] = a.loop;
        save["blendState"] = a.blendState;
        World w2;
        const Entity e2 = add_animator(w2, "hero", fields);
        REQUIRE(object_patch_from_json(*TypeRegistry::global().find("Animator"), w2.get<Animator>(e2),
                                       Json::parse(save.dump()))
                    .ok());
        Animator& b = *w2.get<Animator>(e2);
        const bool blending = !a.blendState.empty();
        for (int i = saveAt; i < saveAt + 90; ++i) {
            a.values["speed"] = speed(i);
            b.values["speed"] = speed(i);
            step(w1);
            step(w2);
            REQUIRE(a.state == b.state);
            if (!blending) continue;  // a plain clip resumes as it always has
            REQUIRE(a.clip == b.clip);
            REQUIRE(a.time == b.time);
            REQUIRE(a.blendState.dump() == b.blendState.dump());
            REQUIRE(a.blendWeights.dump() == b.blendWeights.dump());
            REQUIRE(a.rootDelta.z == b.rootDelta.z);
            REQUIRE(a.rt.pose.translation.size() == b.rt.pose.translation.size());
            for (std::size_t n = 0; n < a.rt.pose.translation.size(); ++n) {
                REQUIRE(a.rt.pose.translation[n].y == b.rt.pose.translation[n].y);
                REQUIRE(a.rt.pose.rotation[n].z == b.rt.pose.rotation[n].z);
            }
        }
    }
}

TEST_CASE("anim blend: a graph file's blend reloads while playing and keeps its phase") {
    TempProject project;
    const auto graph = [](const char* runAt, const char* markers) {
        TempProject::write("hero.animgraph.json",
                           std::format(R"j({{"format":"factoria.animgraph/1","params":{{"speed":2}},{}"states":{{"move":
            {{"blend":{{"type":"1d","x":"speed","sync":true,"points":[{{"clip":"walk","at":1}},
            {{"clip":"run","at":{}}}]}}}}}}}})j",
                                       markers, runAt));
    };
    graph("4", "");
    World w;
    const Entity e =
        add_animator(w, "hero", std::format(R"j({{"clips":{{{}}},"graph":"hero.animgraph.json"}})j", kClips));
    Animator& a = *w.get<Animator>(e);
    for (int i = 0; i < 40; ++i) step(w);
    CHECK(weight_of(a, "walk") == doctest::Approx(2.0f / 3.0f));
    const double before = shared_phase(a);
    graph("3", R"("markers":{"run":[{"name":"footL","time":0},{"name":"footR","time":0.35}]},)");
    int reloadedAt = -1;
    double phase = before;
    for (int i = 0; i < 60 && reloadedAt < 0; ++i) {
        phase = shared_phase(a);
        step(w);
        if (weight_of(a, "walk") == 0.5f) reloadedAt = i;
    }
    REQUIRE(reloadedAt >= 0);
    const double gone = shared_phase(a) - phase;
    CHECK(gone - std::floor(gone) == doctest::Approx(double(kDt) / 0.95).epsilon(0.02));  // no jump
    CHECK(a.state == "move");
    CHECK(a.playing);
}

TEST_CASE("anim blend: a graph with a blend given to an Animator that already runs is entered") {
    TempProject project;
    TempProject::write("hero.animgraph.json", R"({"format":"factoria.animgraph/1","params":{"speed":4},
        "states":{"move":{"blend":{"type":"1d","x":"speed","points":[{"clip":"walk","at":1},{"clip":"run","at":4}]}}}})");
    World w;
    const Entity e = add_animator(w, "hero", std::format(R"j({{"clips":{{{}}},"clip":"idle"}})j", kClips));
    Animator& a = *w.get<Animator>(e);
    for (int i = 0; i < 5; ++i) step(w);
    a.graph = "hero.animgraph.json";
    step(w);
    CHECK(a.state == "move");
    CHECK(a.clip == "run");
    CHECK(weight_of(a, "run") == 1.0f);
}

TEST_CASE("anim blend: the graph file's `markers` put a model's own clips in step") {
    TempProject project;
    TempProject::write("hero.animgraph.json", R"({"format":"factoria.animgraph/1","params":{"v":0},
        "markers":{"Bend":[{"name":"footL","time":0.25},{"name":"footR","time":0.75}],
                   "Slide":[{"name":"footL","time":0},{"name":"footR","time":0.5}]},
        "states":{"move":{"blend":{"type":"1d","x":"v","sync":true,
            "points":[{"clip":"Bend","at":0},{"clip":"Slide","at":1}]}}}})");
    World w;
    const Entity e = add_animator(w, "hero", R"({"graph":"hero.animgraph.json"})");
    Animator& a = *w.get<Animator>(e);
    for (int i = 0; i < 90; ++i) {
        step(w);
        const auto& voices = a.rt.sources.back().blend.voices;
        REQUIRE(voices.size() == 2);
        const float apart = voices[1].time - voices[0].time;  // the slide is a quarter of a cycle behind
        CHECK(apart - std::floor(apart) == doctest::Approx(0.75f).epsilon(1e-4));
    }
}

TEST_CASE("anim blend: the contacts of a clip file without markers count as footL and footR") {
    TempProject project;
    TempProject::write("step.anim.json", R"({"format":"factoria.anim3d/1","duration":1,"loop":true,
        "tracks":[{"bone":"foot_l","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,0,0]}]}],
        "contacts":[{"bone":"foot_l","from":0.9,"to":1},{"bone":"foot_l","from":0,"to":0.2},
                    {"bone":"foot_r","from":0.4,"to":0.7}]})");
    SkeletonAsset sk;
    sk.nodes.resize(3);
    sk.nodes[0].name = "hips";
    sk.nodes[1].name = "foot_l";
    sk.nodes[2].name = "foot_r";
    sk.nodes[1].parent = sk.nodes[2].parent = 0;
    sk.order = {0, 1, 2};
    const auto clip = load_anim3d("step.anim.json");
    REQUIRE(clip.ok());
    const AnimClip made = anim3d_to_anim_clip(**clip, bind_anim3d(**clip, sk), sk, "step");
    REQUIRE(made.markers.size() == 2);
    CHECK(made.markers[0].name == "footR");
    CHECK(made.markers[0].time == doctest::Approx(0.4f));
    CHECK(made.markers[1].name == "footL");
    CHECK(made.markers[1].time == doctest::Approx(0.9f));  // the stance that wraps starts in the later piece
}

TEST_CASE("anim blend: a 2D clip Animator says it cannot play a blend") {
    TempProject project;
    TempProject::write("flat.anim.json", R"({"format":"factoria.anim/1","duration":1,"loop":true,"tracks":[
        {"field":"rotation.z","keys":[{"t":0,"value":0},{"t":1,"value":90}]}]})");
    World w;
    const Entity e = w.create("flat", "flat");
    Animator& a = w.add<Animator>(e);
    REQUIRE(object_patch_from_json(*TypeRegistry::global().find("Animator"), &a, Json::parse(R"({
        "clips":{"a":"flat.anim.json"},"states":{"move":{"blend":{"type":"1d","x":"v","points":[{"clip":"a","at":0}]}}}})"))
                .ok());
    const std::uint64_t before = log_last_seq();
    for (int i = 0; i < 5; ++i) step(w);
    int said = 0;
    for (const LogEntry& l : recent_logs(200, LogLevel::Warn, before))
        if (l.message.find("only a 3D (glTF) Animator plays") != std::string::npos) ++said;
    CHECK(said == 1);
    CHECK(a.blendWeights.empty());
}

TEST_CASE("anim blend: a parameter that jumps, is missing or is no number") {
    TempProject project;
    World w;
    const Entity e = add_animator(w, "hero", moving(true, 0.0f, R"("rootMotion":"full",)"));
    Animator& a = *w.get<Animator>(e);
    step(w);
    for (const double v : {1e30, -1e30, std::numeric_limits<double>::infinity(),
                           std::numeric_limits<double>::quiet_NaN(), 4.0, 0.0, 1.4}) {
        CAPTURE(v);
        a.values["speed"] = v;
        step(w);
        float sum = 0.0f;
        for (auto& [name, weight] : a.blendWeights.items()) {
            CHECK(weight.get<float>() >= 0.0f);
            sum += weight.get<float>();
        }
        CHECK(sum == doctest::Approx(1.0f));
        CHECK(std::isfinite(a.time));
        CHECK(std::isfinite(a.rootDelta.z));
        CHECK(std::isfinite(tip_height(a)));
        CHECK(shared_phase(a) >= 0.0);
        CHECK(shared_phase(a) < 1.0);
    }
    a.values = Json::object();
    step(w);
    CHECK(weight_of(a, "idle") == 1.0f);
    // speeds that are huge, negative or nothing
    for (const float speed : {1e9f, -1.0f, std::numeric_limits<float>::quiet_NaN(), 0.0f}) {
        a.speed = speed;
        step(w);
        CHECK(std::isfinite(a.time));
        CHECK(shared_phase(a) >= 0.0);
        CHECK(shared_phase(a) < 1.0);
    }
}

TEST_CASE("anim blend: a blend that does not loop finishes") {
    TempProject project;
    World w;
    const Entity e = add_animator(w, "hero",
                                  std::format(R"j({{"clips":{{{}}},"states":{{"once":{{"loop":false,"blend":
        {{"type":"1d","x":"v","sync":true,"points":[{{"clip":"walk","at":0}},{{"clip":"run","at":1}}]}}}}}}}})j",
                                              kClips));
    Animator& a = *w.get<Animator>(e);
    std::vector<std::string> events;
    for (int i = 0; i < 100; ++i) step(w, &events);
    CHECK_FALSE(a.playing);
    CHECK(a.time == doctest::Approx(1.2f));
    CHECK(count_of(events, "anim.finished") == 1);
    CHECK(count_of(events, "walk.step") == 1);
}

namespace {

// Walk and run whose markers are away from 0, so a source that changed its `loop` would jump to another place.
void write_late_clips() {
    const auto clip = [](const char* name, const char* duration, const char* markers) {
        TempProject::write(std::string(name) + ".anim.json",
                           std::format(R"j({{"format":"factoria.anim3d/1","duration":{},"loop":true,"tracks":[
            {{"bone":"Tip","channel":"rotation","keys":[{{"t":0,"value":[0,0,0]}},{{"t":{},"value":[0,0,9]}}]}}],
            "markers":{}}})j",
                                       duration, duration, markers));
    };
    clip("lwalk", "1.2", R"([{"name":"footL","time":0.3},{"name":"footR","time":0.9}])");
    clip("lrun", "0.7", R"([{"name":"footR","time":0.1},{"name":"footL","time":0.62}])");
}

// An Animator that goes from `from` to `to` (both a state's JSON) with a fade of 1.5 s when `go` is set.
std::string leaving(const std::string& from, const std::string& to) {
    return std::format(R"j({{"clips":{{{},"lwalk":"lwalk.anim.json","lrun":"lrun.anim.json"}},
        "params":{{"v":2,"go":0}},"states":{{"a":{},"b":{}}},
        "transitions":[{{"from":"a","to":"b","when":"go > 0","fade":1.5}}]}})j",
                       kClips, from, to);
}

const char* kLateBlend = R"("blend":{"type":"1d","x":"v","sync":true,
    "points":[{"clip":"lwalk","at":1},{"clip":"lrun","at":3}]})";

}  // namespace

TEST_CASE("anim blend: a state that fades out keeps its own loop") {
    TempProject project;
    write_late_clips();
    const std::string looping = std::string("{") + kLateBlend + "}";
    const std::string once = std::string(R"({"loop":false,)") + kLateBlend + "}";
    struct Case {
        const char* what;
        std::string from, to;
        int before;  // steps before it leaves
    };
    const std::vector<Case> cases = {
        {"a looping blend to a clip that plays once", looping, R"({"clip":"idle","loop":false})", 40},
        {"a looping blend to a blend that plays once", looping, once, 40},
        {"a blend that plays once to a looping clip", once, R"({"clip":"idle"})", 30},
        {"a blend that plays once to a looping blend", once, looping, 30},
        {"a looping clip to a clip that plays once", R"({"clip":"walk"})", R"({"clip":"idle","loop":false})", 40},
        {"a looping clip to a blend that plays once", R"({"clip":"walk"})", once, 40},
        {"a clip that plays once to a looping clip", R"({"clip":"walk","loop":false})", R"({"clip":"idle"})", 30},
    };
    for (const Case& c : cases) {
        CAPTURE(std::string(c.what));
        World w, control;  // the control never leaves
        Animator& a = *w.get<Animator>(add_animator(w, "hero", leaving(c.from, c.to)));
        Animator& same = *control.get<Animator>(add_animator(control, "hero", leaving(c.from, c.to)));
        for (int i = 0; i < c.before; ++i) {
            step(w);
            step(control);
        }
        a.values["go"] = 1;
        // past the end of every outgoing clip, inside the fade, until the state entered ends (nothing moves after that)
        for (int i = 0; i < 80 && (i < 40 || a.playing); ++i) {
            CAPTURE(i);
            step(w);
            step(control);
            REQUIRE(a.state == "b");
            REQUIRE(a.rt.sources.size() == 2);
            const auto& out = a.rt.sources.front();
            const auto& kept = same.rt.sources.back();
            REQUIRE(out.loop == kept.loop);
            if (!out.blend.def) {
                REQUIRE(out.time == kept.time);
                continue;
            }
            REQUIRE(out.blend.phase == kept.blend.phase);
            REQUIRE(out.blend.voices.size() == kept.blend.voices.size());
            for (std::size_t v = 0; v < out.blend.voices.size(); ++v)
                REQUIRE(out.blend.voices[v].time == kept.blend.voices[v].time);
        }
    }
}

TEST_CASE("anim blend: a save while states of different loop fade keeps each one's loop and the speed") {
    TempProject project;
    write_late_clips();
    const std::string looping = std::string("{") + kLateBlend + "}";
    const std::string once = std::string(R"({"loop":false,"speed":1.5,)") + kLateBlend + "}";
    const TypeInfo& type = *TypeRegistry::global().find("Animator");
    for (const std::string& fields :
         {leaving(looping, R"({"clip":"idle","loop":false,"speed":1.5})"), leaving(looping, once),
          leaving(once, looping), leaving(R"({"clip":"walk"})", once)}) {
        for (const bool flipped : {false, true}) {
            CAPTURE(fields);
            CAPTURE(flipped);
            World w1;
            Animator& a = *w1.get<Animator>(add_animator(w1, "hero", fields));
            for (int i = 0; i < 30; ++i) step(w1);
            a.values["go"] = 1;
            for (int i = 0; i < 30; ++i) step(w1);
            a.speed = 0.5f;  // a script's, not the state's
            step(w1);
            REQUIRE(a.rt.sources.size() == 2);
            if (flipped) a.loop = !a.loop;                           // set by a script between the step and the save
            const Json save = object_to_json(type, &a, true, true);  // what a script reads: runtime fields too
            World w2;
            const Entity e2 = add_animator(w2, "hero", fields);
            REQUIRE(object_patch_from_json(type, w2.get<Animator>(e2), Json::parse(save.dump())).ok());
            Animator& b = *w2.get<Animator>(e2);
            StateHashOptions options;
            options.onlyComponents = {"Animator"};  // the two worlds' clocks differ
            for (int i = 0; i < 90; ++i) {
                CAPTURE(i);
                step(w1);
                step(w2);
                REQUIRE(b.speed == 0.5f);
                REQUIRE(b.loop == a.loop);
                REQUIRE(b.blendState.dump() == a.blendState.dump());
                REQUIRE(world_state_hash(w2, options).hash == world_state_hash(w1, options).hash);
            }
        }
    }
}

TEST_CASE("anim blend: the heaviest clip is the one that weighs most over all its points") {
    TempProject project;
    World w;
    const Entity e = add_animator(w, "hero",
                                  std::format(R"j({{"clips":{{{}}},"params":{{"x":0,"y":0}},
        "states":{{"move":{{"blend":{{"type":"2d","x":"x","y":"y","points":[{{"clip":"idle","at":[0,0]}},
        {{"clip":"walk","at":[1,0]}},{{"clip":"walk","at":[0,1],"speed":2}}]}}}}}}}})j",
                                              kClips));
    Animator& a = *w.get<Animator>(e);
    a.values["x"] = 3.0 / 7.0;  // idle 0.4, walk 0.3 + 0.3
    a.values["y"] = 3.0 / 7.0;
    step(w);
    CHECK(weight_of(a, "idle") == doctest::Approx(0.4f));
    CHECK(weight_of(a, "walk") == doctest::Approx(0.6f));
    CHECK(a.clip == "walk");
    CHECK(a.time == doctest::Approx(kDt));  // its two points weigh the same: the first one written
    a.values["x"] = 0.4;
    a.values["y"] = 0.45;
    step(w);
    CHECK(a.clip == "walk");
    CHECK(a.time == doctest::Approx(4 * kDt));  // the heavier of the two, at twice the speed
}

TEST_CASE("anim blend: a clip of no length fires its start once, in a blend as alone") {
    TempProject project;
    TempProject::write("pose.anim.json", R"({"format":"factoria.anim3d/1","duration":0,"tracks":[
        {"bone":"Tip","channel":"rotation","keys":[{"t":0,"value":[0,0,5]}]}],
        "events":[{"t":0,"name":"pose.hit","blend":"all"}]})");
    const std::string clips = std::string(kClips) + R"(,"pose":"pose.anim.json")";
    const std::string blend =
        std::format(R"j({{"clips":{{{}}},"params":{{"v":0}},"states":{{"move":{{"blend":{{"type":"1d",
        "x":"v","points":[{{"clip":"pose","at":0}},{{"clip":"walk","at":2}}]}}}}}}}})j",
                    clips);
    // alone, the heaviest of a blend, and under a heavier one
    for (const auto& [fields, v] : {std::pair(std::format(R"({{"clips":{{{}}},"clip":"pose"}})", clips), 0.0),
                                    std::pair(blend, 1.0), std::pair(blend, 1.5)}) {
        CAPTURE(v);
        World w;
        Animator& a = *w.get<Animator>(add_animator(w, "hero", fields));
        a.values["v"] = v;
        std::vector<std::string> events;
        for (int i = 0; i < 100; ++i) step(w, &events);
        CHECK(count_of(events, "pose.hit") == 1);
    }
}

namespace {

struct PoolScope {
    bool started = false;
    explicit PoolScope(int threads) {
        if (threads <= 0) return;
        REQUIRE(jobs::start(jobs::Settings::threads(threads)).ok());
        started = true;
    }
    ~PoolScope() {
        if (started) jobs::stop();
    }
};

const char* kNine = R"j({"type":"2d","x":"x","y":"y","space":"directional","sync":true,"points":[
    {"clip":"idle","at":[0,0]},{"clip":"walk","at":[0,1]},{"clip":"walk","at":[1,0]},{"clip":"walk","at":[0,-1]},
    {"clip":"walk","at":[-1,0]},{"clip":"run","at":[0,3]},{"clip":"run","at":[3,0]},{"clip":"run","at":[0,-3]},
    {"clip":"run","at":[-3,0]}]})j";

std::vector<Entity> crowd(World& w, int count) {
    std::vector<Entity> out;
    for (int i = 0; i < count; ++i) {
        out.push_back(add_animator(w, "c" + std::to_string(i),
                                   std::format(R"j({{"clips":{{{}}},"rootMotion":"planar","params":{{"x":0,"y":0}},
                "states":{{"move":{{"blend":{}}}}}}})j",
                                               kClips, kNine)));
    }
    return out;
}

void steer(World& w, const std::vector<Entity>& heroes, int step) {
    for (std::size_t i = 0; i < heroes.size(); ++i) {
        Animator& a = *w.get<Animator>(heroes[i]);
        a.values["x"] = double(int((i + std::size_t(step) / 7) % 11) - 5) * 0.4;
        a.values["y"] = double(int((i * 3 + std::size_t(step) / 11) % 13) - 6) * 0.35;
    }
}

}  // namespace

TEST_CASE("anim blend: the same state hash and palettes with 0, 1 and 3 job threads") {
    TempProject project;
    auto run = [](int threads) {
        const PoolScope pool(threads);
        World w;
        const std::vector<Entity> heroes = crowd(w, 200);
        std::vector<std::uint64_t> hashes;
        std::vector<Mat4> palette;
        for (int i = 0; i < 90; ++i) {
            if (i > 0) steer(w, heroes, i);
            step(w);
            StateHashOptions options;
            options.includeRuntime = true;
            hashes.push_back(world_state_hash(w, options).hash);
        }
        for (const Entity e : heroes) {
            const Animator& a = *w.get<Animator>(e);
            palette.insert(palette.end(), a.palette.begin(), a.palette.end());
        }
        return std::pair(hashes, palette);
    };
    const auto serial = run(0);
    REQUIRE_FALSE(serial.second.empty());
    for (const int threads : {1, 3}) {
        CAPTURE(threads);
        const auto other = run(threads);
        CHECK(other.first == serial.first);
        REQUIRE(other.second.size() == serial.second.size());
        CHECK(std::memcmp(other.second.data(), serial.second.data(), serial.second.size() * sizeof(Mat4)) == 0);
    }
}

TEST_CASE("anim blend: a warm step of a blend allocates nothing") {
    if (!audio_test::AllocCounter::available) return;
    TempProject project;
    World w;
    const std::vector<Entity> heroes = crowd(w, 4);
    auto drive = [&](bool measure) {
        std::size_t allocations = 0;
        for (int i = 0; i < 400; ++i) {
            steer(w, heroes, i);
            w.events().clear();
            {
                const audio_test::AllocCounter::Scope scope;
                update_animators(w, kDt);
                // events are data of their own: the steps that fire one allocate it
                if (measure && w.events().game.empty()) allocations += scope.count();
            }
        }
        return allocations;
    };
    drive(false);
    CHECK(drive(true) == 0);
}
