// The drawing helpers of the toolkit of the developer tools (docs/design/TOOLUI_DRAWING.md): shapes, lines, pictures and
// text quads turned into the triangle lists of render::UiPainter, in three layers. No World, no ImGui, no GPU: a list is
// plain data until a UiPainter draws it.
//
// Every length and position is in PIXELS OF THE FRAMEBUFFER (as the text API's), x to the right and y down from the top
// left corner. DrawList::frame() writes the vertices in display units (pixels / scale), which is what UiPainter and a
// producer of its own, such as the editor's ImGui lists, use.
//
// One frame:
//   list.begin({framebufferWidth, framebufferHeight, scale}, atlas.white());
//   list.set_layer(Layer::Content);
//   list.push_clip(panel);
//   list.rounded_rect(box, Radii(6), theme.color(ColorRole::Raised));
//   ...
//   list.pop_clip();
//   painter.upload(list.frame(), &error);   // then draw inside a window pass, with the same frame
//
// Edges are antialiased by a fringe one pixel wide centred on the outline, so an axis-aligned shape on whole pixels is
// exactly crisp. Input that is not a finite number, or out of range, draws nothing and counts as dropped: nothing asserts.
#pragma once

#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <span>
#include <vector>

#include "fa/core/math.h"
#include "fa/render/ui_painter.h"

namespace fa::toolui {

// A picture of a UiPainter and a point of it that is opaque white: what the solid shapes are drawn with, so that they
// share a draw command with the icons of the same picture (IconAtlas::white()).
struct WhiteTexel {
    std::uint32_t view = 0;
    float u = 0.0f, v = 0.0f;
};

// The radius of each corner of a rounded rectangle. Radii that do not fit are scaled down together, as CSS does.
struct Radii {
    float topLeft = 0.0f, topRight = 0.0f, bottomRight = 0.0f, bottomLeft = 0.0f;

    Radii() = default;
    explicit Radii(float all) : topLeft(all), topRight(all), bottomRight(all), bottomLeft(all) {}
    Radii(float tl, float tr, float br, float bl) : topLeft(tl), topRight(tr), bottomRight(br), bottomLeft(bl) {}
};

// Drawn in this order; a popup goes in Overlay, what floats over everything in Tooltip.
enum class Layer : std::uint8_t { Content, Overlay, Tooltip };
inline constexpr int kLayerCount = 3;

// One glyph of a text as plain data: the same fields as render::UiGlyphQuad (positions in pixels), so the quads of the
// glyph atlas go to DrawList::glyphs as they are.
struct GlyphQuad {
    float x0 = 0, y0 = 0, x1 = 0, y1 = 0;
    float u0 = 0, v0 = 0, u1 = 0, v1 = 0;
    std::uint32_t color = 0xFFFFFFFFu;  // as render::UiVertex::color
    int page = 0;
};

// The size of the window a frame is drawn into.
struct DrawSize {
    int width = 0, height = 0;  // pixels of the framebuffer
    float scale = 1.0f;         // pixels per display unit (the dpi scale)
};

class DrawList {
public:
    // Deterministic work counts, not times: what goes past them is left out and counted.
    static constexpr std::size_t kMaxVertices = std::size_t(1) << 22;  // the UiPainter's own cap, over all layers
    static constexpr std::size_t kMaxPathPoints = 16384;               // of a polyline or a convex fill
    static constexpr std::size_t kMaxPolygonPoints = 2048;             // of a concave fill (ear clipping is quadratic)
    static constexpr std::size_t kMaxCommandVertices = 65536;          // what 16-bit indices reach
    static constexpr float kMaxCoordinate = 1048576.0f;                // pixels, either sign

    // Forgets the last frame and starts one. Layer Content, the clip is the whole window in every layer.
    void begin(const DrawSize& window, const WhiteTexel& white);
    const DrawSize& size() const { return size_; }

    // Where the next shapes go. Each layer has a clip stack of its own, so a popup is not cut by the panel it came from.
    void set_layer(Layer which) { layer_ = which; }
    Layer layer() const { return layer_; }
    // Cuts what follows to `r` and to the clip around it, on whole pixels. An empty result drops everything until its
    // pop_clip(). pop_clip() past the first push does nothing.
    void push_clip(const Rect& r);
    void pop_clip();
    // The clip of the current layer: {0, 0, 0, 0} when nothing can be seen.
    Rect clip() const;
    // Whether something drawn inside `r` could be seen: a widget may skip its work when not.
    bool visible(const Rect& r) const;

    void rect(const Rect& r, Color color);
    void rounded_rect(const Rect& r, const Radii& radii, Color color);
    // A line along the inside of the edge of `r`, `width` pixels wide (1: one pixel of the device at any scale).
    void border(const Rect& r, const Radii& radii, Color color, float width = 1.0f);
    // Centred on the points. On whole pixels, a 1 px line is crisp when its coordinates end in .5 (the middle of a row).
    void line(Vec2 a, Vec2 b, Color color, float width = 1.0f);
    void polyline(std::span<const Vec2> points, Color color, float width = 1.0f, bool closed = false);
    // Many lines of one colour and width at once: every two points are one, `offset` added to each. No fringe at
    // their ends; thousands cost a fraction of as many line() calls.
    void segments(std::span<const Vec2> ends, Vec2 offset, Color color, float width = 1.0f);
    // Many triangles of one colour, every three points one, `offset` added to each. No antialiasing: triangles that
    // share a side show no seam.
    void triangles(std::span<const Vec2> corners, Vec2 offset, Color color);
    void cubic(Vec2 p0, Vec2 p1, Vec2 p2, Vec2 p3, Color color, float width = 1.0f);
    // Radians, 0 to the right, growing clockwise on screen (y is down). A sweep of 2 pi or more is the whole circle.
    void arc(Vec2 center, float radius, float from, float to, Color color, float width = 1.0f);
    void circle(Vec2 center, float radius, Color color);  // filled
    // Four corners in order around, each with its colour, blended across. Its edges are not smoothed.
    void shade(const std::array<Vec2, 4>& corners, const std::array<Color, 4>& colors);
    // A convex outline in either order.
    void fill_convex(std::span<const Vec2> points, Color color);
    // A simple outline that may be concave, in either order. One that crosses itself is drawn as far as it can be.
    void fill_polygon(std::span<const Vec2> points, Color color);

    // A picture in `r`, from uv0 (top left) to uv1 (bottom right), times `tint`. `nearest` for pixel art.
    void image(std::uint32_t view, const Rect& r, Vec2 uv0, Vec2 uv1, Color tint = Color::white(),
               bool nearest = false);
    // A picture of `textureSize` texels whose border of `insets` texels keeps its size (times `insetScale`) while the
    // middle stretches. Insets that do not fit `r` shrink together.
    void nine_slice(std::uint32_t view, Vec2 textureSize, const Rect& r, const EdgeInsets& insets,
                    float insetScale = 1.0f, Color tint = Color::white(), bool nearest = false);
    // Squares of `cell` pixels in two colours from the top left of `r`: what stands behind a picture with transparency.
    // Only the visible cells are made; a huge number of them makes them bigger.
    void checkerboard(const Rect& r, float cell, Color a, Color b);
    // A soft shadow under a box, `blur` pixels wide, moved by `offset`: for what floats (menus, popups, dialogs).
    void shadow(const Rect& r, const Radii& radii, float blur, Vec2 offset, Color color);
    // A textured quad per glyph. `view_of(page)` is the picture of a page (render::UiGlyphAtlas::view). A page that has
    // no picture yet (a text atlas makes it when it is flushed) is remembered: resolve_pages() after the flush.
    template <class Quad, class ViewOf>
    void glyphs(std::span<const Quad> quads, ViewOf&& view_of) {
        for (const Quad& q : quads) {
            textured(view_of(q.page), q.page, Vec2(q.x0, q.y0), Vec2(q.x1, q.y1), Vec2(q.u0, q.v0), Vec2(q.u1, q.v1),
                     q.color, false);
        }
    }
    // Gives the glyphs of pages that had no picture their picture, before frame(). What still has none is not drawn.
    template <class ViewOf>
    void resolve_pages(ViewOf&& view_of) {
        for (LayerData& l : layers_)
            for (const PagedCommand& p : l.paged) l.commands[p.command].view = view_of(p.page);
    }
    // A picture on the quad `corners` (in order around), with the texture coordinate of each: a sprite turned or skewed.
    void image_quad(std::uint32_t view, const std::array<Vec2, 4>& corners, const std::array<Vec2, 4>& uv,
                    Color tint = Color::white(), bool nearest = false);
    // One textured quad from `min` to `max` with a packed colour (as render::UiVertex::color): the glyphs' and icons'.
    void quad(std::uint32_t view, Vec2 min, Vec2 max, Vec2 uv0, Vec2 uv1, std::uint32_t color, bool nearest = false);

    // What the frame draws: the lists of the layers in order, with `others` (ImGui's, say; in display units) placed just
    // above the layer `below`. The pointers stay valid until the next begin().
    const render::UiFrame& frame(std::span<const render::UiDrawList> others = {}, Layer below = Layer::Content);

    // What one layer holds, for tests and tools. Positions of the vertices are in display units (pixels / scale).
    const std::vector<render::UiVertex>& vertices(Layer which) const { return at(which).vertices; }
    const std::vector<std::uint16_t>& indices(Layer which) const { return at(which).indices; }
    const std::vector<render::UiDrawCommand>& commands(Layer which) const { return at(which).commands; }
    std::size_t vertex_count() const;
    std::size_t index_count() const;
    std::size_t command_count() const;
    std::size_t dropped() const { return dropped_; }  // shapes left out: not finite, out of range or past a cap

private:
    struct ClipBox {
        int x0 = 0, y0 = 0, x1 = 0, y1 = 0;
        bool empty() const { return x1 <= x0 || y1 <= y0; }
        bool operator==(const ClipBox&) const = default;
    };
    struct PagedCommand {
        std::size_t command = 0;
        int page = 0;
    };
    struct LayerData {
        std::vector<render::UiVertex> vertices;
        std::vector<std::uint16_t> indices;
        std::vector<render::UiDrawCommand> commands;
        std::vector<ClipBox> clips;   // the stack; the first is the window
        ClipBox lastClip;             // the clip of the last command
        std::size_t firstVertex = 0;  // of the last command
        int lastPage = -1;            // the page the last command waits for a picture of, -1 when it has one
        std::vector<PagedCommand> paged;
    };
    // Room for a shape in the current command (or a new one): the caller writes exactly `vertices` and `indices`.
    struct Span {
        render::UiVertex* v = nullptr;
        std::uint16_t* i = nullptr;
        std::uint16_t base = 0;  // the index of v[0]
        float inverse = 1.0f;    // 1 / scale
    };

    const LayerData& at(Layer which) const { return layers_[std::size_t(which)]; }
    LayerData& current() { return layers_[std::size_t(layer_)]; }
    const ClipBox& top() const { return at(layer_).clips.back(); }
    // False when the box lies outside the clip (nothing to do).
    bool overlaps_clip(float x0, float y0, float x1, float y1) const;
    bool reserve(std::uint32_t view, bool nearest, std::size_t vertexRoom, std::size_t indexRoom, Span& out,
                 int page = -1);
    // quad(), for a picture that may come later: with `view` 0 and a `page` of 0 or more.
    void textured(std::uint32_t view, int page, Vec2 min, Vec2 max, Vec2 uv0, Vec2 uv1, std::uint32_t color,
                  bool nearest);
    void drop() { ++dropped_; }

    void fill_path(std::span<const Vec2> inner, std::span<const Vec2> outer, std::uint32_t color);
    void ring(std::span<const std::span<const Vec2>> paths, std::span<const std::uint32_t> colors, bool fillFirst);
    void stroke(std::vector<Vec2>& points, std::uint32_t color, float width, bool closed);
    void stroke_run(std::size_t first, std::size_t count, std::uint32_t color, float width, bool closed);

    DrawSize size_;
    WhiteTexel white_;
    Layer layer_ = Layer::Content;
    std::array<LayerData, kLayerCount> layers_;
    std::size_t totalVertices_ = 0;
    std::size_t dropped_ = 0;
    // Scratch, so that a shape allocates nothing after the first frames.
    std::vector<Vec2> path_, inner_, outer_;
    std::vector<Vec2> sectionPoints_, sectionAcross_;  // of a stroke: a point and the vector across it
    std::vector<Vec2> ringA_, ringB_, ringC_, ringD_;
    static constexpr int kShadowRings = 7;
    std::array<std::vector<Vec2>, kShadowRings> shadowRings_;
    std::vector<std::uint32_t> ears_, polygonLeft_;
    std::vector<render::UiDrawList> lists_;
    render::UiFrame frame_;
};

}  // namespace fa::toolui
