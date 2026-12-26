// The switches of the editor's interface: the theme, the scale, whether buttons keep their names, motion, Play in the
// whole window and drawing on demand. They are kept with the frame's layout (toolui::LayoutStore::settings); a value out
// of range in the file goes to its default. The dialog that changes them is declared here, with the toolkit.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/toolui/tree.h"

namespace fa::editor {

enum class ThemeChoice : std::uint8_t { System, Dark, Light };
const char* theme_choice_name(ThemeChoice theme);  // "system", "dark", "light"

inline constexpr double kMinUiScale = 0.75, kMaxUiScale = 2.0;

struct InterfaceSettings {
    ThemeChoice theme = ThemeChoice::Dark;
    double scale = 1.0;  // times the display's own
    bool buttonNames = true;
    bool reduceMotion = false;  // besides the system's own setting
    bool playFullWindow = true;
    bool drawOnDemand = true;
    bool operator==(const InterfaceSettings&) const = default;
};

// What `settings` says ("theme", "uiScale", "buttonNames", "reduceMotion", "playFullWindow", "drawOnDemand"). A value
// that is missing keeps the default; a wrong one keeps it too and adds a sentence to `warnings`.
InterfaceSettings read_interface_settings(const Json& settings, std::vector<std::string>& warnings);
// The same keys, as they are written.
Json interface_settings_json(const InterfaceSettings& settings);

struct InterfaceDialogResult {
    bool changed = false;  // `settings` has another value
    bool closed = false;   // Done or Escape: declare it no more
};
// The dialog, while it is open: declared last of the window. What is chosen is in `settings` at once.
InterfaceDialogResult declare_interface_settings(toolui::Ui& ui, InterfaceSettings& settings);

}  // namespace fa::editor
