# fa_live: the live link of a development player to the computer (docs/LIVE_EDITS.md): the protocol fa-live/1, shared by
# the developer tools (fa_tooling, the host) and the development player (factoria_player_dev, the device). The shipped
# players never link it (fa_check_not_linked in the top-level CMakeLists.txt).
fa_add_module(live
    DEPS fa_core fa_platform fa_scene fa_script fa_runtime)
fa_add_tests(live)
