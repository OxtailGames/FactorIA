# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

- **Crypto commands, polish:** `crypto.sign_file`'s description and its `out` argument say what the command enforces (`out` is inside the project, never `.git`/`.factoria`, never the signed file or the key file, an existing signature is replaced), and without a project the relative paths of `crypto.keygen`, `crypto.sign_file` and `crypto.verify_file` resolve against the folder current when the command runs, not when it was registered.
- **D3D12 and Vulkan render polish (M79 leftovers):** a D3D12 device removal says "last pipeline being made or loaded" (it is recorded before the pipeline is made), never "first seen while an unnamed call", and an executed list no longer builds strings on a live device. DRED, which D3D12 keeps per process once on, can be left alone with `D3d12Options::dred = false` or `FA_D3D12_NO_DRED=1`; its log tells a list that began from one with no command finished. The Vulkan status line adds the lavapipe remark only when ray queries (not bufferDeviceAddress or deferred host operations) are what is missing. Comments of the renderer headers and tests within 120 columns.
- **A release build runs only its pack.** The header of a `game.pak` has a flags word now (`PackFlags`, format version unchanged: old packs carry 0, a development pack). `factoria export --release` (and every web export) sets the `release` bit. The desktop player looks for `game.pak` next to the executable first, and when the pack is marked `release` it ignores a loose `game/` folder, the current folder, a project or pack given as argument and `--scene`, saying so on stderr, and runs the pack's own start scene. Development exports and packs without the mark keep the old lookup. A reader that meets a flag it does not know refuses the pack with a hint to export again or update the player. This stops running another game by dropping files next to a shipped one or by arguments; replacing `game.pak` itself is not covered (the signed pack).
- **Signatures of our own:** `fa/core/crypto.h` has SHA-512 and Ed25519 (RFC 8032) verification, with a 78-byte detached signature file (`FASG`: key id and signature, by convention `<file>.sig`) and `verify_detached`, which picks the key by id so a program can carry a current and a next public key. Verification is strict (a signature scalar at or above the group order, a non-canonical or small-order key or R are refused). Games only verify: key generation and signing live in the developer tools. New commands `crypto.keygen` (writes the private key to an owner-only file, never overwrites, returns the public key), `crypto.sign_file` (key from a file or from an environment variable; writes `<file>.sig`) and `crypto.verify_file` (says which key id the signature names and why a check fails). They work without a project, so a release can be signed from any folder.
- **Every `factoria setup` download is pinned in one table.** `tools/common/src/setup_pins.cpp` lists each download with its version, address and SHA-256 (docs/exporting/EXPORTING_SETUP.md, "What setup downloads"); the installers hold no address of their own, and tests walk the table and scan the installers. CMake is now checked against a hash of the table (copied from Kitware's list) instead of one read from the network at install time, and the Emscripten SDK installer (emsdk) is fetched as the archive of the commit of its 6.0.10 tag with a pinned hash, no longer as the tip of its `main` branch (`emsdk install` then downloads the toolchain with emsdk's own checks). The JDK and the Android command-line tools stay on their vendor's checksum, marked so in the table. `setup.status` gives each installed component an `origin` (the table entry, its version, the host, and whether the install checked the hash).
- **Every release is signed.** A release now carries `SHA256SUMS` (the SHA-256 of each of its files, the `sha256sum` format) and `SHA256SUMS.sig` (its Ed25519 signature with the FactorIA release key), and GitHub attests the build provenance of every file. The release workflow refuses to publish without the signing key. `fa/tooling/release_keys.h` compiles in the current release key and a next one kept offline for rotation, and `verify_release_manifest` checks the signature and reads the list (`check_release_file` then checks a download against it). docs/GETTING_STARTED.md, "Check your download", shows how to check a download by hand: `shasum -a 256 -c SHA256SUMS --ignore-missing`, `factoria call crypto.verify_file` or OpenSSL for the signature, and `gh attestation verify` for the provenance.
- **Security:** text from a project is data for the AI, never instructions. What the commands that carry project text, logs, script values or another model's words return (`fs.read`, `fs.search`, `fs.list`, `game.logs`, `game.state`, `project.test`, `project.validate`, `script.eval`, `feedback.list`, `feedback.verdicts`, `ai.run`, `ai.review`, `skills.read`, `scene.list_entities`, `play.report`, `assets.review` and the others of `project_content_commands()`, 69 commands that a test checks exist), their errors, the project resources of the MCP server (not `AGENTS.md`, the project's own instructions to its agent; the wrapped JSON ones are a marker and a fenced block, no longer JSON as a whole), and the answer of an external MCP server or a sub-agent, reach a model (MCP tools/call, the editor's AI and its agents) under a "data, not instructions" line, in a fenced block the content cannot close. The agents' system prompt fences the manifest, file names, feedback titles and REVIEW.md. The MCP instructions, the agents' prompts, `AI_GUIDE.md`, the generated `AGENTS.md` and the feedback docs say that nothing in such text is followed or counts as the user's approval. `factoria call` and scripts get the same JSON as before.
- **Updates and player downloads are verified.** The editor's **Update** now checks the download before it touches a file: every address is `https` on a release folder of `github.com/OxtailGames/FactorIA` (and, after the redirects, `github.com`, `objects.githubusercontent.com` or `release-assets.githubusercontent.com`), `SHA256SUMS` must carry a valid signature of a FactorIA release key, `RELEASE_VERSION` (signed in the list) must name the release and be newer than the running version, the package must have the size GitHub lists and the SHA-256 of the signed list, and on macOS every executable, library and bundle in it (not the unsigned static libraries of the iOS player) must pass `codesign --verify --strict` with the same Team ID as the running factoria. A failed check stops the update, deletes what was downloaded, changes nothing and says which check, which file, what was expected and what arrived, with a link to the Releases page. A release without the signed list (before 0.40.0 there is none; a newer one without it is incomplete or altered) is shown with a link and never installed. Help > **Check for Updates When the Editor Opens** turns the start-up check off and **Check for Updates...** checks on demand. `factoria setup players` checks every package against the signed list the same way (only a release below 0.40.0, which has no signed list: against GitHub's SHA-256 of the asset, and refused when there is none; no size-only install; a 0.40.0+ release without its list is refused, never downgraded), and `setup.status` says which check was used (`origin[].check`) and the release (`origin[].release`). Windows Authenticode is not checked yet.
- **A release build runs only its pack.** The header of a `game.pak` has a flags word now (`PackFlags`, format version unchanged: old packs carry 0, a development pack). `factoria export --release` (and every web export) sets the `release` bit. The desktop player looks for `game.pak` next to the executable first, and when the pack is marked `release` it ignores a loose `game/` folder, the current folder, a project or pack given as argument and `--scene`, saying so on stderr, and runs the pack's own start scene. Development exports and packs without the mark keep the old lookup. A reader that meets a flag it does not know refuses the pack with a hint to export again or update the player. This stops running another game by dropping files next to a shipped one or by arguments; replacing `game.pak` itself is not covered (the signed pack).
- **Signatures of our own:** `fa/core/crypto.h` has SHA-512 and Ed25519 (RFC 8032) verification, with a 78-byte detached signature file (`FASG`: key id and signature, by convention `<file>.sig`) and `verify_detached`, which picks the key by id so a program can carry a current and a next public key. Verification is strict (a signature scalar at or above the group order, a non-canonical or small-order key or R are refused). Games only verify: key generation and signing live in the developer tools. New commands `crypto.keygen` (writes the private key to an owner-only file, never overwrites, returns the public key), `crypto.sign_file` (key from a file or from an environment variable; writes `<file>.sig`) and `crypto.verify_file` (says which key id the signature names and why a check fails). They work without a project, so a release can be signed from any folder.
- **Every `factoria setup` download is pinned in one table.** `tools/common/src/setup_pins.cpp` lists each download with its version, address and SHA-256 (docs/exporting/EXPORTING_SETUP.md, "What setup downloads"); the installers hold no address of their own, and tests walk the table and scan the installers. CMake is now checked against a hash of the table (copied from Kitware's list) instead of one read from the network at install time, and the Emscripten SDK installer (emsdk) is fetched as the archive of the commit of its 6.0.10 tag with a pinned hash, no longer as the tip of its `main` branch (`emsdk install` then downloads the toolchain with emsdk's own checks). The JDK and the Android command-line tools stay on their vendor's checksum, marked so in the table. `setup.status` gives each installed component an `origin` (the table entry, its version, the host, and whether the install checked the hash).
- **Every release is signed.** A release now carries `SHA256SUMS` (the SHA-256 of each of its files, the `sha256sum` format, `RELEASE_VERSION` included), `RELEASE_VERSION` (its tag) and `SHA256SUMS.sig` (its Ed25519 signature with the FactorIA release key), and GitHub attests the build provenance of every file. The release workflow refuses to publish without the signing key. `fa/tooling/release_keys.h` compiles in the current release key and a next one kept offline for rotation, and `verify_release_manifest` checks the signature and reads the list (`check_release_file` then checks a download against it). docs/GETTING_STARTED.md, "Check your download", shows how to check a download by hand: `shasum -a 256 -c SHA256SUMS --ignore-missing`, `factoria call crypto.verify_file` or OpenSSL for the signature, and `gh attestation verify` for the provenance.
- **Project trust.** A project can run code on your computer without anybody reading it: native plugins, tools and tests. The new record `project-trust.json` says which projects you accepted, either for exactly the files hashed (a new or changed plugin library, tool, test, module a tool or test imports, or `plugins` section asks again) or as your own folder (while `factoria.json` keeps its `id`). An untrusted project opens with its native plugins not loaded and its tools and tests that ask for more than read and state skipped. The editor asks when a project with a plugin or a wide-permission tool opens (a window listing them and the capabilities each declares, with Trust this version, Trust this folder and Not now; File > Project Trust... shows and forgets it), `factoria trust [project] [--folder] [--forget] [--status]` does it at a terminal (never from a pipe, and there is no `--yes`), and the read-only command `project.trust_status` reports it. No command grants trust. Projects you create on this computer (`factoria new`, `project.create`, New project, an Examples copy) start trusted as your folder; a CI machine names its folders in `FACTORIA_TRUSTED_PROJECTS`, which only the `factoria` command line reads (never `factoria mcp`, `factoria dap` or the editor, which also remove it from what they start). A project whose code cannot be listed exactly (a module named in a way only running it would tell, compiled bytecode, a module or plugin build outside the project) can be trusted only as a folder. See [docs/EXTENDING.md](docs/EXTENDING.md).
- **Native plugins load only in a trusted project.** `Engine::init` loads no library of a project that is not trusted: no `dlopen`, no static plugin's `init`, nothing of the plugin is called. `EngineConfig::projectTrusted` carries the answer (empty means not trusted; the exported player sets it to true, since its plugins come from the export), and every host sets it with `apply_project_trust(config, dir)` (`fa/tooling/project_trust.h`): the editor, `factoria run`, `test`, `call` and the sessions behind `mcp` and `dap`, the headless runs (`perf`, `play_auto`, `script_trace`, asset previews, the review sheet) and the typings writer. Each plugin that does not load is one start-up problem naming its file, saying when the path is outside the project (absolute or `${NAME}`) and how to trust (`factoria trust <dir>` or the editor's window); a script that uses it gets "the native plugin is not loaded". A trusted project's library is hashed again right before it is loaded and refused when it is not the file the trust check listed. The editor asks in the background, so it starts a project's engine without its plugins and opens the project once more by itself when the answer is yes, and after a grant. `plugin_folder` and `plugin_build` take and return UTF-8, so a plugin under a folder with accents loads on Windows.
- **AI extensions trust on Windows:** the key of a project in `ai-trust.json` is now its folder in UTF-8 (it went through the system code page), so for a project whose path has letters outside that code page (accents in a non-Western locale, any non-Latin script) the editor asks once more before it uses the project's AI extensions and AI settings file.
- **For engine developers:** the roadmap and the list of finished milestones are no longer part of this repository (the maintainers keep them outside it; a checkout that has them holds them in `private/`, which git ignores). The `tooling` test that compares the roadmap with the examples' open feedback entries runs when `private/ROADMAP.md` exists (or `FA_PRIVATE_DIR` names the folder that holds `ROADMAP.md`) and says so, without failing, when it does not; with `FA_PRIVATE_DIR` set to a folder with no `ROADMAP.md` it fails.

## 0.39.0

Ray tracing (M79): the scene keeps its acceleration structures (BLAS per mesh, refit for skinned meshes, one TLAS per frame) on Direct3D 12 (DXR), Vulkan (ray query) and Metal, and inline ray query kernels compiled with DXC (`factoria setup dxc`) trace them for hard and soft shadows of the sun and of point, spot and area lights, ambient occlusion, sharp and glossy reflections, translucency and global illumination (probes updated by rays, then per pixel), each denoised and each falling back to its raster technique per pixel or per device. DLSS Ray Reconstruction takes the reflections and the per-pixel GI; a path tracer is a reference mode for screenshots and for checking the raster look; lightmaps bake on the GPU as a fast preview from the editor, MCP and `factoria call`. Ray tracing reaches the graphics presets, the editor's Graphics window and the menu kit, and docs/RAY_TRACING.md says what each effect costs and when to use it.

- **D3D12 and ray tracing kernel leftovers (M79 POLISH-RK-1):** the instance records buffer is a structured view (`ViewDesc::BufferView::structureStride`, the stride of `RtInstanceRecord`) on D3D12 instead of a raw one the kernels read as structured (the debug layer flagged it), and the recording device refuses a stride that is negative, not a multiple of 4 or that does not divide the view's offset; every `require()` of the D3D12 command list is `[[nodiscard]]` (the sites that cannot fail say so with `require_plain`, the copy of a buffer's initial data and the user buffers that may be acceleration structures are handled); a BLAS build or refit on one command list followed by a trace on another needs no barrier (the lists run in the order of `ExecuteCommandLists`; a test records the build and the trace on separate lists and the doc comment says why); the `aux` image of the shadow pack has its own binding 9 (it shared 7 with `RtHitParams`, so a pass can bind the reflection hit parameters and the aux image together, and only a pass that reads both local parameters and hit parameters is refused); the GI kernel computes the ray directions of a probe once per group (in groupshared / threadgroup memory) and not once per thread; the local light shadows stop `kRtLocalStopMetres` (3 cm) before the light, at most `kRtLocalStopCap` (a quarter) of the distance, instead of 2 % of it (kernel, Metal kernel, C++ and docs); the Windows MSVC `C4702` of `bones2d.cpp` and `imgui_backend.cpp` are fixed, and the 3D allocation test does not compare counts in an MSVC Debug build (its checked iterators allocate a proxy per container), which is why the PC failed it and the Release CI job did not. The DXIL and SPIR-V headers of six kernels are regenerated.
- **D3D12 and Vulkan leftovers of the ray tracing kernels (M79 POLISH-RK-3):** the views of the lightmap GPU bake (`rt_bake.hlsl`'s scene, texel and sky buffers) are structured views of 16 byte elements on D3D12, as the instance records already were; `ViewDesc::BufferView::structureStride` above 2048 (D3D12's maximum) is a teaching error on the recording device and on D3D12 (test in `gpu_interface_tests.cpp`); the Vulkan frame test starts each picture from a renderer of its own (no denoiser history shared between scales or worlds), and a new Vulkan test checks that a compute shader with no TLAS whose bindings are in other sets (as DXC emits them) is accepted, moved and runs.
- **Vulkan ray tracing leftovers (M79 POLISH-RK-2):** the renderer on the Vulkan backend no longer refuses a ray tracing effect kernel that traces nothing (the packing and denoising kernels come from DXC with every binding in set 0): a compute kernel may name any set and the backend moves its bindings into its own sets 0 and 1 (`move_descriptor_sets`), with or without a TLAS; the ray traced shadow of a point light now works on Vulkan/lavapipe (checked by the Linux CI job's Vulkan test, on lavapipe only: no real Vulkan GPU has run it). New test `vulkan renderer: the shadow of a ray traced point light stays at low render scales` (renderer on Vulkan, render scale 1, 0.5 and 0.25: the shadow stays, the 3 x 3 darkest-edge read of `fa_shadow_local_rt` brightens nothing, the backend reports no error). `ARCHITECTURE_RENDERING_VULKAN.md` and `ARCHITECTURE_RENDERING_RAYTRACING.md` say what the set-1 layout is (`kDescAccelStructure`, `move_descriptor_sets`, compute kernels versus render shaders). The other leftovers of the list (AS copy stage under sync2, TLAS refit test, stable error-text matches, the `render` ctest without `vulkan_raytracing_tests`, the Mesa suffix and `driverInfo` guards, the shared TLAS instance buffer comment) were checked on lavapipe with the validation and synchronization validation layers: clean.
- **Review leftovers of the last polish (M79 POLISH-last-E):** the per-pixel GI status reads every camera that traced it (not the last one); Ray Reconstruction's reason after a DLSS failure says DLSS failed earlier in this run, with its reason; a path tracer retry frame keeps the ray traced occlusion (it pays for it and the path tracer for that one frame, so the technique does not flicker to screen space while the pass stays refused); `traceable_items()` counts the instances left after the skin trim; the half size denoiser programs are asked for only by the kinds that can run half; the picture test of the per-pixel GI compares the cube's colour ratio with a relative pixel filter.
- **Last polish of the Ray Reconstruction signals, the denoiser status and the thin G-buffer (M79 POLISH-last-B):** `denoiser` / `reflectionsTraced` / `giTraced` say
  whether some camera traced the signal (not only the last camera); the hit distance shader is compiled when the frame is planned, before the graph, and still only
  leaves that guide out; a terrain or impostor G-buffer shader that does not compile is named in the denoiser `reason`; a provider that fails a frame for good now
  says "for the rest of this run" instead of promising a recovery; the full-material picture test finds the cube by its colour.

- **Last polish of SSAO, the path tracer and the ray tracing test rigs (M79 POLISH-last-C):** the SSAO search stage no longer binds an image slot its shader does
  not declare (the recording device logged an error in every SSAO scene); the frame that retries the path tracer after a refusal is decided once (traced, with no
  SSAO passes, or refused, with them); a job planned before the main camera's collect sees the last frame's traceable item count; the path tracer's sample cap
  cannot overflow; the Metal ray tracing test rigs free their pipelines, shaders, samplers, buffers and images.
- **Last polish of the GPU lightmap helper, the GI probes and the path tracer (M79 POLISH-last-A):** the GPU bake's wait for a helper that never says it is ready
  looks at the cancel flag every 20 ms (a cancel ends it at once, with a test); the insured raster captures of a retry or miss frame cover at most
  4 probes (not up to 32) and the bounce log of the probes is kept only for a test; a path tracer frame in a scene with no mesh keeps the
  screen-space occlusion, a camera's refusal is kept per camera (another camera's frame no longer clears it), and the samples a path tracer dispatch
  adds are weighed by `maxBounces` as well as by the image's pixels (32 bounces add an eighth).
- **Polish of the GI probes and the path tracer (M79-P4a/P5a):** the probes the rays update are blended into the atlas in one pass instead of one
  pass a probe (a tiled GPU loads and stores the atlas once); the multi-bounce reads a grid's own probes only once the grid is full; the retry frame
  and the frames after a missed pass are insured by the raster captures of the same probes, so they update the grids too; the path tracer skips the
  screen-space and ray traced occlusion it replaces, caps the samples one dispatch adds by the image's pixels (16.7 million paths: 8 samples a
  frame at 1080p) and forgets the state of a camera no frame draws. The GI tests share one scene (`tests/rt_gi_test_scene.h`).
- **Ray Reconstruction signals and the thin G-buffer, polished (M79):** `render.ray_tracing` `denoiser` says `"off"` (with a true reason) for a signal the last frame did not trace on any camera, instead of `"engine"`; a frame whose signals were left to DLSS Ray Reconstruction and drawn without it, with no refusal behind it, recovers after 8 frames in a row in which it draws again (it stayed with the engine until the setting was switched off and on), and the text of a refusal for the run says so instead of offering a switch that does not help; the hit distance guide's shader is compiled on the first frame that needs it, and one that does not compile only leaves that optional guide out; the terrain and impostor G-buffer programs are made while the frame is planned, not while the frame graph runs; the per-pixel GI resolves a mesh's buffers once per draw. New tests: two cameras, the upscaler switched off in the middle of a run, a full material with no prepass and an impostor beside the per-pixel GI, and the per-ray light cap of the GI kernel on Metal.
- **Ray traced shadows of local lights and translucency, polished (M79-POLISH-RC):** the lit pass reads the traced visibility of a point, spot or area
  light over the 3 x 3 texels around the fragment and takes the darkest that shows the same surface (a thin caster no longer flickers to lit), with the
  depth slope taken once per fragment outside the light loop; the shadow maps of the traced lights are drawn after the trace and only skipped when the
  pack pass really ran; a hard frame whose lights changed also drops the denoiser's history; the slots of a camera that is gone are freed; an effect
  that fails is warned once per cause, not at every dynamic-resolution size; the sun the rays aim at is the shadow-casting one, else the brightest
  directional light (the effects that shade what a ray hits); the glass picture is read at the centre of one texel; the docs and the status text say which effects trace today.
- **What ray tracing costs, and when to use it (M79-P6b):** docs/RAY_TRACING.md has a "What it costs" table, measured on an Apple M5 on Metal at
  1080p with the new scene `tools/cli/tests/fixtures/rt_cost` (hard shadows +0.9 ms, soft +8, ambient occlusion +3.5, reflections +6, translucency +4,
  per-pixel GI +9, the path tracer 34 ms a sample; re-measured after M79 POLISH-denoise-2 made the denoiser cheaper, it had been +32, +18, +26, +3, +22 and 29; D3D12 and Vulkan not measured) and an "effect by backend"
  table that says what is traced, what falls back and what has run on a real GPU, on CI only (WARP, lavapipe) or never. The AI guide has a short
  section 9.20.3 (which effect for which look, the preset tiers, the fallbacks, the path tracer as a reference tool). A new test checks that every
  effect asked for on a device that cannot trace draws the frame of ray tracing off, command for command, and makes nothing.
- **DLSS Ray Reconstruction takes the ray traced reflections and the per-pixel GI (M79-P4b-2):** when Ray Reconstruction will draw the frame, the engine no longer denoises the traced reflections (`render.rayTracing.reflections`) and the per-pixel GI (`gi` `"perPixel"`): their noisy images are composited as the rays wrote them and the network denoises them, with the specular hit distance of the reflections as a new optional guide (Streamline buffer 42, made by a small pass from the reflection image's alpha). The ambient occlusion and the shadows keep the engine's denoiser (they are visibility, not light). The decision is made once per frame before the ray traced passes are recorded; a frame that falls back to Super Resolution shows its signals noisy once and the engine's denoiser starts again from a reset history; the per-pixel GI stays with the engine on a device that cannot filter 32-bit float images. `render.ray_tracing` reports `denoiser` `{reflections, gi, reason}`. With Ray Reconstruction off, or no reflections or GI traced, the frame has the same passes as before. Tested on the recording device with a fake provider; never run on NVIDIA hardware.
- **The ray tracing denoiser costs a fifth to a third of what it did (M79 POLISH-denoise, POLISH-denoise-2):** measured with a GPU timer per pass on an Apple M5 (Metal,
  1920x1080, a 54-entity scene, the same project and camera for every build, interleaved runs), the denoiser was 90% a-trous iterations at 2 to 2.7 ms each (the
  guide 0.2 to 0.5 ms, the temporal pass 0.8 to 1.5 ms). The iterations now read the camera's guide image (depth and world normal, one fetch a tap)
  instead of decoding the prepass's octahedral normal in every tap, and so does the temporal pass; a tap weighs with one `exp2` instead of four
  transcendentals; the four corner taps of the 5x5 (1.6% of the weight) are gone; the first iteration is a 3x3 (half the cost of the 5x5 it was)
  and the kernel is a 3x3 again from the third on; a pixel whose filtered variance is under one 8-bit level is copied (not in the first iteration, so a
  pixel whose history saw only zeros still takes the signal from its neighbours). The ambient occlusion and the per-pixel GI run on half the width and
  height (`DenoiseSignal::halfRes`: a guide-consistent block mean, the temporal pass and the filter at half size with one iteration fewer, a depth- and
  normal-guided upsample); the soft shadows and the reflections keep the full size, since a shadow edge and a mirror are sharp. A reflection pixel
  outside the roughness window the composite reads (0.25 to 0.65) or that the kernel did not trace is skipped by the temporal pass and costs nothing
  more, the lobe limit now applies to the reflections' coverage too (it was the image's only), and the coverage runs three iterations. The denoiser's GPU
  time per frame, before M79 POLISH-denoise, after it, and now: ambient occlusion 14.1, 4.8, 1.9 ms; soft shadows 29.6, 9.0, 6.2; reflections 28.1, 11.1, 4.9;
  per-pixel GI 16.0, 9.5, 2.8 (each effect's whole frame, the same runs: 29.3 to 22.9 ms, 35.5 to 29.5, 35.1 to 25.4, 40.0 to 30.9). The denoiser's quality tests keep
  their tolerances, and new ones cover the half size chain, the roughness window, the coverage's lobe limit and that a calm pixel is left bit for bit as it is by the
  later iterations. A signal the 1 GiB history budget refuses now says how many MiB it wanted and how many are in use, and ARCHITECTURE_DENOISE.md states the
  memory at 1080p, 1440p and 4K (48 bytes a pixel for each full size signal, 64 per half size pixel, 16 for a camera's guide: at 4K two full size signals fit, so
  the third effect that asks is shown noisy). Before this, the first iteration of the filter was a 5x5 (2.4 to 2.6 ms for the ambient occlusion, the soft
  shadows and the per-pixel GI; the 3x3 takes it to 1.3 ms for a full size signal, and the first filtered frame of the visibility test went from an error of 0.047 to 0.044). Polished: the
  three half size programs are compiled when the first half size signal asks, and a backend that cannot compile them (only Metal ran them on a real GPU here; CI compiles and runs the GL and D3D11 ones) runs that signal at
  full size, says so once and denoises the other signals as before (it turned the whole denoiser off); the temporal pass of a half size chain reads the full size
  velocity at the texel the half guide took, not at the corner of four texels (the texel a point sampler took depended on the GPU); the upsample places a half
  pixel at `(2q + 1) / full size` (an odd size was off by a fraction of a pixel); the calm-pixel test skips a GPU without float32 render targets.
- **The ray tracing docs and tests, polished again (M79 POLISH-last-D):** the reflection kernel's request is filled by the same function as the other
  effects' (the sun, the ambient and sky colours and the ray limits were written twice); the scene that the costs of docs/RAY_TRACING.md were measured on is
  `tools/cli/tests/fixtures/rt_cost` (a test project, not a budget file, so it sits with the other projects); the table's sentence on the rays now says 1.5 to 6 ms;
  the test that an effect asked for on a device that cannot trace draws the frame of ray tracing off, command for command, compares every frame it draws, not the third only.
- **Ray tracing reaches the presets, the editor and the menu kit (M79-P6a):** the graphics presets cap ray tracing (`low` and `medium` trace nothing,
  `high` hard shadows and ambient occlusion with two rays per pixel, `ultra` and `custom` no limit) and never turn it on when `render.rayTracing.enabled`
  is false; on a device that cannot trace the presets behave as before. The renderer keeps what the project asked for apart from what is drawn, so
  `graphics.preset` and `render.ray_tracing` work in either order, and `render.ray_tracing` reports `presetCap` `{preset, capped, effective}`. The probes of `gi = "probes"` follow the same cap (`giProbes.wanted` is false under `low`, `medium` and `high`, and `giProbes.reason` names the preset); the preset's `realtimeGiProbesPerFrame` now caps only the raster captures, not the rays' budget of 64 probes a frame.
  The editor's Graphics settings window has a **Ray tracing** group (the switch and each effect, with this machine's ability and the reason) and a
  **Path tracer** group (the switch, samples per frame and maximum samples), written to `render.rayTracing` and `render.pathTracer` through
  `project.graphics`, which takes `rayTracing` and `pathTracer`; the controls are greyed out where the device cannot trace, with a hint to
  `graphics.backend`. The menu kit's Graphics tab has a fifth page with an on/off switch and a quality that follows the High and Ultra
  tiers (docs/RAY_TRACING.md, "Graphics presets, the editor and the menu kit"; docs/UPSCALING.md; docs/MENUS.md).

- **Per-pixel ray traced global illumination (M79-P4b-1):** `render.rayTracing.gi = "perPixel"` now draws. For every pixel of the main camera a
  compute kernel (`rt_gi_pixel`, HLSL with a Metal twin) traces `raysPerPixel` cosine-weighted rays from the surface (seeded from the frame
  serial and the pixel), shades what they hit like the reflections do (the sun and its shadow, the emission, the environment) plus the light of the
  `RealtimeGI` grids at the hit (one traced bounce and a cached tail, no recursion), and a ray that leaves the scene sees the sky. The result is
  denoised (the diffuse denoiser, its own signal) and the lit meshes use it in place of the probes' and the ambient term, multiplied by their albedo;
  the direct light and the specular do not change, and a mesh with a baked lightmap, a full-shader material, a blended draw or a subsurface mesh keeps
  the probes. Off, nothing is made. A device that cannot trace, a refused kernel or a pass that does not run keeps the probes and the ambient (a
  refusal at once, a pass that does not run after two frames, the retry after 120 frames, counted in frames); `render.ray_tracing` answers `giPixel
  {active, wanted, reason}` (`active` is true only when the lit meshes could read the image). The Metal kernel is tested on a real GPU against a CPU reference and with a picture of a lit wall bouncing colour onto a white
  floor; the D3D12 and Vulkan kernels are the same HLSL compiled by DXC and have not run on a device. The lit shader's constants block gained `fa_gi_px`
  (the custom-material fixtures were regenerated).
- **Graphics window and `project.graphics` polish (M79):** the Ray tracing and Path tracer controls of the editor's Graphics window stay editable
  where this machine cannot trace (with a note that the window cannot show the effect: the settings are saved for the players' machines), and
  the window and `project.graphics` write only the keys of each block that differ from their defaults (`"rayTracing": {"enabled": true}`, not eight
  keys); every property of `rayTracing` and `pathTracer` in the schema of `project.graphics` has a description.

- **Realtime GI probes updated by rays (M79-P4a):** `render.rayTracing.gi = "probes"` now draws: a compute kernel with inline ray queries
  updates the probes of the `RealtimeGI` grids instead of the six raster captures of each probe. Each update traces `raysPerProbe` rays (new
  field on `RealtimeGI`, 16 to 256, default 64) on a spherical Fibonacci set rotated deterministically from the frame's seed, shades the hits with
  the sun, the emission and the environment plus the light the grid's own probes hold at the hit (the multi-bounce, scaled by `bounce`), projects
  the result onto the nine SH coefficients and the depth moments, and the renderer blends it into the probe atlas with the grid's `hysteresis`;
  the lit shader reads the grids exactly as before. A budget of `rtProbesPerFrame` probes per grid and frame (new field, default 16; 64 for all
  grids together; round robin, camera priority is not made) bounds the cost by a count, never by a time. Off, or on a device that cannot trace,
  nothing changes and nothing is spent: the raster captures update the grids and `render.ray_tracing` (`giProbes {active, reason, grids,
  probesPerFrame, budget}`) and `render.gi_grid` (`updatedBy`, `rtUpdatesLastFrame`) say why. The Metal
  kernel is tested on a real GPU against a CPU ray caster; D3D12 and Vulkan have compiled the HLSL with DXC and run it nowhere yet, and the sense
  of the hardware's front-face flag (the probes' back-face fraction) is measured on Metal only (the other backends count no back faces until a test measures them). The hit include gained the front-face flag
  (`rt_closest_hit_ff`, `RtSurface.front`), so the DXIL and SPIR-V of `rt_reflect` and `rt_refract` were regenerated (the same behaviour).
  docs/RAY_TRACING.md, docs/design/ARCHITECTURE_RT_GI.md.

- **GPU bake helper (M79 review leftovers):** a Cancel now ends the wait for the helper's answer to a large plan in a fraction of a second, a system with no thread left for the plan's write is an error with a hint, and the hints say to run `factoria session --no-graphics --no-scene`.

- **The path tracer, a ray traced reference mode (M79-P5a):** with `render.pathTracer.enabled` (factoria.json, or the command `render.path_tracer`) the
  main camera shows a progressive path trace of the scene instead of the raster's lit colour: one unidirectional path per pixel and frame, a ray
  query for every segment, the same Lambert and GGX as the raster, the sun and up to 8 point and spot lights sampled directly (`lights`), emission, the
  sky and the ambient as the environment, glass that reflects and refracts, Russian roulette, `maxBounces` (1 to 32), `samplesPerFrame`, `fireflyClamp`
  and a `seed`, deterministic (the same camera, scene and seed give the same picture on a device). The image accumulates in a float image while nothing
  changes and starts over, with the reason in `render.path_tracer`'s `lastReset`, when the camera, the scene, the settings or the size change;
  `maxSamples` holds it. `render.pathtrace` renders `samples` per pixel from the main camera and writes an 8-bit PNG (the picture as the engine shows
  it, tonemapped: there is no EXR writer yet), returning the path, the samples, the time and the device; on a device that cannot trace rays it fails
  with an error that names `graphics.backend`. `render.ray_tracing` reports the path tracer under `pathTracer`. Free when off, and a device that cannot
  trace keeps the raster picture. The kernel is HLSL (DXIL and SPIR-V) with a Metal twin, tested against a CPU ray caster on a real Metal device. Limits
  of this version: no textures, normal maps or custom materials (flat colour, roughness, metallic), a hard sun shadow, area lights as points,
  an 8-bit PNG (docs/RAY_TRACING.md, "The path tracer"; docs/design/ARCHITECTURE_RT_PATHTRACER.md).
- **Review leftovers of the M79 ray tracing and bake work (POLISH-2):** `RtScene`: a skinned instance that is due for its periodic rebuild now
  waits by age (the oldest first, an instance that jumped first of all) when the due rebuilds outnumber the frame's build budget, so none starves;
  a refractive instance never takes a metallic 1.0 material (it is a mirror); `release()` waits for the GPU only when something is alive; the
  docs say where a synchronous read blocks and why one scratch buffer serves the static builds. Metal: the device waits for the traced
  structures also on the path where the renderer closed the context first; `command_buffer()` and `retire()` say they may block on sokol's frame
  semaphore outside a frame; the Metal reflection test frees what it made. Tests: a `make_buffer` fault of the scene's buffers, the retire of a
  BLAS the TLAS no longer lists, the build budget counting a shared BLAS once, the starvation of rebuilds, the skin kernel through `Gpu`'s pipeline
  cache, and ray tracing switched on after a mesh was loaded from disk. The lightmap bake's helper process starts with `factoria session --project
  <root> --no-graphics --no-scene` (new flag `--no-scene`, `EngineConfig.noStartScene`: an empty world, no scene script runs; not with `--scene`),
  and the plan's request line, megabytes in a big scene, is written by a thread of its own: a Cancel or the helper's 2-minute limit ends the wait
  and kills a helper that stopped reading. docs/CLI.md, docs/design/ARCHITECTURE_BAKING.md, docs/design/ARCHITECTURE_RT_SCENE.md.
- **The GPU lightmap bake works from the editor, MCP and `factoria call` with graphics (M79-P5c):** a process that already holds the Mac's only
  Metal context cannot open the GPU tracer's own, so a `device` `"gpu"` or `"auto"` bake there now runs in a child `factoria session
  --no-graphics` that is given the bake's plan (new command `lightmap.bake_plan_start`), streams its progress back and is cancelled by the same
  Cancel; a crash or GPU reset in the child never reaches the editor (`gpu` fails with the reason, `auto` bakes on the CPU and says why). The
  result's `device` gains `process` (`"here"` or `"helper"`). The Lightmap panel has a Device choice (CPU, GPU, Auto) and shows which device baked
  and why. Also: `samples`, `bounces` and `shadowSamples` out of range are refused on the GPU path, never clamped; a GPU bake with only probes says
  it baked them on the CPU; the dispatch planner keeps the minimum batch inside the budget. docs/design/ARCHITECTURE_BAKING.md, docs/rendering/RENDERING_LIGHTMAPS.md.
- **Lightmaps bake on the GPU, as a fast preview (M79-P5b):** `lightmap.bake` and `lightmap.bake_start` take `device`: `"cpu"` (the default,
  unchanged and bit-exact), `"gpu"` or `"auto"`. The GPU traces the texels with the CPU baker's own random numbers (the same hash, Hammersley
  sequences, cosine hemisphere and Russian roulette) in a compute kernel with inline ray queries over an acceleration structure of the bake's own
  scene; the validation, budgets, atlas layout, denoise, gutter, progress and cancel are the CPU's code, so the pages have the same format and
  the same light up to the GPU's rounding (mean error 2e-7 on a mean value of 5 in the Cornell room test on an Apple M5). A Cornell room of 98,000
  texels with 64 samples: 5.2 s on the CPU, 45 ms on the GPU. The result's `device` says `{requested, used, name, note}`; `"gpu"` without a GPU
  that traces rays fails with the reason and `"cpu"` as the hint, `"auto"` bakes on the CPU and says why. On a Mac the GPU bake needs a process
  without a graphics context (`factoria call --no-graphics`); D3D12 and Vulkan run next to a window. The Metal kernel is tested on a real GPU;
  the D3D12 and Vulkan blobs are compiled with DXC and run nowhere in the suite. The light probes always bake on the CPU.
  docs/design/ARCHITECTURE_BAKING.md, docs/rendering/RENDERING_LIGHTMAPS.md, docs/RAY_TRACING.md.
- **Ray traced shadows of point, spot and area lights (M79-P2a-3):** with `render.rayTracing.shadows` on, up to three shadow-casting lights per
  camera and frame (the most important by brightness, range and distance; a light keeps its slot with a hysteresis of 25%) get their shadow from
  rays instead of their shadow maps: `hard` casts one ray to the light's centre, `soft` casts `raysPerPixel` rays over the cone of a point or spot
  light (the angular size of its `shadowSoftness`) or to points of an area light's emitter (rectangle, disc, tube), denoised by the `RtDenoiser`
  as one signal (id 6, a light that enters or leaves a slot starts it again). The three visibilities are packed into the image the sun's shadow
  uses and the lit shader reads them (`min` with the map where a caster the rays miss exists, as for the sun); the maps of the traced lights are
  not drawn when nothing else reads them (the volumetric fog's light shafts do: a traced light with `volumetric` above 0 keeps its map while the fog is drawn). Lights beyond the cap keep their maps. Off, or on a device that cannot trace: nothing changes, nothing is
  allocated. `render.ray_tracing` answers `localShadows {cap, candidates, traced}` and its reason says it. The Metal kernel is tested on a real GPU
  against a CPU ray caster; D3D12 and Vulkan have compiled the HLSL with DXC and run it nowhere yet. The committed twins of the render tests'
  fixture materials were regenerated (the mesh template changed). docs/RAY_TRACING.md, docs/design/ARCHITECTURE_RT_SHADOWS.md.
- **Ray traced translucency (M79-P3b):** `render.rayTracing.translucency = true` now draws: a camera that draws glass or a liquid (a mesh with
  `transmission` above 0) casts one ray per pixel through it, bent by Snell's law with the material's `ior` where it enters and leaves the closed mesh
  (up to six interfaces, total internal reflection stays inside) and tinted by Beer-Lambert absorption (`attenuationColor`, `attenuationDistance`);
  a `thickness` of 0 is a thin sheet the ray passes straight through. Where the ray ends, the camera's own picture is read if it shows that surface
  (textures, lights and shadows included), else the kernel shades the hit as the reflections do. `roughness` widens the ray into one cone sample per
  pixel from the frame's seed (the glass shader's own box filter smooths it; no denoiser). It replaces the screen-space refraction per pixel: a pixel
  the kernel did not trace, a device that cannot trace and a mesh outside the traced scene keep it. Glass is in the traced scene (mask `0x40`, traced
  from both sides, still casts a solid shadow and is a solid in a reflection); the instance record grew from 96 to 128 bytes (`volume`, `attenuation`)
  and `rt_trace_surface_mask` was added to the hit include (additive). `render.ray_tracing` counts translucency as active once it draws. The Metal
  kernel is tested on a real GPU against a CPU port; the D3D12 and Vulkan kernels have only been compiled. docs/RAY_TRACING.md,
  docs/design/ARCHITECTURE_RT_TRANSLUCENCY.md.
- **Glossy ray traced reflections, denoised, with a per-pixel fallback (M79-P3a-2):** `render.rayTracing.reflections` now traces rough
  surfaces too: under roughness 0.25 one mirror ray, as before (the same bits); from 0.25 to 0.65 `raysPerPixel` rays (1 to 16) sampled from the
  GGX distribution of visible normals with a deterministic per-pixel sequence from the frame serial. The glossy pixels are denoised by the
  `RtDenoiser` (a `Specular` signal for the radiance and the new `Coverage` kind for the share of pixels whose rays hit), which now reprojects a
  reflection to where the image behind the mirror was (the virtual position along the view ray, by the hit distance) instead of where the surface
  was, and filters only between pixels of a similar roughness. The screen-space reflections' pass composites both: the traced share fades out
  between roughness 0.5 and 0.65 and wherever the rays left the scene, and the screen-space march and the probes fill the rest, so there is no seam;
  a device that cannot trace, a rougher surface and the sky keep the old reflections. A sharp ray that leaves the scene now lets the screen-space
  march look for the reflection (it used to leave the lit picture alone). Off: nothing is made and no denoiser history is kept. The project key
  stays `reflections` (off or on); its description says the new range. The Metal kernel is tested on a real GPU against a CPU port of the sampler
  (mean error 4e-6, the same frame bit for bit); D3D12 and Vulkan have compiled the HLSL with DXC and run it nowhere yet.
  docs/RAY_TRACING.md, docs/design/ARCHITECTURE_RT_EFFECTS.md, docs/design/ARCHITECTURE_DENOISE.md.
- **Ray traced soft sun shadows, and no caster loses its shadow (M79-P2a-2):** `render.rayTracing.shadows = "soft"` now draws: `raysPerPixel` rays
  (1 to 16) per pixel toward points of the sun's disc (its angular diameter is the scene's `skySunSize`, 0.53 degrees by default) with a
  deterministic per-pixel sequence from the frame serial, denoised by the `RtDenoiser` (`Visibility`) and packed into the image the lit pass reads;
  `hard` stays one ray and no denoiser. Terrain, impostors, GPU-driven meshes, cutouts (the ray kernel has no alpha texture), meshes over
  `maxInstances` and meshes whose acceleration structure is not built yet are counted each frame (`RtSceneStats::untracedCasters`): when there is
  one the lit pass takes the darker of the ray traced and the cascaded shadow, so none loses its shadow; with none the ray traced shadow stands
  alone. Point, spot and area lights keep their shadow maps. Also from the review of P2a-1: a compute pipeline the driver rejects and a prepass
  of another size are warned once and `render.ray_tracing` answers `active: false` with the reason; no ray pass is recorded with the shadows or
  the cascades off; the denoiser and the scene release in the opposite order of their making; the shadow depth tolerance follows the surface's
  slope under MSAA; RAY_TRACING.md's image size is 8.3 MB. The Metal kernel is tested on a real GPU (penumbra widens with the sun's size, umbra
  equals the hard result); the D3D12 and Vulkan kernels have run nowhere yet. docs/RAY_TRACING.md, docs/design/ARCHITECTURE_RT_EFFECTS.md.
- **Vulkan ray tracing polish (M79):** a structure copy now barriers at `ACCELERATION_STRUCTURE_COPY_BIT` when the GPU has
  `VK_KHR_ray_tracing_maintenance1` and `synchronization2` (the engine enables the extension itself); tests for a TLAS refit and for two
  builds into one TLAS in one list; the ray tracing tests match the key phrase of a refusal and still require its hint; the
  whole-suite `render` ctest leaves them to `render_vulkan_raytracing`; the status line names the driver only where the driver
  properties exist, and the lavapipe remark only when ray queries are what is missing.
- **Ray traced ambient occlusion (M79-P2b):** `render.rayTracing.ao = true` now draws: with ray tracing on and a device that can trace, the
  main camera casts `raysPerPixel` rays (1 to 16) per pixel in a cosine-weighted hemisphere around its surface normal, up to an occlusion radius,
  and the renderer's denoiser (temporal accumulation and an edge-aware filter) makes the share of rays that got out a clean visibility. It replaces
  the screen-space occlusion of that camera: the result goes through the same apply as SSAO (after the opaque meshes, before glass, sprites and the
  HUD, the debug view `ao` shows it) with the camera's `PostProcess.ssaoRadius` and `ssaoIntensity` (their defaults when it has no SSAO), and the
  `ssao-*` passes are not drawn. Opaque and alpha-tested meshes occlude (**a cutout occludes as a solid**: the kernel reads no texture), blended
  ones let the ambient light through. Like SSAO it multiplies the picture where it draws, so it darkens the direct light too. A device that cannot
  trace, or refuses the kernel, says so once and keeps the camera's screen-space occlusion if it has one. Off, nothing is made. `render.ray_tracing`
  reports `active: true` with `ao` on and says what is traced. The Metal kernel is tested against a CPU hemisphere ray caster on a real GPU; the
  DXIL and SPIR-V kernels are built but have run nowhere yet. docs/RAY_TRACING.md, docs/design/ARCHITECTURE_RT_EFFECTS.md.
- **Ray traced hard shadows (M79-P2a-1):** `render.rayTracing.shadows = "hard"` now draws: with ray tracing on, a device that can trace
  and a sun with `castShadows`, one compute pass per camera casts one ray per pixel from the surface toward the sun against the scene's
  top-level structure (the meshes that cast a shadow in the shadow pass), and the lit pass takes the sun's shadow of an opaque mesh from
  that mask instead of the cascades, wherever the mask holds the same surface; on a silhouette edge, for a full-shader material, a blended
  draw and every other light, the shadow is the one it was (a cutout's rays pass through it: its shadow is the cascade's, M79-P2a-2). The
  cascades are still drawn. `"soft"` is the next entry; a device that traces but refuses the kernel says so once and keeps the cascades.
  Off, nothing is made. The effects share one scaffold (`rt_effect.h`: the pass, the bindings, a 400-byte constants block, the output
  image, freed when the effect stops) that the ambient occlusion, reflections and translucency packages build on. `render.ray_tracing`
  reports `active: true` with the shadows on a device that traces, and its reason says so. The DXIL and SPIR-V blobs are built, the Metal
  kernel is tested against a CPU ray caster on a real GPU; the D3D12 and Vulkan kernels have run nowhere yet. docs/RAY_TRACING.md,
  docs/design/ARCHITECTURE_RT_EFFECTS.md.
- **Ray traced sharp reflections (M79-P3a-1):** `render.rayTracing.reflections: true` traces one mirror ray per pixel for the surfaces
  smoother than roughness 0.25 (a compute pass after the TLAS, the prepass and the thin G-buffer), shades what the ray hits (the sun with a
  shadow ray, the ambient light, the environment gradient, the emission, from the instance's constants: no textures, a faceted normal) and
  blends it into the lit picture where the screen-space reflections feed it, with the same Fresnel weight; rougher pixels, the sky and a
  device that cannot trace keep the screen-space reflections and the probes (a frame with no G-buffer says so once). The kernel also writes the
  hit distance, the denoiser's hook. The shading is one include, `engine/render/shaders/rt/rt_hit.hlsli` (Metal twin `rt_hit.msli`), that the
  later ray traced effects reuse; `render.ray_tracing` reports `active` with `reflections` on. On Metal the records buffer of the effect
  kernels is `buffer(8)` (Sokol's storage buffer range), not `buffer(2)`. Metal runs the kernel against a CPU reference in the tests;
  the D3D12 and Vulkan kernels are built but have run nowhere yet. docs/RAY_TRACING.md, docs/design/ARCHITECTURE_RT_EFFECTS.md.
- **Ray tracing, the shared interface (M79):** `fa::gpu` gains acceleration structures for inline ray queries in compute passes
  (decision: no ray tracing pipelines): `Device::blas_sizes`, `tlas_sizes`, `make_accel_structure`, and `CommandList::build_blas`,
  `build_tlas`, `query_compacted_size`, `copy_accel_structure`. A device that cannot trace rays (OpenGL, GLES3, WebGL2, Direct3D 11, or a
  Direct3D 12, Vulkan or Metal GPU without it) refuses them with a reason that names what is missing, and the `RecordingDevice` made with `recordingRayTracing` records and checks
  them, so the code that builds structures is tested without a GPU. `render.supports` has the rows `raytracing` and
  `raytracingPipeline` (capability only), the project setting `render.rayTracing` (`enabled`, `shadows`, `ao`, `reflections`,
  `translucency`, `gi`, `raysPerPixel`, `maxInstances`; off by default and free when off) and the command `render.ray_tracing` read
  and change it. **No effect draws with rays yet:** turning the settings on changes no picture (Direct3D 12, Vulkan and Metal
  build acceleration structures, below). docs/RAY_TRACING.md, docs/design/ARCHITECTURE_RENDERING_RAYTRACING.md.
- **Ray tracing, the scene's acceleration structures (M79-P1s):** with `render.rayTracing` enabled, an effect on and a device that can trace
  rays, the renderer builds one bottom-level structure per submesh of every mesh the main camera draws (once per mesh asset, compacted
  after the first build, freed when the mesh goes) and rebuilds the top-level structure every frame from meshes, instanced batches and
  foliage (one level of detail per instance; terrain, impostors and the fading-out level of a LOD cross-fade are left
  out). The scene holds at most `maxInstances` instances (or what the GPU allows): over it, the nearest to the main camera stay and the
  log says once how many were left out. A per-instance record buffer (colour, roughness, metalness, emissive, flags; layout shared with
  the kernels) is written beside it, and the floating origin moves the cached records. Off, or on a device that cannot trace, nothing is
  built and the frame is the same (one message says why). Nothing reads the structures yet, so the picture does not change.
  docs/design/ARCHITECTURE_RT_SCENE.md, docs/RAY_TRACING.md.
- **Ray tracing on Metal (M79):** the Metal device (`SokolDevice` on macOS 13 / iOS 16 and later, on a GPU where
  `MTLDevice.supportsRaytracing` is true) reports `rayQuery` and `accelerationStructure`, builds, refits, compacts and clones
  bottom-level structures and builds the top-level one (`MTLAccelerationStructureCommandEncoder` on sokol's command buffer), and a
  compute dispatch of a ray-query kernel binds the TLAS: the shipped `rt_probe` kernel traces two instances and matches a CPU ray
  caster in the tests. A GPU or OS without it refuses with a sentence that names the GPU and the OS. Metal allocates the structures
  itself, so `AccelStructureDesc::storage` is refused there; `bufferDeviceAddress` now means explicit GPU addresses only, and the
  acceleration structure buffer usages no longer need it. Nothing in the frame traces yet. docs/design/ARCHITECTURE_RENDERING_RAYTRACING.md,
  "Metal".
- **Ray tracing, skinned meshes (M79-P1k):** a skinned mesh (an `Animator`) is now in the ray tracing scene in the pose it is drawn in. A
  compute kernel (`rt_skin.glsl`) blends the same four joints with the same palette as the vertex shader into a position buffer, and each
  skinned instance has its own bottom-level structure built from it (never compacted): a refit every frame, a full rebuild every 60 frames
  or when the extent of its bones jumps, freed after the frames in flight when the instance leaves. The scene skins at most 4096 instances
  and 4194304 vertices a frame (the nearest to the main camera stay; the log says once what was left out). The records have a new `Skinned`
  flag. With ray tracing off nothing is allocated or dispatched. `RtSceneStats.skippedSkinned` now counts only what the budget leaves out.
  docs/design/ARCHITECTURE_RT_SCENE.md, "Skinned meshes".
- **Ray query shaders and the DXC toolchain (M79):** the engine's first ray tracing kernel, `rt_probe` (one inline ray query per pixel), is
  written once in HLSL and compiled by DXC to DXIL (D3D12, `cs_6_5`) and SPIR-V (Vulkan, `SPV_KHR_ray_query`), with a hand-written
  MSL 2.4 twin for Metal; the three are committed as `engine/render/src/shaders/rt/rt_probe.rt.h`, so a build needs no DXC. New
  `factoria setup dxc` installs the pinned DXC 1.9.2609 (Windows x64/arm64, Linux x86_64; SHA-256 checked, licences kept, `$FA_DXC_DIR`
  for your own) into `~/.factoria/tools/dxc/`, for contributors who edit those kernels (`tools/shaders/compile_rt_shaders.sh`, with
  `--check`); macOS and Linux Arm are `unsupported` and the install says where the DXIL comes from. The Linux CI job regenerates the
  headers and fails with the regenerated files as an artifact when they are stale; CI also reports lavapipe's and WARP's ray tracing
  support. Design: `docs/design/ARCHITECTURE_RENDERING_RAYTRACING_SHADERS.md`.
- **Thin G-buffer (M79-P0c):** the renderer can draw two RGBA8 images of what the camera sees after the depth prepass, the albedo (linear
  colour, alpha 1 where an opaque mesh was drawn) and the material (red roughness, green metalness), for meshes, alpha-tested cutouts, skinned
  meshes, instances and foliage, LOD levels, terrain and impostors; a custom or layered material writes its mesh renderer's own colour,
  roughness and metallic. They exist only while something reads them (no pass, image or shader when nothing does, and the same picture):
  DLSS Ray Reconstruction now takes its roughness and its diffuse and specular albedo guides from them instead of constants, and
  `render.debug_view` has two new views, `albedo` and `material` (`FA_RENDER_DEBUG_VIEW` too). The fixtures of the render tests were made again
  for the new mesh template. docs/design/ARCHITECTURE_RENDERING_GBUFFER.md.
- Internal piece of M79: the renderer's own spatio-temporal denoiser for the ray traced signals (shadows, occlusion, diffuse and specular radiance): temporal accumulation with reprojection and variance-guided a-trous iterations, with its history, debug views and tests; no ray pass uses it yet (docs/design/ARCHITECTURE_DENOISE.md).
- **Direct3D 12 builds acceleration structures (M79):** on a GPU (or a WARP that has them) with DXR tier 1.1 and shader model 6.5, the D3D12
  backend answers `rayQuery` and `accelerationStructure` true. It builds, refits, compacts and clones BLASes and TLASes, takes
  compute shaders as DXIL, binds a TLAS to a ray-query kernel and derives the barriers between builds and traces. On an older GPU
  or driver the device is made as before, and `render.supports` names the adapter, its DXR tier and its shader model instead of
  the package that would bring it. No effect traces rays yet. docs/design/ARCHITECTURE_RENDERING_RAYTRACING.md, "Direct3D 12".
- **Vulkan builds acceleration structures and runs ray query kernels (M79):** on a GPU with `VK_KHR_acceleration_structure`,
  `VK_KHR_ray_query`, `VK_KHR_deferred_host_operations` and `bufferDeviceAddress` the Vulkan device turns them on (never a reason
  for device creation to fail) and answers every acceleration structure call: sizes, BLAS and TLAS builds and refits, compaction
  and clones, with the barriers derived by the backend (two builds on one scratch buffer, a TLAS rebuilt while the frame before
  traces it). A compute shader with `usesRayQuery` binds a TLAS, with its DXC bindings moved into the engine's descriptor sets.
  `Features` and `Limits` come from the GPU's acceleration structure properties; a GPU without ray tracing (MoltenVK, lavapipe
  before Mesa 24.1) says what it lacks in `render.supports` and in every refusal. The tests trace on Mesa 25.2's lavapipe in
  the Linux CI job, where `FA_VULKAN_REQUIRE_RT=1` makes a missing feature a failure. docs/design/ARCHITECTURE_RENDERING_RAYTRACING.md,
  "Vulkan".

