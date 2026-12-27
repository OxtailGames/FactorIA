// The switches of the editor's interface: the theme, the scale, whether buttons keep their names, motion, Play in the
// whole window and drawing on demand. The theme and the scale are the person's, kept in the user's folder; the others
// are the project's, kept with the frame's layout (toolui::LayoutStore::settings). A value out of range in either file
// goes to its default. The dialog that changes them is declared here, with the toolkit.
#pragma once

#include <cstdint>
#include <filesystem>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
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
    // What the Log keeps of what was logged, the oldest dropped first (a person's, no control of their own: the file).
    int logLines = 200'000;
    int logMemoryMb = 64;
    bool operator==(const InterfaceSettings&) const = default;
};

// What a project's `settings` say ("buttonNames", "reduceMotion", "playFullWindow", "drawOnDemand"). A value that is
// missing keeps the default; a wrong one keeps it too and adds a sentence to `warnings`.
InterfaceSettings read_interface_settings(const Json& settings, std::vector<std::string>& warnings);
// The same keys, as they are written.
Json interface_settings_json(const InterfaceSettings& settings);

// The file of the user's folder that keeps "theme" and "uiScale", the same for every project, and "logLines" (1000 to
// 2000000) and "logMemoryMb" (4 to 1024).
inline constexpr const char* kPersonSettingsFile = "editor_interface.json";
// Those, from `file` into `settings`. With no file nothing changes; a file or a value that is wrong leaves what
// `settings` had and adds a sentence to `warnings`.
void read_person_settings(const std::filesystem::path& file, InterfaceSettings& settings,
                          std::vector<std::string>& warnings);
// Writes the two; what else the file holds stays.
// `before`: writes only what differs from it, so two editors open at once do not undo each other's choice.
Result<void> write_person_settings(const std::filesystem::path& file, const InterfaceSettings& settings,
                                   const InterfaceSettings* before = nullptr);

struct InterfaceDialogResult {
    bool changed = false;  // `settings` has another value
    bool closed = false;   // Done or Escape: declare it no more
};
// The dialog, while it is open: declared last of the window. What is chosen is in `settings` at once.
InterfaceDialogResult declare_interface_settings(toolui::Ui& ui, InterfaceSettings& settings);

}  // namespace fa::editor
