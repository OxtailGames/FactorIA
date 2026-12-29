// Markdown read into blocks (fa/toolui/markdown.h).
#include "fa/toolui/markdown.h"

#include <algorithm>
#include <array>
#include <atomic>
#include <unordered_map>

namespace fa::toolui {
namespace {

constexpr std::size_t kNpos = std::string_view::npos;
constexpr std::string_view kBullet = "\xE2\x80\xA2";

bool space(char c) { return c == ' ' || c == '\n'; }
bool digit(char c) { return c >= '0' && c <= '9'; }
bool word(char c) {
    return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || digit(c) || c == '_' ||
           static_cast<unsigned char>(c) >= 0x80;
}
bool punct(char c) {
    const unsigned char u = static_cast<unsigned char>(c);
    return (u > 0x20 && u < 0x7F && !word(c)) || c == '_';
}
std::string_view trim(std::string_view s) {
    while (!s.empty() && s.front() == ' ') s.remove_prefix(1);
    while (!s.empty() && s.back() == ' ') s.remove_suffix(1);
    return s;
}
// The end of the first `bytes` of `s` at most, at a space when one is near, else between two characters.
std::size_t cut_at(std::string_view s, std::size_t bytes) {
    if (s.size() <= bytes) return s.size();
    const std::size_t at = s.rfind(' ', bytes);
    if (at != kNpos && at > bytes / 2) return at + 1;
    std::size_t end = bytes;
    while (end > 0 && (static_cast<unsigned char>(s[end]) & 0xC0) == 0x80) --end;
    return end ? end : bytes;
}
std::size_t characters(std::string_view s) {
    std::size_t n = 0;
    for (const char c : s)
        if ((static_cast<unsigned char>(c) & 0xC0) != 0x80) ++n;
    return n;
}

// ---- inline markup -------------------------------------------------------------------------------------------------

// Where the next of each closing mark is, remembered: text made of openers only is still read in one pass.
class Marks {
public:
    enum Kind { Bracket, Paren, Angle, Star, Under, Stars, Unders, Comment, Tick1, Tick2, Tick3, Count };

    explicit Marks(std::string_view s) : s_(s) {}
    std::size_t next(Kind kind, std::size_t from) {
        Memo& m = memo_[std::size_t(kind)];
        if (m.asked != kNpos && m.asked <= from && (m.found == kNpos || m.found >= from)) return m.found;
        m.asked = from;
        m.found = look(kind, from);
        return m.found;
    }

private:
    std::size_t look(Kind kind, std::size_t from) const {
        switch (kind) {
            case Bracket: return s_.find(']', from);
            case Paren: return s_.find(')', from);
            case Angle: return s_.find('>', from);
            case Star: return s_.find('*', from);
            case Under: return s_.find('_', from);
            case Stars: return s_.find("**", from);
            case Unders: return s_.find("__", from);
            case Comment: return s_.find("-->", from);
            default: break;
        }
        const std::size_t ticks = std::size_t(kind - Tick1) + 1;
        std::size_t at = s_.find('`', from);
        while (at != kNpos) {
            std::size_t n = 1;
            while (at + n < s_.size() && s_[at + n] == '`') ++n;
            if (n == ticks) return at;
            at = s_.find('`', at + n);
        }
        return kNpos;
    }
    struct Memo {
        std::size_t asked = kNpos, found = kNpos;
    };
    std::string_view s_;
    std::array<Memo, Count> memo_{};
};

struct Inline {
    std::string_view s;
    std::string& out;
    std::vector<MarkdownSpan>& spans;
    std::vector<std::string>& links;
    const MarkdownLimits& limits;
    Marks marks{s};

    void put(std::string_view part, std::uint8_t style, std::uint32_t link) {
        if (part.empty()) return;
        const auto begin = static_cast<std::uint32_t>(out.size());
        out += part;
        if (!style) return;
        const auto end = static_cast<std::uint32_t>(out.size());
        if (!spans.empty() && spans.back().end == begin && spans.back().style == style && spans.back().link == link) {
            spans.back().end = end;
            return;
        }
        if (spans.size() < limits.spans) spans.push_back({begin, end, style, link});
    }

    std::uint32_t add_link(std::string_view target) {
        links.emplace_back(target.substr(0, 2000));
        return static_cast<std::uint32_t>(links.size() - 1);
    }

    void run(std::size_t from, std::size_t to, std::uint8_t style, std::uint32_t link, int depth) {
        std::size_t i = from, literal = from;
        const auto flush = [&](std::size_t upto) {
            if (upto > literal) put(s.substr(literal, upto - literal), style, link);
        };
        const auto done = [&](std::size_t next) { i = literal = next; };
        while (i < to) {
            const char c = s[i];
            if (c == '\\' && i + 1 < to && punct(s[i + 1])) {
                flush(i);
                literal = i + 1;
                i += 2;
                continue;
            }
            if (c == '`') {
                std::size_t n = 1;
                while (i + n < to && s[i + n] == '`') ++n;
                const std::size_t j = n <= 3 ? marks.next(Marks::Kind(Marks::Tick1 + int(n) - 1), i + n) : kNpos;
                if (j != kNpos && j < to) {
                    flush(i);
                    std::string_view code = s.substr(i + n, j - i - n);
                    if (code.size() > 2 && code.front() == ' ' && code.back() == ' ')
                        code = code.substr(1, code.size() - 2);
                    put(code, std::uint8_t(style | kMarkdownCode), link);
                    done(j + n);
                } else {
                    i += n;
                }
                continue;
            }
            if (c == '<' && s.substr(i, 4) == "<!--") {
                const std::size_t end = marks.next(Marks::Comment, i + 4);
                if (end != kNpos && end < to) {
                    flush(i);
                    done(end + 3);
                    continue;
                }
            }
            const bool image = c == '!' && i + 1 < to && s[i + 1] == '[';
            if (image || (c == '[' && link == kNoMarkdownIndex)) {
                const std::size_t open = i + (image ? 1 : 0);
                const std::size_t k = marks.next(Marks::Bracket, open + 1);
                const std::size_t e =
                    k != kNpos && k + 1 < to && s[k + 1] == '(' ? marks.next(Marks::Paren, k + 2) : kNpos;
                if (e != kNpos && e < to) {
                    flush(i);
                    if (image) {
                        // Pictures are not read: a file the text names is never opened because of it.
                        const std::string_view alt = s.substr(open + 1, k - open - 1);
                        put("[image", std::uint8_t(style | kMarkdownItalic), link);
                        if (!alt.empty()) {
                            put(": ", std::uint8_t(style | kMarkdownItalic), link);
                            put(alt, std::uint8_t(style | kMarkdownItalic), link);
                        }
                        put("]", std::uint8_t(style | kMarkdownItalic), link);
                    } else {
                        std::string_view target = trim(s.substr(k + 2, e - k - 2));
                        if (const std::size_t sp = target.find(' '); sp != kNpos) target = target.substr(0, sp);
                        if (target.size() > 1 && target.front() == '<' && target.back() == '>')
                            target = target.substr(1, target.size() - 2);
                        const std::uint32_t index = add_link(target);
                        const auto linked = std::uint8_t(style | kMarkdownLink);
                        if (depth < 3)
                            run(open + 1, k, linked, index, depth + 1);
                        else
                            put(s.substr(open + 1, k - open - 1), linked, index);
                    }
                    done(e + 1);
                    continue;
                }
                ++i;
                continue;
            }
            if (link == kNoMarkdownIndex && c == '<' && s.substr(i + 1, 4) == "http") {
                const std::size_t e = marks.next(Marks::Angle, i + 1);
                if (e != kNpos && e < to && e - i < 2000 && s.substr(i + 1, e - i - 1).find(' ') == kNpos) {
                    flush(i);
                    const std::string_view url = s.substr(i + 1, e - i - 1);
                    put(url, std::uint8_t(style | kMarkdownLink), add_link(url));
                    done(e + 1);
                    continue;
                }
            }
            if (link == kNoMarkdownIndex && c == 'h' && (i == from || !word(s[i - 1])) &&
                (s.substr(i, 7) == "http://" || s.substr(i, 8) == "https://")) {
                std::size_t e = i;
                while (e < to && !space(s[e]) && s[e] != '<' && s[e] != '>' && s[e] != '"' && s[e] != '`') ++e;
                int open = 0;
                for (std::size_t p = i; p < e; ++p) open += s[p] == '(' ? 1 : s[p] == ')' ? -1 : 0;
                while (e > i + 8) {
                    const char last = s[e - 1];
                    if (last == ')' && open < 0)
                        ++open;
                    else if (std::string_view(".,;:!?'*_]").find(last) == kNpos)
                        break;
                    --e;
                }
                flush(i);
                const std::string_view url = s.substr(i, e - i);
                put(url, std::uint8_t(style | kMarkdownLink), add_link(url));
                done(e);
                continue;
            }
            if (c == '*' || c == '_') {
                const bool twice = i + 1 < to && s[i + 1] == c;
                const std::size_t n = twice ? 2 : 1;
                const bool opens = i + n < to && !space(s[i + n]) && (c != '_' || i == from || !word(s[i - 1]));
                const Marks::Kind kind =
                    twice ? (c == '*' ? Marks::Stars : Marks::Unders) : (c == '*' ? Marks::Star : Marks::Under);
                const std::size_t j = opens && depth < 3 ? marks.next(kind, i + n + 1) : kNpos;
                if (j != kNpos && j + n <= to && !space(s[j - 1]) && (c != '_' || j + n >= to || !word(s[j + n]))) {
                    flush(i);
                    run(i + n, j, std::uint8_t(style | (twice ? kMarkdownBold : kMarkdownItalic)), link, depth + 1);
                    done(j + n);
                } else {
                    i += n;
                }
                continue;
            }
            ++i;
        }
        flush(to);
    }
};

std::size_t heading_level(std::string_view t) {
    std::size_t n = 0;
    while (n < t.size() && n < 7 && t[n] == '#') ++n;
    return n >= 1 && n <= 6 && (n == t.size() || t[n] == ' ') ? n : 0;
}

// The bytes of a list marker with the space after it; 0: not one.
std::size_t list_marker(std::string_view t) {
    if (t.size() >= 2 && (t[0] == '-' || t[0] == '*' || t[0] == '+') && t[1] == ' ') return 2;
    std::size_t n = 0;
    while (n < t.size() && n < 4 && digit(t[n])) ++n;
    if (n && n + 1 < t.size() && (t[n] == '.' || t[n] == ')') && t[n + 1] == ' ') return n + 2;
    return 0;
}

bool rule(std::string_view t) {
    if (t.empty() || (t[0] != '-' && t[0] != '*' && t[0] != '_')) return false;
    std::size_t n = 0;
    for (const char c : t) {
        if (c == t[0])
            ++n;
        else if (c != ' ')
            return false;
    }
    return n >= 3;
}

}  // namespace

// ---- blocks ----------------------------------------------------------------------------------------------------------

struct MarkdownReader {
    MarkdownDoc& doc;
    const MarkdownLimits& limits;

    // The paragraph or list item that takes the next line.
    MarkdownBlock open{};
    std::string raw;
    bool taking = false;
    std::vector<std::size_t> indents{};  // of the lists open
    std::unordered_map<std::string, int> slugs{};
    std::vector<std::vector<std::string>> rows{};  // of the table open
    bool separated = false;                        // its second line was the rule under the header

    bool full() const { return doc.blocks_.size() >= limits.blocks; }
    void push(MarkdownBlock&& b) {
        if (full()) {
            doc.cut_ = true;
            return;
        }
        doc.blocks_.push_back(std::move(b));
    }
    void inline_into(std::string_view source, std::string& text, std::vector<MarkdownSpan>& spans) {
        Inline in{source, text, spans, doc.links_, limits};
        in.run(0, source.size(), 0, kNoMarkdownIndex, 0);
    }

    void flush() {
        if (!taking) return;
        taking = false;
        MarkdownBlock b = std::move(open);
        open = {};
        inline_into(raw, b.text, b.spans);
        raw.clear();
        if (!b.text.empty() || b.kind == MarkdownKind::Item) push(std::move(b));
    }

    void take(MarkdownBlock&& b, std::string_view first) {
        flush();
        open = std::move(b);
        taking = true;
        add(first);
    }

    // One more line of what is being taken; past the size of a block it goes on in another.
    void add(std::string_view line) {
        while (true) {
            const std::size_t room = raw.size() < limits.blockBytes ? limits.blockBytes - raw.size() : 0;
            if (line.size() + 1 <= room) {
                if (!raw.empty()) raw += ' ';
                raw += line;
                return;
            }
            if (raw.empty()) {
                const std::size_t n = cut_at(line, std::max<std::size_t>(limits.blockBytes, 16));
                raw = std::string(line.substr(0, n));
                line.remove_prefix(n);
                if (line.empty()) return;
            }
            MarkdownBlock next;
            next.kind = MarkdownKind::Paragraph;
            next.level = open.kind == MarkdownKind::Item ? std::uint8_t(open.level + 1) : open.level;
            next.quote = open.quote;
            next.continued = true;
            flush();
            open = std::move(next);
            taking = true;
        }
    }

    void heading(std::string_view t, std::size_t level, bool quote) {
        flush();
        std::string_view body = trim(t.substr(level));
        std::size_t end = body.size();
        while (end && body[end - 1] == '#') --end;
        if (end != body.size() && (!end || body[end - 1] == ' ')) body = trim(body.substr(0, end));
        MarkdownBlock b;
        b.kind = MarkdownKind::Heading;
        b.level = static_cast<std::uint8_t>(level);
        b.quote = quote;
        inline_into(body.substr(0, cut_at(body, limits.blockBytes)), b.text, b.spans);
        if (full()) {
            doc.cut_ = true;
            return;
        }
        std::string slug = markdown_slug(b.text);
        const int seen = slugs[slug]++;
        if (seen) slug += "-" + std::to_string(seen);
        doc.headings_.push_back({static_cast<std::uint32_t>(doc.blocks_.size()), b.level, b.text, std::move(slug)});
        push(std::move(b));
    }

    void code(std::vector<std::string_view>& lines, const std::string& language, std::uint8_t level, bool quote) {
        const auto group = static_cast<std::uint32_t>(doc.codes_.size());
        std::string whole;
        for (std::size_t i = 0; i < lines.size(); ++i) {
            if (i) whole += '\n';
            whole += lines[i];
        }
        doc.codes_.push_back(std::move(whole));
        MarkdownBlock b;
        std::size_t count = 0;
        bool continued = false;
        const auto emit = [&] {
            b.kind = MarkdownKind::Code;
            b.level = level;
            b.quote = quote;
            b.group = group;
            b.language = language;
            b.continued = continued;
            continued = true;
            push(std::move(b));
            b = {};
            count = 0;
        };
        for (std::string_view line : lines) {
            do {
                const std::size_t n = line.size() <= limits.blockBytes ? line.size() : cut_at(line, limits.blockBytes);
                if (count && (count >= limits.codeLines || b.text.size() + n > limits.blockBytes)) emit();
                if (count) b.text += '\n';
                b.text += line.substr(0, n);
                line.remove_prefix(n);
                ++count;
            } while (!line.empty() && !full());
        }
        if (count || !continued) emit();
        lines.clear();
    }

    void row(std::string_view t) {
        if (t.starts_with("|")) t.remove_prefix(1);
        if (t.ends_with("|") && !t.ends_with("\\|")) t.remove_suffix(1);
        if (rows.size() == 1 && !separated && t.find('-') != kNpos && t.find_first_not_of("-:| ") == kNpos) {
            separated = true;
            return;
        }
        std::vector<std::string> cells;
        std::string cell;
        bool code = false;
        for (std::size_t i = 0; i < t.size() && cells.size() < limits.columns; ++i) {
            const char c = t[i];
            if (c == '\\' && i + 1 < t.size() && t[i + 1] == '|') {
                cell += '|';
                ++i;
                continue;
            }
            if (c == '`') code = !code;
            if (c == '|' && !code) {
                cells.emplace_back(trim(cell));
                cell.clear();
                continue;
            }
            if (cell.size() < limits.blockBytes) cell += c;
        }
        if (cells.size() < limits.columns) cells.emplace_back(trim(cell));
        if (rows.size() < limits.blocks) rows.push_back(std::move(cells));
    }

    void table_end() {
        if (rows.empty()) return;
        flush();
        const auto group = static_cast<std::uint32_t>(doc.tables_.size());
        MarkdownTable table;
        for (std::size_t r = 0; r < rows.size() && !full(); ++r) {
            MarkdownBlock b;
            b.kind = MarkdownKind::Row;
            b.group = group;
            b.header = r == 0 && separated;
            std::size_t bytes = 0;
            for (std::size_t c = 0; c < rows[r].size(); ++c) {
                const std::size_t start = b.text.size();
                b.cells.push_back(static_cast<std::uint32_t>(start));
                const std::string_view source = rows[r][c];
                const std::size_t room = bytes < limits.blockBytes ? limits.blockBytes - bytes : 0;
                inline_into(source.substr(0, cut_at(source, room)), b.text, b.spans);
                bytes += source.size();
                if (table.width.size() <= c) table.width.push_back(1);
                const std::size_t wide = std::min<std::size_t>(characters(std::string_view(b.text).substr(start)), 60);
                table.width[c] = std::max(table.width[c], static_cast<std::uint16_t>(wide));
            }
            push(std::move(b));
        }
        doc.tables_.push_back(std::move(table));
        rows.clear();
        separated = false;
    }

    void read(std::string_view source) {
        std::vector<std::string_view> fenced;
        std::string language;
        char fence = 0;
        std::size_t fenceLength = 0, fenceIndent = 0;
        std::uint8_t fenceLevel = 0;
        bool fenceQuote = false, comment = false;
        std::size_t pos = 0;
        while (pos < source.size() && !full()) {
            const std::size_t nl = source.find('\n', pos);
            const std::string_view line = source.substr(pos, nl == kNpos ? kNpos : nl - pos);
            pos = nl == kNpos ? source.size() : nl + 1;
            std::size_t indent = std::min(line.find_first_not_of(' '), line.size());
            std::string_view t = line.substr(indent);
            if (fence) {
                std::string_view inside = line;
                if (fenceQuote) {
                    if (!t.starts_with(">"))
                        t = {};
                    else
                        t.remove_prefix(t.size() > 1 && t[1] == ' ' ? 2 : 1);
                    inside = t;
                    t = trim(t);
                } else {
                    inside.remove_prefix(std::min(indent, fenceIndent));
                }
                std::size_t n = 0;
                while (n < t.size() && t[n] == fence) ++n;
                if (n >= fenceLength && trim(t.substr(n)).empty()) {
                    code(fenced, language, fenceLevel, fenceQuote);
                    fence = 0;
                } else {
                    fenced.push_back(inside);
                }
                continue;
            }
            if (comment) {
                if (line.find("-->") != kNpos) comment = false;
                continue;
            }
            bool quote = false;
            if (t.starts_with(">")) {
                quote = true;
                t.remove_prefix(t.size() > 1 && t[1] == ' ' ? 2 : 1);
                indent = std::min(t.find_first_not_of(' '), t.size());
                t.remove_prefix(indent);
            }
            if (!rows.empty() && !t.starts_with("|")) table_end();
            if (t.empty()) {
                flush();
                continue;
            }
            if (t.starts_with("<!--")) {
                flush();
                if (t.find("-->", 4) == kNpos) comment = true;
                if (comment || trim(t).ends_with("-->")) continue;
            }
            std::size_t ticks = 0;
            while (ticks < t.size() && t[ticks] == t[0]) ++ticks;
            if (ticks >= 3 && (t[0] == '~' || (t[0] == '`' && t.find('`', ticks) == kNpos))) {
                flush();
                fence = t[0];
                fenceLength = ticks;
                fenceIndent = indent;
                fenceQuote = quote;
                if (!indent) indents.clear();
                fenceLevel = static_cast<std::uint8_t>(indent ? indents.size() : 0);
                const std::string_view named = trim(t.substr(ticks));
                language = std::string(named.substr(0, std::min(named.find(' '), std::size_t(24))));
                continue;
            }
            if (const std::size_t level = heading_level(t)) {
                indents.clear();
                heading(t, level, quote);
                continue;
            }
            if (rule(t)) {
                flush();
                indents.clear();
                MarkdownBlock b;
                b.kind = MarkdownKind::Rule;
                push(std::move(b));
                continue;
            }
            if (t.starts_with("|")) {
                flush();
                if (!indent) indents.clear();
                row(t);
                continue;
            }
            if (const std::size_t marker = list_marker(t)) {
                while (!indents.empty() && indent < indents.back()) indents.pop_back();
                if (indents.empty() || (indent > indents.back() && indents.size() <= std::size_t(limits.depth)))
                    indents.push_back(indent);
                MarkdownBlock b;
                b.kind = MarkdownKind::Item;
                b.level = static_cast<std::uint8_t>(indents.size() - 1);
                b.quote = quote;
                b.marker = marker == 2 ? std::string(kBullet) : std::string(t.substr(0, marker - 1));
                take(std::move(b), trim(t.substr(marker)));
                continue;
            }
            if (taking && open.quote == quote) {
                add(t);
                continue;
            }
            if (!indent) indents.clear();
            MarkdownBlock b;
            b.level = static_cast<std::uint8_t>(indent ? indents.size() : 0);
            b.quote = quote;
            take(std::move(b), t);
        }
        if (fence) code(fenced, language, fenceLevel, fenceQuote);
        table_end();
        flush();
        if (pos < source.size()) doc.cut_ = true;
    }
};

std::string markdown_slug(std::string_view heading) {
    std::string out;
    out.reserve(std::min<std::size_t>(heading.size(), 200));
    for (const char c : heading) {
        if (out.size() >= 200) break;
        if (c >= 'A' && c <= 'Z')
            out += char(c - 'A' + 'a');
        else if (word(c) || c == '-')
            out += c;
        else if (c == ' ')
            out += '-';
    }
    return out;
}

std::shared_ptr<const MarkdownDoc> MarkdownDoc::parse(std::string_view source, const MarkdownLimits& limits) {
    static std::atomic<std::uint64_t> parses{0};
    auto doc = std::make_shared<MarkdownDoc>();
    doc->id_ = ++parses;
    bool cut = false;
    if (source.size() > limits.bytes) {
        std::size_t end = limits.bytes;
        while (end > 0 && (static_cast<unsigned char>(source[end]) & 0xC0) == 0x80) --end;
        source = source.substr(0, end);
        cut = true;
    }
    // One kind of line end and of blank, and no other control characters.
    std::string clean;
    clean.reserve(source.size());
    if (source.starts_with("\xEF\xBB\xBF")) source.remove_prefix(3);
    for (const char c : source) {
        if (c == '\t')
            clean += "    ";
        else if (c == '\n' || static_cast<unsigned char>(c) >= 0x20)
            clean += c;
    }
    MarkdownReader reader{*doc, limits};
    reader.read(clean);
    if (cut || doc->cut_) {
        doc->cut_ = true;
        MarkdownBlock notice;
        notice.kind = MarkdownKind::Notice;
        doc->blocks_.push_back(std::move(notice));
    }
    return doc;
}

std::optional<std::uint32_t> MarkdownDoc::anchor(std::string_view slug) const {
    for (const MarkdownHeading& h : headings_)
        if (h.anchor == slug) return h.block;
    return std::nullopt;
}

std::vector<MarkdownMatch> MarkdownDoc::find(std::string_view query, std::size_t most) const {
    std::vector<MarkdownMatch> out;
    if (query.empty() || query.size() > 200) return out;
    const auto lower = [](char c) { return c >= 'A' && c <= 'Z' ? char(c - 'A' + 'a') : c; };
    std::string needle(query);
    for (char& c : needle) c = lower(c);
    std::string text;
    for (std::size_t b = 0; b < blocks_.size() && out.size() < most; ++b) {
        const std::string& from = blocks_[b].text;
        if (from.size() < needle.size()) continue;
        text.assign(from);
        for (char& c : text) c = lower(c);
        for (std::size_t at = text.find(needle); at != std::string::npos && out.size() < most;
             at = text.find(needle, at + needle.size()))
            out.push_back({static_cast<std::uint32_t>(b), static_cast<std::uint32_t>(at),
                           static_cast<std::uint32_t>(at + needle.size())});
    }
    return out;
}

}  // namespace fa::toolui
