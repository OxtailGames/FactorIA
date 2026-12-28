// What the editor keeps for the Sound panel: the document and its player, the panel (sound_panel.cpp) and the
// textures made for it. sound_editor.cpp ties them to the editor; the rules are in sound_model.h.
#pragma once

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "sound_model.h"
#include "sound_player.h"

namespace fa::editor {

class SoundPanel;
struct SoundHost;

struct SoundUi {
    SoundUi();  // sound_editor.cpp, where the panel is a complete type
    ~SoundUi();
    SoundUi& operator=(SoundUi&&) noexcept;

    std::unique_ptr<SoundModel> model;
    std::unique_ptr<SoundPlayer> player;
    std::unique_ptr<SoundPanel> panel;

    // The sounds of the project, for the Open list: copied when the Files panel's listing is another.
    std::vector<std::string> files;
    std::uint64_t filesRevision = 0;  // ProjectBrowser::revision they were copied at, plus one; 0: never

    // The spectrogram's textures. A dropped one is destroyed some frames later, when no draw list holds it.
    struct Picture {
        std::uint32_t image = 0, view = 0;
        std::uint64_t dropped = 0;  // the frame it was dropped at
    };
    std::vector<Picture> pictures, dead;

    double lastPoll = -100.0;  // Editor::time_ of the last look at the file on disk
    std::uint64_t seen = 0;
};

}  // namespace fa::editor
