// .fageo geometry caches as a game reads them (GeoCache::open_bytes, read_frame, sample): the header, the frame and chunk
// tables and the compressed frames come from any bytes. Whatever opens must be safe to read, and what a frame returns must
// keep the promises the renderer will rely on.
#include <algorithm>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <limits>
#include <vector>

#include "fa/scene/geo_cache.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    auto opened = fa::GeoCache::open_bytes(std::vector<std::uint8_t>(data, data + size));
    if (!opened.ok()) return 0;
    const fa::GeoCache& cache = **opened;
    const fa::GeoCacheInfo& info = cache.info();
    fa::GeoCacheFrame frame;
    std::size_t read = 0;
    for (std::size_t t = 0; t < info.tracks.size() && read < 64; ++t)
        for (std::size_t f = 0; f < info.frame_count() && read < 64; ++f, ++read) {
            if (!cache.read_frame(t, f, frame).ok()) continue;
            const std::size_t n = frame.positions.size();
            if (n > info.tracks[t].maxVertices || frame.indices.size() > info.tracks[t].maxIndices)
                fa::fuzz::fail("a frame is larger than its track says");
            for (const std::uint32_t i : frame.indices)
                if (i >= n) fa::fuzz::fail("an index outside the vertices");
            for (const fa::GeoCacheSubmesh& s : frame.submeshes)
                if (s.material >= info.tracks[t].materials.size() || s.start > frame.indices.size() ||
                    s.count > frame.indices.size() - s.start)
                    fa::fuzz::fail("a submesh outside its frame");
            if ((!frame.normals.empty() && frame.normals.size() != n) ||
                (!frame.uvs.empty() && frame.uvs.size() != n) ||
                (!frame.colors.empty() && frame.colors.size() != n * 4) ||
                (!frame.velocities.empty() && frame.velocities.size() != n))
                fa::fuzz::fail("an attribute that does not fit the vertices");
        }
    for (const double time : {-1.0, 0.0, 0.5, 1e18, std::numeric_limits<double>::quiet_NaN()}) {
        const fa::GeoCacheSample s = cache.sample(time);
        if (s.frame0 >= info.frame_count() || s.frame1 >= info.frame_count() || !(s.alpha >= 0.0f && s.alpha <= 1.0f))
            fa::fuzz::fail("a sample outside the cache");
    }
    return 0;
}
