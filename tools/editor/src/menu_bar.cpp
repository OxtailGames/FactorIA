#include "menu_bar.h"

#include <algorithm>

#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::editor::menu {

namespace {

// A node's key: stable, and without the '/' that separates ids.
std::string key_of(const Item& item) {
    std::string key = !item.key.empty() ? item.key : !item.atName.empty() ? item.atName : item.label;
    std::replace(key.begin(), key.end(), '/', '-');
    return key;
}

bool pointer_over(const toolui::Ui& ui, const std::string& id) {
    const Rect rect = ui.last_rect(id);
    const toolui::Response response = ui.response(id);
    const float scale = ui.scale();
    return rect.w > 0.0f && response.pointer.x > 0.0f && response.pointer.y > 0.0f &&
           response.pointer.x < rect.w / scale && response.pointer.y < rect.h / scale;
}

}  // namespace

void declare_menu_bar(toolui::Ui& ui, MainMenu& menu, BarState& state) {
    state.named.clear();
    state.shown.clear();
    const auto on_the_bar = [&] {
        return std::any_of(menu.items.begin(), menu.items.end(),
                           [&](const Item& item) { return ui.focus() == ui.child_id(key_of(item)); });
    };
    // A press on a button of the bar takes the keyboard from where it was, and leaves it nowhere or on the button: what
    // had it is noted while no menu is open.
    const auto pointed = [&] {
        return std::any_of(menu.items.begin(), menu.items.end(),
                           [&](const Item& item) { return pointer_over(ui, ui.child_id(key_of(item))); });
    };
    if (state.open.empty() && !on_the_bar() && !(ui.focus().empty() && pointed())) state.outside = ui.focus();

    // While a menu is open, the pointer over another menu's button shows that one instead.
    if (!state.open.empty() && ui.pointer_stirred() != 0 && ui.pointer_stirred() != state.stirred) {
        for (const Item& item : menu.items) {
            const std::string key = key_of(item);
            if (!item.is_menu() || !item.is_enabled() || key == state.open || !pointer_over(ui, ui.child_id(key)))
                continue;
            ui.set_focus(ui.child_id(key));  // so that the next popup does not remember an item of this one
            state.open = key;
            state.keyboard = false;
            state.stirred = ui.pointer_stirred();
            ui.invalidate();
            break;
        }
    }

    Item* opened = nullptr;
    std::string anchor;
    bool stillThere = false;
    std::vector<std::pair<std::string, std::string>> menus;  // key and node of those that can open, for Left and Right
    for (Item& item : menu.items) {
        const std::string key = key_of(item);
        const std::string id = ui.child_id(key);
        const toolui::Response response = ui.response(id);
        const bool enabled = item.is_enabled();
        const bool isMenu = item.is_menu();
        if (isMenu) {
            bool wants = response.clicked();
            bool keyboard = wants && ui.focus_visible();
            for (const toolui::FieldInput& input : response.input)
                if (input.kind == toolui::FieldInput::Kind::Key && input.key == toolui::UiKey::Down &&
                    input.modifiers == 0)
                    wants = keyboard = true;
            if (wants && enabled && state.open != key) {
                // Opened from the keyboard it goes back to the button, opened with the pointer to where it was.
                state.before = keyboard ? ui.focus() : state.outside;
                state.open = key;
                state.keyboard = keyboard;
                state.stirred = ui.pointer_stirred();
                ui.invalidate();
            }
        }

        toolui::NodeDesc desc;
        desc.kind = isMenu ? "menuButton" : "button";
        desc.role = toolui::Role::Button;
        desc.name = toolui::literal_text(item.label);
        desc.text = desc.name;
        desc.input.click = desc.input.focus = desc.input.hover = true;
        desc.layout.paddingX = toolui::Space::X8;
        desc.layout.height = ui.theme().size(toolui::Size::Control);
        desc.layout.shrink = 0.0f;
        desc.decor.skin = toolui::Skin::Quiet;
        desc.decor.ring = true;
        desc.decor.lit = isMenu && state.open == key;
        desc.enabled = enabled;
        desc.reason = toolui::literal_text(item.reason);
        if (!isMenu && (!item.tooltip.empty() || !item.reason.empty() || item.tooltipFn))
            desc.tooltip = toolui::literal_text(item.hint());
        if (isMenu) desc.value = state.open == key;
        ui.open(key, desc);
        ui.close();

        if (state.record && !item.atName.empty()) state.named.emplace_back(item.atName, id);
        if (isMenu && enabled) menus.emplace_back(key, id);
        if (isMenu && state.open == key && enabled) {
            opened = &item;
            anchor = id;
            stillThere = true;
        }
        if (!isMenu && enabled && response.clicked() && item.action) item.action();
    }
    if (!stillThere) state.open.clear();

    // The engine version at the right end, so it is always clear which FactorIA is running.
    if (!menu.trailing.empty()) {
        toolui::NodeDesc space;
        space.layout.grow = 1.0f;
        ui.leaf("space", space);
        toolui::NodeDesc version;
        version.text = toolui::literal_text(menu.trailing);
        version.role = toolui::Role::Text;
        version.name = version.text;
        version.decor.ink = toolui::ColorRole::TextDim;
        version.tooltip = toolui::literal_text(menu.trailingTooltip);
        version.input.hover = true;
        const std::string id = ui.child_id("version");
        ui.leaf("version", version);
        if (state.record && !menu.trailingAtName.empty()) state.named.emplace_back(menu.trailingAtName, id);
    }

    if (!opened) return;
    toolui::PopupMenuProps props;
    props.name = toolui::literal_text(opened->label);
    props.items = opened->lazyChildren ? opened->resolved_children() : std::move(opened->children);
    props.where.anchor = anchor;
    props.where.offset = toolui::Space::X2;
    props.keyboard = state.keyboard;
    if (state.record) state.shown = props.items;
    const std::string popup = "menu." + state.open;
    const toolui::MenuResult result = toolui::popup_menu(ui, popup, props);
    if (!result.closed) {
        if (result.beside == 0 || menus.size() < 2) return;
        const auto at = std::ranges::find(menus, state.open, &std::pair<std::string, std::string>::first);
        const std::size_t n = menus.size();
        const auto& [key, id] =
            menus[(std::size_t(at - menus.begin()) + (result.beside > 0 ? std::size_t(1) : n - 1)) % n];
        ui.set_focus(id);
        state.open = key;
        state.keyboard = true;
        state.stirred = ui.pointer_stirred();
        ui.invalidate();
        return;
    }
    // Unless what was chosen put the keyboard somewhere itself.
    if (ui.focus().empty() || on_the_bar()) ui.set_focus(state.before);
    state.open.clear();
    state.shown.clear();
}

}  // namespace fa::editor::menu
