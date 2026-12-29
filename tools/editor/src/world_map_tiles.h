#pragma once

// The pictures of the World Map section (world_map_panel.cpp): the painted map as the tiles of a pyramid. Only the tiles
// that are in view are made, on one worker thread that keeps its own 16-bit copy of the painted elevation and rainfall (a
// change sends it the pixels it changed), so the model is never read by two threads. The base tile (the whole map at the
// top level) stays under the others, so that nothing is blank while a finer one is made.
//
// Level 0 has one texel per pixel of the painted map; level n one per 2^n. A tile is kMapTile texels a side (the last of
// a row or a column is as wide as what is left). Positions in the map are 0..1 from the north-west corner.

#include <compare>
#include <condition_variable>
#include <cstddef>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <thread>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/world_map.h"

namespace fa::editor {

inline constexpr int kMapTile = 128;
// The most tiles kept as textures (64 KB each): more than a canvas of 1000 x 1000 pixels shows.
inline constexpr std::size_t kMapTilesKept = 160;
// The most tiles one view asks for.
inline constexpr std::size_t kMapTilesWanted = 100;

struct MapTileKey {
    int level = 0, x = 0, y = 0;
    friend auto operator<=>(const MapTileKey&, const MapTileKey&) = default;
};

// A rectangle of the map, 0..1.
struct MapArea {
    float u0 = 0.0f, v0 = 0.0f, u1 = 1.0f, v1 = 1.0f;
};

struct MapPyramid {
    int pixels = 1;                           // of the longer side of the painted elevation
    int top() const;                          // the level where the whole map is one tile
    int texels(int level) const;              // of a side of the map
    int level_for(float screenPixels) const;  // texels of 1 to 2 screen pixels when the map is that wide
    MapArea area(const MapTileKey& key) const;
    int width(const MapTileKey& key) const;  // texels of the tile
    int height(const MapTileKey& key) const;
};

// The tiles of `level` that touch `view`, the middle ones first, at most `most`.
std::vector<MapTileKey> map_tiles_in(const MapPyramid& pyramid, int level, const MapArea& view,
                                     std::size_t most = kMapTilesWanted);

// The painted maps as the worker keeps them.
struct MapPaint {
    int w = 0, h = 0;
    std::vector<std::uint16_t> elevation;
    int rainW = 0, rainH = 0;
    std::vector<std::uint16_t> rain;  // empty: the map has none
};

// What the colours depend on besides the paint.
struct MapLook {
    float seaLevel = 0.0f;
    bool rain = false;                 // tinted by the rainfall
    int biomeSide = 0;                 // of `biomes` (0: not shown)
    std::vector<std::uint8_t> biomes;  // biomeSide squared biome ids, row 0 = north
};

// The colour a biome is drawn with (the legend and the tiles).
Color map_biome_colour(int id);

// The RGBA8 pixels of one tile (pyramid.width x pyramid.height).
std::vector<std::uint8_t> map_tile_pixels(const MapPaint& paint, const MapLook& look, const MapPyramid& pyramid,
                                          const MapTileKey& key);

// A painted value (0..1) in the worker's 16 bits.
std::uint16_t map_quantize_value(float value);
// The values of a rectangle of a painted map (0..1), in the worker's 16 bits.
std::vector<std::uint16_t> map_quantize(const WorldGrid& grid, WorldRect rect);

struct MapTileImage {
    MapTileKey key;
    std::uint64_t serial = 0;  // of the newest change it shows
    int width = 0, height = 0;
    std::vector<std::uint8_t> rgba;
};

// Makes tiles on its own thread. Every change (paint or look) gets a serial number, and an image says the newest one it
// shows, so that an old image of a tile that changed since is known as such.
class MapTileWorker {
public:
    MapTileWorker() = default;
    MapTileWorker(const MapTileWorker&) = delete;
    MapTileWorker& operator=(const MapTileWorker&) = delete;
    ~MapTileWorker();

    // All of the painted maps (when one is opened, or the rainfall appears). Returns the serial of the change.
    std::uint64_t set_paint(MapPaint paint);
    // The pixels of `rect` of the elevation (`rain`: of the rainfall), after a change.
    std::uint64_t patch(bool rain, WorldRect rect, std::vector<std::uint16_t> values);
    std::uint64_t set_look(std::shared_ptr<const MapLook> look);
    // A layer of that size with every pixel `value`, made by this thread: the rainfall that has just appeared, or what
    // patches fill again after release().
    std::uint64_t blank(bool rain, int w, int h, std::uint16_t value);
    // Gives up the copy of the painted maps (their picture has not been in sight for a while). What is wanted from now on
    // waits, and nothing is made until resume(): the copy is whole again by then (blank() and patch()).
    void release();
    void resume();
    std::size_t paint_bytes() const;  // of the copy, as of the last change applied (the tests read it)
    // The tiles to make, in order; what was asked before and is not being made is forgotten, and one that is being made
    // or waits to be taken is not made again.
    void want(const MapPyramid& pyramid, std::vector<MapTileKey> keys);
    std::vector<MapTileImage> take();

    bool busy() const;
    void wait_idle();  // tests: until what was asked for is made (it waits for take)

private:
    struct Change {
        std::uint64_t serial = 0;
        std::shared_ptr<MapPaint> paint;  // all of it, or:
        bool rain = false;
        WorldRect rect;
        std::vector<std::uint16_t> values;
        std::optional<std::uint16_t> fill;  // the layer of `rect`'s size, all this value
        std::shared_ptr<const MapLook> look;
    };
    std::uint64_t push(Change change);
    void start();
    void run();

    mutable std::mutex mutex_;
    std::condition_variable wake_;
    std::condition_variable idle_;
    std::vector<Change> changes_;
    std::vector<MapTileKey> wanted_;  // the next one is the last
    MapPyramid pyramid_;
    std::vector<MapTileImage> done_;
    std::optional<MapTileKey> making_;  // the tile the thread has in hand
    std::uint64_t serial_ = 0;
    std::size_t paintBytes_ = 0;
    bool working_ = false, held_ = false, stop_ = false;
    std::thread thread_;
};

// The textures of the tiles made, on the UI thread. A tile is current while it shows the newest change that touched it.
// A texture it no longer wants (replaced, evicted, all of them at the end) is handed to `drop` and never freed here: the
// picture of the frame that is being built can still name it.
class MapTileCache {
public:
    struct Entry {
        std::uint32_t image = 0, view = 0;  // 0: not made yet (or there is no painter)
        int width = 0, height = 0;
        std::uint64_t shows = 0;    // the serial its pixels show
        std::uint64_t changed = 0;  // the serial of the newest change that touched it
        std::uint64_t used = 0;     // the last draw that used it
        bool made = false;
    };

    using Drop = std::function<void(std::uint32_t image, std::uint32_t view)>;
    explicit MapTileCache(Drop drop) : drop_(std::move(drop)) {}
    MapTileCache(const MapTileCache&) = delete;
    MapTileCache& operator=(const MapTileCache&) = delete;
    ~MapTileCache() { clear(); }

    // A change touched `area` (all of the map: everything is made again).
    void touched(const MapPyramid& pyramid, const MapArea& area, std::uint64_t serial);
    // Of `keys`, those that are missing or old, in order. Marks every one of them as used.
    std::vector<MapTileKey> missing(const std::vector<MapTileKey>& keys, std::uint64_t draw);
    // Takes an image the worker made: a texture of it.
    void put(const MapTileImage& image, std::uint64_t draw);
    // Drops the oldest tiles past kMapTilesKept.
    void retire();
    void clear();
    const Entry* find(const MapTileKey& key) const;
    std::size_t size() const { return entries_.size(); }
    std::uint64_t revision() const { return revision_; }  // moves when a texture changes

private:
    Drop drop_;
    std::map<MapTileKey, Entry> entries_;
    std::uint64_t newest_ = 0;  // of the changes that touched all of the map
    std::uint64_t revision_ = 0;
};

}  // namespace fa::editor
