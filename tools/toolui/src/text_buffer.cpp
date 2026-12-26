// The lines of a text, in blocks: a change rewrites the lines it touches, and where a line starts is found from the
// blocks (fa/toolui/text_buffer.h).
#include "fa/toolui/text_buffer.h"

#include <algorithm>
#include <atomic>
#include <cstring>
#include <iterator>
#include <utility>

#include "fa/core/utf8.h"

namespace fa::toolui {

namespace {

constexpr std::size_t kBlockLines = 512;  // a block is cut in two past twice this
constexpr std::string_view kBom = "\xEF\xBB\xBF";

std::size_t end_bytes(std::string_view line) {
    if (line.empty()) return 0;
    if (line.back() == '\r') return 1;
    if (line.back() != '\n') return 0;
    return line.size() > 1 && line[line.size() - 2] == '\r' ? 2 : 1;
}

// utf8_length, past the ASCII eight bytes at a time.
std::uint32_t code_points_of(std::string_view line) {
    std::size_t i = 0;
    for (std::uint64_t eight = 0; i + 8 <= line.size(); i += 8) {
        std::memcpy(&eight, line.data() + i, 8);
        if (eight & 0x8080808080808080ull) break;
    }
    return std::uint32_t(i + utf8_length(line.substr(i)));
}

// One count for the revisions and the identities of every buffer; 0 is none.
std::uint64_t next_number() {
    static std::atomic<std::uint64_t> count{0};
    return ++count;
}

// Calls `f` with every line of `text` and its end; the last one has none and may be empty.
template <class F>
void split_lines(std::string_view text, F&& f) {
    std::size_t from = 0;
    // Each of the two is looked for with memchr and only again once it was passed: a paste of megabytes waits for this.
    std::size_t lf = text.find('\n'), cr = text.find('\r');
    while (true) {
        if (lf < from) lf = text.find('\n', from);
        if (cr < from) cr = text.find('\r', from);
        const std::size_t at = std::min(lf, cr);
        if (at == std::string_view::npos) break;
        const std::size_t after = at + (text[at] == '\r' && at + 1 < text.size() && text[at + 1] == '\n' ? 2 : 1);
        f(text.substr(from, after - from));
        from = after;
    }
    f(text.substr(from));
}

}  // namespace

TextIdentity::TextIdentity() : value_(next_number()) {}

TextBuffer::TextBuffer() { set_text({}); }

bool TextBuffer::set_text(std::string_view bytes) {
    const bool bom = bytes.starts_with(kBom);
    if (bom) bytes.remove_prefix(kBom.size());
    if (bytes.size() > kMaxBytes) return false;
    bom_ = bom;
    newline_ = "\n";
    const std::size_t first = bytes.find_first_of("\r\n");
    if (first != std::string_view::npos && bytes[first] == '\r')
        newline_ = first + 1 < bytes.size() && bytes[first + 1] == '\n' ? "\r\n" : "\r";

    blocks_.clear();
    bytes_ = chars_ = lines_ = 0;
    split_lines(bytes, [&](std::string_view line) {
        if (blocks_.empty() || blocks_.back().lines.size() >= kBlockLines) blocks_.emplace_back();
        Block& block = blocks_.back();
        const std::uint32_t chars = code_points_of(line);
        block.lines.push_back({std::string(line), chars});
        block.bytes += line.size();
        block.chars += chars;
        bytes_ += line.size();
        chars_ += chars;
        ++lines_;
    });
    indexed_ = 0;
    revision_ = next_number();
    changes_.clear();
    logStart_ = revision_;
    return true;
}

std::string TextBuffer::text() const {
    std::string out;
    out.reserve(bytes_ + kBom.size());
    if (bom_) out += kBom;
    for (const Block& block : blocks_)
        for (const Line& line : block.lines) out += line.bytes;
    return out;
}

std::size_t TextBuffer::size() const { return bytes_; }
std::size_t TextBuffer::line_count() const { return lines_; }
std::size_t TextBuffer::code_points() const { return chars_; }

void TextBuffer::index() const {
    if (indexed_ >= blocks_.size() && firstLine_.size() == blocks_.size()) return;
    firstLine_.resize(blocks_.size());
    firstByte_.resize(blocks_.size());
    for (std::size_t i = std::min(indexed_, blocks_.size()); i < blocks_.size(); ++i) {
        firstLine_[i] = i == 0 ? 0 : firstLine_[i - 1] + blocks_[i - 1].lines.size();
        firstByte_[i] = i == 0 ? 0 : firstByte_[i - 1] + blocks_[i - 1].bytes;
    }
    indexed_ = blocks_.size();
}

TextBuffer::Place TextBuffer::place(std::size_t line) const {
    index();
    const auto after = std::upper_bound(firstLine_.begin(), firstLine_.end(), line);
    const std::size_t block = std::size_t(after - firstLine_.begin()) - 1;
    return {block, line - firstLine_[block]};
}

const TextBuffer::Line& TextBuffer::at(std::size_t line) const {
    const Place p = place(std::min(line, lines_ - 1));
    return blocks_[p.block].lines[p.line];
}

std::string_view TextBuffer::line(std::size_t i) const {
    const std::string_view all = at(i).bytes;
    return all.substr(0, all.size() - end_bytes(all));
}

std::string_view TextBuffer::line_end(std::size_t i) const {
    const std::string_view all = at(i).bytes;
    return all.substr(all.size() - end_bytes(all));
}

std::size_t TextBuffer::line_start(std::size_t i) const {
    const Place p = place(std::min(i, lines_ - 1));
    std::size_t out = firstByte_[p.block];
    for (std::size_t k = 0; k < p.line; ++k) out += blocks_[p.block].lines[k].bytes.size();
    return out;
}

std::size_t TextBuffer::line_of(std::size_t offset) const {
    if (offset >= bytes_) return lines_ - 1;
    index();
    const auto after = std::upper_bound(firstByte_.begin(), firstByte_.end(), offset);
    const std::size_t block = std::size_t(after - firstByte_.begin()) - 1;
    std::size_t at = firstByte_[block];
    const std::vector<Line>& lines = blocks_[block].lines;
    for (std::size_t k = 0; k < lines.size(); ++k) {
        at += lines[k].bytes.size();
        if (offset < at) return firstLine_[block] + k;
    }
    return lines_ - 1;
}

std::string TextBuffer::slice(std::size_t begin, std::size_t end) const {
    begin = std::min(begin, bytes_);
    end = std::clamp(end, begin, bytes_);
    std::string out;
    if (begin == end) return out;
    out.reserve(end - begin);
    copied_ += end - begin;
    const std::size_t first = line_of(begin);
    std::size_t start = line_start(first);
    Place p = place(first);
    for (; p.block < blocks_.size() && start < end; ++p.block, p.line = 0) {
        const std::vector<Line>& lines = blocks_[p.block].lines;
        for (; p.line < lines.size() && start < end; ++p.line) {
            const std::string& bytes = lines[p.line].bytes;
            const std::size_t from = begin > start ? begin - start : 0;
            const std::size_t to = std::min(bytes.size(), end - start);
            if (to > from) out.append(bytes, from, to - from);
            start += bytes.size();
        }
    }
    return out;
}

bool TextBuffer::replace(std::size_t begin, std::size_t end, std::string_view with) {
    begin = std::min(begin, bytes_);
    end = std::clamp(end, begin, bytes_);
    if (with.size() > kMaxBytes || bytes_ - (end - begin) > kMaxBytes - with.size()) return false;
    if (begin == end && with.empty()) return true;

    const std::size_t home = line_of(begin);
    std::size_t last = line_of(end);
    // A lone "\r" before the change can make one end with a "\n" put after it.
    const std::size_t first = home > 0 && line_end(home - 1) == "\r" ? home - 1 : home;

    std::string joined;
    if (first != home) joined = at(first).bytes;
    joined.append(at(home).bytes, 0, begin - line_start(home));
    joined += with;
    joined.append(at(last).bytes, end - line_start(last), std::string::npos);
    // The lines after that are no longer apart: without an end of its own, or a "\r" before their "\n".
    while (last + 1 < lines_) {
        if (end_bytes(joined) != 0 && !(joined.back() == '\r' && at(last + 1).bytes.starts_with('\n'))) break;
        joined += at(++last).bytes;
    }

    copied_ += joined.size();
    std::vector<Line> added;
    split_lines(joined,
                [&](std::string_view line) { added.push_back({std::string(line), code_points_of(line)}); });
    // Before another line, what ends the joined text is the end of a line, not one more line.
    if (last + 1 < lines_) added.pop_back();
    const TextChange change{first, last - first + 1, added.size()};
    splice_lines(change.first, change.removed, added);
    log(change);
    return true;
}

void TextBuffer::splice_lines(std::size_t first, std::size_t removed, std::vector<Line>& added) {
    const Place p = place(first);
    std::size_t block = p.block;
    std::size_t k = p.line;
    for (std::size_t left = removed; left > 0;) {
        Block& b = blocks_[block];
        const std::size_t here = std::min(left, b.lines.size() - k);
        for (std::size_t i = k; i < k + here; ++i) {
            b.bytes -= b.lines[i].bytes.size();
            b.chars -= b.lines[i].chars;
            bytes_ -= b.lines[i].bytes.size();
            chars_ -= b.lines[i].chars;
        }
        b.lines.erase(b.lines.begin() + std::ptrdiff_t(k), b.lines.begin() + std::ptrdiff_t(k + here));
        left -= here;
        lines_ -= here;
        if (left > 0) {
            ++block;
            k = 0;
        }
    }
    Block& into = blocks_[p.block];
    for (const Line& line : added) {
        into.bytes += line.bytes.size();
        into.chars += line.chars;
        bytes_ += line.bytes.size();
        chars_ += line.chars;
    }
    lines_ += added.size();
    into.lines.insert(into.lines.begin() + std::ptrdiff_t(p.line), std::make_move_iterator(added.begin()),
                      std::make_move_iterator(added.end()));

    // Blocks that were emptied go; one grown too long is cut.
    for (std::size_t i = block + 1; i-- > p.block;)
        if (blocks_[i].lines.empty() && blocks_.size() > 1) blocks_.erase(blocks_.begin() + std::ptrdiff_t(i));
    if (p.block < blocks_.size() && blocks_[p.block].lines.size() > 2 * kBlockLines) {
        std::vector<Line> all = std::move(blocks_[p.block].lines);
        std::vector<Block> pieces;
        for (std::size_t i = 0; i < all.size(); ++i) {
            if (pieces.empty() || pieces.back().lines.size() >= kBlockLines) pieces.emplace_back();
            Block& piece = pieces.back();
            piece.bytes += all[i].bytes.size();
            piece.chars += all[i].chars;
            piece.lines.push_back(std::move(all[i]));
        }
        blocks_.erase(blocks_.begin() + std::ptrdiff_t(p.block));
        blocks_.insert(blocks_.begin() + std::ptrdiff_t(p.block), std::make_move_iterator(pieces.begin()),
                       std::make_move_iterator(pieces.end()));
    }
    indexed_ = std::min(indexed_, p.block);
}

void TextBuffer::log(const TextChange& change) {
    revision_ = next_number();
    changes_.push_back({change, revision_});
    if (changes_.size() > kMaxChanges) {
        logStart_ = changes_.front().revision;
        changes_.pop_front();
    }
}

bool TextBuffer::changes_since(std::uint64_t since, std::vector<TextChange>& out) const {
    out.clear();
    auto from = changes_.begin();
    if (since != logStart_) {
        from = std::lower_bound(changes_.begin(), changes_.end(), since,
                                [](const Logged& l, std::uint64_t r) { return l.revision < r; });
        if (from == changes_.end() || from->revision != since) return false;
        ++from;
    }
    for (; from != changes_.end(); ++from) out.push_back(from->change);
    return true;
}

}  // namespace fa::toolui
