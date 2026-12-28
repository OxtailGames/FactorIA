# Global illumination: one setting for bounced light

`SceneSettings.globalIllumination` says how a 3D scene gets the light that bounces between its surfaces, and leaves the machine to
do what it can of it:

```js
world.settings.globalIllumination = "gather";
```

| Value | What you get |
|---|---|
| `"none"` (default) | nothing changes: the older fields decide (`PostProcess.ssgiEnabled`, `softwareRays`, `render.rayTracing.gi`) |
| `"probes"` | no light worked out from the picture or by tracing: ambient light, light probes, probe volumes, `RealtimeGI`, lightmaps |
| `"screen"` | screen-space global illumination: what the picture shows lights what it shows (cheap; nothing off screen) |
| `"gather"` | probes over the screen that trace rays: the whole world round the camera lights the picture, emissive meshes included |

A scene that does not set it draws and costs what it did.

## Which to choose

| Your game | Desktop and consoles of that class | Phones, the web, weaker machines |
|---|---|---|
| levels that do not change, lamps that stay put (interiors, puzzle rooms, stylised scenes) | baked lightmaps and probes: the best picture for the least cost | the same |
| lamps that move or switch, neon and glowing screens, doors that let daylight in, levels built or broken while playing | `"gather"` | `"probes"` with a `RealtimeGI` grid |
| large open worlds with a time of day | `"probes"` with probe volumes, `"gather"` where the rooms matter and the machine has time to spare | `"probes"` |
| bright outdoor scenes with little shade | `"none"` or `"screen"`: bounced light changes them little | `"none"` |
| XR | baked light or `"probes"`: `"gather"` gives the eyes only the screen technique | the same |
| stills and film shots | the path tracer (`render.pathTracer`, RAY_TRACING.md) | |

A 2D game has no use for this setting. Start with `"gather"` and let the graphics preset scale it down: on a machine that cannot
draw it you get `"screen"` or `"probes"`, so light the game so that it still reads without bounced light.

## Which wins

| First that applies | The bounced light of the picture |
|---|---|
| the path tracer draws, or `render.rayTracing.gi` is `"perPixel"` on a GPU that traces | the hardware rays' own; `globalIllumination` is not used |
| `globalIllumination` is not `"none"` | what it says; `PostProcess.ssgiEnabled` and `softwareRays` are not used |
| `softwareRays` is not `"off"` | the software rays (SOFTWARE_RAYS.md) |
| `PostProcess.ssgiEnabled` | screen-space global illumination |

Lightmaps, light probes, probe volumes and `RealtimeGI` stay what they are under `"screen"` and software rays, which add what
they find on top: use one or the other in a scene. `"gather"` keeps them apart by itself (the next section).

## What the gather lights

| Surface | Bounced light (diffuse) | Reflection |
|---|---|---|
| opaque, nothing baked | the gather's; a `RealtimeGI` grid is left out | roughness above 0.35 (all of it above 0.65): the gathered light in place of the sky's reflection; smoother: as before |
| lit by a lightmap, a `LightProbeGroup` or a `ProbeVolume` | the baked one, unchanged | as before |
| transparent meshes, water, particles, fog | as without the gather: ambient light and sky, probes, `RealtimeGI` | as before |

- While a `ProbeVolume` is in view, every mesh with `receiveGI` on counts as lit by it, inside its box or not.
- With a `ReflectionProbe` in the scene, no surface takes its reflection from the gather.
- Smooth surfaces get no traced reflection: use a `ReflectionProbe`, or screen-space reflections (`PostProcess.ssrEnabled`).
- Transparent surfaces, water and fog have no share of the gathered light: indoors they keep the ambient light of the sky.
  Where that shows, lower `ambientLight` or give the room a `ReflectionProbe` or a light probe.

## Tiers and fallbacks

`"gather"` needs compute shaders (not WebGL 2 or OpenGL ES 3.0): `render.supports {"feature": "giGather"}` says whether this GPU
draws it. Where it cannot, it draws as `"screen"`, and where that cannot either, as `"probes"`; the first frame warns. The graphics
preset (UPSCALING_PRESETS.md) caps it the same way. The eyes of an XR view have no probes and draw it as `"screen"`, and so does every
camera after the GPU refused the probes' memory, until the game's image is made again (a new window size or render scale).

| Preset | `"gather"` draws as | A probe for each | Rays per probe and frame |
|---|---|---|---|
| `low` | `"probes"` | | |
| `medium` | gather, low quality | 24 x 24 pixels | 8 |
| `high` | gather, medium quality | 16 x 16 pixels, a second one at edges | 8 |
| `ultra`, `custom` | gather, high quality | 16 x 16 pixels, a second one at edges | 16 |

## How the gather sees

A probe sits on the surface in the middle of each tile of the screen (the table above), with a second one where the tile has an
edge. Its rays lean to where the frame before found light. A ray first looks in the depth image close to the probe (contact, and what
is in no distance field), then walks the distance fields of the meshes (so what the rays see is the table of SOFTWARE_RAYS.md, "What
the rays see"), and takes the sky where it leaves the world. Each pixel blends the probes round it that
lie on its surface, plus a small occlusion from the depth image for the corners the probes are too far apart for.

A small bright mesh (emission above 1 in linear light, no side of its box over 1 m) would be hit by too few rays and leave
blotches, so it is also a light for the lit points of the traced world: a ball with the area of its box (of one face for a flat
one), with a shadow ray. There are 32 of them at most, beside the scene's own lights (64 in all), and each part of the traced
world takes its 8 strongest lights, so among many lamps close together the weakest are left out. A glowing mesh left out there,
like a larger or dimmer one, is found by the rays; no ray brings back more than 16. A mesh under the size the traced world
takes (SOFTWARE_RAYS.md, "What the rays see") is not in it, glowing or not.

The result is worked out for each 2 x 2 block of pixels, spread over the screen following depth and normals, and averaged over up
to 32 frames (only over frames that saw the same surface), so a change takes a moment to settle. How much of that memory stays
when the world changes depends on the change. After a big one (a light or a glowing mesh that is a good part of the light near
the camera switched on or off or jumping by more than three times, or the sky jumping) it is cut to a few frames until the light
rests again, so that the old light goes fast, at the price of more grain meanwhile. While a mesh or a light comes, goes or moves
it is cut less, and while only colours and intensities vary (a flickering lamp, a day and night cycle) more of it is kept still,
so that the picture does not boil. A camera cut is not announced to it: where the point a pixel sees was off screen on the frame
before, or at another depth there (more than 3% of the distance plus 2 cm), its average starts again; where a new view happens to
have a surface at the same depth, old light is averaged in for those 32 frames. Where DLSS Ray Reconstruction takes the frame
(with ray tracing on), it gets one unaveraged value for every pixel instead.

## Against the path tracer

Four small rooms at 160 x 90, each against the path tracer (512 samples); the mean difference of a pixel, out of 255 (Apple M5):

| Room | without global illumination | gather low | medium | high |
|---|---|---|---|---|
| Cornell box with a point light | 75 | 12.9 | 13.1 | 13.1 |
| a corridor lit through one door | 148 | 3.3 | 3.2 | 3.4 |
| open ground, sun and boxes | 8.4 | 3.8 | 2.7 | 2.7 |
| lit by one small emissive lamp only | 71 | 10.1 | 8.9 | 8.6 |

In closed rooms it comes out somewhat brighter than the path tracer (about 10 % in the Cornell box). After a lamp is switched off
or moved, the lit points of the traced world take about 150 frames to rest in a room this small, and more in a large world; the
picture follows as they do, and then matches one that never saw the old lamp within a few levels.

## What it costs

One scene (a market street of one of the example games, emissive signs, no light entity) at 1920 x 1080 on an Apple M5, Release,
medians of three or four rounds on a machine that was also doing other work. The error is against a converged picture traced
through the same distance fields (16 rays for every pixel): the mean difference out of 255, and the share of pixels more than 10
off.

| | GPU ms added | GPU ms added while every lit point is updated | Ray memory MiB | Error: mean | pixels off |
|---|---|---|---|---|---|
| `"none"`, `"probes"` (no probes baked) | 0 | | 0 | 9.3 | 59 % |
| `"screen"` | 6.7 | | 0 | 9.4 | 55 % |
| `"gather"`, preset `medium` | 4.3 | 5.1 | 105 | 1.9 | 3.2 % |
| `"gather"`, preset `high` | 5.9 | 6.8 | 116 | 1.8 | 2.4 % |
| `"gather"`, preset `ultra` | 8.0 | 8.9 | 117 | 1.7 | 2.2 % |
| `softwareRays: "on"`, for comparison | 10.1 | 10.1 | 80 | 1.3 | 1.5 % |
| `softwareRays: "high"` | 19.1 | 19.3 | 80 | 1.2 | 1.2 % |

The CPU time of a frame stayed between 1.5 and 3 ms in all of them. The GPU times moved by about 0.3 ms from run to run at preset
`medium`, and more under load. At every preset `"gather"` costs less than `softwareRays` `"on"`, and it is less exact on a still
picture.

The errors are those of a converged scene. This street holds some 2,800 pages of lit points and 48 are lit in a frame, so it
converges over about 3,000 frames: at preset `medium` the mean error is about 3 after 200 frames and 2 after 400.

## Limits

- The rays are traced in the distance fields, also on a GPU with ray-tracing hardware.
- The limits of software rays (SOFTWARE_RAYS.md, "Limits") are the limits of `"gather"`: the reach of the clipmaps, the pages, the
  meshes. Skinned meshes are lit but give no bounced light.
- Detail finer than a probe tile (a small gap, a thin leg) gets the light of its surroundings.
- `CameraView` textures, render targets and `camera.capture` draw no post effects and no probes: they have no bounced light from
  `"screen"` or `"gather"`. A studio camera keeps its own light and its own `PostProcess`.

How it is built: [the design page](design/ARCHITECTURE_GLOBAL_ILLUMINATION.md) (repository only, not in the binary).
