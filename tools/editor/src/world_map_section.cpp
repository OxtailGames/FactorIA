// The World Map section of the Inspector (of the level's row and of a Terrain3D entity; docs/BIG_WORLDS_WORLDMAP.md "The
// World Map section"): the map file and the New map form, the terrain it builds, the brush, the map as a canvas that is
// zoomed and panned and painted on, and the history. The work is world_map_panel.cpp, and the tiles of the canvas are
// world_map_tiles.h.

#include <algorithm>
#include <cmath>
#include <format>
#include <string>
#include <utility>
#include <vector>

#include "editor_internal.h"
#include "fa/scene/terrain.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/canvas.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "inspector_drawers.h"
#include "tool_parts.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::operator""_k;

namespace {

constexpr float kViewMinHeight = 160.0f, kViewMaxHeight = 440.0f;
constexpr int kMaxRiversDrawn = 300;
constexpr std::size_t kMaxRiverPoints = 80;  // points of one river drawn (a longer one is thinned)
constexpr std::size_t kMaxLakeSegments = 6000;
constexpr int kLoadPixels = 1 << 20;  // pixels quantised in one frame when the worker's copy is filled again
constexpr float kRingPoints = 48;

// The brush on the canvas. Canvas units are metres of the map.
class MapBrushTool : public toolui::CanvasTool {
public:
    std::function<bool(Vec2)> begin;
    std::function<void(Vec2, bool, bool)> move;
    std::function<bool(const toolui::FieldInput&)> keys;
    std::function<bool()> stroking;
    std::uint64_t stamp = 0;

    bool press(toolui::CanvasPoint at, std::uint8_t, int) override {
        return begin && begin(Vec2{static_cast<float>(at.x), static_cast<float>(at.y)});
    }
    void drag(toolui::CanvasPoint at, bool ended, bool cancelled) override {
        if (move) move(Vec2{static_cast<float>(at.x), static_cast<float>(at.y)}, ended, cancelled);
    }
    bool key(const toolui::FieldInput& input) override { return keys && keys(input); }
    bool wants_escape() const override { return stroking && stroking(); }
    std::uint64_t drawn() const override { return stamp; }
};

void mix(std::uint64_t& into, std::uint64_t value) {
    into ^= value + 0x9E3779B97F4A7C15ull + (into << 6) + (into >> 2);
}

// A square of one colour, for the legend.
void swatch(toolui::Ui& ui, std::string_view key, Color color) {
    toolui::NodeDesc node;
    node.kind = "canvas";
    node.role = toolui::Role::None;
    node.layout.width = node.layout.height = 10.0f;
    node.layout.shrink = 0.0f;
    node.decor.measured = true;  // its picture is made for the size it had: a first build asks for the next
    const Rect last = ui.last_rect(ui.child_id(key));
    auto picture = std::make_shared<toolui::Canvas>();
    picture->width = last.w;
    picture->height = last.h;
    toolui::CanvasOp box;
    box.kind = toolui::CanvasOp::Kind::Box;
    box.color = color;
    box.p[0] = {0.0f, 0.0f};
    box.p[1] = {last.w, last.h};
    picture->ops.push_back(box);
    node.canvas = std::move(picture);
    ui.leaf(key, node);
}

}  // namespace

const Json& world_map_strings() {
    static const Json table = Json::parse(R"json({"editor": {"panel": {"worldMap": "World map"}, "worldmap": {
        "about": "Paint the elevation, the rainfall and a sculpt layer of a world map; the terrain follows",
        "play": "Stop the game to edit the map: the brush changes the terrain.",
        "path": "Map file",
        "pathTip": "The project path of a *.worldmap.json, such as assets/maps/island.worldmap.json.",
        "open": "Open",
        "openTip": "Load the map and its pictures. Nothing is built into the terrain until Build.",
        "maps": "Maps",
        "mapsTip": "The world maps of the project (the Project panel's last scan).",
        "noMaps": "No *.worldmap.json in the project.",
        "new": "New map...",
        "newTip": "Write a blank map: the document and a 16-bit elevation picture.",
        "newPath": "Path",
        "newSize": "Size (m)",
        "newSeed": "Seed",
        "newPixels": "Pixels",
        "newPixelsTip": "Pixels a side of the blank elevation picture (a gentle island) the command writes next to the document.",
        "newReplace": "Replace existing files",
        "create": "Create",
        "createReplace": "Create (replace)",
        "createTip": "worldmap.create: writes the document and a blank 16-bit elevation picture, then opens it.",
        "info": "{width} x {height} pixels, {size} m, seed {seed}, height scale {scale} m{unsaved}",
        "save": "Save",
        "saveTip": "Write the painted pictures that changed and the document. The terrain's own heights are saved with the scene.",
        "saved": "Nothing to save.",
        "noMap": "No map is open. Open one, or make a new one.",
        "target": "Target terrain",
        "targetTip": "The Terrain3D entity the map builds and the viewport brush paints on.",
        "none": "(none)",
        "noTerrain": "No entity has a Terrain3D. terrain.create makes one.",
        "useSelected": "Use selected",
        "useSelectedTip": "Take the entity selected in the Hierarchy as the target (it needs a Terrain3D).",
        "useSelectedNone": "The selected entity has no Terrain3D.",
        "samples": "{samples} x {samples} samples, {width} x {depth} m, height scale {scale} m",
        "noHeights": "The heights cannot be used: {problem}",
        "sizeOff": "The terrain is not the size of the map: the map is stretched over it.",
        "rangeOff": "The terrain's height range (Terrain.heightOffset to heightOffset + heightScale) does not hold the map's heights (0 to its height scale): the highest ground would be cut off.",
        "fit": "Fit the terrain to the map",
        "fitTip": "Set the Terrain's size to the map's, heightOffset 0 and a heightScale with room for the detail (one undo step), as terrain.from_map does. Build again after.",
        "build": "Build terrain from the map...",
        "rebuild": "Rebuild terrain from the map...",
        "buildTip": "Replace every height of the target with the painted map plus its detail, on a worker. Until then strokes only change the 2D map. The build is in the terrain's own history (Console: terrain.undo), not on Ctrl+Z.",
        "buildNeeds": "It needs an open map and a target terrain.",
        "building": "Building the terrain",
        "cancel": "Cancel",
        "cancelTip": "Stop the build: the terrain keeps the heights it had.",
        "elevation": "Elevation",
        "elevationTip": "Paint the elevation (0..1 of the height scale): the terrain follows.",
        "rainfall": "Rainfall",
        "rainfallTip": "Paint the rainfall (0..1): it changes the moisture, so the biomes and the rain shadow, not the heights.",
        "sculpt": "Sculpt",
        "sculptTip": "Sculpt in metres on top of the generated terrain: repainting the elevation keeps it.",
        "raise": "Raise",
        "raiseTip": "Add `amount` under the brush.",
        "lower": "Lower",
        "lowerTip": "Subtract `amount` under the brush.",
        "smooth": "Smooth",
        "smoothTip": "Move each pixel towards the mean of its neighbours.",
        "set": "Set",
        "setTip": "Move each pixel towards `value` (with strength 1 and no falloff: to it).",
        "layer": "Layer",
        "tool": "Brush",
        "radius": "Radius (m)",
        "radiusTip": "Metres of the MAP (not of the terrain). [ and ] change it on the map and in the viewport.",
        "strength": "Strength",
        "strengthTip": "How much one stamp does. Shift+[ and Shift+] change it on the map and in the viewport.",
        "falloff": "Falloff",
        "falloffTip": "How soft the edge of the brush is.",
        "amount": "Amount",
        "amountMetres": "Amount (m)",
        "amountTip": "Per stamp at full strength: 0..1 of the height scale (or rainfall), or metres for the sculpt layer.",
        "value": "Value",
        "valueMetres": "Value (m)",
        "valueTip": "What Set moves towards: 0..1, or metres above (+) or below (-) the generated terrain for the sculpt layer (0 gives it back).",
        "paint": "Paint in the viewport",
        "paintTip": "While the terrain is built, a click in the viewport paints on the target terrain and does not select. A build turns it on; another selection, another tool, Escape, Play or closing the Inspector turn it off.",
        "paintNeeds": "Build the terrain from the map first.",
        "show": "Show",
        "rain": "Rain",
        "rainTip": "Tint the map with the painted rainfall.",
        "biomes": "Biomes",
        "biomesTip": "Colour each cell with its biome (computed on a worker at a reduced size).",
        "rivers": "Rivers",
        "riversTip": "Draw the rivers (computed on a worker at a reduced size).",
        "lakes": "Lakes",
        "lakesTip": "Draw the outline of every lake (computed on a worker at a reduced size).",
        "view": "World map",
        "viewTip": "Drag to paint. Ctrl or Cmd with the wheel zooms, the middle button or Space with a drag pans, Home shows the whole map.",
        "point": "Point at the map to read a position.",
        "position": "{x}, {z} m   elevation {elevation}",
        "undo": "Undo",
        "undoTip": "The editor's Undo (Ctrl+Z): the newest step, a stroke on this map or anything else.",
        "undoNone": "There is nothing to undo.",
        "redo": "Redo",
        "redoTip": "The editor's Redo (Ctrl+Y).",
        "redoNone": "There is nothing to redo.",
        "generate": "Generate full world...",
        "generateTip": "Save the map and run terrain.from_map on the target: the whole terrain, its layers, rivers, lakes and scatter, in one go.",
        "generateNeeds": "It needs an open map and a target terrain.",
        "generateMissing": "terrain.from_map is not registered in this build of the engine.",
        "askTitle": "World map",
        "askBuild": "Replace every height of the target terrain with the map? The terrain keeps the result in its own history (Console: terrain.undo), not on Ctrl+Z.",
        "askDiscard": "The open map has unsaved strokes. Discard them and open '{path}'?",
        "askGenerate": "Save the map and replace the target terrain with the whole generated world (terrain.from_map)? Ctrl+Z removes the entities it makes; the heights come back with terrain.undo (Console).",
        "askYes": "Yes",
        "askCancel": "Cancel"
    }}})json");
    return table;
}

// ---- the tiles ------------------------------------------------------------------------------------------------------

// All of the painted map to the worker.
void Editor::worldmap_send_whole() {
    WorldMapUi& W = worldMap_;
    if (!W.worker || !W.tiles || !W.model) return;
    const WorldGrid& elev = W.model->elevation();
    const WorldGrid& rain = W.model->rainfall();
    MapPaint paint;
    paint.w = elev.w;
    paint.h = elev.h;
    paint.elevation = map_quantize(elev, WorldRect{0, 0, elev.w, elev.h});
    paint.rainW = rain.empty() ? 0 : rain.w;
    paint.rainH = rain.empty() ? 0 : rain.h;
    if (!rain.empty()) paint.rain = map_quantize(rain, WorldRect{0, 0, rain.w, rain.h});
    W.rainWidth = paint.rainW;
    W.rainHeight = paint.rainH;
    ++W.wholeSends;
    W.pyramid.pixels = std::max(elev.w, elev.h);
    W.tiles->touched(W.pyramid, MapArea{}, W.worker->set_paint(std::move(paint)));
    ++W.drawRevision;
}

// The worker's copy again after release(): the layers at their size, then at most kLoadPixels of the model's pixels a
// call, as they are now (a change in between is sent as ever). Tiles are made once it is whole.
void Editor::worldmap_load_paint() {
    WorldMapUi& W = worldMap_;
    if (!W.worker || !W.model) return;
    const WorldGrid& elev = W.model->elevation();
    const WorldGrid& rain = W.model->rainfall();
    if (W.paintFreed) {
        W.paintFreed = false;
        W.loading = true;
        W.loadRow = W.loadRainRow = 0;
        W.worker->blank(false, elev.w, elev.h, 0);
        W.rainWidth = rain.empty() ? 0 : rain.w;
        W.rainHeight = rain.empty() ? 0 : rain.h;
        if (!rain.empty()) W.worker->blank(true, rain.w, rain.h, 0);
    }
    const bool heights = W.loadRow < elev.h;
    const WorldGrid& grid = heights ? elev : rain;
    int& row = heights ? W.loadRow : W.loadRainRow;
    if (row < grid.h) {
        const int rows = std::min(grid.h - row, std::max(1, kLoadPixels / std::max(grid.w, 1)));
        const WorldRect band{0, row, grid.w, rows};
        W.worker->patch(!heights, band, map_quantize(grid, band));
        row += rows;
    }
    if (W.loadRow >= elev.h && (rain.empty() || W.loadRainRow >= rain.h)) {
        W.loading = false;
        W.worker->resume();
        ++W.drawRevision;
    }
}

// The pixels of `rect` of a layer, after a change. The sculpt layer is not part of the picture.
void Editor::worldmap_send_paint(MapLayer layer, WorldRect rect) {
    WorldMapUi& W = worldMap_;
    if (!W.worker || !W.tiles || !W.model || layer == MapLayer::Sculpt) return;
    const bool rain = layer == MapLayer::Rainfall;
    const WorldGrid& grid = rain ? W.model->rainfall() : W.model->elevation();
    if (rain && !W.paintFreed && (grid.w != W.rainWidth || grid.h != W.rainHeight)) {
        // The map had no rainfall until now: the worker makes it (all default, which it has been drawing already).
        W.worker->blank(true, grid.w, grid.h, map_quantize_value(kDefaultRainfall));
        W.rainWidth = grid.w;
        W.rainHeight = grid.h;
    }
    const int x0 = std::clamp(rect.x, 0, grid.w), y0 = std::clamp(rect.y, 0, grid.h);
    const int x1 = std::clamp(rect.x + rect.w, 0, grid.w), y1 = std::clamp(rect.y + rect.h, 0, grid.h);
    if (x1 <= x0 || y1 <= y0 || grid.w < 2 || grid.h < 2) return;
    const WorldRect clipped{x0, y0, x1 - x0, y1 - y0};
    const std::uint64_t serial = W.worker->patch(rain, clipped, map_quantize(grid, clipped));
    ++W.drawRevision;  // the ring and the hover text follow even when the tiles do not change
    if (rain && !W.showRain) return;
    const float sx = 1.0f / static_cast<float>(grid.w - 1), sy = 1.0f / static_cast<float>(grid.h - 1);
    W.tiles->touched(W.pyramid,
                     MapArea{static_cast<float>(x0) * sx, static_cast<float>(y0) * sy, static_cast<float>(x1) * sx,
                             static_cast<float>(y1) * sy},
                     serial);
}

// What the colours of the tiles depend on besides the paint.
void Editor::worldmap_send_look() {
    WorldMapUi& W = worldMap_;
    ++W.drawRevision;
    if (!W.worker || !W.tiles || !W.model) return;
    auto look = std::make_shared<MapLook>();
    look->seaLevel = W.model->params().seaLevel;
    look->rain = W.showRain;
    if (W.showBiomes && W.overlays && W.overlays->resolution > 0) {
        look->biomeSide = W.overlays->resolution;
        look->biomes = W.overlays->biomes;
    }
    W.tiles->touched(W.pyramid, MapArea{}, W.worker->set_look(std::move(look)));
}

// ---- the section ----------------------------------------------------------------------------------------------------

void Editor::declare_world_map_section(toolui::Ui& ui, InspectorHost& host) {
    if (!engine_) return;
    WorldMapUi& W = worldMap_;
    const auto named = [&](std::string_view name, const std::string& node, bool enabled = true) {
        host.named(std::string(name), node, enabled);
    };
    const auto mark = [&](std::string_view name, std::string_view key, bool enabled = true) {
        named(name, ui.child_id(key), enabled);
    };
    const auto press = [&](std::string_view key, std::string_view agent, const Text& name, const Text& tip,
                           bool enabled = true, const Text& reason = {}) {
        toolui::ButtonProps p;
        p.name = name;
        p.tooltip = tip;
        p.enabled = enabled;
        p.reason = reason;
        mark(agent, key, enabled);
        return toolui::button(ui, key, p).clicked;
    };

    toolui::SectionProps head;
    head.name = "editor.panel.worldMap"_k;
    head.tooltip = "editor.worldmap.about"_k;
    head.open = W.sectionOpen;
    named("wm:section", ui.child_id("fold") + "/header");
    const toolui::SectionResult section = toolui::section_begin(ui, "fold", head);
    if (section.changed) {
        W.sectionOpen = section.open;
        ui.invalidate();
    }
    if (!section.open) {
        toolui::section_end(ui, section);
        return;
    }
    if (play_ != PlayState::Edit) {
        panel_note(ui, "play", "editor.worldmap.play"_k);
        toolui::section_end(ui, section);
        return;
    }
    if (W.targetId.empty() && W.model) {  // follows the selection until the user picks one
        const Entity e = worldmap_target();
        if (!e.is_null()) W.targetId = world().id_of(e);
    }

    declare_world_map_file(ui, host);
    declare_world_map_target(ui, host);
    declare_world_map_brush(ui, host);
    declare_world_map_view(ui, host);

    // ---- history, status, generate
    ui.row("history", panel_wrapping_row());
    if (press("undo", "wm:undo", "editor.worldmap.undo"_k, "editor.worldmap.undoTip"_k, !undo_.empty(),
              "editor.worldmap.undoNone"_k))
        step_scene(false);
    if (press("redo", "wm:redo", "editor.worldmap.redo"_k, "editor.worldmap.redoTip"_k, !redo_.empty(),
              "editor.worldmap.redoNone"_k))
        step_scene(true);
    ui.close();
    if (W.model) {
        const int pending = W.job ? W.job->pending_tiles() : 0;
        std::string status = std::format("{} strokes, {} undoable", W.strokes, W.undoSerials.size());
        if (!W.built)
            status += "; terrain not built";
        else if (pending > 0)
            status += std::format("; {} tiles pending", pending);
        else
            status += "; terrain up to date";
        if (W.lastRebuildMs >= 0.0) status += std::format("; last rebuild {:.0f} ms", W.lastRebuildMs);
        mark("wm:status", "status");
        panel_note(ui, "status", literal_text(status));
    }
    if (!W.error.empty()) {
        mark("wm:error", "error");
        panel_note(ui, "error", literal_text(W.error), true);
    } else if (!W.note.empty()) {
        panel_note(ui, "note", literal_text(W.note));
    }
    const CommandInfo* gen = engine_->commands().info("terrain.from_map");
    const bool canGen = gen && W.model && !worldmap_target().is_null();
    if (press("generate", "wm:generate", "editor.worldmap.generate"_k, "editor.worldmap.generateTip"_k, canGen,
              gen ? "editor.worldmap.generateNeeds"_k : "editor.worldmap.generateMissing"_k))
        W.confirm = WorldMapAsk::Generate;

    // ---- the question
    if (W.confirm != WorldMapAsk::None) {
        toolui::DialogProps props;
        props.title = "editor.worldmap.askTitle"_k;
        props.message = W.confirm == WorldMapAsk::Build ? Text("editor.worldmap.askBuild"_k)
                        : W.confirm == WorldMapAsk::Generate
                            ? Text("editor.worldmap.askGenerate"_k)
                            : Text("editor.worldmap.askDiscard"_k, Json{{"path", W.path}});
        props.buttons = {{"cancel", "editor.worldmap.askCancel"_k, false, true},
                         {"yes", "editor.worldmap.askYes"_k, false, false, true}};
        toolui::DialogResult result = toolui::dialog_begin(ui, "ask", props);
        toolui::dialog_end(ui, props, result);
        if (result.node != toolui::kNoNode) {
            const auto nodes = ui.nodes();
            for (std::size_t i = std::size_t(result.node); i < nodes.size(); ++i) {
                if (nodes[i].id.ends_with("/buttons/cancel")) named("wm:confirm:cancel", std::string(nodes[i].id));
                if (nodes[i].id.ends_with("/buttons/yes")) named("wm:confirm:yes", std::string(nodes[i].id));
            }
        }
        if (result.chosen == "yes") {
            const WorldMapAsk ask = std::exchange(W.confirm, WorldMapAsk::None);
            worldmap_answer(ask);
            ui.invalidate();
        } else if (result.chosen == "cancel") {
            W.confirm = WorldMapAsk::None;
            ui.invalidate();
        }
    }
    toolui::section_end(ui, section);
}

void Editor::worldmap_answer(WorldMapAsk ask) {
    WorldMapUi& W = worldMap_;
    if (ask == WorldMapAsk::Build) {
        worldmap_build();
    } else if (ask == WorldMapAsk::DiscardOpen) {
        worldmap_open(W.path);
    } else if (ask == WorldMapAsk::Generate && !worldmap_target().is_null() && worldmap_save()) {
        std::string err;
        const Json args = Json::object({{"entity", world().id_of(worldmap_target())}, {"map", W.openPath}});
        edit_command("worldmap:generate", "terrain.from_map", args, &err, true);
        if (!err.empty()) {
            W.error = "terrain.from_map: " + err;
        } else {
            W.note = "terrain.from_map ran. Press Build to paint on the terrain again.";
            W.built = false;
            if (W.job) W.job->cancel();
        }
    }
}

void Editor::worldmap_create() {
    WorldMapUi& W = worldMap_;
    const Json args = Json::object({{"path", W.newPath},
                                    {"size", static_cast<double>(W.newSize)},
                                    {"seed", std::clamp(W.newSeed, 0, 1000000000)},
                                    {"resolution", std::clamp(W.newResolution, 2, 4096)},
                                    {"overwrite", W.newOverwrite}});
    const CommandResult res = engine_->commands().call("worldmap.create", args);
    after_command("worldmap.create", args, res);
    if (!res.ok) {
        W.error = "worldmap.create: " + command_error_text(res.error);
        return;
    }
    project_files_changed();
    W.path = W.newPath;
    if (W.model && W.model->unsaved())
        W.note = "Created " + W.newPath + ". Press Open to switch to it (the open map has unsaved strokes).";
    else
        worldmap_open(W.path);
}

// The map file: its path, the maps of the project, the New map form and what is open.
void Editor::declare_world_map_file(toolui::Ui& ui, InspectorHost& host) {
    WorldMapUi& W = worldMap_;
    const auto mark = [&](std::string_view name, std::string_view key, bool enabled = true) {
        host.named(std::string(name), ui.child_id(key), enabled);
    };
    const auto press = [&](std::string_view key, std::string_view agent, const Text& name, const Text& tip,
                           bool enabled = true) {
        mark(agent, key, enabled);
        return tool_button(ui, key, name, tip, enabled);
    };
    const auto text = [&](std::string_view key, std::string_view agent, const Text& name, std::string& value,
                          const Text& tip) {
        toolui::TextFieldProps p;
        p.name = name;
        p.value = value;
        p.tooltip = tip;
        p.layout = tool_field_layout();
        mark(agent, key);
        const toolui::TextFieldResult r = toolui::text_field(ui, key, p);
        if (r.value != value) value = r.value;
    };

    tool_row(ui, "file", "editor.worldmap.path"_k);
    text("path", "wm:path", "editor.worldmap.path"_k, W.path, "editor.worldmap.pathTip"_k);
    if (press("open", "wm:open", "editor.worldmap.open"_k, "editor.worldmap.openTip"_k)) {
        if (W.model && W.model->unsaved())
            W.confirm = WorldMapAsk::DiscardOpen;
        else
            worldmap_open(W.path);
        ui.invalidate();
    }
    ui.close();

    ui.row("pick", panel_wrapping_row());
    {
        toolui::DropDownProps p;
        p.name = "editor.worldmap.maps"_k;
        p.tooltip = "editor.worldmap.mapsTip"_k;
        if (!projBrowser_.scanned || projBrowser_.stale)
            projBrowser_.wanted = true;  // also with the Project panel hidden
        // Looked for when the list of files is another, not in every build (a brush dragged builds in every frame).
        if (W.mapsOf != projBrowser_.revision + 1) {
            W.mapsOf = projBrowser_.revision + 1;
            ++W.mapsFound;
            W.maps.clear();
            for (const BrowserFile& f : projBrowser_.listing.files)
                if (f.path.ends_with(".worldmap.json")) W.maps.push_back({.key = f.path, .name = literal_text(f.path)});
        }
        p.options = W.maps;
        p.enabled = !W.maps.empty();
        p.reason = "editor.worldmap.noMaps"_k;
        p.value = W.path;
        p.layout = tool_field_layout();
        mark("wm:maps", "maps", p.enabled);
        const auto r = toolui::drop_down(ui, "maps", p);
        if (r.changed) {
            W.path = r.value;
            ui.invalidate();
        }
    }
    mark("wm:new", "new");
    if (tool_toggle(ui, "new", "editor.worldmap.new"_k, W.newOpen, "editor.worldmap.newTip"_k)) {
        W.newOpen = !W.newOpen;
        ui.invalidate();
    }
    ui.close();

    if (W.newOpen) {
        tool_row(ui, "newPath", "editor.worldmap.newPath"_k);
        text("field", "wm:new:path", "editor.worldmap.newPath"_k, W.newPath, "editor.worldmap.pathTip"_k);
        ui.close();
        tool_row(ui, "newSize", "editor.worldmap.newSize"_k);
        mark("wm:new:size", "field");
        tool_number(ui, "field", "editor.worldmap.newSize"_k, W.newSize, 1.0f, 1000000.0f, 0, {});
        ui.close();
        const auto whole = [&](std::string_view row, std::string_view agent, const Text& name, int& value, int lo,
                               int hi, const Text& tip) {
            tool_row(ui, row, name);
            toolui::NumberFieldProps p;
            p.name = name;
            p.value = value;
            p.min = lo;
            p.max = hi;
            p.step = 1.0;
            p.decimals = 0;
            p.tooltip = tip;
            p.layout = tool_field_layout();
            mark(agent, "field");
            const toolui::NumberFieldResult r = toolui::number_field(ui, "field", p);
            if (r.changed && std::isfinite(r.value))
                value = static_cast<int>(std::llround(std::clamp(r.value, double(lo), double(hi))));
            ui.close();
        };
        whole("newSeed", "wm:new:seed", "editor.worldmap.newSeed"_k, W.newSeed, 0, 1000000000, {});
        whole("newPixels", "wm:new:pixels", "editor.worldmap.newPixels"_k, W.newResolution, 2, 4096,
              "editor.worldmap.newPixelsTip"_k);
        ui.row("newActions", panel_wrapping_row());
        mark("wm:new:replace", "replace");
        if (tool_check(ui, "replace", "editor.worldmap.newReplace"_k, W.newOverwrite, {})) ui.invalidate();
        // Replacing is the person's: its button has another name.
        const bool replaces = W.newOverwrite;
        if (press(replaces ? "create-replace" : "create", replaces ? "wm:create:replace" : "wm:create",
                  replaces ? "editor.worldmap.createReplace"_k : "editor.worldmap.create"_k,
                  "editor.worldmap.createTip"_k)) {
            worldmap_create();
            ui.invalidate();
        }
        ui.close();
    }

    if (W.model) {
        const WorldMapModel& m = *W.model;
        panel_note(ui, "open-path", literal_text(W.openPath), false, true, false);
        panel_note(ui, "info",
                   Text("editor.worldmap.info"_k, Json{{"width", m.elevation().w},
                                                       {"height", m.elevation().h},
                                                       {"size", std::format("{:.0f}", m.size())},
                                                       {"seed", std::format("{}", m.doc().seed)},
                                                       {"scale", std::format("{:.0f}", m.doc().heightScale)},
                                                       {"unsaved", m.unsaved() ? "  (unsaved)" : ""}}));
        ui.row("saving", panel_wrapping_row());
        if (press("save", "wm:save", "editor.worldmap.save"_k, "editor.worldmap.saveTip"_k, m.unsaved())) {
            worldmap_save();
            ui.invalidate();
        }
        ui.close();
    } else {
        panel_note(ui, "no-map", "editor.worldmap.noMap"_k);
    }
}

// The terrain the map builds, the fit of its range and size, and the build.
void Editor::declare_world_map_target(toolui::Ui& ui, InspectorHost& host) {
    WorldMapUi& W = worldMap_;
    const auto mark = [&](std::string_view name, std::string_view key, bool enabled = true) {
        host.named(std::string(name), ui.child_id(key), enabled);
    };
    const auto retarget = [&](const std::string& id) {
        if (id == W.targetId) return;
        W.targetId = id;
        W.built = false;
        if (W.job) W.job->cancel();
        ui.invalidate();
    };
    const Entity cur = worldmap_target();

    tool_row(ui, "target", "editor.worldmap.target"_k);
    {
        toolui::DropDownProps p;
        p.name = "editor.worldmap.target"_k;
        p.tooltip = "editor.worldmap.targetTip"_k;
        std::vector<toolui::DropOption> terrains;
        for (const Entity t : world().entities_with<Terrain3D>())
            terrains.push_back({.key = world().id_of(t), .name = literal_text(world().info(t).name)});
        p.options = terrains;
        p.enabled = !terrains.empty();
        p.reason = "editor.worldmap.noTerrain"_k;
        p.value = cur.is_null() ? std::string() : world().id_of(cur);
        p.layout = tool_field_layout();
        mark("wm:target", "combo", p.enabled);
        const auto r = toolui::drop_down(ui, "combo", p);
        if (r.changed) retarget(r.value);
    }
    {
        const Entity sel = selected();
        const bool fits = !sel.is_null() && world().has<Terrain3D>(sel);
        toolui::ButtonProps p;
        p.name = "editor.worldmap.useSelected"_k;
        p.tooltip = "editor.worldmap.useSelectedTip"_k;
        p.enabled = fits;
        p.reason = "editor.worldmap.useSelectedNone"_k;
        mark("wm:target:selected", "selected", fits);
        if (toolui::button(ui, "selected", p).clicked && fits) retarget(world().id_of(sel));
    }
    ui.close();

    const Entity target = worldmap_target();
    if (!target.is_null()) {
        std::string problem;
        const std::shared_ptr<TerrainHeights> h = world().terrain().heights(world(), target, &problem);
        const Terrain3D* tc = world().get<Terrain3D>(target);
        if (h && tc)
            panel_note(ui, "samples",
                       Text("editor.worldmap.samples"_k, Json{{"samples", h->samples},
                                                              {"width", std::format("{:.0f}", tc->size.x)},
                                                              {"depth", std::format("{:.0f}", tc->size.y)},
                                                              {"scale", std::format("{:.0f}", tc->heightScale)}}));
        else
            panel_note(ui, "no-heights",
                       Text("editor.worldmap.noHeights"_k,
                            Json{{"problem", problem.empty() ? std::string("no heightmap") : problem}}),
                       true);
        if (W.model && tc && h) {
            const WorldMapParams& params = W.model->params();
            const float want = default_height_mapping(params).scale;
            const float size = W.model->size();
            const bool sizeOff = std::fabs(tc->size.x - size) > 0.5f || std::fabs(tc->size.y - size) > 0.5f;
            // terrain.create puts the range at -scale/2 .. +scale/2: the heights of the map (0 .. its height scale)
            // would clip at the top.
            const bool rangeOff =
                tc->heightOffset > 0.5f || tc->heightOffset + tc->heightScale < params.heightScale * 0.99f;
            if (sizeOff || rangeOff) {
                panel_note(ui, "off", sizeOff ? "editor.worldmap.sizeOff"_k : "editor.worldmap.rangeOff"_k, false, true,
                           false);
                ui.row("fitting", panel_wrapping_row());
                mark("wm:fit", "fit");
                if (tool_button(ui, "fit", "editor.worldmap.fit"_k, "editor.worldmap.fitTip"_k)) {
                    // The same Terrain fields terrain.from_map sets.
                    const Json fields =
                        Json::object({{"size", Json::array({static_cast<double>(size), static_cast<double>(size)})},
                                      {"heightScale", static_cast<double>(std::max(tc->heightScale, want))},
                                      {"heightOffset", 0.0}});
                    std::string err;
                    edit_command(
                        "worldmap:fit", "scene.set_component",
                        Json::object({{"id", world().id_of(target)}, {"component", "Terrain"}, {"fields", fields}}),
                        &err);
                    if (!err.empty()) W.error = "Fit: " + err;
                    W.built = false;  // the mapping of the build changed: build again
                    ui.invalidate();
                }
                ui.close();
            }
        }
    }

    const bool canBuild = W.model && !worldmap_target().is_null();
    ui.row("building", panel_wrapping_row());
    {
        toolui::ButtonProps p;
        p.name = W.built ? "editor.worldmap.rebuild"_k : "editor.worldmap.build"_k;
        p.tooltip = "editor.worldmap.buildTip"_k;
        p.enabled = canBuild;
        p.reason = "editor.worldmap.buildNeeds"_k;
        mark("wm:build", "build", canBuild);
        if (toolui::button(ui, "build", p).clicked && canBuild) {
            W.confirm = WorldMapAsk::Build;
            ui.invalidate();
        }
    }
    ui.close();
    if (worldmap_building()) {
        toolui::ProgressProps p;
        p.name = "editor.worldmap.building"_k;
        p.value = W.job->progress();
        toolui::progress(ui, "progress", p);
        ui.row("cancelling", panel_wrapping_row());
        mark("wm:build:cancel", "cancel");
        if (tool_button(ui, "cancel", "editor.worldmap.cancel"_k, "editor.worldmap.cancelTip"_k)) {
            worldmap_cancel_build();
            ui.invalidate();
        }
        ui.close();
    }
}

void Editor::declare_world_map_brush(toolui::Ui& ui, InspectorHost& host) {
    WorldMapUi& W = worldMap_;
    const auto mark = [&](std::string_view name, std::string_view key, bool enabled = true) {
        host.named(std::string(name), ui.child_id(key), enabled);
    };
    const auto choice = [&](std::string_view key, std::string_view agent, const Text& name, const Text& tip, bool on) {
        mark(agent, key);
        const bool pressed = tool_toggle(ui, key, name, on, tip);
        if (pressed) ui.invalidate();
        return pressed;
    };

    tool_row(ui, "layers", "editor.worldmap.layer"_k);
    if (choice("elevation", "wm:layer:elevation", "editor.worldmap.elevation"_k, "editor.worldmap.elevationTip"_k,
               W.layer == MapLayer::Elevation))
        W.layer = MapLayer::Elevation;
    if (choice("rainfall", "wm:layer:rainfall", "editor.worldmap.rainfall"_k, "editor.worldmap.rainfallTip"_k,
               W.layer == MapLayer::Rainfall))
        W.layer = MapLayer::Rainfall;
    if (choice("sculpt", "wm:layer:sculpt", "editor.worldmap.sculpt"_k, "editor.worldmap.sculptTip"_k,
               W.layer == MapLayer::Sculpt))
        W.layer = MapLayer::Sculpt;
    ui.close();
    tool_row(ui, "tools", "editor.worldmap.tool"_k);
    if (choice("raise", "wm:tool:raise", "editor.worldmap.raise"_k, "editor.worldmap.raiseTip"_k,
               W.tool == MapTool::Raise))
        W.tool = MapTool::Raise;
    if (choice("lower", "wm:tool:lower", "editor.worldmap.lower"_k, "editor.worldmap.lowerTip"_k,
               W.tool == MapTool::Lower))
        W.tool = MapTool::Lower;
    if (choice("smooth", "wm:tool:smooth", "editor.worldmap.smooth"_k, "editor.worldmap.smoothTip"_k,
               W.tool == MapTool::Smooth))
        W.tool = MapTool::Smooth;
    if (choice("set", "wm:tool:set", "editor.worldmap.set"_k, "editor.worldmap.setTip"_k, W.tool == MapTool::Set))
        W.tool = MapTool::Set;
    ui.close();

    const float largest =
        std::min(W.model ? std::max(kBrushMinRadius, 0.5f * W.model->size()) : kBrushMaxRadius, kBrushMaxRadius);
    brush_clamp(W.brush, largest);
    const auto number = [&](std::string_view row, std::string_view agent, const Text& name, float& value, float lo,
                            float hi, int decimals, const Text& tip) {
        tool_row(ui, row, name);
        mark(agent, "field");
        if (tool_number(ui, "field", name, value, lo, hi, decimals, tip)) ++W.drawRevision;
        ui.close();
    };
    const auto slide = [&](std::string_view row, std::string_view agent, const Text& name, float& value, float lo,
                           float hi, int decimals, const Text& tip) {
        tool_row(ui, row, name);
        mark(agent, "field");
        tool_slider(ui, "field", name, value, lo, hi, 0.0, decimals, tip);
        ui.close();
    };
    number("radius", "wm:radius", "editor.worldmap.radius"_k, W.brush.radius, kBrushMinRadius, largest, 1,
           "editor.worldmap.radiusTip"_k);
    slide("strength", "wm:strength", "editor.worldmap.strength"_k, W.brush.strength, 0.01f, 1.0f, 2,
          "editor.worldmap.strengthTip"_k);
    slide("falloff", "wm:falloff", "editor.worldmap.falloff"_k, W.brush.falloff, 0.0f, 1.0f, 2,
          "editor.worldmap.falloffTip"_k);
    const auto li = static_cast<std::size_t>(W.layer);
    const bool metres = W.layer == MapLayer::Sculpt;
    if (W.tool == MapTool::Raise || W.tool == MapTool::Lower)
        number("amount", "wm:amount", metres ? "editor.worldmap.amountMetres"_k : "editor.worldmap.amount"_k,
               W.amount[li], 0.001f, metres ? 100.0f : 1.0f, 3, "editor.worldmap.amountTip"_k);
    if (W.tool == MapTool::Set) {
        if (metres)
            number("value", "wm:value", "editor.worldmap.valueMetres"_k, W.value[li], -1000.0f, 1000.0f, 2,
                   "editor.worldmap.valueTip"_k);
        else
            slide("value", "wm:value", "editor.worldmap.value"_k, W.value[li], 0.0f, 1.0f, 3,
                  "editor.worldmap.valueTip"_k);
    }

    ui.row("viewport", panel_wrapping_row());
    {
        const bool can = W.model && W.built && !worldmap_target().is_null();
        toolui::CheckboxProps p;
        p.name = "editor.worldmap.paint"_k;
        p.value = W.paint3d && can ? toolui::CheckState::On : toolui::CheckState::Off;
        p.tooltip = "editor.worldmap.paintTip"_k;
        p.enabled = can;
        p.reason = "editor.worldmap.paintNeeds"_k;
        mark("wm:paint3d", "paint", can);
        const toolui::CheckResult r = toolui::checkbox(ui, "paint", p);
        if (r.changed && can) {
            worldmap_arm(r.checked);
            ui.invalidate();
        }
    }
    ui.close();
}

// The map: what is shown on it, the canvas, what is under the pointer and the legend of the biomes.
void Editor::declare_world_map_view(toolui::Ui& ui, InspectorHost& host) {
    WorldMapUi& W = worldMap_;
    const auto mark = [&](std::string_view name, std::string_view key, bool enabled = true) {
        host.named(std::string(name), ui.child_id(key), enabled);
    };
    const auto toggle = [&](std::string_view key, std::string_view agent, const Text& name, const Text& tip, bool& on) {
        mark(agent, key);
        if (!tool_toggle(ui, key, name, on, tip)) return;
        on = !on;
        worldmap_send_look();
        worldmap_request_overlays();
        ui.invalidate();
    };
    tool_row(ui, "show", "editor.worldmap.show"_k);
    toggle("rain", "wm:ov:rain", "editor.worldmap.rain"_k, "editor.worldmap.rainTip"_k, W.showRain);
    toggle("biomes", "wm:ov:biomes", "editor.worldmap.biomes"_k, "editor.worldmap.biomesTip"_k, W.showBiomes);
    toggle("rivers", "wm:ov:rivers", "editor.worldmap.rivers"_k, "editor.worldmap.riversTip"_k, W.showRivers);
    toggle("lakes", "wm:ov:lakes", "editor.worldmap.lakes"_k, "editor.worldmap.lakesTip"_k, W.showLakes);
    ui.close();
    if (!W.model || !W.worker || !W.tiles) return;
    if (W.overlays && !W.overlays->problems.empty())
        panel_note(ui, "problem", literal_text(W.overlays->problems.front()), false, true, false);

    if (!W.canvasTool) {
        auto tool = std::make_shared<MapBrushTool>();
        tool->begin = [this](Vec2 at) { return worldmap_canvas_press(at); };
        tool->move = [this](Vec2 at, bool ended, bool cancelled) { worldmap_canvas_drag(at, ended, cancelled); };
        tool->keys = [this](const toolui::FieldInput& input) { return worldmap_canvas_key(input); };
        tool->stroking = [this] { return worldMap_.stroke.active() && !worldMap_.strokeFrom3d; };
        W.canvasTool = std::move(tool);
    }
    const float mapSize = W.model->size();
    const float scale = std::max(ui.scale(), 0.01f);
    const float width = W.viewWidth > 0.0f ? W.viewWidth : 260.0f;
    const float height = std::clamp(width, kViewMinHeight, kViewMaxHeight);
    const double fit = static_cast<double>(std::min(width, height)) / static_cast<double>(mapSize);

    // What is under the pointer: before the canvas, which draws the ring there.
    // A press on the map leaves the keyboard on it (Escape takes a stroke back, the brackets change the brush): the
    // Inspector itself takes none.
    toolui::NodeDesc keys;
    keys.kind = "mapKeys";
    keys.input.keepsKeyboard = true;
    keys.layout.shrink = 0.0f;
    ui.open("view-keys", keys);
    const std::string node = ui.child_id("view");
    {
        const toolui::Response response = ui.response(node);
        const double zoomX = std::max(W.view.zoomX, 1e-9), zoomY = std::max(W.view.zoomY, 1e-9);
        if (response.hovered || (W.stroke.active() && !W.strokeFrom3d)) {
            const Vec2 at{static_cast<float>(W.view.x + response.pointer.x / zoomX),
                          static_cast<float>(W.view.y + response.pointer.y / zoomY)};
            if (at.x >= 0.0f && at.y >= 0.0f && at.x <= mapSize && at.y <= mapSize) {
                W.hover = at;
                W.hasHover = true;
                W.hover3d = false;
            } else if (!W.hover3d) {
                W.hasHover = false;
            }
        } else if (!W.hover3d) {
            W.hasHover = false;
        }
    }
    auto* tool = static_cast<MapBrushTool*>(W.canvasTool.get());
    std::uint64_t stamp = 1;
    mix(stamp, std::hash<float>{}(W.hasHover && !W.hover3d ? W.hover.x : -1.0f));
    mix(stamp, std::hash<float>{}(W.hasHover && !W.hover3d ? W.hover.y : -1.0f));
    mix(stamp, std::hash<float>{}(W.brush.radius));
    tool->stamp = stamp;

    toolui::VectorCanvasModel& none = *W.noItems;
    toolui::CanvasViewProps p;
    p.name = "editor.worldmap.view"_k;
    p.tooltip = "editor.worldmap.viewTip"_k;
    p.model = &none;
    p.view = &W.view;
    p.tool = tool;
    p.grid = p.multiple = p.movable = false;
    p.wheelPasses = true;
    p.limits.minZoomX = p.limits.minZoomY = fit * 0.5;
    p.limits.maxZoomX = p.limits.maxZoomY =
        std::max(fit * 2.0, 32.0 * static_cast<double>(std::max(W.pyramid.pixels - 1, 1)) / mapSize);
    p.layout.height = height;
    p.layout.shrink = 0.0f;
    p.drawRevision = W.drawRevision;
    p.constrain = [&W, mapSize, scale](toolui::CanvasView& view, Vec2 sizePx) {
        const double w = static_cast<double>(sizePx.x / scale), h = static_cast<double>(sizePx.y / scale);
        if (view.request != toolui::CanvasRequest::None) {
            W.fitted = true;
            view.request = toolui::CanvasRequest::None;
        }
        if (W.fitted) {
            view.zoomX = view.zoomY = std::min(w, h) / mapSize;
            view.x = (mapSize - w / view.zoomX) * 0.5;
            view.y = (mapSize - h / view.zoomY) * 0.5;
            return;
        }
        // The middle of what is seen stays on the map.
        const double halfX = w * 0.5 / view.zoomX, halfY = h * 0.5 / view.zoomY;
        view.x = std::clamp(view.x + halfX, 0.0, static_cast<double>(mapSize)) - halfX;
        view.y = std::clamp(view.y + halfY, 0.0, static_cast<double>(mapSize)) - halfY;
    };
    p.underlay = [&W, mapSize](toolui::CanvasPainter& painter) {
        const toolui::CanvasTransform& t = painter.transform();
        const Rect whole = t.to_px(toolui::CanvasRect{0.0, 0.0, mapSize, mapSize});
        const toolui::CanvasRect seen = painter.visible();
        const MapArea area{static_cast<float>(seen.x / mapSize), static_cast<float>(seen.y / mapSize),
                           static_cast<float>(seen.right() / mapSize), static_cast<float>(seen.bottom() / mapSize)};
        const int level = W.pyramid.level_for(whole.w);
        const MapTileKey base{W.pyramid.top(), 0, 0};
        std::vector<MapTileKey> keys = map_tiles_in(W.pyramid, level, area);
        if (level != base.level) keys.insert(keys.begin(), base);
        std::vector<MapTileKey> missing = W.tiles->missing(keys, ++W.draws);
        if (!missing.empty()) W.worker->want(W.pyramid, std::move(missing));
        for (const MapTileKey& key : keys) {
            const MapTileCache::Entry* entry = W.tiles->find(key);
            if (!entry || entry->view == 0) continue;
            const MapArea a = W.pyramid.area(key);
            toolui::CanvasImage image;
            image.rect = t.to_px(
                toolui::CanvasRect{a.u0 * mapSize, a.v0 * mapSize, (a.u1 - a.u0) * mapSize, (a.v1 - a.v0) * mapSize});
            image.view = entry->view;
            painter.px_image(image);
        }
    };
    p.overlay = [&W, mapSize](toolui::CanvasPainter& painter) {
        const toolui::CanvasTransform& t = painter.transform();
        if (W.overlays && W.overlays->resolution > 1) {
            const WorldMapOverlays& ov = *W.overlays;
            const float k = mapSize / static_cast<float>(ov.resolution - 1);
            const auto point = [k](Vec2 v) { return toolui::CanvasPoint{v.x * k, v.y * k}; };
            if (W.showLakes) {
                std::size_t drawn = 0;
                const Color lake = Color::rgba8(60, 200, 255, 255);
                for (const LakeOutline& outline : ov.lakeOutlines)
                    for (const auto& s : outline.segments) {
                        if (drawn >= kMaxLakeSegments) break;
                        const toolui::CanvasPoint a = point(s.first), b = point(s.second);
                        if (!painter.visible(toolui::CanvasRect::between(a, b))) continue;
                        painter.line(a, b, lake, 1.5f);
                        ++drawn;
                    }
            }
            if (W.showRivers) {
                int rivers = 0;
                const Color water = Color::rgba8(40, 120, 255, 255);
                std::vector<Vec2> path;
                for (const RiverPath& river : ov.rivers) {
                    if (++rivers > kMaxRiversDrawn) break;
                    const std::size_t count = river.points.size();
                    if (count < 2) continue;
                    const std::size_t stride =
                        std::max<std::size_t>(1, (count + kMaxRiverPoints - 1) / kMaxRiverPoints);
                    path.clear();
                    for (std::size_t i = 0; i < count; i += stride) path.push_back(t.to_px(point(river.points[i])));
                    path.push_back(t.to_px(point(river.points.back())));
                    painter.px_path(path, water, rivers <= 8 ? 2.0f : 1.2f);
                }
            }
        }
        painter.border(toolui::CanvasRect{0.0, 0.0, mapSize, mapSize}, Color::rgba8(255, 255, 255, 80));
        if (W.hasHover && !W.hover3d) {
            const bool mine = W.stroke.active() && !W.strokeFrom3d;
            const float radius = (mine ? W.strokeBrush.brush : W.brush).radius;
            const Vec2 middle = t.to_px(toolui::CanvasPoint{W.hover.x, W.hover.y});
            const float px = std::max(2.0f * painter.scale(), static_cast<float>(radius * t.sx));
            std::vector<Vec2> ring;
            ring.reserve(static_cast<std::size_t>(kRingPoints) + 1);
            for (int i = 0; i <= static_cast<int>(kRingPoints); ++i) {
                const float a = static_cast<float>(i) / kRingPoints * 6.2831853f;
                ring.push_back(Vec2{middle.x + std::cos(a) * px, middle.y + std::sin(a) * px});
            }
            painter.px_path(ring, Color::rgba8(255, 220, 90, 255), 1.5f);
        }
    };
    mark("wm:view", "view");
    const toolui::CanvasViewResult result = toolui::canvas_view(ui, "view", p);
    ui.close();
    if (result.viewChanged) W.fitted = false;
    if (result.size.x > 0.0f && std::fabs(result.size.x - W.viewWidth) > 0.5f) {
        W.viewWidth = result.size.x;  // the height follows the width
        ++W.drawRevision;
        ui.invalidate();
    }

    if (W.hasHover && !W.hover3d) {
        const float u = std::clamp(W.hover.x / mapSize, 0.0f, 1.0f), v = std::clamp(W.hover.y / mapSize, 0.0f, 1.0f);
        panel_note(ui, "position",
                   Text("editor.worldmap.position"_k,
                        Json{{"x", std::format("{:.0f}", W.hover.x)},
                             {"z", std::format("{:.0f}", W.hover.y)},
                             {"elevation", std::format("{:.3f}", W.model->elevation().sample(u, v))}}),
                   false, false);
    } else {
        panel_note(ui, "position", "editor.worldmap.point"_k, false, false);
    }
    if (W.showBiomes) {
        ui.row("legend", panel_wrapping_row());
        const BiomesDoc& doc = W.model->biomes();
        for (std::size_t i = 0; i < doc.biomes.size(); ++i) {
            ui.row(std::format("b{}", i), panel_line());
            swatch(ui, "colour", map_biome_colour(static_cast<int>(i)));
            panel_note(ui, "name", literal_text(doc.biomes[i].name), false, false);
            ui.close();
        }
        ui.close();
    }
}

}  // namespace fa::editor
