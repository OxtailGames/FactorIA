# Software rays: bounced light without ray-tracing hardware

`SceneSettings.softwareRays` `"on"` gives a 3D scene one bounce of diffuse light, and more over the next frames, on any GPU with
compute shaders. Light that a sunlit wall throws back into a room, the glow of an emissive sign on the floor under it, a room that
goes dark when its door closes: all without baking, so it follows moving lights, broken walls and worlds that stream in.

```json
{ "settings": { "softwareRays": "on" } }
```

It is `"off"` by default and costs nothing then: no pass, no buffer, no thread. It runs where `render.supports
{"feature": "softwareRays"}` says so (compute shaders and an RGBA16F image they write; not on a GPU or browser without them, where one
warning is logged and the picture stays as it was).

| Value | Rays of the picture | Use |
|---|---|---|
| `"off"` | none | the default |
| `"on"` | one for each area of 4x4 pixels a frame | the normal choice |
| `"high"` | one for each area of 2x2 pixels a frame | less grain, about twice the GPU time of `"on"` |

Both trace the same world and light it the same way.

## What it does to the picture

Every surface normally takes the ambient light (`ambientLight`, or the sky) from all sides, whether the sky is visible from there
or not. With software rays, the rays of the pixels round a spot and of the frames before find what it really sees: the sky where
the ray leaves the world, the light of another surface where it hits one. That takes the place of the ambient light. A closed room
with no lamp turns dark; a room with a window gets the light the window lets in; the direct light of your lamps does not change.

The result is smoothed over a few frames, so a change takes a moment to settle: most of it in a second or so, the last of the bounces
in a few seconds in a pale room. A still scene ends with no work done on the world or its light (the rays of the picture and their
filter stay).

## What the rays see

| In the traced world | Not in it |
|---|---|
| `MeshRenderer` meshes that stand still in their shape, at least 0.5 m long on their longest side | skinned and morphed meshes, geometry caches |
| the `cube`, `plane` and `quad` primitives (as exact boxes) | blended materials, billboards, canvas meshes, sprites |
| `Terrain3D` (with one earth colour, whatever its layers show) | voxel volumes, water |
| the nearest level of a `LodGroup` | its other levels and HLOD stand-ins |

Lights: the first `Directional` light as the sun, `Point` and `Spot` lights (an area light counts as a point), at most 64 (of more,
those that matter near the camera); emissive
materials; unlit meshes glow with their colour. Their shadows on the bounced light are traced through the distance fields, not read
from the shadow maps. The albedo of a surface is the average of its texture and colour, so a red and white checkered wall bounces
pink.

A mesh that moves keeps working: the world is updated where it was and where it is. A mesh that moves every frame keeps the light of
the whole world converging, at a bounded cost per frame.

## The distance field of a model

Each mesh is traced as a distance field, made from its triangles the first time it is needed (on a worker thread) and kept in
`.factoria/cache/sdf`. Until it is ready the mesh is not in the world; a screenshot or a run without a window waits for it. A mesh a
script keeps changing has no field until it rests. The model's import setting `distanceField`
in `assets.json` decides which have one:

- `"auto"` (default): meshes at least 0.5 m long;
- `"on"`: whatever their size;
- `"off"`: never (thin foliage, fences and other shapes a field turns into solid blocks).

A surface in a field is about one voxel thick: a wall 5 cm thick holds the light back, and a gap narrower than a voxel or two
closes. A mesh with many open edges (a single plane, a tent) is treated as two-sided.

## Looking at it

`render.debug_view` (or the editor's View > Viewport view menu) has three views of the traced world. Choosing one builds the world
even with `softwareRays` off.

- `softwareFields`: what a ray hits, coloured by its normal;
- `softwareClipmap`: the same through the clipmaps alone, coloured by level (red, yellow, green, blue);
- `softwareCache`: the light the surfaces give back; magenta where a hit has none yet.

`game.render_stats` reports `softwareRays`: meshes, pages, fields, memory, and what is still being updated.

## What it costs

On an Apple M5 at 1920 x 1080, a street scene with a dozen lamps takes about 9 to 12 ms more per frame with `"on"` and about 17 to
20 ms with `"high"` (whole frame time, which moves with what else the machine does). Use it where the frame has that room, or leave it
to the quality presets of your game to turn on: a script can set it (`world.settings.softwareRays = "on"`).

## Limits

| | |
|---|---|
| Reach | four clipmaps round the camera, 32, 64, 128 and 256 m across; voxels of 0.25, 0.5, 1 and 2 m |
| Pages of surface | 4096 (of 2 m at the finest level); what does not fit is left out (`dropped`) |
| Meshes | 2048 (`instancesLost` counts the rest) |
| Fields on the GPU | 16 MB (`fieldsLeft` counts those that did not fit) |
| Per frame | 96 pages rebuilt and 48 lit again, in turn |
| Memory | about 65 MB of buffers on the GPU, plus one picture-sized image per camera (16 MB at 1080p) and the denoiser's history |

## With other effects

- It takes the place of `PostProcess.ssgiEnabled` where both are on.
- `SceneSettings.globalIllumination` other than `"none"` takes its place: `"gather"` traces the same world with probes over the
  screen (GLOBAL_ILLUMINATION.md, "Which wins").
- It does not run where ray tracing gives bounced light per pixel (`render.rayTracing.gi` `"perPixel"`) or the path tracer draws.
- Screen-space ambient occlusion still applies on top, so deep corners can come out darker than they should.
- Light probes, probe volumes and lightmaps: what software rays change is worked out against the ambient light of the sky or
  `ambientLight`, so on a surface that one of these lights instead the result is wrong. Use one or the other in a scene.
- It draws nothing in the eyes of an XR view.
- One traced world is shared by the cameras of a split screen, centred on the first. `CameraView` textures and `camera.capture`
  are drawn without the effect.

How it is built: [the design page](design/ARCHITECTURE_SOFTWARE_RAYS.md) (repository only, not in the binary).
