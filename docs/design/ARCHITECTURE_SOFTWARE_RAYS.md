# Rendering: software rays (M126.3)

A world a GPU can trace without ray-tracing hardware, and one consumer of it: a half-resolution diffuse gather. The user side is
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

Fields are built when a mesh first enters the world, not by the importer: one mesh's geometry is read per frame, a mesh of up to 2000
triangles builds at once, a larger one in a job (cancelled when the world is released). Meshes made at run time (procedural,
broken pieces) go the same way and are not cached. A mesh whose geometry changes gets a new field.

## The clipmaps

Four levels round the first camera of the frame, each a window of 16 x 16 x 16 pages of 8 voxels: voxels of 0.25, 0.5, 1 and 2 m, so
windows of 32, 64, 128 and 256 m. A page exists only where a surface can be within a voxel of it, and stores 9 x 9 x 9 values (the
border repeated) of 16 bits of distance over -4 .. +4 voxels of its level plus the 16-bit index of the instance that is nearest, and
16 header words: whether every mesh near it has its field, and the lights that reach it (8 at most). 745 words; the pool has 4096
slots (12 MB).

A table per level maps a page to its slot, addressed toroidally: a window that moves keeps what it has and only the pages that came
in are composed. Positions are kept in the floating origin's absolute coordinates, so an origin shift rebuilds nothing.

Each frame the world is told everything that is in it; what changed, came or went dirties the pages of its box, old and new. Dirty
pages are composed nearest first, finest level first, 96 per frame at most. Terrain is composed from its height field, not from a mesh.

## Tracing

`soft_march` walks the finest window that holds the point. An empty page is skipped whole. In the finest level, within 1.5 voxels of a
surface and for the first 8 m of a ray, it samples the own fields (or exact boxes) of the instances that are nearest at the 8
corners of the voxel, so near geometry is as fine as its field; elsewhere it steps through the page values. An instance that is
nearest at no corner is smaller than the voxel; farther than 8 m a hit is taken a voxel wide, so the pages are enough. A step is the
value minus 0.87 voxels. 96 steps at most; a ray that runs out counts as a
hit, so light never passes what the march could not cross. `ClipWorld::trace` is the CPU twin of the march over the pages.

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
a page then rests. A change anywhere in the world (a mesh or a light that moved) starts every page's updates again, with the value
it has counting half, because a wall that goes lights pages far from it. A cell whose nearest instance changed starts from the new
value. 48 pages a frame, never lit first, then the longest without an update, nearest level first: a world where something
always moves lights every page in turn, at the same cost per frame.

Why 48 updates: each update carries the light one bounce on, and in a room of albedo 0.8 what is left of a removed lamp after `n`
updates is about `0.9^n` of it: 1% after 40.

## The frame

1. `job/soft-update` (compute): uploads what changed (pages, table, instances, fields, lights) from a 4 MB staging ring, then lights
   the listed pages and copies the result over the cache. Once per frame, whatever the number of cameras.
2. `job/soft-gather` (compute): per 2x2 pixels, one ray from the prepass position along a cosine-distributed direction: the cache at
   the hit, or the sky.
3. The denoiser of the ray tracing effects (`rt_denoise.h`, the diffuse signal, half resolution) filters it in time and space.
4. In the main pass, after the opaque meshes: `(signal - ambient(normal)) * albedo * occlusion` is added (in two draws on a target
   without negative values), before the ambient occlusion and the fog.

## Numbers and limits

Buffers: pages 12 MB, fields 16 MB, lit points 2 x 16 MB, staging 4 MB, instances 256 KB, table 64 KB. All are made when the first
scene asks and released 60 frames after the last one that did.

Time at 1080p on an Apple M5 (market scene of the example `clockwork-courier` with 13 lamps, 200 meshes, 2800 pages), measured as the
difference of frame wall time: Metal has no per-pass GPU timers here. The gather's march costs about 17 ms, the prepass attributes,
denoiser and apply about 5 ms, lighting 48 pages about 2 ms; the CPU part is under 0.5 ms a frame. The march is where to work next.

## Not done

- Skinned meshes are not in the world. Capsules from bones or a ragdoll were looked at and left out: a character changes every frame,
  which would keep every page's light converging for a shadow the screen-space occlusion already hints at.
- Reflections that trace these fields are a consumer of their own; so is a path through water.
- Metals get no diffuse light and nothing else from the trace.
- The traced world follows the first camera of the frame; a second camera far from it sees a coarser one, or none.
