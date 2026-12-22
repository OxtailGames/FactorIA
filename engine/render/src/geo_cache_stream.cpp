#include "geo_cache_stream.h"

#include <algorithm>

#include "fa/core/log.h"

namespace fa::render {

namespace {

template <class T>
std::uint64_t vector_bytes(const std::vector<T>& v) {
    return std::uint64_t(v.size()) * sizeof(T);
}

}  // namespace

std::uint64_t GeoFrameStream::most_bytes(const GeoCacheTrackInfo& t) {
    const std::uint64_t per = sizeof(Vec3) * (1u + (t.hasNormals ? 1u : 0u) + (t.hasVelocities ? 1u : 0u)) +
                              (t.hasUvs ? sizeof(Vec2) : 0u) + (t.hasColors ? 4u * sizeof(float) : 0u);
    return std::uint64_t(t.maxVertices) * per + std::uint64_t(t.maxIndices) * sizeof(std::uint32_t);
}

void GeoFrameStream::read(const GeoCache& cache, std::size_t track, std::size_t frame, State& out) {
    const Result<void> r = cache.read_frame(track, frame, out.frame);
    if (!r) {
        out.error = r.error().message + " " + r.error().hint;
        out.frame = {};
        out.status.store(2, std::memory_order_release);
        return;
    }
    const GeoCacheFrame& f = out.frame;
    out.bytes = vector_bytes(f.positions) + vector_bytes(f.normals) + vector_bytes(f.velocities) + vector_bytes(f.uvs) +
                vector_bytes(f.colors) + vector_bytes(f.indices) + vector_bytes(f.submeshes);
    out.status.store(1, std::memory_order_release);
}

void GeoFrameStream::erase(std::map<Key, Slot>::iterator it) {
    const GeoCache* cache = std::get<0>(it->first);
    bytes_ -= it->second.bytes;
    auto per = perCacheBytes_.find(cache);
    per->second -= it->second.bytes;
    if (per->second == 0) perCacheBytes_.erase(per);
    slots_.erase(it);
}

// A frame that has been read counts what it takes, not the most it could.
void GeoFrameStream::settle(const Key& key, Slot& s) {
    if (s.settled || s.state->status.load(std::memory_order_acquire) == 0) return;
    const std::uint64_t now = s.state->bytes;
    bytes_ += now - s.bytes;  // unsigned: the sum is right also when the frame shrank
    perCacheBytes_[std::get<0>(key)] += now - s.bytes;
    s.bytes = now;
    s.settled = true;
}

// Drops frames that were not asked for since begin_frame(), the oldest first, until `need` more bytes of `cache` fit.
bool GeoFrameStream::make_room(const GeoCache* cache, std::uint64_t need) {
    for (;;) {
        const auto per = perCacheBytes_.find(cache);
        const bool cacheFull = (per == perCacheBytes_.end() ? 0 : per->second) + need > perCache_;
        if (!cacheFull && bytes_ + need <= total_) return true;
        auto victim = slots_.end();
        for (auto it = slots_.begin(); it != slots_.end(); ++it) {
            const Slot& s = it->second;
            if (s.used >= tick_ || s.state->status.load(std::memory_order_acquire) == 0) continue;
            if (cacheFull && std::get<0>(it->first) != cache) continue;
            if (victim == slots_.end() || s.used < victim->second.used) victim = it;
        }
        if (victim == slots_.end()) return false;
        erase(victim);
    }
}

GeoFrameStream::Slot& GeoFrameStream::add(const std::shared_ptr<const GeoCache>& cache, std::size_t track,
                                          std::size_t frame, const Key& key, bool now) {
    Slot slot;
    slot.cache = cache;
    slot.state = std::make_shared<State>();
    slot.bytes = most_bytes(cache->info().tracks[track]);
    slot.used = tick_;
    ++reads_;
    if (now) {
        read(*cache, track, frame, *slot.state);
    } else {
        // The job holds what it touches: a slot, a cache or this stream may go before it ends.
        slot.job = jobs::submit("geocache.read", [cache, state = slot.state, track, frame] {
            read(*cache, track, frame, *state);
        });
    }
    bytes_ += slot.bytes;
    perCacheBytes_[cache.get()] += slot.bytes;
    Slot& kept = slots_.emplace(key, std::move(slot)).first->second;
    settle(key, kept);
    peak_ = std::max(peak_, bytes_);
    return kept;
}

std::shared_ptr<const GeoCacheFrame> GeoFrameStream::get(const std::shared_ptr<const GeoCache>& cache,
                                                         std::size_t track, std::size_t frame, bool wait) {
    const GeoCacheFrameRef& ref = cache->frame(track, frame);
    const Key key{cache.get(), track, ref.geometryChunk, ref.topologyChunk};
    auto it = slots_.find(key);
    if (it == slots_.end()) {
        (void)make_room(cache.get(), most_bytes(cache->info().tracks[track]));  // needed now: kept even without room
        add(cache, track, frame, key, wait);
        it = slots_.find(key);
    }
    Slot& s = it->second;
    s.used = tick_;
    if (wait && s.state->status.load(std::memory_order_acquire) == 0) {
        (void)jobs::wait(s.job);  // a failed job is seen in the status below
        // A job the pool dropped (it was stopping) never ran: read here.
        if (s.state->status.load(std::memory_order_acquire) == 0) read(*cache, track, frame, *s.state);
    }
    settle(key, s);
    peak_ = std::max(peak_, bytes_);
    const int status = s.state->status.load(std::memory_order_acquire);
    if (status == 2 && warned_.insert(cache.get()).second)
        FA_ERROR("geocache", "'{}' cannot be read while it plays; what was last read stays on screen. {}",
                 cache->path(), s.state->error);
    if (status != 1) return nullptr;
    return std::shared_ptr<const GeoCacheFrame>(s.state, &s.state->frame);
}

void GeoFrameStream::prefetch(const std::shared_ptr<const GeoCache>& cache, std::size_t track, std::size_t frame) {
    // Without workers a job runs where it is asked for: reading ahead would only move the work.
    if (!jobs::running() || jobs::worker_count() == 0) return;
    const GeoCacheFrameRef& ref = cache->frame(track, frame);
    const Key key{cache.get(), track, ref.geometryChunk, ref.topologyChunk};
    if (const auto it = slots_.find(key); it != slots_.end()) {
        it->second.used = tick_;
        settle(key, it->second);
        return;
    }
    if (make_room(cache.get(), most_bytes(cache->info().tracks[track]))) add(cache, track, frame, key, false);
}

void GeoFrameStream::forget(const GeoCache& cache) {
    for (auto it = slots_.begin(); it != slots_.end();) {
        const auto next = std::next(it);
        if (std::get<0>(it->first) == &cache) erase(it);
        it = next;
    }
    warned_.erase(&cache);
}

void GeoFrameStream::clear() {
    slots_.clear();
    perCacheBytes_.clear();
    warned_.clear();
    bytes_ = 0;
}

}  // namespace fa::render
