// The glyph atlas of the text screen (render.screen.mode "text", fa/render/screen.h): the glyphs of the charset, then the four edge glyphs when the
// edges are on, each in a cell of the screen's own size, drawn on the CPU from the font with rasterize_text. No GPU here: the renderer uploads the
// image (renderer_screen.cpp) only while the mode is on.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/types.h"
#include "fa/render/screen.h"

namespace fa::render {

// The cell a font draws in when render.screen.text.cellWidth / cellHeight are 0: the pixel font's 8 x 8 grid, 8 x 16 for the others.
struct TextCell {
    int w = 8, h = 8;
};
TextCell text_font_cell(const std::string& font);
// The cell size of `t`: its own sizes, the font's where they are 0, both clamped to kTextMinCell..kTextMaxCell.
TextCell text_cell_of(const TextScreenSettings& t);

// The slots of the atlas: the charset's glyphs, then (with edges) | / - \ in the order of TextEdge.
struct TextAtlas {
    int cellW = 0, cellH = 0;
    int glyphs = 0;                  // the charset's glyphs
    int slots = 0;                   // glyphs + (edges ? kTextEdgeCount : 0)
    int perRow = 1;                  // glyphs across the image
    int width = 0, height = 0;       // the image in texels
    std::vector<std::uint8_t> rgba;  // width * height * 4: the glyph's coverage in r, g and b, 255 in a
    // What the image was made from: another value makes it again.
    std::string font, charset;
    bool edges = false;
    bool same_as(const TextScreenSettings& t, const TextCell& cell) const;
};

// Draws the atlas of `t`. An unreadable font is an error that names it; a charset past kTextMaxGlyphs or an empty one is an error too (the
// settings parser has refused both already: this is the guard of a caller that did not parse).
Result<TextAtlas> build_text_atlas(const TextScreenSettings& t);

}  // namespace fa::render
