# Modeling: game-ready models and tools

[Modeling](../MODELING.md) > Modeling: game-ready models and tools

## Game-ready models

A model that looks right still has to be cheap and solid in a game. The `gameReady` object of a document says how, and every bake
derives the files from it again, so changing the tree changes the LODs and the collider with it. `model.game_ready` edits it.

```json
{"format": "factoria.model/1",
 "gameReady": {"origin": "bottom_center", "merge": true,
               "lods": [{"ratio": 0.5}, {"ratio": 0.15}],
               "collider": {"shape": "convex"}},
 "nodes": [ ... ]}
```

| Setting | Meaning |
|---|---|
| `origin` | `keep` (default), `center` (bounding box middle at 0,0,0), `bottom` (lowest point at y = 0) or `bottom_center`. The model, its LODs and its collider all move together. |
| `merge` | Submeshes with the same material become one (fewer draw calls; its part name is the parts joined with `+`), identical vertices are welded and triangles are ordered for the GPU cache. The surface does not change. |
| `lods` | Up to 4 lower-detail copies. Each is `{ratio, triangles, error, distance}`: `ratio` keeps that fraction of the triangles, `triangles` at most that many (with both, the smaller), `error` the most any collapse may move the surface in metres (alone, it decides how far to go). `distance` is the camera distance in metres from which the game draws it; left out it is the model's largest dimension times 4, 8, 16, 32 for LOD1..4. |
| `lodChain` | An automatic chain of LODs drawn by screen size instead of `lods` (not both): `{enabled, levels (1..7), ratios, errors, screenSizes, minTriangles, lockBorder, normalWeight, uvWeight}`. The bake writes `<name>.lodN.glb` and a prefab whose `MeshRenderer` has `lodMode: "screenSize"`. `model.generate_lods` or `model.game_ready {lodChain}` sets it (`null` removes it); fields and defaults: docs/BIG_WORLDS_LOD.md, "Automatic LOD chain". Skinned meshes are not supported. |
| `collider` | `shape`: `none`, `box`, `sphere`, `capsule` (stands on Y), `convex` (hull), `decomposed` (several convex pieces of a concave model). `maxVertices` (4..256, default 32) limits each hull; `decomposed` also takes `maxHulls` (default 8) and `resolution` (voxels, default 100000). `part` fits the collider to the submeshes of one named part only (a pine's `"trunk"`, so the canopy does not block; it works with `merge` too; an unknown name lists the parts); `radius` (sphere, capsule) and `height` (capsule, total metres) replace the fitted value. |
| `platforms` | The budgets the report checks; default all of `desktop`, `mobile`, `web`. |

Budgets per model on screen: desktop 100000 triangles and 16 draw calls (submeshes), mobile 20000 and 8, web 40000 and 10. A glTF
mesh with morph targets (blend shapes) also has `morphTargets` (the most on one mesh: desktop 64, mobile 16, web 32) and
`morphVertices` (targets x vertices over all its meshes: desktop 4000000, mobile 500000, web 1000000).
`model.game_ready` with no setting measures and writes nothing: the triangles, vertices, error and switch distance of every
LOD, for each platform whether the full mesh fits, which LOD is the first that does (`firstFittingLod`, -1 if none) and whether
the submeshes fit, the collider (its volume against the model's: a `volumeRatio` far above 1 means things bump into empty
space) and the `warnings`. A bake returns the same report as `gameReady`.

**What a bake writes**, next to the `.glb` and all recorded in `assets.json` with the same recipe: `<name>.lod1.glb`... for the
LODs; `<name>.collider.glb` for a `convex` hull (`<name>.collider1.glb`... for a `decomposed` one); and `<name>.prefab.json`
(`factoria.prefab/1`) when there is an LOD or a collider: one entity with a `MeshRenderer` whose `lods` lists
`[{mesh, distance}]` and a `Collider3D` (`box`, `sphere` and `capsule` with their numbers and `offset`, `convex` with its hull
`.glb`). A body cannot be several colliders, so a decomposition becomes one static child entity per piece, each a convex
`Collider3D`. Drop the prefab in a scene to use it. A file the last bake made and this one does not (fewer LODs, another
collider) is deleted. A document whose LOD or collider file is missing is `missing` for `model.info`.

At runtime `MeshRenderer.lods` is `[{mesh, distance}]`: the renderer draws the entry with the greatest `distance` not above the
camera's distance to the entity, and `mesh` below the first. A scene can set it by hand for any model.

The operations (origin, merge, LOD, collider fit) work on any mesh, not only a document's: an `sdf` node's result is a mesh like
another, so the settings apply to it in the same way. LODs use meshoptimizer, the one simplifier the engine has (the `sdf`
mesher uses it too); each submesh is simplified on its own with its border locked, so parts stay apart and no crack opens
between them, and normals, uvs and colours weigh in the error so seams and colour edges survive. A decomposition uses V-HACD
on one thread, with its hull order and merge-queue ties made independent of the C++ standard library. Everything is serial, so a document gives the same LODs, hulls and bytes on every platform (the tests pin
triangle counts and hashes).

Limits: the capsule is always along Y (the report warns when the model is wider than tall); a decomposition that finds no
pieces falls back to the convex hull and says so; a LOD never removes a submesh entirely.

### Giving a model a skeleton

A model made of named parts can be fitted with a skeleton (humanoid, quadruped, bird, tail, chain or generic) and baked as a skinned `.glb`: see docs/RIGGING.md (`rig.create`, `rig.fit`, `rig.bake`; `skin3d.*` for the skin weights). Give limbs `segments` so there are vertices where the skin should bend. Name the nodes of the model with `part` ("head", "arm_l", "leg_r"...): the fit finds each bone from the part names.

## Looking at a model: `model.preview` and `model.check`

Two read-only commands let you (or an AI) look at a model without a graphics device, a window or Blender. Both build the
document in memory and look at the mesh the game gets: with `gameReady` settings in the document, their `origin` and `merge`
are applied first (the result says `"mesh": "gameReady"` or `"evaluated"`). Pass `path` (a `.model.json`) or `document` (the JSON
itself, to try an idea before it is a file). Nothing in the project changes.

```bash
factoria call model.preview '{"path":"assets/models/crate.model.json","views":4,"mode":"shaded_wireframe"}'
factoria call model.check   '{"path":"assets/models/crate.model.json","expectedHeight":0.5,"platforms":["mobile"]}'
```

**`model.preview`** draws one PNG, a turntable sheet: `views` sides (4 to 8, default 6) evenly spaced around the model from
`yaw` (degrees; 0 looks at the +Z side, 90 at the +X side), seen from `pitch` degrees above the horizon, each cell `cell` pixels
(96 to 640) and all framed the same way so sizes compare across the sheet. A blue figure 1.8 m tall stands beside the model
(`figure: false` removes it) on a grid at y = 0 whose two origin axes are brighter (`ground: false` removes it), so scale, how
the model stands and where its origin is read at a glance. The header names the file and gives the triangle count, the size in
metres and the number of parts. `mode` is `shaded` (default), `wireframe` (the triangle edges; hidden ones stay hidden),
`shaded_wireframe` or one of the three analysis views below. A dark red surface is one seen from inside (a flipped triangle). `part` draws one part in orange. A software
renderer draws it, so the same document gives the same picture on every machine. The result has `stats` (triangles, vertices,
submeshes, bounds, `heightVersusFigure`, and the triangles of each part), the `views` angles and `picture`; the PNG comes back as
`$image` in a temporary file, and `out` (a project-relative `.png`; `overwrite` to replace one) keeps it in the project.

**Analysis views.** `mode` `normals`, `uvDensity` and `overdraw` paint what the shading hides, with the colour scales of the GPU
views of `render.debug_view` (docs/rendering/RENDERING_PASSES.md, "Overdraw, cost and texel density"). They draw no figure, ground
or wireframe, and the sheet header shows the scale.

- `normals`: the world normal as a colour, red x, green y, blue z (each from -1 dark to 1 bright), so a surface facing up is green
  and a faceted or flipped normal shows at once.
- `uvDensity`: the texels of the base colour texture per screen pixel, per triangle, against a target of 1: blue is 1/4 or less
  (blurry), green 1, red 4 or more (it shimmers and wastes memory). A magenta and grey checker marks a mesh with no texture
  coordinates, plain grey a submesh with no texture (or one whose file cannot be read). It reads the size of the texture file.
- `overdraw`: the triangles covering each pixel, hidden ones and back faces included (no depth test): dark blue 1, green 2,
  yellow 4, red 8 or more, black where nothing is drawn.

## Comparing a model before and after: `assets.compare_models`

Read-only. Draws a model and its optimised copy (a LOD from `model.generate_lods`, a simplified or compressed `.glb`) side by side
with ONE camera framed on the union of both bounds, so a model that got smaller looks smaller instead of being scaled to fit.

```bash
factoria call assets.compare_models '{"before":"assets/models/tree.glb","after":"assets/models/tree.lod1.glb","views":["front","top"],"modes":["shaded","overdraw"]}'
```

`before` and `after` are a `.glb`, a `.gltf` or a `.model.json` (a `.glb` stored with `KHR_mesh_quantization` or meshopt
compression is decoded as the game reads it). The sheet has before on the left and after on the right for each `views` entry
(`three_quarter` default, `front`, `right`, `back`, `left`, `top`) times each `modes` entry (`shaded` default, `normals`,
`uvDensity`, `overdraw`; at most 12 pictures), `size` pixels per picture (96 to 512, default 256). A side may have up to 2,000,000 triangles: for a bigger model compare a LOD
(`model.generate_lods`) or ask for fewer views and modes. The result lists, for `before`
and `after`, `triangles`, `vertices`, `materials`, `fileBytes` and `bounds`, and `differences`: `bytesSaved` (negative when the file
grew), `bytesSavedPercent` (both null when a side is a `*.model.json`: its size is the recipe's, not a mesh file's), `triangleRatio` and `vertexRatio` (after over before), `trianglesRemoved` and `boundsDelta` (after
minus before). `fileBytes` is the named file only: a `.gltf`'s external `.bin` and textures are not counted. A picture inside a
`.glb` has no project path, but its size is read from the file for the `uvDensity` view.

**`model.check`** measures what a picture cannot. Each finding has a `code`, a `severity` (`error`: the model is wrong; `warning`:
probably wrong; `info`), a `message` (what is wrong and where: the parts and bounds), a `hint` (how to fix it) and, for mesh
faults, `count`, `parts`, `bounds` and up to `samples` positions in model space. `ok` is false when there is an error.

| Code | Severity | Found when |
|---|---|---|
| `empty` | error | The mesh has no triangles. |
| `inside_out` | error | A closed piece has a negative volume: every triangle faces inward. |
| `inconsistent_winding` | error | Two neighbouring triangles disagree on which side is out: one is flipped. |
| `non_manifold` | error | An edge is shared by more than two triangles. |
| `flipped_normals` | warning | Stored normals point against their triangle's winding. |
| `open_edges` | warning | Edges used by one triangle: a hole, so the model is not a closed solid. |
| `degenerate` | warning | Triangles with no area. |
| `scale` | warning | The height differs from `expectedHeight` by more than `tolerance` (a fraction, default 0.25) or, with no `expectedHeight`, the largest side is under 2 cm or over 100 m: probably authored in the wrong unit. |
| `origin` | warning | The model is far from its own origin, so placing an entity puts it somewhere else. |
| `triangle_budget` | warning | More triangles than a platform's budget for one model (information when a LOD of the document's `gameReady` fits). |
| `draw_call_budget` | warning | More submeshes than a platform's budget. |
| `morph_too_many` | warning | A mesh of a source .glb has more morph targets than the renderer keeps (64): if you use that .glb directly as a model, only the first 64 are blended. |
| `morph_over_budget` | warning | The morph targets of the source .glb files (the most on one mesh, or targets x vertices in all) are over a platform's `morphTargets` or `morphVertices` budget (the budgets sentence under the table of Game-ready models above). |
| `morph_no_normals` | info | The morph targets of a source .glb move positions only (no NORMAL deltas): if you use it directly as a model, the lighting stays that of the base shape. |
| `morph_editable_dropped` | info | A `mesh` node of the document reads a .glb with morph targets: the editable mesh keeps the base shape only, so the targets are not in the checked mesh or the baked model. Use the .glb itself as the entity's model to blend them. |

The budgets are the table of Game-ready models (`model.game_ready` reports the same numbers; `model.check {}` lists them with `morphTargets` and `morphVertices`); `platforms` limits which are
checked (default all) and `ignore` lists codes not to report (an open surface that is meant to be open: `["open_edges"]`). The
result also has `mesh` (the counts behind the findings, `closedVolume`, `height`) and `checked`. With no `path` or `document`,
`model.check {}` returns the catalog of checks and budgets.

A workflow that needs no eyes on the screen: `model.create` or `model.edit`, then `model.check` until `ok` and no warning is
unexpected, then `model.preview` with `mode: "shaded_wireframe"` to see the triangles, and `model.bake`. A model whose check is
clean can still look wrong: the picture is the check for how it looks.

`model.check` measures a model document. A `.glb` or `.gltf` you got from outside is checked by `assets.validate_model
{path}` (docs/assets/ASSETS_IMPORT.md, "Checking a model file: assets.validate_model"): it reports broken accessors, NaN,
wrong joints, missing UVs, a wrong unit or up axis and the like with a hint each, and `model.import_clean` then cleans a
mesh that loads.

## Compare with a reference picture: `model.compare_reference`

When a model is meant to look like a picture (a concept drawing, a photo, a sprite sheet cell), `model.compare_reference` draws the
model from the side the picture shows and measures how the two silhouettes match. It is read-only: the reference is read from
the project, never imported, and nothing is written unless you pass `out`.

```bash
factoria call model.compare_reference '{"path":"assets/models/door.model.json","image":"references/door.png","view":"front"}'
```

- **`view`** says from where the REFERENCE was drawn: `front` (the default), `back`, `left`, `right`, `three_quarter`, `top`, or
  `{yaw, pitch, orthographic?}` (yaw 0 looks at the model's +Z side, 90 at its +X side; pitch -89 to 89; orthographic unless
  you say `false`). The command does not estimate a camera: the model is drawn exactly from that side, so a reference seen from
  another angle, or with strong perspective, will not match however good the model is.
- **The reference's silhouette** is its alpha channel when at least 1% of the picture (or of its border) is transparent (alpha 128
  or more is shape); a few soft edge pixels on an opaque picture do not count. Otherwise it is every pixel that differs by more
  than 32 levels from the background colour, taken as the per-channel median of the border pixels. Leave a margin of background
  (transparent or one flat colour) around the shape: a border that is not a flat colour (a patterned background, or a shape
  cropped so tight that it touches more than a quarter of the border) and a shape that covers 99% of the picture are reported
  as not measured, never guessed. Only the largest connected shape is kept
  (`reference.otherShapesIgnored` counts the rest, so a head that does not touch the body in the picture is not measured).
- **The model's silhouette** is every pixel a triangle covers: a material that cuts holes with alpha (hair cards, leaves) is drawn
  solid, so the whole card counts as shape.
- **Both silhouettes are cut to their bounding box and scaled to the same height** (the width follows the aspect, so a model that
  is too wide or too thin still shows) and centred, so the size of the picture does not matter, its proportions do.

The result gives several numbers, never one score:

| Field | What it says |
|---|---|
| `silhouette.overlap`, `modelOnly`, `referenceOnly` | Shares of the union of the two silhouettes: where both cover, where only the model covers, where only the reference covers. They add up to 1. |
| `contour.meanDistance`, `maxDistance` | How far one outline is from the other (each outline pixel to the nearest one of the other, in both directions), as a fraction of the silhouette's height. |
| `regions[]` | The overlap and the outline direction per horizontal band of the height (default `head` 0 to 0.2, `upper` 0.2 to 0.55, `lower` 0.55 to 0.85, `feet` 0.85 to 1; or your own `regions: [{name, from, to}]`, 0 is the top, at most 16): `overlap` inside the band and `contourAngleDeg`, the mean angle between the two outlines' directions (0 = they run the same way, 90 = across; left out, with `angleMeasured: false`, when no outline direction could be told in the band). |
| `picture`, `$image` | The difference picture: orange where only the model is, blue where only the reference is, light grey where both are, with the legend drawn on it. It comes back in a temporary file; `out` (a `.png` inside the project, `overwrite` to replace one) keeps it. |
| `complete`, `reason` | `false` when nothing could be measured: a blank reference, a border that is not a flat colour, a shape that fills the picture, or a model that renders nothing from that side. The sections then say `measured: false` with the reason; that is never a pass. |

`nextSteps` names the band that differs most and says when the model is clearly wider or narrower than the reference at the same
height. Read the picture too: the numbers say how much, the colours say where.

The Model panel shows the same result: **Compare with reference...** takes a picture of the project and a view, runs the command in
the background and lists the numbers next to the difference picture ([EDITOR_ANIMATION.md](../editor/EDITOR_ANIMATION.md), "Model panel").

## The Model panel in the editor

Panels > Model (or a double click on a `*.model.json` in the Project panel) opens a document. The panel has three parts and
uses the commands above, so what it writes is what the Console, an AI or a script would write:

- **New tree**: a row under the toolbar (preset, seed with a dice, height, impostor, **Create**) that runs `tree.create` into a new
  `assets/models/<preset>.model.json` (a number is added to the name when it is taken, nothing is replaced) in a child `factoria`, and
  opens the document it made: its knobs (`seed`, `height`, `trunkRadius`, `detail`, `leafSize`, `leafDensity`) are the sliders. A refusal
  shows the command's message under the row.
- **The operation tree**, in document order, with a checkbox per node (`enabled`), Add (the catalog's operations, into the
  selected group or modifier, or at the top level) and Remove. Picking a node highlights the part it belongs to in the viewport.
- **The viewport**: the evaluated mesh drawn by the same software renderer as `model.preview` (drag to turn, wheel to zoom;
  shaded, wireframe, the 1.8 m figure and the ground are buttons). The highlighted part is drawn in orange; the part
  list also picks one. The mesh is evaluated in the background a few frames after a change and the last picture stays until the
  next one is ready.
- **The parameters** of the selected node, from the catalog: a slider for a number or integer (with its range), a checkbox,
  a slider per axis for a vector, a combo for a choice, a text box for a string, and a reset button per field that removes it
  (back to its default). A type with no widget (a list of points or nodes, for example) is shown read-only with a note to use
  `model.edit`. While a slider is dragged the viewport follows it from a copy of the document; letting go writes ONE
  `model.edit set`, so a drag is one undo step. Ctrl+Z / Ctrl+Y undo and redo through the editor's undo stack.

The panel's edits write the document but do not bake, so the `.glb` stays as it was until **Save** (a `model.bake`, forcing a
rebuild; **Overwrite** allows replacing a file that no document baked). A change made to the file behind the panel's back is
read again. Ctrl+S saves too. The panel's **Check** button runs `model.check` on the file and lists the findings; hovering one shows its hint and picking one highlights its first part.
The viewport does not pick parts by clicking: pick them in the tree or the part list.

## Cleaning an imported mesh: `model.import_clean`

Meshes from outside (`assets.generate_model`, a downloaded `.glb`, an `.obj`) are rarely ready for a game: doubled vertices,
floating crumbs, a wrong size, the origin anywhere, far too many triangles. `model.import_clean {source}` fixes them in one
call and wraps the result in a model document:

```
factoria call model.import_clean '{"source":"assets/models/robot.glb","height":1.8,"platform":"mobile"}'
```

It writes `<name>_clean.mesh.glb` (the cleaned mesh), `<name>_clean.model.json` (a `mesh` node reading it, a `materials`
section from the source and, when it unwraps, a `uv` section) and bakes `<name>_clean.glb` like any model, so the document
can be edited afterwards (`model.edit`, `model.uv`, `model.game_ready`). Embedded textures are written next to the document
as `<name>_clean.texN.<ext>` (base colour), with `_mr`, `_normal`, `_occlusion` or `_emissive` before the extension for the
other maps (a picture that several maps use is written once). `out` chooses the document; an existing one needs `overwrite`.

The steps, in this order, all deterministic:

1. `upAxis` `z` turns a Blender or CAD export upright. An `.obj` goes through the importer of `assets.import` first.
2. Weld: vertices closer than `weldDistance` (default a millionth of the model's size) become one when their uv, colour and
   normal agree, so texture seams and hard edges stay. Degenerate and repeated triangles are dropped.
3. Floating pieces: the mesh is split into connected pieces; those smaller than `minPieceSize` (default 2%) of the biggest are
   removed (`removeFloating: false` keeps them). The report lists each one with its size and place.
4. Winding: neighbouring triangles are made to agree and a closed piece faces outward.
5. Scale: `height` (metres), `reference` (`"human"` is 1.8 m, or a project model whose height to match) or `scale`
   (factor), only one of them. With none the size stays; a model that is not a size anything has in a game gets a warning.
6. Origin: `bottom_center` (default; the ground centre), `center`, `bottom` or `keep`.
7. `remesh: true` (optional): the surface is rebuilt through the signed distance field path (`remeshCells` along the longest
   side, or `remeshVoxel` metres). The result is closed, manifold and free of self-intersections.
8. Decimation to `triangles` or the `platform` budget (`desktop` 100000, `mobile` 20000, `web` 40000) with meshoptimizer,
   keeping uvs, colours and part seams.
9. Unwrap with `model_uv` (xatlas) into the document's `uv` section: `unwrap` `auto` does it when the mesh has no uvs or was
   remeshed, `always` replaces the source's uvs, `never` skips it. A model whose surface is far bigger than a game object gets
   a lower `texelsPerUnit` (and a warning) so that the atlas stays near 2048 px; give `height` or `scale` instead.

**The report** answers with `report`: `before` and `after` (vertices, triangles, size, surface: boundary, non-manifold and
degenerate counts), `weld`, `pieces` (found, removed, the list), `trianglesReoriented`, `nonManifoldEdgesFixed`, `scale`
(factor and reason), `origin.offset`, `remesh` and `decimate` when they ran, and `warnings` that say what to change, and `budget`
(the triangles and draw calls against every platform). The answer also carries `summary`, the `bake` result and `nextSteps`.

**Limits.** Remeshing loses texture coordinates: base colour textures are sampled into vertex colours, the other maps are
left out and the surface is unwrapped again; thin sheets (a leaf, a flag) become thin solids; the grid is bounded by the SDF sample limit, so a very
fine `remeshCells` is an error. The decimator will not open non-manifold edges, so a thin shell or an open mesh may stay above
the budget; the report says so and `remesh` helps. Skins and animations of the source are not read. `gameReady` (LODs, collider)
is not written for you: add it with `model.game_ready` when the model is final.

## New topology with the original's detail: `model.retopo`

A sculpt, a scan or a generated mesh has its shape in hundreds of thousands of small triangles. `model.retopo` remakes it
as a light mesh of quads with its own uvs and bakes the detail of the original onto it:

```
factoria call model.retopo '{"path":"assets/models/statue.glb","faces":4000}'
```

`path` is a `.glb`, a `.gltf` or a model document. It writes `<name>_retopo.model.json` (a `mesh` node and the materials),
`<name>_retopo.mesh.glb` (the new mesh), the maps as `<name>_retopo_*.png`, and bakes `<name>_retopo.glb` like any
document. `out` chooses the document. The source is never changed. In the editor: right-click a `.glb`, `.gltf` or
`.model.json` in the Project panel, **Retopologise...**. A source outside `assets/` needs `out`.

| Argument | What it does |
|---|---|
| `faces` | Faces wanted, about (required): 2000 suits a prop, 8000 to 20000 a character. |
| `symmetry` | `x`, `y` or `z`: rebuilds the half on the positive side of that plane through the origin and mirrors it. |
| `keepHard` | Edges sharper than this many degrees stay edges (default 40; 180 keeps none). Beside a sliver or a very small triangle the angle is measured over the surface round the edge, a quarter of a face of the result wide, so the noise of a dense `sdf` or a scan is not read as creases. A meshed `sdf` rounds a crease that does not follow its grid over about a `voxelSize`; such a crease may come out rounded, without an edge. |
| `uv` | `hidden` (default: seams out of sight), `unwrap` (xatlas) or `none` (no uvs, only with `bake: false`). |
| `bake` | `true` (default), `false`, or `{size, cage, aoSamples, color}`. |
| `overwrite` | Replaces outputs that exist. |

**Maps.** The bake writes the normal and occlusion maps and, when the original has them, colour with alpha,
metallic-roughness and emissive. The original's own normal map is part of the baked one. `color: false` leaves only normal
and occlusion. With `bake: false` the new mesh keeps the material factors and none of the pictures, which were made for the
old uvs. Without a colour map (either way), a material cut out or see-through by the alpha of its colour picture becomes
opaque, and the report warns. The new files are recorded as AI-made when the source or anything it was read from is, with
their licenses and authors. Colours are composed for the `colorSpace` of the main scene. A bake in which more than a tenth of the
texels would be shared by two triangles is refused, and nothing is written.

**Running it again.** The same call replaces the files it wrote while nobody has changed them, so `assets.regenerate`
works after the source changes. Any other existing output stops the call, before anything is written, unless `overwrite`
is true. A model document with textures must be baked (`model.bake`) before it can be the source.

**The report** has the faces, triangles and vertices before and after, the share of quads, the largest and mean distance
to the original, the uv charts and how much of the seam is in sight, the bake's coverage (`texels`, `missed`, `cage`) and
`warnings` in words. The quads are stored as pairs of triangles, marked with `"quads": true` in the primitive's extras,
and a document that is a single `mesh` node keeps the mark when it is baked. Part names are kept, so `rig.fit` fits a
skeleton to the result.

**Limits.** Skinned, animated and morphed sources are refused: retopologise the mesh first, then rig it. The new mesh is
not an artist's edge flow: joints that must bend well may want loops placed by hand. Thin sheets and features smaller than
a face are rounded off; ask for more `faces`.

## Foliage cards cut to the picture: `foliage.cut_cards`

A leaf or grass card is a quad whose texture is mostly transparent: the GPU shades the whole quad before the alpha test drops the
corners. `foliage.cut_cards {path, budget, alpha, strips, dryRun}` rewrites a `.glb` so each such card is a polygon of at most
`budget` vertices that covers every texel with alpha >= `alpha` (no visible texel is lost) and reports the texels saved per card
and in total. `strips: true` cuts a tall plant in bands. A `*.model.json` is not edited: its leaf cards take the field
`cut: {budget, alpha}` (`leaves.cut` of the `tree` op, which arrives in a later release) that the bake reads with the same cutter.
Details, limits and the result: docs/BIG_WORLDS_TERRAIN.md, "Cards cut to the picture".

```
factoria call foliage.cut_cards '{"path":"assets/models/fern.glb","budget":12,"strips":true}'
```

## Impostor cards cut to the silhouette: `model.bake_impostor {cutBudget}`

The impostor of a far tree or rock is a card with its picture (docs/BIG_WORLDS_LOD.md, "Impostors"). A round tree fills about
half of its square, so the bake also cuts a polygon around each frame's picture: `cutBudget` (4 to 32 vertices, default 8, 0 = no
polygon) is written to `<name>.impostor.json` as `cutBudget` and `cut`, and the renderer draws the card as the polygon that holds all
of them, so the GPU skips the transparent corners. The picture is the same; a card the polygon does not suit (a rolled camera, a
mirrored entity, a model far from the middle of a wide view, a hemi atlas seen from below, a camera near the vertical) keeps the whole quad, and an older `.impostor.json`
with no `cut` draws the quad too. Bake again to add the polygons to an old atlas:

```
factoria call model.bake_impostor '{"model":"assets/models/tree.glb","views":8,"resolution":1024,"cutBudget":8,"overwrite":true}'
```
