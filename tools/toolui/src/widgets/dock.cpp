// The docked panels (fa/toolui/widgets/dock.h). The tree of the layout is declared with the sizes solve_dock() gives;
// tabs, bodies and handles have ids that do not say where they stand, so what they remember moves with them.
#include "fa/toolui/widgets/dock.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <utility>

#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace {

constexpr float kStep = 8.0f;                  // what an arrow moves a splitter by, logical units
constexpr float kDotSize = 6.0f;               // the mark of unsaved work
constexpr float kDockEdge = 16.0f;             // from the edge of the dock: a drop there takes the whole side
constexpr float kSideZone = 0.25f;             // of a group's width or height: a drop there splits it
constexpr std::string_view kDrag = "dockTab";  // fa/toolui/tool_windows.h: kDockDrag

// A panel declared by the last build.
struct Held {
    std::string panel, file, key;
    std::uint32_t group = 0;
    bool front = false;
};

struct DockState {
    std::vector<Held> tabs;           // of every group shown, in the order of the screen
    std::vector<std::string> bodies;  // the keys of the panels whose body was declared
    std::string dragging, menuFor;    // keys of tabs
    std::vector<std::string> handles;
    std::uint32_t split = 0;  // of the splitter being dragged
    std::size_t handle = 0;
    int startA = 0;
};

// The key of a panel's tab and body. "/" cannot be in a registered panel's id, and a file is told by its hash.
std::string body_key(std::string_view panel, std::string_view file) {
    if (file.empty()) return std::string(panel);
    return std::string(panel.substr(0, kMaxPanelIdBytes - 9)) + "@" + sha1_hex(file).substr(0, 8);
}

// A panel of this window is alone over it.
bool alone_here(const DockLayout& layout, std::uint32_t window) {
    const auto& alone = layout.maximized();
    return alone && layout.window_of(alone->panel, alone->file) == window;
}

// The panel `step` places from this one in its group, round both ends; only the ones the registry knows.
std::optional<PanelTab> neighbour(const DockLayout& layout, const PanelRegistry& panels, std::string_view panel,
                                  std::string_view file, int step) {
    const DockNode* node = layout.group_of(panel, file);
    if (!node) return std::nullopt;
    std::vector<const PanelTab*> known;
    int now = -1;
    for (const PanelTab& tab : node->tabs) {
        if (!panels.find(tab.panel)) continue;
        if (tab.is(panel, file)) now = int(known.size());
        known.push_back(&tab);
    }
    const int n = int(known.size());
    if (n < 2 || now < 0) return std::nullopt;
    const int next = ((now + step) % n + n) % n;
    return *known[std::size_t(next)];
}

std::string title_of(const Ui& ui, const DockProps& props, const PanelDef& def, const PanelTab& tab) {
    if (props.title) {
        std::string said = props.title(tab);
        if (!said.empty()) return said;
    }
    if (tab.file.empty()) return ui.strings().resolve(def.name);
    const std::size_t at = tab.file.find_last_of("/\\");
    return at == std::string::npos ? tab.file : tab.file.substr(at + 1);
}

const DockShown* shown_of(const DockShown& shown, std::uint32_t group) {
    if (shown.kind == DockNode::Kind::Group) return shown.id == group ? &shown : nullptr;
    for (const DockShown& child : shown.children)
        if (const DockShown* found = shown_of(child, group)) return found;
    return nullptr;
}

const DockShown* shown_at(const DockShown& shown, int x, int y) {
    const DockRect& r = shown.rect;
    if (x < r.x || y < r.y || x >= r.x + r.width || y >= r.y + r.height) return nullptr;
    if (shown.kind == DockNode::Kind::Group) return &shown;
    for (const DockShown& child : shown.children)
        if (const DockShown* found = shown_at(child, x, y)) return found;
    return nullptr;
}

void splits_of(const DockShown& shown, std::vector<const DockShown*>& out) {
    if (shown.kind == DockNode::Kind::Group) return;
    out.push_back(&shown);
    for (const DockShown& child : shown.children) splits_of(child, out);
}

std::string handle_key(std::uint32_t split, std::size_t before) {
    return std::to_string(split) + "-" + std::to_string(before);
}

// One pass of declaring the tree.
struct Declare {
    Ui& ui;
    DockLayout& layout;
    const PanelRegistry& panels;
    const DockProps& props;
    DockState& state;
    DockResult& out;
    const std::string &tabScope, &panelScope, &handleScope;
    DockMetrics metrics;
    std::uint64_t revision = 0;
    bool stale = false;  // a body changed the layout: the rest of what `shown` points at is gone
    std::string nameDragged;

    float logical(int pixels) const { return float(pixels) / metrics.scale; }

    void node(const DockShown& shown) {
        if (stale) return;
        if (shown.kind == DockNode::Kind::Group)
            group(shown);
        else
            split(shown);
    }

    void sized(NodeDesc& desc, int width, int height) const {
        desc.layout.width = logical(width);
        desc.layout.height = logical(height);
        desc.layout.minWidth = desc.layout.minHeight = 0.0f;
        desc.layout.shrink = 0.0f;
    }

    void split(const DockShown& shown) {
        const bool row = shown.kind == DockNode::Kind::Row;
        NodeDesc desc;
        desc.kind = "dockSplit";
        desc.layout.direction = row ? Direction::Row : Direction::Column;
        sized(desc, shown.rect.width, shown.rect.height);
        ui.open("s" + std::to_string(shown.id), desc);
        for (std::size_t i = 0; i < shown.children.size() && !stale; ++i) {
            node(shown.children[i]);
            if (stale || i + 1 >= shown.children.size()) continue;
            const DockShown& first = shown.children[i];
            NodeDesc handle;
            handle.kind = "splitterHandle";
            handle.role = Role::Splitter;
            handle.name = "toolui.splitter"_k;
            handle.value = std::round(logical(row ? first.rect.width : first.rect.height));
            sized(handle, row ? metrics.handle : shown.rect.width, row ? shown.rect.height : metrics.handle);
            handle.input.drag = handle.input.click = handle.input.focus = handle.input.arrows = true;
            handle.input.hover = handle.input.set = true;
            handle.decor.skin = Skin::Splitter;
            handle.decor.ring = true;
            const std::string key = handle_key(shown.id, i);
            ui.open_rooted(handleScope, key, handle);
            ui.close();
            state.handles.push_back(key);
        }
        ui.close();
    }

    void tab(const PanelTab& open, const PanelDef& def, std::uint32_t group, bool chosen) {
        const std::string key = body_key(open.panel, open.file);
        const std::string name = title_of(ui, props, def, open);
        NodeDesc desc;
        desc.kind = "tab";
        desc.role = Role::Tab;
        desc.name = literal_text(name);
        desc.value = chosen;
        desc.selected = chosen;
        desc.input.click = desc.input.focus = desc.input.arrows = desc.input.hover = desc.input.context = true;
        desc.input.drag = !def.permanent;
        desc.decor.skin = Skin::Segment;
        desc.decor.ring = true;
        desc.layout.direction = Direction::Row;
        desc.layout.align = Align::Center;
        desc.layout.justify = Justify::Center;
        desc.layout.gap = Space::X6;
        desc.layout.paddingX = Space::X8;
        desc.layout.minWidth = 0.0f;
        desc.layout.maxWidth = ui.theme().size(Size::Field);
        ui.open_rooted(tabScope, key, desc);
        const ColorRole ink = chosen ? ColorRole::OnSelected : ColorRole::TextDim;
        if (props.unsaved && props.unsaved(open)) {
            NodeDesc dot;
            dot.kind = "unsavedMark";
            dot.role = Role::Text;
            dot.name = "toolui.dock.unsaved"_k;
            dot.decor.skin = Skin::Mark;
            dot.layout.width = dot.layout.height = kDotSize;
            dot.layout.shrink = 0.0f;
            ui.leaf("unsaved", dot);
        }
        NodeDesc icon;
        icon.kind = "icon";
        icon.layout.width = icon.layout.height = ui.theme().iconSize;
        icon.layout.shrink = 0.0f;
        icon.decor.icon = def.icon;
        icon.decor.ink = ink;
        ui.leaf("icon", icon);
        NodeDesc text;
        text.kind = "text";
        text.text = literal_text(name);
        text.decor.ink = ink;
        text.decor.tip = true;
        text.layout.minWidth = 0.0f;
        ui.leaf("text", text);
        if (!def.permanent) {
            NodeDesc close;
            close.kind = "button";
            close.role = Role::Button;
            close.name = "toolui.close"_k;
            close.tooltip = "toolui.close"_k;
            close.input.click = close.input.hover = true;  // no stop of the keyboard: Delete on the tab closes it
            close.decor.skin = Skin::Quiet;
            close.decor.icon = Icon::Close;
            close.decor.ink = ink;
            close.layout.width = close.layout.height = ui.theme().size(Size::Box) + ui.theme().space(Space::X2);
            close.layout.shrink = 0.0f;
            ui.leaf("close", close);
        }
        ui.close();
        state.tabs.push_back({open.panel, open.file, key, group, chosen});
    }

    void group(const DockShown& shown) {
        const int count = int(shown.tabs.size());
        const int active = count ? std::clamp(shown.active, 0, count - 1) : 0;
        const PanelDef* front = count ? panels.find(shown.tabs[std::size_t(active)]->panel) : nullptr;

        NodeDesc desc;
        desc.kind = "dockGroup";
        desc.role = Role::Group;
        desc.name = front ? front->name : Text("toolui.dock.panels"_k);
        desc.decor.skin = Skin::Panel;
        sized(desc, shown.rect.width, shown.rect.height);
        ui.open("g" + std::to_string(shown.id), desc);
        if (!count) {
            ui.close();
            return;
        }
        strip(shown, active);
        if (stale) {
            ui.close();
            return;
        }

        const PanelTab copy = *shown.tabs[std::size_t(active)];  // the body may change the layout
        if (front) {
            const int height = std::max(0, shown.rect.height - metrics.strip);
            NodeDesc body;
            body.kind = "dockPanel";
            body.role = Role::Panel;
            body.name = literal_text(title_of(ui, props, *front, copy));
            body.value = Json{{"panel", copy.panel}, {"maximized", alone_here(layout, props.window)}};
            if (!copy.file.empty()) body.value["file"] = copy.file;
            sized(body, shown.rect.width, height);
            if (front->scrolls) {
                body.layout.scroll = ScrollAxis::Y;
                body.layout.paddingX = body.layout.paddingY = Space::X8;
            }
            const std::string key = body_key(copy.panel, copy.file);
            state.bodies.push_back(key);
            ui.open_rooted(panelScope, key, body);
            if (props.body) props.body(copy);
            ui.close();
            stale = stale || layout.revision() != revision;
        }
        ui.close();
    }

    // The button of the tabs that do not fit, and its menu, made only while it is open.
    void rest(const DockShown& shown, int first, int fit) {
        const int count = int(shown.tabs.size());
        const std::string id = ui.child_id("more");
        bool& open = ui.state_while_declared<bool>(id);
        if (ui.response(id).clicked()) open = true;
        NodeDesc more;
        more.kind = "button";
        more.role = Role::Button;
        more.name = Text("toolui.dock.more"_k, Json{{"count", count - fit}});
        more.tooltip = more.name;
        more.value = open;
        more.input.click = more.input.focus = more.input.hover = true;
        more.text = literal_text("+" + std::to_string(count - fit));
        more.decor.skin = Skin::Quiet;
        more.decor.ring = true;
        more.layout.paddingX = Space::X8;
        more.layout.shrink = 0.0f;
        ui.leaf("more", more);
        if (!open) return;

        PopupMenuProps menu;
        menu.name = "toolui.dock.panels"_k;
        menu.where.anchor = id;
        menu.where.offset = Space::X2;
        menu.keyboard = ui.focus_visible();
        for (int i = 0; i < count; ++i) {
            if (i >= first && i < first + fit) continue;
            const PanelTab& hidden = *shown.tabs[std::size_t(i)];
            const PanelDef* def = panels.find(hidden.panel);
            if (!def) continue;
            menus::Item entry;
            entry.key = body_key(hidden.panel, hidden.file);
            entry.label = title_of(ui, props, *def, hidden);
            entry.icon = def->icon;
            menu.items.push_back(std::move(entry));
        }
        const MenuResult result = popup_menu(ui, "more.menu", menu);
        if (result.closed) open = false;
        for (const PanelTab* hidden : shown.tabs) {
            if (result.chosen.empty() || body_key(hidden->panel, hidden->file) != result.chosen) continue;
            const std::string panel = hidden->panel, file = hidden->file;  // `hidden` goes with the change
            layout.activate(panel, file);
            stale = out.clicked = true;
            break;
        }
    }

    // Only the tabs that fit, with the one in front among them; the rest in a menu. The one function to point at the
    // tabs widget when it can drag a tab out of its row.
    void strip(const DockShown& shown, int active) {
        const int count = int(shown.tabs.size());
        const Theme& theme = ui.theme();
        const float least = theme.size(Size::Name) * 0.6f;
        const float gap = theme.space(Space::X2);
        const float total = logical(shown.rect.width) - 2.0f * gap;
        int fit = count;
        if (float(count) * (least + gap) - gap > total)
            fit = std::clamp(int((total - theme.size(Size::Name) * 0.5f) / (least + gap)), 1, count);
        const int first = std::clamp(active - fit + 1, 0, count - fit);

        NodeDesc row;
        row.kind = "tabStrip";
        row.role = Role::TabList;
        row.name = "toolui.dock.panels"_k;
        row.layout.direction = Direction::Row;
        row.layout.gap = Space::X2;
        row.layout.align = Align::Stretch;
        row.layout.paddingX = row.layout.paddingY = Space::X2;
        sized(row, shown.rect.width, metrics.strip);
        row.input.group = FocusGroup::Horizontal;
        row.input.groupAtSelected = true;
        ui.open("strip", row);
        for (int i = first; i < first + fit && !ui.full(); ++i) {
            const PanelTab& open = *shown.tabs[std::size_t(i)];
            if (const PanelDef* def = panels.find(open.panel)) tab(open, *def, shown.id, i == active);
        }
        if (fit < count) rest(shown, first, fit);
        ui.close();
    }
};

// Where what is dragged would go, from a point of the dock.
std::optional<DockTarget> target_at(const DockShown& shown, const DockState& state, const Ui& ui,
                                    const std::string& tabScope, const Rect& dock, const DockMetrics& m, int x, int y) {
    const int edge = px(kDockEdge, m.scale);
    if (x < edge) return DockTarget{0, DockZone::Left};
    if (x >= m.width - edge) return DockTarget{0, DockZone::Right};
    if (y >= m.height - edge) return DockTarget{0, DockZone::Bottom};
    const DockShown* over = shown_at(shown, x, y);
    if (!over) return std::nullopt;  // on a splitter
    const DockRect& r = over->rect;
    if (y < r.y + m.strip) {
        // Before the first tab whose middle is past the pointer.
        int index = 0;
        for (const Held& held : state.tabs) {
            if (held.group != over->id) continue;
            const Rect rect = ui.last_rect(tabScope + "/" + held.key);
            if (float(x) + dock.x < rect.x + rect.w * 0.5f) return DockTarget{over->id, DockZone::Into, index};
            ++index;
        }
        return DockTarget{over->id, DockZone::Into, -1};
    }
    const float fx = float(x - r.x) / float(std::max(r.width, 1));
    const float fy = float(y - r.y - m.strip) / float(std::max(r.height - m.strip, 1));
    const float nearest = std::min({fx, 1.0f - fx, fy, 1.0f - fy});
    if (nearest >= kSideZone) return DockTarget{over->id, DockZone::Into, -1};
    if (nearest == fx) return DockTarget{over->id, DockZone::Left};
    if (nearest == 1.0f - fx) return DockTarget{over->id, DockZone::Right};
    if (nearest == fy) return DockTarget{over->id, DockZone::Top};
    return DockTarget{over->id, DockZone::Bottom};
}

menus::Item menu_entry(const Ui& ui, const char* key, const Text& label, bool enabled) {
    menus::Item out;
    out.key = key;
    out.label = ui.strings().resolve(label);
    out.enabled = enabled;
    return out;
}

}  // namespace

DockResult dock(Ui& ui, std::string_view key, DockLayout& layout, const PanelRegistry& panels, const DockProps& props) {
    DockResult out;
    const std::string id = ui.child_id(key);
    if (id.empty()) return out;
    ui.keep(id);
    DockState& state = ui.state<DockState>(id);
    const std::uint64_t before = layout.revision();
    const std::string tabScope = id + "/tab", panelScope = id + "/panel", handleScope = id + "/handle";
    const bool on = props.enabled && props.shown;
    std::string focusTab;  // the key of the tab that gets the keyboard

    const auto close = [&](const std::string& panel, const std::string& file, std::uint32_t group) {
        const DockClose result = layout.close(panels, panel, file);
        if (result == DockClose::Refused) out.refused = PanelTab{panel, file};
        if (result != DockClose::Closed) return;
        // The keyboard stays in the group, on the panel now in front.
        if (const DockNode* node = layout.node(group); node && !node->tabs.empty()) {
            const PanelTab& next = node->tabs[std::size_t(std::clamp(node->active, 0, int(node->tabs.size()) - 1))];
            focusTab = body_key(next.panel, next.file);
        }
    };
    const auto toggle = [&](const std::string& panel, const std::string& file) {
        if (alone_here(layout, props.window))
            layout.restore();
        else
            layout.maximize(panel, file);
        ui.invalidate();
    };

    // ---- What was done to the tabs on screen ----------------------------------------------------------------------
    int focused = -1;  // in state.tabs: the panel the keyboard is in
    for (std::size_t i = 0; i < state.tabs.size(); ++i) {
        const Held& held = state.tabs[i];
        const std::string tab = tabScope + "/" + held.key;
        const std::string body = panelScope + "/" + held.key;
        const std::string_view at = ui.focus();
        if (at == tab || at == body || (at.size() > body.size() && at.starts_with(body) && at[body.size()] == '/'))
            focused = int(i);
        if (!on || !layout.contains(held.panel, held.file)) continue;
        const Response r = ui.response(tab);
        out.hovered = out.hovered || r.hovered;
        bool closing = r.middle || ui.response(tab + "/close").clicked();
        if (r.doubleClicked) {
            layout.activate(held.panel, held.file);
            toggle(held.panel, held.file);
        } else if (r.clicked()) {
            layout.activate(held.panel, held.file);
            out.clicked = true;
        }
        for (const FieldInput& input : r.input) {
            if (input.kind != FieldInput::Kind::Key || input.modifiers != 0) continue;
            if (input.key == UiKey::Delete && !input.repeat) closing = true;
            std::optional<PanelTab> next;
            if (input.key == UiKey::Left) next = neighbour(layout, panels, held.panel, held.file, -1);
            if (input.key == UiKey::Right) next = neighbour(layout, panels, held.panel, held.file, 1);
            if (input.key == UiKey::Home || input.key == UiKey::End)
                if (const DockNode* node = layout.group_of(held.panel, held.file)) {
                    const int step = input.key == UiKey::Home ? 1 : -1;
                    int i2 = input.key == UiKey::Home ? 0 : int(node->tabs.size()) - 1;
                    for (; i2 >= 0 && i2 < int(node->tabs.size()); i2 += step) {
                        if (!panels.find(node->tabs[std::size_t(i2)].panel)) continue;
                        next = node->tabs[std::size_t(i2)];
                        break;
                    }
                }
            if (!next) continue;
            layout.activate(next->panel, next->file);
            focusTab = body_key(next->panel, next->file);
        }
        if (r.context) state.menuFor = held.key;
        if (r.dragStarted) {
            if (const PanelDef* def = panels.find(held.panel); def && !def->permanent) {
                state.dragging = held.key;
                DragData data;
                data.kind = kDrag;
                data.data = Json{{"panel", held.panel}, {"file", held.file}};
                data.label = title_of(ui, props, *def, PanelTab{held.panel, held.file});
                data.icon = def->icon;
                ui.start_drag(tab, std::move(data));
            }
        }
        if (closing) close(held.panel, held.file, held.group);
    }

    // ---- The keys that go from panel to panel ---------------------------------------------------------------------
    const struct {
        const char* key;
        Shortcut shortcut;
        int groups, within;
    } kKeys[] = {
        {"~nextGroup", {UiKey::F6, false, 0}, 1, 0},
        {"~previousGroup", {UiKey::F6, false, mods::kShift}, -1, 0},
        {"~nextPanel", {UiKey::Tab, false, mods::kCtrl}, 0, 1},
        {"~previousPanel", {UiKey::Tab, false, std::uint8_t(mods::kCtrl | mods::kShift)}, 0, -1},
    };
    for (const auto& shortcut : kKeys) {
        if (!on || !ui.response(id + "/" + shortcut.key).clicked() || state.tabs.empty()) continue;
        std::vector<int> fronts;
        int mine = -1;
        for (std::size_t i = 0; i < state.tabs.size(); ++i) {
            if (!state.tabs[i].front) continue;
            if (focused >= 0 && state.tabs[i].group == state.tabs[std::size_t(focused)].group)
                mine = int(fronts.size());
            fronts.push_back(int(i));
        }
        if (fronts.empty()) continue;
        const int groups = int(fronts.size());
        if (shortcut.groups != 0) {
            const int next = mine < 0 ? 0 : (mine + shortcut.groups + groups) % groups;
            focusTab = state.tabs[std::size_t(fronts[std::size_t(next)])].key;
            continue;
        }
        const Held& here = state.tabs[std::size_t(fronts[std::size_t(std::max(mine, 0))])];
        if (const auto next = neighbour(layout, panels, here.panel, here.file, shortcut.within)) {
            layout.activate(next->panel, next->file);
            focusTab = body_key(next->panel, next->file);
        }
    }

    // ---- The splitters --------------------------------------------------------------------------------------------
    const Rect rect = ui.last_rect(id);
    DockMetrics metrics;
    metrics.width = int(rect.w);
    metrics.height = int(rect.h);
    metrics.scale = std::max(ui.scale(), 0.01f);
    metrics.handle = px(ui.theme().size(Size::Grip), metrics.scale);
    metrics.strip = px(ui.theme().size(Size::Control) + ui.theme().space(Space::X4), metrics.scale);
    DockShown shown = solve_dock(layout, panels, metrics, props.window);
    std::vector<const DockShown*> splits;
    splits_of(shown, splits);
    std::vector<std::pair<std::uint32_t, float>> sizes;
    for (const DockShown* split : splits) {
        if (!on || !sizes.empty()) break;  // one at a time
        const bool row = split->kind == DockNode::Kind::Row;
        for (std::size_t i = 0; i + 1 < split->children.size() && sizes.empty(); ++i) {
            const Response r = ui.response(handleScope + "/" + handle_key(split->id, i));
            const DockRect& first = split->children[i].rect;
            const int length = row ? first.width : first.height;
            if (r.dragStarted) {
                state.split = split->id;
                state.handle = i;
                state.startA = length;
            }
            const bool mine = state.split == split->id && state.handle == i;
            int delta = 0;
            bool moved = false;
            if (mine && (r.dragging || r.dragEnded)) {
                const float total = (row ? r.dragTotal.x : r.dragTotal.y) * metrics.scale;
                delta = state.startA + int(std::lround(total)) - length;
                moved = true;
            }
            if (mine && r.dragCancelled) {
                delta = state.startA - length;
                moved = true;
                out.cancelled = true;
            }
            for (const FieldInput& input : r.input) {
                if (input.kind != FieldInput::Kind::Key || input.modifiers != 0) continue;
                const int step = px(kStep, metrics.scale);
                if (input.key == (row ? UiKey::Left : UiKey::Up))
                    delta -= step;
                else if (input.key == (row ? UiKey::Right : UiKey::Down))
                    delta += step;
                else if (input.key == UiKey::Home)
                    delta = -(1 << 20);
                else if (input.key == UiKey::End)
                    delta = 1 << 20;
                else
                    continue;
                moved = true;
            }
            if (r.setValue && r.setValue->is_number()) {
                const double wanted = std::clamp(r.setValue->get<double>(), 0.0, 1.0e5) * double(metrics.scale);
                delta = int(std::lround(wanted)) - length;
                moved = true;
            }
            if (r.doubleClicked) {
                // Back to the sizes they ask for by themselves.
                sizes = {{split->children[i].slot, 0.0f}, {split->children[i + 1].slot, 0.0f}};
            } else if (moved) {
                const std::pair<int, int> lengths = move_handle(*split, i, delta);
                if (lengths.first != length) sizes = handle_sizes(*split, i, lengths, metrics.scale);
            }
        }
    }
    if (!sizes.empty() && layout.set_sizes(sizes))
        shown = solve_dock(layout, panels, metrics, props.window);
    else if (layout.revision() != before)
        shown = solve_dock(layout, panels, metrics, props.window);

    // ---- The tree -------------------------------------------------------------------------------------------------
    NodeDesc root;
    root.kind = "dock";
    root.role = Role::Group;
    root.name = props.name.empty() ? Text("toolui.dock.panels"_k) : props.name;
    root.layout.grow = 1.0f;
    root.layout.minWidth = root.layout.minHeight = 0.0f;
    // Its size never comes from what is in it, which comes from its size.
    (ui.direction() == Direction::Row ? root.layout.width : root.layout.height) = 0.0f;
    widget::apply_common(root, props);
    out.node = ui.open(key, root);

    const std::vector<std::string> bodiesBefore = std::move(state.bodies);
    state.bodies.clear();
    state.tabs.clear();
    state.handles.clear();
    Declare declare{ui,          layout,  panels,           props, state, out, tabScope, panelScope,
                    handleScope, metrics, layout.revision()};
    if (props.shown && metrics.width > 0 && metrics.height > 0) declare.node(shown);
    ui.expect_size(id, {rect.w, rect.h});
    if (declare.stale) ui.invalidate();

    // What a panel that left the screen remembers is kept until it is back.
    if (!declare.stale)
        for (const std::string& gone : bodiesBefore) {
            if (std::find(state.bodies.begin(), state.bodies.end(), gone) != state.bodies.end()) continue;
            const PanelDef* def = panels.find(std::string_view(gone).substr(0, gone.find('@')));
            if (def && def->keepsState) ui.keep_within(panelScope + "/" + gone);
        }

    for (const auto& shortcut : kKeys) {
        NodeDesc node;
        node.kind = "shortcut";
        node.layout.width = node.layout.height = 0.0f;
        node.layout.shrink = 0.0f;
        node.input.shortcut = shortcut.shortcut;
        ui.leaf(shortcut.key, node);
    }

    // ---- A tab being dragged --------------------------------------------------------------------------------------
    const DragData* drag = ui.drag_data();
    const Held* dragged = nullptr;
    for (const Held& held : state.tabs)
        if (held.key == state.dragging) dragged = &held;
    // A tab of another window of this layout: the host hands the drag over (Ui::drag_external).
    std::optional<Held> visitor;
    if (drag && drag->kind == kDrag && state.dragging.empty() && drag->data.is_object()) {
        const std::string panel = drag->data.value("panel", std::string());
        const std::string file = drag->data.value("file", std::string());
        if (on && layout.contains(panel, file)) visitor = Held{panel, file, body_key(panel, file), 0, false};
        if (visitor) dragged = &*visitor;
    }
    if (drag && drag->kind == kDrag && (!state.dragging.empty() || visitor)) {
        if (!dragged) {
            if (!declare.stale) ui.cancel_drag();  // closed or hidden under the pointer
        } else {
            const std::string shadeId = id + "/~shade";
            Overlay where;
            where.rect = rect;
            where.side = Side::Above;
            where.inside = true;
            NodeDesc shade;
            shade.kind = "dockShade";
            shade.overlay = where;
            shade.layout.height = rect.h / metrics.scale;
            ui.open("~shade", shade);
            const DropHover hover = ui.drop_target(shadeId);
            if (hover.data) {
                const int x = int(std::floor(hover.pointer.x - rect.x)), y = int(std::floor(hover.pointer.y - rect.y));
                auto target = target_at(shown, state, ui, tabScope, rect, metrics, x, y);
                if (target) target->window = props.window;
                DockLayout trial = layout;
                const bool fits = target && trial.move(panels, dragged->panel, dragged->file, *target);
                ui.drop_verdict(fits ? drop_accept() : drop_refuse());
                if (fits) {
                    // Where it would stand, as a thin frame.
                    const DockShown after = solve_dock(trial, panels, metrics, props.window);
                    const DockNode* node = trial.group_of(dragged->panel, dragged->file);
                    if (const DockShown* place = node ? shown_of(after, node->id) : nullptr) {
                        Overlay at;
                        at.rect = Rect{rect.x + float(place->rect.x), rect.y + float(place->rect.y),
                                       float(place->rect.width), float(place->rect.height)};
                        at.side = Side::Above;
                        at.inside = true;
                        NodeDesc hint;
                        hint.kind = "dockHint";
                        hint.overlay = at;
                        hint.layout.height = float(place->rect.height) / metrics.scale;
                        hint.decor.skin = Skin::DropFrame;
                        ui.leaf("hint", hint);
                    }
                    if (hover.dropped && layout.move(panels, dragged->panel, dragged->file, *target)) {
                        focusTab = dragged->key;
                        ui.invalidate();
                    }
                }
            }
            ui.close();
        }
    } else {
        state.dragging.clear();
    }

    // ---- The menu of a tab ----------------------------------------------------------------------------------------
    const Held* menuTab = nullptr;
    for (const Held& held : state.tabs)
        if (held.key == state.menuFor) menuTab = &held;
    if (menuTab && on) {
        const PanelDef* def = panels.find(menuTab->panel);
        const bool moves = def && !def->permanent;
        ContextMenuProps menu;
        menu.target = tabScope + "/" + menuTab->key;
        menu.name = "toolui.dock.panel"_k;
        menu.items.push_back(menu_entry(
            ui, "maximize",
            alone_here(layout, props.window) ? Text("toolui.dock.restore"_k) : Text("toolui.dock.maximize"_k), true));
        if (props.window != 0) menu.items.push_back(menu_entry(ui, "join", "toolui.dock.join"_k, moves));
        if (props.canFloat) menu.items.push_back(menu_entry(ui, "float", "toolui.dock.float"_k, moves));
        menu.items.push_back(menu_entry(ui, "left", "toolui.dock.moveLeft"_k, moves));
        menu.items.push_back(menu_entry(ui, "right", "toolui.dock.moveRight"_k, moves));
        menu.items.push_back(menu_entry(ui, "top", "toolui.dock.moveUp"_k, moves));
        menu.items.push_back(menu_entry(ui, "bottom", "toolui.dock.moveDown"_k, moves));
        menu.items.push_back(menu_entry(ui, "splitRight", "toolui.dock.splitRight"_k, moves));
        menu.items.push_back(menu_entry(ui, "splitDown", "toolui.dock.splitDown"_k, moves));
        menu.items.push_back(menu_entry(ui, "nextGroup", "toolui.dock.nextGroup"_k, moves));
        menu.items.push_back(menu_entry(ui, "close", "toolui.close"_k, moves));
        const MenuResult result = context_menu(ui, "menu", menu);
        if (!result.chosen.empty()) {
            const Held held = *menuTab;
            const auto move = [&](DockTarget to) {
                if (layout.move(panels, held.panel, held.file, to)) focusTab = held.key;
            };
            if (result.chosen == "maximize") toggle(held.panel, held.file);
            if (result.chosen == "left") move({0, DockZone::Left, -1, props.window});
            if (result.chosen == "right") move({0, DockZone::Right, -1, props.window});
            if (result.chosen == "top") move({0, DockZone::Top, -1, props.window});
            if (result.chosen == "bottom") move({0, DockZone::Bottom, -1, props.window});
            if (result.chosen == "float") out.floatAsked = PanelTab{held.panel, held.file, {}, 0};
            if (result.chosen == "join") layout.join(panels, held.panel, held.file);
            if (result.chosen == "splitRight") move({held.group, DockZone::Right});
            if (result.chosen == "splitDown") move({held.group, DockZone::Bottom});
            if (result.chosen == "close") close(held.panel, held.file, held.group);
            if (result.chosen == "nextGroup") {
                std::vector<std::uint32_t> groups;
                for (const Held& other : state.tabs)
                    if (groups.empty() || groups.back() != other.group) groups.push_back(other.group);
                const auto at = std::find(groups.begin(), groups.end(), held.group);
                if (at != groups.end() && groups.size() > 1)
                    move({at + 1 == groups.end() ? groups.front() : *(at + 1), DockZone::Into});
            }
            state.menuFor.clear();
            ui.invalidate();
        }
    }
    ui.close();

    if (!focusTab.empty()) {
        ui.set_focus(tabScope + "/" + focusTab);
        ui.invalidate();  // it may not have been declared yet
    }
    if (focused >= 0 && focused < int(state.tabs.size())) {
        out.focused = true;
        out.focusedPanel = state.tabs[std::size_t(focused)].panel;
        out.focusedFile = state.tabs[std::size_t(focused)].file;
    }
    out.changed = out.committed = layout.revision() != before;
    return out;
}

// ---- The list and the registry ------------------------------------------------------------------------------------

std::vector<SearchEntry> dock_panel_entries(const PanelRegistry& panels) {
    std::vector<SearchEntry> out;
    for (const PanelDef& def : panels.all()) {
        if (def.perFile) continue;
        SearchEntry entry;
        entry.key = def.id;
        entry.name = def.name;
        entry.icon = def.icon;
        out.push_back(std::move(entry));
    }
    return out;
}

Json dock_registry(const DockLayout& layout, const PanelRegistry& panels, const Strings& strings) {
    Json out = Json::array();
    const auto entry = [&](const PanelDef& def, const PanelTab* tab) {
        Json one{{"panel", def.id},
                 {"name", strings.resolve(def.name)},
                 {"group", panel_group_name(def.group)},
                 {"open", tab != nullptr},
                 {"front", false}};
        Json actions = Json::array();
        if (!tab) {
            actions.push_back("open");
        } else {
            const DockNode* node = layout.group_of(tab->panel, tab->file);
            if (node && !node->tabs.empty())
                one["front"] = node->tabs[std::size_t(std::clamp(node->active, 0, int(node->tabs.size()) - 1))].is(
                    tab->panel, tab->file);
            if (!tab->file.empty()) one["file"] = tab->file;
            actions.push_back("activate");
            const auto& alone = layout.maximized();
            actions.push_back(alone && alone->is(tab->panel, tab->file) ? "restore" : "maximize");
            if (!def.permanent) actions.push_back("close");
        }
        one["actions"] = std::move(actions);
        out.push_back(std::move(one));
    };
    const std::vector<const PanelTab*> open = layout.tabs();
    for (const PanelDef& def : panels.all()) {
        bool any = false;
        for (const PanelTab* tab : open) {
            if (tab->panel != def.id) continue;
            entry(def, tab);
            any = true;
        }
        if (!any) entry(def, nullptr);
    }
    return out;
}

Result<void> dock_press(DockLayout& layout, const PanelRegistry& panels, std::string_view panel,
                        std::string_view action, std::string_view file) {
    const PanelDef* def = panels.find(panel);
    const std::string name(panel);
    if (!def) {
        std::vector<std::string> ids;
        for (const PanelDef& known : panels.all()) ids.push_back(known.id);
        const std::string near_ = did_you_mean(name, ids);
        return Error{"there is no panel '" + name + "'",
                     near_.empty() ? "dock_registry lists the panels." : "Did you mean '" + near_ + "'?"};
    }
    if (action == "open") {
        if (def->perFile && file.empty())
            return Error{"the panel '" + name + "' is one for each file", "Give the file it is to show."};
        if (!layout.open(panels, panel, file)) return Error{"there is no room for another panel", "Close one first."};
        return {};
    }
    if (action != "close" && action != "activate" && action != "maximize" && action != "restore")
        return Error{"a panel has no action '" + std::string(action) + "'",
                     "The actions are open, close, activate, maximize and restore."};
    if (action == "restore") {
        layout.restore();
        return {};
    }
    if (!layout.contains(panel, file)) return Error{"the panel '" + name + "' is not open", "Use \"open\" first."};
    if (action == "activate") {
        layout.activate(panel, file);
    } else if (action == "maximize") {
        layout.maximize(panel, file);
    } else {
        const DockClose closed = layout.close(panels, panel, file);
        if (closed == DockClose::Permanent) return Error{"the panel '" + name + "' cannot be closed", ""};
        if (closed == DockClose::Refused)
            return Error{"the panel '" + name + "' has work that is not saved", "Save it, or undo the changes."};
    }
    return {};
}

}  // namespace fa::toolui
