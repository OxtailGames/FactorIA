// The Animation panel's graph view built headless: what a still one costs, what the pointer and the keys do on the diagram
// (each gesture one undo step, Escape writes nothing) and what 500 states cost.
#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <string>
#include <thread>

#include "anim_graph_panel.h"
#include "doctest.h"
#include "editor_internal.h"
#include "fa_test_paths.h"
#include "fa/editor/agent_ui.h"
#include "fa/runtime/engine.h"

using namespace fa;
using namespace fa::editor;

namespace {

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using toolui::InputEvent;
using toolui::UiKey;

struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    std::array<bool, kShellPanels> on{};
    std::array<bool*, kShellPanels> flags{};
    double time = 0.0;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;

    // idle -> run by one condition, or `states` clip states with three transitions each.
    explicit Rig(int states = 0) {
        dir = stdfs::temp_directory_path() / ("fa_anim_graph_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        stdfs::create_directories(dir / "anim");
        write("factoria.json", R"({"format":"factoria.project/1","name":"Graph","id":"com.example.graph",)"
                               R"("mainScene":"scenes/main.scene.json"})");
        write("scenes/main.scene.json",
              R"({"format":"factoria.scene/1","entities":[{"id":"hero","name":"hero","components":)"
              R"({"Transform":{},"Animator":{"graph":"anim/g.animgraph.json"}}}]})");
        Json graph = Json::object({{"format", "factoria.animgraph/1"}, {"params", Json::object({{"speed", 0.0}})}});
        Json list = Json::object(), transitions = Json::array(), layout = Json::object();
        const auto state = [&](const std::string& name, double x, double y) {
            list[name] = Json::object({{"clip", "idle"}});
            layout[name] = Json::array({x, y});
        };
        const auto transition = [&](const std::string& from, const std::string& to) {
            transitions.push_back(Json::object({{"from", from}, {"to", to}, {"when", "speed > 0.5"}}));
        };
        if (states <= 0) {
            state("idle", 0, 0);
            state("run", 300, 0);
            transition("idle", "run");
            graph["entry"] = "idle";
        } else {
            const auto name = [](int i) { return "s" + std::to_string(1000 + i); };
            for (int i = 0; i < states; ++i) state(name(i), (i % 25) * 240.0, (i / 25) * 120.0);
            for (int step : {1, 25, 7})
                for (int i = 0; i < states; ++i) transition(name(i), name((i + step) % states));
            graph["entry"] = name(0);
        }
        graph["states"] = list;
        graph["transitions"] = transitions;
        graph["editor"] = Json::object({{"layout", Json::object({{"", layout}})}});
        write("anim/g.animgraph.json", graph.dump());

        ed = std::make_unique<Editor>(EditorOptions{});
        ed->engine_ = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(ed->engine_->init(c, nullptr, &err), err);
        ed->projectDir_ = dir.generic_string();
        ed->install_command_overrides();
        REQUIRE(ed->engine_->commands().call("scene.load", Json{{"path", "scenes/main.scene.json"}}).ok);
        ed->sync_scene_path();
        ed->shell_ = std::make_unique<Shell>(dir / ".factoria" / "layout.json", dir / ".factoria" / "old.ini",
                                             [](std::size_t) {});
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        ed->select(ed->world().find("hero"));
        REQUIRE(ed->open_anim_graph("anim/g.animgraph.json", "", "hero"));
        settle();
    }
    ~Rig() {
        ed->animGraph_.reset();
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }
    void write(const char* rel, const std::string& text) const { std::ofstream(dir / rel, std::ios::binary) << text; }
    std::string graph_text() const {
        std::ifstream in(dir / "anim" / "g.animgraph.json", std::ios::binary);
        return {std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
    }
    Json graph() const { return Json::parse(graph_text()); }

    void frame() {
        ed->time_ = time;
        ed->uiFrame_ += 1;
        panel().update(time);
        ed->shell_->sync(flags);
        ed->shell_->begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = ed->shell_->ui();
        toolui::NodeDesc area;
        area.layout.height = 600.0f;
        area.layout.shrink = 0.0f;
        area.input.keepsKeyboard = true;  // as its room in the dock
        ui.open("anim-area", area);
        ed->declare_animation_panel();
        ui.close();
        ed->shell_->end(flags);
    }
    void settle() {
        for (int i = 0; i < 6; ++i) frame();
    }
    void send(const InputEvent& event) {
        (void)ed->shell_->ui().feed(event);
        frame();
        frame();
    }
    AnimGraphPanel& panel() { return ed->anim_graph_panel(); }
    Vec2 at(const std::string& node) {
        Vec2 p;
        REQUIRE_MESSAGE(panel().node_screen(node, 0.4f, 0.5f, p.x, p.y), node);
        return p;
    }
    Vec2 port(const std::string& node) {
        Vec2 p;
        REQUIRE_MESSAGE(panel().port_screen(node, p.x, p.y), node);
        return p;
    }
    const toolui::Node* node(const std::string& name) {
        for (const auto& [n, id] : panel().nodes())
            if (n == name) return ed->shell_->ui().find(id);
        return nullptr;
    }
    void press_at(Vec2 p) {
        time += 1.0;
        send(InputEvent::move(p.x, p.y, time));
        send(InputEvent::down(p.x, p.y, time, toolui::PointerButton::Primary));
    }
    void release_at(Vec2 p) { send(InputEvent::up(p.x, p.y, time, toolui::PointerButton::Primary)); }
    void click_at(Vec2 p) {
        press_at(p);
        release_at(p);
    }
    void click(const std::string& name) {
        const toolui::Node* found = node(name);
        REQUIRE_MESSAGE(found, name);
        click_at({found->rect.x + found->rect.w * 0.5f, found->rect.y + found->rect.h * 0.5f});
    }
    void drag(Vec2 from, Vec2 to) {
        press_at(from);
        send(InputEvent::move((from.x + to.x) * 0.5f, (from.y + to.y) * 0.5f, time));
        send(InputEvent::move(to.x, to.y, time));
        release_at(to);
    }
    void key(UiKey k) {
        time += 1.0;
        send(InputEvent::key_down(k, 0, time));
        send(InputEvent::key_up(k, 0));
    }
    // Writes `text` over what a field holds and presses Enter.
    void type(const std::string& name, const std::string& text) {
        click(name);
        const std::uint8_t mod = ed->shell_->ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl;
        send(InputEvent::key_down(UiKey::A, mod, time));
        send(InputEvent::key_up(UiKey::A, mod));
        send(InputEvent::typed(text, time));
        key(UiKey::Enter);
        settle();
    }
    Vec2 plot_point(const std::string& name) {
        for (const auto& [n, r] : panel().plot_points())
            if (n == name) return {r.x + r.w * 0.5f, r.y + r.h * 0.5f};
        FAIL(name);
        return {};
    }
    bool still() {
        toolui::Ui& ui = ed->shell_->ui();
        const toolui::FrameNeed need = ui.next_frame(ui.now() + 100.0, {int(kWidth), int(kHeight), 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }
    void rest() {
        time += 1.0;
        send(InputEvent::move(1.0f, kHeight - 1.0f, time));
        settle();
    }
};

}  // namespace

TEST_CASE("the animation graph view: still, it asks for no frame and builds its diagram once") {
    Rig r;
    CHECK(r.node("ag:canvas"));
    CHECK(r.panel().drawn_nodes() >= 4);  // idle, run, entry, any state
    r.rest();
    const std::uint64_t builds = r.panel().builds();
    CHECK(builds > 0);
    r.settle();
    CHECK(r.panel().builds() == builds);
    CHECK(r.still());
}

TEST_CASE("the animation graph view: a click then Delete removes the state, a button leaves the keys on the diagram") {
    Rig r;
    const std::string before = r.graph_text();
    const std::size_t depth = r.ed->undo_depth();
    r.click_at(r.at("run"));
    CHECK(r.panel().selected() == std::vector<std::string>{"run"});
    r.key(UiKey::Delete);  // no focus() asked: the press itself gave the diagram the keyboard
    CHECK_FALSE(r.graph()["states"].contains("run"));
    CHECK(r.ed->undo_depth() == depth + 1);
    r.ed->undo();
    r.settle();
    CHECK(r.graph() == Json::parse(before));

    r.click("ag:fit");
    r.key(UiKey::N);
    CHECK(r.graph()["states"].size() == 3);

    r.click_at(r.at("idle"));
    CHECK_FALSE(r.panel().selected().empty());
    r.key(UiKey::Escape);
    CHECK(r.panel().selected().empty());
}

TEST_CASE("the animation graph view: a drag is one undo step, and Escape during it writes nothing") {
    Rig r;
    const std::string before = r.graph_text();
    const std::size_t depth = r.ed->undo_depth();
    Vec2 from = r.at("run");
    const Vec2 to{from.x, from.y + 80.0f};
    r.press_at(from);
    r.send(InputEvent::move(to.x, to.y, r.time));
    r.send(InputEvent::key_down(UiKey::Escape, 0, r.time));
    r.send(InputEvent::key_up(UiKey::Escape, 0));
    r.release_at(to);
    CHECK(r.graph_text() == before);
    CHECK(r.ed->undo_depth() == depth);
    CHECK(r.at("run").y == doctest::Approx(from.y));

    from = r.at("run");
    r.drag(from, {from.x, from.y + 80.0f});
    CHECK(r.ed->undo_depth() == depth + 1);
    CHECK(r.graph()["editor"]["layout"][""]["run"][1].get<double>() > 40.0);
    CHECK(r.at("run").y > from.y + 40.0f);
    r.ed->undo();
    r.settle();
    CHECK(r.graph() == Json::parse(before));
}

TEST_CASE("the animation graph view: the port and T make transitions") {
    Rig r;
    const std::size_t depth = r.ed->undo_depth();
    r.drag(r.port("run"), r.at("idle"));
    REQUIRE(r.node("ag:link:exit"));
    CHECK(r.graph()["transitions"].size() == 1);  // nothing is written until the dialog is answered
    r.click("ag:link:exit");
    CHECK(r.graph()["transitions"].size() == 2);
    CHECK(r.panel().selected_transition() == 1);
    CHECK(r.ed->undo_depth() == depth + 1);
    r.key(UiKey::Delete);
    CHECK(r.graph()["transitions"].size() == 1);

    r.click_at(r.at("run"));
    r.key(UiKey::T);
    CHECK(r.panel().linking());
    r.key(UiKey::Escape);
    CHECK_FALSE(r.panel().linking());
    r.key(UiKey::T);
    r.click_at(r.at("idle"));
    REQUIRE(r.node("ag:link:finish"));
    r.click("ag:link:finish");
    CHECK(r.graph()["transitions"].size() == 2);
}

TEST_CASE("the animation graph view: 500 states are built once and cost nothing while still") {
    Rig r(500);
    r.rest();
    const std::uint64_t builds = r.panel().builds();
    r.settle();
    CHECK(r.panel().builds() == builds);
    CHECK(r.still());
    // Zoomed in, only what is in sight is drawn.
    const toolui::Node* canvas = r.node("ag:canvas");
    REQUIRE(canvas);
    const Vec2 middle{canvas->rect.x + canvas->rect.w * 0.5f, canvas->rect.y + canvas->rect.h * 0.5f};
    r.time += 1.0;
    for (int i = 0; i < 8; ++i) r.send(InputEvent::wheel(middle.x, middle.y, 0.0f, -3.0f, false, r.time));
    CHECK(r.panel().zoom() > 0.5);
    CHECK(r.panel().drawn_nodes() < 100);
    CHECK(r.panel().builds() == builds);
}

TEST_CASE("the animation graph forms: a name and a speed are one undo step each, and transitions follow the name") {
    Rig r;
    const std::string before = r.graph_text();
    r.click_at(r.at("run"));
    const std::size_t depth = r.ed->undo_depth();
    r.type("ag:state:name", "sprint");
    CHECK(r.graph()["states"].contains("sprint"));
    CHECK(r.graph()["transitions"][0]["to"] == "sprint");
    CHECK(r.ed->undo_depth() == depth + 1);
    CHECK(r.panel().selected() == std::vector<std::string>{"sprint"});

    r.type("ag:state:speed", "2");
    CHECK(r.graph()["states"]["sprint"]["speed"].get<double>() == doctest::Approx(2.0));
    CHECK(r.ed->undo_depth() == depth + 2);
    r.ed->undo();
    r.ed->undo();
    r.settle();
    CHECK(r.graph() == Json::parse(before));
}

TEST_CASE("the animation graph forms: a transition's fade and a new parameter") {
    Rig r;
    float x = 0.0f, y = 0.0f;
    REQUIRE(r.panel().edge_screen(0, x, y));
    r.click_at({x, y});
    REQUIRE(r.panel().selected_transition() == 0);
    const std::size_t depth = r.ed->undo_depth();
    r.type("ag:trans:fade", "0.5");
    CHECK(r.graph()["transitions"][0]["fade"].get<double>() == doctest::Approx(0.5));
    CHECK(r.ed->undo_depth() == depth + 1);
    CHECK(r.panel().selected_transition() == 0);

    r.click("ag:tab:params");
    r.type("ag:param:name", "jump");
    CHECK(r.graph()["params"].contains("jump"));
    CHECK(r.ed->undo_depth() == depth + 2);
}

TEST_CASE("the animation graph forms: a layer is added from its name") {
    Rig r;
    r.click("ag:tab:layers");
    const std::size_t depth = r.ed->undo_depth();
    r.type("ag:layer:name", "upper");
    REQUIRE(r.graph().contains("layers"));
    CHECK(r.graph()["layers"][0]["name"] == "upper");
    CHECK(r.ed->undo_depth() == depth + 1);
    CHECK(r.node("ag:layer:base"));
    CHECK(r.node("ag:layer:weight"));
}

TEST_CASE("the animation graph forms: a point of a blend space is dragged in one step, Escape writes nothing") {
    Rig r;
    r.click_at(r.at("run"));
    r.click("ag:state:as-blend");
    r.settle();
    REQUIRE(r.graph()["states"]["run"].contains("blend"));
    const std::string before = r.graph_text();
    const std::size_t depth = r.ed->undo_depth();
    Vec2 from = r.plot_point("ag:blend:point1");
    r.press_at(from);
    r.send(InputEvent::move(from.x - 30.0f, from.y, r.time));
    CHECK(r.plot_point("ag:blend:point1").x < from.x - 10.0f);
    r.send(InputEvent::key_down(UiKey::Escape, 0, r.time));
    r.send(InputEvent::key_up(UiKey::Escape, 0));
    r.release_at({from.x - 30.0f, from.y});
    CHECK(r.graph_text() == before);
    CHECK(r.ed->undo_depth() == depth);

    from = r.plot_point("ag:blend:point1");
    r.drag(from, {from.x - 30.0f, from.y});
    CHECK(r.ed->undo_depth() == depth + 1);
    const Json points = r.graph()["states"]["run"]["blend"]["points"];
    CHECK(points[1]["at"].get<double>() < 1.0);
    CHECK(points[1]["at"].get<double>() > 0.0);
    r.ed->undo();
    r.settle();
    CHECK(r.graph() == Json::parse(before));
}

TEST_CASE("the animation graph forms: in Play the machine is asked at most ten times a second, and not once it stops") {
    Rig r;
    r.click("ag:tab:live");
    r.ed->play_ = PlayState::Playing;
    const std::uint64_t polled = r.panel().polls(), builds = r.panel().builds();
    for (int i = 0; i < 100; ++i) {
        r.time += 0.01;
        r.frame();
    }
    CHECK(r.panel().polls() > polled);
    CHECK(r.panel().polls() <= polled + 11);
    CHECK(r.panel().builds() == builds);
    r.ed->play_ = PlayState::Edit;
    r.settle();
    const std::uint64_t after = r.panel().polls();
    r.rest();
    CHECK(r.panel().polls() == after);
    CHECK(r.still());
}

TEST_CASE("the animation graph forms: the bones of a mask are read off the main thread, then the panel is still") {
    Rig r;
    const stdfs::path robot = stdfs::path(u8"" FA_REPO_ROOT) / "examples/clockwork-courier/assets/models/robot.glb";
    REQUIRE(stdfs::exists(robot));
    stdfs::create_directories(r.dir / "assets");
    stdfs::copy_file(robot, r.dir / "assets" / "robot.glb");
    REQUIRE(r.ed->engine_->commands()
                .call("scene.set_component", Json{{"id", "hero"},
                                                  {"component", "Animator"},
                                                  {"fields", Json{{"model", "assets/robot.glb"}}},
                                                  {"merge", true}})
                .ok);
    r.click("ag:tab:layers");
    r.type("ag:layer:name", "upper");
    for (int i = 0; i < 400 && !r.node("ag:mask:tree"); ++i) {
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
        r.time += 0.1;
        r.frame();
    }
    r.settle();
    REQUIRE(r.node("ag:mask:tree"));
    r.rest();
    // The model may still be read for another part of the panel: that job needs real time to end.
    for (int i = 0; i < 2000 && !r.still(); ++i) {
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
        r.time += 0.1;
        r.frame();
    }
    r.rest();
    CHECK(r.still());
}

TEST_CASE("the animation graph: reading a lost file again is the person's, by its real node id too") {
    Rig r;
    stdfs::remove(r.dir / "anim" / "g.animgraph.json");
    for (int i = 0; i < 400 && !r.node("ag:reload"); ++i) {
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
        r.time += 0.3;
        r.frame();
    }
    const toolui::Node* reload = r.node("ag:reload");
    REQUIRE(reload);
    CHECK(std::string_view(reload->id).ends_with("/graph/reload"));
    CHECK(agent_node_access("editor/dock/panel/animation/area/graph/reload", {}, true, false).person);
    CHECK(agent_node_access(reload->id, "ag:reload", true, false).person);
    CHECK_FALSE(agent_node_access("editor/dock/panel/animation/area/graph/bar/fit", "ag:fit", true, false).person);
}

TEST_CASE("the animation graph forms: Tab completes a parameter in a condition") {
    Rig r;
    float x = 0.0f, y = 0.0f;
    REQUIRE(r.panel().edge_screen(0, x, y));
    r.click_at({x, y});
    REQUIRE(r.panel().selected_transition() == 0);
    const std::size_t depth = r.ed->undo_depth();
    r.click("ag:when");
    const std::uint8_t mod = r.ed->shell_->ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl;
    r.send(InputEvent::key_down(UiKey::A, mod, r.time));
    r.send(InputEvent::key_up(UiKey::A, mod));
    r.send(InputEvent::typed("sp", r.time));
    r.key(UiKey::Tab);
    CHECK(r.ed->undo_depth() == depth);  // a completion alone writes nothing
    r.key(UiKey::Enter);
    r.settle();
    CHECK(r.graph()["transitions"][0]["when"] == "speed");
    CHECK(r.ed->undo_depth() == depth + 1);
}

TEST_CASE("the animation graph view: a held key makes, pastes and deletes nothing, and a held arrow is one step") {
    Rig r;
    r.click_at(r.at("run"));
    const std::string before = r.graph_text();
    const std::size_t depth = r.ed->undo_depth();
    const std::uint8_t mod = r.ed->shell_->ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl;
    r.send(InputEvent::key_down(UiKey::C, mod, r.time));
    r.send(InputEvent::key_up(UiKey::C, mod));
    for (UiKey k : {UiKey::V, UiKey::D}) r.send(InputEvent::key_down(k, mod, r.time, true));
    for (UiKey k : {UiKey::N, UiKey::Delete, UiKey::Backspace}) r.send(InputEvent::key_down(k, 0, r.time, true));
    CHECK(r.graph_text() == before);
    CHECK(r.ed->undo_depth() == depth);

    const float x = r.at("run").x;
    r.send(InputEvent::key_down(UiKey::Right, 0, r.time));
    for (int i = 0; i < 3; ++i) r.send(InputEvent::key_down(UiKey::Right, 0, r.time, true));
    r.send(InputEvent::key_up(UiKey::Right, 0));
    CHECK(r.graph()["editor"]["layout"][""]["run"][0].get<double>() == doctest::Approx(332.0));
    CHECK(r.at("run").x > x);
    CHECK(r.ed->undo_depth() == depth + 1);
    r.ed->undo();
    r.settle();
    CHECK(r.graph() == Json::parse(before));

    // A second press is a second step.
    r.key(UiKey::Right);
    r.key(UiKey::Right);
    CHECK(r.ed->undo_depth() == depth + 2);
}

TEST_CASE("the animation graph view: reading the file again closes the menu of an arrow") {
    Rig r;
    float x = 0.0f, y = 0.0f;
    REQUIRE(r.panel().edge_screen(0, x, y));
    r.time += 1.0;
    r.send(InputEvent::move(x, y, r.time));
    r.send(InputEvent::down(x, y, r.time, toolui::PointerButton::Secondary));
    r.send(InputEvent::up(x, y, r.time, toolui::PointerButton::Secondary));
    REQUIRE(r.panel().menu_open());
    Json graph = r.graph();
    graph["transitions"].insert(graph["transitions"].begin(),
                                Json::object({{"from", "run"}, {"to", "idle"}, {"when", "speed < 0.25"}}));
    r.write("anim/g.animgraph.json", graph.dump());
    r.time += 1.0;
    r.settle();
    CHECK_FALSE(r.panel().menu_open());
}

TEST_CASE("the animation graph view: a position written from outside is not lost by the next move") {
    Rig r;
    r.click_at(r.at("run"));
    const Vec2 idle = r.at("idle"), run = r.at("run");
    Json graph = r.graph();
    graph["editor"]["layout"][""]["idle"] = Json::array({0, 200});
    r.write("anim/g.animgraph.json", graph.dump(2));
    r.send(InputEvent::key_down(UiKey::Right, 0, r.time));  // no time passes: the panel has not looked at the file
    r.send(InputEvent::key_up(UiKey::Right, 0));
    CHECK(r.graph()["editor"]["layout"][""]["idle"][1].get<double>() == doctest::Approx(200.0));
    CHECK(r.at("idle").y - idle.y > (r.at("run").x - run.x) * 4.0f);
}

TEST_CASE("the animation graph forms: a model added to the project joins the Layers tab's list") {
    Rig r;
    r.click("ag:tab:layers");
    r.type("ag:layer:name", "arms");
    REQUIRE(r.node("ag:rig"));
    CHECK(r.panel().rig_files().empty());
    stdfs::create_directories(r.dir / "models");
    r.write("models/a.glb", "x");
    r.settle();
    CHECK(r.panel().rig_files().empty());  // nothing has said that the files changed, and no frame lists them
    ++r.ed->focusReturns_;                 // coming back to the window does (as the file watcher)
    r.settle();
    CHECK(r.panel().rig_files() == std::vector<std::string>{"models/a.glb"});
}
