// The pages General, Windows, macOS, Linux, Android and iOS of the Settings window: how the game is exported to each
// platform (factoria.json) and this computer's part of it (export.json). The model is PlatformSettings; what needs the
// editor (file dialogs, keytool, the disk) comes back as the one act of the build.
#pragma once

#include <cstdint>
#include <functional>
#include <string>
#include <string_view>

#include "platform_settings.h"
#include "settings_icons.h"
#include "settings_window.h"

namespace fa::editor {

enum class PlatformAct : std::uint8_t {
    None,
    ChooseIcon,  // `arg`: which icon (platform_icon_path)
    ChooseJdk,
    ChooseSdk,
    ChooseKeystore,
    CreateKeystore,
    ToolchainRefresh,
    OpenSetup,
    Save,
    Revert,
    Reload,  // factoria.json changed on disk: take it
    Close,
    ShowError,  // `arg`: the row of the first error that keeps Save off
};

// What the pages keep besides the settings.
struct PlatformView {
    int backgroundMode = -1;   // of Android's adaptive background: 0 a colour, 1 an image; -1: as its value says
    std::string message;       // of the last Save that failed
    bool diskChanged = false;  // factoria.json changed on disk while there are edits
};

struct PlatformPage {
    PlatformSettings& settings;
    PlatformView& view;
    std::function<const IconViews::View&(const std::string& rel, int recommended)> icon;
    const AndroidToolchain* toolchain = nullptr;                          // null while it is being searched
    std::function<void(SettingsForm&, std::string_view platform)> setup;  // buttons that install what a platform lacks
    PlatformAct act = PlatformAct::None;
    std::string arg;
};

// `id` is the page's ("general" ... "ios").
void declare_platform_page(SettingsForm& form, std::string_view id, PlatformPage& page);
void declare_platform_footer(SettingsForm& form, PlatformPage& page);
// The path an icon of the pages sets ("icon", "windows-icon", ... "android-background"), null for another name.
std::string* platform_icon_path(ProjectExportSettings& project, std::string_view id);
// The row of the Settings window that edits what a JSON pointer of factoria.json names, "" none.
std::string_view settings_row_of(std::string_view pointer);

}  // namespace fa::editor
