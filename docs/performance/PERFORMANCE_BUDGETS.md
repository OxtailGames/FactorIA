# Asset budgets and the optimisation report

[Performance budgets](../PERFORMANCE.md) > Asset budgets and the optimisation report

`perf.measure` and `perf.check` measure a run. This page is about the other side: what the files of the project cost on
each platform before anything runs, and the limits you set for it. Two things go together: the `budgets` key of
`factoria.json` (what each platform may spend) and `assets.optimize_report` (what the project spends, what to change and
how much it saves).

## The `budgets` key

```json
"budgets": {
  "maxTextureSize": { "default": 4096, "android": 2048, "web": 2048 },
  "textureMemoryMB": { "default": 512, "android": 192 },
  "meshMemoryMB": 64,
  "sceneMemoryMB": { "ios": 512, "web": 256 },
  "modelTriangles": { "android": 20000 }
}
```

Each key is a number for every platform, or an object with one number per platform (`windows`, `macos`, `linux`, `ios`,
`android`, `web`) and a `default` for the ones it does not name. A key that is left out has no limit, except where the
table says otherwise. The project loader checks the keys and says what is wrong with a JSON pointer
(`factoria.json#/budgets/textureMemoryMB/andriod`) and a "did you mean". Nothing here changes what the game computes.

| Key | Unit | Range | When it is not set |
| --- | --- | --- | --- |
| `maxTextureSize` | pixels, the longest side | 64 to 16384 | 4096 on desktop, 2048 on phones and the web |
| `textureMemoryMB` | megabytes | 1 to 65536 | no limit |
| `meshMemoryMB` | megabytes | 1 to 65536 | no limit |
| `sceneMemoryMB` | megabytes | 1 to 65536 | the device class of the platform (below) |
| `modelTriangles` | triangles of one model | 100 to 100000000 | the model budget of `model.check` for the platform: 100000 desktop, 20000 phones, 40000 web |
| `skinJoints` | joints of one skin | 1 to 512 | 256 desktop, 64 phones, 128 web |
| `vertexInfluences` | joints one vertex follows | 1 to 8 | 8 desktop, 4 phones and the web |
| `skinnedVertices` | skinned vertices of one model | 1 to 100000000 | 100000 desktop, 30000 phones, 50000 web |
| `morphTargets` | morph targets of one primitive | 1 to 256 | 128 desktop, 52 phones and the web |
| `skinPalettes` | skins of one model | 1 to 256 | 16 desktop, 4 phones, 8 web |

The last five are read by `assets.validate_model`, `project.validate` and the Android and iOS exports, not by
`assets.optimize_report` ([what a skin costs](../assets/ASSETS_SKIN.md)).

`budgets` are limits for the report. `perf.check` keeps its own absolute caps (`maxTextureMB` and the others of a
budget file), which it measures on a real run.

## `assets.optimize_report`

```
factoria call assets.optimize_report '{"platforms":["android","web"],"largest":10}'
factoria call assets.optimize_report '{"scene":"scenes/main.scene.json","measure":true}'
```

It reads every texture and glTF model of the project (`folder` limits it to one folder) and works out, for each
platform, the video memory they take there:

- A texture counts its whole mip chain (4/3 of the base level). RGBA8 takes 4 bytes a pixel. The export makes a KTX2
  file with the `uastc` or `etc1s` import setting (`auto` is `uastc` on Android and iOS only), which the GPU holds as
  blocks of 4x4 pixels in 16 bytes (1 byte a pixel). A texture whose width or height is not a multiple of 4 stays a PNG.
  An explicit `uastc` or `etc1s` is honoured on every platform, the web included (the file is smaller on disk), but the web
  holds the texture as RGBA8 in memory: WebGL2 has no compressed format every browser has, so the player decodes the KTX2.
  `auto` and `none` never compress on the web.
- A mesh counts 52 bytes a vertex and 4 a index, the renderer's own layout. Skin weights and a second UV set add to it
  and are not counted, so the number is a little low for a skinned model. A `.gltf`'s size on disk is the file plus its
  external `.bin` buffers (a `.bin` several files share counts once in the total).
- The files are compared by size first and only those of equal size are hashed for `texture_duplicate`; `folder` matches
  without regard to case.

Every number is an estimate made from file headers and these formulas; the result says so (`estimate: true`) and no GPU
is used.

### The findings

`findings` lists what to change, the biggest saving first (at most `largest`, 20 by default), each with the `file`, the
`platforms` it applies to, a `fix` that names the command or the import setting, and `saved` (per platform, the bytes
the fix saves on disk and in video memory):

| `kind` | When | Fix |
| --- | --- | --- |
| `texture_oversized` | the longest side is over `maxTextureSize` of the platform | draw the picture smaller and replace it with `assets.import` (`overwrite`) |
| `texture_not_block_sized` | the platform compresses the texture but its size is not a multiple of 4 | resize it to the size the finding names, or give it an atlas group |
| `texture_uncompressed` | a desktop or phone holds a texture of 1 MB or more as RGBA8 | set the import setting `compression` to `uastc` in assets.json (memory and upload time: the file does not get smaller) |
| `texture_duplicate` | two files have the same bytes | keep one, point everything at it |
| `mesh_over_budget` | a model has more triangles than `modelTriangles` | `model.import_clean` (merge vertices, drop degenerate triangles), then `model.generate_lods`, `model.game_ready`, `model.check` |
| `mesh_fix` | the export would not run a geometry step on this model for the platform: `export.meshes.compress` is `off` (or the model's `compress` import setting is), or `quantize` is `off` on android, ios or web | set it to `on` or `auto` (the fix names where); the saving is an ESTIMATE from the vertex and triangle counts, the export report's `geometry` rows have the real numbers. Models under 4096 bytes get none |
| `texture_memory_over_budget`, `mesh_memory_over_budget` | the sum of the project is over `textureMemoryMB` or `meshMemoryMB` | apply the fixes above, the first rows of `textures` and `meshes` first |

`textures` and `meshes` list the heaviest files with their size, the format on each platform and their memory.
`platforms` has the totals and, where a budget is set, how close each platform is to it. A file the report could not
read is in `skipped` with the reason; a project too big for the report's limits (200000 directory entries, 2000 models)
says so in `warnings`, and `folder` reads one part at a time.

### The device table

`deviceBudgets` lists the classes of device a game plans its memory for: `phone-low` (256 MB), `phone-mid` (512),
`phone-high` (1536), `web` (256), `desktop-integrated` (1024), `desktop-mid` (4096) and `desktop-high` (8192). The figure
is what a game may plan to use for textures, meshes and render targets together. It is a planning figure below the
device's memory, not something the hardware reports. When `budgets.sceneMemoryMB` is not set, a platform is judged
against `phone-mid` (Android, iOS), `web`, or `desktop-integrated` (Windows, macOS, Linux).

### The memory of a scene

With `scene` (a `.scene.json` or `.prefab.json`) the report also adds up the GPU memory that scene needs on each
platform: the textures its Sprites and MeshRenderers name, the meshes (with their LODs) and the pictures inside them,
the environment map (RGBA16F with mips), the lightmap pages (RGBA16F), the shadow atlas (4 bytes a texel) and the
render targets (about 32 bytes a pixel at the `display` size of factoria.json). `scene.platforms.<platform>` has each
part, the total, the budget and where it came from, and `devices`, which says for each class of device whether the
total fits. A file the scene names that cannot be read (a prefab or a scene that does not load, an environment map or a lightmap
manifest that is missing) is named in `scene.warnings`, `notRead` and the missing lists, and its memory is not in the total.
`counted`, `notCounted` and `basis` say what was added and what was not (particle, tilemap, UI and decal
textures, custom materials, terrain and foliage, realtime GI buffers): the scene's real number is higher than the
estimate when it uses those.

`measure: true` runs `perf.measure` on the scene (30 frames) and puts the measured `textureMB` beside the estimate for
the platform of the machine. A headless run without a GPU has nothing to compare, and the result says so.

## Crowds and animation rates

The graphics presets (docs/UPSCALING_PRESETS.md, "Graphics presets") carry five limits for animated characters, so a phone does not pay for
hundreds of full poses (`QualityLimits`, the knobs of `graphics.preset`):

| Limit | Low | Medium | High | Ultra, Custom | What it does |
|---|---|---|---|---|---|
| `animationFullRateDistance` | 12 m | 25 m | 45 m | 100000 m | An `Animator` with `rateByDistance` builds its pose every step up to here; a `Crowd` agent is skinned by its own pose up to here. |
| `animationBakedDistance` | 30 m | 60 m | 100 m | 100000 m | An Animator with `rateByDistance` builds its pose every 2nd step up to here and every 4th beyond. |
| `animatedImpostorDistance` | 60 m | 100 m | 180 m | 100000 m | A crowd agent plays a baked clip up to here and is a card of the crowd's animated impostor atlas beyond (still baked when the `Crowd` has no `impostor`). |
| `maxCrowdAgents` | 500 | 2000 | 10000 | 100000 | The most agents a frame draws; the nearest stay. |
| `bakedAnimationTexels` | 262144 (4 MB) | 1048576 (16 MB) | 2097152 (32 MB) | 4194304 (64 MB) | The most RGBA32F texels (16 bytes each, 3 per joint per frame) the baked clips of the crowds keep in all. It counts those palettes only, not the live copy the renderer makes of each frame an agent shows (about 128 bytes per joint, kept 8 frames after the last draw; a 60-joint rig shows 30 frames of a clip with about 230 KB more). A clip that would pass it is refused: the log says so once and the agents of that `Crowd` are not drawn. |
| `textureBudgetMB` | 192 MB | 384 MB | 768 MB | no limit | Caps the budget of `render.textureStreaming` (docs/assets/ASSETS_STREAMING.md): over it, textures lose their finest wanted levels. Without streaming it does nothing for ordinary textures; the atlases of virtual textures keep to it either way ([ASSETS_VIRTUAL_TEXTURES.md](../assets/ASSETS_VIRTUAL_TEXTURES.md)), and `textureMB` counts them. |

`crowd.budget {scene?, preset?, viewer?}` reads a scene (the open world without `scene`) and answers, for each preset, how many agents of every
`Crowd` stand in each tier (the agents are taken to be spread evenly over `spawnArea` and seen from `viewer`, by default the main camera), the
baked texels, the draw calls (one call per tier and clip of each crowd, times the parts of the model), the palette texels a camera frame
uploads (at most; a camera's palette image holds 1024 x 1024 texels and the characters past it are drawn in bind pose) and a `findings` list of
what is over budget, each with a hint and, when one edit helps, a `scene.set_component` call that makes it. It bakes and draws nothing.
