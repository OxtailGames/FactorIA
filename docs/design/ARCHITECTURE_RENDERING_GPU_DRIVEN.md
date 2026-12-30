# FactorIA architecture: what GPU-driven drawing stands on

Part of [FactorIA architecture](ARCHITECTURE.md) (the entry page lists every page; the GPU interface page is
[ARCHITECTURE_RENDERING_GPU.md](ARCHITECTURE_RENDERING_GPU.md)). Two pieces that let the GPU decide what is drawn
(draws whose arguments it wrote, and shared vertex and index buffers so that one bound pair serves many meshes) and
the path that uses them, `render.gpuDriven` (off by default; below).

## Indirect draws and dispatches

`CommandList::draw_indexed_indirect(args, offset, drawCount, stride)` reads `drawCount` sets of
`DrawIndexedIndirectArgs` from `args`: five 32-bit words, `indexCount`, `instanceCount` (0 draws nothing),
`firstIndex`, `baseVertex` (signed) and `firstInstance`, the layout every API below shares (20 bytes, `stride` 20 when
they are packed). `dispatch_indirect(args, offset)` reads the three group counts of a compute dispatch.

The rules, checked by the RecordingDevice and by every backend (`draw_indirect_problem`, `gpu/types.h`):

- `args` was made with `BufferUsage::indirect`, and is not bound as writable by the draw that reads it. A compute pass
  of the same command list may have written it: the backends put their own barrier in between.
- `offset` is a multiple of 4, `stride` a multiple of 4 of at least 20, `drawCount` at most `maxDrawIndirectCount`
  (1,048,576), and every argument is inside the buffer.
- The index buffer is bound with `indexBufferOffset` 0: `firstIndex` counts from its start (GL cannot move it).
- `firstInstance` other than 0 needs `Features::drawIndirectFirstInstance`. A shader's instance index includes it on
  Metal and Vulkan and not on Direct3D and GL: what must work everywhere takes the instance from a per-instance vertex
  attribute.

| Backend | `draw_indexed_indirect` | Notes |
| --- | --- | --- |
| Metal (sokol) | one `drawIndexedPrimitives:indirectBuffer:` per draw | |
| Vulkan | `vkCmdDrawIndexedIndirect`, one call with `multiDrawIndirect`, else one per draw | |
| Direct3D 12 | `ExecuteIndirect` with a draw signature; one call per draw when `stride` is not 20 | the buffer is transitioned to the indirect argument state |
| Direct3D 11 (sokol) | `DrawIndexedInstancedIndirect` per draw | the buffer is made by the engine with the indirect flag; not `writeTransient` or staging |
| OpenGL 4.3 (sokol) | `glMultiDrawElementsIndirect`, one call | the command barrier is issued by the engine |
| GLES3, WebGL2 | none | `Features::drawIndirect` is false and nothing is recorded |

`render.supports indirectDraws` answers for the open GPU.

## The geometry pool

`engine/render/src/geometry_pool.{h,cpp}`. `PageRanges` is the allocator, without a device: pages counted in elements
(vertices or indices), best fit, neighbours coalesce, a page that empties can be removed. `GeometryPool` gives each page
a GPU buffer, keeps vertices and 32-bit indices in separate pages, and returns for a mesh the two buffers, its
`baseVertex` and its `firstIndex`.

- **Page size.** A thirty-second of what the space already holds, in steps of 64 KiB, at least 128 KiB (vertices) or
  64 KiB (indices) and at most 8 MiB; a mesh of more than a quarter of that gets a page of its own exact size. 1,000
  different meshes of 81 to 256 vertices reserve about 6 % more than their bytes. Meshes loaded while released ranges
  still wait take other places, so a scene reloaded in one frame can hold up to twice its bytes until the freed pages
  empty.
- **Uploads.** A page may be read by a frame the GPU has not finished, so it is never mapped or written in place: the
  data goes into an immutable buffer of its own and `copy_buffer_to_buffer` copies it into the page, on the frame's
  command list and outside any pass. The upload happens where the mesh loads, as with buffers of its own.
- **Frees.** `release` only queues the range. It is given back once the frame index is past the release by more than
  `gpu::kInflightFrames`, and a page that empties is destroyed.

### Which meshes use it

`Renderer::set_geometry_pool(on)` is an engine-internal switch, off by default and not a project setting
(`render.gpuDriven` turns it on); changing it loads the meshes again. `geometry_pool_stats()` reports meshes, pages, bytes used, waiting and reserved, and the largest
free range.

With it on, the parts of static opaque triangle meshes go to the pool. These keep buffers of their own: skinned meshes,
meshes with morph targets, parts with a blended material, parts rebuilt for a lightmap, everything while ray tracing is
on (the acceleration structures are built from a part's own buffers), a mesh first loaded inside a pass, and what is not
a mesh asset (terrain, water, impostors, voxels, procedural meshes, sprite and canvas quads).

A `SubMesh` says where it starts: `ibOffset` in the index buffer, and `baseVertex` with `vertex_offset()`, its bytes in
the vertex buffer. Every draw binds `sm.vb` at `vertex_offset()` and keeps indices counted from 0.

**Extra streams.** The second UV set, the second colour and the wind channel of a pooled mesh are in pool pages of their
own stream, with ranges of their own: a mesh without the stream takes nothing there. A draw binds them at the part's
`uv1At`, `color1At` and `windAt` bytes, so element 0 is the mesh's first vertex in every stream and no program or vertex
layout changes.

## The GPU-driven path (`render.gpuDriven`)

factoria.json `"render": {"gpuDriven": true}` (`Renderer::set_gpu_driven`, off by default). Code:
`engine/render/src/renderer_gpu_scene.{h,cpp}` and `shaders/gpu_cull.glsl`. The picture is the one of the CPU path;
`render.supports gpuDriven` says whether the open GPU has it, and `game.render_stats` has `gpuDriven {instances,
visible, occluded, draws, off, cpu}` while the setting is on (`off`: why the whole scene is on the CPU path; `cpu`: the
meshes left there, counted by why). Off, nothing is allocated or dispatched.

**Records.** Each entity the path takes has a record of 128 bytes in a buffer that stays on the GPU: the matrix, the
previous frame's matrix, the world box, the chain of levels and the tint. The CPU compares each held MeshRenderer and
its drawn matrix with the record every frame (on the render job threads) and writes only the records that changed; an
entity destroyed, hidden or no longer eligible leaves in the same frame. A still scene writes no record and allocates
nothing. A rebase of the floating origin moves the records with the world, the previous matrices too, so it writes
every record once and adds no motion. A change of a
MeshRenderer other than `tint` makes the record anew, so that frame has no motion vector for it.

**Skinned and morphed meshes** (M129.4c2, `renderer_gpu_skin.{h,cpp}`). A mesh with joints or morph targets drawn by
an `Animator` or `MorphWeights` is a record too. The joint palettes and morph weights of every such record stay in an
image on the GPU, this frame's and the one before; the row holds where the record's are, and the programs that skin and
morph on the CPU path read them in the prepass, the motion vectors, the main pass, the shadow maps, the virtual shadow
pages and the captures. Only the records whose pose changed are written. The box the kernel tests is the pose's: each
joint's bind box moved by the joint, grown by the reach of the morph targets. A record whose pose changes redraws the
virtual shadow pages it touches, and no others. With `meshClusters`, a skinned model is drawn in clusters as well
([ARCHITECTURE_MESH_CLUSTERS.md](ARCHITECTURE_MESH_CLUSTERS.md), "Skinned models"); a morphed one never is.

**Wind.** A mesh with a wind channel is a record like any other: its MeshRenderer's wind values travel in the row, as on
the CPU path, and the same programs sway it in the prepass, the main pass, the shadows and the captures, the motion
vectors from the sway at the time of the frame before. The box the kernel tests is grown by the most the wind can move a
vertex, from the MeshRenderer and the scene's wind (speed and gusts in quarters of a metre a second, direction in
sixteenths). That bound is computed when either changes, never per frame. With a custom material, or `vegetationQuality`
off, nothing sways, as on the CPU path.

**Buckets.** Records whose MeshRenderer differs in nothing but `tint` share a variant; a bucket is one level of one
variant and winding, with one indirect draw for each part of its mesh. The CPU sizes the buckets (capacity in powers of
two) and the GPU fills the instance counts. A change of a material parameter does not rebuild them. The mesh shaders are
those of the CPU path: the kernel writes the same 64-byte instance rows.

**Culling.** One dispatch for a camera: each record picks its level by the rule of `engine/scene/src/lod.cpp`, is
tested against the camera and against every shadow map (a local light also by its range), and appends a row to the
lists it is in. `Occluder`s, areas and portals do not cull a
record. A bucket is drawn in every view it can cast into, also when no row passed, so `drawCalls` follows the materials
and the views, not the meshes.

**Near to far.** What a camera draws is ordered roughly near to far, so that hidden surfaces are rejected before they
are shaded, by bins of view depth. For the records the kernel runs twice: the first pass culls and counts the
instances of each bin, the second writes each row behind those of the nearer bins, and the draws go by the nearest bin
of each bucket, from counts read back a few frames later. Inside a bin the order is the GPU's (its atomics give the rows
out), not the scene's, so the kernel's bins are narrow: 96, sixteen to each doubling from 4 to 128 m and four from
there to 2048 m. With 16 bins (two to each doubling) a crowd of 33 million triangles, created front to back, took 12 to
14 % more GPU time than on the CPU path on an Apple M5; with these it takes 1 to 5 % more, and 8 % less when the same
crowd is created in no order. The CPU path does the same with its opaque meshes, on either setting, with 16 bins, two
to each doubling: the meshes of a batch by bin (those of one bin keep their order), then the batches by their nearest
drawn mesh. No batch is split, so
there are as many draws as before, and a terrain's nodes stay after the rest. Shadow maps and blended meshes (far to
near) are ordered as before, and so is a scene with a retro look or pixel-perfect window scaling. Where surfaces of two
materials lie at exactly the same depth the one drawn first stays: now that of the batch holding the nearer mesh. Two
meshes at the same place are in one bin and keep the winner they had.

**Occlusion.** With `occlusionMode` `gpu` or `auto`, on a camera the depth pyramid serves, the records are culled by it
in the same frame, in two halves. The prepass draws the records seen the frame before; a compute pass makes a pyramid of
the farthest depth from that prepass; the kernel tests every record in the frustum against it, lists those that pass for
the main pass and, of those, the ones the prepass did not draw, which a second prepass pass draws. So a camera cut, a
fast turn or a wall that leaves shows what appears in that very frame: a record is only hidden behind depth drawn in this
frame, from this view. A record stays when in doubt (a box that crosses the near plane or the edge of the screen). With
no depth prepass the records are not occlusion culled. The CPU path's meshes keep the pyramid of the frame before. This
costs two more lists of rows, the pyramid (about a third of the render size in floats) and, in the second prepass pass,
one more indirect draw for each bucket and part.

**Mesh clusters** (`render.meshClusters`): a bucket whose mesh has its clusters on the GPU is drawn cluster by cluster:
two more dispatches and a finishing one for each of its lists, and its own indirect draw and vertex-pulling programs
([ARCHITECTURE_MESH_CLUSTERS.md](ARCHITECTURE_MESH_CLUSTERS.md), "Drawing"). Its entities' `lods` are not used.

**Lighting looked up by the pixel or the mesh.** `ProbeVolume`, `RealtimeGI` and final gather are read by the shader
at each pixel's position, so the records get them as the CPU path's meshes do. A `ReflectionProbe` is picked per mesh
(the two probes at its box's centre and their weights): the pick is part of the variant, and a record that moves to
where another pick holds is made anew that frame. The captures of probes, of real-time GI and of probe volumes draw the
records too, culled for the capture's own view with the levels of detail of the main camera. Hundreds of capture faces can
be drawn in a frame, so they differ from a camera: the faces with the same number of views share one set of lists, filled
by a compute pass of the frame graph right before each face draws; a bucket that no record could place in a view (the box
of all its records) is not drawn in it; clustered meshes are drawn whole; and their counts are not in `render.stats`.
They still record more draws than the CPU path, which skips a mesh a view does not hold.

**Shadows.** Each map of the sun's cascades and of the local lights is one more list of the same dispatch, with the
casters outside the camera's view that the map needs; the level of a caster is the one the camera picked. These maps are
drawn every frame, so nothing cached can go stale. Virtual shadow maps keep their pages between frames, and the records
are drawn into them too ([ARCHITECTURE_SHADOWS_DECALS.md](ARCHITECTURE_SHADOWS_DECALS.md), "The records of the GPU
scene"); `render.stats.shadowCasters` then counts the CPU path's casters only.

**Foliage.** The instances of a `Foliage` field are records too, made once, when its chunks arrive or something they are
made from changes (the instances file, the wind mask, a mesh, the entity's transform, its wind or shadow settings); a
frame in which nothing changes walks no instance. A change of `density`, `lodDistance`, the fade distances or the actors
that push rewrites only the small tables. The kernel applies the rules of the CPU path to each record, with the same
numbers: the rank against `density`, the distance to `fadeEnd`, `.lod1` past `lodDistance`, the eight fade steps (each a
draw of its own behind the solid instances of its bucket), the wind of a mesh with the wind channel, the calm of
`windMask` and the actors of `pushRadius`. Differences: an `Occluder` does not cull them (the depth pyramid does, with
`occlusionMode` `gpu` or `auto`); every caster a shadow map needs is in it, not only those within 24 m of the view; and
there is no limit of 262,144 instances *handed to a camera* by distance, only the limit of records below. A change of
the instances file (`foliage.paint`, `foliage.erase`, a tool or script that writes it) makes that field's records
anew, since the rank of an instance is its place in the file, as on the CPU path. Each field keeps a range of records of
its own while it lives, so the upload is that range only; a chunk that streams remakes its own field, which is accepted.

A field stays on the CPU path, whole, when a card of `impostorDistance` exists for one of its meshes; when it has wind
(its own or the scene's) and a mesh without the wind channel (that sway is a shear made on the CPU); when a mesh or its
`.lod1` is blended or uses a virtual texture; when more than 4 different groups of pushers are in play; past 128 fields
or 262,144 instances over all of them, or the variant and row limits below (a field left out for room is tried again
once there is room, without walking its instances before that); and while ray tracing or `softwareRays` is on,
in a capture, or on a device whose indirect draws cannot start at a given row. `renderStats.foliageInstances` comes from
the GPU's count, a few frames late.

That count is not the CPU path's to the last instance. In the wind, the CPU grows each instance's box by one bound for
the whole field and ignores `windStiffness`; the kernel's bound is per mesh and tighter. Both hold every vertex, so they
differ only in plants outside the picture: 18,956 against 18,945 in a forest of 100,000 with `windStrength` 0.3, and the
same pictures. With `occlusionMode` `gpu` or `auto` the difference is large and meant: the kernel leaves out the plants
hidden behind others (1,192 drawn in that forest, under dense tree crowns), which the CPU path draws.

**The CPU path keeps**, in the same frame:

| Left out | Why |
| --- | --- |
| blended, `transmission`, `subsurface` | drawn in order or in a pass of their own |
| runtime meshes (`mesh:`, voxel, procedural, geometry caches), billboards, canvases | new each frame, or made on the CPU |
| a skinned mesh with no `Animator` | drawn at rest, with no palette of its own |
| skinned or morphed with the wind channel | the row has no place for both |
| skinned or morphed while rays walk the scene: hardware ray tracing, `globalIllumination` `gather` in software, or `softwareRays` not off with `globalIllumination` `none` | rays need the posed triangles, which only the CPU path's draws give |
| skinned or morphed with a custom material that has its own skinned shadow program, or on a GPU that cannot sample float images, or with morph deltas no image holds | the records' programs or images cannot give it |
| custom materials with `vertex()` or `alphaMode: "clip"`, full programs, buffers, per-instance values, the second UV set or the second colour | the box does not bound the vertices, or the row carries other values |
| `materials` (per slot), `instances`, impostors, `inGroundTexture`, `groundBlend` | more than one row or program each |
| `lodCrossFade` above 0 with `lods`, four or more `lods`, HLOD groups and proxies, streaming proxies | two levels at once, or chosen for a group |
| render-target textures, virtual textures | per-mesh values |
| a lightmap of its own; with baked light probes, a mesh with `receiveGI` (unlit ones aside) | per-mesh light |
| the children of a `LodGroup` (all levels), HLOD proxies | the group's level is picked on the CPU, camera by camera |
| what a `showTags`/`hideTags` of a `ReflectionProbe`, `RealtimeGI` or `ProbeVolume` leaves out | a capture must leave it out |
| highlighted or flashing, `Shells`, `Crowd` | drawn apart |

**The whole scene** keeps the CPU path while the open GPU lacks compute or indirect draws, with a headset, in a render
debug view other than the cluster ones and the counting ones (`overdraw`, `cost`, `uvDensity`), or when a camera (a render target's
and a `CameraView`'s included) has a tag mask or is a studio camera. Records end at 262,144, variants at 512 for the entities
and 512 more for the Foliage fields (one for each mesh of each field), and rows of one view at 524,288: what does not fit
is drawn by the CPU. If a buffer of the path cannot be made, a warning says so once and the
CPU draws the static meshes from the next frame until the renderer starts again.

**What reads the list of visible meshes** works from an estimate that costs little: `meshes`, `meshesCulled`,
`shadowCasters`, `triangles` and `gpuDriven.occluded` are counted by the GPU and read back a few frames later; texture streaming asks, for
each variant, as for one mesh of its biggest record's scale spread over all of them (never a blurrier mip than one of
them needs); the shadow cascades are fitted to the boxes of all casters and receivers. Each camera of a frame, a
`CameraView`'s included, culls into lists of its own. Screen-space effects and captures read the prepass and the picture,
which hold the GPU's meshes. Picking reads the scene, not the culled lists, and a highlighted entity is drawn by the CPU
path. Virtual texture requests read the CPU path's meshes, which every mesh with a virtual texture is. Headsets use the
CPU path: they keep the whole scene there (above).

**Rays** (ray tracing and `softwareRays`) see the records without the CPU drawing them. `GpuScene::ray_records` hands
them the records with, for each distinct mesh and material, one level-0 item: the TLAS instances, the distance fields of
the software rays and the glows of the light grid are made from those and each record's transform and tint. While ray
tracing is on the meshes keep their own buffers (above), so the passes bind them per variant instead of the pool's. The
list is kept, and remade only when a record comes or goes (with `lods`, also when a record or the camera's view of them
changes). A frame in which nothing the rays read has changed reuses the instances, TLAS, instance records and field
instances of the one before without walking the records. When only the CPU path's lists change (a skinned character
among still meshes, a moving transmissive one), the records' instances are kept apart at the front of the TLAS and of
the record buffers, and the lists' alone are made and written again; the TLAS itself is built again over all of them. A
frame whose records changed walks them all, and so does every frame of a scene where a record traces a custom material
or there are more instances than the cap (the camera picks which stay).

**What it costs** (a Release build on an Apple M-series laptop, Metal, 1920x1080, 8 job threads, cubes of 8 colours under
a sun with shadows; the CPU time of one frame of the renderer, median; numbers of one machine, to compare with each
other; `occlusionMode` `cpu`):

| Cubes | Off | On, all still | On, 1 % moving |
| --- | --- | --- | --- |
| 1,000 | 1.5 ms | 0.5 ms | 0.6 ms |
| 20,000 | 32 ms | 4.5 ms | 4.6 ms |
| 100,000 | 124 ms | 13.5 ms | 24 ms |

What is left of the CPU time grows with the records: each frame still reads every held MeshRenderer and matrix to see
whether it changed.
