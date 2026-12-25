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
  items crossed do not close it (`menu_heading_to`). A press outside closes the menu and is used up.
- A menu flips and slides to stay in the window, and scrolls when it is taller than it.
- A menu closes when what opened it is no longer declared, or is off or hidden.
- Limits: 2,000 items in a menu and submenus 8 deep.
- From data, the kind `menuButton` (its table is in [the widgets](TOOLUI_WIDGETS.md#properties-of-each-kind)) tells
  `choose` with the same path.
