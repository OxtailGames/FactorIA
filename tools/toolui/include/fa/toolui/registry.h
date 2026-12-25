// What is on screen, as data (docs/design/TOOLUI.md, "The registry"): the autotest and agents read a window through it.
// Read only; pressing and typing are the input handling's. Ids never depend on the language; names and texts do.
#pragma once

#include <string_view>

#include "fa/core/json.h"
#include "fa/toolui/tree.h"

namespace fa::toolui {

// {"id", "role", "name", "value" (when it holds one), "rect": [x, y, width, height] in pixels of the framebuffer,
// "enabled", "reason" (when off), "shown" (something of it can be seen), "focused"}, the keys always in this order.
Json registry_node(const Node& node);

// The nodes with a role, in the order they were declared.
Json registry_json(const Ui& ui);

// The node of an id, or null.
Json registry_find(const Ui& ui, std::string_view id);
// Every node with this role ("button") and name; an empty list for a role no node has.
Json registry_find(const Ui& ui, std::string_view role, std::string_view name);

}  // namespace fa::toolui
