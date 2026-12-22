#include "outline_draw.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <utility>

namespace fa::editor {

namespace {

constexpr double kPointPx = 8, kEdgePx = 6, kClosePx = 10;
constexpr double kDragPx = 4;       // a press that moves less is a click
constexpr double kFreehandPx = 12;  // between two points of a dragged line

double round6(double v) { return std::round(v * 1e6) / 1e6 + 0.0; }

bool same(OutlinePoint a, OutlinePoint b) { return std::abs(a[0] - b[0]) < 1e-9 && std::abs(a[1] - b[1]) < 1e-9; }

// A pixel position a mouse can have: ImGui says -FLT_MAX when it has none.
bool usable(double x, double y) { return std::abs(x) <= 1e6 && std::abs(y) <= 1e6; }  // (false for NaN)

std::vector<std::size_t> sizes_of(const OutlineLoops& loops) {
    std::vector<std::size_t> sizes;
    for (const ModelOutlineLoop& l : loops) sizes.push_back(l.size());
    return sizes;
}

// The longer side of the loop's bounds: what the outline's smallest gap is measured against.
double longest_side(const ModelOutlineLoop& loop) {
    if (loop.empty()) return 0;
    OutlinePoint lo = loop[0], hi = loop[0];
    for (const OutlinePoint& p : loop)
        for (std::size_t k = 0; k < 2; ++k) lo[k] = std::min(lo[k], p[k]), hi[k] = std::max(hi[k], p[k]);
    return std::max(hi[0] - lo[0], hi[1] - lo[1]);
}

double segment_pixels(double px, double py, double ax, double ay, double bx, double by) {
    const double dx = bx - ax, dy = by - ay, l2 = dx * dx + dy * dy;
    const double t = l2 > 0 ? std::clamp(((px - ax) * dx + (py - ay) * dy) / l2, 0.0, 1.0) : 0.0;
    return std::hypot(px - ax - dx * t, py - ay - dy * t);
}

Json point_json(OutlinePoint p) { return Json::array({round6(p[0]), round6(p[1])}); }

Json loop_json(const ModelOutlineLoop& loop) {
    Json j = Json::array();
    for (const OutlinePoint& p : loop) j.push_back(point_json(p));
    return j;
}

Json holes_json(const OutlineLoops& loops) {
    Json j = Json::array();
    for (std::size_t i = 1; i < loops.size(); ++i) j.push_back(loop_json(loops[i]));
    return j;
}

bool find_node(const std::vector<ModelNode>& nodes, const std::string& pointer, Mat4& world, const ModelNode*& found) {
    for (const ModelNode& n : nodes) {
        if (n.pointer != pointer && !pointer.starts_with(n.pointer + "/")) continue;
        world = world * Mat4::trs(n.position, n.rotation, n.scale);
        if (n.pointer != pointer) return find_node(n.children, pointer, world, found);
        found = &n;
        return true;
    }
    return false;
}

}  // namespace

OutlineLoops outline_loops(const Json& params) {
    OutlineLoops loops(1);
    const auto read = [](const Json& j, ModelOutlineLoop& into) {
        if (!j.is_array()) return;
        for (const Json& p : j)
            if (p.is_array() && p.size() == 2 && p[0].is_number() && p[1].is_number())
                into.push_back({p[0].get<double>(), p[1].get<double>()});
    };
    if (!params.is_object()) return loops;
    if (auto it = params.find("points"); it != params.end()) read(*it, loops[0]);
    if (auto it = params.find("holes"); it != params.end() && it->is_array())
        for (const Json& h : *it) read(h, loops.emplace_back());
    return loops;
}

const OutlineViewInfo& outline_view_info(OutlineView view) {
    static const OutlineViewInfo kViews[] = {
        {"Front", 0.0f, 0.0f, {0, 0, 0}}, {"Side", 90.0f, 0.0f, {0, 90, 0}}, {"Top", 0.0f, 89.0f, {-90, 0, 0}}};
    return kViews[static_cast<int>(view)];
}

Vec3 OutlinePlane::at(OutlinePoint p) const {
    return origin + u * static_cast<float>(p[0]) + v * static_cast<float>(p[1]);
}

bool OutlinePlane::hit(Vec3 rayOrigin, Vec3 rayDirection, OutlinePoint& out) const {
    const Vec3 n = cross(u, v);
    const double area = static_cast<double>(length(n));
    if (!(area > 1e-9)) return false;
    const double facing = static_cast<double>(dot(rayDirection, n));
    if (!(std::abs(facing) > 0.05 * area)) return false;
    const double t = static_cast<double>(dot(origin - rayOrigin, n)) / facing;
    const Vec3 h = rayOrigin + rayDirection * static_cast<float>(t) - origin;
    const double a = static_cast<double>(dot(u, u)), b = static_cast<double>(dot(u, v)),
                 c = static_cast<double>(dot(v, v)), d = static_cast<double>(dot(h, u)),
                 e = static_cast<double>(dot(h, v)), det = a * c - b * b;
    if (!(det > 0)) return false;
    out = {(d * c - b * e) / det, (a * e - b * d) / det};
    return true;
}

OutlinePlane outline_view_plane(OutlineView view) {
    OutlinePlane p;
    if (view == OutlineView::Side) p.u = {0, 0, -1};
    if (view == OutlineView::Top) p.v = {0, 0, -1};
    return p;
}

std::optional<OutlinePlane> outline_node_plane(const ModelDoc& doc, const std::string& pointer) {
    Mat4 world;
    const ModelNode* n = nullptr;
    if (!find_node(doc.nodes, pointer, world, n)) return std::nullopt;
    if (n->align == "bottom" || n->align == "top") {
        const ModelOutlineLoop points = outline_loops(n->params)[0];
        if (!points.empty()) {
            double y = points[0][1];
            for (const OutlinePoint& p : points) y = n->align == "bottom" ? std::min(y, p[1]) : std::max(y, p[1]);
            world = world * Mat4::translate({0, static_cast<float>(-y), 0});
        }
    }
    OutlinePlane plane;
    plane.origin = world.transform_point({0, 0, 0});
    plane.u = world.transform_point({1, 0, 0}) - plane.origin;
    plane.v = world.transform_point({0, 1, 0}) - plane.origin;
    return plane;
}

Vec3 outline_view_center(Vec3 center, OutlineView view) {
    if (view == OutlineView::Front) center.z = 0;
    if (view == OutlineView::Side) center.x = 0;
    if (view == OutlineView::Top) center.y = 0;
    return center;
}

OutlineView outline_facing_view(const OutlinePlane& plane) {
    const Vec3 n = cross(plane.u, plane.v);
    const float x = std::abs(n.x), y = std::abs(n.y), z = std::abs(n.z);
    if (z >= x && z >= y) return OutlineView::Front;
    return x >= y ? OutlineView::Side : OutlineView::Top;
}

double outline_snap(double value, double step) {
    return round6(step > 0 ? std::round(value / step) * step : std::round(value * 1e4) / 1e4);
}

std::optional<OutlineTarget> outline_target(const ModelDoc& doc, const std::string& pointer, const Json* written) {
    Mat4 world;
    const ModelNode* n = nullptr;
    if (!find_node(doc.nodes, pointer, world, n) || n->op != "outline") return std::nullopt;
    OutlineTarget t;
    t.pointer = pointer;
    t.key = n->id.empty() ? pointer : "#" + n->id;
    t.params = n->params;
    if (written && written->is_object())
        for (const char* field : {"points", "holes"})
            if (auto it = written->find(field); it != written->end())
                t.knobPoints = t.knobPoints || it->dump().find("\"$knob\"") != std::string::npos;
    t.plane = *outline_node_plane(doc, pointer);
    return t;
}

std::string outline_problem(const Json& params, const OutlineLoops& loops) {
    Json p = params.is_object() ? params : Json::object();
    p["points"] = loop_json(loops.empty() ? ModelOutlineLoop{} : loops[0]);
    if (loops.size() > 1)
        p["holes"] = holes_json(loops);
    else
        p.erase("holes");
    const std::vector<ModelIssue> issues = model_outline_problems(model_outline_op_read(p));
    return issues.empty() ? std::string() : issues[0].message + ". " + issues[0].hint;
}

void OutlineDraw::set_view(const ModelViewCamera& camera, OutlineView view, double step) {
    camera_ = camera;
    view_ = view;
    step_ = step;
}

void OutlineDraw::set_target(std::optional<OutlineTarget> target, std::uint64_t revision) {
    const std::string key = target ? target->key : std::string();
    if (hole_ && key != holeKey_) {
        hole_ = false;
        draft_.clear();
        if (press_ == Press::Draft) press_ = Press::None;
        draftDirty_ = true;
        say("The node changed: the hole that was being drawn was dropped.");
    }
    const bool other = key != (target_ ? target_->key : std::string());
    if ((press_ == Press::Point || press_ == Press::Insert) && (other || revision != pressRevision_)) {
        press_ = Press::None;
        working_.reset();
        picked_.reset();
        say("The document changed: the drag was dropped.");
    }
    OutlineLoops next = target ? outline_loops(target->params) : OutlineLoops{};
    const double thickness = target ? model_outline_op_read(target->params).thickness : ModelOutlineOp{}.thickness;
    if (next != targetLoops_ || thickness != thickness_) draftDirty_ = true;  // a hole's crossings are against them
    if (other) {
        picked_.reset();
        expected_.reset();
    } else if (revision != revision_) {
        if (sizes_of(next) != (expected_ ? *expected_ : sizes_of(targetLoops_))) picked_.reset();
        expected_.reset();
    }
    target_ = std::move(target);
    revision_ = revision;
    targetLoops_ = std::move(next);
    thickness_ = thickness;
    if (picked_ && !working_ &&
        (picked_->loop >= targetLoops_.size() || picked_->index >= targetLoops_[picked_->loop].size()))
        picked_.reset();
}

const OutlinePlane& OutlineDraw::plane() const {
    static const OutlinePlane kViews[] = {outline_view_plane(OutlineView::Front), outline_view_plane(OutlineView::Side),
                                          outline_view_plane(OutlineView::Top)};
    if (!hole_ && !draft_.empty()) return kViews[static_cast<int>(draftView_)];
    if (target_) return target_->plane;
    return kViews[static_cast<int>(view_)];
}

bool OutlineDraw::editing() const { return target_ && (hole_ || draft_.empty()); }

const OutlineLoops& OutlineDraw::loops() const {
    static const OutlineLoops kNone;
    if (!editing()) return kNone;
    return working_ ? *working_ : targetLoops_;
}

bool OutlineDraw::point_at(double x, double y, OutlinePoint& out) const {
    if (!usable(x, y)) return false;
    Vec3 origin, direction;
    camera_.ray(x, y, origin, direction);
    if (!plane().hit(origin, direction, out)) return false;
    out = {outline_snap(out[0], step_), outline_snap(out[1], step_)};
    return true;
}

bool OutlineDraw::screen(OutlinePoint p, double& x, double& y) const {
    double depth = 0;
    return camera_.project(plane().at(p), x, y, depth);
}

bool OutlineDraw::near_screen(OutlinePoint p, double x, double y, double pixels) const {
    double sx = 0, sy = 0;
    return screen(p, sx, sy) && std::hypot(sx - x, sy - y) <= pixels;
}

bool OutlineDraw::crosses(OutlinePoint a, OutlinePoint b) const {
    const OutlineLoops& edited = loops();
    const double longest = std::max(0.001, longest_side(edited.empty() ? draft_ : edited[0]));
    const double thickness = editing() ? thickness_ : ModelOutlineOp{}.thickness;
    const auto hits = [&](OutlinePoint c, OutlinePoint d) {
        return model_outline_edges_cross(a, b, c, d, longest, thickness);
    };
    for (std::size_t i = 0; i + 1 < draft_.size(); ++i)
        if (hits(draft_[i], draft_[i + 1])) return true;
    for (const ModelOutlineLoop& l : edited)
        for (std::size_t i = 0; i < l.size(); ++i)
            if (hits(l[i], l[(i + 1) % l.size()])) return true;
    return false;
}

const std::vector<bool>& OutlineDraw::draft_crossings() const {
    if (!draftDirty_) return draftCross_;
    draftDirty_ = false;
    draftCross_.assign(draft_.empty() ? 0 : draft_.size() - 1, false);
    const double longest = std::max(0.001, longest_side(hole_ && !targetLoops_.empty() ? targetLoops_[0] : draft_));
    const double thickness = hole_ ? thickness_ : ModelOutlineOp{}.thickness;
    for (std::size_t i = 0; i < draftCross_.size(); ++i) {
        for (std::size_t j = i + 2; j < draftCross_.size(); ++j)
            if (model_outline_edges_cross(draft_[i], draft_[i + 1], draft_[j], draft_[j + 1], longest, thickness))
                draftCross_[i] = draftCross_[j] = true;
        if (!hole_) continue;
        for (const ModelOutlineLoop& l : targetLoops_)
            for (std::size_t k = 0; k < l.size(); ++k)
                if (model_outline_edges_cross(draft_[i], draft_[i + 1], l[k], l[(k + 1) % l.size()], longest,
                                              thickness))
                    draftCross_[i] = true;
    }
    return draftCross_;
}

bool OutlineDraw::add_point(OutlinePoint p) {
    if (!draft_.empty() && same(p, draft_.back())) return false;  // a double click
    const OutlineLoops& edited = loops();
    std::size_t total = draft_.size();
    bool taken = std::any_of(draft_.begin(), draft_.end(), [&](const OutlinePoint& q) { return same(p, q); });
    for (const ModelOutlineLoop& l : edited) {
        total += l.size();
        taken = taken || std::any_of(l.begin(), l.end(), [&](const OutlinePoint& q) { return same(p, q); });
    }
    if (taken) {
        say("There is already a point there: an outline may not touch itself.");
        return false;
    }
    if (total >= kModelOutlineMaxPoints) {
        say(std::format("An outline and its holes have at most {} points.", kModelOutlineMaxPoints));
        return false;
    }
    if (draft_.empty()) draftView_ = view_;
    draft_.push_back(p);
    draftDirty_ = true;
    say({});
    return true;
}

std::optional<OutlinePick> OutlineDraw::pick_point(double x, double y) const {
    const OutlineLoops& now = loops();
    std::optional<OutlinePick> best;
    double nearest = kPointPx;
    for (std::size_t l = 0; l < now.size(); ++l)
        for (std::size_t i = 0; i < now[l].size(); ++i) {
            double sx = 0, sy = 0;
            if (!screen(now[l][i], sx, sy) || std::hypot(sx - x, sy - y) > nearest) continue;
            nearest = std::hypot(sx - x, sy - y);
            best = OutlinePick{l, i};
        }
    return best;
}

std::optional<OutlinePick> OutlineDraw::pick_edge(double x, double y) const {
    const OutlineLoops& now = loops();
    std::optional<OutlinePick> best;
    double nearest = kEdgePx;
    for (std::size_t l = 0; l < now.size(); ++l)
        for (std::size_t i = 0; i < now[l].size(); ++i) {
            double ax = 0, ay = 0, bx = 0, by = 0;
            if (!screen(now[l][i], ax, ay) || !screen(now[l][(i + 1) % now[l].size()], bx, by)) continue;
            const double d = segment_pixels(x, y, ax, ay, bx, by);
            if (d > nearest) continue;
            nearest = d;
            best = OutlinePick{l, i};
        }
    return best;
}

void OutlineDraw::press(double x, double y) {
    if (press_ != Press::None || !usable(x, y)) return;
    OutlinePoint p;
    if (!point_at(x, y, p)) {
        say("This view sees the outline edge-on: pick another view.");
        return;
    }
    pressX_ = x, pressY_ = y;
    moved_ = closing_ = false;
    pressRevision_ = revision_;
    if (hole_ || !draft_.empty() || !target_) {
        press_ = Press::Draft;
        closing_ = draft_.size() >= 3 && (same(p, draft_.front()) || near_screen(draft_.front(), x, y, kClosePx));
        if (!closing_ && add_point(p)) lastDragged_ = false;
        return;
    }
    if (target_->knobPoints) {
        say("These points are written with a knob: change the knob, or give the field a plain value first.");
        return;
    }
    say({});
    if ((picked_ = pick_point(x, y))) {
        press_ = Press::Point;
        return;
    }
    if (const std::optional<OutlinePick> edge = pick_edge(x, y)) {
        OutlineLoops now = loops();
        ModelOutlineLoop& l = now[edge->loop];
        if (same(p, l[edge->index]) || same(p, l[(edge->index + 1) % l.size()])) {
            say("The grid puts the new point on an end of the edge: use a smaller step.");
            return;
        }
        l.insert(l.begin() + static_cast<std::ptrdiff_t>(edge->index) + 1, p);
        working_ = std::move(now);
        picked_ = OutlinePick{edge->loop, edge->index + 1};
        press_ = Press::Insert;
    }
}

void OutlineDraw::drag(double x, double y) {
    if (press_ == Press::None || !usable(x, y) || (!moved_ && std::hypot(x - pressX_, y - pressY_) < kDragPx)) return;
    moved_ = true;
    OutlinePoint p;
    if (!point_at(x, y, p)) return;
    if (press_ == Press::Draft) {
        if (closing_ || draft_.empty() || near_screen(draft_.back(), x, y, kFreehandPx) || same(p, draft_.back()))
            return;
        // A straight drag keeps its two ends, not a row of points.
        if (lastDragged_ && draft_.size() >= 2) {
            const OutlinePoint a = draft_[draft_.size() - 2], b = draft_.back();
            const double abx = b[0] - a[0], aby = b[1] - a[1], apx = p[0] - a[0], apy = p[1] - a[1];
            if (std::abs(abx * apy - aby * apx) <= 1e-9 && abx * (p[0] - b[0]) + aby * (p[1] - b[1]) > 0) {
                draft_.back() = p;
                draftDirty_ = true;
                return;
            }
        }
        if (add_point(p)) lastDragged_ = true;
        return;
    }
    if (!working_) working_ = loops();
    (*working_)[picked_->loop][picked_->index] = p;
}

void OutlineDraw::abandon() {
    if (press_ == Press::Insert) picked_.reset();
    press_ = Press::None;
    working_.reset();
}

std::optional<OutlineWrite> OutlineDraw::release(double x, double y) {
    if (!usable(x, y)) {
        abandon();
        return std::nullopt;
    }
    const Press was = std::exchange(press_, Press::None);
    if (was == Press::None) return std::nullopt;
    if (was == Press::Draft) {
        const bool onFirst = draft_.size() >= 3 && near_screen(draft_.front(), x, y, kClosePx);
        // A press the grid put on the first point closes, however far from it on screen; a drag has to end on it.
        if ((closing_ && !moved_) || ((closing_ || moved_) && onFirst)) return close();
        OutlinePoint p;
        if (moved_ && !draft_.empty() && !near_screen(draft_.back(), x, y, kDragPx) && point_at(x, y, p)) add_point(p);
        return std::nullopt;
    }
    if (was == Press::Point && !moved_) {
        working_.reset();
        return std::nullopt;
    }
    const std::optional<OutlineLoops> now = std::exchange(working_, std::nullopt);
    if (!now || *now == targetLoops_) return std::nullopt;
    std::optional<OutlineWrite> w =
        write_loops(*now, was == Press::Insert ? "Add outline point" : "Move outline point");
    if (!w && was == Press::Insert) picked_.reset();
    return w;
}

// The model.edit that gives the edited node these loops; refused (and said) when the command would refuse it.
std::optional<OutlineWrite> OutlineDraw::write_loops(const OutlineLoops& now, const std::string& label) {
    if (std::string why = outline_problem(target_->params, now); !why.empty()) {
        say(std::move(why));
        return std::nullopt;
    }
    const OutlineLoops& before = targetLoops_;
    OutlineWrite w;
    w.pointer = target_->pointer;
    w.label = label;
    w.values = Json::object();
    if (now[0] != before[0]) w.values["points"] = loop_json(now[0]);
    if (!std::equal(now.begin() + 1, now.end(), before.begin() + 1, before.end()))
        w.values["holes"] = now.size() > 1 ? holes_json(now) : Json();  // null removes the field
    say({});
    expected_ = sizes_of(now);
    return w;
}

std::optional<OutlineWrite> OutlineDraw::close() {
    if (!drawing()) return std::nullopt;
    press_ = Press::None;
    if (draft_.size() < 3) {
        say("An outline, or a hole, needs at least 3 points.");
        return std::nullopt;
    }
    if (hole_) {
        OutlineLoops now = loops();
        now.push_back(draft_);
        return write_loops(now, "Draw outline hole");
    }
    // Checked where it was drawn first, so the coordinates in the message are the ones the view shows.
    if (std::string why = outline_problem(Json::object(), {draft_}); !why.empty()) {
        say(std::move(why));
        return std::nullopt;
    }
    // The points are written around the middle of the drawing, and the node's position puts it where it was drawn.
    OutlinePoint lo = draft_[0], hi = draft_[0];
    for (const OutlinePoint& p : draft_)
        for (std::size_t k = 0; k < 2; ++k) lo[k] = std::min(lo[k], p[k]), hi[k] = std::max(hi[k], p[k]);
    const OutlinePoint mid{outline_snap((lo[0] + hi[0]) / 2, step_), outline_snap((lo[1] + hi[1]) / 2, step_)};
    ModelOutlineLoop points = draft_;
    for (OutlinePoint& p : points) p = {round6(p[0] - mid[0]), round6(p[1] - mid[1])};
    if (std::string why = outline_problem(Json::object(), {points}); !why.empty()) {
        say(std::move(why));
        return std::nullopt;
    }
    OutlineWrite w;
    w.add = true;
    w.label = "Draw outline";
    w.node = Json::object({{"op", "outline"}, {"points", loop_json(points)}});
    const Vec3 at = plane().at(mid), turn = outline_view_info(draftView_).rotation;
    const auto vec = [](Vec3 v) {
        return Json::array(
            {round6(static_cast<double>(v.x)), round6(static_cast<double>(v.y)), round6(static_cast<double>(v.z))});
    };
    if (at != Vec3{}) w.node["position"] = vec(at);
    if (turn != Vec3{}) w.node["rotation"] = vec(turn);
    say({});
    return w;
}

std::optional<OutlineWrite> OutlineDraw::erase() {
    if (press_ == Press::Point || press_ == Press::Insert) return std::nullopt;
    if (!draft_.empty()) {
        draft_.pop_back();
        draftDirty_ = true;
        press_ = Press::None;
        lastDragged_ = false;
        say({});
        return std::nullopt;
    }
    if (!editing() || !picked_ || target_->knobPoints) return std::nullopt;
    OutlineLoops now = loops();
    ModelOutlineLoop& l = now[picked_->loop];
    if (l.size() <= 3) {
        say(picked_->loop == 0 ? "An outline keeps at least 3 points: remove the node to drop it."
                               : "A hole keeps at least 3 points: Remove hole drops it.");
        return std::nullopt;
    }
    l.erase(l.begin() + static_cast<std::ptrdiff_t>(picked_->index));
    std::optional<OutlineWrite> w = write_loops(now, "Remove outline point");
    if (w) picked_.reset();
    return w;
}

bool OutlineDraw::cancel() {
    if (drawing()) {
        draft_.clear();
        draftDirty_ = true;
        hole_ = false;
        press_ = Press::None;
        say({});
        return true;
    }
    if (press_ != Press::None || picked_) {
        press_ = Press::None;
        working_.reset();
        picked_.reset();
        say({});
        return true;
    }
    return false;
}

void OutlineDraw::start_hole() {
    if (!editing() || drawing() || pressed() || target_->knobPoints) return;
    hole_ = true;
    draftDirty_ = true;
    holeKey_ = target_->key;
    picked_.reset();
    say({});
}

std::optional<OutlineWrite> OutlineDraw::remove_hole() {
    if (!editing() || drawing() || pressed() || !picked_ || picked_->loop == 0 || target_->knobPoints)
        return std::nullopt;
    OutlineLoops now = loops();
    now.erase(now.begin() + static_cast<std::ptrdiff_t>(picked_->loop));
    std::optional<OutlineWrite> w = write_loops(now, "Remove outline hole");
    if (w) picked_.reset();
    return w;
}

void OutlineDraw::committed() {
    draft_.clear();
    draftDirty_ = true;
    hole_ = false;
    press_ = Press::None;
}

void OutlineDraw::reset() {
    committed();
    working_.reset();
    picked_.reset();
    target_.reset();
    targetLoops_.clear();
    expected_.reset();
    message_.clear();
}

}  // namespace fa::editor
