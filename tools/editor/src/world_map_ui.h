// The state of the World Map panel (world_map_panel.cpp; Panels > World Map): the painted map being edited (WorldMapModel), the jobs that
// turn it into terrain heights and overlays (WorldMapJob, WorldMapOverlayJob), the brush the user picked and the stroke being drawn, in
// the 2D view or on the 3D terrain. Lives inside the Editor; closing the project replaces it with a new one, which joins the job
// threads.
#pragma once

#include <array>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "brush.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "world_map_job.h"
#include "world_map_model.h"

namespace fa::editor {

// The cells of the 2D view: a coarse picture of the map drawn as coloured rectangles (the panel makes no texture, so there is nothing to
// release when a project closes).
inline constexpr int kWorldMapViewCells = 96;

struct WorldMapUi {
    // ---- the map
    std::string path;                      // the project path typed in the Open field
    std::string openPath;                  // the document the model was loaded from ("" = none)
    std::unique_ptr<WorldMapModel> model;  // null: no map is open
    std::unique_ptr<WorldMapJob> job;      // the terrain rebuild (made with the model)
    std::unique_ptr<WorldMapOverlayJob> overlayJob;
    std::shared_ptr<const WorldMapOverlays> overlays;  // the newest overlays the job gave back
    bool overlaysStale = true;                         // the painting changed since the overlays were asked for
    bool overlaysAsked = false;                        // a request is in flight
    // ---- the target terrain
    std::string targetId;  // id of the Terrain entity the map builds ("" = the selected one)
    bool built = false;    // the job is configured for `builtHeightsId` and has been asked to build the whole terrain
    std::uint64_t builtHeightsId = 0;
    int builtSamples = 0;
    float builtOffset = 0.0f;  // the Terrain's heightOffset, heightScale and size the job was configured with
    float builtScale = 0.0f;
    Vec2 builtSize{0.0f, 0.0f};
    int confirm = 0;  // the question the modal asks (0 = none; the panel names the others)
    // ---- the brush
    MapLayer layer = MapLayer::Elevation;
    MapTool tool = MapTool::Raise;
    BrushSettings brush{200.0f, 0.5f, 1.0f};          // radius in metres of the MAP
    std::array<float, 3> amount{0.05f, 0.05f, 1.0f};  // per layer (elevation, rainfall: 0..1 units, sculpt: metres)
    std::array<float, 3> value{0.5f, 0.5f, 0.0f};     // the Set tool's target
    bool paint3d = true;                              // the viewport paints too (while the map is built)
    // ---- the 2D view
    bool showRain = false, showBiomes = false, showRivers = false, showLakes = false;
    Vec2 viewMin{};  // the screen corner and side (pixels) of the 2D view in the last frame (the autotest aims at it)
    float viewSide = 0.0f;
    std::vector<std::uint32_t> cellColours;  // kWorldMapViewCells squared ImU32, row 0 = north
    bool viewDirty = true;
    Vec2 hover{};  // the map metres under the mouse (2D or 3D), valid when hasHover
    bool hasHover = false;
    bool hover3d = false;  // the hover came from the viewport
    Vec3 hoverWorld{};     // the ground under the mouse in the viewport (3D hover)
    int ringSegments = 0;  // points of the 3D ring drawn in the last frame (the autotest reads it)
    // ---- the stroke being drawn
    BrushStroke stroke;
    MapBrush strokeBrush;  // the settings at the press
    bool strokeFrom3d = false;
    bool strokeChanged = false;  // a stamp changed a pixel
    WorldRect unsent;            // changed pixels (elevation) not given to the rebuild job yet
    double lastSend = -1e9;      // ImGui time of the last rebuild_region call made while the mouse was down
    bool jobWasBusy = false;
    int strokes = 0;  // strokes finished (the autotest reads it)
    // ---- the editor's undo
    std::vector<std::uint64_t> undoSerials, redoSerials;  // one per model history step, newest last
    std::uint64_t nextSerial = 1;
    // ---- status
    double rebuildStart = -1.0;   // ImGui time of the last stroke's end, while its tiles are pending
    double lastRebuildMs = -1.0;  // how long the last stroke took to reach the terrain (-1: none yet)
    int tilesApplied = 0;         // tiles written into the terrain since the map was opened
    std::string error;            // the last problem (shown red)
    std::string note;             // the last good news (shown dim)
    // ---- the New map form
    std::string newPath = "assets/maps/world.worldmap.json";
    float newSize = 2048.0f;
    int newSeed = 1;
    int newResolution = 129;
    bool newOverwrite = false;
};

}  // namespace fa::editor
