fa_add_module(ui
    DEPS fa_core fa_scene fa_platform)
# The layouts of the virtual keyboard (src/virtual_keyboard.cpp).
fa_embed_files(fa_ui fa::ui_data embedded_keyboards
    FILES ${CMAKE_CURRENT_SOURCE_DIR}/data/keyboards/de.json ${CMAKE_CURRENT_SOURCE_DIR}/data/keyboards/email.json
          ${CMAKE_CURRENT_SOURCE_DIR}/data/keyboards/en.json ${CMAKE_CURRENT_SOURCE_DIR}/data/keyboards/es.json
          ${CMAKE_CURRENT_SOURCE_DIR}/data/keyboards/fr.json ${CMAKE_CURRENT_SOURCE_DIR}/data/keyboards/it.json
          ${CMAKE_CURRENT_SOURCE_DIR}/data/keyboards/numeric.json ${CMAKE_CURRENT_SOURCE_DIR}/data/keyboards/pt.json
          ${CMAKE_CURRENT_SOURCE_DIR}/data/keyboards/symbols.json
    BASE ${CMAKE_CURRENT_SOURCE_DIR}/data)
fa_add_tests(ui)
