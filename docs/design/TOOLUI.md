# The tools' own interface: panels

`tools/toolui` (`fa_toolui`, namespace `fa::toolui`) is the interface of the developer tools. A window is a **tree of
nodes** that the code, or a piece of data, describes; the toolkit lays it out in whole pixels, keeps what has to last
and says what is on screen. Drawing, theme and icons are in [TOOLUI_DRAWING.md](TOOLUI_DRAWING.md).

What is here: the tree, the tree from data, layout, texts and a registry that only reads. What is **not** here yet:
input (pointer, keyboard, focus order), widgets, painting of a tree, events, actions, the dirty model and undo. Those
are built on the nodes described below.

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
  keep it.
- `set_scroll(id, offset)` / `scroll_offset(id)` are a scroll area's offset in logical units; `end()` keeps it inside
  the content.
- `set_focus`, `set_hot` and `set_pressed` mark one node each; the input handling will call them.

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

Past the node or text limit, one error says so and the rest is dropped.

## Layout

Rows and columns, scroll areas and overlays; there are no free positions. A `Layout` holds:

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
  shrink, down to that. What still does not fit is clipped.
- The result is whole pixels of the device. Space is shared with cumulative rounding, so neighbours touch exactly at
  1.25x and 1.5x.
- A node that is not `shown` takes no room.
- A wrapping column is as wide as all its columns when its own `height` or `maxHeight` says where it breaks; without
  one it is measured as a single column. In a row it does not give way: give it a `minWidth` for that.
- A text is one line, cut with an ellipsis (`TextLook::elide`); with `TextLook::wrap` it takes several and the node
  grows down. Translations are longer than the English: let one thing in each row give way.

### Scroll areas

`scroll` set to `Y`, `X` or `Both`: the content may be longer than the area, which clips it. A column of fixed rows in a
scroll area declares every row; a list that only declares the rows on screen comes with the list widgets.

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
- `Text::localized({{"en", ...}, {"es", ...}})`: what a project's own window gives.

The toolkit's tables are `tools/toolui/strings/en.json` and `es.json`, embedded in the library; `Strings::add` puts a
tool's own beside them (a key that exists is an error). `set_language` switches at run time between `en`, `es` and
`pseudo`, which shows the English texts half as long again inside `[ ]`: a layout that breaks with it will break with a
long translation. A key that no table has shows as `?key?` in a debug build (as the key in a release one) and is in
`unknown_keys()`. Tests check that Spanish has every English key and that every `"..."_k` in the toolkit's sources is in
the tables. `generation()` changes with the language, so a window knows it has to be rebuilt.

## A tree from data

`build_from_data(ui, tree)` declares the same nodes from JSON; the registry and the layout cannot tell them apart.

```json
{"kind": "column", "id": "panel", "name": "Models", "props": {"gap": 8, "padding": 12}, "children": [
  {"kind": "text", "id": "title", "props": {"text": {"en": "Models", "es": "Modelos"}, "font": "title"}},
  {"kind": "scroll", "id": "list", "props": {"grow": 1}, "children": []}
]}
```

A node has only `kind`, `id`, `name`, `props` and `children`. A text is a string or `{"en": ..., "es": ...}` (`en`
required). The core kinds are `row`, `column`, `scroll`, `overlay`, `text` and `spacer`. Each has one table of its
properties (name, type, limits, default, doc) in `KindTable`, which is what validates a tree, suggests the name that was
meant and, through `describe()`, gives typings and docs their source. A tool adds its own kinds with `KindTable::add`.

| Properties | |
|------------|---|
| every kind | `width`, `height`, `minWidth`, `minHeight`, `maxWidth`, `maxHeight`, `grow`, `shrink`, `alignSelf`, `enabled`, `reason`, `shown`, `selected` |
| `row`, `column`, `scroll`, `overlay` | `gap`, `padding`, `paddingX`, `paddingY` (0, 2, 4, 6, 8, 12, 16, 24), `align`, `justify`, `wrap` |
| `scroll` | `axis` (`y`, `x`, `both`), `direction` (`column`, `row`) |
| `overlay` | `anchor`, `side`, `anchorAlign`, `offset`, `matchWidth`, `direction` |
| `text` | `text`, `font` (`small`, `body`, `strong`, `title`, `display`), `bold`, `tabular`, `wrap`, `elide` (`end`, `middle`, `none`), `maxLines`, `textAlign` |
| `spacer` | `grow` is 1 unless given |

A wrong node (unknown kind or property, wrong type, value out of range) is **one error node in its place**, with the
JSON pointer of what is wrong (`/children/2/props/gap`); its siblings are built as usual. Events out of such a tree
arrive with the input handling.

## The registry

`registry_json(ui)` lists the nodes that have a role, in the order they were declared:

```json
{"id": "models/bar/add", "role": "button", "name": "Add", "rect": [8, 8, 64, 24],
 "enabled": false, "reason": "No project is open.", "shown": true, "focused": false}
```

`value` appears when the node holds one (decimals rounded to four), `reason` when it is off; `shown` means that
something of it can be seen. `registry_find(ui, id)` and `registry_find(ui, role, name)` look one up. Ids are the same
in every language; names are not. It only reads: pressing and typing through it comes with the input handling.
