Part of [EDITOR.md](../EDITOR.md): The asset panels: project, image, vector, sound and music.

# Editor: panels

The lightmap, terrain, cells, scene settings and graph panels are on [Editor: world panels](EDITOR_PANELS_WORLD.md).

## Project panel

Panels > Project (a tab next to Console; the Panels button reopens it). A folder tree on the left, with the number of files
of each folder (**Project** is every file; hidden folders, `build`, `node_modules`, `dist` and `export` are left out), and
on the right a grid of tiles: a thumbnail for pictures, a badge (`WAV`, `JS`, `SCN`, `PFB`, `MAT`...) for the rest, and a
mark in the corner of an asset made by a recipe that is out of date or whose source is gone. Hover a file for its path,
type and size. The project is read off the editor's main thread, so the window never stops; up to 50,000 files are listed,
and the count line says so when a project has more.

- **Type filter** (all, texture, audio, font, mesh, script, scene, prefab, material; the same types as `assets.list` and the
  Inspector's file lists, one classifier: `asset_type_of`) and **search** (case-insensitive part of the path; a search looks
  through the whole project, not only the chosen folder). **Sort** by name, type or size, and **Desc** to reverse it.
- **Keyboard.** The folders and the files work like the Hierarchy: the arrows move, Home, End and the page keys jump,
  typing goes to the name that starts with those letters, left and right close and open a folder, Enter opens the file and
  Delete asks to delete it.
- **Meaning** (the checkbox next to the search box): the search box then takes a description, `a red potion`, `footstep
  on gravel`, `short loud sound`, and the panel runs `assets.search` (the command the AI uses) instead of matching the
  path. The first search measures the pictures, sounds and models that have no features yet, on its own thread (the
  panel says "Searching..." and stays usable); the features are cached in `.factoria/assets-search.json`, so the next
  search is instant. The files are listed best first, one row each: the thumbnail, the path, the score with the reasons
  (`colour blue, name potion`) and the caption of `assets.json`. The type filter still applies; rows drag, open and
  show their right-click menu like the tiles. The chosen folder is ignored: it searches the whole project. It searches again when the query, the type or the project's files
  change. `(some files not measured yet: search again)` means the project has more new files than one search measures
  (1500): the next search measures the rest. See docs/ASSETS.md, "Finding an asset: assets.search".
- The list is read again on **Refresh**, when the window gains focus and after the editor itself writes or deletes a file (a
  command that changes files, such as `fs.write`, `fs.delete`, `prefab.save` or `scene.save`, from you, the Console or the
  AI; or Save). A file another program adds shows up on Refresh or when you come back to the window. The chosen folder, the
  selected file and the scroll stay.
- **Regenerate** makes the selected asset again from its recipe; with nothing made selected it becomes **Regenerate stale
  (N)**. When the source of an asset changes, a notice offers the same.
- Thumbnails are decoded off the main thread, only for the files on screen, and at most 48 MB of them are kept.
- **Rename and move** (files and folders), with every reference rewritten (`assets.move`, docs/ASSETS.md, "Renaming and
  moving files"). **F2**, or **Rename** in the right-click menu, edits the name in place with the part before the extension
  selected; Enter renames, Escape leaves it, and a name that cannot be used says why under the field (empty, `/`, another
  extension, taken). **Drag** files or a folder onto a folder of the tree (**Project** is the root) to move them there; Ctrl/Cmd
  and Shift select several files to drag together. A folder does not go into itself. When more than one other file would be
  rewritten, the editor asks first and says how many. The panel then shows the file where it is, the open scene and the
  open documents follow, one **Undo** takes it all back, and each mention that could not be rewritten goes to the Console.
  Every move (also the AI's, the Console's, Undo and Redo) works in the background and commands wait for it; while it writes
  and the open scene follows, key presses, clicks, Play and saving are left out. Refused while the game runs and while a
  document that would be rewritten has unsaved changes; an Undo refused for a reason like that stays to be tried again. **Delete** still takes one
  file at a time.
- **Drag a file** (its project-relative path). Onto an Inspector file field: only a file of the field's type is taken (a
  picture on `Sprite.texture`; a sound there is refused) and it is written like picking it from the list. Onto the Viewport:
  a `.prefab.json` is spawned with `scene.spawn {prefab, position}` and the new entity is selected (one Undo step). The
  position is the world point under the mouse: in 2D on the z = 0 plane; in 3D where the mouse ray meets the ground plane
  (y = 0), and 10 units in front of the camera when it misses it (the ray points up or the ground is farther than 1000
  units). Other types do nothing on the Viewport (the tooltip says only prefabs).
- **Drag an entity from the Hierarchy onto a folder** to save it as a prefab there (`prefab.save`,
  `<folder>/<entity id>.prefab.json`; onto **Project** it goes to `prefabs/`). One entity at a time, not while the game
  runs, and never over a file that exists: the pointer says why. Undo deletes the file, unless it changed since.
- **Double-click** a `.scene.json` to open it (with the same "Unsaved changes" question as File > Open Scene).
- **Sprite sheets.** Select a picture that has a `sheet` entry in `assets.json` and a strip appears under the file list: a menu
  of its clips ("(all frames)" first) and the chosen clip playing, frame by frame at the clip's `fps`, the way a
  `SpriteAnimator` plays it (same code: padding and a non-looping clip's last frame included), with the frame number and
  range. A picture without a `sheet` entry shows no strip.
- **Right-click** a file (or the menu key): **Show in Finder** (Explorer, file manager), **Copy path**, **Regenerate** (a
  made asset; off, with the reason, when an input is gone), **Check art** (a picture), **Delete...** (asks first, then `fs.delete`;
  it is not an Undo step, the file is gone from disk; the question lists up to ten references that would point nowhere, from
  `project.graph` ("Checking what uses it..." while it reads the project, "and N more" past ten), and the art actions of its type, each a popup with the main options of
  the command, **Preview** (the command's `dryRun`: it lists what it would do and writes nothing) and a button that runs it:
  - a video (`.mpg`, `.mpeg`): **Make sprite sheet...** (`image.sheet_from_video`: frames per second, the best looping part,
    the background to remove, where to save; the default is `<video>_sheet.png` next to the video);
  - a `.png`: **Fix sheet...** (`image.sheet_fix`: pivot at the feet, centre or kept, keep the walk's own motion, mirrored
    frames found automatically or off, the new speed, the grid when the picture has no `sheet` entry; it writes
    `<name>_fixed.png` and keeps the original. Saving over the picture itself needs the **Replace the original** box);
  - a `.png`, `.jpg`, `.jpeg`, `.bmp` or `.tga`: **Trace to vector...** (`vector.trace`: colours, the smallest area kept, a **Pixel
    art** button; it writes the SVG next to the picture and opens it in the Vector panel. A second trace of the same picture
    stops with the command's own "already exists" message until **Replace it if it exists** is ticked);
  - a `.glb`, `.gltf` or `.model.json`: **Retopologise...** (`model.retopo`: faces, mirror, the angle of hard edges, the UVs,
    whether to bake the original's maps and their size, where to save; see
    [Modeling](../modeling/MODELING_GAME.md#new-topology-with-the-originals-detail-modelretopo)). It has no **Preview**, as the
    command has no `dryRun`, and the popup stays open with the report (distances, seam in sight, maps and warnings) until you
    close it.

  The command runs in a child `factoria` process (the same way as the Level generator's seed sheet), so the editor stays
  responsive; the popup shows the time it has taken and a **Cancel**. When it finishes a notice says what was written and
  the next step, the Project panel lists the new file, and a failure shows the command's own message and hint in the popup.
  A result that arrives after you changed project is dropped. Without the `factoria` tool next to the editor the popup says
  so and runs nothing.

## Image panel

Panels > Image opens the Image panel; double-clicking a `*.image.json` in the Project panel opens that document in it
([IMAGES.md](../IMAGES.md)). It opens as a tab over the scene and edits ONE document at a time. Tools are on the left, the
canvas in the middle and layers, art tools, inspector and art check in a column on the right.
Every edit runs the same `image.*` command an AI would call (`image.layer.*`, `image.paint`, `image.select`, `image.edit`) and the
brush, fill and transform use the code of `fa/tooling/image_paint.h`, so a stroke, a fill or a selection made with the mouse is the
same pixels the command writes. The picture on the canvas is drawn by the one compositor (`composite_image_document`), never a second
one. An edit writes the document (and the layer's PNG) as it happens; the baked picture next to the document is written only by
**Save** (the toolbar shows "baked" or "not baked"; the tooltip of "not baked" says why: stale, missing...), like `image.save`.

- **Toolbar.** The document (a menu of the project's `*.image.json`), **New** (a name and a square size: `image.create` makes `assets/<name>.image.json` with a white background layer),
  **Save**, **Reload** (re-reads the files; the panel also re-reads them by itself when they change on disk and no gesture is
  running), **Fit**, **1:1**, a zoom percentage, **Grid** (a pixel grid from 800% up) and **Checker** (the transparency
  checkerboard).
- **Canvas.** The wheel zooms around the pointer, Ctrl+wheel (a trackpad pinch) too; Shift+wheel and a sideways wheel pan, and so do
  the middle button or Space + left drag. Above 100% the picture is drawn with nearest-neighbour sampling, below it smoothed. The
  selection is outlined with marching ants (they crawl up to 3000 edges, stand still above that, and a selection of more than 60000
  edges is shown as a tint only); **Tint** shows it as a tint as well.
- **Tools** (left column, shortcut in brackets): Move (V), Brush (B), Eraser (E), Fill (G), Picker (I; Alt+click picks with any
  Brush, Eraser and Fill), Rectangle and Ellipse selection (M, Shift+M), Lasso and Polygon selection (L, Shift+L; a click on the first
  point, a double click or Enter closes a polygon, Esc drops it), Magic wand (W) and Transform (T). `[` and `]` change the brush size. The options bar above the canvas has
  the brush colour, size, hardness and opacity, the wand's tolerance and contiguous switch, and the selection operation.
- **Painting** draws on the selected layer, inside the selection if there is one, as one undo step per stroke. On an `indexed` layer
  the brush paints palette indices only (hardness and opacity do not apply). A locked layer or a layer that is not `pixels` or
  `indexed` is not painted on (the status line says why). The right mouse button paints, erases and fills with the secondary colour
  (X swaps the two).
- **Pixel-art tools** (a document with a palette). The **Grid** box draws the pixel grid from a zoom of 800% (a stronger line every 8
  pixels, or at the tile size in a tile document) and the tools that work on one pixel (Fill, Picker, Magic wand) outline the pixel
  under the mouse; the picture is always drawn with nearest-neighbour filtering when zoomed in. The **Tiled** box shows the picture
  repeated 3 x 3 so the seams show (a `tile` document opens with it on; the tools still work on the middle copy). A document that
  has a `tileset` layer gets a **Terrain preview** under the layer list: a small map painted with the sheet's tiles, each one chosen
  from its neighbours by the same autotile rules the `Tilemap` uses.
- **Palette bar** (under the canvas, for a document with a palette). A swatch: left click = primary colour (white frame), right
  click = secondary colour (orange frame). **+** adds a colour at the end (hex and optional name, `image.palette`), **Edit** changes
  the primary colour (every pixel that uses it changes with it), **<** and **>** move it (`image.palette.move`: the pixels follow
  it), **Remove** deletes it (`image.palette.remove`: its pixels take the secondary colour, or become transparent when the secondary
  is the same colour) and **Swap** swaps primary and secondary. Each is one undo step and is off while the game plays.
- **Selections.** Plain drag replaces the selection, Shift adds, Alt subtracts and Shift+Alt intersects (the same as the operation
  menu). All (Ctrl+A), None (Ctrl+D), Invert, Grow, Shrink and Feather are buttons of the options bar. The selection is the stored
  selection `image.select` writes, so a command sees it too.
- **Light** (the last row of the options bar). A preview of the picture lit by a normal map, to see what a normal-map
  edit does without leaving the panel ([Normal maps](../images/IMAGES_EFFECTS_COMMANDS.md#normal-maps)). Turn **Light**
  on and pick the layer that holds the normal map (it starts with the selected layer when that is hidden, else the first
  hidden one; `image.normal.generate` adds a hidden layer). The canvas then draws the picture with every pixel
  multiplied by `max(0, 1 + 2 * strength * (n . L - L.z))`, the formula of the `shade` adjustment, with a lamp that
  follows the mouse (a small marker shows it); **Orbit** circles it instead. **Height** is how far above the picture the
  lamp is, **Strength** how strongly the normals change the colour and **Flip green** reads a DirectX map. It is a look
  only: it writes nothing, adds no undo step and stays on while you paint on the normal layer (a stroke in progress on
  the normal layer, or an operation you are still previewing there, shows in the lit picture once it is applied; the
  rest of the picture is live). The lit picture is made on the CPU from at most 640 pixels on the long side, on a thread
  of its own, so it trails a stroke by a little and a big document lights as fast as a small one; the preview says why when there is no picture to light (no layer picked, a
  layer with no pixels...).
- **Provider pictures.** Under the layer list, **Inpaint selection...** and **Generate layer...** ask for a prompt and make what
  `image.inpaint` and `image.generate_layer` make ([IMAGES.md](../IMAGES.md), "Pictures from a provider"): the plan (provider, selection,
  size) is made first, on the same thread as the call and before anything is paid for, so a mistake is shown under the panel as a
  failure with nothing charged; the plan, the cost check and the provider call run on that thread (the
  panel stays usable, a line shows the seconds and a **Cancel** button) and the picture is added as one undo step, selected, as a new
  `provider` layer masked by the selection. The popup shows the estimate for the provider's call (looked up when it opens), and **Make it** is your approval of that cost: the
  spending limits still hold, and a refusal is shown in the panel. The two are off, with a tooltip saying why, when no image provider is configured, the
  configured one cannot inpaint, there is no selection (Inpaint) or the game is running. An answer that arrives after another document
  was opened is dropped with a message instead of being added to it.
- **Transform** shows a box with eight handles around the selected pixels (or the whole layer without a selection): drag a handle to
  scale, inside the box to move, outside it to rotate; Shift keeps the aspect ratio or snaps the angle to 15 degrees. The numeric
  fields of the options bar do the same by value, and the **Nearest** box chooses hard pixel edges (on by default in a document with a
  palette) or smooth ones. **Apply** (or Enter) runs `image.edit` once, **Cancel** (Esc) drops it. Enter and Esc, here and for
  a polygon, work with the keyboard anywhere in the panel or the pointer over the canvas. It works on the pixels of a
  `pixels` layer only; for another kind the status line says to convert the layer first.
- **Layers** (right column, top layer first): a small picture of the layer (made again when that layer changes), a kind badge, an eye (visible), a padlock (locked), the name (double-click to rename),
  a triangle that opens or closes a group; drag a row to reorder it or to drop it into a group; **+ Add** (pixels, indexed, fill,
  gradient, text, group, adjustment), **Duplicate** and **Remove**. The lock and the open/closed state of a group are kept for this
  editor session only, by layer name: they are not in the document. Procedural, svg and provider layers are added with the Console
  (`image.layer.add`); once there they can be selected, reordered, hidden and have their opacity, blend mode and offset edited.
- **Layer inspector.** Visible, clip, opacity, blend mode, offset, and the fields of the layer's kind (colour, text, gradient angle).
  Under it the **Adjustments** and **Effects** lists: add one by type, remove, reorder, and edit each field. A slider previews on the
  canvas while it is dragged, writes nothing until it is released and is then one undo step. The curve and stops fields (`curves`,
  `gradientMap`) are typed as JSON text.
- **Frame timeline** (under the palette bar; a pixel-art document shows it even with one frame). One button per frame, **Add**
  (an empty frame after the current one; the first one makes the picture an animation), **Duplicate**, **Delete**, **<** and **>**
  (move the frame) and a duration box in milliseconds (Enter applies): they run `image.frame.add`, `.remove`, `.move` and `.set`, one
  undo step each. **Play** shows the frames one after the other for their durations: only the frame shown changes, nothing is
  written, and a click on the canvas stops it. **Onion skin** draws the frames before (red) and after (blue) faint under the current
  one; the boxes set how many on each side (0 to 8), how strong the nearest ghost is and whether the frames wrap around. It is a
  preview the bake never has ([IMAGES.md](../IMAGES.md), "Onion skin"). Switching frame only changes what the panel shows and where
  painting goes.
- **Undo and redo** are the editor's (Ctrl+Z, Ctrl+Shift+Z, Edit menu): each stroke, selection, layer edit, adjustment edit and
  transform is one step, and one slider drag is one step. An undo puts back the files the edit changed (the document, the PNGs of
  the layers, the stored selection) from a table the panel keeps in memory; a step of another document opens that document first. The
  editor's stacks hold only a pointer to the step, so the files are not part of a scene's undo history on disk.
- **Speed.** A live stroke, slider or transform writes nothing until it ends, and a thread of its own composes the document.
  A stroke on a `pixels` or `indexed` layer is blended over the rectangles it touched only, between flattened copies of what is
  under and above that layer, made when the layer is selected. That needs a layer without effects, adjustments, masks or clip,
  inside plain unmoved groups if any, nothing above it but `normal` layers and no onion skin. The stroke shown is within one
  level of the composed picture (on a canvas so large that the copies would take over 512 MB at 16 bits a channel they are kept
  at 8, and it can differ by a few levels) and the composed one replaces it when the gesture ends. Anything else shows whole
  pictures, the latest state first, so on a big document the canvas trails the mouse. The status line shows the last composite
  time in ms.
- **Art tools.** The **Art tools** header in the side column (folded until opened) holds the actions that turn a rough picture into clean art;
  every one acts on the selected layer, runs the command an AI would call and is ONE undo step:
  - **Detect pixel grid** runs `image.detect_pixel_grid` and shows the cell size, the offset, the number of art pixels and the confidence, or
    why no grid was found. It changes nothing. When it found a grid it offers **Snap to grid**, which makes the same indexed layer as
    **To pixel art (auto)**.
  - **To pixel art (auto)** runs `image.to_pixel_art` with `pixelSize` `auto`: it finds the grid, snaps the layer to it and writes the
    palette-exact result into the indexed layer "pixel art" (the document needs a palette); the layer it came from is left as it was.
    The **...** button next to it opens the search options (smallest and largest cell, the confidence below which no grid is reported).
  - **Clean edges** (`image.clean_edges`) and **Remove background** (`image.remove_background`) write their result to a new layer above the
    selected one (named "<layer> clean" / "<layer> keyed", its PNG in the document's `.layers` folder) and hide the layer they came from. They
    are for a one-time fix of a finished picture; for a change that stays editable and follows every frame, add the `cleanEdges` or
    `removeBackground` effect to the layer instead (the tooltips say so). They refuse a group, an adjustment and a document with frames.
  - **Check art** bakes the document and opens the **Art check** section of the column.
- **Art check.** It runs `assets.check_art` on one picture and lists every rule: error, warning or ok, with its message and, for a
  rule that does not pass, its hint. A rule that carries a fix has a button named by the fix (for example "Remove the light halo"); a click
  runs the fix's own command with its own arguments (`image.clean_edges` writes `<name>.clean.png` next to the picture and leaves the
  original alone), the section moves to the picture the fix wrote, and checks it again. **Check again** repeats the check after you changed
  the picture. It also opens from **Check art** in the right-click menu of a texture in the Project panel.
- **Eyedropper.** The colour pickers here and in the Inspector have a dropper button: the next press picks the colour
  under it, from the image canvas where the press is on it, else from the scene's picture (what the game drew, without the gizmos); a press
  on neither picks nothing. The arrows move the cursor (Shift: by 10) and Enter picks; Esc gives the dropper up.
- **Field help.** The inspector's `cleanEdges` and `removeBackground` effect fields show their doc string (the one of the command's property) as
  a tooltip.

## Vector panel

Panels > Vector opens the Vector panel; double-clicking a `*.svg` in the Project panel opens that drawing in it, and **Edit in Vector
panel** in the Image panel's inspector opens the svg layer of the selected layer ([IMAGES.md](../IMAGES.md)). It opens as a tab over the scene and
edits ONE drawing at a time. SVG is the document: every edit that is kept runs the `vector.*` command an AI would
call (`vector.add`, `vector.nodes`, `vector.transform`, `vector.set`, `vector.boolean`, `vector.reorder`, ...), so the SVG keeps its ids,
groups, transforms and untouched text exactly as [VECTOR.md](../VECTOR.md) says, and a person and an AI can take turns on the same file.
The picture on the canvas is the engine's own SVG rasterizer (`vector_rasterize`, the one `assets.rasterize_svg` uses), never a second
renderer. While a handle, a slider or a box is being dragged the canvas shows the same command run with `dryRun` on the text in memory;
nothing is written until the mouse is released, and then the edit is ONE undo step. Edits are written to the file as they happen (the
toolbar's **Save** says so); for an svg layer of an image document the edits go into the layer without baking, and **Save + bake**
(`image.save`) bakes the document's PNG. The panel reads the file again by itself when it changes on disk (an AI, the Console, the Image
panel) and no gesture is running.

- **Toolbar.** The drawing (a menu of the project's `*.svg`), **New** (a name and a square size: writes
  `assets/<name>.svg` with a `viewBox`; when that file is there the button reads **Replace**), **Save**, **Reload**,
  **Fit**, **1:1** and a zoom percentage, then the snapping switches **Grid**, **Points** and **Guides** and **Snap...**
  (the grid size and the guides). Grid snaps to a grid of that size in drawing units; Points snaps to the nodes,
  bounding-box corners and centres of the other shapes and to the canvas corners and centre (a point wins over the grid
  and the guides); Guides are vertical and horizontal lines added in **Snap...** by their position. Snapping applies to
  the Pen, the shape tools, node drags and moving shapes.
- **Canvas.** A mouse wheel zooms around the pointer; a trackpad pans, and zooms with a pinch or Ctrl/Cmd; the middle button or
  Space + left drag pan. The picture is a texture of the visible part (plus a margin, at most 4096 px a side), drawn on a thread of its
  own when the drawing changes or, 0.15 s after the view stops, when it no longer covers the view or the zoom changed; meanwhile the old
  one is stretched. The status line shows the selection's size, the zoom and the milliseconds of the last read and picture. With nothing
  selected the arrow keys walk from shape to shape.
- **Large drawings.** Past 600 elements or 128 KB of SVG the command does not run at every move of a drag: the outlines of what moves
  are shown and the command runs once, on release. More than 2,000 selected shapes share one box, a shape of a few pixels is outlined as its box,
  and outlines and anchors stop at a fixed count.
- **Tools** (left column, shortcut in brackets): Select (V), Node (A), Pen (P), Rectangle (R), Ellipse (O), Line (L) and Shape (S).
  Below them the style new shapes start with (fill, an optional line, its width and, when the project has a style palette in
  `assets.json`, the palette's swatches).
- **Select.** A click picks the topmost unlocked shape at the current group level (a click on a shape inside a group picks the group; a
  double click on a group goes into it, a double click on empty space or Esc with nothing selected leaves it). A drag from empty space is a marquee: left to right picks the
  shapes it contains, right to left the shapes it only touches; Shift adds and toggles. The selection's box has eight handles (drag to
  scale, Shift keeps the aspect ratio, Alt scales from the centre), a drag outside a corner rotates (Shift snaps to 15 degrees) and a drag
  inside moves (Shift locks to an axis). The arrow keys nudge by 1 drawing unit, with Shift by 10. Moving, scaling and rotating write a
  `vector.transform` on the selection (the shapes keep their ids and get a `transform`, their nodes are not rewritten). Esc during a drag, or putting the panel away, cancels it and changes nothing.
- **Pen.** A click adds a corner, a drag adds a curve node (the out handle follows the mouse, the in handle is its mirror), a click on the
  first node closes the path, Enter or a double click ends an open path, Esc drops it. A click on the end node of an open path continues
  it from there (from its start, the new nodes are added before the first one and the path keeps its direction). A path needs two nodes.
  The result is `vector.add` (a new path) or `vector.nodes` with `append` (a continued one).
- **Node.** Shows the anchors and handles of the selected shapes. Drag an anchor or a handle; Alt while dragging a handle breaks the link
  to the other handle; a double click on a segment inserts a node there; a double click on a node switches corner and smooth;
  Shift-click and a marquee select several nodes, Delete removes them and the arrow keys push them (1 unit, 10 with Shift). When several shapes are selected a drag moves the selected
  nodes of the shape that was grabbed. The **Nodes** row has Add node, Delete, Corner, Smooth, Symmetric, Break, Join, Close and Reverse:
  each is a `vector.nodes` op (move, handle, insert, delete, convert, break, join, close, reverse, append).
- **Rectangle, Ellipse, Line, Shape.** Drag a box (Shift makes it square or a circle, Alt draws from the centre; Shift on a Line snaps the
  angle to 45 degrees). **Shape** drags out one of the `vector.shape` kinds chosen in the tools column (star, gear, polygon, arrow,
  bubble, ribbon) with `parametric: true`: the element keeps `data-fa-shape` and `data-fa-args`, and the inspector shows its parameters
  (points, inner ratio, teeth, sides, tail...) as live fields that call `vector.shape` with `replace`. Editing its nodes makes it a plain path.
- **Actions.** Rows of buttons across the top, each one command and one undo step: **Shapes** (Union, Subtract, Intersect, Exclude =
  `vector.boolean`; Group, Ungroup, Front, Back), **Path** (Offset..., Simplify..., Smooth..., Mirror..., Outline = `vector.stroke_to_path`),
  **Arrange** (Align..., Distribute...) and **Style** (House style = `vector.style`, To palette, Shade... = `vector.shade`). The
  buttons that need numbers open a small popup with the command's own arguments. A button that cannot act (too few shapes selected)
  is greyed; a command that fails shows its message with the fix in a toast and the status line, and changes nothing.
- **Layers** (right column, in drawing order, the top one first): the elements of the SVG as a tree of groups and shapes, each with an eye
  (hide = `display="none"`), a padlock (lock = `data-locked="true"`: the canvas does not pick or move it), its id (double-click to rename: it
  updates the `href` and `url(#...)` that point to it) and a triangle that opens or closes a group. Click selects (Ctrl, Cmd or Shift toggle a row of the same group level);
  drag a row onto another to reorder it or drop it into a group (`vector.reorder` with `parent` and `before`, which compensates the
  transforms of the old and new group so the picture does not change). Elements with no id show their selector in grey; an edit gives
  them an id first (`vector.assign_ids`, in the same undo step), or **Give them ids** names every one.
- **Inspector** (below the layers): the position and size of the selection (typing moves or scales it), Flip H, Flip V and Rotate 90,
  fill and stroke (a colour popup with the eyedropper and the project's palette, or **none**; a gradient or pattern of the file is named
  and kept until a colour replaces it), stroke width, opacity, fill rule and the parameters of a parametric shape. A slider previews on
  the canvas while it is dragged and is one undo step when released; a colour is one step when its popup closes. With several shapes
  selected it edits them all (the fields show the first one's values).
- **Keys** (while the panel has the keyboard: a press on the canvas or a layer gives it; Enter and Esc also end or drop a half-drawn
  path from the panel's buttons or with the pointer over the canvas): V A P R O L S pick the tool, Delete and Backspace delete the selection, Ctrl+A selects
  everything at the group level, Ctrl+D duplicates (a copy 10 units down and to the right), Ctrl+G and Ctrl+Shift+G group and ungroup,
  Home or F fits the view and = and - zoom, Esc drops the pen path, then the node selection, then the shape selection, then leaves the group. Ctrl+S saves.
- **Undo and redo** are the editor's (Ctrl+Z, Ctrl+Shift+Z, Edit menu), the same stacks as the Image panel's: each edit is one step, and
  an undo puts the files the edit changed back from a table the panel keeps in memory (so a file written byte for byte is restored
  byte for byte); a step of another drawing, or of an svg layer, opens it first. The stacks hold only a pointer to the step.
- **Speed.** A drawing of 600 paths, measured in a Release build on an Apple M-series Mac (the `vector_tests` case "a drawing of several
  hundred paths" prints the times on every run): open and read in about 2 ms, a drag step (the command run with `dryRun` on the text in
  memory) in about 1 ms, the edit written to the file in about 2.5 ms and a 1024 x 1024 picture of the drawing in about 21 ms. A Debug
  build is ten to twenty times slower. The status line shows the last read and picture times. The hit test, the marquee and the snapping
  use the scene read once per edit (bounds and flattened outlines), not the SVG text.
  With 20,000 paths (same Mac, Release) a still panel draws no frame, and a frame of a scroll, a zoom or a drag of a node or of 1,000
  paths takes under 1 ms of CPU; the release of a drag runs its command on the main thread (0.1 to 0.45 s at that size) and the picture
  follows from its own thread (0.4 to 0.8 s).

## Sound panel

Panels > Sound opens the Sound panel; double-clicking a `*.sfx.json`, a `*.audio.json`, a `.wav` or an `.ogg` in the Project panel opens
that sound in it. It opens as a tab over the scene and edits ONE sound at a time. The documents are the source ([SOUND.md](../SOUND.md)):
every edit that is kept runs the command an AI would call (`sfx.tweak` for the knobs, `sfx.edit` for any other field and for adding,
removing and moving list items, `sfx.preset`, `sfx.family`, `audio.edit` for the steps of an audio document, `audio.create` for a
new one), so a person and an AI can take turns on the same file and an edit is ONE step of the editor's Undo. The sound you hear is the
engine's own offline renderer (`render_sound` in `fa/tooling/audio_view.h`, which calls `render_sfx` and the audio document renderer that `sfx.render` and `audio.render` use), never a second synthesizer.
Edits are written to the document as they happen and the picture and the sound follow after a short pause (the render runs on a worker
thread and the last request wins); **Save + bake** writes the WAV (`sfx.render`, with `variants` when the patch has variations, or
`audio.bake`) and its recipe. A plain `.wav` or `.ogg` is shown read-only, with **Make an audio document from this**. The panel reads
the file again by itself when it changes on disk and no gesture is running.

- **Toolbar.** The sound (a menu of the project's patches, documents and recordings), **Save + bake**, **Replace foreign file** (bake
  over a WAV the engine did not make; off by default), **Reload**.
- **Waveform.** Drag to select a range, Shift-drag or middle-drag to pan, the wheel to zoom (Shift + wheel scrolls), click to place the play cursor.
  **Zoom out**, **Zoom in**, **Fit** and **To selection** zoom too. The playhead moves while it plays. A **Spectrogram** (frequency against time)
  can be shown under it, and the measurements (LUFS, peak, true peak, length, centroid, rise, clipped samples, loop seam) are listed from the
  rendered samples.
- **Transport.** Play / Stop (Space while the panel has the keyboard; over the waveform Space held pans with the pointer, and plays when let go), **Loop** and **Selection** (play only the selected range). Playback goes
  through the engine's audio mixer; on a machine with no audio device the null device is advanced by the panel so the playhead still runs.
- **Macros.** One slider per macro of the patch (`brightness`, `tail`, ...) with the macro's doc as tooltip; drag it (double click for 0); the
  edit is debounced and kept as one `sfx.tweak` undo step.
- **Inspector.** Every field of the patch, taken from `schemas/sfx.schema.json`, so a new field of the format appears with its
  description, minimum, maximum and default as the tooltip. Lists (layers, oscillators, effects, modulators, variations) can be
  added to, removed from and reordered. **Start from a preset** replaces the patch; **Make a UI family** runs `sfx.family` with the
  `ui` preset (click, hover, confirm, cancel, error, ...).
- **Variants and A/B.** The variations of a patch are listed with a play button each; two of them can be put in slots A and B and
  heard in turn. **Same loudness** matches their levels by the measured LUFS so the louder one does not win. **Swap** exchanges the slots.
- **Audio documents.** The chain of steps is a list: add a step of any type, move it up or down, switch it off, hear the chain up to
  it, remove it, and edit its fields. A `loop` step shows two draggable markers on the waveform, the loop start and the loop end.
  The source file, the output format and the channel count stand above the steps.

**Autotest.** Section K3 of `fa_editor_autotest` opens a patch, drags a macro knob (one undo step, a brighter centroid), plays and stops,
selects and zooms the waveform, adds variations and compares A and B with and without level matching, undoes and redoes, saves
(the variant WAVs exist), then builds an audio document, adds a step, moves and enables it, drags the loop end marker, undoes it
and saves again (`loopEnd` in `assets.json`).

## Music panel

Panels > Music opens the Music panel; double-clicking a `*.song.json` in the Project panel opens that song in it. It opens as a tab over the scene and
edits ONE song at a time. The document is the source ([MUSIC.md](../MUSIC.md)): every edit that is kept runs the command an AI would
call (`music.edit` for notes, drum grids, sections, layers, tracks, buses and the master; `music.chord`, `music.arpeggio`, `music.bassline` and
`music.drums` for the helpers, `music.mix` for the loudness), so a person and an AI can take turns on the same file and an edit is ONE step of
the editor's Undo. The sound you hear is the engine's own: the song is rendered by the same code a game's `MusicPlayer` uses
(`music_render_source`, the live mode) and played through `MusicTransport`, so what the panel plays with its intensity slider is what
`entity.music.setIntensity` plays in the game. Edits are written to the song as they happen and **do not bake**; a few frames after a change
the song is rendered again on a worker thread (the last request wins) and the next Play hears it. **Save + bake** runs `music.render`
(the mix and, when the song declares layers, one stem per layer) and records the recipe. The panel reads the file again by itself when it
changes on disk (an AI's edit, another editor) and no gesture is running; the undo steps stay.

- **Toolbar.** The song (a menu of the project's `*.song.json`), **Save + bake** (Ctrl+S while the panel has the keyboard), **Replace foreign file**
  (bake over a WAV the engine did not make; off by default), **Reload**, and the panel's status line (the last edit's name, "Undo: Mute arp").
- **Transport.** Play / Stop (Space while the panel has the keyboard), the **section** menu, **Play section** (starts at the first pass of that section: a section is the granularity of
  play-from-here), **Loop** (the section plays again and again), the **intensity** slider with **Calm** (0), **Tense** (0.5) and **Intense** (1) buttons, and the
  gain of each layer as a row of bars. The position reads `bar 3 beat 2  00:05.4  loop`; a playhead runs through the roll and the grid while it plays. On a
  machine with no audio device the null device is advanced by the panel so the playhead still runs. While the game runs the song cannot be edited: stop it first.
- **Piano roll.** The tracks' patterns as notes on a keyboard. Click and drag on empty space to **draw** a note (it takes the snap length and stretches as you drag),
  drag a note to **move** it (with the other selected notes), drag its right edge to **resize** it, right click, **Delete** or the Delete key to **delete**,
  Shift-click to add to the selection. **Snap** (1/4 to 1/32 and triplets) and the **velocity** a new note gets are in the roll's toolbar, **Scale** shades the rows outside the song's key and mode,
  **-/+** zoom and **Up/Down** an octave. Only the notes in sight are drawn. A **velocity lane** under the roll sets a note's velocity by dragging its bar. A drag is a working copy: letting go makes ONE `music.edit set_pattern`
  with the notes as a list, so it is ONE undo step. The playhead of the pattern shows when the track plays it. The pattern menu, **New pattern**, **Remove pattern** and the bars
  **-/+** change the pattern; **Insert chord** (a name such as `Am7`) adds the chord's notes at the cursor (where the roll was last clicked), **Arpeggio** and **Bass line** replace the pattern with a
  generated one over a progression.
- **Drums.** A kit track's patterns as a grid: one row per lane, one cell per step. A click on a cell steps it through hit, accent, ghost note and empty, a right click clears it; the step value
  (`4` to `32` and triplets) and the bars are set above it, **Add lane** / **Remove last lane**, **Clear**, and **Generate** a groove in a style (`music.drums`, with a tom fill).
- **Arrangement.** A timeline with a row per track and a clip for each pattern that plays, then the sections in order with their kind, the **repeat** count (**-** / **+**), **up** / **down**, **remove**, **play**, and **Add section**; under each, what every
  track plays there (the pattern names, `a a b*2`, or `rest`) and a **muted** box that silences the track in that section only. **Layers** lists the song's layers with the intensity each fades in at
  and the tracks in it; **Add layer** makes one.
- **Mixer.** Level meters of each rendered stem and of the mix (read ten times a second while the song plays), then one strip per track: volume, pan, **Mute**, **Solo**, its sends to the buses, its effects chain (add and remove any effect the engine has, with every field
  and its range from `audio_step_types()`), and the instrument. **Buses** with volume, mute and effects; the **master** with the song volume, the limiter and its ceiling, the
  loudness target (`style`, `off` or a LUFS number) and **Measure loudness** (`music.mix`: LUFS and peak of the whole mix).

A change a command refuses (an unknown pattern, a bar that does not add up) is shown in the panel's status line with the command's hint and the file stays as it was. Dragging a
number (volume, pan, a repeat) is one edit when the mouse is released, not one per frame.

**Autotest.** Section M3 of `fa_editor_autotest` opens a layered song, draws a note by dragging on the roll, moves it, deletes it with a right click and walks
Undo and Redo through the editor's stack, clicks a snare into the drum grid, raises a section's repeat and mutes a track in the mixer (each one undo step), plays and
checks that the playhead moves, fades the top layer in and out with the Intense and Calm buttons, loops a section, and saves (the mix and the stems exist).

## Table panel

Panels > Table (a tab next to Animation or Console, the first time) shows one `*.table.json` ([DATA_TABLES.md](../DATA_TABLES.md)) as a grid.
A double click on a table in the Project panel opens it; the file box of the toolbar lists every table of the project. The
header row and the id column stay in place while the grid scrolls, and only the rows on screen are drawn, so a table of 20000
rows scrolls like a small one. The panel reads the file again when it changes on disk; your selection, filter and sort stay.

**Editing.** Each cell has the editor of its column's type: a number or integer field (dragged or typed, kept inside `min`
and `max`), a checkbox, a combo for an enum, a colour picker with its hex text, a text box (a column with `localized` shows an `L` and
says which localization key the cell uses), an asset box that takes a file dragged from the Project panel and has a combo of the
project's files of that type, a searchable combo of the ids of the referenced table for a `row` column, and a button that
opens a list with its entries, **Add entry**, **Apply** and **Cancel**. A computed column is read-only. A number is written when you
leave the field or press Enter, a colour when you let the mouse go, Escape takes the edit back. Every edit runs a `data.*`
command (`data.set`, `data.add`, `data.remove`, `data.rename_row`, `data.import_csv`, `data.export_csv`) and one editing action is
one step of the editor's Undo and Redo (it runs `data.restore` with the text the command returned); typing in one cell several times
in a row is one step. When a command refuses (a value outside the column's range, an id that exists), the message and the hint of
the command are shown above the grid and nothing is written. When **Remove** is refused because other tables point at the row,
the list of those cells is shown with **Do it anyway**, which runs the command again with `force`.

**Toolbar.** **Add row** (a new id that is not taken, selected at once), **Remove** (the selected rows), **Rename** (one row's id;
the cells of other tables that point at it follow, a double click on an id does the same), **Bulk set** (one column to one value or
cleared, for the selected rows or the cells picked with Alt+click, Alt+Shift+click extends; one undo step), **CSV** (import by
replacing the rows or merging by id, or export; the path starts as the table's own with `.csv`, **Browse...** picks another), a
filter box (text over every cell, case ignored), **Problems only**, **Reset view** (sort and filters) and **Details**, which shows
the side pane. Click an id to select its row, Ctrl or Cmd click toggles it, Shift click selects a range, Ctrl+A selects the rows shown.

**Sort and filter.** A click on a header sorts ascending, a second click descending, a third clicks the file's order back; the
header's right-click menu also has the sort entries and a filter on the values of that column. Sort and filters change only what
the grid shows, never the file.

**Problems.** The panel marks the cells `data.check` finds wrong (a red outline for an error, an orange one for a warning; hover for
the message and the fix) and, when the table has computed columns, shows their values from `data.query`. The Details pane's
**Problems** tab lists them; a click goes to the cell. If one computed cell fails, the others still show their value and the bad
one shows its error.

**Used by.** The Details pane's **Used by** tab lists the files of the project that refer to the table (tables with a `row` column
that points at it, scenes, scripts and other files the project graph links to it). The scan runs in the background from the
project graph, **Refresh** runs it again.

**Column menu.** A right click on a header opens the menu (it opens when the button is let go). Besides the sort and the filter of that
column it has **Add column...** (`data.add_column`, the new column goes after the one you clicked; you write its JSON), **Rename
column...** (`data.rename_column`: the rows, the expressions that read the column and the translation keys follow), **Edit
column...** (`data.set_column`), **Move left** and **Move right** (`data.move_column`; the id column stays first) and **Remove
column...** (`data.remove_column`, after a question). **Edit column...** sends only what you changed, except when you change the
`type`: the engine then keeps only the name, doc, required, unique and localized settings of the old column, so the panel sends
every setting of the new JSON (the name is changed with Rename) and the option to convert the cells that convert without loss
applies. An item whose command is not registered in this build is greyed out and its tooltip says so.

The check before a removal is made by the engine, not by the panel: `data.remove_column` looks only at computed columns that read
the column (no scripts, no scenes). When another table's computed column reads it, the command refuses and the panel shows the
message with the list of those columns and **Do it anyway**, which repeats the command with `force`. When a computed column of the
same table reads it, `force` cannot help (the table would not be valid): the panel shows the refusal and offers nothing. Every
edit, the column ones too, runs after the frame has been drawn, once per frame, because the command reads the file again and
replaces what the grid was drawing; a refusal or a success is shown in the frame after the click. When an edit is refused, the edits
queued behind it for the same table are dropped (they were made for the state the refused one should have changed) and the message
ends with "N edit(s) not applied."; a queued edit is also dropped when the panel is closed or collapsed, no project is open or the
game plays before it runs. An edit in progress (a cell, the list popup) follows its row and column by name when the file is read
again and rows move; it is dropped only when the row or the column is gone. An edit first ends a Used by scan that is still reading
the project (Windows cannot replace a file that is open; if the scan has not stopped after 0.3 s the edit is refused with a message,
never written), and the list is marked stale after an edit and scanned again when you look at it, but not while edits are queued
and not until half a second after the last one, so a burst of edits never waits for a scan.

While the game plays the panel shows a note instead of the grid and edits nothing: stop the game to edit.

**Autotest.** Section T5 of `fa_editor_autotest` opens a table of four rows and a table that refers to it, checks the computed
column and the mark on a missing asset, sorts by clicking the header three times, selects a row by its id, edits a cell (one undo
step, undone and redone), tries a value outside the range (refused, the file unchanged, no step), bulk-sets two rows, filters,
adds and removes a row with the buttons, removes a row another table points at (refused, then Do it anyway), renames a row (the
other table follows, undo restores both files), picks a row id from the combo of a `row` cell, uses the column menu with the mouse
(Add column then Undo, Rename column typed into its box then Undo, Move right then Undo, Edit column turning an `int` column into a
`number` one with its range kept, Remove column refused because a computed column of the table reads it with no Do it anyway, then
refused for a column another table's computed column reads and forced with Do it anyway, then Undo), reads Used by, and opens a table
of 4000 rows to check that only the rows on screen are drawn. It is in the second shard.

## Dialogue panel

Panels > Dialogue opens the Dialogue panel; double-clicking a `*.dialogue` in the Project panel opens that file in it. It edits ONE dialogue at a
time as text and as a flow graph, and plays it from any node (the format is [DIALOGUE.md](../DIALOGUE.md)). It docks next to Animation or the Console the
first time.

- **Text.** The file with the colours of its syntax (comments, `@` lines, node headers and names, speakers, `#tags`, `*` choices and their `[if ...]`
  conditions, `-> target`, `if` / `elif` / `else` / `set` / `call` / `end`, `$variables`, `{placeholders}`, texts and numbers in expressions, escapes) and a
  gutter with the line numbers. Typing changes an in-memory buffer; nothing is written until Save. Tab inserts four spaces (a tab character is an error
  in a `.dialogue`). The text field's own undo (Ctrl+Z while typing) undoes typing. The colours follow the line they are on, so they are right even when the
  file does not parse.
- **Problems.** A few frames after you stop typing the buffer is parsed and checked again (the issues of `dialogue.check`: the parser's and the checker's,
  errors and warnings). Each one has a zigzag under its range and a round mark in the gutter (red for an error, yellow for a warning); hover the zigzag
  or the mark for the message and the fix. The status line counts them. Until the new parse arrives the marks are those of the last one and the status
  line says "checking...".
- **Side column** (when the panel is wider than about 560 pixels). **Nodes** lists the nodes of the file in order: a click puts the cursor on the
  header line; a node with an error is red, and the node the cursor is in is highlighted. **Issues (N)** lists every issue with its line and column; a
  click puts the cursor on it.
- **Toolbar.** The file (a menu of the project's `*.dialogue`; changing it while the buffer has edits asks Save, Discard or Cancel), **New** (name and
  speakers: `dialogue.create` makes `assets/dialogue/<name>.dialogue` with a start node that ends the conversation and opens it), **Save** (Ctrl+S while
  the text has the keyboard), **Reload** (reads the file again; asks first when there are edits), **Fix ids** (`dialogue.fix_ids`: writes ` #id:...` on
  every text that has none; it saves first, and is off while the file has errors) and **Write ids on save**.
- **Saving.** Save runs `dialogue.restore` with the whole text, then, when Write ids on save is on and the file has no errors, `dialogue.fix_ids`: the
  same calls the Console, the AI and MCP make. A byte-order mark and CRLF line ends the file had are written back exactly (a file that mixes LF and CRLF
  is written with the first kind, even when you did not edit it, and the panel says so). Save and Fix ids are ONE step of the editor's own undo stack (Edit > Undo, a `$dialogue`
  step that puts the whole file back); a typed edit is not a step of that stack until it is saved.
- **The file changes on disk.** The panel looks at the file twice a second. With no unsaved edits it takes the new text; with edits it keeps them and
  shows "This file changed on disk while you were editing it" with **Reload from disk** (drops your edits) and **Keep mine** (your next Save writes over
  the file). A deleted file is noted and Save writes it again. Undoing a Save while the buffer has edits raises the same question.
- **Views.** The toolbar's **Text | Graph | Split** buttons choose what the body shows: the text, the graph, or both side by side (the text on the
  left, about 42%). The Nodes / Issues column only shows in Text and Graph when the panel is wider than about 560 pixels.
- **Graph.** One box per node: its name (the start node has a START tag), the first lines of its text, how many lines and choices it has and a badge
  with its errors and warnings (red or yellow). A link is drawn for every `-> target` jump, every choice's target and every divert, labelled with the
  choice text or the condition it sits under; a link to a node that does not exist is red and ends in a "missing: name" stub. `-> end` is not a link. The
  boxes are laid out in layers from the start node (a node nobody reaches goes after them). The layout is kept stable: a node keeps its cell while the text
  changes (the key is the node name; renaming a node keeps its place), and the layout is only computed again when the parsed text changes, not every
  frame. Wheel zooms, dragging the background pans, **Fit** shows everything, a box off screen is not drawn (500 nodes stay smooth).
  A click on a box puts the text cursor on its node (in Graph the jump is made as soon as the text is drawn, in Split at once); selecting text in a node
  outlines its box in gold. **Auto layout** (asks first) forgets every place you set.
- **Places you set.** Dragging a box pins it where you drop it. Pinned places win over the automatic layout and are saved in a sidecar the panel
  owns, `.factoria/dialogue-layout/<path of the file>.json` (`/` becomes `__`, `_` becomes `_u` and a character Windows refuses `_` and its two hex digits, so two paths never share a file; for `assets/dialogue/elder.dialogue`: `assets__dialogue__elder.dialogue.json`,
  format `factoria.dialogue.layout/1`, node name -> x, y). It is never written into the `.dialogue` text, `.factoria/` is not versioned, and the place of a
  node that does not exist now (commented out, renamed away) stays in the file, so it is back when the node is. A sidecar that is not valid is ignored with a note. The box's context menu has **Reset its place**.
- **Play from this node.** The context menu of a box (**Play from this node**) and the toolbar's **Play** (the node under the text cursor, or the start
  node) open a preview pane at the bottom of the panel. It runs a dialogue runner on the CURRENT buffer, the unsaved edits included, on a private world: no
  game has to run, and neither the scene, the play session nor the editor's undo stack is touched. The pane shows each line (speaker, text, tags) and the
  choices as buttons (a disabled one shows its reason); **Continue**, a choice, **Restart** (from the same node, with the variables typed before), **Stop** and
  **Close**. The variables table (typed: number, switch, text) lists every variable declared with `@var` (the only ones a conversation can use: a `set` of an undeclared one is an error); editing one while the conversation runs
  changes it at once (and marks it), editing one while it does not run is the value the next start begins with. The nodes the run visited are
  outlined in green in the graph, the current one in orange and the links it took are thick and orange. The log keeps the last 400 entries. A runner
  error (a condition that divides by zero, for example) ends the preview with its message, line and column and a **Go to line N** button that puts the
  text cursor there. When the text changes after Play the pane says the run uses an older text; Restart plays the new one.

Unsaved text is not lost silently: closing the editor asks (the "Unsaved changes" window names the dialogue and its Save and quit saves it, Discard
and quit drops it), and so does a switch to another project or the welcome screen (the one question for all [unsaved work](../EDITOR.md#unsaved-work): Save and open, Discard and open, Cancel). Opening the
file that is already open with edits keeps the edits. Ctrl+S (File > Save, which on a Mac is Cmd+S) saves the dialogue while the panel has the
keyboard and the scene otherwise.

**Autotest.** Section D3 of `fa_editor_autotest` writes a `.dialogue` with a byte-order mark and CRLF line ends and one text without an id, opens it in the
panel (nodes in the outline, no errors), clicks the node name of a line (the cursor lands on that line and column), types a letter in front of it (the error
mark appears on that line and column after the typing stops, nothing is written and no undo step is added), takes it back with Backspace, checks that Tab
inserts four spaces, saves (the id is written, the bytes keep their mark and CRLF, one undo step that undo and redo reverse byte for byte), changes the
file on disk (a clean buffer reloads; an edited one raises the question: Reload from disk takes the file's text, Keep mine keeps the edits),
opens the open file again with edits (they stay), holds a project switch while the buffer has edits and cancels it, saves with Ctrl+S in the text (one undo step, the scene
untouched), deletes the file (Save writes it again), saves a file that mixes LF and CRLF without an edit (one kind of line end afterwards), and makes a file with New. It also toggles Graph (a box per node, the start node marked, a link for the choice and the jump back), clicks a box (the text cursor goes to its node), drags a box (the place is saved in the sidecar and the text file is untouched), toggles Split (a click on a box puts the cursor in the text field), plays from the cursor's node, continues, chooses, changes a variable while it runs and before a Restart, stops, restarts and closes the preview, and plays a text whose condition divides by zero (the pane shows the line and **Go to line** moves the cursor).
