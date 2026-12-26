fa_add_module(physics
    DEPS fa_core fa_scene
    PRIVATE_DEPS fa_ext_box2d)
# src/b2_image.cpp reads Box2D's world through its internal headers (snapshot prototype).
target_include_directories(fa_physics PRIVATE ${FA_ROOT}/external/box2d/src)
# Box2D's own headers read as C, with the standard Box2D is built with and without our warnings.
if(MSVC)
    set_source_files_properties(src/b2_joint_sizes.c PROPERTIES COMPILE_OPTIONS "/std:c17;/w")
else()
    set_source_files_properties(src/b2_joint_sizes.c PROPERTIES COMPILE_OPTIONS "-w")
endif()
fa_add_tests(physics)
# The cross-platform replay hash on its own, so CI prints it: `ctest -R physics_determinism -V` (test_determinism.cpp).
if(TARGET fa_test_physics)
    # test_manifold3d.cpp includes the private physics_internal.h, which includes Box2D.
    target_link_libraries(fa_test_physics PRIVATE fa_ext_box2d)
    add_test(NAME physics_determinism COMMAND fa_test_physics "-tc=physics replay*" WORKING_DIRECTORY ${FA_ROOT})
endif()

# The physics facade of a player that fixed its profile without Physics3D (M89): physics.cpp, the 2D back-end and the 2D tile
# navigation, compiled with FA_FEATURES_FIXED=0 and linked WITHOUT the 3D sources. It links only when nothing of the facade still
# reaches detail::Physics3D, Box2D aside: a guard of physics.cpp that does not fold is an undefined reference here, on any host.
# The sources are listed by hand: a new 2D or tile-navigation .cpp that physics.cpp (or a file already here) uses must be added to
# the list below, or this target stops linking. It must link at -O0 too (every 3D use in physics.cpp is an `if constexpr`).
# In a FA_PLAYER_PROFILE=playable tree every target is already built that way (fa_physics itself), so the target is not made there.
if(FA_BUILD_TESTS AND NOT FA_PLAYER_PROFILE STREQUAL "playable")
    set(_fa_phys_src ${CMAKE_CURRENT_SOURCE_DIR}/src)
    add_executable(fa_test_physics_fixed
        tests/programs/fixed/test_physics_fixed.cpp ${FA_ROOT}/cmake/doctest_main.cpp
        ${_fa_phys_src}/physics.cpp ${_fa_phys_src}/physics2d.cpp ${_fa_phys_src}/physics2d_tasks.cpp
        ${_fa_phys_src}/soft2d.cpp ${_fa_phys_src}/tile_shapes2d.cpp ${_fa_phys_src}/cast_shape.cpp ${_fa_phys_src}/nav_grid.cpp ${_fa_phys_src}/nav_tiles.cpp ${_fa_phys_src}/nav_flow.cpp)
    target_compile_definitions(fa_test_physics_fixed PRIVATE FA_FEATURES_FIXED=0)
    target_include_directories(fa_test_physics_fixed PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/include ${_fa_phys_src} ${FA_GENERATED_DIR})
    target_link_libraries(fa_test_physics_fixed PRIVATE fa_core fa_scene fa_ext_box2d fa_ext_doctest fa_warnings)
    add_test(NAME physics_fixed COMMAND fa_test_physics_fixed WORKING_DIRECTORY ${FA_ROOT})
    set_tests_properties(physics_fixed PROPERTIES LABELS "physics")
endif()
