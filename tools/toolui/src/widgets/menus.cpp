// Menus and context menus (fa/toolui/widgets/menus.h), made from the menu model.
#include "fa/toolui/widgets/menus.h"

#include <algorithm>
#include <cmath>
#include <memory>
#include <utility>

#include "widgets/overlay.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace {

using menus::Item;

// Deeper submenus do not open, and longer menus end with an error: a menu from data cannot fill the tree.
constexpr std::size_t kMaxMenuDepth = 8;
constexpr std::size_t kMaxMenuItems = 2000;
// How long the pointer rests on an item before its submenu opens, and how long one it was heading to stays while it has
// stopped on the way.
constexpr double kSubmenuDelay = 0.15;
constexpr double kAimSeconds = 0.3;

struct MenuState {
    std::vector<std::string> open;  // the keys of the items whose submenus are open, the top one first
    // Of a lazy menu that is open: what it built when it opened (null for one with `children`).
    std::vector<std::shared_ptr<const std::vector<Item>>> built;
    widget::TypeAhead typed;
    Vec2 pointer{-1.0f, -1.0f};  // of the last build, pixels
    std::uint64_t atOpen = 0;    // Ui::pointer_stirred() when it opened
    double aimedAt = -1.0e9;
    std::string before;  // where the keyboard was when it opened
    bool started = false;

    void cut(std::size_t depth) {
        if (open.size() > depth) open.resize(depth);
        if (built.size() > depth) built.resize(depth);
    }
};

// One open panel.
struct Level {
    const std::vector<Item>* items = nullptr;
    std::vector<std::string> keys;  // unique among their siblings
    std::string panel;              // ids
    std::string item(std::size_t i) const { return panel + "/list/" + menus::escaped_key(keys[i]); }
    int find(std::string_view key) const {
        for (std::size_t i = 0; i < keys.size(); ++i)
            if (keys[i] == key) return int(i);
        return -1;
    }
};

// The panels that are open now, the top one first. What no longer holds (its item went, or is off) is closed.
std::vector<Level> levels_of(const std::vector<Item>& root, const std::string& panel, MenuState& state) {
    std::vector<Level> levels;
    levels.push_back({&root, menus::sibling_keys(root, kMaxMenuItems), panel});
    for (std::size_t d = 0; d < state.open.size(); ++d) {
        const Level& up = levels.back();
        const int at = up.find(state.open[d]);
        const Item* item = at < 0 ? nullptr : &(*up.items)[std::size_t(at)];
        if (!item || !item->is_menu() || !item->is_enabled() || d + 1 >= kMaxMenuDepth) {
            state.cut(d);
            break;
        }
        if (state.built.size() <= d)
            state.built.push_back(item->lazyChildren ? std::make_shared<const std::vector<Item>>(item->lazyChildren())
                                                     : nullptr);
        const std::vector<Item>* items = state.built[d] ? state.built[d].get() : &item->children;
        std::string below = up.panel + "/sub:" + menus::escaped_key(state.open[d]);
        levels.push_back({items, menus::sibling_keys(*items, kMaxMenuItems), std::move(below)});
    }
    return levels;
}

bool selectable(const Item& item) { return !item.is_separator() && item.is_enabled(); }

int first_item(const Level& level, bool last) {
    const int count = int(level.keys.size());
    for (int n = 0; n < count; ++n) {
        const int i = last ? count - 1 - n : n;
        if (selectable((*level.items)[std::size_t(i)])) return i;
    }
    return -1;
}

// The next item whose label starts with what was typed, from the one in hand on.
int typed_item(const Level& level, std::string_view wanted, int from, bool again) {
    const int count = int(level.keys.size());
    if (wanted.empty() || count == 0) return -1;
    const int start = from < 0 ? 0 : (again ? from + 1 : from);
    for (int n = 0; n < count; ++n) {
        const int i = (start + n) % count;
        const Item& item = (*level.items)[std::size_t(i)];
        if (selectable(item) && (fold_for_search(item.label).starts_with(wanted) ||
                                  (!item.searchAlso.empty() && fold_for_search(item.searchAlso).starts_with(wanted))))
            return i;
    }
    return -1;
}

std::string shortcut_text(const Item& item, bool mac) {
    const std::string& written = item.shortcut_for(mac);
    const Shortcut keys = menus::menu_shortcut(written);
    return keys.empty() ? written : shortcut_label(keys, mac);
}

// ---- What the user did ------------------------------------------------------------------------------------------------

struct Outcome {
    bool close = false;
    std::string chosen;
    std::function<void()> action;
    std::string focus;  // the id that gets the keyboard once declared
    std::string reveal;
    int beside = 0;  // Left or Right with nothing to do here
};

void act(Ui& ui, const std::vector<Item>& items, const std::string& root, MenuState& state, Outcome& out) {
    std::vector<Level> levels = levels_of(items, root, state);
    const double now = ui.now();
    const Response top = ui.response(root);
    const Rect rect = ui.last_rect(root);
    const Vec2 pointer{rect.x + top.pointer.x * ui.scale(), rect.y + top.pointer.y * ui.scale()};
    const bool moved = std::abs(pointer.x - state.pointer.x) + std::abs(pointer.y - state.pointer.y) > 0.5f;
    const Vec2 from = state.pointer;
    state.pointer = pointer;
    // The pointer rules only once it has moved over the open menu, and until the next key.
    const bool pointing = ui.pointer_stirred() != 0 && ui.pointer_stirred() != state.atOpen;

    const auto opener = [&](std::size_t d) {  // the item that opened the panel at depth d
        const int at = levels[d - 1].find(state.open[d - 1]);
        return at < 0 ? levels[d - 1].panel : levels[d - 1].item(std::size_t(at));
    };
    // Back one panel: the keyboard goes to the item that opened it.
    const auto back = [&](std::size_t d) {
        out.focus = opener(d);
        state.cut(d - 1);
    };
    // Into the submenu of an item of depth d.
    const auto enter = [&](std::size_t d, std::size_t i, bool keyboard) {
        const Item& item = (*levels[d].items)[i];
        if (!item.is_menu() || !item.is_enabled() || d + 1 >= kMaxMenuDepth) return;
        const bool already = state.open.size() > d && state.open[d] == levels[d].keys[i];
        if (!already) {
            state.cut(d);
            state.open.push_back(levels[d].keys[i]);
        }
        if (keyboard) {
            const std::vector<Level> now_open = levels_of(items, root, state);
            if (now_open.size() > d + 1) {
                const int first = first_item(now_open[d + 1], false);
                if (first >= 0) out.focus = now_open[d + 1].item(std::size_t(first));
            }
        }
    };

    for (std::size_t d = levels.size(); d-- > 0;) {
        if (!ui.response(levels[d].panel).dismissed) continue;
        if (d == 0)
            out.close = true;
        else
            back(d);
        return;
    }

    for (std::size_t d = 0; d < levels.size(); ++d) {
        const Level& level = levels[d];
        const std::size_t open = state.open.size();
        std::string typed;
        int focused = -1, hovered = -1, left = -1;
        double hoveredFor = 0.0;
        const Response panel = ui.response(level.panel);
        for (const FieldInput& input : panel.input) {
            if (input.kind != FieldInput::Kind::Key) {
                typed += input.text;
                continue;
            }
            if (input.modifiers != 0) continue;
            const bool down = input.key == UiKey::Down || input.key == UiKey::Home;
            if (!down && input.key != UiKey::Up && input.key != UiKey::End) continue;
            const int to = first_item(level, !down);
            if (to >= 0) out.focus = out.reveal = level.item(std::size_t(to));
        }
        for (std::size_t i = 0; i < level.keys.size(); ++i) {
            const Item& item = (*level.items)[i];
            if (item.is_separator()) continue;
            const Response response = ui.response(level.item(i));
            if (response.focused) focused = int(i);
            if (response.hovered) {
                hovered = int(i);
                hoveredFor = response.hoveredFor;
            }
            if (response.focusGained && !response.hovered && d < open && state.open[d] != level.keys[i]) left = int(i);
            if (response.clicked() && item.is_enabled()) {
                if (item.is_menu()) {
                    enter(d, i, ui.focus_visible());
                } else {
                    for (std::size_t up = 0; up < d; ++up) out.chosen += menus::escaped_key(state.open[up]) + "/";
                    out.chosen += menus::escaped_key(level.keys[i]);
                    out.action = item.action;
                    out.close = true;
                }
                return;
            }
            for (const FieldInput& input : response.input) {
                if (input.kind != FieldInput::Kind::Key) {
                    typed += input.text;
                } else if (input.modifiers != 0) {
                    continue;
                } else if (input.key == UiKey::Right && item.is_menu()) {
                    enter(d, i, true);
                    return;
                } else if (input.key == UiKey::Left && d > 0) {
                    back(d);
                    return;
                } else if (input.key == UiKey::Right || input.key == UiKey::Left) {
                    out.beside = input.key == UiKey::Right ? 1 : -1;
                }
            }
        }
        if (!typed.empty()) {
            bool again = false;
            const std::string_view wanted = state.typed.add(typed, now, again);
            const int to = typed_item(level, wanted, focused, again);
            if (to >= 0) out.focus = out.reveal = level.item(std::size_t(to));
        }
        if (left >= 0) {  // the keyboard moved on: the submenu of another item closes
            state.cut(d);
            return;
        }
        if (hovered < 0 || !pointing) continue;

        const std::size_t i = std::size_t(hovered);
        const Item& item = (*level.items)[i];
        bool keep = false;
        if (d < state.open.size() && state.open[d] != level.keys[i]) {
            // Another item than the one whose submenu is open, unless the pointer is on its way to that submenu.
            if (moved && d + 1 < levels.size() && menu_heading_to(from, pointer, ui.last_rect(levels[d + 1].panel)))
                state.aimedAt = now;
            if (now - state.aimedAt < kAimSeconds) {
                ui.wake_in(kAimSeconds - (now - state.aimedAt) + 0.001);
                keep = true;
            } else {
                state.cut(d);
                levels.resize(d + 1);  // the items of a lazy submenu that closed are gone
            }
        }
        if (keep) return;
        if (moved) out.focus = item.is_enabled() ? level.item(i) : level.panel;
        if (state.open.size() == d && item.is_menu() && item.is_enabled()) {
            if (hoveredFor >= kSubmenuDelay)
                enter(d, i, false);
            else
                ui.wake_in(kSubmenuDelay - hoveredFor + 0.001);
            return;
        }
    }
}

// ---- What is declared -------------------------------------------------------------------------------------------------

void item_row(Ui& ui, const std::string& key, const Item& item, const std::string& id, bool lit, bool marks,
              bool submenus) {
    const Response response = ui.response(id);
    NodeDesc desc;
    desc.kind = "menuItem";
    desc.role = Role::MenuItem;
    desc.name = Text::literal(item.label);
    if (item.checked) desc.value = true;
    desc.enabled = item.is_enabled();
    if (!desc.enabled && !item.reason.empty()) desc.reason = Text::literal(item.reason);
    // A tooltip that is computed is computed only for the item in hand.
    if (!item.tooltipFn ? !item.tooltip.empty() : response.hovered || response.focused)
        desc.tooltip = Text::literal(item.tooltip_text());
    desc.input.click = desc.input.focus = desc.input.hover = desc.input.motion = true;
    desc.layout.direction = Direction::Row;
    desc.layout.align = Align::Center;
    desc.layout.gap = Space::X8;
    desc.layout.paddingX = Space::X8;
    desc.layout.height = ui.theme().size(Size::Control);
    desc.layout.shrink = 0.0f;
    desc.decor.skin = Skin::Choice;
    desc.decor.lit = lit;
    ui.open(key, desc);
    if (marks) widget::icon_cell(ui, "mark", item.checked ? std::optional<Icon>(Icon::Check) : item.icon);
    widget::text_cell(ui, "label", Text::literal(item.label), ColorRole::Text, 1.0f);
    if (const std::string keys = shortcut_text(item, ui.input_settings().mac); !keys.empty())
        widget::text_cell(ui, "keys", Text::literal(keys), ColorRole::TextDim);
    if (submenus)
        widget::icon_cell(ui, "more", item.is_menu() ? std::optional<Icon>(Icon::ChevronRight) : std::nullopt,
                          ColorRole::TextDim);
    ui.close();
}

void declare_level(Ui& ui, const std::vector<Level>& levels, std::size_t depth, std::string_view key,
                   const Overlay& where, const Text& name, const MenuState& state) {
    const Level& level = levels[depth];
    NodeDesc panel = widget::popup_desc("menu", Role::Menu, name, where);
    panel.input.modal = depth == 0;
    panel.input.dismiss = depth == 0 ? Dismiss::Swallow : Dismiss::Escape;
    panel.input.focus = panel.input.arrows = panel.input.motion = panel.input.hover = true;
    panel.layout.minWidth = ui.theme().size(Size::Field);
    ui.open(key, panel);

    NodeDesc list;
    list.kind = "menuList";
    list.layout.scroll = ScrollAxis::Y;
    list.layout.minHeight = 0.0f;
    list.input.group = FocusGroup::Vertical;
    // A panel that opens starts at its top, whatever it was scrolled to the last time.
    struct Opened {
        bool before = false;
    };
    const std::string listId = ui.child_id("list");
    Opened& since = ui.state_while_declared<Opened>(listId);
    if (!since.before) {
        since.before = true;
        ui.set_scroll(listId, {});
    }
    ui.open("list", list);
    bool marks = false, submenus = false;
    for (std::size_t i = 0; i < level.keys.size(); ++i) {
        const Item& item = (*level.items)[i];
        marks = marks || item.checked || item.icon.has_value();
        submenus = submenus || item.is_menu();
    }
    for (std::size_t i = 0; i < level.keys.size() && !ui.full(); ++i) {
        const Item& item = (*level.items)[i];
        if (item.is_separator()) {
            NodeDesc gap;
            gap.kind = "menuSeparator";
            gap.layout.paddingY = Space::X4;
            gap.layout.shrink = 0.0f;
            ui.open(level.keys[i], gap);
            NodeDesc line;
            line.kind = "separator";
            line.role = Role::Separator;
            line.layout.height = 1.0f;
            line.decor.skin = Skin::Separator;
            ui.leaf("line", line);
            ui.close();
            continue;
        }
        const bool opened = depth < state.open.size() && state.open[depth] == level.keys[i];
        item_row(ui, level.keys[i], item, level.item(i), opened, marks, submenus);
    }
    if (level.items->size() > kMaxMenuItems)
        ui.error("more", "a menu shows " + std::to_string(kMaxMenuItems) + " items at most",
                 "Group them into submenus, or use a drop-down, which searches in its list.");
    ui.close();  // the list

    if (depth + 1 < levels.size()) {
        const std::string& open = state.open[depth];
        const int at = level.find(open);
        Overlay side;
        side.anchor = level.item(std::size_t(at));
        side.side = Side::Right;
        const Text title = Text::literal((*level.items)[std::size_t(at)].label);
        declare_level(ui, levels, depth + 1, "sub:" + open, side, title, state);
    }
    ui.close();  // the panel
}

// The items of a tree from data (already checked), with their texts in the language of the window.
std::vector<Item> items_from(const Ui& ui, const Json& list) {
    std::vector<Item> out;
    out.reserve(list.size());
    const auto text = [&](const Json& value) {
        return value.is_string() ? value.get<std::string>() : ui.strings().resolve(Text::localized(value));
    };
    for (const Json& from : list) {
        if (from.is_string()) {
            out.push_back(menus::separator());
            continue;
        }
        Item item;
        for (const auto& field : from.items()) {
            const std::string& k = field.key();
            const Json& v = field.value();
            if (k == "id")
                item.key = v.get<std::string>();
            else if (k == "label")
                item.label = text(v);
            else if (k == "shortcut")
                item.shortcut = v.get<std::string>();
            else if (k == "icon")
                item.icon = icon_from_name(v.get<std::string>());
            else if (k == "enabled")
                item.enabled = v.get<bool>();
            else if (k == "checked")
                item.checked = v.get<bool>();
            else if (k == "reason")
                item.reason = text(v);
            else if (k == "tooltip")
                item.tooltip = text(v);
            else if (k == "items") {
                item.kind = Item::Kind::Menu;
                item.children = items_from(ui, v);
            }
        }
        out.push_back(std::move(item));
    }
    return out;
}

// The items of a menu button from data, made again only when what is written or the language changes.
struct DataItems {
    DataSeen seen;
    std::vector<Item> items;
};

MenuResult menu_button_of(Ui& ui, std::string_view key, const MenuButtonProps& props, const std::vector<Item>& items);

void declare_menu_button(DataNode& node) {
    MenuButtonProps props;
    widget::common_from_data(props, node);
    props.name = node.name;
    DataItems& held = node.ui.state_while_declared<DataItems>(node.ui.child_id(node.key));
    if (node.changed(held.seen, "items")) {
        const auto it = node.props.find("items");
        held.items = it != node.props.end() ? items_from(node.ui, *it) : std::vector<Item>{};
        node.ui.note_work(held.items.size());
    }
    if (const std::string icon = widget::text_prop(node.props, "icon"); !icon.empty())
        props.icon = icon_from_name(icon);
    const MenuResult result = menu_button_of(node.ui, node.key, props, held.items);
    if (!result.chosen.empty()) node.ui.note_choice(node.ui.child_id(node.key), result.chosen);
}

}  // namespace

namespace widget {

NodeDesc popup_desc(std::string_view kind, Role role, const Text& name, Overlay where) {
    NodeDesc desc;
    desc.kind = kind;
    desc.role = role;
    desc.name = name;
    desc.overlay = std::move(where);
    desc.input.modal = true;
    desc.layout.paddingX = desc.layout.paddingY = Space::X4;
    desc.layout.gap = Space::X4;
    desc.decor.skin = Skin::Popup;
    return desc;
}

void reveal(Ui& ui, std::string_view area, std::string_view item) {
    const Rect outer = ui.last_rect(area), inner = ui.last_rect(item);
    if (outer.h <= 0.0f || inner.h <= 0.0f) return;
    Vec2 offset = ui.scroll_offset(area);
    if (inner.y < outer.y)
        offset.y -= (outer.y - inner.y) / ui.scale();
    else if (inner.y + inner.h > outer.y + outer.h)
        offset.y += (inner.y + inner.h - outer.y - outer.h) / ui.scale();
    else
        return;
    ui.set_scroll(area, offset);
}

std::string_view TypeAhead::add(std::string_view text, double now, bool& again) {
    if (now - at > 1.0) typed.clear();
    at = now;
    const std::string more = fold_for_search(text);
    // One letter over and over goes round the rows that start with it.
    again = more.size() == 1 && (typed.empty() || typed == more);
    if (!(again && typed == more) && typed.size() < kMaxKeyBytes) typed += more;
    return typed;
}

void icon_cell(Ui& ui, std::string_view key, std::optional<Icon> icon, ColorRole ink) {
    NodeDesc desc;
    desc.kind = "icon";
    desc.layout.width = desc.layout.height = ui.theme().iconSize;
    desc.layout.shrink = 0.0f;
    desc.decor.icon = icon;
    desc.decor.ink = ink;
    ui.leaf(key, desc);
}

void text_cell(Ui& ui, std::string_view key, const Text& text, ColorRole ink, float grow) {
    NodeDesc desc;
    desc.kind = "text";
    desc.role = Role::Text;
    desc.text = text;
    desc.decor.ink = ink;
    desc.layout.grow = grow;
    ui.leaf(key, desc);
}

}  // namespace widget

std::string fold_for_search(std::string_view text) {
    // The accented letters of Latin-1 (U+00C0 to U+00FF, "C3 80" to "C3 BF" in UTF-8) as the letter under the accent.
    static constexpr char kPlain[] = "aaaaaaaceeeeiiiidnooooo*ouuuuy**aaaaaaaceeeeiiiidnooooo/ouuuuy*y";
    static_assert(sizeof(kPlain) == 65, "one letter for each of the 64 code points");
    std::string out;
    out.reserve(text.size());
    for (std::size_t i = 0; i < text.size(); ++i) {
        const unsigned char c = static_cast<unsigned char>(text[i]);
        if (c >= 'A' && c <= 'Z') {
            out += char(c - 'A' + 'a');
        } else if (c == 0xC3 && i + 1 < text.size()) {
            const unsigned char d = static_cast<unsigned char>(text[i + 1]);
            const char plain = d >= 0x80 && d <= 0xBF ? kPlain[d - 0x80] : '*';
            if (plain == '*' || plain == '/') {
                out += text[i];
                out += text[i + 1];
            } else {
                out += plain;
            }
            ++i;
        } else {
            out += text[i];
        }
    }
    return out;
}

bool menu_heading_to(Vec2 from, Vec2 to, const Rect& submenu) {
    if (submenu.w <= 0.0f || submenu.h <= 0.0f || from.x < 0.0f) return false;
    const float edge = submenu.x >= from.x ? submenu.x : submenu.x + submenu.w;
    const Vec2 a = from, b{edge, submenu.y}, c{edge, submenu.y + submenu.h};
    const auto side = [&](Vec2 p, Vec2 q) { return (q.x - p.x) * (to.y - p.y) - (q.y - p.y) * (to.x - p.x); };
    const float ab = side(a, b), bc = side(b, c), ca = side(c, a);
    const bool anyNegative = ab < 0.0f || bc < 0.0f || ca < 0.0f;
    const bool anyPositive = ab > 0.0f || bc > 0.0f || ca > 0.0f;
    // A pointer that stands on the edge, or has not moved, is not on its way.
    return !(anyNegative && anyPositive) && (to.x != from.x) && ((to.x > from.x) == (edge > from.x));
}

namespace {

// popup_menu over items that whoever calls keeps: they are not copied.
MenuResult popup_of(Ui& ui, std::string_view key, const std::vector<Item>& items, const Text& name,
                    const Overlay& where, bool keyboard) {
    MenuResult out;
    const std::string root = ui.child_id(key);
    MenuState& state = ui.state_while_declared<MenuState>(root);
    Outcome outcome;
    if (!state.started) {
        state.started = true;
        state.before = ui.focus();
        state.atOpen = ui.pointer_stirred();
        if (keyboard) {
            const std::vector<Level> levels = levels_of(items, root, state);
            const int first = first_item(levels[0], false);
            if (first >= 0) outcome.focus = levels[0].item(std::size_t(first));
        }
    } else {
        act(ui, items, root, state, outcome);
    }
    out.beside = outcome.beside;
    if (outcome.close) {
        out.closed = true;
        out.chosen = std::move(outcome.chosen);
        ui.set_focus(state.before);
        if (outcome.action) outcome.action();
        ui.invalidate();
        return out;
    }

    const std::vector<Level> levels = levels_of(items, root, state);
    declare_level(ui, levels, 0, key, where, name, state);
    if (!outcome.focus.empty()) ui.set_focus(outcome.focus);
    if (!outcome.reveal.empty())  // in the list of its own panel
        widget::reveal(ui, std::string_view(outcome.reveal).substr(0, outcome.reveal.rfind('/')), outcome.reveal);
    const Response response = ui.response(root);
    out.open = true;
    out.hovered = response.hovered;
    out.focused = response.focused;
    return out;
}

MenuResult menu_button_of(Ui& ui, std::string_view key, const MenuButtonProps& props, const std::vector<Item>& items) {
    struct State {
        bool open = false, keyboard = false;
    };
    const std::string id = ui.child_id(key);
    const Response response = ui.response(id);
    State& state = ui.state_while_declared<State>(id);
    if (response.clicked()) {
        state.open = true;
        state.keyboard = ui.focus_visible();
    }
    for (const FieldInput& input : response.input)
        if (input.kind == FieldInput::Kind::Key && input.key == UiKey::Down && input.modifiers == 0)
            state.open = state.keyboard = true;
    if (!props.enabled || !props.shown) state.open = false;

    NodeDesc desc;
    desc.kind = "menuButton";
    desc.role = Role::Button;
    desc.name = props.name;
    desc.input.click = desc.input.focus = desc.input.hover = true;
    desc.layout.direction = Direction::Row;
    desc.layout.align = Align::Center;
    desc.layout.justify = Justify::Center;
    desc.layout.gap = Space::X6;
    desc.layout.paddingX = Space::X8;
    desc.layout.height = ui.theme().size(Size::Control);
    desc.decor.skin = Skin::Button;
    desc.decor.ring = true;
    widget::apply_common(desc, props);
    desc.value = state.open;
    ui.open(key, desc);
    if (props.icon) widget::icon_cell(ui, "icon", props.icon);
    widget::text_cell(ui, "text", props.name);
    widget::icon_cell(ui, "chevron", Icon::ChevronDown, ColorRole::TextDim);
    ui.close();

    MenuResult out;
    if (state.open) {
        Overlay where;
        where.anchor = id;
        where.offset = Space::X2;
        out = popup_of(ui, std::string(key) + ".menu", items, props.name, where, state.keyboard);
        if (out.closed) state.open = false;
    }
    widget::note_response(out, response);
    out.open = state.open;
    return out;
}

}  // namespace

MenuResult popup_menu(Ui& ui, std::string_view key, const PopupMenuProps& props) {
    return popup_of(ui, key, props.items, props.name, props.where, props.keyboard);
}

MenuResult menu_button(Ui& ui, std::string_view key, const MenuButtonProps& props) {
    return menu_button_of(ui, key, props, props.items);
}

MenuResult context_menu(Ui& ui, std::string_view key, const ContextMenuProps& props) {
    struct State {
        bool open = false, keyboard = false;
        std::optional<Rect> at;
    };
    const Response target = ui.response(props.target);
    State& state = ui.state_while_declared<State>(ui.child_id(key));
    if (target.context) {
        state = State{};
        state.open = true;
        state.keyboard = ui.focus_visible();
        if (!state.keyboard) {
            const Rect rect = ui.last_rect(props.target);
            state.at = Rect{rect.x + target.pointer.x * ui.scale(), rect.y + target.pointer.y * ui.scale(), 0.0f, 0.0f};
        }
    }
    const Node* owner = ui.find(props.target);
    if (!owner || !owner->shown || !owner->enabled) state.open = false;
    MenuResult out;
    if (!state.open) return out;
    PopupMenuProps menu;
    menu.name = props.name;
    menu.items = props.items;
    menu.where.anchor = props.target;
    menu.where.rect = state.at;
    menu.keyboard = state.keyboard;
    out = popup_menu(ui, key, menu);
    if (out.closed) state.open = false;
    return out;
}

void register_menus_kinds(KindTable& table) {
    table.add(widget::widget_kind(
        "menuButton", Role::Button, false,
        {{"items", PropType::MenuItems, 0, 0, "", "",
          "What the menu holds: items with an id and a label, \"-\" for a line, \"items\" for a submenu."},
         {"icon", PropType::Icon, 0, 0, "", "", "An icon before the name."}},
        "A button that opens a menu; choosing tells \"choose\" with the ids from the top one, \"file/export\".",
        declare_menu_button));
    widget::register_drop_down_kind(table);
}

}  // namespace fa::toolui
