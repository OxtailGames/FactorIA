# AI guide: tilemap levels

Part of [AI guide](../AI_GUIDE.md): recipe 9.8, tilemap levels, objects and tile collision. Generating levels (`tilemap.generate`) is on [generating tile levels](AI_GUIDE_TILEMAPS_GENERATE.md). A level built from your own room and corridor prefabs (not tiles) is on [levels from your own pieces](AI_GUIDE_LEVELS_FROM_PIECES.md).

### 9.8 Tilemap levels, objects and tile collision

Author a tile level as ASCII art with the command `scene.import_ascii` (MCP `scene_import_ascii`; an authoring command of the editor, `factoria call` and MCP: an exported game does not have it, a game builds levels at play time with `tilemap.generate` and `place`, which uses `scene.place_ascii`). It writes the `Tilemap` and spawns the coins, enemies and spawn points that stand on it, at the right place. Do not compute tile positions by hand and do not write a level generator script: to make MORE levels that look like one you drew, use `tilemap.generate` ([generating tile levels](AI_GUIDE_TILEMAPS_GENERATE.md), recipe 9.8).

```
factoria call scene.import_ascii @level1.json          # args in a file; or MCP scene_import_ascii {...}
```

```json
{
  "rows": [
    "..........",
    "...o..o...",
    "..........",
    ".P......o.",
    "##########",
    "%%%%%%%%%%"
  ],
  "legend": {
    "#": 0,
    "%": 1,
    "o": { "prefab": "prefabs/coin.prefab.json" },
    "P": { "prefab": "prefabs/player.prefab.json", "id": "player" }
  },
  "tilemap": { "tileset": "assets/tiles.png", "tileSize": [32, 32], "solidTiles": [0, 1] },
  "anchor": "bottom-left",
  "position": [0, 0],
  "path": "scenes/level1.scene.json"
}
```

- `rows` is the map: one string per row, ONE CHARACTER PER TILE, all rows the same length, row 0 is the TOP row. `.` and a space are empty tiles unless the legend defines them.
- `legend` maps each character to a tile index (an integer, `-1` = empty) or to an object `{"tile"?, "flipX"?, "flipY"?, "rotate"?, "prefab"?, "id"?, "overrides"?, "offset"?}`. A glyph with a `tile` draws that tile (`flipX`, `flipY` and `rotate` 0/90/180/270 clockwise turn it, section 9.26). A glyph with a `prefab` spawns that prefab at the CENTRE of its cell (a glyph may have both). `overrides` patches the prefab's components for that glyph (`{"Script": {"props": {"speed": 60}}}`), and `offset` `[dx, dy]` shifts the object from the cell centre in world units (a 96 px flag that must stand on the ground, for instance).
- `legendFrom` (optional) is a project-relative JSON file with a legend shared by several maps, e.g. `"legendFrom": "levels/legend.json"` holding `{"#": 0, "o": {"prefab": "prefabs/coin.prefab.json"}}` (or `{"legend": {...}}`). It is merged UNDER the map's own `legend`: the map wins for a glyph both define, and `legend` may be left out. Entries that only the shared file defines are never reported as unused; the map's own unused entries still are.
- `tilemap` holds the Tilemap fields for a new tilemap (`tileset`, `tileSize`, `projection`, `groundHeight`, `groundOffset`, `margin`, `spacing`, `columns`, `solidTiles`, `color`, `layer`). You do not need `columns`: left at 0 (the default) it is derived from the tileset image, as many whole tiles of `tileSize[0]` as fit across it. Pass it only for an image with another layout. If an earlier import set `columns` explicitly and you now change `tileset` or `tileSize` without `columns`, it goes back to 0 (the result says so in `notes`). The grid (`tiles`, `width`, `height`) always comes from `rows`.
- `entity` (default `"tilemap"`) is the id of the Tilemap entity: created when missing, updated when it exists. Use another id for a second layer, such as a background.
- `position` and `anchor` (`top-left`, `bottom-left` or `center`) place the map: `anchor` says which point of the map sits at `position`. With `bottom-left` at `[0, 0]` the level's floor starts at y = 0. Without them a new tilemap has its top-left corner at the origin, and an existing one stays where it is.
- Objects are ordinary top-level entities, saved with the scene. Give unique objects an `id` in the legend (`"id": "player"`). Other objects get ids from the prefab file name in row-major order: `coin_1`, `coin_2`, `crawler_1`. Every object carries the tag `tilemap:<entity>` (for example `tilemap:tilemap`).
- Re-import after editing the map: with `replace` (default `true`) the objects of earlier imports into the same tilemap are destroyed first, so nothing is duplicated and the ids stay stable. `replace: false` keeps them.
- `path` is the scene FILE to build (see "Edit a scene file, not the running game" below). It is the normal way to use the command.
- `save: true` (only without `path`) also writes the current scene file, so one call is enough. It is refused when the running scene is just the project's `mainScene` that was loaded because nobody chose a scene (see below).
- The result lists the `spawned` objects (`id`, `prefab`, `cell: [col, row]`, `position`), the `removed` ids, the number of non-empty tiles (`tileCount`) and `warnings` (a legend glyph that is never used, no tileset, no `solidTiles`).
- Errors name the row and column, the glyph and the legend, with a "did you mean": ragged rows, an unknown glyph, a legend value that is not an integer or an object, a missing prefab, a duplicate fixed `id`, a tile index outside the tileset. A failed import changes nothing.

Change one tile of a running level with `entity.tilemap.setTile(col, row, id)` / `getTile(col, row)` in a script, or the command `tilemap.set_tile` (`{"id":"map","col":3,"row":5,"tile":-1}`); do not rewrite the whole `tiles` array for one tile. 2D physics rebuilds only the colliders that changed. A tileset image with a border or gutters needs `margin` and `spacing` on the `Tilemap`; `assets.slice_sheet` does not take them.

**A level from a picture (`image.tileset.extract`).** To turn a mock-up or a level screenshot into a tileset and a map, do not slice and compare by hand: `image.tileset.extract {"image":"assets/art/mock.png","tileSize":[16,16],"tilemap":"assets/art/mock.tilemap.json"}` writes the unique tiles as a sheet PNG and the grid that rebuilds the picture (mirrored copies reuse a tile with `flips`, turned ones with `rotations: true`, noise is absorbed by `tolerance`; a transparent cell is -1). `result.tilemap` holds the Tilemap fields (`tileset`, `tileSize`, `columns`, `width`, `height`, `tiles`), ready for `scene.set_component` (above 4096 cells it is only returned when `tilemap` names a file); the .json file has the same fields plus an `extractedBy` key that marks it as this command's, so copy the fields from `result.tilemap`, not the key. A size that is not a whole number of tiles fails and names the size that fits (`crop: true` drops the rest). `docs.read IMAGES`, section "Tiles".

**Autotile terrains.** Do not choose the edge tiles of a coast or a wall by hand. Make the tileset from a few parts with `image.tileset.build` (the 16 or 47 tiles of the set, a baked PNG and a rules file, `docs.read IMAGES`, section "Tiles"), set `Tilemap.tileset` to that PNG, `tileSize` to the tile size and load the rules with `tilemap.set_terrains {"id":"map","path":"assets/art/ground.terrains.json"}` (they are saved in the scene as `Tilemap.terrains`). Then `tilemap.paint_terrain {"id":"map","terrain":"ground","cells":[[3,4],[4,4]]}` (script: `entity.tilemap.paintTerrain("ground", [[3, 4], [4, 4]])`) sets cells to the terrain and re-tiles them and the 8 cells around them; `erase: true` empties cells and re-tiles what was next to them. Only cells that already belong to a terrain are re-tiled, so hand-placed tiles stay. `tilemap.terrains {"id":"map"}` shows the terrains with their slots and how many cells belong to each, and reports a wrong rule with its JSON pointer.

Run `project_validate`, then take a screenshot to check the picture: the tiles, the coins and the player must line up.

**Edit a scene file, not the running game (`path`, `from`, `dryRun`).** Without `path` the command changes the RUNNING world, like `scene.spawn`. That is the right tool in the editor or in a play-test, but a poor one for building level files: `scene.load` and `scene.save` act on the running world too, and loading a scene stops the audio and resets the physics. Give the command a `path` and it works on the file instead:

```
factoria call scene.import_ascii @levels/level1.json       # level1.json carries "path": "scenes/level1.scene.json"
```

- `path` (project-relative, e.g. `scenes/level1.scene.json`) is the scene file to edit. The file is loaded into a scratch world that the engine throws away, the map is imported into it, and the result is written back to `path` in the same layout as `scene_save` (compact `tiles` rows, the gravity always in `settings`, stable key order, so a diff shows what changed). The running world, its scene, the audio, the physics and the scripts are not touched, and nothing is reloaded, so it is safe to call from a project tool, from a script or while a game is running. If the running scene is that file and hot reload is on (windowed play), the game reloads it from disk like after any other edit of the file.
- `from` (needs `path`) is a scene file to START from instead of `path`. A generator uses it to build `path` from a base scene that has the settings, camera, HUD and level script but no map (`"from": "levels/base.scene.json"`); `path` is then replaced. `from` must exist (the error suggests close scene names).
- A `path` that does not exist yet and no `from`: the scene starts empty (default settings, no camera) and is created. That makes a new level one call; the result says so in `notes`. If `path` looks like a typo of an existing scene (`scenes/mian.scene.json`), `warnings` says "Did you mean 'scenes/main.scene.json'?" after creating it. Pass `from` to build on an existing scene.
- `dryRun: true` (needs `path`) writes nothing and returns the resulting scene in `scene`, for a preview or a test. The same call without `dryRun` writes exactly that scene.
- `edits` (needs `path`) patches components of the scene's entities after the map is imported and before the file is written: `{"<entity id>": {"<Component>": {field: value}}}`. Each entry is exactly `scene_set_component` (a component the entity lacks is added, only the given fields change, a value outside a field's range is refused, `Script.props` is replaced as a whole, so pass all the props, unless the entry has `"$merge": true`: then `props` is merged into the current props as an RFC 7386 JSON merge-patch, keys you do not mention stay and `null` deletes one). It is how a generator tunes the base scene it starts from (`"edits": {"camera": {"Camera": {"clearColor": [0.5, 0.7, 0.95, 1]}}, "level": {"Script": {"$merge": true, "props": {"levelIndex": 3}}}}`: the level number changes, the base scene's other props such as `killY` stay, and the generator never reads the base scene) without writing a patched copy of the base scene first. It also reaches the entities the import placed. A wrong entity, component or field fails the call, names `edits["<id>"]["<Component>"]` with suggestions, and nothing is written. Without `path` use `scene_set_component` on the running world; `edits` is refused there.
- **What the file contains.** The written scene keeps PREFAB REFERENCES instead of expanding prefabs: each legend object is `{"id": "coin_1", "prefab": "prefabs/coin.prefab.json", "tags": ["coin", "tilemap:tilemap"], "components": {"Transform": {"position": [...]}, ...the glyph's overrides}}`, and the prefab entities of the `from` scene stay exactly as written there. Editing a prefab file then changes every level the next time it loads, with no import in between, and level files stay small. A scene loaded into the world still expands them (only the file is shorter). An entity that `edits` touches is written as its prefab plus the differences (the edit). `scene_format` and `project_validate` treat the new files like any other scene.
- The result has the usual keys plus `path`, `from` (the file it started from, `null` for an empty scene), `entityCount`, `dryRun` and `saved` (the file written, absent in a dry run).
- Everything else behaves as in the running world: `replace` removes the objects of the earlier import from the scene, ids are checked against every entity of the file (a fixed `id` that the file already uses is an error), the tileset is read for the range check. A failed import writes nothing, and a start file that has load errors (an unknown component, a bad value) is refused instead of being rewritten with those entries silently dropped. `save` is ignored when `path` is given.
- `path` is written like any file written by a command: not into `.factoria/` except `.factoria/tmp/` (see "Scratch files" below), and not outside the project.

**The safe workflow for a level.** Keep the map in a JSON file (`levels/level1.json`) with `"path": "scenes/level1.scene.json"` and rebuild it with `factoria call scene.import_ascii @levels/level1.json` from the project folder. No `--scene`, no `scene_load`, no `scene_save`. Without `path` the same file with `"save": true` would, on a `factoria call` without `--scene`, rewrite the project's main scene with the wrong map. The engine therefore refuses `save` without `path` while the running scene is only the default `mainScene` (nobody passed `--scene` or called `scene.load`, and it is not the editor): the error `unsafe_save` names the file it would have overwritten and says to add `path`, or to choose the scene first on purpose (`--scene scenes/main.scene.json`). When `save` is allowed, the result's `notes` say `SAVED '<file>'` and that it is the running scene.

**Scratch files (`.factoria/tmp/`).** `.factoria/` holds what the engine and its tools produce (screenshots, save games, AI transcripts, editor state); `scene_save`, `scene_import_ascii` with `path`, `fs_write`, `fs_edit` and `fs_delete` refuse to write or delete there, with one exception that all of them share: `.factoria/tmp/` is a scratch folder where files can be created, overwritten and deleted (for example a test's output). `fs_list` and `fs_search` hide `.factoria/` but show a `path` inside `.factoria/tmp`. It is not committed.

The map's world rectangle is `world.find("map").bounds()` (`{ x, y, w, h }`, bottom-left corner and size): use it for camera limits, kill planes and spawn areas instead of repeating `columns * tileSize` in props (section 9.6).

What the command writes is a plain `Tilemap` component. A `Tilemap` draws a grid from a tileset image. Row 0 is the TOP row, and `-1` is an empty tile. The entity's position is the top-left corner of the map, with +Y up. Tile (col, row) covers x from `px + col*tw` to `px + (col+1)*tw` and y from `py - (row+1)*th` to `py - row*th`, so its centre is `(px + (col+0.5)*tw, py - (row+0.5)*th)`.

`entity.tilemap.cellAt([x, y])` gives the cell under a world point (`{col, row}`, or `null` outside the map) and `entity.tilemap.cellToWorld(col, row)` the world position of a cell's centre; the commands `tilemap.cell_at` and `tilemap.cell_to_world` do the same from outside a script. They follow the entity's position, rotation and scale and the projection, so picking a cell under the mouse is `map.tilemap.cellAt(input.mouse.world)`.

**Animated tiles (`tileAnimations`).** Water, torches and conveyor belts animate without a script or a change to `tiles`: `Tilemap.tileAnimations` = `[{"tile": 5, "frames": [{"tile": 5, "ms": 100}, {"tile": 6, "ms": 100}]}]`. Every cell whose tile index (flip bits removed) is 5 draws the frame the ENGINE clock (`World::time`, the simulated seconds since the scene started: never the wall clock) says, in a loop, and keeps its own flip, turn and transpose bits on top of the frame's tile, so a recorded run, a replay and a paused game show the same frame. `tile` and each frame's `tile` are plain tileset indices; `ms` is above 0; one entry per tile, at most 1024 frames per entry and 65536 frames in all. The `tiles` array does not change and collision follows it (`solidTiles` lists the tile the cell holds, not the frame it shows). The normal map and the emission of a lit or glowing map follow the frame, so light and glow match the colour; what blocks Light2D (`occludesLight`) is decided by the cell's own tile. An entry with a problem is not drawn (the scene load reports it with its JSON pointer) and the others still animate. A scene that is not running (the editor with the game stopped) does not move the clock: the maps show the first frame.

**Isometric maps.** `"projection": "isometric"` draws diamond tiles for a 2:1 city, farm or strategy map, still as one batched mesh. `tileSize` is the size of one tile IMAGE (it may be taller than the diamond: a block, a tree, a house). The diamond itself is `tileSize.x` wide and `groundHeight` tall (0 = `tileSize.y`), and its top corner is `groundOffset` pixels below the top edge of the image. The entity's position is the TOP corner of cell (0, 0); `+col` runs down and to the right and `+row` down and to the left, so cell (c, r) has its centre at `(px + (c - r) * tileSize.x / 2, py - (c + r + 1) * groundHeight / 2)`. Cells are drawn row by row from row 0, left to right, so a tile taller than its diamond overlaps the cells behind it, never the ones in front. Colliders (`solidTiles`), `occludesLight` shadows and `nav.findTilePath` follow the diamonds: a solid cell is a diamond, and a tile path moves between the cell centres. The editor outlines and picks the map by the diamond that holds all its cells. Sprites cannot sit between the rows of a Tilemap: draw the ground as a Tilemap on a low `layer` and the buildings or characters as sprites on a higher one.

```json
{
  "id": "level",
  "name": "Level",
  "components": {
    "Transform": { "position": [-640, 360, 0] },
    "Tilemap": {
      "tileset": "assets/tiles.png",
      "tileSize": [32, 32],
      "width": 6,
      "height": 3,
      "tiles": [
        -1, -1, -1, -1, -1, -1,
        -1, -1, -1, -1, -1, -1,
         0,  1,  1,  1,  0,  2
      ],
      "solidTiles": [0, 1, 2]
    }
  }
}
```

The flat `tiles` array has `width * height` entries. `tiles` may also be written as an array of rows (`[[-1, 0, 1], [2, 2, 2]]`); then the rows define the size and `width`/`height` are not needed: the loader turns the rows into the flat list and sets `width`/`height` from them, and the engine always saves the flat form. In a script `tilemapComponent.tiles` is a flat `Int32Array` COPY (`comp.tiles[i] = x` changes nothing; write `const t = comp.tiles; ...; comp.tiles = t`). The renderer and the 2D collision read the same grid, so what is drawn is exactly what collides. A flat list without `width` is read as ONE row (validation warns). When the engine saves a scene or prefab (`scene_save`, `save: true`, the editor), it writes a flat `tiles` one map row per line with aligned columns, as in the example above, so the file shows the map and a diff shows which row changed. The same writer puts short arrays (`position`, `color`, `tags`, `solidTiles`) on one line and wraps long number lists at about 100 columns. This is plain JSON, so you can keep that layout when you edit a scene by hand, but nothing depends on it; run `scene_format` (section 6) after a hand edit and it puts the map rows and the arrays back in that layout. The tileset image holds tiles of `tileSize`, laid out left to right and top to bottom. `columns` (tiles per image row) is optional: leave it out and it is derived from the image width divided by `tileSize[0]`, so tile 3 of a 4-tile-wide image is the 4th tile of the first row. Set it only for a layout that does not follow the image width. Validation reports a missing tileset, a `tiles` list that does not match `width * height` (or rows of different lengths, or strings instead of integers), and tile indices outside the tileset image.

How tiles collide (verified against the physics rules):

- Every tile index in `solidTiles` becomes part of one static body per Tilemap. Horizontal runs in a row are merged, and identical runs in consecutive rows are merged too.
- Tile shapes are on layer 0, with friction 0.5 and no bounce. They are not triggers, so tiles raise no trigger events, and they are not one-way.
- Tile indices that are not in `solidTiles` are drawn but never block.
- **Tile shapes (`tileShapes`).** A solid tile need not fill its cell: a half-height slab, a slope, a fence post. List the tile in `tileShapes` as `[{"tile": 7, "shapes": [{"rect": [0, 8, 16, 8]}, {"polygon": [[0, 16], [16, 16], [16, 0]]}]}]` (tile pixels, origin at the top-left of the tile, +y down) and a cell showing that tile collides with those shapes instead of the whole cell. The shapes turn with the cell's `flipX`, `flipY` and transpose bits (`make_tile`, `rotate`), exactly like the picture. A tile in both `solidTiles` and `tileShapes` uses its shapes. Whole-cell solids next to a shaped cell are still merged into long boxes, and writing a shaped cell (`tilemap.set_tile`, scripts) rebuilds only that cell's shapes. A concave polygon is cut into convex pieces for you; a polygon with no area (points in a line) or whose edges cross each other is left out and the log says which tile and shape (`physics` warning, once per change of `tileShapes`). Only orthogonal maps: an isometric map ignores `tileShapes` and keeps its whole diamonds. Navigation (`nav.findTilePath`) does not read the shapes: a tile that must block paths goes in `solidTiles` too (physics still uses its shapes). Physics compares a hash of the list with the last one every fixed step to notice a change, so a very long `tileShapes` costs a little per step. A map may create at most 100000 tile collider shapes; the cells after that have no collider and the log says so. An invalid `tileShapes` (`check_tilemap` and the scene load name the JSON pointer) is ignored as a whole until it is fixed.
- Merging can leave seams between boxes of different heights. A character with friction can catch on a seam when it slides along a wall. Give characters `friction: 0` against walls, or use a circle or capsule foot.
- Tiles cannot carry behaviour. Coins, enemies and spawn points are entities spawned by `scene.import_ascii` from the legend (above).

**Editing a map without rewriting rows.** When the level lives in an args file (`levels/1-1.json`), change it with `scene.ascii_edit` (MCP `scene_ascii_edit`) instead of counting characters in a 300-column row. `ops` run in order, all-or-nothing (an error names the op, `ops[2]`, and writes nothing); columns and rows count from 0, row 0 = top:

```
factoria call scene.ascii_edit '{"file":"levels/1-1.json","ops":[
  {"op":"put","col":40,"glyph":"o","above":1},
  {"op":"fill","rect":[10,20,4,1],"glyph":"#"},
  {"op":"replace","from":"o","to":".","rect":[100,0,30,23]},
  {"op":"insertColumns","at":60,"count":5},
  {"op":"deleteColumns","at":200,"count":3}]}'
```

`put` takes `row` (absolute) or `above` (cells above the ground of that column, 1 = standing on it; ground = the topmost tile listed in the file's `tilemap.solidTiles`, else the Tilemap of the scene the file builds). `insertColumns` without `glyph` repeats the column left of `at` with every object glyph turned into `.`. The file keeps its other keys and order, with one row per line. When the file has a `path` the level is rebuilt like `scene.import_ascii @file` (`rebuild: false` skips it) and the result lists every object with its glyph and `cell`; `dryRun` writes nothing and returns the edited `rows`.

#### Rule layers: dress tiles from a logic layer

Paint WHAT a cell is (ground, wall, water) in the logic layer and let rules choose the tiles: a wall with a top, grass in three variants, a tree that is two tiles wide and three tall. `Tilemap.logic` holds one integer per cell (0 = empty, 1..65535 = what you decide), with the size and row order of `tiles`. `Tilemap.rules` holds the rules. The evaluator is `apply_tile_rules` and the checker `check_tile_rules` (fa/scene/tile_rules.h); both read only the Tilemap values.

```json
{"values": {"ground": 1, "wall": 2, "water": 3}, "seed": 0, "auto": true,
 "rules": [{"name": "wall top", "pattern": ["* . *", "* wall *", "* * *"], "tiles": [12]}]}
```

A rule says: where this PATTERN of logic values surrounds a cell, write these tiles. Keys of a rule:

- `name` (required, unique), `target` ("" = this Tilemap's own `tiles`; otherwise the NAME of another Tilemap entity of the same map: a layer for the decorations, one for the tops).
- `pattern`: N rows of N space-separated tokens, N odd from 1 to 7 (`["wall"]` is 1x1). The CENTRE token is the cell being dressed. Tokens: a value name or number (`wall`, `2`), `*` anything, `!wall` anything but wall, `.` empty (0), `!.` not empty. Cells outside the map read as empty, so `. wall` tests the edge of the map too.
- `tiles` (+ `weights`): candidate tiles, one is picked per cell (flip bits allowed); or `stamp` `{"w", "h", "tiles"}` (-1 = leave that cell) with `anchor` [x, y], the cell of the stamp put on the matched cell.
- `chance` 0..1 and `seed`; `mirrorX`, `mirrorY`; `offset` [x, y]; `every` [x, y] and `everyOffset`; `stop` (default true).

How a cell is evaluated: cells run row by row, rules in file order. A rule fires on a cell when `every` allows it (`(col - ox) % ex == 0` and the same for rows), the pattern matches and `chance` lets it through. It then writes at the cell plus `offset`. `stop: true` ends the rules of THAT target for this cell (a rule of another target still runs); `stop: false` keeps looking, and where two writes meet the later one wins. `mirrorX` / `mirrorY` also try the pattern mirrored (as written first, then x, y, both); a mirrored match is the whole rule mirrored: the offset, the stamp with its anchor, and the flip bit of every tile written.

Determinism: the chance and the pick among `tiles` come from a hash of (`rules.seed`, the rule's `seed`, column, row), never from a clock or random state, so the same map gives the same tiles on every run and platform, and re-evaluating one area gives what evaluating the whole map gives there.

Output layers: a Tilemap that any rule names as `target` (and the rules' own Tilemap for `""`) is an OUTPUT layer. Evaluating a region REWRITES every cell of that region on the output layers; a cell no rule writes becomes empty (-1). So a hand-painted tile on an output layer lasts only until the next evaluation around it; paint on a layer no rule writes (or in the logic layer) instead. After a logic edit at (c, r) only the cells within `tile_rules_reach(rules).total()` of it (window N/2 + offset + stamp extent) are evaluated again. A stamp that crosses the map edge writes only the cells inside the map. Tiles are written with `set_tilemap_tile`, so physics and navigation see them.

Examples:

```json
[{"name": "wall top",   "pattern": ["* . *", "* wall *", "* * *"], "tiles": [12], "stop": false},
 {"name": "wall front", "pattern": ["* wall *", "* wall *", "* * *"], "tiles": [13]},
 {"name": "grass",      "pattern": ["ground"], "tiles": [1, 2, 3], "weights": [6, 2, 1]},
 {"name": "tree", "target": "decor", "pattern": [". . .", ". ground .", ". . ."],
  "stamp": {"w": 2, "h": 3, "tiles": [30, 31, 32, 33, 34, 35]}, "anchor": [0, 2],
  "every": [4, 4], "chance": 0.5, "stop": false}]
```

`check_tile_rules` finds what parsing cannot see, with a JSON pointer and the rule name: a `target` that is not a Tilemap of the map (with did-you-mean), a tile outside the tileset, a stamp anchor outside the stamp, a pattern that asks for a value no cell holds (warning), a rule hidden by an earlier `stop` rule that matches everywhere it does (same target, chance 1, `every` 1x1; warning) and a rule whose pattern matches no cell on the current map (a hint, not an error: edit the logic and it may fire), a rule with target "" when the map itself is missing, and a map whose width x height is over 16,777,216 cells (one error, nothing else is checked). The "matches no cell" hint is skipped, with one warning, when rules x cells is over 33.5 million tests (a map of 1024 x 1024 with more than 32 rules): the result never depends on how fast the computer is. At most 100 issues are listed, then one line says how many more. Put the more specific rules first.

**Running the rules (M102).** Three ways, all the same evaluation:

- `tilemap.apply_rules {id, rect?}` dresses the map once (the whole map, or `rect` `{col, row, w, h}` clipped to the map). `target` names are resolved to Tilemap entities that are CHILDREN of the entity holding the rules (looked at first) or have the same PARENT (siblings; the siblings of a root are the other roots); an unknown name is refused before anything is written, with the JSON pointer of the rule and a did-you-mean. It answers `{id, region, changed, outputs: [{target, id, changed, previous: [{col, row, tile}], changes: [{col, row, from, to}] (the first 200), changesTruncated}]}`, one output per layer the rules write. `previous` lists the old tile of every cell that changed in the shape `tilemap.set_tiles` takes: `tilemap.set_tiles {id: <the output's id>, cells: <its previous>}` restores that layer exactly (one call per output layer undoes the evaluation). Script: `entity.tilemap.applyRules(rect?)`.
- `tilemap.check_rules {id}` is `check_tile_rules` plus the shape problems of parsing, every issue as `{severity, pointer, rule, message, hint}` (`rule` is the rule's name, `pointer` is relative to the component); `semantic` is false when only the shape checks could run (the rules do not parse, or `tiles`/`logic` are not width x height cells). Script: `entity.tilemap.checkRules()`.
- With `"auto": true` (the default) the engine dresses by itself. Each fixed step, after the scripts' `onFixedUpdate` and BEFORE the physics step, every Tilemap with non-empty rules whose logic layer changed is evaluated again, only around the edits (`tile_rules_region_for_edits`: the cells within the rules' reach of each edited cell); a script that digs with `setLogic` in `onFixedUpdate` therefore collides with the new tiles in the same step. A whole-array change of `logic` (a scene load, `scene.set_component`, a script assigning the array, a resize), changed `rules`, or a Tilemap seen for the first time (a scene load, a spawn) evaluates the whole map once. A Tilemap with no rules costs one test per frame, an unchanged one a stamp comparison, and a Tilemap whose `logic` is empty is not evaluated. The result depends only on the logic and the rules (never on the frame rate, the order of edits or the clock), so replays and recordings give the same tiles. In the editor (outside play) a caller runs the same pass with `Engine::update_tile_rules()` after a command. `"auto": false` leaves the evaluation to `tilemap.apply_rules`.
- The evaluator is given only maps whose `tiles` (and `logic`, when present) hold exactly width x height cells; otherwise the commands answer with an error that says so, and the hook skips the map. The rules' own Tilemap must have `tiles` (all -1 is fine); a rule's target must have the same size.

**Editing blocks of tiles and the logic layer (M102).** Four commands edit a Tilemap of the running world (`scene.save` keeps it; ortho and isometric maps share the grid, row 0 = top row); each takes `layer: "tiles"` (default) or `"logic"` (the integer layer `Tilemap.logic`, values 0..65535):

- `tilemap.set_tiles {id, cells: [{col, row, tile}]}`: a whole brush stroke in one call. Cells outside the map are skipped and counted in `outside`; one invalid value writes nothing.
- `tilemap.fill {id, value, rect: {col, row, w, h}}` or `{id, value, flood: {col, row, diagonal?}}`: a rectangle (clipped to the map) or the 4- (or 8-) connected region of cells that hold the same value as the start cell. A flood, a rectangle or a list over 1,048,576 cells (`kMaxTileEditCells`; it also caps the `cells` of `tilemap.set_tiles`, the block of `tilemap.stamp` and the rect of `tilemap.copy`) is refused with nothing written, and so is a map whose `tiles` do not hold width x height cells.
- `tilemap.copy {id, rect}` returns `block: {w, h, tiles}` (flip bits kept; cells outside the map read -1, or 0 on the logic layer); `tilemap.stamp {id, col, row, block, flipX?, flipY?, rotate?: 0|90|180|270}` writes such a block with its top-left corner at (col, row). The block is turned clockwise and then mirrored, and on the tiles layer each tile's own flip bits turn with it, so a rotated stamp shows the same picture turned. A -1 in a block leaves the cell as it is (a copied empty cell does not clear its target).
- Every writing command answers `{changed, outside, previous}`. `previous` lists `{col, row, tile}` with the old value of each cell that changed, once per cell: pass it back as `cells` of `tilemap.set_tiles` (same layer) to undo exactly. The writes go through the same path as `tilemap.set_tile`, so 2D physics, navigation and the tile rules see them.
- Scripts: `entity.tilemap.setTiles(cells, {layer})`, `fill(value, {rect} | {flood}, {layer})`, `stamp(col, row, block, {flipX, flipY, rotate, layer})`, `copy(rect, {layer})` (returns the block), `logicAt(col, row)` and `setLogic(col, row, value)`.
- Tile indices are checked against the tileset image when the Tilemap has one (`tileset_tile_count`); on a map whose tileset cannot be read they are not.

**Maps made in Tiled or LDtk (M102).** `scene.import_map {file, scene, level?, into?, mapping?, dryRun?, force?}` turns a `.tmx`/`.tmj` or `.ldtk` map into Tilemap entities (one per layer and tileset, with flips, animations, tile collision, parallax, and LDtk IntGrid `logic` plus its auto rules as `rules`) and objects into entities or prefab instances (`mapping`: `{"<type or name or *>": {"prefab"|"components"|"collider"|"skip"}}`). Importing the edited map again keeps what you changed in the engine (`kept`), `force` overrides it, `dryRun` shows the plan. Full reference: docs/assets/ASSETS_IMPORT_MAPS.md.
