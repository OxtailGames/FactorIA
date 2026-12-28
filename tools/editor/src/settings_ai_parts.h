// What the AI pages of the Settings window that the editor declares itself are made of (roles, assets, extensions,
// token savers): lines, buttons and fields under their names for agents and scripts.
#pragma once

#include <string>
#include <utility>
#include <vector>

#include "panel_parts.h"
#include "settings_window.h"

namespace fa::editor::aipage {

inline toolui::NodeDesc line() {
    toolui::NodeDesc desc;
    desc.layout = panel_wrapping_row();
    return desc;
}

inline toolui::NodeDesc stack() {
    toolui::NodeDesc desc;
    desc.layout.gap = toolui::Space::X6;
    desc.layout.shrink = 0.0f;
    return desc;
}

inline toolui::Text text(std::string words) { return toolui::literal_text(std::move(words)); }

inline bool press(SettingsForm& form, std::string_view key, std::string mark, const toolui::Text& name,
                  const toolui::Text& tooltip = {}, bool enabled = true, const toolui::Text& reason = {},
                  toolui::ButtonStyle style = toolui::ButtonStyle::Plain) {
    toolui::ButtonProps b;
    b.name = name;
    b.style = style;
    b.tooltip = tooltip;
    b.enabled = enabled;
    b.reason = reason;
    return form.button(key, std::move(mark), b);
}

inline bool check(SettingsForm& form, std::string_view key, const std::string& mark, const toolui::Text& name,
                  bool& value, const toolui::Text& tooltip = {}, bool enabled = true,
                  const toolui::Text& reason = {}) {
    toolui::CheckboxProps box;
    box.name = name;
    box.value = value ? toolui::CheckState::On : toolui::CheckState::Off;
    box.tooltip = tooltip;
    box.enabled = enabled;
    box.reason = reason;
    const toolui::CheckResult checked = toolui::checkbox(form.ui, key, box);
    form.mark(mark, key);
    if (!checked.changed) return false;
    value = checked.checked;
    return true;
}

// A one-line field that follows what is typed. `width` 0: it takes what is left of the line.
inline bool field(SettingsForm& form, std::string_view key, const std::string& mark, const toolui::Text& name,
                  const toolui::Text& placeholder, std::string& value, float width = 0.0f,
                  const toolui::Text& tooltip = {}, const toolui::Text& error = {}, bool enabled = true) {
    toolui::TextFieldProps props;
    props.name = name;
    props.placeholder = placeholder;
    props.value = value;
    props.tooltip = tooltip;
    props.error = error;
    props.enabled = enabled;
    if (width > 0.0f)
        props.layout.width = width;
    else
        props.layout = panel_filling();
    props.maxLength = 8000;  // a command line and a path are longer than a field's own limit
    const toolui::TextFieldResult typed = toolui::text_field(form.ui, key, props);
    form.mark(mark, key);
    if (typed.value == value || !(typed.changed || typed.committed)) return false;
    value = typed.value;
    return true;
}

inline bool drop(SettingsForm& form, std::string_view key, const std::string& mark, const toolui::Text& name,
                 const std::vector<toolui::DropOption>& options, std::string& value, float width,
                 const toolui::Text& tooltip = {}, bool enabled = true, const toolui::Text& reason = {}) {
    toolui::DropDownProps props;
    props.name = name;
    props.options = options;
    props.value = value;
    props.tooltip = tooltip;
    props.enabled = enabled;
    props.reason = reason;
    props.layout.width = width;
    return form.drop(key, mark, props, value);
}

}  // namespace fa::editor::aipage
