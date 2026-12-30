// The in-window menu bar (Windows and Linux, and the autotest everywhere) on the toolkit, drawn from the same menu model
// the macOS system menu mirrors (menu_model.h). One bare button per top-level menu, a popup under the open one, the
// items that are no menu as buttons, and the engine's version at the right end.
#pragma once

#include <cstdint>
#include <string>
#include <utility>
#include <vector>

#include "menu_model.h"

namespace fa::toolui {
class Ui;
}

namespace fa::editor::menu {

struct BarState {
    std::string open;           // the key of the menu shown, "": none
    std::string before;         // where the keyboard goes when the menu closes
    std::string outside;        // the last thing off the bar that had it while no menu was open
    std::uint64_t stirred = 0;  // the pointer's movement when the menu opened: only a later one switches
    bool keyboard = false;      // opened from the keyboard: the first item has it
    // For the autotest and the agents, filled when `record` is on: the bar's buttons with an autotest name and their
    // nodes, and the open menu's items.
    bool record = false;
    std::vector<std::pair<std::string, std::string>> named;
    std::vector<Item> shown;
};

// Declares the bar's buttons and the open menu into the node that is open (Shell::begin's "menubar", a row). A chosen
// item's action, and a click on an item of the bar itself, run inside the call. `menu` is used up.
void declare_menu_bar(toolui::Ui& ui, MainMenu& menu, BarState& state);

}  // namespace fa::editor::menu
