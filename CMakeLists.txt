cmake_minimum_required(VERSION 3.24)
# CMake 3.25+: the MSVC debug information format is a property, so ccache can get /Z7 below instead of /Zi.
if(POLICY CMP0141)
    cmake_policy(SET CMP0141 NEW)
endif()

project(FactorIA
    VERSION 0.83.0
    DESCRIPTION "AI-native 2D/3D game engine"
    LANGUAGES C CXX)

if(APPLE)
    enable_language(OBJC OBJCXX)
endif()

# Faster rebuilds when ccache is available (optional; -DFA_CCACHE=OFF turns it off).
# base_dir: paths inside this checkout are hashed relative to the build directory, so git worktrees of the repository
# share one cache. hash_dir=false: for the same reason; the working directory recorded in an object's debug info may
# then name another checkout (debuggers may ask where a source file is).
# Not with MSVC: on a cache hit ccache replays cl's /showIncludes output as it was recorded, with the absolute header
# paths of the checkout that filled the cache, so Ninja would watch another worktree's headers and not rebuild the
# objects that include a header changed here (stale objects: crashes, or tests that pass on old code). GCC and Clang
# hand Ninja a depfile, which ccache writes with paths relative to the build directory: those resolve in each checkout.
# Not with an MSVC in another language either: on a miss Ninja reads cl's /showIncludes lines in the console code page,
# on a hit ccache replays them in UTF-8, so a non-ASCII prefix (Spanish "Nota: inclusión del archivo:") stops matching
# and Ninja records no header dependencies for every object that was a cache hit: stale objects again.
find_program(FA_CCACHE ccache)
if(FA_CCACHE AND MSVC AND CMAKE_CL_SHOWINCLUDES_PREFIX MATCHES "[^ -~]")
    message(STATUS "ccache not used: cl's /showIncludes prefix is not ASCII ('${CMAKE_CL_SHOWINCLUDES_PREFIX}'), and "
        "Ninja would lose header dependencies on cache hits. English cl messages (VSLANG=1033, English language pack) keep it.")
elseif(FA_CCACHE AND NOT CMAKE_CXX_COMPILER_LAUNCHER)
    set(CMAKE_C_COMPILER_LAUNCHER ${FA_CCACHE})
    execute_process(COMMAND ${FA_CCACHE} --version OUTPUT_VARIABLE _fa_ccache_version ERROR_QUIET)
    string(REGEX MATCH "[0-9]+\\.[0-9]+" _fa_ccache_version "${_fa_ccache_version}")
    # Settings as arguments came in ccache 4.8 (Ubuntu 22.04 has 4.5).
    if(_fa_ccache_version VERSION_GREATER_EQUAL 4.8 AND NOT MSVC)
        list(APPEND CMAKE_C_COMPILER_LAUNCHER base_dir=${CMAKE_CURRENT_SOURCE_DIR} hash_dir=false)
    endif()
    set(CMAKE_CXX_COMPILER_LAUNCHER ${CMAKE_C_COMPILER_LAUNCHER})
    # MSVC: ccache cannot cache /Zi (one .pdb shared by all objects of a target); /Z7 keeps debug info in each object.
    set(CMAKE_MSVC_DEBUG_INFORMATION_FORMAT "$<$<CONFIG:Debug,RelWithDebInfo>:Embedded>")
endif()

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)
# MSVC: link the C/C++ runtime statically (external/ included), so the exes run on a clean Windows without the
# Visual C++ Redistributable.
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
# Visual Studio generator: compile a target's sources in parallel (MSBuild otherwise runs one cl per file in turn).
if(CMAKE_GENERATOR MATCHES "Visual Studio")
    add_compile_options(/MP)
endif()

list(APPEND CMAKE_MODULE_PATH ${CMAKE_CURRENT_SOURCE_DIR}/cmake)
include(FactoriaPlatform)   # sets FA_PLATFORM, FA_SOKOL_BACKEND, FA_DESKTOP
include(FactoriaHelpers)    # fa_add_module(), fa_add_tests(), fa_embed_files()
include(FactoriaFuzz)       # FA_FUZZ, fa_add_fuzz_target() (tools/fuzz)
include(FactoriaCoverage)   # FA_COVERAGE (scripts/coverage-report.sh)

# ---- options ----------------------------------------------------------------
option(FA_BUILD_TESTS  "Build unit tests"                                   ON)
option(FA_BUILD_TOOLS  "Build the factoria CLI, MCP server, AI hub, editor" ${FA_DESKTOP})
option(FA_BUILD_EDITOR "Build the visual editor (requires FA_BUILD_TOOLS)"   ${FA_DESKTOP})
option(FA_WARNINGS_AS_ERRORS "Treat engine warnings as errors"              OFF)
# The CI jobs that measure the player (scripts/player-size.sh, docs/design/BUILDING_RELEASE.md "Player size budgets") turn it on: the player's
# link writes a map next to it and the list of the archives it links, so the report says what each library adds.
option(FA_PLAYER_LINK_MAP "Write the player's link map and the list of archives it links (player size report)" OFF)
# The web player built for size (preset web-playable): wasm-opt for size comes from the -Oz of the preset; this option adds what
# the preset's compile flags cannot: Closure on the JS glue (player/CMakeLists.txt) and the data a size-minded web player does without
# (the font cut down to Latin in engine/render/CMakeLists.txt, no api.json in engine/script/CMakeLists.txt). Only read by a web build.
option(FA_WEB_SIZE "Web player: Closure on the JS glue, a Latin-only font, no script API description (preset web-playable)" OFF)
# ctest runs every test with the "Windows file rules" emulation of fa::fs (docs/design/BUILDING_TESTS.md, "Windows file rules in tests"):
# macOS and Linux then find the file bugs that only Windows had (a replace of a file another thread has open, a file time
# that moves in 15.6 ms steps). OFF registers the tests without it; one run: `FA_FS_WINDOWS_RULES=0 ctest ...`.
option(FA_TEST_WINDOWS_FILE_RULES "Run the tests with the Windows file rules emulation (not on Windows)" ON)
# Windows CI: ctest's render_d3d12_raytracing fails instead of skipping when WARP has no DXR tier 1.1 (ci.yml sets it).
option(FA_D3D12_REQUIRE_RT "Windows: the ctest render_d3d12_raytracing fails (instead of skipping) when its WARP cannot trace rays (the CI job)" OFF)
# Windows CI: ctest's render_d3d12_raytracing runs on the D3D12 Agility SDK runtime (ci.yml sets both; engine/render/CMakeLists.txt).
set(FA_D3D12_AGILITY_DIR "" CACHE PATH "Windows: folder with D3D12Core.dll and d3d12SDKLayers.dll (x64) of the NuGet package Microsoft.Direct3D.D3D12; render_d3d12_raytracing runs on them")
set(FA_D3D12_AGILITY_SDK_VERSION "" CACHE STRING "Windows: the D3D12SDKVersion of FA_D3D12_AGILITY_DIR's D3D12Core.dll (package 1.620.2 is 620)")
# The release packages set it (.github/workflows/release.yml): their editor offers the updates published there.
set(FA_UPDATE_REPO "" CACHE STRING "GitHub owner/repo whose Releases the editor updates from (empty: no updates)")

set(FA_ENGINE_VERSION ${PROJECT_VERSION})
set(FA_ROOT ${CMAKE_CURRENT_SOURCE_DIR})

# Linux: the C++ code needs a compiler newer than the oldest distribution the programs must run on (std::format wants GCC
# 13+; the Steam Runtime "sniper", Ubuntu 20.04/22.04 and Debian 11/12 ship libstdc++ 10 to 12). Linking libstdc++ and
# libgcc statically leaves only glibc as a requirement of the program, and the build container's glibc sets how old a
# system it runs on. The `linux-sniper` preset sets this inside the Steam Runtime sniper SDK (scripts/build-sniper.sh); it is
# also what the Linux release packages use (.github/workflows/release.yml).
option(FA_LINUX_STATIC_LIBSTDCXX "Linux: link libstdc++ and libgcc statically (programs that run on systems older than the compiler)" OFF)
if(FA_LINUX_STATIC_LIBSTDCXX AND CMAKE_SYSTEM_NAME STREQUAL "Linux")
    add_link_options(-static-libstdc++ -static-libgcc)
    message(STATUS "FactorIA: libstdc++ and libgcc are linked statically (FA_LINUX_STATIC_LIBSTDCXX)")
endif()

# Linux: one section per function and per data object, so the player's --gc-sections (player/CMakeLists.txt) can drop what
# no game calls. Set for every target (the engine archives and external/ too) because the linker only removes whole sections.
# The Android NDK toolchain already sets both flags, Apple's -dead_strip needs neither; MSVC: below.
if(CMAKE_SYSTEM_NAME STREQUAL "Linux" AND CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
    add_compile_options(-ffunction-sections -fdata-sections)
endif()
# MSVC: the same for data. /OPT:REF only drops COMDATs, and without /Gw a static const array is plain .rdata in every
# object that includes its header: the generated shader headers (shaders/*.glsl.h, reached through renderer_impl.h by
# 16 renderer sources) put about 1.3 MB of SPIR-V and DXBC in each, which made fa_render of the Windows player 28.7 MB.
# /Gw gives every global datum its own COMDAT (REF drops the unreferenced ones, ICF folds identical ones) and
# /Zc:inline stops emitting unreferenced internal functions and data at all.
if(MSVC)
    add_compile_options($<$<COMPILE_LANGUAGE:C,CXX>:/Gw> $<$<COMPILE_LANGUAGE:C,CXX>:/Zc:inline>)
endif()

if(FA_BUILD_TESTS)
    enable_testing()
    # This checkout's paths for tests, in a header rather than -D flags: only the tests that include it differ between
    # git worktrees, so the others share the ccache. Test targets get FA_GENERATED_DIR on their include path.
    set(FA_GENERATED_DIR ${CMAKE_BINARY_DIR}/generated)
    file(CONFIGURE OUTPUT ${FA_GENERATED_DIR}/fa_test_paths.h CONTENT [[
// Generated by CMake (CMakeLists.txt): absolute paths of the checkout this build comes from.
#pragma once
#define FA_REPO_ROOT "@FA_ROOT@"
#define FA_AI_FIXTURES FA_REPO_ROOT "/tools/ai/tests/fixtures"
#define FA_RENDER_GOLDEN_DIR FA_REPO_ROOT "/engine/render/tests/golden"
#define FA_RENDER_DATA_DIR FA_REPO_ROOT "/engine/render/tests/data"
#define FA_VIDEO_FIXTURE FA_REPO_ROOT "/engine/core/tests/data/colors.mpg"
#define FA_VIDEO_LONG_GOP_FIXTURE FA_REPO_ROOT "/engine/core/tests/data/long_gop.mpg"
#define FA_RUNTIME_FIXTURES FA_REPO_ROOT "/engine/runtime/tests/fixtures"
]] @ONLY)
endif()

# ---- floating point: the same source gives the same numbers on more CPUs and compilers (CC/FB-0055) --------------------
# Set for EVERY target, not only fa_physics and fa_scene: inline functions of fa_core's headers (normalize, rotations, quaternion
# maths) are emitted by every module that uses them and the linker keeps ONE copy; if that copy came from a module built
# with other flags, physics would run it. (A Debug test binary did exactly that: its physics differed from Release.)
#  * No contraction: a*b+c is a multiply then an add. Clang on arm64 (macOS, iOS, Android) fuses it by default, GCC does on any
#    CPU with FMA. Emscripten has no FMA (the flag changes nothing); MSVC /fp:precise is its default, set explicitly.
#  * -fmath-errno (Clang; GCC has it already): sin, cos, atan2... stay calls into the C library. Without it Clang folds them with
#    its own arithmetic and merges sin(x) with cos(x) into one sincos call (macOS: __sincosf_stret), which rounds differently
#    from the two calls, so the same source gave different physics at -O0 and -O3.
# Nothing uses -ffast-math. docs/ai-guide/AI_GUIDE_CHECKS.md ("Physics and platforms") says what this does and does not give.
# One genex per language: the Visual Studio generators only accept $<COMPILE_LANGUAGE:> with a single language.
set(_fa_fp_langs C CXX)
if(APPLE)
    list(APPEND _fa_fp_langs OBJC OBJCXX)
endif()
foreach(_lang ${_fa_fp_langs})
    if(MSVC)
        add_compile_options("$<$<COMPILE_LANGUAGE:${_lang}>:/fp:precise>")
    else()
        add_compile_options("$<$<COMPILE_LANGUAGE:${_lang}>:-ffp-contract=off>" "$<$<COMPILE_LANGUAGE:${_lang}>:-fmath-errno>")
    endif()
endforeach()

# ---- sanitizers (FA_SANITIZE; docs/design/BUILDING_TESTS.md, "Sanitizers") --------------------------------------------------------
# Before the first add_subdirectory: the flags reach every target, external/ included.
include(FactoriaSanitize)

# ---- feature profile (FA_PLAYER_PROFILE; docs/design/ARCHITECTURE_CORE.md, "Feature profiles") ----------------------------------
# Also before the first add_subdirectory: a playable tree defines FA_FEATURES_FIXED for every target, so no module is built with another profile.
include(FactoriaFeatures)

# ---- third party ------------------------------------------------------------
find_package(Threads REQUIRED)
add_subdirectory(external)

# ---- engine runtime (ships inside every game) --------------------------------
add_subdirectory(engine/core)       # fa_core      math, log, json, fs, reflection, commands
add_subdirectory(engine/scene)      # fa_scene     ECS world, components, scene/prefab JSON
add_subdirectory(engine/platform)   # fa_platform  window/app loop, headless GPU, input
add_subdirectory(engine/render)     # fa_render    2D + 3D renderer, text, particles, capture
add_subdirectory(engine/physics)    # fa_physics   Box2D 2D physics + simple 3D physics
add_subdirectory(engine/audio)      # fa_audio     mixer, wav/ogg/mp3
add_subdirectory(engine/ui)         # fa_ui        game UI: layout, focus and navigation, widget events
add_subdirectory(engine/services)   # fa_services  platform services: achievements, purchases, cloud saves; the fake backend
add_subdirectory(engine/script)     # fa_script    QuickJS gameplay scripting + test runner
add_subdirectory(engine/runtime)    # fa_runtime   Engine: ties everything, game loop, commands
add_subdirectory(engine/live)       # fa_live      the live link of development players (the shipped ones never link it)
add_subdirectory(player)            # factoria_player: minimal shipping runtime for games

# The Steam backend plugin (platforms/plugins/steam/) is built and run against a mock of the Steamworks library.
if(FA_BUILD_TESTS AND FA_DESKTOP)
    add_subdirectory(platforms/plugins/steam/tests)
endif()

# The Apple backend plugin (platforms/plugins/apple/): the pure parts of its Swift sources, compiled with swiftc on a Mac.
if(FA_BUILD_TESTS AND CMAKE_SYSTEM_NAME STREQUAL "Darwin")
    add_subdirectory(platforms/plugins/apple/tests)
endif()

# ---- developer tools (desktop only) -----------------------------------------
if(FA_BUILD_TOOLS)
    add_subdirectory(tools/toolui)  # fa_toolui  drawing, theme and icons of the tools' own interface (not in the player)
    add_subdirectory(tools/authoring)  # fa_authoring  the commands only developer tools need (not in the player)
    add_subdirectory(tools/common)  # fa_tooling   project scaffolding, validation, feedback, docs
    add_subdirectory(tools/mcp)     # fa_mcp       Model Context Protocol server (stdio)
    add_subdirectory(tools/dap)     # fa_dap      Debug Adapter Protocol server of the script debugger (stdio)
    add_subdirectory(tools/ai)      # fa_ai        AI providers (API keys + Claude Code/Codex CLIs), agent loop
    if(FA_BUILD_EDITOR)
        add_subdirectory(tools/editor)  # fa_editor  ImGui editor with AI assistant panel
    endif()
    add_subdirectory(tools/cli)     # factoria     the single developer binary
    add_subdirectory(tools/bench)   # fa_bench     microbenchmarks with a baseline per machine kind (docs/PERFORMANCE.md)
    add_subdirectory(tools/ltc)     # fa_ltc       the LTC tables of the area lights: the fit, its generator, the CPU reference
endif()

# Fuzz targets: ctests that replay their corpus, or libFuzzer programs with FA_FUZZ (docs/design/BUILDING_TESTS.md, "Fuzzing").
if(FA_DESKTOP AND (FA_BUILD_TESTS OR FA_FUZZ))
    add_subdirectory(tools/fuzz)
endif()

# The feedback server (JavaScript, Cloudflare Worker): only its tests belong to the build, and only when Node is found.
add_subdirectory(tools/feedback-server)

# ---- ThreadSanitizer: the tests that run threads (FA_SANITIZE=thread; label `tsan`) -------------------------------------
# The whole suite under TSan takes hours and most of it is single-threaded, so the CI job linux-tsan (and
# `ctest --preset linux-tsan -L tsan` locally) runs only: the job system and the background reads (core), the jobs engine and the
# background loads (runtime), the audio thread (all of audio), the MCP server (all of mcp) and the WebSocket clients (the cases "websocket*" of platform). The full
# binaries stay registered too. (engine/audio, engine/platform and tools/mcp register their own tests: a test is only visible in its
# own directory.)
if(FA_SANITIZE_THREAD AND FA_BUILD_TESTS)
    if(TARGET fa_test_core)
        add_test(NAME tsan_core COMMAND fa_test_core "-tc=jobs*,background io*" WORKING_DIRECTORY ${FA_ROOT})
    endif()
    if(TARGET fa_test_runtime)
        add_test(NAME tsan_runtime COMMAND fa_test_runtime "-tc=jobs engine*,background load*" WORKING_DIRECTORY ${FA_ROOT})
    endif()
    foreach(_t tsan_core tsan_runtime)
        if(TEST ${_t})
            set_property(TEST ${_t} PROPERTY LABELS tsan)
        endif()
    endforeach()
endif()

# The player ships to players: it must not link the commands of the developer tools (tools/authoring), through any chain.
fa_check_not_linked(factoria_player fa_authoring)
fa_check_not_linked(factoria_player_main fa_authoring)
fa_check_not_linked(factoria_player_vulkan fa_authoring)  # when FA_PLAYER_VULKAN builds it
# Nor the live link: only factoria_player_dev connects to a computer (docs/LIVE_EDITS.md).
fa_check_not_linked(factoria_player fa_live)
fa_check_not_linked(factoria_player_main fa_live)
fa_check_not_linked(factoria_player_vulkan fa_live)
# Nor the developer tools' own interface (tools/toolui).
fa_check_not_linked(factoria_player fa_toolui)
fa_check_not_linked(factoria_player_main fa_toolui)
fa_check_not_linked(factoria_player_vulkan fa_toolui)

# fa_check_not_linked itself: a configure-only project where a target reaches the forbidden library directly, through a
# chain and inside generator expressions must fail with the message (cmake/tests/check_not_linked_test.cmake).
if(FA_BUILD_TESTS)
    add_test(NAME cmake_check_not_linked
        COMMAND ${CMAKE_COMMAND} -DFA_ROOT=${FA_ROOT} -DWORK=${CMAKE_BINARY_DIR}/cmake_check_not_linked
                "-DGEN=${CMAKE_GENERATOR}" "-DMAKE_PROGRAM=${CMAKE_MAKE_PROGRAM}"
                -P ${FA_ROOT}/cmake/tests/check_not_linked_test.cmake)
    set_tests_properties(cmake_check_not_linked PROPERTIES TIMEOUT 120 LABELS "size")
endif()

# The tests that run in a tree built with FA_PLAYER_PROFILE=playable (preset linux-playable, `ctest -L playable`; the CI job
# linux-playable): the module suites that do not need a window or a GPU, with the cases of cmake/playable_skip.txt left out by
# cmake/doctest_main.cpp, and the example games that need no 3D or 3D physics. A test that opens a window, needs a
# graphics API (render, render_*), the editor or the full set of tools (tooling_*, cli_*) is not here: the full tree runs it.
# docs/design/BUILDING_TESTS.md, "The playable tree".
if(FA_BUILD_TESTS AND FA_PLAYER_PROFILE STREQUAL "playable")
    include(PlayableTests)
endif()
