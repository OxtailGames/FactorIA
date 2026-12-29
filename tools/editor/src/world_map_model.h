// The data behind the editor's World Map section (M112, docs/BIG_WORLDS_WORLDMAP.md "The World Map section"): a
// `*.worldmap.json` loaded as EDITABLE grids. The painted elevation and rainfall are float grids (0..1) that the brush edits; the sculpt layer is a 16-bit grid
// (32768 = no change) that the brush edits on top of the generated terrain, so repainting the map keeps it. Plain data and functions:
// no ImGui, no World, no renderer, so the section only draws and the tests run without a window. world_map_job.h turns an edit into new
// terrain heights, tile by tile, off the main thread.
//
// COORDINATES. A brush position is in METRES from the NORTH-WEST corner of the map: x grows east (+X), z (the `y` of the Vec2) grows
// south (+Z), 0..size on both. A TerrainHeights grid is centred on its entity (row 0 = -Z), so `terrain_local_to_map` adds half the
// size to a position in the terrain's local space. Every grid is indexed [row * w + column] with row 0 = north = the top of the image;
// pixels are the VERTICES of the map (the first and last pixel are the edges), as in fa/core/world_map.h.
//
// STROKES. One brush stroke is one undo step: `begin_stroke`, any number of `stamp` calls (a frame each: the new points of a
// BrushStroke), `end_stroke`. Each stamp returns the pixel rectangle it changed, in the layer's own pixels (the painted layers: the
// pixels of the painted map, what refine_detail_affected_tiles takes; the sculpt layer: the pixels of the sculpt grid). The model
// keeps the original of every part of the map a stroke touches (copy on first touch, in chunks) while it runs; when it ends, the undo
// step stores the before and after pixels of the stroke's BOUNDING rectangle (a long diagonal stroke costs the area of its box, and
// the history is capped, see kMapHistoryBytes). `undo` / `redo` restore a whole stroke and return the rectangle that changed; a panel
// that keeps its own undo list calls them from its entries, or takes the `MapSnapshot`s itself (`snapshot` / `restore`).
#pragma once

#include <cstddef>
#include <cstdint>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <unordered_map>
#include <utility>
#include <vector>

#include "brush.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/core/world_map.h"
#include "fa/scene/world_map_doc.h"

namespace fa::editor {

enum class MapLayer : std::uint8_t {
    Elevation,  // the painted elevation, 0..1 of heightScale
    Rainfall,  // the painted rainfall, 0..1 (created at the elevation's size, all kDefaultRainfall, by the first stroke on it)
    Sculpt  // the hand-sculpt layer: metres on top of the generated terrain
};

enum class MapTool : std::uint8_t {
    Raise,   // adds `amount` x strength x falloff
    Lower,   // subtracts the same
    Smooth,  // moves each pixel towards the mean of its 3 x 3 neighbours by strength x falloff
    Set      // moves each pixel towards `value` by strength x falloff (strength 1 and no falloff: `value` itself)
};

// What one `stamp` call does. The radius, strength and falloff are those of every other brush of the editor (brush.h): the radius is in
// METRES of the map.
struct MapBrush {
    MapLayer layer = MapLayer::Elevation;
    MapTool tool = MapTool::Raise;
    BrushSettings brush;
    // Raise / Lower, per stamp at full strength: 0..1 units for the painted layers (0.05 = 5% of heightScale for the elevation), METRES
    // for the sculpt layer.
    float amount = 0.05f;
    // Set: the value to move towards: 0..1 for the painted layers, metres above (+) or below (-) the generated terrain for the sculpt
    // layer (0 gives the generated terrain back).
    float value = 0.5f;
};

// The pixels of one rectangle of one layer, as a stroke left them or found them. `f` holds the painted layers (rect.w x rect.h floats),
// `u` the sculpt layer (rect.w x rect.h 16-bit samples).
struct MapSnapshot {
    MapLayer layer = MapLayer::Elevation;
    WorldRect rect;
    std::vector<float> f;
    std::vector<std::uint16_t> u;
    std::size_t bytes() const { return f.size() * sizeof(float) + u.size() * sizeof(std::uint16_t); }
};

// One stroke in the history: the chunks of pixels it touched, each holding the other side of the step: as the pixels were
// before while the stroke is on the map, as it left them while it is undone. Undo and redo swap them with the map's, so a
// stroke is closed without copying anything.
struct MapEdit {
    MapLayer layer = MapLayer::Elevation;
    WorldRect rect;                                                    // what the stroke changed
    std::vector<std::pair<std::uint64_t, std::vector<float>>> chunks;  // chunk key -> its pixels
    std::size_t bytes() const;
};

// What an undo, a redo or a restore changed: the layer and the pixel rectangle (the layer's own pixels).
struct MapChange {
    MapLayer layer = MapLayer::Elevation;
    WorldRect rect;
};

// Where a position in the TerrainHeights' local space (centred on the entity, metres, x east and z south) is on the map (metres from
// the north-west corner) and back. The map is square: `size` is WorldMapDoc::size.
Vec2 terrain_local_to_map(Vec2 local, float size);
Vec2 map_to_terrain_local(Vec2 map, float size);

// The caps of the undo history of the model (the oldest strokes go first; the newest is always kept).
inline constexpr std::size_t kMapHistorySteps = 64;
inline constexpr std::size_t kMapHistoryBytes = std::size_t(64) << 20;

// A hand-sculpt grid: 16-bit samples, 32768 = no change, row 0 = north.
struct SculptGrid {
    int w = 0, h = 0;
    std::vector<std::uint16_t> v;
    bool empty() const { return w <= 0 || h <= 0; }
};

class WorldMapModel {
public:
    // Reads `docPath` (a project path of a *.worldmap.json, through fa::fs) and the pictures it names: the elevation (a 16-bit gray PNG,
    // or an 8-bit one widened), the rainfall (when named), the sculpt layer (when named and the file exists: a path that names no file
    // yet is a sculpt layer with no change, written by `save`) and the biomes (the document's, or default_biomes()). `terrainSamples` is
    // the resolution of the terrain the panel builds (2^k + 1): a new sculpt layer is made at that size. Errors name the file and the fix.
    static Result<WorldMapModel> load(std::string_view docPath, int terrainSamples);
    // The same from data already in memory (`rainfall` empty = none, `sculpt` empty = none yet). Checks every grid and the parameters.
    static Result<WorldMapModel> from_data(WorldMapDoc doc, WorldGrid elevation, WorldGrid rainfall, SculptGrid sculpt,
                                           BiomesDoc biomes, int terrainSamples);

    const WorldMapDoc& doc() const { return doc_; }
    WorldMapParams params() const { return world_map_params(doc_); }
    const WorldGrid& elevation() const { return elevation_; }
    const WorldGrid& rainfall() const { return rainfall_; }  // empty: the map has none (uniform kDefaultRainfall)
    const SculptGrid& sculpt() const { return sculpt_; }     // empty: nothing sculpted and no grid made yet
    const BiomesDoc& biomes() const { return biomes_; }
    std::vector<BiomeRule> rules() const { return biome_rules(biomes_); }
    int terrain_samples() const { return samples_; }
    float size() const { return doc_.size; }

    // Replaces the document's values (seed, size, height scale, sea level, latitude, wind; the paths too). The pictures stay as they are.
    // Errors (and changes nothing) when the parameters are invalid. A change of `size` moves every cell size of the grids.
    Result<void> set_doc(const WorldMapDoc& doc);

    // The sculpt layer in METRES at the terrain sample (column, row) of a terrain of `samples` x `samples` samples (the layer is read
    // bilinearly when its size is another one; 0 with no layer). `sculpt_metres_grid` is the whole thing as a grid of `samples` x
    // `samples` (EMPTY when the layer is empty or has no change anywhere): what a lower-resolution overlay adds.
    float sculpt_metres(int column, int row, int samples) const;
    WorldGrid sculpt_metres_grid(int samples) const;

    // ---- brush strokes -------------------------------------------------------------------------------------------------------
    // Starts a stroke on one layer (a stroke still open is ended first). The first stroke on the sculpt layer makes the grid
    // (terrain_samples() square, no change); the first on the rainfall makes it (the elevation's size, kDefaultRainfall).
    void begin_stroke(MapLayer layer);
    bool stroke_active() const { return strokeOpen_; }
    // Applies the brush at each of `pointsMetres` (metres from the north-west corner), in order, and returns the pixel rectangle they
    // changed (empty when none touched the map). Nothing happens, and the rectangle is empty, without an open stroke or when
    // `brush.layer` is not the stroke's. The pixel values stay in range (0..1; the sculpt layer 0..65535).
    WorldRect stamp(const MapBrush& brush, std::span<const Vec2> pointsMetres);
    // Closes the stroke: one history entry (nothing when no pixel changed). Returns the rectangle the whole stroke changed (empty: none).
    WorldRect end_stroke();
    // Closes the stroke and puts every pixel back (the history is not touched). Returns the rectangle restored.
    WorldRect cancel_stroke();
    // The layer of the open stroke, and the rectangle it changed so far.
    MapLayer stroke_layer() const { return strokeLayer_; }
    WorldRect stroke_rect() const { return strokeRect_; }

    // ---- history -------------------------------------------------------------------------------------------------------------
    std::optional<MapChange> undo();
    std::optional<MapChange> redo();
    std::size_t undo_depth() const { return undo_.size(); }
    std::size_t redo_depth() const { return redo_.size(); }

    // ---- snapshots (for a panel's own undo entries) ----------------------------------------------------------------------------
    // The pixels of `rect` of `layer` (clamped to the layer; an empty snapshot for an empty rectangle or a layer that does not exist).
    MapSnapshot snapshot(MapLayer layer, WorldRect rect) const;
    // Writes a snapshot back (its rectangle must fit the layer: false, changing nothing, otherwise). Marks the layer unsaved.
    bool restore(const MapSnapshot& snapshot);

    // ---- files ---------------------------------------------------------------------------------------------------------------
    bool unsaved() const { return elevationUnsaved_ || rainfallUnsaved_ || sculptUnsaved_ || docUnsaved_; }
    bool unsaved(MapLayer layer) const;
    // Writes what changed since the load: the picture of each edited layer (a 16-bit gray PNG at the path of the document; a layer with
    // no path yet gets `<elevation without .png>.rain.png` / `.sculpt.png` and the document is written too) and the document last.
    // `docPath` is the document's project path. Every path goes through fs::resolve_for_write (the project; an absolute path is the
    // user's own). `written` gets the project paths. An error names the file and leaves the other layers unsaved.
    Result<void> save(std::string_view docPath, std::vector<std::string>* written = nullptr);

private:
    float get(MapLayer layer, int x, int y) const;
    void put(MapLayer layer, int x, int y, float value);
    int layer_w(MapLayer layer) const;
    int layer_h(MapLayer layer) const;
    bool layer_exists(MapLayer layer) const;
    void mark_unsaved(MapLayer layer);
    void save_chunks(MapLayer layer, WorldRect rect);
    void swap_chunks(MapEdit& e);
    void push_history(MapEdit edit);

    WorldMapDoc doc_;
    WorldGrid elevation_, rainfall_;
    SculptGrid sculpt_;
    BiomesDoc biomes_;
    int samples_ = 0;
    bool elevationUnsaved_ = false, rainfallUnsaved_ = false, sculptUnsaved_ = false, docUnsaved_ = false;

    bool strokeOpen_ = false;
    bool strokeWasUnsaved_ = false;  // the stroke's layer before it
    MapLayer strokeLayer_ = MapLayer::Elevation;
    WorldRect strokeRect_;  // the union of what the stamps changed
    std::unordered_map<std::uint64_t, std::vector<float>>
        original_;  // chunk key -> the chunk's pixels before the stroke
    std::vector<MapEdit> undo_, redo_;
    std::size_t historyBytes_ = 0;
};

}  // namespace fa::editor
