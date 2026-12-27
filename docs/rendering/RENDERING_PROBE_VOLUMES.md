Part of [RENDERING.md](../RENDERING.md) and [Light probes](RENDERING_LIGHT_PROBES.md): one component that gives a whole level its bounce
light, with probes that place themselves, baked or captured while the game runs.

# Rendering: probe volumes (M126.2)

A `LightProbeGroup` is a grid you size and place by hand. A **`ProbeVolume`** places its probes itself: dense next to the walls, floors and
props that receive light, sparse in the open air, none inside solid geometry. `lightmap.bake` bakes them, and they follow the hour of the day
and the sky of the scene. With `mode: "realtime"` no bake is needed: the renderer captures them
([In real time](#in-real-time)).

**What reads them:** every lit surface but water, pixel by pixel: meshes (opaque and transparent, skinned, instanced, terrain, foliage),
graph materials and `surface()` shaders, billboards and canvases that receive light, and the volumetric fog
([what each pixel gets](#what-a-pixel-gets)). Without a GPU (`render.light_probes`) the volume is read on the CPU, per object.

## Which to use

| The game | Use |
|---|---|
| Geometry and lamps that stay; the best light for the least time, on any device | `ProbeVolume`, `baked` |
| The same with a day and night cycle | `baked` with `hours` |
| Walls that break, doors, lamps switched on and off, levels built while playing | `ProbeVolume`, `realtime` |
| A small box of that, with one spacing everywhere | `RealtimeGI` ([Light probes](RENDERING_LIGHT_PROBES.md)) |

Do not put a `RealtimeGI` and a `ProbeVolume` over the same space: a surface the volume covers takes the volume, and
the grid's captures are paid for nothing.

## What you set

1. Add a `ProbeVolume` component to one entity. An empty one covers every static mesh that receives light.
2. Try the placement without baking: `probes.preview` gives, per volume, the bricks and probes at each spacing, the bytes of the file and the
   warnings. It reads the meshes, needs no graphics and writes nothing.
3. Bake: `lightmap.bake` (or **View > Lightmap > Start**). The volumes are baked in the phase `probes`, after the pages, into the same
   `<name>.lightmap.<hash>.probes` file as the `LightProbeGroup`s. A scene with a volume and no mesh to lightmap is a valid bake. The result
   lists each volume under `probes.volumes`: `{id, bricks, probes, invalid, moved, hours}`.
4. `render.light_probes` shows what the file holds (needs graphics), and with `{"entity": "Player"}` the light that mesh receives.

The fields (ranges and defaults are in the component reference, `factoria docs components`):

| Field | What it does |
|---|---|
| `mode` | `baked` (from `lightmap.bake`) or `realtime` (captured while the game runs) |
| `fitScene` | on: the volume covers the static geometry that receives light. Off: only the box `size` around `offset` |
| `size`, `offset` | when `fitScene` is off, the box: `size` metres around the entity's world position plus `offset` |
| `minSpacing` | metres between probes next to the geometry (1) |
| `maxSpacing` | metres between probes in the air (8). It is `minSpacing` times 1, 2, 4, 8, 16, 32 or 64 |
| `density` | how far from the geometry probes stay dense, in cells of their brick (0 to 8, default 1) |
| `skyOcclusion` | keep apart how much sky each probe sees, so the light follows the sky of the scene (on) |
| `intensity` | a gain on the light, applied when it is read (0 to 16) |
| `bounce` | how much of the light after the first bounce is kept (0 to 1) |
| `backfaceTolerance` | the share of back faces above which a probe counts as inside geometry (0.25) |
| `maxDistance` | how far a probe measures the walls around it, in metres (30) |
| `showTags`, `hideTags` | which meshes the volume places probes around (all of them still block light) |
| `hours` | hours of the day to bake, for example `[6, 9, 12, 17, 20, 0]`: needs a `TimeOfDay` (`baked` only) |
| `probesPerFrame` | `realtime`: probes captured a frame, 1 to 32 (4) |
| `resolution` | `realtime`: texels per side of each capture face, 16 or 32 (16) |
| `hysteresis` | `realtime`: how much of a probe's old value a capture keeps, 0 to 0.99 (0.9) |

Up to 64 active volumes. Where two overlap, the one with the finer probes at that point wins (the same spacing: the first by entity id); what
it does not cover is left to the next, and then to the `LightProbeGroup`s. Past its bricks a volume's light fades to nothing over one cell
(the spacing of the brick it fades from), so there is no step at a face.

## In real time

With `mode: "realtime"` the probes are placed as a bake places them, on a job when the scene loads (a replay, a headless
run and the editor wait for it), or taken from the scene's `.probes` file when it holds this volume and the volume is not
stale (in a streamed world, whenever the file holds it). The renderer then captures them as it captures a `RealtimeGI` grid: six small faces of the scene around each
probe, with the lights and the sky of that frame, and the light of the picture before for the next bounce.

- **One budget** with `RealtimeGI`: 32 probes a frame for both at most, the grids first, but while a volume has probes
  waiting they leave it one; `probesPerFrame` and the graphics preset's `realtimeGiProbesPerFrame` cap a volume's share
  (2 low, 4 medium, 8 high). A run that is not exact also stops planning captures for a frame when planning them has taken
  too long.
- **Order:** probes never captured first (the coarse bricks before the rest), then those a camera sees near by, then those
  near a change, then the rest, the longest waiting first. With more waiting than a frame takes, a quarter of its captures
  goes to whoever has waited longest wherever it is, so a clock that runs does not leave the probes out of sight behind for
  good. A brick is shown once all its probes have been captured: until
  then the coarser brick over it shows, and before the first one the volume gives nothing and the sky and ambient light
  answer.
- **Changes.** A `Light` (where it is, type, colour, intensity, range, cone, size, shadows), the sky fields of the scene,
  a mesh (where it is, its mesh, material and texture, colour, tint, emissive, shadows) and a volume's `bounce` or
  `resolution` make every probe capture again, those near the change first. A volume's `intensity` needs no capture: the
  next frame shows it. A mesh field that a script, an animation or C++ code assigns in place (no command, no `entity.set`)
  is found within a few frames: 4,096 meshes are compared a frame, all of them in an exact run. A probe blends each capture by `hysteresis` and settles after the captures that leave less than 1/64 of
  the old value (40 at 0.9, 6 at 0.5); the last one replaces it.
- **A still scene** settles, and then captures and uploads nothing. Something that always moves keeps the captures running.
  (A `RealtimeGI` grid never settles: it captures every frame.)
- **Placement** follows the component and the scene, not the geometry: a wall that goes gets new light from the probes
  already there, and one that appears leaves the probes inside it dark until the scene is loaded or the volume edited.
  In a streamed world with no `.probes` file this is a limit to plan for: the probes are placed round the meshes that are
  loaded then, and a cell that arrives later gets none for its own. Bake such a volume (`lightmap.bake`): the file holds
  the probes of every cell, and its light is still captured while the game runs.
- **Snapshots and replays** keep no capture, as with `RealtimeGI`: it is picture state, rebuilt by the frames drawn after.
  A test reads `render.light_probes` after each step until `captures.settled` before it compares a picture; a screenshot
  does not wait for captures.
- **Without RGBA16F blending** (some WebGL2 and GLES3 devices) nothing is captured: the volume shows the light of its baked
  file if the scene has one, else the sky and ambient light, and the log says so once. For those devices bake it too.

## Hours

With `hours`, the file holds one set of light per hour and the GPU holds all of them. The picture blends the two sets
around the hour of the `TimeOfDay`, round the clock (23:54 and 00:06 both read the set of 0). What is shown is a function
of the hour alone: two runs at the same hour show the same, and a jump of the clock (a cutscene, a loaded game) is in the
next frame drawn. While the clock moves, the light of every block in the pool is redrawn on the GPU (no block is uploaded
again); with a stopped clock nothing is done. A streamed cell brings its hours with its chunk. Each hour beyond the first
adds memory: 1,690 probes take 2.4 MB of source image with one set and 4.3 MB with four (`render.light_probes`
`pool.bytes`).

## Where the probes go

Probes come in **bricks** of 4 x 4 x 4 that span 3 cells on each side. A brick of level L has its probes `minSpacing * 2^L` apart. The bake
starts with the coarsest bricks around the geometry and splits one into eight while a static triangle is within `density` of its cells;
neighbouring bricks differ by one level at most, and two bricks that touch share their probes. The lattice is aligned with the world and
starts 0.375 `minSpacing` off the origin, so floors and walls on whole numbers do not run through probes. The lattice and the box of a volume
with `fitScene` off are along the world axes: turning or scaling the entity changes neither.

The geometry that places probes is every active `MeshRenderer` with `receiveGI` and `contributeGI` on that is not `unlit`, passes
`showTags`/`hideTags` and does not move (no `RigidBody3D` other than a static one on it or above it). Other static meshes still block light. A volume needs no lightmap UVs:
a mesh that cannot be lightmapped (more than 250,000 triangles and no `TEXCOORD_1`) is in the bake with its plain triangles.

A volume holds at most 65,536 probes and 4,096 bricks. A volume that would pass that gets coarser finest bricks, and a warning names the
`minSpacing` that fits; only a level too big for the coarsest bricks is an error.

A probe inside closed geometry is **moved** out through the nearest back face (at most 0.45 of its cell); one that cannot get out is
**invalid** and lights nothing. A brick wholly inside geometry is dropped.

## What is stored

Each probe keeps its light as nine spherical-harmonics coefficients per colour channel, and how far the walls around it are (the mean and
mean squared distance over an 8 x 8 map of directions). The distances stop light from leaking through thin walls: a point reads only the
probes that can see it.

- **Lights.** As the lightmap: a `baked` light gives direct light and bounces, a `mixed` light only its bounce, a `realtime` light nothing.
- **Sky.** With `skyOcclusion`, the direct view of the sky is not in the baked light. Each probe keeps how much sky reaches it from each
  direction, directly or off one surface, and the sky of the *present* scene is added when the light is read: `ambientLight`, or `skyColor`
  and `horizonColor`, or the baked environment map times the present `environmentIntensity`, whichever the bake used. The first bounce of
  the sky follows it too, counted as grey (by the luminance of the surface it bounces off); the sky light of the second bounce and later
  stays as baked.
- **Hours.** With `hours`, one set of light per hour: the sun and the moon where the `TimeOfDay` puts them at that hour, and its ambient
  light ([Hours](#hours)). An HDRI sky is the same picture at every hour.

A volume is **stale** (`render.light_probes`) when its fields or the static geometry changed since the bake: which meshes there are, where
they are, what their files hold and whether they cast shadows. Lights, sky and materials are not compared: bake again after changing them.

## The file

A scene without a `ProbeVolume` writes the same version 1 `.probes` file as before. With one, it is version 2: the groups as in version 1,
then a directory of the volumes, then their bricks in **chunks**, one per world cell (`StreamedWorld.world`) that holds a brick's centre, or
one for the whole volume. Each chunk is complete on its own, with its offset, size and checksum in the directory. Probes on the border of two
cells are stored in both. The values of a chunk are half floats.

A probe takes 348 bytes in the file, plus 54 for each hour beyond the first (18 less without `skyOcclusion`), a brick 141.
Probes are dense on both sides of a wall, so count them with `probes.preview`: a closed room of 12 x 3 x 6 m with a wall inside has 6,799
probes (2.4 MB) at `minSpacing` 1 and 28,501 (10 MB) at 0.5.

## What a pixel gets

The baked light of an object is taken from the first of these that has it: its **lightmap**, the **ProbeVolume** at the pixel, a
**RealtimeGI** grid, a **LightProbeGroup**, the ambient light. A volume takes the share it covers (1 inside its bricks, fading to 0 over one
cell past them) and leaves the rest to the next. A mesh with `receiveGI` off reads none.

- The pixel reads one brick: the 8 probes around it, each weighed by the distance the probe measured toward the pixel (so light does not
  pass through walls), by how far it faces the surface, and after a small step off the surface toward the normal and the camera. On a face
  two levels share, the light blends within the last cell of the finer one.
- Near a corner of a closed room with walls thinner than the probe spacing, a probe on the far side of a wall can still be within a cell of
  the pixel and give a little light: use a finer `minSpacing` or a thicker wall where that shows.
- A thin floating floor (a slab thinner than the probe spacing with open air below it) has probes under it that see the sky, and they can
  lighten a narrow band of the floor at the foot of a dark wall: give the floor a solid body below, or use a finer `minSpacing`.
- **Sky.** With `skyOcclusion` the pixel adds the present sky to the baked light, so changing the sky or the hour uploads nothing.
- **Reflections.** The volume holds no sharp directions: a rough surface's reflection of the sky and the probes is darkened where the
  volume sees less light than the open air. Smooth surfaces keep their reflection.
- **Fog.** The volumetric fog takes its ambient light from the finest volume at four points of each ray, from the same bricks a
  surface reads there, without the directional detail.
- 3D particles take no probe light, of a volume or of a group.
- A view reads at most 8 volumes, the nearest to the camera.

## On the GPU

The probes a view needs are kept in a **pool** of blocks in the light probe atlas, shared by all cameras (and both eyes):
`probeVolumeBlocks` of the graphics preset ([UPSCALING_PRESETS.md](../UPSCALING_PRESETS.md)), 8,192 on desktop and 2,048 at most on mobile
and web. When everything fits, the camera does not matter. When it does not, each part of the volume keeps a coarse brick (the finest
spacing whose probes take a quarter of the pool at most), and the parts nearest the cameras get all their probes while they fit, so a
surface is never left without light by a full pool. The first frame after a load uploads the coarse level of everything, and in a
streamed world the frame a cell's chunk arrives uploads its coarse level (up to a quarter of the pool); the rest arrives at 32
blocks a frame. A screenshot or a capture by command waits for every block the pool's plan asks for. That plan is the game cameras': where the pool
is short, a screenshot from another camera shows the parts far from them at their coarse level. A reflection probe's capture by
command plans for the probe's position and those cameras together, and the picture takes its blocks back over the next frames. A still camera uploads nothing. A scene without a `ProbeVolume` draws as before: no pass, no texture, the same pixels.

A GPU that cannot make the pool's images gets a log line and half the blocks, down to 1,024; if not even those fit, the
volumes light no pixel and each object takes one value of the volume instead. The renderer asks again after a new bake or
another `probeVolumeBlocks`. On a GPU whose probe atlas is RGBA8 (no half-float target) it is always one value per object.

In a streamed world (`StreamedWorld`) the probes follow the cells. The renderer reads the header and the directory of the
`.probes` file with the scene, then the chunk of each world cell on a job when the cell loads, and gives its blocks back
when the cell unloads; a read still in flight is cancelled. A brick belongs to the cell that holds its centre; one outside
every cell of the world index is always read. The nearest cells are read first, four at a time, and two are taken in a
frame (a replay, a headless run and the editor wait for those two, so the same frames give the same state). A loaded cell
has no probe light until its chunk is in: `world.stream_status` `probesReady` says when everything of the loaded cells is
there, and a screenshot waits for it. It is about the picture: decide nothing of the simulation by it. Without world
streaming (the editor outside Play, a `cellSize` of 0 in the bake), and on a GPU that cannot light the pixels by volumes,
the whole file is read with the scene.

`render.debug_view {"view":"probeVolumes"}` paints each mesh by the brick its pixels read: green, yellow, orange or red by level (finest
first), a checker of the probe cells, magenta where probes are not used (inside geometry, or not loaded), dark where no volume answers.

## Cost

GPU frame at 1920 x 1080 on an Apple M5 laptop, a floor with 60 boxes and spheres under one sun without shadows, a box of
16 x 8 x 16 m with probes 2 m apart (405 in the grid, 640 in the volume's 10 bricks). The machine was also building, so
read the differences, not the last digit.

| Scene | 1 probe captured a frame | 8 a frame |
|---|---|---|
| no grid, no volume | 3.7 ms | 3.7 ms |
| `RealtimeGI` | 4.0 ms | 9 to 11 ms |
| `ProbeVolume` `realtime`, capturing | 5.2 ms | 10 to 13 ms |

| Scene | Frame |
|---|---|
| `ProbeVolume` `realtime`, settled | 5.8 ms |
| `ProbeVolume` `baked` | 6.0 ms |
| `baked` with four hours, clock stopped | 5.8 to 6.0 ms |
| `baked` with four hours, clock running | 5.9 to 6.3 ms |

A capture costs the same in both (0.6 to 1 ms here: the scene drawn six times), so `probesPerFrame` is what decides. The
volume's reading per pixel costs more than the grid's (about 2 ms here), which is what placing bricks and reading them per
pixel with occlusion costs.

## Advice

`project.validate` warns, and `render.light_probes` lists in `advice`, with the entity and the command that fixes it:

- a `baked` light in a scene without lightmaps that no baked `ProbeVolume` or `LightProbeGroup` can hold;
- `hours` without an active `TimeOfDay`, and a `TimeOfDay` over a baked volume with neither `hours` nor `skyOcclusion`;
- a `RealtimeGI` box over a `ProbeVolume`;
- a baked volume never baked, or older than the geometry of the scene;
- a pool too small for all the probes of the volumes (baked, or captured while the game runs), with the number wanted.

## Commands

- `probes.preview` places the bricks and reports counts, bytes and warnings. No rays.
- `lightmap.bake`, `lightmap.bake_start`: bake (deterministic: the same scene gives the same file, with any number of threads). A bake
  that would have no lightmap and no probe (an empty box, say) is an error that says why, and writes nothing.
- `render.light_probes`: `volumes: [{id, bricks, probes, invalid, moved, levels: [{spacing, bricks}], hours, bytes, enabled, stale}]`,
  `unbakedVolumes`, `realtimeVolumes`, `pool: {blocks, used, wanted, bytes}`, `captures: {settled, blocks, waiting,
  unsettled, done}` and `advice`.

## In the editor

With View > Show light probes on, the viewport draws the bricks of a baked volume as wire boxes, coloured by level as the debug view is,
where the component's `showGizmo` is on and its entity is active (512 boxes at most: a scene with more shows every second, third... one).

## Not done yet

A realtime volume keeps its placement while the geometry changes, and a change anywhere recaptures the whole volume (near
it first). Captures are not traced with rays.
