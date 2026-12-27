# Building FactorIA: tests, sanitizers, fuzzing, coverage and golden images

Part of [Building FactorIA](BUILDING.md) (the entry page lists every page).

## Running tests

- `ctest --preset <name>` runs every test and prints the output of failing tests.
- One module: `cmake --build --preset linux-debug --target fa_test_core`, then
  `ctest --preset linux-debug -R core`. Test targets are named `fa_test_<module>`.
- **Windowed tests on a Mac whose displays sleep.** The tests that open a window carry the label `window`
  (`editor_autotest_*`, `cli_player_frames`, `cli_plugin`). On a Mac with every display asleep (lid closed, or idle past
  the display sleep time) a window gets no frame, and the test would wait for ever: script time limits count CPU time,
  which a blocked process does not use, so they hung for hours. Under plain `ctest` too (no script involved), the program
  under test therefore skips itself: in a test run (`FA_EDITOR_AUTOTEST` set, or `FA_TEST_DISPLAY_WATCHDOG=1`, which the
  ctest entries that run a player set), a watchdog thread of the macOS app loop (`engine/platform/src/display_watchdog.h`,
  started by `to_sapp_desc`) looks every second; when no frame has been drawn for 10 s and `CGDisplayIsAsleep` is true
  for every online display, it prints one line, kills every descendant process (an orphan holding ctest's stdout pipe would keep ctest
  waiting) and ends the process with exit code 77 (`_Exit`: no destructors run). Those tests have `SKIP_RETURN_CODE 77`, so ctest says `***Skipped` and lists them under "The following tests did not run"; the two
  python tests pass the player's 77 on as their own exit code. Awake displays: nothing happens, a slow frame on a loaded
  machine is not a skip. Normal games and the editor in normal use never start the watchdog; Linux (Xvfb) and Windows
  have none. Environment: `FA_TEST_IGNORE_DISPLAY_SLEEP=1` runs whatever the display says (`FA_AGENT_WINDOW_TESTS=run`
  sets it); `FA_TEST_FAKE_DISPLAYS_ASLEEP=1` fakes "every display asleep and no frame" to check the path end to end
  (`FA_TEST_DISPLAY_IDLE_SECONDS=0.3` shortens the 10 s: `FA_TEST_FAKE_DISPLAYS_ASLEEP=1 FA_TEST_DISPLAY_IDLE_SECONDS=0.3
  ctest -R editor_autotest_1` ends `***Skipped`). The decision and the thread have doctests in
  `engine/platform/tests/display_watchdog_tests.cpp` with an injected display query.
- GPU tests carry the CTest label `gpu`, and `ctest --preset <name> -LE gpu` skips
  them, for example on machines without a GPU.
- Tests run with the repository root as their working directory, so fixture
  paths are relative to the root.
- **Tests never write into the source tree.** A test that needs a project (to load, build, screenshot or run it) works on
  a copy in a temp dir, never in `examples/`, `tools/*/tests/fixtures` or anywhere else in the checkout: a run leaves
  caches, replays and saves in the project's `.factoria` folder. C++ tests make the folder with
  `fa::fs::make_temp_dir_until_exit(prefix)` (`engine/core/include/fa/core/fs.h`; removed at normal exit, a crash or the
  display watchdog's `_Exit` leaves it) and copy or scaffold the project there (`create_project`); the CMake script tests
  (`tools/cli/tests/graphics_same_hash.cmake`, `jobs_same_frames.cmake`) copy the example with `file(COPY ... PATTERN
  ".factoria" EXCLUDE)` into a temp dir and remove it before they end, also before a failure message (a test that
  ctest kills at its TIMEOUT leaves it). A single file in the temp folder goes inside such a folder too, never loose.
- **The example games run on an optimized build.** `example_<name>_test` (their JS tests), `example_<name>_validate` and
  the perf budgets (`example_*_perf`) carry the CTest label `example`. The games' tests run the whole engine for minutes
  (the biggest take ten minutes in Debug under load, about a tenth of that in Release), so the cache variable
  `FA_EXAMPLE_TESTS` (`AUTO`, `ON`, `OFF`) decides whether they run: `AUTO`, the default, runs them in Release,
  RelWithDebInfo, MinSizeRel and multi-config builds (Visual Studio, Xcode), and registers `_test` and `_perf` as
  `DISABLED` in a Debug build (`ctest` prints them as "Not Run (Disabled)"; CMake says so while configuring; the
  validations still run). `ctest -L example` selects them, `ctest -LE example` leaves them out.
- **Before a push, one command:** `scripts/test-all.sh` (Windows: `scripts\agent-build.ps1 <dir> -Test -Examples`). It builds
  every target in Debug and runs the whole Debug suite, then builds `factoria` in Release (`build/release`) and runs
  `ctest -L example`. `--debug-only` and `--examples-only` run one half; `FA_TEST_DEBUG_DIR`, `FA_TEST_RELEASE_DIR`,
  `FA_TEST_JOBS` and `FA_TEST_CTEST_JOBS` (default 3) tune it; ccache is used when installed. CI already builds Release,
  so its `ctest` runs the examples with no extra job. An AI agent runs that check as
  `scripts/agent-build.sh <dir> --test --examples`, which prints only what failed, never blocks for more than 170 s and
  builds its Debug tree with `-O1 -g1` (the suite takes less than half the time; see "Linux and macOS, short output" in [BUILDING_SCRIPTS.md](BUILDING_SCRIPTS.md#linux-and-macos-short-output-scriptsagent-buildsh)).
- **A scratch shader cache in tests.** `add_test` also gives every test `FA_CACHE_DIR=<build dir>/test-cache`, so a test run never
  reads or writes your real per-user cache folder (`fs::cache_dir()`, docs/PERFORMANCE.md "Startup"); delete the folder for a cold-cache run.
- **Windows file rules in tests (macOS and Linux).** Two Windows behaviours broke the engine and only the Windows CI job
  found them: a file open for reading cannot be replaced or deleted (every `std::ifstream` opens without
  `FILE_SHARE_DELETE`, so the atomic rename of `fs::write_bytes` fails while another thread reads the file), and a file's
  modification time moves in steps of 15.625 ms, so a write right after a read keeps the time the read saw. On macOS and
  Linux `ctest` runs every test with `fa::fs` emulating both (`FA_FS_WINDOWS_RULES_DEFAULT=1`, set by `add_test` in
  `cmake/FactoriaHelpers.cmake`; `scripts/test-all.sh` too): a replace, rename or delete of a file held open through
  `fs::ReadStream` (or `fs::read_bytes`) fails with a sharing violation after the same retries as on Windows, a folder
  with such a file inside loses everything else and reports the violation, paths compare case-insensitively, and
  `fs::modified_time` / `fs::host_modified_time` round down to 15.625 ms. A test that fails only with the mode on found a
  real Windows bug: read the file with `fs::ReadStream` (not a bare `std::ifstream`, which the registry cannot see), and
  never rely on a time change smaller than 16 ms. Details and limits: `core/fs.h`, "Windows file rules".
  Switch it off for one run with `FA_FS_WINDOWS_RULES=0 ctest ...` (any value other than `0`, `false`, `off`, `no` turns
  it on, also for a program run by hand: `FA_FS_WINDOWS_RULES=1 factoria test ...`), or for a build directory with
  `cmake -DFA_TEST_WINDOWS_FILE_RULES=OFF`. A test that sets its own `ENVIRONMENT` property must `APPEND` to it
  (`set_property(TEST <name> APPEND PROPERTY ENVIRONMENT ...)`); `set_tests_properties(... ENVIRONMENT ...)` replaces the
  mode's variable.
- **Compute tests and `FA_REQUIRE_COMPUTE`.** The tests that run a compute material on the GPU (`compute: ...` and
  `compute images: ...` in `fa_test_render`, `compute commands: ...` in `fa_test_runtime`) need a backend with compute shaders (Metal, D3D11,
  OpenGL 4.3). Where there is none (WARP or llvmpipe without compute, macOS GL 4.1) they print one line
  `SKIPPED, no compute here (<why>)` and pass. `FA_REQUIRE_COMPUTE=1` turns that skip into a failure, like
  `FA_REQUIRE_SHDC` does for sokol-shdc: set it on a runner that must have compute (CI sets it in the `linux` job,
  where llvmpipe offers GL 4.5), so a driver that stopped offering it cannot turn into silent skips. The refusal test (a backend without compute answers with its name) always runs.
- **D3D12 tests, `FA_D3D12_REQUIRE` and `FA_D3D12_REQUIRE_RT`.** On Windows the engine's own D3D12 backend is tested on
  WARP, the software device (docs/design/ARCHITECTURE_RENDERING_D3D12.md, "Tests"). Where it makes no WARP device the
  cases say so and pass; `FA_D3D12_REQUIRE=1` turns that skip into a failure. The ray tracing case
  (`render_d3d12_raytracing`, docs/design/ARCHITECTURE_RENDERING_RAYTRACING.md, "Direct3D 12") also needs a WARP with
  DXR tier 1.1 and shader model 6.5, which older Windows versions lack; it skips without one, and `FA_D3D12_REQUIRE_RT=1`
  turns that skip into a failure that names the tier, the shader model and the `d3d10warp.dll` loaded. `FA_WARP_DIR`
  names a folder with a newer `d3d10warp.dll` (the NuGet package Microsoft.Direct3D.WARP, for testing only) that the case
  loads first. The Windows CI job sets `FA_D3D12_REQUIRE` for every test, configures with `-DFA_D3D12_REQUIRE_RT=ON`
  (CMake then puts `FA_D3D12_REQUIRE_RT=1` in the environment of the ctest `render_d3d12_raytracing` alone, so the
  whole-suite `render` run never fails for it), and exports `FA_WARP_DIR` on every shard when the runner's own WARP is
  older. That ctest alone runs on the D3D12 Agility SDK runtime (`-DFA_D3D12_AGILITY_DIR=<folder with D3D12Core.dll and
  d3d12SDKLayers.dll of the NuGet package Microsoft.Direct3D.D3D12>` with `-DFA_D3D12_AGILITY_SDK_VERSION=<its D3D12SDKVersion>`,
  620 for 1.620.2): CMake builds a program of its own, `fa_test_render_d3d12_rt`, that exports the SDK version and has the DLLs in
  `D3D12\` beside it, because the NuGet WARP misses every ray on the in-box runtime of Windows Server 2022. A program that
  exports the version fails device creation without the folder, so no other test gets it: they keep the in-box runtime a game has.
  Without the two variables (a developer's build) the ctest runs `fa_test_render` on the system's runtime.
- **Vulkan ray tracing tests, `FA_VULKAN_REQUIRE` and `FA_VULKAN_REQUIRE_RT`.** The Vulkan backend's tests run on the
  machine's Vulkan device with the validation layer and skip, saying why, where there is no loader, no device or no layer;
  `FA_VULKAN_REQUIRE=1` turns that skip into a failure. Its ray tracing cases (`render_vulkan_raytracing`,
  `vulkan_raytracing_tests.cpp`) also need `VK_KHR_acceleration_structure`, `VK_KHR_ray_query`,
  `VK_KHR_deferred_host_operations` and `bufferDeviceAddress`; a device without them (MoltenVK, lavapipe before Mesa 24.1:
  its [release notes](https://docs.mesa3d.org/relnotes/24.1.0.html) list ray queries there; no Mesa older than 25.2.8 was
  run) skips them with its reason, also under `FA_VULKAN_REQUIRE=1`. `FA_VULKAN_REQUIRE_RT=1` turns that skip into a failure
  that names the device, its driver and version, and what it lacks. CI sets both in the `linux` job, which installs Mesa
  25.2's lavapipe (noble-updates); the sanitizer jobs install no lavapipe and set neither. The cases take about 1 s
  on lavapipe with every core and 2 s on one core (`taskset -c 0 LP_NUM_THREADS=1`, measured on WSL, Mesa 25.2.8), against
  the ctest `TIMEOUT 600` of `render_vulkan_raytracing`: a margin of over 250 times, which a loaded 4-vCPU runner does not
  use up. The whole-suite `render` ctest leaves `vulkan_raytracing_tests.cpp` out (`--fa-files-exclude=`, passed by
  `fa_add_tests(... ARGS ...)`), because `render_vulkan_raytracing` runs it with that timeout; `ctest -R render_vulkan`
  or `fa_test_render --fa-files=vulkan_raytracing_tests.cpp` runs it alone.
- **A Vulkan window under WSL.** `vulkan_device_tests.cpp`'s swapchain case "a swapchain on a window: acquire, clear,
  present, resize, and made again when out of date" resizes a real X11 window and fails under WSLg's `DISPLAY=:0`
  (Xwayland, where the compositor owns the window; the cause was not investigated). Under Xvfb it passes, as in the CI
  job. In WSL run the Vulkan tests with `xvfb-run -a -s "-screen 0 1280x720x24" ctest -R
  render_vulkan` (or an `Xvfb :99` and `DISPLAY=:99`), the way `scripts/ci-local.sh linux` does
  (docs/design/BUILDING_CI.md, "`--wsl`").
- **Time limits count CPU time.** The 60 s of one test of `factoria test`, the 5 s of `script.eval`, the 2 s of a callback
  and the like measure the CPU time the script thread spent (`CLOCK_THREAD_CPUTIME_ID`, `GetThreadTimes`), not the wall
  clock, so a loaded machine or a build running next to the tests cannot fail them. A script blocked for good (a native that
  never returns) is still stopped by a hard cap of 8 times the limit on the wall clock. The messages say which one ran out:
  `(> 60 s of CPU time)` or `(> 480 s on the clock)`.
- **Tests remove what they create in the temp folder.** A scratch folder is removed when its test ends (a small RAII struct), or
  at the end of the process when a whole program shares it (`fs::make_temp_dir_until_exit`, and the render tests' one project
  folder). Run the suite with `TMPDIR` pointing at an empty folder to see what a test leaves behind.

## The playable tree

The small player of a playable ad (`FA_PLAYER_PROFILE=playable`, the profile of the `web-playable` preset) registers none of the
optional features: no 3D, ray tracing, 3D physics, compute or custom shaders, generative audio, video, development commands or
platform services (docs/design/ARCHITECTURE_CORE.md, "Feature profiles"). A native tree with that profile builds every target and
runs the engine's own tests against it, so a system that assumes a 3D component exists fails in a test, not in a player on a phone:

```bash
cmake --preset linux-playable            # Release, no editor; on macOS/Windows: -DFA_PLAYER_PROFILE=playable on their Release preset
cmake --build --preset linux-playable
ctest --preset linux-playable            # = ctest -L playable (needs CMake 3.28 to label the tests)
```

- **What `playable` runs.** The suites `core`, `scene`, `scene_playable`, `physics`, `audio`, `ui`, `services`, `platform`, `script`, `runtime`
  and `det_replay_hashes`, and of the 2D example games `block-push`, `burrow-brigade`, `ember-descent`, `lantern-keep`, `neon-swarm`,
  `sky-hopper` and `tidewater-market`: their `_validate` and `_perf` tests and the `_test` of `block-push`, `ember-descent` and
  `sky-hopper` (`cmake/PlayableTests.cmake` lists them). `render*` (about three quarters of its cases build 3D scenes or
  use shaders and passes the profile leaves out; it has no list yet) and `tooling_*` and `cli*` (the authoring tools and the CLI's own
  tests; not sorted yet) are not in it. The `_perf` tests of the games compare against the full tree's `linux-gcc-llvmpipe`
  baselines (the runner id is the same), with exact counters: a game must draw the same number of calls and entities in the small
  player as in the full one (docs/PERFORMANCE.md, "Runners and baselines"). The rest stay with the full tree, each for a gap of the small player and not
  of the test: `physics_determinism` and `det_probe_hashes` replay 3D bodies (no case would run); the `_graphics_same_hash` tests take
  screenshots, a development command the profile leaves out; the `_test` of `burrow-brigade`, `lantern-keep`, `neon-swarm` and
  `tidewater-market` call `platform.reset` (platform services) or play songs (generative audio); and `gem-roller`, `kindlewatch`,
  `larkspur-lodge` and `clockwork-courier` are 3D games. The Animator (its 2D clips) and `tilemap.generate` are in the small
  player, so the games that use them run here.
- **What is skipped inside a suite.** A test case that builds a component the profile left out, or checks the text of an error
  that now names the profile, cannot pass in this tree. `cmake/playable_skip.txt` lists such files (`file: name.cpp`) and cases
  (`case: exact name`), and `cmake/doctest_main.cpp` excludes them when `FA_FEATURES_FIXED` is defined; a full tree skips nothing.
  The file says why for each file. A skip file that cannot be read stops the test program (exit code 2), and a line that names a
  case or file its program does not have is printed once to stderr ("has lines that match no test of this program"), so a
  renamed test cannot stay skipped by mistake. A new test that needs a 3D component fails in the `linux-playable` job with an assertion
  ("component type not registered") or a null type: add the case to the file under its module, with the reason. When the case
  should pass in the small player, the failure is an engine bug (an unguarded `World::type_of<T>()`): fix the engine.
- **CI.** The `linux-playable` job of `ci.yml` (Ubuntu 24.04, GCC, Release, ccache key `ccache-Linux-linux-playable-`) builds the
  tree with `-DFA_WARNINGS_AS_ERRORS=ON` and runs `ctest --preset linux-playable --parallel 4` under Xvfb; it is part of
  `CI result`.

## Sanitizers

`FA_SANITIZE` (a CMake cache variable) builds every target with Clang's or GCC's sanitizers: the engine, the tools, the
player, the tests and `external/` (ASan must instrument the third-party code too, or it reports container-overflow false
positives where our code and theirs share a `std::vector`, and TSan cannot see the accesses of uninstrumented code). It is
empty by default. Allowed values (anything else stops the configure with a message saying so): `address;undefined`
(AddressSanitizer + UndefinedBehaviorSanitizer; quote the semicolon in a shell), `address`, `undefined` and `thread`
(ThreadSanitizer, which cannot be combined with `address`). GCC and Clang on Linux and macOS only: MSVC, Emscripten,
Android and iOS stop the configure with a teaching error. UBSan is built with `-fno-sanitize-recover=undefined`, so a
finding fails the test it happens in instead of printing one line; ASan stops at its first report as well, and TSan prints
every race of the run and fails the test with its exit code.

- **Run it locally:** `cmake --preset macos-asan && cmake --build --preset macos-asan && ctest --preset macos-asan`
  (Linux: `linux-asan`, with Clang installed; `linux-tsan` for ThreadSanitizer, `ctest --preset linux-tsan -L tsan`). The
  presets build into `build/<preset>` with `-O1 -g1` (assertions stay on). With `scripts/agent-build.sh`, configure the tree
  by hand first (`cmake -S . -B build/agent-asan -G Ninja -DCMAKE_BUILD_TYPE=Debug -DFA_SANITIZE="address;undefined"
  -DCMAKE_C_FLAGS_DEBUG="-O1 -g1" -DCMAKE_CXX_FLAGS_DEBUG="-O1 -g1" -DCMAKE_OBJC_FLAGS_DEBUG="-O1 -g1"
  -DCMAKE_OBJCXX_FLAGS_DEBUG="-O1 -g1"` on a Mac); the script builds and tests a tree that is already configured.
- **The test environment is set by CMake**, not by the test presets: `add_test()` (cmake/FactoriaHelpers.cmake) gives every
  test of a sanitizer tree `ASAN_OPTIONS`, `UBSAN_OPTIONS`, `LSAN_OPTIONS` (Linux only: LeakSanitizer does not exist on
  macOS, where the runtime refuses `detect_leaks`) or `TSAN_OPTIONS`, with the suppression files of `tools/ci/sanitizers/`.
  On Linux `ASAN_OPTIONS` also has `compress_stack_depot=2`: ASan keeps the stack of every allocation and free for its
  reports and never frees them, and llvmpipe compiles every shader inside the test process through deep stacks that
  differ per shader, so `fa_test_runtime` held 8.9 GB, nearly all of it stacks. Compressed, the same run peaks at 2.1 GB and
  the reports keep every frame.
  So any `ctest` of such a tree has them, with a preset or without. A program you run by hand needs them exported.
- **Timeouts are scaled:** instrumented code is 2-3x slower (ASan + UBSan) or 5-15x slower (TSan), so `add_test()` also
  multiplies the `TIMEOUT` of every test by `FA_SANITIZE_TIMEOUT_FACTOR` (3 for ASan + UBSan, 5 for TSan; a CMake cache
  variable); a test with no `TIMEOUT` gets ctest's 1500 s times the factor. With `FA_COVERAGE` on too the factors are multiplied (one
  helper, `fa_scale_test_timeout`, scales each test once). The limits inside the programs are not scaled:
  the script limits (60 s per `factoria test` test, 5 s of `script.eval`, 2 s of a callback) count CPU time of the script
  thread, which the sanitizers slow down too, and a few tests assert wall-clock bounds (for example the 1.4 s of
  `http_tests.cpp` for a 0.3 s request timeout). If such a test fails only in the sanitizer job, check its time first.
- **CI:** `Linux (Clang, ASan + UBSan, tests 1/2)` and `2/2` (job `linux-asan`: two machines, each runs half of the tests,
  split by `scripts/ctest_shard.py`, below) run the whole Debug suite under Xvfb like the `linux` job does, with
  the example games' tests off as in any Debug build, and the `_perf` budgets (`example_*_perf`, `fixture_skinned_sprites_perf`)
  off too: a sanitizer build has no baseline and its times and memory are not an optimized build's. `Linux (Clang, TSan, threaded tests)` (`linux-tsan`) builds only the
  five test programs with threads and runs the tests of the CTest label `tsan`: the job system and the background reads of
  core, the jobs engine and the background loads of runtime, all of audio and mcp, and the WebSocket cases of platform
  (`tsan_platform_websocket`). Both are part of `CI result` and run
  when the change touches anything but docs. Each runs `sudo sysctl vm.mmap_rnd_bits=28` before the tests: the runner's kernel
  randomizes mappings with more bits than the sanitizers' shadow memory layout supports, and the programs would not start.
  `linux-asan` also adds 8 GB of swap before its tests and runs them under `scripts/ci-memory-watch.sh`: instrumented tests
  on llvmpipe (every texture in the process's own memory, freed blocks held in ASan's quarantine, the stacks above) can fill the runner's
  16 GB, and GitHub then loses the runner with its whole log. With the swap a peak is a slower minute; the watcher prints
  the five largest processes every 20 s while less than 3 GB is available (the first time as a `::warning::`), and the
  lowest available memory at the end, so a run that came close names what grew.
- **The curl WebSocket tests on Linux:** `engine/platform/tests/websocket_curl_tests.cpp` loads libcurl (7.45 or newer) at
  run time. On desktop Linux a machine where it cannot be loaded fails those cases with the reason, so that a CI image that
  lost libcurl does not pass by skipping them; `FA_ALLOW_NO_CURL=1` in the environment turns that into a skip, for a local
  machine without libcurl. On the other systems (macOS runs them with the system's libcurl) a libcurl that cannot be
  loaded skips the cases with a message.
- **Suppressions policy:** `tools/ci/sanitizers/` (`asan.supp`, `lsan.supp`, `tsan.supp`, and `ubsan_ignorelist.txt`). A finding
  in our own code (engine, tools, player, tests) is fixed, never listed, with the doctest case that catches it. A finding inside
  `external/`, which is never edited, may be suppressed by file pattern, one entry each with the reason above it
  (`ubsan_ignorelist.txt` is a Clang `-fsanitize-ignorelist` that compiles the listed files without the check, because the UBSan
  runtime ignores its suppression file in a `-fno-sanitize-recover` build: Dear ImGui casts a NaN table width to an integer, and
  tinysoundfont and xatlas call a function through a pointer of another function type, which `-fsanitize=function` aborts).
  `asan.supp` names an Apple system library whose own code ASan flags (CoreGraphics' PDF parser, reached from the editor
  window's controls); LeakSanitizer suppressions name system libraries we cannot free (Mesa, X11, ALSA). A suppression you add
  says why, in the file and in the commit.
- **Reading a report:** `llvm-symbolizer` on the `PATH` (the CI job installs `llvm`; Apple's toolchain has it) gives file
  and line in the stack. `UBSAN_OPTIONS=print_stacktrace=1` is already set.

## Fuzzing

`tools/fuzz/` holds the fuzz targets: each feeds arbitrary bytes to one reader of data other people wrote, and the
contract is that every input is a result or an error, never a crash, a hang, runaway memory or undefined behaviour. The
targets are `json` (`parse_json`), `json_schema` (`validate_json` and the schema helpers), `scene` (`load_scene`),
`prefab` (`entity_from_json`), `pak` (`PackReader::open_memory`, the reader of `game.pak`), `gdeflate` (`decompress` and
`decompress_into` of `Codec::GDeflate`, the stream of a pack's gdeflate blocks, and its round trip), `zlib`
(`zlib_decompress` with an output cap and a size hint, and a round trip), `mcp_jsonrpc` (`McpServer::handle_message`
with the read-only capabilities of `factoria mcp --read-only`, over an empty temporary project), `mcp_http` (the MCP
endpoint's request head: `parse_mcp_request_head`, the `Origin`/`Host` refusal and the token compare), `serve_web_http`
(`project.serve_web`'s request head, session cookie and access decision), `translations` (`read_csv`, `read_xliff`),
`signature` (`parse_signature_file`, `ed25519_check` and `verify_detached` on a key, a signature and a message of any
bytes) and the decoders of the files a project brings: `image` (`decode_image` and `image_size`: PNG, JPG, TGA, BMP,
GIF...), `gif` (`decode_gif` with narrow limits, and what decodes written again by `encode_gif` in both palette modes), `hdr` (`decode_hdr` and a re-encode: Radiance RGBE), `ktx2` (`ktx2_size` and `decode_ktx2`, the CPU transcode
of Basis Universal UASTC and ETC1S), `gltf` (`parse_skeleton` and `read_gltf_mesh_bytes` on a `.glb` or `.gltf`), `font`
(`rasterize_text` with a TrueType font in memory), `audio` (`decode_audio`; the first input byte picks `.wav`, `.ogg`,
`.mp3` or `.qoa`), `midi` (`parse_midi` and `write_midi`), `soundfont` (`Soundfont::from_memory` and one rendered note),
`video` (`VideoDecoder`: open, seek, play, picture and audio of an `.mpg`), `avi` (`AviReader`: the headers, the index and the scan of a Motion-JPEG recording, then its frames and audio, with narrow limits), the importers of `tools/common` (`psd`,
`aseprite`, `obj`, `svg`, `zip`) and `ies_lut` (`parse_ies`, `parse_cube_lut`), `terrain` (`decode_terrain_heightmap`),
`probes` (`decode_probe_set`), `websocket`, `sealed_blob`, `script_storage`, `blob_cache`, `gamepad_mapping`,
`hid_reports`, `audio_docs` and `text_formats` (`parse_world_index`, `parse_rig_doc`, `parse_string_table`,
`parse_calendar_date`, `parse_iso_utc_ms`), `table` (`parse_table`, `table_from_csv`) and `dialogue` (`parse_dialogue`, `check_dialogue`, `print_dialogue`). Each is one `tools/fuzz/targets/<name>.cpp` that defines
`extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t*, std::size_t)`, and a corpus folder of small seed files in
`tools/fuzz/corpus/<name>/`.

**Every reader brings a fuzz target.** `tools/fuzz/readers.txt` maps each reader (every extension of `assets.import`, and the other file and message parsers by entry point) to its target, and the tooling test `fuzz_coverage_test.cpp` fails, with the file to add and where to list it, for an importer with no line, a line naming a target that does not exist or is not in `tools/fuzz/CMakeLists.txt`, and a target no line names (tools/fuzz/README.md, "Every reader brings a fuzz target").

**Every desktop build with `FA_BUILD_TESTS` replays the corpus.** Without `FA_FUZZ` (every desktop compiler and platform, MSVC included; not Android, iOS or the web) each target is linked
with a small `main()` (`tools/fuzz/replay_main.cpp`) and registered as a ctest `fuzz_<name>` with the label `fuzz`: it runs
every file of the corpus once, so the seeds and every crash ever found stay regression tests of the normal suite
(`ctest --test-dir build/dev -L fuzz`). The same program also mutates: `build/dev/tools/fuzz/fa_fuzz_pak --mutate 20000 --seed 3
tools/fuzz/corpus/pak` runs 20000 deterministic mutations of the corpus files (set `FA_FUZZ_LAST_INPUT=<file>` to have each
input written there before it runs, so the one that crashed is left behind). That is no coverage-guided fuzzing, but in a
build with `-fsanitize=address,undefined` (AppleClang has no libFuzzer) it is a quick smoke test.

**Real fuzzing needs Clang with libFuzzer** (Linux: `apt install clang libclang-rt-<version>-dev`; Apple's Clang does not
ship libFuzzer, Homebrew's LLVM does):

```bash
cmake -S . -B build/fuzz -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_C_COMPILER=clang \
      -DCMAKE_CXX_COMPILER=clang++ -DFA_FUZZ=ON -DFA_BUILD_EDITOR=OFF -DFA_BUILD_TESTS=OFF
cmake --build build/fuzz --target fa_fuzz_all
tools/fuzz/run.sh build/fuzz 60            # every target, 60 s each
tools/fuzz/run.sh build/fuzz 600 pak json  # two targets, ten minutes each
FA_FUZZ_JOBS=4 tools/fuzz/run.sh build/fuzz 60  # four targets at once (CI does this)
```

`FA_FUZZ` builds the whole tree with AddressSanitizer, UndefinedBehaviorSanitizer (a finding aborts) and coverage
instrumentation, and each target as a libFuzzer program `build/fuzz/tools/fuzz/fa_fuzz_<name>`. `run.sh` runs them over a copy
of the corpus (new inputs land in `build/fuzz/fuzz-work/<name>/`, the repository's corpus is never written) with a 20 s
timeout per input, a 4 GB memory limit and inputs up to 64 KiB; a crash, timeout, out-of-memory or leak leaves its input in
`build/fuzz/fuzz-crashes/` and the script exits 1 after running the other targets. It exits 2 when the run itself is
broken (no program, an unknown target, a program that failed without leaving an input); that wins over 1. CI treats 1 as a
warning with the inputs listed in the job summary and 2 as a failed job. CMake refuses `FA_FUZZ` with any compiler but
Clang.

**The decoders wrap code in `external/`** (stb_image, stb_truetype, cgltf, the Basis Universal transcoder, dr_libs,
stb_vorbis, TinySoundFont): it is not ours to edit, so the engine validates before it calls it. The wrappers cap what a
header can ask for (`kMaxImagePixels` for images, plus a side of at most `kMaxImageSide` for KTX2, 32 audio channels, 8
million reserved frames, `kMaxProceduralVertices` for a glTF once its nodes are placed), `gltf_check_buffer_sizes`
refuses a base64 data URI buffer whose `byteLength` is more than its payload can decode to (cgltf allocates the declared
size before it decodes, so a small file could ask for any amount of memory; every reader of a glTF calls it between
`cgltf_parse` and `cgltf_load_buffers`), `gltf_check` first refuses an accessor, or a sparse indices or values block,
whose real address (the buffer's data plus its offsets) or stride is not a multiple of its component size (cgltf loads
floats and indices through typed pointers, `cgltf_validate` included; the real address also catches a GLB whose JSON chunk
is not a multiple of 4 bytes long, which puts the BIN chunk at an odd address), then runs `cgltf_validate` before any glTF
accessor is read, and `check_font_bytes` walks the tables stb_truetype would follow (stb_truetype has no length parameter). It
refuses the whole font for table offsets, glyph offsets and `cmap` segments outside the file, a `cmap` subtable format
the engine does not read, a font with no glyphs and a glyph 0 that is itself unsafe. A format 4 `cmap` search header is
not required to equal the specification (a few system fonts, such as Shree714.ttc, write other values): the check runs
stb_truetype's binary search on it and refuses it only when the entries it can reach lie outside the subtable, and a
`head` table with 0 units per em (stb_truetype divides by it and gets an infinite scale) is refused. A table listed at
offset 0 is a missing table, as in `stbtt__find_table` (a `maxp` at offset 0 would otherwise make stb_truetype count 65535
glyphs over a short `loca`). A glyph whose header box ends at the baseline over an outline that rises above it is drawn
through `FontFace::bitmap_box` and `draw_glyph`, which grow the box to the outline, because stb_truetype asserts on it
when its rows start at 0. What is wrong with one
glyph does not condemn the font: a glyph that includes itself or nests more than 32 levels, composite glyphs placed
by matching points, contours that do not end at rising points, a last contour of a single point off the curve, or a
composite that draws more than 20000 glyphs is listed as unsafe, `FontFace::stb_glyph` hands stb_truetype glyph 0 (the
`.notdef` box) in its place, and everything else in the font still loads. The `CFF ` table of an `.otf` with PostScript
outlines is walked too (`check_cff_table`, `font_check_cff.cpp`), because stb_truetype gives its CFF reader a 512 MB
window from the start of the table instead of its length: the check repeats what `stbtt_InitFont` reads, in the same
order, with the table's length (header size, the Name, Top DICT, String and Global Subr INDEXes, the Top DICT's
CharStrings, Private, FDArray and FDSelect offsets, the Private DICT and local subroutine INDEX, and the same for every
font dict of a CID font), and refuses a font whose reads leave the table or hit a value stb_truetype asserts on (an
offset size outside 1..4, a reserved DICT operand) with an error that names the part and the offset in the table; its
work is capped at 20 million steps, whatever the CPU. A glyph that the CharStrings INDEX does not hold, or whose
FDSelect entry names no font dict (an FDSelect range that ends before it starts holds no glyph, as in stb_truetype), is
unsafe like the glyphs above, and a CFF font's `hmtx` is checked against `maxp` like a TrueType one's. Smaller checks of
the same kind: a picture with no rows is an error, a KTX2 level whose stored size differs from its unpacked size is
refused before the Basis transcoder asserts on it, the Huffman tables of an ETC1S file's global data (the tables, endpoints
and selectors streams) are read and every tree node they can reach is checked to lie inside the tree (the transcoder
accepts an incomplete one-symbol code and builds a tree too short for a code longer than its 10-bit fast lookup), the
comment header of an Ogg Vorbis file is walked before stb_vorbis allocates from its lengths (it reads them as signed; a
header over 16 MB, such as one with a huge cover picture, is refused with an error that says it is a size limit, not
damage), the codebooks of its setup header are walked the way stb_vorbis reads them (`codebooks_fit`: libvorbis's
`ilog(dimensions) + ilog(entries) <= 24`, a lookup type of at most 2, codebook data that ends inside the packet and more
than 4 million entries or lookup values in all are refused, because stb_vorbis multiplies entries by dimensions in an
int and its bit reader returns zeros past the packet), and `sf2_problem` follows the index chains of a SoundFont
(preset, instrument and sample numbers, zone and generator ranges) before TinySoundFont, which trusts them, reads it; it
also refuses a sample header whose range its sample data cannot serve (its loop points are not checked: real files carry junk
ones, and TinySoundFont cuts the loop end), and a compressed (SF3) or ROM sample, which it reports as unsupported, not damaged;
`fa_tsf_limit_regions` cuts the regions TinySoundFont builds to the data; it also refuses the RIFF shapes TinySoundFont reads
differently from a SoundFont (a `LIST` + `sfbk` or bare `sfbk` head, a `RIFF` or `LIST` size smaller than its 4-byte id, a list
nested in `pdta` or `sdta`), whose checks it would otherwise
skip. What stays inside `external/` and is only fuzzed: the charstrings of a CFF font (stb_truetype's interpreter
runs on the INDEX entries the check proved lie inside the table, with an operand stack of 48 and 10 nested subroutines,
so it has no way out of them; a hint mask that runs past its charstring entry makes `stbtt__buf_skip` assert in a build
with assertions and is clamped to the entry without them, so it is memory-safe either way: the fuzz build is
RelWithDebInfo, which defines `NDEBUG`, so the fuzzer does not stop on it, and the Debug `linux-asan` job only replays
the corpus and runs the unit tests, none of which has such a charstring; no charstring walker checks it), the Basis
transcoder's own parsing after the header, level and Huffman table checks, dr_wav, dr_mp3, qoa, stb_vorbis beyond the
comment header and the codebooks (floors, residues, mappings, modes), TinySoundFont once its tables and sample ranges check out
and the cgltf parser itself (`gltf_check` validates accessors, not the JSON parse). The sanitizer build silences UBSan (not ASan) inside
`external/` through `tools/fuzz/ubsan_ignorelist.txt`, which `cmake/FactoriaFuzz.cmake` gives the compiler
(`-fsanitize-ignorelist`; a runtime `UBSAN_OPTIONS=suppressions` does not work with `-fno-sanitize-recover`), so a
benign wrap-around or shift in their code does not stop a run; an out-of-bounds access there still does, and is then
fixed in the wrapper. The `linux-asan` job's own list (`tools/ci/sanitizers/ubsan_ignorelist.txt`) names only the
findings its tests reach, so a UBSan finding in `external/` that only a mutated input reaches (an infinite float scale
from a font with 0 units per em, a misaligned float in a glTF buffer) does not stop the fuzz run, whose list covers all
of `external/`, and would fail that job if one of its tests reached it; `fa_fuzz_font --mutate` and `fa_fuzz_gltf
--mutate` in an `FA_SANITIZE=address;undefined` tree find them, and the engine now refuses both inputs before they get
there.

**Add a target:** write `tools/fuzz/targets/<name>.cpp` (include `fuzz_support.h` for quiet logging, `fa::fuzz::fail()` and
`fa::fuzz::empty_project()`; a target must not write outside a temporary folder, open sockets or start programs), put a few
small seed files (a few KB in all, taken from fixtures, schemas or examples) in `tools/fuzz/corpus/<name>/`, and add
`fa_add_fuzz_target(<name> DEPS <library>)` to `tools/fuzz/CMakeLists.txt`. The ctest, the libFuzzer program and `run.sh`
pick it up.

**Add a crash to the corpus:** reproduce it with `build/fuzz/tools/fuzz/fa_fuzz_<name> build/fuzz/fuzz-crashes/crash-<hash>`,
shrink it with `fa_fuzz_<name> -minimize_crash=1 -runs=100000 crash-<hash>` (it writes `minimized-from-*`), fix the code,
write the doctest for the cause in the module's `tests/` (the fix is not finished without one), and copy the minimized file
to `tools/fuzz/corpus/<name>/` under a name that says what it is. Then `ctest -L fuzz` keeps the bug fixed on every
platform.

**CI:** the job `linux-fuzz` of `.github/workflows/ci.yml` (Clang, `FA_FUZZ=ON`, whenever code changed) builds every target
and runs `tools/fuzz/run.sh build/fuzz 60`. A build error fails the job, which is part of `CI result`. The random minute does
not: a different input is tried on every run, so a crash there is usually not caused by the pull request that happened to
meet it, and it must not block unrelated work. That step is `continue-on-error`; when it fails the job stays green, prints a
warning annotation and a summary, and uploads `build/fuzz/fuzz-crashes` as the artifact `fuzz-crashes`. The corpus replay
(`ctest -L fuzz`, in every normal job) does block: it holds every input that ever crashed.

**Weekly run:** `.github/workflows/fuzz-weekly.yml` (Sundays 03:17 UTC, and by hand from the Actions tab with the minutes per
target) fuzzes each target on its own runner for 25 minutes by default, starting from the corpus of the previous weeks (kept in
the Actions cache). It never commits and never opens an issue. It leaves two artifacts per target: `fuzz-corpus-<name>`, the
corpus after `fa_fuzz_<name> -merge=1` (only inputs that add coverage), and `fuzz-crashes-<name>` with the inputs that
crashed; a target that found one makes the run fail, which is the notification.

**Take a weekly crash into the corpus:** download `fuzz-crashes-<name>` from the run, then follow "Add a crash to the corpus"
above with the file (`fa_fuzz_<name> crash-<hash>` reproduces it in an `FA_FUZZ` build, on Linux or with Homebrew's LLVM on a
Mac). To adopt interesting inputs of `fuzz-corpus-<name>` as seeds, copy a few small ones into `tools/fuzz/corpus/<name>/`
(keep the whole folder to a few tens of KB: it is replayed by every normal build).

## Coverage

`-DFA_COVERAGE=ON` (Clang only, `cmake/FactoriaCoverage.cmake`; Apple clang works, GCC and MSVC stop with an error that says so)
builds every target with `-fprofile-instr-generate -fcoverage-mapping`, and every ctest process writes its raw profile to
`<build>/coverage/raw/` (`LLVM_PROFILE_FILE=.../%4m.profraw` is set on each test by the `add_test` wrapper of
`cmake/FactoriaHelpers.cmake`: `%m` is online merge mode, so the many processes of one binary, cli_integration and the examples
start thousands, update a pool of 4 shared files per binary instead of leaving a full profile each; the `factoria` the editor
autotest starts is covered too). The `TIMEOUT` of every test is multiplied by `FA_COVERAGE_TIMEOUT_SCALE` (default 3; times the sanitizer factor when both
are on), because instrumented Debug runs are slow and a test killed by its timeout writes no profile. `external/` is instrumented too, and left
out of the report.

```bash
cmake -S . -B build/cov -G Ninja -DCMAKE_BUILD_TYPE=Debug -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ -DFA_COVERAGE=ON
cmake --build build/cov -j4
xvfb-run -a -s "-screen 0 1280x720x24" ctest --test-dir build/cov --output-on-failure   # Linux; macOS needs no xvfb-run
scripts/coverage-report.sh build/cov            # report in build/cov/coverage/report, or pass an out-dir
```

`scripts/coverage-report.sh` merges the profiles (`llvm-profdata`), reads every `fa_test_*` program, `factoria` and
`fa_editor_autotest` in one merged `llvm-cov export`, and writes `coverage.md` and `coverage.json` (lines, functions and
regions per module: `engine/<m>/` and `tools/<m>/`, with `tools/common` as `tooling`; test code, `external/`, `tools/fuzz` and
`tools/bench` are not counted) and `html/index.html` (every file, line by line). It finds `llvm-cov` with `xcrun` on macOS and
`llvm-cov-<version>` on Linux (`LLVM_COV` / `LLVM_PROFDATA` override). Only the `fa_test_*` programs, `factoria` and
`fa_editor_autotest` are read: `factoria_player` and the plugin `.so` files are not passed as `-object`, so code only they run
is not counted. A report of a subset of the tests is valid: it counts
only what ran. The CI job `coverage` (Ubuntu, Clang, Debug, the whole suite with the editor autotest) does this on every code
change (ctest with `--parallel 2`, without the `perf` label; it can still go red on a timeout of an instrumented test, and the
report is made anyway from the profiles that exist), writes the table to the job summary and uploads the report as the artifact `coverage-report`. It is informative: it is
not part of `CI result`, so a failure of the job (or a number going down) never blocks a merge.

## Golden images

Rendering tests compare a headless picture with a committed PNG: `engine/render/tests/golden/*.png` (`expect_golden`), and
`tools/cli/tests/golden/` for the menus and the mobile-export tests. There is one file per picture for every backend (Metal,
Direct3D 11, GL on Mesa llvmpipe). The render tests (`fa_test_render`) need a GPU and fail without one, so a host with none runs
`ctest -LE gpu`; the CLI golden tests (menus, mobile export) skip with a message when there is no GPU.

- **A missing golden fails the test.** The message names the file and says how to create it. A test never writes its own
  reference: that compared the picture with itself and passed. To make or change a golden, run the test with
  `FA_UPDATE_GOLDENS=1` (the old spelling `FA_UPDATE_GOLDEN=1` still works), look at the PNG it wrote, and commit it with
  the change that explains it. In that mode the test passes after writing, so a run that updates also hides a regression:
  review `git diff --stat` of the golden folders. On a Mac, Linux and Windows the pictures differ a little (below), so
  update a golden only for a change you meant, and run the test on the other hosts' CI afterwards.
- **Three limits, all of which must hold** (`engine/core/tests/golden_check.h`): the mean absolute error over all channels
  (0.004), the share of pixels with a channel more than 4/255 off (8 %) and the largest single-channel error (0.6). The mean
  alone lets one wrong region pass on a big picture: a missing sprite changes under 1 % of the pixels. The share catches a
  wrong region and the largest error catches one wrong pixel, except in goldens with text, thin lines or nearest-sampled edges
  (single pixels flip between ink and background from one GPU to the next): those use `expect_golden_edges`, which allows a
  largest error of 1.0 and keeps the other two, so there only the mean and the share guard against a missing glyph or edge. The header says where each number
  comes from; raise a limit only with a measurement of a backend, written there.
- **Measure on a backend:** `FA_GOLDEN_REPORT=1 fa_test_render` (or `fa_test_cli`) prints `GOLDEN <file> mean=... share=... max=...` for every
  golden compared. The numbers measured on Metal, llvmpipe and Direct3D 11 (WARP and hardware) are in the header of `golden_check.h`; add a new backend's there.
- **A failing comparison** writes the picture it got next to the golden as `<name>.actual.png`, or in the temp folder when
  that folder cannot be written (a read-only checkout); the failure message gives the path. Those files are git-ignored;
  delete them when done.
- **The white furnace test is not a golden.** `engine/render/tests/furnace_render_tests.cpp` renders a white sphere in a uniform
  environment of every kind the engine has (ambient, environment map, probes, GI, layers, fog, the path tracer on a device that
  traces rays) and asserts numbers on the 8-bit capture (the sphere's mean against the background, the shade across the sphere), so
  it compares no PNG; `FA_FURNACE_PRINT=1 fa_test_render -tc='furnace*'` prints each measurement. What it proves:
  docs/rendering/RENDERING_LIGHTING.md, "The white furnace test".

