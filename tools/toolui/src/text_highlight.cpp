// The states between lines, kept up as the text changes (fa/toolui/text_highlight.h).
#include "fa/toolui/text_highlight.h"

#include <algorithm>

namespace fa::toolui {

namespace {
constexpr std::size_t kRecentLines = 2000;  // their spans are kept, a few screens
}

void TextHighlight::set_tokenizer(std::shared_ptr<const TextTokenizer> tokenizer) {
    if (tokenizer == tokenizer_) return;
    tokenizer_ = std::move(tokenizer);
    buffer_ = nullptr;
    recent_.clear();
}

void TextHighlight::reset(const TextBuffer& buffer) {
    ends_.assign(buffer.line_count(), 0);
    clean_ = dirty_ = known_ = 0;
    recent_.clear();
}

void TextHighlight::follow(const TextBuffer& buffer) {
    if (buffer_ == &buffer && revision_ == buffer.revision()) return;
    std::vector<TextChange> changes;
    if (buffer_ != &buffer || !buffer.changes_since(revision_, changes)) {
        reset(buffer);
    } else {
        recent_.clear();
        for (const TextChange& c : changes) {
            if (c.first + c.removed > ends_.size()) {
                reset(buffer);
                break;
            }
            const std::size_t end = c.first + c.removed;
            // Where a place of the old lines is now; one inside what was replaced moves to its end.
            const auto moved = [&](std::size_t at) {
                if (at <= c.first) return at;
                if (at >= end) return at - c.removed + c.added;
                return c.first + c.added;
            };
            // With states still to redo, the old ones only hang together past where the redoing got to.
            const bool stale = clean_ < known_;
            dirty_ = std::max(stale ? moved(std::max(dirty_, clean_)) : 0, c.first + c.added);
            known_ = moved(known_);
            if (c.removed != c.added) {
                ends_.erase(ends_.begin() + std::ptrdiff_t(c.first), ends_.begin() + std::ptrdiff_t(end));
                ends_.insert(ends_.begin() + std::ptrdiff_t(c.first), c.added, 0);
            }
            clean_ = std::min(clean_, c.first);
        }
        if (ends_.size() != buffer.line_count()) reset(buffer);
    }
    buffer_ = &buffer;
    revision_ = buffer.revision();
}

int TextHighlight::read(const TextBuffer& buffer, std::size_t i, int state, std::vector<TextToken>& out) {
    out.clear();
    const std::string_view text = buffer.line(i);
    ++tokenized_;
    if (!tokenizer_ || text.size() > kMaxLine) return state;
    return tokenizer_->tokenize(text, state, out);
}

bool TextHighlight::advance(const TextBuffer& buffer, std::size_t i, std::size_t& bytes) {
    follow(buffer);
    if (!tokenizer_) return true;
    i = std::min(i, buffer.line_count() - 1);
    std::vector<TextToken> spans;
    while (clean_ < i && bytes > 0) {
        const std::size_t at = clean_;
        bytes -= std::min(bytes, buffer.line(at).size() + 64);
        const int state = read(buffer, at, at == 0 ? 0 : ends_[at - 1], spans);
        const bool same = state == ends_[at];
        ends_[at] = state;
        clean_ = at + 1;
        // Past the change, a line that ends as it did: what follows it is right already.
        if (same && at >= dirty_ && at < known_) clean_ = known_;
        known_ = std::max(known_, clean_);
    }
    return clean_ >= i;
}

const std::vector<TextToken>& TextHighlight::line(const TextBuffer& buffer, std::size_t i) {
    static const std::vector<TextToken> kNone;
    std::size_t bytes = std::size_t(-1);
    advance(buffer, i, bytes);
    if (!tokenizer_ || i >= buffer.line_count()) return kNone;
    const auto it = recent_.find(i);
    if (it != recent_.end()) return it->second;
    if (recent_.size() >= kRecentLines) recent_.clear();
    std::vector<TextToken>& kept = recent_[i];
    const int state = read(buffer, i, i == 0 ? 0 : ends_[i - 1], kept);
    if (clean_ == i) {
        const bool same = state == ends_[i];
        ends_[i] = state;
        clean_ = i + 1;
        if (same && i >= dirty_ && i < known_) clean_ = known_;
        known_ = std::max(known_, clean_);
    }
    return kept;
}

bool TextHighlight::in_comment_or_string(const TextBuffer& buffer, std::size_t offset) {
    const std::size_t at = buffer.line_of(offset);
    std::size_t none = 0;
    if (!advance(buffer, at, none)) return false;  // not read that far yet
    const std::size_t in = offset - buffer.line_start(at);
    const std::vector<TextToken>& spans = line(buffer, at);
    return std::any_of(spans.begin(), spans.end(), [in](const TextToken& t) {
        return in >= t.begin && in < t.end && (t.role == SyntaxRole::Comment || t.role == SyntaxRole::String);
    });
}

}  // namespace fa::toolui
