// What the families of widgets share inside: the common props and the values a tree from data keeps.
#pragma once

#include <string>
#include <string_view>
#include <utility>

#include "fa/toolui/widgets/common.h"

namespace fa::toolui::widget {

// Moves the scroll node `id` with the arrow, page, Home and End keys it was given.
void scroll_keys(Ui& ui, const std::string& id, const Response& response);

// The members of a widget's props that every widget has, put on its outer node. `outer` keeps its own direction, gap,
// padding and alignment.
// Whether a widget has something to say when it is pointed at (Ui::tooltip_of).
template <class Props>
bool says_something(const Props& props) {
    return !props.tooltip.empty() || (!props.enabled && !props.reason.empty());
}

template <class Props>
void apply_common(NodeDesc& outer, const Props& props) {
    outer.enabled = props.enabled;
    outer.reason = props.reason;
    outer.tooltip = props.tooltip;
    outer.shown = props.shown;
    const Layout& from = props.layout;
    Layout& to = outer.layout;
    if (from.width != kAuto) to.width = from.width;
    if (from.height != kAuto) to.height = from.height;
    if (from.minWidth != kAuto) to.minWidth = from.minWidth;
    if (from.minHeight != kAuto) to.minHeight = from.minHeight;
    if (from.maxWidth != kAuto) to.maxWidth = from.maxWidth;
    if (from.maxHeight != kAuto) to.maxHeight = from.maxHeight;
    if (from.grow != 0.0f) to.grow = from.grow;
    if (from.shrink != 1.0f) to.shrink = from.shrink;
    if (from.alignSelf != Align::Auto) to.alignSelf = from.alignSelf;
}

// The same, from what a tree from data asked for.
template <class Props>
void common_from_data(Props& props, const DataNode& node) {
    props.enabled = node.common.enabled;
    props.reason = node.common.reason;
    props.tooltip = node.common.tooltip;
    props.shown = node.common.shown;
    props.layout = node.common.layout;
}

// Fills `result` with what the response of the widget's node says.
inline void note_response(WidgetResult& result, const Response& response) {
    result.clicked = response.clicked();
    result.hovered = response.hovered;
    result.focused = response.focused;
}

// A widget of a tree from data has nobody to keep its value: it keeps the one the user gave it, until the data says
// another one.
template <class T>
T& data_value(Ui& ui, std::string_view id, const T& fromData) {
    struct Held {
        bool known = false;
        T data{};
        T now{};
    };
    Held& held = ui.state<Held>(id);
    if (!held.known || !(held.data == fromData)) {
        held.known = true;
        held.data = fromData;
        held.now = fromData;
    }
    return held.now;
}

std::string text_prop(const Props& props, std::string_view key);
Text text_value(const Props& props, std::string_view key);
bool bool_prop(const Props& props, std::string_view key, bool fallback);
double number_prop(const Props& props, std::string_view key, double fallback);
// The position of the prop's value in "a|b|c", `fallback` when it is not given.
int choice_prop(const Props& props, std::string_view key, std::string_view choices, int fallback);

// A text field of `id` declared again starts over: nothing of the last time stays (text, selection, undo steps).
void forget_text_field(Ui& ui, std::string_view id);

// The kinds of numbers.cpp, which register_fields_kinds() adds.
void add_number_kinds(KindTable& table);

KindSpec widget_kind(std::string name, Role role, bool container, std::vector<PropSpec> props, std::string doc,
                     void (*declare)(DataNode&));

}  // namespace fa::toolui::widget
