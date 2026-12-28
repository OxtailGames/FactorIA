#include "renderer_clusters.h"

#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>
#include <format>
#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/mesh_cluster_file.h"
#include "fa/scene/mesh_cluster_model.h"
#include "gpu/sokol_shaders.h"
#include "render_features.h"
#include "render_internal.h"
#include "shader_cache.h"
#include "renderer_gpu_scene.h"
#include "shaders/cluster_cull.glsl.h"
#include "shaders/mesh_cluster.glsl.h"

namespace fa::render {

namespace {

constexpr std::uint32_t kHeaderWords = 16, kClusterRecord = 12, kGroupRecord = 5;
constexpr std::uint32_t kCtrlWords = 4 + kClusterMaxParts;  // runs, clusters tested, triangles, unused, one a part
// All the lists of chosen clusters of one camera together; past it every list gets less room.
constexpr std::uint64_t kListEntries = 4u << 20, kRunEntries = 4u << 20;

std::uint32_t snorm16(float v) {
    return std::uint32_t(std::uint16_t(std::int16_t(std::lround(std::clamp(v, -1.0f, 1.0f) * 32767.0f))));
}

// A unit vector as two numbers in -1..1 (the octahedral mapping mesh_cluster.glsl reads back).
std::array<float, 2> octahedral(float x, float y, float z) {
    const float sum = std::abs(x) + std::abs(y) + std::abs(z);
    if (!(sum > 0.0f)) return {0.0f, 0.0f};
    x /= sum;
    y /= sum;
    if (z >= 0.0f) return {x, y};
    return {(1.0f - std::abs(y)) * (x >= 0.0f ? 1.0f : -1.0f), (1.0f - std::abs(x)) * (y >= 0.0f ? 1.0f : -1.0f)};
}

std::uint32_t pack_normal(const Vec3& n) {
    const auto o = octahedral(n.x, n.y, n.z);
    return snorm16(o[0]) | (snorm16(o[1]) << 16);
}

// The same, with the handedness in the lowest bit of the second number.
std::uint32_t pack_tangent(const Vec4& t) {
    const auto o = octahedral(t.x, t.y, t.z);
    const auto y = std::int32_t(std::lround(std::clamp(o[1], -1.0f, 1.0f) * 16383.0f));
    return snorm16(o[0]) | (std::uint32_t(y) << 17) | (t.w < 0.0f ? 1u << 16 : 0u);
}

std::uint32_t pack_cone(const std::array<std::int8_t, 3>& axis, std::int8_t cutoff) {
    return std::uint32_t(std::uint8_t(axis[0])) | (std::uint32_t(std::uint8_t(axis[1])) << 8) |
           (std::uint32_t(std::uint8_t(axis[2])) << 16) | (std::uint32_t(std::uint8_t(cutoff)) << 24);
}

float span(const Vec3& a, const Vec3& b) {
    return std::sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y) + (a.z - b.z) * (a.z - b.z));
}

constexpr const char* kImportAgain = clusters::kImportAgain;
// Whether this build of the engine can import a model (and so write its cluster file).
bool can_import() {
#if defined(__EMSCRIPTEN__) || defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
    return false;
#else
    return true;
#endif
}

ClusterWords no_clusters(std::string why, std::string fix) {
    ClusterWords out;
    out.why = std::move(why);
    out.fix = std::move(fix);
    return out;
}

}  // namespace

ClusterWords load_cluster_words(const std::string& model, const ImportLimits& limits) {
    // An export packs the file beside its model, which it may have packed in another form: no key to compare there.
    std::string file = model + clusters::kClusterExtension;
    if (!fs::exists(file)) {
        const auto made = clusters::cluster_model(model, clusters::Mode::On, limits, {}, clusters::Make::Cached);
        if (!made) return no_clusters(made.error().message, made.error().hint);
        if (made->file.empty()) return no_clusters(made->why, made->fix);
        file = made->file;
    }
    const std::string again = kImportAgain;
    const std::int64_t size = fs::file_size(file);
    if (size < 0) return no_clusters("its cluster file cannot be read", again);
    const clusters::Reader read = [&](std::uint64_t offset, std::uint64_t n) {
        return fs::read_range(file, offset, n);
    };
    const auto info = clusters::read_cluster_info(read, std::uint64_t(size), file);
    if (!info) return no_clusters("its cluster file is damaged: " + info.error().message, again);

    const std::size_t clusterCount = info->clusters.size();
    const std::size_t partCount = info->parts.size();
    if (!clusterCount || !partCount || info->slots.size() != clusterCount)
        return no_clusters("its cluster file is empty", again);
    if (partCount > kClusterMaxParts)
        return no_clusters(
            std::format("it has {} materials, more than the {} clusters are drawn with", partCount, kClusterMaxParts),
            "Join materials in the model.");
    const std::uint32_t attributes = info->attributes;
    const std::uint32_t stride = 4u + ((attributes & clusters::kHasTangents) ? 1u : 0u) +
                                 ((attributes & clusters::kHasUv0) ? 2u : 0u) +
                                 ((attributes & clusters::kHasColors) ? 1u : 0u);

    // Levels, roots and the size of the whole, before anything of that size is made.
    std::vector<std::uint32_t> level(clusterCount, 0);
    std::uint32_t levels = 1;
    std::uint64_t vertexWords = 0, triangleWords = 0, roots = 0;
    for (std::size_t i = 0; i < clusterCount; ++i) {
        const clusters::Cluster& c = info->clusters[i];
        const auto groups = std::int64_t(info->groups.size());
        if (c.part >= partCount || c.group >= groups || c.parent >= groups || c.vertexCount > 128u ||
            c.triangleCount > 128u)
            return no_clusters("its cluster file is damaged: a cluster points outside the file", again);
        if (c.group >= 0) level[i] = info->groups[std::size_t(c.group)].level;
        if (level[i] >= kClusterMaxLevels)
            return no_clusters("its hierarchy has more levels than are drawn", "Split the model.");
        levels = std::max(levels, level[i] + 1);
        vertexWords += std::uint64_t(c.vertexCount) * stride;
        triangleWords += c.triangleCount;
        if (c.parent < 0) ++roots;
    }
    const std::uint64_t total = kHeaderWords + std::uint64_t(partCount + levels) * 4 + roots +
                                std::uint64_t(clusterCount) * kClusterRecord +
                                std::uint64_t(info->groups.size()) * kGroupRecord + vertexWords + triangleWords;
    if (total * 4 > kClusterBudgetBytes)
        return no_clusters(std::format("its clusters take {} MB of GPU memory, more than the budget of {} MB",
                                       (total * 4) >> 20, kClusterBudgetBytes >> 20),
                           "Split the model, or reduce its triangles.");

    std::vector<std::vector<std::uint8_t>> pages(info->pages.size());
    for (std::uint32_t p = 0; p < pages.size(); ++p) {
        auto page = clusters::read_cluster_page(read, *info, p, file);
        if (!page) return no_clusters("its cluster file is damaged: " + page.error().message, again);
        pages[p] = std::move(*page);
    }

    // The clusters in the order of their levels, so the kernel can pass over a level at a time.
    std::vector<std::uint32_t> order;
    order.reserve(clusterCount);
    for (std::uint32_t l = 0; l < levels; ++l)
        for (std::uint32_t i = 0; i < clusterCount; ++i)
            if (level[i] == l) order.push_back(i);

    ClusterWords out;
    out.clusters = std::uint32_t(clusterCount);
    out.levels = levels;
    out.sourceTriangles = info->sourceTriangles;
    out.boundsMin = info->boundsMin;
    out.boundsMax = info->boundsMax;
    out.words.assign(std::size_t(total), 0);
    out.parts.resize(partCount);
    std::vector<std::uint32_t>& w = out.words;
    const std::uint32_t partsAt = kHeaderWords;
    const std::uint32_t levelsAt = partsAt + std::uint32_t(partCount) * 4;
    const std::uint32_t rootsAt = levelsAt + levels * 4;
    const std::uint32_t clustersAt = rootsAt + std::uint32_t(roots);
    const std::uint32_t groupsAt = clustersAt + std::uint32_t(clusterCount) * kClusterRecord;
    std::uint32_t vertexAt = groupsAt + std::uint32_t(info->groups.size()) * kGroupRecord;
    std::uint32_t triangleAt = vertexAt + std::uint32_t(vertexWords);

    // The sphere every group and cluster of the mesh is inside: what the kernel bounds their errors on screen with.
    const Vec3 centre{(info->boundsMin.x + info->boundsMax.x) * 0.5f, (info->boundsMin.y + info->boundsMax.y) * 0.5f,
                      (info->boundsMin.z + info->boundsMax.z) * 0.5f};
    float radius = 0.0f;
    for (const clusters::Group& g : info->groups)
        radius = std::max(radius, span(g.sphere.center, centre) + g.sphere.radius);
    for (const clusters::Cluster& c : info->clusters)
        radius = std::max(radius, span(c.bounds.center, centre) + c.bounds.radius);
    radius = radius * 1.00001f + 1.0e-6f;

    const auto put = [&](std::uint32_t at, float v) { w[at] = std::bit_cast<std::uint32_t>(v); };
    w[0] = out.clusters;
    w[1] = std::uint32_t(info->groups.size());
    w[2] = std::uint32_t(partCount);
    w[3] = levels;
    w[4] = stride;
    w[5] = attributes;
    w[6] = clustersAt;
    w[7] = groupsAt;
    w[8] = levelsAt;
    w[9] = rootsAt;
    put(12, centre.x);
    put(13, centre.y);
    put(14, centre.z);
    put(15, radius);

    std::uint32_t rootAt = rootsAt;
    for (std::uint32_t p = 0; p < partCount; ++p) {
        ClusterPart& part = out.parts[p];
        part.material = info->parts[p].material;
        part.rootsOffset = rootAt;
        for (std::uint32_t n = 0; n < order.size(); ++n) {
            const clusters::Cluster& c = info->clusters[order[n]];
            if (c.part != p) continue;
            ++part.clusters;
            if (c.group < 0) ++part.leafClusters;
            if (c.parent < 0) w[rootAt++] = n;
        }
        part.rootsCount = rootAt - part.rootsOffset;
        w[partsAt + p * 4] = part.rootsOffset;
        w[partsAt + p * 4 + 1] = part.rootsCount;
        w[partsAt + p * 4 + 2] = part.leafClusters;
        w[partsAt + p * 4 + 3] = part.clusters;
    }

    constexpr float kNever = 3.0e38f;
    std::uint32_t first = 0;
    for (std::uint32_t l = 0; l < levels; ++l) {
        std::uint32_t end = first;
        float parentError = 0.0f, ownError = kNever;
        for (; end < order.size() && level[order[end]] == l; ++end) {
            const clusters::Cluster& c = info->clusters[order[end]];
            parentError = std::max(parentError, c.parent < 0 ? kNever : info->groups[std::size_t(c.parent)].error);
            ownError = std::min(ownError, c.group < 0 ? 0.0f : info->groups[std::size_t(c.group)].error);
        }
        w[levelsAt + l * 4] = first;
        w[levelsAt + l * 4 + 1] = end;
        put(levelsAt + l * 4 + 2, parentError);
        put(levelsAt + l * 4 + 3, end > first ? ownError : 0.0f);
        first = end;
    }

    for (std::uint32_t g = 0; g < info->groups.size(); ++g) {
        const clusters::Group& group = info->groups[g];
        const std::uint32_t at = groupsAt + g * kGroupRecord;
        put(at, group.sphere.center.x);
        put(at + 1, group.sphere.center.y);
        put(at + 2, group.sphere.center.z);
        put(at + 3, group.sphere.radius);
        put(at + 4, group.error);
    }

    for (std::uint32_t n = 0; n < order.size(); ++n) {
        const std::uint32_t i = order[n];
        const clusters::Cluster& c = info->clusters[i];
        const auto decoded = clusters::decode_cluster(*info, pages[info->slots[i].page], i);
        if (!decoded || decoded->positions.size() != c.vertexCount || decoded->triangles.size() != c.triangleCount * 3u)
            return no_clusters("its cluster file is damaged: a cluster cannot be decoded", again);
        const std::uint32_t at = clustersAt + n * kClusterRecord;
        w[at] = std::uint32_t(c.group);
        w[at + 1] = std::uint32_t(c.parent);
        put(at + 2, c.bounds.center.x);
        put(at + 3, c.bounds.center.y);
        put(at + 4, c.bounds.center.z);
        put(at + 5, c.bounds.radius);
        w[at + 6] = pack_cone(c.coneAxis, c.coneCutoff);
        w[at + 7] = vertexAt;
        w[at + 8] = triangleAt;
        w[at + 9] = std::uint32_t(c.vertexCount) | (std::uint32_t(c.triangleCount) << 16);
        w[at + 10] = c.part;
        w[at + 11] = level[i];
        for (std::size_t v = 0; v < decoded->positions.size(); ++v) {
            put(vertexAt++, decoded->positions[v].x);
            put(vertexAt++, decoded->positions[v].y);
            put(vertexAt++, decoded->positions[v].z);
            w[vertexAt++] = pack_normal(decoded->normals[v]);
            if (attributes & clusters::kHasTangents) w[vertexAt++] = pack_tangent(decoded->tangents[v]);
            if (attributes & clusters::kHasUv0) {
                put(vertexAt++, decoded->uv0[v].x);
                put(vertexAt++, decoded->uv0[v].y);
            }
            if (attributes & clusters::kHasColors) w[vertexAt++] = decoded->colors[v];
        }
        for (std::size_t t = 0; t < c.triangleCount; ++t) {
            const std::uint8_t* tri = &decoded->triangles[t * 3];
            if (tri[0] >= c.vertexCount || tri[1] >= c.vertexCount || tri[2] >= c.vertexCount)
                return no_clusters("its cluster file is damaged: a triangle points outside its cluster", again);
            w[triangleAt++] = std::uint32_t(tri[0]) | (std::uint32_t(tri[1]) << 8) | (std::uint32_t(tri[2]) << 16);
        }
    }
    return out;
}

// ---------------------------------------------------------------- the models

struct ClusterStore::Entry {
    enum class State { Loading, Uploading, Ready, None, NoRoom };
    State state = State::None;
    // What the mesh was when it was asked for: only compared, never followed, since the mesh may be gone.
    const MeshAsset* identity = nullptr;
    std::uint64_t version = 0;
    Vec3 boundsMin, boundsMax;
    std::vector<int> materials;  // SubMesh::gltfMaterial of its parts
    std::shared_ptr<ClusterWords> words;
    jobs::Handle handle;
    std::shared_ptr<ClusterModel> model;
    std::size_t uploaded = 0;
    std::uint64_t used = 0;  // the last build that drew it
    std::size_t need = 0;    // NoRoom: the bytes it takes
    // The cluster file in the project's cache, and its time when it was asked for (-1: it was not there).
    std::string file;
    std::int64_t fileTime = -1;
    bool watched = false;  // no model came of the file: asked again when it changes
};

ClusterStore::ClusterStore() = default;
ClusterStore::~ClusterStore() = default;

void ClusterStore::drop(Gpu* gpu, Entry& e) {
    if (!e.model) return;
    if (gpu) {
        if (e.model->view.id) gpu->device().destroy_view(e.model->view);
        if (e.model->buffer.id) gpu->device().destroy_buffer(e.model->buffer);
    }
    bytes_ -= std::min(bytes_, e.model->bytes);
    e.model->view = {};
    e.model->buffer = {};
    e.model.reset();
    ++epoch_;
}

void ClusterStore::reset(Gpu* gpu) {
    for (auto& [name, e] : entries_) drop(gpu, *e);
    entries_.clear();
    bytes_ = 0;
}

void ClusterStore::sweep(Gpu& gpu, const std::vector<std::string_view>& used) {
    ++build_;
    for (const std::string_view key : used)
        if (const auto it = entries_.find(std::string(key)); it != entries_.end()) it->second->used = build_;
    std::size_t idle = 0;  // held by models not drawn for long enough to be dropped when another needs the room
    for (const auto& [key, slot] : entries_)
        if (slot->model && build_ - slot->used >= kClusterInFlightBuilds) idle += slot->model->bytes;
    const std::size_t held = bytes_ - std::min(bytes_, idle);
    for (auto it = entries_.begin(); it != entries_.end();) {
        Entry& e = *it->second;
        bool leaves = build_ - e.used > kClusterKeepBuilds;
        // Nothing is read for these two: they are asked again as soon as the answer can be another one.
        leaves = leaves || (e.state == Entry::State::NoRoom && held + e.need <= budget_);
        leaves = leaves || (e.watched && build_ % 30 == 0 && fs::modified_time(e.file) != e.fileTime);
        if (!leaves) {
            ++it;
            continue;
        }
        drop(&gpu, e);
        it = entries_.erase(it);
    }
}

bool ClusterStore::make_room(Gpu& gpu, std::size_t need) {
    if (need > budget_) return false;  // it never fits: nobody leaves for it
    std::size_t idle = 0;              // held by models that are not drawn now, whatever their age
    for (auto& [key, slot] : entries_) {
        Entry& e = *slot;
        if (!e.model || e.used >= build_) continue;
        if (bytes_ + need > budget_ && build_ - e.used >= kClusterInFlightBuilds) {
            drop(&gpu, e);
            e.identity = nullptr;  // find() reads it again
            e.state = Entry::State::None;
        } else {
            idle += e.model->bytes;
        }
    }
    return bytes_ - std::min(bytes_, idle) + need <= budget_;
}

void ClusterStore::wait_loaded() const {
    for (const auto& [name, e] : entries_)
        if (e->state == Entry::State::Loading) (void)jobs::wait(e->handle);
}

std::uint32_t ClusterStore::models() const {
    std::uint32_t n = 0;
    for (const auto& [name, e] : entries_) n += e->state == Entry::State::Ready ? 1u : 0u;
    return n;
}

bool ClusterStore::loading() const {
    // Of the models the last build drew: one nobody draws is not part of a picture. Without a camera that draws them
    // nothing moves on, and a capture that waited would draw for nothing.
    if (updated_ != build_) return false;
    return std::any_of(entries_.begin(), entries_.end(), [this](const auto& e) {
        return e.second->used >= build_ &&
               (e.second->state == Entry::State::Loading || e.second->state == Entry::State::Uploading);
    });
}

std::shared_ptr<const ClusterModel> ClusterStore::find(Gpu& gpu, const MeshAsset& mesh, const ImportLimits& limits) {
    if (mesh.placeholder) return nullptr;
    std::unique_ptr<Entry>& slot = entries_[mesh.key];
    if (slot && slot->identity == &mesh && slot->version == mesh.geometryVersion) {
        slot->used = build_;
        return slot->state == Entry::State::Ready ? slot->model : nullptr;
    }
    // New, loaded again or edited: what was there leaves at once, with its buffer.
    if (slot) drop(&gpu, *slot);
    slot = std::make_unique<Entry>();
    Entry& e = *slot;
    e.identity = &mesh;
    e.version = mesh.geometryVersion;
    e.used = build_;
    e.boundsMin = mesh.bmin;
    e.boundsMax = mesh.bmax;
    for (const SubMesh& p : mesh.parts) e.materials.push_back(p.gltfMaterial);

    const std::string& key = mesh.key;
    const std::string extension = to_lower(fs::extension(key));
    if ((extension != ".glb" && extension != ".gltf") || key.find('#') != std::string::npos) return nullptr;
    const Json entry = assets::entry(key);
    std::string warning;
    const clusters::Mode mode = entry.is_object() && entry.contains("import")
                                    ? clusters::mode_of(entry.at("import"), &warning)
                                    : clusters::Mode::Auto;
    if (mode == clusters::Mode::Off) return nullptr;
    std::uint64_t triangles = 0;
    for (const SubMesh& p : mesh.parts) triangles += std::uint64_t(std::max(p.indexCount, 0)) / 3;
    // A small model has no file unless its import setting asks for one: nothing to read, nothing to say.
    if (mode == clusters::Mode::Auto && triangles < clusters::kAutoTriangles &&
        !fs::exists(key + clusters::kClusterExtension) && !fs::exists(clusters::cache_path(key)))
        return nullptr;
    // A package holds the file beside its model or none at all, and a phone or a browser cannot rebuild one: the model is
    // drawn whole, without reading and analysing it for a message nobody can act on there.
    if ((fs::pack_mounted() || !can_import()) && !fs::exists(key + clusters::kClusterExtension)) return nullptr;
    e.file = clusters::cache_path(key);
    e.fileTime = fs::modified_time(e.file);
    e.state = Entry::State::Loading;
    e.words = std::make_shared<ClusterWords>();
    e.handle =
        jobs::submit("mesh-clusters", [words = e.words, key, limits] { *words = load_cluster_words(key, limits); });
    return nullptr;
}

void ClusterStore::update(Gpu& gpu, std::uint64_t frameSerial, const ClusterCopy& copy) {
    if (frameSerial == frame_) return;  // once a frame, however many cameras draw
    frame_ = frameSerial;
    updated_ = build_;
    gpu::Device& device = gpu.device();
    std::size_t room = kClusterUploadBytes;
    for (auto& [key, slot] : entries_) {
        Entry& e = *slot;
        if (e.state == Entry::State::Loading && e.handle.done()) {
            e.state = Entry::State::None;
            ClusterWords& w = *e.words;
            if (w.why.empty() && !w.words.empty()) {
                // The file is of the mesh that is drawn: the same box, the same materials.
                const float slack = 0.001f + 0.01f * span(e.boundsMin, e.boundsMax);
                bool same = span(w.boundsMin, e.boundsMin) <= slack && span(w.boundsMax, e.boundsMax) <= slack;
                for (const int material : e.materials)
                    same = same && std::any_of(w.parts.begin(), w.parts.end(),
                                               [&](const ClusterPart& c) { return c.material == material; });
                for (const ClusterPart& c : w.parts)
                    same = same && std::find(e.materials.begin(), e.materials.end(), c.material) != e.materials.end();
                if (!same) {
                    w.why = "its cluster file does not match the loaded mesh (bounds or materials differ)";
                    w.fix = kImportAgain;
                }
            }
            if (!w.why.empty() || w.words.empty()) {
                FA_WARN("render", "render.meshClusters: {} is drawn as a plain mesh: {}. {}", key, w.why, w.fix);
                e.words.reset();
                e.watched = true;
                continue;
            }
            const std::size_t need = w.words.size() * 4;
            if (bytes_ + need > budget_ && !make_room(gpu, need)) {
                FA_WARN(
                    "render",
                    "render.meshClusters: {} is drawn as a plain mesh: the clusters of the models in use fill their "
                    "GPU budget of {} MB. Use fewer or smaller clustered models at once.",
                    key, budget_ >> 20);
                e.words.reset();
                e.need = need;
                e.state = Entry::State::NoRoom;
                continue;
            }
            if (bytes_ + need > budget_) {
                e.state = Entry::State::Loading;  // the room is coming: the frames in flight have to end first
                continue;
            }
            auto model = std::make_shared<ClusterModel>();
            model->bytes = w.words.size() * 4;
            model->clusters = w.clusters;
            model->levels = w.levels;
            model->sourceTriangles = w.sourceTriangles;
            model->parts = w.parts;
            gpu::BufferDesc d{};
            d.size = model->bytes;
            d.usage.storageBuffer = true;
            d.usage.copyDst = true;
            d.label = "mesh-clusters";
            model->buffer = device.make_buffer(d);
            if (!model->buffer.id || device.state(model->buffer) != gpu::ResourceState::Valid) {
                FA_WARN("render",
                        "render.meshClusters: {} is drawn as a plain mesh: a buffer of {} MB could not be made (out of "
                        "GPU memory, or larger than the device allows)",
                        key, model->bytes >> 20);
                if (model->buffer.id) device.destroy_buffer(model->buffer);
                e.words.reset();
                continue;
            }
            bytes_ += model->bytes;
            e.model = std::move(model);
            e.uploaded = 0;
            e.state = Entry::State::Uploading;
        }
        if (e.state != Entry::State::Uploading || room < 4) continue;
        const std::size_t piece = std::min(room, e.model->bytes - e.uploaded) & ~std::size_t(3);
        const auto* bytes = reinterpret_cast<const std::uint8_t*>(e.words->words.data());
        if (!copy(bytes + e.uploaded, piece, e.model->buffer, e.uploaded)) continue;
        e.uploaded += piece;
        room -= piece;
        if (e.uploaded < e.model->bytes) continue;
        gpu::ViewDesc vd{};
        vd.storageBuffer.buffer = e.model->buffer;
        vd.label = "mesh-clusters";
        e.model->view = device.make_view(vd);
        e.words.reset();
        e.state = Entry::State::Ready;
        ++epoch_;
        FA_INFO("render", "render.meshClusters: {} is on the GPU: {} clusters, {} MB", key, e.model->clusters,
                e.model->bytes >> 20);
    }
}

// ---------------------------------------------------------------- the passes

namespace {

bool fit(gpu::Device& device, ClusterPasses::Store& s, std::size_t need, const gpu::BufferUsage& usage,
         const char* label) {
    if (need <= s.bytes) return true;
    const std::size_t size = std::max<std::size_t>(std::bit_ceil(need), 1024);
    if (s.view.id) device.destroy_view(s.view);
    if (s.buffer.id) device.destroy_buffer(s.buffer);
    s = {};
    gpu::BufferDesc d{};
    d.size = size;
    d.usage = usage;
    d.label = label;
    s.buffer = device.make_buffer(d);
    if (s.buffer.id && device.state(s.buffer) == gpu::ResourceState::Valid) {
        gpu::ViewDesc vd{};
        vd.storageBuffer.buffer = s.buffer;
        vd.label = label;
        s.view = device.make_view(vd);
    }
    if (!s.view.id || device.state(s.view) != gpu::ResourceState::Valid) {
        if (s.buffer.id) device.destroy_buffer(s.buffer);
        s = {};
        return false;
    }
    s.bytes = size;
    return true;
}

// The six planes of a view-projection, pointing in.
void frustum_planes(const Mat4& m, bool depthZeroToOne, float out[6][4]) {
    const auto row = [&](int i) { return std::array<float, 4>{m.m[i], m.m[4 + i], m.m[8 + i], m.m[12 + i]}; };
    const std::array<float, 4> x = row(0), y = row(1), z = row(2), w = row(3);
    for (int k = 0; k < 4; ++k) {
        out[0][k] = w[k] + x[k];
        out[1][k] = w[k] - x[k];
        out[2][k] = w[k] + y[k];
        out[3][k] = w[k] - y[k];
        out[4][k] = depthZeroToOne ? z[k] : w[k] + z[k];
        out[5][k] = w[k] - z[k];
    }
    for (int p = 0; p < 6; ++p) {
        const float length = std::sqrt(out[p][0] * out[p][0] + out[p][1] * out[p][1] + out[p][2] * out[p][2]);
        if (length > 1.0e-12f) {
            for (int k = 0; k < 4; ++k) out[p][k] /= length;
        } else {
            out[p][0] = out[p][1] = out[p][2] = 0.0f;
            out[p][3] = 1.0f;
        }
    }
}

}  // namespace

void ClusterShaders::destroy(Gpu& gpu) {
    for (gpu::Shader* shader : {&expand, &cull, &finish}) {
        if (shader->id) gpu.destroy_shader(*shader);
        *shader = {};
    }
    tried = false;
}

bool ClusterPasses::prepare(Gpu& gpu, ClusterShaders& shaders) {
    gpu::Device& device = gpu.device();
    if (!shaders.tried) {
        shaders.tried = true;
        shaders.expand = make_shader(
            device, gpu::generated_shader_desc(device, cluster_cull_cluster_expand_shader_desc), "cluster_expand");
        shaders.cull = make_shader(device, gpu::generated_shader_desc(device, cluster_cull_cluster_cull_shader_desc),
                                   "cluster_cull");
        shaders.finish = make_shader(
            device, gpu::generated_shader_desc(device, cluster_cull_cluster_finish_shader_desc), "cluster_finish");
    }
    for (const gpu::Shader shader : {shaders.expand, shaders.cull, shaders.finish})
        if (!shader.id || device.state(shader) != gpu::ResourceState::Valid || !gpu.compute_pipeline(shader).id)
            return false;
    return true;
}

std::vector<std::uint32_t> share_lists(std::span<const ListWant> wants, std::uint64_t entries) {
    std::uint64_t camera = 0, others = 0;
    for (const ListWant& w : wants) (w.camera ? camera : others) += w.each * w.parts;
    std::uint64_t cameraShare = camera, othersShare = others;
    if (camera + others > entries) {
        cameraShare = std::min(camera, std::max(entries - std::min(others, entries), entries - entries / 4));
        othersShare = entries - cameraShare;
    }
    std::vector<std::uint32_t> out;
    out.reserve(wants.size());
    for (const ListWant& w : wants) {
        const std::uint64_t whole = w.camera ? camera : others, share = w.camera ? cameraShare : othersShare;
        const std::uint64_t each = whole > share ? std::max<std::uint64_t>(w.each * share / whole, 1) : w.each;
        out.push_back(std::uint32_t(each));
    }
    return out;
}

float next_error_scale(float scale, std::span<const ListFill> lists) {
    bool overflowed = false, roomy = true;
    for (const ListFill& l : lists) {
        overflowed = overflowed || l.used > l.capacity;
        roomy = roomy && (!l.bounded || l.used * 4 < l.capacity);
    }
    if (overflowed) return std::min(scale * 1.5f, 16.0f);
    return roomy ? std::max(scale / 1.02f, 1.0f) : scale;
}

bool ClusterPasses::lay_out(Gpu& gpu, std::vector<ClusterCut>& cuts, const ClusterCopy& copy) {
    // What each list would take if every cluster of the source triangles of every instance were chosen, within the caps.
    std::vector<ListWant> listWants, runWants;
    for (ClusterCut& cut : cuts) {
        std::uint64_t leaves = 0;
        for (const ClusterPart& p : cut.model->parts) leaves = std::max<std::uint64_t>(leaves, p.leafClusters);
        cut.listMost = std::max<std::uint64_t>(leaves * cut.instances, 1);
        const std::uint64_t perInstance = (cut.model->clusters + 63u) / 64u + cut.model->levels;
        cut.runsMost = std::max<std::uint64_t>(perInstance * cut.instances, 1);
        listWants.push_back(
            {std::min<std::uint64_t>(cut.listMost, listCap_), std::uint32_t(cut.model->parts.size()), !cut.shadow});
        runWants.push_back({std::min<std::uint64_t>(cut.runsMost, listCap_), 1, !cut.shadow});
    }
    const std::vector<std::uint32_t> listShare = share_lists(listWants, kListEntries);
    const std::vector<std::uint32_t> runShare = share_lists(runWants, kRunEntries);
    std::uint32_t lists = 0, runs = 0, draws = 0, index = 0;
    for (ClusterCut& cut : cuts) {
        cut.listCapacity = listShare[index];
        cut.runsCapacity = runShare[index];
        cut.ctrlBase = index * kCtrlWords;
        cut.listBase = lists;
        cut.runsBase = runs;
        cut.drawsBase = draws;
        cut.dispatchAt = index * 3;
        lists += cut.listCapacity * std::uint32_t(cut.model->parts.size());
        runs += cut.runsCapacity;
        draws += std::uint32_t(cut.model->parts.size()) * 5;
        ++index;
    }
    gpu::BufferUsage plain{};
    plain.storageBuffer = true;
    gpu::BufferUsage copied{};  // tests read the list back
    copied.storageBuffer = true;
    copied.copySrc = true;
    gpu::BufferUsage counted{};
    counted.storageBuffer = true;
    counted.copyDst = true;
    counted.copySrc = true;
    gpu::BufferUsage arguments{};
    arguments.storageBuffer = true;
    arguments.indirect = true;
    gpu::Device& device = gpu.device();
    const std::size_t ctrlBytes = std::size_t(index) * kCtrlWords * 4;
    if (!fit(device, ctrl_, ctrlBytes, counted, "cluster-ctrl") ||
        !fit(device, runs_, std::size_t(runs) * 8, plain, "cluster-runs") ||
        !fit(device, list_, std::size_t(lists) * 8, copied, "cluster-list") ||
        !fit(device, draws_, std::size_t(draws) * 4, arguments, "cluster-draws") ||
        !fit(device, dispatch_, std::size_t(index) * 12, arguments, "cluster-dispatch"))
        return false;
    zero_.assign(std::size_t(index) * kCtrlWords, 0);
    return zero_.empty() || copy(zero_.data(), ctrlBytes, ctrl_.buffer, 0);
}

void ClusterPasses::run(Gpu& gpu, const ClusterShaders& shaders, const std::vector<ClusterCut>& cuts, std::size_t first,
                        std::size_t end, const ClusterCutCamera& camera, const Input& in) {
    if (first >= end) return;
    std::vector<cluster_cull_mc_cut_t> params(end - first);
    for (std::size_t i = first; i < end; ++i) {
        const ClusterCut& cut = cuts[i];
        cluster_cull_mc_cut_t& u = params[i - first];
        u = {};
        frustum_planes(cut.viewProj, camera.depthZeroToOne, u.planes);
        std::memcpy(u.view_proj, cut.viewProj.m, sizeof(u.view_proj));
        std::memcpy(u.eye, cut.eye.data(), sizeof(u.eye));
        u.cam_eye[0] = camera.eye.x;
        u.cam_eye[1] = camera.eye.y;
        u.cam_eye[2] = camera.eye.z;
        u.cam_eye[3] = camera.perspective ? 1.0f : 0.0f;
        u.lod[0] = cut.pixelsPerUnit;
        u.lod[1] = camera.pixelError * errorScale_;
        u.lod[2] = camera.nearDistance;
        u.lod[3] = camera.pixelsPerUnit;
        std::memcpy(u.sphere, cut.sphere.data(), sizeof(u.sphere));
        u.mc_slot_i[0] = int(cut.countWord);
        u.mc_slot_i[1] = int(cut.rowBase);
        u.mc_slot_i[2] = int(cut.runsBase);
        u.mc_slot_i[3] = int(cut.runsCapacity);
        u.mc_lists_i[0] = int(cut.ctrlBase);
        u.mc_lists_i[1] = int(cut.listBase);
        u.mc_lists_i[2] = int(cut.listCapacity);
        u.mc_lists_i[3] = int(cut.model->parts.size());
        u.mc_flags_i[0] = std::bit_cast<std::int32_t>(cut.twoSided);
        u.mc_flags_i[1] = cut.occlude && in.pyramidSize[2] > 0 ? 1 : 0;
        u.mc_flags_i[2] = cut.shadow ? 1 : 0;
        u.mc_outputs_i[1] = int(cut.dispatchAt);
        u.mc_outputs_i[2] = int(cut.drawsBase);
        u.mc_outputs_i[3] = std::bit_cast<std::int32_t>(camera.nearDistance);
        u.pyramid[0] = in.pyramidSize[0];
        u.pyramid[1] = in.pyramidSize[1];
        u.pyramid[2] = in.pyramidSize[2];
        u.depth_size[0] = in.depthSize[0];
        u.depth_size[1] = in.depthSize[1];
    }
    gpu::CommandList& cl = gpu.commands();
    const auto uniforms = [&](std::size_t i, int mode) {
        params[i - first].mc_outputs_i[0] = mode;
        cl.set_uniforms(UB_cluster_cull_mc_cut, gpu::Range{&params[i - first], sizeof(cluster_cull_mc_cut_t)});
    };
    // A pass for each step: what one writes, the next reads.
    cl.begin_compute_pass("cluster-expand");
    cl.set_pipeline(gpu.compute_pipeline(shaders.expand));
    for (std::size_t i = first; i < end; ++i) {
        gpu::Bindings b{};
        b.views[VIEW_cluster_cull_mc_data_buf] = cuts[i].model->view;
        b.views[VIEW_cluster_cull_mc_rows_buf] = in.rows;
        b.views[VIEW_cluster_cull_mc_counts_buf] = in.counts;
        b.views[VIEW_cluster_cull_mc_runs_buf] = runs_.view;
        b.views[VIEW_cluster_cull_mc_ctrl_buf] = ctrl_.view;
        cl.set_bindings(b);
        uniforms(i, 0);
        cl.dispatch(int((cuts[i].instances + 63u) / 64u), 1, 1);
    }
    cl.end_pass();
    const auto finish = [&](const char* label, int mode) {
        cl.begin_compute_pass(label);
        cl.set_pipeline(gpu.compute_pipeline(shaders.finish));
        for (std::size_t i = first; i < end; ++i) {
            gpu::Bindings b{};
            b.views[VIEW_cluster_cull_mc_data_buf] = cuts[i].model->view;
            b.views[VIEW_cluster_cull_mc_counts_buf] = in.counts;
            b.views[VIEW_cluster_cull_mc_ctrl_buf] = ctrl_.view;
            b.views[VIEW_cluster_cull_mc_dispatch_buf] = dispatch_.view;
            b.views[VIEW_cluster_cull_mc_draws_buf] = draws_.view;
            cl.set_bindings(b);
            uniforms(i, mode);
            cl.dispatch(1, 1, 1);
        }
        cl.end_pass();
    };
    finish("cluster-dispatch", 0);
    cl.begin_compute_pass("cluster-cull");
    cl.set_pipeline(gpu.compute_pipeline(shaders.cull));
    for (std::size_t i = first; i < end; ++i) {
        gpu::Bindings b{};
        b.views[VIEW_cluster_cull_mc_data_buf] = cuts[i].model->view;
        b.views[VIEW_cluster_cull_mc_rows_buf] = in.rows;
        b.views[VIEW_cluster_cull_mc_runs_buf] = runs_.view;
        b.views[VIEW_cluster_cull_mc_ctrl_buf] = ctrl_.view;
        b.views[VIEW_cluster_cull_mc_list_buf] = list_.view;
        b.views[VIEW_cluster_cull_mc_pyramid_buf] = in.pyramid;
        cl.set_bindings(b);
        uniforms(i, 0);
        cl.dispatch_indirect(dispatch_.buffer, std::size_t(cuts[i].dispatchAt) * 4);
    }
    cl.end_pass();
    finish("cluster-draws", 1);
    gpu.note_work();
}

void ClusterPasses::read_back(Gpu& gpu, const std::vector<ClusterCut>& cuts, std::uint32_t mainView) {
    gpu::Device& device = gpu.device();
    std::vector<std::uint8_t> bytes;
    if (reading_ && device.poll_buffer_read(ticket_, bytes, false)) {
        device.release_buffer_read(ticket_);
        reading_ = false;
        ClusterCounts c;
        std::vector<ListFill> fills;
        for (std::size_t i = 0; i < read_.size(); ++i) {
            const Read& r = read_[i];
            std::array<std::uint32_t, kCtrlWords> w{};
            if ((i + 1) * sizeof(w) > bytes.size()) break;
            std::memcpy(w.data(), bytes.data() + i * sizeof(w), sizeof(w));
            const bool main = r.view == readMainView_;
            fills.push_back({w[0], r.runsCapacity, r.runsCapacity < r.runsMost});
            if (main) {
                c.tested += w[1];
                c.triangles += w[2];
            }
            for (std::uint32_t p = 0; p < r.parts; ++p) {
                const std::uint32_t chosen = w[4 + p];
                if (chosen > r.listCapacity) {
                    ++c.fallbacks;
                    if (main) {
                        c.drawn += std::uint64_t(r.roots[p]) * r.instances;
                        c.triangles += std::uint64_t(r.roots[p]) * r.instances * 128u;
                    }
                } else if (main) {
                    c.drawn += chosen;
                }
                fills.push_back({chosen, r.listCapacity, r.listCapacity < r.listMost});
            }
        }
        counts_ = c;
        errorScale_ = next_error_scale(errorScale_, fills);
    }
    if (reading_ || cuts.empty() || !device.async_read_supported()) return;
    auto ticket = device.request_buffer_read(ctrl_.buffer, 0, cuts.size() * kCtrlWords * 4);
    if (!ticket) return;
    ticket_ = ticket.value();
    reading_ = true;
    readMainView_ = mainView;
    read_.clear();
    for (const ClusterCut& cut : cuts) {
        Read r{};
        r.view = cut.view;
        r.instances = cut.instances;
        r.listCapacity = cut.listCapacity;
        r.listMost = cut.listMost;
        r.runsCapacity = cut.runsCapacity;
        r.runsMost = cut.runsMost;
        r.parts = std::uint32_t(cut.model->parts.size());
        for (std::uint32_t p = 0; p < r.parts; ++p) r.roots[p] = cut.model->parts[p].rootsCount;
        read_.push_back(r);
    }
}

void ClusterPasses::destroy(Gpu& gpu) {
    gpu::Device& device = gpu.device();
    if (reading_) device.release_buffer_read(ticket_);
    reading_ = false;
    for (Store* s : {&ctrl_, &runs_, &list_, &draws_, &dispatch_}) {
        if (s->view.id) device.destroy_view(s->view);
        if (s->buffer.id) device.destroy_buffer(s->buffer);
        *s = {};
    }
}

std::size_t ClusterPasses::bytes() const {
    return ctrl_.bytes + runs_.bytes + list_.bytes + draws_.bytes + dispatch_.bytes;
}

// ---------------------------------------------------------------- the draws

// The highest binding of the cluster programs is what kClusterGlBindings says (render_features.h).
static_assert(VIEW_mesh_cluster_fa_mc_prev_buf < kClusterGlBindings);
static_assert(VIEW_cluster_cull_mc_draws_buf < kClusterStorageBuffers);

void bind_cluster(Gpu& gpu, gpu::Bindings& b, const GpuClusterDraw& d, bool prevs) {
    for (gpu::Buffer& buffer : b.vertexBuffers) buffer = {};
    for (int& offset : b.vertexBufferOffsets) offset = 0;
    b.indexBuffer = gpu.cluster_indices();
    b.indexBufferOffset = 0;
    b.views[VIEW_mesh_cluster_fa_mc_data_buf] = d.data;
    b.views[VIEW_mesh_cluster_fa_mc_list_buf] = d.list;
    b.views[VIEW_mesh_cluster_fa_mc_rows_buf] = d.rows;
    b.views[VIEW_mesh_cluster_fa_mc_ctrl_buf] = d.ctrl;
    if (prevs) b.views[VIEW_mesh_cluster_fa_mc_prev_buf] = d.prevs;
}

void apply_cluster(gpu::CommandList& list, const GpuClusterDraw& d, int colours) {
    mesh_cluster_fa_mc_draw_t u{};
    for (int k = 0; k < 4; ++k) {
        u.fa_mc_ai[k] = d.a[k];
        u.fa_mc_bi[k] = d.b[k];
    }
    u.fa_mc_bi[3] = colours;
    list.set_uniforms(UB_mesh_cluster_fa_mc_draw, gpu::Range{&u, sizeof u});
}

}  // namespace fa::render
