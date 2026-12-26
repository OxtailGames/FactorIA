# The tools' own interface: texts of several lines

The editor of code and of text files and the field of several lines of the tools' own interface
([TOOLUI.md](TOOLUI.md)). The editing is apart from the drawing, so a panel, a test or a tool can edit a text without
a window.

## The parts

| Header | What it is | Draws |
|---|---|---|
| `fa/toolui/text_buffer.h` | `TextBuffer`: the bytes of a text, line by line | no |
| `fa/toolui/text_editor.h` | `TextEditor`: carets, selections, editing commands, undo | no |
| `fa/toolui/text_search.h` | `TextPattern`, `TextFinder`: find and replace | no |
| `fa/toolui/text_highlight.h` | `TextTokenizer`, `TextHighlight`: colour spans | no |
| `fa/toolui/widgets/text.h` | `text_editor` and `text_area`, the widgets | yes |

The one line field ([TOOLUI_WIDGETS.md](TOOLUI_WIDGETS.md)) shares the rules of graphemes and words
(`fa/core/text_edit.h`); positions here are **byte offsets** into the text without its BOM.

## The buffer

- `set_text` keeps what a file holds: a UTF-8 BOM is put aside and written back, line ends stay as they were (`newline()`
  is the one Enter writes: the first of the file), and bytes that are not UTF-8 are kept and written back unchanged
  (the editor shows each ill-formed piece as U+FFFD).
- A change costs what the lines it touches cost, not the file. Made for files of 10 MB; the most is 64 MiB
  (`kMaxBytes`), and a change past it is refused whole.
- `revision()` grows with every change and `changes_since` says which lines changed, so a reader redoes only those.

## The editing core

`TextEditor` owns a buffer. Carets are kept in the order of the text and never overlap; there is always one.

- **Carets**: by grapheme, word, line, page, document; several of them (`add_caret`, `add_caret_vertical`,
  `add_next_occurrence`) and a column (`select_columns`).
- **Commands**: typing, paste (one line for each caret when there are as many lines as carets), new line that keeps the
  indent and adds one after an opening bracket (or a `:` in Python), indent and outdent, toggle comment and matching
  brackets. The language comes from `text_language("py")`: an unknown name is plain text with brackets.
- **Undo** puts the carets back. Typing, Backspace and Delete join into one step until a new word starts, the carets
  move, the pointer places one or `seal()` is called. At most 10,000 steps and 64 MiB; the last one is always kept.
- **`apply()`** is for a change made by someone else (a session, a file that was reloaded): carets and history move with
  the text, and only the steps it wrote over cannot be undone any more. Use it instead of `set_text`, which forgets the
  history.
- **`replace()`** is an edit of the user's: one undo step, refused when read only, cut to `maxLength`.

## The widgets

```cpp
TextEditor editor;                    // the host keeps it with the text
editor.set_text(bytes);
editor.language = text_language("js");

TextEditorProps props;                // in the build
props.name = "script.editor"_k;
props.tokenizer = tokenizer;          // the same object from build to build
props.diagnostics = errors;
const TextEditorResult r = text_editor(ui, "code", editor, props);
if (r.changed) save_later(editor.text());
```

The editor writes in `Ui::mono_font()`, which is the interface's font until the host calls `set_mono_font`.
`text_editor` takes the room of its parent (a `layout.height` or `maxRows` changes that). The widget writes
`editor.options.readOnly` from its props. Its result also says: `submitted`, `marginClicked` (a line), `hover` (the
word under the pointer and its rectangle, with `props.hover`), `contextMenu`, the caret's `line` and `column`. A tool
that sets the node's value replaces the whole text as one step and submits it.

`text_area` is the field of a form or a chat: a proportional font, long lines wrap, no numbers, no find bar, Tab moves
the keyboard on. It grows from `rows` to `maxRows` rows and then scrolls, holds at most 65,536 characters and follows
the edit protocol of `text_field`: `changed` at every change, `committed` on submit or when the keyboard leaves,
`cancelled` when Escape brought the old text back. With `submitOnEnter`, Enter submits and Shift+Enter is a new line;
without it Mod+Enter submits. A value the host changes is taken while the field is not being typed in.

### Keys

`Mod` is Cmd on a Mac and Ctrl elsewhere; with Shift a move selects.

| Keys | What they do |
|---|---|
| Arrows, Page Up/Down, Home, End | move; Home goes to the first character that is not a space, then to the start |
| Alt (Mac) or Ctrl + Left/Right, Backspace, Delete | by word |
| Cmd + Left/Right/Up/Down/Backspace (Mac), Mod+Home/End | line, document |
| Mod + A, C, X, V, Z; Mod+Shift+Z (Ctrl+Y) | all, copy, cut, paste, undo, redo |
| Ctrl+Insert, Shift+Insert, Shift+Delete (not on a Mac) | copy, paste, cut |
| Tab, Shift+Tab | indent, outdent (with `tabIndents`) |
| Escape | close the bar; else several carets to one, then no selection; then the next Tab leaves the editor |
| Mod+/ | toggle comment |
| Mod+D | the word, then also its next place |
| Mod+Alt+Up/Down | one more caret |
| Mod+F; Cmd+Alt+F (Mac), Ctrl+H | find; replace |
| Cmd+G (Mac), F3, with Shift backwards | next match |
| Ctrl+G | go to line |

A chord has exactly its modifiers, so AltGr (Ctrl+Alt) types its characters. When there is nothing to undo, Mod+Z goes
on to the host's own undo.

### Pointer

A click places the caret, a second one takes the word and a third the line; a drag after them goes on by the same unit,
and past an edge it scrolls. Shift+click extends, Alt+click adds a caret, Alt+Shift+click or drag selects a column. A
click in the margin of numbers and marks is `marginClicked`, not a selection.

### Input method

What is being composed stands in place of the selection of the main caret, underlined, and is not in the text until it
is committed (then it is typed at every caret). The candidates are put at the caret (`Ui::set_caret_rect`). Caret and
selection in right to left text follow the layout's caret stops.

### What is drawn

Only the lines on screen: the current line, selections (also the spaces a wrap swallowed), the matches of the find bar,
matching brackets, colour spans, numbers, marks in the margin (`TextMark`), errors and warnings underlined with their
message as a tooltip (`TextDiagnostic`), text after the end of a line (`TextHint`), the composition and the carets.
There is no minimap.

### Colours

A `TextTokenizer` reads one line and the state it starts in (inside a comment, say) and answers its spans and the state
of the next line. After a change, lines are read again from the changed one until a line ends in the state it ended in
before; a build reads at most 64 KiB, and the rest follows in the next builds (lines the states have not reached are
plain meanwhile). A line longer than 20,000 bytes is plain.

### Find and replace

Plain or regular expression, with or without case, whole words. The syntax is in `text_search.h`; the matcher never
goes back over the text, so a pattern cannot take exponential time, and a search stops after 400 million steps with
nothing changed (it says so, or that the text kept changing when that is where the steps went). "All" replaces in one
undo step, or nothing when there are more than 100,000 matches. The bar searches in slices for about a millisecond a
frame: how many frames it takes depends on the computer, what it finds does not. "Previous" reads the text from its
start up to the caret, or to the end when there is no match before the caret.

## Speed

A build looks at the lines on screen, whatever the size of the file (the tests count lines, layouts and tokenizer calls
with 100 and 100,000 lines); a still editor asks for no frame but the caret's blink, which stops after a while and
without the window's focus. A frame (build, layout and drawing list, without the upload) of a 2880x1800 editor over
100,000 lines, Release on a MacBook Air M5 while other builds ran, with a trivial tokenizer:

| Doing | Median | 99th percentile |
|---|---|---|
| typing | 0.22 ms | 0.5 ms |
| scrolling | 0.13 ms | 0.25 ms |
| moving the caret | 0.15 ms | 0.25 ms |
| colouring after a comment was opened | 0.25 ms | 0.55 ms |
| searching | 0.25 ms | 1.9 ms |

The test `what a frame costs` in `widgets_text_tests.cpp` measures them.

What a command writes is made at once, in the frame that asks for it, and copies the lines it touches a few times each.
With a text of 10 MB, on the same computer: pasting it takes about 30 ms, undoing that 2 to 5 ms and redoing it 13 to
17 ms; the end of "replace all" with 88,000 matches 25 ms, and its undo or redo 21 ms. These are the only commands of
more than 8 ms: each is one change of the text, made whole, and costs what it writes (with 1 MB, paste, undo and redo
take 3 ms or less). A slice of a search takes 0.35 ms at most there and in a line of 100 KB; "previous" for "e" in the
10 MB takes about 600 slices, 150 ms in all.

## Limits

- At most 10,000 carets; the bar's query is at most 256 characters; the partner of a bracket is looked for 64 KiB away
  at most; the first 10,000 diagnostics are drawn.
- A line longer than 4,000 bytes is laid out in pieces of 256 columns, each on its own: ligatures and right to left
  runs do not cross a piece.
- With soft wrap the scroll bar counts lines, not rows.
- Columns are counted in characters, with tabs as their width: in a proportional font a column selection is not a
  rectangle.
- The fonts of the tools have no East Asian or emoji glyphs unless the host gives them a fallback: those are blank.
