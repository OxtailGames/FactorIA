// What the files of the Music panel share.
#pragma once

#include <string_view>

#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/basic.h"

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

// A button of an edit: off while the game runs, and then or else it says why.
inline void off_when(toolui::ButtonProps& props, bool edit, bool possible, toolui::Text limit) {
    using toolui::operator""_k;
    props.enabled = edit && possible;
    props.reason = edit ? std::move(limit) : toolui::Text("editor.music.stopFirst"_k);
}

// `width` above 0 holds the line that wide, so that a text that changes moves nothing beside it.
inline void note(toolui::Ui& ui, std::string_view key, const toolui::Text& text, bool bad = false, bool wrap = false,
                 float width = 0.0f) {
    toolui::NodeDesc desc;
    desc.kind = "label";
    desc.role = toolui::Role::Text;
    desc.text = text;
    desc.look.tabular = true;
    desc.look.wrap = wrap;
    desc.decor.ink = bad ? toolui::ColorRole::Danger : toolui::ColorRole::TextDim;
    desc.layout.shrink = wrap ? 0.0f : 1.0f;
    if (width > 0.0f) {
        desc.layout.width = width;
        desc.layout.shrink = 0.0f;
    }
    ui.leaf(key, desc);
}

}  // namespace fa::editor::parts
