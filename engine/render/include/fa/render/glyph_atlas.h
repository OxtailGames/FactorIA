// Draws a UiTextLayout (text_layout.h) with a UiPainter (ui_painter.h): the glyphs are rasterized once into pictures of the
// painter and every letter becomes a textured quad. One thread, the one that draws.
//
// One frame:
//   atlas.begin_frame();                      // old glyphs are only ever dropped here
//   atlas.add(layout, x, y, color, quads);    // as many times as texts; positions in framebuffer pixels
//   atlas.flush(painter);                     // outside any pass: the new glyphs reach the pictures
//   ... a UiDrawCommand per run of quads with one page, its view = atlas.view(quad.page)
//   painter.upload(frame), then draw
// A quad's positions are framebuffer pixels: divide by UiFrame::scaleX / scaleY for a UiVertex.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <unordered_map>
#include <vector>

#include "fa/render/text_layout.h"
#include "fa/render/ui_painter.h"

namespace fa::render {

struct UiGlyphQuad {
    float x0 = 0, y0 = 0, x1 = 0, y1 = 0;  // framebuffer pixels, top left to bottom right
    float u0 = 0, v0 = 0, u1 = 0, v1 = 0;
    std::uint32_t color = 0xFFFFFFFFu;  // as UiVertex::color
    int page = 0;
};

// The colour of the characters in the bytes [begin, end) of a layout's text (syntax highlighting). Spans are sorted by
// `begin` and do not overlap. They are applied to the quads, after shaping: a span never changes a glyph or a position.
// A ligature that a boundary runs through (two letters drawn by one glyph) is cut at the boundary between its letters,
// each slice in its letter's colour.
struct UiColorSpan {
    std::size_t begin = 0, end = 0;
    std::uint32_t color = 0xFFFFFFFFu;
};

class UiGlyphAtlas {
public:
    struct Options {
        // Pixels a side of one picture, small so that a tool pays for what its text needs. A glyph of a page's size or
        // more is not drawn.
        int pageSize = 512;
        int maxPages = 32;  // pictures are added as they are needed, never resized
        // Where between two pixels a glyph may start: 1 = on whole pixels (spacing turns uneven at 13 px), 3 = thirds
        // (as good as finer steps to the eye). The baseline is always on a whole pixel.
        int subpixelPhases = 3;
        // Keeps a copy of every page in memory, for pixels(). Off, a glyph's pixels are let go once flush() has
        // written them.
        bool keepPixels = false;
    };

    UiGlyphAtlas() : UiGlyphAtlas(Options{}) {}
    explicit UiGlyphAtlas(const Options& options);

    // Once per frame, before the first add(). Never drops a glyph at any other time, so a frame's quads stay right.
    void begin_frame();
    // Appends the quads of `layout` with its top left corner at (x, y). `clip` (framebuffer pixels, optional) skips the
    // lines wholly outside it; cutting a line in half is the scissor's work.
    void add(const UiTextLayout& layout, float x, float y, std::uint32_t color, std::vector<UiGlyphQuad>& out,
             const std::vector<UiColorSpan>* spans = nullptr, const Rect* clip = nullptr);
    // Makes the pictures that are new and writes what changed. False with `error` when the painter refuses.
    bool flush(UiPainter& painter, std::string* error = nullptr);
    std::uint32_t view(int page) const;  // UiTexture::view of a page; 0 before its first flush
    // The graphics device was lost or the painter replaced: the pictures are forgotten (not freed) and so is every
    // glyph, to be drawn again by the next add().
    void device_lost();
    // Frees the pictures (before the painter goes).
    void release(UiPainter& painter);

    int pages() const { return int(pages_.size()); }
    std::size_t glyphs() const { return glyphs_.size(); }
    std::uint64_t rasterized() const { return rasterized_; }  // glyphs drawn into a page since the atlas exists
    std::uint64_t dropped() const { return dropped_; }        // left out for lack of room (not those no page holds)
    // The pixels of a page (pageSize x pageSize RGBA8, white, coverage in alpha) of an atlas with Options::keepPixels:
    // tests without a GPU. Empty without it.
    const std::vector<std::uint8_t>& pixels(int page) const { return pages_[std::size_t(page)].rgba; }
    const Options& options() const { return options_; }

private:
    struct Shelf {
        int y = 0, height = 0, x = 0;  // x = where the next glyph goes
    };
    struct Page {
        std::vector<std::uint8_t> rgba;  // only with keepPixels
        std::vector<Shelf> shelves;      // top to bottom
        int used = 0;                    // rows taken by shelves
        UiTexture texture;
    };
    struct Glyph {
        int page = -1;  // -1: nothing to draw (a space)
        int x = 0, y = 0, width = 0, height = 0;
        int left = 0, top = 0;  // from the pen to the bitmap
        std::uint64_t frame = 0;
        int cellWidth = 0, cellHeight = 0;  // the bitmap and the clear edge written with it
        std::vector<std::uint8_t> cell;     // RGBA8, until flush() has written it
    };
    struct Key {
        std::uint64_t face_gid;
        std::uint32_t size;
        std::uint8_t phase, synth;
        bool operator==(const Key&) const = default;
    };
    struct KeyHash {
        std::size_t operator()(const Key& k) const {
            std::uint64_t h = k.face_gid * 0x9E3779B97F4A7C15ull;
            h ^= (std::uint64_t(k.size) << 8) + (std::uint64_t(k.phase) << 1) + k.synth;
            return std::size_t(h * 0x9E3779B97F4A7C15ull >> 16);
        }
    };

    const Glyph* glyph(const UiGlyph& g, float size, int phase);
    bool place(int width, int height, int& page, int& x, int& y);
    bool evict(std::uint64_t unusedSince);
    void clear_glyphs();

    Options options_;
    std::vector<Page> pages_;
    std::unordered_map<Key, Glyph, KeyHash> glyphs_;
    std::vector<Key> unwritten_;  // the glyphs with a cell for flush()
    std::vector<std::uint8_t> scratch_;
    std::uint64_t frame_ = 1, rasterized_ = 0, dropped_ = 0, droppedBefore_ = 0;
    std::uint64_t clearedAt_ = 0, clearNotBefore_ = 0;  // frames: when every glyph went, and when they may again
    bool missedBefore_ = false;
};

}  // namespace fa::render
