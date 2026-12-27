// What the editor keeps for its AI Assistant panel between builds (ai_editor.cpp).
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <unordered_map>
#include <vector>

#include "ai_panel_view.h"
#include "file_thumbnails.h"

namespace fa::editor {

struct AiDock {
    struct Stamp {  // of a picture's file, looked at again every few seconds
        std::uint64_t value = 1;
        double next = 0.0;
    };

    AiPanel panel;
    FileThumbnails thumbs;
    std::string root;  // the project the pictures are of
    std::unordered_map<std::string, Stamp> stamps;
    std::string large, largeHeld;  // the picture seen large: asked for by this build, and by the one before
    // What a build shows that the editor does not keep in that shape.
    std::string provider, configError;
    std::vector<AiChatRow> rows;
    std::vector<AiPanelCard> cards;
    std::vector<AiPanelLock> locks;
    // When to build again.
    bool dirty = true;           // a run's events arrived
    std::size_t seen = 0;        // a digest of the rest of what it shows
    std::size_t draftSize = 0;   // of the chat's unsent text, as the last build left it
    bool pickPicture = false;    // the system's file dialog was asked for: opened between builds
    float inputHeight = 0.0f;    // the field's height last given to or read from the panel
};

}  // namespace fa::editor
