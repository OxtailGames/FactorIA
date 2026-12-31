// The form row, the section, the scroll area and the splitter (fa/toolui/widgets/layout.h).
#include "fa/toolui/widgets/layout.h"

#include <algorithm>
#include <cmath>

#include "widgets/widget.h"

namespace fa::toolui {

namespace {

constexpr float kStep = 8.0f;  // what an arrow moves a splitter or a column by, logical units
constexpr float kMinName = 48.0f, kMaxName = 600.0f;
constexpr float kMarkSize = 6.0f;
constexpr float kScrollStep = 24.0f;

// The width of the name column that the rows of one scope share.
struct NameColumn {
    bool known = false;
    float width = 0.0f;
    float start = 0.0f;       // when a drag of its edge began
    std::uint64_t build = 0;  // the last build with a row of it: its first row takes the keyboard for the edge
};

struct OpenState {
    bool known = false;
    bool open = true;
};

struct SplitState {
    bool known = false;
    float size = 0.0f;
    float asked = 0.0f;  // the caller's size at the last build
    float start = 0.0f;  // when the drag began
};

void leaf_of(Ui& ui, std::string_view key, Skin skin, float width, float height) {
    NodeDesc desc;
    desc.layout.width = width;
    desc.layout.height = height;
    desc.layout.shrink = 0.0f;
    desc.decor.skin = skin;
    ui.leaf(key, desc);
}

}  // namespace

void widget::scroll_keys(Ui& ui, const std::string& id, const Response& response) {
    if (response.input.empty()) return;
    const Rect rect = ui.last_rect(id);
    const float scale = std::max(ui.scale(), 0.01f);
    const float page = std::max(kScrollStep, rect.h / scale * 0.9f);
    Vec2 offset = ui.scroll_offset(id);
    for (const FieldInput& input : response.input) {
        if (input.kind != FieldInput::Kind::Key || input.modifiers != 0) continue;
        if (input.key == UiKey::Up) offset.y -= kScrollStep;
        if (input.key == UiKey::Down) offset.y += kScrollStep;
        if (input.key == UiKey::PageUp) offset.y -= page;
        if (input.key == UiKey::PageDown) offset.y += page;
        if (input.key == UiKey::Left) offset.x -= kScrollStep;
        if (input.key == UiKey::Right) offset.x += kScrollStep;
        if (input.key == UiKey::Home) offset = {};
        if (input.key == UiKey::End) offset.y = 1.0e9f;  // end() keeps it inside the content
    }
    ui.set_scroll(id, offset);
}

// ---- Form row -------------------------------------------------------------------------------------------------------

void form_row_begin(Ui& ui, std::string_view key, const FormRowProps& props) {
    const std::string id = ui.child_id(key);
    const std::string handleId = id + "/handle";
    const std::string columnId = std::string(ui.scope()) + "\nnames";
    ui.keep(columnId);
    NameColumn& column = ui.state<NameColumn>(columnId);
    const float initial = ui.theme().size(Size::Name);
    if (!column.known) {
        column.known = true;
        column.width = initial;
    }
    const bool first = column.build != ui.builds();
    column.build = ui.builds();

    const Response response = ui.response(handleId);
    const float was = column.width;
    if (response.dragStarted) column.start = column.width;
    if (response.dragStarted || response.dragging || response.dragEnded)
        column.width = column.start + response.dragTotal.x;
    if (response.dragCancelled) column.width = column.start;
    if (response.doubleClicked) column.width = initial;
    for (const FieldInput& input : response.input) {
        if (input.kind != FieldInput::Kind::Key || input.modifiers != 0) continue;
        if (input.key == UiKey::Left) column.width -= kStep;
        if (input.key == UiKey::Right) column.width += kStep;
        if (input.key == UiKey::Home) column.width = kMinName;
        if (input.key == UiKey::End) column.width = kMaxName;
    }
    if (response.setValue && response.setValue->is_number())
        column.width = float(std::clamp(response.setValue->get<double>(), double(kMinName), double(kMaxName)));
    column.width = std::round(std::clamp(column.width, kMinName, kMaxName));
    if (column.width != was) ui.invalidate();  // the rows above were declared with the width it had

    NodeDesc row;
    row.kind = "formRow";
    row.layout.direction = Direction::Row;
    row.layout.align = Align::Start;  // a control with a message under it keeps the name beside its first line
    row.layout.gap = Space::X4;
    row.layout.shrink = 0.0f;
    widget::apply_common(row, props);
    ui.open(key, row);

    NodeDesc name;
    name.kind = "text";
    name.role = Role::Text;
    name.text = props.name;
    name.decor.ink = ColorRole::TextDim;
    name.decor.tip = true;
    name.tooltip = props.tooltip;
    name.input.hover = props.menu || widget::says_something(props);
    if (props.menu) {
        name.input.context = name.input.focus = true;
        name.decor.ring = true;
    }
    name.layout.width = column.width;
    name.layout.height = ui.theme().size(Size::Control);
    name.layout.shrink = 1.0f;
    name.layout.minWidth = std::min(column.width, kMinName);
    ui.leaf("name", name);

    NodeDesc handle;
    handle.kind = "columnEdge";
    handle.role = Role::Splitter;
    handle.name = "toolui.nameWidth"_k;
    handle.value = column.width;
    handle.layout.width = ui.theme().size(Size::Grip);
    handle.layout.height = ui.theme().size(Size::Control);
    handle.layout.shrink = 0.0f;
    handle.input.drag = handle.input.click = handle.input.hover = handle.input.set = true;
    handle.input.focus = handle.input.arrows = first;
    handle.decor.skin = Skin::Grip;
    handle.decor.ring = true;
    ui.leaf("handle", handle);

    NodeDesc control;
    control.kind = "column";
    control.layout.grow = 1.0f;
    control.layout.minWidth = 0.0f;
    control.layout.minHeight = ui.theme().size(Size::Control);
    control.layout.justify = Justify::Center;
    ui.open("control", control);
}

FormRowResult form_row_end(Ui& ui, std::string_view key, const FormRowProps& props) {
    FormRowResult out;
    ui.close();  // the control
    // Inside the row: the id of the reset button is the row's plus its key.
    const std::string resetId = ui.child_id("reset");
    const Response reset = ui.response(resetId);
    out.hovered = reset.hovered;
    out.focused = reset.focused;
    out.reset = out.clicked = reset.clicked();

    // As high as a control: the dot is drawn in its middle.
    leaf_of(ui, "mark", props.changed ? Skin::Mark : Skin::Ghost, kMarkSize, ui.theme().size(Size::Control));
    if (props.resettable) {
        NodeDesc button;
        button.layout.height = ui.theme().size(Size::Control);
        button.layout.paddingX = Space::X6;
        button.layout.shrink = 0.0f;
        button.text = "toolui.reset"_k;
        button.decor.ink = ColorRole::TextDim;
        if (props.changed) {
            button.kind = "button";
            button.role = Role::Button;
            button.input.click = button.input.focus = button.input.hover = true;
            button.decor.skin = Skin::Quiet;
            button.decor.ring = true;
            ui.leaf("reset", button);
        } else {
            button.decor.skin = Skin::Ghost;  // its room stays, so the controls do not move when a value changes
            ui.leaf("noReset", button);
        }
    }
    (void)key;  // the row is the open node
    ui.close();
    if (out.reset) ui.invalidate();
    return out;
}

// ---- Section --------------------------------------------------------------------------------------------------------

SectionResult section_begin(Ui& ui, std::string_view key, const SectionProps& props) {
    SectionResult out;
    const std::string id = ui.child_id(key);
    const Response response = ui.response(id + "/header");
    widget::note_response(out, response);
    ui.keep(id);
    OpenState& state = ui.state<OpenState>(id);
    if (!state.known) {
        state.known = true;
        state.open = props.defaultOpen;
    }
    const bool was = props.open ? *props.open : state.open;
    bool open = was;
    if (response.clicks % 2 != 0) open = !open;
    for (const FieldInput& input : response.input) {
        if (input.kind != FieldInput::Kind::Key || input.modifiers != 0) continue;
        if (input.key == UiKey::Left) open = false;
        if (input.key == UiKey::Right) open = true;
    }
    if (response.setValue && response.setValue->is_boolean()) open = response.setValue->get<bool>();
    state.open = open;
    out.open = open;
    out.changed = out.committed = open != was;

    NodeDesc root;
    root.kind = "section";
    root.role = Role::Group;
    root.name = props.name;
    root.layout.gap = Space::X2;
    root.layout.shrink = 0.0f;
    widget::apply_common(root, props);
    out.node = ui.open(key, root);

    NodeDesc header;
    header.kind = "sectionHeader";
    header.role = Role::Toggle;
    header.name = props.name;
    header.value = open;
    header.input.click = header.input.focus = header.input.hover = header.input.arrows = header.input.set = true;
    header.layout.direction = Direction::Row;
    header.layout.height = ui.theme().size(Size::Control);
    header.layout.paddingX = Space::X4;
    header.layout.gap = Space::X6;
    header.layout.align = Align::Center;
    header.layout.shrink = 0.0f;
    header.decor.skin = Skin::Header;
    header.decor.ring = true;
    header.tooltip = props.tooltip;
    ui.open("header", header);
    NodeDesc chevron;
    chevron.kind = "icon";
    chevron.layout.width = chevron.layout.height = ui.theme().iconSize;
    chevron.layout.shrink = 0.0f;
    chevron.decor.icon = open ? Icon::ChevronDown : Icon::ChevronRight;
    chevron.decor.ink = ColorRole::TextDim;
    ui.leaf("icon", chevron);
    NodeDesc title;
    title.kind = "text";
    title.text = props.name;
    title.look.bold = true;
    ui.leaf("text", title);
    ui.close();

    if (open) {
        NodeDesc body;
        body.kind = "column";
        body.layout.gap = Space::X4;
        body.layout.paddingX = Space::X8;
        body.layout.shrink = 0.0f;
        ui.open("body", body);
        ui.push_scope(id);
    }
    return out;
}

void section_end(Ui& ui, const SectionResult& result) {
    if (result.open) {
        ui.pop_scope();
        ui.close();
    }
    ui.close();
}

// ---- Scroll area ----------------------------------------------------------------------------------------------------

WidgetResult scroll_area_begin(Ui& ui, std::string_view key, const ScrollAreaProps& props) {
    WidgetResult out;
    const std::string id = ui.child_id(key);
    const Response response = ui.response(id);
    widget::note_response(out, response);
    if (props.focusable) widget::scroll_keys(ui, id, response);

    NodeDesc desc;
    desc.kind = "scrollArea";
    desc.role = Role::ScrollArea;
    desc.name = props.name;
    desc.layout.scroll = props.axis;
    desc.layout.gap = Space::X4;
    desc.layout.paddingX = Space::X8;                               // the bar is drawn over the right edge
    desc.layout.grow = props.layout.height == kAuto ? 1.0f : 0.0f;  // what is left, unless given a height
    if (props.focusable) {
        desc.input.focus = desc.input.arrows = desc.input.click = true;
        desc.decor.ring = true;
    }
    desc.input.hover = desc.input.hover || widget::says_something(props);  // else its tooltip never shows
    widget::apply_common(desc, props);
    out.node = ui.open(key, desc);
    return out;
}

void scroll_area_end(Ui& ui) { ui.close(); }

// ---- Splitter -------------------------------------------------------------------------------------------------------

SplitterFrame splitter_begin(Ui& ui, std::string_view key, const SplitterProps& props) {
    SplitterFrame frame;
    frame.direction = props.direction;
    SplitterResult& out = frame.result;
    const bool row = props.direction == Direction::Row;
    const std::string id = ui.child_id(key);
    const std::string handleId = id + "/handle";
    const Response response = ui.response(handleId);
    widget::note_response(out, response);
    ui.keep(id);
    SplitState& state = ui.state<SplitState>(id);
    if (!state.known || state.asked != props.size) {
        state.known = true;
        state.asked = state.size = props.size;
    }

    // As far as the second pane allows, as the window was in the last build.
    const Rect rect = ui.last_rect(id);
    const float total = (row ? rect.w : rect.h) / std::max(ui.scale(), 0.01f);
    float most = total > 0.0f ? total - ui.theme().size(Size::Grip) - props.minOther : 1.0e6f;
    if (props.max != kAuto) most = std::min(most, props.max);
    most = std::max(most, props.min);
    const auto within = [&](float size) { return std::round(std::clamp(size, props.min, most)); };

    const float was = within(state.size);
    float size = was;
    bool done = false;
    if (response.dragStarted) state.start = was;
    if (response.dragStarted || response.dragging || response.dragEnded) {
        size = state.start + (row ? response.dragTotal.x : response.dragTotal.y);
        done = response.dragEnded;
    }
    if (response.dragCancelled) {
        size = state.start;
        out.cancelled = true;
    }
    if (response.doubleClicked) {
        size = props.size;
        done = true;
    }
    for (const FieldInput& input : response.input) {
        if (input.kind != FieldInput::Kind::Key || input.modifiers != 0) continue;
        if (input.key == (row ? UiKey::Left : UiKey::Up))
            size = within(size) - kStep;
        else if (input.key == (row ? UiKey::Right : UiKey::Down))
            size = within(size) + kStep;
        else if (input.key == UiKey::Home)
            size = props.min;
        else if (input.key == UiKey::End)
            size = most;
        else
            continue;
        done = true;
    }
    if (response.setValue && response.setValue->is_number()) {
        size = float(std::clamp(response.setValue->get<double>(), 0.0, 1.0e6));
        done = true;
    }
    size = within(size);
    if (size != was) {
        state.size = size;
        out.changed = true;
    }
    out.committed = done && (size != within(state.start) || out.changed);
    out.size = size;

    NodeDesc root;
    root.kind = "splitter";
    root.layout.direction = props.direction;
    root.layout.grow = props.layout.height == kAuto ? 1.0f : 0.0f;
    widget::apply_common(root, props);
    out.node = ui.open(key, root);

    NodeDesc first;
    first.kind = "pane";
    (row ? first.layout.width : first.layout.height) = size;
    (row ? first.layout.minWidth : first.layout.minHeight) = props.min;
    (row ? first.layout.minHeight : first.layout.minWidth) = 0.0f;
    ui.open("first", first);
    return frame;
}

void splitter_middle(Ui& ui, std::string_view key, const SplitterProps& props, const SplitterFrame& frame) {
    (void)key;
    const bool row = frame.direction == Direction::Row;
    ui.close();  // the first pane
    NodeDesc handle;
    handle.kind = "splitterHandle";
    handle.role = Role::Splitter;
    handle.name = props.name.empty() ? Text("toolui.splitter"_k) : props.name;
    handle.value = frame.result.size;
    (row ? handle.layout.width : handle.layout.height) = ui.theme().size(Size::Grip);
    handle.layout.shrink = 0.0f;
    handle.input.drag = handle.input.click = handle.input.focus = handle.input.arrows = true;
    handle.input.hover = handle.input.set = true;
    handle.decor.skin = Skin::Splitter;
    handle.decor.ring = true;
    handle.tooltip = props.tooltip;
    ui.leaf("handle", handle);

    NodeDesc second;
    second.kind = "pane";
    second.layout.grow = 1.0f;
    (row ? second.layout.width : second.layout.height) = 0.0f;
    (row ? second.layout.minWidth : second.layout.minHeight) = props.minOther;
    (row ? second.layout.minHeight : second.layout.minWidth) = 0.0f;
    ui.open("second", second);
}

void splitter_end(Ui& ui) {
    ui.close();  // the second pane
    ui.close();
}

// ---- From data ------------------------------------------------------------------------------------------------------

namespace {

void declare_form_row(DataNode& node) {
    FormRowProps props;
    props.name = node.name;
    props.changed = widget::bool_prop(node.props, "changed", false);
    props.resettable = widget::bool_prop(node.props, "resettable", false);
    widget::common_from_data(props, node);
    form_row(node.ui, node.key, props, [&] { node.all_children(); });
}

void declare_section(DataNode& node) {
    SectionProps props;
    props.name = node.name;
    props.defaultOpen = widget::bool_prop(node.props, "open", true);
    widget::common_from_data(props, node);
    section(node.ui, node.key, props, [&] { node.all_children(); });
}

void declare_scroll_area(DataNode& node) {
    ScrollAreaProps props;
    props.name = node.name;
    props.focusable = widget::bool_prop(node.props, "focusable", false);
    props.axis = ScrollAxis(1 + widget::choice_prop(node.props, "axis", "y|x|both", 0));
    widget::common_from_data(props, node);
    scroll_area(node.ui, node.key, props, [&] { node.all_children(); });
}

void declare_splitter(DataNode& node) {
    SplitterProps props;
    props.name = node.name;
    props.direction =
        widget::choice_prop(node.props, "direction", "row|column", 0) == 0 ? Direction::Row : Direction::Column;
    props.size = float(widget::number_prop(node.props, "size", double(props.size)));
    props.min = float(widget::number_prop(node.props, "min", double(props.min)));
    props.minOther = float(widget::number_prop(node.props, "minOther", double(props.minOther)));
    props.max = float(widget::number_prop(node.props, "max", double(props.max)));
    widget::common_from_data(props, node);
    splitter(
        node.ui, node.key, props,
        [&] {
            if (node.children > 0) node.child(0);
        },
        [&] {
            for (std::size_t i = 1; i < node.children && !node.ui.full(); ++i) node.child(i);
        });
}

}  // namespace

void register_layout_kinds(KindTable& table) {
    table.add(widget::widget_kind(
        "formRow", Role::None, true,
        {{"changed", PropType::Bool, 0, 0, "", "false", "The value is not the one it had: a mark."},
         {"resettable", PropType::Bool, 0, 0, "", "false", "It has a value to go back to: a Reset button."}},
        "The \"name\" of a form row and its control (the children).", declare_form_row));
    table.add(widget::widget_kind("section", Role::Group, true,
                                  {{"open", PropType::Bool, 0, 0, "", "true", "Open until the user closes it."}},
                                  "A part that folds under its \"name\".", declare_section));
    table.add(widget::widget_kind(
        "scrollArea", Role::ScrollArea, true,
        {{"focusable", PropType::Bool, 0, 0, "", "false", "The keyboard can be on it and scroll it."},
         {"axis", PropType::Enum, 0, 0, "y|x|both", "\"y\"", "The direction the content may be longer in."}},
        "Content that may be longer than its room.", declare_scroll_area));
    table.add(widget::widget_kind(
        "splitter", Role::Group, true,
        {{"direction", PropType::Enum, 0, 0, "row|column", "\"row\"", "row: the two panes side by side."},
         {"size", PropType::Number, 0, 100000, "", "240", "Of the first pane, until the user drags."},
         {"min", PropType::Number, 0, 100000, "", "80", "The smallest first pane."},
         {"minOther", PropType::Number, 0, 100000, "", "80", "The smallest second pane."},
         {"max", PropType::Number, 0, 100000, "", "", "The largest first pane."}},
        "Two panes (the first child, the others) with a handle that resizes them.", declare_splitter));
}

}  // namespace fa::toolui
