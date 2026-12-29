// The Level generator section of the Inspector (level_gen_panel.cpp): what it keeps between builds. The generation, the
// options and the files are level_gen_model.h's.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/toolui/text_editor.h"
#include "level_gen_model.h"

namespace fa::editor {

// The plan of a generated level as one texture: a square of `scale` pixels per cell, or one pixel for every `skip` x
// `skip` cells of a level too big for that. Made when what it shows changes, never per frame.
struct LevelGenPicture {
    std::uint32_t image = 0, view = 0;
    int scale = 0;       // pixels per drawn cell
    std::size_t of = 0;  // what it was made of (the preview and the solid tiles)
    std::size_t markers = 0;
};

struct LevelGenPixels {
    int width = 0, height = 0, scale = 1, skip = 1;
    std::vector<std::uint8_t> rgba;
};
// The picture of a preview, at most kLevelGenPictureSide pixels on its longer side. Empty when it has no cells.
inline constexpr int kLevelGenPictureSide = 1024;
LevelGenPixels level_gen_pixels(const LevelGenPreview& p, const std::vector<int>& solidTiles);

struct LevelGenUi {
    LevelGenSession session;
    LevelGenOptions options;
    std::string keepName = "generated", savePath = "levels/generated.json";
    std::string message;
    bool messageBad = false;
    std::string saveTarget, saveContent;  // the file Save asked about and what it would write
    bool askReplace = false;              // the "Replace <file>?" question is up
    std::vector<int> solid;               // solid tile numbers of the sample, for the colours of the plan
    std::string selId;                    // the selection `selTilemap` was read for
    bool selTilemap = false;              // the selected entity has a Tilemap
    bool sampleStale = true;              // read the sample again (a command, an undo, another sample)

    bool sectionOpen = false;  // the section itself (folded until asked for)
    bool moreOpen = false;     // "More options (JSON)"
    bool inSight = false;      // the section is on screen: a generation runs only while it is
    std::size_t shown = 0;     // of what the section says: another value builds it again
    int hoverCol = -1, hoverRow = -1;
    float previewWidth = 0.0f;  // of the plan at the last build, logical units
    std::string planId;         // the node of the plan, once it was declared
    toolui::TextEditor extra;
    LevelGenPicture picture;
};

// The strings of the section.
const Json& level_gen_strings();

}  // namespace fa::editor
