# Writes the keys of a game into the player slot of a linked iOS app (docs/exporting/EXPORTING_MOBILE.md, "Protecting the game
# files on iOS"). `factoria export --platform ios --release` with export.protect cannot patch the player itself: Xcode links it
# afterwards. So the export writes the slot's content (player_slot.bin, 120 bytes) and the build of the app runs this script as
# a build phase of the factoria_player target, after the link and BEFORE Xcode signs the app (patching a signed app breaks its
# signature):
#   cmake -DEXE=<the app's executable> -DSLOT=<player_slot.bin> -P patch_player_slot.cmake
# The executable of a Debug build may be a stub that loads <EXE>.debug.dylib (Xcode 16 and later): the file that holds the slot
# is the one that gets patched, so the dylib next to the executable is looked at too.
#
# player_slot.bin is the first 120 bytes of a player slot (engine/core/include/fa/core/player_slot.h): the 16-byte marker, the
# version, the flags, the mask, the pack key XOR the mask and the signature's public key. The pack key in it is hidden behind
# the mask exactly as it is in the finished app; the key that signs packs (the private one) never leaves the project's key store.
# Only the version, flags, mask, masked key and public key are written; the marker and the 136 reserved bytes stay as found.
if(NOT EXE OR NOT SLOT)
    message(FATAL_ERROR "usage: cmake -DEXE=<executable> -DSLOT=<player_slot.bin> -P patch_player_slot.cmake")
endif()
if(NOT EXISTS "${SLOT}")
    message(FATAL_ERROR "patch_player_slot: ${SLOT} does not exist. Export the game again with "
        "`factoria export --platform ios --release` (it writes player_slot.bin next to build_ios.sh).")
endif()
file(READ "${SLOT}" slotHex HEX)
string(LENGTH "${slotHex}" slotLength)
if(NOT slotLength EQUAL 240)
    message(FATAL_ERROR "patch_player_slot: ${SLOT} is not a player slot (${slotLength} hex digits, 240 expected). "
        "Export the game again with `factoria export --platform ios --release`.")
endif()
string(SUBSTRING "${slotHex}" 0 32 marker)      # bytes 0..15
string(SUBSTRING "${slotHex}" 32 2 version)     # byte 16
string(SUBSTRING "${slotHex}" 40 2 flags)       # byte 20
string(SUBSTRING "${slotHex}" 48 192 block)     # bytes 24..119: mask, masked pack key, public key

set(candidates "${EXE}" "${EXE}.debug.dylib")
set(patchedFiles "")
foreach(file IN LISTS candidates)
    if(NOT EXISTS "${file}")
        continue()
    endif()
    file(READ "${file}" bytesHex HEX)
    set(rest "${bytesHex}")
    set(restAt 0)   # the hex digit of `rest` in the file
    set(slotsHere 0)
    while(TRUE)
        string(FIND "${rest}" "${marker}" found)
        if(found EQUAL -1)
            break()
        endif()
        math(EXPR digit "${restAt} + ${found}")
        math(EXPR odd "${digit} % 2")
        if(odd EQUAL 0)
            math(EXPR byteAt "${digit} / 2")
            math(EXPR versionDigit "${digit} + 32")
            string(SUBSTRING "${bytesHex}" ${versionDigit} 2 foundVersion)
            if(NOT foundVersion STREQUAL version)
                message(FATAL_ERROR "patch_player_slot: the slot in ${file} has version 0x${foundVersion}, this export "
                    "writes 0x${version}. Export the game again with the factoria of the FactorIA version whose engine "
                    "libraries this project links.")
            endif()
            math(EXPR flagsAt "${byteAt} + 20")
            math(EXPR blockAt "${byteAt} + 24")
            execute_process(COMMAND dd "if=${SLOT}" "of=${file}" bs=1 skip=20 seek=${flagsAt} count=1 conv=notrunc
                RESULT_VARIABLE r1 ERROR_VARIABLE e1 OUTPUT_QUIET)
            execute_process(COMMAND dd "if=${SLOT}" "of=${file}" bs=1 skip=24 seek=${blockAt} count=96 conv=notrunc
                RESULT_VARIABLE r2 ERROR_VARIABLE e2 OUTPUT_QUIET)
            if(NOT r1 EQUAL 0 OR NOT r2 EQUAL 0)
                message(FATAL_ERROR "patch_player_slot: cannot write into ${file}: ${e1}${e2}")
            endif()
            math(EXPR slotsHere "${slotsHere} + 1")
        endif()
        math(EXPR skip "${found} + 1")
        string(SUBSTRING "${rest}" ${skip} -1 rest)
        math(EXPR restAt "${restAt} + ${skip}")
    endwhile()
    if(slotsHere GREATER 0)
        list(APPEND patchedFiles "${file}")
        message(STATUS "patch_player_slot: ${slotsHere} slot(s) written into ${file}")
    endif()
endforeach()
if(NOT patchedFiles)
    message(FATAL_ERROR "patch_player_slot: no player slot in ${EXE} (or ${EXE}.debug.dylib), so the app could not open its "
        "game.pak. The engine libraries this project links are older than 0.43 or are not FactorIA's player: use the "
        "mobile/ios libraries of the FactorIA download that exported the project, and export again.")
endif()
