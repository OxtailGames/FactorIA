# Modeling: voxel documents (`*.voxel.json`)

A voxel document is a small model made of cubes. Every cube ("cell") holds one palette colour, the model has named layers and
animation frames, and the whole thing lives in one JSON file, `assets/voxels/tree.voxel.json`. The `voxel.*` commands edit it,
the `VoxelVolume` component shows it in 3D and the `SpriteStack` component can show its slices as a stack of sprites. The
format is `factoria.voxel/1`; its schema is `schemas/voxel.schema.json`. Nothing here needs a GPU, a window or another program, and the same arguments
give the same file on every machine (see "Determinism").

```bash
factoria call voxel.create '{"path":"assets/voxels/tree.voxel.json","size":[16,24,16],"palette":["#5d4037","#2e7d32"]}'
factoria call voxel.box '{"path":"assets/voxels/tree.voxel.json","from":[7,0,7],"to":[8,9,8],"color":1}'
factoria call voxel.sphere '{"path":"assets/voxels/tree.voxel.json","center":[8,14,8],"radius":5,"color":2}'
factoria call voxel.info '{"path":"assets/voxels/tree.voxel.json"}'
```

Then put a `VoxelVolume` on an entity and set its `document` to that path. `project.validate` reports every `*.voxel.json` that does
not load (with the file and the JSON pointer) and every `VoxelVolume` whose `document` is missing or is not a `*.voxel.json`;
`project.graph` lists the volumes that use a document (kind `voxel`).

## The document

```json
{
  "format": "factoria.voxel/1",
  "size": [16, 24, 16],
  "voxelSize": 0.1,
  "pivot": [8, 0, 8],
  "palette": ["#5d4037", "#2e7d32", "#ffd54fcc"],
  "materials": {"3": {"emissive": 0.6}},
  "layers": [{"name": "trunk", "visible": true}, {"name": "leaves", "visible": true}],
  "frames": [{"duration": 0.1, "chunks": [[{"at": [0, 0, 0], "cells": "<base64>"}], []]}]
}
```

| Field | Meaning |
|---|---|
| `size` | Cells along x, y, z. Each 1 to 1024, at most 16 777 216 (2^24) cells in all. +Y is up. |
| `voxelSize` | World units of one cell side, 0.0001 to 1000 (default 0.1). |
| `pivot` | Where the model's origin sits, in cells (default `[0, 0, 0]`; `voxel.create` puts it in the middle of the base, `[sx/2, 0, sz/2]`). A `VoxelVolume` puts this point at its entity's origin. |
| `palette` | The colours of the indices 1, 2, 3, ... as `"#rrggbb"` or `"#rrggbbaa"`. Index 0 means "no cell" and has no entry. At most 255 entries. |
| `materials` | Per palette index (the key is the index as text, `"1"` to `"255"`): `emissive`, `roughness` (default 0.8), `metalness`, `transparency`, each 0 to 1. Only what differs from the defaults is written. |
| `layers` | 1 to 64 layers, each `{name, visible}`. A name is not empty and unique in the document. Later layers draw over earlier ones. |
| `frames` | 1 to 256 animation frames, each with a `duration` in seconds (above 0, at most 3600) and the cells of every layer. |

Limits that apply to the whole document: frames x layers x the grid's cells is at most 67 108 864 (2^26). Every limit is
checked before the memory it protects is allocated, so a hostile file cannot make a tool run out of memory.

**Cells.** Within one grid the cell (x, y, z) is at the position `x + sx * (z + sz * y)`; each cell holds a palette index 0 to 255.
The file stores a frame's layer as 32 x 32 x 32 chunks (`at` is the chunk's coordinates), only the chunks with at least one cell,
each as run-length pairs (count - 1, index) in standard base64. You never write this by hand: the commands do, and `voxel.check`
explains a chunk that does not decode. The writer is canonical, so the same cells always give the same text.

**Layers and frames.** A frame holds one grid per layer. The model you see in a frame is its visible layers drawn in order; a later
layer wins wherever it holds a cell (an index other than 0). Hide a layer by setting `"visible": false` in the file or pass
`visible` to `voxel.add_layer`. A command that edits cells takes `layer` (index or name, default 0) and `frame` (default 0); a layer
or frame that does not exist is an error that lists the valid ones, never a silent write to the wrong one.

## Commands

All of them take the document `path` (inside the project, ending in `.voxel.json`), accept `dryRun` where they write, report the JSON pointer of a
bad argument, suggest the nearest name for a mistyped layer, enum or key, and return `restore`.

| Command | What it does |
|---|---|
| `voxel.create {path, size?, voxelSize?, pivot?, palette?, overwrite?}` | A new empty document with one layer "Layer 1" and one frame. Refuses to replace a file unless `overwrite`. |
| `voxel.info {path}` | Size, voxel size, pivot, palette, layers (with filled cells), frames and the cells per palette index. Reads only. |
| `voxel.check {path}` | `{ok, errors: [{pointer, message, fix}], warnings}`: what the parser refuses, and softer problems (cells using an index with no colour, empty layers). Reads only. |
| `voxel.set {path, cells}` | Writes `[[x, y, z, color], ...]`; color 0 removes a cell. A cell outside the grid is skipped; a cell listed twice ends with the last value. |
| `voxel.box {path, from, to, color}` | Fills the box between two cells (corners in any order, both inclusive). |
| `voxel.sphere {path, center, radius, color}` | Fills the cells whose squared distance to `center` is at most radius squared. |
| `voxel.fill {path, at, color}` | Flood fill of the cells 6-connected to `at` that hold the same value (empty counts), inside the grid. |
| `voxel.extrude_face {path, cell, face, layers, sameColorOnly?}` | The face tool, see "Extruding a face". |
| `voxel.mirror {path, axis, mode?}` | `low_to_high` copies the low half over the high one, `high_to_low` the other way, `flip` swaps them. The middle plane of an odd side stays. |
| `voxel.paint {path, shape, color, ...}` | Recolours filled cells (never adds one) in a `box` (`from`, `to`), a `sphere` (`center`, `radius`) or a list of `cells`; `onlyIndex` limits it to cells that hold that index. |
| `voxel.replace_color {path, from, to}` | Every cell of index `from` in the layer and frame gets `to` (0 removes them). |
| `voxel.boolean {path, other, mode?, offset?, otherFrame?}` | `union`, `subtract` or `intersect` with another document, see "Boolean". |
| `voxel.set_palette {path, colors?, materials?}` | `colors` maps `"1"`..`"255"` to a colour, `materials` maps an index to the properties to change. |
| `voxel.add_layer {path, name?, at?, visible?}` | An empty layer in every frame; the name defaults to "Layer N". At most 64. |
| `voxel.add_frame {path, at?, copyFrom?, duration?}` | An empty frame, or a copy of `copyFrom`. At most 256. |
| `voxel.set_layer {path, layer, name?, visible?}` | Renames a layer (names stay unique) or shows or hides it; `layer` is an index or a name, one of `name` and `visible` is needed. |
| `voxel.set_frame {path, frame, duration?}` | Changes the seconds a frame shows (0.001 to 3600). |
| `voxel.remove_layer {path, layer}` | Removes a layer with its cells in every frame. The last layer cannot be removed. |
| `voxel.remove_frame {path, frame}` | Removes a frame with its cells in every layer. The last frame cannot be removed. |
| `voxel.set_info {path, voxelSize?, pivot?}` | Changes the voxel size (0.0001 to 1000) or the pivot (cells, any numbers); the cells do not move. |
| `voxel.resize {path, size, anchor?}` | New size, see "Resizing". |
| `voxel.from_heightmap {path, image, maxHeight?, color?}` | Columns raised from a picture. |
| `voxel.from_model {path, model, resolution \| voxelSize, ...}` | A new document from a glTF model. |
| `voxel.restore {path, ...}` | Puts an edit back: pass it the `restore` another command returned. |

Examples:

```bash
factoria call voxel.set '{"path":"assets/voxels/tree.voxel.json","cells":[[3,0,2,1],[3,1,2,1]]}'
factoria call voxel.mirror '{"path":"assets/voxels/tree.voxel.json","axis":"x"}'
factoria call voxel.paint '{"path":"assets/voxels/tree.voxel.json","shape":"sphere","center":[8,14,8],"radius":6,"color":3,"onlyIndex":2}'
factoria call voxel.set_palette '{"path":"assets/voxels/tree.voxel.json","colors":{"1":"#4e342e"},"materials":{"2":{"emissive":0.3}}}'
factoria call voxel.add_layer '{"path":"assets/voxels/tree.voxel.json","name":"fruit"}'
factoria call voxel.add_frame '{"path":"assets/voxels/tree.voxel.json","copyFrom":0,"duration":0.2}'
factoria call voxel.box '{"path":"assets/voxels/tree.voxel.json","layer":"fruit","frame":1,"from":[4,10,4],"to":[5,11,5],"color":3}'
```

### Extruding a face

`voxel.extrude_face {cell, face, layers}`: `cell` must be filled and its `face` (`+x`, `-x`, `+y` (default), `-y`, `+z`, `-z`, the
outward direction) must be exposed (the neighbour there is empty or outside the grid). The region is the cells connected to it in
the plane of that face that are filled and show the same face, with the same colour unless `sameColorOnly` is `false`.
`layers > 0` adds copies of the region (each cell with its own colour) on that many cells beyond it; `layers < 0` removes the region
and `|layers| - 1` more layers behind it; 0 changes nothing. The part that falls outside the grid is clipped.

### Boolean

`voxel.boolean` flattens a frame of the other document (its visible layers, drawn in order) and combines it with the target layer,
the other document's cell (0,0,0) at `offset`. `union`: its cells overwrite; `subtract`: they empty the cells under them;
`intersect`: only the cells under its cells stay. **Palette indices are copied as they are**, never matched by colour: the two
documents must share a palette (or you recolour afterwards with `voxel.replace_color`).

### Resizing

`voxel.resize {size, anchor?}` changes the size of the document and of every grid of every layer and frame (the limits above apply
to the new size). `anchor` says which side of each axis keeps its cells: `"min"` (default: the cells stay at the low end and
the new space is added or cut at the high end), `"center"` (the shift is half the change, rounded down) or `"max"`; one word for
all three axes or an object per axis, `{"y": "min", "x": "center", "z": "center"}` (the axes not named keep `"min"`). Cells that fall outside the new grid are dropped (`droppedCells` counts
them). The pivot moves with the cells (`shift` in the result is the move in cells on each axis), so the model keeps its place around its origin. The same size changes nothing.

### Heightmaps

`voxel.from_heightmap {image, maxHeight?, color?}`: pixel (x, y) of the picture is the column x with z = y, so **the top row of the
picture is z = 0** and the picture reads like a plan seen from +Y with +Z pointing down the page. The height of a column is
luminance / 255 x `maxHeight` cells (default the grid's height); the covered columns are replaced. `color` is a palette index (default 1) or
`"nearest"`, the palette colour closest to the pixel. The image must be inside the project (png, jpg, tga or bmp).

### From a glTF model

`voxel.from_model {path, model, resolution | voxelSize, solid?, maxColors?, overwrite?}` voxelises a `.glb` or `.gltf` into a NEW
document (one layer, one frame, the pivot in the middle of the base). Only glTF is read: other formats must be converted first. Give
exactly one of `resolution` (cells along the longest side) and `voxelSize` (a cell, in the model's units). The cells its triangles
touch are filled and, with `solid` (default), so is the inside (a model with holes leaks: pass `solid: false` for a shell). Colours come from vertex
colours, material colours and base-colour textures, reduced by median cut to at most `maxColors` (default 255) palette entries.
A texture file must be inside the project at a normalized relative path (a model that names `../x.png` or an absolute path is
refused); textures embedded in the `.glb` are read from the file. A texture that cannot be loaded does not stop the command: the
cells that use it take the material's base colour and the result carries `warnings` that name the texture and the reason. The result
also reports `triangles`, `colorsUsed` and `changed` (the filled cells).

### The `.vox` import

`.vox` files (the MagicaVoxel format) are imported by `assets.import` into a `<name>.voxel.json` document, which you then edit with the
commands above. The import's options and what it reports are in [Assets: importing](../assets/ASSETS_IMPORT.md).

## Undo: the `restore` contract

Every command that writes returns `restore`: a `{command, args}` call that puts the file back, a `voxel.restore` call (or, for `voxel.set_layer`,
`voxel.set_frame` and `voxel.set_info`, the same command with the old values). `factoria call` it as it is. `restore` is `null` on a `dryRun` and when nothing changed.

- A cell edit returns the list of changed cells with their previous values (`cells`, with `layer` and `frame`).
- An edit of more than 100 000 cells returns the **whole previous document** (`doc`) instead of the list.
- `voxel.resize`, `voxel.from_model`, `voxel.create` with `overwrite` return the whole previous document (`doc`). A
  command that creates a new file returns a restore that **deletes** it (`doc: null`).
- An overwrite of a file that did not parse returns its raw text, `{text}` (a corrupt file is exactly what `overwrite` is for); over
  8 MiB the text is not kept and the result says so in `restoreSkipped`.
- `voxel.remove_layer` and `voxel.remove_frame` return the whole previous document (`doc`), so a removed layer or frame comes back with its cells and
  position. `voxel.set_layer`, `voxel.set_frame` and `voxel.set_info` return a light restore, the same command with the previous values
  (name and visibility, duration, voxel size and pivot), so an editor that keeps one undo step per click holds a few bytes, not the document.
  They address the layer or frame by its index, so they hold only while the document still has the same layers and frames, which is the
  last-in-first-out undo of an editor; applied after a layer or frame was added or removed they can hit another one (a restore that
  holds the whole document, like `remove_layer`'s, has no such limit).
- A palette edit returns the previous values of the entries it named; `voxel.add_layer` and `voxel.add_frame` return `removeLayer` and
  `removeFrame`.
- A restore is the document written in the **canonical form**: when the old file was valid but written by hand or by another tool
  (other key order, other RLE splits, spaces), restoring brings back the same cells and settings, **not the same bytes**. A file the engine wrote
  itself comes back byte for byte.
- `voxel.restore` returns the restore of what it replaced, so an undo can be undone: `doc` or `text` give back the file it overwrote (`{doc}`, `{text}`,
  or `doc: null` when there was no file), `cells` the previous values of those cells, `colors`/`materials` the previous entries, and
  `removeLayer`/`removeFrame` the whole previous document (`doc`).

## Components

- **`VoxelVolume`**: the model in 3D. `document` is the project path of the `*.voxel.json` and `frame` picks the animation frame.
  `smooth` meshes it with marching cubes instead of blocks, `lodDistances` draws coarser cells from the given camera distances,
  `collision` makes it static ground (boxes per 32-cell chunk, one static mesh collider of the entity; needs Physics3D), and
  `castShadows` lets it shadow the scene. The engine meshes it in the fixed step, one chunk at a time. Scripts and games dig in it
  with the game commands `voxel.get_at`, `voxel.set_at`, `voxel.dig`, `voxel.fill_sphere` and `voxel.raycast` (`voxel.getAt`, `setAt`,
  `dig`, `fillSphere` and `raycast` in a script: [Scripting: voxel volumes](../scripting/SCRIPTING_AUDIO_WORLD.md#voxel-volumes)). The first edit copies the
  document's frame into the component (`voxels`, `sizeX/Y/Z`), and a scene saved afterwards keeps the holes; the `*.voxel.json` file is not
  changed by them. Fields and meaning:
  [Components, VoxelVolume](../COMPONENTS.md#voxelvolume) (repository only, not in the binary; `docs.components` serves it).
- **`SpriteStack`**: a sheet of slices drawn as a stack of sprites that looks solid when it turns. Its fields:
  [Components, SpriteStack](../COMPONENTS.md#spritestack) (repository only, not in the binary; `docs.components` serves it).
  `assets.bake_stack` is the way from a voxel document (or a model) to its sheet: [Assets: a voxel model as a sprite
  stack](../assets/ASSETS_BAKE_STACK.md).

## Determinism

Nothing here reads a clock, a random number generator or the machine: the same document and arguments give the same cells, the same
palette and the same bytes on every platform. Floats in the file (`voxelSize`, `pivot`,
durations, material values) are written so that they read back as exactly the same number.
