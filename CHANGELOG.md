# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.85](changelog/0.85.md), [0.84](changelog/0.84.md), [0.83](changelog/0.83.md), [0.82](changelog/0.82.md), [0.81](changelog/0.81.md), [0.80](changelog/0.80.md), [0.79](changelog/0.79.md), [0.78](changelog/0.78.md), [0.77](changelog/0.77.md), [0.76](changelog/0.76.md), [0.75](changelog/0.75.md), [0.74](changelog/0.74.md), [0.73](changelog/0.73.md), [0.72](changelog/0.72.md), [0.71](changelog/0.71.md), [0.70](changelog/0.70.md), [0.69](changelog/0.69.md), [0.68](changelog/0.68.md), [0.67](changelog/0.67.md), [0.66](changelog/0.66.md), [0.65](changelog/0.65.md), [0.64](changelog/0.64.md), [0.63](changelog/0.63.md), [0.62](changelog/0.62.md), [0.61](changelog/0.61.md), [0.60](changelog/0.60.md), [0.59](changelog/0.59.md), [0.58](changelog/0.58.md), [0.57](changelog/0.57.md), [0.56](changelog/0.56.md), [0.55](changelog/0.55.md), [0.54](changelog/0.54.md), [0.53](changelog/0.53.md), [0.52](changelog/0.52.md), [0.51](changelog/0.51.md), [0.50](changelog/0.50.md), [0.49](changelog/0.49.md), [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

## 0.86.0

Light, shadows and geometry for big, dense scenes. Bounced light works without ray tracing hardware, probes place
themselves, shadows are as sharp far away as near, textures and models load by the detail the picture needs, and the
GPU decides what is drawn. Almost all of it is off by default and costs nothing then; what changes an existing scene is
listed at the end.

- **Global illumination in one setting**: `SceneSettings.globalIllumination` is `none` (the default), `probes`, `screen`
  or `gather`. `screen` takes one bounce from what the camera shows, on every backend. `gather` puts probes over the
  screen that trace rays through the scene's distance fields, so emissive meshes and what is off screen light the
  picture too; it needs compute shaders, and a machine that cannot draws `screen`, then `probes`
  ([Global illumination](docs/GLOBAL_ILLUMINATION.md)). `SceneSettings.softwareRays` traces the bounced light on any GPU
  with compute shaders, following moving lights, broken walls and streamed worlds without a bake.
- **Probe volumes**: `ProbeVolume` places its light probes by itself, dense next to the geometry and sparse in the air.
  `lightmap.bake` bakes them, with one set per hour of the day if you give `hours`; `mode: "realtime"` captures them while
  the game runs. They light every pixel, moving objects and fog included, and thin walls do not leak. `probes.preview`
  shows the placement without baking, and `project.validate` warns about indirect light set up to do nothing
  ([Probe volumes](docs/rendering/RENDERING_PROBE_VOLUMES.md)).
- **Virtual shadow maps**: `SceneSettings.shadowMethod: "virtual"` keeps the shadows of the sun and of up to 256 lamps in
  pages, about a shadow texel per pixel near and far, and draws only the pages in view that changed
  ([Virtual shadow maps](docs/rendering/RENDERING_VIRTUAL_SHADOWS.md)).
- **Coloured and soft shadows without ray tracing**: glass throws a shadow of its colour
  (`MeshRenderer.translucentShadow`, `solidShadow`), leaves and hair a soft one (`cutoutShadow`), and particles darken what
  is under them (`ParticleEmitter.castShadow`) ([Tinted shadows](docs/rendering/RENDERING_TINTED_SHADOWS.md)).
- **Light functions and light channels**: `Light.function` draws a light's picture with a node graph or a shader
  (caustics, a projector, clouds, a flickering lamp), and `lightChannels` chooses which lights reach which meshes. The
  volumetric fog shows cookies and light functions ([Light functions](docs/rendering/RENDERING_LIGHT_FUNCTIONS.md)).
- **Texture streaming and virtual textures**: with `render.textureStreaming` textures load the mip levels the picture needs
  within a budget of megabytes ([Texture streaming](docs/assets/ASSETS_STREAMING.md)); pictures of up to 16384 x 16384
  pixels and sets of tiles (`name.1001.png`) are drawn page by page (import setting `virtual`). `Terrain.groundTexture`
  composes layers, roads and decals once into such pages, and `MeshRenderer.groundBlend` fades a rock into the ground
  ([Ground texture](docs/rendering/RENDERING_GROUND.md)).
- **The GPU decides what is drawn**: `render.gpuDriven` culls, picks levels of detail and draws static, swaying, skinned and
  morphed meshes and `Foliage` with indirect draws, beside lightmaps, probes, virtual shadows and ray tracing. On an Apple
  M5 with 5,000 animated characters the render thread takes less than half the time. `game.render_stats` says how many
  meshes stay on the CPU and why.
- **Mesh clusters**: with `render.meshClusters` too, a dense model is cut at import into small clusters, and each view draws
  only the detail that shows on screen, without cracks. They stream within `render.meshClusterBudget`, and
  `render.clusterVisibility` shades each pixel once (1.4 to 1.7 times faster frames in our cluster scenes on an Apple M5).
  Rays and colliders can use a coarser cut (`render.meshClusterRayDetail`, `Collider3D.meshError`)
  ([Mesh clusters](docs/assets/ASSETS_MESH_CLUSTERS.md)).
- **Displacement maps build real geometry**: `MeshRenderer.displacementMap` moves the surface of a static mesh, so its
  silhouette, shadows, reflections and, with `Collider3D.displaced`, its collisions follow the relief
  ([Displacement maps](docs/assets/ASSETS_DISPLACEMENT.md)). `Terrain.displacement` does it for the ground near the
  camera, `Terrain.heightBlend` blends layers by their heights and `Water.nearDetail` gives the ocean finer waves up
  close ([Relief by distance](docs/BIG_WORLDS_RELIEF.md)).
- **New views and numbers**: `render.debug_view` adds `probeVolumes`, `softwareFields`, `softwareClipmap`,
  `softwareCache`, `shadowPages`, `virtualPages`, `clusters`, `clusterLevels`, `clusterTiles` and `clusterStreaming`;
  `render.supports` says for each feature whether this GPU has it, and why not.

**Changes to existing scenes**

- Glass and other meshes with `transmission` throw coloured shadows; they were solid. `MeshRenderer.solidShadow` keeps
  the old look.
- Leaf cards cut with `alphaMode: "clip"` sway with their trunk; they stood still.
- Opaque meshes are drawn near to far. Where two materials lie at exactly the same depth, the nearer batch wins now.
- `lightmap.bake` with nothing to bake is an error and writes nothing; a changed mesh file or `castShadows` marks the
  bake as stale.

**Fixed**

- `entity.teleport()` leaves no motion blur streak between the two places.
- A frame that needs more uniform memory than the graphics backend holds no longer stops the game: some captures wait
  for later frames, and what does not fit is left out and logged.
- `world.bake_hlod` keeps each UV on its own vertex when only some of the merged meshes have UVs.
- Ray tracing on a Mac no longer risks waiting for ever when a scene is rebuilt while a frame is being recorded.
- A scene whose meshes differ only in the probe light they read is prepared much faster each frame.
