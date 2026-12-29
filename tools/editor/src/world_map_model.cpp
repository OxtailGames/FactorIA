#include "world_map_model.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <format>
#include <utility>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/json.h"

namespace fa::editor {

namespace {

constexpr int kChunk = 32;  // pixels per side of the chunks a stroke keeps the originals in

std::uint64_t chunk_key(int cx, int cy) { return (std::uint64_t(std::uint32_t(cy)) << 32) | std::uint32_t(cx); }

// 1 at the middle of the brush, 0 at its edge, smooth in between (the same curve as terrain.sculpt: `width` is the share of the radius
// the fade covers; 0 is a hard edge).
float falloff(float t, float width) {
    if (width < 1e-4f) return t <= 1.0f ? 1.0f : 0.0f;
    const float inner = 1.0f - width;
    if (t <= inner) return 1.0f;
    const float f = 1.0f - std::min((t - inner) / width, 1.0f);
    return f * f * (3.0f - 2.0f * f);
}

WorldRect join(WorldRect a, WorldRect b) {
    if (a.empty()) return b;
    if (b.empty()) return a;
    const int x0 = std::min(a.x, b.x), y0 = std::min(a.y, b.y);
    const int x1 = std::max(a.x + a.w, b.x + b.w), y1 = std::max(a.y + a.h, b.y + b.h);
    return {x0, y0, x1 - x0, y1 - y0};
}

WorldRect clip(WorldRect r, int w, int h) {
    const int x0 = std::max(r.x, 0), y0 = std::max(r.y, 0);
    const int x1 = std::min(r.x + r.w, w), y1 = std::min(r.y + r.h, h);
    if (x1 <= x0 || y1 <= y0) return {};
    return {x0, y0, x1 - x0, y1 - y0};
}

std::uint16_t to_u16(float v) { return std::uint16_t(std::clamp(std::lround(v), 0L, 65535L)); }

std::string stem_of(const std::string& elevationPath) {
    std::string s = elevationPath;
    if (s.size() > 4) {
        std::string tail = s.substr(s.size() - 4);
        for (char& c : tail) c = char(std::tolower(static_cast<unsigned char>(c)));
        if (tail == ".png") s.resize(s.size() - 4);
    }
    return s;
}

Result<GrayImage16> read_gray(const std::string& path, const char* what) {
    auto bytes = fs::read_bytes(path);
    if (!bytes)
        return make_error(std::format("{}: cannot read the {} picture: {}", path, what, bytes.error().message),
                          bytes.error().hint.empty() ? "Check the path in the world map document."
                                                     : bytes.error().hint);
    auto img = decode_gray16(bytes->data(), bytes->size(), {}, path);
    if (!img) return img.error();
    return std::move(*img);
}

Result<void> write_file(std::string_view path, const void* data, std::size_t size) {
    auto resolved = fs::resolve_for_write(path, fs::WriteRoot::Project, true);
    if (!resolved) return resolved.error();
    return fs::write_bytes(fs::project_spelling(*resolved), data, size);
}

}  // namespace

Vec2 terrain_local_to_map(Vec2 local, float size) { return {local.x + 0.5f * size, local.y + 0.5f * size}; }
Vec2 map_to_terrain_local(Vec2 map, float size) { return {map.x - 0.5f * size, map.y - 0.5f * size}; }

// ----------------------------------------------------------------------------------------------------------------- loading
Result<WorldMapModel> WorldMapModel::from_data(WorldMapDoc doc, WorldGrid elevation, WorldGrid rainfall,
                                               SculptGrid sculpt, BiomesDoc biomes, int terrainSamples) {
    if (terrainSamples < 2 || terrainSamples > kMaxHeightfieldSide ||
        std::uint64_t(terrainSamples) * std::uint64_t(terrainSamples) > kMaxWorldGridSamples)
        return make_error(std::format("terrain resolution {} is not a heightfield size", terrainSamples),
                          "Use the samples of the terrain (2^k + 1, 33 to 4097).");
    if (auto r = validate_world_map_params(world_map_params(doc), "/"); !r) return r.error();
    if (auto r = validate_world_grid(elevation, "elevation"); !r) return r.error();
    if (!rainfall.empty()) {
        if (auto r = validate_world_grid(rainfall, "rainfall"); !r) return r.error();
    } else {
        rainfall = WorldGrid{};
    }
    if (!sculpt.empty()) {
        if (sculpt.w < 2 || sculpt.h < 2 || std::uint64_t(sculpt.w) * std::uint64_t(sculpt.h) > kMaxWorldGridSamples ||
            sculpt.v.size() != std::size_t(sculpt.w) * std::size_t(sculpt.h))
            return make_error(
                std::format("the sculpt layer is {} x {} with {} samples", sculpt.w, sculpt.h, sculpt.v.size()),
                "A sculpt layer needs width x height 16-bit samples, at least 2 x 2.");
    } else {
        sculpt = SculptGrid{};
    }
    if (auto r = validate_biome_rules(biome_rules(biomes), "/biomes"); !r) return r.error();
    WorldMapModel m;
    m.doc_ = std::move(doc);
    m.elevation_ = std::move(elevation);
    m.rainfall_ = std::move(rainfall);
    m.sculpt_ = std::move(sculpt);
    m.biomes_ = std::move(biomes);
    m.samples_ = terrainSamples;
    // The grids' cell sizes follow the document's size (a caller may pass any).
    m.elevation_.cellSize = m.doc_.size / float(m.elevation_.w - 1);
    if (!m.rainfall_.empty()) m.rainfall_.cellSize = m.doc_.size / float(m.rainfall_.w - 1);
    return m;
}

Result<WorldMapModel> WorldMapModel::load(std::string_view docPath, int terrainSamples) {
    auto doc = load_worldmap(docPath);
    if (!doc) return doc.error();
    auto eImg = read_gray(doc->elevation, "elevation");
    if (!eImg) return eImg.error();
    auto elevation =
        world_grid_from_u16(eImg->samples, eImg->width, eImg->height, doc->size / float(std::max(eImg->width - 1, 1)));
    if (!elevation)
        return make_error(std::format("{}: {}", doc->elevation, elevation.error().message), elevation.error().hint);
    WorldGrid rainfall;
    if (!doc->rainfall.empty()) {
        auto rImg = read_gray(doc->rainfall, "rainfall");
        if (!rImg) return rImg.error();
        auto g = world_grid_from_u16(rImg->samples, rImg->width, rImg->height,
                                     doc->size / float(std::max(rImg->width - 1, 1)));
        if (!g) return make_error(std::format("{}: {}", doc->rainfall, g.error().message), g.error().hint);
        rainfall = std::move(*g);
    }
    SculptGrid sculpt;
    if (!doc->sculpt.empty() && fs::exists(doc->sculpt)) {
        auto sImg = read_gray(doc->sculpt, "sculpt");
        if (!sImg) return sImg.error();
        sculpt.w = sImg->width;
        sculpt.h = sImg->height;
        sculpt.v = std::move(sImg->samples);
    }
    BiomesDoc biomes = default_biomes();
    if (!doc->biomes.empty()) {
        auto b = load_biomes(doc->biomes);
        if (!b) return b.error();
        biomes = std::move(*b);
    }
    return from_data(std::move(*doc), std::move(*elevation), std::move(rainfall), std::move(sculpt), std::move(biomes),
                     terrainSamples);
}

Result<void> WorldMapModel::set_doc(const WorldMapDoc& doc) {
    if (auto r = validate_world_map_params(world_map_params(doc), "/"); !r) return r.error();
    const bool pathsChanged =
        doc.elevation != doc_.elevation || doc.rainfall != doc_.rainfall || doc.sculpt != doc_.sculpt;
    if (doc == doc_) return {};
    doc_ = doc;
    elevation_.cellSize = doc_.size / float(elevation_.w - 1);
    if (!rainfall_.empty()) rainfall_.cellSize = doc_.size / float(rainfall_.w - 1);
    docUnsaved_ = true;
    if (pathsChanged) {  // a layer moved to a new file is written there by the next save
        elevationUnsaved_ = true;
        rainfallUnsaved_ = rainfallUnsaved_ || !rainfall_.empty();
        sculptUnsaved_ = sculptUnsaved_ || !sculpt_.empty();
    }
    return {};
}

// ---------------------------------------------------------------------------------------------------------------- sculpt read
float WorldMapModel::sculpt_metres(int column, int row, int samples) const {
    if (sculpt_.empty() || samples < 2) return 0.0f;
    const auto at = [&](int x, int y) {
        x = std::clamp(x, 0, sculpt_.w - 1);
        y = std::clamp(y, 0, sculpt_.h - 1);
        return sculpt_.v[std::size_t(y) * std::size_t(sculpt_.w) + std::size_t(x)];
    };
    const float hs = doc_.heightScale;
    if (sculpt_.w == samples && sculpt_.h == samples) return sculpt_delta_metres(at(column, row), hs);
    // Another size: bilinear at the same position of the map (first and last sample are the edges).
    const float fx = float(std::clamp(column, 0, samples - 1)) * float(sculpt_.w - 1) / float(samples - 1);
    const float fy = float(std::clamp(row, 0, samples - 1)) * float(sculpt_.h - 1) / float(samples - 1);
    const int x0 = std::min(int(std::floor(fx)), sculpt_.w - 1), y0 = std::min(int(std::floor(fy)), sculpt_.h - 1);
    const float tx = fx - float(x0), ty = fy - float(y0);
    const float a = float(at(x0, y0)), b = float(at(x0 + 1, y0)), c = float(at(x0, y0 + 1)),
                d = float(at(x0 + 1, y0 + 1));
    const float top = a + (b - a) * tx, bottom = c + (d - c) * tx;
    const float v = top + (bottom - top) * ty;
    return (v - float(kSculptNeutral)) * hs / 65535.0f;
}

WorldGrid WorldMapModel::sculpt_metres_grid(int samples) const {
    if (sculpt_.empty() || samples < 2) return {};
    bool any = false;
    for (std::uint16_t s : sculpt_.v)
        if (s != kSculptNeutral) {
            any = true;
            break;
        }
    if (!any) return {};
    WorldGrid g = make_world_grid(samples, samples, doc_.size / float(samples - 1), 0.0f);
    for (int y = 0; y < samples; ++y)
        for (int x = 0; x < samples; ++x)
            g.v[std::size_t(y) * std::size_t(samples) + std::size_t(x)] = sculpt_metres(x, y, samples);
    return g;
}

// -------------------------------------------------------------------------------------------------------------- layer access
bool WorldMapModel::layer_exists(MapLayer layer) const {
    switch (layer) {
        case MapLayer::Elevation: return !elevation_.empty();
        case MapLayer::Rainfall: return !rainfall_.empty();
        case MapLayer::Sculpt: return !sculpt_.empty();
    }
    return false;
}

int WorldMapModel::layer_w(MapLayer layer) const {
    switch (layer) {
        case MapLayer::Elevation: return elevation_.w;
        case MapLayer::Rainfall: return rainfall_.w;
        case MapLayer::Sculpt: return sculpt_.w;
    }
    return 0;
}

int WorldMapModel::layer_h(MapLayer layer) const {
    switch (layer) {
        case MapLayer::Elevation: return elevation_.h;
        case MapLayer::Rainfall: return rainfall_.h;
        case MapLayer::Sculpt: return sculpt_.h;
    }
    return 0;
}

float WorldMapModel::get(MapLayer layer, int x, int y) const {
    const std::size_t i = std::size_t(y) * std::size_t(layer_w(layer)) + std::size_t(x);
    switch (layer) {
        case MapLayer::Elevation: return elevation_.v[i];
        case MapLayer::Rainfall: return rainfall_.v[i];
        case MapLayer::Sculpt: return float(sculpt_.v[i]);
    }
    return 0.0f;
}

void WorldMapModel::put(MapLayer layer, int x, int y, float value) {
    const std::size_t i = std::size_t(y) * std::size_t(layer_w(layer)) + std::size_t(x);
    switch (layer) {
        case MapLayer::Elevation: elevation_.v[i] = std::clamp(value, 0.0f, 1.0f); break;
        case MapLayer::Rainfall: rainfall_.v[i] = std::clamp(value, 0.0f, 1.0f); break;
        case MapLayer::Sculpt: sculpt_.v[i] = to_u16(value); break;
    }
}

bool WorldMapModel::unsaved(MapLayer layer) const {
    switch (layer) {
        case MapLayer::Elevation: return elevationUnsaved_;
        case MapLayer::Rainfall: return rainfallUnsaved_;
        case MapLayer::Sculpt: return sculptUnsaved_;
    }
    return false;
}

void WorldMapModel::mark_unsaved(MapLayer layer) {
    switch (layer) {
        case MapLayer::Elevation: elevationUnsaved_ = true; break;
        case MapLayer::Rainfall: rainfallUnsaved_ = true; break;
        case MapLayer::Sculpt: sculptUnsaved_ = true; break;
    }
}

// ------------------------------------------------------------------------------------------------------------------ strokes
void WorldMapModel::begin_stroke(MapLayer layer) {
    if (strokeOpen_) end_stroke();
    if (layer == MapLayer::Rainfall && rainfall_.empty()) {
        rainfall_ = make_world_grid(elevation_.w, elevation_.h, elevation_.cellSize, kDefaultRainfall);
        if (doc_.rainfall.empty()) doc_.rainfall = stem_of(doc_.elevation) + ".rain.png";
        docUnsaved_ = true;
        rainfallUnsaved_ =
            true;  // the document now names the picture: save must write it even if the stroke is cancelled
    }
    if (layer == MapLayer::Sculpt && sculpt_.empty()) {
        sculpt_.w = sculpt_.h = samples_;
        sculpt_.v.assign(std::size_t(samples_) * std::size_t(samples_), kSculptNeutral);
        if (doc_.sculpt.empty()) doc_.sculpt = stem_of(doc_.elevation) + ".sculpt.png";
        docUnsaved_ = true;
        sculptUnsaved_ = true;  // see the rainfall above
    }
    strokeOpen_ = true;
    strokeLayer_ = layer;
    strokeRect_ = {};
    strokeWasUnsaved_ = unsaved(layer);
    original_.clear();
}

void WorldMapModel::save_chunks(MapLayer layer, WorldRect rect) {
    const int w = layer_w(layer), h = layer_h(layer);
    rect = clip(rect, w, h);
    if (rect.empty()) return;
    for (int cy = rect.y / kChunk; cy <= (rect.y + rect.h - 1) / kChunk; ++cy)
        for (int cx = rect.x / kChunk; cx <= (rect.x + rect.w - 1) / kChunk; ++cx) {
            auto [it, fresh] = original_.try_emplace(chunk_key(cx, cy));
            if (!fresh) continue;
            std::vector<float>& c = it->second;
            c.assign(std::size_t(kChunk) * std::size_t(kChunk), 0.0f);
            for (int y = cy * kChunk; y < std::min((cy + 1) * kChunk, h); ++y)
                for (int x = cx * kChunk; x < std::min((cx + 1) * kChunk, w); ++x)
                    c[std::size_t(y - cy * kChunk) * kChunk + std::size_t(x - cx * kChunk)] = get(layer, x, y);
        }
}

WorldRect WorldMapModel::stamp(const MapBrush& brushIn, std::span<const Vec2> pointsMetres) {
    if (!strokeOpen_ || brushIn.layer != strokeLayer_ || pointsMetres.empty() || !layer_exists(strokeLayer_)) return {};
    const MapLayer layer = strokeLayer_;
    MapBrush b = brushIn;
    brush_clamp(b.brush);
    const int w = layer_w(layer), h = layer_h(layer);
    const float cellX = doc_.size / float(w - 1), cellY = doc_.size / float(h - 1);
    const bool sculpt = layer == MapLayer::Sculpt;
    const float unitsPerMetre = 65535.0f / doc_.heightScale;
    const float amount = std::isfinite(b.amount) ? (sculpt ? b.amount * unitsPerMetre : b.amount) : 0.0f;
    const float lo = 0.0f, hi = sculpt ? 65535.0f : 1.0f;
    float target = std::isfinite(b.value) ? b.value : 0.0f;
    target = sculpt ? float(kSculptNeutral) + target * unitsPerMetre : std::clamp(target, 0.0f, 1.0f);
    const float radius = b.brush.radius, strength = b.brush.strength;

    struct Stamp {
        Vec2 p;
        WorldRect box;
    };
    std::vector<Stamp> stamps;
    WorldRect visited;
    for (const Vec2& p : pointsMetres) {
        if (!std::isfinite(p.x) || !std::isfinite(p.y)) continue;
        const int x0 = int(std::max(std::floor((p.x - radius) / cellX), 0.0f));
        const int y0 = int(std::max(std::floor((p.y - radius) / cellY), 0.0f));
        const float fx1 = std::ceil((p.x + radius) / cellX), fy1 = std::ceil((p.y + radius) / cellY);
        if (fx1 < 0.0f || fy1 < 0.0f) continue;
        const int x1 = int(std::min(fx1, float(w - 1))), y1 = int(std::min(fy1, float(h - 1)));
        if (x1 < x0 || y1 < y0 || x0 > w - 1 || y0 > h - 1) continue;
        const WorldRect box{x0, y0, x1 - x0 + 1, y1 - y0 + 1};
        stamps.push_back({p, box});
        visited = join(visited, box);
    }
    if (stamps.empty()) return {};
    // The work buffer holds the visited pixels and a margin of one pixel for the smoothing.
    const WorldRect workRect = clip({visited.x - 1, visited.y - 1, visited.w + 2, visited.h + 2}, w, h);
    save_chunks(layer, workRect);
    const std::size_t ww = std::size_t(workRect.w);
    std::vector<float> work(ww * std::size_t(workRect.h));
    for (int y = 0; y < workRect.h; ++y)
        for (int x = 0; x < workRect.w; ++x)
            work[std::size_t(y) * ww + std::size_t(x)] = get(layer, workRect.x + x, workRect.y + y);
    auto at = [&](int x, int y) -> float& {
        return work[std::size_t(y - workRect.y) * ww + std::size_t(x - workRect.x)];
    };

    WorldRect changed;
    std::vector<float> before;
    for (const Stamp& s : stamps) {
        const WorldRect margin = clip({s.box.x - 1, s.box.y - 1, s.box.w + 2, s.box.h + 2}, w, h);
        if (b.tool == MapTool::Smooth) {
            before.resize(std::size_t(margin.w) * std::size_t(margin.h));
            for (int y = 0; y < margin.h; ++y)
                for (int x = 0; x < margin.w; ++x)
                    before[std::size_t(y) * std::size_t(margin.w) + std::size_t(x)] = at(margin.x + x, margin.y + y);
        }
        int minX = w, minY = h, maxX = -1, maxY = -1;
        for (int y = s.box.y; y < s.box.y + s.box.h; ++y)
            for (int x = s.box.x; x < s.box.x + s.box.w; ++x) {
                const float dx = float(x) * cellX - s.p.x, dy = float(y) * cellY - s.p.y;
                const float d = std::sqrt(dx * dx + dy * dy);
                if (d > radius) continue;
                const float f = falloff(d / radius, b.brush.falloff);
                if (f <= 0.0f) continue;
                float& v = at(x, y);
                switch (b.tool) {
                    case MapTool::Raise: v += amount * strength * f; break;
                    case MapTool::Lower: v -= amount * strength * f; break;
                    case MapTool::Set: v += (target - v) * strength * f; break;
                    case MapTool::Smooth: {
                        float sum = 0.0f;
                        int n = 0;
                        for (int ny = std::max(y - 1, margin.y); ny <= std::min(y + 1, margin.y + margin.h - 1); ++ny)
                            for (int nx = std::max(x - 1, margin.x); nx <= std::min(x + 1, margin.x + margin.w - 1);
                                 ++nx) {
                                sum += before[std::size_t(ny - margin.y) * std::size_t(margin.w) +
                                              std::size_t(nx - margin.x)];
                                ++n;
                            }
                        v += (sum / float(n) - v) * strength * f;
                        break;
                    }
                }
                v = std::clamp(v, lo, hi);
                minX = std::min(minX, x);
                maxX = std::max(maxX, x);
                minY = std::min(minY, y);
                maxY = std::max(maxY, y);
            }
        if (maxX >= minX) changed = join(changed, {minX, minY, maxX - minX + 1, maxY - minY + 1});
    }
    if (changed.empty()) return {};
    for (int y = visited.y; y < visited.y + visited.h; ++y)
        for (int x = visited.x; x < visited.x + visited.w; ++x) put(layer, x, y, at(x, y));
    strokeRect_ = join(strokeRect_, changed);
    mark_unsaved(layer);
    return changed;
}

MapSnapshot WorldMapModel::snapshot(MapLayer layer, WorldRect rect) const {
    MapSnapshot s;
    s.layer = layer;
    if (!layer_exists(layer)) return s;
    rect = clip(rect, layer_w(layer), layer_h(layer));
    if (rect.empty()) return s;
    s.rect = rect;
    const std::size_t n = std::size_t(rect.w) * std::size_t(rect.h);
    if (layer == MapLayer::Sculpt)
        s.u.reserve(n);
    else
        s.f.reserve(n);
    for (int y = rect.y; y < rect.y + rect.h; ++y)
        for (int x = rect.x; x < rect.x + rect.w; ++x) {
            if (layer == MapLayer::Sculpt)
                s.u.push_back(sculpt_.v[std::size_t(y) * std::size_t(sculpt_.w) + std::size_t(x)]);
            else
                s.f.push_back(get(layer, x, y));
        }
    return s;
}

bool WorldMapModel::restore(const MapSnapshot& s) {
    if (!layer_exists(s.layer)) return false;
    const WorldRect& r = s.rect;
    if (r.empty() || r.x < 0 || r.y < 0 || r.x + r.w > layer_w(s.layer) || r.y + r.h > layer_h(s.layer)) return false;
    const std::size_t n = std::size_t(r.w) * std::size_t(r.h);
    if (s.layer == MapLayer::Sculpt ? s.u.size() != n : s.f.size() != n) return false;
    for (int y = 0; y < r.h; ++y)
        for (int x = 0; x < r.w; ++x) {
            const std::size_t i = std::size_t(y) * std::size_t(r.w) + std::size_t(x);
            if (s.layer == MapLayer::Sculpt)
                sculpt_.v[std::size_t(r.y + y) * std::size_t(sculpt_.w) + std::size_t(r.x + x)] = s.u[i];
            else
                put(s.layer, r.x + x, r.y + y, s.f[i]);
        }
    mark_unsaved(s.layer);
    return true;
}

WorldRect WorldMapModel::apply(const MapEdit& e, bool useAfter) {
    const MapSnapshot& s = useAfter ? e.after : e.before;
    return restore(s) ? s.rect : WorldRect{};
}

void WorldMapModel::push_history(MapEdit edit) {
    for (const MapEdit& e : redo_) historyBytes_ -= std::min(historyBytes_, e.before.bytes() + e.after.bytes());
    redo_.clear();
    historyBytes_ += edit.before.bytes() + edit.after.bytes();
    undo_.push_back(std::move(edit));
    while (undo_.size() > 1 && (undo_.size() > kMapHistorySteps || historyBytes_ > kMapHistoryBytes)) {
        historyBytes_ -= std::min(historyBytes_, undo_.front().before.bytes() + undo_.front().after.bytes());
        undo_.erase(undo_.begin());
    }
}

WorldRect WorldMapModel::end_stroke() {
    if (!strokeOpen_) return {};
    strokeOpen_ = false;
    const WorldRect rect = strokeRect_;
    if (!rect.empty()) {
        MapEdit e;
        e.after = snapshot(strokeLayer_, rect);
        e.before = e.after;
        // Put the originals of the chunks the stroke touched over the rectangle's current pixels.
        for (const auto& [key, c] : original_) {
            const int cx = int(key & 0xFFFFFFFFu), cy = int(key >> 32);
            for (int y = std::max(cy * kChunk, rect.y); y < std::min((cy + 1) * kChunk, rect.y + rect.h); ++y)
                for (int x = std::max(cx * kChunk, rect.x); x < std::min((cx + 1) * kChunk, rect.x + rect.w); ++x) {
                    const float v = c[std::size_t(y - cy * kChunk) * kChunk + std::size_t(x - cx * kChunk)];
                    const std::size_t i = std::size_t(y - rect.y) * std::size_t(rect.w) + std::size_t(x - rect.x);
                    if (strokeLayer_ == MapLayer::Sculpt)
                        e.before.u[i] = to_u16(v);
                    else
                        e.before.f[i] = v;
                }
        }
        push_history(std::move(e));
    }
    original_.clear();
    strokeRect_ = {};
    return rect;
}

WorldRect WorldMapModel::cancel_stroke() {
    if (!strokeOpen_) return {};
    const WorldRect rect = strokeRect_;
    if (!rect.empty()) {
        for (const auto& [key, c] : original_) {
            const int cx = int(key & 0xFFFFFFFFu), cy = int(key >> 32);
            const int w = layer_w(strokeLayer_), h = layer_h(strokeLayer_);
            for (int y = cy * kChunk; y < std::min((cy + 1) * kChunk, h); ++y)
                for (int x = cx * kChunk; x < std::min((cx + 1) * kChunk, w); ++x)
                    put(strokeLayer_, x, y, c[std::size_t(y - cy * kChunk) * kChunk + std::size_t(x - cx * kChunk)]);
        }
    }
    // Every pixel is as it was: so is whether there is something to save.
    if (!strokeWasUnsaved_) switch (strokeLayer_) {
            case MapLayer::Elevation: elevationUnsaved_ = false; break;
            case MapLayer::Rainfall: rainfallUnsaved_ = false; break;
            case MapLayer::Sculpt: sculptUnsaved_ = false; break;
        }
    strokeOpen_ = false;
    original_.clear();
    strokeRect_ = {};
    return rect;
}

std::optional<MapChange> WorldMapModel::undo() {
    if (strokeOpen_) end_stroke();
    if (undo_.empty()) return std::nullopt;
    MapEdit e = std::move(undo_.back());
    undo_.pop_back();
    const WorldRect r = apply(e, false);
    const MapChange c{e.before.layer, r};
    redo_.push_back(std::move(e));
    return c;
}

std::optional<MapChange> WorldMapModel::redo() {
    if (strokeOpen_) end_stroke();
    if (redo_.empty()) return std::nullopt;
    MapEdit e = std::move(redo_.back());
    redo_.pop_back();
    const WorldRect r = apply(e, true);
    const MapChange c{e.after.layer, r};
    undo_.push_back(std::move(e));
    return c;
}

// ------------------------------------------------------------------------------------------------------------------- saving
Result<void> WorldMapModel::save(std::string_view docPath, std::vector<std::string>* written) {
    const auto write_layer = [&](const std::string& path, const std::vector<std::uint16_t>& samples, int w,
                                 int h) -> Result<void> {
        GrayImage16 img;
        img.width = w;
        img.height = h;
        img.sixteenBit = true;
        img.samples = samples;
        const std::vector<std::uint8_t> png = encode_png_gray16(img);
        if (png.empty())
            return make_error(std::format("{}: the picture could not be encoded", path), "Check the grid size.");
        auto r = write_file(path, png.data(), png.size());
        if (!r)
            return make_error(std::format("{}: cannot write the picture: {}", path, r.error().message), r.error().hint);
        if (written) written->push_back(path);
        return {};
    };
    const auto painted = [&](const WorldGrid& g) {
        std::vector<std::uint16_t> out(g.v.size());
        for (std::size_t i = 0; i < out.size(); ++i) out[i] = to_u16(g.v[i] * 65535.0f);
        return out;
    };
    if (elevationUnsaved_) {
        if (auto r = write_layer(doc_.elevation, painted(elevation_), elevation_.w, elevation_.h); !r) return r;
        elevationUnsaved_ = false;
    }
    if (rainfallUnsaved_ && !rainfall_.empty()) {
        if (auto r = write_layer(doc_.rainfall, painted(rainfall_), rainfall_.w, rainfall_.h); !r) return r;
        rainfallUnsaved_ = false;
    }
    if (sculptUnsaved_ && !sculpt_.empty()) {
        if (auto r = write_layer(doc_.sculpt, sculpt_.v, sculpt_.w, sculpt_.h); !r) return r;
        sculptUnsaved_ = false;
    }
    const std::string text = dump_json(worldmap_to_json(doc_)) + "\n";  // the document is small: always written, last
    auto r = write_file(docPath, text.data(), text.size());
    if (!r)
        return make_error(std::format("{}: cannot write the document: {}", docPath, r.error().message), r.error().hint);
    if (written) written->push_back(std::string(docPath));
    docUnsaved_ = false;
    return {};
}

}  // namespace fa::editor
