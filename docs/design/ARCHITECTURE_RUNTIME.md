# FactorIA architecture: animation, UI, platform services, localization and docs

Part of [FactorIA architecture](ARCHITECTURE.md) (the entry page lists every page).

## Soft bodies (2D)

`SoftBody2D` (`engine/scene/include/fa/scene/soft_body2d.h`: the component and its plain `SoftBody2DRuntime`) is solved
by `engine/physics/src/soft2d.cpp`, a position-based solver of its own, inside the 2D physics step, right after
`b2World_Step`. Box2D holds no body for it: the solver reads the shapes around each outline with an overlap query (sorted,
so the order of Box2D's tree never matters) and moves them back along the step for its substeps. A contact with a
dynamic body is solved on the velocities as equal and opposite impulses on the body and the points, with their true
masses; depth is taken out of both positions, which adds no speed. The body is moved when the step is done: at most
`kMaxShift` a step, only as far as a cast of its shapes finds free, and never when it has a joint. A body that Box2D's
contacts show held (by static or kinematic geometry, directly or through other dynamic bodies, `find_holds`) does not
give that way: to the points it is a wall, and `stay_held` removes what the impulses added into its support. Soft against
soft is position based, with the true masses, except that a light body with the world behind it gives way as at least
`1 / kMaxMassRatio` of the other. Static geometry is swept from where each point was when the substep began (`from`),
which no correction moves, and each body is solved around its own centre. Raycasts, shape casts, overlaps and
`is_touching` of `Physics2D` merge the soft bodies into Box2D's answers. A renderer reads `rt.points` and `rt.previous`
and blends them as it blends Transforms.

## Animation
Skeletal animation is GPU-free and lives in `fa_scene`, so simulation and tests never need a renderer:
- `skeleton.h` (`load_skeleton`, cached per path + modification time) reads a glTF with cgltf through `fa::fs`: the node
  hierarchy with rest poses, skins (joints, inverse bind matrices), animation clips (translation / rotation / scale channels;
  LINEAR, STEP, CUBICSPLINE) and the `JOINTS_n` / `WEIGHTS_n` of skinned primitives (`SkinVertices`, matched to the renderer's
  loader by node and primitive index: the 8 heaviest influences of a vertex, `kSkinMaxInfluences`). The renderer loader ignores
  the transform of a skinned node (glTF spec) and keeps each skinned part's joints/weights in vertex buffer 2
  (`SubMesh::skinVb`, at most `kMaxSkinJoints` = 512 joints a skin) as two uint4 attributes in one of two layouts:
  `SkinVertex` (20 bytes, four influences) or, for a part where some vertex has more (`SubMesh::skinWide`), `SkinVertexWide`
  (32 bytes: eight 16-bit joints and eight unorm16 weights). The vertex shaders take the layout from a uniform
  (`fa_skin_layout.x`), not from a program variant, so there are no extra shaders; only the pipelines differ.
- `animation.h` samples clips into a `Pose`, blends poses and builds the skinning palette. `update_animators(world, dt)` runs
  every `Animator`: state machine, clip time, cross-fade, clip events (pushed to `world.events().game`), then the palette.
- **Layers** (`fa/scene/anim_layers.h`, `anim_layers_runtime.h`): each is a hidden `Animator` stepped by the same code as
  the base, with the parent's parameters and triggers lent to it. Its pose is mixed over the base (or over a matched pose)
  when the pose is built, a job that reads only what the step left in the Animator. Without layers nothing changes.
- **When it runs:** the runtime calls it once per FIXED step, after `physics.step` and before `scripts.dispatch_events`, with
  `fixedDt * time.scale` (not at all while the scale is 0). Events therefore reach `world.on` in the step that produced them and
  headless runs are deterministic. The variable-rate render step never advances animation.
- **What the renderer reads:** `Animator::skinPalettes` (components.h), a runtime-only vector with one palette per skin (`palette` is skin 0; the importer adds "rigid" skins for meshes that follow animated nodes), one matrix per joint,
  `jointGlobal * inverseBind` in the glTF's model space (vertices of a skinned mesh are not transformed by their node). The renderer
  (`renderer_draw.cpp`) writes it into the current-palette image (`fa_pal_tex`, view slot 30: 3 texels a joint, the rows of a 3x4 matrix; the first texel of the palette of skin 0 is in the instance's 4th matrix row and the `fa_skin` uniform holds the offset of the part's skin from it, see ARCHITECTURE_RENDERING_TEMPORAL.md, "Instance data") and draws with the
  skinned programs of the mesh template (`mesh_skin`, `shadow_skin`: only the vertex stage differs, the lighting code is
  shared). Skinned items of one mesh asset share a batch whatever their Animator (each instance carries the base of its own palette, `mesh_batch.h`: `skin_layout_key`, `alone_in_batch`; the ones that blend morph targets, have a lightmap or draw from a material's buffers stay alone), and their
  culling box is `skinned_bounds` (the bind box carried by every joint, joined).
- **Morph targets (M108.1, `engine/render/src/morph.h`).** A glTF part with targets keeps them as `MorphData` (`SubMesh::morph`);
  the upload packs its deltas into one RGBA32F image per part (`fa_morph_tex`, vertex view 31, read through the palette's nearest
  sampler 11): texel `(target * vertices + vertex) * stride + attribute`, stride 1 to 3 (position, then the normal and tangent deltas
  when the model has them), rows of at least 1024 texels and a power of two, at most `Limits::maxImageSize2d` a side (targets that do
  not fit are dropped with a warning). Each frame `upload_skin_palettes` resolves the weights of every part a drawn item blends:
  `MorphWeights` mapped by name to the part's targets (cached per entity and part, rebuilt when either name list changes; empty
  `names` = the model's order, `MeshAsset::morphNames`, the union of its parts), the model's default weights when the entity has no
  component, NaN and infinity counted as 0. `morph_pick` keeps the largest |weights|, at most
  `QualityLimits::maxActiveMorphTargets` (1..64), and their header (count, vertices, image width, flags, then the (target, weight)
  pairs) is appended to the palette stream; `fa_skin_info.y` is its first texel. The vertex stages `vs_morph` and `vs_skin_morph`
  (mesh.glsl: they must not sit in mesh_common.glsl, whose every vertex stage is compiled into each shader that includes it) blend
  the model-space attributes with `fa_morph` before anything else, the joints included, indexing the deltas by `gl_VertexIndex`: a
  morphed draw binds the part's own vertex buffer at offset 0 with base vertex 0. The programs are `mesh_morph`,
  `mesh_skin_morph` and their `_sss` and `_lod` twins (`Gpu::mesh_pipeline(..., morph)`, `sss_pipeline`). An entity whose weights
  are all 0 draws the plain programs and batches like any mesh; one that blends sets `SceneMesh::morph`, which keeps it out of
  every instanced batch, and grows each blended part's culling box by the sum of its |weights| times the part's longest delta
  before the joints carry it (`mesh_cull_bounds`). A GPU that cannot sample RGBA32F in the vertex stage and a full palette stream
  draw the base shape with one warning; so does a morph program that fails to build (logged when it is built). The other passes
  (M108.1-P4b) have twins of their vertex stages in `shaders/mesh_morph.glsl`: `shadow_morph`, `prepass_morph` (and `_lod`),
  `gbuffer_morph`, `debugview_morph`, each with its `_skin_` form, and in `mesh_clip.glsl` (the engine's alphaMode "clip"
  material, glTF `MASK`) `mesh_morph`, `shadow_morph` and `prepass_morph` with theirs; the pipelines take a `morph` flag
  (`Gpu::shadow_pipeline`, `prepass_pipeline`, `debug_view_pipeline`; `gbuffer_program` and `prepass_program` index
  `[skinned + 2 * morph]`), and the clip programs sit in the `MaterialProgramId` slots `kProgMeshMorph..kProgPrepassSkinMorph`
  (`morph_program_slot`). Each keeps the attribute locations of the program it varies (static_asserts in gpu.cpp and
  renderer_clip.cpp). Motion vectors: `PrevMorph` (`Renderer::Impl::prevMorphs`, per entity and part, kept by the rules of
  `prevPalettes`) holds the active targets of the frame before; when they differ, `upload_skin_palettes` writes their header
  right after the current one and `fa_skin_info.z` points at it (-1 = the same weights), so the prepass's previous position is
  the current one moved by the difference of the two blends (`fa_morph_prev_shift`). An entity whose weights went back to 0 is
  drawn by the morph programs once more (`fill_prev_models` sets `SceneMesh::morph` from the history) with an empty current header.
  A custom (tooling) mesh material has the variants too: its twin lists `<program>_morph` (`shaders_generate.cpp`, the template includes
  `mesh_morph.glsl`), `Assets::morph_program` makes the GPU shader of a slot on the first draw that needs it (the material keeps only which
  variants its twin has and a fingerprint, `morphHave` and `morphKey`, and reads the twin again then; a rejected one is told once and the part keeps its base shape in that pass), and the draw takes it from
  `programs[morph_program_slot(slot)]` like the clip material's; the shadow variants exist where the material has its own shadow
  programs, else the engine's morph shadow program casts it. A draw placed by mesh buffers blends too (the header is per entity and
  part). Base shape with one warning (`warnedMorphMaterial`): a part whose material has no variant (mode "full", a program the driver rejected). Base shape without one: a lightmapped item, a terrain's or an impostor's own G-buffer program, `model.bake_impostor` (its CPU rasterizer reads the model's base positions, no
  weights; the card drawn past `impostorDistance`, `ImpostorRenderer::make_item`, blends nothing); the ray-tracing scene traces the blend
  (ARCHITECTURE_RT_SCENE.md). A
  blending entity drops its lightmap (`render_scene`, like a skinned one).
  Nothing writes an empty `MorphWeights.names` from the model (the world does not depend on drawing): it means the model's
  order, and the Animator adds the names its weight tracks drive.
- The tween module (`tween`, `ease`) is JavaScript (`factoria.js`), advanced by the script system's update with the scaled `dt`,
  so it shares the game clock with timers.
- **Sprite animators and particles are simulation too.** `update_sprite_animators(world, dt)` (`fa/scene/sprite_animator.h`) advances
  every `SpriteAnimator` (frame, `clipEnded`, frame events, `Sprite.region`) and `World::particles().update(world, dt)`
  (`fa/scene/particle_store.h`) steps every `ParticleEmitter`, runs its `autoDestroy` and spawns the bursts queued by
  `emitBurst`. Both run in the fixed step right after `update_vfx`, with `fixedDt * time.scale`, and again with `dt` 0 before a
  picture is drawn (`Engine::Impl::settle_visuals`: a clip a script changed this frame, or a burst, shows in this frame's
  picture and never advances time). A `SpriteAnimator` reads the size of its sheet from the image file or the packed atlas
  (`texture_size`, cached by file name and looked at again once per frame: the end of the `dt` 0 pass starts the next epoch, so the
  steps of a frame and its settle pass look at a file once. On a platform whose files have no modification time,
  like an Android APK asset, each picture is read once), never from a GPU texture, so a run with `graphics=false` and one that draws
  give the same `Sprite.region`; the renderer only repeats the region for a texture that exists on the GPU alone
  (`runtime:`, `target:`). The particle state is a `ParticleStore` owned by the `World` and keyed by entity: two worlds (the
  editor's scene and its Play session) never share it, and `World::clear()` and every scene load empty it. The renderer
  (`renderer.h`) keeps only camera and parallax in `Renderer::update`; `render_world` draws what the world holds.
- **Text and cameras without a renderer (M91.1b).** Nothing the simulation reads depends on a GPU. Text is shaped and measured by
  `FontSet` (render/src/font_set.h: fonts, the fallback chain, HarfBuzz shaping, wrapping, rich text, `textScale`/`uiScale`,
  `maxTextScale`/`autoShrink`), which has no GPU in it: the renderer's `Fonts::layout` places glyphs on the atlas with what it
  returns, `Renderer::measure_text` and `fa::TextMeasurer` (`fa/render/text_measure.h`, what the engine owns when there is no
  renderer, handed to scripts, the UI and `bounds()` as `VisualMeasure.textSize`) only take the size. One implementation, so the
  sizes are the same numbers with and without a window; `approx_text_size` is left for a built-in font that cannot be loaded, with
  one warning. The cameras are `fa/scene/camera_geometry.h`: `camera_geometry` builds the view, projection and viewport of a
  `Camera` for a render target size, `CameraSet` keeps the cameras of the last frame (`refresh`, the renderer's snapshot: queries
  before the first `render()` see the default camera) and answers `world_to_screen`, `screen_to_world`, `screen_ray` and
  `camera_at`; `update_parallax` writes `Parallax.offset` from it. The offset the world keeps is always the one for the FIRST
  camera (with a renderer too: while it draws, each camera, render target or `CameraView` shifts the layers for itself, and the
  first camera's offset is put back when the gathers are done). A scene load refreshes the `CameraSet`, and the script natives
  fall back to the live orthographic maths while it has no camera. The renderer builds its `CameraInfo` from the same function and
  `Engine::render()` without a renderer refreshes the `CameraSet` from the design size, so `input.mouse.world`,
  `camera.worldToScreen` and Parallax give the same floats either way (the queries always use the OpenGL depth range, whatever the
  backend). `world_state_hash` includes the live particles (`ParticleStore`: positions, ages, the emitter clocks, random sequences and
  emission accumulators).
  The ctests `example_<name>_graphics_same_hash` (one per example) compare `game.state_hash` of the WHOLE world of every scene
  after 40 frames with a renderer that draws and with `--no-graphics` (first the Sprite, SpriteAnimator and ParticleEmitter
  components alone, so a failure says whether the animators differ), and
  engine/runtime/tests/sim_without_renderer_tests.cpp does it frame by frame for a small project with a moving camera, a Parallax
  layer, a fitted panel and wrapped Japanese text. engine/render/tests/text_measure_tests.cpp compares `TextMeasurer` with the
  renderer (Latin, CJK, Arabic, the missing-glyph fallback, wrapping, rich text, the text and interface scales) with `==`, and
  one test with no renderer at all checks fixed sizes of the bundled font (4% tolerance) so it also runs where there is no GPU. The
  `TextMeasurer` is kept in step with the project settings only while there is no renderer.
Game-maker docs: [ANIMATION.md](../ANIMATION.md).

## Writing glTF scenes (`tools/common`, `fa/tooling/gltf_scene.h`)

Code that turns another format into a model fills a `GltfScene` (node tree, meshes with morph targets, skins,
materials, images, cameras, lights, `AnimClip`s) and calls `write_gltf_scene`, which checks all of it and returns the
bytes of one `.glb`; it does not write a second vertex or material layout of its own (`MeshData`, `MeshMorphs` and
`write_gltf_material_layers` are shared with `mesh_to_glb`). The project's import limits apply to what is written.
`convert_gltf_scene` changes a source's up axis, front, handedness and unit without mirroring the model; call it
before writing. What the engine does with a written file: the renderer skins up to `kSkinMaxJoints` (512) joints and
keeps the first `kMorphMaxTargets` (256) morph targets, of which one draw blends 64 (the writer keeps the rest and warns), and nothing loads the
file's cameras or `KHR_lights_punctual` lights.

## UI
Menus and settings screens are components (`Panel`, `Button`, `Toggle`, `Slider`, `TextField`, `ScrollList` in
`scene/components.h`, category "UI"), screen space only; `Interactable` is the exception (below). The work is split three ways so nobody depends on a sibling:
- **Where a widget is** has ONE definition, `fa/scene/ui_rect.h` (`ui_rect`, `ui_clip_rect`, `ui_slider_track`); layout, hit-testing, drawing and
  the editor's picking (`bounds.h`) all call it.
- **How it behaves** is `fa_ui` (`UiSystem`, `fa/ui/ui.h`): layout of Panel and ScrollList children, focus rules
  (nothing takes focus except `autoFocus`), navigation and auto-repeat over the `ui_*` actions, pointer hover / press /
  drag / wheel, widget values, and the `ui.*` game events (`world.events().game`, which scripts receive through
  `world.on` and `ui.on`). It reads `Input`, writes components and events, never draws. The runtime calls `update`
  every frame before `scripts.update` and `layout` before drawing; `ui.state` is its read-only command.
- **Any entity as a widget.** The `Interactable` component (`scene/components.h`) makes a composition of sprites, shapes, text and
  children a widget of the same focus, navigation and event system, with no second system next to it: `fa_ui` keeps one list of
  items in which a Button and an Interactable differ only in where the rectangle comes from (`ui/src/interactable.cpp`: the bounds of the
  entity and its children, projected through a camera for a world-space one, or screen-space rectangles). `UiSystem` gets the camera as
  an injected `UiProjectFn` (`set_world_projection`; the runtime installs the renderer's `world_to_screen`/`camera_at`, because `fa_ui` is below
  `fa_render`; without it `scene/camera_query.h` does the orthographic maths, which headless runs use). `InteractableVisual` children
  show, hide or tint by state; hover, blur, press and release events come from Interactables only.
- **How it looks** is `fa_render` (`render/src/ui2d.cpp`): 9-slice backgrounds, labels, focus ring, drawn into the screen quad
  list. A ScrollList's descendants (widgets and every other screen-space item) carry a clip rectangle that `draw_group` applies as a scissor;
  batches only merge with an equal clip.

## Text for tools (`fa/render/text_layout.h`, `glyph_atlas.h`)

A client of `UiPainter` draws and measures text without a `World`, with the shaper the games use (there is no second
one). A game does not need any of this: it has the `Text` component and `FontSet`.
- **Fonts.** `UiFont` is a face with a fallback chain: the embedded font (also the default, and always at the end of the
  chain), an engine font, a file or bytes. `UiFont::system(role)` is the interface or monospaced face of the system,
  read from the system's own files at run time, never copied or shipped. The paths are `system_font_candidates`
  (`fa/platform/system_fonts.h`): macOS `SFNS.ttf` and Menlo, Windows Segoe UI Variable or Segoe UI and Consolas, Linux
  the first of a short list of well-known families in the standard font folders (no fontconfig). A file that is
  missing, unreadable or refused by the parser leaves the embedded font, with one log line. Tests use the embedded
  font only. Variable fonts draw their default instance (the rasterizer applies no variations): no weight axis, so bold
  is a bold file when there is one and a smeared regular otherwise (`SFNS.ttf`).
- **Layout.** `layout_text(utf8, style, box)` gives positioned glyphs, lines, graphemes and caret stops: one line or
  wrapped, elided with "…" at the end or in the middle (paths keep the file name), bidirectional, `tnum` figures (or
  padded to the widest figure), letter spacing. Carets, `x_of`, `byte_at` and selections work on UTF-8 byte offsets and
  never fall inside a grapheme (CR LF is one line break); a ligature's letters share its width. The spaces a wrap
  swallows keep caret places past the line's end, and a kept indent is never trimmed off its line. With `maxLines`,
  when only line breaks are cut off, the "…" goes at the end. Sizes are in the units of the output: a client
  lays out at its size times the framebuffer's scale and divides the positions by it.
- **Colour spans** (code highlighting) are byte ranges given to the atlas, not to the layout, so colour never changes
  shaping: ligatures stay, and a quad whose letters have different colours is cut between them.
- **`UiTextCache`** keeps layouts by text, style and box, so a list of 100,000 rows shapes the visible ones only.
- **`UiGlyphAtlas`** rasterizes each glyph once per size and third of a pixel (baselines on whole pixels) into pages of
  updatable `UiPainter` textures and returns quads. It adds pages as needed and drops glyphs only in `begin_frame`: a
  glyph with no room is missing from that frame, and the next ones drop the rows out of use, or every glyph when that
  is not enough. It empties itself at most once in 60 frames when the frame after still lacks room, so a frame that
  needs more than all the pages hold stays short of glyphs. It makes its textures again after `device_lost`. Colour emoji are not supported, as in the engine.

The pure editing model of a text field (caret, selection, words, grapheme clusters) is `fa/core/text_edit.h`, shared by
the `TextField` of games and by tools.

## Platform services
Achievements, stats, leaderboards, cloud saves, purchases, the store overlay, rich presence, integrity tokens and ads are
ONE request interface, `fa_services` (`fa/services/platform.h`), so a game is written once and a backend decides what answers. A
request is `(method, args)` and gets one answer, a result or `{code, message, hint}`:
- **The catalog** is the `"platform"` section of factoria.json. `PlatformServices::start` checks every id against it
  and adds the store's own id (`storeId`) before the backend sees the request; a mistake is a teaching error there,
  never inside an SDK.
- **A backend** is a `PlatformBackend`: the fake (`fake_platform.h`, in memory, deterministic, the reference of every
  method), "none" (exported games without a store), or the adapter in `fa_runtime` (`platform_backend.h`) that turns a
  native plugin's `FaBackendDesc` (plugin ABI v2, `fa_plugin.h`) into one. `choose_platform_backend` picks which runs.
- **Answers** may come later and from any thread (`PlatformSink`, a weak handle: an answer after the engine is gone is
  ignored). The game thread takes them once per frame (`Engine` calls `PlatformServices::frame()` and
  `ScriptSystem::dispatch_platform()` first thing), which settles the scripts' Promises and calls `platform.on` listeners.
- **Commands** `platform.state`, `platform.reset`, `platform.respond`, `platform.emit`, `platform.revoke`, `platform.set_fake`
  (`platform_commands.h`, registered by the runtime): `game.platform` of `factoria:test` is a view of them.
- **`http.fetch`** is a method of the same pipeline with a backend slot of its own (`set_http_backend`, next to the store and
  ads backends). `PlatformServices::prepare` checks the URL against the `"network"` hosts of factoria.json
  (`fa/services/network.h`) and shapes the arguments; the runtime's `HttpBackend` (`http_backend.cpp`) hands them to
  an `HttpClient` of `fa_platform` (`fa/platform/http.h`: WinHTTP, `NSURLSession`, libcurl loaded with dlopen, Android's
  `HttpURLConnection` through JNI, the browser's `fetch`; one `http_<platform>` file each). Headless runs and tests ask for
  the fake backend, which never touches the network. A plugin cannot offer the "http" service.
- **`analytics` and `remoteConfig`** are script services in `factoria.js`, not platform services: they call `http.fetch`
  (so the same host check and fake apply) and keep their state in `storage` under the engine's own `factoria.*` keys.
  `fa/services/network.h` parses their `factoria.json` sections (`parse_analytics`, `parse_remote_config`) and `factoria
  validate` checks them. The script system ticks them with the unscaled frame time, and runs `app.suspend` and the quit
  flush (`request_quit` and `close_requested` wait up to 3 seconds for a pending request) through hooks of the prelude.
- **`websocket.connect`** is not a `PlatformServices` request: a connection is a stream of events, so `ScriptHost::websocket_client()`
  hands the script system a `WebSocketClient` of `fa_platform` (`fa/platform/websocket.h`: WinHTTP, Network.framework with the engine's codec,
  libcurl, a socket stream through JNI on Android, the browser's WebSocket; `websocket_<platform>` files, plus the memory client of
  headless runs and tests). The script layer checks the address against the same `network.hosts` list before `connect()`.
  Thread rule: whatever the network does is pushed to the connection's `WebSocketEventQueue` by any thread (an OS callback, a
  reader thread) and drained by the game thread once a frame (`dispatch_platform`), so no OS thread ever touches a script or the
  World. The queue lives in a `std::shared_ptr` that every callback captures; the connection's destructor calls `abandon()` and
  returns without waiting (it runs on the game thread), so a callback that comes late finds the queue ended. A scene change closes
  every connection without events; reconnects with backoff run in `factoria.js` on the engine clock.
Docs: [PLATFORM.md](../PLATFORM.md), [NETWORKING.md](../NETWORKING.md), [ANALYTICS.md](../ANALYTICS.md).

## Draw on demand (tools)
A game runs a frame on every refresh of the display. A tool (the editor) sets `AppDesc::needs_frame` and runs one only
when something asks: the answer (`FrameRequest`: always, work waiting, something moving, a deadline) goes with the
events and wakes into `FramePacer` (`fa/platform/frame_pacer.h`, pure, tested with a fake clock). After an event frames
go on for 4 frames and 0.75 s; a hidden window gets at most one frame each 0.25 s unless work waits
or the tool names another rate (`hiddenSeconds`: the editor's Play mode keeps the game's speed). `app_wake()` (any
thread) signals `LoopWaker` once until the loop takes it, so a thousand wakes are one frame. With `needs_frame` empty
nothing of this runs: `frame_loop::begin_turn` returns at once and a game's loop is as before.

**A still editor draws nothing.** There is no heartbeat: whatever is pending says when it wants its frame, and every
frame has a named cause (`app_frame_cause()`, "<cause>:<who>"; `app_wake_counts()` for who woke a sleeping loop; the
editor's command `editor.frames` returns both). The rules of the editor (`tools/editor/src/frame_policy.h`):

- Work on another thread ends in a wake: its body starts with `AppWakeOnExit wake("<who>")`, so it wakes the loop
  however it ends. While it runs the screen follows its progress 10 times a second.
- Something due at a time asks for that time (`Editor::wake_in`): a toast when it goes away, a debounce when it ends.
  The time is kept by owner (`WakeList`), whoever draws meanwhile, until it comes or the owner cancels or replaces it.
  A caret asks for its own (`toolui::Ui::next_frame`): while a field of the focused window has the keyboard it blinks
  every 0.53 s, and after 10 s without input it stays on, so a window left alone draws nothing.
- The editor's timers take all the time that passed (`frame_step`), so after the computer slept what is due runs once;
  only the scene tools' step (`SceneInput::next`) stops at 2 s.
- A cache is made again after a change or a time, never after a number of frames: a still editor counts none.
- A panel that shows files looks at them when `Editor::files_revision()` changed (the engine's `FileWatcher`), at most
  five times a second (`Editor::files_due`). Without a watcher it asks for a frame at its old interval.
- A preview asks for frames only while the window has the focus (`Editor::keep_previewing`, `preview_in`); what plays
  with sound, the game and a held button keep drawing.
- A log line from another thread and a command queued from one wake the loop; focus, a new appearance and a pointer
  that only crosses the window give 2 frames (`FramePacer::glance`).

**A new poll, job or timer in a tool has to name its wake**: a missed one looks like a frozen window.

The editor's audio device is opened by the first sound, preview or Play and closed after 5 s of silence outside Play
(`EngineConfig::audioIdleCloseSeconds`, `Audio::set_on_demand`): the open happens off the main thread, and a sound asked
for while it opens starts from its beginning. A game keeps its device open as before.

What skipping a frame means per backend (`frame_loop.cpp`, hooks in `sokol_impl*`):

| Window | What a turn without a frame does | What stays on screen | Cost while idle |
|---|---|---|---|
| macOS, Metal | pauses sokol_app's display link (the 60 Hz timer of a covered window); an event, a wake or a timer resumes it, a wake runs a frame at once | the last drawable of the `CAMetalLayer` (none is acquired) | no callback at all |
| Windows, D3D11 | sleeps inside the frame callback (`MsgWaitForMultipleObjectsEx`); not inside the modal move/size loop | the flip-model swapchain's last buffer (no `Present`) | one wake per deadline |
| Linux, GLX | holds back sokol_app's `glXSwapBuffers` and sleeps in `poll` on the X connection and the wake pipe; `Expose` is taken as an event | the front buffer | one wake per deadline |
| Windows D3D12, Vulkan (a GPU device that claimed the window) | as the platform above: the device presents from the frame, which does not run | its last presented image | as above |
| Linux EGL, macOS OpenGL, Android, iOS, web | not supported: a frame every time (`app_draws_on_demand()` is false) | | as before |

The dt of the frame after a sleep is the real time since the last frame, clamped to 0.25 like every dt: a tool that
keeps a clock of its own reads one. Numbers of the editor before and after: [TOOLUI_BASELINE.md](TOOLUI_BASELINE.md).

**What else a tool's window needs** (all off for a game):

- **IME.** `fa/platform/ime.h` has two clients. `ime_tool_attach(sink)` gives the platform's input method to a tool,
  which composes into an `Input` of its own and hears of it through an `InputObserver`; meanwhile the game's `ime_set_*`
  calls are recorded and reach nothing. The editor's text input bridge (`tools/editor/src/text_input_bridge.cpp`) is one
  such client: it turns the method on while a text field has the keyboard (not a password field), places the candidate
  window at the caret, and hands what is composed and committed to the toolkit, whose field draws the pre-edit and keeps
  it when the keyboard goes elsewhere.
- **Appearance and scale.** `AppDesc::watch_appearance` sends `AppEvent::Type::AppearanceChanged` when the window's
  scale factor or the system's light/dark appearance (`app_system_dark_mode()`, `fa/platform/appearance.h`) changes.
  macOS hears of a new scale of the same screen from the window's backing properties; Windows windows are per-monitor
  aware (sokol_app asks for it at run time and takes `WM_DPICHANGED`: no manifest); Linux reads `Xft.dpi` again, once a
  second while frames run. "Reduce motion" is `system_accessibility().reduceMotion`.
- **Cursors.** `app_set_cursor(AppCursor)`: sokol_app's shapes (column and row resize among them), none, and the open and
  closed hand, which the engine draws.

## Secret store
`fa/platform/secret_store.h` keeps per-app keys and monotonic counters in the operating system's store, for what a game must
not be able to forge or roll back from its own files: a save key that mixes in a secret the save folder does not hold, and a
counter that refuses an older save put back. The saves use it (`engine/script/src/script_storage.cpp`: key `save`, info
`factoria.storage.v2`, one counter per `{rollback: true}` key; docs/scripting/SCRIPTING_UI_SCENES.md, "Encrypted saves"); no other
script API reaches it, the rest is C++ for the engine's own features.
- **Keys never leave the store.** `secret_store_derive(appId, name, info)` returns HMAC-SHA256(key, info), never the key, so
  a backend whose key cannot be read (a non-extractable WebCrypto key, an Android Keystore key) computes it itself. The
  key is made the first time (32 bytes from the OS CSPRNG, or a key the system makes) together with the counter of the same
  name at 0, and the same `info` gives the same bytes in every run. `secret_store_counter` reads a counter (nothing when it
  was never made); `secret_store_raise_counter` refuses a lower value (`SecretStoreFailure::Refused`) and changes nothing.
  `secret_store_erase` removes both items of a name and their marks. `secret_store_last_failure()` says why the last call
  on the thread failed (`InvalidArgument`, `Refused`, `Busy`, `Unavailable`, `Damaged`, `SystemError`, `KeyLost`,
  `CounterLost`), so a caller tells a rollback from a locked keyring without reading text.
- **Where.** macOS and iOS: Keychain generic-password items (service = the app id, account `factoria.key.<name>` /
  `factoria.counter.<name>`, `kSecAttrAccessibleAfterFirstUnlock`, never synchronized: an encrypted backup carries them with
  the app's files). Windows: the key as a DPAPI blob (user scope, entropy bound to app id and name) in
  `%LOCALAPPDATA%\<app id>\secret-store\<name>.dpapi`, the counter as a generic credential `FactorIA/<app id>/counter/<name>`
  of the Credential Manager (local machine), so copying the app's folder back does not bring back an older counter. Linux:
  the Secret Service through libsecret loaded with `dlopen` (nothing linked; schema `org.factoria.SecretStore`, attributes
  `app` and `item`, the default keyring). Android: an HMAC-SHA256 key of the Android Keystore per name (alias
  `factoria/<app id>/key/<name>`, StrongBox when the device has it, else the TEE; `hardwareBacked` comes from the key's
  `KeyInfo`), and the counter a file `<name>.counter` in `getNoBackupFilesDir()/<app id>/secret-store/` signed with the
  Keystore key `factoria/<app id>/counter-mac`, so an edited file is `Damaged`; a restore of the whole data folder (root, a
  device backup that holds it) brings back an older counter with a valid signature and is not detected. The JNI calls run
  on any thread (it attaches the ones Java does not know), delete their local references and turn a Java exception into
  `SystemError` with its text. The web: a non-extractable WebCrypto HMAC key per name and the counter as decimal text in
  IndexedDB (database `factoria-secret-store`, store `items`, keys `<app id>/key/<name>`, `/counter/`, `/key-made/`,
  `/counter-made/`). Where the desktop system store does not answer (no libsecret, no D-Bus session, no keyring as in
  Steam Deck's game mode, a Windows session without the Credential Manager): the file fallback, a random key file and a
  counter file readable by the user only (`fs::write_private`, atomic replace; a key file is only ever created) in
  `<app data>/<app id>/secret-store/` (macOS `~/Library/Application Support`, Windows `%LOCALAPPDATA%`, Linux
  `$XDG_DATA_HOME` or `~/.local/share`). It protects nothing against the player, and `secret_store_info()` says so. Android
  and the web have no file fallback: a key made in a file would not be found once the system store answers, so the call
  fails with `Unavailable` instead.
- **Asynchronous stores (the web).** IndexedDB and WebCrypto answer later, so `secret_store_prepare(appId, names, done)`
  loads the counters and marks of `names`, and `secret_store_prepare_derive(appId, derivations, done)` makes the missing
  keys and computes the HMACs ahead; `done` runs on a later frame. The synchronous calls answer from that memory and fail
  with `Unavailable`, naming the function to call, for what was not prepared (and with the reason of the last failed
  prepare: private browsing, storage denied for the site, a page that is not a secure context). A counter raise updates
  memory at once and IndexedDB a moment later (a write keeps the higher of the stored and the new value, so two tabs
  merge); an erase forgets the name in memory at once (a prepare in flight for it then fails with `Busy`). The page keeps
  at most `kSecretStoreMaxPreparedDerivations` (4096) derivations; a prepare past it fails with `InvalidArgument`. On every
  other platform the two prepares only check the names and call `done` before they return.
- **One place per app.** The first item of an app writes `<app data>/<app id>/secret-store/backend` (`keychain` on iOS,
  `keychain-dp` / `keychain-login` on macOS, `dpapi+credman`, `secret-service`, `android-keystore` or `file`) under the
  app's lock, once that item is stored; later calls use that store even when another one is there now, and fail with
  `Unavailable` when it is not reachable, so a key never silently changes (a Linux game whose keys are in the desktop
  keyring fails in a session without it; it does not make new keys in a file). A damaged item (wrong size, not a number, a
  DPAPI blob of another user, a counter file with a bad signature) is `Damaged` and never replaced. The web has one store
  and no record; `secret_store_use_directory` writes none either.
- **Made once, missed when gone.** Every store shows its items to the player (Keychain Access, the Credential Manager,
  Seahorse, KWallet, the browser's site data list a key and a counter with a Remove button; a counter's value is not
  secret), so making an item also leaves a mark next to the record (`<name>.key-made`, `<name>.counter-made`; IndexedDB
  entries on the web). A marked item that is gone is `KeyLost` or `CounterLost`, never a fresh start: no new key that would
  turn every sealed save unreadable, no counter back at 0 that would accept a save put back; a counter missing next to its
  key is `CounterLost` too. A store that answers "not found" for an item it cannot see right now is not taken at its word:
  before a marked item is reported lost, Linux checks whether the default keyring is locked (the player dismissed the
  unlock prompt) and then fails with `Unavailable` ("unlock the keyring"), and a macOS build without the entitlement of an
  app recorded in the data protection keychain gets `Unavailable`, never "absent". The game decides (tell the player,
  start over with `secret_store_erase`). Deleting the items and the app's whole data folder looks like a new install.
- **Android backups.** Keystore keys never leave the device, and the no-backup folder (marks, record, counters) is never
  backed up. The exported player turns Auto Backup off (`android:allowBackup="false"`), but a device-to-device transfer
  (Android 12 and later) still copies the app's other files: on the new device the save files arrive without their key,
  marks and counters, so it looks like a new install, a new key is made, and saves sealed with the old key do not open
  there (no `KeyLost`: nothing on the new device says a key existed). A game either keeps sealed saves out of the transfer
  (an `android:dataExtractionRules` file that excludes their folder) or lives with it: it tells the player that a sealed
  save that does not open came from another device, and starts over or ignores it.
- **Threads and processes.** Every call is synchronous and takes the store's process mutex (the first call probes the
  system store before it, so a slow probe holds up only the callers that need it); key creation and counter updates also
  take an OS lock on `<folder>/lock` (`flock`, `LockFileEx`; the system releases it when a process dies), and the key is
  read again under that lock, so two copies of a game make one key and never lower a counter. A lock held longer than 5 s
  (a safety net) is `Busy`, as is a file another program holds open on Windows. Calls cost milliseconds: at load and save
  time, never per frame or on the editor's UI thread.
- **macOS signing.** The data protection keychain needs an app signed with a `keychain-access-groups` (or
  `com.apple.application-identifier`) entitlement; the store reads the running program's entitlements
  (`SecTaskCopyValueForEntitlement`) and otherwise uses the login keychain (ad hoc, unsigned, and Developer ID builds
  without that entitlement). The record names the keychain that holds the app's first item (where it was found, or where
  it was made), so an old login-keychain item stays readable under its record, and a build that cannot open the recorded
  keychain gets `Unavailable`, never new keys in the other one. macOS ties a login-keychain item to the code signature that made it: a
  Developer ID signature keeps access across updates, an ad hoc one changes with every build, so macOS may ask the player
  to allow access after an update. A sandboxed Mac App Store build reaches the keychain through its team's access group;
  its app data folder is inside its container.
- **Which store a run uses.** `ScriptHost::storage_secret_store_app()` is empty by default (a script test: no store); the
  `Engine` returns `project.id`, so the editor, `factoria run` and `storage.list` use the real OS store under the project's
  id when `FA_SECRET_STORE_DIR` is unset, and a dev machine's saves are sealed for that machine. A local macOS build is ad hoc
  signed, so after a rebuild the Keychain may ask once more (docs/scripting/SCRIPTING_UI_SCENES.md, "Encrypted saves", on your own machine).
  Saves: a v1 file is sealed again as v2 at load and the store counter `sv-migrated` marks the device as moved (a v1 file is
  refused as `rolledBack` after it); a plain `set` never replaces a v2 file or a key with a problem with a v1 one.
- **Tests never touch the real store.** The library never reads the environment. The hosts do: the doctest main of every
  test executable and the `factoria` binary call `secret_store_use_directory` with `FA_SECRET_STORE_DIR` when it is set
  (ctest gives each test its own `<build>/test-cache/secret-store/<test>`, `base_child_env` passes it to child processes;
  a test executable run by hand makes a temporary folder of its own). No player test needs it: an exported player ignores
  the variable and no example uses the store. The platform tests run the file and memory backends and an in-memory system
  store behind the same seam the platform files use (`use_fake_system`: records, marks, `KeyLost`, the file fallback rule);
  the real store runs only with `FA_TEST_REAL_SECRET_STORE=1` (it can show a keychain prompt).

## Localization
Text lives in string tables, `locales/<language>.json`, and the engine shows the player's language (docs:
[LOCALIZATION.md](../LOCALIZATION.md)).
- **Pure logic** is `fa_core` (`fa/core/i18n.h`): BCP 47 tags and best match, CLDR plural rules, `{placeholder}`
  formatting, table parsing with JSON-pointer errors, and `I18n` (current language, fallback chain current -> base ->
  default, warn once per missing key). It reads files through `fa::fs`.
- **The system language** is `fa_platform` (`system_languages()`, one `system_language_<platform>` file each).
- **The pass** is `fa_scene` (`localize_world`, `localize_entity`): it writes `t(key)` into `Text.text`, `Button.text`,
  `Toggle.label`, `Slider.label` and `TextField.placeholder` for components with a `key`, only when the string differs.
  The runtime runs it after every scene load, each frame and on a language change; scripts run it for what they spawn.
- **The engine** (`fa_runtime`, `localization.cpp`) owns the `I18n`: it reads `project.localization`, chooses the start
  language (`choose_start_language`: `EngineConfig::language`, `FA_LANGUAGE`, the system language of a windowed game,
  else the default language), switches language (`ScriptHost::set_language`, the `i18n.change` game event) and registers
  `i18n.state` / `i18n.set_language`. It also hands `project.localization.fallback_fonts_for(language)` to
  `Renderer::set_fallback_fonts` when the renderer starts and at every switch (`apply_fallback_fonts`). Scripts see it as
  the `i18n` object (`ScriptHost::i18n()`).
- **The tools** (`fa_tooling`) check the tables and fonts in `factoria validate` (`validate_localization.cpp`, with
  `FontCoverage` from `fa_render`) and register `i18n.export` / `i18n.import` (`translations.cpp`: CSV and XLIFF 1.2 in
  `translations_formats.cpp`). Both read the tables through the same `read_table` (`localization_tables.cpp`).

## The clock the game can trust
`game.today({ source })` (docs/scripting/SCRIPTING_RENDER_SERVICES.md, "Where the date comes from") has three sources and one rule for tests.
- **The device clocks** are `fa_platform` (`fa/platform/boot_clock.h`: `boot_clock_now()`, `boot_clock_ms()` (the clock without the id, for the per-frame speed check) and `device_clock_reading()`, one
  `boot_clock_<platform>` file each, like `local_date.h` a place where the engine reads the real time). The monotonic clock counts
  the time the device sleeps: Linux and Android `CLOCK_BOOTTIME`, macOS and iOS `mach_continuous_time`, Windows the interrupt time
  read from the kernel's shared page, `KUSER_SHARED_DATA` (up to 15.6 ms; an API hook on `GetTickCount64` does not see it, which is
  why it is not that call; `GetTickCount64` only when the page reads 0), the web `performance.now()` (best effort: a hidden tab may stop it). The boot id names one start of the device:
  `/proc/sys/kernel/random/boot_id` on Linux and Android, `kern.bootsessionuuid` (else `kern.boottime`) on Apple systems.
  Where the system gives none (an Android app that may not read boot_id) and always on Windows (the registry's
  `PrefetchParameters` `BootId` belongs to the prefetcher: it may be absent or stop counting with SysMain off, and a
  stale id would make two boots one; that the interrupt time keeps counting across hibernation is to be checked on a
  Windows machine), `process_session_id()` stands in: random, made once per process, so a run is checked inside and
  every new run is another boot. The web has no id (browsers stop `performance.now()` in sleep, so a page cannot tell
  that from a reload): every read there is "another boot", status `unknown`, and only the last time seen is checked.
- **The guard** is pure logic in `fa_core` (`fa/core/guarded_clock.h`, `guard_clock(anchor, reading)`): the anchor, the tolerance and
  the verdicts `ok`, `unknown`, `wentBack` and `jumped` are specified in that header's comment and in the script docs, and tested
  with invented readings. `ScriptClock` (`engine/script/src/script_clock.cpp`) owns the anchor of a run: it saves it to
  `<user dir>/clock.json` (`fs::write_bytes`, about once a minute, on the first read and on a new boot; a persistent-storage game
  only, a Memory-storage run keeps it in memory; after a failed write it warns once and tries again a minute of trusted
  time later) and reads the device through a function the host installs.
- **The validator source** is `ValidatorTimeSource` in `fa_runtime` (`fa/runtime/validator_clock.h`): `POST /v1/time` through the
  `ValidatorClient`, one request in flight, the answer applied on whatever thread it arrives on under a lock, advanced with the
  monotonic clock, refreshed every `kValidatorTimeRefreshMs` and retried after `kValidatorTimeRetryMs` when it failed.
- **Only a host with a window reads the real clocks** (`EngineConfig::liveClock`, set by the windowed runner and the editor's play
  mode; the validator client for the time is created when `liveClock` is on and `platform.validator.url` is set). Everything else
  (tests, headless, `call`, `mcp`, replays) keeps `EngineConfig::date`: every source answers it with status `ok`. A test moves an
  invented device with `game.advanceClock` / `game.setDate` / `game.rebootClock`; each test starts without one.

## Going back in a running game
The user side is docs/REWIND.md. An `EngineSnapshot` (`fa/runtime/snapshot.h`, `src/snapshot.cpp`) joins the three parts
that already copy themselves (World: `fa/scene/world_snapshot.h`; physics: `fa/physics/snapshot.h`; script heap:
`fa/script/snapshot.h`) with the input, the UI's interaction state, the looping voices (`Audio::capture`) and what
`Engine::Impl` and its systems keep between two fixed steps.

- **A new member is a decision.** `tests/test_snapshot_members.cpp` lists every member of `Engine::Impl` and of the systems
  the loop calls (vehicles, crowds, splines, tile rules, buoyancy, footprints, level geometry, weather audio, UI, audio)
  and fails when one is added: copy it in `EngineSnapshot::Data::take` and `put`, or say there why it is rebuilt (a cache)
  or left. State that steps read and that lives outside the World must be captured: "300 steps after a restore equal the
  first time" (`tests/test_engine_snapshot.cpp`) compares the World and physics hashes at every step.
- **A restore happens whole or not at all:** every refusal is checked before the first part is touched. Order: World,
  physics, scripts, the runtime's own.
- **Between frames or between fixed steps only.** `Engine::simulate_step()` is the body of the loop of `run_frame`. A
  request from a script or from inside a frame waits for `frame_ran` (`PlayRewind`, `src/rewind.cpp`); one that arrives
  while a script steps the game (`game.step` in a test) is refused, since the restore would replace its stack.
- **The ring** (`runtime.rewind`): a capture every `every` steps and the `Input` of every frame between them, bounded by
  seconds and bytes. Going back restores the nearest capture and runs the frames again.
- **`resimulating`** is on while frames run again. It silences what left the game the first time: log lines, one-shot
  voices and music starts (`Audio::set_replaying`), rumble, the platform frame, background loads, drawing, the file watch.
  Requests to the outside need no switch: the script part records what arrived and answers from the record.

## Replication

A server engine's world on its clients: the `Networked` component (`engine/scene`), its wire encoding (`engine/scene`,
`net_codec`) and the session (`engine/runtime/src/net_*.cpp`), which the engine reaches through hooks around the fixed
step. Design and messages: [NETWORK_REPLICATION.md](NETWORK_REPLICATION.md); input, prediction and judging hits in the
past: [NETWORK_PREDICTION.md](NETWORK_PREDICTION.md). Rollback and lockstep, where every machine runs the whole game
and only inputs travel: [NETWORK_MATCH.md](NETWORK_MATCH.md).

## Headless
`HeadlessGpu` creates a window-less device: EGL (Linux; Mesa llvmpipe works
without a GPU), Metal (macOS), D3D11 with WARP fallback (Windows). Used by
`factoria run --headless`, tests, the MCP server and CI.

## Docs: names, sizes and pages
`docs/*.md` is embedded in the binary (not `docs/design/`, `docs/i18n/`, `docs/reference/`, `COMPONENTS.md`) and served by
`docs.list`, `docs.read` and `docs.search` (`tools/common/src/docs.cpp`). A doc's name is its file name without the
folder, lower case, `_` as `-` (`doc_name_from_path`), so two embedded docs must never share a file name, whatever
their folder. Every doc has an entry in the manifest of that file (summary, audience).

A doc over about 60 KB is split into an **entry page** and **pages**:

- The entry page stays `docs/<NAME>.md`, so every link to it and `docs.read <name>` keep working. It says what the doc
  covers, gives the essentials a reader needs first, and has an index of its pages, one line each, linking each by relative
  path: `- [Input](scripting/SCRIPTING_INPUT.md): keys, actions, gamepads.`
- Each page is `docs/<name>/<NAME>_<PART>.md` (folder = the doc's lower-case name; `docs/scripting/SCRIPTING_INPUT.md`
  is the doc `scripting-input`). The file name starts with the doc's name so that the embedded name is unique and flat.
  A design doc does the same under `docs/design/<name>/`.
- The doc's **family** is its entry page plus every embedded doc in that folder. `docs.list` gives a page
  `family` (the entry page's name). `docs.read {name:"scripting", heading:"Input"}` serves a heading that is not in the entry
  page from the page of the family that has it (the result has `page`, `requestedName` and a `note`; two pages with it are an
  error that lists both), so an old reference such as `docs/SCRIPTING.md, "Input"` keeps working. A read of the entry page
  without `heading` has `pages` ([{name,title,bytes,path}]), and a cut read lists them in `contents` too.
- `docs.read` looks for a heading in the entry page and in its pages: an exact title on the entry page wins (the result
  lists `alsoOnPages` when a page has the same title, a longer version); otherwise an exact title on exactly one page wins;
  a partial match in several places, or an exact title on several pages, is an error that lists them all.
- A test (`doc_layout_problems()`, `fs_docs_test.cpp`) fails when two embedded docs share a name, when a page sits in a
  folder without its entry page, when a page's file name does not start with its entry page's (`BIG_`), or when the entry
  page has no Markdown link `[Title](<folder>/<FILE>.md)` to a page. The rules are the same whether the docs come from the
  binary or from the repository; `docs/design/` is not embedded, so its names are not checked for uniqueness, but its
  families are checked for links. A page needs a manifest entry like any doc.

