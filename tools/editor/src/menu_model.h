// The editor's main menu as plain data, independent of who draws it.
//
// Editor::build_main_menu() builds a tree of Items from the editor's state every frame (labels, enabled and checked
// flags, tooltips, actions). Two renderers show it:
//   - menu_bar.cpp declares it as the window's menu bar on the toolkit (Windows, Linux, and the autotest everywhere);
//   - native_menu_apple.mm mirrors it into the macOS system menu bar (NSMenu).
// Neither renderer knows the editor: an Item carries what it needs, including the callback that does the work.
#pragma once

#include <functional>
#include <string>
#include <vector>

#include "fa/toolui/menu_model.h"

namespace fa::editor::menu {

// True where the system menu bar and the Cmd key rule (macOS).
inline constexpr bool kApple =
#ifdef __APPLE__
    true;
#else
    false;
#endif

// The tree itself is the tools' shared menu model (fa/toolui/menu_model.h): the menus of the tools' own interface and a
// search field's list of actions read the same Items. In this editor's shortcuts "Ctrl" is the main modifier: it reads
// "Cmd" on macOS (shortcut_label) and is the Command key of a native menu item.
using toolui::menus::action;
using toolui::menus::Item;
using toolui::menus::lazy_submenu;
using toolui::menus::separator;
using toolui::menus::submenu;

struct MainMenu {
    // Top level: Menu items, or (Windows/Linux bar only) an Action that is a click item on the bar itself.
    std::vector<Item> items;
    // Windows/Linux bar only: text at the right end of the bar (the engine version) and its tooltip / autotest name.
    std::string trailing, trailingTooltip, trailingAtName;
};

// A shortcut string taken apart. `key` is one lowercase character ("s", ",") or a name ("f5"); empty when not valid.
struct Shortcut {
    bool ctrl = false, shift = false, alt = false;
    std::string key;
    bool valid() const { return !key.empty(); }
};
Shortcut parse_shortcut(const std::string& text);
// What a menu shows for a neutral shortcut: "Ctrl+S" stays on Windows/Linux and reads "Cmd+S" on macOS (Alt is Option).
std::string shortcut_label(const std::string& neutral, bool apple);

using toolui::menus::at_names;
using toolui::menus::find_by_at_name;

}  // namespace fa::editor::menu
