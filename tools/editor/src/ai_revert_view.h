// What Revert asks before it changes anything, as a dialog of the toolkit: what goes back, what cannot be undone and the
// files other chats changed. ai_revert.cpp works the answer out and does it.
#pragma once

#include <string>
#include <utility>
#include <vector>

#include "ai_runs.h"
#include "fa/tooling/checkpoint.h"
#include "fa/toolui/tree.h"

namespace fa::editor {

struct AiRevertView {
    bool undo = false;  // taking a revert back
    const CheckpointDiff* diff = nullptr;
    const RevertPlan* plan = nullptr;
    int laterRuns = 0;
    // Another chat changed some of it too: the person chooses between keeping those changes and taking them back.
    bool keepable() const { return !undo && !plan->whole && (!plan->shared.empty() || plan->sceneShared); }
};

enum class AiRevertChoice { None, Revert, RevertAll, Cancel };

// Declared while the question is open, last of the window. `nodes` gets the autotest's names of the buttons.
AiRevertChoice declare_ai_revert(toolui::Ui& ui, const AiRevertView& view,
                                 std::vector<std::pair<std::string, std::string>>* nodes = nullptr);

}  // namespace fa::editor
