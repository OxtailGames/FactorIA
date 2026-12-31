// The kinds of every family (fa/toolui/widgets/common.h).
#include "fa/toolui/widgets/common.h"

#include "fa/core/strings.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace widget {

namespace {

const Json* member(const Props& props, std::string_view key) {
    const auto it = props.find(std::string(key));
    return it == props.end() ? nullptr : &*it;
}

}  // namespace

std::string text_prop(const Props& props, std::string_view key) {
    const Json* value = member(props, key);
    return value && value->is_string() ? value->get<std::string>() : std::string();
}

Text text_value(const Props& props, std::string_view key) {
    const Json* value = member(props, key);
    if (!value) return {};
    if (value->is_string()) return literal_text(value->get<std::string>());
    return Text::localized(*value);
}

bool bool_prop(const Props& props, std::string_view key, bool fallback) {
    const Json* value = member(props, key);
    return value && value->is_boolean() ? value->get<bool>() : fallback;
}

double number_prop(const Props& props, std::string_view key, double fallback) {
    const Json* value = member(props, key);
    return value && value->is_number() ? value->get<double>() : fallback;
}

int choice_prop(const Props& props, std::string_view key, std::string_view choices, int fallback) {
    const std::string written = text_prop(props, key);
    int index = 0;
    for (const std::string& choice : split(choices, '|')) {
        if (choice == written) return index;
        ++index;
    }
    return fallback;
}

KindSpec widget_kind(std::string name, Role role, bool container, std::vector<PropSpec> props, std::string doc,
                     void (*declare)(DataNode&)) {
    KindSpec out;
    out.name = std::move(name);
    out.role = role;
    out.container = container;
    out.props = std::move(props);
    out.doc = std::move(doc);
    out.declare = declare;
    return out;
}

}  // namespace widget

const KindTable& KindTable::standard() {
    static const KindTable kStandard = [] {
        KindTable out = core();
        register_basic_kinds(out);
        register_fields_kinds(out);
        register_layout_kinds(out);
        register_lists_kinds(out);
        register_menus_kinds(out);
        register_tabs_kinds(out);
        register_feedback_kinds(out);
        register_text_kinds(out);
        register_pickers_kinds(out);
        register_plot_kinds(out);
        return out;
    }();
    return kStandard;
}

}  // namespace fa::toolui
