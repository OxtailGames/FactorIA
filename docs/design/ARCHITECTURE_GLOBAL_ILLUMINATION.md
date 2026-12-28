# Rendering: global illumination, the screen-probe gather (M126.4)

One setting over the engine's kinds of bounced light, and the one of them that is new: a gather by probes placed on the screen. The
user side is docs/GLOBAL_ILLUMINATION.md.

| Code | What |
|---|---|
| `engine/render/src/gi_choice.h` | which technique a camera draws for `SceneSettings.globalIllumination` (pure, with the fallbacks) |
| `engine/render/src/renderer_draw.cpp` | `gi_choice`, `apply_gi_setting` (turns the screen-space GI on or off), `soft_plan` |
| `engine/render/src/soft_rays.{h,cpp}` | the probe buffers of each camera and the `soft-probes` graph pass |
| `engine/render/shaders/softrays.glsl` | the programs `place`, `trace`, `update`, `project`, `resolve` |

The gather is a consumer of the traced world of the software rays (ARCHITECTURE_SOFTWARE_RAYS.md): the same distance fields,
clipmaps and lit points, the same denoiser and the same apply pass. It replaces the one-ray gather, nothing else.

## A frame

`soft-update` (lit points, as before) then `soft-probes`, five compute passes over per-camera buffers:

| Pass | Threads | What |
|---|---|---|
| `softrays-place` | a tile (24 x 24 pixels at low, else 16 x 16) | the probe on the surface in the middle of the tile, a second one where the tile has another surface (medium, high); finds its probe of the frame before |
| `softrays-trace` | a ray (8, at high 16) | picks a texel of the probe's 8 x 8 octahedral map by cosine, solid angle and last frame's light; a short walk of the depth image, then `soft_march`; the hit's light is `soft_cached`, a miss is the sky |
| `softrays-update` | a probe | blends the rays into the map, over 8 to 12 frames; a probe with no history fills its untraced texels with the mean |
| `softrays-project` | 64 probes | the map as L2 spherical harmonics of irradiance |
| `softrays-resolve` | a pixel of each 2 x 2 block | the 8 probes round it, weighted by distance from its plane and by its normal; a contact term of 6 depth samples |

Then the diffuse denoiser (ARCHITECTURE_DENOISE.md) at half size and `softrays-apply`, as for the one-ray gather.

The depth walk only adds hits. It covers a tenth of the screen's height (0.1 to 2 m), for contact and for what stands in no field (a
skinned mesh); where it finds nothing, the march still starts at the probe, with the meshes' own fields deciding near it, so a wall
one voxel thick holds the light back. A longer walk that let the march start where it ended measured worse: eight samples step over
thin walls.

The probe stays at the same spot of its tile. Moving it every frame (to see more of the surfaces over time) mixed the histories of
different surfaces and measured worse (see "What was measured").

## Settling

The editor draws on demand. A camera's probes count 32 frames after the last change of its view, the world's instances or lights
(`software_rays_stats().unsettled`), then stop asking for frames.

## Reuse

Both kinds of rays need the light at a hit: it is `soft_cached`, the lit points of the traced world. Hardware rays for the probes are
not built: they would replace the two walks of `softrays-trace` and keep the rest.
