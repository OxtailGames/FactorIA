Part of [EDITOR.md](../EDITOR.md): The Voxel panel and the Blockout panel, the editor's two modeling documents.

# Editor: Voxel and Blockout panels

## Voxel panel

Panels > Voxel opens a voxel document (`*.voxel.json`, [MODELING_VOXELS.md](../modeling/MODELING_VOXELS.md)): type its path and press Open,
or double click it in the Project panel. **Reload** reads the file again. Under the path are the size in cells, `voxelSize`, the pivot and
the number of layers and frames, and a **Bake** button that runs `voxel.bake` (a `.glb` with a palette picture, LODs and a collider hint).
A bake is not an undo step: it writes new files and the document stays as it was. It runs in a child `factoria` process on a worker thread
(the one the Project panel's actions use), so the window keeps drawing: **Bake** is off while it runs, **Cancel bake** shows beside it, and
the Project panel lists the files when it ends. It reads the document when it starts: an edit made while it runs may not be in the model
(bake again). The editor needs the `factoria` executable next to it; without one the editor shows the error.

Below come a column of foldable sections and the slice. A panel too narrow for the two side by side puts the slice first and scrolls all of
it as one.

- **Palette**: one swatch per colour (index 1 up; index 0 is "no cell"). Click a swatch to pick the index the left button paints.
  The **Colour** field and the Roughness, Metalness, Emissive and Transparent sliders change that entry when you let go of them
  (`voxel.set_palette`: one step per change, not one per frame of the drag). **Add a colour** adds a grey entry at the end.
- **Layers**: a list with a **Visible** box on each row; a click selects a layer. **Add a layer** (`voxel.add_layer`), **Remove** takes the
  selected one out of every frame (`voxel.remove_layer`), and the Name field renames it. A layer cannot be locked: the document has no
  such setting.
- **Frames**: a click selects a frame, **Add a frame** adds an empty one, **Duplicate** copies the selected one (`voxel.add_frame`),
  **Remove** deletes it, and **Duration (s)** changes its length.
- **Brush in the viewport**: the tools of the next section and **Show the model in the viewport**.
- **The slice**: the cells of one Y layer of the selected layer and frame as a grid of x (columns) by z (rows, z = 0 at the top).
  **Layer Y** picks the slice. **Zoom** sets the size of a cell, the mouse wheel and a pinch zoom at the pointer (two fingers on a trackpad
  move the slice, and zoom with Ctrl or Cmd held), a drag with the middle button, or with Space held, moves it, and **Fit** shows it all.
  The other visible layers show dimmed under the selected one (the ghost is kept per document, frame, layer and Y; on a big slice, more
  than 2^18 cells read for one Y, it is not drawn while the Y slider is held and appears when you let go). Hold the left button and drag
  to paint the picked palette index, hold the right button to erase (Esc cancels the stroke, and so does the window losing the focus).
  The stroke is drawn at once but written when you let go: **one `voxel.set` and one undo step** however many cells it crossed.

The panel never writes the file itself, so it has no unsaved state: closing the editor or the project asks nothing about it. Every
edit is a `voxel.*` command (the Console and the AI can make the same one), and the undo entry of an edit is the `restore` the command
returned, run as its own command (`voxel.restore`, or `voxel.set_layer`, `voxel.set_frame` and `voxel.set_info` with the old values), so
Redo works too. Layers and frames are edited with `voxel.set_layer`, `voxel.set_frame`, `voxel.remove_layer` and `voxel.remove_frame`,
each one step. When a command says `restoreSkipped` (it could not keep the previous file) the edit is done but cannot be undone, and the
editor says so, in a message and under the path.
The file is looked at about every 0.3 s of the editor's clock, so an edit from the Console or the AI shows at once. While the game runs
the panel and the viewport tools are read only.

### Viewport tools

The **Brush in the viewport** section of the panel (or the keys 1 to 5 while the viewport is hovered or focused) picks what the left button does in the
3D viewport while the panel has a document open. **Off** (the default) leaves the viewport as it is: it selects entities. The other
modes swallow the left click over the viewport and never select or move an entity:

| Mode (key) | Click or drag | With Shift |
|---|---|---|
| **Add** (1) | puts the palette index on the cell in front of the face under the mouse, on every cell the drag crosses | removes the voxel under the mouse |
| **Remove** (2) | removes the voxel under the mouse | adds, like Add |
| **Paint** (3) | recolours the voxels under the mouse (never adds one; `voxel.set` with the cells the layer holds) | none |
| **Box** (4) | press on one cell, release on another: fills the box between them (`voxel.box`, a "W x H x D" label shows its size) | carves it (colour 0) |
| **Extrude** (5) | click a face: pushes it out one layer (`voxel.extrude_face`) | pushes it in one layer |

The keys work while the viewport is hovered or focused, also while the mode is Off. The tool works only while the Voxel panel is shown (not
behind another tab), the game is not running and no bake runs (it reads the file). On a hidden selected layer it does nothing and says so.

Alt+click picks the colour of the voxel under the mouse (it becomes the palette index the tools write), `[` and `]` step that index,
and Esc takes an open stroke back. Edits go to the **selected layer and frame**, with the selected palette index.
**One stroke is one command and one undo step**: the cells a drag crosses are kept (each once) and sent as one `voxel.set` when the
button is let go; a stroke is cancelled, with nothing written, by Esc, by changing the mode, by opening another document and by closing
the panel. A drag casts a ray for every few pixels the mouse moved, so a very fast drag can skip a cell.

**What the mouse points at.** The document stands at the world origin, with no rotation and no scale: the cell (x, y, z) fills the world
box from `(x, y, z) - pivot` to `(x + 1, y + 1, z + 1) - pivot`, times `voxelSize`. The ray of the pixel walks the cells of the visible
layers of the shown frame (the 3D grid DDA of `voxel.raycast`) and meets the **ground**, the plane y = 0 (the row of cells at the
pivot's Y) inside the document's footprint. The nearer of the two wins, a voxel on a tie. Add and a filling Box act on the cell in
front of the face that was hit, or on the ground cell; the other modes act on the voxel that was hit and have no target on the ground
(an empty document is built from the ground). A cell outside the grid, or a voxel that is on another layer than the selected one, does nothing and
the panel says why (`voxel.resize` makes a document bigger).

**The model in the viewport.** While the panel is open, "Show the model in the viewport" draws the visible layers of the shown frame:
the greedy mesh of `voxel.bake`'s mesher, rebuilt only when the document or the frame changes. It is drawn as flat-shaded overlay
triangles sorted back to front, not as a scene entity: the editor has no way to show a mesh that is not in the scene, and a stand-in
entity would be saved into it. So the model has no depth test against the scene (it is over the other entities), and past 12000
triangles, or a grid of more than about four million cells, only the document's box is drawn. The cell the mouse points at is outlined
and a Box or Extrude shows what it will do. None of it is saved.

## Blockout panel

Panels > Blockout opens a level document (`*.level.json`, [MODELING_LEVELS.md](../modeling/MODELING_LEVELS.md)): type its path and press
Open, double click it in the Project panel, or select a `LevelGeometry` entity and press **From selected entity**. **New** makes an empty
document at the path (`level.create`, which never overwrites a file) and **Add to scene** spawns an entity whose `LevelGeometry` shows
the open document (one Undo step of the scene). The panel never writes the file: every button runs a `level.*` command, so the file,
the live level in the viewport and Undo are one path, and an AI or the Console makes the same edit. **Every edit is one Undo step**
(Ctrl+Z puts the file back byte for byte with `level.restore`, Ctrl+Shift+Z does it again); an edit that cannot be undone (the old
file was too big to keep) says so under the path and clears the redo steps. The panel reads the file again when its time or size
changes, and a file under 256 KB is read again and compared on every check (a rewrite in the same second and of the same size still
shows), so an edit by the Console shows at once; a file that fails to load keeps the message "press Reload" under the path and is read
again by itself. While the game plays the buttons are off.

**Big documents are written in the background.** An edit of a level file over 16 KB, or of a voxel model over 16 KB or of 262,144 cells
(64 x 64 x 64) and more, runs on a thread, so the release of a stroke or a press such as a brush's Lock does not wait for the file: the
panel and the viewport show the result a moment later. Its Undo step is there from the press, a refused edit is told then and leaves no
step, and whatever must see the file (the next press or key, Undo, Play, Save, a command from the Console or an AI, closing) waits for the
write first. Undo and Redo of these edits still write in the press.

From the top, in foldable sections:

- **Viewport tool**: the modes of the Level tool as buttons (see below) and the operation, add or subtract, of a new brush.
- **Grid and guides**: the grid size in metres (0.001 to 100; saved in the document, one Undo step) is the step the Level tool
  snaps to (Ctrl held turns snapping off, or on if the **Snap to the grid** box is off). The **Character guides** are under it,
  described in their own section further down.
- **Check**: **Check level** and its findings, also described further down.
- **Brushes**: **Add brush** adds a brush of the chosen kind and operation at the origin, **Delete** removes the
  selected ones (`level.remove_brush`). The table lists each brush's name (or id), kind, operation, group, a **Lock** box
  (`level.set_brush`) and whether its group is hidden. A click selects the brush and every brush of its group, Alt+click only the
  brush, Ctrl or Cmd+click adds or removes one. A locked brush, or one in a hidden group, is not picked by the Level tool.
- **Groups**: a click chooses a group, its name is edited below the list, **Visible** off makes the Level tool draw no outline for its
  brushes and never pick them, and **Locked** stops the tool from editing them (the built level, the game and the collision still have
  every brush; `level.group`). **Group selection** puts the selected brushes in a new group named in the field, **Ungroup** dissolves the
  chosen one and its brushes move to its parent.
- **Materials**: a list of the slots, and for the chosen one its colour (`#rrggbb` or `#rrggbbaa`), texture path, `*.material.json` path
  and metres per tile, each applied when you leave the field (`level.set_materials`). **Assign to selection** gives the selected brushes
  that slot on every face (`level.set_material`), **Add slot** and **Remove slot** (the faces fall back to `default`) change the table.
- **Edit the selection**: **Hollow** turns the one selected box or cylinder into a room with walls of the given thickness, optionally
  open at the top (`level.hollow`); **Mirror** mirrors the selection across the plane `axis = at`, keeping the original or, with Keep
  original off, mirroring it in place (`level.mirror`); **Array** adds copies, each one a step further (`level.array`); **Clip** cuts the
  one selected brush with the plane `dot(normal, p) = offset` of the level's space and keeps the part below, above or both (`level.clip`).

## Level tool

The **Viewport tool** section of the Blockout panel (and the number keys over the viewport) chooses what the mouse does in the viewport of the
open document: **1 Select**, **2 Draw box**, **3 Draw polygon**, **4 Face**, **5 Edge**, **6 Vertex**, **7 Move**, **8 Rotate**,
**9 Clip**, **0 Hollow**. W, E, R and Q hand the viewport back (mode Off), as does pressing the active mode button again; the tool is only
on while the Blockout panel is shown with a document, the game is stopped and the document's `LevelGeometry` entity is in the scene. Where the
Voxel tool is available the number keys belong to it. The tool draws with the overlay only (a grid on the working plane, the sharp edges
of every visible brush, the handles of the selection, a preview of the gesture) and shows its hint and any error at the top left of the
viewport.

- **Select**: click a brush (its group is selected with it), Shift adds it or, when all of it is already selected, takes it out, Alt picks one brush out of its group.
- **Draw box / polygon**: press and drag a rectangle on the ground, or on the face under the mouse (the brush sits flush on it), release,
  move up or down for the height and click. A polygon is clicked point by point, Enter closes it, then the height; Backspace takes the last
  point back. The new brush takes the panel's operation (add or subtract) and is selected.
- **Face, Edge, Vertex**: drag a face of the selected brush along its normal, or an edge or corner within about ten pixels of the mouse (the distance is measured in pixels on the screen, so a corner can be
  grabbed from beside the silhouette of its brush; one behind the first surface the mouse sees is not offered). X, Y or
  Z held keeps an edge or corner on that axis.
- **Move, Rotate**: drag the selection on the ground (X, Y or Z held moves along that axis). Rotate: drag round the centre of the selection
  to turn it about Y (hold X or Z for that axis), in steps of 15 degrees; Esc cancels.
- **Clip**: with a brush selected click two points; the plane goes through them along the view direction, the preview shows the part
  that stays, Tab changes the side, Enter cuts (`level.clip`).
- **Hollow**: Enter on the selected box or cylinder makes it a room with the thickness of the panel's field (`level.hollow`).

Everything snaps to the document's grid size (`gridSize`, 0.25 m by default) unless Ctrl is held; Esc drops the gesture and nothing is
written. **One gesture is one command and one Undo step**: the release or the click runs a `level.*` command, so the file, the live level
and Undo stay one path. A drag of one brush is `level.set_brush`; a gesture that changes several brushes writes the whole document with `level.restore`.
Either way the editor reads the file first and, if it is no longer the document the gesture started from (the Console or an AI edited
it meanwhile), refuses, says so and reads the file again instead of overwriting (the file is compared just before the write, which makes the window small, not zero); the grid size field and the character guide edits
check the same way. While a Clip is open and the mouse is over the viewport, Tab flips the kept side and is not used to move between fields. A drag that would make an invalid brush shows the model's error (the JSON
pointer and a hint) and changes nothing.

Limits to know:

- A brush in a hidden group is neither outlined nor picked, but it stays in the live level in the viewport: the level is built from the
  whole document, so hiding is a rule of the tool, not of the picture.
- The tool works in the document's own space. It uses the world matrix of the `LevelGeometry` entity, so a moved or turned entity is
  fine, but a scaled entity is not accounted for (the grid and the drags are in the document's metres, not the scaled ones).
- The guides of the grid panel are drawn by the viewport too: see Character guides.

The model behind it (picking, work planes, drag edits, the clip plane, the outline) is `tools/editor/src/level_model.h`, unit tested
without a window; the autotest sections L1 and L2 drive the panel and the tool in the real editor.

## Character guides, Check and Play from here

The **Grid and guides** section of the Blockout panel holds six numbers of the character the level is made for: height, radius, step
height, slope limit, jump height and reach. A number the document sets (`guides` in the file) wins; one it leaves out comes from the
`CharacterController3D` of the entity the `LevelGeometry` names in `guideEntity`, then from the first `CharacterController3D` of the
scene (scaled by its Transform), then from the defaults; each row says which. Editing a number writes the document (one Undo step, a
`level.restore`; a number outside its range is clamped and the editor says what it was set to) and **Clear** on a row, or **Clear guides**, takes it out again. The viewport draws, only while the mouse is over a
surface of the level (its built cells; other meshes and terrain are not used for the guides) and no drag of the Level tool is running: the **capsule** at the point (green
where the body fits, red where a ceiling is lower than its height), the **step** height, the **jump** arc from the first floor edge
ahead of the point, walking away from the camera up to 12 m (or from the point itself when there is none) (green when a floor lies under where it lands), the **reach** ring and the **slope** of the surface (an arrow and the angle, green where
the character can walk it). The casts go through the built cells, so a ceiling cut by a Subtract brush is right.

**Check level**, in its own **Check** header under the guides, runs `level_check` (leaks, slivers, reach) on its own thread over a copy of the document, so the editor does not wait. It
measures with the body the panel shows, which is not always what the bare `level.check` command uses: the command takes the document's
`guides` and then the defaults, and does not look at the scene's character. The result lists each finding with its severity, message and
hint, and says "out of date" once the document changes (**Focus** is off then: run Check again). **Focus** on a finding selects its brushes and marks the place in the viewport (a
box, a circle, or an arrow at the edge when it is off screen, with the coordinates in a note under the list). The editor has no free
camera, so Focus cannot move the view; **Show in the viewport** turns the marks off.

**Play from here**: right click a surface in the viewport (a click, not a drag) and choose **Play from here**, or press **Shift+F5**
(the Play menu shows it as "Play from here (Shift+F5)") to use the middle of the viewport. The point can be on the level, any mesh entity or a `Terrain3D` (the scene's first 4096 meshes are searched; past that the editor says the result may be partial). It needs a player: the `guideEntity` of the level, else the first
`CharacterController3D`, else the first entity tagged `Player`. The editor starts Play, puts that entity's feet on the point, turns it
to look the way the mouse ray ran (away from the camera), clears its velocity, and Stop gives the edit scene back. Without a player it says what to add and does not
start.

Autotest section L5 drives the body, the capsule cast, Check, Focus, the stale mark and Play from here in the real editor; the maths is
`tools/editor/src/level_guides.h` and `surface_pick.h`, unit tested without a window.

## Painting on a model

**Paint**, a checkbox over the picture of the Model panel (Panels > Model, [Model panel](EDITOR_ANIMATION.md#model-panel)), turns the panel into a brush for the open
model. It paints through the `model.paint.*` commands ([MODELING_EDITING.md](../modeling/MODELING_EDITING.md), "Painting"), so an AI and a person can paint the same
model in turns.

- **The mouse.** A **left drag** paints, a **right** or **middle drag** orbits and the wheel zooms. **Alt+click** (or **Pick value** and a click) takes the colour
  or value the view shows there. **Escape** drops the stroke in progress. A drag that starts beside the model begins where it reaches it.
- **The view.** **Channel in view** picks what the model shows: base colour, roughness, metal, height or emission (the last four unlit). A ring follows the
  surface with the brush's size, with one more for every mirrored copy.
- **Brush.** **Radius** (metres on the surface), **Hardness**, **Opacity** and **Eraser**. Going over a spot again within one stroke adds nothing.
- **Channels.** Every ticked channel is painted at once, each with its own colour or value.
- **Symmetry.** **X**, **Y**, **Z** mirror every stroke across that plane of the model.
- **Stencil.** A picture of the project (typed, dropped from the Project panel or picked), with **Size**, **Rotation** and **Tint with the colour**. **Place**
  and a click put it on the surface; strokes then reveal it there and **Stamp** paints all of it.
- **Layers.** The top layer first; the picked one is painted. **Add layer**, **Up**, **Down**, **Fill** (the ticked channels on the whole layer), **Remove...**
  (asks first), and the layer's opacity and blend mode.
- **Replace foreign file** lets the commands bake over a `.glb` that the engine did not make (it has no recipe in `assets.json`), the same switch as in the Modeler's
  toolbar. A `.glb` the engine baked is baked again either way, so edits made to it in another program are lost: keep those in a file of their own.

Opening paint mode evaluates and unwraps the model on a worker thread ("Preparing..."), which takes seconds on a dense one. While the button is down the picture
shows the stroke and nothing is written; letting go runs ONE `model.paint.stroke` ("Painting..." while it runs and bakes), which writes what the picture showed. The
first stroke of a model also gives it its texture. A stroke holds at most what one command takes: the panel says so when it is full. Nothing is painted while the
game plays. When something outside the editor writes the model or its painted files (the CLI, an AI's own process), the panel reads them again; a stroke that would
start on the old files is refused with a message. One already in progress is painted on the new files, so what is written may differ from what the picture showed.

**Undo.** A stroke, a stamp, a fill and every change to the layers are one step of the editor's Undo each, which puts back every file the command wrote. When a
painted layer, an image document or the model was changed since by something else, the step is refused and nothing is written; a baked file (`.glb`, a flattened
`.png`) that changed since is baked again. The steps keep the file contents in memory, up to 256 MiB: past that the oldest are forgotten.

### Painting in the scene

**Paint in the viewport**, in the **Model paint** section of the Inspector, paints the selected entity's model in the viewport, among the lights and neighbours of the
scene. Every entity with a `MeshRenderer` has the section, folded, below its components; **Panels > Model paint** opens it and arms the brush. The `.glb` must be
baked from a model document (`model.create`, then `model.bake`); for anything else the section says what to do. The brush, channels, layers, stencil, symmetry and
**Replace foreign file** are those of the Model panel's **Paint**, with the same settings, the same `model.paint.stroke` and the same Undo steps; they show while the
brush is armed. There is one brush: arming it turns **Paint** off in the Model panel, and turning it on there gives it up.

- **The mouse.** A left drag on the model paints; Alt+click, the pickers, **Place** and Escape work as in the Model panel. A click on another entity selects that one
  and gives the brush up.
- **Giving it up.** Another selection, Play, closing the Inspector, another viewport tool or Escape give the brush up (a first Escape lets go of **Pick value** or
  **Place**, and one during a stroke only takes the stroke back). Another tab in front of the Inspector does not.
- **The view.** The viewport is the game's camera: it does not orbit. To reach another side, turn the entity or move the camera (with the brush given up, the gizmos work),
  or paint that side in the Model panel, which orbits.
- **What hides the brush.** Another mesh or a `Terrain3D` in front of the model: the section says which one, and nothing is painted through it. Sprites, particles,
  voxels and UI are not considered. A drag that passes behind something goes straight on from the last point to the next.
- **Scale.** The radius is in metres of the model, not of the world: on a scaled entity (or under a scaled parent) the brush
  covers as much more or less, and on an uneven scale the ring is stretched with the model. A mirrored entity (a negative
  scale) is drawn and painted from outside like any other: the ring under the mouse is the mirror image of the one on the
  plain model. A scale of zero has nothing to paint.
- **What is shown.** `MeshRenderer.texture` and `material` draw instead of the model's textures, and `color` and `tint` multiply them: the section warns. An animated
  model is painted at its rest pose. The layers of every entity that shows the same `.glb` change together.
- **Play.** Play gives the brush up; a stroke already let go is written after **Stop**.

While the button is down the model shows no paint yet in the viewport, only the brush; letting go writes the stroke and the renderer reads the `.glb` again.

## Drawing an outline

**Draw**, a checkbox next to Paint in the Model panel (Panels > Model, [Model panel](EDITOR_ANIMATION.md#model-panel)), makes and edits `outline` nodes by hand: a closed
shape, with holes, that becomes a solid whose surface rises from the border ([Outlines](../modeling/MODELING_SHAPES.md#outlines-outline-and-modelfrom_outline)).
Picking `outline` next to **Add** and pressing Add turns Draw on too, and so does **Edit in the view** next to the `points` or `holes` of a picked node. Draw and
Paint are never on together.

**The view.** **Front**, **Side** or **Top**, without perspective, over a grid. **Grid** sets the step points land on (1 cm to 1 m, or Off), in metres of the plane
drawn on. The right and middle buttons move the view, the wheel zooms and **Frame** centres it again. The cursor's position in metres is shown in the corner.

**A new outline** (no outline node picked):

- Click to add points one by one, or hold the button and drag to leave a point every few pixels (a straight drag keeps its two ends).
- A click on the first point, **Enter** or **Close** closes the shape. **Backspace** takes the last point back, **Escape** or **Cancel** drops the drawing.
- Closing writes one `model.edit` that adds an `outline` node at the top level of the model, turned to face the view, with its points around the middle of the
  drawing and `position` where you drew it: one Undo step. Nothing is written before that. The new node is picked, so its points can be edited at once and its
  `thickness`, `profile` and the rest set in the right column.

**An existing outline** (its node picked, in the operations list or because it was just drawn):

- Drag a point to move it. Click an edge to add a point there (drag on from the same press to place it). Pick a point and press **Backspace** or **Delete** to
  remove it; an outline and a hole keep at least 3.
- **Add hole** draws a loop inside the shape, closed like the outline. **Remove hole** drops the hole of the picked point. Holes are kept when points move.
- **New outline** lets go of the node, so the next clicks draw another one.
- Every gesture is one `model.edit` and one Undo step. Points are edited in the node's own plane, wherever its groups, `position`, `rotation`, `scale` and `align`
  put it; modifiers over it (mirror, array, bend...) change the mesh but not the lines. The view turns to face the node when you pick it; one seen edge-on says so.
- Points written with a knob (`$knob`) are shown and not edited.

**Keys.** Enter, Escape, Backspace and Delete act on the drawing while the Model panel has the focus (a click in its view gives it).

**Crossings.** Edges that cross are drawn red while you draw or drag. A shape the operation would refuse (edges that cross or touch, a repeated point, a hole that
leaves the outline) is not written: the panel shows the message `model.edit` would give, and the drawing stays to be corrected. A drag that would leave such a
shape is put back.

While a drawing is open, the editor's Undo still walks the document's steps and keeps the drawing: use Backspace to take back points. Opening another document
or turning Draw off drops it. A change to the model from outside (an AI, the CLI) drops a drag in progress.
