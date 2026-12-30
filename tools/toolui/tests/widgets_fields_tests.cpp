// The text field: typing, commit and cancel, the clipboard, passwords, the pointer, off, narrow, data and registry.
#include <doctest.h>

#include <map>
#include <string>
#include <vector>

#include "fa/toolui/text_history.h"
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
    s.frame();  // the click left a text field: it is told one build later
    CHECK(f.value.empty());
    CHECK(edits(s.ui) == "begin \"tree\"\ncommit \"\"\n");
    CHECK(s.ui.focus() == "test/f");
    s.type("x");
    REQUIRE(registry_press(s.ui, "test/f/box/clear").ok());
    s.frame();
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

    // The pointer held still, with builds that have no event, keeps what was taken.
    f.value = "alpha beta";
    s.frame();
    s.ui.feed(InputEvent::move(r.x + 1, r.y + r.h * 0.5f, 20.0));
    s.ui.feed(InputEvent::down(r.x + 1, r.y + r.h * 0.5f, 20.0));
    s.frame();
    s.ui.feed(InputEvent::move(r.x + r.w - 1, r.y + r.h * 0.5f, 20.0));
    for (int i = 0; i < 3; ++i) s.frame();
    s.ui.feed(InputEvent::up(r.x + r.w - 1, r.y + r.h * 0.5f, 20.0));
    s.frame();
    s.type("z");
    CHECK(f.value == "z");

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

namespace {

// The keys of a host that is not a Mac, whatever this one is.
void not_a_mac(Stage& s, bool mac = false) {
    InputSettings settings = s.ui.input_settings();
    settings.mac = mac;
    s.ui.set_input_settings(settings);
}

}  // namespace

TEST_CASE("toolui widgets: AltGr types in a field, it is no chord of it") {
    Field f;
    f.props.name = literal_text("Name");
    Stage s([&](Ui& ui) { f.declare(ui, "f"); });
    not_a_mac(s);
    s.focus("f");
    s.type("abc");
    s.clipboard.set("clip");
    const std::uint8_t altGr = mods::kCtrl | mods::kAlt;
    for (const UiKey k : {UiKey::A, UiKey::X, UiKey::C, UiKey::V, UiKey::Z}) {
        s.press(k, altGr);
        s.type("@");
    }
    CHECK(f.value == "abc@@@@@");
    CHECK(s.clipboard.get() == "clip");
    s.press(UiKey::A, altGr | mods::kShift);
    s.type("!");
    CHECK(f.value == "abc@@@@@!");
}

TEST_CASE("toolui widgets: what a password field holds is marked and never written out") {
    const Json tree = Json::parse(R"({"id": "p", "kind": "textField", "name": "Key", "props": {"password": true}})");
    bool shown = true;
    Stage s([&](Ui& ui) {
        if (shown) build_from_data(ui, tree);
    });
    s.focus("p");
    s.type("hunter2");
    s.press(UiKey::Enter);
    CHECK(s.at("p").secret);
    CHECK(registry_json(s.ui).dump().find("hunter") == std::string::npos);
    CHECK(registry_json(s.ui).dump().find("\"secret\":true") != std::string::npos);
    std::vector<UiEvent> events = s.ui.take_events();
    CHECK(events_json(events).dump().find("hunter") == std::string::npos);
    bool submitted = false;
    for (const UiEvent& e : events) {
        CHECK(e.secret);
        if (e.event == "submit") {
            submitted = true;
            CHECK(e.value == "hunter2");  // the host needs it
        }
    }
    CHECK(submitted);
    for (const Edit& e : s.ui.take_edits()) CHECK(e.secret);

    REQUIRE(registry_set(s.ui, "test/p", "other1").ok());
    s.frame();
    events = s.ui.take_events();
    CHECK_FALSE(events.empty());
    CHECK(events_json(events).dump().find("other1") == std::string::npos);
    s.ui.take_edits();

    // The commit of a field that went away is as secret.
    s.focus("p");
    s.type("third");
    shown = false;
    s.frame();
    s.frame();
    const std::vector<Edit> gone = s.ui.take_edits();
    REQUIRE_FALSE(gone.empty());
    CHECK(gone.back().phase == EditPhase::Commit);
    CHECK(gone.back().value == "other1third");
    for (const Edit& e : gone) CHECK(e.secret);
    CHECK(events_json(s.ui.take_events()).dump().find("third") == std::string::npos);
}

TEST_CASE("toolui widgets: a field that went away during an edit does not commit it again") {
    Field f;
    f.value = "old";
    f.props.name = literal_text("Name");
    bool shown = true;
    Stage s([&](Ui& ui) {
        if (shown) f.declare(ui, "f");
        ui.leaf("other", toolui_test::button());
    });
    s.focus("f");
    s.type("typed");
    shown = false;
    s.frame();
    s.frame();
    CHECK(edits(s.ui) == "begin \"old\"\nchange \"typed\"\ncommit \"typed\"\n");
    f.value = "from the host";
    shown = true;
    s.frame();
    s.frame();
    CHECK(s.at("f").value == "from the host");
    CHECK(f.commits == 0);
    CHECK(edits(s.ui).empty());
}

TEST_CASE("toolui widgets: a field under keyed() belongs to what the key names") {
    std::map<std::string, std::string> names{{"a", "Anna"}, {"b", "Bo"}};
    std::string entity = "a";
    Field plain;
    plain.props.name = literal_text("Plain");
    Stage s([&](Ui& ui) {
        ui.keyed(entity);
        names[entity] = text_field(ui, "name", {.name = literal_text("Name"), .value = names[entity]}).value;
        ui.close();
        plain.declare(ui, "plain");
    });
    CHECK(s.at("a/name").rect.w == s.at("plain").rect.w);
    s.focus("a/name");
    s.type("Al");
    entity = "b";
    s.frame();
    s.frame();
    const std::vector<Edit> made = s.ui.take_edits();
    REQUIRE_FALSE(made.empty());
    for (const Edit& e : made) CHECK(e.id == "test/a/name");
    CHECK(made.back().phase == EditPhase::Commit);
    CHECK(made.back().value == "Al");
    CHECK(names["b"] == "Bo");
    CHECK(s.at("b/name").value == "Bo");
}

TEST_CASE("toolui widgets: undo and redo are the field's while it has steps, then the host's") {
    Field f, secret;
    f.props.name = literal_text("Name");
    secret.props.name = literal_text("Key");
    secret.props.password = true;
    int hostUndo = 0;
    Stage s([&](Ui& ui) {
        f.declare(ui, "f");
        secret.declare(ui, "p");
        NodeDesc undo = toolui_test::button();
        undo.input.shortcut = parse_shortcut("Mod+Z").value();
        hostUndo += ui.response(ui.child_id("undo")).clicks;
        ui.leaf("undo", undo);
    });
    not_a_mac(s);
    const std::uint8_t ctrl = mods::kCtrl;
    s.focus("f");
    s.press(UiKey::Z, ctrl);
    CHECK(hostUndo == 1);

    s.type("one ");
    s.type("tw");
    s.type("o");
    s.press(UiKey::Z, ctrl);
    CHECK(f.value == "one ");
    s.ui.take_edits();
    s.press(UiKey::Z, ctrl);
    CHECK(f.value.empty());
    CHECK(f.cancels == 1);  // back to where the typing began: no step for the host
    CHECK(edits(s.ui) == "change \"\"\ncancel \"\"\n");
    CHECK(hostUndo == 1);
    s.press(UiKey::Z, ctrl);
    CHECK(hostUndo == 2);

    s.press(UiKey::Z, ctrl | mods::kShift);
    CHECK(f.value == "one ");
    s.press(UiKey::Y, ctrl);
    CHECK(f.value == "one two");
    s.press(UiKey::Y, ctrl);  // nothing left to redo
    CHECK(f.value == "one two");

    // The steps outlive the edit; undoing a second edit to where it began ends it all the same.
    s.press(UiKey::Enter);
    s.ui.take_edits();
    const int cancels = f.cancels;
    s.type(" more");
    while (f.cancels == cancels && f.value != "one two") s.press(UiKey::Z, ctrl);
    CHECK(f.value == "one two");
    CHECK(f.cancels == cancels + 1);
    CHECK(hostUndo == 2);

    s.clipboard.set("!!");
    s.press(UiKey::V, ctrl);
    CHECK(f.value == "one two!!");
    s.press(UiKey::Z, ctrl);
    CHECK(f.value == "one two");
    for (int i = 0; i < 3; ++i) s.press(UiKey::Backspace);
    CHECK(f.value == "one ");
    s.press(UiKey::Z, ctrl);  // the three together
    CHECK(f.value == "one two");
    s.press(UiKey::A, ctrl);
    s.press(UiKey::X, ctrl);
    CHECK(f.value.empty());
    s.press(UiKey::Z, ctrl);
    CHECK(f.value == "one two");

    // Typed and undone before a build: the field has keys to apply, so the chord is its own.
    s.ui.feed(InputEvent::typed("x"));
    s.ui.feed(InputEvent::key_down(UiKey::Z, ctrl));
    s.frame();
    CHECK(f.value == "one two");
    CHECK(hostUndo == 2);

    s.focus("p");
    s.type("pass");
    s.press(UiKey::Z, ctrl);
    CHECK(secret.value.empty());
    s.type("word");
    s.focus("f");
    s.focus("p");
    s.press(UiKey::Z, ctrl);  // its steps went with the keyboard
    CHECK(secret.value == "word");
    CHECK(hostUndo == 3);
}

TEST_CASE("toolui: the history of a text is bounded and keeps the newest step") {
    fa::text_edit::State state;
    TextHistory history;
    for (std::size_t i = 0; i < kTextHistorySteps + 20; ++i) {
        const fa::text_edit::State before = state;
        state.text += 'a';
        history.record(before, state, TextHistory::Kind::Replace);
    }
    CHECK(history.steps() == kTextHistorySteps);
    while (history.undo(state)) {
    }
    CHECK(state.text.size() == 20);

    fa::text_edit::State big;
    big.text.assign(2 * kTextHistoryBytes, 'x');
    history.record(state, big, TextHistory::Kind::Replace);
    CHECK(history.steps() == 1);
    REQUIRE(history.undo(big));
    CHECK(big.text == state.text);
    // A text it did not leave is not taken back.
    REQUIRE(history.redo(big));
    big.text = "other";
    CHECK_FALSE(history.undo(big));
    CHECK_FALSE(history.can_undo());
}

TEST_CASE("toolui widgets: Enter is submitted, also when the text is the same") {
    Field f;
    f.value = "same";
    f.props.name = literal_text("Name");
    Stage s([&](Ui& ui) { f.declare(ui, "f"); });
    s.focus("f");
    s.press(UiKey::Enter);
    CHECK(f.result.submitted);
    CHECK_FALSE(f.result.committed);
    s.frame();
    CHECK_FALSE(f.result.submitted);
    s.ui.feed(InputEvent::key_down(UiKey::Enter, 0, 0, true));
    s.frame();
    CHECK_FALSE(f.result.submitted);

    Stage data([](Ui& ui) {
        build_from_data(ui, Json::parse(R"({"id": "d", "kind": "textField", "name": "N", "props": {"value": "v"}})"));
    });
    data.focus("d");
    data.ui.take_events();
    data.press(UiKey::Enter);
    CHECK(events_json(data.ui.take_events()).dump() == R"([{"id":"test/d","event":"submit","value":"v"}])");
}

TEST_CASE("toolui widgets: the other keys of a line on each system, and a cut at a whole emoji") {
    Field f;
    f.props.name = literal_text("Name");
    Stage s([&](Ui& ui) { f.declare(ui, "f"); });
    not_a_mac(s, true);
    s.focus("f");
    s.type("one two");
    s.press(UiKey::Left);
    s.press(UiKey::Backspace, mods::kSuper);
    CHECK(f.value == "o");

    not_a_mac(s);
    s.press(UiKey::A, mods::kCtrl);
    s.type("copy");
    s.press(UiKey::Home, mods::kShift);
    s.press(UiKey::Insert, mods::kCtrl);
    CHECK(s.clipboard.get() == "copy");
    s.press(UiKey::End);
    s.press(UiKey::Insert, mods::kShift);
    CHECK(f.value == "copycopy");
    s.press(UiKey::Home, mods::kShift);
    s.press(UiKey::Delete, mods::kShift);
    CHECK(f.value.empty());
    CHECK(s.clipboard.get() == "copycopy");

    // A family of three people is one character of five code points: it goes in whole or not at all.
    f.props.maxLength = 3;
    REQUIRE(registry_set(s.ui, "test/f", "ab\xF0\x9F\x91\xA8\xE2\x80\x8D\xF0\x9F\x91\xA9\xE2\x80\x8D\xF0\x9F\x91\xA7")
                .ok());
    s.frame();
    CHECK(f.value == "ab");
}

TEST_CASE("toolui widgets: a dialog gives the keyboard to its field, not to a box that is checked") {
    bool open = false, radiosFirst = false, mark = false;
    Stage s([&](Ui& ui) {
        ui.leaf("outside", toolui_test::button());
        if (!open) return;
        NodeDesc d;
        d.role = Role::Dialog;
        d.overlay = Overlay{};
        d.overlay->side = Side::Center;
        d.input.modal = true;
        ui.open("dialog", d);
        const ChoiceProps radios{.name = literal_text("Kind"),
                                 .choices = {{"a", literal_text("A")}, {"b", literal_text("B")}},
                                 .value = "b"};
        if (radiosFirst) radio_group(ui, "kind", radios);
        text_field(ui, "name", {.name = literal_text("Name")});
        checkbox(ui, "box", {.name = literal_text("Box"), .value = CheckState::On});
        toggle_switch(ui, "switch", {.name = literal_text("Switch"), .value = true});
        button(ui, "toggle", {.name = literal_text("Toggle"), .style = ButtonStyle::Toggle, .on = true});
        if (!radiosFirst) radio_group(ui, "kind", radios);
        if (mark) ui.set_initial_focus(ui.child_id("kind"));
        ui.close();
    });
    const auto opened = [&] {
        open = false;
        s.frame();
        s.frame();
        open = true;
        s.frame();
        s.frame();
        return s.ui.focus();
    };
    CHECK(opened() == "test/dialog/name");
    radiosFirst = true;
    CHECK(opened() == "test/dialog/kind/b");  // the first is a group entered at its selection
    radiosFirst = false;
    mark = true;
    CHECK(opened() == "test/dialog/kind/b");
}

TEST_CASE("toolui widgets: a field given the keyboard back has its caret where it was") {
    Field f;
    f.value = "abcd";
    f.props.name = literal_text("Name");
    Stage s([&](Ui& ui) {
        f.declare(ui, "f");
        ui.leaf("after", toolui_test::button());
    });
    s.focus("f");
    s.press(UiKey::End);
    s.press(UiKey::Left);
    s.ui.set_focus("test/after");  // a search over the window takes the keyboard
    s.frame();
    s.ui.give_back_focus("test/f");
    s.frame();
    s.type("Z");
    CHECK(f.value == "abcZd");
    // A focus that is not given back selects all of the text, as before.
    s.ui.set_focus("test/after");
    s.frame();
    s.ui.set_focus("test/f");
    s.frame();
    s.type("new");
    CHECK(f.value == "new");
}

TEST_CASE("text field: reset takes the value again while it is typed in, and takesTab keeps Tab") {
    std::string value;
    std::uint64_t reset = 0;
    bool takesTab = false;
    TextFieldResult last;
    bool tabbed = false;
    Stage stage([&](Ui& ui) {
        for (const FieldInput& input : ui.response(ui.child_id("f")).input)
            if (input.kind == FieldInput::Kind::Key && input.key == UiKey::Tab) tabbed = true;
        TextFieldProps p;
        p.name = literal_text("Line");
        p.value = value;
        p.reset = reset;
        p.takesTab = takesTab;
        p.reportsEdits = false;
        last = text_field(ui, "f", p);
        TextFieldProps other;
        other.name = literal_text("Other");
        text_field(ui, "g", other);
    });
    stage.frame();
    stage.focus("f");
    stage.frame();
    stage.ui.feed(InputEvent::typed("abc", 1.0));
    stage.frame();
    CHECK(last.value == "abc");
    value = "recalled";
    stage.frame();
    CHECK(last.value == "abc");  // typed in: it keeps its own
    ++reset;
    stage.frame();
    CHECK(last.value == "recalled");
    stage.ui.feed(InputEvent::typed("!", 2.0));
    stage.frame();
    CHECK(last.value == "recalled!");
    takesTab = true;
    stage.frame();
    stage.press(UiKey::Tab);
    stage.frame();
    CHECK(tabbed);
    CHECK(stage.ui.focus() == "test/f");
    stage.press(UiKey::Tab, mods::kShift);
    stage.frame();
    CHECK(stage.ui.focus() != "test/f");
}
