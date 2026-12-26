# fa_platform also owns the single sokol implementation translation unit
# (sokol_impl.c on most platforms, sokol_impl_apple.m on Apple).
fa_add_module(platform
    DEPS fa_core fa_ext_sokol)

# SDL_GameControllerDB (Linux lines) is baked into the binary as text; src/gamepad_mapping_db.cpp indexes it on first
# use (namespace fa::gamepad_db, header embedded_gamepad_db.h). Compiled on every OS so the tests cover it everywhere;
# only that file references it, and only gamepad_linux.cpp and the tests reference that file, so the static link of
# another platform's player leaves both out.
fa_embed_files(fa_platform fa::gamepad_db embedded_gamepad_db
    FILES ${FA_ROOT}/external/sdl_gamecontrollerdb/gamecontrollerdb_linux.txt
    BASE ${FA_ROOT}/external/sdl_gamecontrollerdb)
# Its Windows lines, for the HID pads of gamepad_win32.cpp (namespace fa::gamepad_db_windows, header
# embedded_gamepad_db_windows.h). Compiled on every OS for the tests; only src/gamepad_hid_db.cpp references it, and only
# gamepad_win32.cpp and the tests reference that file, so the static link of another platform's player leaves both out.
fa_embed_files(fa_platform fa::gamepad_db_windows embedded_gamepad_db_windows
    FILES ${FA_ROOT}/external/sdl_gamecontrollerdb/gamecontrollerdb_windows.txt
    BASE ${FA_ROOT}/external/sdl_gamecontrollerdb)

# sokol is third-party code: silence warnings in its implementation TU.
if(MSVC)
    set_source_files_properties(src/sokol_impl.c PROPERTIES COMPILE_OPTIONS "/w")
else()
    set_source_files_properties(src/sokol_impl.c PROPERTIES COMPILE_OPTIONS "-w")
endif()
if(APPLE)
    set_source_files_properties(src/sokol_impl_apple.m PROPERTIES COMPILE_OPTIONS "-fobjc-arc;-w")
    set_source_files_properties(src/xr/eye_copy_apple.mm src/xr/compositor_host_visionos.mm src/xr/senses_visionos.mm
        src/app_visionos.mm PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
    set_source_files_properties(src/headless_apple.mm src/gamepad_apple.mm src/mobile_apple.mm src/speech_apple.mm src/http_apple.mm src/websocket_apple.mm src/ime_apple.mm src/display_watchdog_apple.mm src/integrity_apple.mm src/secret_store_apple.mm src/tool_window_apple.mm PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
endif()

if(FA_PLATFORM STREQUAL "linux")
    find_package(X11 REQUIRED)
    # GL for the window (GLX via sokol_app), EGL for headless rendering.
    find_package(OpenGL REQUIRED COMPONENTS EGL)
    find_package(ALSA)
    # GLVND's libOpenGL.so.0 is not on every system (the Steam Runtime "sniper" lacks it), libGL.so.1 is:
    # -DOpenGL_GL_PREFERENCE=LEGACY links that one (the linux-sniper preset does).
    if(TARGET OpenGL::OpenGL AND NOT OpenGL_GL_PREFERENCE STREQUAL "LEGACY")
        set(FA_GL_LIB OpenGL::OpenGL OpenGL::GLX)
    else()
        set(FA_GL_LIB OpenGL::GL)
    endif()
    target_link_libraries(fa_platform PUBLIC X11::X11 X11::Xi X11::Xcursor ${FA_GL_LIB} OpenGL::EGL ${CMAKE_DL_LIBS} Threads::Threads)
    if(ALSA_FOUND)
        target_link_libraries(fa_platform PUBLIC ALSA::ALSA)
    else()
        message(WARNING "ALSA not found: audio output disabled (install libasound2-dev)")
        target_compile_definitions(fa_platform PRIVATE FA_NO_AUDIO_DEVICE=1)
    endif()
elseif(FA_PLATFORM STREQUAL "windows")
    target_link_libraries(fa_platform PUBLIC d3d11 dxgi dxguid ole32 advapi32 user32 gdi32 shell32 kernel32 winhttp imm32 wintrust crypt32 ws2_32 iphlpapi)
elseif(FA_PLATFORM STREQUAL "macos")
    target_link_libraries(fa_platform PUBLIC "-framework Cocoa" "-framework QuartzCore" "-framework Metal"
        "-framework MetalKit" "-framework AudioToolbox" "-framework AVFoundation" "-framework Foundation" "-framework GameController" "-framework CoreHaptics"
        "-framework Network" "-framework Security" "-framework CoreGraphics")
elseif(FA_PLATFORM STREQUAL "ios")
    target_link_libraries(fa_platform PUBLIC "-framework UIKit" "-framework CoreGraphics" "-framework QuartzCore" "-framework Metal"
        "-framework MetalKit" "-framework AudioToolbox" "-framework AVFoundation" "-framework Foundation"
        "-framework GameController" "-framework CoreHaptics" "-framework Network"
        "-framework Security")
    # visionOS builds as iOS with a shell of its own (src/app_visionos.mm): the immersive space's frames and poses.
    if(FA_VISIONOS)
        target_link_libraries(fa_platform PUBLIC "-framework CompositorServices" "-framework ARKit")
    endif()
elseif(FA_PLATFORM STREQUAL "android")
    target_link_libraries(fa_platform PUBLIC GLESv3 EGL android log aaudio)
endif()
fa_add_tests(platform)
# The copy of the eyes into a compositor's textures (visionOS) is Metal, which a Mac has too.
if(TARGET fa_test_platform AND FA_PLATFORM STREQUAL "macos")
    set_source_files_properties(tests/eye_copy_tests_apple.mm PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
    target_sources(fa_test_platform PRIVATE tests/eye_copy_tests_apple.mm)
    target_include_directories(fa_test_platform PRIVATE ${FA_ROOT}/engine/platform/src)
    # Again under Metal's validation, which aborts on what a Mac's GPU lets through and a headset's may not.
    add_test(NAME platform_eye_copy_validated COMMAND fa_test_platform "-tc=eye copy*" WORKING_DIRECTORY ${FA_ROOT})
    set_property(TEST platform_eye_copy_validated APPEND PROPERTY ENVIRONMENT "MTL_DEBUG_LAYER=1")
endif()
# A simulated OpenXR runtime (tests/programs/xr_fake): a shared library and its manifest for the tests of this module and
# of the runtime's (fa_target_uses_xr_fake). Nothing ships it.
if(FA_BUILD_TESTS AND FA_PLATFORM MATCHES "^(linux|windows|macos)$")
    add_library(fa_xr_fake MODULE tests/programs/xr_fake/fake_runtime.cpp)
    target_include_directories(fa_xr_fake PRIVATE include)
    target_link_libraries(fa_xr_fake PRIVATE fa_warnings)
    set_target_properties(fa_xr_fake PROPERTIES CXX_VISIBILITY_PRESET hidden VISIBILITY_INLINES_HIDDEN ON)
    # library_path is relative to the manifest, as most installed runtimes write it.
    file(GENERATE OUTPUT "$<TARGET_FILE_DIR:fa_xr_fake>/fa_xr_fake_runtime.json" CONTENT "{
    \"file_format_version\": \"1.0.0\",
    \"runtime\": { \"name\": \"FactorIA simulated runtime\", \"library_path\": \"./$<TARGET_FILE_NAME:fa_xr_fake>\" }
}
")
    function(fa_target_uses_xr_fake target)
        add_dependencies(${target} fa_xr_fake)
        target_include_directories(${target} PRIVATE ${FA_ROOT}/engine/platform/src ${FA_ROOT}/engine/platform/tests)
        target_compile_definitions(${target} PRIVATE
            FA_XR_FAKE_LIBRARY="$<TARGET_FILE:fa_xr_fake>"
            FA_XR_FAKE_MANIFEST="$<TARGET_FILE_DIR:fa_xr_fake>/fa_xr_fake_runtime.json")
    endfunction()
    if(TARGET fa_test_platform)
        fa_target_uses_xr_fake(fa_test_platform)
    endif()
endif()
# The threaded WebSocket clients and the loopback test server (a reader thread per connection) belong to the CI job linux-tsan
# (`ctest -L tsan`); the rest of the platform tests stay out of it.
if(FA_SANITIZE_THREAD AND TARGET fa_test_platform)
    add_test(NAME tsan_platform_websocket COMMAND fa_test_platform "-tc=websocket*" WORKING_DIRECTORY ${FA_ROOT})
    set_tests_properties(tsan_platform_websocket PROPERTIES LABELS tsan)
endif()
if(WIN32 AND TARGET fa_test_platform)
    target_link_libraries(fa_test_platform PRIVATE ws2_32)  # tests/http_test_server.h: a local HTTP server
endif()
# sokol_app's OpenGL surface leaves the X11 window for a GPU device and comes back
# (tests/gl_surface_handover_tests_linux.cpp): a real window, under xvfb. Alone in its process: sokol_app and sokol_gfx
# are singletons.
find_program(FA_XVFB_RUN xvfb-run)
if(TARGET fa_test_platform AND FA_XVFB_RUN AND FA_PLATFORM STREQUAL "linux")
    add_test(NAME platform_windowed_gl_handover
        COMMAND ${CMAKE_COMMAND} -E env FA_WINDOWED_SMOKE=1 ${FA_XVFB_RUN} -a -s "-screen 0 1280x720x24"
                $<TARGET_FILE:fa_test_platform> "-tc=gl surface handover*"
        WORKING_DIRECTORY ${FA_ROOT})
endif()
