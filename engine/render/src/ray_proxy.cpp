#include "ray_proxy.h"

#include "cluster_pages.h"
#include "cluster_store.h"
#include "render_internal.h"

#include "fa/core/log.h"
#include "fa/scene/mesh_cluster_model.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <limits>
#include <utility>

namespace fa::render {
namespace {

// The errors between which a cluster is in the cut: from its own, up to (not including) its replacement's.
std::pair<float, float> cut_range(const clusters::FileInfo& info, const clusters::Cluster& c) {
    const float own = c.group >= 0 ? info.groups[std::size_t(c.group)].error : 0.0f;
    const float replaced =
        c.parent >= 0 ? info.groups[std::size_t(c.parent)].error : std::numeric_limits<float>::infinity();
    return {own, replaced};
}

// The cut's clusters as one list of vertices and indices per part of the file.
struct CutPart {
    std::vector<MeshVertex> vertices;
    std::vector<std::uint32_t> indices;
};

bool read_cut(const ClusterTables& tables, float error, std::vector<CutPart>& out, std::string& why) {
    const clusters::FileInfo& info = *tables.info;
    const clusters::Reader read = [&](std::uint64_t offset, std::uint64_t n) {
        return fs::read_range(tables.file, offset, n);
    };
    std::vector<std::vector<std::uint32_t>> byPage(info.pages.size());
    for (const std::uint32_t c : ray_cut(info, error))
        if (info.slots[c].page < byPage.size()) byPage[info.slots[c].page].push_back(c);
    out.assign(info.parts.size(), {});
    for (std::uint32_t page = 0; page < byPage.size(); ++page) {
        if (byPage[page].empty()) continue;
        const auto bytes = clusters::read_cluster_page(read, info, page, tables.file);
        if (!bytes) {
            why = bytes.error().message;
            return false;
        }
        for (const std::uint32_t c : byPage[page]) {
            const auto made = clusters::decode_cluster(info, *bytes, c);
            if (!made) {
                why = made.error().message;
                return false;
            }
            const clusters::DecodedCluster& d = *made;
            if (d.part >= out.size()) continue;
            CutPart& part = out[d.part];
            const std::uint32_t base = std::uint32_t(part.vertices.size());
            for (std::size_t i = 0; i < d.positions.size(); ++i) {
                MeshVertex v{};
                v.px = d.positions[i].x, v.py = d.positions[i].y, v.pz = d.positions[i].z;
                v.nx = d.normals[i].x, v.ny = d.normals[i].y, v.nz = d.normals[i].z;
                if (i < d.uv0.size()) v.u = d.uv0[i].x, v.v = d.uv0[i].y;
                if (i < d.tangents.size())
                    v.tx = d.tangents[i].x, v.ty = d.tangents[i].y, v.tz = d.tangents[i].z, v.tw = d.tangents[i].w;
                if (i < d.colors.size()) v.color = d.colors[i];
                part.vertices.push_back(v);
            }
            for (const std::uint8_t index : d.triangles) part.indices.push_back(base + index);
        }
    }
    return true;
}

}  // namespace

float ray_cut_error(const clusters::FileInfo& info, std::uint64_t budget, float maxError) {
    std::vector<std::pair<float, std::int64_t>> steps;  // the triangles the cut gains or loses as the error reaches one
    steps.reserve(info.clusters.size() * 2);
    for (const clusters::Cluster& c : info.clusters) {
        const auto [own, replaced] = cut_range(info, c);
        if (!(own < replaced)) continue;
        steps.emplace_back(own, std::int64_t(c.triangleCount));
        if (std::isfinite(replaced)) steps.emplace_back(replaced, -std::int64_t(c.triangleCount));
    }
    std::sort(steps.begin(), steps.end());
    std::int64_t triangles = 0;
    for (std::size_t i = 0; i < steps.size();) {
        const float error = steps[i].first;
        if (!(error < maxError)) break;
        for (; i < steps.size() && steps[i].first == error; ++i) triangles += steps[i].second;
        if (triangles <= std::int64_t(budget)) return error;
    }
    return maxError;
}

std::vector<std::uint32_t> ray_cut(const clusters::FileInfo& info, float error) {
    std::vector<std::uint32_t> out;
    for (std::size_t i = 0; i < info.clusters.size(); ++i) {
        const auto [own, replaced] = cut_range(info, info.clusters[i]);
        if (own <= error && replaced > error) out.push_back(std::uint32_t(i));
    }
    return out;
}

RayProxies::RayProxies() = default;
RayProxies::~RayProxies() = default;

// What a source mesh is when a job is asked for its cut, and what the job makes of it. The job owns it too, and writes
// nothing else, so an entry can be dropped while it runs.
struct RayProxyWork {
    // In.
    std::string key;
    ImportLimits limits;
    float share = 1.0f;
    std::vector<int> materials;  // the glTF material of each part of the source
    // Out. No cut (error 0, no parts): the source is traced whole.
    std::vector<RayPartData> parts;  // one per part of the source; empty where its material went to another part
    float error = 0.0f;
    std::uint64_t triangles = 0, sourceTriangles = 0;
    std::string file;  // set with `fileTime` when the file is to be watched
    std::int64_t fileTime = -1;
    std::string why;  // worth a warning
};

namespace {

void make_proxy(RayProxyWork& w) {
    const ClusterTables tables = load_cluster_tables(w.key, w.limits);
    // Whatever goes wrong with the file, another one is taken up.
    const auto whole = [&](std::string why) {
        w.why = std::move(why);
        w.file = tables.file.empty() ? clusters::cache_path(w.key) : tables.file;
        w.fileTime = tables.file.empty() ? fs::modified_time(w.file) : tables.fileTime;
    };
    if (!tables.why.empty() || !tables.info) return whole({});  // the raster path says why the model has no clusters
    const clusters::FileInfo& info = *tables.info;
    const std::uint64_t source = info.sourceTriangles;
    const std::uint64_t budget =
        std::max(kRayProxyFloorTriangles, std::uint64_t(std::ceil(double(source) * double(w.share))));
    if (source <= budget) return;

    const float error = ray_cut_error(info, budget, kRayProxyMaxError);
    std::vector<CutPart> cut;
    std::string why;
    if (!read_cut(tables, error, cut, why))
        return whole(std::format("its cluster file could not be read: {} {}", why, clusters::kImportAgain));

    // Each part of the file is a material of the model, and goes to the first part of the mesh that has it. The other
    // parts of that material are left empty.
    std::vector<char> used(cut.size(), 0);
    std::vector<RayPartData> parts(w.materials.size());
    std::uint64_t triangles = 0;
    for (std::size_t s = 0; s < w.materials.size(); ++s)
        for (std::size_t p = 0; p < cut.size(); ++p) {
            if (used[p] || info.parts[p].material != w.materials[s] || cut[p].indices.empty()) continue;
            used[p] = 1;
            parts[s].vertices = std::move(cut[p].vertices);
            parts[s].indices = std::move(cut[p].indices);
            parts[s].vertices.shrink_to_fit();
            parts[s].indices.shrink_to_fit();
            prepare_ray_part(parts[s]);
            triangles += parts[s].indices.size() / 3;
            break;
        }
    // A material the file has and no part of the mesh: the two do not belong together.
    for (std::size_t p = 0; p < cut.size(); ++p)
        if (!used[p] && !cut[p].indices.empty()) return whole({});
    w.parts = std::move(parts);
    w.error = error;
    w.triangles = triangles;
    w.sourceTriangles = source;
}

}  // namespace

const RayProxies::Proxy* RayProxies::held(const MeshAsset& mesh) const {
    const auto it = entries_.find(&mesh);
    return it != entries_.end() && it->second.version == mesh.geometryVersion ? &it->second : nullptr;
}

const RayProxies::Proxy& RayProxies::ask(const MeshAsset& mesh, const ImportLimits& limits) {
    Proxy& e = entries_[&mesh];
    e = Proxy{};
    e.source = &mesh;
    e.version = mesh.geometryVersion;
    std::erase(queue_, &mesh);
    if (mesh.hasWind || !may_have_clusters(mesh)) return e;
    for (const SubMesh& p : mesh.parts)
        if (p.skinVb.id || p.morph) return e;

    e.work = std::make_shared<RayProxyWork>();
    e.work->key = mesh.key;
    e.work->limits = limits;
    e.work->share = share_;
    for (const SubMesh& p : mesh.parts) e.work->materials.push_back(p.gltfMaterial);
    queue_.push_back(&mesh);
    e.job = jobs::submit("ray-proxy", [w = e.work] { make_proxy(*w); });
    return e;
}

std::size_t RayProxies::adopt(gpu::Device& device, Proxy& e) {
    const std::shared_ptr<RayProxyWork> w = std::move(e.work);
    e.job = {};
    e.file = std::move(w->file);
    e.fileTime = w->fileTime;
    const MeshAsset& mesh = *e.source;
    if (!w->why.empty()) FA_WARN("render", "Ray tracing: '{}' is traced whole, {}", mesh.key, w->why);
    if (w->parts.empty() || w->parts.size() != mesh.parts.size()) return 0;

    // A mesh like the source, whose parts hold the cut.
    auto proxy = std::make_unique<MeshAsset>();
    proxy->key = mesh.key;
    proxy->bmin = mesh.bmin;
    proxy->bmax = mesh.bmax;
    proxy->geometryVersion = mesh.geometryVersion;
    std::size_t bytes = 0;
    for (std::size_t i = 0; i < mesh.parts.size(); ++i) {
        const SubMesh& from = mesh.parts[i];
        const RayPartData& data = w->parts[i];
        SubMesh part;
        if (!data.indices.empty()) {
            const std::string label = std::format("rays:{}#{}", mesh.key, i);
            part = upload_ray_part(device, data, label.c_str());
            bytes += data.vertices.size() * sizeof(MeshVertex) + data.indices.size() * sizeof(std::uint32_t);
        }
        // What a ray hit reads of the part.
        part.materialName = from.materialName;
        part.gltfMaterial = from.gltfMaterial;
        part.baseColor = from.baseColor;
        part.texture = from.texture;
        part.normalTex = from.normalTex;
        part.mrTex = from.mrTex;
        part.occlusionTex = from.occlusionTex;
        part.emissiveTex = from.emissiveTex;
        part.normalScale = from.normalScale;
        part.occlusionStrength = from.occlusionStrength;
        part.layers = from.layers;
        part.layersPacked = from.layersPacked;
        part.hasPbr = from.hasPbr;
        part.metallic = from.metallic;
        part.roughness = from.roughness;
        part.emissiveFactor = from.emissiveFactor;
        part.doubleSided = from.doubleSided;
        part.blended = from.blended;
        part.alphaClip = from.alphaClip;
        part.alphaCutoff = from.alphaCutoff;
        part.hasUv = from.hasUv;
        part.uvDensity = from.uvDensity;
        proxy->parts.push_back(std::move(part));
    }
    e.error = w->error;
    e.triangles = w->triangles;
    e.sourceTriangles = w->sourceTriangles;
    e.mesh = std::move(proxy);
    return bytes;
}

void RayProxies::update(gpu::Device& device) {
    std::size_t bytes = 0, done = 0;
    for (; done < queue_.size() && bytes < kRayProxyUploadBytes; ++done) {
        Proxy& e = entries_.at(queue_[done]);
        if (!e.job.done()) break;  // in order: the ones behind it wait their turn
        if (e.version == e.source->geometryVersion)
            bytes += adopt(device, e);
        else
            entries_.erase(queue_[done]);  // loaded again meanwhile: asked for anew when it is next traced
    }
    queue_.erase(queue_.begin(), queue_.begin() + std::ptrdiff_t(done));
    if (++updates_ % kRayProxyWatchFrames != 0) return;
    std::erase_if(entries_, [](const auto& entry) {
        const Proxy& e = entry.second;
        return !e.pending() && !e.file.empty() && fs::modified_time(e.file) != e.fileTime;
    });
}

void RayProxies::wait() const {
    for (const MeshAsset* source : queue_) (void)jobs::wait(entries_.at(source).job);
}

std::unique_ptr<MeshAsset> RayProxies::take(const MeshAsset* source) {
    const auto it = entries_.find(source);
    if (it == entries_.end()) return nullptr;
    std::unique_ptr<MeshAsset> mesh = std::move(it->second.mesh);
    entries_.erase(it);
    std::erase(queue_, source);
    return mesh;
}

std::vector<const MeshAsset*> RayProxies::sources() const {
    std::vector<const MeshAsset*> out;
    for (const auto& [mesh, e] : entries_) out.push_back(mesh);
    return out;
}

void RayProxies::totals(std::uint64_t& triangles, std::uint64_t& sourceTriangles) const {
    triangles = sourceTriangles = 0;
    for (const auto& [mesh, e] : entries_) {  // a sum: in any order
        triangles += e.triangles;
        sourceTriangles += e.sourceTriangles;
    }
}

void RayProxies::destroy(gpu::Device& device, MeshAsset& mesh) {
    for (SubMesh& p : mesh.parts) {
        if (p.vb.id) device.destroy_buffer(p.vb);
        if (p.ib.id) device.destroy_buffer(p.ib);
        p.vb = {};
        p.ib = {};
    }
}

void RayProxies::destroy_all(gpu::Device& device) {
    for (auto& [mesh, e] : entries_)
        if (e.mesh) destroy(device, *e.mesh);
    entries_.clear();
    queue_.clear();
}

}  // namespace fa::render
