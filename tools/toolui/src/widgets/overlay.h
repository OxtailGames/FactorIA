// What the widgets that open over the window share inside (menus, drop-downs, the search box, dialogs).
#pragma once

#include <cstddef>
#include <string>
#include <string_view>

#include "fa/toolui/widgets/common.h"

namespace fa::toolui::widget {

// The panel of something that opens over the window: an overlay with the Popup skin that holds the pointer and the
// keyboard in (modal) unless the caller says otherwise. Close it with ui.close().
NodeDesc popup_desc(std::string_view kind, Role role, const Text& name, Overlay where);

// Puts an item of the scroll area `area` into view, from the rectangles of the last build.
void reveal(Ui& ui, std::string_view area, std::string_view item);

// What was typed to find a row ("typing finds it"): the letters of the last second, folded.
struct TypeAhead {
    std::string typed;
    double at = -1.0e9;
    // Adds what came now and says what to look for. `again`: the same one letter once more, so look past the row in hand.
    std::string_view add(std::string_view text, double now, bool& again);
};

// The data kind of the drop-down (register_menus_kinds adds it).
void register_drop_down_kind(KindTable& table);

// A small square that shows an icon, or nothing when there is none: the leading column of a row.
void icon_cell(Ui& ui, std::string_view key, std::optional<Icon> icon, ColorRole ink = ColorRole::Text);
// A line of text in a row, in one of the inks.
void text_cell(Ui& ui, std::string_view key, const Text& text, ColorRole ink = ColorRole::Text, float grow = 0.0f);

}  // namespace fa::toolui::widget
