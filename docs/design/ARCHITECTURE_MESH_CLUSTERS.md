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

`build(source)` takes positions, normals, optional tangents, two texture coordinates, colours and wind weights (a second
colour set, `COLOR_1`: trunk, branch, leaf, branch phase), and triangles split into parts (one per material).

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

**Wind weights** stay with their vertices: vertices whose weights differ are not merged, the seam protection counts them,
the simplifier weighs them (`kWindWeight`), and a step's error is also measured with the surface in two reference poses of
the sway (a tenth of the model's largest side for a weight of 1), so what is flat at rest is not simplified as if the wind
could not bend it. Each cluster keeps the largest trunk, branch or leaf weight of its vertices. A vertex that two groups
share is locked with its weights, so both sides of a border between levels move it alike.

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
| Tables | Parts (material, flags, triangles, name), groups (sphere, error, level), clusters (part, group, parent, page, slot, triangle and vertex counts, wind weight, normal cone, sphere), page directory (bytes, clusters, hash, links), the links. |
| Pages, from the next multiple of 16 | 128 KB each; only the last may be shorter. |

A page starts with `FCPG`, its number, its cluster count and its size, then one offset per cluster and the cluster
blocks. A block is a 36-byte header (cluster, counts, the texture coordinate bases and shifts, stream sizes) and two
compressed streams: the vertices (meshoptimizer's vertex codec) and the triangles (its meshlet codec). A vertex is, in
32-bit words: position x, y, z, the octahedral normal, then as the flags say the tangent, uv0, uv1, the colour and the
wind weights (four bytes). The wind stream is a flag and the cluster's weight a byte that was padding: a file without the
stream is byte for byte what it was, so the version did not change.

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
worker, reads its header and tables and decodes its root pages. Every model lies in one storage buffer, the *pool*: slots
of 32 KB (`kClusterSlotBytes`), a model's tables in a run of slots and each page of its file cut into as many slots as it
needs (a cluster is never split). The pool starts at 16 MB, doubles as it is needed and never passes
`render.meshClusterBudget` (512 MB unwritten, 256 MB on Android and iOS), the largest storage buffer a shader of the
device sees (Vulkan's `maxStorageBufferRange`, OpenGL's `GL_MAX_SHADER_STORAGE_BLOCK_SIZE`, 128 MB on many phones) or
2 GB. That bounds the pool, not the peak: while it grows or is compacted the old and the new buffer live together (up to
twice the budget for that frame), and what goes to the GPU passes through staging buffers (at most a few MB while the
game runs, up to 32 MB a copy in a capture, released once recorded).
The tables are words: header, parts, levels, root clusters, 12 words a cluster (sorted by level, stable in file order),
7 a group. A vertex is 3 floats of position, the normal and the tangent in an octahedral word each, 2 floats of UV and an
RGBA8 colour, and the wind weights when the file has them. The second UV set is not uploaded: the GPU-driven path takes
no material that reads it. The bounds and the
materials of the file are compared with the loaded mesh, so a file of another version of the model is refused. A cluster
part is bound to the first `SubMesh` of its material; the others of that material draw nothing, since their geometry is
in the part.

**What stays.** An entry belongs to one loaded mesh (its address and `geometryVersion`): another mesh of the same path, or
an edit, drops it and reads again, and the mesh is drawn whole until the roots are up, so no frame reads old tables with
new pages. A reload of anything else drops nothing. A model nobody draws leaves after `kClusterKeepBuilds` (120) builds of
the scene; when another needs the room, the finer pages of every model go first and then models nobody draws now. A model
whose tables and roots do not fit is drawn whole, with one warning, and is asked again once it fits; one whose cluster
file was missing, damaged or stale, when the file in the cache changes (looked at every 30 builds). `clear_asset_cache`
empties the store. In a package, and on web and mobile, only `<model>.fclu` is read: without it nothing is loaded and
nothing is said.

### Compacted indices in the depth prepass

A draw of one cluster an instance has 384 sequential indices: the vertex stage runs three times a triangle and a short
cluster draws degenerate ones. For the depth prepass of a camera, the cull kernel also writes one 32-bit index per corner
(384 + 128 x the cluster's place in the list + the vertex in the cluster), so the hardware's vertex cache shades a shared
vertex once, and `cluster_finish` writes a second draw for each part (10 words a part: the sequential arguments, then
these). `fa_mc_fetch_at` tells them apart by the index: below 384 it is a corner of a sequential draw.

- **Room.** The cuts of a job share 2,097,056 triangles (`kClusterIndexTriangles`: 24 MB of indices in a buffer of at
  most 32 MB, rounded up to a power of two as the others are; each camera of a split screen has its own, up to 128 MB
  with four). When they do not all fit, occlusion's late lists ask for a quarter. A GPU without memory for the buffer
  draws without it. A part whose triangles do not fit, whose list
  overflowed, or with more than 131,068 clusters (an index past 2^24 - 1, the most every Vulkan device is sure to
  read) gets the sequential arguments again in the second draw, in the same frame: nothing is missing.
- **Which parts.** Those whose prepass samples no texture: not an alpha-masked part, not one with a normal map and not
  one with `groundBlend`. The others draw their sequential arguments, because of the texture difference below.
- **When.** The camera's lists (and occlusion's late ones) ask for indices when the last prepass of the job drew such a
  part of that model (`GpuCullCamera::indices`), so a first frame draws sequentially; a wrong guess costs the indices or their gain,
  never the picture. Shadow maps and frames without a prepass ask for none. A model with parts of both kinds
  writes the indices of all of them.
- **Backends.** A storage buffer that is also an index buffer is taken by Metal, Vulkan, Direct3D 11 and 12 and OpenGL,
  every backend that draws clusters (they need compute shaders), so there is no rule to fall back by.
- **The same picture.** Depth, normals and motion vectors are then the sequential draw's to the bit (a test compares
  the pictures that read them). A debug view draws on the CPU path, so it shows neither draw.

Measured on an Apple M5 (Metal, Release, every frame waited for, the two ways alternated, medians), the prepass alone at
320 x 180 so that vertices are most of its time, meshes without texture maps:

| Scene | 0.3 px: before, after | 0.15 px: before, after |
|---|---|---|
| 100 instances of the 1,000,000 triangle mesh | 0.74, 0.66 ms | 1.73, 0.87 ms |
| Spheres, three layers | 0.92, 0.68 ms | 1.50, 0.85 ms |

**What stays sequential, and why.**

| Where | Result of compacted indices |
|---|---|
| Prepass of a part with a normal map | not the same picture: normals off by up to 33/255 in some dozens of pixels of a 320 x 180 picture |
| Visibility pass (ids) | no gain: 1.24 to 1.13, 1.71 to 1.74, 1.07 to 1.18 and 1.63 to 1.71 ms in the scenes above at 320 x 180 |
| Shadow maps | no gain: 2.33 to 2.45, 3.78 to 3.86, 3.24 to 3.20 and 4.79 to 4.69 ms |
| Forward main pass at 1920 x 1080 | 17 to 23 % less frame time with the visibility buffer off (23.4 to 19.5, 27.0 to 20.8, 37.6 to 28.8 ms: one layer, three layers, 100 instances), but a still textured picture changes from frame to frame (below) |

**The forward main pass: what was tried** (Apple M5, 480 x 270, TAA and jitter off, nothing moving; 15 spheres, one
filling the view and 120 in three layers, textured, with and without a normal map). Sequential draws give the same
picture in 20 frames. Compacted ones change 955 to 12,675 pixels among them, up to 676 of those by more than 8/255
and the worst by 110/255: single pixels over the textured surfaces, more where a surface turns away.

- The interpolated values are the sequential ones (uv and world position times 512 written as the colour give the same
  picture both ways).
- With every texture read at level 0, so no derivatives, the picture is the sequential one to the bit and still;
  without texture maps it is still too.
- With one index a corner (the compacted order, no vertex shared) it is the sequential one to the bit and still.
- So the implicit derivatives of an indexed draw that shares vertices depend on where each triangle falls in the index
  stream, and that order is the one the `atomicAdd`s of the cull give the list. Placing each cluster's triangles at
  128 x its place in the list did not still the picture; an order that does not depend on the list (the cluster's
  number, tried with one instance) did. A real fixed order needs the visible list sorted on the GPU each frame: not
  built, its cost not measured.
- Against the truth (16 samples a pixel; the mean error over the pixels the meshes cover) a compacted frame is 0.1 to
  0.7 % worse than a sequential one, with the same largest error. It stays out because it is not still, not because it
  is further from the truth. Alpha-masked parts read their mask with those derivatives, so they stay out too (not
  measured on their own).

On macOS the visibility buffer is the default, so the forward pass draws clusters only for what that buffer does not
take ([The visibility buffer](#the-visibility-buffer): alpha masks, skinned models, MSAA cameras and a few more) or
with it off. Vulkan and Direct3D, where it is not the default, may not have this effect: neither the picture nor the
gain is measured there.

A mesh shader path (object and mesh functions on Metal reading the same lists, one meshlet a cluster) was measured in
the forward main pass against both: 20.4, 22.6 and 29.3 ms in the three scenes, against 19.8, 23.3 and 30.0 ms of the
compacted indices and 24.1, 28.9 and 39.2 ms of the sequential draws. It does not beat compaction by 10 % and showed the
same kind of texture difference, so it is not built. On Vulkan (`VK_EXT_mesh_shader`) and Direct3D 12 (mesh pipelines) it
would need: the extension or feature in `render.supports`, task or amplification and mesh stages in the shader tool's
output (it writes vertex, fragment and compute only), a pipeline kind and an indirect dispatch for them in the
backend, and the lists and pool bound to those stages.

## Skinned models

A skinned model is cut from its bind pose. A vertex keeps its four joints and weights (16 bytes more, the attribute bit
`kHasSkin`), a simplified vertex those of the source vertex it stays at, so both sides of a border between levels move
alike and a bent surface has no crack. The file holds for each cluster the joints its vertices follow, when they are 14
or fewer.

At run time the records of a skinned model are cut by their own kernel variants (`cluster_expand_skin`,
`cluster_cull_skin`), which read the record's palette:

- the sphere of a cluster is the box of its rest centre moved by each of its joints, its radius that half diagonal plus
  the rest radius times the stretch; a cluster with more joints than the file lists, and every group, take the sphere of
  the whole pose;
- the error of a group is scaled by the most a joint stretches, so a bent or scaled limb is never coarser than
  `meshClusterError` says;
- there is no cone test: a bone can turn a face.

The vertex stages (`main_skin`, `shadow_skin`, `shadow_clip_skin`, `prepass_skin`, `color_skin`) blend the palettes
now, and in the prepass those of the frame before for the motion vectors. The visibility buffer leaves skinned clusters
to the forward pass: its resolve rebuilds a triangle from its vertices at rest.

## Streaming

Roots are resident while the model is in the pool; every other page comes and goes. Code: `cluster_store.cpp` (the
pool, the jobs, the order), `cluster_pages.cpp` (the tables and which groups can be drawn), `mc_want` in
`cluster_cull.glsl` and `ClusterPasses` (the wants).

**A cut over what is resident has no hole.** A group `g` replaces the clusters whose `parent` is `g` (finer) by those
whose `group` is `g` (coarser); the finer ones are all in one page, `page(g)`. Let `parents(g)` be the groups that
replace the clusters `g` made. The CPU computes, coarse groups first:

    usable(g) = page(g) is resident and every h in parents(g) is usable

and writes into the group's record the error the kernels test: `error(g)` when usable, 0 when not. A group with error 0
is "small enough" everywhere, so nothing is refined through it. The test stays monotone: if `h` in `parents(g)` is small
(by its error, or because it is not usable), so is `g` (by monotone error, or because `usable(g)` needs `usable(h)`).
Parent and children read the same record in the same frame, for every view and both occlusion halves, so they always
agree. A cluster taken has a `parent` that is not small, so that parent is usable and the page of the cluster, which is
`page(parent)`, is resident (a root's page always is). So any set of resident pages that holds the roots gives a closed
cut. `mesh cluster streaming: any set of resident pages ...` checks it on random sets on the CPU, and the next test
checks the GPU's cut against the CPU's.

**Wants.** For each visible cluster it tests, the kernel marks the page of the group that would replace it by finer ones
when that group's *real* error is too large, resident or not: what is in use stays wanted, and one round asks for every
level at once. The value is 1024 times the base 2 logarithm of the error on screen over the error allowed, plus 32768 (a
shadow view's is 2048 less), one word a page of the file, `atomicMax` over the views; probes and thumbnails write none.
It is read back without a wait. A want lasts `kClusterWantKeep` (30) updates, and a page is wanted at least as much as
every page that hangs from it.

**Loading.** An update copies at most `kClusterUploadBytes` (1 MB) to the GPU, tables and roots first and then what the
jobs have read, and submits the most wanted pages that are missing, the coarser of two alike first: at most
`kClusterReadsPerUpdate` (4) a frame and `kClusterPagesInFlight` (16) at a time. A job reads one page (`fs::read_range`),
checks its hash and turns it into words; the main thread copies. A page that fails the check marks its model: it keeps
what it has, asks for nothing more and says so once. When the file's time changes the model is read anew.

**Leaving.** A page leaves only for one wanted more than `kClusterWantMargin` (600, half as much again on screen) above
it, so a still camera reaches a point where nothing moves. The least wanted page from which no resident page hangs goes
first; pages that hang from each other (a page holds groups of several levels) go when nothing else is left. A slot that
was freed is not written again while a frame in flight may read it. A lowered budget moves what is in use into a smaller
pool, the models drawn last first.

**Captures.** A capture (and `play.snapshot`) draws until the roots are up (`clusters_loading`), then repeats: draw, read
the wants at once, load the pages they ask for (`kClusterCaptureBytes`, 32 MB, a round), until a round loads none (64
rounds at most). When a view does not fit the budget, the models no view draws and every page but the roots leave, the
wants are read again from the roots and the most wanted pages are loaded, so the picture does not depend on what was
resident before.

**Loops that draw on demand.** `Renderer::cluster_streaming_pending` says whether another frame would move streaming on
with nothing else changed: pages being read or waiting to go up, wants that have changed and are not served, a cut whose
wants have not been read back, slots that frames in flight still hold, and, for `kClusterSettleUpdates` (40) after a
change, pages left out for the budget (older wants lower or run out). It turns false at the fixed point. The editor asks
for frames while it is true.

**Devices.** A device that cannot read a buffer back without waiting wants every page.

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

**Wind.** A part with wind weights sways in the cluster vertex stage of every pass, and in the visibility resolve (which
has its own time, since the engine's fragment programs get none), by the function the plain meshes use
(`fa_wind_offset`), at the level those are drawn with. The cull grows a cluster's sphere by the instance's sway bound
times the cluster's weight, and does not test the normal cone of a cluster that can move. An alpha-cut part sways too:
its programs are the cluster vertex stage with the clip fragment stage, and the visibility buffer takes no alpha-masked
part, so it is drawn forward.

Measured (Apple M5, Release, 1280 x 720, 2000 trees of 20,000 triangles with wind weights, sun with shadows): drawn
whole, 28.2 million triangles a frame; as clusters, 7.0 million (5.6 million for the same tree without weights, since the
error of a level counts the sway). The tree's cluster file is 1,035 KB (865 KB without weights) and its resident pages
with those of the other two plants 3.0 MB (2.7 MB). The frame times of the two paths overlap on a loaded machine (35 to
51 ms as clusters, 51 to 53 ms whole): the leaves' fill is most of the frame.

**Cached shadow pages.** Virtual shadow maps draw clusters into the pages with the camera's cut. A page's key does not
hold what picks the cut; pages are made old instead: those a model's instances touch when its file is read again or pages
of it arrive, those of an instance the camera comes to see about twice as near or as far, and all of them when the pixel
error changes ([ARCHITECTURE_SHADOWS_DECALS.md](ARCHITECTURE_SHADOWS_DECALS.md), "The records of the GPU scene"). A still
camera keeps its pages. Inside the box of a large model the distance is zero and a move makes no page old: what the move
brings near asks for finer levels, which are drawn anew. The page views ask for the pages of the file their cuts want, as
the camera's lists do.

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
picture (split screen), both eyes in one pass, a variable shading rate, a debug view other than `clusterTiles` and the counting ones (`overdraw`, `cost`,
`uvDensity`), and in
the captures of reflection probes and realtime GI. A camera with a render target resolves like the screen's. Headsets,
In those captures the clustered meshes are drawn whole; headsets and camera tag masks keep the whole scene off the
GPU-driven path.

**Measured** (Apple M5, Release, 1920 x 1080, each frame waited for on the GPU, load average 5 to 8; medians of six
blocks of 60 frames a path, taken off, on, on, off). The overdraw is the one the `overdraw` debug view counts.
How the counting views treat the visibility buffer is with the other counting debug views, in
[Rendering, post](ARCHITECTURE_RENDERING_POST.md).

| Scene | Overdraw | Forward | Visibility buffer |
|---|---|---|---|
| Spheres, one layer | 1.03 | 21.7 ms | 15.0 ms |
| Spheres, three layers | 3.59 | 35.5 ms | 24.7 ms |
| Spheres, seven layers | 5.49 | 44.7 ms | 29.7 ms |
| 100 instances of a 1,000,000 triangle mesh, sun with shadows | 1.01 | 18.5 ms | 10.7 ms |

The CPU cost of the frame grows by 0.1 to 0.5 ms. The GPU memory it takes is 9.3 MB at 1920 x 1080 (the image of ids
and the tile list).

## Rays

With `meshClusters` on and ray tracing on, a clustered model is traced as a coarse cut of its own clusters, its *ray
proxy* (`ray_proxy.{h,cpp}`, held by `RtScene`), with or without `gpuDriven`. The cut is read from the pages of the
file, never from what the GPU holds, so it does not change while pages stream. A job makes it the first time the model
is traced (it reads the pages, chooses the cut and lays out the vertices); the render thread only uploads it, at most
1 MiB a frame (`kRayProxyUploadBytes`; one model at least). Until then the model is traced whole if its whole structure
is already built, and otherwise not at all, like a mesh that still loads; `Renderer::clusters_loading()` says so. The
proxy is kept until the model is released or `meshClusterRayDetail` changes, also while the path tracer is on. A model
loaded again meanwhile drops the late result.

**Which cut.** The smallest error whose cut holds at most `render.meshClusterRayDetail` (0.05) of the source's
triangles, never under 20,000 (`kRayProxyFloorTriangles`) and never past 0.05 of the model's units of error
(`kRayProxyMaxError`): a model that cannot be reduced that far within it keeps more triangles. A model of no more
triangles than the budget is traced whole. The builder keeps the borders of the groups, so a cut has no cracks.

**The proxy** is a `MeshAsset` with vertex and index buffers of its own (positions, normals, tangents, the first UVs,
colours) and the materials of the model: each material of the file goes to the first part that has it, and the other
parts of that material are not traced. A hit is shaded as a hit on the model is.

**The whole mesh** is traced with `meshClusterRayDetail` 1, while `render.pathTracer` is on (the reference), for a
lightmapped instance (a proxy has no second UVs), for an instance scaled until its cut could lie more than 10 cm off
(`kRayProxyMaxWorldError`), for skinned and morphed meshes, for one node of a file and for a model with no
cluster file that can be read (looked at again when the file changes). The software rays' distance fields do not use
proxies.

A model with wind weights is traced at rest, as a proxy like any other: its ray-traced shadows and reflections do not
sway with it.

**The contact.** The drawn surface and the proxy may lie apart by the cut's error. Rays that leave a drawn surface start
`max(0.02 m, min(error, 0.1 m))` off it along its normal (`Renderer::Impl::ray_offset`), the error being the largest of
the proxies traced, times the instance's largest scale; the offset that grows with view depth is added as before and
covers the clusters drawn at `meshClusterError` 1. A contact thinner than the offset casts no ray-traced shadow, and a
`meshClusterError` of several pixels can make a distant surface shadow itself.

## Not done

There is no mesh shader path and no displacement. Morphed meshes are not clustered: a morph target moves a vertex by
its own delta, so a cluster's bounds and error would need the reach of every target kept per cluster, and a simplified
level the deltas of vertices it does not have. A skinned model with more than four joints per vertex or more than 512
joints is not clustered either. The visibility buffer and the rays do not read skinned clusters, and collision geometry
is the model's own (`meshError` refuses a skinned model).

Only the depth prepass reuses a cluster's vertices, and only for some parts (above): the other passes draw 384
sequential indices a cluster, three runs of the vertex stage a triangle. The visibility buffer is measured and used on
Metal only, and takes no alpha-masked part.
