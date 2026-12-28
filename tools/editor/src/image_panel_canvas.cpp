// The canvas of the Image panel: what it draws (the composited picture through ImagePicture, the checker, the grid, the
// selection, the transform's handles, what a gesture is drawing) and the pointer and keys of every tool. Every edit goes
// through ImageModel, which calls the image.* commands. Positions are logical units from the canvas's corner; what is
// drawn is in pixels of the screen.
#include <algorithm>
#include <cmath>
#include <numbers>

#include "fa/tooling/image_doc.h"
#include "image_panel.h"

namespace fa::editor {

using toolui::operator""_k;
using toolui::Canvas;
using toolui::CanvasOp;

using toolui::Ui;

namespace {

constexpr float kMinZoom = 0.02f, kMaxZoom = 64.0f;
constexpr float kGridZoom = 8.0f;  // the pixel grid shows from 800%
constexpr float kWheelZoom = 1.15f, kWheelPan = 40.0f, kPreciseZoom = 0.0025f;
constexpr float kHandle = 4.0f, kHandleReach = 7.0f, kCloseReach = 8.0f;
constexpr std::size_t kTintSlice = 1024 * 1024;
constexpr std::size_t kAntsMost = 3000;  // edges that still crawl
// Marks over a picture, which may be of any colour: black and white, not colours of the theme.
const Color kDark{0, 0, 0, 1}, kLight{1, 1, 1, 1};
const Color kLamp{1.0f, 0.9f, 0.47f, 0.9f};

const std::vector<std::string>& terrain_pattern() {
    static const std::vector<std::string> pattern = {
        "............", ".#####..##..", ".######.##..", ".#####..##..",
        ".##.##..###.", ".#####......", "..###..#.#..", "............",
    };
    return pattern;
}

Color faded(Color c, float alpha) {
    c.a = alpha;
    return c;
}

// The rotation of the transform; positive degrees turn clockwise on the screen (y points down).
struct Rot {
    double c, s;
    explicit Rot(double degrees)
        : c(std::cos(degrees * std::numbers::pi / 180.0)), s(std::sin(degrees * std::numbers::pi / 180.0)) {}
    std::pair<double, double> apply(double x, double y) const { return {c * x - s * y, s * x + c * y}; }
    std::pair<double, double> inverse(double x, double y) const { return {c * x + s * y, -s * x + c * y}; }
};

// Where a point of the transform's box (from its centre, in the box's own pixels) lands in the picture.
std::pair<float, float> transformed(const ImageModel::TransformState& t, double ox, double oy) {
    const Rot r(t.rotate);
    const auto p = r.apply((t.flipH ? -t.scaleX : t.scaleX) * ox, (t.flipV ? -t.scaleY : t.scaleY) * oy);
    return {static_cast<float>(t.pivotX + t.dx + p.first), static_cast<float>(t.pivotY + t.dy + p.second)};
}

SelectOp op_of(std::uint8_t modifiers, SelectOp chosen) {
    const bool shift = (modifiers & toolui::mods::kShift) != 0, alt = (modifiers & toolui::mods::kAlt) != 0;
    if (shift && alt) return SelectOp::Intersect;
    if (shift) return SelectOp::Add;
    if (alt) return SelectOp::Subtract;
    return chosen;
}

bool paints(ImageTool t) { return t == ImageTool::Brush || t == ImageTool::Eraser || t == ImageTool::Fill; }

// The ops of a canvas in the order they are painted.
struct Pen {
    Canvas& out;
    void box(Rect r, Color c) { out.ops.push_back({CanvasOp::Kind::Box, c, 0.0f, 1.0f, {Vec2{r.x, r.y}, {r.w, r.h}}}); }
    void border(Rect r, Color c, float width, float radius = 0.0f) {
        out.ops.push_back({CanvasOp::Kind::Border, c, radius, width, {Vec2{r.x, r.y}, {r.w, r.h}}});
    }
    void line(Vec2 a, Vec2 b, Color c, float width) {
        out.ops.push_back({CanvasOp::Kind::Line, c, 0.0f, width, {a, b}});
    }
    void circle(Vec2 centre, float r, Color c, float width) {
        border({centre.x - r, centre.y - r, 2 * r, 2 * r}, c, width, r);
    }
    void dot(Vec2 centre, float r, Color c) { out.ops.push_back({CanvasOp::Kind::Dot, c, r, 1.0f, {centre}}); }
    void path(const std::vector<Vec2>& points, Color c, float width) {
        if (points.size() < 2) return;
        CanvasOp op{CanvasOp::Kind::Path, c, 0.0f, width, {}};
        op.run = static_cast<std::uint32_t>(out.points.size());
        op.count = static_cast<std::uint32_t>(points.size());
        out.points.insert(out.points.end(), points.begin(), points.end());
        out.ops.push_back(op);
    }
};

}  // namespace

// ---------------------------------------------------------------------------------------------------------- the view --
void ImagePanel::fit(const ImageModel& model, float width, float height) {
    if (width < 8 || height < 8 || model.width() <= 0 || model.height() <= 0) return;
    const float repeat = view_.tiled ? 3.0f : 1.0f;  // the tiled preview shows the picture three times across
    const float iw = static_cast<float>(model.width()) * repeat, ih = static_cast<float>(model.height()) * repeat;
    float z = std::min((width - 24.0f) / iw, (height - 24.0f) / ih);
    if (z >= 1.0f) z = std::floor(z);  // whole pixels when enlarging: pixel art stays crisp
    view_.zoom = std::clamp(z, kMinZoom, kMaxZoom);
    view_.panX =
        (width - iw * view_.zoom) * 0.5f + (repeat - 1.0f) * 0.5f * static_cast<float>(model.width()) * view_.zoom;
    view_.panY =
        (height - ih * view_.zoom) * 0.5f + (repeat - 1.0f) * 0.5f * static_cast<float>(model.height()) * view_.zoom;
}

void ImagePanel::zoom_at(float factor, float x, float y) {
    if (!std::isfinite(factor) || factor <= 0) return;
    const float before = std::max(view_.zoom, 1e-6f);
    const float after = std::clamp(before * factor, kMinZoom, kMaxZoom);
    view_.panX = x - (x - view_.panX) / before * after;
    view_.panY = y - (y - view_.panY) / before * after;
    view_.zoom = after;
}

std::optional<std::pair<float, float>> ImagePanel::image_at(float x, float y) const {
    const float z = std::max(view_.zoom, 1e-6f);
    const float ix = (x - view_.panX) / z, iy = (y - view_.panY) / z;
    if (!std::isfinite(ix) || !std::isfinite(iy)) return std::nullopt;
    // Held to a range an int keeps: a gesture far outside the picture stays a number.
    return std::pair<float, float>{std::clamp(ix, -1e6f, 1e6f), std::clamp(iy, -1e6f, 1e6f)};
}

Vec2 ImagePanel::image_to_window(const Ui& ui, float x, float y) const {
    const Rect r = ui.last_rect(canvasId_);
    const float scale = std::max(ui.scale(), 0.01f);
    return {r.x / scale + view_.panX + x * view_.zoom, r.y / scale + view_.panY + y * view_.zoom};
}

std::optional<Color> ImagePanel::sample(const Ui& ui, const ImageModel& model, Vec2 windowPixel) const {
    if (canvasId_.empty() || !model.is_open() || !model.valid()) return std::nullopt;
    const Rect r = ui.last_rect(canvasId_);
    if (windowPixel.x < r.x || windowPixel.y < r.y || windowPixel.x >= r.x + r.w || windowPixel.y >= r.y + r.h)
        return std::nullopt;
    const float scale = std::max(ui.scale(), 0.01f);
    const auto at = image_at((windowPixel.x - r.x) / scale, (windowPixel.y - r.y) / scale);
    if (!at) return std::nullopt;
    int x = static_cast<int>(std::floor(at->first)), y = static_cast<int>(std::floor(at->second));
    const int w = model.width(), h = model.height();
    if (view_.tiled && x >= -w && x < 2 * w && y >= -h && y < 2 * h) {
        x = (x + w) % w;
        y = (y + h) % h;
    }
    if (x < 0 || y < 0 || x >= w || y >= h) return std::nullopt;
    return model.pick_color(x, y);
}

bool ImagePanel::previews_pending() const {
    return feed_.composing() || feed_.picture().pending() || thumbs_.busy() || overlaysPending_ || light_.busy() ||
           terrain_.valid();
}

// ------------------------------------------------------------------------------------------------------------ gesture --
void ImagePanel::cancel_gesture(ImageModel& model) {
    if (drag_ == Drag::Stroke || drag_ == Drag::Move) model.cancel_stroke();
    if ((drag_ == Drag::TransformMove || drag_ == Drag::TransformScale || drag_ == Drag::TransformRotate) &&
        model.transforming()) {
        const ImageModel::TransformState t = model.transform();
        model.set_transform(tfStartScaleX_, tfStartScaleY_, tfStartRotate_, t.flipH, t.flipV, tfStartDx_, tfStartDy_);
    }
    if (drag_ == Drag::Lasso) points_.clear();
    drag_ = Drag::None;
}

void ImagePanel::press(const ImageHost& host, const toolui::FieldInput& in) {
    ImageModel& m = *host.model;
    if (drag_ != Drag::None) return;
    if (in.secondary && !paints(view_.tool)) return;
    view_.playing = false;  // the preview of the timeline stops when you start to draw
    if (!host.editable) return;
    const auto at = image_at(in.at.x, in.at.y);
    if (!at) return;
    const float fx = at->first, fy = at->second;
    const int px = static_cast<int>(std::floor(fx)), py = static_cast<int>(std::floor(fy));
    const bool inside = px >= 0 && py >= 0 && px < m.width() && py < m.height();
    const bool alt = (in.modifiers & toolui::mods::kAlt) != 0;
    ImageBrushSettings brush = view_.brush;
    if (in.secondary) {  // the secondary button paints with the secondary colour
        brush.color = view_.secondaryColor;
        brush.paletteIndex = view_.secondaryIndex;
    }
    secondaryDrag_ = in.secondary;
    pressX_ = lastX_ = fx;
    pressY_ = lastY_ = fy;
    const auto pick = [&] {
        if (!inside) return;
        if (const std::optional<Color> c = m.pick_color(px, py)) {
            view_.brush.color = *c;
            view_.brush.color.a = std::max(view_.brush.color.a, 0.0f);
        }
        const int index = m.pick_index(px, py);
        if (index >= 0) view_.brush.paletteIndex = index;
    };
    switch (view_.tool) {
        case ImageTool::Brush:
        case ImageTool::Eraser:
            if (alt)
                pick();
            else if (m.begin_stroke(view_.tool == ImageTool::Eraser, brush, fx, fy))
                drag_ = Drag::Stroke;
            break;
        case ImageTool::Fill:
            if (alt)
                pick();
            else if (inside && host.edited)
                host.edited(m.fill_at(px, py, brush, view_.wand.tolerance));
            break;
        case ImageTool::Picker: pick(); break;
        case ImageTool::SelectRect:
            drag_ = Drag::Rect;
            dragOp_ = op_of(in.modifiers, view_.selectOp);
            break;
        case ImageTool::SelectEllipse:
            drag_ = Drag::Ellipse;
            dragOp_ = op_of(in.modifiers, view_.selectOp);
            break;
        case ImageTool::SelectLasso:
            drag_ = Drag::Lasso;
            dragOp_ = op_of(in.modifiers, view_.selectOp);
            points_.clear();
            points_.emplace_back(fx, fy);
            break;
        case ImageTool::SelectPolygon: {
            bool closeNear = false;
            if (polygonOpen_ && points_.size() >= 3) {
                const float dx = in.at.x - (view_.panX + points_.front().first * view_.zoom),
                            dy = in.at.y - (view_.panY + points_.front().second * view_.zoom);
                closeNear = std::hypot(dx, dy) < kCloseReach;
            }
            if (closeNear || (polygonOpen_ && points_.size() >= 3 && in.presses >= 2)) {
                std::vector<std::pair<double, double>> points(points_.begin(), points_.end());
                if (host.edited) host.edited(m.select_polygon(points, op_of(in.modifiers, view_.selectOp)));
                points_.clear();
                polygonOpen_ = false;
            } else {
                points_.emplace_back(fx, fy);
                polygonOpen_ = true;
            }
            break;
        }
        case ImageTool::Wand:
            if (inside && host.edited)
                host.edited(m.select_wand(px, py, view_.wand, op_of(in.modifiers, view_.selectOp)));
            break;
        case ImageTool::Move:
            if (m.begin_move()) {
                drag_ = Drag::Move;
                movedX_ = movedY_ = 0;
            }
            break;
        case ImageTool::Transform: {
            if (!m.transforming() && !m.begin_transform()) break;
            const ImageModel::TransformState t = m.transform();
            tfStartScaleX_ = t.scaleX;
            tfStartScaleY_ = t.scaleY;
            tfStartRotate_ = static_cast<float>(t.rotate);
            tfStartDx_ = t.dx;
            tfStartDy_ = t.dy;
            const double cx = t.pivotX + t.dx, cy = t.pivotY + t.dy;
            tfStartAngle_ = static_cast<float>(std::atan2(fy - cy, fx - cx) * 180.0 / std::numbers::pi);
            const double hw = t.boxW / 2.0, hh = t.boxH / 2.0;
            // a handle first, then the inside of the box (move), then anywhere else (rotate)
            for (int dy = -1; dy <= 1 && drag_ == Drag::None; ++dy)
                for (int dx = -1; dx <= 1; ++dx) {
                    if (dx == 0 && dy == 0) continue;
                    const auto p = transformed(t, dx * hw, dy * hh);
                    const float sx = view_.panX + p.first * view_.zoom, sy = view_.panY + p.second * view_.zoom;
                    if (std::abs(sx - in.at.x) <= kHandleReach && std::abs(sy - in.at.y) <= kHandleReach) {
                        drag_ = Drag::TransformScale;
                        tfDirX_ = dx;
                        tfDirY_ = dy;
                        break;
                    }
                }
            if (drag_ == Drag::None) {
                const auto local = Rot(t.rotate).inverse(fx - cx, fy - cy);
                const double sx = std::max(0.01, t.scaleX), sy = std::max(0.01, t.scaleY);
                drag_ = std::abs(local.first) <= hw * sx && std::abs(local.second) <= hh * sy ? Drag::TransformMove
                                                                                              : Drag::TransformRotate;
            }
            break;
        }
    }
}

void ImagePanel::move(const ImageHost& host, float fx, float fy, std::uint8_t modifiers) {
    ImageModel& m = *host.model;
    const bool shift = (modifiers & toolui::mods::kShift) != 0;
    const bool moved = fx != lastX_ || fy != lastY_;
    lastX_ = fx;
    lastY_ = fy;
    if (drag_ == Drag::Rect || drag_ == Drag::Ellipse || drag_ == Drag::Lasso)
        dragOp_ = op_of(modifiers, view_.selectOp);
    if (!moved) return;
    switch (drag_) {
        case Drag::Stroke: m.stroke_to(fx, fy); break;
        case Drag::Move: {
            const int dx = static_cast<int>(std::lround(fx - pressX_)),
                      dy = static_cast<int>(std::lround(fy - pressY_));
            m.move_by(dx - movedX_, dy - movedY_);
            movedX_ = dx;
            movedY_ = dy;
            break;
        }
        case Drag::Lasso:
            if (points_.empty() ||
                std::hypot(fx - points_.back().first, fy - points_.back().second) * view_.zoom >= 3.0f)
                points_.emplace_back(fx, fy);
            break;
        case Drag::TransformMove: {
            const ImageModel::TransformState t = m.transform();
            m.set_transform(t.scaleX, t.scaleY, t.rotate, t.flipH, t.flipV,
                            tfStartDx_ + static_cast<int>(std::lround(fx - pressX_)),
                            tfStartDy_ + static_cast<int>(std::lround(fy - pressY_)));
            break;
        }
        case Drag::TransformScale: {
            const ImageModel::TransformState t = m.transform();
            const auto local = Rot(t.rotate).inverse(fx - (t.pivotX + t.dx), fy - (t.pivotY + t.dy));
            double sx = tfDirX_ != 0 ? std::max(0.01, std::abs(local.first) / std::max(1.0, t.boxW / 2.0)) : t.scaleX;
            double sy = tfDirY_ != 0 ? std::max(0.01, std::abs(local.second) / std::max(1.0, t.boxH / 2.0)) : t.scaleY;
            if (tfDirX_ != 0 && tfDirY_ != 0 && shift) sx = sy = std::max(sx, sy);
            m.set_transform(std::min(sx, 64.0), std::min(sy, 64.0), t.rotate, t.flipH, t.flipV, t.dx, t.dy);
            break;
        }
        case Drag::TransformRotate: {
            const ImageModel::TransformState t = m.transform();
            const double angle = std::atan2(fy - (t.pivotY + t.dy), fx - (t.pivotX + t.dx)) * 180.0 / std::numbers::pi;
            double rotate = tfStartRotate_ + (angle - tfStartAngle_);
            if (shift) rotate = std::round(rotate / 15.0) * 15.0;
            m.set_transform(t.scaleX, t.scaleY, rotate, t.flipH, t.flipV, t.dx, t.dy);
            break;
        }
        default: break;
    }
}

void ImagePanel::release(const ImageHost& host, float fx, float fy, std::uint8_t modifiers) {
    ImageModel& m = *host.model;
    move(host, fx, fy, modifiers);
    const Drag d = drag_;
    drag_ = Drag::None;
    ImageEditOutcome out;
    switch (d) {
        case Drag::Stroke: out = m.end_stroke(); break;
        case Drag::Move: out = m.end_move(); break;
        case Drag::Rect:
        case Drag::Ellipse: {
            const int x0 = static_cast<int>(std::lround(pressX_)), y0 = static_cast<int>(std::lround(pressY_));
            const int x1 = static_cast<int>(std::lround(fx)), y1 = static_cast<int>(std::lround(fy));
            const int x = std::min(x0, x1), y = std::min(y0, y1), w = std::abs(x1 - x0), h = std::abs(y1 - y0);
            if (w == 0 || h == 0) {
                if (dragOp_ != SelectOp::Replace || !m.has_selection()) return;
                out = m.deselect();
            } else if (d == Drag::Rect) {
                out = m.select_rect(x, y, w, h, dragOp_);
            } else {
                out = m.select_ellipse(x, y, w, h, dragOp_);
            }
            break;
        }
        case Drag::Lasso: {
            const std::vector<std::pair<double, double>> points(points_.begin(), points_.end());
            points_.clear();
            if (points.size() >= 3)
                out = m.select_polygon(points, dragOp_);
            else if (dragOp_ == SelectOp::Replace && m.has_selection())
                out = m.deselect();
            else
                return;
            break;
        }
        default: return;  // the transform keeps what it has in the model until Apply
    }
    if (host.edited) host.edited(out);
}

void ImagePanel::key(const ImageHost& host, const toolui::FieldInput& in) {
    ImageModel& m = *host.model;
    if (in.kind != toolui::FieldInput::Kind::Key || !host.editable || drag_ != Drag::None) return;
    if (in.key == toolui::UiKey::Escape) {
        if (polygonOpen_) {
            points_.clear();
            polygonOpen_ = false;
        } else if (m.transforming()) {
            m.cancel_transform();
        }
    } else if (in.key == toolui::UiKey::Enter) {
        if (polygonOpen_ && points_.size() >= 3) {
            const std::vector<std::pair<double, double>> points(points_.begin(), points_.end());
            if (host.edited) host.edited(m.select_polygon(points, op_of(in.modifiers, view_.selectOp)));
            points_.clear();
            polygonOpen_ = false;
        } else if (m.transforming() && host.edited) {
            host.edited(m.apply_transform());
        }
    }
}

void ImagePanel::canvas_input(const ImageHost& host, const toolui::Response& r) {
    ImageModel& m = *host.model;
    const bool over = r.hovered || r.pressed || r.dragging;
    if (over) {
        pointerX_ = r.pointer.x;
        pointerY_ = r.pointer.y;
    }
    // ---- the view
    if (r.wheel.x != 0.0f || r.wheel.y != 0.0f) {
        const bool mod = (r.wheelModifiers & (toolui::mods::kCtrl | toolui::mods::kSuper)) != 0;
        if (r.wheel.y != 0.0f && (mod || !r.preciseWheel)) {
            zoom_at(std::pow(r.preciseWheel ? std::exp(kPreciseZoom) : kWheelZoom, -r.wheel.y), pointerX_, pointerY_);
            view_.panX -= r.wheel.x * (r.preciseWheel ? 1.0f : kWheelPan);
        } else {
            const float step = r.preciseWheel ? 1.0f : kWheelPan;
            view_.panX -= r.wheel.x * step;
            view_.panY -= r.wheel.y * step;
        }
    }
    if (r.pinch != 1.0f) zoom_at(r.pinch, pointerX_, pointerY_);
    if (r.panDrag && (r.dragging || r.dragStarted || r.dragEnded)) {
        view_.panX += r.dragDelta.x;
        view_.panY += r.dragDelta.y;
    }
    const auto pointer = image_at(pointerX_, pointerY_);
    mouseX_ = mouseY_ = -1;
    if (over && pointer && pointer->first >= 0 && pointer->second >= 0 &&
        pointer->first < static_cast<float>(m.width()) && pointer->second < static_cast<float>(m.height())) {
        mouseX_ = std::floor(pointer->first);
        mouseY_ = std::floor(pointer->second);
    }
    // ---- a gesture that was given up
    if (drag_ != Drag::None && (r.dragCancelled || (!host.editable))) cancel_gesture(m);
    // ---- keys and presses
    for (const toolui::FieldInput& in : r.input) {
        if (in.kind == toolui::FieldInput::Kind::Key)
            key(host, in);
        else if (in.kind == toolui::FieldInput::Kind::Press && !r.panDrag && !r.dragCancelled)
            press(host, in);
    }
    // ---- the gesture follows the pointer and ends with the button
    if (drag_ != Drag::None && pointer) {
        const std::uint8_t mods = r.dragging || r.dragEnded ? r.held : r.modifiers;
        if (!r.pressed)
            release(host, pointer->first, pointer->second, mods);
        else if (r.dragging || r.dragStarted)
            move(host, pointer->first, pointer->second, mods);
    }
}

// ------------------------------------------------------------------------------------------------------------ overlays --
bool ImagePanel::upload_overlays(const ImageHost& host) {
    ImageModel& m = *host.model;
    bool more = false;
    tintPicture_.collect();
    terrainPicture_.collect();
    litPicture_.collect();
    // The selection as a tint, made a slice a frame.
    const bool tint = m.has_selection() && (view_.tint || m.selection_edges_truncated());
    if (!tint) {
        if (tintPicture_.width() > 0) tintPicture_.clear();
        tintImage_ = Image{};
        tintRevision_ = 0;
    } else {
        const ImageSelection& sel = m.selection();
        if (tintRevision_ != m.selection_revision() || tintImage_.width != sel.w || tintImage_.height != sel.h) {
            tintRevision_ = m.selection_revision();
            tintImage_.width = sel.w;
            tintImage_.height = sel.h;
            tintImage_.rgba.resize(static_cast<std::size_t>(sel.w) * static_cast<std::size_t>(sel.h) * 4);
            tintPicture_.resize(sel.w, sel.h);
            tintRow_ = 0;
        }
        if (tintRow_ < sel.h && sel.w > 0) {
            const int rows = std::max(1, static_cast<int>(kTintSlice / static_cast<std::size_t>(sel.w)));
            const int end = std::min(sel.h, tintRow_ + rows);
            const std::size_t w = static_cast<std::size_t>(sel.w);
            for (std::size_t i = static_cast<std::size_t>(tintRow_) * w; i < static_cast<std::size_t>(end) * w; ++i) {
                tintImage_.rgba[i * 4 + 0] = 70;
                tintImage_.rgba[i * 4 + 1] = 140;
                tintImage_.rgba[i * 4 + 2] = 255;
                tintImage_.rgba[i * 4 + 3] = static_cast<std::uint8_t>(sel.v[i] * 90 / 255);
            }
            tintPicture_.mark({0, tintRow_, sel.w, end - tintRow_});
            tintRow_ = end;
            more = tintRow_ < sel.h;
        }
        if (tintPicture_.pending()) {
            tintPicture_.upload(tintImage_, ImageFeed::kUploadPixels);
            more = more || tintPicture_.pending();
        }
    }
    // A tileset document: a small map painted with its terrain, made of the shown picture on a thread of its own.
    if (!m.tileset_layer() || !view_.terrainOpen) {
        if (terrainPicture_.width() > 0) terrainPicture_.clear();
        terrain_.cancel();
        terrainRevision_ = 0;
        terrainW_ = terrainH_ = 0;
    } else {
        if (terrain_.ready()) show_terrain(terrain_.take());
        if (!terrain_.valid() && terrainRevision_ != m.revision() && drag_ == Drag::None &&
            !m.shown_picture().empty()) {
            terrainRevision_ = m.revision();
            auto task = m.terrain_task(terrain_pattern(), m.shown_picture());
            auto work = [task = std::move(task)](const std::atomic<bool>&) {
                TerrainSheet sheet;
                Image map = task ? task() : Image{};
                sheet.width = map.width;
                sheet.height = map.height;
                const int longest = std::max(map.width, map.height);
                if (longest > kTerrainMaxSide) {
                    const double f = static_cast<double>(kTerrainMaxSide) / longest;
                    map = resize_image(map, std::max(1, static_cast<int>(map.width * f)),
                                       std::max(1, static_cast<int>(map.height * f)));
                }
                sheet.picture = std::move(map);
                return sheet;
            };
            if (threaded_) {
                terrain_.start("image terrain", std::move(work));
            } else {
                const std::atomic<bool> never{false};
                show_terrain(work(never));
            }
        }
    }
    // The picture lit by a layer used as its normal map.
    if (!view_.lit || m.width() <= 0 || m.height() <= 0) {
        if (litPicture_.width() > 0) litPicture_.clear();
        light_.clear();
        litRevision_ = 0;
        view_.litWhy.clear();
        return more;
    }
    const float w = static_cast<float>(m.width()), h = static_cast<float>(m.height());
    if (view_.litOrbit) {
        // 30 steps a second at most: the lamp stays put between steps.
        const double a = std::floor(antsAt_ * 30.0) / 30.0 * 0.8;
        const float radius = std::max(w, h) * 0.45f;
        view_.litX = w * 0.5f + radius * static_cast<float>(std::cos(a));
        view_.litY = h * 0.5f + radius * static_cast<float>(std::sin(a));
    } else if (mouseX_ >= 0 && mouseY_ >= 0) {
        view_.litX = mouseX_;
        view_.litY = mouseY_;
    } else if (view_.litX < 0 || view_.litY < 0) {
        view_.litX = w * 0.5f;
        view_.litY = h * 0.5f;
    }
    NormalLight light;
    light.point = true;
    light.x = static_cast<double>(view_.litX);
    light.y = static_cast<double>(view_.litY);
    light.height = static_cast<double>(view_.litHeight);
    light.intensity = static_cast<double>(view_.litIntensity);
    light.flipGreen = view_.litFlipGreen;
    light_.update(m, view_.litLayer, light, kLitMaxSide, feed_.painted());
    if (view_.litWhy != light_.why()) {
        view_.litWhy = light_.why();
        overlaysFresh_ = true;  // the reason shows without waiting for the pointer
    }
    const Image& lit = light_.picture();
    if (lit.empty()) {
        if (litPicture_.width() > 0) litPicture_.clear();
        litRevision_ = 0;
    } else if (litRevision_ != light_.revision() || litPicture_.width() != lit.width ||
               litPicture_.height() != lit.height) {
        litRevision_ = light_.revision();
        overlaysFresh_ = true;
        litPicture_.resize(lit.width, lit.height);
        litPicture_.mark_all();
        litPicture_.upload(lit, static_cast<std::size_t>(lit.width) * static_cast<std::size_t>(lit.height));
    }
    return more;
}

void ImagePanel::show_terrain(const TerrainSheet& sheet) {
    overlaysFresh_ = true;
    terrainW_ = sheet.width;
    terrainH_ = sheet.height;
    terrainPicture_.resize(sheet.picture.width, sheet.picture.height);
    if (sheet.picture.empty()) return;
    terrainPicture_.mark_all();
    terrainPicture_.upload(sheet.picture, static_cast<std::size_t>(sheet.picture.width) *
                                              static_cast<std::size_t>(sheet.picture.height));
}

// ------------------------------------------------------------------------------------------------------------- drawing --
void ImagePanel::draw(Ui& ui, const ImageHost& host, Canvas& out, float scale, bool hovered) {
    ImageModel& m = *host.model;
    const toolui::Theme& theme = ui.theme();
    const float cw = out.width, ch = out.height;
    const float z = view_.zoom * scale;
    const float left = view_.panX * scale, top = view_.panY * scale;
    const int iw = m.width(), ih = m.height();
    const auto at = [&](float x, float y) { return Vec2{left + x * z, top + y * z}; };
    const auto area = [&](float x, float y, float w, float h) { return Rect{left + x * z, top + y * z, w * z, h * z}; };
    const float one = std::max(1.0f, std::round(scale));
    Pen pen{out};

    const Color sunken = theme.color(toolui::ColorRole::Sunken);
    out.checkers.push_back({{0, 0, cw, ch}, std::max(cw, ch) + 1.0f, sunken, sunken});
    const Rect picture = area(0, 0, static_cast<float>(iw), static_cast<float>(ih));
    if (view_.checker)
        out.checkers.push_back({picture, std::max(1.0f, std::round(12.0f * scale)),
                                theme.color(toolui::ColorRole::CheckerA), theme.color(toolui::ColorRole::CheckerB)});

    // The part of the picture on screen, of one copy at (tx, ty).
    std::vector<ImagePicture::Piece> pieces;
    const auto images = [&](const ImagePicture& source, int tx, int ty) {
        const float ox = static_cast<float>(tx * iw), oy = static_cast<float>(ty * ih);
        // Picture pixels of `source` per pixel of the document (the lit picture may have fewer).
        const float kx = static_cast<float>(source.width()) / static_cast<float>(std::max(1, iw)),
                    ky = static_cast<float>(source.height()) / static_cast<float>(std::max(1, ih));
        const float x0 = std::max(0.0f, -left / z - ox), y0 = std::max(0.0f, -top / z - oy);
        const float x1 = std::min(static_cast<float>(iw), (cw - left) / z - ox),
                    y1 = std::min(static_cast<float>(ih), (ch - top) / z - oy);
        if (x1 <= x0 || y1 <= y0 || source.width() <= 0) return;
        const int px0 = static_cast<int>(std::floor(x0 * kx)), py0 = static_cast<int>(std::floor(y0 * ky));
        const int px1 = static_cast<int>(std::ceil(x1 * kx)), py1 = static_cast<int>(std::ceil(y1 * ky));
        pieces.clear();
        source.pieces({px0, py0, px1 - px0, py1 - py0}, pieces);
        for (const ImagePicture::Piece& p : pieces) {
            const Rect r = area(ox + static_cast<float>(p.rect.x) / kx, oy + static_cast<float>(p.rect.y) / ky,
                                static_cast<float>(p.rect.w) / kx, static_cast<float>(p.rect.h) / ky);
            out.images.push_back({r, p.view, {p.u0, p.v0}, {p.u1, p.v1}, view_.zoom >= 1.0f, Color::white()});
        }
    };
    view_.tiledDrawn = false;
    if (view_.tiled && feed_.picture().width() > 0) {
        // the picture repeated around itself: a seam shows where one copy meets the next
        for (int ty = -1; ty <= 1; ++ty)
            for (int tx = -1; tx <= 1; ++tx)
                if (tx != 0 || ty != 0) images(feed_.picture(), tx, ty);
        view_.tiledDrawn = true;
    }
    view_.litDrawn = view_.lit && litPicture_.width() > 0;
    images(view_.litDrawn ? litPicture_ : feed_.picture(), 0, 0);
    if (m.has_selection() && tintPicture_.width() == iw && tintPicture_.height() == ih) images(tintPicture_, 0, 0);

    pen.border(picture, faded(kDark, 0.63f), one);
    if (view_.litDrawn && !view_.litOrbit) {  // where the lamp is
        const Vec2 lamp = at(view_.litX, view_.litY);
        pen.dot(lamp, 4.0f * scale, kLamp);
        pen.circle(lamp, 6.0f * scale, faded(kDark, 0.78f), one);
    }

    view_.gridDrawn = false;
    if (view_.showGrid && view_.zoom >= kGridZoom) {
        const int gx0 = std::max(0, static_cast<int>(std::floor(-left / z))),
                  gx1 = std::min(iw, static_cast<int>(std::ceil((cw - left) / z)));
        const int gy0 = std::max(0, static_cast<int>(std::floor(-top / z))),
                  gy1 = std::min(ih, static_cast<int>(std::ceil((ch - top) / z)));
        // the stronger lines: the tiles of a tile document, else every gridMajor pixels
        const ImageTileMode& tile = m.doc().tile;
        const int majorX = tile.enabled && tile.width > 0 ? tile.width : view_.gridMajor,
                  majorY = tile.enabled && tile.height > 0 ? tile.height : view_.gridMajor;
        for (int x = gx0; x <= gx1; ++x) {
            const bool major = majorX > 0 && x % majorX == 0;
            const Vec2 a = at(static_cast<float>(x), static_cast<float>(gy0));
            pen.box({a.x, a.y, 1.0f, static_cast<float>(gy1 - gy0) * z}, faded(kDark, major ? 0.59f : 0.27f));
        }
        for (int y = gy0; y <= gy1; ++y) {
            const bool major = majorY > 0 && y % majorY == 0;
            const Vec2 a = at(static_cast<float>(gx0), static_cast<float>(y));
            pen.box({a.x, a.y, static_cast<float>(gx1 - gx0) * z, 1.0f}, faded(kDark, major ? 0.59f : 0.27f));
        }
        view_.gridDrawn = true;
    }

    // The outline of the selection; too long to outline, the tint says it.
    if (m.has_selection() && !m.selection_edges_truncated()) {
        const std::vector<ImageEdge>& edges = m.selection_edges();
        const bool crawl = edges.size() <= kAntsMost;
        const float phase = static_cast<float>(antsPhase_) * scale, dash = 6.0f * scale, step = 12.0f * scale;
        for (const ImageEdge& e : edges) {
            const Vec2 a = at(e.x0, e.y0), b = at(e.x1, e.y1);
            if (std::max(a.x, b.x) < -4 || std::min(a.x, b.x) > cw + 4 || std::max(a.y, b.y) < -4 ||
                std::min(a.y, b.y) > ch + 4)
                continue;
            pen.line(a, b, kDark, one);
            if (!crawl) {
                pen.line(a, b, faded(kLight, 0.67f), one);
                continue;
            }
            const float len = std::hypot(b.x - a.x, b.y - a.y);
            if (len < 0.5f) continue;
            const Vec2 dir{(b.x - a.x) / len, (b.y - a.y) / len};
            // Only the dashes on the canvas: an edge of a large picture at a large zoom is very long.
            const float from =
                std::max({0.0f, -(a.x + 4) / (dir.x > 0.5f ? 1.0f : 1e9f), -(a.y + 4) / (dir.y > 0.5f ? 1.0f : 1e9f)});
            const float to = std::min(len, from + cw + ch);
            for (float s = std::floor(from / step) * step - phase; s < to; s += step) {
                const float s0 = std::max(s, 0.0f), s1 = std::min(s + dash, len);
                if (s1 > s0)
                    pen.line({a.x + dir.x * s0, a.y + dir.y * s0}, {a.x + dir.x * s1, a.y + dir.y * s1}, kLight, one);
            }
        }
    }

    if (m.transforming()) {
        const ImageModel::TransformState& t = m.transform();
        const Color amber = theme.color(toolui::ColorRole::SelectedLine);
        const double hw = t.boxW / 2.0, hh = t.boxH / 2.0;
        std::vector<Vec2> box;
        for (const auto& [ox, oy] : {std::pair{-hw, -hh}, {hw, -hh}, {hw, hh}, {-hw, hh}, {-hw, -hh}}) {
            const auto p = transformed(t, ox, oy);
            box.push_back(at(p.first, p.second));
        }
        pen.path(box, kDark, 3.0f * scale);
        pen.path(box, amber, 1.5f * scale);
        for (int dy = -1; dy <= 1; ++dy)
            for (int dx = -1; dx <= 1; ++dx) {
                if (dx == 0 && dy == 0) continue;
                const auto p = transformed(t, dx * hw, dy * hh);
                const Vec2 s = at(p.first, p.second);
                const float h = kHandle * scale;
                pen.box({s.x - h, s.y - h, 2 * h, 2 * h}, kLight);
                pen.border({s.x - h, s.y - h, 2 * h, 2 * h}, kDark, one);
            }
        const auto centre = transformed(t, 0, 0);
        pen.circle(at(centre.first, centre.second), kHandle * scale, amber, one);
    }

    // What a drag or an open polygon is drawing.
    const Vec2 mouse{pointerX_ * scale, pointerY_ * scale};
    const auto under = image_at(pointerX_, pointerY_);
    if ((drag_ == Drag::Rect || drag_ == Drag::Ellipse) && under) {
        const Vec2 a = at(std::round(pressX_), std::round(pressY_));
        const Vec2 b = at(std::round(under->first), std::round(under->second));
        const Rect r{std::min(a.x, b.x), std::min(a.y, b.y), std::abs(b.x - a.x), std::abs(b.y - a.y)};
        if (drag_ == Drag::Rect) {
            pen.border(r, kDark, 3.0f * one);
            pen.border(r, kLight, one);
        } else {
            std::vector<Vec2> ring;
            for (int i = 0; i <= 48; ++i) {
                const float angle = static_cast<float>(i % 48) / 48.0f * 2.0f * std::numbers::pi_v<float>;
                ring.push_back(
                    {r.x + r.w * 0.5f * (1.0f + std::cos(angle)), r.y + r.h * 0.5f * (1.0f + std::sin(angle))});
            }
            pen.path(ring, kDark, 3.0f * one);
            pen.path(ring, kLight, one);
        }
    }
    if ((drag_ == Drag::Lasso || polygonOpen_) && !points_.empty()) {
        std::vector<Vec2> line;
        line.reserve(points_.size() + 1);
        for (const auto& p : points_) line.push_back(at(p.first, p.second));
        if (polygonOpen_) line.push_back(mouse);
        pen.path(line, kDark, 3.0f * one);
        pen.path(line, kLight, one);
        if (polygonOpen_) pen.circle(line.front(), 5.0f * scale, theme.color(toolui::ColorRole::SelectedLine), one);
    }
    const auto pixel = [&](float x, float y) {
        const Rect r = area(x, y, 1, 1);
        pen.border(r, kDark, 2.0f * one);
        pen.border(r, kLight, one);
    };
    const bool over = hovered && host.editable;
    // the pixel under the pointer, for the tools that act on one pixel of a pixel-art document
    if (over && !m.palette().empty() && mouseX_ >= 0 && drag_ == Drag::None &&
        (view_.tool == ImageTool::Fill || view_.tool == ImageTool::Picker || view_.tool == ImageTool::Wand))
        pixel(mouseX_, mouseY_);
    if (over && (view_.tool == ImageTool::Brush || view_.tool == ImageTool::Eraser) && under) {
        const ImageLayer* layer = m.layer(m.selected_layer());
        if (!m.palette().empty() && layer && layer->kind == ImageLayerKind::Indexed) {
            pixel(std::floor(under->first), std::floor(under->second));
        } else {
            const float r = std::max(1.0f, static_cast<float>(view_.brush.size) * 0.5f * z);
            pen.circle(mouse, r, faded(kDark, 0.78f), 2.0f * one);
            pen.circle(mouse, r, faded(kLight, 0.9f), one);
        }
    }
}

void ImagePanel::canvas(Ui& ui, const ImageHost& host) {
    ImageModel& m = *host.model;
    canvasId_ = ui.child_id("canvas");
    track("img:canvas", canvasId_);
    const Rect last = ui.last_rect(canvasId_);
    const float scale = std::max(ui.scale(), 0.01f);
    view_.canvasW = last.w / scale;
    view_.canvasH = last.h / scale;
    if (view_.fitNext && view_.canvasW >= 8 && view_.canvasH >= 8) {
        fit(m, view_.canvasW, view_.canvasH);
        view_.fitNext = false;
    }
    const toolui::Response r = ui.response(canvasId_);
    canvas_input(host, r);
    // What this frame changed is composed for this frame.
    if (drag_ != Drag::None || !r.input.empty()) {
        feeding_ = feed_.update(m);
        fed_ = true;
        if (feeding_) ui.wake_in(0.008);
    }
    overlaysPending_ = upload_overlays(host);
    if (overlaysPending_) ui.wake_in(0.008);

    toolui::NodeDesc node;
    node.kind = "canvas";
    node.role = toolui::Role::Canvas;
    node.name = "editor.image.canvas"_k;
    node.value = Json{{"zoom", std::round(view_.zoom * 1000.0f) / 1000.0f}, {"tool", image_tool_name(view_.tool)}};
    node.layout.grow = 1.0f;
    node.layout.minHeight = 0.0f;
    node.layout.minWidth = 0.0f;
    node.input.drag = true;
    node.input.presses = true;
    node.input.secondary = paints(view_.tool);
    node.input.wheel = true;
    node.input.motion = true;
    node.input.hover = true;
    node.input.focus = true;
    node.input.pan = true;
    node.input.escape = drag_ != Drag::None || polygonOpen_ || m.transforming();
    node.input.confirms = polygonOpen_ || m.transforming();  // from the whole panel, or from under the pointer
    node.decor.ring = true;
    auto picture = std::make_shared<Canvas>();
    picture->width = last.w;
    picture->height = last.h;
    if (last.w > 0 && last.h > 0) draw(ui, host, *picture, scale, r.hovered);
    node.canvas = std::move(picture);
    ui.leaf("canvas", node);
    // A canvas with no size yet is drawn at the next build.
    if (last.w <= 0 || last.h <= 0) ui.invalidate();
}

}  // namespace fa::editor
