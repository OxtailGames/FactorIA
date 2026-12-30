// The logic of the editor's "Art check" window with no widgets: assets.check_art on one picture, its rules as rows (ok, warn or fail with
// the message), and the button of every rule that has a `fix` (the rule's own command call, ArtFix in fa/tooling/art_check.h). The
// window (art_check_panel.cpp) draws it; art_check_tests.cpp and the autotest drive it. Nothing here opens a file itself: both calls
// go through the `call` the editor gives, so the editor's after_command (undo, reloads, the Project panel) sees them.
#pragma once

#include <cstddef>
#include <functional>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"

namespace fa::editor {

struct ArtCheckRow {
    std::string rule;     // "fringe.partial"
    std::string verdict;  // "ok", "warn" or "fail"
    std::string message;  // what the number means for this picture
    std::string hint;     // the fix as text (rules with no button have only this)
    bool hasFix = false;  // the button is shown
    std::string fixLabel, fixCommand;
    Json fixArgs;  // an object
};

struct ArtCheckUi {
    bool open = false;       // the window is shown
    bool focusNext = false;  // bring the window to the front when it opens
    std::string path;        // the picture the rows are about (project-relative)
    std::string note;        // what the last fix did
    std::string error;       // why the last check or fix failed ("" = none)
    std::string verdict;     // the worst verdict of the rows
    bool ran = false;        // rows are from a check of `path`
    int ok = 0, warn = 0, fail = 0;
    std::vector<ArtCheckRow> rows;  // failed rules first, then warnings, then the ones that are fine
};

using ArtCheckCall = std::function<CommandResult(const std::string& name, const Json& args)>;

// The rules of the first picture of an assets.check_art result, failed first (the order of the engine inside each group). Rows with a
// `fix` that has no command or whose `args` is not an object get no button.
std::vector<ArtCheckRow> art_check_rows(const Json& checkResult);

// Runs assets.check_art on `state.path` and fills the rows, the counts and the verdict. On a failure `error` has the command's message
// and hint, and the rows are emptied (they would be about another picture).
bool art_check_run(ArtCheckUi& state, const ArtCheckCall& call);

// Runs the fix of row `row` (`call(fixCommand, fixArgs)`) and checks again. A fix that writes a picture (its result has `out`, like
// image.clean_edges, which never replaces the original) moves the check to that picture, and `note` says so. False with `error` set
// when the row has no fix or the command failed (nothing is checked again then).
bool art_check_apply_fix(ArtCheckUi& state, std::size_t row, const ArtCheckCall& call);

}  // namespace fa::editor
