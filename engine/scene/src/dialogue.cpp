// Dialogue documents (fa/scene/dialogue.h, docs/DIALOGUE.md): the parser of the `*.dialogue` text, the checks that need the whole
// document, the canonical printer, the line ids and the file cache. Everything here is pure: no clock, no random numbers, no world.
#include "fa/scene/dialogue.h"

#include <algorithm>
#include <cstdio>
#include <map>
#include <mutex>
#include <set>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/vfx.h"

namespace fa {

const char* dialogue_stmt_kind_name(DialogueStmtKind k) {
    switch (k) {
        case DialogueStmtKind::Line: return "line";
        case DialogueStmtKind::Choices: return "choices";
        case DialogueStmtKind::If: return "if";
        case DialogueStmtKind::Set: return "set";
        case DialogueStmtKind::Jump: return "jump";
        case DialogueStmtKind::Call: return "call";
        case DialogueStmtKind::End: return "end";
    }
    return "line";
}

std::string dialogue_issue_text(const DialogueIssue& i) {
    std::string out = (i.file.empty() ? std::string("dialogue") : i.file) + ": line " + std::to_string(i.line) +
                      ", column " + std::to_string(i.column) + ": ";
    if (i.severity == DialogueSeverity::Warning) out += "warning: ";
    out += i.message;
    if (!i.hint.empty()) out += " " + i.hint;
    return out;
}

const DialogueNode* DialogueDoc::find_node(std::string_view name) const {
    for (const DialogueNode& n : nodes)
        if (n.name == name) return &n;
    return nullptr;
}

std::string DialogueDoc::start_node() const {
    if (!start.empty()) return start;
    if (find_node("start")) return "start";
    return nodes.empty() ? std::string() : nodes.front().name;
}

std::string dialogue_text_key(std::string_view stem, std::string_view id) {
    return "dialogue." + std::string(stem) + "." + std::string(id);
}
std::string dialogue_reason_id(std::string_view choiceId) { return std::string(choiceId) + "_why"; }
std::string dialogue_voice_base(std::string_view language, std::string_view stem, std::string_view id) {
    return "assets/voice/" + std::string(language) + "/" + std::string(stem) + "/" + std::string(id);
}

std::string dialogue_file_key(std::string_view name) {
#if defined(_WIN32) || defined(__APPLE__)
    return to_lower(std::string(name));
#else
    return std::string(name);
#endif
}

namespace {

// ------------------------------------------------------------------------------------------------------------ helpers --
bool is_alpha(char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'); }
bool is_digit(char c) { return c >= '0' && c <= '9'; }
bool is_ident_start(char c) { return is_alpha(c) || c == '_'; }
bool is_ident_char(char c) { return is_alpha(c) || is_digit(c) || c == '_'; }
bool is_word_char(char c) {
    return is_ident_char(c) || c == '.';
}  // variable and placeholder names may have dotted parts
bool is_tag_char(char c) { return is_ident_char(c) || c == '.' || c == '-'; }
bool is_id_char(char c) { return is_ident_char(c) || c == '-'; }
bool is_space(char c) { return c == ' ' || c == '\t'; }
bool valid_ident(std::string_view s) {
    if (s.empty() || !is_ident_start(s[0])) return false;
    return std::all_of(s.begin(), s.end(), [](char c) { return is_ident_char(c); });
}
// A variable name: letters, digits, `_` and dots (`quest.stage`), starting with a letter or `_`; not a word of the expression language.
bool valid_var_name(std::string_view s) {
    if (s.empty() || !is_ident_start(s[0]) || s.back() == '.') return false;
    if (!std::all_of(s.begin(), s.end(), [](char c) { return is_word_char(c); })) return false;
    return s != "and" && s != "or" && s != "not" && s != "true" && s != "false";
}
bool starts_with(std::string_view s, std::string_view p) { return s.substr(0, p.size()) == p; }

// Characters (code points) in `s`: a UTF-8 continuation byte is not one.
int chars_in(std::string_view s) {
    int n = 0;
    for (unsigned char c : s)
        if ((c & 0xC0) != 0x80) ++n;
    return n;
}

std::string_view trim_right(std::string_view s) {
    while (!s.empty() && (s.back() == ' ' || s.back() == '\t' || s.back() == '\r')) s.remove_suffix(1);
    return s;
}

std::string stem_of(std::string_view file) {
    const std::size_t slash = file.find_last_of("/\\");
    std::string_view name = slash == std::string_view::npos ? file : file.substr(slash + 1);
    const std::string_view suffix = kDialogueSuffix;
    if (name.size() >= suffix.size() && name.substr(name.size() - suffix.size()) == suffix)
        name.remove_suffix(suffix.size());
    return std::string(name);
}

std::vector<std::string> node_names(const DialogueDoc& doc) {
    std::vector<std::string> out;
    for (const DialogueNode& n : doc.nodes) out.push_back(n.name);
    return out;
}
std::vector<std::string> var_names(const DialogueDoc& doc) {
    std::vector<std::string> out;
    for (const DialogueVar& v : doc.vars) out.push_back(v.name);
    return out;
}

// A "{name}" placeholder of a text (docs/LOCALIZATION.md): `{{` and `}}` are literal braces. `error` is set when the braces do not pair.
// `positions` (optional) gets the offset of the `{` of each name returned.
std::vector<std::string> scan_placeholders(std::string_view text, std::string* error = nullptr,
                                           std::vector<std::size_t>* positions = nullptr) {
    std::vector<std::string> names;
    for (std::size_t i = 0; i < text.size(); ++i) {
        const char c = text[i];
        if (c == '{') {
            if (i + 1 < text.size() && text[i + 1] == '{') {
                ++i;
                continue;
            }
            const std::size_t close = text.find('}', i + 1);
            if (close == std::string_view::npos) {
                if (error) *error = "a `{` is never closed";
                return names;
            }
            std::string_view inner = text.substr(i + 1, close - i - 1);
            const std::size_t colon = inner.find(':');
            const std::string_view name = inner.substr(0, colon);
            if (name.empty() || !std::all_of(name.begin(), name.end(), [](char ch) { return is_word_char(ch); })) {
                if (error) *error = "`{" + std::string(inner) + "}` is not a placeholder name";
                return names;
            }
            names.emplace_back(name);
            if (positions) positions->push_back(i);
            i = close;
        } else if (c == '}') {
            if (i + 1 < text.size() && text[i + 1] == '}') {
                ++i;
                continue;
            }
            if (error) *error = "a `}` has no `{`";
            return names;
        }
    }
    return names;
}

// ------------------------------------------------------------------------------------------------------------- parser --
struct LLine {
    int no = 0;             // 1-based line number
    int indent = 0;         // leading spaces (a tab counts as one, and is an error)
    std::string_view text;  // after the indentation, without trailing spaces; never empty
};

const std::vector<ExprFunction>& host_functions() {
    static const std::vector<ExprFunction> f = {
        {kDialogueVisitsFunction, 1, 1, "visits(\"node\"): how many times the conversation entered that node"}};
    return f;
}

class Parser {
public:
    Parser(std::string_view text, std::string_view file) {
        out_.doc.file = std::string(file);
        out_.doc.stem = stem_of(file);
        split(text);
    }

    DialogueParse run() {
        if (tooBig_) {
            sort_issues();
            return std::move(out_);
        }
        while (idx_ < lines_.size() && !abort_) {
            const LLine& l = lines_[idx_];
            if (l.indent > 0) {
                err(l, 0, 1, "bad-indent", "this line is indented but belongs to no node",
                    "Start a node with `== name` at the first column.");
                skip_deeper(0);
                continue;
            }
            if (l.text[0] == '@') {
                directive(l);
                ++idx_;
            } else if (starts_with(l.text, "==")) {
                node(l);
            } else {
                err(l, 0, 1, "statement-outside-node", "a statement must be inside a node",
                    "Start a node first with `== name` (at the first column).");
                ++idx_;
            }
        }
        sort_issues();
        return std::move(out_);
    }

private:
    void sort_issues() {  // file order; the too-many-errors note stays last
        std::stable_sort(out_.issues.begin(), out_.issues.end(), [](const DialogueIssue& a, const DialogueIssue& b) {
            const bool ac = a.code == "too-many-errors", bc = b.code == "too-many-errors";
            if (ac != bc) return bc;
            return a.line != b.line ? a.line < b.line : a.column < b.column;
        });
    }
    DialogueParse out_;
    std::vector<LLine> lines_;
    std::map<int, std::vector<std::string>> nodeComments_;  // header line -> the comments right above it
    std::size_t idx_ = 0;
    bool abort_ = false;
    bool capped_ = false;
    static constexpr int kMaxIssues = 200;
    bool tooBig_ = false;
    int stmts_ = 0;
    int nodeTexts_ = 0;
    std::string curNode_;
    bool sawStart_ = false, sawSpeakers_ = false, sawNode_ = false;
    std::set<std::string> varsSeen_;

    // ---- issues ----
    // `off` is a byte offset into l.text, `len` the characters it covers.
    void issue_at(int line, int col, int len, DialogueSeverity sev, std::string code, std::string msg,
                  std::string hint) {
        if (capped_) return;
        if (int(out_.issues.size()) >= kMaxIssues) {
            capped_ = true;
            DialogueIssue f;
            f.file = out_.doc.file;
            f.line = line;
            f.column = col;
            f.length = 1;
            f.severity = DialogueSeverity::Error;
            f.code = "too-many-errors";
            f.message = "more than " + std::to_string(kMaxIssues) + " problems in this file; the rest are not listed";
            f.hint = "Fix the problems above and check again: the next ones show up then.";
            out_.issues.push_back(std::move(f));
            return;
        }
        DialogueIssue i;
        i.file = out_.doc.file;
        i.line = line;
        i.column = col;
        i.length = std::max(1, len);
        i.severity = sev;
        i.code = std::move(code);
        i.message = std::move(msg);
        i.hint = std::move(hint);
        out_.issues.push_back(std::move(i));
    }
    int col(const LLine& l, std::size_t off) const {
        return 1 + l.indent + chars_in(l.text.substr(0, std::min(off, l.text.size())));
    }
    void err(const LLine& l, std::size_t off, int len, std::string code, std::string msg, std::string hint = {}) {
        if (capped_) return;  // col() scans the line: once the list is full, a hostile line costs nothing more
        issue_at(l.no, col(l, off), len, DialogueSeverity::Error, std::move(code), std::move(msg), std::move(hint));
    }

    // ---- reading the lines ----
    void split(std::string_view text) {
        if (text.size() >= 3 && (unsigned char)text[0] == 0xEF && (unsigned char)text[1] == 0xBB &&
            (unsigned char)text[2] == 0xBF)
            text.remove_prefix(3);
        if (int(std::min<std::size_t>(text.size(), std::size_t(kDialogueMaxFileBytes) + 1)) > kDialogueMaxFileBytes) {
            issue_at(1, 1, 1, DialogueSeverity::Error, "file-too-big",
                     "the file is " + std::to_string(text.size()) + " bytes (the limit is " +
                         std::to_string(kDialogueMaxFileBytes) + ")",
                     "Split the conversation into several `.dialogue` files.");
            tooBig_ = true;
            return;
        }
        std::vector<std::string> pending;
        bool first = true;  // nothing but comments and blanks seen yet
        std::size_t pos = 0;
        int no = 0;
        auto flush_doc = [&] {
            if (first) {
                for (std::string& c : pending) out_.doc.comments.push_back(std::move(c));
            }
            pending.clear();
        };
        while (pos <= text.size()) {
            std::size_t nl = text.find('\n', pos);
            if (nl == std::string_view::npos) nl = text.size();
            std::string_view raw = text.substr(pos, nl - pos);
            const bool last = nl >= text.size();
            pos = nl + 1;
            ++no;
            if (last && raw.empty()) break;
            raw = trim_right(raw);
            if (!is_valid_utf8(raw)) {
                issue_at(no, 1, 1, DialogueSeverity::Error, "bad-utf8", "this line is not valid UTF-8",
                         "Save the file as UTF-8 (Unicode) text.");
                flush_doc();
                if (last) break;
                continue;
            }
            std::size_t ind = 0;
            while (ind < raw.size() && is_space(raw[ind])) ++ind;
            if (ind == raw.size()) {  // blank: it detaches the comments above it from what follows
                flush_doc();
                if (last) break;
                continue;
            }
            std::string_view body = raw.substr(ind);
            if (starts_with(body, "//")) {
                std::string c(body.substr(2));
                if (!c.empty() && c[0] == ' ') c.erase(0, 1);
                pending.push_back(std::move(c));
                if (last) break;
                continue;
            }
            LLine l;
            l.no = no;
            l.indent = int(ind);
            l.text = body;
            for (std::size_t k = 0; k < ind && !capped_; ++k)
                if (raw[k] == '\t')
                    issue_at(no, int(k) + 1, 1, DialogueSeverity::Error, "bad-indent", "a tab in the indentation",
                             "Indent with spaces (4 per level); a tab is an error so every editor shows the same "
                             "structure.");
            if (ind == 0 && starts_with(body, "==")) {
                nodeComments_[no] = std::move(pending);
                pending.clear();
            } else if (ind == 0 && body[0] == '@') {
                flush_doc();
            } else {
                pending.clear();
            }
            first = false;
            lines_.push_back(l);
            if (last) break;
        }
        flush_doc();
    }

    void skip_deeper(int indent) {
        ++idx_;
        while (idx_ < lines_.size() && lines_[idx_].indent > indent) ++idx_;
    }

    // ---- expressions ----
    bool expression(const LLine& l, std::size_t off, std::size_t end, Expr& out) {
        std::string_view src = l.text.substr(off, end - off);
        std::size_t skipped = 0;
        while (skipped < src.size() && is_space(src[skipped])) ++skipped;
        ExprOptions o;
        o.dollarVariables = true;
        o.hostFunctions = host_functions();
        ExprIssue ei;
        auto e = parse_expr(src, o, &ei);
        if (!e) {
            issue_at(l.no, col(l, off + skipped) + std::max(0, ei.column - 1), ei.length, DialogueSeverity::Error,
                     "bad-expression", ei.message, ei.hint);
            return false;
        }
        // The columns of the nodes become columns of the line (the checker points its issues at them).
        const int shift = col(l, off + skipped) - 1;
        for (ExprNode& n : e->nodes) n.column += shift;
        out = std::move(*e);
        return true;
    }

    // ---- directives ----
    void directive(const LLine& l) {
        std::size_t p = 1;
        while (p < l.text.size() && is_ident_char(l.text[p])) ++p;
        const std::string name(l.text.substr(1, p - 1));
        while (p < l.text.size() && is_space(l.text[p])) ++p;
        if (sawNode_) {
            err(l, 0, int(name.size()) + 1, "directive-after-node", "`@" + name + "` comes after the first node",
                "Write every `@` directive before the first `== node`.");
            return;
        }
        if (name == "start") {
            std::string target(l.text.substr(p));
            if (!valid_ident(target)) {
                err(l, p, std::max(1, chars_in(target)), "bad-directive", "`@start` needs a node name",
                    "Example: `@start greeting`.");
                return;
            }
            if (sawStart_) err(l, 0, 6, "duplicate-directive", "`@start` is written twice", "Keep one `@start`.");
            sawStart_ = true;
            out_.doc.start = target;
            out_.doc.startLine = l.no;
            out_.doc.startColumn = col(l, p);
        } else if (name == "speakers") {
            if (sawSpeakers_)
                err(l, 0, 9, "duplicate-directive", "`@speakers` is written twice", "Keep one `@speakers` line.");
            sawSpeakers_ = true;
            std::size_t at = p;
            const std::string_view rest = l.text;
            bool any = false;
            while (at <= rest.size()) {
                std::size_t comma = rest.find(',', at);
                if (comma == std::string_view::npos) comma = rest.size();
                std::size_t a = at, b = comma;
                while (a < b && is_space(rest[a])) ++a;
                while (b > a && is_space(rest[b - 1])) --b;
                const std::string s(rest.substr(a, b - a));
                if (!valid_ident(s)) {
                    err(l, a, std::max(1, chars_in(s)), "bad-directive",
                        s.empty() ? "an empty speaker name" : "`" + s + "` is not a speaker name",
                        "A speaker is letters, digits and `_`: `@speakers elder, player`.");
                } else if (std::find(out_.doc.speakers.begin(), out_.doc.speakers.end(), s) ==
                           out_.doc.speakers.end()) {
                    out_.doc.speakers.push_back(s);
                }
                any = true;
                if (comma >= rest.size()) break;
                at = comma + 1;
            }
            (void)any;
        } else if (name == "var") {
            var_directive(l, p);
        } else {
            const std::vector<std::string> names = {"start", "speakers", "var"};
            err(l, 0, int(name.size()) + 1, "unknown-directive", "unknown directive `@" + name + "`",
                did_you_mean(name, names));
        }
    }

    void var_directive(const LLine& l, std::size_t p) {
        std::size_t q = p;
        while (q < l.text.size() && is_word_char(l.text[q])) ++q;
        const std::string name(l.text.substr(p, q - p));
        while (q < l.text.size() && is_space(l.text[q])) ++q;
        if (!valid_var_name(name) || q >= l.text.size() || l.text[q] != '=') {
            err(l, p, std::max(1, chars_in(l.text.substr(p))), "bad-directive", "`@var` is written `@var name = value`",
                "Example: `@var gold = 10`, `@var mood = \"calm\"`, `@var met = false`.");
            return;
        }
        Expr e;
        if (!expression(l, q + 1, l.text.size(), e)) return;
        std::optional<ExprValue> value;
        const ExprNode& root = e.nodes[std::size_t(e.root)];
        if (root.kind == ExprNodeKind::Literal) {
            value = root.value;
        } else if (root.kind == ExprNodeKind::Unary && root.op == ExprOp::Neg) {
            const ExprNode& inner = e.nodes[std::size_t(root.args[0])];
            if (inner.kind == ExprNodeKind::Literal && inner.value.kind == ExprValue::Kind::Number)
                value = ExprValue::from_number(-inner.value.number);
        }
        if (!value) {
            err(l, q + 1, chars_in(l.text.substr(q + 1)), "bad-directive",
                "the first value of a variable must be a number, a text or true / false",
                "Example: `@var gold = 10`. Computed values go in a `set` statement.");
            return;
        }
        if (!varsSeen_.insert(name).second) {
            err(l, p, int(name.size()), "duplicate-variable", "the variable `" + name + "` is declared twice",
                "Keep one `@var " + name + "`.");
            return;
        }
        if (int(out_.doc.vars.size()) >= kDialogueMaxVars) {
            err(l, p, int(name.size()), "too-many-variables",
                "more than " + std::to_string(kDialogueMaxVars) + " variables",
                "A conversation holds at most " + std::to_string(kDialogueMaxVars) + " variables.");
            return;
        }
        DialogueVar v;
        v.name = name;
        v.initial = *value;
        v.line = l.no;
        out_.doc.vars.push_back(std::move(v));
    }

    // ---- tags and texts ----
    // Reads `#name`, `#name:value`, `#name:"a value"` from `at` to the end of the line. `id` goes to idOut.
    void tags(const LLine& l, std::size_t at, std::vector<DialogueTag>& out, std::string* idOut, bool* hasId) {
        const std::string_view t = l.text;
        while (true) {
            while (at < t.size() && is_space(t[at])) ++at;
            if (at >= t.size()) return;
            if (t[at] != '#') {
                err(l, at, 1, "bad-tag", "after the first #tag only tags may follow",
                    "Put the text first, then the tags; write `\\#` for a hash inside the text.");
                return;
            }
            const std::size_t start = at++;
            std::size_t ne = at;
            while (ne < t.size() && is_tag_char(t[ne])) ++ne;
            const std::string name(t.substr(at, ne - at));
            if (name.empty()) {
                err(l, start, 1, "bad-tag", "a `#` with no tag name",
                    "Write `#name` or `#name:value`; a hash that is part of the text is `\\#`.");
                return;
            }
            at = ne;
            std::string value;
            if (at < t.size() && t[at] == ':') {
                ++at;
                if (at < t.size() && t[at] == '"') {
                    ++at;
                    bool closed = false;
                    while (at < t.size()) {
                        if (t[at] == '\\' && at + 1 < t.size() && (t[at + 1] == '"' || t[at + 1] == '\\')) {
                            value += t[at + 1];
                            at += 2;
                        } else if (t[at] == '"') {
                            ++at;
                            closed = true;
                            break;
                        } else {
                            value += t[at++];
                        }
                    }
                    if (!closed) {
                        err(l, start, chars_in(t.substr(start)), "bad-tag",
                            "the quoted value of `#" + name + "` is not closed", "Close it with a `\"`.");
                        return;
                    }
                } else {
                    const std::size_t vs = at;
                    while (at < t.size() && !is_space(t[at])) ++at;
                    value = std::string(t.substr(vs, at - vs));
                    if (value.empty()) {
                        err(l, start, chars_in(t.substr(start, at - start)), "bad-tag", "`#" + name + ":` has no value",
                            "Write `#" + name + "` for a tag with no value, or `#" + name + ":value`.");
                        continue;
                    }
                }
            }
            if (at < t.size() && !is_space(t[at])) {
                err(l, at, 1, "bad-tag", "a tag is followed by a space", "Separate tags with spaces.");
                return;
            }
            if (name == "id" && idOut) {
                if (value.empty() || !std::all_of(value.begin(), value.end(), [](char c) { return is_id_char(c); })) {
                    err(l, start, chars_in(t.substr(start, at - start)), "bad-id",
                        "`#id:` needs an id of letters, digits, `_` and `-`",
                        "Example: `#id:a1f3c9`. The tools write ids for you.");
                } else if (*hasId) {
                    err(l, start, chars_in(t.substr(start, at - start)), "bad-id", "a text has one `#id`",
                        "Remove the second `#id`.");
                } else {
                    *idOut = value;
                    *hasId = true;
                }
                continue;
            }
            out.push_back({name, value});
        }
    }

    // The text of a line or choice from `off` on: escapes, placeholders, then the tags. Fills text, id, tags, line, column.
    bool text(const LLine& l, std::size_t off, DialogueText& out) {
        const std::string_view t = l.text;
        while (off < t.size() && is_space(t[off])) ++off;
        out.line = l.no;
        out.column = col(l, off);
        out.bodyColumn = out.column;
        std::string built;
        std::size_t tagsAt = std::string_view::npos;
        bool ok = true;
        for (std::size_t i = off; i < t.size(); ++i) {
            const char c = t[i];
            if (c == '\\') {
                const char n = i + 1 < t.size() ? t[i + 1] : '\0';
                if (n == 'n' || n == '\\' || n == '#' || n == '[') {
                    if (built.size() <= std::size_t(kDialogueMaxTextBytes)) out.escapeAt.push_back(int(built.size()));
                    built += n == 'n' ? '\n' : n;
                } else {
                    err(l, i, n ? 2 : 1, "bad-escape",
                        n ? std::string("unknown escape `\\") + n + "`" : "a `\\` ends the line",
                        "The escapes are `\\n` (line break), `\\\\` (backslash), `\\#` (hash) and `\\[` (bracket).");
                    ok = false;
                    if (n) ++i;
                    continue;
                }
                ++i;
            } else if (c == '#') {
                if (i > off && is_space(t[i - 1])) {
                    tagsAt = i;
                    break;
                }
                err(l, i, 1, "bad-tag", "a `#` inside the text starts nothing here",
                    "Write `\\#` for a hash that is part of the text; a tag is preceded by a space.");
                ok = false;
                built += c;
            } else {
                built += c;
            }
        }
        while (!built.empty() && is_space(built.back())) built.pop_back();
        if (built.empty()) {
            err(l, off, 1, "empty-text", "this line has no text",
                "Write what is said after the colon, e.g. `elder: Welcome.`");
            ok = false;
        }
        if (int(built.size()) > kDialogueMaxTextBytes) {
            err(l, off, 1, "text-too-long",
                "the text is " + std::to_string(built.size()) + " bytes (the limit is " +
                    std::to_string(kDialogueMaxTextBytes) + ")",
                "Split it into several lines.");
            ok = false;
        }
        std::string braceError;
        (void)scan_placeholders(built, &braceError);
        if (!braceError.empty()) {
            err(l, off, 1, "bad-placeholder", braceError,
                "A placeholder is `{name}` (a variable); write `{{` and `}}` for literal braces.");
            ok = false;
        }
        out.text = std::move(built);
        if (tagsAt != std::string_view::npos) tags(l, tagsAt, out.tags, &out.id, &out.explicitId);
        const int n = ++nodeTexts_;
        if (!out.explicitId) out.id = curNode_ + "_" + std::to_string(n);
        return ok;
    }

    // ---- nodes ----
    void node(const LLine& l) {
        sawNode_ = true;
        const std::size_t headerIdx = idx_;
        std::size_t p = 2;
        while (p < l.text.size() && is_space(l.text[p])) ++p;
        std::size_t q = p;
        while (q < l.text.size() && !is_space(l.text[q])) ++q;
        DialogueNode n;
        n.name = std::string(l.text.substr(p, q - p));
        n.line = l.no;
        n.endLine = l.no;
        auto cit = nodeComments_.find(l.no);
        if (cit != nodeComments_.end()) n.comments = cit->second;
        bool keep = true;
        if (n.name.empty()) {
            err(l, 0, 2, "bad-node-name", "a node needs a name", "Write `== name`, e.g. `== greeting`.");
            keep = false;
        } else if (!valid_ident(n.name)) {
            err(l, p, chars_in(n.name), "bad-node-name", "`" + n.name + "` is not a node name",
                "A node name is letters, digits and `_`, starting with a letter or `_`.");
            keep = false;
        } else if (n.name == kDialogueEndTarget) {
            err(l, p, 3, "bad-node-name", "a node cannot be called `end`",
                "`end` is the word that ends a conversation; pick another name.");
            keep = false;
        } else if (out_.doc.find_node(n.name)) {
            err(l, p, chars_in(n.name), "duplicate-node", "there is already a node called `" + n.name + "`",
                "Node names are unique in a file; rename one.");
            keep = false;
        } else if (int(out_.doc.nodes.size()) >= kDialogueMaxNodes) {
            err(l, p, chars_in(n.name), "too-many-nodes", "more than " + std::to_string(kDialogueMaxNodes) + " nodes",
                "Split the conversation into several files.");
            keep = false;
            abort_ = true;
        }
        tags(l, q, n.tags, nullptr, nullptr);
        curNode_ = keep ? n.name : "node";
        nodeTexts_ = 0;
        ++idx_;
        block(0, 0, n.body);
        n.endLine = lines_[idx_ > headerIdx ? idx_ - 1 : headerIdx].no;
        if (keep) out_.doc.nodes.push_back(std::move(n));
    }

    // ---- blocks and statements ----
    void block(int indent, int depth, std::vector<DialogueStmt>& body) {
        while (idx_ < lines_.size() && !abort_) {
            const LLine& l = lines_[idx_];
            if (l.indent < indent) return;
            if (indent == 0 && (l.text[0] == '@' || starts_with(l.text, "=="))) return;
            if (l.indent > indent) {
                err(l, 0, 1, "bad-indent", "the indentation of this line matches no block",
                    "The lines of one block are indented by the same number of spaces (the printer writes 4).");
                skip_deeper(indent);
                continue;
            }
            statement(body, indent, depth);
        }
    }

    // The block under a header at `headerIndent`: the lines indented more than it.
    void nested(int headerIndent, int depth, std::vector<DialogueStmt>& body, bool required, const LLine& header,
                std::size_t headerLen) {
        if (idx_ < lines_.size() && lines_[idx_].indent > headerIndent) {
            if (depth + 1 > kDialogueMaxDepth) {
                err(lines_[idx_], 0, 1, "too-deep",
                    "more than " + std::to_string(kDialogueMaxDepth) + " levels of nesting",
                    "Move the inner part to its own node and jump to it with `->`.");
                const int stop = headerIndent;
                while (idx_ < lines_.size() && lines_[idx_].indent > stop) ++idx_;
                return;
            }
            block(lines_[idx_].indent, depth + 1, body);
        } else if (required) {
            err(header, 0, int(headerLen), "empty-block",
                "this `" + std::string(header.text.substr(0, headerLen)) + "` has no indented lines under it",
                "Indent what it does by 4 spaces on the lines below.");
        }
    }

    bool count_statement(const LLine& l) {
        if (++stmts_ > kDialogueMaxStatements) {
            err(l, 0, 1, "too-many-statements",
                "more than " + std::to_string(kDialogueMaxStatements) + " statements in the file",
                "Split the conversation into several files.");
            abort_ = true;
            return false;
        }
        return true;
    }

    void statement(std::vector<DialogueStmt>& body, int indent, int depth) {
        const LLine& l = lines_[idx_];
        if (!count_statement(l)) return;
        const std::string_view t = l.text;
        DialogueStmt s;
        s.line = l.no;
        s.column = l.indent + 1;
        // `name: text` and `: text`: a word directly followed by a colon is a spoken line, whatever the word is.
        std::size_t w = 0;
        while (w < t.size() && is_ident_char(t[w])) ++w;
        if (t[0] == ':' || (w > 0 && w < t.size() && t[w] == ':')) {
            s.kind = DialogueStmtKind::Line;
            s.speaker = std::string(t.substr(0, w));
            text(l, w + 1, s.text);
            ++idx_;
            body.push_back(std::move(s));
            return;
        }
        const std::string word(t.substr(0, w));
        if (t[0] == '*') {
            choices(body, indent, depth);
            return;
        }
        if (starts_with(t, "->")) {
            std::size_t p = 2;
            while (p < t.size() && is_space(t[p])) ++p;
            const std::string target(t.substr(p));
            ++idx_;
            if (!valid_ident(target)) {
                err(l, p, std::max(1, chars_in(target)), "bad-jump", "`->` needs a node name after it",
                    "Example: `-> greeting`, or `-> end` to end the conversation.");
                return;
            }
            if (target == kDialogueEndTarget) {
                s.kind = DialogueStmtKind::End;
            } else {
                s.kind = DialogueStmtKind::Jump;
                s.target = target;
                s.targetColumn = col(l, p);
            }
            body.push_back(std::move(s));
            return;
        }
        if (word == "end" && w == t.size()) {
            s.kind = DialogueStmtKind::End;
            ++idx_;
            body.push_back(std::move(s));
            return;
        }
        if (word == "set" && (w == t.size() || is_space(t[w]))) {
            const bool ok = set_statement(l, s);
            ++idx_;
            if (ok) body.push_back(std::move(s));
            return;
        }
        if (word == "call" && (w == t.size() || is_space(t[w]))) {
            const bool ok = call_statement(l, s);
            ++idx_;
            if (ok) body.push_back(std::move(s));
            return;
        }
        if (word == "if" && (w == t.size() || is_space(t[w]))) {
            if_statement(body, s, indent, depth);
            return;
        }
        if ((word == "elif" || word == "else") && (w == t.size() || is_space(t[w]))) {
            err(l, 0, int(word.size()), "orphan-branch", "`" + word + "` has no `if` before it at this indentation",
                "Write `if condition` first, then `elif` / `else` at the same indentation.");
            ++idx_;
            std::vector<DialogueStmt> dummy;
            nested(indent, depth, dummy, false, l, word.size());
            return;
        }
        static const std::vector<std::string> keywords = {"set", "call", "if", "elif", "else", "end"};
        std::string hint = w > 0 ? did_you_mean(word, keywords) : std::string();
        if (!hint.empty()) hint += " ";
        hint += "A spoken line is `name: text` (a name of letters, digits and `_`, then a colon) and narration is `: "
                "text`.";
        err(l, 0, std::max(1, chars_in(t.substr(0, w > 0 ? w : 1))), "unknown-statement",
            "this line is not a statement" + (w > 0 ? " (`" + word + "`)" : std::string()), hint);
        ++idx_;
        std::vector<DialogueStmt> dummy;
        nested(indent, depth, dummy, false, l, 1);
    }

    bool set_statement(const LLine& l, DialogueStmt& s) {
        s.kind = DialogueStmtKind::Set;
        const std::string_view t = l.text;
        std::size_t p = 3;
        while (p < t.size() && is_space(t[p])) ++p;
        if (p >= t.size() || t[p] != '$') {
            err(l, p, 1, "bad-set", "`set` needs a variable written with a dollar sign", "Example: `set $gold = 10`.");
            return false;
        }
        std::size_t q = p + 1;
        while (q < t.size() && is_word_char(t[q])) ++q;
        s.variable = std::string(t.substr(p + 1, q - p - 1));
        s.variableColumn = col(l, p);
        if (!valid_var_name(s.variable)) {
            err(l, p, 1, "bad-set", "`$` must be followed by a variable name", "Example: `set $gold = 10`.");
            return false;
        }
        while (q < t.size() && is_space(t[q])) ++q;
        std::size_t opLen = 0;
        if (q < t.size() && t[q] == '=') {
            opLen = 1;
        } else if (q + 1 < t.size() && t[q + 1] == '=' &&
                   std::string_view("+-*/").find(t[q]) != std::string_view::npos) {
            opLen = 2;
            s.compound = t[q] == '+'   ? ExprOp::Add
                         : t[q] == '-' ? ExprOp::Sub
                         : t[q] == '*' ? ExprOp::Mul
                                       : ExprOp::Div;
        } else {
            err(l, q, 1, "bad-set", "`set $" + s.variable + "` needs `=`, `+=`, `-=`, `*=` or `/=` after the name",
                "Example: `set $gold += 5`.");
            return false;
        }
        return expression(l, q + opLen, t.size(), s.value);
    }

    bool call_statement(const LLine& l, DialogueStmt& s) {
        s.kind = DialogueStmtKind::Call;
        const std::string_view t = l.text;
        std::size_t p = 4;
        while (p < t.size() && is_space(t[p])) ++p;
        std::size_t q = p;
        while (q < t.size() && is_ident_char(t[q])) ++q;
        s.callName = std::string(t.substr(p, q - p));
        if (!valid_ident(s.callName) || q >= t.size() || t[q] != '(' || t.back() != ')') {
            err(l, p, std::max(1, chars_in(t.substr(p))), "bad-call", "`call` is written `call name(arguments)`",
                "Example: `call give_item(\"map\", 1)`.");
            return false;
        }
        // The arguments: split at the commas that are outside quotes and parentheses.
        const std::size_t argsBegin = q + 1, argsEnd = t.size() - 1;
        std::vector<std::pair<std::size_t, std::size_t>> parts;
        int paren = 0;
        char quote = 0;
        std::size_t from = argsBegin;
        for (std::size_t i = argsBegin; i < argsEnd; ++i) {
            const char c = t[i];
            if (quote) {
                if (c == '\\')
                    ++i;
                else if (c == quote)
                    quote = 0;
            } else if (c == '"' || c == '\'') {
                quote = c;
            } else if (c == '(') {
                ++paren;
            } else if (c == ')') {
                --paren;
            } else if (c == ',' && paren == 0) {
                parts.emplace_back(from, i);
                from = i + 1;
            }
        }
        parts.emplace_back(from, argsEnd);
        if (parts.size() == 1 &&
            trim_right(t.substr(parts[0].first, parts[0].second - parts[0].first)).find_first_not_of(" \t") ==
                std::string_view::npos)
            parts.clear();
        if (int(parts.size()) > kDialogueMaxCallArgs) {
            err(l, argsBegin, 1, "too-many-arguments",
                "a `call` takes at most " + std::to_string(kDialogueMaxCallArgs) + " arguments",
                "Set variables with `set` instead, or pass fewer values.");
            return false;
        }
        bool ok = true;
        for (const auto& pr : parts) {
            Expr e;
            if (expression(l, pr.first, pr.second, e))
                s.callArgs.push_back(std::move(e));
            else
                ok = false;
        }
        return ok;
    }

    void if_statement(std::vector<DialogueStmt>& body, DialogueStmt& s, int indent, int depth) {
        s.kind = DialogueStmtKind::If;
        bool first = true;
        while (idx_ < lines_.size()) {
            const LLine& l = lines_[idx_];
            if (l.indent != indent) break;
            const std::string_view t = l.text;
            std::size_t w = 0;
            while (w < t.size() && is_ident_char(t[w])) ++w;
            const std::string word(t.substr(0, w));
            const bool boundary = w == t.size() || is_space(t[w]);
            if (!boundary) break;
            if (first ? word != "if" : (word != "elif" && word != "else")) break;
            if (!first && !count_statement(l)) return;
            DialogueBranch b;
            b.line = l.no;
            if (word == "else") {
                b.isElse = true;
                if (w != t.size())
                    err(l, w, chars_in(t.substr(w)), "bad-else", "`else` takes no condition",
                        "Write `elif condition` for another condition, or just `else`.");
            } else {
                expression(l, w, t.size(), b.cond);
            }
            ++idx_;
            nested(indent, depth, b.body, true, l, w);
            s.branches.push_back(std::move(b));
            first = false;
            if (s.branches.back().isElse) break;
        }
        body.push_back(std::move(s));
    }

    // `[ ... ]` at `p` (t[p] == '['): the index of the closing bracket, outside quotes.
    std::size_t close_bracket(std::string_view t, std::size_t p) const {
        char quote = 0;
        for (std::size_t i = p + 1; i < t.size(); ++i) {
            const char c = t[i];
            if (quote) {
                if (c == '\\')
                    ++i;
                else if (c == quote)
                    quote = 0;
            } else if (c == '"' || c == '\'') {
                quote = c;
            } else if (c == ']') {
                return i;
            }
        }
        return std::string_view::npos;
    }

    void choices(std::vector<DialogueStmt>& body, int indent, int depth) {
        DialogueStmt s;
        s.kind = DialogueStmtKind::Choices;
        s.line = lines_[idx_].no;
        s.column = indent + 1;
        int count = 0;
        while (idx_ < lines_.size() && lines_[idx_].indent == indent && lines_[idx_].text[0] == '*') {
            const LLine& l = lines_[idx_];
            if (count > 0 && !count_statement(l)) return;
            if (++count == kDialogueMaxChoices + 1)
                err(l, 0, 1, "too-many-choices",
                    "more than " + std::to_string(kDialogueMaxChoices) + " options in one list",
                    "Split the list: a choice that leads to a second list needs its own node.");
            DialogueChoice c;
            c.line = l.no;
            choice_header(l, c);
            ++idx_;
            nested(indent, depth, c.body, false, l, 1);
            s.choices.push_back(std::move(c));
        }
        body.push_back(std::move(s));
    }

    void choice_header(const LLine& l, DialogueChoice& c) {
        const std::string_view t = l.text;
        std::size_t p = 1;
        if (p < t.size() && !is_space(t[p]) && t[p] != '[')
            err(l, 1, 1, "bad-choice", "a space is needed after `*`", "Write `* Text of the option`.");
        bool sawIf = false, sawEnable = false;
        while (true) {
            while (p < t.size() && is_space(t[p])) ++p;
            if (p >= t.size() || t[p] != '[') break;
            const std::size_t close = close_bracket(t, p);
            if (close == std::string_view::npos) {
                err(l, p, 1, "bad-choice", "this `[` is never closed",
                    "Close the condition with `]`; a text that starts with a bracket is written `\\[`.");
                p = t.size();
                break;
            }
            std::size_t a = p + 1;
            while (a < close && is_space(t[a])) ++a;
            std::size_t e = a;
            while (e < close && is_ident_char(t[e])) ++e;
            const std::string word(t.substr(a, e - a));
            const int groupLen = chars_in(t.substr(p, close + 1 - p));
            if (word == "once") {
                if (c.once)
                    err(l, p, groupLen, "duplicate-condition", "`[once]` is written twice", "Keep one.");
                else if (t.substr(e, close - e).find_first_not_of(" \t") != std::string_view::npos)
                    err(l, e, 1, "bad-choice", "`[once]` takes nothing inside the brackets", "Write `[once]`.");
                c.once = true;
            } else if (word == "if") {
                if (sawIf)
                    err(l, p, groupLen, "duplicate-condition", "`[if ...]` is written twice",
                        "Join the conditions with `and`.");
                sawIf = true;
                expression(l, e, close, c.showIf);
            } else if (word == "enable") {
                if (sawEnable)
                    err(l, p, groupLen, "duplicate-condition", "`[enable ...]` is written twice",
                        "Join the conditions with `and`.");
                sawEnable = true;
                enable_group(l, e, close, c);
            } else {
                const std::vector<std::string> names = {"if", "enable", "once"};
                err(l, p, groupLen, "unknown-condition",
                    word.empty() ? "an empty `[]`" : "unknown choice condition `[" + word + "...]`",
                    word.empty()
                        ? "Between the brackets write `if CONDITION`, `enable CONDITION else \"reason\"` or `once`."
                        : did_you_mean(word, names) + " A text that starts with a bracket is written `\\[`.");
            }
            p = close + 1;
        }
        text(l, p, c.text);
        if (!c.disabledReason.text.empty()) {
            c.disabledReason.id = dialogue_reason_id(c.text.id);
            c.disabledReason.explicitId = c.text.explicitId;
        }
    }

    // `enable CONDITION else "reason"`, from after the word `enable` to `end` (the closing bracket).
    void enable_group(const LLine& l, std::size_t from, std::size_t end, DialogueChoice& c) {
        const std::string_view t = l.text;
        std::size_t elseAt = std::string_view::npos;
        char quote = 0;
        for (std::size_t i = from; i < end; ++i) {
            const char ch = t[i];
            if (quote) {
                if (ch == '\\')
                    ++i;
                else if (ch == quote)
                    quote = 0;
            } else if (ch == '"' || ch == '\'') {
                quote = ch;
            } else if (ch == 'e' && t.substr(i, 4) == "else" &&
                       (i == from || (!is_ident_char(t[i - 1]) && t[i - 1] != '$')) &&
                       (i + 4 >= end || !is_ident_char(t[i + 4]))) {
                elseAt = i;
                break;
            }
        }
        expression(l, from, elseAt == std::string_view::npos ? end : elseAt, c.enableIf);
        if (elseAt == std::string_view::npos) return;
        std::size_t p = elseAt + 4;
        while (p < end && is_space(t[p])) ++p;
        if (p >= end || (t[p] != '"' && t[p] != '\'')) {
            err(l, p, 1, "bad-choice", "`else` needs the reason in quotes",
                "Example: `[enable $gold >= 5 else \"You need 5 coins.\"]`.");
            return;
        }
        const char q = t[p];
        std::string reason;
        std::size_t i = p + 1;
        bool closed = false;
        for (; i < end; ++i) {
            if (t[i] == '\\') {
                const char n = i + 1 < end ? t[i + 1] : '\0';
                if (n == 'n' || n == '\\' || n == '"' || n == '\'') {
                    if (reason.size() <= std::size_t(kDialogueMaxTextBytes))
                        c.disabledReason.escapeAt.push_back(int(reason.size()));
                    reason += n == 'n' ? '\n' : n;
                } else {
                    err(l, i, n ? 2 : 1, "bad-escape",
                        n ? std::string("unknown escape `\\") + n + "` in the reason" : "a `\\` ends the reason",
                        "The escapes of a reason are `\\n` (line break), `\\\\` (backslash), `\\\"` and `\\'` (a "
                        "quote).");
                    if (!n) break;
                }
                if (n) ++i;
            } else if (t[i] == q) {
                closed = true;
                break;
            } else {
                reason += t[i];
            }
        }
        if (!closed) {
            err(l, p, 1, "bad-choice", "the reason is not closed", "Close it with the same quote that opened it.");
            return;
        }
        for (std::size_t k = i + 1; k < end; ++k)
            if (!is_space(t[k])) {
                err(l, k, 1, "bad-choice", "nothing may follow the reason inside the brackets",
                    "Close the bracket after the reason.");
                break;
            }
        if (reason.empty()) {
            err(l, p, 2, "bad-choice", "the reason is empty", "Write the reason or drop `else \"...\"`.");
            return;
        }
        if (int(reason.size()) > kDialogueMaxTextBytes) {
            err(l, p, 1, "text-too-long", "the reason is over " + std::to_string(kDialogueMaxTextBytes) + " bytes",
                "Shorten it.");
            return;
        }
        std::string braceError;
        (void)scan_placeholders(reason, &braceError);
        if (!braceError.empty())
            err(l, p, 1, "bad-placeholder", braceError,
                "A placeholder is `{name}` (a variable); write `{{` and `}}` for literal braces.");
        c.disabledReason.text = std::move(reason);
        c.disabledReason.line = l.no;
        c.disabledReason.column = col(l, p);
        c.disabledReason.bodyColumn = col(l, p + 1);
    }
};

}  // namespace

DialogueParse parse_dialogue(std::string_view text, std::string_view file) { return Parser(text, file).run(); }

// ---------------------------------------------------------------------------------------------------------------- texts --
namespace {

template <typename F>
void walk_stmts(const std::vector<DialogueStmt>& stmts, F&& f) {
    for (const DialogueStmt& s : stmts) {
        f(s);
        for (const DialogueChoice& c : s.choices) walk_stmts(c.body, f);
        for (const DialogueBranch& b : s.branches) walk_stmts(b.body, f);
    }
}

// Statements in the order they are written: a choice (`fc`), then its body, then the next choice. `fs` sees each statement first.
template <typename Stmts, typename FS, typename FC>
void walk_in_file_order(Stmts& stmts, FS&& fs, FC&& fc) {
    for (auto& s : stmts) {
        fs(s);
        for (auto& c : s.choices) {
            fc(c);
            walk_in_file_order(c.body, fs, fc);
        }
        for (auto& b : s.branches) walk_in_file_order(b.body, fs, fc);
    }
}

}  // namespace

std::vector<DialogueTextRef> dialogue_texts(const DialogueDoc& doc) {
    std::vector<DialogueTextRef> out;
    for (const DialogueNode& n : doc.nodes) {
        auto add = [&](const DialogueText& t, const char* kind, const std::string& speaker, bool explicitId, int line) {
            DialogueTextRef r;
            r.id = t.id;
            r.key = dialogue_text_key(doc.stem, t.id);
            r.kind = kind;
            r.node = n.name;
            r.speaker = speaker;
            r.text = t.text;
            r.explicitId = explicitId;
            r.line = line > 0 ? line : t.line;
            r.column = t.column;
            out.push_back(std::move(r));
        };
        walk_in_file_order(
            n.body,
            [&](const DialogueStmt& s) {
                if (s.kind == DialogueStmtKind::Line) add(s.text, "line", s.speaker, s.text.explicitId, s.text.line);
            },
            [&](const DialogueChoice& c) {
                add(c.text, "choice", std::string(), c.text.explicitId, c.text.line);
                if (!c.disabledReason.text.empty()) {
                    DialogueText why = c.disabledReason;
                    if (why.id.empty()) why.id = dialogue_reason_id(c.text.id);
                    add(why, "reason", std::string(), c.text.explicitId,
                        c.disabledReason.line > 0 ? c.disabledReason.line : c.line);
                }
            });
    }
    return out;
}

int assign_dialogue_ids(DialogueDoc& doc) {
    std::set<std::string> used;
    for (const DialogueNode& n : doc.nodes)
        walk_stmts(n.body, [&](const DialogueStmt& s) {
            if (s.kind == DialogueStmtKind::Line && s.text.explicitId) used.insert(s.text.id);
            for (const DialogueChoice& c : s.choices)
                if (c.text.explicitId) used.insert(c.text.id);
        });
    int set = 0;
    auto assign = [&](DialogueText& t, const std::string& node, const std::string& speaker) {
        if (t.explicitId) return;
        const std::string base = doc.stem + '\0' + node + '\0' + speaker + '\0' + t.text;
        for (int n = 1;; ++n) {
            std::string input = base;
            if (n > 1) input += std::string(1, '\0') + std::to_string(n);
            std::uint64_t h = 14695981039346656037ULL;  // FNV-1a, 64 bit
            for (unsigned char ch : input) h = (h ^ ch) * 1099511628211ULL;
            char buf[8];
            std::snprintf(buf, sizeof buf, "%06x", unsigned(h >> 40));
            if (used.insert(buf).second) {
                t.id = buf;
                t.explicitId = true;
                ++set;
                return;
            }
        }
    };
    for (DialogueNode& n : doc.nodes)
        walk_in_file_order(
            n.body,
            [&](DialogueStmt& s) {
                if (s.kind == DialogueStmtKind::Line) assign(s.text, n.name, s.speaker);
            },
            [&](DialogueChoice& c) {
                assign(c.text, n.name, std::string());
                if (!c.disabledReason.text.empty()) {
                    c.disabledReason.id = dialogue_reason_id(c.text.id);
                    c.disabledReason.explicitId = c.text.explicitId;
                }
            });
    return set;
}

// ---------------------------------------------------------------------------------------------------------------- check --
namespace {

using Kind = ExprValue::Kind;

std::optional<Kind> infer_kind(const Expr& e, int idx, const std::map<std::string, Kind>& vars) {
    const ExprNode& n = e.nodes[std::size_t(idx)];
    switch (n.kind) {
        case ExprNodeKind::Literal: return n.value.kind;
        case ExprNodeKind::Variable: {
            auto it = vars.find(n.name);
            if (it == vars.end()) return std::nullopt;
            return it->second;
        }
        case ExprNodeKind::Unary: return n.op == ExprOp::Not ? Kind::Bool : Kind::Number;
        case ExprNodeKind::Binary:
            switch (n.op) {
                case ExprOp::Add: {
                    const auto l = infer_kind(e, n.args[0], vars);
                    const auto r = infer_kind(e, n.args[1], vars);
                    if (l && r && *l == *r && *l != Kind::Bool) return l;
                    return std::nullopt;
                }
                case ExprOp::Sub:
                case ExprOp::Mul:
                case ExprOp::Div:
                case ExprOp::Mod: return Kind::Number;
                default: return Kind::Bool;
            }
        case ExprNodeKind::Call: {
            const std::string& f = n.name;
            if (f == "str" || f == "lower" || f == "upper") return Kind::Text;
            if (f == "contains") return Kind::Bool;
            return Kind::Number;
        }
    }
    return std::nullopt;
}

// A condition that is plainly never true: `false`, `not true`.
bool constant_false(const Expr& e) {
    if (e.empty()) return false;
    const ExprNode& r = e.nodes[std::size_t(e.root)];
    if (r.kind == ExprNodeKind::Literal) return r.value.kind == Kind::Bool && !r.value.boolean;
    if (r.kind == ExprNodeKind::Unary && r.op == ExprOp::Not) {
        const ExprNode& i = e.nodes[std::size_t(r.args[0])];
        return i.kind == ExprNodeKind::Literal && i.value.kind == Kind::Bool && i.value.boolean;
    }
    return false;
}

// Whether the flow can fall off the end of a block (neither `end` nor `->` on every path).
bool falls_off(const std::vector<DialogueStmt>& stmts) {
    for (const DialogueStmt& s : stmts) {
        if (s.kind == DialogueStmtKind::End || s.kind == DialogueStmtKind::Jump) return false;
        if (s.kind == DialogueStmtKind::If) {
            bool hasElse = false, allEnd = true;
            for (const DialogueBranch& b : s.branches) {
                hasElse = hasElse || b.isElse;
                allEnd = allEnd && !falls_off(b.body);
            }
            if (hasElse && allEnd) return false;
        }
        if (s.kind == DialogueStmtKind::Choices && !s.choices.empty()) {
            bool allEnd = true;
            for (const DialogueChoice& c : s.choices) allEnd = allEnd && !falls_off(c.body);
            if (allEnd) return false;
        }
    }
    return true;
}

void jump_targets(const std::vector<DialogueStmt>& stmts, std::vector<std::string>& out) {
    walk_stmts(stmts, [&](const DialogueStmt& s) {
        if (s.kind == DialogueStmtKind::Jump) out.push_back(s.target);
    });
}

}  // namespace

std::vector<DialogueIssue> check_dialogue(const DialogueDoc& doc, const DialogueCheckOptions& options) {
    std::vector<DialogueIssue> out;
    auto add = [&](int line, int column, int length, DialogueSeverity sev, const char* code, std::string msg,
                   std::string hint) {
        DialogueIssue i;
        i.file = doc.file;
        i.line = std::max(line, 1);
        i.column = std::max(column, 1);
        i.length = std::max(length, 1);
        i.severity = sev;
        i.code = code;
        i.message = std::move(msg);
        i.hint = std::move(hint);
        out.push_back(std::move(i));
    };
    const auto error = [&](int line, int column, int length, const char* code, std::string msg, std::string hint) {
        add(line, column, length, DialogueSeverity::Error, code, std::move(msg), std::move(hint));
    };
    const auto warn = [&](int line, int column, int length, const char* code, std::string msg, std::string hint) {
        add(line, column, length, DialogueSeverity::Warning, code, std::move(msg), std::move(hint));
    };

    const std::vector<std::string> nodes = node_names(doc);
    const std::vector<std::string> vars = var_names(doc);
    std::map<std::string, Kind> varKinds;
    for (const DialogueVar& v : doc.vars) varKinds[v.name] = v.initial.kind;
    std::vector<std::string> speakers = doc.speakers;
    if (!speakers.empty())
        for (const std::string& s : options.knownSpeakers)
            if (std::find(speakers.begin(), speakers.end(), s) == speakers.end()) speakers.push_back(s);

    if (!doc.stem.empty() && !std::all_of(doc.stem.begin(), doc.stem.end(), [](char c) { return is_id_char(c); }))
        error(doc.startLine > 0 ? doc.startLine : 1, doc.startLine > 0 ? doc.startColumn : 1, 1, "bad-stem",
              "the file name `" + doc.stem + "` is not a valid dialogue name",
              "Rename the file: its name (without `.dialogue`) is letters, digits, `_` and `-`; it names the "
              "localization keys and voice folder.");
    // @start
    if (!doc.start.empty() && !doc.find_node(doc.start))
        error(doc.startLine > 0 ? doc.startLine : 1, doc.startLine > 0 ? doc.startColumn : 1,
              std::max(1, int(doc.start.size())), "missing-target",
              "`@start " + doc.start + "` names a node that does not exist", did_you_mean(doc.start, nodes));

    // An expression: its variables and its visits() calls. `line`/`column` are those of the statement that holds it.
    auto check_expr = [&](const Expr& e, int line) {
        if (e.empty()) return;
        // The node columns are columns of the line (parse_dialogue shifted them), so issues point at the exact token.
        std::set<std::string> seen;
        for (const ExprNode& n : e.nodes) {
            if (n.kind != ExprNodeKind::Variable || varKinds.count(n.name) || !seen.insert(n.name).second) continue;
            error(line, n.column, n.length, "unknown-variable", "the variable $" + n.name + " is not declared",
                  did_you_mean(n.name, vars) +
                      (vars.empty() ? "Declare it at the top of the file: `@var " + n.name + " = 0`." : std::string()));
        }
        for (const ExprCall& call : expr_host_calls(e)) {
            if (call.name != kDialogueVisitsFunction || call.literalArgs.empty()) continue;
            const auto& a = call.literalArgs[0];
            if (!a) continue;
            if (a->kind != Kind::Text) {
                error(line, call.column, call.length, "bad-visits", "visits() takes the name of a node as text",
                      "Example: `visits(\"greeting\")`.");
            } else if (!doc.find_node(a->text)) {
                error(line, call.column, call.length, "missing-target",
                      "visits(\"" + a->text + "\") names a node that does not exist", did_you_mean(a->text, nodes));
            }
        }
    };
    auto check_condition = [&](const Expr& e, int line, const char* what) {
        if (e.empty()) return;
        check_expr(e, line);
        const auto k = infer_kind(e, e.root, varKinds);
        const ExprNode& top = e.nodes[std::size_t(e.root)];
        if (k && *k != Kind::Bool)
            error(line, top.column, top.length, "bad-condition",
                  std::string(what) + " needs a true / false condition, this gives a " + expr_kind_name(*k),
                  "Compare it: `$gold > 0`, `$name == \"x\"`.");
    };
    auto check_text = [&](const DialogueText& t, int line) {
        std::vector<std::size_t> at;
        const std::vector<std::string> names = scan_placeholders(t.text, nullptr, &at);
        for (std::size_t k = 0; k < names.size(); ++k) {
            const std::string& name = names[k];
            if (varKinds.count(name)) continue;
            // The column of the `{`: the text's first character, the characters before it, and one more for each escape
            // before it (`\n` is two characters of the file and one of the text).
            int column = t.column;
            if (t.bodyColumn > 0) {
                column = t.bodyColumn + chars_in(std::string_view(t.text).substr(0, at[k]));
                for (int e : t.escapeAt)
                    if (std::size_t(e) < at[k]) ++column;
            }
            error(line, column, chars_in(name) + 2, "unknown-placeholder",
                  "the placeholder {" + name + "} is not a variable",
                  did_you_mean(name, vars) +
                      (vars.empty() ? "Declare it with `@var " + name + " = 0`, or write `{{` for a literal brace."
                                    : std::string()));
        }
    };

    std::vector<std::pair<std::string, std::vector<std::string>>> edges;
    for (const DialogueNode& n : doc.nodes) {
        std::vector<std::string> targets;
        jump_targets(n.body, targets);
        edges.emplace_back(n.name, std::move(targets));
        walk_stmts(n.body, [&](const DialogueStmt& s) {
            switch (s.kind) {
                case DialogueStmtKind::Line:
                    if (!speakers.empty() && !s.speaker.empty() &&
                        std::find(speakers.begin(), speakers.end(), s.speaker) == speakers.end())
                        error(s.line, s.column, int(s.speaker.size()), "unknown-speaker",
                              "`" + s.speaker + "` is not in `@speakers`", did_you_mean(s.speaker, speakers));
                    check_text(s.text, s.text.line > 0 ? s.text.line : s.line);
                    break;
                case DialogueStmtKind::Choices: {
                    bool allHidden = !s.choices.empty();
                    for (const DialogueChoice& c : s.choices) {
                        const int line = c.line > 0 ? c.line : s.line;
                        check_condition(c.showIf, line, "`[if ...]`");
                        check_condition(c.enableIf, line, "`[enable ...]`");
                        check_text(c.text, line);
                        if (!c.disabledReason.text.empty())
                            check_text(c.disabledReason, c.disabledReason.line > 0 ? c.disabledReason.line : line);
                        allHidden = allHidden && constant_false(c.showIf);
                    }
                    if (int(s.choices.size()) > kDialogueMaxChoices)
                        error(s.line, s.column, 1, "too-many-choices",
                              "more than " + std::to_string(kDialogueMaxChoices) + " options in one list",
                              "Split the list.");
                    if (allHidden)
                        warn(s.line, s.column, 1, "no-listable-choice", "no option of this list can ever be listed",
                             "Every option has a condition that is always false.");
                    break;
                }
                case DialogueStmtKind::If:
                    for (const DialogueBranch& b : s.branches)
                        check_condition(b.cond, b.line > 0 ? b.line : s.line, "`if`");
                    break;
                case DialogueStmtKind::Set: {
                    check_expr(s.value, s.line);
                    const auto it = varKinds.find(s.variable);
                    if (it == varKinds.end()) {
                        error(s.line, s.variableColumn > 0 ? s.variableColumn : s.column, chars_in(s.variable) + 1,
                              "unknown-variable", "the variable $" + s.variable + " is not declared",
                              did_you_mean(s.variable, vars) +
                                  (vars.empty() ? "Declare it at the top of the file: `@var " + s.variable + " = 0`."
                                                : std::string()));
                        break;
                    }
                    if (s.value.empty()) break;
                    const ExprNode& top = s.value.nodes[std::size_t(s.value.root)];
                    const auto k = infer_kind(s.value, s.value.root, varKinds);
                    if (s.compound == ExprOp::None) {
                        if (k && *k != it->second)
                            error(s.line, top.column, top.length, "type-mismatch",
                                  "$" + s.variable + " is a " + expr_kind_name(it->second) +
                                      " (from its `@var`) and this value is a " + expr_kind_name(*k),
                                  "A variable keeps its kind. Use `str(x)` to make text, or declare another variable.");
                    } else if (s.compound == ExprOp::Add) {
                        if (it->second == Kind::Bool)
                            error(s.line, top.column, top.length, "type-mismatch",
                                  "`+=` does not work on $" + s.variable + ", which is a bool",
                                  "Use `set $" + s.variable + " = ...`.");
                        else if (k && *k != it->second)
                            error(s.line, top.column, top.length, "type-mismatch",
                                  "$" + s.variable + " is a " + expr_kind_name(it->second) + " and `+=` adds a " +
                                      expr_kind_name(*k),
                                  "Both sides must be the same kind.");
                    } else {
                        if (it->second != Kind::Number)
                            error(s.line, top.column, top.length, "type-mismatch",
                                  "`-=`, `*=` and `/=` need a number, and $" + s.variable + " is a " +
                                      expr_kind_name(it->second),
                                  "Use `set $" + s.variable + " = ...`.");
                        else if (k && *k != Kind::Number)
                            error(s.line, top.column, top.length, "type-mismatch",
                                  "this value is a " + std::string(expr_kind_name(*k)) +
                                      ", the operator needs a number",
                                  "Use a number.");
                    }
                    break;
                }
                case DialogueStmtKind::Jump:
                    if (s.target != kDialogueEndTarget && !doc.find_node(s.target))
                        error(s.line, s.targetColumn > 0 ? s.targetColumn : s.column,
                              s.targetColumn > 0 ? std::max(1, int(s.target.size())) : 2, "missing-target",
                              "`-> " + s.target + "` jumps to a node that does not exist",
                              did_you_mean(s.target, nodes));
                    break;
                case DialogueStmtKind::Call:
                    if (!options.knownCalls.empty() && std::find(options.knownCalls.begin(), options.knownCalls.end(),
                                                                 s.callName) == options.knownCalls.end())
                        error(s.line, s.column, 4, "unknown-call",
                              "the game has no handler for `call " + s.callName + "`",
                              did_you_mean(s.callName, options.knownCalls));
                    if (int(s.callArgs.size()) > kDialogueMaxCallArgs)
                        error(s.line, s.column, 4, "too-many-arguments",
                              "a `call` takes at most " + std::to_string(kDialogueMaxCallArgs) + " arguments",
                              "Pass fewer values.");
                    for (const Expr& a : s.callArgs) check_expr(a, s.line);
                    break;
                case DialogueStmtKind::End: break;
            }
        });
        if (falls_off(n.body))
            warn(n.endLine > 0 ? n.endLine : n.line, 1, 1, "dead-end",
                 "the node `" + n.name + "` ends without `end` or `->`",
                 "Write `end` after its last line to say the conversation ends here on purpose.");
    }

    // Ids.
    std::map<std::string, int> firstLine;
    std::set<std::string> ownIds;
    for (const DialogueTextRef& r : dialogue_texts(doc)) {
        if (r.kind == "reason") continue;
        if (r.explicitId) ownIds.insert(r.id);
        if (r.explicitId) {
            auto [it, fresh] = firstLine.emplace(r.id, r.line);
            if (!fresh)
                error(r.line, r.column, 1, "duplicate-id",
                      "the id `" + r.id + "` is already used on line " + std::to_string(it->second),
                      "Two texts need two ids: remove the `#id:` of the copy and run dialogue.fix_ids.");
        } else {
            warn(r.line, r.column, 1, "missing-id",
                 "this text has no `#id:` (its provisional id is `" + r.id + "`, which changes when lines move)",
                 "Run dialogue.fix_ids to write stable ids; translations and voice files depend on them.");
        }
    }
    for (const DialogueTextRef& r : dialogue_texts(doc))
        if (r.kind == "reason" && r.explicitId && ownIds.count(r.id))
            error(r.line, r.column, 1, "duplicate-id",
                  "the id `" + r.id + "` of this reason is also the id of another text", "Change the id of that text.");

    // Reachability.
    const std::string start = doc.start_node();
    if (!start.empty() && doc.find_node(start)) {
        std::set<std::string> seen{start};
        std::vector<std::string> todo{start};
        while (!todo.empty()) {
            const std::string at = todo.back();
            todo.pop_back();
            for (const auto& e : edges)
                if (e.first == at)
                    for (const std::string& t : e.second)
                        if (doc.find_node(t) && seen.insert(t).second) todo.push_back(t);
        }
        for (const DialogueNode& n : doc.nodes)
            if (!seen.count(n.name))
                warn(n.line, 1, int(n.name.size()) + 3, "unreachable-node",
                     "no node jumps to `" + n.name + "` and the conversation does not start there",
                     "Add `-> " + n.name + "` where it should be reached, set `@start`, or delete the node.");
    }

    std::stable_sort(out.begin(), out.end(), [](const DialogueIssue& a, const DialogueIssue& b) {
        return a.line != b.line ? a.line < b.line : a.column < b.column;
    });
    return out;
}

// --------------------------------------------------------------------------------------------------------------- printer --
namespace {

std::string escape_text(std::string_view s, bool leadingBracket) {
    std::string out;
    for (std::size_t i = 0; i < s.size(); ++i) {
        const char c = s[i];
        if (c == '\\')
            out += "\\\\";
        else if (c == '\n')
            out += "\\n";
        else if (c == '#')
            out += "\\#";
        else if (c == '[' && i == 0 && leadingBracket)
            out += "\\[";
        else
            out += c;
    }
    return out;
}

std::string quote_string(std::string_view s) {
    std::string out = "\"";
    for (char c : s) {
        if (c == '"' || c == '\\') {
            out += '\\';
            out += c;
        } else if (c == '\n') {
            out += "\\n";
        } else {
            out += c;
        }
    }
    return out + "\"";
}

void print_tags(std::string& out, const std::vector<DialogueTag>& tags) {
    for (const DialogueTag& t : tags) {
        out += " #" + t.name;
        if (t.value.empty()) continue;
        const bool plain = t.value.find_first_of(" \t\"\\") == std::string::npos;
        out += ":" + (plain ? t.value : [&] {
                   std::string q = "\"";
                   for (char c : t.value) {
                       if (c == '"' || c == '\\') q += '\\';
                       q += c;
                   }
                   return q + "\"";
               }());
    }
}

void print_text(std::string& out, const DialogueText& t, bool leadingBracket) {
    out += escape_text(t.text, leadingBracket);
    if (t.explicitId) out += " #id:" + t.id;
    print_tags(out, t.tags);
}

const char* compound_text(ExprOp op) {
    switch (op) {
        case ExprOp::Add: return "+=";
        case ExprOp::Sub: return "-=";
        case ExprOp::Mul: return "*=";
        case ExprOp::Div: return "/=";
        default: return "=";
    }
}

void print_block(std::string& out, const std::vector<DialogueStmt>& body, int indent) {
    const std::string pad(std::size_t(indent) * 4, ' ');
    for (const DialogueStmt& s : body) {
        switch (s.kind) {
            case DialogueStmtKind::Line:
                out += pad + s.speaker + ": ";
                print_text(out, s.text, false);
                out += "\n";
                break;
            case DialogueStmtKind::Choices:
                for (const DialogueChoice& c : s.choices) {
                    out += pad + "*";
                    if (!c.showIf.empty()) out += " [if " + expr_to_string(c.showIf, true) + "]";
                    if (!c.enableIf.empty()) {
                        out += " [enable " + expr_to_string(c.enableIf, true);
                        if (!c.disabledReason.text.empty()) out += " else " + quote_string(c.disabledReason.text);
                        out += "]";
                    }
                    if (c.once) out += " [once]";
                    out += " ";
                    print_text(out, c.text, true);
                    out += "\n";
                    print_block(out, c.body, indent + 1);
                }
                break;
            case DialogueStmtKind::If:
                for (std::size_t i = 0; i < s.branches.size(); ++i) {
                    const DialogueBranch& b = s.branches[i];
                    if (b.isElse)
                        out += pad + "else\n";
                    else
                        out += pad + (i == 0 ? "if " : "elif ") + expr_to_string(b.cond, true) + "\n";
                    print_block(out, b.body, indent + 1);
                }
                break;
            case DialogueStmtKind::Set:
                out += pad + "set $" + s.variable + " " + compound_text(s.compound) + " " +
                       expr_to_string(s.value, true) + "\n";
                break;
            case DialogueStmtKind::Jump: out += pad + "-> " + s.target + "\n"; break;
            case DialogueStmtKind::Call: {
                out += pad + "call " + s.callName + "(";
                for (std::size_t i = 0; i < s.callArgs.size(); ++i)
                    out += (i ? ", " : "") + expr_to_string(s.callArgs[i], true);
                out += ")\n";
                break;
            }
            case DialogueStmtKind::End: out += pad + "end\n"; break;
        }
    }
}

}  // namespace

std::string print_dialogue(const DialogueDoc& doc) {
    std::string out;
    auto comment = [&](const std::string& c) { out += c.empty() ? "//\n" : "// " + c + "\n"; };
    for (const std::string& c : doc.comments) comment(c);
    if (!doc.start.empty()) out += "@start " + doc.start + "\n";
    if (!doc.speakers.empty()) {
        out += "@speakers ";
        for (std::size_t i = 0; i < doc.speakers.size(); ++i) out += (i ? ", " : "") + doc.speakers[i];
        out += "\n";
    }
    for (const DialogueVar& v : doc.vars) out += "@var " + v.name + " = " + v.initial.display() + "\n";
    bool blank = !out.empty();  // a blank line separates the header from the first node
    for (const DialogueNode& n : doc.nodes) {
        if (blank) out += "\n";
        blank = true;
        for (const std::string& c : n.comments) comment(c);
        out += "== " + n.name;
        print_tags(out, n.tags);
        out += "\n";
        print_block(out, n.body, 0);
    }
    return out;
}

// ------------------------------------------------------------------------------------------------------------- loading --
namespace {

struct CacheEntry {
    std::int64_t mtime = 0;
    std::int64_t size = 0;
    std::uint64_t hash = 0;
    std::shared_ptr<const DialogueDoc> doc;
};
std::mutex g_mutex;
std::map<std::string, CacheEntry>& cache() {
    static auto* c =
        new std::map<std::string, CacheEntry>();  // leaked: a conversation may run while statics are destroyed
    return *c;
}
std::uint64_t content_hash(std::string_view text) {
    std::uint64_t h = 14695981039346656037ULL;
    for (unsigned char c : text) h = (h ^ c) * 1099511628211ULL;
    return h;
}

}  // namespace

Result<std::shared_ptr<const DialogueDoc>> load_dialogue(std::string_view pathView,
                                                         std::vector<DialogueIssue>* issues) {
    const std::string path(pathView);
    const std::int64_t mtime = fs::modified_time(path);
    const std::int64_t size = fs::file_size(path);
    const std::int64_t nowNs = fs::file_time_ns(std::filesystem::file_time_type::clock::now());
    std::shared_ptr<const DialogueDoc> cached;
    std::uint64_t cachedHash = 0;
    VfxCacheUse use = VfxCacheUse::Parse;
    {
        std::lock_guard lock(g_mutex);
        auto it = cache().find(path);
        if (it != cache().end()) {
            use = vfx_cache_use(mtime, size, nowNs, true, it->second.mtime, it->second.size, issues != nullptr);
            if (use != VfxCacheUse::Parse) {
                cached = it->second.doc;
                cachedHash = it->second.hash;
            }
        }
    }
    if (use == VfxCacheUse::Trust) return cached;
    auto text = fs::read_text(path);
    if (!text)
        return make_error(path + ": cannot read the dialogue: " + text.error().message,
                          text.error().hint.empty() ? "Dialogues are *.dialogue files; check the path."
                                                    : text.error().hint);
    const std::uint64_t hash = content_hash(*text);
    if (cached && hash == cachedHash) return cached;
    DialogueParse parsed = parse_dialogue(*text, path);
    // Only the syntax errors fail a load: what check_dialogue finds (a missing target, an unknown variable) is reported in `issues`
    // and left to dialogue.check and project.validate, so a game still plays the rest of the conversation.
    const DialogueIssue* firstError = nullptr;
    for (const DialogueIssue& i : parsed.issues)
        if (i.severity == DialogueSeverity::Error) {
            firstError = &i;
            break;
        }
    std::string failure;
    if (firstError) failure = dialogue_issue_text(*firstError);
    if (issues) {
        *issues = parsed.issues;
        std::vector<DialogueIssue> checks = check_dialogue(parsed.doc);
        issues->insert(issues->end(), checks.begin(), checks.end());
    }
    if (firstError)
        return make_error(failure, "Fix the dialogue file (docs/DIALOGUE.md); `dialogue.check` lists every problem.");
    auto doc = std::make_shared<DialogueDoc>(std::move(parsed.doc));
    doc->mtime = mtime;
    std::shared_ptr<const DialogueDoc> shared = doc;
    std::lock_guard lock(g_mutex);
    cache()[path] = CacheEntry{mtime, size, hash, shared};
    return shared;
}

void clear_dialogue_cache() {
    std::lock_guard lock(g_mutex);
    cache().clear();
}

}  // namespace fa
