// The rows of a text of several lines on screen (docs/design/TOOLUI_TEXT.md): where a byte of a line is and what is at
// a point. Only the lines that are asked for are laid out, so what it costs is what is shown. A line of ordinary length
// is one text layout (wrapped or not). A longer one is cut into pieces of so many characters, each laid out on its own
// and placed by its column: a row of a wrapped one is a piece.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/toolui/text_editor.h"
#include "fa/toolui/tree.h"

namespace fa::toolui {

// The pieces of a long line: where each starts, in bytes and in columns. One entry more, for the end.
struct LongLine {
    std::size_t line = 0;
    std::uint64_t revision = 0;
    std::size_t perPiece = 0;
    std::vector<std::size_t> at, column;
    std::size_t pieces() const { return at.size() - 1; }
};

// What is kept from build to build.
struct TextViewCache {
    std::vector<std::shared_ptr<const LongLine>> longLines;  // the few used last
    std::uint64_t counted = 0;                               // long lines gone through (what typing in one costs)
};

class TextView final : public TextRows {
public:
    static constexpr std::size_t kLongLine = 4000;  // bytes
    static constexpr std::size_t kPiece = 256;      // columns of a piece of a long line that does not wrap

    struct Setup {
        render::UiTextStyle style;
        float wrapWidth = 0.0f;  // pixels; 0: no wrap
        float advance = 8.0f;    // of a column
        float rowHeight = 16.0f;
    };

    // `ui`, `editor` and `cache` outlive the view, which lasts one build.
    TextView(Ui& ui, const TextEditor& editor, TextViewCache& cache, const Setup& setup);

    // Shows `composing` in line `line` in place of its bytes [from, to) (what an input method is composing over the
    // selection).
    void splice(std::size_t line, std::size_t from, std::size_t to, std::string_view composing);
    std::size_t spliced_line() const { return spliceLine_; }
    std::size_t spliced_at() const { return spliceAt_; }
    std::size_t spliced_size() const { return composing_; }

    float row_height() const { return setup_.rowHeight; }
    float advance() const { return setup_.advance; }
    bool wraps() const { return setup_.wrapWidth > 0.0f; }
    // What line `i` shows: the text of the buffer, or with the composed text in it.
    std::string_view shown(std::size_t i) const;
    std::size_t rows(std::size_t i) const;
    float height(std::size_t i) const { return float(rows(i)) * setup_.rowHeight; }

    // Of byte `at` of what line `i` shows: the row and the x of the caret before it.
    std::pair<std::size_t, float> place(std::size_t i, std::size_t at) const;
    std::size_t byte_at(std::size_t i, std::size_t row, float x) const;
    std::pair<std::size_t, std::size_t> row_range(std::size_t i, std::size_t row) const;  // bytes of what is shown
    // The ranges of x that cover bytes [from, to) of a row of line `i`, added to `out`. The spaces a wrap swallowed are
    // covered too.
    void cover(std::size_t i, std::size_t row, std::size_t from, std::size_t to,
               std::vector<std::pair<float, float>>& out) const;

    // A layout that draws part of a line, its top left at (x, y) from the top left of the line: bytes [begin, end).
    struct Piece {
        std::shared_ptr<const render::UiTextLayout> layout;
        float x = 0.0f, y = 0.0f;
        std::size_t begin = 0, end = 0;
    };
    // What draws line `i` within [top, bottom) and [left, right) of it.
    void pieces(std::size_t i, float top, float bottom, float left, float right, std::vector<Piece>& out) const;
    float line_width(std::size_t i) const;

    // TextRows: a row is a row on screen, a goal is pixels.
    std::size_t vertical(std::size_t from, std::ptrdiff_t rows, float& goal) const override;
    std::size_t row_begin(std::size_t from) const override;
    std::size_t row_end(std::size_t from) const override;

private:
    bool is_long(std::size_t i) const { return shown(i).size() > kLongLine; }
    const LongLine& long_line(std::size_t i) const;
    std::shared_ptr<const render::UiTextLayout> whole(std::size_t i) const;
    std::shared_ptr<const render::UiTextLayout> piece(const LongLine& line, std::string_view text, std::size_t k) const;
public:
    // Byte `at` of the buffer's line `i` as a byte of what is shown, and back.
    std::size_t to_shown(std::size_t i, std::size_t at) const;
    std::size_t from_shown(std::size_t i, std::size_t at) const;
    std::size_t shaped() const { return shaped_; }  // layouts asked for: what a build costs

private:

    Ui& ui_;
    const TextEditor& editor_;
    TextViewCache& cache_;
    Setup setup_;
    std::size_t spliceLine_ = std::size_t(-1), spliceAt_ = 0, spliceCut_ = 0, composing_ = 0;
    mutable std::size_t shaped_ = 0;
    std::string spliced_;
    mutable std::shared_ptr<const LongLine> composedLong_;
};

}  // namespace fa::toolui
