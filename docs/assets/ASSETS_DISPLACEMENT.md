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
until the whole file is. Changing the map or a field in the editor goes through the same steps.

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

## What else sees the relief

Software rays (shadows, global illumination and reflections without ray tracing hardware) trace a distance field made
from a coarse version of the relief; the flat mesh's field stands in while it is being made. Picking in the editor,
`SurfacePointer` hits on a render target, the probe bake and `world.bake_hlod` use the relief within the file's error.

## Without mesh clusters

With `render.meshClusters` false, and on OpenGL ES, WebGL2 and the web, a plain mesh of the baked result is drawn: the
finest cut with at most `render.displacementFallbackTriangles` triangles (default 200000).

## Limits and settings

- `render.displacementTriangles` (default 4000000, from 1000 to 16000000): the most triangles one mesh is subdivided
  to. A bake that reaches it keeps them where the error is largest and says so (`limited`).
- Not displaced: skinned, morph-target and animated models, and materials whose shader has `vertex()`, which moves the
  vertices itself. `material.check` answers `displacement_ignored` and `model.check` says it for a model.
- The levels of `MeshRenderer.lods` are drawn flat, and so are the instances of foliage.
- A displaced mesh takes no baked lightmap, and the bounds of a level piece are those of the flat mesh.
- An `Occluder` of shape `mesh` with no mesh of its own uses the flat one. Give it a mesh that stays inside the relief.

## Collision

```json
"Collider3D": {"shape": "mesh", "displaced": true, "meshError": 0.02}
```

`displaced` (false by default) makes a `mesh` or `convex` collider collide with what the entity's `MeshRenderer` draws,
within `meshError` metres of the drawn surface plus the error of the bake. The result is the same on every platform.
It is off by default because the triangle count of a relief is large: set `meshError` to what the game needs.

A project whose cache does not hold the file makes it on the thread that loads the collider, which can take seconds for
a large mesh: run `assets.bake_displacement` first. An exported game reads the packed file and makes nothing.

## Export

An export packs `displacement/<hash>.fclu` for the pairs its scenes and prefabs name: the whole file where clusters are
drawn or something collides with it, else a file cut to the fallback's budget. A map that no other shipped file names
is left out. A server export packs only the pairs something collides with. A pair made only at run time (a script that sets `displacementMap`) has no packed file: the exported game
draws that mesh flat and warns. Put such a pair in a prefab file, so that the export finds it.
