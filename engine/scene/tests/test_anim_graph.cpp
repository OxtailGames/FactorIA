// The animation graph both Animators run (M120): the `when` grammar, *.animgraph.json files (merge with the inline
// fields, hot reload) and the static checks.
#include <doctest.h>

#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <set>
#include <sstream>
#include <string>
#include <vector>

#include "../../audio/tests/alloc_counter.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/animation.h"
#include "fa/scene/serialize.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

// ------------------------------------------------------------------------------- how `when` ran before it had a parser --

double old_value(const Json& values, const std::string& token) {
    if (token == "true") return 1.0;
    if (token == "false") return 0.0;
    char* end = nullptr;
    const double d = std::strtod(token.c_str(), &end);
    if (end != token.c_str() && *end == 0) return d;
    auto it = values.find(token);
    if (it == values.end()) return 0.0;
    if (it->is_boolean()) return it->get<bool>() ? 1.0 : 0.0;
    return it->is_number() ? it->get<double>() : 0.0;
}

bool old_term(const std::string& term, const Json& values, const std::vector<std::string>& triggers) {
    static const char* const ops[] = {">=", "<=", "==", "!=", ">", "<"};
    for (const char* op : ops) {
        const std::size_t at = term.find(op);
        if (at == std::string::npos) continue;
        const double l = old_value(values, std::string(trim(std::string_view(term).substr(0, at)))),
                     r = old_value(values, std::string(trim(std::string_view(term).substr(at + std::strlen(op)))));
        const std::string_view o = op;
        return o == ">="   ? l >= r
               : o == "<=" ? l <= r
               : o == "==" ? l == r
               : o == "!=" ? l != r
               : o == ">"  ? l > r
                           : l < r;
    }
    std::string name = term;
    bool negate = false;
    if (!name.empty() && name[0] == '!') {
        negate = true;
        name = std::string(trim(std::string_view(name).substr(1)));
    }
    const bool trig = std::find(triggers.begin(), triggers.end(), name) != triggers.end();
    return (trig || old_value(values, name) != 0.0) != negate;
}

bool old_condition(const std::string& expr, const Json& values, const std::vector<std::string>& triggers) {
    std::size_t start = 0;
    while (true) {
        const std::size_t at = expr.find("&&", start);
        const std::string term(
            trim(std::string_view(expr).substr(start, at == std::string::npos ? std::string::npos : at - start)));
        if (!term.empty() && !old_term(term, values, triggers)) return false;
        if (at == std::string::npos) return true;
        start = at + 2;
    }
}

bool holds(const std::string& when, const Json& values, const std::vector<std::string>& triggers = {}) {
    return anim_condition_holds(*compile_anim_condition(when), values, triggers);
}

// --------------------------------------------------------------------------------------------------------- a project --

struct TempProject {
    std::filesystem::path dir, old;
    TempProject() {
        ensure_builtin_components();
        old = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_anim_graph_" + std::to_string(std::uintptr_t(this) % 1000000));
        std::filesystem::remove_all(dir);
        std::filesystem::create_directories(dir);
        fs::set_project_root(dir);
        clear_anim_clip_cache();
        clear_anim_graph_cache();
        for (const char* name : {"a", "b", "c"})
            write(std::string(name) + ".anim.json",
                  R"({"format":"factoria.anim/1","duration":1,"loop":true,"tracks":[
                      {"field":"rotation.z","keys":[{"t":0,"value":0},{"t":1,"value":90}]}]})");
    }
    ~TempProject() {
        fs::set_project_root(old);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
    static void write(const std::string& path, const std::string& text) { REQUIRE(fs::write_text(path, text).ok()); }
};

Entity add_animator(World& w, const std::string& id, const char* fields) {
    Entity e = w.create(id, id);
    Animator& a = w.add<Animator>(e);
    REQUIRE(object_patch_from_json(*TypeRegistry::global().find("Animator"), &a, Json::parse(fields)).ok());
    return e;
}

void steps(World& w, int count) {
    for (int i = 0; i < count; ++i) {
        w.events().clear();
        update_animators(w, 1.0f / 60.0f);
        w.advance_clock(1.0f / 60.0f);
        w.flush();
    }
}

int warnings_since(std::uint64_t seq, const std::string& text) {
    int n = 0;
    for (const LogEntry& l : recent_logs(500, LogLevel::Warn, seq))
        if (l.category == "animation" && l.message.find(text) != std::string::npos) ++n;
    return n;
}

const AnimGraphIssue* find_issue(const std::vector<AnimGraphIssue>& list, const std::string& pointer,
                                 const std::string& text = "") {
    for (const AnimGraphIssue& i : list)
        if (i.pointer == pointer && i.message.find(text) != std::string::npos) return &i;
    return nullptr;
}

const char* kGraph = R"j({"format":"factoria.animgraph/1",
    "params":{"speed":0,"hurt":false},
    "states":{"idle":{"clip":"a"},"walk":{"clip":"b"}},
    "transitions":[{"from":"idle","to":"walk","when":"speed > 1 || hurt"},
                   {"from":"walk","to":"idle","when":"!(speed > 1 || hurt)"}]})j";

const char* kClips = R"({"clips":{"a":"a.anim.json","b":"b.anim.json","c":"c.anim.json"},
                         "graph":"hero.animgraph.json"})";

// Animators that ran without a graph and get one from a script, on 2D clips or on a skeleton.
void graph_given_late(bool skeleton) {
    TempProject project;
    const std::string idle = skeleton ? "Bend" : "a", walk = skeleton ? "Slide" : "b";
    if (skeleton) {
        std::error_code ec;
        std::filesystem::copy_file(std::filesystem::path(FA_REPO_ROOT) /
                                       "engine/render/tests/data/skinned_two_bone.gltf",
                                   project.dir / "rig.gltf", ec);
        REQUIRE_FALSE(ec);
    }
    auto graph = [&](const char* param, const std::string& idleClip) {
        return Json::object({{"format", kAnimGraphFormat},
                             {"params", Json::object({{"speed", 0}, {param, 1}})},
                             {"states", Json::object({{"idle", Json::object({{"clip", idleClip}})},
                                                      {"walk", Json::object({{"clip", walk}})}})},
                             {"transitions",
                              Json::array({Json::object({{"from", "idle"}, {"to", "walk"}, {"when", "speed > 1"}})})}})
            .dump();
    };
    TempProject::write("late.animgraph.json", graph("first", idle));
    TempProject::write("other.animgraph.json", graph("second", walk));

    World w;
    auto animator = [&](const std::string& id, Json fields) {
        fields["clip"] = walk;
        if (!skeleton) fields["clips"] = Json::parse(R"({"a":"a.anim.json","b":"b.anim.json"})");
        const Entity e = w.create(id, id);
        if (skeleton) w.add<MeshRenderer>(e).mesh = "rig.gltf";
        REQUIRE(object_patch_from_json(*TypeRegistry::global().find("Animator"), &w.add<Animator>(e), fields).ok());
        return e;
    };
    auto at = [&](Entity e) -> Animator& { return *w.get<Animator>(e); };
    const Json mood = Json::object({{"params", Json::object({{"mood", 2}})}});  // so `values` is not empty
    Json inlined = mood;
    inlined["states"] = Json::object({{"own", Json::object({{"clip", walk}})}});
    const Entity plain = animator("plain", Json::object()), own = animator("own", inlined), set = animator("set", mood),
                 play = animator("play", Json::object());
    steps(w, 5);
    CHECK(at(own).state == "own");

    for (const Entity e : {plain, own, set, play}) at(e).graph = "late.animgraph.json";
    REQUIRE(animator_set(w, set, "speed", 2.0).ok());  // before the step: it must not take the switch with it
    REQUIRE(animator_play(w, play, walk, 0.0f).ok());
    steps(w, 1);
    CHECK(at(plain).state == "idle");
    CHECK(at(plain).clip == idle);
    CHECK(at(plain).values["first"] == 1);
    CHECK(at(own).state == "own");  // the inline state is still one of the machine
    CHECK(at(own).values["first"] == 1);
    CHECK(at(set).state == "walk");  // the start state, then its transition
    CHECK(at(set).clip == walk);
    CHECK(at(play).state == "idle");  // the machine has the last word, as on a first start
    CHECK(at(play).clip == idle);

    // from one graph to another, and a parameter of the new one before the step
    at(plain).graph = "other.animgraph.json";
    REQUIRE(animator_set(w, plain, "second", 5).ok());
    steps(w, 1);
    CHECK(at(plain).values["second"] == 5);
    CHECK(at(plain).state == "idle");
    CHECK(at(plain).clip == walk);  // the state that plays has another definition there

    // back to no machine at all: said, and no state is left behind
    const std::uint64_t before = log_last_seq();
    at(plain).graph.clear();
    steps(w, 3);
    CHECK(at(plain).state.empty());
    CHECK(warnings_since(before, "has no states left") == 1);

    // `sample` starts an Animator itself: the first build of its graph is no switch of graph
    if (!skeleton) {
        const Entity sampled = animator("sampled", Json::object({{"graph", "late.animgraph.json"}}));
        REQUIRE(animator_sample(w, sampled, "a", 0.5f).ok());
        steps(w, 1);
        CHECK(at(sampled).state.empty());
    }
}

}  // namespace

TEST_CASE("anim graph: a `when` that was valid before the parser gives the same result") {
    const Json values = Json::parse(R"({"a":true,"b":false,"speed":1.5,"hp":3,"neg":-2,"zero":0,"my speed":4})");
    const std::vector<std::string> triggers{"hit"};
    const std::vector<std::string> terms{"a",
                                         "!a",
                                         "b",
                                         "!b",
                                         "! a",
                                         "hit",
                                         "!hit",
                                         "nope",
                                         "!nope",
                                         "true",
                                         "false",
                                         "!false",
                                         "zero",
                                         "speed>=1",
                                         "speed < 1",
                                         "hp == 3",
                                         "hp!=3",
                                         "neg>-3",
                                         "-1 < neg",
                                         "speed > 1e0",
                                         ".5<speed",
                                         "a == true",
                                         "speed == hp",
                                         "nope > -1",
                                         "my speed > 3",
                                         "hit == 0",
                                         "speed > = 1",
                                         "!speed >= 1",
                                         "a!b",
                                         "a = b",
                                         "a & b",
                                         "speed >",
                                         "> 1",
                                         "",
                                         "  ",
                                         "1",
                                         "0",
                                         "speed => 1",
                                         "hp > 1 > 0",
                                         "a or b",
                                         "!",
                                         "speed >= nope",
                                         "nan",
                                         "inf > 1",
                                         "0x10 == 16"};
    int compared = 0;
    for (const std::string& x : terms)
        for (const std::string& y : terms)
            for (const std::string& when : {x, x + "&&" + y, x + " && " + y + " && a"}) {
                INFO(when);
                CHECK(holds(when, values, triggers) == old_condition(when, values, triggers));
                ++compared;
            }
    CHECK(compared > 5000);
}

TEST_CASE("anim graph: ||, ! and parentheses") {
    for (int bits = 0; bits < 8; ++bits) {
        const bool a = bits & 1, b = bits & 2, c = bits & 4;
        const Json v = Json::object({{"a", a}, {"b", b}, {"c", c}, {"n", a ? 2 : 0}});
        CHECK(holds("a || b", v) == (a || b));
        CHECK(holds("a || b && c", v) == (a || (b && c)));
        CHECK(holds("(a || b) && c", v) == ((a || b) && c));
        CHECK(holds("!(a || b) && !c", v) == (!(a || b) && !c));
        CHECK(holds("!!a", v) == a);
        CHECK(holds("((n > 1)) || !(n >= 0)", v) == a);
        CHECK(holds("!(n != 2) || b", v) == (a || b));
    }
    // a trigger counts where its name stands alone, also under '!' and '||'
    const Json none = Json::object();
    CHECK(holds("x || jump", none, {"jump"}));
    CHECK_FALSE(holds("!(jump)", none, {"jump"}));
    CHECK_FALSE(holds("jump == 1", none, {"jump"}));
    // the same text is compiled once
    CHECK(compile_anim_condition("a || b").get() == compile_anim_condition("a || b").get());
}

TEST_CASE("anim graph: a `when` that cannot be read says where and what was expected") {
    struct Bad {
        const char* when;
        int column;
        const char* expected;
    };
    for (const Bad& bad :
         {Bad{"speed >", 8, "a parameter"}, Bad{"(a", 3, "')'"}, Bad{"a && (b || )", 12, "a parameter"},
          Bad{"a ||", 5, "a parameter"}, Bad{"a > 1 > 0", 7, "chained"}, Bad{"!a > 1", 2, "'(' after '!'"},
          Bad{"(a) > 1", 5, "parentheses"}, Bad{"a) || b", 2, "'&&'"}, Bad{"", 1, "a parameter"}}) {
        INFO(bad.when);
        const auto c = compile_anim_condition(bad.when);
        CHECK_FALSE(c->valid);
        CHECK(c->column == bad.column);
        CHECK(c->expected.find(bad.expected) != std::string::npos);
        const auto issues = anim_condition_issues(*c, {"a", "b", "speed"});
        REQUIRE(issues.size() == 1);
        CHECK(issues[0].column == bad.column);
        CHECK_FALSE(issues[0].warning);
    }
    // columns count characters, not bytes
    CHECK(compile_anim_condition("\xc3\xa9 >")->column == 4);
    // nesting is bounded
    const std::string deep = std::string(100000, '(') + "a" + std::string(100000, ')');
    CHECK_FALSE(compile_anim_condition(deep)->valid);
    CHECK_FALSE(compile_anim_condition(std::string(100000, '!') + "a")->valid);

    auto only = [](const char* when) {
        auto issues = anim_condition_issues(*compile_anim_condition(when), {"speed", "grounded"});
        REQUIRE(issues.size() == 1);
        return issues[0];
    };
    CHECK(only("sped > 1").message.find("Did you mean 'speed'?") != std::string::npos);
    CHECK_FALSE(only("sped > 1").warning);
    CHECK(only("speed > 1 and grounded").message.find("'&&'") != std::string::npos);
    CHECK(only("speed > 1 and speed < 3").message.find("not the words and, or") != std::string::npos);
    CHECK(only("speed > 1 & grounded").message.find("expected '&&'") != std::string::npos);
    CHECK(only("speed = 1").message.find("expected '=='") != std::string::npos);
    CHECK(only("grunded").warning);  // may be a trigger
    CHECK(anim_condition_issues(*compile_anim_condition("attack && speed > 1"), {"speed"}).empty());
}

TEST_CASE("anim graph: a graph file is the base, the inline fields add or replace by name") {
    AnimGraphAsset file;
    CHECK(parse_anim_graph(Json::parse(kGraph), file).empty());
    Json params, states, transitions;
    merge_anim_graph(&file, Json::parse(R"({"speed":5,"mood":1})"),
                     Json::parse(R"({"walk":{"clip":"c"},"run":{"clip":"c"}})"),
                     Json::parse(R"([{"from":"walk","to":"idle","when":"mood > 0"},
                                     {"from":"walk","to":"run","when":"speed > 9"}])"),
                     params, states, transitions);
    CHECK(params == Json::parse(R"({"speed":5,"hurt":false,"mood":1})"));
    CHECK(states == Json::parse(R"({"idle":{"clip":"a"},"walk":{"clip":"c"},"run":{"clip":"c"}})"));
    CHECK(states.begin().key() == "idle");
    REQUIRE(transitions.size() == 3);
    CHECK(transitions[0]["to"] == "walk");
    CHECK(transitions[1]["when"] == "mood > 0");  // in the place of the file's one of that pair
    CHECK(transitions[2]["to"] == "run");
}

TEST_CASE("anim graph: a file with the wrong shape is reported with pointers") {
    AnimGraphAsset out;
    const auto issues = parse_anim_graph(Json::parse(R"({"format":"factoria.animgraph/2","overlays":[],
        "params":{"a":"x"},"states":{"s":{"clip":3,"loop":"no","speed":true,"blend":1}},
        "transitions":[{"to":1,"fade":"a","onFinish":1,"priority":2}, 7]})"),
                                         out);
    for (const char* pointer : {"/format", "/overlays", "/params/a", "/states/s/clip", "/states/s/loop",
                                "/states/s/speed", "/states/s/blend", "/transitions/0/to", "/transitions/0/fade",
                                "/transitions/0/onFinish", "/transitions/0/priority", "/transitions/1"}) {
        INFO(pointer);
        CHECK(find_issue(issues, pointer));
    }
    CHECK(find_issue(issues, "/states/s/blend", "both `clip` and `blend`"));
    CHECK(find_issue(issues, "/states/s/blend", "object"));
    CHECK(issues.size() == 13);  // "blend": 1 next to "clip" is two faults
    CHECK_FALSE(parse_anim_graph(Json::array(), out).empty());
    // as strict as the schema: `to` is required, and a section is left out rather than null
    const auto strict = parse_anim_graph(Json::parse(R"({"format":"factoria.animgraph/1","states":null,
        "transitions":[{"from":"a","when":"x"}]})"),
                                         out);
    CHECK(find_issue(strict, "/states", "null"));
    CHECK(find_issue(strict, "/transitions/0", "no `to`"));
    CHECK(strict.size() == 2);
}

TEST_CASE("anim graph: static checks of a machine") {
    AnimGraphAsset file;
    REQUIRE(parse_anim_graph(Json::parse(kGraph), file).empty());
    const Json params = Json::parse(R"({"speed":true})");
    const Json states = Json::parse(R"({"walk":{"clip":"wlak"},"lost":{"clip":"a"}})");
    const Json transitions = Json::parse(R"([{"from":"idel","to":"walk","when":"hurt"},
        {"from":"walk","to":"rnu","when":"hurt"},{"from":"lost","to":"idle"},
        {"from":"idle","to":"lost","when":"spede > 1"}])");
    const std::vector<std::string> clips{"a", "b", "walk"};
    AnimGraphCheck check;
    check.file = &file;
    check.params = &params;
    check.states = &states;
    check.transitions = &transitions;
    check.state = "nowhere";
    check.clips = &clips;
    const auto issues = check_anim_graph(check);
    CHECK(find_issue(issues, "/params/speed", "boolean"));
    CHECK(find_issue(issues, "/state", "nowhere"));
    CHECK(find_issue(issues, "/states/walk/clip", "wlak"));
    CHECK(find_issue(issues, "/transitions/0/from", "idel"));
    CHECK(find_issue(issues, "/transitions/1/to", "rnu"));
    CHECK(find_issue(issues, "/transitions/2", "no condition"));
    const AnimGraphIssue* when = find_issue(issues, "/transitions/3/when", "spede");
    REQUIRE(when);
    CHECK(when->column == 1);
    CHECK_FALSE(when->inFile);

    // a machine that is right has nothing to say; a state nothing leads to is a warning
    AnimGraphCheck good;
    good.file = &file;
    good.clips = &clips;
    CHECK(check_anim_graph(good).empty());
    const Json island = Json::parse(R"({"island":{"clip":"a"}})");
    good.states = &island;
    const auto warned = check_anim_graph(good);
    REQUIRE(warned.size() == 1);
    CHECK(warned[0].pointer == "/states/island");
    CHECK(warned[0].warning);
}

TEST_CASE("anim graph: Animator.graph drives the machine and reloads while playing") {
    TempProject project;
    TempProject::write("hero.animgraph.json", kGraph);
    World w;
    const Entity e = add_animator(w, "hero", kClips);
    Animator& a = *w.get<Animator>(e);
    steps(w, 1);
    CHECK(a.state == "idle");
    CHECK(a.clip == "a");
    CHECK(a.values["speed"] == 0);
    REQUIRE(animator_set(w, e, "speed", 2.0).ok());
    steps(w, 1);
    CHECK(a.state == "walk");

    // the playing state gets another clip: it is applied again; a new parameter arrives with its start value
    TempProject::write("hero.animgraph.json", R"({"format":"factoria.animgraph/1",
        "params":{"speed":0,"hurt":false,"tired":3},
        "states":{"idle":{"clip":"a"},"walk":{"clip":"c"}},
        "transitions":[{"from":"idle","to":"walk","when":"speed > 1 || hurt"}]})");
    steps(w, 20);
    CHECK(a.state == "walk");
    CHECK(a.clip == "c");
    CHECK(a.values["tired"] == 3);
    CHECK(a.values["speed"] == 2.0);

    // the playing state disappears: the first state, one warning
    const std::uint64_t before = log_last_seq();
    TempProject::write("hero.animgraph.json", R"({"format":"factoria.animgraph/1",
        "states":{"rest":{"clip":"b"}}})");
    steps(w, 60);
    CHECK(a.state == "rest");
    CHECK(a.clip == "b");
    CHECK(warnings_since(before, "state 'walk' is gone") == 1);

    // a file that stops being readable leaves the last good one, and says so once
    const std::uint64_t broken = log_last_seq();
    TempProject::write("hero.animgraph.json", "{ not json");
    steps(w, 60);
    CHECK(a.state == "rest");
    CHECK(a.clip == "b");
    CHECK(warnings_since(broken, "hero.animgraph.json") == 1);
}

TEST_CASE("anim graph: a missing graph is said once and the inline fields run") {
    TempProject project;
    World w;
    const std::uint64_t before = log_last_seq();
    const Entity e = add_animator(w, "hero", R"({"clips":{"a":"a.anim.json"},"graph":"none.animgraph.json",
                                                 "states":{"only":{"clip":"a"}}})");
    steps(w, 60);
    CHECK(w.get<Animator>(e)->state == "only");
    CHECK(warnings_since(before, "none.animgraph.json") == 1);
}

TEST_CASE("anim graph: a `when` that cannot be read runs as before and warns once per entity") {
    TempProject project;
    World w;
    const std::uint64_t before = log_last_seq();
    const char* fields = R"({"clips":{"a":"a.anim.json","b":"b.anim.json"},"params":{"speed":2},
        "states":{"idle":{"clip":"a"},"walk":{"clip":"b"}},
        "transitions":[{"from":"idle","to":"walk","when":"speed < 1 and speed > 0"},
                       {"from":"idle","to":"walk","when":"sped > 1"}]})";
    const Entity one = add_animator(w, "one", fields), two = add_animator(w, "two", fields);
    steps(w, 30);
    CHECK(w.get<Animator>(one)->state == "idle");
    CHECK(w.get<Animator>(two)->state == "idle");
    CHECK(warnings_since(before, "entity 'one'") == 2);
    CHECK(warnings_since(before, "entity 'two'") == 2);
    CHECK(warnings_since(before, "Did you mean 'speed'?") == 2);
}

TEST_CASE("anim graph: a graph assigned to a started Animator is entered, with 2D clips") { graph_given_late(false); }

TEST_CASE("anim graph: a graph assigned to a started Animator is entered, on a skeleton") { graph_given_late(true); }

TEST_CASE("anim graph: triggers that have not fired take none of the `when` warnings") {
    ensure_builtin_components();
    World w;
    const Entity e = w.create("hero", "hero");
    Animator& a = w.add<Animator>(e);
    a.values = Json::parse(R"({"speed":0})");
    const Json states = Json::parse(R"({"idle":{},"walk":{}})");
    Json transitions = Json::array();
    for (int i = 0; i < 40; ++i)
        transitions.push_back(Json::object({{"to", "walk"}, {"when", "attack_" + std::to_string(i)}}));
    transitions.push_back(Json::object({{"to", "walk"}, {"when", "sped > 1"}}));
    const std::uint64_t before = log_last_seq();
    AnimPick pick;
    const std::string idle = "idle";
    const AnimMachineRuntime machine;
    for (int i = 0; i < 2; ++i)
        CHECK_FALSE(anim_pick_transition(w, e, a, machine, {states, transitions, idle, false, false, false}, pick));
    CHECK(warnings_since(before, "Did you mean 'speed'?") == 1);
    CHECK(warnings_since(before, "attack_") == 0);
}

// The machine itself (the 2D clips it then plays still build their pose in new vectors, as they always have).
TEST_CASE("anim graph: picking a transition allocates nothing once the `when` texts are compiled") {
    if (!audio_test::AllocCounter::available) return;
    ensure_builtin_components();
    World w;
    const Entity e = w.create("hero", "hero");
    Animator& a = w.add<Animator>(e);
    a.values = Json::parse(R"({"speed":0,"hurt":false})");
    const Json graph = Json::parse(kGraph);
    const std::string idle = "idle", walk = "walk";
    const AnimMachineRuntime machine;
    int fired = 0;
    auto drive = [&](bool measure) {
        std::size_t allocations = 0;
        for (int i = 0; i < 60; ++i) {
            a.values["speed"] = (i / 10) % 2 ? 2.0 : 0.0;
            AnimPick pick;
            const audio_test::AllocCounter::Scope scope;
            for (const std::string* state : {&idle, &walk})
                if (anim_pick_transition(w, e, a, machine,
                                         {graph["states"], graph["transitions"], *state, false, false, false}, pick))
                    ++fired;
            if (measure) allocations += scope.count();
        }
        return allocations;
    };
    drive(false);
    CHECK(drive(true) == 0);
    CHECK(fired == 120);
}

TEST_CASE("anim graph: a warm step of the skeleton allocates nothing") {
    if (!audio_test::AllocCounter::available) return;
    TempProject project;
    std::error_code ec;
    std::filesystem::copy_file(std::filesystem::path(FA_REPO_ROOT) / "engine/render/tests/data/skinned_two_bone.gltf",
                               project.dir / "rig.gltf", ec);
    REQUIRE_FALSE(ec);
    World w;
    Entity e = w.create("rig");
    w.add<MeshRenderer>(e).mesh = "rig.gltf";
    Animator& a = w.add<Animator>(e);
    REQUIRE(object_patch_from_json(*TypeRegistry::global().find("Animator"), &a, Json::parse(R"j({
        "params":{"speed":0},
        "states":{"idle":{"clip":"Bend"},"walk":{"clip":"Slide"}},
        "transitions":[{"from":"idle","to":"walk","when":"speed > 1 && !(speed > 9)","fade":0.3},
                       {"from":"walk","to":"idle","when":"speed < 1 || speed > 9","fade":0.3}]})j"))
                .ok());
    std::set<std::string> played;
    auto drive = [&](bool measure) {
        std::size_t allocations = 0;
        for (int i = 0; i < 180; ++i) {
            // every 10 steps: the fade back interrupts the one before it
            if (i % 10 == 0) w.get<Animator>(e)->values["speed"] = (i / 10) % 2 ? 0.0 : 2.0;
            w.events().clear();
            {
                const audio_test::AllocCounter::Scope scope;
                update_animators(w, 1.0f / 60.0f);
                if (measure) allocations += scope.count();
            }
            played.insert(w.get<Animator>(e)->state);
        }
        return allocations;
    };
    drive(false);
    CHECK(drive(true) == 0);
    CHECK(played.size() == 2);
}

TEST_CASE("schemas/animgraph.schema.json lists what the loader accepts") {
    std::ifstream f(std::string(FA_REPO_ROOT) + "/schemas/animgraph.schema.json", std::ios::binary);
    std::stringstream ss;
    ss << f.rdbuf();
    const Json schema = Json::parse(ss.str());
    CHECK(schema["properties"]["format"]["const"] == kAnimGraphFormat);
    auto keys = [](const Json& object) {
        std::set<std::string> out;
        for (auto& [k, v] : object.items()) out.insert(k);
        return out;
    };
    CHECK(keys(schema["properties"]) == std::set<std::string>{"$schema", "format", "params", "states", "transitions",
                                                              "markers", "layers", "masks", "editor"});
    CHECK(keys(schema["$defs"]["layer"]["properties"]) ==
          std::set<std::string>{"name", "weight", "mode", "space", "mask", "clip", "blend", "states", "transitions",
                                "state", "speed", "loop", "sync", "root"});
    CHECK(keys(schema["$defs"]["state"]["properties"]) == std::set<std::string>{"clip", "loop", "speed", "onEnter",
                                                                                "onExit", "blend", "states",
                                                                                "transitions", "entry", "history"});
    CHECK(keys(schema["$defs"]["transition"]["properties"]) ==
          std::set<std::string>{"from", "to", "when", "onFinish", "fade", "sync", "exitTime", "curve", "offset",
                                "interrupt", "onExit"});
    CHECK(keys(schema["$defs"]["blend"]["properties"]) ==
          std::set<std::string>{"type", "x", "y", "space", "sync", "points"});
    CHECK(keys(schema["$defs"]["point"]["properties"]) == std::set<std::string>{"clip", "at", "speed"});
}
