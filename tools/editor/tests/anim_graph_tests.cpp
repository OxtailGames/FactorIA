// The logic of the Animation panel's Graph tab (anim_graph_model.h): the view of a level and its automatic layout, what a
// click hits, where a finding points, the completion of a condition, and the animator.* calls each edit makes, with their
// undo merged into one step. The commands are a stand-in here: it keeps the graph as JSON and answers like the contract.
#include <map>
#include <string>
#include <vector>

#include "anim_graph_model.h"
#include "doctest.h"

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
        "transitions": [
            {"from": "idle", "to": "move", "when": "speed > 0.1"},
            {"from": "move", "to": "idle", "when": "speed < 0.1"},
            {"from": "idle", "to": "move", "when": "armed", "exitTime": 0.5},
            {"from": "*", "to": "combo", "when": "armed"},
            {"onExit": "combo", "to": "idle"}
        ]})");
}

// Answers animator.get from `doc`, records every call, writes set_state and set_transition into the doc and refuses the
// command named in `refuse`.
struct Stand {
    Json doc = graph_json();
    std::vector<std::pair<std::string, Json>> calls;
    std::string refuse, code = "invalid_argument";
    int writes = 0;

    CommandResult operator()(const std::string& name, const Json& args) {
        calls.emplace_back(name, args);
        CommandResult r;
        if (name == "animator.get") {
            r.ok = true;
            r.result = doc;
            r.result["revision"] = "r" + std::to_string(writes);
            return r;
        }
        if (name == refuse) {
            r.error = Json::object({{"code", code}, {"message", "no."}, {"hint", "Try another."}});
            return r;
        }
        r.ok = true;
        r.result = Json::object();
        if (name == "animator.restore") {
            r.result["undo"] = Json::object({{"command", "animator.restore"}, {"args", args}});
            return r;
        }
        ++writes;
        r.result["revision"] = "r" + std::to_string(writes);
        r.result["undo"] = Json::object(
            {{"command", "animator.restore"},
             {"args",
              Json::object({{"files", Json::array({Json::object({{"path", "a.animgraph.json"},
                                                                 {"text", "v" + std::to_string(writes - 1)}})})},
                            {"entities", Json::array()}})}});
        return r;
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
    Stand stand;
    AnimGraphModel model{".", [this](const std::string& n, const Json& a) { return stand(n, a); }};
    Opened() { REQUIRE(model.open("a.animgraph.json", "")); }
};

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
    const AnimGraphEdit e = o.model.add_transition("move", "combo", Json::object({{"when", "armed"}}));
    CHECK(e.ok);
    CHECK(o.stand.names() == std::vector<std::string>{"animator.set_transition"});
    const Json& args = o.stand.args_of("animator.set_transition");
    CHECK(args.value("graph", "") == "a.animgraph.json");
    CHECK(args.value("revision", "") == "r0");
    CHECK(args["fields"].value("from", "") == "move");
    CHECK(args["fields"].value("when", "") == "armed");
    REQUIRE(e.undo.is_object());
    CHECK(e.undo["files"][0].value("text", "") == "v0");
    CHECK(o.model.revision() == "r1");

    const AnimGraphEdit back = o.model.restore(e.undo);
    CHECK(back.ok);
    CHECK(back.undo == e.undo);
}

TEST_CASE("animation graph edits: several calls are one step, and a refusal takes them back") {
    Opened o;
    SUBCASE("delete two transitions and a state: the last index first") {
        const AnimGraphEdit e = o.model.remove({"move"}, {0, 2});
        CHECK(e.ok);
        CHECK(o.stand.names() == std::vector<std::string>{"animator.remove_transition", "animator.remove_transition",
                                                          "animator.remove_state"});
        CHECK(o.stand.calls[1].second.value("index", -1) == 2);
        CHECK(e.undo["files"].size() == 1);
        CHECK(e.undo["files"][0].value("text", "") == "v0");  // as it was before the first call
    }
    SUBCASE("a later refusal restores what was written") {
        o.stand.refuse = "animator.remove_state";
        const AnimGraphEdit e = o.model.remove({"move"}, {0});
        CHECK_FALSE(e.ok);
        CHECK(e.error == "no. Try another.");
        CHECK(e.undo.is_null());
        CHECK(o.stand.names().back() == "animator.restore");
    }
    SUBCASE("a conflict says the graph was read again") {
        o.stand.refuse = "animator.set_state";
        o.stand.code = "conflict";
        const AnimGraphEdit e = o.model.set_state("idle", Json::object({{"loop", false}}));
        CHECK_FALSE(e.ok);
        CHECK(e.error.find("changed outside") != std::string::npos);
    }
    SUBCASE("a new blend state declares a float parameter only when there is none") {
        CHECK(o.model.add_state(AnimNodeKind::Blend, "move", "walk", Vec2{10, 20}).ok);
        CHECK(o.stand.names() == std::vector<std::string>{"animator.set_state", "animator.set_layout"});
        CHECK(o.stand.args_of("animator.set_state").value("state", "") == "move_2");
        const Json& positions = o.stand.args_of("animator.set_layout")["positions"];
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
    CHECK(e.ok);
    CHECK(made == std::vector<std::string>{"idle_2", "move_2"});
    int transitions = 0;
    for (const auto& c : o.stand.calls)
        if (c.first == "animator.set_transition") {
            ++transitions;
            CHECK(c.second["fields"].value("from", "").ends_with("_2"));
            CHECK(c.second["fields"].value("to", "").ends_with("_2"));
        }
    CHECK(transitions == 3);  // the ones among the copied states

    CHECK_FALSE(o.model.paste("not json", Vec2{}).ok);
    CHECK_FALSE(o.model.paste(R"({"fa.animgraph.clip":1,"states":{"a/b":{}}})", Vec2{}).ok);
    CHECK_FALSE(o.model.paste(std::string(std::size_t(1) << 20, ' '), Vec2{}).ok);
    std::string deep = R"({"fa.animgraph.clip":1,"states":{"a":)";
    for (int i = 0; i < 100; ++i) deep += R"({"x":)";
    deep += "1" + std::string(100, '}') + "}}";
    CHECK_FALSE(o.model.paste(deep, Vec2{}).ok);
    CHECK_FALSE(o.model.duplicate({}).ok);
}

TEST_CASE("animation graph edits: machines, start and moving") {
    Opened o;
    CHECK(o.model.show_machine("combo"));
    CHECK_FALSE(o.model.show_machine("idle"));
    CHECK(o.model.machine() == "combo");
    CHECK(o.model.level_states().size() == 2);
    CHECK(o.model.set_start("b").ok);
    CHECK(o.stand.args_of("animator.set_state")["fields"].value("entry", "") == "b");
    CHECK(o.model.add_transition("a", "b", Json::object({{"exitTime", 1}})).ok);
    CHECK(o.stand.args_of("animator.set_transition").value("machine", "") == "combo");
    CHECK(o.model.up());
    CHECK_FALSE(o.model.up());

    CHECK(o.model.move_nodes({{"idle", Vec2{1.234f, 2}}}).ok);
    CHECK(o.stand.args_of("animator.set_layout")["positions"].size() == 5);

    // The inline fields of an Animator: positions are the model's own, nothing is written.
    Opened local;
    REQUIRE(local.model.open("", "hero"));
    const std::size_t before = local.stand.names().size();
    CHECK(local.model.move_nodes({{"idle", Vec2{700, 500}}}).ok);
    CHECK(local.stand.names().size() == before);
    const AnimView& v = local.model.view();
    CHECK(v.nodes[std::size_t(v.find("idle"))].x == doctest::Approx(700));
}

TEST_CASE("animation graph undo: the older state of each file and field wins") {
    Json into;
    anim_merge_undo(
        into, Json::parse(R"({"files":[{"path":"a","text":"1"}],"entities":[{"entity":"e","fields":{"states":1}}]})"));
    anim_merge_undo(into, Json::parse(
                              R"({"files":[{"path":"a","text":"2"},{"path":"b","text":null}],
                                  "entities":[{"entity":"e","fields":{"states":2,"graph":""}},{"entity":"f","remove":true}]})"));
    anim_merge_undo(into, Json::parse(R"({"entities":[{"entity":"f","fields":{"states":3}}]})"));
    CHECK(into["files"] == Json::parse(R"([{"path":"a","text":"1"},{"path":"b","text":null}])"));
    CHECK(into["entities"] ==
          Json::parse(R"([{"entity":"e","fields":{"states":1,"graph":""}},{"entity":"f","remove":true}])"));
}

TEST_CASE("animation graph edits: a machine's keys and a named mask") {
    Opened o;
    CHECK_FALSE(o.model.set_machine(Json::object({{"history", true}})).ok);  // the root has neither entry nor history
    REQUIRE(o.model.show_machine("combo"));
    CHECK(o.model.set_machine(Json::object({{"history", true}})).ok);
    CHECK(o.stand.args_of("animator.set_state").value("state", "") == "combo");
    CHECK(o.stand.args_of("animator.set_state")["fields"]["history"] == true);

    Opened masked;
    const Json mask = Json::object({{"bones", Json::array({"spine"})}});
    const AnimGraphEdit e = masked.model.name_mask("arms", "upper", mask);
    CHECK(e.ok);
    CHECK(masked.stand.names() == std::vector<std::string>{"animator.set_mask", "animator.set_layer"});
    CHECK(masked.stand.args_of("animator.set_mask")["mask"] == mask);
    CHECK(masked.stand.args_of("animator.set_layer")["fields"].value("mask", "") == "upper");
    CHECK(e.undo["files"][0].value("text", "") == "v0");  // one step, back to before the first call

    Opened local;
    REQUIRE(local.model.open("", "hero"));
    CHECK_FALSE(local.model.name_mask("arms", "upper", mask).ok);
    CHECK(local.stand.names().empty());
}
