#include "anim_graph_view.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <string_view>

namespace fa::editor {
namespace {

using toolui::CanvasPainter;
using toolui::CanvasPoint;
using toolui::CanvasRect;
using toolui::CanvasTextLook;
using toolui::ColorRole;
using toolui::FontStep;
using toolui::Radius;
using toolui::UiKey;

constexpr double kEdgePad = 6.0;         // canvas units around the path of an arrow: its thickness and its head
constexpr std::size_t kLabelBytes = 40;  // of a condition written along an arrow

double squared_distance(CanvasPoint p, CanvasPoint a, CanvasPoint b) {
    const double dx = b.x - a.x, dy = b.y - a.y;
    const double len = dx * dx + dy * dy;
    const double t = len > 0.0 ? std::clamp(((p.x - a.x) * dx + (p.y - a.y) * dy) / len, 0.0, 1.0) : 0.0;
    const double x = a.x + dx * t - p.x, y = a.y + dy * t - p.y;
    return x * x + y * y;
}

// The first bytes of a label, cut between characters.
std::string_view cut(const std::string& label) {
    std::size_t end = std::min(label.size(), kLabelBytes);
    while (end > 0 && end < label.size() && (static_cast<unsigned char>(label[end]) & 0xC0) == 0x80) --end;
    return std::string_view(label).substr(0, end);
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------ the items --
void AnimDiagram::set(const AnimView& view, const std::string& machine) {
    view_ = view;
    machine_ = machine;
    const int edges = int(view_.edges.size()), nodes = int(view_.nodes.size());
    keys_.clear();
    keys_.reserve(std::size_t(edges + nodes));
    items_.clear();
    paths_.assign(std::size_t(nodes), std::string());
    incident_.assign(std::size_t(nodes), {});
    int entry = 0;
    for (int i = 0; i < edges; ++i) {
        const AnimViewEdge& e = view_.edges[std::size_t(i)];
        keys_.push_back(e.index >= 0 ? "t:" + std::to_string(e.index) : "e:" + std::to_string(entry++));
        incident_[std::size_t(e.from)].push_back(i);
        if (e.to != e.from) incident_[std::size_t(e.to)].push_back(i);
    }
    for (int i = 0; i < nodes; ++i) {
        const AnimViewNode& n = view_.nodes[std::size_t(i)];
        keys_.push_back((n.is_state() ? "s:" : "p:") + n.name);
        paths_[std::size_t(i)] = machine_.empty() ? n.name : machine_ + "/" + n.name;
    }
    for (std::size_t i = 0; i < keys_.size(); ++i) items_.emplace(keys_[i], int(i));
    moving_.assign(std::size_t(nodes), 0);
    movingList_.clear();
    dx_ = dy_ = 0.0;
    log_ = toolui::MoveLog();
    ++revision_;
    ++paint_;
}

void AnimDiagram::set_marks(std::map<std::string, AnimMark> nodes, std::map<int, AnimMark> edges) {
    if (nodes == marks_ && edges == edgeMarks_) return;
    marks_ = std::move(nodes);
    edgeMarks_ = std::move(edges);
    ++paint_;
}

bool AnimDiagram::set_live(const AnimDiagramLive& live) {
    if (live == live_) return false;
    live_ = live;
    ++paint_;
    return true;
}

void AnimDiagram::set_single(const std::string& key) {
    if (key == single_) return;
    single_ = key;
    ++paint_;
}

int AnimDiagram::node_of(const std::string& key) const {
    const auto it = items_.find(key);
    const int edges = int(view_.edges.size());
    return it == items_.end() || it->second < edges ? -1 : it->second - edges;
}

int AnimDiagram::edge_of(const std::string& key) const {
    const auto it = items_.find(key);
    return it == items_.end() || it->second >= int(view_.edges.size()) ? -1 : it->second;
}

std::string AnimDiagram::node_key(int node) const {
    return node < 0 || node >= int(view_.nodes.size()) ? std::string() : keys_[view_.edges.size() + std::size_t(node)];
}

std::string AnimDiagram::edge_key(int edge) const {
    return edge < 0 || edge >= int(view_.edges.size()) ? std::string() : keys_[std::size_t(edge)];
}

std::string AnimDiagram::transition_item(int index) const {
    const std::string key = "t:" + std::to_string(index);
    return items_.contains(key) ? key : std::string();
}

bool AnimDiagram::shadowed(int node) const {
    if (node < 0 || node >= int(view_.nodes.size())) return false;
    const AnimViewNode& n = view_.nodes[std::size_t(node)];
    return !n.is_state() && view_.find_name(n.name) != node;
}

CanvasRect AnimDiagram::node_rect(int node) const {
    const AnimViewNode& n = view_.nodes[std::size_t(node)];
    CanvasRect r{double(n.x), double(n.y), double(n.w), double(n.h)};
    if (moving_[std::size_t(node)]) {
        r.x += dx_;
        r.y += dy_;
    }
    return r;
}

void AnimDiagram::route(int edge, std::vector<CanvasPoint>& out) const {
    const AnimViewEdge& e = view_.edges[std::size_t(edge)];
    const bool movesA = moving_[std::size_t(e.from)] != 0, movesB = moving_[std::size_t(e.to)] != 0;
    out.clear();
    for (std::size_t k = 0; k < e.path.size(); ++k) {
        CanvasPoint p{double(e.path[k].x), double(e.path[k].y)};
        const bool first = k == 0, last = k + 1 == e.path.size();
        // While an end of a bowed arrow is dragged it is a straight line; the drop lays it out again.
        if ((movesA || movesB) && e.from != e.to && !first && !last) continue;
        if ((movesA && (first || e.from == e.to)) || (movesB && (last || e.from == e.to))) {
            p.x += dx_;
            p.y += dy_;
        }
        out.push_back(p);
    }
}

CanvasRect AnimDiagram::bounds(int edge) const {
    route(edge, scratch_);
    if (scratch_.empty()) return {};
    CanvasRect r{scratch_[0].x, scratch_[0].y, 0.0, 0.0};
    for (const CanvasPoint& p : scratch_) r = r.united(CanvasRect{p.x, p.y, 0.0, 0.0});
    return {r.x - kEdgePad, r.y - kEdgePad, r.w + 2 * kEdgePad, r.h + 2 * kEdgePad};
}

CanvasPoint AnimDiagram::label_at(int edge) const {
    if (edge < 0 || edge >= int(view_.edges.size())) return {};
    const AnimViewEdge& e = view_.edges[std::size_t(edge)];
    route(edge, scratch_);
    if (scratch_.size() < 2) return {};
    // Staggered along the line, so that the conditions of arrows side by side do not cover each other.
    const double t = double(e.slot + 1) / double(e.slots + 1) * double(scratch_.size() - 1);
    const std::size_t seg = std::min(scratch_.size() - 2, std::size_t(t));
    const double part = t - double(seg);
    const CanvasPoint &a = scratch_[seg], &b = scratch_[seg + 1];
    return {a.x + (b.x - a.x) * part, a.y + (b.y - a.y) * part};
}

CanvasRect AnimDiagram::rect(std::size_t i) const {
    const std::size_t edges = view_.edges.size();
    return i < edges ? bounds(int(i)) : node_rect(int(i - edges));
}

std::string AnimDiagram::name(std::size_t i) const {
    const std::size_t edges = view_.edges.size();
    const auto called = [&](int node) {
        const AnimViewNode& n = view_.nodes[std::size_t(node)];
        return n.kind == AnimNodeKind::Any ? anyText : n.name;
    };
    if (i >= edges) return called(int(i - edges));
    const AnimViewEdge& e = view_.edges[i];
    std::string out = called(e.from) + " -> " + called(e.to);
    if (!e.label.empty()) out += ": " + e.label;
    return out;
}

bool AnimDiagram::movable(std::size_t i) const { return i >= view_.edges.size(); }

bool AnimDiagram::boxed(std::size_t i, const CanvasRect& area) const {
    const std::size_t edges = view_.edges.size();
    return i >= edges && view_.nodes[i - edges].is_state() && node_rect(int(i - edges)).overlaps(area);
}

// A move does not snap to the arrows: they follow what is moved, and their boxes are not where anything is.
void AnimDiagram::carried(std::size_t, std::vector<std::uint32_t>& out) const {
    if (!out.empty()) return;
    for (std::size_t i = 0; i < view_.edges.size(); ++i) out.push_back(std::uint32_t(i));
}

bool AnimDiagram::hit(std::size_t i, CanvasPoint at, double tolerance) const {
    const std::size_t edges = view_.edges.size();
    if (i >= edges) return node_rect(int(i - edges)).contains(at);
    route(int(i), scratch_);
    const double reach = tolerance * 1.75;
    for (std::size_t k = 0; k + 1 < scratch_.size(); ++k)
        if (squared_distance(at, scratch_[k], scratch_[k + 1]) <= reach * reach) return true;
    return false;
}

int AnimDiagram::node_at(CanvasPoint at) const {
    for (int i = int(view_.nodes.size()); i-- > 0;)
        if (node_rect(i).contains(at)) return i;
    return -1;
}

int AnimDiagram::port_at(CanvasPoint at, double reach) const {
    for (int i = int(view_.nodes.size()); i-- > 0;) {
        if (view_.nodes[std::size_t(i)].kind == AnimNodeKind::Exit) continue;
        const CanvasRect r = node_rect(i);
        const double dx = at.x - r.right(), dy = at.y - (r.y + r.h * 0.5);
        if (dx * dx + dy * dy <= reach * reach) return i;
    }
    return -1;
}

void AnimDiagram::begin_move(const std::vector<std::string>& keys) {
    end_move();
    for (const std::string& key : keys)
        if (const int i = node_of(key); i >= 0 && !moving_[std::size_t(i)]) {
            moving_[std::size_t(i)] = 1;
            movingList_.push_back(i);
        }
}

void AnimDiagram::move(double dx, double dy) {
    if (movingList_.empty() || (dx == dx_ && dy == dy_)) return;
    dx_ = dx;
    dy_ = dy;
    const std::size_t edges = view_.edges.size();
    for (const int node : movingList_) {
        log_.add(edges + std::size_t(node), count());
        for (const int e : incident_[std::size_t(node)]) log_.add(std::size_t(e), count());
    }
}

void AnimDiagram::end_move() {
    if (movingList_.empty()) return;
    move(0.0, 0.0);
    for (const int node : movingList_) moving_[std::size_t(node)] = 0;
    movingList_.clear();
    ++paint_;
}

std::map<std::string, Vec2> AnimDiagram::moved_places() const {
    std::map<std::string, Vec2> out;
    for (const int i : movingList_) {
        const AnimViewNode& n = view_.nodes[std::size_t(i)];
        const auto grid = [](double v) { return float(std::round(v / 4.0) * 4.0); };
        out[n.key] = Vec2{grid(double(n.x) + dx_), grid(double(n.y) + dy_)};
    }
    return out;
}

// ----------------------------------------------------------------------------------------------------------- the picture --
void AnimDiagram::draw(std::size_t i, CanvasPainter& painter, const toolui::CanvasItemState& state) const {
    if (i >= view_.edges.size()) ++drawn_;
    const std::size_t edges = view_.edges.size();
    if (i < edges)
        draw_edge(int(i), painter, state);
    else
        draw_node(int(i - edges), painter, state);
}

void AnimDiagram::draw_edge(int edge, CanvasPainter& painter, const toolui::CanvasItemState& state) const {
    const AnimViewEdge& e = view_.edges[std::size_t(edge)];
    route(edge, scratch_);
    if (scratch_.size() < 2) return;
    const bool ran = !live_.ranFrom.empty() && e.index >= 0 && paths_[std::size_t(e.from)] == live_.ranFrom &&
                     paths_[std::size_t(e.to)] == live_.ranTo;
    const auto mark = e.index >= 0 ? edgeMarks_.find(e.index) : edgeMarks_.end();
    const bool broken = mark != edgeMarks_.end() && mark->second.errors > 0;
    const ColorRole role = state.selected ? ColorRole::SelectedLine
                           : ran          ? ColorRole::Play
                           : broken       ? ColorRole::Danger
                           : state.hot    ? ColorRole::Text
                           : e.index < 0  ? ColorRole::Ok
                                          : ColorRole::LineStrong;
    const Color color = painter.color(state.off ? ColorRole::Line : role);
    const float width = state.selected || ran ? 2.5f : state.hot || state.cursor || broken ? 2.0f : 1.25f;
    const auto& t = painter.transform();
    std::vector<Vec2> points;
    points.reserve(scratch_.size());
    for (const CanvasPoint& p : scratch_) points.push_back(t.to_px(p));
    painter.px_path(points, color, width);

    const Vec2 tip = points.back(), before = points[points.size() - 2];
    float dx = tip.x - before.x, dy = tip.y - before.y;
    const float len = std::sqrt(dx * dx + dy * dy);
    if (len > 0.001f) {
        dx /= len;
        dy /= len;
        const float s = 8.0f * std::clamp(painter.zoom(), 0.6f, 1.4f) * painter.scale();
        const Vec2 head[3] = {{tip.x - dx * s - dy * s * 0.5f, tip.y - dy * s + dx * s * 0.5f},
                              tip,
                              {tip.x - dx * s + dy * s * 0.5f, tip.y - dy * s - dx * s * 0.5f}};
        painter.px_path(head, color, width);
    }

    if (painter.zoom() < 0.55f) return;
    std::string label(cut(e.label));
    if (mark != edgeMarks_.end()) label = label.empty() ? "!" : "! " + label;
    if (label.empty()) return;
    CanvasTextLook look;
    look.color = state.selected || state.hot ? ColorRole::Text : broken ? ColorRole::Danger : ColorRole::TextDim;
    look.scales = painter.zoom() <= 1.2f;
    const Vec2 size = painter.measure(label, look);
    const Vec2 mid = t.to_px(label_at(edge));
    const Vec2 at{mid.x - size.x * 0.5f, mid.y - size.y * 0.5f};
    const float pad = 3.0f * painter.scale();
    painter.px_box({at.x - pad, at.y, size.x + pad * 2, size.y}, painter.color(ColorRole::Surface),
                   painter.theme().radius(Radius::Small));
    painter.px_text(at, label, look);
}

void AnimDiagram::draw_node(int node, CanvasPainter& painter, const toolui::CanvasItemState& state) const {
    const AnimViewNode& n = view_.nodes[std::size_t(node)];
    const CanvasRect r = node_rect(node);
    const toolui::Theme& theme = painter.theme();
    const float zoom = painter.zoom();
    const bool pseudo = !n.is_state();
    const float radius =
        (pseudo ? float(r.h) * 0.5f : theme.radius(Radius::Medium)) * std::min(1.0f, pseudo ? zoom : 1.0f);
    const std::string& path = paths_[std::size_t(node)];
    const auto at = [&](const std::string& where) {
        return !pseudo && !where.empty() && (where == path || where.starts_with(path + "/"));
    };
    const bool active = at(live_.active), scrubbed = at(live_.scrubbed);

    painter.box(r, painter.color(pseudo ? ColorRole::Surface : ColorRole::Raised), radius);
    if (n.kind == AnimNodeKind::Machine) {
        const CanvasRect in{r.x + 3, r.y + 3, r.w - 6, r.h - 6};
        painter.border(in, painter.color(ColorRole::Line), radius);
    }
    painter.border(r,
                   painter.color(state.selected ? ColorRole::SelectedLine
                                 : active       ? ColorRole::Play
                                 : state.hot    ? ColorRole::LineStrong
                                 : scrubbed     ? ColorRole::TextDim
                                                : ColorRole::Line),
                   radius, state.selected || active || scrubbed ? 2.0f : theme.lineWidth);
    if (state.cursor) {
        const CanvasRect around{r.x - 3, r.y - 3, r.w + 6, r.h + 6};
        painter.border(around, painter.color(ColorRole::Focus), radius, theme.focusWidth);
    } else if (state.selected && active) {
        const CanvasRect around{r.x - 4, r.y - 4, r.w + 8, r.h + 8};
        painter.border(around, painter.color(ColorRole::Play), radius, 2.0f);
    }

    if (zoom >= 0.4f) {
        const std::string& title = n.kind == AnimNodeKind::Any ? anyText : n.name;
        CanvasTextLook look;
        look.font = FontStep::Body;
        look.color = state.off ? ColorRole::TextOff : pseudo ? ColorRole::TextDim : ColorRole::Text;
        look.scales = true;
        look.maxWidth = std::max(8.0f, float(r.w - 16) * zoom);
        if (pseudo) {
            const Vec2 size = painter.measure(title, look);
            const Vec2 mid = painter.transform().to_px(r.center());
            painter.px_text({mid.x - size.x * 0.5f, mid.y - size.y * 0.5f}, title, look);
        } else {
            const bool two = !n.detail.empty();
            painter.text({r.x + 9, r.y + (two ? 8.0 : 18.0)}, title, look);
            if (two) {
                look.font = FontStep::Small;
                look.color = state.off ? ColorRole::TextOff : ColorRole::TextDim;
                painter.text({r.x + 9, r.y + 28}, n.history ? n.detail + " " + historyText : n.detail, look);
            }
        }
    }

    if (active && live_.fade >= 0.0f) {  // how far the cross fade has come
        const CanvasRect bar{r.x, r.bottom() + 4, r.w, 4};
        painter.box(bar, painter.color(ColorRole::Sunken));
        painter.box({bar.x, bar.y, bar.w * double(std::clamp(live_.fade, 0.0f, 1.0f)), bar.h},
                    painter.color(ColorRole::Play));
    }
    if (!pseudo) {
        if (const auto it = marks_.find(n.name); it != marks_.end()) {
            const AnimMark& mark = it->second;
            const float dot = std::max(6.0f, 8.0f * std::min(1.0f, zoom));
            const CanvasPoint corner{r.right() - 2, r.y + 2};
            painter.dot(corner, dot, painter.color(mark.errors > 0 ? ColorRole::Danger : ColorRole::TextDim));
            CanvasTextLook look;
            look.color = ColorRole::Surface;
            look.bold = true;
            const std::string count = std::to_string(mark.errors + mark.warnings);
            const Vec2 size = painter.measure(count, look);
            const Vec2 c = painter.transform().to_px(corner);
            painter.px_text({c.x - size.x * 0.5f, c.y - size.y * 0.5f}, count, look);
        }
    }
    const std::string& key = keys_[view_.edges.size() + std::size_t(node)];
    if (n.kind != AnimNodeKind::Exit && (state.hot || key == single_))
        painter.dot({r.right(), r.y + r.h * 0.5}, 5.0f * std::clamp(zoom, 0.8f, 1.2f), painter.color(ColorRole::Text));
}

// -------------------------------------------------------------------------------------------------------------- the tool --
std::vector<AnimDiagramAsk> AnimDiagramTool::take() {
    std::vector<AnimDiagramAsk> out;
    out.swap(asked_);
    return out;
}

void AnimDiagramTool::ask(AnimDiagramAsk::Kind kind) {
    AnimDiagramAsk a;
    a.kind = kind;
    a.at = pointer;
    asked_.push_back(std::move(a));
}

void AnimDiagramTool::start_link(const std::string& node) {
    const int i = diagram_.node_of(node);
    if (i < 0 || diagram_.nodes()[std::size_t(i)].kind == AnimNodeKind::Exit) return;
    from_ = node;
    fromEntry_ = diagram_.nodes()[std::size_t(i)].kind == AnimNodeKind::Entry;
    linking_ = true;
    dragging_ = false;
    to_ = pointer;
    ++drawn_;
}

void AnimDiagramTool::cancel_link() {
    if (!linking_) return;
    linking_ = dragging_ = false;
    ++drawn_;
}

bool AnimDiagramTool::point(CanvasPoint at) {
    if (!linking_ || dragging_ || (at.x == to_.x && at.y == to_.y)) return false;
    to_ = at;
    ++drawn_;
    return true;
}

void AnimDiagramTool::finish(CanvasPoint at) {
    linking_ = dragging_ = false;
    ++drawn_;
    const int from = diagram_.node_of(from_), to = diagram_.node_at(at);
    if (from < 0 || to < 0 || from == to) return;
    AnimDiagramAsk a;
    a.kind = AnimDiagramAsk::Kind::Link;
    a.from = diagram_.nodes()[std::size_t(from)].name;
    a.to = diagram_.nodes()[std::size_t(to)].name;
    a.fromEntry = fromEntry_;
    asked_.push_back(std::move(a));
}

bool AnimDiagramTool::press(CanvasPoint at, std::uint8_t modifiers, int) {
    pointer = at;
    if (!editable) {
        cancel_link();
        return false;
    }
    if (linking_ && !dragging_) {  // the link mode: this press says where it goes
        finish(at);
        return true;
    }
    if ((modifiers & (primary | toolui::mods::kShift)) != 0) return false;
    const int port = diagram_.port_at(at, 9.0 / std::min(1.0, std::max(zoom, 0.05)));
    if (port < 0) return false;
    start_link(diagram_.node_key(port));
    dragging_ = true;
    to_ = at;
    return true;
}

void AnimDiagramTool::drag(CanvasPoint at, bool ended, bool cancelled) {
    pointer = at;
    if (!dragging_) return;
    to_ = at;
    ++drawn_;
    if (cancelled)
        cancel_link();
    else if (ended)
        finish(at);
}

bool AnimDiagramTool::key(const toolui::FieldInput& input) {
    if (input.kind != toolui::FieldInput::Kind::Key) return false;
    const bool mod = (input.modifiers & primary) != 0, shift = (input.modifiers & toolui::mods::kShift) != 0;
    // A key held down makes, pastes, duplicates and deletes nothing more than its press did.
    if (input.repeat && (mod ? input.key == UiKey::C || input.key == UiKey::V || input.key == UiKey::D
                             : input.key == UiKey::N || input.key == UiKey::Delete || input.key == UiKey::Backspace))
        return true;
    if (mod) {
        if (input.key == UiKey::C) {
            ask(AnimDiagramAsk::Kind::Copy);
        } else if (input.key == UiKey::V) {
            ask(AnimDiagramAsk::Kind::Paste);
        } else if (input.key == UiKey::D) {
            ask(AnimDiagramAsk::Kind::Duplicate);
        } else {
            return false;
        }
        return true;
    }
    if ((input.modifiers & toolui::mods::kAlt) != 0) return false;
    const int one = diagram_.node_of(selectedNode);
    switch (input.key) {
        case UiKey::F2:
            if (one < 0 || !diagram_.nodes()[std::size_t(one)].is_state()) return false;
            ask(AnimDiagramAsk::Kind::Rename);
            asked_.back().from = diagram_.nodes()[std::size_t(one)].name;
            return true;
        case UiKey::N: ask(AnimDiagramAsk::Kind::AddClip); return true;
        case UiKey::F: ask(AnimDiagramAsk::Kind::Fit); return true;
        case UiKey::T:
            if (one < 0 || !editable) return false;
            start_link(selectedNode);
            return true;
        case UiKey::Escape:
            if (linking_) {
                cancel_link();
                return true;
            }
            if (anySelected || !inMachine) return false;  // the canvas selects nothing
            ask(AnimDiagramAsk::Kind::GoUp);
            return true;
        case UiKey::Left:
        case UiKey::Right:
        case UiKey::Up:
        case UiKey::Down: {
            if (!nodesSelected || !editable) return false;  // the canvas goes to the next item
            const double step = shift ? 40.0 : 8.0;
            // A key held down is one build of several repeats: they are one nudge.
            if (asked_.empty() || asked_.back().kind != AnimDiagramAsk::Kind::Nudge) {
                ask(AnimDiagramAsk::Kind::Nudge);
                asked_.back().repeat = input.repeat;
            }
            asked_.back().dx += input.key == UiKey::Left ? -step : input.key == UiKey::Right ? step : 0.0;
            asked_.back().dy += input.key == UiKey::Up ? -step : input.key == UiKey::Down ? step : 0.0;
            return true;
        }
        default: return false;
    }
}

void AnimDiagramTool::draw_overlay(CanvasPainter& painter) const {
    if (!linking_) return;
    const int from = diagram_.node_of(from_);
    if (from < 0) return;
    const CanvasRect r = diagram_.node_rect(from);
    painter.line({r.right(), r.y + r.h * 0.5}, to_, painter.color(ColorRole::Focus), 2.0f);
}

}  // namespace fa::editor
