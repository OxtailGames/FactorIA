// Texts of several lines (docs/design/TOOLUI_TEXT.md): the editor of code and of text files, and the field of several
// lines of a chat or a note. Both draw only the lines on screen and edit through TextEditor.
#pragma once

#include <cstddef>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>

#include "fa/toolui/text_editor.h"
#include "fa/toolui/text_highlight.h"
#include "fa/toolui/widgets/common.h"

namespace fa::toolui {

// The most code points a text_area takes (its value is handed over whole at every change).
inline constexpr std::size_t kMaxAreaText = 65536;

// An error or a warning under bytes [begin, end) of the text; the message is its tooltip.
struct TextDiagnostic {
    std::size_t begin = 0, end = 0;
    std::string message;
    bool warning = false;
};

// A dot in the margin of a line (a breakpoint, a changed line).
struct TextMark {
    std::size_t line = 0;  // from 0
    ColorRole color = ColorRole::Danger;
    std::string tooltip;
};

// Text shown after the end of a line, dim: a value while debugging, an author.
struct TextHint {
    std::size_t line = 0;  // from 0
    std::string text;
};

// The word under the pointer.
struct TextHover {
    std::size_t begin = 0, end = 0;  // bytes of the text
    std::string word;
    std::size_t line = 0;
    Rect rect;  // of the word, pixels of the framebuffer
};

struct TextEditorProps {
    Text name;         // what it is, for the registry and for tools
    Text placeholder;  // shown while it is empty
    bool readOnly = false;
    bool wrap = false;           // long lines go on in the next row instead of scrolling sideways
    bool lineNumbers = true;     // and the margin of the marks
    bool currentLine = true;     // the line of the caret is marked
    bool monospace = true;       // Ui::mono_font
    bool find = true;            // Mod+F, replace (Cmd+Alt+F, Ctrl+H) and Ctrl+G (go to line): a bar above the text
    bool tabIndents = true;      // Tab indents; Escape and then Tab leaves. Off: Tab moves the keyboard on
    bool submitOnEnter = false;  // Enter submits, Shift+Enter is a new line, Escape leaves (a chat)
    std::size_t rows = 3;        // the least height, in rows
    std::size_t maxRows = 0;     // it grows with its text up to so many rows; 0, or a layout height: the layout says
    std::shared_ptr<const TextTokenizer> tokenizer;  // colours; keep the same one from build to build
    std::span<const TextDiagnostic> diagnostics;
    std::span<const TextMark> marks;  // in the order of their lines
    std::span<const TextHint> hints;  // in the order of their lines
    bool hover = false;               // ask for TextEditorResult::hover (a build at every move of the pointer)
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};

// `changed`: the text is another one (the host reads it from the TextEditor). `focused`: the keyboard is in the text.
struct TextEditorResult : WidgetResult {
    bool submitted = false;
    std::optional<std::size_t> marginClicked;  // the line, from 0
    std::optional<TextHover> hover;
    bool contextMenu = false;          // asked for: show one (the right button, Shift+F10, the menu key)
    std::size_t line = 0, column = 0;  // of the caret, from 0
    std::size_t linesDrawn = 0;        // what the build looked at, whatever the size of the text
    std::size_t layoutsAsked = 0;      // texts it asked the cache to lay out
};

// The editor over `editor`, which the caller keeps with its text; one editor per key. The keyboard is in "<key>/view".
TextEditorResult text_editor(Ui& ui, std::string_view key, TextEditor& editor, const TextEditorProps& props);

struct TextAreaProps {
    Text name;
    std::string value;  // what it holds; while it is being typed in, it keeps its own text
    Text placeholder;
    bool readOnly = false;
    bool submitOnEnter = false;  // Enter submits, Shift+Enter is a new line, Escape leaves (a chat); else Mod+Enter
    std::size_t maxLength = 0;   // in characters; 0: kMaxAreaText
    std::size_t rows = 3;        // the least height, in rows
    std::size_t maxRows = 8;     // it grows with its text up to so many rows, then scrolls; 0: the layout says
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};

struct TextAreaResult : WidgetResult {
    std::string value;       // what it holds after this build's input
    bool submitted = false;  // Enter (or Mod+Enter) was pressed in it
};

// The same edit protocol as text_field: `changed` at every change, `committed` when it is submitted or the keyboard
// leaves it with another text, `cancelled` when Escape brought the old text back. Long lines wrap.
TextAreaResult text_area(Ui& ui, std::string_view key, const TextAreaProps& props);

}  // namespace fa::toolui
