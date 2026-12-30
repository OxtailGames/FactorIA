Part of [EDITOR.md](../EDITOR.md): The model, particles and animation panels and the bone tools.

# Editor: animation

## Model panel

Panels > Model opens the Model panel; double-clicking a `*.model.json` in the Project panel opens that document in it. It opens as a tab over the scene
and edits ONE document at a time. The document is the source ([MODELING.md](../MODELING.md)): every edit that is kept runs the command an AI would
call (`model.edit` with `set`, `add` and `remove`), so a person and an AI can take turns on the same file and an edit is ONE step of the editor's Undo.
Edits are written to the document as they happen and **do not bake**; **Save** (Ctrl+S while the panel has the keyboard) runs `model.bake`. The viewport draws
the mesh the document evaluates to with the same software renderer as `model.preview` (the code is shared, `model_view.h`); a few frames after a change the
document is evaluated again on a worker thread (the last request wins) and the previous picture stays until the new one is ready. The panel reads the file
again by itself when it changes on disk and no gesture is running; the undo steps stay.

The panel has the operation tree on the left, the picture in the middle and a column of sections on the right (**Parameters**, **Parts**, **Knobs**, **Compare with
reference**, **Before and after**; **Paint** and **Draw** put their own sections there). In a panel narrower than 640 units the right column is behind the **Tools**
button, which shows it in place of the tree. The picture is drawn on a thread: the window never waits for it, the last one stays until the new one is ready, and while
you orbit or drag a value it is drawn at half size, then in full when you let go. **Save** and **Check** run aside too, with the buttons greyed out until they end.
Escape, or leaving the panel, gives up a drag, a stroke or an outline point being moved.

- **Toolbar.** The document (a menu of the project's `*.model.json`), **Save**, **Replace foreign file** (lets Save bake over a `.glb` no document made; off by default), **Reload**.
- **New tree.** A row under the toolbar, there also while no document is open: a preset combo (oak, conifer, palm, bush, dead, grass), **seed** with a **Dice** button (the next seed
  of the editor's own repeatable generator, 0 to 9999: never `rand()` and never a clock), **height m** (0.05 to 100; 0 leaves it to the preset) and **Impostor** (also bakes the impostor
  atlas, which takes longer). **Create** runs `tree.create` in a child `factoria` (the editor never waits for the bake; **Cancel** and the seconds elapsed show while it runs) into a new
  `assets/models/<preset>.model.json`, adding `_2`, `_3`... when that name, its `.glb` or its bark and leaf textures already exist, so it never replaces a file. When it finishes the
  document opens in the panel: its `seed`, `height`, `trunkRadius`, `detail`, `leafSize` and `leafDensity` knobs are the sliders of the Knobs section, and Save bakes it again after a
  change. The command's message shows under the row when it is refused (no `factoria` next to the editor, a folder that cannot be written, ...). Creating files is not an undo step
  (like Make variants): the files stay until you delete them. The row is greyed out while the game plays or a run is going; in a narrow window it wraps onto a second line.
- **Operation tree.** Every node in document order, indented under its group or modifier (which fold), with a checkbox for `enabled` (off leaves the node and what is below it out of the
  model). Picking a node highlights its part in the viewport and lists its parameters. **Add** (an operation of the catalog) adds a node into the picked group
  or modifier, else at the end of the top level; **Remove** takes the picked node out. The **Parts** section picks a part directly; the viewport does
  not pick by clicking.
- **Viewport.** Drag to orbit, wheel to zoom, **Shaded** / **Wire**, **Figure** (the 1.8 m reference figure) and **Reset view**. The highlighted part is orange and a
  back face is dark red.
- **Paint.** The **Paint** checkbox turns the left button into a brush that paints on the model ([Painting on a model](EDITOR_MODELING.md#painting-on-a-model)).
- **View modes.** The row under the options picks what the picture paints: **Shaded** (the default), **Normals** (the world normal as a colour), **UV density** (texels
  of the base colour texture per pixel against a target of 1: blue is blurry, green is right, red wastes texture) or **Overdraw** (triangles covering each pixel, hidden ones
  included). It is the software view of `assets.compare_models` and `model.preview`'s `modes` (the same colours and legend wording, and the swatch scale under the row); the three analysis
  modes draw no wireframe, ground, figure or highlight, so those options are greyed out while one is picked. The mode only changes the picture, never the document, the
  evaluation or the undo steps, and the picture is made again only when the mode (or anything else it shows) changes. UV density reads the sizes of the textures a model names once
  per evaluation.
- **Compare buttons.** **Compare with exported .glb** and **Compare with LOD 1** (in the **Before and after** section) show [Before and after](#before-and-after) for this document
  and the `.glb` the last Save baked, or its first level of detail (`<name>.lod1.glb`, written by `model.generate_lods`); a button is greyed out, with the reason as its tooltip,
  while its file does not exist. The two pictures start in the view mode the panel is looking in.
- **Parameters.** The fields of the picked node from `model.info {}`: a slider (with the field's range) for a number or integer, a checkbox, a slider per axis
  for a vector, a combo for a choice, a text box for a string, and a reset button per field that removes it (back to its default). Fields with no widget
  (lists of points, nested documents) are listed read-only with the `model.edit` call that changes them. Dragging a slider changes a copy the viewport follows;
  letting go makes ONE `model.edit set`.
- **Knobs.** A document with `knobs` ([MODELING.md](../MODELING.md), "Knobs") lists them in the **Knobs (N)** section of the right column. Each knob has the widget its type asks for (a slider when it has `min` and `max`, else a drag field; a combo for
  `choices`; a check box for a switch; a text box or combo for text; a colour editor), and its doc string plus the first reference that uses it as the tooltip. Dragging changes only the view
  (the same live copy as a parameter slider); letting go makes ONE `model.edit knob` that writes the knob's `default` and one undo step. The value of one asset is not a
  document edit: `model.bake` with `knobs` records it. **remove** runs `remove_knob`, which refuses a knob a node still uses and says where. **+ Knob** opens a form (name, type, default,
  range for a number, and the required doc sentence) whose **Add knob** runs `model.edit knob`.
- **Bound parameters.** A field with any entry taken from a knob (`{"$knob": ...}`, e.g. `size: [{"$knob":"width"}, 0.2, 1]`) is read-only as a whole until Unbind, and is not a slider: it shows the value the knob gives now, `<param> <- knob <name>` (with the scale and offset when it
  has them) and **Unbind**, which writes that value into the field as a plain value (one undo step, the model does not change). **bind**, next to **reset** on a number, vector, switch,
  choice, text or colour field, lists the knobs of a fitting type; for a vector that is already in the document it asks which entry (x, y, z) and takes a scale and an offset for
  number knobs. It runs `model.edit bind` (one undo step).
- **Variants.** **Variants...** opens a form: how many (1 to 24), the seed, which knobs vary (a number knob is drawn in its range, a text knob among its choices, a switch only when ticked)
  and whether to replace the files of an earlier run. **Make variants** runs `model.variants` on the document as it is on disk (every edit is already written), then `review.sheet` on the
  result, each in a child `factoria` process so the editor never waits (the project switch and Cancel stop it), and opens the sheet in the assistant's panel (EDITOR_REVIEW.md, "Review sheets"); picking a variant there bakes it.
  Without a `factoria` executable next to the editor (or `FA_FACTORIA_EXE`) the form says so instead of running.
- **Compare with reference.** The **Compare with reference...** section measures the model against a picture of the project
  (`model.compare_reference`, [MODELING_GAME.md](../modeling/MODELING_GAME.md), "Compare with a reference picture"). Pick the picture (type its path, drop a file from the Project panel, or use the
  list button), the side it was drawn from (front, back, left, right, three_quarter, top) and press **Compare**: the command runs in a child `factoria` on the document as it is on disk (every edit is
  already written), so the window never waits, **Cancel** stops it, and without a `factoria` executable the section says so. The result is several numbers, never one score: the overlap and the shares
  only the model or only the reference covers, the mean and the worst distance between the outlines (a share of the height) and, for each band of the height, its overlap and how far the outlines'
  direction is off; each row says what it means as a tooltip. Next to them is the difference picture with its legend (orange only the model, blue only the reference, light grey both) and the command's
  next steps. A silhouette that could not be read (a blank picture, a border that is not a flat colour) shows its reason instead of numbers, and a picture that is not there shows the command's message
  (with a "did you mean"). The pick is kept for each document while the editor runs; the result belongs to the document it was made for, and says so when the model has changed since. Nothing in the
  project changes, and the reference is read, never imported.
- **Check.** Runs `model.check` on the file and lists the findings with their severity; hovering one shows how to fix it and picking one highlights its first part.

A change a command refuses (a value out of range, an unknown field) is shown in the panel's status line with the command's hint and the file stays as it was.

### Before and after

The **Before and after** button over the picture (or the two **Compare** buttons above) shows two models side by side, an original and its export, a LOD, a simplified or a
compressed copy; **Model** goes back to the document. Each side is a project-relative `.glb`, `.gltf` or `*.model.json`: in the **Before and after** section type the path or
pick it from the list of the project's models, then **Compare**; **Compare with exported .glb** and **Compare with LOD 1** fill the two paths for you. The two models are read
in the background (a document is evaluated, a `.glb` parsed; the same function `assets.compare_models` uses, so it reads a quantised or compressed `.glb` as the game does,
and a side may have up to 2,000,000 triangles); a failure shows the command's message and hint, and a request replaced while it loads is dropped. Closing the Model panel
forgets both models and drops a load in flight; opening another project clears the two paths.

- **One camera.** Both pictures are made by ONE camera that frames the union of both bounds, so a model that shrank shows smaller instead of rescaled. Dragging over either picture
  orbits it, the wheel zooms it, and the other picture moves with it; **Ortho** and **Reset view** are shared too. The two panes always have the same size (side by side, or one above the
  other in a room taller than it is wide), so the scale is the same on both whatever the window's shape.
- **One mode.** The same view modes as the Model picture (Shaded, Normals, UV density, Overdraw, with the legend) apply to both pictures. Each picture is made again only when the load, the mode,
  the camera or its size changes.
- **Numbers.** Triangles, vertices, materials and file bytes of each side with how much the file shrank are the values `assets.compare_models` returns (`before`, `after` and `differences`
  come from the same function). `fileBytes` is the named file alone: a `.gltf`'s `.bin` and textures are not counted. When a side is a model document its file size is the recipe's, so the line says
  there is no size saving instead of a percentage.

Viewing is local: nothing in the project is written, and no command runs.

**Autotest.** Section N3 of `fa_editor_autotest` opens a model document and checks that the viewport drew its mesh, picks a node (its part is highlighted), clicks a
slider (one `model.edit`, one undo step) and walks Undo and Redo through the editor's stack, picks a part in the list, adds a node, switches it off and removes it,
orbits the view with the mouse, shows the figure and runs Check, and saves (the `.glb` exists). It is in the shortest shard.

Section M8 covers the view modes and Before and after: Normals picked in the Model panel makes its picture again once, Compare with LOD 1 (a LOD made by
`model.generate_lods`) shows the document and its LOD in that mode with both pictures drawn, a mode picked there and a drag over the after picture each change both
pictures, and both panes stay made for the same state of the view. It is in the shard with the fewest frames.

Section M6 covers the knobs and variants: a kit document with a `width` knob, its slider dragged (the view follows, one undo step when it is let go, Undo and Redo), a bound
parameter shown with the knob and Unbind as one undo step, a knob added with the form and removed (refused while a node uses it), and Make variants running in a child
`factoria` into the review sheets of the assistant's panel (without a `factoria` executable it checks the form's message).

## Particles panel

Panels > Particles opens the Particles panel; double-clicking a `*.vfx.json` in the Project panel opens that effect in it. It edits ONE effect document at a
time ([PARTICLES.md](../PARTICLES.md), "Effect documents") and is a tab over the scene. Every edit that is kept runs the command an AI would call
(`vfx.edit` with `set`, `add`, `remove` and `move`; **New** runs `vfx.create`), so a person and an AI can take turns on one file, and an edit is ONE step of the
editor's Undo. Edits are written to the file as they happen; there is nothing to bake, so Ctrl+S does nothing here. A change the commands refuse (a part that
starts after the effect ends, a command that is not allowed) shows its message and the hint, and the file stays as it was. The panel reads the file again by itself
when it changes on disk and no drag is running; the undo steps stay. While the game runs, the panel plays and shows but does not edit.

- **Toolbar.** The effect (a menu of the project's `*.vfx.json`), **New** (writes `assets/vfx/effect.vfx.json`, or the next free `effectN`, with one burst
  emitter), **Play** and **Pause**, **Restart**, **Loop** (starts again a moment after the last particle is gone), **Reload**, the preview's **Speed** (0.1 to 2) and
  **Seed**, the canvas **Zoom** and a **Grid**. Space plays and pauses while the panel has the keyboard. The row of buttons wraps on a narrow window.
- **Timeline.** A ruler in seconds over one row per part: a bar from `at` for the `duration` of an emitter or a light, a dot for a sound or a command, and a line
  where the effect ends. Press or drag on the **ruler** to move the playhead: the preview is built again up to that moment with the same seed, so a moment always
  shows the same particles. Moving the playhead pauses the preview; Play goes on from there. A click on a bar selects its part and Delete removes the selected
  ones (several at once are one edit). Parts are not dragged here: type `at` and `duration` in the fields.
- **Preview.** The effect played by the same timeline (`update_vfx`) and the same particle simulation (`ParticleSim`) a game runs, in a scratch world with no
  renderer: dots with the renderer's size, colour and alpha formulas (at most 4000 are drawn), and lights as glows. It steps by a fixed 1/60 s from the start every
  time it is built, so the preview is repeatable. Dragging the playhead, a slider or the seed never freezes the editor: a later moment goes on from the state the
  preview has, an earlier one or an edit starts again, and each frame does a bounded share of the steps (240 at most, fewer when there are many particles), so the
  particles shown can lag the playhead for a few frames; the readout says "catching up to" the moment asked for. Where the preview ends up does not depend on how
  many frames it took. It runs only while it plays (or catches up) and the panel is in sight: paused, behind another tab or closed, it asks for no frame. What it
  does not show: ribbon trails, textures and flipbooks (a dot stands for the quad), and additive blending (it draws as normal). Sounds and commands are not run, so
  a preview never shakes the editor or plays a clip; they only appear on the timeline. The mouse wheel zooms.
- **Parts.** The list with **+ Emitter**, **+ Light**, **+ Sound** (the first audio file of the project; pick the clip below) and **+ Command**, and **Up**,
  **Down** and **Remove** for the selected part (an effect has 1 to 16 parts). Delete on the list removes the selected part.
- **Fields** (beside the preview, or under it in a narrow panel). The effect's `doc` and `duration` (left out, it lasts until the last part ends), the **Problems**
  of the file with their pointers and hints, and the selected part: its name, `at`, `duration`, `offset`, the light's or emitter's fields as the Inspector draws them
  (the descriptions are the tooltips; the common ones first, the rest under **All other fields** with a filter), the sound's clip, volume, pitch and bus, a
  command's name (a list of the allowed ones) and arguments. A field the document does not set shows its default, and the reset button next to a set field removes
  it from the document (back to its default). A light part with no `light` object has an **Add light settings** button.
- **Gradient and curve editors.** `colorGradient` and `trailGradient` are the toolkit's gradient editor: the stops of colour and of alpha are dragged along the bar,
  and a press where there is none adds one. `sizeCurve`, `speedCurve`, `alphaCurve`, `trailWidthCurve` and a light's `fade` are its curve editor: a double click
  adds a key, a drag moves it, Delete removes it (the reset button clears them all). At most 16 keys each. A drag shows the change in the preview as it goes and
  writes ONE `vfx.edit` when the mouse is let go, which is one undo step.

**Autotest.** Section P3 of `fa_editor_autotest` presses New (the file exists and opens with its one emitter), checks that the preview has live particles, pauses, drags
the playhead over the timeline and back to the same pixel (the same time and the same particles), drags a gradient stop and a curve key (the file on disk and ONE undo
step each), adds a second curve key, adds a light part and removes it, then walks six Undos back to the file as New wrote it, five Redos and five Undos again. It runs
at the macOS CI window size too (`FA_EDITOR_AUTOTEST_SIZE=1024x642`). It is in the first shard.

## Animation panel

Its **Graph** tab, the diagram of an animation graph, has its own page: [Animation graph](EDITOR_ANIMATION_GRAPH.md).

Panels > Animation (a tab next to Console; the Panels button reopens it) edits the 2D clips of an entity's `Animator`
(`*.anim.json`, [ANIMATION.md](../ANIMATION.md), "2D clips"). Select the entity that has the Animator, or any part below it: the
panel edits the nearest `Animator` up the tree and keeps it while you select other parts of the same character. An entity with
no Animator offers **Add an Animator to it**. The panel works in edit mode only; while the game runs it says so.

- **Clips.** The menu lists `Animator.clips`. **New clip** asks for a name, a length and a loop flag, writes
  `anim/<name>.anim.json` (`anim.create_clip`) and lists it in `Animator.clips` (a scene edit): two undo steps. The second line
  shows the file, its length (`anim.set_clip`), its loop flag and **Add event**.
- **Time.** The ruler shows seconds and, zoomed in, the frames of the **fps** the panel offers (12, 24, 30, 60; clips are in
  seconds, the fps only sets the grid). With **Snap** on, scrubbing, dragging and recording land on whole frames. The wheel
  moves over the rows (sideways too, with Shift or a touchpad), Ctrl+wheel (Cmd on macOS) zooms the time, the middle button
  pans, **Fit** shows the whole clip. Click or drag the ruler to **scrub**: the entity is
  posed at the playhead in the viewport. A pose is a preview only: saving the scene, Undo snapshots and Play write the rest
  values, never the pose. While the keys have the keyboard, Left / Right step one frame, Home goes to 0 and Space plays. **Play** previews the clip in the viewport
  (loop and speed are the panel's own; nothing runs in the engine, so scripts and physics do not).
- **Dopesheet.** One row per part, with a row per animated field below it; a part's row folds. Click a key to select it, Shift-click
  adds or removes it, drag on empty space for a box. Drag selected keys to move them (the ghost shows where they land; one
  `anim.move_keys` and one undo step when you let go); Alt-drag scales their spacing around the first one. Esc during a drag
  drops it. Delete removes the selected keys (or the selected event). Ctrl+C / Ctrl+V copy keys and paste them at the playhead,
  keeping their spacing. Right-click a key: **Linear**, **Step**, **Bezier**, **Easing** (every `tween()` curve), Copy, Paste,
  Delete (`anim.set_interp` and friends).
- **Curves.** **Curves** draws the selected tracks as curves under the dopesheet: drag a key point to change its
  value and time, and the tangent handles of a `bezier` key to shape the curve. A gesture is one undo step, however many
  keys and channels it touches. With the keyboard there, N adds a key at the playhead, Space plays, and Home or F fits the
  view.
- **A long clip.** The panel draws the rows and keys in sight; zoomed out, keys closer than a pixel are one mark.
- **Events.** Markers on the lane under the ruler. **Add event** (at the playhead) or a right click on empty lane (at that
  time) asks for a name, or for game feel actions: the popup has a `feel` JSON box (an action object or an array) with a preset
  button per action (hit-stop, shake, flash, push, squash, spawn, sound) and writes an event with a `name`, `feel` or both.
  Click selects a marker (a nameless event shows its actions), drag moves it (`anim.move_event`), double click or right click
  renames it, edits its `feel` or deletes it, Delete removes the selected one.
- **Onion skin.** With **Onion** on, the viewport draws the sprites of the animated entity in the poses before (red) and after
  (green) the playhead, faded; the numbers set how many poses on each side and how many frames apart. The layers of a `frames` kit (transient children a
  `CharacterAppearance` makes, never saved) and the rig art a kit layer covers are not drawn as ghosts; the layers of a `rig`
  kit are, since they move with the bones.
- **Record mode.** **REC** turns it on: the viewport gets a red frame and a `REC` label, and the button and the status line of
  the panel say so. While it is on, moving, rotating or scaling a part with the gizmo, or changing an animatable field in the
  Inspector (a number, vector, colour, bool, enum or asset that the scene saves), writes a key at the playhead (`anim.set_keys`)
  instead of changing the rest value; the part keeps its rest value in the scene. A track the clip lacks starts with the old
  value at 0 s, so the part stays as it was until the new key. A field a clip cannot drive, and a change to a part that is not
  below the Animator, are ordinary edits. One gizmo drag is one undo step; Esc during the drag takes the key back out. Outside
  record mode, editing a field the current clip drives changes the rest value, and the pose (which wins while the panel poses
  the entity) hides it: turn record mode on to key it, or move the playhead off the clip's keys.
- **Generate a clip.** The section at the foot of the panel (`anim2d.generate`) makes a clip from the proportions of a rig prefab
  (the one **Auto-rig**, below it, writes): a `kind` from the menu (the list is what
  `anim2d.generators` returns: idle, breath, blink, walk, run and the others the build has), the kind's parameters as the command
  describes them (a slider for a number, a check for a flag, a menu for a choice; the ones you leave alone take their default), the
  **rig** prefab (it starts as the prefab the selected entity was made from, and follows it until you type over it) and the clip
  **file** (`anim/<rig>_<kind>.anim.json`). **Generate** writes the file, lists it in the selected Animator's `clips` under the
  kind's name (the file's name when that is taken by another clip) and opens it. A clip that already exists is replaced only with
  **replace the file if it exists**. The command's refusal (a rig that lacks a bone the kind needs, a rig that is not there) is
  shown in red in the section and nothing is written. Undo takes two steps, like **New clip**: the first removes the entry from
  `Animator.clips`, the second deletes the file (or puts back the one it replaced). When the Animator already listed that clip
  under the same name and file, Generate adds no entry and Undo is the second step only. It needs an entity with an Animator:
  `rig2d.create` adds none, so instantiate the rig prefab and add an Animator component to its root first.
- **Auto-rig.** The last section of the panel (`rig2d.create`) builds a Bone2D prefab from pictures, with no clicking in the
  viewport: **source** is a project folder of part PNGs named after the bones (`head.png`, `upper arm L.png`, `leg_lower_r.png`...)
  or the `*.image.json` an imported PSD made; **prefab** is the file to write (`prefabs/<source name>.prefab.json` until you type
  over it); **template** is `auto` (the one the part names fit best) or one of `rig2d.templates` (the menu reads the list from the
  command). **IK on the legs**, **springs** (tails, ears, hair), **skin** (a SpriteSkin on the parts that bend), **pixel art** and
  **replace the prefab if it exists** are the command's own options. **Make the rig** writes the prefab and records how it was
  made; the line under the button says how many bones it has and which template was used, and names the parts that matched no
  bone and the command's warnings. One undo step (`rig2d.restore`, from the `undo` the command returns): it deletes the prefab, or
  puts back the one it replaced. A refusal (a folder with no PNGs, a required bone with no part, a prefab that exists) is shown in
  red in the section and nothing is written. The panel does not offer `rig2d.split`, which cuts one flat picture at the joints:
  it needs the position of every joint in pixels, and the editor has no tool to place them, so it stays a command (Console, AI).
  Make clips for the rig with **Generate a clip**, above it. It needs no selection.
- **Undo.** Every edit is a command (`anim.*`), so it is on the Console and visible to an AI, and it is in the same Undo /
  Redo list as scene edits (Ctrl+Z). A clip file is not part of the scene: editing it does not mark the scene as changed, and
  the file on disk is already written. Save is for the scene.

### 3D bone clips

The mode switch at the top of the panel (**2D clips** / **3D bone clips**) turns it into the editor of a 3D clip (`factoria.anim3d/1`,
[ANIMATION.md](../ANIMATION.md), "3D bone clips") of a rigged model. Double-click a 3D `*.anim.json` in the Project panel and the panel opens
it in this mode; a 2D clip still opens in the other one. The panel has four parts: the
bone list, the viewport, the inspector and the dopesheet. It edits ONE clip at a time, with the rig the clip names (choose another in the rig
menu to pose it with a different baked `*.rig.glb`). Nothing here needs a scene or an Animator, and no 3D clip edit marks the scene as changed.
The bone list and the dopesheet build only the rows and keys in sight (keys closer than a pixel are one mark), so a long clip of a rig of
hundreds of bones stays usable. A still panel draws nothing; playback stops when the panel is closed or behind another tab.

- **Viewport.** The skinned model posed at the playhead, drawn by the software renderer of `model.preview` (the same picture on
  every machine, in a headless run too), with the rig's bones over it. Drag on empty space (or with the right button) to orbit, the wheel
  zooms, **Ortho** and **Reset view** change the camera, **Bones** and **Mesh** hide a layer. Scrubbing (the ruler) and
  **Play** pose the model; Space plays and stops, and with the dopesheet focused Left / Right step one frame and Home goes to 0.
- **Springs.** The **Springs** toggle next to **Mesh** plays the viewport with the spring simulation of the game
  (`SpringBones`, [ANIMATION_3D.md](../animation/ANIMATION_3D.md), "Spring bones"): the chain bones (hair, a tail, a cape,
  made by `rig.add_chain` or a template) swing behind the clip and settle when the playhead stops. The stiffness, damping and
  gravity are those of the `SpringBones` of the selected entity (or of its nearest parent that has one), else the defaults;
  the **Springs** section of the inspector edits them as normal `scene.set_component` commands (one Undo step per drag), and the
  chains keep swinging while a slider moves. Scrubbing or jumping the playhead starts the chains from the pose again; playing runs
  one step per 1/60 s of clip time (a slower play speed swings them slower, whatever the frame rate). Chain bones are listed under their chain in the bone list and drawn in a colour of their own.
  The mesh and the bones show the swung pose, but nothing is keyed: the clip stays the animated pose. **Add chain...** opens a
  small form (part, start bone, bones, name) that calls `rig.add_chain` on the rig's `*.rig.json` and reads the rig again.
  **Filmstrip** with the toggle on calls `anim3d.preview` with `springs`.
- **Picking a bone.** Click its row in the bone list (the number is how many keys the clip has on it) or its joint in the viewport.
  **Filter bones...** over the list leaves the bones whose name holds the text (either case), so one is found in a rig of hundreds.
- **Rotate tool.** The picked bone gets three rings (X red, Y green, Z blue) about the axes of its parent's frame, the frame its
  rotation numbers are measured in; a root bone, and any bone the clip gives a position track, gets arrows (a translation) too. Drag a ring and the model follows live. Letting go
  writes ONE key at the playhead (`anim3d.set_keys`) and selects it: one undo step however long the drag. Esc during the drag drops it.
  With **Snap** on, the key lands on a whole frame of **fps**.
- **IK tool.** For a hand or a foot (a bone with two bones above it) the viewport shows a target handle and a pole handle: dragging
  the target moves the end of the limb there with a two-bone solver, dragging the pole turns the bend of the elbow or knee. A head
  or a neck gets a look-at target. The drag poses the chain live; letting go keys the bones the solver moved at the playhead in one
  `ik3d.key` call and one undo step.
- **Pose buttons.** **Key rotation** and **Key position** pin what the clip gives for the picked bone now (a key that changes
  nothing), as a starting point for a later edit. **Mirror pose** (`anim3d.mirror_pose`) keys the pose at the playhead mirrored
  left/right: *swap* exchanges both sides, *left to right* and *right to left* copy one side onto the other; **to** keys the result
  at another time, which is how the second half of a walk is made from the first.
- **Sync markers.** The lane under the events holds the clip's sync markers (`footL`, `footR`: when each foot lands,
  [ANIMATION_3D_BLEND.md](../animation/ANIMATION_3D_BLEND.md)). Click one to pick it, drag to move it, double click the lane to
  add one, Delete removes the picked one. Markers that only stand for the foot contacts are drawn faint; the first edit writes
  the whole list to the clip. The **Sync markers** section of the inspector renames, retimes, adds and removes them, and
  **Detect** finds them in the motion (it needs the rig). Each edit is one `anim3d.sync_markers` call and one undo step.
- **Dopesheet.** The ruler, a lane for the clip's events and one row per bone and channel (`rot`, `pos`, `scl`, and `shape` for a morph target) under the
  bone list's order. Click a key to pick it (Shift-click adds or removes), drag to move the picked keys (one `anim3d.move_keys`, one
  undo step; a move past the end lengthens the clip; Esc during the drag drops it), Delete or **Delete keys** removes them. The interpolation menu (**linear**,
  **step**, **bezier** and every `tween()` easing, `anim3d.set_interp`) applies to the picked keys. A double click on empty row space keys
  the current pose of that track at that time. The wheel moves over the rows (sideways with Shift or a touchpad), Ctrl+wheel (Cmd on
  macOS) zooms the time, the middle button pans, **Fit** shows the whole clip, **Only the picked bone** hides the other rows. Bars under the ruler mark the contacts the clip declares.
- **Shapes (morph targets).** When the model has morph targets (the `MorphWeights` of the selected entity or of its nearest parent) or the
  clip has `weights` tracks, a **Shapes** group at the top of the bone list shows each target by name, with its number of keys and its
  weight at the playhead. The group is a collapsing header named after the mesh node; it starts open for up to 8 targets and folded
  for more (a face has dozens). While no track of the clip animates a target it is a slider (0 to 1; click its number to type a value outside
  that range): it sets that weight on the picked entity's `MorphWeights`. That is a scene edit, not a preview: it marks the scene
  modified, is saved with the scene, and on a prefab instance it is an override of the prefab. It is one undo step per drag, and the
  slider always shows the weight the entity has (an undo, the inspector, the console or a script change it too). Nothing is
  written to the clip, and in Play mode the slider changes nothing in the scene. The panel's own
  picture does not draw morph targets. When the clip animates the target, the weight is shown read-only and follows the playhead. Click a
  name to pick the shape; picking a bone or a shape unpicks the other. The dopesheet has one
  row per `weights` track (`shape <target>`, in pink), under the other rows; its keys are picked, moved (`anim3d.move_keys` with
  `target`), eased and deleted like any other key, and a double click on its empty space keys the weight there. **Key shape** in the
  *Shape* section of the inspector keys the picked shape at the playhead with the weight it has now (`anim3d.set_keys`, `channel`
  `weights`, `target`), which makes the track when the clip had none; the key's value is one slider in *Key* (the key keeps its
  interpolation when its value is edited). The track sits under the node that carries the mesh: the clip's existing weights tracks name
  it, else the first mesh node with morph targets in the picked entity's model (its `MeshRenderer.mesh`), else the first such node of
  the rig. When none is known, Key shape is disabled and its tooltip says why. A bone's key count in the list is its transform keys:
  the weights keys are counted on the shape's row. The pose at the playhead carries the weights (`Pose::weights`).
- **Inspector.** A column of folding sections beside the viewport. *Bone* shows the picked bone's current rotation and position;
  *Key* edits the picked key's numbers (committed by Enter, by leaving the field or at the end of a drag, `anim3d.set_keys`); *Clip* sets the duration, loop and ground speed (`anim3d.set_clip`); *Events* lists the clip's
  events: add one at the playhead, rename, move (also by dragging its marker in the lane), edit its data and its game feel actions as JSON (`feel`, an object or an array; a wrong one is shown in red and nothing is
  written), remove (`anim3d.add_event` / `set_event` / `remove_event`).
- **Generate a clip** (`anim3d.generate`) takes a kind (`walk`, `run`, `idle`, ...), the output file and optional parameters as a JSON
  object, writes the clip and opens it; Undo deletes it again. **Retarget to another rig** (`anim3d.retarget`) makes the clip for
  another baked rig. Both refuse to replace an existing file unless **replace the file if it exists** is on.
- **Filmstrip and weights.** **Filmstrip** (`anim3d.preview` with `yaws` [-70, 0, 90]) draws the clip at six times from three angles into
  the middle of the panel, in place of the model (tabs **Filmstrip** and **Weights**, **Back to the model**); **Weights** (`skin3d.preview` of the rig document next to the baked rig, the picked bone only or
  one colour per bone) shows how the mesh is skinned. A sheet is a picture made when the button was pressed: the panel warns when
  the clip has changed since, and only the button redraws it. The weights need the `*.rig.json` the rig was baked from.
- **Undo.** Every write is a command (`anim3d.*`, `ik3d.key`), so it appears on the Console and an AI can make the same edit. Each
  returns the call that undoes it (`anim3d.restore` with the whole previous document and the clip's previous `provenance` record) and the panel puts it on the editor's undo
  stack with the scene edits (Ctrl+Z): a key, a drag, a generated clip are each one step. The clip file on disk is already written;
  the panel reads it again when it changes outside the panel (a command from the Console, the AI, a script).

**Autotest.** Section O3 of `fa_editor_autotest` generates a humanoid rig and a walk, opens the clip in the panel (viewport drawn, bones over it), picks a bone in the list and in the view, drags a rotation ring (one key, one undo step, the hand moved), Mirror pose, Undo and Redo through the editor's stack, moves and deletes a key in the dopesheet, drags an IK handle, scrubs the ruler and plays, draws the filmstrip and the weights, writes a weights track and lists its shape, moves one of its keys and edits its value (checking the saved file), and runs Generate with its Undo and Redo. It is in the fifth shard.

### Motion matching section

With an entity that has a `MotionMatcher` selected, the Animation panel (in either mode) starts with a **Motion matching** section: the
clip and row that play, the cost split (trajectory, feet, hips), what the character wants, the foot pins and the last jumps, as the
`anim3d.motion_debug` command answers them ([ANIMATION_3D_MOTION.md](../animation/ANIMATION_3D_MOTION.md), "Debug view"). While the
game plays the viewport also draws the path the matcher asked for (green) and the path of the row it plays (orange); the section's
checkbox hides them. While editing it only says the matcher runs while the game plays.

## Timeline panel

Panels > Timeline (a tab next to Animation, or Console, the first time) edits a `*.timeline.json` ([animation-timeline](../animation/ANIMATION_TIMELINE.md)):
the tracks of a trailer or a cut-scene on one ruler. The file it shows follows the selection: choosing an entity with a `Timeline`
component (or a child of one) shows the file in `Timeline.path`. The file box lists every `*.timeline.json` of the project; a double
click on one in the Project panel opens it too, and **New** makes `assets/timelines/<name>.timeline.json` (`timeline.create`).
Nothing runs in the engine here: the panel reads the file and writes it only through `timeline.*` commands.

- **Ruler and playhead.** Press or drag the ruler to move the playhead (on a frame, 30 a second, while **Snap** is on). The wheel
  scrolls the tracks; Ctrl (Cmd on a Mac) + wheel or a pinch zooms the time, and a middle-button drag pans. With the keyboard on the
  tracks, Space plays and pauses the preview, comma and period step one frame, Home and End go to the ends, the arrows move the
  selected keys and items by a frame (Shift: ten) and Delete removes them.
- **Rows.** One row per track. The tracks of one entity are grouped under its name and the group folds. A property track (a camera
  move is a property track on the camera entity, for example `Camera.orthoSize` or `Transform.position`) shows its keys as dots; a
  card, fade and music item is a bar (drag its right end to change its length), and a sound, event, command or animation item is a
  moment with its name. Click selects (Shift or Ctrl add to it), a drag on an empty place boxes, and a drag on a selected clip moves
  all that is selected (snapped to frames, the other clips, the markers and the playhead while Snap is on; never past 0 or the
  duration; a clip stays on its own track). The header of a row selects the track and mutes it; a right click offers Delete, Mute,
  Remove track and **Add marker here**. A double click on an empty part of a property row adds a key there. Escape during a drag
  leaves the file as it was.
- **Toolbar.** (it wraps onto more rows when the panel is narrow) the file box, **New**, Play / Pause and Stop (preview only), Loop
  (`Timeline.loop` of the entity that plays this file; with none it only loops the preview), Snap, the duration box (`timeline.set`;
  refused when a key or an item would end after it), **Add track** (`timeline.add_track`: kind, name and, for a property track, the
  entity, component and field; the first key takes the value the field has now), **Add key** or **Add item** at the playhead on the
  selected track, **Delete** and **Check**.
- **Tabs** beside the rows (under them in a narrow panel). **Inspector** holds the fields of the selected item (a card's text,
  style size and colour, fades, position; a fade's colour and opacities; a sound's file, volume and bus; an event's name and data; a
  command's name and arguments as JSON; an animation's clip, entity, speed and loop), the time, value and interpolation of one
  selected key, or the track's own name, entity and mute. A value is one edit when the box is left or Enter is pressed. **Markers**
  lists the named times, which can be renamed, moved, removed and jumped to. **Curve** draws the channels of the selected property
  track over time: drag its keys and their handles, add and remove keys. **Check** lists what the last check said.
- **Check.** Runs `timeline.check` for the open file (and the entities of the selected Timeline, or of the selected entity when none
  plays the file) and lists each problem with its JSON pointer and how to fix it. Clicking one selects the track, key or item it
  names.

Every edit is a `timeline.*` command, so the Console and the AI see the same calls, and its undo is a step of the editor's own stack
(Ctrl+Z, Ctrl+Y): the file is restored with `timeline.restore`. A drag is one step, a typed value is one step.

**Scrub preview.** Moving the playhead, or Play, poses the scene: the sampled value of each property track is written straight
into the entity's field, without marking the scene changed and without an undo step. The values the entities had are kept and given
back by Stop, when the panel closes, before a save, before any scene edit or undo of the scene, and when Play starts the game. While
the preview is on, the cards and fades at the playhead are drawn over the Viewport picture. The pose also lifts before the cells are
saved and before Step, and it is dropped when another project opens (the panel starts over there). Closing the panel stops the
preview. A track with no entity follows the selection: selecting another entity poses that one. The panel is read-only while the game
runs.

**Preview sound.** Play (not a scrub) plays the sound items it passes and the music item at the playhead through the engine's mixer,
the music with its fade in and out; Pause, Stop, a scrub (also one during Play: the music then starts again at the new time), closing
the panel, hiding it behind another tab and opening another file silence them. When Play reaches the end of the
timeline (Loop off) the music stops and the sounds already started finish. The mixer cannot
start a music file in the middle: pressing Play inside a music item plays the file from its beginning, not from the playhead.
A song (`.song.json`), events, commands and animation items are NOT played by the preview (a note under the toolbar says so for a
song): the game plays them, `timeline.play` runs the whole timeline. A sound that cannot be played (a missing file) is named under
the toolbar.

**Autotest.** Section U2 of `fa_editor_autotest` makes a timeline with the panel, adds a camera track and a card track, drags a key
(one undo step, undone and redone), scrubs the ruler (the camera moves, the scene stays unchanged, no undo step, Stop and closing the
panel restore it), saves, edits and undoes the scene and starts the game while posed (the rest values stay), runs Check in a panel
narrower than its toolbar on a track whose entity does not exist, plays a sound track, and opens the project again with the preview
posed (the panel starts over). It is in the fifth shard.

## Bone tools

A section of the Inspector, shown when one sprite, skinned sprite, `Bone2D`, `IK2D` or parent of bones is selected (it starts
folded on a sprite with no rig). Panels > Bone tools, the command palette and the quick open show it for whatever one entity is
selected (bones can hang from any). It is for the 2D view: with a perspective main camera it says so. Press one of **Draw chain**,
**Weights** or **IK targets**; while it is on, the viewport clicks belong to it, the gizmo handles are off and a line over the
viewport says so. Press it again or Esc to leave. The tool follows the selection within a rig (up and down the hierarchy, and
between a skinned sprite and its bones); selecting anything else, closing the Inspector, Play and the other viewport tools turn it
off. Every edit is one command with one Undo step.

- **Draw chain.** Select the entity the bones hang from (a character's root, or the last bone of a chain to extend it), then click
  the joints in the viewport from the root to the tip. A rubber band shows the next bone. **Finish chain** (or Enter) makes the
  bones with `bones.create`, named `<prefix>_1`, `<prefix>_2`...; Esc or **Cancel chain** drops the points (a second Esc leaves the
  tool). The first bone is selected afterwards.
- **Bind a sprite to bones.** Select the sprite, pick the root bone (the sprite follows it and every bone below it; **Use the
  selected bone** takes the selected one) and the mesh columns and rows, then **Bind sprite to bones** (`skin.bind`). The picture does
  not change: the bind pose is recorded.
- **Weights.** With a skinned sprite selected, the mesh vertices show as dots coloured by the weight of one bone (blue none, red
  all); selecting a bone of the skin in the Hierarchy picks it, or use the list. Drag over the sprite to paint with the brush:
  **Add** raises the bone's weight by the strength, **Set** gives it exactly that weight, **Smooth** blends the vertices toward
  their neighbours; radius is in the sprite's units. A drag is one undo step (`skin.set_weights`); Esc or leaving the window during
  it takes the stroke back. A skin still on automatic
  weights is turned into explicit ones by the first stroke, or by **Start from automatic weights**.
- **IK targets.** A diamond marks the target of every `IK2D` that has one; drag it to move the target entity (`Transform.position`,
  one undo step; Esc or leaving the window during the drag takes it back) and the chain solves at once. The solved bone rotations stay in the scene: they are the bones' own
  `Transform.rotation`, so Undo takes them back and a clip that drives those bones overrides them again when it plays.
  The editor poses a clip (the Animation panel, `anim.pose`, `anim.filmstrip`, the onion skin) in the engine's order: the clip,
  then `Puppet2D` (its face and body parameters turn the bones), then `IK2D`, so the pose on screen is the one the game plays.
  Dragging a target solves only the `IK2D` chain: `Puppet2D` does not run, so its offsets are never saved into the scene.
- **Auto-rig.** The **Auto-rig...** button at the foot of the window opens the Animation panel at its **Auto-rig** section
  (below).

## Previews in the Inspector (UiMotion, Text reveal, SpriteFx)

The edit view does not run the game: the engine clock stands still and the UI system does not step, so a `UiMotion` transition or
a `Text` reveal would show nothing until you press Play. The Inspector therefore has preview buttons that play them in the edit
view, with no Play, no change to the saved scene, no undo step and no changed mark.

- **UiMotion, Preview.** Every transition row (appear, leave, hover, press, focus, disabled, valueChanged) with a preset has a
  **Preview** button next to its fields. It plays that transition on the selected element once, with the row's delay, duration,
  easing and amount. A state that lasts (hover, press, focus, disabled) goes in, holds for 0.4 s and goes out again. The button
  is greyed out with the reason in its tooltip when the row has no preset or the game is playing. While a preview plays the
  button reads **Stop preview**: a second click, a new selection, Play, a save, an undo or a redo puts the element back at rest.
- **UiMotion, Preview all appear / leave.** On a panel, the two buttons under the component play the appear or the leave of the
  panel and of every descendant with a preset together, with the panel's `stagger` between its children, so a menu appears row by
  row. It stops the same ways.
- **Text, Preview reveal.** A `Text` with `revealSpeed` above 0 has **Preview reveal**: the text is typed out with its reveal
  settings (`revealBy`, `revealStyle`, pauses), held whole for 0.4 s, and the edit view shows the whole text again. It writes
  `revealElapsed` and the renderer's reveal state for the time it plays and restores them when it ends, is stopped, or a command
  is about to read the Text (a save, a snapshot, a copy, an edit, a command of the console or of the AI / MCP tools that is not read-only or reads entities, Play, an undo, closing the project): the saved scene never holds a preview's
  `revealElapsed`.
- **Reduce motion** is not applied to the previews: they show the authored transition. Play shows what a player with reduce motion
  on sees.
- **SpriteFx** needs no button. The effects drawn from their own numbers (outline, flash, shine, glow, dissolve, burn, shadow:
  `flashAmount`, `outlineWidth`, `shineProgress`, `dissolveAmount`, ...) show in the edit view as you drag the field. The ones that
  move on their own (wave, wobble, glitch, hologram, wind) read a clock, and the world's clock stands still in the edit view, so
  the editor gives the renderer a clock of its own for them (`Renderer::set_fx_clock`): they move while you tune them. **View button >
  Animate effects in edit view** (on by default) switches it off, and then they stand at time 0 until Play. It changes only what is
  drawn: the world clock, the scene, the undo history and Play are untouched, and with the system's reduce motion on the moving
  effects stay still as in the game (the editor clock is not used). A screenshot of the edit view therefore shows the effects at the
  editor clock's time, which differs from one capture to the next; with the toggle off they are drawn at time 0 (deterministic;
  the editor autotest runs with it off).
- **When a preview stops.** A running motion or reveal preview stops before any command that is not read-only or whose name
  starts with `scene.`, `entity.` or `prefab.`, so a connected agent's commands and an Inspector edit end it (the element goes back
  to its authored values).
- **Tracks.** The `UiMotion` and `SpriteFx` numbers, colours and preset enums are animatable like every other serialized field:
  record mode (REC) turns an Inspector change of one of them into a key, and a clip with a `SpriteFx.flashAmount` or
  `SpriteFx.outlineWidth` track plays it on the Animator. There is no motion-preset shortcut in the panel; tracks are made by
  recording. The `Text` Inspector has no markup toolbar, so there are no effect-tag insertion buttons.

**Autotest.** Section U3 of `fa_editor_autotest` selects a button with a `UiMotion`, clicks Preview and checks that the element is
posed, the scene is not marked changed, no undo step was added and its Transform is the authored one; a second click and a new
selection put it back. It does the same with Preview all appear on a panel with two rows, and with Preview reveal on a Text
(mid-preview `Text.revealElapsed` is above 0, a second click, a Copy, a command that writes files and a save each stop it before they read the Text, the pasted copy and the saved file hold the scene's own value, and a short reveal ends by itself), and checks that View button > Animate effects in edit view sets the renderer's fx clock.
