// What is drawn over the scene's picture: selection outlines, gizmos, colliders, brushes, labels. Written into a canvas
// of the toolkit (fa/toolui/canvas.h), which paints it over the picture. Data only: no window and no GPU is needed.
//
// Positions, sizes and widths are the editor's design points, the ones the pointer and the panels' rectangles are in; the
// canvas gets pixels of its node. One overlay is begun again for every frame and keeps its room: a frame like the one
// before allocates nothing.
#pragma once
#include <array>
#include <cstdint>
#include <memory>
#include <span>
#include <string_view>

#include "fa/core/math.h"
#include "fa/toolui/canvas.h"
#include "fa/toolui/icons.h"

namespace fa::render {
class UiTextLayout;
}

namespace fa::toolui {
class Ui;
}

namespace fa::editor {

class SceneOverlay {
public:
    // `canvas` is emptied and filled by the calls below. `origin` is where its node is (design points), `size` what the
    // node measures (pixels) and `scale` the pixels of a design point. `ui` lays the texts out; without it none are
    // drawn (a test of the shapes alone).
    void begin(toolui::Canvas& canvas, toolui::Ui* ui, Vec2 origin, Vec2 size, float scale);
    // What the picture may draw in: the scene, not the bars around it. Of the whole picture.
    void clip(Vec2 min, Vec2 max);

    // One segment. Segments of one colour and width that follow one another are drawn together.
    void line(Vec2 a, Vec2 b, Color color, float width = 1.0f);
    // A chain of segments with mitred corners.
    void polyline(std::span<const Vec2> points, Color color, float width = 1.0f, bool closed = false);
    void circle(Vec2 centre, float radius, Color color, float width = 1.0f);
    void circle_filled(Vec2 centre, float radius, Color color);
    void rect(Vec2 min, Vec2 max, Color color, float width = 1.0f, float rounding = 0.0f);
    void rect_filled(Vec2 min, Vec2 max, Color color, float rounding = 0.0f);
    void convex_filled(std::span<const Vec2> points, Color color);
    void triangle_filled(Vec2 a, Vec2 b, Vec2 c, Color color);
    void quad(Vec2 a, Vec2 b, Vec2 c, Vec2 d, Color color, float width = 1.0f);
    void quad_filled(Vec2 a, Vec2 b, Vec2 c, Vec2 d, Color color);
    // Triangles with no antialiasing, so those that share a side show no seam. Those of one colour that follow one
    // another are drawn together.
    void triangle_solid(Vec2 a, Vec2 b, Vec2 c, Color color);
    // A picture (a texture's view) on four corners, with the texture coordinate of each.
    void image_quad(std::uint32_t view, const std::array<Vec2, 4>& at, const std::array<Vec2, 4>& uv, Color tint);
    // `at`: the top left of the text. `wrap`: the width its lines break at, 0 = only at '\n'. `size`: of the letters
    // in design points, 0 = text_height(). What it takes.
    // An icon of the toolkit, `side` design points on a side with its corner at `at`.
    void icon(Vec2 at, toolui::Icon which, float side, Color color);
    Vec2 text(Vec2 at, Color color, std::string_view utf8, float wrap = 0.0f, float size = 0.0f);
    Vec2 text_size(std::string_view utf8, float wrap = 0.0f, float size = 0.0f);
    // The size of the letters of text() by default, in design points.
    float text_height() const;
    // A part made once and drawn often (the outlines of a whole world), in this place of the order. Its coordinates are
    // the pixels of the node, as this canvas' own.
    void kept(const std::shared_ptr<const toolui::Canvas>& part);

    // A design point in the node's pixels.
    Vec2 pixel(Vec2 p) const { return {(p.x - origin_.x) * scale_, (p.y - origin_.y) * scale_}; }
    float scale() const { return scale_; }
    // Of the node the picture is drawn in, in design points.
    Vec2 origin() const { return origin_; }
    Vec2 size() const { return canvas_ ? Vec2{canvas_->width / scale_, canvas_->height / scale_} : Vec2{}; }
    toolui::Canvas* canvas() { return canvas_; }

private:
    toolui::CanvasOp& op(toolui::CanvasOp::Kind kind, Color color);
    void path(toolui::CanvasOp::Kind kind, std::span<const Vec2> points, Color color, float width);
    std::shared_ptr<const render::UiTextLayout> lay(std::string_view utf8, float wrap, float size) const;

    toolui::Canvas* canvas_ = nullptr;
    toolui::Ui* ui_ = nullptr;
    Vec2 origin_;
    float scale_ = 1.0f;
};

}  // namespace fa::editor
