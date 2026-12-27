// The place a message points at, read into a read-only text box: a file of the project at a line, or at the line a JSON
// pointer names (the detail of the Log and of the validation report).
#pragma once

#include <filesystem>
#include <optional>
#include <string>

#include "fa/toolui/text_editor.h"

namespace fa::editor {

struct CodePlace {
    toolui::TextEditor code;
    std::optional<std::filesystem::path> file;  // inside the project, and there
    bool shown = false;                         // `code` holds it
    int line = 0;                               // from 1; 0: none

    // `name` as the message writes it; nothing outside `root` and nothing over 1 MB is read.
    void show(const std::filesystem::path& root, const std::string& name, const std::string& pointer, int at,
              int column);
    void clear();
};

}  // namespace fa::editor
