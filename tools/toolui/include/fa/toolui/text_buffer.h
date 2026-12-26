// The text of an editor of several lines as lines of bytes (docs/design/TOOLUI_TEXT.md): a file is kept as it was, with
// its BOM, its line ends and whatever is not UTF-8, and a change costs what the lines it touches cost, not the file.
// Positions are BYTE offsets into the text without the BOM. Nothing here draws.
#pragma once

#include <cstddef>
#include <cstdint>
#include <deque>
#include <string>
#include <string_view>
#include <vector>

namespace fa::toolui {

// Which object this is, among all the process has made: a copy is another one, a move takes it along. For what is kept
// of a text outside it, since another may come to stand at the same address.
class TextIdentity {
public:
    TextIdentity();
    TextIdentity(const TextIdentity&) : TextIdentity() {}
    TextIdentity(TextIdentity&&) = default;
    TextIdentity& operator=(const TextIdentity&) { return *this = TextIdentity(); }
    TextIdentity& operator=(TextIdentity&&) = default;
    std::uint64_t value() const { return value_; }

private:
    std::uint64_t value_;
};

// Lines [first, first + removed) became [first, first + added).
struct TextChange {
    std::size_t first = 0, removed = 0, added = 0;
};

class TextBuffer {
public:
    // The most bytes a text may hold. Files of 10 MB are what it is made for.
    static constexpr std::size_t kMaxBytes = std::size_t(64) << 20;
    // The changes kept for changes_since(): a reader further behind takes everything as changed.
    static constexpr std::size_t kMaxChanges = 4096;

    TextBuffer();

    // Replaces everything. A leading UTF-8 BOM is put aside and written back by text(). False, and nothing changes, past
    // kMaxBytes.
    bool set_text(std::string_view bytes);
    std::string text() const;  // the BOM and every byte, exactly
    std::size_t size() const;  // bytes, without the BOM
    bool has_bom() const { return bom_; }
    // "\n", "\r\n" or "\r": the first line end of the text that was set, "\n" when it had none. What Enter writes.
    std::string_view newline() const { return newline_; }

    std::size_t line_count() const;                  // at least 1
    std::string_view line(std::size_t i) const;      // without its end; valid until the next change
    std::string_view line_end(std::size_t i) const;  // "" for the last line
    std::size_t line_start(std::size_t i) const;
    std::size_t line_stop(std::size_t i) const { return line_start(i) + line(i).size(); }  // before the line end
    std::size_t line_of(std::size_t offset) const;  // the line that holds the byte at `offset`
    std::string slice(std::size_t begin, std::size_t end) const;
    std::size_t code_points() const;  // as utf8_next counts them

    // Replaces bytes [begin, end) (clamped to the text) with `with`. False, and nothing changes, past kMaxBytes.
    bool replace(std::size_t begin, std::size_t end, std::string_view with);

    // Grows with every change, and no two texts of the process share one unless one is a copy of the other: what is kept
    // for a revision is good for any buffer that says it.
    std::uint64_t revision() const { return revision_; }
    std::uint64_t id() const { return id_.value(); }  // of this buffer, whatever it holds
    // Bytes slice() and replace() have copied since it was made: what the tests of a command's cost count.
    std::uint64_t copied() const { return copied_; }
    // The changes of lines after revision `since`, oldest first, each in the line numbers of the text it was made in.
    // False when they are no longer kept, or `since` is not a revision this text has had.
    bool changes_since(std::uint64_t since, std::vector<TextChange>& out) const;

private:
    struct Line {
        std::string bytes;  // with its end
        std::uint32_t chars = 0;
    };
    struct Block {
        std::vector<Line> lines;
        std::size_t bytes = 0, chars = 0;
    };
    struct Place {
        std::size_t block = 0, line = 0;  // the line within the block
    };

    void index() const;
    Place place(std::size_t line) const;
    const Line& at(std::size_t line) const;
    void splice_lines(std::size_t first, std::size_t removed, std::vector<Line>& added);
    void log(const TextChange& change);

    std::vector<Block> blocks_;
    // Where each block starts, filled again from the first one that changed when somebody asks.
    mutable std::vector<std::size_t> firstLine_, firstByte_;
    mutable std::size_t indexed_ = 0;  // blocks whose place is known
    std::size_t bytes_ = 0, chars_ = 0, lines_ = 0;
    bool bom_ = false;
    std::string newline_ = "\n";
    std::uint64_t revision_ = 0;
    mutable std::uint64_t copied_ = 0;
    TextIdentity id_;
    std::uint64_t logStart_ = 0;  // the revision before the oldest change kept
    struct Logged {
        TextChange change;
        std::uint64_t revision = 0;  // the one it made
    };
    std::deque<Logged> changes_;
};

}  // namespace fa::toolui
