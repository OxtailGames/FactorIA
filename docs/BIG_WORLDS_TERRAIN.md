# Big worlds: terrain and foliage

Part of [Big worlds](BIG_WORLDS.md) (the entry page lists every page).

## Terrain (M75.5)

The `Terrain` component draws a heightmap with a GPU level of detail and gives it a collider. In a scene and in scripts
it is called `Terrain` (the C++ type is `Terrain3D`: `Terrain` is already the 2D autotile type). **What it does:** the
heightmap is drawn as tiles that coarsen with distance, painted with up to 8 material layers blended by the splat maps
(P5d), with the holes cut out of the surface, its shadow and its collider, lit and shadowed like a mesh; `collision`;
the counters; and the commands that create, sculpt, paint, cut holes in and generate a terrain, with undo (below). The
brushes in the editor are P5c: Panels > Terrain tool ("Editing in the editor", below).

| Field | Meaning |
|---|---|
| `heightmap` | 16-bit greyscale PNG or `.r16` file (raw little-endian 16-bit, square: its side is `sqrt(bytes / 2)` samples, so 1025 x 1025 is 2 101 250 bytes); empty = flat at `heightOffset`. The side must be 2^n + 1 (33 to 4097); a side of 2^n is padded by one sample. An 8-bit PNG is accepted with a warning (256 heights: terraces) |
| `size` | metres `[x, z]` the terrain covers, centred on the entity, each above 0 and at most 100 000. The heightmap is stretched over it: a 1025-sample map over 2048 m has a sample every 2 m, and resolution and `size` are independent |
| `heightScale`, `heightOffset` | metres of height of a white sample, and metres added after it |
| `splatMaps` | up to 2 RGBA PNG paths; channel c of map m weights `layers[4 * m + c]` (`terrain.paint` writes them). Each map has its own size (16 to 4096) and is read bilinearly; the eight weights of a pixel are normalised to add up to 1. No map, or a pixel no layer is painted on: `layers[0]` |
| `layers` | up to 8 of `{albedo, normal, tileSize, roughness, metallic, normalScale}`. All the albedo textures share one size (at most 4096 x 4096), and so do all the normal textures: the layers become 2D texture arrays with a full mip chain, because 8 layers of separate textures would need more than the 16 sampler pairs a shader stage can read. A size that differs is an error with the pointer (`/layers/3/albedo`) and both sizes. A texture that is missing or unreadable is said once and its layer is a neutral grey (albedo) or flat (normal). `roughness`, `metallic` and `normalScale` are per layer; `tileSize` is the metres one repeat covers. Without layers the terrain is a neutral lit grey |
| `holes` | greyscale PNG; a pixel of 128 or more cuts a hole (caves, wells), one pixel per CELL (`terrain.holes` writes it). Cut out of the surface, its shadow and its collider; `terrain_sample` and `terrain_height_at` report no ground there |
| `lodQuality` | multiplier of the distances where the terrain coarsens (see below) |
| `castShadows` | the terrain casts shadows (the tiles outside the camera still cast, at the levels the camera chose) |
| `collision` | the automatic static collider (see below) |

**How it is drawn.** The terrain is a quadtree over its heightmap. A node of level `l` covers `32 * 2^l` cells and is
drawn as one shared 33 x 33 patch (2048 triangles), instanced, so the finest tiles are 32 cells wide whatever the map's
size. The vertex shader reads the height of each vertex from an RG8 texture of the heights (vertex texture fetch: GLES3
and WebGL2 need no more), and the vertices of odd row and column morph toward the next coarser level as the camera
leaves the level's range, so a tile never shows a crack or a pop against its neighbour. The normals come from the height
texture in the fragment shader (shading does not change when a tile changes level), and the material is the mesh
pipeline's: shadow maps, the depth prepass, SSAO, fog, clustered lights and the post stack treat it as a MeshRenderer.
The tiles are chosen on the CPU for each camera by the jobs system, culling every node's box against the frustum
(against nothing when `castShadows`, so the shadow cascades see the terrain around the camera).

`lodQuality` (clamped to 0.1 to 4) scales the distances: the range of level `l` is `3 * 32 * 2^l * cell * lodQuality`
metres (never less than three node sizes beyond the level below), measured on the ground plane and in the terrain's own
space, before `Transform.scale`. Above 1 the finer levels reach further, below 1 the finest levels are dropped (0.5
drops the finest, 0.25 the two finest). The default 1 draws about a tile per 32 cells near the camera.
`renderStats.terrainTiles` and `terrainTriangles` count the tiles of the main pass and their triangles (2048 each, also
in `triangles`; tiles are not in `meshes`). `render.supports {"feature": "terrain"}` is true on every backend, and its
report has a `limits` object: `maxTextureSize` (the heightmap's side: a map of 4097 samples a side needs 4097, and a GPU
that offers 4096 does not draw it: an error says so once, with the largest side that fits, and the terrain is skipped),
`maxArrayLayers` (the layers of a texture array: 8 for the layers, 2 for the splat maps; the holes are a plain 2D
texture of the heightmap's side minus one, so `maxTextureSize` covers them) and `maxArrayTextureSize` (the side of the
layer textures and of the splat maps). A terrain whose layers or splat maps do not fit them is drawn with neutral grey
layers and the log says why.

**Layers and holes.** The albedo and normal textures are two texture arrays and the splat maps are the slices of a third
one (the control array: RGBA8, one mip level, bilinear), so a terrain with layers reads 3 more textures in the fragment
shader (the fragment stage is at 16 of the 16 texture units that WebGL2 and GLES3 guarantee, pinned by a test: a new
texture has to take the place of another). The holes are not in the control array: they are their own R8 texture, one
byte a cell, read by the vertex shader only, which is where the cut is made. The layers are blended in the fragment
shader, and only a layer with a weight above 0 at a pixel is fetched, so a pixel costs the layers painted on it. Albedo
is sRGB (or linear in a linear scene); normals are the usual tangent-space maps scaled by `normalScale`. The normals of
the terrain itself come from 12 height fetches a pixel (it was 16; the `terrain` rows of `tools/bench`,
docs/performance/PERFORMANCE_BENCH.md). A hole is cut in the GEOMETRY: a terrain with a holes mask draws every tile with
a patch of 4 vertices per cell (4 times the vertices of the shared patch, 4096 against 1089, and the same 2048
triangles), and the vertex shader collapses the quad of a cell whose mask is set, so the main pass, the shadows and the
depth prepass all lose it, with no `discard`. The cut is exactly cell by cell at the finest level; at a coarser level a
quad stands for several cells and its middle cell decides, so a far hole can be a little larger or smaller. A terrain
without a holes mask keeps the shared patch.

**Loading and repainting.** The layer pictures are decoded and their mip levels built by a job, off the render thread
(as the foliage files are): a terrain with new layers draws them neutral grey until the frame after the job finishes (a
reload of the same layers keeps drawing the pictures it had), and the render thread then makes each array with one call,
which is the only stall left (a few ms for 8 layers of 1024 x 1024). A test or a capture that needs the pictures calls
`Renderer::wait_terrain_loaded()` and renders once more (`terrain_loading()` is true while a job runs and also after it
finished, until a frame adopts its result: wait, render, then check it; `game.screenshot` does that itself). A paint
stroke (`mark_dirty` on a splat map) copies only the texels it changed into the control array, through a staging buffer,
one copy a frame: the first stroke after the layers load turns the array into a copyable one and sends it whole once,
the next ones cost their rectangle. A backend that cannot copy, a map that was replaced, a change made without
`mark_dirty`, or a second stroke in the same frame sends the whole array again, and so does EVERY stroke when the splat
maps have different sizes (the smaller one is resampled to the size of the biggest, and the rectangle it painted does
not map to the same texels): give both maps the same size (`splatResolution`) to keep strokes cheap. Rewriting the
`heightmap` file on disk and reloading the asset (the editor's file watcher, `Renderer::reload_asset`) makes the terrain
read it again: the file is read with no lock held (on the render thread, a short stall: 33 MB for 4097 x 4097), and the
heights are replaced only when they differ from the ones in memory and nothing is unsaved (an edit not yet saved always
wins over the file); the undo history of the terrain is dropped with the old heights. A heightmap that could not be read
the first time (the terrain is not drawn and the log says why) is read again when the file is rewritten.

**Relief.** `displacement`, `heightBlend` and the height maps of the layers: [Terrain relief](BIG_WORLDS_RELIEF.md).

**Cost.** Per terrain: 2 bytes per sample on the GPU (33.5 MB for 4097 x 4097) and on the CPU (the same, plus the tile
bounds), and with `collision` 4 bytes per sample more for the collider (67 MB: it keeps its own copy of the heights, see
"Collision"); the layer textures take 4/3 of 4 bytes a pixel each (about 45 MB for 8 albedo layers of 1024 x 1024,
refused above 256 MB per array with an error); the control array takes `side x side x 4` bytes a splat map, at most 2
maps: 128 MB for maps of 4096 x 4096 (it was 192 MB with the holes as a third slice); the holes texture takes one byte a
cell, 16.8 MB for 4097 x 4097, and only a terrain with a holes mask has one. The first paint stroke of a terrain with
maps of 4096 x 4096 converts the control array to a copyable one: for that one frame the old array (128 MB), the new one
(128 MB), the staging buffer (128 MB) and the pixels packed for it (128 MB, on the CPU) exist together, about 512 MB of
peak; the strokes after it cost their rectangle only. A sculpt (`TerrainHeights::mark_dirty`) updates the collider and
the tile bounds only where the rectangle says, and uploads only that rectangle of the height texture (a sub-rectangle
copy through a staging buffer, one a frame). The first sculpt of a terrain converts its texture to a copyable one and
sends it whole once; a stroke after that costs the bytes of its rectangle. A backend that cannot copy sends the whole
texture, 33.5 MB for 4097 x 4097, on the frame after each `mark_dirty`: batch the edits to one `mark_dirty` per frame. A
hole stroke (`TerrainHeights::mark_holes_dirty`, what `terrain.holes` and its undo call) sends only the cells it
changed, like a sculpt: the first one makes the holes texture a copyable one (whole, once); a mask replaced or changed
without a rectangle makes the texture again whole the frame after. A paint stroke sends only its rectangle (see "Loading
and repainting"). Selecting the tiles for one camera is a quadtree walk that visits a few hundred nodes, also for 4097 x
4097 (the timing is printed by the `terrain_lod_tests.cpp` bench). A scene with no `Terrain` pays nothing: no texture,
no program and no job.

**Collision.** `collision` (default true) makes the entity a static heightfield collider built from the same heights the
renderer draws, with the diagonal the patch triangles use, so a ray and the picture meet within float rounding. The
cells of the holes mask are left out of it (a ray, a ball and a character go through) and follow every hole edit. It
needs no `Collider3D` or `Heightfield3D`; an entity with its own `Collider3D` keeps that one, and a non-static
`RigidBody3D` on the entity is refused with a message; an own `Collider3D` that is DISABLED means no collider at all
(disabling it never switches the terrain's on). `Transform` position, rotation and scale apply as for `Heightfield3D`. A
map larger than `Heightfield3D`'s 4096 samples works here (up to 4097). The terrain's collider is a `Collider3D` with
the defaults of the component, since the terrain has none to set them: layer 0, mask -1 (every layer), friction 0.4,
restitution 0, not a trigger; they cannot be changed on the terrain (an entity's own `Collider3D` replaces the terrain's
collider altogether, and would need a `Heightfield3D` of its own). The solver keeps its OWN copy of the heights as
floats (4 bytes a sample: 67 MB for 4097 x 4097, on top of the 33 MB of the `TerrainHeights`) and does not share them: a
sculpt must tell the solver the old AND the new height of the samples it touched (bodies resting on the old surface,
bodies inside the new one), which needs the old values in memory when the edit is seen, and a step must read a snapshot
that a command editing the terrain in the middle of it cannot change.
A `VoxelVolume` with `collision` is a static collider in the same way (a triangle mesh made of the box cover of its chunks, no `Collider3D` needed; docs/rendering/RENDERING_PASSES.md, "Voxel volumes").

**For code that edits or reads the terrain (sculpting, foliage).** `world.terrain().heights(world, entity)` returns the
shared `TerrainHeights` (`data`, `samples`, `set`, `mark_dirty(rect)`, `version`); the renderer, the collider and the
tile bounds each follow its `dirty_since` history, so one `mark_dirty` updates all three. `terrain_sample(world, entity,
worldX, worldZ, out)` and `terrain_height_at` give the height (and the normal) of the surface that is drawn and
collides, through the entity's transform; they return false in a hole (no ground there: a ray, a foliage scatter or a
script sees through it), which is a change from before holes were cut, when they answered every point inside the grid.
`terrain_splat_weights` and `terrain_layer_weights(world, entity, x, z, out)` give the normalised weight of each layer
at a point (what the shader blends), for foliage and for scripts. The declarations are in
`engine/scene/include/fa/scene/terrain.h`.

### Terrain commands

`factoria commands terrain.sculpt` prints every argument. All of them are `edits_project()` commands in the `world`
category.

| Command | What it does |
|---|---|
| `terrain.create {name, size, resolution, heightScale, baseHeight, position, path}` | writes a flat 16-bit PNG heightmap (`resolution` 33 ... 4097, 2^k + 1, default 513; an existing file is never overwritten) and creates the entity with a `Terrain` that uses it. The flat surface sits at `baseHeight`, half way up the `heightScale` range, so it can be sculpted down as well as up. `heightmap` uses an existing file instead and writes nothing. It adds no `layers` (each needs an albedo texture: `scene.set_component`) |
| `terrain.sculpt {entity, tool, center or points, radius, amount, strength, falloff, height, continueStroke, save}` | `tool` is `raise`, `lower` (`amount` metres at the middle of the brush when `strength` is 1), `smooth` or `flatten` (toward `height`, world y, default the surface under the first stamp). `falloff` 0 ... 1 (default 1) is the share of the radius the effect fades over: 1 fades from the middle to the edge, 0 is a hard edge. The brush fades smoothly to 0 at its edge |
| `terrain.paint {entity, layer, center or points, radius, strength, falloff, splatResolution, continueStroke, save}` | raises the weight of `layer` (0 ... 7) and lowers the other 7 in proportion; every texel's 8 weights add up to 255 |
| `terrain.holes {entity, mode, center or points, radius, continueStroke, save}` | `mode` `cut` (default) or `fill` the cells whose centre is in the circle |
| `terrain.generate {entity, seed, frequency, octaves, fractal, amplitude, erosion, thermal, resolution, save}` | replaces the heights by seeded fractal noise (`fbm`, `ridged` or `billow`) and then `erosion` droplets of hydraulic erosion and `thermal` passes of thermal erosion. Without a heightmap, `resolution` makes a new grid and its file |
| `terrain.save {entity}` | writes the edited files (every terrain when `entity` is left out) |
| `terrain.undo {entity, save}`, `terrain.redo {entity, save}` | take back or re-apply the newest edit of that terrain |

**A brush is a circle in world metres.** `center [x, z]` is one stamp; `points [[x, z], ...]` (up to 4096) is a stroke,
applied in order, each stamp seeing the one before. The edit is **live in memory**: the renderer, the collider and every
reader of `TerrainHeights` follow it with ONE `mark_dirty` per command, so a stroke costs one texture upload. The files
are written only when you ask: `save: true` on the command, `terrain.save`, or any scene save (`scene.save`, the
editor's Save). Each file is replaced atomically. The brushes honour the entity's transform (position, rotation about Y,
scale): `center` and `radius` are world metres, and `amount` and `height` are world metres of height too. `radius` may
cover at most 1024 samples (heights) or texels (holes, splat) across; a stroke may visit about 67 million of them in
all. Both limits are counts, not times, so a result never depends on the machine's speed, and they are checked before
anything changes.

**Every file a terrain command writes** (the `path` of `terrain.create`, the default `assets/terrain/<name>.*.png`
names, and the `heightmap`, `holes` and `splatMaps` paths of a save) follows the project write rules: it must lie inside
the project, so an absolute path or one that leaves the folder with `..` is refused with the field and the fix, unless
the caller has the `WriteAnywhere` permission; a managed folder is refused too. A default name is made unique
(`ground.height.png`, `ground_2.height.png`...) when a file or another terrain already uses it, ignoring case.
`terrain.create` without a `name` takes `terrain`, `terrain_2`... the first free id; `path` together with `heightmap` is
refused. `terrain.paint` makes the splat maps only when the brush changes a texel.

**One command is one undo step, per terrain.** `terrain.undo` and `terrain.redo` put the samples of the newest sculpt,
paint, holes or generate back, bit for bit, in every plane the command touched. The history keeps 64 steps and 256 MB
per terrain, is not saved with the scene, and is cleared when the scene loads. A first `terrain.holes` or
`terrain.paint` that made the mask or the splat maps also sets `Terrain.holes` or `Terrain.splatMaps`: `terrain.undo`
takes those paths back (the mask or maps are gone again, or the ones the scene had come back) and `terrain.redo` makes
them again, with the same paths; a file a save already wrote stays on disk, unused. A `heightmap` a `terrain.generate`
chose is not undone: the path stays and the data is what goes back. A command that fails changes nothing and adds no
step. The result of an edit has `undoDepth`, `unsaved` (files with edits not written yet) and `undo` (the command that
takes it back).

**A stroke in pieces: `continueStroke`.** A command that edits (sculpt, paint, holes) takes `continueStroke: true` to
add its changes to the newest undo step instead of making one: a tool that applies a stroke live, a few stamps per
frame, makes the first call without it and the others with it, and the whole stroke is ONE step of `terrain.undo`. It is
refused (with the pointer `/continueStroke`) when the terrain has no step to continue, when an edit was undone since,
and when the newest step was made by another command. A piece that changes nothing adds nothing (and the stroke's first
piece must have changed something for the next ones to continue it). Cut into pieces, a stroke gives the same ground as
one call up to the rounding of the stamps' blending (at most two raw 16-bit units of a sample, about 0.003 m at a height
scale of 100).

**Errors teach.** Each error names the JSON pointer of the argument (`/radius`, `/points`, `/layer`, `/resolution`),
what is wrong and the fix: a `resolution` that is not 2^k + 1 lists the ones that work, an unknown argument gets "did
you mean", an entity without a `Terrain` or without a heightmap names the command that makes one, and a `layer` beyond
`Terrain.layers` says how many there are.

### Terrain under a spline

`terrain.apply_spline` shapes the terrain along a [`Spline`](SPLINES.md) (M110): a road flattens the ground, a river
carves a bed. `terrain.remove_spline` gives the ground back.

```
terrain.apply_spline {"spline":"road","falloff":8}
terrain.apply_spline {"spline":"river","mode":"carve","depth":2,"falloff":6,"paintLayer":2,"clearFoliage":true}
terrain.remove_spline {"spline":"river"}
```

- `spline` is the id of the entity with the `Spline`. `terrain` is the entity with the `Terrain`; leave it out when the
  scene has one. The curve is taken in world space, so a moved `Transform` of either entity counts.
- The band is measured on the ground plane (the height of the curve does not widen it): a sample at most half the width
  from the curve is in the flat band (`width` of the command, else the width of the spline at that point, which is
  `points[i].width` or `Spline.width`), its weight is 1; over the next `falloff` metres (default 6) the weight goes down to
  0 (`falloffShape` `smooth`, the default, or `linear`), and beyond it the terrain is untouched, bit for bit.
- `mode: "flatten"` (default) sets the height to the curve's height, blended by the weight, so the road can also raise
  the ground. `mode: "carve"` sets the height to `curve height - depth` (`depth` in metres, default 1.5) and never raises
  the ground: a curve that runs above the terrain changes nothing. The bank of a river is the curve itself, so draw it
  where you want the water level and the bed is `depth` under it (`water.add_river` carves it this way and adds the water).
- `paintLayer` (0 to 7) paints that layer along the band with `paintStrength` (0 to 1, default 1) times the weight, in
  the splat maps like `terrain.paint`; the maps are created when the terrain has none. `clearFoliage: true` removes the
  instances of the `Foliage` entities (`foliage`: a list of ids, default every one with an instances file) that stand
  inside the flat band (the half-width, not the falloff); the instances are written to their files and kept in memory
  for `terrain.remove_spline`.
- `priority` orders several splines on one terrain: they are applied by priority, then by the id of the spline entity
  (alphabetical), whatever the order of the calls, so two roads that cross give the same ground and the same one in
  every session. The one applied last wins the crossing.
- `dryRun: true` computes and returns the counts (`changedSamples`, `paintedTexels`, `foliageRemoved`, `rect`, `bounds`)
  and changes nothing: no sample, no file, no map. `save: true` writes the height file, the splat maps and the foliage
  files; otherwise the terrain is `unsaved` as after `terrain.sculpt` and `terrain.save` writes it.

The work is bounded: only the samples inside the bounding box of the curve plus width and falloff are looked at, one
nearest-point query per block of 8 x 8 samples, so a short road on a 1025-sample terrain does not scan the terrain. The
pristine heights (and splat texels) of the 64 x 64 tiles the splines touched are kept in memory, at most 256 MB; a call
that would pass it is refused with the numbers.

**It is not a one-way edit.** The terrain keeps what it had before each spline, and which samples a spline wrote. Editing the
spline (a point, the width, its transform), moving the terrain or destroying the spline entity makes the next frame (also
a frame of the paused editor) put back what the splines had written in the touched area and apply every modifier on it
again, and the heightfield collider follows (a ray or a falling body meets the new ground). Only the samples a spline wrote,
its flat band and its falloff, are put back, by `terrain.remove_spline`, by an edit of the spline (a gizmo drag included)
and by re-applying an overlapping spline: a `terrain.sculpt` or `terrain.paint` stroke made anywhere else stays, even
inside the rectangle the spline covers (the box of the curve grown by half the width and the falloff). A stroke inside a
band (the flat band and its falloff) is lost: the next re-apply of that band, an edit of the spline, a re-apply of an overlapping
spline or `terrain.remove_spline` writes the modifier's ground over it. Sculpt and paint outside the bands, or take the modifier off first. The foliage is not re-cleared by an edit: run `terrain.apply_spline`
again, which puts back what the last call removed and clears the new band.

A spline that moves every frame (a `SplineFollower` on it, an animated transform or a script that edits its points) makes
its modifier apply again every frame: the cost is that of the band's samples, so keep such a spline narrow or take its
modifier off while it moves.

A modifier names its spline by id as well as by entity, so it survives a scene that is loaded again while the terrain
keeps its heights in memory (a scene reload, Play and Stop, an editor undo): when the entity comes back with the same id the
modifier follows it, and when no entity has that id any more the terrain is restored. Only reading the terrain's heightmap from
disk again drops the modifiers. If the splat map of a terrain with modifiers changes size, the kept original texels of the old
size are dropped (a warning says so) and the painted layer is applied again where a modifier changes. The curve's height is cut to the terrain's range (`Terrain.heightOffset` up
to `heightOffset + heightScale`): the result's `clamped` counts the samples cut and `warnings` says so. A re-apply that
would pass the 256 MB of kept original samples changes nothing and is logged once. It is tried again only when something it looked at changes: the spline or a matrix moves again, a modifier is added or removed (`terrain.remove_spline` frees kept samples), not on every frame.

Limits:

- The modifiers live in the memory of the session. They are not saved with the scene: when the terrain's heights are read
  from the files again (a new session, a reload from disk) the saved samples are the new original ground and the road
  stays as it was written (use `save: true` or `terrain.save` to write it).
- `terrain.undo` does not know about modifiers; a sculpt stroke inside a band is replaced the next time that band is
  applied (its result carries a note when the terrain has modifiers). Use `terrain.remove_spline` to undo a road.
- Destroying the spline entity restores the terrain but not the foliage; call `terrain.remove_spline` first for that. The
  history of `foliage.*` commands goes stale after a clear (its state differs from the one it recorded).
- The water surface of a river is not made by this command: it shapes the bed. `water.add_river` calls it and adds the
  `Water` along the same spline.

### Editing in the editor

The Terrain tool of the Inspector ([docs/editor/EDITOR_PANELS_WORLD.md](editor/EDITOR_PANELS_WORLD.md#terrain-tool)) is a brush on the
selected `Terrain`: sculpt (raise, lower, smooth, flatten), paint a layer, cut or fill holes, with radius, strength and
falloff, a cursor ring on the ground under the mouse and `[` `]` for the radius. It sends the commands above
(`terrain.sculpt`, `terrain.paint`, `terrain.holes`) a few stamps at a time while the mouse moves, with
`continueStroke`, and records ONE editor undo entry at the release (`terrain.undo` / `terrain.redo`), so Ctrl+Z takes a
whole stroke back. A terrain command from the Console, the AI or MCP is an undo entry too (one per call), and Play edits
a copy of the terrain that Stop throws away, so a game never changes what the editor holds. A scene save writes the
terrain files; a write error names the file and keeps every edit in memory.

### Editing foliage in the editor

The Foliage tool of the Inspector ([docs/editor/EDITOR_FOLIAGE.md](editor/EDITOR_FOLIAGE.md#foliage-tool)) is the brush of
`foliage.paint` on the selected Foliage, on the terrain of its `ScatterRule.terrain` (else its own `Terrain3D`, else its
parent's). The stamps of a stroke are sent as a few `foliage.paint {points}` pieces, the first without `continueStroke`
and the next ones with it, so a stroke is ONE step of the Foliage's history and ONE editor undo entry (`foliage.undo` /
`foliage.redo`), pushed at the release. What a piece costs is the rewrite of the whole instances file: the editor sends
a piece at most every 0.2 s, or every twice the duration of the last call when that is longer (up to 3 s), and what the
mouse draws meanwhile goes in the next piece (up to 512 stamps). The release sends the rest. A Foliage near the
2,000,000 limit therefore rewrites 52 MB a few times a second, not once per frame.

The editor's undo list follows the Foliage's history: every undo row carries the `historyId` and the step number of its
step. When the history lets go of its oldest steps (more than 64 steps or 128 MB), or clears itself (`historyReset`,
`stale_history`, `historiesEvicted`), the rows numbered at or below `historyLost` (all of them, for a clear or another
`historyId`) leave both lists and a toast names the limits, so no row is left that can only answer `nothing_to_undo`. A
row of a Chain entry that also holds other edits keeps them.

### Terrain data formats

All of them are PNG (or raw) files in the project, with row 0 at the **-Z edge** of the terrain and column 0 at the -X
edge, in the terrain's local space (before `Transform`).

| File | Format |
|---|---|
| heightmap | 16-bit greyscale PNG, or raw little-endian `.r16`; 2^k + 1 samples a side. Height in metres = `heightOffset` + `heightScale` * value / 65535. The samples are at the corners of the cells |
| holes (`Terrain.holes`) | 8-bit greyscale PNG, `cells x cells` pixels (heights samples - 1 a side), 255 = hole, 0 = ground; a pixel of 128 or more counts as a hole when read. Pixel (i, j) is the cell between samples (i, j) and (i + 1, j + 1) |
| splat maps (`Terrain.splatMaps[m]`) | RGBA8 PNG, linear (NOT sRGB: do not gamma-convert), each its own size (default the terrain's cells, at most 1024; 16 to 4096). Channel c of map m weights `layers[4 * m + c]`; the 8 weights of a texel add up to 255 (the commands renormalise every stamp). Texel i is centred at local x = -size/2 + (i + 0.5) * size / texels. A texel whose alpha is 0 keeps its colour channels through a save and a load |

`terrain.paint` creates map 0 as all `layers[0]` (weight 255 in the red channel) and map 1 as all zeros on the first
paint of a layer 4 to 7. A map that already exists keeps its size.

**What a renderer or a tool of its own needs** (P5c): the planes are in `TerrainHeights` (`holes`, `holesVersion`,
`splat[m]` with `rgba` and `version`, `any_unsaved()`, `undo_depth()`); follow `holesVersion` and `splat[m].version` as
the collider follows `holesVersion` and the heights follow `dirty_since`. A tool that writes the holes mask calls
`mark_holes_dirty(cellRect)` (it bumps `holesVersion` and keeps the rectangle, read back by `holes_dirty_since`); a bare
`++holesVersion` is a change with no rectangle, which the renderer answers by making the whole holes texture again.
`save_terrain_files(world, entity)` and `save_all_terrain_files(world)` write the edited planes (each path goes through
`fs::resolve_for_write`: inside the project unless the caller passes `writeAnywhere`); `TerrainStep` and
`TerrainHeights::apply_step` are how an edit enters the history.

## Foliage

`Foliage` draws many copies of a few meshes (grass, flowers, rocks) read from a data file. It works on every backend,
with no compute shader (`renderer.supports` `foliage` is `true`). Its fields: `meshes` (an array of 1 to 16 primitive
names or asset paths; every instance stores the index of its mesh in this array), `instances` (the data file; empty =
none), `density` (0..1, the share drawn), `windStrength` (metres) and `windFrequency` (swings per second),
`lodDistance`, `impostorDistance`, `fadeStart` and `fadeEnd` (metres; `fadeEnd` above `fadeStart`) and `castShadows`. The Foliage entity's
own transform moves and rotates all the instances (their positions are local to it); the floating origin works, as for
any entity.

### The instances file

Little endian, versioned; `fa/scene/foliage.h` reads and writes it (`read_foliage`, `write_foliage`, `encode_foliage`,
`decode_foliage`), so a tool or a script of the engine never needs to know the layout:

| Bytes | Meaning |
|---|---|
| 0..3 | the magic `FAFO` |
| 4..5 | version, `u16` (1) |
| 6..7 | flags, `u16` (0; a bit this version does not know is refused) |
| 8..11 | instance count, `u32` (at most 2000000) |
| 12..15 | mesh count, `u32` (how many meshes the writer's `Foliage.meshes` had; every mesh index is below it) |
| 16.. | one 26-byte record per instance |

A record is `x, y, z, yaw, scale` as `f32` (metres in the local space of the Foliage entity; yaw in radians about the
instance's own up axis; scale uniform), the mesh index as `u16`, the up axis `nx, ny, nz` as three `i8` in 1/127 units
(a lean towards the ground's normal; `0,0,0` = upright) and one reserved byte (0). A file that is too short, has the
wrong size for its count, a NaN or infinity, a scale of 0 or less, or a mesh index past `Foliage.meshes` is invalid (so
is a version, flags or magic this engine does not know): the message names the file, the byte and what to change
("foliage file 'x' at byte 40: ...").

### Loading

The renderer reads and chunks the file on a worker thread: a big file never stalls a frame, the instances appear when
the job ends (a frame or two later for a small file, more for 2 million instances; `renderStats` `foliageInstances` is 0
until then) and a screenshot or capture taken before that does not contain them. The file is checked on disk every 30
frames (its modified time and size): saving it again, from `write_foliage` or a tool, shows the new instances without a
restart, and changing `meshes` or `instances` reloads too. A missing or invalid file draws nothing and is warned about
once (again only when its text changes); the file is not read again until it changes. So does a Foliage whose own fields
stopped being valid while the game runs (`meshes` not a list of 1 to 16 names, `fadeEnd` not above `fadeStart`, a
transform that is NaN or of scale 0): one warning in the log naming the field, and it draws again once it is fixed. A
file of 2 million instances takes about 170 MB while it is sorted into chunks (72 MB afterwards); that is why a file
holds at most 2 million.

### Drawing

The instances are grouped in chunks of 32 m with a bounding box. A frame draws, nearest chunk first:

- a chunk whose box is farther than `fadeEnd` is skipped; one outside the view frustum is skipped (the box is widened by
  the mesh radius and the wind sway), and so is one hidden by the CPU occlusion buffer when an occluder is present
  (`SceneSettings.occlusionMode` `Cpu`, docs/BIG_WORLDS_LOD.md; the depth pyramid of the `Gpu` mode does not test
  foliage: the chunks are made after its pass, so with it only the frustum culls them). With `castShadows`, a chunk up
  to 24 m outside the view still goes into the shadow passes, as a shadow only.
- between `fadeStart` and `fadeEnd` an instance fades out with a dithered fade in 8 steps (the dither of the LOD
  cross-fade, so no alpha blending and no sorting; the fade is not counted in `renderStats.lodCrossFades`).
- beyond `lodDistance` an instance uses the next LOD of its mesh: for `assets/models/grass.glb`, the file
  `assets/models/grass.lod1.glb` (the name the model LOD chain bake gives its first level; `grass.GLB` looks for
  `grass.lod1.glb`); when that file does not exist the mesh stays. There is no cross-fade between the two (the switch is
  one hard step). Instances of the same mesh and LOD are drawn as one instanced draw, like any other meshes.
  A tree from `tree.create` (docs/MODELING.md, "Trees") fits: put `assets/models/oak.glb` in `meshes` and its far level
  `oak.lod1.glb` is used beyond `lodDistance`. Foliage draws only that ONE lower level (`.lod2.glb` and the later ones of a
  chain, are not used by it).
- beyond `impostorDistance` (metres, 0 = off, the default; above `lodDistance`) an instance is drawn as the impostor card of
  its mesh, the atlas `model.bake_impostor` writes next to the model (docs/BIG_WORLDS_LOD.md, "Impostors"): for
  `assets/models/oak.glb` the file `assets/models/oak.impostor.json` (`.glb` and `.gltf` meshes only, in any case; a primitive
  name has none). A mesh whose atlas file does not exist keeps drawing as a mesh, silently; an atlas that cannot be read or
  does not validate warns once (`Foliage impostor ...`) and the mesh keeps drawing. The cards are the cards of a
  `MeshRenderer.impostor`: the same shader, atlas views blending, lighting and cut to the silhouette, the instances of one
  mesh as one instanced draw, `renderStats.impostors` counts them as it counts those of a `MeshRenderer` (and the far cards of a `Crowd`, which `crowdImpostors` counts too), and the instances drawn as cards are not in
  `foliageInstances`. The mesh crosses over to the card inside a band of 10% of the distance (at least 1 m) with the same
  dither as the fade (8 steps, nothing stored between frames: it depends on the distance only), and `fadeStart` and
  `fadeEnd` still fade the card out. `impostorDistance` is scaled by the graphics preset's `foliageDistance` like
  `lodDistance`. A card does NOT sway: it is the plant at rest (the wind of the mesh, CPU shear or the three GPU levels, is
  not applied), which is the usual cost of a far impostor; give a Foliage with strong wind a distance where the sway is
  small. Shadows follow `castShadows`, as for a `MeshRenderer.impostor`: with it on, the card casts a card-shaped shadow
  (the incoming card inside the band, never the outgoing mesh). Cards of a Foliage are not batched with the cards of a
  `MeshRenderer` of the same atlas (two draws).
- `density` keeps the instances whose fixed pseudo-random rank (from the instance index) is below it: the same instances
  stay when you raise or lower it, so nothing flickers.
- `windStrength` shears the instance sideways in proportion to its height: the base is fixed, the top moves by up to
  `windStrength` metres, with a phase that depends on the instance position, at `windFrequency` swings per second of the
  world time (so it pauses with the game and a replay sways the same). It is done on the CPU when the instance is handed
  to the draw, so it costs time per visible instance: it is meant for the near instances, and the fade removes the far
  ones.
- `sceneWind` (0..4, default 1) scales what the scene's wind (`SceneSettings.wind`, docs/OUTDOORS.md "Wind") adds to
  that sway: a lean along the wind of about 0.04 m per m/s (at most 3 m) with a flutter of a third on top, read at each
  instance's own place. 0 ignores the scene wind; with no scene wind nothing changes.
- `branchWind`, `leafWind` (0..4, default 1) and `windStiffness` (0..1, default 0) belong to the GPU wind of a mesh with the
  wind channel (a model with `COLOR_1` from the `tree` op, docs/OUTDOORS.md "Three levels of wind for plants"): the instances of such a
  mesh are NOT sheared on the CPU, the vertex stage moves the trunk, the branches and the leaves, and the chunk bounds grow by the reach of
  the three levels. `windStiffness` also scales down the CPU shear of a mesh without the channel. The graphics preset's
  `vegetationQuality` `off` stops all of it, `cheap` keeps the trunk level.
- `windMask` (a path, default none) multiplies the wind of each instance by the cell of a mask painted with `foliage.paint_wind`
  (above); `pushRadius`, `pushStrength` and `pushTag` make the plants step aside from an actor ("Wind zones and plants
  that step aside" below).
- `castShadows` puts the instances (with the wind and the fade) in the shadow maps; false (default) leaves them out.

With `render.gpuDriven` a field is drawn from records on the GPU, with these same rules and without a CPU cost per
instance; which fields stay on the CPU path, and the few differences, are in
[design/ARCHITECTURE_RENDERING_GPU_DRIVEN.md](design/ARCHITECTURE_RENDERING_GPU_DRIVEN.md), "The GPU-driven path" (repository
only, not in the binary). What follows is the CPU path's cost and limit:

At most 262144 instances, over every Foliage entity together, are handed to the draw in a frame per camera (a camera
with shadow passes counts its own). Whole chunks are taken, nearest first whichever entity they belong to, and the rest
counts as culled, with one warning in the log: lower `fadeEnd` or `density`, or split the field into several entities
with a shorter reach. Costs: an empty scene or one with no `Foliage` pays nothing; with a field of 100000 instances in
view, the cost is the CPU time of one draw item per visible instance plus the instanced draws.

`renderStats` has `foliageInstances` (instances drawn in the main view this frame) and `foliageInstancesCulled` (the
ones the frame skipped: chunk culling, beyond `fadeEnd`, the per-instance frustum test and the shadow-only ones).
Foliage instances are not added to `renderStats.meshes`; each (mesh, LOD) batch is one entry of `meshBatches`.

`ScatterRule` holds the recipe `foliage.scatter` fills the file from: `meshes` (up to 16 of `{mesh, weight}`), `density`
(per square metre), `minSpacing`, `slopeRange` (degrees), `heightRange` and `scaleRange`, `alignToNormal` (0..1),
`layerMask` (bit mask of the terrain layers it grows on, -1 = any), `seed` (the same rule and seed give the same
instances) and `terrain` (the entity with the `Terrain`; empty = this entity or its parent). `foliage.scatter` writes
into ONE `Foliage` entity: it sets its `meshes` to all the meshes of the rule and fills the instances file with their
indices.

### Foliage atlas

Each leaf or grass picture is a batch of its own: a species with three textures costs three draw calls per mesh and LOD
level before a single instance is counted. `foliage.pack_atlas {out?, maxSize?, padding?, dryRun?}` puts the pictures of
every Foliage entity of the scene into ONE atlas, `assets/atlases/<scene file name>_foliage.png` (or `out`), and reports
what that saves.

- What goes in: the base textures of the materials of `Foliage.meshes` (and of the `<name>.lod1.glb` of each) that have
  alpha `clip` or `blend`, or `leaf`, `leaves` or `grass` in the texture or material name. Each picture keeps `padding`
  pixels (default 8) of its own edge repeated around it, so mip levels (the first three at 8) and bilinear filtering never
  blend a neighbour. The pictures are packed in rows on the smallest square page (a power of two, up to `maxSize`, default
  2048) that holds them, and the file is cut to the used area, rounded up to a whole number of 4x4 blocks: `size` is that
  area, not a power of two. A picture goes in only when a model that the command edits uses it (see below): the pictures
  of a model that is only reported stay out, and so does the atlas itself, so a second run finds nothing left to pack.
- What is refused: a texture that tiles (a uv outside 0..1 in one of its meshes) cannot share a page. It is named in
  `rejected` with the models it repeats in; so is a picture that cannot be read.
- Models from a `*.model.json`: the command edits the document. The material's `texture` becomes the atlas and the new
  material field `textureRect` (`[x, y, w, h]` as fractions of the picture, from its top-left) says which part of it the
  material uses; `model.bake` maps the material's uvs into that rectangle, in the `.glb` and in its LOD files, and the
  command bakes it again. The document is written back whole with `dump(2)` (two-space indent), so a hand-formatted file
  is reformatted. A document that fails to bake is put back as it was. A model with a `texturing` section, a
  triplanar material, a texture set by a knob, or no document at all (an imported `.glb`) is NOT changed: it is listed in
  `models` as `report_only` with the reason, and counts the same draw calls after as before.
- Draw calls are counted from the meshes, not from a frame: the (mesh, LOD level, material) batches the foliage renderer
  makes over every Foliage entity (materials with the same texture and state are one batch). `drawCallsBefore`,
  `drawCallsAfter` and `saved` are the same on every machine. Materials that share the atlas and the rest of their state
  (colour, blend, double sidedness...) become one batch; a mesh that already had one texture saves nothing.
- `dryRun` reports the entries, the models that would change and the counts, and writes nothing.
- Result: `{atlas, size, entries: [{texture, rect}], rejected, models, drawCallsBefore, drawCallsAfter, saved, dryRun,
  written}` (`rect` in pixels).

### Foliage commands

They live in `fa_authoring` (the editor, the CLI and MCP have them; a shipped game does not) and write the instances
file with `write_foliage`, so the renderer reloads it by itself. The editor's brush (Panels > Foliage tool, "Editing
foliage in the editor" below) calls `foliage.paint`; a script, the Console and the AI use the same commands.

- `foliage.scatter {entity, rule?, dryRun?}` fills the Foliage `entity` from the `ScatterRule` of `rule` (default: the
  same entity), on the Terrain of `ScatterRule.terrain` (empty = the rule entity or its parent). The candidates are the
  points of a jittered grid: one per cell of `1 / sqrt(density)` metres, the grid anchored at the world origin and
  visited row by row, each point drawn from an integer hash (splitmix64) of `seed` and its cell. A candidate is
  rejected, in this order, when it is outside the terrain (`outside`) or in a hole (`hole`), its height is outside
  `heightRange` (`height`), its slope in degrees is outside `slopeRange` (`slope`), none of the layers of `layerMask`
  has a splat weight of 0.5 or more there (`layer`; -1 = any, no layers = layer 0), or another instance is closer than
  `minSpacing` (`spacing`). The mesh is chosen by weight, the scale from `scaleRange`, the yaw from the hash and the
  lean is `alignToNormal` of the way from straight up to the ground's normal. Positions are rounded to 1/4096 m (heights
  to 1/1024) before they are stored, so the file is the same byte for byte on every platform and on every run. The
  command sets `Foliage.meshes` to the meshes of the rule and `Foliage.instances` to the file: `<scene folder>/<scene
  name>.<entity id>.foliage` when it was empty (never an existing file: `_2`, `_3`...). `dryRun` only counts and changes
  nothing. Result: `{file, instances, bytes, candidates, placed, rejected: {outside, hole, height, slope, layer,
  spacing}, meshes: [{mesh, count}], rule, terrain, undo}`. It is refused, before anything is written, with
  `too_many_instances` when the result would hold more than 2,000,000 instances and with `too_many_candidates` when the
  area holds more than 16.7 million grid cells.
- `foliage.paint {entity, center | points, radius, mode?, density?, mesh?, seed?, rule?, continueStroke?}` adds (`mode`
  `add`, the default) instances inside the circle of `radius` metres around `center` (world `[x, z]`) with the same
  placement rules as the scatter (the ScatterRule of `rule` or of the entity itself; without one, the ScatterRule
  defaults and equal mesh weights) and the same hash grid, so the same arguments always add the same instances.
  `density` is per square metre (default the rule's), `mesh` limits the brush to one of `Foliage.meshes` (a wrong name
  is refused with the list), `seed` changes the draw. An added instance keeps at least `max(minSpacing, 0.5 /
  sqrt(density))` metres from every instance already in the file, so stroking the same place twice does not stack them.
  `mode` `remove` deletes the instances inside the circle (only those of `mesh` when given). `points` (up to 512 `[x,
  z]` stamps, `kMaxFoliagePaintPoints`) replaces `center`: ONE call, ONE file rewrite and ONE history step for a whole
  brush stroke, the same instances as one call per point in the same order (give `center` or `points`, not both;
  `/points` is the pointer of an error). Every `foliage.paint`, `scatter` and `clear` call reads and rewrites the WHOLE
  instances file (26 bytes an instance: 52 MB at 2,000,000), so a tool sends `points` in a few calls a second, never one
  call per stamp. Result: `{added, removed, instances, file, counts, undo}`; a stroke that changes nothing says why and
  writes nothing.
- `foliage.clear {entity, region?}` removes every instance (the file stays, empty), or only those inside `region`
  (`[minX, minZ, maxX, maxZ]` world metres, edges included). Result: `{removed, instances, file, undo}`.
- `foliage.undo {entity}` and `foliage.redo {entity}` step the history of that Foliage entity back and forward: they put
  the instances file, `Foliage.meshes` and `Foliage.instances` as they were before (or after) the newest edit, and
  delete the file when the undone edit had created it. Result: `{entity, undone | redone (the name of the command),
  file, instances, deleted, undoDepth, redoDepth}`. They are refused with `nothing_to_undo` / `nothing_to_redo`, and
  with `stale_history` when the file, `Foliage.meshes` or `Foliage.instances` was changed by anything but the foliage
  commands since the last step (the history is then cleared and nothing is written).
- History: `foliage.scatter`, `foliage.paint` and `foliage.clear` each push one step into an in-memory history kept per
  Foliage entity, like the terrain's. A step holds only what changed (the removed instances with their indices, and the
  added ones), so a brush stroke costs a few KB, not the whole file. The history keeps at most 64 steps and 128 MB; when
  a new step does not fit, the oldest are dropped and the result says `historyDropped` (how many) with a `historyNote`.
  All the histories together keep at most 512 MB: over it the whole history of the Foliage edited longest ago is cleared
  and the result lists it in `historiesEvicted` (with a `historiesEvictedNote`). The history of an entity that was
  destroyed is dropped at the next foliage command, and that command's result lists the entity in `historiesPruned`. A
  new edit clears the redo steps. Every result also has `historyId` (which history this is: a Foliage whose history was
  dropped and began again has a new one) and `historyLost` (how many steps that history has let go in all); the newest
  step is number `historyLost + undoDepth`, which is how the editor numbers its undo rows. Every editing result carries
  `undo`, the short call `{"command": "foliage.undo", "args": {"entity": <id>}}` (absent when the command changed
  nothing), plus `undoDepth` and `redoDepth`. `foliage.paint` with `continueStroke: true` adds its change to the newest
  step instead of making a new one (the result says `continued: true`), so a stroke sent in pieces is one undo. It is an
  error (`/continueStroke`) when the newest step is not a paint of this Foliage or an undo came after it: send the first
  piece without it.
- What survives: the history lives in the process only, so a restart starts with none. A scene save does not touch it. A
  scene reload closes it only when the file, `Foliage.meshes` or `Foliage.instances` differ from what the last step
  left, and so does any change of them made outside the foliage commands (a text edit, a script, a version-control
  restore): the next editing command says `historyReset`, and `foliage.undo` answers `stale_history`. `foliage.restore`
  (with the whole file as base64) no longer exists.

- `foliage.paint_wind {entity, center | points, radius, strength?, mode?, dryRun?}` (M111.2c) paints where the wind blows on a
  Foliage: a circle of `radius` metres (0.5..200) at `center` `[x, z]` in world metres (or a stroke of up to 512 `points`) into
  its wind mask, an 8-bit greyscale PNG with one pixel per 2 m of the entity's LOCAL x/z plane, centred on its origin (so the
  mask moves with the entity). 255 is the full wind, 0 still air. `mode` is `set` (the cells take `strength`, 0..1; the default),
  `add` (they gain it, up to 1) or `clear` (they go back to the full wind; no `strength`). A cell is painted when its centre is
  inside the circle. The file is `<instances without .foliage>.windmask.png` next to the instances file unless
  `Foliage.windMask` already names one, and the command sets that field. The picture grows about the origin to hold the brush
  (at most 1024 x 1024 pixels, 1024 m each way) and ground outside it has the full wind. The same calls write the same bytes;
  `dryRun` reports `cellsChanged` and the size and writes nothing. There is no undo (the file is a plain PNG). The renderer reads
  the mask once when the instances load and again when the file changes (a look every 30 frames), turns it into one byte per
  instance, and multiplies that instance's sway by it: the CPU shear of a mesh without the wind channel, and the strength, scene
  wind and leaves of a mesh with it (the packed frequency keeps its bits). Errors: an entity with no `Foliage` or no instances
  file, a radius or strength outside the range, a `mode` that is not `set`, `add` or `clear` (with the closest names), `center`
  and `points` together, a brush beyond the reach of a mask.

### Wind zones and plants that step aside

Two more things act on the plants of a `Foliage`, on top of the wind above (M111.2c).

- **Wind mask.** `foliage.paint_wind` paints a low resolution picture (one 8-bit pixel per 2 m of the entity's local plane,
  `Foliage.windMask`, "Foliage commands" above) where 255 is the full wind and 0 still air. The renderer reads
  it on the CPU once per load (and when the file changes), keeps one byte per instance and multiplies that instance's wind by it:
  the shear of a mesh without the wind channel, and the trunk, scene wind and leaves of one with it (the branches follow the trunk).
  A zone with 0 holds its plants still, a zone with 255 is the same as having no mask. No cost per frame beyond one byte per
  instance in the packed matrix; `vegetationQuality` `off` stops the wind (and so the mask matters not).
- **Plants that step aside.** `Foliage.pushRadius` (metres, 0..20, 0 = off), `pushStrength` (0..2, default 0.5: the top moves
  that many plant heights away at the actor) and `pushTag`. The actors are the entities with that tag, or with a
  `CharacterController3D` when the tag is empty; the 8 nearest to the camera push. The lean is a function of the horizontal
  distance between each instance and each actor in that frame alone (smooth, 0 at the radius, eased at the actor's own place, with
  no state, so the same positions give the same picture and a replay or rewind shows no trace), added to the matrix of the instance
  as a shear whatever mesh it is, so the shadow and the culling follow it. Cost: one distance test per drawn instance per actor
  (at most 8) on the CPU, none when the Foliage has no actor; the GPU, the shaders and the batches are unchanged. The plants spring
  back as soon as the actor leaves (there is no memory of the step). `vegetationQuality` `off` holds every plant still, the push
  included.

### Cards cut to the picture: `foliage.cut_cards`

A grass tuft, a leaf or a fern is a card: a quad with a texture whose alpha leaves most of the corners transparent. The GPU
still shades every pixel of the quad (the alpha test comes after), and a thousand overlapping cards make overdraw the cost of
a forest. `foliage.cut_cards {path, budget?, alpha?, strips?, dryRun?}` replaces each such quad of a `.glb` by a polygon that
follows the picture, so those pixels are never drawn.

```
factoria call foliage.cut_cards '{"path":"assets/models/fern.glb","budget":12,"dryRun":true}'
```

- **What is a card.** Two triangles that share an edge and make a flat quad, whose material has a base colour texture, draws its alpha
  (`alphaMode` clip or blend) and whose uvs are an axis-aligned rectangle inside 0..1 (a part of an atlas is fine). Cards are
  found by the edge they share, so cards that only meet at a point (the tuft of cards around one pivot) are still cards.
  Every other triangle and every card that does not fit is copied as it is and listed in `skipped` with the reason (an opaque material, a
  bent card, uvs that tile, a card with no visible texel).
- **What the polygon covers.** Every texel with alpha >= `alpha` (0..1; left out: the material's `alphaCutoff` for a clip
  material, 0.05 for a blend one), the whole texel square: no visible texel is cut (a pixel the sampler blends from a texel outside the polygon is not a texel of its own), whatever `budget` is (4..256 vertices; 4 is
  the quad). The outline of the visible texels is traced (marching squares, holes filled), simplified to the budget with steps
  that only add area, and triangulated. Separate islands each get a share of the budget; when there are more islands than the
  budget has room for (4 vertices each) one polygon holds them all. The new vertices take their position, normal, uv and colour from the quad;
  the uv is the position of the vertex on the card.
- **`strips: true`** is for a tall plant (a reed, a blade, a fern frond): the card is cut into 2 to 8 bands of rows, about one per
  card width of height and never fewer than 2 (a card wider than tall gets 2 as well; fewer only when `budget` has no room for
  more), and each band gets its own polygon, so a plant that bends or leans is followed instead of boxed.
- **The report.** Per card and in total: the card's rectangle in texels, the polygon's area and `savedTexels` (the difference), plus the triangles
  before and after. Pixels on screen are those texels scaled by the card's size and distance; the overdraw view
  ([RENDERING_PASSES.md](rendering/RENDERING_PASSES.md), "Overdraw, cost and texel density") shows the count change: it counts
  the fragments of the cut mesh, not those of the quad.
- **What it writes.** The same `.glb`, in place (like `model.import_clean`: a rigged or animated file loses its skin, its morph targets and its node hierarchy (the
  mesh is written as one node), so cut a static model; an `.glb` with images embedded in the file is refused). `dryRun` writes nothing.
- **A model document.** `foliage.cut_cards` on a `*.model.json` writes nothing and answers `cut: {budget, alpha}`: the name of
  the field the leaf cards of the `tree` op take (`leaves.cut`) so the bake cuts them with the same kernel
  (`cut_card` in `fa/scene/card_cut.h`, GPU-free and deterministic). That op comes later; until then cut the baked `.glb`.

The cut costs vertices for pixels: a 12-vertex polygon is 10 triangles against 2. It pays when the transparent part of the card
is big (a leaf, a frond, a tuft of grass); a card that is mostly opaque gains nothing and `savedTexels` says so.
