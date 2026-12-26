#include "widgets/text_view.h"

#include <algorithm>
#include <cmath>

#include "fa/core/text_edit.h"

namespace fa::toolui {

namespace {

constexpr std::size_t kLongKept = 8;
constexpr std::size_t kTabColumns = 4;  // as the text layout draws a tab

bool starts_character(char c) { return (static_cast<unsigned char>(c) & 0xC0) != 0x80; }

}  // namespace

TextView::TextView(Ui& ui, const TextEditor& editor, TextViewCache& cache, const Setup& setup)
    : ui_(ui), editor_(editor), cache_(cache), setup_(setup) {}

void TextView::splice(std::size_t line, std::size_t from, std::size_t to, std::string_view composing) {
    const std::string_view text = editor_.buffer().line(line);
    spliceLine_ = line;
    spliceAt_ = std::min(from, text.size());
    spliceCut_ = std::clamp(to, spliceAt_, text.size()) - spliceAt_;
    composing_ = composing.size();
    spliced_.assign(text.substr(0, spliceAt_));
    spliced_ += composing;
    spliced_ += text.substr(spliceAt_ + spliceCut_);
    composedLong_.reset();
}

std::string_view TextView::shown(std::size_t i) const {
    return i == spliceLine_ ? std::string_view(spliced_) : editor_.buffer().line(i);
}

std::size_t TextView::to_shown(std::size_t i, std::size_t at) const {
    if (i != spliceLine_ || at <= spliceAt_) return at;
    return at >= spliceAt_ + spliceCut_ ? at - spliceCut_ + composing_ : spliceAt_ + composing_;
}

std::size_t TextView::from_shown(std::size_t i, std::size_t at) const {
    if (i != spliceLine_ || at <= spliceAt_) return at;
    return at >= spliceAt_ + composing_ ? at - composing_ + spliceCut_ : spliceAt_;
}

std::shared_ptr<const render::UiTextLayout> TextView::whole(std::size_t i) const {
    render::UiTextBox box;
    box.width = setup_.wrapWidth;
    box.wrap = setup_.wrapWidth > 0.0f;
    ++shaped_;
    return ui_.shape(shown(i), setup_.style, box);
}

const LongLine& TextView::long_line(std::size_t i) const {
    const std::size_t perPiece =
        wraps() ? std::size_t(std::max(1.0f, std::floor(setup_.wrapWidth / setup_.advance))) : kPiece;
    const std::uint64_t revision = editor_.buffer().revision();
    const bool composed = i == spliceLine_;
    if (composed) {
        if (composedLong_) return *composedLong_;
    } else {
        for (std::size_t k = 0; k < cache_.longLines.size(); ++k) {
            const LongLine& kept = *cache_.longLines[k];
            if (kept.line == i && kept.revision == revision && kept.perPiece == perPiece) return kept;
        }
    }
    const std::string_view text = shown(i);
    auto made = std::make_shared<LongLine>();
    made->line = i;
    made->revision = revision;
    made->perPiece = perPiece;
    made->at.push_back(0);
    made->column.push_back(0);
    std::size_t column = 0, inPiece = 0;
    for (std::size_t b = 0; b < text.size(); ++b) {
        if (!starts_character(text[b])) continue;
        const std::size_t width = text[b] == '\t' ? kTabColumns : 1;
        if (inPiece >= perPiece) {
            // A piece ends between graphemes: a mark stays with its letter.
            const std::size_t at = text_edit::grapheme_start(text, b);
            if (at == b) {
                made->at.push_back(b);
                made->column.push_back(column);
                inPiece = 0;
            }
        }
        column += width;
        inPiece += width;
    }
    made->at.push_back(text.size());
    made->column.push_back(column);
    ++cache_.counted;
    if (composed) {
        composedLong_ = std::move(made);
        return *composedLong_;
    }
    if (cache_.longLines.size() >= kLongKept) cache_.longLines.erase(cache_.longLines.begin());
    cache_.longLines.push_back(std::move(made));
    return *cache_.longLines.back();
}

std::shared_ptr<const render::UiTextLayout> TextView::piece(const LongLine& line, std::string_view text,
                                                            std::size_t k) const {
    ++shaped_;
    return ui_.shape(text.substr(line.at[k], line.at[k + 1] - line.at[k]), setup_.style);
}

std::size_t TextView::rows(std::size_t i) const {
    if (!wraps()) return 1;
    if (is_long(i)) return std::max<std::size_t>(1, long_line(i).pieces());
    return std::max<std::size_t>(1, whole(i)->lines().size());
}

std::pair<std::size_t, float> TextView::place(std::size_t i, std::size_t at) const {
    const std::string_view text = shown(i);
    at = std::min(at, text.size());
    if (is_long(i)) {
        const LongLine& line = long_line(i);
        const auto found = std::upper_bound(line.at.begin(), line.at.end() - 1, at);
        const std::size_t k = std::size_t(found - line.at.begin()) - 1;
        const float x = piece(line, text, k)->x_of(at - line.at[k]);
        if (wraps()) return {k, x};
        return {0, float(line.column[k]) * setup_.advance + x};
    }
    const render::UiCaret caret = whole(i)->caret(at);
    return {std::size_t(std::max(0, caret.line)), caret.x};
}

std::size_t TextView::byte_at(std::size_t i, std::size_t row, float x) const {
    const std::string_view text = shown(i);
    if (is_long(i)) {
        const LongLine& line = long_line(i);
        std::size_t k = std::min(row, line.pieces() - 1);
        float from = 0.0f;
        if (!wraps()) {
            const std::size_t column = std::size_t(std::max(0.0f, x) / setup_.advance);
            const auto found = std::upper_bound(line.column.begin(), line.column.end() - 1, column);
            k = std::size_t(found - line.column.begin()) - 1;
            from = float(line.column[k]) * setup_.advance;
        }
        const auto layout = piece(line, text, k);
        return line.at[k] + layout->byte_at(x - from, layout->height() * 0.5f).byte;
    }
    const auto layout = whole(i);
    const auto& lines = layout->lines();
    const std::size_t r = std::min(row, lines.size() - 1);
    const std::size_t byte = layout->byte_at(x, lines[r].top + lines[r].height * 0.5f).byte;
    return std::min(byte, text.size());
}

std::pair<std::size_t, std::size_t> TextView::row_range(std::size_t i, std::size_t row) const {
    const std::size_t size = shown(i).size();
    if (!wraps()) return {0, size};
    if (is_long(i)) {
        const LongLine& line = long_line(i);
        const std::size_t k = std::min(row, line.pieces() - 1);
        return {line.at[k], line.at[k + 1]};
    }
    const auto layout = whole(i);
    const auto& lines = layout->lines();
    const std::size_t r = std::min(row, lines.size() - 1);
    return {lines[r].byteBegin, r + 1 < lines.size() ? lines[r + 1].byteBegin : size};
}

void TextView::cover(std::size_t i, std::size_t row, std::size_t from, std::size_t to,
                     std::vector<std::pair<float, float>>& out) const {
    const auto range = row_range(i, row);
    from = std::max(from, range.first);
    to = std::min(to, range.second);
    if (from >= to) return;
    const std::string_view text = shown(i);
    const auto add = [&](const render::UiTextLayout& layout, std::size_t base, float shift, std::size_t a,
                         std::size_t b, float top) {
        for (const Rect& r : layout.selection(a - base, b - base))
            if (std::abs(r.y - top) < setup_.rowHeight * 0.5f) out.push_back({shift + r.x, shift + r.x + r.w});
    };
    if (is_long(i)) {
        const LongLine& line = long_line(i);
        std::size_t k = wraps() ? std::min(row, line.pieces() - 1)
                                : std::size_t(std::upper_bound(line.at.begin(), line.at.end() - 1, from) -
                                              line.at.begin()) -
                                      1;
        for (; k < line.pieces() && line.at[k] < to; ++k) {
            const float shift = wraps() ? 0.0f : float(line.column[k]) * setup_.advance;
            add(*piece(line, text, k), line.at[k], shift, std::max(from, line.at[k]), std::min(to, line.at[k + 1]),
                0.0f);
        }
        return;
    }
    const auto layout = whole(i);
    const auto& lines = layout->lines();
    const std::size_t r = std::min(row, lines.size() - 1);
    add(*layout, 0, 0.0f, from, to, lines[r].top);
    // The spaces a wrap swallowed are past the line's bytes and the layout gives no rectangle for them.
    const std::size_t end = lines[r].byteEnd;
    if (to > end && r + 1 < lines.size()) {
        const std::size_t a = std::max(from, end);
        const float x = lines[r].x + lines[r].width + float(a - end) * setup_.advance;
        const float w = float(to - a) * setup_.advance;
        const float limit = std::max(x, setup_.wrapWidth);
        out.push_back({std::min(x, limit), std::min(x + w, limit)});
    }
}

void TextView::pieces(std::size_t i, float top, float bottom, float left, float right,
                      std::vector<Piece>& out) const {
    const std::string_view text = shown(i);
    if (text.empty()) return;
    if (!is_long(i)) {
        out.push_back({whole(i), 0.0f, 0.0f, 0, text.size()});
        return;
    }
    const LongLine& line = long_line(i);
    std::size_t k = 0;
    if (wraps()) {
        k = std::size_t(std::max(0.0f, std::floor(top / setup_.rowHeight)));
    } else {
        const std::size_t column = std::size_t(std::max(0.0f, left) / setup_.advance);
        const auto found = std::upper_bound(line.column.begin(), line.column.end() - 1, column);
        k = std::size_t(found - line.column.begin()) - 1;
    }
    for (; k < line.pieces(); ++k) {
        const float x = wraps() ? 0.0f : float(line.column[k]) * setup_.advance;
        const float y = wraps() ? float(k) * setup_.rowHeight : 0.0f;
        if (y >= bottom || x >= right) break;
        out.push_back({piece(line, text, k), x, y, line.at[k], line.at[k + 1]});
    }
}

float TextView::line_width(std::size_t i) const {
    if (is_long(i)) {
        const LongLine& line = long_line(i);
        return wraps() ? setup_.wrapWidth : float(line.column.back()) * setup_.advance;
    }
    return whole(i)->width();
}

std::size_t TextView::vertical(std::size_t from, std::ptrdiff_t count, float& goal) const {
    const TextBuffer& buffer = editor_.buffer();
    std::size_t line = buffer.line_of(from);
    const std::size_t start = buffer.line_start(line);
    const std::size_t inLine = std::min(from - start, buffer.line(line).size());
    const auto at = place(line, to_shown(line, inLine));
    std::size_t row = at.first;
    if (goal < 0.0f) goal = at.second;
    // Past the first or the last row the caret goes to the start or the end of the text.
    while (count < 0) {
        if (row > 0) {
            --row;
        } else {
            if (line == 0) return 0;
            --line;
            row = rows(line) - 1;
        }
        ++count;
    }
    while (count > 0) {
        if (row + 1 < rows(line)) {
            ++row;
        } else {
            if (line + 1 >= buffer.line_count()) return buffer.size();
            ++line;
            row = 0;
        }
        --count;
    }
    std::size_t byte = byte_at(line, row, goal);
    const auto range = row_range(line, row);
    // The end of a wrapped row is the start of the next one: stay on this row.
    if (row + 1 < rows(line) && byte >= range.second && byte > range.first)
        byte = text_edit::prev_grapheme(shown(line), range.second);
    return buffer.line_start(line) + from_shown(line, byte);
}

std::size_t TextView::row_begin(std::size_t from) const {
    const TextBuffer& buffer = editor_.buffer();
    const std::size_t line = buffer.line_of(from);
    const std::size_t start = buffer.line_start(line);
    const auto row = place(line, to_shown(line, std::min(from - start, buffer.line(line).size()))).first;
    return start + from_shown(line, row_range(line, row).first);
}

std::size_t TextView::row_end(std::size_t from) const {
    const TextBuffer& buffer = editor_.buffer();
    const std::size_t line = buffer.line_of(from);
    const std::size_t start = buffer.line_start(line);
    const auto row = place(line, to_shown(line, std::min(from - start, buffer.line(line).size()))).first;
    const auto range = row_range(line, row);
    std::size_t end = range.second;
    if (row + 1 < rows(line) && end > range.first) end = text_edit::prev_grapheme(shown(line), end);
    return start + from_shown(line, end);
}

}  // namespace fa::toolui
