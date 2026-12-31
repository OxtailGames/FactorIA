// Form rows, sections, scroll areas and splitters: pointer, keyboard, registry and data; and a long form at rest.
#include <doctest.h>

#include "widgets_test_support.h"

using namespace fa::toolui;
using fa::Json;
using toolui_test::middle;
using toolui_test::Stage;
using toolui_test::told;

TEST_CASE("toolui widgets: a form row has its name, its control, the mark of a change and the way back") {
    bool changed = true, refused = false;
    FormRowResult row;
    Stage s([&](Ui& ui) {
        row = form_row(ui, "a", {.name = literal_text("Gravity"), .changed = changed, .resettable = true}, [&] {
            text_field(ui, "f",
                       {.name = literal_text("Gravity"),
                        .value = "9.8",
                        .error = refused ? literal_text("Too strong") : Text()});
        });
        form_row(ui, "b", {.name = literal_text("Wind"), .resettable = true},
                 [&] { text_field(ui, "f", {.name = literal_text("Wind")}); });
    });
    CHECK(s.at("a/name").text == "Gravity");
    CHECK(s.at("a/name").rect.w == 140.0f);
    CHECK(s.at("a/control/f").rect.x == s.at("b/control/f").rect.x);
    CHECK(s.at("a/control/f").rect.w == s.at("b/control/f").rect.w);  // the room of Reset stays
    CHECK(s.at("a/mark").decor.skin == Skin::Mark);
    CHECK(s.at("b/mark").decor.skin == Skin::Ghost);
    CHECK(s.has("a/reset"));
    CHECK_FALSE(s.has("b/reset"));
    s.click_on("a/reset");
    CHECK(row.reset);
    changed = false;
    s.frame();
    CHECK_FALSE(row.reset);
    CHECK_FALSE(s.has("a/reset"));
    changed = true;
    s.frame();
    s.focus("a/reset");
    s.press(UiKey::Enter);
    CHECK(row.reset);
    // A message under the control: the name, the mark and Reset stay beside its first line.
    refused = true;
    s.frame();
    CHECK(s.at("a/control").rect.h > 24.0f);
    CHECK(s.at("a/name").rect.y == s.at("a/control").rect.y);
    CHECK(s.at("a/name").rect.h == 24.0f);
    CHECK(s.at("a/mark").rect.y == s.at("a/name").rect.y);
    CHECK(s.at("a/reset").rect.y == s.at("a/name").rect.y);
}

TEST_CASE("toolui widgets: the names of a section share a width that its edge drags") {
    Stage s([&](Ui& ui) {
        for (const char* key : {"a", "b"})
            form_row(ui, key, {.name = literal_text(key)}, [&] { ui.leaf("v", toolui_test::box(40, 20)); });
    });
    const auto width = [&](const char* row) { return s.at(std::string(row) + "/name").rect.w; };
    CHECK(width("a") == 140.0f);
    const fa::Vec2 at = middle(s, "b/handle");
    s.drag(at, {at.x + 30, at.y});
    s.frame();
    CHECK(width("a") == 170.0f);
    CHECK(width("b") == 170.0f);
    s.focus("a/handle");  // the keyboard: one handle stands for the column
    s.press(UiKey::Left);
    s.frame();
    CHECK(width("b") == 162.0f);
    s.press(UiKey::Home);
    s.frame();
    CHECK(width("a") == 48.0f);
    REQUIRE(registry_set(s.ui, "test/a/handle", 200).ok());
    s.frame();
    s.frame();
    CHECK(width("b") == 200.0f);
    CHECK(s.at("a/handle").role == Role::Splitter);
    CHECK_FALSE(s.at("a/handle").name.empty());
    CHECK_FALSE(s.at("b/handle").input.focus);
    const fa::Vec2 again = middle(s, "a/handle");
    s.ui.feed(InputEvent::move(again.x, again.y, 20.0));
    for (const double at_time : {20.0, 20.1}) {
        s.ui.feed(InputEvent::down(again.x, again.y, at_time));
        s.ui.feed(InputEvent::up(again.x, again.y, at_time));
    }
    s.frame();
    s.frame();
    CHECK(width("a") == 140.0f);
}

TEST_CASE("toolui widgets: a section opens and closes and remembers it") {
    SectionResult result;
    Stage s([&](Ui& ui) {
        result = section(ui, "s", {.name = literal_text("Physics")},
                         [&] { button(ui, "b", {.name = literal_text("Inside")}); });
    });
    CHECK(result.open);
    CHECK(s.has("s/body/b"));
    CHECK(s.at("s/header").role == Role::Toggle);
    CHECK(s.at("s/header").value == true);
    s.click_on("s/header");
    CHECK_FALSE(result.open);
    CHECK(result.changed);
    CHECK_FALSE(s.has("s/body/b"));
    s.frame();
    CHECK_FALSE(result.open);
    CHECK_FALSE(result.changed);
    s.focus("s/header");
    s.press(UiKey::Enter);
    CHECK(result.open);
    s.press(UiKey::Left);
    CHECK_FALSE(result.open);
    s.press(UiKey::Right);
    CHECK(result.open);
    REQUIRE(registry_set(s.ui, "test/s/header", false).ok());
    s.frame();
    CHECK_FALSE(result.open);
    REQUIRE(registry_press(s.ui, "test/s/header").ok());
    s.frame();
    CHECK(result.open);
}

TEST_CASE("toolui widgets: a section that is off keeps its content off, and says why") {
    Stage s([&](Ui& ui) {
        section(ui, "s", {.name = literal_text("Physics"), .enabled = false, .reason = literal_text("No body")},
                [&] { button(ui, "b", {.name = literal_text("Inside")}); });
    });
    CHECK_FALSE(s.at("s/body/b").enabled);
    s.click_on("s/header");
    CHECK(s.has("s/body/b"));
    CHECK(s.ui.tooltip_of(NodeIndex(&s.at("s/header") - &s.ui.node(0))) == "No body");
}

TEST_CASE("toolui widgets: a scroll area that takes the keyboard scrolls with it") {
    Stage s([&](Ui& ui) {
        const Layout size = toolui_test::sized(200, 100);
        scroll_area(ui, "s", {.name = literal_text("Log"), .focusable = true, .layout = size}, [&] {
            for (int i = 0; i < 40; ++i) label(ui, std::to_string(i), {.text = literal_text("line")});
        });
    });
    CHECK(s.at("s").role == Role::ScrollArea);
    s.focus("s");
    s.press(UiKey::Down);
    CHECK(s.ui.scroll_offset("test/s").y == 24.0f);
    s.press(UiKey::PageDown);
    CHECK(s.ui.scroll_offset("test/s").y == 114.0f);
    s.press(UiKey::End);
    const float end = s.ui.scroll_offset("test/s").y;
    CHECK(end == s.at("s").contentSize.y - 100.0f);
    s.press(UiKey::Home);
    CHECK(s.ui.scroll_offset("test/s").y == 0.0f);
}

TEST_CASE("toolui widgets: a splitter is dragged, moved by arrows, kept in its limits and put back") {
    SplitterResult result;
    float given = 200.0f;
    Stage s([&](Ui& ui) {
        result = splitter(
            ui, "p", {.name = literal_text("Panels"), .size = given, .min = 100, .minOther = 120},
            [&] { button(ui, "l", {.name = literal_text("Left")}); },
            [&] { button(ui, "r", {.name = literal_text("Right")}); });
    });
    const auto first = [&] { return s.at("p/first").rect.w; };
    CHECK(first() == 200.0f);
    CHECK(s.at("p/handle").role == Role::Splitter);
    fa::Vec2 at = middle(s, "p/handle");
    s.drag(at, {at.x + 50, at.y});
    CHECK(first() == 250.0f);
    CHECK(result.committed);
    // Held still: builds with no event leave it where the pointer is.
    const fa::Vec2 held = middle(s, "p/handle");
    s.ui.feed(InputEvent::move(held.x, held.y, 20.0));
    s.ui.feed(InputEvent::down(held.x, held.y, 20.0));
    s.frame();
    s.ui.feed(InputEvent::move(held.x + 30, held.y, 20.0));
    for (int i = 0; i < 3; ++i) {
        s.frame();
        CHECK(first() == 280.0f);
    }
    s.ui.feed(InputEvent::move(held.x, held.y, 20.0));
    s.ui.feed(InputEvent::up(held.x, held.y, 20.0));
    s.frame();
    s.frame();
    CHECK(first() == 250.0f);
    s.focus("p/handle");
    s.press(UiKey::Left);
    CHECK(first() == 242.0f);
    CHECK(result.changed);
    CHECK(result.committed);
    s.press(UiKey::Home);
    CHECK(first() == 100.0f);
    s.press(UiKey::End);
    CHECK(first() == 800.0f - 8.0f - 120.0f);
    CHECK(s.at("p/second").rect.w == 120.0f);
    REQUIRE(registry_set(s.ui, "test/p/handle", 5).ok());
    s.frame();
    CHECK(first() == 100.0f);
    CHECK(s.at("p/handle").value == 100.0f);

    at = middle(s, "p/handle");
    s.ui.feed(InputEvent::move(at.x, at.y, 30.0));
    for (const double time : {30.0, 30.1}) {
        s.ui.feed(InputEvent::down(at.x, at.y, time));
        s.ui.feed(InputEvent::up(at.x, at.y, time));
    }
    s.frame();
    CHECK(first() == 200.0f);

    at = middle(s, "p/handle");
    s.ui.feed(InputEvent::move(at.x, at.y, 40.0));
    s.ui.feed(InputEvent::down(at.x, at.y, 40.0));
    s.frame();
    s.ui.feed(InputEvent::move(at.x + 60, at.y, 40.0));
    s.frame();
    CHECK(first() == 260.0f);
    s.ui.feed(InputEvent::key_down(UiKey::Escape, 0, 40.0));
    s.frame();
    CHECK(first() == 200.0f);
}

TEST_CASE("toolui widgets: a splitter one over the other") {
    Stage s([&](Ui& ui) { splitter(ui, "p", {.direction = Direction::Column, .size = 100}, [&] {}, [&] {}); });
    CHECK(s.at("p/first").rect.h == 100.0f);
    CHECK(s.at("p/handle").rect.h == 8.0f);
    s.focus("p/handle");
    s.press(UiKey::Down);
    CHECK(s.at("p/first").rect.h == 108.0f);
}

TEST_CASE("toolui widgets: the layout ones from data are the ones from code") {
    toolui_test::check_same_as_data(
        [](Ui& ui) {
            scroll_area(ui, "a", {.name = literal_text("All")}, [&] {
                section(ui, "s", {.name = literal_text("Part")}, [&] {
                    form_row(ui, "r", {.name = literal_text("Speed"), .changed = true, .resettable = true},
                             [&] { toggle_switch(ui, "w", {.name = literal_text("Speed")}); });
                });
                splitter(
                    ui, "p", {.direction = Direction::Column, .size = 100},
                    [&] { button(ui, "one", {.name = literal_text("One")}); },
                    [&] { button(ui, "two", {.name = literal_text("Two")}); });
            });
        },
        R"({"id": "a", "kind": "scrollArea", "name": "All", "children": [
            {"id": "s", "kind": "section", "name": "Part", "children": [
                {"id": "r", "kind": "formRow", "name": "Speed", "props": {"changed": true, "resettable": true},
                 "children": [{"id": "w", "kind": "switch", "name": "Speed"}]}]},
            {"id": "p", "kind": "splitter", "props": {"direction": "column", "size": 100}, "children": [
                {"id": "one", "kind": "button", "name": "One"},
                {"id": "two", "kind": "button", "name": "Two"}]}
        ]})");
}

TEST_CASE("toolui widgets: a thousand form rows at rest ask for nothing") {
    std::vector<std::string> keys;
    for (int i = 0; i < 1000; ++i) keys.push_back(std::to_string(i));
    std::vector<std::string> values(keys.size(), "value");
    int builds = 0;
    Stage s([&](Ui& ui) {
        ++builds;
        scroll_area(ui, "a", {.name = literal_text("All")}, [&] {
            for (std::size_t i = 0; i < keys.size() && !ui.full(); ++i)
                form_row(ui, keys[i], {.name = literal_text("Name"), .changed = i % 3 == 0, .resettable = true}, [&] {
                    if (i % 2 == 0)
                        values[i] = text_field(ui, "v", {.name = literal_text("Name"), .value = values[i]}).value;
                    else
                        toggle_switch(ui, "v", {.name = literal_text("Name")});
                });
        });
    });
    CHECK_MESSAGE(s.ui.errors().empty(), s.first_error());
    CHECK(s.has("a/999/control/v"));
    for (int frame = 0; frame < 3; ++frame) {
        const FrameNeed need = s.ui.next_frame(1.0 + frame, {s.width, s.height, s.scale});
        CHECK_FALSE(need.work);
        CHECK_FALSE(need.build);
        CHECK_FALSE(need.draw);
        CHECK(need.wakeIn < 0.0);
    }
    CHECK(builds == 1);
}

TEST_CASE("toolui widgets: a widget that is off takes no press, drag or key") {
    bool on = false, reset = false;
    std::string chosen = "a";
    float size = 0.0f;
    Stage s([&](Ui& ui) {
        const Text why = literal_text("Not now");
        on = toggle_switch(ui, "w", {.name = literal_text("Grid"), .enabled = false, .reason = why}).on;
        const std::vector<Choice> choices = {{"a", literal_text("A"), {}, true, {}},
                                             {"b", literal_text("B"), {}, true, {}}};
        chosen =
            segmented(ui, "g",
                      {.name = literal_text("G"), .choices = choices, .value = "a", .enabled = false, .reason = why})
                .value;
        reset =
            form_row(
                ui, "r",
                {.name = literal_text("Speed"), .changed = true, .resettable = true, .enabled = false, .reason = why},
                [&] { button(ui, "b", {.name = literal_text("Inside")}); })
                .reset;
        scroll_area(ui, "a",
                    {.name = literal_text("Log"),
                     .focusable = true,
                     .enabled = false,
                     .reason = why,
                     .layout = toolui_test::sized(200, 100)},
                    [&] {
                        for (int i = 0; i < 40; ++i) label(ui, std::to_string(i), {.text = literal_text("line")});
                    });
        size = splitter(
                   ui, "p", {.size = 200, .enabled = false, .reason = why, .layout = toolui_test::sized(600, 100)},
                   [&] { button(ui, "l", {.name = literal_text("Left")}); },
                   [&] { button(ui, "n", {.name = literal_text("Right")}); })
                   .size;
    });
    for (const char* id : {"w", "g/b", "r/control/b", "r/reset", "p/handle"}) {
        CAPTURE(id);
        CHECK_FALSE(s.at(id).enabled);
    }
    s.click_on("w");
    CHECK_FALSE(on);
    s.click_on("g/b");
    CHECK(chosen == "a");
    s.click_on("r/reset");
    CHECK_FALSE(reset);
    const fa::Vec2 handle = middle(s, "p/handle");
    s.drag(handle, {handle.x + 50, handle.y});
    CHECK(size == 200.0f);
    s.focus("p/handle");
    s.press(UiKey::Left);
    CHECK(size == 200.0f);
    s.focus("a");
    s.press(UiKey::Down);
    CHECK(s.ui.scroll_offset("test/a").y == 0.0f);
    CHECK(toolui_test::edits(s.ui).empty());
}

TEST_CASE("toolui widgets: long names in a form and a section at a narrow width are cut, not pushed out") {
    const char* const words = "A very long name of a property that cannot possibly fit in this column";
    Stage s([&](Ui& ui) {
        NodeDesc column;
        column.layout.width = 260;
        ui.open("c", column);
        section(ui, "s", {.name = literal_text(words)}, [&] {
            form_row(ui, "r", {.name = literal_text(words), .changed = true, .resettable = true},
                     [&] { text_field(ui, "f", {.name = literal_text("F")}); });
        });
        ui.close();
    });
    CHECK_MESSAGE(s.ui.errors().empty(), s.first_error());
    for (const char* id : {"c/s/header/text", "c/s/body/r/name", "c/s/body/r/control/f", "c/s/body/r/reset"}) {
        CAPTURE(id);
        const fa::Rect r = s.at(id).rect;
        CHECK(r.x + r.w <= 260.0f);
    }
}

TEST_CASE("toolui widgets: the tooltip of a section, a row and a splitter is on the part that is pointed at") {
    const std::string longName = "A name that is far too long for the column it is in, whatever the font";
    bool enabled = true;
    Stage s([&](Ui& ui) {
        const Text tip = literal_text("Tip"), why = literal_text("Locked");
        section(ui, "s", {.name = literal_text("Physics"), .tooltip = tip, .enabled = enabled, .reason = why},
                [&] { ui.leaf("content", toolui_test::button()); });
        form_row(ui, "short", {.name = literal_text("Mass"), .tooltip = tip, .enabled = enabled, .reason = why},
                 [&] { ui.leaf("control", toolui_test::button()); });
        form_row(ui, "long", {.name = literal_text(longName), .tooltip = tip},
                 [&] { ui.leaf("control", toolui_test::button()); });
        splitter(
            ui, "sp", {.tooltip = tip, .enabled = enabled, .reason = why, .layout = {.height = 60}},
            [&] { ui.leaf("a", toolui_test::button()); }, [&] { ui.leaf("b", toolui_test::button()); });
    });
    CHECK(told(s, "s/header") == "test/s/header: Tip");
    CHECK(told(s, "s/body/content") == "test/s/body/content: ");
    CHECK(told(s, "short/name") == "test/short/name: Tip");
    CHECK(told(s, "long/name") == "test/long/name: " + longName + "\nTip");
    CHECK(told(s, "sp/handle") == "test/sp/handle: Tip");
    enabled = false;
    s.frame();
    CHECK(told(s, "s/header") == "test/s/header: Locked");
    CHECK(told(s, "short/name") == "test/short/name: Locked");
    CHECK(told(s, "sp/handle") == "test/sp/handle: Locked");
}

TEST_CASE("toolui: the state that is kept is bounded, and never loses what the last build asked for") {
    toolui_test::Window w;
    const auto keep = [&](const std::string& prefix, std::size_t count) {
        w.build([&](Ui& ui) {
            for (std::size_t i = 0; i < count; ++i) ui.keep(prefix + std::to_string(i));
        });
    };
    keep("old", 3);
    keep("many", kMaxKept + 5);
    CHECK_FALSE(w.ui.has_state("old0"));
    CHECK(w.ui.has_state("many0"));
    CHECK(w.ui.has_state("many" + std::to_string(kMaxKept + 4)));
    keep("new", 2);
    CHECK(w.ui.has_state("new0"));
    CHECK(w.ui.has_state("new1"));
    std::size_t left = 0;
    for (std::size_t i = 0; i < kMaxKept + 5; ++i) left += w.ui.has_state("many" + std::to_string(i)) ? 1 : 0;
    CHECK(left == kMaxKept - 2);
}

TEST_CASE("toolui layout: the name of a form row with a menu takes the keyboard and the menu key") {
    for (const bool menu : {false, true}) {
        INFO(menu);
        Stage s([&](Ui& ui) {
            form_row(ui, "r", {.name = literal_text("Speed"), .menu = menu},
                     [&] { ui.leaf("v", toolui_test::box(40, 20)); });
        });
        CHECK(s.at("r/name").input.context == menu);
        CHECK(s.at("r/name").input.focus == menu);
    }
}
