// The editor of several lines and the text area (docs/design/TOOLUI_TEXT.md). Every build works on the lines on screen:
// hit testing, scrolling, colours and marks are asked of TextView a line at a time, and what walks the whole text (a
// search, the states of the colours) does it a slice a build.
#include "fa/toolui/widgets/text.h"

#include <algorithm>
#include <chrono>
#include <charconv>
#include <cmath>
#include <utility>
#include <vector>

#include "fa/core/text_edit.h"
#include "fa/platform/clipboard.h"
#include "fa/toolui/canvas.h"
#include "fa/toolui/text_search.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "widgets/text_view.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace {

constexpr std::size_t kMaxDiagnostics = 10000;   // the ones after are not drawn
constexpr std::size_t kBracketScan = 64 * 1024;  // places looked through for the partner of a bracket
constexpr std::uint64_t kMatchSteps = 200'000;   // of the matches lit on screen, a build
constexpr std::size_t kMaxMatchesPerLine = 500;
constexpr float kMaxWheel = 100000.0f;    // pixels of one build
constexpr double kDragTick = 1.0 / 60.0;  // of a drag that scrolls by itself

enum class Bar : std::uint8_t { None, Find, Replace, GoTo };
enum class Drag : std::uint8_t { None, Text, Column, Thumb };

// What is kept of a view from build to build: where it is scrolled to and what it has worked out.
struct ViewState {
    const TextEditor* editor = nullptr;
    std::uint64_t text = 0;  // the buffer's identity: another text may come to stand where one was
    std::size_t top = 0;     // the first line on screen
    float offset = 0.0f;     // pixels of it above the view
    float scrollX = 0.0f;    // without wrap
    float widest = 0.0f;     // of the lines seen
    std::uint64_t seenMoves = 0;
    TextViewCache cache;
    TextHighlight highlight;
    // The partner of the bracket at the caret, and the column of the caret, for a revision and a caret.
    bool known = false;
    std::uint64_t knownRevision = 0;
    std::size_t knownHead = 0, column = 0;
    std::optional<std::pair<std::size_t, std::size_t>> bracket;
    // The pointer.
    Drag drag = Drag::None;
    int granularity = 1;  // 1: characters, 2: words, 3: lines
    std::size_t anchorBegin = 0, anchorEnd = 0, anchorLine = 0, anchorColumn = 0;
    float grab = 0.0f;       // where the thumb was taken, from its top
    bool tabEscape = false;  // Escape was pressed: the next Tab leaves
    // Find, replace and go to line.
    Bar bar = Bar::None;
    bool focusBar = false;
    std::string findText, replaceText, lineText;
    bool matchCase = false, wholeWord = false, regex = false;
    bool compiled = false;
    TextFindQuery query;
    std::optional<TextPattern> pattern;
    std::string patternError;
    TextFinder finder;
};

// What a widget wants to hear of what happens in its view.
class ViewOwner {
public:
    virtual ~ViewOwner() = default;
    virtual bool escape() { return false; }  // true: it was used
    virtual void submit() {}
    virtual void changed() {}
    virtual void undone() {}                        // after changed(), when an undo or a redo made the change
    virtual bool editing() const { return false; }  // an edit of the host's is open
    // What the registry says the node holds: by default where the caret is (the text may be megabytes).
    virtual Json value(const TextEditor& editor, std::size_t line, std::size_t column) const {
        return Json{{"line", line}, {"column", column}, {"lines", editor.buffer().line_count()}};
    }
};

// The measures of one build.
struct Metrics {
    Rect rect;  // of the view, pixels of the framebuffer (empty before its first layout)
    float scale = 1.0f, padX = 0, padY = 0, row = 16, advance = 8, digit = 8;
    float marks = 0;    // the width of the margin of the marks
    float numbers = 0;  // of the line numbers
    float left = 0;     // where the text starts
    float textWidth = 0, height = 0;
    float bar = 0;  // of the scroll bar
    std::size_t lines = 1;
    std::size_t page() const { return std::size_t(std::max(2.0f, std::floor(height / row))) - 1; }
};

// ---- Scrolling ------------------------------------------------------------------------------------------------------

// Keeps the view inside the text. Walks no further than the view is moved or is high.
void settle(ViewState& s, const TextView& view, const Metrics& m) {
    if (s.top >= m.lines) {
        s.top = m.lines - 1;
        s.offset = 0.0f;
    }
    const auto up = [&] {
        while (s.offset < 0.0f && s.top > 0) s.offset += view.height(--s.top);
        s.offset = std::max(s.offset, 0.0f);
    };
    up();
    while (s.top + 1 < m.lines) {
        const float h = view.height(s.top);
        if (s.offset < h) break;
        s.offset -= h;
        ++s.top;
    }
    // The last row does not go above the bottom.
    float below = view.height(s.top) - s.offset;
    for (std::size_t i = s.top + 1; below < m.height && i < m.lines; ++i) below += view.height(i);
    if (below < m.height) {
        s.offset -= m.height - below;
        up();
    }
}

// Whether the text is higher than the view.
bool overflows(const ViewState& s, const TextView& view, const Metrics& m) {
    if (s.top > 0 || s.offset > 0.0f) return true;
    float total = 0.0f;
    for (std::size_t i = 0; i < m.lines; ++i) {
        total += view.height(i);
        if (total > m.height + 0.5f) return true;
    }
    return false;
}

// Brings the caret into view.
void reveal(ViewState& s, const TextView& view, const TextEditor& editor, const Metrics& m) {
    const TextBuffer& buffer = editor.buffer();
    const std::size_t head = editor.caret().head;
    const std::size_t line = buffer.line_of(head);
    const std::size_t in = std::min(head - buffer.line_start(line), buffer.line(line).size());
    const auto at = view.place(line, view.to_shown(line, in));
    const float y = float(at.first) * m.row;
    bool below = true;
    if (line < s.top || (line == s.top && y < s.offset)) {
        s.top = line;
        s.offset = y;
        below = false;
    } else if (line - s.top <= std::size_t(m.height / m.row) + 2) {
        float from = -s.offset;
        for (std::size_t i = s.top; i < line; ++i) from += view.height(i);
        below = from + y + m.row > m.height + 0.5f;
    }
    if (below) {  // the caret's row goes to the bottom
        s.top = line;
        s.offset = y + m.row - std::max(m.height, m.row);
    }
    settle(s, view, m);
    if (view.wraps()) {
        s.scrollX = 0.0f;
    } else {
        const float margin = std::min(m.advance * 2.0f, m.textWidth * 0.25f);
        if (at.second - s.scrollX < 0.0f) s.scrollX = std::max(0.0f, at.second - margin);
        if (at.second - s.scrollX > m.textWidth - margin) s.scrollX = at.second - m.textWidth + margin;
        s.widest = std::max(s.widest, at.second);
    }
}

// The scroll bar's thumb, pixels of the view. Lines stand for rows: a wrapped text's bar is close, not exact.
Rect thumb_of(const ViewState& s, const TextView& view, const Metrics& m) {
    const float visible = std::max(1.0f, m.rect.h / m.row);
    const float most = std::max(1.0f, float(m.lines) - visible + 1.0f);
    const float length = std::min(m.rect.h, std::max(m.bar * 3.0f, m.rect.h * visible / (visible + most)));
    const float at = float(s.top) + s.offset / std::max(1.0f, view.height(s.top));
    const float y = (m.rect.h - length) * std::clamp(at / most, 0.0f, 1.0f);
    return {m.rect.w - m.bar, y, m.bar, length};
}

void drag_thumb(ViewState& s, const TextView& view, const Metrics& m, float py) {
    const Rect thumb = thumb_of(s, view, m);
    const float travel = std::max(1.0f, m.rect.h - thumb.h);
    const float visible = std::max(1.0f, m.rect.h / m.row);
    const float most = std::max(1.0f, float(m.lines) - visible + 1.0f);
    const float at = std::clamp((py - s.grab) / travel, 0.0f, 1.0f) * most;
    s.top = std::min(m.lines - 1, std::size_t(at));
    s.offset = (at - std::floor(at)) * view.height(s.top);
    settle(s, view, m);
}

// ---- The pointer ----------------------------------------------------------------------------------------------------

struct Under {
    std::size_t line = 0, row = 0;
};

// The line and the row at height `py` of the view. Past the ends it is the first or the last one.
Under under(const ViewState& s, const TextView& view, const Metrics& m, float py) {
    // A pointer far outside the window is one that is just outside of it.
    py = std::clamp(py - m.padY, -m.height, 2.0f * m.height);
    float y = -s.offset;
    std::size_t i = s.top;
    while (i > 0 && py < y) y -= view.height(--i);
    while (i + 1 < m.lines) {
        const float h = view.height(i);
        if (py < y + h) break;
        y += h;
        ++i;
    }
    const std::size_t rows = view.rows(i);
    const float row = std::max(0.0f, std::floor((py - y) / m.row));
    return {i, std::min(rows - 1, std::size_t(row))};
}

std::size_t hit(const ViewState& s, const TextView& view, const TextEditor& editor, const Metrics& m, Vec2 p) {
    const Under at = under(s, view, m, p.y);
    const std::size_t byte = view.byte_at(at.line, at.row, p.x - m.left + s.scrollX);
    return editor.snap(editor.buffer().line_start(at.line) + view.from_shown(at.line, byte));
}

// The word at byte `at`, both ends in bytes of the text.
std::pair<std::size_t, std::size_t> word_at(const TextEditor& editor, std::size_t at) {
    const std::size_t line = editor.buffer().line_of(at);
    const std::size_t start = editor.buffer().line_start(line);
    const std::string_view text = editor.buffer().line(line);
    const auto range = text_edit::word_range(text, std::min(at - start, text.size()));
    return {start + range.first, start + range.second};
}

// The line `line` with its end.
std::pair<std::size_t, std::size_t> whole_line(const TextEditor& editor, std::size_t line) {
    const TextBuffer& buffer = editor.buffer();
    const std::size_t end = line + 1 < buffer.line_count() ? buffer.line_start(line + 1) : buffer.size();
    return {buffer.line_start(line), end};
}

void select(TextEditor& editor, std::size_t anchor, std::size_t head) {
    const TextCaret& caret = editor.caret();
    if (caret.anchor != anchor || caret.head != head) editor.select(anchor, head);
}

void press(ViewState& s, const TextView& view, TextEditor& editor, const Metrics& m, const FieldInput& input,
           const TextEditorProps& props, bool scrolls, TextEditorResult& out) {
    const Vec2 p = input.at * m.scale;
    if (scrolls && p.x >= m.rect.w - m.bar) {
        const Rect thumb = thumb_of(s, view, m);
        s.grab = p.y >= thumb.y && p.y < thumb.y + thumb.h ? p.y - thumb.y : thumb.h * 0.5f;
        s.drag = Drag::Thumb;
        drag_thumb(s, view, m, p.y);
        return;
    }
    const Under at = under(s, view, m, p.y);
    if (props.lineNumbers && p.x < m.marks + m.numbers) {
        out.marginClicked = at.line;
        return;
    }
    const std::size_t byte = hit(s, view, editor, m, p);
    s.tabEscape = false;
    s.granularity = 1;
    s.drag = Drag::Text;
    const bool shift = (input.modifiers & mods::kShift) != 0;
    if ((input.modifiers & mods::kAlt) != 0) {
        if (shift) {  // a column from the caret to here
            s.anchorLine = editor.buffer().line_of(editor.caret().anchor);
            s.anchorColumn = editor.column_of(editor.caret().anchor);
            editor.select_columns(s.anchorLine, s.anchorColumn, at.line, editor.column_of(byte));
            s.drag = Drag::Column;
        } else {
            editor.add_caret(byte);
            s.drag = Drag::None;
        }
    } else if (input.presses >= 3) {
        editor.select_line(at.line);
        s.granularity = 3;
    } else if (input.presses == 2) {
        editor.select_word(byte);
        s.granularity = 2;
    } else {
        editor.set_caret(byte, shift);
    }
    s.anchorBegin = editor.caret().begin();
    s.anchorEnd = editor.caret().end();
    editor.seal();
}

void drag(Ui& ui, ViewState& s, const TextView& view, TextEditor& editor, const Metrics& m, const Response& response) {
    const Vec2 p = response.pointer * m.scale;
    if (s.drag == Drag::Thumb) {
        drag_thumb(s, view, m, p.y);
        return;
    }
    // Held past an edge, the text goes by under the pointer: the further, the faster.
    const float above = m.padY - p.y, below = p.y - (m.padY + m.height);
    const float left = m.left - p.x, right = p.x - (m.left + m.textWidth);
    if (above > 0.0f || below > 0.0f || (!view.wraps() && (left > 0.0f || right > 0.0f))) {
        const float most = m.row * 4.0f;
        if (above > 0.0f) s.offset -= std::min(above * 0.5f + 1.0f, most);
        if (below > 0.0f) s.offset += std::min(below * 0.5f + 1.0f, most);
        if (!view.wraps()) {
            if (left > 0.0f) s.scrollX = std::max(0.0f, s.scrollX - std::min(left * 0.5f + 1.0f, most));
            if (right > 0.0f)
                s.scrollX = std::min(std::max(0.0f, s.widest - m.textWidth + m.advance),
                                     s.scrollX + std::min(right * 0.5f + 1.0f, most));
        }
        settle(s, view, m);
        ui.wake_in(kDragTick);
    }
    const std::size_t at = hit(s, view, editor, m, {p.x, std::clamp(p.y, 0.0f, std::max(0.0f, m.rect.h - 1.0f))});
    const TextBuffer& buffer = editor.buffer();
    if (s.drag == Drag::Column) {
        const std::size_t line = buffer.line_of(at), column = editor.column_of(at);
        if (line != buffer.line_of(editor.caret().head) || column != editor.column_of(editor.caret().head))
            editor.select_columns(s.anchorLine, s.anchorColumn, line, column);
        return;
    }
    if (s.granularity == 1) {
        if (at != editor.caret().head) editor.set_head(at);
        return;
    }
    const auto range = s.granularity == 2 ? word_at(editor, at) : whole_line(editor, buffer.line_of(at));
    if (at < s.anchorBegin)
        select(editor, s.anchorEnd, range.first);
    else
        select(editor, s.anchorBegin, std::max(range.second, s.anchorEnd));
}

// ---- The keyboard ---------------------------------------------------------------------------------------------------

const TextPattern* pattern_of(ViewState& s) {
    const bool same = s.compiled && s.query.pattern == s.findText && s.query.caseSensitive == s.matchCase &&
                      s.query.wholeWord == s.wholeWord && s.query.regex == s.regex;
    if (!same) {
        s.compiled = true;
        s.query = {s.findText, s.matchCase, s.wholeWord, s.regex};
        s.pattern.reset();
        s.patternError.clear();
        s.finder.cancel();
        if (!s.findText.empty()) {
            auto made = TextPattern::compile(s.query);
            if (made.ok())
                s.pattern = std::move(made.value());
            else
                s.patternError = made.error().message;
        }
    }
    return s.pattern ? &*s.pattern : nullptr;
}

void find_from_caret(ViewState& s, const TextEditor& editor, bool backwards) {
    if (const TextPattern* pattern = pattern_of(s)) s.finder.find(*pattern, editor, backwards);
}

void open_bar(ViewState& s, const TextEditor& editor, Bar bar) {
    s.bar = bar;
    s.focusBar = true;
    s.finder.cancel();
    if (bar == Bar::GoTo) {
        s.lineText.clear();
        return;
    }
    // A selection within one line is what is looked for.
    const TextCaret& caret = editor.caret();
    if (!caret.empty() && caret.end() - caret.begin() <= TextPattern::kMaxPatternBytes / 2 &&
        editor.buffer().line_of(caret.begin()) == editor.buffer().line_of(caret.end()))
        s.findText = editor.buffer().slice(caret.begin(), caret.end());
}

void key(Ui& ui, ViewState& s, const TextView& view, TextEditor& editor, const Metrics& m, const FieldInput& input,
         const TextEditorProps& props, ViewOwner& owner, TextEditorResult& out) {
    const bool mac = ui.input_settings().mac;
    const std::uint8_t primary = mac ? mods::kSuper : mods::kCtrl;
    const std::uint8_t byWord = mac ? mods::kAlt : mods::kCtrl;
    // A chord has exactly its modifiers, with Shift or without: AltGr is Ctrl+Alt and types characters.
    const bool shift = (input.modifiers & mods::kShift) != 0;
    const std::uint8_t held = std::uint8_t(input.modifiers & ~mods::kShift);
    const bool none = held == 0, command = held == primary, word = held == byWord;
    const bool other = held == std::uint8_t(primary | mods::kAlt);
    const bool insertKey = !mac && input.key == UiKey::Insert;
    const auto move = [&](TextMove how) { editor.move(how, shift, &view, m.page()); };
    const auto copy = [&] {
        const std::string text = editor.selected_text();
        if (!text.empty()) ui.clipboard().set(text);
    };
    const auto cut = [&] {
        const std::string text = editor.cut();
        if (!text.empty()) ui.clipboard().set(text);
    };
    const auto paste = [&] { editor.paste(ui.clipboard().get()); };
    const auto submit = [&] {
        if (input.repeat) return;
        out.submitted = true;
        owner.submit();
    };
    if (input.key != UiKey::Escape && input.key != UiKey::Tab) s.tabEscape = false;

    switch (input.key) {
        case UiKey::Left:
            if (mac && command)
                move(TextMove::LineStart);
            else if (word || none)
                move(word ? TextMove::WordLeft : TextMove::Left);
            break;
        case UiKey::Right:
            if (mac && command)
                move(TextMove::LineEnd);
            else if (word || none)
                move(word ? TextMove::WordRight : TextMove::Right);
            break;
        case UiKey::Up:
        case UiKey::Down: {
            const bool up = input.key == UiKey::Up;
            if (other)
                editor.add_caret_vertical(up ? -1 : 1);
            else if (mac && command)
                move(up ? TextMove::Start : TextMove::End);
            else if (none)
                move(up ? TextMove::Up : TextMove::Down);
            break;
        }
        case UiKey::PageUp:
            if (none) move(TextMove::PageUp);
            break;
        case UiKey::PageDown:
            if (none) move(TextMove::PageDown);
            break;
        case UiKey::Home:
            if (none || command) move(command ? TextMove::Start : TextMove::LineStart);
            break;
        case UiKey::End:
            if (none || command) move(command ? TextMove::End : TextMove::LineEnd);
            break;
        case UiKey::Backspace:
            if (mac && command) {  // to the start of the line
                if (editor.caret().empty()) editor.move(TextMove::LineStart, true, &view);
                editor.backspace(false);
            } else if (word || none) {
                editor.backspace(word);
            }
            break;
        case UiKey::Delete:
            if (!mac && input.modifiers == mods::kShift && !editor.caret().empty())
                cut();
            else if (word || none)
                editor.delete_forward(word);
            break;
        case UiKey::Insert:
            if (insertKey && command && !shift) copy();
            if (insertKey && input.modifiers == mods::kShift) paste();
            break;
        case UiKey::Enter:
            if (props.submitOnEnter) {
                if (input.modifiers == mods::kShift)
                    editor.new_line();
                else if (none || command)
                    submit();
            } else if (command) {
                submit();
            } else if (none) {
                editor.new_line();
            }
            break;
        case UiKey::Escape:
            if (owner.escape()) break;
            if (s.bar != Bar::None) {
                s.bar = Bar::None;
                s.finder.cancel();
            } else if (!editor.collapse()) {
                s.tabEscape = props.tabIndents;
                // A chat's box has nothing else to give up: the keyboard goes back to the host's shortcuts.
                if (props.submitOnEnter && !input.repeat) ui.set_focus({});
            }
            break;
        case UiKey::Tab:
            if (props.tabIndents && !s.tabEscape && none) {
                if (shift)
                    editor.outdent();
                else
                    editor.tab();
            }
            break;
        case UiKey::A:
            if (command) editor.select_all();
            break;
        case UiKey::C:
            if (command) copy();
            break;
        case UiKey::X:
            if (command) cut();
            break;
        case UiKey::V:
            if (command) paste();
            break;
        case UiKey::Z:
            if (command) shift ? editor.redo() : editor.undo();
            break;
        case UiKey::Y:
            if (command && !mac && !shift) editor.redo();
            break;
        case UiKey::D:
            if (command && !shift) editor.add_next_occurrence();
            break;
        case UiKey::Slash:
            if (command) editor.toggle_comment();
            break;
        case UiKey::F:
            if (!props.find) break;
            if (command) open_bar(s, editor, Bar::Find);
            if (mac && other && !props.readOnly) open_bar(s, editor, Bar::Replace);
            break;
        case UiKey::H:
            if (props.find && !mac && command && !props.readOnly) open_bar(s, editor, Bar::Replace);
            break;
        case UiKey::G:
            if (!props.find) break;
            if (mac && command)
                find_from_caret(s, editor, shift);
            else if (held == mods::kCtrl && !shift)
                open_bar(s, editor, Bar::GoTo);
            break;
        case UiKey::F3:
            if (props.find && none) find_from_caret(s, editor, shift);
            break;
        default: break;
    }
}

// ---- What is drawn --------------------------------------------------------------------------------------------------

// The bytes of a line of what is shown that are selected; `newline`: its line end is too.
struct Selected {
    std::size_t from = 0, to = 0;
    bool newline = false;
};

struct Painting {
    Ui& ui;
    const TextEditor& editor;
    const TextView& view;
    const Metrics& m;
    const TextEditorProps& props;
    ViewState& s;
    Canvas& canvas;
    const Theme& theme;
    render::UiTextStyle numbers;
    bool focused = false, coloured = false;
    float line = 1.0f, caretWidth = 1.0f;
    std::size_t composedCaret = 0;  // bytes into what is composed
    std::uint64_t matchSteps = kMatchSteps;
    // The diagnostics that touch what is on screen.
    std::vector<const TextDiagnostic*> visible;
    std::vector<Selected> selected;
    std::vector<std::pair<float, float>> ranges;
    std::vector<TextView::Piece> pieces;

    // A box of the text area, cut to it: x from the start of the text, y from the top of the view.
    void box(std::vector<CanvasBox>& into, float x0, float x1, float y, float height, Color color,
             float radius = 0.0f) const {
        const float from = std::max(m.left, m.left - s.scrollX + x0);
        const float to = std::min(m.left + m.textWidth, m.left - s.scrollX + x1);
        const float top = std::max(0.0f, y), bottom = std::min(m.rect.h, y + height);
        if (to > from && bottom > top) into.push_back({{from, top, to - from, bottom - top}, color, radius});
    }

    // Boxes over bytes [from, to) of what line `i` shows, its first row at `y`. `under` goes below a row by `drop`.
    void over_bytes(std::vector<CanvasBox>& into, std::size_t i, float y, std::size_t from, std::size_t to, Color color,
                    float height, float drop) {
        const std::size_t rows = view.rows(i);
        const float first = std::max(0.0f, std::floor(-y / m.row));
        for (std::size_t r = std::size_t(first); r < rows && y + float(r) * m.row < m.rect.h; ++r) {
            ranges.clear();
            view.cover(i, r, from, to, ranges);
            for (const auto& range : ranges)
                box(into, range.first, range.second, y + float(r) * m.row + drop, height, color);
        }
    }

    void caret_at(std::size_t i, float y, std::size_t byte, std::vector<CanvasBox>& into) {
        const auto at = view.place(i, byte);
        const float top = y + float(at.first) * m.row;
        box(into, at.second, at.second + caretWidth, top, m.row, theme.color(ColorRole::Text));
    }

    void collect_selection(std::size_t i, std::size_t start, std::size_t stop) {
        selected.clear();
        const auto& carets = editor.carets();
        auto it = std::lower_bound(carets.begin(), carets.end(), start,
                                   [](const TextCaret& c, std::size_t at) { return c.end() < at; });
        for (; it != carets.end() && it->begin() <= stop; ++it) {
            if (it->empty()) continue;
            Selected one;
            one.from = view.to_shown(i, std::max(it->begin(), start) - start);
            one.to = view.to_shown(i, std::min(it->end(), stop) - start);
            one.newline = it->end() > stop && it->begin() <= stop;
            if (one.to > one.from || one.newline) selected.push_back(one);
        }
    }

    // The spans of a piece: the colours of the tokens, with the selected text in its own colour.
    void colour(std::size_t i, const TextView::Piece& piece, const std::vector<TextToken>* tokens,
                std::vector<render::UiColorSpan>& out) const {
        const std::uint32_t onSelected = theme.color(ColorRole::OnSelected).to_rgba8();
        const auto add = [&](std::size_t from, std::size_t to, std::uint32_t color) {
            from = std::max(from, piece.begin);
            to = std::min(to, piece.end);
            if (to > from) out.push_back({from - piece.begin, to - piece.begin, color});
        };
        if (tokens) {
            auto it = std::lower_bound(tokens->begin(), tokens->end(), view.from_shown(i, piece.begin),
                                       [](const TextToken& t, std::size_t at) { return t.end <= at; });
            std::size_t next = 0;  // the first selection that may still cut a token
            for (; it != tokens->end(); ++it) {
                std::size_t from = view.to_shown(i, it->begin);
                const std::size_t to = view.to_shown(i, it->end);
                if (from >= piece.end) break;
                const std::size_t role = std::size_t(it->role);
                if (role == 0 || role > kSyntaxColors) continue;
                const std::uint32_t ink = theme.syntax[role - 1].to_rgba8();
                while (next < selected.size() && selected[next].to <= from) ++next;
                for (std::size_t k = next; k < selected.size() && selected[k].from < to; ++k) {
                    add(from, selected[k].from, ink);
                    from = std::max(from, selected[k].to);
                }
                add(from, to, ink);
            }
        }
        // Without the keyboard the box is the pale one: the text keeps the ink of the rest.
        for (const Selected& sel : selected)
            add(sel.from, sel.to, focused ? onSelected : theme.color(ColorRole::Text).to_rgba8());
        std::sort(out.begin(), out.end(),
                  [](const render::UiColorSpan& a, const render::UiColorSpan& b) { return a.begin < b.begin; });
    }

    void matches(std::size_t i, float y, std::string_view text) {
        if ((s.bar != Bar::Find && s.bar != Bar::Replace) || !s.pattern || text.size() > TextView::kLongLine) return;
        TextSearchBudget budget;
        budget.steps = matchSteps;
        std::size_t from = 0;
        for (std::size_t n = 0; n < kMaxMatchesPerLine && from <= text.size(); ++n) {
            const auto match = s.pattern->find(text, from, budget);
            if (!match) break;
            if (match->end > match->begin)
                over_bytes(canvas.under, i, y, view.to_shown(i, match->begin), view.to_shown(i, match->end),
                           theme.color(ColorRole::LineStrong), m.row, 0.0f);
            from = match->end > match->begin ? match->end : text_edit::next_grapheme(text, match->end);
            if (from == match->begin) break;
        }
        matchSteps = budget.out ? 0 : budget.steps;
    }

    // Draws line `i`, its top at `y`.
    void draw(std::size_t i, float y, bool enabled) {
        const TextBuffer& buffer = editor.buffer();
        const std::size_t start = buffer.line_start(i);
        const std::string_view text = buffer.line(i);
        const std::size_t stop = start + text.size();
        const std::size_t shownSize = view.shown(i).size();
        const std::size_t rows = view.rows(i);
        const float height = float(rows) * m.row;
        const std::size_t head = editor.caret().head;
        const bool current = head >= start && head <= stop;
        if (current && props.currentLine && focused && editor.caret().empty())
            canvas.under.push_back(
                {{0.0f, std::max(0.0f, y), m.rect.w, std::min(y + height, m.rect.h) - std::max(0.0f, y)},
                 theme.color(ColorRole::Raised),
                 0.0f});

        // The margin.
        if (props.lineNumbers) {
            char digits[24];
            const auto end = std::to_chars(digits, digits + sizeof(digits), i + 1).ptr;
            auto number = ui.shape(std::string_view(digits, std::size_t(end - digits)), numbers);
            const float width = number->width();
            canvas.texts.push_back({std::move(number),
                                    {m.marks + m.numbers - width - m.digit, y},
                                    theme.color(current && focused ? ColorRole::Text : ColorRole::TextDim),
                                    {},
                                    {}});
            auto mark = std::lower_bound(props.marks.begin(), props.marks.end(), i,
                                         [](const TextMark& a, std::size_t at) { return a.line < at; });
            if (mark != props.marks.end() && mark->line == i) {
                const float size = std::floor(m.marks * 0.5f);
                canvas.over.push_back(
                    {{std::floor((m.marks - size) * 0.5f), y + std::floor((m.row - size) * 0.5f), size, size},
                     theme.color(mark->color),
                     size * 0.5f});
            }
        }

        // The selection, the matches and the brackets go under the text.
        collect_selection(i, start, stop);
        matches(i, y, text);
        const Color chosen = theme.color(focused ? ColorRole::Selected : ColorRole::Pressed);
        for (const Selected& one : selected) {
            over_bytes(canvas.under, i, y, one.from, one.to, chosen, m.row, 0.0f);
            if (one.newline) {
                const auto at = view.place(i, shownSize);
                box(canvas.under, at.second, at.second + m.advance * 0.5f, y + float(at.first) * m.row, m.row, chosen);
            }
        }
        if (focused && s.bracket) {
            for (const std::size_t at : {s.bracket->first, s.bracket->second}) {
                if (at < start || at >= stop) continue;
                const std::size_t in = view.to_shown(i, at - start);
                over_bytes(canvas.under, i, y, in, in + 1, theme.color(ColorRole::LineStrong), m.row, 0.0f);
            }
        }

        // The text.
        const std::vector<TextToken>* tokens = coloured ? &s.highlight.line(buffer, i) : nullptr;
        pieces.clear();
        view.pieces(i, std::max(0.0f, -y), m.rect.h - y, s.scrollX, s.scrollX + m.textWidth, pieces);
        const Rect clip{m.left, 0.0f, m.textWidth, m.rect.h};
        const Color ink = theme.color(enabled ? ColorRole::Text : ColorRole::TextOff);
        for (TextView::Piece& piece : pieces) {
            CanvasText drawn{piece.layout, {m.left - s.scrollX + piece.x, y + piece.y}, ink, {}, clip};
            colour(i, piece, tokens, drawn.spans);
            canvas.texts.push_back(std::move(drawn));
        }
        if (!view.wraps()) s.widest = std::max(s.widest, view.line_width(i));

        // Over the text: what an input method composes, the diagnostics, the hint and the carets.
        if (i == view.spliced_line())
            over_bytes(canvas.over, i, y, view.spliced_at(), view.spliced_at() + view.spliced_size(), ink, line,
                       m.row - line);
        for (const TextDiagnostic* d : visible) {
            if (d->begin > stop || d->end < start) continue;
            const Color under = theme.color(d->warning ? ColorRole::TextDim : ColorRole::Danger);
            const std::size_t from = view.to_shown(i, std::max(d->begin, start) - start);
            const std::size_t to = view.to_shown(i, std::min(d->end, stop) - start);
            if (to > from) {
                over_bytes(canvas.over, i, y, from, to, under, line, m.row - line);
            } else {  // at the end of a line, or of no width: a mark as wide as a character
                const auto at = view.place(i, from);
                box(canvas.over, at.second, at.second + m.advance, y + float(at.first + 1) * m.row - line * 2.0f,
                    line * 2.0f, under);
            }
        }
        auto hint = std::lower_bound(props.hints.begin(), props.hints.end(), i,
                                     [](const TextHint& a, std::size_t at) { return a.line < at; });
        if (hint != props.hints.end() && hint->line == i && !hint->text.empty()) {
            const auto at = view.place(i, shownSize);
            const float x = at.second + m.advance * 2.0f;
            if (x - s.scrollX < m.textWidth)
                canvas.texts.push_back({ui.shape(hint->text, numbers),
                                        {m.left - s.scrollX + x, y + float(at.first) * m.row},
                                        theme.color(ColorRole::TextDim),
                                        {},
                                        clip});
        }
        const auto& carets = editor.carets();
        auto it = std::lower_bound(carets.begin(), carets.end(), start,
                                   [](const TextCaret& c, std::size_t at) { return c.end() < at; });
        for (; it != carets.end() && it->begin() <= stop; ++it) {
            if (it->head < start || it->head > stop) continue;
            std::size_t byte = view.to_shown(i, it->head - start);
            if (i == view.spliced_line() && it->head == editor.caret().head) byte = view.spliced_at() + composedCaret;
            caret_at(i, y, byte, canvas.carets);
        }
    }
};

std::size_t digits_of(std::size_t n) {
    std::size_t digits = 1;
    for (; n >= 10; n /= 10) ++digits;
    return digits;
}

// Byte of the composition's caret, which counts code points.
std::size_t byte_of_code_point(std::string_view text, int index) {
    std::size_t at = 0;
    for (int n = 0; n < index && at < text.size(); ++n) {
        ++at;
        while (at < text.size() && (static_cast<unsigned char>(text[at]) & 0xC0) == 0x80) ++at;
    }
    return at;
}

bool shows(const ViewState& s, const TextEditor& editor) {
    return s.editor == &editor && s.text == editor.buffer().id();
}

// Declares the node of the text and does on `editor` what reached it. `node` brings its name, its value and its
// interaction flags of the widget.
void text_node(Ui& ui, std::string_view nodeKey, TextEditor& editor, const TextEditorProps& props, ViewState& s,
               NodeDesc node, ViewOwner& owner, TextEditorResult& out) {
    const std::string id = ui.child_id(nodeKey);
    const Response response = ui.response(id);
    widget::note_response(out, response);
    out.contextMenu = response.context;
    if (!shows(s, editor)) {
        s = ViewState{};
        s.editor = &editor;
        s.text = editor.buffer().id();
        s.seenMoves = editor.moves() + 1;  // the first build shows the caret, wherever the caller put it
    }
    editor.options.readOnly = props.readOnly || !props.enabled;

    const Theme& theme = ui.theme();
    Metrics m;
    m.scale = ui.scale();
    m.rect = ui.last_rect(id);
    render::UiTextStyle style;
    style.font = props.monospace ? ui.mono_font() : ui.font();
    style.size = theme.font(FontStep::Body) * m.scale;
    m.row = std::max(1.0f, std::ceil(style.font.metrics(style.size).lineHeight));
    style.lineHeight = m.row / style.size;
    render::UiTextStyle numbers = style;
    numbers.tabularFigures = true;
    const auto sample = ui.shape("abcdefghijklmnopqrstuvwxyz0123456789", style);
    m.advance = std::max(1.0f, sample->width() / 36.0f);
    m.digit = std::max(1.0f, ui.shape("0", numbers)->width());
    m.padX = float(px(theme.space(Space::X6), m.scale));
    m.padY = float(px(theme.space(Space::X4), m.scale));
    m.bar = float(px(theme.size(Size::Bar), m.scale));
    m.lines = editor.buffer().line_count();
    if (props.lineNumbers) {
        m.marks = m.row;
        m.numbers = float(std::max<std::size_t>(2, digits_of(m.lines)) + 1) * m.digit;
    }
    m.left = m.marks + m.numbers + m.padX;
    m.textWidth = std::max(m.advance, m.rect.w - m.left - m.padX - m.bar);
    m.height = std::max(m.row, m.rect.h - 2.0f * m.padY);
    const bool laidOut = m.rect.w > 0.0f && m.rect.h > 0.0f;

    TextView::Setup setup;
    setup.style = style;
    setup.wrapWidth = props.wrap && laidOut ? std::max(m.textWidth, m.advance * 8.0f) : 0.0f;
    setup.advance = m.advance;
    setup.rowHeight = m.row;
    TextView view(ui, editor, s.cache, setup);

    // ---- What reached it --------------------------------------------------------------------------------------------
    const std::uint64_t before = editor.buffer().revision();
    const bool scrolls = laidOut && overflows(s, view, m);
    bool pressedNow = false;
    for (const FieldInput& input : response.input) {
        const std::uint64_t was = editor.buffer().revision();
        switch (input.kind) {
            case FieldInput::Kind::Press:
                if (laidOut) press(s, view, editor, m, input, props, scrolls, out);
                pressedNow = true;
                break;
            case FieldInput::Kind::Text:
            case FieldInput::Kind::Commit: editor.insert(input.text); break;
            case FieldInput::Kind::Key: key(ui, s, view, editor, m, input, props, owner, out); break;
        }
        if (editor.buffer().revision() == was) continue;
        owner.changed();
        if (input.kind == FieldInput::Kind::Key && (input.key == UiKey::Z || input.key == UiKey::Y)) owner.undone();
    }
    if (response.setValue && response.setValue->is_string() && !editor.options.readOnly) {
        const std::uint64_t was = editor.buffer().revision();
        editor.replace({{0, editor.buffer().size(), response.setValue->get_ref<const std::string&>()}});
        if (editor.buffer().revision() != was) {
            owner.changed();
            owner.submit();
        }
    }
    if (laidOut && !pressedNow && s.drag != Drag::None) {
        if (response.pressed || response.dragging)
            drag(ui, s, view, editor, m, response);
        else
            s.drag = Drag::None;
    } else if (!response.pressed && !response.dragging) {
        s.drag = Drag::None;
    }
    if (!response.focused) s.tabEscape = false;

    // A search goes on a slice at a time.
    const TextFind searching = s.finder.state();
    if (searching == TextFind::Busy) {
        const std::uint64_t was = editor.buffer().revision();
        // Slices for a millisecond: the clock says how many of them a frame takes, never what the search finds.
        const auto from = std::chrono::steady_clock::now();
        TextFind now = TextFind::Busy;
        do now = s.finder.step(editor);
        while (now == TextFind::Busy && std::chrono::steady_clock::now() - from < std::chrono::milliseconds(1));
        if (now == TextFind::Busy) ui.wake_in(0.0);
        if (editor.buffer().revision() != was) owner.changed();
        // The bar says what came of it: it was declared before.
        if (s.finder.state() != searching) ui.invalidate();
    }
    out.changed = editor.buffer().revision() != before;
    m.lines = editor.buffer().line_count();

    // ---- What is shown ----------------------------------------------------------------------------------------------
    Composition composition = response.focused && !editor.options.readOnly ? ui.composition() : Composition{};
    std::size_t composedCaret = 0;
    const TextBuffer& buffer = editor.buffer();
    if (!composition.text.empty()) {
        // It stands in place of the selection, as far as the selection's line goes.
        const TextCaret& caret = editor.caret();
        const std::size_t line = buffer.line_of(caret.begin());
        const std::size_t start = buffer.line_start(line);
        const std::size_t size = buffer.line(line).size();
        composedCaret = byte_of_code_point(composition.text, std::max(0, composition.caret));
        view.splice(line, std::min(caret.begin() - start, size), std::min(caret.end() - start, size), composition.text);
    }

    if (laidOut) {
        if (response.wheel.x != 0.0f || response.wheel.y != 0.0f) {
            const float unit = (response.preciseWheel ? 1.0f : ui.input_settings().wheelStep) * m.scale;
            s.offset += std::clamp(response.wheel.y * unit, -kMaxWheel, kMaxWheel);
            if (!view.wraps())
                s.scrollX = std::clamp(s.scrollX + std::clamp(response.wheel.x * unit, -kMaxWheel, kMaxWheel), 0.0f,
                                       std::max(0.0f, s.widest + m.advance * 2.0f - m.textWidth));
        }
        settle(s, view, m);
        // The caret is followed when it is moved and when the keyboard changes the text, not when somebody else does.
        const bool follow = editor.moves() != s.seenMoves || out.changed || !composition.text.empty();
        // Not while the wheel or the thumb say where to look.
        if (follow && s.drag != Drag::Thumb) reveal(s, view, editor, m);
        s.seenMoves = editor.moves();
        if (view.wraps()) s.scrollX = 0.0f;
    }

    // What depends on the caret, worked out when the caret or the text changed.
    const std::size_t head = editor.caret().head;
    const bool fresh = !s.known || s.knownRevision != buffer.revision() || s.knownHead != head;

    s.highlight.set_tokenizer(props.tokenizer);
    auto canvas = std::make_shared<Canvas>();
    canvas->width = m.rect.w;
    canvas->height = m.rect.h;

    Painting p{ui, editor, view, m, props, s, *canvas, theme, numbers};
    p.focused = response.focused;
    p.line = float(px(1.0f, m.scale));
    p.caretWidth = float(px(1.5f, m.scale));
    p.composedCaret = composedCaret;

    if (laidOut) {
        // The last line on screen: the colours are known once the states reach it.
        std::size_t last = s.top;
        for (float y = m.padY - s.offset; last + 1 < m.lines; ++last) {
            y += view.height(last);
            if (y >= m.rect.h) break;
        }
        if (props.tokenizer) {
            std::size_t bytes = TextHighlight::kSliceBytes;
            p.coloured = s.highlight.advance(buffer, last, bytes);
            if (!p.coloured) ui.wake_in(0.0);
        }
        if (fresh) {
            s.known = true;
            s.knownRevision = buffer.revision();
            s.knownHead = head;
            s.column = editor.column_of(head);
            s.bracket.reset();
            if (editor.caret().empty()) {
                const auto skip = [&](std::size_t at) {
                    return p.coloured && s.highlight.in_comment_or_string(buffer, at);
                };
                s.bracket = editor.matching_bracket(head, skip, kBracketScan);
            }
        }
        if (s.bar == Bar::Find || s.bar == Bar::Replace) pattern_of(s);
        const std::size_t firstByte = buffer.line_start(s.top), lastByte = buffer.line_stop(last);
        const std::size_t count = std::min(props.diagnostics.size(), kMaxDiagnostics);
        for (std::size_t k = 0; k < count; ++k) {
            const TextDiagnostic& d = props.diagnostics[k];
            if (d.begin <= lastByte && d.end >= firstByte) p.visible.push_back(&d);
        }

        float y = m.padY - s.offset;
        for (std::size_t i = s.top; i < m.lines && y < m.rect.h; ++i) {
            p.draw(i, y, props.enabled);
            y += view.height(i);
            ++out.linesDrawn;
        }
        if (buffer.size() == 0 && composition.text.empty() && !props.placeholder.empty())
            canvas->texts.push_back({ui.shape(ui.strings().resolve(props.placeholder), style),
                                     {m.left, m.padY},
                                     theme.color(ColorRole::TextDim),
                                     {},
                                     {m.left, 0.0f, m.textWidth, m.rect.h}});
        if (overflows(s, view, m)) {
            const Rect thumb = thumb_of(s, view, m);
            canvas->over.push_back({thumb, theme.color(ColorRole::LineStrong), thumb.w * 0.5f});
        }

        // Where the input method puts its candidates.
        if (response.focused) {
            const std::size_t line = buffer.line_of(head);
            if (line >= s.top && line <= last) {
                float top = m.padY - s.offset;
                for (std::size_t i = s.top; i < line; ++i) top += view.height(i);
                const std::size_t byte =
                    line == view.spliced_line()
                        ? view.spliced_at() + composedCaret
                        : view.to_shown(line, std::min(head - buffer.line_start(line), buffer.line(line).size()));
                const auto at = view.place(line, byte);
                ui.set_caret_rect({m.rect.x + std::clamp(m.left - s.scrollX + at.second, 0.0f, m.rect.w),
                                   m.rect.y + top + float(at.first) * m.row, p.caretWidth, m.row});
            }
        }
    }

    // ---- The node ---------------------------------------------------------------------------------------------------
    out.line = buffer.line_of(head);
    out.column = s.column;

    // The tooltip is what is under the pointer: a diagnostic or a mark. And the word there, for who asked.
    node.input.motion = props.hover || !props.diagnostics.empty() || !props.marks.empty();
    if (laidOut && response.hovered && node.input.motion) {
        const Vec2 at = response.pointer * m.scale;
        const Under line = under(s, view, m, at.y);
        if (at.x < m.marks) {
            auto mark = std::lower_bound(props.marks.begin(), props.marks.end(), line.line,
                                         [](const TextMark& a, std::size_t i) { return a.line < i; });
            if (mark != props.marks.end() && mark->line == line.line && !mark->tooltip.empty())
                node.tooltip = literal_text(mark->tooltip);
        } else if (at.x >= m.left && at.x < m.left + m.textWidth) {
            const float x = at.x - m.left + s.scrollX;
            if (x <= view.line_width(line.line) + m.advance) {
                const std::size_t start = buffer.line_start(line.line);
                const std::size_t byte = start + view.from_shown(line.line, view.byte_at(line.line, line.row, x));
                for (const TextDiagnostic* d : p.visible) {
                    if (byte < d->begin || byte > d->end || d->message.empty()) continue;
                    node.tooltip = literal_text(d->message);
                    break;
                }
                if (props.hover) {
                    const auto range = word_at(editor, byte);
                    if (range.second > range.first) {
                        TextHover hover;
                        hover.begin = range.first;
                        hover.end = range.second;
                        hover.word = buffer.slice(range.first, range.second);
                        hover.line = line.line;
                        const auto from = view.place(line.line, view.to_shown(line.line, range.first - start));
                        const auto to = view.place(line.line, view.to_shown(line.line, range.second - start));
                        float top = m.padY - s.offset;
                        for (std::size_t i = s.top; i < line.line; ++i) top += view.height(i);
                        hover.rect = {m.rect.x + m.left - s.scrollX + from.second,
                                      m.rect.y + top + float(from.first) * m.row,
                                      std::max(m.advance, to.second - from.second), m.row};
                        out.hover = std::move(hover);
                    }
                }
            }
        }
    }

    out.layoutsAsked = view.shaped();

    node.decor.skin = Skin::Field;
    node.decor.ring = true;
    node.canvas = std::move(canvas);
    node.input.text = node.input.focus = node.input.click = node.input.drag = node.input.set = true;
    node.input.hover = node.input.context = node.input.presses = true;
    node.input.tabs = props.tabIndents && !s.tabEscape && !editor.options.readOnly;
    node.input.arrows = true;
    // Not in the middle of an edit: the host has not been told of it yet.
    node.input.passUndo = !editor.can_undo() && !owner.editing();
    node.input.passRedo = !editor.can_redo();
    node.value = owner.value(editor, out.line, out.column);
    // The wheel goes on to what holds the view when there is nothing here to scroll.
    node.input.wheel =
        laidOut && (overflows(s, view, m) || (!view.wraps() && s.widest + m.advance * 2.0f > m.textWidth));
    node.layout.minWidth = 0.0f;
    const float padding = 2.0f * theme.space(Space::X4);
    if (props.maxRows > 0) {
        // It is as high as its text, between the two.
        const std::size_t most = std::max(props.maxRows, std::max<std::size_t>(1, props.rows));
        std::size_t rows = 0;
        for (std::size_t i = 0; i < m.lines && rows < most; ++i) rows += view.rows(i);
        rows = std::clamp(rows, std::max<std::size_t>(1, props.rows), most);
        if (props.layout.height == kAuto) node.layout.height = float(rows) * m.row / m.scale + padding;
    } else {
        node.layout.grow = 1.0f;
        node.layout.minHeight = float(std::max<std::size_t>(1, props.rows)) * m.row / m.scale + padding;
    }
    out.node = ui.leaf(nodeKey, node);
}

// ---- The find bar ---------------------------------------------------------------------------------------------------

// Whether this key reached the field `key` of the open container.
bool key_at(Ui& ui, std::string_view field, UiKey wanted, bool* shift = nullptr) {
    const Response response = ui.response(ui.child_id(field));
    for (const FieldInput& input : response.input) {
        if (input.kind != FieldInput::Kind::Key || input.key != wanted) continue;
        if (shift) *shift = (input.modifiers & mods::kShift) != 0;
        return true;
    }
    return false;
}

bool bar_button(Ui& ui, std::string_view key, const Text& name, const Text& tooltip = {}, bool enabled = true) {
    ButtonProps props;
    props.name = name;
    props.tooltip = tooltip;
    props.enabled = enabled;
    return button(ui, key, props).clicked;
}

bool bar_toggle(Ui& ui, std::string_view key, const Text& name, const Text& tooltip, bool& on) {
    ButtonProps props;
    props.name = name;
    props.tooltip = tooltip;
    props.style = ButtonStyle::Toggle;
    props.on = on;
    const ToggleResult result = button(ui, key, props);
    const bool changed = result.on != on;
    on = result.on;
    return changed;
}

// The bar above the text. True when it was closed: the keyboard goes back to the text.
bool find_bar(Ui& ui, TextEditor& editor, const TextEditorProps& props, ViewState& s) {
    NodeDesc bar;
    bar.kind = "findBar";
    bar.layout.direction = Direction::Column;
    bar.layout.gap = Space::X4;
    bar.layout.paddingY = Space::X4;
    bar.layout.shrink = 0.0f;
    ui.open("bar", bar);
    NodeDesc row;
    row.kind = "row";
    row.layout.direction = Direction::Row;
    row.layout.gap = Space::X4;
    row.layout.align = Align::Center;
    row.layout.wrap = true;
    bool close = false;
    if (s.bar == Bar::GoTo) {
        ui.open("go", row);
        close = key_at(ui, "line", UiKey::Escape);
        TextFieldProps field;
        field.name = "toolui.text.goToLine"_k;
        field.placeholder = "toolui.text.goToLine"_k;
        field.value = s.lineText;
        field.maxLength = 12;
        const std::string fieldId = ui.child_id("line");
        const TextFieldResult result = text_field(ui, "line", field);
        s.lineText = result.value;
        if (result.submitted) {
            std::size_t line = 0;
            const char* end = s.lineText.data() + s.lineText.size();
            const auto read = std::from_chars(s.lineText.data(), end, line);
            if (read.ec == std::errc{} && line > 0) editor.go_to_line(line - 1);
            close = true;
        }
        if (s.focusBar) ui.set_focus(fieldId);
        close = bar_button(ui, "close", "toolui.text.close"_k) || close;
        ui.close();
    } else {
        ui.open("find", row);
        close = key_at(ui, "text", UiKey::Escape);
        bool back = false;
        const bool enter = key_at(ui, "text", UiKey::Enter, &back);
        TextFieldProps field;
        field.name = "toolui.text.find"_k;
        field.placeholder = "toolui.text.find"_k;
        field.value = s.findText;
        field.search = true;
        field.maxLength = TextPattern::kMaxPatternBytes / 4;
        const std::string fieldId = ui.child_id("text");
        const TextFieldResult result = text_field(ui, "text", field);
        s.findText = result.value;
        bar_toggle(ui, "case", "toolui.text.matchCaseShort"_k, "toolui.text.matchCase"_k, s.matchCase);
        bar_toggle(ui, "word", "toolui.text.wholeWordShort"_k, "toolui.text.wholeWord"_k, s.wholeWord);
        bar_toggle(ui, "regex", "toolui.text.regexShort"_k, "toolui.text.regex"_k, s.regex);
        const bool usable = pattern_of(s) != nullptr;
        if (bar_button(ui, "previous", "toolui.text.previous"_k, {}, usable) || (enter && back))
            find_from_caret(s, editor, true);
        if (bar_button(ui, "next", "toolui.text.next"_k, {}, usable) || (enter && !back))
            find_from_caret(s, editor, false);
        close = bar_button(ui, "close", "toolui.text.close"_k) || close;
        if (s.focusBar) ui.set_focus(fieldId);
        ui.close();
        if (s.bar == Bar::Replace && !props.readOnly && props.enabled) {
            ui.open("replace", row);
            close = key_at(ui, "with", UiKey::Escape) || close;
            TextFieldProps with;
            with.name = "toolui.text.replaceWith"_k;
            with.placeholder = "toolui.text.replaceWith"_k;
            with.value = s.replaceText;
            s.replaceText = text_field(ui, "with", with).value;
            if (bar_button(ui, "one", "toolui.text.replaceOne"_k, {}, usable) && s.pattern) {
                TextSearchBudget budget;
                budget.steps = 100'000;  // enough to match the selection again
                replace_selection(editor, *s.pattern, s.replaceText, budget);
                find_from_caret(s, editor, false);
            }
            if (bar_button(ui, "all", "toolui.text.replaceAll"_k, {}, usable) && s.pattern)
                s.finder.replace_all(*s.pattern, s.replaceText);
            ui.close();
        }
        // What came of the last search.
        const auto say = [&](const Text& text, ColorRole ink) {
            NodeDesc status;
            status.kind = "text";
            status.role = Role::Alert;
            status.text = text;
            status.look.font = FontStep::Small;
            status.decor.ink = ink;
            ui.leaf("status", status);
        };
        if (!s.patternError.empty())
            say(literal_text(s.patternError), ColorRole::Danger);
        else if (s.finder.state() == TextFind::NotFound)
            say("toolui.text.notFound"_k, ColorRole::TextDim);
        else if (s.finder.state() == TextFind::Replaced)
            say(Text("toolui.text.replaced"_k, Json{{"count", s.finder.replaced()}}), ColorRole::TextDim);
        else if (s.finder.state() == TextFind::OutOfSteps)
            say("toolui.text.stopped"_k, ColorRole::Danger);
        else if (s.finder.state() == TextFind::Changed)
            say("toolui.text.changing"_k, ColorRole::Danger);
        else if (s.finder.state() == TextFind::TooMany)
            say("toolui.text.tooMany"_k, ColorRole::Danger);
    }
    ui.close();
    s.focusBar = false;
    if (!close) return false;
    s.bar = Bar::None;
    s.finder.cancel();
    return true;
}

// ---- The text area --------------------------------------------------------------------------------------------------

struct AreaState {
    TextEditor editor;
    std::string text;  // the editor's, read when its revision changes
    std::uint64_t revision = 0;
    std::string seen, before;
    bool loaded = false, active = false, editing = false;
};

class AreaOwner final : public ViewOwner {
public:
    AreaOwner(Ui& ui, const std::string& id, AreaState& state, TextAreaResult& out)
        : ui_(ui), id_(id), s_(state), out_(out) {}

    void read() {
        if (s_.revision == s_.editor.buffer().revision()) return;
        s_.revision = s_.editor.buffer().revision();
        s_.text = s_.editor.text();
    }
    // One step of typing: what it held before is what an Escape brings back.
    void changed() override {
        const std::string was = s_.text;
        read();
        if (s_.text == was) return;
        out_.changed = true;
        if (!s_.editing) {
            s_.editing = true;
            s_.before = was;
            ui_.edit_begin(id_, was);
        }
        ui_.edit_change(id_, s_.text);
    }
    void commit() {
        if (!s_.editing) return;
        s_.editing = false;
        ui_.edit_commit(id_, s_.text);
        if (s_.text != s_.before) out_.committed = true;
        s_.before = s_.text;
    }
    // Back to where the typing began: there is no step for the host.
    void undone() override {
        if (!s_.editing || s_.text != s_.before) return;
        s_.editing = false;
        ui_.edit_cancel(id_);
        out_.cancelled = true;
    }
    bool editing() const override { return s_.editing; }
    Json value(const TextEditor&, std::size_t, std::size_t) const override { return s_.text; }
    void submit() override {
        commit();
        ui_.note_submit(id_, s_.text);
    }
    bool escape() override {
        if (!s_.editing) return false;
        s_.editing = false;
        // As a change from outside: no limit of the field may cut what it held.
        s_.editor.apply({{0, s_.editor.buffer().size(), s_.before}});
        s_.editor.set_caret(s_.editor.buffer().size());
        read();
        ui_.edit_cancel(id_);
        out_.changed = out_.cancelled = true;
        return true;
    }

private:
    Ui& ui_;
    const std::string& id_;
    AreaState& s_;
    TextAreaResult& out_;
};

}  // namespace

TextEditorResult text_editor(Ui& ui, std::string_view key, TextEditor& editor, const TextEditorProps& props) {
    TextEditorResult out;
    const std::string id = ui.child_id(key);
    NodeDesc root;
    root.kind = "textEditor";
    root.layout.direction = Direction::Column;
    // A height of the caller's is taken as it is, and the text fills it.
    const bool sized = props.layout.height != kAuto;
    root.layout.grow = props.maxRows > 0 || sized ? 0.0f : 1.0f;
    root.layout.minWidth = 0.0f;
    root.shown = props.shown;
    widget::apply_common(root, props);
    root.tooltip = {};
    ui.open(key, root);
    const std::uint64_t start = editor.buffer().revision();
    ViewState& s = ui.state<ViewState>(id + "/view");
    bool closed = false;
    if (props.find && s.bar != Bar::None && shows(s, editor)) closed = find_bar(ui, editor, props, s);

    NodeDesc node;
    node.kind = "textView";
    node.role = Role::TextField;
    node.name = props.name;
    node.enabled = props.enabled;
    node.reason = props.reason;
    node.tooltip = props.tooltip;
    ViewOwner owner;
    TextEditorProps inner = props;
    inner.layout = {};
    if (sized) inner.maxRows = 0;
    const std::string viewId = ui.child_id("view");
    if (closed) ui.set_focus(viewId);
    const Bar was = s.bar;
    text_node(ui, "view", editor, inner, s, std::move(node), owner, out);
    out.changed = editor.buffer().revision() != start;  // the bar's buttons change it too
    // A bar opened or closed by this build's input is drawn, or not, by the next one.
    if (closed || s.bar != was) ui.invalidate();
    ui.close();
    return out;
}

TextAreaResult text_area(Ui& ui, std::string_view key, const TextAreaProps& props) {
    TextAreaResult out;
    const std::string id = ui.child_id(key);
    AreaState& s = ui.state<AreaState>(id);
    ViewState& view = ui.state<ViewState>(id);
    AreaOwner owner(ui, id, s, out);
    // Another object: the value is read again, and the undo steps of the one before go with it.
    if (ui.edit_retarget(id)) s.editing = s.active = s.loaded = false;
    s.editor.options.maxLength = std::min(props.maxLength ? props.maxLength : kMaxAreaText, kMaxAreaText);
    // The Ui ended the edit while the field was away: what it held then is the caller's to say now.
    if (s.editing && !ui.editing(id)) s.editing = s.active = false;
    if (!s.loaded || !s.active || (!s.editing && props.value != s.seen)) {
        if (!s.loaded || props.value != s.text) {
            s.editor.set_text(props.value);
            s.editor.set_caret(s.editor.buffer().size());
            s.revision = s.editor.buffer().revision();
            s.text = s.editor.text();
            view = ViewState{};
        }
        s.loaded = true;
    }
    s.seen = props.value;

    const Response response = ui.response(id);
    if (response.focused || response.focusGained) s.active = true;

    TextEditorProps inner;
    inner.name = props.name;
    inner.placeholder = props.placeholder;
    inner.readOnly = props.readOnly;
    inner.wrap = true;
    inner.lineNumbers = false;
    inner.currentLine = false;
    inner.monospace = false;
    inner.find = false;
    inner.tabIndents = false;
    inner.submitOnEnter = props.submitOnEnter;
    inner.rows = props.rows;
    inner.maxRows = props.maxRows;
    inner.enabled = props.enabled;
    inner.reason = props.reason;

    NodeDesc node;
    node.kind = "textArea";
    node.role = Role::TextField;
    node.name = props.name;
    widget::apply_common(node, props);
    inner.layout = props.layout;
    TextEditorResult made;
    const std::uint64_t revision = s.editor.buffer().revision();
    text_node(ui, key, s.editor, inner, view, std::move(node), owner, made);
    out.node = made.node;
    out.clicked = made.clicked;
    out.hovered = made.hovered;
    out.focused = made.focused;
    out.submitted = made.submitted;
    if (s.active && !response.focused) {
        owner.commit();
        s.active = false;
    }
    owner.read();
    out.value = s.text;
    if (s.editor.buffer().revision() != revision) ui.invalidate();
    return out;
}

// ---- From data ------------------------------------------------------------------------------------------------------

namespace {

void declare_text_area(DataNode& node) {
    TextAreaProps props;
    props.name = node.name;
    props.placeholder = widget::text_value(node.props, "placeholder");
    props.readOnly = widget::bool_prop(node.props, "readOnly", false);
    props.submitOnEnter = widget::bool_prop(node.props, "submitOnEnter", false);
    const auto count = [&](std::string_view name, double fallback, double most) {
        return std::size_t(std::clamp(widget::number_prop(node.props, name, fallback), 0.0, most));
    };
    props.maxLength = count("maxLength", 0.0, double(kMaxAreaText));
    props.rows = count("rows", 3.0, 200.0);
    props.maxRows = count("maxRows", 8.0, 200.0);
    widget::common_from_data(props, node);
    std::string& value =
        widget::data_value(node.ui, node.ui.child_id(node.key), widget::text_prop(node.props, "value"));
    props.value = value;
    value = text_area(node.ui, node.key, props).value;
}

}  // namespace

void register_text_kinds(KindTable& table) {
    table.add(widget::widget_kind(
        "textArea", Role::TextField, false,
        {{"value", PropType::String, 0, 0, "", "", "What it holds."},
         {"placeholder", PropType::Text, 0, 0, "", "", "Shown while it is empty."},
         {"readOnly", PropType::Bool, 0, 0, "", "false", "It can be selected and copied, not changed."},
         {"submitOnEnter", PropType::Bool, 0, 0, "", "false",
          "Enter submits, Shift+Enter is a new line and Escape with nothing to undo leaves the field; off, Mod+Enter "
          "submits."},
         {"maxLength", PropType::Integer, 0, 65536, "", "0", "The most characters; 0 is 65536."},
         {"rows", PropType::Integer, 0, 200, "", "3", "The least height, in rows."},
         {"maxRows", PropType::Integer, 0, 200, "", "8", "It grows up to so many rows; 0 takes its layout's height."}},
        "A field of several lines, called by its \"name\".", declare_text_area));
}

}  // namespace fa::toolui
