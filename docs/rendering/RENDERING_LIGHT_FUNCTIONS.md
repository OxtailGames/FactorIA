Part of [RENDERING_LIGHTING.md](RENDERING_LIGHTING.md): light functions (a picture a light projects that a material draws, and can
animate) and light channels (which lights reach which meshes). The Light, the scene settings, cookies and the volumetric fog are on
that page and on [RENDERING_DECALS_FOG.md](RENDERING_DECALS_FOG.md).

# Rendering: light functions and light channels

## Light functions

`Light.function` names a `*.material.json` of kind `light`: a node graph or a `.shader` that draws an RGB mask. The renderer draws it
into the light's own tile of the light atlas and everything then reads that tile as it reads a cookie, so a function works on every
light a cookie works on (spot, directional, point), in the lit shaders of every kind and in the volumetric fog, and the cost of a lit
pixel is the cost of a cookie. Caustics on a floor, a projector, passing clouds over a sunny field, a lamp that flickers.

```json
{ "format": "factoria.material/1", "kind": "light", "shader": "shaders/flicker.light.glsl",
  "params": { "speed": { "type": "float", "default": 6.0 } } }
```

```glsl
// shaders/flicker.light.glsl
void mask(in LightInput i, inout LightMask m) {
    float f = 0.7 + 0.3 * sin(i.time * speed) * sin(i.time * speed * 2.7);
    m.color = vec3(f);
}
```

```json
{ "type": "Light", "data": { "type": "spot", "function": "materials/flicker.material.json", "functionParams": { "speed": 9 } } }
```

`LightInput` is read only: `uv` (0..1 across the picture, v down), `direction` (unit length, from the light, in its own axes: x right,
y up, -z forward) and `time` (seconds of game time since the scene started). `LightMask.color` arrives white and multiplies the light's
colour; above 1 brightens. A param of type `color` is in the author's sRGB: `fa_scene_rgb(c.rgb)` converts it in a linear scene.
The material takes `params`, `textures` and `shader` or `graph`, and refuses the keys of a surface (blend, lighting and so on) at
their place. `material.graph.nodes` with `"kind": "light"` returns the nodes it takes and a complete "passing clouds" graph, and a
compile error of a graph names the node. The node `light.direction` is `LightInput.direction`.

How the picture maps to the light:

| Light | What `uv` covers | `direction` |
|---|---|---|
| spot | the cone: the edge of `spotAngle` on the edge of the picture (perspective) | the ray to that point of the picture |
| directional | one tile of `Light.size` metres, repeated, one of them centred on the world origin like a cookie's | (0, 0, -1) |
| point | the equirectangular panorama of the directions (longitude across, latitude down, the centre forward) | every direction |

A point light's function is drawn on the six faces of a cube, so `direction` is the input that has no seam. An area light ignores
`function`, as it ignores a cookie. The function takes the place of the light's `cookie`; when the material is missing, is not of kind
`light` or does not build, the light keeps its cookie, or shines plain, and an error says so once. `factoria validate` reports the same
mistake with the materials the project has. A device that cannot draw into RGBA16F textures that filter shines the lights without
their functions, with a warning (`render.supports lightFunctions`).

### When it is drawn, and the limits

- A light that is not seen costs nothing: a point or spot light out of view or whose range does not reach into it does not ask for
  its picture.
- A function that does not read the time is drawn once, and again when its params, the material or one of its textures changes. A
  function that reads the time is drawn again when the clock moved; with the game paused it is not.
- Lights with the same function, the same `functionParams` (and, for spot lights, the same `spotAngle`) share one picture.
- At most 16 animated pictures are redrawn in a frame, the oldest first, so with more than 16 each moves at a lower rate. Pictures
  that do not exist yet are all drawn at once.
- At most 32 different pictures of spot and directional lights and 8 of point lights exist; the lights over that shine without theirs
  and a warning says so once.
- A picture is 254 x 254 texels (a point light's: six of them), filtered like a cookie, so fine detail wants a low frequency.
- The time is the engine's clock: the same time gives the same pictures, in a test, a replay or a capture.

A function costs one small draw per picture that is redrawn (a full screen triangle of 256 x 256 pixels) on top of what a cookie costs,
so a graph with many noise octaves costs its own pixels once per redraw, not per lit pixel. Measured numbers are in "Cost" below.

The lightmap bake and the ray traced bounces do not read functions (nor cookies): a `baked` light's direct light in the lightmap is
the plain light.

### Volumetric fog

The fog reads cookies and functions: the shaft of a light with `volumetric` above 0 shows the picture across it. Only the lights
that have one pay for it.

## Light channels

`Light.lightChannels` and `MeshRenderer.lightChannels` (also `Terrain.lightChannels`) are bit masks of 8 channels, bits 0..7:
a light lights a mesh only when the two share a bit. -1 is every channel, 0 none; the default is 1 on all of them, so a scene that sets
nothing is lit as before. Use it to keep a fill light off the walls, a character's rim light off the floor or an interior lamp off the
exterior.

```json
{ "type": "Light", "data": { "type": "point", "lightChannels": 2 } }
{ "type": "MeshRenderer", "data": { "mesh": "cube", "lightChannels": 3 } }
```

- It filters the light of every kind (directional, point, spot, area) in the engine's lighting, in a material's own `light()` and
  `lighting()` (`fa_light(n)` gives a sample of no colour) and in a full shader's `fa_light`.
- **Shadows are not filtered.** A mesh casts its shadow from every shadow casting light, whether or not the light reaches it
  (`castShadows` on the mesh and on the light are what turn shadows off).
- Ambient, sky, emission, reflection probes, lightmaps and light probes are not lights and are not filtered. A lightmap bake, the
  realtime GI grid and ray traced effects ignore the channels: a `baked` light reaches every lightmapped mesh.
- The volumetric fog is not a mesh: it shows every light with `volumetric` above 0.
- What has no mask of its own is on channel 0 (mask 1), so a light without bit 0 does not light it: water (its
  caustics too), foliage, voxels, geometry caches, sprites in 3D (billboards), world canvases and HLOD proxies.
- Meshes with different masks are drawn apart (they do not share an instanced draw); meshes with equal masks do. Each draw tests the
  masks only when a light of the view or the mesh is not on the default channel.

## Cost

Frame time on an Apple M5 (Metal), Release, 1920 x 1080: 60 meshes, the sun with shadows and 8 spot lights (one in the fog rows),
medians of five `perf.profile` runs of 300 frames, taken in turns with a build from before these features. The GPU bounds the frame and
runs differ by about 0.3 ms, so smaller differences cannot be told apart.

| Scene | Before | Now |
|---|---|---|
| no function, every light and mesh on the default channel | 12.1 ms | 12.3 ms |
| 1 animated function | | 12.1 ms |
| 8 animated functions, all different | | 12.2 ms |
| volumetric fog, one spot light | 9.9 ms | 9.7 ms |
| the same with a cookie (before, the fog ignored it) | 10.2 ms | 10.3 ms |

Eight animated pictures together stay inside that noise, so each costs under 0.1 ms. Neither a scene that uses none of this nor the
cookie in the fog shows a cost these runs can measure.
