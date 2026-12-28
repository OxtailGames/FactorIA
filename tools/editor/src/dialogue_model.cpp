// The Dialogue panel's logic with no window (dialogue_model.h).
#include "dialogue_model.h"

#include <algorithm>
#include <cctype>

namespace fa::editor {

namespace {

constexpr const char* kBom = "\xEF\xBB\xBF";

bool name_char(char c) { return std::isalnum(static_cast<unsigned char>(c)) != 0 || c == '_'; }
bool dotted_char(char c) { return name_char(c) || c == '.'; }
bool space_char(char c) { return c == ' ' || c == '\t'; }

// Collects spans in order and fills the gaps between them with Plain.
struct SpanOut {
    std::vector<DialogueSpan> v;
    int pos = 0;
    void add(int b, int e, DialogueSpanKind k) {
        b = std::max(b, pos);
        if (e <= b) return;
        if (b > pos) push(pos, b, DialogueSpanKind::Plain);
        push(b, e, k);
        pos = e;
    }
    void push(int b, int e, DialogueSpanKind k) {
        if (!v.empty() && v.back().kind == k && v.back().end == b)
            v.back().end = e;
        else
            v.push_back({b, e, k});
    }
    std::vector<DialogueSpan> finish(int len) {
        if (pos < len) push(pos, len, DialogueSpanKind::Plain);
        return std::move(v);
    }
};

bool expr_keyword(std::string_view w) {
    return w == "and" || w == "or" || w == "not" || w == "true" || w == "false" || w == "if" || w == "enable" ||
           w == "once" || w == "else";
}

// An expression of a condition, a `set` or a `call`: variables, texts, numbers, the words of the language, function names.
void lex_expr(SpanOut& out, std::string_view line, int from, int to) {
    int i = from;
    while (i < to) {
        const char c = line[std::size_t(i)];
        if (c == '$') {
            int j = i + 1;
            while (j < to && dotted_char(line[std::size_t(j)])) ++j;
            out.add(i, j, DialogueSpanKind::Variable);
            i = j;
        } else if (c == '"' || c == '\'') {
            int j = i + 1;
            while (j < to && line[std::size_t(j)] != c) {
                if (line[std::size_t(j)] == '\\' && j + 1 < to) ++j;
                ++j;
            }
            if (j < to) ++j;
            out.add(i, j, DialogueSpanKind::String);
            i = j;
        } else if (std::isdigit(static_cast<unsigned char>(c)) != 0) {
            int j = i;
            while (j < to &&
                   (std::isdigit(static_cast<unsigned char>(line[std::size_t(j)])) != 0 || line[std::size_t(j)] == '.'))
                ++j;
            out.add(i, j, DialogueSpanKind::Number);
            i = j;
        } else if (std::isalpha(static_cast<unsigned char>(c)) != 0 || c == '_') {
            int j = i;
            while (j < to && name_char(line[std::size_t(j)])) ++j;
            const std::string_view word = line.substr(std::size_t(i), std::size_t(j - i));
            if (expr_keyword(word))
                out.add(i, j, DialogueSpanKind::Keyword);
            else if (j < to && line[std::size_t(j)] == '(')
                out.add(i, j, DialogueSpanKind::Function);
            i = j;
        } else {
            ++i;
        }
    }
}

// The text of a line or a choice, and the tags after it: escapes, {placeholders} and ` #tags`.
void lex_text(SpanOut& out, std::string_view line, int from, int to) {
    int i = from;
    while (i < to) {
        const char c = line[std::size_t(i)];
        if (c == '\\' && i + 1 < to) {
            out.add(i, i + 2, DialogueSpanKind::Escape);
            i += 2;
        } else if ((c == '{' || c == '}') && i + 1 < to && line[std::size_t(i + 1)] == c) {
            out.add(i, i + 2, DialogueSpanKind::Escape);
            i += 2;
        } else if (c == '{') {
            int j = i + 1;
            while (j < to && line[std::size_t(j)] != '}') ++j;
            if (j < to) {
                out.add(i, j + 1, DialogueSpanKind::Placeholder);
                i = j + 1;
            } else {
                ++i;
            }
        } else if (c == '#' && i > from && space_char(line[std::size_t(i - 1)]) && i + 1 < to &&
                   (name_char(line[std::size_t(i + 1)]) || line[std::size_t(i + 1)] == '-' ||
                    line[std::size_t(i + 1)] == '.')) {
            int j = i + 1;
            while (j < to && !space_char(line[std::size_t(j)])) {
                if (line[std::size_t(j)] == '"') {  // #mood:"very happy"
                    ++j;
                    while (j < to && line[std::size_t(j)] != '"') {
                        if (line[std::size_t(j)] == '\\' && j + 1 < to) ++j;
                        ++j;
                    }
                }
                ++j;
            }
            j = std::min(j, to);
            out.add(i, j, DialogueSpanKind::Tag);
            i = j;
        } else {
            ++i;
        }
    }
}

int skip_spaces(std::string_view line, int i, int to) {
    while (i < to && space_char(line[std::size_t(i)])) ++i;
    return i;
}

// The `[...]` conditions after a `*`; returns where the text starts.
int lex_conditions(SpanOut& out, std::string_view line, int i, int to) {
    while (true) {
        i = skip_spaces(line, i, to);
        if (i >= to || line[std::size_t(i)] != '[') return i;
        int j = i + 1;
        char quote = 0;
        while (j < to) {
            const char c = line[std::size_t(j)];
            if (quote != 0) {
                if (c == '\\' && j + 1 < to)
                    ++j;
                else if (c == quote)
                    quote = 0;
            } else if (c == '"' || c == '\'') {
                quote = c;
            } else if (c == ']') {
                break;
            }
            ++j;
        }
        out.add(i, i + 1, DialogueSpanKind::Condition);
        lex_expr(out, line, i + 1, j);
        if (j < to) out.add(j, j + 1, DialogueSpanKind::Condition);
        i = j < to ? j + 1 : to;
    }
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------ highlighting --
std::vector<DialogueSpan> dialogue_highlight_line(std::string_view line) {
    int n = int(line.size());
    while (n > 0 && line[std::size_t(n - 1)] == '\r') --n;
    line = line.substr(0, std::size_t(n));
    SpanOut out;
    const int ind = skip_spaces(line, 0, n);
    if (ind >= n) return {};
    const char first = line[std::size_t(ind)];
    const std::string_view rest = line.substr(std::size_t(ind));

    if (rest.substr(0, 2) == "//") {
        out.add(ind, n, DialogueSpanKind::Comment);
        return out.finish(n);
    }
    if (first == '@' && ind == 0) {
        int j = 1;
        while (j < n && name_char(line[std::size_t(j)])) ++j;
        const std::string_view word = line.substr(0, std::size_t(j));
        out.add(0, j, DialogueSpanKind::Directive);
        int k = skip_spaces(line, j, n);
        if (word == "@var") {
            int e = k;
            while (e < n && dotted_char(line[std::size_t(e)])) ++e;
            out.add(k, e, DialogueSpanKind::Variable);
            lex_expr(out, line, e, n);
        } else if (word == "@start") {
            int e = k;
            while (e < n && name_char(line[std::size_t(e)])) ++e;
            out.add(k, e, DialogueSpanKind::NodeName);
        } else if (word == "@speakers") {
            while (k < n) {
                int e = k;
                while (e < n && name_char(line[std::size_t(e)])) ++e;
                if (e == k) {
                    ++k;
                    continue;
                }
                out.add(k, e, DialogueSpanKind::Speaker);
                k = e;
            }
        }
        return out.finish(n);
    }
    if (rest.substr(0, 2) == "==") {
        out.add(ind, ind + 2, DialogueSpanKind::NodeMark);
        const int k = skip_spaces(line, ind + 2, n);
        int e = k;
        while (e < n && name_char(line[std::size_t(e)])) ++e;
        out.add(k, e, DialogueSpanKind::NodeName);
        lex_text(out, line, e, n);
        return out.finish(n);
    }
    if (first == '*' && (ind + 1 >= n || space_char(line[std::size_t(ind + 1)]) || line[std::size_t(ind + 1)] == '[')) {
        out.add(ind, ind + 1, DialogueSpanKind::ChoiceMark);
        const int t = lex_conditions(out, line, ind + 1, n);
        lex_text(out, line, t, n);
        return out.finish(n);
    }
    if (rest.substr(0, 2) == "->") {
        out.add(ind, ind + 2, DialogueSpanKind::Jump);
        const int k = skip_spaces(line, ind + 2, n);
        int e = k;
        while (e < n && name_char(line[std::size_t(e)])) ++e;
        out.add(k, e, DialogueSpanKind::NodeName);
        return out.finish(n);
    }
    if (first == ':') {
        out.add(ind, ind + 1, DialogueSpanKind::Speaker);
        lex_text(out, line, ind + 1, n);
        return out.finish(n);
    }
    int w = ind;
    while (w < n && name_char(line[std::size_t(w)])) ++w;
    if (w > ind && w < n &&
        line[std::size_t(w)] == ':') {  // `name: text`: a word directly followed by a colon is a speaker
        out.add(ind, w + 1, DialogueSpanKind::Speaker);
        lex_text(out, line, w + 1, n);
        return out.finish(n);
    }
    const std::string_view word = line.substr(std::size_t(ind), std::size_t(w - ind));
    const bool wordEnds = w >= n || space_char(line[std::size_t(w)]);
    if (wordEnds &&
        (word == "if" || word == "elif" || word == "else" || word == "end" || word == "set" || word == "call")) {
        out.add(ind, w, DialogueSpanKind::Keyword);
        if (word == "call") {
            const int k = skip_spaces(line, w, n);
            int e = k;
            while (e < n && dotted_char(line[std::size_t(e)])) ++e;
            out.add(k, e, DialogueSpanKind::Function);
            lex_expr(out, line, e, n);
        } else if (word == "if" || word == "elif" || word == "set") {
            lex_expr(out, line, w, n);
        }
        return out.finish(n);
    }
    return out.finish(n);
}

int dialogue_column_to_byte(std::string_view line, int column) {
    int chars = column - 1;
    std::size_t i = 0;
    while (chars > 0 && i < line.size()) {
        ++i;
        while (i < line.size() && (static_cast<unsigned char>(line[i]) & 0xC0) == 0x80) ++i;
        --chars;
    }
    return int(i);
}

// ------------------------------------------------------------------------------------------------------------------ the file --
DialogueParsed parse_dialogue_text(const std::string& text, const std::string& path) {
    DialogueParsed out;
    out.parse = parse_dialogue(text, path);
    out.issues = out.parse.issues;
    for (DialogueIssue& i : check_dialogue(out.parse.doc)) out.issues.push_back(std::move(i));
    std::stable_sort(out.issues.begin(), out.issues.end(), [](const DialogueIssue& a, const DialogueIssue& b) {
        return a.line != b.line ? a.line < b.line : a.column < b.column;
    });
    return out;
}

void DialogueModel::open(std::string path, std::string_view raw) {
    path_ = std::move(path);
    open_ = true;
    load(raw);
}

void DialogueModel::close() {
    // The stamps go on from where they were: a parse or a view of the closed file never passes for the next one's.
    const std::uint64_t revision = revision_, replaced = replaced_;
    const std::size_t parseAtOnce = parseAtOnce_;
    *this = DialogueModel{};
    parseAtOnce_ = parseAtOnce;
    revision_ = revision + 1;
    replaced_ = replaced + 1;
}

std::string DialogueModel::stem() const {
    std::string s = path_;
    const std::size_t slash = s.find_last_of("/\\");
    if (slash != std::string::npos) s.erase(0, slash + 1);
    const std::string suffix = kDialogueSuffix;
    if (s.size() >= suffix.size() && s.compare(s.size() - suffix.size(), suffix.size(), suffix) == 0)
        s.erase(s.size() - suffix.size());
    return s;
}

void DialogueModel::load(std::string_view raw) {
    savedRaw_ = std::string(raw);
    bom_ = raw.substr(0, 3) == kBom;
    if (bom_) raw.remove_prefix(3);
    const std::size_t firstNl = raw.find('\n');
    crlf_ = firstNl != std::string_view::npos && firstNl > 0 && raw[firstNl - 1] == '\r';
    mixedEol_ = false;
    std::string text;
    text.reserve(raw.size());
    for (std::size_t i = 0; i < raw.size(); ++i) {
        const char c = raw[i];
        if (c == '\r' && i + 1 < raw.size() && raw[i + 1] == '\n') {
            if (!crlf_) mixedEol_ = true;
            continue;
        }
        if (c == '\n' && crlf_ && (i == 0 || raw[i - 1] != '\r')) mixedEol_ = true;
        text += c;
    }
    text_ = text;
    savedText_ = std::move(text);
    keptRaw_.clear();
    dirty_ = conflict_ = missing_ = false;
    ++revision_;
    ++replaced_;
    idle_ = 0;
    relayout();
    if (text_.size() <= parseAtOnce_)
        reparse();
    else
        forget_parse();
}

void DialogueModel::forget_parse() {
    parse_ = {};
    issues_.clear();
    nodeCounts_.clear();
    issuesByLine_.clear();
    errors_ = warnings_ = missingIds_ = 0;
}

void DialogueModel::relayout() {
    lineStart_.clear();
    lineStart_.push_back(0);
    for (std::size_t i = 0; i < text_.size(); ++i)
        if (text_[i] == '\n') lineStart_.push_back(int(i + 1));
    if (spanCache_.size() < lineStart_.size()) spanCache_.resize(lineStart_.size());
    spanValid_.assign(lineStart_.size(), 0);
}

void DialogueModel::edited() {
    ++revision_;
    idle_ = 0;
    relayout();
    dirty_ = text_ != savedText_;
    if (!dirty_) keptRaw_.clear();
}

void DialogueModel::set_text(std::string text) {
    text_ = std::move(text);
    ++replaced_;
    edited();
    reparse();
}

void DialogueModel::tick() {
    if (!stale()) return;
    if (++idle_ >= kReparseIdleTicks) reparse();
}

void DialogueModel::flush() {
    if (stale()) reparse();
}

void DialogueModel::reparse() { adopt(parse_dialogue_text(text_, path_), revision_); }

bool DialogueModel::adopt(DialogueParsed parsed, std::uint64_t revision) {
    if (revision != revision_) return false;
    parse_ = std::move(parsed.parse);
    issues_ = std::move(parsed.issues);
    errors_ = warnings_ = missingIds_ = 0;
    issuesByLine_.assign(std::size_t(line_count()) + 1, {});
    for (std::size_t k = 0; k < issues_.size(); ++k) {
        const DialogueIssue& i = issues_[k];
        (i.severity == DialogueSeverity::Error ? errors_ : warnings_) += 1;
        if (i.code == "missing-id") ++missingIds_;
        const int line = std::clamp(i.line, 1, line_count());
        issuesByLine_[std::size_t(line)].push_back(int(k));
    }
    nodeCounts_.assign(parse_.doc.nodes.size(), {0, 0});
    for (std::size_t n = 0; n < parse_.doc.nodes.size(); ++n) {
        const DialogueNode& node = parse_.doc.nodes[n];
        const int first = std::clamp(node.line, 1, line_count());
        const int last = std::clamp(std::max(node.line, node.endLine), first, line_count());
        for (int line = first; line <= last; ++line)
            for (int k : issuesByLine_[std::size_t(line)])
                (issues_[std::size_t(k)].severity == DialogueSeverity::Error ? nodeCounts_[n].first
                                                                             : nodeCounts_[n].second) += 1;
    }
    parsedRevision_ = revision_;
    ++parseCount_;
    return true;
}

void DialogueModel::node_counts(std::size_t index, int* errors, int* warnings) const {
    const bool in = index < nodeCounts_.size();
    if (errors) *errors = in ? nodeCounts_[index].first : 0;
    if (warnings) *warnings = in ? nodeCounts_[index].second : 0;
}

const std::vector<int>& DialogueModel::issues_on_line(int line) const {
    if (line < 1 || std::size_t(line) >= issuesByLine_.size()) return noIssues_;
    return issuesByLine_[std::size_t(line)];
}

void DialogueModel::issue_counts(int first, int last, int* errors, int* warnings) const {
    int e = 0, w = 0;
    for (const DialogueIssue& i : issues_) {
        if (i.line < first || i.line > last) continue;
        (i.severity == DialogueSeverity::Error ? e : w) += 1;
    }
    if (errors) *errors = e;
    if (warnings) *warnings = w;
}

const DialogueNode* DialogueModel::node_at_line(int line) const {
    for (const DialogueNode& n : parse_.doc.nodes)
        if (line >= n.line && line <= std::max(n.line, n.endLine)) return &n;
    return nullptr;
}

std::string_view DialogueModel::line_view(int index) const {
    if (index < 0 || index >= line_count()) return {};
    const int begin = lineStart_[std::size_t(index)];
    const int end = index + 1 < line_count() ? lineStart_[std::size_t(index) + 1] - 1 : int(text_.size());
    return std::string_view(text_).substr(std::size_t(begin), std::size_t(std::max(0, end - begin)));
}

const std::vector<DialogueSpan>& DialogueModel::spans(int index) {
    static const std::vector<DialogueSpan> none;
    if (index < 0 || index >= line_count()) return none;
    if (!spanValid_[std::size_t(index)]) {
        spanCache_[std::size_t(index)] = dialogue_highlight_line(line_view(index));
        spanValid_[std::size_t(index)] = 1;
    }
    return spanCache_[std::size_t(index)];
}

int DialogueModel::offset_of(int line, int column) const {
    const int index = std::clamp(line - 1, 0, line_count() - 1);
    const int at = lineStart_[std::size_t(index)] + dialogue_column_to_byte(line_view(index), column);
    return std::clamp(at, 0, int(text_.size()));
}

void DialogueModel::position_of(int offset, int* line, int* column) const {
    offset = std::clamp(offset, 0, int(text_.size()));
    const auto it = std::upper_bound(lineStart_.begin(), lineStart_.end(), offset);
    const int index = int(it - lineStart_.begin()) - 1;
    int chars = 0;
    for (int i = lineStart_[std::size_t(index)]; i < offset; ++i)
        if ((static_cast<unsigned char>(text_[std::size_t(i)]) & 0xC0) != 0x80) ++chars;
    if (line) *line = index + 1;
    if (column) *column = chars + 1;
}

// ------------------------------------------------------------------------------------------------------------- on disk --
std::string DialogueModel::raw_for_save() const {
    std::string out = bom_ ? kBom : "";
    if (!crlf_) return out + text_;
    out.reserve(out.size() + text_.size() + text_.size() / 20);
    for (char c : text_) {
        if (c == '\n') out += '\r';
        out += c;
    }
    return out;
}

void DialogueModel::mark_saved(std::string_view rawWritten) {
    savedRaw_ = std::string(rawWritten);
    savedText_ = text_;
    keptRaw_.clear();
    dirty_ = conflict_ = missing_ = mixedEol_ = false;  // what was written has one kind of line end
}

DialogueDisk DialogueModel::disk_changed(std::string_view rawNow) {
    missing_ = false;
    if (rawNow == savedRaw_) {
        conflict_ = false;
        return DialogueDisk::Same;
    }
    if (!keptRaw_.empty() && rawNow == keptRaw_ && dirty_) return DialogueDisk::Same;
    if (!dirty_) {
        load(rawNow);
        return DialogueDisk::Reloaded;
    }
    conflict_ = true;
    keptRaw_ = std::string(rawNow);  // keep_mine() answers for this very content
    return DialogueDisk::Conflict;
}

void DialogueModel::disk_gone() { missing_ = true; }

void DialogueModel::take_disk(std::string_view rawNow) { load(rawNow); }

void DialogueModel::keep_mine() { conflict_ = false; }

}  // namespace fa::editor
