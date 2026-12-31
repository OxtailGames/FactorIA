// Tabs (fa/toolui/widgets/tabs.h). Only the tabs that fit are declared: a window of the list that keeps the chosen one
// in it, with the rest in a menu, or behind a search field when they are many.
#include "fa/toolui/widgets/tabs.h"

#include <algorithm>
#include <memory>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

#include "fa/core/strings.h"
#include "fa/toolui/menu_model.h"
#include "fa/toolui/widgets/menus.h"
#include "widgets/overlay.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace {

constexpr float kDotSize = 6.0f;
constexpr std::size_t kMostTabs = 5000;  // as the options of a list
// Declared before the width of the window is known, which the next build does.
constexpr int kFirstShown = 8;
// More than these that do not fit are searched for: a menu of them would be made again at every build.
constexpr int kMostInMenu = 50;

// The strings of one tab on screen, made when another one takes its place.
struct SlotIds {
    std::string node, close;  // the key of its node, and the id of its close button
};

struct TabsState {
    int first = 0;
    std::vector<TabPlace> places;  // the tabs declared by the last build
    std::vector<SlotIds> slots;    // and the strings of each
    std::string scope;             // what their ids are under
    std::string selected;          // the chosen one the last build saw
    int selectedAt = -1;           // and where it was in the list
    std::string dragging;          // the key of the tab being dragged
    int dropAt = -1;               // the index of the list it would go before
    bool moreOpen = false;
    std::vector<SearchEntry> others;  // of the search field: the tabs that do not fit
    std::uint64_t othersRevision = 1;
    bool finding = false;  // its results are shown
};

int index_of(std::span<const TabItem> tabs, std::string_view key) {
    for (std::size_t i = 0; i < tabs.size(); ++i)
        if (tabs[i].key == key) return int(i);
    return -1;
}

std::string tab_key(std::string_view key) { return widget::node_key("tab:", key); }

// The id of the node of a tab, as Ui::open writes it.
std::string tab_id(std::string_view scope, std::string_view key) {
    std::string out(scope);
    out += '/';
    out += menus::escaped_key(valid_utf8(tab_key(key)));
    return out;
}

bool same_text(const Text& a, const Text& b) {
    return a.kind() == b.kind() && a.value() == b.value() && a.extra() == b.extra();
}

// The entries of the search field for the tabs out of [first, first + fit), made again only when they are not what they
// were. True when they were.
bool refresh_others(TabsState& state, std::span<const TabItem> list, int first, int fit) {
    const std::size_t hidden = list.size() - std::size_t(fit);
    const auto item_at = [&](std::size_t n) -> const TabItem& {
        return list[n < std::size_t(first) ? n : n + std::size_t(fit)];
    };
    bool same = state.others.size() == hidden;
    for (std::size_t n = 0; same && n < hidden; ++n) {
        const TabItem& item = item_at(n);
        const SearchEntry& entry = state.others[n];
        same = entry.key == item.key && entry.icon == item.icon && entry.shortcut.empty() != item.unsaved &&
               same_text(entry.name, item.name);
    }
    if (same) return false;
    state.others.clear();
    state.others.reserve(hidden);
    for (std::size_t n = 0; n < hidden; ++n) {
        const TabItem& item = item_at(n);
        SearchEntry entry;
        entry.key = item.key;
        entry.name = item.name;
        entry.icon = item.icon;
        if (item.unsaved) entry.shortcut = "\xE2\x80\xA2";  // U+2022
        state.others.push_back(std::move(entry));
    }
    ++state.othersRevision;
    return true;
}

}  // namespace

TabsResult tabs(Ui& ui, std::string_view key, const TabsProps& props) {
    TabsResult out;
    const std::string id = ui.child_id(key);
    const std::string strip = id + "/strip";
    const std::string_view scope = props.tabScope.empty() ? std::string_view(strip) : props.tabScope;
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
    for (std::size_t n = 0; n < state.places.size(); ++n) {
        const std::string& shownKey = state.places[n].key;
        const int at = index_of(list, shownKey);
        if (at < 0 || !on) continue;
        const std::string& tab = state.places[n].id;
        const Response r = ui.response(tab);
        out.hovered = out.hovered || r.hovered;
        out.focused = out.focused || r.focused;
        if (r.clicked()) {
            selected = at;
            out.clicked = true;
        }
        if (r.doubleClicked) out.doubleClicked = shownKey;
        if (r.middle && list[std::size_t(at)].closable) out.closeRequested = shownKey;
        if (list[std::size_t(at)].closable && ui.response(state.slots[n].close).clicked())
            out.closeRequested = shownKey;
        if (r.context && props.menu) {
            out.menuAsked = shownKey;
            out.menuTarget = tab;
        }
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
        if (r.dragStarted && (props.reorderable || props.detachable)) state.dragging = shownKey;
        if (state.dragging == shownKey) {
            dragSeen = r.dragging || r.dragEnded || r.dragCancelled;
            const Rect self = ui.last_rect(tab);
            const float x = self.x + r.pointer.x * ui.scale();
            const float y = self.y + r.pointer.y * ui.scale();
            const Rect bar = ui.last_rect(id);
            const float slack = bar.h * 0.5f;  // a hand that strays a little is still moving it along the row
            const bool away =
                x < bar.x - slack || x > bar.x + bar.w + slack || y < bar.y - slack || y > bar.y + bar.h + slack;
            if (props.detachable && away && (r.dragging || r.dragEnded) && !r.dragCancelled) {
                out.draggedOut = shownKey;  // the host's from here on
                out.dragSource = tab;
                state.dragging.clear();
                continue;
            }
            if (!props.reorderable) {
                if (r.dragEnded || r.dragCancelled) state.dragging.clear();
                continue;
            }
            // Before the first tab whose middle is past the pointer; after the last one shown when none is.
            int before = -1, last = at;
            for (const TabPlace& other : state.places) {
                const int i = index_of(list, other.key);
                if (i < 0) continue;
                const Rect rect = ui.last_rect(other.id);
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
        if (count - fit > kMostInMenu)  // the search field is wider than the button
            fit = std::clamp(int((total - theme.size(Size::Field) - gap) / (least + gap)), 1, count);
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
    const bool searched = count - fit > kMostInMenu;
    // A row with less room than one tab's least: the tab takes what there is, never past the edge.
    const float beside = overflows && !searched ? theme.size(Size::Name) * 0.7f + theme.space(Space::X4) : 0.0f;
    const float leastHere = total > 0.0f && fit == 1 ? std::clamp(total - beside, 1.0f, least) : least;
    const Response moreButton = ui.response(id + "/more");
    bool wantsItems = state.moreOpen || moreButton.clicked() || !moreButton.input.empty();

    int first = std::clamp(state.first, 0, count - fit);
    const auto keep_in_sight = [&] {
        if (selected >= 0 && selected < first) first = selected;
        if (selected >= first + fit) first = selected - fit + 1;
    };
    // Only when another one is chosen, the chosen one moved or the room changed: else the window stays where it is.
    const bool follow = selected < 0 || list[std::size_t(selected)].key != state.selected ||
                        selected != state.selectedAt || int(state.places.size()) != fit;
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
    state.places.resize(std::size_t(fit));
    state.slots.resize(std::size_t(fit));
    const bool rescoped = state.scope != scope;
    if (rescoped) state.scope.assign(scope);
    for (int i = first; i < first + fit && !ui.full(); ++i) {
        const TabItem& item = list[std::size_t(i)];
        TabPlace& place = state.places[std::size_t(i - first)];
        SlotIds& ids = state.slots[std::size_t(i - first)];
        if (rescoped || ids.node.empty() || place.key != item.key) {
            place.key = item.key;
            place.id = tab_id(scope, item.key);
            ids.node = tab_key(item.key);
            ids.close = place.id + "/close";
        }
        place.rect = ui.last_rect(place.id);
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
        tab.input.drag = props.reorderable || props.detachable;
        tab.input.context = props.menu;
        tab.decor.skin = Skin::Tab;
        tab.decor.ring = true;
        tab.decor.lit = state.dropAt == i;  // it would go before this one
        tab.decor.fraction = state.dropAt == i + 1 && i == first + fit - 1 ? 1.0f : -1.0f;  // or after the last
        tab.layout.direction = Direction::Row;
        tab.layout.align = Align::Center;
        tab.layout.justify = Justify::Center;
        tab.layout.gap = Space::X6;
        tab.layout.paddingX = Space::X8;
        tab.layout.minWidth = leastHere;
        tab.layout.maxWidth = most;
        ui.open_rooted(scope, ids.node, tab);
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
    out.places = state.places;

    int picked = -1;  // among those that do not fit, in the list
    if (overflows && searched) {
        const std::string find = id + "/find";
        const Response field = ui.response(find);
        // The entries are looked at only while the field is in use.
        if (state.finding || field.focused || field.clicked() || !field.input.empty() || field.setValue)
            if (refresh_others(state, list, first, fit)) ui.note_work(state.others.size());
        SearchBoxProps more;
        more.name = Text("toolui.moreTabs"_k, Json{{"count", count - fit}});
        more.placeholder = more.name;
        more.entries = state.others;
        more.revision = state.othersRevision;
        more.enabled = props.enabled;
        more.reason = props.reason;
        more.layout.width = theme.size(Size::Field);
        more.layout.shrink = 0.0f;
        const SearchBoxResult found = search_box(ui, "find", more);
        state.finding = found.open;
        if (!found.chosen.empty()) picked = index_of(list, found.chosen);
        out.focused = out.focused || found.focused;
    } else if (overflows) {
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
        // The menu says the key of its item as it wrote it, which may be another one than the tab's.
        if (!menu.chosen.empty()) {
            const std::vector<std::string> keys = menus::sibling_keys(more.items, more.items.size());
            for (std::size_t n = 0; n < keys.size(); ++n)
                if (menus::escaped_key(keys[n]) == menu.chosen) picked = int(n) < first ? int(n) : int(n) + fit;
        }
        out.focused = out.focused || menu.focused;
        if (menu.open && !wantsItems) ui.invalidate();
    }
    if (!overflows || searched) state.moreOpen = false;
    if (!overflows || !searched) state.finding = false;
    ui.close();

    if (picked >= 0) {
        selected = picked;
        out.value = list[std::size_t(picked)].key;
        ui.invalidate();  // the tabs were declared without it
    }
    // The chosen one of this build is followed by the next one, which declares it when it is out of sight.
    if (selected >= 0 && (selected < first || selected >= first + fit)) ui.invalidate();
    state.first = first;
    state.selected =
        selected >= 0 && selected >= first && selected < first + fit ? list[std::size_t(selected)].key : std::string();
    state.selectedAt = selected;
    out.changed = selected != was;
    out.committed = out.changed;
    if (focusTo >= 0) ui.set_focus(tab_id(scope, list[std::size_t(focusTo)].key));
    return out;
}

// ---- From data ------------------------------------------------------------------------------------------------------

namespace {

struct DataTabs {
    DataSeen seen;
    std::vector<TabItem> items;
    std::vector<std::string> givenKeys;  // as the data last gave them
    std::string value, given;
    bool set = false;
};

// Puts the tabs in the order the user left them in: that of `order`, which holds the same keys.
void keep_order(std::vector<TabItem>& items, const std::vector<std::string>& order) {
    std::unordered_map<std::string_view, std::size_t> at;
    for (std::size_t i = 0; i < order.size(); ++i) at.emplace(order[i], i);
    std::stable_sort(items.begin(), items.end(),
                     [&](const TabItem& a, const TabItem& b) { return at.at(a.key) < at.at(b.key); });
}

void declare_tabs(DataNode& node) {
    DataTabs& held = node.ui.state_while_declared<DataTabs>(node.ui.child_id(node.key));
    const bool changed = node.changed(held.seen, "tabs");
    const int was = changed ? index_of(held.items, held.value) : -1;  // where the chosen one was
    if (changed) {
        std::vector<std::string> order;
        for (TabItem& item : held.items) order.push_back(std::move(item.key));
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
        std::vector<std::string> keys;
        for (const TabItem& item : held.items) keys.push_back(item.key);
        // The same tabs given again (a new revision of the tree, another language) keep the user's order.
        if (keys == held.givenKeys)
            keep_order(held.items, order);
        else
            held.givenKeys = std::move(keys);
    }
    const std::string given = widget::text_prop(node.props, "value");
    if (!held.set || given != held.given) {
        held.set = true;
        held.given = given;
        held.value = given.empty() && !held.items.empty() ? held.items.front().key : given;
    }
    // The chosen one left the data: the one now in its place, or the last.
    bool fell = false;
    if (changed && !held.items.empty() && index_of(held.items, held.value) < 0) {
        if (was >= 0) {
            held.value = held.items[std::min(std::size_t(was), held.items.size() - 1)].key;
            fell = true;
        } else if (given.empty()) {
            held.value = held.items.front().key;
        }
    }

    TabsProps props;
    props.name = node.name;
    props.tabs = held.items;
    props.value = held.value;
    props.reorderable = widget::bool_prop(node.props, "reorderable", false);
    props.detachable = widget::bool_prop(node.props, "detachable", false);
    props.menu = widget::bool_prop(node.props, "menu", false);
    widget::common_from_data(props, node);
    const std::string id = node.ui.child_id(node.key);
    const TabsResult result = tabs(node.ui, node.key, props);
    if (fell && !result.changed) node.ui.note_choice(id, held.value);
    if (result.changed) {
        held.value = result.value;
        node.ui.note_choice(id, result.value);
    }
    if (!result.closeRequested.empty()) node.ui.note_choice(id, Json{{"close", result.closeRequested}});
    if (!result.doubleClicked.empty()) node.ui.note_choice(id, Json{{"doubleClick", result.doubleClicked}});
    if (!result.menuAsked.empty())
        node.ui.note_choice(id, Json{{"menu", result.menuAsked}, {"source", result.menuTarget}});
    if (!result.draggedOut.empty())
        node.ui.note_choice(id, Json{{"dragOut", result.draggedOut}, {"source", result.dragSource}});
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
         {"reorderable", PropType::Bool, 0, 0, "", "false", "A drag or Shift and the arrows move them."},
         {"detachable", PropType::Bool, 0, 0, "", "false", "A tab dragged out of the row is told with \"dragOut\"."},
         {"menu", PropType::Bool, 0, 0, "", "false",
          "A right click, Shift+F10 or the menu key on a tab is told with \"menu\"."}},
        "A row of tabs; choosing tells \"choose\" with the id, closing with {\"close\": id}, moving with "
        "{\"move\": id, \"to\": index}, a double press with {\"doubleClick\": id}, a menu or a drag out with "
        "{\"menu\" or \"dragOut\": id, \"source\": the tab's node}.",
        declare_tabs));
}

}  // namespace fa::toolui
