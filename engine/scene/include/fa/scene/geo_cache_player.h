// The GeometryCache component (components.h) without the drawing: its clock in the fixed step, the caches it has opened,
// what `factoria validate` says about it and the box it takes. docs/assets/ASSETS_GEOMETRY_CACHE.md, "Playing a cache".
#pragma once

#include <cstdint>
#include <map>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/components.h"
#include "fa/scene/components_world.h"
#include "fa/scene/geo_cache.h"

namespace fa {

class World;

// The caches opened so far, by path (header and tables only: no frame is kept). Not thread-safe: the main thread's.
class GeoCacheLibrary {
public:
    // The cache of `path`; null when it does not open (logged once, until forget()).
    std::shared_ptr<const GeoCache> get(const std::string& path);
    void forget(std::string_view path);  // the file changed: opened again on its next use
    void clear() { caches_.clear(); }

private:
    std::map<std::string, std::shared_ptr<const GeoCache>, std::less<>> caches_;  // null = did not open
};

// The range that plays, in seconds from the first frame of a cache that lasts `duration` seconds. end >= start.
struct GeoCacheRange {
    float start = 0.0f, end = 0.0f;
};
GeoCacheRange geometry_cache_range(const GeometryCache& c, double duration);

// Moves the clock by `dt` seconds (before `speed`). True when a "once" one reached its end in this call (`playing` is
// then false).
bool geometry_cache_advance(GeometryCache& c, double duration, float dt);

// Advances every active GeometryCache of the world and sends `geocache.finished`.
void update_geometry_caches(World& world, GeoCacheLibrary& caches, float dt);

// What is wrong or useless in the data of the component; opens the cache to check its tracks and material slots.
std::vector<WorldProblem> geometry_cache_problems(const GeometryCache& c);

// The most bytes a decoded frame of a track takes in memory (positions, normals, uvs, colours, velocities, indices).
std::uint64_t geo_cache_frame_bytes(const GeoCacheTrackInfo& t);

// The box, in the entity's space, of what `c` shows at its `time`. False when it shows nothing.
bool geometry_cache_bounds(const GeometryCache& c, const GeoCache& cache, Vec3& lo, Vec3& hi);

}  // namespace fa
