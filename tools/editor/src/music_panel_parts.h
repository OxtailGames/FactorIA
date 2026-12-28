// What the files of the Music panel share.
#pragma once

#include <string_view>

#include "fa/toolui/tree.h"

namespace fa::editor::parts {

// The piano roll, logical units: the column of key names, the ruler, a row and the velocity lane.
inline constexpr float kGutter = 44.0f;
inline constexpr float kRuler = 16.0f;
inline constexpr float kRow = 12.0f;
inline constexpr float kVelocityLane = 52.0f;
inline constexpr int kPitches = 128;

// A row that goes to another line when the panel is narrow.
inline toolui::Layout wrapping_row() {
    toolui::Layout layout;
    layout.direction = toolui::Direction::Row;
    layout.wrap = true;
    layout.align = toolui::Align::Center;
    layout.gap = toolui::Space::X6;
    layout.shrink = 0.0f;
    return layout;
}

inline void note(toolui::Ui& ui, std::string_view key, const toolui::Text& text, bool bad = false, bool wrap = false) {
    toolui::NodeDesc desc;
    desc.kind = "label";
    desc.role = toolui::Role::Text;
    desc.text = text;
    desc.look.tabular = true;
    desc.look.wrap = wrap;
    desc.decor.ink = bad ? toolui::ColorRole::Danger : toolui::ColorRole::TextDim;
    desc.layout.shrink = wrap ? 0.0f : 1.0f;
    ui.leaf(key, desc);
}

}  // namespace fa::editor::parts
