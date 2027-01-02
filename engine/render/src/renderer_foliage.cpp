#include "renderer_foliage.h"

#include <algorithm>
#include <array>
#include <cctype>
#include <cmath>
#include <cstring>
#include <format>
#include <functional>
#include <numeric>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/ktx2_file.h"
#include "fa/core/log.h"
#include "fa/scene/components.h"
#include "fa/scene/components_world.h"
#include "fa/scene/foliage.h"
#include "fa/scene/wind.h"
#include "fa/scene/world.h"
#include "occlusion.h"
#include "render_scene.h"
#include "renderer_gpu_scene.h"

namespace fa::render {

namespace {

constexpr std::size_t kMaxMeshes = 16;  // Foliage.meshes, kMaxScatterMeshes
constexpr std::size_t kMaxPushers =
    8;  // the actors that push the plants of a Foliage at once (the nearest to the camera)
constexpr std::uint64_t kStatEvery = 30;  // frames between two looks at the instances file's size and time

// True when the whole box (local space, carried by `m` = viewProj * model) is inside the clip volume: its instances need no test of their own.
bool box_fully_inside(const Mat4& m, bool z01, Vec3 lo, Vec3 hi) {
    for (int c = 0; c < 8; ++c) {
        const Vec4 p = m * Vec4{(c & 1) ? hi.x : lo.x, (c & 2) ? hi.y : lo.y, (c & 4) ? hi.z : lo.z, 1.0f};
        if (!(p.w > 0.0f) || p.x < -p.w || p.x > p.w || p.y < -p.w || p.y > p.w || p.z < (z01 ? 0.0f : -p.w) ||
            p.z > p.w)
            return false;
    }
    return true;
}

// The distance from `p` to the box lo..hi (0 inside it).
float distance_to_box(Vec3 p, Vec3 lo, Vec3 hi) {
    const Vec3 c{std::clamp(p.x, lo.x, hi.x), std::clamp(p.y, lo.y, hi.y), std::clamp(p.z, lo.z, hi.z)};
    return length(c - p);
}

}  // namespace

struct FoliageRenderer::Load {
    std::shared_ptr<const FoliageChunks> data;
    std::string error, hint;
};

namespace {

// Whether the last `n` characters of `s` are `lower` (a lower-case literal), whatever their case.
bool ends_with_nocase(const std::string& s, const char* lower, std::size_t n) {
    if (s.size() < n) return false;
    for (std::size_t i = 0; i < n; ++i)
        if (std::tolower(static_cast<unsigned char>(s[s.size() - n + i])) != lower[i]) return false;
    return true;
}

// What stops a Foliage from drawing anything, from its own fields ("" = nothing): the scene loader reports the same at load
// (foliage_problems), but a script or the inspector can change the fields while the game runs.
std::string foliage_field_problem(const Foliage& f) {
    if (!f.meshes.is_array() || f.meshes.empty())
        return "Foliage.meshes must be an array of 1 to 16 mesh names, it is empty or not an array";
    if (f.meshes.size() > kMaxMeshes)
        return std::format("Foliage.meshes holds {} meshes, at most {} are drawn", f.meshes.size(), kMaxMeshes);
    for (std::size_t i = 0; i < f.meshes.size(); ++i)
        if (!f.meshes[i].is_string() || f.meshes[i].get<std::string>().empty())
            return std::format("Foliage.meshes[{}] is not a mesh name (a non-empty string)", i);
    if (!std::isfinite(f.fadeStart) || !std::isfinite(f.fadeEnd) || !(f.fadeEnd > f.fadeStart))
        return std::format("Foliage.fadeEnd ({}) must be a number above fadeStart ({})", f.fadeEnd, f.fadeStart);
    return {};
}

}  // namespace

std::string foliage_lod_name(const std::string& mesh) {
    for (const char* ext : {".glb", ".gltf"}) {
        const std::size_t n = std::strlen(ext);
        if (mesh.size() <= n || !ends_with_nocase(mesh, ext, n)) continue;
        const std::string stem = mesh.substr(0, mesh.size() - n);
        if (ends_with_nocase(stem, ".lod1", 5)) return {};  // already a level
        return stem + ".lod1" + ext;                        // the name the bake writes: the extension in lower case
    }
    return {};
}

void FoliageRenderer::destroy() {
    entries_.clear();
    buckets_.clear();
    pruned_ = ~std::uint64_t(0);
}

bool FoliageRenderer::loading() const {
    for (const auto& [bits, en] : entries_)
        if (en->load && !en->handle.done()) return true;
    return false;
}

void FoliageRenderer::wait_loaded() {
    for (auto& [bits, en] : entries_)
        if (en->load && en->handle.valid()) (void)jobs::wait(en->handle);
}

std::size_t FoliageRenderer::bytes() const {
    std::size_t total = 0;
    for (const auto& [bits, en] : entries_)
        if (en->data)
            total += en->data->items.size() * sizeof(FoliagePacked) + en->data->chunks.size() * sizeof(FoliageChunk) +
                     en->kept.size() * sizeof(std::uint32_t);
    return total;
}

void FoliageRenderer::start_load(Entry& en, const std::string& file, std::size_t meshes) {
    auto load = std::make_shared<Load>();
    en.load = load;
    en.loadFile = file;
    en.loadMeshes = meshes;
    // The file's state first, then the read: a rewrite in between is found by the next look and read again.
    en.fileTime = fs::modified_time(file);
    en.fileSize = fs::file_size(file);
    ++loads_;
    en.handle = jobs::submit("render.foliage_load", [load, file, meshes] {
        // The file's bytes are freed when read_foliage returns, and the decoded instances when the chunks are built: the peak of a 2 million
        // instance file is the decoded list, the sort's keys and the chunked copy together (about 170 MB), never the file as well.
        [&] {
            auto r = read_foliage(file, meshes);
            if (!r) {
                load->error = r.error().message;
                load->hint = r.error().hint;
                return;
            }
            load->data = std::make_shared<const FoliageChunks>(build_foliage_chunks(*r));
        }();
    });
}

void FoliageRenderer::adopt(Entry& en, const std::string& entityId) {
    std::shared_ptr<Load> load = std::move(en.load);
    en.load.reset();
    en.handle = {};
    en.file = en.loadFile;
    en.meshCount = en.loadMeshes;
    en.kept.clear();
    en.keptDensity = -1.0f;
    if (load->data) {
        en.data = std::move(load->data);
        en.dataGen = ++dataSerial_;
        en.failed = false;
        en.warned.clear();
        return;
    }
    en.data.reset();
    en.failed = true;
    const std::string what = load->error.empty()
                                 ? std::format("foliage file '{}' was not read (the job was cancelled)", en.file)
                                 : load->error;
    const std::string said = load->hint.empty() ? what : what + " Hint: " + load->hint;
    if (said != en.warned) {
        en.warned = said;
        FA_WARN("render", "Foliage.instances on '{}': {} Nothing is drawn for it until the file is fixed.", entityId,
                said);
    }
}

// Reads Foliage.windMask into the entry: when the path changes at once, when the file's size or time changes at the next look (every
// kStatEvery frames, like the instances file). A picture is at most kFoliageWindMaskMaxSide pixels a side (1 MB), so reading it here costs
// next to nothing; a missing or bad one is said once and leaves the full wind.
void FoliageRenderer::update_mask(Entry& en, const std::string& entityId, const std::string& path,
                                  std::uint64_t serial) {
    if (path.empty()) {
        if (!en.maskFile.empty() || !en.maskPixels.empty()) {
            en.maskFile.clear();
            en.maskPixels.clear();
            en.maskW = en.maskH = 0;
            en.maskWarned.clear();
            en.maskGen = ++dataSerial_;
        }
        return;
    }
    bool read = en.maskFile != path;
    if (!read && serial < en.maskChecked + kStatEvery) return;
    const std::string file = picture_file(path);
    if (!read) {
        en.maskChecked = serial;
        read = fs::modified_time(file) != en.maskTime || fs::file_size(file) != en.maskSize;
    }
    if (!read) return;
    en.maskFile = path;
    en.maskChecked = serial;
    en.maskTime = fs::modified_time(file);
    en.maskSize = fs::file_size(file);
    en.maskPixels.clear();
    en.maskW = en.maskH = 0;
    en.maskGen = ++dataSerial_;
    std::string error;
    auto bytes = fs::read_bytes(file);
    if (!bytes.ok()) {
        error = bytes.error().message;
    } else if (auto size = image_size(bytes->data(), bytes->size()); !size.ok()) {
        error = size.error().message;
    } else if (size->width > kFoliageWindMaskMaxSide || size->height > kFoliageWindMaskMaxSide) {
        error = std::format("it is {} x {} pixels, more than the {} x {} of a wind mask", size->width, size->height,
                            kFoliageWindMaskMaxSide, kFoliageWindMaskMaxSide);
    } else if (auto img = decode_image(bytes->data(), bytes->size(), {}, path); !img.ok()) {
        error = img.error().message;
    } else {
        en.maskW = img->width;
        en.maskH = img->height;
        en.maskPixels.resize(std::size_t(img->width) * std::size_t(img->height));
        for (std::size_t i = 0; i < en.maskPixels.size(); ++i)
            en.maskPixels[i] = img->rgba[i * 4];  // the red channel of a grey picture
        en.maskWarned.clear();
        return;
    }
    en.maskTime = -1;  // not read: look again at the next check (a file another program still has open)
    if (error != en.maskWarned) {
        en.maskWarned = error;
        FA_WARN("render", "Foliage.windMask on '{}': {} The plants get the full wind until the file is fixed.",
                entityId, error);
    }
}

FoliageRenderer::Counts FoliageRenderer::gather(const View& view, std::vector<MeshItem>& out,
                                                std::vector<char>& blended) {
    Counts counts;
    if (!view.world || !view.assets) return counts;
    World& world = *view.world;
    if (pruned_ != view.serial) {  // once a frame: what no camera asked for in the last few frames is forgotten
        pruned_ =
            view.serial;  // (a capture of another world between two frames of this one does not make it start over)
        for (auto it = entries_.begin(); it != entries_.end();) {
            if (view.serial > it->second->seen + 3)
                it = entries_.erase(it);
            else
                ++it;
        }
    }
    if (!world.any<Foliage>()) return counts;
    Assets& assets = *view.assets;
    const std::uint64_t generation = assets.reload_generation();
    const std::size_t maxItems = view.maxItems;

    // What one chunk that can show something is, and what one Foliage entity needs to turn its chunks into items.
    struct Cand {
        float dist = 0;
        std::uint32_t chunk = 0;
        bool shadowOnly = false, inside = false;
    };
    // The meshes, by (mesh, level: 0 = the mesh, 1 = its next LOD, 2 = its impostor card): a MeshItem to copy for every instance.
    struct Group {
        MeshItem item;
        bool ready = false;
        char blended = 0;  // 0 = not known yet, 1 = drawn with the blended meshes, 2 = with the opaque ones
    };
    struct Job {
        Entry* en = nullptr;
        Entity entity;
        Mat4 model;
        const FoliageChunks* data = nullptr;
        std::size_t meshCount = 0, bucketBase = 0;
        std::vector<Group> grp;
        std::vector<ImpostorUse> imp;  // per mesh: the atlas of its card, when impState says 1
        std::vector<char>
            impState;  // per mesh: 0 = not asked yet, 1 = the card can be drawn, 2 = it cannot (no file, or a warning was given)
        std::vector<Cand> cands;
        float wind = 0, freq = 0, fadeStart = 0, fadeEnd = 0, lodDistance = 0;
        float impostorDistance = 0;  // Foliage.impostorDistance times the preset's foliageDistance; 0 = no cards
        float sceneWind = 0;         // Foliage.sceneWind while the scene's wind blows, else 0
        float sceneReach = 0;        // the farthest the scene's wind moves the top of an instance, metres
        float stiffness = 0;  // Foliage.windStiffness: the share of the shear a mesh without the wind channel resists
        float gpuReach =
            0;  // the farthest the GPU wind moves a vertex of a mesh with the wind channel, metres (0 = none has it)
        WindField windField;
        const std::uint8_t* calm = nullptr;  // the wind mask's byte of every instance of `data` (null = the full wind)
        float pushRadius = 0, pushStrength = 0;  // Foliage.pushRadius / pushStrength while an actor can push (else 0)
        std::vector<Vec3> actors;                // the world places of those actors
        std::uint32_t below = 0;
        bool castShadows = false;
    };
    std::vector<Job> fields;
    // The actors of each push tag ("" = the CharacterController3D ones), found once per call: the 8 nearest to the camera push (kMaxPushers).
    std::map<std::string, std::vector<Vec3>> pushers;
    int pushGroups = 0;  // of GpuPlantView::push taken
    static_assert(kPushActors == kMaxPushers);
    // Moves the matrix of an instance standing at `at` with the relief of the terrain under it (docs/BIG_WORLDS_RELIEF.md).
    // Returns the lift and, in `end`, the distance from the camera where that terrain's relief has ended (0: none under it).
    const auto stand = [&](Mat4& m, Vec3 at, bool faded, float* end = nullptr) {
        if (!view.reliefGrounds) return Vec3{};
        for (const TerrainReliefGround& ground : *view.reliefGrounds) {
            const Vec3 lift = terrain_relief_lift(ground, at, faded);
            if (lift.x == 0.0f && lift.y == 0.0f && lift.z == 0.0f) continue;
            m.at(3, 0) += lift.x;
            m.at(3, 1) += lift.y;
            m.at(3, 2) += lift.z;
            // (the ground measures the distance in its own space: a terrain is scaled the same along x and z)
            if (end)
                *end = ground.view.distance * length(Vec3{ground.model.m[0], ground.model.m[1], ground.model.m[2]});
            return lift;
        }
        return Vec3{};
    };
    // A field as records of the GPU scene (M129.4c1b, docs/design/ARCHITECTURE_RENDERING_GPU_DRIVEN.md): true when the scene draws it for this
    // camera, so that no item is made. Its instances are walked only when something the records are made from changed.
    const auto records_field = [&](const Job& job, const Entry& en, const Foliage& f, Entity e, bool windOn,
                                   float distScale) {
        GpuPlantView& pv = *view.plants;
        const FoliageChunks& data = *job.data;
        if (data.items.size() > kMaxPlants) return false;
        if (job.impostorDistance > 0.0f)
            for (const std::string& card : en.impostorNames)
                if (!card.empty()) return false;      // impostor cards are items
        std::uint64_t key = 14695981039346656037ull;  // FNV-1a
        const auto mix = [&](const void* bytes, std::size_t n) {
            for (std::size_t i = 0; i < n; ++i)
                key = (key ^ static_cast<const std::uint8_t*>(bytes)[i]) * 1099511628211ull;
        };
        const auto mix_value = [&]<class T>(const T& value) { mix(&value, sizeof(T)); };
        thread_local std::vector<GpuPlantMesh> meshes;          // both kept: a still field allocates nothing
        thread_local std::vector<std::pair<Vec3, Vec3>> boxes;  // of the chunks' origins, in the world
        meshes.resize(job.meshCount);
        for (std::size_t i = 0; i < job.meshCount; ++i) {
            GpuPlantMesh& m = meshes[i];
            m.lod = nullptr;
            m.name = en.names[i];
            m.lodName = en.lodNames[i];
            m.mesh = assets.mesh(m.name);
            if (!m.lodName.empty()) m.lod = assets.mesh(m.lodName);
            m.mr = &en.mrs[i * 2];
            for (const MeshAsset* mesh : {m.mesh, m.lod}) {
                if (mesh && !mesh->hasWind && (job.wind > 0.0f || job.sceneWind > 0.0f))
                    return false;  // its wind is a shear of each matrix, made here
                mix_value(mesh);
                mix_value(mesh ? mesh->geometryVersion : 0);
            }
            mix(m.name.data(), m.name.size() + 1);
            mix(m.lodName.data(), m.lodName.size() + 1);
        }
        std::uint32_t push = 0;
        if (job.pushRadius > 0.0f) {
            std::array<float, kPushActors * 4> group{};
            for (std::size_t k = 0; k < std::min<std::size_t>(job.actors.size(), kPushActors); ++k) {
                group[k * 4] = job.actors[k].x;
                group[k * 4 + 1] = job.actors[k].z;
                group[k * 4 + 2] = job.pushRadius;
                group[k * 4 + 3] = job.pushStrength;
            }
            int g = 0;
            while (g < pushGroups && std::memcmp(pv.push + g * kPushActors, group.data(), sizeof(group)) != 0) ++g;
            if (g == int(kPushGroups)) return false;
            if (g == pushGroups) {
                std::memcpy(pv.push + g * kPushActors, group.data(), sizeof(group));
                ++pushGroups;
            }
            push = std::uint32_t(g + 1);
        }
        mix_value(en.dataGen);
        mix_value(windOn ? en.maskGen : std::uint64_t(0));
        mix_value(windOn);
        mix_value(assets.reload_generation());
        mix(job.model.m, sizeof(job.model.m));
        if (view.reliefGrounds)
            for (const TerrainReliefGround& ground : *view.reliefGrounds) mix_value(ground.key);
        for (const float value :
             {f.windStrength, f.windFrequency, f.sceneWind, f.branchWind, f.leafWind, f.windStiffness})
            mix_value(value);
        mix_value(f.castShadows);
        mix_value(f.cutoutShadow);

        boxes.clear();
        for (const FoliageChunk& ch : data.chunks) {
            Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};
            for (int corner = 0; corner < 8; ++corner) {
                const Vec3 at = job.model.transform_point(
                    {corner & 1 ? ch.hi.x : ch.lo.x, corner & 2 ? ch.hi.y : ch.lo.y, corner & 4 ? ch.hi.z : ch.lo.z});
                lo = min(lo, at);
                hi = max(hi, at);
            }
            boxes.push_back({lo, hi});
        }
        const auto make = [&](GpuPlantField& from) {
            from.meshes = meshes;
            from.casts = f.castShadows;
            from.chunks = boxes;
            from.plants.reserve(data.items.size());
            for (std::size_t k = 0; k < data.items.size(); ++k) {
                const FoliagePacked& p = data.items[k];
                if (p.mesh >= job.meshCount) continue;
                GpuPlant& plant = from.plants.emplace_back();
                plant.model = job.model * foliage_local_matrix(p);
                // The records do not follow the camera: the instance stands on the whole relief, and the kernel fades it.
                plant.lift = stand(plant.model, job.model.transform_point(p.position), false, &plant.liftEnd);
                plant.mesh = p.mesh;
                plant.rank = p.rank;
                if (job.calm) plant.calm = float(job.calm[k]) * (1.0f / 255.0f);
            }
            float local = 0.0f, largest = 0.0f, stretch = 0.0f;
            for (const GpuPlantMesh& m : meshes)
                for (const MeshAsset* mesh : {m.mesh, m.lod})
                    if (mesh) local = std::max({local, length(mesh->bmin), length(mesh->bmax)});
            for (const FoliageChunk& ch : data.chunks) largest = std::max(largest, ch.maxScale);
            for (int col = 0; col < 3; ++col)
                stretch =
                    std::max(stretch, length(Vec3{job.model.at(col, 0), job.model.at(col, 1), job.model.at(col, 2)}));
            from.radius = local * largest * stretch;
        };
        const GpuPlantParams params{std::isfinite(f.density) ? std::clamp(f.density, 0.0f, 1.0f) : 0.0f, f.lodDistance,
                                    f.fadeStart, f.fadeEnd, push};
        const int id = view.records->plant_field(e, key, params, view.serial, std::cref(make));
        if (id < 0) return false;
        pv.mask[id / 32] |= 1u << (id % 32);
        pv.distanceScale = distScale;
        pv.density = std::clamp(view.density, 0.0f, 1.0f);
        // The fade steps the chunks can be in, by their nearest and farthest points (a margin for the GPU's rounding).
        std::uint32_t steps = 0;
        for (std::size_t ci = 0; ci < data.chunks.size(); ++ci) {
            counts.records += int(en.kept[ci]);
            const float nearest = distance_to_box(view.camera, boxes[ci].first, boxes[ci].second) - 0.05f;
            const Vec3 a = view.camera - boxes[ci].first, b = view.camera - boxes[ci].second;
            const float farthest =
                length(Vec3{std::max(std::fabs(a.x), std::fabs(b.x)), std::max(std::fabs(a.y), std::fabs(b.y)),
                            std::max(std::fabs(a.z), std::fabs(b.z))}) +
                0.05f;
            const int from = foliage_fade_step(nearest, job.fadeStart, job.fadeEnd);
            if (from < 0) continue;
            const int to =
                farthest < job.fadeEnd ? foliage_fade_step(farthest, job.fadeStart, job.fadeEnd) : kFoliageFadeSteps;
            for (int step = std::max(from, 1); step <= to; ++step) steps |= 1u << (step - 1);
        }
        pv.steps[std::size_t(id)] = std::uint8_t(steps);
        return true;
    };
    const auto actors_of = [&](const std::string& tag) -> const std::vector<Vec3>& {
        auto [it, fresh] = pushers.try_emplace(tag);
        if (!fresh) return it->second;
        std::vector<Vec3> found;
        const auto take = [&](Entity a) {
            if (entity_active_in_scope(world, view.scopeRoot, a)) found.push_back(world.world_position(a));
        };
        if (tag.empty())
            world.each<CharacterController3D>([&](Entity a, CharacterController3D&) { take(a); });
        else
            for (Entity a : world.find_by_tag(tag)) take(a);
        std::stable_sort(found.begin(), found.end(), [&](const Vec3& l, const Vec3& r) {
            return length(l - view.camera) < length(r - view.camera);
        });
        if (found.size() > kMaxPushers) found.resize(kMaxPushers);
        it->second = std::move(found);
        return it->second;
    };

    world.each<Foliage>([&](Entity e, Foliage& f) {
        if (!entity_active_in_scope(world, view.scopeRoot, e)) return;
        if (view.drawn && !view.drawn(e)) return;
        if (f.instances.empty()) return;  // none to draw: not a problem
        std::unique_ptr<Entry>& slot = entries_[{view.world, e.bits()}];
        if (!slot) slot = std::make_unique<Entry>();
        Entry& en = *slot;
        en.seen = view.serial;
        const std::string id = world.id_of(e);
        // What foliage_problems reports as an error draws nothing; said once here, for the fields a script changed after the load.
        std::string problem = foliage_field_problem(f);
        const Mat4 model = world.drawn_matrix(e);
        float sc = 0.0f;
        if (problem.empty()) {
            for (float v : model.m)
                if (!std::isfinite(v)) problem = "its transform holds a NaN or an infinite number";
            sc = std::min({length(Vec3{model.at(0, 0), model.at(0, 1), model.at(0, 2)}),
                           length(Vec3{model.at(1, 0), model.at(1, 1), model.at(1, 2)}),
                           length(Vec3{model.at(2, 0), model.at(2, 1), model.at(2, 2)})});
            if (problem.empty() && !(sc > 1e-6f))
                problem = "its transform scale is 0, so every instance collapses to a point";
        }
        if (!problem.empty()) {
            if (problem != en.problemSaid) {
                en.problemSaid = problem;
                FA_WARN(
                    "render",
                    "Foliage on '{}' draws nothing: {}. Hint: fix that field (or the transform) and it draws again.",
                    id, problem);
            }
            return;
        }
        en.problemSaid.clear();
        std::vector<std::string> names;
        for (const Json& m : f.meshes) names.push_back(m.get<std::string>());
        const std::string file = fs::normalize(f.instances);

        // The meshes: what the items point at; rebuilt when the list changes.
        if (en.names != names) {
            en.names = names;
            en.lodNames.assign(names.size(), std::string());
            en.impostorNames.assign(names.size(), std::string());
            en.lodCheck = ~std::uint64_t(0);
        }
        if (en.lodCheck != generation) {
            en.lodCheck = generation;
            en.impostorCheckedAt = view.serial;
            for (std::size_t i = 0; i < names.size(); ++i) {
                const std::string lod = foliage_lod_name(names[i]);
                en.lodNames[i] = !lod.empty() && fs::exists(lod) ? lod : std::string();
                const std::string imp = foliage_impostor_name(names[i]);
                en.impostorNames[i] = !imp.empty() && fs::exists(imp) ? imp : std::string();
            }
        } else if (f.impostorDistance > 0.0f && view.serial >= en.impostorCheckedAt + kStatEvery) {
            // A card baked (model.bake_impostor) while the scene is open writes a file nobody reloads: a mesh whose card was missing is looked
            // for again every kStatEvery frames (one stat per such mesh), only while Foliage.impostorDistance asks for cards.
            en.impostorCheckedAt = view.serial;
            for (std::size_t i = 0; i < names.size(); ++i) {
                if (!en.impostorNames[i].empty()) continue;
                const std::string imp = foliage_impostor_name(names[i]);
                if (!imp.empty() && fs::exists(imp)) en.impostorNames[i] = imp;
            }
        }
        if (en.mrs.size() != names.size() * 2) {
            en.mrs.assign(names.size() * 2, MeshRenderer{});
            for (std::size_t i = 0; i < names.size(); ++i) en.mrs[i * 2].mesh = names[i];
        }
        for (std::size_t i = 0; i < names.size(); ++i) {
            en.mrs[i * 2].mesh = names[i];
            en.mrs[i * 2 + 1].mesh = en.lodNames[i].empty() ? names[i] : en.lodNames[i];
        }
        for (MeshRenderer& mr : en.mrs) {
            mr.castShadows = f.castShadows;
            mr.cutoutShadow = f.cutoutShadow;
            // What the GPU wind of a mesh with the wind channel reads (write_instance_rows packs it into each instance); the shear of the
            // others is made here. The values go through as the Foliage has them: the packing clamps them.
            mr.windStrength = f.windStrength;
            mr.windFrequency = f.windFrequency;
            mr.sceneWind = f.sceneWind;
            mr.branchWind = f.branchWind;
            mr.leafWind = f.leafWind;
            mr.windStiffness = f.windStiffness;
        }

        // The instances file: read off this thread; a finished read is adopted here; a new file or a rewrite starts another.
        if (en.load && en.handle.done()) adopt(en, id);
        if (en.file != file && en.data) {  // another file: the old instances are not this one's
            en.data.reset();
            en.kept.clear();
            en.keptDensity = -1.0f;
        }
        if (!en.load) {
            bool start = en.file != file || en.meshCount != names.size();
            if (!start && view.serial >= en.checkedAt + kStatEvery) {
                en.checkedAt = view.serial;
                start = fs::modified_time(file) != en.fileTime || fs::file_size(file) != en.fileSize;
            }
            if (start) {
                en.checkedAt = view.serial;
                en.failed = false;
                start_load(en, file, names.size());
                if (en.handle.done()) adopt(en, id);  // no workers: it ran inside submit()
            }
        }
        if (!en.data || en.file != file) return;
        const FoliageChunks& data = *en.data;
        update_mask(en, id, f.windMask.empty() ? std::string() : fs::normalize(f.windMask), view.serial);
        if (en.factorMaskGen != en.maskGen ||
            en.factorDataGen != en.dataGen) {  // the wind of every instance, from the mask, once per load
            en.factorMaskGen = en.maskGen;
            en.factorDataGen = en.dataGen;
            en.windFactor.clear();
            if (!en.maskPixels.empty()) {
                en.windFactor.resize(data.items.size());
                for (std::size_t i = 0; i < data.items.size(); ++i)
                    en.windFactor[i] = foliage_wind_mask_at(en.maskPixels.data(), en.maskW, en.maskH,
                                                            data.items[i].position.x, data.items[i].position.z);
            }
        }
        const float density = (std::isfinite(f.density) ? std::clamp(f.density, 0.0f, 1.0f) : 0.0f) *
                              std::clamp(view.density, 0.0f, 1.0f);
        if (en.keptDensity != density || en.kept.size() != data.chunks.size()) {
            en.keptDensity = density;
            en.kept.resize(data.chunks.size());
            for (std::size_t i = 0; i < data.chunks.size(); ++i)
                en.kept[i] = foliage_kept_count(data, data.chunks[i], density);
        }
        ++counts.entities;

        Job& job = fields.emplace_back();
        job.en = &en;
        job.entity = e;
        job.model = model;
        job.data = &data;
        job.meshCount = names.size();
        job.grp.resize(names.size() * 3);
        job.imp.resize(names.size());
        job.impState.assign(names.size(), 0);
        job.below = foliage_keep_below(density);
        job.castShadows = f.castShadows;
        // vegetationQuality off: nothing sways, the shear included (a mesh with the wind channel gets level 0 from the draw passes).
        const bool windOn = view.vegetation != VegetationQuality::Off;
        job.wind = windOn && std::isfinite(f.windStrength) ? std::max(f.windStrength, 0.0f) : 0.0f;
        job.freq = std::isfinite(f.windFrequency) ? f.windFrequency : 0.0f;
        job.stiffness = std::isfinite(f.windStiffness) ? std::clamp(f.windStiffness, 0.0f, 1.0f) : 0.0f;
        if (windOn && std::isfinite(f.sceneWind) && f.sceneWind > 0.0f && view.world) {
            const WindField field = scene_wind_field(view.world->settings(), double(view.time));
            if (!field.calm()) {
                job.sceneWind = std::min(f.sceneWind, 4.0f);
                job.windField = field;
                job.sceneReach = foliage_wind_reach(length(field.wind) * (1.0f + field.gust) * job.sceneWind);
            }
        }
        if (windOn && !en.windFactor.empty()) job.calm = en.windFactor.data();
        if (windOn && std::isfinite(f.pushRadius) && std::isfinite(f.pushStrength) && f.pushRadius > 0.0f &&
            f.pushStrength > 0.0f) {
            job.actors = actors_of(f.pushTag);
            if (!job.actors.empty()) {
                job.pushRadius = std::min(f.pushRadius, 20.0f);
                job.pushStrength = std::min(f.pushStrength, 2.0f);
            }
        }
        const float distScale = std::isfinite(view.distance) ? std::clamp(view.distance, 0.05f, 1.0f) : 1.0f;
        job.fadeStart = f.fadeStart * distScale;
        job.fadeEnd = f.fadeEnd * distScale;
        job.lodDistance = f.lodDistance * distScale;
        if (view.impostors && view.device && view.impostorDraws && std::isfinite(f.impostorDistance) &&
            f.impostorDistance > 0.0f)
            job.impostorDistance = f.impostorDistance * distScale;

        float radius = 0.0f;   // from the origin of an instance to its farthest corner, for scale 1
        bool gpuWind = false;  // a mesh (or its lower level) has the wind channel
        for (std::size_t i = 0; i < names.size(); ++i) {
            MeshAsset* mesh = assets.mesh(names[i]);
            if (!mesh) continue;
            radius = std::max({radius, length(mesh->bmin), length(mesh->bmax)});
            gpuWind = gpuWind || mesh->hasWind;
            if (!en.lodNames[i].empty())
                if (const MeshAsset* lod = assets.mesh(en.lodNames[i])) gpuWind = gpuWind || lod->hasWind;
        }
        if (gpuWind && windOn) {
            // The most a vertex moves (mesh_common.glsl fa_wind_offset): the trunk's move, the branches' swing (at most 0.35 of it, times
            // branchWind, with the perpendicular half) and the leaves' flutter (2 cm plus a tenth of it, times leafWind); cheap draws the trunk only.
            const float trunk = job.wind + job.sceneReach;
            const float branch = std::isfinite(f.branchWind) ? std::clamp(f.branchWind, 0.0f, 4.0f) : 0.0f;
            const float leaf = std::isfinite(f.leafWind) ? std::clamp(f.leafWind, 0.0f, 4.0f) : 0.0f;
            job.gpuReach = trunk;
            if (view.vegetation == VegetationQuality::Full && trunk > 0.0f)
                job.gpuReach += trunk * 0.4f * branch + (0.02f + 0.1f * trunk) * 1.6f * leaf;
        }
        const Mat4 inverse = model.inverse();
        const Vec3 camLocal = inverse.transform_point(view.camera);
        const Mat4 viewModel = view.viewProj * model;
        const float windLocal = std::max(job.wind + job.sceneReach, job.gpuReach) / sc;

        if (view.records && view.plants && records_field(job, en, f, e, windOn, distScale))
            return;  // the GPU scene draws it: no item is made

        // The chunks that can show something.
        for (std::size_t ci = 0; ci < data.chunks.size(); ++ci) {
            const std::uint32_t kept = en.kept[ci];
            if (!kept) continue;
            const FoliageChunk& ch = data.chunks[ci];
            const float dmin = distance_to_box(camLocal, ch.lo, ch.hi) * sc;
            if (!std::isfinite(dmin) ||
                !(dmin < job.fadeEnd)) {  // beyond the fade, shadows too (a NaN distance would break the sort)
                counts.culled += int(kept);
                continue;
            }
            const float infl = radius * ch.maxScale * (1.0f + job.pushStrength) + windLocal;
            const Vec3 lo = ch.lo - Vec3{infl, infl, infl}, hi = ch.hi + Vec3{infl, infl, infl};
            Cand c;
            c.dist = dmin;
            c.chunk = std::uint32_t(ci);
            bool inView = box_in_frustum(view.viewProj, view.z01, lo, hi, model);
            if (inView && view.occlusion && view.occlusion->hidden(lo, hi, model)) {
                inView = false;
                if (f.castShadows)
                    c.shadowOnly = true;  // behind an Occluder, but its shadow can fall in the picture
                else {
                    counts.culled += int(kept);
                    continue;
                }
            } else if (!inView) {
                const float m = kFoliageShadowMargin / sc;
                const Vec3 mlo = lo - Vec3{m, m, m}, mhi = hi + Vec3{m, m, m};
                if (f.castShadows && box_in_frustum(view.viewProj, view.z01, mlo, mhi, model))
                    c.shadowOnly = true;
                else {
                    counts.culled += int(kept);
                    continue;
                }
            }
            c.inside = inView && box_fully_inside(viewModel, view.z01, lo, hi);
            job.cands.push_back(c);
        }
    });

    // The chunks of every entity together, nearest first (then in the order of the entities and of the files), so the cap of items keeps
    // the near ones whichever entity they are of.
    struct Ref {
        float dist;
        std::uint32_t job, cand;
    };
    std::vector<Ref> order;
    std::size_t groupsTotal = 0;
    for (std::size_t j = 0; j < fields.size(); ++j) {
        fields[j].bucketBase = groupsTotal;
        groupsTotal += fields[j].grp.size();
        for (std::size_t k = 0; k < fields[j].cands.size(); ++k) {
            order.push_back({fields[j].cands[k].dist, std::uint32_t(j), std::uint32_t(k)});
        }
    }
    std::stable_sort(order.begin(), order.end(), [](const Ref& a, const Ref& b) { return a.dist < b.dist; });
    if (buckets_.size() < groupsTotal) buckets_.resize(groupsTotal);

    std::size_t budget = maxItems;
    bool capped = false;
    for (const Ref& ref : order) {
        Job& job = fields[ref.job];
        Entry& en = *job.en;
        const FoliageChunks& data = *job.data;
        const Cand& c = job.cands[ref.cand];
        const FoliageChunk& ch = data.chunks[c.chunk];
        if (budget < ch.count) {  // a chunk goes in whole or not at all
            counts.culled += int(en.kept[c.chunk]);
            capped = true;
            continue;
        }
        // The MeshRenderer an item of group g carries (the card's is the mesh's own).
        const auto mr_index = [](std::size_t g) { return (g / 3) * 2 + (g % 3 == 1 ? 1 : 0); };
        const auto prepare = [&](std::size_t g) -> Group& {
            Group& gr = job.grp[g];
            if (gr.ready) return gr;
            gr.ready = true;
            const std::size_t mi = g / 3;
            MeshAsset* mesh = assets.mesh(g % 3 == 1 ? en.mrs[mr_index(g)].mesh : en.names[mi]);
            MeshItem& it = gr.item;
            it.mesh = mesh;
            it.mr = &en.mrs[mr_index(g)];
            it.entity = job.entity;
            it.bmin = mesh->bmin;
            it.bmax = mesh->bmax;
            it.foliage = true;
            it.keyed = true;
            it.sortKey = kFoliageSortKey;
            if (g % 3 == 2) gr.blended = 2;  // a card is alpha-cut, never blended
            return gr;
        };
        // Whether mesh `m` of this entity has a card to draw this frame (asked once per frame, the first time an instance is far enough).
        const auto card_ready = [&](std::size_t m) {
            char& st = job.impState[m];
            if (!st) {
                st = 2;
                if (!en.impostorNames[m].empty() &&
                    view.impostors->resolve(*view.device, assets, view.serial, en.impostorNames[m], job.entity,
                                            "Foliage impostor", "The mesh keeps being drawn instead.",
                                            "or set Foliage.impostorDistance to 0.", job.imp[m]))
                    st = 1;
            }
            return st == 1;
        };
        for (std::uint32_t k = 0; k < ch.count; ++k) {
            const FoliagePacked& p = data.items[ch.first + k];
            if (p.rank >= job.below) continue;
            if (p.mesh >= job.meshCount) continue;
            const Vec3 wp = job.model.transform_point(p.position);
            const float dist = length(wp - view.camera);
            const int step = foliage_fade_step(dist, job.fadeStart, job.fadeEnd);
            if (step < 0) {
                ++counts.culled;
                continue;
            }
            // Past impostorDistance the instance is its mesh's card (when its atlas can be drawn): within a band of a tenth of the distance
            // the two cross-fade with the dither of a MeshRenderer's LOD cross-fade, in the same eight steps as the distance fade, and past
            // fadeStart the card fades out like the mesh does. The fade is a function of the distance alone, so a still camera shows a still fade (the cards of an animated atlas keep playing).
            float meshFade = step > 0 ? foliage_fade_amount(step) : 0.0f, cardFade = 0.0f;
            bool wantMesh = true, wantCard = false;
            if (job.impostorDistance > 0.0f && dist >= job.impostorDistance && card_ready(p.mesh)) {
                wantCard = true;
                if (step > 0) {
                    wantMesh = false;
                    cardFade = meshFade;
                } else {
                    const float band = std::max(job.impostorDistance * kFoliageImpostorBand, 1.0f);
                    const float t = (dist - job.impostorDistance) / band;
                    if (t >= 1.0f) {
                        wantMesh = false;
                    } else {
                        const int s = std::clamp(int(std::ceil(t * float(kFoliageFadeSteps))), 1, kFoliageFadeSteps);
                        cardFade = float(s) / float(kFoliageFadeSteps +
                                                    1);  // the card comes in, the mesh goes out: the complement
                        meshFade = -cardFade;
                    }
                }
            }
            Mat4 local = job.model * foliage_local_matrix(p);
            stand(local, wp, true);
            // An instance in the cross-fade band makes two items (the mesh and its card) but is one instance: it counts as culled once.
            bool culledCounted = false;
            const auto count_culled = [&] {
                if (!culledCounted) ++counts.culled;
                culledCounted = true;
            };
            if (wantMesh) {
                const std::size_t g =
                    std::size_t(p.mesh) * 3 + ((dist >= job.lodDistance && !en.lodNames[p.mesh].empty()) ? 1 : 0);
                Group& gr = prepare(g);
                if (!gr.blended && gr.item.mesh)
                    gr.blended = mesh_is_blended(en.mrs[mr_index(g)], *gr.item.mesh, nullptr) ? 1 : 2;
                Mat4 m = local;
                const float calm = job.calm ? float(job.calm[ch.first + k]) * (1.0f / 255.0f)
                                            : 1.0f;  // the share of the wind at its place (M111.2c)
                // A mesh with the wind channel is moved by the GPU (its MeshRenderer carries the wind values): no shear, and its box grows by
                // the reach of the wind so that the culling and the shadow maps see where the plant goes.
                const bool onGpu = gr.item.mesh && gr.item.mesh->hasWind;
                Vec3 bmin = gr.item.bmin, bmax = gr.item.bmax;
                if (onGpu && job.gpuReach > 0.0f) {
                    const float pad = job.gpuReach / std::max(length(Vec3{m.at(0, 0), m.at(0, 1), m.at(0, 2)}), 1e-6f);
                    bmin = bmin - Vec3{pad, pad, pad};
                    bmax = bmax + Vec3{pad, pad, pad};
                }
                if (!onGpu && (job.wind > 0.0f || job.sceneWind > 0.0f)) {
                    float dx = 0.0f, dz = 0.0f;
                    if (job.wind > 0.0f) foliage_sway(job.wind, job.freq, view.time, wp.x, wp.z, dx, dz);
                    if (job.sceneWind > 0.0f) {
                        float wx = 0.0f, wz = 0.0f;
                        // read at the instance's own place, so two plants either side of a chunk border get the same gust
                        const Vec3 sw = job.windField.at(wp) * job.sceneWind;
                        foliage_wind_sway(sw.x, sw.z, job.freq, view.time, wp.x, wp.z, wx, wz);
                        dx += wx;
                        dz += wz;
                    }
                    dx *= (1.0f - job.stiffness) * calm;
                    dz *= (1.0f - job.stiffness) * calm;
                    const float h = std::max(gr.item.bmax.y, 0.05f) * length(Vec3{m.at(1, 0), m.at(1, 1), m.at(1, 2)});
                    if (h > 1e-6f) {  // the top moves by (dx, dz): a shear that grows with the height above the origin
                        const float kx = dx / h, kz = dz / h;
                        for (int col = 0; col < 3; ++col) {
                            m.at(col, 0) += kx * m.at(col, 1);
                            m.at(col, 2) += kz * m.at(col, 1);
                        }
                    }
                }
                // Plants that step aside (M111.2c): the shear is a function of the offset to each actor in this frame alone (foliage_push_shear),
                // for every mesh, whether the CPU or the GPU moves its wind. Costs one distance test per actor (at most 8) per drawn instance.
                if (job.pushRadius > 0.0f) {
                    float kx = 0.0f, kz = 0.0f;
                    for (const Vec3& a : job.actors) {
                        float ax = 0.0f, az = 0.0f;
                        foliage_push_shear(wp.x - a.x, wp.z - a.z, job.pushRadius, job.pushStrength, ax, az);
                        kx += ax;
                        kz += az;
                    }
                    kx = std::clamp(kx, -2.0f, 2.0f);
                    kz = std::clamp(kz, -2.0f, 2.0f);
                    if (kx != 0.0f || kz != 0.0f) {
                        for (int col = 0; col < 3; ++col) {
                            m.at(col, 0) += kx * m.at(col, 1);
                            m.at(col, 2) += kz * m.at(col, 1);
                        }
                        const float pad = std::max(std::fabs(kx), std::fabs(kz)) * std::max(gr.item.bmax.y, 0.05f);
                        bmin = bmin - Vec3{pad, pad, pad};
                        bmax = bmax + Vec3{pad, pad, pad};
                    }
                }
                bool visible = !c.shadowOnly;
                if (visible && !c.inside) visible = box_in_frustum(view.viewProj, view.z01, bmin, bmax, m);
                if (!visible && !job.castShadows) {
                    count_culled();
                } else {
                    if (!visible) count_culled();  // not in the picture; kept for the shadow maps
                    MeshItem mi = gr.item;
                    mi.bmin = bmin;
                    mi.bmax = bmax;
                    mi.model = m;
                    mi.dist = dist;
                    mi.visible = visible;
                    mi.windScale = calm;
                    mi.lodFade = meshFade;
                    buckets_[job.bucketBase + g].push_back(std::move(mi));
                    if (budget)
                        --budget;  // the band of a cross-fade makes two items of one instance: the cap holds to within one chunk
                }
            }
            if (wantCard) {
                // The card is the picture of the mesh at rest: no sway. Its box is the card's (make_item), tested the same way.
                const std::size_t g = std::size_t(p.mesh) * 3 + 2;
                Group& gr = prepare(g);
                MeshItem mi = gr.item;
                mi.model = local;
                // An animated atlas plays from the world clock, from a start of its own for each instance (a static one stays on frame 0).
                view.impostors->make_item(
                    mi, *view.impostorDraws, job.imp[p.mesh], view.impostorCamera,
                    impostor_playback_at(*job.imp[p.mesh].atlas, view.time, impostor_position_key(wp)));
                bool visible = !c.shadowOnly;
                if (visible && !c.inside)
                    visible = box_in_frustum(view.viewProj, view.z01, mi.bmin, mi.bmax, Mat4::identity());
                if (!visible && !job.castShadows) {
                    count_culled();
                } else {
                    if (!visible) count_culled();
                    mi.dist = dist;
                    mi.visible = visible;
                    mi.lodFade = cardFade;
                    buckets_[job.bucketBase + g].push_back(std::move(mi));
                    if (budget) --budget;
                }
            }
        }
    }
    // One reserve for the items and their flags, of what the culling accepted (a MeshItem is a few hundred bytes: the instances the
    // frustum rejected were never made), so the many appends of a big field never reallocate.
    std::size_t accepted = 0;
    for (const Job& job : fields)
        for (std::size_t g = 0; g < job.grp.size(); ++g) accepted += buckets_[job.bucketBase + g].size();
    out.reserve(out.size() + accepted);
    blended.reserve(blended.size() + accepted);
    for (const Job& job : fields) {
        for (std::size_t g = 0; g < job.grp.size(); ++g) {
            std::vector<MeshItem>& b = buckets_[job.bucketBase + g];
            const std::size_t n = b.size();
            for (MeshItem& mi : b) {
                out.push_back(std::move(mi));
                blended.push_back(job.grp[g].blended == 1 ? 1 : 0);
            }
            counts.items += int(n);
            b.clear();
            release_peak(b, n);
        }
    }
    if (capped && !capWarned_) {
        capWarned_ = true;
        FA_WARN(
            "render",
            "A camera is asked to draw more than {} Foliage instances at once: the farthest chunks are left out (the "
            "nearest are kept). "
            "Hint: lower Foliage.fadeEnd or density, or split the foliage over several entities that are far apart.",
            maxItems);
    }
    return counts;
}

}  // namespace fa::render
