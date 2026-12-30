// The Graph panel built headless: what a still one costs, its pictures, the controls by name, linking, moving and typing
// with the pointer, giving a gesture up, the node list, the clipboard, groups and the questions before a file is lost.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <filesystem>
#include <fstream>
#include <memory>
#include <set>
#include <string>
#include <thread>
#include <vector>

#include "alloc_count.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/editor/agent_ui.h"
#include "fa/tooling/material_graph.h"
#include "graph_preview.h"
#include "material_graph_panel.h"
#include "material_graph_thumbs.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using namespace fa;
using namespace fa::editor;
using toolui::InputEvent;
using toolui::UiKey;

namespace {

struct Textures : PictureStore {
    std::uint64_t next = 0, live = 0;
    std::uint64_t make(int, int) override {
        ++live;
        return ++next;
    }
    void update(std::uint64_t, int, int, int, int, const std::uint8_t*, int) override {}
    void destroy(std::uint64_t) override { --live; }
    std::uint32_t view(std::uint64_t id) const override { return std::uint32_t(id); }
};

constexpr const char* kMat = "assets/materials/dissolve.material.json";
constexpr const char* kOther = "assets/materials/other.material.json";

const char* kDissolve = R"({
  "format": "factoria.material/1",
  "doc": "Dissolve.",
  "shader": "shaders/dissolve.surface.glsl",
  "alphaMode": "clip",
  "params": { "dissolve": { "type": "float", "default": 0.0, "min": 0.0, "max": 1.0, "doc": "0 shows it." } },
  "graph": {
    "nodes": [
      { "id": "noise", "type": "noise.fbm", "pos": [0, 0], "inputs": { "scale": 6.0 } },
      { "id": "amount", "type": "param", "pos": [0, 260], "param": "dissolve" },
      { "id": "burn", "type": "dissolve", "pos": [260, 60], "inputs": { "edgeWidth": 0.06 } },
      { "id": "out", "type": "output", "pos": [520, 60], "inputs": { "albedo": [0.6, 0.6, 0.65] } }
    ],
    "links": [
      { "from": "noise.value", "to": "burn.noise" },
      { "from": "amount.value", "to": "burn.threshold" },
      { "from": "burn.alpha", "to": "out.alpha" }
    ]
  }
})";

struct Window {
    stdfs::path dir;
    CommandRegistry registry;
    std::unique_ptr<GraphModel> model;
    fa::editor::Shell shell;
    Textures textures;
    std::unique_ptr<MaterialGraphPanel> panel;
    MaterialGraphHost host;
    std::array<bool, kShellPanels> on{};
    std::array<bool*, kShellPanels> flags{};
    std::vector<GraphEditOutcome> edits;
    std::vector<std::string> notices;
    std::uint64_t files = 1, pictureFiles = 1;
    double time = 0.0;
    bool docked = false;  // the panel in the dock of the editor, at its real ids
    static constexpr float kWidth = 1280.0f, kHeight = 800.0f;

    explicit Window(const char* name, bool open = true)
        : dir(stdfs::temp_directory_path() / name),
          shell((stdfs::remove_all(dir), stdfs::create_directories(dir), dir / "layout.json"), dir / "missing.ini",
                {}) {
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        write(kMat, kDissolve);
        register_material_graph_commands(registry, dir.generic_string());
        model = std::make_unique<GraphModel>(
            dir.generic_string(), [this](const std::string& n, const Json& args) { return registry.call(n, args); });
        panel = std::make_unique<MaterialGraphPanel>(textures, false);
        host.model = model.get();
        host.documents = [this] {
            std::vector<std::string> out{kMat};
            if (stdfs::exists(dir / kOther)) out.emplace_back(kOther);
            return out;
        };
        host.notify = [this](const toolui::Text& text, int) { notices.emplace_back(text.value()); };
        host.edited = [this](const GraphEditOutcome& out) { edits.push_back(out); };
        host.filesChanged = [this] { ++files; };
        host.filesRevision = [this] { return files; };
        host.picturesRevision = [this] { return pictureFiles; };
        if (open) REQUIRE_MESSAGE(panel->open(host, kMat, false, false), model->error());
        settle();
    }
    ~Window() {
        panel.reset();
        CHECK(textures.live == 0);
        model.reset();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }

    void write(const std::string& rel, const std::string& text) {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    std::string read(const std::string& rel) const {
        std::ifstream in(dir / rel, std::ios::binary);
        return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    }

    void frame() {
        toolui::Ui& ui = shell.ui();
        if (panel->update(ui, host)) ui.invalidate();
        shell.sync(flags);
        shell.begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        if (docked) {
            shell.declare_dock();
        } else {
            toolui::NodeDesc area;
            area.layout.height = 720.0f;
            area.layout.shrink = 0.0f;
            ui.open("graph-area", area);
            panel->declare(ui, host);
            ui.close();
        }
        shell.end(flags);
    }
    void settle() {
        for (int i = 0; i < 8; ++i) frame();
    }
    // Frames until no picture is left to make.
    void pictures() {
        for (int i = 0; i < 200 && need().wakeIn >= 0.0; ++i) {
            time += 0.05;
            (void)shell.ui().next_frame(time, {int(kWidth), int(kHeight), 1.0f});
            frame();
        }
    }
    void send(const InputEvent& event) {
        (void)shell.ui().feed(event);
        settle();
    }
    toolui::FrameNeed need() {
        toolui::Ui& ui = shell.ui();
        return ui.next_frame(ui.now(), {int(kWidth), int(kHeight), 1.0f});
    }
    const toolui::Node* node(const std::string& name) {
        const std::string id = panel->node(name);
        return id.empty() ? nullptr : shell.ui().find(id);
    }
    void click(float x, float y, toolui::PointerButton button = toolui::PointerButton::Primary) {
        time += 1.0;
        send(InputEvent::move(x, y, time));
        send(InputEvent::down(x, y, time, button));
        send(InputEvent::up(x, y, time, button));
    }
    void click_on(const std::string& name) {
        const toolui::Node* found = node(name);
        REQUIRE_MESSAGE(found, name);
        click(found->rect.x + found->rect.w * 0.5f, found->rect.y + found->rect.h * 0.5f);
    }
    Vec2 port(const std::string& id, const std::string& name, bool output) {
        const auto at = panel->graph_to_window(shell.ui(), id, name, output);
        REQUIRE_MESSAGE(at.has_value(), id << "." << name);
        return *at;
    }
    Vec2 title(const std::string& id) {
        const Vec2 at = port(id, "", false);
        return at;
    }
    void drag(Vec2 a, Vec2 b, bool release = true) {
        time += 1.0;
        send(InputEvent::move(a.x, a.y, time));
        send(InputEvent::down(a.x, a.y, time));
        send(InputEvent::move(a.x + (b.x - a.x) * 0.5f, a.y + (b.y - a.y) * 0.5f, time));
        send(InputEvent::move(b.x, b.y, time));
        if (release) send(InputEvent::up(b.x, b.y, time));
    }
    void drag_with(toolui::PointerButton button, Vec2 a, Vec2 b) {
        time += 1.0;
        send(InputEvent::move(a.x, a.y, time));
        send(InputEvent::down(a.x, a.y, time, button));
        send(InputEvent::move(b.x, b.y, time));
        send(InputEvent::up(b.x, b.y, time, button));
    }
    void press(UiKey key, std::uint8_t modifiers = 0) {
        time += 1.0;
        send(InputEvent::key_down(key, modifiers, time));
        send(InputEvent::key_up(key, modifiers, time));
    }
    void type(const std::string& text) {
        time += 1.0;
        send(InputEvent::typed(text, time));
    }
};

void named_and_with_roles(Window& window) {
    for (const auto& [name, id] : window.panel->nodes()) {
        const toolui::Node* found = window.shell.ui().find(id);
        if (!found) continue;  // a row of a closed list
        INFO(name, " ", id);
        CHECK(found->role != toolui::Role::None);
        CHECK_FALSE(found->name.empty());
    }
}

}  // namespace

TEST_CASE("the Graph panel: with nothing open it says how to start and asks for no frame") {
    Window window("fa_graph_ui_empty", false);
    CHECK(window.node("gr:open"));
    CHECK(window.node("gr:new"));
    CHECK(window.node("gr:hint"));
    CHECK_FALSE(window.node("gr:canvas"));
    const toolui::FrameNeed need = window.need();
    CHECK_FALSE(need.build);
    CHECK_FALSE(need.draw);
    CHECK(need.wakeIn < 0.0);
}

TEST_CASE("the Graph panel: pictures come one a frame for the nodes in sight, and a still graph asks for no frame") {
    Window window("fa_graph_ui_still", false);
    REQUIRE(window.panel->open(window.host, kMat, false, false));
    std::uint64_t made = window.panel->thumbs().made();
    for (int i = 0; i < 60; ++i) {
        window.time += 0.05;
        (void)window.shell.ui().next_frame(window.time, {1280, 800, 1.0f});
        window.frame();
        CHECK(window.panel->thumbs().made() - made <= 1);
        made = window.panel->thumbs().made();
    }
    window.pictures();
    CHECK(window.panel->thumbs().made() >= 3);
    CHECK(window.panel->thumbs().made() <= 4);
    const toolui::FrameNeed need = window.need();
    CHECK_FALSE(need.build);
    CHECK_FALSE(need.draw);
    CHECK(need.wakeIn < 0.0);

    // Nothing changed: nothing is made or built again.
    const std::uint64_t done = window.panel->thumbs().made();
    const std::uint64_t builds = window.panel->canvas_builds();
    window.shell.ui().invalidate();
    window.settle();
    CHECK(window.panel->thumbs().made() == done);
    CHECK(window.panel->canvas_builds() == builds);

    // Moving a node is not a change of what it shows.
    window.drag(window.title("amount"), {window.title("amount").x + 40.0f, window.title("amount").y + 30.0f});
    window.pictures();
    CHECK(window.panel->thumbs().made() == done);

    if constexpr (fa::editor::testing::kCountsAllocations) {
        const std::size_t before = fa::editor::testing::allocations();
        for (int i = 0; i < 100; ++i) (void)window.panel->update(window.shell.ui(), window.host);
        CHECK(fa::editor::testing::allocations() == before);
    }
}

TEST_CASE("the Graph panel: looking at the files again makes no picture again, a file that changed does") {
    Window window("fa_graph_ui_files");
    window.pictures();
    const int done = window.panel->thumbs().made(), jobs = window.panel->thumbs().jobs();
    REQUIRE(done >= 3);
    // Time goes by: the panel looks at its file now and then, and nothing changed.
    for (int i = 0; i < 40; ++i) {
        window.time += 0.33;
        ++window.files;
        (void)window.shell.ui().next_frame(window.time, {1280, 800, 1.0f});
        CHECK_FALSE(window.panel->update(window.shell.ui(), window.host));
        window.frame();
    }
    CHECK(window.panel->thumbs().jobs() == jobs);
    CHECK(window.panel->thumbs().made() == done);
    CHECK(window.need().wakeIn < 0.0);
    // An image may have been painted: what the nodes show is made again, once.
    ++window.pictureFiles;
    window.shell.ui().invalidate();
    window.frame();
    window.pictures();
    CHECK(window.panel->thumbs().made() == 2 * done);
    CHECK(window.need().wakeIn < 0.0);
}

TEST_CASE("the Graph panel: the keys follow a press on a node, a button or a field of a node") {
    Window window("fa_graph_ui_keys");
    toolui::InputSettings input = window.shell.ui().input_settings();
    input.pressTakesKeyboard = false;  // as in the editor's window
    window.shell.ui().set_input_settings(input);
    window.click(window.title("noise").x, window.title("noise").y);
    CHECK(window.panel->focused(window.shell.ui()));
    window.press(UiKey::Delete);
    REQUIRE(window.edits.size() == 1);
    CHECK(window.model->node_index("noise") < 0);
    window.click(window.title("burn").x, window.title("burn").y);
    window.click_on("gr:side");
    CHECK(window.panel->focused(window.shell.ui()));
    window.press(UiKey::Delete);
    REQUIRE(window.edits.size() == 2);
    CHECK(window.model->node_index("burn") < 0);
}

TEST_CASE("the Graph panel: the node list a right click opens has the keyboard, in the editor's window too") {
    Window window("fa_graph_ui_palette_keys", false);
    window.on[fa::editor::shell_panel_index("graph")] = true;
    window.docked = true;
    // As the editor's: the first press in the panel also makes it the one with the keyboard.
    window.shell.set_panel_body("graph", [&window] {
        if (window.shell.take_keys("graph")) window.panel->focus_canvas();
        window.panel->declare(window.shell.ui(), window.host);
    });
    REQUIRE(window.panel->open(window.host, kMat, false, false));
    window.settle();
    toolui::InputSettings input = window.shell.ui().input_settings();
    input.pressTakesKeyboard = false;
    window.shell.ui().set_input_settings(input);
    const Vec2 empty = window.panel->canvas_to_window(window.shell.ui(), 20.0, 420.0);
    window.click(empty.x, empty.y, toolui::PointerButton::Secondary);
    REQUIRE(window.node("gr:filter"));
    CAPTURE(window.shell.ui().focus());
    for (const char c : std::string("noise")) window.type(std::string(1, c));
    REQUIRE(window.node("gr:add:noise.fbm"));
    CHECK_FALSE(window.node("gr:add:math.add"));
    window.click_on("gr:add:noise.fbm");
    CHECK(window.model->node_count() == 5);
}

TEST_CASE("the Graph panel: every control has a role and a name, and the ids last") {
    Window window("fa_graph_ui_names");
    window.pictures();
    for (const char* name : {"gr:open", "gr:new", "gr:newkind", "gr:add", "gr:save", "gr:fit", "gr:pictures",
                             "gr:duplicate", "gr:copy", "gr:cut", "gr:paste", "gr:group", "gr:comment", "gr:snippet",
                             "gr:canvas", "gr:picture:noise", "gr:in:noise.scale", "gr:ref:amount"})
        CHECK_MESSAGE(window.node(name), std::string(name));
    named_and_with_roles(window);
    const auto ids = window.panel->nodes();
    window.shell.ui().invalidate();
    window.settle();
    CHECK(window.panel->nodes() == ids);
}

TEST_CASE("the Graph panel: a link is made by dragging from port to port, in one step, and a wrong one says why") {
    Window window("fa_graph_ui_link");
    CHECK(window.model->link_count() == 3);
    window.drag(window.port("noise", "value", true), window.port("out", "roughness", false));
    CHECK(window.model->link_count() == 4);
    REQUIRE(window.edits.size() == 1);
    CHECK(window.edits[0].step != 0);
    CHECK(window.model->link_source("out", "roughness").node == "noise");

    // Dragged off its input and dropped on nothing, it is cut.
    const Vec2 in = window.port("out", "roughness", false);
    window.drag(in, {in.x, in.y + 320.0f});
    CHECK(window.model->link_count() == 3);
    CHECK(window.edits.size() == 2);

    // A loop is refused and nothing changes.
    window.drag(window.port("burn", "alpha", true), window.port("noise", "scale", false));
    CHECK(window.model->link_count() == 3);
    REQUIRE(window.edits.size() == 3);  // the refusal is told, and records no step
    CHECK_FALSE(window.edits[2].ok);
    CHECK(window.edits[2].step == 0);
}

TEST_CASE("the Graph panel: dragging nodes is one step; Escape and a lost window give the drag up") {
    Window window("fa_graph_ui_move");
    const Vec2 start = window.title("amount");
    const auto was = window.model->node_pos("amount");
    window.drag(start, {start.x + 60.0f, start.y + 40.0f});
    REQUIRE(window.edits.size() == 1);
    CHECK(window.model->node_pos("amount").x > was.x);
    CHECK(window.model->node_pos("amount").y > was.y);

    const auto moved = window.model->node_pos("amount");
    const Vec2 again = window.title("amount");
    window.drag(again, {again.x - 90.0f, again.y}, false);
    window.press(UiKey::Escape);
    window.send(InputEvent::up(again.x - 90.0f, again.y, window.time));
    CHECK(window.edits.size() == 1);
    CHECK(window.model->node_pos("amount").x == moved.x);
    CHECK(window.title("amount").x == doctest::Approx(again.x));

    window.drag(again, {again.x - 90.0f, again.y}, false);
    window.send(InputEvent::window_focus(false, window.time));
    window.send(InputEvent::window_focus(true, window.time));
    CHECK(window.edits.size() == 1);
    CHECK(window.model->node_pos("amount").x == moved.x);
}

TEST_CASE("the Graph panel: a value typed in a node or dragged in it is one step") {
    Window window("fa_graph_ui_value");
    window.click_on("gr:in:noise.scale");
    window.press(UiKey::A, window.shell.ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl);
    window.type("9");
    window.press(UiKey::Enter);
    REQUIRE(window.edits.size() == 1);
    CHECK(window.model->input_value("noise", "scale").get<double>() == doctest::Approx(9.0));

    const toolui::Node* field = window.node("gr:in:noise.scale");
    REQUIRE(field);
    const Vec2 from{field->rect.x + field->rect.w * 0.5f, field->rect.y + field->rect.h * 0.5f};
    window.drag(from, {from.x + 50.0f, from.y});
    REQUIRE(window.edits.size() == 2);
    CHECK(window.model->input_value("noise", "scale").get<double>() > 9.0);

    const double kept = window.model->input_value("noise", "scale").get<double>();
    window.drag(from, {from.x + 80.0f, from.y}, false);
    window.press(UiKey::Escape);
    window.send(InputEvent::up(from.x + 80.0f, from.y, window.time));
    CHECK(window.edits.size() == 2);
    CHECK(window.model->input_value("noise", "scale").get<double>() == doctest::Approx(kept));
}

TEST_CASE("the Graph panel: the node list finds a node by name and Enter adds it, selected") {
    Window window("fa_graph_ui_palette");
    window.click_on("gr:add");
    REQUIRE(window.node("gr:filter"));
    window.type("math.mul");
    window.press(UiKey::Enter);
    CHECK(window.model->node_count() == 5);
    REQUIRE(window.model->selection().size() == 1);
    CHECK(window.model->node_type(*window.model->selection().begin())->type == "math.mul");
    CHECK_FALSE(window.node("gr:filter"));

    // A wire dropped on nothing opens the list, and what is chosen arrives linked, in one step.
    const std::size_t steps = window.edits.size();
    const Vec2 from = window.port("noise", "value", true);
    window.drag(from, {from.x + 40.0f, from.y + 340.0f});
    REQUIRE(window.node("gr:filter"));
    window.type("math.add");
    window.press(UiKey::Enter);
    CHECK(window.model->node_count() == 6);
    CHECK(window.model->link_count() == 4);
    CHECK(window.edits.size() == steps + 1);

    // The list narrowed by what is typed, and a row clicked.
    window.click_on("gr:add");
    window.type("noise");
    REQUIRE(window.node("gr:add:noise.fbm"));
    CHECK_FALSE(window.node("gr:add:math.add"));
    for (int i = 0; i < 4; ++i) window.frame();
    window.click_on("gr:add:noise.fbm");
    CHECK(window.model->node_count() == 7);
}

TEST_CASE("the Graph panel: delete, duplicate, copy and paste, a group and a comment") {
    Window window("fa_graph_ui_edit");
    const Vec2 at = window.title("noise");
    window.click(at.x, at.y);
    REQUIRE(window.model->selection().count("noise") == 1);
    window.click_on("gr:duplicate");
    CHECK(window.model->node_count() == 5);

    window.click_on("gr:copy");
    window.click_on("gr:paste");
    CHECK(window.model->node_count() == 6);

    window.click_on("gr:group");
    CHECK(window.model->groups().size() == 1);

    window.click_on("gr:comment");
    REQUIRE(window.node("gr:text"));
    window.type("the grain");
    window.press(UiKey::Enter);
    REQUIRE(window.model->selection().size() == 1);
    const std::string picked = *window.model->selection().begin();
    CHECK(window.model->node_comment(picked) == "the grain");
    CHECK(window.node("gr:comment:" + picked));

    const std::size_t steps = window.edits.size();
    window.click_on("gr:cut");
    CHECK(window.model->node_count() == 5);
    CHECK(window.edits.size() == steps + 1);
}

TEST_CASE("the Graph panel: Save asks before it drops edits made by hand or outside") {
    Window window("fa_graph_ui_save");
    window.click_on("gr:save");
    REQUIRE_MESSAGE(window.read("shaders/dissolve.surface.glsl").size() > 0, window.model->status());
    CHECK(window.model->snippet_state() == "in_sync");

    window.write("shaders/dissolve.surface.glsl", "// by hand\n");
    window.drag(window.port("noise", "value", true), window.port("out", "roughness", false));
    window.click_on("gr:save");
    CHECK(window.node("gr:force"));
    window.click_on("gr:force:cancel");
    CHECK(window.read("shaders/dissolve.surface.glsl") == "// by hand\n");
    window.click_on("gr:save");
    window.click_on("gr:force");
    CHECK(window.read("shaders/dissolve.surface.glsl") != "// by hand\n");

    window.click_on("gr:newkind");
    window.click_on("gr:newkind:sprite");
    window.drag(window.port("noise", "value", true), window.port("out", "metallic", false));
    window.click_on("gr:new");
    CHECK(window.node("gr:discard"));
    window.click_on("gr:discard:keep");
    CHECK(window.model->path() == kMat);
    window.click_on("gr:new");
    window.click_on("gr:discard");
    CHECK(window.model->path() == "assets/materials/sprite_graph.material.json");
}

TEST_CASE("the Graph panel: a material with no graph is refused, and one can be started in it") {
    Window window("fa_graph_ui_refused", false);
    window.write(kOther, R"({"format":"factoria.material/1","shader":"shaders/other.surface.glsl"})");
    ++window.files;
    window.settle();
    window.click_on("gr:open");
    window.click_on(std::string("gr:file:") + kOther);
    CHECK_FALSE(window.model->is_open());
    CHECK(window.node("gr:error"));
    CHECK(window.notices.size() == 1);
    window.click_on("gr:start");
    CHECK(window.model->is_open());
    CHECK(window.model->path() == kOther);
    CHECK_FALSE(window.node("gr:error"));
}

namespace {

// A window whose panel has a preview with no GPU: it says so, and nothing waits for it.
struct WithPreview : Window {
    GraphPreview preview;
    explicit WithPreview(const char* name, bool open = true) : Window(name, open), preview(dir.generic_string()) {
        host.preview = &preview;
        settle();
    }
    // Brings a control of the side column into sight and clicks it.
    void reach(const std::string& name) {
        const std::string id = panel->node(name);
        REQUIRE_MESSAGE(!id.empty(), name);
        (void)shell.ui().scroll_into_view(id);
        settle();
        click_on(name);
    }
    void enter(const std::string& name, const std::string& text) {
        reach(name);
        press(UiKey::A, shell.ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl);
        type(text);
        press(UiKey::Enter);
    }
    Json file() const { return Json::parse(read(kMat)); }
};

}  // namespace

TEST_CASE("the Graph panel: the side column holds the preview, the lists and the code, and asks for no frame") {
    WithPreview window("fa_graph_ui_side", false);
    REQUIRE(window.panel->open(window.host, kMat, false, false));
    window.settle();
    window.pictures();
    for (const char* name : {"gr:side", "gr:section:preview", "gr:section:node", "gr:section:params",
                             "gr:section:textures", "gr:section:problems", "gr:section:code", "gr:preview",
                             "gr:preview:state", "gr:shape:Sphere", "gr:shape:Model", "gr:animate", "gr:compare",
                             "gr:params:add", "gr:params:reset", "gr:param:dissolve", "gr:textures:add"})
        CHECK_MESSAGE(window.node(name), std::string(name));
    named_and_with_roles(window);
    CHECK(window.preview.state() == PreviewState::NoRenderer);
    toolui::FrameNeed need = window.need();
    CHECK_FALSE(need.build);
    CHECK_FALSE(need.draw);
    CHECK(need.wakeIn < 0.0);

    // Animate with nothing to draw it with: still no frame.
    window.reach("gr:animate");
    window.pictures();
    CHECK(window.panel->view().animate);
    CHECK(window.preview.animated());
    CHECK(window.need().wakeIn < 0.0);

    // Out of sight the preview does not move; put away, the column is gone.
    window.click_on("gr:side");
    CHECK_FALSE(window.node("gr:preview"));
    CHECK_FALSE(window.preview.animated());
    window.click_on("gr:side");
    CHECK(window.node("gr:preview"));
}

TEST_CASE("the Graph panel: the Model shape lists the models of the project, asked only when it is chosen") {
    WithPreview window("fa_graph_ui_models");
    int asked = 0;
    window.host.models = [&asked] {
        ++asked;
        return std::vector<std::string>{"assets/models/a.glb", "assets/models/b.gltf"};
    };
    window.settle();
    CHECK(asked == 0);
    window.reach("gr:shape:Model");
    CHECK(window.panel->view().shape == PreviewShape::Model);
    CHECK(window.node("gr:model:message"));
    window.reach("gr:model");
    window.click_on("gr:model:assets/models/b.gltf");
    CHECK(window.panel->view().model == "assets/models/b.gltf");
    CHECK(window.preview.model() == "assets/models/b.gltf");
    CHECK(asked == 1);
}

TEST_CASE("the Graph panel: a parameter is made, tried in the preview, made the default, renamed and deleted") {
    WithPreview window("fa_graph_ui_params");
    window.reach("gr:params:add");
    REQUIRE(window.node("gr:entry:name"));
    window.enter("gr:entry:name", "glow");
    window.reach("gr:entry:create");
    REQUIRE(window.edits.size() == 1);
    CHECK(window.edits[0].step != 0);
    CHECK(window.file()["params"]["glow"]["type"] == "float");
    CHECK_FALSE(window.node("gr:entry:name"));

    // A value tried in the preview is not written, until it is made the default.
    window.enter("gr:param:glow", "0.5");
    CHECK(window.preview.param_overrides().value("glow", 0.0) == doctest::Approx(0.5));
    CHECK(window.file()["params"]["glow"]["default"] == 0.0);
    window.reach("gr:param:default:glow");
    CHECK(window.file()["params"]["glow"]["default"] == 0.5);
    CHECK(window.preview.param_overrides().empty());
    CHECK(window.edits.size() == 2);

    window.reach("gr:param:rename:glow");
    window.enter("gr:param:newname:glow", "shine");
    CHECK(window.file()["params"].contains("shine"));
    CHECK_FALSE(window.file()["params"].contains("glow"));
    CHECK(window.edits.size() == 3);

    // One a node reads is not deleted: it says why and selects the node.
    window.reach("gr:param:delete:dissolve");
    CHECK(window.file()["params"].contains("dissolve"));
    CHECK(window.node("gr:entry:message"));
    CHECK(window.model->selection() == std::set<std::string>{"amount"});
    window.reach("gr:param:delete:shine");
    CHECK_FALSE(window.file()["params"].contains("shine"));
    CHECK(window.edits.size() == 4);
}

TEST_CASE("the Graph panel: a texture is made and deleted, and a name that is taken is refused in the form") {
    WithPreview window("fa_graph_ui_textures");
    window.reach("gr:textures:add");
    window.enter("gr:entry:name", "dissolve");
    window.reach("gr:entry:create");
    CHECK(window.node("gr:entry:error"));
    CHECK(window.edits.empty());
    window.enter("gr:entry:name", "maskMap");
    window.reach("gr:entry:create");
    REQUIRE(window.edits.size() == 1);
    CHECK(window.file()["textures"].contains("maskMap"));
    CHECK(window.node("gr:texture:maskMap"));
    window.reach("gr:texture:delete:maskMap");
    CHECK_FALSE(window.file().value("textures", Json::object()).contains("maskMap"));
    CHECK(window.edits.size() == 2);
}

TEST_CASE("the Graph panel: the selected node is edited beside the canvas, and a link cut there") {
    WithPreview window("fa_graph_ui_inspect");
    window.model->select_only({"noise"});
    window.settle();
    REQUIRE(window.node("gr:side:in:noise.scale"));
    CHECK(window.node("gr:reset:noise.scale"));
    window.enter("gr:side:in:noise.scale", "3");
    CHECK(window.model->input_value("noise", "scale").get<double>() == doctest::Approx(3.0));
    CHECK(window.edits.size() == 1);
    window.reach("gr:reset:noise.scale");
    CHECK(window.model->input_value("noise", "scale").is_null());
    CHECK(window.edits.size() == 2);
    CHECK_FALSE(window.node("gr:reset:noise.scale"));

    window.model->select_only({"burn"});
    window.settle();
    window.reach("gr:cut:burn.noise");
    CHECK(window.model->link_count() == 2);
    window.reach("gr:side:delete");
    CHECK(window.model->node_count() == 3);
}

TEST_CASE("the Graph panel: a problem selects its node, and the code shown is the checker's") {
    WithPreview window("fa_graph_ui_problems", false);
    Json broken = Json::parse(kDissolve);
    broken["graph"]["nodes"][0]["inputs"]["nothing"] = 1.0;
    window.write(kMat, broken.dump(2));
    REQUIRE_MESSAGE(window.panel->open(window.host, kMat, false, false), window.model->error());
    window.settle();
    const MaterialGraphReport& report = window.model->report();
    REQUIRE(report.errors.size() + report.warnings.size() > 0);
    const std::string first = report.errors.empty() ? "gr:problem:w0" : "gr:problem:e0";
    REQUIRE(window.node(first));
    window.reach(first);
    CHECK(window.model->selection() == std::set<std::string>{"noise"});

    window.write(kMat, kDissolve);
    window.panel->close(window.host);
    REQUIRE(window.panel->open(window.host, kMat, false, false));
    window.settle();
    CHECK(window.panel->code_shown().empty());
    window.reach("gr:section:code");
    CHECK(window.node("gr:code"));
    CHECK(window.panel->code_shown() == window.model->report().snippet);
    CHECK_FALSE(window.panel->code_shown().empty());
}

TEST_CASE("the Graph panel in the dock: what drops or replaces work is a person's, the rest anybody's") {
    Window window("fa_graph_ui_dock", false);
    const std::size_t graph = fa::editor::shell_panel_index("graph");
    REQUIRE(graph < fa::editor::kShellPanels);
    window.on[graph] = true;
    window.docked = true;
    window.shell.set_panel_body("graph", [&window] { window.panel->declare(window.shell.ui(), window.host); });
    REQUIRE_MESSAGE(window.panel->open(window.host, kMat, false, false), window.model->error());
    window.settle();
    const auto person = [&](const std::string& name) {
        const toolui::Node* found = window.node(name);
        REQUIRE_MESSAGE(found, name);
        const std::string id(found->id);
        INFO(name, " ", id);
        CHECK(id.starts_with("editor/dock/panel/graph/area/"));
        CHECK(fa::editor::agent_node_access(id, name, true, false).person != nullptr);
        CHECK(fa::editor::agent_node_access(id, {}, true, false).person != nullptr);  // by its id alone
    };
    // Every control on screen is classified, and these are anybody's.
    const auto anybody = [&](const char* name) {
        const toolui::Node* found = window.node(name);
        REQUIRE_MESSAGE(found, name);
        const auto access = fa::editor::agent_node_access(found->id, name, true, false);
        INFO(name, " ", found->id);
        CHECK(access.classified);
        CHECK(access.person == nullptr);
    };
    for (const char* name : {"gr:open", "gr:new", "gr:add", "gr:save", "gr:fit", "gr:canvas", "gr:params:add"})
        anybody(name);

    window.click_on("gr:save");
    window.write("shaders/dissolve.surface.glsl", "// by hand\n");
    window.drag(window.port("noise", "value", true), window.port("out", "roughness", false));
    window.click_on("gr:save");
    person("gr:force");
    window.click_on("gr:force:cancel");

    window.write(kMat, window.read(kMat) + "\n");
    window.click_on("gr:save");
    person("gr:conflict:overwrite");
    person("gr:conflict:reload");
    anybody("gr:conflict:cancel");
    window.click_on("gr:conflict:cancel");
    ++window.files;
    window.settle();
    person("gr:reload");

    window.click_on("gr:new");
    person("gr:discard");
    anybody("gr:discard:keep");
}

namespace {

// `nodes` nodes in a grid: a constant, a chain of additions that also reads seven back, and the output.
std::string grid_material(int nodes) {
    Json list = Json::array(), links = Json::array();
    const auto at = [](int i) { return Json::array({(i % 25) * 240, (i / 25) * 220}); };
    const auto from = [](int i) { return "n" + std::to_string(i) + (i == 0 ? ".value" : ".result"); };
    list.push_back(Json{{"id", "n0"}, {"type", "const.float"}, {"pos", at(0)}, {"inputs", {{"value", 0.001}}}});
    for (int i = 1; i <= nodes - 2; ++i) {
        const std::string id = "n" + std::to_string(i);
        list.push_back(Json{{"id", id}, {"type", "math.add"}, {"pos", at(i)}});
        links.push_back(Json{{"from", from(i - 1)}, {"to", id + ".a"}});
        if (i <= 401) links.push_back(Json{{"from", from(std::max(0, i - 7))}, {"to", id + ".b"}});
    }
    list.push_back(Json{{"id", "out"}, {"type", "output"}, {"pos", at(nodes - 1)}});
    links.push_back(Json{{"from", from(nodes - 2)}, {"to", "out.roughness"}});
    return Json{{"format", "factoria.material/1"},
                {"shader", "shaders/grid.surface.glsl"},
                {"graph", {{"nodes", list}, {"links", links}}}}
        .dump();
}

// How many sockets' fields and pictures the last build declared: what a frame costs beyond the canvas itself.
int declared_on_nodes(Window& window) {
    int found = 0;
    for (const auto& [name, id] : window.panel->nodes())
        if ((name.starts_with("gr:in:") || name.starts_with("gr:picture:")) && window.shell.ui().find(id)) ++found;
    return found;
}

}  // namespace

TEST_CASE("node pictures: with more nodes in sight than the atlas holds, the first have one and it settles") {
    Textures textures;
    {
        const std::size_t extra = 20, total = std::size_t(kGraphThumbSlots) + extra;
        const Json document = Json::parse(grid_material(int(total) + 1));  // and its output
        const stdfs::path dir = stdfs::temp_directory_path() / "fa_graph_thumbs_many";
        GraphThumbs thumbs(textures, false);
        std::vector<std::string> all;
        for (std::size_t i = 0; i < total; ++i) all.push_back("n" + std::to_string(i));
        const auto settle = [&](const std::vector<std::string>& wanted) {
            int turns = 0;
            do {
                thumbs.set_document(dir.generic_string(), kMat, &document, 1, 1);
                (void)thumbs.update(wanted);
            } while (thumbs.busy() && ++turns < 1000);
            return turns;
        };
        const auto shown = [&](const std::vector<std::string>& wanted) {
            int views = 0;
            for (const std::string& id : wanted) {
                const GraphThumbs::Picture p = thumbs.picture(id);
                CHECK_MESSAGE((p.view != 0) == p.why.empty(), id, " ", p.why);
                views += p.view != 0;
            }
            return views;
        };
        REQUIRE(settle(all) < 1000);
        CHECK(shown(all) == kGraphThumbSlots);
        const int made = thumbs.made();
        CHECK(made == kGraphThumbSlots);
        settle(all);
        CHECK(thumbs.made() == made);
        // Looking at the last ones: they take the places of those out of sight.
        const std::vector<std::string> last(all.end() - std::ptrdiff_t(extra), all.end());
        REQUIRE(settle(last) < 1000);
        CHECK(shown(last) == int(extra));
        CHECK(thumbs.made() == made + int(extra));
    }
    CHECK(textures.live == 0);
}

TEST_CASE("the Graph panel: 500 nodes and 900 wires are declared for what is in sight and read once per change") {
    Window window("fa_graph_ui_big", false);
    const auto open = [&window](int nodes) {
        window.panel->close(window.host);
        window.write(kMat, grid_material(nodes));
        ++window.files;
        REQUIRE_MESSAGE(window.panel->open(window.host, kMat, false, false), window.model->error());
        window.settle();
        MaterialGraphViewState& view = window.panel->view();
        view.canvas.zoomX = view.canvas.zoomY = 1.0;
        view.canvas.x = view.canvas.y = -40.0;
        view.fitNext = false;
        window.shell.ui().invalidate();
        window.settle();
        window.pictures();
    };
    open(100);
    const int small = declared_on_nodes(window);
    CHECK(small > 0);
    open(500);
    REQUIRE(window.model->node_count() == 500);
    REQUIRE(window.model->link_count() == 900);
    CHECK(declared_on_nodes(window) == small);
    CHECK(window.panel->thumbs().made() < 80);

    // Still: no frame asked for, and a frame that is drawn anyway reads and allocates nothing.
    const toolui::FrameNeed still = window.need();
    CHECK_FALSE(still.build);
    CHECK_FALSE(still.draw);
    CHECK(still.wakeIn < 0.0);
    int builds = window.panel->canvas_builds();
    window.shell.ui().invalidate();
    window.settle();
    CHECK(window.panel->canvas_builds() == builds);
    if constexpr (fa::editor::testing::kCountsAllocations) {
        const std::size_t before = fa::editor::testing::allocations();
        for (int i = 0; i < 20; ++i) (void)window.panel->update(window.shell.ui(), window.host);
        CHECK(fa::editor::testing::allocations() == before);
    }

    // Looking around reads nothing again.
    const Vec2 middle = window.panel->canvas_to_window(window.shell.ui(), 200.0, 190.0);
    window.drag_with(toolui::PointerButton::Middle, middle, {middle.x - 120.0f, middle.y - 80.0f});
    window.time += 1.0;
    window.send(InputEvent::wheel(middle.x, middle.y, 0.0f, -1.0f, false, window.time));
    window.pictures();
    CHECK(window.panel->canvas_builds() == builds);
    CHECK(window.edits.empty());

    // A drag of one node and of a hundred: one step each, and one reading of the graph.
    MaterialGraphViewState& view = window.panel->view();
    view.canvas.zoomX = view.canvas.zoomY = 1.0;
    view.canvas.x = view.canvas.y = -40.0;
    window.shell.ui().invalidate();
    window.settle();
    Vec2 at = window.title("n1");
    window.drag(at, {at.x + 30.0f, at.y + 20.0f});
    CHECK(window.edits.size() == 1);
    CHECK(window.panel->canvas_builds() <= builds + 1);
    std::set<std::string> hundred;
    for (int i = 0; i < 100; ++i) hundred.insert("n" + std::to_string(i));
    window.model->select_only(hundred);
    window.shell.ui().invalidate();
    window.settle();
    builds = window.panel->canvas_builds();
    at = window.title("n1");
    window.drag(at, {at.x + 30.0f, at.y + 20.0f});
    CHECK(window.edits.size() == 2);
    CHECK(window.panel->canvas_builds() <= builds + 1);
}
