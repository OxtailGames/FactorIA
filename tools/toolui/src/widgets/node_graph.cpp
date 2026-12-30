// node_graph() and the automatic layout: fa/toolui/widgets/node_graph.h. The graph is shown by a canvas_view(): an
// adapter reads the host's model into a copy, is the canvas's model (groups first, then nodes) and its tool (sockets,
// links, the minimap), and the widgets of the visible nodes are declared inside the canvas's node.
#include "fa/toolui/widgets/node_graph.h"

#include <algorithm>
#include <cmath>
#include <limits>
#include <numeric>
#include <unordered_map>
#include <unordered_set>
#include <utility>

#include "canvas_core.h"
#include "fa/toolui/menu_model.h"
#include "widget.h"

namespace fa::toolui {

namespace {

using canvasui::BoxIndex;
using canvasui::Stamp;

constexpr float kDot = 4.0f;          // radius of a socket, canvas units
constexpr double kShortBadge = 12.0;  // for a badge of one or two characters
constexpr float kSocketReach = 9.0f;  // logical units around a socket that take a press
constexpr float kLinkReach = 5.0f;    // and around a link
constexpr float kLinkLabel = 160.0f;  // canvas units a link's words may take
constexpr double kBodyZoom = 0.6;     // below it the widgets of a node are not declared
constexpr float kMapWidth = 160.0f, kMapHeight = 110.0f, kMapMargin = 8.0f;
constexpr std::size_t kMaxTargets = 4096;  // that the keyboard cycles through
constexpr std::size_t kMapBoxes = 1000;    // past it the minimap shows cells, not nodes
constexpr float kFarZoom = 0.3f;           // under it a node is drawn as one box and a link as a straight line
constexpr std::string_view kGroupKey = "group:";

// ---- Geometry --------------------------------------------------------------------------------------------------------

double row_count(const GraphNode& node) {
    return double(std::min(kMaxGraphSockets, std::max(node.inputs.size(), node.outputs.size())));
}

double node_width(const GraphNode& node) { return std::clamp(canvas_clean(node.width), 40.0, 4000.0); }
double body_height(const GraphNode& node) { return std::clamp(canvas_clean(node.body), 0.0, 4000.0); }
double row_height(const GraphNode& node) {
    const double row = canvas_clean(node.row);
    return row > 0.0 ? std::clamp(row, 16.0, 64.0) : kGraphRow;
}

CanvasRect body_rect(const GraphNode& node, const CanvasRect& r) {
    return {r.x + kGraphPadding, r.y + kGraphHeader + row_count(node) * row_height(node),
            std::max(0.0, r.w - 2.0 * kGraphPadding), body_height(node)};
}

struct Curve {
    CanvasPoint a, b, c, d;
};

// From an output to an input: it leaves and arrives level.
Curve curve_of(CanvasPoint from, CanvasPoint to) {
    const double reach = std::max(40.0, std::abs(to.x - from.x) * 0.5);
    return {from, {from.x + reach, from.y}, {to.x - reach, to.y}, to};
}

CanvasRect hull(const Curve& c) { return CanvasRect::between(c.a, c.d).united(CanvasRect::between(c.b, c.c)); }

// `straight`: from its start to its end, as it is drawn far away.
double distance(const Curve& c, CanvasPoint p, bool straight) {
    double best = 4.0 * kCanvasLimit * kCanvasLimit;
    CanvasPoint from = c.a;
    const int steps = straight ? 1 : 32;
    for (int i = 1; i <= steps; ++i) {
        const double t = double(i) / double(steps), u = 1.0 - t;
        const double w0 = u * u * u, w1 = 3.0 * u * u * t, w2 = 3.0 * u * t * t, w3 = t * t * t;
        const CanvasPoint to{w0 * c.a.x + w1 * c.b.x + w2 * c.c.x + w3 * c.d.x,
                             w0 * c.a.y + w1 * c.b.y + w2 * c.c.y + w3 * c.d.y};
        const double dx = to.x - from.x, dy = to.y - from.y, length = dx * dx + dy * dy;
        const double along =
            length > 0.0 ? std::clamp(((p.x - from.x) * dx + (p.y - from.y) * dy) / length, 0.0, 1.0) : 0.0;
        const double x = from.x + dx * along - p.x, y = from.y + dy * along - p.y;
        best = std::min(best, x * x + y * y);
        from = to;
    }
    return std::sqrt(best);
}

// ---- What was read ---------------------------------------------------------------------------------------------------

struct Port {
    std::uint32_t node = 0, socket = 0;
    bool output = false;
    friend bool operator==(const Port&, const Port&) = default;
};

struct Wire {
    std::uint32_t from = 0, fromSocket = 0, to = 0, toSocket = 0;
};

// A copy of the host's graph: nothing that draws, hits or lists holds on to the host's model.
// What of the model is not shown, and why: told at every build.
struct LeftOut {
    std::size_t nodes = 0, links = 0, groups = 0;  // what the model has, when that is more than is shown
    bool sockets = false;                          // a node has more than are shown
    bool keys = false;                             // a node, group or socket with no key, or with another one's
    std::size_t loose = 0;                         // links to a node or a socket that is not there
    std::string firstLoose;
};

constexpr std::uint32_t kNotShown = ~std::uint32_t(0);

struct Graph {
    LeftOut left;
    std::vector<std::uint32_t> nodeOf, groupOf;  // where a node or a group of the model is here, or kNotShown
    std::vector<GraphNode> nodes;
    std::vector<GraphGroup> groups;
    std::vector<CanvasRect> rects;                              // of the nodes
    std::vector<Wire> wires;                                    // the links whose ends exist
    std::vector<GraphLinkLook> looks;                           // of each wire
    std::vector<std::vector<std::uint32_t>> wiresOf;            // by node
    std::unordered_map<std::string_view, std::uint32_t> byKey;  // views into nodes
    BoxIndex nodeBoxes, wireBoxes;
    std::optional<CanvasRect> bounds;

    std::optional<std::uint32_t> node(std::string_view key) const {
        const auto it = byKey.find(key);
        if (it == byKey.end()) return std::nullopt;
        return it->second;
    }
    const std::vector<GraphSocket>& sockets(std::uint32_t node, bool output) const {
        return output ? nodes[node].outputs : nodes[node].inputs;
    }
    const GraphSocket& socket(const Port& p) const { return sockets(p.node, p.output)[p.socket]; }
    CanvasPoint at(const Port& p) const { return graph_socket_at(nodes[p.node], p.output, p.socket); }
    Curve curve(const Wire& w) const {
        return curve_of(at({w.from, w.fromSocket, true}), at({w.to, w.toSocket, false}));
    }
    std::optional<std::uint32_t> socket_of(std::uint32_t node, bool output, std::string_view key) const {
        const std::vector<GraphSocket>& list = sockets(node, output);
        for (std::size_t k = 0; k < list.size(); ++k)
            if (list[k].key == key) return std::uint32_t(k);
        return std::nullopt;
    }
    std::optional<Port> port(const GraphPort& p) const {
        const auto n = node(p.node);
        if (!n) return std::nullopt;
        const auto k = socket_of(*n, p.output, p.socket);
        if (!k) return std::nullopt;
        return Port{*n, *k, p.output};
    }
    GraphPort named(const Port& p) const { return {nodes[p.node].key, socket(p).key, p.output}; }
    GraphLink named(const Wire& w) const {
        return {nodes[w.from].key, nodes[w.from].outputs[w.fromSocket].key, nodes[w.to].key,
                nodes[w.to].inputs[w.toSocket].key};
    }
    std::optional<std::uint32_t> wire(const GraphLink& link) const {
        const auto n = node(link.toNode);
        if (!n) return std::nullopt;
        for (const std::uint32_t w : wiresOf[*n])
            if (named(wires[w]) == link) return w;
        return std::nullopt;
    }
    // The first link that feeds an input.
    std::optional<std::uint32_t> feeding(const Port& input) const {
        for (const std::uint32_t w : wiresOf[input.node])
            if (wires[w].to == input.node && wires[w].toSocket == input.socket) return w;
        return std::nullopt;
    }
    bool used(const Port& p) const {
        for (const std::uint32_t w : wiresOf[p.node]) {
            const Wire& wire = wires[w];
            if (p.output ? wire.from == p.node && wire.fromSocket == p.socket
                         : wire.to == p.node && wire.toSocket == p.socket)
                return true;
        }
        return false;
    }
};

// Leaves out the sockets past the limit, and those with no key or with the key of one before them.
void clean(std::vector<GraphSocket>& sockets, LeftOut& left) {
    if (sockets.size() > kMaxGraphSockets) sockets.resize(kMaxGraphSockets), left.sockets = true;
    std::size_t kept = 0;
    for (std::size_t k = 0; k < sockets.size(); ++k) {
        bool bad = sockets[k].key.empty();
        for (std::size_t j = 0; j < kept && !bad; ++j) bad = sockets[j].key == sockets[k].key;
        if (bad) continue;
        if (kept != k) sockets[kept] = std::move(sockets[k]);
        ++kept;
    }
    if (kept != sockets.size()) sockets.resize(kept), left.keys = true;
}

std::shared_ptr<Graph> read(const GraphModel& model) {
    auto graph = std::make_shared<Graph>();
    const std::size_t nodes = std::min(model.node_count(), kMaxGraphNodes);
    if (model.node_count() > nodes) graph->left.nodes = model.node_count();
    graph->nodes.reserve(nodes);  // byKey keeps views into it
    graph->rects.reserve(nodes);
    graph->byKey.reserve(nodes);
    graph->nodeOf.assign(nodes, kNotShown);
    for (std::size_t i = 0; i < nodes; ++i) {
        GraphNode n = model.node(i);
        if (n.key.empty() || graph->byKey.contains(n.key)) {
            graph->left.keys = true;
            continue;
        }
        clean(n.inputs, graph->left);
        clean(n.outputs, graph->left);
        n.at = {canvas_clean(n.at.x), canvas_clean(n.at.y)};
        n.width = node_width(n);
        n.body = body_height(n);
        graph->rects.push_back({n.at.x, n.at.y, n.width, graph_node_height(n)});
        const auto here = std::uint32_t(graph->nodes.size());
        graph->nodes.push_back(std::move(n));
        graph->byKey.emplace(graph->nodes.back().key, here);
        graph->nodeOf[i] = here;
    }
    const std::size_t groups = std::min(model.group_count(), kMaxGraphNodes);
    if (model.group_count() > groups) graph->left.groups = model.group_count();
    graph->groups.reserve(groups);
    graph->groupOf.assign(groups, kNotShown);
    std::unordered_set<std::string_view> named;  // views into groups
    for (std::size_t i = 0; i < groups; ++i) {
        GraphGroup g = model.group(i);
        if (g.key.empty() || named.contains(g.key)) {
            graph->left.keys = true;
            continue;
        }
        g.rect = canvas_clean(g.rect);
        graph->groupOf[i] = std::uint32_t(graph->groups.size());
        graph->groups.push_back(std::move(g));
        named.insert(graph->groups.back().key);
    }

    const std::size_t links = std::min(model.link_count(), kMaxGraphLinks);
    if (model.link_count() > links) graph->left.links = model.link_count();
    graph->wiresOf.resize(graph->nodes.size());
    std::vector<CanvasRect> boxes;
    for (std::size_t i = 0; i < links; ++i) {
        const GraphLink link = model.link(i);
        const auto from = graph->node(link.fromNode), to = graph->node(link.toNode);
        const auto out = from ? graph->socket_of(*from, true, link.fromSocket) : std::nullopt;
        const auto in = to ? graph->socket_of(*to, false, link.toSocket) : std::nullopt;
        if (!out || !in) {
            if (graph->left.loose++ == 0)
                graph->left.firstLoose =
                    link.fromNode + "." + link.fromSocket + " to " + link.toNode + "." + link.toSocket;
            continue;
        }
        const auto w = std::uint32_t(graph->wires.size());
        graph->wires.push_back({*from, *out, *to, *in});
        graph->looks.push_back(model.link_look(i));
        graph->wiresOf[*from].push_back(w);
        if (*to != *from) graph->wiresOf[*to].push_back(w);
        boxes.push_back(hull(graph->curve(graph->wires.back())));
    }
    graph->wireBoxes.build(boxes);
    graph->nodeBoxes.build(graph->rects);
    for (const CanvasRect& r : graph->rects) graph->bounds = graph->bounds ? graph->bounds->united(r) : r;
    for (const GraphGroup& g : graph->groups) graph->bounds = graph->bounds ? graph->bounds->united(g.rect) : g.rect;
    return graph;
}

// Reads again where the nodes and groups that moved are, and puts them there. Appends what is another one, as items of
// the canvas (groups first); returns how many places were read.
std::size_t replace(const GraphModel& model, std::uint64_t since, Graph& graph, std::vector<std::uint32_t>& items) {
    std::vector<std::uint32_t> nodes, groups;  // as the model counts them
    if (!model.moved_since(since, nodes, groups)) {
        nodes.resize(graph.nodeOf.size());
        groups.resize(graph.groupOf.size());
        std::iota(nodes.begin(), nodes.end(), 0u);
        std::iota(groups.begin(), groups.end(), 0u);
    }
    const auto first = std::uint32_t(graph.groups.size());
    std::vector<std::uint32_t> wires;
    std::vector<std::uint8_t> listed(graph.wires.size(), 0);
    for (const std::uint32_t theirs : nodes) {
        if (theirs >= graph.nodeOf.size() || graph.nodeOf[theirs] == kNotShown) continue;
        const std::uint32_t i = graph.nodeOf[theirs];
        const CanvasPoint at = model.node_at(theirs);
        const CanvasPoint to{canvas_clean(at.x), canvas_clean(at.y)};
        CanvasPoint& was = graph.nodes[i].at;
        if (to.x == was.x && to.y == was.y) continue;
        was = to;
        graph.rects[i].x = to.x;
        graph.rects[i].y = to.y;
        graph.nodeBoxes.set(i, graph.rects[i]);
        items.push_back(first + i);
        for (const std::uint32_t w : graph.wiresOf[i])
            if (!listed[w]) listed[w] = 1, wires.push_back(w);
    }
    for (const std::uint32_t w : wires) graph.wireBoxes.set(w, hull(graph.curve(graph.wires[w])));
    for (const std::uint32_t theirs : groups) {
        if (theirs >= graph.groupOf.size() || graph.groupOf[theirs] == kNotShown) continue;
        const std::uint32_t g = graph.groupOf[theirs];
        const CanvasRect r = canvas_clean(model.group_rect(theirs));
        if (r == graph.groups[g].rect) continue;
        graph.groups[g].rect = r;
        items.push_back(g);
    }
    graph.nodeBoxes.refit();
    graph.wireBoxes.refit();
    graph.bounds = graph.nodeBoxes.bounds();
    for (const GraphGroup& g : graph.groups) graph.bounds = graph.bounds ? graph.bounds->united(g.rect) : g.rect;
    return nodes.size() + groups.size();
}

// ---- The minimap -----------------------------------------------------------------------------------------------------

struct Minimap {
    Rect area;                // pixels of the node; empty: there is none
    CanvasRect world;         // what it shows
    double k = 1.0;           // pixels per canvas unit
    double x = 0.0, y = 0.0;  // the pixel of the canvas point (0, 0)

    bool holds(Vec2 p) const {
        return area.w > 0.0f && p.x >= area.x && p.y >= area.y && p.x <= area.x + area.w && p.y <= area.y + area.h;
    }
    Rect to_px(const CanvasRect& r) const {
        return {float(x + r.x * k), float(y + r.y * k), float(std::max(1.0, r.w * k)), float(std::max(1.0, r.h * k))};
    }
    CanvasPoint to_canvas(Vec2 p) const { return {(double(p.x) - x) / k, (double(p.y) - y) / k}; }
};

// ---- The adapter -----------------------------------------------------------------------------------------------------

class GraphCanvas final : public CanvasModel, public CanvasTool {
public:
    std::shared_ptr<Graph> graph = std::make_shared<Graph>();

    // Set at every build, before the canvas.
    const GraphModel* source = nullptr;
    Ui* ui = nullptr;
    CanvasView* view = nullptr;
    Selection* selection = nullptr;
    GraphViewResult* out = nullptr;
    Vec2 size;  // pixels
    float scale = 1.0f;
    bool minimap = true, enabled = true;

    // What the gestures hold, by key: the graph may be read again in the middle of them.
    struct Pending {
        GraphPort from;
        std::optional<GraphLink> detached;  // taken off its input
        CanvasPoint end;
        Vec2 pressed;
        bool moved = false;
        std::optional<GraphPort> over;
        std::string why;
    };
    struct Connect {
        std::string node;
        std::size_t socket = 0;         // of the outputs and then the inputs
        std::optional<GraphPort> from;  // chosen: now where to
        std::vector<GraphPort> targets;
        std::size_t target = 0;
    };
    std::optional<Pending> pending;
    std::optional<Connect> connect;
    std::optional<GraphLink> selected;
    std::optional<GraphLink> hotLink;
    std::optional<GraphPort> hotSocket;
    std::optional<Minimap> mapping;  // the minimap as it was pressed, while it is dragged

    // Reads what of the model is another one; returns how many nodes, links and places that was.
    std::size_t sync(const GraphModel* model) {
        const bool same =
            model == source &&
            (!model || (!life_.expired() && model->revision() == seen_ && model->node_count() == nodeCount_ &&
                        model->link_count() == linkCount_ && model->group_count() == groupCount_));
        source = model;
        if (same) {
            if (!model || model->moves() == seenMoves_) return 0;
            const std::uint64_t since = std::exchange(seenMoves_, model->moves());
            std::vector<std::uint32_t> moved;
            const std::size_t looked = replace(*model, since, *graph, moved);
            // The last list stays until there is another one: the canvas may not have read it yet.
            if (!moved.empty()) {
                movedItems_ = std::move(moved);
                ++moves_;
            }
            return looked;
        }
        if (model) {
            life_ = model->watch();
            seen_ = model->revision();
            seenMoves_ = model->moves();
            nodeCount_ = model->node_count();
            linkCount_ = model->link_count();
            groupCount_ = model->group_count();
            graph = read(*model);
        } else {
            graph = std::make_shared<Graph>();
        }
        ++revision_;
        forget_what_is_gone();
        return std::max<std::size_t>(graph->nodes.size() + graph->wires.size(), 1);
    }

    CanvasTransform transform() const { return canvas_transform(*view, size, scale, false); }

    Minimap map() const {
        Minimap m;
        const float w = kMapWidth * scale, h = kMapHeight * scale, margin = kMapMargin * scale;
        if (!minimap || !graph->bounds || size.x < 2.0f * w || size.y < 2.0f * h) return m;
        m.area = {std::round(size.x - w - margin), std::round(size.y - h - margin), std::round(w), std::round(h)};
        const CanvasTransform t = transform();
        m.world = graph->bounds->united(t.to_canvas(Rect{0.0f, 0.0f, size.x, size.y}));
        const double pad = 4.0 * double(scale);
        m.k = std::min((double(m.area.w) - 2.0 * pad) / std::max(1.0, m.world.w),
                       (double(m.area.h) - 2.0 * pad) / std::max(1.0, m.world.h));
        m.x = double(m.area.x) + double(m.area.w) * 0.5 - m.world.center().x * m.k;
        m.y = double(m.area.y) + double(m.area.h) * 0.5 - m.world.center().y * m.k;
        return m;
    }

    // The top node at a canvas point.
    std::optional<std::uint32_t> node_under(CanvasPoint p) const {
        std::vector<std::uint32_t> near_;
        graph->nodeBoxes.query({p.x, p.y, 0.0, 0.0}, near_);
        return near_.empty() ? std::nullopt : std::optional<std::uint32_t>(near_.back());
    }

    // The nearest socket in reach. With a link being dragged from a socket, one that could take it (or the socket itself)
    // goes before one that never can: two nodes side by side have their sockets closer than the reach.
    std::optional<Port> socket_at(Vec2 px, const Port* from = nullptr) const {
        const CanvasTransform t = transform();
        const float reach = kSocketReach * scale;
        std::vector<std::uint32_t> near_;
        graph->nodeBoxes.query(t.to_canvas(Rect{px.x - reach, px.y - reach, 2.0f * reach, 2.0f * reach}), near_);
        std::optional<Port> best, other;
        float away = reach, otherAway = reach;
        for (std::size_t n = near_.size(); n-- > 0;) {
            const std::uint32_t i = near_[n];
            for (const bool output : {false, true})
                for (std::size_t k = 0; k < graph->sockets(i, output).size(); ++k) {
                    const Port port{i, std::uint32_t(k), output};
                    const Vec2 d = t.to_px(graph->at(port)) - px;
                    const float length = std::hypot(d.x, d.y);
                    const bool fits =
                        !from || port == *from || (port.node != from->node && port.output != from->output);
                    std::optional<Port>& kept = fits ? best : other;
                    float& least = fits ? away : otherAway;
                    if (length < least || (length == least && !kept)) least = length, kept = port;
                }
            if (graph->rects[i].contains(t.to_canvas(px))) break;  // it covers those under it
        }
        return best ? best : other;
    }

    std::optional<std::uint32_t> wire_at(CanvasPoint p) const {
        const double reach = double(kLinkReach * scale) / std::abs(transform().sx);
        std::vector<std::uint32_t> near_;
        graph->wireBoxes.query({p.x - reach, p.y - reach, 2.0 * reach, 2.0 * reach}, near_);
        for (std::size_t n = near_.size(); n-- > 0;)
            if (distance(graph->curve(graph->wires[near_[n]]), p, view->zoomX < double(kFarZoom)) <= reach)
                return near_[n];
        return std::nullopt;
    }

    // Why two sockets cannot be linked.
    std::optional<Text> refusal(const Port& a, const Port& b) const {
        if (a.node == b.node) return Text("toolui.graph.sameNode"_k);
        if (a.output == b.output)
            return a.output ? Text("toolui.graph.twoOutputs"_k) : Text("toolui.graph.twoInputs"_k);
        const Port from = a.output ? a : b, to = a.output ? b : a;
        const std::string &gives = graph->socket(from).type, &takes = graph->socket(to).type;
        if (!gives.empty() && !takes.empty() && gives != takes)
            return Text("toolui.graph.types"_k, Json{{"from", gives}, {"to", takes}});
        const GraphLink link{graph->nodes[from.node].key, graph->socket(from).key, graph->nodes[to.node].key,
                             graph->socket(to).key};
        if (graph->wire(link)) return Text("toolui.graph.linked"_k);
        return source ? source->refuses(graph->named(from), graph->named(to)) : std::nullopt;
    }

    void make_link(const Port& a, const Port& b) {
        const Port from = a.output ? a : b, to = a.output ? b : a;
        const GraphLink link{graph->nodes[from.node].key, graph->socket(from).key, graph->nodes[to.node].key,
                             graph->socket(to).key};
        if (!graph->socket(to).many) {
            for (const std::uint32_t w : graph->wiresOf[to.node]) {
                const Wire& wire = graph->wires[w];
                if (wire.to != to.node || wire.toSocket != to.socket) continue;
                const GraphLink old = graph->named(wire);
                if (std::find(out->unlinked.begin(), out->unlinked.end(), old) == out->unlinked.end())
                    out->unlinked.push_back(old);
            }
        }
        out->linked = link;
    }

    // ---- CanvasModel ----------------------------------------------------------------------------------------------

    std::size_t count() const override { return graph->groups.size() + graph->nodes.size(); }
    std::string key(std::size_t i) const override {
        if (i < graph->groups.size()) return std::string(kGroupKey) + graph->groups[i].key;
        return graph->nodes[i - graph->groups.size()].key;
    }
    CanvasRect rect(std::size_t i) const override {
        if (i < graph->groups.size()) return graph->groups[i].rect;
        return graph->rects[i - graph->groups.size()];
    }
    std::string name(std::size_t i) const override {
        const bool group = i < graph->groups.size();
        const std::string& title = group ? graph->groups[i].title : graph->nodes[i - graph->groups.size()].title;
        return title.empty() ? key(i) : title;
    }
    std::uint64_t revision() const override { return revision_; }
    std::uint64_t moves() const override { return moves_; }
    bool moved_since(std::uint64_t since, std::vector<std::uint32_t>& items) const override {
        if (since + 1 != moves_) return false;  // only the last ones are kept
        items.insert(items.end(), movedItems_.begin(), movedItems_.end());
        return true;
    }
    bool movable(std::size_t i) const override {
        return i < graph->groups.size() || graph->nodes[i - graph->groups.size()].movable;
    }
    bool boxed(std::size_t i, const CanvasRect& area) const override {
        if (i >= graph->groups.size()) return true;
        const CanvasRect& r = graph->groups[i].rect;
        return r.x >= area.x && r.y >= area.y && r.right() <= area.right() && r.bottom() <= area.bottom();
    }
    void carried(std::size_t i, std::vector<std::uint32_t>& items) const override {
        if (i >= graph->groups.size()) return;
        const CanvasRect& r = graph->groups[i].rect;
        std::vector<std::uint32_t> near_;
        graph->nodeBoxes.query(r, near_);
        for (const std::uint32_t n : near_)
            if (r.contains(graph->rects[n].center())) items.push_back(std::uint32_t(graph->groups.size()) + n);
    }
    bool hit(std::size_t i, CanvasPoint at, double) const override {
        CanvasRect r = rect(i);
        if (i < graph->groups.size()) r.h = std::min(r.h, kGraphHeader);  // by its title only
        return r.contains(at);
    }
    std::size_t part_count(std::size_t i) const override {
        if (i < graph->groups.size()) return 0;
        const GraphNode& n = graph->nodes[i - graph->groups.size()];
        return n.inputs.size() + n.outputs.size();
    }
    CanvasPart part(std::size_t i, std::size_t k) const override {
        const GraphNode& n = graph->nodes[i - graph->groups.size()];
        const bool output = k >= n.inputs.size();
        const std::size_t index = output ? k - n.inputs.size() : k;
        const GraphSocket& socket = output ? n.outputs[index] : n.inputs[index];
        const CanvasPoint at = graph_socket_at(n, output, index);
        CanvasPart out_;
        out_.key = (output ? "out." : "in.") + socket.key;
        out_.name = socket.name.empty() ? socket.key : socket.name;
        out_.rect = {at.x - 6.0, at.y - 6.0, 12.0, 12.0};
        return out_;
    }

    void draw(std::size_t i, CanvasPainter& painter, const CanvasItemState& state) const override {
        const Theme& theme = painter.theme();
        const float zoom = painter.zoom();
        const float radius = theme.radius(Radius::Medium) * std::min(1.0f, zoom);
        const CanvasRect r = rect(i);
        if (i < graph->groups.size()) {  // the frame and its title are under the links
            if (state.cursor)
                painter.border(r, painter.color(ColorRole::Focus), radius, theme.focusWidth);
            else if (state.selected)
                painter.border(r, painter.color(ColorRole::SelectedLine), radius);
            return;
        }
        const auto index = std::uint32_t(i - graph->groups.size());
        const GraphNode& n = graph->nodes[index];
        // Far out, where no text is read and a socket is less than a pixel: a node is one box, whatever it holds.
        if (zoom < kFarZoom) {
            painter.box(r, painter.color(state.selected ? ColorRole::SelectedLine
                                         : n.outline    ? *n.outline
                                         : state.hot    ? ColorRole::LineStrong
                                                        : ColorRole::Line));
            if (state.cursor) painter.border(r, painter.color(ColorRole::Focus), 0.0f, theme.focusWidth);
            return;
        }
        painter.box(r, painter.color(ColorRole::Raised), radius);
        if (state.selected) painter.box({r.x, r.y, r.w, kGraphHeader}, painter.color(ColorRole::Selected), radius);
        painter.line({r.x, r.y + kGraphHeader}, {r.right(), r.y + kGraphHeader}, painter.color(ColorRole::Line));
        if (state.cursor)
            painter.border(r, painter.color(ColorRole::Focus), radius, theme.focusWidth);
        else if (n.outline && !state.selected)
            painter.border(r, painter.color(*n.outline), radius, theme.focusWidth);
        else
            painter.border(r,
                           painter.color(state.selected ? ColorRole::SelectedLine
                                         : state.hot    ? ColorRole::LineStrong
                                                        : ColorRole::Line),
                           radius, 1.0f);

        CanvasTextLook look;
        look.scales = true;
        look.font = FontStep::Body;
        look.color = state.off ? ColorRole::TextOff : state.selected ? ColorRole::OnSelected : ColorRole::Text;
        const bool shortBadge = n.badge.size() <= 2;  // "!": the title keeps the rest
        const double badgeRoom = n.badge.empty() ? 0.0
                                 : shortBadge    ? kShortBadge
                                                 : std::max(0.0, r.w * 0.45 - kGraphPadding);
        look.maxWidth = float(std::max(0.0, r.w - 2.0 * kGraphPadding - badgeRoom));
        line_of_text(painter, {r.x + kGraphPadding, r.y}, kGraphHeader, name(i), look);
        if (!n.badge.empty()) {
            CanvasTextLook badge = look;
            badge.font = shortBadge ? FontStep::Body : FontStep::Small;
            badge.bold = shortBadge;
            if (!state.selected) badge.color = n.outline ? *n.outline : ColorRole::TextDim;
            badge.align = render::UiTextAlign::End;
            badge.maxWidth = float(badgeRoom);
            line_of_text(painter, {r.right() - kGraphPadding - badge.maxWidth, r.y}, kGraphHeader, n.badge, badge);
        }

        look.font = FontStep::Small;
        look.color = state.off ? ColorRole::TextOff : ColorRole::TextDim;
        look.maxWidth = float(std::max(0.0, r.w * 0.5 - kGraphPadding - 4.0));
        const auto dragged = pending ? graph->port(pending->from) : std::nullopt;
        for (const bool output : {false, true}) {
            const std::vector<GraphSocket>& sockets = output ? n.outputs : n.inputs;
            look.align = output ? render::UiTextAlign::End : render::UiTextAlign::Start;
            for (std::size_t k = 0; k < sockets.size(); ++k) {
                const Port port{index, std::uint32_t(k), output};
                const CanvasPoint at = graph->at(port);
                const GraphPort named = graph->named(port);
                if (hotSocket && *hotSocket == named)
                    painter.dot(at, (kDot + 3.0f) * zoom, painter.color(ColorRole::Text, 0.35f));
                if (keyboard_socket() == named) painter.dot(at, (kDot + 4.0f) * zoom, painter.color(ColorRole::Focus));
                const bool used = graph->used(port);
                Color dot = sockets[k].color ? *sockets[k].color
                                             : painter.color(used ? ColorRole::Text : ColorRole::LineStrong);
                // While a wire is being dragged, the sockets it cannot reach are faded.
                if (dragged && !(named == pending->from) && refusal(*dragged, port)) dot.a *= 0.25f;
                painter.dot(at, kDot * zoom, dot);
                // A socket that is not linked shows its colour as a ring.
                if (sockets[k].color && !used) painter.dot(at, (kDot - 2.0f) * zoom, painter.color(ColorRole::Raised));
                const double x = output ? r.x + r.w * 0.5 : r.x + kGraphPadding + 2.0;
                CanvasTextLook label = look;
                if (!output && sockets[k].field > 0.0)
                    label.maxWidth = float(kGraphFieldAt - kGraphPadding - 4.0);  // the host's widget follows
                line_of_text(painter, {x, at.y - row_height(n) * 0.5}, row_height(n),
                             sockets[k].name.empty() ? sockets[k].key : sockets[k].name, label);
            }
        }
    }

    // ---- The pictures under and over the nodes --------------------------------------------------------------------

    void underlay(CanvasPainter& painter) const {
        const Theme& theme = painter.theme();
        const float zoom = painter.zoom();
        const float radius = theme.radius(Radius::Large) * std::min(1.0f, zoom);
        CanvasTextLook look;
        look.scales = true;
        look.color = ColorRole::TextDim;
        look.bold = true;
        for (const GraphGroup& g : graph->groups) {
            if (!painter.visible(g.rect)) continue;
            painter.box(g.rect, painter.color(ColorRole::Surface, 0.6f), radius);
            painter.border(g.rect, painter.color(ColorRole::Line), radius);
            look.maxWidth = float(std::max(0.0, g.rect.w - 2.0 * kGraphPadding));
            line_of_text(painter, {g.rect.x + kGraphPadding, g.rect.y}, kGraphHeader, g.title, look);
        }
        std::vector<std::uint32_t> seen;
        graph->wireBoxes.query(painter.visible(), seen);
        ui->note_work(seen.size());
        static constexpr std::uint32_t kNoWire = std::numeric_limits<std::uint32_t>::max();
        const auto wire_of = [this](const std::optional<GraphLink>& link) {
            return link ? graph->wire(*link).value_or(kNoWire) : kNoWire;
        };
        const std::uint32_t hidden = pending ? wire_of(pending->detached) : kNoWire;
        const std::uint32_t chosen = wire_of(selected);
        const std::uint32_t hot = wire_of(hotLink);
        for (const std::uint32_t w : seen) {
            if (hidden == w || chosen == w) continue;
            const Curve c = graph->curve(graph->wires[w]);
            const Wire& wire = graph->wires[w];
            const std::optional<ColorRole>& role = graph->looks[w].color;
            const std::optional<Color>& own = graph->socket({wire.from, wire.fromSocket, true}).color;
            const Color color = hot == w ? painter.color(ColorRole::Text)
                                : role   ? painter.color(*role)
                                : own    ? *own
                                         : painter.color(ColorRole::TextDim, 0.7f);
            if (zoom < kFarZoom && hot != w)
                painter.line(c.a, c.d, color);
            else
                painter.curve(c.a, c.b, c.c, c.d, color, hot == w ? 2.0f : 1.5f);
        }
        if (chosen != kNoWire && chosen != hidden) {
            const Curve c = graph->curve(graph->wires[chosen]);
            painter.curve(c.a, c.b, c.c, c.d, painter.color(ColorRole::SelectedLine), 2.0f);
        }
        if (zoom < kBodyZoom) return;
        CanvasTextLook said;
        said.scales = true;
        said.font = FontStep::Small;
        said.color = ColorRole::TextDim;
        said.align = render::UiTextAlign::Center;
        said.maxWidth = kLinkLabel;
        for (const std::uint32_t w : seen) {
            if (hidden == w || graph->looks[w].label.empty()) continue;
            const Curve c = graph->curve(graph->wires[w]);
            const CanvasPoint mid{(c.a.x + 3.0 * (c.b.x + c.c.x) + c.d.x) / 8.0,
                                  (c.a.y + 3.0 * (c.b.y + c.c.y) + c.d.y) / 8.0};
            line_of_text(painter, {mid.x - kLinkLabel * 0.5, mid.y - kGraphRow}, kGraphRow, graph->looks[w].label,
                         said);
        }
    }

    void overlay(CanvasPainter& painter) const {
        const Theme& theme = painter.theme();
        const auto wire_to = [&](const Port& from, CanvasPoint end, Color color) {
            const Curve c = from.output ? curve_of(graph->at(from), end) : curve_of(end, graph->at(from));
            painter.curve(c.a, c.b, c.c, c.d, color, 2.0f);
        };
        if (pending) {
            if (const auto from = graph->port(pending->from)) {
                const auto over = pending->over ? graph->port(*pending->over) : std::nullopt;
                const bool refused = !pending->why.empty();
                wire_to(*from, over && !refused ? graph->at(*over) : pending->end,
                        painter.color(refused ? ColorRole::Danger : ColorRole::Text));
                if (refused) {
                    CanvasTextLook look;
                    look.color = ColorRole::Danger;
                    const Vec2 text = painter.measure(pending->why, look);
                    const Vec2 p = painter.transform().to_px(pending->end);
                    const float pad = theme.space(Space::X4) * scale;
                    const Rect box{
                        std::round(std::clamp(p.x + 2.0f * pad, 0.0f, std::max(0.0f, size.x - text.x - 2.0f * pad))),
                        std::round(std::clamp(p.y + 2.0f * pad, 0.0f, std::max(0.0f, size.y - text.y - 2.0f * pad))),
                        text.x + 2.0f * pad, text.y + 2.0f * pad};
                    painter.px_box(box, painter.color(ColorRole::Raised), theme.radius(Radius::Small));
                    painter.px_border(box, painter.color(ColorRole::LineStrong), theme.radius(Radius::Small));
                    painter.px_text({box.x + pad, box.y + pad}, pending->why, look);
                }
            }
        }
        if (connect && connect->from && !connect->targets.empty()) {
            const auto from = graph->port(*connect->from);
            const auto to = graph->port(connect->targets[connect->target]);
            if (from && to) wire_to(*from, graph->at(*to), painter.color(ColorRole::Focus));
        }

        const Minimap m = mapping ? *mapping : map();
        if (m.area.w <= 0.0f) return;
        painter.px_box(m.area, painter.color(ColorRole::Surface), theme.radius(Radius::Medium));
        painter.px_border(m.area, painter.color(ColorRole::Line), theme.radius(Radius::Medium));
        small_nodes(painter, m);
        const CanvasTransform& t = painter.transform();
        Rect seen = m.to_px(t.to_canvas(Rect{0.0f, 0.0f, size.x, size.y}));
        const float x1 = std::min(seen.x + seen.w, m.area.x + m.area.w),
                    y1 = std::min(seen.y + seen.h, m.area.y + m.area.h);
        seen.x = std::max(seen.x, m.area.x);
        seen.y = std::max(seen.y, m.area.y);
        seen.w = std::max(0.0f, x1 - seen.x);
        seen.h = std::max(0.0f, y1 - seen.y);
        painter.px_border(seen, painter.color(ColorRole::TextDim));
    }

    // ---- CanvasTool -----------------------------------------------------------------------------------------------

    bool press(CanvasPoint at, std::uint8_t, int) override {
        connect.reset();
        const Vec2 px = transform().to_px(at);
        const Minimap m = map();
        if (m.holds(px)) {
            mapping = m;
            look_at(m.to_canvas(px));
            return true;
        }
        if (const auto port = socket_at(px)) {
            selected.reset();
            Pending p;
            p.from = graph->named(*port);
            // A linked input gives up its link: the drag carries on from the output that fed it.
            if (!port->output && !graph->socket(*port).many) {
                if (const auto w = graph->feeding(*port)) {
                    p.detached = graph->named(graph->wires[*w]);
                    p.from = {p.detached->fromNode, p.detached->fromSocket, true};
                }
            }
            p.end = at;
            p.pressed = px;
            pending = std::move(p);
            return true;
        }
        if (!node_under(at)) {
            if (const auto w = wire_at(at)) {
                select_link(graph->named(graph->wires[*w]));
                return true;
            }
        }
        selected.reset();
        return false;
    }

    void drag(CanvasPoint at, bool ended, bool cancelled) override {
        const Vec2 px = transform().to_px(at);
        if (mapping) {
            // The canvas gives the point in the units of the view it just moved: back to the pixel it is.
            if (!cancelled) look_at(mapping->to_canvas(px));
            if (ended || cancelled) mapping.reset();
            return;
        }
        if (!pending) return;
        const auto from = graph->port(pending->from);
        if (cancelled || !from) {
            pending.reset();
            return;
        }
        pending->end = at;
        if (std::hypot(px.x - pending->pressed.x, px.y - pending->pressed.y) > 4.0f * scale) pending->moved = true;
        pending->over.reset();
        pending->why.clear();
        const auto target = pending->moved ? socket_at(px, &*from) : std::nullopt;
        const bool back = target && pending->detached && !target->output &&
                          graph->nodes[target->node].key == pending->detached->toNode &&
                          graph->socket(*target).key == pending->detached->toSocket;
        if (target && !(*target == *from)) {
            pending->over = graph->named(*target);
            if (!back)
                if (const auto why = refusal(*from, *target)) pending->why = ui->strings().resolve(*why);
        }
        if (!ended) return;
        if (target && *target == *from) {
        } else if (target && !pending->why.empty()) {
            out->refused = pending->why;
        } else if (target) {
            if (!back) {
                if (pending->detached) out->unlinked.push_back(*pending->detached);
                make_link(*from, *target);
            }
        } else if (pending->moved && !node_under(at)) {
            if (pending->detached)
                out->unlinked.push_back(*pending->detached);
            else
                out->create = GraphCreate{pending->from, at};
        }
        pending.reset();
    }

    bool wants_escape() const override { return selected || connect || pending; }

    bool key(const FieldInput& in) override {
        const bool command = (in.modifiers & (mods::kCtrl | mods::kSuper | mods::kAlt)) != 0;
        if (command) return false;
        const bool remove = in.key == UiKey::Delete || in.key == UiKey::Backspace;
        if (connect) return connect_key(in.key, remove);
        if (in.key == UiKey::C) {
            const auto n = graph->node(selection->cursor);
            if (!n || !selection->contains(selection->cursor) || socket_count(*n) == 0) return false;
            selected.reset();
            connect = Connect{};
            connect->node = selection->cursor;
            return true;
        }
        if (selected && remove) {
            out->unlinked.push_back(*selected);
            selected.reset();
            return true;
        }
        if (selected && in.key == UiKey::Escape) {
            selected.reset();
            return true;
        }
        return false;
    }

    std::uint64_t drawn() const override {
        Stamp s;
        const auto port = [&](const std::optional<GraphPort>& p) {
            s.add(std::uint64_t(p ? (p->output ? 2 : 1) : 0));
            if (p) s.add(std::string_view(p->node)).add(std::string_view(p->socket));
        };
        const auto link = [&](const std::optional<GraphLink>& l) {
            s.add(std::uint64_t(l ? 1 : 0));
            if (l)
                s.add(std::string_view(l->fromNode))
                    .add(std::string_view(l->fromSocket))
                    .add(std::string_view(l->toNode))
                    .add(std::string_view(l->toSocket));
        };
        link(selected);
        link(hotLink);
        port(hotSocket);
        port(keyboard_socket());
        if (connect && connect->from && !connect->targets.empty()) port(connect->targets[connect->target]);
        s.add(std::uint64_t(pending ? 1 : 0));
        if (pending) {
            link(pending->detached);
            port(pending->over);
            s.add(pending->end.x).add(pending->end.y).add(std::string_view(pending->why));
        }
        s.add(std::uint64_t(minimap ? 1 : 0)).add(std::uint64_t(mapping ? 1 : 0));
        if (minimap && canvasui::match_keys(shownKeys_, selection->keys)) ++selections_;
        s.add(selections_);
        return s.value();
    }

    // The socket the keyboard is on.
    std::optional<GraphPort> keyboard_socket() const {
        if (!connect) return std::nullopt;
        if (connect->from) {
            if (connect->targets.empty()) return std::nullopt;
            return connect->targets[connect->target];
        }
        const auto n = graph->node(connect->node);
        if (!n || connect->socket >= socket_count(*n)) return std::nullopt;
        return graph->named(listed(*n, connect->socket));
    }

    void select_link(const GraphLink& link) {
        selected = link;
        if (!selection->keys.empty()) {
            selection->keys.clear();
            out->changed = true;
        }
    }

private:
    // The nodes in the minimap. Past what a box each is worth, the cells they are in: as many boxes as the map has room
    // for, whatever the graph holds.
    void small_nodes(CanvasPainter& painter, const Minimap& m) const {
        if (selectedRead_ != selections_ || selectedOf_ != revision_) {
            selectedRead_ = selections_;
            selectedOf_ = revision_;
            selectedNode_.assign(graph->nodes.size(), 0);
            for (const std::string& k : selection->keys)
                if (const auto i = graph->node(k)) selectedNode_[*i] = 1;
        }
        const Color plain = painter.color(ColorRole::TextOff), chosen = painter.color(ColorRole::SelectedLine);
        if (graph->nodes.size() <= kMapBoxes) {
            for (std::size_t i = 0; i < graph->nodes.size(); ++i)
                painter.px_box(m.to_px(graph->rects[i]), selectedNode_[i] ? chosen : plain);
            return;
        }
        const float cell = 2.0f * scale;
        const int across = std::max(1, int(m.area.w / cell)), down = std::max(1, int(m.area.h / cell));
        std::vector<std::uint8_t> cells(std::size_t(across) * std::size_t(down), 0);  // 1: a node, 2: a selected one
        const auto place = [&](float v, float from, int count_) {
            return std::clamp(int((v - from) / cell), 0, count_ - 1);
        };
        for (std::size_t i = 0; i < graph->nodes.size(); ++i) {
            const Rect r = m.to_px(graph->rects[i]);
            const std::uint8_t value = selectedNode_[i] ? 2 : 1;
            const int x0 = place(r.x, m.area.x, across), x1 = place(r.x + r.w, m.area.x, across);
            const int y1 = place(r.y + r.h, m.area.y, down);
            for (int y = place(r.y, m.area.y, down); y <= y1; ++y)
                for (int x = x0; x <= x1; ++x) {
                    std::uint8_t& c = cells[std::size_t(y) * std::size_t(across) + std::size_t(x)];
                    c = std::max(c, value);
                }
        }
        for (int y = 0; y < down; ++y)
            for (int x = 0; x < across;) {
                const std::uint8_t value = cells[std::size_t(y) * std::size_t(across) + std::size_t(x)];
                const int from = x;
                while (x < across && cells[std::size_t(y) * std::size_t(across) + std::size_t(x)] == value) ++x;
                if (value)
                    painter.px_box(
                        {m.area.x + float(from) * cell, m.area.y + float(y) * cell, float(x - from) * cell, cell},
                        value == 2 ? chosen : plain);
            }
    }

    static void line_of_text(CanvasPainter& painter, CanvasPoint at, double height, std::string_view text,
                             const CanvasTextLook& look) {
        if (look.maxWidth < 8.0f || text.empty()) return;
        const Vec2 size_ = painter.measure(text, look);
        if (!(size_.y > 0.0f)) return;  // too small to read at this zoom
        Vec2 px = painter.transform().to_px(at);
        px.y += (float(height * std::abs(painter.transform().sy)) - size_.y) * 0.5f;
        painter.px_text(px, text, look);
    }

    std::size_t socket_count(std::uint32_t node) const {
        return graph->nodes[node].outputs.size() + graph->nodes[node].inputs.size();
    }
    Port listed(std::uint32_t node, std::size_t k) const {
        const std::size_t outputs = graph->nodes[node].outputs.size();
        if (k < outputs) return {node, std::uint32_t(k), true};
        return {node, std::uint32_t(k - outputs), false};
    }

    void look_at(CanvasPoint p) { canvas_center(*view, {p.x, p.y, 0.0, 0.0}, size, scale); }

    void show(const GraphPort& p) {
        const auto n = graph->node(p.node);
        if (!n) return;
        const CanvasRect& r = graph->rects[*n];
        const CanvasRect seen = transform().to_canvas(Rect{0.0f, 0.0f, size.x, size.y});
        if (r.x >= seen.x && r.y >= seen.y && r.right() <= seen.right() && r.bottom() <= seen.bottom()) return;
        canvas_center(*view, r, size, scale);
    }

    bool connect_key(UiKey key_, bool remove) {
        const auto n = graph->node(connect->node);
        const std::size_t count_ = connect->from ? connect->targets.size() : n ? socket_count(*n) : 0;
        if (!n || count_ == 0 || key_ == UiKey::Escape || key_ == UiKey::C) {
            connect.reset();
            return true;
        }
        std::size_t& at = connect->from ? connect->target : connect->socket;
        at = std::min(at, count_ - 1);
        if (key_ == UiKey::Up || key_ == UiKey::Down) {
            at = (at + (key_ == UiKey::Down ? 1 : count_ - 1)) % count_;
            if (connect->from) show(connect->targets[at]);
            return true;
        }
        if (key_ == UiKey::Left || key_ == UiKey::Right) return true;
        if (remove && !connect->from) {
            const Port port = listed(*n, at);
            for (const std::uint32_t w : graph->wiresOf[port.node]) {
                const Wire& wire = graph->wires[w];
                if (port.output ? wire.from == port.node && wire.fromSocket == port.socket
                                : wire.to == port.node && wire.toSocket == port.socket)
                    out->unlinked.push_back(graph->named(wire));
            }
            return true;
        }
        if (key_ != UiKey::Enter) return remove;
        if (connect->from) {
            const auto from = graph->port(*connect->from);
            const auto to = graph->port(connect->targets[at]);
            if (from && to && !refusal(*from, *to)) make_link(*from, *to);
            connect.reset();
            return true;
        }
        const Port from = listed(*n, at);
        collect_targets(from);
        if (connect->targets.empty()) {
            out->refused = ui->strings().resolve("toolui.graph.noTarget"_k);
            return true;
        }
        connect->from = graph->named(from);
        connect->target = 0;
        show(connect->targets.front());
        return true;
    }

    // Every socket `from` can be linked with, the nearest first.
    void collect_targets(const Port& from) {
        const CanvasPoint here = graph->at(from);
        std::vector<std::pair<double, Port>> found;
        for (std::uint32_t i = 0; i < graph->nodes.size(); ++i) {
            const std::size_t sockets = graph->sockets(i, !from.output).size();
            for (std::size_t k = 0; k < sockets; ++k) {
                const Port to{i, std::uint32_t(k), !from.output};
                const CanvasPoint p = graph->at(to);
                if (i != from.node) found.emplace_back(std::abs(p.x - here.x) + std::abs(p.y - here.y), to);
            }
        }
        std::stable_sort(found.begin(), found.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
        connect->targets.clear();
        for (const auto& [away, to] : found) {
            if (connect->targets.size() >= kMaxTargets) break;
            if (!refusal(from, to)) connect->targets.push_back(graph->named(to));
        }
    }

    void forget_what_is_gone() {
        if (pending && (!graph->port(pending->from) || (pending->detached && !graph->wire(*pending->detached))))
            pending.reset();
        if (selected && !graph->wire(*selected)) selected.reset();
        if (hotLink && !graph->wire(*hotLink)) hotLink.reset();
        if (hotSocket && !graph->port(*hotSocket)) hotSocket.reset();
        if (connect) {
            const auto n = graph->node(connect->node);
            if (!n || (connect->from && !graph->port(*connect->from))) {
                connect.reset();
            } else {
                std::erase_if(connect->targets, [&](const GraphPort& p) { return !graph->port(p); });
                connect->target = std::min(connect->target, std::max<std::size_t>(connect->targets.size(), 1) - 1);
                if (connect->from && connect->targets.empty()) connect.reset();
            }
        }
    }

    std::weak_ptr<const void> life_;
    std::uint64_t seen_ = 0, revision_ = 0, seenMoves_ = 0, moves_ = 0;
    std::size_t nodeCount_ = 0, linkCount_ = 0, groupCount_ = 0;  // what the model had when it was read
    std::vector<std::uint32_t> movedItems_;                       // of the last move
    mutable KeySet shownKeys_;                                    // the selection the minimap was drawn with
    mutable std::vector<std::uint8_t> selectedNode_;              // by node
    mutable std::uint64_t selections_ = 0, selectedRead_ = ~std::uint64_t(0), selectedOf_ = 0;
};

// Where a node or a group that is being moved was when the move started.
struct Origin {
    std::string key;  // "group:<key>" of a group
    CanvasPoint at;
    std::uint32_t index = 0;  // where it was then; looked for again when that is another
    bool group = false;
};

struct GraphState {
    CanvasView view;
    Selection selection;
    std::shared_ptr<GraphCanvas> canvas;
    std::vector<Origin> origin;
};

// The new places a move of the canvas means: of the nodes and groups it named, and of what the groups hold.
GraphMove moved(GraphState& state, const GraphCanvas& canvas, const CanvasMove& move, bool foreign) {
    const Graph& graph = *canvas.graph;
    const auto group_of = [&](std::string_view key) -> std::optional<std::uint32_t> {
        for (std::size_t i = 0; i < graph.groups.size(); ++i)
            if (key.substr(kGroupKey.size()) == graph.groups[i].key) return std::uint32_t(i);
        return std::nullopt;
    };
    if (move.started) {
        state.origin.clear();
        std::vector<std::uint8_t> taken(graph.nodes.size(), 0);
        const auto take = [&](std::uint32_t n) {
            if (!std::exchange(taken[n], std::uint8_t(1)))
                state.origin.push_back({graph.nodes[n].key, graph.nodes[n].at, n, false});
        };
        for (const std::string& key : move.keys) {
            if (const auto n = graph.node(key)) {
                take(*n);
            } else if (key.starts_with(kGroupKey)) {
                const auto g = group_of(key);
                if (!g) continue;
                state.origin.push_back({key, {graph.groups[*g].rect.x, graph.groups[*g].rect.y}, *g, true});
                std::vector<std::uint32_t> inside;
                canvas.carried(*g, inside);
                for (const std::uint32_t item : inside) {
                    const auto held = std::uint32_t(item - graph.groups.size());
                    if (graph.nodes[held].movable) take(held);
                }
            }
        }
    }
    GraphMove out;
    out.started = move.started;
    out.ended = move.ended;
    out.cancelled = move.cancelled;
    out.target = move.target;
    out.nodes.reserve(state.origin.size());
    for (Origin& o : state.origin) {
        const CanvasPoint to = move.cancelled ? o.at : CanvasPoint{o.at.x + move.dx, o.at.y + move.dy};
        if (foreign) {  // cancelled because another graph is shown, which is not asked
            if (o.group)
                out.groups.emplace_back(o.key.substr(kGroupKey.size()), to);
            else
                out.nodes.emplace_back(o.key, to);
            continue;
        }
        if (o.group) {
            if (o.index >= graph.groups.size() ||
                std::string_view(o.key).substr(kGroupKey.size()) != graph.groups[o.index].key) {
                const auto g = group_of(o.key);
                if (!g) continue;
                o.index = *g;
            }
            out.groups.emplace_back(graph.groups[o.index].key, to);
        } else {
            if (o.index >= graph.nodes.size() || graph.nodes[o.index].key != o.key) {
                const auto n = graph.node(o.key);
                if (!n) continue;
                o.index = *n;
            }
            out.nodes.emplace_back(o.key, to);
        }
    }
    if (move.ended || move.cancelled) state.origin.clear();
    return out;
}

// What the widget could not show, at every build that shows the graph.
void report(Ui& ui, std::string_view key, const LeftOut& left) {
    const std::string name(key);
    const auto over = [&](const char* what, std::size_t have, std::size_t shown) {
        if (have)
            ui.error(name + "-" + what,
                     "the graph has " + std::to_string(have) + " " + what + " and shows the first " +
                         std::to_string(shown),
                     "Give it a model of what is being looked at.");
    };
    over("nodes", left.nodes, kMaxGraphNodes);
    over("links", left.links, kMaxGraphLinks);
    over("groups", left.groups, kMaxGraphNodes);
    if (left.sockets)
        ui.error(name + "-sockets",
                 "a node of the graph has more than " + std::to_string(kMaxGraphSockets) +
                     " inputs or outputs and shows the first of them",
                 "Split it into more nodes.");
    if (left.keys)
        ui.error(name + "-keys",
                 "a node, a group or a socket of the graph has no key, or the key of another one, and is left out",
                 "Give every node and group its own key, and every input and output of a node its own.");
    // With nodes or sockets cut off, an end that is not found may well be in the model.
    const bool cut = left.nodes || left.sockets;
    if (left.loose)
        ui.error(name + "-ends",
                 std::to_string(left.loose) + " links of the graph name a node or a socket that is " +
                     (cut ? "not among those shown" : "not there") + ", the first " + left.firstLoose,
                 cut ? "Only the first " + std::to_string(kMaxGraphNodes) + " nodes, and " +
                           std::to_string(kMaxGraphSockets) + " inputs and outputs of each, are shown."
                     : std::string("Take those links out, or add what they name."));
}

}  // namespace

double graph_node_height(const GraphNode& node) {
    const double rows = row_count(node), body = body_height(node);
    double height = kGraphHeader + rows * row_height(node);
    if (body > 0.0) return height + body + kGraphPadding;
    return height + (rows > 0.0 ? kGraphPadding * 0.5 : kGraphPadding);
}

CanvasPoint graph_socket_at(const GraphNode& node, bool output, std::size_t index) {
    return {canvas_clean(node.at.x) + (output ? node_width(node) : 0.0),
            canvas_clean(node.at.y) + kGraphHeader + (double(index) + 0.5) * row_height(node)};
}

// ---- Layout ----------------------------------------------------------------------------------------------------------

std::vector<CanvasPoint> graph_layout(std::span<const GraphLayoutNode> nodes,
                                      std::span<const std::pair<std::size_t, std::size_t>> edges,
                                      const GraphLayoutOptions& options) {
    const std::size_t n = nodes.size();
    std::vector<CanvasPoint> out(n);
    if (n == 0) return out;
    std::vector<std::vector<std::size_t>> next(n), before(n), after(n);
    for (const auto& [from, to] : edges)
        if (from < n && to < n && from != to) next[from].push_back(to);

    // Depth first in input order, without recursion: an edge back to the path closes a cycle and is left out.
    std::vector<std::uint8_t> mark(n, 0);  // 1: on the path, 2: done
    std::vector<std::size_t> finished;
    finished.reserve(n);
    std::vector<std::pair<std::size_t, std::size_t>> path;  // node, next edge
    for (std::size_t root = 0; root < n; ++root) {
        if (mark[root]) continue;
        mark[root] = 1;
        path.emplace_back(root, 0);
        while (!path.empty()) {
            const std::size_t node = path.back().first;
            if (path.back().second == next[node].size()) {
                mark[node] = 2;
                finished.push_back(node);
                path.pop_back();
                continue;
            }
            const std::size_t to = next[node][path.back().second++];
            if (mark[to] == 1) continue;
            after[node].push_back(to);
            before[to].push_back(node);
            if (mark[to] == 0) {
                mark[to] = 1;
                path.emplace_back(to, 0);
            }
        }
    }

    // Columns: one more than the deepest of those that feed a node.
    std::vector<std::size_t> column(n, 0);
    std::size_t columns = 1;
    for (std::size_t k = finished.size(); k-- > 0;) {
        const std::size_t node = finished[k];
        for (const std::size_t to : after[node]) column[to] = std::max(column[to], column[node] + 1);
        columns = std::max(columns, column[node] + 1);
    }
    std::vector<std::vector<std::size_t>> in(columns);
    for (std::size_t i = 0; i < n; ++i) in[column[i]].push_back(i);

    // Order: each node at the average place of its neighbours in the columns already placed, a few sweeps each way.
    std::vector<double> place(n, 0.0);
    const auto number = [&](const std::vector<std::size_t>& list) {
        for (std::size_t k = 0; k < list.size(); ++k) place[list[k]] = double(k) - double(list.size() - 1) * 0.5;
    };
    for (const auto& list : in) number(list);
    const auto sweep = [&](std::vector<std::size_t>& list, const std::vector<std::vector<std::size_t>>& neighbours) {
        std::vector<std::pair<double, std::size_t>> ordered;
        ordered.reserve(list.size());
        for (const std::size_t node : list) {
            double sum = 0.0;
            for (const std::size_t other : neighbours[node]) sum += place[other];
            ordered.emplace_back(neighbours[node].empty() ? place[node] : sum / double(neighbours[node].size()), node);
        }
        std::stable_sort(ordered.begin(), ordered.end(),
                         [](const auto& a, const auto& b) { return a.first < b.first; });
        for (std::size_t k = 0; k < list.size(); ++k) list[k] = ordered[k].second;
        number(list);
    };
    for (int round = 0; round < 4; ++round) {
        for (std::size_t c = 1; c < columns; ++c) sweep(in[c], before);
        for (std::size_t c = columns - 1; c-- > 0;) sweep(in[c], after);
    }
    for (std::size_t c = 1; c < columns; ++c) sweep(in[c], before);

    const auto size_of = [](double v) { return std::clamp(canvas_clean(v), 0.0, 100000.0); };
    const double columnGap = size_of(options.columnGap), rowGap = size_of(options.rowGap);
    std::vector<double> tall(columns, 0.0);
    double tallest = 0.0;
    for (std::size_t c = 0; c < columns; ++c) {
        for (const std::size_t node : in[c]) tall[c] += size_of(nodes[node].height) + rowGap;
        tall[c] = std::max(0.0, tall[c] - rowGap);
        tallest = std::max(tallest, tall[c]);
    }
    double x = 0.0;
    for (std::size_t c = 0; c < columns; ++c) {
        double y = std::floor((tallest - tall[c]) * 0.5), width = 0.0;
        for (const std::size_t node : in[c]) {
            out[node] = {x, y};
            y += size_of(nodes[node].height) + rowGap;
            width = std::max(width, size_of(nodes[node].width));
        }
        x += width + columnGap;
    }
    return out;
}

std::vector<std::pair<std::string, CanvasPoint>> graph_auto_layout(const GraphModel& model,
                                                                   const GraphLayoutOptions& options) {
    const std::shared_ptr<const Graph> graph = read(model);
    std::vector<GraphLayoutNode> nodes;
    nodes.reserve(graph->rects.size());
    for (const CanvasRect& r : graph->rects) nodes.push_back({r.w, r.h});
    std::vector<std::pair<std::size_t, std::size_t>> edges;
    edges.reserve(graph->wires.size());
    for (const Wire& w : graph->wires) edges.emplace_back(w.from, w.to);
    const std::vector<CanvasPoint> places = graph_layout(nodes, edges, options);
    std::vector<std::pair<std::string, CanvasPoint>> out;
    out.reserve(places.size());
    for (std::size_t i = 0; i < places.size(); ++i) out.emplace_back(graph->nodes[i].key, places[i]);
    return out;
}

// ---- The widget ------------------------------------------------------------------------------------------------------

GraphViewResult node_graph(Ui& ui, std::string_view key, const GraphViewProps& props) {
    GraphViewResult result;
    const std::string id = ui.child_id(key);
    GraphState& state = ui.state<GraphState>(id);
    if (!state.canvas) state.canvas = std::make_shared<GraphCanvas>();
    GraphCanvas& graph = *state.canvas;
    CanvasView& view = props.view ? *props.view : state.view;
    Selection& selection = props.selection ? *props.selection : state.selection;
    const float scale = ui.scale();
    const Rect last = ui.last_rect(id);

    graph.ui = &ui;
    graph.view = &view;
    graph.selection = &selection;
    graph.out = &result;
    graph.size = {last.w, last.h};
    graph.scale = scale;
    graph.minimap = props.minimap;
    graph.enabled = props.enabled;
    canvas_sanitize(view, CanvasAxes::Locked, props.limits);
    ui.note_work(graph.sync(props.model));
    report(ui, key, graph.graph->left);

    // What the pointer is over: a socket, or a link with no node on it.
    const Response response = ui.response(id);
    graph.hotSocket.reset();
    graph.hotLink.reset();
    if (response.hovered && props.enabled && !response.dragging && !ui.space_held()) {
        const Vec2 px = response.pointer * scale;
        const CanvasPoint at = graph.transform().to_canvas(px);
        if (!graph.map().holds(px)) {
            if (const auto port = graph.socket_at(px))
                graph.hotSocket = graph.graph->named(*port);
            else if (!graph.node_under(at))
                if (const auto w = graph.wire_at(at)) graph.hotLink = graph.graph->named(graph.graph->wires[*w]);
        }
    }
    if (!response.focused) graph.connect.reset();

    CanvasViewProps canvas;
    canvas.name = props.name;
    canvas.model = &graph;
    canvas.view = &view;
    canvas.selection = &selection;
    canvas.grid = props.grid;
    canvas.snapGrid = props.snapGrid;
    canvas.limits = props.limits;
    canvas.tool = &graph;
    canvas.underlay = [&](CanvasPainter& painter) { graph.underlay(painter); };
    canvas.overlay = [&](CanvasPainter& painter) { graph.overlay(painter); };
    canvas.drawRevision = 1;  // what they draw is told by the graph's revision and the tool's drawn()
    canvas.accept = props.accept;
    canvas.placeholder = props.placeholder;
    canvas.tooltip = props.tooltip;
    if (props.hoverTooltip && response.hovered && props.enabled) {
        GraphHover hover;
        if (graph.hotSocket) {
            hover.socket = graph.hotSocket;
            hover.node = graph.hotSocket->node;
        } else if (graph.hotLink) {
            hover.link = graph.hotLink;
        } else if (const Vec2 px = response.pointer * scale; !graph.map().holds(px)) {
            if (const auto under = graph.node_under(graph.transform().to_canvas(px)))
                hover.node = graph.graph->nodes[*under].key;
        }
        if (hover.socket || hover.link || !hover.node.empty())
            if (Text text = props.hoverTooltip(hover); !text.empty()) canvas.tooltip = std::move(text);
    }
    canvas.enabled = props.enabled;
    canvas.reason = props.reason;
    canvas.shown = props.shown;
    canvas.layout = props.layout;
    if (props.body || props.field) {
        canvas.content = [&](Ui& inside, const CanvasTransform& t) {
            if (view.zoomX < kBodyZoom || !(graph.size.x > 0.0f)) return;
            // Kept: a body may change the host's graph, and the next build reads it.
            const std::shared_ptr<const Graph> held = graph.graph;
            std::vector<std::uint32_t> seen, over;
            held->nodeBoxes.query(t.to_canvas(Rect{0.0f, 0.0f, graph.size.x, graph.size.y}), seen);
            const Minimap map = graph.map();
            // A box of the host's widgets over `area` of node `i`; false when something is over that place. Widgets are
            // over the whole picture: not under a node or the minimap that is over this one.
            const auto open_over = [&](std::uint32_t i, const CanvasRect& area, const std::string& boxKey) {
                over.clear();
                held->nodeBoxes.query(area, over);
                if (!over.empty() && over.back() > i) return false;
                const Rect px = t.to_px(area);
                if (map.area.w > 0.0f && px.x < map.area.x + map.area.w && map.area.x < px.x + px.w &&
                    px.y < map.area.y + map.area.h && map.area.y < px.y + px.h)
                    return false;
                NodeDesc box;
                box.placed = Placed{{px.x, px.y}, float(view.zoomX)};
                box.layout.width = float(area.w);
                box.layout.height = float(area.h);
                box.layout.gap = Space::X4;
                inside.open(boxKey, box);
                return true;
            };
            for (const std::uint32_t i : seen) {
                const GraphNode& node = held->nodes[i];
                const CanvasRect& r = held->rects[i];
                if (props.field) {
                    for (std::size_t k = 0; k < node.inputs.size(); ++k) {
                        const GraphSocket& socket = node.inputs[k];
                        if (!(socket.field > 0.0)) continue;
                        const double row = row_height(node);
                        const CanvasRect area{r.x + kGraphFieldAt, r.y + kGraphHeader + double(k) * row, socket.field,
                                              row};
                        if (!open_over(i, area, "field-" + menus::escaped_key(node.key + "/" + socket.key))) continue;
                        props.field(inside, node.key, socket.key);
                        inside.close();
                        ++result.fields;
                    }
                }
                if (!props.body || node.body <= 0.0) continue;
                if (!open_over(i, body_rect(node, r), "body-" + menus::escaped_key(node.key))) continue;
                props.body(inside, node.key);
                inside.close();
                ++result.bodies;
            }
        };
    }

    const CanvasViewResult on = canvas_view(ui, key, canvas);
    static_cast<WidgetResult&>(result) =
        WidgetResult{on.clicked, result.changed || on.changed, false, false, on.hovered, on.focused, on.node};
    result.viewChanged = on.viewChanged;
    result.visible = on.visible;
    result.doubleClicked = on.doubleClicked;
    result.dropped = on.dropped;
    if (on.activated && !on.activated->starts_with(kGroupKey)) result.activated = on.activated;
    if (on.picked && !on.picked->starts_with(kGroupKey)) result.picked = on.picked;
    for (const std::string& k : on.remove) {
        if (graph.graph->node(k))
            result.removeNodes.push_back(k);
        else if (k.starts_with(kGroupKey))
            result.removeGroups.push_back(k.substr(kGroupKey.size()));
    }
    if (on.move) result.move = moved(state, graph, *on.move, on.move->target != ui.edit_target());
    if (!selection.keys.empty()) graph.selected.reset();
    if (on.context) {
        result.context = on.context;
        if (on.context->key.empty())
            if (const auto w = graph.wire_at(on.context->at)) {
                result.contextLink = graph.graph->named(graph.graph->wires[*w]);
                graph.select_link(*result.contextLink);
                ui.invalidate();
            }
    }
    result.selectedLink = graph.selected;
    graph.out = nullptr;
    // The callbacks ran after the graph was read: show what they did with it.
    if (props.model && (props.body || props.field) && graph.sync(props.model) > 0) ui.invalidate();
    return result;
}

}  // namespace fa::toolui
