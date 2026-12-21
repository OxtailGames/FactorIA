# Assets: a voxel model as a sprite stack

[Assets](../ASSETS.md) > Assets: a voxel model as a sprite stack

### Voxels to a SpriteStack: assets.bake_stack

A `SpriteStack` ([Rendering passes, Sprite stacks](../rendering/RENDERING_PASSES.md)) draws a sheet of slices as a pseudo-3D object seen from above.
`assets.bake_stack` makes that sheet from a voxel document ([Modeling voxels](../modeling/MODELING_VOXELS.md)) or from a glTF model. It needs no
GPU: the pixels are read from the voxels, so the same input gives the same bytes on every machine.

```
assets.bake_stack {"voxel":"assets/voxels/crate.voxel.json","normals":true,"prefab":true,"pixelsPerUnit":16}
assets.bake_stack {"model":"assets/models/tree.glb","slices":24,"cellSize":2,"out":"assets/sprites/tree.stack.png"}
```

| Field | Meaning |
|---|---|
| `voxel` / `model` | Exactly one. `voxel`: a `.voxel.json` (its visible layers of `frame`, flattened). `model`: a `.glb` or `.gltf`, voxelized `slices` cells high with its colours and textures (the same voxelizer as `voxel.from_model`). |
| `slices` | A model: how many cells high it is voxelized, 1 to 256 (default 16). A voxel document: leave it out; it has one slice per voxel of height (at most 256), and a different number is an error. |
| `columns` | Cells per row of the sheet. Default: as many as fit a row of 4096 pixels, at most all the slices. A larger number is clipped to the slice count, with a warning. |
| `cellSize` | Pixels per voxel side, 1 (default) to 16, scaled with nearest neighbour. |
| `frame` | The animation frame of the document to bake (default 0). Ignored, with a warning, for a `model`. |
| `normals` | Also write the normal sheet `<out without .png>_n.png`. |
| `out` | The sheet, under `assets/`. Default `assets/sprites/<name>.stack.png`. |
| `prefab` | `true` or `{collider, out}`: also write `<out without .png>.prefab.json`. |
| `pixelsPerUnit` | Prefab only: sheet pixels per world unit (default 1: a texel is one unit, as a `SpriteStack` with no `size`). |
| `dryRun`, `overwrite` | `dryRun` reports the sheet and writes nothing; an existing file is replaced only with `overwrite`. |
| `ai`, `author`, `license` | The provenance record, as for `assets.bake_directions`. |

**The sheet.** Slice `k` is the layer `y = k` of the document (slice 0 is the bottom one) and is cell `k` of the sheet: `columns` cells per row,
left to right and then top to bottom, `ceil(slices / columns)` rows. A cell is `sizeX x sizeZ` voxels times `cellSize`. The view is from ABOVE:
voxel x runs to the right of the picture and voxel z runs DOWN it, so +Z (the side of a model that faces the viewer, "south" in
`assets.bake_directions`) is the bottom row of each cell. A pixel is the palette colour of the voxel with its own alpha; an empty voxel is
transparent. The sheet is at most 16384 pixels on a side and 16 million pixels (`/cellSize` says what to lower).

**The normal sheet.** The same layout, tangent space like `Sprite.normalMap`: R, G, B are x, y, z of a unit normal as
`round((v * 0.5 + 0.5) * 255)`, with +x to the right, +y UP the picture (toward voxel -z) and +z toward the viewer; use it with
`SpriteStack.normalMap` and `lit: true`. The normal of a filled voxel is the normalized sum of its exposed faces: the top face (the voxel
above is empty, or it is the top slice) is +z, and every side face whose neighbour in the slice is empty (or past the grid) adds a unit
vector pointing away from the voxel (x, or y for the z neighbours). A voxel with no exposed face, whose faces cancel out, or an empty
one gets the flat normal (128, 128, 255), opaque.

**The prefab.** One entity with a `SpriteStack` (texture, `normalMap`, `slices`, `columns`, `lit` when there are normals, `pivot` [0.5, 0], `pixelArt`)
whose `size` is the cell in pixels divided by `pixelsPerUnit` and whose `spacing` is `cellSize / pixelsPerUnit`, so one voxel of height lifts a
slice as far as one voxel of footprint is wide. The `Collider2D` follows the footprint of the base slice (slice 0; when it is empty, of the
whole stack, with a warning), measured from the entity's position at the bottom centre of the cell: `collider` is `auto` (default: a circle for a
near-square footprint that does not fill its box, a box otherwise), `box`, `circle` or `none`.

The recipe is recorded in `assets.json` and in both PNGs, so `assets.regenerate` makes the sheet (and the normal sheet and prefab) again after
the document or model changes, and `assets.regenerate` with `stale` finds it when an input changed. The result lists `sheet` (`{path, width, height, cell, slices, columns, rows}`),
`size` in voxels, `voxelSize`, `normalMap`, `prefab`, `warnings` and `nextSteps`.
