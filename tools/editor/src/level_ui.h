// The state of the Level panel (level_panel.cpp; View > Level): the open *.level.json, what is selected in it and the values of the
// tool widgets. Lives inside the Editor; closing the project replaces it with a new one. The viewport tool (package 2b) reads `doc`,
// `path` and `selected` from here and sends its edits through Editor::level_run, which gives them the undo entry and the reload.
#pragma once

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/level_doc.h"
#include "level_model.h"

namespace fa::editor {

struct LevelUi {
    std::string path;      // the project path typed in the Open field
    std::string openPath;  // the document that is open ("" = none)
    std::shared_ptr<const LevelDoc> doc;  // what the file holds now (read again after every command and when its file changes)
    std::string error;       // why the document did not open or load
    std::string status;      // the last thing that happened
    std::string noUndoNote;  // set when the last edit said `restoreSkipped`: it cannot be undone
    Json lastResult;         // the result of the last command level_run ran
    bool focused = false;
    std::uint64_t drawnFrame = ~std::uint64_t{0};  // Editor::uiFrame_ of the last frame the panel window was visible
    double lastPollAt = -100.0;  // Editor::time_ of the last look at the file (about every 0.3 s)
    std::int64_t stampTime = -1, stampSize = -1;  // the file's time and size when it was last read: a different pair means a new read
    std::uint64_t docVersion = 0;                 // counts the documents loaded

    // what is selected (ids, so a reload does not move it; an id that is gone is dropped on the next reload)
    std::vector<std::string> selected;
    std::string selectedGroup;
    std::string selectedSlot = "default";

    // the widgets
    int addKind = 0;  // LevelBrushKind
    int addMode = 0;  // LevelBrushMode
    float hollowThickness = 0.25f;
    bool hollowOpenTop = false;
    int mirrorAxis = 0;
    float mirrorAt = 0.0f;
    bool mirrorKeep = true;
    int arrayCount = 3;
    float arrayStep[3] = {2.0f, 0.0f, 0.0f};
    float clipNormal[3] = {0.0f, 1.0f, 0.0f};
    float clipOffset = 1.0f;
    int clipKeep = 0;  // LevelClipKeep
    std::string newGroupName, newSlotName;
    // the guides (the jump height and reach of the document; docs/editor/EDITOR_MODELING.md, "Level panel"): the toggles are kept
    // here; the viewport does not draw them yet
    bool guideCapsule = false, guideStep = false, guideJump = false, guideReach = false;
};

}  // namespace fa::editor
