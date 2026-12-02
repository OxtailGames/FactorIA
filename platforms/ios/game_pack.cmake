# The game of an export with export.protect (`factoria export --platform ios --release`): one game.pak in the app bundle
# instead of the game/ folder, and the keys of the game written into the player slot. build_ios.sh passes
#   -DFA_GAME_PACK=<export>/game.pak            the encrypted and signed pack
#   -DFA_GAME_PLAYER_SLOT=<export>/player_slot.bin   the slot's content (platforms/common/patch_player_slot.cmake)
# Both are PATHS: the generated Xcode project holds no key. The pack is copied and the slot written after the link and before
# Xcode signs the app, so that the signature covers the patched executable and the pack.
function(fa_ios_add_game_pack target)
    if(NOT FA_GAME_PACK)
        return()
    endif()
    if(NOT EXISTS "${FA_GAME_PACK}")
        message(FATAL_ERROR "FA_GAME_PACK='${FA_GAME_PACK}' does not exist. "
            "Export the game again with `factoria export --platform ios --release` (it writes game.pak next to build_ios.sh).")
    endif()
    # Not VERBATIM on purpose: with the Xcode generator the bundle path contains ${EFFECTIVE_PLATFORM_NAME}, which the
    # build-phase shell must expand.
    add_custom_command(TARGET ${target} POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E copy "${FA_GAME_PACK}" "$<TARGET_BUNDLE_CONTENT_DIR:${target}>/game.pak"
        COMMENT "Copying game.pak into the app bundle")
    # The licenses of the engine inside the game (export.cpp: write_notices) sit next to the pack; the app ships them as the
    # game/ folder of an unprotected export does.
    get_filename_component(packDir "${FA_GAME_PACK}" DIRECTORY)
    if(EXISTS "${packDir}/FACTORIA_NOTICES.txt")
        add_custom_command(TARGET ${target} POST_BUILD
            COMMAND ${CMAKE_COMMAND} -E copy "${packDir}/FACTORIA_NOTICES.txt"
                "$<TARGET_BUNDLE_CONTENT_DIR:${target}>/FACTORIA_NOTICES.txt"
            COMMENT "Copying FACTORIA_NOTICES.txt into the app bundle")
    endif()
    if(FA_GAME_PLAYER_SLOT)
        # In the engine checkout the script sits in platforms/common, in an exported project next to this file.
        set(script "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/patch_player_slot.cmake")
        if(NOT EXISTS "${script}")
            set(script "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/../common/patch_player_slot.cmake")
        endif()
        add_custom_command(TARGET ${target} POST_BUILD
            COMMAND ${CMAKE_COMMAND} "-DEXE=$<TARGET_BUNDLE_CONTENT_DIR:${target}>/$<TARGET_FILE_NAME:${target}>"
                "-DSLOT=${FA_GAME_PLAYER_SLOT}" -P "${script}"
            COMMENT "Writing the game's keys into the player")
    endif()
endfunction()
