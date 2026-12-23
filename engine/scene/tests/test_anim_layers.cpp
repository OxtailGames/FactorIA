// Layers of the 3D Animator (M120): masks, override and additive blending in local and model space, the layers' own
// machines and events, weights and playLayer, saving in the middle, layers over a MotionMatcher and worker threads.
#include <doctest.h>

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <format>
#include <memory>
#include <string>
#include <vector>

#include "../../audio/tests/alloc_counter.h"
#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/core/log.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim3d_additive.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/anim_layers.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_attachment.h"
#include "fa/scene/rig3d.h"
#include "fa/scene/serialize.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

constexpr float kDt = 1.0f / 60.0f;

// The rig of skinned_two_bone.gltf (Root, and Tip 1 up from it) with one-key clips whose poses are easy to work out.
struct Project {
    std::filesystem::path dir, old;
    Project() {
        ensure_builtin_components();
        old = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_anim_layers_" + std::to_string(std::uintptr_t(this) % 1000000));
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
        // base: the root yawed 90, the tip bent 30 about Z. aim: the tip bent 90, the root yawed 40.
        hold("base", R"({"bone":"Root","channel":"rotation","keys":[{"t":0,"value":[0,90,0]}]},
                        {"bone":"Tip","channel":"rotation","keys":[{"t":0,"value":[0,0,30]}]})");
        hold("aim", R"({"bone":"Root","channel":"rotation","keys":[{"t":0,"value":[0,40,0]}]},
                       {"bone":"Tip","channel":"rotation","keys":[{"t":0,"value":[0,0,90]}]})");
        hold("tipOnly", R"({"bone":"Tip","channel":"rotation","keys":[{"t":0,"value":[0,0,90]}]})");
        // A kick: the tip goes from 0 to 40 about X and back in 0.5 s, with an event in the middle.
        write("kick.anim.json", R"({"format":"factoria.anim3d/1","duration":0.5,"loop":false,"tracks":[
            {"bone":"Tip","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":0.25,"value":[40,0,0]},
                                                       {"t":0.5,"value":[0,0,0]}]}],
            "events":[{"t":0.25,"name":"kick.hit"}]})");
        write("sway.anim.json", R"({"format":"factoria.anim3d/1","duration":1,"loop":true,"tracks":[
            {"bone":"Tip","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":0.5,"value":[0.4,0,0]},
                                                          {"t":1,"value":[0,0,0]}]}]})");
        // A morph target weight, with the tip bent 90.
        hold("smile", R"({"bone":"Tip","channel":"rotation","keys":[{"t":0,"value":[0,0,90]}]},
                         {"bone":"Tip","channel":"weights","target":"smile","keys":[{"t":0,"value":1}]})");
        write("step.anim.json", R"({"format":"factoria.anim3d/1","duration":1,"loop":true,"tracks":[
            {"bone":"Root","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,0,2]}]}]})");
        // A pose with no length, as a one-key clip of a model file is.
        write("pose.anim.json", R"({"format":"factoria.anim3d/1","duration":0,"loop":false,"tracks":[
            {"bone":"Tip","channel":"rotation","keys":[{"t":0,"value":[0,0,90]}]}]})");
    }
    ~Project() {
        fs::set_project_root(old);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
    static void write(const std::string& path, const std::string& text) { REQUIRE(fs::write_text(path, text).ok()); }
    static void hold(const std::string& name, const std::string& tracks) {
        write(name + ".anim.json",
              R"({"format":"factoria.anim3d/1","duration":1,"loop":true,"tracks":[)" + tracks + "]}");
    }
};

const char* kClips =
    R"("base":"base.anim.json","aim":"aim.anim.json","tipOnly":"tipOnly.anim.json",)"
    R"("kick":"kick.anim.json","sway":"sway.anim.json","step":"step.anim.json","smile":"smile.anim.json",)"
    R"("pose":"pose.anim.json")";

// An Animator on the rig playing `base`, with `rest` (more fields of the component) after it.
Entity add_hero(World& w, const std::string& rest, const std::string& id = "hero") {
    Entity e = w.create(id, id);
    w.add<MeshRenderer>(e).mesh = "rig.gltf";
    Animator& a = w.add<Animator>(e);
    const std::string fields =
        std::format(R"({{"clips":{{{}}},"clip":"base"{}{}}})", kClips, rest.empty() ? "" : ",", rest);
    auto r = object_patch_from_json(*TypeRegistry::global().find("Animator"), &a, Json::parse(fields));
    const std::string err = r.ok() ? std::string() : r.error().to_string();
    INFO(err);
    REQUIRE(r.ok());
    return e;
}

struct Stage {
    Project project;
    World world;
    Entity e;
    std::vector<GameEvent> events;
    explicit Stage(const std::string& rest) { e = add_hero(world, rest); }
    Animator& a() { return *world.get<Animator>(e); }
    void step(int n = 1, float dt = kDt) {
        for (int i = 0; i < n; ++i) {
            world.events().clear();
            update_animators(world, dt);
            for (const GameEvent& g : world.events().game) events.push_back(g);
            world.advance_clock(dt);
            world.flush();
        }
    }
    int count(const std::string& name, const std::string& layer = "") const {
        int n = 0;
        for (const GameEvent& g : events) {
            const auto it = g.data.find("layer");
            const std::string from = it == g.data.end() ? std::string() : it->get<std::string>();
            if (g.name == name && from == layer) ++n;
        }
        return n;
    }
    int node(const char* name) { return a().rt.skeleton->find_node(name); }
    Quat local(const char* name) { return a().rt.pose.rotation.at(std::size_t(node(name))); }
    Vec3 position(const char* name) { return a().rt.pose.translation.at(std::size_t(node(name))); }
};

Quat turn(float x, float y, float z) { return Quat::from_euler_deg({x, y, z}); }

// The angle in degrees between two rotations.
float apart(Quat a, Quat b) {
    const Quat d = a.conjugate() * b;  // by the sine: the cosine of a small angle says nothing in floats
    return degrees(2.0f * std::atan2(std::sqrt(d.x * d.x + d.y * d.y + d.z * d.z), std::abs(d.w)));
}

SkeletonAsset chain_rig() {
    // hips - spine - spine1 - spine2 - { arm_l - hand_l, arm_r }
    SkeletonAsset sk;
    const char* names[] = {"hips", "spine", "spine1", "spine2", "arm_l", "hand_l", "arm_r"};
    const int parents[] = {-1, 0, 1, 2, 3, 4, 3};
    for (int i = 0; i < 7; ++i) {
        SkelNode n;
        n.name = names[i];
        n.parent = parents[i];
        sk.nodes.push_back(std::move(n));
        sk.order.push_back(i);
    }
    sk.nodes[4].role = "arm_upper";
    sk.nodes[4].side = "l";
    sk.nodes[6].role = "arm_upper";
    sk.nodes[6].side = "r";
    return sk;
}

std::vector<float> mask_of(const char* json, std::vector<AnimGraphIssue>* issues = nullptr) {
    const SkeletonAsset sk = chain_rig();
    AnimMaskDef def;
    std::vector<AnimGraphIssue> found = read_anim_mask(Json::parse(json), "/mask", def);
    std::vector<float> out;
    for (AnimGraphIssue& i : anim_mask_weights(sk, def, "/mask", out)) found.push_back(std::move(i));
    if (issues)
        *issues = std::move(found);
    else
        CHECK(found.empty());
    return out;
}

}  // namespace

TEST_CASE("anim layers: a mask by name, wildcard, rig role, weights and feather") {
    CHECK(mask_of(R"({"bones":["spine2"]})") == std::vector<float>{0, 0, 0, 1, 1, 1, 1});
    CHECK(mask_of(R"({"bones":["spine2"],"children":false})") == std::vector<float>{0, 0, 0, 1, 0, 0, 0});
    CHECK(mask_of(R"({"bones":["spine*"],"without":["arm_r"]})") == std::vector<float>{0, 1, 1, 1, 1, 1, 0});
    CHECK(mask_of(R"({"bones":["role:arm_upper.L"]})") == std::vector<float>{0, 0, 0, 0, 1, 1, 0});
    CHECK(mask_of(R"({"bones":"role:arm_upper"})") == std::vector<float>{0, 0, 0, 0, 1, 1, 1});
    CHECK(mask_of(R"({"without":["arm_l"]})") == std::vector<float>{1, 1, 1, 1, 0, 0, 1});
    CHECK(mask_of(R"({"weights":{"spine1":0.25}})") == std::vector<float>{0, 0, 0.25f, 0, 0, 0, 0});
    CHECK(mask_of(R"({"bones":["spine"],"weights":{"arm_r":0}})") == std::vector<float>{0, 1, 1, 1, 1, 1, 0});
    // feather 3: a quarter, a half, three quarters, then the whole weight
    CHECK(mask_of(R"({"bones":["spine"],"feather":3})") == std::vector<float>{0, 0.25f, 0.5f, 0.75f, 1, 1, 1});

    std::vector<AnimGraphIssue> issues;
    mask_of(R"({"bones":["spin2"]})", &issues);
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].pointer == "/mask/bones/0");
    CHECK(issues[0].hint.find("spine2") != std::string::npos);
    mask_of(R"({"bones":["tail*"]})", &issues);
    CHECK(issues.size() == 1);
    mask_of(R"({"bones":["role:upperArn.L"]})", &issues);
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].hint.find("role:arm_upper.L") != std::string::npos);
    mask_of(R"({"bones":["spine"],"without":["spine"]})", &issues);
    CHECK(issues.size() == 1);
    mask_of(R"({"bone":["spine"]})", &issues);
    CHECK_FALSE(issues.empty());
}

TEST_CASE("anim layers: override in local space blends the masked bones by the weight") {
    Stage s(R"("layers":[{"name":"arms","clip":"aim","weight":0.5,"mask":{"bones":["Tip"]}}])");
    s.step();
    CHECK(apart(s.local("Root"), turn(0, 90, 0)) < 0.05f);  // not in the mask
    CHECK(apart(s.local("Tip"), turn(0, 0, 60)) < 0.05f);   // half way from 30 to 90
    REQUIRE(object_patch_from_json(*TypeRegistry::global().find("Animator"), &s.a(),
                                   Json::parse(R"({"layers":[{"name":"arms","clip":"aim"}]})"))
                .ok());
    s.step();  // no mask: every bone, weight 1
    CHECK(apart(s.local("Root"), turn(0, 40, 0)) < 0.05f);
    CHECK(apart(s.local("Tip"), turn(0, 0, 90)) < 0.05f);
}

TEST_CASE("anim layers: a masked layer drives morph targets only when its mask names them") {
    for (const char* morphs : {"", R"(,"morphs":["sm*"])"}) {
        CAPTURE(morphs);
        Stage s(std::format(R"("layers":[{{"name":"face","clip":"smile","weight":0.5,"mask":{{"bones":["Tip"]{}}}}}])",
                            morphs));
        s.step();
        CHECK(apart(s.local("Tip"), turn(0, 0, 60)) < 0.05f);
        const float* weight = s.a().rt.pose.find_weight("smile");
        if (std::string(morphs).empty())
            CHECK((!weight || *weight == 0.0f));
        else {
            REQUIRE(weight);
            CHECK(*weight == doctest::Approx(0.5f));
        }
    }
}

TEST_CASE("anim layers: override in model space keeps the direction of the layer's own pose") {
    for (const float weight : {1.0f, 0.5f}) {
        CAPTURE(weight);
        Stage s(std::format(
            R"("layers":[{{"name":"arms","clip":"aim","space":"model","weight":{},"mask":{{"bones":["Tip"]}}}}])",
            weight));
        s.step();
        const Quat base = turn(0, 90, 0) * turn(0, 0, 30);   // the tip in the model, without the layer
        const Quat layer = turn(0, 40, 0) * turn(0, 0, 90);  // ... and in the layer's own picture
        const Quat expected = weight == 1.0f ? layer : slerp(base, layer, weight);
        CHECK(apart(s.local("Root"), turn(0, 90, 0)) < 0.05f);
        CHECK(apart(s.local("Root") * s.local("Tip"), expected) < 0.05f);
    }
    // A layer clip that turns no parent keeps it at rest in its own picture.
    Stage s(R"("layers":[{"name":"arms","clip":"tipOnly","space":"model","mask":{"bones":["Tip"]}}])");
    s.step();
    CHECK(apart(s.local("Root") * s.local("Tip"), turn(0, 0, 90)) < 0.05f);
}

TEST_CASE("anim layers: an additive layer adds what its clip changes from its first frame") {
    for (const char* space : {"local", "model"}) {
        CAPTURE(space);
        Stage s(std::format(R"("layers":[{{"name":"kick","clip":"kick","mode":"additive","space":"{}"}}])", space));
        s.step(1, 0.0f);
        CHECK(apart(s.local("Tip"), turn(0, 0, 30)) < 0.05f);  // the first frame changes nothing
        s.step(1, 0.25f);
        const Quat base = turn(0, 0, 30), change = turn(40, 0, 0);
        const Quat expected = std::string(space) == "local"
                                  ? base * change
                                  : turn(0, 90, 0).conjugate() * (change * (turn(0, 90, 0) * base));
        CHECK(apart(s.local("Tip"), expected) < 0.05f);
        CHECK(apart(s.local("Root"), turn(0, 90, 0)) < 0.05f);
    }
}

TEST_CASE("anim layers: a layer fires its events with its name and runs its own machine") {
    Stage s(R"("params":{"go":false},"events":{"tag":"mine"},
        "layers":[{"name":"legs","mask":{"bones":["Tip"]},
            "states":{"wait":{"clip":"tipOnly"},"kick":{"clip":"kick","onEnter":"legs.kicking"}},
            "transitions":[{"from":"wait","to":"kick","when":"go"},{"from":"kick","to":"wait","onFinish":true}]}])");
    s.step(2);
    CHECK(apart(s.local("Tip"), turn(0, 0, 90)) < 0.05f);
    REQUIRE(animator_set(s.world, s.e, "go", true).ok());
    s.step();
    CHECK(s.count("legs.kicking", "legs") == 1);
    REQUIRE(animator_set(s.world, s.e, "go", false).ok());
    s.step(20);
    CHECK(s.count("kick.hit", "legs") == 1);
    CHECK(s.count("kick.hit") == 0);
    s.step(30);
    CHECK(s.count("anim.finished", "legs") == 1);
    CHECK(apart(s.local("Tip"), turn(0, 0, 90)) < 0.05f);  // back in `wait`
    CHECK(s.a().state.empty());                            // the Animator's own state is not the layer's
    CHECK(s.a().clip == "base");
}

TEST_CASE("anim layers: weights follow a parameter or setLayerWeight, smoothed only when asked") {
    Stage s(R"("params":{"aiming":0},"layers":[{"name":"up","clip":"tipOnly","weight":"aiming"},
                                               {"name":"other","clip":"aim","weight":0,"mask":{"bones":["Root"]}}])");
    s.step();
    CHECK(apart(s.local("Tip"), turn(0, 0, 30)) < 0.05f);
    REQUIRE(animator_set(s.world, s.e, "aiming", 0.5).ok());
    s.step();
    CHECK(apart(s.local("Tip"), turn(0, 0, 60)) < 0.05f);
    REQUIRE(animator_set_layer_weight(s.world, s.e, "other", 1.0f, 0.5f).ok());
    CHECK(s.a().layers[1]["weight"] == 1.0);
    s.step(1, 0.25f);
    CHECK(apart(s.local("Root"), turn(0, 65, 0)) < 0.05f);  // half way from 90 to 40
    s.step(1, 0.25f);
    CHECK(apart(s.local("Root"), turn(0, 40, 0)) < 0.05f);
    REQUIRE(animator_set_layer_weight(s.world, s.e, "other", 0.0f).ok());
    s.step();
    CHECK(apart(s.local("Root"), turn(0, 90, 0)) < 0.05f);
    const auto bad = animator_set_layer_weight(s.world, s.e, "upp", 1.0f);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().hint.find("'up'") != std::string::npos);
}

TEST_CASE("anim layers: playLayer once plays a clip and goes back, or fades to nothing") {
    Stage s(R"("layers":[{"name":"hit","mask":{"bones":["Tip"]}},
                          {"name":"arms","clip":"tipOnly","mask":{"bones":["Root"],"children":false}}])");
    s.step();
    CHECK(apart(s.local("Tip"), turn(0, 0, 30)) < 0.05f);
    REQUIRE(animator_play_layer(s.world, s.e, "hit", "aim", 0.0f, {true, 0.25f}).ok());
    s.step();
    CHECK(apart(s.local("Tip"), turn(0, 0, 90)) < 0.05f);
    s.step(80);  // the clip (1 s) ends, then fades back over 0.25 s
    CHECK(s.count("anim.finished", "hit") == 1);
    CHECK(apart(s.local("Tip"), turn(0, 0, 30)) < 0.05f);

    // fade in: half way after half the fade
    REQUIRE(animator_play_layer(s.world, s.e, "hit", "tipOnly", 0.5f).ok());
    s.step(1, 0.25f);
    CHECK(apart(s.local("Tip"), turn(0, 0, 60)) < 0.05f);
    s.step(1, 0.25f);
    CHECK(apart(s.local("Tip"), turn(0, 0, 90)) < 0.05f);
    REQUIRE(animator_play_layer(s.world, s.e, "hit", "", 0.5f).ok());
    s.step(1, 0.25f);
    CHECK(apart(s.local("Tip"), turn(0, 0, 60)) < 0.05f);
    s.step(2, 0.25f);
    CHECK(apart(s.local("Tip"), turn(0, 0, 30)) < 0.05f);

    // over a layer that declares a clip: the one-shot plays, then the declared clip is back
    REQUIRE(animator_play_layer(s.world, s.e, "arms", "kick", 0.0f, {true, 0.0f}).ok());
    s.step();
    CHECK(apart(s.local("Root"), turn(0, 90, 0)) < 0.05f);  // tipOnly and kick say nothing of the root
    s.step(40);
    CHECK(s.count("anim.finished", "arms") == 1);
    s.step(40);
    CHECK(s.count("anim.finished", "arms") == 1);

    const auto missing = animator_play_layer(s.world, s.e, "hit", "kik", 0.0f);
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().hint.find("kick") != std::string::npos);
}

TEST_CASE("anim layers: a save in the middle goes on the same, weights, one-shot and all") {
    const std::string fields = R"("layers":[{"name":"sway","clip":"sway","weight":0.7},
        {"name":"hit","mask":{"bones":["Root"]}},
        {"name":"legs","states":{"a":{"clip":"tipOnly"},"b":{"clip":"aim"}},"mask":{"bones":["Tip"]},"weight":0.5}])";
    Stage played(fields), loaded(fields);
    played.step(10);
    REQUIRE(animator_set_layer_weight(played.world, played.e, "sway", 0.25f, 1.0f).ok());
    REQUIRE(animator_play_layer(played.world, played.e, "hit", "aim", 0.2f, {true, 0.3f}).ok());
    REQUIRE(animator_play_layer(played.world, played.e, "legs", "b", 0.0f).ok());
    played.step(20);
    // what Animator.blendState's doc says a save keeps
    const Animator& from = played.a();
    Json saved = Json::object({{"clip", from.clip},
                               {"state", from.state},
                               {"time", from.time},
                               {"speed", from.speed},
                               {"loop", from.loop},
                               {"values", from.values},
                               {"playing", from.playing},
                               {"blendState", from.blendState}});
    REQUIRE(
        object_patch_from_json(*TypeRegistry::global().find("Animator"), &loaded.a(), Json::parse(saved.dump())).ok());
    for (int i = 0; i < 90; ++i) {
        CAPTURE(i);
        played.step();
        loaded.step();
        REQUIRE(played.a().rt.pose.rotation.size() == loaded.a().rt.pose.rotation.size());
        for (std::size_t n = 0; n < played.a().rt.pose.rotation.size(); ++n) {
            REQUIRE(apart(played.a().rt.pose.rotation[n], loaded.a().rt.pose.rotation[n]) < 0.05f);
            REQUIRE(length(played.a().rt.pose.translation[n] - loaded.a().rt.pose.translation[n]) < 1e-5f);
        }
    }
    CHECK(played.a().blendState == loaded.a().blendState);
}

TEST_CASE("anim layers: sync follows the base's cycle, root takes its movement, stop starts them over") {
    // twice as fast if it did not follow: it would be 0.4 out at the step below
    Stage s(R"("layers":[{"name":"sway","clip":"sway","sync":"base","speed":2}])");
    s.step(1, 0.0f);
    s.step(1, 0.25f);  // base (1 s) is a quarter in: so is sway, 0.2 out
    CHECK(s.position("Tip").x == doctest::Approx(0.2f).epsilon(0.001));
    REQUIRE(animator_stop(s.world, s.e).ok());
    CHECK((!s.a().blendState.contains("layerMachines")));

    Stage r(R"("rootMotion":"full","layers":[{"name":"go","clip":"step","root":true}])");
    r.step();
    r.step(1, 0.25f);
    CHECK(r.a().rootDelta.z == doctest::Approx(0.5f).epsilon(0.001));
}

TEST_CASE("anim layers: a weight set or a layer emptied at once shows while everything stands still") {
    Stage s(R"("layers":[{"name":"hit","clip":"aim","loop":false}])");
    s.step(70);  // the layer's clip is over
    s.a().playing = false;
    s.step();
    CHECK(apart(s.local("Tip"), turn(0, 0, 90)) < 0.05f);
    REQUIRE(animator_set_layer_weight(s.world, s.e, "hit", 0.25f, 0.0f).ok());
    s.step();
    CHECK(apart(s.local("Tip"), turn(0, 0, 45)) < 0.05f);
    REQUIRE(animator_play_layer(s.world, s.e, "hit", "", 0.0f).ok());
    s.step();
    CHECK(apart(s.local("Tip"), turn(0, 0, 30)) < 0.05f);
}

TEST_CASE("anim layers: a one-shot with no length ends, and one on a layer with `sync` runs on its own time") {
    Stage s(R"("layers":[{"name":"hit"}])");
    s.step();
    REQUIRE(animator_play_layer(s.world, s.e, "hit", "pose", 0.0f, {true, 0.0f}).ok());
    s.step(3);
    CHECK(s.count("anim.finished", "hit") == 1);
    CHECK(apart(s.local("Tip"), turn(0, 0, 30)) < 0.05f);

    Stage r(R"("layers":[{"name":"hit","clip":"sway","sync":"base"}])");
    r.step(20);
    REQUIRE(animator_play_layer(r.world, r.e, "hit", "kick", 0.0f, {true, 0.0f}).ok());
    r.step(40);  // the kick takes 0.5 s, the base's cycle 1 s
    CHECK(r.count("kick.hit", "hit") == 1);
    CHECK(r.count("anim.finished", "hit") == 1);
}

// How many logged messages hold `needle`, while it lives.
struct LogCount {
    std::shared_ptr<std::atomic<int>> n = std::make_shared<std::atomic<int>>(0);
    int id;
    explicit LogCount(std::string needle)
        : id(add_log_sink([count = n, text = std::move(needle)](const LogEntry& e) {
              if (e.message.find(text) != std::string::npos) ++*count;
          })) {}
    ~LogCount() { remove_log_sink(id); }
};

TEST_CASE("anim layers: setting a weight every step does not read the layers again") {
    const LogCount told("nope");  // said each time the layer's mask is made
    Stage s(R"("layers":[{"name":"arm","clip":"aim","mask":{"bones":["Tip","nope"]}}])");
    s.step();
    for (int i = 1; i <= 5; ++i) {
        REQUIRE(animator_set_layer_weight(s.world, s.e, "arm", 0.1f * float(i), 0.0f).ok());
        s.step();
    }
    CHECK(*told.n == 1);
    CHECK(s.a().layers[0]["weight"].get<double>() == doctest::Approx(0.5));
    CHECK(apart(s.local("Tip"), turn(0, 0, 60)) < 0.05f);
}

TEST_CASE("anim layers: an inline layer may sync with one of the graph file's, and a weight out of range is told") {
    Project project;
    Project::write("hero.animgraph.json", R"({"format":"factoria.animgraph/1",
        "layers":[{"name":"arms","clip":"aim"}]})");
    const LogCount told("to sync with");
    World world;
    add_hero(world, R"("graph":"hero.animgraph.json","layers":[{"name":"tail","clip":"sway","sync":"arms"}])");
    update_animators(world, kDt);
    CHECK(*told.n == 0);
    add_hero(world, R"("layers":[{"name":"tail","clip":"sway","sync":"arms"}])", "alone");
    update_animators(world, kDt);
    CHECK(*told.n == 1);

    std::vector<AnimLayerDef> defs;
    const auto issues = read_anim_layers(Json::parse(R"([{"clip":"aim","weight":2}])"), Json(), "/layers", defs);
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].pointer == "/layers/0/weight");
    REQUIRE(defs.size() == 1);
    CHECK(defs[0].weight == 1.0f);
}

TEST_CASE("anim layers: a graph file declares layers and masks, inline layers replace them by name") {
    Project project;
    Project::write("hero.animgraph.json", R"({"format":"factoria.animgraph/1",
        "masks":{"upper":{"bones":["Tip"]}},
        "layers":[{"name":"arms","mask":"upper","clip":"aim"},{"name":"off","clip":"aim","weight":0}]})");
    World world;
    const Entity e = add_hero(world, R"("graph":"hero.animgraph.json")");
    update_animators(world, kDt);
    Animator& a = *world.get<Animator>(e);
    const std::size_t tip = std::size_t(a.rt.skeleton->find_node("Tip"));
    const std::size_t root = std::size_t(a.rt.skeleton->find_node("Root"));
    CHECK(apart(a.rt.pose.rotation[tip], turn(0, 0, 90)) < 0.05f);
    CHECK(apart(a.rt.pose.rotation[root], turn(0, 90, 0)) < 0.05f);
    a.layers = Json::parse(R"([{"name":"arms","clip":"tipOnly","weight":0.5}])");
    update_animators(world, kDt);
    CHECK(apart(a.rt.pose.rotation[tip], turn(0, 0, 60)) < 0.05f);
}

TEST_CASE("anim layers: worker threads give the same poses, and a warm step allocates nothing") {
    Project project;
    auto run = [&](int threads) {
        if (threads > 0) REQUIRE(jobs::start(jobs::Settings::threads(threads)).ok());
        World world;
        std::vector<Entity> all;
        for (int i = 0; i < 200; ++i)  // 3 nodes each: past the size from which the poses are built as jobs
            all.push_back(add_hero(world,
                                   R"("layers":[{"name":"sway","clip":"sway","weight":0.5},
                                      {"name":"arms","clip":"aim","space":"model","mask":{"bones":["Tip"]}}])",
                                   "h" + std::to_string(i)));
        for (int i = 0; i < 30; ++i) {
            world.events().clear();
            update_animators(world, kDt);
        }
        std::size_t allocations = 0;
        for (int i = 0; i < 90; ++i) {
            world.events().clear();
            const audio_test::AllocCounter::Scope scope;
            update_animators(world, kDt);
            // events are data of their own: the steps that fire one allocate it
            if (threads == 0 && world.events().game.empty()) allocations += scope.count();
        }
        std::string out;
        for (const Entity e : all) {
            const Animator& a = *world.get<Animator>(e);
            for (const Mat4& m : a.palette) out.append(reinterpret_cast<const char*>(&m), sizeof(Mat4));
        }
        if (threads > 0) jobs::stop();
        return std::pair(out, allocations);
    };
    const auto one = run(0);
    const auto many = run(4);
    CHECK_FALSE(one.first.empty());
    CHECK(one.first == many.first);
    if (audio_test::AllocCounter::available) CHECK(one.second == 0);
}

TEST_CASE("anim layers: what hangs from a bone follows the layered pose") {
    Stage s(R"("layers":[{"name":"arms","clip":"aim","mask":{"bones":["Tip"]}}])");
    const Entity sword = s.world.create("sword", "sword");
    s.world.add<Transform>(sword);
    s.world.set_parent(sword, s.e);
    BoneAttachment& attach = s.world.add<BoneAttachment>(sword);
    attach.bone = "Tip";
    attach.offset = {0.0f, 1.0f, 0.0f};  // a metre along the bone
    s.step();
    update_bone_attachments(s.world);
    // The tip is at (0, 1, 0); bent 90 about Z (the layer) under a root yawed 90, its +Y points to the model's +Z.
    const Vec3 at = s.world.world_position(sword);
    CHECK(length(at - Vec3{0.0f, 1.0f, 1.0f}) < 1e-4f);
}

TEST_CASE("anim layers: a character far away (rateByDistance) keeps its layers' time") {
    // Two of the same, one posed every step and one every few: the layer's machine and clock are the same.
    Project project;
    const std::string layers = R"("layers":[{"name":"sway","clip":"sway"}])";
    World world;
    const Entity plain = add_hero(world, layers, "plain");
    const Entity rated = add_hero(world, layers + R"(,"rateByDistance":true)", "rated");
    const Entity cam = world.create("cam", "cam");
    world.add<Camera>(cam).projection = Projection::Perspective;
    world.add<Transform>(cam).position = {0.0f, 0.0f, 500.0f};
    for (int i = 0; i < 31; ++i) {
        world.events().clear();
        update_animation_rates(world, {1.0f, 2.0f});  // the camera is far beyond both: every 4th step
        update_animators(world, kDt);
        world.advance_clock(kDt);
        world.flush();
    }
    const Animator& a = *world.get<Animator>(plain);
    const Animator& b = *world.get<Animator>(rated);
    REQUIRE(b.rt.rateEvery == 4);
    CHECK(a.blendState == b.blendState);
    animator_catch_up(world, rated);
    const std::size_t tip = std::size_t(a.rt.skeleton->find_node("Tip"));
    CHECK(length(a.rt.pose.translation[tip] - b.rt.pose.translation[tip]) < 1e-5f);
}

// ---------------------------------------------------------------------------------------------- clips marked additive --

namespace {

// The two-bone rig with rests that are turned and scaled, so a difference applied in the wrong order shows.
void write_skewed_rig() {
    auto text = fs::read_text("rig.gltf");
    REQUIRE(text.ok());
    Json gltf = Json::parse(*text);
    gltf["nodes"][1]["rotation"] = Json::array({0.0, 0.258819, 0.0, 0.9659258});  // 30 about Y
    gltf["nodes"][1]["scale"] = Json::array({1.5, 1.0, 1.0});
    gltf["nodes"][2]["rotation"] = Json::array({0.1736482, 0.0, 0.0, 0.9848078});  // 20 about X
    gltf["nodes"][2]["scale"] = Json::array({1.0, 2.0, 0.5});
    REQUIRE(fs::write_text("skew.gltf", gltf.dump()).ok());
}

const char* kSource = R"({"format":"factoria.anim3d/1","duration":1,"loop":true,"tracks":[
    {"bone":"Root","channel":"rotation","keys":[{"t":0,"value":[0,20,10]},{"t":0.5,"value":[35,-30,0]},
                                                {"t":1,"value":[0,20,10]}]},
    {"bone":"Root","channel":"translation","keys":[{"t":0,"value":[0,0.2,0]},{"t":0.5,"value":[0.5,0,0.3]},
                                                   {"t":1,"value":[0,0.2,0]}]},
    {"bone":"Tip","channel":"rotation","keys":[{"t":0,"value":[10,0,30]},{"t":0.5,"value":[-25,40,60]},
                                               {"t":1,"value":[10,0,30]}]},
    {"bone":"Tip","channel":"scale","keys":[{"t":0,"value":[1,1,1]},{"t":0.5,"value":[1.4,0.8,1.1]},
                                            {"t":1,"value":[1,1,1]}]}]})";
const char* kStance = R"({"format":"factoria.anim3d/1","duration":1,"loop":true,"tracks":[
    {"bone":"Root","channel":"rotation","keys":[{"t":0,"value":[0,-15,0]}]},
    {"bone":"Root","channel":"translation","keys":[{"t":0,"value":[0.1,0.1,0]}]},
    {"bone":"Tip","channel":"rotation","keys":[{"t":0,"value":[20,0,-40]}]},
    {"bone":"Tip","channel":"scale","keys":[{"t":0,"value":[1.2,1,0.9]}]}]})";

// The additive clip of `source` over `stance` (null: over the rest pose), written as `name`.anim.json.
void write_difference(const char* name, const char* source, const char* stance) {
    const auto skeleton = load_skeleton("skew.gltf");
    REQUIRE(skeleton.ok());
    const Rig3D rig = make_rig3d(**skeleton);
    const auto clip = parse_anim3d(Json::parse(source), "source");
    REQUIRE(clip.ok());
    Pose reference = rig.rest;
    if (stance) {
        const auto held = parse_anim3d(Json::parse(stance), "stance");
        REQUIRE(held.ok());
        sample_anim3d(**held, bind_anim3d(**held, *rig.skeleton), *rig.skeleton, 0.0f, reference);
    }
    auto made = make_additive_anim3d(**clip, rig, reference, {});
    REQUIRE_MESSAGE(made.ok(), (made.ok() ? std::string() : made.error().to_string()));
    CHECK(made->maxRotationError < 0.5f);
    CHECK(made->maxTranslationError < 0.005f);
    CHECK(made->maxScaleError < 0.005f);
    made->clip.additive = Json::object({{"reference", "rest"}});
    Project::write(std::string(name) + ".anim.json", anim3d_to_json(made->clip).dump());
}

// An Animator on the skewed rig with these clips.
Entity add_skewed(World& w, const std::string& id, const std::string& fields) {
    Entity e = w.create(id, id);
    w.add<MeshRenderer>(e).mesh = "skew.gltf";
    Animator& a = w.add<Animator>(e);
    auto r = object_patch_from_json(*TypeRegistry::global().find("Animator"), &a, Json::parse(fields));
    const std::string err = r.ok() ? std::string() : r.error().to_string();
    INFO(err);
    REQUIRE(r.ok());
    return e;
}

}  // namespace

TEST_CASE("anim additive: a made clip over its reference gives the original on every bone, with turned scaled rests") {
    Project project;
    write_skewed_rig();
    Project::write("source.anim.json", kSource);
    Project::write("stance.anim.json", kStance);
    write_difference("over", kSource, kStance);
    write_difference("overRest", kSource, nullptr);
    const std::string clips = R"("clips":{"source":"source.anim.json","stance":"stance.anim.json",)"
                              R"("over":"over.anim.json","overRest":"overRest.anim.json","nothing":"none.anim.json"})";
    Project::write("none.anim.json", R"({"format":"factoria.anim3d/1","duration":1,"loop":true,"tracks":[]})");
    World world;
    const Entity original = add_skewed(world, "original", "{" + clips + R"(,"clip":"source"})");
    const Entity layered = add_skewed(
        world, "layered", "{" + clips + R"(,"clip":"stance","layers":[{"name":"x","clip":"over","mode":"additive"}]})");
    const Entity onRest =
        add_skewed(world, "onRest",
                   "{" + clips + R"(,"clip":"nothing","layers":[{"name":"x","clip":"overRest","mode":"additive"}]})");
    // A marked clip played by itself is applied over the rest pose.
    const Entity alone = add_skewed(world, "alone", "{" + clips + R"(,"clip":"overRest"})");
    auto step = [&](float dt) {
        world.events().clear();
        update_animators(world, dt);
        world.advance_clock(dt);
        world.flush();
    };
    step(0.0f);
    for (int i = 0; i < 8; ++i) {
        CAPTURE(i);
        const Pose want = world.get<Animator>(original)->rt.pose;
        for (const Entity e : {layered, onRest, alone}) {
            CAPTURE(e == layered ? "layered" : e == onRest ? "onRest" : "alone");
            const Pose& got = world.get<Animator>(e)->rt.pose;
            REQUIRE(got.rotation.size() == want.rotation.size());
            for (std::size_t n = 0; n < want.rotation.size(); ++n) {
                CAPTURE(n);
                CHECK(apart(got.rotation[n], want.rotation[n]) < 0.6f);
                CHECK(length(got.translation[n] - want.translation[n]) < 0.006f);
                CHECK(length(got.scale[n] - want.scale[n]) < 0.006f);
            }
        }
        step(0.125f);
    }
}

TEST_CASE("anim additive: two layers add in the order they are listed") {
    Project project;
    write_skewed_rig();
    Project::write("none.anim.json", R"({"format":"factoria.anim3d/1","duration":1,"loop":true,"tracks":[]})");
    auto turned = [](const char* name, const char* degrees) {
        Project::write(std::string(name) + ".anim.json",
                       std::format(R"({{"format":"factoria.anim3d/1","duration":1,"loop":true,)"
                                   R"("additive":{{"reference":"rest"}},"tracks":[{{"bone":"Tip",)"
                                   R"("channel":"rotation","keys":[{{"t":0,"value":{}}}]}}]}})",
                                   degrees));
    };
    turned("pitch", "[60,0,0]");
    turned("roll", "[0,0,60]");
    const std::string clips =
        R"("clips":{"nothing":"none.anim.json","pitch":"pitch.anim.json","roll":"roll.anim.json"},"clip":"nothing")";
    World world;
    const Entity pr = add_skewed(world, "pr",
                                 "{" + clips + R"(,"layers":[{"name":"a","clip":"pitch","mode":"additive"},)" +
                                     R"({"name":"b","clip":"roll","mode":"additive"}]})");
    const Entity rp = add_skewed(world, "rp",
                                 "{" + clips + R"(,"layers":[{"name":"a","clip":"roll","mode":"additive"},)" +
                                     R"({"name":"b","clip":"pitch","mode":"additive"}]})");
    update_animators(world, 0.0f);
    const auto skeleton = load_skeleton("skew.gltf");
    REQUIRE(skeleton.ok());
    const std::size_t tip = std::size_t((*skeleton)->find_node("Tip"));
    const Quat rest = (*skeleton)->nodes[tip].rotation;
    const Quat x = turn(60, 0, 0), z = turn(0, 0, 60);
    CHECK(apart(world.get<Animator>(pr)->rt.pose.rotation[tip], rest * x * z) < 0.05f);
    CHECK(apart(world.get<Animator>(rp)->rt.pose.rotation[tip], rest * z * x) < 0.05f);
    CHECK(apart(rest * x * z, rest * z * x) > 10.0f);
}
