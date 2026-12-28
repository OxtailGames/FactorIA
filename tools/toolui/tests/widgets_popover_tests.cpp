#include <string>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/menus.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

// A view (another owner's rectangle), a button with a popover and another with a sheet over the view.
struct PanelStage {
    bool popoverOpen = false, sheetOpen = false, anchorThere = true;
    int resets = 0, others = 0;
    Side side = Side::Right;
    Stage stage{[this](Ui& ui) { declare(ui); }};

    void declare(Ui& ui) {
        if (anchorThere) {
            ButtonProps camera;
            camera.name = literal_text("Camera");
            if (button(ui, "camera", camera).clicked) popoverOpen = true;
        }
        ButtonProps other;
        other.name = literal_text("Other");
        if (button(ui, "other", other).clicked) ++others;
        NodeDesc view = box(600, 400);
        view.input.foreign = true;
        view.input.click = view.input.focus = true;
        ui.leaf("view", view);
        if (popoverOpen) {
            PopoverProps props;
            props.name = literal_text("Camera");
            props.anchor = "test/camera";
            const PopoverResult r = popover(ui, "options", props, [&] {
                ButtonProps reset;
                reset.name = literal_text("Reset view");
                if (button(ui, "reset", reset).clicked) ++resets;
            });
            if (r.closed) popoverOpen = false;
        }
        if (sheetOpen) {
            SheetProps props;
            props.name = literal_text("Scene settings");
            props.over = "test/view";
            props.side = side;
            const PopoverResult r = sheet(ui, "settings", props, [&] {
                ButtonProps fog;
                fog.name = literal_text("Fog");
                button(ui, "fog", fog);
            });
            if (r.closed) sheetOpen = false;
        }
    }
    void show() {
        stage.ui.invalidate();
        stage.frame();
        stage.frame();
    }
};

}  // namespace

TEST_CASE("popover: it takes the keyboard, Escape closes it and gives it back") {
    PanelStage t;
    t.stage.frame();
    t.stage.focus("camera");
    t.stage.press(UiKey::Enter);
    t.show();
    REQUIRE(t.stage.has("options"));
    CHECK(t.stage.ui.focus() == "test/options");
    t.stage.press(UiKey::Tab);
    CHECK(t.stage.ui.focus() == "test/options/reset");
    t.stage.press(UiKey::Enter);
    t.show();
    CHECK(t.resets == 1);
    CHECK(t.popoverOpen);
    const Rect panel = t.stage.at("options").rect, anchor = t.stage.at("camera").rect;
    CHECK(panel.y >= anchor.y + anchor.h);
    t.stage.press(UiKey::Escape);
    t.show();
    CHECK_FALSE(t.stage.has("options"));
    CHECK(t.stage.ui.focus() == "test/camera");
}

TEST_CASE("popover: the repeats of the Escape that closed it are not the host's") {
    PanelStage t;
    t.stage.frame();
    t.stage.focus("camera");
    t.stage.press(UiKey::Enter);
    t.show();
    REQUIRE(t.stage.has("options"));
    CHECK(t.stage.ui.feed(InputEvent::key_down(UiKey::Escape)).used);
    CHECK(t.stage.ui.feed(InputEvent::key_down(UiKey::Escape, 0, 0.0, true)).used);  // before the build
    t.show();
    REQUIRE_FALSE(t.stage.has("options"));
    CHECK(t.stage.ui.feed(InputEvent::key_down(UiKey::Escape, 0, 0.0, true)).used);
    t.stage.ui.feed(InputEvent::key_up(UiKey::Escape));
    t.show();
    // A new press with nothing left to close is the host's, and so are its repeats.
    CHECK_FALSE(t.stage.ui.feed(InputEvent::key_down(UiKey::Escape)).used);
    CHECK_FALSE(t.stage.ui.feed(InputEvent::key_down(UiKey::Escape, 0, 0.0, true)).used);
}

TEST_CASE("popover: a press outside closes it and still lands; it goes with its anchor") {
    PanelStage t;
    t.stage.frame();
    t.stage.click_on("camera");
    t.show();
    REQUIRE(t.stage.has("options"));
    t.stage.click_on("other");
    t.show();
    CHECK(t.others == 1);
    CHECK_FALSE(t.stage.has("options"));

    t.stage.click_on("camera");
    t.show();
    REQUIRE(t.stage.has("options"));
    t.anchorThere = false;
    t.show();
    CHECK_FALSE(t.popoverOpen);
    CHECK_FALSE(t.stage.has("options"));
}

TEST_CASE("sheet: it follows the view it lies over in the same build, and asks for no frames of its own") {
    PanelStage t;
    t.stage.frame();
    t.sheetOpen = true;
    t.stage.ui.invalidate();
    t.stage.frame();
    REQUIRE(t.stage.has("settings"));
    const auto along_the_right = [&] {
        const Rect view = t.stage.at("view").rect, panel = t.stage.at("settings").rect;
        INFO("view " << describe(view) << " panel " << describe(panel));
        CHECK(panel.x + panel.w == view.x + view.w);
        CHECK(panel.y == view.y);
        CHECK(panel.h == view.h);
    };
    along_the_right();
    t.stage.width += 200;
    t.stage.height += 100;
    t.stage.frame();
    along_the_right();
}

TEST_CASE("sheet: along a side of the view, over it, closed by Escape or its X") {
    for (const Side side : {Side::Right, Side::Left, Side::Below, Side::Above}) {
        PanelStage t;
        t.side = side;
        t.stage.frame();
        t.sheetOpen = true;
        t.show();
        REQUIRE(t.stage.has("settings"));
        const Rect view = t.stage.at("view").rect, panel = t.stage.at("settings").rect;
        INFO("side " << int(side) << " view " << describe(view) << " panel " << describe(panel));
        const bool vertical = side == Side::Right || side == Side::Left;
        CHECK(panel.w == (vertical ? 320.0f : view.w));
        CHECK(panel.h == (vertical ? view.h : 320.0f));
        CHECK(panel.x == (side == Side::Right ? view.x + view.w - panel.w : view.x));
        CHECK(panel.y == (side == Side::Below ? view.y + view.h - panel.h : view.y));
        CHECK(t.stage.at("settings/head/close").name == "Close");
        const Rect title = t.stage.at("settings/head/title").rect, x = t.stage.at("settings/head/close").rect;
        CHECK(title.x < x.x);  // one line: the title and its X at the end
        CHECK(x.y < title.y + title.h);
        t.stage.click_on("other");  // what it does not cover keeps working
        t.show();
        CHECK(t.others == 1);
        CHECK(t.sheetOpen);
        t.stage.click_on("settings/body/fog");
        t.stage.press(UiKey::Escape);
        t.show();
        CHECK_FALSE(t.sheetOpen);
        t.sheetOpen = true;
        t.show();
        t.stage.click_on("settings/head/close");
        t.show();
        CHECK_FALSE(t.sheetOpen);
    }
}

TEST_CASE("over the game view: a popover lets the press through to it, a dialog keeps it") {
    PanelStage t;
    t.stage.frame();
    const auto press_view = [&] {
        const Rect view = t.stage.at("view").rect;
        const float x = view.x + view.w - 20.0f, y = view.y + view.h - 20.0f;
        t.stage.ui.feed(InputEvent::move(x, y));
        const InputResult down = t.stage.ui.feed(InputEvent::down(x, y));
        t.stage.ui.feed(InputEvent::up(x, y));
        t.show();
        return down;
    };
    CHECK(press_view().host);
    t.stage.click_on("camera");
    t.show();
    REQUIRE(t.stage.has("options"));
    CHECK(press_view().host);
    CHECK_FALSE(t.stage.has("options"));

    Dialogs dialogs;
    Stage stage([&](Ui& ui) {
        NodeDesc view = box(600, 400);
        view.input.foreign = true;
        view.input.click = view.input.focus = true;
        ui.leaf("view", view);
        dialogs.declare(ui);
    });
    dialogs.message("about", literal_text("About"), {});
    stage.frame();
    stage.frame();
    REQUIRE(stage.has("dialogs/about"));
    stage.ui.feed(InputEvent::move(5.0f, 5.0f));
    const InputResult down = stage.ui.feed(InputEvent::down(5.0f, 5.0f));
    stage.ui.feed(InputEvent::up(5.0f, 5.0f));
    CHECK_FALSE(down.host);
    const InputResult key = stage.ui.feed(InputEvent::key_down(UiKey::W));
    CHECK_FALSE(key.host);
    stage.frame();
    CHECK(stage.has("dialogs/about"));  // a press outside does not answer it
}

TEST_CASE("popover: its button closes it, whatever the frames between press and release") {
    bool open = false;
    Stage stage([&](Ui& ui) {
        ButtonProps camera;
        camera.name = literal_text("Camera");
        if (button(ui, "camera", camera).clicked) open = !open;
        if (open) {
            PopoverProps props;
            props.name = literal_text("Camera");
            props.anchor = "test/camera";
            if (popover(ui, "options", props, [&] {
                    ButtonProps reset;
                    reset.name = literal_text("Reset view");
                    button(ui, "reset", reset);
                }).closed)
                open = false;
        }
    });
    for (const bool between : {true, false}) {
        CAPTURE(between);
        stage.click_on("camera");
        stage.frame();
        REQUIRE(open);
        const Vec2 at = middle(stage, "camera");
        stage.ui.feed(InputEvent::move(at.x, at.y));
        stage.ui.feed(InputEvent::down(at.x, at.y));
        if (between) stage.frame();
        stage.ui.feed(InputEvent::up(at.x, at.y));
        stage.frame();
        stage.frame();
        CHECK_FALSE(open);
    }
}

TEST_CASE("popover: what does not fit scrolls, and it keeps a height over an anchor that takes the window") {
    bool tall = false;
    Stage stage([&](Ui& ui) {
        NodeDesc anchor = box(100, tall ? 120.0f : 24.0f);
        ui.leaf("anchor", anchor);
        PopoverProps props;
        props.name = literal_text("Many");
        props.anchor = "test/anchor";
        popover(ui, "options", props, [&] {
            for (int i = 0; i < 20; ++i) {
                ButtonProps one;
                one.name = literal_text("Button " + std::to_string(i));
                button(ui, "b" + std::to_string(i), one);
            }
        });
    });
    stage.width = 300;
    stage.height = 120;
    for (const bool full : {false, true}) {
        CAPTURE(full);
        tall = full;
        stage.ui.invalidate();
        stage.frame();
        stage.frame();
        const Node& panel = stage.at("options");
        CHECK(panel.rect.h >= 80.0f);
        CHECK(panel.rect.y >= 0.0f);
        CHECK(panel.rect.y + panel.rect.h <= 120.0f);
        CHECK(panel.contentSize.y > panel.rect.h);
        stage.focus("options");
        stage.press(UiKey::PageDown);
        stage.frame();
        CHECK(stage.ui.scroll_offset("test/options").y > 0.0f);
        stage.press(UiKey::Home);
        stage.frame();
        CHECK(stage.ui.scroll_offset("test/options").y == 0.0f);
        stage.focus("options/b19");
        stage.frame();
        stage.press(UiKey::Tab, mods::kShift);
        stage.frame();
        const Node& button = stage.at("options/b18");
        CHECK(button.rect.y >= stage.at("options").rect.y - 0.5f);
        CHECK(button.rect.y + button.rect.h <= stage.at("options").rect.y + stage.at("options").rect.h + 0.5f);
    }
}

TEST_CASE("popover: it opens at a point of the screen when it is given one") {
    Rect at{300.0f, 200.0f, 1.0f, 1.0f};
    Stage stage{[&](Ui& ui) {
        ui.leaf("anchor", box(40, 20));
        PopoverProps props;
        props.name = literal_text("Add");
        props.anchor = "test/anchor";
        props.side = Side::Below;
        props.at = at;
        popover(ui, "options", props, [&] { ui.leaf("row", box(80, 20)); });
    }};
    stage.frame();
    stage.frame();
    REQUIRE(stage.has("options"));
    const Rect panel = stage.at("options").rect;
    CHECK(panel.x == doctest::Approx(at.x).epsilon(0.02));
    CHECK(panel.y >= at.y);
    CHECK(panel.y < at.y + 20.0f);
}
