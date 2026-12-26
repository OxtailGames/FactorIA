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
    bool menu = false;              // a tab has a context menu: TabsResult::menuAsked
    // The ids of the tabs are "<tabScope>/tab:<key>" instead of under the strip, so that a tab that another tabs widget
    // of the same scope shows afterwards keeps the keyboard. "": under the strip. Read during the call only.
    std::string_view tabScope{};
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;  // as wide as what holds it unless a width is given
};

struct TabPlace {
    std::string key, id;  // of the tab, and of its node
    Rect rect;            // pixels, as the last build laid it out; empty the first time it is shown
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
    // The key of a tab whose menu was asked for (TabsProps::menu: the right button, Shift+F10, the menu key), "": none.
    // Said once. menuTarget is the id of its node: give it to context_menu() in this build and while the menu is open.
    std::string menuAsked, menuTarget;
    std::span<const TabPlace> places;  // the tabs on screen, in their order; good until the next build of the widget
};

TabsResult tabs(Ui& ui, std::string_view key, const TabsProps& props);

}  // namespace fa::toolui
