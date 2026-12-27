Part of [RENDERING.md](../RENDERING.md) and [Light probes](RENDERING_LIGHT_PROBES.md): one component that gives a whole level its bounce
light, with probes that place themselves.

# Rendering: probe volumes (M126.2)

A `LightProbeGroup` is a grid you size and place by hand. A **`ProbeVolume`** places its probes itself: dense next to the walls, floors and
props that receive light, sparse in the open air, none inside solid geometry. `lightmap.bake` bakes them, and they follow the hour of the day
and the sky of the scene.

**What reads them today:** meshes without a lightmap (moving objects, skinned meshes, `lightmapScale` 0) get the light at their probe point,
exactly as they do from a `LightProbeGroup` ([who receives them](RENDERING_LIGHT_PROBES.md#who-receives-them)). Lightmapped meshes keep their
lightmap. The volume does not yet light pixel by pixel, and a world's cells do not yet load their parts of it one by one (see "Not done yet").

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
| `mode` | `baked`, the only one so far |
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
| `hours` | hours of the day to bake, for example `[6, 9, 12, 17, 20, 0]`: needs a `TimeOfDay` |

Up to 64 active volumes. Where two overlap, the one with the finer probes at that point wins (the same spacing: the first by entity id); what
it does not cover is left to the next, and then to the `LightProbeGroup`s. Past its bricks a volume's light fades to nothing over one cell
(the spacing of the brick it fades from), so there is no step at a face.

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
  light. The reader blends the two sets around the present hour, round the clock. An HDRI sky is the same picture at every hour.

A volume is **stale** (`render.light_probes`) when its fields or the static geometry changed since the bake: which meshes there are, where
they are, what their files hold and whether they cast shadows. Lights, sky and materials are not compared: bake again after changing them.

## The file

A scene without a `ProbeVolume` writes the same version 1 `.probes` file as before. With one, it is version 2: the groups as in version 1,
then a directory of the volumes, then their bricks in **chunks**, one per world cell (`StreamedWorld.world`) that holds a brick's centre, or
one for the whole volume. Each chunk is complete on its own, with its offset, size and checksum in the directory. Probes on the border of two
cells are stored in both. The values of a chunk are half floats.

A probe takes 348 bytes in the file with one set of light (294, plus 54 for each hour more; without `skyOcclusion` 18 less), a brick 141.
Probes are dense on both sides of a wall, so count them with `probes.preview`: a closed room of 12 x 3 x 6 m with a wall inside has 6,799
probes (2.4 MB) at `minSpacing` 1 and 28,501 (10 MB) at 0.5.

## Commands

- `probes.preview` places the bricks and reports counts, bytes and warnings. No rays.
- `lightmap.bake`, `lightmap.bake_start`: bake (deterministic: the same scene gives the same file, with any number of threads). A bake
  that would have no lightmap and no probe (an empty box, say) is an error that says why, and writes nothing.
- `render.light_probes`: `volumes: [{id, bricks, probes, invalid, moved, levels: [{spacing, bricks}], hours, bytes, enabled, stale}]` and
  `unbakedVolumes`.

The volumes have no editor gizmo yet: `showGizmo` is stored for it.

## Not done yet

Per-pixel light from the volumes (static meshes without a lightmap, large moving objects, fog), loading a streamed world's chunks one by
one, probes that update while the game runs, and editor gizmos. A baked volume does not change when a wall breaks or a lamp moves: use a
`RealtimeGI` grid for that.
