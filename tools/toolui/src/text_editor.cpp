// The commands of a text editor over a TextBuffer (fa/toolui/text_editor.h). Every change is a list of edits in order
// and apart from one another, made from the last to the first, so the places of the ones still to do do not move.
#include "fa/toolui/text_editor.h"

#include <algorithm>

#include "fa/core/text_edit.h"
#include "fa/core/utf8.h"

namespace fa::toolui {

namespace te = fa::text_edit;

namespace {

bool blank(char c) { return c == ' ' || c == '\t'; }

std::size_t indent_length(std::string_view line) {
    std::size_t n = 0;
    while (n < line.size() && blank(line[n])) ++n;
    return n;
}

// Where a place of the text is after `edits` (in order and apart) were made in it. At an insertion, `after` says which
// side of the new text it stays on; inside what was replaced it stays as far in as the new text goes.
class Shift {
public:
    explicit Shift(const std::vector<TextEdit>& edits) : edits_(edits), before_(edits.size() + 1, 0) {
        for (std::size_t i = 0; i < edits.size(); ++i)
            before_[i + 1] =
                before_[i] + std::ptrdiff_t(edits[i].text.size()) - std::ptrdiff_t(edits[i].end - edits[i].begin);
    }
    std::size_t map(std::size_t at, bool after) const {
        const auto it = std::upper_bound(edits_.begin(), edits_.end(), at,
                                         [](std::size_t a, const TextEdit& e) { return a < e.begin; });
        if (it == edits_.begin()) return at;
        const std::size_t i = std::size_t(it - edits_.begin()) - 1;
        const TextEdit& e = edits_[i];
        if (at > e.end || (at == e.end && e.end > e.begin)) return std::size_t(std::ptrdiff_t(at) + before_[i + 1]);
        const std::size_t start = std::size_t(std::ptrdiff_t(e.begin) + before_[i]);
        if (e.begin == e.end) return after ? start + e.text.size() : start;
        return start + std::min(at - e.begin, e.text.size());
    }
    // The place right after what edit `i` wrote.
    std::size_t end_of(std::size_t i) const {
        return std::size_t(std::ptrdiff_t(edits_[i].begin) + before_[i]) + edits_[i].text.size();
    }

private:
    const std::vector<TextEdit>& edits_;
    std::vector<std::ptrdiff_t> before_;
};

// Bytes [begin, end) to be replaced with `with`.
struct Splice {
    std::size_t begin = 0, end = 0;
    std::string_view with;
};

constexpr std::size_t kJoinGap = 4096;  // pieces this near are worth one copy of what is between them

// Replaces pieces that are in order and apart, all in the text as it is. Those near one another or on the same line are
// made as one, so a line is copied a few times and not once for every piece on it. `removed` takes what each one took.
void splice(TextBuffer& buffer, const std::vector<Splice>& pieces, std::vector<std::string>* removed) {
    std::size_t grown = 0;
    for (const Splice& p : pieces) grown += p.with.size() - std::min(p.with.size(), p.end - p.begin);
    // Near the limit, one piece alone could be refused that the others make room for.
    const bool whole = buffer.size() + grown > TextBuffer::kMaxBytes;
    // From the end: what stands before a group keeps its place.
    for (std::size_t last = pieces.size(); last > 0;) {
        std::size_t first = last - 1;
        while (first > 0 && (whole || pieces[first].begin - pieces[first - 1].end <= kJoinGap ||
                             buffer.line_of(pieces[first].begin) == buffer.line_of(pieces[first - 1].end)))
            --first;
        const std::size_t begin = pieces[first].begin, end = pieces[last - 1].end;
        const std::string old = buffer.slice(begin, end);
        std::string made;
        std::size_t at = begin;
        for (std::size_t i = first; i < last; ++i) {
            const Splice& p = pieces[i];
            made.append(old, at - begin, p.begin - at);
            made += p.with;
            if (removed) (*removed)[i] = old.substr(p.begin - begin, p.end - p.begin);
            at = p.end;
        }
        buffer.replace(begin, end, made);
        last = first;
    }
}

}  // namespace

TextLanguage text_language(std::string_view name) {
    const auto is = [name](std::initializer_list<std::string_view> names) {
        return std::find(names.begin(), names.end(), name) != names.end();
    };
    TextLanguage out;
    if (is({"js", "javascript", "ts", "typescript", "c", "h", "cpp", "hpp", "cs", "glsl", "java", "swift", "kotlin",
            "kt", "rust", "rs", "go"})) {
        out = {"//", "/*", "*/", "()[]{}", "{[("};
    } else if (is({"json", "jsonc"})) {
        out = {"//", "/*", "*/", "()[]{}", "{["};
    } else if (is({"py", "python"})) {
        out = {"#", "", "", "()[]{}", ":{[("};
    } else if (is({"sh", "yaml", "yml", "toml", "cmake"})) {
        out = {"#", "", "", "()[]{}", "{[("};
    } else if (is({"lua", "sql"})) {
        out = {"--", "", "", "()[]{}", "{[("};
    } else if (is({"css"})) {
        out = {"", "/*", "*/", "()[]{}", "{[("};
    } else if (is({"html", "xml", "svg", "md", "markdown"})) {
        out = {"", "<!--", "-->", "()[]{}", ""};
    }
    return out;
}

bool TextEditor::set_text(std::string_view text) {
    if (!buffer_.set_text(text)) return false;
    undo_.clear();
    redo_.clear();
    historyBytes_ = 0;
    set({TextCaret{}}, 0);
    return true;
}

// ---- Carets ---------------------------------------------------------------------------------------------------------

std::size_t TextEditor::snap(std::size_t at) const {
    if (at >= buffer_.size()) return buffer_.size();
    const std::size_t line = buffer_.line_of(at);
    const std::size_t start = buffer_.line_start(line);
    const std::string_view text = buffer_.line(line);
    if (at - start >= text.size()) return start + text.size();  // between "\r" and "\n": before both
    return start + te::grapheme_start(text, at - start);
}

std::size_t TextEditor::snap_after(std::size_t at) const {
    const std::size_t before = snap(at);
    if (before >= at) return before;
    const std::size_t line = buffer_.line_of(before);
    const std::size_t start = buffer_.line_start(line);
    const std::string_view text = buffer_.line(line);
    // Between "\r" and "\n" the next place is the start of the next line.
    if (before - start >= text.size()) return std::min(buffer_.size(), before + buffer_.line_end(line).size());
    return start + te::next_grapheme(text, before - start);
}

// Sorts and merges: two selections that overlap, or a caret on the edge of one, become one.
void TextEditor::set(std::vector<TextCaret> carets, std::size_t primary) {
    if (carets.empty()) carets.push_back({});
    primary = std::min(primary, carets.size() - 1);
    std::vector<std::size_t> order(carets.size());
    for (std::size_t i = 0; i < order.size(); ++i) order[i] = i;
    std::stable_sort(order.begin(), order.end(), [&](std::size_t a, std::size_t b) {
        if (carets[a].begin() != carets[b].begin()) return carets[a].begin() < carets[b].begin();
        return carets[a].end() < carets[b].end();
    });
    std::vector<TextCaret> out;
    out.reserve(carets.size());
    std::size_t outPrimary = 0, outLast = 0;
    for (const std::size_t i : order) {
        const TextCaret& c = carets[i];
        const bool joins = !out.empty() && (c.begin() < out.back().end() ||
                                            (c.begin() == out.back().end() && (c.empty() || out.back().empty())));
        if (!joins) {
            out.push_back(c);
        } else {
            TextCaret& into = out.back();
            const TextCaret& lead = i == primary ? c : into;
            const bool backwards = lead.head < lead.anchor;
            const std::size_t a = std::min(into.begin(), c.begin()), b = std::max(into.end(), c.end());
            into.anchor = backwards ? b : a;
            into.head = backwards ? a : b;
            into.goal = lead.goal;
        }
        if (i == primary) outPrimary = out.size() - 1;
        if (i == last_) outLast = out.size() - 1;
    }
    carets_ = std::move(out);
    primary_ = outPrimary;
    last_ = last_ < order.size() ? outLast : outPrimary;
}

void TextEditor::moved() {
    ++moves_;
    seal();
}

void TextEditor::seal() {
    if (!undo_.empty()) undo_.back().open = false;
}

void TextEditor::select(std::size_t anchor, std::size_t head) {
    last_ = 0;
    set({TextCaret{snap(anchor), snap(head)}}, 0);
    moved();
}

void TextEditor::set_caret(std::size_t at, bool extend) { select(extend ? caret().anchor : at, at); }

void TextEditor::add_caret(std::size_t at) {
    at = snap(at);
    std::vector<TextCaret> carets = carets_;
    for (std::size_t i = 0; i < carets.size() && carets.size() > 1; ++i) {
        if (at < carets[i].begin() || at > carets[i].end()) continue;
        carets.erase(carets.begin() + std::ptrdiff_t(i));
        last_ = 0;
        set(std::move(carets), primary_ > i ? primary_ - 1 : primary_);
        moved();
        return;
    }
    if (carets.size() >= kMaxCarets) return;
    carets.push_back({at, at});
    last_ = carets.size() - 1;
    set(std::move(carets), last_);
    moved();
}

void TextEditor::set_head(std::size_t at) {
    std::vector<TextCaret> carets = carets_;
    last_ = std::min(last_, carets.size() - 1);
    carets[last_].head = snap(at);
    carets[last_].goal = -1;
    set(std::move(carets), last_);
    moved();
}

void TextEditor::select_all() { select(0, buffer_.size()); }

void TextEditor::select_word(std::size_t at, bool add) {
    at = std::min(at, buffer_.size());
    const std::size_t line = buffer_.line_of(at);
    const std::size_t start = buffer_.line_start(line);
    const auto [a, b] = te::word_range(buffer_.line(line), at - start);
    std::vector<TextCaret> carets = add ? carets_ : std::vector<TextCaret>{};
    if (carets.size() >= kMaxCarets) return;
    carets.push_back({start + a, start + b});
    last_ = carets.size() - 1;
    set(std::move(carets), last_);
    moved();
}

void TextEditor::select_line(std::size_t line, bool add) {
    line = std::min(line, buffer_.line_count() - 1);
    const std::size_t start = buffer_.line_start(line);
    std::vector<TextCaret> carets = add ? carets_ : std::vector<TextCaret>{};
    if (carets.size() >= kMaxCarets) return;
    carets.push_back({start, start + buffer_.line(line).size() + buffer_.line_end(line).size()});
    last_ = carets.size() - 1;
    set(std::move(carets), last_);
    moved();
}

std::size_t TextEditor::column_of(std::size_t at) const {
    at = std::min(at, buffer_.size());
    const std::size_t line = buffer_.line_of(at);
    const std::string_view text = buffer_.line(line);
    const std::size_t stop = std::min(at - buffer_.line_start(line), text.size());
    const std::size_t tab = std::size_t(std::max(1, options.tabWidth));
    std::size_t column = 0;
    for (std::size_t i = 0; i < stop; i = te::next_grapheme(text, i))
        column += text[i] == '\t' ? tab - column % tab : 1;
    return column;
}

std::size_t TextEditor::offset_at(std::size_t line, std::size_t column) const {
    line = std::min(line, buffer_.line_count() - 1);
    const std::string_view text = buffer_.line(line);
    const std::size_t tab = std::size_t(std::max(1, options.tabWidth));
    std::size_t at = 0, here = 0;
    while (at < text.size() && here < column) {
        const std::size_t width = text[at] == '\t' ? tab - here % tab : 1;
        if (here + width > column && column - here < (width + 1) / 2) break;  // nearer the tab's start
        here += width;
        at = te::next_grapheme(text, at);
    }
    return buffer_.line_start(line) + at;
}

void TextEditor::select_columns(std::size_t anchorLine, std::size_t anchorColumn, std::size_t headLine,
                                std::size_t headColumn) {
    const std::size_t lines = buffer_.line_count();
    anchorLine = std::min(anchorLine, lines - 1);
    headLine = std::min(headLine, lines - 1);
    std::vector<TextCaret> carets;
    const std::ptrdiff_t step = headLine < anchorLine ? -1 : 1;
    for (std::size_t line = anchorLine;; line = std::size_t(std::ptrdiff_t(line) + step)) {
        carets.push_back({offset_at(line, anchorColumn), offset_at(line, headColumn)});
        if (line == headLine || carets.size() >= kMaxCarets) break;
    }
    last_ = carets.size() - 1;
    set(std::move(carets), last_);
    moved();
}

void TextEditor::add_caret_vertical(int direction) {
    if (carets_.size() >= kMaxCarets) return;
    const TextCaret& from = direction < 0 ? carets_.front() : carets_.back();
    const std::size_t line = buffer_.line_of(from.head);
    if (direction < 0 ? line == 0 : line + 1 >= buffer_.line_count()) return;
    const float goal = from.goal >= 0 ? from.goal : float(column_of(from.head));
    const std::size_t at = offset_at(direction < 0 ? line - 1 : line + 1, std::size_t(goal));
    std::vector<TextCaret> carets = carets_;
    carets.push_back({at, at, goal});
    last_ = carets.size() - 1;
    set(std::move(carets), last_);
    moved();
}

bool TextEditor::add_next_occurrence() {
    const TextCaret current = caret();
    if (current.empty()) {
        select_word(current.head);
        return !caret().empty();
    }
    if (carets_.size() >= kMaxCarets) return false;
    const std::string what = buffer_.slice(current.begin(), current.end());
    const auto free_place = [&](std::size_t at) {
        const bool taken = std::any_of(carets_.begin(), carets_.end(), [&](const TextCaret& c) {
            return at < c.end() && at + what.size() > c.begin();
        });
        return !taken && snap(at) == at && snap(at + what.size()) == at + what.size();
    };
    // After the last selection, then from the start, a piece at a time: what it costs is how far the next one is. A
    // place that is selected already is passed by.
    constexpr std::size_t kPiece = 64 * 1024;
    // A piece is at least as long as what is looked for, so no byte is copied more than twice.
    const std::size_t step = std::max(kPiece, what.size());
    std::size_t from = carets_.back().end();
    for (int round = 0; round < 2; ++round, from = 0) {
        for (; from < buffer_.size(); from += step) {
            const std::string piece = buffer_.slice(from, from + step + what.size() - 1);
            for (std::size_t at = piece.find(what); at != std::string::npos; at = piece.find(what, at + 1)) {
                if (!free_place(from + at)) continue;
                std::vector<TextCaret> carets = carets_;
                carets.push_back({from + at, from + at + what.size()});
                last_ = carets.size() - 1;
                set(std::move(carets), last_);
                moved();
                return true;
            }
        }
    }
    return false;
}

bool TextEditor::collapse() {
    if (carets_.size() > 1) {
        const TextCaret keep = caret();
        last_ = 0;
        set({keep}, 0);
    } else if (!carets_[0].empty()) {
        carets_[0].anchor = carets_[0].head;
    } else {
        return false;
    }
    moved();
    return true;
}

void TextEditor::move(TextMove how, bool extend, const TextRows* rows, std::size_t page) {
    std::vector<TextCaret> carets = carets_;
    for (TextCaret& c : carets) {
        const std::size_t line = buffer_.line_of(c.head);
        const std::size_t start = buffer_.line_start(line);
        const std::string_view text = buffer_.line(line);
        const std::size_t in = std::min(c.head - start, text.size());
        std::size_t to = c.head;
        float goal = -1;
        switch (how) {
            case TextMove::Left:
                if (!extend && !c.empty())
                    to = c.begin();
                else if (in > 0)
                    to = start + te::prev_grapheme(text, in);
                else if (line > 0)
                    to = buffer_.line_stop(line - 1);
                break;
            case TextMove::Right:
                if (!extend && !c.empty())
                    to = c.end();
                else if (in < text.size())
                    to = start + te::next_grapheme(text, in);
                else if (line + 1 < buffer_.line_count())
                    to = buffer_.line_start(line + 1);
                break;
            case TextMove::WordLeft:
                if (in > 0)
                    to = start + te::prev_word(text, in);
                else if (line > 0)
                    to = buffer_.line_stop(line - 1);
                break;
            case TextMove::WordRight:
                if (in < text.size())
                    to = start + te::next_word(text, in);
                else if (line + 1 < buffer_.line_count())
                    to = buffer_.line_start(line + 1);
                break;
            case TextMove::LineStart: {
                const std::size_t row = rows ? rows->row_begin(c.head) : start;
                if (row != start) {
                    to = row;
                } else {
                    const std::size_t first = start + indent_length(text);
                    to = c.head == first ? start : first;
                }
                break;
            }
            case TextMove::LineEnd: to = rows ? rows->row_end(c.head) : start + text.size(); break;
            case TextMove::Up:
            case TextMove::Down:
            case TextMove::PageUp:
            case TextMove::PageDown: {
                const bool up = how == TextMove::Up || how == TextMove::PageUp;
                const std::size_t count =
                    how == TextMove::Up || how == TextMove::Down ? 1 : std::max<std::size_t>(page, 1);
                goal = c.goal;
                if (rows) {
                    const std::ptrdiff_t by = std::ptrdiff_t(count);
                    to = rows->vertical(c.head, up ? -by : by, goal);
                } else {
                    if (goal < 0) goal = float(column_of(c.head));
                    if (up && line == 0)
                        to = 0;
                    else if (!up && line + 1 == buffer_.line_count())
                        to = buffer_.size();
                    else
                        to = offset_at(up ? line - std::min(line, count) : line + count, std::size_t(goal));
                }
                break;
            }
            case TextMove::Start: to = 0; break;
            case TextMove::End: to = buffer_.size(); break;
        }
        c.head = snap(to);
        c.goal = goal;
        if (!extend) c.anchor = c.head;
    }
    set(std::move(carets), primary_);
    moved();
}

void TextEditor::go_to_line(std::size_t line, std::size_t column) { set_caret(offset_at(line, column)); }

std::optional<std::pair<std::size_t, std::size_t>>
TextEditor::matching_bracket(std::size_t at, const std::function<bool(std::size_t)>& skip, std::size_t limit) const {
    const std::string& pairs = language.brackets;
    const auto bracket_at = [&](std::size_t p) -> std::size_t {
        if (p >= buffer_.size()) return std::string::npos;
        const std::size_t line = buffer_.line_of(p);
        const std::string_view text = buffer_.line(line);
        const std::size_t in = p - buffer_.line_start(line);
        if (in >= text.size() || (skip && skip(p))) return std::string::npos;
        return pairs.find(text[in]);
    };
    std::size_t which = bracket_at(at);
    if (which == std::string::npos && at > 0) which = bracket_at(--at);
    if (which == std::string::npos) return std::nullopt;
    const bool forward = which % 2 == 0;
    if (forward && which + 1 >= pairs.size()) return std::nullopt;
    const char same = pairs[which], other = pairs[forward ? which + 1 : which - 1];

    std::size_t line = buffer_.line_of(at);
    std::size_t start = buffer_.line_start(line);
    std::string_view text = buffer_.line(line);
    std::size_t in = at - start, seen = 0, depth = 0;
    while (seen++ < limit) {
        if (forward) {
            if (++in >= text.size()) {
                if (++line >= buffer_.line_count()) break;
                start = buffer_.line_start(line);
                text = buffer_.line(line);
                in = std::size_t(0) - 1;
                continue;
            }
        } else {
            if (in == 0 || text.empty()) {
                if (line == 0) break;
                text = buffer_.line(--line);
                start = buffer_.line_start(line);
                in = text.size();
                continue;
            }
            --in;
        }
        const char ch = text[in];
        if ((ch != same && ch != other) || (skip && skip(start + in))) continue;
        if (ch == same)
            ++depth;
        else if (depth == 0)
            return std::make_pair(at, start + in);
        else
            --depth;
    }
    return std::nullopt;
}

// ---- Editing --------------------------------------------------------------------------------------------------------

std::string TextEditor::with_line_ends(std::string_view text) const {
    const std::string_view end = buffer_.newline();
    std::string out;
    out.reserve(text.size());
    // What is between two line ends is appended whole: a paste of megabytes waits for this.
    std::size_t from = 0, lf = text.find('\n'), cr = text.find('\r');
    while (true) {
        if (lf < from) lf = text.find('\n', from);
        if (cr < from) cr = text.find('\r', from);
        const std::size_t at = std::min(lf, cr);
        out += text.substr(from, at == std::string_view::npos ? at : at - from);
        if (at == std::string_view::npos) return out;
        from = at + (at == cr && at + 1 < text.size() && text[at + 1] == '\n' ? 2 : 1);
        out += end;
    }
}

std::string TextEditor::indent_unit() const {
    return options.insertSpaces ? std::string(std::size_t(std::max(1, options.tabWidth)), ' ') : std::string("\t");
}

bool TextEditor::fit(std::vector<TextEdit>& edits) const {
    if (options.maxLength == 0) return true;
    std::size_t kept = buffer_.code_points();
    for (const TextEdit& e : edits)
        if (e.end > e.begin) kept -= std::min(kept, utf8_length(buffer_.slice(e.begin, e.end)));
    std::size_t room = kept >= options.maxLength ? 0 : options.maxLength - kept;
    bool cut = false;
    for (TextEdit& e : edits) {
        const std::size_t n = utf8_length(e.text);
        if (n <= room) {
            room -= n;
            continue;
        }
        // Whole graphemes only, never half of an emoji sequence.
        std::size_t at = 0, used = 0;
        while (at < e.text.size()) {
            const std::size_t next = te::next_grapheme(e.text, at);
            const std::size_t more = utf8_length(std::string_view(e.text).substr(at, next - at));
            if (used + more > room) break;
            used += more;
            at = next;
        }
        e.text.resize(at);
        room -= used;
        cut = true;
    }
    if (!cut) return true;
    // Nothing fitted: a selection is not deleted just because what would replace it was too long.
    return std::any_of(edits.begin(), edits.end(), [](const TextEdit& e) { return !e.text.empty(); });
}

bool TextEditor::commit(std::vector<TextEdit>& edits, std::vector<TextCaret> after, std::size_t primary, Kind kind) {
    std::size_t total = buffer_.size();
    for (const TextEdit& e : edits) total = total - (e.end - e.begin) + e.text.size();
    if (total > TextBuffer::kMaxBytes) return false;  // all of it or nothing
    Step step;
    step.before = carets_;
    step.primaryBefore = primary_;
    step.kind = kind;
    std::vector<Splice> pieces;
    pieces.reserve(edits.size());
    bool wrote = false;
    for (const TextEdit& e : edits) {
        if (e.begin == e.end && e.text.empty()) continue;
        pieces.push_back({e.begin, e.end, e.text});
        wrote = wrote || !e.text.empty();
    }
    if (pieces.empty()) return false;
    std::vector<std::string> removed(pieces.size());
    splice(buffer_, pieces, &removed);
    // Kept from the end of the text to its start: each one's place then holds for the text the ones before left.
    step.subs.reserve(pieces.size());
    for (std::size_t i = pieces.size(); i-- > 0;)
        step.subs.push_back({pieces[i].begin, std::move(removed[i]), std::string(pieces[i].with)});
    // What was written may join what follows into one grapheme: the caret goes past it, never back.
    const auto place = [&](std::size_t at) { return wrote ? snap_after(at) : snap(at); };
    for (TextCaret& c : after) {
        c.anchor = place(c.anchor);
        c.head = place(c.head);
        c.goal = -1;
    }
    last_ = primary;
    set(std::move(after), primary);
    ++moves_;
    step.after = carets_;
    step.primaryAfter = primary_;
    record(std::move(step));
    return true;
}

void TextEditor::record(Step step) {
    redo_.clear();
    const auto cost = [](const Sub& s) { return s.removed.size() + s.added.size() + sizeof(Sub); };
    const auto same = [](const std::vector<TextCaret>& a, const std::vector<TextCaret>& b) {
        return a.size() == b.size() && std::equal(a.begin(), a.end(), b.begin(), [](const auto& x, const auto& y) {
                   return x.anchor == y.anchor && x.head == y.head;
               });
    };
    const auto space = [](const std::string& s) { return !s.empty() && (blank(s.front()) || s.front() == '\n'); };

    Step* last = undo_.empty() ? nullptr : &undo_.back();
    bool join = last && last->open && step.kind != Kind::Other && step.kind == last->kind &&
                same(step.before, last->after) && step.subs.size() == step.before.size() && !step.subs.empty();
    if (join) {
        // A word and the spaces before it go together: typing a space after a letter starts a step of its own.
        const Sub& now = step.subs.front();
        const Sub& then = last->subs.back();
        if (step.kind == Kind::Typing) join = !(space(now.added) && !then.added.empty() && !blank(then.added.back()));
        if (step.kind == Kind::Backspace) join = !(!space(now.removed) && space(then.removed));
        if (step.kind == Kind::Delete)
            join = !(space(now.removed) && !then.removed.empty() && !blank(then.removed.back()));
    }
    if (!join) {
        for (const Sub& s : step.subs) step.bytes += cost(s);
        step.bytes += (step.before.size() + step.after.size()) * sizeof(TextCaret);
        historyBytes_ += step.bytes;
        undo_.push_back(std::move(step));
        trim_history();
        return;
    }
    for (Sub& s : step.subs) {
        // With one caret, one long run is one piece.
        if (step.before.size() == 1) {
            Sub& p = last->subs.back();
            if (s.removed.empty() && s.at == p.at + p.added.size()) {
                p.added += s.added;
                last->bytes += s.added.size();
                historyBytes_ += s.added.size();
                continue;
            }
            if (s.added.empty() && p.added.empty() && s.at + s.removed.size() == p.at) {
                p.removed.insert(0, s.removed);
                p.at = s.at;
                last->bytes += s.removed.size();
                historyBytes_ += s.removed.size();
                continue;
            }
            if (s.added.empty() && p.added.empty() && s.at == p.at) {
                p.removed += s.removed;
                last->bytes += s.removed.size();
                historyBytes_ += s.removed.size();
                continue;
            }
        }
        last->bytes += cost(s);
        historyBytes_ += cost(s);
        last->subs.push_back(std::move(s));
    }
    last->after = std::move(step.after);
    last->primaryAfter = step.primaryAfter;
    trim_history();
}

void TextEditor::trim_history() {
    while (undo_.size() > 1 && (undo_.size() > kMaxSteps || historyBytes_ > kMaxHistoryBytes)) {
        historyBytes_ -= std::min(historyBytes_, undo_.front().bytes);
        undo_.pop_front();
    }
}

bool TextEditor::type(std::vector<TextEdit>& edits, Kind kind) {
    if (options.readOnly || !fit(edits)) return false;
    const Shift shift(edits);
    std::vector<TextCaret> after;
    after.reserve(edits.size());
    for (std::size_t i = 0; i < edits.size(); ++i) {
        const std::size_t at = shift.end_of(i);
        after.push_back({at, at});
    }
    return commit(edits, std::move(after), primary_, kind);
}

bool TextEditor::rewrite(std::vector<TextEdit>& edits) {
    if (options.readOnly || edits.empty()) return false;
    if (options.maxLength > 0) {
        std::size_t before = 0, added = 0;
        for (const TextEdit& e : edits) {
            before += utf8_length(buffer_.slice(e.begin, e.end));
            added += utf8_length(e.text);
        }
        if (added > before && buffer_.code_points() - before + added > options.maxLength) return false;
    }
    const Shift shift(edits);
    std::vector<TextCaret> after = carets_;
    for (TextCaret& c : after) {
        // The end of a selection keeps what was written after it, the start of one what was written before it.
        const bool forwards = c.anchor < c.head, backwards = c.head < c.anchor;
        c.anchor = shift.map(c.anchor, !forwards);
        c.head = shift.map(c.head, !backwards);
    }
    return commit(edits, std::move(after), primary_, Kind::Other);
}

std::string TextEditor::selected_text() const {
    std::string out;
    for (const TextCaret& c : carets_) {
        if (c.empty()) continue;
        if (!out.empty()) out += buffer_.newline();
        out += buffer_.slice(c.begin(), c.end());
    }
    return out;
}

bool TextEditor::insert(std::string_view typed) {
    if (typed.empty()) return false;
    const std::string text = with_line_ends(typed);
    std::vector<TextEdit> edits;
    for (const TextCaret& c : carets_) edits.push_back({c.begin(), c.end(), text});
    const bool lines = typed.find_first_of("\r\n") != std::string_view::npos;
    return type(edits, lines ? Kind::Other : Kind::Typing);
}

bool TextEditor::paste(std::string_view pasted) {
    if (pasted.empty()) return false;
    const std::string text = with_line_ends(pasted);
    const std::string_view end = buffer_.newline();
    std::vector<std::string> parts;
    if (carets_.size() > 1) {
        std::string_view rest = text;
        if (rest.ends_with(end)) rest.remove_suffix(end.size());
        while (parts.size() <= carets_.size()) {
            const std::size_t at = rest.find(end);
            parts.emplace_back(rest.substr(0, at));
            if (at == std::string_view::npos) break;
            rest.remove_prefix(at + end.size());
        }
    }
    std::vector<TextEdit> edits;
    edits.reserve(carets_.size());
    for (std::size_t i = 0; i < carets_.size(); ++i)
        edits.push_back({carets_[i].begin(), carets_[i].end(), parts.size() == carets_.size() ? parts[i] : text});
    return type(edits, Kind::Other);
}

bool TextEditor::new_line() {
    std::vector<TextEdit> edits;
    std::vector<std::size_t> inside;  // where each caret stays within what its edit writes
    for (const TextCaret& c : carets_) {
        const std::size_t line = buffer_.line_of(c.begin());
        const std::string_view text = buffer_.line(line);
        const std::size_t in = std::min(c.begin() - buffer_.line_start(line), text.size());
        const std::string indent(text.substr(0, std::min(indent_length(text), in)));
        std::size_t back = in;
        while (back > 0 && blank(text[back - 1])) --back;
        const bool opens = back > 0 && language.indentAfter.find(text[back - 1]) != std::string::npos;
        std::string add(buffer_.newline());
        add += indent;
        if (opens) add += indent_unit();
        const std::size_t caretAt = add.size();
        // Between a pair of brackets the closer goes to a line of its own.
        if (opens && c.end() < buffer_.size()) {
            const std::size_t pair = language.brackets.find(text[back - 1]);
            const std::string next = buffer_.slice(c.end(), c.end() + 1);
            if (pair != std::string::npos && pair % 2 == 0 && pair + 1 < language.brackets.size() && !next.empty() &&
                next[0] == language.brackets[pair + 1]) {
                add += buffer_.newline();
                add += indent;
            }
        }
        inside.push_back(add.size() - caretAt);
        edits.push_back({c.begin(), c.end(), std::move(add)});
    }
    if (options.readOnly || !fit(edits)) return false;
    const Shift shift(edits);
    std::vector<TextCaret> after;
    for (std::size_t i = 0; i < edits.size(); ++i) {
        const std::size_t end = shift.end_of(i);
        const std::size_t at = end - std::min(inside[i], edits[i].text.size());
        after.push_back({at, at});
    }
    return commit(edits, std::move(after), primary_, Kind::Other);
}

bool TextEditor::remove(bool word, bool forward) {
    if (options.readOnly) return false;
    std::vector<TextEdit> edits;
    edits.reserve(carets_.size());
    bool selection = false;
    for (const TextCaret& c : carets_) {
        std::size_t a = c.begin(), b = c.end();
        if (c.empty()) {
            const std::size_t line = buffer_.line_of(c.head);
            const std::size_t start = buffer_.line_start(line);
            const std::string_view text = buffer_.line(line);
            const std::size_t in = std::min(c.head - start, text.size());
            if (forward) {
                if (in < text.size())
                    b = start + (word ? te::next_word(text, in) : te::next_grapheme(text, in));
                else if (line + 1 < buffer_.line_count())
                    b = buffer_.line_start(line + 1);
            } else {
                if (in > 0)
                    a = start + (word ? te::prev_word(text, in) : te::prev_grapheme(text, in));
                else if (line > 0)
                    a = buffer_.line_stop(line - 1);
            }
        } else {
            selection = true;
        }
        // A word taken by one caret may reach into the one before.
        if (!edits.empty()) a = std::max(a, edits.back().end);
        if (b < a) b = a;
        edits.push_back({a, b, {}});
    }
    const Shift shift(edits);
    std::vector<TextCaret> after;
    after.reserve(edits.size());
    for (std::size_t i = 0; i < edits.size(); ++i) after.push_back({shift.end_of(i), shift.end_of(i)});
    const Kind kind = selection || word ? Kind::Other : forward ? Kind::Delete : Kind::Backspace;
    return commit(edits, std::move(after), primary_, kind);
}

bool TextEditor::backspace(bool word) { return remove(word, false); }

bool TextEditor::delete_forward(bool word) { return remove(word, true); }

std::string TextEditor::cut() {
    std::string out = selected_text();
    if (out.empty() || options.readOnly) return out;
    std::vector<TextEdit> edits;
    for (const TextCaret& c : carets_) edits.push_back({c.begin(), c.end(), {}});
    type(edits, Kind::Other);
    return out;
}

std::vector<std::size_t> TextEditor::selected_lines() const {
    std::vector<std::size_t> out;
    for (const TextCaret& c : carets_) {
        const std::size_t first = buffer_.line_of(c.begin());
        std::size_t last = buffer_.line_of(c.end());
        // A selection that ends at the start of a line does not take that line.
        if (!c.empty() && last > first && c.end() == buffer_.line_start(last)) --last;
        for (std::size_t line = out.empty() ? first : std::max(first, out.back() + 1); line <= last; ++line)
            out.push_back(line);
    }
    return out;
}

bool TextEditor::tab() {
    const bool several = std::any_of(carets_.begin(), carets_.end(), [&](const TextCaret& c) {
        return buffer_.line_of(c.begin()) != buffer_.line_of(c.end());
    });
    if (several) return indent();
    const std::size_t width = std::size_t(std::max(1, options.tabWidth));
    std::vector<TextEdit> edits;
    for (const TextCaret& c : carets_) {
        std::string add =
            options.insertSpaces ? std::string(width - column_of(c.begin()) % width, ' ') : std::string("\t");
        edits.push_back({c.begin(), c.end(), std::move(add)});
    }
    return type(edits, Kind::Other);
}

bool TextEditor::indent() {
    const std::vector<std::size_t> lines = selected_lines();
    const std::string unit = indent_unit();
    std::vector<TextEdit> edits;
    edits.reserve(lines.size());
    for (const std::size_t line : lines) {
        if (buffer_.line(line).empty() && lines.size() > 1) continue;  // no spaces left on blank lines
        const std::size_t at = buffer_.line_start(line);
        edits.push_back({at, at, unit});
    }
    return rewrite(edits);
}

bool TextEditor::outdent() {
    const std::size_t width = std::size_t(std::max(1, options.tabWidth));
    std::vector<TextEdit> edits;
    for (const std::size_t line : selected_lines()) {
        const std::string_view text = buffer_.line(line);
        std::size_t n = 0;
        if (!text.empty() && text[0] == '\t')
            n = 1;
        else
            while (n < width && n < text.size() && text[n] == ' ') ++n;
        const std::size_t at = buffer_.line_start(line);
        if (n > 0) edits.push_back({at, at + n, {}});
    }
    return rewrite(edits);
}

bool TextEditor::toggle_comment() {
    std::vector<TextEdit> edits;
    const std::vector<std::size_t> lines = selected_lines();
    if (!language.lineComment.empty()) {
        const std::string& mark = language.lineComment;
        // Commented when every line that says something is; else they all get the mark at the least indent.
        bool commented = true, any = false;
        std::size_t least = std::size_t(-1);
        for (const std::size_t line : lines) {
            const std::string_view text = buffer_.line(line);
            const std::size_t in = indent_length(text);
            if (in == text.size()) continue;
            any = true;
            least = std::min(least, in);
            if (!text.substr(in).starts_with(mark)) commented = false;
        }
        for (const std::size_t line : lines) {
            const std::string_view text = buffer_.line(line);
            const std::size_t in = indent_length(text);
            const std::size_t start = buffer_.line_start(line);
            if (in == text.size() && (any || lines.size() > 1)) continue;
            if (any && commented) {
                std::size_t n = mark.size();
                if (in + n < text.size() && text[in + n] == ' ') ++n;
                edits.push_back({start + in, start + in + n, {}});
            } else {
                const std::size_t at = start + (any ? least : in);
                edits.push_back({at, at, mark + " "});
            }
        }
        return rewrite(edits);
    }
    if (language.blockOpen.empty()) return false;
    const std::string& open = language.blockOpen;
    const std::string& close = language.blockClose;
    std::size_t done = 0;
    for (const TextCaret& c : carets_) {
        std::size_t a = c.begin(), b = c.end();
        if (c.empty()) {
            const std::size_t line = buffer_.line_of(a);
            a = buffer_.line_start(line) + indent_length(buffer_.line(line));
            b = buffer_.line_stop(line);
        }
        if (a < done) continue;  // two carets on one line
        const std::string text = buffer_.slice(a, b);
        if (text.size() >= open.size() + close.size() && text.starts_with(open) && text.ends_with(close)) {
            std::size_t head = open.size(), tail = close.size();
            if (head < text.size() - tail && text[head] == ' ') ++head;
            if (text.size() - tail > head && text[text.size() - tail - 1] == ' ') ++tail;
            edits.push_back({a, a + head, {}});
            edits.push_back({b - tail, b, {}});
        } else {
            edits.push_back({a, a, open + " "});
            if (b > a)
                edits.push_back({b, b, " " + close});
            else
                edits.back().text += " " + close;
        }
        done = b + 1;
    }
    return rewrite(edits);
}

bool TextEditor::replace(std::vector<TextEdit> edits) {
    std::size_t done = 0;
    for (TextEdit& e : edits) {
        e.begin = std::min(e.begin, buffer_.size());
        e.end = std::clamp(e.end, e.begin, buffer_.size());
        if (e.begin < done) return false;
        done = e.end;
        e.text = with_line_ends(e.text);
    }
    return rewrite(edits);
}

// ---- Undo, redo and changes from outside ------------------------------------------------------------------------------

// Whether making a step again (or taking it back) stays within the buffer's bytes: a change from outside may have
// grown the text since.
bool TextEditor::has_room(const Step& step, bool back) const {
    std::size_t total = buffer_.size();
    for (const Sub& s : step.subs) total += back ? s.removed.size() : s.added.size();
    for (const Sub& s : step.subs) total -= std::min(total, back ? s.added.size() : s.removed.size());
    return total <= TextBuffer::kMaxBytes;
}

void TextEditor::play(const std::vector<Sub>& subs, bool back) {
    // The replaces come one after the other; the ones that go one way through the text are made together, each at its
    // place in the text as the run found it.
    std::vector<Splice> run;
    int way = 0;                // -1 towards the start, 1 towards the end, 0 not known yet
    std::size_t end = 0;        // after what the last one towards the end wrote, in the text as it is by then
    std::ptrdiff_t longer = 0;  // how much longer the run has made the text
    const auto flush = [&] {
        if (way < 0) std::reverse(run.begin(), run.end());
        splice(buffer_, run, nullptr);
        run.clear();
        way = 0;
        longer = 0;
    };
    for (std::size_t k = 0; k < subs.size(); ++k) {
        const Sub& s = subs[back ? subs.size() - 1 - k : k];
        const std::size_t length = back ? s.added.size() : s.removed.size();
        const std::string& with = back ? s.removed : s.added;
        const bool earlier = !run.empty() && way <= 0 && s.at + length <= run.back().begin;
        const bool later = !run.empty() && way >= 0 && s.at >= end;
        if (!earlier && !later) flush();
        if (!run.empty()) way = later ? 1 : -1;
        const std::size_t at = later ? std::size_t(std::ptrdiff_t(s.at) - longer) : s.at;
        run.push_back({at, at + length, with});
        end = s.at + with.size();
        longer += std::ptrdiff_t(with.size()) - std::ptrdiff_t(length);
    }
    flush();
}

bool TextEditor::undo() {
    if (options.readOnly || undo_.empty() || !has_room(undo_.back(), true)) return false;
    Step step = std::move(undo_.back());
    undo_.pop_back();
    historyBytes_ -= std::min(historyBytes_, step.bytes);
    play(step.subs, true);
    last_ = step.primaryBefore;
    set(step.before, step.primaryBefore);
    ++moves_;
    step.open = false;
    redo_.push_back(std::move(step));
    seal();
    return true;
}

bool TextEditor::redo() {
    if (options.readOnly || redo_.empty() || !has_room(redo_.back(), false)) return false;
    Step step = std::move(redo_.back());
    redo_.pop_back();
    play(step.subs, false);
    last_ = step.primaryAfter;
    set(step.after, step.primaryAfter);
    ++moves_;
    historyBytes_ += step.bytes;
    undo_.push_back(std::move(step));
    return true;
}

bool TextEditor::apply(const std::vector<TextEdit>& edits) {
    bool changed = false;
    for (TextEdit e : edits) {
        e.begin = std::min(e.begin, buffer_.size());
        e.end = std::clamp(e.end, e.begin, buffer_.size());
        if (e.begin == e.end && e.text.empty()) continue;
        if (!buffer_.replace(e.begin, e.end, e.text)) return false;
        changed = true;
        const std::vector<TextEdit> one{e};
        const Shift shift(one);
        std::vector<TextCaret> carets = carets_;
        for (TextCaret& c : carets) {
            c.anchor = snap(shift.map(c.anchor, false));
            c.head = snap(shift.map(c.head, false));
        }
        set(std::move(carets), primary_);
        rebase(e);
    }
    if (changed) moved();
    return changed;
}

// Moves the history over a change it did not make. Going back from the newest step, the change is carried into the text
// each step was made in; a step it wrote over, and every one older than that, is forgotten.
void TextEditor::rebase(const TextEdit& edit) {
    const auto shifted = [](std::vector<TextCaret>& carets, const TextEdit& e) {
        const std::vector<TextEdit> one{e};
        const Shift shift(one);
        for (TextCaret& c : carets) {
            c.anchor = shift.map(c.anchor, false);
            c.head = shift.map(c.head, false);
        }
    };
    // Undo: the newest piece of the newest step ends where the text is now.
    TextEdit e = edit;
    std::size_t keep = undo_.size();
    while (keep > 0) {
        Step& step = undo_[keep - 1];
        shifted(step.after, e);
        bool clash = false;
        for (std::size_t i = step.subs.size(); i-- > 0 && !clash;) {
            Sub& s = step.subs[i];
            const std::size_t end = s.at + s.added.size();
            if (e.end <= s.at) {
                s.at = s.at - (e.end - e.begin) + e.text.size();
            } else if (e.begin >= end) {
                // Past what the piece wrote: in the text before it, the change stands where it did.
                e.begin = e.begin - s.added.size() + s.removed.size();
                e.end = e.end - s.added.size() + s.removed.size();
            } else {
                clash = true;
            }
        }
        if (clash) break;
        shifted(step.before, e);
        step.open = false;
        --keep;
    }
    for (std::size_t i = 0; i < keep; ++i) historyBytes_ -= std::min(historyBytes_, undo_[i].bytes);
    undo_.erase(undo_.begin(), undo_.begin() + std::ptrdiff_t(keep));

    // Redo: the last step of the list is the next one to make, on the text as it is.
    e = edit;
    std::size_t from = redo_.size();
    while (from > 0) {
        Step& step = redo_[from - 1];
        shifted(step.before, e);
        bool clash = false;
        for (Sub& s : step.subs) {
            const std::size_t end = s.at + s.removed.size();
            if (e.end <= s.at) {
                s.at = s.at - (e.end - e.begin) + e.text.size();
            } else if (e.begin >= end) {
                e.begin = e.begin - s.removed.size() + s.added.size();
                e.end = e.end - s.removed.size() + s.added.size();
            } else {
                clash = true;
                break;
            }
        }
        if (clash) break;
        shifted(step.after, e);
        --from;
    }
    redo_.erase(redo_.begin(), redo_.begin() + std::ptrdiff_t(from));
}

}  // namespace fa::toolui
