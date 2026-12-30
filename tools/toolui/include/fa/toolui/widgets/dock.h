// The docked panels of a window (docs/design/TOOLUI_DOCK.md): draws the tree of a DockLayout, its rows of tabs and its
// splitters, and changes it with what the person does: tabs dragged to another place, closed, put alone over the
// window, moved from their menu or with the keyboard. Only the panel in front of each group is declared, so a panel
// that is closed or behind another costs nothing.
#pragma once

#include <functional>
#include <optional>
#include <string>
#include <vector>

#include "fa/toolui/dock_layout.h"
#include "fa/toolui/widgets/common.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::toolui {

struct DockProps {
    Text name;  // of the dock, for the registry; empty: "Panels"
    // Declares what the panel in front of a group holds, inside its body. The ids under it stay the same wherever the
    // panel is moved: "<dock>/panel/<panel id>".
    std::function<void(const PanelTab&)> body;
    std::function<std::string(const PanelTab&)> title;  // of a tab; empty: the panel's name, or the file's name
    std::function<bool(const PanelTab&)> unsaved;       // a dot on its tab
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
    std::uint32_t window = 0;  // of the layout: whose tree this is (0: the main one)
    bool canFloat = false;     // the host opens windows: the menu of a tab offers one of its own
};

struct DockResult : WidgetResult {
    // A close was asked for and the panel's canClose refused: the host asks the person, and if they say so calls
    // layout.close(panels, panel, file, true).
    std::optional<PanelTab> refused;
    // "Open in its own window" was chosen: the host says where and calls layout.float_panel().
    std::optional<PanelTab> floatAsked;
    std::string focusedPanel, focusedFile;  // the panel the keyboard is in or on the tab of, "": none
    // The panel a press since the last build landed in, on its body or its tab (not on a menu or a pop-up), "": none.
    std::string pressedPanel, pressedFile;
    // The work this build did that one with nothing changed does not: runs of solve_dock() and keys of tabs made.
    int solves = 0, keys = 0;
};

// `changed`: what a layout file keeps is another (the host's LayoutStore::tick() sees it). Keys, besides what a tab,
// a splitter and a menu take: F6 and Shift+F6 go to the next and the previous group, Ctrl+Tab and Ctrl+Shift+Tab to
// the next and the previous panel of the group.
DockResult dock(Ui& ui, std::string_view key, DockLayout& layout, const PanelRegistry& panels, const DockProps& props);

// The panels that can be opened by name (not the ones that are one per file), for a search_box(): the key is the
// panel's id, to give to DockLayout::open().
std::vector<SearchEntry> dock_panel_entries(const PanelRegistry& panels);

// Every panel, open or not, as the registry of a window lists them:
// [{"panel", "name", "group", "open", "front", "file"?, "actions": [...]}]
Json dock_registry(const DockLayout& layout, const PanelRegistry& panels, const Strings& strings);
// One of those actions: "open", "close", "activate", "maximize" or "restore".
Result<void> dock_press(DockLayout& layout, const PanelRegistry& panels, std::string_view panel,
                        std::string_view action, std::string_view file = {});

}  // namespace fa::toolui
