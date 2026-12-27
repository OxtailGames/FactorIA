# factoria_player: the minimal runtime shipped inside exported games.
#   Desktop : executable `factoria_player [projectDir]` (see main.cpp)
#   Android : SHARED library libfactoria_player.so loaded by NativeActivity
#             (android.app.lib_name = factoria_player, see platforms/android)
#   Linux, Android: also factoria_player_vulkan (FA_PLAYER_VULKAN), the same player drawing with Vulkan; where Vulkan
#             cannot start it runs the GL player (execv of the sibling on Linux, factoria.engine.GlActivity on Android)
#   Web     : factoria_player.js + factoria_player.wasm (Emscripten, MODULARIZE, createFactoriaPlayer), run by
#             platforms/web/shell.html, which writes the game pack to /game.pak first (main.cpp)
#   iOS     : app bundle; the game is copied to <app>/game when FA_GAME_PROJECT_DIR is set
#
# iOS / bundle options (cache variables, set by `factoria export --platform ios`):
#   FA_GAME_PROJECT_DIR  game folder (contains factoria.json) copied into the bundle
#   FA_GAME_PACK         instead of the game folder, a game.pak copied into the bundle (a release export with
#                        export.protect)
#   FA_GAME_PLAYER_SLOT  with FA_GAME_PACK: player_slot.bin, the game's keys, written into the player after the link
#   FA_GAME_BUNDLE_ID    CFBundleIdentifier      (default com.factoria.player)
#   FA_GAME_NAME         display name            (default FactorIA Player)
#   FA_GAME_VERSION      version, e.g. 1.2.3     (default 0.1.0)
#   FA_GAME_BUILD        CFBundleVersion         (default: FA_GAME_VERSION)
#   FA_GAME_ORIENTATION  landscape|portrait|any  (default landscape)
#   FA_IOS_DEVELOPMENT_TEAM  Apple team id for signing (optional; can be set in Xcode)
#   FA_GAME_ASSET_CATALOG    an Assets.xcassets folder with an AppIcon set (optional), compiled into the app
#   FA_GAME_PRIVACY_MANIFEST a PrivacyInfo.xcprivacy file (optional), copied to the root of the app bundle
#   FA_GAME_NON_EXEMPT_ENCRYPTION  ON = ITSAppUsesNonExemptEncryption true in Info.plist (default OFF = false)
#   FA_GAME_PLUGINS, FA_GAME_PLUGIN_DIR  the game's native plugins, linked into the app (platforms/ios/plugins.cmake)
file(GLOB player_srcs CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/*.cpp)

if(FA_PLATFORM STREQUAL "android")
    add_library(factoria_player SHARED ${player_srcs})
    # ANativeActivity_onCreate lives in the static fa_platform archive (sokol_app); force the linker
    # to pull it in and export it, otherwise NativeActivity cannot find its entry point.
    target_link_options(factoria_player PRIVATE -u ANativeActivity_onCreate)
    # 16 KB pages: Google Play requires every native library of an app that targets Android 15+ to load on devices with
    # 16 KB memory pages, so the segments are aligned to 0x4000 (NDK r28+ does it by default, r27 does not).
    target_link_options(factoria_player PRIVATE -Wl,-z,max-page-size=16384)
    target_link_libraries(factoria_player PRIVATE android log EGL GLESv3)
elseif(FA_PLATFORM STREQUAL "web")
    add_executable(factoria_player ${player_srcs})
    # The contract with the page (platforms/web/shell.html): a factory function createFactoriaPlayer(moduleOverrides) that
    # resolves to the module; no pthreads, so no SharedArrayBuffer and no COOP/COEP headers are needed on the host.
    #   FORCE_FILESYSTEM + idbfs.js    the save folder lives in IndexedDB (fs_web.cpp)
    #   EXPORTED_RUNTIME_METHODS       FS: the page writes /game.pak
    #   EXPORTED_FUNCTIONS             main, the save-restored callback of fs_web.cpp, the callbacks of
    #                                  http_web.cpp, websocket_web.cpp and ime_web.cpp, and the two stack helpers
    #                                  the JS runtime
    #                                  needs (without them this Emscripten fails to link with "undefined symbol")
    #   ALLOW_MEMORY_GROWTH            the pack and the assets live in memory; the heap grows as needed
    #   STACK_SIZE                     QuickJS and the layout code recurse deeper than the 64 KB default allows
    #   ENVIRONMENT=web                no node/worker glue
    set(web_exports _main,_fa_web_save_restored,_fa_web_http_done,_fa_web_ws_ready,_fa_web_ime_event)
    string(APPEND web_exports ,_emscripten_stack_get_current,__emscripten_stack_restore)
    # The headsets of the browser (WebXR): platforms/web/webxr.js goes into the module's script, and calls fa_web_xr_frame
    # once per frame of the headset. The playable profile has neither.
    if(NOT FA_PLAYER_PROFILE STREQUAL "playable")
        string(APPEND web_exports ,_fa_web_xr_frame)
        target_link_options(factoria_player PRIVATE "SHELL:--pre-js ${FA_ROOT}/platforms/web/webxr.js")
        set_property(TARGET factoria_player APPEND PROPERTY LINK_DEPENDS ${FA_ROOT}/platforms/web/webxr.js)
    endif()
    target_link_options(factoria_player PRIVATE
        -sMODULARIZE=1 -sEXPORT_NAME=createFactoriaPlayer -sENVIRONMENT=web
        -sUSE_WEBGL2=1 -sMIN_WEBGL_VERSION=2 -sMAX_WEBGL_VERSION=2
        -sALLOW_MEMORY_GROWTH=1 -sSTACK_SIZE=2097152 -sINITIAL_MEMORY=67108864
        -sFORCE_FILESYSTEM=1 -sEXPORTED_RUNTIME_METHODS=FS -lidbfs.js
        -sEXPORTED_FUNCTIONS=${web_exports}
        -sEXIT_RUNTIME=0)
    target_link_options(factoria_player PRIVATE "$<$<CONFIG:Debug>:-sASSERTIONS=1>")
    if(FA_WEB_SIZE)
        # Closure Compiler minifies the glue (preset web-playable). It renames every property it cannot see used from outside,
        # so the names the page shares with the engine's JS are declared in platforms/web/closure_externs.js.
        target_link_options(factoria_player PRIVATE "SHELL:--closure 1"
            "--closure-args=--externs=${FA_ROOT}/platforms/web/closure_externs.js")
        set_property(TARGET factoria_player APPEND PROPERTY LINK_DEPENDS ${FA_ROOT}/platforms/web/closure_externs.js)
    endif()
elseif(FA_PLATFORM STREQUAL "ios")
    set(FA_GAME_BUNDLE_ID "com.factoria.player" CACHE STRING "iOS bundle identifier (reverse DNS)")
    set(FA_GAME_NAME "FactorIA Player" CACHE STRING "Game display name")
    set(FA_GAME_VERSION "0.1.0" CACHE STRING "Game version (x.y.z)")
    set(FA_GAME_BUILD "" CACHE STRING "Build number, CFBundleVersion (empty = the version)")
    set(FA_GAME_ORIENTATION "landscape" CACHE STRING "landscape | portrait | any")
    set(FA_GAME_PROJECT_DIR "" CACHE PATH "Game folder (contains factoria.json) to copy into the app bundle")
    set(FA_GAME_PACK "" CACHE FILEPATH
        "game.pak to bundle instead of the game folder (a release export with export.protect)")
    set(FA_GAME_PLAYER_SLOT "" CACHE FILEPATH
        "player_slot.bin: the game's keys, written into the player after the link (with FA_GAME_PACK)")
    set(FA_IOS_DEVELOPMENT_TEAM "" CACHE STRING "Apple developer team id used for signing")
    set(FA_GAME_ASSET_CATALOG "" CACHE PATH "Assets.xcassets folder with an AppIcon set, compiled into the app (optional)")
    set(FA_GAME_PRIVACY_MANIFEST "" CACHE FILEPATH "PrivacyInfo.xcprivacy copied to the root of the app bundle (optional)")
    option(FA_GAME_NON_EXEMPT_ENCRYPTION "ITSAppUsesNonExemptEncryption true in Info.plist" OFF)

    set(FA_PLIST_OUT ${CMAKE_CURRENT_BINARY_DIR}/Info.plist)
    if(FA_VISIONOS)
        # The visionOS app: SwiftUI's shell (one Swift file) over the engine (engine/platform/src/app_visionos.mm).
        enable_language(Swift)
        option(FA_GAME_IMMERSIVE "visionOS: the game is played in the headset (an immersive space), not in a window" OFF)
        set(FA_GAME_IMMERSION "full" CACHE STRING "visionOS immersion style: full | mixed")
        option(FA_GAME_FOVEATION "visionOS: ask the compositor for a rasterization rate map" ON)
        if(NOT "${FA_GAME_PLUGINS}" STREQUAL "")
            message(FATAL_ERROR "Native plugins (FA_GAME_PLUGINS) are not supported on visionOS: their libraries are built "
                "for iOS. Remove them from the game to build it for Apple Vision Pro.")
        endif()
        include(${FA_ROOT}/platforms/ios/plist.cmake)  # fa_ios_add_privacy_manifest()
        include(${FA_ROOT}/platforms/visionos/plist.cmake)  # fa_visionos_configure_plist()
        fa_visionos_configure_plist(${FA_PLIST_OUT})
    else()
        include(${FA_ROOT}/platforms/ios/plist.cmake)  # fa_ios_configure_plist(): orientations + XML-escaped name
        fa_ios_configure_plist(${FA_PLIST_OUT})
    endif()

    set_source_files_properties(ios_bundle.mm PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
    include(${FA_ROOT}/platforms/ios/plugins.cmake)
    include(${FA_ROOT}/platforms/ios/game_pack.cmake)

    # What makes an executable the app of the game: bundle properties, icon, privacy manifest, frameworks and plugins.
    function(fa_ios_player_app app)
        set_target_properties(${app} PROPERTIES
            MACOSX_BUNDLE_INFO_PLIST ${FA_PLIST_OUT}
            XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER "${FA_GAME_BUNDLE_ID}"
            XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "1,2"
            XCODE_ATTRIBUTE_ENABLE_BITCODE "NO"
            XCODE_ATTRIBUTE_CODE_SIGN_STYLE "Automatic")
        if(FA_IOS_DEVELOPMENT_TEAM)
            set_target_properties(${app} PROPERTIES XCODE_ATTRIBUTE_DEVELOPMENT_TEAM "${FA_IOS_DEVELOPMENT_TEAM}")
        endif()
        if(FA_GAME_ASSET_CATALOG)
            # `factoria export --platform ios` writes <export>/Assets.xcassets (AppIcon set) and build_ios.sh passes it
            # here. Xcode compiles it into Assets.car and adds CFBundleIcons / CFBundleIconName to the app's Info.plist.
            if(NOT IS_DIRECTORY "${FA_GAME_ASSET_CATALOG}")
                message(FATAL_ERROR "FA_GAME_ASSET_CATALOG='${FA_GAME_ASSET_CATALOG}' is not a folder. "
                    "Point it at the Assets.xcassets folder that `factoria export --platform ios` writes next to build_ios.sh.")
            endif()
            target_sources(${app} PRIVATE "${FA_GAME_ASSET_CATALOG}")
            set_source_files_properties("${FA_GAME_ASSET_CATALOG}" PROPERTIES MACOSX_PACKAGE_LOCATION Resources)
            set_target_properties(${app} PROPERTIES XCODE_ATTRIBUTE_ASSETCATALOG_COMPILER_APPICON_NAME "AppIcon")
        endif()
        fa_ios_add_privacy_manifest(${app})
        target_link_libraries(${app} PRIVATE "-framework UIKit" "-framework CoreGraphics" "-framework Metal" "-framework MetalKit"
            "-framework QuartzCore" "-framework Foundation" "-framework AudioToolbox" "-framework AVFoundation")
        fa_ios_link_plugins(${app})
        if(FA_VISIONOS)
            fa_visionos_add_shell(${app})
        endif()
    endfunction()

    # visionOS: the Swift file of the app, with the engine's C header as its bridging header.
    function(fa_visionos_add_shell app)
        set(bridging ${FA_ROOT}/engine/platform/include/fa/platform/visionos_shell.h)
        target_sources(${app} PRIVATE ${FA_ROOT}/platforms/visionos/shell/FactoriaApp.swift)
        set_target_properties(${app} PROPERTIES XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "7")
        if(CMAKE_GENERATOR STREQUAL "Xcode")
            set_target_properties(${app} PROPERTIES
                XCODE_ATTRIBUTE_SWIFT_VERSION "5.0"
                XCODE_ATTRIBUTE_SWIFT_OBJC_BRIDGING_HEADER "${bridging}")
        else()
            set_target_properties(${app} PROPERTIES Swift_LANGUAGE_VERSION 5)
            target_compile_options(${app} PRIVATE "$<$<COMPILE_LANGUAGE:Swift>:SHELL:-import-objc-header \"${bridging}\">")
        endif()
        target_compile_options(${app} PRIVATE "$<$<COMPILE_LANGUAGE:Swift>:-parse-as-library>")
        target_link_libraries(${app} PRIVATE "-framework SwiftUI" "-framework CompositorServices" "-framework ARKit")
    endfunction()

    # The game folder, copied into the bundle of the app after its link.
    function(fa_ios_bundle_game app)
        if(NOT EXISTS "${FA_GAME_PROJECT_DIR}/factoria.json")
            message(FATAL_ERROR "FA_GAME_PROJECT_DIR='${FA_GAME_PROJECT_DIR}' has no factoria.json. "
                "Point it at the game folder, e.g. -DFA_GAME_PROJECT_DIR=/path/to/mygame")
        endif()
        # The app's own folder (an Archive builds it elsewhere than build/<Config>-<sdk>), see fa_ios_bundle_paths.
        fa_ios_bundle_paths(${app} bundleDir exeFile)
        add_custom_command(TARGET ${app} POST_BUILD
            # Not VERBATIM on purpose: with the Xcode generator the build-phase shell must expand the variables of the
            # path (VERBATIM escapes them, and the game ends up in a literal folder).
            COMMAND ${CMAKE_COMMAND} "-DSRC=${FA_GAME_PROJECT_DIR}" "-DDST=${bundleDir}/game"
                -P ${FA_ROOT}/platforms/common/copy_game.cmake
            COMMENT "Copying game into the app bundle")
    endfunction()

    add_executable(factoria_player MACOSX_BUNDLE ${player_srcs} ${CMAKE_CURRENT_SOURCE_DIR}/ios_bundle.mm)
    fa_ios_player_app(factoria_player)

    # The player's own code as a static library. The release workflow builds it with the engine archives it links
    # (every fa_* module, quickjs, box2d) for the device and the simulator, and the macOS download carries them in
    # mobile/ios/<sdk>/: `factoria export --platform ios` then links an app from them, without the engine source
    # (platforms/ios/prebuilt/CMakeLists.txt, docs/EXPORTING.md). Not part of ALL.
    add_library(factoria_player_main STATIC EXCLUDE_FROM_ALL ${player_srcs} ${CMAKE_CURRENT_SOURCE_DIR}/ios_bundle.mm)
    target_link_libraries(factoria_player_main PUBLIC fa_runtime PRIVATE fa_warnings)
    target_include_directories(factoria_player_main PRIVATE ${CMAKE_BINARY_DIR}/generated)  # fa_build_fingerprint.h
    add_dependencies(factoria_player_main fa_build_fingerprint)

    if(FA_GAME_PACK)
        # A release export with export.protect: game.pak (and the keys of the game in the player), no game folder.
        fa_ios_add_game_pack(factoria_player)
    elseif(FA_GAME_PROJECT_DIR)
        fa_ios_bundle_game(factoria_player)
    else()
        message(STATUS "factoria_player (iOS): FA_GAME_PROJECT_DIR not set; the app will show an error screen. "
            "Use -DFA_GAME_PROJECT_DIR=<game folder> or `factoria export --platform ios`.")
    endif()

    # The development app (docs/LIVE_EDITS.md): the same app with the live link, built from the source by
    # `factoria export --platform ios --live` (target factoria_player_dev), and as a static library for the download
    # (mobile/ios/<sdk>/dev/). It never carries a game.pak. Neither is part of ALL.
    if(NOT FA_PLAYER_PROFILE STREQUAL "playable")
        add_library(factoria_player_main_dev STATIC EXCLUDE_FROM_ALL ${player_srcs} ${CMAKE_CURRENT_SOURCE_DIR}/ios_bundle.mm
            ${CMAKE_CURRENT_SOURCE_DIR}/live/dev_link.cpp)
        target_compile_definitions(factoria_player_main_dev PRIVATE FA_PLAYER_LIVE=1)
        target_link_libraries(factoria_player_main_dev PUBLIC fa_runtime fa_live PRIVATE fa_warnings)
        target_include_directories(factoria_player_main_dev PRIVATE ${CMAKE_CURRENT_SOURCE_DIR} ${CMAKE_BINARY_DIR}/generated)
        add_dependencies(factoria_player_main_dev fa_build_fingerprint)
        if(NOT FA_GAME_PACK)
            add_executable(factoria_player_dev MACOSX_BUNDLE EXCLUDE_FROM_ALL ${player_srcs}
                ${CMAKE_CURRENT_SOURCE_DIR}/ios_bundle.mm ${CMAKE_CURRENT_SOURCE_DIR}/live/dev_link.cpp)
            target_compile_definitions(factoria_player_dev PRIVATE FA_PLAYER_LIVE=1)
            target_link_libraries(factoria_player_dev PRIVATE fa_live)
            target_include_directories(factoria_player_dev PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
            fa_ios_player_app(factoria_player_dev)
            if(FA_GAME_PROJECT_DIR)
                fa_ios_bundle_game(factoria_player_dev)
            endif()
        endif()
    endif()
else()
    add_executable(factoria_player ${player_srcs})
    if(WIN32)
        # A GUI program, so an exported game opens no console window (main.cpp attaches to the console of a terminal that
        # starts it, and every run writes log.txt). main() stays the entry point: MSVC has to be told, MinGW's startup
        # code calls main() by itself.
        set_target_properties(factoria_player PROPERTIES WIN32_EXECUTABLE ON)
        fa_system32_only_imports(factoria_player)  # MSVC: the import table comes from System32 only (cmake/FactoriaHelpers.cmake)
        if(MSVC)
            target_link_options(factoria_player PRIVATE /ENTRY:mainCRTStartup)
        endif()
        # The placeholder icon and version information of the exe (player/windows/factoria_player.rc): 32-bit BMP images of
        # fixed sizes and padded strings that `factoria export --platform windows` overwrites in place with the game's icon,
        # name and version (tools/common/src/pe_icon.cpp).
        # CMake enables the RC language by itself with C/C++ on Windows (rc.exe with MSVC, windres with MinGW); the include
        # directory is where both look for the .ico named in the .rc.
        target_sources(factoria_player PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/windows/factoria_player.rc)
        target_include_directories(factoria_player PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/windows)
        set_source_files_properties(${CMAKE_CURRENT_SOURCE_DIR}/windows/factoria_player.rc PROPERTIES
            OBJECT_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/windows/factoria_player.ico
            COMPILE_DEFINITIONS "FA_VERSION_MAJOR=${PROJECT_VERSION_MAJOR};FA_VERSION_MINOR=${PROJECT_VERSION_MINOR};FA_VERSION_PATCH=${PROJECT_VERSION_PATCH}")
    endif()
    # `factoria_player --version` prints the version and build that `factoria version` prints (the release checks run it on Linux).
    if(FA_BUILD_TESTS)
        add_test(NAME player_version COMMAND factoria_player --version)
        set_tests_properties(player_version PROPERTIES PASS_REGULAR_EXPRESSION
                              "^factoria_player ${FA_ENGINE_VERSION} \\(build [^)]+\\)[\r\n]")
    endif()
endif()

# The Vulkan player of Linux and Android (M77-P9e2, docs/RENDERING.md "Choosing the GPU backend"): the same main.cpp
# with FA_PLAYER_VULKAN_VARIANT, linked with the renderer on Vulkan (fa_render_vulkan, engine/render/CMakeLists.txt). It
# starts first, draws with Vulkan, and hands over to factoria_player (exec of the sibling on Linux, the OpenGL activity
# on Android) when the game asks for OpenGL or when Vulkan cannot start. factoria_player itself is unchanged.
if(TARGET fa_render_vulkan)
    if(FA_PLATFORM STREQUAL "android")
        add_library(factoria_player_vulkan SHARED ${player_srcs})
        target_link_options(factoria_player_vulkan PRIVATE -u ANativeActivity_onCreate -Wl,-z,max-page-size=16384)
        target_link_libraries(factoria_player_vulkan PRIVATE android log EGL GLESv3)
    else()
        add_executable(factoria_player_vulkan ${player_srcs})
        if(FA_BUILD_TESTS)
            add_test(NAME player_vulkan_version COMMAND factoria_player_vulkan --version)
            set_tests_properties(player_vulkan_version PROPERTIES PASS_REGULAR_EXPRESSION
                                  "^factoria_player ${FA_ENGINE_VERSION} \\(build [^)]+\\)[\r\n]")
        endif()
    endif()
    target_compile_definitions(factoria_player_vulkan PRIVATE FA_PLAYER_VULKAN_VARIANT=1)
    # The objects first: they define what libfa_render.a would otherwise bring (see fa_render_vulkan).
    target_link_libraries(factoria_player_vulkan PRIVATE fa_render_vulkan)
    # The OpenGL player is the sibling the Vulkan one starts: building one builds both.
    add_dependencies(factoria_player_vulkan factoria_player)
endif()

# The development player (docs/LIVE_EDITS.md): the same player with the live link to the computer (engine/live,
# live/dev_link.cpp). The players that ship never link fa_live (fa_check_not_linked in the top-level CMakeLists.txt).
# Desktop and Android here (iOS above); a playable build has no use for it, and the web player cannot be linked.
if(NOT FA_PLAYER_PROFILE STREQUAL "playable")
    if(FA_PLATFORM MATCHES "^(linux|macos|windows)$")
        add_executable(factoria_player_dev ${player_srcs} ${CMAKE_CURRENT_SOURCE_DIR}/live/dev_link.cpp)
    elseif(FA_PLATFORM STREQUAL "android")
        # libfactoria_player_dev.so: OpenGL only (no Vulkan variant), linked like libfactoria_player.so.
        add_library(factoria_player_dev SHARED ${player_srcs} ${CMAKE_CURRENT_SOURCE_DIR}/live/dev_link.cpp)
        target_link_options(factoria_player_dev PRIVATE -u ANativeActivity_onCreate -Wl,-z,max-page-size=16384)
        target_link_libraries(factoria_player_dev PRIVATE android log EGL GLESv3)
    endif()
    if(TARGET factoria_player_dev AND NOT FA_PLATFORM STREQUAL "ios")
        target_compile_definitions(factoria_player_dev PRIVATE FA_PLAYER_LIVE=1)
        target_link_libraries(factoria_player_dev PRIVATE fa_live)
        target_include_directories(factoria_player_dev PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
    endif()
endif()

foreach(t factoria_player factoria_player_vulkan factoria_player_dev)
    if(NOT TARGET ${t})
        continue()
    endif()
    target_link_libraries(${t} PRIVATE fa_runtime fa_warnings)
    # fa_build_fingerprint.h (engine/core/CMakeLists.txt): the mobile players carry the fingerprint in their own code
    # (main.cpp).
    target_include_directories(${t} PRIVATE ${CMAKE_BINARY_DIR}/generated)
    add_dependencies(${t} fa_build_fingerprint)
endforeach()

# Every game ships the same player, so it links the whole engine; the linker drops the functions and data nothing
# reaches (about 1.1 MB, 11% of the macOS player; docs/EXPORTING.md, "Size of the player"). Static initializers and
# plugin entry points stay: plugins reach the engine through the FaPluginApi table, not through exported symbols.
# Android (NDK) and MSVC Release already do this by default, Emscripten too. No LTO: it saved 0.1 MB more and can change
# which code is inlined across modules, which the floating-point rules of the root CMakeLists.txt keep identical on
# every platform.
if(APPLE)
    target_link_options(factoria_player PRIVATE -Wl,-dead_strip)
elseif(FA_PLATFORM STREQUAL "linux" AND CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
    target_link_options(factoria_player PRIVATE -Wl,--gc-sections)
    if(TARGET factoria_player_vulkan)
        target_link_options(factoria_player_vulkan PRIVATE -Wl,--gc-sections)
    endif()
endif()

# Player size budgets (scripts/player-size.sh, docs/design/BUILDING_RELEASE.md "Player size budgets"). The CI jobs that
# measure the player configure with -DFA_PLAYER_LINK_MAP=ON so the report can say what each library adds:
#   - the linker writes a map next to the player, player/factoria_player.map (GNU ld, lld, ld64 and MSVC /MAP are read;
#     the web player's is wasm-ld's, in the lld format;
#   - the archives the player links, as player/player_libs-<config>.txt, one path per line, relative to the build
#     directory (a build in a container has other absolute paths than the host that measures it): what the report
#     falls back to where there is no map (web, iOS) and when a map cannot be read.
# Only link flags and a generated text file: no compile line changes, so the ccache is as warm as without the option.
if(FA_PLAYER_LINK_MAP)
    set(FA_PLAYER_MAP_FILE ${CMAKE_CURRENT_BINARY_DIR}/factoria_player.map)
    if(MSVC)
        target_link_options(factoria_player PRIVATE "/MAP:${FA_PLAYER_MAP_FILE}")
    elseif(APPLE AND NOT FA_PLATFORM STREQUAL "ios")
        target_link_options(factoria_player PRIVATE "-Wl,-map,${FA_PLAYER_MAP_FILE}")
    elseif(FA_PLATFORM STREQUAL "linux" OR FA_PLATFORM STREQUAL "android" OR FA_PLATFORM STREQUAL "windows"
           OR FA_PLATFORM STREQUAL "web")
        # The web player's map is wasm-ld's (lld format): what the linker placed, before wasm-opt shrinks it.
        target_link_options(factoria_player PRIVATE "-Wl,-Map=${FA_PLAYER_MAP_FILE}")
    endif()
    # The Vulkan player's own map (player/factoria_player_vulkan.map; budget entries linux-x64-vulkan,
    # android-*-vulkan).
    if(TARGET factoria_player_vulkan)
        if(APPLE)
            target_link_options(factoria_player_vulkan PRIVATE "-Wl,-map,${CMAKE_CURRENT_BINARY_DIR}/factoria_player_vulkan.map")
        else()
            target_link_options(factoria_player_vulkan PRIVATE "-Wl,-Map=${CMAKE_CURRENT_BINARY_DIR}/factoria_player_vulkan.map")
        endif()
    endif()

    # Every static library the player's link line reaches, found when the whole tree is configured (a library defined
    # after this directory is still found: the call is deferred to the end of the top-level CMakeLists.txt).
    function(fa_player_write_lib_list target)
        set(todo ${target})
        set(seen "")
        set(libs "")
        while(todo)
            list(POP_FRONT todo t)
            if(t IN_LIST seen)
                continue()
            endif()
            list(APPEND seen ${t})
            get_target_property(type ${t} TYPE)
            if(type STREQUAL "STATIC_LIBRARY")
                list(APPEND libs "$<PATH:RELATIVE_PATH,$<TARGET_FILE:${t}>,${CMAKE_BINARY_DIR}>")
            endif()
            set(props INTERFACE_LINK_LIBRARIES)
            if(NOT type STREQUAL "INTERFACE_LIBRARY")
                list(APPEND props LINK_LIBRARIES)
            endif()
            foreach(prop IN LISTS props)
                get_target_property(deps ${t} ${prop})
                if(NOT deps)
                    continue()
                endif()
                foreach(d IN LISTS deps)
                    string(REGEX REPLACE "^\\$<LINK_ONLY:(.*)>$" "\\1" d "${d}")
                    if(TARGET "${d}")
                        list(APPEND todo "${d}")
                    endif()
                endforeach()
            endforeach()
        endwhile()
        list(REMOVE_DUPLICATES libs)
        list(JOIN libs "\n" content)
        file(GENERATE OUTPUT "${CMAKE_BINARY_DIR}/player/player_libs-$<CONFIG>.txt" CONTENT "${content}\n")
    endfunction()
    if(FA_PLATFORM STREQUAL "ios")
        cmake_language(DEFER DIRECTORY ${CMAKE_SOURCE_DIR} CALL fa_player_write_lib_list factoria_player_main)
    else()
        cmake_language(DEFER DIRECTORY ${CMAKE_SOURCE_DIR} CALL fa_player_write_lib_list factoria_player)
    endif()
endif()
