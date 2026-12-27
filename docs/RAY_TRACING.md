# Ray tracing (M79)

Ray tracing lets the renderer ask the scene questions that the shadow maps and the screen-space effects only approximate: "is there
something between this point and the light?", "what does this mirror reflect?", "how much of the sky does this corner see?". The GPU
answers with a **ray query** inside a compute shader, against **acceleration structures** it builds from the scene's meshes. It is off by
default, and free when off.

> **What exists today.** Milestone 79 brings ray tracing one piece at a time. This version has the **shared interface**: the
> settings below, the `raytracing` rows of `render.supports`, the command `render.ray_tracing`, and the acceleration structure calls of
> the GPU interface (`engine/render/src/gpu/`; docs/design/ARCHITECTURE_RENDERING_RAYTRACING.md describes it, repository only, not in the binary).
> The Direct3D 12, Vulkan and Metal backends build acceleration structures and run inline ray queries on a GPU that has them (the table below).
> **Six effects draw with rays so far: `shadows`** (the sun's shadow, hard or soft, "Shadows", below), **`ao`** (ambient
> occlusion, "Ambient occlusion", below), **`reflections`** (mirror and glossy reflections, "Reflections", below), **`translucency`**
> (refraction through glass and liquids, "Translucency", below) **`gi` = `probes`** (the light probes of the `RealtimeGI` grids updated
> with rays) and **`gi` = `perPixel`** (a bounce traced for every pixel, "Global illumination", below). `render.ray_tracing` says what is
> traced (`active`, with the reason). The sections below say what each part does and mark what is planned.
>
> **The scene's acceleration structures (package P1s)** are built by the renderer on a device that can trace, when `enabled` is true and
> an effect is on ("Which objects are traced", below). Direct3D 12, Vulkan and Metal run them; the shadow kernel reads them.

## The settings

```json
{ "render": { "rayTracing": { "enabled": true, "shadows": "soft", "ao": true, "reflections": false,
                              "translucency": false, "gi": "off", "surfaces": "full", "raysPerPixel": 1,
                              "lightRays": 1, "maxInstances": 65536 } } }
```

Every key is optional; a key you leave out keeps its default, and a project with no `render.rayTracing` (or with every key at its
default) writes nothing to `factoria.json`.

| key | values | default | meaning |
|---|---|---|---|
| `enabled` | `true`, `false` | `false` | The master switch. `false`: nothing below is read, no acceleration structure is made, no pass is added to the frame, no memory is held. |
| `shadows` | `off`, `hard`, `soft` | `off` | `off` = the shadow maps of the lighting. `hard` = one ray per pixel towards the sun, the shadow of the directional light that has `castShadows`, and of up to three point, spot and area lights (a sharp edge; "Shadows", below). `soft` = `raysPerPixel` rays towards points of the sun's disc, denoised (the edge softens with the distance to the caster; "Soft shadows", below). |
| `ao` | `true`, `false` | `false` | Ambient occlusion traced with rays, instead of the screen-space one ("Ambient occlusion", below). |
| `reflections` | `true`, `false` | `false` | Reflections traced with rays: a surface smoother than roughness 0.25 gets one mirror ray per pixel; one from 0.25 to 0.65 gets `raysPerPixel` rays spread by its roughness, denoised, and fades into the screen-space reflections and the probes towards 0.65 ("Reflections" below). Rougher surfaces keep the old reflections. |
| `translucency` | `true`, `false` | `false` | Refraction through glass and liquids traced with rays: a ray bent at every interface of the closed mesh, tinted by the volume, instead of the screen-space refraction ("Translucency", below). |
| `glassLayers` | 1 to 16 | `4` | How many panes and volumes a refracted ray goes through ("Translucency"). |
| `gi` | `off`, `probes`, `perPixel` | `off` | Global illumination. `off` = the engine's own (light probes and the ambient). `probes` = the probes of the `RealtimeGI` grids updated with rays instead of raster captures ("Global illumination", below). `perPixel` = one bounce traced for every pixel of the main camera, denoised, in place of the probes' and the ambient light of the lit meshes (the most expensive: `raysPerPixel` rays per pixel; "Global illumination", below). |
| `surfaces` | `flat`, `full` | `full` | What a ray sees where it lands. `full`: the surface as the mesh draws it: smooth and normal mapped shading, the base colour, roughness, metallic, emission and occlusion textures, and the holes of cutouts (alpha clip). `flat`: the material's flat colour and factors on faceted triangles, and no cutout is alpha tested ("What a ray sees", below); cheaper, for a slow GPU. The path tracer reads it too, also with `enabled` false. |
| `raysPerPixel` | whole number, 1 to 16 | `1` | Rays of each effect per pixel and frame; the denoiser makes up the rest. A value outside the range is **clamped**, not an error. |
| `lightRays` | whole number, 1 to 4 | `1` | Shadow rays at every hit towards the point, spot and area lights (`surfaces` `full`; [RAY_TRACING_HITS.md](RAY_TRACING_HITS.md)). More = less noise where many lights overlap, more cost. Clamped. |
| `maxInstances` | whole number, 1 to 1048576 | `65536` | The most instances the top-level acceleration structure holds; when a scene has more, the nearest to the camera come first. Clamped like `raysPerPixel`. |
| `maxCustomMaterials` | whole number, 0 to 32 | `8` | Passes of custom materials whose `surface()` runs where reflections and per-pixel GI hit ([SHADERS.md](SHADERS.md)): one per material and set of textures; the rest show their constants. Clamped. |

Rays are asked for only when `enabled` is true **and** at least one effect is on (`shadows` other than `off`, `ao`, `reflections`,
`translucency`, or `gi` other than `off`). The master switch alone, or an effect with the switch off, asks for nothing.

A wrong key, name or type is an error that names the JSON pointer, what is wrong and a "did you mean":

```
factoria.json#/render/rayTracing/shadows: "sofft" is not a valid shadows mode  (Hint: Did you mean 'soft'?)
```

The settings are read from `factoria.json` at the start and changed while the game runs with the command `render.ray_tracing`.

## Graphics presets, the editor and the menu kit

The graphics preset (`render.graphicsPreset`, the command `graphics.preset`; [UPSCALING_PRESETS.md](UPSCALING_PRESETS.md), "Graphics presets") caps ray
tracing like it caps the other costly effects: it only lowers what the project asks for and **never turns ray tracing on**. A project
with `render.rayTracing.enabled` false traces nothing at any preset.

| preset | traced with rays (at most) | rays per pixel | why |
|---|---|---|---|
| `low`, `medium` | nothing: the shadow maps, the screen-space occlusion and reflections, the probes | | A trace costs a top-level structure build and a pass per effect every frame; the two presets are for a GPU that has little to spare, or none that traces. |
| `high` | `shadows: "hard"` and `ao` | 2 | The two cheapest effects: one ray per pixel towards the sun, and the ambient occlusion with a short ray. |
| `ultra`, `custom` | everything the project asks for | no limit | The soft shadows (`raysPerPixel` rays), reflections and translucency cost several rays per pixel; `gi: "probes"` is a ray pass over the probes, and `gi: "perPixel"` (rays per pixel, a denoiser; the most expensive effect) is only allowed here: no lower preset names it. |

A device that cannot trace (Direct3D 11, OpenGL, OpenGL ES 3, WebGL2, or a GPU without the ray queries) behaves as before: the presets
change nothing there, because there is nothing to cap. The cap is applied by the renderer, so the order of `graphics.preset` and
`render.ray_tracing` does not matter: the setting you wrote stays as you wrote it (`render.ray_tracing` returns it), and
`presetCap` of the same command says what is drawn: `{preset, capped, effective}`, `effective` being the setting after the caps;
`active` and `reason` follow `effective`. Picking `ultra` or `custom` again lifts the cap.

The editor's **Graphics settings** window (View > Graphics; [editor/EDITOR_PANELS_WORLD.md](editor/EDITOR_PANELS_WORLD.md), "Graphics
settings window") has a **Ray tracing** group (the switch, `shadows`, `ao`, `reflections`, `translucency`, `gi`, `raysPerPixel`) and a **Path
tracer** group (the switch, `samplesPerFrame`, `maxSamples`) that write `render.rayTracing` and `render.pathTracer` of `factoria.json`. A
line at the top of the group says whether this machine can trace; where it cannot, it gives the reason, a hint to choose a backend that
traces with `graphics.backend` and a note that the window cannot show the effect, and the controls stay editable, because a project is
written for the players' machines (the editor draws with Direct3D 11 on Windows, the game may ship d3d12): the file asks for rays all the same. `gi` lists `off`, `probes` and `perPixel`, all of them drawn.

The menu kit's Graphics tab ([MENUS.md](MENUS.md)) has a fifth page, **Ray tracing**: an on/off switch and a quality that cycles `high`
(hard shadows and ambient occlusion) and `ultra` (everything above), the two tiers of the presets. A player's choice is saved in
`settings.graphics.rayTracing` (`{enabled, quality}`) and applied with `render.ray_tracing` at each start; the page's note says when the preset
caps it, and on a device that cannot trace both rows are greyed out with the reason.

## The command

`render.ray_tracing` reads or changes the same settings (no argument reads them; any key changes those and keeps the rest):

```
factoria call --no-graphics --project my_game render.ray_tracing '{"enabled":true,"shadows":"soft"}'
```

It returns the settings plus:

| field | meaning |
|---|---|
| `supported` | what `render.supports {"feature":"raytracing"}` answers on this device (false without a renderer, for example with `--no-graphics`). |
| `active` | whether an effect that draws with rays is on and the device traces: in this version `enabled` with `shadows` other than `off`, or `ao`, `reflections`, `translucency` or `gi` = `probes` or `perPixel` on, on a device that can trace. It does not look at the scene: a scene with no directional light that casts shadows has nothing to trace (see "Shadows"). |
| `reason` | empty while `enabled` is false; otherwise what is traced, or why nothing is (the device's reason, or that no effect that draws with rays is on). |
| `localShadows` | `{cap, candidates, traced}`: the most point, spot and area lights traced per camera and frame (3), how many asked for a shadow in the last frame, and how many of them were traced (the rest keep their maps). 0 and 0 while `shadows` is `off` or nothing is active. |
| `giProbes` | `{active, wanted, reason, grids, probesPerFrame, budget}` for `gi` = `probes`: `wanted` is whether the setting, after the graphics preset's caps (`presetCap.effective.gi`), asks for the probes (a preset below ultra caps `gi` to `off`: `wanted` is false and `reason` names the preset); whether rays updated at least one probe in the last frame, why not when they did not (no `RealtimeGI` in the scene, no probe due, the device refused the kernel, no traced scene yet), the grids updated, the probes updated and the most the settings allow per frame. All zero and empty while `gi` is not `probes`. |
| `giPixel` | `{active, wanted, reason}` for `gi` = `perPixel`: `wanted` is whether the setting, after the graphics preset's caps (`presetCap.effective.gi`), asks for it (a preset below ultra caps `gi` to `off`: `wanted` is false and `reason` names the preset); whether the last frame's lit meshes read the traced bounce, and why not when they did not (the device refused the kernel, no traced scene or prepass, no image the lit shader can read on this device, the fallback is running, no camera drew the scene). Inactive and empty while `gi` is not `perPixel`. |
| `denoiser` | `{reflections, gi, reason}`: who denoises the traced reflections and the per-pixel GI in the last frame: `"rayReconstruction"` (DLSS Ray Reconstruction, which draws the frame with their noisy images), `"engine"` (the engine's denoiser) or `"off"` (the effect is not drawn, or no camera traced it in the last frame). The ambient occlusion and the shadows always keep the engine's denoiser. `reason` is empty unless `render.upscaler` `rayReconstruction` is on and does not take them (docs/UPSCALING_VENDORS.md, "DLSS Ray Reconstruction"). |
| `changed` | whether this call changed a setting. |

## Does this GPU trace rays? `render.supports`

Two rows of `render.supports` (the same answer as `Renderer::supports("raytracing")` in C++):

| row | true when | reason when false |
|---|---|---|
| `raytracing` | the device has **ray queries** and **acceleration structures** (Direct3D 12 with DXR 1.1, Vulkan with `VK_KHR_ray_query`, Metal on a GPU with ray tracing) and the engine's backend builds them | names the backend and what is missing: what the GPU, the driver or the OS lacks |
| `raytracingPipeline` | the GPU also has ray tracing **pipelines** and shader binding tables. **Reported only**: the engine traces with inline ray queries in compute shaders and never uses pipelines, so a GPU without them still traces | the same reason, or "no ray tracing pipelines" on a GPU with ray queries only |
| `raytracingTextures` | a ray tracing kernel can also sample **any texture by number** (a texture table: bindless descriptors on Direct3D 12 and Vulkan, argument buffers tier 2 on Metal). Without it `surfaces: "full"` draws as `flat` (what a ray hits has the flat colour and factors of its material) and the log says why once | the reason of `raytracing`, or what the texture table misses |

Ask before you turn an effect on, and draw without it when the answer is false:

```js
const rt = fa.call("render.supports", { feature: "raytracing" });   // { feature, backend, supported, status }
if (!rt.supported) { /* keep the shadow maps and the screen-space effects */ }
```

## What a ray sees

With `surfaces` `full` (the default) a ray that hits a mesh reads its textures, normals and the holes of its cutouts, and the point is lit
by the sun, the lights around it, the sky and the fog; with `flat` it has flat colours under the sun alone. A custom material's `surface()`
runs where reflections and per-pixel GI hit it ([SHADERS.md](SHADERS.md), "`surface()` at a ray hit"). The surface, the light and what still differs from the screen are in [RAY_TRACING_HITS.md](RAY_TRACING_HITS.md).

The cost of `full` on the CPU side is one copy of the traced meshes' geometry in a GPU buffer (about 1.3 MiB for a floor of 40 models; skinned
and morphed instances are copied every frame); on the GPU, the texture reads at every hit, the alpha test of every cutout a ray crosses and
the shadow rays of the lights ("What it costs", below). Design: docs/design/ARCHITECTURE_RT_SURFACE.md (repository only, not in the binary).

## Shadows

`"shadows": "hard"` makes the shadow of the **directional light** with rays. It needs the light's `castShadows` on (the default is off, as
for the shadow maps) and a device that traces rays (the table below); the point, spot and area lights are traced too, three at most (below).

```
factoria call --no-graphics --project my_game render.ray_tracing '{"enabled":true,"shadows":"hard"}'
```

What the renderer does each frame, for the main camera:

1. The camera's prepass (depth and normals) is drawn as usual.
2. One compute pass, `rt-shadows`, casts **one ray per pixel** from the surface the pixel sees toward the sun and stops at the first
   triangle it finds. The ray starts a little in front of the surface (along the normal, more far away from the camera, so a distant
   pixel that covers more of the world does not shadow itself). It writes one image of the camera's size: the sun's visibility, 1 lit and 0 in shadow.
3. The lit pass reads that image instead of the cascaded shadow map for the sun. Where the image does not describe the pixel (the edge of a mesh, where the
   depth it stored differs from the depth being drawn, a sky pixel, a pixel of a **blended** (translucent) mesh or of a material with a **full shader**) the
   cascades answer, so a silhouette never shows a hole.

The cascaded shadow maps are still drawn: fog and light shafts, subsurface scattering and the local lights share the same atlas. So this
version does not save the cost of the cascades; it replaces what the sun's shadow looks like (no cascade seams, no map resolution) at the
cost of one ray per pixel and one image (RGBA32F, the size of the camera: 16 bytes a pixel, about 8.3 MB at 960 x 540).

What casts: every traced mesh whose `MeshRenderer.castShadows` is on (the scene's acceleration structures, "Which objects are traced"). A **blended**
(translucent) mesh casts a solid shadow, as it does in the shadow map; a cutout casts the shadow of its opaque texels ("What a ray sees"). No
caster loses its shadow ("Soft shadows", below; glass can, see next).

**Glass throws a coloured shadow.** A mesh with `transmission` above 0 that casts shadows does not block the shadow rays. A second
pass, `rt-shadows-tint`, walks each pixel's ray to the sun and to each traced local light through up to 8 layers of glass: a thin sheet keeps
colour x `transmission` x (1 - `metallic`) x (1 - F0), a volume the same with Beer-Lambert inside and F0 at each face, also from within. The light is multiplied by the result: no bending (no caustics), no textures, not denoised (sharp in `soft`).
`MeshRenderer.solidShadow: true` keeps it solid, as do a backend without the kernel, a light that is not traced and a view with no traced
shadows. Terrain, cut-outs, LOD fades, full materials, blended surfaces, impostors, shells and fog get a traced light as if it were not there.
The path tracer tints too, reflections and `gi` not.

### Soft shadows

`"shadows": "soft"` casts `raysPerPixel` rays (1 to 16) per pixel toward random points of the sun's disc, and a denoiser (a temporal accumulation
and a wavelet filter) makes the visibility smooth. The size of the disc is the scene setting `skySunSize` (the sun's angular diameter in degrees,
0.53 by default, the real sun, whatever the `skyModel`): the penumbra grows with the distance between the caster and the surface, so a real sun
gives a sharp shadow near the caster and a soft one far from it, and a bigger `skySunSize` gives a wider penumbra. The engine's denoiser makes the visibility smooth
also when DLSS Ray Reconstruction draws the frame (a shadow is a mask, not light for it to separate). Where a pixel is fully in the
shadow of the disc, the shadow is the hard one. The noise is deterministic: the same frame (same serial) gives the same image. The cost on top of
the hard shadow: `raysPerPixel` rays, a second image of the camera's size plus the denoiser's history images, and about eight small full-screen
passes. Hard shadows stay one ray and no denoiser.

**No caster loses its shadow.** The rays see the instances of the scene's acceleration structure. When a frame has a caster they cannot see or
test, the lit pass takes the darker of the ray traced shadow and the cascaded shadow map for the whole frame (the shadow maps are still drawn),
so that caster keeps its shadow; with none, the shadow is the ray traced one alone. The casters that count: terrain, impostors (a far tree drawn
as a card), meshes drawn from compute buffers, meshes left out by the instance cap, the skinning budget or a missing vertex buffer, meshes whose
acceleration structure is not built yet, and, **only when the rays cannot alpha test** (`surfaces` `flat`, no texture table, or a cutout whose
geometry did not fit), **cutouts** (alpha clip): its rays pass through it, so its shadow is the cascade's, with the shadow map's resolution and
edge. The price of the rule is that in
such a frame the soft edge of every ray traced shadow is cut where the cascade is darker; to keep the full softness, avoid those casters or turn
their `castShadows` off.

**Point, spot and area lights.** With `shadows` on, the point, spot and area lights that have `castShadows` are traced too, **up to three per
camera and frame**: the most important ones (brightness, range and distance from the camera; a light keeps its slot while it stays among the
best, so the shadows do not flicker). The lights beyond the three keep their shadow maps, and a map no traced light needs is not drawn. In
`hard` every ray goes to the light's centre; in `soft` a point or spot light's rays spread over a cone as wide as the penumbra of its shadow
map (`shadowSoftness`) and an area light's rays go to points of its emitter, so its penumbra is the real one; a light with no softness is hard
in both. The result is denoised like the sun's. A caster the rays do not see (the list above) keeps its shadow from the map, as for the sun.
`render.ray_tracing` answers `localShadows` (`cap`, `candidates`, `traced`: the last frame) and its `reason` says it. A light with a full-shader
material, or a frame with a blended mesh, a decal, terrain, a transmissive or a subsurface draw still draws its maps (those draws read them), and so does
a traced light with `Light.volumetric` above 0 in a camera that draws the volumetric fog (the light shafts march through the maps); with the fog off or
`volumetric` 0 the map is skipped.
Design: docs/design/ARCHITECTURE_RT_SHADOWS.md (repository only, not in the binary).

**Without ray tracing.** On a device that cannot trace rays (OpenGL, OpenGL ES 3, WebGL2, Direct3D 11, or a GPU or OS without ray queries)
the setting changes nothing: the renderer logs **one** message that names the reason (the same one for every effect) and draws the shadow maps,
the frame it would draw with ray tracing off. If the device traces but cannot make the kernel or the image (or a driver rejects the compute pipeline), one more message says so, the sun keeps the
shadow maps, and `render.ray_tracing` answers `active: false` with that reason.
`render.supports {"feature":"raytracing"}` tells you before you turn it on.

**Cost.** Off: nothing, no pass, no image, no kernel. On: one compute dispatch of one ray per pixel, one image, plus what the acceleration
structures cost (P1s: every frame's TLAS build). The `drawCalls` of the stats count the dispatch.

Ray traced shadows are deterministic: the same frame gives the same image (a hard shadow uses no random number; the soft one draws its points from
the frame serial and the pixel, never a clock).

## Ambient occlusion

`"ao": true` darkens the creases, the contact between objects and the corners with rays instead of the screen-space effect (SSAO,
`PostProcess.ssaoEnabled`). It needs a device that traces rays (the table below) and works on the main camera, the one whose meshes are the
traced scene's.

```
factoria call --no-graphics --project my_game render.ray_tracing '{"enabled":true,"ao":true,"raysPerPixel":4}'
```

What the renderer does each frame:

1. From each pixel's surface, `raysPerPixel` rays (1 to 16) leave in a **cosine-weighted hemisphere** around its normal, each up to the occlusion
   radius, and stop at the first triangle they find. The pixel's visibility is the share of rays that got out: 1 open, 0 closed in.
2. The renderer's denoiser (temporal accumulation and an edge-aware filter) turns the noisy image into a clean one; one ray per pixel is enough for
   a still picture, more rays settle faster after a cut. The engine's denoiser also does it when DLSS Ray Reconstruction draws the frame: the occlusion is a
   darkening, not light for Ray Reconstruction to separate.
3. The picture is darkened where the occlusion is, after the opaque meshes and before glass, sprites, particles and the HUD, **exactly where the
   screen-space occlusion would darken it** and with the same strength: the radius and the intensity are the camera's
   `PostProcess.ssaoRadius` and `ssaoIntensity` when it has the effect on, else the component's defaults (0.5 m and 1). There is no second pair of
   controls: the same look with or without ray tracing. `PostProcess.ssaoQuality` is not used (the rays are `raysPerPixel`). The debug view `ao`
   shows the traced occlusion.

With `ao` on and a device that traces, the screen-space passes are not drawn. With `ao` on and a device that cannot trace, the log says why once
and the camera keeps its screen-space occlusion if it has one, and none otherwise. The same if the device traces but cannot make the kernel
(one message).

What occludes: opaque meshes and alpha-tested (cutout) ones, a cutout through its opaque texels only, so light passes between the leaves of a
card and the bars of a fence. With `surfaces` `flat` (or no texture table) **a cutout occludes as a solid surface**: it darkens its whole
triangle. Blended surfaces (glass, water) let the ambient light through.

Like the screen-space effect it multiplies the picture where it is drawn, so it darkens the direct light too, not only the ambient term. Off:
nothing, no pass, no image, no denoiser. On: one dispatch, one image and the denoiser's histories. The result is deterministic: the same frame
gives the same noise, and no clock or random number is read.

## Reflections

`"reflections": true` traces the reflection of the surfaces that are smooth enough to show one: a mirror ray for a sharp surface, a few rays
spread by the roughness for a glossy one. It needs a device that traces rays and a camera that draws the thin G-buffer (the prepass plus the
albedo, roughness and metalness images the engine makes for the screen-space effects; a device that cannot make them, or a frame that draws no
mesh, keeps the old reflections and the engine says so once).

```
factoria call --no-graphics --project my_game render.ray_tracing '{"enabled":true,"reflections":true,"raysPerPixel":4}'
```

What the renderer does each frame, for each camera that draws meshes:

1. One compute pass, `rt-reflections`, takes every pixel whose **roughness is under 0.65**. Under **0.25** it casts **one mirror ray** along the
   reflection of the view ray (the sharp path, as before). From 0.25 to 0.65 it casts **`raysPerPixel` rays** whose directions are drawn from the
   GGX distribution of the normals the camera sees (alpha = roughness squared), so the reflection is as blurred as the surface is rough; the
   draws are fixed by the pixel and the frame, so a frame renders the same twice. A pixel of the sky, a pixel with no G-buffer texel and a surface
   at 0.65 or rougher are not traced.
2. Where a ray ends on a mesh of the scene, the kernel shades that point ("What a ray sees": the lights, the indirect light, the sky and the
   fog; an `unlit` mesh is its colour). A metal tints the reflection with its own colour. The rays of a pixel that hit are averaged; the rays
   that left the scene add nothing.
3. The glossy pixels are denoised, the sharp ones are not (a mirror has no noise, and a history would drag a reflection that moves differently
   from the surface). The denoiser keeps two signals of the camera, the radiance and the share of pixels whose rays hit, reprojects them to where
   the **reflected image** was (the point behind the mirror, not the surface), and filters only between pixels of a similar roughness. With DLSS Ray
   Reconstruction drawing the frame (`render.upscaler.rayReconstruction`) the engine does not denoise them: the noisy images are composited as the rays wrote them and
   Ray Reconstruction denoises them with the specular hit distance (docs/UPSCALING_VENDORS.md; never run on NVIDIA hardware).
4. The screen-space reflections' pass blends the result into the lit picture with the same Fresnel weight, so a reflection is as strong as
   the old one would have been. Where the traced reflection does not cover the pixel (the rays left the scene, or the roughness is between 0.5 and
   0.65, where the traced share fades out), the screen-space march runs for the rest and then what the lit pass drew (the probes and the
   environment); there is no seam at 0.25 or at 0.65. A camera with no screen-space reflections in its post stack still gets the pass, for the
   traced pixels only.

Everything else stays as it was: the sky, every pixel of roughness 0.65 or more, and the whole picture on a device that cannot trace.

A reflection shows what "What a ray sees", above, says. Limits of this version: one bounce (a mirror seen in a mirror has no reflection of
its own). A pixel whose rays only partly hit shows the hit colour at full weight (the share of
rays is not kept, only whether any hit), so a reflection's silhouette is a little harder than the exact one. A sharp ray that leaves the scene
now lets the screen-space march look for the reflection (before, the pixel kept the lit picture as it was).

**Cost.** Off: nothing, and no denoiser history. On: one compute dispatch (a ray per sharp pixel and `raysPerPixel` per glossy pixel, each with
a shadow ray towards the sun at every hit and up to `lightRays` more towards the lights with `surfaces` `full`, and three rays with `flat`:
two parallel ones for the normal and the sun's), one image (RGBA32F, the camera's size), the denoiser's history
for two signals (four images each), plus the acceleration structures.

**Water.** A visible 3D `Water` with `reflection` above 0 gets its own mirror ray per pixel from the same kernel: its surfaces are drawn into an
image of their own (they are blended, so not in the prepass), and the hit replaces its screen-space walk (docs/rendering/RENDERING_3D_WATER.md,
"Reflections"). The cost, in the camera's size: one extra draw of the surfaces into a prepass-format image (depth and normal), one RGBA8 image of
their material, one more dispatch of one ray per water pixel and one more RGBA32F image (no denoiser); the rays are the same kernel, so a scene
with many water pixels pays for them as it does for glossy ones. It needs `Water`'s `waterDepth` on (the graphics preset), the G-buffer of the
frame, and a camera over the surface: under the water it is not asked for. It does not need `ssr` on. A device that refuses the kernel or the
images keeps the screen-space walk and warns once.

## Translucency

`"translucency": true` traces the light that goes **through** glass and liquids, instead of the screen-space refraction that bends the picture
behind them. It needs a device that traces rays and a camera that draws a transmissive mesh (a `MeshRenderer` with `transmission` above 0,
or a glTF part with `KHR_materials_transmission`); with no glass in view nothing is asked for.

```
factoria call --no-graphics --project my_game render.ray_tracing '{"enabled":true,"translucency":true}'
```

What the renderer does each frame, for a camera that draws glass:

1. One compute pass, `rt-translucency`, casts for every pixel one ray along the view ray as far as the opaque picture (the nearest surface of the
   scene that is not glass). If it meets a glass first, the ray is **bent by Snell's law** with the material's `ior` at every face, and goes on
   through the glass behind, up to `glassLayers` panes and volumes (past that, glass is passed straight and untinted). Inside a **closed volume**
   the light is absorbed by **Beer-Lambert** (`attenuationColor`, `attenuationDistance`) over the distance travelled; a total internal reflection
   stays inside. A surface with `thickness` 0 is a thin sheet, passed straight: behind the first, each tints the ray by its colour and
   `transmission`. Volumes **nest** (water in a glass, ice in water): where two overlap, the one with the higher `MeshRenderer.volumePriority`
   is there (equal: the one entered last), so no stretch counts twice. A camera inside a volume sees out through it.
2. Where the ray ends on a surface, it takes that surface's colour from the picture the camera already drew, if the picture shows the same surface
   at the point (textures, lights and shadows included); otherwise the kernel shades the hit, as it sees a ray that leaves the scene ("What a
   ray sees").
3. A **rough** glass (`roughness` above 0) widens the bent ray into a cone, once, at the first interface: one sample per pixel and frame from a
   sequence that depends on the frame and the pixel only, so the same frame draws the same image. The glass's own shader averages a few neighbours
   (a box of up to 5 x 5 pixels, wider with the roughness): there is no denoiser for this effect.

A traced reflection sees glass as a solid surface with its own colour; the ambient occlusion ignores it. Its shadow: "Shadows".

**Falls back, per pixel, to the screen-space refraction** (then the probes or the sky) where the kernel traced nothing: a device that cannot trace,
a pixel whose ray meets no glass, a camera that cannot make the refraction images, a mesh left out of the traced scene (terrain, impostors,
meshes over `maxInstances`, a mesh whose structure is not built yet). The engine warns once when the device refuses the kernel.

Limits: a shell thinner than 1 mm (the offset after an interface, plus 0.1 mm per metre) is not refracted correctly; where the ray meets an edge or a silhouette of the glass it passes unbent; with `surfaces` `flat` the glass is faceted. **Cost:** off, nothing. On: one compute dispatch (a ray per pixel, and a few more per glass interface), one image (RGBA32F, the camera's
size) and the acceleration structures.

## Global illumination

`gi: "probes"` changes who updates the light probes of the scene's **`RealtimeGI`** grids (the grids that give indirect light and bounces to
everything lit; see the component's doc strings). Without it the engine captures six pictures of the scene from every probe with the
rasteriser; with it a compute shader with ray queries traces `raysPerProbe` rays from the probe (64 by default; 16 to 256 on the component) on
a sphere set that turns a little every update, shades what they hit ("What a ray sees"; a ray that leaves the scene sees the sky), adds the light the grid's own probes already hold at the hit point (times the grid's `bounce`: the second, third... bounce
come from the following updates), and stores the result as the same nine spherical harmonics, depth moments and meta texel as before, blended
with the old value by the grid's `hysteresis`. The lit pass reads the grids as it always did, so nothing in your materials changes; what changes is
that an **emissive surface, a moving sun or a moved object** shows in the probes without any capture, and that the update cost is rays instead of
six scene renders.

```json
{ "render": { "rayTracing": { "enabled": true, "gi": "probes" } } }
```

- **Budget.** Each grid updates `rtProbesPerFrame` of its probes a frame (16 by default), the ones never updated first and then the ones updated
  longest ago; all grids together at most 64 probes a frame (each frame starts one grid
  further, so many grids share the 64). The graphics preset's `realtimeGiProbesPerFrame` is the raster captures' rate only; the preset's lever for
  the rays is its ray tracing tier (`rtGi`, below), which decides whether the probes are updated by rays at all. A `raysPerProbe` or `rtProbesPerFrame` out of range is clamped. A grid of 400 probes at 16 a frame is complete after 25 frames, and `render.gi_grid`
  says it (`framesPerCycle`). The cost grows with probes x rays, never with the screen. (Probes near the camera are **not** updated first.)
- **Free when off.** With `enabled` or `gi` off, or no `RealtimeGI` in the scene, nothing is made: the frame is the raster one.
- **Fallbacks.** On a device that cannot trace rays, or when the device refuses the kernel, the grids keep updating with the raster captures
  and `render.ray_tracing` (`giProbes.reason`) says why. When the ray pass does not run (a refused kernel at once, or two frames in a
  row without a traced scene), the raster captures take over for 120 frames and the rays are tried again. A grid reports `updatedBy`: `"rays"` or `"captures"`.
- **What the rays see.** The traced scene of "Which objects are traced" (so no terrain, and a material's own shader is not evaluated); the
  meshes the main camera does not draw this frame are not in it.
- **Where it runs.** "Where it runs", below, has the table. On D3D12 and Vulkan the rule for which side of a triangle is its front has not
  been measured either: until it is, they discard no probe inside a wall, which can leak light. docs/design/ARCHITECTURE_RT_GI.md (repository
  only, not in the binary) has the details.

### Per pixel: `gi: "perPixel"`

```json
{ "render": { "rayTracing": { "enabled": true, "gi": "perPixel", "raysPerPixel": 2 } } }
```

For every pixel of the **main camera** (the one whose meshes are the traced scene's) a compute shader sends `raysPerPixel` rays (1 to 16, 1 by
default) from the surface, spread over the hemisphere around its normal with a cosine weight, seeded from the frame and the pixel (the same
frame draws the same rays). What a ray hits is lit as "What a ray sees" says, plus the light the `RealtimeGI` grids hold at that point; a ray that leaves the scene sees the sky. The average is the **indirect diffuse light** of the
pixel: the denoiser (the diffuse one, its own history; DLSS Ray Reconstruction does it instead when it draws the frame and the device filters 32-bit float images) filters it, and the lit meshes use it in place of the term they read from the probes and the
ambient, multiplied by the surface's own albedo, so textures stay sharp. The direct light, the specular and the reflections do not change.

- **Cost.** Off, nothing, and no denoiser history. On: one compute dispatch (`raysPerPixel` rays per pixel, plus shadow rays at every hit), one
  image (RGBA32F, the camera's size: 16 bytes a pixel), the denoiser's passes (a temporal accumulation and a few filter iterations, full-screen
  passes, the camera's guide pass shared with the other denoised effects) and its history (four images and the transient filter buffers), the
  prepass with its normals (the camera draws one if nothing else asked for it), plus the acceleration structures. It is the most expensive effect:
  with 1 ray per pixel it costs about as much as the glossy reflections, and it grows with `raysPerPixel`.
- **What it replaces.** Only the term of the probes and the ambient, on opaque meshes the camera's prepass draws. **Unchanged:** the meshes with a baked
  lightmap or baked light probes (baked light keeps priority), the terrain and the impostor cards, meshes with a custom shader that is not the engine's
  own lit shader (a full-shader material) and any draw the prepass leaves out (a full shader that keeps out of it, a mesh drawn from compute buffers
  without a prepass program of its material: the image holds the surface behind them at their pixels), blended and transparent meshes, and the meshes the
  subsurface pass scatters (while it is on: its image is lit with the probes before the main pass): all of them keep the probes and the ambient.
- **The grids.** With a `RealtimeGI` in the scene a hit also receives the light of its grids (times their `bounce` and intensity): one traced
  bounce plus a cached tail. In this mode the grids are filled by the raster captures (the rays of `gi: "probes"` are not used at the same time).
- **Fallbacks.** On a device that cannot trace, with no prepass, or when the device refuses the kernel or its image, the probes and the ambient
  keep lighting and `giPixel.reason` says why. A refused kernel falls back at once for 120 frames, then the rays are tried again; a pass that does
  not run for two frames in a row does the same (counted in frames, never in time). If only the denoiser is refused the noisy image is used, where the device can filter a 32-bit float image; else the probes stay and `giPixel.active` is false.
- **Where it runs.** "Where it runs", below, has the table. docs/design/ARCHITECTURE_RT_GI.md, "Per pixel" (repository only, not in the binary), has the details.

## The path tracer

`render.pathTracer` is a **reference mode**: instead of the raster's lit colour, the main camera shows a progressive path trace of the same
scene, one random light path per pixel and frame, averaged over the frames while nothing changes. It is the picture to compare the raster
against ("is my lighting wrong, or only different from physics?"), and the way to get a clean image of a scene for a screenshot or a bug report.
It is **not a game mode**: one sample per pixel is noisy and a moving camera starts the image over every frame.

```
factoria call --no-graphics --project my_game render.path_tracer '{"enabled":true,"maxBounces":6}'
factoria call --project my_game render.pathtrace '{"samples":256,"path":"shots/reference.png"}'
```

It needs a device that traces rays (D3D12, Vulkan or Metal; `renderer.supports("raytracing")`), and asks for the scene's acceleration structures by
itself: `render.rayTracing.enabled` does not have to be on. Off (the default) it costs nothing.

```json
{ "render": { "pathTracer": { "enabled": true, "maxBounces": 4, "samplesPerFrame": 1, "maxSamples": 0,
                              "fireflyClamp": 0, "lights": true, "seed": 0 } } }
```

| key | values | default | meaning |
|---|---|---|---|
| `enabled` | `true`, `false` | `false` | The main camera shows the path traced colour. |
| `maxBounces` | 1 to 32 | `4` | The length of a path. 1 = direct light only (the sun and the lights, no bounce). More bounces add the light that bounces off walls, glass and mirrors; Russian roulette ends a dark path sooner. |
| `samplesPerFrame` | 1 to 64 | `1` | Paths per pixel each frame adds. More makes the picture converge in fewer frames at a slower frame rate. A frame adds at most 16.7 million paths of 4 bounces divided by the image's pixels (and by `maxBounces / 4` when `maxBounces` is above 4), so at the default a 1080p image adds at most 8 samples a frame and a 4K one 2, and at `maxBounces` 32 one and one (the rest comes over more frames, so the picture needs the same samples and more frames). |
| `maxSamples` | 0 to 16777216 | `0` | The accumulation stops (and the GPU rests) after this many samples per pixel; `0` = never. |
| `fireflyClamp` | 0 or more | `0` | Clamps the brightness of one path to this value: fewer white dots, a little energy lost. `0` = off. |
| `lights` | `true`, `false` | `true` | Direct light from the lights and emissive surfaces around each point ([RAY_TRACING_HITS.md](RAY_TRACING_HITS.md); with `flat`, up to 8 point and spot lights). The sun is always sampled. |
| `seed` | 0 to 1073741824 | `0` | Changes the noise pattern. The same seed gives the same picture on the same device. |

A number outside its range is **clamped**; a wrong name or type is an error with the JSON pointer and a "did you mean", and nothing changes.

**What it draws.** The same BRDF as the raster (Lambert plus GGX), the sun with a shadow ray, the lights and emissive surfaces around each point
(`surfaces` `full`; with `flat`, one of up to 8 point and spot lights per bounce), emission, the sky (and the ambient, when the sky has no
picture of its own), the fog, and **glass** that reflects and refracts (Fresnel,
Snell's law, the tint of `attenuationColor`, nested volumes, coloured shadows). The pixels where the rays hit nothing keep the raster's sky, and a surface the raster draws and the rays
do not trace (terrain, impostors, meshes over `maxInstances`) stays as the raster drew it. The post stack and the tonemap apply to the result as to
the raster's picture.

**Occlusion.** A frame the path tracer draws makes no screen-space and no ray traced ambient occlusion: the picture has its own.

**Progressive.** Every frame that nothing changes adds `samplesPerFrame` samples and the picture gets cleaner. It **starts over** when the camera
moves, the scene changes (an object moves, a light or material changes), a setting changes or the window is resized; `render.path_tracer` returns
`samples` so far, `resets` and `lastReset` (`start`, `image`, `camera`, `scene` or `settings`).

**`render.pathtrace`** renders the converged picture and writes it: `samples` (default 64), `scale` (the image size over the design size, 0.25 to 4),
`maxBounces`, `timeBudgetMs` (a safety net: stops early and returns `converged: false`) and `path`. It returns `{path, samples, converged, timeMs, device,
width, height, maxBounces}` and puts the settings and the render scale back as they were. On a device that cannot trace rays it fails with an error
that says to choose a backend that does, with `graphics.backend`. The same camera, scene, `seed` and `samples` give the same picture on a device. The
file is an **8-bit PNG, as the engine shows the picture (tonemapped)**; a `path` ending in `.exr` writes OpenEXR with the
light before exposure and tone mapping instead (linear colour space; [ASSETS_EXR.md](assets/ASSETS_EXR.md)), and the
result has `format`, `holds` and `peak`.

**When to use which.**

| | raster (the default) | the other ray traced effects | the path tracer |
|---|---|---|---|
| for | playing, every device | the same game with better shadows, reflections, occlusion, glass | judging the lighting, reference screenshots |
| frame cost | the lowest | one dispatch per effect | many rays per pixel, and many frames for a clean picture |
| indirect light | the ambient and the probes | the effects' own | traced: bounces off every surface |
| textures, normal maps | yes | yes (`surfaces` `full`) | yes (`surfaces` `full`) |
| custom materials | yes | `surface()` in reflections and per-pixel GI | **no** (their textures and factors) |

Limits of this version: the rays see the surfaces that `surfaces` says ("What a ray sees", above), **never a custom material's shader** in the path tracer, and with
`flat` no textures or normal maps, so a textured scene then looks flatter than the raster's; the sun's shadow is hard (no penumbra from
`shadowSoftness`); with `flat` an area light is a point light at its centre, only the 8 strongest point and spot lights are sampled and there is
no fog; the raster glass is drawn again over the path traced picture; `render.pathtrace` cannot run from inside a frame (a
script callback). On a wall seen almost edge on, the check that drops a path traced pixel behind a raster surface can keep the raster's pixel for a
thin line. The kernel is described in docs/design/ARCHITECTURE_RT_PATHTRACER.md (repository only, not in the binary).

## What it costs

Measured on one Mac, an **Apple M5 on Metal** (macOS, a Release build of version 0.39.0, with the denoiser of docs/design/ARCHITECTURE_DENOISE.md, "Cost", repository only, not in the binary), the project
`tools/cli/tests/fixtures/rt_cost` (repository only, not in the binary; a courtyard: a sun and three point lights that cast shadows, 54 entities, about 112000 triangles, 40 boxes,
spheres, cylinders and cones of every roughness, four glass spheres, a mirror, a `RealtimeGI` grid), drawn at **1920 x 1080** with vsync off. Each
row is one effect on top of the raster frame; `raysPerPixel` is 1 unless the row says more. The numbers are the **frame time**, the wall clock
per frame with the GPU kept busy (the median of three runs of 300 frames, the start-up taken out; the three runs of each row alternate with the other rows, and the Mac was shared with other builds, so each figure can be off by a millisecond or two): `factoria call perf.measure` (a headless engine with the GPU renderer, at the
project's `display` size) for 60 and for 360 frames, each run timed from outside (`time` on macOS and Linux, `Measure-Command` on Windows),
the difference over 300. Metal has no GPU timer in the engine, so the cost of one pass cannot be read; `perf.measure`'s own `cpuMs*`
is CPU time and does not see the GPU. The raster frame of this scene takes **15.8 ms** (about 6.5 ms of it CPU), so read each cost as "added to
a 16 ms frame", and as the order of magnitude, not a promise: another scene, size or GPU moves it.

| effect | rays per pixel | images (RGBA32F, the camera's size: 32 MiB at 1080p) | added frame time on M5 Metal | other GPUs |
|---|---|---|---|---|
| `shadows: "hard"` (the sun and 3 local lights) | 1 per light | 1, and 2 more when local lights are traced | **+0.9 ms** | not measured |
| `shadows: "soft"`, 1 ray | 1 per light | 2, denoiser history | +8.1 ms | not measured |
| `shadows: "soft"`, `raysPerPixel` 4 | 4 per light | the same | +13.7 ms | not measured |
| `ao`, 1 ray | 1 | 1, denoiser history | +3.5 ms | not measured |
| `ao`, 4 rays | 4 | the same | +5.4 ms | not measured |
| `reflections`, 1 ray | 1 (mirror), 1 (glossy), 3 more at a hit | 1, two denoised signals | +6.1 ms | not measured |
| `reflections`, 4 rays | 1 (mirror), 4 (glossy) | the same | +7.6 ms | not measured |
| `translucency` | 1, and a few per glass interface | 1, no denoiser | +3.8 ms | not measured |
| `gi: "probes"` (one grid of 189 probes, 64 rays, 16 probes a frame) | 64 per probe updated | the probe atlas, no per-pixel image | **-5.7 ms** (it replaces the raster captures, which cost more here) | not measured |
| `gi: "perPixel"`, 1 ray | 1 (+1 shadow ray at a hit) | 1, denoiser history | +8.8 ms | not measured |
| `gi: "perPixel"`, 2 rays | 2 | the same | +13.1 ms | not measured |
| every pixel effect together (soft shadows, `ao`, `reflections`, `translucency`, `gi: "perPixel"`, 1 ray) | | | +37 ms (three runs: +31, +37 and +43 ms; the sum of the rows is 30 ms: the costs add up) | not measured |
| the path tracer (`render.pathTracer`, `maxBounces` 4) | 1 path per sample | the accumulation image | **34 ms per sample** (a 64 sample picture takes 2 s; it replaces the raster frame while it is on) | not measured |

The rows above were measured with flat hits. From `surfaces` `flat` to `full` (same Mac and size, whole frame): hard shadows get cheaper where a
cutout was the only reason to draw the cascades beside the rays (16.3 to 8.4 ms with one fence); among 660 cutout cards, reflections go from
19.8 to 27.1 ms, the path tracer from 30.9 to 48.7 ms, and per-pixel GI gets cheaper (31.4 to 23.2 ms).

What the table says:

- **The rays are cheap, the denoiser is the larger part of most of the rest.** `shadows: "hard"` and `translucency` have no denoiser and cost 1 to 4
  ms. A denoised effect costs 3.5 to 9 ms at 1080p with one ray, and going from 1 to 4 rays adds 1.5 to 6 ms (soft shadows the most, reflections the least). A
  temporary GPU timestamp per pass (not in the engine; docs/design/ARCHITECTURE_DENOISE.md, "Cost"; repository only, not in the binary) puts the denoiser at about 6 of the 8 ms of the soft shadows, 2 of
  the 3.5 of the ambient occlusion and 5 of the 6 of the reflections; the per-pixel GI is the exception (its rays are about 6 of 9 ms, the
  denoiser under 3). The ambient occlusion and the per-pixel GI are denoised at half the resolution. Pick the rays a look needs, not the fewest. (There
  is no switch that turns the denoiser off.)
- The costs **add up**: each effect has its own kernel, image and denoiser. Soft shadows, ambient occlusion and reflections together add
  about 18 ms to the 16 ms frame (30 frames per second here).
- `gi: "probes"` costs no more than the raster probes it replaces and updates more of them a frame; `gi: "perPixel"` is the dearest of the
  indirect effects.
- Off, nothing: with `enabled` false there is no pass, no image, no structure. The raster frame is the first row of the measurement and what a device that cannot trace draws.
- `enabled` on with every effect off is not free: the scene's instance table has its record of 128 bytes (it was 96; a third more for every instance, translucency or not)
  and the engine reads each part's material once per part and frame (`resolve_part_transmission`) to fill the translucency fields the path tracer and
  the glass back faces also read. Both scale with the number of instances and are not in the table above.

To measure your own scene, copy the project (from the repository) or use your own, put `render.rayTracing` in its `factoria.json` and compare `perf.measure` runs of 60 and 360 frames
timed from outside, as above (`time factoria call --project <dir> perf.measure '{"frames":360}'`). The GPU numbers of D3D12 and Vulkan are **not
measured**: no kernel of theirs has run yet ("Where it runs", below).

## Where it runs

| backend | traces rays | what stands in the way |
|---|---|---|
| Direct3D 12 (Windows) | on a GPU with DXR tier 1.1 and shader model 6.5, or a WARP (the software device) that has them, as the Windows 11 development PC's does (an older Windows' WARP has no tier 1.1): acceleration structures and inline ray queries in compute shaders | an older GPU or driver: `render.supports` names the adapter, its DXR tier and its shader model |
| Vulkan (Windows, Linux, Android) | on a GPU with `VK_KHR_acceleration_structure`, `VK_KHR_ray_query`, `VK_KHR_deferred_host_operations` and `bufferDeviceAddress` | a GPU or driver without them: `render.supports` names what this GPU lacks (Mesa's lavapipe, the CPU driver, lists them from Mesa 24.1 according to its release notes, and the engine's CI tests on Mesa 25.2's; MoltenVK on a Mac has none) |
| Metal (macOS 13+, iOS 16+) | **yes**, on a GPU with Metal ray tracing (`MTLDevice.supportsRaytracing` is true) | an older GPU, an older OS, a virtual machine's GPU or the iOS simulator: `render.supports` names the GPU and the OS version and what Metal needs |
| Direct3D 11, OpenGL, OpenGL ES 3, WebGL2 | never | the API cannot trace rays; the answer says to use the d3d12 or vulkan backend (Windows, Linux, Android) or Metal on Apple |
| headless (`--no-graphics`) | no | there is no GPU |

Every effect has a fallback that does not need rays, so a game that turns ray tracing on still looks right on a GPU that cannot do it;
only the effects that need rays are missing.

**Effect by backend.** "Traced" is the kernel the engine ships for that backend; the second part says what has actually run it.

| effect | D3D12 (DXR 1.1) | Vulkan (ray query) | Metal | GL, GLES3, WebGL2, D3D11 (and any GPU that cannot trace) |
|---|---|---|---|---|
| `shadows` hard / soft, local lights | traced (DXIL) | traced (SPIR-V) | traced (MSL) | the cascaded and local shadow maps |
| `ao` | traced | traced | traced | screen-space occlusion (`PostProcess.ssao*`), if the camera has it |
| `reflections` | traced | traced | traced | screen-space reflections, the probes and the environment |
| `translucency` | traced | traced | traced | screen-space refraction |
| `gi` = `probes` | traced | traced | traced | the raster captures of the `RealtimeGI` grids |
| `gi` = `perPixel` | traced | traced | traced | the light probes and the ambient |
| path tracer (`render.pathTracer`, `render.pathtrace`) | traced | traced | traced | not available: `render.pathtrace` fails and says to choose a backend that traces |
| GPU lightmap bake (`lightmap.bake`) | traced | traced | traced | the CPU baker |

What has run, per backend (the rows above are the same for every effect):

| | the ray tracing layer (structures, refit, compaction, an `rt_probe` kernel against a CPU trace) | the effect kernels above | a real GPU |
|---|---|---|---|
| D3D12 | runs in CI on WARP (the Windows jobs) | **never run**: the DXIL is compiled with DXC and only its binding contract is tested (`RecordingDevice`) | **never** (not on an NVIDIA, AMD or Intel GPU) |
| Vulkan | runs in CI on lavapipe (Mesa 25.2, the Linux job) | **never run**: the same, with the SPIR-V | **never** |
| Metal | runs on an Apple GPU with ray tracing (tests skip on a GPU without it) | **run on an Apple M-series GPU**, each kernel against a CPU ray caster of the same rays (shadows, local shadows, AO, reflections, translucency, GI probes, GI per pixel, path tracer, bake) | yes, the numbers of "What it costs" |

A GitHub Actions macOS runner has a virtual GPU without ray tracing, so those tests skip there: only a Mac with an Apple M-series GPU runs the
Metal kernels. The first run of the D3D12 and Vulkan kernels will be on a machine that traces; until then, a report of a wrong picture from
them is expected to be a bug in a kernel that has never run, not in your project.

## Which objects are traced, and the instance cap

When rays are asked for (see above) on a device that traces, the renderer builds one bottom-level structure per **submesh** of every mesh
the main camera draws (once per mesh asset, shared by all its instances, compacted a frame or two later, freed when the mesh goes) and
rebuilds the top-level structure every frame with one instance per drawn submesh. Meshes you draw with `MeshRenderer`, instanced
batches and the instances of a `Foliage` are traced, one level of detail per instance (the level the main camera sees). **Skinned meshes**
(an `Animator`) are traced in the pose they are drawn in: a compute pass skins each one into its own structure, which is refitted every frame
and rebuilt every 60 frames or when a bone jumps (the scene skins at most 4096 instances and 4194304 vertices a frame, the nearest to the
main camera first; the log says once what was left out and how to fix it). **Morph targets** (a model with blend shapes, `MorphWeights`) are
traced in the shape they are drawn in the same way, while one of their weights is not 0: a face at rest uses the shared structure and costs nothing,
and the largest `maxActiveMorphTargets` weights count, as in the draw. Not traced:

- **terrain** (`Terrain` nodes);
- **impostors**: while a far tree is drawn as a card it is left out (it casts no ray-traced shadow and is not in a reflection);
- the level of a LOD cross-fade that is fading out, and meshes drawn from compute buffers (a material with GPU buffers);
- meshes that are still loading (the placeholder).

**The cap.** The structure holds at most `render.rayTracing.maxInstances` instances (and no more than the GPU allows, which the log
names when it is the lower). One mesh with three submeshes is three instances. When the scene has more, the **nearest to the main
camera** are kept and the log says once how many were left out and which setting to raise; the ones left out cast no ray-traced shadow
and are in no reflection. Raise `maxInstances` (up to 1048576) or draw fewer objects.

What a hit reads of each of them (textures, holes of cutouts, custom materials) is "What a ray sees", above. A GPU that cannot trace rays logs
one message with the reason and nothing is built.

## How the renderer will use it

The design (docs/design/ARCHITECTURE_RENDERING_RAYTRACING.md, repository only, not in the binary) is **inline ray query only**: a compute pass binds one top-level
acceleration structure (a **TLAS**: one instance of a bottom-level structure, a **BLAS**, per mesh in the scene, each with its transform)
and the compute shader of each effect casts its rays and shades the hit itself. There are no ray tracing pipelines, no shader binding
tables and no hit shaders, so one kernel runs unchanged on Direct3D 12, Vulkan and Metal.

The renderer builds one BLAS per submesh, rebuilds the TLAS every frame (capped by `maxInstances`, nearest first), and adds the
effects' compute passes to the frame graph only when `enabled` and an effect
are on. With the master switch off no acceleration structure exists and the frame graph has the same passes as before. Every effect
shares one scaffold (docs/design/ARCHITECTURE_RT_EFFECTS.md, repository only): the hard shadows are the first effect on it and the ambient occlusion the second. The GI probes have their own kernel and pass (docs/design/ARCHITECTURE_RT_GI.md, repository only).

## For engine developers

The calls the backends will implement (all optional: a device without `Features::accelerationStructure` refuses every one with a reason):

- `Device::blas_sizes`, `tlas_sizes`: the memory a structure and its builds need, before anything is made.
- `Device::make_accel_structure`, `destroy_accel_structure`, `accel_structure_state`.
- `CommandList::build_blas`, `build_tlas` (full builds and refits), `query_compacted_size`, `copy_accel_structure` (compaction and clone).
- `Bindings::accelStructures` binds a TLAS to a compute shader that declares it (`ShaderDesc::usesRayQuery`, `accelStructures`).
- The `RecordingDevice` made with `DeviceInit::recordingRayTracing` records every call and checks it (a TLAS over a destroyed BLAS, a
  scratch buffer that is too small, a refit of a structure built without `allowUpdate`, too many geometries, a BLAS bound where a ray
  query needs a TLAS), so the code that builds structures is tested without a GPU.

The full description, with the barrier rules, the sizes and the route Metal takes, is in docs/design/ARCHITECTURE_RENDERING_RAYTRACING.md (repository only, not in the binary).

## The lightmap bake on the GPU (M79-P5b)

`lightmap.bake` with `device: "gpu"` (or `"auto"`) uses the same ray queries to trace the texels of a lightmap: a compute kernel (`rt_bake`)
over an acceleration structure of the bake's own scene. It is a fast preview, tolerance-bound against the CPU baker, and it needs a GPU
that traces rays (`render.supports("raytracing")`); see [Baking](rendering/RENDERING_LIGHTMAPS.md) and
docs/design/ARCHITECTURE_BAKING.md, repository only, not in the binary, "The GPU bake". It does not depend on the renderer's `render.rayTracing` settings.
