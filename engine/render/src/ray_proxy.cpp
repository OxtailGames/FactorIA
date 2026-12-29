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

const RayProxies::Proxy* RayProxies::held(const MeshAsset& mesh) const {
    const auto it = entries_.find(&mesh);
    return it != entries_.end() && it->second.version == mesh.geometryVersion ? &it->second : nullptr;
}

const RayProxies::Proxy& RayProxies::make(gpu::Device& device, const MeshAsset& mesh, const ImportLimits& limits) {
    Proxy& e = entries_[&mesh];
    e = Proxy{};
    e.source = &mesh;
    e.version = mesh.geometryVersion;
    if (mesh.hasWind || !may_have_clusters(mesh)) return e;
    for (const SubMesh& p : mesh.parts)
        if (p.skinVb.id || p.morph) return e;

    const ClusterTables tables = load_cluster_tables(mesh.key, limits);
    if (!tables.why.empty() || !tables.info) return e;  // the raster path says why the model has no clusters
    const clusters::FileInfo& info = *tables.info;
    const std::uint64_t source = info.sourceTriangles;
    const std::uint64_t budget =
        std::max(kRayProxyFloorTriangles, std::uint64_t(std::ceil(double(source) * double(share_))));
    if (source <= budget) return e;

    const float error = ray_cut_error(info, budget, kRayProxyMaxError);
    std::vector<CutPart> cut;
    std::string why;
    if (!read_cut(tables, error, cut, why)) {
        FA_WARN("render", "Ray tracing: '{}' is traced whole, its cluster file could not be read: {} {}", mesh.key, why,
                clusters::kImportAgain);
        return e;
    }

    // A mesh like the source, whose parts hold the cut: each part of the file is a material of the model, and goes to the
    // first part of the mesh that has it. The other parts of that material are left empty.
    auto proxy = std::make_unique<MeshAsset>();
    proxy->key = mesh.key;
    proxy->bmin = mesh.bmin;
    proxy->bmax = mesh.bmax;
    proxy->geometryVersion = mesh.geometryVersion;
    std::vector<char> used(cut.size(), 0);
    std::uint64_t triangles = 0;
    for (const SubMesh& from : mesh.parts) {
        SubMesh part;
        for (std::size_t p = 0; p < cut.size(); ++p) {
            if (used[p] || info.parts[p].material != from.gltfMaterial || cut[p].indices.empty()) continue;
            used[p] = 1;
            const std::string label = std::format("rays:{}#{}", mesh.key, proxy->parts.size());
            part = upload_ray_part(device, cut[p].vertices, cut[p].indices, label.c_str());
            triangles += cut[p].indices.size() / 3;
            break;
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
    // A material the file has and no part of the mesh: the two do not belong together.
    for (std::size_t p = 0; p < cut.size(); ++p)
        if (!used[p] && !cut[p].indices.empty()) {
            destroy(device, *proxy);
            return e;
        }
    e.error = error;
    e.triangles = triangles;
    e.sourceTriangles = source;
    e.mesh = std::move(proxy);
    return e;
}

std::unique_ptr<MeshAsset> RayProxies::take(const MeshAsset* source) {
    const auto it = entries_.find(source);
    if (it == entries_.end()) return nullptr;
    std::unique_ptr<MeshAsset> mesh = std::move(it->second.mesh);
    entries_.erase(it);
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
}

}  // namespace fa::render
