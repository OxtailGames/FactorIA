#include "screen_text.h"

#include <algorithm>
#include <cmath>

#include "fa/core/utf8.h"
#include "fa/render/fonts.h"

namespace fa::render {

TextCell text_font_cell(const std::string& font) {
    TextCell c;
    c.w = 8;
    c.h = font == "builtin:pixel" ? 8 : 16;
    return c;
}

TextCell text_cell_of(const TextScreenSettings& t) {
    const TextCell d = text_font_cell(t.font);
    TextCell c;
    c.w = std::clamp(t.cellWidth > 0 ? t.cellWidth : d.w, kTextMinCell, kTextMaxCell);
    c.h = std::clamp(t.cellHeight > 0 ? t.cellHeight : d.h, kTextMinCell, kTextMaxCell);
    return c;
}

bool TextAtlas::same_as(const TextScreenSettings& t, const TextCell& cell) const {
    return width > 0 && cellW == cell.w && cellH == cell.h && edges == t.edges && font == t.font &&
           charset == t.charset;
}

Result<TextAtlas> build_text_atlas(const TextScreenSettings& t) {
    const std::vector<char32_t> chars = text_charset_glyphs(t.charset);
    if (chars.empty() || chars.size() > std::size_t(kTextMaxGlyphs))
        return make_error("render.screen.text.charset: " + std::to_string(chars.size()) +
                              " glyphs; the text screen draws 1 to " + std::to_string(kTextMaxGlyphs),
                          "give the glyphs from dark to light, e.g. \" .:-=+*#%@\"");
    TextAtlas a;
    const TextCell cell = text_cell_of(t);
    a.cellW = cell.w;
    a.cellH = cell.h;
    a.glyphs = int(chars.size());
    a.edges = t.edges;
    a.font = t.font;
    a.charset = t.charset;
    a.slots = a.glyphs + (t.edges ? kTextEdgeCount : 0);
    a.perRow = std::max(1, std::min(a.slots, kTextAtlasSide / a.cellW));
    const int rows = (a.slots + a.perRow - 1) / a.perRow;
    a.width = a.perRow * a.cellW;
    a.height = rows * a.cellH;
    a.rgba.assign(std::size_t(a.width) * std::size_t(a.height) * 4, 0);
    for (std::size_t i = 3; i < a.rgba.size(); i += 4) a.rgba[i] = 255;

    // The em that fits the cell: the font's ascent plus descent (read on an "M") is never taller than the cell.
    Result<std::vector<TextBitmap>> probe = rasterize_texts({"M"}, t.font, float(a.cellH));
    if (!probe) return make_error("render.screen.text.font: " + probe.error().message, probe.error().hint);
    const float total = probe->front().ascent + probe->front().descent;
    const float fit = total > float(a.cellH) ? float(a.cellH) / total : 1.0f;
    const float em = float(a.cellH) * fit;
    const float ascent = probe->front().ascent * fit, descent = probe->front().descent * fit;
    const int baseY = int(std::lround((float(a.cellH) - (ascent + descent)) * 0.5f + ascent));

    std::vector<char32_t> all = chars;
    if (t.edges) all.insert(all.end(), {U'|', U'/', U'-', U'\\'});
    std::vector<std::string> glyphs(all.size());
    for (std::size_t slot = 0; slot < all.size(); ++slot) utf8_append(glyphs[slot], all[slot]);
    // One load of the font for every glyph.
    Result<std::vector<TextBitmap>> bitmaps = rasterize_texts(glyphs, t.font, em);
    if (!bitmaps) return make_error("render.screen.text.font: " + bitmaps.error().message, bitmaps.error().hint);
    for (std::size_t slot = 0; slot < all.size(); ++slot) {
        const TextBitmap* bmp = &(*bitmaps)[slot];
        if (bmp->width <= 0 || bmp->height <= 0) continue;  // a space
        const int baseX = int(std::lround((float(a.cellW) - bmp->advance) * 0.5f));
        const int x0 = int(slot % std::size_t(a.perRow)) * a.cellW;
        const int y0 = int(slot / std::size_t(a.perRow)) * a.cellH;
        for (int by = 0; by < bmp->height; ++by) {
            const int cy = baseY + by - bmp->originY;
            if (cy < 0 || cy >= a.cellH) continue;
            for (int bx = 0; bx < bmp->width; ++bx) {
                const int cx = baseX + bx - bmp->originX;
                if (cx < 0 || cx >= a.cellW) continue;
                const std::uint8_t v = bmp->coverage[std::size_t(by) * std::size_t(bmp->width) + std::size_t(bx)];
                std::uint8_t* px = &a.rgba[(std::size_t(y0 + cy) * std::size_t(a.width) + std::size_t(x0 + cx)) * 4];
                px[0] = px[1] = px[2] = v;
            }
        }
    }
    return a;
}

}  // namespace fa::render
