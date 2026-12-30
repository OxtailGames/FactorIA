# Graphics presets (M76)

This page is part of [UPSCALING.md](UPSCALING.md) (the settings, the temporal upscaler, the render scale): the quality presets
`low`, `medium`, `high` and `ultra`, their commands and scripts, and the menu kit and editor rows.


A preset is a quality layer of the renderer, not a change of the game. Each of `low`, `medium`, `high` and `ultra` is a table of
**limits**: the most of each quality knob the renderer will use. A limit only lowers what the scene, the camera's `PostProcess` and
the lights ask for (a scene that asks for 2 shadow cascades under a limit of 4 still draws 2), so `ultra` is the game as its author
made it, and `custom` (no preset, the default) is exactly that too, bit for bit. Nothing is written into the scene, its components or
`factoria.json`: leaving a preset gives the game's own look back. Presets never touch the simulation (the physics, the scripts and
the random numbers do not read them). The benchmark of `graphics.detect` draws a world of its own and never touches the game's world, clock or random
numbers, but it blocks the frame it is called in, from a script's `update` too (below).

| Knob | `low` | `medium` | `high` | `ultra` / `custom` |
|---|---|---|---|---|
| `temporalAA` | off | on | on | no limit |
| `ssao` (quality) | off | on (medium) | on (high) | no limit (ultra) |
| `ssr` (steps; also the walk of the 3D water's mirror, at most 64 steps there) | off | off | on (48) | no limit (128) |
| `gather` (`SceneSettings.globalIllumination` `"gather"`: probes over the screen that trace rays, GLOBAL_ILLUMINATION.md) | off | low: a probe each 24 x 24 pixels | medium: 16 x 16 | no limit (high: twice the rays) |
| `sunShafts` | off | off | on | no limit |
| `depthOfField` (bokeh discs) | off | on (smooth) | on (bokeh) | no limit |
| `motionBlur` (samples) | off | on (8) | on (16) | no limit (32) |
| `shadowCascades` | 1 | 2 | 3 | 4 |
| `shadowAtlasSize` / `shadowTileSize` | 1024 / 512 | 2048 / 1024 | 4096 / 2048 | 8192 / 4096 |
| `shadowPageBudget` (pages of virtual shadows) | 324 | 576 | 900 | no limit (3600) |
| `softShadows` (PCSS lights use PCF when off) | off | off | on | on |
| `localShadows` (point and spot) | off | on | on | on |
| `contactShadows` | off | off | on | on |
| `volumetricFog` (quality) | off | on (low) | on (medium) | on (high) |
| `lodDistanceScale` (the distance a level is picked at is multiplied by it, so levels switch sooner) | 2 | 1.5 | 1 | 1 |
| `foliageDensity` / `foliageDistance` | 0.4 / 0.5 | 0.7 / 0.75 | 1 / 1 | 1 / 1 |
| `vegetationQuality` (`off`: plants stand still and take no light through leaves; `cheap`: the wind of the trunk only, no branch swing or leaf flutter, no light through leaves; `full`: the three levels of wind of OUTDOORS.md, "Wind" and the leaf transmission of RENDERING_LIGHTING.md, "The light through leaves") | cheap | cheap | full | full |
| `shellLayers` (the factor `Shells` multiplies its layer count by, after the distance has chosen it; `vegetationQuality` off draws no layers either) | 0.25 | 0.5 | 1 | 1 |
| `terrainLodQuality` | 0.5 | 0.75 | 1 | 1 |
| `waterDetail` (the grid density of a 3D Water surface, its vertex budget and the waves its pixels sum) | 0.5 | 0.75 | 1 | 1 |
| `waterDepth` (3D water depth effects, rendering-3d-water) | off | on | on | on |
| `gi2d` (quality, resolution scale) | off | on (low, 0.25) | on (medium, 0.5) | on (high, 1) |
| `lightScale` (2D light buffer) | 0.5 | 0.75 | 1 | 1 |
| `maxActiveMorphTargets` (morph targets blended per mesh, the largest weights first) | 4 | 8 | 16 | no limit (64) |
| `maxSkinInfluences` (joints a vertex of a skinned mesh blends; only meshes with more than 4 are affected) | 4 | 8 | 8 | no limit (8) |
| `animationFullRateDistance` (metres an Animator with `rateByDistance` builds its pose every step, and a Crowd agent is skinned by its own) | 12 | 25 | 45 | no limit |
| `animationBakedDistance` (metres an Animator with `rateByDistance` builds its pose every 2nd step; every 4th beyond) | 30 | 60 | 100 | no limit |
| `animatedImpostorDistance` (metres a Crowd agent plays a baked clip; beyond it is a card of the animated impostor) | 60 | 100 | 180 | no limit |
| `maxCrowdAgents` (agents a frame draws, the nearest stay) | 500 | 2000 | 10000 | no limit (100000) |
| `bakedAnimationTexels` (RGBA32F texels the baked clips keep, 16 bytes each) | 262144 | 1048576 | 2097152 | no limit (4194304) |
| `textureBudgetMB` (video memory of the streamed textures; only with `render.textureStreaming`) | 192 | 384 | 768 | no limit |
| `realtimeGiProbesPerFrame` (the raster captures' rate of `RealtimeGI` and realtime `ProbeVolume`; the rays' budget is not capped by it) | 2 | 4 | 8 | 32 |
| `probeVolumeBlocks` (`ProbeVolume` probes on the GPU at once; 2048 at most on mobile and web) | 2048 | 4096 | 8192 | 8192 |
| `rtShadows` (the most ray traced shadows may be) | off | off | hard | no limit (soft) |
| `rtAo` / `rtReflections` / `rtTranslucency` | off / off / off | off / off / off | on / off / off | no limit (on / on / on) |
| `rtGi` | off | off | off | no limit (perPixel) |
| `rtRaysPerPixel` | 1 | 1 | 2 | no limit (16) |
| upscaler (`mode` auto, `quality`) | `performance` | `balanced` | `quality` | none: the game's own |

The numbers are caps and never rise above what the scene asks for. `shadowTileSize` caps the map of the sun's cascades and of every
local light: one with `Light.shadowResolution` above it gets the cap, and one with no `shadowResolution` of its own (spot maps are up to
1024 texels, point faces up to 512) gets the cap too when the cap is smaller than its own size. The table is monotone (every knob of `medium` is at least as high
as `low`, and so on), and a test keeps it so. `graphics.preset` answers the whole `limits` object by knob name.

**Ray tracing (M79).** The `rt*` knobs are a ceiling on `render.rayTracing` (docs/RAY_TRACING.md), and only that: a preset never turns
ray tracing on. A project whose `render.rayTracing.enabled` is false traces nothing under any preset, and an effect the project left
off stays off; `high` with `shadows: "soft"` traces hard shadows, with `reflections: true` it keeps the screen-space reflections,
and `low` and `medium` trace nothing at all (they are the presets for the GPUs that have the least to spare). `high` takes the two
cheapest effects, the ones that replace what the raster approximates worst: hard sun shadows (one ray per pixel, no denoiser) and the
ambient occlusion (a few denoised rays, at most 2 per pixel). Reflections (rays spread by the roughness and eight history images),
glass (a ray per pixel through up to six interfaces) and global illumination (the most expensive) are `ultra`'s, which is no limit,
like `custom`: the game's own setting. A device that cannot trace rays (OpenGL, OpenGL ES 3, WebGL2, Direct3D 11, or a GPU or OS
without ray queries) is not changed by these knobs: nothing traces there, so they are not reported in `capped`. `render.ray_tracing`
answers `presetCap` `{preset, capped, effective}`: the setting after the caps (`active` and `reason` follow it). The path tracer
(`render.pathTracer`, a reference mode you turn on yourself) is not capped by a preset.

**What the GPU caps.** A knob for a feature the backend cannot draw is lowered too, with the same status `render.supports` gives:
the volumetric fog needs half-float targets, cascaded and local shadows need 32-bit float targets, and the shadow atlas is never
larger than the GPU's largest texture. Each cap is in the answer's `capped` list as `{knob, wanted, effective, reason}`.

**The upscaler.** `low`, `medium` and `high` also write the engine-wide upscaler (mode `auto`, the quality of the last row,
sharpness 0.5). `ultra` writes none: it leaves the game's own upscaler, so its picture is the one of `custom` bit for bit (a test
compares them pixel by pixel). The setting the game had (`render.upscaler` in `factoria.json`, or what a script or `render.upscaler`
set) is kept, and `custom` puts it back. An upscaler change made while a preset is on (`render.upscaler`, `window.upscaler`) applies
at once, and it also becomes the game's own setting: the keys it names are written over the setting from before the preset (a
change of the sharpness alone keeps the project's mode and quality), and that is what `custom` goes back to. The preset's own
upscaler is not put back by itself: applying the preset again does.

### Commands and scripts

- `graphics.preset {"name": "high"}` applies a preset and answers `{preset, previous, changed, changes, limits, capped, upscaler,
  headless}`, where `changes` lists `{knob, from, to}` for every limit (and the upscaler) that changed. With no arguments it reads
  the preset in force and changes nothing. An unknown name or argument fails with a "did you mean". `headless` is true when the
  engine has no GPU: the preset is stored, nothing is drawn, and nothing is capped.
- `graphics.detect` changes nothing. It reads the GPU (`gpu`: `backend`, `name`, `vendor`, `driver`, `memoryMB`, `unifiedMemory`,
  `software`), runs a short benchmark and answers `{preset, reason, gpu, benchmarkMs, benchmark, device}`: the preset it suggests
  and why. The benchmark draws a fixed scene of its own (about 150 lit meshes, a sun with three cascades and two point lights, at
  960 x 540, read back) once to warm up and five times to measure, and takes the median; `benchmarkMs` is the whole time, normally a
  few hundred milliseconds. The five timed pictures stop after four seconds in all (at least one is taken); the warm-up, which makes
  the pipelines, has no cap of its own and takes seconds on a slow GPU or a cold shader cache. It lifts the current preset while it
  runs and puts it back, and it draws in the colour space the game's targets are in, so a linear game's targets and their TAA and
  upscaler histories are not made again. It is skipped, and the device tier decides, when there is no GPU, when the renderer is a
  software one (llvmpipe, WARP, SwiftShader) and on the web (the page would freeze while the pipelines are made). A call blocks the
  frame it is made in, whether it comes from a command or from a script's `update`: call it once, from a loading screen, never every
  frame. `reason` names the budget the picture fit in ("at most 8 ms"), never the measured time.
- Thresholds: they were set with the benchmark in the Gamma colour space, and it now draws in the game's own (a Linear game is
  timed in Linear). The thresholds were not tuned again for Linear, and the cost of the benchmark there has not been compared with
  Gamma's: a Linear game on a GPU near a threshold may be suggested another preset than the same scene in Gamma.
- Rule: at most 4 ms for `ultra`, 8 ms for `high`, 16 ms for `medium`, more is `low`; a software renderer is `low`; a phone or tablet
  is capped at `medium` and a handheld at `high`; a device tier of `low`, or a discrete GPU with under 2048 MB, caps at `medium`;
  without a benchmark the tier alone decides (`low`, `medium`, `high`; never `ultra`). `reason` says which rule applied.
- Scripts: `game.graphics.preset()` reads, `game.graphics.preset("high")` applies, `game.graphics.detect()` detects; the results
  are the objects above, and a wrong name throws with the same hint. `game.graphics.detect()` leaves out `benchmarkMs`,
  `benchmark.frameMs` and `benchmark.totalMs`: they differ from machine to machine and from run to run, and a script that branched
  on one would not play the same twice. The object is frozen all the way down (`gpu`, `device` and `benchmark` too). A game decides on `preset`, `gpu` and `device`; the command `graphics.detect` (CLI, MCP,
  tests) answers the times too, for tools that tune the thresholds.
- Saving for tools: `project.graphics` (CLI, MCP) reads, and with `preset`, `upscaler` {mode, quality, sharpness} or
  `dynamicResolution` writes, the keys `render.graphicsPreset`, `render.upscaler` and `render.dynamicResolution` of `factoria.json`,
  the same code the editor's Graphics settings page (File > Graphics Settings...) saves with: only the keys given are written (a number the call does not name stays as the file spells it, `16.67` is not rounded to the
  editor's `16.7`), a value at its default removes its key, the rest of the file stays byte for byte, and a wrong value is named with its JSON pointer and a "did you mean" before anything is
  written. `graphics.preset` and `render.upscaler` change only the running game. Example: `factoria call project.graphics
  '{"preset":"medium"}'`.
- Project: `"render": { "graphicsPreset": "medium" }` in `factoria.json` starts the run on that preset (`custom` is the default and is
  not written). With a preset set there, `render.upscaler` of the same file is what `custom` returns to, not what the preset
  uses. A wrong name fails to load with the JSON pointer `/render/graphicsPreset` and a "did you mean".
- The engine does not save the player's choice: the menu kit's Graphics tab does (below), and a game without the kit saves what it
  wants and applies it at start.

### Menu kit and editor

- **Menu kit.** The options panel of the menu kit (docs/MENUS.md, the Graphics tab) has a second page in its Graphics tab, opened by
  the "Preset and upscaling" button: a **Preset** row (Auto, Low, Medium, High, Ultra, Custom), an **Upscaling** row (Auto and
  each mode, with the modes this GPU does not draw greyed out and the reasons in one note under the page, not on each button, read from
  `render.supports`; "needs a window with a GPU" is the reason of Spatial in a run without graphics), the upscaling
  quality, the render scale (0.33 to 1, `window.renderScale`) and the sharpness (only while `window.upscaler.effectiveMode` is not
  `stretch`). Auto runs `game.graphics.detect()` once, keeps its pick in the save and shows it. A preset drives the tab's own
  "quality" row of the screen effects (Low, Medium, High and Ultra pick low, medium, high and high), so the two never disagree. The
  choices are saved in `settings.graphics` (`preset`, `detected`, `upscaler`, `renderScale`) and applied when a scene starts; a save
  from before them loads as it did. A **Dynamic resolution** row (`gfx_dynamic`, in `gfx_dynamic_slot`; hidden where
  `render.supports` says `dynamicResolution` is not drawn) cycles Off, 30 fps, 60 fps and Display refresh; it turns
  `window.dynamicResolution` on or off with that `targetMs` and keeps the game's own `minScale` and `maxScale`, and is saved as
  `settings.graphics.dynamicResolution` (`null` until the player chooses: an older save changes nothing, and the row shows what the
  game set, "Custom" for a target that is none of the three).
- **Editor.** File > Graphics Settings... (the Graphics page of the Settings window) edits `render.graphicsPreset`, `render.upscaler` (`mode`, `quality`, `sharpness`) and
  `render.dynamicResolution` (`enabled`, `targetMs`, `minScale`, `maxScale`) of `factoria.json` with Save and Revert; the values are
  checked by the code that loads the project and the `render.upscaler` and `render.dynamic_resolution` commands, so a wrong one is
  named with its JSON pointer and a "did you mean", and Save writes only those three keys (a value at its default removes its key). It does not preview: press Play after Save, or use the game's own menu, to see a preset or a mode.
