// The glyph atlas of UiPainter clients (fa/render/glyph_atlas.h). Glyphs are rasterized by the engine's own font code
// (font_internal.h) into cells that flush() writes to the painter's pictures and then lets go.
#include "fa/render/glyph_atlas.h"

#include <algorithm>
#include <cmath>
#include <cstring>

#include "fa/core/log.h"
#include "font_internal.h"

namespace fa::render {
namespace {

constexpr std::uint64_t kKeepFrames = 60;  // a full atlas drops what no frame asked for in this many

// The colour of the byte at `byte`.
std::uint32_t color_at(const std::vector<UiColorSpan>* spans, std::size_t byte, std::uint32_t color) {
    if (!spans) return color;
    auto it = std::upper_bound(spans->begin(), spans->end(), byte,
                               [](std::size_t b, const UiColorSpan& s) { return b < s.begin; });
    if (it == spans->begin()) return color;
    --it;
    return byte < it->end ? it->color : color;
}

}  // namespace

UiGlyphAtlas::UiGlyphAtlas(const Options& options) : options_(options) {
    options_.pageSize = std::clamp(options.pageSize, 64, 4096);
    options_.maxPages = std::clamp(options.maxPages, 1, 64);
    options_.subpixelPhases = std::clamp(options.subpixelPhases, 1, 8);
}

void UiGlyphAtlas::begin_frame() {
    const bool failed = dropped_ != droppedBefore_;
    droppedBefore_ = dropped_;
    // A glyph did not fit: everything the last frame did not use goes. Else, when the last page is running out, what has
    // not been used for a while.
    if (failed) {
        const bool freed = evict(frame_);
        // Rows only go whole, and one glyph in use keeps its row. So when nothing went, or what went was not enough,
        // every glyph goes. A frame that misses right after that does not fit by itself: clearing again would only
        // draw the same glyphs again, so it waits.
        if (clearedAt_ != 0 && frame_ == clearedAt_ + 1)
            clearNotBefore_ = frame_ + kKeepFrames;
        else if ((!freed || missedBefore_) && frame_ >= clearNotBefore_)
            clear_glyphs();
    } else if (int(pages_.size()) == options_.maxPages && pages_.back().used > options_.pageSize * 3 / 4 &&
               frame_ > kKeepFrames && frame_ % kKeepFrames == 0)
        evict(frame_ - kKeepFrames);
    missedBefore_ = failed;
    ++frame_;
}

void UiGlyphAtlas::clear_glyphs() {
    glyphs_.clear();
    unwritten_.clear();
    for (Page& page : pages_) {
        page.shelves.clear();
        page.used = 0;
    }
    clearedAt_ = frame_;
}

// Drops the shelves in which no glyph has been used since frame `unusedSince`, and merges the empty ones. True when
// a shelf that held glyphs is empty now.
bool UiGlyphAtlas::evict(std::uint64_t unusedSince) {
    bool freed = false;
    std::vector<std::vector<char>> keep(pages_.size());
    for (std::size_t p = 0; p < pages_.size(); ++p) keep[p].assign(pages_[p].shelves.size(), 0);
    const auto shelf_of = [&](const Glyph& g) {
        const std::vector<Shelf>& shelves = pages_[std::size_t(g.page)].shelves;
        const auto it =
            std::upper_bound(shelves.begin(), shelves.end(), g.y, [](int y, const Shelf& s) { return y < s.y; });
        return std::size_t(it - shelves.begin()) - 1;
    };
    for (const auto& [key, g] : glyphs_)
        if (g.page >= 0 && g.frame >= unusedSince) keep[std::size_t(g.page)][shelf_of(g)] = 1;
    for (auto it = glyphs_.begin(); it != glyphs_.end();) {
        const Glyph& g = it->second;
        const bool gone = g.page < 0 ? g.frame < unusedSince : !keep[std::size_t(g.page)][shelf_of(g)];
        it = gone ? glyphs_.erase(it) : std::next(it);
    }
    for (std::size_t p = 0; p < pages_.size(); ++p) {
        Page& page = pages_[p];
        std::vector<Shelf> shelves;
        bool lastEmpty = false;
        for (std::size_t s = 0; s < page.shelves.size(); ++s) {
            Shelf shelf = page.shelves[s];
            const bool empty = !keep[p][s];
            if (empty) {
                freed = freed || shelf.x > 0;
                shelf.x = 0;
            }
            if (empty && lastEmpty)
                shelves.back().height += shelf.height;
            else
                shelves.push_back(shelf);
            lastEmpty = empty;
        }
        if (lastEmpty) {  // empty rows at the bottom are free rows again
            page.used = shelves.back().y;
            shelves.pop_back();
        }
        page.shelves = std::move(shelves);
    }
    return freed;
}

bool UiGlyphAtlas::place(int width, int height, int& page, int& x, int& y) {
    const int size = options_.pageSize;
    const int w = width + 1, h = height + 1;  // a clear pixel between neighbours
    if (w > size || h > size) return false;
    const auto take = [&](std::size_t p, Shelf& shelf) {
        page = int(p);
        x = shelf.x;
        y = shelf.y;
        shelf.x += w;
    };
    // A shelf of about the glyph's height, then an emptied one cut to size, then a new shelf, then a new page, then any
    // shelf that is tall enough.
    for (std::size_t p = 0; p < pages_.size(); ++p)
        for (Shelf& s : pages_[p].shelves)
            if (s.height >= h && s.height <= h + h / 4 + 2 && s.x + w <= size) return take(p, s), true;
    for (std::size_t p = 0; p < pages_.size(); ++p) {
        std::vector<Shelf>& shelves = pages_[p].shelves;
        for (std::size_t s = 0; s < shelves.size(); ++s) {
            if (shelves[s].x != 0 || shelves[s].height < h) continue;
            const Shelf rest{shelves[s].y + h, shelves[s].height - h, 0};
            shelves[s].height = h;
            if (rest.height > 0) shelves.insert(shelves.begin() + std::ptrdiff_t(s) + 1, rest);
            return take(p, shelves[s]), true;
        }
    }
    for (std::size_t p = 0; p <= pages_.size(); ++p) {
        if (p == pages_.size()) {
            if (int(pages_.size()) >= options_.maxPages) break;
            Page fresh;
            if (options_.keepPixels) {
                fresh.rgba.assign(std::size_t(size) * std::size_t(size) * 4, 0);
                for (std::size_t i = 0; i < fresh.rgba.size(); i += 4) std::memset(&fresh.rgba[i], 0xFF, 3);
            }
            pages_.push_back(std::move(fresh));
        }
        Page& pg = pages_[p];
        if (pg.used + h <= size) {
            pg.shelves.push_back({pg.used, h, 0});
            pg.used += h;
            return take(p, pg.shelves.back()), true;
        }
    }
    for (std::size_t p = 0; p < pages_.size(); ++p)
        for (Shelf& s : pages_[p].shelves)
            if (s.height >= h && s.x + w <= size) return take(p, s), true;
    return false;
}

const UiGlyphAtlas::Glyph* UiGlyphAtlas::glyph(const UiGlyph& g, float size, int phase) {
    const Key key{std::uint64_t(std::uint32_t(g.face->id)) << 32 | g.gid, std::uint32_t(std::lround(size * 16.0f)),
                  std::uint8_t(phase), std::uint8_t(g.synthBold)};
    if (const auto it = glyphs_.find(key); it != glyphs_.end()) {
        it->second.frame = frame_;
        return &it->second;
    }
    const FontFace& face = *g.face;
    const float scale = stbtt_ScaleForMappingEmToPixels(&face.info, size);
    const float shift = float(phase) / float(options_.subpixelPhases);
    const int stbGlyph = face.stb_glyph(g.gid);
    int x0 = 0, y0 = 0, x1 = 0, y1 = 0;
    face.bitmap_box(stbGlyph, scale, shift, x0, y0, x1, y1);
    Glyph made;
    made.frame = frame_;
    const std::int64_t w0 = std::int64_t(x1) - x0, h = std::int64_t(y1) - y0;
    if (w0 > 0 && h > 0) {
        const float extra = g.synthBold ? std::clamp(size * 0.04f, 0.7f, 6.0f) : 0.0f;  // as synthetic_bold_extra
        const std::int64_t w = w0 + std::int64_t(std::ceil(extra));
        // A glyph larger than a page (a damaged font, or a tiny page) is never drawn: it is remembered as having no
        // page, and no room is made for it.
        if (w >= options_.pageSize || h >= options_.pageSize) return &glyphs_.emplace(key, made).first->second;
        if (!place(int(w), int(h), made.page, made.x, made.y)) {
            ++dropped_;
            return nullptr;
        }
        made.width = int(w);
        made.height = int(h);
        made.left = x0;
        made.top = y0;
        scratch_.assign(std::size_t(w) * std::size_t(h), 0);
        face.draw_glyph(scratch_.data(), int(w0), int(h), int(w), scale, shift, stbGlyph);
        if (extra > 0) embolden_bitmap(scratch_.data(), int(w), int(w0), int(w), int(h), extra);
        // The whole cell, its clear edge included: an evicted glyph may have left pixels there.
        made.cellWidth = std::min(int(w) + 1, options_.pageSize - made.x);
        made.cellHeight = std::min(int(h) + 1, options_.pageSize - made.y);
        const std::size_t cellRow = std::size_t(made.cellWidth) * 4;
        made.cell.assign(cellRow * std::size_t(made.cellHeight), 0xFF);
        for (int row = 0; row < made.cellHeight; ++row) {
            std::uint8_t* out = &made.cell[std::size_t(row) * cellRow];
            for (int col = 0; col < made.cellWidth; ++col)
                out[col * 4 + 3] = row < h && col < w ? scratch_[std::size_t(row) * std::size_t(w) + std::size_t(col)]
                                                      : std::uint8_t(0);
        }
        if (options_.keepPixels) {
            Page& page = pages_[std::size_t(made.page)];
            for (int row = 0; row < made.cellHeight; ++row)
                std::memcpy(&page.rgba[(std::size_t(made.y + row) * std::size_t(options_.pageSize) +
                                        std::size_t(made.x)) * 4],
                            &made.cell[std::size_t(row) * cellRow], cellRow);
        }
        unwritten_.push_back(key);
        ++rasterized_;
    }
    return &glyphs_.emplace(key, std::move(made)).first->second;
}

void UiGlyphAtlas::add(const UiTextLayout& layout, float x, float y, std::uint32_t color, std::vector<UiGlyphQuad>& out,
                       const std::vector<UiColorSpan>* spans, const Rect* clip) {
    if (!std::isfinite(x) || !std::isfinite(y)) return;
    const int phases = options_.subpixelPhases;
    const float size = layout.size();
    const float unit = 1.0f / float(options_.pageSize);
    for (const UiTextLine& line : layout.lines()) {
        // Letters reach beyond their line: a line's height of slack on each side.
        if (clip && (y + line.top + line.height * 2.0f < clip->y || y + line.top - line.height > clip->y + clip->h))
            continue;
        for (std::uint32_t i = line.firstGlyph; i < line.firstGlyph + line.glyphCount; ++i) {
            const UiGlyph& g = layout.glyphs()[i];
            const float pen = x + g.x;
            if (clip && (pen - size * 4.0f > clip->x + clip->w || pen + size * 4.0f < clip->x)) continue;
            const double steps = std::floor(double(pen) * phases + 0.5);
            const double whole = std::floor(steps / phases);
            const Glyph* a = glyph(g, size, int(steps - whole * phases));
            if (!a || a->page < 0) continue;
            UiGlyphQuad q;
            q.page = a->page;
            q.x0 = float(whole) + float(a->left);
            q.y0 = std::floor(y + g.y + 0.5f) + float(a->top);
            q.x1 = q.x0 + float(a->width);
            q.y1 = q.y0 + float(a->height);
            q.u0 = float(a->x) * unit;
            q.v0 = float(a->y) * unit;
            q.u1 = float(a->x + a->width) * unit;
            q.v1 = float(a->y + a->height) * unit;
            q.color = color_at(spans, g.byteBegin, color);

            // A span boundary inside a cluster of several letters (a ligature): one slice of the quad per colour. A
            // line's graphemes are in the order of the text, so the cluster's are found by their first byte.
            bool mixed = false;
            const UiGrapheme* first = nullptr;
            const UiGrapheme* last = nullptr;
            if (spans && line.graphemeCount > 0) {
                const UiGrapheme* begin = layout.graphemes().data() + line.firstGrapheme;
                const UiGrapheme* end = begin + line.graphemeCount;
                first = std::lower_bound(begin, end, g.byteBegin,
                                         [](const UiGrapheme& gr, std::uint32_t byte) { return gr.byteBegin < byte; });
                for (last = first; last != end && last->byteBegin < g.byteEnd; ++last)
                    mixed = mixed || color_at(spans, last->byteBegin, color) != q.color;
            }
            if (!mixed) {
                out.push_back(q);
                continue;
            }
            std::vector<const UiGrapheme*> letters;  // of the cluster, left to right
            for (const UiGrapheme* gr = first; gr != last; ++gr) letters.push_back(gr);
            std::sort(letters.begin(), letters.end(),
                      [](const UiGrapheme* l, const UiGrapheme* r) { return l->left < r->left; });
            float from = q.x0;
            for (std::size_t k = 0; k < letters.size(); ++k) {
                // The first and last slices take what overhangs the letters.
                const float to = k + 1 == letters.size()
                                     ? q.x1
                                     : std::clamp(std::floor(x + letters[k + 1]->left + 0.5f), from, q.x1);
                if (to <= from) continue;
                UiGlyphQuad slice = q;
                slice.x0 = from;
                slice.x1 = to;
                slice.u0 = q.u0 + (from - q.x0) * unit;
                slice.u1 = q.u0 + (to - q.x0) * unit;
                slice.color = color_at(spans, letters[k]->byteBegin, color);
                out.push_back(slice);
                from = to;
            }
        }
    }
}

bool UiGlyphAtlas::flush(UiPainter& painter, std::string* error) {
    const int size = options_.pageSize;
    for (Page& page : pages_) {
        if (page.texture.valid()) continue;
        page.texture = painter.make_updatable_texture(size, size, error);
        if (!page.texture.valid()) return false;
    }
    for (const Key& key : unwritten_) {
        const auto it = glyphs_.find(key);
        if (it == glyphs_.end() || it->second.cell.empty()) continue;  // gone since, or written already
        Glyph& g = it->second;
        if (!painter.update_texture(pages_[std::size_t(g.page)].texture, g.x, g.y, g.cellWidth, g.cellHeight,
                                    g.cell.data(), g.cellWidth * 4, error))
            return false;
        std::vector<std::uint8_t>().swap(g.cell);
    }
    unwritten_.clear();
    return true;
}

std::uint32_t UiGlyphAtlas::view(int page) const {
    return page >= 0 && page < int(pages_.size()) ? pages_[std::size_t(page)].texture.view : 0;
}

void UiGlyphAtlas::device_lost() {
    for (Page& page : pages_) {
        page.texture = UiTexture{};
        page.shelves.clear();
        page.used = 0;
        std::fill(page.rgba.begin(), page.rgba.end(), std::uint8_t(0));
        for (std::size_t i = 0; i < page.rgba.size(); i += 4) std::memset(&page.rgba[i], 0xFF, 3);
    }
    glyphs_.clear();
    unwritten_.clear();
}

void UiGlyphAtlas::release(UiPainter& painter) {
    for (Page& page : pages_) painter.destroy_texture(page.texture);
    device_lost();
}

}  // namespace fa::render
