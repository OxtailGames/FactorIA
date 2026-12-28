// The Animation panel's graph view built headless: what a still one costs, what the pointer and the keys do on the diagram
// (each gesture one undo step, Escape writes nothing) and what 500 states cost.
#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <string>

#include "anim_graph_panel.h"
#include "doctest.h"
#include "editor_internal.h"
#include "fa/runtime/engine.h"
#include "imgui.h"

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
    ImGuiContext* imgui = nullptr;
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
        imgui = ImGui::CreateContext();
        ed->shell_ = std::make_unique<Shell>(dir / ".factoria" / "layout.json", dir / ".factoria" / "imgui.ini",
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
        ImGui::DestroyContext(imgui);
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
