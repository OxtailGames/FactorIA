# fa_editor: the visual editor (Dear ImGui docking + sokol). Entry point:
# fa::run_editor() in <fa/editor/editor.h>, called by `factoria editor`.
add_library(fa_editor STATIC)
file(GLOB_RECURSE editor_srcs CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/src/*.cpp)
if(APPLE)
    # *_apple.mm: Metal window read-back for the autotest screenshots.
    file(GLOB_RECURSE editor_objc_srcs CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/src/*_apple.mm)
    set_source_files_properties(${editor_objc_srcs} PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
    list(APPEND editor_srcs ${editor_objc_srcs})
endif()
target_sources(fa_editor PRIVATE ${editor_srcs})
target_include_directories(fa_editor PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)
target_link_libraries(fa_editor PUBLIC fa_tooling PRIVATE fa_warnings)
target_link_libraries(fa_editor PUBLIC fa_ai fa_mcp PRIVATE fa_ext_imgui fa_ext_sokol)
target_link_libraries(fa_editor PUBLIC fa_toolui)  # menu_model.h: the menus' data is shared with the tools' own interface
target_link_libraries(fa_editor PRIVATE ${CMAKE_DL_LIBS} fa_live)  # device commands and device errors
set_property(SOURCE src/update.cpp APPEND PROPERTY COMPILE_DEFINITIONS FA_UPDATE_REPO="${FA_UPDATE_REPO}")
if(WIN32)
    target_link_libraries(fa_editor PRIVATE ole32 shell32 uuid)  # folder_picker.cpp: IFileOpenDialog
endif()

# The editor's texts, one folder per language (docs/design/TOOLUI.md, "Texts"); header "editor_strings_files.h",
# namespace fa_editor_strings.
file(GLOB editor_string_files CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/strings/*/*.json)
fa_embed_files(fa_editor fa_editor_strings editor_strings_files
    FILES ${editor_string_files}
    BASE ${CMAKE_CURRENT_SOURCE_DIR}/strings)

# The editor UI font (DejaVu Sans) is embedded; header "editor_fonts.h", namespace fa_editor_fonts.
fa_embed_files(fa_editor fa_editor_fonts editor_fonts
    FILES ${FA_ROOT}/engine/render/assets/fonts/DejaVuSans.ttf
    BASE ${FA_ROOT}/engine/render/assets/fonts)

# The FactorIA icon (window and Dock; tools/editor/icon/make_icons.py makes it); header "editor_icon.h", namespace
# fa_editor_icon.
file(GLOB editor_icon_pngs CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/icon/*.png)
fa_embed_files(fa_editor fa_editor_icon editor_icon FILES ${editor_icon_pngs} BASE ${CMAKE_CURRENT_SOURCE_DIR}/icon)

if(FA_BUILD_TESTS)
    file(GLOB editor_tests CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/tests/*.cpp)
    if(editor_tests)
        add_executable(fa_test_editor ${editor_tests} ${FA_ROOT}/cmake/doctest_main.cpp)
        target_link_libraries(fa_test_editor PRIVATE fa_editor fa_ext_imgui fa_ext_sokol fa_ext_doctest fa_warnings)
        target_include_directories(fa_test_editor PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)
        target_include_directories(fa_test_editor PRIVATE ${FA_GENERATED_DIR})  # fa_test_paths.h: FA_REPO_ROOT
        add_test(NAME editor COMMAND fa_test_editor WORKING_DIRECTORY ${FA_ROOT})
    endif()
    # Windowed end-to-end test: opens a temp project in the real editor window,
    # exercises select/edit commands/undo/play/stop/AI marshaling and writes screenshots.
    # Window screenshots read the back buffer (ui::read_backbuffer): GL on Linux, under xvfb-run, and Metal on macOS and D3D11 on
    # Windows (swap chain buffer copied to a staging texture), in a real window (the user's session).
    file(GLOB editor_autotest CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/tests/gpu/*.cpp)
    find_program(FA_XVFB_RUN_EDITOR xvfb-run)
    if(editor_autotest)
        add_executable(fa_editor_autotest ${editor_autotest})
        target_link_libraries(fa_editor_autotest PRIVATE fa_editor fa_warnings)
        set(editor_autotest_runs OFF)
        set(editor_autotest_xvfb OFF)
        if(FA_XVFB_RUN_EDITOR AND FA_PLATFORM STREQUAL "linux")
            set(editor_autotest_runs ON)
            set(editor_autotest_xvfb ON)
        elseif(FA_PLATFORM STREQUAL "macos" OR FA_PLATFORM STREQUAL "windows")
            set(editor_autotest_runs ON)
        endif()
        if(editor_autotest_runs)
            # The sections of the autotest (src/autotest_sections.h) in five ctest entries that ctest -j runs at the same time,
            # each in its own window, temp project and output folder (test-output/editor/<entry>, uploaded by CI on failure).
            # Balanced by the frames each section draws (the table a run prints at the end): every entry stays well under
            # the 8,000 of atFrameBudget_ (editor_internal.h), at most about 6,700 of them;
            # E, F, M5 and N stay together in one entry only for that balance of frames. FA_EDITOR_AUTOTEST=1 alone still plays every section
            # in one window, and FA_EDITOR_AUTOTEST_SECTIONS=K,M only those (docs/EDITOR.md).
            set(editor_autotest_entries
                "1:I,I4,J,Q,R,U,X,Z,M3,P3,X2,X3,L4,T3,F3,U3,UW,UX,WC,CM,DR,FR,EN,AU,PW,EX"
                "2:S,A,G,G2,H,L,V,B2,C2,E2,G3,Q3,Q4,M8,D3,SP,VH,EY,EF,EZ"
                "3:B,C,D,M,M4,O,P,W,E3,S2,R4,W2,T4,P5,D4,WM,SB,BA,J3,PF"
                "4:T,A2,A3,E,F,K,M5,N,Y,H2,K2,E4,P4,V2,TM,T5,V1,AG,TB"
                "5:D2,F2,I2,J2,K3,L3,N3,M6,M9,O3,MD,Q2,R2,R3,T2,S3,U2,M7,L1,L2,L5,DV")
            set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/src/autotest_sections.h)
            file(STRINGS ${CMAKE_CURRENT_SOURCE_DIR}/src/autotest_sections.h editor_autotest_rows REGEX "^ *\\{\"[A-Z0-9]+\", ")
            set(editor_autotest_ids "")
            foreach(editor_autotest_row IN LISTS editor_autotest_rows)
                string(REGEX REPLACE "^ *\\{\"([A-Z0-9]+)\".*" "\\1" editor_autotest_id "${editor_autotest_row}")
                list(APPEND editor_autotest_ids ${editor_autotest_id})
            endforeach()
            list(JOIN editor_autotest_ids ", " editor_autotest_all)
            set(editor_autotest_seen "")
            set(editor_autotest_server 110)
            foreach(editor_autotest_entry IN LISTS editor_autotest_entries)
                string(REPLACE ":" ";" editor_autotest_parts "${editor_autotest_entry}")
                list(GET editor_autotest_parts 0 editor_autotest_n)
                list(GET editor_autotest_parts 1 editor_autotest_sections)
                string(REPLACE "," ";" editor_autotest_picked "${editor_autotest_sections}")
                foreach(editor_autotest_id IN LISTS editor_autotest_picked)
                    if(NOT editor_autotest_id IN_LIST editor_autotest_ids)
                        message(FATAL_ERROR "tools/editor/CMakeLists.txt: the ctest entry editor_autotest_${editor_autotest_n} "
                            "names the section '${editor_autotest_id}', which src/autotest_sections.h does not have. Its sections: "
                            "${editor_autotest_all}. Fix the name in editor_autotest_entries.")
                    endif()
                    if(editor_autotest_id IN_LIST editor_autotest_seen)
                        message(FATAL_ERROR "tools/editor/CMakeLists.txt: the section '${editor_autotest_id}' is in two "
                            "editor_autotest entries. Keep it in one of editor_autotest_entries: every section runs exactly once.")
                    endif()
                    list(APPEND editor_autotest_seen ${editor_autotest_id})
                endforeach()
                # Under xvfb-run -a, each entry looks for a free display from its own number: two entries starting at the same
                # moment would otherwise both take the first free one, and one Xvfb would fail to start.
                set(editor_autotest_launcher "")
                if(editor_autotest_xvfb)
                    set(editor_autotest_launcher ${FA_XVFB_RUN_EDITOR} -a -n ${editor_autotest_server} -s "-screen 0 1600x900x24")
                endif()
                math(EXPR editor_autotest_server "${editor_autotest_server} + 10")
                add_test(NAME editor_autotest_${editor_autotest_n}
                    COMMAND ${editor_autotest_launcher} $<TARGET_FILE:fa_editor_autotest>
                    WORKING_DIRECTORY ${FA_ROOT})
                # TIMEOUT: an entry takes 45-110 s alone; under ctest -j the five share the runner's CPUs (and its software GPU),
                # so 120 s was too tight, and 300 s too once the M75 sections (T3, F3, W2) came: the GCC job under Xvfb took
                # 160-220 s per entry on one runner and went past 300 s on a slower one. Splitting into more entries does not
                # help (ctest --parallel 4 on 4 vCPUs: the work is the same). A hang is still caught: each wait of a section gives
                # up after 60 s.
                set_tests_properties(editor_autotest_${editor_autotest_n} PROPERTIES LABELS "gpu;window" TIMEOUT 900
                    SKIP_RETURN_CODE 77)  # 77: every display of this Mac sleeps (engine/platform/src/display_watchdog.h)
                # APPEND: add_test (cmake/FactoriaHelpers.cmake) already put the Windows-rules variable in ENVIRONMENT.
                set_property(TEST editor_autotest_${editor_autotest_n} APPEND PROPERTY ENVIRONMENT
                    "FA_EDITOR_AUTOTEST=1;FA_EDITOR_AUTOTEST_SECTIONS=${editor_autotest_sections};FA_EDITOR_AUTOTEST_OUT=${CMAKE_BINARY_DIR}/test-output/editor/autotest_${editor_autotest_n}")
                # Section S3 (Play > Let the AI Play) runs the build tree's own factoria as the bot's child process: the editor
                # autotest sits in tools/editor/, not next to it. Without it (a build without the command line tool) that section
                # tests the "factoria not found" path instead.
                set_property(TEST editor_autotest_${editor_autotest_n} APPEND PROPERTY ENVIRONMENT "FA_FACTORIA_EXE=$<TARGET_FILE:factoria>")
                # Windows: one entry at a time (the other tests still run beside it). Five editors at once on the CI runner's
                # software D3D11 (WARP) and 4 vCPUs all ran past their timeout; Linux gives each entry its own Xvfb.
                if(FA_PLATFORM STREQUAL "windows")
                    set_tests_properties(editor_autotest_${editor_autotest_n} PROPERTIES RESOURCE_LOCK editor_autotest)
                endif()
            endforeach()
            foreach(editor_autotest_id IN LISTS editor_autotest_ids)
                if(NOT editor_autotest_id IN_LIST editor_autotest_seen)
                    message(FATAL_ERROR "tools/editor/CMakeLists.txt: the autotest section '${editor_autotest_id}' "
                        "(src/autotest_sections.h) is in no editor_autotest entry, so ctest would never run it. Add it to one of "
                        "editor_autotest_entries: the one with the fewest frames in the table the autotest prints at the end.")
                endif()
            endforeach()
            # No-project start: welcome dialog, then Open/New switches to a real project (graphics teardown/rebuild).
            set(editor_autotest_launcher "")
            if(editor_autotest_xvfb)
                set(editor_autotest_launcher ${FA_XVFB_RUN_EDITOR} -a -n ${editor_autotest_server} -s "-screen 0 1600x900x24")
            endif()
            add_test(NAME editor_autotest_welcome
                COMMAND ${editor_autotest_launcher} $<TARGET_FILE:fa_editor_autotest>
                WORKING_DIRECTORY ${FA_ROOT})
            set_tests_properties(editor_autotest_welcome PROPERTIES LABELS "gpu;window" TIMEOUT 120
                SKIP_RETURN_CODE 77)  # as the entries above: the display watchdog ends the run with 77
            set_property(TEST editor_autotest_welcome APPEND PROPERTY ENVIRONMENT
                "FA_EDITOR_AUTOTEST=welcome;FA_EDITOR_AUTOTEST_OUT=${CMAKE_BINARY_DIR}/test-output/editor/welcome")
        endif()
    endif()
endif()
