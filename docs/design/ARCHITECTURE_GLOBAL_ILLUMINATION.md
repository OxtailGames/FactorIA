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
clipmaps and lit points, and the same apply pass. It replaces the one-ray gather, nothing else.

## A frame

`soft-update` (lit points, as before) then `soft-probes`, five compute passes over per-camera buffers:

| Pass | Threads | What |
|---|---|---|
| `softrays-place` | a tile (24 x 24 pixels at low, else 16 x 16) | the probe on the surface in the middle of the tile, a second one where the tile has another surface (medium, high); finds its probe of the frame before |
| `softrays-trace` | a ray (8, at high 16) | picks a texel of the probe's 8 x 8 octahedral map by cosine, solid angle and last frame's light; a short walk of the depth image, then `soft_march`; the hit's light is `soft_cached`, a miss is the sky |
| `softrays-update` | a probe | blends the rays into the map, over 10 to 12 frames, taking the history of the probe of the frame before |
| `softrays-project` | 64 probes | the map as L2 spherical harmonics of irradiance; texels not traced yet and the half under the surface take the mean of the traced ones |
| `softrays-resolve` | the first pixel of each 2 x 2 block | the 8 probes round it, weighted by distance from its plane and by its normal; a contact term of 6 depth samples; a running mean of up to 32 frames with what the same surface showed on the frame before (`soft_past`, 16 B a block) |

Then `softrays-apply`, which spreads the blocks' values over the pixels by distance, plane and normal (`soft_spread`). The
denoiser (ARCHITECTURE_DENOISE.md) is not run on them and the gather asks for no velocity: the resolve finds a point on the frame
before with that frame's camera, and drops a history whose depth does not match. A moved object is therefore not followed.

For an upscaler that denoises, the resolve writes one value for every pixel with no mean, and the samples of the contact term turn
every frame.

The depth walk only adds hits. It covers a tenth of the screen's height (0.1 to 2 m), for contact and for what stands in no field (a
skinned mesh); where it finds nothing, the march still starts at the probe, with the meshes' own fields deciding near it, so a wall
one voxel thick holds the light back. A longer walk that let the march start where it ended measured worse: eight samples step over
thin walls.

The probe stays at the same spot of its tile. Moving it every frame (to see more of the surfaces over time) mixed the histories of
different surfaces and measured worse (see "What was measured").

## Baked light and reflections

The G-buffer's albedo has `a = 0.5` where the light of a surface is baked (`fill_fs`, `fa_gi_px.w`: a lightmap, light probes,
a `ProbeVolume`), and `apply` leaves those pixels alone; on the surfaces it does light, `fill_fs` drops the `RealtimeGI` grids
(`fa_gi[1] = 0`). The flag is per draw, so a `ProbeVolume` in view marks every mesh with `receiveGI`, wherever it is.

For roughness above 0.35 `apply` swaps the sky's reflection for the gathered light: it subtracts what the lit shader added
(`soft_glossy_sky`: the sky's gradient in the colours the lit shader has, linear and dusk included, or for a skybox or HDRI the
prefiltered sky at that roughness, `soft_sky_reflected`) and adds the signal, both by the same environment BRDF. A scene with a `ReflectionProbe` skips it (`trace.y`), since what the lit shader added there is the probe's.

## What was measured

The scene and the error of GLOBAL_ILLUMINATION.md, "What it costs". Of the gather at preset medium (5 ms when these were measured), found by leaving passes
out one at a time: the prepass and G-buffer about 1.2, the resolve 1.2, the apply pass 0.9, the lit points 0.8, the rays 0.55; placing,
blending and projecting the probes are too small to see, so skipping them for a probe that is still valid would save nothing. Numbers
are wall-clock frame times of synchronous frames, not GPU counters.

| Choice | Error: mean, pixels off | Decision |
|---|---|---|
| a probe that moves every frame / stays in the middle of its tile | 2.48, 7.8 % / 1.83, 4.0 % | stays |
| the march starts where the depth walk ended / at the probe | 1.83, 4.0 % / 1.80, 2.5 % | at the probe |
| no depth walk at all / the short walk that only adds hits | 1.74, 2.3 % / 1.72, 2.3 % | short walk |
| 16 / 8 rays a probe | 1.79, 2.5 % / 1.89, 2.6 %, 2.3 ms less | 8, at high 16 |
| 32 rays a probe | 1.78 against 1.83 for 16 | not used |
| a probe for each 16 x 16 / 24 x 24 pixels (8 rays) | 1.89, 2.6 % / 2.03, 3.3 %, 1.5 ms less | 24 at low |
| second probe at edges, without / with | 1.96, 2.8 % / 1.89, 2.6 %, 0.5 ms more | with, not at low |
| importance from last frame, without / with | 1.77 / 1.83 (no gain in this scene) | kept |
| the denoiser of M79 / the resolve's own mean, still | 2.09, 3.6 % / 2.04, 4.3 %, 2.4 ms less | own mean |
| the same while the camera turns and a figure walks | 3.17, 9.8 % / 3.06, 10.0 % | own mean |
| no average over frames at all, in that motion | 4.05, 15.3 % | the mean stays |

The motion rows compare each of 9 consecutive frames with a converged picture of that frame; the change from a frame to the next
that the converged pictures do not have was 2.43 with the denoiser and 2.46 with the mean. After a lamp is switched off the mean
follows as the denoiser did (32 frames later 94 and 91 of the 147 levels were left). A shorter history where this frame's value is
far from it followed faster (71) and raised the error in motion (3.26, 10.9 %), so there is none.

## Settling

Under `"gather"` a lit point takes at least 0.8 of each new value while its bounces travel (`ground.w`; software rays keep 0.5):
with half, a closed room kept a visible trace of a lamp put out after its 48 updates.

A probe's direction remembers 10 or 12 frames and a block of the resolve 32, which is too long after what lights the world
changed, and a short memory is grainy, so there are three levels (`ProbeSet`, `softrays-trace` `probe.w`, `output_.z`):

| Change | Caps: probe, block | Told by |
|---|---|---|
| big: a light or glowing mesh that matters near the camera on or off or more than three times brighter or darker, the sun turned, the sky jumped | 2, 4 | `ClipWorld::big_change`, `skyBig_` |
| a mesh or light came, went or moved | 6, 10 | `ClipWorld::moved` |
| colours and intensities vary (lights, surfaces, sky) | 10, 24 | `lights_changed`, `surfaces_changed`, the sky's key |

Each level holds for 32 frames after the lit points rest (240 at most, where something keeps some unsettled). The stored counts
grow again by themselves. A new history starts as after a big change. The blocks of the frame before are not read where there is
no history, or where that frame wrote none (Ray Reconstruction): `output_.y`. A value that is not a number is never taken into
the average.

The lit points do the same for their own average. A page lit again because of a big change starts over (`set_follow`,
`Page::follow`); one that keeps being lit again for small changes, after it had filled in, goes back to an age of 8 and takes at
least a quarter of each new value, so that a flickering lamp leaves no grain. A small emissive mesh that is also a light of the
grid carries that light's index in its instance, and a bounce ray leaves out its emission only where the page lists that light and
the direct term added it.

The editor draws on demand. A camera's probes count 32 frames after the last change of its view, the world's instances or lights,
the ambient light or the sky, the end of the short memory included, in `software_rays_stats().unsettled`, then stop asking for
frames.

## Reuse

Both kinds of rays need the light at a hit: it is `soft_cached`, the lit points of the traced world. Hardware rays for the probes are
not built: they would replace the two walks of `softrays-trace` and keep the rest.
