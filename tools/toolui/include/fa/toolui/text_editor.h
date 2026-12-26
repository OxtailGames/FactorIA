// The editing core of a text of several lines (docs/design/TOOLUI_TEXT.md): carets and selections over a TextBuffer,
// the commands of a code editor, undo and redo that put the carets back, and changes that come from outside without
// losing either. Nothing here draws, reads input or touches the clipboard: a view does. Positions are BYTE offsets; a
// caret only stops between graphemes (the rules of fa/core/text_edit.h, which the one line field shares).
#pragma once

#include <cstddef>
#include <cstdint>
#include <deque>
#include <functional>
#include <optional>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/toolui/text_buffer.h"

namespace fa::toolui {

// What the editing commands need to know of a language.
struct TextLanguage {
    std::string lineComment;            // "//", "#", "--"; empty when the language has none
    std::string blockOpen, blockClose;  // "<!--" and "-->", used to comment when there is no line comment
    std::string brackets = "()[]{}";    // pairs, the opener first
    std::string indentAfter;            // a line that ends in one of these indents the next one
};

// The language of a name or a file extension ("js", "json", "py", "lua", "html", "css", "glsl" ...): plain text, with
// brackets and nothing else, for one that is not known.
TextLanguage text_language(std::string_view name);

struct TextCaret {
    std::size_t anchor = 0, head = 0;  // the selection is between them; the caret is at `head`
    float goal = -1;                   // where Up and Down aim (a column, or what the view uses); -1 when not moving so
    std::size_t begin() const { return anchor < head ? anchor : head; }
    std::size_t end() const { return anchor < head ? head : anchor; }
    bool empty() const { return anchor == head; }
};

// Bytes [begin, end) replaced with `text`.
struct TextEdit {
    std::size_t begin = 0, end = 0;
    std::string text;
};

// What a view knows of the rows on screen (soft wrap). Without one, a row is a line and a place in it is a column.
class TextRows {
public:
    virtual ~TextRows() = default;
    // `rows` rows below `from` (above when negative), as near `goal` as that row has; `goal` < 0 is set from `from`.
    virtual std::size_t vertical(std::size_t from, std::ptrdiff_t rows, float& goal) const = 0;
    virtual std::size_t row_begin(std::size_t from) const = 0;
    virtual std::size_t row_end(std::size_t from) const = 0;
};

enum class TextMove : std::uint8_t {
    Left,
    Right,
    WordLeft,
    WordRight,
    LineStart,  // the first character that is not a space; from there, the start of the line
    LineEnd,
    Up,
    Down,
    PageUp,
    PageDown,
    Start,  // of the text
    End,
};

struct TextEditorOptions {
    bool readOnly = false;      // the commands below change nothing; apply() still does
    std::size_t maxLength = 0;  // code points a user's edit may reach; 0 = no limit
    int tabWidth = 4;           // columns
    bool insertSpaces = true;   // Tab and a new indent write spaces
};

class TextEditor {
public:
    // Deterministic bounds: past them a command does less, never something else.
    static constexpr std::size_t kMaxCarets = 10000;
    static constexpr std::size_t kMaxSteps = 10000;                         // undo steps
    static constexpr std::size_t kMaxHistoryBytes = std::size_t(64) << 20;  // the last step is always kept
    static constexpr std::size_t kMaxBracketScan = std::size_t(1) << 20;    // bytes looked through for a match

    TextEditorOptions options;
    TextLanguage language;

    const TextBuffer& buffer() const { return buffer_; }
    std::string text() const { return buffer_.text(); }
    // Replaces everything, forgets the history and puts one caret at the start. False past TextBuffer::kMaxBytes.
    bool set_text(std::string_view text);

    // ---- Carets -----------------------------------------------------------------------------------------------------
    // In the order of the text and apart from one another; there is always at least one.
    const std::vector<TextCaret>& carets() const { return carets_; }
    const TextCaret& caret() const { return carets_[primary_]; }  // the one the view follows
    std::uint64_t moves() const { return moves_; }                // grows when the carets are set or moved

    void select(std::size_t anchor, std::size_t head);  // one selection
    void set_caret(std::size_t at, bool extend = false);
    void add_caret(std::size_t at);  // one more; on a caret that is there already, takes it away
    void set_head(std::size_t at);   // moves the end of the last selection made (a drag)
    void select_all();
    void select_word(std::size_t at, bool add = false);
    void select_line(std::size_t line, bool add = false);  // with its line end
    // One caret on every line between the two, from one column to the other (tabs count as their width).
    void select_columns(std::size_t anchorLine, std::size_t anchorColumn, std::size_t headLine, std::size_t headColumn);
    void add_caret_vertical(int direction);  // above the first caret (< 0) or below the last one
    // Without a selection, the word at the caret; with one, also the next place the same text stands.
    bool add_next_occurrence();
    bool collapse();  // several carets to one, then a selection to its caret; false when there was neither
    void move(TextMove how, bool extend = false, const TextRows* rows = nullptr, std::size_t page = 20);
    void go_to_line(std::size_t line, std::size_t column = 0);  // from 0, clamped

    std::size_t column_of(std::size_t at) const;
    std::size_t offset_at(std::size_t line, std::size_t column) const;
    std::size_t snap(std::size_t at) const;        // the caret place at or before `at`
    std::size_t snap_after(std::size_t at) const;  // at or after it: where a caret stands once something was written

    // The bracket at `at` or just before it and its partner, in that order. `skip` says which places do not count (in a
    // string or a comment). At most `limit` places are looked at.
    std::optional<std::pair<std::size_t, std::size_t>>
    matching_bracket(std::size_t at, const std::function<bool(std::size_t)>& skip = {},
                     std::size_t limit = kMaxBracketScan) const;

    // ---- Editing: false when nothing changed (read only, nothing there, no room) -----------------------------------
    std::string selected_text() const;  // every selection, one line end between two
    bool insert(std::string_view typed);
    bool paste(std::string_view text);  // one line for each caret when there are as many lines as carets
    bool new_line();                    // keeps the indent
    bool backspace(bool word = false);
    bool delete_forward(bool word = false);
    std::string cut();
    bool tab();  // indents the lines of a selection of several; else spaces to the next stop
    bool indent();
    bool outdent();
    bool toggle_comment();
    bool replace(std::vector<TextEdit> edits);  // in order and apart, in the text as it is: one undo step

    // A change made by someone else (a session, a tool): each one in the text as the ones before left it. The carets
    // and the history move with the text; the steps it writes over cannot be undone any more.
    bool apply(const std::vector<TextEdit>& edits);

    bool undo();
    bool redo();
    bool can_undo() const { return !undo_.empty(); }
    bool can_redo() const { return !redo_.empty(); }
    void seal();  // the next keystroke starts an undo step of its own

private:
    enum class Kind : std::uint8_t { Typing, Backspace, Delete, Other };
    struct Sub {
        std::size_t at = 0;
        std::string removed, added;
    };
    struct Step {
        std::vector<Sub> subs;  // as they were made, one after the other
        std::vector<TextCaret> before, after;
        std::size_t primaryBefore = 0, primaryAfter = 0;
        std::size_t bytes = 0;
        Kind kind = Kind::Other;
        bool open = true;  // the next keystroke of its kind may join it
    };

    bool commit(std::vector<TextEdit>& edits, std::vector<TextCaret> after, std::size_t primary, Kind kind);
    bool type(std::vector<TextEdit>& edits, Kind kind);  // carets end after what each edit wrote
    bool rewrite(std::vector<TextEdit>& edits);          // carets keep their place in the text
    bool fit(std::vector<TextEdit>& edits) const;        // maxLength
    void set(std::vector<TextCaret> carets, std::size_t primary);
    void moved();
    void record(Step step);
    void trim_history();
    bool has_room(const Step& step, bool back) const;
    void play(const std::vector<Sub>& subs, bool back);  // made again, or taken back from the newest
    void rebase(const TextEdit& edit);
    std::vector<std::size_t> selected_lines() const;
    std::string indent_unit() const;
    std::string with_line_ends(std::string_view text) const;
    bool remove(bool word, bool forward);

    TextBuffer buffer_;
    std::vector<TextCaret> carets_{TextCaret{}};
    std::size_t primary_ = 0;
    std::size_t last_ = 0;  // the caret set_head() moves
    std::uint64_t moves_ = 0;
    std::deque<Step> undo_;
    std::vector<Step> redo_;
    std::size_t historyBytes_ = 0;
};

}  // namespace fa::toolui
