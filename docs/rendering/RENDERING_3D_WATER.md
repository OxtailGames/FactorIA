Part of [RENDERING.md](../RENDERING.md) and [Outdoors](../OUTDOORS.md#water): how the `Water` component is drawn.

# 3D water (M109)

A `Water` of shape `plane`, `mesh` or `spline` is drawn as a moving surface: a grid of vertices that the vertex shader lifts and shifts with the same
Gerstner waves the CPU sums for `water.sample` (the wave model and the fields are in [OUTDOORS.md](../OUTDOORS.md#water)). The shape `ocean` is not
drawn yet: the renderer skips it, and any `Water` whose entity is inactive (or not part of the scene being drawn).

```json
{ "Transform": {"position": [0, 2, 0]},
  "Water": {"shape": "plane", "size": [200, 200], "waveHeight": 0.6, "waveLength": 14} }
```

The water is a feature of the mesh pipeline (a player built without 3D meshes draws none): the `water3d` row of `render.supports` tells it. It uses
vertex and fragment shaders only (no compute, no extra textures), so every backend draws it: OpenGL 3.3, GLES 3 and WebGL 2, Direct3D 11 and Metal.

## What it draws

- **The shapes.** `plane`: a grid over `size` metres, placed with the entity's yaw, scale and position (pitch and roll are ignored, as in the CPU
  coverage: the water is level). `spline`: a ribbon along the `Spline` of the entity `spline`, as wide as the curve's width at each point times
  `widthScale` (and the Spline entity's scale), at the height of the curve and level across it; a 2D curve or one with no points draws nothing, and a
  closed curve is closed. `mesh`: the triangles of the model `mesh`, flattened to the entity's height and placed with its yaw and scale (the faces
  of the model that look down, like the bottom of a box, are not drawn); a model that is not loaded (yet), or an empty `mesh`, draws the `size`
  plane like the CPU coverage does. The waves of a `mesh` are only as fine as the model's vertices: a quad of 4 vertices has a flat surface in
  the geometry and shows the waves in the shading (the normal of each pixel) alone, so give a big model enough vertices, or use a `plane`.
  The matrices are the ones the other meshes are drawn with (the interpolated pose between two physics steps), so water on a moving body does
  not shake against the rest of the picture.
- **The waves.** The vertex shader sums the waves of the CPU set (`pack_water_waves`, `water_waves.glsl`) at the vertex's rest position and moves
  the vertex by the displacement; the fragment shader sums them again for the normal and the foam, so the shading is per pixel whatever the grid. The
  time is the world clock, wrapped by `water_wrap_time` as on the CPU. The vertices sit where the surface is, within the float precision of the
  GPU; the tests check the packed numbers and the phase against the CPU's waves.
- **The colour.** `shallowColor` looking down, `deepColor` along the surface, mixed by the angle between the view and the wave's normal; the opacity
  grows from about 0.7 to 0.97 along the same angle. The sky, the reflection probes, the fog and the lights come from the
  engine's own lighting, as for any mesh (a smooth dielectric of index 1.33, so the mirror grows towards the horizon by itself). `reflection` (0..1)
  scales the specular reflection and the sun's glint. `foamAmount` times the foam from the wave's jacobian (where the horizontal map folds, so
  the crests of a choppy sea) mixes `foamColor` into the surface and makes it opaque and rough there.
- **Blending.** The surface is a blended mesh (straight alpha, both faces, no depth write) drawn after the opaque meshes and sorted far to near with the
  other blended meshes, one chunk or ribbon at a time by its distance to the camera.
- **Shadows.** `receiveShadows` (default true) lets the sun and the lights shadow the surface. `castShadows` (default false) lets the surface drop its
  shadow; the shadow pass displaces the vertices with the same waves.

## Grid density and cost

The grid follows the quality tier (`waterDetail`, 0..1, a knob of the graphics presets: low 0.5, medium 0.75, high 1, ultra 1; `graphics.preset` answers it with the other
limits, docs/UPSCALING.md):

- A cell is the main wave's `waveLength` divided by the cells per wavelength, `8 * waterDetail` between 2 and 8 (the wavelength counts as at least 0.5 m). A
  `plane` water (and the size-plane fallback of a `mesh`) is cut in chunks of 32 x 32 cells that share one 33 x 33 mesh; each chunk is culled against the camera's frustum on its
  own with its box grown by what the waves can move a vertex.
- The vertices of one water never pass `65536 * waterDetail^2` (60 chunks at 1, 33 at 0.75, 15 at 0.5): a lake too big for that gets bigger cells
  (the plan is a function of the numbers only: the same on every machine). A ribbon is made of up to 16 columns across the curve and at most
  `32768 * waterDetail^2` vertices. A `mesh` is drawn with the model's own vertices: there is no density to choose.
- A ribbon is built from the curve once and kept until the points of the Spline, the turn or scale of its entity, `widthScale`, `waveLength` or the
  tier change. Moving the Spline entity changes only the matrix of the draw, so a river that drifts costs nothing; a lake makes no geometry per
  frame (its chunks are the same mesh with another matrix). Loading another scene starts the ribbons again.
- The fragment stage sums the waves again for the normal and the foam of each pixel: on a phone or the web (GLES 3 and WebGL 2) that is the cost
  that counts, since it runs for every pixel of the water. `waterDetail` lowers it: the fragment stage sums at most 32 waves at 1, 18 at 0.75 and 8
  at 0.5 (the first ones: the main waves; never fewer than 4). The vertices and `water.sample` always use every wave.
- Limits to know. A lake is one grid per chunk with no level of detail by distance: the cell size comes from the main wave's length, so a lake so
  big that it passes the vertex budget gets bigger cells (fewer than the 2 to 8 per wavelength, even bigger than a wavelength), and the shorter waves
  alias into the large cells: from far away the surface shimmers or looks flatter than the CPU's sea. A smaller `size`, a longer `waveLength` or a
  higher tier cures it.
- Several chunks of one water are one draw call (instances); each `Water` is its own batch.

## Far from the origin

The shader evaluates the waves at the position MINUS an anchor, and the CPU adds the anchor's share to every wave's phase before it packs the
set (`pack_water_waves_anchored`: `k d . anchor`, in double, reduced to one turn). The anchor is the entity's x and z rounded to a whole metre (a
spline: the start of the curve), so a lake 100 km from the origin keeps the phase precision of one beside it, and its waves are the ones `water.sample`
gives there.

The waves are defined at the ABSOLUTE position (`World::origin()` plus the local one, docs/BIG_WORLDS.md): the CPU (`water.sample`) and the draw
both add the origin to the phases, in double, so when the floating origin rebases the world the surface keeps its pattern: the same point of the
world has the same height before and after, and nothing jumps. The surface's own position is still a float in world metres: far away the vertices step by the float's spacing at that distance
(1 cm at 100 km).

## Not drawn yet

The shape `ocean`; the colour by the depth of the water, the refraction of what is under it, caustics, shore foam, ripples and the camera under the
surface (the look fields `absorption`, `clarity`, `shoreFoamWidth`, `refraction`, `caustics`, `underwaterColor`, `underwaterFogDensity` and
`ripples` do nothing in the picture); reflections of the scene's meshes (only the sky, the probes and the sun are reflected); the water in ray
traced scenes (it is not in the acceleration structure). The water has no collision or physics: `water.sample` is the query.
