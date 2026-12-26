// What the overlays cost: an open one that nothing happens to asks for no frame, a pending delay asks for one wake-up,
// and a list costs the rows in sight, however long it is. Counts, never times.
#include <cstdint>
#include <string>
#include <vector>

#include "fa/toolui/widgets/menus.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

struct Asked {
    int builds = 0;  // frames the window was built for
    int wakes = 0;   // times it asked to be woken later, and was
    bool still = false;
};

// The host's loop with nothing happening, until the window asks for nothing more.
Asked run(Stage& s) {
    Asked out;
    double now = s.ui.now();
    for (int i = 0; i < 200 && !out.still; ++i) {
        const FrameNeed need = s.ui.next_frame(now, {s.width, s.height, s.scale});
        if (need.build) {
            s.frame();
            ++out.builds;
            now += 1.0 / 60.0;
        } else if (need.wakeIn >= 0.0) {
            now += need.wakeIn + 1e-6;
            ++out.wakes;
        } else {
            out.still = true;
        }
    }
    return out;
}

// Settles, then an hour passes: no frame and no wake-up.
void check_still(Stage& s, const char* what) {
    CAPTURE(what);
    CHECK(run(s).still);
    const FrameNeed later = s.ui.next_frame(s.ui.now() + 3600.0, {s.width, s.height, s.scale});
    CHECK_FALSE(later.build);
    CHECK_FALSE(later.draw);
    CHECK(later.wakeIn < 0.0);
}

void point(Stage& s, const std::string& id) {
    const Vec2 at = middle(s, id);
    s.ui.feed(InputEvent::move(at.x, at.y, s.ui.now()));
}

std::vector<DropOption> numbered(int count) {
    std::vector<DropOption> out(static_cast<std::size_t>(count));
    for (int i = 0; i < count; ++i) {
        out[std::size_t(i)].key = "k" + std::to_string(i);
        out[std::size_t(i)].name = literal_text("Option " + std::to_string(i));
    }
    return out;
}

}  // namespace

TEST_CASE("speed: an open menu, submenu and tooltip ask for no frame, and a delay for one wake-up") {
    menus::Item scene = menus::action("Scene", [] {});
    scene.tooltip = "Opens the last scene.";
    const std::vector<menus::Item> items{menus::submenu("Recent", {scene}), menus::action("Tools", [] {})};
    Stage stage([&](Ui& ui) {
        MenuButtonProps file;
        file.name = literal_text("File");
        file.items = items;
        menu_button(ui, "file", file);
        tooltip_layer(ui);
    });
    stage.focus("file");
    stage.press(UiKey::Enter);
    stage.frame();
    check_still(stage, "menu");

    point(stage, "file.menu/list/Recent");  // the submenu opens after a rest
    const Asked submenu = run(stage);
    CHECK(submenu.wakes == 1);
    REQUIRE(stage.has("file.menu/sub:Recent"));
    check_still(stage, "submenu");

    point(stage, "file.menu/sub:Recent/list/Scene");  // and so does the tooltip
    const Asked tip = run(stage);
    CHECK(tip.wakes == 1);
    REQUIRE(stage.has("tooltip"));
    check_still(stage, "tooltip");
}

TEST_CASE("speed: an open drop-down, search, dialog, popover and sheet ask for no frame") {
    const std::vector<DropOption> few = numbered(3), many = numbered(50);
    std::vector<SearchEntry> entries(3);
    for (int i = 0; i < 3; ++i) {
        entries[std::size_t(i)].key = "e" + std::to_string(i);
        entries[std::size_t(i)].name = literal_text("Entry " + std::to_string(i));
    }
    Dialogs dialogs;
    bool popoverOpen = false, sheetOpen = false;
    Stage stage([&](Ui& ui) {
        DropDownProps drop;
        drop.name = literal_text("Few");
        drop.options = few;
        drop.value = "k0";
        drop_down(ui, "few", drop);
        drop.name = literal_text("Many");
        drop.options = many;
        drop_down(ui, "many", drop);
        SearchBoxProps search;
        search.name = literal_text("Find");
        search.entries = entries;
        search_box(ui, "find", search);
        if (popoverOpen) {
            PopoverProps props;
            props.name = literal_text("Options");
            props.anchor = "test/few";
            popover(ui, "options", props, [] {});
        }
        if (sheetOpen) {
            SheetProps props;
            props.name = literal_text("Settings");
            props.over = "test/few";
            sheet(ui, "settings", props, [] {});
        }
        dialogs.declare(ui);
    });
    check_still(stage, "closed");

    for (const char* drop : {"few", "many"}) {
        stage.click_on(drop);
        stage.frame();
        REQUIRE(stage.has(std::string(drop) + ".list"));
        check_still(stage, drop);
        stage.press(UiKey::Escape);
        stage.frame();
        REQUIRE_FALSE(stage.has(std::string(drop) + ".list"));
    }
    stage.focus("find");
    stage.type("entry");
    REQUIRE(stage.has("find.results"));
    check_still(stage, "search");
    stage.press(UiKey::Escape);
    stage.frame();

    popoverOpen = true;
    stage.ui.invalidate();
    stage.frame();
    REQUIRE(stage.has("options"));
    check_still(stage, "popover");
    popoverOpen = false;
    sheetOpen = true;
    stage.ui.invalidate();
    stage.frame();
    REQUIRE(stage.has("settings"));
    check_still(stage, "sheet");
    sheetOpen = false;

    dialogs.confirm("leave", literal_text("Leave?"), {}, literal_text("Leave"), [](bool) {});
    stage.ui.invalidate();
    stage.frame();
    REQUIRE(stage.has("dialogs/leave"));
    check_still(stage, "dialog");
}

TEST_CASE("speed: a drop-down and a search box cost the same with 50 options and with 5,000") {
    struct Cost {
        std::uint64_t closed = 0, still = 0, step = 0;  // rows read by one build
        std::size_t nodes = 0;
    };
    const auto measure = [](int count, bool searchBox) {
        const std::vector<DropOption> options = numbered(count);
        std::vector<SearchEntry> entries(static_cast<std::size_t>(count));
        for (int i = 0; i < count; ++i) {
            entries[std::size_t(i)].key = "k" + std::to_string(i);
            entries[std::size_t(i)].name = literal_text("Option " + std::to_string(i));
        }
        std::string value = "k0";
        Stage stage([&](Ui& ui) {
            if (searchBox) {
                SearchBoxProps props;
                props.name = literal_text("Find");
                props.entries = entries;
                props.revision = 1;
                search_box(ui, "box", props);
            } else {
                DropDownProps props;
                props.name = literal_text("Quality");
                props.options = options;
                props.revision = 1;
                props.value = value;
                const DropDownResult r = drop_down(ui, "box", props);
                if (r.changed) value = r.value;
            }
        });
        const std::string rows = searchBox ? "box.results" : "box.list";
        const auto build = [&] {
            const std::uint64_t before = stage.ui.work();
            stage.ui.invalidate();
            stage.frame();
            return stage.ui.work() - before;
        };
        Cost cost;
        run(stage);
        cost.closed = build();
        if (searchBox) {
            stage.focus("box");
            stage.type("option");
        } else {
            stage.click_on("box");
        }
        stage.frame();
        REQUIRE(stage.has(rows));
        run(stage);
        cost.still = build();
        cost.nodes = stage.ui.nodes().size();
        const std::uint64_t before = stage.ui.work();
        stage.press(UiKey::Down);
        cost.step = stage.ui.work() - before;
        CHECK(stage.ui.errors().empty());
        return cost;
    };
    for (const bool searchBox : {false, true}) {
        CAPTURE(searchBox);
        const Cost small = measure(50, searchBox), huge = measure(5000, searchBox);
        MESSAGE((searchBox ? "search box" : "drop-down"), ": rows read by a build closed ", huge.closed, ", open ",
                huge.still, ", with a Down ", huge.step, "; nodes ", huge.nodes);
        CHECK(small.closed == huge.closed);
        CHECK(small.still == huge.still);
        CHECK(small.step == huge.step);
        CHECK(small.nodes == huge.nodes);
        CHECK(huge.still <= 50);
    }
}
