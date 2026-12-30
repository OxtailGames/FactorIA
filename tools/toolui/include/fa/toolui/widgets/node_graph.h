// A graph of nodes on the canvas (docs/design/TOOLUI_CANVAS.md): nodes with typed sockets and any widget inside, links
// between an output and an input, groups, a minimap and an automatic layout. The graph is the host's: the widget reads
// it through GraphModel and reports what was done to it; it keeps no document and changes nothing by itself.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/toolui/widgets/canvas.h"

namespace fa::toolui {

inline constexpr std::size_t kMaxGraphNodes = 20000;
inline constexpr std::size_t kMaxGraphLinks = 40000;
inline constexpr std::size_t kMaxGraphSockets = 64;  // of one side of a node
inline constexpr double kGraphHeader = 24.0;         // canvas units: the title of a node or a group
inline constexpr double kGraphRow = 20.0;            // a row of sockets
inline constexpr double kGraphPadding = 8.0;         // around the widgets of a node
inline constexpr double kGraphFieldAt = 72.0;        // from a node's left edge: where a socket's widget starts

struct GraphSocket {
    std::string key, name;
    std::string type;   // an output feeds an input of the same type; empty takes or gives any
    bool many = false;  // an input that takes several links (an output always feeds as many as are asked)
    // The colour of its dot and of the wires that leave it (a colour that is data: the host's kind of value), none: the
    // theme's.
    std::optional<Color> color;
    // Of an input: room in its row for a widget of the host's (GraphViewProps::field), this many canvas units wide,
    // from kGraphFieldAt; its label is cut before it. 0: none. The row's output label is drawn from the right edge,
    // so leave it room.
    double field = 0.0;
};

struct GraphNode {
    std::string key;  // unique in the graph; must not begin with "group:"
    std::string title;
    CanvasPoint at;  // top left, canvas units (y downwards)
    double width = 180.0;
    double body = 0.0;  // height of the widgets inside, canvas units (GraphViewProps::body), 0: none
    double row = 0.0;   // height of its socket rows, canvas units (16 to 64), 0: kGraphRow
    std::vector<GraphSocket> inputs, outputs;
    bool movable = true;
    // What the host says about a node besides its title: a word at the right of its header and the colour of its edge
    // (errors, the one that is running). The selection and the keyboard are drawn over the edge.
    std::string badge;
    std::optional<ColorRole> outline;
};

// A socket of a node.
struct GraphPort {
    std::string node, socket;
    bool output = false;
    friend bool operator==(const GraphPort&, const GraphPort&) = default;
};

struct GraphLink {
    std::string fromNode, fromSocket;  // an output
    std::string toNode, toSocket;      // an input
    friend bool operator==(const GraphLink&, const GraphLink&) = default;
};

// How one link is drawn besides the usual: a few words at its middle (shown while the nodes are read, at a zoom of
// 60 % or more) and its colour.
struct GraphLinkLook {
    std::string label;
    std::optional<ColorRole> color;
};

// A titled frame behind the nodes. Dragged by its title, it takes the nodes whose middle is inside it.
struct GraphGroup {
    std::string key, title;
    CanvasRect rect;
};

class GraphModel : public ModelLife {
public:
    virtual ~GraphModel() = default;
    virtual std::size_t node_count() const = 0;
    virtual GraphNode node(std::size_t i) const = 0;
    virtual std::size_t link_count() const { return 0; }
    virtual GraphLink link(std::size_t) const { return {}; }
    // Of link `i`; read with the graph (a new revision() reads it again).
    virtual GraphLinkLook link_look(std::size_t) const { return {}; }
    virtual std::size_t group_count() const { return 0; }
    virtual GraphGroup group(std::size_t) const { return {}; }
    // Changes whenever anything above does: the widget reads the graph again only then. A change of places alone may
    // be told by moves() instead.
    virtual std::uint64_t revision() const = 0;
    // Another value when some nodes or groups are elsewhere and nothing else is other: the widget then reads their
    // places again, so that a host that moves them while they are dragged pays for what it moved.
    virtual std::uint64_t moves() const { return 0; }
    // Appends the nodes and groups that moved since moves() was `since` (one may be there twice). False: it cannot say,
    // and every place is read again.
    virtual bool moved_since(std::uint64_t, std::vector<std::uint32_t>& /*nodes*/,
                             std::vector<std::uint32_t>& /*groups*/) const {
        return false;
    }
    // What is read after a move. Give them when node() and group() copy a lot.
    virtual CanvasPoint node_at(std::size_t i) const { return node(i).at; }
    virtual CanvasRect group_rect(std::size_t i) const { return group(i).rect; }
    // Why this output cannot feed that input, a text key or literal, or nothing when it can. Asked after the built-in
    // rules (a different node, matching types, not linked already).
    virtual std::optional<Text> refuses(const GraphPort&, const GraphPort&) const { return std::nullopt; }
};

// A graph held in vectors, for a host that has nothing better. Call changed() after touching them, or moved_node() and
// moved_group() for a place alone.
class VectorGraphModel : public GraphModel {
public:
    std::vector<GraphNode> nodes;
    std::vector<GraphLink> links;
    std::vector<GraphLinkLook> looks;  // of the links, in their order; may be shorter
    std::vector<GraphGroup> groups;
    void changed() { ++revision_; }
    void moved_node(std::size_t i) { log_.add(2 * i, nodes.size() + groups.size()); }
    void moved_group(std::size_t i) { log_.add(2 * i + 1, nodes.size() + groups.size()); }
    std::uint64_t moves() const override { return log_.count(); }
    bool moved_since(std::uint64_t since, std::vector<std::uint32_t>& movedNodes,
                     std::vector<std::uint32_t>& movedGroups) const override {
        std::vector<std::uint32_t> entries;
        if (!log_.since(since, entries)) return false;
        for (const std::uint32_t e : entries) (e % 2 ? movedGroups : movedNodes).push_back(e / 2);
        return true;
    }
    CanvasPoint node_at(std::size_t i) const override { return nodes[i].at; }
    CanvasRect group_rect(std::size_t i) const override { return groups[i].rect; }
    std::size_t node_count() const override { return nodes.size(); }
    GraphNode node(std::size_t i) const override { return nodes[i]; }
    std::size_t link_count() const override { return links.size(); }
    GraphLink link(std::size_t i) const override { return links[i]; }
    GraphLinkLook link_look(std::size_t i) const override { return i < looks.size() ? looks[i] : GraphLinkLook{}; }
    std::size_t group_count() const override { return groups.size(); }
    GraphGroup group(std::size_t i) const override { return groups[i]; }
    std::uint64_t revision() const override { return revision_; }

private:
    std::uint64_t revision_ = 1;
    MoveLog log_;
};

// How tall a node is drawn: its title, a row for each socket of its longer side and its widgets.
double graph_node_height(const GraphNode& node);
// Where a socket is, the middle of its dot: inputs on the left edge, outputs on the right one.
CanvasPoint graph_socket_at(const GraphNode& node, bool output, std::size_t index);

// ---- Layout ----------------------------------------------------------------------------------------------------------

struct GraphLayoutNode {
    double width = 180.0, height = 60.0;
};

struct GraphLayoutOptions {
    double columnGap = 80.0, rowGap = 24.0;
};

// Places nodes in columns from left to right, each node right of those that feed it, ordered to cross few links. `edges`
// go from one index to another; links that close a cycle and indices out of range are left out. A pure function: the same
// input gives the same places, the top left of each node, with the whole starting at (0, 0).
std::vector<CanvasPoint> graph_layout(std::span<const GraphLayoutNode> nodes,
                                      std::span<const std::pair<std::size_t, std::size_t>> edges,
                                      const GraphLayoutOptions& options = {});
// The same for a graph: the key and the new place of every node.
std::vector<std::pair<std::string, CanvasPoint>> graph_auto_layout(const GraphModel& model,
                                                                   const GraphLayoutOptions& options = {});

// ---- The widget ------------------------------------------------------------------------------------------------------

// What the pointer is over, for GraphViewProps::hoverTooltip: a socket, a link or a node (at most one of them is set,
// `node` also being the node of the socket).
struct GraphHover {
    std::string node;
    std::optional<GraphPort> socket;
    std::optional<GraphLink> link;
};

struct GraphViewProps {
    Text name;
    const GraphModel* model = nullptr;
    CanvasView* view = nullptr;      // null: the widget keeps it
    Selection* selection = nullptr;  // of node keys, and of "group:<key>"; null: the widget keeps it
    bool grid = true;
    bool snapGrid = false;
    bool minimap = true;
    CanvasLimits limits;  // how far in and out the view goes
    // The widgets of one node, declared inside a box of its width and `body` high. Only for the nodes on screen, and only
    // at a zoom of 60 % or more: below it they cannot be read.
    std::function<void(Ui&, std::string_view node)> body;
    // The widget of one input that has room for it (GraphSocket::field), declared inside a box of that width and the
    // row's height; with the same limits as `body`.
    std::function<void(Ui&, std::string_view node, std::string_view socket)> field;
    std::function<DropVerdict(const DragData&, CanvasPoint)> accept;
    Text placeholder;
    Text tooltip;
    // The tooltip of what the pointer is over, in place of `tooltip` when it is not empty. Asked only while the pointer
    // is over something of the graph.
    std::function<Text(const GraphHover&)> hoverTooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};

// Where nodes and groups are while they are dragged (or nudged): the new places, not the distance.
struct GraphMove {
    std::vector<std::pair<std::string, CanvasPoint>> nodes, groups;  // key and new top left
    bool started = false, ended = false;
    bool cancelled = false;  // given up: the places are those they had
    std::string target{};    // Ui::edit_target() when it began
};

struct GraphCreate {
    GraphPort from;  // the socket a link was dragged from onto the empty canvas
    CanvasPoint at;  // where it was let go
};

struct GraphViewResult : WidgetResult {  // `changed`: what is selected is another set
    std::optional<GraphMove> move;
    std::optional<GraphLink> linked;    // make this link
    std::vector<GraphLink> unlinked;    // and remove these (a replaced one, a detached one, Delete)
    std::optional<GraphCreate> create;  // offer to make a node here, linked to `from`
    std::string refused;                // why the link let go was not made, in the language in use
    std::optional<GraphLink> selectedLink;
    std::optional<std::string> activated;                // the key of a node
    std::optional<std::string> picked;                   // a node clicked: pressed and let go without a drag
    std::vector<std::string> removeNodes, removeGroups;  // Delete was pressed
    std::optional<CanvasContext> context;                // key: a node, "group:<key>" or empty
    std::optional<GraphLink> contextLink;                // the context menu is over this link
    std::optional<CanvasPoint> doubleClicked;            // on the empty canvas
    std::optional<CanvasDrop> dropped;
    bool viewChanged = false;
    std::size_t visible = 0;  // the nodes and groups this build drew
    std::size_t bodies = 0;   // and the nodes whose widgets it declared
    std::size_t fields = 0;   // and the sockets whose widget it declared
};

// The pointer: a drag from a socket makes a link (from a linked input, it takes the link off it), a press on a link
// selects it, the rest is the canvas. The keyboard: the canvas's, and C on the selected node starts a link (up and down
// choose a socket, Enter takes it, up and down choose where it goes, Enter links, Delete removes the links of the socket,
// Escape gives up); Delete removes the selected link.
GraphViewResult node_graph(Ui& ui, std::string_view key, const GraphViewProps& props);

}  // namespace fa::toolui
