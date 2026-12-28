Part of [EDITOR.md](../EDITOR.md): The Tilemap tool: painting the tiles and the logic values of a Tilemap layer.

# Editor: Tilemap tool

## Tilemap tool

The tool is a section of the Inspector, **Tilemap tool**, above the components whenever ONE entity with a `Tilemap` component is selected.
Panels > Tilemap tool (and the quick open) shows the Inspector, brings the section into view and arms the mode used last; with something
else selected it selects the only entity with a `Tilemap`, or says what to select. While a mode is on and the camera is 2D (orthographic),
the viewport paints that layer instead of selecting and moving: the gizmo is off, a click and drag is a stroke, and a line over the
viewport says which tool has the mouse. It is the editor's face of `tilemap.set_tiles`, `tilemap.fill`, `tilemap.stamp`, `tilemap.copy` and
`tilemap.paint_terrain` (docs/ai-guide/AI_GUIDE_TILEMAPS.md). Edit mode only. Only one viewport tool is on at a time.

A mode is given up by clicking it again, by another selection, by Escape (during a stroke Escape only takes the stroke back), by Play, by
closing the Inspector and by another viewport tool. A stroke in progress is taken back when the editor window loses the focus. The keys
below work with the mouse over the viewport and after a press in the section (on the palette or on any button), never while a number is
typed.

## The target and its layers

A Tilemap entity is one layer of a map. The tool paints the selected one. The **Layers** list shows the Tilemaps of the map by draw order
(`Tilemap.layer`): the selected one's siblings under the same parent (and the parent when it has a Tilemap too), or its own children when it
has no parent. Click a row to select that layer; the check box on its left **locks** it: the tool refuses to paint a locked layer and says
so (Select still copies from it, since it only reads). A lock is editor-only state (not saved in the scene, forgotten when the editor closes).

The **eye** check box next to the lock hides the layer in the viewport while you edit the others. It is editor-only too: the renderer skips
that Tilemap (`Renderer::set_editor_hidden`; the 2D shadows and the 2D global illumination it would cast go with it), nothing is written to the scene
(`active` does not change, so no Undo step and no saved file), it is forgotten when the editor closes, and Play and a screenshot (File > Save
Screenshot, the `capture.*` commands) draw every layer. Picking and the selection outline still find a hidden layer, so you can click it in the
Layers list and paint on it (the ghost tiles show where). An entity that is deleted drops out of the set.

## The palette

Below the modes the section shows the tileset of the selected Tilemap (`Tilemap.tileset`) as a picture, cut into tiles by the layer's
`tileSize`, `columns`, `margin` and `spacing` (the same cut the renderer uses: `tileset_columns` and `tileset_tile_count`). The picture has
its own box, 250 points high; drag the bar under it to make it taller or shorter (80 to 900, double click for 250; the height is kept with
the layout). The wheel scrolls it (with nothing more to show that way it scrolls the Inspector), Ctrl (Cmd on a Mac) with the wheel zooms,
a middle drag moves it, and the bars at its right and bottom edges show which part is in view. After a press on it the arrow keys move from
the current tile (with Shift they grow a block), Enter picks what they chose and Escape drops the choice.

- **Pick a tile.** A click on a tile makes it the current tile (its index; the flip bits are kept) and, when the mode was Stamp, Picker,
  Select, Eraser, Terrain or off, switches to Brush. Brush, Line, Rect and Fill stay as they are.
- **Pick a block.** Drag from one tile to another: the rectangle of tiles between them becomes the **stamp** (each tile with the flip bits
  of the current tile) and the mode switches to Stamp; paste it with a click on the map. It is a copy from the picture, not from the map.
- **Flips.** The **flip X**, **flip Y** and **transpose** check boxes and the **Turn (R)** button (a quarter turn clockwise) change the flip
  bits of the current tile. The small preview shows the tile as it will be drawn.
- **Zoom and grid.** The slider zooms the picture 0.25x to 8x; **grid** outlines the tiles (only when a tile is at least 6 points wide on
  screen). The tile under the mouse is outlined, the current tile is highlighted, and the line under the picture names its column and row.
- **Marks.** A green triangle (top right) marks an animated tile (`tileAnimations`; the tile shows the frame the clock says and the
  tooltip lists its frames), a blue square (bottom left) a tile with collision `tileShapes`, a red square (bottom right) a tile in
  `solidTiles`. Marks are drawn only for the tiles in view, and not at all when more than 4,000 tiles are in view. The line under the picture
  also lists the frames of the animated tile under the mouse.
- **Terrains.** When the Tilemap has `terrains`, each is listed with a swatch (its first tile); a click picks it and switches to the
  Terrain mode. The first 64 are listed.
- **Reload.** The picture is read off the main thread, and read again when the project's files change (and when the editor window gets the
  focus back), so a tileset you repaint in another program shows up by itself; the old picture stays until the new one is in. A tileset cut
  into more than 16,777,216 tiles (a `tileSize` far below a pixel) has no palette: the section falls back to the **Tile** field.
- **No picture.** When the tileset is empty or cannot be read, the section says why and shows a **Tile** field instead (the tileset's index,
  row by row; 0 is the first).

In Logic the palette is the list of the names of `rules.values` (`ground`, `wall`...) with a colour each, and 0 (empty); a click picks
the value, and the **number** field takes any value from 0 to 65535 (the colours are the ones of the ghost tiles in the viewport).

## Modes

| Mode | What a stroke does |
| --- | --- |
| Brush | Paints the current tile on every cell the mouse passes over, with a square or round brush of size 1 to 16 (`[` and `]` change it). Ctrl (Cmd on a Mac) erases instead. |
| Line | A straight line of cells (Bresenham) from the press to the mouse; the ghost tiles show it while you drag. |
| Rect | A rectangle between the press and the mouse, filled or only its border (the **filled** box). |
| Fill | Flood fill: the cells connected to the one you click that hold the same value, by edges or, with **diagonals**, also by corners. Ctrl (Cmd) empties the region. The ghost tiles show the region from the press (not drawn when it has more than 200,000 cells; the fill still happens). |
| Eraser | Empties cells: -1 on the tile layer, 0 on the logic layer. Ctrl (Cmd) paints instead. |
| Picker | A click makes the cell's tile (with its flip and transpose bits) or logic value the current one. **Alt+click** does it in every mode. An empty tile cell picks nothing. |
| Select | Drag a rectangle to copy its cells (`tilemap.copy`): the block becomes the stamp and the mode switches to Stamp. |
| Stamp | Pastes the block centred on the cell you click (`tilemap.stamp`). A -1 cell of the block leaves the map as it is. **R** turns it a quarter turn clockwise, **X** and **Y** mirror it, as the section's buttons do; the section shows the size, turn and mirrors. **Stamp from the current tile** makes a 1 x 1 block. |
| Terrain | With a Tilemap that has `terrains` (autotile): paints the chosen terrain (`tilemap.paint_terrain`), and the tiles around the brush are re-tiled so edges and corners line up. Ctrl (Cmd) erases. |

Outside a stroke R, X and Y turn and mirror the **current tile** (its flip and transpose bits), so a mirrored tile can be painted with any
mode; the section shows the tile as it will be drawn and has the three flags as check boxes. The tile is chosen on the palette (next
section) or with the picker.

Cells are found with `tilemap_cell_at_local`, so an orthogonal and an isometric map are both picked by the shape they are drawn with. The
outline of the hover cell is its square or diamond; the ghost tiles are the tileset picture (turned and mirrored as the cell will be) on an
orthogonal map, and the diamond of the ground, tinted, on an isometric one. At most 6,000 ghost tiles are drawn in a frame; the rest of a
big stroke shows as outlines, and a stroke of more than 6,000 cells (a fill of a whole map) shows as one rectangle round it. A mouse that jumps far
outside the map collects only the part of its line that is within 16 cells of the map.

## One stroke, one undo step

The mouse only collects cells and draws them. The release sends ONE command through the editor (`tilemap.set_tiles` for a brush, eraser,
line or outline rectangle; `tilemap.fill` for a filled rectangle and a flood fill; `tilemap.stamp`; `tilemap.paint_terrain`), and its undo
entry is one `tilemap.set_tiles` of the cells it changed (the same builder as for the Console and the AI), so Ctrl+Z undoes the whole
stroke and Ctrl+Shift+Z redoes it. **Esc** during a stroke drops it (also while Ctrl or Cmd is held): nothing was sent. A stroke ends like a release when the selection
changes or the game starts, and is dropped when the editor window loses the focus. A stroke collects at most 1,048,576 cells (what one command takes), then it ends too and the section says so.

## The logic layer

A Tilemap with `logic` or `rules` offers the **Logic** switch next to **Tiles**. In Logic every mode edits the integer values 0..65535 of the
`logic` layer (0 is empty) with the same commands plus `"layer": "logic"`. The palette lists the names of `rules.values` (`ground`,
`wall`...) and takes a number. Stamps copied from the logic layer hold logic values and only paste on the logic layer (and the other way
round); the section says so when they do not match. The Terrain mode is off in Logic.

**Auto rules.** After every `tilemap.*` command that changes the scene in edit mode (a stroke, a Console or AI call), after `scene.set_component` on a Tilemap, `scene.import_map` and `scene.import_ascii` into the running scene, and after every Undo and Redo
the editor runs the map's rule layers once (`Engine::update_tile_rules`), so the output layers (the map itself and the targets of its rules)
are dressed in that same frame, not when the game plays. A tile you paint by hand on an output layer lasts only until the next evaluation around it (every cell of the evaluated
area on an output layer is rewritten, and a cell no rule writes becomes empty), so on a map with rules paint the logic layer, not the output tiles.

**Rules warning.** When the selected map has `rules`, the section runs `tilemap.check_rules` (again only when that entity changes, never in the
middle of a stroke) and, if it finds a problem, shows one line in orange under the status: the number of errors and warnings and the first one
(`Rules: 1 error. /rules/rules/0/pattern/1: ...`). Run the command itself for the full list with each hint.
