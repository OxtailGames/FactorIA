// Colour spans of a text (docs/design/TOOLUI_TEXT.md): a tokenizer reads one line at a time, carrying a state from a
// line to the next (inside a comment, inside a string), and only what a change can have altered is read again.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <unordered_map>
#include <vector>

#include <string_view>

#include "fa/toolui/text_buffer.h"

namespace fa::toolui {

// What a piece of text is; the theme gives each a colour (Theme::syntax).
enum class SyntaxRole : std::uint8_t {
    Plain,
    Keyword,
    String,
    Number,
    Comment,
    Type,
    Function,
    Punctuation,
    Count,
};
inline constexpr std::size_t kSyntaxRoles = std::size_t(SyntaxRole::Count);

// Bytes [begin, end) of a line.
struct TextToken {
    std::uint32_t begin = 0, end = 0;
    SyntaxRole role = SyntaxRole::Plain;
};

class TextTokenizer {
public:
    virtual ~TextTokenizer() = default;
    // The spans of `line` (in order, apart; what none covers is plain) and the state the next line starts in. The first
    // line starts in state 0. The same line and state always give the same answer.
    virtual int tokenize(std::string_view line, int state, std::vector<TextToken>& out) const = 0;
};

class TextHighlight {
public:
    // A line longer than this is not tokenized: it is plain, and the state passes through it.
    static constexpr std::size_t kMaxLine = 20000;

    void set_tokenizer(std::shared_ptr<const TextTokenizer> tokenizer);
    const TextTokenizer* tokenizer() const { return tokenizer_.get(); }

    static constexpr std::size_t kSliceBytes = 64 * 1024;  // about a millisecond

    // Brings the states up towards line `i`, reading at most `bytes` more (a line costs its bytes and 64) and taking
    // them off. True when line `i` can be asked for without reading the ones before it.
    bool advance(const TextBuffer& buffer, std::size_t i, std::size_t& bytes);
    // The spans of line `i`, bringing the states up to it first, however far that is. Valid until the next call.
    const std::vector<TextToken>& line(const TextBuffer& buffer, std::size_t i);
    bool in_comment_or_string(const TextBuffer& buffer, std::size_t offset);

    std::uint64_t tokenized() const { return tokenized_; }  // lines read so far (what an update costs)

private:
    void follow(const TextBuffer& buffer);
    void reset(const TextBuffer& buffer);
    int read(const TextBuffer& buffer, std::size_t i, int state, std::vector<TextToken>& out);

    std::shared_ptr<const TextTokenizer> tokenizer_;
    std::vector<int> ends_;  // the state after each line
    // Lines [0, clean_) are right. Lines [dirty_, known_) were right before a change and are again from the first one,
    // at or past dirty_, that ends in the state it ended in.
    std::size_t clean_ = 0, dirty_ = 0, known_ = 0;
    std::uint64_t revision_ = 0;  // of the text the states are of, 0 for none
    std::unordered_map<std::size_t, std::vector<TextToken>> recent_;
    std::uint64_t tokenized_ = 0;
};

}  // namespace fa::toolui
