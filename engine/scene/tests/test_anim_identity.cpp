// Bit identity of the Animators over a scripted run (M120). The digests below were recorded with the runtime as it was before
// the state machine moved to anim_graph.cpp and the 3D pose became a list of sources: fades, a fade interrupted half way,
// transitions on a parameter, a trigger and the end of a clip, root motion (planar and full), events of the Animator and of
// clip files, seeks and field writes, and the 2D clips with layers. A digest that moves means a replay of an existing game
// would move too.
#include <doctest.h>

#include <cstdint>
#include <cstring>
#include <filesystem>
#include <format>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/animation.h"
#include "fa/scene/serialize.h"
#include "fa/scene/state_hash.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

struct Digest {
    std::uint64_t h = 0xcbf29ce484222325ULL;
    void bytes(const void* data, std::size_t n) {
        const auto* p = static_cast<const unsigned char*>(data);
        for (std::size_t i = 0; i < n; ++i) {
            h ^= p[i];
            h *= 0x100000001b3ULL;
        }
    }
    void num(std::uint64_t v) { bytes(&v, sizeof v); }
    void f(float v) {
        std::uint32_t u = 0;
        std::memcpy(&u, &v, sizeof u);
        num(u);
    }
    void vec(const Vec3& v) {
        f(v.x);
        f(v.y);
        f(v.z);
    }
    void str(const std::string& s) {
        num(s.size());
        bytes(s.data(), s.size());
    }
};

struct TempProject {
    std::filesystem::path dir, old;
    TempProject() {
        ensure_builtin_components();
        old = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_anim_identity_" + std::to_string(std::uintptr_t(this) % 1000000));
        std::filesystem::remove_all(dir);
        std::filesystem::create_directories(dir / "anim");
        fs::set_project_root(dir);
        clear_anim3d_cache();
        clear_anim_clip_cache();
    }
    ~TempProject() {
        fs::set_project_root(old);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
    static void write(const std::string& path, const std::string& text) { REQUIRE(fs::write_text(path, text).ok()); }
};

void write_rig() {
    std::error_code ec;
    std::filesystem::copy_file(std::filesystem::path(FA_REPO_ROOT) / "engine/render/tests/data/skinned_two_bone.gltf",
                               fs::project_root() / "identity_rig.gltf",
                               std::filesystem::copy_options::overwrite_existing, ec);
    REQUIRE_FALSE(ec);
}

// A looping clip that walks forward while turning, and one that stops at its end.
void write_bone_clips() {
    TempProject::write("anim/nod.anim.json", R"({"format":"factoria.anim3d/1","duration":1.0,"loop":true,"tracks":[
        {"bone":"Tip","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":0.4,"value":[35,0,10],"interp":"bezier"},
                                                   {"t":1,"value":[0,0,0]}]},
        {"bone":"Root","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0.1,0.05,0.8]}]},
        {"bone":"Root","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,40,0]}]}],
        "events":[{"t":0.25,"name":"nod.low","data":{"k":1}},{"t":0.75,"name":"nod.high"}]})");
    TempProject::write("anim/hop.anim.json", R"({"format":"factoria.anim3d/1","duration":1.0,"loop":false,"tracks":[
        {"bone":"Root","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":0.5,"value":[0,0.6,0.3]},
                                                      {"t":1,"value":[0,0,0.9]}]},
        {"bone":"Root","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,90,0]}]},
        {"bone":"Tip","channel":"scale","keys":[{"t":0,"value":[1,1,1]},{"t":1,"value":[1.5,0.5,1]}]}],
        "events":[{"t":0,"name":"hop.off"},{"t":1,"name":"hop.land","data":{"hard":true}}]})");
}

std::string flat_track(const std::string& component, const std::string& field, const std::string& keys) {
    return "{\"path\":\"\",\"component\":\"" + component + "\",\"field\":\"" + field + "\",\"keys\":" + keys + "}";
}

void write_flat_clips() {
    const auto clip = [](const char* name, const char* duration, const char* loop, const std::string& tracks,
                         const char* events) {
        TempProject::write("anim/" + std::string(name) + ".anim.json",
                           std::string("{\"format\":\"factoria.anim/1\",\"duration\":") + duration +
                               ",\"loop\":" + loop + ",\"tracks\":[" + tracks + "],\"events\":" + events + "}");
    };
    clip("still", "1", "true",
         flat_track("Transform", "position", R"([{"t":0,"value":[0,0,0]},{"t":1,"value":[0.3,0.1,0]}])"),
         R"([{"t":0.5,"name":"still.mid"}])");
    clip("sway", "0.8", "true",
         flat_track(
             "Transform", "position",
             R"([{"t":0,"value":[1,0,0]},{"t":0.4,"value":[2,3,0],"interp":"sineInOut"},{"t":0.8,"value":[1,0,0]}])"),
         R"([{"t":0.2,"name":"sway.tick","data":{"n":2}}])");
    clip("shut", "0.3", "false",
         flat_track("Transform", "rotation.z", R"([{"t":0,"value":0},{"t":0.3,"value":90,"interp":"bezier"}])"),
         R"([{"t":0.3,"name":"shut.done"}])");
    clip("flap", "0.5", "true",
         flat_track("Transform", "scale", R"([{"t":0,"value":[1,1,1]},{"t":0.5,"value":[2,0.5,1]}])"), "[]");
}

const char* kBoneStates = R"({
    "idle":{"clip":"Bend"},
    "walk":{"clip":"nod"},
    "run":{"clip":"Slide","speed":1.5},
    "attack":{"clip":"hop","speed":1.25,"onEnter":"swing.start"},
    "spline":{"clip":"Spline","loop":false}})";

const char* kBoneTransitions = R"([
    {"from":"idle","to":"walk","when":"speed > 0.5","fade":0.25},
    {"from":"walk","to":"run","when":"speed > 2 && alive","fade":0.3},
    {"from":"run","to":"walk","when":"speed <= 2","fade":0.2},
    {"from":"walk","to":"idle","when":"speed < 0.5","fade":0.25},
    {"from":"*","to":"attack","when":"attack","fade":0.15},
    {"from":"attack","to":"idle","onFinish":true,"fade":0.2},
    {"from":"idle","to":"spline","when":"!alive","fade":0.1},
    {"from":"spline","to":"idle","onFinish":true}])";

struct Scene {
    World world;
    Entity add(const std::string& id, const Json& fields, const char* model) {
        Entity e = world.create(id);
        if (model) world.add<MeshRenderer>(e).mesh = model;
        Animator& a = world.add<Animator>(e);
        REQUIRE(object_patch_from_json(*TypeRegistry::global().find("Animator"), &a, fields).ok());
        return e;
    }
    Animator& anim(Entity e) { return *world.get<Animator>(e); }
    void events(Digest& d, int& count) {
        for (const GameEvent& ev : world.events().game) {
            d.str(ev.name);
            d.str(ev.data.dump());
            ++count;
        }
    }
    void step(float dt) {
        world.events().clear();
        update_animators(world, dt);
        world.advance_clock(dt);
        world.flush();
    }
};

void digest_bones(Digest& d, const Animator& a) {
    d.str(a.state);
    d.str(a.clip);
    d.f(a.time);
    d.f(a.speed);
    d.num(a.playing);
    d.num(a.loop);
    d.vec(a.rootDelta);
    d.f(a.rootYawDelta);
    const Pose& p = a.rt.pose;
    d.num(p.translation.size());
    for (const Vec3& v : p.translation) d.vec(v);
    for (const Quat& q : p.rotation) d.bytes(&q, sizeof q);
    for (const Vec3& v : p.scale) d.vec(v);
    d.num(a.palette.size());
    for (const Mat4& m : a.palette) d.bytes(m.m, sizeof m.m);
}

void digest_flat(Digest& d, World& w, Entity e) {
    const Transform& t = *w.get<Transform>(e);
    d.vec(t.position);
    d.vec(t.rotation);
    d.vec(t.scale);
    const Animator& a = *w.get<Animator>(e);
    d.str(a.state);
    d.str(a.clip);
    d.f(a.time);
    d.num(a.playing);
    d.num(a.loop);
}

float step_length(int i) {
    if (i == 210) return 1.7f;  // several wraps in one step
    if (i == 57) return 0.0f;
    return i % 7 == 3 ? 1.0f / 30.0f : 1.0f / 60.0f;
}

constexpr int kSteps = 240, kEvery = 30;

// "0123456789abcdef ..." of the digests, one per kEvery steps: a failure shows where the run first differs.
std::string hex(const std::vector<std::uint64_t>& v) {
    std::string out;
    for (std::uint64_t h : v) out += std::format("{}{:016x}", out.empty() ? "" : " ", h);
    return out;
}

}  // namespace

TEST_CASE("anim identity: the skeleton runtime gives the recorded bits (fades, interruptions, root motion, events)") {
    TempProject project;
    write_rig();
    write_bone_clips();
    Scene s;
    const Json clips = Json::parse(R"({"nod":"anim/nod.anim.json","hop":"anim/hop.anim.json"})");
    const Json common =
        Json::object({{"clips", clips},
                      {"params", Json::parse(R"({"speed":0,"attack":false,"alive":true})")},
                      {"states", Json::parse(kBoneStates)},
                      {"transitions", Json::parse(kBoneTransitions)},
                      {"events", Json::parse(R"([{"clip":"nod","time":0.5,"name":"step","data":{"foot":"l"}},
                                                                 {"clip":"Slide","time":0.4,"name":"slide"}])")}});
    Json planar = common, full = common;
    planar["rootMotion"] = "planar";
    full["rootMotion"] = "full";
    full["rootBone"] = "Root";
    full["speed"] = 0.75;
    const Entity a = s.add("planar", planar, "identity_rig.gltf");
    const Entity b = s.add("full", full, "identity_rig.gltf");
    const Entity c = s.add("direct", Json::object({{"clips", clips}, {"clip", "Bend"}, {"rootMotion", "full"}}),
                           "identity_rig.gltf");

    Digest machine, direct, events;
    int eventCount = 0;
    std::vector<std::uint64_t> machineAt, directAt, hashAt;
    Digest hashes;
    std::string states;
    std::string last;
    for (int i = 0; i < kSteps; ++i) {
        const auto set = [&](const char* name, const Json& v) {
            REQUIRE(animator_set(s.world, a, name, v).ok());
            REQUIRE(animator_set(s.world, b, name, v).ok());
        };
        if (i == 10) set("speed", 1.0);
        if (i == 14) set("speed", 3.0);  // half way through the fade to walk
        if (i == 40) set("speed", 1.5);
        if (i == 44) {
            REQUIRE(animator_trigger(s.world, a, "attack").ok());
            REQUIRE(animator_trigger(s.world, b, "attack").ok());
        }
        if (i == 120) set("speed", 1.0);
        if (i == 130) set("speed", 0.0);
        if (i == 150) set("alive", false);
        if (i == 200) {
            set("alive", true);
            set("speed", 1.0);
        }
        if (i == 5) REQUIRE(animator_play(s.world, c, "Slide", 0.5f).ok());
        if (i == 12) REQUIRE(animator_play(s.world, c, "Spline", 0.5f).ok());  // interrupts the fade
        if (i == 20) REQUIRE(animator_play(s.world, c, "Spline", 0.5f).ok());  // already playing
        if (i == 30) s.anim(c).time = 0.7f;
        if (i == 40) s.anim(c).clip = "Bend";
        if (i == 45) s.anim(c).clip.clear();
        if (i == 50) REQUIRE(animator_play(s.world, c, "Slide", 0.0f).ok());
        if (i == 60) REQUIRE(animator_play(s.world, c, "nod", 0.3f).ok());
        if (i == 66) s.anim(c).rootMotion = RootMotionMode::Planar;
        if (i == 70) REQUIRE(animator_stop(s.world, c).ok());
        if (i == 80) REQUIRE(animator_play(s.world, c, "hop", 0.4f).ok());
        if (i == 90) REQUIRE(animator_play(s.world, c, "nod", 0.4f).ok());
        if (i == 100) REQUIRE(animator_play(s.world, c, "hop", 0.4f).ok());
        if (i == 175) REQUIRE(animator_play(s.world, c, "hop", 0.4f).ok());  // again, after it finished
        if (i == 190) s.anim(c).speed = 0.0f;
        if (i == 195) s.anim(c).speed = -2.0f;
        if (i == 198) s.anim(c).speed = 1.0f;
        if (i == 205) REQUIRE(animator_play(s.world, c, "nod", 2.0f).ok());
        if (i == 215) s.anim(c).clips = Json::object({{"nod", "anim/nod.anim.json"}});  // rebound while it fades
        if (i == 220) REQUIRE(animator_play(s.world, c, "Bend", 0.2f).ok());

        s.step(step_length(i));
        s.events(events, eventCount);
        digest_bones(machine, s.anim(a));
        digest_bones(machine, s.anim(b));
        digest_bones(direct, s.anim(c));
        hashes.num(world_state_hash(s.world).hash);
        if (s.anim(a).state != last) {
            last = s.anim(a).state;
            states += std::format("{}@{} ", last, i);
        }
        if (i % kEvery == kEvery - 1) {
            machineAt.push_back(machine.h);
            directAt.push_back(direct.h);
            hashAt.push_back(hashes.h);
        }
    }
    CHECK(states == "idle@0 walk@10 run@14 walk@40 attack@44 idle@88 walk@89 idle@130 spline@150 idle@203 walk@204 ");
    CHECK(eventCount == 41);
    CHECK(hex({events.h}) == "63b56df150c7e064");
    // Recorded again, on purpose, when the clip that fades out began to keep its own `loop` instead of taking that of
    // the state entered ("hop" and "spline" play once, the states they fade with do not). The first two values did not move.
    CHECK(hex(machineAt) == "60b0d1f4dde3fb2e c407796db2e092ef 73bc036ceb6a3f19 aae6a0a70d8723d4 "
                            "fc459034df2bc8ef aa8232fd649c3017 69654648873af5d7 a3a2dc8175e88898");
    CHECK(hex(directAt) == "018774c18ba46d48 19a0933d0cbfe6c8 374c64423fac254f 2d791f60f543ba71 "
                           "7f66eaf5063e1651 190eef416c014925 f904181beae155a1 1423c09365f718c1");
    // hashAt recorded again, on purpose, when MeshRenderer got inGroundTexture and groundBlend, and then the
    // displacement fields: the state hash covers every reflected field of the entity. Events, machine, motion and poses
    // did not move.
    CHECK(hex(hashAt) == "daee5cbba589e8d0 be87105021460cd6 3e87ce7ebfaadd23 41339ff63ebba902 "
                         "f9ea3f3d228668ea e9f7c8b1eb248b17 2d27a2dabfefd802 ae4050effd6309d9");
}

TEST_CASE("anim identity: the 2D clips give the recorded bits (state machine, layers, events)") {
    TempProject project;
    write_flat_clips();
    Scene s;
    const Entity hero = s.add("hero", Json::parse(R"({
        "clips":{"still":"anim/still.anim.json","sway":"anim/sway.anim.json","shut":"anim/shut.anim.json",
                 "flap":"anim/flap.anim.json"},
        "params":{"speed":0,"run":false,"hp":3,"wave":false},
        "states":{"rest":{"clip":"still"},"move":{"clip":"sway","speed":1.5},
                  "blink":{"clip":"shut","onEnter":"blink.start"}},
        "transitions":[{"from":"rest","to":"move","when":"speed>=1&&!run"},
                       {"from":"move","to":"rest","when":"speed < 1 && hp == 3","fade":0.3},
                       {"from":"*","to":"blink","when":"blink"},
                       {"from":"blink","to":"rest","onFinish":true,"fade":0.1},
                       {"from":"move","to":"move","when":"true"}],
        "layers":[{"name":"arm","weight":0.75,"states":{"down":{"clip":"still"},"up":{"clip":"flap","loop":false}},
                   "transitions":[{"from":"down","to":"up","when":"wave","fade":0.1},
                                  {"from":"up","to":"down","onFinish":true}]}],
        "events":[{"clip":"sway","time":0.6,"name":"inline.sway"}]})"),
                              nullptr);

    Digest machine, events;
    int eventCount = 0;
    std::vector<std::uint64_t> machineAt, hashAt;
    Digest hashes;
    std::string states, last;
    for (int i = 0; i < kSteps; ++i) {
        const auto set = [&](const char* name, const Json& v) { REQUIRE(animator_set(s.world, hero, name, v).ok()); };
        if (i == 15) set("speed", 2.0);
        if (i == 18) set("speed", 0.0);  // back before the fade is over
        if (i == 60) set("speed", 1.0);
        if (i == 70) REQUIRE(animator_trigger(s.world, hero, "blink").ok());
        if (i == 100) set("wave", true);
        if (i == 105) set("wave", false);
        if (i == 140) REQUIRE(animator_play(s.world, hero, "flap", 0.4f).ok());
        if (i == 150) REQUIRE(animator_play(s.world, hero, "sway", 0.4f).ok());
        if (i == 160) set("run", true);
        if (i == 170) REQUIRE(animator_stop(s.world, hero).ok());
        if (i == 180) REQUIRE(animator_play(s.world, hero, "shut", 0.0f).ok());

        s.step(step_length(i));
        s.events(events, eventCount);
        digest_flat(machine, s.world, hero);
        hashes.num(world_state_hash(s.world).hash);
        if (s.anim(hero).state != last) {
            last = s.anim(hero).state;
            states += std::format("{}@{} ", last, i);
        }
        if (i % kEvery == kEvery - 1) {
            machineAt.push_back(machine.h);
            hashAt.push_back(hashes.h);
        }
    }
    CHECK(states == "rest@0 move@15 rest@18 move@60 blink@70 rest@86 move@87 ");
    CHECK(eventCount == 19);
    CHECK(hex({events.h}) == "ef2ec3565801c315");
    CHECK(hex(machineAt) == "8af82ba24bcedae6 3841965dc6a227ca cf735b749289f3af 7eac1c8f23cff7df "
                            "348cf7cd4778f480 694706635d0cbec9 69e917b5498bfd01 6e1e510d1d2d393f");
    CHECK(hex(hashAt) == "26a259c5036efa0d 3b37031ed6fb9885 db4636d43b0ba0da e6b876be2f6c14b3 "
                         "3e219f898a491457 573629b7ae6c5c5e 9bba11465649d705 5628f5dc91db6053");
}

// A graph file with a blend state, cross-fades from and into it, `speed` of a state and a sync transition: what the
// blend publishes is part of the state hash.
TEST_CASE("anim identity: a graph file with a blend gives the recorded bits") {
    TempProject project;
    write_rig();
    write_bone_clips();
    clear_anim_graph_cache();
    TempProject::write("anim/move.animgraph.json", R"j({"format":"factoria.animgraph/1",
        "params":{"speed":0,"jump":false},
        "states":{"move":{"blend":{"type":"1d","x":"speed","sync":true,"points":[{"clip":"Bend","at":0},
                                   {"clip":"nod","at":1},{"clip":"Slide","at":3,"speed":1.5}]}},
                  "jump":{"clip":"hop","loop":false,"speed":1.5,"onEnter":"jumped"},
                  "rest":{"clip":"Bend","speed":0.5}},
        "transitions":[{"from":"move","to":"jump","when":"jump","fade":0.15},
                       {"from":"jump","to":"move","onFinish":true,"fade":0.25,"sync":true},
                       {"from":"move","to":"rest","when":"speed < 0","fade":0.2},
                       {"from":"rest","to":"move","when":"speed >= 0"}]})j");
    Scene s;
    const Entity e = s.add("hero", Json::parse(R"({"clips":{"nod":"anim/nod.anim.json","hop":"anim/hop.anim.json"},
                                                   "graph":"anim/move.animgraph.json","rootMotion":"planar"})"),
                           "identity_rig.gltf");
    Digest pose, hashes, events;
    int eventCount = 0;
    std::vector<std::uint64_t> poseAt, hashAt;
    std::string states, last;
    for (int i = 0; i < kSteps; ++i) {
        const auto set = [&](const char* name, const Json& v) { REQUIRE(animator_set(s.world, e, name, v).ok()); };
        if (i == 5) set("speed", 0.6);
        if (i == 30) set("speed", 2.0);
        if (i == 60) set("jump", true);
        if (i == 62) set("jump", false);
        if (i == 130) set("speed", -1.0);
        if (i == 135) set("speed", 2.5);  // back while the fade to rest runs
        if (i == 170) set("jump", true);
        if (i == 171) set("jump", false);
        s.step(step_length(i));
        s.events(events, eventCount);
        digest_bones(pose, s.anim(e));
        hashes.num(world_state_hash(s.world).hash);
        if (s.anim(e).state != last) {
            last = s.anim(e).state;
            states += std::format("{}@{} ", last, i);
        }
        if (i % kEvery == kEvery - 1) {
            poseAt.push_back(pose.h);
            hashAt.push_back(hashes.h);
        }
    }
    CHECK(states == "move@0 jump@60 move@96 rest@130 move@135 jump@170 move@206 ");
    CHECK(eventCount == 12);
    CHECK(hex({events.h}) == "c32933a37462ef8b");
    CHECK(hex(poseAt) == "b151aea722acbcdb 512e481f7cac950a 0cd74cbfc97ed33c a21788623434787d "
                         "33ca3ef2e6fd3210 e8fe5ffc4005593c d1572a2cf36535d7 0df1e35c2fcacf1c");
    // hashAt recorded again, on purpose, when MeshRenderer got inGroundTexture and groundBlend, and then the
    // displacement fields: the state hash covers every reflected field of the entity. Events, machine, motion and poses
    // did not move.
    CHECK(hex(hashAt) == "0f477bfc54bcd1e6 46a157e73921ec87 3749b6029a4bccfc ba094db3992c66a3 "
                         "837a07205529925e c95ed43526a38f74 b03f1c79946fab39 28f1eddafd85ffc8");
}
