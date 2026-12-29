// The window's menu bar (menu_bar.h) on a toolkit window without an editor: the menus open under their buttons, the
// pointer moves from one to the next, a chosen item runs once, and it all works from the keyboard.
#include <string>

#include "doctest.h"
#include "menu_bar.h"
#include "shell.h"

using namespace fa;
using namespace fa::editor;

namespace {

struct Window {
    Shell shell{std::filesystem::path(), std::filesystem::path(), [](std::size_t) {}};
    menu::BarState bar;
    double time = 0.0;
    int saved = 0, undone = 0, exported = 0;
    bool canUndo = true;

    menu::MainMenu model() {
        menu::MainMenu m;
        m.items.push_back(menu::submenu("File", {menu::action("Save", [this] { ++saved; })}));
        m.items.back().atName = "menu:file";
        m.items.push_back(menu::submenu("Edit", {menu::action("Undo", [this] { ++undone; }, canUndo)}));
        m.items.back().atName = "menu:edit";
        m.items.push_back(menu::action("Export Game", [this] { ++exported; }));
        m.items.back().atName = "menu:export";
        m.trailing = "FactorIA 1.2.3";
        m.trailingAtName = "menu:version";
        return m;
    }

    void frame() {
        time += 1.0 / 60.0;
        (void)ui().next_frame(time, toolui::DrawSize{800, 600, 1.0f});
        bar.record = true;
        shell.begin(800, 600, 1.0f, 24.0f, [this](toolui::Ui& u) {
            menu::MainMenu m = model();
            menu::declare_menu_bar(u, m, bar);
        });
        toolui::NodeDesc other;  // something of the window that has the keyboard before the bar is used
        other.input.focus = other.input.click = true;
        other.layout.height = 40.0f;
        ui().open("other", other);
        ui().close();
        shell.end({});
    }
    void frames(int n = 3) {
        for (int i = 0; i < n; ++i) frame();
    }
    toolui::Ui& ui() { return shell.ui(); }

    const toolui::Node* labelled(toolui::Role role, const std::string& name) {
        for (const toolui::Node& n : ui().nodes())
            if (n.shown && n.role == role && n.name == name) return &n;
        return nullptr;
    }
    Vec2 middle(toolui::Role role, const std::string& name) {
        const toolui::Node* n = labelled(role, name);
        REQUIRE_MESSAGE(n, "no " << name);
        return Vec2{n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f};
    }
    void feed(toolui::InputEvent e) {
        e.time = time;
        ui().feed(e);
    }
    void move(Vec2 at) {
        feed(toolui::InputEvent::move(at.x, at.y));
        frames(2);
    }
    void click(Vec2 at) {
        move(at);
        feed(toolui::InputEvent::down(at.x, at.y));
        frame();
        feed(toolui::InputEvent::up(at.x, at.y));
        frames();
    }
    void key(toolui::UiKey k) {
        feed(toolui::InputEvent::key_down(k));
        frame();
        feed(toolui::InputEvent::key_up(k));
        frames();
    }
};

}  // namespace

TEST_CASE("menu bar: a press opens a menu, the pointer moves to the next and a chosen item runs once") {
    Window w;
    w.frames();
    CHECK(w.labelled(toolui::Role::MenuItem, "Save") == nullptr);
    w.click(w.middle(toolui::Role::Button, "File"));
    CHECK(w.bar.open == "menu:file");
    CHECK(w.labelled(toolui::Role::MenuItem, "Save") != nullptr);
    CHECK(w.bar.shown.size() == 1);

    w.move(w.middle(toolui::Role::Button, "Edit"));
    CHECK(w.bar.open == "menu:edit");
    CHECK(w.labelled(toolui::Role::MenuItem, "Save") == nullptr);
    w.click(w.middle(toolui::Role::MenuItem, "Undo"));
    CHECK(w.undone == 1);
    CHECK(w.saved == 0);
    CHECK(w.bar.open.empty());
    CHECK(w.labelled(toolui::Role::MenuItem, "Undo") == nullptr);
}

TEST_CASE("menu bar: a press on the open menu's button closes it, and a button that is no menu just runs") {
    Window w;
    w.frames();
    w.click(w.middle(toolui::Role::Button, "File"));
    REQUIRE(w.bar.open == "menu:file");
    w.click(w.middle(toolui::Role::Button, "File"));
    CHECK(w.bar.open.empty());
    CHECK(w.labelled(toolui::Role::MenuItem, "Save") == nullptr);
    w.click(w.middle(toolui::Role::Button, "Export Game"));
    CHECK(w.exported == 1);
    CHECK(w.bar.open.empty());
    // The names the autotest and the agents go by.
    REQUIRE(w.bar.named.size() == 4);
    CHECK(w.bar.named[0].first == "menu:file");
    CHECK(w.bar.named[3].first == "menu:version");
}

TEST_CASE("menu bar: the keyboard opens a menu, chooses in it and goes back to where it was") {
    Window w;
    w.frames();
    const std::string other = std::string(w.labelled(toolui::Role::Button, "File")->id);
    std::string before;
    for (const toolui::Node& n : w.ui().nodes())
        if (n.id.ends_with("/other")) before = std::string(n.id);
    REQUIRE_FALSE(before.empty());
    w.ui().set_focus(before);
    w.frames();
    REQUIRE(w.ui().focus() == before);

    w.ui().set_focus(other);
    w.frames();
    w.key(toolui::UiKey::Down);
    CHECK(w.bar.open == "menu:file");
    w.key(toolui::UiKey::Enter);
    CHECK(w.saved == 1);
    CHECK(w.bar.open.empty());
    CHECK(w.ui().focus() == other);

    // Escape closes it without running anything.
    w.key(toolui::UiKey::Down);
    REQUIRE(w.bar.open == "menu:file");
    w.key(toolui::UiKey::Escape);
    CHECK(w.bar.open.empty());
    CHECK(w.saved == 1);

    // A menu reached with the pointer gives the keyboard back to what had it before the first one.
    w.ui().set_focus(before);
    w.frames();
    w.click(w.middle(toolui::Role::Button, "File"));
    w.move(w.middle(toolui::Role::Button, "Edit"));
    REQUIRE(w.bar.open == "menu:edit");
    w.key(toolui::UiKey::Escape);
    CHECK(w.bar.open.empty());
    CHECK(w.ui().focus() == before);

    // Right and Left show the menu beside it, round from the last to the first, and the arrows go on in there.
    w.ui().set_focus(other);
    w.frames();
    w.key(toolui::UiKey::Down);
    REQUIRE(w.bar.open == "menu:file");
    w.key(toolui::UiKey::Right);
    CHECK(w.bar.open == "menu:edit");
    w.key(toolui::UiKey::Right);
    CHECK(w.bar.open == "menu:file");
    w.key(toolui::UiKey::Left);
    CHECK(w.bar.open == "menu:edit");
    w.key(toolui::UiKey::Left);
    REQUIRE(w.bar.open == "menu:file");
    w.key(toolui::UiKey::Enter);
    CHECK(w.saved == 2);
    CHECK(w.bar.open.empty());
    CHECK(w.ui().focus() == other);
}
