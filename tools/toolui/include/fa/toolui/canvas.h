// What a node draws by itself, for a widget whose picture is not one text: boxes, runs of text and a caret, in pixels of
// the node from its top left, clipped to it (docs/design/TOOLUI_TEXT.md). Data only; a widget takes the colours from the
// theme of the build.
#pragma once

#include <array>
#include <cstdint>
#include <memory>
#include <vector>

#include "fa/core/math.h"
#include "fa/render/glyph_atlas.h"
#include "fa/render/text_layout.h"
#include "fa/toolui/draw_list.h"

namespace fa::toolui {

struct CanvasBox {
    Rect rect;
    Color color;
    float radius = 0.0f;
};

// Four corners in order around, each with its colour, blended across (a gradient, the area under a curve).
struct CanvasQuad {
    std::array<Vec2, 4> at;
    std::array<Color, 4> color;
};

struct CanvasLine {
    std::vector<Vec2> points;
    Color color;
    float width = 1.0f;
};

// What stands behind a colour with transparency: squares of `cell` pixels in two colours.
struct CanvasChecker {
    Rect rect;
    float cell = 1.0f;
    Color a, b;
};

struct CanvasText {
    std::shared_ptr<const render::UiTextLayout> layout;
    Vec2 at;
    Color color;
    std::vector<render::UiColorSpan> spans;  // bytes of the layout's text in another colour
    Rect clip;                               // what of the node it may draw in; empty: all of it
};

// A picture (a texture's view, as DrawList::image takes it) from uv0 to uv1.
struct CanvasImage {
    Rect rect;
    std::uint32_t view = 0;
    Vec2 uv0{0.0f, 0.0f}, uv1{1.0f, 1.0f};
    bool nearest = false;  // pixel art
    Color tint = Color::white();
};

// A picture on a quad of any shape (a rotated sprite): a corner of the texture for each corner of the quad.
struct CanvasImageQuad {
    std::array<Vec2, 4> at{}, uv{};
    std::uint32_t view = 0;
};

// A shape or a text of a picture drawn in order (what a canvas, a graph or a timeline shows: they overlap).
struct CanvasOp {
    // Loop: a closed Path. Fill: a convex area of points. Ring: a circle's outline. ImageQuad: `run` of
    // Canvas::imageQuads, tinted `color`. Kept: `run` of Canvas::kept, drawn whole in this place of the order. Segments:
    // `count` of Canvas::points, every two of them a line (DrawList::segments). Triangles: every three of them a
    // triangle with no antialiasing (DrawList::triangles). Icon: the icon `run` (toolui::Icon), its corner at p[0] and
    // `radius` pixels on a side.
    enum class Kind : std::uint8_t {
        Box,
        Border,
        Line,
        Curve,
        Dot,
        Run,
        Path,
        Loop,
        Fill,
        Ring,
        ImageQuad,
        Kept,
        Segments,
        Triangles,
        Icon
    };
    Kind kind = Kind::Box;
    Color color;
    float radius = 0.0f;      // of a Box or a Border, and of a Dot or a Ring
    float width = 1.0f;       // of a Border, a Line, a Curve, a Path, a Loop or a Ring
    std::array<Vec2, 4> p{};  // Box, Border: corner and size; Line: ends; Curve: the four points; Dot, Ring: the centre
    std::uint32_t run = 0;    // which of runs, imageQuads or kept, or the icon; of a Path, Loop or Fill: its first point
    std::uint32_t count = 0;  // of a Path, Loop, Fill, Segments or Triangles: how many points
};

struct Canvas {
    float width = 0.0f, height = 0.0f;    // the size of the node it was made for: another one asks for a build
    std::vector<CanvasChecker> checkers;  // below everything
    std::vector<CanvasImage> images;      // then these pictures
    std::vector<CanvasOp> ops;            // then these, in their order
    std::vector<CanvasText> runs;         // the texts the ops name
    std::vector<Vec2> points;             // of the Path, Loop, Fill, Segments and Triangles ops
    std::vector<CanvasImageQuad> imageQuads;
    std::vector<std::shared_ptr<const Canvas>> kept;  // of the Kept ops: parts that are made once and drawn often
    Rect clip;                                        // of the node, what the picture may draw in; empty: all of it
    std::vector<CanvasBox> under;                     // below the texts
    std::vector<CanvasQuad> quads;                    // above `under`
    std::vector<CanvasLine> lines;                    // above `quads`
    std::vector<CanvasText> texts;
    std::vector<CanvasBox> over;    // above them
    std::vector<CanvasBox> carets;  // shown while the node's widget has the keyboard, blinking (Ui::caret_visible)
    // A picture drawn first, whole: what stays while what is over it changes (the lines of a plot under its cursor).
    std::shared_ptr<const Canvas> below;
};

}  // namespace fa::toolui
