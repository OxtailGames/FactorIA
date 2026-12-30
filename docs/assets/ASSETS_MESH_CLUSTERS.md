# Mesh clusters

A dense static model (a scan, a sculpted rock, a cathedral facade) can be cut at import into **clusters** of at most 128
triangles, with simplified copies of them at every level of detail, in one file (`.fclu`). A renderer can then draw
fine clusters where the camera is near and coarse ones far away, on the same mesh, with no seam between them.

It is off by default, and a game that does not turn it on runs exactly as before.

## Turning it on

Per project, in `factoria.json`:

```json
{ "render": { "gpuDriven": true, "meshClusters": true } }
```

With `meshClusters` on, `assets.import` makes the file of each model that can have one, and an export of a desktop game
packs it beside the model as `<model>.fclu`. Web and mobile exports leave the files out, except those a collider uses
("Colliding with a coarser mesh"). Drawing the clusters also needs
`gpuDriven`, and a GPU with compute shaders and indirect draws (`render.supports meshClusters`). On OpenGL the driver
must also bind 11 storage buffers in a shader stage (OpenGL 4.3 only promises 8).

| Setting of `render` | Meaning |
|---|---|
| `meshClusters` (false) | Make, ship and draw the clusters. |
| `meshClusterError` (1) | How far, in pixels, the drawn surface may be from the model. Above 0, at most 64. 2 draws fewer triangles; 0.5 draws more. In a shadow map the same number counts in the map's texels. |
| `meshClusterRayDetail` (0.05) | The share of a model's triangles that ray tracing traces at most, 0.001 to 1 (the whole mesh). |
| `meshClusterBudget` (512; 256 on Android and iOS) | Megabytes of GPU memory the clusters of all models take at most, 16 to 2047. See [Memory and streaming](#memory-and-streaming). |

Per model, the import setting `clusters` in `assets.json` (an entry's `import`):

| `clusters` | Meaning |
|---|---|
| `"auto"` (default) | A model that can have clusters and has 100,000 triangles or more. |
| `"on"` | Any model that can have clusters, of more than 128 triangles. `assets.import` makes its file even with `render.meshClusters` off (an export then packs it only for a collider that uses it). |
| `"off"` | Never. |

```json
{ "assets": { "assets/models/scan.glb": { "import": { "clusters": "on" } } } }
```

Below 100,000 triangles the whole mesh and its levels of detail are cheap to draw, so `"auto"` leaves them alone. A
model of 100,000 triangles takes about 1.5 MB as clusters and a fraction of a second to build.

## Which models can have them

An opaque (or alpha-masked) glTF model (`.glb`, `.gltf`), still or skinned. The report says why a model has none, and what to
change:

| `why` | What to do |
|---|---|
| Too few triangles | Set `clusters` to `"on"` (more than 128 triangles), or leave it. |
| Morph targets, an animation moves a node | These shapes change, so they are drawn as ordinary meshes. |
| Skinned with more than four joints per vertex, or more than 512 joints | Export with four weights per vertex, or split the rig. |
| A blended material | Make the material opaque or masked, or move the see-through surfaces to a model of their own. |
| `EXT_mesh_gpu_instancing` | Export each copy as its own node, or place the copies as entities. |
| More than 8,000,000 triangles | Split it into several models. |
| Not a glTF model | Meshes made at run time are not clustered. |

One file holds the whole model: every node's mesh, placed as the nodes place it, split by material.

A plant with wind weights (a second colour set, `COLOR_1`, [OUTDOORS.md](../OUTDOORS.md), "Three levels of wind for
plants") can have clusters too: it sways as it does when drawn whole. Its file holds the weights, so a model that uses
`COLOR_1` for something else is better exported without that set.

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

## Colliding with a coarser mesh

A dense model makes a dense mesh or convex collider. `Collider3D.meshError` (metres of the model, before the entity's
scale; 0, the default, collides with the source mesh) takes instead the cut of the model's clusters that stays that near
to the source, with no crack between clusters:

```json
{"Collider3D": {"shape": "mesh", "mesh": "assets/rock.glb", "meshError": 0.05}}
```

The cut is made on the CPU from the cluster file, so a simulation gives the same result on every platform. It does not
depend on the camera, `render.meshClusters` drawing or the GPU. The import setting `clusters` is about drawing: a
`meshError` cuts its mesh whatever it says, `"off"` included.

In a project, when the cache has no file for the model as it is, the collider's load makes it (once, with a log line),
so the project and its export collide with the same triangles. The making happens inside that load and a very dense
model can stop the project for seconds that first time; an import with `clusters` on makes the file beforehand. An
export packs the file of every model that a scene or a prefab gives a `meshError`, web and mobile ones included; a
`meshError` that only a script sets has its file only where the export packs it anyway (a desktop export with
`render.meshClusters` on). An exported game makes no file. When the cut cannot be made (a model that cannot have
clusters, a package without the file, a damaged file), the source mesh collides and a warning says why.

## The cache

The files live in `.factoria/cache/clusters/`, one per model path. A file is used again while the model's bytes (and
those of its `.bin` buffers), the builder and the file format are the same; otherwise it is made again and replaced. A
damaged file is made again too. The cache can be deleted at any time.

A mesh with a height map (`MeshRenderer.displacementMap`) has cluster files of its own, one per pair of mesh and
settings: [Displacement maps](ASSETS_DISPLACEMENT.md).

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
model's units, and the choice of clusters for a camera keeps that distance under `meshClusterError` pixels on screen.

## How it is drawn

Every frame a compute shader picks, for each entity of a clustered model and for each view (the camera and each shadow
map), the clusters whose error is small enough there, and leaves out those outside the view, facing away (one-sided
materials) or behind the depth of this frame (with occlusion culling on the GPU). One indirect draw per material and
pass draws what is left. A shadow is never coarser than what the camera would draw at that distance, so a surface does
not stripe or lose its shadow.

An entity is drawn as clusters when the GPU-driven path takes it
([ARCHITECTURE_RENDERING_GPU_DRIVEN.md](../design/ARCHITECTURE_RENDERING_GPU_DRIVEN.md), repository only) and its
model has a cluster file that is on the GPU. Everything else is drawn as before, in the same frame:

| Drawn whole | Why |
|---|---|
| The plants of a `Foliage` component | Each field's lists are its own, which the cluster pass does not read. |
| Blended, `transmission` or `subsurface` materials | Drawn in order, or in a pass of their own. |
| A custom material of any kind (`MeshRenderer.material`, or `materials` per slot), with or without a `vertex()` | A custom material has no cluster variant of its programs. A glTF material's own alpha mask is drawn as clusters. |
| One node of a file (`model.glb#node`), or `instances` | The cluster file is of the whole model, placed once per entity. Use the whole file, or export the node as a model of its own. |
| Morphed, runtime and procedural meshes, billboards, canvases, impostors | Their vertices change, or are not in the file. |
| A skinned model with no `Animator`, or with the wind channel | The GPU-driven path leaves it to the ordinary draw. |
| `Shells`, `Crowd`, highlighted or flashing entities, `inGroundTexture`, `groundBlend`, render-target and virtual textures | Drawn apart, or with values per mesh. |
| An entity with `lods` and `lodCrossFade` above 0, or with four or more `lods` | It asked for its own levels, so it keeps them. |
| A scene with a `LodGroup`, `ReflectionProbe`, `RealtimeGI`, `ProbeVolume`, lightmaps or baked probes, virtual shadow maps, virtual textures or a headset; a render debug view other than `clusters`, `clusterLevels`, `clusterTiles`, `clusterStreaming`, `overdraw`, `cost` and `uvDensity`; a camera with a tag mask | The whole scene keeps the CPU path, so nothing is drawn as clusters. |

**Shading once a pixel.** The engine can first draw which triangle each pixel of the camera shows and then run the
material once a pixel, so overlapping clustered meshes stop paying for the layers behind. The picture is the same within
rounding. `render.clusterVisibility` is `"auto"` by default, which does it where it was measured to be faster: on a Mac
(Metal). `"on"` does it on every graphics backend that draws clusters and can build it (compute shaders and indirect
draws: never GLES3 or WebGL2); it has not been measured there. `"off"` shades fragments as they come. Alpha-masked
materials, MSAA, split screen and the other cases of the
[design page](../design/ARCHITECTURE_MESH_CLUSTERS.md#the-visibility-buffer) (repository only, not in the binary) are
shaded as the fragments come either way. `render.supports` says what this machine does. The `overdraw` debug view shows
the layers a scene has, and `cost` how much shading they are: with the visibility buffer a clustered mesh it shades once
adds one fragment a pixel, not one a layer.

**Ray tracing** (`render.rayTracing`) traces a clustered model as a coarser cut of its own clusters, so its
acceleration structure takes a fraction of the memory and of the build time: at most `meshClusterRayDetail` of the
triangles, never under 20,000 and never more than 0.05 of the model's units off (5 cm for a model in metres). Hits keep
the model's materials. Rays start as far off the drawn surface as the cut may lie from it (2 cm at least, 10 cm at
most), so a contact shadow thinner than that is lost; set 1 to trace the whole mesh where that shows. The path tracer
(`render.pathTracer`) and lightmapped entities always trace the whole mesh, as does an entity scaled so much that the
cut could be more than 10 cm off. It does not need `gpuDriven`. The coarse cut is made in the background: a model
traced for the first time shows in ray-traced effects a few frames after it is drawn. A plant with wind weights is
traced at rest: its ray-traced shadow and reflection do not sway.

**`lods` and clusters.** The clusters are the levels of detail: on an entity drawn as clusters, its `lods` are not used.

## Memory and streaming

A model's file is cut into pages. Its coarsest pages (the roots) are on the GPU whenever the model is drawn; the others
come in as the views need them and leave when something else needs the room, so a scene may hold far more geometry than
`meshClusterBudget`. While a page is on its way the surface is drawn one level coarser: no hole and no crack. Pages are
read and decoded on worker threads, one at a time from the file, and at most 2 MB a frame are copied to the GPU. A camera
that stands still ends with nothing loading and nothing leaving. A capture or a `play.snapshot` waits for the pages of its
view, so it is the same whatever was drawn before; when the view does not fit the budget it holds the most important ones.

- Until a model's roots are up, it is drawn whole. If its file cannot be used (missing, damaged, made from other materials
  or another size of model) the mesh stays whole and one warning says why and what to do; a file that `assets.import`
  makes later is picked up by itself. A page found damaged while the game runs leaves its model as detailed as it is then.
- A model whose roots do not fit beside those in use is drawn whole until there is room. The warning says to raise
  `meshClusterBudget` or use fewer clustered models at once.
- A model nothing draws any more leaves after a while, sooner when another needs the room. A model changed on disk is
  drawn whole until its new clusters are up.
- In a package only `<model>.fclu` is read, a piece at a time (from a folder or a `.fapak`), so a package without it, as
  web and mobile exports are, draws the mesh whole and says nothing.

`game.render_stats` answers in `meshClusters`: `budgetBytes`, `residentBytes`, `pages`, `residentPages`, `wantedPages`
(past the roots), `missingPages` (wanted and not there yet), `refusedPages` (wanted and left out because the budget is
full), `loads` and `evictions` (of the last 60 frames). The `clusterStreaming` view of `render.debug_view` paints a
cluster green, or red where finer ones are wanted and not resident. If it stays red, raise the budget or
`meshClusterError`.

**Limits.** Up to 32 materials and 32 levels per model. One list of chosen clusters (a material of a mesh, in a view)
holds 262,144, and all the lists of a frame share 4,194,304 entries, the camera's before the shadow maps'. A view that
wants more than its list draws that mesh with its coarsest clusters in that frame (no hole) and uses a larger error
until the list fits again. `game.render_stats` counts these as `fallbacks`.

**Seeing it.** `game.render_stats` has `meshClusters {instances, clustersTested, clustersDrawn, triangles, bytes,
fallbacks}` while clusters are drawn (read back from the GPU a few frames later). `render.debug_view` with `clusters` or
`clusterLevels` paints each cluster, or each level, in a colour of its own. While the visibility buffer draws,
`meshClusters.visibility {materialsResolved, tiles, tileFallbacks, bytes}` says how much it resolved, and the
`clusterTiles` view paints each resolved material with its 8 x 8 tiles.

## Numbers

A closed mesh of 1,000,000 triangles (an Apple M5, Release build): built in 2.2 s with about 400 MB of memory, 14.8
bytes per source triangle on disk with all levels, 98 triangles at its coarsest level, and one page decoded on one
thread in about 0.25 ms.

The file is built while `assets.import` runs, so the command (and the editor, if it was asked there) waits for it: the
2 seconds above for a million triangles, once per version of the model.

The format, the invariants and the limits are in a [design page](../design/ARCHITECTURE_MESH_CLUSTERS.md) (repository
only, not in the binary).
