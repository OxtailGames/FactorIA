// The logic of the Animation panel's "Graph" tab with no ImGui and no window (docs/editor/EDITOR_ANIMATION_GRAPH.md): the
// animation graph being viewed (a *.animgraph.json file, or the inline fields of one Animator), the level of it on screen
// (a layer, and a machine inside it), where each node sits, what a click hits, and the animator.* calls every edit makes.
// anim_graph_panel.cpp draws it; anim_graph_tests.cpp and the autotest drive it.
//
// ONE SET OF CODE. The model never writes a file: every edit is the animator.* call an AI would make, and each writing call
// returns its own `undo` (animator.restore with what was there). An edit that takes several calls (paste, delete of several
// states) merges those into ONE, and rolls back what it had done when a later call is refused.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <map>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/core/math.h"

namespace fa::editor {

using AnimGraphCall = std::function<CommandResult(const std::string& name, const Json& args)>;

// ------------------------------------------------------------------------------------------------------------- the view --
enum class AnimNodeKind { Clip, Blend, Machine, Entry, Any, Exit };

inline constexpr float kAnimNodeW = 176.0f, kAnimNodeH = 52.0f;         // a state, in graph units
inline constexpr float kAnimPseudoW = 92.0f, kAnimPseudoH = 32.0f;      // entry, any state, exit
inline constexpr float kAnimColumnStep = 300.0f, kAnimRowStep = 96.0f;  // the automatic layout

struct AnimViewNode {
    std::string
        key;  // the layout key of animator.set_layout: the state path, or "*", "entry", "exit" after the machine
    std::string name;  // the state's name ("*", "entry" and "exit" for the others)
    AnimNodeKind kind = AnimNodeKind::Clip;
    std::string detail;  // "walk", "2D blend: x, y", "3 states"
    float x = 0, y = 0, w = kAnimNodeW, h = kAnimNodeH;
    bool start = false;    // where this level starts
    bool history = false;  // a machine with "history": true
    bool is_state() const {
        return kind == AnimNodeKind::Clip || kind == AnimNodeKind::Blend || kind == AnimNodeKind::Machine;
    }
};

struct AnimViewEdge {
    int index = -1;                // in this level's `transitions`; -1: an arrow of `entry`, which is no transition
    int from = -1, to = -1;        // indices into AnimView::nodes
    std::string label;             // the condition: "speed > 0.1", "on finish", "exit 1"
    int slot = 0, slots = 1;       // several arrows between the same two nodes, side by side
    bool fromMachineExit = false;  // an "onExit": what follows a machine that ends
    std::vector<Vec2> path;        // the line in graph units, source border first; a loop for from == to
};

struct AnimView {
    std::vector<AnimViewNode> nodes;  // states in the order of the file, then entry, any state and exit
    std::vector<AnimViewEdge> edges;
    int find(const std::string& key) const;        // a node by its key, or -1
    int find_name(const std::string& name) const;  // a node by its name, a state before entry, * and exit; or -1
};

// The view of one level: `states`, `transitions` and `entry` of a machine (or of a graph or layer: `entry` then is the start
// state's name, or null for the first state), the saved positions of the graph file (`layout`, keys as above) and the
// machine's path ("" = the outermost level). The same input always gives the same view.
AnimView build_anim_view(const Json& states, const Json& transitions, const Json& entry, const Json& layout,
                         const std::string& machine);

// The node under (x, y), the last drawn first, or -1. The arrow nearest to (x, y) within `reach` graph units, or -1.
int anim_hit_node(const AnimView& v, float x, float y);
int anim_hit_edge(const AnimView& v, float x, float y, float reach);

// "speed > 0.1", "on finish · exit 1": the text on a transition's arrow.
std::string anim_transition_label(const Json& t);

// Where a finding or an issue points: the layer ("" = base), the machine that holds the state or transition, the state's
// name ("" = none) and the transition's index in that machine (-1 = none). `doc` resolves /layers/N to a name.
struct AnimPlace {
    bool found = false;
    std::string layer, machine, state;
    int transition = -1;
};
// `part` of an anim.check finding: a JSON pointer ("/states/move/states/run/clip"), a state path ("move/run"),
// "layer NAME: path", or "layer NAME".
AnimPlace anim_place_of(const Json& doc, const std::string& part);

// The parameter names that complete the last word of a condition (all when it ends with an operator or is empty), and the
// text with `name` put in place of that word.
std::vector<std::string> anim_condition_completions(const std::string& text, const Json& params);
std::string anim_apply_completion(const std::string& text, const std::string& name);

// ---------------------------------------------------------------------------------------------------------------- edits --
struct AnimGraphEdit {
    bool ok = true;
    std::string error;  // what went wrong, with the command's hint
    Json undo;          // args of animator.restore that take the whole edit back; null when nothing was written
    Json result;        // of the last call
    // What the edit breaks without refusing it (the commands' `warnings`), as one line each.
    std::vector<std::string> warnings;
};

// The undo of two calls, the first one's state winning (it is the older one).
void anim_merge_undo(Json& into, const Json& later);

class AnimGraphModel {
public:
    AnimGraphModel(std::string projectDir, AnimGraphCall call);

    const std::string& project_dir() const { return projectDir_; }

    // A graph file (project-relative) or the inline fields of an entity; one of the two. False: error() says why.
    bool open(const std::string& graph, const std::string& entity);
    void close();
    bool is_open() const { return !graph_.empty() || !entity_.empty(); }
    bool loaded() const { return loaded_; }  // the last animator.get worked
    const std::string& graph() const { return graph_; }
    const std::string& entity() const { return entity_; }
    const std::string& error() const { return error_; }
    // Reads the graph again (animator.get). Call after anything else wrote it.
    bool reload();
    // Bumps whenever what the panel shows may have changed: cache against it.
    std::uint64_t generation() const { return generation_; }
    const Json& doc() const { return doc_; }  // what animator.get said
    std::string revision() const;

    // ------------------------------------------------------------------------------------------------------- navigation
    const std::string& layer() const { return layer_; }
    const std::string& machine() const { return machine_; }
    bool show_layer(const std::string& layer);      // "" = base; its outermost level
    bool show_machine(const std::string& machine);  // a machine's path, "" = the outermost level
    bool up();                                      // one level out; false at the outermost

    // The states and transitions of the level on screen (for an Animator: its own fields, not the merge with its file),
    // and a state by path (null when there is none).
    const Json& level_states() const;
    const Json& level_transitions() const;
    const Json& level_entry() const;  // the machine's `entry`, or the start state's name, or null
    const Json* state_def(const std::string& path) const;
    std::string state_path(const std::string& name) const { return machine_.empty() ? name : machine_ + "/" + name; }
    // The entry of `layers` on screen (null for the base).
    const Json& layer_def() const;

    const AnimView& view();

    // ------------------------------------------------------------------------------------------------------------ edits
    // Nodes moved by hand: animator.set_layout (a graph file; for an Animator's inline fields the positions live in this
    // model only). The first move of a level writes every node, so later states do not push the others around.
    AnimGraphEdit move_nodes(const std::map<std::string, Vec2>& positions);
    // `kind` Clip, Blend or Machine; `clip` is what it plays; `name` is made unique.
    AnimGraphEdit add_state(AnimNodeKind kind, const std::string& name, const std::string& clip, Vec2 at);
    // States by name and transitions by index of this level, in one step. Transitions to or from a removed state go with it.
    AnimGraphEdit remove(const std::vector<std::string>& states, const std::vector<int>& transitions);
    AnimGraphEdit rename_state(const std::string& name, const std::string& newName);
    // The states `names` with the transitions among them, as text for the clipboard.
    std::string copy(const std::vector<std::string>& names) const;
    // What copy() made, placed with its top left corner at `at`. `made` gets the new names.
    AnimGraphEdit paste(const std::string& text, Vec2 at, std::vector<std::string>* made = nullptr);
    AnimGraphEdit duplicate(const std::vector<std::string>& names, std::vector<std::string>* made = nullptr);
    // `from` and `to` are names of this level; "*" and "exit" work. `extra` holds the condition and the other keys.
    AnimGraphEdit add_transition(const std::string& from, const std::string& to, const Json& extra,
                                 bool onExit = false);
    // Sets the keys of `fields` of transition `index` (null removes one).
    AnimGraphEdit set_transition(int index, const Json& fields);
    AnimGraphEdit move_transition(int index, int toIndex);  // its priority among the others
    AnimGraphEdit set_state(const std::string& name, const Json& fields);
    AnimGraphEdit set_start(const std::string& name);  // where this level starts
    AnimGraphEdit set_machine(const Json& fields);     // keys of the machine on screen: `entry`, `history`
    AnimGraphEdit set_param(const std::string& name, const Json& value);
    AnimGraphEdit remove_param(const std::string& name);
    AnimGraphEdit set_layer(const std::string& layer, const Json& fields);
    AnimGraphEdit remove_layer(const std::string& layer);
    AnimGraphEdit move_layer(const std::string& layer, int toIndex);
    AnimGraphEdit set_mask(const std::string& name, const Json& mask);  // a graph file only
    // A layer's own mask kept under a name in the file, and the layer pointed at it.
    AnimGraphEdit name_mask(const std::string& layer, const std::string& name, const Json& mask);
    AnimGraphEdit run(const std::string& command, const Json& args);  // the fix of a finding
    // An undo or redo step: animator.restore. The result's `undo` is the other direction.
    AnimGraphEdit restore(const Json& restoreArgs);

private:
    struct Batch;
    Json target_args() const;
    CommandResult call(const std::string& name, const Json& args);
    std::string fail_text(const CommandResult& r) const;
    AnimGraphEdit one(const std::string& command, Json args, bool withLayer, bool withMachine);
    AnimGraphEdit refused(const std::string& why) const;
    std::string unique_state_name(const std::string& base, const std::vector<std::string>& taken) const;
    const Json* level() const;  // the object that holds `states` of the level on screen
    void touched();
    std::size_t file_seen_now() const;  // a hash of the graph file's text as it is on disk; 0 for inline fields

    std::string projectDir_;
    std::size_t fileSeen_ = 0;  // file_seen_now() when the file was last read or written by this
    AnimGraphCall call_;
    std::string graph_, entity_, layer_, machine_, error_;
    Json doc_;
    bool loaded_ = false;
    std::uint64_t generation_ = 1, viewGeneration_ = 0;
    AnimView view_;
    std::map<std::string, Vec2> local_;  // positions of an Animator's inline fields, which no file holds
};

}  // namespace fa::editor
