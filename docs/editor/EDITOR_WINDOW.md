Part of [EDITOR.md](../EDITOR.md): The editor's window: the toolbar, the panels, the layout file and Play in the whole window.

# Editor: the window

## Layout

The AI builds the game, so the window (maximized on Windows) is mostly the game view. From the top: the menu bar (on
macOS it is the system's, above the window), the toolbar, the panels and a status line with the field at the bottom. At the first start the panels are
the scene and, in a column on its right, **Hierarchy** over **Inspector**. Every other panel is closed until you open it
with the **Panels** button or the field at the bottom: the AI Assistant opens in a column on the left, Console, Project and the other wide ones below it, the tools
of the selection under the Inspector, and the editors of one file (Image, Vector, Sound, Music, Model, Particles, Graph)
as tabs over the scene, with all its room. Where that room is under 600 x 440 (a small window), the one
you open takes all the panels' place until you double click its tab. You can also edit by hand with the Hierarchy and the Inspector,
by dragging gizmos in the Viewport and by dragging files from the Project panel
([Project panel](EDITOR_PANELS.md#project-panel)). Use Undo to take back what it or you did.

## Moving and closing panels

Panels are docked: they share the window and never cover one another.

- **Drag a tab** to move a panel: onto a group to join it, near a side of a group to split it, to the left, right or
  bottom edge of the panels to take the whole side. Escape leaves it where it was.
- **Double click a tab** to show that panel alone over all of them, and again to go back.
- **Close** with the X of the tab, the middle button or Delete; the Panels button opens and closes too. The scene has no X.
- **Drag a line between two panels** to size them; double click it for the sizes they ask for.
- With the keyboard: Shift+F6 goes through the groups of panels (F6 alone is Play and Pause), and on a tab the arrows
  change panel and Shift+F10 opens its menu.

Panels > Reset layout puts back the first start's panels and places. Dialogs and the other windows that are not panels still
float.

## The toolbar

The project's name, **Select**, **Move**, **Turn** and **Size**, **Panels**, **Export**, **Play** (**Pause** and
**Stop** while the game runs) and, while it runs, the time bar in the middle. Every button shows its name. When the row
is too narrow (a small window, a long language), buttons drop their names first and the ones that still do not fit go to
a **More** button. The tabs of a group do the same: the ones behind show their icon alone, and what is left is in a menu.

**Panels** lists every panel with its icon and name, grouped, with a search box. The open ones are marked. Enter or a
click opens a panel or brings it to the front; its mark (or Ctrl/Cmd+W on the highlighted row) closes it. **Reset layout**
is at the bottom of the list.

The **View** button is over the scene ([the viewport camera](EDITOR_CAMERA.md#the-view-button)).

## The field at the bottom

Click it, or press Ctrl+K (Cmd+K), and type. It finds, in one list with a heading per kind:

- **Panels**, and **actions**: what the menus, the View button and the toolbar do, with their shortcuts. An action that
  cannot run now is dimmed with the reason, and Enter on it says why.
- **Objects in the scene**, by name. Choosing one selects it and shows the Hierarchy.
- **Files** of the project (not hidden folders, `build`, `node_modules`, `dist` or `export`). Choosing one opens it in
  its panel, or shows it in the Project panel when no panel edits it.

The last row is **Ask the AI Assistant**: it opens that panel with your text in its box, and nothing is sent until you
press Enter there. Escape empties the field and gives the keyboard back to whoever had it, also a text box of a panel,
with its text and its caret. Each kind shows its 8 best matches. Large projects are searched a part at a time, so typing
does not stall. While the scene changes (a game that runs), the objects found are those of its last whole reading, and it
is read again at most twice a second; choosing one that is gone says so. Nothing is read before you use the field.

## Interface settings

**File > Interface Settings...** (Ctrl+, or Cmd+,) opens the Settings window at its Interface page: the language, the theme (dark, light or as the system), the scale (75 % to 200 %),
names beside icons, reduce motion, whether Play takes the whole window and draw only when needed. They apply at once.
The language, the theme and the scale are yours, the same in every project: they are kept in `editor_interface.json` in your FactorIA
folder (`~/.factoria`; on Windows `%APPDATA%\factoria`). The others are kept in the project's layout file. A wrong value
in either is replaced by the default, with a line in the log. The light theme colours the toolbar, the tabs, the menus
and the fields of the frame; the panels that are not redrawn yet stay dark.

## Language

**Language** on that page (also on the start screen) is the language of the editor's own texts: **System** (the default:
the first of your system's languages the editor has a table for, else English) or one of the languages by its own name.
It changes at once, menus, window titles, open windows and toasts included, without reloading the project. It is kept as
`language` in `editor_interface.json` (`""` or `"system"` for the system's). An agent reads and writes it only as the
rules for your own settings allow.

What the project wrote (names, its windows' texts), what the engine says (errors, logs) and code names are shown as they
are. What goes to disk or to a command result is in English in every language, `editor.ui.*` node ids are the same, and
`editor.ui.list` gives the English names (menu entries, and texts put together with a project's names, can show in
yours). The search fields of Settings and of the menus find an entry by its name in your language or in English. Spanish
covers the menu bar, the start screen and Interface settings; the rest of the editor still shows in English.

## The layout file

Each project has its own layout, in `~/.factoria/layouts/<a name made from the project's folder>.json`: where the panels
are, their sizes, which are open, the interface settings but the language, the theme and the scale, the switches View button > Draw
only when needed, View button > Viewport view and Play > Play takes the whole window, the height of the AI Assistant's
message box and how much of a running game the time bar keeps. It is written a moment after a change and when the editor
closes or another project opens. A damaged file is renamed to `.damaged` and the first start's layout is used.

The first time, the editor takes over from the file earlier versions wrote (`~/.factoria/editor_layout2.ini`) which
panels were open and those switches, not where the panels were; that file is left as it was. What the floating windows and
tables remember is in `~/.factoria/editor_windows.ini`.

## Play in the whole window

With **Play > Play takes the whole window** (on by default) the game fills the window while it runs, with **Pause** and
**Stop** over it (F6 pauses, F5 stops) and the number of script errors when there are any; paused, the time bar is under
them. The layout does not change: Stop brings the panels back. Switched off, the game plays in the Scene panel, the other
panels stay, and Pause and Stop are in the toolbar.

## What is drawn when

The editor draws a frame only when something changes, and sleeps the rest of the time; View button > Draw only when needed turns
that off. A window where nothing moves draws no frame at all (`editor.frames` counts them by cause). The scene is drawn
again only when it can have changed: the pointer moving over a panel redraws the panels and keeps the scene's picture.
The editor's audio device opens at the first sound and closes after a few seconds of silence outside Play.

## The panels

| Panel | What it does |
|---|---|
| Toolbar | The project and the level (` *` while the level has unsaved changes); the gizmo tools **Select**, **Move**, **Turn** and **Size** ([Gizmos](../EDITOR.md#gizmos); the Q W E R keys work too); **Export**; **Play** (**Pause** while the game runs) and, while it runs or is paused, **Stop** and the time bar that takes the game back ([Performance, level generator, review and play sessions](EDITOR_REVIEW.md)). Play is off while the AI edits, and says why. Save, Reload, Validate, Screenshot, Step, Undo and Redo are in the menus. |
| Status line | The scene (while the game runs another one, also the one you edit), frames per second, how many entities, the script errors (a press opens the Console on the errors), Playing or Paused, the size of the game view and its zoom (`1280x720  50%`) and, while playing, the F9 reminder. |
| Hierarchy | The entity tree: select, drag to reparent, right-click for create / duplicate / rename / active / delete, search by name or id, all by keyboard too. |
| Inspector | The selected entity's components, one widget per field, Add Component. |
| Viewport (its tab says **Scene**) | The game as the engine renders it (post-effects of a `PostProcess` included), through the game's camera or the editor's free one ([viewport camera](EDITOR_CAMERA.md)). The sky of a perspective camera, or the `clearColor` of a `lighting: "studio"` one (lights and fog left out), look as in the game. Click an entity to select it: the selection outline shows what you point at; the gizmos move, rotate and scale it ([Gizmos](../EDITOR.md#gizmos)). The status line shows the game size and zoom; Play focuses it, so keys reach the game without a click (unless you are typing in another panel). |
| AI Assistant | The built-in agent: describe what to build or change (see AI_PROVIDERS.md for the providers). |
| Project | The project's files: folder tree, filter, search, thumbnails; drag files onto the Inspector and the Viewport ([Project panel](EDITOR_PANELS.md#project-panel)). |
| Console | The log (each line with the computer's local time `HH:MM:SS.mmm`; hover it for the date, the frame and the seconds since start) and a command line: `name {json}` runs a command, `> code` runs JavaScript, `help` lists commands. Its other tabs are the audio plays and the validation report ([the Console](EDITOR_LOG.md)). |
| Help | (Help menu, F1) one window with two tabs. **Documentation**: the pages built into the editor, with a list of pages, a search over their titles and text (a click on a result opens the page there), back and forward, find in the page (with previous and next) and a **Copy** button on each code block. A link to another page opens it; a web link shows its address with **Open in the browser** and **Copy address**, and nothing opens without that press. It works with no project open too. **Engine Feedback**: the project's `ENGINE_FEEDBACK.json`, what the AI found missing in the engine, as a table with the selected entry's text under it. An entry that is not open moves to `ENGINE_FEEDBACK.archive.json` by itself (when the project opens and when you change its status). Three buttons: **Add feedback** (a form that records an entry), **Send feedback** (shares open entries with the engine developers, [Sharing feedback](EDITOR_ASSISTANT.md#sharing-feedback)) and **Retrospective** (looks back at the project's recorded AI runs, files at most three efficiency entries with one short call of the fast role, and says what it did; it costs a model call, see [Retrospective](../ai-providers/AI_PROVIDERS_EXTENSIONS.md#retrospective)); the table has a share column. A line under the buttons adds up what the open efficiency entries' fixes would save per game. |
| Performance | (Panels > Performance) where the time of a frame goes while the game plays, the editor's own cost apart, and the multiplayer traffic of a session. |
| Devices | (Panels > Devices) the game on a phone, an emulator or a simulator, with saved scripts, scenes and assets sent to it while it runs, and a screenshot button ([Devices](EDITOR_SETUP.md#devices)). |
| Vehicle | (A section of the Inspector for a vehicle or a wheel; Panels > Vehicle goes to it) graphs, wheels, curves, tuning and checks ([Vehicle section](EDITOR_PANELS_WORLD.md#vehicle-section)). |
| Post-processing | (a section of the Inspector for the level's row, a camera or a PostProcess volume; also Panels > Post-processing) the post-processing stack of a camera: every effect in the order it runs with its switch, whether this renderer draws it, its fields and where each value comes from (the camera's own PostProcess or a volume), a button per look (neutral, cinematic, retro, noir, dreamy, vivid, horror, 1bit, handheld4) and **Stack off (A/B)** to compare with the game drawn without post-processing, and your custom passes (drag one onto another to reorder). Edits go through `postprocess.set` / `postprocess.apply_preset` to the camera or to a volume you pick, one undo step each ([docs/rendering/RENDERING_POSTPROCESS.md](../rendering/RENDERING_POSTPROCESS.md), "Reading and changing the stack"). |
| Level generator | (a section of the Inspector, on the level's row and on a Tilemap; Panels > Level generator goes to it) makes a level from a sample you drew, tries other seeds and keeps one ([Level generator](EDITOR_REVIEW.md#level-generator)). |
| Animation | (Panels > Animation, a tab next to Console) the clips of the selected entity's Animator as a dopesheet or curves, with record mode ([Animation panel](EDITOR_ANIMATION.md#animation-panel)). |
| Timeline | (Panels > Timeline, a tab next to Animation) the `*.timeline.json` of the selected entity's `Timeline`: a row per track (property keys, cards, fades, sounds, music, events, commands), a scrubbable playhead that poses the scene without changing it, tabs for the selected key or item, the markers, the curves of a property track and Check; every edit a `timeline.*` command with undo ([Timeline panel](EDITOR_ANIMATION.md#timeline-panel)). |
| Table | (Panels > Table, or a double click on a `*.table.json` in the Project panel) a data table ([DATA_TABLES.md](../DATA_TABLES.md)) as a grid: a column per field with a typed editor in each cell, problems marked at the cell, sort, filters, bulk set, CSV import and export, the column menu, and the files that use the table; every edit is a `data.*` command with undo ([Table panel](EDITOR_PANELS.md#table-panel)). |
| Dialogue | (Panels > Dialogue, docked next to the Console or Animation) one `*.dialogue` file as text: syntax colours, a gutter with the line numbers, a zigzag under every error and warning of the parser and checker with its message after the line (hover for the fix), the nodes and the issues in a side column, Save (also writes the ids of the texts), Fix ids and a question when the file changes on disk under your edits; a flow graph and a preview that plays the buffer; Save and Fix ids are `dialogue.*` commands with undo ([Dialogue panel](EDITOR_PANELS.md#dialogue-panel)). |
| Bone tools | (A section of the Inspector; Panels > Bone tools goes to it) draw a bone chain, bind a sprite, paint weights, drag IK targets ([Bone tools](EDITOR_ANIMATION.md#bone-tools)). |
| Scene settings | (a section of the Inspector while the level's row of the Hierarchy is selected; also Panels > Scene settings) the scene's own settings (`SceneSettings`: sky colours, the sky material and its params, fog, ambient light, gravity, music, colour space) in groups, every change one undo step; with a `TimeOfDay` it also previews the day ([Scene settings](EDITOR_PANELS_WORLD.md#scene-settings-section)). |
| Settings | (Panels > Settings, or File > a settings entry) the settings of the project, this computer and the editor by page, with a search ([The Settings window](EDITOR_SETUP.md#the-settings-window)). Its Graphics page edits `render.graphicsPreset`, `render.upscaler` (mode, quality, sharpness) and `render.dynamicResolution` (enabled, target, scale range) and `render.latency` (mode, boost) and `render.frameGeneration` (mode, minBaseFps), `render.rayTracing` and `render.pathTracer` in `factoria.json`, and, for a retro look, the **Low resolution** group (`render.lowRes`: size, scaling, filter, pixel aspect, HUD) and the **Display screen** group (`render.screen`: none, CRT, LCD, composite, VHS or text, with the settings of the chosen mode), with Save and Revert ([Graphics settings page](EDITOR_PANELS_WORLD.md#graphics-settings-page)). |
| Lightmap | (a section of the Inspector while the level's row is selected; also Panels > Lightmap) bakes the scene's baked lights, its sky, its lit meshes and its light probes into lightmaps on a job thread: the bake options, a progress bar with the phase, Cancel, the pages, texels and probes of the result, a Show probes toggle for the probe gizmo and teaching errors; a finished bake sets `SceneSettings.lightmaps` as one undo step ([Lightmap](EDITOR_PANELS_WORLD.md#lightmap-section)). |
| World map | (a section of the Inspector; Panels > World map goes to it) paints a `*.worldmap.json` (elevation, rainfall, hand sculpt) on its map or on the 3D terrain and rebuilds the target `Terrain` under the brush; a stroke is one Ctrl+Z step through the map's own history, Build and Generate full world (`terrain.from_map`) ask first ([World Map section](EDITOR_PANELS_WORLD.md#world-map-section)). |
| Voxel | (Panels > Voxel, or double click a `*.voxel.json` in the Project panel) edits a voxel document: palette, layers, frames and one Y slice to paint on; every edit is a `voxel.*` command and one Ctrl+Z step ([Voxel panel](EDITOR_MODELING.md#voxel-panel)). |
| Blockout | (Panels > Blockout, or double click a `*.level.json` in the Project panel) edits a greybox level document: brushes, groups, material slots and hollow, mirror, array and clip on the selection; every edit is a `level.*` command and one Ctrl+Z step ([Blockout panel](EDITOR_MODELING.md#blockout-panel)). |
| Terrain tool | (a section of the Inspector for a selected `Terrain`; Panels > Terrain tool arms it) brushes on the selected `Terrain`: sculpt (raise, lower, smooth, flatten), paint a layer, cut and fill holes; radius, strength, falloff, a cursor ring on the ground, `[` `]` for the radius; a stroke is one undo step and Save writes the terrain files ([Terrain tool](EDITOR_PANELS_WORLD.md#terrain-tool)). |
| Model paint | (a section of the Inspector for an entity with a `MeshRenderer`; Panels > Model paint arms it) paints the model of the selected `MeshRenderer` (a `.glb` baked from a model document) in the viewport, with the brush, layers and undo steps of the Model panel ([Painting in the scene](EDITOR_MODELING.md#painting-in-the-scene)). |
| Foliage tool | (a section of the Inspector for a selected `Foliage`; Panels > Foliage tool arms it) a brush on the selected `Foliage`: add or remove instances (Ctrl swaps them), radius, density and mesh, Scatter all and Clear (it asks first), a cursor ring on the terrain; a stroke is one undo step, Esc takes it back ([Foliage tool](EDITOR_FOLIAGE.md#foliage-tool)). |
| Tilemap tool | (a section of the Inspector for a selected `Tilemap`; Panels > Tilemap tool arms it) paints the selected `Tilemap` layer (a map's layers are listed in the section): brush, line, rectangle, flood fill, eraser, picker (Alt+click), stamp and drag-select copy, a terrain brush, a palette of the tileset picture (click a tile, drag a block as a stamp, flips, animated and solid marks), and the `logic` layer with the names of `rules.values`; ghost tiles show the stroke before you release; a stroke is one undo step and Esc takes it back ([Tilemap tool](EDITOR_TILEMAP.md)). |
| Dress-up | (A section of the Inspector for an entity with a `CharacterAppearance`; Panels > Dress-up goes to it) dresses it from its character kit: a row per slot with what it wears (a covered slot says "hidden by <slot>"), a grid of the chosen slot's pieces with their pictures, the colour ramps, the problems of `kit_resolve`, Random (the next seed) and Bake (`kit.compose` to a sheet or a prefab, on a thread); the viewport is the preview and every change is one undo step ([Dress-up section](EDITOR_DRESSUP.md)). |
| Cells | (a section of the Inspector for the level's row, the `StreamedWorld` entity or an entity in a loaded cell; also Panels > Cells) edits the cells of a streamed world in Edit mode, where nothing streams by distance: load the cells around the camera or the ones you pick, see which have unsaved changes (also drawn as a grid in the viewport), unload, select a cell's root, and Save writes only the changed cells (an entity moved across a border goes to the other cell's file) ([Cells section](EDITOR_PANELS_WORLD.md#cells-section)). |
| Graph | (Panels > Graph) the node graph of a material: nodes and links on a canvas, a searchable palette, a live lit preview (param sliders that change only the preview with Set as default, a Compare with the saved version, a compiler error painted on its node), the problems list, Save runs `material.graph.generate` ([Graph panel](EDITOR_PANELS_WORLD.md#graph-panel)). |
