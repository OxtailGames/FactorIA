// The full state machine of the Animator (M120): substates, entry and history, exit times, fade curves, frozen fades,
// interruption, speeds that follow a parameter or run backwards, what a save keeps, hot reload and the static checks.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <format>
#include <string>
#include <vector>

#include "../../audio/tests/alloc_counter.h"
#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/core/log.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/animation.h"
#include "fa/scene/serialize.h"
#include "fa/scene/state_hash.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

constexpr float kDt = 0.1f;

std::string bone_clip(const char* duration, bool loop, const char* from, const char* to,
                      const std::string& events = "[]") {
    return std::format(R"j({{"format":"factoria.anim3d/1","duration":{},"loop":{},"tracks":[
        {{"bone":"Tip","channel":"translation","keys":[{{"t":0,"value":[0,{},0]}},{{"t":{},"value":[0,{},0]}}]}}],
        "events":{}}})j",
                       duration, loop, from, duration, to, events);
}

std::string flat_clip(const char* duration, bool loop, const char* from, const char* to) {
    return std::format(R"j({{"format":"factoria.anim/1","duration":{},"loop":{},"tracks":[
        {{"field":"position","keys":[{{"t":0,"value":[{},0,0]}},{{"t":{},"value":[{},0,0]}}]}}]}})j",
                       duration, loop, from, duration, to);
}

// Clips whose value says which one plays: "one", "two" and "three" hold 1, 2 and 3 (the Tip's height, or the x of the
// entity for the 2D ones), "ramp" goes from 0 to 1 in a second and "blink" is a short 3 that does not loop.
struct TempProject {
    std::filesystem::path dir, old;
    TempProject() {
        ensure_builtin_components();
        old = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_anim_machine_" + std::to_string(std::uintptr_t(this) % 1000000));
        std::filesystem::remove_all(dir);
        std::filesystem::create_directories(dir);
        fs::set_project_root(dir);
        clear_anim3d_cache();
        clear_anim_clip_cache();
        clear_anim_graph_cache();
        std::error_code ec;
        std::filesystem::copy_file(std::filesystem::path(FA_REPO_ROOT) /
                                       "engine/render/tests/data/skinned_two_bone.gltf",
                                   dir / "rig.gltf", ec);
        REQUIRE_FALSE(ec);
        write("one.anim.json", bone_clip("1", true, "1", "1"));
        write("two.anim.json", bone_clip("1", true, "2", "2"));
        write("three.anim.json", bone_clip("1", true, "3", "3"));
        write("ramp.anim.json",
              bone_clip("1", true, "0", "1", R"([{"t":0.25,"name":"ramp.a"},{"t":0.75,"name":"ramp.b"}])"));
        write("blink.anim.json", bone_clip("0.2", false, "3", "3"));
        write("flat_one.anim.json", flat_clip("1", true, "1", "1"));
        write("flat_two.anim.json", flat_clip("1", true, "2", "2"));
        write("flat_three.anim.json", flat_clip("1", true, "3", "3"));
        write("flat_ramp.anim.json", flat_clip("1", true, "0", "1"));
        write("flat_blink.anim.json", flat_clip("0.2", false, "3", "3"));
    }
    ~TempProject() {
        fs::set_project_root(old);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
    static void write(const std::string& path, const std::string& text) { REQUIRE(fs::write_text(path, text).ok()); }
};

const char* kClips = R"({"one":"one.anim.json","two":"two.anim.json","three":"three.anim.json",
    "ramp":"ramp.anim.json","blink":"blink.anim.json"})";
const char* kFlatClips = R"({"one":"flat_one.anim.json","two":"flat_two.anim.json","three":"flat_three.anim.json",
    "ramp":"flat_ramp.anim.json","blink":"flat_blink.anim.json"})";

void patch(Animator& a, const Json& fields) {
    REQUIRE(object_patch_from_json(*TypeRegistry::global().find("Animator"), &a, fields).ok());
}

// `machine`: {params, states, transitions}. `flat`: the 2D clips, on an entity with no model.
Entity add_machine(World& w, const std::string& machine, bool flat = false, const std::string& id = "hero") {
    Entity e = w.create(id, id);
    if (flat)
        w.add<Transform>(e);
    else
        w.add<MeshRenderer>(e).mesh = "rig.gltf";
    Animator& a = w.add<Animator>(e);
    Json fields = Json::parse(machine);
    fields["clips"] = Json::parse(flat ? kFlatClips : kClips);
    patch(a, fields);
    return e;
}

struct Run {
    World w;
    Entity e;
    std::vector<std::string> events;
    Json last = Json::object();  // the data of the last event
    explicit Run(const std::string& machine, bool flat = false) { e = add_machine(w, machine, flat); }
    Animator& a() { return *w.get<Animator>(e); }
    void step(float dt = kDt, int count = 1) {
        for (int i = 0; i < count; ++i) {
            w.events().clear();
            update_animators(w, dt);
            for (const GameEvent& g : w.events().game) {
                events.push_back(g.name);
                last = g.data;
            }
            w.advance_clock(dt);
            w.flush();
        }
    }
    void set(const char* name, const Json& value) { REQUIRE(animator_set(w, e, name, value).ok()); }
    void trigger(const char* name) { REQUIRE(animator_trigger(w, e, name).ok()); }
    const std::string& state() { return a().state; }
    float height() {
        const Animator& an = a();
        const int tip = an.rt.skeleton->find_node("Tip");
        REQUIRE(tip >= 0);
        REQUIRE_FALSE(an.rt.pose.translation.empty());
        return an.rt.pose.translation[std::size_t(tip)].y - an.rt.skeleton->nodes[std::size_t(tip)].translation.y;
    }
    float x() { return w.get<Transform>(e)->position.x; }
    std::vector<std::string> taken() { return std::exchange(events, {}); }
};

using Names = std::vector<std::string>;

int warnings_since(std::uint64_t seq, const std::string& text) {
    int n = 0;
    for (const LogEntry& l : recent_logs(500, LogLevel::Warn, seq))
        if (l.category == "animation" && l.message.find(text) != std::string::npos) ++n;
    return n;
}

const char* kLocomotion = R"j({
    "params":{"speed":0,"quit":false},
    "states":{
        "ground":{"onEnter":"in.ground","onExit":"out.ground","entry":[{"when":"speed > 1","to":"walk"},{"to":"stand"}],
            "states":{"stand":{"clip":"one","onEnter":"in.stand","onExit":"out.stand"},
                      "walk":{"clip":"two","onEnter":"in.walk","onExit":"out.walk"}},
            "transitions":[{"from":"stand","to":"walk","when":"speed > 1","fade":0},
                           {"from":"walk","to":"stand","when":"speed <= 1","fade":0},
                           {"from":"*","to":"exit","when":"quit"}]},
        "air":{"clip":"three","onEnter":"in.air","onExit":"out.air"}},
    "transitions":[{"from":"ground","to":"air","when":"jump","fade":0},
                   {"onExit":"ground","to":"air","fade":0},
                   {"from":"air","to":"ground","when":"land","fade":0},
                   {"from":"air","to":"/ground/walk","when":"sprint","fade":0}]})j";

void substates(bool flat) {
    TempProject project;
    Run r(kLocomotion, flat);
    r.step();
    CHECK(r.state() == "ground/stand");
    CHECK(r.a().clip == "one");
    CHECK(r.taken() == Names{"in.stand", "in.ground"});  // inner before outer
    r.set("speed", 2.0);
    r.step();
    CHECK(r.state() == "ground/walk");
    CHECK(r.taken() == Names{"out.stand", "in.walk"});
    // the outer level is tried first
    r.set("speed", 0.0);
    r.trigger("jump");
    r.step();
    CHECK(r.state() == "air");
    CHECK(r.taken() == Names{"out.walk", "out.ground", "in.air"});
    // the entry's conditions choose where the machine starts
    r.set("speed", 2.0);
    r.trigger("land");
    r.step();
    CHECK(r.state() == "ground/walk");
    CHECK(r.taken() == Names{"out.air", "in.walk", "in.ground"});
    r.set("quit", true);
    r.step();
    CHECK(r.state() == "air");  // "exit", then the parent's onExit transition
    r.set("quit", false);
    r.set("speed", 0.0);
    r.trigger("sprint");
    r.step();
    CHECK(r.state() == "ground/walk");  // a path from the root
    r.step();
    CHECK(r.state() == "ground/stand");
}

}  // namespace

TEST_CASE("anim machine: substates, entry, exit and paths on a skeleton") { substates(false); }
TEST_CASE("anim machine: substates, entry, exit and paths with 2D clips") { substates(true); }

TEST_CASE("anim machine: history re-enters where the machine was left") {
    TempProject project;
    for (const bool history : {false, true}) {
        CAPTURE(history);
        Json machine = Json::parse(kLocomotion);
        machine["states"]["ground"]["history"] = history;
        machine["states"]["ground"]["entry"] = "stand";
        machine["states"]["ground"]["transitions"] =
            Json::parse(R"([{"from":"stand","to":"walk","when":"go","fade":0}])");
        Run r(machine.dump());
        r.step();
        r.trigger("go");
        r.step();
        REQUIRE(r.state() == "ground/walk");
        r.trigger("jump");
        r.step();
        r.trigger("land");
        r.step();
        CHECK(r.state() == (history ? "ground/walk" : "ground/stand"));
    }
}

TEST_CASE("anim machine: onEnter and onExit fire once each through an interruption") {
    TempProject project;
    Json machine = Json::parse(kLocomotion);
    machine["transitions"][0]["fade"] = 1.0;
    machine["transitions"][2]["fade"] = 1.0;
    Run r(machine.dump());
    r.step();
    r.taken();
    r.trigger("jump");
    r.step();
    CHECK(r.taken() == Names{"out.stand", "out.ground", "in.air"});
    r.step(kDt, 3);
    r.trigger("land");
    r.step();
    CHECK(r.taken() == Names{"out.air", "in.stand", "in.ground"});
    r.step(kDt, 20);
    CHECK(r.taken().empty());
}

TEST_CASE("anim machine: exitTime counts cycles of the state, the same at 60 and 144 steps a second") {
    TempProject project;
    for (const bool flat : {false, true}) {
        for (const float cycles : {0.75f, 1.5f}) {
            for (const int rate : {60, 144}) {
                CAPTURE(flat);
                CAPTURE(cycles);
                CAPTURE(rate);
                const float dt = 1.0f / float(rate);
                Run r(std::format(R"j({{"states":{{"a":{{"clip":"ramp"}},"b":{{"clip":"two"}}}},
                    "transitions":[{{"from":"a","to":"b","exitTime":{},"fade":0}}]}})j",
                                  cycles),
                      flat);
                int steps = 0;
                while (steps < 1000 && r.state() != "b") {
                    r.step(dt);
                    ++steps;
                }
                // the machine looks before the clip advances, so step n has seen n - 1 steps of the clip
                CHECK(std::fabs(float(steps - 1) * dt - cycles) <= dt + 1e-4f);
            }
        }
    }
}

TEST_CASE("anim machine: exitTime and `when` both have to hold") {
    TempProject project;
    Run r(R"j({"states":{"a":{"clip":"ramp"},"b":{"clip":"two"}},"params":{"go":false},
        "transitions":[{"from":"a","to":"b","exitTime":0.75,"when":"go","fade":0}]})j");
    r.step(kDt, 3);
    r.set("go", true);
    r.step(kDt, 4);
    CHECK(r.state() == "a");
    r.step(kDt, 3);
    CHECK(r.state() == "b");
    Run late(R"j({"states":{"a":{"clip":"ramp"},"b":{"clip":"two"}},"params":{"go":false},
        "transitions":[{"from":"a","to":"b","exitTime":0.75,"when":"go","fade":0}]})j");
    late.step(kDt, 25);
    late.set("go", true);
    late.step();
    CHECK(late.state() == "b");
}

TEST_CASE("anim machine: a fade follows its curve") {
    TempProject project;
    const auto& names = clip_ease_names();
    const int sine = int(std::find(names.begin(), names.end(), "sineIn") - names.begin());
    REQUIRE(sine < int(names.size()));
    for (const bool flat : {false, true}) {
        for (const char* fade : {R"("fade":1,"curve":"sineIn")", R"("fade":{"time":1,"curve":"sineIn"})"}) {
            CAPTURE(flat);
            CAPTURE(fade);
            Run r(std::format(R"j({{"states":{{"a":{{"clip":"one"}},"b":{{"clip":"two"}}}},
                "transitions":[{{"from":"a","to":"b","when":"go",{}}}]}})j",
                              fade),
                  flat);
            r.step();
            r.trigger("go");
            r.step(kDt, 5);
            const float value = flat ? r.x() : r.height();
            CHECK(value == doctest::Approx(1.0f + clip_ease(sine, 0.5f)).epsilon(1e-4));
        }
    }
}

TEST_CASE("anim machine: a frozen fade starts from the pose as it was") {
    TempProject project;
    for (const bool flat : {false, true}) {
        for (const bool frozen : {false, true}) {
            CAPTURE(flat);
            CAPTURE(frozen);
            Run r(std::format(R"j({{"states":{{"a":{{"clip":"ramp"}},"b":{{"clip":"one"}}}},
                "transitions":[{{"from":"a","to":"b","when":"go","fade":{{"time":1{}}}}}]}})j",
                              frozen ? R"(,"from":"frozen")" : ""),
                  flat);
            r.step(kDt, 3);  // the ramp is at 0.3
            r.trigger("go");
            r.step(kDt, 5);  // half of the fade
            const float from = frozen ? 0.3f : 0.8f;
            CHECK((flat ? r.x() : r.height()) == doctest::Approx((from + 1.0f) / 2.0f).epsilon(1e-4));
        }
        // in the middle of another fade: what was on screen, the mix of the two
        Run r(R"j({"states":{"a":{"clip":"one"},"b":{"clip":"two"},"c":{"clip":"ramp"}},
            "transitions":[{"from":"a","to":"b","when":"go","fade":1},
                           {"from":"b","to":"c","when":"stop","fade":{"time":1,"from":"frozen"}}]})j",
              flat);
        r.step();
        r.trigger("go");
        r.step(kDt, 5);
        CHECK((flat ? r.x() : r.height()) == doctest::Approx(1.5f).epsilon(1e-4));
        r.trigger("stop");
        r.step(kDt, 5);
        // half way from the frozen 1.5 to the ramp, which has played 0.5
        CHECK((flat ? r.x() : r.height()) == doctest::Approx(1.0f).epsilon(1e-4));
    }
}

TEST_CASE("anim machine: offset starts the new state part of the way in") {
    TempProject project;
    for (const bool flat : {false, true}) {
        CAPTURE(flat);
        Run r(R"j({"states":{"a":{"clip":"one"},"b":{"clip":"ramp"}},
            "transitions":[{"from":"a","to":"b","when":"go","offset":0.5,"fade":0}]})j",
              flat);
        r.step();
        r.trigger("go");
        r.step();
        CHECK(r.a().time == doctest::Approx(0.6f).epsilon(1e-4));
        CHECK((flat ? r.x() : r.height()) == doctest::Approx(0.6f).epsilon(1e-4));
    }
}

TEST_CASE("anim machine: interrupt says whose transitions may cut a fade") {
    TempProject project;
    for (const bool flat : {false, true}) {
        for (const char* rule : {"", "none", "source", "destination", "any"}) {
            for (const char* flag : {"fromA", "fromB"}) {
                CAPTURE(flat);
                CAPTURE(rule);
                CAPTURE(flag);
                const std::string interrupt = *rule ? std::format(R"(,"interrupt":"{}")", rule) : std::string();
                Run r(std::format(R"j({{"states":{{"a":{{"clip":"one"}},"b":{{"clip":"two"}},"c":{{"clip":"ramp"}}}},
                    "params":{{"fromA":false,"fromB":false}},
                    "transitions":[{{"from":"a","to":"b","when":"go","fade":1{}}},
                                   {{"from":"a","to":"c","when":"fromA"}},
                                   {{"from":"b","to":"c","when":"fromB"}}]}})j",
                                  interrupt),
                      flat);
                r.step();
                r.trigger("go");
                r.step(kDt, 3);
                r.set(flag, true);
                r.step();
                const std::string how = *rule ? rule : "destination";
                const bool cuts = how == "any" || (how == "source" && std::string(flag) == "fromA") ||
                                  (how == "destination" && std::string(flag) == "fromB");
                CHECK(r.state() == (cuts ? "c" : "b"));
                r.step(kDt, 15);  // the fade is over: the state's own transitions, as ever
                CHECK(r.state() == (cuts || std::string(flag) == "fromB" ? "c" : "b"));
            }
        }
    }
}

TEST_CASE("anim machine: an interruption can be interrupted") {
    TempProject project;
    Run r(R"j({"states":{"a":{"clip":"one"},"b":{"clip":"two"},"c":{"clip":"three"},"d":{"clip":"ramp"}},
        "transitions":[{"from":"a","to":"b","when":"go","fade":1,"interrupt":"source"},
                       {"from":"a","to":"c","when":"back","fade":1,"interrupt":"any"},
                       {"from":"b","to":"d","when":"ofB","fade":0.2},
                       {"from":"a","to":"d","when":"away","fade":0.2}]})j");
    r.step();
    r.trigger("go");
    r.step(kDt, 3);
    r.trigger("back");
    r.step(kDt, 3);
    REQUIRE(r.state() == "c");
    // the second interruption was taken as one of `a`, so the fade comes from `a`: b's transitions are over
    r.trigger("ofB");
    r.step();
    CHECK(r.state() == "c");
    r.trigger("away");
    r.step();
    CHECK(r.state() == "d");
    r.step(kDt, 5);
    CHECK(r.a().rt.sources.size() == 1);
}

TEST_CASE("anim machine: a speed that follows a parameter, and one that runs backwards") {
    TempProject project;
    for (const bool flat : {false, true}) {
        CAPTURE(flat);
        Run r(R"j({"states":{"a":{"clip":"ramp","speed":"rate"},"b":{"clip":"ramp","speed":{"param":"rate","scale":0.5,
                   "max":2}},"c":{"clip":"blink","speed":"rate"}},"params":{"rate":1},
                   "transitions":[{"from":"a","to":"b","when":"toB","fade":0},{"from":"b","to":"c","when":"toC","fade":0}]})j",
              flat);
        const auto value = [&] { return flat ? r.x() : r.height(); };
        r.step(kDt, 5);
        CHECK(value() == doctest::Approx(0.5f).epsilon(1e-4));
        r.set("rate", -1.0);
        r.step(kDt, 2);
        CHECK(value() == doctest::Approx(0.3f).epsilon(1e-4));
        CHECK(r.a().speed == 1.0f);  // the size; the direction is the runtime's
        r.taken();
        r.step(kDt, 6);  // over the start of the clip
        CHECK(value() == doctest::Approx(0.7f).epsilon(1e-4));
        if (!flat) CHECK(r.taken() == Names{"ramp.a", "ramp.b"});
        r.set("rate", 0.0);
        r.step(kDt, 4);
        CHECK(value() == doctest::Approx(0.7f).epsilon(1e-4));
        r.set("rate", 10.0);
        r.trigger("toB");
        r.step();
        CHECK(r.a().speed == 2.0f);
        // nothing can go backwards where the clip does not loop
        r.set("rate", -1.0);
        r.trigger("toC");
        r.step(kDt, 3);
        CHECK(r.a().speed == 0.0f);
        CHECK(r.a().time == 0.0f);
    }
}

TEST_CASE("anim machine: a fade ends when the clip that comes in has already ended") {
    TempProject project;
    const char* clipState = R"({"clip":"blink","loop":false})";
    const char* blendState = R"({"blend":{"type":"1d","x":"k","points":[{"clip":"blink","at":0}]},"loop":false})";
    for (const char* kind : {"clip", "blend", "2d"}) {
        CAPTURE(kind);
        const bool flat = std::string(kind) == "2d";
        Run r(std::format(R"j({{"params":{{"k":0}},"states":{{"a":{{"clip":"one"}},"b":{}}},
            "transitions":[{{"from":"a","to":"b","when":"go","fade":0.6}}]}})j",
                          std::string(kind) == "blend" ? blendState : clipState),
              flat);
        r.step();
        r.trigger("go");
        r.step(kDt, 3);
        CHECK_FALSE(r.a().playing);
        r.step(kDt, 8);
        CHECK((flat ? r.x() : r.height()) == doctest::Approx(3.0f).epsilon(1e-4));
        if (!flat) CHECK(r.a().rt.sources.size() == 1);
    }
}

TEST_CASE("anim machine: a script names states by their path") {
    TempProject project;
    for (const bool flat : {false, true}) {
        CAPTURE(flat);
        Run r(kLocomotion, flat);
        r.step();
        r.taken();
        r.a().state = "air";  // as `entity.animator.component.state = ...`
        r.step();
        CHECK(r.state() == "air");
        CHECK(r.a().clip == "three");
        CHECK(r.taken() == Names{"out.stand", "out.ground", "in.air"});
        const std::uint64_t before = log_last_seq();
        r.a().state = "ground/wlak";
        r.step(kDt, 3);
        CHECK(r.state() == "air");
        CHECK(warnings_since(before, "ground/walk") == 1);
        r.set("speed", 2.0);
        r.set("state", "ground/walk");
        r.step();
        CHECK(r.state() == "ground/walk");
        REQUIRE(animator_play(r.w, r.e, "air", 0.0f).ok());
        r.step();
        CHECK(r.state() == "air");
        const auto wrong = animator_play(r.w, r.e, "ground/stnd", 0.0f);
        REQUIRE_FALSE(wrong.ok());
        CHECK(wrong.error().to_string().find("ground/stand") != std::string::npos);
        const auto set = animator_set(r.w, r.e, "state", "nowhere");
        CHECK_FALSE(set.ok());
    }
}

namespace {

// Every feature a save has to keep: a machine with history, exit times, curves, a locked and a frozen fade.
const char* kSaved = R"j({
    "params":{"n":0},
    "states":{
        "low":{"history":true,"entry":"x","states":{"x":{"clip":"ramp"},"y":{"clip":"two"}},
               "transitions":[{"from":"x","to":"y","exitTime":0.8,"fade":0.4,"curve":"sineInOut","interrupt":"none"},
                              {"from":"y","to":"x","exitTime":1.3,"fade":0.5}]},
        "high":{"clip":"three"}},
    "transitions":[{"from":"low","to":"high","exitTime":2.3,"fade":0.6,"interrupt":"any"},
                   {"from":"high","to":"low","exitTime":0.7,"fade":0.3}]})j";

Json save_of(const Animator& a) {
    Json save = Json::object();
    save["clip"] = a.clip;
    save["state"] = a.state;
    save["time"] = a.time;
    save["speed"] = a.speed;
    save["loop"] = a.loop;
    save["values"] = a.values;
    save["playing"] = a.playing;
    save["blendState"] = a.blendState;
    return Json::parse(save.dump());
}

}  // namespace

TEST_CASE("anim machine: a save in the middle goes on as the game did") {
    TempProject project;
    for (const bool flat : {false, true}) {
        int saved = 0;
        for (const int saveAt : {3, 10, 12, 18, 27, 36, 44, 51, 63}) {
            CAPTURE(flat);
            CAPTURE(saveAt);
            Run first(kSaved, flat), second(kSaved, flat);
            first.step(kDt, saveAt);
            const Transform kept = flat ? *first.w.get<Transform>(first.e) : Transform{};
            patch(second.a(), save_of(first.a()));
            if (flat) *second.w.get<Transform>(second.e) = kept;
            if (first.a().blendState.empty()) continue;  // nothing of the new rules yet: a clip resumes as ever
            ++saved;
            for (int i = 0; i < 60; ++i) {
                first.taken();
                second.taken();
                first.step();
                second.step();
                CAPTURE(i);
                REQUIRE(first.state() == second.state());
                REQUIRE(first.a().blendState.dump() == second.a().blendState.dump());
                REQUIRE(first.a().time == doctest::Approx(second.a().time).epsilon(1e-5));
                REQUIRE((flat ? first.x() : first.height()) ==
                        doctest::Approx(flat ? second.x() : second.height()).epsilon(1e-4));
            }
        }
        CHECK(saved >= 5);
    }
}

TEST_CASE("anim machine: a load in the middle of a frozen fade holds the clip it came from") {
    TempProject project;
    const char* machine = R"j({"states":{"a":{"clip":"ramp"},"b":{"clip":"one"}},
        "transitions":[{"from":"a","to":"b","when":"go","fade":{"time":1,"from":"frozen"},"interrupt":"none"}]})j";
    Run first(machine);
    first.step(kDt, 3);
    first.trigger("go");
    first.step(kDt, 2);
    const Json save = save_of(first.a());
    Run second(machine), third(machine);
    patch(second.a(), save);
    patch(third.a(), save);
    for (int i = 0; i < 12; ++i) {
        second.step();
        third.step();
        CHECK(second.height() == third.height());
        CHECK(second.events.empty());  // no onEnter, nothing fires again
    }
    CHECK(second.height() == doctest::Approx(1.0f));
}

TEST_CASE("anim machine: a load knows which way the state played when its first step leaves it") {
    TempProject project;
    for (const bool flat : {false, true}) {
        CAPTURE(flat);
        const char* machine = R"j({"states":{"a":{"clip":"ramp","speed":-1},"b":{"clip":"one"}},
            "transitions":[{"from":"a","to":"b","exitTime":0.35,"fade":1}]})j";
        Run first(machine, flat), second(machine, flat);
        first.step();
        while (first.state() == "a") {
            const Json save = save_of(first.a());
            first.step();
            if (first.state() == "b") {
                patch(second.a(), save);
                second.step();
            }
        }
        REQUIRE(second.state() == "b");
        for (int i = 0; i < 8; ++i) {
            CAPTURE(i);
            CHECK((flat ? first.x() : first.height()) ==
                  doctest::Approx(flat ? second.x() : second.height()).epsilon(1e-4));
            first.step();
            second.step();
        }
    }
}

TEST_CASE("anim machine: the same state hashes with 0, 1 and 3 job threads") {
    TempProject project;
    auto run = [](int threads) {
        const bool started = threads > 0 && jobs::start(jobs::Settings::threads(threads)).ok();
        std::vector<std::uint64_t> hashes;
        {
            World w;
            std::vector<Entity> heroes;
            for (int i = 0; i < 60; ++i) heroes.push_back(add_machine(w, kSaved, false, "h" + std::to_string(i)));
            for (int step = 0; step < 90; ++step) {
                for (std::size_t i = 0; i < heroes.size(); ++i)
                    w.get<Animator>(heroes[i])->playing = (std::size_t(step) + i) % 17 != 0;
                w.events().clear();
                update_animators(w, kDt);
                w.advance_clock(kDt);
                w.flush();
                StateHashOptions options;
                options.includeRuntime = true;
                hashes.push_back(world_state_hash(w, options).hash);
            }
        }
        if (started) jobs::stop();
        return hashes;
    };
    const auto serial = run(0);
    for (const int threads : {1, 3}) {
        CAPTURE(threads);
        CHECK(run(threads) == serial);
    }
}

TEST_CASE("anim machine: a warm step of a machine allocates nothing") {
    if (!audio_test::AllocCounter::available) return;
    TempProject project;
    Run r(kSaved);
    auto drive = [&](bool measure) {
        std::size_t allocations = 0;
        for (int i = 0; i < 600; ++i) {
            r.w.events().clear();
            const std::string before = r.state();
            const std::string saved = r.a().blendState.dump();
            const std::size_t keys = r.a().blendState.size();
            std::size_t count = 0;
            {
                const audio_test::AllocCounter::Scope scope;
                update_animators(r.w, kDt);
                count = scope.count();
            }
            // a step that changes state, or what is saved of it, builds it anew
            if (measure && before == r.state() && keys == r.a().blendState.size() &&
                saved.size() == r.a().blendState.dump().size() && r.w.events().game.empty())
                allocations += count;
        }
        return allocations;
    };
    drive(false);
    CHECK(drive(true) == 0);
}

TEST_CASE("anim machine: a graph file that loses the open substate") {
    TempProject project;
    const auto graph = [](const char* ground) {
        return std::format(R"j({{"format":"factoria.animgraph/1","params":{{"go":false}},
            "states":{{"air":{{"clip":"three"}}{}}}}})j",
                           ground);
    };
    TempProject::write("hero.animgraph.json", graph(R"j(,"ground":{"entry":"stand",
        "onEnter":"in.ground","onExit":"out.ground",
        "states":{"stand":{"clip":"one","onEnter":"in.stand"},"walk":{"clip":"two"}}})j"));
    Run r(R"j({"graph":"hero.animgraph.json","state":"ground/walk"})j");
    r.step();
    REQUIRE(r.state() == "ground/walk");
    const std::uint64_t before = log_last_seq();
    r.taken();
    TempProject::write("hero.animgraph.json", graph(R"j(,"ground":{"entry":"stand","onEnter":"in.ground",
        "onExit":"out.ground","states":{"stand":{"clip":"one","onEnter":"in.stand"}}})j"));
    r.step(kDt, 60);
    CHECK(r.state() == "ground/stand");
    CHECK(r.a().clip == "one");
    CHECK(r.taken() == Names{"in.stand"});  // still in `ground`: it was not entered again
    CHECK(warnings_since(before, "state 'ground/walk' is gone") == 1);
    TempProject::write("hero.animgraph.json", graph(""));
    r.step(kDt, 60);
    CHECK(r.state() == "air");
    CHECK(r.a().clip == "three");
}

TEST_CASE("anim machine: play of the state that plays leaves it alone") {
    TempProject project;
    for (const bool flat : {false, true}) {
        CAPTURE(flat);
        Run r(R"j({"states":{"low":{"entry":"x","onEnter":"in.low","states":{"x":{"clip":"two","onEnter":"in.x"}}},
                             "end":{"clip":"blink"}}})j",
              flat);
        r.step(kDt, 3);
        CHECK(r.taken().size() == 2);
        for (const char* path : {"low", "low/x"}) {
            REQUIRE(animator_play(r.w, r.e, path, 0.0f).ok());
            r.step();
        }
        CHECK(r.a().time == doctest::Approx(0.5f).epsilon(1e-4));
        CHECK(r.a().rt.machine.cycles == doctest::Approx(0.5).epsilon(1e-4));
        CHECK(r.events.empty());
        // one that has ended starts again
        r.a().loop = false;
        REQUIRE(animator_play(r.w, r.e, "end", 0.0f).ok());
        r.a().loop = false;
        r.step(kDt, 5);
        REQUIRE_FALSE(r.a().playing);
        REQUIRE(animator_play(r.w, r.e, "end", 0.0f).ok());
        CHECK(r.a().playing);
        CHECK(r.a().time == 0.0f);
    }
}

namespace {

std::vector<AnimGraphIssue> check_of(const char* machine) {
    const Json json = Json::parse(machine);
    static const std::vector<std::string> clips{"one", "two", "three"};
    static const Json none = Json::object(), empty = Json::array();
    AnimGraphCheck check;
    check.params = json.contains("params") ? &json["params"] : &none;
    check.states = &json["states"];
    check.transitions = json.contains("transitions") ? &json["transitions"] : &empty;
    check.clips = &clips;
    return check_anim_graph(check);
}

bool has_issue(const std::vector<AnimGraphIssue>& list, const std::string& pointer, const std::string& text,
               bool warning) {
    for (const AnimGraphIssue& i : list)
        if (i.pointer == pointer && i.message.find(text) != std::string::npos && i.warning == warning) return true;
    for (const AnimGraphIssue& i : list) MESSAGE(i.pointer, ": ", i.message);
    return false;
}

}  // namespace

TEST_CASE("anim machine: what validation says") {
    ensure_builtin_components();
    for (const AnimGraphIssue& i : check_of(kLocomotion)) FAIL_CHECK(i.pointer << ": " << i.message);
    const auto machine = check_of(R"j({"states":{"a":{"states":{"b":{"clip":"one"}}}}})j");
    CHECK(has_issue(machine, "/states/a", "entry", false));
    const auto entry = check_of(R"j({"states":{"a":{"entry":[{"when":"x","to":"b"}],"states":{"b":{"clip":"one"}}}},
        "params":{"x":false}})j");
    CHECK(has_issue(entry, "/states/a/entry/0/when", "when", false));
    const auto shut =
        check_of(R"j({"states":{"a":{"clip":"one","speed":0},"m":{"entry":"b","states":{"b":{"clip":"one"}}}},
        "transitions":[{"from":"a","to":"m","exitTime":0.5},{"from":"a","to":"m"}]})j");
    CHECK(has_issue(shut, "/states/a/speed", "loop", true) == false);
    CHECK(has_issue(shut, "/transitions/0/exitTime", "exitTime", false));
    CHECK(has_issue(shut, "/transitions/1", "no condition", false));
    CHECK(has_issue(shut, "/states/m", "leaves", true));
    const auto shadowed = check_of(R"j({"states":{"a":{"clip":"one"},"b":{"clip":"two"}},"params":{"x":false},
        "transitions":[{"from":"a","to":"b","when":"x"},{"from":"a","to":"b","when":"x","fade":0},
                       {"from":"b","to":"a","when":"x"}]})j");
    CHECK(has_issue(shadowed, "/transitions/1", "never wins", true));
    const auto wrong = check_of(R"j({"states":{"a":{"clip":"one"},"b":{"clip":"two"}},
        "transitions":[{"from":"a","to":"b","when":"go","curve":"sinIn","interrupt":"nun","sync":true,"offset":1},
                       {"from":"b","to":"exit","when":"go"}]})j");
    CHECK(has_issue(wrong, "/transitions/0/curve", "sinIn", false));
    CHECK(has_issue(wrong, "/transitions/0/interrupt", "nun", false));
    CHECK(has_issue(wrong, "/transitions/0/offset", "both", false));
    CHECK(has_issue(wrong, "/transitions/1/to", "exit", false));
}

TEST_CASE("anim machine: states without length are passed one a step, and said once") {
    TempProject project;
    Run r(R"j({"states":{"a":{},"b":{}},"params":{"on":true},
        "transitions":[{"from":"a","to":"b","when":"on","fade":0},{"from":"b","to":"a","when":"on","fade":0}]})j");
    const std::uint64_t before = log_last_seq();
    r.step(kDt, 80);
    CHECK(warnings_since(before, "no length") == 1);
}

TEST_CASE("anim machine: a 2D layer runs a machine of its own") {
    TempProject project;
    Run r(R"j({"clip":"one","params":{"go":false},"layers":[{"name":"top","mask":[],
        "states":{"rest":{"clip":"two"},"act":{"entry":"first","states":{"first":{"clip":"ramp","speed":-1}}}},
        "transitions":[{"from":"rest","to":"act","when":"go","fade":0.4,"curve":"linear"},
                       {"from":"act","to":"rest","exitTime":1.0,"fade":0}]}]})j",
          true);
    r.step(kDt, 2);
    CHECK(r.x() == doctest::Approx(2.0f));
    r.set("go", true);
    r.step(kDt, 5);
    r.set("go", false);
    CHECK(r.x() == doctest::Approx(0.5f).epsilon(1e-4));  // the ramp, run backwards from its start
    r.step(kDt, 6);
    CHECK(r.x() == doctest::Approx(2.0f));
}
