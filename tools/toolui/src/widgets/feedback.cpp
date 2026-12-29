// Progress and busy, badges, the empty state, toasts and pictures (fa/toolui/widgets/feedback.h).
#include "fa/toolui/widgets/feedback.h"

#include <algorithm>
#include <cmath>
#include <string>

#include "fa/toolui/widgets/basic.h"
#include "widgets/overlay.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace {

// Past the corner of any window: an overlay put there is kept inside, at the bottom right.
constexpr float kFarCorner = 1.0e6f;

std::optional<Icon> tone_icon(Tone tone) {
    switch (tone) {
        case Tone::Success: return Icon::Check;
        case Tone::Warning: return Icon::Warning;
        case Tone::Error: return Icon::Error;
        case Tone::Neutral: break;
    }
    return std::nullopt;
}

ColorRole tone_ink(Tone tone) {
    if (tone == Tone::Success) return ColorRole::Ok;
    if (tone == Tone::Error) return ColorRole::Danger;
    return ColorRole::Text;
}

// 0 to 1; what is no number is nothing done.
float part(float value) { return value >= 0.0f ? std::min(value, 1.0f) : 0.0f; }

struct ToastState {
    double left = 0.0;
    double at = 0.0;
    bool set = false;
    bool running = false;
    bool gone = false;
    int count = 1;
};

// More than these fold into the "N more" line.
constexpr int kMostToasts = 3;

struct ToastStack {
    std::uint64_t build = 0;
    int shown = 0, folded = 0;  // in that build
};

}  // namespace

WidgetResult progress(Ui& ui, std::string_view key, const ProgressProps& props) {
    WidgetResult out;
    widget::note_response(out, ui.response(ui.child_id(key)));
    const Theme& theme = ui.theme();
    const float done = part(props.value);

    NodeDesc root;
    root.kind = "progress";
    root.role = Role::Progress;
    root.name = props.name;
    root.value = std::round(double(done) * 1000.0) / 1000.0;
    widget::apply_common(root, props);
    root.layout.direction = Direction::Row;
    root.layout.align = Align::Center;
    root.layout.gap = Space::X8;
    root.input.hover = !props.tooltip.empty() || !props.enabled;
    if (ui.direction() == Direction::Row && root.layout.width == kAuto)
        root.layout.grow = std::max(1.0f, root.layout.grow);
    out.node = ui.open(key, root);

    NodeDesc bar;
    bar.kind = "bar";
    bar.decor.skin = Skin::Progress;
    bar.decor.fraction = done;
    bar.layout.height = theme.size(Size::Bar) * 0.5f;
    bar.layout.grow = 1.0f;
    bar.layout.minWidth = theme.size(Size::Control);
    ui.leaf("bar", bar);
    if (props.showPercent) {
        NodeDesc text;
        text.kind = "text";
        // Rounded down: 100% is only said of what is done.
        text.text = literal_text(std::to_string(int(std::floor(done * 100.0f + 0.001f))) + "%");
        text.look.tabular = true;
        text.look.align = render::UiTextAlign::End;
        text.decor.ink = ColorRole::TextDim;
        text.layout.minWidth = theme.size(Size::Switch) + theme.space(Space::X8);
        text.layout.shrink = 0.0f;
        ui.leaf("percent", text);
    }
    ui.close();
    return out;
}

WidgetResult busy(Ui& ui, std::string_view key, const BusyProps& props) {
    WidgetResult out;
    widget::note_response(out, ui.response(ui.child_id(key)));
    const Theme& theme = ui.theme();

    NodeDesc root;
    root.kind = "busy";
    root.role = Role::Progress;
    root.name = props.name;
    widget::apply_common(root, props);
    if (props.tooltip.empty() && !props.showName) root.tooltip = props.name;
    root.layout.direction = Direction::Row;
    root.layout.align = Align::Center;
    root.layout.gap = Space::X8;
    root.input.hover = true;
    out.node = ui.open(key, root);

    NodeDesc spinner;
    spinner.kind = "spinner";
    spinner.decor.skin = Skin::Busy;
    spinner.input.spins = true;
    spinner.layout.width = spinner.layout.height = theme.size(Size::Box) + theme.space(Space::X2);
    spinner.layout.shrink = 0.0f;
    ui.leaf("spinner", spinner);
    if (props.showName) widget::text_cell(ui, "text", props.name, ColorRole::TextDim);
    ui.close();
    return out;
}

WidgetResult badge(Ui& ui, std::string_view key, const BadgeProps& props) {
    WidgetResult out;
    widget::note_response(out, ui.response(ui.child_id(key)));
    const Theme& theme = ui.theme();
    const std::optional<Icon> icon = props.icon ? props.icon : tone_icon(props.tone);

    NodeDesc root;
    root.kind = "badge";
    root.role = Role::Text;
    root.name = props.text;
    widget::apply_common(root, props);
    root.layout.direction = Direction::Row;
    root.layout.align = Align::Center;
    root.layout.justify = Justify::Center;
    root.layout.gap = Space::X4;
    root.layout.paddingX = Space::X4;
    root.layout.height = theme.size(Size::Box) + theme.space(Space::X4);
    root.layout.minWidth = root.layout.height;  // one figure makes a round one
    if (root.layout.alignSelf == Align::Auto) root.layout.alignSelf = Align::Start;
    root.decor.skin = Skin::Badge;
    root.input.hover = !props.tooltip.empty() || !props.enabled;
    out.node = ui.open(key, root);
    if (icon) widget::icon_cell(ui, "icon", icon, tone_ink(props.tone));
    NodeDesc text;
    text.kind = "text";
    text.text = props.text;
    text.look.font = FontStep::Small;
    text.look.tabular = true;
    text.decor.ink = tone_ink(props.tone);
    text.decor.tip = true;
    text.layout.minWidth = 0.0f;
    ui.leaf("text", text);
    ui.close();
    return out;
}

WidgetResult empty_state(Ui& ui, std::string_view key, const EmptyStateProps& props) {
    WidgetResult out;
    const Theme& theme = ui.theme();

    NodeDesc root;
    root.kind = "emptyState";
    root.role = Role::Group;
    root.name = props.name;
    widget::apply_common(root, props);
    root.input.hover = !props.tooltip.empty();
    root.layout.direction = Direction::Column;
    root.layout.align = Align::Center;
    root.layout.justify = Justify::Center;
    root.layout.gap = Space::X8;
    root.layout.paddingX = root.layout.paddingY = Space::X16;
    if (root.layout.height == kAuto) root.layout.grow = std::max(1.0f, root.layout.grow);
    out.node = ui.open(key, root);

    if (props.icon) {
        NodeDesc emblem;
        emblem.kind = "icon";
        emblem.decor.skin = Skin::Emblem;
        emblem.decor.icon = props.icon;
        emblem.decor.ink = ColorRole::TextDim;
        emblem.layout.width = emblem.layout.height = theme.iconSize * 2.0f;
        emblem.layout.shrink = 0.0f;
        ui.leaf("icon", emblem);
    }
    const auto line = [&](std::string_view id, const Text& text, FontStep font, ColorRole ink) {
        NodeDesc desc;
        desc.kind = "text";
        desc.role = Role::Text;
        desc.text = text;
        desc.look.font = font;
        desc.look.wrap = true;
        desc.look.align = render::UiTextAlign::Center;
        desc.decor.ink = ink;
        desc.layout.alignSelf = Align::Stretch;
        desc.layout.minWidth = 0.0f;
        ui.leaf(id, desc);
    };
    line("name", props.name, FontStep::Strong, ColorRole::Text);
    if (!props.hint.empty()) line("hint", props.hint, FontStep::Body, ColorRole::TextDim);
    if (!props.action.empty()) {
        ButtonProps action;
        action.name = props.action;
        action.icon = props.actionIcon;
        action.enabled = props.enabled;
        action.reason = props.reason;
        const ToggleResult pressed = button(ui, "action", action);
        out.clicked = pressed.clicked;
        out.focused = pressed.focused;
        out.hovered = pressed.hovered;
    }
    ui.close();
    return out;
}

namespace detail {

void open_toasts(Ui& ui, std::string_view key) {
    NodeDesc area;
    area.kind = "toasts";
    area.role = Role::Group;
    Overlay where;
    where.rect = Rect{kFarCorner, kFarCorner, 0.0f, 0.0f};
    where.side = Side::Above;
    where.align = Align::End;
    area.overlay = where;
    area.input.hollow = true;  // the margin around them is not theirs
    area.layout.direction = Direction::Column;
    area.layout.align = Align::End;
    area.layout.gap = Space::X8;
    area.layout.paddingX = area.layout.paddingY = Space::X12;
    ui.open(key, area);
}

ToastsResult close_toasts(Ui& ui) {
    ToastsResult out;
    const std::string id = ui.child_id("older");
    ToastStack& stack = ui.state_while_declared<ToastStack>(id.substr(0, id.rfind('/')));
    out.folded = stack.build == ui.builds() ? stack.folded : 0;
    if (out.folded > 0) {
        ButtonProps older;
        older.name = Text("toolui.moreToasts"_k, Json{{"count", out.folded}});
        older.layout.shrink = 0.0f;
        out.more = button(ui, "older", older).clicked;
    }
    ui.close();
    return out;
}

}  // namespace detail

ToastResult toast(Ui& ui, std::string_view key, const ToastProps& props) {
    ToastResult out;
    const std::string id = ui.child_id(key);
    const Response response = ui.response(id);
    const Response close = ui.response(id + "/close");
    const Response action = ui.response(id + "/action");
    ToastState& state = ui.state_while_declared<ToastState>(id);
    const double now = ui.now();
    ToastStack& stack = ui.state_while_declared<ToastStack>(id.substr(0, id.rfind('/')));  // of what holds it
    if (stack.build != ui.builds()) stack = {ui.builds(), 0, 0};
    const bool room = stack.shown < kMostToasts;
    const bool through = props.action.empty();  // no button: what is under it stays within reach

    // The time since the last build counts when the toast was counting then and nothing held it.
    if (state.running) state.left -= now - state.at;
    state.running = false;  // a hidden one, and a folded one with a button, stay like this
    state.at = now;

    if (!state.gone && props.shown && (room || through)) {
        out.action = room && !through && action.clicked();
        const bool closed = room && (close.clicked() || out.action);
        const bool timed = props.seconds > 0.0 && std::isfinite(props.seconds);
        if (!state.set || state.count != props.count) state.left = timed ? props.seconds : 0.0;
        state.set = true;
        state.count = props.count;
        const bool held = room && (response.hovered || response.pressed || close.hovered || close.focused ||
                                   close.pressed || action.hovered || action.focused || action.pressed);
        const bool over = timed && state.left <= 1e-6;
        state.running = timed && !held && !over;
        if (closed || (over && !held)) {
            state.gone = out.dismissed = true;
        } else if (state.running) {
            ui.wake_in(state.left);
        }
    }

    NodeDesc root;
    root.kind = "toast";
    root.role = Role::Alert;
    root.name = props.text;
    root.shown = props.shown && !state.gone && room;
    if (!root.shown) {
        if (props.shown && !state.gone) ++stack.folded;
        out.node = ui.leaf(key, root);
        return out;
    }
    ++stack.shown;
    const Theme& theme = ui.theme();
    root.layout.direction = Direction::Row;
    root.layout.align = Align::Center;
    root.layout.gap = Space::X8;
    root.layout.paddingX = Space::X12;
    root.layout.paddingY = Space::X8;
    root.layout.width = theme.size(Size::Field) * 2.0f;
    root.decor.skin = Skin::Popup;
    root.input.hover = !through;
    root.input.hollow = through;
    out.hovered = response.hovered || close.hovered || action.hovered;
    out.focused = close.focused || action.focused;
    out.node = ui.open(key, root);
    if (const std::optional<Icon> icon = tone_icon(props.tone)) {
        NodeDesc sign;
        sign.kind = "icon";
        sign.layout.width = sign.layout.height = theme.iconSize;
        sign.layout.shrink = 0.0f;
        sign.decor.icon = icon;
        sign.decor.ink = tone_ink(props.tone);
        sign.input.passThrough = through;
        ui.leaf("icon", sign);
    }
    NodeDesc text;
    text.kind = "text";
    text.text = props.text;
    text.look.wrap = true;
    text.layout.grow = 1.0f;
    text.layout.minWidth = 0.0f;
    text.input.passThrough = through;
    ui.leaf("text", text);
    if (props.count > 1) {
        NodeDesc times;
        times.kind = "text";
        times.text = Text::literal("\u00d7" + std::to_string(props.count));
        times.decor.ink = ColorRole::TextDim;
        times.layout.shrink = 0.0f;
        times.input.passThrough = through;
        ui.leaf("count", times);
    }
    if (!through) {
        ButtonProps press;
        press.name = props.action;
        press.layout.shrink = 0.0f;
        button(ui, "action", press);
    }
    NodeDesc x;
    x.kind = "button";
    x.role = Role::Button;
    x.name = "toolui.close"_k;
    x.tooltip = "toolui.close"_k;
    x.input.click = x.input.focus = x.input.hover = true;
    x.decor.skin = Skin::Quiet;
    x.decor.ring = true;
    x.decor.icon = Icon::Close;
    x.decor.ink = ColorRole::TextDim;
    x.layout.width = x.layout.height = theme.size(Size::Control);
    x.layout.shrink = 0.0f;
    ui.leaf("close", x);
    ui.close();
    return out;
}

WidgetResult picture(Ui& ui, std::string_view key, const PictureProps& props) {
    WidgetResult out;
    widget::note_response(out, ui.response(ui.child_id(key)));
    const Theme& theme = ui.theme();
    const bool sized = props.size.x > 0.0f && props.size.y > 0.0f && std::isfinite(props.size.x + props.size.y);
    const float side = theme.size(Size::Field) * 0.5f;

    NodeDesc node;
    node.kind = "picture";
    node.role = Role::Image;
    node.name = props.name;
    widget::apply_common(node, props);
    if (node.layout.width == kAuto) node.layout.width = sized ? std::min(props.size.x, kFarCorner) : side;
    if (node.layout.height == kAuto) node.layout.height = sized ? std::min(props.size.y, kFarCorner) : side;
    if (node.layout.minWidth == kAuto) node.layout.minWidth = 0.0f;
    if (node.layout.minHeight == kAuto) node.layout.minHeight = 0.0f;
    node.input.hover = !props.tooltip.empty() || !props.enabled;
    node.decor.skin = Skin::Checked;
    node.decor.picture = props.view;
    node.decor.pictureSize = sized ? props.size : Vec2{};
    node.decor.uv0 = props.uv0;
    node.decor.uv1 = props.uv1;
    node.decor.nearest = props.nearest;
    if (props.view == 0) {
        node.decor.icon = Icon::Image;
        node.decor.ink = ColorRole::TextDim;
    }
    out.node = ui.leaf(key, node);
    return out;
}

// ---- From data ------------------------------------------------------------------------------------------------------

namespace {

Tone tone_prop(const DataNode& node) {
    return Tone(widget::choice_prop(node.props, "tone", "neutral|success|warning|error", 0));
}

std::optional<Icon> icon_prop(const DataNode& node, std::string_view key) {
    return icon_from_name(widget::text_prop(node.props, key));
}

void declare_progress(DataNode& node) {
    ProgressProps props;
    props.name = node.name;
    props.value = float(std::clamp(widget::number_prop(node.props, "value", 0.0), 0.0, 1.0));
    props.showPercent = widget::bool_prop(node.props, "showPercent", true);
    widget::common_from_data(props, node);
    progress(node.ui, node.key, props);
}

void declare_busy(DataNode& node) {
    BusyProps props;
    props.name = node.name;
    props.showName = widget::bool_prop(node.props, "showName", false);
    widget::common_from_data(props, node);
    busy(node.ui, node.key, props);
}

void declare_badge(DataNode& node) {
    BadgeProps props;
    props.text = widget::text_value(node.props, "text");
    if (props.text.empty()) props.text = node.name;
    props.tone = tone_prop(node);
    props.icon = icon_prop(node, "icon");
    widget::common_from_data(props, node);
    badge(node.ui, node.key, props);
}

void declare_empty_state(DataNode& node) {
    EmptyStateProps props;
    props.name = node.name;
    props.hint = widget::text_value(node.props, "hint");
    props.icon = icon_prop(node, "icon");
    props.action = widget::text_value(node.props, "action");
    props.actionIcon = icon_prop(node, "actionIcon");
    widget::common_from_data(props, node);
    const std::string id = node.ui.child_id(node.key);
    if (empty_state(node.ui, node.key, props).clicked) node.ui.note_choice(id, "action");
}

void declare_toast(DataNode& node) {
    ToastProps props;
    props.text = widget::text_value(node.props, "text");
    if (props.text.empty()) props.text = node.name;
    props.tone = tone_prop(node);
    props.action = widget::text_value(node.props, "action");
    props.seconds = widget::number_prop(node.props, "seconds", props.seconds);
    props.count = static_cast<int>(std::clamp(widget::number_prop(node.props, "count", 1.0), 1.0, 1.0e6));
    props.shown = node.common.shown;
    const std::string id = node.ui.child_id(node.key);
    const ToastResult result = toast(node.ui, node.key, props);
    if (result.action) node.ui.note_choice(id, "action");
    if (result.dismissed) node.ui.note_choice(id, "dismiss");
}

void declare_toasts(DataNode& node) {
    const std::string id = node.ui.child_id(node.key);
    if (toasts(node.ui, node.key, [&] { node.all_children(); }).more) node.ui.note_choice(id, "more");
}

void declare_picture(DataNode& node) {
    PictureProps props;
    props.name = node.name;
    widget::common_from_data(props, node);
    picture(node.ui, node.key, props);
}

}  // namespace

void register_feedback_kinds(KindTable& table) {
    const PropSpec tone{"tone",
                        PropType::Enum,
                        0,
                        0,
                        "neutral|success|warning|error",
                        "\"neutral\"",
                        "What it is about: each but neutral has its icon."};
    table.add(widget::widget_kind("progress", Role::Progress, false,
                                  {{"value", PropType::Number, 0, 1, "", "0", "The part done, 0 to 1."},
                                   {"showPercent", PropType::Bool, 0, 0, "", "true", "The percentage after the bar."}},
                                  "How far along something is.", declare_progress));
    table.add(widget::widget_kind(
        "busy", Role::Progress, false, {{"showName", PropType::Bool, 0, 0, "", "false", "Its name beside it."}},
        "Under way with no end in sight: an arc that turns while it can be seen.", declare_busy));
    table.add(
        widget::widget_kind("badge", Role::Text, false,
                            {{"text", PropType::Text, 0, 0, "", "", "A few words or a count; the name if not given."},
                             tone,
                             {"icon", PropType::Icon, 0, 0, "", "", "In place of the tone's."}},
                            "A short word or a count in a pill.", declare_badge));
    table.add(widget::widget_kind("emptyState", Role::Group, false,
                                  {{"hint", PropType::Text, 0, 0, "", "", "What to do about it."},
                                   {"icon", PropType::Icon, 0, 0, "", "", "Above its name."},
                                   {"action", PropType::Text, 0, 0, "", "", "The button; none when not given."},
                                   {"actionIcon", PropType::Icon, 0, 0, "", "", "Of the button."}},
                                  "Where there is nothing to show yet; the button tells \"choose\" with \"action\".",
                                  declare_empty_state));
    table.add(widget::widget_kind(
        "toast", Role::Alert, false,
        {{"text", PropType::Text, 0, 0, "", "", "What happened; the name if not given."},
         tone,
         {"action", PropType::Text, 0, 0, "", "", "A button such as Undo."},
         {"seconds", PropType::Number, 0, 3600, "", "6", "How long it stays; 0: until it is closed."},
         {"count", PropType::Number, 1, 1000000, "", "1", "How many times in a row it was said; over 1 shows it."}},
        "A message that leaves by itself; it tells \"choose\" with \"action\" or \"dismiss\". In a toasts.",
        declare_toast));
    table.add(
        widget::widget_kind("toasts", Role::Group, true, {},
                            "The stack of toasts at the bottom right of the window, the newest first: three show and "
                            "the rest fold into one line that tells \"choose\" with \"more\".",
                            declare_toasts));
    table.add(widget::widget_kind("picture", Role::Image, false, {},
                                  "The place of a picture; a tree from data has no texture to give it.",
                                  declare_picture));
}

}  // namespace fa::toolui
