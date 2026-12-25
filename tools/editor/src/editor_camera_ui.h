// What the Editor keeps about the viewport's own camera (editor_camera_ui.cpp). The movements and the file are in
// editor_camera_model.h.
#pragma once

#include <cstdint>
#include <string>

#include "editor_camera_model.h"

namespace fa::editor {

struct ViewportCameraUi {
    enum class Drag { None, Look, Pan, Orbit };

    EditorCamera camera;
    bool free = false;    // the viewport looks through `camera`, not through the game's camera (while editing)
    bool placed = false;  // `camera` holds a place of the open scene
    bool hud = true;      // the game's HUD drawn flat over the free view
    bool trackpad =
        false;  // two fingers pan and Ctrl+scroll zooms (else the scroll wheel zooms); a setting of the user
    bool settingsRead = false;
    std::string project, scene;  // whose place `camera` is
    std::uint32_t cut = 1;       // bumped when the view jumps (ViewCamera::cut)

    Drag drag = Drag::None;
    int button = 0;  // the mouse button that drags
    float pressX = 0, pressY = 0;
    bool moved = false;      // the pointer went far enough for a drag
    bool usedRight = false;  // the right button was used to navigate, so its release opens no menu
    bool unsaved = false;    // the place changed since it was written
    double changedAt = 0;
    std::uint64_t placeEdits = 0;  // "Put game camera here" presses, one Undo key each
    int boxesOutlined = 0;         // mesh boxes and billboard quads outlined in the last frame (the autotest reads it)
};

}  // namespace fa::editor
