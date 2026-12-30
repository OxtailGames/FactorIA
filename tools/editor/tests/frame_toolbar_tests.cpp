// The bar over the editor's panels (frame_toolbar.h): nothing overlaps in a small window or with long words, and the
// Panels button's list opens, closes and picks with events, as a person does it.
#include <doctest.h>

#include <array>
#include <filesystem>
#include <string>
#include <vector>

#include "frame_toolbar.h"
#include "shell.h"
#include "level_sections.h"
#include "tool_sections.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::editor::GizmoMode;
using toolui::InputEvent;
using toolui::UiKey;

namespace {

struct Bar {
    stdfs::path dir;
    fa::editor::Shell shell;
    fa::editor::ToolbarModel model;
    fa::editor::ToolbarState state;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    std::vector<std::string> opened, closed;
    int plays = 0, exports = 0, resets = 0;
    double time = 0.0;

    static stdfs::path folder(const char* name) {
        const stdfs::path dir = stdfs::temp_directory_path() / name;
        stdfs::remove_all(dir);
        stdfs::create_directories(dir);
        return dir;
    }

    Bar(const char* name, int width, int height)
        : dir(folder(name)), shell(dir / "layout.json", dir / "missing.ini", {}) {
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        on[0] = on[1] = on[2] = true;
        shell.sync(flags);
        model.title = toolui::literal_text("A project with a rather long name  /  the first level of it *");
        model.width = float(width);
        model.height = float(height);
        model.have = true;
        frame();
        frame();
    }
    ~Bar() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }

    void frame() {
        shell.sync(flags);
        shell.begin(int(model.width), int(model.height), 1.0f, 0.0f);
        const auto r = fa::editor::declare_toolbar(shell.ui(), model, state, shell.panels(), shell.layout());
        if (!r.open.empty()) opened.push_back(r.open);
        if (!r.close.empty()) closed.push_back(r.close);
        plays += r.play ? 1 : 0;
        exports += r.exporting ? 1 : 0;
        resets += r.resetLayout ? 1 : 0;
        if (r.mode) model.mode = *r.mode;
        shell.declare_dock();
        shell.end(flags);
    }
    void send(const InputEvent& event) {
        (void)shell.ui().feed(event);
        frame();
        frame();
    }
    void click_at(float x, float y) {
        time += 1.0;  // never a double click
        send(InputEvent::move(x, y, time));
        send(InputEvent::down(x, y, time, toolui::PointerButton::Primary));
        send(InputEvent::up(x, y, time, toolui::PointerButton::Primary));
    }
    const toolui::Node* item(const char* key) { return shell.ui().find(std::string("editor/toolbar/") + key); }
    void click(const toolui::Node* node) {
        REQUIRE(node);
        click_at(node->rect.x + node->rect.w * 0.5f, node->rect.y + node->rect.h * 0.5f);
    }
    void press(UiKey key) {
        send(InputEvent::key_down(key, 0, time));
        send(InputEvent::key_up(key));
    }
    void type(const char* text) { send(InputEvent::typed(text, time)); }
    // The first row of the open list, or item of the open menu, with this name (the window is in English).
    const toolui::Node* row(toolui::Role role, const std::string& name) {
        const auto found = shell.ui().find(role, name);
        return found.empty() ? nullptr : found.front();
    }

    // Every control of the row is inside the window and none covers another.
    void check_rects() {
        std::vector<std::pair<std::string, fa::Rect>> seen;
        for (const char* key :
             {"project", "select", "move", "rotate", "scale", "panels", "export", "more", "play", "pause", "stop"}) {
            const toolui::Node* node = item(key);
            if (!node || node->rect.w <= 0.0f) continue;
            const fa::Rect r = node->rect;
            CHECK_MESSAGE(r.x >= -0.5f, key);
            CHECK_MESSAGE(r.x + r.w <= model.width + 0.5f, key, " ends at ", r.x + r.w);
            for (const auto& [other, o] : seen)
                CHECK_MESSAGE((r.x >= o.x + o.w - 0.5f || o.x >= r.x + r.w - 0.5f), key, " covers ", other);
            seen.emplace_back(key, r);
        }
    }
    // Every tool and Export can still be reached: its own button, or the "more" menu.
    bool all_reachable() {
        for (const char* key : {"select", "move", "rotate", "scale", "export"})
            if (!item(key) && !item("more")) return false;
        return item("panels") && (item("play") || item("pause"));
    }
};

}  // namespace

TEST_CASE("the editor's toolbar: nothing overlaps at 1024x642, with long words, or in a narrow window") {
    for (const char* language : {"en", "es", "pseudo"}) {
        for (const int width : {1600, 1024, 760, 560, 420}) {
            CAPTURE(language);
            CAPTURE(width);
            Bar bar("fa_toolbar_rects", width, 642);
            REQUIRE(bar.shell.strings().set_language(language));
            for (const bool playing : {false, true}) {
                bar.model.editing = !playing;
                bar.model.playing = playing;
                bar.frame();
                bar.frame();
                bar.check_rects();
                CHECK(bar.all_reachable());
                CHECK((bar.item("stop") != nullptr) == playing);
            }
        }
    }
}

TEST_CASE("the editor's toolbar: names are beside the icons while there is room, and the setting leaves only icons") {
    Bar bar("fa_toolbar_names", 1600, 900);
    const float named = bar.item("move")->rect.w;
    bar.shell.ui().set_button_names(false);
    bar.frame();
    bar.frame();
    CHECK(bar.item("move")->rect.w < named);
    CHECK(bar.item("panels")->rect.w < named * 1.5f);
    CHECK_FALSE(bar.item("more"));
    bar.check_rects();
}

TEST_CASE("the editor's toolbar: the Panels button lists every panel, and a pick opens or closes it") {
    Bar bar("fa_toolbar_panels", 1024, 642);
    bar.click(bar.item("panels"));
    REQUIRE(bar.state.panelsOpen);
    // Every panel of the dock, the tools that are sections of the Inspector, and the project's "New window...".
    CHECK(bar.state.entries.size() ==
          fa::editor::kShellPanels + fa::editor::kToolKinds + fa::editor::level_section_entries().size() + 1);
    // Typing and Enter opens the panel found.
    bar.type("conso");
    bar.press(UiKey::Enter);
    REQUIRE(bar.opened.size() == 1);
    CHECK(bar.opened[0] == "console");
    CHECK_FALSE(bar.state.panelsOpen);

    // Escape closes the list and picks nothing.
    bar.click(bar.item("panels"));
    REQUIRE(bar.state.panelsOpen);
    bar.press(UiKey::Escape);
    CHECK_FALSE(bar.state.panelsOpen);
    CHECK(bar.opened.size() == 1);

    // The button itself closes the list it opened.
    bar.click(bar.item("panels"));
    REQUIRE(bar.state.panelsOpen);
    bar.click(bar.item("panels"));
    CHECK_FALSE(bar.state.panelsOpen);

    // An open panel carries a mark that closes it.
    bar.click(bar.item("panels"));
    bar.type("hierarchy");
    const toolui::Node* row = bar.row(toolui::Role::ListItem, "Hierarchy");
    REQUIRE(row);
    const toolui::Node* mark = bar.shell.ui().find(std::string(row->id) + "/mark");
    REQUIRE(mark);
    bar.click(mark);
    REQUIRE(bar.closed.size() == 1);
    CHECK(bar.closed[0] == "hierarchy");
    CHECK(bar.opened.size() == 1);
}

TEST_CASE("the editor's toolbar: what does not fit is in the More menu, which picks a tool") {
    Bar bar("fa_toolbar_more", 230, 642);
    REQUIRE(bar.item("more"));
    bar.click(bar.item("more"));
    const toolui::Node* turn = bar.row(toolui::Role::MenuItem, "Turn");
    REQUIRE(turn);
    bar.click(turn);
    CHECK(bar.model.mode == GizmoMode::Rotate);
}
