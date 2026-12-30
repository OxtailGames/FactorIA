// What the Editor keeps for the Dialogue panel: the model of the open `.dialogue` file (dialogue_model.h), the panel that
// shows it (dialogue_panel.h), and what belongs to the file and the project rather than to the view: the last error and
// note, the look at the disk and the question about unsaved edits. The rules of the format are in fa/scene/dialogue.h;
// Save and Fix ids are dialogue.* commands run by Editor::dialogue_edit().
#pragma once

#include <cstdint>
#include "fa/toolui/text.h"
#include <memory>
#include <string>
#include <vector>

#include "dialogue_model.h"
#include "fa/core/json.h"

namespace fa::editor {

class DialoguePanel;

struct DialogueUi {
    DialogueUi();  // dialogue_editor.cpp, where the panel is a complete type
    ~DialogueUi();
    DialogueUi& operator=(DialogueUi&&) noexcept;

    DialogueModel model;
    std::unique_ptr<DialoguePanel> panel;
    toolui::Text error;         // the last problem
    toolui::Text note;          // the last thing that happened (saved, ids written, reloaded)
    double checkedAt = -100.0;  // Editor time of the last look at the file on disk
    std::uint64_t seen = 0;
    // Modified time and size when the file was last read (a big file is read again only when they change).
    long long stampTime = -1, stampSize = -1;
    bool writeIds = true;  // Save also runs dialogue.fix_ids when the file has no errors
    Json lastResult;       // the result of the last command dialogue_edit ran

    // The question about unsaved edits: another file was asked for (pendingPath), or the same one from the disk.
    std::string pendingPath;
    bool askSwitch = false, askReload = false;

    // The dialogues of the project, for the File list: copied when the Files panel's listing is another.
    std::vector<std::string> files;
    std::uint64_t filesRevision = 0;  // ProjectBrowser::revision they were copied at, plus one; 0: never
    std::uint32_t voice = 0;          // the VoiceId of the preview's voice clip, 0: none
};

}  // namespace fa::editor
