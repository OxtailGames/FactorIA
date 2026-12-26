// The state of the Voxel panel (voxel_panel.cpp; Panels > Voxel): the open document, what is picked in it and the stroke being drawn.
// Lives inside the Editor; closing the project replaces it with a new one. The viewport tools (package 107.4b) read `doc`, `sel` and
// `path` from here and send their edits through Editor::voxel_run, which gives them the undo entry and the reload.
#pragma once

#include <array>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/voxel_doc.h"
#include "voxel_model.h"

namespace fa::editor {

struct VoxelUi {
    std::string path;      // the project path typed in the Open field
    std::string openPath;  // the document that is open ("" = none)
    std::shared_ptr<const VoxelDoc>
        doc;                 // what the file holds now (read again after every command and a few times a second)
    std::string error;       // why the document did not open or load
    std::string status;      // the last thing that happened (a toast says the same for errors)
    std::string noUndoNote;  // set when the last edit said `restoreSkipped`: it cannot be undone
    Json lastResult;         // the result of the last command voxel_run ran
    VoxelSelection sel;
    VoxelStroke stroke;
    bool focused = false;
    std::uint64_t drawnFrame = ~std::uint64_t{0};  // Editor::uiFrame_ of the last frame the panel window was visible
    double lastPollAt = -100.0;  // Editor::time_ of the last look at the file (the panel looks about every 0.3 s)
    // the slice view
    std::uint64_t seen = 0;
    float cellPx = 12.0f;
    int strokeButton = -1;  // the mouse button of the stroke in progress (0 left, 1 right), -1 none
    bool hasHover = false;
    VoxelSliceHit hover{};
    // the palette widgets keep their values while a drag is on (committed when the widget is released)
    bool paletteEditing = false;
    std::array<float, 4> editColor{0, 0, 0, 1};
    VoxelMaterial editMaterial{};
    // the layer and frame widgets
    std::string renameBuf;
    int renameLayer = -1;
    float editDuration = 0.1f;
    bool durationEditing = false;
    // the slice cache: the neighbouring layers at the sliceY of the frame, rebuilt when one of these changes
    std::vector<std::uint8_t> ghost;
    std::uint64_t docVersion = 0;  // counts the documents loaded; the cache below belongs to one of them
    std::uint64_t ghostVersion = ~std::uint64_t{0};
    int ghostFrame = -1, ghostLayer = -1, ghostY = -1;
    // the viewport tool (voxel_tool.cpp): the mode (Off = the viewport selects entities as usual), the stroke in progress, what the mouse
    // points at and the preview mesh, which is rebuilt when docVersion or the frame changes and not per frame
    VoxelToolMode toolMode = VoxelToolMode::Off;
    bool showPreview = true;  // draw the document's mesh in the viewport
    VoxelToolStroke tool;
    VoxelPick pick;          // under the mouse in the last frame the tool ran
    bool hasPick = false;    // `pick` is current (the mouse is over the viewport)
    bool hasTarget = false;  // the mode has a cell at `pick`
    VoxelCoord target;       // that cell
    std::string toolStatus;  // why the last click did nothing ("" = nothing to say)
    float lastMouseX = 0.0f,
          lastMouseY = 0.0f;  // the mouse of the previous frame of a stroke (the drag fills in between)
    VoxelPreview preview;
};

}  // namespace fa::editor
