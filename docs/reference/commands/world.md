[Back to the index](../README.md)

# Commands: world

## `foliage.clear` (modifies state)

Since 0.35.0.

Remove every instance of a Foliage, or those in a rectangle.

Capabilities: read, state, writeProject

Empties the Foliage's instances file (the file stays, with 0 instances), or removes only the instances inside `region` ([minX, minZ, maxX, maxZ] in world metres, edges included). Result: {removed, instances, file, undo, undoDepth, redoDepth, historyId, historyLost, historiesPruned?}. Example: foliage.clear {"entity":"grass","region":[0,0,50,50]}

A Foliage with no file, or a file with nothing in the region, changes nothing (no undo step). One undo step (foliage.undo).

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Entity id of the Foliage. |
| `region` | array | no | [minX, minZ, maxX, maxZ] in world metres; omit for all. |

## `foliage.cut_cards` (modifies state)

Since 0.67.0.

Replace the quads of the foliage cards of a .glb by a mesh cut to the picture's alpha.

Capabilities: read, state, writeProject

Rewrites the quads of the foliage cards of the .glb `path` as polygons of at most `budget` vertices (4..256) that cover every texel with alpha >= `alpha` (0..1), so no visible texel is lost. `strips` cuts a tall plant in bands; `dryRun` only reports; a *.model.json is not changed (it answers `cut: {budget, alpha}`). Reports the texels saved per card and in total. Example: foliage.cut_cards {"path":"assets/models/fern.glb","budget":12}. Docs: docs/BIG_WORLDS_TERRAIN.md, "Cards cut to the picture".

A card is two triangles that share an edge and make a flat quad, whose material has a base color texture, draws its alpha (alphaMode clip or blend) and whose uvs are an axis-aligned rectangle inside 0..1. `alpha` omitted: the material's alphaCutoff for clip, 0.05 for blend. The polygon has uvs = positions; the new vertices take position, normal and color from the quad. `strips` makes 2 to 8 bands (about one per card width of height, never fewer than 2, fewer when the budget has no room), each with its own polygon and a share of the budget. Other triangles, other materials and cards that do not fit (bent, rotated uvs, tiled, no visible texel) are copied as they are and listed in `skipped` with the reason. The file is rewritten in place (like model.import_clean: skins, animations, morph targets and the node hierarchy are not kept, so cut a static model); a .glb with embedded images is refused. savedTexels = the card's rectangle in texels minus the polygon's area. Result: {path, kind, dryRun, written, cardsCut, cards: [{submesh, material, texture, texels, alphaMin, strips, polygons, vertices, triangles, quadTexels, polygonTexels, savedTexels}], quadTexels, polygonTexels, savedTexels, trianglesBefore, trianglesAfter, skipped, warnings}. There is no backup: keep the source in version control. A card with no visible texel and a texture the project cannot read are left as they are.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | A .glb with foliage cards (rewritten in place), or a *.model.json (not changed). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `budget` | integer | no | Most vertices of one card (4 = the quad). Default 16. |
| `alpha` | number | no | A texel with alpha >= this is visible and stays inside the polygon. Omitted: the material's alphaCutoff (clip) or 0.05 (blend). |
| `strips` | boolean | no | Cut a tall card in 2 to 8 bands (about one per card width of height), each with its own polygon. Default false. |
| `dryRun` | boolean | no | Only report the cards and the texels saved: nothing is written. Default false. |

## `foliage.pack_atlas` (modifies state)

Since 0.67.0.

Pack the leaf and grass textures of the scene's Foliage species into one atlas and report the draw calls saved.

Capabilities: read, state, writeProject

Reads every Foliage entity of the scene (its `meshes` and their LOD 1 files, materials and base textures) and packs the textures with alpha clip or blend, or `leaf`/`grass` in the name, into ONE picture, `assets/atlases/<scene>_foliage.png`, with `padding` pixels of edge repeated around each against mip bleeding. A texture that repeats is refused and named in `rejected`. A model baked from a `*.model.json` is edited (material `texture` and `textureRect`) and baked again; an imported .glb is only reported. Draw calls are counted from the meshes (mesh, LOD level, material batches), not from a frame. `dryRun` writes nothing. Result: {atlas, size, entries: [{texture, rect}], rejected, models, drawCallsBefore, drawCallsAfter, saved, dryRun, written, note?}. Details: docs/BIG_WORLDS_TERRAIN.md, "Foliage atlas". Example: foliage.pack_atlas {"dryRun":true}

A model with a document: its `materials.<name>.texture` becomes the atlas and `textureRect` ([x, y, w, h] as fractions of the picture) the part it uses; model.bake maps the uvs into it, in the .glb and its LOD files. Writes the atlas PNG, the model documents (`materials.<name>.texture` and `textureRect`) and, through model.bake, their .glb and LOD files. A document whose bake fails is put back as it was and the command stops with the error (documents done before it stay done). A model with its own `texturing` section, a triplanar material, a texture given by a knob, or a .glb with no document is not changed. Edits no scene field: Foliage.meshes keep their paths, the renderer reloads the changed files. Run `dryRun` first.

| Argument | Type | Required | Description |
|---|---|---|---|
| `out` | string | no | Project-relative .png to write. Default assets/atlases/<scene file name>_foliage.png. Replaced if it exists. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `maxSize` | integer | no | Largest side of the atlas page in pixels (2048 is what every phone samples, 4096 what desktops do). Pictures that do not fit are an error. Default 2048. |
| `padding` | integer | no | Pixels of each picture's own edge repeated around it, against mipmap bleeding. 8 keeps the first three mip levels clean. Default 8. |
| `dryRun` | boolean | no | Only report the entries, the models that would change and the draw calls: no atlas, document or model is written. Default false. |

## `foliage.paint` (modifies state)

Since 0.35.0.

Add or remove foliage instances by hand in a circle on the ground.

Capabilities: read, state, writeProject

Adds instances (mode "add") within `radius` metres of `center` (world [x, z]) or of every one of `points` (a stroke of up to 512 stamps in ONE call and one rewrite of the file; the stamps are placed in order, each one against everything placed before it) with the placement rules of the ScatterRule (`rule` or the Foliage entity's own; without one: the ScatterRule defaults, equal mesh weights) and a spacing against the instances already there; `density` per m2 (default: the rule's), `mesh` limits the brush to one of Foliage.meshes, `seed` changes the draw. Mode "remove" deletes the instances in the circle (of `mesh` when given); it needs no Terrain and no rule. Deterministic. `continueStroke` adds the call to the newest undo step (a brush that stamps while the mouse is down is ONE undo step). Result: {added, removed, instances, file, undo, undoDepth, redoDepth, historyId, historyLost, continued?, historyDropped?, historyReset?, historiesEvicted?, historiesPruned?}. Each call rewrites the whole instances file (a file of 2,000,000 instances is 52 MB): send a stroke as `points` in pieces a few times a second, not one call per stamp. Example: foliage.paint {"entity":"grass","center":[10,20],"radius":5}

A stroke never puts two instances closer than half the average gap of `density` (or minSpacing when larger), so painting the same spot twice does not stack them. Instances of an added stroke are appended after the existing ones. An empty result changes nothing (no undo step) and says why in `counts.rejected`. The file is created next to the scene when Foliage.instances is empty. One undo step per call (foliage.undo); a continued stroke joins the newest step.

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Entity id of the Foliage. |
| `rule` | string | no | Entity id with the ScatterRule whose placement rules apply (default: the Foliage entity, if it has one). |
| `mode` | string ["add","remove"] | no | Add instances or remove them. Default "add". |
| `center` | array | no | World metres [x, z]. Give center or points, not both. |
| `points` | array | no | Several stamps as world metres [[x, z], ...], at most 512: a brush stroke in one call (one file rewrite and one history step). Give center or points, not both. |
| `radius` | number | yes | Brush radius in metres (the same for every point). |
| `density` | number | no | Instances per square metre when adding (default: the rule's density, 0.1 without a rule). |
| `mesh` | string | no | Limit the brush to this mesh of Foliage.meshes. |
| `seed` | integer | no | Seed of the draw (default: the rule's seed). The same arguments always give the same instances. |
| `continueStroke` | boolean | no | Add this call to the Foliage's newest undo step instead of making a new one: a stroke sent in pieces is still ONE undo step. The newest step must be a foliage.paint and nothing may have been undone since; otherwise an error (foliage.scatter and foliage.clear refuse it). The first piece is sent without it. Default false. |

## `foliage.paint_wind` (modifies state)

Since 0.67.0.

Paint where the wind blows on a Foliage: a low resolution mask the plants' sway is multiplied by.

Capabilities: read, state, writeProject

Paints a circle (`center` [x, z] in world metres, or `points` for a stroke) of `radius` metres into the wind mask of the Foliage `entity`, a greyscale PNG with one pixel per 2 m of the entity's local x/z plane (Foliage.windMask; written next to the instances file when empty). mode `set` gives the cells `strength` (0 = still air, 1 = the full wind), `add` adds it (up to 1), `clear` puts them back to the full wind. The renderer multiplies the wind of each instance (windStrength, sceneWind, the branches and the leaves) by the cell it stands in. `dryRun` only reports. Example: foliage.paint_wind {"entity":"forest","center":[10,20],"radius":8,"strength":0}. Docs: docs/BIG_WORLDS_TERRAIN.md, "Foliage commands".

A cell is painted when its centre is inside the circle. The picture grows about the entity's origin to hold the brush (each side at most 1024 pixels, 2048 m); ground outside it has the full wind, so a new picture starts at 1 everywhere. There is no undo: the file is a plain PNG, keep it in version control. Same calls, same bytes. Result: {entity, file, mode, dryRun, cellMetres, width, height, cellsChanged, written, bytes}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id or name of the entity with the Foliage component. |
| `center` | array | no | World metres [x, z]. Give center or points, not both. |
| `points` | array | no | Several stamps as world metres [[x, z], ...], at most 512. |
| `radius` | number | yes | Brush radius in metres. |
| `strength` | number | no | The wind the cells get (set) or gain (add): 0 = still air, 1 = the full wind. Not needed for clear. |
| `mode` | string ["set","add","clear"] | no | set, add or clear. Default "set". |
| `dryRun` | boolean | no | Only report the cells that would change: nothing is written. Default false. |

## `foliage.redo` (modifies state)

Since 0.35.0.

Redo the foliage edit the last foliage.undo took back.

Capabilities: read, state, writeProject

Applies the undone edit again. The history is in memory (the last 64 edits or 128 MB per Foliage, since the engine started): a scene reload, a restart, or a change of the file or of the Foliage fields by anything but the foliage commands clears it (error stale_history, nothing changes). A new edit clears the redo list. A scene save does not touch the history. Result: {undone|redone, file, instances, deleted, undoDepth, redoDepth, historyId, historyLost, historiesPruned?}. Example: foliage.redo {"entity":"grass"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Entity id of the Foliage. |

## `foliage.scatter` (modifies state)

Since 0.35.0.

Fill a Foliage's instances by a ScatterRule over a terrain, deterministically.

Capabilities: read, state, writeProject

Reads the ScatterRule of `rule` (an entity id; default: the Foliage entity itself), places instances on its Terrain (one jittered candidate per 1/sqrt(density) m cell, hashed from `seed`) and keeps those that pass slopeRange, heightRange, layerMask (a layer counts at weight >= 0.5), holes and minSpacing. Picks mesh by weight, scale in scaleRange, yaw at random, lean by alignToNormal, then writes the instances file (a new one next to the scene when Foliage.instances is empty) and sets Foliage.meshes to the rule's meshes. The same rule, seed and terrain give the same file byte for byte. `dryRun` only counts. Result: {file, instances, bytes, candidates, placed, rejected: {outside, hole, height, slope, layer, spacing}, meshes, undo, undoDepth, redoDepth, historyId, historyLost, historiesPruned?}. Example: foliage.scatter {"entity":"grass"}

More than 2,000,000 instances (the most one file holds) or more than 16.7 million grid cells is refused before anything changes, with the knobs to turn. The edit is one step of the Foliage's undo history (foliage.undo, foliage.redo; in memory, the last 64 steps): `undo` is {command: "foliage.undo", args: {entity}}. A scatter over a filled file costs a history step about the size of both files.

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Entity id of the Foliage. |
| `rule` | string | no | Entity id with the ScatterRule (default: the Foliage entity). |
| `dryRun` | boolean | no | Only count the instances: nothing is written or changed. Default false. |

## `foliage.undo` (modifies state)

Since 0.35.0.

Undo the last foliage.scatter, foliage.paint or foliage.clear of a Foliage.

Capabilities: read, state, writeProject

Puts the instances file, Foliage.meshes and Foliage.instances back as they were before the newest edit of this Foliage (one command's worth; a continued paint stroke is one). The history is in memory (the last 64 edits or 128 MB per Foliage, since the engine started): a scene reload, a restart, or a change of the file or of the Foliage fields by anything but the foliage commands clears it (error stale_history, nothing changes). A new edit clears the redo list. A scene save does not touch the history. Result: {undone|redone, file, instances, deleted, undoDepth, redoDepth, historyId, historyLost, historiesPruned?}. Example: foliage.undo {"entity":"grass"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Entity id of the Foliage. |

## `terrain.apply_spline` (modifies state)

Since 0.65.0.

Flatten a Terrain under a Spline (a road) or carve a bed into it (a river), with a falloff; optionally paint a layer and clear foliage.

Capabilities: read, state, writeProject

Shapes the heights of a Terrain along the curve of an entity's Spline, non-destructively. Every terrain sample whose distance on the ground to the curve is at most half the width there gets the curve's height (`mode` flatten) or `depth` metres below it (`carve`: never raises the ground); over the next `falloff` metres the height blends back to the original ground (`falloffShape` linear or smooth); farther away nothing changes, bit for bit. The width is the width of the spline's points (Spline.width, points[i].width) unless `width` overrides it. `paintLayer` (0..7) also paints that layer of the splat maps over the band and its falloff (`paintStrength`; the maps are created like terrain.paint does). `clearFoliage` removes the instances of the foliage files (every Foliage entity with an instances file, or the ids of `foliage`) that stand inside the flat band; terrain.remove_spline, or applying again, puts them back. Details: docs.read BIG_WORLDS_TERRAIN, "Terrain under a spline".

The terrain keeps the original samples under every modifier in memory, so editing the Spline (scene.set_component, the editor's gizmos), moving it or moving the terrain re-applies the modifier on the next frame (also while the editor is paused), terrain.remove_spline restores the ground bit for bit, and several splines compose in order of `priority` (ascending), then by entity id, whatever order they were applied in. Only the samples a modifier wrote (its band and falloff) are ever put back: a terrain.sculpt or terrain.paint stroke made elsewhere, even inside the curve's bounding box, stays, while one inside a band is replaced the next time the modifier applies. Applying the same spline again replaces its modifier. The terrain's transform is honoured. The colliders and the renderer follow. The modifiers are session memory, not saved in the scene: a saved terrain holds the shaped samples, and terrain.undo does not know them (remove the modifier instead); a sculpt under a modifier is replaced when the modifier re-applies. `dryRun` counts and writes nothing. A curve (minus depth) outside Terrain.heightOffset .. + heightScale is cut at the end of the range: `clamped` counts those samples and `warnings` says so. Result: {terrain, spline, mode, changedSamples, paintedTexels, clamped, warnings?, foliageRemoved, foliageRestored, rect (sample indices), bounds ([minX, minZ, maxX, maxZ] world), modifiers, created?, saved?, unsaved, dryRun, undo}. Example: terrain.apply_spline {"spline":"road","mode":"flatten","width":8,"falloff":10,"paintLayer":1,"clearFoliage":true}

| Argument | Type | Required | Description |
|---|---|---|---|
| `spline` | string | yes | Entity id of the Spline (the road or river centreline). |
| `terrain` | string | no | Entity id of the Terrain (default: the only Terrain of the scene). |
| `mode` | string ["flatten","carve"] | no | flatten: the band follows the curve's height (a road). carve: the band is `depth` metres below the curve and never raises the ground (a river bed). Default "flatten". |
| `width` | number | no | Metres of the flat band. Default (0 or left out): the width of the spline's points. |
| `falloff` | number | no | Metres of blend back to the original ground on each side of the band. Default 6. |
| `falloffShape` | string ["linear","smooth"] | no | The curve of the blend: linear, or smooth (flat at both ends). Default "smooth". |
| `depth` | number | no | carve: metres below the curve's height. Default 1.5. |
| `paintLayer` | integer | no | Paint this Terrain layer over the band and its falloff (map = layer / 4, channel = layer % 4). Left out: no paint. |
| `paintStrength` | number | no | How much of the layer a texel on the curve gets (1 = all). Default 1. |
| `clearFoliage` | boolean | no | Remove the foliage instances inside the flat band (kept in memory; terrain.remove_spline brings them back). Default false. |
| `foliage` | array | no | With clearFoliage: the ids of the Foliage entities to clear (default: every Foliage with an instances file). |
| `priority` | integer | no | The modifiers of a terrain apply in ascending priority, then in entity order: the last one wins where bands meet. Default 0. |
| `dryRun` | boolean | no | Count the samples, texels and instances it would change and write nothing. Default false. |
| `save` | boolean | no | Also write the changed terrain files now (atomic). Default false. |

## `terrain.create` (modifies state)

Since 0.35.0.

Create a Terrain entity with a new flat 16-bit heightmap file, or one that imports a heightmap.

Capabilities: read, state, writeProject

Writes a flat 16-bit greyscale PNG heightmap of `resolution` x `resolution` samples (2^k + 1: 33 ... 4097; the default 513) to `path` (default assets/terrain/<name>.height.png; an existing file is never overwritten) and creates an entity with a Terrain component that uses it, `size` metres wide, centred on the entity at `position`. The flat surface is at `baseHeight` (default 0) and sits half way up the `heightScale` range, so terrain.sculpt can lower it as well as raise it. With `heightmap` the entity uses that existing 16-bit PNG or .r16 file instead and writes nothing. The Terrain has no layers: add them with scene.set_component (each needs an albedo texture). Result: {entity, heightmap, samples, size}. Example: terrain.create {"name":"ground","size":[1024,1024],"resolution":513}

| Argument | Type | Required | Description |
|---|---|---|---|
| `name` | string | no | Entity id and name of the terrain (default: terrain, made unique). |
| `size` | array | no | Metres [x, z] the terrain covers (default [512, 512]). |
| `resolution` | integer | no | Samples per side of a new heightmap: 2^k + 1 (33, 65, 129, 257, 513, 1025, 2049, 4097; default 513). Not with heightmap. |
| `heightmap` | string | no | Use this existing 16-bit greyscale PNG or .r16 file (project path) instead of a flat one; nothing is written. |
| `path` | string | no | Project path of the heightmap to write (.png or .r16). Default assets/terrain/<name>.height.png. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `heightScale` | number | no | Metres of height of a white sample (the height range). Default 100. |
| `baseHeight` | number | no | New flat terrain: the height of its surface in metres. Imported: Terrain.heightOffset. Default 0. |
| `position` | array | no | World position [x, y, z] of the terrain's centre (default [0, 0, 0]). |
| `parent` | string | no | Parent entity id. |

## `terrain.from_map` (modifies state)

Since 0.68.0.

Build a whole 3D world from a painted map: heights with detail, biome paint, rivers, lakes and scatter rules.

Capabilities: read, state, writeProject

Reads a painted elevation PNG (a `*.worldmap.json` `map`, or `elevation` directly, plus optional `rainfall` and `biomes`) and fills the Terrain of `entity` (made when no entity has that id): the painting is refined to `resolution` samples (noise and erosion add the detail a painting cannot hold; the painted mountains stay), the document's sculpt layer is added, the rain is dried behind the mountains, every cell gets a biome and the biome's `layer` is painted into the splat maps. Rivers become Spline + Water entities that carve their bed (water.add_river) and lakes become Water planes over the basins (water.add_lake). The biomes' scatter rules become ScatterRule entities; `scatter` also runs foliage.scatter. The terrain edit is ONE undo step (terrain.undo); `undo` lists every command line to run, in order. `dryRun` computes and reports without writing. Example: terrain.from_map {"entity":"world","map":"assets/maps/island.worldmap.json","resolution":513}

Result: {entity, samples, size, heightScale, seaLevel, minHeight, maxHeight, biomes {name: samples}, layersPainted, paintedTexels, rivers, riversLeftOut, lakes, lakesLeftOut, scatterRules, instances?, replaced, createdEntity, dryRun, heightmap, changedSamples, saved?, unsaved, undoDepth, undo, warnings}. Give `map` or `elevation`, not both. With `map` the document supplies the seed, size, heightScale, seaLevel, latitudes, wind, the biomes file and the sculpt layer; `rainfall`, `biomes` and `seed` given here replace the document's. ORIENTATION: row 0 of the picture (its top, north) is the -Z edge of the terrain and its left column the -X edge; the terrain is centred on its entity. The command sets Terrain.size to [size, size], Terrain.heightScale to the document's heightScale (higher when the detail rises above it, rounded up to whole metres) and Terrain.heightOffset to 0 (heights are stored from 0 up; the sculpt layer and the detail cannot dig below 0). `resolution` is samples per side (2^k + 1, 33..4097; default 4 times the picture's longer side between 129 and 1025); a terrain that has a heightmap keeps its size. Rivers: every river the map holds, the largest flow first, at most 64 splines modifiers on the terrain (`riversLeftOut` counts the rest); each is a Spline entity `<entity>_map_river_<n>` with its Water `<entity>_map_river_<n>_water`; the curve is the lowest ground so far (water only runs downhill) and widens from the source to the mouth. Lakes: `<entity>_map_lake_<n>`, the largest basins first (at most 64), a rectangle over the basin's bounding box at its level (on a rotated terrain, the axis-aligned world box of the box's four corners). Scatter rules: `<entity>_map_scatter_<biomeIndex>_<biomeName>_<k>` (a Foliage with the biome's ScatterRule, limited to the biome's layer and this terrain). RUNNING IT AGAIN replaces: every entity of those names is removed first and every river's carve is taken back, so rivers never stack; rename an entity of yours if its id starts with one of those prefixes. A foliage file a former `scatter` wrote stays on disk. Rivers and lakes are skipped with `rivers`/`lakes` false. The undo lines remove what this run made and put the terrain back; the entities an earlier run made are not brought back (run the command again with the old inputs). Splat maps are painted at their size (or 1024 texels, at most the heightmap's cells) with a border one cell wide; a biome with no `layer` keeps the weights the texel has. The ocean is yours: `seaLevel` in the result is the height in metres for water.add_ocean. With no Terrain.layers the paint is stored but nothing shows it (`warnings`). `save` writes the terrain files.

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id of the terrain entity (it has a Terrain component). An id that no entity has makes a new terrain. |
| `map` | string | no | Project path of a *.worldmap.json: the elevation, rainfall, biomes, seed, size, latitude, wind and sculpt layer come from it. Give this or `elevation`. Path the command reads. |
| `elevation` | string | no | Project path of the painted elevation PNG (gray, 8 or 16 bit; white = highest). Give this or `map`. Path the command reads. |
| `rainfall` | string | no | Project path of the painted rainfall PNG (white = wettest). Replaces the map's. Without any, moisture is uniform 0.5. Path the command reads. |
| `biomes` | string | no | Project path of a *.biomes.json. Replaces the map's. Without any, the built-in default set is used. Path the command reads. |
| `seed` | integer | no | World seed (replaces the map's): the same seed and pictures give the same world. |
| `resolution` | integer | no | Samples per side of the heightmap: 2^k + 1 (33 ... 4097). Default: 4 times the picture's longer side, 129 to 1025. A terrain that has a heightmap keeps its size. |
| `rivers` | boolean | no | Make the rivers (a Spline + Water each, carved into the ground). Default true. |
| `lakes` | boolean | no | Make the lakes (a Water plane over each basin). Default true. |
| `scatter` | boolean | no | Also run foliage.scatter on the ScatterRule entities of the biomes (the rules are made either way). Default false. |
| `save` | boolean | no | Also write the changed terrain files now (atomic). Default false. |
| `dryRun` | boolean | no | Report what would be made (counts, biomes, rivers, lakes) and change nothing. |

## `terrain.generate` (modifies state)

Since 0.35.0.

Fill a Terrain's heightmap with seeded procedural noise and optional erosion (one undo step).

Capabilities: read, state, writeProject

Replaces the heights with fractal Perlin noise (`seed`, `frequency` features per metre, `octaves`, `fractal`) stretched to the height range (`amplitude` is the share of Terrain.heightScale it uses), then `erosion` droplets of hydraulic erosion and `thermal` passes of thermal erosion, all deterministic: the same arguments always give the same heights, on any machine and thread count. A terrain with no heightmap gets a new grid of `resolution` samples and the path assets/terrain/<name>.height.png. The noise follows the X axis: a terrain that is not square is stretched in z. All checks (and the work caps) run before anything changes; the replacement is ONE undo step. Result: {heightmap, samples, changedSamples, minHeight, maxHeight (metres, before Transform.scale), erosion, undoDepth}. Example: terrain.generate {"entity":"ground","seed":7,"octaves":5,"erosion":50000}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Entity id of the Terrain. |
| `seed` | integer | no | The same seed gives the same terrain. Default 1. |
| `frequency` | number | no | Noise features per metre of the first octave. Default 0.004. |
| `octaves` | integer | no | Layers of noise. Default 5. |
| `fractal` | string ["fbm","ridged","billow"] | no | How the octaves combine: rolling hills, sharp ridges or puffy mounds. Default "fbm". |
| `amplitude` | number | no | Share of the height range (Terrain.heightScale) the terrain uses. Default 1. |
| `erosion` | integer | no | Droplets of hydraulic erosion (0 = none; 50000 is a good start for 513 samples). At most 8.9 million with the default droplet life. Default 0. |
| `thermal` | integer | no | Passes of thermal erosion (slopes steeper than 35 degrees slide); 0 = none. Default 0. |
| `resolution` | integer | no | Only for a terrain without a heightmap: samples per side (2^k + 1, default 513). |
| `save` | boolean | no | Also write the changed files now (the heightmap PNG, holes PNG, splat map PNGs; atomic). Without it they are written by terrain.save and by every scene save. Default false. |

## `terrain.holes` (modifies state)

Since 0.35.0.

Cut or fill holes (caves, tunnels) in a Terrain with a circle brush (live, one undo step).

Capabilities: read, state, writeProject

Sets the cells of the terrain's holes mask whose centre is within `radius` world metres of `center` (or of the `points` of a stroke): mode "cut" makes them holes, "fill" closes them. A hole is neither drawn nor collided: the physics collider follows the edit at once. The mask has one byte per CELL (cells x cells, 1 = hole) and is saved as an 8-bit greyscale PNG (255 = hole) at assets/terrain/<name>.holes.png, which the first cut sets in Terrain.holes. A brush smaller than a cell can miss every cell centre. Live and ONE undo step; written by `save` true, terrain.save or a scene save. Result: {changedTexels, rect, bounds, continued?, undoDepth}. `continueStroke` adds the call to the newest undo step (a stroke sent in pieces is one step). Example: terrain.holes {"entity":"ground","center":[0,0],"radius":3}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Entity id of the Terrain. |
| `mode` | string ["cut","fill"] | no | Make a hole or close one. Default "cut". |
| `center` | array | no | World metres [x, z] of one stamp. Give center or points, not both. |
| `points` | array | no | A stroke: up to 4096 stamps [[x, z], ...] applied in order, each seeing the result of the one before. One undo step. |
| `radius` | number | yes | Brush radius in world metres (at most 1024 samples of the edited image). |
| `continueStroke` | boolean | no | Add this call to the terrain's newest undo step instead of making a new one: a stroke sent in pieces (a brush that applies live while the mouse is down) is still ONE undo step. The newest step must be an edit of the same command and nothing may have been undone since; otherwise an error. The first piece is sent without it. Default false. |
| `save` | boolean | no | Also write the changed files now (the heightmap PNG, holes PNG, splat map PNGs; atomic). Without it they are written by terrain.save and by every scene save. Default false. |

## `terrain.paint` (modifies state)

Since 0.35.0.

Paint a material layer of a Terrain with a brush (splat maps, live, one undo step).

Capabilities: read, state, writeProject

Raises the weight of `layer` (0 ... 7, an index into Terrain.layers) within `radius` world metres of `center` (or along `points`) by `strength` with a smooth falloff and lowers the others in proportion, so the 8 weights of every texel always add up to 255 (renormalised). Layer L is channel L % 4 (r, g, b, a) of splat map L / 4. The maps are created on the first paint (assets/terrain/<name>.splat0.png and .splat1.png, RGBA8 linear, `splatResolution` texels per side, default the terrain's cells up to 1024) and Terrain.splatMaps is set; map 0 starts as all layer 0. Live and ONE undo step; written by `save` true, terrain.save or a scene save. Result: {changedTexels, layer, map, channel, created?, rect, bounds, continued?, undoDepth}. `falloff` narrows the fade and `continueStroke` adds the call to the newest undo step (a stroke sent in pieces is one step). Example: terrain.paint {"entity":"ground","layer":1,"center":[10,10],"radius":8}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Entity id of the Terrain. |
| `layer` | integer | yes | Index into Terrain.layers (map = layer / 4, channel = layer % 4). |
| `center` | array | no | World metres [x, z] of one stamp. Give center or points, not both. |
| `points` | array | no | A stroke: up to 4096 stamps [[x, z], ...] applied in order, each seeing the result of the one before. One undo step. |
| `radius` | number | yes | Brush radius in world metres (at most 1024 samples of the edited image). |
| `continueStroke` | boolean | no | Add this call to the terrain's newest undo step instead of making a new one: a stroke sent in pieces (a brush that applies live while the mouse is down) is still ONE undo step. The newest step must be an edit of the same command and nothing may have been undone since; otherwise an error. The first piece is sent without it. Default false. |
| `strength` | number | no | How much of the layer's weight a stamp reaches at the middle of the brush. Default 0.5. |
| `falloff` | number | no | The share of the radius the brush fades over: 1 fades from the middle to the edge (the default), 0.25 keeps the full effect up to 75% of the radius, 0 is a hard edge. Default 1. |
| `splatResolution` | integer | no | Texels per side of splat maps that do not exist yet (default: the terrain's cells, at most 1024). Existing maps keep their size. |
| `save` | boolean | no | Also write the changed files now (the heightmap PNG, holes PNG, splat map PNGs; atomic). Without it they are written by terrain.save and by every scene save. Default false. |

## `terrain.redo` (modifies state)

Since 0.35.0.

Redo the terrain edit the last terrain.undo took back.

Capabilities: read, state, writeProject

Applies the undone edit again. Each terrain keeps the last 64 edits (and at most 256 MB of before/after samples) since the scene loaded; a new edit clears the redo list. Only the data changes: components set by a command (a Terrain.holes or splatMaps path a first edit chose) stay. Spline modifiers (terrain.apply_spline) are not in the history: a `note` says so when the terrain has some. `save` writes the files afterwards. Result: {undone|redone, undoDepth, redoDepth, unsaved, note?}. Example: terrain.redo {"entity":"ground"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Entity id of the Terrain. |
| `save` | boolean | no | Also write the changed files now. Default false. |

## `terrain.remove_spline` (modifies state)

Since 0.65.0.

Take a spline's modifier off a Terrain: the ground (and the foliage it cleared) comes back.

Capabilities: read, state, writeProject

Removes the modifier terrain.apply_spline added for `spline`: the heights and the painted splat texels it covered go back to what they were, bit for bit, wherever it wrote them and no other modifier covers them (the others apply again, in order; every other sample, such as a later sculpt outside its band, stays), and the foliage instances it cleared are put back in their files. Result: {terrain, spline, restoredSamples, rect, foliageRestored, modifiers, saved?, unsaved}. A sculpt or paint stroke made inside the band is replaced by the restored ground (and by the next re-apply of any modifier there). The modifiers are in memory: they follow their spline by id when the scene is loaded again, and only reading the terrain's heightmap from disk again drops them. Example: terrain.remove_spline {"spline":"road"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `spline` | string | yes | Entity id of the Spline whose modifier to remove. |
| `terrain` | string | no | Entity id of the Terrain (default: the only Terrain of the scene). |
| `save` | boolean | no | Also write the changed terrain files now (atomic). Default false. |

## `terrain.save` (modifies state)

Since 0.35.0.

Write the edited files of one Terrain, or of every Terrain, to the project.

Capabilities: read, state, writeProject

Writes what terrain.sculpt, terrain.paint, terrain.holes and terrain.generate changed since the files were loaded or last written: the heightmap (16-bit PNG, or raw .r16), the holes mask (8-bit PNG) and the splat maps (RGBA PNG), each replaced atomically. Nothing to write is fine. A scene save does the same for every terrain. Result: {saved: [paths]}. Example: terrain.save {"entity":"ground"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | no | Entity id of the Terrain (default: every Terrain with edits). |

## `terrain.sculpt` (modifies state)

Since 0.35.0.

Raise, lower, smooth or flatten the heights of a Terrain with a brush (live, one undo step).

Capabilities: read, state, writeProject

Edits the samples of the terrain's heightmap within `radius` world metres of `center` (or of every point of `points`, a stroke) with the brush `tool`: raise or lower by `amount` metres x `strength` at the middle of the brush, smooth toward the mean of the neighbours, flatten toward `height` (world metres; default the surface under the first stamp) by `strength`. The effect fades smoothly to nothing at the edge of the circle (`falloff` makes the fade narrower). The edit is live in memory (the renderer and the physics collider follow it) and is ONE undo step of the terrain (terrain.undo); the file is written by `save` true, terrain.save or a scene save. Deterministic. The terrain's transform is honoured (moved, turned about Y, scaled). Result: {changedSamples, rect (sample indices), bounds ([minX, minZ, maxX, maxZ] world), continued?, undoDepth, unsaved, undo}. `continueStroke` adds the call to the newest undo step (a stroke sent in pieces is one step). Example: terrain.sculpt {"entity":"ground","tool":"raise","center":[100,50],"radius":20,"amount":5}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Entity id of the Terrain. |
| `tool` | string ["raise","lower","smooth","flatten"] | no | The brush. Default "raise". |
| `center` | array | no | World metres [x, z] of one stamp. Give center or points, not both. |
| `points` | array | no | A stroke: up to 4096 stamps [[x, z], ...] applied in order, each seeing the result of the one before. One undo step. |
| `radius` | number | yes | Brush radius in world metres (at most 1024 samples of the edited image). |
| `continueStroke` | boolean | no | Add this call to the terrain's newest undo step instead of making a new one: a stroke sent in pieces (a brush that applies live while the mouse is down) is still ONE undo step. The newest step must be an edit of the same command and nothing may have been undone since; otherwise an error. The first piece is sent without it. Default false. |
| `strength` | number | no | How much of the brush applies per stamp (0 nothing, 1 all). Default 0.5. |
| `falloff` | number | no | The share of the radius the brush fades over: 1 fades from the middle to the edge (the default), 0.25 keeps the full effect up to 75% of the radius, 0 is a hard edge. Default 1. |
| `amount` | number | no | raise and lower: metres a stamp changes the height at the middle of the brush when strength is 1. Default 1. |
| `height` | number | no | flatten: the world y to flatten to (default: the surface under the first stamp). |
| `save` | boolean | no | Also write the changed files now (the heightmap PNG, holes PNG, splat map PNGs; atomic). Without it they are written by terrain.save and by every scene save. Default false. |

## `terrain.undo` (modifies state)

Since 0.35.0.

Undo the last terrain edit of a Terrain (one command's worth of heights, holes and splat maps).

Capabilities: read, state, writeProject

Puts back the samples the newest sculpt, paint, holes or generate command changed, bit for bit. Each terrain keeps the last 64 edits (and at most 256 MB of before/after samples) since the scene loaded; a new edit clears the redo list. Only the data changes: components set by a command (a Terrain.holes or splatMaps path a first edit chose) stay. Spline modifiers (terrain.apply_spline) are not in the history: a `note` says so when the terrain has some. `save` writes the files afterwards. Result: {undone|redone, undoDepth, redoDepth, unsaved, note?}. Example: terrain.undo {"entity":"ground"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Entity id of the Terrain. |
| `save` | boolean | no | Also write the changed files now. Default false. |

## `tilemap.split_cells` (modifies state)

Since 0.35.0.

Cut the Tilemap of a scene into a streamed 2D world: one chunk scene per cell and an index.

Capabilities: read, state, writeProject

Reads a scene file, takes its Tilemap entity (top level, orthogonal, square tiles, no rotation or scale) and writes a 2D world index `<out>` (`dimension` "2d") plus one scene per non-empty cell in `<out without .world.json>_cells/<i>_<j>.scene.json`. A cell is `cellSize` x `cellSize` TILES of the map: cell [i, j] holds the columns from i * cellSize and the rows counted from the BOTTOM of the map from j * cellSize (the last cell of a row or column is smaller when the map does not divide). Details: docs/BIG_WORLDS_STREAMING.md, "Tilemap chunks".

Each chunk is an entity `<id>_<i>_<j>` with the same Tilemap fields (tileset, tileSize, solidTiles, terrains, layer, light fields...) and the other components of the source entity, placed at its ABSOLUTE top-left corner, so neighbouring chunks touch exactly; the index `origin` is the map's bottom-left corner and the `bounds` of each cell are the chunk's rectangle. Cells with only empty tiles are not written. The output is deterministic (the same scene gives the same bytes) and the source scene is never changed: remove the Tilemap entity and add a StreamedWorld entity yourself (the result's `notes` say what). Existing files are only replaced with `overwrite`. `dryRun` reports without writing. Result: {index, cells, cellGrid, emptyCellsSkipped, files, written, cellList, notes}. Example: tilemap.split_cells {"scene":"scenes/level.scene.json","cellSize":32,"out":"worlds/level.world.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `scene` | string | yes | The scene file with the Tilemap (project-relative *.scene.json). |
| `tilemap` | string | no | Id of the Tilemap entity; optional when the scene has only one. |
| `cellSize` | integer | no | Tiles along one side of a cell. Default 32. |
| `out` | string | no | The index file to write, ending in .world.json (default: next to the scene, named after it). |
| `overwrite` | boolean | no | Replace files of an earlier split. Without it an existing file is an error and nothing is written. Default false. |
| `dryRun` | boolean | no | Only report what would be written. Default false. |

## `world.absolute_position`

Since 0.35.0.

Read an entity's position in double precision: the floating origin plus its local position.

Capabilities: read

Returns {entity, position: [x, y, z] (the origin plus the entity's world position, added in double: the number that does not change when a floating-origin rebase shifts the origin, exact to about a micrometre at 10 000 km), origin: [x, y, z], local: [x, y, z] (the entity's world position in the engine's float space, what scripts and the editor read)}. Without floating origin the origin is [0, 0, 0] and position equals local. Read-only. Example: world.absolute_position {"entity":"player"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | The entity id (or name). |

## `world.bake_cell_hlods` (modifies state)

Since 0.35.0.

Bake the HLOD proxy of every cell of a streamed world and name it in the world index.

Capabilities: read, state, writeProject

For each cell of the index (or the `cells` you list) loads the cell's scene on the side, merges every active MeshRenderer in it into ONE mesh in the space of the cell's corner (the cell's minimum corner on the plane, height 0), simplifies it with the simplifier of world.bake_hlod (`ratio`, default 0.1; `maxError`, metres) and writes <outDir>/<i>_<j>.glb, then sets `hlod.mesh` of those cells in the index (with `hlod.maxDistance` when you pass `maxDistance`), one atomic write of the index after every file is in place. The streamer draws the proxy while the cell is not loaded and StreamedWorld.hlodDistance is above 0 (docs.read BIG_WORLDS_STREAMING, "HLOD proxies"). Example: world.bake_cell_hlods {"world":"worlds/town.world.json","maxDistance":900}.

Deterministic: the same scenes and arguments write the same bytes. A cell with no mesh is listed in `cellsSkipped` and keeps its current proxy. The cell scenes are loaded on the side, so their procedural meshes do not exist there and custom material files, per-entity overrides and textures embedded in a .glb are not carried (as in world.bake_hlod). The index is rewritten in its canonical key order. `dryRun` bakes and reports (triangles, errors) without writing a file. A cell scene that cannot be read or has load errors stops the command before anything is written. Result: {world, outDir, baked: [{coord, mesh, meshes, trianglesBefore, triangles, vertices, error, skipped}], cellsBaked, cellsSkipped, trianglesBefore, triangles, dryRun, written, indexWritten?, note?}. `indexWritten` and `note` are there only when the index was written (not in a `dryRun`, nor when no cell had a mesh). `outDir` must be a project-relative folder inside the project (an absolute or ../ path is refused at /outDir before anything is written). A running game does not see the new proxies at once: it reads the index again when the scene is reloaded (scene.load) or when it starts again, and `note` says so when it is there.

| Argument | Type | Required | Description |
|---|---|---|---|
| `world` | string | yes | Project-relative world index (<name>.world.json) whose cells are baked; it is rewritten with the hlod entries. Path the command reads. |
| `outDir` | string | no | Project folder for the proxy files <i>_<j>.glb. Default: the index path without .world.json plus _hlod (worlds/town_hlod). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `cells` | array | no | Cells to bake, as [i, j] pairs or {i, j} objects. Default: every cell of the index. |
| `ratio` | number | no | Share of the triangles to keep (0.1 = a tenth). Default 0.1 when maxError is not given. |
| `maxError` | number | no | The most the simplified surface may move from the merged one, in metres. |
| `maxDistance` | number | no | Sets hlod.maxDistance of the baked cells: the farthest distance from an anchor their proxy is drawn at (0 = StreamedWorld.hlodDistance). Without it the cells keep their current value. |
| `dryRun` | boolean | no | Bake and report without writing the files or the index. Default false. |

## `world.bake_hlod` (modifies state)

Since 0.35.0.

Bake the HLOD proxy of an entity: one simplified mesh that stands for everything under it.

Capabilities: read, state, writeProject

Merges every active MeshRenderer under the entity's children (under a LodGroup: child 0 only; not the entity's own) into ONE mesh in the entity's local space, keeping the materials as submeshes, simplifies it with the simplifier of model.generate_lods (`ratio` keeps that share of the triangles, default 0.1; `maxError` limits how far the surface may move, metres) and writes it as a .glb at `out`. With `apply` it also sets LodGroup.hlodProxy (adding the LodGroup) and a default hlodThreshold on the entity (refused when it has several children and no LodGroup: they would become LOD levels), one undo step in the editor. Pass `entity` (of the open scene) or `scene` + `root` (an entity of a scene file; no `apply`). Deterministic: the same scene and arguments write the same bytes. Result: {saved, entity, meshes, trianglesBefore, triangles, vertices, submeshes, error, diameter, skipped, applied, hlodThreshold?}. Example: world.bake_hlod {"entity":"town_block","out":"assets/hlod/town_block.glb","apply":true}. Details: docs.read BIG_WORLDS_LOD, "Levels of detail", the HLOD proxy.

A LodGroup's children are its levels, so wrap the children of a plain cell in ONE child entity (LOD 0) before `apply`; `levelsIgnored` counts the other children of an existing group. The default hlodThreshold, when none is set: 8 times the proxy's size in Distance mode (at least 1.5 times the group's farthest `thresholds` entry), 0.03 in ScreenSize mode (at most the smallest entry divided by 1.5), so the proxy never takes over before a child level; an existing threshold is kept. Both given, `ratio` and `maxError` give the smaller mesh. Skipped, and listed in `skippedList`: inactive entities, MeshRenderers with GPU instances, meshes that cannot be read. Materials come from the model files and the primitives' MeshRenderer.color and texture; custom material files, per-entity overrides and textures embedded in a .glb are not carried. A scene file is loaded on the side, so its procedural meshes do not exist there. Errors: no meshes under the root, `out` that is not a writable project .glb, ratio outside (0, 1], `entity` together with `scene`; each names its JSON pointer and nothing is written.

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | no | Entity id in the open scene: the group whose subtree is merged. |
| `scene` | string | no | Alternative to entity: a project scene file; with `root`. Path the command reads. |
| `root` | string | no | With scene: the id of the entity of that file to bake. |
| `out` | string | yes | Project-relative .glb to write, e.g. assets/hlod/block.glb. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `ratio` | number | no | Share of the triangles to keep (0.1 = a tenth). Default 0.1 when maxError is not given. |
| `maxError` | number | no | The most the simplified surface may move from the merged one, in metres. |
| `apply` | boolean | no | Also set LodGroup.hlodProxy (and a default hlodThreshold) on `entity`. Not with `scene`. Default false. |

## `world.cells`

Since 0.35.0.

List the cells of the streamed world and which are loaded.

Capabilities: read

Lists the cells of the index of the scene's StreamedWorld (docs/BIG_WORLDS_STREAMING.md, "Streaming"): {world, dimension, cellSize, total, matching, truncated, cells: [{id, coord: [i, j], scene, bounds: {min, max}, state: "unloaded" | "queued" | "loading" | "loaded" | "unloading", entities (under the cell's root, 0 unless loaded), distance (metres on the plane to the nearest enabled StreamingAnchor, null with none), sizeBytes?, failed?, proxy? (only for a cell whose index entry names an HLOD proxy: "none" = not wanted now, "loading" = its model is being read, "ready" = prepared and not drawn because the cell is loaded, "shown" = the proxy entity is drawing the cell, "failed" = it could not be read, tried again after 120 fixed ticks while the cell stays in range)}]}, sorted by distance (cells with no distance last, then by [j, i]). `state` keeps one state, `limit` caps the list (default 1000; `total` and `matching` count them all). Reads the index at once when the streamer has not (a StreamedWorld with a wrong index answers `error`). Read-only. Example: world.cells {"state":"loaded"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `state` | string ["unloaded","queued","loading","loaded","unloading"] | no | Only the cells in this state. |
| `limit` | integer | no | The most cells to list (default 1000). |

## `world.merge_cells` (modifies state)

Since 0.35.0.

Merge the cells of a streamed world back into one scene file.

Capabilities: read, state, writeProject

The inverse of world.split_cells: reads the index `world`, its persistent scene and every cell scene, and writes all their entities into the one scene `out`, with the persistent scene's `settings`: the persistent scene's entities first, then each cell's in index order (by j, then i), each entity with its children, ids and components exactly as in its file. So split then merge gives the same entities (the order of the roots follows the cells). Details: docs/BIG_WORLDS_STREAMING.md, "Editing a streamed world".

Two files with the same entity id are an error (nothing is written). The world's files are never changed and `out` may not be one of them; an existing `out` is replaced only with `overwrite`; `dryRun` reports without writing. A StreamedWorld component in the files stays in the merged scene (the entities are written as they are), so playing that scene would stream the cells it already holds: `warnings` names each one and how to remove it. Result: {scene, world, cells, persistent, entities, persistentEntities, filesRead, written, warnings, notes}. Example: world.merge_cells {"world":"worlds/town.world.json","out":"scenes/town_merged.scene.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `world` | string | yes | The index file (project-relative *.world.json). |
| `out` | string | yes | The scene file to write (project-relative *.scene.json). |
| `overwrite` | boolean | no | Replace `out` when it exists. Default false. |
| `dryRun` | boolean | no | Only report what would be written. Default false. |

## `world.origin`

Since 0.35.0.

Read the floating origin: where the world's origin is, in double precision.

Capabilities: read

Returns {enabled, origin: [x, y, z] (metres, doubles: the world position of the engine's local (0, 0, 0)), rebases (how many times the origin moved since the scene loaded), threshold, step, anchor} from the project's `world.floatingOrigin` settings and the running world. Read-only. Result: {enabled, origin, rebases, threshold, step, anchor, anchorPosition (the anchor's local position, null when there is none)}. Example: world.origin {}

## `world.rebase` (modifies state)

Since 0.35.0.

Move the floating origin now, shifting every entity so the camera is near (0, 0, 0) again.

Capabilities: read, state

Moves the origin to `origin` (double metres, world space: the NEW origin, not a delta; `offset` is the old name of the same argument and still works) or to the position of `entity`, shifting every root Transform, physics body, audio source, navigation grid and particle by the difference in one step, so nothing visible changes. The difference is rounded to a whole multiple of `world.floatingOrigin.step` on each axis (so every shifted position is exact in float and the origin stays exact in double): the origin ends up at the nearest multiple of the step, and `shift` says by how much it moved. It does what the engine does by itself when the anchor goes past `world.floatingOrigin.threshold`, on demand, for tests and cutscenes. Without `origin` and `entity` it centres on the project's anchor. Fails when floating origin is not enabled in the project (set world.floatingOrigin.enabled in factoria.json), when `origin` (or `offset`) and `entity` are both given, and when the shift is more than 16777216 steps (a float cannot hold it exactly): shift in several rebases. Scripts hear one `originShifted` event. Result: {origin, shift (the amount subtracted from every position, [x, y, z]: the `offset` of the `originShifted` event), shifted (root entities moved), rebases}. Example: world.rebase {"origin":[5000,0,0]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `origin` | array | no | The new origin (not a delta): world metres [x, y, z] as doubles, rounded to the step. |
| `offset` | array | no | Deprecated alias of `origin` (it is the new origin, not a delta, and not the `offset` of the originShifted event). |
| `entity` | string | no | Centre the origin on this entity's world position (an entity id). |

## `world.split_cells` (modifies state)

Since 0.35.0.

Cut a scene into a streamed world: an index, one scene per cell and a persistent scene.

Capabilities: read, state, writeProject

Reads a scene file and writes `<out>` (a world index, default: the scene's name with .world.json), one scene per non-empty cell in `<out without .world.json>_cells/<i>_<j>.scene.json`, and the persistent scene `<out without .world.json>_persistent.scene.json` (named in the index's `persistent` key). A ROOT entity goes whole, with all its children, to the cell its world position is in: cell [i, j] is floor((x - origin) / cellSize) on the plane (XZ for "3d", XY for "2d"), cell borders belong to the higher cell, the index origin is [0, 0]. Details: docs/BIG_WORLDS_STREAMING.md, "Editing a streamed world".

GLOBAL entities stay in the persistent scene instead, together with the scene's `settings`: a root entity whose subtree has a Camera, an AudioListener, a MusicPlayer, a StreamedWorld, a StreamingAnchor, any user-interface component or a directional Light, that has no Transform, or whose tags include "global". The cells' bounds are the cell rectangle on the plane and the lowest and highest position of its entities in height (3d). The entities are written exactly as the source scene has them (same ids, components and children, in the source order), so world.merge_cells gives them back. A scene with a floating `origin` is refused (rebase it first). A string in an entity's components that is the id of an entity in another cell is reported in `warnings`: such a reference is empty while the other cell is not loaded. The output is deterministic (the same scene and cellSize give the same bytes). The source scene is never changed; existing files are only replaced with `overwrite`; `dryRun` reports without writing. Result: {world, persistent, cells, entities, globalEntities, globalList, files, written, cellList, warnings, notes}. Example: world.split_cells {"scene":"scenes/town.scene.json","cellSize":128,"out":"worlds/town.world.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `scene` | string | yes | The scene file to split (project-relative *.scene.json). |
| `cellSize` | number | yes | Width of a cell in metres, on the plane of the world. |
| `out` | string | no | The index file to write, ending in .world.json (default: next to the scene, named after it). |
| `dimension` | string ["3d","2d"] | no | 3d: the cells are on the XZ plane; 2d: on the XY plane. Default "3d". |
| `overwrite` | boolean | no | Replace files of an earlier split. Without it an existing file is an error and nothing is written. Default false. |
| `dryRun` | boolean | no | Only report what would be written. Default false. |

## `world.stream_status`

Since 0.35.0.

Read what the world streaming is doing: loads in flight, budget, cells loaded.

Capabilities: read

Returns {enabled, world, cellsTotal, cellsLoaded, cellsLoading (jobs started and not applied yet), cellsQueued, cellsUnloading, inFlight, waitingToApply (read, not in the world yet), anchors (enabled StreamingAnchor entities, and the camera with cameraLoadRadius), loadsStarted, loadsCancelled, cellsApplied, unloadsDone, bytesLoaded, appliedThisFrame, unloadedThisFrame, unitsThisFrame (the BackgroundLoader units of the last frame), maxLoadsInFlight, maxAppliesPerFrame, hlodDistance (StreamedWorld.hlodDistance, 0 = no proxies), hlodProxiesLoading (proxy models being read, at most 4), hlodProxiesReady (prepared, shown or not), hlodProxiesShown (proxy entities in the world), hlodProxiesFailed (could not be read; each is tried again after 120 fixed ticks while its cell is in range), hlodProxyLoadsStarted (proxy reads started since the scene loaded), budget: {mode: "units" (exact, the same on every machine) | "timed", units | ms}, pending: [ids of the cells loading, then the queued ones, in the order they will be applied], lastError, probesReady (false while the probe volumes of a loaded cell are still coming in)}. A game or a test waits until the cells around the player are in (pending empty and cellsUnloading 0). Read-only. Example: world.stream_status {}

probesReady is about the picture: wait for it before showing or comparing a frame, and never decide the simulation by it (it depends on what is drawn and, in a timed run, on the machine).

| Argument | Type | Required | Description |
|---|---|---|---|
| `device` | any | no | Run it on a game linked to project.live: a devices.list id or ref, or "any". |

