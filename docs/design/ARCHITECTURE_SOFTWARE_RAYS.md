# Rendering: software rays (M126.3)

A world a GPU can trace without ray-tracing hardware, and one consumer of it: a diffuse gather of a few rays. The user side is
docs/SOFTWARE_RAYS.md; `SceneSettings.softwareRays` turns it on.

| Code | What |
|---|---|
| `engine/scene/include/fa/scene/mesh_sdf.h` | the distance field of a mesh, its file, the CPU tracer |
| `engine/render/src/soft_world.{h,cpp}` | the clipmaps on the CPU (no GPU types): pages, instances, lights, what to light |
| `engine/render/src/soft_rays.{h,cpp}` | what goes to the GPU, the passes |
| `engine/render/shaders/softrays.glsl` | the march, the lit points, the gather, the apply |

It lives in `render` (the field itself in `scene`, beside the mesh data), so it needs nothing above it and a player without
`Lighting3D` leaves it out of a frame.

## The field of a mesh

A grid of cubic voxels over the mesh's box plus 2 voxels, cut in bricks of 7 voxels and 8 samples (the last one shared with the next
brick, so a lookup never crosses bricks). Only bricks within 2 voxels of the surface keep samples, 8 bits each over -8 .. +8
voxels; a coarse level with one 16-bit distance per brick corner covers the rest. Values are rounded down.

- The voxel asked for is 0.05 units; a mesh has 16 to 128 voxels along its longest side and at most 2048 stored bricks (a mesh that
  would need more gets larger voxels).
- The sign is the generalised winding number of the triangles, so a mesh with holes or flipped faces still has an inside. With more
  than 5% open edges a mesh is two-sided: the field is unsigned.
- Trilinear sampling of a distance overestimates it by at most sqrt(3)/2 voxels. A trace hits at 1 voxel and steps by the sample
  minus 0.87 (at least 0.13), so it cannot step over a surface. The price is that surfaces are about a voxel thick.
  `test_mesh_sdf.cpp` checks the bound, a wall one voxel thick, and random rays against the triangles.
- A file holds every count before the data and `deserialize` checks each against the size of the file before it allocates
  (`tools/fuzz/targets/mesh_sdf.cpp`). Its name is a hash of the geometry and the build settings.

Fields are built when a mesh first enters the world, not by the importer, always in a job. An interactive frame reads one mesh's
geometry and takes the builds that have ended; a run without a window (and not `timedLoads`) and a replay wait for them in the frame,
and a capture waits before its picture (`Renderer::finish_software_rays`), so neither depends on how fast the machine is. Releasing
the world cancels the builds and waits for them, so none writes into the cache of a project that was closed. Meshes made at run time
(procedural, broken pieces) are not cached; one that keeps changing gets no field until it has been still for 8 frames, and is not in
the world meanwhile. A field that is not on the GPU (waiting for its upload, moved when the buffer is compacted, or its mesh gone) is
marked in the instance's row, and the march reads nothing of it: the pages decide there.

## The clipmaps

Four levels round the first camera of the frame, each a window of 16 x 16 x 16 pages of 8 voxels: voxels of 0.25, 0.5, 1 and 2 m, so
windows of 32, 64, 128 and 256 m. A page exists only where a surface can be within a voxel of it, and stores 9 x 9 x 9 values (the
border repeated) of 16 bits of distance over -4 .. +4 voxels of its level plus the 16-bit index of the instance that is nearest, and
16 header words: whether every mesh near it has its field, and the lights that reach it (8 at most). 745 words; the pool has 4096
slots (12 MB).

A table per level maps a page to its slot, addressed toroidally: a window that moves keeps what it has and only the pages that came
in are composed. Positions are kept in the floating origin's absolute coordinates, so an origin shift rebuilds nothing.

Each frame the world is told everything that is in it; what changed, came or went dirties the pages of its box, old and new. At most
96 pages are composed per frame: each level has a quarter of them (what one does not use the others take), oldest first, so something
that never stops moving does not keep the coarse levels waiting. A page that needs a slot when the pool is full waits, costs nothing
meanwhile and is composed when a slot is free. Terrain is composed from its height field, not from a mesh. A still frame allocates
nothing and looks no name up (the passes of the frame graph allocate, as any pass does).

## Tracing

`soft_march` walks the finest window that holds the point. An empty page is skipped whole. In the finest level, within 1.5 voxels of a
surface and near the start of the ray, it samples the own fields (or exact boxes) of two instances, the one nearest at the corner
of the voxel that is closest to a surface and the next other one, so near geometry is as fine as its field; elsewhere it steps
through the page values. A third mesh that close is in the pages: no step goes further than half a voxel past their value. A step is the value minus 0.87 voxels. A ray that runs out of
steps counts as a hit, so light never passes what the march could not cross. `ClipWorld::trace` is the CPU twin of the march over the
pages.

| Rays of | Own fields for the first | Steps at most | Length |
|---|---|---|---|
| the picture | 2 m | 64 | 64 m |
| the lit points: shadows | 8 m | 96 | to the lamp, 1000 m for the sun |
| the lit points: bounce | 8 m | 96 | 200 m |

Past that first stretch a hit is taken about a voxel wide, so the pages are enough. The picture's rays stop sooner because they are
the many ones; the lit points keep the longer stretch, where a voxel-wide lamp or gap would change how much light a room holds.

## The lit points

The light a ray finds where it hits is stored per voxel of the pages (512 cells of 8 bytes: half-float RGB, a 12-bit normal and 4
bits of the instance), not in cards per mesh or a hash of world cells:

- **No second lookup.** The page table that the march already reads gives the cell's address.
- **Broken and procedural meshes and terrain need nothing of their own**, where cards need an atlas region and six captures per
  mesh, made again for every piece.
- **The size is fixed**: 4096 pages x 4 KB = 16 MB (twice: the pass writes a second buffer that is copied back). A hash of cells
  needs probing, eviction, and a way to tell a collision.

The price is one value per voxel and side (0.25 m near the camera): a lit detail smaller than that is averaged. A cell's centre lies
on one side of a thin wall, and a reader takes only cells whose normal agrees with the surface it hit, which keeps one side's light
off the other.

A cell of the list takes the surface point next to its centre and computes `albedo * (sun + lights + bounce) + emissive`: the sun
and the lights shadowed by marches, the bounce from 4 cosine-distributed rays that read the cache of the update before (the sky
where they leave the world). Each update takes half of the new value for the first 40 updates of a page and the last 8 are averaged;
a page then rests. A change (a mesh or a light that moved) starts again the updates of the pages it can reach, with the value they
have counting half: those within 8 to 48 m of the box (three times its size), those whose way to the sun within 64 m crosses it, and
those within the range of a lamp that reaches it. A light that changes reaches its range; the sun or the sky reach everything. The
light that bounces off those pages goes further than that, so the rest get one more round of updates: at once when a lamp came or
went, else after 30 frames without a change, and after 900 at the latest where something never stops moving. A cell whose nearest
instance changed starts from the new value. 48 pages a frame, never lit first, then the longest without an update (a page near the camera counts as having waited
longer): a world where something always moves lights every page in turn, at the same cost per frame.

Why 48 updates: each update carries the light one bounce on, and in a room of albedo 0.8 what is left of a removed lamp after `n`
updates is about `0.9^n` of it: 1% after 40.

## The frame

Over 64 lights, those that matter where the camera is stay (brightness times the square of range over distance; one already kept
counts a quarter more, so the set does not flicker), in the order of their entities.

1. `job/soft-update` (compute): uploads what changed (pages, table, instances, fields, lights) from a 4 MB staging ring, then lights
   the listed pages and copies the result over the cache. Once per frame, whatever the number of cameras.
2. `job/soft-gather` (compute): one ray for each area of 4x4 pixels (`"on"`; 2x2 with `"high"`) from the prepass position along a
   cosine-distributed direction, written to the whole area: the cache at the hit, or the sky. With 4x4 areas the ray starts in another
   2x2 block each frame (all four in four frames; a block that shows the sky gives its turn to the first that does not), and the
   denoiser's history joins them. The dispatch covers the areas, not the pixels: a GPU runs a pixel that a dispatched group skips at
   nearly the cost of a traced one.
3. The denoiser of the ray tracing effects (`rt_denoise.h`, the diffuse signal, half resolution) filters it in time and space.
4. In the main pass, after the opaque meshes: `(signal - ambient(normal)) * albedo * occlusion` is added (in two draws on a target
   without negative values), before the ambient occlusion and the fog.

## Numbers and limits

Buffers: pages 12 MB, fields 16 MB, lit points 2 x 16 MB, staging 4 MB, instances 256 KB, table 64 KB. All are made when the first
scene asks and released 60 frames after the last one that did.

Time at 1080p on an Apple M5 (market scene of the example `clockwork-courier` with 13 lamps, 200 meshes, 2800 pages), measured as the
difference of frame wall time: Metal has no per-pass GPU timers here. The effect costs about 9 to 12 ms with `"on"` and 17 to 20 ms
with `"high"`. Of 9 ms with `"on"`: the gather about 4.5 ms, the denoiser about 3 ms, lighting 48 pages about 1.5 ms; the CPU part is
under 0.5 ms a frame. The denoiser works at half resolution, finer than the one ray per 4x4 pixels needs: that is where to work
next.

## Not done

- Skinned meshes are not in the world. Capsules from bones or a ragdoll were looked at and left out: a character changes every frame,
  which would keep every page's light converging for a shadow the screen-space occlusion already hints at.
- Reflections that trace these fields are a consumer of their own; so is a path through water.
- Metals get no diffuse light and nothing else from the trace.
- There is one traced world per renderer, composed round the first camera that traces in the frame: the other views of a split
  screen share it, and one far from the first sees a coarser one, or none. `CameraView` textures and `camera.capture` are drawn
  without software rays, so they neither move the world nor show the effect.
