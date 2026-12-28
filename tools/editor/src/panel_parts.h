#pragma once

#include <string_view>

#include "fa/toolui/tree.h"

namespace fa::editor {

// The rows and labels the Voxel and Blockout panels are laid out with.

inline toolui::Layout panel_line() {
    toolui::Layout layout;
    layout.direction = toolui::Direction::Row;
    layout.align = toolui::Align::Center;
    layout.gap = toolui::Space::X6;
    layout.shrink = 0.0f;
    return layout;
}

inline toolui::Layout panel_wrapping_row() {
    toolui::Layout layout = panel_line();
    layout.wrap = true;
    return layout;
}

inline toolui::Layout panel_filling() {
    toolui::Layout layout;
    layout.grow = 1.0f;
    layout.minWidth = layout.minHeight = 0.0f;
    return layout;
}

// A line of text: `bad` in the danger colour, `dim` for what explains, `wrap` for a sentence.
inline void panel_note(toolui::Ui& ui, std::string_view key, const toolui::Text& text, bool bad = false, bool wrap = true,
                       bool dim = true) {
    toolui::NodeDesc desc;
    desc.kind = "label";
    desc.role = toolui::Role::Text;
    desc.text = text;
    desc.look.tabular = true;
    desc.look.wrap = wrap;
    desc.decor.ink = bad   ? toolui::ColorRole::Danger
                     : dim ? toolui::ColorRole::TextDim
                           : toolui::ColorRole::Text;
    desc.layout.shrink = wrap ? 0.0f : 1.0f;
    ui.leaf(key, desc);
}

// The name at the left of a control.
inline void panel_label(toolui::Ui& ui, const toolui::Text& text, std::string_view key = "label", float width = 92.0f) {
    toolui::NodeDesc desc;
    desc.kind = "label";
    desc.role = toolui::Role::Text;
    desc.text = text;
    desc.decor.ink = toolui::ColorRole::TextDim;
    desc.layout.width = width;
    desc.layout.shrink = 0.0f;
    ui.leaf(key, desc);
}

}  // namespace fa::editor
