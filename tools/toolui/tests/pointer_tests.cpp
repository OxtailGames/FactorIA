// The pointer: hover, press, capture, double click, drag, wheel, touch, what closes on a press outside and the
// rectangles of other owners.
#include <string>
#include <vector>

#include "input_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

void two_buttons(Ui& ui) {
    ui.column("panel");
    ui.leaf("save", button());
    ui.leaf("load", button());
    ui.close();
}

}  // namespace

TEST_CASE("toolui pointer: a click is a press and a release on the same node, and the hover is one node") {
    Window w;
    w.build(two_buttons);
    w.ui.feed(InputEvent::move(10, 10));
    CHECK(w.ui.hot() == "test/panel/save");
    w.build(two_buttons);
    CHECK(w.at("panel/save").hot);
    CHECK_FALSE(w.at("panel/load").hot);

    CHECK(w.ui.feed(InputEvent::down(10, 10)).used);
    CHECK(w.ui.pressed() == "test/panel/save");
    CHECK(w.ui.focus() == "test/panel/save");
    CHECK_FALSE(w.ui.focus_visible());  // the pointer shows no ring
    CHECK(w.ui.feed(InputEvent::up(10, 10)).used);
    CHECK(w.ui.pressed().empty());
    int clicks = 0;
    w.build([&](Ui& ui) {
        ui.column("panel");
        clicks = ui.response(ui.child_id("save")).clicks;
        ui.leaf("save", button());
        ui.leaf("load", button());
        ui.close();
    });
    CHECK(clicks == 1);
    w.build([&](Ui& ui) {
        two_buttons(ui);
        clicks = ui.response("test/panel/save").clicks;
    });
    CHECK(clicks == 0);  // read by one build only

    // Held, the pointer is nobody else's; let go outside, it is no click.
    w.ui.feed(InputEvent::down(10, 10));
    w.ui.feed(InputEvent::move(10, 30));
    CHECK(w.ui.hot().empty());
    CHECK(w.ui.pressed() == "test/panel/save");
    w.ui.feed(InputEvent::up(10, 30));
    CHECK(w.ui.response("test/panel/save").clicks == 0);
    CHECK(w.ui.response("test/panel/load").clicks == 0);
    CHECK(w.ui.hot() == "test/panel/load");

    CHECK(w.ui.feed(InputEvent::leave()).used == false);
    CHECK(w.ui.hot().empty());
    // The window itself is nothing: what lands on it is left to who is below.
    CHECK_FALSE(w.ui.feed(InputEvent::down(700, 500)).used);
    CHECK_FALSE(w.ui.feed(InputEvent::up(700, 500)).used);
}

TEST_CASE("toolui pointer: a disabled node is hot, to say why, and does nothing") {
    Window w;
    const auto declare = [](Ui& ui) {
        NodeDesc d = button();
        d.enabled = false;
        d.reason = literal_text("Nothing is selected.");
        ui.leaf("save", d);
    };
    w.build(declare);
    click(w, "save");
    CHECK(w.ui.hot() == "test/save");
    CHECK(w.ui.focus().empty());
    CHECK(w.ui.response("test/save").clicks == 0);
}

TEST_CASE("toolui pointer: a second press soon and near is a double click") {
    Window w;
    w.build(two_buttons);
    click(w, "panel/save", 1.0);
    CHECK_FALSE(w.ui.response("test/panel/save").doubleClicked);
    w.ui.feed(InputEvent::down(50, 10, 1.3));
    CHECK(w.ui.response("test/panel/save").doubleClicked);
    w.ui.feed(InputEvent::up(50, 10, 1.3));
    CHECK(w.ui.response("test/panel/save").clicks == 2);
    w.build(two_buttons);
    // The third is the first of another pair, and a late or a far one is no pair.
    click(w, "panel/save", 1.4);
    CHECK_FALSE(w.ui.response("test/panel/save").doubleClicked);
    w.build(two_buttons);
    click(w, "panel/save", 3.0);
    CHECK_FALSE(w.ui.response("test/panel/save").doubleClicked);
    w.ui.feed(InputEvent::down(5, 10, 3.1));
    CHECK_FALSE(w.ui.response("test/panel/save").doubleClicked);
}

TEST_CASE("toolui pointer: a press that moves past the threshold drags, in logical units") {
    Window w;
    w.scale = 2.0f;
    const auto declare = [](Ui& ui) {
        NodeDesc d = button();
        d.input.drag = true;
        ui.leaf("handle", d);
        ui.leaf("other", button());
    };
    w.build(declare);
    w.ui.feed(InputEvent::down(20, 10));
    w.ui.feed(InputEvent::move(26, 10));  // 3 logical units: not yet
    CHECK_FALSE(w.ui.response("test/handle").dragging);
    w.ui.feed(InputEvent::move(60, 10));
    w.ui.feed(InputEvent::move(60, 70));  // over the other button: the handle keeps the pointer
    Response r = w.ui.response("test/handle");
    CHECK(r.dragStarted);
    CHECK(r.dragging);
    CHECK(r.dragTotal.x == 20.0f);
    CHECK(r.dragTotal.y == 30.0f);
    CHECK(r.dragDelta.x == 20.0f);
    CHECK(r.dragDelta.y == 30.0f);
    CHECK(w.ui.hot().empty());
    w.build(declare);
    w.ui.feed(InputEvent::up(60, 70));
    r = w.ui.response("test/handle");
    CHECK(r.dragEnded);
    CHECK_FALSE(r.dragging);
    CHECK_FALSE(r.clicked());
    w.build(declare);

    // Escape gives the drag up, and the release after it does nothing.
    w.ui.feed(InputEvent::down(20, 10));
    w.ui.feed(InputEvent::move(80, 10));
    CHECK(key(w, UiKey::Escape).used);
    CHECK(w.ui.response("test/handle").dragCancelled);
    CHECK(w.ui.feed(InputEvent::up(20, 10)).used);
    CHECK_FALSE(w.ui.response("test/handle").clicked());
    CHECK_FALSE(w.ui.response("test/handle").dragEnded);
}

TEST_CASE("toolui pointer: the secondary button asks for the menu, the middle one closes a tab") {
    Window w;
    w.ui.set_input_settings([] {
        InputSettings s;
        s.mac = true;
        return s;
    }());
    const auto declare = [](Ui& ui) {
        NodeDesc row = box(200, 60);
        row.input.context = true;
        ui.open("row", row);
        ui.leaf("tab", button());
        ui.close();
    };
    w.build(declare);
    w.ui.feed(InputEvent::down(10, 10, 0, PointerButton::Secondary));
    w.ui.feed(InputEvent::up(10, 10, 0, PointerButton::Secondary));
    CHECK(w.ui.response("test/row").context);  // the nearest one that has a menu
    CHECK_FALSE(w.ui.response("test/row/tab").clicked());
    w.build(declare);
    w.ui.feed(InputEvent::down(10, 10, 1, PointerButton::Primary, mods::kCtrl));
    w.ui.feed(InputEvent::up(10, 10, 1, PointerButton::Primary, mods::kCtrl));
    CHECK(w.ui.response("test/row").context);
    CHECK_FALSE(w.ui.response("test/row/tab").clicked());
    w.build(declare);
    w.ui.feed(InputEvent::down(10, 10, 2, PointerButton::Middle));
    w.ui.feed(InputEvent::up(10, 10, 2, PointerButton::Middle));
    CHECK(w.ui.response("test/row/tab").middle);
    CHECK_FALSE(w.ui.response("test/row/tab").clicked());
}

namespace {

// A list inside a page, both longer than their room.
void nested_scroll(Ui& ui) {
    ui.scroll("page", sized(200, 100));
    ui.scroll("list", sized(200, 60));
    for (int i = 0; i < 5; ++i) ui.leaf("row" + std::to_string(i), button(100, 20));
    ui.close();
    ui.leaf("after", button(100, 100));
    ui.close();
}

}  // namespace

TEST_CASE("toolui pointer: a node that takes the secondary button gets its presses and drags, and no menu") {
    Window w;
    const auto paint = [](Ui& ui) {
        ui.column("panel");
        NodeDesc d = button();
        d.input.drag = d.input.presses = d.input.context = d.input.secondary = true;
        ui.leaf("paint", d);
        ui.close();
    };
    w.build(paint);
    w.ui.feed(InputEvent::down(10, 10, 0.0, PointerButton::Secondary));
    Response r = w.ui.response("test/panel/paint");
    CHECK_FALSE(r.context);
    REQUIRE(r.input.size() == 1);
    CHECK(r.input[0].kind == FieldInput::Kind::Press);
    CHECK(r.input[0].secondary);
    w.build(paint);
    w.ui.feed(InputEvent::move(60, 12));
    r = w.ui.response("test/panel/paint");
    CHECK(r.dragStarted);
    CHECK(r.secondaryDrag);
    w.build(paint);
    w.ui.feed(InputEvent::up(60, 12, 0.0, PointerButton::Secondary));
    CHECK(w.ui.response("test/panel/paint").clicks == 0);
    // the main button says it is not the secondary one
    w.build(paint);
    w.ui.feed(InputEvent::down(10, 10, 2.0));
    r = w.ui.response("test/panel/paint");
    REQUIRE(!r.input.empty());
    CHECK_FALSE(r.input[0].secondary);
    w.build(paint);
    w.ui.feed(InputEvent::move(60, 12, 2.1));
    r = w.ui.response("test/panel/paint");
    CHECK(r.dragStarted);
    CHECK_FALSE(r.secondaryDrag);
}

TEST_CASE("toolui wheel: the innermost area that can move takes it, then the one around") {
    Window w;
    w.build(nested_scroll);
    CHECK(w.ui.feed(InputEvent::wheel(10, 10, 0, 0.5f)).used);  // half a notch: 20 units
    CHECK(w.ui.scroll_offset("test/page/list").y == 20.0f);
    CHECK(w.ui.scroll_offset("test/page").y == 0.0f);
    w.build(nested_scroll);
    CHECK(w.at("page/list/row0").rect.y == -20.0f);
    w.ui.feed(InputEvent::wheel(10, 10, 0, 100, true));      // a trackpad: units as they are
    CHECK(w.ui.scroll_offset("test/page/list").y == 40.0f);  // its end
    CHECK(w.ui.scroll_offset("test/page").y == 0.0f);        // this gesture stops there
    w.ui.feed(InputEvent::wheel(10, 10, 0, 7.25f, true));
    CHECK(w.ui.scroll_offset("test/page").y == 7.25f);
    w.ui.feed(InputEvent::wheel(10, 10, 0, 7.25f, true));
    CHECK(w.ui.scroll_offset("test/page").y == 14.5f);  // fractions add up
    w.ui.feed(InputEvent::wheel(10, 10, 0, -1000, true));
    CHECK(w.ui.scroll_offset("test/page/list").y == 0.0f);
}

TEST_CASE("toolui wheel: a node that takes the wheel keeps it") {
    Window w;
    const auto declare = [](Ui& ui) {
        ui.scroll("page", sized(200, 100));
        NodeDesc canvas = box(200, 80);
        canvas.input.wheel = true;
        ui.leaf("canvas", canvas);
        ui.leaf("after", box(100, 100));
        ui.close();
    };
    w.build(declare);
    w.ui.feed(InputEvent::wheel(10, 10, 0, 1));
    w.ui.feed(InputEvent::wheel(10, 10, 0, 2));
    CHECK(w.ui.response("test/page/canvas").wheel.y == 3.0f);
    CHECK(w.ui.scroll_offset("test/page").y == 0.0f);
    w.ui.feed(InputEvent::wheel(10, 90, 2, 0, false, 0, mods::kShift));  // nowhere to go sideways
    CHECK(w.ui.scroll_offset("test/page").y == 0.0f);
}

TEST_CASE("toolui touch: a finger that moves pans the area and presses nothing") {
    Window w;
    w.build(nested_scroll);
    InputEvent e = InputEvent::down(10, 50);
    e.touch = true;
    w.ui.feed(e);
    CHECK(w.ui.pressed() == "test/page/list/row2");
    w.build(nested_scroll);  // reads that the row got the keyboard
    e = InputEvent::move(10, 20);
    e.touch = true;
    w.ui.feed(e);
    CHECK(w.ui.pressed().empty());
    CHECK(w.ui.scroll_offset("test/page/list").y == 30.0f);
    // Nothing is hovered while the finger pans, so a move is one build and not two.
    w.build(nested_scroll);
    CHECK(w.ui.hot().empty());
    CHECK_FALSE(w.ui.next_frame(0.0, {w.width, w.height, w.scale}).build);
    e = InputEvent::up(10, 20);
    e.touch = true;
    w.ui.feed(e);
    CHECK_FALSE(w.ui.response("test/page/list/row2").clicked());
    CHECK(w.ui.hot().empty());  // no hover once the finger is up

    // A tap presses.
    w.build(nested_scroll);
    e = InputEvent::down(10, 25);
    e.touch = true;
    w.ui.feed(e);
    e.type = EventType::PointerUp;
    w.ui.feed(e);
    CHECK(w.ui.response("test/page/list/row2").clicks == 1);

    // Taken away by the system: nothing happens.
    w.build(nested_scroll);
    w.ui.feed(InputEvent::down(10, 25));
    InputEvent cancel;
    cancel.type = EventType::PointerCancel;
    w.ui.feed(cancel);
    CHECK(w.ui.pressed().empty());
    w.ui.feed(InputEvent::up(10, 25));
    CHECK_FALSE(w.ui.response("test/page/list/row2").clicked());
}

namespace {

struct Popups {
    bool menu = true;
    bool swallow = true;
    void operator()(Ui& ui) const {
        ui.column("panel");
        ui.leaf("open", button());
        ui.leaf("other", button());
        if (menu) {
            NodeDesc d = box(100, 40);
            d.overlay = Overlay{};
            d.overlay->anchor = "panel/other";
            d.input.dismiss = swallow ? Dismiss::Swallow : Dismiss::Outside;
            ui.open("menu", d);
            ui.leaf("copy", button(100, 20));
            ui.close();
        }
        ui.close();
    }
};

}  // namespace

TEST_CASE("toolui overlay: it covers what is below, and a press outside closes it") {
    Window w;
    Popups popups;
    w.build(popups);
    REQUIRE(w.ui.errors().empty());
    CHECK_RECT(w.at("panel/menu").rect, 0, 40, 100, 40);
    // On the popup itself, not on one of its buttons: nothing happens below, and the opener is not pressed.
    CHECK(w.ui.feed(InputEvent::down(50, 70)).used);
    CHECK(w.ui.pressed().empty());
    w.ui.feed(InputEvent::up(50, 70));
    CHECK_FALSE(w.ui.response("test/panel/menu").dismissed);
    click(w, "panel/menu/copy");
    CHECK(w.ui.response("test/panel/menu/copy").clicks == 1);

    w.build(popups);
    w.ui.feed(InputEvent::down(50, 10));
    w.ui.feed(InputEvent::up(50, 10));
    CHECK(w.ui.response("test/panel/menu").dismissed);
    CHECK_FALSE(w.ui.response("test/panel/open").clicked());  // the menu used it up

    popups.swallow = false;
    w.build(popups);
    click(w, "panel/open");
    CHECK(w.ui.response("test/panel/menu").dismissed);
    CHECK(w.ui.response("test/panel/open").clicks == 1);
}

TEST_CASE("toolui overlay: a tooltip lets the pointer through") {
    Window w;
    const auto declare = [](Ui& ui) {
        ui.leaf("save", button());
        NodeDesc d = box(100, 20);
        d.overlay = Overlay{};
        d.overlay->rect = Rect{0, 0, 100, 0};
        d.input.passThrough = true;
        ui.open("tip", d);
        ui.leaf("text", box(100, 20));
        ui.close();
    };
    w.build(declare);
    click(w, "save");
    CHECK(w.ui.response("test/save").clicks == 1);
}

TEST_CASE("toolui hosts: a foreign rectangle that is off hands its host no pointer and no key") {
    Window w;
    bool on = true;
    const auto declare = [&](Ui& ui) {
        NodeDesc game = box(200, 100);
        game.input.foreign = true;
        game.enabled = on;
        game.reason = literal_text("The game is stopped.");
        ui.leaf("game", game);
    };
    w.build(declare);
    CHECK(w.ui.feed(InputEvent::down(50, 50)).host);
    CHECK(w.ui.feed(InputEvent::up(50, 50)).host);
    CHECK(key(w, UiKey::W).host);
    on = false;
    w.build(declare);
    CHECK(w.ui.keyboard_owner().empty());
    CHECK_FALSE(key(w, UiKey::W).host);
    CHECK(w.ui.feed(InputEvent::key_up(UiKey::W)).host);  // the release of a key it may have got
    CHECK_FALSE(w.ui.feed(InputEvent::typed("w")).host);
    CHECK_FALSE(w.ui.feed(InputEvent::move(60, 50)).host);
    CHECK_FALSE(w.ui.feed(InputEvent::down(60, 50)).host);
    CHECK_FALSE(w.ui.feed(InputEvent::up(60, 50)).host);
    CHECK_FALSE(w.ui.feed(InputEvent::wheel(60, 50, 0, 1)).host);
}

TEST_CASE("toolui touch: a finger held still asks for the context menu, one that moves or a mouse does not") {
    Window w;
    const auto declare = [](Ui& ui) {
        NodeDesc row = button(200, 40);
        row.input.context = true;
        ui.leaf("row", row);
    };
    const auto touch = [&](InputEvent e) {
        e.touch = true;
        return w.ui.feed(e);
    };
    const DrawSize size{w.width, w.height, w.scale};
    w.build(declare);
    const auto settle = [&] {  // the second build is the one after what the press did was read
        w.build(declare);
        w.build(declare);
    };
    touch(InputEvent::down(10, 10, 1.0));
    settle();
    const FrameNeed early = w.ui.next_frame(1.2, size);
    CHECK_FALSE(early.build);
    CHECK(early.wakeIn > 0.0);
    CHECK(early.wakeIn <= 0.31);
    CHECK_FALSE(w.ui.response("test/row").context);
    CHECK(w.ui.next_frame(1.6, size).build);
    CHECK(w.ui.response("test/row").context);
    settle();
    CHECK_FALSE(w.ui.next_frame(3.0, size).build);  // asked once, and nothing more is waited for
    CHECK_FALSE(w.ui.response("test/row").context);
    touch(InputEvent::up(10, 10, 3.0));
    CHECK(w.ui.response("test/row").clicks == 0);

    // Lifted late with no frame in between: the same.
    w.build(declare);
    touch(InputEvent::down(10, 10, 5.0));
    touch(InputEvent::up(10, 10, 6.0));
    CHECK(w.ui.response("test/row").context);
    CHECK(w.ui.response("test/row").clicks == 0);

    // Moved: no menu.
    w.build(declare);
    touch(InputEvent::down(10, 10, 8.0));
    touch(InputEvent::move(40, 10, 8.1));
    w.build(declare);
    w.ui.next_frame(10.0, size);
    CHECK_FALSE(w.ui.response("test/row").context);
    touch(InputEvent::up(40, 10, 10.0));

    // A mouse held down is no long press.
    w.build(declare);
    w.ui.feed(InputEvent::down(10, 10, 12.0));
    w.ui.next_frame(14.0, size);
    CHECK_FALSE(w.ui.response("test/row").context);
    w.ui.feed(InputEvent::up(10, 10, 14.0));
    CHECK(w.ui.response("test/row").clicks == 1);
}

TEST_CASE("toolui hosts: a foreign rectangle takes what happens in it, and there is one keyboard owner") {
    Window w;
    const auto declare = [](Ui& ui) {
        ui.row("split");
        ui.leaf("save", button(100, 100));
        NodeDesc game = box(200, 100);
        game.input.foreign = true;
        ui.leaf("game", game);
        ui.close();
    };
    w.build(declare);
    InputResult r = w.ui.feed(InputEvent::move(150, 50));
    CHECK(r.host);
    CHECK(r.owner == "test/split/game");
    CHECK(w.ui.keyboard_owner().empty());
    r = w.ui.feed(InputEvent::move(50, 50));
    CHECK_FALSE(r.host);
    CHECK(r.left == "test/split/game");

    r = w.ui.feed(InputEvent::down(150, 50));
    CHECK(r.host);
    CHECK(w.ui.keyboard_owner() == "test/split/game");
    // A drag that began in it stays its own outside.
    r = w.ui.feed(InputEvent::move(50, 50));
    CHECK(r.host);
    CHECK(r.owner == "test/split/game");
    r = w.ui.feed(InputEvent::up(50, 50));
    CHECK(r.host);
    CHECK_FALSE(w.ui.response("test/split/save").clicked());

    CHECK(key(w, UiKey::W).host);
    CHECK(w.ui.feed(InputEvent::key_up(UiKey::W)).host);
    CHECK(w.ui.feed(InputEvent::typed("w")).host);
    CHECK(key(w, UiKey::Tab).host);
    CHECK(w.ui.feed(InputEvent::wheel(150, 50, 0, 1)).host);

    // The other way round: a press on the interface takes the keyboard back.
    click(w, "split/save");
    CHECK(w.ui.keyboard_owner().empty());
    CHECK_FALSE(key(w, UiKey::W).host);
    // And the host gives it to its own when that one takes it by itself.
    w.ui.set_focus("test/split/game");
    w.build(declare);
    CHECK(w.ui.keyboard_owner() == "test/split/game");
}

TEST_CASE("toolui pointer: the moves and the release of a press answer as the press did") {
    Window w;
    bool menu = false, dialog = false;
    const auto declare = [&](Ui& ui) {
        ui.leaf("save", button());
        if (menu) {
            NodeDesc d = box(100, 40);
            d.overlay = Overlay{};
            d.overlay->rect = Rect{300, 300, 0, 0};
            d.input.dismiss = Dismiss::Swallow;
            ui.open("menu", d);
            ui.close();
        }
        if (dialog) {
            NodeDesc d = box(100, 40);
            d.overlay = Overlay{};
            d.overlay->rect = Rect{300, 300, 0, 0};
            d.input.modal = true;
            ui.open("dialog", d);
            ui.close();
        }
    };
    w.build(declare);
    // Begun on nothing: all of it is the host's, also over a widget.
    CHECK_FALSE(w.ui.feed(InputEvent::down(600, 500)).used);
    CHECK_FALSE(w.ui.feed(InputEvent::move(620, 500)).used);
    CHECK_FALSE(w.ui.feed(InputEvent::down(620, 500, 0.0, PointerButton::Secondary)).used);
    CHECK_FALSE(w.ui.feed(InputEvent::up(620, 500, 0.0, PointerButton::Secondary)).used);
    CHECK_FALSE(w.ui.feed(InputEvent::move(10, 10)).used);
    CHECK_FALSE(w.ui.feed(InputEvent::up(10, 10)).used);
    CHECK(w.ui.response("test/save").clicks == 0);

    // Used up closing a menu: the host gets none of it.
    menu = true;
    w.build(declare);
    CHECK(w.ui.feed(InputEvent::down(600, 500)).used);
    menu = false;
    w.build(declare);
    CHECK(w.ui.feed(InputEvent::move(620, 500)).used);
    CHECK(w.ui.feed(InputEvent::up(620, 500)).used);

    // A dialog that closes while the button is held.
    dialog = true;
    w.build(declare);
    CHECK(w.ui.feed(InputEvent::down(600, 500)).used);
    dialog = false;
    w.build(declare);
    CHECK(w.ui.feed(InputEvent::move(620, 500)).used);
    CHECK(w.ui.feed(InputEvent::up(620, 500)).used);

    // Taken away by the system: the same answer again.
    CHECK_FALSE(w.ui.feed(InputEvent::down(600, 500)).used);
    InputEvent cancel;
    cancel.type = EventType::PointerCancel;
    CHECK_FALSE(w.ui.feed(cancel).used);
}
