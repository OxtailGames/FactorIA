// Labels, buttons and toggles: the pointer, the keyboard, off, narrow, from data and through the registry.
#include <doctest.h>

#include "widgets_test_support.h"

using namespace fa::toolui;
using fa::Json;
using toolui_test::edits;
using toolui_test::Stage;
using toolui_test::told;

namespace {

const char* kLong = "A long line of words that cannot possibly fit in a narrow window at all";

Layout narrow(float width) {
    Layout layout;
    layout.width = width;
    return layout;
}

std::vector<Choice> three() {
    return {{"move", literal_text("Move"), {}, true, {}},
            {"turn", literal_text("Turn"), {}, false, literal_text("Nothing is selected")},
            {"size", literal_text("Size"), {}, true, {}}};
}

}  // namespace

TEST_CASE("toolui widgets: a label cut short says the whole text, a link is pressed and a selection is copied") {
    WidgetResult link, off;
    Stage s([&](Ui& ui) {
        label(ui, "long", {.text = literal_text(kLong), .layout = narrow(80)});
        link = label(ui, "link", {.text = literal_text("Open"), .link = true});
        off =
            label(ui, "off",
                  {.text = literal_text("Open"), .link = true, .enabled = false, .reason = literal_text("No project")});
        label(ui, "pick", {.text = literal_text("alpha beta"), .selectable = true});
    });
    CHECK(s.ui.tooltip_of(NodeIndex(&s.at("long") - &s.ui.node(0))) == kLong);
    CHECK(s.at("link").role == Role::Link);
    CHECK(s.at("link").rect.w < s.at("pick").rect.w);  // as wide as its text, not as the column
    s.click_on("link");
    CHECK(link.clicked);
    s.focus("link");
    s.press(UiKey::Enter);
    CHECK(link.clicked);
    s.click_on("off");
    CHECK_FALSE(off.clicked);
    CHECK(s.ui.tooltip_of(NodeIndex(&s.at("off") - &s.ui.node(0))) == "No project");

    s.click_on("pick");
    s.press(UiKey::A, s.mod());
    s.press(UiKey::C, s.mod());
    CHECK(s.clipboard.get() == "alpha beta");
    const fa::Rect r = s.at("pick").rect;
    s.drag({r.x, r.y + r.h * 0.5f}, {r.x + r.w + 20, r.y + r.h * 0.5f});
    s.clipboard.set("");
    s.press(UiKey::C, s.mod());
    CHECK(s.clipboard.get() == "alpha beta");
    CHECK(s.at("pick").decor.selectTo == 10);
    // The pointer held still, with builds that have no event, keeps what was taken.
    s.ui.feed(InputEvent::move(r.x + 1, r.y + r.h * 0.5f, 10.0));
    s.ui.feed(InputEvent::down(r.x + 1, r.y + r.h * 0.5f, 10.0));
    s.frame();
    s.ui.feed(InputEvent::move(r.x + r.w + 20, r.y + r.h * 0.5f, 10.0));
    for (int i = 0; i < 3; ++i) {
        s.frame();
        CHECK(s.at("pick").decor.selectFrom == 0);
        CHECK(s.at("pick").decor.selectTo == 10);
    }
    s.ui.feed(InputEvent::up(r.x + r.w + 20, r.y + r.h * 0.5f, 10.0));
    s.frame();
}

TEST_CASE("toolui widgets: a button by pointer, keyboard, shortcut and registry, and why it is off") {
    ToggleResult save, off;
    Stage s([&](Ui& ui) {
        save =
            button(ui, "save",
                   {.name = literal_text("Save"), .icon = Icon::Save, .shortcut = {.key = UiKey::S, .primary = true}});
        off = button(ui, "off", {.name = literal_text("Undo"), .enabled = false, .reason = literal_text("Nothing")});
    });
    CHECK(s.at("save").role == Role::Button);
    CHECK(s.at("save").name == "Save");
    CHECK(s.at("save").rect.h == 24.0f);
    s.click_on("save");
    CHECK(save.clicked);
    s.frame();
    CHECK_FALSE(save.clicked);
    s.focus("save");
    s.press(UiKey::Enter);
    CHECK(save.clicked);
    s.press(UiKey::Space);
    CHECK(save.clicked);
    s.ui.set_focus("");
    s.press(UiKey::S, s.mod());
    CHECK(save.clicked);
    REQUIRE(registry_press(s.ui, "test/save").ok());
    s.frame();
    CHECK(save.clicked);

    s.click_on("off");
    CHECK_FALSE(off.clicked);
    CHECK(registry_node(s.at("off")).at("reason") == "Nothing");
    const auto refused = registry_press(s.ui, "test/off");
    REQUIRE_FALSE(refused.ok());
    CHECK(refused.error().to_string().find("Nothing") != std::string::npos);
    CHECK(edits(s.ui).empty());
}

TEST_CASE("toolui widgets: a button keeps only its icon when the names are hidden, and says its name then") {
    Stage s([&](Ui& ui) {
        button(ui, "save", {.name = literal_text("Save"), .icon = Icon::Save, .compactable = true});
        button(ui, "named", {.name = literal_text("Delete"), .icon = Icon::Delete, .style = ButtonStyle::Danger});
    });
    CHECK(s.has("save/text"));
    CHECK(s.at("save").tooltip.empty());
    s.ui.set_button_names(false);
    s.frame();
    CHECK_FALSE(s.has("save/text"));
    CHECK(s.has("save/icon"));
    CHECK(s.at("save").tooltip == "Save");
    CHECK(s.at("save").name == "Save");
    CHECK(s.at("save").rect.w == 24.0f);
    CHECK(s.has("named/text"));  // only what says it can be compacted is
}

TEST_CASE("toolui widgets: a toggle stays on and each press is one step of Undo") {
    bool on = false;
    Stage s([&](Ui& ui) {
        const ToggleResult r =
            button(ui, "snap", {.name = literal_text("Snap"), .style = ButtonStyle::Toggle, .on = on});
        on = r.on;
    });
    s.click_on("snap");
    CHECK(on);
    CHECK(s.at("snap").selected);
    CHECK(s.at("snap").value == true);
    CHECK(edits(s.ui) == "begin false\ncommit true\n");
    REQUIRE(registry_set(s.ui, "test/snap", false).ok());
    s.frame();
    CHECK_FALSE(on);
    CHECK(edits(s.ui) == "begin true\ncommit false\n");
}

TEST_CASE("toolui widgets: a checkbox turns a mixed value on first, and a switch goes between two") {
    CheckState box = CheckState::Mixed;
    bool sw = false;
    Stage s([&](Ui& ui) {
        const CheckResult c = checkbox(ui, "box", {.name = literal_text("Visible"), .value = box});
        if (c.changed) box = c.checked ? CheckState::On : CheckState::Off;
        sw = toggle_switch(ui, "sw", {.name = literal_text("Shadows"), .value = sw}).on;
        checkbox(ui, "off", {.name = literal_text("Locked"), .enabled = false, .reason = literal_text("Not yours")});
    });
    CHECK(s.at("box").role == Role::Checkbox);
    CHECK(s.at("box").value == "mixed");
    s.click_on("box");
    CHECK(box == CheckState::On);
    CHECK(edits(s.ui) == "begin \"mixed\"\ncommit true\n");
    s.focus("box");
    s.press(UiKey::Space);
    CHECK(box == CheckState::Off);
    REQUIRE(registry_set(s.ui, "test/box", true).ok());
    s.frame();
    CHECK(box == CheckState::On);

    s.click_on("sw");
    CHECK(sw);
    CHECK(s.at("sw").value == true);
    s.focus("sw");
    s.press(UiKey::Enter);
    CHECK_FALSE(sw);
    REQUIRE(registry_press(s.ui, "test/sw").ok());
    s.frame();
    CHECK(sw);

    edits(s.ui);
    s.click_on("off");
    CHECK(edits(s.ui).empty());
    CHECK(s.at("off").value == false);
}

TEST_CASE("toolui widgets: one of several, by pointer, arrows and registry, past the ones that are off") {
    for (const bool segments : {false, true}) {
        CAPTURE(segments);
        std::string value = "move";
        Stage s([&](Ui& ui) {
            const ChoiceProps props{.name = literal_text("Tool"), .choices = three(), .value = value};
            value = segments ? segmented(ui, "tool", props).value : radio_group(ui, "tool", props).value;
        });
        CHECK(s.at("tool").value == "move");
        CHECK(s.at("tool/move").role == Role::Radio);
        CHECK(s.at("tool/move").selected);
        s.click_on("tool/size");
        CHECK(value == "size");
        CHECK(edits(s.ui) == "begin \"move\"\ncommit \"size\"\n");
        s.click_on("tool/turn");
        CHECK(value == "size");
        s.focus("tool/size");
        s.press(UiKey::Right);
        CHECK(value == "move");  // round, past the one that is off
        CHECK(s.ui.focus() == "test/tool/move");
        s.press(UiKey::Left);
        CHECK(value == "size");
        REQUIRE(registry_set(s.ui, "test/tool", "move").ok());
        s.frame();
        CHECK(value == "move");
        REQUIRE(registry_set(s.ui, "test/tool", "turn").ok());
        s.frame();
        CHECK(value == "move");
        // Tab enters at the chosen one.
        s.ui.set_focus("");
        value = "size";
        s.frame();
        s.press(UiKey::Tab);
        CHECK(s.ui.focus() == "test/tool/size");
    }
}

TEST_CASE("toolui widgets: long names at a narrow width are cut, not pushed out") {
    Stage s([&](Ui& ui) {
        NodeDesc column;
        column.layout.width = 120;
        ui.open("c", column);
        button(ui, "b", {.name = literal_text(kLong)});
        checkbox(ui, "k", {.name = literal_text(kLong)});
        toggle_switch(ui, "s", {.name = literal_text(kLong)});
        radio_group(ui, "r", {.name = literal_text("R"), .choices = {{"a", literal_text(kLong), {}, true, {}}}});
        segmented(ui, "g",
                  {.name = literal_text("G"),
                   .choices = {{"a", literal_text(kLong), {}, true, {}}, {"b", literal_text(kLong), {}, true, {}}}});
        heading(ui, "h", {.text = literal_text(kLong)});
        separator(ui, "line");
        ui.close();
    });
    for (const char* id : {"c/b", "c/k", "c/s", "c/r/a", "c/g/a", "c/g/b", "c/h"}) {
        CAPTURE(id);
        const fa::Rect r = s.at(id).rect;
        CHECK(r.x + r.w <= 120.0f);
    }
    CHECK(s.ui.tooltip_of(NodeIndex(&s.at("c/b/text") - &s.ui.node(0))) == kLong);
    CHECK(s.at("c/line").rect.h == 1.0f);
}

TEST_CASE("toolui widgets: the basic ones from data are the ones from code") {
    toolui_test::check_same_as_data(
        [](Ui& ui) {
            NodeDesc column;
            column.kind = "column";
            ui.open("c", column);
            label(ui, "l", {.text = literal_text("Name"), .dim = true});
            heading(ui, "h", {.text = literal_text("Part")});
            separator(ui, "s");
            button(ui, "b",
                   {.name = literal_text("Delete"),
                    .icon = Icon::Delete,
                    .style = ButtonStyle::Danger,
                    .enabled = false,
                    .reason = literal_text("Nothing")});
            checkbox(ui, "k", {.name = literal_text("Visible"), .value = CheckState::Mixed});
            toggle_switch(ui, "w", {.name = literal_text("Shadows"), .value = true, .tooltip = literal_text("All")});
            radio_group(ui, "r", {.name = literal_text("Tool"), .choices = three(), .value = "size"});
            segmented(ui, "g", {.name = literal_text("Tool"), .choices = three(), .value = "move"});
            ui.close();
        },
        R"({"id": "c", "kind": "column", "children": [
            {"id": "l", "kind": "label", "props": {"text": "Name", "dim": true}},
            {"id": "h", "kind": "heading", "props": {"text": "Part"}},
            {"id": "s", "kind": "separator"},
            {"id": "b", "kind": "button", "name": "Delete",
             "props": {"icon": "delete", "style": "danger", "enabled": false, "reason": "Nothing"}},
            {"id": "k", "kind": "checkbox", "name": "Visible", "props": {"value": "mixed"}},
            {"id": "w", "kind": "switch", "name": "Shadows", "props": {"value": true, "tooltip": "All"}},
            {"id": "r", "kind": "radioGroup", "name": "Tool", "props": {"value": "size", "choices": [
                {"id": "move", "name": "Move"},
                {"id": "turn", "name": "Turn", "enabled": false, "reason": "Nothing is selected"},
                {"id": "size", "name": "Size"}]}},
            {"id": "g", "kind": "segmented", "name": "Tool", "props": {"value": "move", "choices": [
                {"id": "move", "name": "Move"},
                {"id": "turn", "name": "Turn", "enabled": false, "reason": "Nothing is selected"},
                {"id": "size", "name": "Size"}]}}
        ]})");
}

TEST_CASE("toolui widgets: a widget from data keeps what the user chose until the data changes") {
    fa::toolui::Ui* seen = nullptr;
    const char* off = R"({"id": "w", "kind": "switch", "name": "toolui.close"})";
    const char* on = R"({"id": "w", "kind": "switch", "name": "toolui.close", "props": {"value": true}})";
    const char* data = off;
    Stage s([&](Ui& ui) {
        seen = &ui;
        build_from_data(ui, Json::parse(data));
    });
    s.click_on("w");
    s.frame();
    CHECK(s.at("w").value == true);
    const std::vector<UiEvent> events = s.ui.take_events();
    CHECK_FALSE(events.empty());
    s.click_on("w");
    CHECK(s.at("w").value == false);
    data = on;
    s.frame();
    CHECK(s.at("w").value == true);
}

TEST_CASE("toolui widgets: a button from data has its keys, and a wrong icon or shortcut says what was meant") {
    const char* data = R"({"id": "c", "kind": "column", "children": [
        {"id": "s", "kind": "button", "name": "Save", "props": {"icon": "save", "shortcut": "Mod+S"}}]})";
    Stage s([&](Ui& ui) { build_from_data(ui, Json::parse(data)); });
    s.press(UiKey::S, s.mod());
    const std::vector<UiEvent> events = s.ui.take_events();
    REQUIRE(events.size() == 1);
    CHECK(events[0].id == "test/c/s");
    CHECK(events[0].event == "press");

    data = R"({"id": "c", "kind": "column", "children": [
        {"id": "i", "kind": "button", "name": "A", "props": {"icon": "delet"}},
        {"id": "k", "kind": "button", "name": "B", "props": {"shortcut": "Mod+Nothing"}}]})";
    s.frame();
    REQUIRE(s.ui.errors().size() == 2);
    CHECK(s.ui.errors()[0].pointer == "/children/0/props/icon");
    CHECK(s.ui.errors()[0].message.find("delete") != std::string::npos);
    CHECK(s.ui.errors()[1].pointer == "/children/1/props/shortcut");
}

TEST_CASE("toolui widgets: an option says its own tooltip and reason, or the group's") {
    bool enabled = true;
    Stage s([&](Ui& ui) {
        const ChoiceProps props{.name = literal_text("Tool"),
                                .choices = {{"a", literal_text("A")},
                                            {"b", literal_text("B"), {}, true, {}, literal_text("Own")},
                                            {"c", literal_text("C"), {}, false, literal_text("Not here")},
                                            {"d", literal_text("D"), {}, false}},
                                .tooltip = literal_text("Group"),
                                .enabled = enabled,
                                .reason = literal_text("Locked")};
        radio_group(ui, "r", props);
        segmented(ui, "g", props);
    });
    for (const std::string g : {"r", "g"}) {
        CAPTURE(g);
        CHECK(told(s, g + "/a") == "test/" + g + "/a: Group");
        CHECK(told(s, g + "/b") == "test/" + g + "/b: Own");
        CHECK(told(s, g + "/c") == "test/" + g + "/c: Not here");
        CHECK(told(s, g + "/d").find("Locked") == std::string::npos);  // the group is not what stops it
    }
    enabled = false;
    s.frame();
    CHECK(told(s, "r/a") == "test/r/a: Locked");
    CHECK(told(s, "g/b") == "test/g/b: Locked");
}

TEST_CASE("toolui widgets: a heading and a separator are pointed at when they have something to say") {
    bool says = true;
    Stage s([&](Ui& ui) {
        heading(ui, "h", {.text = literal_text("Title"), .tooltip = says ? literal_text("About") : Text()});
        separator(ui, "line", {.tooltip = says ? literal_text("Below") : Text()});
        heading(ui, "off", {.text = literal_text("Off"), .enabled = false, .reason = literal_text("No body")});
    });
    CHECK(told(s, "h") == "test/h: About");
    CHECK(told(s, "line") == "test/line: Below");
    CHECK(told(s, "off") == "test/off: No body");
    says = false;
    s.frame();
    CHECK(told(s, "h").empty());
    CHECK(told(s, "line").empty());
}

TEST_CASE("toolui widgets: a checkbox and a switch can leave their name to what is beside them") {
    CheckState value = CheckState::Off;
    bool on = false;
    Stage s([&](Ui& ui) {
        if (checkbox(ui, "c", {.name = literal_text("Visible"), .value = value, .hideName = true}).changed)
            value = value == CheckState::On ? CheckState::Off : CheckState::On;
        on = toggle_switch(ui, "w", {.name = literal_text("Shadows"), .value = on, .hideName = true}).on;
    });
    CHECK_FALSE(s.has("c/text"));
    CHECK_FALSE(s.has("w/text"));
    CHECK(s.at("c").rect.w < s.width * 0.5f);  // a click beside the mark does nothing
    CHECK_FALSE(registry_find(s.ui, "checkbox", "Visible").is_null());
    CHECK_FALSE(registry_find(s.ui, "toggle", "Shadows").is_null());
    s.click_on("c");
    CHECK(value == CheckState::On);
    s.click_on("w");
    CHECK(on);
    toolui_test::check_same_as_data([](Ui& ui) { checkbox(ui, "c", {.name = literal_text("V"), .hideName = true}); },
                                    R"({"id": "c", "kind": "checkbox", "name": "V", "props": {"hideName": true}})");
    toolui_test::check_same_as_data(
        [](Ui& ui) { toggle_switch(ui, "w", {.name = literal_text("S"), .hideName = true}); },
        R"({"id": "w", "kind": "switch", "name": "S", "props": {"hideName": true}})");
}
