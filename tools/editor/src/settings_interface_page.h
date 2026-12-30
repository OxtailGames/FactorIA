// The Interface page of the Settings window: the person's theme and scale, the editor's switches and what the Log keeps.
#pragma once

#include <string>
#include <utility>
#include <vector>

#include "interface_settings.h"
#include "settings_window.h"

namespace fa::editor {

struct InterfacePage {
    InterfaceSettings settings;
    bool trackpad = false;  // how the viewport's camera is moved
    bool project = true;    // the switches a project's layout keeps need one
    // What a build changed: the caller's to apply and to keep.
    bool changed = false, trackpadChanged = false;
    // Whether there is a language to choose. Then: the languages there are (code, own name), the name of the one "the system's" comes to, and whether the
    // pseudo-language is offered too.
    bool chooseLanguage = true;
    std::vector<std::pair<std::string, std::string>> languages{};
    std::string systemLanguage{};
    bool pseudo = false;
};

void declare_interface_page(SettingsForm& form, InterfacePage& page);

}  // namespace fa::editor
