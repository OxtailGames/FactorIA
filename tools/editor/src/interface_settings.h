// The switches of the editor's interface: the theme, the scale, whether buttons keep their names, motion, Play in the
// whole window and drawing on demand. The theme and the scale are the person's, kept in the user's folder; the others
// are the project's, kept with the frame's layout (toolui::LayoutStore::settings). A value out of range in either file
// goes to its default. The Interface page of the Settings window
// changes them (settings_interface_page.h).
#pragma once

#include <cstdint>
#include <filesystem>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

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
    // What the Log keeps of what was logged, the oldest dropped first (a person's: kept in their file).
    int logLines = 200'000;
    int logMemoryMb = 64;
    // The language of the editor's texts, a person's too: a code ("es", "pseudo"), or empty for the system's.
    std::string language;
    bool operator==(const InterfaceSettings&) const = default;
};

// What a project's `settings` say ("buttonNames", "reduceMotion", "playFullWindow", "drawOnDemand"). A value that is
// missing keeps the default; a wrong one keeps it too and adds a sentence to `warnings`.
InterfaceSettings read_interface_settings(const Json& settings, std::vector<std::string>& warnings);
// The same keys, as they are written.
Json interface_settings_json(const InterfaceSettings& settings);

// The file of the user's folder that keeps "theme" and "uiScale", the same for every project, "logLines" (1000 to
// 2000000), "logMemoryMb" (4 to 1024) and "language" ("system" or a language tag).
inline constexpr const char* kPersonSettingsFile = "editor_interface.json";
// Those, from `file` into `settings`. With no file nothing changes; a file or a value that is wrong leaves what
// `settings` had and adds a sentence to `warnings`.
void read_person_settings(const std::filesystem::path& file, InterfaceSettings& settings,
                          std::vector<std::string>& warnings);
// Writes the theme and the scale, and the log's two and the language when they are not what they were; what else the
// file holds stays.
// `before`: writes only what differs from it, so two editors open at once do not undo each other's choice.
Result<void> write_person_settings(const std::filesystem::path& file, const InterfaceSettings& settings,
                                   const InterfaceSettings* before = nullptr);

}  // namespace fa::editor
