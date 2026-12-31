// Text for a client of UiPainter (ui_painter.h) that draws its own interface: fonts, the layout of a UTF-8 text into
// positioned glyphs with its carets and selection, and a cache of laid out runs. No World, no GPU and no renderer. The
// shaping, the bidirectional algorithm and the line breaking are the very ones of a game's Text (render/src/text_shaper.h).
//
// Every length here is in PIXELS OF THE FRAMEBUFFER: a client multiplies its logical sizes by the window's scale before it
// asks, and divides what it gets back to have display units. x grows to the right and y DOWN from the top left corner of
// the layout. Positions in a text are BYTE offsets into the UTF-8 the caller passed. glyph_atlas.h draws a layout.
#pragma once

#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <memory>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/platform/system_fonts.h"

namespace fa::render {

struct FontFace;  // one parsed font file (engine/render/src/font_internal.h)

// The ascent and descent of a font at a size: from the baseline up to the top of a line and down to its bottom (both
// positive), and the distance between two baselines.
struct UiFontMetrics {
    float ascent = 0, descent = 0, lineHeight = 0;
};

// A font and what stands behind it: its bold face, the fonts that draw the characters it lacks, and the embedded DejaVu
// Sans last (always there). Immutable and cheap to copy; a changed copy is made with with_bold and with_fallback.
class UiFont {
public:
    UiFont();  // the embedded font (DejaVu Sans)

    // A font of the engine, by the name Text.font takes: "" (DejaVu Sans), "builtin:pixel", the other built-in names, or a
    // project .ttf / .otf read through fa::fs. A missing or unreadable font is an error that says what to do.
    static Result<UiFont> engine(const std::string& font);
    // A font file already in memory (.ttf, .otf, or a .ttc collection with the number of the face). `name` names it in errors.
    static Result<UiFont> from_bytes(std::vector<std::uint8_t> bytes, const std::string& name, int face = 0);
    // A font file anywhere on this machine, read once, now. Files over 256 MB are refused.
    static Result<UiFont> from_file(const std::filesystem::path& file, int face = 0);
    // The first of `candidates` whose file can be opened and parsed, with its bold face when that one can too. When none
    // can, the embedded font, and one log line that says so. Never fails. Each face is opened at its first use (not by
    // this call) and its file is mapped, not read, where the platform can: for files nobody writes, as the system's.
    static UiFont first_of(const std::vector<SystemFont>& candidates);
    // first_of(system_font_candidates(role)), loaded once per process.
    static UiFont system(SystemFontRole role);

    // The face a bold style draws. Without one a bold character is thickened by the engine, as Text.bold does.
    UiFont with_bold(const UiFont& bold) const;
    // A font for the characters this one lacks; asked in the order given, before the embedded font.
    UiFont with_fallback(const UiFont& other) const;

    // "builtin" for the embedded font, else the name or file name of the first face.
    const std::string& name() const;
    bool embedded() const;                     // the first face is the embedded DejaVu Sans
    bool has_glyph(char32_t codePoint) const;  // some face of the chain draws it
    UiFontMetrics metrics(float size) const;   // of the first face
    std::uint64_t id() const;                  // two fonts with one id draw the same: what a cache keys on

    struct Impl;

private:
    friend struct UiTextAccess;
    explicit UiFont(std::shared_ptr<const Impl> impl) : impl_(std::move(impl)) {}
    std::shared_ptr<const Impl> impl_;
};

struct UiTextStyle {
    UiFont font;
    float size = 13.0f;           // pixels per em, clamped to 1..400
    bool bold = false;            // the font's bold face, else thickened
    bool tabularFigures = false;  // digits of equal width: OpenType "tnum", else padded to the widest digit
    float letterSpacing = 0.0f;   // pixels after every character (never inside Arabic and other joined scripts)
    float lineHeight = 0.0f;      // distance between baselines as a multiple of size; 0 = the font's own
};

enum class UiTextElide : std::uint8_t { None, End, Middle };  // what "…" replaces when a text does not fit
enum class UiTextDirection : std::uint8_t { Auto, Ltr, Rtl };
enum class UiTextAlign : std::uint8_t { Start, Center, End };  // Start is the right side of a right-to-left paragraph

// Where the text goes.
struct UiTextBox {
    float width = 0.0f;  // pixels; 0 = no limit
    bool wrap = false;   // break lines at `width` (a word wider than it is broken between characters)
    // Without wrap: the text is one line ('\n' counts as a space) cut to `width`. With wrap: the last of maxLines lines.
    // Middle keeps the start and the end, and keeps a path's file name whole when it can. With maxLines, when what is left
    // from the last line on fits `width` with its '\n' as spaces, the "…" goes at its end, with Middle too.
    UiTextElide elide = UiTextElide::None;
    int maxLines = 0;  // with wrap: 0 = every line
    UiTextDirection direction = UiTextDirection::Auto;
    UiTextAlign align = UiTextAlign::Start;  // within `width`, or within the widest line when width is 0
};

struct UiGlyph {
    const FontFace* face = nullptr;
    std::uint32_t gid = 0;
    float x = 0, y = 0;  // the pen: x from the left of the layout, y the baseline from its top
    // The cluster it draws (a letter, a ligature, a base with its marks): its bytes, its left edge and its width.
    std::uint32_t byteBegin = 0, byteEnd = 0;
    float clusterX = 0, clusterWidth = 0;
    bool synthBold = false;
    bool rtl = false;
};

// One grapheme as it stands on its line, in logical order.
struct UiGrapheme {
    float left = 0, right = 0;
    std::uint32_t byteBegin = 0, byteEnd = 0;
    std::uint8_t level = 0;  // bidirectional embedding level: odd = right to left
};

// A place a caret can stand on a line.
struct UiCaretStop {
    std::uint32_t byte = 0;
    float x = 0;
};

struct UiTextLine {
    std::uint32_t byteBegin = 0, byteEnd = 0;  // the text on the line; the spaces a wrap swallowed are past byteEnd,
                                               // with caret stops past the line's end, no further than the box
    float x = 0, top = 0;                      // where the line starts
    float width = 0, height = 0;
    float baseline = 0;                                  // from `top` down
    std::uint32_t firstGlyph = 0, glyphCount = 0;        // left to right on screen
    std::uint32_t firstGrapheme = 0, graphemeCount = 0;  // in the order of the text
    std::uint32_t firstStop = 0, stopCount = 0;          // in the order of the text, bytes ascending
    bool rtl = false;                                    // the paragraph reads right to left
};

struct UiHit {
    std::size_t byte = 0;
    int line = 0;
    bool lineEnd = false;  // the end of a wrapped line whose last byte also starts the next one: pass it to caret()
};

struct UiCaret {
    float x = 0, y = 0, height = 0;  // a vertical bar from (x, y) down
    int line = 0;
};

// A laid out text. Made by layout_text or a UiTextCache; never changes afterwards.
class UiTextLayout {
public:
    float width() const { return width_; }  // the widest line
    float height() const { return height_; }
    const std::vector<UiTextLine>& lines() const { return lines_; }  // at least one
    const std::vector<UiGlyph>& glyphs() const { return glyphs_; }
    const std::vector<UiGrapheme>& graphemes() const { return graphemes_; }
    const std::vector<UiCaretStop>& stops() const { return stops_; }
    bool elided() const { return elided_; }
    // Bytes or lines past a limit were left out: more than kMaxTextBytes, or than maxLines without an elide.
    bool truncated() const { return truncated_; }
    const std::vector<char32_t>& missing() const { return missing_; }  // characters no font has: drawn as nothing
    float size() const { return size_; }                               // pixels per em, as used

    // The caret before the character at `byte`. A byte inside a grapheme counts as its start, one past the end as the end.
    // Where a line wrapped without a space, `lineEnd` picks the end of the upper line instead of the start of the lower.
    UiCaret caret(std::size_t byte, bool lineEnd = false) const;
    float x_of(std::size_t byte) const { return caret(byte).x; }
    // The caret position nearest to a point (a click): the line at `y` (clamped), then the nearest stop to `x`.
    UiHit byte_at(float x, float y) const;
    // The rectangles that cover the bytes [begin, end): one or more per line (bidirectional text splits them).
    std::vector<Rect> selection(std::size_t begin, std::size_t end) const;
    // The next / previous caret position in the order of the text (the same byte at either end).
    std::size_t next_stop(std::size_t byte) const;
    std::size_t prev_stop(std::size_t byte) const;

    // What layout_text reads of one text at most.
    static constexpr std::size_t kMaxTextBytes = std::size_t(1) << 18;
    static constexpr std::size_t kMaxLines = 20000;

private:
    friend struct UiTextBuilder;
    friend UiTextLayout layout_text(std::string_view utf8, const UiTextStyle& style, const UiTextBox& box);
    std::size_t line_of(std::size_t byte, bool lineEnd) const;
    UiFont font_;  // keeps the faces of the glyphs alive
    float size_ = 0, width_ = 0, height_ = 0;
    bool elided_ = false, truncated_ = false;
    std::vector<UiTextLine> lines_;
    std::vector<UiGlyph> glyphs_;
    std::vector<UiGrapheme> graphemes_;
    std::vector<UiCaretStop> stops_;
    std::vector<char32_t> missing_;
};

// Lays `utf8` out. Malformed UTF-8 counts as U+FFFD, a tab is four spaces, other control characters draw nothing. Without
// wrap and elide, every '\n' starts a line. Never fails: a width or size that is not a finite number is taken as unset.
UiTextLayout layout_text(std::string_view utf8, const UiTextStyle& style, const UiTextBox& box = {});

// Laid out texts, kept by (text, style, box): what a frame asks for again is not shaped again. A list of any length costs
// what its visible rows cost, since only what is asked for is laid out. One thread.
class UiTextCache {
public:
    explicit UiTextCache(std::size_t maxEntries = 8192, std::size_t maxBytes = std::size_t(32) << 20);

    std::shared_ptr<const UiTextLayout> layout(std::string_view utf8, const UiTextStyle& style,
                                               const UiTextBox& box = {});
    // Once per frame: when the cache is over a limit, what the last frame did not use is forgotten.
    void begin_frame();
    void clear();

    std::size_t size() const { return entries_.size(); }
    std::uint64_t shaped() const { return shaped_; }  // layouts made since the cache exists
    std::uint64_t hits() const { return hits_; }      // layouts found already made

private:
    struct Entry {
        std::shared_ptr<const UiTextLayout> layout;
        std::uint64_t frame = 0;
        std::size_t bytes = 0;
    };
    std::unordered_map<std::string, Entry> entries_;
    std::string key_;  // reused, so a hit allocates nothing
    std::size_t maxEntries_, maxBytes_;
    std::size_t bytes_ = 0;
    std::uint64_t frame_ = 0, shaped_ = 0, hits_ = 0;
};

}  // namespace fa::render
