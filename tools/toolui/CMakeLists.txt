# The developer tools' own interface (docs/design/TOOLUI.md): the tree of a window, its layout, texts and registry, and
# the drawing helpers, theme and icons (docs/design/TOOLUI_DRAWING.md). It draws with render::UiPainter and knows nothing of ImGui, a World or the editor, and players never link it.
fa_add_module(toolui
    DEPS fa_core fa_platform fa_render fa_scene
)

# The tools' own string tables, one per language (docs/design/TOOLUI.md, "Texts").
file(GLOB toolui_string_files CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/strings/*.json)
fa_embed_files(fa_toolui fa::toolui_strings embedded_toolui_strings
    FILES ${toolui_string_files}
    BASE ${CMAKE_CURRENT_SOURCE_DIR}/strings)

fa_add_tests(toolui)
if(TARGET fa_test_toolui)
    # The curve editor is checked against the curves the engine evaluates.
    target_link_libraries(fa_test_toolui PRIVATE fa_scene)
    # fa_toolui_gallery: everything the helpers draw, dark and light at 1x and 2x, as PNG files (tests/programs/). It
    # reads the picture back with the painter's private headers, as the renderer's own tests do.
    add_executable(fa_toolui_gallery tests/programs/gallery.cpp tests/programs/gallery_widgets.cpp
        tests/programs/gallery_views.cpp tests/programs/gallery_text.cpp tests/programs/gallery_dock.cpp
        tests/programs/gallery_pickers.cpp
        tests/programs/gallery_canvas.cpp)
    target_link_libraries(fa_toolui_gallery PRIVATE fa_toolui fa_render fa_platform fa_core fa_warnings)
    target_include_directories(fa_toolui_gallery PRIVATE "${PROJECT_SOURCE_DIR}/engine/render/src")
    add_test(NAME toolui_gallery
        COMMAND fa_toolui_gallery "${PROJECT_BINARY_DIR}/toolui_gallery"
        WORKING_DIRECTORY "${PROJECT_SOURCE_DIR}")
    set_tests_properties(toolui_gallery PROPERTIES LABELS gpu SKIP_RETURN_CODE 77 TIMEOUT 120)

    # fa_toolui_windows: the windows of a layout on the real system, to be run by a person or an agent on a desktop
    # (not a test: it opens windows).
    add_executable(fa_toolui_windows tests/programs/tool_windows.cpp)
    target_link_libraries(fa_toolui_windows PRIVATE fa_toolui fa_render fa_platform fa_core fa_warnings)
    if(APPLE)
        target_sources(fa_toolui_windows PRIVATE tests/programs/tool_windows_capture_apple.mm)
        set_source_files_properties(tests/programs/tool_windows_capture_apple.mm PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
    endif()
endif()
