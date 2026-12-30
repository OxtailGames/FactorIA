#include "fa/scene/mesh_relief.h"

#include <algorithm>
#include <exception>
#include <unordered_map>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_clusters.h"
#include "fa/scene/mesh_displacement.h"
#include "fa/scene/mesh_geometry.h"
#include "fa/scene/mesh_surface.h"
#include "fa/scene/world.h"

namespace fa::displacement {

namespace {

constexpr std::uint64_t kKeptTriangles = 8'000'000;

struct Stamp {
    std::int64_t size = 0, time = 0;
    bool operator==(const Stamp&) const = default;
};

Stamp stamp_of(const std::string& path) { return {fs::file_size(path), fs::modified_time(path)}; }

struct Relief {
    Stamp mesh, map;
    std::uint64_t limit = 0, used = 0;
    std::shared_ptr<const clusters::Source> source;  // null: it cannot be made
    std::shared_ptr<const MeshSurface> surface;      // the two below from `source`, when first asked for
    std::shared_ptr<const MeshGeometry> geometry;

    std::uint64_t triangles() const { return source ? source->indices.size() / 3 : 0; }
};

struct Kept {
    std::unordered_map<std::string, Relief> reliefs;                    // by name_of
    std::unordered_map<std::string, std::pair<Stamp, bool>> materials;  // whether its shader moves the vertices
    std::uint64_t clock = 0;
};

Kept& kept() {
    static Kept k;
    return k;
}

Result<clusters::Source> cut_of_file(const std::string& file, float maxError) {
    return decode_cut_file(file, maxError);
}

bool file_has(const std::string& file, const clusters::Key& key) {
    const std::int64_t size = fs::file_size(file);
    if (size < 0) return false;
    const clusters::Reader read = [&](std::uint64_t offset, std::uint64_t n) {
        return fs::read_range(file, offset, n);
    };
    const auto info = clusters::read_cluster_info(read, std::uint64_t(size), file);
    return info && info->key == key;
}

Result<clusters::Source> make(const Settings& settings, const Options& options) {
    const std::string name = name_of(settings);
    const auto key = content_key(settings, options);
    const std::string cached = cache_path(name), packed = packed_path(name);
    if (key && file_has(cached, *key)) {
        auto cut = cut_of_file(cached, target_error(settings));
        if (cut) return cut;  // a damaged file: made again below
    }
    // A package's file, which may come without what it was made from.
    if (fs::exists(packed) && (!key || file_has(packed, *key))) return cut_of_file(packed, target_error(settings));
    if (!key) return key.error();
    const auto height = read_height(settings, options.limits);
    if (!height) return height.error();
    const auto flat = read_source(settings.mesh, options.limits);
    if (!flat) return flat.error();
    return displace(*flat, *height, settings, options.maxTriangles ? options.maxTriangles : kDefaultTriangles, nullptr,
                    nullptr);
}

Relief* relief_of(const World& world, const MeshRenderer& renderer) {
    const auto settings = settings_of(renderer);
    if (!settings) return nullptr;
    Kept& k = kept();
    if (!renderer.material.empty()) {
        const std::string material = fs::normalize(renderer.material);
        const Stamp stamp = stamp_of(material);
        auto [at, fresh] = k.materials.try_emplace(material);
        if (fresh || !(at->second.first == stamp)) at->second = {stamp, material_moves_vertices(material)};
        if (at->second.second) return nullptr;
    }
    Options options;
    options.limits = world.import_limits();
    options.maxTriangles = world.displacement_triangles();
    const Stamp mesh = fs::exists(settings->mesh) ? stamp_of(settings->mesh) : Stamp{};
    const Stamp map = stamp_of(settings->map);
    Relief& r = k.reliefs[name_of(*settings)];
    const bool fresh = r.used == 0;
    r.used = ++k.clock;
    if (fresh || !(r.mesh == mesh) || !(r.map == map) || r.limit != options.maxTriangles) {
        r = Relief{mesh, map, options.maxTriangles, r.used, nullptr, nullptr, nullptr};
        std::string error, hint;
        try {
            auto made = make(*settings, options);
            if (made) {
                r.source = std::make_shared<const clusters::Source>(std::move(*made));
            } else {
                error = made.error().message;
                hint = made.error().hint;
            }
        } catch (const std::bad_alloc&) {
            error = "there is not enough memory to make " + settings->mesh + " displaced";
            hint = "Set a larger displacementError.";
        }
        if (!r.source)
            FA_WARN("scene", "{}: used flat, its displacement map '{}' was not applied: {}. {}", settings->mesh,
                    settings->map, error, hint);
    }
    // Over the budget, the least recently asked for goes (never the one being answered).
    std::uint64_t total = 0;
    for (const auto& [name, other] : k.reliefs) total += other.triangles();
    while (total > kKeptTriangles) {
        auto oldest = k.reliefs.end();
        for (auto it = k.reliefs.begin(); it != k.reliefs.end(); ++it)
            if (&it->second != &r && it->second.triangles() > 0 &&
                (oldest == k.reliefs.end() || it->second.used < oldest->second.used))
                oldest = it;
        if (oldest == k.reliefs.end()) break;
        total -= oldest->second.triangles();
        k.reliefs.erase(oldest);
    }
    return r.source ? &r : nullptr;
}

}  // namespace

std::shared_ptr<const clusters::Source> relief_source(const World& world, const MeshRenderer& renderer) {
    const Relief* r = relief_of(world, renderer);
    return r ? r->source : nullptr;
}

std::shared_ptr<const MeshSurface> relief_surface(const World& world, const MeshRenderer& renderer) {
    Relief* r = relief_of(world, renderer);
    if (!r) return nullptr;
    if (!r->surface) {
        auto out = std::make_shared<MeshSurface>();
        const clusters::Source& s = *r->source;
        out->positions = s.positions;
        out->uvs = s.uv0;
        out->uvs.resize(s.positions.size());
        out->indices = s.indices;
        if (!s.positions.empty()) out->bmin = out->bmax = s.positions.front();
        for (const Vec3& p : s.positions) {
            out->bmin = min(out->bmin, p);
            out->bmax = max(out->bmax, p);
        }
        r->surface = std::move(out);
    }
    return r->surface;
}

std::shared_ptr<const MeshGeometry> relief_geometry(const World& world, const MeshRenderer& renderer) {
    Relief* r = relief_of(world, renderer);
    if (!r) return nullptr;
    if (!r->geometry) {
        auto out = std::make_shared<MeshGeometry>();
        const clusters::Source& s = *r->source;
        out->positions = s.positions;
        out->indices = s.indices;
        if (!s.positions.empty()) out->bmin = out->bmax = s.positions.front();
        for (const Vec3& p : s.positions) {
            out->bmin = min(out->bmin, p);
            out->bmax = max(out->bmax, p);
        }
        r->geometry = std::move(out);
    }
    return r->geometry;
}

}  // namespace fa::displacement
