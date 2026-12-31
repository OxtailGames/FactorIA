# The tools' own interface: what opens over the window

Menus, drop-downs, the search box, tooltips, dialogs, popovers and sheets of `fa::toolui`. They follow the contract of
[the widgets](TOOLUI_WIDGETS.md) and are drawn above everything else of the window.

While one of the modal ones is open (a menu, a drop-down, a dialog) the pointer and the keyboard are its own, also over
a rectangle that belongs to someone else (the game view): the host is told that nothing is left for it.

## The menu model

`fa/toolui/menu_model.h` says what a menu holds: items with a label, an id (`key`), a shortcut, an icon, `checked`, off
with a reason, submenus (built when they open, with `lazy_submenu`) and separators. The menu bar of the editor, the
native bar of macOS and the menus of the toolkit read the same items. In `shortcut`, `Ctrl` means the main modifier:
Cmd on macOS. `menus::actions()` lists every action of a set of menus with its path, for a search over them.

## Menus and context menus

```cpp
MenuResult file = menu_button(ui, "file", {.name = "menu.file"_k, .items = items});
context_menu(ui, "rowMenu", {.target = ui.child_id("row"), .name = "row.menu"_k, .items = rowItems});
```

- `popup_menu` is the menu alone: the caller decides when it is open and closes it when the result says `closed`.
  `menu_button` is a button that opens one under itself. `context_menu` is one for a node that takes a context press
  (`Interaction::context`), declared after it: at the pointer, or at the node when the keyboard asked for it.
- Choosing runs the item's `action` before the function returns, after the keyboard went back where it was. `chosen` is
  the path of keys, `file/export`, with `/` and `%` in a key written `%2F` and `%25`.
- **The keyboard:** Up, Down, Home and End move; typing goes to the item that starts so (accents and case do not count);
  Right or Enter opens a submenu; Left or Escape leaves it; Escape closes the menu.
- **The pointer:** a submenu opens when the pointer rests on its item. On the way from that item to the submenu the
  items crossed do not close it (`menu_heading_to`). A press outside closes the menu and is used up. The item under
  the pointer takes the lead only from a movement of the pointer until the next key, so a mouse that rests over a menu
  takes nothing from the keyboard (also in the lists of the drop-down and the search box).
- A menu flips and slides to stay in the window, and scrolls when it is taller than it.
- A menu closes when what opened it is no longer declared, or is off or hidden.
- Limits: 2,000 items in a menu and submenus 8 deep.
- From data, the kind `menuButton` (its table is in [the widgets](TOOLUI_WIDGETS.md#properties-of-each-kind)) tells
  `choose` with the same path.

## The drop-down

```cpp
DropDownResult quality = drop_down(ui, "quality", {.name = "quality"_k, .options = options, .value = value});
if (quality.changed) value = quality.value;
```

- The box shows the chosen option; `""` is "None", a value no option has is shown as "Missing: old value", and `mixed`
  as "Mixed". `allowNone` puts "None" in the list.
- Up and Down on the closed box go to the previous or next value without opening it. Enter, Space, Alt+Down or a press
  open the list.
- Under 10 options: the keys move the focus along the list and typing finds an option. From 10 on the list has a search
  field, which keeps the focus while Up, Down, Page Up and Page Down move the highlight and Enter chooses.
- Options of one `group` stand under its name; while something is searched the groups give way to the best answers.
- Only the rows that can be seen are declared. The options are read whole when the list is first worked out and when
  what is typed, `revision` or the language changes: give `revision` another number when the options change, and a build
  of an open list costs the rows in sight, with 50 options or 5,000. With `revision` 0 (the default) they are read
  again at every build: for a handful of them.
- What is typed in the search field of the list is no edit.
- A change is one edit of the box's id (`Ui::take_edits`), for Undo.

## The search box

```cpp
std::vector<SearchEntry> entries = menu_search_entries(menu_bar, ui.input_settings().mac);
SearchBoxResult find = search_box(ui, "find", {.name = "find"_k, .entries = entries, .recent = &recent});
if (!find.chosen.empty()) run(find.chosen);
```

A search field with the results under it as you type, or with Down or a press on it. The keyboard stays in the field.
`search_order` is the ranking, a pure function: the name is what was typed, starts with it, has its words at the start
of words, has them anywhere, has its letters in order, or the words are in the detail (`search_rank`); among equals the
one used last comes first, and the entries of one section stay together. With nothing typed the recent ones are on top.
The answer is kept until the query, `recent`, `revision` or the language changes: give `revision` as in the drop-down
when there are many entries. What is typed in it is no edit. In `menu_search_entries` an action under a menu that is off
is off too, with that menu's reason.

For a list that is a panel of its own: `inlineResults` (the rows stand under the field, always shown) and `visibleRows`.
An entry that is `marked` says it is open, and with `closable` its mark, or Ctrl/Cmd+W on the row, closes it
(`closed` in the result). For a host that ranks by itself, over data too large to search in one build: `ranked` shows
the entries in the order they come in, for whatever is typed, and nothing before something is typed.
`choosesDisabled` lets a row that is off be chosen, so the host can say why. Another number in `reset` empties the field.

## Tooltips

```cpp
// ... the whole window ...
tooltip_layer(ui);  // once, last
```

- What the pointer rests on, or what has the keyboard, is explained after half a second: its name and its shortcut, and
  under them why it is off, or its tooltip, or the whole of a text that was cut in the widget itself (a panel, a list or
  a scroll area is not told by what is cut inside it). A thing with neither an explanation nor
  a shortcut has no tooltip.
- After one has gone, the next thing is explained at once for a moment.
- None is shown while a button of the pointer is held, nor again on a thing that was just pressed.
- It never covers what it explains (`Overlay::avoidAnchor`): it takes another side, and in a window with no room for it
  anywhere it is cut.
- The pointer goes through it.

## Dialogs

A dialog is a panel in the middle of the window that holds the pointer and the keyboard in until it is answered. A host
asks through one `Dialogs` object per window, declared after everything else and before `tooltip_layer`:

```cpp
dialogs.confirm("delete", "level.delete"_k, "level.deleteText"_k, "level.deleteAction"_k,
                [&](bool yes) { if (yes) remove_level(); }, true);  // from a menu item, a button, anywhere
// ... the whole window ...
dialogs.declare(ui);
tooltip_layer(ui);
```

- `message`, `confirm` and `prompt` cover the usual ones; `push` takes any buttons, and a `body` that declares more.
  `dialog` (and `dialog_begin`/`dialog_end`) is the panel alone, for a caller that opens and closes it itself.
- The answer comes by callback inside `declare`. Nothing waits in a loop: the rest of the program runs while a dialog is
  open, commands from agents included. What an agent then tries on the window behind fails with "the dialog '...' is
  open", and `registry_dialog` says which one waits and what its buttons are.
- One at a time. What is asked meanwhile waits its turn, what an answer asks comes next, and only what the dialog itself
  asked (from its `body`) opens over it, and what the answer to that one asks. A second `push` with the id of one that is open or waiting is ignored.
- A dialog lies over everything that was open before it, what is nested in that too.
- Enter presses the main button (in a field of a `body`, the body says so with `DialogResult::submit`), Escape the way
  out; a dialog with no way out ignores Escape, and Escape held down closes one and no more. A destructive main button
  (`danger`) is not pressed by Enter.
- The button Enter presses is the one in the accent style, and no other button of the dialog is.
- The main button is last on macOS and first elsewhere.
- Buttons keep their text: the ones that do not fit beside the others go to the next row, in the same order.
- The keyboard starts on the first field (a button or a link of the `body` is none), else on the main button, else on
  the way out; never on a destructive button while there is another place, and on the panel when every button is one. It
  cannot leave the dialog, and goes back where it was when it closes. From a menu item, that is where it was before the
  menu.
- In a window too small for it, what is between the title and the buttons scrolls.
- What a dialog was about can go away: `close(id)` takes it away without an answer.

## Popover and sheet

Both hold content of the caller's, are declared while open, and say `closed` when they ask to stop being declared. The
keyboard goes to them when they appear and back when they go; the rest of the window keeps working.

```cpp
if (cameraOpen) {
    PopoverProps props{.name = "camera.title"_k, .anchor = cameraButton};
    if (popover(ui, "camera", props, [&] { /* widgets */ }).closed) cameraOpen = false;
}
```

- A popover sits next to a widget and does not cover it while there is room; declare it after that widget. Escape or a
  press outside closes it, and the press still reaches what it was on; a press on its widget is the widget's, so the
  button that opened it can close it. It also asks to close when its widget is not there any more. `at` puts it at a
  rectangle (where the pointer was) instead; `anchor` still says whose it is.
- What does not fit in the window scrolls, and it keeps the height of a few controls even if it then covers its widget.
- A sheet lies along one side of a panel, over it (`SheetProps::over`, `side`, `size`): a title, an X and a content that
  scrolls. Escape or the X closes it; a press beside it does not.

## Over the game view

What is open is drawn over another owner's rectangle and takes the pointer and the keyboard there. A press beside it: a
menu and a drop-down close and keep the press, a popover and the search box close and let it through, and a dialog does
not move and lets nothing through.
