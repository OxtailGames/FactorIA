# Mesh clusters

A dense static model (a scan, a sculpted rock, a cathedral facade) can be cut at import into **clusters** of at most 128
triangles, with simplified copies of them at every level of detail, in one file (`.fclu`). A renderer can then draw
fine clusters where the camera is near and coarse ones far away, on the same mesh, with no seam between them.

**Nothing draws these files yet.** A game looks and runs the same with or without them. What exists today is the file,
the check that says which models can have one, and the export that packs it. It is off by default.

## Turning it on

Per project, in `factoria.json`:

```json
{ "render": { "meshClusters": true } }
```

With it on, `assets.import` makes the file of each model that can have one, and an export of a desktop game packs it
beside the model as `<model>.fclu`. Web and mobile exports leave the files out.

Per model, the import setting `clusters` in `assets.json` (an entry's `import`):

| `clusters` | Meaning |
|---|---|
| `"auto"` (default) | A model that can have clusters and has 100,000 triangles or more. |
| `"on"` | Any model that can have clusters, of more than 128 triangles. `assets.import` makes its file even with `render.meshClusters` off (an export still leaves it out). |
| `"off"` | Never. |

```json
{ "assets": { "assets/models/scan.glb": { "import": { "clusters": "on" } } } }
```

Below 100,000 triangles the whole mesh and its levels of detail are cheap to draw, so `"auto"` leaves them alone. A
model of 100,000 triangles takes about 1.5 MB as clusters and a fraction of a second to build.

## Which models can have them

A still, opaque (or alpha-masked) glTF model (`.glb`, `.gltf`). The report says why a model has none, and what to
change:

| `why` | What to do |
|---|---|
| Too few triangles | Set `clusters` to `"on"` (more than 128 triangles), or leave it. |
| Skinned, morph targets, an animation moves it | These shapes change, so they are drawn as ordinary meshes. |
| Wind weights (a second colour set, `COLOR_1`) | Export without that colour set if it should not move. |
| A blended material | Make the material opaque or masked, or move the see-through surfaces to a model of their own. |
| `EXT_mesh_gpu_instancing` | Export each copy as its own node, or place the copies as entities. |
| More than 8,000,000 triangles | Split it into several models. |
| Not a glTF model | Meshes made at run time are not clustered. |

One file holds the whole model: every node's mesh, placed as the nodes place it, split by material.

## Seeing what a model gets

`assets.import` answers `details.clusters`, and `model.check` with the path of a `.glb` or `.gltf` answers the same
numbers without writing anything:

```bash
factoria call --project . model.check '{"path":"assets/models/scan.glb"}'
```

| Field | Meaning |
|---|---|
| `triangles` | Triangles of the model as its nodes place them. |
| `clusters` | Clusters of all levels together. |
| `levels` | Levels of detail. |
| `coarsestTriangles`, `rootClusters` | What is left when the model is very far away. |
| `bytes`, `pages` | Size of the file, and the 128 KB pages it is read in. |
| `file` | The file in the project's cache (only when one was written). |
| `why`, `fix` | Instead of the numbers, when there are no clusters. |

`model.check` also answers `shipped` (whether an export would pack them) and `nextSteps`. An export's report has
`meshClusters`: one row per packed file with `file`, `bytes`, `triangles`, `clusters`, `levels` and `coarsestTriangles`.

## The cache

The files live in `.factoria/cache/clusters/`, one per model path. A file is used again while the model's bytes (and
those of its `.bin` buffers), the builder and the file format are the same; otherwise it is made again and replaced. A
damaged file is made again too. The cache can be deleted at any time.

## What is kept and how exactly

| Data | Stored as | Worst error |
|---|---|---|
| Position | A grid shared by the whole model, so neighbouring clusters meet exactly. Its step is a power of two: the finest that spans the model in 65,535 steps. Where that step would be over a millimetre, it is about a millimetre instead, or the finest that spans the model in 1,048,575 steps. | 0.87 of a step (half a step per axis). A model 2 m across has a step of 1/16,384 m (0.06 mm). |
| Normal | 12-bit octahedral | 0.001 (length of the difference of unit vectors) |
| Tangent | A 12-bit angle around the normal, and its side | 0.003 |
| Texture coordinates | A grid of 1/65,536, 16 bits per cluster from the cluster's own corner | 1/65,536. A cluster that spans more than one whole unit uses a coarser step: its span / 65,535. |
| Colour (`COLOR_0`) | 8 bits per channel | 1/510 |

Triangles with two corners on the same grid point have no area: they are left out, with a warning. Texture
coordinates beyond 32,767 are clamped, with a warning.

The coarser levels are simplifications. Each group of clusters stores how far it may be from the source mesh, in the
model's units, and the choice of clusters for a camera keeps that distance under a chosen number of pixels on screen.

## Numbers

A closed mesh of 1,000,000 triangles (an Apple M5, Release build): built in 2.2 s with about 400 MB of memory, 14.8
bytes per source triangle on disk with all levels, 98 triangles at its coarsest level, and one page decoded on one
thread in about 0.25 ms.

The file is built while `assets.import` runs, so the command (and the editor, if it was asked there) waits for it: the
2 seconds above for a million triangles, once per version of the model.

The format, the invariants and the limits are in a [design page](../design/ARCHITECTURE_MESH_CLUSTERS.md) (repository
only, not in the binary).
