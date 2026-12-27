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
   the material differ) and what three pixels around it chose. So each pixel effectively tries far more than 16 lights.
3. One shadow ray goes to the chosen light; two with `raysPerPixel` 2 or more. Glass tints the ray as in the other traced shadows.
4. The diffuse and the specular light are denoised apart, with the surface's colour taken out so textures stay sharp; the diffuse
   light, which changes slowly over a surface, at half the size. With DLSS Ray Reconstruction drawing the frame, it takes the noisy
   light and denoises the whole picture itself.
5. The lit pass adds the result to each mesh and terrain pixel in place of the loop over those lights.

A light that is switched off, or a shadow that moves, is followed within a few frames: the denoiser shortens its history where the
new samples disagree with it. It is not instant: in the engine's test scene, 8 frames after a light goes off about a tenth of what it
gave is still there (a fifth with 100 lights), and after 32 frames a few percent at most. Adding or removing lights keeps what the
pixels chose among the others. A step of the render scale (dynamic resolution) keeps the choices too, but the denoiser's history
starts again. A cut or a second camera does not mix histories. The same frames give the same pictures.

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
- meshes whose `lightChannels` is not 1 (channel 0 alone);
- lights with a `Light.function`, lights off channel 0 (`Light.lightChannels`) and `Baked` ones, on every mesh;
- the volumetric fog, for a light with `Light.volumetric` above 0;
- cameras other than the main one: a second view, a render texture and the two eyes of a headset.

No shadow map is drawn for the lights the rays do when nothing in the list needs it. A frame with a transparent or subsurface mesh, or
a mesh of the second line, draws the maps of all the lights, so its cost is the rays plus the maps.

## Limits

- **Point and spot lights cast sharp shadows.** `shadowSoftness` is not read in this mode. Use an area light for a soft shadow.
- **Casters the rays do not see** (terrain, impostors, meshes drawn from compute buffers, instances past `maxInstances`) cast no shadow
  from these lights.
- **The normal map of a decal does not bend these lights.** The passes read the normals of the surface without decals. The decal's
  colour does apply.
- **Baked lights** are in the lightmaps and are not sampled. An emissive mesh that was also baked into lightmaps gives its light twice
  with `gi` `off`.
- The directional light keeps its own rays, as in `traced`.
- With `shadowMethod: "virtual"` the lamps' shadow pages are drawn as if the rays did not shadow them: the picture is right, the
  work of the pages is not saved.
- A light the pixels rarely choose is noisier than one that dominates, more so with hundreds of overlapping lights.
- A backend or device that cannot run the passes keeps the raster's lights and maps, says why once in the log, and `reason` says it.

## What it costs

Measured on an Apple M5 (Metal), 1920 x 1080, a floor and a box, GPU time of the whole frame, with the machine busy (compare the
columns, not the absolute numbers; they vary by a few ms):

| lights | no shadows | raster with shadow maps | `traced` | `many`, 1 ray | `many`, 2 rays |
|---|---|---|---|---|---|
| 10 | 6 ms | 21 ms | 19 ms | 36 ms | 35 ms |
| 100 | 26 ms | 34 ms | 36 ms | 36 ms | 37 ms |
| 500 | 48 ms | 56 ms | 60 ms | 35 ms | 36 ms |

The means of two rounds. The mode has a high fixed cost per pixel (its passes and two denoised signals) that hardly grows with the
number of lights. From about 50 lights it costs no more than `traced` (37 against 38 ms at 50, measured apart), and with 100 it adds
about 10 ms to the frame without shadows. With few lights it does not pay off: what it gives there is a shadow for each one. While no
local light is baked, the lit pass no longer walks those lights one by one, which is why with 500 lights `many` costs less than the
same frame without shadows. Lower `render.renderScale`, or use an upscaler, to lower the cost.

Memory at 1080p: about 255 MiB for the reservoirs and their light, plus about 160 MiB of denoiser history (none of the latter with
DLSS Ray Reconstruction).

Design: docs/design/ARCHITECTURE_RT_MANY_LIGHTS.md (repository only, not in the binary).
