// The keyboard: the order of the focus, groups, dialogs, where it goes back to, shortcuts and Escape.
#include <string>
#include <vector>

#include "input_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

struct Panel {
    bool extra = true;
    bool dialog = false;
    bool popup = false;
    bool popupOverDialog = false;

    void operator()(Ui& ui) const {
        ui.column("panel");
        ui.leaf("a", button());
        NodeDesc off = button();
        off.enabled = false;
        ui.leaf("off", off);
        NodeDesc tabs;
        tabs.layout.direction = Direction::Row;
        tabs.input.group = FocusGroup::Horizontal;
        ui.open("tabs", tabs);
        for (const char* name : {"one", "two", "three"}) {
            NodeDesc tab = button(60, 20);
            tab.selected = std::string(name) == "two";
            ui.leaf(name, tab);
        }
        ui.close();
        if (extra) ui.leaf("b", button());
        ui.leaf("name", field());
        ui.close();
        if (popup) {
            NodeDesc d = box(100, 40);
            d.overlay = Overlay{};
            d.overlay->anchor = "panel/a";
            d.input.dismiss = Dismiss::Escape;
            ui.open("popup", d);
            ui.leaf("item", button());
            ui.close();
        }
        if (dialog) {
            NodeDesc d;
            d.role = Role::Dialog;
            d.overlay = Overlay{};
            d.overlay->side = Side::Center;
            d.input.modal = true;
            d.input.dismiss = Dismiss::Escape;
            d.input.shortcutScope = true;
            ui.open("dialog", d);
            ui.leaf("no", button());
            NodeDesc yes = button();
            yes.selected = true;
            yes.input.shortcut = parse_shortcut("Mod+Enter").value();
            ui.leaf("yes", yes);
            ui.close();
        }
        if (popupOverDialog) {
            NodeDesc d = box(100, 40);
            d.overlay = Overlay{};
            d.overlay->anchor = "dialog/no";
            d.input.dismiss = Dismiss::Escape;
            ui.open("menu", d);
            ui.leaf("item", button());
            ui.close();
        }
    }
};

std::vector<std::string> tab_order(Window& w, const Panel& panel, int steps, std::uint8_t modifiers = 0) {
    std::vector<std::string> out;
    for (int i = 0; i < steps; ++i) {
        key(w, UiKey::Tab, modifiers);
        out.push_back(w.ui.focus().substr(std::string("test/").size()));
        w.build(panel);
    }
    return out;
}

}  // namespace

TEST_CASE("toolui keyboard: Tab follows the tree, a group is one stop, what is off is passed over") {
    Window w;
    Panel panel;
    w.build(panel);
    CHECK(tab_order(w, panel, 6) ==
          std::vector<std::string>{"panel/a", "panel/tabs/two", "panel/b", "panel/name", "panel/a", "panel/tabs/two"});
    CHECK(w.ui.focus_visible());
    CHECK(w.at("panel/tabs/two").focusVisible);
    CHECK(tab_order(w, panel, 3, mods::kShift) == std::vector<std::string>{"panel/a", "panel/name", "panel/b"});
}

TEST_CASE("toolui keyboard: arrows, Home and End move inside a group, which Tab comes back to") {
    Window w;
    Panel panel;
    w.build(panel);
    w.ui.set_focus("test/panel/tabs/one");
    w.build(panel);
    CHECK(key(w, UiKey::Right).used);
    CHECK(w.ui.focus() == "test/panel/tabs/two");
    CHECK(w.ui.response("test/panel/tabs/two").focusGained);
    CHECK(w.ui.response("test/panel/tabs/one").focusLost);
    key(w, UiKey::Right);
    key(w, UiKey::Right);
    CHECK(w.ui.focus() == "test/panel/tabs/one");  // round
    key(w, UiKey::Left);
    CHECK(w.ui.focus() == "test/panel/tabs/three");
    key(w, UiKey::Home);
    CHECK(w.ui.focus() == "test/panel/tabs/one");
    key(w, UiKey::End);
    CHECK(w.ui.focus() == "test/panel/tabs/three");
    CHECK_FALSE(key(w, UiKey::Up).used);  // not its direction
    w.build(panel);
    CHECK(tab_order(w, panel, 1) == std::vector<std::string>{"panel/b"});
    CHECK(tab_order(w, panel, 1, mods::kShift) == std::vector<std::string>{"panel/tabs/three"});
}

TEST_CASE("toolui keyboard: Enter and Space press, once however long they are held") {
    Window w;
    Panel panel;
    w.build(panel);
    w.ui.set_focus("test/panel/a");
    w.build(panel);
    CHECK(key(w, UiKey::Enter).used);
    CHECK(key(w, UiKey::Space).used);
    CHECK(w.ui.feed(InputEvent::key_down(UiKey::Space, 0, 0, true)).used);
    CHECK(w.ui.response("test/panel/a").clicks == 2);
}

TEST_CASE("toolui keyboard: a dialog keeps the keyboard and gives it back") {
    Window w;
    Panel panel;
    w.build(panel);
    w.ui.set_focus("test/panel/b");
    w.build(panel);
    panel.dialog = true;
    w.build(panel);
    CHECK(w.ui.focus() == "test/dialog/yes");  // the selected one
    CHECK(tab_order(w, panel, 3) == std::vector<std::string>{"dialog/no", "dialog/yes", "dialog/no"});
    CHECK_FALSE(w.ui.response("test/panel/a").focusGained);
    // A click outside goes nowhere.
    CHECK(w.ui.feed(InputEvent::down(50, 10)).used);
    w.ui.feed(InputEvent::up(50, 10));
    CHECK_FALSE(w.ui.response("test/panel/a").clicked());
    CHECK(w.ui.focus() == "test/dialog/no");

    CHECK(key(w, UiKey::Escape).used);
    CHECK(w.ui.response("test/dialog").dismissed);
    panel.dialog = false;
    w.build(panel);
    CHECK(w.ui.focus() == "test/panel/b");
    CHECK(w.at("panel/b").focused);
}

TEST_CASE("toolui keyboard: what goes away gives the focus back to where it was") {
    Window w;
    Panel panel;
    w.build(panel);
    w.ui.set_focus("test/panel/a");
    w.build(panel);
    w.ui.set_focus("test/panel/b");
    w.build(panel);
    panel.extra = false;
    w.build(panel);
    CHECK(w.ui.focus() == "test/panel/a");
}

TEST_CASE("toolui keyboard: Escape closes the top-most, one at a time") {
    Window w;
    Panel panel;
    panel.dialog = true;
    w.build(panel);
    panel.popupOverDialog = true;
    w.build(panel);
    REQUIRE(w.ui.errors().empty());
    key(w, UiKey::Escape);
    CHECK(w.ui.response("test/menu").dismissed);
    CHECK_FALSE(w.ui.response("test/dialog").dismissed);
    // What is drawn over the dialog can be used.
    CHECK(registry_press(w.ui, "test/menu/item"));
    panel.popupOverDialog = false;
    w.build(panel);
    key(w, UiKey::Escape);
    CHECK(w.ui.response("test/dialog").dismissed);
}

TEST_CASE("toolui keyboard: a text field in a group keeps the keys of its caret") {
    Window w;
    const auto declare = [](Ui& ui) {
        NodeDesc group;
        group.input.group = FocusGroup::Both;
        ui.open("group", group);
        ui.leaf("name", field());
        ui.leaf("next", button());
        ui.close();
    };
    w.build(declare);
    w.ui.set_focus("test/group/name");
    w.build(declare);
    for (const UiKey k : {UiKey::Left, UiKey::Right, UiKey::Home, UiKey::End}) CHECK(key(w, k).used);
    CHECK(w.ui.focus() == "test/group/name");
    CHECK(w.ui.response("test/group/name").input.size() == 4);
    CHECK(key(w, UiKey::Down).used);
    CHECK(w.ui.focus() == "test/group/next");
}

TEST_CASE("toolui shortcuts: data, the platform's modifier, scopes and what a field keeps") {
    CHECK(parse_shortcut("Mod+Shift+Z"));
    CHECK(parse_shortcut("ctrl+alt+delete"));
    CHECK(parse_shortcut("F2"));
    CHECK_FALSE(parse_shortcut("Mod+"));
    CHECK_FALSE(parse_shortcut("Hyper+A"));
    CHECK_FALSE(parse_shortcut(""));
    const Shortcut redo = parse_shortcut("Mod+Shift+Z").value();
    CHECK(shortcut_label(redo, true) == "Shift+Cmd+Z");
    CHECK(shortcut_label(redo, false) == "Ctrl+Shift+Z");
    CHECK(redo.matches(UiKey::Z, mods::kSuper | mods::kShift, true));
    CHECK_FALSE(redo.matches(UiKey::Z, mods::kCtrl | mods::kShift, true));
    CHECK(redo.matches(UiKey::Z, mods::kCtrl | mods::kShift, false));
    CHECK_FALSE(redo.matches(UiKey::Z, mods::kCtrl, false));
    for (int k = 1; k < int(UiKey::Count); ++k) CHECK(ui_key_from_name(ui_key_name(UiKey(k))) == UiKey(k));

    Window w;
    InputSettings settings;
    settings.mac = false;
    w.ui.set_input_settings(settings);
    const auto declare = [](Ui& ui) {
        const auto with = [&](const char* id, const char* shortcut) {
            NodeDesc d = button();
            d.input.shortcut = parse_shortcut(shortcut).value();
            ui.leaf(id, d);
        };
        with("save", "Mod+S");
        with("all", "Mod+A");
        with("frame", "F");
        NodeDesc list;
        list.input.shortcutScope = true;
        ui.open("list", list);
        ui.leaf("row", button());
        with("remove", "Delete");
        ui.close();
        ui.leaf("name", field());
        NodeDesc off = button();
        off.enabled = false;
        off.input.shortcut = parse_shortcut("Mod+D").value();
        ui.leaf("off", off);
    };
    w.build(declare);
    CHECK(key(w, UiKey::S, mods::kCtrl).used);
    CHECK(w.ui.response("test/save").clicks == 1);
    CHECK_FALSE(key(w, UiKey::S, mods::kSuper).used);
    CHECK(key(w, UiKey::F).used);
    CHECK_FALSE(key(w, UiKey::D, mods::kCtrl).used);
    CHECK_FALSE(key(w, UiKey::Delete).used);  // the list has not the keyboard
    w.ui.set_focus("test/list/row");
    w.build(declare);
    CHECK(key(w, UiKey::Delete).used);
    CHECK(w.ui.response("test/list/remove").clicks == 1);

    w.ui.set_focus("test/name");
    w.build(declare);
    CHECK(key(w, UiKey::F).used);  // a letter is typed, not a shortcut
    CHECK(key(w, UiKey::A, mods::kCtrl).used);
    CHECK(key(w, UiKey::S, mods::kCtrl).used);  // saving is not editing
    CHECK(w.ui.response("test/save").clicks == 1);
    CHECK(w.ui.response("test/all").clicks == 0);
    CHECK(w.ui.response("test/frame").clicks == 0);
    CHECK(w.ui.response("test/name").input.size() == 2);
}

TEST_CASE("toolui keyboard: the menu key and Shift+F10 ask for the menu; a slider keeps its arrows") {
    Window w;
    const auto declare = [](Ui& ui) {
        NodeDesc group;
        group.input.group = FocusGroup::Both;
        ui.open("group", group);
        NodeDesc slider = box(100, 20);
        slider.input.focus = slider.input.arrows = slider.input.context = true;
        ui.leaf("slider", slider);
        ui.leaf("next", button());
        ui.close();
    };
    w.build(declare);
    w.ui.set_focus("test/group/slider");
    w.build(declare);
    CHECK(key(w, UiKey::Right).used);
    CHECK(w.ui.focus() == "test/group/slider");
    CHECK(w.ui.response("test/group/slider").input.size() == 1);
    CHECK(key(w, UiKey::Menu).used);
    CHECK(key(w, UiKey::F10, mods::kShift).used);
    CHECK(w.ui.response("test/group/slider").context);
}
