// The state of the Dialogue panel (dialogue_panel.cpp): the model of the open `.dialogue` file (dialogue_model.h), what the toolbar
// and the side column show, a jump waiting for the text field, and where the last frame drew the text (the autotest clicks by it).
// The rules of the format are in fa/scene/dialogue.h; Save and Fix ids are dialogue.* commands run by Editor::dialogue_edit(). It lives
// inside the Editor.
#pragma once

#include <string>

#include "dialogue_model.h"
#include "fa/core/json.h"

namespace fa::editor {

struct DialogueUi {
    DialogueModel model;
    std::string error;  // the last problem, shown under the toolbar
    std::string note;   // the last thing that happened (saved, ids written, reloaded), shown in the status line
    double checkedAt = -100.0;  // Editor time of the last look at the file on disk
    long long stampTime = -1;   // modified time and size when the file was last read (a big file is read again only when they change)
    long long stampSize = -1;
    bool writeIds = true;       // Save also runs dialogue.fix_ids when the file has no errors (docs/DIALOGUE.md, "5. Line ids")
    bool reloadWidget = false;  // the buffer was replaced from outside: the text field loads it again (keeps its cursor)
    bool resetWidget = false;   // another file: the text field lets go of the keyboard and its undo history
    Json lastResult;            // the result of the last command dialogue_edit ran

    // ---- popups
    std::string newName = "elder";
    std::string newSpeakers = "elder, player";
    std::string pendingPath;  // a file to open once the Save / Discard / Cancel question is answered
    bool askOpen = false;     // the question is open (a switch or a reload while the file has edits)
    bool pendingReload = false;

    // ---- a jump to a line and column of the text (an issue, a node, the autotest): kept until the field took it
    int jumpLine = 0, jumpColumn = 1;
    int jumpFrames = 0;

    // ---- the last frame (read by the autotest)
    unsigned int textId = 0;
    float originX = 0, originY = 0;  // screen position of the first character of the first line (scroll included)
    float lineHeight = 0;
    float rectMinX = 0, rectMinY = 0, rectMaxX = 0, rectMaxY = 0;  // the text field
    bool focused = false;                                           // the panel has the keyboard (Ctrl+S saves the dialogue, not the scene)
    bool active = false;                                            // the text field has the keyboard
    int cursorLine = 1, cursorColumn = 1;
    int hoverIssue = -1;  // index in model.issues() of the squiggle under the mouse
};

}  // namespace fa::editor
