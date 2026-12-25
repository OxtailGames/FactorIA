// The popover and the sheet (fa/toolui/widgets/menus.h): content of the caller's over the window, without holding it.
#include <algorithm>

#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "widgets/overlay.h"

namespace fa::toolui {

namespace {

struct OpenedState {
    bool shown = false;
};

// A panel that does not hold the pointer in, takes the keyboard when it appears, and can have it itself.
PopoverResult open_panel(Ui& ui, std::string_view key, const std::string& anchor, NodeDesc panel) {
    PopoverResult out;
    const std::string id = ui.child_id(key);
    const Response response = ui.response(id);
    const Node* owner = ui.find(anchor);
    if (!owner || !owner->shown) {
        out.closed = true;
        return out;
    }
    out.closed = response.dismissed || ui.response(id + "/head/close").clicked();
    OpenedState& state = ui.state_while_declared<OpenedState>(id);
    const bool first = !state.shown;
    state.shown = true;
    panel.input.modal = false;
    panel.input.focus = panel.input.hover = true;
    out.node = ui.open(key, panel);
    if (first) ui.set_focus(id);
    return out;
}

}  // namespace

PopoverResult popover_begin(Ui& ui, std::string_view key, const PopoverProps& props) {
    Overlay where;
    where.anchor = props.anchor;
    where.side = props.side;
    where.align = props.align;
    where.offset = Space::X4;
    where.avoidAnchor = true;
    NodeDesc panel = widget::popup_desc("popover", Role::Group, props.name, where);
    panel.input.dismiss = Dismiss::Outside;
    panel.layout = props.layout;
    panel.layout.direction = Direction::Column;
    panel.layout.paddingX = panel.layout.paddingY = Space::X8;
    panel.layout.gap = Space::X8;
    return open_panel(ui, key, props.anchor, panel);
}

void popover_end(Ui& ui, const PopoverResult& result) {
    if (result.node != kNoNode) ui.close();
}

PopoverResult sheet_begin(Ui& ui, std::string_view key, const SheetProps& props) {
    // A strip along one side, from where the panel under it was: the first build has nothing to go by.
    const float scale = std::max(ui.scale(), 0.01f);
    const Rect under = ui.last_rect(props.over);
    const bool vertical = props.side == Side::Right || props.side == Side::Left;
    const float wanted = (props.size > 0.0f ? props.size : ui.theme().size(Size::Field) * 2.0f) * scale;
    Rect strip = under;
    if (vertical) {
        strip.w = std::min(wanted, under.w);
        if (props.side == Side::Right) strip.x = under.x + under.w - strip.w;
    } else {
        strip.h = std::min(wanted, under.h);
        if (props.side == Side::Below) strip.y = under.y + under.h - strip.h;
    }
    Overlay where;
    where.rect = strip;
    where.side = Side::Center;
    NodeDesc panel = widget::popup_desc("sheet", Role::Group, props.name, where);
    panel.input.dismiss = Dismiss::Escape;
    panel.layout.direction = Direction::Column;
    panel.layout.width = strip.w / scale;
    panel.layout.height = strip.h / scale;
    panel.layout.paddingX.reset();  // the header and the scroll area have their own
    panel.layout.paddingY = Space::X8;
    panel.layout.gap = Space::X8;
    if (under.w <= 0.0f) {
        panel.shown = false;
        ui.invalidate();
    }
    PopoverResult out = open_panel(ui, key, props.over, panel);
    if (out.node == kNoNode) return out;

    Layout head;
    head.direction = Direction::Row;
    head.align = Align::Center;
    head.paddingX = Space::X8;
    head.gap = Space::X8;
    head.shrink = 0.0f;
    ui.column("head", head);
    TextLook look;
    look.font = FontStep::Strong;
    Layout grow;
    grow.grow = 1.0f;
    grow.minWidth = 0.0f;
    ui.text("title", props.name, look, grow);
    NodeDesc close;
    close.kind = "button";
    close.role = Role::Button;
    close.name = "toolui.close"_k;
    close.tooltip = "toolui.close"_k;
    close.layout.width = close.layout.height = ui.theme().size(Size::Control);
    close.layout.shrink = 0.0f;
    close.input.click = close.input.focus = close.input.hover = true;
    close.decor.skin = Skin::Quiet;
    close.decor.icon = Icon::Close;
    close.decor.ring = true;
    ui.leaf("close", close);
    ui.close();  // head

    ScrollAreaProps body;
    body.layout.minHeight = 0.0f;
    scroll_area_begin(ui, "body", body);
    return out;
}

void sheet_end(Ui& ui, const PopoverResult& result) {
    if (result.node == kNoNode) return;
    scroll_area_end(ui);
    ui.close();
}

}  // namespace fa::toolui
