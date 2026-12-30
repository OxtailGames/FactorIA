# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.83](changelog/0.83.md), [0.82](changelog/0.82.md), [0.81](changelog/0.81.md), [0.80](changelog/0.80.md), [0.79](changelog/0.79.md), [0.78](changelog/0.78.md), [0.77](changelog/0.77.md), [0.76](changelog/0.76.md), [0.75](changelog/0.75.md), [0.74](changelog/0.74.md), [0.73](changelog/0.73.md), [0.72](changelog/0.72.md), [0.71](changelog/0.71.md), [0.70](changelog/0.70.md), [0.69](changelog/0.69.md), [0.68](changelog/0.68.md), [0.67](changelog/0.67.md), [0.66](changelog/0.66.md), [0.65](changelog/0.65.md), [0.64](changelog/0.64.md), [0.63](changelog/0.63.md), [0.62](changelog/0.62.md), [0.61](changelog/0.61.md), [0.60](changelog/0.60.md), [0.59](changelog/0.59.md), [0.58](changelog/0.58.md), [0.57](changelog/0.57.md), [0.56](changelog/0.56.md), [0.55](changelog/0.55.md), [0.54](changelog/0.54.md), [0.53](changelog/0.53.md), [0.52](changelog/0.52.md), [0.51](changelog/0.51.md), [0.50](changelog/0.50.md), [0.49](changelog/0.49.md), [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

## 0.84.0

The editor has an interface of its own, drawn by the engine, in place of Dear ImGui. It looks different, draws only
when something changes, stays usable with large projects, and a project can add its own windows, tools, Inspector
controls, scene drawings and file editors to it. AI assistants can now use what is on screen, as a person does.

Measured against 0.83.0 on a MacBook Air M5 (Release builds, runs in turn; docs/design/TOOLUI_BASELINE.md):

| | 0.83.0 | 0.84.0 |
|---|---|---|
| Frames drawn while nothing changes | 59.8 per second | 0 |
| CPU while nothing changes, empty scene / example | 6.9 % / 10.4 % | 0 % / 0 % |
| Memory after a minute, empty scene / example | 229 / 242 MB | 174 / 178 MB |
| Memory after ten minutes | 260 MB | 199 MB |
| CPU per input event with 100,000 entities (median) | 26-27 ms | 0.72-0.78 ms |
| CPU per input event, empty scene and example (median) | 0.49-0.80 ms | 0.70-1.01 ms |
| First gesture after a rest, slowest event | 4 ms | 10-12 ms |
| Size of the editor program | 149.1 MB | 165.3 MB |

### The new look and the window

- **A new frame** (docs/editor/EDITOR_WINDOW.md): a thin toolbar (project and level, Select, Move, Turn, Size, Panels,
  Export, Play), docked panels that you move by their tabs, and a status line. A project that is new to the layout
  starts with the scene, Hierarchy and Inspector. Double click a tab to show that panel alone.
- **Panels** lists every panel by group, with a search box. The **View** button over the scene has the view switches.
- **A field at the bottom** (Ctrl+K, Cmd+K) finds panels, actions, objects of the open scene and files of the project,
  or passes your text to the AI Assistant, which sends it only when you press Enter there.
- **Interface settings** (File menu, Ctrl+, or Cmd+,): dark, light or system theme, scale from 75 % to 200 %, names
  beside icons, reduce motion, whether Play takes the whole window, and draw only when needed.
- **A still editor draws nothing**: no frames and next to no CPU until something changes. The audio device opens at
  the first sound and closes after a few seconds of silence.
- Text fields take input methods and dead keys, and the editor follows a change of the display's scale while it runs.
- `factoria run` and the editor learn of changed files from the system instead of scanning the folders.

### Panels

Every panel was rebuilt. Long lists, trees and tables build only what is in sight, work from the keyboard and say why
a button is off.

- **Hierarchy**: made for 100,000 entities, with rename in the row, and a first row for the level itself.
- **Project**: lists up to 50,000 files (was 20,000), read in the background. Drag an entity onto a folder to make a
  prefab. Rename or move files and folders (F2 or drag): references in scenes, prefabs, documents, scripts and
  `factoria.json` are rewritten, mentions that cannot be rewritten are listed, and one Undo takes it back.
- **Inspector**: folding components, a search box for fields, lists with add, remove and reorder, "Edit as JSON", and
  an eyedropper on colour pickers. A number out of range is refused with a message instead of clamped.
- **Console**: keeps 200,000 lines (64 MB), filters by level, category and text, and shows the code a line names.
- **AI Assistant**: select and copy text across messages, search the history, see each change of a run with its value
  before and after, keep or undo them one by one, and compare the scene with how it was when the run started.
- **Settings** is one window with a search over every setting: platform, graphics, interface, computer setup, project
  trust, AI, memory, tool servers and feedback. It also opens from the start screen.
- **Help** (F1): the documentation, with search and back and forward, and Engine Feedback.
- **Performance** (new): frame graph that holds still when clicked, two frames compared, network when there is one.
- **Reports** (new): every play session and AI review of the project, with pictures and comparison of two sessions.
- **Animation graph**: Find state, Add state by typing, and Align for the selected states.
- **Table** works like a spreadsheet. **Export** is a docked panel, and checking the platforms no longer stops the
  window (it did for about 70 ms every two seconds while open). Play on Phone is part of **Devices**.
- **Vector**: with a drawing of 20,000 paths, a frame went from about a second to a few milliseconds while you scroll,
  zoom or drag, and costs nothing while still.

### Your project can extend the editor

The files go in `tools/`, agents can use them, and none goes into an exported game (docs/PROJECT_WINDOWS.md,
docs/EXTENDING_EDITOR.md).

- **Windows** (`tools/windows/<id>.js`): a panel made of the editor's widgets. Saving the file reloads it.
- **A panel for every tool**: each `tools/<name>.js` gets a form made from its `input`, with Run as one Undo step, the
  result and the last 20 runs. Tools report progress with `fa.progress("...")`.
- **Inspector controls** (`tools/inspector/`) and **actions** (`tools/actions/`, in the menus and the search field).
- **Scene drawings** (`tools/scene/`): shapes, draggable handles and brushes over the scene.
- **File editors** (`tools/editors/`): your own kind of file (quests, recipes, waves) with its tab, Undo and schema
  errors.
- **New window...** in Panels, or `project.new_window`, `new_tool`, `new_control`, `new_action`, `new_scene` and
  `new_editor`, writes a working one to start from. `factoria api --dts` types them.
- **Settings > Project > Editor extensions** lists them with their state, and you can turn each off.
- What an extension may do follows project trust: an untrusted project's gets at most `read` and `state`. A file that
  changes and asks for more than an agent gets waits for your **Allow**.
- `examples/gem-roller` uses each kind.

### For AI agents

- `editor.ui.list`, `press`, `type`, `set`, `wait` and `screenshot` use the editor's interface from its AI chats and
  the agents they run (docs/editor/EDITOR_AGENT_INTERFACE.md). Money, trust, installing, publishing, discarding and
  sending stay with the person; secrets are never read, typed or pictured; a chat's clicks are in its change list.
- `assets.move` renames or moves files with their references (`dryRun` to preview).
- `scene.set_element` writes one element of an array field; `scene.set_components` writes one component of many
  entities, all or none.
- `window_test.open`, `read`, `press`, `type`, `set` and `close` try a project's window without the editor.
- `editor.extensions` lists the project's extensions; `editor.frames` counts drawn frames by cause.
- Command tools can report progress (CLI stderr, MCP progress), and argument checks enforce `maxLength` and
  `multipleOf`.

### Fixes

- **The "cinematic" look no longer turns the picture almost black.** A gain or a gamma of the colour grading written as
  `[1.05, 1, 0.94]` was read as a colour in 0..255 and divided by 255, in the looks of `postprocess.apply_preset`, in
  scene files, in animation clips and in commands. Both fields are now read as they are written. A scene saved after
  that look was applied holds a gain of about 0.004: apply the look again, or set `colorGradingGain` to `[1, 1, 1]`.
- A colour brighter than white (emissive, light, gradient key) survives a save. It is now written as
  `{"r": 2, "g": 1, "b": 1, "a": 1}`. One already saved as `[2, 1, 1, 1]` still reads as 0..255: set it again.
- Play and Step in the editor start with the scripts and `.json` modules that are on disk, not an older copy.
- The Stamp button of the Model panel's Paint works.

### What changed that you should know

- **Where things went.** Terrain, foliage, tilemap, spline, bone, vehicle, soft body, dress-up and model paint tools
  are sections of the Inspector of the selected object. Scene settings and Lightmap show when you select the level's
  row; Post-processing, Cells, Level generator and World map are sections too. Their Panels entries take you there.
- Profiler and Network are now **Performance**; Audio and Validation are tabs of the Console; the **Level** panel is
  called **Blockout** (files and commands unchanged); Model compare is the Before and after view of Model; Auto-rig is
  in Animation and Art check in Image.
- The View menu is the **View** button over the scene. Validate Project and Save Screenshot are in the File menu, and
  Step in the Play menu.
- **Your layout.** Which panels were open is taken over once from the earlier version, not where they were. Each
  project keeps its own layout in `~/.factoria/layouts/`.
- **Play takes the whole window** by default. Turn it off in the Play menu.
- With several entities selected, a value that one of them refuses now changes none.
- Limits: collider outlines stop at 30,000 lines (the scene says so); in a Vector drawing of more than 600 elements or
  128 KB a drag shows outlines and applies on release; the path tracer stops at 1024 samples in the edit view when
  `maxSamples` sets no end; a project window has 5 s of CPU per event, 128 MB and 5,000 nodes.
- The editor is in English.

### For engine users

- `external/imgui` and its backend are gone, and `factoria docs licenses` no longer lists Dear ImGui.
- `tools/toolui` (`fa_toolui`) is the interface library for developer tools; players never link it
  (docs/design/TOOLUI.md).
- Text without a `World`: `fa/render/text_layout.h` and `glyph_atlas.h`. The `TextField` editing model is now in
  `fa/core/text_edit.h`.
- Tool windows: `AppDesc::needs_frame`, `app_wake()`, `app_system_dark_mode()`, `app_set_cursor()`.
- `Engine::keep_picture` keeps the last picture through a paused frame; `Renderer::still_work()` says how many more
  frames a still world needs.
