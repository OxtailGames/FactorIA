// The docked panels as a person uses them: what is declared, tabs dragged and closed, splitters, the keyboard and the
// list of panels. No GPU.
#include <algorithm>
#include <map>
#include <string>
#include <vector>

#include "dock_test_support.h"
#include "fa/toolui/widgets/dock.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

struct Docked {
    PanelRegistry panels = dock_test::panels();
    DockLayout layout;
    std::map<std::string, int> bodies;  // how many times each panel was declared
    DockResult said;                    // of the last build
    std::vector<PanelTab> refused;
    bool changed = false;
    std::function<void(Ui&, const PanelTab&)> inside;
    Stage stage;

    explicit Docked(int width = 1200, int height = 800)
        : layout(DockLayout::standard(panels)), stage([this](Ui& ui) { declare(ui); }) {
        stage.width = width;
        stage.height = height;
        settle();
        bodies.clear();
        changed = false;
    }

    void declare(Ui& ui) {
        DockProps props;
        props.body = [this, &ui](const PanelTab& tab) {
            ++bodies[tab.panel + tab.file];
            if (inside) inside(ui, tab);
        };
        said = dock(ui, "dock", layout, panels, props);
        changed = changed || said.changed;
        if (said.refused) refused.push_back(*said.refused);
    }

    // Builds until the window asks for none.
    int settle() {
        int builds = 0;
        double now = stage.ui.now();
        for (; builds < 50; ++builds) {
            stage.frame();
            now += 1.0 / 60.0;
            if (!stage.ui.next_frame(now, {stage.width, stage.height, stage.scale}).build) break;
        }
        CHECK(builds < 50);
        CHECK_MESSAGE(stage.ui.errors().empty(), stage.first_error());
        return builds;
    }

    static std::string tab(const std::string& panel) { return "dock/tab/" + panel; }
    static std::string body(const std::string& panel) { return "dock/panel/" + panel; }
    bool has(const std::string& id) { return stage.has(id); }
    Rect rect(const std::string& id) { return stage.at(id).rect; }
    void click(const std::string& id) {
        stage.click_on("test/" == id.substr(0, 5) ? id.substr(5) : id);
        settle();
    }
    void press(UiKey k, std::uint8_t modifiers = 0) {
        stage.press(k, modifiers);
        settle();
    }
    // A tab taken and moved over `to`; with `release` false it is left in the air.
    void drag(const std::string& panel, Vec2 to, bool release = true) {
        const Vec2 from = middle(stage, tab(panel));
        stage.ui.feed(InputEvent::move(from.x, from.y));
        stage.ui.feed(InputEvent::down(from.x, from.y));
        stage.frame();
        stage.ui.feed(InputEvent::move(to.x - 1, to.y));
        stage.frame();
        stage.ui.feed(InputEvent::move(to.x, to.y));
        stage.frame();
        stage.frame();
        if (!release) return;
        stage.ui.feed(InputEvent::up(to.x, to.y));
        stage.frame();
        settle();
    }
    const DockNode* group(const std::string& panel) { return layout.group_of(panel); }
    bool front(const std::string& panel) {
        const DockNode* node = group(panel);
        return node && node->tabs[std::size_t(node->active)].panel == panel;
    }
};

}  // namespace

TEST_CASE("dock widget: fills its place, declares only the panel in front and asks for no frame after") {
    Docked d;
    CHECK(same_rect(d.rect("dock"), 0, 0, 1200, 800));
    CHECK(d.has(Docked::body("viewport")));
    CHECK(d.has(Docked::body("hierarchy")));
    CHECK_FALSE(d.has(Docked::body("console")));
    CHECK(d.stage.at(Docked::body("hierarchy")).role == Role::Panel);
    CHECK(d.stage.at(Docked::tab("hierarchy")).role == Role::Tab);

    // The bodies stand where the solver says.
    DockMetrics m;
    m.width = 1200;
    m.height = 800;
    m.handle = px(d.stage.theme.size(Size::Grip), 1.0f);
    m.strip = px(d.stage.theme.size(Size::Control) + d.stage.theme.space(Space::X4), 1.0f);
    const DockShown shown = solve_dock(d.layout, d.panels, m);
    const DockShown* side = dock_test::shown_group(shown, "hierarchy");
    REQUIRE(side);
    const Rect body = d.rect(Docked::body("hierarchy"));
    CHECK_MESSAGE(same_rect(body, float(side->rect.x), float(side->rect.y + m.strip), float(side->rect.width),
                            float(side->rect.height - m.strip)),
                  describe(body));

    d.bodies.clear();
    const FrameNeed later = d.stage.ui.next_frame(d.stage.ui.now() + 3600.0, {1200, 800, 1.0f});
    CHECK_FALSE(later.build);
    CHECK_FALSE(later.draw);
    CHECK(later.wakeIn < 0.0);
    d.stage.frame();
    CHECK(d.bodies["viewport"] == 1);
    CHECK(d.bodies["hierarchy"] == 1);
    CHECK(d.bodies.size() == 2);
    CHECK_FALSE(d.changed);
}

TEST_CASE("dock widget: every scale stands in whole pixels with no error") {
    for (const float scale : {1.0f, 1.25f, 1.5f, 2.0f}) {
        CAPTURE(scale);
        Docked d;
        d.layout.open(d.panels, "console");
        d.layout.open(d.panels, "inspector");
        d.stage.scale = scale;
        d.stage.width = int(1280 * scale);
        d.stage.height = int(720 * scale) + 1;
        d.settle();
        CHECK(same_rect(d.rect("dock"), 0, 0, float(d.stage.width), float(d.stage.height)));
        const Rect scene = d.rect(Docked::body("viewport")), console = d.rect(Docked::body("console")),
                   side = d.rect(Docked::body("hierarchy")), lower = d.rect(Docked::body("inspector"));
        CHECK(scene.y + scene.h <= console.y);
        CHECK(scene.x + scene.w <= side.x);
        CHECK(side.y + side.h <= lower.y);
        CHECK(console.y + console.h == float(d.stage.height));
        CHECK(side.x + side.w == float(d.stage.width));
    }
}

TEST_CASE("dock widget: tabs activate, show one panel alone and close") {
    Docked d;
    d.layout.open(d.panels, "console");
    d.layout.open(d.panels, "profiler");
    d.settle();
    CHECK(d.front("profiler"));
    CHECK_FALSE(d.has(Docked::body("console")));
    d.click(Docked::tab("console"));
    CHECK(d.front("console"));
    CHECK(d.has(Docked::body("console")));
    CHECK_FALSE(d.has(Docked::body("profiler")));
    CHECK(d.changed);

    // Twice on a tab: that panel alone, and back.
    const Vec2 at = middle(d.stage, Docked::tab("console"));
    const auto twice = [&](Vec2 where, double time) {
        for (int i = 0; i < 2; ++i) {
            d.stage.ui.feed(InputEvent::move(where.x, where.y, time + 0.05 * i));
            d.stage.ui.feed(InputEvent::down(where.x, where.y, time + 0.05 * i));
            d.stage.ui.feed(InputEvent::up(where.x, where.y, time + 0.05 * i));
            d.stage.frame();
        }
        d.settle();
    };
    twice(at, 100.0);
    REQUIRE(d.layout.maximized());
    CHECK(d.layout.maximized()->panel == "console");
    CHECK_FALSE(d.has(Docked::body("viewport")));
    CHECK(d.rect(Docked::body("console")).w == 1200.0f);
    twice(middle(d.stage, Docked::tab("console")), 200.0);
    CHECK_FALSE(d.layout.maximized());
    CHECK(d.has(Docked::body("viewport")));

    // The close mark; the permanent panel has none.
    CHECK_FALSE(d.has(Docked::tab("viewport") + "/close"));
    d.click(Docked::tab("console") + "/close");
    CHECK_FALSE(d.layout.contains("console"));
    CHECK(d.has(Docked::body("profiler")));

    // The middle button closes too.
    const Vec2 mid = middle(d.stage, Docked::tab("profiler"));
    d.stage.ui.feed(InputEvent::move(mid.x, mid.y, 300.0));
    d.stage.ui.feed(InputEvent::down(mid.x, mid.y, 300.0, PointerButton::Middle));
    d.stage.ui.feed(InputEvent::up(mid.x, mid.y, 300.0, PointerButton::Middle));
    d.stage.frame();
    d.settle();
    CHECK_FALSE(d.layout.contains("profiler"));
}

TEST_CASE("dock widget: a panel with work to save is not closed, the host is told") {
    Docked d;
    PanelDef def = dock_test::panel("notes", DockPlace::Bottom);
    def.canClose = [](const std::string&) { return false; };
    REQUIRE(d.panels.add(def));
    d.layout.open(d.panels, "notes");
    d.settle();
    d.click(Docked::tab("notes") + "/close");
    CHECK(d.layout.contains("notes"));
    REQUIRE(d.refused.size() == 1);
    CHECK(d.refused[0].panel == "notes");
}

TEST_CASE("dock widget: a tab dragged splits or joins a group, and Escape leaves it where it was") {
    Docked d;
    d.layout.open(d.panels, "console");
    d.settle();
    const std::string bodyId(d.stage.at(Docked::body("console")).id);

    // In the middle of another group: they stand together.
    const Rect side = d.rect(Docked::body("hierarchy"));
    d.drag("console", {side.x + side.w * 0.5f, side.y + side.h * 0.5f}, false);
    CHECK(d.stage.ui.drag_data() != nullptr);
    CHECK(d.has("dock/~shade/hint"));
    CHECK(d.group("console") != d.group("hierarchy"));  // nothing moves before the release
    d.press(UiKey::Escape);
    CHECK(d.stage.ui.drag_data() == nullptr);
    CHECK_FALSE(d.has("dock/~shade"));
    const Vec2 there{side.x + side.w * 0.5f, side.y + side.h * 0.5f};
    d.stage.ui.feed(InputEvent::up(there.x, there.y));
    d.stage.frame();
    d.settle();
    CHECK(d.group("console") != d.group("hierarchy"));

    d.drag("console", there);
    CHECK(d.group("console") == d.group("hierarchy"));
    CHECK(d.front("console"));
    CHECK(d.stage.at(Docked::body("console")).id == bodyId);  // the id does not say where it stands
    CHECK(d.changed);
    CHECK_FALSE(d.has("dock/~shade"));

    // Near a side of a group: it splits it.
    const Rect scene = d.rect(Docked::body("viewport"));
    d.drag("console", {scene.x + scene.w * 0.5f, scene.y + scene.h - 40.0f});
    CHECK(d.group("console") != d.group("hierarchy"));
    CHECK(d.rect(Docked::body("console")).y > d.rect(Docked::body("viewport")).y);

    // At the edge of the window: the whole side.
    d.drag("console", {3.0f, 400.0f});
    CHECK(d.rect(Docked::body("console")).x == 0.0f);
    CHECK(d.rect(Docked::body("console")).h > 700.0f);

    // The permanent panel is not taken.
    const Vec2 from = middle(d.stage, Docked::tab("viewport"));
    d.stage.drag(from, {from.x + 300.0f, from.y + 300.0f});
    d.settle();
    CHECK(d.group("viewport")->centre);
}

TEST_CASE("dock widget: a splitter is dragged, moved by the arrows, reset and put back by Escape") {
    Docked d;
    std::string handle;
    for (const Node& node : d.stage.ui.nodes())
        if (node.role == Role::Splitter) handle = std::string(node.id).substr(5);
    REQUIRE_FALSE(handle.empty());
    const float was = d.rect(Docked::body("hierarchy")).w;
    Vec2 at = middle(d.stage, handle);
    d.stage.drag(at, {at.x - 60.0f, at.y});
    d.settle();
    CHECK(d.rect(Docked::body("hierarchy")).w == was + 60.0f);
    CHECK(d.changed);

    d.stage.focus(handle);
    d.press(UiKey::Right);
    CHECK(d.rect(Docked::body("hierarchy")).w == was + 52.0f);

    at = middle(d.stage, handle);
    d.stage.ui.feed(InputEvent::move(at.x, at.y, 50.0));
    d.stage.ui.feed(InputEvent::down(at.x, at.y, 50.0));
    d.stage.frame();
    d.stage.ui.feed(InputEvent::move(at.x - 90.0f, at.y, 50.0));
    d.stage.frame();
    CHECK(d.rect(Docked::body("hierarchy")).w == was + 142.0f);
    d.press(UiKey::Escape);
    d.stage.ui.feed(InputEvent::up(at.x - 90.0f, at.y, 50.0));
    d.settle();
    CHECK(d.rect(Docked::body("hierarchy")).w == was + 52.0f);

    // Never under the minimum of either side.
    d.stage.focus(handle);
    d.press(UiKey::End);
    CHECK(d.rect(Docked::body("hierarchy")).w >= 200.0f);
    d.press(UiKey::Home);
    CHECK(d.rect(Docked::body("viewport")).w >= 160.0f);

    at = middle(d.stage, handle);
    for (int i = 0; i < 2; ++i) {
        d.stage.ui.feed(InputEvent::move(at.x, at.y, 100.0 + 0.05 * i));
        d.stage.ui.feed(InputEvent::down(at.x, at.y, 100.0 + 0.05 * i));
        d.stage.ui.feed(InputEvent::up(at.x, at.y, 100.0 + 0.05 * i));
        d.stage.frame();
    }
    d.settle();
    CHECK(d.rect(Docked::body("hierarchy")).w == was);
}

TEST_CASE("dock widget: the keyboard goes from group to group and panel to panel, and docks from the menu") {
    Docked d;
    d.layout.open(d.panels, "console");
    d.layout.open(d.panels, "profiler");
    d.settle();
    const auto focused = [&] { return d.stage.ui.focus(); };

    d.press(UiKey::F6);
    const std::string first = focused();
    CHECK(first.starts_with("test/dock/tab/"));
    d.press(UiKey::F6);
    CHECK(focused() != first);
    d.press(UiKey::F6, mods::kShift);
    CHECK(focused() == first);

    d.stage.focus(Docked::tab("profiler"));
    d.press(UiKey::Tab, mods::kCtrl);
    CHECK(d.front("console"));
    CHECK(focused() == "test/dock/tab/console");
    CHECK(d.said.focusedPanel == "console");
    d.press(UiKey::Tab, std::uint8_t(mods::kCtrl | mods::kShift));
    CHECK(d.front("profiler"));
    d.press(UiKey::Left);
    CHECK(d.front("console"));
    d.press(UiKey::End);
    CHECK(d.front("profiler"));
    d.press(UiKey::Delete);
    CHECK_FALSE(d.layout.contains("profiler"));
    CHECK(focused() == "test/dock/tab/console");

    // Also from a field of the panel, where the keys are typed, on a Mac and elsewhere.
    for (const bool mac : {true, false}) {
        CAPTURE(mac);
        InputSettings settings = d.stage.ui.input_settings();
        settings.mac = mac;
        d.stage.ui.set_input_settings(settings);
        d.inside = [](Ui& ui, const PanelTab& tab) {
            if (tab.panel == "console") ui.leaf("field", toolui_test::field());
        };
        d.layout.open(d.panels, "profiler");
        d.layout.activate("console");
        d.settle();
        d.stage.focus(Docked::body("console") + "/field");
        CHECK(d.said.focusedPanel == "console");
        d.press(UiKey::Tab, mods::kCtrl);
        CHECK(d.front("profiler"));
        d.press(UiKey::Delete);
        CHECK_FALSE(d.layout.contains("profiler"));
    }

    // The menu of the tab: move to the group beside, then alone.
    d.press(UiKey::F10, mods::kShift);
    REQUIRE(d.has("dock/menu/list/right"));
    d.click("dock/menu/list/left");
    CHECK(d.rect(Docked::body("console")).x == 0.0f);
    CHECK(focused() == "test/dock/tab/console");
    d.press(UiKey::Menu);
    d.click("dock/menu/list/maximize");
    CHECK(d.layout.maximized());
}

TEST_CASE("dock widget: a panel out of sight keeps what it remembers, unless it says not to") {
    for (const bool keeps : {true, false}) {
        CAPTURE(keeps);
        Docked d;
        PanelDef def = dock_test::panel("notes", DockPlace::Bottom);
        def.keepsState = keeps;
        REQUIRE(d.panels.add(def));
        int seen = 0, lowest = 0;  // the builds it counted, and the lowest count since the last look
        d.inside = [&](Ui& ui, const PanelTab& tab) {
            if (tab.panel != "notes") return;
            int& visits = ui.state<int>(ui.child_id("count"));
            seen = ++visits;
            lowest = std::min(lowest, seen);
        };
        d.layout.open(d.panels, "console");
        d.layout.open(d.panels, "notes");
        d.settle();
        REQUIRE(seen > 0);
        // Behind another tab, and then closed.
        for (const bool closed : {false, true}) {
            CAPTURE(closed);
            const int before = seen;
            if (closed)
                d.layout.close(d.panels, "notes");
            else
                d.click(Docked::tab("console"));
            for (int i = 0; i < 20; ++i) d.stage.frame();
            lowest = 1000000;
            if (closed) {
                d.layout.open(d.panels, "notes");
                d.settle();
            } else {
                d.click(Docked::tab("notes"));
            }
            if (keeps)
                CHECK(lowest > before);
            else
                CHECK(lowest == 1);
        }
    }
}

TEST_CASE("dock widget: tabs that do not fit are in a menu, and cost the same however many there are") {
    std::size_t nodes[2] = {};
    for (int round = 0; round < 2; ++round) {
        Docked d;
        const int files = round == 0 ? 20 : 200;
        for (int i = 0; i < files; ++i) d.layout.open(d.panels, "table", "data/" + std::to_string(i) + ".csv");
        d.settle();
        nodes[round] = d.stage.ui.nodes().size();
        const Node* more = nullptr;
        for (const Node& node : d.stage.ui.nodes())
            if (std::string_view(node.id).ends_with("/more")) more = &node;
        REQUIRE(more);
        if (round == 0) {
            d.click(std::string(more->id));
            const Node* entry = nullptr;
            for (const Node& node : d.stage.ui.nodes())
                if (node.role == Role::MenuItem && !entry) entry = &node;
            REQUIRE(entry);
            d.click(std::string(entry->id));
            const DockNode* group = d.layout.group_of("table", "data/0.csv");
            REQUIRE(group);
            CHECK(group->tabs[std::size_t(group->active)].file == "data/0.csv");
        }
    }
    CHECK(nodes[0] == nodes[1]);
}

TEST_CASE("dock widget: a body that changes the layout does not break the build") {
    Docked d;
    d.layout.open(d.panels, "console");
    int step = 0;
    d.inside = [&](Ui&, const PanelTab&) {
        switch (step++) {
            case 0: d.layout.open(d.panels, "profiler"); break;
            case 1: d.layout.close(d.panels, "console"); break;
            case 2: d.layout.open(d.panels, "inspector"); break;
            case 3: d.layout.close(d.panels, "hierarchy"); break;
            case 4: d.layout = DockLayout::standard(d.panels); break;
            default: break;
        }
    };
    d.settle();
    CHECK(step > 4);
    CHECK(d.has(Docked::body("hierarchy")));
    CHECK(d.has(Docked::body("viewport")));
    CHECK_FALSE(d.has(Docked::body("profiler")));
}

TEST_CASE("dock widget: every panel is listed with its state and pressed by name") {
    PanelRegistry panels = dock_test::panels();
    DockLayout layout = DockLayout::standard(panels);
    Strings strings;
    const auto listed = [&](const std::string& id) {
        for (const Json& one : dock_registry(layout, panels, strings))
            if (one.value("panel", "") == id) return one;
        return Json::object();
    };
    CHECK(listed("hierarchy").value("open", false));
    CHECK(listed("hierarchy").value("front", false));
    CHECK_FALSE(listed("console").value("open", true));
    CHECK(listed("console").value("actions", Json()) == Json::array({"open"}));
    CHECK(listed("viewport").value("actions", Json()) == Json::array({"activate", "maximize"}));

    CHECK(dock_press(layout, panels, "console", "open"));
    CHECK(listed("console").value("open", false));
    CHECK(dock_press(layout, panels, "console", "maximize"));
    CHECK(listed("console").value("actions", Json()) == Json::array({"activate", "restore", "close"}));
    CHECK(dock_press(layout, panels, "console", "restore"));
    CHECK(dock_press(layout, panels, "console", "close"));
    CHECK_FALSE(layout.contains("console"));
    CHECK(dock_press(layout, panels, "image", "open", "art/a.png"));
    CHECK(layout.contains("image", "art/a.png"));

    const auto wrong = dock_press(layout, panels, "consol", "open");
    REQUIRE_FALSE(wrong);
    CHECK(wrong.error().hint.find("console") != std::string::npos);
    CHECK_FALSE(dock_press(layout, panels, "console", "close"));
    CHECK_FALSE(dock_press(layout, panels, "console", "explode"));
    CHECK_FALSE(dock_press(layout, panels, "viewport", "close"));
    CHECK_FALSE(dock_press(layout, panels, "image", "open"));

    for (const SearchEntry& entry : dock_panel_entries(panels)) {
        CHECK(entry.key != "image");
        CHECK(entry.key != "table");
    }
    CHECK(dock_panel_entries(panels).size() == 8);
}

TEST_CASE(
    "dock widget: a window of the layout shows its own tree, takes a tab dragged from another and offers the way") {
    Docked main;
    REQUIRE(main.layout.open(main.panels, "console"));
    REQUIRE(main.layout.open(main.panels, "profiler"));
    DockWindow placement;
    placement.width = 500;
    placement.height = 400;
    const std::uint32_t id = main.layout.float_panel(main.panels, "profiler", "", placement);
    REQUIRE(id != 0);
    main.settle();
    CHECK_FALSE(main.has(Docked::tab("profiler")));  // it is in the other window

    DockResult said;
    Stage other([&](Ui& ui) {
        DockProps props;
        props.window = id;
        said = dock(ui, "dock", main.layout, main.panels, props);
    });
    other.width = 500;
    other.height = 400;
    other.frame();
    other.frame();
    CHECK(other.has(Docked::tab("profiler")));
    CHECK_FALSE(other.has(Docked::tab("console")));
    CHECK(other.ui.errors().empty());

    // The console is dragged over the other window, as the host of the windows hands it on.
    DragData data;
    data.kind = "dockTab";
    data.data = Json{{"panel", "console"}, {"file", ""}};
    other.ui.drag_external(data, 250.0f, 200.0f);
    other.frame();
    other.frame();
    CHECK(main.layout.window_of("console") == 0);  // nothing moves until it is let go
    other.ui.drop_external();
    other.frame();
    other.frame();
    CHECK(main.layout.window_of("console") == id);
    CHECK(other.has(Docked::tab("console")));
    main.settle();
    CHECK_FALSE(main.has(Docked::tab("console")));
    CHECK(main.layout.join(main.panels, "console"));
    main.settle();
    CHECK(main.has(Docked::tab("console")));
}
