// The decoded frames of the geometry caches being played: read on worker threads, shared by every instance that shows the same
// data, and dropped again to stay inside a memory limit. Main thread only; the jobs write into blocks of their own.
#pragma once

#include <atomic>
#include <cstddef>
#include <cstdint>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <tuple>

#include "fa/core/jobs.h"
#include "fa/scene/geo_cache.h"

#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

namespace fa::render {

class GeoFrameStream {
public:
    // The limits on decoded frames kept, per cache and over all of them.
#if defined(__ANDROID__) || defined(__EMSCRIPTEN__) || (defined(TARGET_OS_IPHONE) && TARGET_OS_IPHONE)
    static constexpr std::uint64_t kPerCache = 24ull << 20, kTotal = 64ull << 20;
#else
    static constexpr std::uint64_t kPerCache = 64ull << 20, kTotal = 192ull << 20;
#endif

    void set_limits(std::uint64_t perCache, std::uint64_t total) { perCache_ = perCache, total_ = total; }
    std::uint64_t per_cache_limit() const { return perCache_; }
    std::uint64_t total_limit() const { return total_; }

    // What is asked for from here on is held until the next call, whatever the limits say.
    void begin_frame() { ++tick_; }

    // Frame `frame` of track `track`. With `wait` it is read now if it has to be. Null while a worker still reads it, and
    // when it cannot be read (logged once per cache).
    std::shared_ptr<const GeoCacheFrame> get(const std::shared_ptr<const GeoCache>& cache, std::size_t track,
                                             std::size_t frame, bool wait);
    // Asks a worker for a frame that will be needed soon, if the limits have room for it.
    void prefetch(const std::shared_ptr<const GeoCache>& cache, std::size_t track, std::size_t frame);

    void forget(const GeoCache& cache);
    void clear();

    std::uint64_t bytes() const { return bytes_; }
    std::uint64_t peak_bytes() const { return peak_; }
    std::size_t frames() const { return slots_.size(); }
    std::uint64_t reads() const { return reads_; }  // frames asked from a file

private:
    struct State {
        GeoCacheFrame frame;
        std::string error;
        std::uint64_t bytes = 0;    // of the decoded frame
        std::atomic<int> status{0};  // 0 = not read, 1 = read, 2 = failed
    };
    struct Slot {
        std::shared_ptr<const GeoCache> cache;  // held: its address is the key and must not be another cache's
        std::shared_ptr<State> state;
        jobs::Handle job;
        std::uint64_t bytes = 0;  // counted: the most it can take, then what it takes
        std::uint64_t used = 0;   // tick_ of the last time it was needed
        bool settled = false;     // `bytes` is what it takes
    };
    // Cache, track and the two chunks: frames that name the same chunks hold the same vertices.
    using Key = std::tuple<const GeoCache*, std::size_t, std::uint32_t, std::uint32_t>;

    static std::uint64_t most_bytes(const GeoCacheTrackInfo& t);
    static void read(const GeoCache& cache, std::size_t track, std::size_t frame, State& out);
    Slot& add(const std::shared_ptr<const GeoCache>& cache, std::size_t track, std::size_t frame, const Key& key,
              bool now);
    bool make_room(const GeoCache* cache, std::uint64_t need);
    void erase(std::map<Key, Slot>::iterator it);
    void settle(const Key& key, Slot& s);

    std::map<Key, Slot> slots_;
    std::map<const GeoCache*, std::uint64_t> perCacheBytes_;
    std::set<const GeoCache*> warned_;
    std::uint64_t perCache_ = kPerCache, total_ = kTotal;
    std::uint64_t bytes_ = 0, peak_ = 0, tick_ = 1, reads_ = 0;
};

}  // namespace fa::render
