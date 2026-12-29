// The editor's frame: who gets an event while the tools' toolkit and the ImGui panels share the window
// (frame_router.h), and the registry of panels with its first layout and the panels kept from before (shell.h).
#include <doctest.h>

#include <array>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#include "alloc_count.h"
#include "bar_text.h"
#include "editor_strings.h"
#include "fa/core/fs.h"
#include "fa/toolui/registry.h"
#include "frame_router.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::editor::FrameRouter;
using fa::editor::PanelSide;
using fa::editor::Routed;
using toolui::InputEvent;
using toolui::PointerButton;
using toolui::UiKey;

namespace {

// A window of 800 x 600: a toolbar of the toolkit's (a button and a text field), a panel of ImGui's under it, and a
// menu of the toolkit's that opens over the panel.
struct FrameWindow {
    toolui::Strings strings;
    toolui::Ui ui{"editor", strings};
    toolui::Theme theme = toolui::Theme::graphite();
    FrameRouter router;
    bool menu = false;
    bool dialog = false;
    bool rows = false;  // something in the toolbar that takes Delete, as a list of rows does

    static toolui::NodeDesc control(toolui::Role role, const char* name, float width, float height) {
        toolui::NodeDesc desc;
        desc.role = role;
        desc.name = toolui::literal_text(name);
        desc.layout.width = width;
        desc.layout.height = height;
        desc.input.focus = true;
        return desc;
    }

    void build() {
        ui.begin({800, 600, 1.0f}, theme);
        toolui::NodeDesc bar;
        bar.layout.direction = toolui::Direction::Row;
        bar.layout.height = 40.0f;
        ui.open("bar", bar);
        toolui::NodeDesc play = control(toolui::Role::Button, "Play", 100, 40);
        play.kind = "button";
        play.input.click = true;
        ui.open("play", play);
        ui.close();
        toolui::NodeDesc field = control(toolui::Role::TextField, "Name", 200, 40);
        field.kind = "field";
        field.value = "";
        field.input.text = field.input.drag = field.input.set = true;
        ui.open("name", field);
        ui.close();
        toolui::NodeDesc groups = control(toolui::Role::Button, "Next group", 40, 40);  // as the dock's own F6
        groups.kind = "button";
        groups.input.click = true;
        groups.input.shortcut = {UiKey::F6, false, 0};
        ui.open("groups", groups);
        ui.close();
        if (rows) {
            toolui::NodeDesc list = control(toolui::Role::Button, "Rows", 40, 40);
            list.kind = "button";
            list.input.click = true;
            list.input.shortcut = {UiKey::Delete, false, 0};
            ui.open("rows", list);
            ui.close();
        }
        ui.close();
        toolui::NodeDesc panel = control(toolui::Role::None, "Inspector", 800, 500);
        panel.kind = "panelArea";
        panel.input.foreign = true;
        ui.open("panel", panel);
        ui.close();
        if (dialog) {
            toolui::NodeDesc over;
            over.kind = "dialog";
            over.layout.width = over.layout.height = 100.0f;
            toolui::Overlay where;
            where.rect = fa::Rect{300.0f, 300.0f, 1.0f, 1.0f};
            over.overlay = where;
            over.input.modal = true;
            ui.open("dialog", over);
            ui.close();
        }
        if (menu) {
            toolui::NodeDesc popup;
            popup.kind = "menu";
            popup.layout.width = 200.0f;
            popup.layout.height = 100.0f;
            toolui::Overlay where;
            where.rect = fa::Rect{100.0f, 100.0f, 200.0f, 1.0f};
            popup.overlay = where;
            popup.input.dismiss = toolui::Dismiss::Swallow;
            ui.open("menu", popup);
            toolui::NodeDesc item = control(toolui::Role::Button, "Item", 200, 30);
            item.kind = "button";
            item.input.click = true;
            ui.open("item", item);
            ui.close();
            ui.close();
        }
        ui.end();
    }

    fa::Vec2 middle(const char* id) {
        const toolui::Node* node = ui.find(std::string("editor/") + id);
        REQUIRE_MESSAGE(node != nullptr, "no node " << id);
        return {node->rect.x + node->rect.w * 0.5f, node->rect.y + node->rect.h * 0.5f};
    }
    Routed move(fa::Vec2 at, const PanelSide& side = {}) {
        return router.route(ui, InputEvent::move(at.x, at.y), side);
    }
    Routed down(fa::Vec2 at, const PanelSide& side = {}) {
        return router.route(ui, InputEvent::down(at.x, at.y), side);
    }
    Routed up(fa::Vec2 at, const PanelSide& side = {}) { return router.route(ui, InputEvent::up(at.x, at.y), side); }
    Routed key(UiKey k, std::uint8_t modifiers = 0, const PanelSide& side = {}) {
        return router.route(ui, InputEvent::key_down(k, modifiers), side);
    }
    bool clicked(const char* id) {
        const bool out = ui.response(std::string("editor/") + id).clicks > 0;
        build();
        return out;
    }
};

}  // namespace

TEST_CASE("the frame's router: a press over an ImGui popup is ImGui's, and a menu of the toolkit's is not") {
    FrameWindow w;
    w.build();
    const fa::Vec2 play = w.middle("bar/play");
    PanelSide popup;
    popup.popupOpen = true;
    // An ImGui popup is open: the click that closes it presses nothing of the toolbar's.
    CHECK(w.move(play, popup).toPanels);
    CHECK(w.down(play, popup).toPanels);
    CHECK(w.router.panels_hold());
    CHECK(w.up(play, popup).toPanels);
    CHECK_FALSE(w.router.panels_hold());
    CHECK_FALSE(w.clicked("bar/play"));
    // Without it the same click is the toolkit's, and ImGui is told the pointer left.
    const Routed over = w.move(play);
    CHECK_FALSE(over.toPanels);
    CHECK(over.leavePanels);
    CHECK_FALSE(w.down(play).toPanels);
    CHECK_FALSE(w.up(play).toPanels);
    CHECK(w.clicked("bar/play"));
}

TEST_CASE("the frame's router: a toolkit menu over an old panel takes the pointer") {
    FrameWindow w;
    w.menu = true;
    w.build();
    w.build();  // the overlay is placed against what the build before measured
    const fa::Vec2 item = w.middle("menu/item");
    // ImGui has a window there (the panel under the menu): the menu is drawn above it, so the menu has the pointer.
    PanelSide under;
    under.over = true;
    CHECK(w.move(item, under).leavePanels);
    CHECK_FALSE(w.down(item, under).toPanels);
    CHECK_FALSE(w.up(item, under).toPanels);
    CHECK(w.clicked("menu/item"));
    // The wheel over the menu does not scroll the panel under it.
    CHECK_FALSE(w.router.route(w.ui, InputEvent::wheel(item.x, item.y, 0, 1), under).toPanels);
}

TEST_CASE("the frame's router: a drag stays with the side it started on") {
    FrameWindow w;
    w.build();
    const fa::Vec2 panel = w.middle("panel"), play = w.middle("bar/play");
    // The pointer's shape is ImGui's over its panel and while it holds a button, the toolkit's over the toolbar.
    w.move(panel);
    CHECK_FALSE(w.router.cursor(w.ui));
    w.move(play);
    CHECK(w.router.cursor(w.ui) == fa::AppCursor::Arrow);
    w.move(panel);
    CHECK(w.down(panel).toPanels);
    // Out of the panel, over the toolbar, with the button held: still ImGui's, and nothing of the toolbar reacts.
    CHECK(w.move(play).toPanels);
    CHECK_FALSE(w.router.cursor(w.ui));
    CHECK_FALSE(w.ui.response("editor/bar/play").hovered);
    CHECK(w.up(play).toPanels);
    CHECK_FALSE(w.clicked("bar/play"));
    // And the other way: a press on the toolbar that is let go over the panel.
    w.move(play);
    CHECK_FALSE(w.down(play).toPanels);
    CHECK_FALSE(w.move(panel).toPanels);
    CHECK_FALSE(w.up(panel).toPanels);
    CHECK_FALSE(w.clicked("bar/play"));
    // A release that never comes (the window lost the focus) leaves nothing held.
    CHECK(w.down(panel).toPanels);
    w.router.route(w.ui, InputEvent::window_focus(false), {});
    CHECK_FALSE(w.router.panels_hold());
}

TEST_CASE("the frame's router: a file the toolkit drags takes ImGui's pointer and button with it") {
    FrameWindow w;
    w.build();
    w.build();
    const fa::Vec2 from = w.middle("bar/name");  // the field: a node of this window that can be dragged
    const fa::Vec2 to = w.middle("panel");
    const auto send = [&](const InputEvent& e) { return w.router.route(w.ui, e, {}); };
    const auto drag = [&](const char* kind) {
        (void)send(InputEvent::down(from.x, from.y, 1.0));
        (void)send(InputEvent::move(from.x + 8.0f, from.y, 1.05));
        w.build();
        fa::toolui::DragData data;
        data.kind = kind;
        data.data = "art/hero.png";
        w.ui.start_drag("editor/bar/name", data);
        REQUIRE(w.ui.drag_data() != nullptr);
    };

    drag("asset");
    Routed r = send(InputEvent::move(to.x, to.y, 1.1));
    CHECK(r.pressPanels);  // once
    CHECK(r.toPanels);
    CHECK_FALSE(r.leavePanels);
    r = send(InputEvent::move(to.x + 5.0f, to.y, 1.2));
    CHECK_FALSE(r.pressPanels);
    CHECK(r.toPanels);
    r = send(InputEvent::up(to.x + 5.0f, to.y, 1.3));
    CHECK(r.toPanels);
    CHECK_FALSE(r.releasePanels);
    CHECK_FALSE(w.router.carrying());

    drag("asset");
    (void)send(InputEvent::move(to.x, to.y, 2.1));
    r = send(InputEvent::key_down(UiKey::Escape, 0, 2.2));
    CHECK(r.releasePanels);
    CHECK_FALSE(w.router.carrying());
    (void)send(InputEvent::up(to.x, to.y, 2.3));

    drag("paintSwatch");  // nothing ImGui's panels know: the drag stays the toolkit's
    r = send(InputEvent::move(to.x, to.y, 3.1));
    CHECK_FALSE(r.pressPanels);
    CHECK_FALSE(r.toPanels);
}

TEST_CASE("the frame's router: a press over a floating ImGui window takes the keyboard from the toolkit") {
    FrameWindow w;
    w.build();
    const fa::Vec2 name = w.middle("bar/name"), panel = w.middle("panel");
    w.move(name);
    w.down(name);
    w.up(name);
    w.build();
    REQUIRE(w.ui.text_input().wanted);
    PanelSide floating;
    floating.over = true;
    w.move(panel, floating);
    CHECK(w.down(panel, floating).toPanels);
    CHECK(w.up(panel, floating).toPanels);
    w.build();
    CHECK(w.ui.focus().empty());
    CHECK_FALSE(w.ui.text_input().wanted);
}

TEST_CASE("the frame's router: what a viewport tool has picked takes Delete from a list of the toolkit's") {
    FrameWindow w;
    w.rows = true;
    w.build();
    CHECK_FALSE(w.key(UiKey::Delete).toPanels);
    w.router.route(w.ui, InputEvent::key_up(UiKey::Delete), {});
    PanelSide picked;
    picked.toolDelete = picked.toolBackspace = true;
    CHECK(w.key(UiKey::Delete, 0, picked).toPanels);
    CHECK(w.router.route(w.ui, InputEvent::key_up(UiKey::Delete), picked).toPanels);  // never half a key
    CHECK(w.key(UiKey::Backspace, 0, picked).toPanels);
    // A text being typed keeps both.
    w.build();
    const fa::Vec2 name = w.middle("bar/name");
    w.move(name);
    w.down(name);
    w.up(name);
    w.build();
    REQUIRE(w.ui.text_input().wanted);
    CHECK_FALSE(w.key(UiKey::Delete, 0, picked).toPanels);
    CHECK_FALSE(w.key(UiKey::Backspace, 0, picked).toPanels);
}

TEST_CASE("the frame's router: the keyboard moves between an ImGui text field and the toolkit's") {
    FrameWindow w;
    w.build();
    const fa::Vec2 name = w.middle("bar/name"), panel = w.middle("panel");
    PanelSide typing;
    typing.textActive = true;
    // Being typed in ImGui: every key is its own.
    CHECK(w.key(UiKey::A, 0, typing).toPanels);
    // A press on the toolkit's field: the ImGui field lets go.
    w.move(name, typing);
    const Routed press = w.down(name, typing);
    CHECK_FALSE(press.toPanels);
    CHECK(press.dropPanelFocus);
    w.up(name, typing);
    w.build();
    CHECK_FALSE(w.key(UiKey::A).toPanels);
    CHECK_FALSE(w.router.route(w.ui, InputEvent::typed("a"), {}).toPanels);
    // The release goes where the press went: ImGui never saw this A go down, so it does not see it come up.
    CHECK_FALSE(w.router.route(w.ui, InputEvent::key_up(UiKey::A), {}).toPanels);
    // Back to the panel: its rectangle has the keyboard again, and keys and text go to ImGui.
    w.move(panel);
    CHECK(w.down(panel).toPanels);
    w.up(panel);
    w.build();
    CHECK(w.key(UiKey::A).toPanels);
    CHECK(w.router.route(w.ui, InputEvent::typed("a"), {}).toPanels);
}

TEST_CASE("the frame's router: the editor's shortcuts reach it past a focused button, not past a text field") {
    FrameWindow w;
    w.build();
    const fa::Vec2 play = w.middle("bar/play"), name = w.middle("bar/name");
#ifdef __APPLE__
    const std::uint8_t mod = toolui::mods::kSuper;
#else
    const std::uint8_t mod = toolui::mods::kCtrl;
#endif
    w.move(play);
    w.down(play);
    w.up(play);
    w.build();
    CHECK(w.key(UiKey::S, mod).toPanels);  // Cmd or Ctrl+S saves
    CHECK(w.key(UiKey::Z, mod).toPanels);
    // F6 is Play and Pause, not the toolkit's "next group"; with Shift it is the toolkit's.
    CHECK(w.key(UiKey::F6).toPanels);
    CHECK_FALSE(w.clicked("bar/groups"));
    CHECK(w.key(UiKey::F5).toPanels);
    // Under a dialog neither starts, stops nor resumes the game.
    w.dialog = true;
    w.build();
    CHECK_FALSE(w.key(UiKey::F6).toPanels);
    CHECK_FALSE(w.key(UiKey::F5).toPanels);
    w.dialog = false;
    w.build();
    CHECK(w.key(UiKey::F6).toPanels);
    w.move(name);
    w.down(name);
    w.up(name);
    w.build();
    CHECK_FALSE(w.key(UiKey::A, mod).toPanels);  // select all, in the field
    CHECK(w.key(UiKey::S, mod).toPanels);        // the field has no use for it
}

TEST_CASE("the frame's router: a press of the mouse on the frame leaves the keys where they were") {
    FrameWindow w;
    toolui::InputSettings settings = w.ui.input_settings();
    settings.pressTakesKeyboard = false;  // as the editor's shell sets it
    w.ui.set_input_settings(settings);
    w.build();
    const fa::Vec2 play = w.middle("bar/play"), name = w.middle("bar/name"), panel = w.middle("panel");
    const auto click = [&w](fa::Vec2 at) {
        w.move(at);
        w.down(at);
        w.up(at);
        w.build();
    };
    // The panel (the game, in Play) has the keyboard: a button pressed does not take it.
    click(panel);
    click(play);
    CHECK(w.ui.focus() == "editor/panel");
    CHECK(w.key(UiKey::Space).toPanels);
    CHECK(w.router.route(w.ui, InputEvent::key_up(UiKey::Space), {}).toPanels);
    CHECK_FALSE(w.clicked("bar/play"));
    // A button reached by the keyboard lets go of it when the mouse goes elsewhere on the frame.
    w.ui.set_focus("editor/bar/play");
    w.build();
    click(w.middle("bar/groups"));
    CHECK(w.ui.focus().empty());
    CHECK(w.key(UiKey::Space).toPanels);
    CHECK_FALSE(w.clicked("bar/play"));
    // A text field is what a press gives the keyboard to.
    click(name);
    CHECK(w.ui.focus() == "editor/bar/name");
}

TEST_CASE("the frame's router: the release of a key goes where its press went") {
    FrameWindow w;
    w.build();
    w.ui.set_focus("editor/bar/play");  // as Tab leaves it
    w.build();
    CHECK_FALSE(w.key(UiKey::Space).toPanels);
    w.ui.set_focus("editor/panel");  // the keyboard goes elsewhere while the key is held
    w.build();
    CHECK_FALSE(w.router.route(w.ui, InputEvent::key_down(UiKey::Space, 0, 0.0, true), {}).toPanels);
    CHECK_FALSE(w.router.route(w.ui, InputEvent::typed(" "), {}).toPanels);
    CHECK_FALSE(w.router.route(w.ui, InputEvent::key_up(UiKey::Space), {}).toPanels);
    // And the other way: the panel's key is the panel's to the end, though a button has the keyboard by then.
    CHECK(w.key(UiKey::Delete).toPanels);
    w.ui.set_focus("editor/bar/play");
    w.build();
    CHECK(w.router.route(w.ui, InputEvent::key_down(UiKey::Delete, 0, 0.0, true), {}).toPanels);
    CHECK(w.router.route(w.ui, InputEvent::key_up(UiKey::Delete), {}).toPanels);
    // A window that loses the focus forgets the keys held: their releases may never come.
    CHECK_FALSE(w.key(UiKey::Space).toPanels);
    w.router.route(w.ui, InputEvent::window_focus(false), {});
    CHECK(w.router.route(w.ui, InputEvent::key_up(UiKey::Space), {}).toPanels);
}

TEST_CASE("the editor's panels: the keys the frame leaves alone, and Play's go to the view") {
    const stdfs::path dir = stdfs::temp_directory_path() / "fa_shell_keys";
    stdfs::remove_all(dir);
    stdfs::create_directories(dir);
    fa::editor::Shell shell(dir / "layout.json", dir / "missing.ini", {});
    CHECK_FALSE(shell.ui().input_settings().pressTakesKeyboard);
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
    on[0] = on[1] = on[2] = true;
    shell.sync(flags);
    const auto frame = [&shell, &flags] {
        shell.begin(800, 600, 1.0f, 0.0f);
        shell.declare_dock();
        shell.end(flags);
    };
    frame();
    frame();
    shell.ui().set_focus("editor/dock/tab/hierarchy");
    frame();
    shell.keys_to_view();
    frame();
    frame();  // and they stay there: the view's room is what takes them
    CHECK(shell.ui().focus() == "editor/dock/panel/viewport/area");
    CHECK(shell.ui().keyboard_owner() == "editor/dock/panel/viewport/area");
    stdfs::remove_all(dir);
}

TEST_CASE("the editor's panels: a body that asks for it keeps the keyboard; the others do not") {
    const stdfs::path dir = stdfs::temp_directory_path() / "fa_shell_keeps_keys";
    stdfs::remove_all(dir);
    stdfs::create_directories(dir);
    fa::editor::Shell shell(dir / "layout.json", dir / "missing.ini", {});
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
    const auto body = [&shell] {
        toolui::NodeDesc leaf;
        leaf.layout.height = 20.0f;
        shell.ui().leaf("body", leaf);
    };
    shell.set_panel_body("inspector", body);
    shell.set_panel_body("animation", body, true);
    on[0] = true;
    on[fa::editor::shell_panel_index("inspector")] = on[fa::editor::shell_panel_index("animation")] = true;
    shell.sync(flags);
    for (int i = 0; i < 2; ++i) {
        shell.begin(1200, 800, 1.0f, 0.0f);
        shell.declare_dock();
        shell.end(flags);
    }
    const toolui::Node* plain = shell.ui().find("editor/dock/panel/inspector/area");
    const toolui::Node* keeps = shell.ui().find("editor/dock/panel/animation/area");
    REQUIRE(plain);
    REQUIRE(keeps);
    CHECK_FALSE(plain->input.keepsKeyboard);
    CHECK(keeps->input.keepsKeyboard);
    stdfs::remove_all(dir);
}

TEST_CASE("the editor's panels: closing a dialog leaves the tab it opened over the scene in front") {
    const stdfs::path dir = stdfs::temp_directory_path() / "fa_shell_popup_tab";
    stdfs::remove_all(dir);
    stdfs::create_directories(dir);
    {
        fa::editor::Shell shell(dir / "layout.json", dir / "missing.ini", {});
        std::array<bool, fa::editor::kShellPanels> on{};
        std::array<bool*, fa::editor::kShellPanels> flags{};
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        shell.set_panel_body("feedback", [&shell] { shell.ui().leaf("body", toolui::NodeDesc{}); }, true);
        on[0] = on[fa::editor::shell_panel_index("feedback")] = true;
        shell.sync(flags);
        bool open = false, ask = false;
        const auto frame = [&] {
            shell.begin(1200, 800, 1.0f, 0.0f);
            shell.declare_dock();
            if (std::exchange(open, false)) {
                ask = true;
                shell.show_window(
                    "Help");  // as the editor does it: the question opens in the frame that asks for the tab
            }
            if (ask) {
                toolui::NodeDesc dialog;
                dialog.role = toolui::Role::Group;
                dialog.name = toolui::literal_text("Question");
                toolui::Overlay where;
                where.rect = fa::Rect{0.0f, 0.0f, 1200.0f, 800.0f};
                where.side = toolui::Side::Center;
                dialog.overlay = where;
                dialog.input.modal = true;
                shell.ui().open("question", dialog);
                toolui::NodeDesc yes;
                yes.role = toolui::Role::Button;
                yes.name = toolui::literal_text("Yes");
                yes.input.click = yes.input.focus = true;
                yes.layout.width = 80.0f;
                yes.layout.height = 24.0f;
                shell.ui().leaf("yes", yes);
                shell.ui().close();
            }
            shell.end(flags);
        };
        const std::string view = "editor/dock/panel/viewport/area";
        frame();
        REQUIRE(shell.show_window("###Viewport"));  // the tab that opened last is in front of the scene's
        shell.keys_to_view();
        for (int i = 0; i < 3; ++i) frame();
        REQUIRE(shell.ui().focus() == view);  // what the dialog goes back to
        open = true;
        for (int i = 0; i < 3; ++i) frame();
        REQUIRE(shell.shown("feedback"));
        REQUIRE(shell.ui().blocking_modal(0) != toolui::kNoNode);
        ask = false;
        for (int i = 0; i < 3; ++i) frame();
        CHECK(shell.shown("feedback"));
    }
    stdfs::remove_all(dir);
}

TEST_CASE("the editor's panels: the first start shows the scene and the right column") {
    const stdfs::path dir = stdfs::temp_directory_path() / "fa_shell_first";
    stdfs::remove_all(dir);
    stdfs::create_directories(dir);
    std::vector<std::size_t> closed;
    fa::editor::Shell shell(dir / "layout.json", dir / "missing.ini",
                            [&closed](std::size_t i) { closed.push_back(i); });
    CHECK(shell.panels().all().size() == fa::editor::kShellPanels);
    for (std::size_t i = 0; i < fa::editor::kShellPanels; ++i)
        CHECK_MESSAGE(shell.layout().contains(fa::editor::shell_panels()[i].id) == (i <= 2),
                      fa::editor::shell_panels()[i].id);

    // What the code switches and what the dock shows are one.
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
    on[0] = on[1] = on[2] = true;
    shell.sync(flags);
    const std::size_t console = fa::editor::shell_panel_index("console");
    on[console] = true;
    shell.sync(flags);
    CHECK(shell.layout().contains("console"));
    CHECK(shell.show_window("Console"));
    on[console] = false;
    shell.sync(flags);
    CHECK_FALSE(shell.layout().contains("console"));
    CHECK_FALSE(shell.show_window("Console"));  // showing is not opening
    CHECK_FALSE(shell.layout().contains("console"));
    // A panel the dock closed clears its flag; the scene never closes.
    CHECK(shell.layout().close(shell.panels(), "hierarchy") == toolui::DockClose::Closed);
    on[0] = false;
    shell.sync(flags);
    CHECK_FALSE(on[1]);
    CHECK(on[0]);
    CHECK(shell.layout().contains("viewport"));
    // A button of the frame that switches a panel while the frame is being declared is not undone by its end.
    shell.sync(flags);
    shell.begin(800, 600, 1.0f, 0.0f);
    on[console] = true;
    shell.end(flags);
    CHECK(on[console]);
    shell.sync(flags);
    CHECK(shell.layout().contains("console"));
    stdfs::remove_all(dir);
}

TEST_CASE("the editor's panels: Play gives the scene the whole window and the layout stays") {
    const stdfs::path dir = stdfs::temp_directory_path() / "fa_shell_stage";
    stdfs::remove_all(dir);
    stdfs::create_directories(dir);
    fa::editor::Shell shell(dir / "layout.json", dir / "missing.ini", {});
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
    on[0] = on[1] = on[2] = true;
    shell.sync(flags);

    shell.begin(800, 600, 2.0f, 0.0f);
    shell.declare_stage();
    shell.end(flags);
    CHECK(shell.stage());
    const toolui::Node* stage = shell.ui().find(fa::editor::Shell::kStage);
    REQUIRE(stage);
    CHECK(stage->input.foreign);
    CHECK(stage->rect.w == 800.0f);
    CHECK(stage->rect.h == 600.0f);
    CHECK(shell.shown("viewport"));
    CHECK_FALSE(shell.shown("hierarchy"));
    CHECK_FALSE(shell.shown("inspector"));
    // What was open stays open: only nothing but the scene is on screen.
    CHECK(on[1]);
    CHECK(on[2]);
    CHECK(shell.layout().contains("hierarchy"));
    shell.begin(800, 600, 2.0f, 0.0f);
    shell.end(flags);
    CHECK_FALSE(shell.stage());
    stdfs::remove_all(dir);
}

TEST_CASE("the editor's panels: a layout saved with the Audio panel gets the Console, which shows the plays now") {
    const stdfs::path dir = stdfs::temp_directory_path() / "fa_shell_audio";
    stdfs::remove_all(dir);
    stdfs::create_directories(dir);
    {
        fa::editor::Shell shell(dir / "layout.json", dir / "missing.ini", {});
        CHECK(shell.layout().open(shell.panels(), "console"));
        CHECK(shell.store().flush());
    }
    std::string text;
    {
        std::ifstream in(dir / "layout.json", std::ios::binary);
        text.assign(std::istreambuf_iterator<char>(in), {});
    }
    const std::size_t at = text.find("\"console\"");
    REQUIRE(at != std::string::npos);
    text.replace(at, 9, "\"audio\"");
    {
        std::ofstream out(dir / "layout.json", std::ios::binary);
        out << text;
    }
    {
        fa::editor::Shell shell(dir / "layout.json", dir / "missing.ini", {});
        CHECK(shell.layout().contains("console"));
        CHECK_FALSE(shell.layout().contains("audio"));
    }
    stdfs::remove_all(dir);
}

TEST_CASE("the editor's panels: what was open in the ImGui editor is taken over once, and its file is left alone") {
    const stdfs::path dir = stdfs::temp_directory_path() / "fa_shell_migration";
    stdfs::remove_all(dir);
    stdfs::create_directories(dir);
    // The bits of the old mask are the ImGui editor's own list of panels (toolui's layout store), which still had Audio.
    const unsigned console = 3, devices = 38;
    REQUIRE(fa::editor::shell_panel_index("devices") == fa::editor::kShellPanels - 1);
    const unsigned long long mask = 1ull | (1ull << console) | (1ull << devices);
    const std::string ini = "[FactorIAEditor][Panels]\nOpen=" + std::to_string(mask) + "\nDrawOnDemand=0\n";
    {
        std::ofstream out(dir / "old.ini", std::ios::binary);
        out << ini;
    }
    {
        fa::editor::Shell shell(dir / "layout.json", dir / "old.ini", {});
        CHECK(shell.layout().contains("viewport"));
        CHECK(shell.layout().contains("console"));
        CHECK(shell.layout().contains("devices"));
        CHECK_FALSE(shell.layout().contains("hierarchy"));
        CHECK(shell.store().settings().value("drawOnDemand", true) == false);
        CHECK(shell.layout().close(shell.panels(), "devices") == toolui::DockClose::Closed);
        CHECK(shell.store().flush());
    }
    // The second start reads the layout file, not the ImGui one.
    fa::editor::Shell again(dir / "layout.json", dir / "old.ini", {});
    CHECK(again.layout().contains("console"));
    CHECK_FALSE(again.layout().contains("devices"));
    std::ifstream in(dir / "old.ini", std::ios::binary);
    const std::string kept((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    CHECK(kept == ini);
    stdfs::remove_all(dir);
}

TEST_CASE("the editor's frame: an unchanged frame of its own code asks the heap for nothing") {
    using fa::editor::testing::allocations;
    const stdfs::path dir = stdfs::temp_directory_path() / "fa_shell_allocations";
    stdfs::create_directories(dir);
    fa::editor::Shell shell(dir / "layout.json", dir / "missing.ini", {});
    std::array<bool, fa::editor::kShellPanels> open{};
    open[0] = open[1] = open[2] = true;
    std::array<bool*, fa::editor::kShellPanels> flags{};
    for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &open[i];

    // What the frame's code does around the toolkit's widgets (shell_editor.cpp): the dock, the labels and the buttons
    // are declared between begin() and end(), and are not counted here.
    fa::editor::BarText bar;
    const std::string scene = "scenes/a_level_with_a_long_name.scene.json";
    const fa::editor::ShellPrefs prefs{.drawOnDemand = true, .aiInputHeight = 80.0, .rewindSeconds = 30.0};
    fa::editor::ShellPrefs saved = prefs;
    double now = 0.0;
    std::size_t asked = 0, texts = 0;
    const auto frame = [&] {
        const std::size_t before = allocations();
        shell.sync(flags);
        shell.begin(1200, 800, 1.0f, 20.0f);
        asked += allocations() - before;
        shell.declare_dock();
        const std::size_t after = allocations();
        shell.end(flags);
        shell.store().tick(now);
        (void)shell.store().take_error();
        const bool changed = saved != prefs;
        const std::array<toolui::Text, 8> said{
            bar.title("A project of long name", scene, true),
            bar.scene(scene, scene, true),
            bar.fps(60.0f),
            bar.entities(100000),
            bar.errors(3),
            bar.view(1920, 1080, 1.0f),
            bar.report_hint(),
            bar.note(7, [] { return toolui::Text::kept("An AI run is editing the scene"); })};
        texts = said.size();
        asked += allocations() - after;
        CHECK_FALSE(changed);
        now += 10.0;  // the layout file has long been written
    };
    for (int i = 0; i < 6; ++i) frame();
    (void)shell.store().flush();
    for (int i = 0; i < 3; ++i) frame();
    asked = 0;
    frame();
    CHECK(texts == 8);
    if constexpr (fa::editor::testing::kCountsAllocations)
        CHECK(asked == 0);
    else
        MESSAGE("not counted in this build (alloc_count.h)");

    // Each text is made again when what it says changes, and only then.
    const std::size_t before = allocations();
    CHECK(bar.fps(30.0f).value() == "30 FPS");
    if constexpr (fa::editor::testing::kCountsAllocations) CHECK(allocations() > before);
    CHECK(bar.title("P", "scenes/main.scene.json", false).value() == "P  /  main.scene");
    CHECK(bar.title("P", "scenes/main.scene.json", true).value() == "P  /  main.scene *");
    toolui::Strings words;
    fa::editor::add_editor_strings(words);
    CHECK(words.resolve(bar.scene("a.json", "b.json", true)) == "a.json  (editing b.json *)");
    CHECK(bar.scene("a.json", "a.json", false).value() == "a.json");
    CHECK(words.resolve(bar.errors(1)) == "1 script error");
    CHECK(words.resolve(bar.errors(0)) == "0 script errors");
    CHECK(bar.view(800, 600, 0.5f).value() == "800x600  50%");
    CHECK(bar.note(8, [] { return toolui::Text::kept("another"); }).value() == "another");

    std::error_code ec;
    stdfs::remove_all(dir, ec);
}
