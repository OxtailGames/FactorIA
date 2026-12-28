// What is said and asked about the trust of a project (fa/tooling/project_trust.h, docs/editor/EDITOR_SETUP.md "Project
// trust"): the page "Project trust" of the Settings window and the question asked when a project is opened draw the same
// words, list and buttons. Only a person can press the buttons: no command does what they do.
#pragma once

#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/tooling/project_trust.h"
#include "fa/toolui/tree.h"

namespace fa::editor {

struct TrustView {
    const ProjectTrustStatus& trust;
    bool asked = false;        // it is being asked on opening, not looked at
    bool hasId = false;        // factoria.json has an `id`: a folder trust is possible
    bool checkFailed = false;  // the check threw: nothing is known, `problems` says why
    std::string_view error;    // a grant or forget that failed
};

enum class TrustAct : std::uint8_t { None, Record, Version, Folder, Forget, Later };

struct TrustButton {
    const char* key;
    const char* mark;  // the name agents and scripts know it by
    toolui::TextKey name;
    TrustAct act;
    bool enabled = true;
    bool danger = false;
};

toolui::TextKey trust_title(const TrustView& view);
// What the state of the project is, in a sentence or two.
void declare_trust_state(toolui::Ui& ui, const TrustView& view);
// The list of what the project runs and what each choice means. `marks` takes {name, node id} of what scripts look for.
void declare_trust_body(toolui::Ui& ui, const TrustView& view,
                        std::vector<std::pair<std::string, std::string>>& marks);
std::vector<TrustButton> trust_buttons(const TrustView& view);

}  // namespace fa::editor
