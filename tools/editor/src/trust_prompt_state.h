// What the editor remembers about its trust question (trust_dialog.cpp): "Not now" on a project that is not in the trust record
// (fa/tooling/project_trust.h, project_in_trust_record) is kept per project, so the question does not come back at every open.
// Not in the trust record itself (that only says what a person accepted) and not in the project folder (a downloaded project
// could ship the answer): one small file per project in the editor's own folder (~/.factoria/editor-trust-asked/), named by the
// SHA-256 of the project's trust key. A file per project has no read-modify-write to lock, and the UI thread reads or writes one
// tiny file. Pure functions of the folder, so tools/editor/tests/trust_prompt_state_tests.cpp runs them on a temp dir. No ImGui.
#pragma once

#include <string>

#include "fa/core/types.h"

namespace fa::editor {

// The marker file of `projectKey` (fa::project_trust_key) in `folder`.
std::string trust_prompt_marker_file(const std::string& folder, const std::string& projectKey);

// True when "Not now" was recorded for this project. A missing folder, a damaged marker or one that names another key answers false.
bool trust_prompt_dismissed(const std::string& folder, const std::string& projectKey);

// Records (dismissed = true) or clears (false) the answer. An error leaves the old answer and says why; the caller reports it.
Result<void> trust_prompt_set_dismissed(const std::string& folder, const std::string& projectKey, bool dismissed);

}  // namespace fa::editor
