// What the editor keeps for the Timeline panel: the open cutscene (timeline_model.h), what the preview wrote into the
// scene (timeline_preview.h), the widgets' state (timeline_panel.h) and which file is shown. It lives inside the Editor;
// timeline_editor.cpp is what fills and uses it.
#pragma once

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "background_job.h"
#include "timeline_model.h"
#include "timeline_preview.h"

namespace fa::editor {

class TimelinePanel;
struct CutsceneHost;

struct TimelineUi {
    TimelineUi();  // timeline_editor.cpp, where the panel is a complete type
    ~TimelineUi();
    TimelineUi& operator=(TimelineUi&&) noexcept;

    CutsceneModel model;  // path "" = no file
    CutscenePreview preview;
    std::unique_ptr<TimelinePanel> panel;

    bool pinned = false;        // opened by hand: the selection picks another file only when it changes
    bool reload = true;         // look at the file again (it was opened, edited or undone)
    double checkedAt = -100.0;  // Editor::time_ of the last look at the file on disk
    std::uint64_t seen = 0;
    std::string seenSelection;  // the entity selected when the panel last chose its file

    // A big file is read and parsed aside; what is on screen stays until it arrives.
    BackgroundJob<CutsceneFile> loading;
    std::string loadingPath;

    // The timelines of the project, for the File list: copied when the Files panel's listing is another.
    std::vector<std::string> files;
    std::uint64_t filesRevision = 0;  // ProjectBrowser::revision they were copied at, plus one; 0: never

    std::vector<CutsceneIssue> issues;  // of the last Check
    std::uint64_t issuesRevision = 1;
    bool checked = false;
    std::string checkNote;  // what Check could not do, or that the file is fine
};

}  // namespace fa::editor
