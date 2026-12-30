// The logic of the Animation panel's Graph tab (anim_graph_model.h): the view of a level and its automatic layout, what a
// click hits, where a finding points, the completion of a condition, and the animator.* calls each edit makes, with their
// undo merged into one step, run against the real commands on a project made for each case.
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>

#include "anim_graph_model.h"
#include "doctest.h"
#include "fa/authoring/authoring.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"

using namespace fa;
using namespace fa::editor;

namespace {

Json graph_json() {
    return Json::parse(R"({
        "params": {"speed": 0, "armed": false},
        "states": {
            "idle": {"clip": "idle"},
            "move": {"blend": {"type": "1d", "x": "speed", "points": [{"clip": "walk", "at": 0}, {"clip": "run", "at": 1}]}},
            "combo": {"states": {"a": {"clip": "a"}, "b": {"clip": "b"}}, "entry": "a",
                      "transitions": [{"from": "a", "to": "b", "onFinish": true}, {"from": "b", "to": "exit", "exitTime": 1},
                                      {"from": "b", "to": "/idle", "when": "!armed"}]}
        },
        "layers": [{"name": "arms", "states": {"rest": {"clip": "rest"}}}],
        "transitions": [
            {"from": "idle", "to": "move", "when": "speed > 0.1"},
            {"from": "move", "to": "idle", "when": "speed < 0.1"},
            {"from": "idle", "to": "move", "when": "armed", "exitTime": 0.5},
            {"from": "*", "to": "combo", "when": "armed"},
            {"onExit": "combo", "to": "idle"}
        ]})");
}

// A headless project with that graph in a.animgraph.json and the real animator.* commands. Every call is recorded;
// `refuse` makes one command fail without running it, to see what a half done edit leaves.
struct Project {
    std::filesystem::path dir;
    Engine engine;
    std::vector<std::pair<std::string, Json>> calls;
    std::string refuse;

    Project() {
        static const bool installed = (fa::authoring::install(), true);
        (void)installed;
        dir = fs::make_temp_dir("fa_anim_graph").value();
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"Graph","id":"com.example.graph",
                   "display":{"width":320,"height":180,"scaleMode":"pixelPerfect"}})";
        Json graph = graph_json();
        graph["format"] = "factoria.animgraph/1";
        std::ofstream(dir / "a.animgraph.json", std::ios::binary) << graph.dump(2);
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.editorMode = true;
        c.graphics = false;  // two of these are open at once in some cases, and one engine per process may draw
        std::string err;
        REQUIRE_MESSAGE(engine.init(c, nullptr, &err), err);
    }
    ~Project() {
        engine.shutdown();
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
    CommandResult operator()(const std::string& name, const Json& args) {
        calls.emplace_back(name, args);
        if (name == refuse) {
            CommandResult r;
            r.error = Json::object({{"code", "invalid_argument"}, {"message", "no."}, {"hint", "Try another."}});
            return r;
        }
        return engine.commands().call(name, args);
    }
    std::string file() const {
        std::ifstream in(dir / "a.animgraph.json", std::ios::binary);
        return std::string(std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>());
    }
    std::vector<std::string> names() const {
        std::vector<std::string> out;
        for (const auto& c : calls)
            if (c.first != "animator.get") out.push_back(c.first);
        return out;
    }
    const Json& args_of(const std::string& name) const {
        for (const auto& c : calls)
            if (c.first == name) return c.second;
        static const Json none;
        return none;
    }
};

struct Opened {
    Project project;
    AnimGraphModel model{".", [this](const std::string& n, const Json& a) { return project(n, a); }};
    Opened() { REQUIRE_MESSAGE(model.open("a.animgraph.json", ""), model.error()); }
};

// The inline fields of an Animator, on an entity of the project's world.
void spawn_hero(Project& project) {
    const CommandResult r = project.engine.commands().call("scene.spawn", Json::parse(R"({"id":"hero","components":{
        "Animator":{"states":{"idle":{"clip":"idle"},"walk":{"clip":"walk"}},
                    "transitions":[{"from":"idle","to":"walk","onFinish":true}]}}})"));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
}

bool overlaps(const AnimViewNode& a, const AnimViewNode& b) {
    return a.x < b.x + b.w && b.x < a.x + a.w && a.y < b.y + b.h && b.y < a.y + a.h;
}

}  // namespace

TEST_CASE("animation graph view: nodes, arrows and the automatic layout") {
    const Json g = graph_json();
    const AnimView v = build_anim_view(g["states"], g["transitions"], Json(), Json::object(), "");
    REQUIRE(v.nodes.size() == 5);  // three states, entry and any state
    CHECK(v.nodes[0].kind == AnimNodeKind::Clip);
    CHECK(v.nodes[0].start);
    CHECK(v.nodes[1].kind == AnimNodeKind::Blend);
    CHECK(v.nodes[1].detail == "1D blend: speed");
    CHECK(v.nodes[2].kind == AnimNodeKind::Machine);
    CHECK(v.nodes[2].detail == "2 states");
    CHECK(v.find("exit") == -1);
    for (std::size_t i = 0; i < v.nodes.size(); ++i)
        for (std::size_t j = i + 1; j < v.nodes.size(); ++j) CHECK_FALSE(overlaps(v.nodes[i], v.nodes[j]));

    // Five transitions and the arrow of the entry.
    REQUIRE(v.edges.size() == 6);
    CHECK(v.edges[0].label == "speed > 0.1");
    CHECK(v.edges[2].label == "armed, exit 0.5");
    CHECK(v.edges[0].slots == 3);  // two one way, one the other: side by side
    CHECK(v.edges[1].slot == 1);
    CHECK(v.edges[4].fromMachineExit);
    CHECK(v.edges[4].from == v.find("combo"));
    CHECK(v.edges[5].index == -1);
    CHECK(v.edges[5].from == v.find("entry"));

    // The same input gives the same view.
    const AnimView again = build_anim_view(g["states"], g["transitions"], Json(), Json::object(), "");
    for (std::size_t i = 0; i < v.nodes.size(); ++i) {
        CHECK(again.nodes[i].x == v.nodes[i].x);
        CHECK(again.nodes[i].y == v.nodes[i].y);
    }

    // A saved position wins, and no automatic node lands on it.
    const Json layout = Json::object({{"idle", Json::array({v.nodes[1].x, v.nodes[1].y})}});
    const AnimView moved = build_anim_view(g["states"], g["transitions"], Json(), layout, "");
    CHECK(moved.nodes[0].x == v.nodes[1].x);
    CHECK_FALSE(overlaps(moved.nodes[0], moved.nodes[1]));
}

TEST_CASE("animation graph view: inside a machine") {
    const Json combo = graph_json()["states"]["combo"];
    const AnimView v = build_anim_view(combo["states"], combo["transitions"], combo["entry"], Json::object(), "combo");
    CHECK(v.find("combo/a") == 0);
    const int exit = v.find("combo/exit");
    REQUIRE(exit >= 0);
    REQUIRE(v.edges.size() == 4);
    CHECK(v.edges[1].to == exit);
    CHECK(v.edges[2].to == exit);  // "/idle" leaves the level
    CHECK(v.edges[2].label == "!armed -> /idle");
    CHECK(v.edges[0].label == "on finish");

    // A list as `entry`: one arrow per choice, with its condition.
    const Json entry = Json::parse(R"([{"when": "armed", "to": "b"}, {"to": "a"}])");
    const AnimView list = build_anim_view(combo["states"], Json::array(), entry, Json::object(), "combo");
    REQUIRE(list.edges.size() == 2);
    CHECK(list.edges[0].label == "armed");
    CHECK(list.edges[1].label == "otherwise");
}

TEST_CASE("animation graph view: hit tests") {
    const Json g = graph_json();
    const AnimView v = build_anim_view(g["states"], g["transitions"], Json(), Json::object(), "");
    const AnimViewNode& idle = v.nodes[0];
    CHECK(anim_hit_node(v, idle.x + 5, idle.y + 5) == 0);
    CHECK(anim_hit_node(v, idle.x - 30, idle.y - 30) == -1);
    for (std::size_t i = 0; i < v.edges.size(); ++i) {  // the middle of each arrow finds it, not its neighbour
        const std::vector<Vec2>& p = v.edges[i].path;
        REQUIRE(p.size() >= 2);
        const std::size_t k = p.size() / 2;
        const float x = (p[k - 1].x + p[k].x) * 0.5f, y = (p[k - 1].y + p[k].y) * 0.5f;
        CHECK(anim_hit_edge(v, x, y, 4.0f) == int(i));
    }
    CHECK(anim_hit_edge(v, -500.0f, -500.0f, 6.0f) == -1);
}

TEST_CASE("animation graph view: an arrow goes round a node that is in its way") {
    const Json states = Json::parse(R"({"a": {"clip": "c"}, "b": {"clip": "c"}, "c": {"clip": "c"}})");
    const Json transitions = Json::parse(R"([{"from": "c", "to": "a"}, {"from": "a", "to": "c"}])");
    const Json layout = Json::parse(R"({"a": [200, 0], "b": [500, 0], "c": [800, 0]})");
    const AnimView v = build_anim_view(states, transitions, Json(), layout, "");
    const AnimViewNode& b = v.nodes[std::size_t(v.find("b"))];
    float side[2] = {0, 0};
    for (std::size_t i = 0; i < 2; ++i) {
        const std::vector<Vec2>& p = v.edges[i].path;
        CHECK(p.size() > 2);
        for (const Vec2& at : p) CHECK_FALSE((at.x > b.x && at.x < b.x + b.w && at.y > b.y && at.y < b.y + b.h));
        side[i] = p[p.size() / 2].y - (b.y + b.h * 0.5f);
        CHECK(anim_hit_edge(v, p[p.size() / 2].x, p[p.size() / 2].y, 4.0f) == int(i));
    }
    CHECK(side[0] * side[1] < 0);  // there and back on opposite sides
}

TEST_CASE("animation graph view: 200 states lay out without overlaps") {
    Json states = Json::object(), transitions = Json::array();
    for (int i = 0; i < 200; ++i) {
        states["s" + std::to_string(i)] = Json::object({{"clip", "c"}});
        if (i)
            transitions.push_back(Json::object({{"from", "s" + std::to_string(i / 3)},
                                                {"to", "s" + std::to_string(i)},
                                                {"when", "speed > " + std::to_string(i)}}));
    }
    const AnimView v = build_anim_view(states, transitions, Json(), Json::object(), "");
    REQUIRE(v.nodes.size() == 202);
    int hits = 0;
    for (std::size_t i = 0; i < v.nodes.size(); ++i)
        for (std::size_t j = i + 1; j < v.nodes.size(); ++j) hits += overlaps(v.nodes[i], v.nodes[j]) ? 1 : 0;
    CHECK(hits == 0);
}

TEST_CASE("animation graph: where a finding points") {
    const Json doc = Json::parse(R"({"layers": [{"name": "upper"}]})");
    AnimPlace p = anim_place_of(doc, "/states/combo/states/b/clip");
    CHECK(p.found);
    CHECK(p.machine == "combo");
    CHECK(p.state == "b");
    p = anim_place_of(doc, "/layers/0/states/wave");
    CHECK(p.layer == "upper");
    CHECK(p.state == "wave");
    p = anim_place_of(doc, "/states/combo/transitions/2/when");
    CHECK(p.machine == "combo");
    CHECK(p.transition == 2);
    p = anim_place_of(doc, "layer upper: combo/b");
    CHECK(p.layer == "upper");
    CHECK(p.machine == "combo");
    CHECK(p.state == "b");
    p = anim_place_of(doc, "layer upper");
    CHECK(p.found);
    CHECK(p.state.empty());
    CHECK_FALSE(anim_place_of(doc, "/layers/7/states/x").found);
    CHECK_FALSE(anim_place_of(doc, "/layers/99999999999999999999").found);
    CHECK_FALSE(anim_place_of(doc, "/graph").found);
    CHECK_FALSE(anim_place_of(doc, "").found);
}

TEST_CASE("animation graph: completing a condition") {
    const Json params = Json::parse(R"({"speed": 0, "spin": 0, "armed": false})");
    CHECK(anim_condition_completions("sp", params) == std::vector<std::string>{"speed", "spin"});
    CHECK(anim_condition_completions("speed > 1 && ar", params) == std::vector<std::string>{"armed"});
    CHECK(anim_condition_completions("speed", params).empty());
    CHECK(anim_condition_completions("speed > 1", params).empty());
    CHECK(anim_condition_completions("!", params).size() == 3);
    CHECK(anim_apply_completion("speed > 1 && ar", "armed") == "speed > 1 && armed");
}

TEST_CASE("animation graph edits: one command, one undo, the revision goes along") {
    Opened o;
    const std::string before = o.project.file();
    const std::string revision = o.model.revision();
    REQUIRE_FALSE(revision.empty());
    const AnimGraphEdit e = o.model.add_transition("move", "combo", Json::object({{"when", "armed"}}));
    CHECK_MESSAGE(e.ok, e.error);
    CHECK(o.project.names() == std::vector<std::string>{"animator.set_transition"});
    const Json& args = o.project.args_of("animator.set_transition");
    CHECK(args.value("graph", "") == "a.animgraph.json");
    CHECK(args.value("revision", "") == revision);
    CHECK(args["fields"].value("from", "") == "move");
    CHECK(args["fields"].value("when", "") == "armed");
    REQUIRE(e.undo.is_object());
    CHECK(e.undo["files"][0].value("text", "") == before);
    CHECK(o.model.revision() != revision);
    const std::string after = o.project.file();

    const AnimGraphEdit back = o.model.restore(e.undo);  // undo
    CHECK_MESSAGE(back.ok, back.error);
    CHECK(o.project.file() == before);
    CHECK(o.model.revision() == revision);
    CHECK(o.model.restore(back.undo).ok);  // redo
    CHECK(o.project.file() == after);
}

TEST_CASE("animation graph edits: a move writes the places and does not read the graph again") {
    Opened o;
    const std::string revision = o.model.revision();
    const std::size_t before = o.project.names().size();
    const AnimGraphEdit e = o.model.move_nodes({{"idle", Vec2{12.345f, -8}}});
    REQUIRE_MESSAGE(e.ok, e.error);
    CHECK_FALSE(e.undo.is_null());
    const std::vector<std::string> names = o.project.names();
    CHECK(std::vector<std::string>(names.begin() + std::ptrdiff_t(before), names.end()) ==
          std::vector<std::string>{"animator.set_layout"});
    // What is held is what the file says now.
    const CommandResult r = o.project.engine.commands().call("animator.get", Json{{"graph", "a.animgraph.json"}});
    REQUIRE(r.ok);
    CHECK(o.model.doc()["layout"] == r.result["layout"]);
    CHECK(o.model.revision() == revision);
    CHECK(o.model.revision() == r.result.value("revision", ""));
    const AnimView& v = o.model.view();
    CHECK(v.nodes[std::size_t(v.find("idle"))].x == doctest::Approx(12.34).epsilon(0.001));

    // A refused move reads it again and changes nothing.
    const std::string file = o.project.file();
    o.project.refuse = "animator.set_layout";
    CHECK_FALSE(o.model.move_nodes({{"idle", Vec2{1, 1}}}).ok);
    CHECK(o.project.file() == file);
    CHECK(v.nodes.size() == o.model.view().nodes.size());
}

TEST_CASE("animation graph edits: undo of merged moves, and undo after somebody else wrote the file") {
    Opened o;
    const std::string before = o.project.file();
    AnimGraphEdit first = o.model.move_nodes({{"idle", Vec2{10, 20}}});
    REQUIRE_MESSAGE(first.ok, first.error);
    const AnimGraphEdit second = o.model.move_nodes({{"idle", Vec2{30, 40}}});
    REQUIRE_MESSAGE(second.ok, second.error);
    anim_merge_undo(first.undo, second.undo);
    SUBCASE("the merged step goes back to before the first") {
        const AnimGraphEdit back = o.model.restore(first.undo);
        CHECK_MESSAGE(back.ok, back.error);
        CHECK(o.project.file() == before);
    }
    SUBCASE("a file written since is not overwritten") {
        Json graph = Json::parse(o.project.file());
        graph["params"]["extra"] = 1;
        std::ofstream(o.project.dir / "a.animgraph.json", std::ios::binary) << graph.dump(2);
        const std::string theirs = o.project.file();
        const AnimGraphEdit back = o.model.restore(first.undo);
        CHECK_FALSE(back.ok);
        CHECK_MESSAGE(back.error.find("changed outside") != std::string::npos, back.error);
        CHECK(o.project.file() == theirs);
    }
}

TEST_CASE("animation graph edits: several calls are one step, and a refusal takes them back") {
    Opened o;
    const std::string before = o.project.file();
    SUBCASE("delete two transitions and a state: the last index first") {
        const AnimGraphEdit e = o.model.remove({"move"}, {0, 2});
        CHECK_MESSAGE(e.ok, e.error);
        CHECK(o.project.names() == std::vector<std::string>{"animator.remove_transition", "animator.remove_transition",
                                                            "animator.remove_state"});
        CHECK(o.project.calls[1].second.value("index", -1) == 2);
        CHECK(e.undo["files"].size() == 1);
        CHECK(e.undo["files"][0].value("text", "") == before);  // as it was before the first call
        CHECK(o.model.restore(e.undo).ok);
        CHECK(o.project.file() == before);
    }
    SUBCASE("a later refusal restores what was written") {
        o.project.refuse = "animator.remove_state";
        const AnimGraphEdit e = o.model.remove({"move"}, {0});
        CHECK_FALSE(e.ok);
        CHECK(e.error == "no. Try another.");
        CHECK(e.undo.is_null());
        CHECK(o.project.names().back() == "animator.restore");
        CHECK(o.project.file() == before);
    }
    SUBCASE("a change from outside is a conflict: nothing is written and the graph is read again") {
        Json graph = Json::parse(before);
        graph["params"]["extra"] = 1;
        std::ofstream(o.project.dir / "a.animgraph.json", std::ios::binary) << graph.dump(2);
        const std::string theirs = o.project.file();
        const AnimGraphEdit e = o.model.set_state("idle", Json::object({{"loop", false}}));
        CHECK_FALSE(e.ok);
        CHECK_MESSAGE(e.error.find("changed outside") != std::string::npos, e.error);
        CHECK(o.project.file() == theirs);
        CHECK(o.model.doc()["params"].contains("extra"));
    }
    SUBCASE("a new blend state declares a float parameter only when there is none") {
        const AnimGraphEdit e = o.model.add_state(AnimNodeKind::Blend, "move", "walk", Vec2{10, 20});
        CHECK_MESSAGE(e.ok, e.error);
        CHECK(o.project.names() == std::vector<std::string>{"animator.set_state", "animator.set_layout"});
        CHECK(o.project.args_of("animator.set_state").value("state", "") == "move_2");
        const Json& positions = o.project.args_of("animator.set_layout")["positions"];
        CHECK(positions.size() == 6);  // the first position of a level pins all of it
        CHECK(positions["move_2"] == Json::array({10.0, 20.0}));
    }
}

TEST_CASE("animation graph edits: copy, paste and duplicate") {
    Opened o;
    const std::string text = o.model.copy({"idle", "move"});
    REQUIRE_FALSE(text.empty());
    std::vector<std::string> made;
    const AnimGraphEdit e = o.model.paste(text, Vec2{500, 400}, &made);
    CHECK_MESSAGE(e.ok, e.error);
    CHECK(made == std::vector<std::string>{"idle_2", "move_2"});
    int transitions = 0;
    for (const auto& c : o.project.calls)
        if (c.first == "animator.set_transition") {
            ++transitions;
            CHECK(c.second["fields"].value("from", "").ends_with("_2"));
            CHECK(c.second["fields"].value("to", "").ends_with("_2"));
        }
    CHECK(transitions == 3);  // the ones among the copied states
    CHECK(o.model.level_states().contains("move_2"));

    CHECK_FALSE(o.model.paste("not json", Vec2{}).ok);
    CHECK_FALSE(o.model.paste(R"({"fa.animgraph.clip":1,"states":{"a/b":{}}})", Vec2{}).ok);
    CHECK_FALSE(o.model.paste(std::string(std::size_t(1) << 20, ' '), Vec2{}).ok);
    std::string deep = R"({"fa.animgraph.clip":1,"states":{"a":)";
    for (int i = 0; i < 100; ++i) deep += R"({"x":)";
    deep += "1" + std::string(100, '}') + "}}";
    CHECK_FALSE(o.model.paste(deep, Vec2{}).ok);
    CHECK_FALSE(o.model.duplicate({}).ok);
}

TEST_CASE("animation graph edits: a copy of a machine keeps what follows its exit") {
    Opened o;
    std::vector<std::string> made;
    const AnimGraphEdit e = o.model.paste(o.model.copy({"idle", "combo"}), Vec2{500, 400}, &made);
    CHECK_MESSAGE(e.ok, e.error);
    CHECK(made == std::vector<std::string>{"idle_2", "combo_2"});
    int followed = 0;
    for (const Json& t : o.model.level_transitions())
        if (t.value("onExit", std::string()) == "combo_2") {
            ++followed;
            CHECK(t.value("to", std::string()) == "idle_2");
            CHECK_FALSE(t.contains("from"));
        }
    CHECK(followed == 1);
}

TEST_CASE("animation graph view: a name finds a state first, then entry, any state and exit") {
    const Json g = graph_json();
    const AnimView v = build_anim_view(g["states"], g["transitions"], Json(), Json::object(), "");
    CHECK(v.find_name("*") >= 0);
    CHECK(v.find_name("*") == v.find("*"));
    CHECK(v.find_name("entry") == v.find("entry"));
    CHECK(v.find_name("nothing") == -1);

    const Json named = Json::parse(R"({"entry": {"clip": "a"}})");
    const AnimView w = build_anim_view(named, Json::array(), Json(), Json::object(), "");
    REQUIRE(w.find_name("entry") >= 0);
    CHECK(w.nodes[std::size_t(w.find_name("entry"))].is_state());
}

TEST_CASE("animation graph edits: machines, start and moving") {
    Opened o;
    CHECK(o.model.show_machine("combo"));
    CHECK_FALSE(o.model.show_machine("idle"));
    CHECK(o.model.machine() == "combo");
    CHECK(o.model.level_states().size() == 2);
    AnimGraphEdit e = o.model.set_start("b");
    CHECK_MESSAGE(e.ok, e.error);
    CHECK(o.project.args_of("animator.set_state")["fields"].value("entry", "") == "b");
    CHECK(o.model.level_entry() == "b");
    e = o.model.add_transition("a", "b", Json::object({{"exitTime", 1}}));
    CHECK_MESSAGE(e.ok, e.error);
    CHECK(o.project.args_of("animator.set_transition").value("machine", "") == "combo");
    CHECK(o.model.up());
    CHECK_FALSE(o.model.up());

    e = o.model.move_nodes({{"idle", Vec2{1.234f, 2}}});
    CHECK_MESSAGE(e.ok, e.error);
    CHECK(o.project.args_of("animator.set_layout")["positions"].size() == 5);

    // The inline fields of an Animator: positions are the model's own, nothing is written.
    Opened local;
    spawn_hero(local.project);
    REQUIRE_MESSAGE(local.model.open("", "hero"), local.model.error());
    const std::size_t before = local.project.names().size();
    CHECK(local.model.move_nodes({{"idle", Vec2{700, 500}}}).ok);
    CHECK(local.project.names().size() == before);
    const AnimView& v = local.model.view();
    CHECK(v.nodes[std::size_t(v.find("idle"))].x == doctest::Approx(700));
}

TEST_CASE("animation graph undo: the older state of each file and field wins") {
    Json into;
    anim_merge_undo(into, Json::parse(R"({"files":[{"path":"a","text":"1","now":"x"}],
                                           "entities":[{"entity":"e","fields":{"states":1}}]})"));
    anim_merge_undo(into, Json::parse(
                              R"({"files":[{"path":"a","text":"2","now":"y"},{"path":"b","text":null}],
                                  "entities":[{"entity":"e","fields":{"states":2,"graph":""}},{"entity":"f","remove":true}]})"));
    anim_merge_undo(into, Json::parse(R"({"entities":[{"entity":"f","fields":{"states":3}}]})"));
    // the text of the first edit, the hash of the file the last one left
    CHECK(into["files"] == Json::parse(R"([{"path":"a","text":"1","now":"y"},{"path":"b","text":null}])"));
    CHECK(into["entities"] ==
          Json::parse(R"([{"entity":"e","fields":{"states":1,"graph":""}},{"entity":"f","remove":true}])"));
}

TEST_CASE("animation graph edits: a machine's keys and a named mask") {
    Opened o;
    CHECK_FALSE(o.model.set_machine(Json::object({{"history", true}})).ok);  // the root has neither entry nor history
    REQUIRE(o.model.show_machine("combo"));
    AnimGraphEdit e = o.model.set_machine(Json::object({{"history", true}}));
    CHECK_MESSAGE(e.ok, e.error);
    CHECK(o.project.args_of("animator.set_state").value("state", "") == "combo");
    CHECK(o.project.args_of("animator.set_state")["fields"]["history"] == true);

    Opened masked;
    const std::string before = masked.project.file();
    const Json mask = Json::object({{"bones", Json::array({"spine"})}});
    e = masked.model.name_mask("arms", "upper", mask);
    CHECK_MESSAGE(e.ok, e.error);
    CHECK(masked.project.names() == std::vector<std::string>{"animator.set_mask", "animator.set_layer"});
    CHECK(masked.project.args_of("animator.set_mask")["mask"] == mask);
    CHECK(masked.project.args_of("animator.set_layer")["fields"].value("mask", "") == "upper");
    CHECK(e.undo["files"][0].value("text", "") == before);  // one step, back to before the first call

    Opened local;
    spawn_hero(local.project);
    REQUIRE_MESSAGE(local.model.open("", "hero"), local.model.error());
    CHECK_FALSE(local.model.name_mask("arms", "upper", mask).ok);
    CHECK(local.project.names().empty());
}
