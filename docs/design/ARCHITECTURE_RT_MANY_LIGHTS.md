# Rendering, shadows from hundreds of lights (M125)

`render.rayTracing.localShadows: "many"` (user page: [RAY_TRACING_MANY_LIGHTS.md](../RAY_TRACING_MANY_LIGHTS.md)). Every point, spot
and area light that is not baked, and the emissive meshes while `gi` is `off`, are lit per pixel from one or two shadow rays. The
lights come from the world light grid, so the cost per pixel does not grow with their number. Code: `rt_many_passes`,
`rt_many_takes`, `rt_many_skip_maps` (`engine/render/src/renderer_draw.cpp`), `shaders/rt/rt_many*.{metal,msli,hlsl,hlsli}`,
`fa_rt_many` (`shaders/mesh_common.glsl`).

## When it runs

The main camera's job, with ray tracing on, `shadows` not `off`, `localShadows` `many`, a light grid with lights and a kernel the
device accepts. The graphics presets under ultra turn it back to `traced` (`graphics_preset.cpp`). When a pass or the denoiser is
refused the frame falls back to the traced or raster shadows, one warning is logged and `render.ray_tracing` gives the reason. With
the mode off nothing exists: no pass, image, history or kernel.

## The passes

All run on the camera's size W x H after the prepass, the G-buffer, the velocity and `rt-accel`; `RtManyParams` (96 bytes) is their
own constant block beside `RtEffectParams`.

1. `rt-many-gather` (`rt_many_gather`). Per pixel, 16 candidates from the grid cells of the point (`rt_light_grid_pick_found`),
   each with a 16-bit seed that names a point of the light. Resampled importance sampling keeps one: the target is the luminance of
   what the candidate gives the surface without shadow. Then the previous frame's reservoir of the same surface joins it: the
   position is reprojected (velocity, else the previous view-projection), and of the four texels around it the one with the largest
   bilinear share among those that pass the checks is taken: depth within 5% + 2 cm, normals within 25 degrees, roughness within 0.15,
   metalness and albedo luminance within 0.25. The reservoir names its light by its index in the grid's list. When lights come or
   go, `LightGridScene` appends to the grid's entries a table from the old indices to the new ones (`remap_offset`, `serial`;
   `RtEffectParams::user1.xy` tells the kernel which to use). A light that is gone weighs nothing but still counts its candidates.
   A history more than one upload old cannot be read and is dropped. The history may be of another size than the frame
   (`user1.zw`), so a step of the render scale keeps it. Its count `M` is capped at 128, which bounds how long an old choice
   lasts.
2. `rt-many-shade` (`rt_many_shade`, `rt_many_shade_full` where hits read textures for the glass). Three neighbours within
   `max(8, 30 H / 1080)` pixels, on the same plane and facing the same way, join the pixel's reservoir. The joined weight is divided
   by the count of only the pixels that could have kept the chosen sample (`1/Z`, from the positions and normals kept while the
   neighbours were read), which keeps the estimate unbiased at edges. One
   shadow ray goes to it through `rt_ray_visibility`, so cut-outs and glass count as in the other traced shadows. With
   `raysPerPixel` 2 a second ray goes to the pixel's own reservoir and the two are averaged.
3. Two denoiser signals (`Diffuse` id 8 at half size, `Specular` id 9, `antiLag` 1;
   [ARCHITECTURE_DENOISE.md](ARCHITECTURE_DENOISE.md)). With
   DLSS Ray Reconstruction drawing the frame they are not run and the raw images go on.
4. `rt-many-pack` (`rt_many_pack`) writes the image the lit pass reads in place of the traced shadows' one.

Nothing of the spatial step is fed back: the history is the gather's output, so neighbours' correlation does not build up over
frames.

## Images

| image | size, format | contents |
|---|---|---|
| `many-res-a` / `many-res-b` | 2W x H, RGBA32F | left: light index + 1, seed + 65536 M, weight W, 0. Right: depth, packed normal, packed roughness, metalness and albedo. One is written per frame, the other is the history. |
| `many-shade` (two) | W x H, RGBA16F | diffuse light with a white surface; specular light divided by max(f0, 0.04), hit distance. |
| `many-pack` | 3W x H, RGBA32F | [0, W): the sun's visibility and depth, as the traced shadows write it. [W, 2W): the glass tint in r, specular in gba. [2W, 3W): diffuse. |

A camera's history is valid only when it was written in the previous post frame, by the same job, in the same scene generation
and at the same world origin. Anything else (a cut, another camera, an origin shift) starts again. The denoiser applies its own
rules to its history, and drops it on any change of size.

## The lit pass

`fa_gi_px.y` is 1 on the draws `rt_many_takes` accepts that the prepass drew. Their light loop leaves out the lights that are not
baked and `fa_rt_many` adds `diffuse_color * D + spec_color * S` from the texel of the fragment, or of the neighbour with the nearest
depth when its own shows another surface (out to three texels when none of the nine around shows one). `fa_gi_px.y` is 2 when also
no local light of the view is baked: the loop then ends at the directional lights and does not walk the cluster (not in materials
with their own light function, nor with subsurface scattering).

The decals are applied by the lit pass only: the prepass programs bind neither the light data nor the decal atlas, so the passes
see the normals without the decals' normal maps.

On Metal `fa_rt_many` is a real call (`metal_out_of_line`, `shader_cache.h`): inline, Apple's GPU compiler stops while it emits any
cut-out program of the mesh (`METAL_CREATE_RPS_FAILED`), whatever the number of texels it reads. A change that renames it must keep
the name there; `fa_test_render -tc='alpha clip*,billboard:*,mirrored*'` shows the failure.

`rt_many_takes` accepts the standard shading of a surface the prepass and G-buffer hold, terrain included. It refuses impostors,
water, shells, materials with their own shader, subsurface scattering and the material layers (clear coat, sheen, anisotropy, hair,
leaf light, a changed specular term). Those draws keep the raster loop and the maps.

`rt_many_skip_maps` leaves out the maps of the local lights when every visible mesh that receives shadows is accepted and the list
has no blended, transmissive or subsurface draw. A light with `volumetric` above 0 keeps its map while the fog is drawn. Terrain
does not hold the maps back: it reads the reservoirs. It is not in the acceleration structure, so it casts no shadow from these
lights.

## Cost

Three compute passes, one or two rays per pixel and two denoised signals. Images at 1080p: two 3840 x 1080 reservoirs (127 MiB), two
shade images (32 MiB), the pack image (95 MiB); the denoiser's history, its guide (32 MiB), the half size diffuse signal (32 MiB)
and the full size specular one (95 MiB) ([ARCHITECTURE_DENOISE.md](ARCHITECTURE_DENOISE.md), "Memory"), 411 MiB in all. Times: the
user page.

## Tests

`engine/render/tests/rt_many_picture_tests.cpp` (pictures: the mean over frames against the path tracer with 1, 10 and 500 lights,
area, emissive and glass; a light switched off; lights that come and go; a step of the render scale; no trail; no boiling over 32
frames; determinism, cuts and two cameras; LOD fades; terrain), `rt_local_shadow_tests.cpp` ("rt many": the passes and the maps),
`rt_rr_signals_tests.cpp` (raw light to Ray Reconstruction), `rt_kernels_tests.cpp` and `rt_shaders_tests.cpp` (the kernel table,
bindings and layouts), `light_grid_tests.cpp` (the table of moved indices).
