// Typed text and the input method's pre-edit string, routed to the node that has the keyboard.
#include <string>

#include "input_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

void two_fields(Ui& ui) {
    ui.leaf("name", field());
    ui.leaf("tag", field());
    ui.leaf("save", button());
}

}  // namespace

TEST_CASE("toolui text: keys and text reach the field in the order they came") {
    Window w;
    w.build(two_fields);
    CHECK_FALSE(w.ui.feed(InputEvent::typed("x")).used);  // nobody has the keyboard
    click(w, "name");
    CHECK(w.ui.feed(InputEvent::typed("ab")).used);
    key(w, UiKey::Backspace);
    w.ui.feed(InputEvent::typed("c"));
    Response r = w.ui.response("test/name");
    REQUIRE(r.input.size() == 3);
    CHECK(r.input[0].kind == FieldInput::Kind::Text);
    CHECK(r.input[0].text == "ab");
    CHECK(r.input[1].kind == FieldInput::Kind::Key);
    CHECK(r.input[1].key == UiKey::Backspace);
    CHECK(r.input[2].text == "c");
    CHECK(w.ui.response("test/tag").input.empty());
    // Tab goes on before the next character.
    w.build(two_fields);
    key(w, UiKey::Tab);
    w.ui.feed(InputEvent::typed("d"));
    CHECK(w.ui.response("test/tag").input.size() == 1);
}

TEST_CASE("toolui text: an input method's composition stays with its field until it is committed or dropped") {
    Window w;
    w.build(two_fields);
    click(w, "name");
    w.build(two_fields);
    CHECK(w.ui.text_input().wanted);
    CHECK(w.ui.text_input().id == "test/name");
    w.ui.set_caret_rect({10, 0, 1, 20});
    CHECK_RECT(w.ui.text_input().caret, 10, 0, 1, 20);

    CHECK(w.ui.feed(InputEvent::composition("にほ", 2, 9)).used);
    CHECK(w.ui.composition().text == "にほ");
    CHECK(w.ui.composition().caret == 2);
    CHECK(w.ui.composition().selection == 0);  // no more than there is after the caret
    CHECK(key(w, UiKey::Enter).used);          // the input method's
    CHECK(key(w, UiKey::Escape).used);
    CHECK(w.ui.response("test/name").input.empty());
    CHECK(w.ui.feed(InputEvent::commit("日本")).used);
    CHECK(w.ui.composition().text.empty());
    const Response r = w.ui.response("test/name");
    REQUIRE(r.input.size() == 1);
    CHECK(r.input[0].kind == FieldInput::Kind::Commit);
    CHECK(r.input[0].text == "日本");

    w.build(two_fields);
    const std::uint64_t cancels = w.ui.text_input().cancels;
    w.ui.feed(InputEvent::composition("ni", 1));
    click(w, "tag", 1.0);
    CHECK(w.ui.composition().text.empty());
    CHECK(w.ui.text_input().cancels == cancels + 1);
    w.build(two_fields);
    CHECK(w.ui.text_input().id == "test/tag");

    w.ui.feed(InputEvent::composition("ni", 1));
    w.ui.feed(InputEvent::window_focus(false));
    CHECK(w.ui.composition().text.empty());
    CHECK_FALSE(w.ui.text_input().wanted);
    w.ui.feed(InputEvent::window_focus(true));
    CHECK(w.ui.text_input().wanted);  // the keyboard is still where it was

    // Not on a text node, there is nothing to compose into.
    click(w, "save", 2.0);
    w.ui.feed(InputEvent::composition("x", 1));
    CHECK(w.ui.composition().text.empty());
    CHECK_FALSE(w.ui.text_input().wanted);
}
