#include <random>
#include <vector>

#include "dock_test_support.h"
#include "fa/toolui/theme.h"

using namespace dock_test;

namespace {

DockMetrics window(int width, int height, float scale = 1.0f) {
    return {width, height, scale, px(8.0f, scale), px(24.0f, scale)};
}

std::uint32_t group_id(const DockLayout& layout, const char* panelId) {
    const DockNode* group = layout.group_of(panelId);
    REQUIRE(group);
    return group->id;
}

}  // namespace

TEST_CASE("dock: a project starts with the scene and the right panel, and panels open in their places") {
    const PanelRegistry registry = panels();
    DockLayout layout = DockLayout::standard(registry);
    CHECK(tabs_of(layout) == Tabs{{"viewport", ""}, {"hierarchy", ""}});
    DockShown shown = check_invariants(layout, registry, window(1400, 900));
    CHECK(shown_group(shown, "viewport")->rect.x == 0);
    CHECK(shown_group(shown, "hierarchy")->rect.x == 1100);
    CHECK(shown_group(shown, "hierarchy")->rect.width == 300);

    REQUIRE(layout.open(registry, "inspector"));
    REQUIRE(layout.open(registry, "project"));
    REQUIRE(layout.open(registry, "console"));
    REQUIRE(layout.open(registry, "profiler"));  // the same place: a tab beside the console
    REQUIRE(layout.open(registry, "ai"));
    REQUIRE(layout.open(registry, "code"));
    REQUIRE(layout.open(registry, "image", "art/a.png"));
    REQUIRE(layout.open(registry, "image", "art/b.png"));
    CHECK_FALSE(layout.open(registry, "nothing"));
    shown = check_invariants(layout, registry, window(1600, 1000));
    const DockShown* scene = shown_group(shown, "viewport");
    CHECK(shown_group(shown, "project")->rect.x == 0);
    CHECK(shown_group(shown, "code")->rect.x + shown_group(shown, "code")->rect.width + 8 == scene->rect.x);
    CHECK(shown_group(shown, "console")->rect.y == scene->rect.y + scene->rect.height + 8);
    CHECK(shown_group(shown, "console") == shown_group(shown, "profiler"));
    CHECK(shown_group(shown, "inspector")->rect.y > shown_group(shown, "hierarchy")->rect.y);
    CHECK(shown_group(shown, "inspector")->rect.x == shown_group(shown, "hierarchy")->rect.x);
    CHECK(shown_group(shown, "ai") == shown_group(shown, "hierarchy"));
    CHECK(scene->tabs.size() == 3);  // the scene and two images
    CHECK(scene->tabs[std::size_t(scene->active)]->file == "art/b.png");
    // Opening one that is open brings it to the front and opens no other.
    const std::size_t count = layout.tabs().size();
    REQUIRE(layout.open(registry, "hierarchy"));
    CHECK(layout.tabs().size() == count);
    CHECK(layout.group_of("hierarchy")->tabs[std::size_t(layout.group_of("hierarchy")->active)].panel == "hierarchy");
}

TEST_CASE("dock: closing runs the side effects, keeps unsaved work and never closes the scene") {
    PanelRegistry registry = panels();
    std::vector<std::string> closed;
    bool unsaved = true;
    PanelDef sheet = panel("sheet", DockPlace::Bottom);
    sheet.perFile = true;
    sheet.canClose = [&](const std::string&) { return !unsaved; };
    sheet.onClose = [&](const std::string& file) { closed.push_back(file); };
    REQUIRE(registry.add(sheet));
    CHECK_FALSE(registry.add(sheet));
    CHECK_FALSE(registry.add(panel("", DockPlace::Left)));

    DockLayout layout = DockLayout::standard(registry);
    REQUIRE(layout.open(registry, "sheet", "a.csv"));
    CHECK(layout.close(registry, "viewport") == DockClose::Permanent);
    CHECK(layout.close(registry, "console") == DockClose::NotOpen);
    CHECK(layout.close(registry, "sheet", "a.csv") == DockClose::Refused);
    CHECK(closed.empty());
    // A reset keeps what cannot be closed.
    layout.reset(registry);
    CHECK(layout.contains("sheet", "a.csv"));
    CHECK(closed.empty());
    unsaved = false;
    CHECK(layout.close(registry, "sheet", "a.csv") == DockClose::Closed);
    CHECK(closed == std::vector<std::string>{"a.csv"});
    REQUIRE(layout.open(registry, "sheet", "b.csv"));
    unsaved = true;
    CHECK(layout.close(registry, "sheet", "b.csv", true) == DockClose::Closed);  // the person said so
    CHECK(closed.back() == "b.csv");
    REQUIRE(layout.open(registry, "sheet", "c.csv"));
    unsaved = false;
    layout.reset(registry);
    CHECK(closed.back() == "c.csv");
    CHECK(layout == DockLayout::standard(registry));
    check_invariants(layout, registry, window(1000, 700));
}

TEST_CASE("dock: a tab moves to another group or to a side of one") {
    const PanelRegistry registry = panels();
    DockLayout layout = DockLayout::standard(registry);
    REQUIRE(layout.open(registry, "console"));
    REQUIRE(layout.open(registry, "profiler"));
    const DockMetrics m = window(1600, 1000);
    // The only tab of a group to a side of it says nothing, and the scene does not move.
    CHECK_FALSE(layout.move(registry, "hierarchy", "", {group_id(layout, "hierarchy"), DockZone::Left}));
    CHECK_FALSE(layout.move(registry, "viewport", "", {group_id(layout, "hierarchy"), DockZone::Into}));
    CHECK_FALSE(layout.move(registry, "hierarchy", "", {999999u, DockZone::Into}));
    CHECK_FALSE(layout.move(registry, "hierarchy", "", {0, DockZone::Into}));
    // Into a group, before its first tab.
    REQUIRE(layout.move(registry, "hierarchy", "", {group_id(layout, "console"), DockZone::Into, 0}));
    CHECK(layout.group_of("hierarchy")->tabs.front().panel == "hierarchy");
    CHECK(layout.group_of("hierarchy") == layout.group_of("console"));
    check_invariants(layout, registry, m);
    // Reorder within the group.
    REQUIRE(layout.move(registry, "hierarchy", "", {group_id(layout, "console"), DockZone::Into, -1}));
    CHECK(layout.group_of("hierarchy")->tabs.back().panel == "hierarchy");
    // Out to a side of its own group, and to the edge of the whole dock.
    REQUIRE(layout.move(registry, "hierarchy", "", {group_id(layout, "console"), DockZone::Right}));
    DockShown shown = check_invariants(layout, registry, m);
    CHECK(shown_group(shown, "hierarchy")->rect.y == shown_group(shown, "console")->rect.y);
    CHECK(shown_group(shown, "hierarchy")->rect.x > shown_group(shown, "console")->rect.x);
    REQUIRE(layout.move(registry, "profiler", "", {0, DockZone::Left}));
    shown = check_invariants(layout, registry, m);
    CHECK(shown_group(shown, "profiler")->rect.x == 0);
    CHECK(shown_group(shown, "profiler")->rect.height == m.height);
    REQUIRE(layout.move(registry, "profiler", "", {group_id(layout, "viewport"), DockZone::Top}));
    shown = check_invariants(layout, registry, m);
    CHECK(shown_group(shown, "profiler")->rect.y < shown_group(shown, "viewport")->rect.y);
    REQUIRE(layout.move(registry, "profiler", "", {group_id(layout, "viewport"), DockZone::Into}));
    CHECK(layout.group_of("profiler")->centre);
    check_invariants(layout, registry, m);
}

TEST_CASE("dock: a splitter keeps the minimum sizes and changes only what is beside it") {
    const PanelRegistry registry = panels();
    DockLayout layout = DockLayout::standard(registry);
    REQUIRE(layout.open(registry, "project"));
    const DockMetrics m = window(1600, 900);
    DockShown shown = check_invariants(layout, registry, m);
    REQUIRE(shown.children.size() == 3);
    CHECK(move_handle(shown, 0, -10000).first == shown.mins[0]);
    // The part with the centre is not made shorter than what is comfortable for it.
    CHECK(shown.flex == 1);
    CHECK(shown.comfort > shown.mins[1]);
    CHECK(move_handle(shown, 0, 10000).second == shown.comfort);
    CHECK(move_handle(shown, 1, -10000).first == shown.comfort);
    CHECK(move_handle(shown, 7, 5) == std::pair<int, int>{0, 0});
    const int left = shown.children[0].rect.width;
    REQUIRE(layout.set_sizes(handle_sizes(shown, 0, move_handle(shown, 0, 50), 1.0f)));
    shown = check_invariants(layout, registry, m);
    CHECK(shown.children[0].rect.width == left + 50);
    CHECK(shown.children[2].rect.width == 300);
    // At another scale the lengths are the same in logical units.
    const DockShown twice = check_invariants(layout, registry, window(3200, 1800, 2.0f));
    CHECK(twice.children[0].rect.width == 2 * (left + 50));
}

TEST_CASE("dock: beside the centre only the side is written, and without it the two share what they asked for") {
    const PanelRegistry registry = panels();
    DockLayout layout = DockLayout::standard(registry);
    for (const char* id : {"project", "inspector", "console"}) REQUIRE(layout.open(registry, id));
    REQUIRE(layout.move(registry, "console", "", {group_id(layout, "inspector"), DockZone::Bottom}));
    const DockMetrics m = window(1600, 900);
    DockShown shown = check_invariants(layout, registry, m);
    REQUIRE(shown.children.size() == 3);
    CHECK(handle_sizes(shown, 0, move_handle(shown, 0, 50), 1.0f).size() == 1);
    CHECK(handle_sizes(shown, 1, move_handle(shown, 1, 50), 1.0f).size() == 1);

    const DockShown column = shown.children[2];
    REQUIRE(column.children.size() == 3);
    CHECK(column.flex < 0);
    const auto sizes = handle_sizes(column, 0, move_handle(column, 0, 40), 1.0f);
    CHECK(sizes.size() == 2);
    REQUIRE(layout.set_sizes(sizes));
    shown = check_invariants(layout, registry, m);
    const DockShown& after = shown.children[2];
    CHECK(std::abs(after.children[0].rect.height - column.children[0].rect.height - 40) <= 1);
    CHECK(std::abs(after.children[1].rect.height - column.children[1].rect.height + 40) <= 1);
    CHECK(std::abs(after.children[2].rect.height - column.children[2].rect.height) <= 1);
}

TEST_CASE("dock: a panel moved in another window stays there, and no drop makes a tree too deep") {
    const PanelRegistry registry = panels();
    DockLayout layout = DockLayout::standard(registry);
    REQUIRE(layout.open(registry, "console"));
    std::vector<DockWindow> windows = layout.windows();
    DockWindow second;
    second.root.tabs.push_back({"ai", "", {}, 0});
    windows.push_back(std::move(second));
    layout.adopt(std::move(windows), registry);
    REQUIRE(layout.windows().size() == 2);
    REQUIRE(layout.move(registry, "console", "", {group_id(layout, "ai"), DockZone::Right}));
    CHECK(layout.contains("console"));
    CHECK(layout.windows()[1].root.children.size() == 2);

    // Splits inside each other, as deep as a drop may make them.
    for (const int levels : {kMaxDockDepth - 1, kMaxDockDepth - 2}) {
        CAPTURE(levels);
        DockNode tree;
        tree.tabs.push_back({"viewport", "", {}, 0});
        tree.centre = true;
        for (int i = levels - 1; i >= 0; --i) {
            DockNode split, group;
            split.kind = i % 2 ? DockNode::Kind::Column : DockNode::Kind::Row;
            group.tabs.push_back({"table", std::to_string(i), {}, 0});
            split.children.push_back(std::move(group));
            split.children.push_back(std::move(tree));
            tree = std::move(split);
        }
        DockWindow window;
        window.root = std::move(tree);
        DockLayout deep;
        deep.adopt({std::move(window)}, registry);
        const bool fits = levels < kMaxDockDepth - 1;
        CHECK(deep.move(registry, "table", "0", {0, DockZone::Top}) == fits);
        CHECK(deep.contains("table", "0"));
    }
}

TEST_CASE("dock: an id with a mark of the tree is refused, and a moved panel is not shown alone") {
    PanelRegistry registry = panels();
    for (const char* id : {"tools/bake", "50%", "a@b", "\xff"}) {
        CAPTURE(id);
        const auto added = registry.add(panel(id, DockPlace::Left));
        REQUIRE_FALSE(added);
        CHECK_FALSE(added.error().hint.empty());
    }
    CHECK(registry.add(panel("tools.bake", DockPlace::Left)));

    DockLayout layout = DockLayout::standard(registry);
    REQUIRE(layout.open(registry, "console"));
    const std::uint64_t serial = layout.serial();
    REQUIRE(layout.maximize("console"));
    CHECK(layout.serial() != serial);
    REQUIRE(layout.move(registry, "console", "", {0, DockZone::Left}));
    CHECK_FALSE(layout.maximized());

    const DockLayout copy = layout;
    CHECK(copy == layout);
    CHECK(copy.serial() != layout.serial());
}

TEST_CASE("dock: a reset goes on when the question to a panel closes another") {
    PanelRegistry registry = panels();
    DockLayout layout;
    PanelDef sheet = panel("sheet", DockPlace::Bottom);
    sheet.canClose = [&](const std::string&) {
        layout.close(registry, "console");
        layout.close(registry, "profiler");
        return true;
    };
    int ended = 0;  // the side effects of closing: once for each panel
    PanelDef first = panel("first", DockPlace::Bottom);
    first.onClose = [&](const std::string&) { ++ended; };
    REQUIRE(registry.add(sheet));
    REQUIRE(registry.add(first));
    layout = DockLayout::standard(registry);
    for (const char* id : {"first", "sheet", "console", "profiler", "project"}) REQUIRE(layout.open(registry, id));
    layout.reset(registry);
    CHECK(layout == DockLayout::standard(registry));
    CHECK(ended == 1);

    // One that the new layout has too: closed by the question, it does not come back.
    for (const char* id : {"sheet", "console", "project"}) REQUIRE(layout.open(registry, id));
    DockLayout wanted = DockLayout::standard(registry);
    for (const char* id : {"console", "project"}) REQUIRE(wanted.open(registry, id));
    layout.replace(registry, wanted);
    CHECK_FALSE(layout.contains("sheet"));
    CHECK_FALSE(layout.contains("console"));
    CHECK(layout.contains("project"));
}

TEST_CASE("dock: a smaller window takes from the sides, then from the centre, then makes tabs; larger returns") {
    const PanelRegistry registry = panels();
    DockLayout layout = DockLayout::standard(registry);
    for (const char* id : {"project", "console", "inspector"}) REQUIRE(layout.open(registry, id));
    const DockLayout before = layout;
    const std::uint64_t revision = layout.revision();
    const DockShown large = check_invariants(layout, registry, window(1600, 900));
    CHECK(shown_group(large, "project")->rect.width == 300);

    // The centre gives up first what it has over its comfort; then the sides.
    const DockShown middle = check_invariants(layout, registry, window(1050, 900));
    CHECK(shown_group(middle, "viewport")->rect.width == 480);
    CHECK(shown_group(middle, "project")->rect.width < 300);
    CHECK(shown_group(middle, "project")->rect.width >= 200);
    // Under the sides' minimum the centre shrinks, and no group becomes a strip.
    const DockShown narrow = check_invariants(layout, registry, window(700, 900));
    CHECK(shown_group(narrow, "viewport")->rect.width >= 240);
    CHECK(shown_group(narrow, "viewport")->rect.width < 480);
    // What does not fit becomes tabs.
    const DockShown tiny = check_invariants(layout, registry, window(420, 300));
    CHECK(tiny.kind == DockNode::Kind::Group);
    CHECK(tiny.tabs.size() == 5);
    check_invariants(layout, registry, window(60, 40));
    check_invariants(layout, registry, window(1, 1));
    CHECK(solve_dock(layout, registry, window(0, 0)).rect.width == 0);
    // None of it was written into the layout.
    CHECK(layout == before);
    CHECK(layout.revision() == revision);
    const DockShown again = check_invariants(layout, registry, window(1600, 900));
    CHECK(shown_group(again, "project")->rect.width == 300);
}

TEST_CASE("dock: one panel alone and back, and panels nobody has now stay where they are") {
    const PanelRegistry registry = panels();
    DockLayout layout = DockLayout::standard(registry);
    REQUIRE(layout.open(registry, "console"));
    CHECK_FALSE(layout.maximize("profiler"));
    REQUIRE(layout.maximize("console"));
    DockShown shown = check_invariants(layout, registry, window(1000, 700));
    CHECK(shown.kind == DockNode::Kind::Group);
    REQUIRE(shown.tabs.size() == 1);
    CHECK(shown.tabs[0]->panel == "console");
    layout.restore();
    CHECK(check_invariants(layout, registry, window(1000, 700)).children.size() == 2);
    REQUIRE(layout.maximize("console"));
    REQUIRE(layout.open(registry, "hierarchy"));  // another one is asked for: it is seen
    CHECK_FALSE(layout.maximized());

    // A panel of a tool that is not there: kept, not shown.
    PanelRegistry fewer;
    for (const PanelDef& def : registry.all())
        if (def.id != "console") REQUIRE(fewer.add(def));
    shown = check_invariants(layout, fewer, window(1000, 700));
    CHECK_FALSE(shown_group(shown, "console"));
    CHECK(layout.contains("console"));
    layout.reset(fewer);
    CHECK(layout.contains("console"));
}

TEST_CASE("dock: any docks, closes, resizes and window sizes keep the invariants") {
    const PanelRegistry registry = panels();
    std::mt19937 random(20261226u);
    const auto pick = [&](std::size_t n) { return std::size_t(random()) % n; };
    DockLayout layout = DockLayout::standard(registry);
    for (int step = 0; step < 1500; ++step) {
        CAPTURE(step);
        const std::size_t what = pick(10);
        const PanelDef& def = registry.all()[pick(registry.all().size())];
        const std::string file = def.perFile ? "f" + std::to_string(pick(3)) : std::string();
        const std::vector<const PanelTab*> open = layout.tabs();
        const PanelTab one = *open[pick(open.size())];
        std::vector<std::uint32_t> groups;
        const auto list = [&](auto&& self, const DockNode& n) -> void {
            if (n.kind == DockNode::Kind::Group) groups.push_back(n.id);
            for (const DockNode& child : n.children) self(self, child);
        };
        list(list, layout.root());
        const Tabs before = tabs_of(layout);
        if (what < 3) {
            CHECK(layout.open(registry, def.id, file));
            CHECK(layout.contains(def.id, file));
        } else if (what == 3) {
            const bool closed = layout.close(registry, one.panel, one.file) == DockClose::Closed;
            CHECK(tabs_of(layout).size() == before.size() - (closed ? 1u : 0u));
        } else if (what < 7) {
            const DockTarget to{pick(8) == 0 ? 0u : groups[pick(groups.size())], DockZone(pick(5)), int(pick(4)) - 1};
            layout.move(registry, one.panel, one.file, to);
            CHECK(tabs_of(layout) == before);
        } else if (what == 7) {
            const DockShown shown = solve_dock(layout, registry, window(1400, 900));
            if (!shown.children.empty()) {
                const std::size_t at = pick(shown.children.size() - 1);
                layout.set_sizes(handle_sizes(shown, at, move_handle(shown, at, int(pick(601)) - 300), 1.0f));
            }
            CHECK(tabs_of(layout) == before);
        } else if (what == 8) {
            if (pick(2) == 0)
                layout.maximize(one.panel, one.file);
            else
                layout.restore();
        } else if (pick(6) == 0) {
            layout.reset(registry);
        }
        const float scale = std::vector<float>{1.0f, 1.25f, 1.5f, 2.0f}[pick(4)];
        check_invariants(layout, registry, window(int(200 + pick(2400)), int(120 + pick(1500)), scale));
    }
    check_invariants(layout, registry, window(1920, 1080));
}

TEST_CASE("dock: more panels than a screen has room for stay within the limits") {
    const PanelRegistry registry = panels();
    DockLayout layout = DockLayout::standard(registry);
    for (int i = 0; i < 400; ++i) layout.open(registry, "table", "t" + std::to_string(i));
    CHECK(layout.tabs().size() == kMaxDockPanels);
    // Each to a side of the scene: groups and depth stop at their limits.
    int moved = 0;
    for (int i = 0; i < 200; ++i) {
        const DockNode* centre = layout.group_of("viewport");
        REQUIRE(centre);
        moved += layout.move(registry, "table", "t" + std::to_string(i),
                             {centre->id, i % 2 ? DockZone::Right : DockZone::Bottom})
                     ? 1
                     : 0;
    }
    CHECK(moved > 4);
    CHECK(moved < int(kMaxDockGroups));
    CHECK(layout.tabs().size() == kMaxDockPanels);
    check_invariants(layout, registry, window(1920, 1080));
}
