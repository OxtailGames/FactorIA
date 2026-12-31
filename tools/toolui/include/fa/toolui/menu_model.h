// A menu as plain data, independent of who draws it: the menus of the tools' own interface (widgets/menus.h), the
// editor's in-window bar, the macOS menu bar and the actions a search field lists are all made from the same tree of
// Items (docs/design/TOOLUI_OVERLAYS.md, "The menu model"). No window and no Ui here.
#pragma once

#include <functional>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/toolui/icons.h"
#include "fa/toolui/input.h"

namespace fa::toolui::menus {

struct Item {
    enum class Kind { Action, Menu, Separator };
    Kind kind = Kind::Action;
    std::string label;  // shown as it is: whoever builds the tree says it in the user's language
    // The stable id of the item among its siblings, which no language changes. "": `atName`, else the label.
    std::string key;
    // Its English label while `label` is in another language: a search finds it by both.
    std::string searchAlso;
    // Platform-neutral keyboard shortcut shown beside the label, e.g. "Mod+S" or "Ctrl+Shift+Z". In a menu "Ctrl" is
    // the main modifier, as "Mod" is: it reads "Cmd" on macOS and is the Command key of a native menu item.
    std::string shortcut;
    std::string macShortcut;  // when set, replaces `shortcut` on macOS (Redo is Cmd+Shift+Z there)
    std::optional<Icon> icon;
    bool enabled = true;
    // When set, asked every time the item is shown (a window's frame, the opening of a native menu) and wins over
    // `enabled`: for an item whose state changes on another thread between two frames (the update check).
    std::function<bool()> enabledFn;
    std::string reason;    // why it is off: its tooltip while it is
    bool checked = false;  // a check mark before the label
    // True for the shortcuts that must reach a focused text field instead (Save, Undo, Redo): the native menu disables
    // them while a text box has the keyboard, so Cmd+Z undoes the typing and not the scene.
    bool yieldsToText = false;
    std::string tooltip;
    std::function<std::string()>
        tooltipFn;       // evaluated only when the tooltip is wanted (hover, menu opening); wins over `tooltip`
    std::string atName;  // the autotest's handle for this item (menu:file...); empty = not tracked
    std::function<void()> action;  // an Action: what a click does
    std::vector<Item> children;    // a Menu: its items
    // A Menu whose items are built only when it opens (a file listing must not run every frame). Used instead of
    // `children`.
    std::function<std::vector<Item>()> lazyChildren;

    bool is_enabled() const { return enabledFn ? enabledFn() : enabled; }
    bool is_menu() const { return kind == Kind::Menu; }
    bool is_separator() const { return kind == Kind::Separator; }
    // The items of a Menu right now: `children`, or what `lazyChildren` returns (it runs on every call).
    std::vector<Item> resolved_children() const { return lazyChildren ? lazyChildren() : children; }
    // This item without its children (lazy or not): what a native menu keeps for each node. Copies every field but
    // `children`.
    Item without_children() const;
    std::string tooltip_text() const { return tooltipFn ? tooltipFn() : tooltip; }
    // What a tooltip says about it now: why it is off, else its tooltip.
    std::string hint() const { return !reason.empty() && !is_enabled() ? reason : tooltip_text(); }
    // The shortcut to show / bind on this platform.
    const std::string& shortcut_for(bool apple) const { return apple && !macShortcut.empty() ? macShortcut : shortcut; }
    std::string_view stable_key() const { return !key.empty() ? key : !atName.empty() ? atName : label; }
};

Item action(std::string label, std::function<void()> fn, bool enabled = true);
Item separator();
Item submenu(std::string label, std::vector<Item> children, bool enabled = true);
Item lazy_submenu(std::string label, std::function<std::vector<Item>()> make, bool enabled = true);

// The keys of a menu's shortcut text: parse_shortcut's, with "Ctrl" read as the main modifier. Empty when the text is
// empty or not a shortcut.
Shortcut menu_shortcut(std::string_view text);

// The first item of the tree with the given autotest name, or null (lazy menus are not opened).
const Item* find_by_at_name(const std::vector<Item>& items, const std::string& atName);
// Every autotest name in the tree, in order (lazy menus are not opened).
std::vector<std::string> at_names(const std::vector<Item>& items);

// The keys of the first `most` of a list of siblings, unique among them (two of one name get "name", "name#2"): what the
// ids of a menu, what it says was chosen and the keys of actions() are written with.
std::vector<std::string> sibling_keys(std::span<const Item> items, std::size_t most);
// One action of a menu tree, for a list of every command (the search field).
struct ActionRef {
    const Item* item = nullptr;
    std::string key;      // the sibling keys from the top, joined with "/" (a "/" or "%" in a key is written %2F, %25)
    std::string path;     // the labels of the menus it is under, joined with " > "; "" at the top
    bool enabled = true;  // false: it, or a menu above it, is off
    std::string reason;   // why, of the top-most one that is off
};
// Every Action of the tree, in order, those that are off too. Lazy menus are not opened. The pointers are into `items`.
std::vector<ActionRef> actions(std::span<const Item> items);
// A key as it is written in an id ("/" and "%" as %2F and %25).
std::string escaped_key(std::string_view key);

}  // namespace fa::toolui::menus
