# Worlds from a painted map (M112)

Paint a small grayscale picture of a continent, an island or a valley and get a whole world from it: a `Terrain3D` with the
detail a painting cannot hold, rivers that run downhill from the rain, lakes in the basins, dry land behind the mountains, a
map of biomes that paints the terrain layers and sets the scatter rules, and a 2D overworld `Tilemap` from the same picture.
This page is the shared reference of the milestone: the two documents (`*.worldmap.json` and `*.biomes.json`), the grid
conventions every algorithm follows, and the commands. The documents and the algorithms are real; the commands are
marked where a later package of the milestone adds them.

| Part | What it is | State |
|---|---|---|
| [`*.worldmap.json`](#the-worldmapjson-document) | the pictures, the seed and the size of one world | document, parser, `worldmap.create` and validation built |
| [`*.biomes.json`](#the-biomesjson-document) | the biomes: a box of height, moisture and latitude, a terrain layer, a tilemap terrain, scatter rules | document, parser, `biomes.create` and validation built |
| [The algorithms](#the-algorithms-and-their-conventions) | detail, flow, rivers, lakes, rain shadow, biomes on plain grids | built (pure functions on grids, `fa/core/world_map.h`) |
| [Commands](#commands) | `terrain.from_map`, `tilemap.from_map`, `biomes.create`, `worldmap.create` | `terrain.from_map`, `tilemap.from_map`, `biomes.create` and `worldmap.create` built |
| [The World Map section](#the-world-map-section) | paint height and rain in the editor (Panels > World map); the terrain rebuilds under the brush; hand sculpting stays on top | built |

## The pictures

- **Elevation** (required): a gray PNG, 8 or 16 bit (a colour PNG is read as its luminance; 16 bit keeps every bit). Black is the
  lowest point, white is `heightScale` metres. A small picture is enough (256 x 256 is plenty): the detail is added at the
  terrain's own resolution.
- **Rainfall** (optional): the same kind of PNG, white is the wettest place. It may have another size than the elevation (it is
  sampled bilinearly). Without it the moisture is uniform (0.5) before the rain shadow.
- **Sculpt** (optional): a 16-bit gray PNG, the hand sculpting of the artist, see [The sculpt layer](#the-sculpt-layer).

**Orientation.** The first row of every picture and every grid is the top of the picture, the north edge of the world and the
`-Z` edge of the terrain (`TerrainHeights` row 0). The first column is the west (`-X`) edge. Pixels are the vertices of the
heightfield: a picture of N x N pixels covers N - 1 cells and its first and last pixel are the edges of the terrain.

## The `*.worldmap.json` document

```json
{
  "format": "factoria.worldmap/1",
  "elevation": "assets/maps/island.png",
  "rainfall": "assets/maps/island.rain.png",
  "seed": 7,
  "size": 2048,
  "heightScale": 400,
  "seaLevel": 0.1,
  "latitude": [30, 50],
  "windDirection": 90,
  "biomes": "assets/maps/island.biomes.json",
  "sculpt": "assets/maps/island.sculpt.png"
}
```

Only `format` and `elevation` are required. An unknown key is an error with a "did you mean"; every error names the file, the JSON
pointer, what is wrong and how to fix it.

| Field | Type, range | Default | Meaning |
|---|---|---|---|
| `format` | `"factoria.worldmap/1"` | required | the document type and version |
| `elevation` | project path of a `.png` | required | the painted elevation; white = `heightScale` metres |
| `rainfall` | project path of a `.png` | none | the painted rain; without it moisture starts uniform at 0.5 |
| `seed` | integer, 0 or more | 0 | seeds the detail noise and the erosion: the same seed and pictures give the same world |
| `size` | number, 1 to 1e6 | 2048 | metres of the terrain side (the terrain is square) |
| `heightScale` | number, 0.001 to 1e5 | 400 | metres of a white pixel |
| `seaLevel` | number, 0 to 1 | 0.1 | the sea surface as a fraction of `heightScale`: rivers end there and no lake forms under it. Keep it equal to the top of the `ocean` biome |
| `latitude` | `[min, max]`, degrees, -90 to 90, `min <= max` | `[30, 50]` | the latitude of the south (bottom) and north (top) edge; the biomes read the absolute value |
| `windDirection` | number, 0 to 360 | 90 | the compass bearing the wind blows **towards**, clockwise seen from above: 0 north (`-Z`), 90 east (`+X`), 180 south, 270 west. 90 is a westerly wind |
| `biomes` | project path of a `.biomes.json` | none | the biome set; without it the built-in default set is used |
| `sculpt` | project path of a `.png` | none | the hand-sculpt layer |

The parser is `parse_worldmap` / `load_worldmap` in `fa/scene/world_map_doc.h`; `worldmap_to_json` writes the canonical form
(every key, the optional paths only when set) and `parse_worldmap(worldmap_to_json(d)) == d`.

## The `*.biomes.json` document

```json
{
  "format": "factoria.biomes/1",
  "biomes": [
    {"name": "snow", "minHeight": 0.85, "layer": 3, "tilemapTerrain": "snow"},
    {"name": "forest", "minMoisture": 0.45, "layer": 4, "tilemapTerrain": "forest",
     "scatter": [{"meshes": [{"mesh": "assets/models/oak.glb", "weight": 1}], "density": 0.02, "slopeRange": [0, 30]}]},
    {"name": "grassland", "layer": 0, "tilemapTerrain": "grass"}
  ]
}
```

A biome is a box in three values: the height of the ground (0 to 1 of `heightScale`), its moisture (0 to 1, after the rain shadow)
and the absolute latitude (0 at the equator, 90 at a pole). **Every range is inclusive. The list is ordered: the first biome
whose box holds a cell wins, so put the specific biomes (snow, beach) before the general ones. A cell no biome holds takes
the last biome, so the last one is the fallback and should cover everything.** A document has 1 to 255 biomes; the id of a
biome is its index.

| Field | Type, range | Default | Meaning |
|---|---|---|---|
| `name` | non-empty string, unique | required | the biome's name, used in messages and by the editor |
| `minHeight`, `maxHeight` | 0 to 1, min <= max | 0, 1 | height range, as a fraction of `heightScale` |
| `minMoisture`, `maxMoisture` | 0 to 1, min <= max | 0, 1 | moisture range |
| `minLatitude`, `maxLatitude` | 0 to 90 degrees, min <= max | 0, 90 | range of the absolute latitude |
| `layer` | integer, -1 to 7 | -1 | the `Terrain.layers` index painted where the biome is; -1 paints nothing |
| `tilemapTerrain` | string | empty | the name of a terrain of the `Tilemap`'s `terrains` (autotile) that `tilemap.from_map` paints; empty leaves the biome empty in the 2D map |
| `scatter` | array of at most 8 rules | none | the scatter rules of the biome (below) |

A **scatter rule** is an object with the JSON fields of a `ScatterRule` component (`docs.components ScatterRule` lists them): `meshes` (required,
1 to 16 `{"mesh", "weight"}` objects), `density`, `minSpacing`, `slopeRange`, `heightRange`, `scaleRange`, `alignToNormal` and
`seed`. Two fields are not allowed because the command sets them: `layerMask` (the rule is limited to the biome's `layer`,
which is why a biome with scatter rules needs a `layer` of 0 or more) and `terrain` (the terrain the command builds). The parser
checks keys and shapes; the values are checked by the scatter code (`scatter_rule_problems`) when the rule is applied.

**The default set** (`default_biomes()`), in order: `ocean` (height up to 0.10), `beach` (up to 0.14), `snow` (above 0.85),
`tundra` (latitude 60 and up), `rock` (above 0.65), `desert` (moisture up to 0.25), `rainforest` (moisture 0.7 and up, latitude up
to 25), `forest` (moisture 0.45 and up) and `grassland` (the fallback). It paints the layers 0 grass, 1 sand, 2 rock, 3 snow
and 4 forest floor, and names the tilemap terrains `water`, `sand`, `snow`, `dirt`, `rock`, `forest` and `grass`. It sets no
scatter, because the engine ships no tree models: add your own rules to a copy.

## The algorithms and their conventions

`fa/core/world_map.h` holds the pure functions on grids (no World, no files, no commands), so the editor can run them on a
worker thread. Every grid is a `WorldGrid {w, h, cellSize, v}`: `v[row * w + column]`, row 0 is the north / top edge.

| Function | What it does |
|---|---|
| `WorldGrid::sample(u, v)` | bilinear lookup, `u` and `v` from 0 to 1 over the whole grid (clamped at the edges) |
| `refine_detail(base, params, samples)` | the painted map (0 to 1) becomes a heightfield in metres: the painting (bilinear, x `heightScale`) stays as the low frequency; seeded noise (`params.noise`, scaled by `detailAmplitude` x `heightScale`) and hydraulic + thermal erosion add the high frequency. Heights never go below 0 |
| `refine_detail_tile(base, params, samples, rect)` | the same result for any rectangle of the refined grid, bit for bit (below) |
| `refine_detail_affected_tiles(params, samples, baseW, baseH, changedPixels)` | the tiles of the refined grid that a change of some painted pixels can alter: the bilinear footprint of the pixels plus the halo. Each rect is valid for `refine_detail_tile` |
| `refine_detail_halo(params)` | the samples around a tile that its result depends on: `3 x thermal.iterations`, plus `maxLifetime + radius + 2` when there are droplets; 0 with `erode` off |
| `flow_accumulation(heights, rainfall)` | priority-flood (depressions are filled with a tiny epsilon slope, ties broken by cell index), then D8 accumulation of the rainfall (bilinear, 0.5 without one): per cell, the fraction of all the rain of the map that drains through it. Edge cells are outlets |
| `trace_rivers(heights, flow, params)` | the cells with `flow >= riverThreshold` that are above the sea and outside a lake become polylines in sample units, from source to the sea, the map edge or a lake. A tributary ends on the larger river it joins (the confluence point is kept by both paths). Points are cell centres smoothed by two 1-2-1 passes. Ordered by flow, largest first; each path carries its flow |
| `fill_basins(heights, params)` | the basins that hold water: a surface level (the exact spill level) and the cells below it. Basins under `seaLevel`, with fewer than `lakeMinCells` cells or shallower than `lakeMinDepth` metres are dropped. Largest first |
| `rain_shadow(heights, rainfall, params)` | the moisture: the rainfall dried behind mountains. Per cell the air that comes along `windDirection` is looked at over `rainShadowRange` of the map; the highest rise upwind (damped with the distance) dries it by `rainShadowStrength`. Result clamped to 0..1; strength 0 gives the rainfall itself |
| `classify_biomes(heights, moisture, params, rules)` | a biome id per cell, first match wins. Height (as a fraction of `heightScale`) and moisture are clamped to 0..1 first, so a cell above the map's top still gets the top biome and one under 0 the bottom biome |

Units: painted grids are 0 to 1; refined heights are metres; moisture is 0 to 1; latitude runs from `latitudeMax` at row 0 to
`latitudeMin` at the last row. The functions are deterministic: float arithmetic with no contraction, `fa/core/det_math.h`, a
seeded PCG stream, no clock; the same input gives the same bits on every thread count and platform (the tests run each
algorithm with no pool, an inline pool and 1 and 4 threads and compare hashes). Work counts are checked before memory is
allocated, with teaching errors that name the cap.

### The tile contract

The whole-map detail is **defined** as the composition of its tiles, so a repainted stroke rebuilds only its tiles and still
equals a full rebuild.

- The refined grid is cut into tiles of `kWorldMapTile` (128) cells; the last tile of a side also owns the final sample line.
- The noise is a function of the sample's position alone. Erosion of one tile uses only the tile's own window (the tile
  grown by the halo) and a seed derived from the tile index, so the tile order never matters. The droplets of a tile start
  inside the tile (`HydraulicStart` in `fa/core/erosion.h`) and the change they make to the window is added to the result; the
  thermal erosion then runs over the region grown by `3 x iterations`. The droplet count of a tile is `droplets x its area /
  1024^2` (at least 1).
- `refine_detail_tile` accepts any rectangle: it is expanded to the tiles that cover it, each is computed whole, and the
  result is cropped. A rectangle that is not aligned to the tiles therefore costs the work of its covering tiles and still
  matches `refine_detail` bit for bit. The tests rebuild interior, edge, corner and unaligned rectangles alone and compare bits.
- To rebuild after a stroke, pass the painted pixels it changed to `refine_detail_affected_tiles` and call
  `refine_detail_tile` on each returned rect.

### Cost and whole-map functions

`refine_detail` costs the noise fill (one `sample_noise_2d` per sample, with the warp octaves), the droplets (about `droplets`
per 1024 x 1024 samples, each up to `maxLifetime` steps) and the thermal passes; the three are checked against the caps of
`fill_noise` and the erosion before anything is allocated, and the sizes are bounded by `kMaxWorldGridSamples`. The work runs
on the job system by tile and rows; the result does not depend on the thread count.

`flow_accumulation`, `rain_shadow`, `trace_rivers` and `fill_basins` are whole-map functions: they have no tile variant (a
change anywhere can move a river across the map). They cost about one priority-flood (O(n log n)) and 17 bytes per sample for
the flow; `rain_shadow` works on a grid of at most 256 x 256 block means. A caller that rebuilds often (the editor while
painting) can run them on a lower-resolution grid, since `classify_biomes` accepts any size, and run them on the full
grid when the stroke ends. `refine_detail`'s base grid is validated whole on every call (a finite-value scan of the painted
map, small next to the refine itself), also for a single tile.

## The sculpt layer

The generated terrain follows the painting, so a hand-sculpted hill would be lost the next time the painting changes. The sculpt
layer keeps it apart: a 16-bit gray PNG at the terrain's resolution, **32768 means no change**, one unit is `heightScale / 65535`
metres (`sculpt_delta_metres`), and it is added after the generation. Repaint the map, rebuild, and the sculpting is still there.
The World Map section writes this file (Save) when you sculpt with its Sculpt layer.

## The World Map section

It is a section of the Inspector, there for the level's row of the Hierarchy and for a `Terrain3D` entity (it starts
folded; Panels > World map goes to it and opens it): `tools/editor/src/world_map_section.cpp`, on top of `WorldMapModel` (`world_map_model.h`) and
`WorldMapJob` (`world_map_job.h`). What you do in it:

- **Open or make a map.** Type the project path of a `*.worldmap.json` (or pick one from the Maps list) and press Open, or fill
  "New map..." and press Create, which runs `worldmap.create` and opens the result. Save writes the pictures that changed and the
  document. An unsaved map counts as unsaved work: the quit dialog and a project switch ask first.
- **Pick the target terrain.** The `Terrain3D` entity the map builds and the viewport brush paints on (the selected one, or the only
  one, until you pick another; "Use selected" takes the selection). A warning says when the terrain is not the size of the map or when its height range
  (`heightOffset` to `heightOffset + heightScale`) does not hold the map's heights: `terrain.create` centres the range on 0, which cuts
  the high ground off. "Fit the terrain to the map" sets the size, `heightOffset` 0 and the scale (one undo step), which is also what
  `terrain.from_map` sets.
- **Build.** "Build terrain from the map..." asks first and then replaces every height of the target with the refined painting plus
  the sculpt layer, on a worker, with a progress bar and Cancel (a cancelled build leaves the terrain as it was); the heights are written with the Terrain's own `heightOffset` and `heightScale`, so a terrain made
  by `terrain.from_map` gets the same bytes the command wrote (except where it carved rivers). Until you build, strokes change only
  the map and its picture. Build is a step of the terrain's own history (Console: `terrain.undo`), not of Ctrl+Z.
- **Paint.** Layer Elevation, Rainfall or Sculpt; brush Raise, Lower, Smooth or Set; radius (metres of the map), strength, falloff,
  amount or value (0..1, or metres for the sculpt layer). `[` and `]` change the radius and `Shift+[` `Shift+]` the strength, on the
  map and in the viewport. Drag on the map, or, when the terrain is built and "Paint in the viewport" is on, on the 3D terrain (the
  click then paints and does not select). A build turns that on; another selection, another viewport tool, Escape, Play and closing
  the Inspector turn it off. Escape during a stroke takes the stroke back.
- **The map.** A picture of the painted map (heights shaded and tinted, optional rain tint and biome colours, rivers and lake
  outlines from the overlay worker at a reduced size), with the height at the pointer under it. Ctrl or Cmd with the wheel (or a
  pinch) zooms it up to 32 screen units a pixel, a drag with the middle button or Space pans, Home shows the whole map; the wheel
  alone scrolls the Inspector. It is made in tiles of 128 texels on a worker, at the resolution the zoom needs and only where it can
  be seen; the terrain is the precise result.
- **Status.** Strokes done, how many are undoable, tiles pending and the milliseconds the last rebuild took.
- **Generate full world.** Saves the map and runs `terrain.from_map` on the target (heights, biome paint, rivers, lakes, scatter),
  asking first. The editor takes a snapshot of the scene first, so Ctrl+Z removes the entities the command made (rivers, lakes,
  scatter rules); the heights and the splat maps are the terrain's own unsaved data, which a scene undo keeps, so take them back with
  `terrain.undo` in the Console. Disabled, with a tooltip, in a build that lacks the command.

How it works inside. The painted elevation and rainfall are float grids; a brush stroke (raise, lower, smooth, set; rainfall;
sculpt) edits them in memory and returns the rectangle of painted pixels it changed, and a stroke is one undo step of the model.
Map coordinates start at the north-west corner; a `Terrain3D` is centred on its entity with row 0 at -Z, so `terrain_local_to_map`
adds half the map size.

- **Tile by tile.** After a stroke the job asks `refine_detail_affected_tiles` which 128-sample tiles the pixels reach and
  rebuilds only those with `refine_detail_tile` on a worker thread, from the worker's own copy of the painted grid (the terrain is
  never touched there). The worker is handed the pixels that changed, at most a megapixel a frame, and starts when its copy holds
  them all. A tile that finishes while a newer stroke has made it obsolete is dropped and counted, never applied; the tiles that
  were still wanted are rebuilt from the newest copy, so the result equals a full `refine_detail` of the final painting, bit for
  bit.
- **A whole-map rebuild** (Build, or every tile still pending) of a terrain with more than four tile rows (more than 513 samples a
  side) is built in bands of four tile rows, each with `refine_detail_tile`, and applied as one result when the last band is done.
  A newer stroke or a cancel is noticed between two bands: the rest of the old rebuild never runs and none of its bands is applied.
  A banded rebuild costs somewhat more than one `refine_detail` (each band recomputes the overlap with its neighbours: erosion
  droplets and noise), and gives the same heights.
  Within a stroke the terrain follows the brush at most four times a second; the end of the stroke sends what is left.
- **Writing the heights.** On the main thread each finished tile is converted to raw `uint16` (generated height plus the sculpt
  layer) and written into the live `TerrainHeights`, with a dirty rectangle per tile. The tiles that finish after `begin_stroke`
  join one `TerrainStep`, so the step groups by stroke only when the previous stroke finished applying: tiles of stroke 1 still
  pending when stroke 2 begins land in stroke 2's step.
- **Undo is the model's.** A stroke is ONE entry of the editor's undo stack (Ctrl+Z, Ctrl+Y): it calls `WorldMapModel::undo` /
  `redo`, which restore the painted pixels and return their rectangle, and the section rebuilds that rectangle with `rebuild_region`
  (or rewrites the sculpt samples). `terrain.undo` is not an undo path of the section: it never reverts the painted map, so the next rebuild
  or save would bring the stroke back. Use one of the two, not both: a `terrain.undo` typed in the Console between strokes of the
  section moves the terrain's own history, so the heights no longer follow the map until the next rebuild of that area. The model
  keeps 64 steps (and 64 MB); an entry of the editor's stack whose step the model has dropped says so and changes nothing.
- **Whole-map overlays.** Flow, rivers, lakes, rain shadow and biomes depend on the whole map, so they run on request, on a
  reduced grid (`WorldMapOverlayRequest::resolution`, 33 to 1025 samples, 257 by default) on their own worker, and give overlays
  only: river polylines, lake outlines and a biome id grid, in the sample units of that grid. They are not turned into entities
  (`terrain.from_map` does that). A newer request obsoletes the one in flight.
- **Sculpt layer.** Sculpt strokes edit the layer, in metres, at the terrain's resolution; painting the map never changes it, and
  only the samples a sculpt stroke reaches are written again.
- **Files.** Saving writes the 16-bit PNGs of the layers that changed (a first rainfall or sculpt stroke names them
  `<elevation>.rain.png` and `<elevation>.sculpt.png` unless the document already does) and the document.

## Commands

| Command | State | What it does |
|---|---|---|
| `terrain.from_map` | built | builds a `Terrain3D` from a `*.worldmap.json` (or its pictures as arguments): one undo step for the heights and the biome layers, rivers as `Spline` + `Water` entities, lakes, `ScatterRule`s per biome, with counters and `dryRun` (see [3D terrain](#a-3d-terrain-from-the-map)) |
| `tilemap.from_map` | built | the same map as a 2D overworld `Tilemap`: a biome per cell, painted with the `tilemapTerrain` of each biome and re-tiled, one write (see [2D overworld](#a-2d-overworld-tilemap)) |
| `biomes.create` | built | writes a `*.biomes.json` with the default set (`preset`, `overwrite`, `dryRun`) |
| `worldmap.create` | built | writes a `*.worldmap.json` with the defaults and the paths of the pictures you name (`elevation`, `rainfall`, `size`, `heightScale`, `seed`, `biomes`); without `elevation` it also writes a blank gentle-island 16-bit PNG (`resolution`, default 129) next to it to paint on. `overwrite` and `dryRun` as for every writer |

`biomes.create` and `worldmap.create` check what they write with the same parsers the game uses. `project.validate` checks both kinds of file (parse errors with the JSON pointer, a picture or biomes file a world map names that is not in the project (a missing `sculpt` picture is only a warning: the editor writes it on the first stroke), a biome `layer` above 7, an elevation or rainfall PNG that is not grayscale as a warning), and the project graph treats a world map as using its pictures and biomes file, so moves and "unused" checks see them. Floats are written rounded to 4 decimals.

## A 3D terrain from the map

```
terrain.from_map {"entity":"world","map":"assets/maps/island.worldmap.json","resolution":513}
```

`entity` is a `Terrain3D` entity; when no entity has that id the command makes it. Give `map` (the document supplies the
pictures, seed, size, `heightScale`, sea level, latitudes, wind, biomes and sculpt layer) or `elevation` (the picture itself); `rainfall`,
`biomes` and `seed` given as arguments replace the document's. What it does, in order:

1. **Heights.** The painting is refined to `resolution` samples per side (`refine_detail`: noise and erosion add the detail; the
   painted mountains stay), the sculpt layer is added when the document names one (`add_sculpt_layer` in
   `tools/authoring/src/world_map_load.h`: the sum is cut at 0 metres, so neither the detail nor a sculpted dent goes below 0), and
   the result is stored in the heightmap as one `TerrainStep`. The command sets `Terrain.size` to `[size, size]`,
   `Terrain.heightOffset` to 0 and `Terrain.heightScale` to the document's `heightScale` (higher, in whole metres, when the detail
   rises above it): the terrain's range is the map's. `resolution` is `2^k + 1` (33 to 4097); by default 4 times the picture's longer
   side, between 129 and 1025. A terrain that already has a heightmap keeps its size (a different `resolution` is an error).
   **Orientation:** row 0 of the picture is the `-Z` edge and its first column the `-X` edge, and the terrain is centred on its
   entity: a mountain painted in the top-left corner stands at the north-west corner (`-X`, `-Z`).
2. **Biomes and paint.** The moisture is the rainfall dried behind the mountains (`rain_shadow`) and `classify_biomes` gives every
   sample its biome. Each splat texel takes the layers of the biomes of the four nearest samples (bilinear, so a border is one sample
   wide), written in the same step. Splat maps are made when missing (`assets/terrain/<entity>.splat0.png`, a second one when a biome
   uses a layer 4 to 7), at the heightmap's cells up to 1024 texels. A biome with no `layer` keeps the weights its texels have. A biome
   whose `layer` the terrain's `Terrain.layers` lacks is an error at `/biomes/<i>/layer` (an empty `layers` accepts any: the paint is
   stored and a warning says nothing shows it until the layers have textures).
3. **Rivers.** Every river of the map, the largest flow first (a terrain holds 64 spline modifiers; `riversLeftOut` counts the rest),
   becomes a `Spline` entity `<entity>_map_river_<n>` and a river `Water` (`water.add_river`: it carves the bed into the heights it finds
   under it, non-destructively). The river's curve is the lowest ground met so far from its source, so the water only runs downhill, and
   it widens towards the mouth. `rivers: false` skips them.
4. **Lakes.** Each basin becomes a `Water` plane `<entity>_map_lake_<n>` (`water.add_lake`) at the basin's level over its bounding box
   (on a rotated terrain: the world-axis box of that box's four corners; at most 64, the largest first). `lakes: false` skips them. The ocean is yours: `seaLevel` in the result is the sea height in metres
   for `water.add_ocean`.
5. **Scatter.** Every `scatter` rule of a biome that has a `layer` becomes an entity `<entity>_map_scatter_<biomeIndex>_<biomeName>_<k>` (`biomeIndex` is the biome's 0-based position in the file) with a
   `Foliage` and a `ScatterRule` limited to the biome's layer (`layerMask = 1 << layer`) and to this terrain. `scatter: true` also runs
   `foliage.scatter` on each and reports `instances`.

**Running it again replaces, it does not stack.** Before changing anything the command removes every entity whose id starts with
`<entity>_map_river_`, `<entity>_map_lake_` or `<entity>_map_scatter_` (with each river's carve: `terrain.remove_spline`), then makes the
new ones; the same input gives the same heights, so the result is the same terrain. Do not give your own entities those prefixes.
`replaced` in the result counts what was removed. A foliage file written by an earlier `scatter` stays on disk.

**Undo.** The heights and the splat maps are ONE terrain step: one `terrain.undo` takes them back (with the splat maps the run made).
The result's `undo` lists, in order, the command lines that also remove what the run made (scatter rules, rivers, lakes) and restore the
`Terrain` fields; run them in that order. The entities of an earlier run are not brought back by them. `dryRun` computes everything and
reports the counts (`biomes`, `rivers`, `lakes`, `scatterRules`, `layersPainted`) and writes nothing; `save` writes the terrain files
at the end.

Recipe, a whole island:

```
worldmap.create {"path":"assets/maps/island.worldmap.json","size":2048}   // a blank island picture to paint on (or your own PNG)
biomes.create {"path":"assets/maps/island.biomes.json"}                      // optional: edit the copy, name it in the worldmap
terrain.from_map {"entity":"island","map":"assets/maps/island.worldmap.json","dryRun":true}   // look at the counts
terrain.from_map {"entity":"island","map":"assets/maps/island.worldmap.json","scatter":true,"save":true}
water.add_ocean {"level": <seaLevel from the result>}
```

## A 2D overworld Tilemap

`tilemap.from_map {entity, map | elevation, rainfall?, biomes?, seed?, width?, height?, origin?, dryRun?}` fills the `Tilemap` of
`entity` from the same pictures. It resamples the elevation (and rainfall) to `width` x `height` cells (default: the size of the
elevation picture), dries the rainfall behind the mountains, classifies every cell with the biome rules and writes, for each
cell, the autotile terrain its biome names in `tilemapTerrain`. The terrains are placed and the transitions re-tiled with
the terrain's own rules, so coasts and borders get their edge tiles. Row 0 of the picture (north) is the top row of the
Tilemap, starting at `origin` (default `[0, 0]`); cells that fall outside the Tilemap are skipped and counted.

1. Give the Tilemap its terrains: `tilemap.set_terrains` (or `image.tileset.build`, which writes them), with the names the biomes use
   (`water`, `sand`, `grass`, `forest`, `rock`, `snow`, `dirt` for the default set). A biome with no `tilemapTerrain` leaves its cells as they are.
2. Make sure the Tilemap has its size (`width`, `height` and `tiles`, e.g. all `-1`).
3. `tilemap.from_map {"entity": "map", "map": "assets/maps/island.worldmap.json", "dryRun": true}` reports `terrains` (cells per
   terrain), `biomes` (cells per biome) and `untouchedBiomes` without writing; drop `dryRun` to write.
4. `undo` in the result is one `tilemap.set_tiles` line that puts every changed cell back. Save the scene as usual.

A biome that names a terrain the Tilemap does not have is an error at `/biomes/<i>/tilemapTerrain` with a "did you mean", and
nothing is written. The moisture is the rainfall after `rain_shadow`; without a rainfall picture it starts uniform at 0.5.
