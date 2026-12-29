#include "world_map_tiles.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <iterator>
#include <utility>

#include "fa/platform/app.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {

constexpr std::uint32_t kBiomePalette[] = {0x28'46'96, 0xE6'D7'96, 0xF5'F5'FA, 0xAA'BE'B4, 0x82'82'87, 0xDC'B4'5A,
                                           0x14'6E'32, 0x28'8C'3C, 0x78'B4'46, 0x96'64'3C, 0xC8'5A'5A, 0xAA'5A'BE};

struct Rgb {
    float r, g, b;
};

Rgb mix(Rgb a, Rgb b, float t) { return Rgb{a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t}; }

// A height 0..1 as a map colour: sea blue below the sea level, then green, brown and white.
Rgb height_colour(float e, float sea) {
    if (e <= sea)
        return mix(Rgb{0.08f, 0.16f, 0.45f}, Rgb{0.2f, 0.4f, 0.7f}, sea > 0 ? std::clamp(e / sea, 0.0f, 1.0f) : 1.0f);
    const float t = std::clamp((e - sea) / std::max(1.0f - sea, 1e-3f), 0.0f, 1.0f);
    if (t < 0.35f) return mix(Rgb{0.78f, 0.74f, 0.5f}, Rgb{0.25f, 0.55f, 0.25f}, t / 0.35f);
    if (t < 0.7f) return mix(Rgb{0.25f, 0.55f, 0.25f}, Rgb{0.5f, 0.38f, 0.26f}, (t - 0.35f) / 0.35f);
    return mix(Rgb{0.5f, 0.38f, 0.26f}, Rgb{0.97f, 0.97f, 1.0f}, (t - 0.7f) / 0.3f);
}

std::uint8_t byte_of(float v) { return static_cast<std::uint8_t>(std::clamp(v, 0.0f, 1.0f) * 255.0f + 0.5f); }

// Bilinear over the pixels, which are the vertices of the map (u 0 is the first one, 1 the last).
float sample(const std::vector<std::uint16_t>& v, int w, int h, float u, float vv) {
    const float x = std::clamp(u, 0.0f, 1.0f) * static_cast<float>(w - 1);
    const float y = std::clamp(vv, 0.0f, 1.0f) * static_cast<float>(h - 1);
    const int x0 = static_cast<int>(x), y0 = static_cast<int>(y);
    const int x1 = std::min(x0 + 1, w - 1), y1 = std::min(y0 + 1, h - 1);
    const float fx = x - static_cast<float>(x0), fy = y - static_cast<float>(y0);
    const auto at = [&](int cx, int cy) {
        return static_cast<float>(
            v[static_cast<std::size_t>(cy) * static_cast<std::size_t>(w) + static_cast<std::size_t>(cx)]);
    };
    const float a = at(x0, y0) + (at(x1, y0) - at(x0, y0)) * fx;
    const float b = at(x0, y1) + (at(x1, y1) - at(x0, y1)) * fx;
    return (a + (b - a) * fy) / 65535.0f;
}

bool complete(const std::vector<std::uint16_t>& v, int w, int h) {
    return w > 0 && h > 0 && v.size() == static_cast<std::size_t>(w) * static_cast<std::size_t>(h);
}

bool overlaps(const MapArea& a, const MapArea& b) { return a.u0 < b.u1 && b.u0 < a.u1 && a.v0 < b.v1 && b.v0 < a.v1; }

}  // namespace

Color map_biome_colour(int id) {
    const std::uint32_t c = kBiomePalette[static_cast<std::size_t>(std::max(id, 0)) % std::size(kBiomePalette)];
    return Color::rgba8(static_cast<std::uint8_t>(c >> 16), static_cast<std::uint8_t>(c >> 8),
                        static_cast<std::uint8_t>(c), 255);
}

// ---- the pyramid ----------------------------------------------------------------------------------------------------

int MapPyramid::texels(int level) const {
    const int step = 1 << std::clamp(level, 0, 30);
    return std::max(1, (pixels + step - 1) / step);
}

int MapPyramid::top() const {
    int level = 0;
    while (texels(level) > kMapTile) ++level;
    return level;
}

int MapPyramid::level_for(float screenPixels) const {
    const int most = top();
    int level = 0;
    while (level<most&& static_cast<float>(texels(level))> screenPixels) ++level;
    return level;
}

int MapPyramid::width(const MapTileKey& key) const {
    return std::clamp(texels(key.level) - key.x * kMapTile, 0, kMapTile);
}

int MapPyramid::height(const MapTileKey& key) const {
    return std::clamp(texels(key.level) - key.y * kMapTile, 0, kMapTile);
}

MapArea MapPyramid::area(const MapTileKey& key) const {
    const float side = static_cast<float>(texels(key.level));
    const auto at = [side](int texel) { return std::min(1.0f, static_cast<float>(texel) / side); };
    return MapArea{at(key.x * kMapTile), at(key.y * kMapTile), at(key.x * kMapTile + width(key)),
                   at(key.y * kMapTile + height(key))};
}

std::vector<MapTileKey> map_tiles_in(const MapPyramid& pyramid, int level, const MapArea& view, std::size_t most) {
    std::vector<MapTileKey> out;
    const int side = pyramid.texels(level);
    const int tiles = (side + kMapTile - 1) / kMapTile;
    const auto tile_of = [&](float at) {
        const float texel = std::clamp(at, 0.0f, 1.0f) * static_cast<float>(side);
        return std::clamp(static_cast<int>(texel) / kMapTile, 0, tiles - 1);
    };
    if (view.u1 <= 0.0f || view.v1 <= 0.0f || view.u0 >= 1.0f || view.v0 >= 1.0f) return out;
    const int x0 = tile_of(view.u0), x1 = tile_of(view.u1), y0 = tile_of(view.v0), y1 = tile_of(view.v1);
    for (int y = y0; y <= y1; ++y)
        for (int x = x0; x <= x1; ++x) out.push_back({level, x, y});
    // Twice the middle, so that it stays a whole number.
    const int cx = x0 + x1, cy = y0 + y1;
    std::stable_sort(out.begin(), out.end(), [cx, cy](const MapTileKey& a, const MapTileKey& b) {
        const int da = std::abs(2 * a.x - cx) + std::abs(2 * a.y - cy);
        const int db = std::abs(2 * b.x - cx) + std::abs(2 * b.y - cy);
        return da < db;
    });
    if (out.size() > most) out.resize(most);
    return out;
}

// ---- the colours ----------------------------------------------------------------------------------------------------

std::vector<std::uint8_t> map_tile_pixels(const MapPaint& paint, const MapLook& look, const MapPyramid& pyramid,
                                          const MapTileKey& key) {
    const int w = pyramid.width(key), h = pyramid.height(key);
    std::vector<std::uint8_t> out(static_cast<std::size_t>(w) * static_cast<std::size_t>(h) * 4, 255);
    if (!complete(paint.elevation, paint.w, paint.h)) return out;
    const float texel = 1.0f / static_cast<float>(pyramid.texels(key.level));
    // The light comes from the north-west: the ground that faces it is lighter. Never taken over less than 1/1024 of the
    // map, so that the noise of one pixel does not become a slope.
    const float step = std::max(texel, 1.0f / 1024.0f);
    const float steep = 28.0f / (96.0f * step);
    const bool rained = complete(paint.rain, paint.rainW, paint.rainH);
    const bool biomes = look.biomeSide > 0 && look.biomes.size() == static_cast<std::size_t>(look.biomeSide) *
                                                                        static_cast<std::size_t>(look.biomeSide);
    std::size_t i = 0;
    for (int row = 0; row < h; ++row) {
        const float v = (static_cast<float>(key.y * kMapTile + row) + 0.5f) * texel;
        for (int column = 0; column < w; ++column, i += 4) {
            const float u = (static_cast<float>(key.x * kMapTile + column) + 0.5f) * texel;
            const float e = sample(paint.elevation, paint.w, paint.h, u, v);
            const float slope = sample(paint.elevation, paint.w, paint.h, u - step, v - step) -
                                sample(paint.elevation, paint.w, paint.h, u + step, v + step);
            const float shade = std::clamp(1.0f + slope * steep, 0.65f, 1.35f);
            Rgb colour = height_colour(e, look.seaLevel);
            colour = Rgb{colour.r * shade, colour.g * shade, colour.b * shade};
            if (biomes) {
                const int bx =
                    std::clamp(static_cast<int>(u * static_cast<float>(look.biomeSide)), 0, look.biomeSide - 1);
                const int by =
                    std::clamp(static_cast<int>(v * static_cast<float>(look.biomeSide)), 0, look.biomeSide - 1);
                const Color b = map_biome_colour(
                    look.biomes[static_cast<std::size_t>(by) * static_cast<std::size_t>(look.biomeSide) +
                                static_cast<std::size_t>(bx)]);
                colour = mix(colour, Rgb{b.r, b.g, b.b}, 0.55f);
            }
            if (look.rain) {
                const float r = rained ? sample(paint.rain, paint.rainW, paint.rainH, u, v) : kDefaultRainfall;
                colour = mix(colour, Rgb{0.1f, 0.35f, 1.0f}, std::clamp(r, 0.0f, 1.0f) * 0.6f);
            }
            out[i] = byte_of(colour.r);
            out[i + 1] = byte_of(colour.g);
            out[i + 2] = byte_of(colour.b);
        }
    }
    return out;
}

std::uint16_t map_quantize_value(float value) {
    return static_cast<std::uint16_t>(std::clamp(value, 0.0f, 1.0f) * 65535.0f + 0.5f);
}

std::vector<std::uint16_t> map_quantize(const WorldGrid& grid, WorldRect rect) {
    std::vector<std::uint16_t> out;
    if (rect.empty() || rect.x < 0 || rect.y < 0 || rect.x + rect.w > grid.w || rect.y + rect.h > grid.h) return out;
    out.resize(static_cast<std::size_t>(rect.w) * static_cast<std::size_t>(rect.h));
    std::size_t i = 0;
    for (int y = rect.y; y < rect.y + rect.h; ++y) {
        const float* row = grid.v.data() + static_cast<std::size_t>(y) * static_cast<std::size_t>(grid.w);
        for (int x = rect.x; x < rect.x + rect.w; ++x)
            out[i++] = map_quantize_value(row[x]);
    }
    return out;
}

// ---- the worker -----------------------------------------------------------------------------------------------------

MapTileWorker::~MapTileWorker() {
    {
        const std::lock_guard lock(mutex_);
        stop_ = true;
    }
    wake_.notify_all();
    if (thread_.joinable()) thread_.join();
}

void MapTileWorker::start() {
    if (!thread_.joinable()) thread_ = std::thread([this] { run(); });
}

std::uint64_t MapTileWorker::push(Change change) {
    std::uint64_t serial = 0;
    {
        const std::lock_guard lock(mutex_);
        serial = change.serial = ++serial_;
        if (change.paint) std::erase_if(changes_, [](const Change& c) { return !c.look; });  // all of it replaces them
        changes_.push_back(std::move(change));
    }
    start();
    wake_.notify_all();
    return serial;
}

std::uint64_t MapTileWorker::set_paint(MapPaint paint) {
    Change change;
    change.paint = std::make_shared<MapPaint>(std::move(paint));
    return push(std::move(change));
}

std::uint64_t MapTileWorker::patch(bool rain, WorldRect rect, std::vector<std::uint16_t> values) {
    Change change;
    change.rain = rain;
    change.rect = rect;
    change.values = std::move(values);
    return push(std::move(change));
}

std::uint64_t MapTileWorker::set_look(std::shared_ptr<const MapLook> look) {
    Change change;
    change.look = std::move(look);
    return push(std::move(change));
}

std::uint64_t MapTileWorker::blank(bool rain, int w, int h, std::uint16_t value) {
    Change change;
    change.rain = rain;
    change.rect = WorldRect{0, 0, std::max(w, 0), std::max(h, 0)};
    change.fill = value;
    return push(std::move(change));
}

void MapTileWorker::release() {
    {
        const std::lock_guard lock(mutex_);
        held_ = true;
    }
    (void)set_paint(MapPaint{});  // the old vectors are freed by the thread
}

void MapTileWorker::resume() {
    {
        const std::lock_guard lock(mutex_);
        held_ = false;
    }
    wake_.notify_all();
}

std::size_t MapTileWorker::paint_bytes() const {
    const std::lock_guard lock(mutex_);
    return paintBytes_;
}

void MapTileWorker::want(const MapPyramid& pyramid, std::vector<MapTileKey> keys) {
    std::reverse(keys.begin(), keys.end());
    {
        const std::lock_guard lock(mutex_);
        // One in hand, or made and not yet taken, is asked for again only once it has arrived and is still old.
        std::erase_if(keys, [this](const MapTileKey& key) {
            return key == making_ || std::any_of(done_.begin(), done_.end(),
                                                 [&key](const MapTileImage& image) { return image.key == key; });
        });
        pyramid_ = pyramid;
        wanted_ = std::move(keys);
    }
    start();
    wake_.notify_all();
}

std::vector<MapTileImage> MapTileWorker::take() {
    const std::lock_guard lock(mutex_);
    return std::exchange(done_, {});
}

bool MapTileWorker::busy() const {
    const std::lock_guard lock(mutex_);
    return working_ || (!held_ && !wanted_.empty());
}

void MapTileWorker::wait_idle() {
    std::unique_lock lock(mutex_);
    idle_.wait(lock, [this] { return stop_ || (!working_ && changes_.empty() && (held_ || wanted_.empty())); });
}

void MapTileWorker::run() {
    MapPaint paint;
    std::shared_ptr<const MapLook> look = std::make_shared<MapLook>();
    std::uint64_t applied = 0;
    std::unique_lock lock(mutex_);
    for (;;) {
        wake_.wait(lock, [this] { return stop_ || !changes_.empty() || (!held_ && !wanted_.empty()); });
        if (stop_) return;
        const std::vector<Change> changes = std::exchange(changes_, {});
        const bool make = !held_ && !wanted_.empty();
        const MapTileKey key = make ? wanted_.back() : MapTileKey{};
        if (make) {
            wanted_.pop_back();
            making_ = key;
        }
        const MapPyramid pyramid = pyramid_;
        working_ = true;
        lock.unlock();
        MapTileImage image;
        bool made = false;
        try {
            for (const Change& c : changes) {
                applied = c.serial;
                if (c.look) look = c.look;
                if (c.paint) paint = std::move(*c.paint);
                if (c.fill) {
                    (c.rain ? paint.rain : paint.elevation)
                        .assign(static_cast<std::size_t>(c.rect.w) * static_cast<std::size_t>(c.rect.h), *c.fill);
                    (c.rain ? paint.rainW : paint.w) = c.rect.w;
                    (c.rain ? paint.rainH : paint.h) = c.rect.h;
                }
                if (c.values.empty()) continue;
                std::vector<std::uint16_t>& into = c.rain ? paint.rain : paint.elevation;
                const int w = c.rain ? paint.rainW : paint.w, h = c.rain ? paint.rainH : paint.h;
                const WorldRect r = c.rect;
                if (!complete(into, w, h) || r.x < 0 || r.y < 0 || r.x + r.w > w || r.y + r.h > h ||
                    c.values.size() != static_cast<std::size_t>(r.w) * static_cast<std::size_t>(r.h))
                    continue;
                for (int y = 0; y < r.h; ++y)
                    std::copy_n(c.values.begin() + static_cast<std::ptrdiff_t>(y) * r.w, r.w,
                                into.begin() + static_cast<std::ptrdiff_t>(r.y + y) * w + r.x);
            }
            if (make && pyramid.width(key) > 0 && pyramid.height(key) > 0) {
                image.key = key;
                image.serial = applied;
                image.width = pyramid.width(key);
                image.height = pyramid.height(key);
                image.rgba = map_tile_pixels(paint, *look, pyramid, key);
                made = true;
            }
        } catch (const std::exception&) {
            made = false;  // out of memory: the tile stays as it was, and is asked for again after the next change
        }
        const std::size_t bytes = (paint.elevation.size() + paint.rain.size()) * sizeof(std::uint16_t);
        lock.lock();
        working_ = false;
        making_.reset();
        paintBytes_ = bytes;
        if (made) done_.push_back(std::move(image));
        const bool finished = changes_.empty() && (held_ || wanted_.empty());
        if (made) app_wake("world map");
        if (finished) idle_.notify_all();
    }
}

// ---- the textures ---------------------------------------------------------------------------------------------------

void MapTileCache::touched(const MapPyramid& pyramid, const MapArea& area, std::uint64_t serial) {
    const bool all = area.u0 <= 0.0f && area.v0 <= 0.0f && area.u1 >= 1.0f && area.v1 >= 1.0f;
    if (all) newest_ = serial;
    for (auto& [key, entry] : entries_) {
        // The shade of a tile reads the pixels around it, so a change just outside changes it too.
        const float pad = std::max(1.0f / static_cast<float>(pyramid.texels(key.level)), 1.0f / 1024.0f) +
                          1.0f / static_cast<float>(std::max(pyramid.pixels - 1, 1));
        const MapArea tile = pyramid.area(key);
        const MapArea reads{tile.u0 - pad, tile.v0 - pad, tile.u1 + pad, tile.v1 + pad};
        if (all || overlaps(reads, area)) entry.changed = serial;
    }
}

std::vector<MapTileKey> MapTileCache::missing(const std::vector<MapTileKey>& keys, std::uint64_t draw) {
    std::vector<MapTileKey> out;
    for (const MapTileKey& key : keys) {
        const auto [at, fresh] = entries_.try_emplace(key);
        Entry& e = at->second;
        if (fresh) e.changed = newest_;
        e.used = draw;
        if (!e.made || e.shows < e.changed) out.push_back(key);
    }
    return out;
}

void MapTileCache::put(const MapTileImage& image, std::uint64_t draw) {
    const auto at = entries_.find(image.key);
    if (at == entries_.end()) return;  // dropped since it was asked for
    Entry& e = at->second;
    if (e.made && image.serial < e.shows) return;
    if (e.view != 0) drop_(e.image, e.view);
    e.image = e.view = 0;
    if (!image.rgba.empty() && !ui::make_texture(image.width, image.height, image.rgba.data(), e.image, e.view))
        e.image = e.view = 0;
    e.width = image.width;
    e.height = image.height;
    e.shows = image.serial;
    e.used = std::max(e.used, draw);
    e.made = true;
    ++revision_;
}

void MapTileCache::retire() {
    while (entries_.size() > kMapTilesKept) {
        const auto oldest = std::min_element(entries_.begin(), entries_.end(), [](const auto& a, const auto& b) {
            return a.second.used < b.second.used;
        });
        if (oldest->second.view != 0) drop_(oldest->second.image, oldest->second.view);
        entries_.erase(oldest);
        ++revision_;
    }
}

void MapTileCache::clear() {
    for (const auto& [key, e] : entries_)
        if (e.view != 0) drop_(e.image, e.view);
    entries_.clear();
    newest_ = 0;
    ++revision_;
}

const MapTileCache::Entry* MapTileCache::find(const MapTileKey& key) const {
    const auto at = entries_.find(key);
    return at == entries_.end() ? nullptr : &at->second;
}

}  // namespace fa::editor
