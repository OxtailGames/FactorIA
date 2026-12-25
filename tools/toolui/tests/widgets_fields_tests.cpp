// The text field: typing, commit and cancel, the clipboard, passwords, the pointer, off, narrow, data and registry.
#include <doctest.h>

#include "widgets_test_support.h"

using namespace fa::toolui;
using fa::Json;
using toolui_test::edits;
using toolui_test::Stage;

namespace {

struct Field {
    std::string value;
    TextFieldProps props;
    TextFieldResult result;
    int commits = 0, cancels = 0;

    void declare(Ui& ui, const char* key) {
        props.value = value;
        result = text_field(ui, key, props);
        value = result.value;
        commits += result.committed ? 1 : 0;
        cancels += result.cancelled ? 1 : 0;
    }
};

}  // namespace

TEST_CASE("toolui widgets: what is typed is one edit, kept on Enter or on leaving and undone by Escape") {
    Field f;
    f.value = "old";
    f.props.name = literal_text("Name");
    Stage s([&](Ui& ui) {
        f.declare(ui, "f");
        ui.leaf("after", toolui_test::button());
    });
    CHECK(s.at("f").role == Role::TextField);
    CHECK(s.at("f").value == "old");
    s.focus("f");
    s.type("ne");  // all of it was selected when the keyboard arrived
    CHECK(f.value == "ne");
    CHECK(f.result.changed);
    CHECK_FALSE(f.result.committed);
    s.type("w");
    CHECK(f.value == "new");
    s.press(UiKey::Enter);
    CHECK(f.commits == 1);
    // (of the changes that have not been taken, only the last one is kept)
    CHECK(edits(s.ui) == "begin \"old\"\nchange \"new\"\ncommit \"new\"\n");

    s.type("er");
    CHECK(f.value == "newer");
    s.press(UiKey::Escape);
    CHECK(f.value == "new");
    CHECK(f.cancels == 1);
    CHECK(s.ui.focus() == "test/f");
    CHECK(edits(s.ui) == "begin \"new\"\nchange \"newer\"\ncancel \"new\"\n");

    s.type("left");
    s.press(UiKey::Tab);
    CHECK(s.ui.focus() == "test/after");
    CHECK(f.value == "left");
    CHECK(f.commits == 2);
    CHECK(edits(s.ui) == "begin \"new\"\nchange \"left\"\ncommit \"left\"\n");

    f.value = "from outside";
    s.frame();
    CHECK(s.at("f").value == "from outside");
}

TEST_CASE("toolui widgets: the keys of a line, and the clipboard") {
    Field f;
    f.props.name = literal_text("Name");
    Stage s([&](Ui& ui) { f.declare(ui, "f"); });
    s.focus("f");
    s.type("one two");
    s.press(UiKey::Home);
    s.type(">");
    CHECK(f.value == ">one two");
    s.press(UiKey::End);
    s.press(UiKey::Backspace, s.ui.input_settings().mac ? mods::kAlt : mods::kCtrl);
    CHECK(f.value == ">one ");
    s.press(UiKey::Left, mods::kShift);
    s.press(UiKey::Delete);
    CHECK(f.value == ">one");
    s.press(UiKey::A, s.mod());
    s.press(UiKey::X, s.mod());
    CHECK(f.value.empty());
    CHECK(s.clipboard.get() == ">one");
    s.press(UiKey::V, s.mod());
    s.press(UiKey::V, s.mod());
    CHECK(f.value == ">one>one");
    s.clipboard.set("a\nb\tc");
    s.press(UiKey::A, s.mod());
    s.press(UiKey::V, s.mod());
    CHECK(f.value.find('\n') == std::string::npos);

    f.props.maxLength = 3;
    s.press(UiKey::A, s.mod());
    s.type("abcdef");
    CHECK(f.value == "abc");
    REQUIRE(registry_set(s.ui, "test/f", "123456").ok());
    s.frame();
    CHECK(f.value == "123");
}

TEST_CASE("toolui widgets: a password shows dots, is not listed and is not copied") {
    Field f;
    f.value = "hunter2";
    f.props.name = literal_text("Password");
    f.props.password = true;
    Stage s([&](Ui& ui) { f.declare(ui, "f"); });
    CHECK(s.at("f").value.is_null());
    CHECK(s.at("f/box/text").text.find('h') == std::string::npos);
    CHECK(registry_json(s.ui).dump().find("hunter2") == std::string::npos);
    s.focus("f");
    CHECK(registry_json(s.ui).dump().find("hunter2") == std::string::npos);
    s.clipboard.set("kept");
    s.press(UiKey::C, s.mod());
    s.press(UiKey::X, s.mod());
    CHECK(s.clipboard.get() == "kept");
    CHECK(f.value == "hunter2");
}

TEST_CASE("toolui widgets: a search field is cleared by its button, by pointer and keyboard") {
    Field f;
    f.props.name = literal_text("Search");
    f.props.search = true;
    f.props.placeholder = literal_text("Find a file");
    Stage s([&](Ui& ui) { f.declare(ui, "f"); });
    CHECK(s.at("f/box/text").text == "Find a file");
    CHECK_FALSE(s.has("f/box/clear"));
    CHECK(s.has("f/box/icon"));
    s.focus("f");
    s.type("tree");
    CHECK(s.has("f/box/clear"));
    CHECK(s.at("f/box/clear").name == s.at("f/box/clear").tooltip);
    s.press(UiKey::Enter);
    edits(s.ui);
    s.click_on("f/box/clear");
    CHECK(f.value.empty());
    CHECK(edits(s.ui) == "begin \"tree\"\ncommit \"\"\n");
    CHECK(s.ui.focus() == "test/f");
    s.type("x");
    REQUIRE(registry_press(s.ui, "test/f/box/clear").ok());
    s.frame();
    CHECK(f.value.empty());
}

TEST_CASE("toolui widgets: a field takes the pointer: caret, word, selection; long text is cut when left") {
    Field f;
    f.value = "alpha beta";
    f.props.name = literal_text("Name");
    Stage s([&](Ui& ui) { f.declare(ui, "f"); });
    const fa::Rect r = s.at("f/box/text").rect;
    s.click_on("f/box/text");  // the first click selects all
    s.type("x");
    CHECK(f.value == "x");
    f.value = "alpha beta";
    s.press(UiKey::Enter);
    s.ui.set_focus("");
    s.frame();
    f.value = "alpha beta";
    s.frame();
    s.click_on("f/box/text");
    s.ui.feed(InputEvent::down(r.x + 1, r.y + r.h * 0.5f, 10.0));  // a second click puts the caret where it is
    s.ui.feed(InputEvent::up(r.x + 1, r.y + r.h * 0.5f, 10.0));
    s.frame();
    s.type(">");
    CHECK(f.value == ">alpha beta");
    s.drag({r.x + 1, r.y + r.h * 0.5f}, {r.x + r.w - 1, r.y + r.h * 0.5f});
    s.type("y");
    CHECK(f.value == "y");

    s.ui.set_focus("");
    s.frame();
    f.value = "a very long name that does not fit in a field as narrow as this one is";
    f.props.layout.width = 100;
    s.frame();
    CHECK(s.at("f/box/text").rect.w < 100.0f);
    CHECK(s.ui.tooltip_of(NodeIndex(&s.at("f/box/text") - &s.ui.node(0))) == f.value);
    s.focus("f");
    s.press(UiKey::End);
    CHECK(s.at("f/box/text").textShift > 0.0f);
    s.press(UiKey::Home);
    CHECK(s.at("f/box/text").textShift == 0.0f);
}

TEST_CASE("toolui widgets: a field that is off says why, and a refused value is said under it") {
    Field off, wrong;
    off.props.name = literal_text("A");
    off.props.enabled = false;
    off.props.reason = literal_text("The game is running");
    wrong.props.name = literal_text("B");
    wrong.props.error = literal_text("A name cannot hold a slash");
    Stage s([&](Ui& ui) {
        off.declare(ui, "a");
        wrong.declare(ui, "b");
    });
    s.click_on("a/box/text");
    s.type("x");
    CHECK(off.value.empty());
    const auto typed = registry_type(s.ui, "test/a", "x");
    REQUIRE_FALSE(typed.ok());
    CHECK(typed.error().to_string().find("The game is running") != std::string::npos);
    CHECK(s.at("b/error").role == Role::Alert);
    CHECK(s.at("b/box").decor.error);
    CHECK(s.at("b/error").rect.y >= s.at("b/box").rect.y + s.at("b/box").rect.h);
    REQUIRE(registry_type(s.ui, "test/b", "typed").ok());
    s.frame();
    CHECK(wrong.value == "typed");
}

TEST_CASE("toolui widgets: a text field from data is the one from code") {
    toolui_test::check_same_as_data(
        [](Ui& ui) {
            text_field(ui, "f",
                       {.name = literal_text("Name"),
                        .value = "tree",
                        .placeholder = literal_text("Find"),
                        .error = literal_text("No"),
                        .search = true});
        },
        R"({"id": "f", "kind": "textField", "name": "Name",
            "props": {"value": "tree", "placeholder": "Find", "error": "No", "search": true}})");
}
