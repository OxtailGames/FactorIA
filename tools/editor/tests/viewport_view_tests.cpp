// View > Viewport view (viewport_view.h, main_menu.cpp): the list the menu reads, what the viewport draws while editing and playing, the
// corner label with the RGBA8 note, the scope that leaves the renderer as it was, and the saved name. The frame itself (the viewport
// differs from Lit, Play resets, a screenshot is lit) is the editor autotest's section V2.
#include <set>
#include <string>

#include "doctest.h"
#include "editor_internal.h"
#include "menu_model.h"
#include "viewport_view.h"

using namespace fa;
using namespace fa::editor;

TEST_CASE("viewport view: the renderer's one list names every view once, Lit first, and round-trips its names") {
    const auto infos = debug_view_infos();
    REQUIRE(infos.size() >= 12);
    CHECK(infos[0].view == DebugView::None);
    CHECK(std::string(infos[0].name) == "none");
    CHECK(std::string(infos[0].label) == "Lit");
    std::set<std::string> names, labels;
    std::set<int> views;
    for (const DebugViewInfo& i : infos) {
        CHECK(names.insert(i.name).second);
        CHECK(labels.insert(i.label).second);
        CHECK(views.insert(int(i.view)).second);
        REQUIRE(debug_view_from_name(i.name).has_value());
        CHECK(*debug_view_from_name(i.name) == i.view);
        CHECK(std::string(debug_view_name(i.view)) == i.name);
    }
    // The ones the editor was asked for, by the names render.debug_view takes.
    for (const char* n : {"normals", "overdraw", "cost", "uvDensity", "albedo", "material", "motionVectors"})
        CHECK_MESSAGE(names.count(n) == 1, n);
    CHECK_FALSE(debug_view_from_name("overdrawn").has_value());
    CHECK_FALSE(debug_view_from_name("").has_value());
}

TEST_CASE("viewport view: the chosen view is drawn while editing and Lit while the game plays") {
    for (const DebugViewInfo& i : debug_view_infos()) {
        CHECK(viewport_view_effective(i.view, true) == i.view);
        CHECK(viewport_view_effective(i.view, false) == DebugView::None);
    }
}

TEST_CASE("viewport view: the label names the view and the precision note shows only on the RGBA8 fallback") {
    DebugViewPrecision floats;  // half floats: exact counts
    DebugViewPrecision bytes;
    bytes.floatCounts = false;
    bytes.countCap = 31;
    bytes.format = "rgba8";
    CHECK(viewport_view_label(DebugView::None, floats).empty());
    CHECK(viewport_view_label(DebugView::None, bytes).empty());
    CHECK(viewport_view_label(DebugView::Overdraw, floats) == "View: Overdraw");
    CHECK(viewport_view_label(DebugView::Normals, bytes) == "View: Normals");  // not a counting view: no note
    const std::string od = viewport_view_label(DebugView::Overdraw, bytes);
    CHECK(od.find("View: Overdraw") == 0);
    CHECK(od.find("RGBA8") != std::string::npos);
    CHECK(od.find("31") != std::string::npos);
    const std::string cost = viewport_view_label(DebugView::Cost, bytes);
    CHECK(cost.find("31") != std::string::npos);
    CHECK(viewport_view_label(DebugView::UvDensity, bytes).find("8 texels") != std::string::npos);
}

TEST_CASE("viewport view: a scope without a renderer, or on one that is not started, changes nothing") {
    { const ViewportViewScope none(nullptr, DebugView::Overdraw); }
    Renderer idle;  // not initialised
    {
        const ViewportViewScope scope(&idle, DebugView::Overdraw);
        CHECK(idle.debug_view() == DebugView::None);
    }
    CHECK(idle.debug_view() == DebugView::None);
}

TEST_CASE("viewport view: View > Viewport view lists the renderer's views as radio items and a click chooses one") {
    Editor ed{EditorOptions{}};
    auto find_submenu = [](const menu::MainMenu& m) -> const menu::Item* {
        for (const menu::Item& top : m.items)
            if (top.label == "View")
                for (const menu::Item& i : top.children)
                    if (i.label == "Viewport view") return &i;
        return nullptr;
    };
    const menu::MainMenu bar = ed.build_main_menu(false);
    const menu::Item* sub = find_submenu(bar);
    REQUIRE(sub);
    CHECK(sub->is_menu());
    CHECK(sub->atName == "menu:viewport-view");
    CHECK_FALSE(sub->tooltip.empty());
    REQUIRE(sub->children.size() == debug_view_infos().size());
    int checked = 0;
    for (std::size_t i = 0; i < sub->children.size(); ++i) {
        const menu::Item& item = sub->children[i];
        CHECK(item.label == debug_view_infos()[i].label);
        CHECK(item.shortcut.empty());  // a shortcut-free menu
        checked += item.checked ? 1 : 0;
    }
    CHECK(checked == 1);
    CHECK(sub->children[0].checked);  // Lit by default

    const menu::Item* overdraw = nullptr;
    for (const menu::Item& item : sub->children)
        if (item.atName == "menu:viewport-view:overdraw") overdraw = &item;
    REQUIRE(overdraw);
    overdraw->action();
    CHECK(ed.viewportView_ == DebugView::Overdraw);
    const menu::MainMenu after = ed.build_main_menu(false);
    const menu::Item* sub2 = find_submenu(after);
    REQUIRE(sub2);
    int checked2 = 0;
    for (const menu::Item& item : sub2->children)
        if (item.checked) {
            ++checked2;
            CHECK(item.atName == "menu:viewport-view:overdraw");
        }
    CHECK(checked2 == 1);
}
