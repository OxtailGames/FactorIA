// The text of a tool's interface (fa/render/text_layout.h): fonts, layout on top of the engine's shaper (text_shaper.cpp),
// elision, carets and the cache. No GPU.
#include "fa/render/text_layout.h"

#include <algorithm>
#include <array>
#include <atomic>
#include <cmath>
#include <cstring>
#include <fstream>
#include <functional>
#include <limits>
#include <mutex>

#include "fa/core/log.h"
#include "text_shaper.h"

namespace fa::render {
namespace {

constexpr std::uint64_t kMaxFontFileBytes = std::uint64_t(256) << 20;
constexpr char32_t kEllipsis = 0x2026;

// A face and the width its digits take when "tnum" alone does not make them equal (font units, 0 = it does).
struct Face {
    std::shared_ptr<FontFace> font;
    float digit = 0;
};

const hb_feature_t kTabular = {HB_TAG('t', 'n', 'u', 'm'), 1, 0, ~0u};

float digit_width(FontFace& f) {
    hb_buffer_t* buf = hb_buffer_create();
    hb_buffer_add_utf8(buf, "0 1 2 3 4 5 6 7 8 9", -1, 0, -1);  // apart, so no pair of digits kerns
    hb_buffer_guess_segment_properties(buf);
    hb_shape(f.hbFont, buf, &kTabular, 1);
    unsigned n = 0;
    const hb_glyph_info_t* info = hb_buffer_get_glyph_infos(buf, &n);
    const hb_glyph_position_t* pos = hb_buffer_get_glyph_positions(buf, &n);
    hb_position_t lo = std::numeric_limits<hb_position_t>::max(), hi = 0;
    for (unsigned i = 0; i < n; ++i) {
        if (info[i].cluster % 2 != 0) continue;  // a space
        lo = std::min(lo, pos[i].x_advance);
        hi = std::max(hi, pos[i].x_advance);
    }
    hb_buffer_destroy(buf);
    return lo == hi ? 0.0f : float(hi);
}

// Every face a tool loads has a number of its own: what the glyph atlas keys on.
Face adopt_face(std::unique_ptr<FontFace> f) {
    static std::atomic<int> next{1};
    f->id = next.fetch_add(1);
    Face out;
    out.digit = digit_width(*f);
    out.font = std::move(f);
    return out;
}

const Face& embedded_face() {
    static const Face face = adopt_face(load_font_face(std::string()));
    return face;
}

std::uint64_t next_font_id() {
    static std::atomic<std::uint64_t> next{1};
    return next.fetch_add(1);
}

}  // namespace

namespace {

// A face of a UiFont with the name it goes by. A system font's is opened at its first use; the copies of a font share
// it, so it is opened once.
struct FaceSlot {
    std::function<void(FaceSlot&)> open;  // fills `face` and `name`; empty for a face given ready
    std::once_flag once;
    Face face;  // after get(): empty for the bold of a system font that has none
    std::string name;

    const FaceSlot& get() {
        std::call_once(once, [this] {
            if (open) open(*this);
            open = nullptr;
        });
        return *this;
    }
};
using FaceRef = std::shared_ptr<FaceSlot>;

FaceRef ready_face(Face face, std::string name) {
    auto slot = std::make_shared<FaceSlot>();
    slot->face = std::move(face);
    slot->name = std::move(name);
    return slot;
}

}  // namespace

struct UiFont::Impl {
    FaceRef primary;
    FaceRef bold;  // may be null
    std::vector<FaceRef> fallbacks;
    std::uint64_t id = 0;

    const Face& first() const { return primary->get().face; }
    const Face* bold_face() const {
        if (!bold) return nullptr;
        const Face& f = bold->get().face;
        return f.font ? &f : nullptr;
    }
};

struct UiTextAccess {
    static const UiFont::Impl& impl(const UiFont& f) { return *f.impl_; }
    static UiFont font(UiFont::Impl impl) {
        impl.id = next_font_id();
        return UiFont(std::make_shared<const UiFont::Impl>(std::move(impl)));
    }
};

namespace {

Result<UiFont> ui_font(std::unique_ptr<FontFace> face, std::string name) {
    if (!face->ok) return Error{face->error, face->hint};
    UiFont::Impl impl;
    impl.primary = ready_face(adopt_face(std::move(face)), std::move(name));
    return UiTextAccess::font(std::move(impl));
}

std::string utf8_of(const std::filesystem::path& p) {
    const std::u8string u = p.u8string();
    return std::string(u.begin(), u.end());
}

}  // namespace

UiFont::UiFont() {
    static const std::shared_ptr<const Impl> builtin = [] {
        auto impl = std::make_shared<Impl>();
        impl->primary = ready_face(embedded_face(), "builtin");
        impl->id = next_font_id();
        return impl;
    }();
    impl_ = builtin;
}

Result<UiFont> UiFont::engine(const std::string& font) {
    if (font.empty() || font == "builtin") return UiFont();
    return ui_font(load_font_face(font), font);
}

Result<UiFont> UiFont::from_bytes(std::vector<std::uint8_t> bytes, const std::string& name, int face) {
    return ui_font(load_font_face_from_memory(std::move(bytes), name, face), name);
}

namespace {

// A font file read into memory, as a face; the error names the file and says why it cannot be.
Result<std::unique_ptr<FontFace>> read_face(const std::filesystem::path& file, int face) {
    const std::string shown = utf8_of(file);
    const auto refuse = [&](const char* why) {
        return Error{"font file '" + shown + "' " + why, "Name a readable .ttf, .otf or .ttc file."};
    };
    std::error_code ec;
    if (!std::filesystem::is_regular_file(file, ec)) return refuse("does not exist or is not a file");
    const std::uint64_t size = std::filesystem::file_size(file, ec);
    if (ec) return refuse("cannot be read");
    if (size > kMaxFontFileBytes) return refuse("is larger than 256 MB");
    std::vector<std::uint8_t> bytes(static_cast<std::size_t>(size));
    std::ifstream in(file, std::ios::binary);
    if (!in || (size > 0 && !in.read(reinterpret_cast<char*>(bytes.data()), std::streamsize(size))))
        return refuse("cannot be read");
    std::unique_ptr<FontFace> made = load_font_face_from_memory(std::move(bytes), utf8_of(file.filename()), face);
    if (!made->ok) return Error{made->error, made->hint};
    return made;
}

// Opens a face of a system font into `slot`: the file mapped, so that only the pages the engine reads are in memory,
// or read where it cannot be mapped. False, with `why`, when the file holds no usable face.
bool open_system_face(FaceSlot& slot, const SystemFontFile& file, std::string& why) {
    const std::string name = utf8_of(file.file.filename());
    std::unique_ptr<FontFace> face;
    if (auto mapped = MappedFile::open(file.file, kMaxFontFileBytes)) {
        face = load_font_face_mapped(std::move(mapped), name, file.face);
        if (!face->ok) {
            why = face->error;
            return false;
        }
    } else {
        Result<std::unique_ptr<FontFace>> read = read_face(file.file, file.face);
        if (!read) {
            why = read.error().message;
            return false;
        }
        face = std::move(*read);
    }
    slot.face = adopt_face(std::move(face));
    slot.name = name;
    return true;
}

}  // namespace

Result<UiFont> UiFont::from_file(const std::filesystem::path& file, int face) {
    Result<std::unique_ptr<FontFace>> read = read_face(file, face);
    if (!read) return read.error();
    return ui_font(std::move(*read), utf8_of(file.filename()));
}

UiFont UiFont::first_of(const std::vector<SystemFont>& candidates) {
    Impl impl;
    impl.primary = std::make_shared<FaceSlot>();
    impl.bold = std::make_shared<FaceSlot>();
    // The bold file of the candidate the first face came from: written by the first slot, read by the second.
    auto boldFile = std::make_shared<SystemFontFile>();
    impl.primary->open = [candidates, boldFile](FaceSlot& slot) {
        std::string why = "none is known for this platform";
        for (const SystemFont& c : candidates) {
            std::error_code ec;
            if (!std::filesystem::exists(c.regular.file, ec)) {
                why = "none of the expected font files exists";
                continue;
            }
            if (!open_system_face(slot, c.regular, why)) continue;
            *boldFile = c.bold;
            return;
        }
        FA_WARN("render", "no system font ({}): using the embedded font", why);
        slot.face = embedded_face();
        slot.name = "builtin";
    };
    impl.bold->open = [first = impl.primary, boldFile](FaceSlot& slot) {
        first->get();
        std::string why;  // without a bold face the engine thickens the regular one
        if (!boldFile->file.empty()) open_system_face(slot, *boldFile, why);
    };
    return UiTextAccess::font(std::move(impl));
}

UiFont UiFont::system(SystemFontRole role) {
    if (role == SystemFontRole::Monospace) {
        static const UiFont mono = first_of(system_font_candidates(SystemFontRole::Monospace));
        return mono;
    }
    static const UiFont ui = first_of(system_font_candidates(SystemFontRole::Interface));
    return ui;
}

UiFont UiFont::with_bold(const UiFont& bold) const {
    Impl impl = *impl_;
    impl.bold = bold.impl_->primary;
    return UiTextAccess::font(std::move(impl));
}

UiFont UiFont::with_fallback(const UiFont& other) const {
    Impl impl = *impl_;
    impl.fallbacks.push_back(other.impl_->primary);
    impl.fallbacks.insert(impl.fallbacks.end(), other.impl_->fallbacks.begin(), other.impl_->fallbacks.end());
    return UiTextAccess::font(std::move(impl));
}

const std::string& UiFont::name() const { return impl_->primary->get().name; }
bool UiFont::embedded() const { return impl_->first().font == embedded_face().font; }
std::uint64_t UiFont::id() const { return impl_->id; }

bool UiFont::has_glyph(char32_t codePoint) const {
    if (impl_->first().font->has_glyph(codePoint) || embedded_face().font->has_glyph(codePoint)) return true;
    for (const FaceRef& f : impl_->fallbacks)
        if (f->get().face.font->has_glyph(codePoint)) return true;
    return false;
}

UiFontMetrics UiFont::metrics(float size) const {
    const FontFace& f = *impl_->first().font;
    const float scale = stbtt_ScaleForMappingEmToPixels(&f.info, size);
    int ascent = 0, descent = 0, gap = 0;
    stbtt_GetFontVMetrics(&f.info, &ascent, &descent, &gap);
    UiFontMetrics m;
    m.ascent = float(ascent) * scale;
    m.descent = -float(descent) * scale;
    m.lineHeight = m.ascent + m.descent + float(gap) * scale;
    return m;
}

// ---- layout ----------------------------------------------------------------------------------------------------------

namespace {

// A text to shape and the byte of the caller's UTF-8 each of its code points came from.
struct Source {
    std::u32string text;
    std::vector<std::uint32_t> begin, end;  // bytes of each code point
    std::vector<std::uint32_t> grapheme;    // grapheme of each code point, from 0
    std::uint32_t bytes = 0;                // where the caller's text ends

    // Fills `end` and `grapheme` from `text` and `begin`. Code points of one byte position (a tab) are one grapheme.
    void finish() {
        const std::size_t n = text.size();
        end.assign(n, bytes);
        std::uint32_t next = bytes;
        for (std::size_t i = n; i-- > 0;) {
            if (i + 1 < n && begin[i + 1] != begin[i]) next = begin[i + 1];
            end[i] = next;
        }
        grapheme = grapheme_index(text);
        std::uint32_t id = 0, before = 0;
        for (std::size_t i = 0; i < n; ++i) {
            const std::uint32_t g = grapheme[i];
            if (i > 0 && g != before && begin[i] != begin[i - 1]) ++id;
            before = g;
            grapheme[i] = id;
        }
    }
    std::uint32_t byte_of(std::size_t codePoint) const { return codePoint < begin.size() ? begin[codePoint] : bytes; }
};

struct Shaper {
    const UiFont::Impl& font;
    float px;
    bool bold;
    TextDirection direction;
    ShapeExtras extras;
    RichShaping rich;
    std::vector<MarkupAttr> attrs;

    Shaper(const UiFont::Impl& f, float size, const UiTextStyle& style, TextDirection dir)
        : font(f), px(size), bold(style.bold), direction(dir) {
        extras.clusters = true;
        extras.breakWords = true;
        extras.keepIndent = true;
        if (style.tabularFigures) {
            extras.features.push_back(kTabular);
            extras.digitAdvance = [this](FontFace* face) { return digit_of(face) * px / float(face->unitsPerEm); };
        }
        const float spacing = style.letterSpacing;
        if (std::isfinite(spacing) && spacing != 0.0f) {
            extras.letterSpacing = std::clamp(spacing, -px, 1000.0f);
            extras.features.push_back({HB_TAG('l', 'i', 'g', 'a'), 0, 0, ~0u});
            extras.features.push_back({HB_TAG('c', 'l', 'i', 'g'), 0, 0, ~0u});
        }
        if (bold) {
            rich.attrs = &attrs;
            rich.syntheticExtra = std::clamp(px * 0.04f, 0.7f, 6.0f);  // as synthetic_bold_extra
            if (font.bold_face())
                rich.variantFace = [this](FontFace* face, bool, bool, bool& boldDrawn) -> FontFace* {
                    if (face != font.first().font.get()) return nullptr;
                    boldDrawn = true;
                    return font.bold_face()->font.get();
                };
        }
    }
    Shaper(const Shaper&) = delete;  // the closures above point at this object
    Shaper& operator=(const Shaper&) = delete;

    float digit_of(const FontFace* face) const {
        if (face == font.first().font.get()) return font.first().digit;
        // Only a bold style has glyphs of the bold face: nothing else opens it.
        if (const Face* b = bold ? font.bold_face() : nullptr; b && face == b->font.get()) return b->digit;
        for (const FaceRef& f : font.fallbacks)
            if (const Face& other = f->get().face; face == other.font.get()) return other.digit;
        return embedded_face().digit;
    }

    ShapedText shape(std::u32string_view text, float maxWidth) {
        if (bold) {
            MarkupAttr a;
            a.bold = true;
            attrs.assign(text.size(), a);
        }
        const std::size_t count = font.fallbacks.size() + 2;
        const auto chain = [&](std::size_t i) -> FontFace* {
            if (i == 0) return font.first().font.get();
            return i + 1 < count ? font.fallbacks[i - 1]->get().face.font.get() : embedded_face().font.get();
        };
        return shape_text(text, px, maxWidth, count, chain, bold ? &rich : nullptr, WordBreak::Auto, direction,
                          &extras);
    }
    float width(std::u32string_view text) {
        const ShapedText s = shape(text, 0.0f);
        return s.lines.empty() ? 0.0f : s.lines[0].width;
    }
};

// The graphemes of a shaped line, in the order of the text, x from the left end of the line.
std::vector<UiGrapheme> graphemes_of(const Source& src, const ShapedLine& line) {
    std::vector<UiGrapheme> out;
    if (line.end <= line.first) return out;
    const std::uint32_t base = src.grapheme[line.first];
    out.resize(src.grapheme[line.end - 1] - base + 1);
    std::vector<char> placed(out.size(), 0);
    for (std::size_t i = line.first; i < line.end; ++i) {
        UiGrapheme& g = out[src.grapheme[i] - base];
        if (i == line.first || src.grapheme[i] != src.grapheme[i - 1]) g.byteBegin = src.begin[i];
        g.byteEnd = src.end[i];
    }
    for (const ShapedCluster& c : line.clusters) {
        if (c.end <= c.first || c.first < line.first || c.end > line.end) continue;
        const std::uint32_t g0 = src.grapheme[c.first] - base, g1 = src.grapheme[c.end - 1] - base;
        const std::uint32_t k = g1 - g0 + 1;
        const float part = c.advance / float(k);  // a ligature: each of its letters gets an equal share
        for (std::uint32_t j = 0; j < k; ++j) {
            UiGrapheme& g = out[g0 + j];
            const float left = c.x + part * float(c.level & 1 ? k - 1 - j : j);
            const float right = left + part;
            g.left = placed[g0 + j] ? std::min(g.left, left) : left;
            g.right = placed[g0 + j] ? std::max(g.right, right) : right;
            g.level = c.level;
            placed[g0 + j] = 1;
        }
    }
    return out;
}

float leading_edge(const UiGrapheme& g) { return g.level & 1 ? g.right : g.left; }
float trailing_edge(const UiGrapheme& g) { return g.level & 1 ? g.left : g.right; }

// A text cut down to `width` with "…", as one line.
Source elide(const Source& full, const ShapedLine& line, float width, UiTextElide where, Shaper& shaper) {
    const std::vector<UiGrapheme> g = graphemes_of(full, line);
    const std::size_t n = g.size();
    std::vector<std::size_t> start(n + 1, full.text.size());  // first code point of each grapheme
    for (std::size_t i = full.text.size(); i-- > 0;) {
        const std::size_t k = full.grapheme[i];
        if (k < n) start[k] = i;
    }
    const auto w = [&](std::size_t i) { return g[i].right - g[i].left; };
    const float dots = shaper.width(std::u32string_view(&kEllipsis, 1));

    std::size_t head = 0, tail = n;  // graphemes [0, head) and [tail, n) stay
    float used = dots;
    bool placed = false;
    if (where == UiTextElide::Middle) {
        std::size_t sep = n;  // the last path separator that has a name after it
        for (std::size_t i = n; i-- > 1;) {
            const char32_t c = full.text[start[i - 1]];
            if (c == U'/' || c == U'\\') {
                sep = i - 1;
                break;
            }
        }
        if (sep > 0 && sep < n) {
            float name = 0;
            for (std::size_t i = sep; i < n; ++i) name += w(i);
            if (dots + name <= width) {  // the file name whole, and as much of the folders as fits
                tail = sep;
                used += name;
                while (head < tail && used + w(head) <= width) used += w(head++);
                placed = true;
            }
        }
        if (!placed) {
            for (bool more = true; more;) {
                more = false;
                if (tail > head && used + w(tail - 1) <= width) used += w(--tail), more = true;
                if (tail > head && used + w(head) <= width) used += w(head++), more = true;
            }
        }
    } else {
        while (head < n && used + w(head) <= width) used += w(head++);
    }

    for (;;) {
        std::size_t h = head;
        while (h > 0 && full.text[start[h - 1]] == U' ') --h;  // no space before the dots
        const std::size_t headEnd = start[h], tailStart = start[tail];
        Source out;
        out.bytes = full.bytes;
        out.text.assign(full.text, 0, headEnd);
        out.text.push_back(kEllipsis);
        out.text.append(full.text, tailStart, full.text.size() - tailStart);
        out.begin.assign(full.begin.begin(), full.begin.begin() + std::ptrdiff_t(headEnd));
        out.begin.push_back(full.byte_of(headEnd));  // the dots stand for everything that was cut
        out.begin.insert(out.begin.end(), full.begin.begin() + std::ptrdiff_t(tailStart), full.begin.end());
        out.finish();
        if ((head == 0 && tail == n) || shaper.width(out.text) <= width + 0.01f) return out;
        // Shaping the pieces together came out wider than their parts: give up one more.
        if (head > 0 && (where == UiTextElide::End || head >= n - tail))
            --head;
        else
            ++tail;
    }
}

float finite_or(float v, float other) { return std::isfinite(v) ? v : other; }

}  // namespace

// Fills a layout line by line.
struct UiTextBuilder {
    UiTextLayout& out;
    float lineHeight, baseline;

    void add(const Source& src, const ShapedLine& sl) {
        UiTextLine line;
        line.top = lineHeight * float(out.lines_.size());
        line.height = lineHeight;
        line.baseline = baseline;
        line.width = sl.width;
        line.rtl = sl.rtl;
        line.firstGlyph = std::uint32_t(out.glyphs_.size());
        line.firstGrapheme = std::uint32_t(out.graphemes_.size());
        line.firstStop = std::uint32_t(out.stops_.size());

        for (const ShapedCluster& c : sl.clusters) {
            for (std::uint32_t k = c.glyph; k < c.glyph + c.glyphCount; ++k) {
                const ShapedGlyph& g = sl.glyphs[k];
                if (!g.face || g.gid == 0 || c.end <= c.first) continue;  // nobody has the character: nothing to draw
                out.glyphs_.push_back({g.face, g.gid, g.x, line.top + baseline - g.y, src.begin[c.first],
                                       src.end[c.end - 1], c.x, c.advance, g.synth, (c.level & 1) != 0});
            }
        }
        const std::vector<UiGrapheme> gs = graphemes_of(src, sl);
        line.byteBegin = gs.empty() ? src.byte_of(sl.first) : gs.front().byteBegin;
        line.byteEnd = gs.empty() ? line.byteBegin : gs.back().byteEnd;
        out.graphemes_.insert(out.graphemes_.end(), gs.begin(), gs.end());
        if (gs.empty()) {
            out.stops_.push_back({line.byteBegin, 0.0f});
        } else {
            out.stops_.push_back({gs.front().byteBegin, leading_edge(gs.front())});
            for (std::size_t i = 1; i < gs.size(); ++i) {
                const UiGrapheme &p = gs[i - 1], &q = gs[i];
                // Where the direction changes a place in the text has two places on screen: the outer run's wins.
                out.stops_.push_back({q.byteBegin, p.level < q.level ? trailing_edge(p) : leading_edge(q)});
            }
            out.stops_.push_back({gs.back().byteEnd, trailing_edge(gs.back())});
        }
        // The spaces a wrap took off have their places past the line's end (left of it in a right-to-left paragraph),
        // so the caret moves while they are typed. The place after the last one is the next line's start.
        float past = sl.rtl ? 0.0f : sl.width;
        for (std::size_t i = 0; i + 1 < sl.swallowed.size(); ++i) {
            past += sl.rtl ? -sl.swallowed[i].second : sl.swallowed[i].second;
            const std::uint32_t byte = src.byte_of(sl.swallowed[i].first);
            if (byte > out.stops_.back().byte) out.stops_.push_back({byte, past});  // a tab is four spaces, one place
        }
        line.glyphCount = std::uint32_t(out.glyphs_.size()) - line.firstGlyph;
        line.graphemeCount = std::uint32_t(out.graphemes_.size()) - line.firstGrapheme;
        line.stopCount = std::uint32_t(out.stops_.size()) - line.firstStop;
        out.lines_.push_back(line);
    }

    void align(float boxWidth, UiTextAlign alignment) {
        const float span = boxWidth > 0 ? boxWidth : out.width_;
        for (UiTextLine& line : out.lines_) {
            const float room = span - line.width;
            float x = 0;
            if (alignment == UiTextAlign::Center)
                x = room * 0.5f;
            else if ((alignment == UiTextAlign::End) != line.rtl)
                x = room;
            x = std::round(x);
            line.x = x;
            for (std::uint32_t i = line.firstGlyph; i < line.firstGlyph + line.glyphCount; ++i) {
                out.glyphs_[i].x += x;
                out.glyphs_[i].clusterX += x;
            }
            for (std::uint32_t i = line.firstGrapheme; i < line.firstGrapheme + line.graphemeCount; ++i) {
                out.graphemes_[i].left += x;
                out.graphemes_[i].right += x;
            }
            // Only the places of swallowed spaces reach past the line: they stop at the edge of the box.
            const float low = std::min(0.0f, x), high = std::max(span, x + line.width);
            for (std::uint32_t i = line.firstStop; i < line.firstStop + line.stopCount; ++i)
                out.stops_[i].x = std::clamp(out.stops_[i].x + x, low, high);
        }
    }
};

UiTextLayout layout_text(std::string_view utf8, const UiTextStyle& style, const UiTextBox& box) {
    UiTextLayout out;
    if (utf8.size() > UiTextLayout::kMaxTextBytes) {
        std::size_t cut = UiTextLayout::kMaxTextBytes;
        while (cut > 0 && (static_cast<unsigned char>(utf8[cut]) & 0xC0) == 0x80) --cut;
        utf8 = utf8.substr(0, cut);
        out.truncated_ = true;
    }
    const float size = std::clamp(finite_or(style.size, 13.0f), 1.0f, 400.0f);
    const float width = std::clamp(finite_or(box.width, 0.0f), 0.0f, 1.0e7f);
    const bool wrap = box.wrap && width > 0;
    out.size_ = size;
    out.font_ = style.font;

    Source src;
    src.bytes = std::uint32_t(utf8.size());
    src.text = decode_text(utf8, &src.begin);
    if (!box.wrap && box.elide != UiTextElide::None) std::replace(src.text.begin(), src.text.end(), U'\n', U' ');
    src.finish();

    const TextDirection direction = box.direction == UiTextDirection::Rtl   ? TextDirection::Rtl
                                    : box.direction == UiTextDirection::Ltr ? TextDirection::Ltr
                                                                            : TextDirection::Auto;
    Shaper shaper(UiTextAccess::impl(style.font), size, style, direction);
    ShapedText shaped = shaper.shape(src.text, wrap ? width : 0.0f);

    const UiFontMetrics fm = style.font.metrics(size);
    const float spacing = std::clamp(finite_or(style.lineHeight, 0.0f), 0.0f, 10.0f);
    const float lineHeight = std::max(1.0f, std::round(spacing > 0 ? size * spacing : fm.lineHeight));
    const float baseline = std::round((lineHeight - fm.ascent - fm.descent) * 0.5f + fm.ascent);
    UiTextBuilder builder{out, lineHeight, baseline};

    std::size_t lines = shaped.lines.size();
    Source rest;  // the last line, when it is cut down with "…"
    ShapedText restShaped;
    if (wrap && box.maxLines > 0 && lines > std::size_t(box.maxLines)) {
        lines = std::size_t(box.maxLines);
        if (box.elide == UiTextElide::None) {
            out.truncated_ = true;
        } else {
            const std::size_t from = shaped.lines[lines - 1].first;
            Source tail;
            tail.bytes = src.bytes;
            tail.text = src.text.substr(from);
            std::replace(tail.text.begin(), tail.text.end(), U'\n', U' ');
            tail.begin.assign(src.begin.begin() + std::ptrdiff_t(from), src.begin.end());
            tail.finish();
            const ShapedText all = shaper.shape(tail.text, 0.0f);
            // When only line breaks were dropped the text itself fits: the dots go at its end, never in its middle.
            const UiTextElide how = all.lines[0].width <= width + 0.01f ? UiTextElide::End : box.elide;
            rest = elide(tail, all.lines[0], width, how, shaper);
            restShaped = shaper.shape(rest.text, 0.0f);
            out.elided_ = true;
            --lines;
        }
    } else if (!box.wrap && box.elide != UiTextElide::None && width > 0 && !shaped.lines.empty() &&
               shaped.lines[0].width > width + 0.01f) {
        rest = elide(src, shaped.lines[0], width, box.elide, shaper);
        restShaped = shaper.shape(rest.text, 0.0f);
        out.elided_ = true;
        lines = 0;
    }
    if (lines > UiTextLayout::kMaxLines) {
        lines = UiTextLayout::kMaxLines;
        out.truncated_ = true;
    }

    for (std::size_t i = 0; i < lines; ++i) builder.add(src, shaped.lines[i]);
    if (!restShaped.lines.empty()) builder.add(rest, restShaped.lines[0]);

    out.missing_ = std::move(shaped.missing);
    for (const UiTextLine& line : out.lines_) out.width_ = std::max(out.width_, line.width);
    out.height_ = lineHeight * float(out.lines_.size());
    builder.align(width, box.align);
    return out;
}

// ---- carets ----------------------------------------------------------------------------------------------------------

std::size_t UiTextLayout::line_of(std::size_t byte, bool lineEnd) const {
    const auto after = std::upper_bound(lines_.begin(), lines_.end(), byte,
                                        [](std::size_t b, const UiTextLine& l) { return b < l.byteBegin; });
    std::size_t i = after == lines_.begin() ? 0 : std::size_t(after - lines_.begin()) - 1;
    if (lineEnd && i > 0 && lines_[i].byteBegin == byte && lines_[i - 1].byteEnd == byte) --i;
    return i;
}

UiCaret UiTextLayout::caret(std::size_t byte, bool lineEnd) const {
    UiCaret c;
    if (lines_.empty()) return c;
    const std::size_t i = line_of(byte, lineEnd);
    const UiTextLine& line = lines_[i];
    c.line = int(i);
    c.y = line.top;
    c.height = line.height;
    c.x = line.x;
    for (std::uint32_t s = line.firstStop; s < line.firstStop + line.stopCount; ++s) {
        if (stops_[s].byte > byte) break;
        c.x = stops_[s].x;
    }
    return c;
}

UiHit UiTextLayout::byte_at(float x, float y) const {
    UiHit hit;
    if (lines_.empty()) return hit;
    std::size_t i = 0;
    while (i + 1 < lines_.size() && y >= lines_[i + 1].top) ++i;
    const UiTextLine& line = lines_[i];
    hit.line = int(i);
    float best = std::numeric_limits<float>::max();
    for (std::uint32_t s = line.firstStop; s < line.firstStop + line.stopCount; ++s) {
        const float d = std::abs(stops_[s].x - x);
        if (d < best) {
            best = d;
            hit.byte = stops_[s].byte;
        }
    }
    hit.lineEnd = hit.byte == line.byteEnd && i + 1 < lines_.size() && lines_[i + 1].byteBegin == hit.byte;
    return hit;
}

std::vector<Rect> UiTextLayout::selection(std::size_t begin, std::size_t end) const {
    if (begin > end) std::swap(begin, end);
    std::vector<Rect> out;
    if (begin == end) return out;
    std::vector<std::array<float, 2>> spans;
    for (const UiTextLine& line : lines_) {
        if (line.byteBegin >= end) break;
        if (line.byteEnd < begin) continue;
        spans.clear();
        for (std::uint32_t i = line.firstGrapheme; i < line.firstGrapheme + line.graphemeCount; ++i) {
            const UiGrapheme& g = graphemes_[i];
            if (g.byteBegin < end && g.byteEnd > begin) spans.push_back({g.left, g.right});
        }
        if (line.graphemeCount == 0 && line.byteBegin >= begin)
            spans.push_back({line.x, line.x + std::round(size_ * 0.3f)});  // a selected empty line still shows
        std::sort(spans.begin(), spans.end());
        for (std::size_t i = 0; i < spans.size();) {
            const float left = spans[i][0];
            float right = spans[i][1];
            for (++i; i < spans.size() && spans[i][0] <= right + 0.5f; ++i) right = std::max(right, spans[i][1]);
            out.emplace_back(left, line.top, right - left, line.height);
        }
    }
    return out;
}

std::size_t UiTextLayout::next_stop(std::size_t byte) const {
    const auto it = std::upper_bound(stops_.begin(), stops_.end(), byte,
                                     [](std::size_t b, const UiCaretStop& s) { return b < s.byte; });
    if (it != stops_.end()) return it->byte;
    return stops_.empty() ? 0 : stops_.back().byte;
}

std::size_t UiTextLayout::prev_stop(std::size_t byte) const {
    const auto it = std::lower_bound(stops_.begin(), stops_.end(), byte,
                                     [](const UiCaretStop& s, std::size_t b) { return s.byte < b; });
    if (it != stops_.begin()) return (it - 1)->byte;
    return stops_.empty() ? 0 : stops_.front().byte;
}

// ---- cache -----------------------------------------------------------------------------------------------------------

namespace {
template <class T>
void append_raw(std::string& out, const T& v) {
    char raw[sizeof(T)];
    std::memcpy(raw, &v, sizeof(T));
    out.append(raw, sizeof(T));
}
}  // namespace

UiTextCache::UiTextCache(std::size_t maxEntries, std::size_t maxBytes)
    : maxEntries_(std::max<std::size_t>(maxEntries, 1)), maxBytes_(maxBytes) {}

std::shared_ptr<const UiTextLayout> UiTextCache::layout(std::string_view utf8, const UiTextStyle& style,
                                                        const UiTextBox& box) {
    key_.clear();
    append_raw(key_, style.font.id());
    append_raw(key_, style.size);
    append_raw(key_, style.letterSpacing);
    append_raw(key_, style.lineHeight);
    append_raw(key_, box.width);
    append_raw(key_, box.maxLines);
    const std::uint8_t flags[6] = {std::uint8_t(style.bold),    std::uint8_t(style.tabularFigures),
                                   std::uint8_t(box.wrap),      std::uint8_t(box.elide),
                                   std::uint8_t(box.direction), std::uint8_t(box.align)};
    append_raw(key_, flags);
    key_.append(utf8.substr(0, UiTextLayout::kMaxTextBytes + 4));  // past the limit two texts draw the same
    if (const auto it = entries_.find(key_); it != entries_.end()) {
        ++hits_;
        it->second.frame = frame_;
        return it->second.layout;
    }
    auto made = std::make_shared<const UiTextLayout>(layout_text(utf8, style, box));
    ++shaped_;
    Entry e;
    e.layout = made;
    e.frame = frame_;
    e.bytes = key_.size() + sizeof(UiTextLayout) + made->glyphs().size() * sizeof(UiGlyph) +
              made->graphemes().size() * sizeof(UiGrapheme) + made->stops().size() * sizeof(UiCaretStop) +
              made->lines().size() * sizeof(UiTextLine);
    // A client that never calls begin_frame, or one frame far past the limits: start over.
    if (entries_.size() >= maxEntries_ * 4 || bytes_ + e.bytes > maxBytes_ * 4) clear();
    bytes_ += e.bytes;
    entries_.emplace(key_, std::move(e));
    return made;
}

void UiTextCache::begin_frame() {
    if (entries_.size() > maxEntries_ || bytes_ > maxBytes_) {
        for (auto it = entries_.begin(); it != entries_.end();) {
            if (it->second.frame < frame_) {
                bytes_ -= it->second.bytes;
                it = entries_.erase(it);
            } else {
                ++it;
            }
        }
    }
    ++frame_;
}

void UiTextCache::clear() {
    entries_.clear();
    bytes_ = 0;
}

}  // namespace fa::render
