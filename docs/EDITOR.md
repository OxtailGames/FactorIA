# The FactorIA editor

`factoria editor [project]` opens the visual editor (a window of its own, desktop builds). On Windows, `FactorIA-Editor.exe` (next to
`factoria.exe`) opens it with no console window, like any other program; drop a project folder on it to open that
project. Double-clicking `factoria.exe` opens it too, after a console flashes (with no arguments from a terminal,
`factoria` prints its help). The editor is **AI-first**: you do not edit the project by hand. You tell the built-in **AI Assistant**
what to build or change, watch the result in the viewport, and play it. It is a front end for the same
**commands** that the CLI, the MCP server and the AI tools use: it does not have a private way to change a project. Whatever the AI
does, you can also type in the Console (`scene.set_component {...}`) or call over MCP, and the result is the same.

## Pages

The reference is split by topic (every heading keeps its name, so `docs.read editor --heading <name>` finds it on its page):

- [The window](editor/EDITOR_WINDOW.md): The toolbar, the status line, moving and closing panels, the layout file and Play in the whole window.
- [The Console](editor/EDITOR_LOG.md): The log and its command line, the audio plays and the validation report.
- [Viewport camera](editor/EDITOR_CAMERA.md): The free camera of the viewport (pan, zoom, orbit, fly) and `game.screenshot` view.
- [The AI Assistant and feedback](editor/EDITOR_ASSISTANT.md): The AI Assistant panel and the Sharing feedback window.
- [Updates, export, setup, platform settings and project trust](editor/EDITOR_SETUP.md): Updates, exporting, Play on Phone, Devices, setting up the computer, platform settings, the program icon, scene files rebuilt on disk and project trust (the code a project may run).
- [Performance, level generator, review and play sessions](editor/EDITOR_REVIEW.md): The Performance panel, the level generator, the review sheets, play sessions and the time bar that takes a running game back.
- [Project, image, vector, sound and music panels](editor/EDITOR_PANELS.md): The asset panels: project, image, vector, sound and music.
- [Lightmap, terrain, cells, scene settings and graph panels](editor/EDITOR_PANELS_WORLD.md): The world panels.
- [Foliage tool](editor/EDITOR_FOLIAGE.md): The brush that paints and erases the instances of a Foliage.
- [Dress-up](editor/EDITOR_DRESSUP.md): Dressing an entity from a character kit: pieces, ramps, Random and Bake.
- [Voxel and Blockout panels](editor/EDITOR_MODELING.md): The Voxel panel (palette, layers, frames, viewport tools), the Blockout panel (brushes, groups, materials, undo) and painting on a model.
- [Tilemap tool](editor/EDITOR_TILEMAP.md): Painting the tiles and the logic values of a Tilemap layer in the viewport.
- [Model, particles, animation and bone tools](editor/EDITOR_ANIMATION.md): The model, particles and animation panels and the bone tools.
- [Animation graph](editor/EDITOR_ANIMATION_GRAPH.md): The Graph tab: an animation graph as a diagram, edited and watched live.
- [The interface for agents](editor/EDITOR_AGENT_INTERFACE.md): The `editor.ui.*` commands: list, press, type, wait and picture, and what only a person presses.
- [Testing the editor](editor/EDITOR_TESTING.md): The editor autotest: sections, environment variables and how to add a check.

## Opening and creating projects

Without a project the editor starts on the **Open or create a project** dialog (also File > New Project... / Open
Project...). Type a path or press **Browse...** for the system's folder dialog (Windows, macOS; on Linux it needs
`zenity` or `kdialog`): browsing to a project folder opens it at once. New projects go to `<Folder>/<Name>`; Folder
starts at your Documents folder. Recent projects, and projects found in the current folder,
are listed by name under the path (Projects tab); hover one to see its path.

### The My games tab

The dialog's first tab is a wall of tiles, one per project (the recent ones and those found in the current folder; at most 36),
newest first: a picture of where you left the game, its name (from `factoria.json`, else the folder's) and when you last opened
it ("3 days ago"). **Click a tile** to open the project; **Play** on the tile opens it and starts Play once it is loaded (it asks
the usual trust question first when the project needs it, and then does not play). A project whose folder is gone is not shown.
With no projects yet the tab says so and the editor starts on the Projects tab.

The picture is `.factoria/cover.png` (320 x 180) in the project, written by the editor from the last frame of the game when
**Stop** ends a Play, when the project closes (opening another, File > Close) and when the scene is saved (at most once a minute).
A frame that is one flat colour (a black screen before the scene drew) is never written, so it cannot replace a good cover; the
editor does not write one when it quits. Without a cover the tile shows, in order, the project's `icon` (a picture inside the
project folder), the picture that ended the newest session under `.factoria/sessions/`, and a generated tile: the initials of the
name on a colour from the name. A picture that is damaged or over 32 MiB falls to the next one. The pictures are loaded as the
tiles scroll into view (two per frame) and freed when the window closes. `.factoria/` is not part of the project's source: leave
it out of version control (the scaffold's `.gitignore` already does).

### The Examples tab

The dialog's second tab lists the **example games** of the version you have installed: title, what the game shows, the size of
its download, a green "downloaded" mark when its zip is already in the cache, and the docs to read first (hover a row for their
paths). The download carries no examples, so the list comes from the GitHub release of your version, through the same functions as
`project.examples` and `project.create {example}` (docs/CLI.md).

- **Opening the tab** shows the saved copy of the list at once (it only reads the disk) and refreshes it on a worker thread, so a
  slow or missing connection never freezes the window. A refresh that fails keeps the saved list and says why in a banner with
  **Retry**; with no saved copy (first run, offline) the tab shows the error, what to do and **Retry**. Closing the dialog cancels
  a refresh still running and ignores whatever it brings; the list is read again the next time the tab opens. The tab is never
  loaded while you stay on the Projects tab.
- **Create**: click a row, then give the **Name** (the new folder, proposed from the example's name: `block-push`, or
  `block-push-2` when that folder is not empty) and the **Folder** (the same one New project uses, Documents at first), and press
  **Create project**. The project is made in `<folder>/<name>` on a worker thread with a progress line and **Cancel** (which stops
  the download and leaves nothing); the download is checked against the release's size and SHA-256 before it is unpacked, and a
  failure shows its message and hint under the button and leaves no folder behind. On success the project opens, as it does from
  New project. A folder that exists and is not empty is refused before anything is downloaded.

The projects of the Projects tab no longer include a `~/FactorIA/examples` folder (no package creates one): a clone of the
repository still lists its `examples/` when the editor starts in it.

The recent list (up to 24, most recent first; File > Recent Projects shows the first 10) lives in `~/.factoria/editor_recent.json`, outside the engine's install
folder, so it survives updates and reinstalls. The editor reads it once when it starts, even when it starts straight on
a project (`factoria editor <dir>`, the restart after an update). Every time a project opens, the editor re-reads the
file, puts that project first and writes the merge, so it never drops entries it did not show and two editors open at
once do not erase each other's history. Paths are compared normalised (absolute, no trailing slash), so one project is
listed once. A project whose folder has no `factoria.json` any more (deleted, or on a drive that is not mounted) is
hidden from the dialog and from File > Recent Projects but stays in the file, and shows again when the folder comes back.
When the list is full, such missing projects are the first to go, so they never push out projects that are still
there. Otherwise only **Delete...** in the dialog removes a project from the list. The file stays a plain array of paths, so an older
editor still reads it; when each project was last opened is kept next to it in `editor_recent_times.json` (path to seconds), which an
older editor ignores. The autotest never reads or writes either file.

The window title names the engine version and the open project, `FactorIA 0.1.3 — My Game` (just `FactorIA 0.1.3` on
the Open or create a project dialog). The version is the one `factoria version` prints; the right end of the menu bar
shows it too on Windows and Linux (`FactorIA 0.8.1`; hover it for the build fingerprint), and on macOS **FactorIA > About
FactorIA** shows it with the build fingerprint.

## Unsaved work

Work that is only in memory: the scene (with terrain edits and changed streaming cells), an open dialogue, the open world
map, a Graph material, the platform settings and the graphics settings. Closing the editor and switching to another project or to the welcome
screen (My games, File > Recent Projects, Open, Create project) ask once, in an **Unsaved changes** window that lists each
of them:

- On closing: **Save and quit**, **Discard and quit** or **Cancel**.
- On a switch: **Save and open**, **Discard and open** or **Cancel** (the open project and its work stay as they are).

A save that fails keeps the editor on the open project with the work intact, and a message says why (a Graph material that
changed on disk, or whose snippet was edited by hand, is saved from the Graph panel, which asks about it; graphics settings
that factoria.json cannot take are fixed or reverted on the Graphics page of the Settings window). Create project
writes the new project's folder before the question, so it is there after Cancel.

In Edit mode, `scene.load` and `scene.reload` run by the AI, an MCP client or the Console are refused while the scene has
unsaved changes: the error names the scene and says to run `scene.save` first or to pass `"discardUnsaved": true`, which
drops them. So are `scene.import_ascii` and `scene.ascii_edit` when the file they would write is the open scene's: they
reload it (after `discardUnsaved`, Ctrl+Z still brings back what was on screen; an import a script makes is on screen when
the script's call ends). Changed streaming cells are written by the editor's Save (Ctrl+S), not by `scene.save`.

A script's own `scene.load()` and `scene.reload()` (`script.eval`, a `>` line of the Console) are asked the same way: over
unsaved work, also work the script itself did before the load, the scene does not change and the call fails with the same
error; otherwise the scene changes when the call ends. An async `scene.load` switches in a later simulated frame (in Edit
mode, a `game.step`); if the scene has changed with unsaved work meanwhile, it is dropped and the Console says so.

`project.test` in Edit mode leaves the editor as it was: the scene on screen, its unsaved mark and its Undo and Redo steps.
The tests run on the files on disk, and the result has a `note` saying so when the scene has unsaved changes.

While the game runs, the edited scene waits for Stop with its path, unsaved mark and undo steps, also when the game goes to
another scene (the status bar then shows both). `scene.reload` and `scene.save` without a path mean the scene the game is in,
and `scene.save` refuses to write another scene of the game over the edited one.

## The menu bar

On **Windows and Linux** the menus (File, Edit, Play, AI, Help) are a bar at the top of the editor window, with a
clickable **Export Game** item after Help and the engine version at the right end.

On **macOS** they are in the Mac's own menu bar at the top of the screen, like any Mac app, and the window has no bar of
its own:

- **FactorIA** (the app menu): **About FactorIA** (the engine version and the build fingerprint), **Settings...**
  (Cmd+, opens Interface Settings), Services, **Hide FactorIA** (Cmd+H), Hide Others, Show All and **Quit FactorIA** (Cmd+Q;
  the unsaved-changes dialog still asks). Quit is not in File on a Mac.
- **File, Edit, Play, AI** and **Help** have the same items as on the other systems. **Export** is a menu of its own
  (a system menu bar cannot hold a clickable item) with **Export Game...** (Cmd+E). **Window** (Minimize Cmd+M, Zoom) comes
  before Help. The version text of the in-window bar is not there: About and the window title show it.
- Shortcuts are the Mac's: Cmd+S saves the scene, Cmd+Z undoes, Cmd+Shift+Z redoes (Ctrl+S, Ctrl+Z and Ctrl+Y on the
  other systems). They work with the menus closed, and while a text box (the AI message, a name in the Inspector) has the
  keyboard they go to the box instead, so Cmd+Z undoes your typing and not the scene.
- **Cmd+K** (Ctrl+K) goes to the field at the bottom, from wherever the keyboard is (Escape gives the keyboard back,
  also to a panel's text box), and **Cmd+,** (Ctrl+,) opens the
  interface settings ([The window](editor/EDITOR_WINDOW.md#the-field-at-the-bottom)).
- **Copy, Cut and Paste of entities have no key shown in the system menu**: binding Cmd+C there would take the key from
  the Animation panel and the other panels that use it. The keys work all the same while the Hierarchy or the Viewport has
  the keyboard (see "Copy, cut, paste and duplicate"); hovering the item says so.
- A click on a menu item does its work at the start of the next editor frame, never inside the system's menu event.
  Hovering an item shows the same tooltips as the in-window bar. **Open Scene** and **Recent Projects** are read only
  when you open them.

`FA_EDITOR_NATIVE_MENU=0` makes the macOS editor draw the in-window bar instead, as on the other systems (the editor
autotest does this by itself: it clicks the bar with injected mouse events).

## Play, undo and view switches

Play snapshots the scene and runs the game; Stop restores the snapshot, so edits made while playing are temporary. For that
reason the AI works in edit mode only: while the game runs (Play or Pause) its Run button is disabled ("game running: Stop it
to send"), and while it is working Play and Step are disabled until it finishes or you press Stop in the AI panel. The Console
still runs commands during play, to inspect or poke the running game. Ctrl+Z / Ctrl+Y
(and the Edit menu) undo and redo scene edits: the ones made by the AI and by commands typed in the Console. Undo does
not touch files; to take back a whole AI run, scripts included, use Revert ([Revert an AI run](editor/EDITOR_ASSISTANT.md#revert-an-ai-run)). View button >
Show navmesh draws the walkable cells of every NavMesh3D (green; red where a moving obstacle blocks; blue on a walkable moving body, Collider3D.navWalkable) and its off-mesh links (NavLink3D: a yellow line, with an arrowhead when one-way) (docs/NAVIGATION.md). View button > Show light probes draws the probes of every LightProbeGroup (a sphere coloured by the light it baked, grey before a bake or after the group was edited, a red cross inside geometry); the Lightmap section's Show probes is the same switch ([Lightmap](editor/EDITOR_PANELS_WORLD.md#lightmap-section)). A selected RealtimeGI draws the box its probes fill (green) and a marker per probe (a filled green dot once captured, a grey ring while it waits for its first capture; at most 2048, a stride beyond that); probes inside geometry are not marked, `render.gi_grid` lists them. Show colliders and Selection overlay toggle the collider boxes (and the outline of every `SoftBody2D`) and the selection outline. Show joints draws every 3D joint ([3D joints](#3d-joints)). Billboards: [picking](editor/EDITOR_PANELS_WORLD.md#billboards-in-the-viewport). View button > Viewport view picks which of the renderer's views the viewport draws: Lit (the normal picture) or one of its debug views (depth, normals, ambient occlusion, shadow cascades, occlusion culling, motion vectors, albedo, roughness and metalness, overdraw, shading cost, texel density, software rays; the list is `debug_view_infos()` in `fa/render/renderer.h`, the same names `render.debug_view` takes). The menu has no shortcuts. A bottom-left label names the view ("View: Overdraw") and says so when the counting views run on the RGBA8 fallback, where a pixel's count stops at 31 (or at 8 texels per pixel for texel density). The view applies while the scene is being edited; Play and Pause show the game's own picture and Stop applies the choice again. It never reaches a screenshot, a thumbnail, a play mark or an export: File > Save Screenshot, `game.screenshot` and the rest draw their own frame, which is Lit. The menu calls no command: it sets the editor's own choice, applied around the editor's frame only. An AI that wants the view in a capture sets `render.debug_view`, which sets the renderer's own view for every frame (the label then shows it too); the menu's choice stays as it was. The choice is kept in the project's [layout file](editor/EDITOR_WINDOW.md#the-layout-file) and survives a restart. Views that need a 3D camera (depth, normals, ambient occlusion, cascades, occlusion culling, motion vectors, albedo, roughness and metalness) paint nothing in a scene that only has 2D items; overdraw, cost and texel density count 2D quads as well ([Overdraw, cost and texel density](rendering/RENDERING_PASSES.md)). With a 2D camera, Selection overlay also draws the bones of the selection (docs/ANIMATION.md, "Bones and IK"): a thin kite from the origin to the tip of every `Bone2D` on the selected entity and below it, and of the bones a selected sprite's `SpriteSkin` names; the selected bone itself is yellow, the rest cyan. The overlay only shows them; moving them is done with the Transform gizmos or the Inspector, and drawing, binding and weight painting are in the Inspector's Bone tools section ([Bone tools](editor/EDITOR_ANIMATION.md#bone-tools)). View button > Animate effects in edit view (on by default) moves SpriteFx's wave, wobble, glitch, hologram and wind effects on the editor's own clock, so a screenshot of the edit view shows them at that clock's time (it differs from one capture to the next); with it off they are drawn at time 0, deterministic. A running Inspector preview of a UiMotion or a Text reveal stops before any command that is not read-only or that starts with `scene.`, `entity.` or `prefab.` (a connected agent's commands, an Inspector edit); see [Previews in the Inspector](editor/EDITOR_ANIMATION.md#previews-in-the-inspector-uimotion-text-reveal-spritefx).

**Materials and textures reload live.** The editor watches `materials/`, `shaders/` and `assets/` for the files the renderer
rebuilds in place: a `*.material.json`, a shader snippet (`*.surface.glsl`, which reloads every material that uses it), a
texture, font or model. Save one (the AI with its file tools, or you in your own editor) and the viewport shows it within
a fraction of a second, in edit mode and while the game runs; nothing reloads or resets, and Undo is not involved (these are
files, not scene edits). Scenes, scripts and string tables are not watched by the editor: it manages them itself (File >
Reload Scene, Save, and what the AI's commands change). A broken snippet keeps drawing the last version that compiled
and logs ONE error with `file:line` and the quoted line, once per save: it shows in the Console and in `game.logs` /
`game.state` (`recentLogs`), where the AI reads it, and `renderStats.materialFallbacks` lists a material that never
compiled (it is drawn magenta). Changing a material's `materialParams` is a scene edit like any other: it is undoable.
Compiling a snippet needs sokol-shdc: the factoria downloads carry it next to `factoria`; a factoria built from source
gets it with `factoria setup shaders` ([SHADERS.md](SHADERS.md)). The
[Inspector](#hierarchy-and-inspector) edits a MeshRenderer's `material` and `materialParams` and shows a build error under
the material field.

## Undo entries

Ctrl/Cmd+Z and Ctrl/Cmd+Shift+Z (and the Edit menu) walk two stacks of steps, at most 100 each and 256 MB of memory
in all (the oldest steps go first). A step is one of three kinds:

- **Command steps** hold two short lists of commands: what Redo runs and what Undo runs (the inverse, built from the scene just
  before the edit). They store no copy of the scene, so a hundred of them cost less than one copy of a big scene. These edits are
  command steps: an Inspector field (typing, dragging, a checkbox, a color, a material param, an animator clip), a rename or the
  active box in the Hierarchy, a Transform gizmo drag (one entity or a group), adding a component and removing one from the
  Inspector, and the structural edits: creating an entity (`scene.spawn`, also from the Project panel's drops), deleting one or
  a multi-selection, Duplicate, Cut and Paste (`scene.paste_entities`), dragging an entity onto another parent
  (`scene.set_parent`), creating a bone chain (`bones.create`), saving an entity as a prefab by dropping it on a folder of
  the Project panel (Undo deletes the file, unless it changed since), and a terrain edit (a brush stroke or
  `terrain.sculpt|paint|holes|generate` from the Console, the AI or MCP: `terrain.undo` / `terrain.redo`,
  [Terrain tool](editor/EDITOR_PANELS_WORLD.md#terrain-tool)). Tile edits are command steps too: `tilemap.set_tile`, `set_tiles`, `fill`, `stamp`, `paint_terrain` and `retile` (the tiles or the logic layer). Undo is ONE `tilemap.set_tiles` with the old value of every cell the edit changed (the neighbours a `paint_terrain` re-tiled too), so a 256x256 fill needs no copy of the scene; Redo runs the call again. `tilemap.apply_rules` is not covered yet. Undo of a set sets the old value of exactly the fields the edit
  named (a component the entity did not have is removed again), and Undo of a removed component adds it back with every field it
  had. Undo of a destroy pastes the entity back with its components and its whole subtree under the SAME ids, in the same parent
  and at the same sibling index, with the references that pointed at it from outside the subtree (a Joint, a UI target) set
  again, and a prefab instance comes back linked to its prefab with its overrides (`prefab.overrides` shows the same ones).
  Undo of a spawn or a paste destroys the created entities, and Redo creates them again with the same ids. Undo of a
  reparent puts the old parent, the old index and the exact old local Transform back (not a recomputed one), so a widget that
  was nudged inside a layout Panel returns with its nudge and the layout pass recomputes the slot. One drag, or a value typed over
  a moment, is ONE step: the same edit within 0.8 s replaces the newest step's Redo and keeps its Undo, so Undo goes back to the
  value before the drag. An edit that several entities share (a field of a multi-selection, a group drag, deleting or reparenting
  a selection, Paste of several entities) is still one step. The Console and the AI panel go through the same path: a command
  that has an inverse is a command step. A step is applied whole or not at all: when one of its commands fails, the scene is put
  back as it was, the step is dropped and a toast names the command and its message. One exception: the order of the top-level
  entities is the order they were created in (it is the order of `entities[]` in the scene file, and it decides which of
  two top-level entities that tie in layer or depth is drawn first), and commands can only create an entity last. So
  deleting a top-level entity that has other top-level entities after it is a snapshot step; deleting the last one, or a
  child at any depth, is a command step. A subtree deeper than 64 levels is a snapshot step too (Undo pastes the entity
  back, and a paste refuses text nested deeper). A multi-selection delete is one step of one kind: a snapshot as soon as one of
  its entities needs it. Moving an entity under another parent and back keeps its place, so a reparent is always a command
  step; one that changes nothing (to the parent and place the entity already has) is no step at all.
  Known limits: (1) an entity that Undo brings back goes to the end of the component pools, so two entities that tie in
  drawing order (same Sprite layer and y) can swap which one is drawn first in the edit view until the next Play or reload; the
  scene file keeps its order. (2) Several commands under ONE key (the Console's lines of one frame, one AI call) are one step
  when the first of them takes a snapshot, but two steps when a command step comes first and a snapshot step after it: undo
  them one after the other. Only the Hierarchy picks the kind for a whole selection.
- **Snapshot steps** hold the whole scene. What is left takes one because its change is too large or is not a scene edit
  through a command with an inverse: deleting a top-level entity that is not the last one (see above); `scene.import_ascii` (the Level generator's Keep) and `scene.ascii_edit`, which
  replace many entities at once; `script.eval` (the Console's `>` line), whose effect cannot be known; `prefab.revert` and
  `prefab.apply`, which rewrite instances or the prefab file; `skin.*` weight edits (bone tools painting weights and
  auto-weights) and other commands without an inverse; asset file commands of the Project panel (`fs.*`,
  `assets.regenerate`); and an AI revert (it restores the scene the AI started from). Animation clip edits are document steps
  of the clip (`$clip`), not scene snapshots. A snapshot step and a command step never merge into each other, even with the
  same key.
- **Document steps** belong to a panel (clip, image, drawing, sound, effect, song, model, timeline, dialogue); the panel undoes them.

Both stacks are cleared when another scene is opened or reloaded. Play and Stop keep them: the entities keep their ids. Undo and Redo
are off while the game runs (Play, Pause): edits then change the running game, add no step and are lost on Stop. A refused edit
adds no step and keeps the Redo list. While an animation is posed, the step is built from the rest values, not the pose, and Undo
and Redo put the pose off and on again around the step.

## Gizmos

Select an entity and drag handles in the Viewport to move, rotate or scale it. The toolbar has a button for each
mode (tooltips name the key); the keys work while the Viewport is hovered or focused and no text box has the
keyboard:

| Mode | Key | Handles |
| --- | --- | --- |
| Select | Q | None: a click selects, as always. |
| Move | W (default) | One arrow per WORLD axis (X red, Y green, Z blue only with a perspective camera) and a square at the centre that moves freely (2D: the XY plane; 3D: the plane facing the camera). |
| Rotate | E | 2D (orthographic camera, or a screen-space entity): one ring around Z. 3D: three rings around the entity's LOCAL axes. |
| Scale | R | One handle per LOCAL axis ending in a box, and a centre box for uniform scale. A factor never goes below 0.01, so a drag cannot reach 0 or flip the sign. |

A click on a handle starts a drag and does not change the selection; a click anywhere else selects as before. Handles keep
their size in screen pixels at any zoom and light up under the mouse. **Hold Ctrl (Cmd on macOS) while dragging to snap the value**: move to
whole world units with an orthographic camera and 0.25 with a perspective one, rotate to 15 degrees, scale to 0.1.
**Esc while dragging** puts the start value back and leaves no Undo step. They work for 2D and 3D scenes and for screen-space
(HUD) entities, whose values are design pixels. The gizmo works in world space and writes the entity's LOCAL values, so a
child of a rotated or scaled parent follows the mouse.

Every change is a `scene.set_component` call on `Transform` through the same path as the Inspector: one drag is ONE Undo
step, the scene is marked dirty, Save writes the values, and a value the command refuses stops the drag and shows the
message. Handles are drawn while the game is in edit mode or paused (a paused drag edits the running game, adds no Undo
step and is lost on Stop, like the Inspector); while the game plays there are none, because the input goes to the game.
Not here yet: panning or zooming the view independently of the game camera, a local/world
axis switch. With several entities selected the gizmo moves, rotates or scales all of them about the primary
([Selecting things](#selecting-things)).

### 3D joints

The Viewport draws a `Joint3D` when its entity, or the body it connects, is selected (View button > Show joints: all of them),
also while the game plays. A dot marks `anchor`, a ring the other end, with a line between. A hinge shows its axis, the
arc from `lowerLimit` to `upperLimit` (a circle without limits) and the present angle in white; a ball the cone of
`swingLimit` and `swingLimit2` and a fan for a limited twist; a slider its rail and stops; a distance joint its shortest
and longest, or its length. A sixDof joint shows each translation and rotation that is not locked, about its own axes: a
limited one as a stretch with its stops or a sector between its limits, a free one as a thin line or circle. In white,
where the joint is along each translation and the twist, and the present Z axis; its limits have no handles. A joint with a problem is drawn in
the warning colour.

With the joint's entity or connected body as the primary selection, in edit mode or paused, drag the points: `anchor`,
`connectedAnchor` (distance joints, or with `autoAnchor` off; otherwise it follows `anchor`), a hinge's limits and a
slider's stops (with `useLimits`) and a cone's opening (a swing limit below 180; a second one once `swingLimit2` is
set). The value shows while dragging; Ctrl (Cmd) snaps to 15 degrees or 0.25 m, Esc cancels, and undo works as for the
gizmos. A joint handle wins over a gizmo handle under it, but an anchor on the centre square of Move or Scale leaves it
to the gizmo (Q drags it). Moving an anchor makes the present pose the joint's new zero; moving a limit keeps it.

**Who owns the viewport's clicks.** The transform gizmos are the default. A tool that owns the clicks while it is on takes
them from the gizmos (the handles are hidden and cannot be grabbed meanwhile): the bone tools, then the terrain, foliage and
tilemap brushes, then the **spline tool** (Panels > Spline tool, a [section of the Inspector](editor/EDITOR_PANELS_WORLD.md#spline-tool)). The spline tool
is on while "Edit points in the viewport" is ticked, the Inspector is shown and the selected entity has a `Spline`; **P** turns it
off and on with the mouse over the viewport, and **W, E, R or Q** turn it off so the gizmos move the whole entity (the same
key then sets the gizmo mode). With nothing selected, or an entity with no `Spline`, the gizmos work as always. The
**soft body tool** (Panels > Soft body tool, a section of the Inspector: the points of a `SoftBody2D`'s outline) takes and
gives back the viewport the same way ([In the editor](SOFT_BODIES_2D.md#in-the-editor)).

## Hierarchy and Inspector

Hand editing uses the commands the AI uses (`scene.set_component`, `scene.set_parent`, `scene.spawn`, `scene.destroy`...), so
every change is an Undo step (a drag is one step), marks the scene dirty, and Save writes it to the scene file. Both panels
are open at the first start; the **Panels** button opens them again.

**Hierarchy.** Roots and children with their names and ids. Click an entity to select it (the viewport outline follows,
and a click in the viewport scrolls the tree to the entity). Drag an entity onto another to make it a child
(`scene.set_parent`: it keeps its place on screen) or onto the empty space under the tree to make it a root; a cycle is
refused with the reason. Right-click: Create empty child, Create soft body
(jelly, slime, balloon or tyre, also in the menu of the empty space), Create interaction (an XR player, things to
take, sockets and levers: docs/XR_INTERACTION.md; the Scene view shows attach points and socket reach), Create world
panel (with size handles in the viewport: [UI in the world](UI_WORLD.md#in-the-editor)), Duplicate (the entity and its children get new ids), Copy, Cut,
Paste (see "Copy, cut, paste and duplicate"), Rename (in the row itself, also F2; Enter keeps the new name, Esc leaves the
old one), Active, Attach to bone, Move to the top level, Delete (also the Del key). **+** and the right-click menu of the empty space create a
top-level entity; that menu also makes a geometry cache. The search box keeps the entities whose name or id contains every
word typed, as a flat list in the order they were made. While the game plays, the panel reads new, moved and renamed
entities at most 10 times a second. The keyboard moves through the rows: the arrows (Left and Right
close and open a row), Shift to select a range, typing the start of a name to jump to it (not while the pointer is over the viewport: W, E and R are the gizmos' there), Shift+F10 for the row menu. A
press on a floating window takes the keyboard from the tree. Del (Backspace on macOS) deletes the selected entities,
except while a viewport tool holds something and the pointer is over the viewport: with a spline point or a soft body
point picked, the key removes that point and the entities stay, and while a level polygon is being drawn Backspace takes
back its last corner. While a text field has the keyboard, no shortcut of the editor or of a tool acts. Only
the rows on screen are built, so a scene of 100,000 entities scrolls like a small one; there a search fills in over a few
frames.

**Inspector.** The header has the entity's active box, name, tags (separated by commas) and id; a parent is a link that
selects it. **Search fields** keeps the components and fields whose name or documentation has the text. Below, one section
per component: a click on its name folds it (it stays folded for the other entities while the editor is open; hover it for
the component's description). **Component actions** (the button beside the name, or a right click on the name) has Reset to
defaults, Copy values, Paste values and Remove, and the x removes it too; Transform and EntityInfo stay. Components come in
a fixed order and cannot be moved.

One row per field, built from reflection, drawn by the kind of its value: a check box, a number that is dragged sideways or
clicked to type it (arithmetic such as `12*3` works; the field's range limits the drag and the arrow keys), eight toggles
(layers 0 to 7, lit = in the mask) with the number under them for every `lightLayers` mask (Sprite, Shape2D, Tilemap,
Light2D, ShadowCaster2D; a click flips one bit and keeps the others, also of each entity of a multi-selection; the number
reaches layers 8 to 31 and -1 for all), one number per part of a vector, a colour picker, curve and gradient editors, and a
list for enums. A file field takes a typed path, a file dropped from the Project panel (only files of its type) or one
picked from its list; the button beside it shows the file in the Files panel (the Project panel). An entity field takes an entity dropped from
the Hierarchy or one picked from the list, **None** clears it, and the button beside it selects that entity. Lists of 10 or
more have a search field. A list or map field is rows that are added and removed, and a list's rows are reordered with their
arrows or by dragging one onto another; above 24 entries they scroll in a box of 8, only the rows on screen are built, and
a long array is read by those rows alone (at most 10 times a second while the game plays), so a 512x512 `Tilemap` costs what
a small one does. Changing one element of a long array writes that element alone (`scene.set_element`, which the Console and
the AI can use too); adding, removing or moving one writes the list again. **Add** makes an element of the kind the field
holds, or of the kind of the last one; a map, and an empty list of free values, ask which (number, text, yes/no, list or
object). The menu of a free-form list or map (`Script.props`...) has **Edit as JSON**: a text box that is applied when you
leave it and refuses invalid JSON, showing the parse error (a list of more than 512 elements is edited by its rows only).

A row far from the part of the panel in sight is drawn as its name alone, so the panel costs what it shows however
many components an entity has. The row is whole again when it comes near the view or takes the keyboard, and `editor.ui.*`
lists it, reads its value, sets it and presses it as any other.

Hover a name for the field's doc string and range. Tab
and Shift+Tab move through the fields, Enter keeps what was typed and Esc gives back the old value. A drag, a colour picking
or a text typed until Enter is ONE Undo step, and a value that did not change makes none. Read-only fields (the entity id)
are disabled and runtime-only state is not shown. A value the command refuses (a typed number outside the range) changes
nothing and its message shows under the field. **Add Component** is a search by name over the components the entity lacks,
grouped by category, with the ones added before first. With several entities selected the Inspector shows what they share
([Selecting things](#selecting-things)).

**MeshRenderer.** `material` is a file list of `*.material.json`. `materialParams` is typed by the material's `material.info`:
one row per param (a number with its `min`/`max`, a vector, a colour picker), a mark and a **Reset** button when this entity
overrides the default (written with `scene.set_component` and `merge: true`). Under the material field a material that does
not compile shows its error with the snippet's file and line; it disappears when the material builds again. Texture params
of a material are not editable here yet (use the Console or the AI). **Render cost** under the fields says what the entity's material costs the renderer
(the answer of `render.material_cost`, asked about twice a second, never computed by the editor): a summary line ("transmission (+6 passes); 6 extra passes
in all") and the active features, each with its note as a tooltip. [Transmission and the cost view](rendering/RENDERING_TRANSMISSION.md).

**Physical value...** (in the MeshRenderer and Light sections) lists the presets of `material.presets` by family. Picking
one writes `color` (keeping its alpha), `metallic`, `roughness`, `ior` and `transmission`, or a light's `color` and
`intensity`, to every selected entity as one Undo step. A model file (`.glb`, `.gltf`, `.model.json`) keeps its own metallic and roughness:
the color only tints it. [Physical values](SHADERS.md#physical-values).

**Prefab instances.** An entity a prefab file made (a scene entry with `prefab`, `scene.spawn {prefab}`, a prefab dropped on the
viewport) shows its prefab under its name: the path, and `Part of prefab <path> (<root id>)` for something below the root. The
Inspector asks `prefab.overrides` for it and marks what differs from the file: an overridden field has a dot (hover its
name: the prefab's value is in the tooltip), a component header says `(N overridden)` or `(added to the instance)`, and a line
under the name counts the overrides. Where the instance stands (the root's `Transform.position`) is never an override.
Everything below goes through the commands, so the Console and the AI can do the same:

- **Revert to prefab** (right-click an overridden field's name, or the menu key with the name focused; a component's
  **Component actions** for the whole component; **Revert all**
  in the instance's header for everything of the selected entity and below, added components and children included) calls
  `prefab.revert`. It is one Undo step, and all or nothing: when one part cannot be put back, none is. A component the
  instance removed is not drawn (the entity no longer has it): the header names it (`Removed from the prefab: ...`) and Revert
  all gives it back.
- **Apply to prefab** (the same menus; **Apply all** asks first) calls `prefab.apply`: the value is written into the prefab
  file, which keeps its own structure (nested prefabs and the parts you did not touch stay) but is written back in the
  engine's own JSON layout, like a saved scene (its indentation and line endings are normalized, so the first Apply of a
  hand-formatted file changes every line), and every other instance of that
  prefab in the open scene gets the same change, except where it overrides that very value. Apply looks at every instance of
  the prefab in the scene, so it takes longer with hundreds. A child you added under an
  instance becomes a part of the prefab (and of every other instance). Undo puts the open scene back, not the prefab file
  (use version control for that), and the editor says so when you do it: after the Undo the instances show the difference
  against the file as overrides, so Revert them or Apply again. A component the instance removed is deleted from the prefab
  file (and from the other instances, even from one that overrides some of its fields: the toast and the command's `notes` name
  it); a prefab child the instance removed cannot be listed (the children are paired by position, so the rest would be
  matched with the wrong parts), so such an instance is refused, like one with a child added under a part of the prefab, with
  the reason; a read-only prefab file is refused too, and `prefab.overrides` marks what the file has no place for
  (`applyBlocked`). Apply is greyed out while the game plays (the running game's values are not the scene's, and the file is
  written for good), with the reason in its tooltip; Revert stays. Instances of the prefab that sit inside another prefab are
  updated after `scene.reload`.

**While the game plays** both panels edit the running game; an orange note says the edits are lost on Stop (and they add no
Undo step). The Inspector reads the running values at most 10 times a second and never writes over the field you are
editing.

## Selecting things

Clicking in the viewport selects the entity under the cursor; the selection is how you point at something ("make this one bigger").
An entity with a `Spline` has no mesh to hit, so a click within about 7 screen pixels of its curve selects it (in 3D a mesh in
front of the curve keeps the click; in 2D the curve wins over the sprites under it).
A `SoftBody2D` is selected by a click inside its outline.

Inside the editor the selection is a set (`tools/editor/src/selection.h`): an ordered list of entity ids (the `World::id_of` strings,
so it survives an undo or a scene load) and one primary, the id selected last. `Editor::selected()` and `selected_id()` are the
primary, so everything that works on one entity (the Inspector, the gizmos, the AI's "this") is unchanged; `Editor::selection()` is
the set. The set has `replace`, `add`, `toggle` (Ctrl-click), `range` (Shift-click, over the ids in the order the Hierarchy
lists them), `remove`, `clear` and `prune`. `Editor::selection()` prunes the set (it drops the ids whose entity no longer
exists) only in Edit: while the game plays or is paused it destroys and loads entities that come back on Stop, so the set keeps
its ids and every reader skips one that is gone (`selected()` is empty when the primary is). Code that only draws uses
`selection_peek()`, which reads without changing it. Ctrl+click on the primary removes it and the last id left becomes the
primary (the removed row stays the anchor of the next Shift click). Copy and paste build on this set (M98.7).

**Selecting several entities** (Ctrl is Cmd on macOS):

- **Hierarchy:** a click selects one row; **Ctrl+click** toggles a row; **Shift+click** selects the rows from the last row
  clicked without Shift to this one, in the order the tree shows them (rows hidden inside a collapsed parent are not in that
  order); **Ctrl+Shift+click** adds that range. Selected rows are highlighted and, of several, the primary is in bold. Right-click on
  a row that is not selected selects it; on a selected row it keeps the selection. A click on empty space clears the selection
  (not with Ctrl or Shift held). Dragging a selected row drags the whole selection (the preview says "N entities"): the
  entities keep their order, and one whose ancestor is also selected is skipped because it moves with that ancestor.
  **Duplicate (N)** and **Delete (N)** in the right-click menu, and the Del key, act on the whole selection and are ONE Undo
  step each (the children of a selected entity are copied or deleted with it, once). The copy of the primary becomes the
  primary.
  Copy, Cut and Paste work on the whole selection too (next section).
- **Viewport:** a click selects the entity under the cursor; **Ctrl+click** toggles it, **Shift+click** adds it. Dragging
  on empty space draws a **marquee**: it selects the entities whose outline (the picked bounds below) it covers completely
  (a 3D mesh with a corner of its box behind the camera is never covered: that corner has no place on the screen; with
  several cameras on the screen, the camera under the centre of the marquee decides what is drawn and what is behind it)
  and replaces the selection; with **Shift** it adds them, with **Ctrl** it toggles each. A plain click on empty space clears
  the selection. Every selected entity is outlined: the primary in yellow, the others in orange.
- **Gizmos:** the handles sit at the primary's world position, which is the pivot (there is no other pivot setting). Move,
  rotate and scale apply to every selected entity relative to that pivot, as ONE Undo step: move shifts all by the same world
  offset, rotate turns their positions about the pivot and their own rotation by the same angle, scale scales their offsets
  from the pivot and their own scale by the same factor. An entity whose ancestor is also selected is skipped, since it
  follows that ancestor. Esc puts every entity back. While the animation recorder is on, a multi-selection has no handles
  (a clip key belongs to one entity). A selection that mixes screen-space (HUD) entities, which move in design pixels, with
  world entities has no handles either (one offset cannot mean both), and a toast says so; edit their Transform in the
  Inspector.
- **Inspector:** the header reads "N entities" and shows the components EVERY selected entity has. A field with the same
  value everywhere shows it; one that differs shows "—". Editing a field writes it to all the entities as ONE Undo step and
  leaves their other fields as they are (editing `rotation` keeps each entity's own `position`). Free-form JSON and
  `materialParams` that differ between the entities cannot be edited in this mode. A component only some of the entities have
  is listed as not shared and is not editable. **Add Component** lists the components at least one entity lacks, with
  "(k of N)", and adds the component to every selected entity that lacks it (one Undo step); the x of a header removes the
  component from all of them. A field is written to all of them by one `scene.set_components` call: when one entity
  refuses the value none changes, and the message says so. Where the entities are written one at a time (an array element,
  Add Component, the x of a header, or a field while the Animation panel records), the ones before a refusal keep the
  change (still one Undo step) and the message says "Changed k of N entities". In a number that
  differs ("—") typing the primary's own value writes it to all the entities once you press Enter, or leave the box (Tab, a
  click outside) after changing its text; Esc leaves every value as it was.
- **AI Assistant:** "this" and "it" mean the primary; the context names it and lists the ids of the others (the first 20,
  `scene.list_entities` has the rest), and "these" and "them" mean all of them. No command or flag changed: commands still
  take entity ids.

## Copy, cut, paste and duplicate

**Edit > Copy / Cut / Paste / Duplicate** and the Hierarchy row menu act on the selected entities. The keys are **Ctrl+C**,
**Ctrl+X**, **Ctrl+V** (Cmd on macOS) while the **Hierarchy** or the **Viewport** has the keyboard in Edit mode, and no text box
does (a text box copies and pastes its own text; the Animation, Image and other panels keep these keys for themselves). With
nothing selected Copy and Cut do nothing.

- **Copy** puts the selected entities, each with all its children, on the **system clipboard** as JSON text (the command
  `scene.copy_entities`). An entity whose ancestor is also selected is copied with that ancestor, once. Nothing in the scene
  changes and no Undo step is recorded. The text holds components, children and the links of prefab instances to their prefabs,
  and no path of this machine, so it can be pasted into another scene, another project or another editor, kept in a note, or
  handed to an AI (`scene.paste_entities`).
- **Paste** (the command `scene.paste_entities`) creates what the clipboard holds **next to the primary**: under the
  primary's parent, or at the top level when the primary is a root or nothing is selected. It is ONE Undo step. The pasted
  entities become the selection, and the copy of the entity that was the primary when you copied is the new primary. Every pasted
  entity gets an id free in the scene: its old id when that is free (pasting into another scene), else the next number
  (`coin_3` becomes `coin_4`). If the clipboard holds text that is not copied entities, the editor says so and changes nothing.
  After a **Cut** the selection is empty, so a Paste goes to the top level (not to where the cut entities were): select an
  entity first to paste next to it, or Undo the Cut.
- **Cut** is Copy and then Delete, as ONE Undo step: Undo brings the entities back, and the text stays on the clipboard until
  you copy something else.
- **Duplicate** is a Copy and a Paste in one go: each copy goes under the same parent as its original, named "<name> copy",
  with a new id, and the copies become the selection (the copy of the primary stays the primary). It does not touch the
  clipboard.

**References.** An Entity field (a Joint's `connected`, for example) that names an entity inside the copied set names the
**copy** after a paste or a Duplicate, so a copied pair stays a pair. A field that names an entity outside the set (a joint to
a wall that was not copied) keeps naming it when the scene you paste into has an entity with that id (so Duplicate keeps it),
and is **cleared** when it has not; the editor counts the cleared references in its message, and `scene.paste_entities` lists
each one in `cleared` (`entity`, `component`, `field`, `target`). Runtime state (velocities, animation time) is not copied, and
a field an animation drives is copied at its rest value. Only Entity fields are remapped: an entity id written inside a
Json field (a script's `props`, for example) is copied as it is.

A copy must fit the system clipboard the editor asks for (1 MB of text). A bigger one is refused with a message that says its
size, and **Cut then deletes nothing**: copy fewer entities, or use `scene.copy_entities` from a script or the MCP tools.

The outline of the selected entity comes from the engine's own geometry (`fa/scene/bounds.h`), the code behind
`entity.bounds()` in scripts, so what the editor outlines is what a script measures:

- a **Sprite** or **Shape2D** is its size box placed by `pivot` (a triangle with pivot `[0.5, 0.3333]` keeps its whole box around
  the entity); a **diamond** is outlined by its size box and, thinner, by its four tips; **Text** by the laid-out text box;
  a **Tilemap** by `width` x `height` times `tileSize`, from its top-left corner (an isometric one by the box around its diamonds and the tile images; the [Tilemap tool](editor/EDITOR_TILEMAP.md) paints the tiles, `tilemap.set_tiles` and `scene.import_ascii` write them from a script);
- **rotation and scale** are applied: the outline and the click area are the turned box, not the box around it;
- an entity with several visuals (a Sprite and a Text) is selectable on any of them, the highest `layer` wins;
- **screen-space** items (`space: "screen"`, the HUD) are outlined and picked on the screen with their `anchor`, which
  `entity.bounds()` does not do (it returns `null` for them);
- entities that draw nothing get a small handle, colliders their collider box.

While the game runs, clicks and keys go to the game instead (click the viewport to give it the keyboard).
