// What every widget of the tools' own interface shares (docs/design/TOOLUI_WIDGETS.md, "The contract"): a widget is a
// function that declares its nodes in the tree and returns what happened to it since the last build. Its props are a
// struct for designated initialisers, whose last members are the ones every widget has: `tooltip`, `enabled`, `reason`,
// `shown` and `layout` (of `layout` only the outer members are read: width, height, the limits, grow, shrink,
// alignSelf). The same widget can be declared from data: each family registers its kinds in a KindTable.
#pragma once

#include "fa/toolui/data.h"
#include "fa/toolui/input.h"
#include "fa/toolui/tree.h"

namespace fa::toolui {

struct WidgetResult {
    bool clicked = false;    // pressed: pointer, Enter, Space, its shortcut, the registry
    bool changed = false;    // its value is another one (live, at every step of an edit)
    bool committed = false;  // an edit ended with a new value
    bool cancelled = false;  // an edit was given up (Escape): the value is the one it had before
    bool hovered = false;
    bool focused = false;  // the keyboard is in it
    NodeIndex node = kNoNode;
};

// One per family, so a family is added in its own files. KindTable::standard() has them all.
void register_basic_kinds(KindTable& table);
void register_fields_kinds(KindTable& table);
void register_layout_kinds(KindTable& table);
void register_lists_kinds(KindTable& table);
void register_menus_kinds(KindTable& table);
void register_tabs_kinds(KindTable& table);
void register_feedback_kinds(KindTable& table);
void register_text_kinds(KindTable& table);
void register_pickers_kinds(KindTable& table);
void register_plot_kinds(KindTable& table);

}  // namespace fa::toolui
