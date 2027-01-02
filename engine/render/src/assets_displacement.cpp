// Displaced meshes (M129.5a; docs/assets/ASSETS_DISPLACEMENT.md): a MeshRenderer with a displacement map is drawn from
// a mesh named "displaced:<hash>". A job makes it (fa/scene/mesh_displacement.h): a coarse version first, then the
// pair's cluster file and the cut of it that is drawn without clusters. Until the first one arrives the flat mesh is
// drawn. Only the upload runs on the main thread.

#include <algorithm>
#include <atomic>
#include <bit>
#include <limits>
#include <exception>
#include <functional>
#include <new>
#include <unordered_set>
#include <utility>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_clusters.h"
#include "fa/scene/world.h"
#include "render_internal.h"
#include "streaming_wants.h"

namespace fa::render {

namespace {

constexpr int kDisplacementJobs = 2;                // pairs made at once
constexpr std::uint64_t kCoarseTriangles = 60'000;  // the first version of a mesh with fewer
constexpr std::uint64_t kRecentFrames = 2;          // a pair no frame asked for since is not worked on
constexpr std::uint64_t kCancelFrames = 30;         // its job is cancelled (a value being dragged in the editor)
constexpr std::uint64_t kUnloadFrames = 600;        // the pair is forgotten and its buffers go
constexpr std::uint64_t kForgetEvery = 32;          // frames between looks for what nobody asks for any more
constexpr std::uint64_t kStillFrames = 9;           // about 150 ms: a value that changed is made once it stays

enum class Step { First, Fine, Done, Failed };

}  // namespace

struct DisplaceJob {
    displacement::Settings settings;
    displacement::Options options;
    std::uint64_t fallback = 0;
    bool exported = false;
    bool fine = false;   // the coarse version is drawn already
    bool accel = false;  // ray tracing is on
    std::atomic<bool> cancel{false};
    // Written by the job, read once its handle is done.
    std::optional<DisplacedCut> cut;
    std::string error, hint;
};

struct Assets::Displaced {
    displacement::Settings settings;
    std::string name, baseName;
    std::unique_ptr<MeshAsset> asset;  // never replaced: what draws it keys on the pointer and geometryVersion
    const MeshAsset* base = nullptr;   // the flat mesh the parts took their materials from
    bool ready = false;                // `asset` has parts
    Step step = Step::First;
    std::shared_ptr<DisplaceJob> job;  // until its cut is on the GPU
    jobs::Handle handle;
    std::unique_ptr<DisplacedUpload> upload;  // that cut on its way there
    std::uint64_t used = 0;
    std::uint64_t born = 0;  // when a component last changed to it
    bool changed = false;    // a component changed to this value from another one: not made while it keeps changing
    // The last ready surface of the component that changed to this one: drawn until this one has something.
    Displaced* standIn = nullptr;
    const MeshRenderer* component = nullptr;  // that component
};

// What a MeshRenderer asked for, so that asking again allocates nothing.
struct Assets::Asked {
    std::string mesh, map, material;
    DisplacementChannel channel;
    float scale, middle, error;
    Vec2 uv;
    Displaced* to = nullptr;  // null: not displaced
    std::uint64_t used = 0;

    bool matches(const MeshRenderer& mr) const {
        // By the bits: a NaN is one value here, so it is asked once.
        const auto same = [](float a, float b) {
            return std::bit_cast<std::uint32_t>(a) == std::bit_cast<std::uint32_t>(b);
        };
        return mesh == mr.mesh && map == mr.displacementMap && material == mr.material &&
               channel == mr.displacementChannel && same(scale, mr.displacementScale) &&
               same(middle, mr.displacementMiddle) && same(error, mr.displacementError) && same(uv.x, mr.uvScale.x) &&
               same(uv.y, mr.uvScale.y);
    }
};

namespace {

DisplacedCut cut_of(const clusters::Source& source) {
    DisplacedCut out;
    std::vector<clusters::SourcePart> parts = source.parts;
    if (parts.empty()) {
        clusters::SourcePart all;
        all.indexCount = std::uint32_t(source.indices.size());
        parts.push_back(all);
    }
    constexpr std::uint32_t kUnused = 0xFFFFFFFFu;
    std::vector<std::uint32_t> local(source.positions.size(), kUnused), touched;
    for (const clusters::SourcePart& part : parts) {
        if (part.indexCount == 0) continue;
        DisplacedPart p;
        p.material = part.material;
        p.indices.reserve(part.indexCount);
        for (std::uint32_t i = part.firstIndex; i < part.firstIndex + part.indexCount; ++i) {
            const std::uint32_t from = source.indices[i];
            if (local[from] == kUnused) {
                local[from] = std::uint32_t(p.vertices.size());
                touched.push_back(from);
                MeshVertex v{};
                v.px = source.positions[from].x;
                v.py = source.positions[from].y;
                v.pz = source.positions[from].z;
                if (!source.normals.empty()) {
                    v.nx = source.normals[from].x;
                    v.ny = source.normals[from].y;
                    v.nz = source.normals[from].z;
                }
                if (!source.uv0.empty()) {
                    v.u = source.uv0[from].x;
                    v.v = source.uv0[from].y;
                }
                if (!source.tangents.empty()) {
                    v.tx = source.tangents[from].x;
                    v.ty = source.tangents[from].y;
                    v.tz = source.tangents[from].z;
                    v.tw = source.tangents[from].w;
                }
                if (!source.colors.empty()) v.color = source.colors[from];
                p.vertices.push_back(v);
                if (!source.uv1.empty()) {
                    p.uv1.push_back(source.uv1[from].x);
                    p.uv1.push_back(source.uv1[from].y);
                }
                if (!source.colors1.empty()) p.color1.push_back(source.colors1[from]);
            }
            p.indices.push_back(local[from]);
        }
        for (const std::uint32_t v : touched) local[v] = kUnused;
        touched.clear();
        p.uvDensity = mesh_uv_density(p.vertices, p.indices);
        out.parts.push_back(std::move(p));
    }
    out.bmin = out.bmax = source.positions.empty() ? Vec3{} : source.positions.front();
    for (const Vec3& v : source.positions) {
        out.bmin = min(out.bmin, v);
        out.bmax = max(out.bmax, v);
    }
    return out;
}

clusters::Reader file_reader(const std::string& file) {
    return [&file](std::uint64_t offset, std::uint64_t n) { return fs::read_range(file, offset, n); };
}

std::shared_ptr<const MeshGeometry> geometry_of(const DisplacedCut& cut) {
    auto out = std::make_shared<MeshGeometry>();
    for (const DisplacedPart& part : cut.parts) {
        const std::uint32_t first = std::uint32_t(out->positions.size());
        for (const MeshVertex& v : part.vertices) out->positions.push_back({v.px, v.py, v.pz});
        for (const std::uint32_t i : part.indices) out->indices.push_back(first + i);
    }
    out->bmin = cut.bmin;
    out->bmax = cut.bmax;
    return out;
}

// The cut of a cluster file (`file` names it) that is drawn without clusters.
Result<DisplacedCut> cut_from(const clusters::Reader& read, std::int64_t size, const std::string& file,
                              std::uint64_t budget) {
    const auto info = clusters::read_cluster_info(read, size < 0 ? 0 : std::uint64_t(size), file);
    if (!info) return info.error();
    const auto source = displacement::decode_cut(read, *info, displacement::error_for_budget(*info, budget), file);
    if (!source) return source.error();
    DisplacedCut out = cut_of(*source);
    out.bmin = info->boundsMin;
    out.bmax = info->boundsMax;
    return out;
}

Result<DisplacedCut> cut_from_file(const std::string& file, std::uint64_t budget) {
    auto out = cut_from(file_reader(file), fs::file_size(file), file, budget);
    if (out) out->file = true;
    return out;
}

bool holds(const std::string& file, const clusters::Key& key) {
    const std::int64_t size = fs::file_size(file);
    if (size < 0) return false;
    const auto info = clusters::read_cluster_info(file_reader(file), std::uint64_t(size), file);
    return info && info->key == key;
}

Result<DisplacedCut> make_cut(const DisplaceJob& job) {
    const std::string name = displacement::name_of(job.settings);
    if (job.exported) {
        const std::string file = displacement::packed_path(name);
        if (!fs::exists(file))
            return make_error("the game's package has no '" + file + "'",
                              std::format("Export the game again. An export packs none for a pair made at run time or "
                                          "for a material with vertex() (in the project, {} reports the pairs).",
                                          displacement::kBakeCommand));
        return cut_from_file(file, job.fallback);
    }
    if (!job.fine) {
        const auto key = displacement::content_key(job.settings, job.options);
        if (!key) return key.error();
        const std::string file = displacement::cache_path(name);
        if (holds(file, *key)) {
            displacement::touch_cache_file(file);
            auto cut = cut_from_file(file, job.fallback);
            if (cut) return cut;  // a damaged file is made again below
        }
        const auto height = displacement::read_height(job.settings, job.options.limits);
        if (!height) return height.error();
        const auto source = displacement::read_source(job.settings.mesh, job.options.limits);
        if (!source) return source.error();
        const std::uint64_t limit =
            std::min(job.options.maxTriangles, std::max<std::uint64_t>(source->indices.size() / 3, kCoarseTriangles));
        const auto moved = displacement::displace(*source, *height, job.settings, limit, nullptr, job.options.cancel);
        if (!moved) return moved.error();
        return cut_of(*moved);
    }
    const auto baked = displacement::bake_to_cache(job.settings, job.options);
    if (!baked) return baked.error();
    if (!baked->bytes) return cut_from_file(baked->file, job.fallback);
    // The cache could not be written: from memory, and without clusters, whose pages are read from the file.
    return cut_from(displacement::memory_reader(*baked->bytes), std::int64_t(baked->bytes->size()), baked->file,
                    job.fallback);
}

void run_displacement(DisplaceJob& job) {
    // Behind frames: the threads it helps itself with leave most cores to them.
    const jobs::HelperLimit cores(std::size_t(std::max(1, jobs::worker_count() / 3)));
    try {
        auto cut = make_cut(job);
        if (cut) {
            cut->rays = geometry_of(*cut);
            for (DisplacedPart& part : cut->parts) prepare_displaced_part(part, job.accel);
            job.cut = std::move(*cut);
        } else {
            job.error = cut.error().message;
            job.hint = cut.error().hint;
        }
    } catch (const std::bad_alloc&) {
        job.error = "there is not enough memory to make " + job.settings.mesh + " displaced";
        job.hint = "Set a larger displacementError, or lower render.displacementTriangles in factoria.json.";
    } catch (const std::exception& e) {
        job.error = std::string("making the displaced mesh failed: ") + e.what();
    }
}

}  // namespace

const std::string& Assets::mesh_name(const MeshRenderer& mr) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return mr.mesh;
    if (mr.displacementMap.empty()) return mr.mesh;
    std::size_t h = std::hash<std::string>{}(mr.mesh) ^ (std::hash<std::string>{}(mr.displacementMap) << 1);
    h ^= std::hash<std::string>{}(mr.material) << 2;
    h ^= std::hash<float>{}(mr.displacementScale) << 3;
    h ^= std::hash<float>{}(mr.displacementError + mr.displacementMiddle) << 4;
    const auto [first, last] = displacedByFields_.equal_range(h);
    for (auto it = first; it != last; ++it) {
        if (!it->second->matches(mr)) continue;
        it->second->used = displacementTick_;
        Displaced* const d = it->second->to;
        if (!d) return mr.mesh;
        follow(mr, *d);
        return d->name;
    }
    auto asked = std::make_shared<Asked>(Asked{mr.mesh, mr.displacementMap, mr.material, mr.displacementChannel,
                                               mr.displacementScale, mr.displacementMiddle, mr.displacementError,
                                               mr.uvScale, nullptr, displacementTick_});
    if (!displacement::finite_fields(mr)) badReliefs_.push_back(&mr);
    bool moves = false;
    if (!mr.material.empty()) {
        const auto [at, fresh] = vertexMaterials_.try_emplace(mr.material, false);
        if (fresh) at->second = displacement::material_moves_vertices(fs::normalize(mr.material));
        moves = at->second;
        if (moves && fresh)
            FA_WARN("render",
                    "{}: displacementMap does nothing on a material with vertex(), which moves its vertices itself. "
                    "Move the relief into the vertex() of the material, or draw the mesh with another material.",
                    mr.material);
    }
    if (const auto settings = displacement::settings_of(mr); settings && !moves) {
        const std::string name = displacement::name_of(*settings);
        std::shared_ptr<Displaced>& slot = displaced_[name];
        if (!slot) {
            slot = std::make_shared<Displaced>();
            slot->settings = *settings;
            slot->name = name;
            slot->baseName = mr.mesh.empty() ? std::string("cube") : mr.mesh;
            slot->asset = std::make_unique<MeshAsset>();
            slot->asset->key = name;
        }
        asked->to = slot.get();
    }
    Displaced* const to = asked->to;
    displacedByFields_.emplace(h, std::move(asked));
    if (!to) return mr.mesh;
    follow(mr, *to);
    return to->name;
}

// The component is drawn by `d` this frame. When it was drawn by another value until now, that one's surface stands in.
void Assets::follow(const MeshRenderer& mr, Displaced& d) {
    d.used = displacementTick_;
    Shown& shown = shownBy_[&mr];
    Displaced* const before = shown.to;
    shown = {&d, displacementTick_};
    if (!before || before == &d || d.ready) return;
    // Another mesh or another map: a component that took the place of another in memory, or a new relief altogether.
    if (before->baseName != d.baseName || before->settings.map != d.settings.map) return;
    d.standIn = before->ready ? before : before->standIn;
    d.component = &mr;
    d.changed = true;
    d.born = displacementTick_;
}

MeshAsset* Assets::displaced_mesh(const std::string& name) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return mesh("cube");
    const auto it = displaced_.find(name);
    if (it == displaced_.end()) return mesh("cube");  // no MeshRenderer asked for this name
    Displaced& d = *it->second;
    d.used = displacementTick_;
    MeshAsset* const base = mesh(d.baseName);
    if (d.ready && d.base == base) return d.asset.get();
    if (Displaced* const last = d.standIn; last && last->ready && last->base == base) {
        last->used = displacementTick_;
        return last->asset.get();
    }
    return base;
}

bool Assets::displaced_pending(const Displaced& d) const {
    return d.used + kRecentFrames >= displacementTick_ && (d.step == Step::First || d.step == Step::Fine);
}

void Assets::poll_displacement(Displaced& d, std::size_t& budget) {
    if (!d.job || !d.handle.done()) return;
    DisplaceJob& done = *d.job;
    if (done.cancel.load() || !done.cut) {
        if (d.upload) {
            destroy_mesh(d.upload->mesh);
            d.upload.reset();
        }
        if (!done.fine) displacementFirstDone_ = displacementTick_;
        if (!done.cancel.load()) {  // cancelled: what it was made for changed, and the step it set stands
            d.step = Step::Failed;
            FA_WARN("render", "{}: drawn flat, its displacement map '{}' was not applied: {}. {}", d.baseName,
                    d.settings.map, done.error, done.hint);
        }
        d.job.reset();
        d.handle = {};
        return;
    }
    if (!d.upload) {
        MeshAsset* const flat = mesh(d.baseName);
        d.upload = std::make_unique<DisplacedUpload>();
        d.upload->base = flat;
    }
    if (!upload_displaced(*d.upload, *done.cut, budget)) return;  // the rest in the frames that follow
    const std::shared_ptr<DisplaceJob> job = std::move(d.job);
    d.handle = {};
    if (!job->fine) displacementFirstDone_ = displacementTick_;
    const MeshAsset* const base = d.upload->base;
    commit_displaced(*d.asset, *d.upload, *job->cut);
    d.upload.reset();
    d.asset->rayGeometry = job->cut->rays;
    d.asset->flat = base;
    d.base = base;
    d.ready = true;
    d.step = job->fine || job->cut->file ? Step::Done : Step::Fine;
    d.standIn = nullptr;
    if (!d.component) return;
    // The value moved on while this one was made: show this one until the latest has its own.
    const auto shown = shownBy_.find(d.component);
    if (shown != shownBy_.end() && shown->second.to != &d && !shown->second.to->ready) shown->second.to->standIn = &d;
}

void Assets::schedule_displacements(bool now) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return;
    int running = 0;
    for (const auto& [name, d] : displaced_) running += d->job ? 1 : 0;
    // The first versions before any fine one, so that every mesh of a scene shows its relief soon.
    for (const Step step : {Step::First, Step::Fine}) {
        for (const auto& [name, d] : displaced_) {
            if (running >= kDisplacementJobs) return;
            if (d->job || d->step != step || !displaced_pending(*d)) continue;
            // A value that keeps changing is not made each time: once it stays, or once the version being made ends.
            if (!now && step == Step::First && d->changed && displacementTick_ < d->born + kStillFrames &&
                displacementFirstDone_ <= d->born)
                continue;
            if (mesh(d->baseName)->placeholder) {
                d->step = Step::Failed;
                continue;
            }
            auto job = std::make_shared<DisplaceJob>();
            job->settings = d->settings;
            job->options.limits = import_limits();
            job->options.maxTriangles = displacementTriangles_;
            job->options.cancel = &job->cancel;
            job->options.cacheBytes = displacement::kCacheBytes;
            job->fine = step == Step::Fine;
            job->accel = accelInput_;
            if (job->fine)  // the files this run draws from are not the ones to delete
                for (const auto& [other, ignored] : displaced_) job->options.keep.push_back(other);
            job->fallback = displacementFallback_;
            job->exported = displacementExported_;
            d->job = job;
            ++displacementBakes_;
            d->handle = jobs::submit("displacement", [job] { run_displacement(*job); });
            ++running;
        }
    }
}

void Assets::update_displacements(World& world) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return;
    displacementExported_ = world.exported_game();
    ++displacementTick_;
    if (!badReliefs_.empty()) {
        world.each<MeshRenderer>([&](Entity e, MeshRenderer& mr) {
            if (std::find(badReliefs_.begin(), badReliefs_.end(), &mr) == badReliefs_.end()) return;
            FA_WARN("render",
                    "entity '{}': MeshRenderer is drawn flat: displacementScale, displacementMiddle, displacementError "
                    "or uvScale is not a finite number. Set finite numbers.",
                    world.id_of(e));
        });
        badReliefs_.clear();
    }
    if (displaced_.empty() && displacedByFields_.empty() && shownBy_.empty()) return;
    std::size_t budget = std::max<std::size_t>(displacementBudget_, 1);
    for (const auto& [name, d] : displaced_) {
        poll_displacement(*d, budget);
        if (d->job && d->used + kCancelFrames < displacementTick_) d->job->cancel.store(true);
    }
    if (displacementTick_ % kForgetEvery == 0) forget_displacements();
    schedule_displacements(false);
}

// What nothing asked for in a while goes: a value a slider passed through costs nothing afterwards.
void Assets::forget_displacements() {
    const auto old = [&](std::uint64_t used) { return used + kUnloadFrames < displacementTick_; };
    std::unordered_set<const Displaced*> gone;
    for (const auto& [name, d] : displaced_)
        if (!d->job && old(d->used)) gone.insert(d.get());
    std::erase_if(displacedByFields_,
                  [&](const auto& kv) { return old(kv.second->used) || gone.contains(kv.second->to); });
    std::erase_if(shownBy_, [&](const auto& kv) { return old(kv.second.used) || gone.contains(kv.second.to); });
    if (gone.empty()) return;
    for (const auto& [name, d] : displaced_)
        if (gone.contains(d->standIn)) d->standIn = nullptr;
    for (auto it = displaced_.begin(); it != displaced_.end();) {
        if (!gone.contains(it->second.get())) {
            ++it;
            continue;
        }
        destroy_mesh(*it->second->asset);
        it = displaced_.erase(it);
    }
}

bool Assets::displacements_loading() const {
    for (const auto& [name, d] : displaced_)
        if (displaced_pending(*d)) return true;
    return false;
}

void Assets::wait_displacements() {
    if (!feature_on(player_features(), Feature::Mesh3D)) return;
    // A pair takes two steps, and a cancelled job one more: the bound only guards against a fault here.
    for (std::size_t round = 0; round < displaced_.size() * 4 + 4 && displacements_loading(); ++round) {
        schedule_displacements(true);
        for (const auto& [name, d] : displaced_) {
            if (!d->job) continue;
            (void)jobs::wait(d->handle);  // run_displacement throws nothing
            std::size_t all = std::numeric_limits<std::size_t>::max();
            poll_displacement(*d, all);
        }
    }
}

void Assets::drop_displaced_of(const MeshAsset& base) {
    for (const auto& [name, d] : displaced_) {
        if (d->upload && d->upload->base == &base) {
            d->job->cancel.store(true);
            destroy_mesh(d->upload->mesh);
            d->upload.reset();
        }
        if (d->base != &base) continue;
        // The parts use the flat mesh's textures, which are about to go.
        d->base = nullptr;
        if (d->job) d->job->cancel.store(true);
        destroy_mesh(*d->asset);
        ++d->asset->geometryVersion;
        d->asset->displacedFile = false;
        d->ready = false;
        d->step = Step::First;
    }
}

void Assets::stale_displacements(const std::string& path) {
    if (displacedByFields_.empty()) return;
    const std::string lower = to_lower(path);
    if (lower.ends_with(".material.json") || lower.ends_with(".glsl")) {
        vertexMaterials_.clear();
        displacedByFields_.clear();  // asked again, with the material as it is now
    }
    for (const auto& [name, d] : displaced_) {
        if (d->settings.map != path && d->settings.mesh != path) continue;
        if (d->job) d->job->cancel.store(true);
        d->step = Step::First;
        if (!d->asset->displacedFile) continue;
        d->asset->displacedFile = false;  // the file is of the old picture until the job has made it again
        ++d->asset->geometryVersion;
    }
}

void Assets::clear_displacements() {
    for (const auto& [name, d] : displaced_)
        if (d->job) d->job->cancel.store(true);
    for (const auto& [name, d] : displaced_) {
        if (d->job) (void)jobs::wait(d->handle);
        d->job.reset();
        if (d->upload) destroy_mesh(d->upload->mesh);
        d->upload.reset();
        d->base = nullptr;
        destroy_mesh(*d->asset);
    }
    displacedByFields_.clear();
    shownBy_.clear();
    badReliefs_.clear();
    vertexMaterials_.clear();
    displaced_.clear();
}

}  // namespace fa::render
