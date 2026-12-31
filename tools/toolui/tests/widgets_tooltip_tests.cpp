#include <string>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

// Two buttons with something to say, one with nothing, and a text too long for its room.
struct TipStage {
    Vec2 corner{0.0f, 0.0f};  // where the first button stands
    Stage stage{[this](Ui& ui) { declare(ui); }};

    void declare(Ui& ui) {
        NodeDesc space;
        space.layout.height = corner.y;
        ui.leaf("space", space);
        Layout row;
        row.align = Align::Start;
        row.direction = Direction::Row;
        NodeDesc bar;
        bar.layout = row;
        ui.open("bar", bar);
        NodeDesc indent = box(corner.x, 1.0f);
        ui.leaf("indent", indent);
        NodeDesc save = button(80, 24);
        save.name = literal_text("Save");
        save.tooltip = literal_text("Writes the scene to its file.");
        save.input.hover = true;
        save.input.shortcut = parse_shortcut("Mod+S").value();
        ui.leaf("save", save);
        NodeDesc off = button(80, 24);
        off.name = literal_text("Undo");
        off.enabled = false;
        off.reason = literal_text("There is nothing to undo.");
        off.input.hover = true;
        ui.leaf("undo", off);
        NodeDesc plain = button(80, 24);
        plain.input.hover = true;
        ui.leaf("plain", plain);
        ui.close();
        tooltip_layer(ui);
    }

    void point(const std::string& id) {
        const Vec2 at = middle(stage, id);
        stage.ui.feed(InputEvent::move(at.x, at.y, stage.ui.now()));
        stage.frame();
    }
    void wait(double seconds) {
        stage.ui.next_frame(stage.ui.now() + seconds, {stage.width, stage.height, stage.scale});
        stage.frame();
        stage.frame();
    }
    bool shown() { return stage.has("tooltip"); }
    std::string text(const std::string& part) {
        return stage.has("tooltip/" + part) ? stage.at("tooltip/" + part).text : "";
    }
};

bool overlap(const Rect& a, const Rect& b) {
    return a.x < b.x + b.w && a.x + a.w > b.x && a.y < b.y + b.h && a.y + a.h > b.y;
}

}  // namespace

TEST_CASE("tooltip: after a rest it names the thing, its shortcut and what it does, and the next one at once") {
    TipStage t;
    t.point("bar/save");
    CHECK_FALSE(t.shown());
    t.wait(0.2);
    CHECK_FALSE(t.shown());
    t.wait(0.4);
    REQUIRE(t.shown());
    const std::string keys = t.stage.ui.input_settings().mac ? "Cmd+S" : "Ctrl+S";
    CHECK(t.text("name") == "Save   " + keys);
    CHECK(t.text("why") == "Writes the scene to its file.");
    CHECK(t.stage.at("tooltip").role == Role::Tooltip);
    CHECK_FALSE(overlap(t.stage.at("tooltip").rect, t.stage.at("bar/save").rect));

    t.point("bar/undo");
    REQUIRE(t.shown());
    CHECK(t.text("name") == "Undo");
    CHECK(t.text("why") == "There is nothing to undo.");

    t.point("bar/plain");  // nothing to add to its own name
    CHECK_FALSE(t.shown());
    t.wait(1.0);
    CHECK_FALSE(t.shown());
    t.point("bar/save");  // long after the last one: it waits again
    CHECK_FALSE(t.shown());
}

TEST_CASE("tooltip: none while a button is held, nor again on what was pressed") {
    TipStage t;
    t.point("bar/save");
    t.wait(1.0);
    REQUIRE(t.shown());
    const Vec2 at = middle(t.stage, "bar/save");
    t.stage.ui.feed(InputEvent::down(at.x, at.y, t.stage.ui.now()));
    t.stage.frame();
    CHECK_FALSE(t.shown());
    t.wait(1.0);
    CHECK_FALSE(t.shown());
    t.stage.ui.feed(InputEvent::up(at.x, at.y, t.stage.ui.now()));
    t.stage.frame();
    t.wait(1.0);
    CHECK_FALSE(t.shown());
    t.point("bar/undo");
    t.point("bar/save");
    t.wait(1.0);
    CHECK(t.shown());
}

TEST_CASE("tooltip: the keyboard gets it too") {
    TipStage t;
    t.stage.press(UiKey::Tab);
    REQUIRE(t.stage.ui.focus() == "test/bar/save");
    t.stage.frame();
    CHECK_FALSE(t.shown());
    t.wait(1.0);
    REQUIRE(t.shown());
    CHECK(t.text("why") == "Writes the scene to its file.");
    t.stage.press(UiKey::Enter);
    t.stage.frame();
    CHECK_FALSE(t.shown());
}

TEST_CASE("tooltip: at every edge and corner of a small window it stays inside and off the thing") {
    TipStage t;
    t.stage.width = 320;
    t.stage.height = 160;
    for (const float x : {0.0f, 110.0f, 240.0f})
        for (const float y : {0.0f, 68.0f, 136.0f}) {
            t.corner = {x, y};
            t.stage.frame();
            t.stage.ui.feed(InputEvent::move(319.0f, 100.0f, t.stage.ui.now()));
            t.stage.frame();
            t.point("bar/save");
            t.wait(1.0);
            REQUIRE(t.shown());
            const Rect tip = t.stage.at("tooltip").rect, of = t.stage.at("bar/save").rect;
            INFO("button at " << x << "," << y << ": tooltip " << describe(tip));
            CHECK(tip.x >= 0.0f);
            CHECK(tip.y >= 0.0f);
            CHECK(tip.x + tip.w <= 320.0f);
            CHECK(tip.y + tip.h <= 160.0f);
            CHECK(tip.h > 0.0f);
            CHECK_FALSE(overlap(tip, of));
        }
}

TEST_CASE("tooltip: a text that was cut is told whole") {
    Stage stage([](Ui& ui) {
        NodeDesc name = box(60, 24);
        name.kind = "text";
        name.text = literal_text("a_name_that_does_not_fit_in_its_room.png");
        name.decor.tip = true;
        ui.leaf("name", name);
        tooltip_layer(ui);
    });
    const Vec2 at = middle(stage, "name");
    stage.ui.feed(InputEvent::move(at.x, at.y));
    stage.frame();
    stage.ui.next_frame(2.0, {800, 600, 1.0f});
    stage.frame();
    REQUIRE(stage.has("tooltip"));
    CHECK(stage.at("tooltip/name").text == "a_name_that_does_not_fit_in_its_room.png");  // once, not twice
    CHECK_FALSE(stage.has("tooltip/why"));
}

TEST_CASE("tooltip: a button, a drop-down and a row tell whole a text that was cut inside them") {
    const std::string longer = "a_name_that_does_not_fit_in_its_room.png";
    std::vector<DropOption> options(1);
    options[0].key = "a";
    options[0].name = literal_text(longer);
    Stage stage([&](Ui& ui) {
        ButtonProps save;
        save.name = literal_text(longer);
        save.layout.width = 80.0f;
        button(ui, "button", save);
        DropDownProps drop;
        drop.name = literal_text("File");
        drop.options = options;
        drop.value = "a";
        drop.layout.width = 80.0f;
        drop_down(ui, "drop", drop);
        NodeDesc row = box(80, 24);
        row.input.hover = row.input.click = true;
        row.layout.direction = Direction::Row;
        ui.open("row", row);
        NodeDesc name = box(60, 24);
        name.kind = "text";
        name.text = literal_text(longer);
        ui.leaf("name", name);
        ui.close();
        tooltip_layer(ui);
    });
    const auto rest_on = [&](const std::string& id) {
        const Vec2 at = middle(stage, id);
        stage.ui.feed(InputEvent::move(at.x, at.y, stage.ui.now()));
        stage.frame();
        stage.ui.next_frame(stage.ui.now() + 2.0, {800, 600, 1.0f});
        stage.frame();
        stage.frame();
    };
    rest_on("button");
    REQUIRE(stage.has("tooltip"));
    CHECK(stage.at("tooltip/name").text == longer);
    rest_on("drop");
    REQUIRE(stage.has("tooltip"));
    CHECK(stage.at("tooltip/why").text == longer);
    rest_on("row");
    REQUIRE(stage.has("tooltip"));
    CHECK(stage.at("tooltip/why").text == longer);
}

TEST_CASE("tooltip: a panel is not told by a text cut inside it") {
    Stage stage([](Ui& ui) {
        NodeDesc panel = box(200, 100);
        panel.kind = "panel";
        panel.input.focus = panel.input.hover = true;
        panel.layout.scroll = ScrollAxis::Y;
        ui.open("panel", panel);
        NodeDesc name = box(60, 24);
        name.kind = "text";
        name.text = literal_text("a_name_that_does_not_fit_in_its_room.png");
        name.decor.tip = true;
        ui.leaf("name", name);
        ui.close();
        tooltip_layer(ui);
    });
    const Rect r = stage.at("panel").rect;
    stage.ui.feed(InputEvent::move(r.x + r.w - 20.0f, r.y + r.h - 20.0f));
    stage.frame();
    stage.ui.next_frame(2.0, {800, 600, 1.0f});
    stage.frame();
    CHECK_FALSE(stage.has("tooltip"));
}

TEST_CASE("tooltip: of an item of a submenu, and of a row of a drop-down inside a dialog") {
    menus::Item scene = menus::action("Scene", [] {});
    scene.tooltip = "Opens the last scene.";
    const std::vector<menus::Item> items{menus::submenu("Recent", {scene})};
    std::vector<DropOption> options(2);
    options[0].key = "low";
    options[0].name = literal_text("Low");
    options[1].key = "high";
    options[1].name = literal_text("High");
    options[1].tooltip = literal_text("Needs a graphics card.");
    Dialogs dialogs;
    Stage stage([&](Ui& ui) {
        MenuButtonProps file;
        file.name = literal_text("File");
        file.items = items;
        menu_button(ui, "file", file);
        dialogs.declare(ui);
        tooltip_layer(ui);
    });
    const auto rest_on = [&](const std::string& id) {
        const Vec2 at = middle(stage, id);
        stage.ui.feed(InputEvent::move(at.x, at.y, stage.ui.now()));
        stage.frame();
        stage.ui.next_frame(stage.ui.now() + 1.0, {800, 600, 1.0f});
        stage.frame();
        stage.frame();
    };
    stage.focus("file");
    stage.press(UiKey::Enter);
    stage.frame();
    stage.press(UiKey::Right);
    stage.frame();
    rest_on("file.menu/sub:Recent/list/Scene");
    REQUIRE(stage.has("tooltip"));
    CHECK(stage.at("tooltip/why").text == "Opens the last scene.");
    CHECK(stage.at("tooltip").order > stage.at("file.menu/sub:Recent/list/Scene").order);
    CHECK(stage.ui.errors().empty());
    stage.press(UiKey::Escape);
    stage.press(UiKey::Escape);

    Dialogs::Request request;
    request.id = "settings";
    request.props.title = literal_text("Settings");
    request.props.buttons.push_back({"ok", literal_text("OK"), true});
    request.body = [&](Ui& ui, DialogResult&) {
        DropDownProps props;
        props.name = literal_text("Quality");
        props.options = options;
        props.value = "low";
        drop_down(ui, "quality", props);
    };
    dialogs.push(std::move(request));
    stage.ui.invalidate();
    stage.frame();
    stage.frame();
    REQUIRE(stage.has("dialogs/settings/body/content/quality"));
    stage.click_on("dialogs/settings/body/content/quality");
    stage.frame();
    const std::string row = "dialogs/settings/body/content/quality.list/rows/o:high";
    REQUIRE(stage.has(row));
    rest_on(row);
    REQUIRE(stage.has("tooltip"));
    CHECK(stage.at("tooltip/why").text == "Needs a graphics card.");
    CHECK(stage.at("tooltip").order > stage.at(row).order);
    CHECK(stage.ui.errors().empty());
}

TEST_CASE("tooltip: a scroll area the keyboard cannot be on still says its tooltip") {
    Stage s([](Ui& ui) {
        scroll_area(ui, "log", {.name = literal_text("Log"), .tooltip = literal_text("What the game said.")},
                    [&] { button(ui, "b", {.name = literal_text("Clear")}); });
        tooltip_layer(ui);
    });
    const Rect area = s.at("log").rect;
    s.ui.feed(InputEvent::move(area.x + area.w * 0.5f, area.y + area.h - 4.0f, s.ui.now()));
    s.frame();
    s.ui.next_frame(s.ui.now() + 2.0, {s.width, s.height, s.scale});
    s.frame();
    s.frame();
    CHECK(s.has("tooltip"));
}
