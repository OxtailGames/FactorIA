// What the tests of the dock share: a registry like the editor's, and the check of where everything stands.
#pragma once

#include <doctest.h>

#include <algorithm>
#include <set>
#include <string>
#include <utility>

#include "fa/toolui/dock_layout.h"
#include "fa/toolui/theme.h"

namespace dock_test {

using namespace fa::toolui;

inline PanelDef panel(std::string id, DockPlace place, bool open = false) {
    PanelDef def;
    def.id = id;
    def.name = literal_text(std::move(id));
    def.place = place;
    def.openByDefault = open;
    return def;
}

inline PanelRegistry panels() {
    PanelRegistry out;
    PanelDef scene = panel("viewport", DockPlace::Centre);
    scene.permanent = true;
    scene.scrolls = false;
    scene.minWidth = 160;
    scene.minHeight = 90;
    REQUIRE(out.add(scene));
    REQUIRE(out.add(panel("hierarchy", DockPlace::Right, true)));
    REQUIRE(out.add(panel("inspector", DockPlace::RightLower)));
    REQUIRE(out.add(panel("project", DockPlace::Left)));
    REQUIRE(out.add(panel("console", DockPlace::Bottom)));
    REQUIRE(out.add(panel("profiler", DockPlace::Bottom)));
    REQUIRE(out.add(panel("ai", DockPlace::Right)));
    REQUIRE(out.add(panel("code", DockPlace::BesideCentre)));
    PanelDef image = panel("image", DockPlace::Centre);
    image.perFile = true;
    REQUIRE(out.add(image));
    PanelDef table = panel("table", DockPlace::Bottom);
    table.perFile = true;
    REQUIRE(out.add(table));
    return out;
}

using Tabs = std::set<std::pair<std::string, std::string>>;

inline Tabs tabs_of(const DockLayout& layout) {
    Tabs out;
    for (const PanelTab* tab : layout.tabs()) CHECK(out.insert({tab->panel, tab->file}).second);
    return out;
}

// The children of every split and the handles between them cover it; every group of a window that has room for all
// the minimum sizes has its own; what is shown is every panel the registry has, once.
inline void check_shown(const DockShown& shown, const PanelRegistry& registry, const DockMetrics& m, Tabs& seen,
                        bool roomy) {
    if (shown.kind == DockNode::Kind::Group) {
        CHECK(shown.children.empty());
        CHECK((shown.centre || !shown.tabs.empty()));
        if (!shown.tabs.empty()) {
            CHECK(shown.active >= 0);
            CHECK(shown.active < int(shown.tabs.size()));
        }
        for (const PanelTab* tab : shown.tabs) {
            CHECK(seen.insert({tab->panel, tab->file}).second);
            const PanelDef* def = registry.find(tab->panel);
            REQUIRE(def);
            if (roomy && shown.tabs.size() == 1) {
                CHECK(shown.rect.width >= px(float(def->minWidth), m.scale));
                CHECK(shown.rect.height >= px(float(def->minHeight), m.scale) + m.strip);
            }
        }
        if (roomy) {
            CHECK(shown.rect.width > 0);
            CHECK(shown.rect.height > 0);
        }
        return;
    }
    REQUIRE(shown.children.size() >= 2);
    const bool row = shown.kind == DockNode::Kind::Row;
    int at = row ? shown.rect.x : shown.rect.y;
    for (std::size_t i = 0; i < shown.children.size(); ++i) {
        const DockShown& child = shown.children[i];
        CHECK((row ? child.rect.x : child.rect.y) == at);
        CHECK((row ? child.rect.y : child.rect.x) == (row ? shown.rect.y : shown.rect.x));
        CHECK((row ? child.rect.height : child.rect.width) == (row ? shown.rect.height : shown.rect.width));
        if (roomy) CHECK((row ? child.rect.width : child.rect.height) >= shown.mins[i]);
        at += (row ? child.rect.width : child.rect.height) + (i + 1 < shown.children.size() ? m.handle : 0);
        check_shown(child, registry, m, seen, roomy);
    }
    CHECK(at == (row ? shown.rect.x + shown.rect.width : shown.rect.y + shown.rect.height));
}

inline DockShown check_invariants(const DockLayout& layout, const PanelRegistry& registry, const DockMetrics& m) {
    const DockShown shown = solve_dock(layout, registry, m);
    CHECK(shown.rect.width == m.width);
    CHECK(shown.rect.height == m.height);
    // Room for the centre alone with every tab in it: the minimum sizes are then kept.
    const bool roomy = m.width >= px(330.0f, m.scale) && m.height >= px(200.0f, m.scale);
    Tabs seen;
    check_shown(shown, registry, m, seen, roomy);
    // The other windows: none is empty, no two have the same number, and their panels are shown in them alone.
    std::set<std::uint32_t> ids{0};
    CHECK(layout.windows().front().id == 0);
    for (std::size_t w = 1; w < layout.windows().size(); ++w) {
        const DockWindow& other = layout.windows()[w];
        CHECK(ids.insert(other.id).second);
        CHECK((other.root.kind != DockNode::Kind::Group || !other.root.tabs.empty()));
        const DockShown there = solve_dock(layout, registry, m, other.id);
        check_shown(there, registry, m, seen, roomy);
    }
    Tabs known;
    for (const PanelTab* tab : layout.tabs())
        if (registry.find(tab->panel)) known.insert({tab->panel, tab->file});
    bool alone = false;
    for (const DockWindow& window : layout.windows()) alone = alone || layout.maximized(window.id).has_value();
    if (!alone) CHECK(seen == known);
    int centres = 0;
    const auto count = [&](auto&& self, const DockNode& n) -> void {
        if (n.kind == DockNode::Kind::Group) {
            centres += n.centre ? 1 : 0;
            CHECK((n.centre || !n.tabs.empty()));
        } else {
            CHECK(n.children.size() >= 2);
        }
        for (const DockNode& child : n.children) self(self, child);
    };
    for (const DockWindow& window : layout.windows()) count(count, window.root);
    CHECK(centres == 1);
    return shown;
}

inline const DockShown* shown_group(const DockShown& shown, std::string_view panelId) {
    for (const PanelTab* tab : shown.tabs)
        if (tab->panel == panelId) return &shown;
    for (const DockShown& child : shown.children)
        if (const DockShown* found = shown_group(child, panelId)) return found;
    return nullptr;
}

}  // namespace dock_test
