# The tools' own interface: panels

`tools/toolui` (`fa_toolui`, namespace `fa::toolui`) is the interface of the developer tools. A window is a **tree of
nodes** that the code, or a piece of data, describes; the toolkit lays it out in whole pixels, routes the pointer and
the keyboard to it, keeps what has to last and says what is on screen.

The host of a window gives the toolkit plain values (events, the time in seconds, a wake-up callback) and does what it answers: the toolkit
opens no window and reads no clock.

## Pages

- [Widgets](TOOLUI_WIDGETS.md): the simple widgets, what each one reports, and how to write one.
- [What opens over the window](TOOLUI_OVERLAYS.md): menus, drop-downs, tooltips and dialogs.
- [Docked panels](TOOLUI_DOCK.md): tabs, splitters, dragging a panel elsewhere and the layout file.
- [Colours, gradients and plots](TOOLUI_PICKERS.md): the colour picker, the gradient editor and the plots.
- [Windows of the system](TOOLUI_WINDOWS.md): panels in a window of their own, what a host does for it and its limits.
- [Drawing, theme and icons](TOOLUI_DRAWING.md): the shapes, texts and icons a node is painted with, and the theme.
- [Texts of several lines](TOOLUI_TEXT.md): the code editor and the text area, their editing core and their limits.
- [Canvas, node graph, timeline and curve editor](TOOLUI_CANVAS.md): the surfaces that pan and zoom, and what is built on them.
- [Baseline numbers of the editor's window](TOOLUI_BASELINE.md): what the window costs (start, idle processor time,
  memory, size), how it is measured, and the numbers before and after draw on demand.

## Why it is not `engine/ui`

`engine/ui` is the interface of a **game**: its widgets are components of entities in a scene, saved in scene files and
driven by game scripts. A tool's panel is another thing: thousands of rows that live for one frame, desktop widgets a
game never needs, and no scene behind them. Building it on `engine/ui` would put a World under every panel and the
tools' code into every game. What the two share is below them: text shaping and the glyph atlas, `render::UiPainter`,
text editing, the clipboard and the input method.

## Writing a panel

A `Ui` belongs to one window and is used from one thread. Every time the window is rebuilt, the code describes all of
it between `begin()` and `end()`:

```cpp
Strings strings;                       // one for the whole tool
Ui ui("models", strings);              // "models" is the root's id

ui.begin({width, height, dpiScale}, Theme::graphite());
Layout bar;
bar.gap = Space::X8;
bar.padding(Space::X12);
ui.row("bar", bar);
ui.text("title", "models.title"_k);
ui.spacer("push");
ui.text("count", Text("models.count"_k, {{"count", count}}));
ui.close();
ui.scroll("list", [] { Layout l; l.grow = 1; return l; }());
for (const Model& m : models) ui.text(m.uid, literal_text(m.name));
ui.close();
ui.end();                              // lays out; ui.nodes() is the result
```

`open(key, desc)` / `close()` make a node with children and `leaf(key, desc)` one without; `column`, `row`, `scroll`,
`overlay`, `text` and `spacer` are shorthands. A `NodeDesc` says the kind, the role, the name, the value, the text and
how it looks, whether it is enabled (and why not), shown and selected, and its layout.

### Ids

A node's id is its parent's id, `/` and the **key** the caller gives, unique among the siblings (`/` and `%` in a key
are written `%2F` and `%25`). Ids never depend on the language. Give a row of a list the id of what it shows, not its
position, so what is kept for it follows it.

Two siblings with one key are an error: the second is replaced by an error node that names both, what it holds is
dropped, and the first is untouched.

### State that lasts

The tree is rebuilt, so what has to last is kept by id:

- `ui.state<T>(id)` is a value of type `T`, made with `T{}` the first time. Different types of one id are different
  values.
- An id that is not declared (nor asked for) in 8 builds is forgotten (`set_forget_after`), unless `keep(id)` says to
  keep it. It holds at most 10,000 ids (`kMaxKept`): past that the ones longest ago declared or asked for are
  forgotten, never one of the last build.
- `ui.state_while_declared<T>(id)` is dropped by the first build that does not declare the id.
- `set_scroll(id, offset)` / `scroll_offset(id)` are a scroll area's offset in logical units; `end()` keeps it inside
  the content.
- The focused, hovered and pressed nodes are kept by id too. The input handling sets them; `set_focus` moves the
  keyboard from code (a menu that opens takes it).

### What a node says after `end()`

`id`, `kind`, `role`, `name`, `text`, `value`; `enabled` (itself and every ancestor) and `reason`; `shown`, `focused`,
`hot`, `pressed`, `selected`; `rect` and `clip` in pixels of the framebuffer (what can be seen of it is their
intersection, `visible()`); `layer` (0 for the content, higher for overlays) and `order` (a higher one is drawn above;
`paint_order()` lists the visible nodes, lowest first); `contentSize` and `scroll` of a scroll area; `textLayout`, its
text at the width it got; and the links to parent, first child and next sibling.

### Errors

A wrong tree never asserts. Each problem is in `ui.errors()` as `{window, path, pointer, message, hint}` and is shown
where it happened, as a node with role `alert`; `ui.error(key, message, hint)` puts one there by hand. What is found
with no place for a node is only listed: an anchor without a place, `close()` calls that do not match. At most the
first 100 are listed, and `error_count()` counts them all.

| Limit | Value |
|-------|-------|
| depth below the window (`kMaxDepth`) | 64 |
| nodes of a build (`kMaxNodes`) | 20,000 |
| bytes of names, texts, values and reasons of a build (`kMaxTextBytes`) | 1 MiB |
| bytes of a key / of an id | 128 / 1024 |
| ids with kept state | 100,000 |
| of them, held by `keep` | 10,000 |

Past the node or text limit, one error says so and the rest is dropped.

## Layout

Rows and columns, scroll areas and overlays; the one free position is a node placed over a canvas
([TOOLUI_CANVAS.md](TOOLUI_CANVAS.md), "Placed nodes"). A `Layout` holds:

- `width`, `height`, `minWidth`, `minHeight`, `maxWidth`, `maxHeight` in **logical units** (`kAuto`: not set). A
  minimum wins over a maximum.
- `grow` (default 0) shares the free space along the parent's row or column; `shrink` (default 1) shares the missing
  space, weighted by size.
- `gap`, `paddingX`, `paddingY` as steps of the theme's spacing (`Space`); `direction`, `align` (across, default
  stretch), `alignSelf`, `justify` (along), `wrap`, `scroll`.

The rules that matter:

- **A size you ask for is kept.** What gives way when there is not room is what takes its size from its content: a text
  is cut with an ellipsis (down to about two characters; a wrapping one to about four), a scroll area shrinks to
  nothing along its axis, however deep in rows and columns it is. Give `minWidth` / `minHeight` to let a sized node
  shrink, down to that; a `width` with a `minWidth` also shrinks to a column narrower than it. What still does not fit
  is clipped.
- The result is whole pixels of the device. Space is shared with cumulative rounding, so neighbours touch exactly at
  1.25x and 1.5x.
- A node that is not `shown` takes no room.
- A wrapping column is as wide as all its columns when its own `height` or `maxHeight` says where it breaks; without
  one it is measured as a single column. In a row it does not give way: give it a `minWidth` for that.
- A text is one line, cut with an ellipsis (`TextLook::elide`); with `TextLook::wrap` it takes several and the node
  grows down. Translations are longer than the English: let one thing in each row give way.

### Scroll areas

`scroll` set to `Y`, `X` or `Both`: the content may be longer than the area, which clips it. A column of fixed rows in a
scroll area declares every row; a list that only declares the rows on screen comes with the list widgets. An area with
`ownScroll` is moved only by code: it has no bar and the wheel goes past it (the views of many rows).

### Overlays

`ui.overlay(key, {anchor, rect, side, align, offset, matchWidth}, layout)` is drawn above everything, outside the flow.
It stands `below`, `above`, `right` or `left` of its anchor (a node's id, a rectangle in pixels, else the parent), or in
its `center`; it flips to the other side when there is more room there, slides to stay in the window, and a scroll area
in it, however deep, shrinks to the room (an overlay with a `height` of its own keeps it: use `maxHeight`). An anchor id
must have a place already: a node of the content or of an overlay declared before. Otherwise the overlay is hidden and
said in `errors()`.

## Texts

A widget takes a `Text`, and **a bare string does not compile**:

- `"file.open"_k`: a key of the string tables. `Text("x"_k, {{"name", n}, {"count", 2}})` fills `{name}` and picks the
  plural form (`fa::I18n`'s format).
- `literal_text(s)`: data (a name, a number, a path), shown as it is.
- `Text::kept(s)`: the same for data a host keeps while it does not change: its copies share the string, so handing it
  to a widget at every build asks the heap for nothing.
- `Text::localized({{"en", ...}, {"es", ...}})`: what a project's own window gives.

The toolkit's tables are `tools/toolui/strings/en.json` and `es.json`, embedded in the library; `Strings::add` and
`add_file` put a tool's own beside them (a key that exists is an error). `set_language` switches at run time between the
languages there are and `pseudo`, which shows the English texts half as long again inside `[ ]`: a layout that breaks
with it will break with a long translation. A key that no table has shows as `?key?` in a debug build (as the key in a
release one) and is in `unknown_keys()`. `generation()` changes with the language, so a window knows it has to be rebuilt.

### The editor's texts

They are in `tools/editor/strings/<language>/<area>.json`, one file per area of the editor, keys sorted
(`editor.<area>.<group>.<name>`), and are embedded in the program (`add_editor_strings`). Only English and the language
in use are parsed.

- **Add a text**: put it in `strings/en/<area>.json` and write `"editor.area.group.name"_k` where it is shown. Arguments
  are `{name}`; a text with a number takes `count` and has one form per plural category (`{"one": ..., "other": ...}`).
  Until it is translated, add its key to `strings/es/_missing.txt`.
- **Add a language**: a folder `strings/<tag>/` with the same files and nesting, its own name in `$name` of one of them,
  and a `_missing.txt` with what it does not translate yet. `language_offered` (editor_strings.cpp) names it once it is
  whole: until then Interface settings does not list it and a system set to it starts in English.
- **Models and jobs** return a `Text` (key and arguments), not a sentence; `Editor::english` gives the English one for
  what an agent reads or a file keeps.

`tools/editor/tests/language_tests.cpp` fails when a key of the sources has no English or an English key is not used,
when a translation misses a key that `_missing.txt` does not list (or lists one it has), when a translation's arguments
or plural forms differ from the English, and when `literal_text`, `Text::literal` or `Text::kept` is given words.

## A tree from data

`build_from_data(ui, tree)` declares the same nodes from JSON; the registry and the layout cannot tell them apart.

A tree that is kept from one build to the next is given with a revision, `build_from_data(ui, tree, kinds, revision)`:
a number that is another one whenever the content of the tree is. Its long lists (the options of a choice, the items of
a menu) are then checked and read once, and not looked into until the number changes, so a build does not cost more for
a longer list. Without one (0, the default, for a tree made on the spot) they are checked and compared at every build. A
kind of one's own with a long list asks `DataNode::changed` before it reads it.

```json
{"kind": "column", "id": "panel", "name": "Models", "props": {"gap": 8, "padding": 12}, "children": [
  {"kind": "text", "id": "title", "props": {"text": {"en": "Models", "es": "Modelos"}, "font": "title"}},
  {"kind": "scroll", "id": "list", "props": {"grow": 1}, "children": []}
]}
```

A node has only `kind`, `id`, `name`, `props` and `children`. A text is a string or `{"en": ..., "es": ...}` (`en`
required). The core kinds are `row`, `column`, `scroll`, `overlay`, `text` and `spacer`; the widgets add theirs
([TOOLUI_WIDGETS.md](TOOLUI_WIDGETS.md)). Each kind has one table of its
properties (name, type, limits, default, doc) in `KindTable`, which is what validates a tree, suggests the name that was
meant and, through `describe()`, gives typings and docs their source. A tool adds its own kinds with `KindTable::add`.

| Properties | |
|------------|---|
| every kind | `width`, `height`, `minWidth`, `minHeight`, `maxWidth`, `maxHeight`, `grow`, `shrink`, `alignSelf`, `enabled`, `reason`, `tooltip`, `shown`, `selected`, `target` |
| `row`, `column`, `scroll`, `overlay` | `gap`, `padding`, `paddingX`, `paddingY` (0, 2, 4, 6, 8, 12, 16, 24), `align`, `justify`, `wrap` |
| `scroll` | `axis` (`y`, `x`, `both`), `direction` (`column`, `row`) |
| `overlay` | `anchor`, `side`, `anchorAlign`, `offset`, `matchWidth`, `direction` |
| `text` | `text`, `font` (`small`, `body`, `strong`, `title`, `display`), `bold`, `tabular`, `wrap`, `elide` (`end`, `middle`, `none`), `maxLines`, `textAlign` |
| `spacer` | `grow` is 1 unless given |

A wrong node (unknown kind or property, wrong type, value out of range) is **one error node in its place**, with the
JSON pointer of what is wrong (`/children/2/props/gap`); its siblings are built as usual. What happens to such a
node also comes out as data (see "Events").

## Input

The host feeds events (`InputEvent::move`, `down`, `up`, `wheel`, `key_down`, `typed`, ...) with `feed()`, between
builds; they are routed on the nodes of the last build. What a node does with them is `NodeDesc::input` (an
`Interaction`): a node with nothing set lets them through to what it is inside of. While declaring the next build the
code reads what happened:

```cpp
NodeDesc desc;
desc.role = Role::Button;
desc.name = "file.save"_k;
desc.input.click = desc.input.focus = true;
desc.input.shortcut = parse_shortcut("Mod+S").value();
const NodeIndex save = ui.leaf("save", desc);
if (ui.response(save).clicked()) document.save();
```

`response()` says `hovered`, `pressed`, `focused` now, and since the last build: `clicks`, `doubleClicked`, `context`,
`middle`, `dismissed`, the drag, the wheel, the keys and texts, and a value given by the registry. `child_id(key)` gives
the id before the node is declared. After an action the window is built once more, so what it changed shows.

### Pointer, wheel and touch

- Only the top-most node under the pointer is hovered. A `passThrough` node (a tooltip) does not count, nor does a
  `hollow` one (the margin around the toasts), whose content still does.
- A press holds the node until the release: it is clicked when released over it. The keyboard follows the press to the
  nearest focusable node; a press on nothing focusable drops it, one on a node that is off leaves it.
- A press that takes the keyboard from a text field lets the field tell what was typed first: when its release comes
  before the next build, the click is told one build later. What it does may then take the field away.
- `used` belongs to the press: its moves and its release answer what the press answered, wherever the pointer goes and
  whatever is closed meanwhile. A gesture that began on nothing is all the host's; one the interface took never is.
- A second press within 0.5 s and 4 units of a click on the same node is a double click.
- A `drag` node drags once the pointer is 4 units from the press; it is not clicked then. Escape, a lost pointer or a
  window that loses the keyboard cancel the drag (`dragCancelled`). With `dragUp` the drag that starts on a node is
  that of the nearest node above it with `drag` (a row's is its list's, which stays when the row scrolls out).
  `Response::modifiers` says which were held at the click. Dragging data to another part of the window is in
  [TOOLUI_WIDGETS.md](TOOLUI_WIDGETS.md), "Drag and drop".
- The context menu is asked for by the secondary button, Ctrl+click on a Mac, the menu key, Shift+F10 and a finger held
  still for half a second (`InputSettings::longPressSeconds`); its release then presses nothing.
- A node with `Interaction::secondary` takes the secondary button (and Ctrl+click on a Mac) as a button of its own
  instead: it gets the press (`FieldInput::secondary`) and the drag (`Response::secondaryDrag`), and asks for no
  context menu then. A paint surface uses it for the second colour.
- The wheel goes to the nearest `wheel` node, else to the scroll areas from the inner one out: what one cannot take goes
  to the next, up to an overlay. A `wheel` node takes only its `wheelAxes`, and nothing further up or down once it says
  `wheelAtStart` or `wheelAtEnd` (one that says `wheelZooms` still keeps a wheel held with Ctrl or Cmd). Shift turns it
  sideways. `precise` distances (a trackpad) keep their fractions.
- A finger is a pointer: dragging a scroll area that has more to show moves it (unless the node drags), and there is no
  hover once it lifts.

A node with `dismiss` set gets `dismissed` and the code stops declaring it: `Escape` closes on Escape only, `Outside`
also on a press outside (which still does what it would), `Swallow` uses that press up (a menu).

### The keyboard

A node is focusable with `focus`, `text` or `foreign`; `click` alone is not. Tab and Shift+Tab follow the order of the
tree, over what is shown and on, and scroll it into view. A node with a `group` is one stop: the arrows, Home and End
move inside it (a text field keeps Left, Right, Home and End), and Tab comes back to where it was. A node that is
turned off keeps the keyboard if it had it; a widget that is off gets no keys and no text.

A `modal` node keeps the pointer and the keyboard in: it takes the focus when it appears, and when it goes the focus
returns. It takes it on the node the build marked with `set_initial_focus(id)`, or the first inside that node that can
have it; without a mark, on the first of the dialog. When that first one is of a group that is entered at its selection
(`groupAtSelected`: radios, segments, tabs, list items), on the selected one. So a box that is checked never takes the
keyboard from the field before it. The same happens when the focused node is no longer declared. `focus_visible()`
and `Node::focusVisible` are true when the keyboard put it there: that is when the ring is drawn. Under a modal with nothing
focusable the focused node behind it stays where it is, for later, and gets nothing: no keys, no text, no caret, and it
does not own the keyboard. `set_focus` to a node behind a modal moves nothing: asked during a build it is where the
keyboard goes back to when the modal closes, and otherwise it is ignored, as is one to a node that the build does not
declare. Under a modal every key counts as used (`InputResult::used`), so a host runs no shortcut of its own behind it.

A key is taken, in this order, by: an input method that is composing (but for Tab, which leaves the field); a foreign
owner (below); Tab (a `tabs` node keeps it); Escape (cancels a drag, else goes to the focused node if it has an edit
open, else closes the top-most `dismiss` node, once per press: held down it closes no more, else goes to a `confirms`
node, else to the focused node); Enter for a `confirms` node; the menu key; Enter or Space on a focused
`click` node (held down they press once); an `arrows` node; the arrows of a group; a text node; the shortcuts; the
focused node.

A `confirms` node (`Interaction::confirms`, a canvas with a gesture open) gets Escape and Enter while the pointer is over
it or the focus is inside its `shortcutScope` (with no focus anywhere, while the pointer's last press was inside it), so
the buttons of its panel need not give the keyboard back first. Not
while a text is being typed, not from a list or a menu of that panel, and Enter not from a control the focus was walked
to with the keyboard: it presses that control.

A shortcut is data (`Interaction::shortcut`, `parse_shortcut("Mod+Shift+Z")`, `shortcut_label` for the menu): `Mod` is
Cmd on a Mac and Ctrl elsewhere (`InputSettings::mac`). It presses its node. Inside a `shortcutScope` node it works only
while the focus is inside; the deepest scope wins. A text field keeps every key except F1 to F12, Ctrl+Tab and the
chords with `Mod` that do not edit: A, C, V, X, Y, Z, the arrows, Home, End, the page keys, Backspace, Insert and Delete stay with
it, as does every chord with Alt. A text node with nothing to undo or redo (`passUndo`, `passRedo`) gives those chords
to the shortcuts, and `used` is false when none takes them.

### Text and the input method

Typed text (`typed`) goes to the focused node, in order with its keys (`Response::input`). `composition` gives the
pre-edit string, its caret and selection in code points; `composition()` returns it for the field to draw, and while
there is one the keys are the input method's. `commit` types the result.

Leaving a field confirms what was being composed in it, as a native field does: a click (also one inside the field), Tab,
`set_focus` or a modal that takes the keyboard or covers the field delivers the pre-edit string to it as a
`FieldInput::Commit`, and `cancels` grows so that the platform forgets its composition. The composition is dropped, and
nothing typed, when the input method ends it itself (Escape), the window loses the keyboard, or the field is no longer
declared or is turned off.

The host tells the platform what `text_input()` says: whether a text node has the keyboard, where its caret is (the
widget says it with `set_caret_rect`, pixels of the framebuffer), `cancels`, which grows when the platform's
composition has to be cancelled, and `secret`: the node holds a password, and the host leaves the input method off. In
the editor this is `TextInputBridge` (`tools/editor/src/text_input_bridge.h`): it is the input method's tool client
(`fa/platform/ime.h`) and is pumped before and after each event and each build.

### Other owners

A `foreign` node is a rectangle another owner draws (the game view). `feed()` answers
`{used, host, owner, left}`: `host` with `owner` says the event is for it, `left` that the pointer has just left one.
A foreign node that is off gets no pointer and no key (only the
release of a key). There is one keyboard owner, `keyboard_owner()`: the focused foreign node, else the interface. While a foreign owner has
the keyboard only the shortcuts with `Mod` stay (not the editing ones when the owner has `text`). `used` false means the
host may act on the event too: a press on the empty window, or a key that nothing claimed (the focused node still sees
it).

A popup or a menu (an overlay with `dismiss`) open over the foreign owner closes first: `Escape` closes the top-most one
and the host does not get that key, its repeats or its release. With none open `Escape` is the owner's.

### Windows beside sokol_app

`sokol_app` makes one window and runs the loop. More windows ([TOOLUI_WINDOWS.md](TOOLUI_WINDOWS.md)) are made by
`engine/platform` beside it (`external/` is not edited), so what it does with the system's messages decides how:

- **macOS.** It runs `[NSApp run]`, so AppKit delivers the events of every `NSWindow` to its own views: another window
  works as in any program. Its application delegate ends the program when the last window closes and its window
  delegate turns a close of its own window into the quit request, so the others are closed when that one closes. A local
  monitor hands a key released with Command to the key window, whichever it is. It makes no menu bar, so there is no
  system shortcut to quit or hide.
- **Windows.** Its loop takes the messages of the whole thread (`PeekMessageW` with no window) and dispatches them, so a
  window of another class made on that thread gets its own procedure called. That class must not be `SOKOLAPP`, and its
  procedure must not post a quit message. Its procedure captures the pointer while a button is held; ours does the
  same. The modal loop of a move or resize keeps frames coming only for its own window (a timer on it).
- **X11.** Its loop takes every event of its display with `XNextEvent` and reads it by type, without asking which window
  it is for: a second window on the same display would be taken for the first, and its close button would quit. Tool
  windows there need a connection of their own to the X server; there are none yet.

## Draw on demand

An idle window is not built or drawn. Each turn of its loop the host calls `next_frame(now, size)`, which answers
`FrameNeed{build, draw, work, animate, wakeIn}`: what to do now, and in how many seconds to ask again if nothing happens
(below 0: only an event or a wake). A build is needed after an event that changed something, a new size, scale or
language, `invalidate()`, the time set with `wake_in(seconds)`, or while an animation runs. `invalidate()` may be called
from any thread and calls the callback of `set_wake`; a new theme needs it too. A caret blinks without a build (draw
only, every 0.53 s, and it stays on after 10 s with no input), a `live` node (a running game view) draws every frame,
and a node that `spins` (a busy arc) is drawn 30 times a second while some of it can be seen.

A loop that paces its frames with `fa::FrameRequest` maps `work` to `work` (something changed: a frame now, also while the
window is hidden), `animate` to `animate` (an animation or a live view alone, which a hidden window slows down) and
`wakeIn` to `wakeIn` (the caret too). `build` and `draw` say what to do in the frame that then runs.

`animate(id, target, seconds)` moves a value to its target, at most one second; with `InputSettings::reduceMotion` it is
there at once. Time comes only from `next_frame` and the events.

## Edits and Undo

Undo is the host's. A widget reports the steps of an edit so that a drag, or the typing in a field, is one step of it:
`edit_begin(id, before)`, `edit_change(id, value)`, then `edit_commit(id, value)` or `edit_cancel(id)`; `edit_set` is
one whole step (a checkbox). The host reads them with `take_edits()` as `{id, phase, value}`; a cancel carries the value
of before. A change replaces the one not yet read, and an edit whose node is no longer declared is committed: that commit
is only in the queue. An edit of a `secret` node (`NodeDesc::secret`, a password) has its value for the host and is marked
`secret`: it is never written out.

**Whose edit it is.** A host that shows one object after another in the same widgets (an inspector) says which before it
declares them: `edit_target("<entity>")`, up to the `close()` of the open container, or the `target` property of a node of
a tree from data. An edit keeps the target it began with (`Edit::target`, `UiEvent::target`). A widget that is declared
with another target than before cancels what was being done in it, with the old target and the value of before, and drops
what was typed or clicked since the last build: a drag, a typed value, an open picker, a rename, a gesture of a graph or
of a curve editor (`CanvasMove`, `GraphMove` and `CurveEdit` carry `target` too). A widget of your own asks
`edit_retarget(id)` before it reads its response.

### Events

For the nodes of a tree from data, `take_events()` gives `{id, event, value}` in the order it happened: `press`,
`doubleClick`, `middle`, `context`, `dismiss`, `set` (with the value), `submit` (Enter in a field, with what it holds) and
the steps of an edit (`begin`, `change`, `commit`, `cancel`, with theirs). `events_json` writes them, with
`"secret": true` in the place of a password's value. A queue nobody reads keeps the last 4,096.

## The registry

`registry_json(ui)` lists the nodes that have a role, in the order they were declared:

```json
{"id": "models/bar/add", "role": "button", "name": "Add", "rect": [8, 8, 64, 24],
 "enabled": false, "reason": "No project is open.", "shown": true, "focused": false}
```

`value` appears when the node holds one (decimals rounded to four), `reason` when it is off; `shown` means that
something of it can be seen. `registry_find(ui, id)` and `registry_find(ui, role, name)` look one up. Ids are the same
in every language; names are not.

`actions` lists what can be done to a node that is shown and on: `press`, `menu`, `type`, `set`. They are done with
`registry_press(ui, id, button, times)`, `registry_type(ui, id, text)` and `registry_set(ui, id, value)`, which feed the
events a person would cause; `registry_scroll_to(ui, id)` scrolls a node into view, and says what cuts it off when no
scrolling would show it. None of them, scrolling included, reaches behind an open dialog. Build the window again after
each.
What a person cannot do is refused with what is in the way: the node is off (with its reason), hidden, out of sight,
covered, behind a dialog, or a press there would only close an open menu.

## The editor's frame

The editor (`tools/editor/src/shell.h`) draws one `UiFrame` per frame, all of it the toolkit's: the menu bar (the
system's on macOS), the toolbar, the dock, the status line, the panels, the dialogs and the notices. The dock gives each
panel a rectangle, and the panel declares its body there (`Shell::set_panel_body`); the scene's is a `foreign` node,
whose input the editor reads itself (below).

- **Registry.** `shell_panels()` has a panel per `show*` flag of the editor. `Shell::sync` makes flags and layout agree,
  so code that sets a flag still opens or closes a panel. What a panel leaves behind when closed is in
  `Editor::panel_closed`. The layout file is the dock's ([TOOLUI_DOCK.md](TOOLUI_DOCK.md), "The layout file").
- **Input** (`frame_router.h`, tested without a window). A press stays where it started until it is let go, and a
  key's repeats and release go where its press went. Over the scene every key is the editor's but the interface's
  chords. Plain F6 is always the editor's Play and Pause, so the dock's "next group" is left to Shift+F6.
- **The keyboard stays put under the mouse** (`InputSettings::pressTakesKeyboard` off). A press on a toolbar button or a
  dock tab leaves the keys where they were, so Space or Delete after a click reach the panel or the game, not the button.
  A text field takes them, a tab clicked gives them to its panel, Tab moves them to any control, and Play moves them to
  the scene. In a panel that keeps the keyboard (`Interaction::keepsKeyboard` on its root node: the ones whose work is a
  canvas, such as Image, Vector, Sound, Music and Animation) a press anywhere gives the keys to its canvas, so Delete
  after a click on a key, a note or a button of the panel is the canvas's. A table edited in place takes its place with
  `TableProps::panelKeys`.
- **The scene's picture** (`frame_policy.h`, `ScenePicture`). In edit mode a frame draws the scene again only when
  something that shows in it can have changed; otherwise the renderer's target keeps its picture
  (`Engine::keep_picture`). A write that does not raise `World::revision()` (a pose, a preview taken back, a renderer
  switch, a reloaded asset) calls `ScenePicture::touch()` unless an input, a command or a job makes it.
- **Work the renderer spreads over frames.** After a draw the editor asks `Renderer::still_work()`
  (`fa/render/still_work.h`) how many more frames a still scene needs, draws that many, then none. What each technique
  asks for, with its default settings: temporal antialiasing 47 frames (until an old picture weighs 1/128); temporal
  upscaling at least 64; realtime reflection probes twice round the six faces of every probe waiting, at the budget of
  faces a frame (one probe at 2 faces: 7); realtime GI 48 captures of each probe (hysteresis 0.9), `probesPerFrame` at
  a time; 2D GI with a bounce, its history; the denoiser of the ray traced effects 153; the path tracer the samples
  missing up to `maxSamples`, or up to 1024 when it sets no end; screen persistence and LCD ghosting until the light
  has faded (persistence 0.5: 8); a custom post effect that reads its last frame 120. Auto exposure adapts only while
  time passes, and none passes in the edit view, so it asks for nothing there. No count passes 7200 frames. Textures
  load and shaders compile where they are first needed, so neither leaves frames owed.
- **The pointer's shape.** `Ui::cursor()` says what it should be over the toolkit's own things (the arrows of a
  splitter or of a column's edge, the bar of a text field, the hand of a link, forbidden over what refuses a drop), and
  nothing over a rectangle the host draws: over the scene the shape is the one the tool there asks for.
- **Unchanged frames.** What the toolbar, the status line and the play bar say is kept (`bar_text.h`) and made again
  when it changes, the switches of the layout file are compared as plain values, and `Shell` makes its ids once: a test
  counts that this asks the heap for nothing. The toolkit's own widgets still allocate at every build (their ids, the
  lookup of a key's text, the values they publish).
- **Other windows of the system.** The editor opens none: the dock lives in the main window. `Shell` is the dock's
  only host, so that is where a panel in a window of its own would be attached.
- **Dragging onto the scene.** The scene's node is a drop target of the toolkit's (`Editor::declare_scene_room`): a
  file of the Files panel dragged onto it goes to `Editor::viewport_drop`.

### What is drawn over the scene

- **The picture and what is on it** are the canvas of the scene's node (`SceneOverlay`, `scene_overlay.h`), painted by
  the toolkit. Outlines, gizmos, handles, brushes and labels are recorded in points of the scene's picture: lines,
  polylines, circles, filled shapes, text, pictures and a clip. Handles have the same size at every display scale.
- **The outlines of the world** (colliders and soft bodies, `SceneWorldLayer`) are kept between frames: the shapes are
  read again only when the world changed, and put on the screen again only when they or the camera did; a gizmo drag
  reads what it moves. At most 30,000 lines are drawn (a circle counts as 16): shapes in sight beyond that are left out,
  and the scene says so in a note.
- **Input** (`SceneInput`, `scene_input.h`): picking, the selection rectangle, gizmos, brushes and the free camera read
  the toolkit's events that reach the panels' side. A press and release within one frame are two frames to them.
  Escape, the window losing the keyboard, a dialog opening and Play starting give a drag up, leaving the scene as
  before it; a brush stroke on the terrain, foliage, tilemap or world map that Play interrupts ends there and is kept,
  as one undo step.
- **The hint and the menu** (`scene_hints.cpp`) are the toolkit's. The hint follows the pointer after it has rested.
  A right click without a drag, Shift+F10 or the menu key open the menu of the surface there ("Play from here").

## Panels and windows, and where each goes

Every panel of the dock and every window outside it: what draws it today and the place it has in the interface the
editor is moving to, of a few places and nothing loose. `fa_test_editor` makes this table from `shell_panels()`, the
sources and its own list of places (`tools/editor/tests/panel_table_tests.cpp`), and fails when it says otherwise: a
panel that is ported, comes or goes changes both.

| Panel or window | Drawn today as | Its place |
|---|---|---|
| Scene | toolkit panel | always at hand |
| Hierarchy | toolkit panel | always at hand |
| Inspector | toolkit panel | always at hand |
| Console | toolkit panel | always at hand |
| Project | toolkit panel | always at hand |
| AI Assistant | toolkit panel | always at hand |
| Help | toolkit panel | Help |
| Performance | toolkit panel | try and publish |
| Animation | toolkit panel | opens with its file or the selection |
| Image | toolkit panel | opens with its file or the selection |
| Vector | toolkit panel | opens with its file or the selection |
| Sound | toolkit panel | opens with its file or the selection |
| Music | toolkit panel | opens with its file or the selection |
| Model | toolkit panel | opens with its file or the selection |
| Particles | toolkit panel | opens with its file or the selection |
| Graph | toolkit panel | opens with its file or the selection |
| Settings | toolkit panel | Settings |
| Timeline | toolkit panel | opens with its file or the selection |
| Dialogue | toolkit panel | opens with its file or the selection |
| Table | toolkit panel | opens with its file or the selection |
| Voxel | toolkit panel | opens with its file or the selection |
| Blockout | toolkit panel | opens with its file or the selection |
| Reports | toolkit panel | try and publish |
| Export | toolkit panel | try and publish |
| Devices | toolkit panel | try and publish |
| Graphics | toolkit page | Settings |
| Interface settings | toolkit page | Settings |
| Platform settings | toolkit pages | Settings |
| AI Settings | toolkit pages | Settings |
| Memory | toolkit page | Settings |
| Feedback Settings | toolkit page | Settings |
| Set Up This Computer | toolkit page | Settings |
| Project Trust | toolkit page, and a dialog on opening | Settings |
| Documentation | toolkit view | Help |
| Engine Feedback | toolkit view | Help |
| Audio | toolkit view | Log |
| Validation report | toolkit view | Log |
| AI reviews | toolkit view | Reports |
| Art check | toolkit view | Image |
| Animation sheets | toolkit view | Animation |
| Review | toolkit view | AI Assistant |
| Terrain tool | toolkit view | Inspector |
| Foliage tool | toolkit view | Inspector |
| Tilemap tool | toolkit view | Inspector |
| Spline tool | toolkit view | Inspector |
| Bone tools | toolkit view | Inspector |
| Vehicle tool | toolkit view | Inspector |
| Soft body tool | toolkit view | Inspector |
| Dress-up | toolkit view | Inspector |
| Scene settings | toolkit view | right panel, on the level's name |
| Lightmap | toolkit view | right panel, on the level's name |
| Post-processing | toolkit view | right panel, with the selection |
| Cells | toolkit view | right panel, with the selection |
| Level generator | toolkit view | right panel, with the selection |
| Model paint | toolkit view | right panel, with the selection |
| World Map | toolkit view | right panel, with the selection |

25 places of their own, with Settings and Help; 31 panels and windows join one of them or another panel. The toolkit draws 54 of the 54.
