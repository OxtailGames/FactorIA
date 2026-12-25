// What opens over the window (docs/design/TOOLUI_OVERLAYS.md): menus and context menus made from the menu model. Each is
// declared while it is open, above everything, and takes the pointer and the keyboard until it closes.
#pragma once

#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/toolui/menu_model.h"
#include "fa/toolui/widgets/common.h"

namespace fa::toolui {

// ---- Menus -------------------------------------------------------------------------------------------------------------

// What a menu said in this build.
struct MenuResult : WidgetResult {
    bool open = false;    // it is shown
    bool closed = false;  // it stopped being shown: something was chosen, Escape, a press outside
    std::string chosen;   // the stable keys down to the item chosen in this build ("file/export"), "": none
};

// A menu that the caller opens and closes: declared while it is open, not any more once it says `closed`. The action of
// a chosen item has run by the time this returns.
struct PopupMenuProps {
    Text name;  // of the menu, for the registry
    std::vector<menus::Item> items;
    Overlay where;          // next to a node, or a rectangle (the pointer)
    bool keyboard = false;  // opened from the keyboard: the first item has it
};
MenuResult popup_menu(Ui& ui, std::string_view key, const PopupMenuProps& props);

// A button that opens a menu under it.
struct MenuButtonProps {
    Text name;
    std::optional<Icon> icon;
    std::vector<menus::Item> items;
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};
MenuResult menu_button(Ui& ui, std::string_view key, const MenuButtonProps& props);

// The menu of another node, declared after it: opened by the right button on it (at the pointer), Shift+F10 or the menu
// key (at the node). The node is declared with Interaction::context. It closes when the node goes.
struct ContextMenuProps {
    std::string target;  // the id of the node it is the menu of (Ui::child_id before declaring it)
    Text name;
    std::vector<menus::Item> items;
};
MenuResult context_menu(Ui& ui, std::string_view key, const ContextMenuProps& props);

// Whether the pointer, going from `from` to `to`, is on its way to the submenu `submenu`: `to` is inside the triangle of
// `from` and the two corners of the near side of the submenu. While it is, the items it crosses do not close it.
bool menu_heading_to(Vec2 from, Vec2 to, const Rect& submenu);

// A text as it is looked for: in small letters, and the accented letters of Latin-1 without their accent.
std::string fold_for_search(std::string_view text);

}  // namespace fa::toolui
