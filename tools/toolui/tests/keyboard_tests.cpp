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
            ui.set_initial_focus(ui.child_id("yes"));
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

TEST_CASE("toolui keyboard: with nothing focused after a press, Tab goes on from what was pressed") {
    Window w;
    const auto build = [](Ui& ui) {
        ui.leaf("first", button());
        NodeDesc label;
        label.layout.height = 20;
        label.layout.width = 100;
        ui.leaf("label", label);  // takes a press, not the keyboard
        ui.leaf("after", button());
        ui.leaf("last", button());
    };
    w.build(build);
    click(w, "label");
    w.build(build);
    REQUIRE(w.ui.focus().empty());
    key(w, UiKey::Tab);
    CHECK(w.ui.focus() == "test/after");
    w.build(build);
    click(w, "label");
    w.build(build);
    REQUIRE(w.ui.focus().empty());
    key(w, UiKey::Tab, mods::kShift);
    CHECK(w.ui.focus() == "test/first");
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
    CHECK(w.ui.focus() == "test/dialog/yes");  // the one the dialog marks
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

TEST_CASE("toolui keyboard: a dialog with nothing to focus holds back the node behind it") {
    Window w;
    bool dialog = false;
    const auto declare = [&](Ui& ui) {
        ui.leaf("name", field());
        NodeDesc game = box(100, 100);
        game.input.foreign = true;
        ui.leaf("game", game);
        if (dialog) {
            NodeDesc d = box(200, 40);
            d.overlay = Overlay{};
            d.overlay->side = Side::Center;
            d.input.modal = true;
            ui.open("dialog", d);
            ui.close();
        }
    };
    double time = 0.0;
    const auto frame = [&] { return w.ui.next_frame(time += 0.01, {w.width, w.height, w.scale}); };
    w.build(declare);
    click(w, "name");
    w.build(declare);
    w.ui.feed(InputEvent::composition("ni", 1));
    dialog = true;
    w.build(declare);
    CHECK(w.ui.composition().text.empty());
    REQUIRE(w.ui.response("test/name").input.size() == 1);
    CHECK(w.ui.response("test/name").input[0].kind == FieldInput::Kind::Commit);
    w.build(declare);
    w.build(declare);
    CHECK(w.ui.focus() == "test/name");  // kept, to go on once the dialog is gone
    CHECK_FALSE(w.ui.text_input().wanted);
    CHECK_FALSE(w.ui.feed(InputEvent::typed("x")).used);
    CHECK(w.ui.response("test/name").input.empty());
    CHECK(frame().wakeIn < 0);  // no caret to blink
    dialog = false;
    w.build(declare);
    CHECK(w.ui.text_input().wanted);

    click(w, "game", 1.0);
    w.build(declare);
    CHECK(w.ui.keyboard_owner() == "test/game");
    dialog = true;
    w.build(declare);
    CHECK(w.ui.keyboard_owner().empty());
    CHECK_FALSE(key(w, UiKey::W).host);
    dialog = false;
    w.build(declare);
    CHECK(w.ui.keyboard_owner() == "test/game");
}

TEST_CASE("toolui keyboard: a build that gives the focus to a container gives it to its first control") {
    Window w;
    std::string to;
    const auto declare = [&](Ui& ui) {
        ui.leaf("before", button());
        ui.column("group", {});
        ui.leaf("title", box(40, 20));
        NodeDesc off = button();
        off.enabled = false;
        ui.leaf("off", off);
        ui.leaf("on", button());
        ui.close();
        ui.column("empty", {});
        ui.leaf("title", box(40, 20));
        ui.close();
        ui.leaf("after", button());
        if (!to.empty()) ui.set_focus(to);
        to.clear();
    };
    w.build(declare);
    w.ui.set_focus("test/before");
    to = "test/group";
    w.build(declare);
    CHECK(w.ui.focus() == "test/group/on");
    // nothing inside takes keys: what follows it does not get them either
    to = "test/empty";
    w.build(declare);
    CHECK(w.ui.focus() != "test/after");
}

TEST_CASE("toolui keyboard: set_focus behind a dialog is ignored and the window comes to rest") {
    Window w;
    bool dialog = true;
    std::string ask = "test/name";
    const auto declare = [&](Ui& ui) {
        ui.set_focus(ask);
        ui.leaf("name", field());
        if (dialog) {
            NodeDesc d;
            d.overlay = Overlay{};
            d.overlay->side = Side::Center;
            d.input.modal = true;
            ui.open("dialog", d);
            ui.leaf("ok", button());
            ui.close();
        }
    };
    const auto rests = [&] {
        for (int i = 0; i < 3; ++i) w.build(declare);
        return !w.ui.next_frame(0.0, {w.width, w.height, w.scale}).build;
    };
    for (const char* id : {"test/name", "", "test/nothing"}) {
        ask = id;
        CAPTURE(ask);
        CHECK(rests());
        CHECK(w.ui.focus() == "test/dialog/ok");
    }
    w.ui.set_focus("test/name");  // nor between two builds
    CHECK(w.ui.focus() == "test/dialog/ok");
    CHECK_FALSE(w.ui.response("test/name").focusGained);
    dialog = false;
    ask = "test/name";
    CHECK(rests());
    CHECK(w.ui.focus() == "test/name");
    CHECK(w.at("name").focused);
}

TEST_CASE("toolui keyboard: Escape closes a popup over a foreign owner before the owner gets one") {
    Window w;
    bool popup = false;
    const auto declare = [&](Ui& ui) {
        NodeDesc game = box(200, 100);
        game.input.foreign = true;
        ui.leaf("game", game);
        if (popup) {
            NodeDesc d = box(100, 40);
            d.overlay = Overlay{};
            d.overlay->rect = Rect{300, 300, 0, 0};
            d.input.dismiss = Dismiss::Outside;
            ui.open("popup", d);
            ui.close();
        }
    };
    w.build(declare);
    click(w, "game");
    popup = true;
    w.build(declare);
    InputResult r = key(w, UiKey::Escape);
    CHECK(r.used);
    CHECK_FALSE(r.host);
    CHECK(w.ui.response("test/popup").dismissed);
    popup = false;
    w.build(declare);
    // Held down: its repeats and its release are not the owner's either.
    r = w.ui.feed(InputEvent::key_down(UiKey::Escape, 0, 0.0, true));
    CHECK(r.used);
    CHECK_FALSE(r.host);
    r = w.ui.feed(InputEvent::key_up(UiKey::Escape));
    CHECK(r.used);
    CHECK_FALSE(r.host);
    CHECK(key(w, UiKey::Escape).host);
    CHECK(w.ui.feed(InputEvent::key_up(UiKey::Escape)).host);

    // An Escape the owner had stays its own when a popup opens under the held key.
    CHECK(key(w, UiKey::Escape).host);
    popup = true;
    w.build(declare);
    CHECK(w.ui.feed(InputEvent::key_down(UiKey::Escape, 0, 0.0, true)).host);
    CHECK_FALSE(w.ui.response("test/popup").dismissed);
    CHECK(w.ui.feed(InputEvent::key_up(UiKey::Escape)).host);

    // A release that never came does not take a later one: neither after the window lost the focus nor with Shift held.
    for (const bool window : {true, false}) {
        CAPTURE(window);
        popup = true;
        w.build(declare);
        CHECK_FALSE(key(w, UiKey::Escape).host);
        popup = false;
        w.build(declare);
        if (window) {
            w.ui.feed(InputEvent::window_focus(false));
            w.ui.feed(InputEvent::window_focus(true));
        } else {
            CHECK(key(w, UiKey::Escape, mods::kShift).host);
        }
        CHECK(w.ui.feed(InputEvent::key_up(UiKey::Escape)).host);
    }

    // What the owner is inside of is not over it.
    Window inside;
    const auto dialog = [](Ui& ui) {
        NodeDesc d = box(300, 200);
        d.overlay = Overlay{};
        d.overlay->side = Side::Center;
        d.input.dismiss = Dismiss::Escape;
        ui.open("dialog", d);
        NodeDesc game = box(200, 100);
        game.input.foreign = true;
        ui.leaf("game", game);
        ui.close();
    };
    inside.build(dialog);
    click(inside, "dialog/game");
    CHECK(key(inside, UiKey::Escape).host);
}

TEST_CASE("toolui keyboard: a node that was turned off gets no keys") {
    Window w;
    bool on = true;
    const auto declare = [&](Ui& ui) {
        NodeDesc d = field();
        d.enabled = on;
        ui.leaf("name", d);
    };
    w.build(declare);
    click(w, "name");
    on = false;
    w.build(declare);
    CHECK(w.ui.focus() == "test/name");
    for (const UiKey k : {UiKey::Escape, UiKey::Left, UiKey::A, UiKey::Delete}) CHECK_FALSE(key(w, k).used);
    CHECK(w.ui.response("test/name").input.empty());
}

TEST_CASE("toolui keyboard: Escape and Enter reach a node that confirms from its panel and from under the pointer") {
    Window w;
    bool confirms = true, popup = false;
    const auto declare = [&](Ui& ui) {
        NodeDesc panel;
        panel.input.shortcutScope = true;
        ui.open("panel", panel);
        ui.leaf("tool", button());
        NodeDesc canvas = box(200, 100);
        canvas.role = Role::Canvas;
        canvas.input.focus = canvas.input.click = true;
        canvas.input.confirms = confirms;
        ui.leaf("canvas", canvas);
        ui.leaf("name", field());
        if (popup) {
            NodeDesc d = box(100, 40);
            d.overlay = Overlay{};
            d.overlay->rect = Rect{300, 300, 0, 0};
            d.input.dismiss = Dismiss::Escape;
            ui.open("popup", d);
            ui.leaf("item", button());
            ui.close();
        }
        ui.close();
        ui.leaf("outside", button());
    };
    w.build(declare);
    const auto got = [&] { return w.ui.response("test/panel/canvas").input.size(); };
    const auto pressed = [&](const char* id) { return w.ui.response(id).clicks; };
    const auto away = [&] { w.ui.feed(InputEvent::move(700, 500)); };

    // the keyboard on a button of the panel, got with the mouse: both keys are the canvas's
    click(w, "panel/tool");
    away();
    w.build(declare);
    CHECK(key(w, UiKey::Enter).used);
    CHECK(key(w, UiKey::Escape).used);
    CHECK(key(w, UiKey::Enter, mods::kShift).used);
    CHECK(got() == 3);
    CHECK(pressed("test/panel/tool") == 0);
    w.build(declare);

    // the same in a window whose presses take no keyboard: the last press says which panel it is
    InputSettings settings = w.ui.input_settings();
    settings.pressTakesKeyboard = false;
    w.ui.set_input_settings(settings);
    click(w, "panel/tool");
    away();
    w.build(declare);
    REQUIRE(w.ui.focus().empty());
    CHECK(key(w, UiKey::Enter).used);
    CHECK(got() == 1);
    w.build(declare);
    click(w, "outside");
    away();
    w.build(declare);
    key(w, UiKey::Escape);
    CHECK(got() == 0);
    w.build(declare);
    settings.pressTakesKeyboard = true;
    w.ui.set_input_settings(settings);
    click(w, "panel/tool");
    away();
    w.build(declare);

    // walked to with the keyboard, the button is pressed by Enter; Escape is still the canvas's
    key(w, UiKey::Tab, mods::kShift);
    key(w, UiKey::Tab);
    w.build(declare);
    REQUIRE(w.ui.focus() == "test/panel/tool");
    key(w, UiKey::Enter);
    key(w, UiKey::Escape);
    CHECK(pressed("test/panel/tool") == 1);
    CHECK(got() == 1);
    w.build(declare);

    // outside the panel: only with the pointer over the canvas
    click(w, "outside");
    away();
    w.build(declare);
    key(w, UiKey::Escape);
    CHECK(got() == 0);
    w.build(declare);
    const Vec2 over = middle(w, "panel/canvas");
    w.ui.feed(InputEvent::move(over.x, over.y));
    w.build(declare);
    CHECK(key(w, UiKey::Escape).used);
    CHECK(key(w, UiKey::Enter).used);
    CHECK(got() == 2);
    CHECK(pressed("test/outside") == 0);
    w.build(declare);

    // a text being typed keeps them, wherever the pointer is
    click(w, "panel/name");
    w.ui.feed(InputEvent::move(over.x, over.y));
    w.build(declare);
    key(w, UiKey::Escape);
    key(w, UiKey::Enter);
    CHECK(got() == 0);
    w.build(declare);

    // a popup is closed first
    click(w, "panel/tool");
    away();
    popup = true;
    w.build(declare);
    key(w, UiKey::Escape);
    CHECK(w.ui.response("test/panel/popup").dismissed);
    CHECK(got() == 0);

    // nothing to confirm: the keys are as before
    popup = false;
    confirms = false;
    w.build(declare);
    click(w, "panel/tool");
    w.build(declare);
    key(w, UiKey::Enter);
    key(w, UiKey::Escape);
    CHECK(pressed("test/panel/tool") == 1);
    CHECK(got() == 0);
}

TEST_CASE("toolui keyboard: a press anywhere in a panel that keeps the keyboard gives the keys to its canvas") {
    Window w;
    InputSettings settings = w.ui.input_settings();
    settings.pressTakesKeyboard = false;  // as the editor's shell sets it
    w.ui.set_input_settings(settings);
    bool keeps = true, own = false;
    const auto declare = [&](Ui& ui) {
        ui.leaf("outside", button());
        NodeDesc panel;
        panel.input.keepsKeyboard = keeps;
        panel.input.focus = own;
        ui.open("panel", panel);
        ui.leaf("tool", button());
        ui.leaf("name", field());
        NodeDesc canvas = box(200, 100);
        canvas.role = Role::Canvas;
        canvas.input.focus = canvas.input.pan = canvas.input.presses = true;
        ui.leaf("canvas", canvas);
        ui.close();
    };
    w.build(declare);
    double time = 0;
    const auto press = [&](const char* id) {
        click(w, id, time += 1.0);
        w.build(declare);
        return std::string(w.ui.focus());
    };
    CHECK(press("panel/tool") == "test/panel/canvas");
    CHECK(press("panel/name") == "test/panel/name");  // a text field still takes them
    CHECK(press("panel/tool") == "test/panel/canvas");
    CHECK(press("outside") == "");  // a press outside the panel takes them away from it
    w.ui.set_focus("");
    CHECK(press("panel/canvas") == "test/panel/canvas");
    own = true;  // a panel that can have the keyboard itself: its canvas keeps it, any other press is the panel's
    w.build(declare);
    CHECK(press("panel/tool") == "test/panel/canvas");
    w.ui.set_focus("");
    CHECK(press("panel/tool") == "test/panel");
    keeps = own = false;
    w.build(declare);
    w.ui.set_focus("");
    CHECK(press("panel/tool") == "");
}
