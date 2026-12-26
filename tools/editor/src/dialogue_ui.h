// The state of the Dialogue panel (dialogue_panel.cpp): the model of the open `.dialogue` file (dialogue_model.h), what the toolbar
// and the side column show, a jump waiting for the text field, and where the last frame drew the text (the autotest clicks by it).
// The rules of the format are in fa/scene/dialogue.h; Save and Fix ids are dialogue.* commands run by Editor::dialogue_edit(). It lives
// inside the Editor.
#pragma once

#include <cstdint>
#include <map>
#include <memory>
#include <string>
#include <vector>

#include "dialogue_graph.h"
#include "dialogue_model.h"
#include "dialogue_preview.h"
#include "fa/core/json.h"

namespace fa::editor {

// Which view of the document the panel shows: the text, the flow graph (dialogue_graph_panel.cpp), or both side by side.
enum class DialogueView { Text, Graph, Split };

// The flow graph's state: what was computed when the buffer was parsed (links, boxes, places: never per frame), the view (pan and zoom)
// and what the last frame drew (read by the autotest).
struct DialogueGraphUi {
    DialogueLayout layout;
    std::vector<DialogueLink> links;
    std::vector<int>
        linkOrdinal;  // of each link among the links that leave its node (the starting points are spread along the box)
    std::vector<int> outCount;  // links that leave each node
    std::vector<DialogueNodeSummary> summaries;
    std::vector<int> errors, warnings;  // of each node (node_counts)
    int startNode = -1;
    std::string syncedPath;
    std::uint64_t syncedRevision = 0;
    bool synced = false;
    float panX = 40, panY = 40, zoom = 1;  // screen = canvas origin + pan + world * zoom
    bool viewSet = false;                  // the first view of a document fits it
    bool fitRequested = false;
    int pressNode = -1;  // the box the left button went down on
    bool dragging = false, panning = false;
    float pressX = 0, pressY = 0, pressNodeX = 0, pressNodeY = 0;
    int menuNode = -1;  // the box of the open context menu
    bool askUnpinAll = false;
    // ---- the last frame
    int drawnBoxes = 0;  // boxes inside the canvas (the others are culled)
    float canvasMinX = 0, canvasMinY = 0, canvasMaxX = 0, canvasMaxY = 0;
};

struct DialogueUi {
    DialogueModel model;
    DialogueView view = DialogueView::Text;
    DialogueGraphUi graph;
    std::unique_ptr<DialoguePreview> preview;  // "Play from this node": made by the first Play, dropped with the file
    bool previewOpen = false;
    std::uint64_t previewSeen = ~std::uint64_t(0);  // DialoguePreview::pushed() when the pane last scrolled to the end
    std::uint64_t previewTextRevision = 0;          // DialogueModel::revision() of the text the preview started with
    std::map<std::string, std::string> varEdit;     // text being typed into a variable of the preview
    int selFirstLine = 1, selLastLine = 1;  // the lines the text selection (or the cursor) covers: their boxes are lit
    std::string error;                      // the last problem, shown under the toolbar
    std::string note;           // the last thing that happened (saved, ids written, reloaded), shown in the status line
    double checkedAt = -100.0;  // Editor time of the last look at the file on disk
    std::uint64_t seen = 0;
    long long stampTime =
        -1;  // modified time and size when the file was last read (a big file is read again only when they change)
    long long stampSize = -1;
    bool writeIds =
        true;  // Save also runs dialogue.fix_ids when the file has no errors (docs/DIALOGUE.md, "5. Line ids")
    bool reloadWidget =
        false;                 // the buffer was replaced from outside: the text field loads it again (keeps its cursor)
    bool resetWidget = false;  // another file: the text field lets go of the keyboard and its undo history
    Json lastResult;           // the result of the last command dialogue_edit ran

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
    bool focused = false;  // the panel has the keyboard (Ctrl+S saves the dialogue, not the scene)
    bool active = false;   // the text field has the keyboard
    int cursorLine = 1, cursorColumn = 1;
    int hoverIssue = -1;  // index in model.issues() of the squiggle under the mouse
};

}  // namespace fa::editor
