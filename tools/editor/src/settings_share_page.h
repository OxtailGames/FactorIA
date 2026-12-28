// The Feedback page of Settings: whether what the engine lacked is sent to its developers, this project's own choice,
// the installation id, the optional GitHub sign-in and what waits in the outbox. The page only declares; the editor
// does what it asks (settings_share_editor.cpp). The saved credential is never declared.
#pragma once

#include <optional>
#include <string>

#include "fa/core/json.h"
#include "fa/tooling/feedback_share.h"
#include "settings_window.h"

namespace fa::editor {

struct SharePageView {
    const ShareSettings& settings;
    const Json& status;      // share_status()
    std::string projectDir;  // "" without a project
    std::string projectName;
    bool hasSignInClient = false;  // this build can sign in to GitHub
    bool signingIn = false;
    bool sending = false;
    std::string code, address;  // of a sign-in that waits for the person, "" while GitHub has not answered
    std::string signInError;
    std::string message;  // what the last button did
};

struct SharePageRequest {
    std::optional<ShareMode> mode;                        // the default
    std::optional<std::optional<ShareMode>> projectMode;  // this project's own; an empty one: follow the default
    bool resetId = false, signIn = false, cancel = false, openBrowser = false, signOut = false, sendNow = false,
         review = false;
};

SharePageRequest declare_share_page(SettingsForm& form, const SharePageView& view);

}  // namespace fa::editor
