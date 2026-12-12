// The flow graph of the Dialogue panel with no window (dialogue_graph_panel.cpp draws it): the links between the nodes of a parsed
// document (every `->`, with the choice or the condition it sits under), what a box shows of a node, the layout of the boxes and the
// sidecar file that remembers where the user dragged them.
//
// The layout is automatic and STABLE: layers from the start node, but a node that has a place keeps it when the text changes (an added
// node takes a free cell, a renamed one keeps the place of the node that was on its header line). A position the user dragged is
// "pinned" and wins over any automatic one. Pins are saved in `.factoria/dialogue-layout/<path>.json` (the project's editor state: it
// is not an asset, is never exported and is not part of the `.dialogue` text; docs/editor/EDITOR_PANELS.md, "Dialogue panel").
//
// Nothing here reads a clock or a file: the panel passes what it read and writes what to_json() gives.
#pragma once

#include <map>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/dialogue.h"

namespace fa::editor {

// ---------------------------------------------------------------------------------------------------------------------- links --
// `-> end` is no link (the parser reads it as an `end` statement: the box of the node shows it ends).
// What a `->` sits under: nothing (a plain jump of the node), a choice (label = its text) or a branch of an `if` (label = "if COND",
// "elif COND" or "else"). A jump inside a choice inside an `if` is a choice link: the innermost block names it.
enum class DialogueLinkKind { Jump, Choice, Branch };

struct DialogueLink {
    int from = 0;  // index in doc.nodes
    int to = -1;   // index of the target node; -1 when it does not exist
    std::string target;
    DialogueLinkKind kind = DialogueLinkKind::Jump;
    std::string label;
    bool dangling = false;  // the target is no node
    int line = 0;           // of the `->`
    int column = 1;         // of the node name after it
};

// Every `->` of the document in file order (nodes in order, statements in order, nested blocks where they stand).
std::vector<DialogueLink> dialogue_links(const DialogueDoc& doc);

// ---------------------------------------------------------------------------------------------------------------------- boxes --
struct DialogueNodeSummary {
    std::vector<std::string>
        preview;        // the first spoken lines ("elder: Hello..."), else the first choices ("* Buy a map")
    int lines = 0;      // spoken lines, nested blocks included
    int choices = 0;    // options of every choice list
    bool ends = false;  // the node has `end` or `-> end`
};
constexpr int kDialoguePreviewLines = 3;
DialogueNodeSummary dialogue_node_summary(const DialogueNode& node);

// `text` on one line, at most `maxChars` characters (UTF-8 safe), "..." when it was cut.
std::string dialogue_clip(std::string_view text, int maxChars);

// ------------------------------------------------------------------------------------------------------------------- layout --
struct DialoguePoint {
    float x = 0, y = 0;
};

class DialogueLayout {
public:
    static constexpr float kBoxW = 230.0f,
                           kBoxH = 118.0f;  // every box has this size, so culling and hit tests are arithmetic
    static constexpr float kColW = 310.0f, kRowH = 150.0f;  // the grid of the automatic places

    // The positions the user chose (from the sidecar), by node key. They win over automatic places, also for nodes that are placed
    // already.
    void set_pins(const std::map<std::string, DialoguePoint>& pins);
    // Places the nodes of `doc`: a node that has a place keeps it, a new one takes the free cell nearest its first caller in the layer
    // after it. Call it when the document was parsed again, not every frame.
    void update(const DialogueDoc& doc, const std::vector<DialogueLink>& links);
    void clear();

    int node_count() const { return int(pos_.size()); }
    DialoguePoint position(int node) const { return pos_[std::size_t(node)]; }  // top-left of the box
    bool pinned(int node) const { return pinned_[std::size_t(node)] != 0; }
    const std::string& key(int node) const { return keys_[std::size_t(node)]; }
    // The user dragged a box: it is pinned there (positions are whole numbers).
    void move(int node, DialoguePoint to);
    void unpin(int node);  // forgets the pin; the node gets an automatic place at the next update()
    // Every pin, also those of nodes that do not exist now (a node commented out keeps its place for when it comes back): what the
    // sidecar holds.
    std::map<std::string, DialoguePoint> pins() const;
    bool has_pins() const { return !pins_.empty(); }
    std::size_t pin_count() const { return pins_.size(); }
    // True once since the last call when a pin was added, moved or removed (the panel then writes the sidecar).
    bool take_pins_changed();
    // The box that contains the point (the last of them when boxes overlap), or -1.
    int node_at(DialoguePoint p) const;
    // The rectangle around every box: x0, y0, x1, y1 (all 0 when there are no nodes).
    void bounds(float* x0, float* y0, float* x1, float* y1) const;

private:
    struct Entry {
        DialoguePoint pos;
        int layer = 0;
        int row = 0;
        int line = 0;  // the header line when it was last placed (a renamed node is found by it)
    };
    std::map<std::string, Entry> entries_;
    std::map<std::string, DialoguePoint> pins_;
    std::vector<std::string> keys_;
    std::vector<DialoguePoint> pos_;
    std::vector<char> pinned_;
    bool pinsChanged_ = false;
};

// ---------------------------------------------------------------------------------------------------------------------- sidecar --
// "<project>/.factoria/dialogue-layout/<path with / as __>.json" for a dialogue path like "assets/dialogue/elder.dialogue".
std::string dialogue_layout_path(const std::string& dialoguePath);
constexpr const char* kDialogueLayoutFormat = "factoria.dialogue.layout/1";
// {format, file, nodes: {name: {x, y}}}, positions rounded to whole numbers.
Json dialogue_layout_to_json(const std::string& dialoguePath, const std::map<std::string, DialoguePoint>& pins);
// The pins of a sidecar. A wrong shape is an error naming the JSON pointer ("/nodes/greeting/x must be a number"); numbers are clamped
// to +-100000.
Result<std::map<std::string, DialoguePoint>> dialogue_layout_from_json(const Json& json);

// ----------------------------------------------------------------------------------------------------------- runner errors --
// A runner error reads "<file>: line N: ..." (dialogue_runner.h): the line N, or 0 when the message names none.
int dialogue_error_line(const std::string& message);
// The 1-based character column in `lineText` of the first `quoted` piece of the message that the line holds, else 1: the runner quotes
// the condition or statement it could not run.
int dialogue_error_column(const std::string& message, std::string_view lineText);

}  // namespace fa::editor
