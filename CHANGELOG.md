# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.58](changelog/0.58.md), [0.57](changelog/0.57.md), [0.56](changelog/0.56.md), [0.55](changelog/0.55.md), [0.54](changelog/0.54.md), [0.53](changelog/0.53.md), [0.52](changelog/0.52.md), [0.51](changelog/0.51.md), [0.50](changelog/0.50.md), [0.49](changelog/0.49.md), [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

- Rich text effect tags: `[wave]`, `[shake]`, `[pulse]`, `[rainbow]` and `[fade]` (each closable, nestable, with optional numeric parameters) animate the glyphs of a `Text` with `markup: true` (docs/TEXT.md, "Character effects").

## 0.59.0

Instanced skinning (M115.1): animated models that share a mesh, material and LOD level draw in one call per part and pass, each in its own pose, tint and previous pose, in shadows, motion vectors and ray tracing, on every backend; joint palettes take 3 texels a joint, and `MeshRenderer.tint` varies a crowd without splitting its batch.

- Instanced skinning (M115.1): animated models that share a mesh file, LOD level and material draw in one call per part and pass, each in its own pose, tint and previous pose (motion vectors), in shadows and ray tracing, on every backend. The joint palettes are 3 texels a joint (a skin of 2 joints no longer takes the space of 128) and an entity that blends morph targets, has a lightmap or draws from a material's `buffers` still draws alone. A crowd of one model no longer costs a draw call per character (docs/animation/ANIMATION_3D.md, "Many characters of one model").
- `MeshRenderer.tint`: an RGB color multiplied into the base color per entity that does not split instanced batches (unlike `color`), also in the ray-traced albedo, lightmap bakes and HLOD merges.
