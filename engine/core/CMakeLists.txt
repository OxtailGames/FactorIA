fa_add_module(core
    DEPS fa_ext_json
    PRIVATE_DEPS fa_ext_stb fa_ext_plmpeg)
# pl_mpeg indexes its bitrate table with -1 for an MP2 header whose bitrate field is 0 ("free format"): a read outside the
# table. external/ stays untouched: configure writes a copy of the header that refuses the field, which video.cpp includes.
set(_fa_plm_src "${CMAKE_CURRENT_SOURCE_DIR}/../../external/pl_mpeg/pl_mpeg.h")
set(_fa_plm_out "${CMAKE_CURRENT_BINARY_DIR}/plmpeg/pl_mpeg_checked.h")
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${_fa_plm_src}")
file(READ "${_fa_plm_src}" _fa_plm)
set(_fa_plm_from "if (bitrate_index > 13) {")
string(FIND "${_fa_plm}" "${_fa_plm_from}" _fa_plm_at)
if(_fa_plm_at EQUAL -1)
    message(FATAL_ERROR "engine/core/CMakeLists.txt: pl_mpeg.h no longer contains \"${_fa_plm_from}\". external/pl_mpeg "
                        "was updated: check that an MP2 header with bitrate field 0 is refused and adapt this patch.")
endif()
string(REPLACE "${_fa_plm_from}" "if (bitrate_index < 0 || bitrate_index > 13) {" _fa_plm "${_fa_plm}")
file(WRITE "${_fa_plm_out}.tmp" "${_fa_plm}")
configure_file("${_fa_plm_out}.tmp" "${_fa_plm_out}" COPYONLY)  # rewritten only when it changes: no rebuild per configure
target_include_directories(fa_core SYSTEM PRIVATE "${CMAKE_CURRENT_BINARY_DIR}/plmpeg")

# The MPEG decoder (pl_mpeg, in video.cpp) must run in real time: at -O0 a 640x360 video takes ~90 ms a frame, which makes a
# debug build and its tests unusable for a game with a video. (MSVC has no per-file way around /RTC1, and Xcode refuses
# per-config options on one source file, so both stay as they are.)
if(NOT MSVC AND NOT CMAKE_GENERATOR STREQUAL "Xcode")
    set_source_files_properties(src/video.cpp PROPERTIES COMPILE_OPTIONS "$<$<CONFIG:Debug>:-O2>")
endif()
# fa/core/engine_version.h: FA_ENGINE_VERSION as a generated header, not a compile definition (a version bump would change the
# command line of every file and miss the whole ccache). configure_file only rewrites it when the version changes.
configure_file(${FA_ROOT}/cmake/engine_version.h.in ${CMAKE_BINARY_DIR}/generated/include/fa/core/engine_version.h @ONLY)
target_include_directories(fa_core PUBLIC $<BUILD_INTERFACE:${CMAKE_BINARY_DIR}/generated/include>)
# The build fingerprint (fa/core/build_info.h): the commit, written to a header at every build; only build_info.cpp includes it.
find_package(Git QUIET)
set(FA_BUILD_FINGERPRINT_DIR ${CMAKE_BINARY_DIR}/generated)
add_custom_target(fa_build_fingerprint
    COMMAND ${CMAKE_COMMAND} -DOUT=${FA_BUILD_FINGERPRINT_DIR}/fa_build_fingerprint.h -DSRC=${FA_ROOT}
            -DGIT=${GIT_EXECUTABLE} -P ${FA_ROOT}/cmake/build_fingerprint.cmake
    BYPRODUCTS ${FA_BUILD_FINGERPRINT_DIR}/fa_build_fingerprint.h
    COMMENT "Build fingerprint" VERBATIM)
add_dependencies(fa_core fa_build_fingerprint)
target_include_directories(fa_core PRIVATE ${FA_BUILD_FINGERPRINT_DIR})
# FSEvents (file_watch_apple.cpp).
if(FA_PLATFORM STREQUAL "macos")
    target_link_libraries(fa_core PRIVATE "-framework CoreServices")
endif()
if(FA_PLATFORM STREQUAL "android")
    target_link_libraries(fa_core PRIVATE android log)
endif()
# The job system (jobs.cpp) runs std::thread workers. A web build without -pthread links no thread library and starts none.
if(NOT FA_PLATFORM STREQUAL "web")
    target_link_libraries(fa_core PUBLIC Threads::Threads)
endif()
if(WIN32)
    target_link_libraries(fa_core PRIVATE dbghelp advapi32 bcrypt)  # bcrypt: crypto_random.cpp, BCryptGenRandom; dbghelp: crash_win32.cpp, names for the frames of a crash report, minidumps; advapi32: private_file_win32.cpp, the owner-only DACL
endif()
fa_add_tests(core)
if(FA_BUILD_TESTS AND TARGET fa_test_core)
    # tests/test_crash.cpp runs this program, which installs the crash reporter and crashes on purpose; ctest hands the
    # test its path (FA_CRASH_CHILD). Its functions are exported so the stack names them without symbol files.
    add_executable(fa_crash_child tests/programs/crash_child.cpp)
    target_link_libraries(fa_crash_child PRIVATE fa_core fa_warnings)
    if(NOT WIN32)
        set_target_properties(fa_crash_child PROPERTIES ENABLE_EXPORTS ON)
    endif()
    add_dependencies(fa_test_core fa_crash_child)
    # tests/test_child_process.cpp runs this one: it answers line by line (ChildProcess).
    add_executable(fa_echo_child tests/programs/echo_child.cpp)
    target_link_libraries(fa_echo_child PRIVATE fa_warnings)
    add_dependencies(fa_test_core fa_echo_child)
    # APPEND: add_test (cmake/FactoriaHelpers.cmake) already put the Windows-rules variable in ENVIRONMENT.
    set_property(TEST core APPEND PROPERTY ENVIRONMENT "FA_CRASH_CHILD=$<TARGET_FILE:fa_crash_child>;FA_ECHO_CHILD=$<TARGET_FILE:fa_echo_child>")
endif()
