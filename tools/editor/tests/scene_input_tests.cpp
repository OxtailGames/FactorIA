// What the tools of the scene read of the pointer and the keyboard (scene_input.h): one test per rule.
#include <initializer_list>

#include "doctest.h"
#include "editor_internal.h"
#include "scene_input.h"
#include "sokol_app.h"

using namespace fa;
using namespace fa::editor;
using toolui::InputEvent;
using toolui::PointerButton;
using toolui::UiKey;
namespace mods = toolui::mods;

namespace {

void send(SceneInput& in, std::initializer_list<InputEvent> events, float scale = 1.0f) {
    for (const InputEvent& e : events) in.push(e, scale);
}

}  // namespace

TEST_CASE("scene input: positions are logical points, and a press with its release in one frame are two frames") {
    SceneInput in;
    send(in, {InputEvent::move(200, 100), InputEvent::down(200, 100), InputEvent::up(200, 100)}, 2.0f);
    in.next(0.016f);
    CHECK(in.mouse.x == 100.0f);
    CHECK(in.mouse.y == 50.0f);
    CHECK(in.left_clicked());
    CHECK(in.left_down());
    CHECK_FALSE(in.released[0]);
    CHECK(in.pending());
    in.next(0.016f);
    CHECK_FALSE(in.left_clicked());
    CHECK_FALSE(in.left_down());
    CHECK(in.released[0]);
    CHECK_FALSE(in.pending());
    in.next(0.016f);
    CHECK_FALSE(in.released[0]);
}

TEST_CASE("scene input: the pointer does not leave the place of a press before the press is seen") {
    SceneInput in;
    send(in, {InputEvent::move(10, 10), InputEvent::down(10, 10), InputEvent::move(90, 70)});
    in.next(0.016f);
    CHECK(in.left_clicked());
    CHECK(in.mouse.x == 10.0f);
    in.next(0.016f);
    CHECK(in.mouse.x == 90.0f);
    CHECK(in.delta.x == 80.0f);
    CHECK(in.delta.y == 60.0f);
    CHECK(in.left_down());
}

TEST_CASE("scene input: moves of one frame add up, and there is no travel from or to outside the window") {
    SceneInput in;
    send(in, {InputEvent::move(10, 10)});
    in.next(0.016f);
    CHECK(in.delta.x == 0.0f);  // it came from nowhere
    send(in, {InputEvent::move(14, 10), InputEvent::move(30, 40)});
    in.next(0.016f);
    CHECK(in.delta.x == 20.0f);
    CHECK(in.delta.y == 30.0f);
    in.next(0.016f);
    CHECK(in.delta.x == 0.0f);
    send(in, {InputEvent::move(-1.0e7f, -1.0e7f)});
    in.next(0.016f);
    CHECK(in.delta.x == 0.0f);
}

TEST_CASE("scene input: the wheel counts notches away from the user as positive, and adds up within a frame") {
    SceneInput in;
    send(in, {InputEvent::move(10, 10)});
    in.next(0.016f);
    send(in, {InputEvent::wheel(10, 10, 0, -1), InputEvent::wheel(10, 10, 2, -1)});
    in.next(0.016f);
    CHECK(in.wheel == 2.0f);
    CHECK(in.wheelH == -2.0f);
    in.next(0.016f);
    CHECK(in.wheel == 0.0f);
}

TEST_CASE("scene input: Cmd is the command modifier on macOS and Ctrl elsewhere") {
    for (const bool mac : {false, true}) {
        SceneInput in;
        in.mac = mac;
        send(in, {InputEvent::key_down(UiKey::D, mods::kSuper | mods::kShift)});
        in.next(0.016f);
        CHECK(in.ctrl == mac);
        CHECK(in.super == !mac);
        CHECK(in.shift);
        CHECK_FALSE(in.alt);
        send(in, {InputEvent::key_up(UiKey::D, 0), InputEvent::key_down(UiKey::D, mods::kCtrl | mods::kAlt)});
        in.next(0.016f);
        in.next(0.016f);
        CHECK(in.ctrl == !mac);
        CHECK(in.super == mac);
        CHECK(in.alt);
    }
}

TEST_CASE("scene input: a move, the wheel and a modifier on its own say which modifiers are held") {
    SceneInput in;
    in.mac = false;
    send(in, {InputEvent::move(10, 10, 0.0, mods::kCtrl)});
    in.next(0.016f);
    CHECK(in.ctrl);
    send(in, {InputEvent::wheel(10, 10, 0, 1, false, 0.0, mods::kShift)});
    in.next(0.016f);
    CHECK(in.shift);
    CHECK_FALSE(in.ctrl);
    send(in, {InputEvent::key_down(UiKey::None, mods::kAlt)});
    in.next(0.016f);
    CHECK(in.alt);
    CHECK_FALSE(in.shift);
}

TEST_CASE("scene input: a modifier pressed or released alone comes from the window's own event") {
    SceneInput in;
    sapp_event e{};
    e.type = SAPP_EVENTTYPE_KEY_DOWN;
    e.key_code = SAPP_KEYCODE_LEFT_SHIFT;
    e.modifiers = SAPP_MODIFIER_SHIFT;
    CHECK_FALSE(to_toolkit(e, 0.0));
    auto held = to_scene_tools(e, 0.0);
    REQUIRE(held);
    in.push(*held, 1.0f);
    in.next(0.016f);
    CHECK(in.shift);
    e.type = SAPP_EVENTTYPE_KEY_UP;
    e.modifiers = 0;
    held = to_scene_tools(e, 0.0);
    REQUIRE(held);
    in.push(*held, 1.0f);
    in.next(0.016f);
    CHECK_FALSE(in.shift);

    // Shift, F5 and Shift let go within one frame: the key is read with the modifier it was pressed with.
    const auto shift = [&](bool down) {
        e.type = down ? SAPP_EVENTTYPE_KEY_DOWN : SAPP_EVENTTYPE_KEY_UP;
        e.key_code = SAPP_KEYCODE_LEFT_SHIFT;
        e.modifiers = down ? std::uint32_t(SAPP_MODIFIER_SHIFT) : 0u;
        in.push(*to_scene_tools(e, 0.0), 1.0f);
    };
    shift(true);
    in.push(toolui::InputEvent::key_down(UiKey::F5, toolui::mods::kShift), 1.0f);
    shift(false);
    in.next(0.016f);
    CHECK(in.pressed(UiKey::F5));
    CHECK(in.shift);
    in.next(0.016f);
    CHECK_FALSE(in.pressed(UiKey::F5));
    CHECK_FALSE(in.shift);

    e.type = SAPP_EVENTTYPE_KEY_DOWN;
    e.key_code = SAPP_KEYCODE_MENU;
    held = to_toolkit(e, 0.0);
    REQUIRE(held);
    CHECK(held->key == UiKey::Menu);
    e.type = SAPP_EVENTTYPE_RESIZED;
    CHECK_FALSE(to_scene_tools(e, 0.0));
}

TEST_CASE("window events: the letter of a shortcut is not typed") {
    sapp_event e{};
    e.type = SAPP_EVENTTYPE_CHAR;
    e.char_code = 'v';
    const auto types = [&](std::uint32_t held) {
        e.modifiers = held;
        return to_toolkit(e, 0.0).has_value();
    };
    CHECK(types(0));
    CHECK(types(SAPP_MODIFIER_SHIFT));
    CHECK(types(SAPP_MODIFIER_ALT));                       // Option types letters on macOS
    CHECK(types(SAPP_MODIFIER_CTRL | SAPP_MODIFIER_ALT));  // AltGr
    CHECK_FALSE(types(SAPP_MODIFIER_SUPER));               // macOS sends the letter of Cmd+V
    CHECK_FALSE(types(SAPP_MODIFIER_SUPER | SAPP_MODIFIER_SHIFT));
    CHECK_FALSE(types(SAPP_MODIFIER_CTRL));  // X11 sends the letter of Ctrl+V
}

TEST_CASE("scene input: on macOS a click with Control held is the secondary one until it ends") {
    for (const bool mac : {true, false}) {
        CAPTURE(mac);
        SceneInput in;
        in.mac = mac;
        const std::size_t button = mac ? 1 : 0;
        send(in, {InputEvent::down(5, 5, 0.0, PointerButton::Primary, mods::kCtrl)});
        in.next(0.016f);
        CHECK(in.clicked[button]);
        CHECK_FALSE(in.clicked[1 - button]);
        // Control let go before the button: the release is of the button that was pressed.
        send(in, {InputEvent::move(9, 5), InputEvent::up(9, 5)});
        in.next(0.016f);
        CHECK(in.released[button]);
        CHECK_FALSE(in.released[1 - button]);
        CHECK_FALSE(in.down[button]);
        send(in, {InputEvent::down(9, 5)});
        in.next(0.016f);
        CHECK(in.clicked[0]);
        CHECK_FALSE(in.clicked[1]);
    }
}

TEST_CASE("scene input: a key is pressed once, repeats only when asked, and is seen even if it came and went") {
    SceneInput in;
    send(in, {InputEvent::key_down(UiKey::F), InputEvent::key_up(UiKey::F)});
    in.next(0.016f);
    CHECK(in.pressed(UiKey::F));
    CHECK(in.key_down(UiKey::F));
    in.next(0.016f);
    CHECK_FALSE(in.pressed(UiKey::F));
    CHECK_FALSE(in.key_down(UiKey::F));

    send(in, {InputEvent::key_down(UiKey::W)});
    in.next(0.016f);
    send(in, {InputEvent::key_down(UiKey::W, 0, 0.0, true)});
    in.next(0.016f);
    CHECK_FALSE(in.pressed(UiKey::W));
    CHECK(in.pressed(UiKey::W, true));
    CHECK(in.key_down(UiKey::W));
}

TEST_CASE("scene input: Escape, a lost window and a taken pointer give a drag up") {
    SceneInput in;
    send(in, {InputEvent::move(10, 10), InputEvent::down(10, 10)});
    in.next(0.016f);
    CHECK_FALSE(in.cancelled());
    send(in, {InputEvent::key_down(UiKey::Escape)});
    in.next(0.016f);
    CHECK(in.cancelled());
    CHECK_FALSE(in.abandoned);  // the button is still held: only the drag is over
    CHECK(in.left_down());

    send(in, {InputEvent::window_focus(false)});
    in.next(0.016f);
    CHECK(in.abandoned);
    CHECK(in.cancelled());
    CHECK_FALSE(in.left_down());
    CHECK_FALSE(in.released[0]);  // no release: what is dragged is not committed
    in.next(0.016f);
    CHECK_FALSE(in.abandoned);

    send(in, {InputEvent::down(10, 10)});
    in.next(0.016f);
    send(in, {InputEvent::cancel()});
    in.next(0.016f);
    CHECK(in.abandoned);
    CHECK_FALSE(in.left_down());
    // The release that may still arrive is of nothing held.
    send(in, {InputEvent::up(10, 10)});
    in.next(0.016f);
    CHECK_FALSE(in.released[0]);

    send(in, {InputEvent::window_focus(true)});
    CHECK_FALSE(in.pending());
}

TEST_CASE("scene input: a press of the frame it is given up in is seen first") {
    SceneInput in;
    send(in, {InputEvent::move(10, 10), InputEvent::down(10, 10)});
    in.abandon();
    in.next(0.016f);
    CHECK(in.left_clicked());
    CHECK_FALSE(in.abandoned);
    in.next(0.016f);
    CHECK(in.abandoned);
    CHECK_FALSE(in.left_down());
}

TEST_CASE("scene input: typed text is not the tools' to read") {
    SceneInput in;
    send(in, {InputEvent::typed("w")});
    CHECK_FALSE(in.pending());
    in.next(0.016f);
    CHECK_FALSE(in.pressed(UiKey::W));
}
