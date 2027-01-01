# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.84](changelog/0.84.md), [0.83](changelog/0.83.md), [0.82](changelog/0.82.md), [0.81](changelog/0.81.md), [0.80](changelog/0.80.md), [0.79](changelog/0.79.md), [0.78](changelog/0.78.md), [0.77](changelog/0.77.md), [0.76](changelog/0.76.md), [0.75](changelog/0.75.md), [0.74](changelog/0.74.md), [0.73](changelog/0.73.md), [0.72](changelog/0.72.md), [0.71](changelog/0.71.md), [0.70](changelog/0.70.md), [0.69](changelog/0.69.md), [0.68](changelog/0.68.md), [0.67](changelog/0.67.md), [0.66](changelog/0.66.md), [0.65](changelog/0.65.md), [0.64](changelog/0.64.md), [0.63](changelog/0.63.md), [0.62](changelog/0.62.md), [0.61](changelog/0.61.md), [0.60](changelog/0.60.md), [0.59](changelog/0.59.md), [0.58](changelog/0.58.md), [0.57](changelog/0.57.md), [0.56](changelog/0.56.md), [0.55](changelog/0.55.md), [0.54](changelog/0.54.md), [0.53](changelog/0.53.md), [0.52](changelog/0.52.md), [0.51](changelog/0.51.md), [0.50](changelog/0.50.md), [0.49](changelog/0.49.md), [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

## 0.85.0

Ray tracing sees the materials. Reflections, ray traced global illumination, translucency, ambient occlusion, shadows
and the path tracer now meet at every ray hit the surface you see on screen, with its textures, its cut-out holes, its
custom shader and the lights that reach it; glass works in layers and throws coloured shadows; and hundreds of lights
can cast shadows at once. It needs a GPU that traces rays (Metal, Direct3D 12 or Vulkan); with ray tracing off, no
picture and no cost changes.

- **The real surface where a ray hits**: textures, smooth and mapped normals (also on skinned and morphed meshes),
  roughness, metalness, emission, occlusion and the holes of alpha-tested materials, with the mip level following the
  ray. New setting `render.rayTracing.surfaces`: `full` (the default) or `flat`, one colour per part, for a slow GPU; it
  is in Settings, Graphics too. A GPU that cannot read textures from a ray keeps the flat colour and says so once
  (`render.supports`, `raytracingTextures`). Leaves and fences cast ray traced shadows themselves.
- **What a ray hits is lit like on screen**: point, spot (with cookie and IES profile) and area lights, the sky in the
  direction of the ray, height and distance fog and, in reflections and translucency, the light of the `RealtimeGI`
  probes. The path tracer also samples emissive surfaces directly (parts of up to 1024 triangles that no skeleton or
  morph target deforms). `render.rayTracing.lightRays` (1 to 4, default 1) sets the shadow rays of a hit. See
  `docs/RAY_TRACING_HITS.md`.
- **Custom materials in reflections and per-pixel GI**: the `surface()` of a custom material, written by hand or from a
  graph, runs where the rays hit. `render.rayTracing.maxCustomMaterials` (default 8, nearest first) bounds how many get
  a pass of their own, and an export ships their shaders when the game can turn ray tracing on
  (`export.rayTracingShaders`). The path tracer, refraction, shadows and Direct3D 12 keep the material's constants. On an
  Apple M5 at 1920x1080 it costs about 0.5 ms with a custom material no ray meets, and about 2.4 ms when half of a large
  mirror's rays meet one.
- **Glass in layers and coloured shadows**: refraction goes on through several panes and volumes
  (`render.rayTracing.glassLayers`, default 4), volumes nest by priority (`MeshRenderer.volumePriority`: ice in water in a
  glass) and the camera may be inside one. With ray traced shadows on, glass that transmits throws a coloured shadow (no
  caustics); `MeshRenderer.solidShadow` keeps it solid. Lights that are not traced keep solid shadows.
- **Shadows from hundreds of lights**: `render.rayTracing.localShadows` `"many"` (the default is still `"traced"`, three
  lights) shades every point, spot and area light that is not baked with one or two shadow rays per pixel, and draws no
  shadow map for them. It needs the Ultra preset or `custom`. At 1080p on an Apple M5 it costs about as much as `traced`
  from 50 lights up and much more with 10, and holds about 415 MiB. Its limits are in
  `docs/RAY_TRACING_MANY_LIGHTS.md`.
- **Smaller players**: a player carries only the ray tracing kernels its system can run (Metal, Direct3D 12 or Vulkan), not
  those of the other systems; the OpenGL players of Linux and Android carry none.
- `game.render_stats` counts the grid of lights in world space the rays use (`lightGridLights`, `lightGridCells`,
  `lightGridDropped` and the rest) and the custom materials the rays run (`rtCustomMaterials` and the rest).
- Fixed: on Apple GPUs the path tracer, ray traced reflections and per-pixel global illumination could give slightly
  different pictures from run to run (small groups of wrong pixels).
