# What a ray hit sees

A ray traced effect shades the point its ray reaches by itself: reflections, translucency, both kinds of global illumination and the
path tracer (the shadows and the ambient occlusion only ask whether something is there). This page says what that point looks like and
what lights it. The effects and their settings are in [RAY_TRACING.md](RAY_TRACING.md).

Two settings decide it: `rayTracing.surfaces` (`full`, the default, or `flat`) and `rayTracing.lightRays` (1 to 4, default 1). `full`
needs a GPU with `raytracingTextures` (`render.supports`); without it, and for geometry that did not fit (the log says it once), a hit
is shaded as with `flat`.

## The surface at a hit

With `surfaces` `full` a ray that hits a mesh reads that point of it: the position, the smooth normal and the normal map, and the base
colour, roughness, metallic, emission and occlusion, factors times textures as the mesh draw combines them (the `MeshRenderer`'s
overrides before the model's own). Skinned and morphed meshes turn their normals and tangents with their positions. A **cutout** (alpha
clip) is tested against its alpha texture, so shadows, occlusion, reflections and the bounces of light have its holes; one ray tests at
most 64 cutout triangles and takes the next one as solid. The texture's mip level follows the width of the ray (wider after a rough
bounce), so a far textured floor seen in a mirror does not shimmer; there is no anisotropic filter, so a surface seen at a grazing angle
in a reflection is softer than in the picture. A custom material (`material`) is **not evaluated** by the alpha test, the shadows or the path tracer: they see the textures and
factors of the `MeshRenderer` and the model, and treat it as opaque unless its `alphaMode` is "clip" (tested against 0.5). Where
reflections and per-pixel GI hit it, its `surface()` does run ([SHADERS.md](SHADERS.md), "`surface()` at a ray hit").

With `surfaces` `flat` a hit has the flat colour, roughness and metallic of its material and the faceted normal of its triangle, and the
rays do not alpha test: they **pass through** a cutout (its sun shadow is the shadow map's), except the ambient occlusion's, for which it
is **solid**.

## The light at a hit

| at a hit | `full` | `flat` |
|---|---|---|
| the sun | Lambert and GGX, one shadow ray, its cookie | the same, no cookie |
| other directional lights, point, spot and area lights | all that reach the point, from the world light grid: falloff, cone, cookie, IES profile, area lights as surfaces; shadow rays as `lightRays` says | none (the path tracer: the 8 strongest point and spot lights, no other) |
| the surface's own emission | yes | yes |
| light from emissive surfaces on other surfaces | the path tracer samples them; GI rays that hit them carry it on | rays that hit them (GI, path tracer) |
| indirect light in reflections and translucency | the `RealtimeGI` probes where they cover the point, else the sky's light on that normal, else the ambient colour | the ambient colour |
| indirect light in the GI effects | the sky's light or the ambient colour, plus their grids | the ambient colour, plus their grids |
| the sky, reflected at the hit or where a ray leaves the scene | the sky's picture, as the raster's reflections capture it (physical sky, HDRI, sky material: same rotation and intensity), blurrier for a rough ray | the plain gradient |
| fog | the camera's distance and height fog, along the ray too (below) | none along the ray |

The path tracer has no such indirect term: it traces the bounces. With baked light, custom shaders and a few other things a hit still differs from the screen ("Limits of a hit", below).

## Lights and shadow rays

The lights of a hit come from a grid in world space, not from the camera's clusters, so a light behind the camera or out of view lights
what a mirror shows. When the lights that can reach a point are no more than `lightRays`, each gets its shadow ray and the result has no
noise (an area light still does: its ray goes to a random point of it). With more, each of the `lightRays` rays takes one light, picked
at random by what it would give there, and its result is scaled so that the average over frames is the sum of all of them: more
`lightRays` means less noise and more rays. In the denoised effects the noise averages out; a **sharp mirror is not denoised** and can
shimmer where many lights overlap. A light with `castShadows` off is not shadowed. At most 8 directional lights are taken.

A light's cookie and IES profile are read at a hit as the raster reads them, also for a light the camera does not see. When a scene
has more of them than the light atlas holds, those of lights on screen come first.

## Sky and fog

A ray that leaves the scene sees the sky's picture with `full`: the same rotation and intensity as the raster, the lightning flash
included, read blurrier the rougher the ray. A reflection ray that leaves the scene adds nothing: the pixel keeps the raster's own
reflection of the sky.

The fog is the camera stack's, else the scene's, the same distance (linear or exponential) and height fog as the raster's, with its
colour. In a reflection it lies between the mirror and what it shows; through glass, behind the first surface; in the path tracer, on
every segment after the camera's (that one is the raster's). A ray that leaves the scene is not fogged, and the GI effects have no fog
along their rays. It is one colour: there are no light shafts in the fog of a ray.

## In the path tracer

With `surfaces` `full` the path tracer takes at every vertex of a path the sun, the lights of the grid as above, and one point of one
**emissive surface** of the grid, with a ray towards it. A bounce can find the same emissive surface by itself; the two are weighted
against each other (multiple importance sampling), so nothing counts twice. An emissive surface the grid does not hold (see "Limits of
a hit") is found by bouncing alone: the same light, with more noise. With a sky picture a path that leaves the scene sees only it, and the
ambient colour is not added. `render.pathTracer.lights` `false` turns off the grid's lights and the sampling of emitters; a path still
finds an emissive surface by hitting it.

## Limits of a hit

- **Baked lightmaps and baked light probes are not read.** Where a scene is lit by them and has no `RealtimeGI` probes, a surface seen
  in a mirror has the ambient or the sky for indirect light and looks different (usually darker) than on screen.
- **A custom material's `surface()` runs only for reflections and per-pixel GI** (up to `maxCustomMaterials` of them; on Direct3D 12 for none, they show their constants); its `vertex()` and
  `light()` never do. Decals, particles, terrain and impostor cards are not traced ("Which objects are traced"
  in [RAY_TRACING.md](RAY_TRACING.md)).
- **Emissive surfaces** light other surfaces only in the path tracer and through global illumination: a reflection's hit does not sample
  them, it gets their light from the `RealtimeGI` probes if the scene has some. The probes catch a small bright surface poorly.
- **The emitters the path tracer aims at** are the grid's: at most 1024 emissive parts and 65,536 of their triangles, the nearest to
  the camera, each of at most 1024 triangles and not deformed by a skeleton or morph targets. The grid chooses among them by their
  average colour and gives each a reach by its brightness and size. Every other emissive surface, one whose colours those limits would
  split (a voxel chunk) and a point past the reach of one are lit when a path finds them by bouncing.
- The sun's shadow at a hit is hard, and contact shadows and light shafts do not exist there.
- An area light is integrated by random points of its surface; the raster uses an approximation, so the two are close, not equal.

Design: docs/design/ARCHITECTURE_RT_SURFACE.md and docs/design/ARCHITECTURE_LIGHT_GRID.md (repository only, not in the binary).
