// What the editor's own dialogs and notices share (dialogs.cpp, unsaved.cpp, play_session.cpp, feedback_share_ui.cpp,
// wall_panel.cpp).
#pragma once

#include <string_view>

#include "fa/toolui/text.h"
#include "fa/toolui/theme.h"
#include "fa/toolui/tree.h"

namespace fa::editor {

// A wrapped line of a dialog or a notice.
toolui::NodeIndex dialog_line(toolui::Ui& ui, std::string_view key, const toolui::Text& text,
                              toolui::ColorRole ink = toolui::ColorRole::Text, bool bold = false);
// Opens a row whose children stand side by side (`wrap`: on as many lines as they need); close it with ui.close().
void open_row(toolui::Ui& ui, std::string_view key, bool wrap = false);

}  // namespace fa::editor
