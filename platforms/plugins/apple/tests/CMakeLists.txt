# The self-test of the Apple plugin's pure parts (platforms/plugins/apple/src/Integrity.swift, Ownership.swift): the App Attest token's
# assembly and key life cycle against a fake DCAppAttestService and keychain, the error mapping, the shape of the ownership answer.
# It compiles the Swift sources with swiftc, so it exists on a Mac with Xcode only. Added by the root CMakeLists.txt when
# FA_BUILD_TESTS is on, on macOS. App Attest itself needs a real device: tools/cli/tests/apple_probe.js is the manual check.
find_program(FA_XCRUN xcrun)
if(FA_XCRUN)
    execute_process(COMMAND ${FA_XCRUN} --sdk macosx --find swiftc OUTPUT_VARIABLE fa_swiftc RESULT_VARIABLE fa_swiftc_status
                    OUTPUT_STRIP_TRAILING_WHITESPACE ERROR_QUIET)
    if(fa_swiftc_status EQUAL 0)
        add_test(NAME apple_plugin_selftest COMMAND sh ${CMAKE_CURRENT_LIST_DIR}/run_selftest.sh ${CMAKE_CURRENT_BINARY_DIR}/work)
        set_tests_properties(apple_plugin_selftest PROPERTIES TIMEOUT 600)
    else()
        message(STATUS "apple plugin self-test skipped: swiftc was not found (install Xcode)")
    endif()
endif()
