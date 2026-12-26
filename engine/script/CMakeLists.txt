fa_add_module(script
    DEPS fa_core fa_scene fa_platform fa_render fa_physics fa_audio fa_ui fa_services
    PRIVATE_DEPS fa_ext_quickjs)

# JavaScript preludes + API description are baked into the binary.
file(GLOB FA_SCRIPT_JS CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/src/js/*.js ${CMAKE_CURRENT_SOURCE_DIR}/src/js/*.json)
# The web player built for size (FA_WEB_SIZE, preset web-playable) leaves out api.json (460 KB): it only feeds the typings, the API
# manifest and the checks of the tooling (factoria api, the editor, the MCP server), none of which runs in a web player. Its
# api.scripting command then answers with an empty list of modules and says why (script_api.cpp, api_manifest()).
if(FA_WEB_SIZE AND EMSCRIPTEN)
    list(FILTER FA_SCRIPT_JS EXCLUDE REGEX "/api\\.json$")
endif()
fa_embed_files(fa_script fa::script_js fa_script_js BASE ${CMAKE_CURRENT_SOURCE_DIR}/src/js FILES ${FA_SCRIPT_JS})

fa_add_tests(script)

# ---- deterministic Math for the scripts (M91.3) -----------------------------------------------------------------------
# QuickJS calls the C library for Math.sin/cos/tan/exp/log/pow/atan2/... and for **. Those round differently on every platform,
# so a script's result (and a replay) would differ between machines. quickjs_det_math.h is force-included into the QuickJS C
# files and turns each such call into fa_det_*, which quickjs_det_shim.cpp forwards to fa::det::f64 (core/det_math.h). external/
# stays untouched; the shim is compiled into fa_ext_quickjs so the symbols resolve inside that library whatever the link order.
set(FA_QUICKJS_DET_DIR ${CMAKE_CURRENT_SOURCE_DIR}/quickjs_det)
target_sources(fa_ext_quickjs PRIVATE ${FA_QUICKJS_DET_DIR}/quickjs_det_shim.cpp)
target_include_directories(fa_ext_quickjs PRIVATE ${FA_QUICKJS_DET_DIR} ${FA_ROOT}/engine/core/include)
# The header is named without a directory: it is found through the include directory above (-include / /FI search the include
# path like #include "..."), so a checkout path with spaces needs no quoting in either option. SHELL: keeps "-include" and
# its argument together when CMake removes duplicate options. It applies to the whole target, C++ shim included (the header
# defines its macros for C only): the Visual Studio and Xcode generators evaluate $<COMPILE_LANGUAGE:C> as CXX for every
# source of a target that has a C++ file, so a C-only genex never reached quickjs.c there.
if(MSVC)
    target_compile_options(fa_ext_quickjs PRIVATE /FIquickjs_det_math.h)
else()
    target_compile_options(fa_ext_quickjs PRIVATE "SHELL:-include quickjs_det_math.h")
endif()

# ---- a leak of QuickJS when a module fails to link --------------------------------------------------------------------
# A module whose import names something that does not exist stays loaded, unlinked, and the next import of it links it
# again: the imports bound by the first attempt are bound again and their old references are never released, so
# JS_FreeRuntime aborts (assertions on) or the memory is lost. Every entity with the same broken script repeats the
# attempt. external/ stays untouched: a copy of quickjs.c that releases the old reference first is compiled instead.
set(FA_QUICKJS_C ${FA_ROOT}/external/quickjs/quickjs.c)
set(FA_QUICKJS_PATCHED ${CMAKE_CURRENT_BINARY_DIR}/quickjs_patched/quickjs.c)
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS ${FA_QUICKJS_C})
file(READ ${FA_QUICKJS_C} quickjs_text)
foreach(slot "var_refs[mi->var_idx]" "me->u.local.var_ref")
    set(broken "${slot} = var_ref;")
    string(LENGTH "${quickjs_text}" length_before)
    string(REPLACE "${broken}" "" without "${quickjs_text}")
    string(LENGTH "${without}" length_after)
    string(LENGTH "${broken}" length_slot)
    math(EXPR found "(${length_before} - ${length_after}) / ${length_slot}")
    if(NOT found EQUAL 2)
        message(FATAL_ERROR "engine/script: '${broken}' is in external/quickjs/quickjs.c ${found} times, not 2. If this QuickJS "
                            "releases the old reference before linking a module again, remove the patched copy from "
                            "engine/script/CMakeLists.txt; else update its pattern.")
    endif()
    string(REPLACE "${broken}" "if (${slot}) free_var_ref(ctx->rt, ${slot}); ${broken}" quickjs_text "${quickjs_text}")
endforeach()
file(WRITE ${FA_QUICKJS_PATCHED}.new "${quickjs_text}")
configure_file(${FA_QUICKJS_PATCHED}.new ${FA_QUICKJS_PATCHED} COPYONLY)  # keeps the old time when nothing changed
get_target_property(quickjs_sources fa_ext_quickjs SOURCES)
list(TRANSFORM quickjs_sources REPLACE "^.*/quickjs/quickjs\\.c$" "${FA_QUICKJS_PATCHED}")
set_property(TARGET fa_ext_quickjs PROPERTY SOURCES ${quickjs_sources})
unset(quickjs_text)
unset(without)
