// What the editor keeps for the Particles panel: the open document (particle_model.h), the playback of its preview
// (particle_preview.h) and the widgets' state (particle_panel.h). It lives inside the Editor; particle_editor.cpp fills
// and uses it.
#pragma once

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "inspector_drawers.h"
#include "particle_model.h"
#include "particle_panel.h"
#include "particle_preview.h"

namespace fa::editor {

struct ParticleUi {
    ParticleUi();
    ~ParticleUi();
    ParticleUi(const ParticleUi&) = delete;
    ParticleUi& operator=(const ParticleUi&) = delete;
    ParticleUi& operator=(ParticleUi&&) noexcept;

    std::unique_ptr<ParticleModel> model;      // made on first use
    std::unique_ptr<ParticlePreview> preview;  // ...with it
    std::unique_ptr<ParticlePanel> panel;      // never null
    ParticlePlayback play;
    std::string openError;  // why the file the user asked for could not be opened

    std::vector<std::string> files;  // the effect documents of the project
    std::uint64_t filesRevision = 0;
    AssetChoices assets;  // the textures and audio files the drop-downs offer

    double checkedAt = -100.0;  // the last look at the file on disk
    std::uint64_t seen = 0;
};

}  // namespace fa::editor
