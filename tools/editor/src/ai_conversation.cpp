#include "ai_conversation.h"

#include <algorithm>
#include <array>
#include <utility>

#include "fa/ai/config.h"
#include "project_browser_model.h"

namespace fa::editor {

using toolui::SyntaxRole;
using toolui::TextToken;

namespace {

constexpr std::uint32_t kAskItem = 0x80000000u;  // the "item" of a block of what is asked
constexpr std::size_t npos = std::string_view::npos;

bool blank(char c) { return c == ' ' || c == '\t' || c == '\r'; }
bool digit(char c) { return c >= '0' && c <= '9'; }
bool word(char c) {
    return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || digit(c) || c == '_' ||
           static_cast<unsigned char>(c) >= 0x80;
}
std::string_view ltrim(std::string_view s) {
    while (!s.empty() && blank(s.front())) s.remove_prefix(1);
    return s;
}
std::string_view trim(std::string_view s) {
    s = ltrim(s);
    while (!s.empty() && blank(s.back())) s.remove_suffix(1);
    return s;
}
// The end of the first `bytes` of `s` at most, between two characters.
std::size_t cut_at(std::string_view s, std::size_t bytes) {
    if (s.size() <= bytes) return s.size();
    std::size_t end = bytes;
    while (end > 0 && (static_cast<unsigned char>(s[end]) & 0xC0) == 0x80) --end;
    return end;
}
std::string clipped(std::string_view s, std::size_t bytes) {
    if (s.size() <= bytes) return std::string(s);
    return std::string(s.substr(0, cut_at(s, bytes))) + "...";
}
// The lines of `s` without their ends.
template <class Fn>
void each_line(std::string_view s, Fn&& fn) {
    std::size_t pos = 0;
    while (true) {
        const std::size_t nl = s.find('\n', pos);
        std::string_view line = s.substr(pos, nl == npos ? npos : nl - pos);
        if (!line.empty() && line.back() == '\r') line.remove_suffix(1);
        fn(line);
        if (nl == npos) return;
        pos = nl + 1;
    }
}

// ---- inline markup -------------------------------------------------------------------------------------------------

struct Inline {
    std::string& out;
    std::vector<AiSpan>& spans;

    void put(std::string_view s, std::uint8_t style, const std::string& target = {}) {
        if (s.empty()) return;
        const std::uint32_t begin = static_cast<std::uint32_t>(out.size());
        out += s;
        if (style == 0 && target.empty()) return;
        spans.push_back({begin, static_cast<std::uint32_t>(out.size()), style, target});
    }

    // The closing `mark` of an emphasis that opens at `from`, or npos.
    static std::size_t closing(std::string_view s, std::size_t from, std::string_view mark) {
        for (std::size_t at = s.find(mark, from); at != npos; at = s.find(mark, at + 1)) {
            if (at == from || blank(s[at - 1])) continue;
            if (mark[0] == '_' && at + mark.size() < s.size() && word(s[at + mark.size()])) continue;
            return at;
        }
        return npos;
    }

    // A path of the project written bare: "scripts/player.js", "res://art/a.png".
    static std::size_t path_end(std::string_view s, std::size_t at) {
        std::size_t end = at;
        while (end < s.size() && !blank(s[end]) && std::string_view("()[]{}<>\"'`,;|*").find(s[end]) == npos) ++end;
        while (end > at && std::string_view(".:!?").find(s[end - 1]) != npos) --end;
        const std::string_view token = s.substr(at, end - at);
        if (token.starts_with("res://")) return end;
        const std::size_t slash = token.rfind('/'), dot = token.rfind('.');
        if (slash == npos || dot == npos || dot < slash + 2 || token.size() - dot > 9 || token.size() - dot < 2 ||
            token.find("://") != npos)
            return at;
        for (std::size_t i = dot + 1; i < token.size(); ++i)
            if (!word(token[i])) return at;
        return end;
    }

    void run(std::string_view s, std::uint8_t style, int depth) {
        std::size_t plain = 0;
        const auto flush = [&](std::size_t end) {
            if (end > plain) put(s.substr(plain, end - plain), style);
        };
        std::size_t i = 0;
        while (i < s.size()) {
            const char c = s[i];
            if (c == '\\' && i + 1 < s.size() && std::string_view("\\`*_[]()#+-.!|>").find(s[i + 1]) != npos) {
                flush(i);
                plain = i + 1;
                i += 2;
                continue;
            }
            if (c == '`') {
                // A span of code opens and closes with the same number of backticks.
                std::size_t ticks = 1;
                while (i + ticks < s.size() && s[i + ticks] == '`') ++ticks;
                std::size_t end = s.find('`', i + ticks);
                while (end != npos) {
                    std::size_t n = 1;
                    while (end + n < s.size() && s[end + n] == '`') ++n;
                    if (n == ticks) break;
                    end = s.find('`', end + n);
                }
                if (end != npos) {
                    flush(i);
                    const std::string_view code = s.substr(i + ticks, end - i - ticks);
                    put(code, std::uint8_t(style | kAiCode), code.size() <= 300 ? std::string(code) : std::string());
                    plain = i = end + ticks;
                } else {
                    i += ticks;
                }
                continue;
            }
            if ((c == '*' || c == '_') && depth < 4 && (i == 0 || !word(s[i - 1]))) {
                const bool two = i + 1 < s.size() && s[i + 1] == c;
                const std::string_view mark = s.substr(i, two ? 2 : 1);
                const std::size_t inner = i + mark.size();
                if (inner < s.size() && !blank(s[inner]) && s[inner] != c) {
                    std::size_t end = closing(s, inner, mark);
                    // "__init__", "__name__": two underscores around one word are a name, not bold.
                    if (end != npos && mark == "__" && s.substr(inner, end - inner).find(' ') == npos) end = npos;
                    if (end != npos) {
                        flush(i);
                        run(s.substr(inner, end - inner), std::uint8_t(style | (two ? kAiBold : kAiItalic)), depth + 1);
                        plain = i = end + mark.size();
                        continue;
                    }
                }
                i += mark.size();
                continue;
            }
            if (c == '[') {
                const std::size_t mid = s.find("](", i + 1);
                const std::size_t end = mid == npos ? npos : s.find(')', mid + 2);
                if (end != npos && mid > i + 1) {
                    std::size_t from = i;
                    if (from > plain && s[from - 1] == '!') --from;
                    flush(from);
                    put(s.substr(i + 1, mid - i - 1), std::uint8_t(style | kAiLink),
                        std::string(trim(s.substr(mid + 2, end - mid - 2))));
                    plain = i = end + 1;
                    continue;
                }
            }
            if (i == 0 || blank(s[i - 1]) || s[i - 1] == '(' || s[i - 1] == '"') {
                const std::size_t end = path_end(s, i);
                if (end > i) {
                    flush(i);
                    const std::string_view path = s.substr(i, end - i);
                    put(path, style, std::string(path));
                    plain = i = end;
                    continue;
                }
            }
            ++i;
        }
        flush(s.size());
    }
};

// "![alt](path)" alone on a line.
bool picture_line(std::string_view line, std::string_view* alt, std::string_view* path) {
    line = trim(line);
    if (!line.starts_with("![") || !line.ends_with(")")) return false;
    const std::size_t mid = line.find("](");
    if (mid == npos) return false;
    const std::string_view target = trim(line.substr(mid + 2, line.size() - mid - 3));
    if (target.empty() || target.find(')') != npos || target.find("://") != npos) return false;
    if (alt) *alt = line.substr(2, mid - 2);
    if (path) *path = target;
    return true;
}

std::size_t heading_level(std::string_view t) {
    std::size_t n = 0;
    while (n < t.size() && n < 7 && t[n] == '#') ++n;
    return n >= 1 && n <= 6 && n < t.size() && t[n] == ' ' ? n : 0;
}

// The length of the marker of a list item, with the space after it; 0: not one.
std::size_t list_marker(std::string_view t) {
    if (t.size() >= 2 && (t[0] == '-' || t[0] == '*' || t[0] == '+') && blank(t[1])) return 2;
    std::size_t n = 0;
    while (n < t.size() && n < 3 && digit(t[n])) ++n;
    if (n && n + 1 < t.size() && (t[n] == '.' || t[n] == ')') && blank(t[n + 1])) return n + 2;
    return 0;
}

std::size_t columns(std::string_view s) {
    std::size_t n = 0;
    for (const char c : s)
        if ((static_cast<unsigned char>(c) & 0xC0) != 0x80) ++n;
    return n;
}

void table_text(AiBlock& b) {
    constexpr std::size_t kColumns = 24, kWidth = 60;
    struct Cell {
        std::string text;
        std::vector<AiSpan> spans;
    };
    std::vector<std::vector<Cell>> rows;
    std::vector<std::size_t> width;
    std::vector<std::size_t> rules;  // rows that have a rule under them
    each_line(b.markdown, [&](std::string_view line) {
        std::string_view t = trim(line);
        if (t.starts_with("|")) t.remove_prefix(1);
        if (t.ends_with("|") && !t.ends_with("\\|")) t.remove_suffix(1);
        // Only the line under the first row is the separator: a later "| - | - |" is a row of dashes.
        if (!b.continued && rows.size() == 1 && rules.empty() && t.find('-') != npos &&
            t.find_first_not_of("-:| \t") == npos) {
            rules.push_back(0);
            return;
        }
        std::vector<Cell> row;
        std::size_t from = 0;
        for (std::size_t i = 0; i <= t.size() && row.size() < kColumns; ++i) {
            if (i < t.size() && (t[i] != '|' || (i > 0 && t[i - 1] == '\\'))) continue;
            Cell cell;
            Inline{cell.text, cell.spans}.run(trim(t.substr(from, i - from)), 0, 0);
            from = i + 1;
            if (width.size() <= row.size()) width.push_back(0);
            width[row.size()] = std::max(width[row.size()], std::min(columns(cell.text), kWidth));
            row.push_back(std::move(cell));
        }
        rows.push_back(std::move(row));
    });
    for (std::size_t r = 0; r < rows.size(); ++r) {
        if (r) b.text += '\n';
        for (std::size_t c = 0; c < rows[r].size(); ++c) {
            if (c) b.text += "  ";
            const std::uint32_t at = static_cast<std::uint32_t>(b.text.size());
            const Cell& cell = rows[r][c];
            b.text += cell.text;
            for (AiSpan s : cell.spans) {
                s.begin += at;
                s.end += at;
                b.spans.push_back(std::move(s));
            }
            if (c + 1 < rows[r].size() && columns(cell.text) < width[c])
                b.text.append(width[c] - columns(cell.text), ' ');
        }
        if (std::find(rules.begin(), rules.end(), r) == rules.end()) continue;
        b.text += '\n';
        for (std::size_t c = 0; c < width.size(); ++c) {
            if (c) b.text += "  ";
            b.text.append(std::max<std::size_t>(width[c], 1), '-');
        }
    }
}

// The shown text and spans of a block from its source.
void render(AiBlock& b) {
    b.text.clear();
    b.spans.clear();
    b.pictures.clear();
    switch (b.kind) {
        case AiBlockKind::Code:
        case AiBlockKind::Info:
        case AiBlockKind::Error: {
            bool first = true;
            each_line(b.markdown, [&](std::string_view line) {
                if (!first) b.text += '\n';
                first = false;
                b.text += line;
            });
            break;
        }
        case AiBlockKind::Table: table_text(b); break;
        case AiBlockKind::Picture: {
            std::string_view alt, path;
            if (picture_line(b.markdown, &alt, &path)) {
                b.pictures.emplace_back(path);
                b.text = std::string(alt.empty() ? path : alt);
            }
            break;
        }
        default: {
            if (b.plain) {
                b.text = b.markdown;
                std::erase(b.text, '\r');
                break;
            }
            bool first = true;
            each_line(b.markdown, [&](std::string_view line) {
                if (!first) b.text += '\n';
                first = false;
                std::string_view t = line;
                if (b.kind == AiBlockKind::Heading && !b.state.midLine) {
                    t = ltrim(t);
                    t.remove_prefix(std::min(t.size(), std::size_t(b.level) + 1));
                } else if (b.quote) {
                    t = ltrim(t);
                    if (t.starts_with(">")) t.remove_prefix(t.size() > 1 && t[1] == ' ' ? 2 : 1);
                } else if (b.kind == AiBlockKind::List) {
                    const std::string_view rest = ltrim(t);
                    const std::size_t marker = list_marker(rest);
                    b.text.append(t.size() - rest.size(), ' ');
                    t = rest;
                    if (marker == 2) {
                        b.text += "\xE2\x80\xA2 ";  // a bullet
                        t.remove_prefix(2);
                    }
                }
                Inline{b.text, b.spans}.run(t, 0, 0);
            });
        }
    }
}

// Cuts `src` from `from` on into blocks. `plain`: a text that is not Markdown (the person's, a note).
void split(std::string_view src, std::size_t from, AiMarkState state, bool plain, std::vector<AiBlock>& out) {
    std::size_t pos = from, lines = 0, curBegin = 0;
    std::ptrdiff_t cur = -1;  // the block that takes the next line
    const bool resumed = state.continued;
    bool first = true;
    const auto start = [&](AiBlockKind kind, const AiMarkState& at, std::size_t textBegin, std::size_t textEnd) {
        AiBlock b;
        b.kind = kind;
        b.srcBegin = pos;
        b.state = at;
        b.continued = at.continued;
        b.plain = plain;
        b.markdown.assign(src.substr(textBegin, textEnd - textBegin));
        curBegin = textBegin;
        lines = 1;
        out.push_back(std::move(b));
        cur = static_cast<std::ptrdiff_t>(out.size()) - 1;
    };
    while (pos < src.size()) {
        const std::size_t cap = state.fence ? AiConversation::kCodeChunkBytes : AiConversation::kChunkBytes;
        const std::string_view window = src.substr(pos, cap + 1);
        const std::size_t nl = window.find('\n');
        std::size_t end, next;
        bool inside = false;  // the line goes on past what was taken of it
        if (nl != npos) {
            end = pos + nl;
            next = end + 1;
        } else if (window.size() <= cap) {
            end = next = src.size();
        } else {
            const std::size_t space = window.rfind(' ', cap);
            if (space != npos && space > cap / 2) {
                end = next = pos + space + 1;
            } else {
                end = next = pos + cut_at(window, cap);
                if (end == pos) end = next = pos + cap;  // not UTF-8
            }
            inside = true;
        }
        const std::string_view line = src.substr(pos, end - pos);
        AiMarkState before = state;
        before.continued = resumed && first;
        first = false;
        state.continued = false;
        const auto full = [&] { return lines >= AiConversation::kChunkLines || end - curBegin > cap; };
        // The line joins the block that takes lines, or starts one.
        const auto add = [&](AiBlockKind kind, bool quote) {
            const bool same = cur >= 0 && out[std::size_t(cur)].kind == kind && out[std::size_t(cur)].quote == quote;
            if (same && !full()) {
                out[std::size_t(cur)].markdown.assign(src.substr(curBegin, end - curBegin));
                ++lines;
                return;
            }
            if (same) before.continued = true;
            start(kind, before, pos, end);
            out.back().quote = quote;
        };
        if (state.fence) {
            const std::string_view t = trim(line);
            std::size_t n = 0;
            while (n < t.size() && t[n] == state.mark) ++n;
            if (!state.midLine && n >= state.length && n == t.size()) {
                state.fence = false;
                state.lang.clear();
                state.token = 0;
                cur = -1;
            } else {
                const bool empty = cur >= 0 && out[std::size_t(cur)].markdown.empty() && lines == 0;
                if (empty) {
                    out[std::size_t(cur)].markdown.assign(line);
                    lines = 1;
                } else {
                    add(AiBlockKind::Code, false);
                }
                out[std::size_t(cur)].info = state.lang;
                state.token = ai_code_tokens(state.lang, line, state.token, nullptr);
            }
        } else {
            const std::string_view t = ltrim(line);
            AiBlockKind kind = AiBlockKind::Paragraph;
            bool quote = false, alone = false, fence = false;
            int level = 0;
            // "```x``` is the command" opens no fence: with backticks, none may follow on the line.
            std::size_t ticks = 0;
            while (!t.empty() && ticks < t.size() && t[ticks] == t[0]) ++ticks;
            const bool opens = ticks >= 3 && (t[0] == '~' || (t[0] == '`' && t.find('`', ticks) == npos));
            if (state.midLine) {
                kind = state.line;
                quote = state.quote;
                level = state.level;
                alone = kind == AiBlockKind::Heading;
            } else if (t.empty() && !plain) {  // a plain text keeps its empty lines
                cur = -1;
                pos = next;
                continue;
            } else if (!plain && opens) {
                state.fence = fence = true;
                state.mark = t[0];
                state.length = static_cast<std::uint8_t>(std::min<std::size_t>(ticks, 255));
                state.lang = std::string(trim(t.substr(ticks)).substr(0, 24));
                state.token = 0;
                kind = AiBlockKind::Code;
            } else if (!plain && (level = static_cast<int>(heading_level(t)))) {
                kind = AiBlockKind::Heading;
                alone = true;
            } else if (!plain && t.starts_with("|")) {
                kind = AiBlockKind::Table;
            } else if (!plain && picture_line(line, nullptr, nullptr)) {
                kind = AiBlockKind::Picture;
                alone = true;
            } else if (!plain && list_marker(t)) {
                kind = AiBlockKind::List;
            } else if (!plain && t.starts_with(">")) {
                quote = true;
            } else if (t.size() < line.size() &&
                       ((cur >= 0 && out[std::size_t(cur)].kind == AiBlockKind::List) ||
                        (before.continued && state.line == AiBlockKind::List))) {  // cut here, read again from here
                kind = AiBlockKind::List;
            }
            if (fence) {
                const std::size_t content = std::min(next, src.size());
                start(AiBlockKind::Code, before, content, content);
                out.back().info = state.lang;
                lines = 0;
            } else {
                if (alone) cur = -1;
                add(kind, quote);
                out.back().level = level;
                if (alone) cur = -1;
            }
            state.line = kind;
            state.quote = quote;
            state.level = static_cast<std::uint8_t>(level);
        }
        state.midLine = inside;
        pos = next;
    }
}

bool same_block(const AiBlock& a, const AiBlock& b) {
    return a.kind == b.kind && a.item == b.item && a.sub == b.sub && a.continued == b.continued && a.quote == b.quote &&
           a.level == b.level && a.depth == b.depth && a.open == b.open && a.folds == b.folds &&
           a.isError == b.isError && a.user == b.user && a.plain == b.plain && a.tool == b.tool && a.files == b.files &&
           a.sceneChanged == b.sceneChanged && a.reverted == b.reverted && a.undone == b.undone &&
           a.isUndo == b.isUndo && a.state.token == b.state.token && a.info == b.info && a.markdown == b.markdown &&
           a.detail == b.detail && a.text == b.text && a.pictures == b.pictures && a.changes == b.changes &&
           a.marks == b.marks && a.row == b.row;
}

std::string file_lines(const ChatItem& c, bool everything) {
    std::string out;
    std::size_t shown = 0;
    const auto list = [&](const std::vector<std::string>& names, const char* tag) {
        for (const std::string& name : names) {
            if (!everything && shown == AiConversation::kShownFiles) return;
            if (shown++) out += '\n';
            out += tag;
            out += name;
        }
    };
    list(c.modified, "~ ");
    list(c.added, "+ ");
    list(c.deleted, "- ");
    const std::size_t all = c.modified.size() + c.added.size() + c.deleted.size() + std::size_t(std::max(c.omitted, 0));
    if (all > shown) out += "\n... +" + std::to_string(all - shown);
    return out;
}

std::string json_text(const Json& j) {
    if (j.is_string()) return j.get<std::string>();
    return j.dump(2, ' ', false, Json::error_handler_t::replace);
}

}  // namespace

// ---- the colours of code ---------------------------------------------------------------------------------------------

int ai_code_tokens(std::string_view lang, std::string_view line, int state, std::vector<TextToken>* out) {
    static constexpr std::array<std::string_view, 62> kWords = {
        "and",       "as",       "async",   "await",   "bool",    "break",  "case",  "catch",  "class",
        "const",     "continue", "def",     "default", "delete",  "do",     "elif",  "else",   "end",
        "enum",      "export",   "extends", "false",   "finally", "float",  "fn",    "for",    "from",
        "function",  "if",       "import",  "in",      "int",     "lambda", "let",   "local",  "new",
        "nil",       "None",     "not",     "null",    "of",      "or",     "pass",  "return", "static",
        "struct",    "switch",   "then",    "this",    "throw",   "True",   "true",  "try",    "typeof",
        "undefined", "uniform",  "var",     "void",    "while",   "yield",  "False", "vec3"};
    const bool hash = lang == "py" || lang == "python" || lang == "sh" || lang == "bash" || lang == "toml" ||
                      lang == "yaml" || lang == "yml" || lang == "ini" || lang == "cmake";
    const bool dash = lang == "lua" || lang == "sql";
    const std::string_view lineComment = hash ? "#" : dash ? "--" : "//";
    const bool blocks = !hash && !dash;
    const auto token = [&](std::size_t begin, std::size_t end, SyntaxRole role) {
        if (out && end > begin)
            out->push_back({static_cast<std::uint32_t>(begin), static_cast<std::uint32_t>(end), role});
    };
    std::size_t i = 0;
    const auto quoted = [&](char quote, std::size_t from) {  // false: the line ends inside it
        for (; i < line.size(); ++i) {
            if (line[i] == '\\') {
                ++i;
                continue;
            }
            if (line[i] == quote) {
                token(from, ++i, SyntaxRole::String);
                return true;
            }
        }
        token(from, line.size(), SyntaxRole::String);
        return false;
    };
    const auto comment = [&](std::size_t from) {
        const std::size_t end = line.find("*/", i);
        i = end == npos ? line.size() : end + 2;
        token(from, i, SyntaxRole::Comment);
        return end != npos;
    };
    if (state == 1 && !comment(0)) return 1;
    if (state == 2 && !quoted('`', 0)) return 2;
    while (i < line.size()) {
        const char c = line[i];
        const std::size_t from = i;
        if (blocks && c == '/' && i + 1 < line.size() && line[i + 1] == '*') {
            i += 2;
            if (!comment(from)) return 1;
        } else if (line.substr(i).starts_with(lineComment)) {
            token(i, line.size(), SyntaxRole::Comment);
            return 0;
        } else if (c == '"' || c == '\'' || c == '`') {
            ++i;
            if (!quoted(c, from) && c == '`') return 2;
        } else if (digit(c)) {
            while (i < line.size() && (word(line[i]) || line[i] == '.')) ++i;
            token(from, i, SyntaxRole::Number);
        } else if (word(c)) {
            while (i < line.size() && word(line[i])) ++i;
            const std::string_view w = line.substr(from, i - from);
            if (std::find(kWords.begin(), kWords.end(), w) != kWords.end())
                token(from, i, SyntaxRole::Keyword);
            else if (i < line.size() && line[i] == '(')
                token(from, i, SyntaxRole::Function);
            else if (c >= 'A' && c <= 'Z')
                token(from, i, SyntaxRole::Type);
        } else {
            ++i;
        }
    }
    return 0;
}

// ---- the blocks ------------------------------------------------------------------------------------------------------

AiChanges AiConversation::changes_of(const ChatItem& c, std::uint32_t index) const {
    if (!changes_ || c.kind != ChatItem::Kind::Run || c.checkpointId.empty()) return {};
    // Asked for the last run, and for one the person unfolded, folded or acted on: folded, it keeps its marks.
    if (index != lastRun_ && !openRuns_.contains(index) && !acted_.contains(index)) return {};
    return changes_(c);
}

AiConversation::Stamp AiConversation::stamp_of(const ChatItem& c, std::uint32_t index) const {
    Stamp s;
    s.kind = c.kind;
    s.text = c.text.size();
    s.reverted = c.revertedBy.size();
    s.images = c.images.size();
    s.done = c.done;
    s.error = c.isError;
    s.undone = c.undone;
    if (c.kind == ChatItem::Kind::Run) {
        const AiChanges of = changes_of(c, index);
        s.model = of.model.get();
        s.marks = of.marks.get();
        s.ask = of.question.empty() ? 0 : std::hash<std::string>{}(of.question);
        s.last = index == lastRun_;
    }
    return s;
}

void AiConversation::read_text(const ChatItem& item, std::uint32_t index, std::size_t from, const AiMarkState& state,
                               std::uint32_t sub, std::vector<AiBlock>& out) const {
    const std::size_t first = out.size();
    split(item.text, from, state, item.kind != ChatItem::Kind::Assistant, out);
    parsed_ += item.text.size() - std::min(from, item.text.size());
    for (std::size_t i = first; i < out.size(); ++i) {
        AiBlock& b = out[i];
        if (item.kind == ChatItem::Kind::Info) b.kind = AiBlockKind::Info;
        if (item.kind == ChatItem::Kind::Error) b.kind = AiBlockKind::Error;
        b.item = index;
        b.sub = sub++;
        b.depth = item.depth;
        b.isError = item.isError || item.kind == ChatItem::Kind::Error;
        render(b);
    }
}

void AiConversation::build(const ChatItem& c, std::uint32_t index, std::vector<AiBlock>& out) const {
    AiBlock b;
    b.item = index;
    b.depth = c.depth;
    switch (c.kind) {
        case ChatItem::Kind::User:
        case ChatItem::Kind::Assistant: {
            b.kind = AiBlockKind::Speaker;
            b.user = c.kind == ChatItem::Kind::User;
            b.info = c.role.empty() ? std::string() : std::string(ai::role_display_name(c.role));
            b.text = b.user ? labels_.you : labels_.assistant;
            if (!b.user && !b.info.empty()) b.text += " (" + b.info + ")";
            b.markdown = "**" + b.text + "**";
            out.push_back(std::move(b));
            read_text(c, index, 0, AiMarkState{}, 1, out);
            if (c.images.empty()) break;
            AiBlock p;
            p.kind = AiBlockKind::Picture;
            p.item = index;
            p.sub = out.back().sub + 1;
            p.depth = c.depth;
            p.pictures = c.images;
            for (const std::string& image : c.images) p.text += (p.text.empty() ? "" : "\n") + image;
            p.markdown = p.text;
            out.push_back(std::move(p));
            break;
        }
        case ChatItem::Kind::Thinking:
            b.kind = AiBlockKind::Thinking;
            b.open = openItems_.count(index) > 0;
            if (b.open) b.text = b.markdown = clipped(c.text, kShownResult);
            out.push_back(std::move(b));
            break;
        case ChatItem::Kind::Tool:
            b.kind = AiBlockKind::Tool;
            b.info = c.tool;
            b.tool = !c.done ? AiToolState::Running : c.isError ? AiToolState::Failed : AiToolState::Ok;
            b.open = openItems_.count(index) > 0;
            if (b.open) {
                b.text = labels_.arguments + "\n" + clipped(json_text(c.input), kShownArgs);
                if (c.done) b.text += "\n\n" + labels_.result + "\n" + clipped(json_text(c.result), kShownResult);
                b.markdown = "```\n" + b.text + "\n```";
            }
            out.push_back(std::move(b));
            break;
        case ChatItem::Kind::Run:
        case ChatItem::Kind::Revert:
            b.kind = c.kind == ChatItem::Kind::Run ? AiBlockKind::Change : AiBlockKind::Revert;
            b.files = static_cast<int>(c.modified.size() + c.added.size() + c.deleted.size()) + c.omitted;
            b.folds = c.modified.size() + c.added.size() + c.deleted.size() > kShownFiles;
            b.open = b.folds && openItems_.count(index) > 0;
            b.sceneChanged = c.sceneChanged;
            b.reverted = !c.revertedBy.empty();
            b.undone = c.undone;
            b.isUndo = c.isUndo;
            if (c.kind == ChatItem::Kind::Run) {
                build_run(c, index, std::move(b), out);
                break;
            }
            b.text = c.text;
            if (b.files) b.text += (b.text.empty() ? "" : "\n") + file_lines(c, b.open);
            b.markdown = b.text;
            out.push_back(std::move(b));
            break;
        case ChatItem::Kind::Info:
        case ChatItem::Kind::Error: {
            read_text(c, index, 0, AiMarkState{}, 0, out);
            if (c.sheet.empty() || c.images.empty() || out.empty()) break;
            AiBlock p;
            p.kind = AiBlockKind::Picture;
            p.item = index;
            p.sub = out.back().sub + 1;
            p.depth = c.depth;
            p.info = c.sheet;  // a review sheet's thumbnails, numbered: a press picks
            p.pictures = c.images;
            p.text = p.markdown = c.sheet;
            out.push_back(std::move(p));
            break;
        }
    }
}

// The heading of a run's changes and, unfolded with a model, its groups and entries. A block each: what a view lays
// out is what it shows, however many there are.
void AiConversation::build_run(const ChatItem& c, std::uint32_t index, AiBlock head, std::vector<AiBlock>& out) const {
    const AiChanges of = changes_of(c, index);
    const auto user = openRuns_.find(index);
    if (!of.model || of.model->changes.empty()) {
        // The names of the files, as ever. A run whose model was not asked for yet can be unfolded to ask.
        const bool asked = index == lastRun_ || user != openRuns_.end() || acted_.contains(index);
        if (changes_ && !c.checkpointId.empty() && !asked) head.folds = true;
        head.open = head.folds && user != openRuns_.end() && user->second;
        if (head.files) head.text = file_lines(c, head.open);
        head.markdown = head.text;
        out.push_back(std::move(head));
        return;
    }
    const ChangeModel& m = *of.model;
    const std::shared_ptr<const ChangeMarks> marks = of.marks ? of.marks : std::make_shared<const ChangeMarks>();
    std::uint32_t unmarked = 0;  // what is left to look at
    for (std::size_t i = 0; i < m.changes.size(); ++i) unmarked += marks->of(i) == ChangeMark::None ? 1u : 0u;
    const bool allMarked = unmarked == 0;
    head.row = unmarked;
    head.changes = of.model;
    head.marks = marks;
    head.folds = true;
    head.open = user != openRuns_.end() ? user->second : index == lastRun_ && !allMarked;
    const AiBlock shape = [&] {
        AiBlock b;
        b.item = index;
        b.depth = head.depth;
        b.changes = head.changes;
        b.marks = head.marks;
        b.reverted = head.reverted;
        b.continued = true;
        b.plain = true;
        return b;
    }();
    const bool open = head.open;
    out.push_back(std::move(head));
    std::uint32_t sub = 1;
    const auto add = [&](AiBlockKind kind, std::uint32_t row, std::string text) {
        AiBlock b = shape;
        b.kind = kind;
        b.sub = sub++;
        b.row = row;
        b.text = std::move(text);  // copied as it is, as Markdown too (no second string for thousands of rows)
        out.push_back(std::move(b));
    };
    if (!of.question.empty()) {
        add(AiBlockKind::ChangeAsk, 0, of.question);
        out.back().continued = false;
    }
    if (!open) return;
    const std::size_t rows = out.size();
    out.reserve(out.size() + m.groups.size() + 2);  // no block is moved twice while thousands are made
    for (std::uint32_t g = 0; g < m.groups.size(); ++g) {
        const ChangeGroup& group = m.groups[g];
        if (group.first >= m.changes.size()) continue;
        const bool toggled = toggled_.count((std::uint64_t(index) << 32) | g) > 0;
        const bool unfolds = !group.isFile || !m.changes[group.first].lines.empty();
        const bool unfolded = unfolds && toggled != (!group.isFile && m.changes.size() <= kOpenEntries);
        std::string title = group.title;
        if (group.isFile) {
            const Change& file = m.changes[group.first];
            if (file.text)
                title += " +" + std::to_string(file.linesAdded) + " -" + std::to_string(file.linesRemoved);
            else
                title += "  " + size_text(file.sizeBefore) + " -> " + size_text(file.sizeAfter);
        }
        add(AiBlockKind::ChangeGroup, g, std::move(title));
        out.back().open = unfolded;
        out.back().folds = unfolds;
        if (!unfolded) continue;
        const std::size_t end = std::min<std::size_t>(m.changes.size(), std::size_t(group.first) + group.count);
        if (group.isFile) {
            const Change& file = m.changes[group.first];
            std::string text;
            std::size_t lines = 0;
            bool more = false;
            const auto flush = [&] {
                add(AiBlockKind::Code, group.first, std::move(text));
                out.back().info = "diff";
                out.back().continued = more;
                out.back().depth += 1;
                more = true;
                text.clear();
                lines = 0;
            };
            for (const ChangeLine& line : file.lines) {
                if (lines) text += '\n';
                text += line.op;
                text += line.text;
                if (++lines == kChunkLines) flush();
            }
            if (lines) flush();
            continue;
        }
        for (std::size_t i = group.first; i < end; ++i) {
            const Change& change = m.changes[i];
            std::string text = change.component;
            if (!change.field.empty()) text += "." + change.field;
            if (change.kind == ChangeKind::Field) text += ": " + change.beforeText + " -> " + change.afterText;
            add(AiBlockKind::ChangeEntry, static_cast<std::uint32_t>(i), std::move(text));
        }
    }
    if (m.omitted || m.noScene || m.noCheckpoint) {
        add(AiBlockKind::ChangeNote, 0, std::string());
        out.back().info = m.noCheckpoint ? "noCheckpoint" : m.noScene ? "noScene" : "omitted";
        out.back().files = static_cast<int>(std::min<std::size_t>(m.omitted, 1000000000));
    }
    // The heading and its buttons are out of view under a long list: the buttons are at its end too.
    if (out.size() - rows > kFootAfter && !shape.reverted) add(AiBlockKind::ChangeFoot, unmarked, std::string());
}

void AiConversation::rebuild(std::uint32_t index, const std::vector<ChatItem>& items) {
    if (index >= items.size() || index >= items_.size()) return;
    drop_asks();
    Item& item = items_[index];
    std::vector<AiBlock> made;
    build(items[index], index, made);
    const std::size_t before = item.count;
    item.count = made.size();
    item.stamp = stamp_of(items[index], index);
    put(item.first, before, made);
    for (std::size_t i = index + 1; i < items_.size(); ++i) items_[i].first = items_[i].first + item.count - before;
    append_asks();
}

void AiConversation::put(std::size_t first, std::size_t count, std::vector<AiBlock>& made) {
    const std::size_t both = std::min(count, made.size());
    for (std::size_t i = 0; i < both; ++i) {
        AiBlock& old = blocks_[first + i];
        if (same_block(old, made[i])) {
            old.srcBegin = made[i].srcBegin;
            old.state = made[i].state;
            continue;
        }
        made[i].revision = ++revision_;
        old = std::move(made[i]);
        changedFrom_ = std::min(changedFrom_, first + i);
    }
    if (made.size() == count) return;
    ++revision_;
    changedFrom_ = std::min(changedFrom_, first + both);
    if (first + count != blocks_.size()) ++moved_;
    if (made.size() < count) {
        blocks_.erase(blocks_.begin() + std::ptrdiff_t(first + both), blocks_.begin() + std::ptrdiff_t(first + count));
        return;
    }
    for (std::size_t i = both; i < made.size(); ++i) made[i].revision = ++revision_;
    blocks_.insert(blocks_.begin() + std::ptrdiff_t(first + both),
                   std::make_move_iterator(made.begin() + std::ptrdiff_t(both)), std::make_move_iterator(made.end()));
}

// The last item's text grew: only its last two blocks are read again (what arrives can change the one it is in and,
// while its line is not whole yet, join it to the one before).
void AiConversation::grow(const ChatItem& c, std::uint32_t index) {
    Item& item = items_[index];
    const std::size_t head = c.kind == ChatItem::Kind::User || c.kind == ChatItem::Kind::Assistant ? 1 : 0;
    const std::size_t own = item.count - std::min(item.count, head);
    std::vector<AiBlock> made;
    std::size_t keep = head;
    if (own > 0) {
        keep = item.count - std::min<std::size_t>(own, 2);
        const AiBlock& at = blocks_[item.first + keep];
        read_text(c, index, at.srcBegin, at.state, at.sub, made);
    } else {
        read_text(c, index, 0, AiMarkState{}, static_cast<std::uint32_t>(head), made);
    }
    const std::size_t count = item.count - keep;
    item.count = keep + made.size();
    put(item.first + keep, count, made);
    item.stamp = stamp_of(c, index);
}

void AiConversation::set_labels(const AiLabels& labels) {
    if (labels == labels_) return;
    labels_ = labels;
    relabel_ = true;
}

bool AiConversation::sync(const std::vector<ChatItem>& items, std::size_t budget) {
    lastRun_ = UINT32_MAX;
    for (std::size_t i = items.size(); i-- > 0;)
        if (items[i].kind == ChatItem::Kind::Run) {
            lastRun_ = static_cast<std::uint32_t>(i);
            break;
        }
    // Nothing new: nothing is made again (this runs at every build, with a question pending too).
    const auto unchanged = [&] {
        if (relabel_ || items.size() != items_.size()) return false;
        for (std::size_t i = 0; i < items.size(); ++i)
            if (!(stamp_of(items[i], static_cast<std::uint32_t>(i)) == items_[i].stamp)) return false;
        return true;
    };
    if (unchanged()) return true;
    drop_asks();
    if (items.size() < items_.size()) {
        const std::size_t end = items_[items.size()].first;
        openItems_.erase(openItems_.lower_bound(static_cast<std::uint32_t>(items.size())), openItems_.end());
        openRuns_.erase(openRuns_.lower_bound(static_cast<std::uint32_t>(items.size())), openRuns_.end());
        acted_.erase(acted_.lower_bound(static_cast<std::uint32_t>(items.size())), acted_.end());
        toggled_.erase(toggled_.lower_bound(std::uint64_t(items.size()) << 32), toggled_.end());
        blocks_.resize(end);
        items_.resize(items.size());
        changedFrom_ = std::min(changedFrom_, end);
        ++revision_;
    }
    std::vector<AiBlock> made;
    std::ptrdiff_t moved = 0;  // of the blocks of the items after one that changed its count
    for (std::size_t i = 0; i < items_.size(); ++i) {
        Item& item = items_[i];
        item.first = static_cast<std::size_t>(std::ptrdiff_t(item.first) + moved);
        const Stamp now = stamp_of(items[i], static_cast<std::uint32_t>(i));
        if (now == item.stamp && !relabel_) continue;
        Stamp grown = item.stamp;
        grown.text = now.text;
        const bool textual = now.kind == ChatItem::Kind::User || now.kind == ChatItem::Kind::Assistant ||
                             now.kind == ChatItem::Kind::Info || now.kind == ChatItem::Kind::Error;
        const std::size_t before = item.count;
        // Text only ever arrives at the end of the last item.
        if (!relabel_ && textual && grown == now && now.text > item.stamp.text && items[i].images.empty() &&
            i + 1 == items_.size()) {
            grow(items[i], static_cast<std::uint32_t>(i));
        } else {
            made.clear();
            build(items[i], static_cast<std::uint32_t>(i), made);
            item.count = made.size();
            item.stamp = now;
            put(item.first, before, made);
        }
        moved += std::ptrdiff_t(item.count) - std::ptrdiff_t(before);
    }
    relabel_ = false;
    for (std::size_t i = items_.size(), read = 0; i < items.size() && read < std::max<std::size_t>(budget, 1); ++i) {
        made.clear();
        build(items[i], static_cast<std::uint32_t>(i), made);
        items_.push_back({blocks_.size(), made.size(), stamp_of(items[i], static_cast<std::uint32_t>(i))});
        put(blocks_.size(), 0, made);
        read += items[i].text.size() + 64;  // (a message with no text costs something too)
    }
    append_asks();
    return items_.size() == items.size();
}

void AiConversation::drop_asks() {
    blocks_.resize(blocks_.size() - askBlocks_);
    if (askBlocks_) changedFrom_ = std::min(changedFrom_, blocks_.size());
    askBlocks_ = 0;
}

void AiConversation::append_asks() {
    for (const AiAsk& ask : asks_) {
        AiBlock b;
        b.kind = ask.kind;
        b.item = kAskItem | static_cast<std::uint32_t>(ask.id & 0x7FFFFFFF);
        b.info = ask.title;
        b.detail = ask.estimate;
        b.text = ask.what;
        if (!ask.prompt.empty()) b.text += (b.text.empty() ? "" : "\n") + clipped(ask.prompt, 300);
        b.markdown = b.text;
        // Its own, and the same while it says the same: the blocks of what is asked are made again at every sync.
        b.revision = std::hash<std::string>{}(b.info + '\n' + b.detail + '\n' + b.text) | (std::uint64_t(1) << 63);
        blocks_.push_back(std::move(b));
        ++askBlocks_;
    }
}

void AiConversation::set_asks(const std::vector<AiAsk>& asks) {
    const auto same = [](const AiAsk& a, const AiAsk& b) {
        return a.id == b.id && a.kind == b.kind && a.title == b.title && a.what == b.what && a.estimate == b.estimate &&
               a.prompt == b.prompt;
    };
    if (std::equal(asks.begin(), asks.end(), asks_.begin(), asks_.end(), same)) return;
    drop_asks();
    asks_ = asks;
    append_asks();
    ++revision_;
}

void AiConversation::clear() {
    blocks_.clear();
    items_.clear();
    asks_.clear();
    openItems_.clear();
    openRuns_.clear();
    acted_.clear();
    toggled_.clear();
    lastRun_ = UINT32_MAX;
    askBlocks_ = 0;
    changedFrom_ = 0;
    ++revision_;
    ++moved_;
}

std::optional<std::size_t> AiConversation::find(std::uint32_t item, std::uint32_t sub) const {
    if (item & kAskItem) {
        for (std::size_t i = blocks_.size() - askBlocks_; i < blocks_.size(); ++i)
            if (blocks_[i].item == item) return i;
        return std::nullopt;
    }
    if (item >= items_.size()) return std::nullopt;
    const Item& at = items_[item];
    if (sub >= at.count) return std::nullopt;
    return at.first + sub;  // the blocks of an item count from 0
}

void AiConversation::set_open(std::size_t i, bool open, const std::vector<ChatItem>& items) {
    if (i >= blocks_.size()) return;
    const AiBlock& b = blocks_[i];
    if ((b.kind != AiBlockKind::Tool && b.kind != AiBlockKind::Thinking && !b.folds) || b.open == open) return;
    const std::uint32_t item = b.item;
    if (b.kind == AiBlockKind::ChangeGroup) {
        const std::uint64_t key = (std::uint64_t(item) << 32) | b.row;
        if (!toggled_.erase(key)) toggled_.insert(key);
    } else if (b.kind == AiBlockKind::Change) {
        openRuns_[item] = open;
    } else if (open) {
        openItems_.insert(item);
    } else {
        openItems_.erase(item);
    }
    rebuild(item, items);
}

void AiConversation::set_item_open(std::uint32_t item, bool open, const std::vector<ChatItem>& items) {
    openRuns_[item] = open;
    rebuild(item, items);
}

std::string AiConversation::code_of(std::size_t i) const {
    if (i >= blocks_.size() || blocks_[i].kind != AiBlockKind::Code) return {};
    const auto goes_on = [this](std::size_t k) {
        return k < blocks_.size() && k > 0 && blocks_[k].kind == AiBlockKind::Code && blocks_[k].continued &&
               blocks_[k - 1].kind == AiBlockKind::Code && blocks_[k - 1].item == blocks_[k].item;
    };
    while (goes_on(i)) --i;
    std::string out = blocks_[i].text;
    for (std::size_t k = i + 1; goes_on(k) && out.size() < kCopyBytes; ++k) {
        if (!blocks_[k].state.midLine) out += '\n';
        out += blocks_[k].text;
    }
    return out;
}

std::string AiConversation::copy(std::size_t from, std::size_t fromByte, std::size_t to, std::size_t toByte,
                                 bool markdown) const {
    std::string out;
    if (blocks_.empty() || from >= blocks_.size()) return out;
    to = std::min(to, blocks_.size() - 1);
    bool fenced = false;
    for (std::size_t i = from; i <= to && out.size() < kCopyBytes; ++i) {
        const AiBlock& b = blocks_[i];
        const std::size_t begin = i == from ? cut_at(b.text, fromByte) : 0;
        const std::size_t end = i == to ? cut_at(b.text, toByte) : b.text.size();
        if (end < begin || (end == begin && b.kind != AiBlockKind::Code)) continue;
        const bool joined = i > from && b.continued && blocks_[i - 1].item == b.item;
        if (!out.empty()) out += joined ? (b.state.midLine ? "" : "\n") : "\n\n";
        const bool whole = begin == 0 && end == b.text.size();
        if (markdown && b.kind == AiBlockKind::Code) {
            if (!fenced) out += "```" + b.info + "\n";
            fenced = true;
            out += b.text.substr(begin, end - begin);
            const bool more = i < to && i + 1 < blocks_.size() && blocks_[i + 1].continued &&
                              blocks_[i + 1].kind == AiBlockKind::Code && blocks_[i + 1].item == b.item;
            if (!more) {
                out += "\n```";
                fenced = false;
            }
        } else if (markdown && whole && !b.markdown.empty()) {
            out += b.markdown;
        } else {
            out += b.text.substr(begin, end - begin);
        }
    }
    if (out.size() > kCopyBytes) out.resize(cut_at(out, kCopyBytes));
    return out;
}

std::vector<AiChatRow> ai_chat_rows(const AiChats& chats, const std::function<bool(const std::string&)>& running,
                                    const std::function<bool(const std::string&)>& asking) {
    std::vector<AiChatRow> out;
    out.reserve(chats.tabs.size());
    for (std::size_t i = 0; i < chats.tabs.size(); ++i) {
        const AiChat& c = chats.tabs[i];
        out.push_back(
            {c.id, c.title, static_cast<int>(i) == chats.active, running && running(c.id), asking && asking(c.id)});
    }
    return out;
}

}  // namespace fa::editor
