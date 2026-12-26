// What is on screen, as data, and what can be done to it (docs/design/TOOLUI.md, "The registry"): the autotest and agents
// read and use a window through it. Ids never depend on the language; names and texts do.
#pragma once

#include <string_view>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/toolui/tree.h"

namespace fa::toolui {

// {"id", "role", "name", "value" (when it holds one), "rect": [x, y, width, height] in pixels of the framebuffer,
// "enabled", "reason" (when off), "shown" (something of it can be seen), "focused", "actions" (when there are any:
// "press", "menu", "type", "set")}, the keys always in this order.
Json registry_node(const Node& node);

// The nodes with a role, in the order they were declared, each followed by the items it shows without nodes
// (Ui::set_items: of a canvas, all of them, seen or not; "selected": true on the selected ones).
Json registry_json(const Ui& ui);

// The node of an id, or null.
Json registry_find(const Ui& ui, std::string_view id);
// Every node with this role ("button") and name; an empty list for a role no node has.
Json registry_find(const Ui& ui, std::string_view role, std::string_view name);

// The dialog that waits for an answer, the top-most one: {"id", "name", "buttons": [{"id", "name", "enabled"}]}, or null.
// What an agent is told when something else cannot be done meanwhile.
Json registry_dialog(const Ui& ui);

// ---- Actions ----
// Each one feeds the events a person would cause, on the nodes of the last build, so a node that is covered, off, hidden
// or behind a dialog cannot be acted on: the error says what is in the way. Build the window again after each.

// The pixel of the framebuffer where a press on the node (or the item) acts on it and on nothing else, after the checks
// of registry_press: for a host that sends the events through its own window.
Result<Vec2> registry_point(const Ui& ui, std::string_view id, PointerButton button = PointerButton::Primary);
// Presses a node; `times` 2 is a double click. The secondary button asks for its context menu.
Result<InputResult> registry_press(Ui& ui, std::string_view id, PointerButton button = PointerButton::Primary,
                                   int times = 1);
// Types into a text node, pressing it first when it has not the keyboard.
Result<InputResult> registry_type(Ui& ui, std::string_view id, std::string_view text);
// Gives a value to a node that takes one.
Result<InputResult> registry_set(Ui& ui, std::string_view id, const Json& value);
// Scrolls the areas around a node until it can be seen. Not behind an open dialog or menu: as for a press, an error says
// to close it first.
Result<void> registry_scroll_to(Ui& ui, std::string_view id);

}  // namespace fa::toolui
