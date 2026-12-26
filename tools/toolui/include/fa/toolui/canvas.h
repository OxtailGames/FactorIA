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

struct CanvasText {
    std::shared_ptr<const render::UiTextLayout> layout;
    Vec2 at;
    Color color;
    std::vector<render::UiColorSpan> spans;  // bytes of the layout's text in another colour
    Rect clip;                               // what of the node it may draw in; empty: all of it
};

// A shape or a text of a picture drawn in order (what a canvas, a graph or a timeline shows: they overlap).
struct CanvasOp {
    enum class Kind : std::uint8_t { Box, Border, Line, Curve, Dot, Run, Path };
    Kind kind = Kind::Box;
    Color color;
    float radius = 0.0f;      // of a Box or a Border, and of a Dot
    float width = 1.0f;       // of a Border, a Line or a Curve
    std::array<Vec2, 4> p{};  // Box, Border: corner and size; Line: ends; Curve: the four points; Dot: the centre
    std::uint32_t run = 0;    // of a Run: which of Canvas::runs; of a Path: its first point in Canvas::points
    std::uint32_t count = 0;  // of a Path: how many points
};

struct Canvas {
    float width = 0.0f, height = 0.0f;  // the size of the node it was made for: another one asks for a build
    std::vector<CanvasOp> ops;          // drawn first, in their order
    std::vector<CanvasText> runs;       // the texts the ops name
    std::vector<Vec2> points;           // of the Path ops
    std::vector<CanvasBox> under;       // below the texts
    std::vector<CanvasText> texts;
    std::vector<CanvasBox> over;    // above them
    std::vector<CanvasBox> carets;  // shown while the node's widget has the keyboard, blinking (Ui::caret_visible)
};

}  // namespace fa::toolui
