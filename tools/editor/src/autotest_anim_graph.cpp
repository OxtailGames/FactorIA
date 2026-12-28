// Autotest section AG: the Graph tab of the Animation panel (docs/editor/EDITOR_ANIMATION_GRAPH.md). Editor::at_section_AG
// adds its steps to the script, called by at_build_tools_script in the order of the full run (autotest_sections.h).
#include <algorithm>
#include <filesystem>
#include <format>
#include <memory>
#include <system_error>

#include "anim_graph_panel.h"
#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/scene/components.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

void Editor::at_section_AG(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    // ------------------------------------------------------------------------------------------ AG. The animation graph tab
    // the tab works through these commands: without them every wait below would run out its time, past the entry's limit
    for (const char* name : {"animator.get", "animator.restore", "anim.check"})
        if (!engine_->commands().has(name)) {
            step(1, [this, name] { at_check(false, std::string("the command ") + name + " is registered"); });
            return;
        }
    struct Ag {
        std::size_t undo = 0;
        std::string before;  // the graph file before an edit
        Vec2 from{}, to{};
        int transitions = 0;
        double worstMs = 0, bestMs = 1e9;
        float doubleClickTime = 0, singleClickDelay = 0;
    };
    auto g = std::make_shared<Ag>();
    const std::string rel = "anim/ag_guard.animgraph.json";
    const std::string big = "anim/ag_big.animgraph.json";
    auto click_widget = [this, &step](const std::string& name, int button = 0) {
        step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(name)); });
        step(2, [this, name, button] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(name), button); });
        step(4, [this, name, button] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(name), button); });
    };
    // a drag from a widget to another widget, or by an offset
    auto drag = [this, &step, g](const std::string& from, const std::string& to, Vec2 by) {
        step(2, [this, from] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(from)); });
        step(2, [this, g, from, to, by] {
            g->from = at_widget(from);
            const Vec2 end = to.empty() ? g->from : at_widget(to);
            g->to = Vec2{end.x + by.x, end.y + by.y};
            inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, g->from);
        });
        step(2, [this, g] {
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{(g->from.x + g->to.x) * 0.5f, (g->from.y + g->to.y) * 0.5f});
        });
        step(2, [this, g] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, g->to); });
        step(4, [this, g] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, g->to); });
    };
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    auto key = [this, &step](int code) {
        step(2, [this, code] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, code); });
        step(3, [this, code] { inject_key(SAPP_EVENTTYPE_KEY_UP, code); });
    };
    const auto file = [this, rel] { return read_file(atTempProject_ + "/" + rel); };
    const auto parsed = [file] { return Json::parse(file(), nullptr, false); };
    const auto panel = [this]() -> AnimGraphPanel& { return anim_graph_panel(); };

    step(2, [this, project_file, rel, g] {
        stop();
        write_file(project_file(scenePath_), kFixtureScene);
        reload_scene_from_disk();
        for (const char* name : {"idle", "walk", "run", "jump"})
            write_file(
                project_file("anim/ag_" + std::string(name) + ".anim.json"),
                R"({"format":"factoria.anim/1","duration":0.8,"loop":true,"tracks":[{"component":"Transform",)"
                R"("field":"rotation.z","keys":[{"t":0,"value":0},{"t":0.4,"value":20},{"t":0.8,"value":0}]}]})");
        write_file(project_file(rel), R"({
  "format": "factoria.animgraph/1",
  "params": { "speed": 0, "grounded": true },
  "states": {
    "idle": { "clip": "idle" },
    "move": { "blend": { "type": "1d", "x": "speed", "points": [ { "clip": "walk", "at": 0 }, { "clip": "run", "at": 1 } ] } },
    "combat": { "states": { "aim": { "clip": "idle" }, "swing": { "clip": "jump" } }, "entry": "aim",
                "transitions": [ { "from": "aim", "to": "swing", "when": "attack" },
                                 { "from": "swing", "to": "aim", "exitTime": 1 } ] },
    "jump": { "clip": "jump", "loop": false }
  },
  "transitions": [
    { "from": "idle", "to": "move", "when": "speed > 0.1" },
    { "from": "move", "to": "idle", "when": "speed <= 0.1" },
    { "to": "combat", "when": "fight" },
    { "from": "jump", "to": "idle", "onFinish": true }
  ]
}
)");
        std::string err;
        const Json clips = Json::object({{"idle", "anim/ag_idle.anim.json"},
                                         {"walk", "anim/ag_walk.anim.json"},
                                         {"run", "anim/ag_run.anim.json"},
                                         {"jump", "anim/ag_jump.anim.json"}});
        const CommandResult r = edit_command(
            "at:aggaurd", "scene.spawn",
            Json::object(
                {{"id", "ag_guard"},
                 {"name", "Guard"},
                 {"components", Json::object({{"Transform", Json::object({{"position", Json::array({200, 100, 0})}})},
                                              {"Sprite", Json::object({{"size", Json::array({60, 60})}})},
                                              {"Animator", Json::object({{"graph", rel}, {"clips", clips}})}})}}),
            &err);
        at_check(r.ok, "a Guard whose Animator uses a graph file was spawned: " + err);
        project_files_changed();
        dirty_ = false;
        select_id("ag_guard");
        showInspector_ = true;
        g->undo = undo_depth();
    });
    // ---- the inspector's `graph` field opens the tab
    step(2, [this] { inspScrollTo_ = "Animator.graph"; });
    wait_until([this] { return at_visible("insp:animator:graph"); });
    click_widget("insp:animator:graph");
    wait_until([this] { return at_visible("ag:node:idle") && at_visible("a3:modegraph"); });
    step(6, [this, panel, rel] {
        AnimGraphModel* m = panel().model();
        at_check(m && m->loaded() && m->graph() == rel, "Open graph shows the file in the Animation panel");
        // After a failure above the rest still has a graph to work on: every step below reads the open one.
        if (!m) open_anim_graph(rel, std::string(), "ag_guard");
        at_check(at_visible("ag:node:move") && at_visible("ag:node:combat") && at_visible("ag:node:jump"),
                 "...with a node for each state");
        at_check(at_visible("ag:node:entry") && at_visible("ag:node:*"), "...an entry node and an any-state node");
        at_check(at_visible("ag:edge:0") && at_visible("ag:edge:entry"), "...and the transitions as arrows");
        at_check(panel().findings().is_array(), "...checked on opening");
    });
    snap("ag_graph.png");
    // ---- a click selects, a drag moves and is one undo step
    click_widget("ag:node:idle");
    wait_until([this] { return at_visible("ag:state:name"); });
    step(2, [this, panel, file, g] {
        at_check(panel().selected() == std::vector<std::string>{"idle"}, "a click selects the node");
        g->before = file();
        g->undo = undo_depth();
    });
    drag("ag:node:idle", "", Vec2{0, 60});
    step(4, [this, file, parsed, g] {
        at_check(undo_depth() == g->undo + 1, "moving a node is one undo step");
        const Json j = parsed();
        at_check(j.is_object() && j.contains("editor") && j["editor"]["layout"][""].contains("idle"),
                 "...and the position is saved in the file's layout");
        undo();
        at_check(file() == g->before, "Undo puts the file back exactly");
        redo();
        at_check(file() != g->before, "...and Redo moves it again");
        undo();
        at_check(!dirty_, "...and none of it marks the scene as changed: only the graph file is written");
    });
    // ---- add with a key, delete with a key
    step(2, [this, g] { g->undo = undo_depth(); });
    key(SAPP_KEYCODE_N);
    step(4, [this, panel, parsed, g] {
        const std::vector<std::string> sel = panel().selected();
        at_check(sel.size() == 1 && parsed()["states"].contains(sel.front()), "N adds a clip state and selects it");
        at_check(undo_depth() == g->undo + 1, "...as one undo step");
    });
    key(SAPP_KEYCODE_DELETE);
    step(4, [this, panel, parsed, g] {
        at_check(parsed()["states"].size() == 4, "Delete removes the selected state");
        at_check(panel().selected().empty() && undo_depth() == g->undo + 2, "...one more undo step");
    });
    // ---- drag from the port of a node to another: a new transition
    click_widget("ag:node:move");
    wait_until([this] { return at_visible("ag:port:move"); });
    step(2, [this, parsed, g] {
        g->undo = undo_depth();
        g->transitions = int(parsed()["transitions"].size());
    });
    drag("ag:port:move", "ag:node:jump", Vec2{});
    wait_until([this] { return at_visible("ag:link:exit"); });
    snap("ag_link.png");
    click_widget("ag:link:exit");
    step(4, [this, panel, parsed, g] {
        const Json j = parsed();
        at_check(int(j["transitions"].size()) == g->transitions + 1, "dragging from a state's dot makes a transition");
        at_check(undo_depth() == g->undo + 1, "...as one undo step");
        at_check(panel().selected_transition() == g->transitions, "...and selects it");
    });
    wait_until([this] { return at_visible("ag:trans:fade"); });
    snap("ag_transition.png");
    // ---- click an arrow, type a broken condition: the error shows under the text and nothing is written
    click_widget("ag:edge:0");
    wait_until([this] { return at_visible("ag:when##agwhen"); });
    step(2, [this, panel, file, g] {
        at_check(panel().selected_transition() == 0, "a click on an arrow selects its transition");
        g->before = file();
    });
    click_widget("ag:when##agwhen");
    step(2, [this] { inject_char(' '); });
    step(2, [this] { inject_char('&'); });
    step(2, [this] { inject_char('&'); });
    key(SAPP_KEYCODE_ENTER);
    step(4, [this, file, g] { at_check(file() == g->before, "a condition that does not parse is not written"); });
    // ---- the blend editor: drag a point of the ruler
    click_widget("ag:node:move");
    wait_until([this] { return at_visible("ag:blend:point1"); });
    snap("ag_blend.png");
    step(2, [this, file, g] {
        g->before = file();
        g->undo = undo_depth();
    });
    drag("ag:blend:point1", "", Vec2{-40, 0});
    step(4, [this, file, parsed, g] {
        const Json points = parsed()["states"]["move"]["blend"]["points"];
        at_check(points.size() == 2 && points[1]["at"].get<double>() < 1.0, "a point of the blend is dragged");
        at_check(undo_depth() == g->undo + 1, "...as one undo step");
        undo();
        at_check(file() == g->before, "...that Undo takes back");
    });
    // ---- a machine opens with a double click and Escape leaves it
    step(2, [this, g] {
        g->doubleClickTime = ImGui::GetIO().MouseDoubleClickTime;
        g->singleClickDelay = ImGui::GetIO().MouseSingleClickDelay;
        ImGui::GetIO().MouseSingleClickDelay = 6.0f;  // (must stay above the double-click time)
        ImGui::GetIO().MouseDoubleClickTime = 5.0f;   // two clicks some frames apart, however long a frame takes
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget("ag:node:combat"));
    });
    step(1, [this] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget("ag:node:combat")); });
    step(1, [this] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget("ag:node:combat")); });
    step(1, [this] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget("ag:node:combat")); });
    step(4, [this] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget("ag:node:combat")); });
    wait_until([this] { return at_visible("ag:node:swing"); });
    step(4, [this, panel, g] {
        ImGui::GetIO().MouseDoubleClickTime = g->doubleClickTime;
        ImGui::GetIO().MouseSingleClickDelay = g->singleClickDelay;
        const AnimGraphModel* m = panel().model();
        at_check(m && m->machine() == "combat" && at_visible("ag:crumb:1"),
                 "a double click opens the machine, and the breadcrumb says where");
        at_check(!at_visible("ag:node:jump"), "...showing only its states");
    });
    snap("ag_machine.png");
    // ---- a transition to exit, dragged onto its node
    click_widget("ag:node:swing");
    wait_until([this] { return at_visible("ag:port:swing"); });
    step(2, [this, file, g] {
        g->before = file();
        g->undo = undo_depth();
    });
    drag("ag:port:swing", "ag:node:exit", Vec2{});
    wait_until([this] { return at_visible("ag:link:finish"); });
    click_widget("ag:link:finish");
    step(4, [this, file, parsed, g] {
        const Json list = parsed()["states"]["combat"]["transitions"];
        at_check(list.size() == 3 && list[2].value("from", std::string()) == "swing" &&
                     list[2].value("to", std::string()) == "exit",
                 "a transition to exit is made by dragging onto the exit node");
        undo();
        at_check(file() == g->before, "...and undone");
    });
    key(SAPP_KEYCODE_ESCAPE);
    key(SAPP_KEYCODE_ESCAPE);
    wait_until([this] { return at_visible("ag:node:jump"); });
    // ---- from any state
    click_widget("ag:node:*");
    wait_until([this] { return at_visible("ag:port:*"); });
    step(2, [parsed, file, g] {
        g->before = file();
        g->transitions = int(parsed()["transitions"].size());
    });
    drag("ag:port:*", "ag:node:jump", Vec2{});
    wait_until([this] { return at_visible("ag:link:finish"); });
    click_widget("ag:link:finish");
    step(4, [this, file, parsed, g] {
        const Json list = parsed()["transitions"];
        const bool added = int(list.size()) == g->transitions + 1;
        const std::string from = added ? list.back().value("from", std::string("*")) : std::string();
        at_check(added && from == "*" && list.back().value("to", std::string()) == "jump",
                 "a transition from any state is made by dragging from its node");
        undo();
        at_check(file() == g->before, "...and undone");
    });
    // ---- the start, dragged from the entry node
    click_widget("ag:node:entry");
    wait_until([this] { return at_visible("ag:port:entry"); });
    step(2, [this, file, g] {
        g->before = file();
        g->undo = undo_depth();
    });
    drag("ag:port:entry", "ag:node:jump", Vec2{});
    step(6, [this, panel, file, g] {
        const AnimView& v = panel().model()->view();
        const int jump = v.find_name("jump");
        at_check(jump >= 0 && v.nodes[std::size_t(jump)].start && undo_depth() == g->undo + 1,
                 "dragging from the entry node to a state sets the start");
        undo();
        at_check(file() == g->before, "...and undone");
    });
    // ---- parameters and layers
    step(2, [panel] { panel().show_tab(AnimGraphPanel::Tab::Parameters); });
    wait_until([this] { return at_visible("ag:param:name"); });
    click_widget("ag:param:name");
    step(2, [this] { inject_char('h'); });
    step(2, [this] { inject_char('p'); });
    step(2, [this, g] { g->undo = undo_depth(); });
    click_widget("ag:param:add");
    step(4, [this, parsed, g] {
        at_check(parsed()["params"].contains("hp") && undo_depth() == g->undo + 1, "a parameter is added, one step");
    });
    step(2, [panel] { panel().show_tab(AnimGraphPanel::Tab::Layers); });
    wait_until([this] { return at_visible("ag:layer:name"); });
    step(2, [this] { at_check(at_visible("ag:layer:base"), "the Layers tab lists the base machine"); });
    // ---- a finding marks its node, and the list selects it
    step(2, [project_file, rel, parsed] {
        Json j = parsed();
        j["states"]["orphan"] = Json::object({{"clip", "idle"}});
        write_file(project_file(rel), j.dump(2) + "\n");
    });
    wait_until([panel] { return panel().model()->level_states().contains("orphan"); });
    step(2, [panel] { panel().fit(); });  // the new state is placed where it may be out of sight
    wait_until([this] { return at_visible("ag:node:orphan"); });
    step(2, [panel] {
        panel().run_check();
        panel().show_tab(AnimGraphPanel::Tab::Check);
    });
    wait_until([this] { return at_visible("ag:mark:orphan") && at_visible("ag:finding:show0"); });
    step(2, [this, panel] { at_check(!panel().findings().empty(), "anim.check finds the state nothing reaches"); });
    snap("ag_check.png");
    // ---- the running game
    step(2, [this, panel] {
        panel().show_tab(AnimGraphPanel::Tab::Live);
        play();
    });
    // The machine enters its first state on a simulation step: a fast machine draws many frames before one is due.
    wait_until([this, panel] {
        return play_ == PlayState::Playing && panel().live_state().is_object() &&
               !panel().live_state().value("state", std::string()).empty();
    });
    step(20, [this, panel, file, g] {
        at_check(panel().live_state().value("state", std::string()) == "idle", "Live shows the state that plays");
        g->before = file();
        const CommandResult r = engine_->commands().call(
            "animator.set", Json::object({{"entity", "ag_guard"}, {"name", "speed"}, {"value", 1.0}}));
        at_check(r.ok, "a parameter of the running machine is set");
    });
    wait_until([panel] { return panel().live_state().value("state", std::string()) == "move"; });
    snap("ag_live.png");
    step(2, [this, file, g] {
        at_check(file() == g->before, "watching and setting values writes nothing");
        stop();
    });
    wait_until([this] { return play_ == PlayState::Edit; });
    // ---- the file changes outside: it is read again
    step(2, [panel, project_file, rel, parsed] {
        panel().select_transition(3);  // jump -> idle
        Json j = parsed();
        j["states"].erase("orphan");
        j["states"]["outside"] = Json::object({{"clip", "walk"}});
        const Json moved = j["transitions"][3];
        j["transitions"].erase(std::size_t(3));
        j["transitions"].insert(j["transitions"].begin(), moved);
        write_file(project_file(rel), j.dump(2) + "\n");
    });
    wait_until([panel] { return panel().model()->level_states().contains("outside"); });
    step(2, [this, panel] {
        at_check(panel().selected_transition() == 0, "after an outside write the same transition stays selected");
        panel().fit();
    });
    wait_until([this] { return at_visible("ag:node:outside") && !at_visible("ag:node:orphan"); });
    // ---- the file is deleted, and comes back
    step(2, [this, file, rel, g] {
        g->before = file();
        std::error_code ec;
        std::filesystem::remove(fs::path_from_utf8(atTempProject_ + "/" + rel), ec);
    });
    wait_until([panel] { return !panel().model()->loaded(); });
    step(4, [this, project_file, rel, g] {
        at_check(at_visible("ag:reload"), "a deleted graph file leaves the screen");
        write_file(project_file(rel), g->before);
    });
    wait_until([panel] { return panel().model()->loaded(); });
    // ---- an Animator's own fields are part of the scene
    step(2, [this] {
        std::string err;
        const Json states =
            Json::object({{"a", Json::object({{"clip", "idle"}})}, {"b", Json::object({{"clip", "walk"}})}});
        const CommandResult r = edit_command(
            "at:aginline", "scene.spawn",
            Json::object(
                {{"id", "ag_inline"},
                 {"name", "Inline"},
                 {"components",
                  Json::object(
                      {{"Transform", Json::object()},
                       {"Animator", Json::object({{"states", states},
                                                  {"clips", Json::object({{"idle", "anim/ag_idle.anim.json"},
                                                                          {"walk", "anim/ag_walk.anim.json"}})}})}})}}),
            &err);
        at_check(r.ok && open_anim_graph("", "ag_inline"), "an Animator with inline states opens: " + err);
    });
    wait_until([this] { return at_visible("ag:node:a"); });
    click_widget("ag:node:a");
    step(2, [this, g] {
        dirty_ = false;
        g->undo = undo_depth();
    });
    key(SAPP_KEYCODE_N);
    step(4, [this, g] {
        at_check(undo_depth() == g->undo + 1 && dirty_, "an edit of inline fields marks the scene as changed");
        dirty_ = false;
        undo();
        at_check(dirty_, "...and so does its Undo");
        dirty_ = false;
        redo();
        at_check(dirty_, "...and its Redo");
        undo();
    });
    step(2, [this] {
        if (Animator* a = world().get<Animator>(world().find_by_id("ag_inline")))
            a->states["z"] = Json::object({{"clip", "idle"}});
    });
    wait_until([panel] { return panel().model()->level_states().contains("z"); });
    step(2, [this, panel] {
        at_check(panel().model()->level_states().contains("z"), "a change of the Animator from elsewhere is read");
    });
    // ---- 200 states
    step(2, [this, project_file, big] {
        Json states = Json::object(), transitions = Json::array();
        for (int i = 0; i < 200; ++i) {
            states["s" + std::to_string(i)] = Json::object({{"clip", "idle"}});
            if (i > 0)
                transitions.push_back(Json::object({{"from", "s" + std::to_string((i - 1) / 3)},
                                                    {"to", "s" + std::to_string(i)},
                                                    {"when", "speed > " + std::to_string(i)}}));
        }
        // a grid, so that the whole graph fits the canvas and every node and arrow is drawn
        Json layout = Json::object();
        for (int i = 0; i < 200; ++i) layout["s" + std::to_string(i)] = Json::array({(i % 10) * 300, (i / 10) * 96});
        layout["entry"] = Json::array({-200, 0});
        layout["*"] = Json::array({-200, 96});
        const Json doc = Json::object({{"format", "factoria.animgraph/1"},
                                       {"params", Json::object({{"speed", 0}})},
                                       {"states", states},
                                       {"transitions", transitions},
                                       {"editor", Json::object({{"layout", Json::object({{"", layout}})}})}});
        write_file(project_file(big), doc.dump(1) + "\n");
        at_check(open_anim_graph(big, ""), "a graph of 200 states opens");
    });
    const auto measure = [this, &step, panel, g](const char* what) {
        step(3, [g] {
            g->worstMs = 0;
            g->bestMs = 1e30;
        });
        for (int i = 0; i < 40; ++i)
            step(1, [panel, g] {
                g->worstMs = std::max(g->worstMs, panel().draw_ms());
                g->bestMs = std::min(g->bestMs, panel().draw_ms());
            });
        step(2, [this, panel, g, what] {
            atLog_.push_back(std::format("AG: canvas of 200 states {}, {} nodes drawn: best {:.2f} ms, worst {:.2f} ms",
                                         what, panel().drawn_nodes(), g->bestMs, g->worstMs));
            FA_INFO("autotest", "{}", atLog_.back());
            // the goal is 2 ms in a Release build; a safety net far above it, so a loaded Debug runner passes
            at_check(g->bestMs < 25.0, "drawing 200 states is quick (best " + std::to_string(g->bestMs) + " ms)");
        });
    };
    wait_until([panel] { return panel().drawn_nodes() >= 200; });
    measure("fitted");
    snap("ag_200.png");
    // zoomed in with the wheel, where the names and conditions are written
    step(2, [this] {
        const auto it = atWidgets_.find("ag:canvas");
        if (it != atWidgets_.end()) inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, it->second);
    });
    for (int i = 0; i < 12; ++i)
        step(2, [this] {
            const auto it = atWidgets_.find("ag:canvas");
            if (it == atWidgets_.end()) return;
            sapp_event ev{};
            ev.type = SAPP_EVENTTYPE_MOUSE_SCROLL;
            ev.mouse_x = it->second.x * dpi_;
            ev.mouse_y = it->second.y * dpi_;
            ev.scroll_y = 1.0f;
            on_event(&ev);
        });
    measure("zoomed in");
    step(2, [this, panel] { at_check(panel().zoom() > 0.55f, "the wheel zooms in far enough to read the names"); });
    snap("ag_200_zoom.png");
    step(2, [this, panel, project_file, big] {
        panel().run_check();
        at_check(!panel().findings().empty(), "a big graph is checked when asked");
        Json j = Json::parse(read_file(atTempProject_ + "/" + big), nullptr, false);
        j["states"]["extra"] = Json::object({{"clip", "idle"}});
        write_file(project_file(big), j.dump(1) + "\n");
    });
    wait_until([panel] { return panel().model()->level_states().contains("extra"); });
    step(4,
         [this, panel] { at_check(panel().findings().empty(), "...and after a change its old findings are dropped"); });
    step(2, [this] {
        anim_graph_panel().shown = false;
        select_id("");
        dirty_ = false;
    });
}

}  // namespace fa::editor
