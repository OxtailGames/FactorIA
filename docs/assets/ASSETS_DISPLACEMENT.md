# Displacement maps

A height picture on a `MeshRenderer` builds real geometry on a static mesh: the silhouette, the shadows, the
reflections, the probes, ray tracing and (when asked) the collider see the relief. There is no parallax trick: the
mesh is subdivided and its vertices are moved.

## Recipe

```json
"MeshRenderer": {
    "mesh": "assets/models/wall.glb",
    "normalMap": "assets/textures/rock_normal.png",
    "displacementMap": "assets/textures/rock_height.png",
    "displacementScale": 0.25
}
```

and, to draw it with level of detail by distance, in `factoria.json`:

```json
"render": {"meshClusters": true}
```

These are fields of `MeshRenderer`, next to `normalMap` and the other standard maps, not of a `.material.json`
(that file is for a custom shader).

| Field | Default | Meaning |
|---|---|---|
| `displacementMap` | `""` | The height picture. A 16-bit PNG is read with its 16 bits |
| `displacementChannel` | `"r"` | The channel that holds the height: `r`, `g`, `b` or `a` |
| `displacementScale` | 0.05 | Metres of the model from the map's 0 to its 1; 0 displaces nothing |
| `displacementMiddle` | 0.5 | The value of the map that does not move the surface |
| `displacementError` | 0 | How far the geometry may be from the map, in metres; 0 = chosen from the scale |

Every point moves by `(height - displacementMiddle) * displacementScale` along the smooth normal. The map is read with
the mesh's UVs tiled by `uvScale`, like the base texture. Metres are those of the model: an entity scaled 2x has a
relief twice as deep.

## Where the geometry comes from

Each pair of a mesh and these fields is one cluster file, `.factoria/cache/displacement/<hash>.fclu`. Entities with the
same mesh and the same fields share it. It is made again when the mesh, the picture, a field, the triangle limit or the
builder changes, and its bytes are the same on every platform and with any number of threads.

The renderer makes it in a job. The flat mesh is drawn until a coarse version of the relief is ready, and that one
until the whole file is. Changing the map or a field in the editor goes through the same steps. The job helps itself
with a third of the job threads, and a finished version goes to the GPU 4 MiB a frame; it is drawn from the frame it
is whole. A mesh with buffers of its own (no shared geometry buffers) goes up a whole buffer at a time.

A script or a slider may change the fields every frame: a new value is baked once it has held for 9 frames (150 ms at
60 frames per second) or when a first version that was running ends, and the last surface that was ready stays on
screen meanwhile. A surface nothing has used for 600 frames is freed, and so is a collision shape after 600 physics
steps. A field that is NaN or infinite draws the mesh flat and warns once, naming the entity.

The cache folder holds 2 GiB: after a bake over that, the renderer deletes the files used longest ago, never those of
the pairs it is showing or of the pairs the project's scene and prefab files write out.

`assets.bake_displacement` makes the files ahead of time and reports each one's triangles, size, time and the error
reached. It lists the pairs it skipped and why.

Vertices at the same position (UV seams, hard edges, borders between parts and materials) move by one vector, the
average of their heights along the average of their normals, so no crack opens: the edge of a cube moves diagonally,
not with either face. Normals and tangents are made again; keep the `normalMap` for the detail the triangles do not reach.

Where two sides of a mesh share their points with opposite normals (a two-sided card or plane), those points cannot
move both ways and stay: give the surface one side and a double-sided material, or a thickness. A mesh without UVs
reads the map at one point, so it only moves evenly. `material.check` says either (`displacement_ignored`), and so does
a warning when the pair is baked.

## What else sees the relief

Software rays (shadows, global illumination and reflections without ray tracing hardware) trace a distance field made
from a coarse version of the relief; the flat mesh's field stands in while it is being made. Picking in the editor, the
pointer on a mesh that shows a render target, the probe bake and `world.bake_hlod` use the relief within the file's
error, the same whether its file is in the cache or not.

While a game is played (not in a replay, a headless run, a network session, a run that records its input or a game with
`runtime.rewind`: there the pointer waits, so that the same click hits the same thing when it is played again) the
pointer and a realtime ProbeVolume never wait for a relief that is not made yet: they use the flat mesh while a job
makes it, one at a time, and then the pointer meets the relief from its next move and the volume places its probes once
more. `game.click`, picking and the bake commands wait. In the first moments a click near a deep relief can therefore
land where the flat mesh is.

The bake of a ProbeVolume tells that a displaced mesh changed by its settings, its mesh, its picture and the triangle
limit. When the cache folder cannot be written the reliefs are made in memory again in each run, with one warning.

## Without mesh clusters

With `render.meshClusters` false, and on OpenGL ES, WebGL2 and the web, a plain mesh of the baked result is drawn: the
finest cut with at most `render.displacementFallbackTriangles` triangles (default 200000).

## Limits and settings

- `render.displacementTriangles` (default 4000000, from 1000 to 8000000): the most triangles one mesh is subdivided
  to. A bake that reaches it keeps them where the error is largest and says so (`limited`).
- Not displaced: skinned, morph-target and animated models, and materials whose shader has `vertex()`, which moves the
  vertices itself. `material.check` answers `displacement_ignored` and `model.check` says it for a model. Nothing
  refines them close up either: put that detail in the model or its `normalMap`. A static mesh whose entity moves as a
  whole (a rigid body, a script) keeps its relief.
- The levels of `MeshRenderer.lods` are drawn flat, and so are the instances of foliage.
- A displaced mesh takes no baked lightmap, and the bounds of a level piece are those of the flat mesh.
- An `Occluder` of shape `mesh` with no mesh of its own uses the flat one. When the relief has hollows
  (`displacementScale` below 0 or `displacementMiddle` above 0, so also with the default 0.5) that would hide what shows
  through them, so the entity hides nothing: set `Occluder.mesh` to a mesh that stays inside the relief, or set
  `displacementMiddle` to 0 with a positive scale.

## Collision

```json
"Collider3D": {"shape": "mesh", "displaced": true, "meshError": 0.02}
```

`displaced` (false by default) makes a `mesh` or `convex` collider collide with what the entity's `MeshRenderer` draws,
within `meshError` metres of that geometry (which is itself within the bake's error of the true surface). With
`meshError` 0 the error is a quarter of `displacementScale`, from 5 mm to 5 cm, and the shape has at most 200000
triangles. The result is the same on every platform. It is off by default because a relief has many triangles. A
`Collider3D.mesh` that is not the `MeshRenderer`'s mesh collides without a relief and says so.

A scene that loads gets its shapes before its first step: `scene.load_async` and `scene.preload` make the file in a job,
and a plain load waits for it. A shape first needed during play (a spawned entity, a changed field, an edited map) is
made inside that step, so that a replay or a rollback gives the same result, and the first such wait warns with its
length. `assets.bake_displacement` makes the files ahead of time, which leaves only the reading. An exported game reads
the packed file and makes nothing.

## Export

An export packs `displacement/<hash>.fclu` for the pairs its scenes and prefabs name: the whole file where clusters are
drawn or something collides with it, else a file cut to the fallback's budget. A map that no other shipped file names
is left out. A server export packs only the pairs something collides with. A pair made only at run time (a script that sets `displacementMap`) has no packed file: the exported game
draws that mesh flat and warns. Put such a pair in a prefab file, so that the export finds it.
