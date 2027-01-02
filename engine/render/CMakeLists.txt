fa_add_module(render
    DEPS fa_core fa_scene fa_platform
    PRIVATE_DEPS fa_ext_sokol fa_ext_stb fa_ext_cgltf fa_ext_basisu_transcoder fa_ext_harfbuzz fa_ext_sheenbidi)

# Built-in fonts are embedded in the binary (namespace fa_render_fonts, header embedded_fonts.h).
# The web player built for size (FA_WEB_SIZE, preset web-playable) embeds assets/fonts/web/DejaVuSans.ttf instead: the same font cut down
# to Latin, Latin-1, Latin Extended-A and common punctuation (47 KB instead of 760 KB; assets/fonts/web/README.txt says how it was made, and
# font_subset_tests.cpp checks what it covers). Any other script needs a font of the game (Text.font, fallbackFonts). PressStart2P stays
# whole: its license reserves the font name, so a cut-down copy could not keep it, and it is 118 KB.
if(FA_WEB_SIZE AND EMSCRIPTEN)
    fa_embed_files(fa_render fa_render_fonts embedded_fonts
        FILES ${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/web/DejaVuSans.ttf
              ${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/PressStart2P-Regular.ttf
        BASE ${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts)
else()
    fa_embed_files(fa_render fa_render_fonts embedded_fonts
        FILES ${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/DejaVuSans.ttf
              ${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts/PressStart2P-Regular.ttf
        BASE ${CMAKE_CURRENT_SOURCE_DIR}/assets/fonts)
endif()

# fa::material_template_hash(kind): SHA-256 of the template files of one material kind, the value the tooling writes into
# every material twin of that kind (fa/tooling/shaders.h shader_template_hash(kind) returns it): per file, by name,
# "<name>\n<sha256 of content>\n", all hashed, with CRs removed so that every checkout gives the same value (.gitattributes
# also checks the shaders out with LF). Each kind hashes only its own files, so editing the sprite template leaves every
# mesh twin valid. THE LISTS ARE EXPLICIT and must equal template_file_names() of tools/common/src/shaders_generate.cpp (a
# test compares both). The mesh template @includes light_data.glsl, light_loop.glsl, ltc.glsl, shadow_common.glsl, brdf_layers.glsl and pv_read.glsl (the lighting,
# M73-P0 and the material layers of M73.6: docs/design/ARCHITECTURE_RENDERING_LIGHTING.md), so a change to any of them changes the mesh hash.
# mesh_morph.glsl (M108.1) holds the morph target vertex stages every mesh material also compiles; a mode "full" material has none (its own
# vertex stage has no variant), so the full list does not name it.
set(FA_TEMPLATE_FILES_MESH mesh_common.glsl mesh_morph.glsl light_data.glsl light_loop.glsl ltc.glsl shadow_common.glsl brdf_layers.glsl pv_read.glsl)
# A mesh material in "full" mode (its own vertex and fragment stage, docs/shaders/SHADERS_FULL.md) is built from mesh_common.glsl's blocks plus
# mesh_full_common.glsl; its twin carries this hash (no snippet twin is made stale by a change to the full-shader template).
set(FA_TEMPLATE_FILES_MESH_FULL mesh_common.glsl light_data.glsl light_loop.glsl ltc.glsl shadow_common.glsl brdf_layers.glsl pv_read.glsl mesh_full_common.glsl)
# The sprite template @includes color_space.glsl, light_cookie.glsl, light_shadow.glsl and quad_fx.glsl (the other programs that use them include them too), so a
# change to any of them changes the sprite hash.
set(FA_TEMPLATE_FILES_SPRITE color_space.glsl light_cookie.glsl light_shadow.glsl quad_common.glsl quad_fx.glsl)
# The sky template @includes color_space.glsl (fa_scene_rgb), so a change to it changes the sky hash too.
set(FA_TEMPLATE_FILES_SKY color_space.glsl sky_common.glsl)
set(FA_TEMPLATE_FILES_POST post_common.glsl)
set(FA_TEMPLATE_FILES_COMPUTE compute_common.glsl)
# The light function template (material kind "light", Light.function) @includes color_space.glsl.
set(FA_TEMPLATE_FILES_LIGHT color_space.glsl light_func_common.glsl)
set(FA_TEMPLATE_DEFINITIONS "")
foreach(kind MESH MESH_FULL SPRITE SKY POST COMPUTE LIGHT)
    set(list "")
    foreach(n ${FA_TEMPLATE_FILES_${kind}})
        set(f ${CMAKE_CURRENT_SOURCE_DIR}/shaders/${n})
        file(READ ${f} c)
        string(REPLACE "\r" "" c "${c}")
        string(SHA256 h "${c}")
        string(APPEND list "${n}\n${h}\n")
        set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS ${f})
    endforeach()
    if(list STREQUAL "")
        set(FA_TEMPLATE_HASH_${kind} "")
    else()
        string(SHA256 FA_TEMPLATE_HASH_${kind} "${list}")
    endif()
    # A kind without a template (compute) defines nothing: an empty quoted define is not portable (material_template_hash returns {}).
    if(NOT list STREQUAL "")
        list(APPEND FA_TEMPLATE_DEFINITIONS "FA_TEMPLATE_HASH_${kind}=\"${FA_TEMPLATE_HASH_${kind}}\"")
    endif()
endforeach()
set_source_files_properties(src/custom_shader.cpp PROPERTIES COMPILE_DEFINITIONS "${FA_TEMPLATE_DEFINITIONS}")

# Third-party implementation TUs: no warnings.
if(MSVC)
    set_source_files_properties(src/stb_impl.cpp PROPERTIES COMPILE_OPTIONS "/w")
else()
    set_source_files_properties(src/stb_impl.cpp PROPERTIES COMPILE_OPTIONS "-w")
endif()
if(APPLE)
    set_source_files_properties(src/readback_metal.mm src/gpu_info_metal.mm src/metalfx_apple.mm src/gpu/metal_accel_apple.mm src/gpu/metal_texture_table_apple.mm PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
endif()

# REQUIRE a GPU (Gfx::ok): a host without one runs `ctest -LE gpu`. The Vulkan ray tracing cases are left out of this
# whole-module run: they have the ctest entry render_vulkan_raytracing below (lavapipe compiles and runs their kernels on
# the CPU, so a second run there is time spent twice).
# PARTS: in one process the suite takes more than the 600 s CI gives a test on its macOS runner.
# Eight on Windows: a crash in Direct3D ends its part, and the cases after it do not run.
set(render_parts 4)
if(WIN32)
    set(render_parts 8)
endif()
fa_add_tests(render PARTS ${render_parts} LABELS gpu ARGS --fa-files-exclude=vulkan_raytracing_tests.cpp)
# The allocation counter of the audio tests (the streaming tests count the allocations of a frame).
if(TARGET fa_test_render)
    target_sources(fa_test_render PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/../audio/tests/alloc_counter.cpp)
endif()
# Under ASan + UBSan these tests are among the heaviest of the suite (llvmpipe, many threads): PROCESSORS 2 makes `ctest
# --parallel 4` give each two of the four slots, so at most two of the heaviest run at once (the CI runner died
# with four heavy tests at once; scripts/ctest_shard.py).
if(FA_SANITIZE_ADDRESS AND TARGET fa_test_render)
    set_tests_properties(render_1 render_2 render_3 render_4 PROPERTIES PROCESSORS 2)
endif()
# The CPU core of the frame graph needs no GPU: its tests also run on a host that runs `ctest -LE gpu`.
if(TARGET fa_test_render)
    add_test(NAME render_frame_graph_core
        COMMAND fa_test_render --fa-files=frame_graph_tests.cpp
        WORKING_DIRECTORY ${FA_ROOT})
    # The GPU interface (src/gpu/): RecordingDevice and the conversions need no GPU; the SokolDevice case skips itself.
    add_test(NAME render_gpu_interface_core
        COMMAND fa_test_render --fa-files=gpu_interface_tests.cpp
        WORKING_DIRECTORY ${FA_ROOT})
    # The engine's own D3D12 backend (src/gpu/d3d12_*): on Windows its cases run on WARP with the debug layer (and say
    # so and pass when this Windows has neither); elsewhere one case checks the factory's error.
    add_test(NAME render_d3d12_device
        COMMAND fa_test_render --fa-files=d3d12_device_tests.cpp
        WORKING_DIRECTORY ${FA_ROOT})
    # Its ray tracing (M79 P1d, src/gpu/d3d12_accel.* and d3d12_raytracing_win32.cpp): the neutral checks on every host;
    # on Windows a WARP device builds, traces (rt_probe), refits, compacts and rebuilds, or says so and passes when its
    # WARP has no DXR tier 1.1 (a failure with FA_D3D12_REQUIRE_RT=1, which -DFA_D3D12_REQUIRE_RT=ON sets on this ctest
    # alone: the Windows CI job configures with it, so the whole-suite `render` run never fails for it). FA_WARP_DIR (a folder with
    # the d3d10warp.dll of the Microsoft.Direct3D.WARP NuGet package, which every Windows CI shard exports when the
    # runner's WARP is older) is loaded before its first device: this file runs alone here, so no earlier case of the
    # process has loaded another WARP (in the whole-suite `render` run one may have, and the case then skips).
    #
    # FA_D3D12_AGILITY_DIR + FA_D3D12_AGILITY_SDK_VERSION (the Windows CI job; docs/design/BUILDING_TESTS.md): this ctest runs
    # a program of its own, fa_test_render_d3d12_rt, the same file on the D3D12 Agility SDK runtime (D3D12Core.dll and
    # d3d12SDKLayers.dll of the NuGet package Microsoft.Direct3D.D3D12, copied to D3D12/ beside it). The NuGet WARP is built
    # for a newer runtime than the in-box one of Windows Server 2022 and misses every ray there. The program exports the SDK
    # version, which makes D3D12 load that folder or fail (no fallback to the system's runtime), so it is a program of its
    # own: fa_test_render and every other test keep the system's runtime, the one a game on a player's machine has.
    set(FA_D3D12_RT_TEST_EXE fa_test_render)
    if(FA_D3D12_AGILITY_DIR OR FA_D3D12_AGILITY_SDK_VERSION)
        if(NOT WIN32 OR NOT FA_D3D12_AGILITY_DIR OR NOT FA_D3D12_AGILITY_SDK_VERSION)
            message(FATAL_ERROR "FA_D3D12_AGILITY_DIR and FA_D3D12_AGILITY_SDK_VERSION go together, on Windows: the folder with "
                "D3D12Core.dll and d3d12SDKLayers.dll (x64) of the NuGet package Microsoft.Direct3D.D3D12, and its D3D12SDKVersion "
                "(the middle number of the package version: 1.620.2 is 620).")
        endif()
        if(NOT FA_D3D12_AGILITY_SDK_VERSION MATCHES "^[1-9][0-9]*$")
            message(FATAL_ERROR "FA_D3D12_AGILITY_SDK_VERSION is '${FA_D3D12_AGILITY_SDK_VERSION}', not a number above zero "
                "without leading zeros (C++ would read 0620 as octal): it is the "
                "D3D12SDKVersion the program exports, the middle number of the NuGet package version (1.620.2 is 620).")
        endif()
        foreach(dll D3D12Core.dll d3d12SDKLayers.dll)
            if(NOT EXISTS "${FA_D3D12_AGILITY_DIR}/${dll}")
                message(FATAL_ERROR "FA_D3D12_AGILITY_DIR (${FA_D3D12_AGILITY_DIR}) has no ${dll}: it is the bin/x64 folder of the "
                    "NuGet package Microsoft.Direct3D.D3D12 (docs/design/BUILDING_TESTS.md, \"D3D12 tests\").")
            endif()
        endforeach()
        add_executable(fa_test_render_d3d12_rt
            ${CMAKE_CURRENT_SOURCE_DIR}/tests/d3d12_raytracing_tests.cpp
            ${FA_ROOT}/tools/ci/agility/d3d12_agility_exports.cpp
            ${FA_ROOT}/cmake/doctest_main.cpp)
        target_link_libraries(fa_test_render_d3d12_rt PRIVATE fa_render fa_ext_doctest fa_warnings)
        target_include_directories(fa_test_render_d3d12_rt PRIVATE ${FA_GENERATED_DIR} ${CMAKE_CURRENT_SOURCE_DIR}/src)
        target_compile_definitions(fa_test_render_d3d12_rt PRIVATE FA_D3D12_AGILITY_SDK_VERSION=${FA_D3D12_AGILITY_SDK_VERSION})
        add_custom_command(TARGET fa_test_render_d3d12_rt POST_BUILD
            COMMAND ${CMAKE_COMMAND} -E make_directory "$<TARGET_FILE_DIR:fa_test_render_d3d12_rt>/D3D12"
            COMMAND ${CMAKE_COMMAND} -E copy_if_different "${FA_D3D12_AGILITY_DIR}/D3D12Core.dll"
                    "${FA_D3D12_AGILITY_DIR}/d3d12SDKLayers.dll" "$<TARGET_FILE_DIR:fa_test_render_d3d12_rt>/D3D12"
            VERBATIM)
        set(FA_D3D12_RT_TEST_EXE fa_test_render_d3d12_rt)
    endif()
    add_test(NAME render_d3d12_raytracing
        COMMAND ${FA_D3D12_RT_TEST_EXE} --fa-files=d3d12_raytracing_tests.cpp
        WORKING_DIRECTORY ${FA_ROOT})
    if(FA_D3D12_REQUIRE_RT)
        # APPEND: add_test (cmake/FactoriaHelpers.cmake) already put its own variables in ENVIRONMENT.
        set_property(TEST render_d3d12_raytracing APPEND PROPERTY ENVIRONMENT "FA_D3D12_REQUIRE_RT=1")
    endif()
    # Its DirectStorage reads of game.pak into buffers and textures (src/gpu/d3d12_pack_reads_win32.cpp): with the DLLs
    # of `factoria setup directstorage` (FA_DIRECTSTORAGE_DIR) DirectStorage writes them, else the CPU fallback does (the
    # DirectStorage cases say so and pass, or fail with FA_DIRECTSTORAGE_REQUIRE=1).
    add_test(NAME render_d3d12_pack_reads
        COMMAND fa_test_render --fa-files=d3d12_pack_reads_tests.cpp
        WORKING_DIRECTORY ${FA_ROOT})
    # The engine's own Vulkan backend (src/gpu/vulkan_*): its cases run on the machine's Vulkan device (MoltenVK on
    # macOS; Mesa's lavapipe on the Linux CI job, which installs it and the validation layers and sets
    # FA_VULKAN_REQUIRE=1 so a skip fails) with the validation layer and its synchronization validation, and say so and
    # pass where there is no loader or no device; where the backend is not built one case checks the factory's error.
    add_test(NAME render_vulkan_device
        COMMAND fa_test_render --fa-files=vulkan_device_tests.cpp
        WORKING_DIRECTORY ${FA_ROOT})
    # Its ray tracing (M79, src/gpu/vulkan_raytracing.cpp): the caps and the descriptor set move without a device, the
    # refusals of a device without ray tracing, and on one with VK_KHR_acceleration_structure and VK_KHR_ray_query the
    # rt_probe kernel against a CPU trace. A device without them skips the tracing cases, a failure under
    # FA_VULKAN_REQUIRE_RT=1 (the Linux CI job: Mesa 25.2's lavapipe). Lavapipe compiles and runs the kernels on the CPU
    # of a loaded 4-vCPU runner: the timeout is a safety net far above the seconds the cases take (measured on Mesa 25.2.8
    # lavapipe: about 1 s with every core and 2 s on one core, against 600 s).
    add_test(NAME render_vulkan_raytracing
        COMMAND fa_test_render --fa-files=vulkan_raytracing_tests.cpp
        WORKING_DIRECTORY ${FA_ROOT})
    set_tests_properties(render_vulkan_raytracing PROPERTIES TIMEOUT 600)
    # Native access for vendor SDKs (M78): the neutral checks and the sokol device, then raw commands recorded between
    # begin_native and end_native on Vulkan and on D3D12 (WARP), and the device hooks (vulkan_hooks_tests.cpp, the
    # D3D12 ones in d3d12_native_tests.cpp), under the same skip rules as the two backends' cases.
    add_test(NAME render_gpu_native
        COMMAND fa_test_render
            --fa-files=gpu_native_tests.cpp,vulkan_native_tests.cpp,vulkan_hooks_tests.cpp,d3d12_native_tests.cpp
        WORKING_DIRECTORY ${FA_ROOT})
endif()
# The Vulkan backend (src/gpu/vulkan_*.cpp): built on Linux, Windows and Android, and on macOS for its tests only (through
# MoltenVK; never a macOS product backend); not on the web or iOS. No Vulkan library is linked: the sources compile with
# VK_NO_PROTOTYPES against the vendored Khronos headers and open the system's loader at run time.
if(FA_PLATFORM STREQUAL "linux" OR FA_PLATFORM STREQUAL "windows" OR FA_PLATFORM STREQUAL "android" OR
   FA_PLATFORM STREQUAL "macos")
    set(FA_VULKAN_BACKEND_DEFAULT ON)
else()
    set(FA_VULKAN_BACKEND_DEFAULT OFF)
endif()
option(FA_VULKAN_BACKEND "Build the engine's own Vulkan backend (fa::gpu::make_vulkan_device)" ${FA_VULKAN_BACKEND_DEFAULT})
if(FA_VULKAN_BACKEND AND (FA_PLATFORM STREQUAL "web" OR FA_PLATFORM STREQUAL "ios"))
    message(STATUS "FactorIA: FA_VULKAN_BACKEND is not built for ${FA_PLATFORM}")
    set(FA_VULKAN_BACKEND OFF)
endif()
if(FA_VULKAN_BACKEND)
    foreach(t fa_render fa_test_render)
        if(TARGET ${t})
            target_compile_definitions(${t} PRIVATE FA_VULKAN_BACKEND=1 VK_NO_PROTOTYPES)
            target_include_directories(${t} SYSTEM PRIVATE ${FA_ROOT}/external/vulkan_headers/include)
        endif()
    endforeach()
    if(FA_PLATFORM STREQUAL "linux" OR FA_PLATFORM STREQUAL "android")
        target_link_libraries(fa_render PRIVATE ${CMAKE_DL_LIBS})  # dlopen of libvulkan.so.1
    endif()
endif()
# The renderer on the Vulkan backend (make_device(Backend::Vulkan), RendererDesc::backend): fa_render compiles the SPIR-V
# of every built-in shader (FA_SHADERS_SPIRV opens its guard in the generated headers), about 3.4 MB. AUTO (the
# default, worked out again at every configure): ON on Windows, where one player carries D3D11, D3D12 and Vulkan; on
# Linux, Android and macOS it follows FA_BUILD_TESTS, so the render tests draw a frame on Vulkan (lavapipe, MoltenVK)
# while a build without tests (the release players and editor) carries no SPIR-V; OFF on the web and iOS. ON or OFF
# overrides it. Needs FA_VULKAN_BACKEND.
set(FA_RENDER_VULKAN AUTO CACHE STRING
    "The renderer draws on the Vulkan backend (fa_render carries the SPIR-V of its shaders): AUTO, ON or OFF")
set_property(CACHE FA_RENDER_VULKAN PROPERTY STRINGS AUTO ON OFF)
string(TOUPPER "${FA_RENDER_VULKAN}" _fa_render_vulkan_mode)
if(_fa_render_vulkan_mode STREQUAL "AUTO")
    if(FA_PLATFORM STREQUAL "windows")
        set(_fa_render_vulkan ON)
    elseif(FA_PLATFORM STREQUAL "linux" OR FA_PLATFORM STREQUAL "android" OR FA_PLATFORM STREQUAL "macos")
        set(_fa_render_vulkan ${FA_BUILD_TESTS})
    else()
        set(_fa_render_vulkan OFF)
    endif()
elseif(FA_RENDER_VULKAN)
    set(_fa_render_vulkan ON)
else()
    set(_fa_render_vulkan OFF)
endif()
if(_fa_render_vulkan AND NOT FA_VULKAN_BACKEND)
    message(STATUS "FactorIA: FA_RENDER_VULKAN needs FA_VULKAN_BACKEND, which is off: the renderer has no Vulkan")
    set(_fa_render_vulkan OFF)
endif()
message(STATUS "FactorIA: the renderer on Vulkan (FA_RENDER_VULKAN ${FA_RENDER_VULKAN}): ${_fa_render_vulkan}")
if(_fa_render_vulkan)
    target_compile_definitions(fa_render PRIVATE FA_RENDER_VULKAN=1 FA_SHADERS_SPIRV)
    # The tests ask whether the renderer has Vulkan; a test file that needs the SPIR-V defines FA_SHADERS_SPIRV itself.
    if(TARGET fa_test_render)
        target_compile_definitions(fa_test_render PRIVATE FA_RENDER_VULKAN=1)
    endif()
endif()
# The Vulkan player of Linux and Android (M77-P9e2, docs/RENDERING.md "Choosing the GPU backend"): factoria_player_vulkan
# (libfactoria_player_vulkan.so) draws with Vulkan and hands over to factoria_player (OpenGL) when Vulkan cannot start, so
# the OpenGL player stays as small as it was. Its renderer is fa_render with FA_RENDER_VULKAN: target fa_render_vulkan.
# Where fa_render has it already (a build with the tests), fa_render_vulkan adds nothing. Otherwise it is an OBJECT library
# of only the sources whose code depends on the defines (the ones that include a generated shaders/*.glsl.h, directly or
# through a header such as renderer_impl.h, and the ones that test FA_RENDER_VULKAN or FA_SHADERS_SPIRV), compiled with
# fa_render's flags plus the defines. The player links those objects before libfa_render.a, so the linker takes them and
# never pulls the archive's members of the same sources (a symbol defined twice fails the link loudly). The list is worked
# out at configure time: a source that starts including a shader header joins it at the next configure (CI configures
# from scratch).
set(FA_PLAYER_VULKAN_DEFAULT OFF)
if(FA_VULKAN_BACKEND AND (FA_PLATFORM STREQUAL "linux" OR FA_PLATFORM STREQUAL "android"))
    set(FA_PLAYER_VULKAN_DEFAULT ON)
endif()
option(FA_PLAYER_VULKAN "Build the Vulkan player of Linux and Android (factoria_player_vulkan) next to the OpenGL one"
       ${FA_PLAYER_VULKAN_DEFAULT})
# macOS only when asked for (-DFA_PLAYER_VULKAN=ON): a check of the build on a Mac, never a macOS product (MoltenVK).
if(FA_PLAYER_VULKAN AND (NOT FA_VULKAN_BACKEND OR NOT (FA_PLATFORM STREQUAL "linux" OR FA_PLATFORM STREQUAL "android" OR
                                                       FA_PLATFORM STREQUAL "macos")))
    message(STATUS "FactorIA: FA_PLAYER_VULKAN is for Linux and Android with FA_VULKAN_BACKEND: no Vulkan player")
    set(FA_PLAYER_VULKAN OFF)
endif()
set(FA_PLAYER_VULKAN ${FA_PLAYER_VULKAN} PARENT_SCOPE)
if(FA_PLAYER_VULKAN AND _fa_render_vulkan)
    add_library(fa_render_vulkan INTERFACE)
    message(STATUS "FactorIA: the Vulkan player uses fa_render as it is (it has FA_RENDER_VULKAN)")
elseif(FA_PLAYER_VULKAN)
    file(GLOB_RECURSE _fa_rv_headers ${CMAKE_CURRENT_SOURCE_DIR}/src/*.h)
    file(GLOB_RECURSE _fa_rv_sources ${CMAKE_CURRENT_SOURCE_DIR}/src/*.cpp)
    _fa_filter_platform_sources(_fa_rv_sources ${_fa_rv_sources})
    set(_fa_rv_marker "\n[ \t]*#[ \t]*(if|ifdef|ifndef|elif)[^\n]*(FA_RENDER_VULKAN|FA_SHADERS_SPIRV)")
    # The generated shader headers depend on FA_SHADERS_SPIRV by construction (and are megabytes: not read).
    set(_fa_rv_names "")
    set(_fa_rv_rest "")
    set(_fa_rv_i 0)
    foreach(h ${_fa_rv_headers})
        get_filename_component(n ${h} NAME)
        if(n MATCHES "\\.glsl\\.h$")
            list(APPEND _fa_rv_names ${n})
            continue()
        endif()
        file(READ ${h} t)
        set(t "\n${t}")
        if(t MATCHES "${_fa_rv_marker}")
            list(APPEND _fa_rv_names ${n})
            continue()
        endif()
        string(REGEX MATCHALL "#[ \t]*include[ \t]*\"[^\"]+\"" incs "${t}")
        string(REGEX REPLACE "#[ \t]*include[ \t]*\"([^\"]*/)?([^\"/]+)\"" "\\2" incs "${incs}")
        math(EXPR _fa_rv_i "${_fa_rv_i} + 1")
        set(_fa_rv_name_${_fa_rv_i} ${n})
        set(_fa_rv_incs_${_fa_rv_i} ${incs})
        list(APPEND _fa_rv_rest ${_fa_rv_i})
    endforeach()
    # Headers that include a variant header are variant too, until nothing more is added.
    set(_fa_rv_changed ON)
    while(_fa_rv_changed)
        set(_fa_rv_changed OFF)
        set(_fa_rv_left "")
        foreach(i ${_fa_rv_rest})
            set(hit OFF)
            foreach(inc ${_fa_rv_incs_${i}})
                if(inc IN_LIST _fa_rv_names)
                    set(hit ON)
                    break()
                endif()
            endforeach()
            if(hit)
                list(APPEND _fa_rv_names ${_fa_rv_name_${i}})
                set(_fa_rv_changed ON)
            else()
                list(APPEND _fa_rv_left ${i})
            endif()
        endforeach()
        set(_fa_rv_rest ${_fa_rv_left})
    endwhile()
    set(_fa_rv_variant "")
    foreach(c ${_fa_rv_sources})
        file(READ ${c} t)
        set(t "\n${t}")
        set(hit OFF)
        if(t MATCHES "${_fa_rv_marker}")
            set(hit ON)
        else()
            string(REGEX MATCHALL "#[ \t]*include[ \t]*\"[^\"]+\"" incs "${t}")
            string(REGEX REPLACE "#[ \t]*include[ \t]*\"([^\"]*/)?([^\"/]+)\"" "\\2" incs "${incs}")
            foreach(inc ${incs})
                if(inc IN_LIST _fa_rv_names)
                    set(hit ON)
                    break()
                endif()
            endforeach()
        endif()
        if(hit)
            list(APPEND _fa_rv_variant ${c})
        endif()
    endforeach()
    list(LENGTH _fa_rv_variant _fa_rv_count)
    list(LENGTH _fa_rv_sources _fa_rv_total)
    message(STATUS "FactorIA: the Vulkan player compiles ${_fa_rv_count} of the ${_fa_rv_total} fa_render sources again with FA_RENDER_VULKAN")
    add_library(fa_render_vulkan OBJECT ${_fa_rv_variant})
    target_include_directories(fa_render_vulkan PRIVATE $<TARGET_PROPERTY:fa_render,INCLUDE_DIRECTORIES>)
    target_include_directories(fa_render_vulkan SYSTEM PRIVATE ${FA_ROOT}/external/vulkan_headers/include)
    target_compile_definitions(fa_render_vulkan PRIVATE $<TARGET_PROPERTY:fa_render,COMPILE_DEFINITIONS>
                               FA_RENDER_VULKAN=1 FA_SHADERS_SPIRV)
    target_compile_options(fa_render_vulkan PRIVATE $<TARGET_PROPERTY:fa_render,COMPILE_OPTIONS>)
    target_compile_features(fa_render_vulkan PRIVATE cxx_std_20)
    target_link_libraries(fa_render_vulkan PRIVATE $<TARGET_PROPERTY:fa_render,LINK_LIBRARIES>)
    add_dependencies(fa_render_vulkan fa_render)  # generated headers (embedded fonts) come with fa_render
endif()

# The D3D12 backend (src/gpu/d3d12_*_win32.cpp) links the D3D12 runtime and DXGI; fa_platform links dxgi and dxguid
# already (D3D11), named again here because this module calls them itself.
if(FA_PLATFORM STREQUAL "windows")
    target_link_libraries(fa_render PRIVATE d3d12 dxgi dxguid)
endif()
# The D3D12 backend reads pack ranges with DirectStorage through fa_core's plan and declarations of its API: that one
# private folder of fa_core, and nothing else of it (docs/design/ARCHITECTURE_FILES.md, "DirectStorage").
target_include_directories(fa_render PRIVATE ${FA_ROOT}/engine/core/src/direct_storage)
if(TARGET fa_test_render)
    target_link_libraries(fa_test_render PRIVATE fa_ext_basisu_transcoder)  # tests/data fixtures are checked against it directly
    # The text tests look at the shaped glyphs (src/text_shaper.h), which needs the private headers and HarfBuzz and stb.
    target_link_libraries(fa_test_render PRIVATE fa_ext_harfbuzz fa_ext_stb fa_ext_sokol)  # render3d_tests include mesh_batch.h
    target_include_directories(fa_test_render PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)
endif()

# The 2D light buffer on a GPU that cannot blend half floats (RGBA8 at half range) and on one that cannot blend at all (the
# per-pixel loop over 16 lights): FA_LIGHT_FORMAT picks the format at start-up (gpu.cpp), the same tests must hold.
if(TARGET fa_test_render)
    foreach(fmt rgba8 none)
        add_test(NAME render_light_${fmt}
            COMMAND ${CMAKE_COMMAND} -E env FA_LIGHT_FORMAT=${fmt} $<TARGET_FILE:fa_test_render> "-tc=Light2D buffer*,lit sprites*"
            WORKING_DIRECTORY ${FA_ROOT})
    endforeach()
endif()

# Windowed smoke test (needs a display; runs under xvfb when available).
find_program(FA_XVFB_RUN xvfb-run)
if(TARGET fa_test_render AND FA_XVFB_RUN AND FA_PLATFORM STREQUAL "linux")
    add_test(NAME render_windowed_smoke
        COMMAND ${CMAKE_COMMAND} -E env FA_WINDOWED_SMOKE=1 ${FA_XVFB_RUN} -a -s "-screen 0 1280x720x24"
                $<TARGET_FILE:fa_test_render> -tc=windowed*
        WORKING_DIRECTORY ${FA_ROOT})
endif()

# The CPU side of the post-processing stack, the feature table and the HDR encodes need no GPU either.
if(TARGET fa_test_render)
    add_test(NAME render_postprocess_core
        COMMAND fa_test_render --fa-files=postprocess_resolve_tests.cpp,hdr_encode_tests.cpp,postfx_tests.cpp,mesh_slots_tests.cpp,light_clusters_tests.cpp,shadow_cascades_tests.cpp,local_shadows_tests.cpp,decal_tests.cpp,ies_tests.cpp,light_atlas_tests.cpp,probe_tests.cpp,gi_tests.cpp,terrain_lod_tests.cpp,occlusion_tests.cpp,portal_graph_tests.cpp,spirv_shader_tests.cpp,rt_denoise_plan_tests.cpp
        WORKING_DIRECTORY ${FA_ROOT})
endif()
