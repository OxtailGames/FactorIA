#pragma once

// What the Terrain, Foliage and Tilemap sections of the Inspector are built with: rows that fold in a narrow panel,
// a button that shows whether it is on, a number and a picture of a loaded file.

#include <algorithm>
#include <cstdint>
#include <functional>
#include <optional>
#include <string_view>
#include <utility>

#include "fa/toolui/canvas.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "panel_parts.h"

namespace fa::editor {

// A picture of the loaded files, or a part of one.
struct ToolThumbnail {
    std::uint32_t view = 0;
    Vec2 uv0{0.0f, 0.0f}, uv1{1.0f, 1.0f};
};

// Where the agent names of a section go ("ter:radius", ...); null: nothing asks for them in this build.
using ToolNamed = std::function<void(std::string_view name, std::string_view node)>;

// The name of the node `key` of the one that is open.
inline void tool_mark(toolui::Ui& ui, const ToolNamed& named, std::string_view name, std::string_view key) {
    if (named) named(name, ui.child_id(key));
}

// A button that shows whether it is on. True: it was pressed (what that means is the caller's).
inline bool tool_toggle(toolui::Ui& ui, std::string_view key, const toolui::Text& name, bool on,
                        const toolui::Text& tooltip, bool enabled = true) {
    toolui::ButtonProps props;
    props.name = name;
    props.style = toolui::ButtonStyle::Toggle;
    props.on = on;
    props.tooltip = tooltip;
    props.enabled = enabled;
    return toolui::button(ui, key, props).clicked;
}

inline bool tool_button(toolui::Ui& ui, std::string_view key, const toolui::Text& name, const toolui::Text& tooltip,
                        bool enabled = true) {
    toolui::ButtonProps props;
    props.name = name;
    props.tooltip = tooltip;
    props.enabled = enabled;
    return toolui::button(ui, key, props).clicked;
}

inline bool tool_check(toolui::Ui& ui, std::string_view key, const toolui::Text& name, bool& value,
                       const toolui::Text& tooltip, bool enabled = true) {
    toolui::CheckboxProps props;
    props.name = name;
    props.value = value ? toolui::CheckState::On : toolui::CheckState::Off;
    props.tooltip = tooltip;
    props.enabled = enabled;
    const toolui::CheckResult r = toolui::checkbox(ui, key, props);
    if (r.changed) value = r.checked;
    return r.changed;
}

// A row "name  control": the control goes to a second line where both do not fit. Ends with ui.close().
inline void tool_row(toolui::Ui& ui, std::string_view key, const toolui::Text& label) {
    ui.row(key, panel_wrapping_row());
    panel_label(ui, label, "label", 84.0f);
}

inline toolui::Layout tool_field_layout() {
    toolui::Layout layout;
    layout.grow = 1.0f;
    layout.minWidth = 96.0f;
    return layout;
}

// A number dragged (the finer the smaller it is) or typed, kept between `lo` and `hi`. True: it changed.
inline bool tool_number(toolui::Ui& ui, std::string_view key, const toolui::Text& name, float& value, float lo,
                        float hi, int decimals, const toolui::Text& tooltip, bool enabled = true) {
    toolui::NumberFieldProps props;
    props.name = name;
    props.value = static_cast<double>(value);
    props.decimals = decimals;
    props.tooltip = tooltip;
    props.enabled = enabled;
    props.layout = tool_field_layout();
    const toolui::NumberFieldResult r = toolui::number_field(ui, key, props);
    if (!r.changed) return false;
    value = std::clamp(static_cast<float>(r.value), lo, hi);
    return true;
}

inline bool tool_slider(toolui::Ui& ui, std::string_view key, const toolui::Text& name, float& value, float lo,
                        float hi, double step, int decimals, const toolui::Text& tooltip, bool enabled = true) {
    toolui::SliderProps props;
    props.name = name;
    props.value = static_cast<double>(value);
    props.min = static_cast<double>(lo);
    props.max = static_cast<double>(hi);
    props.step = step;
    props.decimals = decimals;
    props.tooltip = tooltip;
    props.enabled = enabled;
    props.layout = tool_field_layout();
    const toolui::NumberFieldResult r = toolui::slider(ui, key, props);
    if (!r.changed) return false;
    value = std::clamp(static_cast<float>(r.value), lo, hi);
    return true;
}

// A square of `side` logical units with the picture in it; a plain square while there is none.
inline void tool_swatch(toolui::Ui& ui, std::string_view key, const std::optional<ToolThumbnail>& thumbnail,
                        float side) {
    toolui::NodeDesc node;
    node.kind = "canvas";
    node.role = toolui::Role::None;
    node.layout.width = node.layout.height = side;
    node.layout.shrink = 0.0f;
    node.decor.measured = true;  // its picture is made for the size it had: a first build asks for the next
    const Rect last = ui.last_rect(ui.child_id(key));
    auto picture = std::make_shared<toolui::Canvas>();
    picture->width = last.w;
    picture->height = last.h;
    if (thumbnail && thumbnail->view != 0) {
        toolui::CanvasImage image;
        image.rect = {0.0f, 0.0f, last.w, last.h};
        image.view = thumbnail->view;
        image.uv0 = thumbnail->uv0;
        image.uv1 = thumbnail->uv1;
        picture->images.push_back(image);
    } else {
        toolui::CanvasOp box;
        box.color = ui.theme().color(toolui::ColorRole::Sunken);
        box.p[0] = {0.0f, 0.0f};
        box.p[1] = {last.w, last.h};
        picture->ops.push_back(box);
    }
    node.canvas = std::move(picture);
    ui.leaf(key, node);
}

// A colour packed as the draw lists take it (0xAABBGGRR).
inline Color tool_color(std::uint32_t abgr) {
    return Color::rgba8(static_cast<std::uint8_t>(abgr), static_cast<std::uint8_t>(abgr >> 8),
                        static_cast<std::uint8_t>(abgr >> 16), static_cast<std::uint8_t>(abgr >> 24));
}

}  // namespace fa::editor
