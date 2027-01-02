# Helpers that keep per-module CMakeLists tiny. Modules glob their sources, so
# adding a .cpp file never requires touching CMake.
#
# Platform-specific files are selected by suffix:
#   *_linux.cpp  *_win32.cpp  *_android.cpp  *_apple.mm / *_apple.m  *_web.cpp
#   *_posix.cpp  (linux, macos, ios, android)
#   *_egl.cpp    (linux, android)
#   *_visionos.cpp / .mm  (visionOS, which is also "ios")

add_library(fa_warnings INTERFACE)
if(MSVC)
    # 4324: a structure padded because of alignas, which is what alignas asks for (the shaders' uniform blocks).
    target_compile_options(fa_warnings INTERFACE /W4 /permissive- /utf-8 /bigobj /wd4100 /wd4201 /wd4324)
    # windows.h defines min/max macros that break std::min/std::max;  silence the CRT "unsafe" (getenv, fopen) warnings.
    target_compile_definitions(fa_warnings INTERFACE NOMINMAX _CRT_SECURE_NO_WARNINGS)
    if(FA_WARNINGS_AS_ERRORS)
        target_compile_options(fa_warnings INTERFACE /WX)
    endif()
else()
    set(_fa_warning_flags -Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers)
    if(FA_WARNINGS_AS_ERRORS)
        list(APPEND _fa_warning_flags -Werror)
    endif()
    if(FA_VISIONOS)
        # Not the Swift compiler's flags: the visionOS app has one Swift file (player/CMakeLists.txt).
        foreach(_flag IN LISTS _fa_warning_flags)
            target_compile_options(fa_warnings INTERFACE "$<$<NOT:$<COMPILE_LANGUAGE:Swift>>:${_flag}>")
        endforeach()
    else()
        target_compile_options(fa_warnings INTERFACE ${_fa_warning_flags})
    endif()
endif()

function(_fa_filter_platform_sources out_var)
    set(result "")
    foreach(f ${ARGN})
        get_filename_component(stem ${f} NAME_WE)
        set(keep ON)
        if(stem MATCHES "_linux$" AND NOT FA_PLATFORM STREQUAL "linux")
            set(keep OFF)
        elseif(stem MATCHES "_win32$" AND NOT FA_PLATFORM STREQUAL "windows")
            set(keep OFF)
        elseif(stem MATCHES "_android$" AND NOT FA_PLATFORM STREQUAL "android")
            set(keep OFF)
        elseif(stem MATCHES "_apple$" AND NOT APPLE)
            set(keep OFF)
        elseif(stem MATCHES "_visionos$" AND NOT FA_VISIONOS)
            set(keep OFF)
        elseif(stem MATCHES "_web$" AND NOT FA_PLATFORM STREQUAL "web")
            set(keep OFF)
        elseif(stem MATCHES "_posix$" AND WIN32)
            set(keep OFF)
        elseif(stem MATCHES "_egl$" AND NOT (FA_PLATFORM STREQUAL "linux" OR FA_PLATFORM STREQUAL "android"))
            set(keep OFF)
        endif()
        # On Apple, an `foo_apple.mm` replaces `foo.cpp`-style generic files only if the module says so.
        if(keep)
            list(APPEND result ${f})
        endif()
    endforeach()
    set(${out_var} ${result} PARENT_SCOPE)
endfunction()

# fa_add_module(<name> [DEPS a b] [PRIVATE_DEPS c d] [EXTRA_SOURCES ...])
#   Creates static library target fa_<name> from src/**/*.{c,cpp,m,mm},
#   public include dir include/ (headers live in include/fa/<name>/).
function(fa_add_module name)
    cmake_parse_arguments(ARG "" "" "DEPS;PRIVATE_DEPS;EXTRA_SOURCES" ${ARGN})
    file(GLOB_RECURSE srcs CONFIGURE_DEPENDS
        ${CMAKE_CURRENT_SOURCE_DIR}/src/*.c
        ${CMAKE_CURRENT_SOURCE_DIR}/src/*.cpp)
    if(APPLE)
        file(GLOB_RECURSE objc_srcs CONFIGURE_DEPENDS
            ${CMAKE_CURRENT_SOURCE_DIR}/src/*.m
            ${CMAKE_CURRENT_SOURCE_DIR}/src/*.mm)
        list(APPEND srcs ${objc_srcs})
    endif()
    file(GLOB_RECURSE hdrs CONFIGURE_DEPENDS
        ${CMAKE_CURRENT_SOURCE_DIR}/include/*.h
        ${CMAKE_CURRENT_SOURCE_DIR}/src/*.h)
    _fa_filter_platform_sources(srcs ${srcs})
    add_library(fa_${name} STATIC ${srcs} ${hdrs} ${ARG_EXTRA_SOURCES})
    target_include_directories(fa_${name} PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
    target_include_directories(fa_${name} PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)
    target_link_libraries(fa_${name} PUBLIC ${ARG_DEPS} PRIVATE ${ARG_PRIVATE_DEPS} fa_warnings)
    target_compile_features(fa_${name} PUBLIC cxx_std_20)
    target_compile_definitions(fa_${name} PUBLIC FA_PLATFORM_NAME="${FA_PLATFORM}")
endfunction()

# fa_add_tests(<name> [DEPS ...] [LABELS ...] [ARGS ...])
#   Builds tests/*.cpp of the current module into fa_test_<name> (doctest) and
#   registers it with CTest. Tests run from the repo root so fixtures resolve.
#   LABELS: e.g. `gpu` for tests needing a (software) GPU; CI on hosts without
#   one runs `ctest -LE gpu`.
#   ARGS: arguments of the whole-module ctest entry (e.g. --fa-files-exclude=a.cpp, for the files that have a ctest
#   entry of their own: cmake/doctest_main.cpp).
function(fa_add_tests name)
    if(NOT FA_BUILD_TESTS)
        return()
    endif()
    cmake_parse_arguments(ARG "" "PARTS" "DEPS;LABELS;ARGS" ${ARGN})
    file(GLOB_RECURSE tsrcs CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/tests/*.cpp)
    list(FILTER tsrcs EXCLUDE REGEX "/tests/programs/")  # programs the tests run (their own main()), built by the module
    if(NOT tsrcs)
        return()
    endif()
    _fa_filter_platform_sources(tsrcs ${tsrcs})
    add_executable(fa_test_${name} ${tsrcs} ${FA_ROOT}/cmake/doctest_main.cpp)
    target_link_libraries(fa_test_${name} PRIVATE fa_${name} ${ARG_DEPS} fa_ext_doctest fa_warnings)
    target_include_directories(fa_test_${name} PRIVATE ${FA_GENERATED_DIR})  # fa_test_paths.h: FA_REPO_ROOT...
    if(MSVC)  # function names in the stack of a crash (cmake/doctest_main.cpp) in Release too; /DEBUG turns REF and ICF off
        target_link_options(fa_test_${name} PRIVATE "$<$<CONFIG:Release>:/DEBUG;/OPT:REF;/OPT:ICF>")
    endif()
    # PARTS <n>: the test files, by name, over the entries <name>_1 ... <name>_<n>, which `ctest -j` runs at the same time, each
    # in its own process (docs/design/ARCHITECTURE.md, "Testing"). The label <name> runs them all, and <name>_split_check
    # fails unless together they run every test case once. A new test file needs no edit.
    if(ARG_PARTS)
        set(entries "")
        set(part_labels ${name} ${ARG_LABELS})
        foreach(part RANGE 1 ${ARG_PARTS})
            add_test(NAME ${name}_${part} COMMAND fa_test_${name} ${ARG_ARGS} "--fa-part=${part}/${ARG_PARTS}"
                WORKING_DIRECTORY ${FA_ROOT})
            set_tests_properties(${name}_${part} PROPERTIES LABELS "${part_labels}")
            list(APPEND entries "--fa-part=${part}/${ARG_PARTS}")
        endforeach()
        string(REPLACE ";" "|" entries "${entries}")
        add_test(NAME ${name}_split_check
            COMMAND ${CMAKE_COMMAND} -DFA_TEST_EXE=$<TARGET_FILE:fa_test_${name}> "-DFA_SPLIT_ENTRIES=${entries}"
                -P ${FA_ROOT}/cmake/fa_doctest_split_check.cmake
            WORKING_DIRECTORY ${FA_ROOT})
        set_tests_properties(${name}_split_check PROPERTIES LABELS "${name}")
        return()
    endif()
    add_test(NAME ${name} COMMAND fa_test_${name} ${ARG_ARGS} WORKING_DIRECTORY ${FA_ROOT})
    if(ARG_LABELS)
        set_tests_properties(${name} PROPERTIES LABELS "${ARG_LABELS}")
    endif()
endfunction()

# fa_embed_files(<target> <namespace> <header_name> FILES <abs paths...> BASE <dir>)
#   Generates a C++ source exposing the files as string_views:
#     namespace <ns> { struct EmbeddedFile { std::string_view path, data; };
#                      std::span<const EmbeddedFile> files(); }
#   Used to bake docs/ and templates/ into the factoria binary so AIs can read
#   them offline (`factoria docs`, MCP docs tools, `factoria new`).
#   Creates the target `fa_embed_<header_name>` (the step that writes the two files), so `header_name` must be unique in the
#   whole CMake tree, not only in one module.
function(fa_embed_files target ns header_name)
    cmake_parse_arguments(ARG "" "BASE" "FILES" ${ARGN})
    set(out_dir ${CMAKE_CURRENT_BINARY_DIR}/embedded)
    set(out_cpp ${out_dir}/${header_name}.cpp)
    set(out_h   ${out_dir}/${header_name}.h)
    file(MAKE_DIRECTORY ${out_dir})
    # The list goes through a file: Windows refuses a command line over 32,767 characters, and the docs and templates of
    # fa_tooling passed that. CONFIGURE writes it only when it changes, so a file added or removed runs the step again.
    set(out_list ${out_dir}/${header_name}.files.cmake)
    set(list_text "set(FILES [==[${ARG_FILES}]==])\n")
    file(CONFIGURE OUTPUT ${out_list} CONTENT "@list_text@" @ONLY)
    add_custom_command(
        OUTPUT ${out_cpp} ${out_h}
        COMMAND ${CMAKE_COMMAND} -DNS=${ns} -DOUT_CPP=${out_cpp} -DOUT_H=${out_h}
                -DBASE=${ARG_BASE} -DLIST=${out_list}
                -P ${FA_ROOT}/cmake/EmbedFiles.cmake
        DEPENDS ${ARG_FILES} ${out_list} ${FA_ROOT}/cmake/EmbedFiles.cmake
        COMMENT "Embedding ${header_name}"
        VERBATIM)
    # A custom command whose output is a source of <target> becomes a step of <target>: Ninja then orders it after
    # everything <target> links, so asking for the header alone (scripts/tidy-changed.sh) built every library below it.
    # fa_embed_<header_name> owns the command instead (it depends on nothing but the files), and <target> waits for it.
    add_custom_target(fa_embed_${header_name} DEPENDS ${out_cpp} ${out_h})
    add_dependencies(${target} fa_embed_${header_name})
    target_sources(${target} PRIVATE ${out_cpp} ${out_h})
    target_include_directories(${target} PRIVATE ${out_dir})
endfunction()

# fa_test_timeout_factor(<out var>): what the TIMEOUT of every test is multiplied by in this tree: the product of the factors of
# the options that slow the run down (FA_COVERAGE_TIMEOUT_SCALE, 3, with FA_COVERAGE; FA_SANITIZE_TIMEOUT_FACTOR, 3 for ASan +
# UBSan and 5 for TSan, with FA_SANITIZE), 1 when none is on. Read when add_test() is called and again when the scaling runs.
function(fa_test_timeout_factor out_var)
    set(factor 1)
    if(FA_COVERAGE)
        math(EXPR factor "${factor} * ${FA_COVERAGE_TIMEOUT_SCALE}")
    endif()
    if(FA_SANITIZE)
        math(EXPR factor "${factor} * ${FA_SANITIZE_TIMEOUT_FACTOR}")
    endif()
    set(${out_var} ${factor} PARENT_SCOPE)
endfunction()

# Multiplies the TIMEOUT of one test by fa_test_timeout_factor, once (add_test() below defers one call per test). A test that sets
# no TIMEOUT gets ctest's own default of 1500 s times the factor. The TIMEOUT of a test is set after its add_test(), so the call
# runs at the end of the directory that created the test (cmake_language(DEFER), CMake 3.19; get_test_property and
# set_tests_properties work on the current directory's tests, so this needs neither the DIRECTORY option of set_property(TEST),
# which is CMake 3.28, nor a walk over the directories).
function(fa_scale_test_timeout name)
    fa_test_timeout_factor(factor)
    if(factor EQUAL 1)
        return()
    endif()
    get_test_property(${name} TIMEOUT timeout)
    if(NOT timeout OR NOT timeout MATCHES "^[0-9]+$")
        set(timeout 1500)
    endif()
    math(EXPR timeout "${timeout} * ${factor}")
    set_tests_properties(${name} PROPERTIES TIMEOUT ${timeout})
endfunction()

# add_test() that also gives every test the Windows file rules emulation of fa::fs (FA_TEST_WINDOWS_FILE_RULES, top-level
# CMakeLists.txt; engine/core/include/fa/core/fs.h). FA_FS_WINDOWS_RULES_DEFAULT is only a default: the variable
# FA_FS_WINDOWS_RULES in the environment of the ctest run wins, so `FA_FS_WINDOWS_RULES=0 ctest` turns it off for one run.
# Every test also gets FA_CACHE_DIR=<build dir>/test-cache (fs::cache_dir(), the shader cache), so a test run never writes the
# user's real cache folder; delete the folder to start a run with a cold cache.
# And FA_SECRET_STORE_DIR=<build dir>/test-cache/secret-store/<test name> (fa/platform/secret_store.h, "Test seam"): the
# doctest main (cmake/doctest_main.cpp) and the `factoria` binary point the secret store there, so no test reads or writes the
# real keychain, Credential Manager or keyring, and two tests that run at once never share a key. The library itself never
# reads the variable, so an exported player ignores it; no test of a player needs it (no example game uses the store).
# And FACTORIA_PROJECT_TRUST_FILE=<build dir>/test-cache/trust/<test name>/project-trust.json (fa/tooling/project_trust.h), one
# record per test, so a test that makes a project never writes the user's real trust record and two tests that run at once
# never share one. A doctest executable replaces it with a record of its own process (cmake/doctest_main.cpp), which also
# covers one run by hand, outside ctest.
# And FACTORIA_AI_CONFIG=<the same folder>/ai.json: the user settings folder of the test (ai.json, ai-trust.json, and the trust
# record of a program that ignores the variable above, as `factoria mcp` does), never the developer's ~/.factoria.
# It is the "NAME <name> COMMAND ..." form only (all this repo uses). A test that sets its own ENVIRONMENT must APPEND to
# the property (set_property(TEST <name> APPEND PROPERTY ENVIRONMENT ...)): set_tests_properties(... ENVIRONMENT ...)
# replaces this one.
function(add_test)
    _add_test(${ARGV})
    if("${ARGV0}" STREQUAL "NAME")
        set_property(TEST ${ARGV1} APPEND PROPERTY ENVIRONMENT "FA_CACHE_DIR=${CMAKE_BINARY_DIR}/test-cache")
        string(MAKE_C_IDENTIFIER "${ARGV1}" _fa_trust_id)
        set_property(TEST ${ARGV1} APPEND PROPERTY ENVIRONMENT
                     "FA_SECRET_STORE_DIR=${CMAKE_BINARY_DIR}/test-cache/secret-store/${_fa_trust_id}")
        set_property(TEST ${ARGV1} APPEND PROPERTY ENVIRONMENT
                     "FACTORIA_PROJECT_TRUST_FILE=${CMAKE_BINARY_DIR}/test-cache/trust/${_fa_trust_id}/project-trust.json")
        set_property(TEST ${ARGV1} APPEND PROPERTY ENVIRONMENT
                     "FACTORIA_AI_CONFIG=${CMAKE_BINARY_DIR}/test-cache/trust/${_fa_trust_id}/ai.json")
    endif()
    if(FA_COVERAGE AND "${ARGV0}" STREQUAL "NAME")
        set_property(TEST ${ARGV1} APPEND PROPERTY ENVIRONMENT "LLVM_PROFILE_FILE=${CMAKE_BINARY_DIR}/coverage/raw/%4m.profraw")
    endif()
    if(NOT WIN32 AND FA_TEST_WINDOWS_FILE_RULES AND "${ARGV0}" STREQUAL "NAME")
        set_property(TEST ${ARGV1} APPEND PROPERTY ENVIRONMENT "FA_FS_WINDOWS_RULES_DEFAULT=1")
    endif()
    # A tree built with FA_SANITIZE: ASAN_OPTIONS / UBSAN_OPTIONS / LSAN_OPTIONS / TSAN_OPTIONS with the suppressions of
    # tools/ci/sanitizers (cmake/FactoriaSanitize.cmake). Here and not in the test presets, so a plain
    # `cmake -DFA_SANITIZE=... && ctest` and scripts/agent-build.sh get them too.
    if(FA_SANITIZE AND "${ARGV0}" STREQUAL "NAME")
        fa_sanitizer_test_environment(_fa_san_env)
        set_property(TEST ${ARGV1} APPEND PROPERTY ENVIRONMENT ${_fa_san_env})
    endif()
    # Its TIMEOUT times the factor of FA_COVERAGE and FA_SANITIZE (fa_scale_test_timeout), once the directory has set it.
    # (EVAL: the name has to be in the deferred call itself; a ${} in it would be read when the call runs, after this function)
    if((FA_COVERAGE OR FA_SANITIZE) AND "${ARGV0}" STREQUAL "NAME")
        cmake_language(EVAL CODE "cmake_language(DEFER CALL fa_scale_test_timeout ${ARGV1})")
    endif()
endfunction()

# Apple's linker (Xcode 15 and later) warns "ignoring duplicate libraries" when a static library appears twice in a link
# line. CMake repeats a library on purpose when static libraries depend on each other in a cycle (render <-> script, the
# tooling libraries), and the repeat is harmless: it is how a static link resolves such a cycle. A target whose link
# line has such a repeat calls this to say so; elsewhere the linker's warning stays on.
if(APPLE)
    include(CheckLinkerFlag)
    check_linker_flag(CXX "LINKER:-no_warn_duplicate_libraries" FA_LINKER_HAS_NO_WARN_DUPLICATE_LIBRARIES)
endif()
function(fa_allow_duplicate_libraries target)
    if(APPLE AND FA_LINKER_HAS_NO_WARN_DUPLICATE_LIBRARIES)
        target_link_options(${target} PRIVATE "LINKER:-no_warn_duplicate_libraries")
    endif()
endfunction()

# Windows (MSVC and clang-cl): the libraries in an executable's import table are found by the Windows loader before main()
# runs, so fa::restrict_dll_search (fa/core/dll_search.h) comes too late for them, and those not on the system's KnownDLLs
# list (d3d11, dxgi, d3d12, dbghelp, winhttp, bcrypt, iphlpapi) would be looked for in the executable's folder first.
# /DEPENDENTLOADFLAG:0x800 (LOAD_LIBRARY_SEARCH_SYSTEM32) makes the loader take the static imports of the executable from
# System32 only (Microsoft documents it for those, not for every LoadLibrary call: the run-time loads rely on
# fa::restrict_dll_search instead). Only for an executable that imports nothing but libraries of Windows: what a program
# ships next to itself (plugins, vendor SDKs, WARP, the Agility SDK) is loaded at run time by its full path, never imported.
# MinGW's GNU ld has no equivalent (the switch is MSVC link.exe's and lld-link's), so a MinGW build keeps the
# executable's-folder-first lookup of those imports; restrict_dll_search still covers everything loaded after main().
# docs/design/ARCHITECTURE_FILES.md, "Libraries on Windows".
function(fa_system32_only_imports target)
    if(MSVC)
        target_link_options(${target} PRIVATE /DEPENDENTLOADFLAG:0x800)
    endif()
endfunction()

# fa_check_not_linked() lives in FactoriaChecks.cmake (it needs no compiler, so a test can configure with it alone).
include("${CMAKE_CURRENT_LIST_DIR}/FactoriaChecks.cmake")
