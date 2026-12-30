// The diagram of an animation graph on the toolkit's canvas: its arrows and nodes as items (AnimDiagram), and what the
// pointer and the keys do there beyond a canvas, the port that makes a transition first (AnimDiagramTool). Neither edits
// anything: the panel (anim_graph_panel.h) reads what was asked and runs it.
#pragma once

#include <cstddef>
#include <cstdint>
#include <map>
#include <optional>
#include <string>
#include <vector>

#include "anim_graph_model.h"
#include "fa/toolui/widgets/canvas.h"

namespace fa::editor {

// The findings of anim.check about one node or one arrow.
struct AnimMark {
    int errors = 0, warnings = 0;
    std::string text;
    friend bool operator==(const AnimMark&, const AnimMark&) = default;
};

// What the running machine (or a scrubbed moment) adds to the diagram.
struct AnimDiagramLive {
    std::string active;          // the state path it is in; "": not playing
    std::string scrubbed;        // the state path of the scrubbed moment; "": none
    std::string ranFrom, ranTo;  // the ends of the transition taken last, by state path
    float fade = -1.0f;          // how far the cross fade has come, 0..1; < 0: none
    friend bool operator==(const AnimDiagramLive&, const AnimDiagramLive&) = default;
};

// The items are the arrows first (under) and then the nodes. A node is "s:<name>" when it is a state and "p:<name>" when
// it is entry, any state or exit (a state may be called "entry"); an arrow is "t:<index of the transition>", or
// "e:<n>" for one that leaves the entry node. It keeps a copy of the level it draws.
class AnimDiagram final : public toolui::CanvasModel {
public:
    // The level on screen, and the path of its machine ("" the outermost).
    void set(const AnimView& view, const std::string& machine);
    void set_marks(std::map<std::string, AnimMark> nodes, std::map<int, AnimMark> edges);  // by node name, by index
    bool set_live(const AnimDiagramLive& live);                                            // true: something changed
    void set_single(const std::string& key);  // the one node that is selected: it shows its port
    const AnimDiagramLive& live() const { return live_; }
    bool marked(const std::string& name) const { return marks_.count(name) > 0; }
    std::string mark_text(const std::string& name) const {  // what was found about a node, "" nothing
        const auto it = marks_.find(name);
        return it == marks_.end() ? std::string() : it->second.text;
    }
    // Another value whenever what is drawn of it changed and its rects did not.
    std::uint64_t paint() const { return paint_; }

    // The nodes of `keys` are dragged: each move() is from where they were, end_move() puts them back.
    void begin_move(const std::vector<std::string>& keys);
    void move(double dx, double dy);
    void end_move();
    // Where the dragged nodes are now, by layout key, rounded to 4: what one move of the model takes.
    std::map<std::string, Vec2> moved_places() const;

    const std::vector<AnimViewNode>& nodes() const { return view_.nodes; }
    const std::vector<AnimViewEdge>& edges() const { return view_.edges; }
    // The index into nodes() / edges() of an item key, -1 when there is none.
    int node_of(const std::string& key) const;
    int edge_of(const std::string& key) const;
    std::string node_key(int node) const;
    std::string edge_key(int edge) const;
    std::string transition_item(int index) const;  // of the transition with this index on the level; "" none
    std::string state_item(const std::string& name) const { return "s:" + name; }
    // The node whose port is within `reach` canvas units of `at`; -1 none. The exit node has no port.
    int port_at(toolui::CanvasPoint at, double reach) const;
    int node_at(toolui::CanvasPoint at) const;
    // A node or an arrow whose name is shared by a state: pressing it selects nothing.
    bool shadowed(int node) const;
    toolui::CanvasRect node_rect(int node) const;
    toolui::CanvasPoint label_at(int edge) const;  // where the condition of an arrow is written
    int drawn() const { return drawn_; }           // nodes drawn since the last reset_drawn()
    void reset_drawn() { drawn_ = 0; }

    std::size_t count() const override { return view_.edges.size() + view_.nodes.size(); }
    std::string key(std::size_t i) const override { return keys_[i]; }
    toolui::CanvasRect rect(std::size_t i) const override;
    std::string name(std::size_t i) const override;
    std::uint64_t revision() const override { return revision_; }
    std::uint64_t moves() const override { return log_.count(); }
    bool moved_since(std::uint64_t since, std::vector<std::uint32_t>& out) const override {
        return log_.since(since, out);
    }
    bool movable(std::size_t i) const override;
    bool boxed(std::size_t i, const toolui::CanvasRect& area) const override;
    void carried(std::size_t i, std::vector<std::uint32_t>& out) const override;
    bool hit(std::size_t i, toolui::CanvasPoint at, double tolerance) const override;
    void draw(std::size_t i, toolui::CanvasPainter& painter, const toolui::CanvasItemState& state) const override;
    bool draws_over() const override { return true; }

    // The words a node or an arrow is drawn with, resolved by the panel.
    std::string anyText = "any state", historyText = "(history)";

private:
    void route(int edge, std::vector<toolui::CanvasPoint>& out) const;  // the path, with what is dragged
    toolui::CanvasRect bounds(int edge) const;
    void draw_node(int node, toolui::CanvasPainter& painter, const toolui::CanvasItemState& state) const;
    void draw_edge(int edge, toolui::CanvasPainter& painter, const toolui::CanvasItemState& state) const;

    AnimView view_;
    std::string machine_;
    std::vector<std::string> keys_;           // of the items
    std::vector<std::string> paths_;          // the state path of each node
    std::vector<std::vector<int>> incident_;  // the arrows of each node
    std::map<std::string, int> items_;        // key -> item
    std::map<std::string, AnimMark> marks_;
    std::map<int, AnimMark> edgeMarks_;
    AnimDiagramLive live_;
    std::string single_;
    std::vector<char> moving_;  // by node
    std::vector<int> movingList_;
    double dx_ = 0.0, dy_ = 0.0;
    std::uint64_t revision_ = 1, paint_ = 1;
    toolui::MoveLog log_;
    mutable std::vector<toolui::CanvasPoint> scratch_;
    mutable int drawn_ = 0;
};

// What a press or a key on the diagram asks of the panel.
struct AnimDiagramAsk {
    enum class Kind { None, Copy, Paste, Duplicate, AddClip, Rename, Link, GoUp, Nudge, Fit };
    Kind kind = Kind::None;
    std::string from, to;  // Link: the node it leaves and the one it reaches (node names); Rename: `from`
    bool fromEntry = false;
    toolui::CanvasPoint at;  // AddClip, Paste: where
    double dx = 0, dy = 0;   // Nudge
    bool repeat = false;     // Nudge: of a key held down, so it joins the step of Undo its press made
};

// The tool of the canvas: the port of a node (a drag from it makes a transition), the link mode of T and of the menu (the
// next press says where it goes) and the keys of the graph.
class AnimDiagramTool final : public toolui::CanvasTool {
public:
    explicit AnimDiagramTool(AnimDiagram& diagram) : diagram_(diagram) {}

    // Said by the panel before each build.
    bool editable = true;
    std::uint8_t primary = toolui::mods::kCtrl;  // "Mod": Cmd on macOS
    std::string selectedNode;                    // the one selected node's key, "" when not exactly one
    bool nodesSelected = false, anySelected = false;
    bool inMachine = false;
    double zoom = 1.0;
    toolui::CanvasPoint pointer;  // where the pointer is, or where a new state goes without one
    toolui::CanvasPoint away;     // where a new state goes when the pointer is elsewhere

    // What was asked since the last call, in order.
    std::vector<AnimDiagramAsk> take();
    // The link mode: the next press on a node makes the transition from `node` (an item key).
    void start_link(const std::string& node);
    void cancel_link();
    bool linking() const { return linking_; }
    bool link_from_entry() const { return fromEntry_; }
    // The pointer moved while linking: true when the picture has to be made again.
    bool point(toolui::CanvasPoint at);

    bool press(toolui::CanvasPoint at, std::uint8_t modifiers, int presses) override;
    void drag(toolui::CanvasPoint at, bool ended, bool cancelled) override;
    bool key(const toolui::FieldInput& input) override;
    bool wants_escape() const override { return linking_ || inMachine; }
    std::uint64_t drawn() const override { return drawn_; }
    // The line of a transition being made, from its port to the pointer.
    void draw_overlay(toolui::CanvasPainter& painter) const;

private:
    void finish(toolui::CanvasPoint at);
    void ask(AnimDiagramAsk::Kind kind);

    AnimDiagram& diagram_;
    std::vector<AnimDiagramAsk> asked_;
    std::string from_;  // the item key the link leaves
    bool linking_ = false, dragging_ = false, fromEntry_ = false;
    toolui::CanvasPoint to_;
    std::uint64_t drawn_ = 1;
};

}  // namespace fa::editor
