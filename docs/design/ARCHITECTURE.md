# FactorIA architecture

FactorIA is a 2D/3D game engine designed so that **AI agents can build games
with it reliably** and **anyone (human or AI) can add tools easily**. It targets
Windows, macOS, Linux, iOS and Android from one codebase.

## Pages

The architecture is split by topic (each page stays under 60 KB). This page holds the design principles, the repository
layout, the AI integration, the feedback loop and the testing rules; the rest is in:

- [The world and reflection](ARCHITECTURE_CORE.md): World, entities, components, the hierarchy cache, Reflection.
- [Commands](ARCHITECTURE_COMMANDS.md): the command (tool) system, capabilities.
- [Files and block codecs](ARCHITECTURE_FILES.md): `fa::fs`, the file rules, the file watcher, block codecs, where Windows looks for libraries.
- [Game loop, jobs and loading](ARCHITECTURE_THREADS.md): the game loop, jobs and threads, systems that run as jobs, background loading.
- [Rendering](ARCHITECTURE_RENDERING.md): coordinates and units, rendering, start-up order and the shader cache, textures, bounds (the PostProcess stack and the big worlds have their own pages below).
- [Rendering, the stackable 2D effects](ARCHITECTURE_RENDERING_SPRITEFX.md): `SpriteFx` (M105): the per-frame table texture of the effect rows, what the quads carry, the shader, the padding of the quads, the cap.
- [Rendering, big worlds](ARCHITECTURE_RENDERING_BIGWORLDS.md): the renderer's side of M75: occlusion culling on the CPU and the GPU (depth pyramid), the floating origin, terrain, levels of detail.
- [Rendering, the GPU interface](ARCHITECTURE_RENDERING_GPU.md): `fa::gpu` (M77): Device and CommandList, the handle and threading rules, barriers inside the backends, how sokol maps, RecordingDevice, how to convert an `sg_*` call site.
- [Rendering, GPU-driven drawing](ARCHITECTURE_RENDERING_GPU_DRIVEN.md): indirect draws and dispatches on every backend with compute, and the geometry pool (shared vertex and index pages).
- [Rendering, the D3D12 backend](ARCHITECTURE_RENDERING_D3D12.md): the engine's own Direct3D 12 device (M77): descriptors and heaps, shaders and pipelines, passes, timers, asynchronous reads, the window, its tests.
- [Rendering, the Vulkan backend](ARCHITECTURE_RENDERING_VULKAN.md): the engine's own Vulkan device (M77): loading without a link, memory, barriers, uploads, descriptors, SPIR-V shaders, layouts, pipelines, render passes, the command list, its tests.
- [Rendering, device hooks for vendor SDKs](ARCHITECTURE_RENDERING_HOOKS.md): how Streamline, FidelityFX and XeSS take part (and the low-latency seam, "Low latency (M78)") in making the D3D12 and Vulkan devices and swapchains (M78): extensions, features and queues, wrapped functions and objects, swapchains made or wrapped, present callbacks, degrading without failing.
- [Rendering, the ray tracing seam](ARCHITECTURE_RENDERING_RAYTRACING.md): the acceleration structure calls of `fa::gpu` (M79): inline ray query only, sizes, barriers, the RecordingDevice checks, the `raytracing` supports rows, the settings, the route Metal takes.
- [Rendering, the scene's acceleration structures](ARCHITECTURE_RT_SCENE.md): what the renderer puts in the BLASes and the TLAS each frame (M79-P1s): one BLAS per submesh and its compaction, the instances traced and skipped, the cap, the mask bits, the per-instance record buffer, the floating origin, the tests.
- [Rendering, what a ray hit can read](ARCHITECTURE_RT_SURFACE.md): the texture table of compute kernels (D3D12, Vulkan and Metal argument buffers), and what else a hit reads of its surface (M125).
- [Rendering, the grid of lights in world space](ARCHITECTURE_LIGHT_GRID.md): the lights any point of the world gets (M125), for traced hits: levels and cells, the floating origin, the short list and the random choice with its probability, emissive meshes, the GPU buffers, the costs and limits.
- [Rendering, software rays](ARCHITECTURE_SOFTWARE_RAYS.md): the world a GPU without ray-tracing hardware traces (M126.3): distance fields of meshes, clipmaps of pages round the camera, lit points per voxel, the march, one diffuse gather.
- [Rendering, global illumination](ARCHITECTURE_GLOBAL_ILLUMINATION.md): `SceneSettings.globalIllumination` and the screen-probe gather (M126.4).
- [Rendering, the ray traced effects](ARCHITECTURE_RT_EFFECTS.md): the scaffold every ray traced effect shares (M79-P2a-1): the pass, the bindings of every kernel in each backend, the 400-byte constants, the kernel table and how to add a row, hard shadows and how the lit pass reads them, the fallbacks, the tests.
- [Rendering, ray traced shadows of point, spot and area lights](ARCHITECTURE_RT_SHADOWS.md): which lights are traced (cap 3, sticky slots), the two kernels and the packed image, the denoiser signal, how the lit pass reads it, the maps that are skipped, the fallbacks (M79-P2a-3).
- [Rendering, shadows from hundreds of lights](ARCHITECTURE_RT_MANY_LIGHTS.md): `localShadows` `many` (M125): the reservoirs, the three kernels and their images, temporal and spatial reuse, the denoised light, what the lit pass reads, which draws keep the raster's lights.
- [Rendering, the ray traced translucency](ARCHITECTURE_RT_TRANSLUCENCY.md): refraction through glass and liquids (M79-P3b): the glass instance (mask `0x40`, the 128-byte record), the Snell and Beer-Lambert kernel, the hybrid output, how the refraction copy hands it to the glass shader, the fallbacks, the tests.
- [Rendering, the realtime GI probes updated by rays](ARCHITECTURE_RT_GI.md): `gi = "probes"` (M79-P4a): the inline-ray kernel that updates the probes of the `RealtimeGI` grids, the per-frame budget, the band image and its blend into the atlas, the SH, depth and back-face texels, the front-face sense per backend, the fallbacks, the tests, and what P4b can reuse.
- [Rendering, the path tracer](ARCHITECTURE_RT_PATHTRACER.md): the reference mode (M79-P5a): the unidirectional kernel and its bindings, the accumulation and its reset reasons, how the image is drawn over the main pass, `render.pathTracer`, `render.pathtrace`, the limits, the tests.
- [Rendering, the ray tracing kernels](ARCHITECTURE_RENDERING_RAYTRACING_SHADERS.md): the ray query kernels of M79 (D3D12, Vulkan, Metal): why HLSL through DXC plus a hand-written MSL twin, `factoria setup dxc`, `compile_rt_shaders.sh` and the committed headers, what the Linux and Windows CI jobs check.
- [Rendering on several queues and threads](ARCHITECTURE_RENDERING_QUEUES.md): the shadow views recorded on job threads, the depth pyramid on the async compute queue, the switches and why the picture stays the same (M77-P10d).
- [Rendering from another place](ARCHITECTURE_RENDERING_VIEW.md): the editor's free camera and `game.screenshot`'s `view`: a value handed to the renderer, and the two sets of camera queries.
- [Rendering, the thin G-buffer](ARCHITECTURE_RENDERING_GBUFFER.md): the albedo and material images drawn after the prepass only when something asks (DLSS Ray Reconstruction guides, the debug views albedo and material, M79-P0c): formats, what each draw writes, the request, the tests.
- [Rendering, virtual textures](ARCHITECTURE_RENDERING_VIRTUAL.md): pages and their file, the cache and its atlases, the feedback pass, where the page table is bound and why, what reads the coarse copy (M128).
- [Rendering, the ground texture](ARCHITECTURE_RENDERING_GROUND.md): terrain layers, roads and decals composed into pages.
- [Mesh clusters](ARCHITECTURE_MESH_CLUSTERS.md): a dense mesh cut into small clusters at every level of detail, the invariants that keep every cut closed, the `.fclu` file, its reader and cache, and how they are drawn (M129.2, M129.3a).
- [Rendering, the PostProcess stack](ARCHITECTURE_POSTPROCESS.md): the linear HDR frame, the `PostProcess` data, the effect order and the CPU resolve, the stack's passes, history and the final pass.
- [Rendering, the post-processing effects](ARCHITECTURE_RENDERING_POST.md): the grading and lens effects, radial blur and transient screen effects, outline, ambient occlusion, prepass, depth of field, the MetalFX wrapper and the renderer's MetalFX stage.
- [Rendering, motion vectors and temporal antialiasing](ARCHITECTURE_RENDERING_TEMPORAL.md): the camera jitter, the velocity image and who writes it (meshes, skinned meshes, sprites, particles, the reactive mask), the temporal antialiasing resolve, the texture LOD bias (M76).
- [Rendering, the ray tracing denoiser](ARCHITECTURE_DENOISE.md): the spatio-temporal denoiser of the M79 ray traced signals (shadows, occlusion, diffuse, specular): the guide, temporal and a-trous passes, the history and its reset rules, the budget, the debug views, the tests (M79-P1n).
- [Baked lighting: the CPU lightmap baker](ARCHITECTURE_BAKING.md): the triangle BVH, the path tracer, the lightmap and probe API, the determinism rules.
- [Rendering, the lighting of M73](ARCHITECTURE_RENDERING_LIGHTING.md): the shader files of the mesh program, the texture slots, the feature rows and the new fields.
- [Rendering, the 2D global illumination field](ARCHITECTURE_RENDERING_GI2D.md): the emission, occluder and distance images of a 2D camera, the contract the radiance cascades read ("2D GI field: what P3b reads"), snapping, caps.
- [Rendering, shadows and decals of M73](ARCHITECTURE_SHADOWS_DECALS.md): the shadow atlas, the shadows of point and spot lights, the decals.
- [Rendering, coloured shadows without rays](ARCHITECTURE_SHADOW_TINT.md): the maps of what goes through glass and translucent meshes, the image in the rays' layout, the passes and their limits (M127.2).
- [Volumetric fog and light shafts](ARCHITECTURE_VOLUMETRIC.md): the plan, the march and apply passes, the combination with the analytic fog, the bounds, the stats.
- [Subsurface scattering](ARCHITECTURE_SUBSURFACE.md): the diffusion profile and its fit, the sss draw, the depth-aware blur and add passes, the fallback, the limits.
- [Area lights, the LTC tables](ARCHITECTURE_AREA_LIGHTS.md): the fitted Linearly Transformed Cosines tables, the CPU reference of the polygon integral, `ltc.glsl`.
- [Screen-space effects of the mesh shader](ARCHITECTURE_SCREEN_EFFECTS.md): the screen slot (view 28), the contact shadows' ray march, transmission's refraction atlas and pass split.
- [Reflection probes](ARCHITECTURE_PROBES.md): the octahedral tile, the atlas and its allocator, the capture and filter passes, the time-sliced scheduler, the baked files, what the mesh shader must do.
- [Animation, UI, platform, localization, docs](ARCHITECTURE_RUNTIME.md): animation, UI, platform services, secret store, localization, headless, docs.

## Design principles

1. **Everything an AI needs is text.** Projects, scenes, prefabs and input maps
   are JSON with schemas; gameplay is JavaScript; docs ship inside the binary.
2. **One registration, every surface.** A component is reflected once and is
   then loadable from JSON, editable by commands, scriptable, documented and
   type-checked. A command is registered once and is then an MCP tool, an AI
   tool, a CLI subcommand, an editor console command and a JS function.
3. **AIs must be able to see and test.** Headless deterministic runs, input
   replays, screenshots, JSON state dumps and a JS test runner work without a
   display or GPU drivers beyond Mesa.
4. **Errors teach.** Every error says *where* (file + JSON pointer or line),
   *what*, and *how to fix it* (hint, "did you mean ...?").
5. **The engine learns from its users.** Every game keeps an
   `ENGINE_FEEDBACK.json` where AIs record what the engine lacked and how they
   worked around it; tools aggregate those files to drive engine work.
6. **Builds anywhere, offline.** All dependencies are vendored; CMake is the
   only build tool; one preset per platform.

## Languages and why

| Layer | Language | Why |
|---|---|---|
| Engine runtime, tools | C++20 | Native toolchains on all 5 OSes (MSVC, Xcode, NDK, GCC/Clang), no runtime, huge AI training corpus for engines |
| Gameplay scripts, project tools | JavaScript (QuickJS-ng, ES2023) | The language AIs write best; no compile step (hot reload); `.d.ts` typings for type-checking; interpreter is pure C so it runs on iOS (no JIT allowed) |
| Data | JSON (+ JSON Schema) | Universally readable/writable by AIs, diff-friendly |
| Build | CMake ≥ 3.24 | Generates Ninja / Visual Studio / Xcode; Android Gradle consumes it natively |

## Repository layout

```
engine/            runtime modules (ship inside every game)
  core/            fa_core     types, math, log, json, fs (VFS; sources: the project folder, Android APK assets, a game pack: pack.h), image, reflection, commands, json schema, child processes (process.h), SHA-1/SHA-256 (hash.h), authenticated encryption for files: HMAC, HKDF, ChaCha20-Poly1305, sealed blobs, OS random bytes (crypto.h), crash reports (crash.h), a memory overlay in front of the project's files (fs_overlay.h), UTF-8 decoding and encoding (utf8.h), the editing model of a text field (text_edit.h), MPEG-1 video + MP2 audio decoding (video.h, pl_mpeg), string tables, plural rules and language matching (i18n.h)
  scene/           fa_scene    World (ECS), built-in components, scene/prefab JSON, 2D bounds of visuals (bounds.h), glTF skeletons and clips (skeleton.h) and the Animator system (animation.h), GPU-free model reader for colliders (mesh_geometry.h), the Video system (video.h: plays the Video components from the game clock)
  platform/        fa_platform window/app loop (sokol_app), headless GPU, input + actions, gamepads, the system languages, the system fonts (system_fonts.h)
  render/          fa_render   2D + 3D renderer, text (HarfBuzz shaping, SheenBidi bidi; layout and glyph atlas for tools: text_layout.h, glyph_atlas.h), particles, debug draw, capture, KTX2 textures (Basis Universal transcoder), the picture of Video components
  physics/         fa_physics  Box2D v3 (2D) + simple 3D (spheres, oriented boxes, capsules, convex hulls, static triangle meshes, rigid-body rotation, hinge/ball/fixed joints, character controller, continuous collision, shape casts)
  audio/           fa_audio    mixer with a bus table (built-in plus project buses) with per-bus effects (low-pass, reverb, ducking) and snapshots, wav/ogg/mp3, null device + recording, the sound of Video components; the device callback takes no lock and allocates nothing (lock-free command and return rings, streams decoded on jobs, docs/sound/SOUND_MIXER.md "The audio callback")
  ui/              fa_ui       game UI behaviour: Panel/ScrollList layout, focus + keyboard/gamepad/mouse navigation, widget values, `ui.*` events
  services/        fa_services store and platform services: the `"platform"` catalog, the request dispatcher (`PlatformServices`), the fake and "none" backends, the `platform.*` commands
  script/          fa_script   QuickJS bindings, behaviours, JS tools, test runner, scripts compiled to bytecode for game packs (bytecode.h), the script debugger runtime (debugger.h, docs/design/SCRIPT_DEBUGGER.md)
  runtime/         fa_runtime  Engine (game loop), project file, built-in commands, the command extension hook (command_extension.h); fa/runtime/internal/ is the engine's private state for engine tools (not for games or plugins)
  live/            fa_live     the link of a development player to the computer (protocol fa-live/1, scene patches, the device's side): in `factoria_player_dev` and the tools, never in a shipped player (the configure fails otherwise)
player/            factoria_player — minimal runtime for exported games; it links fa_runtime and never fa_authoring or fa_live (the configure fails otherwise). factoria_player_dev is the same player plus the live link (player/live/, docs/LIVE_EDITS.md)
tools/             developer tools (desktop only)
  authoring/       fa_authoring the commands only developer tools use (the scene file commands `prefab.save` and `scene.format`; `anim.*`, `skin.*` and `bones.*` editing and viewing (`anim.pose`, `anim.filmstrip`, `anim.list`); the vfx review commands `vfx.check`, `vfx.budget`, `vfx.filmstrip`; the `mesh.*` tools including `mesh.save`; `scene.import_ascii` and `scene.ascii_edit`); registered into every Engine by `fa::authoring::install()` (the CLI, editor and tests call it), not in the player
  toolui/          fa_toolui   the tools' own interface: the tree of a window, its layout, input, texts and registry, drawing helpers over render::UiPainter, the theme as data, outline icons; it uses fa_core, fa_platform and fa_render only, never a World or the editor, and players never link it (the configure fails otherwise)
  common/          fa_tooling  scaffolding, validation, ENGINE_FEEDBACK, embedded docs, API export, export (platform settings, icons, exe icon patcher, texture compression with the Basis Universal encoder, atlas packing), setup (one-click install of the JDK, Android SDK, players, CMake), palette lock, AI-content disclosure, the server of the live link (`project.live`: the only listener of the link; loopback unless asked, both sides prove a per-project token, every message authenticated) and putting the development app on a phone, emulator or simulator (`devices.deploy`: export, install, pairing and launch through `adb`, `simctl` and `devicectl`)
  mcp/             fa_mcp      Model Context Protocol server (stdio; loopback HTTP for the editor)
  dap/             fa_dap      Debug Adapter Protocol server of the script debugger (framing, launch validation, DapServer); `factoria dap` runs it
  ai/              fa_ai       AI providers (API keys + Claude Code / Codex CLIs), agent loop, roles; asset providers (images, sounds, 3D models) and the assets.generate_* commands
  editor/          fa_editor   the editor, on fa_toolui, with its AI assistant panel
  cli/             factoria    the single developer binary
  vscode/          the VS Code extension of the script debugger (plain JS, no build step): embedded in fa_tooling and installed by `factoria setup vscode`; it starts `factoria dap` (docs/DEBUGGING.md)
  bench/           fa_bench    the engine's microbenchmarks (ECS queries, hierarchy, physics, render gather, command dispatch, script bridge, audio mix) with a baseline per machine kind (docs/PERFORMANCE.md, "Microbenchmarks")
  fuzz/            fuzz targets of the loaders and decoders (libFuzzer with `FA_FUZZ`, a corpus replay ctest otherwise; docs/design/BUILDING_TESTS.md, "Fuzzing")
  shaders/         compile_shaders.sh: regenerates the engine's shader headers with sokol-shdc; compile_rt_shaders.sh: the ray tracing kernels (DXC)
  feedback-server/ the Cloudflare Worker behind feedback sharing (JavaScript, its own npm tooling; docs/design/FEEDBACK_SHARING.md)
  ci/              docker/: the image of the local Linux CI job (scripts/ci-local.sh)
templates/         project templates used by `factoria new`
skills/            the engine's AI skills (one SKILL.md per folder), baked into the binary (docs/SKILLS.md)
schemas/           JSON Schemas (project, feedback, AI config); scene schema is generated
docs/              documentation in English (embedded into the binary); translations in docs/i18n/<lang>/ (some are behind the English text: each says so at its top)
examples/          sample games (also used as integration tests: the `example_*` ctest tests, run in Release builds)
platforms/         android/ (Gradle), ios/, visionos/ (plist and Swift app), web/ and plugins/ (the store and ads backend plugins) packaging; windows/ (installer script) and linux/ (AppImage files) for the downloads
cmake/             CMake functions, platform selection and toolchain files
scripts/           build, test, CI and packaging scripts for each operating system (docs/design/BUILDING.md)
feedback/          how the feedback of the examples is collected and triaged (the roadmap is kept outside the repository, in `private/` of a maintainer's checkout)
external/          vendored third-party code (do not edit)
```

The tools' own interface is described in [TOOLUI.md](TOOLUI.md) (panels), [TOOLUI_WIDGETS.md](TOOLUI_WIDGETS.md),
[TOOLUI_OVERLAYS.md](TOOLUI_OVERLAYS.md) (menus, lists and dialogs), [TOOLUI_DOCK.md](TOOLUI_DOCK.md) (docked panels),
[TOOLUI_TEXT.md](TOOLUI_TEXT.md) (the text editor), [TOOLUI_PICKERS.md](TOOLUI_PICKERS.md) (colours, gradients, plots) and [TOOLUI_DRAWING.md](TOOLUI_DRAWING.md) (drawing, theme and icons).

Module dependency order (a module may only include modules above it):

```
core -> scene -> platform -> render, physics, audio, ui, services -> script -> runtime -> live -> authoring -> tooling -> mcp, dap, ai -> editor -> cli
```

(`platform` is the OS layer: window, input, gamepads. `services` is the stores' side: achievements, purchases.
`authoring` is the commands of the developer tools: `engine/` ships in every game, `tools/authoring` only in the factoria CLI,
the editor and the servers.)

#### Where a command goes

A command that an exported game's player does not need (it writes project files, bakes or imports assets, edits animations
or levels) goes to `tools/authoring/src/`, not to `engine/runtime/src/`: the player has no code for it, and a game script
cannot see it. The command file registers itself from `register_<area>_commands(Engine&, Engine::Impl&)` (declared in
`tools/authoring/src/authoring_internal.h`, called from `src/authoring.cpp`) and includes
`fa/runtime/internal/engine_impl.h` (`Engine::Impl`; for engine tools only, never a game or plugin). The commands arrive in an
Engine through a process-wide extension list (`fa/runtime/command_extension.h`): `fa::authoring::install()`
(`fa/authoring/authoring.h`) adds the extension, and every `Engine::init` after it runs the extensions right after the built-in
commands and the plugins' commands. A program that creates engines calls `install()` once at start-up (the mains of the
`factoria` binary and of `fa_editor_autotest`; the test executables of every module at or above `fa_authoring` get it from
`cmake/doctest_main.cpp`, the runtime's tests do not). `Engine::runtime_command_names()` is what the player has: the
commands registered before plugins and extensions. The root `CMakeLists.txt` fails the configure when `factoria_player`
reaches `fa_authoring` through any chain of links (`fa_check_not_linked`). When an authoring command shares code with one the
player keeps, the shared part stays in the runtime and is declared in an internal header for the authoring file to use (never
copied): `scene.import_ascii` (authoring, can write a scene file) and `scene.place_ascii` (player, running world only) share
`fa/runtime/internal/ascii_level.h`.

## AI integration

- **External agents** (Claude Code, Codex, any MCP client) connect to
  `factoria mcp --project <dir>` and get every command as a tool, docs as
  resources, and screenshots as images. Users keep using their own Claude /
  ChatGPT subscriptions through those official CLIs. The server and the editor notice when the `factoria` file was replaced
  under them (`fa/tooling/self_update.h`: stat, then the build identity written in the binary; `fa/mcp/update_monitor.h`): the
  server re-executes itself between two messages (POSIX; `docs/MCP.md`, "After an update"), the editor offers a Restart notice
  (`docs/EDITOR.md`, "Updates"), and `engine.update_status` says it.
- **Built-in agent** (`factoria ai`, editor AI panel): providers
  `anthropic` (API key or `ant` CLI profile), `openai-compatible`
  (OpenAI, OpenRouter, Gemini, Groq, Ollama, LM Studio...), and CLI agents
  `claude-code`, `codex`, `generic-cli` (spawned with the FactorIA MCP server
  attached; in the editor, Claude Code attaches the editor's own MCP endpoint,
  so it edits the open scene). API keys live in the user config (`~/.factoria/ai.json`) or env
  vars — never in projects.
- **Roles** (seven; the table is in [AI_PROVIDERS.md](../ai-providers/AI_PROVIDERS_CONFIG.md#roles)): `orchestrator` plans and delegates,
  `worker` implements, `fast` handles small mechanical tasks, `artist` makes the art, `audio` makes sound and music, and
  `artCritic` and `reviewer` are read-only critics of the art and of the game. Defaults: Claude Opus 5.5 (`orchestrator`
  `xhigh`; `artist`, `artCritic` and `reviewer` `high`), Claude Sonnet 5.5 (`worker` and `audio`, `medium`), Claude
  Haiku 5.5 (`fast`, `max`); configurable per role.
  Delegation nests up to `limits.maxAgentDepth` (default 2); a role that fails the same task `limits.escalateAfterFailures`
  times in a row moves to the next stronger model of its provider (`stronger_model`, models.cpp; `AgentSession::run_role`).

## ENGINE_FEEDBACK.json (the improvement loop)

Every project has `ENGINE_FEEDBACK.json` at its root (created by
`factoria new`, required by `factoria validate`). AIs append an entry whenever
the engine lacked something and they had to work around it:

```json
{
  "format": "factoria.feedback/1",
  "project": "space-dodge",
  "engineVersion": "0.1.0",
  "entries": [
    {
      "id": "FB-0001",
      "date": "2026-10-13",
      "reporter": { "kind": "ai", "agent": "claude-code", "model": "claude-sonnet-5-5" },
      "category": "physics",
      "severity": "major",
      "title": "No fluid simulation",
      "missing": "There is no liquid solver, so water cannot flow around bodies and fill a container.",
      "workaround": "scripts/water.js moves sprites to fake a water surface.",
      "workaroundFiles": ["scripts/water.js"],
      "suggestion": "Add a particle-based Fluid2D component.",
      "occurrences": 1,
      "status": "open"
    }
  ]
}
```

- `category`: rendering-2d, rendering-3d, physics, audio, input, ui, scripting,
  scene, assets, animation, tooling, ai-integration, docs, platform,
  performance, networking, other.
- `severity`: blocker, major, minor, nice-to-have.
- `status`: open, fixed-in-engine, wont-fix, duplicate, rejected (with `statusReason` and `statusBy`).

Ways to write it: MCP/AI/CLI command `feedback.report`, `factoria feedback add`,
the editor's Feedback panel, or editing the JSON directly (schema:
`schemas/engine-feedback.schema.json`). Engine developers run
`factoria feedback collect <dirs...>` to merge many projects' files into a
ranked report (similar titles grouped, ranked by count × severity) that
becomes the engine roadmap.

## Testing

- C++ unit tests: doctest, one `fa_test_<module>` per module (`ctest`). The test main (`cmake/doctest_main.cpp`) calls
  `fa::authoring::install()` when the executable sees `fa/authoring/authoring.h` (fa_authoring and every module above it), so
  their engines have the authoring commands; `fa_test_runtime` does not link it and tests what the player has.
- A module whose tests take minutes is split into several ctest entries that `ctest -j` runs at the same time, each
  its own process of the same executable. `fa_test_tooling` is `tooling_1` ... `tooling_8` (label `tooling`):
  `tools/common/CMakeLists.txt` names the heavy test files of the first four, balanced by seconds, and the other four
  share every other file (a quarter each, by name), so a new test file needs no edit. The files are picked with
  `--fa-files=a_test.cpp,b_test.cpp`, `--fa-files-exclude=...` and `--fa-part=2/4` (`cmake/doctest_main.cpp`, every
  doctest executable has them; doctest's own `--source-file` would match the raw `__FILE__`, which has slashes on
  Ninja and backslashes under MSBuild). The ctest entry `tooling_split_check` (`cmake/fa_doctest_split_check.cmake`,
  plain CMake) fails unless the entries together list exactly the test cases of the whole executable, each once.
  `fa_test_runtime` is `runtime_1` ... `runtime_4` (label `runtime`), a quarter of its files each, and `fa_test_render` the same: `fa_add_tests(<module>
  PARTS <n>)` splits any module this way.
  Entries run at the same time, so two test cases never share a fixed name outside their process: temp folders come
  from `fa::fs::make_temp_dir` (they carry the process id) and servers bind port 0. The one shared name is the
  container of `sign.macos`'s sandboxed app in `~/Library/Containers`: that test case takes one of 16 slot ids
  `com.factoria.sandboxprobe0` to `15` with an `flock` on `~/Library/Caches/FactorIA/sandboxprobe-slot<N>.lock` (held
  until it ends, so checkouts running at once never share a container; macOS keeps the empty folder of a container, so
  the ids are slots and not pids). `ctest -L tooling` runs the eight entries and the check.
- Rendering: headless golden images (`engine/render/tests/golden/*.png`, plus the menus and export goldens in
  `tools/cli/tests/golden/`). One golden serves every backend (Metal, D3D11, GL on llvmpipe). A picture matches when its
  mean error, the share of pixels more than 4/255 off and its largest error are all within the limits of
  `engine/core/tests/golden_check.h`. A golden that does not exist FAILS the test; `FA_UPDATE_GOLDENS=1` writes it
  (docs/design/BUILDING_TESTS.md, "Golden images").
- Game tests: `factoria test` runs `tests/*.test.js` headless.
- Examples: each has `example_<name>_validate` and `example_<name>_test` ctest tests, and some also an autoplay and a
  perf budget (label `example`; they run in Release builds, see docs/design/BUILDING.md).
- Determinism: the maths of the simulation and the replay hashes, below.
- Docs: `tools/common/tests/docs_*_test.cpp` check the docs from the checkout, with no git and no network: every relative
  link and anchor resolves, every citation `X.md, "Section"` names a heading (or a bold-lead label) that exists, every doc is
  reachable from README.md, an embedded doc that names a doc outside the binary says so, and no heading repeats in a doc.
  A citation of an entry page is accepted for an embedded doc when one of its pages holds the
  section, because `docs.read` searches the family; it is not accepted for `docs/design/`, which `docs.read` cannot serve.
- Translations: the first line of a translation is `<!-- follows <english path> sha256:<16 hex> -->`, where the hash is the
  first 16 hex digits of the SHA-256 of the English file with its carriage returns removed (a hash needs no history,
  which a shallow CI checkout or a source tarball does not have, and gives the same value on a CRLF checkout). For
  README.md only, the number of the line that starts with `Version x.y` is left out of the hash (the rest of that line
  counts), so a version bump does not make README.es.md stale. A test flags a
  translation whose English original has another hash. To update one, translate the change and write the new hash (the
  test prints it). A translation that is still behind ends the line with ` behind` (`sha256:unknown behind` when it never
  followed a known version) and says so in a visible notice at its top.

### Determinism of the maths

The simulation (everything that changes the state a game, a test or a replay can see) gives the same bits on every
platform, so replays, `game.state_hash`, lockstep play and `factoria test` results do not depend on the machine. The rules:

- **Build flags.** No floating-point contraction (`-ffp-contract=off`, `/fp:precise` on MSVC), so `a * b + c` is never
  fused on arm64 or CPUs with FMA. `+ - * /`, `sqrt`, `floor`, `ceil`, `fmod`, `fabs`, `ldexp` are exact in IEEE 754 and
  are used as they are.
- **No C library transcendentals in the simulation.** `sin`, `cos`, `tan`, `asin`, `acos`, `atan`, `atan2`, `exp`, `exp2`,
  `expm1`, `log`, `log2`, `log10`, `log1p`, `pow`, `sinh`, `cosh`, `tanh`, `asinh`, `acosh`, `atanh`, `cbrt` and `hypot`
  of glibc, Apple's libm, the MSVC CRT and musl (wasm) are each within an ulp of the exact result but round differently.
  `fa/core/det_math.h` has them for `float` (`fa::det::exp(x)`, a frozen API: the float results never change) and for
  `double` (`fa::det::f64::exp(x)`). Both are built only from `+ - * / sqrt` on doubles, and are tested for accuracy against
  the C library (2 ulp for `exp`/`log`, 3 for `sin`/`cos`, up to 6 for `tan`, `atan`, `atan2`, `expm1`, `log1p` and the hyperbolics, a few for `pow` of a large result; `10^n` is the double nearest to the power for `n` from -307 to 308, and `log10` of it is exactly `n`) and against a table of bit patterns
  (`engine/core/tests/test_det_math_f64.cpp`: a platform that rounds differently fails with the input that differs). The
  float functions compute in double and round to float once.
- **Game scripts.** QuickJS's `Math.*` calls the C library, so the engine builds QuickJS with a force-included header
  (`engine/script/quickjs_det/quickjs_det_math.h`, `-include` / `/FI`, C sources only) that redirects those calls to
  `fa::det::f64` through a C++ shim (`quickjs_det_shim.cpp`). There is one QuickJS in the process, so tests, script tools and
  editor scripts get the same `Math`; none keeps the native one. `external/` is untouched. The test
  `engine/script/tests/test_det_math_script.cpp` compares `Math.*` with `f64` bit for bit.
- **The source scan.** `engine/core/tests/test_det_scan.cpp` reads the sources of the simulation and fails on `std::exp`,
  `std::pow`, `std::sin`, `std::cos`, ... and on the unqualified and C forms (`pow(`, `sinf(`), ignoring comments and string
  literals. The file set is explicit, at the top of the test: `kSimulationDirs` (directories, every `.cpp`/`.h` below them),
  `kSimulationFiles` (single files, for simulation code that lives in a directory the scan does not read as a whole) and
  `kExempt` (a file that really needs the C library, with the reason). To cover new simulation code (SpriteAnimator and the
  particle step when they move into the engine's step, M91.1a): put its path (from the repository root, forward slashes) in
  `kSimulationFiles` or its directory in `kSimulationDirs`, run the test, and replace each call it flags with `fa::det::`.
  Rendering, audio, the editor, tools and tests are not scanned: what they compute is never read back by the simulation.
- **Replay hashes.** A replay feeds the exact bits of every number to a hash and compares the first 16 hex digits with a
  value COMMITTED in the repository, on every CI platform. A hash that differs on one platform is a determinism bug of
  that platform; one that differs on all of them is a change of the simulation, and the new value is copied from the log
  (the line `FA_DET_HASH` / `FA_PHYSICS_REPLAY_HASH` of `ctest -V`). The replays: physics 2D and 3D (`test_determinism.cpp`,
  `physics_determinism`), particles and feel (`engine/scene/tests/test_det_replay.cpp`, `det_replay_hashes`), and the scripts'
  `Math` in a seeded loop, 2D and 3D physics bodies and the nav bake and search driven by a script
  (`tools/cli/tests/determinism_probe.js`, expected values in `tools/cli/tests/determinism_expected.txt`;
  `engine/runtime/tests/det_probe_tests.cpp`, `det_probe_hashes`). The Linux, Windows and macOS jobs run all three.
  The script probe also runs on the Android emulator (`scripts/android-smoke.sh`), the iOS simulator
  (`scripts/ios-smoke.sh`) and in headless Chrome for the web export (`scripts/web-smoke.sh`); each prints the line and
  `scripts/det-hash-check.sh` compares it with the expected file. The particle and feel replays are desktop only (a script
  cannot reach them). New scenes for a replay go in `test_det_replay.cpp` or the probe.
- **The watchdog.** A script callback cut by the watchdog (more than 2 s of CPU time) skips the rest of its code at a point that depends
  on the machine, so the run is invalid: `ScriptSystem::watchdog_cut_count()` / `watchdog_cuts()` expose the cuts,
  `run_headless` reports `replayValid: false` and exits 1 (`HeadlessRunOptions::failOnWatchdogCut`, off only for
  `script.trace`), and `factoria test` fails the test that ran with a cut (docs/SCRIPTING.md, "Runtime notes").
