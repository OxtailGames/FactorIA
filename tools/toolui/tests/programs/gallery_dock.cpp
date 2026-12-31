// The docked panels as they look at work: the tabs, the one in front, unsaved work, and a drop on its way.
#include "gallery_dock.h"

#include <utility>

namespace toolui_gallery {

using namespace fa::toolui;

DockPage::DockPage() {
    const auto add = [&](const char* id, const char* name, Icon icon, DockPlace place, bool open) {
        PanelDef def;
        def.id = id;
        def.name = literal_text(name);
        def.icon = icon;
        def.place = place;
        def.openByDefault = open;
        def.permanent = place == DockPlace::Centre;
        def.scrolls = place != DockPlace::Centre;
        (void)panels.add(std::move(def));
    };
    add("viewport", "Scene", Icon::Image, DockPlace::Centre, true);
    add("hierarchy", "Hierarchy", Icon::Folder, DockPlace::Right, true);
    add("inspector", "Inspector", Icon::Settings, DockPlace::RightLower, true);
    add("console", "Console", Icon::File, DockPlace::Bottom, true);
    add("profiler", "Profiler", Icon::Search, DockPlace::Bottom, true);
    layout = DockLayout::standard(panels);
    layout.activate("console");
}

void DockPage::declare(Ui& ui) {
    DockProps props;
    props.unsaved = [](const PanelTab& tab) { return tab.panel == "inspector"; };
    props.body = [&ui](const PanelTab& tab) {
        if (tab.panel == "viewport") return;
        for (int i = 0; i < 4; ++i)
            ui.text("row" + std::to_string(i), literal_text(tab.panel + " row " + std::to_string(i + 1)));
    };
    dock(ui, "dock", layout, panels, props);
}

void DockPage::drive(Ui& ui, int pass) {
    const Node* tab = ui.find("dock/dock/tab/profiler");
    const Node* over = ui.find("dock/dock/panel/hierarchy");
    if (!tab || !over) return;
    const float fromX = tab->rect.x + tab->rect.w * 0.5f, fromY = tab->rect.y + tab->rect.h * 0.5f;
    const float toX = over->rect.x + over->rect.w * 0.5f, toY = over->rect.y + over->rect.h * 0.8f;
    if (pass == 1) {
        ui.feed(InputEvent::move(fromX, fromY));
        ui.feed(InputEvent::down(fromX, fromY));
    } else if (pass == 2 || pass == 3) {
        ui.feed(InputEvent::move(toX - (pass == 2 ? 1.0f : 0.0f), toY));
    }
}

}  // namespace toolui_gallery
