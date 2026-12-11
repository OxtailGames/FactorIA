Part of [EDITOR.md](../EDITOR.md): The Tilemap tool: painting the tiles and the logic values of a Tilemap layer.

# Editor: Tilemap tool

## Tilemap tool

View > Tilemap tool opens a panel (a tab next to Inspector). While a mode is on, the camera is 2D (orthographic) and an entity with a
`Tilemap` component is selected, the viewport paints that layer instead of selecting and moving: the gizmo is off and a click and drag is a
stroke. It is the editor's face of `tilemap.set_tiles`, `tilemap.fill`, `tilemap.stamp`, `tilemap.copy` and `tilemap.paint_terrain`
(docs/ai-guide/AI_GUIDE_TILEMAPS.md). Edit mode only. Only one brush tool is on at a time (turning on a mode here turns the terrain and foliage tools off, and
the other way round). Click the active mode again to leave it.

## The target and its layers

A Tilemap entity is one layer of a map. The tool paints the selected one. The **Layers** list shows the Tilemaps of the map by draw order
(`Tilemap.layer`): the selected one's siblings under the same parent (and the parent when it has a Tilemap too), or its own children when it
has no parent. Click a row to select that layer; the check box on its left **locks** it: the tool refuses to paint a locked layer and says
so. A lock is editor-only state (not saved in the scene, forgotten when the editor closes). Hiding a layer in the viewport is not offered:
the engine has no editor-only visibility flag, and changing `active` would edit the scene.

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
| Stamp | Pastes the block centred on the cell you click (`tilemap.stamp`). A -1 cell of the block leaves the map as it is. **R** turns it a quarter turn clockwise, **X** and **Y** mirror it, as the panel's buttons do; the panel shows the size, turn and mirrors. **Stamp from the current tile** makes a 1 x 1 block. |
| Terrain | With a Tilemap that has `terrains` (autotile): paints the chosen terrain (`tilemap.paint_terrain`), and the tiles around the brush are re-tiled so edges and corners line up. Ctrl (Cmd) erases. |

Outside a stroke R, X and Y turn and mirror the **current tile** (its flip and transpose bits), so a mirrored tile can be painted with any
mode; the panel shows the tile as it will be drawn and has the three flags as check boxes. The tile is chosen with the picker or the
**tile index** field (the tileset's index, row by row; 0 is the first); a palette of the tileset comes with its own panel.

Cells are found with `tilemap_cell_at_local`, so an orthogonal and an isometric map are both picked by the shape they are drawn with. The
outline of the hover cell is its square or diamond; the ghost tiles are the tileset picture (turned and mirrored as the cell will be) on an
orthogonal map, and the diamond of the ground, tinted, on an isometric one. At most 6,000 ghost tiles are drawn in a frame; the rest of a
big stroke shows as outlines.

## One stroke, one undo step

The mouse only collects cells and draws them. The release sends ONE command through the editor (`tilemap.set_tiles` for a brush, eraser,
line or outline rectangle; `tilemap.fill` for a filled rectangle and a flood fill; `tilemap.stamp`; `tilemap.paint_terrain`), and its undo
entry is one `tilemap.set_tiles` of the cells it changed (the same builder as for the Console and the AI), so Ctrl+Z undoes the whole
stroke and Ctrl+Shift+Z redoes it. **Esc** during a stroke drops it: nothing was sent. A stroke ends like a release when the selection
changes, the panel closes or the game starts. A stroke collects at most 4,000,000 cells, then it ends too.

## The logic layer

A Tilemap with `logic` or `rules` offers the **Logic** switch next to **Tiles**. In Logic every mode edits the integer values 0..65535 of the
`logic` layer (0 is empty) with the same commands plus `"layer": "logic"`. The value box lists the names of `rules.values` (`ground`,
`wall`...) and takes a number. Stamps copied from the logic layer hold logic values and only paste on the logic layer (and the other way
round); the panel says so when they do not match. The Terrain mode is off in Logic.

**Auto rules.** After every `tilemap.*` command that changes the scene in edit mode (a stroke, and its Undo and Redo, a Console or AI call)
the editor runs the map's rule layers once (`Engine::update_tile_rules`), so the output layers (the map itself and the targets of its rules)
are dressed in that same frame, not when the game plays. A tile you paint by hand on an output layer lasts only until the next evaluation around it (every cell of the evaluated
area on an output layer is rewritten, and a cell no rule writes becomes empty), so on a map with rules paint the logic layer, not the output tiles.
