# Texture streaming by mip level

With texture streaming on, a game can ship far more texture data than fits in video memory. Each streamed texture keeps
its smallest levels (64 pixels on the longest side and below, the **tail**) on the GPU from the moment it loads; the
finer levels are read from disk when something on screen needs them, and dropped again when nothing has needed them for a
while. Loading is in the background: a picture shows the coarser levels until the finer ones arrive, and no frame waits.

## When to use it

Use it when `assets.optimize_report` shows more texture memory than the target device has to spare: large 3D worlds,
many high-resolution materials, long games where most textures are far away or in another room. A small 2D game whose
textures all fit gains nothing: leave it off. Off (the default) costs nothing and draws exactly as before.

## Turning it on

In `factoria.json`:

```json
{ "render": { "textureStreaming": { "enabled": true, "budgetMB": 512, "mobileBudgetMB": 256, "webBudgetMB": 192 } } }
```

| Key | Default | Meaning |
|---|---|---|
| `enabled` | `false` | Stream the textures. |
| `budgetMB` | 512 | Memory of the streamed textures on desktop, 16 to 65536. |
| `mobileBudgetMB` | 256 | The same on Android and iOS. |
| `webBudgetMB` | 192 | The same in a browser. |

The graphics quality preset caps the budget: low 192 MB, medium 384, high 768, ultra none
([UPSCALING_PRESETS.md](../UPSCALING_PRESETS.md)). How much of a frame's time goes into uploading new levels is bounded
by `runtime.uploadBudgetMB`, like every background load.

Per texture, in `assets.json` (an entry's `import`, or `defaults.texture`):

| Setting | Values | Meaning |
|---|---|---|
| `streaming` | `"auto"` (default), `"never"` | `"never"` loads the whole texture and keeps it. |
| `streamingPriority` | -100 to 100, default 0 | Over budget, textures with a lower priority lose levels first. |

## What streams

The textures of meshes (`MeshRenderer.texture` and `normalMap`, the image files a glTF model refers to, procedural
parts) and of 2D sprites (`texture`, normal and emissive maps, the casters of 2D shadows, 2D global illumination).

These are always loaded whole:

- textures of 64 pixels or less, `.exr` pictures and textures packed into an export atlas;
- images embedded inside a `.glb`;
- tilemap tilesets, UI pictures, billboards, particles, text, decals, light cookies, terrain layers, skies and impostor
  atlases (after a preload without `fullTextures`, the first of them to use the texture reads the rest of it there and
  then);
- a texture that anything else takes (a script through a UI element, a tool): from then on it stays whole;
- meshes whose texture coordinates cannot be measured (none, degenerate), meshes with a custom material and models that
  were loaded before streaming was turned on.

Ray traced effects and realtime probes sample the levels that are resident. `probe.bake` loads every level of what the
probe sees first.

## Which levels are wanted

Each drawn frame, for every mesh and sprite that is seen: its size in the world, how densely its texture coordinates
cover it (measured when the mesh loads), its distance, the field of view, the render resolution and the material's
tiling give the finest level a screen pixel can show. All cameras, both eyes in VR and render textures count. A finer
level is loaded as soon as it is wanted; a coarser one replaces it only after 120 frames without the finer one being
wanted, so turning the camera back and forth reloads nothing.

When the wanted levels do not fit in the budget, textures give up one level at a time, the least useful first (lower
`streamingPriority`, then longer since it was wanted, then path order). The tail never leaves, so a budget smaller than
all the tails together is exceeded by them.

A change of level makes a new GPU image and swaps it in; the old one lives a few frames more, and counts in the budget
while it does. Levels swap without a cross-fade.

## Where the levels come from

- **Exported games.** With `render.textureStreaming.enabled` the export stores a texture it would otherwise keep as PNG or JPG
  as an uncompressed KTX2 file with all its levels, each packed losslessly (zstd), so one level or the tail is read
  without the rest. Textures the export compresses (UASTC, ETC1S) already have levels and stream the same way. JPG
  sources grow a lot this way: compress them (`"compression": "uastc"` or `"etc1s"`) or set `"streaming": "never"`.
- **In the editor and `factoria run`.** The first time a texture loads, it loads whole and the engine makes its KTX2
  file in the background in `.factoria/cache/mips/`; from then on it streams from it. The file is made again when the
  picture changes. The folder can be deleted at any time.
- **Web.** A build with one thread does not make files itself; it streams the ones the export shipped.

A file that goes missing or is damaged while the game runs leaves the texture with the levels it has, and is logged once.

## Pictures that must be sharp

`game.screenshot`, `camera.capture` and the tools built on them load every level of the textures the picture shows before
they read it, whatever the budget, so the same scene gives the same picture; the next frames go back to the budget. A screen shown to the player never waits.

A script that knows what comes next preloads it with its levels:

```js
const job = assets.preload(["assets/boss.glb", "assets/boss_skin.png"], { fullTextures: true });
job.promise.then(() => { if (scene.current === arena) spawnBoss(); });
```

`fullTextures: true` loads every level of the listed textures before the load is done (the tool is
`assets.preload {"paths": [...], "fullTextures": true}`). They are streamed textures like the others: if nothing draws
them for a while they lose levels again. A texture that was already loaded with only some levels is asked for and gets
them over the next frames.

## Seeing what it does

- `game.renderStats()` in a script, and the `game.render_stats` tool, have `textureStreaming`: `textures`, `residentMB`, `wantedMB`, `budgetMB`, `swaps`,
  `pending` and `failed`. `wantedMB` above `budgetMB` means textures show fewer levels than asked: raise the budget,
  lower priorities or make textures smaller.
- The **Texel density** view (`render.debug_view {"view": "uvDensity"}`) measures the levels that are resident: blue
  where a mesh's base colour texture is missing detail, green where it is one texel a pixel, red where it has more than
  the screen can show.
- `perf.check` accepts the budget `maxTextureWantedMB` ([PERFORMANCE.md](../PERFORMANCE.md)).
- `assets.optimize_report` shows `streamingBudgetMB` per platform.

## Cost

With nothing changing, a frame's cost follows the textures that are seen or changing, not the number loaded. Each
streamed texture adds one read and one image creation per change of level.
