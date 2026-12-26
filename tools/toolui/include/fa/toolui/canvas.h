// What a node draws by itself, for a widget whose picture is not one text: boxes, runs of text and a caret, in pixels of
// the node from its top left, clipped to it (docs/design/TOOLUI_TEXT.md). Data only; a widget takes the colours from the
// theme of the build.
#pragma once

#include <array>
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

struct Canvas {
    float width = 0.0f, height = 0.0f;    // the size of the node it was made for: another one asks for a build
    std::vector<CanvasChecker> checkers;  // below everything
    std::vector<CanvasBox> under;         // below the texts
    std::vector<CanvasQuad> quads;        // above `under`
    std::vector<CanvasLine> lines;        // above `quads`
    std::vector<CanvasText> texts;
    std::vector<CanvasBox> over;    // above them
    std::vector<CanvasBox> carets;  // shown while the node's widget has the keyboard, blinking (Ui::caret_visible)
    // A picture drawn first, whole: what stays while what is over it changes (the lines of a plot under its cursor).
    std::shared_ptr<const Canvas> below;
};

}  // namespace fa::toolui
