// Tooltips (fa/toolui/widgets/menus.h): one layer that explains what the pointer rests on or the keyboard is on.
#include <string>

#include "fa/toolui/widgets/menus.h"

namespace fa::toolui {

namespace {

struct TooltipState {
    std::string hot, focus;  // of the last build
    bool keyboard = false;   // which of the two changed last
    std::string target;      // what is being waited on, or explained
    double since = 0.0;
    bool shown = false;
    double goneAt = -1.0e9;  // when one that was shown went
    std::string pressed;     // was pressed: not explained again until the pointer or the keyboard leaves it
};

bool cut(const Ui& ui, std::string_view id) {
    const PlacedText placed = ui.last_text(id);
    return placed.layout && placed.layout->elided();
}

// Holds other things: what is cut inside it is not its own.
bool container(const Node& node) {
    return node.overlay || node.layout.scroll != ScrollAxis::None || node.input.group != FocusGroup::None;
}

// The first text cut in a part of the node at `at`; null: none. By the links of the tree: this runs during the build,
// when where a node ends (metrics.end) is not known yet.
const std::string* cut_part(const Ui& ui, NodeIndex at) {
    for (NodeIndex i = ui.node(at).firstChild; i != kNoNode; i = ui.node(i).nextSibling) {
        const Node& part = ui.node(i);
        // A part with the pointer or the keyboard of its own is another widget.
        if (container(part) || part.input.focus || part.input.click) continue;
        if (cut(ui, part.id)) return &part.text;
        if (const std::string* found = cut_part(ui, i)) return found;
    }
    return nullptr;
}

// Why it is off, its tooltip, or the whole of the text that was cut in the widget itself.
std::string explanation(const Ui& ui, NodeIndex at) {
    const Node& node = ui.node(at);
    const std::string& said = !node.enabled && !node.reason.empty() ? node.reason : node.tooltip;
    if (!said.empty()) return node.decor.tip && cut(ui, node.id) ? node.text + "\n" + said : said;
    if (cut(ui, node.id)) return node.text;
    if (container(node)) return {};
    const std::string* part = cut_part(ui, at);
    return part ? *part : std::string();
}

}  // namespace

void tooltip_layer(Ui& ui, std::string_view key) {
    TooltipState& s = ui.state<TooltipState>(ui.child_id(key));
    const double now = ui.now();

    const std::string hot = ui.hot();
    const std::string focus = ui.focus_visible() ? ui.focus() : std::string();
    if (focus != s.focus) s.keyboard = !focus.empty();
    if (hot != s.hot) s.keyboard = false;
    s.hot = hot;
    s.focus = focus;
    const std::string target = s.keyboard ? focus : hot;

    if (!s.pressed.empty() && target != s.pressed) s.pressed.clear();
    if (!target.empty() && (ui.pointer_down() || ui.response(target).clicked())) s.pressed = target;

    if (target != s.target || !s.pressed.empty()) {
        if (s.shown) s.goneAt = now;
        s.shown = false;
        s.target = target;
        s.since = now;
    }
    if (s.target.empty() || !s.pressed.empty() || ui.pointer_down()) return;

    const Node* node = ui.find(s.target);
    if (!node || !node->shown) return;
    const NodeIndex at = NodeIndex(node - ui.nodes().data());
    std::string why = explanation(ui, at);
    const Shortcut& keys = node->input.shortcut;
    const bool plain = keys.empty() || (!keys.primary && keys.modifiers == 0 &&
                                        (keys.key == UiKey::Enter || keys.key == UiKey::Escape));
    const std::string shortcut = plain ? std::string() : shortcut_label(keys, ui.input_settings().mac);
    if (why.empty() && shortcut.empty()) return;

    if (!s.shown && now - s.since < kTooltipDelay && now - s.goneAt >= kTooltipWarm) {
        ui.wake_in(kTooltipDelay - (now - s.since) + 0.001);
        return;
    }
    s.shown = true;

    std::string title = node->name;
    if (!shortcut.empty()) title += (title.empty() ? "" : "   ") + shortcut;
    if (why == node->name) why.clear();

    Overlay where;
    where.anchor = s.target;
    where.offset = Space::X6;
    where.avoidAnchor = true;
    NodeDesc panel;
    panel.kind = "tooltip";
    panel.role = Role::Tooltip;
    panel.overlay = where;
    panel.input.passThrough = true;
    panel.layout.paddingX = Space::X8;
    panel.layout.paddingY = Space::X6;
    panel.layout.gap = Space::X2;
    panel.layout.maxWidth = ui.theme().size(Size::Field) * 2.0f;
    panel.decor.skin = Skin::Popup;
    ui.open(key, panel);
    const auto line = [&](std::string_view id, const std::string& text, ColorRole ink) {
        if (text.empty()) return;
        NodeDesc desc;
        desc.kind = "text";
        desc.role = Role::Text;
        desc.text = literal_text(text);
        desc.look.wrap = true;
        desc.decor.ink = ink;
        ui.leaf(id, desc);
    };
    line("name", title, ColorRole::Text);
    line("why", why, ColorRole::TextDim);
    ui.close();
}

}  // namespace fa::toolui
