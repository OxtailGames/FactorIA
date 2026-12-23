# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.75](changelog/0.75.md), [0.74](changelog/0.74.md), [0.73](changelog/0.73.md), [0.72](changelog/0.72.md), [0.71](changelog/0.71.md), [0.70](changelog/0.70.md), [0.69](changelog/0.69.md), [0.68](changelog/0.68.md), [0.67](changelog/0.67.md), [0.66](changelog/0.66.md), [0.65](changelog/0.65.md), [0.64](changelog/0.64.md), [0.63](changelog/0.63.md), [0.62](changelog/0.62.md), [0.61](changelog/0.61.md), [0.60](changelog/0.60.md), [0.59](changelog/0.59.md), [0.58](changelog/0.58.md), [0.57](changelog/0.57.md), [0.56](changelog/0.56.md), [0.55](changelog/0.55.md), [0.54](changelog/0.54.md), [0.53](changelog/0.53.md), [0.52](changelog/0.52.md), [0.51](changelog/0.51.md), [0.50](changelog/0.50.md), [0.49](changelog/0.49.md), [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

- **OpenEXR pictures.** `.exr` files are read and written by the engine itself. Use one as an HDRI sky
  (`SceneSettings.environmentMap`) or as a texture of linear values, and import it with `assets.import` (`layer` picks
  one layer): scanline and tiled files, half, float and uint, uncompressed, RLE, ZIPS, ZIP, PIZ and PXR24. Write them
  too: `game.screenshot` and `render.pathtrace` save the scene's linear light, past white, before tone mapping and the
  interface (`"format": "exr"` or a path ending in `.exr`), and `lightmap.bake` and `probe.bake` write `.exr` pages
  with `format: "exr"`. B44, DWA and deep files are refused with what to save as instead. A playable ad export warns
  about the `.hdr` and `.exr` pictures it packs, which its small player does not read.
- **FBX without another program.** `.fbx` files (binary and ASCII 7.x) are read by the engine itself: `assets.import`
  no longer needs FBX2glTF or Blender. It writes a `.glb` with meshes, materials, skeletons, blend shapes and every
  animation stack as a clip, the textures next to it, and a prefab for the file's cameras and lights. New arguments:
  `scale`, `upAxis`, `frontAxis` and `skip`. What cannot be carried (constraints, NURBS, external caches, more than 4
  bones per vertex, missing textures) is reported.
- **Alembic files and geometry caches.** `assets.import` reads Alembic files (`.abc`, Ogawa). A file whose meshes never
  deform becomes an animated `.glb` model; a deforming one (vertex animation or changing topology) becomes a geometry
  cache, `.fageo`: frames that are read one by one, positions quantised to a stated maximum error, the same bytes on
  every platform. New options `scale`, `upAxis`, `frontAxis`, `fps`, `frames` and `precision`; engine code reads a cache
  with `fa::GeoCache`. Instanced objects are imported as copies of their source (in a `.glb` they share its mesh). No
  export carries an `.abc` file, or the temporary file a killed write left (docs/assets/ASSETS_GEOMETRY_CACHE.md).
- **Geometry caches are drawn.** The new `GeometryCache` component plays a `.fageo` with `once`, `loop` or `pingpong`,
  `speed`, a `startTime`/`endTime` range, interpolation between frames (or velocities when the faces change), materials
  by slot name, shadows, picking, selection outline and motion vectors; `geocache.finished` is sent when a `once` cache
  stops. Frames are read ahead on worker threads and share a memory limit per cache and in total; screenshots,
  headless runs and the editor wait for the exact frame, a game window shows the last one that is ready. Ray tracing
  leaves the caches out (one warning). In the editor a `.fageo` dragged onto the Viewport, or Create geometry cache in
  the Hierarchy, makes the entity.
  `assets.inspect` reports what a cache takes in memory, `game.render_stats` and the profiler what the caches on screen
  take, and `factoria validate` checks the component and warns about caches too heavy for phones.
- **Geometry caches play from the GPU, and you can record them.** With `GeometryCache.playback` `auto` (the default), the
  tracks of constant topology an entity plays, when their frames take 32 MB or less together, are kept whole in textures
  and sampled by the vertex shader, with no CPU work per frame, and the entities that share them are drawn instanced,
  each at its own time (`gpu` up to 256 MB per track, `stream` to read frames as they play; all tracks share 512 MB,
  128 MB on phones and the web). A running game streams a track while its frames are read on the workers, then changes
  over without stopping a frame. `assets.inspect` says which each track gets and why. The new command
  `model.bake_cache` records what an entity or a subtree draws while a copy of its scene is simulated (skinned meshes,
  morph targets, spring bones, moving transforms, procedural meshes that change) into a `.fageo`: the same scene gives
  the same bytes, it can be cancelled, and it says why when a mesh moves only on the GPU. `replace` swaps the entity
  for a `GeometryCache` one.
- **USD files.** `assets.import` reads USD files (`.usd`, `.usda`, `.usdc`, `.usdz`) with its own readers, no other
  program: composition (sublayers, references, payloads, inherits, specializes, variant sets, with `variants` to pick
  them), meshes, preview-surface materials and textures, skeletons, skins, blend shapes, animation, cameras, lights
  and point instancers, as a `.glb` (plus textures and a prefab), like FBX (docs/assets/ASSETS_USD.md). Tried with its
  own test files, with .usdc and .usdz made by the USD tools from test scenes, and with the USD files that macOS
  carries; not yet with exports of a 3D program.
- **Export to USD.** `scene.export_usd` writes the open scene, or a scene or prefab file, as `.usda` with its textures
  or as one `.usdz`: the entity tree, primitive and glTF meshes, preview-surface materials and textures, skeletons and
  clips, blend shapes, cameras and lights, in metres with Y up, the same bytes for the same input; what it cannot
  express is listed in `notExpressed` (docs/assets/ASSETS_USD.md). Read back by the engine's own reader and accepted
  by usdchecker; not yet opened in a 3D program. `assets.import` names a USD node after its `displayName` when it has
  one. A light colour of an imported FBX or USD file is now converted to sRGB for `Light.color` (FBX lights came out
  darker and more saturated than written).
- **Larger skins and more morph targets.** A skin may have up to 512 joints (it was 128; past the limit the mesh is
  still drawn in its bind pose, with a warning), and a mesh keeps up to 256 morph targets (it was 64). One draw blends
  at most 64 targets, those with the largest weights (`maxActiveMorphTargets` of the quality preset, ties by index).
  This works in every pass, the baked crowd tier and ray traced skinning included; models with smaller skins use the
  same vertex data as before and draw the same pictures. On a GPU whose images are 2048 texels wide a dense mesh keeps
  fewer targets, and the warning says how many. Rigs made by the engine (`rig.*`) still have at most 128 bones.
  A custom material compiled before this version has to be compiled again (as with any new engine version).
- **VRM characters.** `assets.import` reads VRM 0.x and 1.0 characters (`.vrm`, or a `.glb` with the extension): a `.glb`
  whose rest pose faces +Z and takes the clips of other humanoids, one morph target per expression, toon materials, a
  prefab with `Animator`, `Face` and `SpringBones`, and the model's licence in `assets.json`; the export's licence check
  reports a licence that forbids redistribution (`noRedistribution`). Node constraints are only named in a warning
  (docs/assets/ASSETS_CHARACTERS.md). Tried with its own test files, not yet with exports of a character program.
- **Toon materials and outlines.** `material.toon` writes a `.material.json` that uses the stock toon shader (shade
  colour, rim, matcap, outline), lit by the scene's lights with shadows and fog. The `outline` of any material ("world"
  or "screen") draws the part again as an inverted hull, with the `outlineWidth` and `outlineColor` parameters and the
  `outlineMask` texture; fog, SSAO, depth of field and TAA see the line at the depth of its model.
- `MeshRenderer.materials` gives a material file to each material of a glTF model by name.
- Names written with JSON escapes in a glTF file (`\u9854`, `\/`) are read as the characters they stand for: materials,
  bones, clips and morph targets. A `materialColors` key or a clip name that spelled the escape has to be written again.
- `SpringBones` colliders can be capsules: `tail` is the other end of the collider.
- `Face.mood` shows a morph target named like the mood when the model has one, unless the project's moods document
  defines that mood.
- `.fbx` files are left out of an export with the other source art.
- A model with `KHR_materials_emissive_strength` keeps its brightness when it becomes an editable mesh, and a saved mesh
  whose emissive is above 1 writes it.
- **MikuMikuDance models and motions.** `assets.import` reads MikuMikuDance models (`.pmx` 2.0 and 2.1, `.pmd` 1.0): a
  `.glb` with humanoid roles, morph targets named for `LipSync` and `Face`, toon materials and a prefab, its rigid
  body hair and skirts approximated with `SpringBones`. `.vmd` motions become clips for the model named in `model` (IK
  and appended transforms baked at 30 fps), and a camera motion a clip with its prefab. The licence of these files is
  recorded as undetermined (docs/assets/ASSETS_CHARACTERS.md). An export warns when `.vrm`, `.pmx`, `.pmd` or `.vmd`
  files are left among what it ships.

## 0.76.0

Live edits: save a script, a scene or an asset on the computer and it changes in the game that is running on a phone, a
simulator or a desktop window, without a restart. One command builds, installs, pairs and launches the development app,
and the commands that read or drive a game, a bot's play included, run on that device too.

- **Live edits on a running game (desktop).** `project.live` serves the project on loopback (or the network with `lan`,
  which needs the publish capability) and `factoria_player_dev`, a development player built from source, dials it: a
  changed script, scene, table, locale or prefab reaches the running game, the scene as a patch that keeps whatever the
  game moved and the edit did not touch. `devices.list` says who is connected, what was applied and the script errors.
  The players that games ship with hold none of it (docs/LIVE_EDITS.md).
- **Live edits on a phone (Android and iOS).** `devices.deploy` (or **View > Devices > Run on this device** in the
  editor) builds a development app of the game, installs it on an Android phone or emulator, an iOS simulator or an
  iPhone, pairs it with the computer and launches it; from then on saved scripts and scenes arrive in the running game.
  `factoria export --platform android|ios --live` writes that app's project; a release export never carries the link.
  `devices.list` also names the attached devices that are not linked yet. The downloads include the development player
  for Android (two ABIs), iOS (device and simulator) and each desktop package (docs/LIVE_EDITS.md).
  One deploy of a project runs at a time. `devices.list` does not wait for `adb` and `xcrun`: it answers with the last
  list and says when that list is pending or how old it is; without `adb` it says how to install it.
- **Assets reach the running game.** With `project.live` on, a saved texture, sound, model, font, material or shader
  (compiled on the computer for the device) is read again by the game in a development player, also where the exported
  app held a compressed texture, an atlas or a `.qoa` in its place. An asset the device cannot read keeps the old one
  and says why. A changed prefab also reaches the instances that still had its old values.
- **Commands on a device.** `game.state`, `game.step`, `game.input`, `game.screenshot`, `scene.set_component`,
  `script.eval` and the other commands that read or drive the running game take `device` to run in a linked game, with
  the same results and errors; `play.auto` plays the game open there, with the project's `scripts/autoplay.js`. The
  editor's Console and AI assistant run them without freezing the window. The Devices panel has a Screenshot button.
  (docs/LIVE_EDITS.md, "Commands on a device")
