// Tabs (docs/design/TOOLUI_WIDGETS.md, "Tabs"): a row of them with one chosen, that closes, reorders and marks what is
// unsaved. It shows as many as fit and lists the rest in a menu. The host keeps the list: the widget only says what the
// user asked for.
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
};

TabsResult tabs(Ui& ui, std::string_view key, const TabsProps& props);

}  // namespace fa::toolui
