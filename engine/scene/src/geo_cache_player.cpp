#include "fa/scene/geo_cache_player.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/world.h"

namespace fa {

namespace {

// Above this a phone cannot decode and upload a cache within a frame at 60 fps.
constexpr std::uint64_t kMobileVertices = 100000;

std::string pointer_key(std::string key) {
    for (std::size_t i = 0; i < key.size(); ++i) {
        if (key[i] == '~') key.replace(i++, 1, "~0");
        else if (key[i] == '/') key.replace(i++, 1, "~1");
    }
    return key;
}

}  // namespace

std::shared_ptr<const GeoCache> GeoCacheLibrary::get(const std::string& path) {
    if (path.empty()) return nullptr;
    const std::string normal = fs::normalize(path);
    const std::string& key = normal.empty() ? path : normal;
    if (const auto it = caches_.find(key); it != caches_.end()) return it->second;
    auto opened = GeoCache::open(key);
    if (!opened) FA_WARN("geocache", "{} {}", opened.error().message, opened.error().hint);
    return caches_.emplace(key, opened ? *opened : nullptr).first->second;
}

void GeoCacheLibrary::forget(std::string_view path) {
    if (const auto it = caches_.find(path); it != caches_.end()) caches_.erase(it);
}

GeoCacheRange geometry_cache_range(const GeometryCache& c, double duration) {
    const float last = static_cast<float>(std::max(duration, 0.0));
    GeoCacheRange r;
    r.start = c.startTime > 0.0f ? std::min(c.startTime, last) : 0.0f;
    r.end = c.endTime > 0.0f ? std::min(c.endTime, last) : last;
    r.end = std::max(r.end, r.start);
    return r;
}

bool geometry_cache_advance(GeometryCache& c, double duration, float dt) {
    const float step = dt * c.speed;
    if (!c.playing || !std::isfinite(step) || step == 0.0f) return false;
    const GeoCacheRange r = geometry_cache_range(c, duration);
    const float span = r.end - r.start;
    const float from = c.time > r.start ? std::min(c.time, r.end) : r.start;  // NaN: the start
    if (c.loop == GeometryCacheLoop::Once) {
        const float to = from + step;
        const bool finished = step > 0.0f ? to >= r.end : to <= r.start;
        c.time = finished ? (step > 0.0f ? r.end : r.start) : to;
        if (finished) c.playing = false;
        return finished;
    }
    if (!(span > 0.0f)) {
        c.time = r.start;
        return false;
    }
    if (c.loop == GeometryCacheLoop::Loop) {
        float u = std::fmod(from + step - r.start, span);
        if (u < 0.0f) u += span;
        c.time = r.start + u;
        return false;
    }
    // Ping-pong: a phase over there-and-back.
    const float u = from - r.start;
    float phase = std::fmod((c.backwards ? 2.0f * span - u : u) + step, 2.0f * span);
    if (phase < 0.0f) phase += 2.0f * span;
    c.backwards = phase > span;
    c.time = r.start + (c.backwards ? 2.0f * span - phase : phase);
    return false;
}

void update_geometry_caches(World& world, GeoCacheLibrary& caches, float dt) {
    world.each<GeometryCache>([&](Entity e, GeometryCache& c) {
        if (!c.playing || c.cache.empty() || !world.active_in_hierarchy(e)) return;
        const std::shared_ptr<const GeoCache> cache = caches.get(c.cache);
        if (!cache || !geometry_cache_advance(c, cache->info().duration(), dt)) return;
        world.events().game.push_back(
            GameEvent{"geocache.finished", Json::object({{"id", world.id_of(e)}, {"cache", c.cache}}), e});
    });
}

std::vector<WorldProblem> geometry_cache_problems(const GeometryCache& c) {
    std::vector<WorldProblem> out;
    if (c.endTime > 0.0f && c.endTime <= c.startTime)
        out.push_back({true, "/endTime",
                       std::format("endTime ({}) is not after startTime ({}): the range holds one instant.", c.endTime,
                                   c.startTime),
                       "Make endTime greater than startTime, or 0 to play to the last frame."});
    if (!c.materials.is_object()) {
        out.push_back({true, "/materials", "`materials` is not an object.",
                       "Write {\"<slot name>\": \"materials/<file>.material.json\"}."});
    } else {
        for (const auto& [slot, value] : c.materials.items())
            if (!value.is_string())
                out.push_back({true, "/materials/" + pointer_key(slot),
                               "The material of slot '" + slot + "' is not a path.",
                               "Write the path of a *.material.json as a string."});
    }
    if (c.cache.empty()) {
        out.push_back({false, "/cache", "No cache: nothing is drawn.", "Set `cache` to a .fageo file."});
        return out;
    }
    const auto opened = GeoCache::open(c.cache);
    if (!opened) return out;  // a missing or damaged file is reported by the file checks
    const GeoCacheInfo& info = (*opened)->info();

    std::vector<std::string> tracks, slots;
    std::uint64_t vertices = 0;
    for (const GeoCacheTrackInfo& t : info.tracks) {
        tracks.push_back(t.name);
        if (!c.track.empty() && t.name != c.track) continue;
        vertices += t.maxVertices;
        for (const std::string& slot : t.materials)
            if (std::find(slots.begin(), slots.end(), slot) == slots.end()) slots.push_back(slot);
    }
    if (!c.track.empty() && std::find(tracks.begin(), tracks.end(), c.track) == tracks.end()) {
        out.push_back({true, "/track", "'" + c.cache + "' has no track '" + c.track + "': nothing is drawn.",
                       did_you_mean(c.track, tracks) + " Leave `track` empty to draw every track."});
        return out;
    }
    if (c.materials.is_object())
        for (const auto& [slot, value] : c.materials.items())
            if (std::find(slots.begin(), slots.end(), slot) == slots.end())
                out.push_back({false, "/materials/" + pointer_key(slot),
                               "'" + c.cache + "' has no material slot '" + slot + "': this entry does nothing.",
                               did_you_mean(slot, slots)});
    if (info.duration() > 0.0 && static_cast<double>(c.startTime) >= info.duration())
        out.push_back({false, "/startTime",
                       std::format("startTime ({}) is at or after the end of the cache ({} s): only the last frame shows.",
                                   c.startTime, static_cast<float>(info.duration())),
                       "Lower startTime."});
    if (vertices > kMobileVertices)
        out.push_back({false, "/cache",
                       std::format("'{}' has up to {} vertices per frame, which is too much for a phone: every frame of "
                                   "it is decoded and uploaded while it plays.",
                                   c.cache, vertices),
                       "For Android or iOS, export a lighter mesh (under 100000 vertices) or draw one `track`."});
    return out;
}

std::uint64_t geo_cache_frame_bytes(const GeoCacheTrackInfo& t) {
    const std::uint64_t per = sizeof(Vec3) * (1u + (t.hasNormals ? 1u : 0u) + (t.hasVelocities ? 1u : 0u)) +
                              (t.hasUvs ? sizeof(Vec2) : 0u) + (t.hasColors ? 4u * sizeof(float) : 0u);
    return std::uint64_t(t.maxVertices) * per + std::uint64_t(t.maxIndices) * sizeof(std::uint32_t);
}

bool geometry_cache_bounds(const GeometryCache& c, const GeoCache& cache, Vec3& lo, Vec3& hi) {
    const GeoCacheInfo& info = cache.info();
    if (info.times.empty()) return false;
    const GeoCacheSample s = cache.sample(info.times.front() + static_cast<double>(c.time));
    const std::size_t frames[2] = {s.frame0, c.interpolate && s.alpha > 0.0f ? s.frame1 : s.frame0};
    bool any = false;
    for (std::size_t t = 0; t < info.tracks.size(); ++t) {
        if (!c.track.empty() && info.tracks[t].name != c.track) continue;
        for (const std::size_t f : frames) {
            const GeoCacheFrameRef& ref = cache.frame(t, f);
            if (!ref.visible) continue;
            lo = any ? min(lo, ref.boundsMin) : ref.boundsMin;
            hi = any ? max(hi, ref.boundsMax) : ref.boundsMax;
            any = true;
        }
    }
    return any;
}

}  // namespace fa
