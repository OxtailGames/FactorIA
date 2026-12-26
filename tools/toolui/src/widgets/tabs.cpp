// Tabs (fa/toolui/widgets/tabs.h). Only the tabs that fit are declared: a window of the list that keeps the chosen one
// in it, with the rest in a menu.
#include "fa/toolui/widgets/tabs.h"

#include <algorithm>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "fa/toolui/widgets/menus.h"
#include "widgets/overlay.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace {

constexpr float kDotSize = 6.0f;
constexpr std::size_t kMostTabs = 5000;  // as the options of a list
// Declared before the width of the window is known, which the next build does.
constexpr int kFirstShown = 8;

struct TabsState {
    int first = 0;
    std::vector<std::string> shown;  // the keys declared by the last build
    std::string selected;            // the chosen one the last build saw
    std::string dragging;            // the key of the tab being dragged
    int dropAt = -1;                 // the index of the list it would go before
    bool moreOpen = false;
};

int index_of(std::span<const TabItem> tabs, std::string_view key) {
    for (std::size_t i = 0; i < tabs.size(); ++i)
        if (tabs[i].key == key) return int(i);
    return -1;
}

std::string tab_key(std::string_view key) { return "tab:" + std::string(key); }

}  // namespace

TabsResult tabs(Ui& ui, std::string_view key, const TabsProps& props) {
    TabsResult out;
    const std::string id = ui.child_id(key);
    const std::string strip = id + "/strip";
    const Response response = ui.response(id);
    widget::note_response(out, response);
    TabsState& state = ui.state_while_declared<TabsState>(id);

    const int count = int(std::min<std::size_t>(props.tabs.size(), kMostTabs));
    const std::span<const TabItem> list = props.tabs.first(std::size_t(count));
    int selected = index_of(list, props.value);
    const int was = selected;
    const bool on = props.enabled && props.shown;

    // ---- What was done to the tabs that were on screen ------------------------------------------------------------
    int focusTo = -1;
    bool dragSeen = false;
    for (const std::string& shownKey : state.shown) {
        const int at = index_of(list, shownKey);
        if (at < 0 || !on) continue;
        const std::string tab = strip + "/" + tab_key(shownKey);
        const Response r = ui.response(tab);
        out.hovered = out.hovered || r.hovered;
        out.focused = out.focused || r.focused;
        if (r.clicked()) {
            selected = at;
            out.clicked = true;
        }
        if (r.middle && list[std::size_t(at)].closable) out.closeRequested = shownKey;
        if (list[std::size_t(at)].closable && ui.response(tab + "/close").clicked()) out.closeRequested = shownKey;
        for (const FieldInput& input : r.input) {
            if (input.kind != FieldInput::Kind::Key || (input.modifiers & ~mods::kShift) != 0) continue;
            if (input.key == UiKey::Delete && list[std::size_t(at)].closable && !input.repeat)
                out.closeRequested = shownKey;
            const bool move = (input.modifiers & mods::kShift) != 0;
            int to = -1;
            if (input.key == UiKey::Left) to = at - 1;
            if (input.key == UiKey::Right) to = at + 1;
            if (input.key == UiKey::Home) to = 0;
            if (input.key == UiKey::End) to = count - 1;
            if (to < 0 || to >= count || to == at) continue;
            if (move) {
                if (!props.reorderable) continue;
                out.moved = shownKey;
                out.movedTo = to;
            } else {
                selected = focusTo = to;
            }
        }
        if (r.dragStarted && props.reorderable) state.dragging = shownKey;
        if (state.dragging == shownKey) {
            dragSeen = r.dragging || r.dragEnded || r.dragCancelled;
            const Rect self = ui.last_rect(tab);
            const float x = self.x + r.pointer.x * ui.scale();
            // Before the first tab whose middle is past the pointer; after the last one shown when none is.
            int before = -1, last = at;
            for (const std::string& other : state.shown) {
                const int i = index_of(list, other);
                if (i < 0) continue;
                const Rect rect = ui.last_rect(strip + "/" + tab_key(other));
                last = i;
                if (before < 0 && x < rect.x + rect.w * 0.5f) before = i;
            }
            state.dropAt = before >= 0 ? before : last + 1;
            if (r.dragEnded) {
                const int to = state.dropAt > at ? state.dropAt - 1 : state.dropAt;
                if (to != at) {
                    out.moved = shownKey;
                    out.movedTo = to;
                }
            }
            if (r.dragEnded || r.dragCancelled) state.dragging.clear();
        }
    }
    if (!dragSeen) state.dragging.clear();
    if (state.dragging.empty()) state.dropAt = -1;

    // ---- The registry and the menu of the rest --------------------------------------------------------------------
    if (on && response.setValue && response.setValue->is_string()) {
        const int at = index_of(list, response.setValue->get_ref<const std::string&>());
        if (at >= 0) selected = at;
    }

    // ---- Which fit ------------------------------------------------------------------------------------------------
    const Theme& theme = ui.theme();
    const float least = theme.size(Size::Name) * 0.6f;
    const float most = theme.size(Size::Field);
    const float gap = theme.space(Space::X2);
    const float total = ui.last_rect(id).w / std::max(ui.scale(), 0.01f);
    int fit = count;
    if (total <= 0.0f) {
        fit = std::min(count, kFirstShown);
    } else if (float(count) * (least + gap) - gap > total) {
        const float more = theme.size(Size::Name) * 0.7f;  // the button of the menu
        fit = std::clamp(int((total - more) / (least + gap)), 1, count);
    }

    NodeDesc root;
    root.kind = "tabs";
    root.role = Role::TabList;
    root.name = props.name;
    widget::apply_common(root, props);
    // Its width never comes from the tabs in it, which come from its width.
    if (ui.direction() == Direction::Row && root.layout.width == kAuto) {
        root.layout.width = 0.0f;
        root.layout.grow = std::max(root.layout.grow, 1.0f);
    }
    if (root.layout.minWidth == kAuto) root.layout.minWidth = 0.0f;
    root.layout.direction = Direction::Row;
    root.layout.align = Align::Center;
    root.layout.gap = Space::X4;
    root.layout.height = theme.size(Size::Control) + theme.space(Space::X4);
    root.input.set = root.input.hover = true;
    root.decor.skin = Skin::Tabs;
    root.decor.measured = true;

    // The menu is asked before anything is declared: what is chosen in it is the chosen tab of this build.
    const bool overflows = fit < count;
    const Response moreButton = ui.response(id + "/more");
    bool wantsItems = state.moreOpen || moreButton.clicked() || !moreButton.input.empty();

    int first = std::clamp(state.first, 0, count - fit);
    const auto keep_in_sight = [&] {
        if (selected >= 0 && selected < first) first = selected;
        if (selected >= first + fit) first = selected - fit + 1;
    };
    // Only when another one is chosen or the room changed: else the window stays where it is.
    const bool follow =
        selected < 0 || list[std::size_t(selected)].key != state.selected || int(state.shown.size()) != fit;
    if (follow) keep_in_sight();

    out.value = selected < 0 ? props.value : list[std::size_t(selected)].key;
    root.value = selected < 0 ? Json() : Json(out.value);
    out.node = ui.open(key, root);

    NodeDesc row;
    row.kind = "tabStrip";
    row.layout.direction = Direction::Row;
    row.layout.gap = Space::X2;
    row.layout.grow = 1.0f;
    row.layout.minWidth = 0.0f;
    row.layout.alignSelf = Align::Stretch;
    row.input.group = FocusGroup::Horizontal;
    row.input.groupAtSelected = true;
    ui.open("strip", row);
    state.shown.resize(std::size_t(fit));
    for (int i = first; i < first + fit && !ui.full(); ++i) {
        const TabItem& item = list[std::size_t(i)];
        state.shown[std::size_t(i - first)] = item.key;
        const bool chosen = i == selected;
        NodeDesc tab;
        tab.kind = "tab";
        tab.role = Role::Tab;
        tab.name = item.name;
        tab.value = chosen;
        tab.selected = chosen;
        tab.enabled = props.enabled;
        tab.reason = props.reason;
        tab.tooltip = item.tooltip.empty() ? props.tooltip : item.tooltip;
        tab.input.click = tab.input.focus = tab.input.arrows = tab.input.hover = true;
        tab.input.drag = props.reorderable;
        tab.decor.skin = Skin::Tab;
        tab.decor.ring = true;
        tab.decor.lit = state.dropAt == i;  // it would go before this one
        tab.decor.fraction = state.dropAt == i + 1 && i == first + fit - 1 ? 1.0f : -1.0f;  // or after the last
        tab.layout.direction = Direction::Row;
        tab.layout.align = Align::Center;
        tab.layout.justify = Justify::Center;
        tab.layout.gap = Space::X6;
        tab.layout.paddingX = Space::X8;
        tab.layout.minWidth = least;
        tab.layout.maxWidth = most;
        ui.open(tab_key(item.key), tab);
        const ColorRole ink = chosen ? ColorRole::Text : ColorRole::TextDim;
        if (item.unsaved) {
            NodeDesc dot;
            dot.kind = "unsavedMark";
            dot.role = Role::Text;
            dot.name = "toolui.unsaved"_k;
            dot.decor.skin = Skin::Mark;
            dot.layout.width = kDotSize;
            dot.layout.height = kDotSize;
            dot.layout.shrink = 0.0f;
            ui.leaf("unsaved", dot);
        }
        if (item.icon) widget::icon_cell(ui, "icon", item.icon, ink);
        NodeDesc text;
        text.kind = "text";
        text.text = item.name;
        text.decor.ink = ink;
        text.decor.tip = true;
        text.layout.minWidth = 0.0f;
        ui.leaf("text", text);
        if (item.closable) {
            NodeDesc close;
            close.kind = "button";
            close.role = Role::Button;
            close.name = "toolui.close"_k;
            close.tooltip = "toolui.close"_k;
            close.enabled = props.enabled;
            close.reason = props.reason;
            close.input.click = close.input.hover = true;  // no stop of the keyboard: Delete on the tab closes it
            close.decor.skin = Skin::Quiet;
            close.decor.icon = Icon::Close;
            close.decor.ink = ColorRole::TextDim;
            close.layout.width = close.layout.height = theme.size(Size::Box) + theme.space(Space::X2);
            close.layout.shrink = 0.0f;
            ui.leaf("close", close);
        }
        ui.close();
    }
    ui.close();

    std::string chosenInMenu;
    if (overflows) {
        MenuButtonProps more;
        more.name = Text("toolui.moreTabs"_k, Json{{"count", count - fit}});
        more.enabled = props.enabled;
        more.reason = props.reason;
        if (wantsItems) {
            for (int i = 0; i < count; ++i) {
                if (i >= first && i < first + fit) continue;
                const TabItem& item = list[std::size_t(i)];
                menus::Item entry;
                entry.key = item.key;
                entry.label = ui.strings().resolve(item.name);
                if (item.unsaved) entry.label += " \xE2\x80\xA2";  // U+2022
                entry.icon = item.icon;
                more.items.push_back(std::move(entry));
            }
            ui.note_work(more.items.size());
        }
        const MenuResult menu = menu_button(ui, "more", more);
        state.moreOpen = menu.open;
        chosenInMenu = menu.chosen;
        out.focused = out.focused || menu.focused;
        if (menu.open && !wantsItems) ui.invalidate();
    } else {
        state.moreOpen = false;
    }
    ui.close();

    if (!chosenInMenu.empty()) {
        if (const int at = index_of(list, chosenInMenu); at >= 0) {
            selected = at;
            out.value = chosenInMenu;
            ui.invalidate();  // the tabs were declared without it
        }
    }
    // The chosen one of this build is followed by the next one, which declares it when it is out of sight.
    if (selected >= 0 && (selected < first || selected >= first + fit)) ui.invalidate();
    state.first = first;
    state.selected =
        selected >= 0 && selected >= first && selected < first + fit ? list[std::size_t(selected)].key : std::string();
    out.changed = selected != was;
    out.committed = out.changed;
    if (focusTo >= 0) ui.set_focus(strip + "/" + tab_key(list[std::size_t(focusTo)].key));
    return out;
}

// ---- From data ------------------------------------------------------------------------------------------------------

namespace {

struct DataTabs {
    DataSeen seen;
    std::vector<TabItem> items;
    std::string value, given;
    bool set = false;
};

void declare_tabs(DataNode& node) {
    DataTabs& held = node.ui.state_while_declared<DataTabs>(node.ui.child_id(node.key));
    if (node.changed(held.seen, "tabs")) {
        held.items.clear();
        const auto it = node.props.find("tabs");
        if (it != node.props.end() && it->is_array()) {
            for (const Json& entry : *it) {
                TabItem item;
                if (entry.is_string()) {
                    item.key = entry.get<std::string>();
                    item.name = literal_text(item.key);
                } else if (entry.is_object() && entry.contains("id")) {
                    item.key = entry.at("id").get<std::string>();
                    item.name = entry.contains("name") ? widget::text_value(entry, "name") : literal_text(item.key);
                    item.tooltip = widget::text_value(entry, "tooltip");
                    if (entry.contains("icon")) item.icon = icon_from_name(entry.at("icon").get<std::string>());
                    item.closable = widget::bool_prop(entry, "closable", false);
                    item.unsaved = widget::bool_prop(entry, "unsaved", false);
                }
                held.items.push_back(std::move(item));
            }
        }
        node.ui.note_work(held.items.size());
    }
    const std::string given = widget::text_prop(node.props, "value");
    if (!held.set || given != held.given) {
        held.set = true;
        held.given = given;
        held.value = given.empty() && !held.items.empty() ? held.items.front().key : given;
    }

    TabsProps props;
    props.name = node.name;
    props.tabs = held.items;
    props.value = held.value;
    props.reorderable = widget::bool_prop(node.props, "reorderable", false);
    widget::common_from_data(props, node);
    const std::string id = node.ui.child_id(node.key);
    const TabsResult result = tabs(node.ui, node.key, props);
    if (result.changed) {
        held.value = result.value;
        node.ui.note_choice(id, result.value);
    }
    if (!result.closeRequested.empty()) node.ui.note_choice(id, Json{{"close", result.closeRequested}});
    if (!result.moved.empty()) {
        const int from = index_of(held.items, result.moved);
        if (from >= 0 && result.movedTo >= 0 && result.movedTo < int(held.items.size())) {
            TabItem item = std::move(held.items[std::size_t(from)]);
            held.items.erase(held.items.begin() + from);
            held.items.insert(held.items.begin() + result.movedTo, std::move(item));
            node.ui.note_choice(id, Json{{"move", result.moved}, {"to", result.movedTo}});
            node.ui.invalidate();
        }
    }
}

}  // namespace

void register_tabs_kinds(KindTable& table) {
    table.add(widget::widget_kind(
        "tabs", Role::TabList, false,
        {{"tabs", PropType::Tabs, 0, 0, "", "",
          "The tabs: an id each, or {\"id\", \"name\", \"icon\", \"tooltip\", \"closable\", \"unsaved\"}."},
         {"value", PropType::String, 0, 0, "", "", "The id of the chosen one; the first when not given."},
         {"reorderable", PropType::Bool, 0, 0, "", "false", "A drag or Shift and the arrows move them."}},
        "A row of tabs; choosing tells \"choose\" with the id, closing with {\"close\": id}, moving with "
        "{\"move\": id, \"to\": index}.",
        declare_tabs));
}

}  // namespace fa::toolui
