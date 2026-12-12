// project.validate for dialogue files (`*.dialogue`, docs/DIALOGUE.md, "Checks"): the errors and warnings of the parser and the
// checker with their line and column, two files with one name, and the line ids against the locale tables and the voice files.
// The same code as the command dialogue.check (fa/authoring/dialogue_check.h).
#include "assets_internal.h"
#include "fa/authoring/dialogue_check.h"
#include "util.h"

namespace fa::assets_detail {

void check_dialogue_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                              std::vector<ValidationIssue>& warnings) {
    tooling_detail::ProjectRootScope scope(projectDir);
    const DialogueProjectCheck check = check_dialogue_project();
    for (const DialogueProjectIssue& i : check.issues) {
        std::string message;
        if (i.line > 0) message = "line " + std::to_string(i.line) + ", column " + std::to_string(i.column) + ": ";
        message += i.message;
        (i.error ? errors : warnings)
            .push_back(
                {i.file, "", message,
                 i.hint.empty() ? "Fix the dialogue (docs/DIALOGUE.md); dialogue.check lists every problem." : i.hint});
    }
}

}  // namespace fa::assets_detail
