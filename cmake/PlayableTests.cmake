# Adds the ctest label `playable` to the tests that run in a playable tree (FA_PLAYER_PROFILE=playable); included last by the
# root CMakeLists.txt, after every test is defined. See the note there and docs/design/BUILDING_TESTS.md, "The playable tree".
# A test is only visible in the directory that defines it, so each group names its directory (set_property(TEST ... DIRECTORY),
# CMake 3.28; a playable tree with tests is a CI and developer tree, never the minimum the engine builds with).
if(CMAKE_VERSION VERSION_LESS 3.28)
    message(FATAL_ERROR "FA_PLAYER_PROFILE=playable with FA_BUILD_TESTS needs CMake 3.28 or newer to label its tests (this is ${CMAKE_VERSION}). "
        "Install a newer CMake, or build with -DFA_BUILD_TESTS=OFF.")
endif()

# fa_playable_label(<directory> <tests...>): the label on those tests of that directory (CMake stops when one does not exist,
# which is how a renamed test shows).
function(fa_playable_label dir)
    foreach(t IN LISTS ARGN)
        set_property(TEST ${t} DIRECTORY ${FA_ROOT}/${dir} APPEND PROPERTY LABELS playable)
    endforeach()
endfunction()

# The module suites (their cases that need a cut feature are in cmake/playable_skip.txt) and the 2D example games that need no
# 3D mesh or 3D physics (the Animator and the tilemap generator are in the playable profile since P10). Not here, and why
# (docs/design/BUILDING_TESTS.md, "The playable tree"): physics_determinism and det_probe_hashes (3D replays: no case would run),
# the `_graphics_same_hash` tests (they take screenshots, a development command), and the `_test` of burrow-brigade,
# lantern-keep, neon-swarm and tidewater-market (their scripts call platform.reset or songs).
fa_playable_label(engine/core core)
fa_playable_label(engine/scene scene scene_playable det_replay_hashes)
fa_playable_label(engine/physics physics)
fa_playable_label(engine/audio audio)
fa_playable_label(engine/ui ui)
fa_playable_label(engine/services services)
fa_playable_label(engine/platform platform)
fa_playable_label(engine/script script)
fa_playable_label(engine/runtime runtime_1 runtime_2 runtime_3 runtime_4)
foreach(ex block-push burrow-brigade ember-descent lantern-keep neon-swarm sky-hopper tidewater-market)
    fa_playable_label(tools/cli example_${ex}_validate)
endforeach()
fa_playable_label(tools/cli example_block-push_test example_ember-descent_test example_sky-hopper_test)
# Their perf budgets (ember-descent has none; tidewater-market has one per scene: tools/cli/tests/perf/tidewater-market*.perf.json).
fa_playable_label(tools/cli example_block-push_perf example_burrow-brigade_perf example_lantern-keep_perf example_neon-swarm_perf
    example_sky-hopper_perf example_tidewater-market_perf example_tidewater-market-game_perf example_tidewater-market-title_perf)
