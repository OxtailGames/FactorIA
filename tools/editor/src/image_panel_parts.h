// What the files of the Image panel share (image_panel*.cpp).
#pragma once

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/math.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "image_panel.h"

namespace fa::editor::image_parts {

// "#rrggbb", or "#rrggbbaa" when it is not opaque.
inline std::string hex_of(const Color& c) {
    const auto q = [](float v) { return static_cast<int>(std::lround(std::clamp(v, 0.0f, 1.0f) * 255.0f)); };
    char buf[16];
    if (q(c.a) == 255)
        std::snprintf(buf, sizeof buf, "#%02x%02x%02x", q(c.r), q(c.g), q(c.b));
    else
        std::snprintf(buf, sizeof buf, "#%02x%02x%02x%02x", q(c.r), q(c.g), q(c.b), q(c.a));
    return buf;
}

// Why a control that changes the document is off while the game runs.
inline toolui::Text playing_reason() {
    using toolui::operator""_k;
    return "editor.image.playing"_k;
}

inline toolui::ButtonProps button_of(toolui::Text name, toolui::Text tooltip = {}, bool enabled = true,
                                     toolui::Text reason = {}) {
    toolui::ButtonProps p;
    p.name = std::move(name);
    p.tooltip = std::move(tooltip);
    p.enabled = enabled;
    p.reason = std::move(reason);
    return p;
}

inline toolui::Layout row_of(bool wraps = false) {
    toolui::Layout l;
    l.direction = toolui::Direction::Row;
    l.gap = toolui::Space::X4;
    l.paddingX = toolui::Space::X4;
    l.paddingY = toolui::Space::X2;
    l.align = toolui::Align::Center;
    l.wrap = wraps;
    l.shrink = 0.0f;
    return l;
}

inline toolui::Layout sized(float width) {
    toolui::Layout l;
    l.width = width;
    l.minWidth = 0.0f;
    return l;
}

// A button of the panel that an autotest knows as `test`.
inline bool push(toolui::Ui& ui, std::vector<std::pair<std::string, std::string>>& nodes, std::string_view key,
                 std::string test, const toolui::ButtonProps& props) {
    if (!test.empty()) nodes.emplace_back(std::move(test), ui.child_id(key));
    return toolui::button(ui, key, props).clicked;
}

inline bool toggle(toolui::Ui& ui, std::vector<std::pair<std::string, std::string>>& nodes, std::string_view key,
                   std::string test, toolui::Text name, toolui::Text tip, bool on) {
    toolui::ButtonProps p = button_of(std::move(name), std::move(tip));
    p.style = toolui::ButtonStyle::Toggle;
    p.on = on;
    if (!test.empty()) nodes.emplace_back(std::move(test), ui.child_id(key));
    return toolui::button(ui, key, p).clicked;
}

inline toolui::NumberFieldResult number(toolui::Ui& ui, std::string_view key, toolui::Text name, double value,
                                        double min, double max, float width, int decimals, std::string unit = {}) {
    toolui::NumberFieldProps p;
    p.name = std::move(name);
    p.value = value;
    p.min = min;
    p.max = max;
    p.step = decimals == 0 ? 1.0 : 0.0;
    p.decimals = decimals;
    p.unit = std::move(unit);
    p.layout = sized(width);
    return toolui::number_field(ui, key, p);
}

// A labelled slider of a row.
inline double slid(toolui::Ui& ui, std::string_view key, toolui::Text name, double value, double min, double max,
                   double step, float width, bool enabled = true, toolui::Text reason = {}) {
    toolui::LabelProps l;
    l.text = name;
    l.dim = true;
    toolui::label(ui, std::string(key) + "-label", l);
    toolui::SliderProps p;
    p.name = std::move(name);
    p.value = value;
    p.min = min;
    p.max = max;
    p.step = step;
    p.enabled = enabled;
    p.reason = std::move(reason);
    p.layout = sized(width);
    const toolui::NumberFieldResult r = toolui::slider(ui, key, p);
    return r.changed ? r.value : value;
}

inline bool tick(toolui::Ui& ui, std::string_view key, toolui::Text name, toolui::Text tip, bool value) {
    toolui::CheckboxProps p;
    p.name = std::move(name);
    p.value = value ? toolui::CheckState::On : toolui::CheckState::Off;
    p.tooltip = std::move(tip);
    return toolui::checkbox(ui, key, p).checked;
}

inline void note(toolui::Ui& ui, std::string_view key, const toolui::Text& text, bool dim = true) {
    toolui::LabelProps p;
    p.text = text;
    p.dim = dim;
    p.wrap = true;
    toolui::label(ui, key, p);
}

}  // namespace fa::editor::image_parts
