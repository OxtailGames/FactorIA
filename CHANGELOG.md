# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.73](changelog/0.73.md), [0.72](changelog/0.72.md), [0.71](changelog/0.71.md), [0.70](changelog/0.70.md), [0.69](changelog/0.69.md), [0.68](changelog/0.68.md), [0.67](changelog/0.67.md), [0.66](changelog/0.66.md), [0.65](changelog/0.65.md), [0.64](changelog/0.64.md), [0.63](changelog/0.63.md), [0.62](changelog/0.62.md), [0.61](changelog/0.61.md), [0.60](changelog/0.60.md), [0.59](changelog/0.59.md), [0.58](changelog/0.58.md), [0.57](changelog/0.57.md), [0.56](changelog/0.56.md), [0.55](changelog/0.55.md), [0.54](changelog/0.54.md), [0.53](changelog/0.53.md), [0.52](changelog/0.52.md), [0.51](changelog/0.51.md), [0.50](changelog/0.50.md), [0.49](changelog/0.49.md), [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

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

## 0.74.0

Texturing and sculpted shapes without leaving the engine: paint a model's colour, roughness, metal, height and glow in the Model panel, in the scene viewport or from `model.paint.*`, with layers, smart masks and fill layers made of node materials; turn a picture into a tileable material (`image.to_material`) or a larger texture (`image.synthesize`); draw an outline and get a solid; and remake a dense model as a light mesh of quads with the original's detail baked onto it (`model.retopo`). The editor now asks before it drops unsaved work, and the configuration of AI tools in a project is protected from every command.

- **Painting on a model.** `model.paint.stroke` paints the surface of a model from 3D points and a radius in metres, so a stroke crosses UV seams without a gap: base colour, roughness, metal, height and emission, with mirror, erase, masks by part or face and a picture projected as a stencil. `model.paint.layer` adds, removes, reorders, blends and fills layers, `model.paint.info` lists them, and the bake puts the painted channels into the `.glb` as metallic-roughness, normal and emissive maps (`docs/modeling/MODELING_EDITING.md`, "Painting").
- **Painting in the Model panel.** **Paint** turns the left button into a brush on the model itself: size, hardness, opacity, eraser and picker, several channels at once, mirror symmetry, a stencil and layers. The picture shows the stroke while you drag, letting go writes it as one `model.paint.stroke`, and each stroke is one Undo step that puts its files back (`docs/editor/EDITOR_MODELING.md`, "Painting on a model").
- **Painting in the scene viewport.** **View > Model paint** paints the selected entity's model among the lights of the scene, with the brush, layers and Undo steps of the Model panel: it follows the entity's transform, something in front hides it, and the model is shown painted when the button is let go (`docs/editor/EDITOR_MODELING.md`, "Painting in the scene"). Letting go of a stroke also writes a little sooner, and with the same bytes.
- **Generators and smart masks for model textures.** `texturing.wear` entries take a `preset` (`edge_wear`, `dust`, `cavity_dirt`, `drips`), the new masks `position` (a gradient along an axis), `up` (what faces a direction) and `drips` (streaks that run down the mesh), and can paint `roughness`, `metal` and `height` as well as the colour. `texturing.layerMasks` puts any of these masks on a layer you painted, measured again at every bake without touching its pixels. `model.bake_maps` also measures `position` and `normal`.
- **Fill layers: node materials painted on a model.** `texturing.fills` of a model document takes a `.material.json`
  with a node graph and paints it over the surface at every bake, in the base colour, roughness, metal and emission,
  with its params, parts and a mask. The graph is computed on the processor from the atlas uv and the model's positions
  and normals, so it looks like the shader without being equal to it bit for bit; nodes that need the camera or the
  clock are refused by name. A changed material or texture of the graph makes the model stale.
- **A picture becomes a material.** `image.to_material` turns a picture of a flat surface into a tileable material:
  albedo with the light removed, height, normal, roughness (inside the range of the chosen surface) and occlusion maps
  as image documents, the `.material.json` that uses them and a sheet of it under three lights. These are estimates
  from brightness: each map comes with a confidence and its reasons (docs/images/IMAGES_TO_MATERIAL.md).
  `assets.regenerate` makes the set again and refuses to write over a map or a material changed by hand.
- **Textures from an example picture**: `image.make_seamless` turns a picture into one of the same size that repeats
  without a seam (checked, with a 3 x 3 view of the repeat), and `image.synthesize` makes a larger texture, up to
  4096 x 4096, that looks like a small example, optionally tileable. Pixel art keeps its exact colours; the same seed
  gives the same bytes, and `assets.regenerate` makes them again.
- **Physical values for materials and lights.** `material.presets` lists real surfaces (base color, roughness, metalness, ior) and lights (color temperature, relative intensity), the Inspector has a **Physical value...** picker under MeshRenderer and Light, and `material.check` warns about values no real surface has in a material, an entity or a scene.
- **Draw a shape, get a solid.** The new `outline` operation of model documents turns a closed polygon with holes into a closed mesh whose surface rises with the distance from the border (`round`, `cone`, `smooth`, `flat` or your own curve, with a mirrored, flat or separate back), and `model.from_outline` makes such a document from a list of points or from the shape of a picture (`docs/modeling/MODELING_SHAPES.md`, "Outlines").
- **Drawing an outline in the Model panel.** **Draw** turns a front, side or top view of the model into a drawing board: click or drag a shape, close it and it is an inflated solid, written as one `model.edit` and one Undo step. The points and holes of an `outline` node are moved, added and removed the same way, and a shape that crosses itself is shown in red and cannot be closed (`docs/editor/EDITOR_MODELING.md`, "Drawing an outline").
- **Retopology.** `model.retopo` remakes a dense `.glb` or model document as a light mesh of quads with its own uvs, in a new model document, and bakes the original's normal, occlusion, colour, metal-rough and emissive maps onto it; the source is not changed. In the editor, right-click a model in the Project panel and pick **Retopologise...** (`docs/modeling/MODELING_GAME.md`, "New topology with the original's detail").
- **UV seams where nobody looks.** `uv.method: "hidden"` cuts a model along the edges that are seen least and flattens the pieces with the engine's own solver, with no mirrored or overlapping pieces; `uv.cuts` and `uv.keep` take edge queries for the edges to cut or to leave whole. `unwrap` is still the default and lightmaps do not change (`docs/modeling/MODELING_EDITING.md`, "UVs").
- **How much of a model's UV seams is seen.** The UV report of `model.uv`, `model.info`, `model.create`, `model.edit` and `model.bake` has `seamInSight`: the length and share of the seams that can be seen from outside the model, so two ways of cutting it can be compared (`docs/modeling/MODELING_EDITING.md`, "UVs").
- **Morph targets on models with a `uv` section.** The `knobs`, `ops` and `doc` sources of `morphs` now take the model's cut and uvs instead of making their own. Before, a source that only moved vertices could fail with another vertex count, with a hint that blamed the operation. The vertex count of a source is now compared before the cut.
- **The editor asks before it drops unsaved work.** Switching to another project or to the welcome screen with unsaved work now asks once, in a window that lists all of it, with Save and open, Discard and open and Cancel; a save that fails keeps the project open. Graph materials with edits, unsaved platform settings and unsaved graphics settings now count, there and in the quit dialog. In Edit mode `scene.load` and `scene.reload` from the AI, MCP or the Console, and a file import over the open scene (`scene.import_ascii`, `scene.ascii_edit`), are refused while the scene has unsaved changes (`scene.save` first, or `discardUnsaved: true`); a script's own `scene.load()` and `scene.reload()` are refused the same way. `project.test` in Edit mode no longer drops the unsaved edits of the open scene: the world, the unsaved mark and the Undo steps are as before once the tests end. An import a script makes over the open scene is on screen when the call ends, so the next save does not put the old scene back. A game that changes scene during Play no longer leaves the editor on that scene after Stop, where the next save wrote the edited content over the other scene's file, and a `scene.load` followed by `scene.save` in one script no longer writes the loaded world over the previous scene's file.
- **Protected files.** `game.screenshot()` of a script cannot write over the configuration of an AI tool (`.mcp.json`,
  `.claude/`...), and a protected name written with invisible characters, which some Mac disks ignore, is refused too.
- **AI tool configuration is protected.** No command writes, edits or deletes `.claude/`, `.codex/`, `.cursor/`, `.gemini/`, `.vscode/` or `.mcp.json` of a project (in any letter case and through links): those files decide which programs an AI tool may start, so you edit them. Reading them works, and `factoria new`, `factoria ai` and the editor's setup buttons still write them. `checkpoint.restore` leaves them as they are and lists those that differ in `kept`; the editor's Revert still puts them back.
- **The project trust record tidies itself.** Entries of projects whose folder no longer exists are dropped when the record is written (and once when a read finds many); a folder that may only be out of reach (an unmounted volume, a network path, no permission) keeps its entry. The engine's own test suite no longer reads or writes the record in your `~/.factoria`.
- `model.bake` records a texture's `licenseId` as the model's licence when the texture's record has no `license` text (the model was recorded as CC0-1.0).
- **Changed: `image.bake` claims no license that was never recorded.** A picture whose record names a `source` and no
  license or author stays without one, where the bake used to write `CC0-1.0` and `factoria`.
- **Fixed: a model bake could write over a file of yours.** A file with the name of one of the pictures a bake makes
  (`crate.normal.png`) is no longer replaced, nor deleted later: the bake stops before writing anything and says which
  file is in the way (`overwrite: true` replaces it). Removing `texturing` also takes the bake's layers and masks off
  the image documents it keeps.
- **Fixed: a model written twice in a moment could stay old on screen.** A `.glb` written again within one step of the file system's clock is now read again by the editor, rays on its surface see the new one, and reading a model again no longer keeps the textures of the one before in GPU memory.
- **Fixed: `unwrap` crashed on very smooth surfaces.** A sphere or a tube with more than about 450 segments was taken for one
  flat piece, which folded it over itself or closed the program. Such surfaces are now cut into patches.
- **Editor fixes.** Closing or changing the project while `project.test` or a long `game.step` runs answers its caller
  instead of going on over the next project; Play waits for the project's tests; a `scene.save` after an import over the open
  scene in the same script is refused instead of writing the old scene back; a scene change the game asks for in a short
  `game.step` is no longer taken for unsaved work; a console line that changes nothing leaves no Undo step. A long shader
  error in the Graph panel scrolls in its own box, so the buttons under it stay within reach.
- **Fixed: normal maps of a graph material came out tilted in linear scenes.** A custom material read every texture as
  colour. A texture declared `"data": true` in the `.material.json` (normals, roughness, occlusion, masks, heights) is now
  read as the file holds it, in gamma and linear scenes alike. `material.graph.generate` declares it for the textures of
  `texture.normal` and `parallax` nodes: run it again on a graph material made before; a hand-written material declares it
  itself (docs/SHADERS.md, "Data textures").
- **Fixed: materials with accented names on Windows.** A `.material.json` (or its shader or textures) whose path has a letter outside the ANSI code page or an accent was looked up under a mangled name and did not load.
- **Fixed: listeners and tweens end with their behaviour.** A `this.on` listener kept running after its entity was destroyed or its `Script` component was removed or changed, and a hot reload added a second copy of it. The listeners of `animator.on`, `spriteAnimator.on`, `textReveal.onEnded`/`onChar`, `video.on`, `music.on` and `ui.on` with an `Entity` target could answer to a new entity with the same id; they now end with their entity, and those a behaviour registers on its own entity end with it too, so a hot reload leaves one of each (registered on another entity they outlive the behaviour, as before). What a method called with `entity.send()` registers belongs to the receiver. `this.tween` now ends like `this.after`, and `this.after`/`every`/`tween`/`wait` called after an `await` by a behaviour that has ended do nothing. Destroying many entities with many timers is no longer quadratic.
- **Fixed: damaged video, zip and SoundFont files.** An MPEG video whose MP2 header gives no bitrate, a zip with a damaged deflate entry and a SoundFont with extra bytes after its samples could make the engine read or write outside its memory or leak it. Zip entries are now unpacked by the engine's own inflater, and a SoundFont is loaded from the parts that were checked, so one whose sample list ends in a padding byte (an odd `sm24` chunk) loads instead of being refused.
- **Fixed: repeat groups in a song's note text are bounded.** A few `{ ... }x256` groups inside each other could keep the engine busy for hours or run it out of memory or stack. Groups now go at most 16 deep, and a song writes out at most 2,000,000 characters of note text, repeats included; more is an error at the token.
