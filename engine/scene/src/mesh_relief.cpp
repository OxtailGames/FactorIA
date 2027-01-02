#include "fa/core/features.h"
#include "fa/scene/mesh_relief.h"

#include <algorithm>
#include <atomic>
#include <exception>
#include <filesystem>
#include <new>
#include <unordered_map>
#include <utility>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/core/log.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_displacement.h"
#include "fa/scene/mesh_geometry.h"
#include "fa/scene/mesh_surface.h"
#include "fa/scene/world.h"

namespace fa::displacement {

namespace {

constexpr std::uint64_t kKeptTriangles = 8'000'000;
constexpr std::size_t kKeptEntries = 4096;  // an animated setting makes a new pair each frame

struct Stamp {
    std::int64_t size = 0, time = 0;
    bool operator==(const Stamp&) const = default;
};

Stamp stamp_of(const std::string& path) { return {fs::file_size(path), fs::modified_time(path)}; }

struct Relief {
    Stamp mesh, map;
    std::uint64_t limit = 0, used = 0;
    std::optional<clusters::Key> key;                // of what it is made from
    bool made = false;                               // `source` is the answer
    std::shared_ptr<const clusters::Source> source;  // null when made: it cannot be made
    std::shared_ptr<const MeshSurface> surface;      // the two below from `source`, when first asked for
    std::shared_ptr<const MeshGeometry> geometry;
    bool copyHere = false;    // a job had no memory for the copy: whoever asks makes it
    std::uint64_t asked = 0;  // the frame it was last asked for in (next_relief_frame)
    std::uint64_t since = 0;  // the frame it was first asked for while it was not there; 0 once it arrived

    std::uint64_t triangles() const { return source ? source->indices.size() / 3 : 0; }
};

struct Kept {
    std::unordered_map<std::string, Relief> reliefs;                    // by name_of
    std::unordered_map<std::string, std::pair<Stamp, bool>> materials;  // whether its shader moves the vertices
    std::uint64_t clock = 0;
    std::uint64_t frame = 1;  // next_relief_frame
    std::uint64_t budget = kKeptTriangles;
};

Kept& kept() {
    static Kept k;
    return k;
}

// What a caller of the kept entry needs.
enum class Need { Key, Source, Surface, Geometry };

std::shared_ptr<const MeshSurface> surface_of(const clusters::Source& s) {
    auto out = std::make_shared<MeshSurface>();
    out->positions = s.positions;
    out->uvs = s.uv0;
    out->uvs.resize(s.positions.size());
    out->indices = s.indices;
    if (!s.positions.empty()) out->bmin = out->bmax = s.positions.front();
    for (const Vec3& p : s.positions) {
        out->bmin = min(out->bmin, p);
        out->bmax = max(out->bmax, p);
    }
    build_ray_runs(*out);  // the pointer and the editor cast at millions of triangles
    return out;
}

std::shared_ptr<const MeshGeometry> geometry_of(const clusters::Source& s) {
    auto out = std::make_shared<MeshGeometry>();
    out->positions = s.positions;
    out->indices = s.indices;
    if (!s.positions.empty()) out->bmin = out->bmax = s.positions.front();
    for (const Vec3& p : s.positions) {
        out->bmin = min(out->bmin, p);
        out->bmax = max(out->bmax, p);
    }
    return out;
}

Result<clusters::FileInfo> info_of(const std::string& file) {
    const std::int64_t size = fs::file_size(file);
    const clusters::Reader read = [&](std::uint64_t offset, std::uint64_t n) {
        return fs::read_range(file, offset, n);
    };
    return clusters::read_cluster_info(read, size < 0 ? 0 : std::uint64_t(size), file);
}

bool file_has(const std::string& file, const clusters::Key& key) {
    if (fs::file_size(file) < 0) return false;
    const auto info = info_of(file);
    return info && info->key == key;
}

// The key of the pair; a package may come without what the pair was made from, and then its file says it.
Result<clusters::Key> key_of(const Settings& settings, const Options& options) {
    auto key = content_key(settings, options);
    if (key) return key;
    const std::string packed = packed_path(name_of(settings));
    if (!fs::exists(packed)) return key;
    const auto info = info_of(packed);
    if (!info) return info.error();
    return info->key;
}

// What the making of one pair found.
struct Made {
    std::optional<clusters::Key> key;
    std::shared_ptr<const clusters::Source> source;  // null: it cannot be made
    std::shared_ptr<const MeshSurface> surface;      // only when a job was asked for them
    std::shared_ptr<const MeshGeometry> geometry;
    std::string error, hint;
};

// The cut of the pair's file when it is current, else the same cut of the same bytes made in memory: nothing is written.
Result<clusters::Source> cut_of(const Settings& settings, const Options& options, const clusters::Key& key) {
    const std::string name = name_of(settings);
    const float error = target_error(settings);
    const std::string cached = cache_path(name), packed = packed_path(name);
    if (file_has(cached, key)) {
        auto cut = decode_cut_file(cached, error);
        if (cut) return cut;  // a damaged file: made again below
    }
    if (file_has(packed, key)) return decode_cut_file(packed, error);
    const auto baked = bake(settings, options);
    if (!baked) return baked.error();
    const clusters::Reader read = memory_reader(baked->bytes);
    const auto info = clusters::read_cluster_info(read, baked->bytes.size(), name);
    if (!info) return info.error();
    return decode_cut(read, *info, error, name);
}

// Any thread.
Made make(const Settings& settings, const Options& options) {
    Made out;
    try {
        const auto key = key_of(settings, options);
        if (!key) {
            out.error = key.error().message;
            out.hint = key.error().hint;
            return out;
        }
        out.key = *key;
        auto cut = cut_of(settings, options, *key);
        if (cut) {
            out.source = std::make_shared<const clusters::Source>(std::move(*cut));
        } else {
            out.error = cut.error().message;
            out.hint = cut.error().hint;
        }
    } catch (const std::bad_alloc&) {
        out.error = "there is not enough memory to make " + settings.mesh + " displaced";
        out.hint = "Set a larger displacementError.";
    } catch (const std::exception& e) {
        out.error = e.what();
    }
    return out;
}

void warn_flat(const Settings& settings, const std::string& error, const std::string& hint) {
    FA_WARN("scene", "{}: used flat, its displacement map '{}' was not applied: {}. {}", settings.mesh, settings.map,
            error, hint);
}

// Puts what was made in its entry.
void adopt(Relief& r, Made&& made, const Settings& settings) {
    r.key = made.key;
    r.made = true;
    r.source = std::move(made.source);
    r.surface = std::move(made.surface);
    r.geometry = std::move(made.geometry);
    if (!r.source) warn_flat(settings, made.error, made.hint);
}

// Over the budgets, the least recently asked for goes: its triangles first, its key only when there are too many
// entries. Called when something was added, never on a plain hit, and never takes `keep` or what was asked in frame
// `since` (when `keep` was asked for) or the one before: what is in use together stays together, over the budget if it
// must, instead of each one expelling the next one asked for and making it again on every call.
void trim(const Relief* keep, std::uint64_t since) {
    Kept& k = kept();
    std::uint64_t total = 0;
    for (const auto& [name, r] : k.reliefs) total += r.triangles();
    const auto oldest = [&](bool withTriangles) {
        auto at = k.reliefs.end();
        for (auto it = k.reliefs.begin(); it != k.reliefs.end(); ++it)
            if (&it->second != keep && it->second.asked + 1 < since && (!withTriangles || it->second.triangles() > 0) &&
                (at == k.reliefs.end() || it->second.used < at->second.used))
                at = it;
        return at;
    };
    while (total > k.budget) {
        const auto at = oldest(true);
        if (at == k.reliefs.end()) break;
        total -= at->second.triangles();
        Relief& r = at->second;
        r.made = false;
        r.source.reset();
        r.surface.reset();
        r.geometry.reset();
    }
    while (k.reliefs.size() > kKeptEntries) {
        const auto at = oldest(false);
        if (at == k.reliefs.end()) break;
        k.reliefs.erase(at);
    }
}

struct Want {
    const MeshRenderer* slot = nullptr;  // only compared: a renderer that asks for another pair drops its older wish
    std::string name;
    Settings settings;
    Options options;
    Stamp mesh, map;
    bool surface = false, geometry = false;  // made in the job as well, so the main thread copies nothing
};

struct Running {
    Want want;
    std::atomic<bool> cancel{false};
    std::atomic<bool> surface{false}, geometry{false};  // the wishes of `want`, and those that come while it runs
    Made made;
    jobs::Handle job;
};

}  // namespace

struct ReliefQueue {
    std::vector<Want> waiting;  // the oldest first
    std::shared_ptr<Running> running;
    std::uint64_t scene = 0, missed = 0;
    std::filesystem::path root;

    void cancel() {
        waiting.clear();
        if (running) running->cancel = true;
    }
    ~ReliefQueue() { cancel(); }
};

namespace {

// Drops what was asked for in another scene or project.
void follow(World& world, ReliefQueue& q) {
    if (q.scene == world.scene_generation() && q.root == fs::project_root()) return;
    q.cancel();
    q.scene = world.scene_generation();
    q.root = fs::project_root();
}

void start_next(ReliefQueue& q) {
    if (q.running || q.waiting.empty()) return;
    auto running = std::make_shared<Running>();
    running->want = std::move(q.waiting.front());
    running->surface = running->want.surface;
    running->geometry = running->want.geometry;
    q.waiting.erase(q.waiting.begin());
    q.running = running;
    running->job = jobs::submit("displacement-relief", [running] {
        // Behind frames: the threads it helps itself with leave most cores to them.
        const jobs::HelperLimit cores(std::size_t(std::max(1, jobs::worker_count() / 3)));
        const Want& w = running->want;
        if (running->cancel) return;
        Options options = w.options;
        options.cancel = &running->cancel;
        running->made = make(w.settings, options);
        try {
            Made& m = running->made;
            if (m.source && running->surface) m.surface = surface_of(*m.source);
            if (m.source && running->geometry) m.geometry = geometry_of(*m.source);
        } catch (const std::bad_alloc&) {
            // Left for the main thread to copy when it asks.
        }
    });
}

void take(World& world, ReliefQueue& q) {
    if (!q.running || !q.running->job.done()) return;
    const std::shared_ptr<Running> running = std::move(q.running);
    const Want& w = running->want;
    if (running->cancel || w.options.maxTriangles != world.displacement_triangles()) return;
    Kept& k = kept();
    Relief& r = k.reliefs[w.name];
    if (r.used != 0 && (!(r.mesh == w.mesh) || !(r.map == w.map) || r.limit != w.options.maxTriangles)) return;
    if (r.used == 0) r = Relief{w.mesh, w.map, w.options.maxTriangles, ++k.clock, {}, false, {}, {}, {}, false};
    Made& made = running->made;
    r.copyHere = made.source && ((running->surface && !made.surface) || (running->geometry && !made.geometry));
    if (r.source) {  // only the copies were missing: what is drawn with the source keeps it
        if (made.surface) r.surface = std::move(made.surface);
        if (made.geometry) r.geometry = std::move(made.geometry);
        if (!made.source) r.copyHere = true;
    } else {
        adopt(r, std::move(made), w.settings);
        const std::uint64_t since = r.since ? r.since : k.frame;
        r.since = 0;
        trim(&r, since);
    }
}

void want(World& world, const MeshRenderer& renderer, const std::string& name, const Settings& settings,
          const Options& options, const Relief& r, Need need) {
    std::shared_ptr<ReliefQueue>& held = world.relief_queue();
    if (!held) held = std::make_shared<ReliefQueue>();
    ReliefQueue& q = *held;
    follow(world, q);
    ++q.missed;
    const bool surface = need == Need::Surface, geometry = need == Need::Geometry;
    // Under way for this pair: the job copies this too, unless it is past that and the copy is made when asked for.
    if (q.running && !q.running->cancel && q.running->want.name == name) {
        if (surface) q.running->surface = true;
        if (geometry) q.running->geometry = true;
        return;
    }
    for (auto it = q.waiting.begin(); it != q.waiting.end(); ++it) {
        if (it->name == name) {
            it->surface = it->surface || surface;
            it->geometry = it->geometry || geometry;
            return;
        }
        if (it->slot == &renderer) {  // the latest wish of a renderer wins
            q.waiting.erase(it);
            break;
        }
    }
    q.waiting.push_back({&renderer, name, settings, options, r.mesh, r.map, surface, geometry});
    start_next(q);
}

// The entry of the pair `renderer` draws, with `need` in it. Null for a flat mesh and, with Later, while it is not there.
Relief* relief_of(World& world, const MeshRenderer& renderer, Wait wait, Need need) {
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
    const std::string name = name_of(*settings);
    if (wait == Wait::Later) reliefs_pending(world);  // what arrived is in the entries before they are looked at
    Relief& r = k.reliefs[name];
    const bool fresh = r.used == 0;
    r.used = ++k.clock;
    r.asked = k.frame;
    if (fresh || !(r.mesh == mesh) || !(r.map == map) || r.limit != options.maxTriangles)
        r = Relief{mesh, map, options.maxTriangles, r.used, {}, false, {}, {}, {}, false, k.frame, 0};
    // Millions of triangles are copied by a job too, when the source came for somebody who needed only that.
    const bool copy = wait == Wait::Later && r.source && !r.copyHere &&
                      ((need == Need::Surface && !r.surface) || (need == Need::Geometry && !r.geometry));
    const bool there = need == Need::Key ? r.key.has_value() || r.made : r.made && !copy;
    if (!there) {
        if (!r.since) r.since = k.frame;
        if (wait == Wait::Later) {
            want(world, renderer, name, *settings, options, r, need);
            return nullptr;
        }
        if (need == Need::Key) {
            const auto key = key_of(*settings, options);
            if (key) {
                r.key = *key;
            } else {
                r.made = true;
                warn_flat(*settings, key.error().message, key.error().hint);
            }
        } else {
            adopt(r, make(*settings, options), *settings);
        }
        r.since = 0;
        trim(&r, k.frame);
    }
    if (need == Need::Key) return r.key ? &r : nullptr;
    return r.source ? &r : nullptr;
}

}  // namespace

std::shared_ptr<const clusters::Source> relief_source(World& world, const MeshRenderer& renderer, Wait wait) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return nullptr;
    const Relief* r = relief_of(world, renderer, wait, Need::Source);
    return r ? r->source : nullptr;
}

std::shared_ptr<const MeshSurface> relief_surface(World& world, const MeshRenderer& renderer, Wait wait) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return nullptr;
    Relief* r = relief_of(world, renderer, wait, Need::Surface);
    if (!r) return nullptr;
    if (!r->surface) r->surface = surface_of(*r->source);
    return r->surface;
}

std::shared_ptr<const MeshGeometry> relief_geometry(World& world, const MeshRenderer& renderer, Wait wait) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return nullptr;
    Relief* r = relief_of(world, renderer, wait, Need::Geometry);
    if (!r) return nullptr;
    if (!r->geometry) r->geometry = geometry_of(*r->source);
    return r->geometry;
}

std::optional<clusters::Key> relief_key(World& world, const MeshRenderer& renderer, Wait wait) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return std::nullopt;
    const Relief* r = relief_of(world, renderer, wait, Need::Key);
    return r ? r->key : std::nullopt;
}

bool reliefs_pending(World& world) {
    const std::shared_ptr<ReliefQueue>& q = world.relief_queue();
    if (!q) return false;
    follow(world, *q);
    take(world, *q);
    start_next(*q);
    return q->running != nullptr || !q->waiting.empty();
}

void next_relief_frame() { ++kept().frame; }

std::uint64_t set_relief_budget(std::uint64_t triangles) {
    return std::exchange(kept().budget, triangles ? triangles : kKeptTriangles);
}

std::uint64_t reliefs_missed(const World& world) {
    const std::shared_ptr<ReliefQueue>& q = world.relief_queue();
    return q ? q->missed : 0;
}

void cancel_reliefs(World& world) {
    if (const std::shared_ptr<ReliefQueue>& q = world.relief_queue()) q->cancel();
}

}  // namespace fa::displacement
