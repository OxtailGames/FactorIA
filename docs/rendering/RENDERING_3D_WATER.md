Part of [RENDERING.md](../RENDERING.md) and [Outdoors](../OUTDOORS.md#water): how the `Water` component is drawn.

# 3D water (M109)

A `Water` is drawn as a moving surface: a grid of vertices that the vertex shader lifts and shifts with the same Gerstner waves the CPU sums for
`water.sample` (the wave model and the fields are in [OUTDOORS.md](../OUTDOORS.md#water)). The shapes `plane`, `mesh` and `spline` are a grid, a model and a
ribbon; the `ocean` is a level of detail of squares that reaches the horizon ([The ocean](#the-ocean)). A `Water` whose entity is inactive (or not part
of the scene being drawn) is not drawn.

```json
{ "Transform": {"position": [0, 2, 0]},
  "Water": {"shape": "plane", "size": [200, 200], "waveHeight": 0.6, "waveLength": 14} }
```

The water is a feature of the mesh pipeline (a player built without 3D meshes draws none): the `water3d` row of `render.supports` tells it. It uses
vertex and fragment shaders only (no texture of its own: it reads the frame's depth and opaque picture), so every backend draws it: OpenGL 3.3, GLES 3 and WebGL 2, Direct3D 11 and Metal. Only the ocean's optional
fine detail (see "FFT detail" below) uses compute shaders, where the backend has them.

## What it draws

- **The shapes.** `plane`: a grid over `size` metres, placed with the entity's yaw, scale and position (pitch and roll are ignored, as in the CPU
  coverage: the water is level). `spline`: a ribbon along the `Spline` of the entity `spline`, as wide as the curve's width at each point times
  `widthScale` (and the Spline entity's scale), at the height of the curve and level across it; a 2D curve or one with no points draws nothing, and a
  closed curve is closed. `mesh`: the triangles of the model `mesh`, flattened to the entity's height and placed with its yaw and scale (the faces
  of the model that look down, like the bottom of a box, are not drawn: the vertex stage decides it, per vertex, from the model's normal there, so a model
  with smooth normals can lose the triangles of its rim and one with hard edges keeps exactly the faces that look up; the shadow pass still draws the
  faces that look down, flattened to the same height as the ones above them, so they cost triangles but change no shadow); a model that is not loaded (yet), or an empty `mesh`, draws the `size`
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
  scales the specular reflection, the sun's glint and the scene seen in the surface ([Reflections](#reflections)). `foamAmount` times the foam from the wave's jacobian (where the horizontal map folds, so
  the crests of a choppy sea) mixes `foamColor` into the surface and makes it opaque and rough there.
- **Blending.** The surface is a blended mesh (straight alpha, both faces, no depth write) drawn after the opaque meshes and sorted far to near with the
  other blended meshes, one chunk or ribbon at a time by its distance to the camera.
- **Shadows.** `receiveShadows` (default true) lets the sun and the lights shadow the surface. `castShadows` (default false) lets the surface drop its
  shadow; the shadow pass displaces the vertices with the same waves.

## What is under the water

With the scene depth the surface knows how thick the water is in front of each pixel: the shader reads the depth prepass (the same image the contact shadows use) and takes
the distance along the view ray from the surface to the opaque mesh behind it. A pixel with nothing behind it (the sky, the edge of the picture) counts as deep water.

- **Depth colour and absorption.** The thickness `L` mixes `shallowColor` into `deepColor` (the larger of `1 - exp(-3 L / clarity)` and 0.6 of the angle's mix, so a shallow pool looking along the surface is still a little deeper than looking straight down) and hides
  the bottom by `exp(-3 L / clarity)`; what is seen through it is multiplied per colour by `exp(-absorption * L)` (Beer-Lambert: red goes first by default). A shallow pool is
  clear, a deep lake is dark.
- **Refraction.** The opaque picture behind the water (the Transmission copy, `renderer_xmit.h`, [RENDERING_TRANSMISSION.md](RENDERING_TRANSMISSION.md)) is read where the bottom is, displaced sideways by the
  slope of the wave times `refraction` times the thickness (at most 4 m, stylised: not Snell's law). A displaced sample that lands on something in front of the water,
  outside the picture or on another kind of pixel than the straight one keeps the straight sample. A visible water with `refraction`, `caustics` or an `absorption` above 0 asks for the
  copy; the copy is made once per frame whoever asks (one with all three at 0 and no reflection walk, below, costs none). If the copy cannot be made the surface is a plain blend whose opacity follows the depth
  colour (no refraction and no caustics).
- **Shore foam.** A band of `shoreFoamWidth` metres where the water above the bottom gets thinner than that, `foamColor`, pulsing with the waves and the clock; it joins the foam of the crests.
  The edge where the water meets the ground also fades the surface out over the first 8 cm. 0 = none.
- **Caustics.** The bottom point is rebuilt from the depth and a moving pattern of bright lines (an analytic function of the position and the water's clock: no random numbers, the same
  every replay) is added to it, as strong as `caustics`, the sun's colour (the engine's own sun: the shadow-casting directional Light, else the brightest) and how high the sun stands, fading with the water's depth (about 0.25 per metre). Without
  a directional Light there are none.

These effects need the scene depth (the prepass image) in the blended pass. Where the frame has none the water draws exactly as above ("What it draws"): the plain blended look, with no depth colour,
refraction, shore foam or caustics, and no copy is asked for. That is the case when the graphics preset's `waterDepth` knob is off (the `low` preset; `medium`, `high` and `ultra` have it on), when the
studio view draws, in a player built without the 3D post effects, and when the frame makes no depth prepass. (A camera under the surface sees this surface as the plain blend, without depth colour, refraction, foam or caustics, and the fog of "The underwater view" over it.) The effects are plain
fragment maths: GL 3.3, GLES 3, WebGL 2, Direct3D 11 and Metal draw them the same. The water reads the prepass at its own texture slot (the first material one), because the
blended phase has the opaque picture's atlas at the screen slot. An orthographic camera reads the depth like a perspective one. The pass the depth comes from is the one the contact shadows
and the screen-space effects share, so a scene already using them pays nothing more for it.

The effects look at what the opaque meshes show: another water or a blended mesh behind this surface does not count as a bottom, and does not show through it refracted.

## Reflections

The mirror shows, in this order of what is known for each pixel:

- **The scene.** The fragment shader walks a ray reflected by the wave's normal across the screen against the depth prepass (the walk of the screen-space reflection effect, `ssr.glsl`: steps of equal
  length on the screen, five bisections to find the hit) and, where it hits an opaque mesh, shows the colour of the opaque picture (the Transmission copy) there. The walk is in the water's own shader: the
  surface is not in the prepass, so the post effect cannot reflect it. How sure the hit is (rays that go back toward the camera, dive under the level or end at the border of the picture fade out; so does
  a hit that went behind an edge) decides how much of the mirror it takes. A ray that finds nothing (the sky, off the picture) leaves the rest to the lighting.
- **The reflection probes, then the sky.** What the lighting adds for any mesh: the (at most two) reflection probes that reach the surface, picked once per `Water` at the centre of its piece nearest the camera,
  and the sky for the rest ([RENDERING_PROBES.md](RENDERING_PROBES.md)). Where the walk hits, its share replaces the same share of this reflection, sun glint included (the sun is behind what the ray found).

`reflection` (0..1) scales all of it; the strength follows the same Fresnel weight as the sky's (a smooth dielectric of index 1.33: about 2% looking down, most of it along the surface). The foam is not a mirror.
Wave normals decide the picture: a calm lake shows a sharp image of the tower on its shore, a choppy one a broken one. The walk sees what the opaque meshes show: another water, a blended mesh, a mesh behind the
camera or one off the picture is not in the mirror (the probes and the sky stand in).

**Traced with rays.** With `render.rayTracing.reflections` on and a device that traces rays (docs/RAY_TRACING.md, "Reflections"), the frame first draws the
visible surfaces whose `reflection` is above 0 into an image of their own (their depth and wave normals) and traces one mirror ray per pixel from it; where
the ray hits a mesh, that colour is the scene in the mirror before any walk, so what is off the picture or hidden behind another mesh is
reflected too. Where it misses, the walk, the probes and the sky do as above. What the ray sees is the flat-colour, sun-only shading of the traced reflections
(no water in the rays' scene: one surface does not reflect another). It needs `waterDepth` on (the depth effects) and the G-buffer's frame (the traced
reflections' own condition), and it does NOT need the screen-space walk: with `ssr` off the mirror is still traced. A camera under the surface asks for none.
Its cost, on top of the frame without it: the draw of the water's surfaces into a "water-prepass" image (the prepass's format, the camera's size; the draw is
the water's own shader without the lighting, so the waves and the ripples are in its normals), a camera-size RGBA8 "material" image (cleared to one value:
a mirror's roughness, no metalness), the compute dispatch of one ray per pixel and the RGBA32F image of the result (the camera's size). Without ray
tracing (GL, GLES, WebGL, D3D11, or the setting off) none of it is made and the frame is the one above.

**Cost and quality.** The walk is `QualityLimits.ssr` and `ssrSteps` of the graphics presets (docs/UPSCALING_PRESETS.md; the same two knobs that govern the screen-space reflections of the meshes govern the water's walk): off on `low` and `medium` (the mirror is the probes and the sky), 48 steps on `high`, up to 64 on
`ultra` (the shader's loop holds 64, a constant bound, so it compiles for GLES 3 and WebGL 2 as for the rest; a step is at least 2 pixels, so a short ray makes fewer). It needs what the depth effects need (`waterDepth`: no
walk without the prepass) and the copy of the opaque picture, which a water with `reflection` above 0 now asks for whenever the walk is on (before, only `refraction`, `caustics` or an `absorption` above 0 did). A pixel that looks
down at a steep angle starts no walk (the ray would go behind the camera). The steps are jittered by a fixed noise of the pixel, so the picture does not change between runs.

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
  at 0.5 (the first ones: the main waves; never fewer than 4; of the waves the surface has: a plane, spline or mesh water has at most 8, so it sums them all
  from 0.5 up, and only the ocean is cut at the tiers above 0.5). Its cost is the pixels it covers: the grid density above is what `waterDetail` changes for a lake. The vertices and `water.sample` always use every wave.
- On a tiled mobile GPU the depth effects are the cost that counts, and `waterDepth` is the switch. With it on, a frame with a water draws the
  depth prepass (the camera's other effects share it) and splits the main pass after the opaque meshes to copy the picture (when a surface bends
  or tints what is under it, or mirrors it): ending a pass makes a tiled GPU write its tiles out and read them back, so that split is the part
  to avoid on a phone, and the copy is level 0 alone (no reductions, an atlas the size of the picture) unless a glass mesh is in the frame too.
  With `waterDepth` off (low presets) the water asks for neither: it makes no depth prepass for its own sake, no split, no copy, and the plain blended look above.
- Limits to know. A lake is one grid per chunk with no level of detail by distance: the cell size comes from the main wave's length, so a lake so
  big that it passes the vertex budget gets bigger cells (fewer than the 2 to 8 per wavelength, even bigger than a wavelength), and the shorter waves
  alias into the large cells: from far away the surface shimmers or looks flatter than the CPU's sea. A smaller `size`, a longer `waveLength` or a
  higher tier cures it.
- Several chunks of one water are one draw call (instances); each `Water` is its own batch.

## The ocean

A `Water` of shape `ocean` has no edge: it is drawn from under the camera to the camera's far plane (`Camera.farPlane`, at most 100 km: with a farther plane the nodes stop at 100 km, and the haze, measured along the
view axis, can leave a thin arc of the edge in the corners of a wide view seen from high up), at the height
of its entity (the entity's x, z, turn and scale do not matter). The renderer picks the squares ("nodes") that cover the water every frame
(`engine/render/src/ocean_lod.h`, the same idea as the terrain's level of detail):

- **Nodes.** A node of level `l` is `8 * 2^l` metres wide and starts at a multiple of its width: the nodes are cells of a grid fixed to the world, and
  every node is drawn with ONE shared patch of `P x P` cells (`P` = 16 at `waterDetail` 1, 12 at 0.75, 8 at 0.5 and below), so near the camera a cell is
  `0.5` m and a kilometre away tens of metres. A node splits into its four children while the camera is nearer than `6 s - 3 * 8` metres (`s` = the
  width of the children's level; the distance is in 3D, so from high up the water needs fewer vertices). The vertices never move when the camera does
  (the camera only changes which nodes are drawn and how they morph), so the waves do not swim. The nodes are one instanced draw call with the
  frustum cull of each node (its box grown by what the waves can move it).
- **No seams, no pops.** A vertex of an odd row or column morphs toward the middle of its two neighbours of the coarser level as the camera goes away
  (from `4.5 s - 3 * 8` to `6 s - 3 * 8` metres), and the morph moves the DISPLACED point: the average of the displaced positions of the two coarse
  vertices. Two neighbours of different levels share their edge exactly, in the waves' crests too, and a node that changes level changes nothing in
  the picture. The tests prove it on the CPU with the twin of the vertex shader (`ocean_vertex_position`).
- **Waves by distance.** Each wave fades with the camera's distance, per vertex: it is whole up to `0.5 * P * L` metres (`L` = its wavelength) and gone
  from `1.5 * P * L` (a wave needs more than a few cells to be drawn): the short ones leave the geometry first and the long swell goes to the horizon.
  The fragment stage sums the waves for the normal until they would be under a pixel (whole up to `30 L`, gone from `120 L`) and the share of the
  slope the faded waves had becomes roughness, so the sea does not shimmer or look glassy far away.
- **Sorted waves.** The GPU gets the waves with the biggest `amplitude / wavelength` first, so the fragment stage that sums only the first
  `water_fragment_waves(waterDetail)` keeps the ones that shape the surface. The sum, and `water.sample`, are the same.
- **Whitecaps.** Foam appears where the waves fold (the jacobian of the horizontal map, as for the other shapes) and grows with the wind:
  `whitecaps` times what the wind asks (nothing under 3 m/s, up to 60% of the surface at 22 m/s and over, `water_whitecap_coverage`). The renderer
  picks the jacobian under which the sea is foam so that this share of the surface is white (from the wave spectrum, so it does not depend on
  `choppiness`), softly; the waves that were faded out leave a haze of the same share. A calm sea has no foam, a storm a white one, and the same
  scene is the same picture on every machine. `foamAmount` scales it (an ocean counts it double, up to 1) and `foamColor` colours it.
- **The horizon.** Toward the camera's far plane (by the depth along the camera's axis, the distance the plane clips at, so a camera high over the sea has no
  edge at the clip: the corners of the picture are further than the middle, but the same depth), and along the surface (a camera low over the sea), the waves' normals go to the flat one and the
  water thins out to the colour behind it, so the sea reflects the sky whole and melts into the sky and the scene's fog with no line. A camera
  higher up than the far plane sees no ocean.
- **Cost and quality.** The patch is built once per `waterDetail` and kept (a moving camera builds nothing: `WaterRenderer::ocean_patch_builds()`); the
  selection is 250 to 600 nodes for a far plane of 300 m to 1.5 km and about 1000 at 20 km, before the frustum drops those behind the camera (a safety net of 4096 nodes), and a count of nodes, not a time, decides it, so it is the same on every machine. The vertex stage sums every wave of
  the pack (up to 32) with its fade; the fragment stage the first `water_fragment_waves(waterDetail)` ones. The ocean uses the same program and the same
  blended draw as the other shapes: the Gerstner sum needs no compute (the FFT detail below is an extra for the backends that have it). Like them it reads the depth prepass and the opaque picture when the frame has them (the depth colour,
  the refraction, the shore foam where the sea meets the land and the caustics on the bottom of a shallow sea); the horizon fade comes after, so those too melt into
  the sky with the distance.
- **The CPU.** The big waves are the ones of `water.sample`: the vertices of the finest nodes sit at the height `water.sample` gives at their
  position, to a few millimetres (the test `ocean lod: the vertex stage's twin ...` compares the CPU twin of the vertex shader with the waves, near
  and 20 km from the origin). The GPU's own vertex heights cannot be read back, so the test of the shader is the picture: the foam, the horizon and the
  nodes in `water3d_tests.cpp`.

### FFT detail

Where the backend has compute shaders (`render.supports computeShaders`: Direct3D 11, Vulkan, Metal, OpenGL 4.3 and later) the ocean gets the short
waves the Gerstner sum does not carry (it has none under 1 m), from a Tessendorf FFT tile. It is visual only: `water.sample`, the buoyancy and the
Gerstner waves are exactly what they were.

- **What it is.** The band of wavelengths from 1 m down to 0.25 m (a smooth weight at both ends), drawn from the SAME JONSWAP spectrum and wind
  direction as the Gerstner waves (`water_spectrum`: the wind, the fetch and the formula `water_wave_set` reads), only the half toward the wind, with a
  `cos^2` spread. A compute pass makes a periodic tile of `N x N` texels of 0.125 m (`N` = 256 at `waterDetail` 1, 128 from 0.7, 64 from 0.55: the tile is
  32, 16 or 8 m a side), from a fixed seed (an integer hash of the mode and a constant: no random numbers, the same tile on every machine) and the
  water's clock (every frequency rounded to a whole number of turns of the one-hour period, so the wrap of the clock is seamless). The image holds the
  height, the horizontal displacement (the choppiness), the slope and the sums of the jacobian. The tile's pattern is fixed to the world (the camera's
  anchor is a whole number of metres, so it never swims when the camera moves; and the world's origin, which a rebase moves, is in it too: the pattern is the
  absolute position's, so a rebase does not make it jump).
- **What the shaders do.** The vertex stage adds the tile's displacement near the camera (it fades from 4 to 12 m for the finest 16-cell patch: the
  geometry is 0.5 m a cell, so it is only a few millimetres of ripple on the nearest nodes; `Water.nearDetail` below is finer). The fragment stage adds the tile's slope to the normal at two scales (the second one, 2.8 times as fine and not a multiple of the first, breaks the repetition
  of the tile) and the tile's jacobian (first scale) to the foam's; it fades out between 15 and 60 m from the camera, and the slope the tile had becomes roughness (the same as for the faded Gerstner
  waves), so the far sea does not look different from the one before it.
- **Finer patches near the camera.** `Water.nearDetail` (ocean only, 0..2, default 0) adds levels under the quadtree's
  finest one, so that short waves (the tile's above all) move the surface and not only its normal. Spacing of the vertices for the
  16-cell patch: today 0.5 m up to 24 m from the camera; with 1, 0.25 m up to 12 m and 0.5 m to 36 m; with 2, 0.125 m
  (the tile's texel) up to 6 m, 0.25 m to 18 m and 0.5 m to 42 m. Each coarser ring reaches farther too (the ranges are
  the same rule from the new finest node), which is what keeps the levels without seams, and it costs more triangles.
  `water.sample` and the buoyancy do not change.
- **How far it can differ from `water.sample`.** At most 5 cm (`kOceanFftMaxHeight`): the tile is scaled so that four standard deviations of its height
  are within 5 cm (never scaled up: the band's height is about 5 mm from 4 m/s of wind to 7 mm at 40 m/s, so the scale stays 1 for any sea the model makes) and
  the shader clamps the height and the displacement to 5 cm. The
  horizontal displacement is also scaled by the Water's `choppiness`, so the drawn surface is within 5 cm of the Gerstner surface `water.sample`
  answers, in height and in horizontal position. The slope and the foam are the part that changes how it looks; the CPU twin of the vertex shader
  (`ocean_vertex_position` in `ocean_lod.h`) has no FFT.
- **Cost.** ONE tile a frame, whatever the number of oceans and cameras (two compute passes: the rows of 4 packed spectra, then the columns, which write the
  image; the first ocean's wind decides it when a scene has more than one), and nothing at all when no ocean is in view. The work is `4 N^2 log N`
  butterflies on the GPU, a tile of `N x 2N` rgba16f texels (64 KB at 64, 256 KB at 128, 1 MB at 256) and a storage buffer of `32 N^2` bytes (128 KB, 512 KB
  and 2 MB).
- **Fallback.** Without compute shaders (GLES 3, WebGL 2, OpenGL 4.1 as on macOS, a driver that refuses the programs) or at a quality tier with
  `waterDetail` under 0.55 (the Low preset), no tile is made and the ocean is exactly what it was without the feature: the same program, with the
  tile's row (`fa_w13`) zero, so the shader skips it; the picture is the same. `render.supports computeShaders` says which; the first frame says in the log
  why a GPU has none. `computeShaders` true is not enough: the tile is written as an `rgba16f` storage image, so a GPU that has compute but cannot write
  that format (the frame logs it once) is a GPU without the detail too. The tile is freed (up to 3 MB at `waterDetail` 1) after 120 frames in which no ocean asked
  for it, or when the tier falls under 0.55; the next ocean makes it again.

## Far from the origin

The shader evaluates the waves at the position MINUS an anchor, and the CPU adds the anchor's share to every wave's phase before it packs the
set (`pack_water_waves_anchored`: `k d . anchor`, in double, reduced to one turn). The anchor is the entity's x and z rounded to a whole metre (a
spline: the start of the curve), so a lake 100 km from the origin keeps the phase precision of one beside it, and its waves are the ones `water.sample`
gives there.

The waves are defined at the ABSOLUTE position (`World::origin()` plus the local one, docs/BIG_WORLDS.md): the CPU (`water.sample`) and the draw
both add the origin to the phases, in double, so when the floating origin rebases the world the surface keeps its pattern: the same point of the
world has the same height before and after, and nothing jumps. The surface's own position is still a float in world metres: far away the vertices step by the float's spacing at that distance
(1 cm at 100 km). An ocean is not drawn while the camera is more than 1000 km from the local origin on any axis (or its level is): turn the
floating origin on for a world that big.

## Ripples

A body that touches a `Water` with `ripples` on (the default) leaves waves around it. The sources are the entities with a `RigidBody3D` that is not static (its enabled,
non-trigger `Collider3D` gives the size: a box, sphere or capsule; a convex or mesh collider counts as the entity's scale) and the ones with a `CharacterController3D`. A body
"touches" the surface while the surface height at its centre is within its half height of the centre (`water_sample_at`, waves included). Its speed is its position change over the
engine clock, not the `RigidBody3D` velocity, so a body moved by a script counts too.

- **Splash.** In the frame a body goes from above the surface to touching it (or the reverse, or through it) it pushes the field at its position: the push is `0.003 * (|vertical
  speed| + 0.3 * |horizontal speed|)` (leaving counts 0.6 of that), at most 0.08, over a radius of 0.9 of the body's half width (0.25 m to 3 m).
- **Wake.** While it keeps touching and moves, it pushes along the way it made that frame, up to 16 points, `0.06 * horizontal speed` plus `0.03 * vertical speed` per second.
  A body at rest in the surface makes none.
- **The field.** A height field of 128 x 128 cells of 25 cm (a 32 m square) around the camera, a damped wave equation stepped at a fixed 60 Hz of the engine clock (`World::time`),
  at most 30 steps a frame: waves travel at about 3 m/s and lose about half their height in a second and a half, the border soaks them up and the field falls asleep when flat. It uses
  no `rand()` and no wall clock: the same splashes and the same clock give the same field. The region is placed in ABSOLUTE metres and its corner is a multiple of 2 m: when the camera
  moves the waves scroll by whole cells and stay where they are in the world, and a floating-origin rebase moves nothing.
- **In the picture.** The field is an RGBA32F texture (a texel per cell: height and the two slopes, 256 KB) the water's fragment stage reads as the third material texture (view 8) and
  `fa_w14` says where it is; the shader bends the normal by the slope (the lit colour, the reflection and the glint change) and fades the ripples out in the last 3 m of the region.
  No vertex is displaced. The simulation is on the CPU on purpose: it runs the same on GL 3.3, GLES 3, WebGL 2, Direct3D 11 and Metal (a render-to-texture ping-pong would need float
  colour targets that WebGL 2 and some GLES 3 phones do not have), and the tests check it without a GPU.
- **Cost.** No drawn `Water` with `ripples` on: nothing runs. Some drawn water has it on but no body touches it: a pass over the entities with a `RigidBody3D` or a
  `CharacterController3D` each frame (a sort and one world position each; only the ones whose origin is within 24 m of the region get their shape and water looked at, and at
  most 256 of those), no stepping, no upload and no texture bound. While the field holds waves: one step is about 16
  thousand cells of arithmetic and the frame makes one 256 KB upload per camera that draws water.
- **Quality.** The graphics presets without `waterDepth` (`low`) draw no ripples and simulate none; a GPU that cannot sample RGBA32F textures draws none (the engine logs a warning
  once when a `Water` asks for them there).
- **Visual only.** `water.sample`, `Buoyancy` and the physics never read the field: the surface the physics sees is still the waves alone.
- **From a script: `water.ripple`.** A thrown stone, a drop, a fish or an oar are not bodies that cross the surface, so a script asks for the ripple:
  `water.ripple {"position": [x, y, z], "radius": 0.8, "strength": 0.4}` (or `fa.call("water.ripple", {...})`). `position` is `[x, z]` or `[x, y, z]` in metres like `water.sample`
  (with `y` the `Water` is chosen as `water.sample` does, without it the highest one that covers the point; `entity` names one); `radius` is 0.1 to 6 m (default 0.5) and `strength`
  0 to 1 (default 0.3): the push is `strength * 0.08` (the most a body's splash gets), so 1 is a body falling in at about 25 m/s and 0.3 a stone dropped from a few metres. The command
  puts the request in a queue of the World (`WaterRippleQueue`, at most 64 waiting: more are answered with `queued: false`) and the renderer empties it in the frame, at the point
  where it makes the splashes of the bodies; a request in the field is in absolute metres like the bodies' and the waves. It is the same field: it spreads, fades and is bounded
  like a body's splash, the same calls on the same frames give the same bits (a request is applied on the frame that draws it: another frame rate moves it by a step), and it is visual only. The result says what will not show: `queued` false with a `reason`
  (no `Water` covers the point, the `Water` has `ripples` off, the queue is full) and `visible` false when this run has no renderer (headless) or the graphics preset has no
  `waterDepth` (`low`); on a GPU that cannot sample RGBA32F nothing is drawn either (the engine logs a warning once). A request waits at most half a second of the engine clock for a
  frame that draws ripples and is dropped after that; one outside the 32 m square around the camera has no effect.
- **Limits.** One region exists, around the first camera of the frame that draws a `Water` with `ripples` (a camera that draws none, a minimap, neither stops them for the others nor places the region; a second camera, a render target or a CameraView shares it: where it looks away from the first camera's
  32 m square it sees no ripples). Ripples are drawn on every `Water` with `ripples` on that the camera draws, even one at another height than the water the body touched, at the
  position of the body.

## The underwater view

A perspective 3D camera under a `Water` sees the world through the water: fog of `underwaterColor`, the colours of `absorption` lost with
the distance, a slight wobble of the picture and the light that dims with the camera's depth. The engine draws it on its own (the game needs no
`PostProcess`; it is the one effect that is on by default); it is the effect `underwater`, which runs right after the sun shafts and before the exposure, the temporal antialiasing and the bloom,
on the scene colour, so those see the underwater picture. The HUD and other screen-space items are drawn after it and are never put through it.

- **Which water.** Every frame, for each camera that draws the 3D world, the CPU asks `water_sample_at` (the query of `water.sample` and of the
  buoyancy) for the surface that covers the camera's point, so the shape (`plane`, `mesh`, river along a `Spline`, `ocean`), its limits and its
  waves count: a camera 0.8 m under a crest is under the water, and the same height over a trough is not. With several waters the one the camera is
  in (the lowest surface above it) wins. A camera outside the limits of every water, or with no `Water` in the scene, is not under water.
- **Under and crossing.** The camera is under when it is deeper than the near plane's reach (the distance from the eye to the farthest corner
  of the near plane, a little over the `nearPlane`). Within that reach of the surface, on either side, the surface cuts the near plane and the waterline
  crosses the screen: then each pixel decides whether its view ray starts under the surface at the near plane (the height of the waves at the
  camera's point is used for the whole surface) and the effect fades in over about one pixel, so the part of the screen above the waterline is untouched.
  Farther above the surface nothing is drawn.
- **The look.** Along the part of each view ray that is in the water the picture goes through `exp(-(absorption + underwaterFogDensity) * metres)`
  per channel and gains `underwaterColor` by the fog's share, `1 - exp(-underwaterFogDensity * metres)`. `underwaterColor` is dimmed by the
  light that reaches the depth in the middle of the segment, and the picture by the light at the depth of the point seen (the light thins
  faster in a thicker water, with `0.02 + 0.35 * underwaterFogDensity` per metre). The sky counts as
  very far. Clear water (`underwaterFogDensity` 0 and `absorption` 0) only wobbles. The wobble is a sum of sines of the screen position and the engine clock (wrapped
  every 64 s, so it is the same on every machine and every replay), about a quarter of a percent of the picture.
- **Switch and tuning.** `PostProcess.underwaterEnabled` is a real switch per camera, and the one effect that is ON by default (every other
  `<effect>Enabled` is off). A camera with no `PostProcess` sees the view; a camera whose own `PostProcess` has `underwaterEnabled` true (the default) sees it; with
  `underwaterEnabled` false on the camera's own `PostProcess` that camera does not (it sees the plain picture), whatever the volumes say. A camera with no `PostProcess`
  of its own that volumes reach follows them, as the other effects do: the view is off only when every volume that reaches it sets `underwaterEnabled` false. The
  `neutral` preset of `postprocess.apply_preset` puts the switch back to its default, on. `underwaterDistortion` (0..4, default 1) scales the wobble of a camera whose
  stack has the effect on; 0 holds the picture still, and a camera with no `PostProcess` has the default 1. Whether a camera is under water is the water's business, not
  the switch's: with it on and no camera in the water nothing is drawn.
- **Cost.** A frame in which no camera is under water draws no pass, makes no image and builds no shader (the only cost is one `water_sample_at`
  per camera, and none in a scene without a `Water`). A camera in the water adds two passes (`underwater-fx` into a scratch image of the camera's rectangle,
  `underwater-copy` back: 2 draw calls) and asks for the depth prepass, which the other effects share. The same fragment maths runs on every backend,
  and cost does not depend on the settings.
- **What turns it off.** `PostProcess.underwaterEnabled` false on the camera's own `PostProcess`. The graphics preset's `waterDepth` knob (off in `low`) also turns the
  underwater view off: the camera sees the plain picture. So do an orthographic camera (it has no view rays of a perspective camera), the studio view, a player
  built without the 3D post effects and a GPU that cannot make the prepass. The jobs that draw into an image of their own never draw it either: a camera with a
  `Camera.renderTarget` (and so a mirror or a portal built on one), a `CameraView`, `Renderer::capture_camera` (the camera captures of the tools) and the faces of the
  realtime GI probes (`plan.view` in the renderer: they draw no post effects). A render-target camera under a lake draws the plain picture
  of what it sees, with the lake's surface as the plain blend. Where two cameras share the screen (split screen) each one decides for itself: the half of the camera under the
  water has the view and the other half is not touched.

## Not drawn yet

The water in ray traced scenes (it is not in the acceleration structure: no traced effect sees it, though its own mirror is traced,
"Reflections"). The water has no collision or physics: `water.sample` is the query.
