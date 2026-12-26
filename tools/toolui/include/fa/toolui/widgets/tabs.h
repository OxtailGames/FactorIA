// Tabs (docs/design/TOOLUI_WIDGETS.md, "Tab bars"): a row of them with one chosen, that closes, reorders and marks what
// is unsaved. It shows as many as fit and lists the rest in a menu, or behind a search field when they are many. The
// host keeps the list: the widget only says what the user asked for.
#pragma once

#include <optional>
#include <span>
#include <string>
#include <string_view>

#include "fa/toolui/widgets/common.h"

namespace fa::toolui {

struct TabItem {
    std::string key;  // stable, and not shown
    Text name;
    std::optional<Icon> icon{};
    Text tooltip{};
    bool closable = false;  // a close button; Delete and the middle button close it too
    bool unsaved = false;   // a dot before its name
};

struct TabsProps {
    Text name;
    std::span<const TabItem> tabs;  // read during the call only
    std::string value;              // the key of the chosen one
    bool reorderable = false;       // a drag, or Shift and the arrows, ask for another order
    bool detachable = false;        // a tab can be dragged out of the row: TabsResult::draggedOut
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;  // as wide as what holds it unless a width is given
};

struct TabsResult : WidgetResult {
    std::string value;           // the chosen one now. `changed`: it is another
    std::string closeRequested;  // the key of a tab the user asked to close, "": none. It stays until it is not given
    std::string moved;           // the key of a tab to put somewhere else, "": none
    int movedTo = -1;            // its index once it has been taken out of the list and put back
    std::string doubleClicked;   // the key of a tab pressed twice, "": none. The first press chose it
    // The key of a tab that has just been dragged out of the row (TabsProps::detachable), "": none. Said once, with the
    // id of its node: call Ui::start_drag(dragSource, ...) in this build to carry it elsewhere.
    std::string draggedOut, dragSource;
};

TabsResult tabs(Ui& ui, std::string_view key, const TabsProps& props);

}  // namespace fa::toolui
