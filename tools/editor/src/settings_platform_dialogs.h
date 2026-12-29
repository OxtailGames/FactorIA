// The two dialogs of the platform pages: the one that creates an Android signing keystore, and the question before the
// unsaved platform settings are closed. Declared at the window's level while they are open.
#pragma once

#include <cstdint>
#include <string>
#include <utility>
#include <vector>

#include "fa/toolui/tree.h"
#include "platform_settings.h"

namespace fa::editor {

// (name the autotest and agents know it by, node)
using DialogNodes = std::vector<std::pair<std::string, std::string>>;

enum class KeystoreChoice : std::uint8_t { None, Create, Cancel, Folder };

struct KeystoreDialog {
    KeystoreForm& form;
    bool busy = false;
    std::string error;    // what keytool said of the last try
    std::string problem;  // what is missing before Create (make_keystore_request)
    bool insideProject = false;
};
// `id` gets the dialog's node, so its password fields can be forgotten once it is closed.
KeystoreChoice declare_keystore_dialog(toolui::Ui& ui, KeystoreDialog& dialog, DialogNodes& nodes, std::string& id);

enum class UnsavedPlatformChoice : std::uint8_t { None, Save, Discard, Keep };
UnsavedPlatformChoice declare_platform_unsaved_dialog(toolui::Ui& ui, DialogNodes& nodes);
// The same question about the tool servers and what is typed for them.
UnsavedPlatformChoice declare_ai_unsaved_dialog(toolui::Ui& ui, const std::string& pages, DialogNodes& nodes);

}  // namespace fa::editor
