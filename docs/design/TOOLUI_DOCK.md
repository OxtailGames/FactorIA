# The tools' own interface: docked panels

The panels of a window of the tools stand in a **dock**: splits that hold other splits and groups of tabs, around a
**centre** that is never closed (the scene; an editor of code may open at its left). The pages of the tree and the
widgets are [TOOLUI.md](TOOLUI.md) and [TOOLUI_WIDGETS.md](TOOLUI_WIDGETS.md).

| Header | What it has |
|--------|-------------|
| `fa/toolui/dock_layout.h` | the panels a window can have, the tree of splits and tabs, and where each thing stands |
| `fa/toolui/layout_store.h` | the layout file |
| `fa/toolui/widgets/dock.h` | the dock drawn and used |

Groups can also stand in [windows of the system](TOOLUI_WINDOWS.md) of their own.

```cpp
PanelRegistry panels;
PanelDef scene{.id = "viewport", .name = "panel.viewport"_k, .icon = Icon::Image, .place = DockPlace::Centre};
scene.permanent = true;
(void)panels.add(scene);
// ... one add() for each panel

LayoutStore store(panels, layout_file(userFolder, projectFolder));
const LayoutLoad loaded = store.load(oldLayoutFile);  // loaded.message says what happened to a damaged file

// In every build of the window:
DockProps props;
props.body = [&](const PanelTab& tab) { draw_panel(ui, tab); };
const DockResult said = dock(ui, "dock", store.layout(), panels, props);
if (said.refused) ask_to_save(*said.refused);  // then layout.close(panels, panel, file, true)
if (const auto seconds = store.tick(ui.now())) ui.wake_in(*seconds);
```

## A panel

`PanelDef` is what the registry knows of one:

- `id` (kept in the layout file; UTF-8 without `/`, `%` or `@`), `name` (a key of the strings), `icon`, `group` (always
  there, with a file, to publish, settings and help,
  the person's own, of the selection, of the level).
- `place`, where it opens when it was not open: the centre, beside it, left, right, right below, bottom. A panel joins
  the group that is already there.
- `openByDefault`, `permanent` (the centre's own panel: not closed, not moved), `perFile` (one for each file: the tab is
  told apart by the file).
- `minWidth`, `minHeight` (logical units) and `width`, `height`, what it asks for where it opens a new group.
- `canClose(file)` (false: there is work to save) and `onClose(file)`.
- `keepsState` (what its widgets remember is kept while it is out of sight) and `scrolls`.

`DockResult` also counts what a build did that one with nothing changed does not (`solves`, `keys`): both are zero
while the layout, the registry and the measures stay the same.

Only the panel in front of each group is declared, so a panel that is closed or behind another costs nothing. The ids
under a panel's body are `<dock>/panel/<panel id>` (with a mark of the file after `@` for one per file) wherever the
panel is, so a scroll, a selection or an open section moves with it.

## What a person does

- **Drag a tab**: a thin frame shows where it would stand. In the middle of a group or on its tabs it joins it (on the
  tabs, at that place); near a side of a group it splits it; at the left, right or bottom edge of the dock it takes the
  whole side. Escape leaves it where it was. A panel shown alone goes back among the others as soon as its tab is taken.
- **Twice on a tab**: that panel alone over the whole dock of its window, and back. Each window has its own, and only
  what happens in that window takes it away. It is not saved.
- **Close**: the X of the tab, the middle button or Delete. The centre's own panel has none. If the keyboard was in
  what closed (a press on a tab takes it there), it goes to the panel now in front of that group or of one beside it.
- **Splitters**: dragged, or moved with the arrows, Home and End; twice on one, the two beside it go back to the sizes
  they ask for. No side goes under its minimum, and a drag does not take the part with the centre under its
  comfortable size (one that is smaller already is not made smaller). Beside the centre only the other side changes.
  Escape during a drag puts every size back.
- **A window made smaller** keeps the sizes chosen: what is shown is squeezed, the centre last, and groups that no
  longer fit are shown as tabs of one. Made larger again, everything is where it was.
- **Tabs that do not fit** in their row: the ones behind show their icon alone first (all of them when the names of
  buttons are hidden), and what still does not fit is in a menu at its end ("+3").

With the keyboard: F6 and Shift+F6 go to the next and the previous group; Ctrl+Tab and Ctrl+Shift+Tab to the next and
the previous panel of the group (from nowhere, F6 begins at the first group and Shift+F6 at the last); on a tab the
arrows, Home and End change panel; Shift+F10 or the menu key open its menu (alone, to an edge, split, to the next group,
close). F6 and Ctrl+Tab work also while typing in a field. A view that takes the keys for itself (a scene view) keeps
F6, and on a Mac Ctrl+Tab: its host decides what they do there.

## Opening by name, and the registry

`dock_panel_entries(panels)` gives the panels for a `search_box()`; the chosen key goes to `layout.open()`.
`dock_registry(layout, panels, strings)` lists every panel, open or not, with its actions, and `dock_press()` does one
of them (`open`, `close`, `activate`, `maximize`, `restore`), with an error that says what to do when it cannot. On
screen each panel's body has the role `panel`, with its name and `{"panel", "maximized", "file"?}`.

## The layout file

`<user folder>/layouts/<a name made from the project's folder>.json`, version 1: the windows with their tree, the
named layouts (`save_as`, `apply`, `remove`; `reset` is the default again) and the host's own `settings`.

- It is written a second after the last change, five at the latest, by a job (`tick`), and at once when the store goes
  (`flush`). The write replaces the file in one step. A write that failed is tried again, and `take_error()` says why.
- A layout whose file would be over the limit is not written, so the file stays as it was: `flush` and `save_as` answer
  with the error, and `take_error()` tells it.
- Panels the registry does not have are kept in the file as they are, and not shown.
- A file that is not a layout, or of a newer version, is renamed to `.damaged` (`.damaged-2`...) and the default is
  used. One that cannot be read or renamed is never written over.
- Inside a layout, a part that makes no sense is left out and the rest is read.
- With no file yet, the default is made with each panel open or closed as the editor before the toolkit had it
  (`[FactorIAEditor][Panels]` of its ini file), once, and its switches go to `settings`: `drawOnDemand`, `aiInputHeight`,
  `viewportView`, `rewind`.

Limits: 256 panels open, 64 groups, 16 levels of splits, 8 windows, a file of 1 MiB, 32 named layouts.

A layout holds a list of windows, each with its monitor, rectangle, scale and tree of its own. `dock()` draws the one of
`DockProps::window`. A host that opens [windows of the system](TOOLUI_WINDOWS.md) calls `keep_windows()` before `load()`;
without it the groups of the others are folded into the first when a file is loaded or a named layout applied.
