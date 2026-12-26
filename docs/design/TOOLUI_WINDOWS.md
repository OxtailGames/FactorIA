# The tools' own interface: windows of the system

A group of [docked panels](TOOLUI_DOCK.md) can stand in a window of its own, on this monitor or another. This page is
what a host does to have such windows, what they promise and where they are not to be had. What `sokol_app` does with
the system's messages, which the platform code stands beside, is in [TOOLUI.md](TOOLUI.md#windows-beside-sokol_app).

| Header | What it has |
|--------|-------------|
| `fa/platform/tool_window.h` | one more window of the system: its events, its surface, where it may stand |
| `fa/toolui/tool_windows.h` | the windows of a layout, a `Ui` for each, the tab dragged between them, when to draw |
| `fa/toolui/tool_windows_painter.h` | those windows drawn with the renderer's one device |

`make_tool_window_system(&why)` gives windows with **Metal on macOS** and **Direct3D 11 on Windows**. With the
Direct3D 12 or Vulkan renderer, on Linux, the web and mobile it gives null and says why: the panels of a saved window
become tabs of the main one and the menu of a tab offers no window of its own. A game's player links none of this.

## What a host writes

```cpp
LayoutStore store(panels, layout_file(userFolder, projectFolder));
auto system = make_tool_window_system();
if (system) store.keep_windows();  // before load(): else the windows of the file are folded into the main one
(void)store.load();

ToolWindowsHooks hooks;
hooks.setup = [&](Ui& ui) { ui.set_font(font); };
hooks.declare = [&](Ui& ui, std::uint32_t window) {
    DockProps props;
    props.window = window;
    props.canFloat = true;
    props.body = body;
    const DockResult said = dock(ui, "dock", store.layout(), panels, props);
    if (said.floatAsked) windows->float_out(said.floatAsked->panel, said.floatAsked->file, window);
};
windows = std::make_unique<ToolWindows>(store.layout(), panels, strings, mainUi, std::move(system), hooks);
ToolWindowsPainter painter(icons, glyphs);
```

The main window declares its dock the same way, with `window = 0`, and `canFloat = windows->supported()`. Then, in the
app's loop:

- every event of its own window goes to `windows->feed_main(event)`, which calls `main.feed()` itself;
- the callback that answers what the loop must do (`needs_frame`) calls `windows->pump(now)` and then
  `windows->request_frames(now, request)`, which adds to what the app asks for;
- every frame paints its own window, or leaves it alone, then `painter.draw(*windows, now, theme, mainDrew)`, then
  `Renderer::commit_context()`, then `painter.present(mainDrew)`. The host calls all three also when nothing is due:
  `present(false)` keeps the main window's picture and, on Windows, waits for the display when no window did.

`tools/toolui/tests/programs/tool_windows.cpp` is a whole host in one file.

## What the windows do

- **Out and back.** "Open in its own window" of a tab's menu, or the tab dragged out of the window and let go over the
  desktop. Dragged onto another window of the program it is shown where it would stand there, and let go it joins that
  window; a window left with no tab closes. "Join the main window" of the menu does the same from the keyboard. Escape
  gives a drag up. The centre's own panel stays in the main window. A layout holds 8 windows, the main one included.
- **What a panel remembers** in the `Ui` (how far it is scrolled, what is unfolded, where the text cursor is) does
  not travel: moved to another window it starts there as new, and coming back it does not find what it left behind.
  What the panel's own code holds goes with it.
- **A window has a tree of its own**: splits and groups like the main one, with the same moves.
- **Its close button** closes its panels. One with unsaved work (`canClose`) stays, the window comes to the front and
  `hooks.refused` gets the names, for the host to ask.
- **Quit.** The host asks `layout.unsaved(panels)`, which looks at every window, and `reveal()` brings the panel and
  its window to the front before it asks about it. Closing the main window closes the others.
- **Where it was.** The layout file keeps each window's monitor (its name), rectangle and scale. A window whose title
  bar could not be taken hold of where it was saved goes to the middle of the monitor of that name, or of the primary
  one, no larger than the space there (`tool_window_place`). Windows opened by loading a file do not take the keyboard.
- **Shortcuts** work in every window: a key no widget of another window took is given to the main window's `Ui`
  (`Ui::press_shortcut`), so a shortcut is declared once, in the main window. A field keeps its own keys, and while a
  dialog is up in the main window a key of another one presses nothing there.
- **The game's view** (a `foreign` node) may stand in another window: its input arrives at `hooks.host` with the
  window's id. The host gives Play only the input of the window that shows the view.
- **Menus, lists, tooltips and dialogs** belong to the window that opened them and are kept inside it, so a small window
  clips or scrolls them.
- **Order.** Another window is a window like any other: it goes behind the main one. `set_above_main(true)` keeps them in
  front of it, and of no other program; it is off, and a host keeps the choice under the layout's setting
  `toolWindowsAboveMain` (`kAboveMainSetting`).
- **Minimise and full screen.** Minimising or maximising the main window leaves the others where they are.
- **macOS.** Windows never become tabs of one another and never take a Space of their own: beside a main window in full
  screen they open in its Space. The system draws no icon for a single window.
- **Windows.** Each has its own button in the task bar; "above the main window" makes it an owned window, which
  minimises with the main one and has no button of its own.

## What they cost

- A window that did not change is not built, not painted and asks for no frame. A change in one rebuilds that one only.
- One that is minimised is never drawn and never holds the loop; it is drawn when it is seen again. The same for one
  wholly covered by other windows on macOS. Windows does not tell the program that a window is covered: there a covered
  one is drawn as if it were seen.
- One present of a frame waits for the display: the main window's when it drew, else the first of the others. So two
  moving windows keep the frame rate of one.
- One device and one set of glyph and icon atlases for all. A window takes its surface: 5.3 MB for 720 x 640 pixels
  with Metal at 2x on an Apple GPU, freed when it closes.

## Limits

- On Windows, while a person moves or resizes one of these windows by its frame, the system runs a loop of its own
  inside the program and no window is drawn until the button is released.
- A drag cannot show a tab over another program's window or over the desktop: the window appears on release.
- With Direct3D 12 and Vulkan the app's window is presented by the engine's own presenter, which has one swapchain.
  Linux needs a connection to the X server of its own (see [TOOLUI.md](TOOLUI.md#windows-beside-sokol_app)).

## Trying it

`fa_toolui_windows` (built with the module's tests, not one of them) opens a main window and two others by itself,
prints the frames each draws while still and while all move and the memory they take, closes and reopens them and ends.
`--stay` leaves it open to drag tabs, type with an input method in one of the other windows and move them between monitors by hand;
`--shots <folder>` writes a picture of each other window (Metal). The module's tests drive the same host with windows
made of nothing (`tools/toolui/tests/tool_windows_tests.cpp`).
