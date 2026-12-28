// The maths, the painter and what the widgets on the canvas share: see fa/toolui/widgets/canvas.h.
#include "canvas_core.h"

#include <algorithm>
#include <bit>
#include <cmath>
#include <cstdio>
#include <cstring>

namespace fa::toolui {

namespace {

constexpr double kTiny = 1.0e-9;
constexpr double kMinZoom = 1.0e-6, kMaxZoom = 1.0e6;
constexpr std::size_t kGroup = 16;  // of the index
constexpr double kWorn = 3.0;       // see BoxIndex::refit()
constexpr std::size_t kRebuildMost = 32768;
constexpr std::size_t kMaxOps = 200000;     // of one picture
constexpr double kMaxLines = 2000.0;        // of a grid or a ruler, each way
constexpr float kSmallestText = 5.5f;       // pixels per em; smaller, a text is not drawn
constexpr std::size_t kMaxPictures = 4096;  // checkers or images of one picture
constexpr std::size_t kMaxTexts = 8192;     // that a canvas remembers

double zoom_clean(double v, double lo, double hi) {
    lo = std::isfinite(lo) ? std::clamp(lo, kMinZoom, kMaxZoom) : kMinZoom;
    hi = std::isfinite(hi) ? std::clamp(hi, lo, kMaxZoom) : kMaxZoom;
    if (!std::isfinite(v) || v <= 0.0) v = 1.0;
    return std::clamp(v, lo, hi);
}

float finite_px(double v) {
    const double most = double(DrawList::kMaxCoordinate);
    return float(std::isfinite(v) ? std::clamp(v, -most, most) : 0.0);
}

float clean_scale(float scale) { return std::isfinite(scale) && scale > 0.0f ? scale : 1.0f; }

// The box of the group of `boxes` that begins at `from`.
CanvasRect group_box(const std::vector<CanvasRect>& boxes, std::size_t from) {
    CanvasRect box = boxes[from];
    for (std::size_t k = from + 1; k < std::min(boxes.size(), from + kGroup); ++k) box = box.united(boxes[k]);
    return box;
}

}  // namespace

// ---- Maths -----------------------------------------------------------------------------------------------------------

CanvasRect CanvasRect::united(const CanvasRect& o) const {
    const double x0 = std::min(x, o.x), y0 = std::min(y, o.y);
    return {x0, y0, std::max(right(), o.right()) - x0, std::max(bottom(), o.bottom()) - y0};
}

CanvasRect CanvasRect::between(CanvasPoint a, CanvasPoint b) {
    return {std::min(a.x, b.x), std::min(a.y, b.y), std::abs(a.x - b.x), std::abs(a.y - b.y)};
}

double canvas_clean(double v) { return std::isfinite(v) ? std::clamp(v, -kCanvasLimit, kCanvasLimit) : 0.0; }

CanvasRect canvas_clean(const CanvasRect& r) {
    return {canvas_clean(r.x), canvas_clean(r.y), std::max(0.0, canvas_clean(r.w)), std::max(0.0, canvas_clean(r.h))};
}

void canvas_sanitize(CanvasView& view, CanvasAxes axes, const CanvasLimits& limits) {
    view.x = canvas_clean(view.x);
    view.y = canvas_clean(view.y);
    view.zoomX = zoom_clean(view.zoomX, limits.minZoomX, limits.maxZoomX);
    if (axes == CanvasAxes::Locked)
        view.zoomY = view.zoomX;
    else if (axes == CanvasAxes::Both)
        view.zoomY = zoom_clean(view.zoomY, limits.minZoomY, limits.maxZoomY);
    else
        view.zoomY = zoom_clean(view.zoomY, kMinZoom, kMaxZoom);
}

Vec2 CanvasTransform::to_px(CanvasPoint p) const {
    return {finite_px(originX + canvas_clean(p.x) * sx), finite_px(originY + canvas_clean(p.y) * sy)};
}

CanvasPoint CanvasTransform::to_canvas(Vec2 px) const {
    return {canvas_clean((double(px.x) - originX) / sx), canvas_clean((double(px.y) - originY) / sy)};
}

Rect CanvasTransform::to_px(const CanvasRect& r) const {
    const Vec2 a = to_px(CanvasPoint{r.x, r.y}), b = to_px(CanvasPoint{r.right(), r.bottom()});
    return {std::min(a.x, b.x), std::min(a.y, b.y), std::abs(b.x - a.x), std::abs(b.y - a.y)};
}

CanvasRect CanvasTransform::to_canvas(const Rect& px) const {
    return CanvasRect::between(to_canvas(Vec2{px.x, px.y}), to_canvas(Vec2{px.x + px.w, px.y + px.h}));
}

CanvasTransform canvas_transform(const CanvasView& view, Vec2 sizePx, float scale, bool yUp) {
    scale = clean_scale(scale);
    CanvasTransform t;
    t.sx = zoom_clean(view.zoomX, kMinZoom, kMaxZoom) * double(scale);
    t.sy = zoom_clean(view.zoomY, kMinZoom, kMaxZoom) * double(scale) * (yUp ? -1.0 : 1.0);
    t.originX = -canvas_clean(view.x) * t.sx;
    t.originY = (yUp ? double(sizePx.y) : 0.0) - canvas_clean(view.y) * t.sy;
    return t;
}

void canvas_zoom_at(CanvasView& view, Vec2 px, double factorX, double factorY, Vec2 sizePx, float scale, bool yUp,
                    CanvasAxes axes, const CanvasLimits& limits) {
    scale = clean_scale(scale);
    canvas_sanitize(view, axes, limits);
    const auto factor = [](double f) { return std::isfinite(f) && f > 0.0 ? std::clamp(f, 1.0e-3, 1.0e3) : 1.0; };
    const double fromLeft = double(px.x) / double(scale);
    const double fromEdge = double(yUp ? sizePx.y - px.y : px.y) / double(scale);
    const double cx = view.x + fromLeft / view.zoomX, cy = view.y + fromEdge / view.zoomY;
    view.zoomX *= factor(factorX);
    if (axes == CanvasAxes::Both) view.zoomY *= factor(factorY);
    canvas_sanitize(view, axes, limits);
    view.x = canvas_clean(cx - fromLeft / view.zoomX);
    if (axes != CanvasAxes::X) view.y = canvas_clean(cy - fromEdge / view.zoomY);
}

void canvas_pan(CanvasView& view, Vec2 px, float scale, bool yUp) {
    scale = clean_scale(scale);
    view.x = canvas_clean(view.x - double(px.x) / (double(scale) * zoom_clean(view.zoomX, kMinZoom, kMaxZoom)));
    const double dy = double(px.y) / (double(scale) * zoom_clean(view.zoomY, kMinZoom, kMaxZoom));
    view.y = canvas_clean(yUp ? view.y + dy : view.y - dy);
}

void canvas_fit(CanvasView& view, const std::optional<CanvasRect>& content, Vec2 sizePx, float scale, bool yUp,
                CanvasAxes axes, const CanvasLimits& limits, float margin) {
    scale = clean_scale(scale);
    if (!(sizePx.x > 0.0f) || !(sizePx.y > 0.0f)) return;
    canvas_sanitize(view, axes, limits);
    const double w = double(sizePx.x) / double(scale), h = double(sizePx.y) / double(scale);
    if (!content) {
        view.zoomX = 1.0;
        if (axes != CanvasAxes::X) view.zoomY = 1.0;
        canvas_sanitize(view, axes, limits);
        canvas_center(view, CanvasRect{}, sizePx, scale);
        return;
    }
    const CanvasRect r = canvas_clean(*content);
    const double roomW = std::max(1.0, w - 2.0 * double(margin)), roomH = std::max(1.0, h - 2.0 * double(margin));
    const double zx = r.w > kTiny ? roomW / r.w : view.zoomX;
    const double zy = r.h > kTiny ? roomH / r.h : view.zoomY;
    if (axes == CanvasAxes::Locked) {
        view.zoomX = std::min({r.w > kTiny ? zx : 1.0, r.h > kTiny ? zy : 1.0, 1.0});
    } else {
        view.zoomX = zx;
        if (axes == CanvasAxes::Both) view.zoomY = zy;
    }
    canvas_sanitize(view, axes, limits);
    const double keptY = view.y;
    canvas_center(view, r, sizePx, scale);
    if (axes == CanvasAxes::X) view.y = keptY;
    (void)yUp;  // view.y is the edge either way, and what is seen is centred around the same middle
}

void canvas_center(CanvasView& view, const CanvasRect& r, Vec2 sizePx, float scale) {
    scale = clean_scale(scale);
    const CanvasPoint c = canvas_clean(r).center();
    view.x = canvas_clean(c.x - double(sizePx.x) / double(scale) / (2.0 * zoom_clean(view.zoomX, kMinZoom, kMaxZoom)));
    view.y = canvas_clean(c.y - double(sizePx.y) / double(scale) / (2.0 * zoom_clean(view.zoomY, kMinZoom, kMaxZoom)));
}

double canvas_grid_step(double pxPerUnit, double minPx, double unit) {
    const bool given = std::isfinite(unit) && unit > 0.0;
    pxPerUnit = std::abs(pxPerUnit);
    if (!std::isfinite(pxPerUnit) || pxPerUnit <= 0.0) return given ? unit : 1.0;
    const double raw = std::clamp(std::max(minPx, 1.0) / pxPerUnit, 1.0e-12, 1.0e12);
    if (given) {
        double step = std::clamp(unit, 1.0e-12, 1.0e12);
        while (step < raw) step *= 5.0;
        while (step / 5.0 >= raw) step /= 5.0;
        return step;
    }
    const double magnitude = std::pow(10.0, std::floor(std::log10(raw)));
    for (const double m : {1.0, 2.0, 5.0})
        if (magnitude * m >= raw * (1.0 - 1.0e-9)) return magnitude * m;
    return magnitude * 10.0;
}

std::optional<double> canvas_snap(double value, std::span<const double> sortedTargets, double tolerance) {
    const auto after = std::lower_bound(sortedTargets.begin(), sortedTargets.end(), value);
    std::optional<double> best;
    if (after != sortedTargets.begin() && value - *(after - 1) <= tolerance) best = *(after - 1);
    if (after != sortedTargets.end() && *after - value <= tolerance && (!best || *after - value < value - *best))
        best = *after;
    return best;
}

std::string canvas_tick_label(double value, double step) {
    int decimals = 0;
    // As many decimals as it takes to write the step itself.
    for (double scaled = std::abs(step);
         decimals < 9 && std::isfinite(scaled) && std::abs(scaled - std::round(scaled)) > 1.0e-6 * scaled;
         scaled *= 10.0)
        ++decimals;
    value = canvas_clean(value);
    if (std::abs(value) < std::abs(step) * 1.0e-3) value = 0.0;
    char text[64];
    std::snprintf(text, sizeof text, "%.*f", decimals, value);
    return text;
}

// ---- Painter ---------------------------------------------------------------------------------------------------------

void CanvasTextMemory::begin_frame() {
    turn = turn + canvasui::kTextsPerFrame < stale ? turn + canvasui::kTextsPerFrame : 0;
    stale = 0;
    behind = false;
    draws(0);
    if (last.size() > kMaxTexts) last.clear();
}

CanvasPainter::CanvasPainter(Ui& ui, Canvas& out, const CanvasTransform& transform, Vec2 sizePx, float zoom,
                             CanvasTextMemory* memory)
    : memory_(memory), ui_(ui), out_(out), transform_(transform), size_(sizePx), scale_(clean_scale(ui.scale())),
      zoom_(zoom) {
    visible_ = transform_.to_canvas(Rect{0.0f, 0.0f, size_.x, size_.y});
    if (!memory_) return;
    render::UiTextStyle style;
    style.font = ui_.font();
    auto face = ui_.shape("M", style, {});
    if (face != memory_->face) {
        memory_->last.clear();
        memory_->face = std::move(face);
    }
}

const Theme& CanvasPainter::theme() const { return ui_.theme(); }

Color CanvasPainter::color(ColorRole role, float alpha) const {
    Color c = ui_.theme().color(role);
    c.a *= alpha;
    return c;
}

bool CanvasPainter::room() const { return out_.ops.size() < kMaxOps; }

void CanvasPainter::px_checker(const Rect& r, float cell, Color a, Color b) {
    if (out_.checkers.size() >= kMaxPictures || !(r.w > 0.0f) || !(r.h > 0.0f) || !(cell > 0.0f)) return;
    out_.checkers.push_back({r, std::max(1.0f, cell), a, b});
}

void CanvasPainter::px_image(const CanvasImage& image) {
    if (out_.images.size() >= kMaxPictures || !image.view || !(image.rect.w > 0.0f) || !(image.rect.h > 0.0f)) return;
    out_.images.push_back(image);
}

void CanvasPainter::px_box(const Rect& r, Color color, float radius) {
    if (!room() || !(r.w > 0.0f) || !(r.h > 0.0f)) return;
    CanvasOp op;
    op.kind = CanvasOp::Kind::Box;
    op.color = color;
    op.radius = std::max(0.0f, std::min({radius * scale_, r.w * 0.5f, r.h * 0.5f}));
    op.p[0] = {r.x, r.y};
    op.p[1] = {r.w, r.h};
    out_.ops.push_back(op);
}

void CanvasPainter::px_border(const Rect& r, Color color, float radius, float width) {
    if (!room() || !(r.w > 0.0f) || !(r.h > 0.0f)) return;
    CanvasOp op;
    op.kind = CanvasOp::Kind::Border;
    op.color = color;
    op.radius = std::max(0.0f, std::min({radius * scale_, r.w * 0.5f, r.h * 0.5f}));
    op.width = std::max(1.0f, std::round(width * scale_));
    op.p[0] = {r.x, r.y};
    op.p[1] = {r.w, r.h};
    out_.ops.push_back(op);
}

void CanvasPainter::px_line(Vec2 a, Vec2 b, Color color, float width) {
    if (!room()) return;
    CanvasOp op;
    op.kind = CanvasOp::Kind::Line;
    op.color = color;
    op.width = std::max(1.0f, std::round(width * scale_));
    // A thin upright or level line falls on whole pixels, so that it stays one pixel wide.
    const float half = std::fmod(op.width, 2.0f) * 0.5f;
    if (a.x == b.x) a.x = b.x = std::floor(a.x) + half;
    if (a.y == b.y) a.y = b.y = std::floor(a.y) + half;
    op.p[0] = a;
    op.p[1] = b;
    out_.ops.push_back(op);
}

void CanvasPainter::px_curve(Vec2 a, Vec2 b, Vec2 c, Vec2 d, Color color, float width) {
    if (!room()) return;
    CanvasOp op;
    op.kind = CanvasOp::Kind::Curve;
    op.color = color;
    op.width = std::max(1.0f, width * scale_);
    op.p = {a, b, c, d};
    out_.ops.push_back(op);
}

void CanvasPainter::px_path(std::span<const Vec2> points, Color color, float width) {
    if (!room() || points.size() < 2) return;
    CanvasOp op;
    op.kind = CanvasOp::Kind::Path;
    op.color = color;
    op.width = std::max(1.0f, width * scale_);
    op.run = std::uint32_t(out_.points.size());
    op.count = std::uint32_t(std::min(points.size(), DrawList::kMaxPathPoints));
    out_.points.insert(out_.points.end(), points.begin(), points.begin() + std::ptrdiff_t(op.count));
    out_.ops.push_back(op);
}

void CanvasPainter::px_dot(Vec2 center, float radius, Color color) {
    if (!room() || !(radius > 0.0f)) return;
    CanvasOp op;
    op.kind = CanvasOp::Kind::Dot;
    op.color = color;
    op.radius = radius * scale_;
    op.p[0] = center;
    out_.ops.push_back(op);
}

std::shared_ptr<const render::UiTextLayout> CanvasPainter::shaped(std::string_view utf8, const CanvasTextLook& look,
                                                                  float* shift) const {
    const float grown = look.scales ? zoom_ : 1.0f;
    render::UiTextStyle style;
    style.font = ui_.font();
    style.size = std::round(ui_.theme().font(look.font) * scale_ * grown * 2.0f) * 0.5f;
    if (!(style.size >= kSmallestText * scale_) || utf8.empty()) return nullptr;
    style.bold = look.bold;
    style.tabularFigures = look.tabular;
    render::UiTextBox box;
    if (look.maxWidth > 0.0f) {
        box.width = std::max(1.0f, std::floor(look.maxWidth * scale_ * grown));
        box.elide = render::UiTextElide::End;
        box.align = look.align;
    }
    if (!memory_) return ui_.shape(utf8, style, box);
    canvasui::Stamp key;
    key.add(memory_->owner).add(memory_->ordinal++).add(std::uint64_t(look.font));
    key.add(std::uint64_t((look.bold ? 1 : 0) | (look.tabular ? 2 : 0))).add(std::uint64_t(look.align));
    CanvasTextMemory::Entry& was = memory_->last[key.value()];
    const bool same = was.layout && was.text == utf8;
    if (same && was.size == style.size && was.width == box.width) return was.layout;
    if (same) {
        const std::size_t turn = memory_->stale++;
        if (turn < memory_->turn || turn - memory_->turn >= canvasui::kTextsPerFrame) {
            memory_->behind = true;
            const float to = look.align == render::UiTextAlign::End      ? 1.0f
                             : look.align == render::UiTextAlign::Center ? 0.5f
                                                                         : 0.0f;
            if (shift) *shift = (box.width - was.width) * to;
            return was.layout;
        }
    }
    was = {std::string(utf8), style.size, box.width, ui_.shape(utf8, style, box)};
    return was.layout;
}

Vec2 CanvasPainter::measure(std::string_view utf8, const CanvasTextLook& look) {
    const auto layout = shaped(utf8, look);
    return layout ? Vec2{layout->width(), layout->height()} : Vec2{0.0f, 0.0f};
}

Vec2 CanvasPainter::px_text(Vec2 at, std::string_view utf8, const CanvasTextLook& look, const Rect& clip) {
    if (!room()) return {0.0f, 0.0f};
    float shift = 0.0f;
    auto layout = shaped(utf8, look, &shift);
    if (!layout) return {0.0f, 0.0f};
    const Vec2 size{layout->width(), layout->height()};
    CanvasText run;
    run.at = {std::round(at.x + shift), std::round(at.y)};
    run.color = ui_.theme().color(look.color);
    run.clip = clip;
    run.layout = std::move(layout);
    CanvasOp op;
    op.kind = CanvasOp::Kind::Run;
    op.run = std::uint32_t(out_.runs.size());
    out_.runs.push_back(std::move(run));
    out_.ops.push_back(op);
    return size;
}

void CanvasPainter::box(const CanvasRect& r, Color color, float radius) { px_box(transform_.to_px(r), color, radius); }
void CanvasPainter::border(const CanvasRect& r, Color color, float radius, float width) {
    px_border(transform_.to_px(r), color, radius, width);
}
void CanvasPainter::line(CanvasPoint a, CanvasPoint b, Color color, float width) {
    px_line(transform_.to_px(a), transform_.to_px(b), color, width);
}
void CanvasPainter::curve(CanvasPoint a, CanvasPoint b, CanvasPoint c, CanvasPoint d, Color color, float width) {
    px_curve(transform_.to_px(a), transform_.to_px(b), transform_.to_px(c), transform_.to_px(d), color, width);
}
void CanvasPainter::dot(CanvasPoint center, float radius, Color color) {
    px_dot(transform_.to_px(center), radius, color);
}
Vec2 CanvasPainter::text(CanvasPoint at, std::string_view utf8, const CanvasTextLook& look) {
    return px_text(transform_.to_px(at), utf8, look);
}

void CanvasPainter::grid(bool vertical, bool horizontal, double unit) {
    const Color minor = color(ColorRole::Line, 0.45f), major = color(ColorRole::Line, 0.9f);
    const auto lines = [&](bool upright) {
        const double pxPerUnit = std::abs(upright ? transform_.sx : transform_.sy);
        const double step = canvas_grid_step(pxPerUnit, 16.0 * double(scale_), unit);
        const double from = upright ? visible_.x : visible_.y;
        const double to = upright ? visible_.right() : visible_.bottom();
        const double first = std::ceil(from / step);
        const double count = std::min(std::floor(to / step) - first, kMaxLines);
        for (double k = 0.0; k <= count; k += 1.0) {
            const double n = first + k;
            const Color c = std::fmod(n, 5.0) == 0.0 ? major : minor;
            const Vec2 p = transform_.to_px(CanvasPoint{n * step, n * step});
            const Vec2 a = upright ? Vec2{p.x, 0.0f} : Vec2{0.0f, p.y};
            const Vec2 b = upright ? Vec2{p.x, size_.y} : Vec2{size_.x, p.y};
            // One pixel of the device at every scale.
            px_line(a, b, c, 1.0f / scale_);
        }
    };
    if (vertical) lines(true);
    if (horizontal) lines(false);
}

// ---- The model -------------------------------------------------------------------------------------------------------

bool CanvasModel::hit(std::size_t i, CanvasPoint at, double) const { return canvas_clean(rect(i)).contains(at); }

bool CanvasModel::boxed(std::size_t i, const CanvasRect& area) const { return canvas_clean(rect(i)).overlaps(area); }

void CanvasModel::draw(std::size_t i, CanvasPainter& painter, const CanvasItemState& state) const {
    const CanvasTransform& t = painter.transform();
    Rect r = t.to_px(canvas_clean(rect(i)));
    const float least = min_size(i) * painter.scale();
    if (r.w < least) r.x -= (least - r.w) * 0.5f, r.w = least;
    if (r.h < least) r.y -= (least - r.h) * 0.5f, r.h = least;
    r.w = std::max(r.w, 1.0f);
    r.h = std::max(r.h, 1.0f);
    const float radius = painter.theme().radius(Radius::Small);
    const ColorRole fill = state.selected ? ColorRole::Selected : state.hot ? ColorRole::Hover : ColorRole::Raised;
    painter.px_box(r, painter.color(fill), radius);
    if (state.cursor)
        painter.px_border(r, painter.color(ColorRole::Focus), radius, painter.theme().focusWidth);
    else if (r.w > 4.0f && r.h > 4.0f)
        painter.px_border(r, painter.color(state.selected ? ColorRole::SelectedLine : ColorRole::LineStrong), radius);
    const float pad = painter.theme().space(Space::X4) * painter.scale();
    CanvasTextLook look;
    look.color = state.off ? ColorRole::TextOff : state.selected ? ColorRole::OnSelected : ColorRole::Text;
    look.maxWidth = (r.w - 2.0f * pad) / painter.scale();
    look.align = render::UiTextAlign::Center;
    if (look.maxWidth < 8.0f) return;
    const Vec2 size = painter.measure(name(i), look);
    if (size.y <= 0.0f || size.y > r.h) return;
    painter.px_text({r.x + pad, r.y + (r.h - size.y) * 0.5f}, name(i), look);
}

namespace canvasui {

// ---- The index -------------------------------------------------------------------------------------------------------

void BoxIndex::clear() {
    leaves_.clear();
    order_.clear();
    levels_.clear();
    slot_.clear();
    dirty_.clear();
    marked_.clear();
    spread_ = built_ = 0.0;
    strayed_ = 0;
}

void BoxIndex::build(std::span<const CanvasRect> rects) {
    clear();
    const std::size_t n = rects.size();
    order_.resize(n);
    for (std::size_t i = 0; i < n; ++i) order_[i] = std::uint32_t(i);
    // Columns by x, and by y inside each: groups of 16 that are small both ways.
    const auto byX = [&](std::uint32_t a, std::uint32_t b) {
        const double l = rects[a].x, r = rects[b].x;
        return l != r ? l < r : a < b;
    };
    const auto byY = [&](std::uint32_t a, std::uint32_t b) {
        const double l = rects[a].y, r = rects[b].y;
        return l != r ? l < r : a < b;
    };
    std::sort(order_.begin(), order_.end(), byX);
    const std::size_t groups = (n + kGroup - 1) / kGroup;
    const std::size_t columns = std::max<std::size_t>(1, std::size_t(std::ceil(std::sqrt(double(groups)))));
    const std::size_t column = columns * kGroup;
    for (std::size_t from = 0; from < n; from += column)
        std::sort(order_.begin() + std::ptrdiff_t(from), order_.begin() + std::ptrdiff_t(std::min(n, from + column)),
                  byY);
    leaves_.reserve(n);
    for (const std::uint32_t i : order_) leaves_.push_back(rects[i]);
    const std::vector<CanvasRect>* under = &leaves_;
    while (under->size() > kGroup) {
        Level level;
        level.boxes.reserve((under->size() + kGroup - 1) / kGroup);
        for (std::size_t from = 0; from < under->size(); from += kGroup) level.boxes.push_back(group_box(*under, from));
        levels_.push_back(std::move(level));
        under = &levels_.back().boxes;
    }
    if (!levels_.empty())
        for (const CanvasRect& box : levels_.front().boxes) spread_ += box.w + box.h;
    built_ = spread_;
}

bool match_keys(KeySet& held, const KeySet& asked) {
    // With a range in either there is nothing to merge: the copy shares it.
    if (!held.plain() || !asked.plain()) {
        if (held == asked) return false;
        held = asked;
        return true;
    }
    KeySet::Set& have = *held.plain();
    const KeySet::Set& want = *asked.plain();
    bool changed = false;
    auto a = have.begin();
    auto b = want.begin();
    while (a != have.end() && b != want.end()) {
        const int order = a->compare(*b);
        if (order < 0) {
            a = have.erase(a);
            changed = true;
        } else if (order > 0) {
            have.insert(a, *b++);
            changed = true;
        } else {
            ++a, ++b;
        }
    }
    changed = changed || a != have.end() || b != want.end();
    have.erase(a, have.end());
    for (; b != want.end(); ++b) have.insert(have.end(), *b);
    return changed;
}

void BoxIndex::set(std::uint32_t i, const CanvasRect& r) {
    if (i >= order_.size()) return;
    if (slot_.empty()) {
        slot_.resize(order_.size());
        for (std::size_t k = 0; k < order_.size(); ++k) slot_[order_[k]] = std::uint32_t(k);
    }
    leaves_[slot_[i]] = r;
    if (levels_.empty()) return;
    ++strayed_;
    const std::uint32_t group = slot_[i] / std::uint32_t(kGroup);
    if (marked_.empty()) marked_.resize(levels_.front().boxes.size(), 0);
    if (!marked_[group]) marked_[group] = 1, dirty_.push_back(group);
}

void BoxIndex::refit() {
    for (std::size_t l = 0; l < levels_.size() && !dirty_.empty(); ++l) {
        const std::vector<CanvasRect>& under = l == 0 ? leaves_ : levels_[l - 1].boxes;
        for (const std::uint32_t group : dirty_) {
            CanvasRect& box = levels_[l].boxes[group];
            const double was = box.w + box.h;
            box = group_box(under, group * kGroup);
            if (l == 0) spread_ += box.w + box.h - was;
            marked_[group] = 0;
        }
        if (l + 1 == levels_.size()) {
            dirty_.clear();
            break;
        }
        std::size_t kept = 0;
        for (const std::uint32_t group : dirty_) {
            const std::uint32_t above = group / std::uint32_t(kGroup);
            if (!marked_[above]) marked_[above] = 1, dirty_[kept++] = above;
        }
        dirty_.resize(kept);
    }
    // Far moves leave groups that reach across each other, and every query then opens most of them. Building again costs
    // a sort of all, so it waits for an eighth of them to have been said, and is left out where it would not fit in a
    // frame (12 ms for 100,000; a query that looks at every box of as many takes 0.4 ms).
    if (order_.size() > kRebuildMost || strayed_ < order_.size() / 8 || spread_ <= kWorn * built_) return;
    std::vector<CanvasRect> rects(leaves_.size());
    for (std::size_t k = 0; k < order_.size(); ++k) rects[order_[k]] = leaves_[k];
    build(rects);
}

std::optional<CanvasRect> BoxIndex::bounds() const {
    std::optional<CanvasRect> out;
    for (const CanvasRect& r : levels_.empty() ? leaves_ : levels_.back().boxes) out = out ? out->united(r) : r;
    return out;
}

void BoxIndex::query(const CanvasRect& area, std::vector<std::uint32_t>& out) const {
    looked_ = 0;
    const std::size_t before = out.size();
    const auto visit = [&](const auto& self, std::size_t level, std::size_t from, std::size_t to) -> void {
        const std::vector<CanvasRect>& boxes = level == 0 ? leaves_ : levels_[level - 1].boxes;
        to = std::min(to, boxes.size());
        for (std::size_t k = from; k < to; ++k) {
            ++looked_;
            const CanvasRect& box = boxes[k];
            if (!box.overlaps(area)) continue;
            if (level == 0) {
                out.push_back(order_[k]);
            } else if (box.x >= area.x && box.y >= area.y && box.right() <= area.right() &&
                       box.bottom() <= area.bottom()) {
                // All of it is inside: what it holds need not be looked at.
                std::size_t each = 1;  // the leaves under one box of this level
                for (std::size_t l = 0; l < level; ++l) each *= kGroup;
                const auto first = order_.begin() + std::ptrdiff_t(std::min(order_.size(), k * each));
                const auto last = order_.begin() + std::ptrdiff_t(std::min(order_.size(), (k + 1) * each));
                out.insert(out.end(), first, last);
            } else {
                self(self, level - 1, k * kGroup, k * kGroup + kGroup);
            }
        }
    };
    visit(visit, levels_.size(), 0, kGroup);
    const std::size_t found = out.size() - before;
    // A few are sorted; many are marked and read back in their order, which is one pass.
    if (found < order_.size() / 32) {
        std::sort(out.begin() + std::ptrdiff_t(before), out.end());
        return;
    }
    bits_.assign((order_.size() + 63) / 64, 0);
    for (std::size_t k = before; k < out.size(); ++k) bits_[out[k] / 64] |= std::uint64_t(1) << (out[k] % 64);
    std::size_t at = before;
    for (std::size_t w = 0; w < bits_.size(); ++w)
        for (std::uint64_t word = bits_[w]; word != 0; word &= word - 1)
            out[at++] = std::uint32_t(w * 64 + std::size_t(std::countr_zero(word)));
}

// ---- Navigation ------------------------------------------------------------------------------------------------------

namespace {

bool same_view(const CanvasView& a, const CanvasView& b) {
    return a.x == b.x && a.y == b.y && a.zoomX == b.zoomX && a.zoomY == b.zoomY;
}

std::uint8_t primary(const Ui& ui) { return ui.input_settings().mac ? mods::kSuper : mods::kCtrl; }

}  // namespace

bool navigate(Ui& ui, const Response& response, CanvasView& view, Vec2 sizePx, const Navigation& how) {
    const CanvasView before = view;
    const float scale = ui.scale();
    const Vec2 pointer = response.pointer * scale;
    const auto zoom = [&](double fx, double fy) {
        canvas_zoom_at(view, pointer, fx, fy, sizePx, scale, how.yUp, how.axes, how.limits);
    };
    Vec2 wheel = response.wheel;
    if (wheel.x != 0.0f || wheel.y != 0.0f) {
        const bool mod = (response.wheelModifiers & primary(ui)) != 0;
        const bool alt = how.axes == CanvasAxes::Both && (response.wheelModifiers & mods::kAlt) != 0;
        const bool notches = !response.preciseWheel;
        if (wheel.y != 0.0f && (mod || alt || (notches && how.wheelZooms))) {
            const double f =
                notches ? std::pow(kWheelZoom, -double(wheel.y)) : std::exp(-double(wheel.y) * kPreciseZoom);
            zoom(alt ? 1.0 : f, f);
            wheel.y = 0.0f;
        }
        const float step = notches ? ui.input_settings().wheelStep : 1.0f;
        // Toward the end of the wheel shows what is toward the end of the screen.
        if (wheel.x != 0.0f || wheel.y != 0.0f) canvas_pan(view, wheel * (-step * scale), scale, how.yUp);
    }
    if (response.pinch != 1.0f) zoom(double(response.pinch), double(response.pinch));
    if (response.panDrag && (response.dragging || response.dragStarted || response.dragEnded))
        canvas_pan(view, response.dragDelta * scale, scale, how.yUp);
    canvas_sanitize(view, how.axes, how.limits);
    return !same_view(before, view);
}

bool view_key(Ui& ui, const FieldInput& input, CanvasView& view, Vec2 sizePx, const Navigation& how) {
    if (input.kind != FieldInput::Kind::Key) return false;
    const std::uint8_t mod = primary(ui);
    const bool plain = (input.modifiers & (mods::kCtrl | mods::kAlt | mods::kSuper)) == 0;
    const bool withMod = (input.modifiers & mod) != 0 && (input.modifiers & mods::kAlt) == 0;
    const bool shift = (input.modifiers & mods::kShift) != 0;
    const float scale = ui.scale();
    const auto zoom = [&](double f) {
        canvas_zoom_at(view, sizePx * 0.5f, f, f, sizePx, scale, how.yUp, how.axes, how.limits);
    };
    switch (input.key) {
        case UiKey::Equal: zoom(kKeyZoom); return true;
        case UiKey::Minus: zoom(1.0 / kKeyZoom); return true;
        case UiKey::Home:
            if (!plain) return false;
            view.request = CanvasRequest::Fit;
            return true;
        case UiKey::F:
            if (!plain) return false;
            view.request = shift ? CanvasRequest::FitSelection : CanvasRequest::Fit;
            return true;
        case UiKey::Num0:
        case UiKey::Num1:
            if (!withMod && !plain) return false;
            if (input.key == UiKey::Num0 && !withMod) return false;
            view.request = CanvasRequest::Actual;
            return true;
        case UiKey::Left:
        case UiKey::Right:
        case UiKey::Up:
        case UiKey::Down: {
            if (!withMod) return false;
            const float by = (shift ? 160.0f : 40.0f) * scale;
            const Vec2 way{input.key == UiKey::Left    ? by
                           : input.key == UiKey::Right ? -by
                                                       : 0.0f,
                           input.key == UiKey::Up     ? by
                           : input.key == UiKey::Down ? -by
                                                      : 0.0f};
            canvas_pan(view, way, scale, how.yUp);
            return true;
        }
        default: return false;
    }
}

bool answer_request(Ui& ui, CanvasView& view, Vec2 sizePx, const Navigation& how,
                    const std::optional<CanvasRect>& content, const std::optional<CanvasRect>& selected) {
    if (view.request == CanvasRequest::None || !(sizePx.x > 0.0f) || !(sizePx.y > 0.0f)) return false;
    const CanvasView before = view;
    const float scale = ui.scale();
    const CanvasRequest request = std::exchange(view.request, CanvasRequest::None);
    if (request == CanvasRequest::Actual) {
        const Vec2 middle = sizePx * 0.5f;
        canvas_zoom_at(view, middle, 1.0 / view.zoomX, how.axes == CanvasAxes::Both ? 1.0 / view.zoomY : 1.0, sizePx,
                       scale, how.yUp, how.axes, how.limits);
    } else {
        canvas_fit(view, request == CanvasRequest::FitSelection && selected ? selected : content, sizePx, scale,
                   how.yUp, how.axes, how.limits);
    }
    return !same_view(before, view);
}

// ---- The node and the rulers -----------------------------------------------------------------------------------------

NodeDesc canvas_node(std::string_view kind, const Text& name, const Layout& from, bool enabled, const Text& reason,
                     const Text& tooltip, bool shown) {
    NodeDesc desc;
    desc.kind = kind;
    desc.role = Role::Canvas;
    desc.name = name;
    desc.enabled = enabled;
    desc.reason = reason;
    desc.tooltip = tooltip;
    desc.shown = shown;
    desc.layout = from;
    // It takes the room it is given unless it was told a size.
    if (from.width == kAuto && from.height == kAuto && from.grow == 0.0f) desc.layout.grow = 1.0f;
    desc.decor.ring = true;
    desc.decor.measured = true;  // what is on screen depends on its size: a new one asks for a build
    Interaction& in = desc.input;
    in.drag = in.focus = in.arrows = in.context = in.wheel = in.presses = in.motion = in.hover = in.pan = true;
    return desc;
}

float ruler_size(const Theme& theme, float scale) { return float(px(theme.size(Size::Control) - 4.0f, scale)); }

void draw_rulers(CanvasPainter& painter, bool horizontal, bool vertical) {
    const float scale = painter.scale();
    const float thick = ruler_size(painter.theme(), scale);
    const float wide = std::round(thick * 1.8f);
    const Vec2 size = painter.size_px();
    const CanvasTransform& t = painter.transform();
    const Color back = painter.color(ColorRole::Surface), edge = painter.color(ColorRole::Line),
                tick = painter.color(ColorRole::LineStrong);
    CanvasTextLook look;
    look.color = ColorRole::TextDim;
    const auto axis = [&](bool upright) {
        const double pxPerUnit = std::abs(upright ? t.sx : t.sy);
        const double step = canvas_grid_step(pxPerUnit, double((upright ? 56.0f : 32.0f) * scale), 0.0);
        const CanvasRect seen = painter.visible();
        const double from = upright ? seen.x : seen.y, to = upright ? seen.right() : seen.bottom();
        const double first = std::floor(from / step);
        const double count = std::min(std::ceil(to / step) - first, kMaxLines);
        for (double k = 0.0; k <= count; k += 1.0) {
            const double value = (first + k) * step;
            const Vec2 p = t.to_px(CanvasPoint{value, value});
            const std::string label = canvas_tick_label(value, step);
            if (upright) {
                painter.px_line({p.x, thick * 0.5f}, {p.x, thick}, tick, 1.0f / scale);
                const Vec2 s = painter.measure(label, look);
                painter.px_text({p.x + 3.0f * scale, (thick - s.y) * 0.5f}, label, look);
            } else {
                painter.px_line({wide * 0.75f, p.y}, {wide, p.y}, tick, 1.0f / scale);
                const Vec2 s = painter.measure(label, look);
                painter.px_text({std::max(0.0f, wide * 0.7f - s.x), p.y - s.y * 0.5f}, label, look);
            }
        }
    };
    if (vertical) {
        painter.px_box({0.0f, 0.0f, wide, size.y}, back);
        axis(false);
        painter.px_line({wide, 0.0f}, {wide, size.y}, edge, 1.0f / scale);
    }
    if (horizontal) {
        painter.px_box({0.0f, 0.0f, size.x, thick}, back);
        axis(true);
        painter.px_line({0.0f, thick}, {size.x, thick}, edge, 1.0f / scale);
    }
    if (horizontal && vertical) painter.px_box({0.0f, 0.0f, wide, thick}, back);
}

// ---- The stamp -------------------------------------------------------------------------------------------------------

Stamp& Stamp::add(double v) {
    std::uint64_t bits = 0;
    static_assert(sizeof bits == sizeof v);
    std::memcpy(&bits, &v, sizeof bits);
    return add(bits);
}

Stamp& Stamp::add(std::string_view v) {
    for (const char c : v) add(std::uint64_t(static_cast<unsigned char>(c)));
    return add(std::uint64_t(v.size()));
}

Stamp& Stamp::theme(const Theme& theme, float scale) {
    for (const Color& c : theme.colors) add(double(c.r)).add(double(c.g)).add(double(c.b)).add(double(c.a));
    for (const float f : theme.fonts) add(double(f));
    for (const float f : theme.radii) add(double(f));
    for (const float f : theme.spaces) add(double(f));
    return add(double(theme.focusWidth)).add(double(scale));
}

}  // namespace canvasui
}  // namespace fa::toolui
