// Small pieces the files of the Model panel (modeler_panel*.cpp) share.
#pragma once

#include <cstdio>
#include <string>
#include <string_view>
#include <utility>

#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"

namespace fa::editor::model_ui {

inline toolui::Layout bar() {
    toolui::Layout l;
    l.direction = toolui::Direction::Row;
    l.gap = toolui::Space::X6;
    l.paddingX = toolui::Space::X8;
    l.paddingY = toolui::Space::X2;
    l.align = toolui::Align::Center;
    l.wrap = true;
    l.shrink = 0.0f;
    return l;
}

// A row of controls inside a column: it wraps and keeps its height.
inline toolui::Layout line() {
    toolui::Layout l = bar();
    l.paddingX.reset();
    l.paddingY.reset();
    return l;
}

inline toolui::Layout column(float width, float grow = 0.0f) {
    toolui::Layout l;
    l.width = width;
    l.grow = grow;
    l.shrink = 0.0f;
    l.minHeight = 0.0f;
    l.paddingX = toolui::Space::X8;
    l.paddingY = toolui::Space::X4;
    l.gap = toolui::Space::X4;
    return l;
}

inline toolui::Layout wide(float width) {
    toolui::Layout l;
    l.width = width;
    l.shrink = 0.0f;
    return l;
}

inline toolui::ButtonProps button_of(toolui::Text name, bool enabled = true, toolui::Text tooltip = {}) {
    toolui::ButtonProps p;
    p.name = std::move(name);
    p.enabled = enabled;
    p.tooltip = std::move(tooltip);
    return p;
}

inline void note(toolui::Ui& ui, std::string_view key, const toolui::Text& text) {
    toolui::LabelProps p;
    p.text = text;
    p.dim = true;
    p.wrap = true;
    p.layout.minWidth = 0.0f;
    toolui::label(ui, key, p);
}

// A section of the side column; `body` declares what it holds, only while it is open. `open` (may be null) is where the
// state is kept. Returns the id of its header.
template <class Body>
std::string section(toolui::Ui& ui, std::string_view key, toolui::SectionProps props, bool* open, Body&& body) {
    const std::string header = ui.child_id(key) + "/header";
    if (open) props.open = *open;
    const toolui::SectionResult r = toolui::section_begin(ui, key, props);
    if (r.changed) {
        if (open) *open = r.open;
        ui.invalidate();
    }
    if (r.open) std::forward<Body>(body)();
    toolui::section_end(ui, r);
    return header;
}

// A line of text in the colour of a role: an error, a success.
inline toolui::NodeIndex toned(toolui::Ui& ui, std::string_view key, const toolui::Text& text,
                               toolui::ColorRole ink) {
    toolui::NodeDesc d;
    d.kind = "text";
    d.role = toolui::Role::Text;
    d.name = text;
    d.text = text;
    d.look.wrap = true;
    d.layout.minWidth = 0.0f;
    d.decor.ink = ink;
    return ui.leaf(key, d);
}

inline std::string number_text(double v, int decimals) {
    char buf[64];
    std::snprintf(buf, sizeof buf, "%.*f", decimals, v);
    return buf;
}

}  // namespace fa::editor::model_ui
