// Drag and drop inside a window of the tools' own interface (docs/design/TOOLUI_WIDGETS.md, "Drag and drop"): what is
// dragged, what a target answers and how it goes to and from the panels still drawn with another toolkit. The Ui does the
// rest (fa/toolui/tree.h: start_drag, drop_target): it says which target is under the pointer, shows what is dragged
// beside it, and Escape gives it up.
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

// ---- Panels of another toolkit ---------------------------------------------------------------------------------------

// A drag-and-drop payload of a panel drawn with ImGui: its type name and its bytes. The strings in them end in a NUL.
struct PanelPayload {
    std::string type;
    std::string bytes;
};
inline constexpr std::size_t kMaxPayloadBytes = 64 * 1024;

// The payload the panels know for `data`: "entity" (FA_ENTITY), "asset" (FA_ASSET), "imageLayer" (FA_IMAGE_LAYER) and
// "vectorItem" (FA_VECTOR_ITEM), each a string (an id or a path). None for any other kind.
// These payloads hold ONE thing: of a list (several entities dragged together) only the first reaches a panel.
std::optional<PanelPayload> panel_payload(const DragData& data);
// The other way: none for a type that is not one of those, or bytes that are too long or hold no string.
std::optional<DragData> drag_from_payload(std::string_view type, std::string_view bytes);

}  // namespace fa::toolui
