#include "scene_overlay.h"

#include <algorithm>

#include "fa/toolui/tree.h"

namespace fa::editor {

using toolui::Canvas;
using toolui::CanvasOp;

void SceneOverlay::begin(Canvas& canvas, toolui::Ui* ui, Vec2 origin, Vec2 size, float scale) {
    canvas_ = &canvas;
    ui_ = ui;
    origin_ = origin;
    scale_ = scale > 0.0f ? scale : 1.0f;
    canvas.width = size.x;
    canvas.height = size.y;
    canvas.clip = {};
    canvas.images.clear();
    canvas.ops.clear();
    canvas.runs.clear();
    canvas.points.clear();
    canvas.imageQuads.clear();
    canvas.kept.clear();
}

void SceneOverlay::clip(Vec2 min, Vec2 max) {
    const Vec2 a = pixel(min), b = pixel(max);
    canvas_->clip = {a.x, a.y, std::max(0.0f, b.x - a.x), std::max(0.0f, b.y - a.y)};
    // An empty clip means "all of it": a scene with no room draws nothing.
    if (canvas_->clip.w <= 0.0f || canvas_->clip.h <= 0.0f) canvas_->clip = {-1.0f, -1.0f, 0.5f, 0.5f};
}

CanvasOp& SceneOverlay::op(CanvasOp::Kind kind, Color color) {
    CanvasOp& o = canvas_->ops.emplace_back();
    o.kind = kind;
    o.color = color;
    return o;
}

void SceneOverlay::line(Vec2 a, Vec2 b, Color color, float width) {
    const Vec2 half{0.5f, 0.5f};  // a point is the corner of its pixel: a 1-point line lies on a row of them
    const float w = width * scale_;
    Canvas& c = *canvas_;
    CanvasOp* last = c.ops.empty() ? nullptr : &c.ops.back();
    if (!last || last->kind != CanvasOp::Kind::Segments || !(last->color == color) || last->width != w ||
        std::size_t(last->run) + last->count != c.points.size()) {
        last = &op(CanvasOp::Kind::Segments, color);
        last->width = w;
        last->run = std::uint32_t(c.points.size());
    }
    last->count += 2;
    c.points.push_back(pixel(a + half));
    c.points.push_back(pixel(b + half));
}

void SceneOverlay::path(CanvasOp::Kind kind, std::span<const Vec2> points, Color color, float width) {
    if (points.empty()) return;
    CanvasOp& o = op(kind, color);
    o.width = width * scale_;
    o.run = std::uint32_t(canvas_->points.size());
    o.count = std::uint32_t(points.size());
    for (const Vec2 p : points) canvas_->points.push_back(pixel(p));
}

void SceneOverlay::polyline(std::span<const Vec2> points, Color color, float width, bool closed) {
    path(closed ? CanvasOp::Kind::Loop : CanvasOp::Kind::Path, points, color, width);
}

void SceneOverlay::circle(Vec2 centre, float radius, Color color, float width) {
    CanvasOp& o = op(CanvasOp::Kind::Ring, color);
    o.p[0] = pixel(centre);
    o.radius = std::max(0.0f, radius - 0.5f) * scale_;  // the line lies inside the radius
    o.width = width * scale_;
}

void SceneOverlay::circle_filled(Vec2 centre, float radius, Color color) {
    CanvasOp& o = op(CanvasOp::Kind::Dot, color);
    o.p[0] = pixel(centre);
    o.radius = radius * scale_;
}

void SceneOverlay::rect(Vec2 min, Vec2 max, Color color, float width, float rounding) {
    // The line is centred half a point inside the corners; a border is drawn along the inside of its box.
    const float grow = width * 0.5f - 0.5f;
    const Vec2 a = pixel({std::min(min.x, max.x) - grow, std::min(min.y, max.y) - grow});
    const Vec2 b = pixel({std::max(min.x, max.x) + grow, std::max(min.y, max.y) + grow});
    CanvasOp& o = op(CanvasOp::Kind::Border, color);
    o.p[0] = a;
    o.p[1] = {b.x - a.x, b.y - a.y};
    o.radius = rounding * scale_;
    o.width = width * scale_;
}

void SceneOverlay::rect_filled(Vec2 min, Vec2 max, Color color, float rounding) {
    const Vec2 a = pixel({std::min(min.x, max.x), std::min(min.y, max.y)});
    const Vec2 b = pixel({std::max(min.x, max.x), std::max(min.y, max.y)});
    CanvasOp& o = op(CanvasOp::Kind::Box, color);
    o.p[0] = a;
    o.p[1] = {b.x - a.x, b.y - a.y};
    o.radius = rounding * scale_;
}

void SceneOverlay::convex_filled(std::span<const Vec2> points, Color color) {
    path(CanvasOp::Kind::Fill, points, color, 1.0f);
}

void SceneOverlay::triangle_filled(Vec2 a, Vec2 b, Vec2 c, Color color) {
    const Vec2 points[3] = {a, b, c};
    convex_filled(points, color);
}

void SceneOverlay::quad(Vec2 a, Vec2 b, Vec2 c, Vec2 d, Color color, float width) {
    const Vec2 points[4] = {a, b, c, d};
    polyline(points, color, width, true);
}

void SceneOverlay::quad_filled(Vec2 a, Vec2 b, Vec2 c, Vec2 d, Color color) {
    const Vec2 points[4] = {a, b, c, d};
    convex_filled(points, color);
}

void SceneOverlay::triangle_solid(Vec2 a, Vec2 b, Vec2 c, Color color) {
    Canvas& canvas = *canvas_;
    CanvasOp* last = canvas.ops.empty() ? nullptr : &canvas.ops.back();
    if (!last || last->kind != CanvasOp::Kind::Triangles || !(last->color == color) ||
        std::size_t(last->run) + last->count != canvas.points.size()) {
        last = &op(CanvasOp::Kind::Triangles, color);
        last->run = std::uint32_t(canvas.points.size());
    }
    last->count += 3;
    canvas.points.push_back(pixel(a));
    canvas.points.push_back(pixel(b));
    canvas.points.push_back(pixel(c));
}

void SceneOverlay::image_quad(std::uint32_t view, const std::array<Vec2, 4>& at, const std::array<Vec2, 4>& uv,
                              Color tint) {
    CanvasOp& o = op(CanvasOp::Kind::ImageQuad, tint);
    o.run = std::uint32_t(canvas_->imageQuads.size());
    toolui::CanvasImageQuad& q = canvas_->imageQuads.emplace_back();
    q.view = view;
    q.uv = uv;
    for (std::size_t k = 0; k < 4; ++k) q.at[k] = pixel(at[k]);
}

float SceneOverlay::text_height() const { return ui_ ? ui_->theme().font(toolui::FontStep::Title) : 16.0f; }

std::shared_ptr<const render::UiTextLayout> SceneOverlay::lay(std::string_view utf8, float wrap, float size) const {
    if (!ui_) return nullptr;
    render::UiTextStyle style;
    style.font = ui_->font();
    style.size = (size > 0.0f ? size : text_height()) * scale_;
    render::UiTextBox box;
    box.width = wrap * scale_;
    box.wrap = wrap > 0.0f;
    return ui_->shape(utf8, style, box);
}

Vec2 SceneOverlay::text_size(std::string_view utf8, float wrap, float size) {
    const auto layout = lay(utf8, wrap, size);
    return layout ? Vec2{layout->width() / scale_, layout->height() / scale_} : Vec2{};
}

Vec2 SceneOverlay::text(Vec2 at, Color color, std::string_view utf8, float wrap, float size) {
    auto layout = lay(utf8, wrap, size);
    if (!layout) return {};
    const Vec2 taken{layout->width() / scale_, layout->height() / scale_};
    CanvasOp& o = op(CanvasOp::Kind::Run, color);
    o.run = std::uint32_t(canvas_->runs.size());
    toolui::CanvasText& run = canvas_->runs.emplace_back();
    run.layout = std::move(layout);
    run.at = pixel(at);
    run.color = color;
    return taken;
}

void SceneOverlay::icon(Vec2 at, toolui::Icon which, float side, Color color) {
    CanvasOp& o = op(CanvasOp::Kind::Icon, color);
    o.p[0] = pixel(at);
    o.radius = std::max(1.0f, side * scale_);
    o.run = std::uint32_t(which);
}

void SceneOverlay::kept(const std::shared_ptr<const Canvas>& part) {
    if (!part) return;
    CanvasOp& o = op(CanvasOp::Kind::Kept, Color::white());
    o.run = std::uint32_t(canvas_->kept.size());
    canvas_->kept.push_back(part);
}

}  // namespace fa::editor
