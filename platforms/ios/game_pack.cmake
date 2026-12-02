# The game of an export with export.protect (`factoria export --platform ios --release`): one game.pak in the app bundle
# instead of the game/ folder, and the keys of the game written into the player slot. build_ios.sh passes
#   -DFA_GAME_PACK=<export>/game.pak            the encrypted and signed pack
#   -DFA_GAME_PLAYER_SLOT=<export>/player_slot.bin   the slot's content (platforms/common/patch_player_slot.cmake)
# Both are PATHS: the generated Xcode project holds no key. The pack is copied and the slot written after the link and
# before Xcode signs the app, so that the signature covers the patched executable and the pack.

# Where the app is, for a build phase of `target` that copies into or patches it: sets <bundleDirVar> to the folder of
# the app's files and <exeFileVar> to its executable. With the Xcode generator these are the build's own variables,
# which the build phase's shell expands. NOT the generator expression $<TARGET_BUNDLE_CONTENT_DIR:...>: that is always
# build/<Config>-<sdk>/<app>.app, while an Archive (Product > Archive, xcodebuild archive) builds the app in another
# folder (ArchiveIntermediates), so an expression would copy the game into and patch an old app of build/ (or none) and
# leave the archived one without it. The quotes keep a path with spaces whole. Use the results in commands that are NOT
# VERBATIM: the variables must reach the shell as they are (and with the Xcode generator a bundle path holds
# ${EFFECTIVE_PLATFORM_NAME}).
function(fa_ios_bundle_paths target bundleDirVar exeFileVar)
    if(CMAKE_GENERATOR STREQUAL "Xcode")
        set(${bundleDirVar} "\"\${TARGET_BUILD_DIR}/\${CONTENTS_FOLDER_PATH}\"" PARENT_SCOPE)
        set(${exeFileVar} "\"\${TARGET_BUILD_DIR}/\${EXECUTABLE_PATH}\"" PARENT_SCOPE)
    else()
        set(${bundleDirVar} "$<TARGET_BUNDLE_CONTENT_DIR:${target}>" PARENT_SCOPE)
        set(${exeFileVar} "$<TARGET_BUNDLE_CONTENT_DIR:${target}>/$<TARGET_FILE_NAME:${target}>" PARENT_SCOPE)
    endif()
endfunction()

function(fa_ios_add_game_pack target)
    if(NOT FA_GAME_PACK)
        return()
    endif()
    if(NOT EXISTS "${FA_GAME_PACK}")
        message(FATAL_ERROR "FA_GAME_PACK='${FA_GAME_PACK}' does not exist. "
            "Export the game again with `factoria export --platform ios --release` "
            "(it writes game.pak next to build_ios.sh).")
    endif()
    if(NOT FA_GAME_PLAYER_SLOT)
        message(FATAL_ERROR "FA_GAME_PACK is set but FA_GAME_PLAYER_SLOT is not: the app would hold a pack its player "
            "has no keys for and would refuse to start. Pass -DFA_GAME_PLAYER_SLOT=<export>/player_slot.bin "
            "(build_ios.sh does), or export the game again with `factoria export --platform ios --release`.")
    endif()
    if(NOT EXISTS "${FA_GAME_PLAYER_SLOT}")
        message(FATAL_ERROR "FA_GAME_PLAYER_SLOT='${FA_GAME_PLAYER_SLOT}' does not exist. "
            "Export the game again with `factoria export --platform ios --release` "
            "(it writes player_slot.bin next to build_ios.sh).")
    endif()
    fa_ios_bundle_paths(${target} bundleDir exeFile)
    add_custom_command(TARGET ${target} POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E make_directory "${bundleDir}"
        COMMAND ${CMAKE_COMMAND} -E copy "${FA_GAME_PACK}" "${bundleDir}/game.pak"
        COMMENT "Copying game.pak into the app bundle")
    # The licenses of the engine inside the game (export.cpp: write_notices) sit next to the pack; the app ships them as
    # the game/ folder of an unprotected export does.
    get_filename_component(packDir "${FA_GAME_PACK}" DIRECTORY)
    if(EXISTS "${packDir}/FACTORIA_NOTICES.txt")
        add_custom_command(TARGET ${target} POST_BUILD
            COMMAND ${CMAKE_COMMAND} -E copy "${packDir}/FACTORIA_NOTICES.txt" "${bundleDir}/FACTORIA_NOTICES.txt"
            COMMENT "Copying FACTORIA_NOTICES.txt into the app bundle")
    endif()
    # In the engine checkout the script sits in platforms/common, in an exported project next to this file.
    set(script "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/patch_player_slot.cmake")
    if(NOT EXISTS "${script}")
        set(script "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/../common/patch_player_slot.cmake")
    endif()
    add_custom_command(TARGET ${target} POST_BUILD
        COMMAND ${CMAKE_COMMAND} "-DEXE=${exeFile}" "-DSLOT=${FA_GAME_PLAYER_SLOT}" -DADHOC_RESIGN=ON -P "${script}"
        COMMENT "Writing the game's keys into the player")
endfunction()
