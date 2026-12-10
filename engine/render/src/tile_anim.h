// Animated tiles (Tilemap.tileAnimations): which tileset index a cell draws at a given time. The renderer looks the index of
// every cell up here before it computes the picture's rectangle, so the colour, the normal map and the emission of a cell all
// show the same frame. Nothing here touches the GPU.
#pragma once

#include <cstdint>
#include <unordered_map>
#include <utility>
#include <vector>

#include "fa/core/json.h"

namespace fa::render {

// The animations of one Tilemap, parsed once, with the frame each of them shows at the time set_time() was given.
class TileAnimTable {
public:
    // Parses `tileAnimations` leniently (parse_tile_animations_lenient): an entry with a problem is skipped.
    void build(const Json& tileAnimations);
    bool empty() const { return anims_.empty(); }
    std::size_t size() const { return anims_.size(); }
    // The frame every animation shows `ms` milliseconds after the scene started (the frames loop). A time that is not finite or is
    // negative shows the first frame. Cheap to call again with the same time.
    void set_time(double ms);
    // The tileset index to draw for a cell whose tile index (flip bits removed) is `index`: its current frame when it animates,
    // else `index`.
    int frame_of(int index) const {
        if (index >= 0 && std::size_t(index) < dense_.size()) return dense_[std::size_t(index)];
        return sparse_.empty() ? index : sparse_frame(index);
    }

private:
    struct Anim {
        int tile = 0;
        std::uint32_t first = 0;  // into ends_ / frameTiles_
        std::uint32_t count = 0;
        double total = 0.0;
    };
    int sparse_frame(int index) const;
    std::vector<Anim> anims_;          // sorted by tile
    std::vector<double> ends_;         // per frame: the time (inside its animation's loop) at which it stops showing
    std::vector<int> frameTiles_;      // per frame: the tileset index
    std::vector<int> dense_;           // tile index -> index shown, for the indices below kDenseTiles that animate or lie before one
    std::vector<std::pair<int, int>> sparse_;  // (tile, shown) of the animated tiles from kDenseTiles up, sorted
    bool timed_ = false;
    double lastMs_ = 0.0;
};

// What the renderer keeps across frames: the table of every Tilemap that has animations, rebuilt only when its Json changes.
struct TileAnimCache {
    struct Entry {
        Json source;  // the tileAnimations the table was built from (compared, never re-parsed while equal)
        TileAnimTable table;
        std::uint64_t used = 0;
    };
    std::unordered_map<std::uint64_t, Entry> entries;  // by the entity's bits
    std::uint64_t tick = 0;
    std::uint64_t builds = 0;  // how many tables were parsed (tests)
    // Once per drawn frame: a table not used in the last frame is dropped.
    void begin_frame();
};

// The table that tells which tile each cell of a Tilemap draws at `timeMs`, or null when it has no animation (the field is empty
// or has no valid entry): the caller then draws every cell as it is and pays nothing. With a `cache` the table is kept for the next
// frame (keyed by `key`, the entity's bits); without one it is built into `scratch` each call.
const TileAnimTable* tile_anim_table(TileAnimCache* cache, std::uint64_t key, const Json& tileAnimations, double timeMs,
                                     TileAnimTable& scratch);

}  // namespace fa::render
