// Regeneration behind the editor's World Map section (M112, docs/BIG_WORLDS_WORLDMAP.md "The World Map section"): turns
// edits of the painted map (world_map_model.h) into the heights of the live terrain, off the main thread, and computes the
// whole-map overlays (rivers, lakes, biomes). Plain logic: no ImGui, no World. The editor calls `rebuild_region` after a
// stroke and `poll` every frame.
//
// THREADS. WorldMapJob owns ONE worker `std::thread` (started by the first rebuild, joined by the destructor), like AutoPlayJob and the
// export job, and not `jobs::submit`: a submitted job runs on the caller's thread when the pool is stopped or inline (a UI that
// must never wait), it cannot be told to stop between two tiles, and a test could not hold it still. The worker calls
// fa::refine_detail_tile, which uses the job system for its inner loops like any other caller; its result does not depend on the thread
// count. The worker only reads a private copy of the painted elevation and writes its own result grids: it never touches a World, a
// TerrainHeights or the model. Everything that touches them (`poll`, `apply_sculpt`, `rebuild_*`) runs on the main thread.
//
// GENERATIONS. Every `rebuild_*` call takes a new generation number and hands the worker the pixels of the painted map that changed
// (all of them the first time), which it keeps in a copy of its own. A big piece is handed over in slices by `feed`, and the build
// starts when the copy holds it all. The tiles the worker still has to build are the tiles of THIS change plus the ones no result has
// been applied for yet (a stale result is dropped, never applied, and its tile stays pending), all built from the newest copy. So after a burst of strokes the terrain equals a full `refine_detail` of
// the final painting, whatever the order the results arrived in, and the work of a tile that a newer stroke made obsolete is thrown
// away. A tile in flight is not interrupted (refine_detail_tile has no stop): its result is dropped when it arrives. A whole-map
// rebuild of more than kWholeBandTiles tile rows is built in bands of that many tile rows (full width, refine_detail_tile each, bit for
// bit the samples of refine_detail) and published as ONE result when the last band is done: a newer change or cancel() ends it before
// the next band and publishes nothing.
//
// ORIENTATION. TerrainHeights row 0 is the -Z edge and the grid is centred on its entity; the world map's origin is the north-west
// corner. Both are row 0 = north, column 0 = west, so a refined sample (column, row) is the same place on both: only a brush position in
// metres needs `terrain_local_to_map` (world_map_model.h).
#pragma once

#include <atomic>
#include <condition_variable>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <utility>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/core/world_map.h"

namespace fa {
struct TerrainHeights;
}

namespace fa::editor {

class WorldMapModel;

// How a refined height in metres becomes a 16-bit sample of the terrain: raw = round((metres - offset) / scale x 65535), clamped to
// 0..65535, which is what Terrain3D.heightOffset and .heightScale mean (the height of a sample is offset + scale x raw / 65535).
struct HeightMapping {
    float offset = 0.0f;
    float scale = 400.0f;
};
std::uint16_t quantize_height(float metres, const HeightMapping& mapping);
// The mapping for a terrain made from `params` with room for the detail on top of the painted peaks: offset 0, scale =
// heightScale x (1 + detailAmplitude), so a white pixel with its strongest detail still fits. (A caller that already has a Terrain3D
// passes its own heightOffset and heightScale.)
HeightMapping default_height_mapping(const WorldMapParams& params);

// The label of the TerrainStep a stroke makes (the first piece applies it, the others extend it).
inline constexpr const char* kWorldMapStepLabel = "worldmap.stroke";

// What one `poll` did.
struct WorldMapPoll {
    int tilesApplied = 0;          // result tiles written into the heights
    std::vector<WorldRect> rects;  // the sample rectangles written (one per applied result)
    bool stepStarted = false;      // a new TerrainStep was made (false: the pieces joined the stroke's open step)
    std::string error;             // "" or why a result could not be built or applied (its tiles are given up)
};

// Tile rows in one band of a whole-map rebuild: the worker looks for a newer change or cancel() between two bands.
inline constexpr int kWholeBandTiles = 4;

// The most pixels of the painted elevation copied for the worker in one call (on the main thread).
inline constexpr std::size_t kWorldMapCopyPixels = std::size_t(1) << 20;

class WorldMapJob {
public:
    WorldMapJob() = default;
    WorldMapJob(const WorldMapJob&) = delete;
    WorldMapJob& operator=(const WorldMapJob&) = delete;
    ~WorldMapJob();

    // Sets what is built: the parameters, the terrain resolution (2^k + 1) and how heights are quantized. Forgets everything pending and
    // cached (the next rebuild must be `rebuild_all`): call it when the document's parameters or the terrain change. Errors: invalid
    // parameters, a resolution out of range or over the grid budget (checked in 64 bits before the cache is allocated).
    Result<void> configure(const WorldMapParams& params, int samples, const HeightMapping& mapping);
    bool configured() const { return samples_ > 0; }

    // The next results belong to a new undo step (call it when a stroke starts). Without it every result joins the newest step.
    void begin_stroke() { stepOpen_ = false; }

    // Rebuilds the whole terrain from `elevation` (on the worker, applied as one result; in bands on a big terrain, see THREADS).
    Result<void> rebuild_all(const WorldGrid& elevation);
    // Rebuilds the tiles that the painted pixels `changed` of `elevation` (its CURRENT state, which holds the change) can alter:
    // refine_detail_affected_tiles, each rebuilt with refine_detail_tile. Errors: not configured, `changed` empty or outside the map.
    Result<void> rebuild_region(const WorldGrid& elevation, WorldRect changed);

    // A change of at most kWorldMapCopyPixels is handed over in the rebuild call itself. A bigger one is not: while feeding()
    // is true, call feed() (once a frame) with the model's elevation as it then is, one slice a call. A change made in between
    // has its own rebuild_region, which hands those pixels over again.
    bool feeding() const { return !feed_.empty(); }
    void feed(const WorldGrid& elevation);
    void set_copy_pixels(std::size_t pixels) { copyPixels_ = pixels; }  // for tests

    // MAIN THREAD, once a frame: takes the finished results of the current generation and writes them into `heights`: the sculpt
    // layer of `model` is added to each sample, the sum is quantized, and the changed samples go in as a TerrainStep (the first
    // result after `begin_stroke` applies it, the others extend it; `heights.mark_dirty` is called by the step for each tile's own
    // rectangle, so the renderer uploads only those). The step groups by stroke only when the previous stroke finished applying:
    // tiles of stroke 1 still pending when stroke 2 begins land in stroke 2's step. Do NOT use `TerrainHeights::undo` as the panel's
    // undo: it never reverts the painted map, so the next rebuild or save would bring the stroke back. The panel's undo is the
    // model's (`WorldMapModel::undo` / `redo` and then `rebuild_region` of the rectangle they return). Results of an older generation
    // are dropped. A tile whose bytes did not change adds nothing.
    WorldMapPoll poll(TerrainHeights& heights, const WorldMapModel& model);

    // MAIN THREAD, after a sculpt stroke: re-adds the sculpt layer to the refined heights of the samples the changed sculpt pixels
    // `sculptPixels` reach (the heights without the sculpt are cached here, so no worker is needed). Samples whose tile is not built
    // yet are left to the worker (it adds the sculpt that is current when its result is applied). Returns the number of samples that
    // changed, or an error when `heights` is not the configured size.
    Result<int> apply_sculpt(TerrainHeights& heights, const WorldMapModel& model, WorldRect sculptPixels);

    // Tiles whose result has not been applied yet (0 = the terrain shows the painting).
    int pending_tiles() const { return int(pending_.size()); }
    // The part of the newest change that is computed, 0 to 1 (a whole map in bands moves band by band).
    float progress() const { return progress_.load(); }
    // True while there is a slice to hand over, or the worker is building a plan the newest generation still wants.
    bool busy() const;
    // Blocks until the worker has finished (or given up) the newest plan (not while feeding()); its results wait for `poll`. For tests and for a save that
    // wants the final terrain; the panel never calls it.
    void wait_idle();
    // Drops everything pending; results already finished are not applied.
    void cancel();

    std::uint64_t generation() const { return gen_.load(); }
    // Results the worker finished but a newer generation had made obsolete (they were dropped).
    int stale_dropped() const;

    // For tests: called on the worker before a tile is computed and after it was computed (before its result is published).
    struct Hooks {
        std::function<void(std::uint64_t generation, WorldRect rect)> beforeTile, afterTile;
    };
    void set_hooks(Hooks hooks);

private:
    struct Plan {
        std::uint64_t gen = 0;
        WorldMapParams params;
        int samples = 0;
        bool whole = false;
        std::vector<WorldRect> rects;
    };
    // Pixels of the painted elevation on their way to the worker's copy, `w` x `h` the size of the whole map.
    struct Patch {
        int w = 0, h = 0;
        float cellSize = 1.0f;
        WorldRect rect;
        std::vector<float> v;
    };
    struct TileResult {
        std::uint64_t gen = 0;
        WorldRect rect;
        WorldGrid grid;
        std::string error;
    };

    void submit(const WorldGrid& elevation, WorldRect changed);
    void run();
    int tile_of(int column, int row) const;
    std::size_t sample_index(int x, int y) const { return std::size_t(y) * std::size_t(samples_) + std::size_t(x); }

    // Main thread.
    WorldMapParams params_;
    int samples_ = 0;
    int tilesX_ = 0, tileCount_ = 0;
    HeightMapping mapping_;
    std::map<int, WorldRect> pending_;  // tile index -> rectangle, not applied yet
    std::vector<float>
        refined_;              // the refined heights WITHOUT the sculpt, where a tile was applied (samples x samples)
    std::vector<char> built_;  // per tile: refined_ holds it
    bool stepOpen_ = false;
    WorldRect feed_;           // pixels still to be handed over
    int fedW_ = 0, fedH_ = 0;  // the size of the map the worker's copy is of (0: it has nothing to patch)
    std::size_t copyPixels_ = kWorldMapCopyPixels;
    std::atomic<bool> copyLost_{
        false};  // the worker ran out of memory for its copy: the next change hands all of it over
    std::atomic<std::uint64_t> gen_{0};
    std::atomic<float> progress_{0.0f};

    // Shared with the worker, under mu_.
    mutable std::mutex mu_;
    std::condition_variable cv_;
    std::shared_ptr<const Plan> plan_;
    std::vector<Patch> patches_;  // for the worker's copy, in order
    std::uint64_t finishedGen_ = 0;
    std::vector<TileResult> results_;
    int staleDropped_ = 0;
    bool stop_ = false;
    Hooks hooks_;
    WorldGrid painted_;  // the worker's copy of the elevation (its thread only)
    std::thread thread_;
};

// ------------------------------------------------------------------------------------------------------------------ overlays
// A lake as the panel draws it: the surface level and the edges of its cells, in SAMPLE units of the overlay grid (a cell of the grid is
// the square of side 1 around its sample, so the edge of cell (3, 5) on its north side runs from (2.5, 4.5) to (3.5, 4.5)).
struct LakeOutline {
    float level = 0.0f;  // metres
    std::vector<std::pair<Vec2, Vec2>> segments;
};

// What the whole-map passes give at a reduced resolution: the heights of the painting refined to `resolution` x `resolution` with the sculpt
// layer added, the flow, the moisture (after the rain shadow) and the biome id of each cell, the rivers (polylines in sample units: x =
// column, y = row; metres from the north-west corner are x * cellSize and y * cellSize) and the lakes with their outlines.
struct WorldMapOverlays {
    int resolution = 0;
    float cellSize = 1.0f;  // metres between samples of the overlay grid
    WorldGrid heights, flow, moisture;
    std::vector<std::uint8_t> biomes;  // resolution x resolution biome ids (indices of the rules), row 0 = north
    std::vector<RiverPath> rivers;
    std::vector<LakeBasin> lakes;
    std::vector<LakeOutline> lakeOutlines;  // one per lake, in the same order
    std::vector<std::string>
        problems;  // a pass that failed (for example more rivers than the cap): what and how to fix it
};

inline constexpr int kMinOverlayResolution = 33;
inline constexpr int kMaxOverlayResolution = 1025;

struct WorldMapOverlayRequest {
    WorldGrid elevation;
    WorldGrid rainfall;      // empty = none
    WorldGrid sculptMetres;  // `resolution` x `resolution` (WorldMapModel::sculpt_metres_grid), or empty
    WorldMapParams params;
    std::vector<BiomeRule> rules;
    int resolution = 257;
};

// Runs refine_detail, flow_accumulation, trace_rivers, fill_basins, rain_shadow and classify_biomes on `resolution` x `resolution`. Pure
// (the same request gives the same bits on any thread count). `cancelled` is asked between the passes: true stops with an error whose
// message is "cancelled". Errors, before any work: a resolution outside kMin..kMaxOverlayResolution, an invalid elevation, parameters or
// rules, a sculpt grid of another size.
Result<WorldMapOverlays> compute_world_map_overlays(const WorldMapOverlayRequest& request,
                                                    const std::function<bool()>& cancelled = {});

// compute_world_map_overlays on a worker thread: the newest request wins (an older one that is still running stops at its next pass and its
// result is dropped).
class WorldMapOverlayJob {
public:
    WorldMapOverlayJob() = default;
    WorldMapOverlayJob(const WorldMapOverlayJob&) = delete;
    WorldMapOverlayJob& operator=(const WorldMapOverlayJob&) = delete;
    ~WorldMapOverlayJob();

    void request(WorldMapOverlayRequest request);
    // MAIN THREAD: the finished result of the newest request, once (null: none yet, or taken). A failed request gives its error in
    // `error` and a null result.
    std::shared_ptr<const WorldMapOverlays> take(std::string* error = nullptr);
    bool busy() const;
    void wait_idle();  // tests: blocks until the newest request is finished (its result waits for take)
    int stale_dropped() const;

private:
    void run();

    mutable std::mutex mu_;
    std::condition_variable cv_;
    std::shared_ptr<const WorldMapOverlayRequest> request_;
    std::atomic<std::uint64_t> serial_{0};
    std::uint64_t finishedSerial_ = 0;
    std::shared_ptr<const WorldMapOverlays> result_;
    std::string error_;
    int staleDropped_ = 0;
    bool stop_ = false;
    std::thread thread_;
};

}  // namespace fa::editor
