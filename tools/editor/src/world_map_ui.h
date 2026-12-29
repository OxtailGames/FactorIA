// The state of the World Map section of the Inspector (world_map_section.cpp draws it, world_map_panel.cpp does the
// work): the painted map being edited (WorldMapModel), the jobs that turn it into terrain heights and overlays
// (WorldMapJob, WorldMapOverlayJob), the tiles of its picture (world_map_tiles.h), the brush the user picked and the
// stroke being drawn, on the canvas or on the 3D terrain. Lives inside the Editor; closing the project replaces it with a
// new one, which joins the threads.
#pragma once

#include <array>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "brush.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/toolui/widgets/canvas.h"
#include "fa/toolui/widgets/menus.h"
#include "world_map_job.h"
#include "world_map_model.h"
#include "world_map_tiles.h"

namespace fa::editor {

inline constexpr double kWorldMapPaintKept = 3.0;

// The questions the section asks before it acts.
enum class WorldMapAsk { None, Build, DiscardOpen, Generate };

// The text keys of the section ("editor.worldmap.*"), English.
const Json& world_map_strings();

struct WorldMapUi {
    // ---- the map
    std::string path;                      // the project path typed in the Open field
    std::string openPath;                  // the document the model was loaded from ("" = none)
    std::unique_ptr<WorldMapModel> model;  // null: no map is open
    std::unique_ptr<WorldMapJob> job;      // the terrain rebuild (made with the model)
    std::unique_ptr<WorldMapOverlayJob> overlayJob;
    // The painted maps being copied for the next request, a slice a frame (null: none): a change drops it and starts again.
    std::unique_ptr<WorldMapOverlayRequest> overlayCopy;
    std::size_t copyPixels = kWorldMapCopyPixels;  // pixels copied a frame for those workers (tests make it small)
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
    WorldMapAsk confirm = WorldMapAsk::None;
    // ---- the brush
    MapLayer layer = MapLayer::Elevation;
    MapTool tool = MapTool::Raise;
    BrushSettings brush{200.0f, 0.5f, 1.0f};          // radius in metres of the MAP
    std::array<float, 3> amount{0.05f, 0.05f, 1.0f};  // per layer (elevation, rainfall: 0..1 units, sculpt: metres)
    std::array<float, 3> value{0.5f, 0.5f, 0.0f};     // the Set tool's target
    // The brush has the viewport ("Paint in the viewport"): a build gives it, and another selection, another tool,
    // Escape, Play or closing the Inspector take it back.
    bool paint3d = false;
    std::string armedFor;          // what was selected when it was given
    std::uint32_t otherTools = 0;  // the voxel and level tools that were on then
    bool strokeSeen = false;       // a stroke in the last frame: the Escape that cancels it does nothing else
    // ---- the 2D view
    bool showRain = false, showBiomes = false, showRivers = false, showLakes = false;
    toolui::CanvasView view;  // in metres of the map, (0, 0) its north-west corner
    bool fitted = true;       // the whole map is in view: kept so while the width changes
    float viewWidth = 0.0f;   // of the canvas in the last build, logical units
    std::shared_ptr<toolui::CanvasTool> canvasTool;
    // The canvas has no items of its own: all it shows is drawn under and over them.
    std::shared_ptr<toolui::VectorCanvasModel> noItems = std::make_shared<toolui::VectorCanvasModel>();
    std::unique_ptr<MapTileWorker> worker;  // made with the map
    std::unique_ptr<MapTileCache> tiles;
    MapPyramid pyramid;
    int rainWidth = 0, rainHeight = 0;  // of the rainfall the worker has (0: it has none)
    // The worker's copy of the maps is given up after kWorldMapPaintKept seconds out of sight and filled again, a slice
    // a frame, when the picture is back.
    double unseenSince = -1.0;  // Editor::time_ it went out of sight (-1: in sight)
    bool paintFreed = false;    // the worker has no copy
    bool loading = false;       // it is being filled again
    int loadRow = 0, loadRainRow = 0;
    int wholeSends = 0;  // times all of the maps were quantised at once (the tests count it: once, at the open)
    std::uint64_t draws = 0;            // pictures of the canvas made
    std::uint64_t drawRevision = 1;     // moves when what the canvas draws changes
    Vec2 hover{};                       // the map metres under the mouse (2D or 3D), valid when hasHover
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
    bool buildRunning = false;    // a Build (not a stroke) is being computed: progress and Cancel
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
    // ---- the maps of the project, for the drop-down
    std::vector<toolui::DropOption> maps;  // the *.worldmap.json of the Project panel's list
    std::uint64_t mapsOf = 0;              // projBrowser_.revision + 1 they were found in (0: not yet)
    int mapsFound = 0;                     // times they were looked for (the tests count it)
    // ---- the section
    bool sectionOpen = false;
    bool newOpen = false;   // the New map form
    std::size_t shown = 0;  // of what the section says: another value builds it again
};

}  // namespace fa::editor
