// Drag and drop inside a window of the tools' own interface (docs/design/TOOLUI_WIDGETS.md, "Drag and drop"): what is
// dragged and what a target answers. The Ui does the rest (fa/toolui/tree.h: start_drag, drop_target): it says which
// target is under the pointer, shows what is dragged beside it, and Escape gives it up.
#pragma once

#include <cstddef>
#include <optional>
#include <string>
#include <string_view>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/toolui/icons.h"
#include "fa/toolui/text.h"

namespace fa::toolui {

// What is dragged.
struct DragData {
    std::string kind;          // "entity", "asset", "files"...: what a target reads to answer
    Json data;                 // what it is about: an id, a path, a list of them
    std::string label;         // shown beside the pointer
    std::optional<Icon> icon;  // and this before it
};

// The kind of files dragged in from the system: `data` is a list of paths.
inline constexpr std::string_view kFilesKind = "files";

// What a target answers to what is over it.
struct DropVerdict {
    bool accept = false;
    Text reason;  // why not: shown beside the pointer
};
inline DropVerdict drop_accept() { return {true, {}}; }
inline DropVerdict drop_refuse(Text why = {}) { return {false, std::move(why)}; }

// What Ui::drop_target() says about a node.
struct DropHover {
    const DragData* data = nullptr;  // null: nothing is over it
    Vec2 pointer;                    // pixels of the framebuffer
    bool dropped = false;            // it was let go over the node
};

}  // namespace fa::toolui
