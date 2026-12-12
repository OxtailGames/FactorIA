// The checks of the dialogue files of a project (docs/DIALOGUE.md, "Checks"), shared by the command dialogue.check and by
// project.validate (tools/common/src/validate_dialogue_docs.cpp): what parse_dialogue and check_dialogue find in each file, and
// what only the whole project can see: two files with the same stem (case-insensitive), line ids that a locale table lacks or
// keeps without a line, voice recordings of lines that do not exist.
//
// Everything is read through fa::fs, so the project is the one fa::fs points at (the engine's project folder, or the folder a
// ProjectRootScope sets). Nothing is written.
#pragma once

#include <string>
#include <vector>

namespace fa {

struct DialogueProjectIssue {
    std::string file;  // project path of the file the issue is about (a locale table or a voice file for those checks)
    int line = 0;      // 1-based; 0 when the issue is about the whole file
    int column = 0;
    bool error = true;
    std::string code;  // the parser's and checker's codes, plus the project ones below
    std::string message;
    std::string hint;
};

// Codes only the project check gives: "stem-collision" (error), "missing-translation", "unused-translation", "orphan-voice"
// (warnings). Per kind and language at most kDialogueProjectIssueCap of them are listed, then one more says how many were left out.
constexpr int kDialogueProjectIssueCap = 100;

struct DialogueProjectCheck {
    std::vector<std::string> files;  // the files that were read, sorted
    std::vector<DialogueProjectIssue> issues;
    int errorCount() const;
    int warningCount() const;
};

// Every file of the project under assets/ that ends in .dialogue (any case), sorted.
std::vector<std::string> list_dialogue_files();

// Checks the files in `only` (project paths), or every dialogue of the project when `only` is empty. The collision check always
// looks at every file's name; the localization and voice checks look at the checked files, and also at keys and recordings of
// dialogues that do not exist when every file is checked.
DialogueProjectCheck check_dialogue_project(const std::vector<std::string>& only = {});

}  // namespace fa
