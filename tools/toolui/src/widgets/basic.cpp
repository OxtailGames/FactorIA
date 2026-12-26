// Labels, buttons and toggles (fa/toolui/widgets/basic.h).
#include "fa/toolui/widgets/basic.h"

#include <algorithm>

#include "fa/platform/clipboard.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace {

// The part of a selectable label that is selected, in bytes of its text.
struct LabelSelection {
    std::uint32_t anchor = 0, caret = 0;
};

// The byte of a label's text under `point` (logical units from its top left), as it was placed in the last build.
std::size_t byte_under(const Ui& ui, const std::string& id, Vec2 point) {
    const PlacedText placed = ui.last_text(id);
    if (!placed.layout) return 0;
    const Rect rect = ui.last_rect(id);
    return placed.layout
        ->byte_at(rect.x + point.x * ui.scale() - placed.origin.x, rect.y + point.y * ui.scale() - placed.origin.y)
        .byte;
}

void select_in_label(Ui& ui, const std::string& id, const std::string& text, const Response& response,
                     LabelSelection& selection) {
    const std::uint32_t length = std::uint32_t(text.size());
    if (response.dragStarted || response.dragging || response.dragEnded) {
        const Vec2 from{response.pointer.x - response.dragTotal.x, response.pointer.y - response.dragTotal.y};
        selection.anchor = std::uint32_t(byte_under(ui, id, from));
        selection.caret = std::uint32_t(byte_under(ui, id, response.pointer));
    } else if (response.doubleClicked) {
        selection.anchor = 0;
        selection.caret = length;
    } else if (response.clicked() || response.focusLost) {
        selection = {};
    }
    const bool mac = ui.input_settings().mac;
    const std::uint8_t primary = mac ? mods::kSuper : mods::kCtrl;
    for (const FieldInput& input : response.input) {
        if (input.kind != FieldInput::Kind::Key || input.modifiers != primary) continue;
        if (input.key == UiKey::A) {
            selection.anchor = 0;
            selection.caret = length;
        } else if (input.key == UiKey::C) {
            const std::size_t a = std::min<std::size_t>(std::min(selection.anchor, selection.caret), text.size());
            const std::size_t b = std::min<std::size_t>(std::max(selection.anchor, selection.caret), text.size());
            ui.clipboard().set(a == b ? text : text.substr(a, b - a));
        }
    }
    selection.anchor = std::min(selection.anchor, length);
    selection.caret = std::min(selection.caret, length);
}

// What makes a row of a control and its name.
NodeDesc control_row(std::string_view kind, Role role, const Text& name, Json value) {
    NodeDesc desc;
    desc.kind = kind;
    desc.role = role;
    desc.name = name;
    desc.value = std::move(value);
    desc.input.click = desc.input.focus = desc.input.hover = desc.input.set = true;
    desc.layout.direction = Direction::Row;
    desc.layout.minHeight = 0.0f;
    desc.layout.align = Align::Center;
    desc.layout.gap = Space::X8;
    return desc;
}

void icon_leaf(Ui& ui, Icon icon, ColorRole ink) {
    NodeDesc desc;
    desc.kind = "icon";
    desc.layout.width = desc.layout.height = ui.theme().iconSize;
    desc.layout.shrink = 0.0f;
    desc.decor.icon = icon;
    desc.decor.ink = ink;
    ui.leaf("icon", desc);
}

void text_leaf(Ui& ui, const Text& text, ColorRole ink = ColorRole::Text) {
    NodeDesc desc;
    desc.kind = "text";
    desc.role = Role::Text;
    desc.text = text;
    desc.decor.ink = ink;
    ui.leaf("text", desc);
}

// The square, circle or track that shows the value of the control it is in.
void mark_leaf(Ui& ui, Skin skin, float width) {
    NodeDesc desc;
    desc.kind = "box";
    desc.layout.width = width;
    desc.layout.height = ui.theme().size(Size::Box);
    desc.layout.shrink = 0.0f;
    desc.decor.skin = skin;
    desc.decor.ring = true;
    ui.leaf("box", desc);
}

// Without its name a control is not pressed by a click beside its mark, where a column would stretch it.
void only_as_wide_as_its_mark(const Ui& ui, NodeDesc& desc) {
    if (desc.layout.alignSelf == Align::Auto && ui.direction() == Direction::Column)
        desc.layout.alignSelf = Align::Start;
}

std::string escaped(std::string_view key) {
    std::string out;
    for (const char c : key) {
        if (c == '/')
            out += "%2F";
        else if (c == '%')
            out += "%25";
        else
            out += c;
    }
    return out;
}

// The option the arrows of an option go to, -1 when the key is not one of them.
int neighbour(const std::vector<Choice>& choices, int from, UiKey key) {
    const int count = int(choices.size());
    int step = 0, at = from;
    if (key == UiKey::Right || key == UiKey::Down) {
        step = 1;
    } else if (key == UiKey::Left || key == UiKey::Up) {
        step = -1;
    } else if (key == UiKey::Home) {
        step = 1;
        at = -1;
    } else if (key == UiKey::End) {
        step = -1;
        at = count;
    } else {
        return -1;
    }
    for (int tried = 0; tried < count; ++tried) {
        at = (at + step + count) % count;
        if (choices[std::size_t(at)].enabled) return at;
    }
    return -1;
}

ChoiceResult choice_group(Ui& ui, std::string_view key, const ChoiceProps& props, bool segments) {
    ChoiceResult out;
    const std::string id = ui.child_id(key);
    const int count = int(props.choices.size());
    std::vector<std::string> ids;
    ids.reserve(props.choices.size());
    for (const Choice& choice : props.choices) ids.push_back(id + "/" + escaped(choice.key));

    int selected = -1;
    for (int i = 0; i < count; ++i)
        if (props.choices[std::size_t(i)].key == props.value) selected = i;
    int chosen = selected;
    for (int i = 0; i < count; ++i) {
        const Response response = ui.response(ids[std::size_t(i)]);
        out.hovered = out.hovered || response.hovered;
        out.focused = out.focused || response.focused;
        if (response.clicked()) {
            out.clicked = true;
            chosen = i;
        }
        for (const FieldInput& input : response.input) {
            if (input.kind != FieldInput::Kind::Key || input.modifiers != 0) continue;
            const int to = neighbour(props.choices, i, input.key);
            if (to < 0) continue;
            chosen = to;
            ui.set_focus(ids[std::size_t(to)]);
        }
    }
    if (const Response response = ui.response(id); response.setValue && response.setValue->is_string()) {
        const std::string& wanted = response.setValue->get_ref<const std::string&>();
        for (int i = 0; i < count; ++i)
            if (props.choices[std::size_t(i)].key == wanted && props.choices[std::size_t(i)].enabled) chosen = i;
    }

    const auto key_of = [&](int i) { return i < 0 ? Json() : Json(props.choices[std::size_t(i)].key); };
    out.value = chosen < 0 ? props.value : props.choices[std::size_t(chosen)].key;
    if (chosen != selected) {
        out.changed = out.committed = true;
        ui.edit_set(id, key_of(selected), key_of(chosen));
    }

    NodeDesc group;
    group.kind = segments ? "segmented" : "radioGroup";
    group.role = Role::Group;
    group.name = props.name;
    group.value = key_of(chosen);
    group.input.set = true;
    group.input.group = segments ? FocusGroup::Horizontal : FocusGroup::Vertical;
    group.input.groupAtSelected = true;
    group.layout.direction = segments ? Direction::Row : Direction::Column;
    group.layout.gap = Space::X2;
    if (segments) {
        group.layout.paddingX = group.layout.paddingY = Space::X2;
        group.layout.height = ui.theme().size(Size::Control);
        group.layout.alignSelf = Align::Start;
        group.decor.skin = Skin::Segments;
    }
    widget::apply_common(group, props);
    out.node = ui.open(key, group);
    for (int i = 0; i < count && !ui.full(); ++i) {
        const Choice& choice = props.choices[std::size_t(i)];
        NodeDesc item = control_row(segments ? "segment" : "radio", Role::Radio, choice.name, i == chosen);
        item.input.set = false;
        item.input.arrows = true;
        item.selected = i == chosen;
        item.enabled = choice.enabled;
        item.reason = choice.reason.empty() && !props.enabled ? props.reason : choice.reason;
        item.tooltip = choice.tooltip.empty() ? props.tooltip : choice.tooltip;
        if (segments) {
            item.layout.gap = Space::X4;
            item.layout.paddingX = Space::X8;
            item.layout.justify = Justify::Center;
            item.layout.grow = 1.0f;
            item.decor.skin = Skin::Segment;
            item.decor.ring = true;
        } else {
            item.layout.height = ui.theme().size(Size::Control);
        }
        ui.open(choice.key, item);
        if (!segments) mark_leaf(ui, Skin::Radio, ui.theme().size(Size::Box));
        if (choice.icon) icon_leaf(ui, *choice.icon, ColorRole::Text);
        text_leaf(ui, choice.name);
        ui.close();
    }
    ui.close();
    return out;
}

}  // namespace

WidgetResult label(Ui& ui, std::string_view key, const LabelProps& props) {
    WidgetResult out;
    const std::string id = ui.child_id(key);
    const Response response = ui.response(id);
    widget::note_response(out, response);

    NodeDesc desc;
    desc.kind = "label";
    desc.role = props.link ? Role::Link : Role::Text;
    desc.text = props.text;
    desc.look.font = props.font;
    desc.look.bold = props.bold;
    desc.look.wrap = props.wrap;
    desc.decor.ink = props.dim ? ColorRole::TextDim : ColorRole::Text;
    desc.decor.tip = true;
    if (props.link) {
        desc.decor.skin = Skin::Link;
        desc.decor.ring = true;
        desc.input.click = desc.input.focus = desc.input.hover = true;
    }
    widget::apply_common(desc, props);
    // A column stretches its children: a link stays as wide as its text, so a click beside it does nothing.
    if (props.link && desc.layout.alignSelf == Align::Auto && ui.direction() == Direction::Column)
        desc.layout.alignSelf = Align::Start;
    if (widget::says_something(props)) desc.input.hover = true;
    if (props.selectable) {
        const std::string text = ui.strings().resolve(props.text);
        LabelSelection& selection = ui.state<LabelSelection>(id);
        select_in_label(ui, id, text, response, selection);
        desc.input.click = desc.input.focus = desc.input.drag = desc.input.hover = true;
        desc.decor.ring = true;
        desc.decor.located = true;
        desc.decor.selectFrom = std::int32_t(std::min(selection.anchor, selection.caret));
        desc.decor.selectTo = std::int32_t(std::max(selection.anchor, selection.caret));
    }
    out.node = ui.leaf(key, desc);
    return out;
}

WidgetResult heading(Ui& ui, std::string_view key, const HeadingProps& props) {
    WidgetResult out;
    widget::note_response(out, ui.response(ui.child_id(key)));
    NodeDesc desc;
    desc.kind = "heading";
    desc.role = Role::Text;
    desc.text = props.text;
    desc.look.font = FontStep::Title;
    desc.look.bold = true;
    desc.decor.tip = true;
    desc.input.hover = widget::says_something(props);
    widget::apply_common(desc, props);
    out.node = ui.leaf(key, desc);
    return out;
}

WidgetResult separator(Ui& ui, std::string_view key, const SeparatorProps& props) {
    WidgetResult out;
    NodeDesc desc;
    desc.kind = "separator";
    desc.role = Role::Separator;
    desc.decor.skin = Skin::Separator;
    const float line = ui.theme().lineWidth / std::max(ui.scale(), 0.01f);
    (props.vertical ? desc.layout.width : desc.layout.height) = line;
    desc.layout.shrink = 0.0f;
    desc.layout.alignSelf = Align::Stretch;
    desc.input.hover = widget::says_something(props);
    widget::apply_common(desc, props);
    out.node = ui.leaf(key, desc);
    return out;
}

ToggleResult button(Ui& ui, std::string_view key, const ButtonProps& props) {
    ToggleResult out;
    const std::string id = ui.child_id(key);
    const Response response = ui.response(id);
    widget::note_response(out, response);
    const bool toggle = props.style == ButtonStyle::Toggle;
    bool on = toggle && props.on;
    if (toggle) {
        if (response.clicks % 2 != 0) on = !on;
        if (response.setValue && response.setValue->is_boolean()) on = response.setValue->get<bool>();
        if (on != props.on) {
            out.changed = out.committed = true;
            ui.edit_set(id, props.on, on);
        }
    }
    out.on = on;

    const float height = ui.theme().size(Size::Control);
    const bool iconOnly = props.compactable && props.icon && !ui.button_names();
    NodeDesc desc = control_row("button", toggle ? Role::Toggle : Role::Button, props.name, toggle ? Json(on) : Json());
    desc.input.set = toggle;
    desc.input.shortcut = props.shortcut;
    desc.selected = on;
    desc.layout.height = height;
    desc.layout.gap = Space::X6;
    desc.layout.justify = Justify::Center;
    if (iconOnly)
        desc.layout.width = height;
    else
        desc.layout.paddingX = Space::X8;
    desc.decor.skin = props.style == ButtonStyle::Primary  ? Skin::Primary
                      : props.style == ButtonStyle::Danger ? Skin::Danger
                      : toggle                             ? Skin::Toggle
                                                           : Skin::Button;
    desc.decor.ring = true;
    widget::apply_common(desc, props);
    if (iconOnly && props.tooltip.empty()) desc.tooltip = props.name;
    out.node = ui.open(key, desc);
    if (props.icon) icon_leaf(ui, *props.icon, ColorRole::Text);
    if (!iconOnly) text_leaf(ui, props.name);
    ui.close();
    return out;
}

CheckResult checkbox(Ui& ui, std::string_view key, const CheckboxProps& props) {
    CheckResult out;
    const std::string id = ui.child_id(key);
    const Response response = ui.response(id);
    widget::note_response(out, response);
    CheckState state = props.value;
    // A press turns a mixed box on; after that it goes between on and off.
    for (int i = 0; i < response.clicks % 4; ++i) state = state == CheckState::On ? CheckState::Off : CheckState::On;
    if (response.setValue && response.setValue->is_boolean())
        state = response.setValue->get<bool>() ? CheckState::On : CheckState::Off;
    const auto value = [](CheckState s) { return s == CheckState::Mixed ? Json("mixed") : Json(s == CheckState::On); };
    if (state != props.value) {
        out.changed = out.committed = true;
        ui.edit_set(id, value(props.value), value(state));
    }
    out.checked = state != CheckState::Off;

    NodeDesc desc = control_row("checkbox", Role::Checkbox, props.name, value(state));
    desc.layout.height = ui.theme().size(Size::Control);
    desc.selected = state == CheckState::On;
    widget::apply_common(desc, props);
    if (props.hideName) only_as_wide_as_its_mark(ui, desc);
    out.node = ui.open(key, desc);
    mark_leaf(ui, Skin::Check, ui.theme().size(Size::Box));
    if (!props.hideName) text_leaf(ui, props.name);
    ui.close();
    return out;
}

ToggleResult toggle_switch(Ui& ui, std::string_view key, const SwitchProps& props) {
    ToggleResult out;
    const std::string id = ui.child_id(key);
    const Response response = ui.response(id);
    widget::note_response(out, response);
    bool on = props.value;
    if (response.clicks % 2 != 0) on = !on;
    if (response.setValue && response.setValue->is_boolean()) on = response.setValue->get<bool>();
    if (on != props.value) {
        out.changed = out.committed = true;
        ui.edit_set(id, props.value, on);
    }
    out.on = on;

    NodeDesc desc = control_row("switch", Role::Toggle, props.name, on);
    desc.layout.height = ui.theme().size(Size::Control);
    desc.selected = on;
    widget::apply_common(desc, props);
    if (props.hideName) only_as_wide_as_its_mark(ui, desc);
    out.node = ui.open(key, desc);
    mark_leaf(ui, Skin::Switch, ui.theme().size(Size::Switch));
    if (!props.hideName) text_leaf(ui, props.name);
    ui.close();
    return out;
}

ChoiceResult radio_group(Ui& ui, std::string_view key, const ChoiceProps& props) {
    return choice_group(ui, key, props, false);
}

ChoiceResult segmented(Ui& ui, std::string_view key, const ChoiceProps& props) {
    return choice_group(ui, key, props, true);
}

// ---- From data ------------------------------------------------------------------------------------------------------

namespace {

std::vector<Choice> choices_from(const Props& props) {
    std::vector<Choice> out;
    const auto list = props.find("choices");
    if (list == props.end()) return out;
    for (const Json& item : *list) {
        Choice choice;
        if (item.is_string()) {
            choice.key = item.get<std::string>();
            choice.name = literal_text(choice.key);
        } else {
            choice.key = widget::text_prop(item, "id");
            choice.name = item.contains("name") ? widget::text_value(item, "name") : literal_text(choice.key);
            choice.enabled = widget::bool_prop(item, "enabled", true);
            choice.reason = widget::text_value(item, "reason");
            choice.tooltip = widget::text_value(item, "tooltip");
            choice.icon = icon_from_name(widget::text_prop(item, "icon"));
        }
        out.push_back(std::move(choice));
    }
    return out;
}

void declare_label(DataNode& node) {
    LabelProps props;
    props.text = widget::text_value(node.props, "text");
    props.selectable = widget::bool_prop(node.props, "selectable", false);
    props.link = widget::bool_prop(node.props, "link", false);
    props.wrap = widget::bool_prop(node.props, "wrap", false);
    props.dim = widget::bool_prop(node.props, "dim", false);
    props.bold = widget::bool_prop(node.props, "bold", false);
    props.font =
        FontStep(widget::choice_prop(node.props, "font", "small|body|strong|title|display", int(FontStep::Body)));
    widget::common_from_data(props, node);
    label(node.ui, node.key, props);
}

void declare_heading(DataNode& node) {
    HeadingProps props;
    props.text = widget::text_value(node.props, "text");
    widget::common_from_data(props, node);
    heading(node.ui, node.key, props);
}

void declare_separator(DataNode& node) {
    SeparatorProps props;
    props.vertical = widget::bool_prop(node.props, "vertical", false);
    widget::common_from_data(props, node);
    separator(node.ui, node.key, props);
}

void declare_button(DataNode& node) {
    ButtonProps props;
    props.name = node.name;
    props.icon = icon_from_name(widget::text_prop(node.props, "icon"));
    props.style = ButtonStyle(widget::choice_prop(node.props, "style", "plain|primary|toggle|danger", 0));
    props.compactable = widget::bool_prop(node.props, "compactable", false);
    if (const std::string keys = widget::text_prop(node.props, "shortcut"); !keys.empty())
        props.shortcut = parse_shortcut(keys).value_or(Shortcut{});  // the table has checked it
    widget::common_from_data(props, node);
    bool& on = widget::data_value(node.ui, node.ui.child_id(node.key), widget::bool_prop(node.props, "on", false));
    props.on = on;
    on = button(node.ui, node.key, props).on;
}

void declare_checkbox(DataNode& node) {
    CheckboxProps props;
    props.name = node.name;
    props.hideName = widget::bool_prop(node.props, "hideName", false);
    widget::common_from_data(props, node);
    const auto given = CheckState(widget::choice_prop(node.props, "value", "off|on|mixed", 0));
    CheckState& value = widget::data_value(node.ui, node.ui.child_id(node.key), given);
    props.value = value;
    const CheckResult result = checkbox(node.ui, node.key, props);
    if (result.changed) value = result.checked ? CheckState::On : CheckState::Off;
}

void declare_switch(DataNode& node) {
    SwitchProps props;
    props.name = node.name;
    props.hideName = widget::bool_prop(node.props, "hideName", false);
    widget::common_from_data(props, node);
    bool& value =
        widget::data_value(node.ui, node.ui.child_id(node.key), widget::bool_prop(node.props, "value", false));
    props.value = value;
    value = toggle_switch(node.ui, node.key, props).on;
}

void declare_choice(DataNode& node, bool segments) {
    ChoiceProps props;
    props.name = node.name;
    props.choices = choices_from(node.props);
    widget::common_from_data(props, node);
    std::string& value =
        widget::data_value(node.ui, node.ui.child_id(node.key), widget::text_prop(node.props, "value"));
    props.value = value;
    value = choice_group(node.ui, node.key, props, segments).value;
}

void declare_radio_group(DataNode& node) { declare_choice(node, false); }
void declare_segmented(DataNode& node) { declare_choice(node, true); }

}  // namespace

void register_basic_kinds(KindTable& table) {
    const PropSpec choices{"choices",
                           PropType::Choices,
                           0,
                           0,
                           "",
                           "",
                           "The options: an id each, or {\"id\", \"name\", \"icon\", \"tooltip\", \"enabled\", "
                           "\"reason\"}."};
    const PropSpec hideName{"hideName", PropType::Bool, 0, 0, "", "false", "Its name is not drawn."};
    const PropSpec chosen{"value", PropType::String, 0, 0, "", "", "The id of the chosen option."};
    table.add(widget::widget_kind(
        "label", Role::Text, false,
        {{"text", PropType::Text, 0, 0, "", "", "What it says."},
         {"selectable", PropType::Bool, 0, 0, "", "false", "A part of it can be selected and copied."},
         {"link", PropType::Bool, 0, 0, "", "false", "Underlined, and it can be pressed."},
         {"wrap", PropType::Bool, 0, 0, "", "false", "Several lines; else one, cut with an ellipsis."},
         {"dim", PropType::Bool, 0, 0, "", "false", "Secondary text."},
         {"font", PropType::Enum, 0, 0, "small|body|strong|title|display", "\"body\"",
          "A step of the theme's font sizes."},
         {"bold", PropType::Bool, 0, 0, "", "false", "Bold."}},
        "A text; a long one is whole in its tooltip.", declare_label));
    table.add(widget::widget_kind("heading", Role::Text, false,
                                  {{"text", PropType::Text, 0, 0, "", "", "What it says."}}, "The title of a part.",
                                  declare_heading));
    table.add(widget::widget_kind("separator", Role::Separator, false,
                                  {{"vertical", PropType::Bool, 0, 0, "", "false", "Between the items of a row."}},
                                  "A thin line.", declare_separator));
    table.add(widget::widget_kind(
        "button", Role::Button, false,
        {{"icon", PropType::Icon, 0, 0, "", "", "The name of an icon before its name."},
         {"style", PropType::Enum, 0, 0, "plain|primary|toggle|danger", "\"plain\"",
          "primary is for Play alone; toggle stays on; danger destroys something."},
         {"on", PropType::Bool, 0, 0, "", "false", "Of a toggle."},
         {"compactable", PropType::Bool, 0, 0, "", "false", "Only its icon when the user hides the names of buttons."},
         {"shortcut", PropType::Shortcut, 0, 0, "", "", "Keys that press it, such as Mod+S."}},
        "A button, called by its \"name\".", declare_button));
    table.add(widget::widget_kind(
        "checkbox", Role::Checkbox, false,
        {{"value", PropType::Enum, 0, 0, "off|on|mixed", "\"off\"", "mixed: some of what it stands for are on."},
         hideName},
        "A box that is on or off, called by its \"name\".", declare_checkbox));
    table.add(widget::widget_kind("switch", Role::Toggle, false,
                                  {{"value", PropType::Bool, 0, 0, "", "false", "On."}, hideName},
                                  "A switch, called by its \"name\".", declare_switch));
    table.add(widget::widget_kind("radioGroup", Role::Group, false, {choices, chosen},
                                  "One of several, one under the other.", declare_radio_group));
    table.add(widget::widget_kind("segmented", Role::Group, false, {choices, chosen}, "One of several, side by side.",
                                  declare_segmented));
}

}  // namespace fa::toolui
