# The tools' own interface: widgets

The widgets of `fa::toolui`: what every one of them does the same way, and what each one is. A widget declares nodes in
the tree of [TOOLUI.md](TOOLUI.md) and is drawn with the helpers of [TOOLUI_DRAWING.md](TOOLUI_DRAWING.md).

## The files

Each family has its header (`fa/toolui/widgets/<family>.h`) and its source (`src/widgets/<family>.cpp`), so that adding
to one never edits another:

| Family | Widgets |
|--------|---------|
| `basic` | label, heading, separator, button, checkbox, switch, radio group, segmented control |
| `fields` | text field of one line |
| `layout` | form row, section, scroll area, splitter |
| `lists`, `menus`, `tabs`, `feedback` | none yet |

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
  whole of a text that was cut.
- **Only theme roles.** Colours, sizes, radii and spacing are roles and steps of the theme; no widget names a number of
  its own for how it looks.
- **The keyboard alone** reaches and works every widget that does something, and shows where it is.
- **The registry** lists each node of it that has a role, with a name, a value when it has one and its `actions`
  (`press`, `type`, `set`).
- **Nothing moves by itself**: a window of widgets at rest asks for no build and no frame (only the caret of a field
  being typed in blinks, with a draw and no build).

### Edits and Undo

A widget that changes a value of what is being edited reports the edit (`take_edits()`, TOOLUI.md, "Edits and Undo"):

| Widget | Edit |
|--------|------|
| toggle button, checkbox, switch, radio group, segmented | one whole step (`begin`, `commit`) |
| text field | `begin` at the first character, `change`, then `commit` (Enter, leaving, the registry) or `cancel` (Escape) |
| text field, its clear button | one whole step to `""` |
| section, scroll area, splitter, width of the name column | none: that is how a window is arranged, not what it edits |

Changes that the host has not read yet replace one another: `take_edits()` gives the last one. What a password field
holds is in its edits, since the host needs it: a host that logs edits leaves them out.

A splitter still says `changed`, `committed` and `cancelled` in its result, so that a host can save the size.

### From data

Every widget is also a kind of `KindTable::standard()`, and `build_from_data` gives the same tree as the code (the same
registry, the same layout): `{"kind": "button", "id": "save", "name": "Save", "props": {"icon": "save"}}`. The name of
a widget is the node's `name`; the common properties (`enabled`, `reason`, `tooltip`, sizes) go in `props` like the
others (TOOLUI.md, "A tree from data"). A wrong one is an error node with the JSON pointer and the word that was meant.

A tree from data has no caller to keep a value: the widget keeps what the user chose (`on`, `value`) until the data says
another one. What the user did comes out of `take_events()`.

## Basic

`fa/toolui/widgets/basic.h`.

- **label**: one line, cut with an ellipsis and whole in the tooltip; `wrap` for several. `selectable`: a drag or a
  double click selects, `Mod+A` all, `Mod+C` copies the selection (all of it when nothing is selected). `link`:
  underlined, as wide as its text in a column, pressed by a click, Enter or Space.
- **heading** and **separator**: the title of a part and a thin line (`vertical` in a row).
- **button**: an icon and its name. `Primary` is the one that stands out and is for Play alone; `Toggle` stays on (`on`,
  the result's `on`), in the accent colour; `Danger` destroys something, so the caller asks first or keeps a backup.
  `compactable` with an icon leaves only the icon while `ui.set_button_names(false)`; the name is then its tooltip and
  stays in the registry. `shortcut` presses it (`parse_shortcut`).
- **checkbox**: `Off`, `On` or `Mixed`; a press turns a mixed one on. In the registry and in edits its value is `true`,
  `false` or `"mixed"`.
- **switch** (`toggle_switch`): on or off.
- **radio group** and **segmented**: one of several `Choice`s (`key` is the value, `name` what shows; each may be off
  with its reason), one under the other or side by side. The group is one stop of Tab, on the chosen one; the arrows,
  Home and End move and choose, over the ones that are off. `set` in the registry takes a key, on the group.

## Fields

`fa/toolui/widgets/fields.h`. **text_field** is a box of one line over `fa::text_edit`.

- While it is being typed in it keeps its own text; else it shows `value`.
- Enter and leaving it commit; Escape brings back the text it had (`changed` and `cancelled`). Focus by the keyboard
  selects all. Arrows, Home, End, by word (Alt on a Mac, Ctrl elsewhere), with Shift to select; `Mod+A`, `C`, `X`, `V`.
- `placeholder` shows while it is empty; `error` is under it, with its border marked, and in the registry as an `alert`.
- `search` adds a magnifier and, when there is text, a button that clears it.
- `password` shows dots, is neither copied nor cut, and the registry never gives its value.
- `maxLength` in code points; 0 is 4,096.

## Layout widgets

`fa/toolui/widgets/layout.h`. What they hold is declared by a function given to them.

- **form_row**: the name, the control, a mark when `changed` and, when `resettable`, a Reset button (`reset` in the
  result; its room stays while there is nothing to reset). The rows of one section (of the window outside any) share the
  width of the name column. It is dragged at its edge: Left and Right move it by 8, Home and End go to 48 and 600, a
  double click puts it back. The keyboard is on the edge of the first row only.
- **section**: a header that folds its content, which is only declared while open. It remembers by id (`defaultOpen`
  the first time), or follows `open` when the caller gives it at every build. Enter or Space toggle, Left closes, Right
  opens; `set` takes `true` or `false` on the node `<id>/header`.
- **scroll_area**: takes what is left of its parent unless it is given a height. With `focusable` the arrows, Page Up
  and Down, Home and End scroll it.
- **splitter**: two panes and a handle. `size` is the first pane's until the user drags; when the caller gives another
  `size` it is taken. `min`, `minOther` and `max` limit it. The handle takes the keyboard (arrows by 8, Home and End to
  the limits), a double click puts `size` back, and `set` takes a number. Like a scroll area it takes what is left unless
  given a height.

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
`toolui_gallery`).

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

### `switch`

A switch, called by its "name".

| Property | Type | Default | What it is |
|---|---|---|---|
| `value` | bool | `false` | On. |

### `radioGroup`

One of several, one under the other.

| Property | Type | Default | What it is |
|---|---|---|---|
| `choices` | choices | none | The options: an id each, or {"id", "name", "icon", "enabled", "reason"}. |
| `value` | string | none | The id of the chosen option. |

### `segmented`

One of several, side by side.

| Property | Type | Default | What it is |
|---|---|---|---|
| `choices` | choices | none | The options: an id each, or {"id", "name", "icon", "enabled", "reason"}. |
| `value` | string | none | The id of the chosen option. |

### `textField`

A field of one line, called by its "name".

| Property | Type | Default | What it is |
|---|---|---|---|
| `value` | string | none | What it holds. |
| `placeholder` | text | none | Shown while it is empty. |
| `error` | text | none | Why the value is refused: shown under the field. |
| `search` | bool | `false` | A magnifier and a button that clears it. |
| `password` | bool | `false` | Dots; neither copied nor listed. |
| `maxLength` | integer | `0` | The most characters; 0 is 4096. |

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
