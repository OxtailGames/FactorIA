# Shadows from hundreds of lights: `localShadows` "many"

With ray tracing and `shadows` on, the point, spot and area lights of a scene are shadowed in one of two ways,
`render.rayTracing.localShadows`:

- `traced` (the default): rays shadow the three most important lights of the camera and the others keep their shadow maps
  ([RAY_TRACING.md](RAY_TRACING.md), "Shadows").
- `many`: every point, spot and area light of the scene is lit by the rays' passes, and every one with `castShadows` is shadowed. Each pixel chooses a light among all of them
  and casts one ray towards it, so the number of rays does not grow with the number of lights.

```
factoria call --no-graphics --project my_game render.ray_tracing '{"enabled":true,"shadows":"hard","localShadows":"many"}'
```

It needs a device that traces rays and the Ultra graphics preset (or `custom`); the other presets keep `traced`. It is off by
default, and costs nothing while it is off.

## What happens each frame

1. Each pixel of the main camera takes 16 candidate lights from the world's light grid, which holds all the lights whatever their
   number, and keeps one of them (a *reservoir*), the brighter for that surface the likelier.
2. It adds what the same surface chose in the previous frame (found with the motion vectors, and dropped where the depth, the normal or
   the material differ) and what five pixels around it chose. So each pixel effectively tries far more than 16 lights.
3. One shadow ray goes to the chosen light; two with `raysPerPixel` 2 or more. Glass tints the ray as in the other traced shadows.
4. The diffuse and the specular light are denoised apart, with the surface's colour taken out so textures stay sharp. With DLSS Ray
   Reconstruction drawing the frame, it takes the noisy light and denoises the whole picture itself.
5. The lit pass adds the result to each mesh and terrain pixel in place of the loop over those lights.

A light that is switched off, or a shadow that moves, is followed within a few frames: the denoiser shortens its history where the
new samples disagree with it. A cut or a second camera does not mix histories. The same frames give the same pictures.

## The settings it reads

| setting | effect in `many` |
|---|---|
| `shadows` | `off`: the mode does nothing. `hard`: an area light casts a sharp shadow from its centre. `soft`: rays go to points of the area light, so its penumbra is real. |
| `raysPerPixel` | 1: one shadow ray a pixel. 2 or more: two. |
| `gi` | `off`: emissive meshes are lights too. `probes` or `perPixel`: their light comes from the global illumination instead. |
| `Light.castShadows` | `false`: the light is one of the candidates like the others, and no ray is cast to it. |

`render.ray_tracing` answers `localShadows`: `mode`, `active` (the last frame drew it), `reason` (why not, when the setting asks for
it), `lights` and `emitters` (what the pixels choose among), `raysPerPixel` and `denoiser` (`engine` or `rayReconstruction`).

## What keeps the raster's lights and shadow maps

These are lit by the loop over the lights, with shadow maps as in `traced` without its three traced lights:

- transparent meshes (blended or with `transmission`) and subsurface scattering;
- meshes with a custom or full-shader material, and with clear coat, sheen, anisotropy, hair, leaf shading or a changed specular or IOR;
- impostors, water and shells;
- the volumetric fog, for a light with `Light.volumetric` above 0;
- cameras other than the main one: a second view, a render texture and the two eyes of a headset.

No shadow map is drawn for the lights the rays do when nothing in the list needs it. A frame with a transparent or subsurface mesh, or
a mesh of the second line, draws the maps of all the lights, so its cost is the rays plus the maps.

## Limits

- **Point and spot lights cast sharp shadows.** `shadowSoftness` is not read in this mode. Use an area light for a soft shadow.
- **Casters the rays do not see** (terrain, impostors, meshes drawn from compute buffers, instances past `maxInstances`) cast no shadow
  from these lights.
- **Baked lights** are in the lightmaps and are not sampled. An emissive mesh that was also baked into lightmaps gives its light twice
  with `gi` `off`.
- The directional light keeps its own rays, as in `traced`.
- A light the pixels rarely choose is noisier than one that dominates, more so with hundreds of overlapping lights.
- A backend or device that cannot run the passes keeps the raster's lights and maps, says why once in the log, and `reason` says it.

## What it costs

Measured on an Apple M5 (Metal), 1920 x 1080, a floor and a box, whole frame, with the machine busy (compare the columns, not the
absolute numbers):

| lights | raster with shadow maps | `traced` | `many`, 1 ray | `many`, 2 rays |
|---|---|---|---|---|
| 10 | 20 ms | 20 ms | 49 ms | 49 ms |
| 100 | 33 ms | 38 ms | 67 ms | 60 ms |
| 500 | 61 ms | 64 ms | 77 ms | 77 ms |

The medians of three rounds; a second ray costs less than the measure varies by. The mode has a high fixed cost per pixel (the passes and two denoised signals) and grows slowly with the number of lights. Lower
`render.renderScale`, or use an upscaler, to lower it. It does not pay off for a scene with a few lights: what it gives there is a
shadow for each one.

Memory at 1080p: about 285 MiB for the reservoirs and their light, plus about 190 MiB of denoiser history (none of the latter with
DLSS Ray Reconstruction).

Design: docs/design/ARCHITECTURE_RT_MANY_LIGHTS.md (repository only, not in the binary).
