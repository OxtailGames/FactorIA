#include "fa/render/bake_geometry.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/world.h"
#include "mesh_batch.h"
#include "morph.h"
#include "render_internal.h"
#include "rt_skin.h"

namespace fa::render {

namespace {

// One source mesh: the vertices of a primitive, of a glTF primitive or of one submesh of a procedural mesh.
struct BakeSource {
    std::vector<Vec3> positions, normals;
    std::vector<SkinVertex> skin;  // empty: not skinned
    int skinIndex = 0;
    std::shared_ptr<const MorphData> morph;
};

}  // namespace

struct BakeModel::Data {
    std::vector<BakeSource> sources;  // one per submesh, in the order of `submeshes`
    std::vector<BakeSubmesh> submeshes;
    std::vector<float> uvs, colors;
    std::vector<std::uint32_t> indices;
    Json morphNames = Json::array();
    std::size_t vertices = 0;
    bool wind = false;
};

namespace {

void add_vertex(BakeSource& s, std::vector<float>& uvs, std::vector<float>& colors, const Vec3& p, const Vec3& n,
                float u, float v, const float (&color)[4]) {
    s.positions.push_back(p);
    s.normals.push_back(n);
    uvs.push_back(u);
    uvs.push_back(v);
    colors.insert(colors.end(), color, color + 4);
}

// The vertices of a MeshVertex list as one source and one submesh.
void add_part(BakeModel::Data& data, BakeSubmesh sm, const std::vector<MeshVertex>& verts,
              const std::vector<std::uint32_t>& idx, BakeSource source) {
    sm.firstVertex = std::uint32_t(data.vertices);
    sm.vertexCount = std::uint32_t(verts.size());
    sm.firstIndex = std::uint32_t(data.indices.size());
    sm.indexCount = std::uint32_t(idx.size() / 3 * 3);
    for (const MeshVertex& v : verts) {
        float color[4];
        for (int c = 0; c < 4; ++c) color[c] = float((v.color >> (8 * c)) & 0xFFu) / 255.0f;
        add_vertex(source, data.uvs, data.colors, {v.px, v.py, v.pz}, {v.nx, v.ny, v.nz}, v.u, v.v, color);
    }
    for (std::size_t i = 0; i < sm.indexCount; ++i)
        data.indices.push_back(sm.firstVertex + (idx[i] < sm.vertexCount ? idx[i] : 0u));
    data.vertices += verts.size();
    data.sources.push_back(std::move(source));
    data.submeshes.push_back(std::move(sm));
}

Result<void> load_procedural(BakeModel::Data& data, const World& world, const std::string& mesh) {
    auto entry = world.meshes().get(mesh);
    if (!entry) return make_error(entry.error().message, entry.error().hint);
    const MeshData& d = (*entry)->data;
    const std::size_t n = d.vertex_count();
    if (d.normals.size() < n * 3 || d.uvs.size() < n * 2)
        return make_error(std::format("'{}' has no normals or UVs for every vertex", mesh), "Make the mesh again.");
    constexpr std::uint32_t kNone = 0xFFFFFFFFu;
    std::vector<std::uint32_t> remap;
    for (const MeshSubmesh& s : d.submeshes) {
        BakeSubmesh sm;
        sm.material = s.material.name;
        sm.baseColor = s.material.color;
        sm.metallic = s.material.metallic;
        sm.roughness = s.material.roughness;
        sm.ownTexture = !s.material.texture.empty() || !s.material.normalTexture.empty();
        sm.ownFinish = s.material.emissive.r > 0 || s.material.emissive.g > 0 || s.material.emissive.b > 0 ||
                       s.material.doubleSided || s.material.blend || s.material.clip;
        const std::size_t first = std::min<std::size_t>(s.start, d.indices.size());
        const std::size_t count = std::min<std::size_t>(s.count, d.indices.size() - first) / 3 * 3;
        // The vertices this submesh uses, in the mesh's order (all of them, unmoved, when it is the only one and uses all).
        remap.assign(n, kNone);
        for (std::size_t i = first; i < first + count; ++i)
            if (d.indices[i] < n) remap[d.indices[i]] = 0;
        BakeSource source;
        sm.firstVertex = std::uint32_t(data.vertices);
        std::uint32_t used = 0;
        for (std::size_t v = 0; v < n; ++v) {
            if (remap[v] == kNone) continue;
            remap[v] = used++;
            float color[4] = {1, 1, 1, 1};
            if (d.colors.size() >= n * 4)
                for (int c = 0; c < 4; ++c)
                    color[c] = std::round(std::clamp(d.colors[v * 4 + std::size_t(c)], 0.0f, 1.0f) * 255.0f) / 255.0f;
            add_vertex(source, data.uvs, data.colors,
                       {d.positions[v * 3], d.positions[v * 3 + 1], d.positions[v * 3 + 2]},
                       {d.normals[v * 3], d.normals[v * 3 + 1], d.normals[v * 3 + 2]}, d.uvs[v * 2], d.uvs[v * 2 + 1],
                       color);
        }
        sm.vertexCount = used;
        sm.firstIndex = std::uint32_t(data.indices.size());
        sm.indexCount = std::uint32_t(count);
        for (std::size_t i = first; i < first + count; ++i)
            data.indices.push_back(sm.firstVertex + (d.indices[i] < n ? remap[d.indices[i]] : 0u));
        data.vertices += used;
        data.sources.push_back(std::move(source));
        data.submeshes.push_back(std::move(sm));
    }
    data.wind = !d.windData.empty();
    return {};
}

Result<void> load_gltf(BakeModel::Data& data, const std::string& mesh, const ImportLimits& limits) {
    // Without Mesh3D the player has no glTF decoder (and draws no mesh to record).
    if (!feature_on(player_features(), Feature::Mesh3D)) {
        const Error e = feature_unavailable_error("Recording the model '" + mesh + "'", Feature::Mesh3D,
                                                  "the model from the recorded entities");
        return make_error(e.message, e.hint);
    }
    const std::string path = fs::normalize(mesh);
    auto bytes = fs::read_bytes(path);
    if (!bytes) return make_error(std::format("mesh '{}': {}", mesh, bytes.error().message), bytes.error().hint);
    PreparedMesh prepared;
    std::string error;
    if (!decode_gltf(path, bytes->data(), bytes->size(), prepared, error, limits, nullptr, true))
        return make_error(std::format("mesh '{}': {}", mesh, error),
                          "Fix the model (see the error above) or give the entity another mesh.");
    for (const std::string& name : prepared.morphNames) data.morphNames.push_back(name);
    for (PreparedPart& p : prepared.parts) {
        BakeSubmesh sm;
        sm.material = p.material.materialName;
        sm.baseColor = p.material.baseColor;
        if (p.material.hasPbr) {
            sm.metallic = p.material.metallic;
            sm.roughness = p.material.roughness;
        }
        const auto has = [](const PreparedTextureRef& t) { return t.kind != PreparedTextureRef::Kind::None; };
        sm.ownTexture = has(p.base) || has(p.normal) || has(p.metalRough) || has(p.emissive);
        const Color& e = p.material.emissiveFactor;
        sm.ownFinish = e.r > 0 || e.g > 0 || e.b > 0 || p.material.doubleSided || p.material.blended ||
                       p.material.alphaClip;
        BakeSource source;
        if (p.skin.size() == p.verts.size()) source.skin = std::move(p.skin);
        source.skinIndex = p.skinIndex;
        source.morph = p.morph;
        data.wind = data.wind || !p.color1.empty();
        add_part(data, std::move(sm), p.verts, p.idx, std::move(source));
    }
    return {};
}

}  // namespace

Result<BakeModel> BakeModel::load(const World& world, const std::string& mesh, const ImportLimits& limits) {
    auto data = std::make_shared<Data>();
    std::vector<MeshVertex> verts;
    std::vector<std::uint32_t> idx;
    if (starts_with(mesh, "voxel:"))
        return make_error(std::format("'{}' is a voxel chunk: the renderer meshes it on the GPU side only", mesh),
                          "Voxel volumes cannot be recorded into a geometry cache.");
    if (MeshStore::is_id(mesh)) {
        if (auto r = load_procedural(*data, world, mesh); !r) return make_error(r.error().message, r.error().hint);
    } else if (build_primitive(mesh, verts, idx)) {
        add_part(*data, BakeSubmesh{}, verts, idx, BakeSource{});
    } else {
        const std::string ext = to_lower(fs::extension(mesh));
        if (ext != ".gltf" && ext != ".glb")
            return make_error(std::format("mesh '{}' is not a primitive, a \"mesh:N\" or a .gltf/.glb file", mesh),
                              "Use cube, sphere, plane, cylinder, capsule, cone, quad or a model file.");
        if (auto r = load_gltf(*data, mesh, limits); !r) return make_error(r.error().message, r.error().hint);
    }
    if (data->vertices == 0 || data->indices.empty())
        return make_error(std::format("mesh '{}' has no triangles", mesh), "Give the entity a mesh with geometry.");
    BakeModel model;
    model.data_ = std::move(data);
    return model;
}

std::size_t BakeModel::vertex_count() const {
    return data_->vertices;
}
const std::vector<BakeSubmesh>& BakeModel::submeshes() const {
    return data_->submeshes;
}
const std::vector<float>& BakeModel::uvs() const {
    return data_->uvs;
}
const std::vector<float>& BakeModel::colors() const {
    return data_->colors;
}
const std::vector<std::uint32_t>& BakeModel::indices() const {
    return data_->indices;
}
bool BakeModel::wind_data() const {
    return data_->wind;
}

void BakeModel::pose(const Animator* animator, const MorphWeights* weights, std::vector<float>& positions,
                     std::vector<float>& normals) const {
    positions.resize(data_->vertices * 3);
    normals.resize(data_->vertices * 3);
    std::vector<float> scratch, rows;
    std::size_t out = 0;
    for (const BakeSource& s : data_->sources) {
        const std::uint32_t count = std::uint32_t(s.positions.size());
        // The morph targets the draw would blend (every kept target may have a weight; the largest kMorphMaxActive are used).
        MorphActive active;
        const MorphData* md = s.morph.get();
        if (md && md->vertices == int(count)) {
            MorphNameMap map;
            morph_pick_part(weights, data_->morphNames, *md, std::min(md->targets, kMorphMaxTargets), kMorphMaxActive,
                            &map, scratch, active);
        }
        const bool skinned = animator && !animator->palette.empty() && !s.skin.empty();
        std::uint32_t joints = 0;
        if (skinned) {
            const std::vector<Mat4>& palette = palette_of(*animator, s.skinIndex);
            joints = rt_skin_palette_joints(palette.size());
            rows.resize(std::size_t(joints) * 12);
            rt_skin_pack_palette(palette, rows.data());
        }
        for (std::uint32_t v = 0; v < count; ++v, ++out) {
            Vec3 p = s.positions[v], n = s.normals[v];
            for (int k = 0; k < active.count; ++k) {
                const std::size_t at = (std::size_t(active.target[std::size_t(k)]) * count + v) * 3;
                const float w = active.weight[std::size_t(k)];
                if (at + 2 < md->positions.size())
                    p += Vec3{md->positions[at], md->positions[at + 1], md->positions[at + 2]} * w;
                if (md->hasNormals && at + 2 < md->normals.size())
                    n += Vec3{md->normals[at], md->normals[at + 1], md->normals[at + 2]} * w;
            }
            if (skinned) {
                const SkinVertex& skin = s.skin[v];
                // The blended 3x4 matrix, for the normal (rt_skin_position does the same sum for the position).
                float r[3][4] = {};
                for (int i = 0; i < 4; ++i) {
                    const std::uint32_t j = std::uint32_t(skin_joint(skin, i));
                    const float w = skin_weight(skin, i);
                    for (int row = 0; row < 3; ++row)
                        for (int c = 0; c < 4; ++c)
                            r[row][c] +=
                                (j < joints ? rows[(j * 3 + std::uint32_t(row)) * 4 + std::uint32_t(c)]
                                            : float(row == c)) *
                                w;
                }
                p = rt_skin_position(p, skin, rows.data(), joints);
                // The normal as the vertex stage turns it: by the cofactor matrix, with the sign of the determinant.
                const Vec3 a{r[0][0], r[0][1], r[0][2]}, b{r[1][0], r[1][1], r[1][2]}, c{r[2][0], r[2][1], r[2][2]};
                const Vec3 bc = cross(b, c), ca = cross(c, a), ab = cross(a, b);
                const float sign = dot(a, bc) < 0.0f ? -1.0f : 1.0f;
                n = Vec3{dot(bc, n), dot(ca, n), dot(ab, n)} * sign;
            }
            const float len = std::sqrt(dot(n, n));
            n = len > 1e-12f ? n * (1.0f / len) : Vec3{0, 1, 0};
            positions[out * 3] = p.x;
            positions[out * 3 + 1] = p.y;
            positions[out * 3 + 2] = p.z;
            normals[out * 3] = n.x;
            normals[out * 3 + 1] = n.y;
            normals[out * 3 + 2] = n.z;
        }
    }
}

}  // namespace fa::render
