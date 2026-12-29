# The tools' own interface: widgets

The widgets of `fa::toolui`: what every one of them does the same way, and what each one is. A widget declares nodes in
the tree of [TOOLUI.md](TOOLUI.md) and is drawn with the helpers of [TOOLUI_DRAWING.md](TOOLUI_DRAWING.md).

## The files

Each family has its header (`fa/toolui/widgets/<family>.h`) and its source (`src/widgets/<family>.cpp`), so that adding
to one never edits another:

| Family | Widgets |
|--------|---------|
| `basic` | label, heading, separator, button, checkbox, switch, radio group, segmented control |
| `fields` | text field of one line, number field, slider, vector field |
| `text` | the editor of code and text, the text area of several lines ([TOOLUI_TEXT.md](TOOLUI_TEXT.md)) |
| `layout` | form row, section, scroll area, splitter |
| `lists` | list, tree, table, grid of pictures ("Views of many rows", "Drag and drop") |
| `menus` | menu, menu button, context menu, drop-down, search box, dialog, popover, sheet, tooltip ([what opens over the window](TOOLUI_OVERLAYS.md)) |
| `dock` | the docked panels ([their page](TOOLUI_DOCK.md)) |
| `tabs` | tabs ("Tabs") |
| `pickers` | colour field and picker, gradient editor ([their page](TOOLUI_PICKERS.md)) |
| `plot` | plots ([the same page](TOOLUI_PICKERS.md)) |
| `feedback` | progress, busy, badge, empty state, toast, picture ("Feedback") |
| `markdown` | the reader of a Markdown document ("A document to read") |

`widgets/common.h` has `WidgetResult` and one `register_<family>_kinds` per family, which `KindTable::standard()` calls.

## The contract

```cpp
if (button(ui, "save", {.name = "file.save"_k, .icon = Icon::Save}).clicked) document.save();

const CheckResult visible = checkbox(ui, "visible", {.name = "entity.visible"_k, .value = entity.visible});
if (visible.changed) entity.visible = visible.checked;
```

- **One function.** It declares its node or nodes under the open node and returns what happened since the last build:
  `clicked`, `changed` (the value is another one, at every step of an edit), `committed` (an edit ended with a new value),
  `cancelled` (an edit was given up: the value is the one of before), `hovered`, `focused` and `node`. A widget with a
  value returns it too (`on`, `checked`, `value`, `open`, `size`). The caller keeps the value and gives it at every
  build.
- **Props are a struct** for designated initialisers. Every one ends with `tooltip`, `enabled`, `reason`, `shown` and
  `layout`. Of `layout` only the outer members are read (width, height, the limits, grow, shrink, `alignSelf`): how the
  inside is arranged is the widget's.
- **Texts are `Text`**: a key, or `literal_text` for data. No widget takes a bare string as something to say.
- **The id is the key** the caller gives, under the id of the open node. No language changes it.
- **Off has a reason.** `enabled = false` with `reason`: the tooltip says it and so does the registry. A widget that is
  off takes no pointer press, key or text.
- **The tooltip is text**, not a drawing: `ui.tooltip_of(node)` gives the reason when off, else `tooltip`, else the
  whole of a text that was cut (the text of something that takes presses, the name in a tab say, is told by that and
  takes none of its own). It is on the part a pointer finds: every option of a radio group or segmented control
  (an option's own `tooltip` or `reason` goes first), a section's header and not its content, a form row's name, cut or
  not, a splitter's handle, and a heading or separator that has one. A cut row name with a tooltip says both, the whole
  name first.
- **The theme gives the look.** Colours, radii, spacing and the sizes of the controls are roles and steps of the theme.
  The proportions inside a mark, the dot of a changed row, the inset of a scroll bar, the step of the arrow keys and
  the limits of the name column are fixed numbers in `paint.cpp` and `layout.cpp`.
- **The keyboard alone** reaches and works every widget that does something, and shows where it is.
- **The registry** lists each node of it that has a role, with a name, a value when it has one and its `actions`
  (`press`, `type`, `set`).
- **Nothing moves by itself**: a window of widgets at rest asks for no build and no frame (only the caret of a field
  being typed in blinks, with a draw and no build).

### An id names what is edited

A widget's edit, its text while it is typed in, its undo steps and whether a section is open all belong to its id. So an
id carries the identity of what is edited: the entity, the component, the file. `ui.keyed(key)` is a container that only
adds to the ids of what it holds, closed with `close()`:

```cpp
// An inspector: the field of another entity is another field.
ui.keyed(entity.id);
ui.keyed("transform");
form_row(ui, "name", {.name = "entity.name"_k}, [&] {
    const TextFieldResult name = text_field(ui, "value", {.name = "entity.name"_k, .value = entity.name});
    if (name.committed) entity.name = name.value;
});
ui.close();
ui.close();
```

Picking another entity while the name is being typed commits the edit to the id of the first one, and nothing typed for
one is ever applied to the other. Put it around whole rows; what should stay as it is across them (a section that stays
open) goes outside it, with the `keyed` inside. It is as large as what it holds, so it goes inside a part that fills
its room (a scroll area), not around it. In a tree from data a container's `id` does the same. An edit is not
given up because the `value` given changes: a live value may change under a field on purpose, and what is typed stays.

### Edits and Undo

A widget that changes a value of what is being edited reports the edit (`take_edits()`, TOOLUI.md, "Edits and Undo"):

| Widget | Edit |
|--------|------|
| toggle button, checkbox, switch, radio group, segmented | one whole step (`begin`, `commit`) |
| text field | `begin` at the first character, `change`, then `commit` (Enter, leaving, the registry) or `cancel` (Escape, or its own undo back to the text it began with) |
| text field, its clear button | one whole step to `""` |
| number field, slider, vector field | a drag is `begin` at its first change, `change`, then `commit` or `cancel` (Escape); a value typed, set or stepped with a key is one whole step. A vector field's value is the list, under its own id |
| colour field | everything done while its picker is open is one edit: `commit` on closing, `cancel` on Escape ([TOOLUI_PICKERS.md](TOOLUI_PICKERS.md)) |
| gradient editor | a drag, a key, a button or a typed value is one edit |
| plot | none: a selected range is how it is looked at |
| section, scroll area, splitter, tabs, width of the name column | none: that is how a window is arranged, not what it edits |

A change replaces the change before it while the host has not read it (`take_edits()`). What a password field
holds is in its edits and events, since the host needs it, and they are marked `secret`: whatever writes them out leaves
the value out, as `events_json` and the registry do.

A field that stops being declared while it is edited (its panel closed, another tab) has no result to say so: its commit
is only in `take_edits()` (and, from data, `take_events()`). Declared again, it shows the `value` it is given.

A splitter still says `changed`, `committed` and `cancelled` in its result, so that a host can save the size.

### From data

Every widget is also a kind of `KindTable::standard()`, and `build_from_data` gives the same tree as the code (the same
registry, the same layout): `{"kind": "button", "id": "save", "name": "Save", "props": {"icon": "save"}}`. The name of
a widget is the node's `name`; the common properties (`enabled`, `reason`, `tooltip`, sizes) go in `props` like the
others (TOOLUI.md, "A tree from data"). A wrong one is an error node with the JSON pointer and the word that was meant.

A tree from data has no caller to keep a value: the widget keeps what the user chose (`on`, `value`) until the data says
another one. What the user did comes out of `take_events()`, with `submit` for Enter in a field.

## Basic

`fa/toolui/widgets/basic.h`.

- **label**: one line, cut with an ellipsis and whole in the tooltip; `wrap` for several. `selectable`: a drag or a
  double click selects, `Mod+A` all, `Mod+C` copies the selection (all of it when nothing is selected). `link`:
  underlined, as wide as its text in a column, pressed by a click, Enter or Space.
- **heading** and **separator**: the title of a part and a thin line (`vertical` in a row).
- **button**: an icon and its name. `Primary` is the one that stands out and is for Play and for the button Enter
  presses in a dialog; `Toggle` stays on (`on`, the result's `on`), in the accent colour; `Danger` destroys something,
  so the caller asks first or keeps a backup.
  `compactable` with an icon leaves only the icon while `ui.set_button_names(false)`; the name is then its tooltip and
  stays in the registry. `bare` does the same whatever the setting, for a button whose name has no room. `shortcut`
  presses it (`parse_shortcut`).
- **checkbox**: `Off`, `On` or `Mixed`; a press turns a mixed one on. In the registry and in edits its value is `true`,
  `false` or `"mixed"`.
- **switch** (`toggle_switch`): on or off.
- With `hideName` a checkbox or switch draws only its mark, for a form row that names it already; the name stays in the
  registry.
- **radio group** and **segmented**: one of several `Choice`s (`key` is the value, `name` what shows; each may be off
  with its reason, and have its own `tooltip`), one under the other or side by side. The group is one stop of Tab, on the chosen one; the arrows,
  Home and End move and choose, over the ones that are off. `set` in the registry takes a key, on the group.

## Fields

`fa/toolui/widgets/fields.h`. **text_field** is a box of one line over `fa::text_edit`.

- While it is being typed in it keeps its own text; else it shows `value`.
- Enter and leaving it commit; Escape brings back the text it had (`changed` and `cancelled`). Enter is also
  `submitted`, whether or not the text changed. Focus by the keyboard selects all. Arrows, Home, End, by word (Alt on a
  Mac, Ctrl elsewhere), with Shift to select; `Mod+A`, `C`, `X`, `V`. On a Mac `Cmd+Backspace` deletes to the start of
  the line; elsewhere `Ctrl+Insert` copies, `Shift+Insert` pastes and `Shift+Delete` cuts the selection.
- A shortcut takes exactly its modifiers (Shift aside), so AltGr, which is Ctrl+Alt, only types.
- `Mod+Z` undoes and `Shift+Mod+Z` redoes what was typed, deleted, pasted or cut in the field (`Ctrl+Y` also redoes,
  off a Mac). A run of typing is a step up to the next word. With nothing left to undo or redo the chord goes to the
  window's shortcuts and the host, whose Undo then runs. The steps go when the field stops being declared, and a
  password field's when the keyboard leaves it. `TextHistory` (`fa/toolui/text_history.h`) is the stack, at most 100
  steps and 64 KiB, for another editor to use.
- `placeholder` shows while it is empty; `error` is under it, with its border marked, and in the registry as an `alert`.
  With `errorFloats` it floats under the box and takes no room (a field in a row).
- `selectBytes` above 0 makes the keyboard, when it comes, select only that many first bytes (a file's name without its
  extension).
- `reset` given another number makes the field take `value` again, the caret at its end, even while it is being typed
  in (a command line that brings back what was typed). With `takesTab` the field keeps Tab for the host, which reads
  it from `Ui::response` (a completion); Shift+Tab still moves back.
- `search` adds a magnifier and, when there is text, a button that clears it.
- `password` shows dots, is neither copied nor cut, and the registry never gives its value (`secret` says so).
- `maxLength` in code points; 0 is 4,096. What does not fit is cut between whole characters, never inside an emoji.

**number_field**, **slider** and **vector_field** hold `double`s. The caller keeps the value and gives it at every build.

- A drag sideways changes the number, Shift ten times finer, Escape gives it up. With a `step` the drag keeps to its
  grid; the limits hold whatever is done. A drag that ends where it began is no edit.
- A click, Enter or Space turns a number field into a text field. It takes arithmetic (`12*3`, `(1+2)/4`, with a
  point for decimals) and its own `unit`. Enter or leaving keeps it, clamped to the limits; Escape drops it, and does
  not close the dialog or menu around it. A text that is not a number stays, with a message under it, and is dropped on
  leaving. `evaluate_number` and `format_number` (`fa/toolui/number_text.h`) read and write them.
- With the keyboard on it, arrows move by `step` (without one, a hundredth of the range, or 0.1; 1 with no decimals),
  Shift by a tenth of that, Page Up and Down by ten, Home and End to the limits.
- `decimals` digits are shown; negative: up to three, more for a finer step or a short range.
- `mixed` (several objects with different values) shows a dash and `null` in the registry: nothing drags or steps it,
  and what is typed is for all of them.
- The slider's number is a number field beside the track, and the whole is one stop of the keyboard. It is as wide as
  the longest number the range and its decimals can write (up to a limit, past which it is cut), so the track does not
  move under a drag. A press on the track goes there, a drag from the knob moves it from where it is, and a double
  click brings `reset` back. Mixed, it has no knob until a press or a typed value gives one. A track needs two ends: a
  limit not given is 0 below and 1 above, or stands clear of the other one.
- The vector field has 2 to 4 numbers with X, Y, Z, W before them. `linkable` adds a button; while `linked`, a change
  of one scales the others by the same factor (one at 0 takes those at 0 with it, and mixed ones stay). `edited` says
  which components were given a value, so that of a multiple selection only those are written.
- The registry's `set` takes a number (also as text, for a number field) or the vector's list, where `null` leaves a
  component as it is.

## Tab bars

`fa/toolui/widgets/tabs.h`. The host keeps the list and which one is chosen; the widget says what the user asked for.
`value` is the chosen key (`changed`: it is another), `closeRequested` the tab to close (ask first if it is `unsaved`),
and `moved` with `movedTo` the tab to put somewhere else: its index once taken out of the list and put back.

- A press chooses. The row is one stop of the keyboard, on the chosen tab: Left, Right, Home and End choose another, and
  `set` on the tabs takes a key.
- A tab that is `closable` has a close button; Delete on it and the middle button ask the same.
- With `reorderable`, a drag shows a line where the tab would go, and Escape gives it up; Shift with the four keys moves
  it one place or to an end.
- `unsaved` is a dot before the name, read as "Unsaved changes".
- `doubleClicked` is the tab that was pressed twice (to pin it or give it the whole window, as the host likes).
- With `detachable`, a tab dragged more than half the row's height out of the row is the host's: `draggedOut` names it
  and `dragSource` is the id to start a `Ui::start_drag` from, in that build.
- With `menu`, the right button, Shift+F10 or the menu key on a tab is told in `menuAsked`, with `menuTarget`, the
  id of its node: keep it and give it to `context_menu`. `places` lists the tabs on screen with their key, id and
  rectangle (that of the last build).
- With a `tabScope`, the ids are `<tabScope>/tab:<key>` instead of under the strip, so a tab moved to another row of the
  same scope keeps the keyboard.
- Only the tabs that fit are declared. The rest are in the menu at the end ("3 more"), and the chosen one is always on
  screen. When more than 50 do not fit, the menu gives way to a search field over them. A tab is never narrower than
  about half the name column: a long name is cut, and hovering shows it.
- A row of tabs takes the width it is given, never that of its tabs.
- A row declared from data keeps the order the user gave it while the data gives the same tabs in the same order. When
  the chosen one leaves the data, the one now in its place is chosen, or the last, and "choose" says which.

## Feedback

`fa/toolui/widgets/feedback.h`.

- **progress**: a bar for the part done, 0 to 1, with its percentage, rounded down.
- **busy**: an arc that turns, for work with no end in sight. While some of it can be seen it asks for 30 pictures a
  second, without a build; out of sight, hidden or with reduced motion it asks for nothing.
- **badge**: a word or a count in a pill. `success`, `warning` and `error` have their own icon.
- **empty_state**: what is missing, what to do about it and the button that does it (`clicked`), in the middle of the
  room it is given.
- **toast**, inside **toasts** (the stack at the bottom right): a message with an optional action. It is dismissed after
  `seconds` (6; 0: never), or by its close button or its action; `dismissed` says so once, and the host takes it off its
  list. The time stops while the pointer or the keyboard is on it, and while it is hidden. A toast without an action lets
  the pointer through to what is under it (but for its close button). `count` over 1 shows how many times in a row it was
  said, and a new count starts its time again. The host declares the newest first: a stack shows three, and the older
  ones fold into one "N more" line (`more`: the host opens its log). A folded one with an action waits without its time
  running; one without keeps counting. A dialog covers the stack.
- **picture**: the view of a texture, kept in its shape over squares that show its transparency. With no view yet an
  icon stands for it. Its `name` is what is read in its place.

## Several lines

`fa/toolui/widgets/text.h`: **text_editor**, over a `TextEditor` of the caller, for code and documents, and
**text_area**, the field of several lines of a form or a chat. What they do and how they stay fast is in
[TOOLUI_TEXT.md](TOOLUI_TEXT.md). Only the text area is a kind of the registry: the editor needs an object of the host.

## Layout widgets

`fa/toolui/widgets/layout.h`. What they hold is declared by a function given to them.

- **form_row**: the name, the control, a mark when `changed` and, when `resettable`, a Reset button (`reset` in the
  result; its room stays while there is nothing to reset). The rows of one section (of the window outside any) share the
  width of the name column. It is dragged at its edge: Left and Right move it by 8, Home and End go to 48 and 600, a
  double click puts it back. The keyboard is on the edge of the first row only.
- **section**: a header that folds its content, which is only declared while open. It remembers by id (`defaultOpen`
  the first time), or follows `open` when the caller gives it at every build. Enter or Space toggle, Left closes, Right
  opens; `set` takes `true` or `false` on the node `<id>/header`. Its content's ids are under the section's.
- **scroll_area**: takes what is left of its parent unless it is given a height. With `focusable` the arrows, Page Up
  and Down, Home and End scroll it.
- **splitter**: two panes and a handle. `size` is the first pane's until the user drags; when the caller gives another
  `size` it is taken. `min`, `minOther` and `max` limit it. The handle takes the keyboard (arrows by 8, Home and End to
  the limits), a double click puts `size` back, and `set` takes a number. Like a scroll area it takes what is left unless
  given a height.

## Views of many rows

`fa/toolui/widgets/lists.h`: `list`, `tree`, `table` and `grid` (of pictures, such as files). None copies its rows: it
shows a **model** and asks only for the rows it declares, those on screen and one to each side. A tree from data
can declare a `list` of texts; `tree`, `table` and `grid` need a model and are declared from code.
A data list given its `count` holds only some rows: when others come into sight its host gets the event `range`
(`{"first", "count"}`, at most 1,000 rows) and answers with those `items` and their `first`. Such a list selects one row
and has no typing to find one.

- **Models.** `ListModel` gives the count, the key and the text of a row and the row of a key; `VectorModel` is one over
  a vector (call `changed()` after changing it). `TableModel` adds the text of a cell and the order of two rows by a
  column. `TreeModel` gives the children and the parent of a key. Keys are not empty and no two rows share one.
  `tip()` is the tooltip of a row, given to the whole row: a tooltip on a row's content would take its presses.
- **Rows** are of one height, or of their own (`mixed_heights()`, then every height is read once for each
  `revision()`). The rows seen stay where they are when the model changes above them. A row is a whole number of pixels
  tall at any scale.
- **Selection is by key** (`Selection`, kept by the caller or by the view): it stays when the model is filtered, sorted
  or read again. A click selects one; Cmd/Ctrl adds or removes one; Shift takes the range from the anchor; a click on
  the empty space clears it (not with Cmd/Ctrl or Shift held). `multiple = false` keeps to one. Every row needs a key of its own: an error names one that
  two rows have, both show and do what the key says (selected as one), and a press or the cursor stays on the row it was
  put on.
- **The keyboard**: Up, Down, the page keys, Home and End move (with Shift they select the range), Space adds or removes
  the row, Mod+A selects all, typing goes to the next row whose text starts with what was typed (the case of A to Z does
  not count; `typeToFind = false` turns that off), Enter activates (as a double click does; a held key only once), F2 renames in place when `renamable`,
  Delete (on a Mac also Backspace) asks the host to remove the selected rows. The view changes no model: `activated`,
  `renamed`, `remove` and `context` say what was asked.
- **A rename** starts from the model's `edit_text()` of the row (its text, unless it says otherwise) each time; the owner
  may ask for one (`rename` in the view's props), and the model says how much of it is selected (`edit_select()`,
  bytes; 0: all). Enter, leaving the field or scrolling the row out of sight confirms; Escape, or the row leaving the
  model, gives it up and its edit ends in `cancel`. Rows added, removed or reordered meanwhile keep the renamed one in
  view.
- **A name that is not one**: `renameCheck` in the view's props says why (an empty text: it is one). The reason floats
  under the field while it is typed, Enter keeps the field open, and leaving it gives the rename up.
- **A list that follows its end** (`followEnd`, a log): it starts at its last row and stays there while rows are
  added. Scrolled back, the rows seen stay where they are (`ListResult::atEnd` is false); down to the end again, it
  follows again.
- **Inside a row** `content` declares what it holds instead of its icon and text, and `tail` small buttons at its right
  end.
- **A callback may change the model** while the rows are declared (`content`, `tail`, a table's `cell`, a thumbnail): a
  button of a row may erase it. The change must give the model another `count()` or `revision()` (a tree: another
  `revision()`). The view declares no more rows in that build and asks for one more; a rename in another row stays open.
  After three such builds in a row (a model that changes at every one) it asks for no more, declares the rows there are
  and says so in `Ui::errors()`, so that a window at rest never spins.
- **Cost** follows what is on screen: a still view asks for no frame, and a build declares and asks the same of 1,000
  rows as of 1,000,000. What walks the model is done when it changes (the line of each row of mixed heights, the open
  nodes of a tree, a sort) or on an action (typing to find a row, a range or select all, fitting a column).
- **What is slow once is made over several builds**, on the main thread, about 1.5 ms of each; `ListResult::settled`
  is false meanwhile, and the view asks for the builds itself. The result is the same however it is cut.
  - A **sort** of more than 8,192 rows: the order it had is shown until the new one is whole (the model's order the
    first time), never a half-sorted list.
  - A model that **changes meanwhile** does not start it again: what was being made is shown, nearly right, and the next
    order (or list of a tree) starts from the model as it is then. One that never rests is never `settled`, and still
    costs no more than a part in each build.
  - A **tree** of more than 8,192 open nodes (with a filter, of nodes): the rows it had are shown until the new list
    is whole, less those of nodes that left the model; the first time, its first rows, and more in each build.
  - **Typing** to find a row looks at 20,000 rows a build, and goes on there if more is typed; a click or a key that
    moves the cursor ends the search.
  - A model that changes while its sort or tree is being made starts it again; after two such restarts in a row it
    is made at once, so that one that changes at every build still gets its order.
- **A range of 4,096 rows or more** is held by `Selection::keys` (a `KeySet`) as the list of its keys, not as a set:
  `contains`, `size`, `insert`, `erase`, iteration and comparison answer as a `std::set` would, but iteration follows
  the order the rows had, not that of the keys. Select all of 100,000 rows takes about 3 ms (a set took 19).

A **tree** keeps what is open by key (`OpenKeys`; `flipped()` and `restore()` save it). Left closes a node or goes to
its parent, Right opens it or goes to its first child. `filter` shows the nodes whose text holds it (the case of A to Z
does not count) and their parents, opened. `ui.reveal(id, key)` opens the parents of a node and scrolls to it. A loop in
the model is shown once, and depth is cut at 256.

A **table** has columns with a key, a name, a width and a minimum. Their order, widths, hidden ones and sort are a
`TableState`. A click on a header sorts by it (again: the other way; a third time: the model's order); rows that compare
the same keep the order of their keys. A header is dragged to move its column and its edge to resize it; a double click
on the edge fits the width to what is on screen. From the keyboard, on a header: Enter sorts, Mod+Left and Right move,
Shift+Left and Right resize, Shift+Enter fits; its context menu is `headerContext`, and `set_column_hidden` hides or
shows one. The first `frozen` columns do not scroll sideways. A cell holds its text or what `cell` declares. With
`cells` the selection is a rectangle of cells (`column`, `anchorColumn`), else rows. Mod+C copies the selected rows or
cells with tabs between cells and a line each; more than 16 MiB copies nothing. More than 4,194,304 rows are not sorted.
Only the rows and the columns in sight are nodes, so 100,000 rows by 200 columns cost what 20 by 8 do.

With `edit` (and `cells` and `renamable`) the table is a **spreadsheet**: typing replaces the text of the cell of the
cursor; Enter, F2 or a double click edit it; Enter goes down (Shift: up), Tab right (Shift: left), the up and down
arrows too, and all the arrows when typing started it; Escape gives up. What was typed comes as `renamed` (row and
column): the table writes nothing. A cell for which `TableModel::can_edit` says no gives `activated` instead, for the
host's own picker; one for which `scrubs` says yes gives `scrub` while it is dragged sideways. Mod+C quotes a cell that
holds tabs, newlines or quotes, Mod+V gives `pasted` and Delete gives `remove`. `rename` starts the edit of the
cursor's cell from the host, and `headerClicked`, `TableColumn::sorted` and `mark` let a host that sorts by itself
show it in the header. `table_cell_id` and `table_header_id` name a cell and a header for tests and tools.

A **grid** wraps tiles of side `tile` (16 to 512). Left and Right move by one tile, Up and Down by a row. A
`ThumbnailSource` is asked for the picture of each tile declared and told (`dropped`) when one is no longer seen; with
none, or while it has none, the tile shows its icon. A grid that stops being declared does not call `dropped`.

In tests and for tools, the registry finds a row or a cell that is not declared by its id
(`<view>/view/rows/<key>`): `registry_scroll_to` asks the view to show it, and after a build it can be pressed. `set`
on the view takes a key or a list of keys, selects them and shows the first. `registry_scroll_to` fails for a key that
no row has, naming it (with the nearest one, among 1,000 rows or fewer), and for a node that a tree's filter hides.
Of a table's columns, the id of a header (`<table>/header/~scroll/<column>`) brings the column into sight; the id of a
cell brings its row.

A view takes the wheel only along the way it can scroll: the other way goes to what holds it, and so does a turn past
its first or last row, as at the end of a scroll area. Over the view's scroll bar the wheel moves the view.

## Drag and drop

What is dragged is `DragData` (`fa/toolui/drag.h`): a kind, JSON data, and a label and icon shown beside the pointer. A
view's `drag` gives it for the selected rows; its `accept` answers, for what is over a place, yes or no and why (the
reason is shown with the picture). A place is a row and `Before`, `Into` or `After` (`dropBetween`, `dropInto`), or the
view itself (a tree's `dropsInto` says which rows take things into them: over the others a drop goes before or after).
What is let go arrives in `dropped`; the view moves nothing. Near an edge the view scrolls, a closed node
of a tree held over for 0.6 s opens, and Escape gives the drag up.

Outside these views: `ui.start_drag(node, data)` starts one and `ui.drop_target(node)` with `ui.drop_verdict(...)`
takes it. Files from the system arrive the same way, with kind `files` and a list of paths, from `ui.drop_files(paths,
x, y)`. To and from a panel drawn with ImGui, `panel_payload` and `drag_from_payload` translate the kinds `entity`,
`asset`, `imageLayer` and `vectorItem`; the host passes them on (`ui.drag_external`, `ui.drop_external`,
`ui.cancel_drag`). Those payloads hold one thing: of several dragged entities only the first reaches an ImGui panel.

## Painting

`fa/toolui/paint.h` draws a whole `Ui` into a `DrawList`: a widget only says its shape (`Decor`: a `Skin` and a colour
role) and the theme gives the rest.

```cpp
icons.begin_frame();
glyphs.begin_frame();
list.begin(size, icons.white());
list.rect({0, 0, float(size.width), float(size.height)}, theme.color(ColorRole::Surface));
paint(ui, list, icons, glyphs, scratch);
icons.flush(painter);
glyphs.flush(painter);
list.resolve_pages([&](int page) { return glyphs.view(page); });
painter.upload(list.frame());
```

The accent colour means chosen or on, and nothing else. The ring of the keyboard shows only when the keyboard put the
focus there. `ui.set_preview(id, preview::kHot)` shows a node hovered, pressed or focused with no event, which is how
`fa_toolui_gallery` draws every widget in every state (`toolui_widgets_<dark|light>_<1x|2x>.png`, ctest
`toolui_gallery`). The views of many rows have their own page (`toolui_views_<dark|light>_<1x|2x>.png`).

## A document to read

`fa/toolui/widgets/markdown.h` shows a `MarkdownDoc` (`fa/toolui/markdown.h`) made of toolkit nodes: headings, lists,
quotes, rules, tables, code blocks with a Copy button, and links. It has no kind in data: the document is an object of
the host's.

`MarkdownDoc::parse(source, limits)` reads the text once and can run on any thread; the result never changes, so it can
be shared between threads. `blocks()`, `headings()`, `anchor(slug)` (the slug of `markdown_slug`, repeated headings
get `-1`, `-2`) and `find(query)` (the matches in the order of the document, ASCII letters without case) are what a
host needs for an index, links within a page and a search.

The text is **not trusted**. Nothing in it is run, opened or fetched: a picture is shown as `[image: its text]`, HTML
comments are dropped and other HTML is shown as written. A pressed link is only returned to the host, which decides,
and its tooltip is the address as written. Size, blocks, characters of a block, spans, columns and nesting are bounded
(`MarkdownLimits`); what goes past the size or the blocks ends with a line that says so (`cut()`).

Only the blocks in sight are laid out and declared, so the cost of a frame follows the window and not the length of the
document. `MarkdownPlace` is where the reader is: the widget writes it at every build, and with `jump` set it goes
there instead (a heading, a match, the way back). Arrows, Page Up, Page Down, Home and End scroll it.

| Property | Type | Default | What it is |
|---|---|---|---|
| `doc` | `shared_ptr<const MarkdownDoc>` | none | The document. Nothing is shown without one. |
| `place` | `MarkdownPlace*` | none | Where it is read, kept by the host. |
| `matches` | `span<const MarkdownMatch>` | none | Marked, in the order of `find`. |
| `current` | index | none | The match that stands out. |
| `name` | text | none | Of the page. |
| `enabled`, `reason`, `shown`, `layout`, `tooltip` | | | As in every widget. |

`MarkdownResult` has `link` (the target of the pressed link) and `copied` (a block of code went to the clipboard).

## Properties of each kind

The properties a tree from data takes besides the common ones. A test compares these tables with the code.

### `label`

A text; a long one is whole in its tooltip.

| Property | Type | Default | What it is |
|---|---|---|---|
| `text` | text | none | What it says. |
| `selectable` | bool | `false` | A part of it can be selected and copied. |
| `link` | bool | `false` | Underlined, and it can be pressed. |
| `wrap` | bool | `false` | Several lines; else one, cut with an ellipsis. |
| `dim` | bool | `false` | Secondary text. |
| `font` | enum: `small`, `body`, `strong`, `title`, `display` | `"body"` | A step of the theme's font sizes. |
| `bold` | bool | `false` | Bold. |

### `heading`

The title of a part.

| Property | Type | Default | What it is |
|---|---|---|---|
| `text` | text | none | What it says. |

### `separator`

A thin line.

| Property | Type | Default | What it is |
|---|---|---|---|
| `vertical` | bool | `false` | Between the items of a row. |

### `button`

A button, called by its "name".

| Property | Type | Default | What it is |
|---|---|---|---|
| `icon` | icon | none | The name of an icon before its name. |
| `style` | enum: `plain`, `primary`, `toggle`, `danger` | `"plain"` | primary is for Play alone; toggle stays on; danger destroys something. |
| `on` | bool | `false` | Of a toggle. |
| `compactable` | bool | `false` | Only its icon when the user hides the names of buttons. |
| `shortcut` | shortcut | none | Keys that press it, such as Mod+S. |

### `checkbox`

A box that is on or off, called by its "name".

| Property | Type | Default | What it is |
|---|---|---|---|
| `value` | enum: `off`, `on`, `mixed` | `"off"` | mixed: some of what it stands for are on. |
| `hideName` | bool | `false` | Its name is not drawn. |

### `switch`

A switch, called by its "name".

| Property | Type | Default | What it is |
|---|---|---|---|
| `value` | bool | `false` | On. |
| `hideName` | bool | `false` | Its name is not drawn. |

### `radioGroup`

One of several, one under the other.

| Property | Type | Default | What it is |
|---|---|---|---|
| `choices` | choices | none | The options: an id each, or {"id", "name", "icon", "tooltip", "enabled", "reason"}. |
| `value` | string | none | The id of the chosen option. |

### `segmented`

One of several, side by side.

| Property | Type | Default | What it is |
|---|---|---|---|
| `choices` | choices | none | The options: an id each, or {"id", "name", "icon", "tooltip", "enabled", "reason"}. |
| `value` | string | none | The id of the chosen option. |

### `textField`

A field of one line, called by its "name".

| Property | Type | Default | What it is |
|---|---|---|---|
| `value` | string | none | What it holds. |
| `placeholder` | text | none | Shown while it is empty. |
| `error` | text | none | Why the value is refused: shown under the field. |
| `search` | bool | `false` | A magnifier and a button that clears it. |
| `password` | bool | `false` | Dots; neither copied nor listed or written out. |
| `maxLength` | integer | `0` | The most characters; 0 is 4096. |

### `numberField`

A number that is dragged or typed, called by its "name".

| Property | Type | Default | What it is |
|---|---|---|---|
| `value` | number | `0` | What it holds. |
| `mixed` | bool | `false` | A dash: the selected objects differ. |
| `min` | number | none | The least it takes. |
| `max` | number | none | The most it takes. |
| `step` | number | `0` | The grid of a drag and what an arrow moves by. |
| `decimals` | integer | `-1` | Digits after the point; -1: 3, or more for a finer step or range. |
| `unit` | string | none | Written after the number: "px", "s". |

### `slider`

A number between two ends, on a track with the number beside it.

| Property | Type | Default | What it is |
|---|---|---|---|
| `value` | number | none | What it holds; the least when not given. |
| `mixed` | bool | `false` | A dash: the selected objects differ. |
| `min` | number | `0` | The left end of the track. |
| `max` | number | `1` | The right end of the track. |
| `step` | number | `0` | The grid of a drag and what an arrow moves by. |
| `decimals` | integer | `-1` | Digits after the point; -1: 3, or more for a finer step or range. |
| `unit` | string | none | Written after the number: "px", "s". |
| `reset` | number | none | What a double click on the track brings back. |

### `vectorField`

Two to four numbers in a row.

| Property | Type | Default | What it is |
|---|---|---|---|
| `value` | numbers | `[0, 0, 0]` | Two to four numbers; null is a mixed one. |
| `min` | number | none | The least it takes. |
| `max` | number | none | The most it takes. |
| `step` | number | `0` | The grid of a drag and what an arrow moves by. |
| `decimals` | integer | `-1` | Digits after the point; -1: 3, or more for a finer step or range. |
| `unit` | string | none | Written after the number: "px", "s". |
| `linkable` | bool | `false` | A button that keeps the proportion between them. |
| `linked` | bool | `false` | That button is on. |

### `tabs`

A row of tabs; choosing tells "choose" with the id, closing with {"close": id}, moving with {"move": id, "to": index}, a double press with {"doubleClick": id}, a menu or a drag out with {"menu" or "dragOut": id, "source": the tab's node}.

| Property | Type | Default | What it is |
|---|---|---|---|
| `tabs` | tabs | none | The tabs: an id each, or {"id", "name", "icon", "tooltip", "closable", "unsaved"}. |
| `value` | string | none | The id of the chosen one; the first when not given. |
| `reorderable` | bool | `false` | A drag or Shift and the arrows move them. |
| `detachable` | bool | `false` | A tab dragged out of the row is told with "dragOut". |
| `menu` | bool | `false` | A right click, Shift+F10 or the menu key on a tab is told with "menu". |

### `progress`

How far along something is.

| Property | Type | Default | What it is |
|---|---|---|---|
| `value` | number | `0` | The part done, 0 to 1. |
| `showPercent` | bool | `true` | The percentage after the bar. |

### `busy`

Under way with no end in sight: an arc that turns while it can be seen.

| Property | Type | Default | What it is |
|---|---|---|---|
| `showName` | bool | `false` | Its name beside it. |

### `badge`

A short word or a count in a pill.

| Property | Type | Default | What it is |
|---|---|---|---|
| `text` | text | none | A few words or a count; the name if not given. |
| `tone` | enum: `neutral`, `success`, `warning`, `error` | `"neutral"` | What it is about: each but neutral has its icon. |
| `icon` | icon | none | In place of the tone's. |

### `emptyState`

Where there is nothing to show yet; the button tells "choose" with "action".

| Property | Type | Default | What it is |
|---|---|---|---|
| `hint` | text | none | What to do about it. |
| `icon` | icon | none | Above its name. |
| `action` | text | none | The button; none when not given. |
| `actionIcon` | icon | none | Of the button. |

### `toast`

A message that leaves by itself; it tells "choose" with "action" or "dismiss". In a toasts.

| Property | Type | Default | What it is |
|---|---|---|---|
| `text` | text | none | What happened; the name if not given. |
| `tone` | enum: `neutral`, `success`, `warning`, `error` | `"neutral"` | What it is about: each but neutral has its icon. |
| `action` | text | none | A button such as Undo. |
| `seconds` | number | `6` | How long it stays; 0: until it is closed. |
| `count` | number | `1` | How many times in a row it was said; over 1 shows it. |

### `toasts`

The stack of toasts at the bottom right of the window, the newest first: three show and the rest fold into one line that tells "choose" with "more".

| Property | Type | Default | What it is |
|---|---|---|---|

### `picture`

The place of a picture; a tree from data has no texture to give it.

| Property | Type | Default | What it is |
|---|---|---|---|

### `formRow`

The "name" of a form row and its control (the children).

| Property | Type | Default | What it is |
|---|---|---|---|
| `changed` | bool | `false` | The value is not the one it had: a mark. |
| `resettable` | bool | `false` | It has a value to go back to: a Reset button. |

### `section`

A part that folds under its "name".

| Property | Type | Default | What it is |
|---|---|---|---|
| `open` | bool | `true` | Open until the user closes it. |

### `scrollArea`

Content that may be longer than its room.

| Property | Type | Default | What it is |
|---|---|---|---|
| `focusable` | bool | `false` | The keyboard can be on it and scroll it. |
| `axis` | enum: `y`, `x`, `both` | `"y"` | The direction the content may be longer in. |

### `splitter`

Two panes (the first child, the others) with a handle that resizes them.

| Property | Type | Default | What it is |
|---|---|---|---|
| `direction` | enum: `row`, `column` | `"row"` | row: the two panes side by side. |
| `size` | number | `240` | Of the first pane, until the user drags. |
| `min` | number | `80` | The smallest first pane. |
| `minOther` | number | `80` | The smallest second pane. |
| `max` | number | none | The largest first pane. |

### `list`

A list of rows of text, called by its "name".

| Property | Type | Default | What it is |
|---|---|---|---|
| `items` | rows | none | The rows, 5,000 at most: ids, or {"id", "name", "icon"}. |
| `value` | string | none | The id of the selected row. |
| `count` | integer | none | How many rows there are when "items" holds only some: a row's id is then its number, from 0, and the event "range" asks for the rows that are needed. |
| `first` | integer | `0` | With "count": the number of the first row of items. |
| `multiple` | bool | `false` | Shift and Cmd/Ctrl select more than one. |
| `placeholder` | text | none | Shown while there are no rows. |

### `menuButton`

A button that opens a menu; choosing tells "choose" with the ids from the top one, "file/export".

| Property | Type | Default | What it is |
|---|---|---|---|
| `items` | menuItems | none | What the menu holds: items with an id and a label, "-" for a line, "items" for a submenu. |
| `icon` | icon | none | An icon before the name. |

### `dropDown`

A box with the chosen option that opens the list of them; from 10 options on the list is searched in.

| Property | Type | Default | What it is |
|---|---|---|---|
| `choices` | options | none | The options, 5,000 at most: an id, or an id with a name, a group, an icon, a tooltip or a reason it is off. |
| `value` | string | `""` | The id of the chosen one. |
| `mixed` | bool | `false` | The things edited have different values. |
| `allowNone` | bool | `false` | "None" is one of the choices. |

### `textArea`

A field of several lines, called by its "name".

| Property | Type | Default | What it is |
|---|---|---|---|
| `value` | string | none | What it holds. |
| `placeholder` | text | none | Shown while it is empty. |
| `readOnly` | bool | `false` | It can be selected and copied, not changed. |
| `submitOnEnter` | bool | `false` | Enter submits, Shift+Enter is a new line and Escape with nothing to undo leaves the field; off, Mod+Enter submits. |
| `maxLength` | integer | `0` | The most characters; 0 is 65536. |
| `rows` | integer | `3` | The least height, in rows. |
| `maxRows` | integer | `8` | It grows up to so many rows; 0 takes its layout's height. |
