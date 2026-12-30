#include "fa/scene/mesh_store.h"

#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstring>
#include <format>
#include <set>

#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "mesh_attributes.h"

namespace fa {

namespace {

Error field_error(const char* field, const std::string& what, const std::string& fix) {
    return make_error(std::format("mesh {}: {}", field, what), fix);
}

bool finite_all(const std::vector<float>& v, std::size_t& badAt) {
    for (std::size_t i = 0; i < v.size(); ++i)
        if (!std::isfinite(v[i])) {
            badAt = i;
            return false;
        }
    return true;
}

}  // namespace

namespace mesh_attributes {

// Area-weighted smooth normals: vertices shared by several triangles (through the indices) average them. A hard edge
// needs duplicated vertices.
void compute_normals(const std::vector<float>& pos, const std::vector<std::uint32_t>& idx, std::vector<float>& out) {
    const std::size_t n = pos.size() / 3;
    std::vector<Vec3> acc(n);
    auto P = [&](std::uint32_t i) { return Vec3{pos[i * 3], pos[i * 3 + 1], pos[i * 3 + 2]}; };
    for (std::size_t i = 0; i + 2 < idx.size(); i += 3) {
        const Vec3 a = P(idx[i]), b = P(idx[i + 1]), c = P(idx[i + 2]);
        const Vec3 f = cross(b - a, c - a);
        for (std::size_t k = 0; k < 3; ++k) acc[idx[i + k]] = acc[idx[i + k]] + f;
    }
    out.resize(n * 3);
    for (std::size_t i = 0; i < n; ++i) {
        Vec3 v = normalize(acc[i]);
        if (length_sq(v) < 0.5f) v = {0, 1, 0};
        out[i * 3] = v.x;
        out[i * 3 + 1] = v.y;
        out[i * 3 + 2] = v.z;
    }
}

// The renderer's rule for glTF files without tangents (assets.cpp, generate_tangents): tangent = direction of growing u,
// bitangent = direction of growing v with v up, handedness w from cross(normal, tangent) . bitangent.
void compute_tangents(const std::vector<float>& pos, const std::vector<float>& nrm, const std::vector<float>& uv,
                      const std::vector<std::uint32_t>& idx, std::vector<float>& out) {
    const std::size_t n = pos.size() / 3;
    std::vector<Vec3> tangent(n), bit(n);
    auto P = [&](std::uint32_t i) { return Vec3{pos[i * 3], pos[i * 3 + 1], pos[i * 3 + 2]}; };
    for (std::size_t i = 0; i + 2 < idx.size(); i += 3) {
        const std::uint32_t ia = idx[i], ib = idx[i + 1], ic = idx[i + 2];
        const Vec3 e1 = P(ib) - P(ia), e2 = P(ic) - P(ia);
        const float du1 = uv[ib * 2] - uv[ia * 2], du2 = uv[ic * 2] - uv[ia * 2];
        const float dv1 = uv[ia * 2 + 1] - uv[ib * 2 + 1], dv2 = uv[ia * 2 + 1] - uv[ic * 2 + 1];  // v up
        const float det = du1 * dv2 - du2 * dv1;
        if (std::fabs(det) < 1e-12f) continue;
        const float r = 1.0f / det;
        const Vec3 t = (e1 * dv2 - e2 * dv1) * r;
        const Vec3 bt = (e2 * du1 - e1 * du2) * r;
        for (std::uint32_t k : {ia, ib, ic}) {
            tangent[k] = tangent[k] + t;
            bit[k] = bit[k] + bt;
        }
    }
    out.resize(n * 4);
    for (std::size_t i = 0; i < n; ++i) {
        const Vec3 nv = normalize(Vec3{nrm[i * 3], nrm[i * 3 + 1], nrm[i * 3 + 2]});
        const float tl = length(tangent[i]);
        Vec3 t = tl > 0.0f ? tangent[i] / tl : Vec3{};
        t = t - nv * dot(nv, t);
        if (length(t) < 1e-3f) t = std::fabs(nv.y) < 0.9f ? cross(Vec3{0, 1, 0}, nv) : cross(Vec3{1, 0, 0}, nv);
        t = normalize(t);
        out[i * 4] = t.x;
        out[i * 4 + 1] = t.y;
        out[i * 4 + 2] = t.z;
        out[i * 4 + 3] = dot(cross(nv, t), bit[i]) < 0.0f ? -1.0f : 1.0f;
    }
}

}  // namespace mesh_attributes

namespace {

using mesh_attributes::compute_normals;
using mesh_attributes::compute_tangents;

}  // namespace

Result<MeshData> build_mesh_data(const MeshInput& in, const MeshData* base) {
    MeshData d;
    std::size_t bad = 0;

    // ---- positions
    d.positions = !in.positions.empty() ? in.positions : (base ? base->positions : std::vector<float>{});
    if (d.positions.empty())
        return field_error("positions", "is empty",
                           "Pass `positions` as a flat list [x, y, z, x, y, z, ...] (or a list of [x, y, z]), three "
                           "numbers per vertex.");
    if (d.positions.size() % 3 != 0)
        return field_error("positions", std::format("has {} numbers, which is not a multiple of 3", d.positions.size()),
                           "Give three numbers (x, y, z) per vertex.");
    if (!finite_all(d.positions, bad))
        return field_error(
            "positions", std::format("number {} (vertex {}, axis {}) is NaN or infinite", bad, bad / 3, "xyz"[bad % 3]),
            "Check the arithmetic that produced it (a division by zero, an uninitialised value).");
    const std::size_t n = d.positions.size() / 3;
    if (n > kMaxProceduralVertices)
        return field_error("positions",
                           std::format("{} vertices exceed the limit of {} per mesh", n, kMaxProceduralVertices),
                           "Split the mesh in several meshes (several entities), or use fewer vertices.");

    auto check_count = [&](const char* name, const std::vector<float>& v, std::initializer_list<std::size_t> per,
                           bool kept) -> std::optional<Error> {
        if (v.empty()) return std::nullopt;
        for (std::size_t p : per)
            if (v.size() == n * p) return std::nullopt;
        std::string expect;
        for (std::size_t p : per) expect += (expect.empty() ? "" : " or ") + std::to_string(n * p);
        return field_error(name,
                           std::format("has {} numbers but the mesh has {} vertices (expected {}{})", v.size(), n,
                                       expect, kept ? "; these values are kept from the mesh's previous data" : ""),
                           kept ? std::string("Pass `") + name +
                                      "` again with the new vertex count, or keep the vertex count."
                                : std::string("Give one entry per vertex, in the order of `positions`."));
    };

    // ---- uvs, colors (kept from the base when not given)
    const bool uvKept = in.uvs.empty() && base && base->hasUvs;
    d.uvs = !in.uvs.empty() ? in.uvs : (uvKept ? base->uvs : std::vector<float>{});
    d.hasUvs = !d.uvs.empty();
    if (auto e = check_count("uvs", d.uvs, {2}, uvKept)) return *e;
    if (d.uvs.empty()) d.uvs.assign(n * 2, 0.0f);
    if (!finite_all(d.uvs, bad))
        return field_error("uvs", std::format("number {} is NaN or infinite", bad),
                           "Check the arithmetic that produced it.");
    d.uvs1 = !in.uvs1.empty() ? in.uvs1 : (base && base->uvs1.size() == n * 2 ? base->uvs1 : std::vector<float>{});
    if (auto e = check_count("uvs1", d.uvs1, {2}, false)) return *e;
    if (!finite_all(d.uvs1, bad))
        return field_error("uvs1", std::format("number {} is NaN or infinite", bad),
                           "Check the arithmetic that produced it.");

    const bool colKept = in.colors.empty() && base && !base->colors.empty();
    std::vector<float> colors = !in.colors.empty() ? in.colors : (base ? base->colors : std::vector<float>{});
    if (auto e = check_count("colors", colors, {3, 4}, colKept)) return *e;
    if (!colors.empty() && !finite_all(colors, bad))
        return field_error("colors", std::format("number {} is NaN or infinite", bad),
                           "Check the arithmetic that produced it.");
    if (colors.size() == n * 3 && n > 0 && !(colKept)) {  // rgb -> rgba
        std::vector<float> rgba(n * 4);
        for (std::size_t i = 0; i < n; ++i) {
            rgba[i * 4] = colors[i * 3];
            rgba[i * 4 + 1] = colors[i * 3 + 1];
            rgba[i * 4 + 2] = colors[i * 3 + 2];
            rgba[i * 4 + 3] = 1.0f;
        }
        colors = std::move(rgba);
    }
    d.colors = std::move(colors);

    const bool windKept = in.windData.empty() && base && !base->windData.empty();
    d.windData = !in.windData.empty() ? in.windData : (base ? base->windData : std::vector<float>{});
    if (auto e = check_count("windData", d.windData, {4}, windKept)) return *e;
    if (!d.windData.empty() && !finite_all(d.windData, bad))
        return field_error("windData", std::format("number {} is NaN or infinite", bad),
                           "Check the arithmetic that produced it.");

    // ---- indices
    if (!in.indices.empty() || in.hasIndices)
        d.indices = in.indices;
    else if (base)
        d.indices = base->indices;
    else {
        d.indices.resize(n);
        for (std::size_t i = 0; i < n; ++i) d.indices[i] = std::uint32_t(i);
    }
    if (d.indices.empty())
        return field_error("indices", "is empty",
                           "List the triangles as vertex numbers, three per triangle: [0, 1, 2, 0, 2, 3]. Leave "
                           "`indices` out for a triangle soup (vertices 0,1,2 are the first triangle).");
    if (d.indices.size() % 3 != 0)
        return field_error("indices", std::format("has {} entries, which is not a multiple of 3", d.indices.size()),
                           "Each triangle needs exactly three vertex numbers.");
    if (d.indices.size() > kMaxProceduralIndices)
        return field_error(
            "indices",
            std::format("{} indices exceed the limit of {} per mesh", d.indices.size(), kMaxProceduralIndices),
            "Split the mesh in several meshes.");
    for (std::size_t i = 0; i < d.indices.size(); ++i)
        if (d.indices[i] >= n)
            return field_error("indices",
                               std::format("entry {} (triangle {}) is {} but the mesh has {} vertices (valid: 0..{})",
                                           i, i / 3, d.indices[i], n, n - 1),
                               "Every index must be a vertex number of `positions`; check the vertex count of this "
                               "call, or pass `positions` too.");

    // ---- submeshes
    const std::uint32_t total = std::uint32_t(d.indices.size());
    if (!in.submeshes.empty())
        d.submeshes = in.submeshes;
    else if (base && base->submeshes.size() == 1 && in.indices.empty() && !in.hasIndices &&
             base->indices.size() == d.indices.size())
        d.submeshes = base->submeshes;
    else if (base && base->submeshes.size() ==
                         1) {  // a new index list and one submesh before: it keeps its material and covers the new list
        d.submeshes = base->submeshes;
        d.submeshes[0].start = 0;
        d.submeshes[0].count = total;
    } else if (base && base->submeshes.size() > 1 && (in.hasIndices || !in.indices.empty()))
        return field_error("submeshes",
                           std::format("the mesh has {} submeshes but this call changes `indices` without `submeshes`, "
                                       "so their ranges may no longer fit",
                                       base->submeshes.size()),
                           "Pass `submeshes` ([{material, start, count}], start and count in indices) together with "
                           "the new `indices`.");
    else if (base)
        d.submeshes = base->submeshes;
    else
        d.submeshes.push_back(MeshSubmesh{{}, 0, total});
    for (std::size_t s = 0; s < d.submeshes.size(); ++s) {
        MeshSubmesh& sm = d.submeshes[s];
        if (sm.count == kSubmeshToEnd && sm.start <= total)
            sm.count = total - sm.start;  // "the rest of the index list"
        const std::string at = std::format("submeshes[{}]", s);
        if (sm.count == 0)
            return field_error(at.c_str(), "has count 0",
                               "A submesh draws at least one triangle: count is a number of indices, a multiple of 3.");
        if (sm.start % 3 != 0 || sm.count % 3 != 0)
            return field_error(
                at.c_str(),
                std::format("start {} and count {} must be multiples of 3 (they count indices, three per triangle)",
                            sm.start, sm.count),
                "Use start = 3 * firstTriangle and count = 3 * triangleCount.");
        if (std::uint64_t(sm.start) + sm.count > total)
            return field_error(at.c_str(),
                               std::format("range {}..{} ends beyond the {} indices of the mesh", sm.start,
                                           std::uint64_t(sm.start) + sm.count, total),
                               "start + count must not exceed the length of `indices`.");
        const MeshMaterial& m = sm.material;
        if (!std::isfinite(m.color.r + m.color.g + m.color.b + m.color.a))
            return field_error(at.c_str(), "material color is NaN or infinite",
                               "Give the color as [r, g, b, a] numbers in 0..1.");
        if ((m.metallic && !std::isfinite(*m.metallic)) || (m.roughness && !std::isfinite(*m.roughness)))
            return field_error(at.c_str(), "material metallic or roughness is NaN or infinite",
                               "Give numbers in 0..1.");
    }

    // ---- normals, tangents
    if (!in.normals.empty()) {
        d.normals = in.normals;
        if (auto e = check_count("normals", d.normals, {3}, false)) return *e;
        if (!finite_all(d.normals, bad))
            return field_error("normals", std::format("number {} is NaN or infinite", bad),
                               "Check the arithmetic that produced it.");
        for (std::size_t i = 0; i < n; ++i) {
            Vec3 v = normalize(Vec3{d.normals[i * 3], d.normals[i * 3 + 1], d.normals[i * 3 + 2]});
            if (length_sq(v) < 0.5f) v = {0, 1, 0};
            d.normals[i * 3] = v.x;
            d.normals[i * 3 + 1] = v.y;
            d.normals[i * 3 + 2] = v.z;
        }
    } else {
        compute_normals(d.positions, d.indices, d.normals);
    }
    if (!in.tangents.empty()) {
        if (auto e = check_count("tangents", in.tangents, {3, 4}, false)) return *e;
        if (!finite_all(in.tangents, bad))
            return field_error("tangents", std::format("number {} is NaN or infinite", bad),
                               "Check the arithmetic that produced it.");
        const std::size_t per = in.tangents.size() / n;
        d.tangents.resize(n * 4);
        for (std::size_t i = 0; i < n; ++i) {
            d.tangents[i * 4] = in.tangents[i * per];
            d.tangents[i * 4 + 1] = in.tangents[i * per + 1];
            d.tangents[i * 4 + 2] = in.tangents[i * per + 2];
            d.tangents[i * 4 + 3] = per == 4 && in.tangents[i * 4 + 3] < 0.0f ? -1.0f : 1.0f;
        }
    } else {
        compute_tangents(d.positions, d.normals, d.uvs, d.indices, d.tangents);
    }

    // ---- bounds
    d.bmin = d.bmax = {d.positions[0], d.positions[1], d.positions[2]};
    for (std::size_t i = 1; i < n; ++i) {
        const Vec3 p{d.positions[i * 3], d.positions[i * 3 + 1], d.positions[i * 3 + 2]};
        d.bmin = min(d.bmin, p);
        d.bmax = max(d.bmax, p);
    }
    return d;
}

// ---------------------------------------------------------------------------------------------------- MeshStore

MeshStore::MeshStore() {
    static std::atomic<std::uint64_t> counter{0};
    serial_ = ++counter;
}

bool MeshStore::is_id(std::string_view s) {
    if (s.size() <= 5 || s.substr(0, 5) != "mesh:") return false;
    return std::all_of(s.begin() + 5, s.end(), [](char c) { return c >= '0' && c <= '9'; });
}

Result<std::string> MeshStore::create(const MeshInput& in) {
    if (entries_.size() >= kMaxProceduralMeshes)
        return make_error(std::format("cannot create another procedural mesh: {} are alive in this scene (the limit)",
                                      entries_.size()),
                          "Destroy the ones you no longer use with mesh.destroy(id), or update an existing mesh "
                          "instead of making a new one.");
    auto data = build_mesh_data(in, nullptr);
    if (!data) return data.error();
    if (auto over = over_budget(data->vertex_count(), data->indices.size(), 0, 0)) return *over;
    totalVertices_ += data->vertex_count();
    totalIndices_ += data->indices.size();
    auto e = std::make_unique<Entry>();
    e->id = "mesh:" + std::to_string(next_++);
    e->version = versionFloor_ + 1;
    e->data = std::move(*data);
    const std::string id = e->id;
    entries_[id] = std::move(e);
    return id;
}

Result<std::string> MeshStore::create_hidden(const MeshInput& in) {
    const std::uint64_t games = next_;
    next_ = nextHidden_;
    auto id = create(in);
    nextHidden_ = next_;
    next_ = games;
    return id;
}

std::string MeshStore::keyed_id(std::uint32_t key) {
    constexpr std::uint64_t kKeyed = 9'000'000'000'000'000'000ull;  // far above where create_hidden counts
    return "mesh:" + std::to_string(kKeyed + key);
}

Result<std::string> MeshStore::put_hidden(std::uint32_t key, const MeshInput& in) {
    const std::string id = keyed_id(key);
    if (find(id)) {
        if (auto r = update(id, in); !r) return r.error();
        return id;
    }
    const std::uint64_t games = next_;
    next_ = std::stoull(id.substr(5));
    auto made = create(in);
    next_ = games;
    return made;
}

Result<const MeshStore::Entry*> MeshStore::get(const std::string& id) const {
    if (const Entry* e = find(id)) return e;
    std::vector<std::string> live = ids();
    if (!is_id(id))
        return make_error(std::format("'{}' is not a procedural mesh id", id),
                          "Procedural mesh ids look like \"mesh:3\" and come from mesh.create(); built-in shapes and "
                          ".glb files are not procedural meshes.");
    return make_error(std::format("procedural mesh '{}' does not exist (any more)", id),
                      live.empty()
                          ? "It was destroyed with mesh.destroy(), or the scene it belonged to was unloaded (a scene "
                            "load releases every procedural mesh). "
                            "Create it again with mesh.create() in the scene that uses it, and check that the scene is "
                            "still the current one before using an id kept across a wait."
                          : "It was destroyed with mesh.destroy(), or the scene it belonged to was unloaded. " +
                                did_you_mean(id, live));
}

Result<void> MeshStore::update(const std::string& id, const MeshInput& in) {
    auto got = get(id);
    if (!got) return got.error();
    Entry* e = entries_.find(id)->second.get();
    auto data = build_mesh_data(in, &e->data);
    if (!data) return data.error();
    if (auto over =
            over_budget(data->vertex_count(), data->indices.size(), e->data.vertex_count(), e->data.indices.size()))
        return *over;
    totalVertices_ = totalVertices_ - e->data.vertex_count() + data->vertex_count();
    totalIndices_ = totalIndices_ - e->data.indices.size() + data->indices.size();
    e->data = std::move(*data);
    ++e->version;
    return {};
}

Result<void> MeshStore::destroy(const std::string& id) {
    auto got = get(id);
    if (!got) return got.error();
    if (const Entry* e = find(id)) {
        totalVertices_ -= e->data.vertex_count();
        totalIndices_ -= e->data.indices.size();
        highest_ = std::max(highest_, e->version);
    }
    entries_.erase(id);
    return {};
}

std::optional<Error> MeshStore::over_budget(std::size_t vertices, std::size_t indices, std::size_t replacedVertices,
                                            std::size_t replacedIndices) const {
    // 64-bit sums: a wasm32 size_t would wrap.
    const std::uint64_t v = totalVertices_ - replacedVertices + vertices, i = totalIndices_ - replacedIndices + indices;
    if (v <= maxVertices_ && i <= maxIndices_) return std::nullopt;
    return make_error(
        std::format("the meshes of this scene would hold {} vertices and {} indices together, more than the {} "
                    "vertices and {} indices a scene keeps",
                    v, i, maxVertices_, maxIndices_),
        "Destroy the meshes you no longer show (mesh.destroy), make the new one smaller, or split a big "
        "level into several LevelGeometry documents that are not all loaded at once.");
}

const MeshStore::Entry* MeshStore::find(const std::string& id) const {
    auto it = entries_.find(id);
    return it == entries_.end() ? nullptr : it->second.get();
}

std::vector<std::string> MeshStore::ids() const {
    std::vector<std::string> out;
    for (const auto& [k, v] : entries_)
        if (k.size() < 17) out.push_back(k);  // a hidden id (create_hidden) has 13 digits or more
    return out;
}

std::shared_ptr<const MeshGeometry> MeshStore::geometry(const std::string& id) {
    auto it = entries_.find(id);
    if (it == entries_.end()) return nullptr;
    Entry& e = *it->second;
    if (!e.geometry || e.geometryVersion != e.version) {
        auto g = std::make_shared<MeshGeometry>();
        g->positions.resize(e.data.vertex_count());
        for (std::size_t i = 0; i < g->positions.size(); ++i)
            g->positions[i] = {e.data.positions[i * 3], e.data.positions[i * 3 + 1], e.data.positions[i * 3 + 2]};
        g->indices = e.data.indices;
        g->bmin = e.data.bmin;
        g->bmax = e.data.bmax;
        e.geometry = std::move(g);
        e.geometryVersion = e.version;
    }
    return e.geometry;
}

std::shared_ptr<const MeshSurface> MeshStore::surface(const std::string& id) {
    auto it = entries_.find(id);
    if (it == entries_.end()) return nullptr;
    Entry& e = *it->second;
    if (!e.surface || e.surfaceVersion != e.version) {
        auto s = std::make_shared<MeshSurface>();
        const std::size_t n = e.data.vertex_count();
        s->positions.resize(n);
        s->uvs.resize(n);
        for (std::size_t i = 0; i < n; ++i) {
            s->positions[i] = {e.data.positions[i * 3], e.data.positions[i * 3 + 1], e.data.positions[i * 3 + 2]};
            s->uvs[i] = {e.data.uvs[i * 2], e.data.uvs[i * 2 + 1]};
        }
        for (const MeshSubmesh& sm : e.data.submeshes) {
            const std::size_t end = std::min<std::size_t>(std::size_t(sm.start) + sm.count, e.data.indices.size());
            s->indices.insert(s->indices.end(), e.data.indices.begin() + std::min<std::size_t>(sm.start, end),
                              e.data.indices.begin() + end);
        }
        e.surface = std::move(s);
        e.surfaceVersion = e.version;
    }
    return e.surface;
}

std::shared_ptr<const MeshGeometry> mesh_geometry_for(MeshStore& store, const std::string& mesh, std::string* error,
                                                      const ImportLimits& limits) {
    if (MeshStore::is_id(mesh)) {
        auto g = store.geometry(mesh);
        if (!g && error) *error = store.get(mesh).error().to_string();
        return g;
    }
    auto r = load_mesh_geometry(mesh, limits);
    if (!r) {
        if (error) *error = r.error().to_string();
        return nullptr;
    }
    return *r;
}

bool ray_hits_mesh(const MeshGeometry& g, Vec3 o, Vec3 d, float& tOut) {
    bool hit = false;
    float best = 1e30f;
    for (std::size_t i = 0; i + 2 < g.indices.size(); i += 3) {
        const Vec3 a = g.positions[g.indices[i]], b = g.positions[g.indices[i + 1]], c = g.positions[g.indices[i + 2]];
        const Vec3 e1 = b - a, e2 = c - a;
        const Vec3 p = cross(d, e2);
        const float det = dot(e1, p);
        if (std::fabs(det) < 1e-12f) continue;
        const float inv = 1.0f / det;
        const Vec3 tv = o - a;
        const float u = dot(tv, p) * inv;
        if (u < 0.0f || u > 1.0f) continue;
        const Vec3 q = cross(tv, e1);
        const float v = dot(d, q) * inv;
        if (v < 0.0f || u + v > 1.0f) continue;
        const float t = dot(e2, q) * inv;
        if (t >= 0.0f && t < best) {
            best = t;
            hit = true;
        }
    }
    if (hit) tOut = best;
    return hit;
}

// ------------------------------------------------------------------------------------------------------ JSON form

namespace {

// A list of numbers: flat, or a list of [..] / {x, y, z, w} entries of `per` numbers (`perMax` > per: either count).
Result<std::vector<float>> numbers_from_json(const Json& j, const char* field, std::size_t per, std::size_t perMax) {
    std::vector<float> out;
    if (!j.is_array())
        return field_error(field,
                           "must be a list of numbers, e.g. [x, y, z, x, y, z] or [[x, y, z], [x, y, z]], but got " +
                               describe_json_value(j),
                           "Pass an array (a typed array in a script is converted for you).");
    out.reserve(j.size() * per);
    for (std::size_t i = 0; i < j.size(); ++i) {
        const Json& e = j[i];
        if (e.is_number()) {
            out.push_back(e.get<float>());
        } else if (e.is_array() || e.is_object()) {
            std::vector<float> row;
            if (e.is_array()) {
                for (const Json& n : e) {
                    if (!n.is_number())
                        return field_error(field,
                                           std::format("entry {} contains {}, not a number", i, describe_json_value(n)),
                                           "Every entry is a list of numbers.");
                    row.push_back(n.get<float>());
                }
            } else {
                for (const char* k : {"x", "y", "z", "w"}) {
                    auto it = e.find(k);
                    if (it == e.end()) break;
                    if (!it->is_number())
                        return field_error(
                            field,
                            std::format("entry {} has {} for `{}`, not a number", i, describe_json_value(*it), k),
                            "Use numbers.");
                    row.push_back(it->get<float>());
                }
            }
            if (row.size() < per || row.size() > perMax)
                return field_error(
                    field,
                    std::format("entry {} has {} numbers, expected {}", i, row.size(),
                                per == perMax ? std::to_string(per) : std::format("{} or {}", per, perMax)),
                    "Give the same count in every entry.");
            out.insert(out.end(), row.begin(), row.end());
        } else {
            return field_error(
                field, std::format("entry {} is {}, not a number or a list of numbers", i, describe_json_value(e)),
                "Use numbers.");
        }
    }
    return out;
}

}  // namespace

// The `hair` object of a material: the hair shading of the standard material (MaterialLayers::hair...). Every number outside its range is an
// error before anything is built; `rotation` (degrees) turns the strand direction round the normal, so a hair card whose strands run along
// v gets 90, and writes the anisotropy layer the hair shader reads it from.
static std::optional<Error> hair_from_json(const Json& h, const std::string& where, MaterialLayers& layers) {
    static const std::vector<std::string> keys = {"strength", "shift",   "secondaryShift", "secondaryColor",
                                                  "wrap",     "flowMap", "rotation"};
    const std::string hint =
        "hair: {strength 0..1, shift -1..1, secondaryShift -1..1, secondaryColor [r, g, b] 0..4, wrap "
        "0..1, flowMap, rotation degrees}; strength 0 is off.";
    if (!h.is_object())
        return Error{where + ": material `hair` must be an object, got " + describe_json_value(h), hint};
    for (auto it = h.begin(); it != h.end(); ++it)
        if (std::find(keys.begin(), keys.end(), it.key()) == keys.end())
            return Error{std::format("{}: unknown material field 'hair.{}'", where, it.key()),
                         did_you_mean(it.key(), keys) + " " + hint};
    auto number = [&](const char* key, float lo, float hi, float& out) -> std::optional<Error> {
        auto it = h.find(key);
        if (it == h.end() || it->is_null()) return std::nullopt;
        if (!it->is_number())
            return Error{
                std::format("{}: material `hair.{}` must be a number, got {}", where, key, describe_json_value(*it)),
                hint};
        const double d = it->get<double>();
        if (!(d >= lo && d <= hi))
            return Error{std::format("{}: material `hair.{}` must be from {} to {}, got {}", where, key, lo, hi, d),
                         hint};
        out = float(d);
        return std::nullopt;
    };
    if (auto e = number("strength", 0.0f, 1.0f, layers.hair)) return e;
    if (auto e = number("shift", -1.0f, 1.0f, layers.hairShift)) return e;
    if (auto e = number("secondaryShift", -1.0f, 1.0f, layers.hairSecondaryShift)) return e;
    if (auto e = number("wrap", 0.0f, 1.0f, layers.hairWrap)) return e;
    if (auto it = h.find("secondaryColor"); it != h.end() && !it->is_null()) {
        bool ok = it->is_array() && it->size() == 3;
        for (std::size_t i = 0; ok && i < 3; ++i)
            ok = (*it)[i].is_number() && (*it)[i].get<double>() >= 0.0 && (*it)[i].get<double>() <= 4.0;
        if (!ok)
            return Error{where +
                             ": material `hair.secondaryColor` must be [r, g, b] with each number from 0 to 4, got " +
                             describe_json_value(*it),
                         hint};
        for (std::size_t i = 0; i < 3; ++i) layers.hairSecondaryColor[i] = (*it)[i].get<float>();
    }
    if (auto it = h.find("flowMap"); it != h.end() && !it->is_null()) {
        if (!it->is_boolean())
            return Error{where + ": material `hair.flowMap` must be true or false, got " + describe_json_value(*it),
                         hint};
        layers.hairFlowMap = it->get<bool>();
    }
    float rotation = 0;
    if (auto e = number("rotation", -360.0f, 360.0f, rotation)) return e;
    if (rotation != 0.0f) {
        layers.anisotropy = 1.0f;
        layers.anisotropyRotation = rotation * (3.14159265f / 180.0f);
    }
    return std::nullopt;
}

// The `leaf` object of a material: the light that passes through a two-sided leaf (MaterialLayers::leafTransmission...). Every number outside
// its range is an error before anything is built.
static std::optional<Error> leaf_from_json(const Json& h, const std::string& where, MaterialLayers& layers) {
    static const std::vector<std::string> keys = {"transmission", "color", "falloff"};
    const std::string hint =
        "leaf: {transmission 0..1, color [r, g, b] 0..4, falloff 0..16}; transmission 0 is off. Example: "
        "{\"transmission\": 0.5, \"color\": [0.7, 0.9, 0.3], \"falloff\": 2}.";
    if (!h.is_object())
        return Error{where + ": material `leaf` must be an object, got " + describe_json_value(h), hint};
    for (auto it = h.begin(); it != h.end(); ++it)
        if (std::find(keys.begin(), keys.end(), it.key()) == keys.end())
            return Error{std::format("{}: unknown material field 'leaf.{}'", where, it.key()),
                         did_you_mean(it.key(), keys) + " " + hint};
    auto number = [&](const char* key, float lo, float hi, float& out) -> std::optional<Error> {
        auto it = h.find(key);
        if (it == h.end() || it->is_null()) return std::nullopt;
        if (!it->is_number())
            return Error{
                std::format("{}: material `leaf.{}` must be a number, got {}", where, key, describe_json_value(*it)),
                hint};
        const double d = it->get<double>();
        if (!(d >= lo && d <= hi))
            return Error{std::format("{}: material `leaf.{}` must be from {} to {}, got {}", where, key, lo, hi, d),
                         hint};
        out = float(d);
        return std::nullopt;
    };
    if (auto e = number("transmission", 0.0f, 1.0f, layers.leafTransmission)) return e;
    if (auto e = number("falloff", 0.0f, 16.0f, layers.leafBacklightFalloff)) return e;
    if (auto it = h.find("color"); it != h.end() && !it->is_null()) {
        bool ok = it->is_array() && it->size() == 3;
        for (std::size_t i = 0; ok && i < 3; ++i)
            ok = (*it)[i].is_number() && (*it)[i].get<double>() >= 0.0 && (*it)[i].get<double>() <= 4.0;
        if (!ok)
            return Error{where + ": material `leaf.color` must be [r, g, b] with each number from 0 to 4, got " +
                             describe_json_value(*it),
                         hint};
        for (std::size_t i = 0; i < 3; ++i) layers.leafTransmissionColor[i] = (*it)[i].get<float>();
    }
    return std::nullopt;
}

std::string& mesh_map_path(MeshMaterial& m, MeshMap map) {
    switch (map) {
        case MeshMap::MetalRough: return m.metalRoughTexture;
        case MeshMap::Normal: return m.normalTexture;
        case MeshMap::Occlusion: return m.occlusionTexture;
        case MeshMap::Emissive: return m.emissiveTexture;
        case MeshMap::BaseColor: break;
    }
    return m.texture;
}

const std::string& mesh_map_path(const MeshMaterial& m, MeshMap map) {
    return mesh_map_path(const_cast<MeshMaterial&>(m), map);
}

const char* mesh_map_key(MeshMap map) {
    switch (map) {
        case MeshMap::MetalRough: return "metalRoughTexture";
        case MeshMap::Normal: return "normalTexture";
        case MeshMap::Occlusion: return "occlusionTexture";
        case MeshMap::Emissive: return "emissiveTexture";
        case MeshMap::BaseColor: break;
    }
    return "texture";
}

bool same_mesh_maps(const MeshMaterial& a, const MeshMaterial& b) {
    return a.metalRoughTexture == b.metalRoughTexture && a.normalTexture == b.normalTexture &&
           a.occlusionTexture == b.occlusionTexture && a.emissiveTexture == b.emissiveTexture &&
           a.normalScale == b.normalScale && a.occlusionStrength == b.occlusionStrength;
}

bool triangles_are_quad_pairs(std::span<const float> positions, std::span<const std::uint32_t> indices,
                              std::uint32_t start, std::uint32_t count) {
    if (count == 0 || count % 6 != 0 || std::size_t(start) + count > indices.size()) return false;
    const std::size_t verts = positions.size() / 3;
    auto same = [&](std::uint32_t a, std::uint32_t b) {
        if (a >= verts || b >= verts) return false;
        const std::size_t i = std::size_t(a) * 3, j = std::size_t(b) * 3;
        return positions[i] == positions[j] && positions[i + 1] == positions[j + 1] &&
               positions[i + 2] == positions[j + 2];
    };
    for (std::size_t k = start; k < std::size_t(start) + count; k += 6)
        if (!same(indices[k + 3], indices[k]) || !same(indices[k + 4], indices[k + 2])) return false;
    return true;
}

void clear_mesh_textures(MeshMaterial& m) {
    if (!m.emissiveTexture.empty()) m.emissive = Color{0, 0, 0, 1};
    for (MeshMap map : kMeshMaps) mesh_map_path(m, map).clear();
    m.normalScale = 1.0f;
    m.occlusionStrength = 1.0f;
}

Result<MeshMaterial> mesh_material_from_json(const Json& j, const std::string& where) {
    MeshMaterial m;
    if (j.is_null()) return m;
    if (j.is_string()) {
        m.name = j.get<std::string>();
        return m;
    }
    if (!j.is_object())
        return make_error(
            where +
                ": material must be a name (a string) or an object { name, color, texture, metallic, "
                "roughness, emissive, doubleSided, blend, alphaMode, alphaCutoff, hair, leaf }, but got " +
                describe_json_value(j),
            "Example: { name: \"skin\", color: [0.9, 0.7, 0.5, 1], roughness: 0.8 }.");
    static const std::vector<std::string> known = {"name",
                                                   "color",
                                                   "texture",
                                                   "metallic",
                                                   "roughness",
                                                   "emissive",
                                                   "doubleSided",
                                                   "blend",
                                                   "alphaMode",
                                                   "alphaCutoff",
                                                   "hair",
                                                   "leaf",
                                                   "metalRoughTexture",
                                                   "normalTexture",
                                                   "occlusionTexture",
                                                   "emissiveTexture",
                                                   "normalScale",
                                                   "occlusionStrength"};
    for (auto it = j.begin(); it != j.end(); ++it)
        if (std::find(known.begin(), known.end(), it.key()) == known.end())
            return make_error(std::format("{}: unknown material field '{}'", where, it.key()),
                              did_you_mean(it.key(), known) +
                                  " Fields: name, color, texture, metallic, roughness, "
                                  "emissive, doubleSided, blend, alphaMode, alphaCutoff, hair, leaf.");
    std::string err;
    auto get = [&](const char* k, auto& out) -> std::optional<Error> {
        auto it = j.find(k);
        if (it == j.end() || it->is_null()) return std::nullopt;
        if (!json_to(*it, out, &err))
            return make_error(std::format("{}: material `{}`: {}", where, k, err),
                              "See the field list in the mesh docs (docs/SCRIPTING.md, \"Procedural meshes\").");
        return std::nullopt;
    };
    if (auto e = get("name", m.name)) return *e;
    if (auto e = get("color", m.color)) return *e;
    if (auto e = get("texture", m.texture)) return *e;
    float v = 0;
    if (j.contains("metallic") && !j["metallic"].is_null()) {
        if (auto e = get("metallic", v)) return *e;
        m.metallic = v;
    }
    if (j.contains("roughness") && !j["roughness"].is_null()) {
        if (auto e = get("roughness", v)) return *e;
        m.roughness = v;
    }
    if (auto e = get("emissive", m.emissive)) return *e;
    if (auto e = get("doubleSided", m.doubleSided)) return *e;
    if (auto e = get("blend", m.blend)) return *e;
    // alphaMode: "opaque" (the default), "blend" (the same as blend: true) or "clip" (glTF MASK: cut the pixels whose alpha is below
    // alphaCutoff). A contradiction with `blend` is an error before anything is built.
    std::string alphaMode;
    if (auto e = get("alphaMode", alphaMode)) return *e;
    if (j.contains("alphaMode") && !j["alphaMode"].is_null()) {
        static const std::vector<std::string> modes = {"opaque", "blend", "clip"};
        if (std::find(modes.begin(), modes.end(), alphaMode) == modes.end())
            return make_error(
                std::format("{}: material `alphaMode` must be \"opaque\", \"blend\" or \"clip\", got \"{}\"", where,
                            alphaMode),
                did_you_mean(alphaMode, modes) + " \"clip\" cuts the pixels whose alpha is below "
                                                 "alphaCutoff (leaves, hair cards, fences).");
        if (m.blend && alphaMode != "blend")
            return make_error(
                std::format("{}: material has `blend: true` and `alphaMode: \"{}\"`, which contradict each other",
                            where, alphaMode),
                "Keep only `alphaMode`: \"blend\", \"clip\" or \"opaque\".");
        m.blend = alphaMode == "blend";
        m.clip = alphaMode == "clip";
    }
    if (j.contains("alphaCutoff") && !j["alphaCutoff"].is_null()) {
        float cutoff = 0.5f;
        if (auto e = get("alphaCutoff", cutoff)) return *e;
        if (!std::isfinite(cutoff) || cutoff < 0.0f || cutoff > 1.0f)
            return make_error(
                std::format("{}: material `alphaCutoff` must be from 0 to 1, got {}", where, j["alphaCutoff"].dump()),
                "0 keeps every pixel, 1 keeps only fully opaque ones; 0.5 is the usual cutoff.");
        if (!m.clip)
            return make_error(std::format("{}: material has `alphaCutoff` but its alphaMode is not \"clip\"", where),
                              "Add `alphaMode: \"clip\"`, or remove `alphaCutoff` (only a clip material has one).");
        m.alphaCutoff = cutoff;
    }
    for (MeshMap map : kMeshMaps)
        if (map != MeshMap::BaseColor)
            if (auto e = get(mesh_map_key(map), mesh_map_path(m, map))) return *e;
    if (!m.emissiveTexture.empty() && (!j.contains("emissive") || j["emissive"].is_null()))
        m.emissive = Color{1, 1, 1, 1};
    if (j.contains("normalScale") && !j["normalScale"].is_null()) {
        if (auto e = get("normalScale", m.normalScale)) return *e;
        if (!std::isfinite(m.normalScale))
            return make_error(std::format("{}: material `normalScale` must be a finite number", where),
                              "1 is the normal map as it is; 0.5 is half as strong.");
        if (m.normalTexture.empty())
            return make_error(std::format("{}: material has `normalScale` but no `normalTexture`", where),
                              "Add the `normalTexture` it scales, or remove `normalScale`.");
    }
    if (j.contains("occlusionStrength") && !j["occlusionStrength"].is_null()) {
        if (auto e = get("occlusionStrength", m.occlusionStrength)) return *e;
        if (!(m.occlusionStrength >= 0.0f && m.occlusionStrength <= 1.0f))
            return make_error(std::format("{}: material `occlusionStrength` must be from 0 to 1, got {}", where,
                                          j["occlusionStrength"].dump()),
                              "0 ignores the occlusion map, 1 applies it fully.");
        if (m.occlusionTexture.empty())
            return make_error(std::format("{}: material has `occlusionStrength` but no `occlusionTexture`", where),
                              "Add the `occlusionTexture` it weights, or remove `occlusionStrength`.");
    }
    if (j.contains("hair") && !j["hair"].is_null()) {
        if (auto e = hair_from_json(j["hair"], where, m.layers)) return *e;
    }
    if (j.contains("leaf") && !j["leaf"].is_null()) {
        if (auto e = leaf_from_json(j["leaf"], where, m.layers)) return *e;
    }
    return m;
}

Result<MeshInput> mesh_input_from_json(const Json& args) {
    MeshInput in;
    if (!args.is_object())
        return make_error("mesh arguments must be an object { positions, indices, ... }, but got " +
                              describe_json_value(args),
                          "Example: { positions: [0,0,0, 1,0,0, 0,1,0], indices: [0, 1, 2] }.");
    static const std::vector<std::string> known = {"positions", "normals",   "uvs", "tangents", "colors",
                                                   "indices",   "submeshes", "id",  "path"};
    for (auto it = args.begin(); it != args.end(); ++it)
        if (std::find(known.begin(), known.end(), it.key()) == known.end())
            return make_error(std::format("mesh: unknown field '{}'", it.key()),
                              did_you_mean(it.key(), known) +
                                  " Fields: positions, normals, uvs, tangents, colors, indices, submeshes.");
    struct F {
        const char* name;
        std::vector<float>* out;
        std::size_t per, perMax;
    };
    for (const F& f : {F{"positions", &in.positions, 3, 3}, F{"normals", &in.normals, 3, 3}, F{"uvs", &in.uvs, 2, 2},
                       F{"tangents", &in.tangents, 3, 4}, F{"colors", &in.colors, 3, 4}}) {
        auto it = args.find(f.name);
        if (it == args.end() || it->is_null()) continue;
        auto r = numbers_from_json(*it, f.name, f.per, f.perMax);
        if (!r) return r.error();
        *f.out = std::move(*r);
        if (f.out->empty())
            return field_error(f.name, "is an empty list", std::string("Leave `") + f.name + "` out to not give it.");
    }
    if (auto it = args.find("indices"); it != args.end() && !it->is_null()) {
        auto r = numbers_from_json(*it, "indices", 3, 3);  // flat or [[a, b, c], ...]
        if (!r) return r.error();
        in.hasIndices = true;
        in.indices.reserve(r->size());
        for (std::size_t i = 0; i < r->size(); ++i) {
            const float v = (*r)[i];
            if (!(v >= 0) || v != std::floor(v) || v > 4294967040.0f)
                return field_error("indices", std::format("entry {} is {}, not a vertex number", i, v),
                                   "Indices are whole numbers from 0 up, the position of a vertex in `positions`.");
            in.indices.push_back(std::uint32_t(v));
        }
    }
    if (auto it = args.find("submeshes"); it != args.end() && !it->is_null()) {
        if (!it->is_array() || it->empty())
            return field_error(
                "submeshes",
                "must be a non-empty list of { material, start, count }, but got " + describe_json_value(*it),
                "Example: [{ material: \"skin\", start: 0, count: 6 }, { material: \"cloth\", start: 6, count: 12 }].");
        std::uint64_t next = 0;
        for (std::size_t i = 0; i < it->size(); ++i) {
            const Json& s = (*it)[i];
            const std::string at = std::format("submeshes[{}]", i);
            if (!s.is_object())
                return field_error(
                    at.c_str(), "must be an object { material, start, count }, but got " + describe_json_value(s), "");
            for (auto k = s.begin(); k != s.end(); ++k)
                if (k.key() != "material" && k.key() != "start" && k.key() != "count")
                    return field_error(at.c_str(), std::format("unknown field '{}'", k.key()),
                                       "Fields: material, start, count.");
            MeshSubmesh sm;
            auto mat = mesh_material_from_json(s.value("material", Json()), "mesh " + at);
            if (!mat) return mat.error();
            for (MeshMap map : kMeshMaps)
                if (map != MeshMap::BaseColor && !mesh_map_path(*mat, map).empty())
                    return field_error(at.c_str(),
                                       std::format("a procedural mesh material takes no `{}`", mesh_map_key(map)),
                                       "Give only the base color `texture` here; a model document's material "
                                       "(model.create) takes the other maps.");
            sm.material = std::move(*mat);
            auto count_of = [&](const char* key, std::uint64_t fallback) -> Result<std::uint64_t> {
                auto k = s.find(key);
                if (k == s.end() || k->is_null()) return fallback;
                if (!k->is_number() || k->get<double>() < 0 || k->get<double>() != std::floor(k->get<double>()) ||
                    k->get<double>() > 4294967000.0)
                    return field_error(at.c_str(),
                                       std::format("`{}` must be a whole number of indices (>= 0), but got {}", key,
                                                   describe_json_value(*k)),
                                       "start and count count indices, three per triangle.");
                return std::uint64_t(k->get<double>());
            };
            auto start = count_of("start", next);
            if (!start) return start.error();
            auto count = count_of("count", kSubmeshToEnd);
            if (!count) return count.error();
            sm.start = std::uint32_t(*start);
            sm.count = std::uint32_t(*count);
            next = *count == kSubmeshToEnd ? *start : *start + *count;
            in.submeshes.push_back(std::move(sm));
        }
    }
    return in;
}

Json mesh_info_json(const MeshStore::Entry& e) {
    Json subs = Json::array();
    for (const MeshSubmesh& s : e.data.submeshes) {
        Json m = Json::object();
        m["name"] = s.material.name;
        m["color"] = to_json(s.material.color);
        for (MeshMap map : kMeshMaps)
            if (const std::string& path = mesh_map_path(s.material, map); !path.empty()) m[mesh_map_key(map)] = path;
        if (!s.material.normalTexture.empty() && s.material.normalScale != 1.0f)
            m["normalScale"] = s.material.normalScale;
        if (!s.material.occlusionTexture.empty() && s.material.occlusionStrength != 1.0f)
            m["occlusionStrength"] = s.material.occlusionStrength;
        if (s.material.metallic) m["metallic"] = *s.material.metallic;
        if (s.material.roughness) m["roughness"] = *s.material.roughness;
        if (s.material.emissive.r + s.material.emissive.g + s.material.emissive.b > 0)
            m["emissive"] = to_json(s.material.emissive);
        if (s.material.doubleSided) m["doubleSided"] = true;
        if (s.material.blend) m["blend"] = true;
        if (s.material.clip) {
            m["alphaMode"] = "clip";
            m["alphaCutoff"] = s.material.alphaCutoff;
        }
        Json sub = Json::object({{"material", m}, {"start", s.start}, {"count", s.count}});
        if (!s.part.empty()) sub["part"] = s.part;
        subs.push_back(sub);
    }
    return Json::object({{"id", e.id},
                         {"version", e.version},
                         {"vertices", e.data.vertex_count()},
                         {"triangles", e.data.triangle_count()},
                         {"hasColors", !e.data.colors.empty()},
                         {"bounds", Json::object({{"min", to_json(e.data.bmin)}, {"max", to_json(e.data.bmax)}})},
                         {"submeshes", subs}});
}

// ------------------------------------------------------------------------------------------------------ .glb

std::string gltf_uri(std::string_view path) {
    std::string enc;
    for (char c : path) {
        const bool plain = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '-' ||
                           c == '.' || c == '_' || c == '~' || c == '/';
        if (plain)
            enc += c;
        else
            enc += std::format("%{:02X}", static_cast<unsigned char>(c));
    }
    return enc;
}

void write_gltf_material_layers(const MaterialLayers& L, Json& jm, std::set<std::string>& extensionsUsed) {
    // The layer extensions (M73.6), only those the material uses.
    Json ext = Json::object();
    if (L.clearcoat != 0.0f)
        ext["KHR_materials_clearcoat"] = {{"clearcoatFactor", L.clearcoat},
                                          {"clearcoatRoughnessFactor", L.clearcoatRoughness}};
    if (L.sheenColor != MaterialLayers{}.sheenColor)
        ext["KHR_materials_sheen"] = {
            {"sheenColorFactor", Json::array({L.sheenColor[0], L.sheenColor[1], L.sheenColor[2]})},
            {"sheenRoughnessFactor", L.sheenRoughness}};
    if (L.anisotropy != 0.0f)
        ext["KHR_materials_anisotropy"] = {{"anisotropyStrength", L.anisotropy},
                                           {"anisotropyRotation", L.anisotropyRotation}};
    if (L.specular != 1.0f || L.specularColor != MaterialLayers{}.specularColor)
        ext["KHR_materials_specular"] = {
            {"specularFactor", L.specular},
            {"specularColorFactor", Json::array({L.specularColor[0], L.specularColor[1], L.specularColor[2]})}};
    if (L.transmission != 0.0f) ext["KHR_materials_transmission"] = {{"transmissionFactor", L.transmission}};
    if (L.thickness != 0.0f || L.attenuationDistance != 0.0f ||
        L.attenuationColor != MaterialLayers{}.attenuationColor) {
        Json vol = {
            {"thicknessFactor", L.thickness},
            {"attenuationColor", Json::array({L.attenuationColor[0], L.attenuationColor[1], L.attenuationColor[2]})}};
        if (L.attenuationDistance > 0.0f) vol["attenuationDistance"] = L.attenuationDistance;
        ext["KHR_materials_volume"] = vol;
    }
    if (L.ior != 1.5f) ext["KHR_materials_ior"] = {{"ior", L.ior}};
    if (!ext.empty()) {
        for (auto it = ext.begin(); it != ext.end(); ++it) extensionsUsed.insert(it.key());
        jm["extensions"] = ext;
    }
    // The hair shading (M82) is not a glTF extension: its factors go in the material's extras, only when the hair is on.
    if (L.hair > 0.0f)
        jm["extras"]["factoriaHair"] = {
            {"strength", L.hair},
            {"shift", L.hairShift},
            {"secondaryShift", L.hairSecondaryShift},
            {"secondaryColor",
             Json::array({L.hairSecondaryColor[0], L.hairSecondaryColor[1], L.hairSecondaryColor[2]})},
            {"wrap", L.hairWrap},
            {"flowMap", L.hairFlowMap}};
    // The light through the leaves (M111.2) travels the same way, only when it is on.
    if (L.leafTransmission > 0.0f) {
        jm["extras"]["factoriaLeaf"] = {{"transmission", L.leafTransmission},
                                        {"color", Json::array({L.leafTransmissionColor[0], L.leafTransmissionColor[1],
                                                               L.leafTransmissionColor[2]})},
                                        {"falloff", L.leafBacklightFalloff}};
    }
}

namespace {

// "assets/models/" + "assets/tex/a b.png" -> "../tex/a%20b.png"
std::string relative_uri(const std::string& fromDir, const std::string& target) {
    auto split = [](const std::string& p) {
        std::vector<std::string> out;
        std::size_t i = 0;
        while (i <= p.size()) {
            std::size_t j = p.find('/', i);
            if (j == std::string::npos) j = p.size();
            if (j > i) out.push_back(p.substr(i, j - i));
            i = j + 1;
        }
        return out;
    };
    const auto a = split(fromDir), b = split(target);
    std::size_t common = 0;
    while (common < a.size() && common + 1 < b.size() && a[common] == b[common]) ++common;
    std::string rel;
    for (std::size_t i = common; i < a.size(); ++i) rel += "../";
    for (std::size_t i = common; i < b.size(); ++i) rel += (i > common ? "/" : "") + b[i];
    return gltf_uri(rel);
}

bool same_material(const MeshMaterial& a, const MeshMaterial& b) {
    return a.name == b.name && a.color == b.color && a.texture == b.texture && a.metallic == b.metallic &&
           a.roughness == b.roughness && a.emissive == b.emissive && a.doubleSided == b.doubleSided &&
           a.blend == b.blend && a.clip == b.clip && a.alphaCutoff == b.alphaCutoff && a.layers == b.layers &&
           same_mesh_maps(a, b);
}

}  // namespace

Result<std::vector<std::uint8_t>> mesh_to_glb(const MeshData& d, const std::string& glbPath, const MeshMorphs* morphs) {
    const std::string dir = fs::parent(glbPath);
    const std::size_t n = d.vertex_count();
    if (morphs)
        if (auto ok = validate_morphs(d, *morphs); !ok) return ok.error();

    std::vector<std::uint8_t> bin;
    auto append = [&](const void* p, std::size_t bytes) {
        const std::size_t at = bin.size();
        bin.resize(at + bytes);
        std::memcpy(bin.data() + at, p, bytes);
        while (bin.size() % 4 != 0) bin.push_back(0);
        return at;
    };
    Json views = Json::array(), accessors = Json::array();
    auto add_view = [&](const void* p, std::size_t bytes, int target) {
        const std::size_t at = append(p, bytes);
        views.push_back({{"buffer", 0}, {"byteOffset", at}, {"byteLength", bytes}, {"target", target}});
        return int(views.size() - 1);
    };
    auto add_accessor = [&](int view, std::size_t byteOffset, int componentType, std::size_t count, const char* type) {
        Json a = {{"bufferView", view},
                  {"byteOffset", byteOffset},
                  {"componentType", componentType},
                  {"count", count},
                  {"type", type}};
        accessors.push_back(a);
        return int(accessors.size() - 1);
    };
    Json attributes = Json::object();
    {
        const int v = add_view(d.positions.data(), d.positions.size() * 4, 34962);
        const int a = add_accessor(v, 0, 5126, n, "VEC3");
        accessors[std::size_t(a)]["min"] = Json::array({d.bmin.x, d.bmin.y, d.bmin.z});
        accessors[std::size_t(a)]["max"] = Json::array({d.bmax.x, d.bmax.y, d.bmax.z});
        attributes["POSITION"] = a;
    }
    // What the mesh does not have is left out: an accessor over no bytes is not valid glTF.
    if (!d.normals.empty())
        attributes["NORMAL"] =
            add_accessor(add_view(d.normals.data(), d.normals.size() * 4, 34962), 0, 5126, n, "VEC3");
    if (!d.uvs.empty())
        attributes["TEXCOORD_0"] = add_accessor(add_view(d.uvs.data(), d.uvs.size() * 4, 34962), 0, 5126, n, "VEC2");
    if (!d.uvs1.empty())
        attributes["TEXCOORD_1"] = add_accessor(add_view(d.uvs1.data(), d.uvs1.size() * 4, 34962), 0, 5126, n, "VEC2");
    if (!d.tangents.empty())
        attributes["TANGENT"] =
            add_accessor(add_view(d.tangents.data(), d.tangents.size() * 4, 34962), 0, 5126, n, "VEC4");
    if (!d.colors.empty())
        attributes["COLOR_0"] = add_accessor(add_view(d.colors.data(), d.colors.size() * 4, 34962), 0, 5126, n, "VEC4");
    if (!d.windData.empty())
        attributes["COLOR_1"] =
            add_accessor(add_view(d.windData.data(), d.windData.size() * 4, 34962), 0, 5126, n, "VEC4");
    const int indexView = add_view(d.indices.data(), d.indices.size() * 4, 34963);

    // Morph targets: one accessor per attribute and target, shared by every primitive (they all draw the same vertex buffer).
    // A target that moves fewer than a third of the vertices is written as a sparse accessor (no base data, the moved vertices'
    // indices and values), which keeps the file small; the bytes depend only on the input.
    Json targetsJson = Json::array(), targetNames = Json::array(), targetWeights = Json::array();
    if (morphs && !morphs->empty() && n > 0) {
        auto delta_accessor = [&](const std::vector<float>& v, bool withBounds) {
            std::vector<std::uint32_t> moved;
            for (std::size_t i = 0; i < n; ++i)
                if (v[i * 3] != 0.0f || v[i * 3 + 1] != 0.0f || v[i * 3 + 2] != 0.0f) moved.push_back(std::uint32_t(i));
            Json acc;
            if (!moved.empty() && moved.size() * 3 < n) {
                const bool small = n <= 65536;
                std::vector<std::uint16_t> idx16;
                std::vector<float> vals;
                vals.reserve(moved.size() * 3);
                for (std::uint32_t i : moved) {
                    idx16.push_back(std::uint16_t(i));
                    vals.insert(vals.end(), v.begin() + i * 3, v.begin() + i * 3 + 3);
                }
                const std::size_t at =
                    append(small ? static_cast<const void*>(idx16.data()) : static_cast<const void*>(moved.data()),
                           moved.size() * (small ? 2 : 4));
                views.push_back({{"buffer", 0}, {"byteOffset", at}, {"byteLength", moved.size() * (small ? 2 : 4)}});
                const int iv = int(views.size() - 1);
                const std::size_t vat = append(vals.data(), vals.size() * 4);
                views.push_back({{"buffer", 0}, {"byteOffset", vat}, {"byteLength", vals.size() * 4}});
                const int vv = int(views.size() - 1);
                acc = {{"componentType", 5126},
                       {"count", n},
                       {"type", "VEC3"},
                       {"sparse",
                        {{"count", moved.size()},
                         {"indices", {{"bufferView", iv}, {"componentType", small ? 5123 : 5125}}},
                         {"values", {{"bufferView", vv}}}}}};
            } else {
                const int dv = add_view(v.data(), v.size() * 4, 34962);
                acc = {{"bufferView", dv}, {"byteOffset", 0}, {"componentType", 5126}, {"count", n}, {"type", "VEC3"}};
            }
            if (withBounds) {
                float lo[3] = {v[0], v[1], v[2]}, hi[3] = {v[0], v[1], v[2]};
                for (std::size_t i = 1; i < n; ++i)
                    for (std::size_t k = 0; k < 3; ++k) {
                        lo[k] = std::min(lo[k], v[i * 3 + k]);
                        hi[k] = std::max(hi[k], v[i * 3 + k]);
                    }
                acc["min"] = Json::array({lo[0], lo[1], lo[2]});
                acc["max"] = Json::array({hi[0], hi[1], hi[2]});
            }
            accessors.push_back(acc);
            return int(accessors.size() - 1);
        };
        for (const MeshMorphTarget& t : morphs->targets) {
            Json tj = Json::object();
            tj["POSITION"] = delta_accessor(t.positions, true);
            if (!t.normals.empty()) tj["NORMAL"] = delta_accessor(t.normals, false);
            if (!t.tangents.empty()) tj["TANGENT"] = delta_accessor(t.tangents, false);
            targetsJson.push_back(tj);
            targetNames.push_back(t.name);
            targetWeights.push_back(t.defaultWeight);
        }
    }

    Json materials = Json::array(), images = Json::array(), textures = Json::array(), primitives = Json::array();
    std::vector<const MeshMaterial*> seen;
    std::vector<int> seenIndex;
    std::vector<std::string> imagePaths;
    std::set<std::string> extensionsUsed;
    for (const MeshSubmesh& sm : d.submeshes) {
        int mat = -1;
        for (std::size_t i = 0; i < seen.size(); ++i)
            if (same_material(*seen[i], sm.material)) mat = seenIndex[i];
        if (mat < 0) {
            const MeshMaterial& m = sm.material;
            // A factor that is not set leaves the metal-rough map as it is (glTF multiplies the two).
            const bool hasMetalRough = !m.metalRoughTexture.empty();
            Json pbr = {{"baseColorFactor", Json::array({m.color.r, m.color.g, m.color.b, m.color.a})},
                        {"metallicFactor", m.metallic.value_or(hasMetalRough ? 1.0f : 0.0f)},
                        {"roughnessFactor", m.roughness.value_or(hasMetalRough ? 1.0f : 0.6f)}};
            // The index of each map's glTF texture, -1 = none; a picture used by several maps or materials is written once.
            std::array<int, kMeshMaps.size()> maps{};
            maps.fill(-1);
            for (std::size_t k = 0; k < kMeshMaps.size(); ++k) {
                const std::string& texture = mesh_map_path(m, kMeshMaps[k]);
                if (texture.empty()) continue;
                if (texture.rfind("runtime:", 0) == 0)
                    return make_error(std::format("submesh material '{}' uses the run-time texture '{}', which lives "
                                                  "in memory and has no file",
                                                  m.name, texture),
                                      "A saved model can only refer to image files: use a project-relative image path "
                                      "(a PNG in assets/) as the material's texture, or save the mesh without "
                                      "texturing that submesh and texture it again at run time.");
                const std::string path = fs::normalize(texture);
                if (path.empty())
                    return make_error(
                        std::format("submesh material '{}' has the texture path '{}', which is outside the project",
                                    m.name, texture),
                        "Use a project-relative image path such as \"assets/textures/wood.png\".");
                auto it = std::find(imagePaths.begin(), imagePaths.end(), path);
                if (it == imagePaths.end()) {
                    imagePaths.push_back(path);
                    images.push_back({{"uri", relative_uri(dir, path)}});
                    textures.push_back({{"source", int(images.size() - 1)}});
                    it = imagePaths.end() - 1;
                }
                maps[k] = int(it - imagePaths.begin());
            }
            const auto map_of = [&](MeshMap map) { return maps[std::size_t(map)]; };
            if (map_of(MeshMap::BaseColor) >= 0) pbr["baseColorTexture"] = {{"index", map_of(MeshMap::BaseColor)}};
            if (map_of(MeshMap::MetalRough) >= 0)
                pbr["metallicRoughnessTexture"] = {{"index", map_of(MeshMap::MetalRough)}};
            Json jm = {{"pbrMetallicRoughness", pbr}};
            if (!m.name.empty()) jm["name"] = m.name;
            if (map_of(MeshMap::Normal) >= 0) {
                jm["normalTexture"] = {{"index", map_of(MeshMap::Normal)}};
                if (m.normalScale != 1.0f) jm["normalTexture"]["scale"] = m.normalScale;
            }
            if (map_of(MeshMap::Occlusion) >= 0) {
                jm["occlusionTexture"] = {{"index", map_of(MeshMap::Occlusion)}};
                if (m.occlusionStrength != 1.0f) jm["occlusionTexture"]["strength"] = m.occlusionStrength;
            }
            if (map_of(MeshMap::Emissive) >= 0) jm["emissiveTexture"] = {{"index", map_of(MeshMap::Emissive)}};
            if (m.emissive.r != 0 || m.emissive.g != 0 || m.emissive.b != 0) {
                // glTF keeps emissiveFactor in 0..1: what is brighter goes to KHR_materials_emissive_strength.
                const float top = std::max({m.emissive.r, m.emissive.g, m.emissive.b, 1.0f});
                jm["emissiveFactor"] = Json::array({m.emissive.r / top, m.emissive.g / top, m.emissive.b / top});
            }
            if (m.blend) jm["alphaMode"] = "BLEND";
            if (m.clip) {
                jm["alphaMode"] = "MASK";
                jm["alphaCutoff"] = m.alphaCutoff;
            }
            if (m.doubleSided) jm["doubleSided"] = true;
            write_gltf_material_layers(m.layers, jm, extensionsUsed);
            if (const float top = std::max({m.emissive.r, m.emissive.g, m.emissive.b}); top > 1.0f) {
                jm["extensions"]["KHR_materials_emissive_strength"] = {{"emissiveStrength", top}};
                extensionsUsed.insert("KHR_materials_emissive_strength");
            }
            materials.push_back(jm);
            mat = int(materials.size() - 1);
            seen.push_back(&sm.material);
            seenIndex.push_back(mat);
        }
        const int acc = add_accessor(indexView, std::size_t(sm.start) * 4, 5125, sm.count, "SCALAR");
        Json prim = {{"attributes", attributes}, {"indices", acc}, {"material", mat}, {"mode", 4}};
        if (!sm.part.empty()) prim["extras"] = {{"part", sm.part}};
        // whatever reordered or decimated the triangles since the flag was set, a file never claims quads it does not hold
        if (sm.quads && triangles_are_quad_pairs(d.positions, d.indices, sm.start, sm.count))
            prim["extras"]["quads"] = true;
        if (!targetsJson.empty()) prim["targets"] = targetsJson;
        primitives.push_back(prim);
    }

    Json root = {{"asset", {{"version", "2.0"}, {"generator", "FactorIA mesh.save"}}},
                 {"scene", 0},
                 {"scenes", Json::array({{{"nodes", Json::array({0})}}})},
                 {"nodes", Json::array({{{"mesh", 0}, {"name", "mesh"}}})},
                 {"meshes", Json::array({{{"name", "mesh"}, {"primitives", primitives}}})},
                 {"materials", materials},
                 {"buffers", Json::array({{{"byteLength", bin.size()}}})},
                 {"bufferViews", views},
                 {"accessors", accessors}};
    if (!targetsJson.empty()) {
        root["meshes"][0]["weights"] = targetWeights;
        root["meshes"][0]["extras"] = {{"targetNames", targetNames}};
    }
    if (!images.empty()) {
        root["images"] = images;
        root["textures"] = textures;
    }
    if (!extensionsUsed.empty()) {
        Json used = Json::array();
        for (const std::string& e : extensionsUsed) used.push_back(e);
        root["extensionsUsed"] = used;
    }
    std::string json = root.dump();
    while (json.size() % 4 != 0) json += ' ';

    std::vector<std::uint8_t> out;
    auto put32 = [&](std::uint32_t v) {
        for (int i = 0; i < 4; ++i) out.push_back(std::uint8_t(v >> (8 * i)));
    };
    put32(0x46546C67);  // "glTF"
    put32(2);
    put32(std::uint32_t(12 + 8 + json.size() + 8 + bin.size()));
    put32(std::uint32_t(json.size()));
    put32(0x4E4F534A);  // "JSON"
    out.insert(out.end(), json.begin(), json.end());
    put32(std::uint32_t(bin.size()));
    put32(0x004E4942);  // "BIN\0"
    out.insert(out.end(), bin.begin(), bin.end());
    return out;
}

Result<std::string> mesh_glb_path(const std::string& path, bool allowAnywhere) {
    if (path.empty())
        return make_error("mesh.save: `path` is empty",
                          "Pass the project-relative file to write, for example \"assets/models/tree.glb\".");
    // The one place that confines a path somebody else gave: inside the project, not in .git or .factoria/ (except .factoria/tmp/).
    auto resolved = fs::resolve_for_write(path, fs::WriteRoot::Project, allowAnywhere);
    if (!resolved) return resolved.error();
    const std::string norm = fs::project_spelling(*resolved);
    if (!ends_with(to_lower(norm), ".glb"))
        return make_error("mesh.save: '" + norm + "' does not end in .glb",
                          "Name the file with the .glb extension, for example \"assets/models/tree.glb\"; it loads "
                          "back as a normal model (MeshRenderer.mesh = \"assets/models/tree.glb\").");
    return norm;
}

Result<std::string> save_mesh_glb_at(const MeshData& data, const std::string& norm) {
    auto glb = mesh_to_glb(data, norm);
    if (!glb) return glb.error();
    if (auto w = fs::write_bytes(norm, glb->data(), glb->size()); !w) return w.error();
    return norm;
}

Result<std::string> save_mesh_glb(const MeshData& data, const std::string& path, bool allowAnywhere) {
    auto norm = mesh_glb_path(path, allowAnywhere);
    if (!norm) return norm.error();
    return save_mesh_glb_at(data, *norm);
}

}  // namespace fa
