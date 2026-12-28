# FactorIA Architecture: mesh clusters

A part of [ARCHITECTURE.md](ARCHITECTURE.md). The user's page is
[docs/assets/ASSETS_MESH_CLUSTERS.md](../assets/ASSETS_MESH_CLUSTERS.md).

A dense static mesh becomes a hierarchy of small triangle clusters, written to a file of fixed-size pages. The builder
and the file are CPU work in `engine/scene`; `engine/render` draws them ("Drawing" below). The code of the first part:

| File | What it holds |
|---|---|
| `mesh_clusters.h` | The hierarchy in memory, the builder, the quantisation and `choose_clusters`. |
| `mesh_cluster_file.h` | The `.fclu` file: writer, checked reader, `decode_cluster`. |
| `mesh_cluster_model.h` | A glTF model's clusters: who can have them, the builder's input and the project cache. |

`tools/common` reports them (`assets_clusters.h`: `assets.import`, `model.check`) and packs them (`export_clusters.cpp`).

## The builder

`build(source)` takes positions, normals, optional tangents, two texture coordinates and colours, and triangles split
into parts (one per material).

1. Every vertex goes onto one grid for the whole mesh. Equal vertices merge; triangles with two corners on one grid point
   are dropped. A position on an edge that one triangle uses, or that does not pair up, is on the source's boundary.
2. Each part is cut into clusters of at most 128 triangles and 128 vertices. A cluster never holds two materials.
3. A level: neighbouring clusters are grouped (16 aimed at, 24 at most), positions that two groups share are locked, and
   each group is simplified to half its triangles on its own, then cut into clusters again. The result is kept when it has
   at most 85 % of the triangles, every triangle is of one material, and its edges match the group's: an edge may only
   differ along the source's own boundary, away from what another group shares. A second attempt allows collapses across
   seams, with material borders and texture seams protected. A group that fails waits and is grouped with other
   neighbours at the next level (`refusedGroups` counts the attempts the edge test rejected).
4. This repeats until one cluster is left or no group got smaller. What has no parent is a root.

The clusters of a level are clustered and simplified as jobs; results are taken in order, so the thread count does not
show in them.

## Invariants

- **Closed cuts.** Any cut `choose_clusters` returns has no open edge that the source did not have: group borders are
  locked, and a simplification that would change the group's edges is refused.
- **Monotone error and spheres.** A group's `error` is at least that of every group below it plus what its own step
  added, and its sphere encloses theirs. So "the error on screen is small enough" is monotone along every path, and
  `cluster.group small enough and cluster.parent not` picks each piece of surface exactly once, with no traversal.
- **The stated error covers the distance.** A step's error is the larger of the simplifier's own and the distance
  measured both ways between the group before and after (vertices, edge middles and triangle centres). The test allows
  10 % and one grid step over the stated value, since the distance is sampled.
- **Shared grid.** Positions are integers on one grid with a power-of-two step, so two clusters that share a vertex
  decode it to the same bits.
- **Same bytes everywhere.** The same input gives the same file on any number of threads and on any platform (the build
  turns floating-point contraction off; a stored hash in the tests catches a difference).

A cut is chosen for a `View` (eye in the mesh's space, pixels per unit at distance 1, near distance): a group is small
enough when `error * pixelsPerUnit <= pixelError * max(distance to its sphere, near)`.

The triangle codec keeps the order and the winding of triangles but may rotate the corners of one; nothing may depend on
which corner comes first.

## The file

Little-endian. Version `kFileVersion` (1).

| Part | Content |
|---|---|
| Header, 160 bytes | `FCLU`, version, header plus table bytes, page size, attribute flags, counts (parts, groups, clusters, pages, resident pages, levels, page links), source and coarsest triangles, grid (origin, position step, uv step), bounds, bytes of the names, key (32 bytes), hash of the tables, hash of the header before this field. |
| Tables | Parts (material, flags, triangles, name), groups (sphere, error, level), clusters (part, group, parent, page, slot, triangle and vertex counts, normal cone, sphere), page directory (bytes, clusters, hash, links), the links. |
| Pages, from the next multiple of 16 | 128 KB each; only the last may be shorter. |

A page starts with `FCPG`, its number, its cluster count and its size, then one offset per cluster and the cluster
blocks. A block is a 36-byte header (cluster, counts, the texture coordinate bases and shifts, stream sizes) and two
compressed streams: the vertices (meshoptimizer's vertex codec) and the triangles (its meshlet codec). A vertex is, in
32-bit words: position x, y, z, the octahedral normal, then as the flags say the tangent, uv0, uv1 and the colour.

Packing: the clusters that one group replaces are in one page, so that they can be swapped for their parents at once.
Roots come first (in groups of at most 16), so the first `residentPages` pages hold everything a far view needs and can
stay loaded. Then coarser levels before finer ones, each in Morton order of its place, first fit among the last four open
pages. Each page's directory entry lists the pages that hold the clusters replacing its own (`parents`) and the ones its
clusters replace (`children`). A page decodes with the tables and its own bytes, nothing else.

**Page size.** 128 KB holds about 8,700 triangles. A group of 24 clusters with every attribute and incompressible data
takes about 110 KB, so a smaller page could not promise to hold a whole group.

## The reader

`read_cluster_info` reads the header, then the tables, and `read_cluster_page` one page, all through a
`(offset, size)` reader: `fs::read_range`, a package entry or memory. Every count is checked against the file's size
before anything is allocated (tables are at most 256 MB), then every index, range and number, and the three hashes. A
damaged file gives a message that names it; it never gives a crash. The fuzz target is `tools/fuzz/targets/clusters.cpp`.

## The model's file and its cache

`cluster_model` puts every node's mesh of a glTF model into one source (nodes' transforms applied, mirrored nodes
rewound, one part per material). What cannot be a still opaque mesh is refused from the JSON alone, before a buffer is
loaded. The cache is `.factoria/cache/clusters/<hash of the model's path>.fclu`; its key is the SHA-256 of the file
format, builder and page size numbers and of every byte of the model and its external buffers. A hit reads the file and
checks every page. The builder runs on the calling thread and the job workers, and stops when the command is cancelled.

An export packs the file as `<model>.fclu`, cut from the project's model: the mesh step (quantisation) changes the model
that ships, not its clusters, so a shipped model's bytes do not give the file's key.

## Limits and measures

| Limit | Value |
|---|---|
| Triangles of one model | 8,000,000, and the project's `importLimits` |
| Triangles and vertices of a cluster | 128 |
| Clusters of a group | 24 |
| Coordinates | within 10,000 km |

A closed mesh of 1,000,000 triangles, Release, Apple M5: built in 2.2 s, 400 MB at the peak, 15,943 clusters in 15
levels, one root of 98 triangles, 14.8 bytes per source triangle, 108 pages; one page decodes on one thread in 0.25 ms
at the median and 0.3 ms at worst. `FA_CLUSTER_MEASURE=1000` with the cases `mesh clusters: measure` and
`mesh cluster file: measure` of `fa_test_scene` prints these.

## Drawing

`render.meshClusters` with `render.gpuDriven`. Code: `engine/render/src/renderer_clusters.{h,cpp}` (the store and the
compute passes), `renderer_gpu_scene.cpp` (which instances, which lists), `shaders/cluster_cull.glsl` and
`shaders/mesh_cluster.glsl`. Which entities are eligible is written on the user's page.

**The store.** `ClusterStore` finds a model's file (the project cache, or the package entry `<model>.fclu`) and, on a job
worker, reads it, decodes every page and packs one buffer of 32-bit words: header, parts, levels, root clusters, 12 words
a cluster (sorted by level, stable in file order), 5 a group, the vertices and one word a triangle. The main thread only
copies it, `kClusterUploadBytes` (4 MiB) a frame. A vertex is 3 floats of position, the normal and the tangent in an
octahedral word each, 2 floats of UV and an RGBA8 colour. The second UV set is not uploaded: the GPU-driven path takes
no material that reads it. The bounds and the materials of the file are compared with the loaded mesh, so a file of
another version of the model is refused. A cluster part is bound to the first `SubMesh` of its material; the others of
that material draw nothing, since their geometry is in the part. Every model has a buffer of its own, under one budget
(`kClusterBudgetBytes`, 512 MiB); a shared pool of pages comes with streaming.

**What stays.** An entry belongs to one loaded mesh (its address and `geometryVersion`): another mesh of the same path, or
an edit, drops it and reads again, and the mesh is drawn whole until the new buffer is complete, so no frame reads old
tables with new pages. A reload of anything else drops nothing. A model nobody draws leaves after `kClusterKeepBuilds`
(120) builds of the scene, or after `kClusterInFlightBuilds` (the frames that may still read it) when another needs the
room. A model refused for the budget is asked again once it fits, and one whose cluster file was missing, damaged or
stale when the file in the cache changes (looked at every 30 builds). `clear_asset_cache` empties the store, and
`Renderer::clusters_loading` / `wait_clusters_loaded` let a capture wait for it (`Engine`, at most 200 rounds). In a
package, and on web and mobile, only `<model>.fclu` is read: without it nothing is loaded and nothing is said.

**What can draw them.** `cluster_storage_bindings` (`render_features.h`) is the storage buffers a shader stage must bind:
8, and on OpenGL the highest slot the programs name plus one (11), because sokol checks the slot there. The same function
decides the use and the `meshClusters` row of `render.supports`, and nothing is read on a driver that falls short.

**The cut.** After `gpu_cull.glsl`, for every list of instances it made for a clustered mesh:

1. `cluster_expand`, one thread per instance, appends runs of 64 clusters of the levels the instance can take (a level is
   skipped when every group that replaces it is small enough even at the near side, or none that made it is even at the
   far side).
2. `cluster_cull`, one thread per cluster of a run: the rule of `choose_clusters` (`group` small enough, `parent` not),
   then the normal cone, the frustum, the range of a local light and the depth pyramid. Survivors go to the list of their
   part as (instance, cluster).
3. `cluster_finish` writes the arguments of the next dispatch and one indirect draw per part.

The eye stays in world space and the spheres come to it: the radius and the error use an upper bound of the largest
stretch of the instance's matrix (the largest row sum of its columns' products: exact while the columns are orthogonal,
above it for a sheared instance, a rotated child of a parent scaled unevenly), and the normal cone is not tested on a
sheared instance or on one whose axes differ by more than 0.1 %. A mirrored instance
needs no rule of its own: its matrix mirrors the cone's axis with the normals, and the draw turns the front face. The
near distance is the camera's near plane. A shadow view has pixels of its own (texels of the map) and also keeps the
camera's error, so a caster is never coarser than its receiver.

**Full lists.** A list holds `kClusterListCap` (2^18) entries. When one does not fit, the draw of that part is made of
the root clusters of every instance (the vertex stage reads them from the roots table: nothing is missing), and the
pixel error grows by half, up to 16 times, until the lists fit; it comes back by 2 % a frame, and only while every list
that could overflow is under a quarter full. The lists of a frame share `kListEntries` (4,194,304) and their runs
`kRunEntries` (as many); `share_lists` serves the camera first (it never gets less than three quarters of them when it
wants that much), so many shadow maps do not shrink its list. The counters come back by an asynchronous read.

**Drawing.** The programs pull their vertices: the index buffer holds 0 to 383 and a cluster of fewer than 128 triangles
repeats its last corner (degenerate triangles). They are programs of their own, made of the cluster vertex stage and the
fragment stage of the mesh program (or of the clip programs), so the plain meshes' programs do not change. One indirect
draw per part and pass: depth prepass, G-buffer, main and each shadow map. Motion vectors come from the previous matrix
of the GPU scene's records.

**Cached shadow pages.** Virtual shadow maps keep a scene on the CPU path, so no cached page holds clusters today. When
they do, a page's key will need what picks the cut: the model's cluster buffer (a reload changes it), the pixel error,
the texels per unit of the page's level, and the camera distance bound (the cut of a caster changes when the camera
moves closer), rounded to steps so that a still camera keeps its pages.

## The visibility buffer

`render.clusterVisibility` (`auto`, `on`, `off`). Code: `engine/render/src/renderer_visbuf.{h,cpp}`,
`shaders/mesh_visbuf.glsl`, `Impl::draw_visibility` and `Impl::resolve_visibility` (`renderer_draw.cpp`). It changes how
the camera's opaque clusters are shaded in the main pass, and nothing else: the culling, the depth prepass, the shadow
maps and the images made from the prepass (normals, motion vectors, the thin G-buffer, so SSR, SSAO, GI, motion blur,
TAA and decals) are drawn as above. The forward draw shades every fragment that passes the depth test, so a pixel covered
by several layers can run the material several times; here it runs once.

**Where it runs** (`render_features.h`). `cluster_visibility_supported` decides what `on` can do, and what the
`clusterVisibility` row of `render.supports` says: every backend that draws clusters (Metal, iOS and its simulator
included, Vulkan, Direct3D 11 and 12, OpenGL 4.3), since the resolve needs compute shaders, indirect draws and four
storage buffers in the fragment stage. OpenGL may offer none there (`GL_MAX_FRAGMENT_SHADER_STORAGE_BLOCKS` of 0); the
clusters then draw forward. `cluster_visibility_measured` decides what `auto` does: on for Metal on macOS only, where it
was measured; elsewhere `auto` leaves it off until it is measured there. `on` where it is not supported draws forward and
warns once. A backend can also accept the shaders and refuse the resolve pipeline: MoltenVK on a Mac does, because
Metal's compiler gives up on the resolve as it is translated from SPIR-V. The clusters then draw forward, with one
warning. Framebuffers have their first row at NDC +1 except on OpenGL, which the resolve and the tile quads allow for.

1. **Ids.** One `R32UI` image of the camera's size, with the depth of the main pass, which the main pass then goes on
   from: `(slot + 1) << 26 | draw << 7 | triangle`, 0 where no cluster is. A *slot* is one part (material) of one batch,
   up to 32 a picture; *draw* is the instance of the part's indirect draw, so 2^19 of them a slot. The fragment stage
   only writes the id. The image and the tile list are made when a picture first needs them; an image of a size that no
   frame used for 8 frames is freed, and all of it when `render.meshClusters` or `render.clusterVisibility` go off.
2. **Tiles.** A kernel reads the image in 8 x 8 tiles and, for each slot, appends the tiles that hold it to the slot's
   share of one list (2^18 entries for all slots) and counts them in the slot's indirect draw. A tile with several
   materials is in several lists. A slot that wants more than its share is marked and draws every tile of the image:
   nothing is missing, it only costs more. Nothing is read back to decide anything; `game.render_stats` reads the counts.
3. **Resolve.** For each slot, one indirect draw of its tiles over the main pass. The fragment stage drops the pixels of
   other slots, reads the three vertices of its triangle from the cluster buffer, finds the perspective-correct weights
   of the pixel in clip space and the same weights one pixel right and down, and runs the fragment code of the engine's
   mesh program built with `FA_VIS_RESOLVE`: the inputs are variables filled from the triangle, textures are read with
   `textureGrad` and the few screen derivatives the lighting takes are the analytic ones. The lighting is not copied, and
   the other variants of the mesh program compile to the same text as before.

A slot is **not** taken, and its part is drawn forward in the same frame over the same depth, when it has an alpha mask
(its alpha is needed while rasterising, and the id pass samples no texture), writes or reads the ground or a virtual
texture, has `groundBlend`, a lightmap, the retro vertex snap or affine mapping (they move what the resolve rebuilds), is
the 33rd part, or could need more than 2^19 draws (the fallback of a full cluster list draws the root clusters of every
visible instance, and how many are visible is known on the GPU only, so the bound counts every instance its bucket of the
GPU scene can hold). Custom materials, graph materials included, blended and transmissive ones are never clusters
([the user's table](../assets/ASSETS_MESH_CLUSTERS.md#how-it-is-drawn)).

The whole camera draws forward with MSAA (an id per sample would need a resolve per sample), a viewport smaller than the
picture (split screen), both eyes in one pass, a variable shading rate, a debug view other than `clusterTiles`, and in
the captures of reflection probes and realtime GI. A camera with a render target resolves like the screen's. Headsets,
probes, realtime GI and tag masks already keep the whole scene off the GPU-driven path.

**Measured** (Apple M5, Release, 1920 x 1080, each frame waited for on the GPU, load average 5 to 8; medians of six
blocks of 60 frames a path, taken off, on, on, off). The overdraw is the one the `overdraw` debug view counts.

| Scene | Overdraw | Forward | Visibility buffer |
|---|---|---|---|
| Spheres, one layer | 1.03 | 21.7 ms | 15.0 ms |
| Spheres, three layers | 3.59 | 35.5 ms | 24.7 ms |
| Spheres, seven layers | 5.49 | 44.7 ms | 29.7 ms |
| 100 instances of a 1,000,000 triangle mesh, sun with shadows | 1.01 | 18.5 ms | 10.7 ms |

The CPU cost of the frame grows by 0.1 to 0.5 ms. The GPU memory it takes is 9.3 MB at 1920 x 1080 (the image of ids
and the tile list).

## Not done

Nothing streams the pages at run time, there is no mesh shader path, and there is no displacement.
Skinned and morphed meshes are not clustered. Collision and ray tracing geometry are the model's own.

The fixed count of 384 sequential indices gives no vertex reuse: the vertex stage runs three times a triangle. A
compacted index buffer written by a kernel reuses a cluster's vertices and was faster in a standalone Metal test, but
it needs an index buffer per view with a bound and an overflow path of its own, so it is not built. The visibility
buffer is measured and used on Metal only, and takes no alpha-masked part.
