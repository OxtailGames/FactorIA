// The bar over the editor's panels: the project, the gizmo tools, the Panels button with the list it opens, Export and
// Play. In a window with no room for all the names, buttons go to their icon and then into a "More" menu, so nothing
// overlaps. It declares and reports; the Editor does what was asked. No ImGui in here.
#pragma once

#include <cstdint>
#include <functional>
#include <optional>
#include <string>
#include <vector>

#include "fa/toolui/dock_layout.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/dock.h"
#include "gizmo_model.h"

namespace fa::editor {

struct ToolbarModel {
    toolui::Text title;
    float width = 0.0f;  // of the window, logical units
    float height = 0.0f;
    bool have = false;  // there is a project's engine
    bool editing = true, playing = false;
    // Declares the past of the running game in the room in the middle; empty: there is none to show.
    std::function<void(toolui::Ui&)> timebar;
    GizmoMode mode = GizmoMode::Move;
    bool canPlay = true;
    toolui::Text playReason;
};

// Kept between builds.
struct ToolbarState {
    bool panelsOpen = false;
    bool focusFind = false;                    // the list has just opened: its field takes the keyboard
    std::vector<toolui::SearchEntry> entries;  // of the list of panels: the registry's, made again when it changed
    std::uint64_t entriesSerial = 0;           // the registry's serial() they were made at
};

struct ToolbarResult {
    std::optional<GizmoMode> mode;
    bool exporting = false, play = false, pause = false, stop = false, resetLayout = false;
    std::string open, close;  // the panel asked for, and the one closed from its mark
};

// The row, and after it the list of panels while it is open.
ToolbarResult declare_toolbar(toolui::Ui& ui, const ToolbarModel& model, ToolbarState& state,
                              const toolui::PanelRegistry& panels, const toolui::DockLayout& layout);

}  // namespace fa::editor
