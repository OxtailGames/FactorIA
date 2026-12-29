// Markdown read into blocks for the reader widget (widgets/markdown.h, docs/design/TOOLUI_WIDGETS.md). Pure data and
// thread safe: a host parses a large page off its thread. The text is not trusted: its size, its blocks, the length of
// one block, how deep markup nests and the columns of a table are all bounded, and it is read in one pass.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

namespace fa::toolui {

struct MarkdownLimits {
    std::size_t bytes = std::size_t(8) << 20;  // of the source read; the rest is left out, and said
    std::size_t blocks = 200000;
    std::size_t blockBytes = 4000;  // a longer paragraph goes on in another block
    std::size_t codeLines = 40;     // of one block of code: longer code goes on in another
    std::size_t spans = 128;        // of one block: past them the rest is plain
    std::size_t columns = 16;       // of a table
    int depth = 5;                  // of nested lists
};

enum class MarkdownKind : std::uint8_t { Paragraph, Heading, Item, Code, Row, Rule, Notice };

inline constexpr std::uint8_t kMarkdownBold = 1, kMarkdownItalic = 2, kMarkdownCode = 4, kMarkdownLink = 8;
inline constexpr std::uint32_t kNoMarkdownIndex = 0xFFFFFFFFu;

struct MarkdownSpan {
    std::uint32_t begin = 0, end = 0;  // bytes of MarkdownBlock::text
    std::uint8_t style = 0;
    std::uint32_t link = kNoMarkdownIndex;  // MarkdownDoc::link()
};

struct MarkdownBlock {
    MarkdownKind kind = MarkdownKind::Paragraph;
    std::uint8_t level = 0;            // Heading: 1 to 6. Item and what goes on in one: how deep the list is
    bool quote = false;                // a block quote
    bool continued = false;            // it goes on from the block before
    bool header = false;               // Row: the first row of its table
    std::uint32_t group = 0;           // Code: which code. Row: which table
    std::string text;                  // what is shown (Code: its lines; Row: the cells one after another)
    std::vector<MarkdownSpan> spans;   // in order, apart
    std::vector<std::uint32_t> cells;  // Row: where each cell starts in `text`
    std::string marker;                // Item: "\xE2\x80\xA2" or "3."
    std::string language;              // Code: what the fence says
};

struct MarkdownTable {
    std::vector<std::uint16_t> width;  // of each column, in characters (at most 60)
};

struct MarkdownHeading {
    std::uint32_t block = 0;
    std::uint8_t level = 1;
    std::string text, anchor;
};

struct MarkdownMatch {
    std::uint32_t block = 0, begin = 0, end = 0;  // bytes of the block's text
    friend bool operator==(const MarkdownMatch&, const MarkdownMatch&) = default;
};

class MarkdownDoc {
public:
    static std::shared_ptr<const MarkdownDoc> parse(std::string_view source, const MarkdownLimits& limits = {});

    const std::vector<MarkdownBlock>& blocks() const { return blocks_; }
    std::string_view link(std::uint32_t i) const {
        return i < links_.size() ? std::string_view(links_[i]) : std::string_view();
    }
    // The whole of a fenced code (what Copy takes).
    std::string_view code(std::uint32_t i) const {
        return i < codes_.size() ? std::string_view(codes_[i]) : std::string_view();
    }
    const MarkdownTable& table(std::uint32_t i) const { return tables_[i]; }
    const std::vector<MarkdownHeading>& headings() const { return headings_; }
    // The block of the heading of that anchor (markdown_slug).
    std::optional<std::uint32_t> anchor(std::string_view slug) const;
    // Where `query` is, not told apart by the case of ASCII letters; at most `most`.
    std::vector<MarkdownMatch> find(std::string_view query, std::size_t most = 1000) const;
    bool cut() const { return cut_; }         // the source went past a limit
    std::uint64_t id() const { return id_; }  // another for every parse

private:
    friend struct MarkdownReader;
    std::vector<MarkdownBlock> blocks_;
    std::vector<std::string> links_, codes_;
    std::vector<MarkdownTable> tables_;
    std::vector<MarkdownHeading> headings_;
    bool cut_ = false;
    std::uint64_t id_ = 0;
};

// The anchor GitHub gives a heading: lower case, spaces as "-", other punctuation left out.
std::string markdown_slug(std::string_view heading);

}  // namespace fa::toolui
