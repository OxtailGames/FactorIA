// What the editor remembers about its trust question (trust_dialog.cpp): "Not now" on a project that is not in the
// trust record (fa/tooling/project_trust.h, project_in_trust_record) is kept per project, so the question does not
// come back at every open. Not in the trust record itself (that only says what a person accepted) and not in the
// project folder (a downloaded project could ship the answer): one small file per project in the folder of the trust
// record (editor-trust-asked/ next to project-trust.json), named by the SHA-256 of the project's trust key. A file per
// project has no read-modify-write to lock, and the UI thread reads or writes one tiny file. Pure functions of the
// folder, so tools/editor/tests/trust_prompt_state_tests.cpp runs them on a temp dir. No window.
#pragma once

#include <string>

#include "fa/core/types.h"

namespace fa::editor {

// The folder of the markers: editor-trust-asked/ next to `recordFile` (project-trust.json, project_trust_file()). ""
// (no marker folder: the caller reports it) when there is no record file, when its folder is not an absolute path (a
// relative FACTORIA_AI_CONFIG, no HOME: a marker would be read from or written into the working directory, which may
// be inside a downloaded project), or when that folder lies inside `projectDir` (the project could ship the answer).
std::string trust_prompt_folder_for(const std::string& recordFile, const std::string& projectDir);

// The marker file of `projectKey` (fa::project_trust_key) in `folder`.
std::string trust_prompt_marker_file(const std::string& folder, const std::string& projectKey);

// True when "Not now" was recorded for this project. A missing folder, a damaged marker or one that names another key
// answers false. `projectId` is the id of factoria.json ("" when it has none): a marker kept for another id answers
// false, so a different project downloaded later to the same path is asked again.
bool trust_prompt_dismissed(const std::string& folder, const std::string& projectKey, const std::string& projectId);

// Records (dismissed = true) or clears (false) the answer. An error leaves the old answer and says why; the caller
// reports it.
Result<void> trust_prompt_set_dismissed(const std::string& folder, const std::string& projectKey,
                                        const std::string& projectId, bool dismissed);

}  // namespace fa::editor
