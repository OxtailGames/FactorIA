// The canvas of the Vector panel: the picture of the drawing, what is drawn over it (selection, nodes, the pen, guides)
// and what the pointer and the keyboard do there.
#include <algorithm>
#include <array>
#include <cmath>
#include <numbers>
#include <span>
#include <set>
#include <tuple>
#include <unordered_set>

#include "fa/toolui/widgets/canvas.h"
#include "vector_panel.h"

namespace fa::editor {

using toolui::CanvasPainter;
using toolui::CanvasPoint;
using toolui::CanvasRect;
using toolui::ColorRole;
using toolui::UiKey;
using toolui::operator""_k;

namespace {

constexpr double kHit = 6.0;         // how near the pointer has to be, logical units
constexpr double kBoxHandle = 4.5;   // half the side of a handle of the transform box
constexpr double kRotateReach = 22;  // how far outside a corner a press still rotates
constexpr double kStart = 3.0;       // how far the pointer goes before a press is a drag
constexpr float kTinyShape = 8.0f;   // a shape smaller than this on screen is outlined as its box
constexpr double kPiD = std::numbers::pi;
constexpr std::size_t kUploadPerFrame = std::size_t(2) * 1024 * 1024;  // pixels of the picture sent in one frame
constexpr double kSettle = 0.15;  // seconds the view is still before the picture is drawn again

// Drawing space to drawing space: x' = a x + c y + e, y' = b x + d y + f.
struct Matrix {
    double a = 1, b = 0, c = 0, d = 1, e = 0, f = 0;
    VecPoint operator()(VecPoint p) const { return {a * p.x + c * p.y + e, b * p.x + d * p.y + f}; }
};

// The shapes whose nodes the Node tool edits: the selected shapes, and the shapes inside the selected groups.
std::vector<const VecItem*> node_shapes(const VectorModel& m) {
    std::vector<const VecItem*> out;
    const VecScene& scene = m.scene();
    std::vector<int> open = m.selected_items();
    std::reverse(open.begin(), open.end());
    while (!open.empty()) {
        const VecItem& it = scene.items[static_cast<std::size_t>(open.back())];
        open.pop_back();
        if (it.isGroup) {
            for (std::size_t i = it.children.size(); i-- > 0;) open.push_back(it.children[i]);
        } else if (it.problem.empty() && !it.nodes.empty() && !it.locked && !it.lockedByAncestor) {
            out.push_back(&it);
        }
    }
    return out;
}

bool is_line(const VectorViewState& v) {
    return v.tool == VectorTool::Line || (v.tool == VectorTool::Shape && v.shapeKind == "arrow");
}

void append_segment(const VecSubpath& sub, int segment, std::vector<VecPoint>& out) {
    if (!vector_segment_is_curve(sub, segment)) {
        out.push_back(sub.nodes[static_cast<std::size_t>((segment + 1) % static_cast<int>(sub.nodes.size()))].p);
        return;
    }
    for (int i = 1; i <= 14; ++i) out.push_back(vector_segment_point(sub, segment, i / 14.0));
}

std::vector<VecPoint> polyline_of(const VecSubpath& sub) {
    std::vector<VecPoint> out;
    if (sub.nodes.empty()) return out;
    out.push_back(sub.nodes[0].p);
    const int segments = vector_segment_count(sub);
    for (int s = 0; s < segments; ++s) append_segment(sub, s, out);
    return out;
}

// What draws in drawing coordinates, in pixels of the canvas.
struct Ink {
    CanvasPainter& paint;
    float scale;

    Vec2 at(VecPoint p) const { return paint.transform().to_px(CanvasPoint{p.x, p.y}); }
    // A line that shows on any picture: the colour over a shadow of it.
    void path(std::span<const Vec2> points, Color color, float width = 1.0f, bool shadow = true) const {
        if (points.size() < 2) return;
        if (shadow) paint.px_path(points, paint.color(ColorRole::Shadow, 0.8f), width + 2.0f);
        paint.px_path(points, color, width);
    }
    void line(Vec2 a, Vec2 b, Color color, float width = 1.0f, bool shadow = true) const {
        if (shadow) paint.px_line(a, b, paint.color(ColorRole::Shadow, 0.8f), width + 2.0f);
        paint.px_line(a, b, color, width);
    }
    void quad(const VecRect& r, const Matrix& m, Color color, bool shadow = false) const {
        const std::array<Vec2, 5> corners{at(m({r.x0, r.y0})), at(m({r.x1, r.y0})), at(m({r.x1, r.y1})),
                                          at(m({r.x0, r.y1})), at(m({r.x0, r.y0}))};
        path(corners, color, 1.0f, shadow);
    }
    void circle(Vec2 c, float radius, Color color, float width = 1.0f) const {
        std::vector<Vec2> points;
        for (int i = 0; i <= 24; ++i) {
            const double a = i * kPiD / 12.0;
            points.push_back({c.x + radius * scale * static_cast<float>(std::cos(a)),
                              c.y + radius * scale * static_cast<float>(std::sin(a))});
        }
        paint.px_path(points, color, width);
    }
    void anchor(Vec2 c, bool round, Color fill) const {
        const float r = static_cast<float>(kBoxHandle) * scale;
        const Color edge = paint.color(ColorRole::Shadow);
        if (round) {
            paint.px_dot(c, static_cast<float>(kBoxHandle) + 1.0f, edge);
            paint.px_dot(c, static_cast<float>(kBoxHandle), fill);
        } else {
            paint.px_box({c.x - r, c.y - r, r * 2, r * 2}, fill);
            paint.px_border({c.x - r, c.y - r, r * 2, r * 2}, edge);
        }
    }
};

}  // namespace

// --------------------------------------------------------------------------------------------- the shapes, for the canvas
struct VectorPanel::Shapes final : toolui::CanvasModel {
    explicit Shapes(VectorPanel& owner) : panel(owner) {}
    VectorPanel& panel;
    const VectorModel* model = nullptr;
    std::vector<int> items;  // of the scene: the shapes that show
    std::vector<std::string> keys;
    std::uint64_t made = 1, seen = 0;

    void read(const VectorModel& m) {
        if (model == &m && seen == m.revision()) return;
        model = &m;
        seen = m.revision();
        ++made;
        items.clear();
        keys.clear();
        std::unordered_set<std::string> taken;
        for (const VecItem& it : m.scene().items) {
            if (it.isGroup || !it.hasBounds || it.hidden || it.hiddenByAncestor) continue;
            items.push_back(it.index);
            std::string k = it.ref;
            for (int n = 2; !taken.insert(k).second; ++n) k = it.ref + "\x1f" + std::to_string(n);
            keys.push_back(std::move(k));
        }
    }
    // Null when the drawing changed and read() has not been told.
    const VecItem* item(std::size_t i) const {
        if (!model || i >= items.size()) return nullptr;
        const std::size_t at = static_cast<std::size_t>(items[i]);
        return at < model->scene().items.size() ? &model->scene().items[at] : nullptr;
    }
    std::size_t count() const override { return items.size(); }
    std::string key(std::size_t i) const override { return keys[i]; }
    CanvasRect rect(std::size_t i) const override {
        const VecItem* it = item(i);
        if (!it) return {};
        const VecRect& r = it->visualBounds;
        return {r.x0, r.y0, r.width(), r.height()};
    }
    std::string name(std::size_t i) const override {
        const VecItem* it = item(i);
        return !it ? std::string() : it->id.empty() ? "<" + it->tag + ">" : it->id;
    }
    std::uint64_t revision() const override { return made; }
    bool hit(std::size_t i, CanvasPoint at, double tolerance) const override {
        const VecItem* it = item(i);
        return it && !it->locked && !it->lockedByAncestor && vector_item_hit(*it, {at.x, at.y}, tolerance);
    }
    bool draws_over() const override { return true; }
    bool quiet(std::size_t) const override { return true; }
    // The box of what a click would pick, under the pointer.
    void draw(std::size_t i, CanvasPainter& paint, const toolui::CanvasItemState& state) const override {
        const VecItem* it = item(i);
        const VectorTool tool = panel.view_.tool;
        if (!it || !state.hot || panel.drag_busy() || (tool != VectorTool::Select && tool != VectorTool::Node)) return;
        const VecScene& scene = model->scene();
        const int level = scene.pick_in_context(it->index, model->index_of(model->context()));
        if (level < 0) return;
        const VecItem& picked = scene.items[static_cast<std::size_t>(level)];
        if (!picked.hasBounds || model->is_selected(picked.ref)) return;
        const Ink ink{paint, paint.scale()};
        ink.quad(picked.bounds, {}, paint.color(ColorRole::TextDim), true);
    }
};

// ------------------------------------------------------------------------------------------------------------ one gesture
struct VectorPanel::Drag {
    enum class Kind { None, Marquee, NodeMarquee, Create, Pen, Move, Scale, Rotate, NodeMove, HandleMove };
    Kind kind = Kind::None;
    VecPoint press, current;
    bool moved = false, shiftAtPress = false;
    bool live = false;              // every move runs the command and the canvas shows its result
    std::uint64_t revision = 0;     // of the drawing when it began (a gesture that is not live)
    std::vector<std::string> refs;  // of Move, Scale and Rotate
    std::unordered_set<int> items;  // the shapes they move, groups opened
    VecRect box;
    int dirX = 0, dirY = 0;
    VecPoint anchor;
    double startAngle = 0;
    Matrix matrix;  // what Move, Scale and Rotate do so far
    VectorNodeRef node;
    VecPoint nodeStart;
    bool handleOut = false;
    VecNodePath path;  // of node.shape as the gesture leaves it (not live)
    std::string command;
    Json args;  // the command's, or for NodeMove and HandleMove its operations
    VectorSnapKind snap = VectorSnapKind::None;
    VecPoint snapAt;
};

struct VectorPanel::Tool final : toolui::CanvasTool {
    explicit Tool(VectorPanel& owner) : panel(owner) {}
    VectorPanel& panel;
    bool press(CanvasPoint at, std::uint8_t modifiers, int presses) override {
        panel.press(at, modifiers, presses);
        return true;
    }
    void holding(std::uint8_t modifiers) override { panel.held_ = modifiers; }
    void drag(CanvasPoint at, bool ended, bool cancelled) override {
        if (cancelled) {
            if (panel.model_) panel.cancel_gesture(*panel.model_);
            return;
        }
        panel.move(at);
        if (ended) panel.release();
    }
    bool key(const toolui::FieldInput& in) override { return panel.key(in); }
    bool wants_escape() const override { return panel.wants_escape(); }
    bool wants_confirm() const override { return panel.drag_busy() || (panel.model_ && panel.model_->pen().active); }
    std::uint64_t drawn() const override { return panel.drawn_; }
};

VectorPanel::VectorPanel(PictureStore& pictures, bool threaded)
    : store_(pictures), shapes_(std::make_unique<Shapes>(*this)), layers_(make_layers()),
      tool_(std::make_unique<Tool>(*this)), drag_(std::make_unique<Drag>()), renderer_(threaded),
      pictures_{ImagePicture(pictures), ImagePicture(pictures)} {}

VectorPanel::~VectorPanel() = default;

bool VectorPanel::drag_busy() const { return drag_->kind != Drag::Kind::None; }

bool VectorPanel::dragging() const { return drag_busy(); }

void VectorPanel::reset_drag() { *drag_ = Drag{}; }

void VectorPanel::reset_shapes() { shapes_->model = nullptr; }

bool VectorPanel::wants_escape() const {
    if (!model_) return false;
    return drag_busy() || model_->pen().active || !model_->selected_nodes().empty() || !model_->selection().empty() ||
           !model_->context().empty();
}

void VectorPanel::cancel_gesture(VectorModel& model) {
    if (!drag_busy()) return;
    if (drag_->kind == Drag::Kind::Pen) model.pen_release();
    model.cancel_preview();
    *drag_ = Drag{};
    changed();
}

void VectorPanel::pick_tool(VectorModel& model, VectorTool tool) {
    if (tool == view_.tool) return;
    cancel_gesture(model);
    if (model.pen().active) {
        if (model.pen_can_finish() && host_ && host_->editable)
            host_->edited(model.pen_finish(false));
        else
            model.pen_cancel();
    }
    view_.tool = tool;
    changed();
}

void VectorPanel::zoom_to(double to) {
    toolui::CanvasView& v = view_.canvas;
    const double z = std::clamp(to, kVectorMinZoom, kVectorMaxZoom);
    // what is in the middle stays there
    const double cx = v.x + canvasSize_.x / (2.0 * v.zoomX), cy = v.y + canvasSize_.y / (2.0 * v.zoomY);
    v.zoomX = v.zoomY = z;
    v.x = cx - canvasSize_.x / (2.0 * z);
    v.y = cy - canvasSize_.y / (2.0 * z);
    view_.fitNext = false;
    changed();
}

void VectorPanel::fit(toolui::CanvasView& shown, Vec2 sizePx, float scale) const {
    const double w = sizePx.x / scale, h = sizePx.y / scale;
    if (!model_ || w < 40.0 || h < 40.0) return;
    VecRect r = model_->scene().canvas;
    VecRect selected;
    if (shown.request == toolui::CanvasRequest::FitSelection && model_->selection_bounds(selected)) r = selected;
    const double iw = std::max(1e-3, r.width()), ih = std::max(1e-3, r.height());
    const double z = std::clamp(std::min((w - 32.0) / iw, (h - 32.0) / ih), kVectorMinZoom, kVectorMaxZoom);
    shown.zoomX = shown.zoomY = z;
    shown.x = r.center().x - w / (2.0 * z);
    shown.y = r.center().y - h / (2.0 * z);
    shown.request = toolui::CanvasRequest::None;
}

// ------------------------------------------------------------------------------------------------------------- the canvas
void VectorPanel::canvas(toolui::Ui& ui, const VectorHost& host) {
    VectorModel& m = *host.model;
    shapes_->read(m);
    if (view_.fitNext) view_.canvas.request = toolui::CanvasRequest::Fit;
    if (!host.editable) cancel_gesture(m);
    // a drawing that changed under a gesture that has not touched it yet ends the gesture
    if (drag_busy() && !drag_->live && drag_->revision != m.revision()) cancel_gesture(m);

    if (seenSelection_ != m.selection_revision() || seenRevision_ != m.revision()) {
        seenSelection_ = m.selection_revision();
        seenRevision_ = m.revision();
        canvasSelection_.clear();
        for (const std::string& ref : m.selection()) canvasSelection_.keys.insert(ref);
        changed();
    }

    toolui::CanvasViewProps p;
    p.name = "editor.vector.canvas"_k;
    p.model = shapes_.get();
    p.view = &view_.canvas;
    p.selection = &canvasSelection_;
    p.selectionRevision = m.selection_revision() + 1;
    p.limits = {kVectorMinZoom, kVectorMaxZoom, kVectorMinZoom, kVectorMaxZoom};
    p.grid = false;
    p.movable = false;
    p.snapItems = false;
    p.tool = tool_.get();
    p.drawRevision = drawn_;
    p.underlay = [this](CanvasPainter& paint) { underlay(paint); };
    p.overlay = [this](CanvasPainter& paint) { overlay(paint); };
    p.constrain = [this, &ui](toolui::CanvasView& shown, Vec2 sizePx) {
        if (shown.request != toolui::CanvasRequest::Fit && shown.request != toolui::CanvasRequest::FitSelection) return;
        fit(shown, sizePx, ui.scale());
        if (shown.request != toolui::CanvasRequest::None) return;
        // A panel that has just been opened may give the canvas a passing size in its first build (the dock has not
        // placed it yet): the drawing is fitted again until two builds agree on the size.
        if (sizePx.x == view_.fittedSize.x && sizePx.y == view_.fittedSize.y) view_.fitNext = false;
        view_.fittedSize = sizePx;
    };
    p.layout.grow = 1.0f;
    p.layout.minHeight = 0.0f;
    p.layout.minWidth = 0.0f;
    canvasId_ = ui.child_id("canvas");
    track("vec:canvas", canvasId_);
    const bool penActive = m.pen().active;
    const toolui::CanvasViewResult r = toolui::canvas_view(ui, "canvas", p);
    canvasSize_ = r.size;
    hot_ = r.hot;
    if (penActive && (r.pointer.x != pointer_.x || r.pointer.y != pointer_.y || r.hovered != hovered_)) {
        changed();
        ui.invalidate();
    }
    pointer_ = r.pointer;
    hovered_ = r.hovered;
    // the keyboard walked to another shape
    if (r.changed) {
        std::vector<std::string> refs;
        for (const std::string& k : canvasSelection_.keys) refs.push_back(k.substr(0, k.find('\x1f')));
        m.select(refs);
        ui.invalidate();
    }
    if (r.activated) {
        m.select({r.activated->substr(0, r.activated->find('\x1f'))});
        ui.invalidate();
    }
    if (r.viewChanged) changed();
    if (view_.fitNext || seenSelection_ != m.selection_revision() || seenRevision_ != m.revision()) ui.invalidate();
    schedule_picture(ui, host);
}

Vec2 VectorPanel::drawing_to_window(const toolui::Ui& ui, double x, double y) const {
    const Rect r = ui.last_rect(canvasId_);
    const float scale = std::max(0.1f, ui.scale());
    const Vec2 p = toolui::canvas_transform(view_.canvas, {r.w, r.h}, scale).to_px(CanvasPoint{x, y});
    return {(r.x + p.x) / scale, (r.y + p.y) / scale};
}

// ------------------------------------------------------------------------------------------------------------ the picture
bool VectorPanel::picture_pending() const {
    return renderer_.busy() || !uploading_.image.empty() || viewChangedAt_ >= 0;
}

void VectorPanel::schedule_picture(toolui::Ui& ui, const VectorHost& host) {
    VectorModel& m = *host.model;
    if (!m.valid()) {
        renderer_.reset();
        uploading_ = {};
        pictures_[0].clear();
        pictures_[1].clear();
        asked_ = false;
        viewChangedAt_ = -1;
        return;
    }
    const float scale = std::max(0.1f, ui.scale());
    const double z = view_.canvas.zoomX;
    const VecRect cv = m.scene().canvas;
    // what is on screen of the drawing
    const VecRect vis{std::max(cv.x0, view_.canvas.x), std::max(cv.y0, view_.canvas.y),
                      std::min(cv.x1, view_.canvas.x + canvasSize_.x / z),
                      std::min(cv.y1, view_.canvas.y + canvasSize_.y / z)};
    if (view_.fitNext || canvasSize_.x < 1.0f || vis.x1 <= vis.x0 || vis.y1 <= vis.y0) {
        viewChangedAt_ = -1;  // nothing of it is in sight: keep what there is, with nothing to wait for
        return;
    }
    const bool stale = !asked_ || askedRevision_ != m.revision();
    if (!stale) {
        const double eps = 1e-6;
        const bool covers = askedRegion_.x0 <= vis.x0 + eps && askedRegion_.y0 <= vis.y0 + eps &&
                            askedRegion_.x1 >= vis.x1 - eps && askedRegion_.y1 >= vis.y1 - eps;
        if (covers && std::abs(askedZoom_ - z) <= 0.02 * z) {
            viewChangedAt_ = -1;
            return;
        }
        // while the view moves the old picture is stretched
        if (viewChangedAt_ < 0 || seenView_[0] != view_.canvas.x || seenView_[1] != view_.canvas.y ||
            seenView_[2] != z) {
            seenView_[0] = view_.canvas.x;
            seenView_[1] = view_.canvas.y;
            seenView_[2] = z;
            viewChangedAt_ = ui.now();
        }
        const double still = ui.now() - viewChangedAt_;
        if (still < kSettle) {
            ui.wake_in(kSettle - still);
            return;
        }
    }
    viewChangedAt_ = -1;
    // what is on screen and a quarter of it on each side, so that a small pan needs no new picture
    const double padX = (vis.x1 - vis.x0) * 0.25, padY = (vis.y1 - vis.y0) * 0.25;
    VectorPictureJob job;
    job.region = {std::max(cv.x0, vis.x0 - padX), std::max(cv.y0, vis.y0 - padY), std::min(cv.x1, vis.x1 + padX),
                  std::min(cv.y1, vis.y1 + padY)};
    double pixels = z * scale;
    const double longest = std::max(job.region.width(), job.region.height()) * pixels;
    if (longest > kVectorMaxPicture) pixels *= kVectorMaxPicture / longest;
    job.width = static_cast<int>(std::clamp(std::ceil(job.region.width() * pixels), 1.0, double(kVectorMaxPicture)));
    job.height = static_cast<int>(std::clamp(std::ceil(job.region.height() * pixels), 1.0, double(kVectorMaxPicture)));
    if (!svgCopy_ || svgCopyRevision_ != m.revision()) {
        svgCopy_ = std::make_shared<const std::string>(m.svg());
        svgCopyRevision_ = m.revision();
    }
    job.svg = svgCopy_;
    job.limits = m.limits();
    job.revision = m.revision();
    job.zoom = z;
    asked_ = true;
    askedRevision_ = m.revision();
    askedRegion_ = job.region;
    askedZoom_ = z;
    renderer_.request(std::move(job));
}

bool VectorPanel::take_picture() {
    ImagePicture& back = pictures_[1 - front_];
    if (std::optional<VectorPictureDone> done = renderer_.take()) {
        rasterMs_ = done->ms;
        if (!done->error.empty()) {
            if (model_)
                model_->set_status(toolui::Text("editor.vector_model.say.cannotDraw"_k,
                                                Json{{"why", toolui::literal_text(done->error)}}));
            return true;
        }
        uploading_ = std::move(*done);
        back.resize(uploading_.image.width, uploading_.image.height);
        back.mark_all();
    }
    if (uploading_.image.empty()) return false;
    back.upload(uploading_.image, kUploadPerFrame);
    if (back.pending()) return false;
    front_ = 1 - front_;
    shownRegion_ = uploading_.region;
    shownRevision_ = uploading_.revision;
    uploading_ = {};
    pictures_[1 - front_].clear();
    changed();
    return true;
}

// ------------------------------------------------------------------------------------------------------------ the drawing
void VectorPanel::underlay(CanvasPainter& paint) {
    if (!model_ || !model_->valid()) return;
    const Ink ink{paint, paint.scale()};
    const Vec2 size = paint.size_px();
    const Color sunken = paint.color(ColorRole::Sunken);
    paint.px_checker({0.0f, 0.0f, size.x, size.y}, std::max(size.x, size.y) + 1.0f, sunken, sunken);
    const VecRect cv = model_->scene().canvas;
    const Vec2 a = ink.at({cv.x0, cv.y0}), b = ink.at({cv.x1, cv.y1});
    const Rect box{std::max(a.x, -1.0f), std::max(a.y, -1.0f), std::min(b.x, size.x + 1.0f) - std::max(a.x, -1.0f),
                   std::min(b.y, size.y + 1.0f) - std::max(a.y, -1.0f)};
    if (view_.checker)
        paint.px_checker(box, 12.0f * paint.scale(), paint.color(ColorRole::CheckerA),
                         paint.color(ColorRole::CheckerB));
    const ImagePicture& picture = pictures_[front_];
    if (picture.width() > 0 && picture.height() > 0) {
        std::vector<ImagePicture::Piece> pieces;
        picture.pieces({0, 0, picture.width(), picture.height()}, pieces);
        const double sx = shownRegion_.width() / picture.width(), sy = shownRegion_.height() / picture.height();
        for (const ImagePicture::Piece& piece : pieces) {
            const Vec2 p0 = ink.at({shownRegion_.x0 + piece.rect.x * sx, shownRegion_.y0 + piece.rect.y * sy});
            const Vec2 p1 = ink.at({shownRegion_.x0 + (piece.rect.x + piece.rect.w) * sx,
                                    shownRegion_.y0 + (piece.rect.y + piece.rect.h) * sy});
            paint.px_image(
                {{p0.x, p0.y, p1.x - p0.x, p1.y - p0.y}, piece.view, {piece.u0, piece.v0}, {piece.u1, piece.v1}});
        }
    }
    paint.px_border({a.x, a.y, b.x - a.x, b.y - a.y}, paint.color(ColorRole::LineStrong));
    const VectorSnapSettings& snap = model_->snapping;
    if (snap.grid && snap.gridSize > 0 && snap.gridSize * view_.canvas.zoomX >= 5.0) {
        const double g = snap.gridSize;
        const CanvasRect seen = paint.visible();
        const double x0 = std::max(seen.x, cv.x0), x1 = std::min(seen.right(), cv.x1), y0 = std::max(seen.y, cv.y0),
                     y1 = std::min(seen.bottom(), cv.y1);
        const Color line = paint.color(ColorRole::TextDim, 0.25f);
        // counted, so that a step below the precision of the numbers cannot spin
        const double firstX = std::ceil(x0 / g), firstY = std::ceil(y0 / g);
        for (int i = 0; i < 4096 && (firstX + i) * g <= x1; ++i)
            paint.px_line(ink.at({(firstX + i) * g, y0}), ink.at({(firstX + i) * g, y1}), line);
        for (int i = 0; i < 4096 && (firstY + i) * g <= y1; ++i)
            paint.px_line(ink.at({x0, (firstY + i) * g}), ink.at({x1, (firstY + i) * g}), line);
    }
}

void VectorPanel::overlay(CanvasPainter& paint) {
    if (!model_ || !model_->valid()) return;
    VectorModel& m = *model_;
    const VecScene& scene = m.scene();
    const Drag& d = *drag_;
    const Ink ink{paint, paint.scale()};
    const bool editable = host_ && host_->editable;
    const Vec2 size = paint.size_px();
    const Color strong = paint.color(ColorRole::Text), dim = paint.color(ColorRole::TextDim),
                amber = paint.color(ColorRole::SelectedLine);
    const CanvasRect seen = paint.visible();
    const VecRect inView{seen.x, seen.y, seen.right(), seen.bottom()};

    if (m.snapping.guides) {
        for (double x : m.guidesX) paint.px_line({ink.at({x, 0}).x, 0.0f}, {ink.at({x, 0}).x, size.y}, dim);
        for (double y : m.guidesY) paint.px_line({0.0f, ink.at({0, y}).y}, {size.x, ink.at({0, y}).y}, dim);
    }

    // a gesture that does not run the command shows where the outlines of what it moves go
    const bool ghost = !d.live && d.moved &&
                       (d.kind == Drag::Kind::Move || d.kind == Drag::Kind::Scale || d.kind == Drag::Kind::Rotate);
    const bool behind = shownRevision_ != m.revision();  // the picture is not this drawing yet
    std::size_t points = 0;
    std::vector<Vec2> line;
    // Only what the screen can tell apart is drawn: a shape of a few pixels is its box, and the points of a ring keep
    // a pixel or more between them.
    const float step = paint.scale();
    const auto tiny = [&](const VecRect& r, const Matrix& by) {
        const Vec2 a = ink.at(by({r.x0, r.y0})), b = ink.at(by({r.x1, r.y1}));
        return std::max(std::abs(b.x - a.x), std::abs(b.y - a.y)) < kTinyShape * step;
    };

    const auto outline = [&](const VecItem& it, const Matrix& by, Color color) {
        if (tiny(it.bounds, by)) {
            points += 5;
            ink.quad(it.bounds, by, color);
            return;
        }
        for (std::size_t r = 0; r < it.rings.size(); ++r) {
            line.clear();
            const std::vector<VecPoint>& ring = it.rings[r];
            for (std::size_t i = 0; i < ring.size(); ++i) {
                const Vec2 p = ink.at(by(ring[i]));
                if (line.empty() || i + 1 == ring.size() ||
                    std::max(std::abs(p.x - line.back().x), std::abs(p.y - line.back().y)) >= step)
                    line.push_back(p);
            }
            if (r < it.ringClosed.size() && it.ringClosed[r] && !line.empty()) line.push_back(line.front());
            points += line.size();
            ink.path(line, color, 1.0f, false);
        }
    };

    // the selection: each shape's box, and one transform box around them
    const std::vector<int> selected = m.selected_items();
    const bool boxes = selected.size() > 1 || view_.tool != VectorTool::Select;
    if (selected.size() <= kVectorMaxBoxes) {
        for (int i : selected) {
            const VecItem& it = scene.items[static_cast<std::size_t>(i)];
            if (!it.hasBounds) continue;
            const Matrix by = ghost ? d.matrix : Matrix{};
            if (!ghost && !it.bounds.intersects(inView)) continue;
            // a tiny shape on its way is already drawn as its box by the outlines below
            if (ghost && !it.isGroup && tiny(it.bounds, by)) continue;
            if (boxes) ink.quad(it.bounds, by, paint.color(ColorRole::SelectedLine, 0.6f));
        }
    }
    if (ghost || behind) {
        const std::vector<int>* of = &selected;
        std::vector<int> moved;
        if (ghost) {
            moved.assign(d.items.begin(), d.items.end());
            std::sort(moved.begin(), moved.end());
            of = &moved;
        }
        for (int i : *of) {
            if (points >= kVectorMaxOutline) break;
            const VecItem& it = scene.items[static_cast<std::size_t>(i)];
            if (it.isGroup || !it.hasBounds || (!ghost && !it.visualBounds.intersects(inView))) continue;
            outline(it, ghost ? d.matrix : Matrix{}, amber);
        }
    }
    // the element whose row of the layers the pointer is on
    const int hovered = hoverRef_.empty() ? -1 : m.index_of(hoverRef_);
    if (hovered >= 0 && d.kind == Drag::Kind::None) {
        const VecItem& it = scene.items[static_cast<std::size_t>(hovered)];
        if (it.hasBounds && !m.is_selected(it.ref)) ink.quad(it.bounds, {}, paint.color(ColorRole::TextDim), true);
    }
    VecRect box;
    if (view_.tool == VectorTool::Select && d.kind != Drag::Kind::Create && m.selection_bounds(box, false)) {
        const Matrix by = ghost ? d.matrix : Matrix{};
        ink.quad(box, by, amber, true);
        if (editable) {
            for (int dy = -1; dy <= 1; ++dy)
                for (int dx = -1; dx <= 1; ++dx) {
                    if (dx == 0 && dy == 0) continue;
                    ink.anchor(
                        ink.at(by({box.center().x + dx * box.width() * 0.5, box.center().y + dy * box.height() * 0.5})),
                        false, strong);
                }
        }
    }

    // nodes and handles (Node tool)
    if (view_.tool == VectorTool::Node) {
        const bool local =
            !d.live && (d.kind == Drag::Kind::NodeMove || d.kind == Drag::Kind::HandleMove) && !d.path.empty();
        std::set<std::tuple<std::string_view, int, int>> picked;
        for (const VectorNodeRef& n : m.selected_nodes()) picked.emplace(n.shape, n.subpath, n.node);
        int shown = 0;
        for (const VecItem* it : node_shapes(m)) {
            if (shown >= kVectorMaxAnchors) break;
            const bool edited = local && it->ref == d.node.shape;
            const VecNodePath& path = edited ? d.path : it->nodes;
            if (!edited && !it->visualBounds.intersects(inView)) continue;
            // the outline the nodes belong to, so that the path shows over a fill that hides it
            for (const VecSubpath& sub : path) {
                if (points >= kVectorMaxOutline) break;
                line.clear();
                for (const VecPoint& p : polyline_of(sub)) line.push_back(ink.at(p));
                points += line.size();
                ink.path(line, strong, 1.0f);
            }
            for (std::size_t si = 0; si < path.size(); ++si) {
                const VecSubpath& sub = path[si];
                for (std::size_t ni = 0; ni < sub.nodes.size() && shown < kVectorMaxAnchors; ++ni, ++shown) {
                    const VecNode& n = sub.nodes[ni];
                    const bool sel = picked.contains({it->ref, static_cast<int>(si), static_cast<int>(ni)});
                    const Vec2 at = ink.at(n.p);
                    const float reach = 20.0f * paint.scale();
                    if (at.x < -reach || at.x > size.x + reach || at.y < -reach || at.y > size.y + reach) continue;
                    if (sel) {
                        for (int which = 0; which < 2; ++which) {
                            if (!(which ? n.hasOut : n.hasIn)) continue;
                            const Vec2 h = ink.at(which ? n.out : n.in);
                            ink.line(at, h, dim);
                            ink.anchor(h, true, dim);
                        }
                    }
                    ink.anchor(at, vector_node_kind(n) != VecNodeKind::Corner, sel ? amber : strong);
                }
            }
        }
    }

    // the pen
    const VectorPen& pen = m.pen();
    if (pen.active && !pen.path.empty()) {
        VecSubpath sub = pen.path[0];
        // the rubber band to the pointer (a curve when the last node has a handle)
        if (hovered_ && !pen.dragging && !sub.nodes.empty() && scene.canvas.contains({pointer_.x, pointer_.y})) {
            VecNode next;
            next.p = {pointer_.x, pointer_.y};
            sub.nodes.push_back(next);
        }
        line.clear();
        for (const VecPoint& p : polyline_of(sub)) line.push_back(ink.at(p));
        ink.path(line, strong, 1.5f);
        const VecSubpath& placed = pen.path[0];
        for (std::size_t i = 0; i < placed.nodes.size(); ++i) {
            const VecNode& n = placed.nodes[i];
            const Vec2 at = ink.at(n.p);
            if (n.hasOut) {
                ink.line(at, ink.at(n.out), dim);
                ink.line(at, ink.at(n.in), dim);
                ink.anchor(ink.at(n.out), true, dim);
                ink.anchor(ink.at(n.in), true, dim);
            }
            ink.anchor(at, false, i == 0 && pen.continueShape.empty() ? amber : strong);
        }
    }

    // a shape being dragged out, a box that selects, a rotation
    if (d.kind == Drag::Kind::Create && d.moved) {
        const Vec2 a = ink.at(d.press), b = ink.at(d.current);
        if (view_.tool == VectorTool::Ellipse) {
            const Vec2 c{(a.x + b.x) / 2, (a.y + b.y) / 2}, r{std::abs(b.x - a.x) / 2, std::abs(b.y - a.y) / 2};
            line.clear();
            for (int i = 0; i <= 48; ++i) {
                const double t = i * kPiD / 24.0;
                line.push_back(
                    {c.x + r.x * static_cast<float>(std::cos(t)), c.y + r.y * static_cast<float>(std::sin(t))});
            }
            ink.path(line, strong);
        } else if (is_line(view_)) {
            ink.line(a, b, strong);
        } else {
            ink.path(std::array<Vec2, 5>{a, Vec2{b.x, a.y}, b, Vec2{a.x, b.y}, a}, strong);
        }
    }
    if ((d.kind == Drag::Kind::Marquee || d.kind == Drag::Kind::NodeMarquee) && d.moved) {
        const Vec2 a = ink.at(d.press), b = ink.at(d.current);
        const Rect r{std::min(a.x, b.x), std::min(a.y, b.y), std::abs(b.x - a.x), std::abs(b.y - a.y)};
        paint.px_box(r, paint.color(ColorRole::Selected, 0.15f));
        paint.px_border(r, amber);
    }
    if (d.kind == Drag::Kind::Rotate) {
        const Vec2 c = ink.at(d.anchor);
        ink.line(c, ink.at(d.current), dim);
        ink.circle(c, 4.0f, strong);
    }
    if (d.kind != Drag::Kind::None && d.snap != VectorSnapKind::None) {
        const Vec2 p = ink.at(d.snapAt);
        const float arm = 10.0f * paint.scale();
        ink.line({p.x - arm, p.y}, {p.x + arm, p.y}, strong);
        ink.line({p.x, p.y - arm}, {p.x, p.y + arm}, strong);
        if (d.snap == VectorSnapKind::Point) ink.circle(p, 6.0f, strong, 1.5f);
    }
}

// ------------------------------------------------------------------------------------------------------------ the pointer
void VectorPanel::press(CanvasPoint at, std::uint8_t modifiers, int presses) {
    if (!model_ || !host_) return;
    VectorModel& m = *model_;
    cancel_gesture(m);
    wantsCanvas_ = true;  // the keys follow: a press takes no keyboard in the editor's window unless it is asked for
    if (!host_->editable || !m.valid()) return;
    changed();
    Drag& d = *drag_;
    const VecPoint f{at.x, at.y};
    const double z = std::max(view_.canvas.zoomX, 1e-6);
    const double tol = kHit / z;
    const bool shift = (modifiers & toolui::mods::kShift) != 0;
    const bool twice = presses >= 2;
    const auto off = [&](VecPoint p) { return std::hypot(p.x - f.x, p.y - f.y) * z; };  // logical units
    d.press = d.current = f;
    d.shiftAtPress = shift;
    held_ = modifiers;
    d.revision = m.revision();
    d.live = m.scene().items.size() <= kVectorLiveItems && m.svg().size() <= kVectorLiveBytes;

    // Move, Scale and Rotate of the selection
    const auto take_selection = [&](Drag::Kind kind, const VecRect& box) {
        d.kind = kind;
        d.refs = m.selection();
        d.box = box;
        d.command = "vector.transform";
        d.items.clear();
        const VecScene& scene = m.scene();
        std::vector<int> open = m.selected_items();
        while (!open.empty()) {
            const int i = open.back();
            open.pop_back();
            if (!d.items.insert(i).second) continue;
            const VecItem& it = scene.items[static_cast<std::size_t>(i)];
            open.insert(open.end(), it.children.begin(), it.children.end());
        }
    };

    switch (view_.tool) {
        case VectorTool::Select: {
            // 1. the handles of the transform box
            VecRect box;
            if (!twice && m.selection_bounds(box, false)) {
                int hitX = 99, hitY = 99;
                bool rotate = false;
                for (int dy = -1; dy <= 1 && hitX == 99; ++dy)
                    for (int dx = -1; dx <= 1; ++dx) {
                        if (dx == 0 && dy == 0) continue;
                        const VecPoint s{box.center().x + dx * box.width() * 0.5,
                                         box.center().y + dy * box.height() * 0.5};
                        if (off(s) <= kBoxHandle + 3.0) {
                            hitX = dx;
                            hitY = dy;
                            break;
                        }
                    }
                if (hitX == 99) {
                    // just outside a corner: rotate
                    for (int dy = -1; dy <= 1; dy += 2)
                        for (int dx = -1; dx <= 1; dx += 2) {
                            const VecPoint s{box.center().x + dx * box.width() * 0.5,
                                             box.center().y + dy * box.height() * 0.5};
                            const double dist = off(s);
                            const bool outside = (f.x - s.x) * dx > 0 || (f.y - s.y) * dy > 0;
                            if (dist > kBoxHandle + 3.0 && dist <= kRotateReach && outside) rotate = true;
                        }
                }
                if (hitX != 99) {
                    take_selection(Drag::Kind::Scale, box);
                    d.dirX = hitX;
                    d.dirY = hitY;
                    d.anchor = {hitX < 0 ? box.x1 : (hitX > 0 ? box.x0 : box.center().x),
                                hitY < 0 ? box.y1 : (hitY > 0 ? box.y0 : box.center().y)};
                    return;
                }
                if (rotate) {
                    take_selection(Drag::Kind::Rotate, box);
                    d.anchor = box.center();
                    d.startAngle = std::atan2(f.y - d.anchor.y, f.x - d.anchor.x);
                    return;
                }
            }
            // 2. a shape
            const int hit = m.pick(f, tol);
            if (twice) {
                if (hit >= 0 && m.scene().items[static_cast<std::size_t>(hit)].isGroup)
                    m.enter_group(m.scene().items[static_cast<std::size_t>(hit)].ref);
                else if (hit < 0)
                    m.leave_group();
                return;
            }
            if (hit < 0) {
                d.kind = Drag::Kind::Marquee;
                return;
            }
            const std::string ref = m.scene().items[static_cast<std::size_t>(hit)].ref;
            if (shift) {
                m.toggle_selected(ref);
                if (!m.is_selected(ref)) return;
            } else if (!m.is_selected(ref)) {
                m.select({ref});
            }
            VecRect b;
            if (m.selection_bounds(b, false)) take_selection(Drag::Kind::Move, b);
            return;
        }
        case VectorTool::Node: {
            const std::vector<const VecItem*> shapes = node_shapes(m);
            // a handle of a selected node
            for (const VectorNodeRef& n : m.selected_nodes()) {
                const VecNodePath* path = m.nodes_of(n.shape);
                if (!path || n.subpath >= static_cast<int>(path->size()) ||
                    n.node >= static_cast<int>((*path)[static_cast<std::size_t>(n.subpath)].nodes.size()))
                    continue;
                const VecNode& vn =
                    (*path)[static_cast<std::size_t>(n.subpath)].nodes[static_cast<std::size_t>(n.node)];
                for (int which = 0; which < 2; ++which) {
                    if (!(which ? vn.hasOut : vn.hasIn)) continue;
                    const VecPoint hp = which ? vn.out : vn.in;
                    if (off(hp) > kHit) continue;
                    d.kind = Drag::Kind::HandleMove;
                    d.node = n;
                    d.handleOut = which == 1;
                    d.nodeStart = hp;
                    return;
                }
            }
            // an anchor
            for (const VecItem* it : shapes) {
                for (std::size_t si = 0; si < it->nodes.size(); ++si)
                    for (std::size_t ni = 0; ni < it->nodes[si].nodes.size(); ++ni) {
                        const VecNode& vn = it->nodes[si].nodes[ni];
                        if (off(vn.p) > kHit) continue;
                        const VectorNodeRef ref{it->ref, static_cast<int>(si), static_cast<int>(ni)};
                        if (twice) {  // corner <-> smooth
                            const char* to = vector_node_kind(vn) == VecNodeKind::Corner ? "smooth" : "corner";
                            host_->edited(m.node_ops(it->ref,
                                                     Json::array({Json::object({{"op", "convert"},
                                                                                {"subpath", static_cast<int>(si)},
                                                                                {"node", static_cast<int>(ni)},
                                                                                {"to", to}})}),
                                                     std::string_view(to) == "corner"
                                                         ? toolui::Text("editor.vector_model.say.stepMakeCorner"_k)
                                                         : toolui::Text("editor.vector_model.say.stepMakeSmooth"_k)));
                            return;
                        }
                        if (shift)
                            m.toggle_node(ref);
                        else if (!m.node_selected(ref))
                            m.select_nodes({ref});
                        if (!m.node_selected(ref)) return;
                        d.kind = Drag::Kind::NodeMove;
                        d.node = ref;
                        d.nodeStart = vn.p;
                        return;
                    }
            }
            // a segment: a double click adds a node there
            if (twice) {
                const VecItem* best = nullptr;
                VecNearest nearest;
                for (const VecItem* it : shapes) {
                    const VecNearest n = vector_nearest_on_path(it->nodes, f);
                    if (n.segment >= 0 && n.distance < nearest.distance) {
                        nearest = n;
                        best = it;
                    }
                }
                if (best && nearest.distance * z <= kHit * 1.5) {
                    host_->edited(
                        m.node_ops(best->ref,
                                   Json::array({Json::object({{"op", "insert"},
                                                              {"subpath", nearest.subpath},
                                                              {"segment", nearest.segment},
                                                              {"t", std::clamp(nearest.t, 1e-3, 1 - 1e-3)}})}),
                                   toolui::Text("editor.vector_model.say.stepAddNode"_k)));
                    m.select_nodes({});
                    return;
                }
            }
            // another shape, or nothing
            const int hit = m.pick(f, tol);
            if (hit < 0) {
                d.kind = Drag::Kind::NodeMarquee;
                return;
            }
            const std::string ref = m.scene().items[static_cast<std::size_t>(hit)].ref;
            if (shift)
                m.toggle_selected(ref);
            else if (!m.is_selected(ref))
                m.select({ref});
            m.select_nodes({});
            return;
        }
        case VectorTool::Pen: {
            if (m.pen().active && twice) {
                if (m.pen_can_finish())
                    host_->edited(m.pen_finish(false));
                else
                    m.pen_cancel();
                return;
            }
            if (!m.pen().active) {
                // continue the open path whose end is under the pointer
                for (const VecItem* it : node_shapes(m))
                    for (std::size_t si = 0; si < it->nodes.size(); ++si) {
                        const VecSubpath& sub = it->nodes[si];
                        if (sub.closed || sub.nodes.empty()) continue;
                        for (int atEnd = 1; atEnd >= 0; --atEnd) {
                            const VecNode& n = atEnd ? sub.nodes.back() : sub.nodes.front();
                            if (off(n.p) <= kHit && m.pen_continue(it->ref, static_cast<int>(si), atEnd == 1)) return;
                        }
                    }
            }
            VectorSnapKind kind = VectorSnapKind::None;
            const VecPoint p = m.snap_point(f, 8.0 / z, {}, &kind);
            if (m.pen_press(p, tol)) {
                host_->edited(m.pen_finish(true));
                return;
            }
            d.kind = Drag::Kind::Pen;
            d.snap = kind;
            d.snapAt = p;
            return;
        }
        default: {
            VectorSnapKind kind = VectorSnapKind::None;
            d.press = d.current = m.snap_point(f, 8.0 / z, {}, &kind);
            d.snap = kind;
            d.snapAt = d.press;
            d.kind = Drag::Kind::Create;
            return;
        }
    }
}

void VectorPanel::move(CanvasPoint at) {
    Drag& d = *drag_;
    if (!model_ || d.kind == Drag::Kind::None) return;
    VectorModel& m = *model_;
    const VecPoint f{at.x, at.y};
    const double z = std::max(view_.canvas.zoomX, 1e-6);
    const double snapTol = 8.0 / z;
    const bool shift = (held_ & toolui::mods::kShift) != 0, alt = (held_ & toolui::mods::kAlt) != 0;
    if (!d.moved) {
        if (std::hypot(f.x - d.press.x, f.y - d.press.y) * z < kStart) return;
        d.moved = true;
    } else if (f.x == d.current.x && f.y == d.current.y && held_ == movedWith_) {
        return;  // nothing to do again
    }
    movedWith_ = held_;
    const VecPoint raw = f;
    changed();
    const auto snapped = [&](VecPoint p, const std::vector<std::string>& exclude) {
        const VecPoint s = m.snap_point(p, snapTol, exclude, &d.snap);
        d.snapAt = s;
        return s;
    };
    const auto transform = [&](Json args, const Matrix& by) {
        d.matrix = by;
        args["elements"] = Json(d.refs);
        d.args = std::move(args);
        if (d.live) m.preview_edit(d.command, d.args);
    };
    const auto node_ops = [&](Json ops) {
        d.args = std::move(ops);
        if (d.live) {
            m.preview_node_ops(d.node.shape, d.args);
        } else if (const VecNodePath* from = m.nodes_of(d.node.shape)) {
            d.path = *from;
            if (!vector_nodes_apply(d.path, d.args).ok()) d.path = *from;
        }
    };
    switch (d.kind) {
        case Drag::Kind::Marquee:
        case Drag::Kind::NodeMarquee: break;
        case Drag::Kind::Create: {
            VecPoint p = snapped(f, {});
            const double dx = p.x - d.press.x, dy = p.y - d.press.y;
            if (shift && is_line(view_)) {
                const double angle = std::round(std::atan2(dy, dx) / (kPiD / 4)) * (kPiD / 4),
                             length = std::hypot(dx, dy);
                p = {d.press.x + std::cos(angle) * length, d.press.y + std::sin(angle) * length};
            } else if (shift) {
                const double side = std::max(std::abs(dx), std::abs(dy));
                p = {d.press.x + (dx < 0 ? -side : side), d.press.y + (dy < 0 ? -side : side)};
            }
            d.current = p;
            return;
        }
        case Drag::Kind::Pen: m.pen_drag(snapped(f, {})); break;
        case Drag::Kind::Move: {
            VecPoint delta{f.x - d.press.x, f.y - d.press.y};
            if (shift) {
                if (std::abs(delta.x) >= std::abs(delta.y))
                    delta.y = 0;
                else
                    delta.x = 0;
            }
            VecPoint by = m.snap_move(d.box, delta, snapTol, d.refs);
            if (shift) by = {delta.x == 0 ? 0 : by.x, delta.y == 0 ? 0 : by.y};
            d.snap = VectorSnapKind::None;
            transform(Json::object({{"translate", Json::array({by.x, by.y})}}), {1, 0, 0, 1, by.x, by.y});
            break;
        }
        case Drag::Kind::Scale: {
            const VecPoint p = snapped(f, d.refs);
            const VecRect b = d.box;
            const double hx = d.dirX < 0 ? b.x0 : b.x1, hy = d.dirY < 0 ? b.y0 : b.y1;  // the handle's own position
            double sx = 1, sy = 1;
            const VecPoint about = alt ? b.center() : d.anchor;
            if (d.dirX != 0 && std::abs(hx - about.x) > 1e-9) sx = (p.x - about.x) / (hx - about.x);
            if (d.dirY != 0 && std::abs(hy - about.y) > 1e-9) sy = (p.y - about.y) / (hy - about.y);
            if (shift && d.dirX != 0 && d.dirY != 0) sx = sy = std::abs(sx) > std::abs(sy) ? sx : sy;
            const auto nonzero = [](double v) { return std::abs(v) < 1e-3 ? (v < 0 ? -1e-3 : 1e-3) : v; };
            sx = nonzero(sx);
            sy = nonzero(sy);
            transform(Json::object({{"scale", Json::array({sx, sy})}, {"about", Json::array({about.x, about.y})}}),
                      {sx, 0, 0, sy, about.x * (1 - sx), about.y * (1 - sy)});
            break;
        }
        case Drag::Kind::Rotate: {
            double deg = (std::atan2(f.y - d.anchor.y, f.x - d.anchor.x) - d.startAngle) * 180.0 / kPiD;
            if (shift) deg = std::round(deg / 15.0) * 15.0;
            const double c = std::cos(deg * kPiD / 180.0), s = std::sin(deg * kPiD / 180.0);
            const VecPoint a = d.anchor;
            transform(Json::object({{"rotate", deg}, {"about", Json::array({a.x, a.y})}}),
                      {c, s, -s, c, a.x - c * a.x + s * a.y, a.y - s * a.x - c * a.y});
            break;
        }
        case Drag::Kind::NodeMove: {
            VecPoint target{d.nodeStart.x + (f.x - d.press.x), d.nodeStart.y + (f.y - d.press.y)};
            if (shift) {
                if (std::abs(target.x - d.nodeStart.x) >= std::abs(target.y - d.nodeStart.y))
                    target.y = d.nodeStart.y;
                else
                    target.x = d.nodeStart.x;
            }
            target = snapped(target, {d.node.shape});
            const VecPoint by{target.x - d.nodeStart.x, target.y - d.nodeStart.y};
            Json ops = Json::array();
            for (const VectorNodeRef& n : m.selected_nodes())
                if (n.shape == d.node.shape)
                    ops.push_back(Json::object(
                        {{"op", "move"}, {"subpath", n.subpath}, {"node", n.node}, {"by", Json::array({by.x, by.y})}}));
            node_ops(std::move(ops));
            break;
        }
        case Drag::Kind::HandleMove: {
            VecPoint target{d.nodeStart.x + (f.x - d.press.x), d.nodeStart.y + (f.y - d.press.y)};
            target = snapped(target, {d.node.shape});
            node_ops(Json::array({Json::object({{"op", "handle"},
                                                {"subpath", d.node.subpath},
                                                {"node", d.node.node},
                                                {"which", d.handleOut ? "out" : "in"},
                                                {"to", Json::array({target.x, target.y})},
                                                {"link", alt ? "none" : "auto"}})}));
            break;
        }
        case Drag::Kind::None: break;
    }
    d.current = raw;
}

void VectorPanel::release() {
    if (!model_ || !host_ || drag_->kind == Drag::Kind::None) return;
    VectorModel& m = *model_;
    Drag d = std::move(*drag_);
    *drag_ = Drag{};
    changed();
    const bool alt = (held_ & toolui::mods::kAlt) != 0;
    const VecRect box{std::min(d.press.x, d.current.x), std::min(d.press.y, d.current.y),
                      std::max(d.press.x, d.current.x), std::max(d.press.y, d.current.y)};
    switch (d.kind) {
        case Drag::Kind::Marquee: {
            if (!d.moved) {
                if (!d.shiftAtPress) m.clear_selection();
                return;
            }
            // dragging to the left also picks what the box only touches
            const bool touch = d.current.x < d.press.x;
            std::vector<std::string> refs = d.shiftAtPress ? m.selection() : std::vector<std::string>{};
            std::unordered_set<std::string> have(refs.begin(), refs.end());
            for (int i : m.marquee(box, touch)) {
                const std::string& r = m.scene().items[static_cast<std::size_t>(i)].ref;
                if (have.insert(r).second) refs.push_back(r);
            }
            m.select(refs);
            return;
        }
        case Drag::Kind::NodeMarquee: {
            if (!d.moved) {
                if (!d.shiftAtPress) m.select_nodes({});
                return;
            }
            std::vector<VectorNodeRef> sel = d.shiftAtPress ? m.selected_nodes() : std::vector<VectorNodeRef>{};
            std::set<std::tuple<std::string, int, int>> have;
            for (const VectorNodeRef& n : sel) have.emplace(n.shape, n.subpath, n.node);
            for (const VecItem* it : node_shapes(m))
                for (std::size_t si = 0; si < it->nodes.size(); ++si)
                    for (std::size_t ni = 0; ni < it->nodes[si].nodes.size(); ++ni) {
                        if (!box.contains(it->nodes[si].nodes[ni].p)) continue;
                        const VectorNodeRef r{it->ref, static_cast<int>(si), static_cast<int>(ni)};
                        if (have.emplace(r.shape, r.subpath, r.node).second) sel.push_back(r);
                    }
            m.select_nodes(sel);
            return;
        }
        case Drag::Kind::Create: {
            if (!d.moved) return;
            VecPoint a = d.press, b = d.current;
            if (alt && !is_line(view_)) a = {2 * d.press.x - b.x, 2 * d.press.y - b.y};
            VectorEditOutcome out;
            if (view_.tool == VectorTool::Rectangle)
                out = m.add_rect(a, b);
            else if (view_.tool == VectorTool::Ellipse)
                out = m.add_ellipse(a, b);
            else if (view_.tool == VectorTool::Line)
                out = m.add_line(a, b);
            else
                out = m.add_shape(view_.shapeKind, a, b, Json::object());
            host_->edited(out);
            return;
        }
        case Drag::Kind::Pen: m.pen_release(); return;
        case Drag::Kind::Move:
        case Drag::Kind::Scale:
        case Drag::Kind::Rotate: {
            const toolui::Text label = d.kind == Drag::Kind::Move ? toolui::Text("editor.vector_model.say.stepMove"_k)
                                       : d.kind == Drag::Kind::Scale
                                           ? toolui::Text("editor.vector_model.say.stepScale"_k)
                                           : toolui::Text("editor.vector_model.say.stepRotate"_k);
            if (d.moved && d.live && m.previewing())
                host_->edited(m.commit_preview(label));
            else if (d.moved && !d.live && d.args.is_object())
                host_->edited(m.edit(label, d.command, d.args));
            else
                m.cancel_preview();
            // a click on a shape that is one of several selected keeps it alone
            if (!d.moved && d.kind == Drag::Kind::Move && !d.shiftAtPress && m.selection().size() > 1) {
                const int hit = m.pick(d.press, kHit / std::max(view_.canvas.zoomX, 1e-6));
                if (hit >= 0) m.select({m.scene().items[static_cast<std::size_t>(hit)].ref});
            }
            return;
        }
        case Drag::Kind::NodeMove:
        case Drag::Kind::HandleMove: {
            const toolui::Text label = d.kind == Drag::Kind::NodeMove
                                           ? toolui::Text("editor.vector_model.say.stepMoveNodes"_k)
                                           : toolui::Text("editor.vector_model.say.stepMoveHandle"_k);
            if (d.moved && d.live && m.previewing())
                host_->edited(m.commit_preview(label));
            else if (d.moved && !d.live && d.args.is_array())
                host_->edited(m.node_ops(d.node.shape, d.args, label));
            else
                m.cancel_preview();
            return;
        }
        case Drag::Kind::None: return;
    }
}

// ----------------------------------------------------------------------------------------------------------- the keyboard
bool VectorPanel::key(const toolui::FieldInput& in) {
    if (!model_ || !host_ || in.kind != toolui::FieldInput::Kind::Key) return false;
    VectorModel& m = *model_;
    const std::uint8_t mods = in.modifiers;
    const bool shift = (mods & toolui::mods::kShift) != 0, alt = (mods & toolui::mods::kAlt) != 0;
    const bool mod = (mods & (toolui::mods::kCtrl | toolui::mods::kSuper)) != 0;
    const bool editable = host_->editable && m.valid();
    if (drag_busy()) {
        if (in.key != UiKey::Escape) return true;  // nothing else changes the drawing under a gesture
        cancel_gesture(m);
        return true;
    }
    if (editable && m.pen().active) {
        if (in.key == UiKey::Enter) {
            if (m.pen_can_finish())
                host_->edited(m.pen_finish(false));
            else
                m.pen_cancel();
        } else if (in.key == UiKey::Escape) {
            m.pen_cancel();
        } else {
            return false;
        }
        changed();
        return true;
    }
    if (in.key == UiKey::Escape) {
        if (!m.selected_nodes().empty())
            m.select_nodes({});
        else if (!m.selection().empty())
            m.clear_selection();
        else if (!m.context().empty())
            m.leave_group();
        else
            return false;
        changed();
        return true;
    }
    if (mod && !alt && in.key == UiKey::A) {
        if (editable) m.select_all();
        changed();
        return true;
    }
    if (mod && !alt && (in.key == UiKey::D || in.key == UiKey::G)) {
        if (editable && !in.repeat && !m.selection().empty())
            host_->edited(in.key == UiKey::D ? m.duplicate_selection(10, 10)
                          : shift            ? m.ungroup_selection()
                                             : m.group_selection());
        changed();
        return true;
    }
    const bool onNodes = view_.tool == VectorTool::Node && !m.selected_nodes().empty();
    if (!mod && (in.key == UiKey::Delete || in.key == UiKey::Backspace)) {
        if (editable && onNodes)
            delete_nodes(m);
        else if (editable && !m.selection().empty())
            host_->edited(m.delete_selection());
        changed();
        return true;
    }
    // arrows nudge what is selected by 1 drawing unit, 10 with Shift
    const double step = shift ? 10.0 : 1.0;
    const double dx = in.key == UiKey::Left ? -step : in.key == UiKey::Right ? step : 0.0;
    const double dy = in.key == UiKey::Up ? -step : in.key == UiKey::Down ? step : 0.0;
    if ((dx != 0 || dy != 0) && !mod && !alt && (onNodes || !m.selection().empty())) {
        if (!editable) return true;
        if (onNodes) {
            const std::string shape = m.selected_nodes()[0].shape;
            Json ops = Json::array();
            for (const VectorNodeRef& n : m.selected_nodes())
                if (n.shape == shape)
                    ops.push_back(Json::object(
                        {{"op", "move"}, {"subpath", n.subpath}, {"node", n.node}, {"by", Json::array({dx, dy})}}));
            host_->edited(m.node_ops(shape, ops, toolui::Text("editor.vector_model.say.stepNudgeNodes"_k)));
        } else {
            host_->edited(m.move_selection(dx, dy));
        }
        changed();
        return true;
    }
    return false;
}

// The nodes of one shape per edit, the highest index first so that the others keep their place.
void VectorPanel::delete_nodes(VectorModel& m) {
    std::vector<VectorNodeRef> sel = m.selected_nodes();
    if (sel.empty() || !host_) return;
    const std::string shape = sel[0].shape;
    std::sort(sel.begin(), sel.end(), [](const VectorNodeRef& a, const VectorNodeRef& b) {
        return a.subpath != b.subpath ? a.subpath > b.subpath : a.node > b.node;
    });
    Json ops = Json::array();
    for (const VectorNodeRef& n : sel)
        if (n.shape == shape) ops.push_back(Json::object({{"op", "delete"}, {"subpath", n.subpath}, {"node", n.node}}));
    host_->edited(m.node_ops(shape, ops, toolui::Text("editor.vector_model.say.stepDeleteNodes"_k)));
    m.select_nodes({});
}

}  // namespace fa::editor
