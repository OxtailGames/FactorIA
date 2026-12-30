// The Blockout panel built headless: a still one asks for no frame, a big level builds what a small one does, a gesture is one
// command, a running game changes nothing, the keys stay with the brush list after a button, and its mode texts are the model's.
#include <doctest.h>

#include <array>
#include <filesystem>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/toolui/widgets/lists.h"
#include "level_model.h"
#include "editor_strings.h"
#include "level_panel.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::editor::LevelHost;
using fa::editor::LevelPanel;
using fa::editor::LevelToolMode;
using fa::editor::LevelUi;
using toolui::InputEvent;
using toolui::UiKey;

namespace {

std::shared_ptr<const fa::LevelDoc> document(int brushes, int groups = 0) {
    auto doc = std::make_shared<fa::LevelDoc>(fa::make_level_doc());
    for (int g = 0; g < groups; ++g) {
        fa::LevelGroup group;
        group.id = "group" + std::to_string(g + 1);
        doc->groups.push_back(group);
    }
    for (int i = 0; i < brushes; ++i) {
        fa::LevelBrush b = fa::editor::level_default_brush(fa::LevelBrushKind::Box, fa::LevelBrushMode::Add, 0.5f);
        b.id = "box" + std::to_string(i + 1);
        b.position.x = static_cast<float>(i);
        doc->brushes.push_back(b);
    }
    return doc;
}

struct Window {
    double time = 10.0;
    stdfs::path dir;
    std::unique_ptr<fa::editor::Shell> shell;
    LevelPanel panel;
    LevelUi state;
    LevelHost host;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    std::vector<std::pair<std::string, Json>> commands;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;

    Window() {
        dir = fa::fs::make_temp_dir("fa_level_window").value();
        shell = std::make_unique<fa::editor::Shell>(dir / "layout.json", dir / "missing.ini", nullptr);
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        host.state = &state;
        host.editable = true;
        host.open = [](const std::string&) {};
        host.reload = [] {};
        host.create = [](const std::string&) {};
        host.addToScene = [] {};
        host.run = [this](const std::string& command, const Json& args) {
            commands.emplace_back(command, args);
            return true;
        };
        host.runFrom = [this](const std::string& command, const Json& args, const fa::LevelDoc&) {
            commands.emplace_back(command, args);
            return true;
        };
        host.body = [] { return fa::editor::LevelBody{}; };
        host.check = [] {};
        host.focusFinding = [](int) {};
        host.warn = [](const std::string&) {};
    }
    ~Window() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void open(std::shared_ptr<const fa::LevelDoc> doc) {
        state.openPath = state.path = "assets/levels/a.level.json";
        state.doc = std::move(doc);
        ++state.docVersion;
        settle();
    }
    void frame() {
        shell->sync(flags);
        shell->begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = shell->ui();
        toolui::NodeDesc area;
        area.layout.height = 600.0f;
        area.layout.width = 640.0f;
        area.layout.shrink = 0.0f;
        ui.open("level-area", area);
        panel.declare(ui, host);
        ui.close();
        shell->end(flags);
    }
    void settle() {
        for (int i = 0; i < 8; ++i) frame();
    }
    void send(const InputEvent& event) {
        (void)shell->ui().feed(event);
        frame();
        frame();
    }
    std::string id(const std::string& name) {
        for (const auto& [at, id] : panel.nodes())
            if (at == name) return id;
        return {};
    }
    const toolui::Node* node(const std::string& name) {
        const std::string at = id(name);
        return at.empty() ? nullptr : shell->ui().find(at);
    }
    void click(fa::Vec2 p) {
        time += 2.0;
        send(InputEvent::move(p.x, p.y, time));
        send(InputEvent::down(p.x, p.y, time));
        send(InputEvent::up(p.x, p.y, time + 0.05));
        settle();
    }
    void click(const std::string& name) {
        const toolui::Node* n = node(name);
        REQUIRE_MESSAGE(n, name);
        click(fa::Vec2{n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f});
    }
    // Opens or closes a section by its header.
    void section(const std::string& name) {
        const toolui::Node* n = node(name);
        REQUIRE_MESSAGE(n, name);
        click(fa::Vec2{n->rect.x + 30.0f, n->rect.y + 10.0f});
    }
    void press(UiKey key) {
        time += 0.5;
        send(InputEvent::key_down(key, 0, time));
        send(InputEvent::key_up(key, 0, time + 0.05));
        settle();
    }
    const toolui::Node* row(const std::string& brush) {
        return shell->ui().find(toolui::view_row_id(id("lev:brushes"), brush));
    }
    // The check box inside a brush's row.
    const toolui::Node* lock(const std::string& brush) {
        const toolui::Node* r = row(brush);
        REQUIRE_MESSAGE(r, brush);
        for (const toolui::Node& n : shell->ui().nodes())
            if (n.role == toolui::Role::Checkbox && n.rect.y >= r->rect.y && n.rect.y < r->rect.y + r->rect.h &&
                n.rect.x >= r->rect.x && n.rect.x < r->rect.x + r->rect.w)
                return &n;
        return nullptr;
    }
    bool still() {
        toolui::Ui& ui = shell->ui();
        const toolui::FrameNeed need = ui.next_frame(ui.now() + 100.0, {int(kWidth), int(kHeight), 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }
};

}  // namespace

TEST_CASE("the Blockout panel: still, it asks for no frame, with nothing open and with a level") {
    Window w;
    w.settle();
    CHECK(w.still());
    CHECK(w.node("lev:path"));
    CHECK_FALSE(w.node("lev:brushes"));
    w.open(document(4, 1));
    REQUIRE(w.node("lev:brushes"));
    CHECK(w.node("lev:mode"));
    CHECK(w.node("lev:check"));
    CHECK(w.still());
    CHECK(w.shell->strings().unknown_keys().empty());
}

TEST_CASE("the Blockout panel: 500 brushes make the nodes that 20 make") {
    std::array<std::size_t, 2> nodes{};
    const std::array<int, 2> brushes{20, 500};
    for (std::size_t n = 0; n < brushes.size(); ++n) {
        Window w;
        w.open(document(brushes[n]));
        nodes[n] = w.shell->ui().nodes().size();
        CHECK(w.still());
    }
    CHECK(nodes[1] == nodes[0]);
}

TEST_CASE("the Blockout panel: every section opens with its texts and goes still") {
    Window w;
    auto doc = std::make_shared<fa::LevelDoc>(*document(3, 2));
    doc->guides.emplace();
    w.open(doc);
    w.state.selected = {"box1"};
    w.state.selectedGroup = "group1";
    w.settle();
    for (const char* name : {"lev:tool", "lev:check-section", "lev:brushes-section"}) w.section(name);  // close
    w.section("lev:guides");
    CHECK(w.panel.guides_shown());
    CHECK(w.node("lev:gridSize"));
    CHECK(w.still());
    w.section("lev:guides");
    w.section("lev:groups-section");
    CHECK(w.node("lev:groups"));
    CHECK(w.node("lev:groupName"));
    CHECK(w.still());
    w.section("lev:groups-section");
    w.section("lev:materials");
    CHECK(w.node("lev:slots"));
    CHECK(w.node("lev:colour"));
    CHECK(w.still());
    w.section("lev:materials");
    CHECK(w.node("lev:hollow"));
    CHECK(w.node("lev:clip"));
    CHECK(w.commands.empty());
    CHECK(w.shell->strings().unknown_keys().empty());
}

TEST_CASE("the Blockout panel: a click picks a brush, the lock box is one command, the game running changes nothing") {
    Window w;
    w.open(document(4));
    const toolui::Node* r = w.row("box2");
    REQUIRE(r);
    w.click(fa::Vec2{r->rect.x + 20.0f, r->rect.y + r->rect.h * 0.5f});
    CHECK(w.state.selected == std::vector<std::string>{"box2"});
    CHECK(w.commands.empty());

    const toolui::Node* box = w.lock("box3");
    REQUIRE(box);
    const fa::Vec2 at{box->rect.x + box->rect.w * 0.5f, box->rect.y + box->rect.h * 0.5f};
    w.click(at);
    REQUIRE(w.commands.size() == 1);
    CHECK(w.commands[0].first == "level.set_brush");
    CHECK(w.commands[0].second.value("id", "") == "box3");
    CHECK(w.commands[0].second.value("locked", false));

    w.commands.clear();
    w.host.editable = false;
    w.settle();
    w.click(at);
    w.click("lev:addBrush");
    w.press(UiKey::Delete);
    CHECK(w.commands.empty());
}

TEST_CASE("the Blockout panel: a drag on the grid size is one command, Escape gives it up") {
    Window w;
    w.open(document(2));
    w.section("lev:guides");
    const toolui::Node* n = w.node("lev:gridSize");
    REQUIRE(n);
    const fa::Vec2 from{n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f};
    w.send(InputEvent::move(from.x, from.y, 30.0));
    w.send(InputEvent::down(from.x, from.y, 30.0));
    w.send(InputEvent::move(from.x + 30.0f, from.y, 30.1));
    w.send(InputEvent::move(from.x + 60.0f, from.y, 30.2));
    CHECK(w.commands.empty());
    w.send(InputEvent::up(from.x + 60.0f, from.y, 30.3));
    w.settle();
    REQUIRE(w.commands.size() == 1);
    CHECK(w.commands[0].first == "level.restore");

    w.commands.clear();
    w.send(InputEvent::move(from.x, from.y, 50.0));
    w.send(InputEvent::down(from.x, from.y, 50.0));
    w.send(InputEvent::move(from.x + 60.0f, from.y, 50.1));
    w.send(InputEvent::key_down(UiKey::Escape, 0, 50.2));
    w.send(InputEvent::up(from.x + 60.0f, from.y, 50.3));
    w.settle();
    CHECK(w.commands.empty());
}

TEST_CASE("the Blockout panel: a press on a button leaves the keys on the brush list") {
    Window w;
    w.open(document(4));
    const toolui::Node* r = w.row("box1");
    REQUIRE(r);
    w.click(fa::Vec2{r->rect.x + 20.0f, r->rect.y + r->rect.h * 0.5f});
    const std::string list = w.id("lev:brushes");
    CHECK(w.shell->ui().focus() == list);
    w.click("lev:addBrush");
    CHECK(w.shell->ui().focus() == list);
    REQUIRE(w.commands.size() == 1);
    CHECK(w.commands[0].first == "level.add_brush");
    w.state.selected = {"box1"};  // the test's host makes no new brush
    w.settle();
    w.press(UiKey::Down);
    CHECK(w.state.selected == std::vector<std::string>{"box2"});
    w.commands.clear();
    w.press(UiKey::Delete);
    REQUIRE(w.commands.size() == 1);
    CHECK(w.commands[0].first == "level.remove_brush");
    CHECK(w.commands[0].second["ids"] == Json::array({"box2"}));
    // a held key deletes once
    w.commands.clear();
    w.state.selected = {"box3"};
    w.settle();
    w.send(InputEvent::key_down(UiKey::Delete, 0, 80.0, true));
    CHECK(w.commands.empty());
}

TEST_CASE("the Blockout panel: the mode texts are the ones of the model") {
    using toolui::operator""_k;
    const std::array<toolui::TextKey, fa::editor::kLevelToolModeCount> names{
        "editor.level.mode.off"_k,     "editor.level.mode.select"_k, "editor.level.mode.box"_k,
        "editor.level.mode.polygon"_k, "editor.level.mode.face"_k,   "editor.level.mode.edge"_k,
        "editor.level.mode.vertex"_k,  "editor.level.mode.move"_k,   "editor.level.mode.rotate"_k,
        "editor.level.mode.clip"_k,    "editor.level.mode.hollow"_k};
    const std::array<toolui::TextKey, fa::editor::kLevelToolModeCount> hints{
        "editor.level.hint.off"_k,     "editor.level.hint.select"_k, "editor.level.hint.box"_k,
        "editor.level.hint.polygon"_k, "editor.level.hint.face"_k,   "editor.level.hint.edge"_k,
        "editor.level.hint.vertex"_k,  "editor.level.hint.move"_k,   "editor.level.hint.rotate"_k,
        "editor.level.hint.clip"_k,    "editor.level.hint.hollow"_k};
    toolui::Strings strings;
    fa::editor::add_editor_strings(strings);
    for (int i = 0; i < fa::editor::kLevelToolModeCount; ++i) {
        const auto mode = static_cast<LevelToolMode>(i);
        CHECK(strings.resolve_english(names[std::size_t(i)]) ==
              strings.resolve_english(fa::editor::level_tool_mode_name(mode)));
        CHECK(strings.resolve_english(hints[std::size_t(i)]) ==
              strings.resolve_english(fa::editor::level_tool_mode_hint(mode)));
    }
}

TEST_CASE(
    "the Blockout panel: a number left in a field and the button that took the keyboard both reach the document") {
    Window w;
    std::vector<fa::LevelDoc> written;
    bool aside = false;  // a big document: its write ends later, or when somebody waits for it
    SUBCASE("written in the press") {}
    SUBCASE("written on a thread") { aside = true; }
    std::shared_ptr<const fa::LevelDoc> pending;
    w.host.finishWrites = [&w, &pending] {
        if (!pending) return;
        w.state.doc = std::move(pending);
        pending.reset();
        ++w.state.docVersion;
    };
    w.host.runFrom = [&](const std::string& command, const Json& args, const fa::LevelDoc& basis) {
        w.host.finishWrites();
        w.commands.emplace_back(command, args);
        CHECK(basis == *w.state.doc);
        const auto doc = fa::parse_level_doc(args["doc"], "a.level.json");
        REQUIRE(doc.ok());
        written.push_back(*doc);
        pending = std::make_shared<const fa::LevelDoc>(*doc);
        if (!aside) w.host.finishWrites();
        return true;
    };
    auto doc = std::make_shared<fa::LevelDoc>(*document(2));
    doc->guides = fa::LevelGuides{};
    doc->guides->height = 2.0f;
    w.open(doc);
    w.section("lev:guides");
    CHECK(w.panel.guides_shown());
    w.click("lev:gridSize");
    w.send(InputEvent::key_down(
        UiKey::A, w.shell->ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl, w.time + 0.2));
    w.send(InputEvent::typed("1.5"));
    CHECK(w.commands.empty());
    const toolui::Node* n = w.node("lev:clearGuides");
    REQUIRE(n);
    const fa::Vec2 at{n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f};
    toolui::Ui& ui = w.shell->ui();
    (void)ui.feed(InputEvent::move(at.x, at.y, w.time + 1.0));
    (void)ui.feed(InputEvent::down(at.x, at.y, w.time + 1.0));
    (void)ui.feed(InputEvent::up(at.x, at.y, w.time + 1.05));
    w.settle();
    w.host.finishWrites();
    REQUIRE(written.size() == 2);
    CHECK(w.state.doc->gridSize == 1.5f);
    CHECK_FALSE(w.state.doc->guides.has_value());
}
