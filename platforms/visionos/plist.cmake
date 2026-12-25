# visionOS Info.plist generation (player/CMakeLists.txt, the build of the app from the engine source that
# `factoria export --platform visionos` scripts).
# Needs FA_GAME_BUNDLE_ID, FA_GAME_NAME and FA_GAME_VERSION. FA_GAME_BUILD (optional) is the build number.
# FA_GAME_IMMERSIVE (ON: the app opens an immersive space, for a game played in the headset; OFF: a window),
# FA_GAME_IMMERSION (full | mixed), FA_GAME_FOVEATION, FA_GAME_NON_EXEMPT_ENCRYPTION and FA_GAME_INFO_PLIST_EXTRA
# (a file of more <key>/<value> pairs) are optional.
set(FA_VISIONOS_PLIST_DIR ${CMAKE_CURRENT_LIST_DIR})  # captured at include time: inside the macro it is the caller's dir

macro(fa_visionos_configure_plist out)
    if(FA_GAME_BUILD)
        set(FA_GAME_BUILD_VALUE "${FA_GAME_BUILD}")
    else()
        set(FA_GAME_BUILD_VALUE "${FA_GAME_VERSION}")
    endif()
    if(FA_GAME_NON_EXEMPT_ENCRYPTION)
        set(FA_VISIONOS_NON_EXEMPT_ENCRYPTION "<true/>")
    else()
        set(FA_VISIONOS_NON_EXEMPT_ENCRYPTION "<false/>")
    endif()
    if(CMAKE_OSX_DEPLOYMENT_TARGET)
        set(FA_VISIONOS_MINIMUM "${CMAKE_OSX_DEPLOYMENT_TARGET}")
    else()
        set(FA_VISIONOS_MINIMUM "2.0")
    endif()
    if(NOT FA_GAME_IMMERSION MATCHES "^(full|mixed)$")
        message(FATAL_ERROR "FA_GAME_IMMERSION='${FA_GAME_IMMERSION}' is not an immersion style. Use full or mixed.")
    endif()
    set(FA_VISIONOS_IMMERSION "${FA_GAME_IMMERSION}")
    if(FA_GAME_FOVEATION)
        set(FA_VISIONOS_FOVEATION "<true/>")
    else()
        set(FA_VISIONOS_FOVEATION "<false/>")
    endif()
    if(FA_GAME_IMMERSIVE)
        set(FA_VISIONOS_SCENE_ROLE "CPSceneSessionRoleImmersiveSpaceApplication")
        if(FA_GAME_IMMERSION STREQUAL "mixed")
            set(_fa_style "UIImmersionStyleMixed")
        else()
            set(_fa_style "UIImmersionStyleFull")
        endif()
        set(FA_VISIONOS_SCENES "<key>CPSceneSessionRoleImmersiveSpaceApplication</key>
			<array><dict><key>UISceneInitialImmersionStyle</key><string>${_fa_style}</string></dict></array>")
    else()
        set(FA_VISIONOS_SCENE_ROLE "UIWindowSceneSessionRoleApplication")
        set(FA_VISIONOS_SCENES "")
    endif()
    set(FA_VISIONOS_PLIST_EXTRA "")
    if(FA_GAME_INFO_PLIST_EXTRA)
        if(NOT EXISTS "${FA_GAME_INFO_PLIST_EXTRA}")
            message(FATAL_ERROR "FA_GAME_INFO_PLIST_EXTRA='${FA_GAME_INFO_PLIST_EXTRA}' does not exist. "
                "Export the game again with `factoria export --platform visionos` (it writes the file next to "
                "build_visionos.sh).")
        endif()
        file(READ "${FA_GAME_INFO_PLIST_EXTRA}" FA_VISIONOS_PLIST_EXTRA)
    endif()
    # XML-escape the display name for the plist.
    string(REPLACE "&" "&amp;" FA_GAME_NAME_XML "${FA_GAME_NAME}")
    string(REPLACE "<" "&lt;" FA_GAME_NAME_XML "${FA_GAME_NAME_XML}")
    string(REPLACE ">" "&gt;" FA_GAME_NAME_XML "${FA_GAME_NAME_XML}")
    configure_file(${FA_VISIONOS_PLIST_DIR}/Info.plist.in ${out} @ONLY)
endmacro()
