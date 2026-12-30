// What the editor keeps of the Music panel: the song document, its player and the panel that draws them
// (music_panel.h). The rules that need no window (the edits, the renders, the undo steps) are in music_model.h and the
// playback in music_preview.h; music_editor.cpp ties them to the editor.
#pragma once

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "music_model.h"
#include "music_preview.h"

namespace fa::editor {

class MusicPanel;
struct MusicHost;

struct MusicUi {
    MusicUi();
    ~MusicUi();
    MusicUi& operator=(MusicUi&&) noexcept;

    std::unique_ptr<MusicModel> model;
    std::unique_ptr<MusicPreview> preview;
    std::unique_ptr<MusicPanel> panel;

    std::vector<std::string> files;  // the songs of the project, for the list at the top of the panel
    std::uint64_t filesRevision = 0;
    double lastPoll = -100.0;  // Editor::time_ of the last look at the file on disk
    std::uint64_t seen = 0;
    bool saveAsked = false;  // by the panel: its button or Ctrl+S
    std::string saveFrom;  // the field Ctrl+S was pressed in: the song is saved once the panel kept its text ("": none)
};

}  // namespace fa::editor
