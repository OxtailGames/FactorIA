# Writes the keys of a game into the player slot of a linked iOS app (docs/exporting/EXPORTING_MOBILE.md, "Protecting
# the game files on iOS"). `factoria export --platform ios --release` with export.protect cannot patch the player
# itself: Xcode links it afterwards. So the export writes the slot's content (player_slot.bin, 120 bytes, or 249 when the game
# has a storage secret) and the build
# of the app runs this script as a build phase of the factoria_player target, after the link and BEFORE Xcode signs the
# app (patching a signed app breaks its signature):
#   cmake -DEXE=<the app's executable> -DSLOT=<player_slot.bin> -P patch_player_slot.cmake
# The executable of a Debug build may be a stub that loads <EXE>.debug.dylib (Xcode 16 and later): the file that holds
# the slot is the one that gets patched, so the dylib next to the executable is looked at too.
#
# player_slot.bin is the first 120 bytes of a player slot (engine/core/include/fa/core/player_slot.h): the 16-byte
# marker, the version, the flags, the mask, the pack key XOR the mask and the signature's public key; with flag bit 2 (a
# storage secret) it goes on to byte 248: the secret's length byte and its masked bytes (bytes 120..248). The pack key
# and the secret in it are hidden behind the mask exactly as they are in the finished app; the key that signs packs (the
# private one) never leaves the project's key store. Only the flags, mask, masked key, public key and (when there is
# one) the secret field are written; the marker, the version and the other reserved bytes stay as found.
# Script mode starts with the policies of an old CMake (while(TRUE) is not a boolean there): set the same version as the
# engine's build.
cmake_minimum_required(VERSION 3.24)
if(NOT EXE OR NOT SLOT)
    message(FATAL_ERROR "usage: cmake -DEXE=<executable> -DSLOT=<player_slot.bin> -P patch_player_slot.cmake")
endif()
if(NOT EXISTS "${SLOT}")
    message(FATAL_ERROR "patch_player_slot: ${SLOT} does not exist. Export the game again with "
        "`factoria export --platform ios --release` (it writes player_slot.bin next to build_ios.sh).")
endif()
file(READ "${SLOT}" slotHex HEX)
string(LENGTH "${slotHex}" slotLength)
if(NOT slotLength EQUAL 240 AND NOT slotLength EQUAL 498)
    message(FATAL_ERROR "patch_player_slot: ${SLOT} is not a player slot (${slotLength} hex digits, 240 or 498 expected). "
        "Export the game again with `factoria export --platform ios --release`.")
endif()
string(SUBSTRING "${slotHex}" 0 32 marker)      # bytes 0..15
string(SUBSTRING "${slotHex}" 32 2 version)     # byte 16
string(SUBSTRING "${slotHex}" 40 2 flags)       # byte 20
string(SUBSTRING "${slotHex}" 48 192 block)     # bytes 24..119: mask, masked pack key, public key
# The flags the export wrote: a protected app has a pack key (bit 0, an encrypted pack), the public key (bit 1, a signed
# pack) or both, and no other bit is known. A game that is only signed has the flags 2.
math(EXPR flagsValue "0x${flags}")
math(EXPR flagsKnown "${flagsValue} & 3")
math(EXPR flagsUnknown "${flagsValue} & 248")
math(EXPR flagsSecret "${flagsValue} & 4")
set(withSecret FALSE)
if(slotLength EQUAL 498)
    set(withSecret TRUE)
endif()
if(flagsKnown EQUAL 0 OR flagsUnknown OR (flagsSecret AND NOT withSecret) OR (withSecret AND NOT flagsSecret))
    message(FATAL_ERROR "patch_player_slot: ${SLOT} has the flags 0x${flags}: a protected game's slot has a pack key "
        "(bit 0), the public key (bit 1) or both, the storage secret (bit 2, and then the file has 249 bytes) or "
        "not, and no other bit. "
        "Export the game again with `factoria export --platform ios --release`.")
endif()

# The executable is read in pieces (a player is tens of MB: as one hex string it would take hundreds of MB of CMake's
# memory in every build). A piece reaches 31 bytes past its end, so a marker on the border and its version byte are seen
# whole; a marker counts in the piece it STARTS in.
set(pieceBytes 1048576)
math(EXPR readBytes "${pieceBytes} + 31")
set(candidates "${EXE}" "${EXE}.debug.dylib")

# Pass 1 writes nothing: it finds every slot of every file and refuses what it does not understand (a slot of another
# version, more copies than a universal binary has slices), so that a refused build leaves the executable as it was.
set(files "")
foreach(file IN LISTS candidates)
    if(NOT EXISTS "${file}")
        continue()
    endif()
    file(SIZE "${file}" fileSize)
    set(slotAts "")
    set(offset 0)
    while(offset LESS fileSize)
        file(READ "${file}" chunk HEX OFFSET ${offset} LIMIT ${readBytes})
        set(rest "${chunk}")
        set(restAt 0)   # the hex digit of `rest` in `chunk`
        while(TRUE)
            string(FIND "${rest}" "${marker}" found)
            if(found EQUAL -1)
                break()
            endif()
            math(EXPR digit "${restAt} + ${found}")
            math(EXPR odd "${digit} % 2")
            math(EXPR byteInChunk "${digit} / 2")
            if(odd EQUAL 0 AND byteInChunk LESS pieceBytes)
                math(EXPR versionDigit "${digit} + 32")
                string(SUBSTRING "${chunk}" ${versionDigit} 2 foundVersion)
                math(EXPR byteAt "${offset} + ${byteInChunk}")
                if(NOT foundVersion STREQUAL version)
                    message(FATAL_ERROR "patch_player_slot: the slot in ${file} has version 0x${foundVersion}, "
                        "this export writes 0x${version}. Export the game again with the factoria of the FactorIA "
                        "version whose engine libraries this project links.")
                endif()
                list(APPEND slotAts ${byteAt})
            endif()
            math(EXPR skip "${found} + 1")
            string(SUBSTRING "${rest}" ${skip} -1 rest)
            math(EXPR restAt "${restAt} + ${skip}")
        endwhile()
        math(EXPR offset "${offset} + ${pieceBytes}")
    endwhile()
    list(LENGTH slotAts slotCount)
    if(slotCount GREATER 2)
        message(FATAL_ERROR "patch_player_slot: ${file} holds ${slotCount} player slots, a program has one per "
            "architecture (two at most). It is not a FactorIA player of this version: nothing was written.")
    endif()
    if(slotCount GREATER 0)
        list(APPEND files "${file}")
        string(MD5 key "${file}")
        set(slotsOf_${key} "${slotAts}")
    endif()
endforeach()
if(NOT files)
    message(FATAL_ERROR "patch_player_slot: no player slot in ${EXE} (or ${EXE}.debug.dylib), so the app could not "
        "open its game.pak. The engine libraries this project links are older than 0.43 or are not FactorIA's player: "
        "use the mobile/ios libraries of the FactorIA download that exported the project, and export again.")
endif()

# Pass 2: the flags, then the mask, the masked pack key and the public key (and the secret field), into every slot found.
foreach(file IN LISTS files)
    string(MD5 key "${file}")
    set(written 0)
    foreach(byteAt IN LISTS slotsOf_${key})
        math(EXPR flagsAt "${byteAt} + 20")
        math(EXPR blockAt "${byteAt} + 24")
        execute_process(COMMAND dd "if=${SLOT}" "of=${file}" bs=1 skip=20 seek=${flagsAt} count=1 conv=notrunc
            RESULT_VARIABLE r1 ERROR_VARIABLE e1 OUTPUT_QUIET)
        execute_process(COMMAND dd "if=${SLOT}" "of=${file}" bs=1 skip=24 seek=${blockAt} count=96 conv=notrunc
            RESULT_VARIABLE r2 ERROR_VARIABLE e2 OUTPUT_QUIET)
        set(e3 "")
        set(r3 0)
        if(withSecret)
            math(EXPR secretAt "${byteAt} + 120")
            execute_process(COMMAND dd "if=${SLOT}" "of=${file}" bs=1 skip=120 seek=${secretAt} count=129 conv=notrunc
                RESULT_VARIABLE r3 ERROR_VARIABLE e3 OUTPUT_QUIET)
        endif()
        if(NOT r1 EQUAL 0 OR NOT r2 EQUAL 0 OR NOT r3 EQUAL 0)
            message(FATAL_ERROR "patch_player_slot: cannot write into ${file}: ${e1}${e2}${e3}")
        endif()
        math(EXPR written "${written} + 1")
    endforeach()
    message(STATUS "patch_player_slot: ${written} slot(s) written into ${file}")
endforeach()

# Xcode with CODE_SIGNING_ALLOWED=NO (the simulator build of build_ios.sh --simulator) never signs the app again: the
# ad-hoc signature the linker wrote still covers the unpatched bytes, and the simulator kills a program whose pages no
# longer match it ("Code Signature Invalid"). With -DADHOC_RESIGN=ON the patched files get a new ad-hoc signature. A
# signing build (a device, an Archive) signs the app after this phase with the project's identity, so nothing is done
# then.
if(ADHOC_RESIGN AND "$ENV{CODE_SIGNING_ALLOWED}" STREQUAL "NO")
    foreach(file IN LISTS files)
        execute_process(COMMAND /usr/bin/codesign --force --sign - --timestamp=none "${file}"
            RESULT_VARIABLE r ERROR_VARIABLE e OUTPUT_QUIET)
        if(NOT r EQUAL 0)
            message(FATAL_ERROR "patch_player_slot: cannot sign ${file} again: ${e}")
        endif()
        message(STATUS "patch_player_slot: ${file} signed again (ad hoc: this build does not sign the app)")
    endforeach()
endif()
