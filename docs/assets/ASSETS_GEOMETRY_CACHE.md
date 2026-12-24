# Assets: Alembic files and geometry caches

[Assets](../ASSETS.md) > [Assets: bringing files in](ASSETS_IMPORT.md) > Assets: Alembic files and geometry caches

A simulation (cloth, fluid, destruction, soft bodies) or any animation that no skeleton describes leaves the program that
made it as an Alembic file (`.abc`): the mesh of every frame. `assets.import` reads it, and the `.abc` itself never ships:
every export leaves `.abc` files out, wherever they are in the project.

```
assets.import {"source":"C:/sim/flag.abc","scale":0.01,"license":"CC0"}
assets.inspect {"path":"assets/models/flag.fageo"}
```

A deforming mesh becomes a geometry cache (`.fageo`), which a [`GeometryCache` component plays](#playing-a-cache). An
animation that only moves whole objects becomes a `.glb`, which is drawn and animated like any model. A cache can also be
[recorded from a scene of the game](#recording-a-cache); [which animation to use](#which-animation-to-use) compares it
with the others.

## What an import makes

The result is in `assets/models/` unless `path` says otherwise, and `details.result` and `details.why` say which it is.

| The file | The asset |
|---|---|
| No visible mesh changes shape, appears or vanishes: only the transforms are animated, or nothing is | `"model"`: a `.glb`. The object hierarchy is kept, and the animation is a clip named after the file (`details.clip`): a `MeshRenderer` with the file plus an `Animator` with that `clip` plays it. |
| A mesh deforms or changes its faces, a mesh appears or vanishes, or a transform shears | `"geometryCache"`: a `.fageo`. |

A `path` that ends in `.fageo` makes a cache of any file. A `path` that ends in `.glb` for a file that needs a cache is an
error that names the mesh.

Without `overwrite`, a destination that is already there is an `exists` error: at once when `path` names the file, and
otherwise as soon as it is known whether the result is a `.glb` or a `.fageo`, before any mesh is converted.

## Options

Alongside the arguments every import takes (`path`, `license`, `author`, `sourceUrl`, `ai`, `overwrite`):

| Argument | Meaning |
|---|---|
| `scale` | Metres per unit of the file (above 0, up to 1000000). Default 1. Files are often in centimetres: `0.01`. A result more than 50 m across is a warning that says so. |
| `upAxis` | The file's up direction: `y` (default), `z`, `x`, or with `-`. |
| `frontAxis` | The file's direction that becomes +Z. Default `z`, or `-y` when the up axis is `z` or `-z`. It must be at a right angle to up. |
| `fps` | Sampling rate, 0.001 to 1000. Default: the file's own rate when its samples are evenly spaced, otherwise exactly the times it has samples at. |
| `frames` | `[first, last]`: only these frames, both included. A frame number is the file's time times the sampling rate; a file whose samples are not evenly spaced needs `fps` too. A range partly outside the animation is cut, with a warning. |
| `precision` | The position step of a cache in metres, 1e-7 to 1000. Default 0.0001. No stored position is further than `precision` x 0.87 from the source's (`details.maxError` is what it came to); a larger step gives a smaller file. |

The axes turn the model and never mirror it. The conversion is deterministic: the same file and arguments give the same
bytes.

## What is read

Only Alembic files in the **Ogawa** container, which is what current programs write. A file in the older HDF5 container is
an error that says to export it again as Ogawa; so is a file that was cut short or never finished.

- **Transforms** (`Xform`): every operation (translate, rotate, scale, matrix), animated, and the flag that stops a node
  from inheriting its parent's.
- **Meshes** (`PolyMesh`): points, faces of any number of corners (triangulated), normals and UVs in any scope, indexed or
  not, the first colour set, face sets (each becomes a material slot named after it; other faces take `default`) and
  velocities (kept in a cache for meshes whose faces change). A mesh without normals gets smooth ones.
- **Subdivision surfaces** are read as their control cage, with a warning.
- **Visibility**, animated or not. A mesh hidden in every frame is left out, with a warning.
- **Instances**: an instance is imported as a copy of its source object and of everything under it, at the instance's own
  place in the hierarchy. Each copy counts against the limits below like any other object. In a `.glb` the copies share
  one mesh; a `.fageo` stores each of them. An instance whose source is not in the file is left out, with a warning that
  names it; instances that contain themselves are an error.

Not imported, each with a warning: curves, points, NURBS surfaces, cameras, lights, materials (slots keep their names; set
the materials in the engine) and every other mesh attribute.

Between two of the file's samples, points (when the faces are the same) and transform values are blended; faces, normals,
UVs, colours and visibility are those of the earlier sample.

## Size limits

An `.abc` is read piece by piece, never whole, so `importLimits.maxFileBytes` does not apply to it: a cache of several
gigabytes imports. What it asks for is still limited ([Assets: import limits](ASSETS_IMPORT_LIMITS.md)):
`importLimits.maxVertices` bounds the points and the face corners of one mesh, and 100 times that the points of all meshes
times the frames. A file may hold at most `importLimits.maxNodes` objects and properties, every copy of an instance
included. A cache holds at most 100000 frames, 4096 meshes, 2000000 mesh frames and 8388608 vertices in one mesh, and a
mesh at most 4095 face sets.
The frames of a `.fageo` are written one at a time next to the destination and moved into place when the import succeeds,
so a failed or cancelled import leaves nothing behind. A killed one leaves a `<name>.fageo.fa-tmp<pid>_<n>` file: exports
leave it out, and the next import of the same file removes it once it is ten minutes old.

## Playing a cache

A `GeometryCache` component draws a `.fageo`; the entity needs no `MeshRenderer`. In the editor, drag the file from the
asset browser onto the Viewport, or right-click the empty space of the Hierarchy, **Create geometry cache**, and set
`cache`. In a scene:

```json
{"id": "flag", "components": {
  "Transform": {"position": [0, 2, 0]},
  "GeometryCache": {"cache": "assets/models/flag.fageo",
                    "materials": {"cloth": "materials/cloth.material.json"}}}}
```

**The clock.** `time` is the number of seconds from the first frame: what is shown (before the start it shows the first
frame, past the end the last). While `playing` it advances in the
fixed step (a paused game stops it and `time.scale` applies) at `speed` seconds per second, backwards when negative.

- `loop`: `loop` (the default) wraps, `pingpong` turns around at both ends, `once` stops at the end (at the start when it
  plays backwards), sets `playing` to false and sends `geocache.finished` with `{id, cache}`
  (`world.on('geocache.finished', ...)` in a script).
- `startTime` and `endTime` limit what is played (0 = the whole file).
- `interpolate` (default true): a track whose faces never change blends positions and normals between two frames. A track
  whose faces change shows the nearest frame and, when the file has velocities, moves its vertices along them; without
  velocities it steps.
- To drive it yourself, set `playing` to false and write `time`: from a script, or with a property track of a
  [timeline](../animation/ANIMATION_TIMELINE.md) on `GeometryCache.time`. In the editor, dragging `time` in the
  Inspector shows that frame.

**How it looks.** `color`, `texture`, `metallic`, `roughness` and `normalMap` work as on a `MeshRenderer`, and the
vertex colours of the cache multiply them. `materials` gives a `*.material.json` to a slot by its name, `material` to
every other slot. `track` draws one track only. `castShadows` and `receiveShadows` are those of a mesh.

**Where it is drawn.** It goes through the passes of a mesh (colour, depth, shadows, reflection captures), is picked and
outlined in the editor and is culled by the bounds of its frame. A track's transform may mirror or shear. TAA and motion
blur get motion vectors from the vertices, or from the velocities when the faces change (none without them). Two limits:
it has no levels of detail, and ray tracing leaves it out (one warning), so it casts no ray-traced shadow and appears in
no ray-traced reflection; shadow maps and screen-space effects do see it.

**Reading and memory.** A small cache is [kept on the GPU](#playing-from-the-gpu); what follows is how the others (and
`playback: "stream"`) play. Frames are read from the file and decoded as they are needed, up to 4 ahead on worker threads
(in the playing direction, or along the last step of a `time` you move yourself), and entities that play the same cache
share them. At most 64 MiB of decoded frames are kept per cache and 192 MiB in all (24 and 64 MiB on Android, iOS and
the web); the frames that are needed now are kept even past those limits. Each entity also has vertex and index buffers of its own, sized for the largest frame of its tracks.

- A game window does not wait for a frame: it shows the last one that is ready. The one it asked for is shown as soon as
  it has been read, so the mesh keeps advancing when the reads are slower than `time`, skipping frames. Screenshots,
  headless runs (recordings and tests with them), the editor and the first frame of an entity do wait, so their pictures
  are exactly the frame of `time`.
- A file that is removed or damaged while it plays logs one error and the last geometry stays.
- `assets.inspect` gives what a cache takes (`geometryCache.memory`), `game.render_stats` the totals (`geometryCaches`,
  `geometryCacheVertices`, `geometryCacheBytes`) and the profiler `geometryCacheMB`.
- `factoria validate` reports a missing cache or material file, a slot or track the cache does not have and an `endTime`
  that is not after `startTime`. In a project for Android or iOS it warns about a cache whose frames are too large to read ahead (over
  4.8 MiB each).

## Playing from the GPU

`GeometryCache.playback` says where the frames of a track are while it plays. The picture, the shadows, the motion
vectors, picking and culling are the same both ways.

| `playback` | What it does |
|---|---|
| `auto` (default) | `gpu` when the frames of the tracks the entity plays take 32 MB or less together, else `stream`. |
| `stream` | Frames are read and decoded as they play, as above. Any cache, of any length. |
| `gpu` | Every frame is in one texture, and the vertex stage blends the two around `time`. A track that cannot, streams. |

From the GPU nothing is read and no vertex is touched on the CPU while it plays, and the entities that play the same
track with the same material are drawn in one instanced call, each at its own `time`: a field of flags, grass or fish.
The price is memory, and reading all the frames of a track once. A running game never stops a frame for that: the
track streams while its frames are read and decoded on the job system's workers, the image is uploaded a piece per frame,
and then it changes over. Screenshots, tests and offline capture wait, so their frames are exact.

A track plays from the GPU when:

- its topology, UVs and vertex colours are the same in every frame, and its transform does not mirror it in some frames
  only;
- its frames take 256 MB or less: 32 bytes per vertex and frame, 48 when the component has a `normalMap`, `material` or `materials`
  (frames with the same vertices and transform are stored once);
- the entity has no `Shells`, and no material of it is a `"mode": "full"` shader or reads compute buffers;
- there is room for it: all the tracks held on the GPU, of every cache, take 512 MB at most (128 MB on Android, iOS and
  the web), textures and buffers together. They get it in the order they are first drawn; one that does not fit streams
  until there is room, and under `gpu` the log says so once.

The frames stay on the GPU for about 600 frames after the last entity that plays the track is gone, so an effect that
comes and goes does not read the file again; they are dropped earlier to make room for another track.

`assets.inspect` gives, for each track, `playback`: what `auto` takes (`auto`), whether `gpu` is possible
(`gpuAllowed`), the size of its frames (`gpuFrameBytes`, without tangents) and why not (`reason`). `factoria validate`
warns about `playback: "gpu"` on a cache that cannot. `game.render_stats` counts these frames in `geometryCacheBytes`,
and the memory report lists them as `vertexAnimations` and `vertexAnimationBytes`. A file that changes on disk is read
again when it is reloaded; one that is removed while it plays from the GPU goes on playing.

## Recording a cache

`model.bake_cache` records what an entity draws while its scene is simulated: a skinned character, morph targets,
[spring bones](../animation/ANIMATION_3D.md#spring-bones), transforms animated by scripts or timelines, and procedural meshes a script changes.

```
model.bake_cache {"entity":"Flag","duration":2,"fps":30,"path":"assets/flag.fageo"}
```

It simulates a **copy** of the open scene (or of the file `scene`), so the open one is not touched, runs it `start`
seconds, then writes one frame every `1/fps` s for `duration` seconds, both ends included. The entity and everything
under it are recorded (`children: false` = it alone), one track for each entity with a `MeshRenderer`, placed relative
to where the recorded entity started. The answer's `component` holds the `GeometryCache` fields that draw the cache like
the recorded entities; `replace: true` also adds such an entity and deactivates the recorded one. With
`children: false` it is refused when a child has a mesh, a light or a collider, since deactivating the entity would take
them away: record them too, or move them out with `scene.set_parent` first. The file records in `assets.json` what it was
made from, with the origin, AI use, license and authorship recorded for the models of the meshes in it.

The same scene gives the same bytes. Frames are written one at a time, so only one frame of the meshes is in memory, and a
cancelled or failed recording leaves nothing.

It reads vertices on the CPU, so it refuses, saying why, what only the GPU moves: GPU instances
(`MeshRenderer.instances`), a material that moves vertices in its vertex stage, and the wind of a plant. Record without
the material and put it on the `GeometryCache`. Voxel meshes are refused too. Sprites, text, particles and the other
visuals under the entity are left out, and so are the pictures inside a model and the `MeshRenderer` fields a
`GeometryCache` does not have: each is a warning.

## Which animation to use

| The motion | Use | Why |
|---|---|---|
| A character or creature with joints | Skeleton (`Animator`) | Small files; clips blend, layer and retarget, and IK works on it. |
| A few shapes of one mesh mixed by weight (faces, damage) | Morph targets (`MorphWeights`) | Each weight is set on its own at run time. |
| A simulation or any deformation with no skeleton (cloth, fluid, destruction), long or with changing faces | Geometry cache, `stream` | Plays any length with a few frames in memory; each entity costs CPU and a draw. |
| A short loop seen many times (crowds, flags, grass, fish), constant topology | Geometry cache, `gpu` (vertex texture) | No CPU work per frame and instanced draws; all frames stay in GPU memory. |

A cache is a recording: nothing in it reacts to the game. Keep the skeleton or the spring bones when it has to.

## The .fageo format

Version 1. Every number is little-endian; `f32` and `f64` are IEEE 754. A string is a `u16` byte length (4096 at most)
and UTF-8. A transform is 12 `f32`, the columns x, y, z and translation of a 3x4 matrix. Positions are in metres,
right-handed, +Y up; triangles are counter-clockwise from the front; uv (0, 0) is the top left. In a pack the file is
stored uncompressed, so that a frame can be read from the middle of it.

**Header** (64 bytes): the magic `46 41 47 45 4F 0D 0A 1A` ("FAGEO"), `u32` version, `u32` flags (0), `u64` file size,
`u64` size of the frame table, `u64` offset of the chunk table, `u32` frame count, `u32` track count, `u32` chunk count,
`u32` 0, `f32` precision, `u32` 0.

**Frame table** (right after the header): the `f64` time of every frame in seconds, strictly increasing, the first one 0;
then for each track (a mesh):

- name, `u16` material count (1 or more) and their names;
- `u32` flags: 1 constant topology (every frame has the same vertex count, indices and submeshes), 2 normals, 4 UVs,
  8 colours, 16 velocities, 32 one transform for all frames, 64 one visibility for all frames;
- `u32` most vertices and `u32` most indices of any frame;
- the bounds over all frames (`f32` x 3 minimum, x 3 maximum), in the cache's space;
- with flag 32 the transform; with flag 64 a `u8` visible;
- for every frame: `u32` geometry chunk, `u32` topology chunk, the bounds of the frame, the transform unless flag 32, a
  `u8` visible unless flag 64.

**Chunk table** (at the end of the file): for every chunk `u64` offset, `u32` stored size, `u32` size once decompressed,
`u32` codec (0 stored, 1 zstd), `u32` 0. Two frames or tracks with the same data name the same chunk, so what never
changes is stored once. No chunk needs another one: any frame is read on its own.

**Topology chunk:** `u32` vertex count, `u32` index count, `u32` submesh count, `u32` attributes (4 UVs, 8 colours); the
submeshes as `u32` material, `u32` first index, `u32` index count; the indices, each the zigzag of its difference from
the one before (the first from 0); then the UVs (2 `f32` per vertex) and the colours (4 `f32` per vertex, rgba).

**Geometry chunk:** `u32` vertex count, `u32` streams (2 normals, 16 velocities), `f32` x 3 origin, `f32` step. Then:

- positions: `q = round((p - origin) / step)` per axis (`p = origin + q * step`), each stored as the zigzag of its
  difference from the same axis of the vertex before, all x, y, z of a vertex together;
- normals: octahedral, two signed 16-bit values per vertex (32767 is 1), each the zigzag, in 16 bits, of its difference
  from the same component of the vertex before;
- velocities: 3 `f32` per vertex, in metres per second.

Every array of a chunk (indices, positions, normals, UVs, colours, velocities) is stored by **byte planes**: the lowest
byte of all its values, then the next byte of all of them, and so on. "zigzag" maps a difference d to
`(d << 1) ^ (d >> 31)` (`>> 15` for the 16-bit ones), so that small differences of either sign are small numbers.

## Reading it from C++

`GeoCache::open(path)` reads the header and the tables, not the frames; `info()` has the times, the tracks and the bounds,
and `frame(track, i)` what the table says about one frame (transform, bounds, visibility and chunk numbers: the same
number is the same data). `read_frame(track, i, out)` decodes one frame and may be called from worker threads;
`sample(time)` gives the two frames around a time and the blend between them. Every value of a file is checked: a damaged
file is an error that says to import the source again.
