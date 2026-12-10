# FA_PLAYER_PROFILE: which features of the engine every target of this tree carries (engine/core/include/fa/core/features.h,
# docs/design/ARCHITECTURE_CORE.md, "Feature profiles").
#
#   -DFA_PLAYER_PROFILE=full       (the default) every feature; the profile is a run-time value (CLI, editor, tests) and nothing
#                                  is defined, so desktop and installed-game builds are exactly what they were.
#   -DFA_PLAYER_PROFILE=playable   the small player of a playable ad (preset web-playable): FA_FEATURES_FIXED is defined for EVERY
#                                  target, external/ included (this file is included before add_subdirectory(external)), so
#                                  fa::player_features().has(X) is a compile-time constant and the compiler drops the code behind
#                                  a feature the profile lacks. A tree never mixes modules built with two profiles.
#
# The mask of `playable` below is FeatureSet::playable().mask() (core/features.h): the core test "the profile of this build" fails
# in a playable tree when the two differ. A new Feature that belongs to the playable core changes both.

set(FA_PLAYER_PROFILE "full" CACHE STRING "Feature profile of the player: 'full' (every feature) or 'playable' (the small player of a playable ad).")
set_property(CACHE FA_PLAYER_PROFILE PROPERTY STRINGS "full" "playable")

set(FA_FEATURES_PLAYABLE_MASK 0)

if(FA_PLAYER_PROFILE STREQUAL "full")
    # Nothing to define: the profile is decided at run time.
elseif(FA_PLAYER_PROFILE STREQUAL "playable")
    add_compile_definitions(FA_FEATURES_FIXED=${FA_FEATURES_PLAYABLE_MASK})
    message(STATUS "FA_PLAYER_PROFILE=playable: FA_FEATURES_FIXED=${FA_FEATURES_PLAYABLE_MASK} for every target")
else()
    message(FATAL_ERROR "FA_PLAYER_PROFILE='${FA_PLAYER_PROFILE}' is not a profile.\n"
        "  Allowed values: 'full' (every feature, the default) or 'playable' (the small player of a playable ad).\n"
        "  The preset web-playable sets 'playable' (CMakePresets.json).")
endif()
