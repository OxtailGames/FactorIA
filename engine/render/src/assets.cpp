// Texture + mesh caches, procedural primitives and glTF loading.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <format>

#include <cgltf.h>

#include "fa/core/asset_manifest.h"
#include "fa/core/features.h"
#include "fa/core/load_trace.h"
#include "fa/core/fs.h"
#include "fa/core/image_exr.h"
#include "fa/core/image_float.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/render/cube_lut.h"
#include "fa/render/hdri.h"
#include "fa/scene/gltf_file.h"
#include "fa/scene/material_layers.h"
#include "fa/scene/mesh_geometry.h"
#include "fa/scene/skeleton.h"
#include "fa/scene/world_canvas.h"
#include "decal_atlas.h"
#include "geo_cache_draw.h"
#include "geometry_pool.h"
#include "assets_streaming.h"
#include "assets_virtual.h"
#include "streaming_wants.h"
#include "ktx2_levels.h"
#include "morph.h"
#include "fa/core/image_tools.h"
#include "morph.h"
#include "render_internal.h"

namespace fa::render {

// ---------------------------------------------------------------------------
// Procedural primitives
// ---------------------------------------------------------------------------
namespace {

void add_face(std::vector<MeshVertex>& v, std::vector<std::uint32_t>& idx, Vec3 n, Vec3 r, Vec3 u, Vec3 center,
              float half) {
    auto base = std::uint32_t(v.size());
    const Vec2 uvs[4] = {{0, 1}, {1, 1}, {1, 0}, {0, 0}};
    const float sx[4] = {-1, 1, 1, -1}, sy[4] = {-1, -1, 1, 1};
    for (int i = 0; i < 4; ++i) {
        Vec3 p = center + r * (sx[i] * half) + u * (sy[i] * half);
        v.push_back({p.x, p.y, p.z, n.x, n.y, n.z, uvs[i].x, uvs[i].y});
    }
    idx.insert(idx.end(), {base, base + 1, base + 2, base, base + 2, base + 3});
}

// Makes every triangle counter-clockwise when seen from the side its vertex normals point to.
void fix_winding(const std::vector<MeshVertex>& v, std::vector<std::uint32_t>& idx) {
    for (std::size_t i = 0; i + 2 < idx.size(); i += 3) {
        const MeshVertex &a = v[idx[i]], &b = v[idx[i + 1]], &c = v[idx[i + 2]];
        Vec3 pa{a.px, a.py, a.pz}, pb{b.px, b.py, b.pz}, pc{c.px, c.py, c.pz};
        Vec3 fn = cross(pb - pa, pc - pa);
        Vec3 vn{a.nx + b.nx + c.nx, a.ny + b.ny + c.ny, a.nz + b.nz + c.nz};
        if (dot(fn, vn) < 0.0f) std::swap(idx[i + 1], idx[i + 2]);
    }
}

void add_revolved(std::vector<MeshVertex>& v, std::vector<std::uint32_t>& idx, int segments,
                  const std::vector<Vec3>& rings /* x = radius, y = height, z = v coordinate */,
                  const std::vector<Vec2>& ringNormals /* x = radial, y = vertical */) {
    auto base = std::uint32_t(v.size());
    for (std::size_t r = 0; r < rings.size(); ++r) {
        for (int s = 0; s <= segments; ++s) {
            float a = float(s) / float(segments) * kTau;
            float ca = std::cos(a), sa = std::sin(a);
            Vec3 n = normalize(Vec3{ringNormals[r].x * ca, ringNormals[r].y, ringNormals[r].x * sa});
            v.push_back(
                {rings[r].x * ca, rings[r].y, rings[r].x * sa, n.x, n.y, n.z, float(s) / float(segments), rings[r].z});
        }
    }
    for (std::size_t r = 0; r + 1 < rings.size(); ++r) {
        for (int s = 0; s < segments; ++s) {
            std::uint32_t a = base + std::uint32_t(r) * (segments + 1) + s;
            std::uint32_t b = a + segments + 1;
            idx.insert(idx.end(), {a, b, a + 1, a + 1, b, b + 1});
        }
    }
}

void add_disc(std::vector<MeshVertex>& v, std::vector<std::uint32_t>& idx, int segments, float radius, float y,
              float ny) {
    auto base = std::uint32_t(v.size());
    v.push_back({0, y, 0, 0, ny, 0, 0.5f, 0.5f});
    for (int s = 0; s <= segments; ++s) {
        float a = float(s) / float(segments) * kTau;
        float ca = std::cos(a), sa = std::sin(a);
        v.push_back({radius * ca, y, radius * sa, 0, ny, 0, 0.5f + 0.5f * ca, 0.5f + 0.5f * sa});
    }
    for (int s = 0; s < segments; ++s)
        idx.insert(idx.end(), {base, base + 1 + std::uint32_t(s), base + 2 + std::uint32_t(s)});
}

}  // namespace

// Tangents from the UVs, per triangle and averaged over the vertex (the MikkTSpace idea without its vertex splitting):
// tangent = direction of growing u, bitangent = direction of growing v with v up (glTF flips the image's v), handedness w
// from the sign of cross(normal, tangent) . bitangent. Triangles without a UV area add nothing.
void generate_tangents(std::vector<MeshVertex>& v, const std::vector<std::uint32_t>& idx) {
    std::vector<Vec3> tan(v.size()), bit(v.size());
    for (std::size_t i = 0; i + 2 < idx.size(); i += 3) {
        const MeshVertex &a = v[idx[i]], &b = v[idx[i + 1]], &c = v[idx[i + 2]];
        Vec3 e1{b.px - a.px, b.py - a.py, b.pz - a.pz}, e2{c.px - a.px, c.py - a.py, c.pz - a.pz};
        float du1 = b.u - a.u, du2 = c.u - a.u;
        float dv1 = a.v - b.v, dv2 = a.v - c.v;  // v up
        float det = du1 * dv2 - du2 * dv1;
        if (std::fabs(det) < 1e-12f) continue;
        float r = 1.0f / det;
        Vec3 t = (e1 * dv2 - e2 * dv1) * r;
        Vec3 bt = (e2 * du1 - e1 * du2) * r;
        for (std::uint32_t k : {idx[i], idx[i + 1], idx[i + 2]}) {
            tan[k] = tan[k] + t;
            bit[k] = bit[k] + bt;
        }
    }
    for (std::size_t i = 0; i < v.size(); ++i) {
        MeshVertex& x = v[i];
        Vec3 n = normalize(Vec3{x.nx, x.ny, x.nz});
        const float tl = length(tan[i]);
        Vec3 t = tl > 0.0f ? tan[i] / tl : Vec3{};
        t = t - n * dot(n, t);
        if (length(t) < 1e-3f) {  // no usable UVs (or a tangent along the normal): any direction across the normal
            t = std::fabs(n.y) < 0.9f ? cross(Vec3{0, 1, 0}, n) : cross(Vec3{1, 0, 0}, n);
        }
        t = normalize(t);
        x.tx = t.x;
        x.ty = t.y;
        x.tz = t.z;
        x.tw = dot(cross(n, t), bit[i]) < 0.0f ? -1.0f : 1.0f;
    }
}

bool build_primitive(const std::string& rawName, std::vector<MeshVertex>& v, std::vector<std::uint32_t>& idx) {
    std::string name = to_lower(rawName);
    v.clear();
    idx.clear();
    const float h = 0.5f;
    if (name == "cube") {
        add_face(v, idx, {0, 0, 1}, {1, 0, 0}, {0, 1, 0}, {0, 0, h}, h);
        add_face(v, idx, {0, 0, -1}, {-1, 0, 0}, {0, 1, 0}, {0, 0, -h}, h);
        add_face(v, idx, {1, 0, 0}, {0, 0, -1}, {0, 1, 0}, {h, 0, 0}, h);
        add_face(v, idx, {-1, 0, 0}, {0, 0, 1}, {0, 1, 0}, {-h, 0, 0}, h);
        add_face(v, idx, {0, 1, 0}, {1, 0, 0}, {0, 0, -1}, {0, h, 0}, h);
        add_face(v, idx, {0, -1, 0}, {1, 0, 0}, {0, 0, 1}, {0, -h, 0}, h);
    } else if (name == "plane") {
        add_face(v, idx, {0, 1, 0}, {1, 0, 0}, {0, 0, -1}, {0, 0, 0}, h);
    } else if (name == "quad") {
        add_face(v, idx, {0, 0, 1}, {1, 0, 0}, {0, 1, 0}, {0, 0, 0}, h);
    } else if (name == "sphere") {
        const int seg = 32, rings = 16;
        std::vector<Vec3> r;
        std::vector<Vec2> n;
        for (int i = 0; i <= rings; ++i) {
            float t = float(i) / float(rings) * kPi;
            r.push_back({std::sin(t) * h, std::cos(t) * h, float(i) / float(rings)});
            n.push_back({std::sin(t), std::cos(t)});
        }
        add_revolved(v, idx, seg, r, n);
    } else if (name == "cylinder") {
        const int seg = 32;
        add_revolved(v, idx, seg, {{h, h, 0.0f}, {h, -h, 1.0f}}, {{1, 0}, {1, 0}});
        add_disc(v, idx, seg, h, h, 1.0f);
        add_disc(v, idx, seg, h, -h, -1.0f);
    } else if (name == "capsule") {
        const int seg = 32, half = 8;
        std::vector<Vec3> r;
        std::vector<Vec2> n;
        for (int i = 0; i <= half; ++i) {  // top hemisphere
            float t = float(i) / float(half) * (kPi * 0.5f);
            r.push_back({std::sin(t) * h, std::cos(t) * h + 0.5f, float(i) / float(2 * half + 2)});
            n.push_back({std::sin(t), std::cos(t)});
        }
        for (int i = 0; i <= half; ++i) {  // bottom hemisphere
            float t = kPi * 0.5f + float(i) / float(half) * (kPi * 0.5f);
            r.push_back({std::sin(t) * h, std::cos(t) * h - 0.5f, float(half + 1 + i) / float(2 * half + 2)});
            n.push_back({std::sin(t), std::cos(t)});
        }
        add_revolved(v, idx, seg, r, n);
    } else if (name == "cone") {
        const int seg = 32;
        float slope = h / 1.0f;  // radius / height
        Vec2 sn = {1.0f, slope};
        add_revolved(v, idx, seg, {{0.0f, h, 0.0f}, {h, -h, 1.0f}}, {sn, sn});
        add_disc(v, idx, seg, h, -h, -1.0f);
    } else {
        return false;
    }
    fix_winding(v, idx);
    generate_tangents(v, idx);
    return true;
}

namespace {

void compute_bounds(const std::vector<MeshVertex>& v, Vec3& bmin, Vec3& bmax) {
    bmin = {1e30f, 1e30f, 1e30f};
    bmax = {-1e30f, -1e30f, -1e30f};
    for (const auto& x : v) {
        bmin = min(bmin, Vec3{x.px, x.py, x.pz});
        bmax = max(bmax, Vec3{x.px, x.py, x.pz});
    }
    if (v.empty()) bmin = bmax = {0, 0, 0};
}

// A buffer of immutable contents: a vertex buffer, or an index buffer when `index`.
// `accel` (ray tracing is on: Assets::set_accel_input) also lets an acceleration structure build read it. `storage` lets a compute shader
// read it too (the skinning kernel of the ray tracing scene reads the vertices and the skin weights of a skinned part). With
// no `data` the buffer is made empty, to be filled with stage_copy.
gpu::Buffer make_data_buffer(gpu::Device& device, const void* data, std::size_t bytes, const char* label,
                             bool index = false, bool accel = false, bool storage = false) {
    gpu::BufferDesc d;
    d.size = bytes;
    d.usage.vertexBuffer =
        !index;  // said, not implied: a backend that checks the usage of a bound buffer reads the flag
    d.usage.indexBuffer = index;
    d.usage.accelBuildInput = accel;
    d.usage.copySrc = accel;  // a ray hit reads a copy of it (rt_surfaces.h)
    d.usage.storageBuffer = storage;
    if (data)
        d.data = gpu::Range{data, bytes};
    else
        d.usage.copyDst = true;
    d.label = label;
    return device.make_buffer(d);
}

// A part whose data is in the shared buffers: the ranges it draws from.
void use_pooled(SubMesh& m, const GeometryPool::Mesh& pooled) {
    m.vb = pooled.vb;
    m.ib = pooled.ib;
    m.baseVertex = int(pooled.baseVertex);
    m.ibOffset = int(std::size_t(pooled.firstIndex) * sizeof(std::uint32_t));
    m.poolMesh = pooled.id;
    // The streams are ranges too; a part that is not pooled gets buffers of its own where its streams are made.
    const auto at = [&](PoolStream k) {
        return int(std::size_t(pooled.streamBase[std::size_t(k)]) * kPoolStreamStride[std::size_t(k)]);
    };
    m.uv1Vb = pooled.stream[std::size_t(PoolStream::Uv1)];
    m.uv1At = at(PoolStream::Uv1);
    m.color1Vb = pooled.stream[std::size_t(PoolStream::Color1)];
    m.color1At = at(PoolStream::Color1);
    m.windVb = pooled.stream[std::size_t(PoolStream::Wind)];
    m.windAt = at(PoolStream::Wind);
}

// `pool` and `list` (both or neither): the part goes to the shared buffers when they take it.
SubMesh upload_submesh(gpu::Device& device, const std::vector<MeshVertex>& v, const std::vector<std::uint32_t>& idx,
                       const char* label, bool accel = false, bool storage = false, GeometryPool* pool = nullptr,
                       gpu::CommandList* list = nullptr, const GeometryPool::Streams& streams = {}) {
    SubMesh m;
    std::optional<GeometryPool::Mesh> pooled;
    if (pool && list)
        pooled = pool->add(*list, v.data(), v.size(), idx.data(), idx.size(), device.frame_index(), streams);
    if (pooled) {
        use_pooled(m, *pooled);
    } else {
        m.vb = make_data_buffer(device, v.data(), v.size() * sizeof(MeshVertex), label, false, accel, storage);
        m.ib = make_data_buffer(device, idx.data(), idx.size() * sizeof(std::uint32_t), label, true, accel);
    }
    m.vertexCount = int(v.size());
    m.indexCount = int(idx.size());
    compute_bounds(v, m.bmin, m.bmax);
    if (accel)
        m.emitter = std::make_shared<const EmitterGeometry>(
            make_emitter_geometry(v.data(), sizeof(MeshVertex), v.size(), idx.data(), idx.size()));
    return m;
}

}  // namespace

void prepare_ray_part(RayPartData& data) { compute_bounds(data.vertices, data.bmin, data.bmax); }

// No emitter geometry: lights sample the meshes of the draws, never a proxy's.
SubMesh upload_ray_part(gpu::Device& device, const RayPartData& data, const char* label) {
    SubMesh m;
    m.vb =
        make_data_buffer(device, data.vertices.data(), data.vertices.size() * sizeof(MeshVertex), label, false, true);
    m.ib =
        make_data_buffer(device, data.indices.data(), data.indices.size() * sizeof(std::uint32_t), label, true, true);
    m.vertexCount = int(data.vertices.size());
    m.indexCount = int(data.indices.size());
    m.bmin = data.bmin;
    m.bmax = data.bmax;
    return m;
}

// ---------------------------------------------------------------------------
// glTF loader: decode_gltf (CPU, any thread) + MeshLoader::upload (GPU, main thread). A load on first use runs both at
// once; background loading runs the first on a job and the second when the main thread adopts the result.
// ---------------------------------------------------------------------------
namespace {

void generate_normals(std::vector<MeshVertex>& v, const std::vector<std::uint32_t>& idx) {
    for (auto& x : v) x.nx = x.ny = x.nz = 0;
    for (std::size_t i = 0; i + 2 < idx.size(); i += 3) {
        MeshVertex &a = v[idx[i]], &b = v[idx[i + 1]], &c = v[idx[i + 2]];
        Vec3 n = cross(Vec3{b.px - a.px, b.py - a.py, b.pz - a.pz}, Vec3{c.px - a.px, c.py - a.py, c.pz - a.pz});
        for (MeshVertex* m : {&a, &b, &c}) {
            m->nx += n.x;
            m->ny += n.y;
            m->nz += n.z;
        }
    }
    for (auto& x : v) {
        Vec3 n = normalize(Vec3{x.nx, x.ny, x.nz});
        if (length_sq(n) < 0.5f) n = {0, 1, 0};
        x.nx = n.x;
        x.ny = n.y;
        x.nz = n.z;
    }
}

// `uv1` and `color1` get TEXCOORD_1 (two floats per vertex) and COLOR_1 (packed like MeshVertex::color) when the
// primitive has them, the channels a material's "vertexAttributes" read; they stay empty otherwise.
bool read_primitive(const cgltf_primitive& prim, const Mat4& world, const Mat4& normalMat,
                    std::vector<MeshVertex>& verts, std::vector<std::uint32_t>& idx, std::vector<float>& uv1,
                    std::vector<std::uint32_t>& color1) {
    const cgltf_accessor *pos = nullptr, *nrm = nullptr, *uv = nullptr, *tng = nullptr, *col = nullptr;
    const cgltf_accessor *uvB = nullptr, *colB = nullptr;
    for (cgltf_size a = 0; a < prim.attributes_count; ++a) {
        const cgltf_attribute& at = prim.attributes[a];
        if (at.type == cgltf_attribute_type_position && at.index == 0)
            pos = at.data;
        else if (at.type == cgltf_attribute_type_normal && at.index == 0)
            nrm = at.data;
        else if (at.type == cgltf_attribute_type_texcoord && at.index == 0)
            uv = at.data;
        else if (at.type == cgltf_attribute_type_tangent && at.index == 0 && at.data->type == cgltf_type_vec4)
            tng = at.data;
        else if (at.type == cgltf_attribute_type_color && at.index == 0 &&
                 (at.data->type == cgltf_type_vec3 || at.data->type == cgltf_type_vec4))
            col = at.data;  // COLOR_0: multiplies the base color (rgb or rgba, floats or normalized integers)
        else if (at.type == cgltf_attribute_type_texcoord && at.index == 1)
            uvB = at.data;
        else if (at.type == cgltf_attribute_type_color && at.index == 1 &&
                 (at.data->type == cgltf_type_vec3 || at.data->type == cgltf_type_vec4))
            colB = at.data;
    }
    if (!pos) return false;
    if (uvB) {
        uv1.assign(pos->count * 2, 0.0f);
        for (cgltf_size i = 0; i < pos->count && i < uvB->count; ++i) cgltf_accessor_read_float(uvB, i, &uv1[i * 2], 2);
    }
    if (colB) {
        color1.assign(pos->count, 0xFFFFFFFFu);
        for (cgltf_size i = 0; i < pos->count && i < colB->count; ++i) {
            float c[4] = {1, 1, 1, 1};
            cgltf_accessor_read_float(colB, i, c, colB->type == cgltf_type_vec3 ? 3 : 4);
            color1[i] = pack_vertex_color(c[0], c[1], c[2], c[3]);
        }
    }
    verts.resize(pos->count);
    for (cgltf_size i = 0; i < pos->count; ++i) {
        float p[3] = {0, 0, 0};
        cgltf_accessor_read_float(pos, i, p, 3);
        Vec3 wp = world.transform_point({p[0], p[1], p[2]});
        MeshVertex& v = verts[i];
        v.px = wp.x;
        v.py = wp.y;
        v.pz = wp.z;
        float n[3] = {0, 1, 0};
        if (nrm) gltf_read_vec3(nrm, i, n);
        Vec3 wn = normalize(normalMat.transform_dir({n[0], n[1], n[2]}));
        v.nx = wn.x;
        v.ny = wn.y;
        v.nz = wn.z;
        float t[2] = {0, 0};
        if (uv) cgltf_accessor_read_float(uv, i, t, 2);
        v.u = t[0];
        v.v = t[1];
        float tn[4] = {1, 0, 0, 1};
        if (tng) cgltf_accessor_read_float(tng, i, tn, 4);
        Vec3 wt = normalize(world.transform_dir({tn[0], tn[1], tn[2]}));
        v.tx = wt.x;
        v.ty = wt.y;
        v.tz = wt.z;
        v.tw = tn[3] < 0.0f ? -1.0f : 1.0f;
        if (col) {
            float c[4] = {1, 1, 1, 1};
            cgltf_accessor_read_float(col, i, c, col->type == cgltf_type_vec3 ? 3 : 4);
            v.color = pack_vertex_color(c[0], c[1], c[2], c[3]);
        }
    }
    if (prim.indices) {
        idx.resize(prim.indices->count);
        for (cgltf_size i = 0; i < prim.indices->count; ++i)
            idx[i] = std::uint32_t(cgltf_accessor_read_index(prim.indices, i));
    } else {
        idx.resize(pos->count);
        for (cgltf_size i = 0; i < pos->count; ++i) idx[i] = std::uint32_t(i);
    }
    // Negative-determinant node transforms mirror the mesh: flip winding to keep faces outward.
    Vec3 c0{world.at(0, 0), world.at(0, 1), world.at(0, 2)};
    Vec3 c1{world.at(1, 0), world.at(1, 1), world.at(1, 2)};
    Vec3 c2{world.at(2, 0), world.at(2, 1), world.at(2, 2)};
    const bool mirrored = dot(cross(c0, c1), c2) < 0.0f;
    if (mirrored) {
        for (std::size_t i = 0; i + 2 < idx.size(); i += 3) std::swap(idx[i + 1], idx[i + 2]);
        for (auto& v : verts) v.tw = -v.tw;
    }
    if (!nrm) generate_normals(verts, idx);
    if (!tng) generate_tangents(verts, idx);
    return !idx.empty();
}

PreparedTextureRef image_ref(const cgltf_image& img, const std::string& dir, const ImportLimits& limits) {
    PreparedTextureRef r;
    if (img.buffer_view) {
        // cgltf_buffer_view_data: the decoded bytes of a compressed view, or NULL when its buffer has no data (the fallback buffer
        // of a compressed file).
        const auto* bytes = static_cast<const std::uint8_t*>(cgltf_buffer_view_data(img.buffer_view));
        std::string name = std::format("<gltf-embedded:{}>", img.name ? img.name : "image");
        if (!bytes) {
            r.kind = PreparedTextureRef::Kind::Missing;
            r.name = std::move(name);
            r.error = "the picture is stored in a buffer view that has no data";
            r.hint = "A buffer view compressed with EXT_meshopt_compression holds vertex or index streams, not "
                     "pictures. Store "
                     "the picture in an uncompressed view or in its own file.";
            return r;
        }
        auto decoded = decode_image(bytes, img.buffer_view->size, limits, img.name ? img.name : "<gltf-embedded>");
        if (!decoded) {
            r.kind = PreparedTextureRef::Kind::Missing;
            r.name = std::move(name);
            r.error = decoded.error().message;
            r.hint = decoded.error().hint;
            return r;
        }
        r.kind = PreparedTextureRef::Kind::Image;
        r.name = std::move(name);
        r.image = std::make_shared<const Image>(std::move(*decoded));
        return r;
    }
    if (img.uri) {
        std::string uri = img.uri;
        if (uri.rfind("data:", 0) == 0) {
            auto comma = uri.find(',');
            if (comma != std::string::npos) {
                auto raw = base64_decode(std::string_view(uri).substr(comma + 1));
                auto decoded = decode_image(raw.data(), raw.size(), limits, "<gltf-data-uri>");
                if (decoded) {
                    r.kind = PreparedTextureRef::Kind::Image;
                    r.name = "<gltf-data-uri>";
                    r.image = std::make_shared<const Image>(std::move(*decoded));
                    return r;
                }
            }
            r.kind = PreparedTextureRef::Kind::Missing;
            return r;
        }
        std::vector<char> buf(uri.begin(), uri.end());
        buf.push_back('\0');
        cgltf_decode_uri(buf.data());
        uri = buf.data();
        r.kind = PreparedTextureRef::Kind::Path;
        r.path = dir.empty() ? uri : fs::join(dir, uri);
    }
    return r;
}

// The layers of a glTF material, worked out once per material (the parts that share it share the packed maps).
struct LayerCache {
    struct Entry {
        MaterialLayers layers;
        int packed = 0;
        PreparedTextureRef occlusion, metalRough;  // the composites, when packed != 0
    };
    std::map<const cgltf_material*, Entry> byMaterial;
};

// The five layer extensions of `mat`: their factors, and their textures packed into the occlusion and metallic-roughness maps
// of `part` (pack_layer_textures). Reads the extension once per material; later parts copy the result.
void prepare_layers(const cgltf_material* mat, const cgltf_data* data, const std::string& path, const std::string& dir,
                    PreparedPart& part, LayerCache& cache, std::vector<std::string>& warnings,
                    const ImportLimits& limits) {
    auto it = cache.byMaterial.find(mat);
    if (it == cache.byMaterial.end()) {
        LayerCache::Entry e;
        const std::string what = std::format(
            "{}: material '{}'", path, mat->name && *mat->name ? mat->name : std::format("#{}", mat - data->materials));
        read_material_layers(*mat, what, e.layers, warnings, data);
        LayerTextureRefs refs;
        auto ref = [&](const cgltf_texture_view& v, PreparedTextureRef& out) {
            if (v.texture && v.texture->image) out = image_ref(*v.texture->image, dir, limits);
        };
        if (mat->has_clearcoat) {
            ref(mat->clearcoat.clearcoat_texture, refs.clearcoat);
            ref(mat->clearcoat.clearcoat_roughness_texture, refs.clearcoatRoughness);
            ref(mat->clearcoat.clearcoat_normal_texture, refs.clearcoatNormal);
        }
        if (mat->has_sheen) {
            ref(mat->sheen.sheen_color_texture, refs.sheenColor);
            ref(mat->sheen.sheen_roughness_texture, refs.sheenRoughness);
        }
        if (mat->has_anisotropy) ref(mat->anisotropy.anisotropy_texture, refs.anisotropy);
        if (mat->has_specular) {
            ref(mat->specular.specular_texture, refs.specular);
            ref(mat->specular.specular_color_texture, refs.specularColor);
        }
        // The transmission and the volume have no free channel in the maps a part binds: their factors alone are used.
        auto unused = [&](const cgltf_texture_view& v, const char* name, const char* instead) {
            if (v.texture && v.texture->image)
                warnings.push_back(std::format("{}: {} is not used ({}).", what, name, instead));
        };
        if (mat->has_transmission)
            unused(mat->transmission.transmission_texture, "transmissionTexture",
                   "transmissionFactor is used for the whole surface");
        if (mat->has_volume)
            unused(mat->volume.thickness_texture, "thicknessTexture", "thicknessFactor is used for the whole surface");
        if (refs.any()) {
            e.occlusion = part.occlusion;
            e.metalRough = part.metalRough;
            e.packed = pack_layer_textures(refs, what, std::format("<gltf-layers:{}:{}>", path, mat - data->materials),
                                           e.occlusion, e.metalRough, warnings, limits);
        }
        it = cache.byMaterial.emplace(mat, std::move(e)).first;
    }
    const LayerCache::Entry& e = it->second;
    part.material.layers = e.layers;
    part.material.layersPacked = e.packed;
    if (e.packed & 1) part.occlusion = e.occlusion;
    if (e.packed & 2) part.metalRough = e.metalRough;
}

void prepare_material(const cgltf_material* mat, const cgltf_data* data, const std::string& path,
                      const std::string& dir, PreparedPart& part, LayerCache& cache, std::vector<std::string>& warnings,
                      const ImportLimits& limits) {
    if (!mat) return;
    SubMesh& sm = part.material;
    sm.materialName = gltf_name(mat->name);  // the same text MeshRenderer.materials and materialColors name
    sm.gltfMaterial = int(mat - data->materials);
    sm.doubleSided = mat->double_sided;
    sm.blended = mat->alpha_mode == cgltf_alpha_mode_blend;
    sm.alphaClip = mat->alpha_mode == cgltf_alpha_mode_mask;
    if (sm.alphaClip)  // glTF: 0.5 when absent; a value outside 0..1 or not finite is the file's mistake
        sm.alphaCutoff = std::isfinite(mat->alpha_cutoff) ? std::clamp(mat->alpha_cutoff, 0.0f, 1.0f) : 0.5f;
    if (mat->has_pbr_metallic_roughness) {
        const auto& pbr = mat->pbr_metallic_roughness;
        sm.baseColor = Color{pbr.base_color_factor[0], pbr.base_color_factor[1], pbr.base_color_factor[2],
                             pbr.base_color_factor[3]};
        const cgltf_texture* tex = pbr.base_color_texture.texture;
        if (tex && tex->image) part.base = image_ref(*tex->image, dir, limits);
        sm.hasPbr = true;
        sm.metallic = pbr.metallic_factor;
        sm.roughness = pbr.roughness_factor;
        const cgltf_texture* mr = pbr.metallic_roughness_texture.texture;
        if (mr && mr->image) part.metalRough = image_ref(*mr->image, dir, limits);
    }
    const cgltf_texture* nt = mat->normal_texture.texture;
    if (nt && nt->image) {
        part.normal = image_ref(*nt->image, dir, limits);
        sm.normalScale = mat->normal_texture.scale;
    }
    const cgltf_texture* ot = mat->occlusion_texture.texture;
    if (ot && ot->image) {
        part.occlusion = image_ref(*ot->image, dir, limits);
        sm.occlusionStrength = mat->occlusion_texture.scale;
    }
    const cgltf_texture* et = mat->emissive_texture.texture;
    if (et && et->image) part.emissive = image_ref(*et->image, dir, limits);
    float strength = mat->has_emissive_strength ? mat->emissive_strength.emissive_strength : 1.0f;
    sm.emissiveFactor = Color{mat->emissive_factor[0] * strength, mat->emissive_factor[1] * strength,
                              mat->emissive_factor[2] * strength, 1.0f};
    // The hair factors are no extension: they travel in the material's extras (factoriaHair), so a material with extras reads them too.
    if (mat->has_clearcoat || mat->has_sheen || mat->has_anisotropy || mat->has_specular || mat->has_ior ||
        mat->extras.start_offset != mat->extras.end_offset)
        prepare_layers(mat, data, path, dir, part, cache, warnings, limits);
}

// Gives a part of a skinned glTF node its joints and weights (vertex buffer 2). Each part is drawn with the palette of its
// own skin; a skin with more than kMaxSkinJoints (kSkinMaxJoints) joints is not drawn skinned, so the part stays in bind pose.
void prepare_skin(const std::string& path, std::shared_ptr<const SkeletonAsset>& skeleton, int node, int primitive,
                  PreparedPart& part, std::vector<std::string>& warnings, const ImportLimits& limits) {
    if (!skeleton) {
        auto r = load_skeleton(path, limits);
        if (!r) return;
        skeleton = *r;
    }
    const std::size_t vertexCount = part.verts.size();
    for (const SkinVertices& sv : skeleton->skinVertices) {
        if (sv.node != node || sv.primitive != primitive || sv.joints.size() != vertexCount) continue;
        const std::size_t joints = skeleton->skins[std::size_t(sv.skin)].joints.size();
        if (joints > std::size_t(kMaxSkinJoints)) {
            warnings.push_back(
                std::format("{}: the skin has {} joints - drawn in bind pose, not animated. Skinning supports skins "
                            "with at most {} joints; re-export the model with fewer joints.",
                            path, joints, kMaxSkinJoints));
            return;
        }
        if (sv.wide()) {
            part.skinWide.resize(vertexCount);
            for (std::size_t i = 0; i < vertexCount; ++i) {
                std::array<int, kSkinMaxInfluences> joint{};
                std::array<float, kSkinMaxInfluences> weight{};
                for (int k = 0; k < kSkinMaxInfluences; ++k) {
                    joint[std::size_t(k)] = sv.joint(i, k);
                    weight[std::size_t(k)] = sv.weight(i, k);
                }
                part.skinWide[i] = pack_skin_vertex_wide(joint, weight);
            }
        } else {
            part.skin.resize(vertexCount);
            for (std::size_t i = 0; i < vertexCount; ++i)
                for (int k = 0; k < 4; ++k)
                    set_skin_influence(part.skin[i], k, sv.joints[i][std::size_t(k)], sv.weights[i][std::size_t(k)]);
        }
        part.skinIndex = sv.skin;
        part.skinJoints = int(joints);
        return;
    }
}

// The morph targets of one primitive (M108.1): the POSITION, NORMAL and TANGENT deltas of every target, put through the same
// transforms as the vertices (positions and tangents by the linear part of `world`, normals by `normalMat`; no translation).
// `unpack_floats` applies sparse accessors. `targets` is the mesh's count (at most kMorphMaxTargets); a target without an
// attribute has zero deltas. Null when the primitive has no usable targets.
std::shared_ptr<const MorphData> read_morphs(const cgltf_primitive& prim, std::size_t vertexCount, int targets,
                                             const std::vector<std::string>& names, const std::vector<float>& defaults,
                                             const Mat4& world, const Mat4& normalMat, const std::string& what,
                                             std::vector<std::string>& warnings) {
    auto md = std::make_shared<MorphData>();
    md->names = names;
    md->targets = targets;
    md->vertices = int(vertexCount);
    md->defaultWeights = defaults;
    const std::size_t per = vertexCount * 3;
    // read_primitive normalises the transformed base normal and tangent; the deltas of those two are divided by the same length
    // per vertex, so a blend stays consistent under a node scale (a missing base attribute is generated unit length: factor 1).
    const cgltf_accessor *baseNrm = nullptr, *baseTng = nullptr;
    for (cgltf_size a = 0; a < prim.attributes_count; ++a) {
        const cgltf_attribute& at = prim.attributes[a];
        if (at.type == cgltf_attribute_type_normal && at.index == 0) baseNrm = at.data;
        if (at.type == cgltf_attribute_type_tangent && at.index == 0 && at.data->type == cgltf_type_vec4)
            baseTng = at.data;
    }
    auto inverse_length = [&](const cgltf_accessor* base, bool isNormal, std::size_t i) {
        if (!base || i >= base->count) return 1.0f;
        float v[4] = {0, 0, 0, 1};
        if (isNormal) {
            v[1] = 1;
            gltf_read_vec3(base, i, v);
        } else {
            cgltf_accessor_read_float(base, i, v, 4);
        }
        const float len = length((isNormal ? normalMat : world).transform_dir({v[0], v[1], v[2]}));
        return len > 1e-20f ? 1.0f / len : 1.0f;
    };
    md->positions.assign(per * std::size_t(targets), 0.0f);
    std::vector<float> tmp(per);
    for (int t = 0; t < targets; ++t) {
        const cgltf_morph_target& mt = prim.targets[t];
        for (cgltf_size a = 0; a < mt.attributes_count; ++a) {
            const cgltf_attribute& at = mt.attributes[a];
            const bool isPos = at.type == cgltf_attribute_type_position, isNrm = at.type == cgltf_attribute_type_normal,
                       isTan = at.type == cgltf_attribute_type_tangent;
            if (!(isPos || isNrm || isTan) || at.index != 0 || !at.data) continue;
            if (at.data->type != cgltf_type_vec3 || at.data->count != vertexCount) {
                warnings.push_back(
                    std::format("{}: morph target {} has a {} accessor that is not a VEC3 of {} elements; "
                                "ignored",
                                what, t, isPos ? "POSITION" : (isNrm ? "NORMAL" : "TANGENT"), vertexCount));
                continue;
            }
            std::fill(tmp.begin(), tmp.end(), 0.0f);
            cgltf_accessor_unpack_floats(at.data, tmp.data(), per);
            std::vector<float>& dst = isPos ? md->positions : (isNrm ? md->normals : md->tangents);
            if (!isPos && dst.empty()) dst.assign(per * std::size_t(targets), 0.0f);
            if (isNrm) md->hasNormals = true;
            if (isTan) md->hasTangents = true;
            const Mat4& m = isNrm ? normalMat : world;
            float* out = dst.data() + per * std::size_t(t);
            for (std::size_t i = 0; i < vertexCount; ++i) {
                Vec3 d = m.transform_dir({tmp[i * 3], tmp[i * 3 + 1], tmp[i * 3 + 2]});
                if (!isPos) d = d * inverse_length(isNrm ? baseNrm : baseTng, isNrm, i);
                out[i * 3] = d.x;
                out[i * 3 + 1] = d.y;
                out[i * 3 + 2] = d.z;
            }
        }
    }
    return md;
}

}  // namespace

bool decode_gltf(const std::string& path, const std::uint8_t* bytes, std::size_t size, PreparedMesh& out,
                 std::string& error, const ImportLimits& limits, bool* limitRefusal, bool readMorphs) {
    if (limitRefusal) *limitRefusal = false;
    if (auto fit = gltf_check_limits(bytes, size, path, limits);
        !fit) {  // the counts the file declares, before cgltf reads them
        if (limitRefusal) *limitRefusal = is_import_limit_error(fit.error());  // before the hint joins the message
        error = fit.error().message + " " + fit.error().hint;
        return false;
    }
    cgltf_options opts{};
    gltf_use_fs(opts);
    cgltf_data* data = nullptr;
    cgltf_result r = cgltf_parse(&opts, bytes, size, &data);
    if (r != cgltf_result_success) {
        error = std::format(
            "cgltf could not parse '{}' (error code {}). The file must be a valid glTF 2.0 (.gltf or .glb) file.", path,
            int(r));
        return false;
    }
    struct Guard {
        cgltf_data* d;
        ~Guard() { cgltf_free(d); }
    } guard{data};
    if (auto sizes = gltf_check_buffer_sizes(data, path); !sizes) {
        error = sizes.error().message + ". " + sizes.error().hint;
        return false;
    }
    r = cgltf_load_buffers(&opts, data, path.c_str());
    if (r != cgltf_result_success) {
        error = std::format("cannot load the buffers referenced by '{}' (cgltf error {}). External .bin files must sit "
                            "next to the .gltf and be inside the project.",
                            path, int(r));
        return false;
    }
    if (auto packed = gltf_decode_compressed(data, path, limits); !packed) {
        error = packed.error().message + " " + packed.error().hint;
        return false;
    }
    if (auto sound = gltf_check(data, path); !sound) {
        error = sound.error().message + " " + sound.error().hint;
        return false;
    }
    const std::string dir = fs::parent(path);
    std::shared_ptr<const SkeletonAsset> skeleton;
    LayerCache layerCache;
    out.bmin = {1e30f, 1e30f, 1e30f};
    out.bmax = {-1e30f, -1e30f, -1e30f};
    std::uint64_t morphBytes = 0;  // the delta floats read so far, against importLimits.maxDecompressedBytes
    for (cgltf_size ni = 0; ni < data->nodes_count; ++ni) {
        const cgltf_node& node = data->nodes[ni];
        if (!node.mesh) continue;
        Mat4 world;
        cgltf_node_transform_world(&node, world.m);
        // glTF: the transform of a skinned mesh node is ignored (the joints place the mesh); it is drawn in bind pose.
        // A rigid part keeps its node transform: the importer's rigid skin (skeleton.cpp) moves it with its animated node.
        if (node.skin) world = Mat4::identity();
        Mat4 normalMat = world.inverse().transposed();
        for (cgltf_size pi = 0; pi < node.mesh->primitives_count; ++pi) {
            const cgltf_primitive& prim = node.mesh->primitives[pi];
            if (prim.type != cgltf_primitive_type_triangles) {
                out.warnings.push_back(std::format("{}: mesh '{}' primitive {} uses a non-triangle mode; skipped", path,
                                                   node.mesh->name ? node.mesh->name : "?", pi));
                continue;
            }
            PreparedPart part;
            if (!read_primitive(prim, world, normalMat, part.verts, part.idx, part.uv1, part.color1)) continue;
            compute_bounds(part.verts, part.material.bmin, part.material.bmax);
            part.material.hasUv = false;
            for (cgltf_size a = 0; a < prim.attributes_count; ++a) {
                if (prim.attributes[a].type == cgltf_attribute_type_texcoord && prim.attributes[a].index == 0)
                    part.material.hasUv = true;
            }
            if (readMorphs && prim.targets_count > 0) {
                const std::string what = std::format("{}: mesh '{}'", path, node.mesh->name ? node.mesh->name : "?");
                // All primitives of a mesh share its target list (glTF), the first primitive's count is the mesh's.
                const cgltf_size meshTargets = node.mesh->primitives[0].targets_count;
                if (prim.targets_count != meshTargets) {
                    out.warnings.push_back(
                        std::format("{} primitive {} has {} morph targets, the mesh has {}; its morph "
                                    "targets are dropped. Export every primitive with the same targets.",
                                    what, pi, prim.targets_count, meshTargets));
                } else {
                    int targets = int(meshTargets);
                    if (targets > kMorphMaxTargets) {
                        out.warnings.push_back(std::format("{} has {} morph targets; the renderer keeps at most {}, so "
                                                           "the first {} are kept. Remove the rest or split the mesh.",
                                                           what, targets, kMorphMaxTargets, kMorphMaxTargets));
                        targets = kMorphMaxTargets;
                    }
                    std::vector<std::string> names(std::size_t(std::max(targets, 0)));
                    std::vector<float> defaults(names.size(), 0.0f);
                    const cgltf_mesh& mesh = *node.mesh;
                    for (std::size_t t = 0; t < names.size(); ++t) {
                        if (t < mesh.target_names_count && mesh.target_names[t] && mesh.target_names[t][0])
                            names[t] = gltf_name(mesh.target_names[t]);
                        else
                            names[t] = "target" + std::to_string(t);
                        if (t < mesh.weights_count) defaults[t] = mesh.weights[t];
                        if (t < node.weights_count) defaults[t] = node.weights[t];  // the node overrides the mesh
                    }
                    // 3 floats of positions, up to 3 more of normals and tangents, per vertex and target; 64-bit.
                    morphBytes += std::uint64_t(part.verts.size()) * std::uint64_t(targets) * 36u;
                    if (auto fit = check_import_limit(limits, ImportLimit::DecompressedBytes, morphBytes, path,
                                                      std::format("{} bytes of morph target deltas", morphBytes));
                        !fit) {
                        if (limitRefusal) *limitRefusal = true;
                        error = fit.error().message + " " + fit.error().hint;
                        return false;
                    }
                    part.morph = read_morphs(prim, part.verts.size(), targets, names, defaults, world, normalMat, what,
                                             out.warnings);
                    for (const std::string& n : names)
                        if (std::find(out.morphNames.begin(), out.morphNames.end(), n) == out.morphNames.end())
                            out.morphNames.push_back(n);
                }
            }
            prepare_material(prim.material, data, path, dir, part, layerCache, out.warnings, limits);
            prepare_skin(path, skeleton, int(ni), int(pi), part, out.warnings, limits);
            out.bmin = min(out.bmin, part.material.bmin);
            out.bmax = max(out.bmax, part.material.bmax);
            out.parts.push_back(std::move(part));
        }
    }
    if (out.parts.empty()) {
        error = std::format("'{}' contains no triangle meshes", path);
        return false;
    }
    return true;
}

class MeshLoader {
public:
    MeshLoader(Assets& assets) : assets_(assets) {}

    bool load(const std::string& path, MeshAsset& out, std::string& error, bool& limitRefusal) {
        AssetLoadScope trace("mesh",
                             path);  // the load trace's read and decode time (fa/core/load_trace.h); free without one
        auto bytes = fs::read_bytes(path);
        if (!bytes) {
            error = bytes.error().message;
            return false;
        }
        PreparedMesh prepared;
        if (!decode_gltf(path, bytes->data(), bytes->size(), prepared, error, assets_.import_limits(), &limitRefusal))
            return false;
        upload(path, prepared, out);
        return true;
    }

    // Main thread: the GPU buffers and textures of a decoded model. Returns the GPU bytes it uploaded (its buffers and its
    // embedded images; image files are textures of their own).
    std::uint64_t upload(const std::string& path, PreparedMesh& p, MeshAsset& out) {
        for (const std::string& w : p.warnings) FA_WARN("render", "{}", w);
        std::uint64_t bytes = 0;
        out.hasWind = false;  // set by the first part with the wind channel
        for (PreparedPart& part : p.parts) {
            // A skinned part of a scene that is ray traced is also read by the skinning kernel (rt_skin.glsl): its vertices and weights are
            // storage buffers too.
            const bool skinStorage = assets_.accelInput_ && part.skinned() && assets_.gpu_.device().features().compute;
            // A part with morph targets is read by it too (the morph blend of the ray tracing scene, M108.1): its vertices only.
            const bool vbStorage = skinStorage || (assets_.accelInput_ && part.morph && part.morph->targets > 0 &&
                                                   assets_.gpu_.device().features().compute);
            const bool fixedShape =
                !part.skinned() && !(part.morph && part.morph->targets > 0) && !part.material.blended;
            GeometryPool* const pool = fixedShape ? assets_.upload_pool() : nullptr;
            // The wind channel (M111.2b): COLOR_1's four bytes as two floats, x = r + 256 g, y = b + 256 a (the low and the
            // high 16 bits), which the wind programs read in the place of uv1 (render_internal.h SubMesh::windVb).
            std::vector<float> wind;
            wind.reserve(part.color1.size() * 2);
            for (const std::uint32_t c : part.color1) {
                wind.push_back(float(c & 0xFFFFu));
                wind.push_back(float(c >> 16));
            }
            // A stream whose element count is not the vertices' goes in buffers of its own, as the whole part then does.
            const bool wholeStreams = (part.uv1.empty() || part.uv1.size() == part.verts.size() * 2) &&
                                      (part.color1.empty() || part.color1.size() == part.verts.size());
            GeometryPool::Streams streams{};
            if (!part.uv1.empty()) streams[std::size_t(PoolStream::Uv1)] = part.uv1.data();
            if (!part.color1.empty()) {
                streams[std::size_t(PoolStream::Color1)] = part.color1.data();
                streams[std::size_t(PoolStream::Wind)] = wind.data();
            }
            SubMesh sm = upload_submesh(assets_.gpu_.device(), part.verts, part.idx, path.c_str(), assets_.accelInput_,
                                        vbStorage, wholeStreams ? pool : nullptr,
                                        pool ? &assets_.gpu_.commands() : nullptr, streams);
            bytes += part.verts.size() * sizeof(MeshVertex) + part.idx.size() * sizeof(std::uint32_t);
            const SubMesh& m = part.material;
            sm.materialName = m.materialName;
            sm.gltfMaterial = m.gltfMaterial;
            sm.baseColor = m.baseColor;
            sm.normalScale = m.normalScale;
            sm.occlusionStrength = m.occlusionStrength;
            sm.hasPbr = m.hasPbr;
            sm.layers = m.layers;
            sm.layersPacked = m.layersPacked;
            sm.metallic = m.metallic;
            sm.roughness = m.roughness;
            sm.emissiveFactor = m.emissiveFactor;
            sm.doubleSided = m.doubleSided;
            sm.blended = m.blended;
            sm.alphaClip = m.alphaClip;
            sm.alphaCutoff = m.alphaCutoff;
            sm.hasUv = m.hasUv;
            if (assets_.texture_streaming() && m.hasUv) sm.uvDensity = mesh_uv_density(part.verts, part.idx);
            sm.morph = part.morph;  // CPU data only; the GPU copy is made where the part is drawn
            // The order a load on first use looks them up in: base color, metallic-roughness, normal, occlusion, emissive.
            sm.texture = texture(part.base);
            sm.mrTex = texture(part.metalRough);
            sm.normalTex = texture(part.normal);
            sm.occlusionTex = texture(part.occlusion);
            sm.emissiveTex = texture(part.emissive);
            if (part.skinned()) {
                sm.skinWide = !part.skinWide.empty();
                const void* data = sm.skinWide ? static_cast<const void*>(part.skinWide.data())
                                               : static_cast<const void*>(part.skin.data());
                sm.skinVb =
                    make_data_buffer(assets_.gpu_.device(), data, part.skin_bytes(), "skin", false, false, skinStorage);
                sm.skin = part.skinIndex;
                sm.skinJoints = part.skinJoints;
                bytes += part.skin_bytes();
            }
            if (!part.uv1.empty()) {
                if (!sm.poolMesh)
                    sm.uv1Vb = make_data_buffer(assets_.gpu_.device(), part.uv1.data(), part.uv1.size() * sizeof(float),
                                                "uv1", false, assets_.accelInput_);
                bytes += part.uv1.size() * sizeof(float);
            }
            if (!part.color1.empty()) {
                if (!sm.poolMesh) {
                    sm.color1Vb = make_data_buffer(assets_.gpu_.device(), part.color1.data(),
                                                   part.color1.size() * sizeof(std::uint32_t), "color1");
                    sm.windVb =
                        make_data_buffer(assets_.gpu_.device(), wind.data(), wind.size() * sizeof(float), "wind");
                }
                bytes += part.color1.size() * sizeof(std::uint32_t) + wind.size() * sizeof(float);
                out.hasWind = true;
            }
            if (part.morph && part.morph->targets > 0) {
                sm.morph = part.morph;
                bytes += assets_.upload_morph(sm, path.c_str());
                bytes += assets_.trim_morph(sm);
            }
            if (sm.alphaClip && assets_.clipPartHook_) assets_.clipPartHook_(!part.color1.empty());
            if (sm.skinWide && assets_.wideSkinHook_) assets_.wideSkinHook_();
            out.parts.push_back(sm);
        }
        // The model's morph target names (M108.1): the union of its parts' targets, first seen first (MorphWeights.names).
        out.morphNames = Json::array();
        for (const PreparedPart& part : p.parts)
            if (part.morph)
                for (const std::string& n : part.morph->names)
                    if (std::find(out.morphNames.begin(), out.morphNames.end(), n) == out.morphNames.end())
                        out.morphNames.push_back(n);
        out.bmin = p.bmin;
        out.bmax = p.bmax;
        out.embedded = std::move(made_);
        return bytes + embeddedBytes_;
    }

private:
    TextureAsset* texture(PreparedTextureRef& r) {
        switch (r.kind) {
            case PreparedTextureRef::Kind::None: return nullptr;
            case PreparedTextureRef::Kind::Path: return assets_.streamed_texture(r.path);
            case PreparedTextureRef::Kind::Image: {
                // The maps packed from a material's layer textures are shared by the parts that use the material.
                const bool packed = r.name.rfind("<gltf-layers:", 0) == 0;
                if (packed)
                    if (auto it = packedTextures_.find(r.name); it != packedTextures_.end()) return it->second;
                TextureAsset* t = assets_.make_texture(r.name, *r.image, true);
                made_.push_back(t);
                embeddedBytes_ += t->bytes;
                if (packed) packedTextures_[r.name] = t;
                return t;
            }
            case PreparedTextureRef::Kind::Missing:
                if (!r.name.empty()) assets_.note_failure("texture", r.name, r.error, r.hint);
                return assets_.texture("<missing-embedded-image>");
        }
        return nullptr;
    }

    Assets& assets_;
    std::uint64_t embeddedBytes_ = 0;
    std::unordered_map<std::string, TextureAsset*> packedTextures_;  // by name: <gltf-layers:...>
    std::vector<TextureAsset*> made_;                                // for MeshAsset::embedded
};

// ---------------------------------------------------------------------------
// Assets
// ---------------------------------------------------------------------------
Assets::Assets(Gpu& gpu) : gpu_(gpu) {
    virtual_ = std::make_unique<AssetVirtual>(*this);
    Image white;
    white.width = white.height = 1;
    white.rgba = {255, 255, 255, 255};
    white_ = std::make_unique<TextureAsset>();
    white_->path = "<white>";
    upload_texture(*white_, white, false);

    // Magenta/black checker for missing textures.
    Image chk;
    chk.width = chk.height = 32;
    chk.rgba.resize(32 * 32 * 4);
    for (int y = 0; y < 32; ++y) {
        for (int x = 0; x < 32; ++x) {
            bool on = ((x / 8) + (y / 8)) % 2 == 0;
            std::uint8_t* p = &chk.rgba[(std::size_t(y) * 32 + x) * 4];
            p[0] = on ? 255 : 0;
            p[1] = 0;
            p[2] = on ? 255 : 0;
            p[3] = 255;
        }
    }
    placeholderTex_ = std::make_unique<TextureAsset>();
    placeholderTex_->path = "<missing>";
    placeholderTex_->placeholder = true;
    upload_texture(*placeholderTex_, chk, false);

    std::vector<MeshVertex> v;
    std::vector<std::uint32_t> idx;
    build_primitive("cube", v, idx);
    placeholderMesh_ = std::make_unique<MeshAsset>();
    placeholderMesh_->key = "<missing>";
    placeholderMesh_->placeholder = true;
    SubMesh sm = upload_submesh(gpu_.device(), v, idx, "placeholder-cube", accelInput_);
    sm.texture = placeholderTex_.get();
    placeholderMesh_->bmin = sm.bmin;
    placeholderMesh_->bmax = sm.bmax;
    placeholderMesh_->parts.push_back(sm);
}

Assets::~Assets() {
    clear();
    for (auto& [k, t] : runtime_) destroy_texture(*t);
    runtime_.clear();
    destroy_texture(*white_);
    destroy_texture(*placeholderTex_);
    destroy_mesh(*placeholderMesh_);
}

void Assets::destroy_texture(TextureAsset& t) {
    // A texture that failed to load shares the checker's handles (use_placeholder): only the checker itself owns them.
    if (virtual_) virtual_->forget(t);
    if (streaming_) streaming_->forget(t);  // one whose levels are still being made has no `stream` yet
    const bool borrowed = t.placeholder && &t != placeholderTex_.get();
    if (!t.atlas && !borrowed) {  // a packed texture borrows the GPU image of its atlas
        if (t.view.id) gpu_.device().destroy_view(t.view);
        if (t.image.id) gpu_.device().destroy_image(t.image);
    }
    t.view = {};
    t.image = {};
    t.atlas = nullptr;
}

void Assets::destroy_mesh_lightmap(MeshAsset& m) {
    if (!m.lightmap) return;
    for (gpu::Buffer* b : {&m.lightmap->vb, &m.lightmap->ib, &m.lightmap->uv, &m.lightmap->color1})
        if (b->id) gpu_.device().destroy_buffer(*b);
    m.lightmap.reset();
}

void Assets::set_accel_input(bool on) {
    if (on == accelInput_) return;
    accelInput_ = on;
    if (!on) {
        // The buffers made so far keep their usage and the next ones are made without it, unless the meshes belong in the
        // shared buffers, which they left while ray tracing was on.
        if (geometryPool_) reload_meshes();
        return;
    }
    // The meshes uploaded before the switch were made without accelBuildInput (and may sit in the shared buffers) and cannot be
    // read by a build.
    reload_meshes();
    for (auto& [id, pm] : procedural_) {
        destroy_procedural(pm);
        if (pm.asset) {
            pm.asset->parts.clear();  // procedural_mesh() uploads it again on its next use
            ++pm.asset->geometryVersion;
        }
        pm.version = 0;
    }
    for (auto& [id, set] : voxelSets_) {  // the meshes were made without accelBuildInput: made again when drawn
        for (auto& [k, entry] : set.meshes) {
            destroy_procedural(entry.pm);
            if (entry.pm.asset) {
                entry.pm.asset->parts.clear();
                ++entry.pm.asset->geometryVersion;
            }
            entry.uploaded.reset();
        }
    }
}

// A placeholder shares the buffers of the missing-mesh cube, which keeps its own (and is never traced).
void Assets::reload_meshes() {
    ++meshEpoch_;
    std::vector<std::string> keys;
    for (const auto& [k, m] : meshes_)
        if (!m->placeholder) keys.push_back(k);
    std::sort(keys.begin(), keys.end());  // meshes_ is unordered: the same order on every platform
    for (const std::string& k : keys) load_mesh(k);
}

void Assets::set_geometry_pool(bool on) {
    if (on == geometryPool_) return;
    geometryPool_ = on;
    if (on && !pool_) pool_ = std::make_unique<GeometryPool>(gpu_.device(), sizeof(MeshVertex));
    reload_meshes();
}

GeometryPoolStats Assets::geometry_pool_stats() const {
    GeometryPoolStats out;
    if (!pool_) return out;
    const GeometryPool::Stats s = pool_->stats();
    out.meshes = s.meshes;
    out.pages = s.pages;
    out.usedBytes = s.usedBytes;
    out.pendingBytes = s.pendingBytes;
    out.reservedBytes = s.reservedBytes;
    out.largestFreeBytes = s.largestFreeBytes;
    return out;
}

GeometryPool* Assets::upload_pool() {
    // The copy into a page is a command outside a pass: a mesh first asked for inside one has its own buffers.
    if (!geometryPool_ || accelInput_ || gpu_.commands().pass_state() != gpu::PassState::None) return nullptr;
    // Outside a frame too (set_geometry_pool reloads the meshes at once): a read back asked for next must commit the
    // copy first, or it waits for work that nothing submits.
    gpu_.note_work();
    return pool_.get();
}

void Assets::destroy_mesh(MeshAsset& m) {
    drop_displaced_of(m);
    if (meshRelease_) meshRelease_(&m);
    drop_subsets(m);
    destroy_mesh_lightmap(m);
    for (auto& p : m.parts) {
        if (p.poolMesh) {  // ranges of shared buffers: free once the frames in flight are done with them
            pool_->release(p.poolMesh, gpu_.device().frame_index());
        } else {
            gpu_.device().destroy_buffer(p.vb);
            gpu_.device().destroy_buffer(p.ib);
            if (p.uv1Vb.id) gpu_.device().destroy_buffer(p.uv1Vb);
            if (p.color1Vb.id) gpu_.device().destroy_buffer(p.color1Vb);
            if (p.windVb.id) gpu_.device().destroy_buffer(p.windVb);
        }
        if (p.skinVb.id) gpu_.device().destroy_buffer(p.skinVb);
        if (p.morphView.id) gpu_.device().destroy_view(p.morphView);
        if (p.morphTex.id) gpu_.device().destroy_image(p.morphTex);
    }
    m.parts.clear();
    for (const TextureAsset* t : m.embedded) {
        const auto it = std::find_if(anonymous_.begin(), anonymous_.end(), [&](const auto& a) { return a.get() == t; });
        if (it == anonymous_.end()) continue;
        destroy_texture(**it);
        anonymous_.erase(it);
    }
    m.embedded.clear();
    m.hasWind = false;
}

std::uint64_t Assets::upload_morph(SubMesh& sm, const char* what) {
    sm.morphTex = {};
    sm.morphView = {};
    sm.morphTexWidth = sm.morphTargets = sm.morphFlags = 0;
    sm.morphMaxDelta = 0.0f;
    if (!sm.morph || sm.morph->targets <= 0) return 0;
    gpu::Device& dev = gpu_.device();
    const MorphData& d = *sm.morph;
    if (d.vertices != sm.vertexCount) {
        FA_WARN(
            "render",
            "'{}': a part has {} vertices but its morph targets have {}: the part is drawn in its base shape. Hint: "
            "export the model again.",
            what, sm.vertexCount, d.vertices);
        return 0;
    }
    if (!dev.pixel_format_caps(gpu::PixelFormat::Rgba32F).sample) {
        if (!warnedMorphFormat_) {
            warnedMorphFormat_ = true;
            FA_WARN("render",
                    "This GPU cannot sample 32-bit float textures, which morph targets need: '{}' and every other "
                    "model with morph targets are drawn in their base shape. Hint: nothing to fix in the project; "
                    "update the graphics driver.",
                    what);
        }
        return 0;
    }
    const render::MorphImage img = render::morph_pack_image(d, dev.limits().maxImageSize2d);
    if (img.dropped) {
        // The reason that applied: the renderer's own limit, or the largest image of this GPU (a dense mesh on a small one).
        const int side = dev.limits().maxImageSize2d > 0 ? dev.limits().maxImageSize2d : 4096;
        const std::string why =
            img.targets >= kMorphMaxTargets
                ? std::format("the renderer keeps at most {} per part", kMorphMaxTargets)
                : std::format("no more fit the largest image this GPU makes ({}x{} texels, {} texels a target)", side,
                              side, std::uint64_t(d.vertices) * std::uint64_t(img.stride));
        FA_WARN("render",
                "'{}': a part has {} morph targets of {} vertices; the first {} are kept: {}. Hint: split the mesh or "
                "remove unused targets.",
                what, d.targets, d.vertices, img.targets, why);
    }
    if (img.targets <= 0) return 0;
    gpu::ImageDesc desc;
    desc.width = img.width;
    desc.height = img.rows;
    desc.pixelFormat = gpu::PixelFormat::Rgba32F;
    desc.data.mipLevels[0] = gpu::Range{img.texels.data(), img.texels.size() * sizeof(float)};
    desc.label = "morph-deltas";
    const gpu::Image image = dev.make_image(desc);
    if (dev.state(image) != gpu::ResourceState::Valid) {
        if (image.id) dev.destroy_image(image);
        FA_WARN("render",
                "'{}': the GPU could not make the {}x{} image of the morph targets of a part: it is drawn in its base "
                "shape. Hint: fewer morph targets or vertices in that mesh.",
                what, img.width, img.rows);
        return 0;
    }
    gpu::ViewDesc vd;
    vd.texture.image = image;
    vd.label = "morph-deltas";
    sm.morphTex = image;
    sm.morphView = dev.make_view(vd);
    sm.morphTexWidth = img.width;
    sm.morphTargets = img.targets;
    sm.morphFlags = img.flags;
    sm.morphMaxDelta = img.maxDelta;
    return std::uint64_t(img.texels.size()) * sizeof(float);
}

std::uint64_t Assets::trim_morph(SubMesh& sm) {
    if (!sm.morph) return 0;
    // The deltas now live in the GPU image (the packing's texel array was a temporary, gone with upload_morph). The names, counts and
    // default weights stay: the weights' resolution and the culling box read them. The ray tracing scene's morph kernel reads the position,
    // normal and tangent deltas of the targets the image holds, so those stay while it can run (accelInput_), and are counted; the
    // rest goes.
    auto kept = std::make_shared<MorphData>();
    kept->names = sm.morph->names;
    kept->targets = sm.morph->targets;
    kept->vertices = sm.morph->vertices;
    kept->hasNormals = sm.morph->hasNormals;
    kept->hasTangents = sm.morph->hasTangents;
    kept->defaultWeights = sm.morph->defaultWeights;
    std::uint64_t bytes = 0;
    if (accelInput_ && sm.morphTargets > 0 && gpu_.device().features().compute) {
        const std::size_t n = std::size_t(sm.morphTargets) * std::size_t(sm.morph->vertices) * 3u;
        const auto keep = [n, &bytes](const std::vector<float>& from, std::vector<float>& to) {
            to.assign(from.begin(), from.begin() + std::ptrdiff_t(std::min(from.size(), n)));
            bytes += std::uint64_t(to.size()) * sizeof(float);
        };
        keep(sm.morph->positions, kept->positions);
        keep(sm.morph->normals, kept->normals);
        keep(sm.morph->tangents, kept->tangents);
    }
    sm.morph = std::move(kept);
    return bytes;
}

GeoCacheMeshes* Assets::geo_caches() {
    if (!feature_on(player_features(), Feature::Mesh3D)) return nullptr;
    if (!geo_) {
        geo_ = std::make_shared<GeoCacheMeshes>(gpu_, meshRelease_);
        geo_->set_wait(geoWait_);
    }
    return geo_.get();
}

void Assets::set_geometry_cache_wait(bool wait) {
    geoWait_ = wait;
    if (geo_) geo_->set_wait(wait);
}

void Assets::clear() {
    ++meshEpoch_;
    clear_displacements();            // before the flat meshes and their textures go
    if (virtual_) virtual_->close();  // its jobs hold names of files of this project
    if (geo_) geo_->clear();
    for (auto& [k, g] : generatedNormals_)
        if (g.tex) destroy_texture(*g.tex);
    generatedNormals_.clear();
    generatedNormalMemo_.clear();
    spriteCuts_.clear();
    spriteCutMemo_.clear();
    for (auto& [k, v] : videoTextures_) destroy_texture(*v.tex);
    videoTextures_.clear();
    rtTwinJobs_.clear();  // a job still running keeps what it writes
    for (auto& [k, t] : textures_) destroy_texture(*t);
    textures_.clear();
    for (auto& [k, t] : dataTextures_) destroy_texture(*t);  // a borrower destroys nothing
    dataTextures_.clear();
    for (auto& [k, l] : luts_) destroy_lut(*l);
    luts_.clear();
    for (auto& [k, p] : palettes_) destroy_palette(*p);
    palettes_.clear();
    for (auto& [k, d] : dithers_) destroy_dither(*d);
    dithers_.clear();
    for (auto& [k, h] : hdris_) destroy_hdri(*h);
    hdris_.clear();
    probeBakes_.clear();
    for (auto& [k, m] : meshes_) destroy_mesh(*m);  // (with the textures each one made)
    meshes_.clear();
    for (auto& t : anonymous_) destroy_texture(*t);
    anonymous_.clear();
    for (auto& [k, m] : spriteQuads_) destroy_mesh(*m);
    spriteQuads_.clear();
    spriteQuadsWarned_ = false;
    destroy_lightmap_set();
    lightmapSetPath_.clear();
    if (zeroUv1_.id) gpu_.device().destroy_buffer(zeroUv1_);
    zeroUv1_ = {};
    zeroUv1Vertices_ = 0;
    for (auto& [k, pm] : procedural_) destroy_procedural(pm);
    procedural_.clear();
    for (auto& [id, set] : voxelSets_) destroy_voxel_set(set);
    voxelSets_.clear();
    meshStore_ = nullptr;
    meshStoreSerial_ = 0;
    for (auto& [k, m] : materials_)
        for (MaterialProgram& p : m->programs)
            if (p.shader.id) gpu_.destroy_shader(p.shader);
    materials_.clear();
    drop_material_cache();
    variantsChangedNoted_ = false;  // a later change of materialParams during a frame warns again
    failures_.clear();
    meshSources_.clear();
}

TextureAsset* Assets::white() { return white_.get(); }

void Assets::destroy_lut(LutAsset& l) {
    if (l.view.id) gpu_.device().destroy_view(l.view);
    if (l.image.id) gpu_.device().destroy_image(l.image);
    l.view = {};
    l.image = {};
}

const LutAsset* Assets::lut(const std::string& pathIn) {
    if (pathIn.empty()) return nullptr;
    std::string key = fs::normalize(pathIn);
    if (key.empty()) key = pathIn;
    bool secondTry = false;  // the slot's first read or parse failed: this is the one retry, its failure is final
    LutAsset* slotPtr = nullptr;
    if (auto it = luts_.find(key); it != luts_.end()) {
        if (it->second->view.id) return it->second.get();
        if (!it->second->retryPending)
            return nullptr;  // a failed load stays in the cache: one error, no read every frame
        it->second->retryPending = false;
        secondTry = true;
        slotPtr = it->second.get();
    } else {
        auto slot = std::make_unique<LutAsset>();
        slotPtr = slot.get();
        slot->path = key;
        luts_[key] = std::move(slot);
    }
    LutAsset& l = *slotPtr;
    auto fail = [&](const std::string& message, const std::string& hint) -> const LutAsset* {
        note_failure("lut", key, message, hint);
        return nullptr;
    };
    if (!fs::exists(key))
        return fail("colour grading LUT " + missing_hint(key, fs::extension(key)),
                    "Set PostProcess.colorGradingLut to a .cube file in the project (import one with assets.import).");
    const std::int64_t bytes = fs::file_size(key);
    if (bytes > std::int64_t(kCubeLutMaxFileBytes))
        return fail(std::format("colour grading LUT '{}' is {} MB, over the {} MB a .cube file may have", key,
                                bytes >> 20, kCubeLutMaxFileBytes >> 20),
                    "Export a 32 or 33 entry LUT (a 64 entry one is about 8 MB).");
    // A file that is read or parses badly is tried once more on the next ask (the next frame) before it is an error: on Windows the
    // editor that saves a .cube may still be writing it (a half-written file) when the hot reload finds it.
    // The slot stays in the cache with retryPending set (so a file nobody asks for again costs nothing, and a later ask still gets its
    // retry); the first failure is logged as a warning, so a one-frame render (a capture, the CLI) does not fail in silence.
    auto retry_once = [&](const std::string& what) {
        if (secondTry) return false;  // the second failure is the real one
        l.retryPending = true;
        FA_WARN("render",
                "colour grading LUT '{}' {}; trying once more on the next frame (a file that is still being written).",
                key, what);
        return true;
    };
    auto text = fs::read_text(key);
    if (!text) {
        if (retry_once("could not be read: " + text.error().message)) return nullptr;
        return fail(std::format("colour grading LUT '{}' could not be read: {}", key, text.error().message),
                    text.error().hint);
    }
    auto parsed = parse_cube_lut(*text, key);
    if (!parsed) {
        const std::string message = parsed.error().message, hint = parsed.error().hint;
        if (retry_once("does not parse: " + message)) return nullptr;
        return fail("colour grading LUT " + message, hint);
    }
    const CubeLutStrip strip = cube_lut_strip(*parsed);
    gpu::ImageDesc d;
    d.width = strip.width();
    d.height = strip.height();
    d.pixelFormat = gpu::PixelFormat::Rgba8;  // the table's own numbers: never decoded as sRGB
    d.data.mipLevels[0] = gpu::Range{strip.rgba.data(), strip.rgba.size()};
    d.label = key.c_str();
    const gpu::Image lutImage = gpu_.device().make_image(d);
    l.image = lutImage;
    if (gpu_.device().state(lutImage) != gpu::ResourceState::Valid) {
        destroy_lut(l);
        return fail(std::format("colour grading LUT '{}': the GPU could not make its {}x{} image", key, strip.width(),
                                strip.height()),
                    "Use a smaller LUT (32 entries per side).");
    }
    gpu::ViewDesc vd;
    vd.texture.image = lutImage;
    vd.label = key.c_str();
    l.view = gpu_.device().make_view(vd);
    l.size = strip.size;
    l.cols = strip.cols;
    l.rows = strip.rows;
    l.bytes = strip.rgba.size();
    // A successful (re)load clears an older failure record.
    failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                   [&](const Failure& f) { return f.kind == "lut" && f.path == key; }),
                    failures_.end());
    return &l;
}

void Assets::destroy_hdri(HdriAsset& h) {
    if (h.view.id) gpu_.device().destroy_view(h.view);
    if (h.image.id) gpu_.device().destroy_image(h.image);
    h.view = {};
    h.image = {};
}

const HdriAsset* Assets::hdri(const std::string& pathIn) {
    if (pathIn.empty()) return nullptr;
    std::string key = fs::normalize(pathIn);
    if (key.empty()) key = pathIn;
    bool secondTry = false;
    HdriAsset* slotPtr = nullptr;
    if (auto it = hdris_.find(key); it != hdris_.end()) {
        if (it->second->view.id) return it->second.get();
        if (!it->second->retryPending)
            return nullptr;  // a failed load stays in the cache: one error, no read every frame
        it->second->retryPending = false;
        secondTry = true;
        slotPtr = it->second.get();
    } else {
        auto slot = std::make_unique<HdriAsset>();
        slotPtr = slot.get();
        slot->path = key;
        hdris_[key] = std::move(slot);
    }
    HdriAsset& h = *slotPtr;
    auto fail = [&](const std::string& message, const std::string& hint) -> const HdriAsset* {
        note_failure("hdri", key, message, hint);
        return nullptr;
    };
    if (!fs::exists(key))
        return fail("environment map " + missing_hint(key, fs::extension(key)),
                    "Set SceneSettings.environmentMap to a .hdr file in the project (import one with assets.import).");
    // The same retry as a LUT: on Windows an editor that saves the .hdr may still be writing it when the hot reload finds it.
    auto retry_once = [&](const std::string& what) {
        if (secondTry) return false;
        h.retryPending = true;
        FA_WARN("render",
                "environment map '{}' {}; trying once more on the next frame (a file that is still being written).",
                key, what);
        return true;
    };
    // Only a file that cannot be read, or whose pixels do not decode, may be one that is still being written: the header and the layout
    // are the same on the second try, so those errors are final at once (no retry warning before an error that cannot change).
    auto bytes = fs::read_bytes(key);
    if (!bytes) {
        if (retry_once("could not be read: " + bytes.error().message)) return nullptr;
        return fail("environment map " + bytes.error().message, bytes.error().hint);
    }
    if (auto check = hdri_check(bytes->data(), bytes->size(), key); !check)
        return fail("environment map " + check.error().message, check.error().hint);
    auto image = hdri_from_bytes(bytes->data(), bytes->size(), key);
    if (!image) {
        const std::string message = image.error().message, hint = image.error().hint;
        if (retry_once("did not load: " + message)) return nullptr;
        return fail("environment map " + message, hint);
    }
    const gpu::PixelFormatCaps fmt = gpu_.device().pixel_format_caps(gpu::PixelFormat::Rgba16F);
    if (!fmt.sample || !fmt.filter)
        return fail(
            std::format("environment map '{}': this GPU cannot filter half-float textures (RGBA16F)", key),
            "Use a sky material or the gradient on this device; render.supports {\"feature\": \"environmentMap\"} "
            "says whether the GPU can.");
    gpu::ImageDesc d;
    d.width = image->width;
    d.height = image->height;
    d.pixelFormat = gpu::PixelFormat::Rgba16F;
    d.numMipmaps = int(image->mips.size());
    for (std::size_t i = 0; i < image->mips.size() && i < std::size_t(gpu::kMaxMipmaps); ++i)
        d.data.mipLevels[i] = gpu::Range{image->mips[i].data(), image->mips[i].size() * sizeof(std::uint16_t)};
    d.label = key.c_str();
    const gpu::Image hdriImage = gpu_.device().make_image(d);
    h.image = hdriImage;
    if (gpu_.device().state(hdriImage) != gpu::ResourceState::Valid) {
        destroy_hdri(h);
        return fail(std::format("environment map '{}': the GPU could not make its {}x{} image", key, image->width,
                                image->height),
                    "Use a smaller panorama (2048 x 1024).");
    }
    gpu::ViewDesc vd;
    vd.texture.image = hdriImage;
    vd.label = key.c_str();
    h.view = gpu_.device().make_view(vd);
    h.width = image->width;
    h.height = image->height;
    h.bytes = std::size_t(image->bytes());
    h.serial = ++hdriSerial_;
    failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                   [&](const Failure& f) { return f.kind == "hdri" && f.path == key; }),
                    failures_.end());
    return &h;
}

const ProbeBakeAsset* Assets::probe_bake(const std::string& pathIn) {
    if (pathIn.empty()) return nullptr;
    // Asked every frame for every baked probe: a path that already is a key (the normal case: the keys are normalised paths, and a
    // normalised path stays itself) is answered without normalising it again.
    if (auto hit = probeBakes_.find(pathIn);
        hit != probeBakes_.end() && (hit->second->ok || !hit->second->retryPending))
        return hit->second.get();
    std::string key = fs::normalize(pathIn);
    if (key.empty()) key = pathIn;
    bool secondTry = false;
    ProbeBakeAsset* slotPtr = nullptr;
    if (auto it = probeBakes_.find(key); it != probeBakes_.end()) {
        if (it->second->ok || !it->second->retryPending)
            return it->second.get();  // a failed load stays: one error, no read every frame
        it->second->retryPending = false;
        secondTry = true;
        slotPtr = it->second.get();
    } else {
        auto slot = std::make_unique<ProbeBakeAsset>();
        slotPtr = slot.get();
        slot->path = key;
        probeBakes_[key] = std::move(slot);
    }
    ProbeBakeAsset& b = *slotPtr;
    auto fail = [&](const std::string& message, const std::string& hint) -> const ProbeBakeAsset* {
        b.ok = false;
        b.error = message;
        note_failure("probe", key, message, hint);
        return &b;
    };
    if (!fs::exists(key))
        return fail("baked reflection probe " + missing_hint(key, fs::extension(key)),
                    "Run probe.bake {\"entity\": ...} to bake the probe, or set ReflectionProbe.bakedMap to a "
                    "*.probe.json of the project.");
    // A pair being rewritten (probe.bake writes the page, then the manifest; an editor may still hold the file) is read once more on the
    // next frame before it is an error.
    auto retry_once = [&](const std::string& what) {
        if (secondTry) return false;
        b.retryPending = true;
        b.ok = false;
        b.error = what;
        FA_WARN(
            "render",
            "baked reflection probe '{}' {}; trying once more on the next frame (a file that is still being written).",
            key, what);
        return true;
    };
    auto text = fs::read_text(key);
    if (!text) {
        if (retry_once("could not be read: " + text.error().message)) return &b;
        return fail("baked reflection probe " + text.error().message, text.error().hint);
    }
    auto json = parse_json(*text, key);
    if (!json) {
        if (retry_once("did not parse: " + json.error().message)) return &b;
        return fail("baked reflection probe " + json.error().message, json.error().hint);
    }
    auto manifest = probe_manifest_from_json(*json, key);
    if (!manifest) return fail(manifest.error().message, manifest.error().hint);  // the same on the second try: final
    const std::string pageKey = fs::normalize(manifest->page);
    b.pagePath = pageKey.empty() ? manifest->page : pageKey;
    auto bytes = fs::read_bytes(b.pagePath);
    if (!bytes) {
        if (retry_once("page '" + b.pagePath + "' could not be read: " + bytes.error().message)) return &b;
        return fail("baked reflection probe '" + key + "': the page '" + b.pagePath + "' " + bytes.error().message,
                    "Bake the probe again (probe.bake): the manifest names a page that is not in the project.");
    }
    if (probe_hash_hex(*bytes) != manifest->hash) {
        if (retry_once("page '" + b.pagePath + "' is not the one the manifest was written for (its hash differs)"))
            return &b;
        return fail("baked reflection probe '" + key + "': the page '" + b.pagePath +
                        "' does not match the manifest's hash " + manifest->hash,
                    "The page was changed after the bake. Bake the probe again (probe.bake).");
    }
    auto image = decode_float_picture(
        bytes->data(), bytes->size(),
        image_float_bytes(probe_page_width(manifest->resolution), probe_page_height(manifest->resolution), 3));
    if (!image) {
        if (retry_once("page '" + b.pagePath + "' did not decode: " + image.error().message)) return &b;
        return fail("baked reflection probe '" + key + "': the page '" + b.pagePath + "': " + image.error().message,
                    image.error().hint);
    }
    if (image->width != probe_page_width(manifest->resolution) ||
        image->height != probe_page_height(manifest->resolution))
        return fail(
            std::format("baked reflection probe '{}': the page is {} x {} texels, a map of resolution {} has {} x {}",
                        key, image->width, image->height, manifest->resolution, probe_page_width(manifest->resolution),
                        probe_page_height(manifest->resolution)),
            "Bake the probe again (probe.bake).");
    for (float& v : image->data)
        v = v > 0.0f ? std::min(v, 65000.0f) : 0.0f;  // NaN and negative are 0; the atlas holds half floats
    b.manifest = std::move(*manifest);
    b.page = std::make_shared<const ImageF>(std::move(*image));
    b.ok = true;
    b.error.clear();
    b.serial = ++probeBakeSerial_;
    failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                   [&](const Failure& f) { return f.kind == "probe" && f.path == key; }),
                    failures_.end());
    return &b;
}

namespace {

// What the picture glows with on average (light_grid.h), as it is stored: the 1x1 end of the mips of `last`, its smallest level
// at hand. An empty `last` leaves it white.
void set_average(TextureAsset& t, Image last, bool srgb) {
    std::fill(std::begin(t.average), std::end(t.average), 1.0f);
    if (last.width < 1 || last.height < 1 || last.rgba.size() < std::size_t(last.width) * std::size_t(last.height) * 4)
        return;
    const std::vector<Image> chain = mip_chain(std::move(last), srgb);
    for (std::size_t c = 0; c < 3; ++c) t.average[c] = float(chain.back().rgba[c]) / 255.0f;
}

}  // namespace

void Assets::upload_texture(TextureAsset& t, const Image& img, bool mips, bool data) {
    // In a linear scene a colour image is made as sRGB (upload_rgba): the mips average in linear light, as the GPU filters
    // it. Data is made as it is stored, and its mips average the stored values.
    const bool srgb = !data && gpu_.texture_format(gpu::PixelFormat::Rgba8) != gpu::PixelFormat::Rgba8;
    upload_rgba(t, img, mips ? mip_chain(img, srgb) : std::vector<Image>(), data);
}

// RGBA8 pixels with their mip chain (empty: no mips; chain[0] is not read, mip_chain puts the base there).
void Assets::upload_rgba(TextureAsset& t, const Image& img, const std::vector<Image>& chain, bool data) {
    gpu::ImageDesc d;
    d.width = img.width;
    d.height = img.height;
    // A linear scene reads colours as linear light: made as sRGB the GPU decodes them (the mip chain was averaged in linear light
    // for it, see upload_texture; one made for the other colour space stays as it was).
    const gpu::PixelFormat format = data ? gpu::PixelFormat::Rgba8 : gpu_.texture_format(gpu::PixelFormat::Rgba8);
    d.pixelFormat = format;
    d.numMipmaps = chain.empty() ? 1 : int(chain.size());
    d.data.mipLevels[0] = gpu::Range{img.rgba.data(), img.rgba.size()};
    t.bytes = img.rgba.size();
    for (std::size_t i = 1; i < chain.size(); ++i) {
        d.data.mipLevels[i] = gpu::Range{chain[i].rgba.data(), chain[i].rgba.size()};
        t.bytes += chain[i].rgba.size();
    }
    d.label = t.path.c_str();
    set_average(t, data ? Image() : chain.size() > 1 ? chain.back() : img, format != gpu::PixelFormat::Rgba8);
    const gpu::Image image = gpu_.device().make_image(d);
    t.image = image;
    gpu::ViewDesc vd;
    vd.texture.image = image;
    vd.label = t.path.c_str();
    t.view = gpu_.device().make_view(vd);
    t.width = img.width;
    t.height = img.height;
    t.format = format;
    t.enc = format == gpu::PixelFormat::Rgba8 ? TexEncoding::Raw : TexEncoding::Srgb;
}

bool Assets::upload_linear(TextureAsset& t, const ImageF& img) {
    const gpu::PixelFormatCaps caps = gpu_.device().pixel_format_caps(gpu::PixelFormat::Rgba16F);
    if (!caps.sample || !caps.filter) return false;
    gpu::ImageDesc d;
    d.width = img.width;
    d.height = img.height;
    d.pixelFormat = gpu::PixelFormat::Rgba16F;
    // The mips average linear light (the values are linear); negative values read as 0 (float_to_half_bits).
    std::vector<std::vector<std::uint16_t>> levels;
    std::vector<float> texels = img.data;
    int w = img.width, h = img.height;
    for (;;) {
        std::vector<std::uint16_t> half(texels.size());
        for (std::size_t i = 0; i < half.size(); ++i) half[i] = float_to_half_bits(texels[i]);
        levels.push_back(std::move(half));
        if ((w == 1 && h == 1) || levels.size() >= std::size_t(gpu::kMaxMipmaps)) break;
        const int nw = std::max(1, w / 2), nh = std::max(1, h / 2);
        std::vector<float> smaller(std::size_t(nw) * std::size_t(nh) * 4);
        for (int y = 0; y < nh; ++y) {
            for (int x = 0; x < nw; ++x) {
                const int x1 = std::min(x * 2 + 1, w - 1), y1 = std::min(y * 2 + 1, h - 1);
                const auto at = [&](int px, int py, int c) {
                    return texels[(std::size_t(py) * std::size_t(w) + std::size_t(px)) * 4 + std::size_t(c)];
                };
                for (int c = 0; c < 4; ++c)
                    smaller[(std::size_t(y) * std::size_t(nw) + std::size_t(x)) * 4 + std::size_t(c)] =
                        0.25f * (at(x * 2, y * 2, c) + at(x1, y * 2, c) + at(x * 2, y1, c) + at(x1, y1, c));
            }
        }
        texels = std::move(smaller);
        w = nw;
        h = nh;
    }
    d.numMipmaps = int(levels.size());
    t.bytes = 0;
    for (std::size_t i = 0; i < levels.size(); ++i) {
        d.data.mipLevels[i] = gpu::Range{levels[i].data(), levels[i].size() * sizeof(std::uint16_t)};
        t.bytes += levels[i].size() * sizeof(std::uint16_t);
    }
    d.label = t.path.c_str();
    const gpu::Image image = gpu_.device().make_image(d);
    if (gpu_.device().state(image) != gpu::ResourceState::Valid) {
        gpu_.device().destroy_image(image);
        t.bytes = 0;
        return false;
    }
    t.image = image;
    gpu::ViewDesc vd;
    vd.texture.image = image;
    vd.label = t.path.c_str();
    t.view = gpu_.device().make_view(vd);
    t.width = img.width;
    t.height = img.height;
    t.format = gpu::PixelFormat::Rgba16F;
    t.enc = TexEncoding::Linear;
    return true;
}

// Uploads transcoded KTX2 levels; false (nothing kept) when the GPU rejects them.
bool Assets::upload_transcoded(TextureAsset& t, const TranscodedTexture& tex, bool data) {
    gpu::ImageDesc d;
    d.width = tex.width;
    d.height = tex.height;
    // The sRGB variant in a linear scene: the same blocks. Data keeps the plain one.
    const gpu::PixelFormat format = data ? tex.format : gpu_.texture_format(tex.format);
    d.pixelFormat = format;
    d.numMipmaps = int(tex.levels.size());
    t.bytes = 0;
    for (std::size_t i = 0; i < tex.levels.size(); ++i) {
        d.data.mipLevels[i] = gpu::Range{tex.levels[i].data(), tex.levels[i].size()};
        t.bytes += tex.levels[i].size();
    }
    d.label = t.path.c_str();
    set_average(t, data ? Image() : tex.smallest, format != tex.format);
    const gpu::Image image = gpu_.device().make_image(d);
    t.image = image;
    if (gpu_.device().state(image) == gpu::ResourceState::Valid) {
        gpu::ViewDesc vd;
        vd.texture.image = image;
        vd.label = t.path.c_str();
        t.view = gpu_.device().make_view(vd);
        t.width = tex.width;
        t.height = tex.height;
        t.format = format;
        t.enc = format == tex.format ? TexEncoding::Raw : TexEncoding::Srgb;
        return true;
    }
    gpu_.device().destroy_image(image);
    t.image = {};
    t.bytes = 0;
    return false;
}

// Uploads a KTX2 file in the best format the GPU samples. Falls back to RGBA8 when the driver rejects a compressed one.
bool Assets::upload_ktx2(TextureAsset& t, const std::vector<std::uint8_t>& file, std::string_view name,
                         std::string& error, std::string& hint, bool& limitRefusal, bool data) {
    for (bool compressed : {true, false}) {
        auto tex = transcode_ktx2(gpu_.device(), file.data(), file.size(), compressed, importLimits_, name);
        if (!tex) {
            error = tex.error().message;
            limitRefusal = is_import_limit_error(tex.error());
            if (limitRefusal) hint = tex.error().hint;
            return false;
        }
        if (upload_transcoded(t, *tex, data)) return true;
        if (tex->format == gpu::PixelFormat::Rgba8) break;
    }
    error = "the GPU rejected the texture";
    return false;
}

Result<PreparedTexture> decode_texture_file(const std::string& key, const std::string& file, const std::uint8_t* data,
                                            std::size_t size, gpu::PixelFormat ktx2Format, bool srgbMips,
                                            const ImportLimits& limits) {
    AssetLoadScope trace("texture", key);  // the decode time (the read was the IO thread's); free without a load trace
    trace.set_bytes(size);
    PreparedTexture p;
    p.key = key;
    p.file = file;
    if (fs::extension(file) == kTextureTwinExtension && is_raw_ktx2(data, size)) {
        // Uncompressed levels (texture streaming): the same picture and chain a PNG gives, without Basis code.
        const Ktx2Reader read = ktx2_memory_reader(data, size);
        auto info = read_ktx2_info(read, size, limits, key);
        if (!info) return info.error();
        auto levels = read_raw_levels(read, *info, 0, limits, key);
        if (!levels) return levels.error();
        p.image.width = levels->width;
        p.image.height = levels->height;
        p.srgbMips = srgbMips;
        const bool stored =
            info->srgb() == srgbMips && int(levels->levels.size()) == full_mip_levels(levels->width, levels->height);
        if (stored) {
            p.image.rgba = levels->levels.front();
            for (std::size_t i = 0; i < levels->levels.size(); ++i)
                p.chain.push_back(
                    {std::max(levels->width >> i, 1), std::max(levels->height >> i, 1), std::move(levels->levels[i])});
        } else {  // averaged for the other colour space, or not every level: made again from the picture
            p.image.rgba = std::move(levels->levels.front());
            p.chain = mip_chain(p.image, srgbMips);
        }
        return p;
    }
    if (fs::extension(file) == kTextureTwinExtension) {
        // KTX2 is a feature of the player (M89): the slim one has no Basis transcoder, so a .ktx2 is refused with the way out.
        if (!feature_on(player_features(), Feature::KTX2))
            return feature_unavailable_error(file, Feature::KTX2,
                                             "the .ktx2 file from the project and use a PNG or WebP picture instead");
        auto tex = transcode_ktx2_as(data, size, ktx2Format, limits, key);
        if (!tex) return tex.error();
        p.ktx2 = true;
        p.transcoded = std::move(*tex);
        return p;
    }
    auto img = decode_image(data, size, limits, key);
    if (!img) return img.error();
    p.chain = mip_chain(*img, srgbMips);
    p.srgbMips = srgbMips;
    p.image = std::move(*img);
    return p;
}

std::uint64_t Assets::adopt_texture(PreparedTexture& p, std::vector<std::string> files, bool full) {
    if (p.virtualTexture) {  // the preload read nothing: loaded as on first use, which pages it
        TextureAsset* t = p.data ? data_texture(p.key) : streamed_texture(p.key);
        return t->bytes;
    }
    const bool srgbScene = gpu_.texture_format(gpu::PixelFormat::Rgba8) != gpu::PixelFormat::Rgba8;
    // Data needs an image of its own only where a colour texture is made as sRGB (data_texture borrows it elsewhere).
    auto& cache = p.data && srgbScene ? dataTextures_ : textures_;
    if (p.key.empty() || cache.count(p.key)) return 0;  // loaded on first use meanwhile: that one stays
    auto t = std::make_unique<TextureAsset>();
    t->path = p.key;
    // With texture streaming only the smallest levels go up now, read from the file: the prepared pixels are dropped.
    if (streaming_ && !p.data && !full && streaming_->load(*t, p.key)) {
        t->untraced = std::move(files);
        const std::uint64_t uploaded = t->bytes;
        textures_[p.key] = std::move(t);
        return uploaded;
    }
    // decode_texture_file makes no transcoded texture in a player without KTX2; this keeps the upload out of that player's binary.
    const bool ktx2 = feature_on(player_features(), Feature::KTX2) && p.ktx2;
    if (p.ktx2 && !ktx2) return 0;
    if (!p.ktx2) {
        // The colour space was asked when the load was requested; a linear scene may have rendered since (the format of
        // the GPU image follows it): the chain is made again, on this thread, when the two differ.
        const bool srgb = srgbScene && !p.data;
        if (srgb != p.srgbMips) {
            p.chain = mip_chain(p.image, srgb);
            p.srgbMips = srgb;
        }
    }
    const bool ok =
        ktx2 ? upload_transcoded(*t, p.transcoded, p.data) : (upload_rgba(*t, p.image, p.chain, p.data), true);
    if (!ok) return 0;  // the GPU rejected the compressed format: the load on first use falls back to RGBA8
    t->untraced = std::move(files);
    const std::uint64_t bytes = t->bytes;
    TextureAsset& added = *(cache[p.key] = std::move(t));
    if (streaming_ && !p.data) {
        // Uploaded whole because the preload asked for every level: it streams from here on, like the others.
        if (full) streaming_->adopt_whole(added, p.key);
        streaming_->derive(added, p.key);
    }
    return bytes;
}

void Assets::want_loaded_texture(const std::string& path) {
    const auto it = textures_.find(path);
    if (it != textures_.end()) want_texture(it->second.get(), 0.0f);
}

std::uint64_t Assets::adopt_mesh(const std::string& key, PreparedMesh& p, std::vector<std::string> files) {
    if (key.empty() || meshes_.count(key)) return 0;
    auto m = std::make_unique<MeshAsset>();
    m->key = key;
    meshSources_[key] = key;
    MeshLoader loader(*this);
    const std::uint64_t bytes = loader.upload(key, p, *m);
    m->untraced = std::move(files);
    meshes_[key] = std::move(m);
    return bytes;
}

// The first use of an asset loaded in the background: its files enter the load order now, where a load on first use would
// have read them (fa/core/load_trace.h). Not while reading ahead (a model's upload looks its textures up).
void Assets::report_first_use(TextureAsset& t) {
    if (LoadTrace::current_ahead_tag() != 0) return;
    for (const std::string& f : t.untraced) LoadTrace::file_used(f);
    t.untraced.clear();
}

void Assets::report_first_use(MeshAsset& m) {
    if (LoadTrace::current_ahead_tag() != 0) return;
    for (const std::string& f : m.untraced) LoadTrace::file_used(f);
    m.untraced.clear();
    for (SubMesh& part : m.parts)
        for (TextureAsset* t : {part.texture, part.mrTex, part.normalTex, part.occlusionTex, part.emissiveTex})
            if (t && !t->untraced.empty()) report_first_use(*t);
}

void Assets::use_placeholder(TextureAsset& t) {
    t.placeholder = true;
    t.image = placeholderTex_->image;  // shared handles; never destroyed through this asset
    t.view = placeholderTex_->view;
    t.width = placeholderTex_->width;
    t.height = placeholderTex_->height;
    t.format = placeholderTex_->format;
    t.enc = placeholderTex_->enc;
    t.bytes = 0;
}

TextureAsset* Assets::make_texture(const std::string& name, const Image& img, bool mips) {
    auto t = std::make_unique<TextureAsset>();
    t->path = name;
    upload_texture(*t, img, mips);
    anonymous_.push_back(std::move(t));
    return anonymous_.back().get();
}

// Reads the source of a generated normal map and uploads the map into g.tex (made when missing, replaced in place otherwise, so the
// pointers the 2D items hold stay valid). A source that cannot be read leaves g.tex null and logs the reason once.
void Assets::make_generated_normal(const std::string& key, GeneratedNormal& g) {
    auto img = project_decal_source(importLimits_).load(g.source);
    if (!img || img->empty()) {
        // (A map that was made before stays as it was: the 2D items hold its pointer.)
        note_failure("normal-from", key,
                     std::format("the normal map of '{}' cannot be generated: {}", g.source,
                                 img ? std::string("the image is empty") : img.error().message),
                     (!img && is_import_limit_error(img.error())) ? img.error().hint
                     : g.fromHeight
                         ? "Set Sprite.heightMap to an existing grey image, or use normalFrom \"sprite\" or \"file\"."
                         : "Set Sprite.texture to an existing image, or use normalFrom \"file\" with a normalMap.");
        return;
    }
    const Image n = g.fromHeight ? normal_map_from_height_image(*img, double(g.strength))
                                 : normal_map_from_sprite(*img, double(g.strength));
    if (!g.tex) {
        g.tex = std::make_unique<TextureAsset>();
        g.tex->path = "normal:" + key;
    } else {
        destroy_texture(*g.tex);
    }
    upload_texture(*g.tex, n, true);
}

TextureAsset* Assets::generated_normal(const std::string& path, bool fromHeight, float strength) {
    if (path.empty() || is_target_id(path) || is_runtime_id(path)) return nullptr;
    const float k = std::isfinite(strength) ? std::clamp(strength, 0.0f, 16.0f) : 1.0f;
    const long milli = std::lround(double(k) * 1000.0);
    // Every lit sprite asks every frame: the path as the sprite wrote it, with the kind and the strength, finds the map without
    // normalising the path or building the key.
    std::vector<GeneratedNormalMemo>& memo = generatedNormalMemo_[path];
    for (const GeneratedNormalMemo& m : memo)
        if (m.fromHeight == fromHeight && m.milli == milli) return m.entry->tex.get();
    // A strength that changes every frame (an animated one) must not grow the maps without end: a path keeps at most
    // kMaxNormalVariants of them (both kinds together), and past that the one asked is answered with the closest
    // strength already made of its kind; a kind with none among them still gets its first map.
    if (int(memo.size()) >= kMaxNormalVariants) {
        const GeneratedNormalMemo* best = nullptr;
        for (const GeneratedNormalMemo& m : memo)
            if (m.fromHeight == fromHeight && (!best || std::labs(m.milli - milli) < std::labs(best->milli - milli)))
                best = &m;
        if (best) return best->entry->tex.get();
    }
    std::string src = fs::normalize(path);
    if (src.empty()) src = path;
    const std::string key = std::string(fromHeight ? "height:" : "sprite:") + src + "@" + std::to_string(milli);
    auto it = generatedNormals_.find(key);
    if (it == generatedNormals_.end()) {
        GeneratedNormal g;
        g.source = src;
        g.fromHeight = fromHeight;
        g.strength = k;
        make_generated_normal(key, g);
        it = generatedNormals_.emplace(key, std::move(g)).first;
    }
    memo.push_back({fromHeight, milli,
                    &it->second});  // (the map's nodes do not move; the memo is cleared where entries are erased)
    return it->second.tex.get();
}

const SpriteCutShape* Assets::sprite_cut(const std::string& path, const TextureAsset& tex, int x, int y, int w, int h,
                                         int budget, int margin) {
    if (path.empty() || tex.placeholder || tex.live || is_target_id(path) || is_runtime_id(path) || is_compute_id(path))
        return nullptr;
    if (tex.width < 1 || tex.height < 1 || tex.width > kCardCutMaxSide || tex.height > kCardCutMaxSide) return nullptr;
    if (w < 1 || h < 1 || x < 0 || y < 0 || x > tex.width - w || y > tex.height - h) return nullptr;
    auto it = spriteCuts_.find(path);
    if (it == spriteCuts_.end()) {
        SpriteCutSource src;
        src.source = fs::normalize(path);
        if (src.source.empty()) src.source = path;
        auto img = project_decal_source(importLimits_).load(src.source);
        if (!img || img->empty() || img->width != tex.width || img->height != tex.height ||
            img->rgba.size() < std::size_t(img->width) * std::size_t(img->height) * 4) {
            src.failed = true;
            FA_WARN("render",
                    "Sprite.cutBudget: '{}' is drawn as its quad: {} (reported once per picture; reloading it tries "
                    "again).",
                    path,
                    !img           ? img.error().message
                    : img->empty() ? std::string("the picture is empty")
                                   : std::string("the file's size is not the texture's"));
        } else {
            src.width = img->width;
            src.height = img->height;
            src.alpha.resize(std::size_t(src.width) * std::size_t(src.height));
            for (std::size_t i = 0; i < src.alpha.size(); ++i) src.alpha[i] = img->rgba[i * 4 + 3];
        }
        it = spriteCuts_.emplace(path, std::move(src)).first;
    }
    SpriteCutSource& src = it->second;
    if (src.failed || src.width != tex.width || src.height != tex.height) return nullptr;
    const std::array<int, 6> key{x, y, w, h, budget, margin};
    auto cut = src.cuts.find(key);
    if (cut == src.cuts.end()) {
        if (int(src.cuts.size()) >= kMaxSpriteCuts) return nullptr;
        SpriteCutSource::Entry entry;
        auto shape = cut_sprite(src.alpha.data(), src.width, src.height, x, y, w, h, budget, margin);
        if (shape) entry.shape = std::move(*shape);  // an error leaves the quad (the arguments were checked above)
        cut = src.cuts.emplace(key, std::move(entry)).first;
    }
    return cut->second.shape.empty() && !cut->second.shape.transparent ? nullptr : &cut->second.shape;
}

const SpriteCutShape* Assets::sprite_cut_of(std::uint32_t entityIndex, const std::string& path, const TextureAsset& tex,
                                            int x, int y, int w, int h, int budget, int margin) {
    SpriteCutMemo& m = spriteCutMemo_[entityIndex];
    if (m.shape && m.tex == &tex && m.x == x && m.y == y && m.w == w && m.h == h && m.budget == budget &&
        m.margin == margin && m.path == path)
        return m.shape;
    const SpriteCutShape* shape = sprite_cut(path, tex, x, y, w, h, budget, margin);
    // Only an answer that is a polygon (or a transparent rectangle) is kept: a null one (the quad) may become another answer when the
    // picture finishes loading, and the cut itself finds it cheaply.
    m = SpriteCutMemo{};
    if (shape) m = SpriteCutMemo{shape, &tex, x, y, w, h, budget, margin, path};
    return shape;
}

std::size_t Assets::sprite_cut_count() const {
    std::size_t n = 0;
    for (const auto& [k, s] : spriteCuts_) n += s.cuts.size();
    return n;
}

std::string Assets::make_runtime_texture(const Image& img, bool keepCpuCopy) {
    const std::string id = "runtime:" + std::to_string(nextRuntime_++);
    auto t = std::make_unique<TextureAsset>();
    t->path = id;
    upload_texture(*t, img, true);
    runtime_[id] = std::move(t);
    if (keepCpuCopy) runtimeImages_[id] = img;
    return id;
}

bool Assets::destroy_runtime_texture(const std::string& id) {
    auto it = runtime_.find(id);
    if (it == runtime_.end()) return false;
    destroy_texture(*it->second);
    runtime_.erase(it);
    runtimeImages_.erase(id);
    // The decal atlas may hold the picture: it asks reloaded_any_of(), so the id is logged like a reload.
    ++reloadGeneration_;
    if (reloadLog_.size() >= 1024) {  // the oldest half goes, as in reload()
        reloadLog_.erase(reloadLog_.begin(), reloadLog_.begin() + 512);
        reloadLogBase_ += 512;
    }
    reloadLog_.push_back({id, {}});
    // A Sprite that still names the id drew the placeholder from now on: forget a stale lookup made before.
    textures_.erase(id);
    return true;
}

TextureAsset* Assets::video_texture(const std::shared_ptr<VideoDecoder>& decoder) {
    auto it = videoTextures_.find(decoder.get());
    if (it != videoTextures_.end() && it->second.decoder.lock() != decoder) {  // an address reused by another decoder
        destroy_texture(*it->second.tex);
        videoTextures_.erase(it);
        it = videoTextures_.end();
    }
    if (it == videoTextures_.end()) {
        VideoTexture v;
        v.decoder = decoder;
        v.tex = std::make_unique<TextureAsset>();
        v.tex->path = "<video>";
        v.tex->live = true;  // every frame writes the same image: never a once-only copy
        it = videoTextures_.emplace(decoder.get(), std::move(v)).first;
    }
    VideoTexture& v = it->second;
    v.seen = true;
    TextureAsset& t = *v.tex;
    const VideoInfo& info = decoder->info();
    if (!t.image.id || t.width != info.width || t.height != info.height) {
        // One image per video, written in place: making an image for each picture cost a 60 fps video tens of
        // milliseconds a frame on a software renderer (llvmpipe). sokol keeps a copy per frame in flight.
        destroy_texture(t);
        gpu::ImageDesc d;
        d.usage.writeTransient = true;
        d.width = info.width;
        d.height = info.height;
        d.pixelFormat = gpu::PixelFormat::Rgba8;
        d.label = "video";
        const gpu::Image image = gpu_.device().make_image(d);
        t.image = image;
        gpu::ViewDesc vd;
        vd.texture.image = image;
        vd.label = "video";
        t.view = gpu_.device().make_view(vd);
        t.width = info.width;
        t.height = info.height;
        t.format = gpu::PixelFormat::Rgba8;
        t.bytes = std::size_t(info.width) * std::size_t(info.height) * 4 * std::size_t(gpu::kInflightFrames);
        v.writtenFrame = 0;
    }
    // A write-transient image is written in every sokol frame that draws it, once and before it is bound: a second
    // draw before the commit (editor screenshots, render_now) shows what the first one wrote.
    if (v.writtenFrame != gpu_.frame() + 1) {
        gpu_.begin_transient_writes();
        gpu::ImageWrite w;
        w.data = gpu::Range{decoder->picture(), std::size_t(info.width) * std::size_t(info.height) * 4};
        w.dst.image = t.image;
        gpu_.commands().write_image(w);
        v.writtenFrame = gpu_.frame() + 1;
    }
    return &t;
}

void Assets::end_video_frame() {
    for (auto it = videoTextures_.begin(); it != videoTextures_.end();) {
        if (!it->second.seen) {
            destroy_texture(*it->second.tex);
            it = videoTextures_.erase(it);
        } else {
            it->second.seen = false;
            ++it;
        }
    }
}

std::string Assets::missing_hint(const std::string& path, std::string_view ext) const {
    std::vector<std::string> candidates = fs::list("assets", true, ext);
    std::string parent = fs::parent(path);
    if (!parent.empty() && parent != "assets") {
        auto local = fs::list(parent, false, ext);
        candidates.insert(candidates.end(), local.begin(), local.end());
    }
    std::string best = closest_match(path, candidates);
    std::string root = fs::project_root().generic_string();
    std::string msg = std::format("file not found: {} (project root is {}).", path, root);
    if (!best.empty())
        msg += std::format(" Did you mean {}?", best);
    else if (candidates.empty())
        msg += std::format(
            " No {} files exist under assets/; put the file in <project>/assets/ and reference it as assets/<name>.",
            ext.empty() ? "asset" : std::string(ext));
    else
        msg += " Existing files: " + did_you_mean(path, candidates, 8);
    return msg;
}

void Assets::note_failure(const std::string& kind, const std::string& path, const std::string& message,
                          const std::string& hint, bool limitRefusal) {
    if (failure_logged(kind, path)) return;
    failures_.push_back({kind, path, message, hint, limitsGen_, limitRefusal});
    const bool hinted =
        hint.empty() || message.find(hint) != std::string::npos;  // a shader diagnostic carries its hints
    FA_ERROR("render", "{}{}", message, hinted ? std::string() : " Hint: " + hint);
}

bool Assets::retry_limit_refusal(const char* kind, const std::string& path) {
    for (auto f = failures_.begin(); f != failures_.end(); ++f) {
        if (f->kind != kind || f->path != path) continue;
        if (f->limitsGen == limitsGen_) return false;  // refused under the limits that are in force now
        if (!f->limitRefusal) return false;            // missing, damaged or unknown: not a matter of limits
        failures_.erase(f);
        return true;
    }
    return false;
}

bool Assets::failure_logged(const std::string& kind, const std::string& path) const {
    for (const auto& f : failures_)
        if (f.kind == kind && f.path == path) return true;
    return false;
}

TextureAsset* Assets::load_texture(const std::string& path, bool data, bool stream) {
    auto& slot = data ? dataTextures_[path] : textures_[path];
    if (!slot) slot = std::make_unique<TextureAsset>();
    TextureAsset& t = *slot;
    t.path = path;
    destroy_texture(t);
    t.placeholder = false;
    t.pending = false;
    // A successful (re)load clears an older failure record.
    auto loaded = [&]() -> TextureAsset* {
        failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                       [&](const Failure& f) { return f.kind == "texture" && f.path == path; }),
                        failures_.end());
        return &t;
    };
    auto failed = [&](const std::string& message, const std::string& hint, bool limitRefusal = false) -> TextureAsset* {
        note_failure("texture", path, message, hint, limitRefusal);  // one error per path, even across reloads
        use_placeholder(t);
        return &t;
    };
    // The GPU image of another asset as this one's: `from`'s own, or the atlas it borrows from.
    auto borrow = [&](TextureAsset& from, int x, int y, int w, int h) {
        t.atlas = from.atlas ? from.atlas : &from;
        t.atlasX = (from.atlas ? from.atlasX : 0) + x;
        t.atlasY = (from.atlas ? from.atlasY : 0) + y;
        t.width = w;
        t.height = h;
        t.format = from.format;
        t.bytes = 0;
    };

    if (data) {
        // Where the colour texture of this file is not made as sRGB it holds the file's values already: borrow it.
        const auto c = textures_.find(path);
        const bool colourLoaded = c != textures_.end() && !c->second->placeholder;
        const bool decoded = colourLoaded
                                 ? (c->second->atlas ? c->second->atlas->enc : c->second->enc) == TexEncoding::Srgb
                                 : gpu_.texture_format(gpu::PixelFormat::Rgba8) != gpu::PixelFormat::Rgba8;
        if (!decoded || fs::extension(path) == ".exr") {  // half floats are never decoded: one image serves both
            // A colour load that failed is tried again here (a limit that refused it may have been raised since).
            TextureAsset* colour = c != textures_.end() && c->second->placeholder ? load_texture(path) : texture(path);
            if (colour->placeholder) {
                use_placeholder(t);  // the colour load recorded why
                return &t;
            }
            borrow(*colour, 0, 0, colour->width, colour->height);
            return loaded();
        }
    }

    // An export packed this texture into an atlas (assets.json `packed`): borrow the atlas's GPU image.
    if (const assets::PackedTexture packed = assets::packed_texture(path); !packed.atlas.empty()) {
        TextureAsset* atlas = data ? data_texture(packed.atlas) : texture(packed.atlas);
        if (atlas->placeholder) {
            // An atlas refused by an import limit loads once the limits are raised, and so do its pictures.
            bool atlasRefused = false;
            std::string atlasKey = fs::normalize(packed.atlas);
            if (atlasKey.empty()) atlasKey = packed.atlas;
            for (const Failure& f : failures_)
                if (f.kind == "texture" && f.path == atlasKey) atlasRefused = f.limitRefusal;
            return failed(std::format("texture '{}' is packed into the atlas '{}', which could not be loaded", path,
                                      packed.atlas),
                          atlasRefused ? "Raise the import limit that refused the atlas (see its error), or export the "
                                         "project again."
                                       : "Export the project again.",
                          atlasRefused);
        }
        borrow(*atlas, packed.x, packed.y, packed.w, packed.h);
        return loaded();
    }

    AssetLoadScope trace("texture",
                         path);  // the load trace's read and decode time (fa/core/load_trace.h); free without one
    // A picture whose use is measured, with a file that holds its levels: only the smallest ones are loaded now.
    if (virtual_->load(t, path, data)) return loaded();
    if (streaming_ && stream && !data && streaming_->load(t, path)) return loaded();
    // An export replaces a texture by its compressed twin (path + ".ktx2"): the twin is loaded in place of the original.
    const std::string twin = fs::extension(path) == kTextureTwinExtension ? path : path + kTextureTwinExtension;
    const bool ktx2On = feature_on(player_features(), Feature::KTX2);
    const bool twinUsable = usable_texture_twin(twin);  // with KTX2 off, only an uncompressed one
    if (!ktx2On && !twinUsable && fs::extension(path) == kTextureTwinExtension) {
        // The slim player has no Basis transcoder (M89): a .ktx2 is an error that names the way out. A PNG whose twin exists is read as
        // the PNG (the twin is ignored).
        const Error e = feature_unavailable_error(
            path, Feature::KTX2, "the .ktx2 file from the project and use a PNG or WebP picture instead");
        return failed(std::format("texture '{}' could not be loaded: {}", path, e.message), e.hint);
    }
    if (twinUsable) {
        std::string error, hint;
        bool limitRefusal = false;
        auto bytes = fs::read_bytes(twin);
        if (!bytes) error = bytes.error().message;
        if (bytes && is_raw_ktx2(bytes->data(), bytes->size())) {
            const bool srgb = !data && gpu_.texture_format(gpu::PixelFormat::Rgba8) != gpu::PixelFormat::Rgba8;
            auto p = decode_texture_file(path, twin, bytes->data(), bytes->size(), gpu::PixelFormat::Rgba8, srgb,
                                         importLimits_);
            if (p) {
                upload_rgba(t, p->image, p->chain, data);
                return loaded();
            }
            error = p.error().message;
            limitRefusal = is_import_limit_error(p.error());
            if (limitRefusal) hint = p.error().hint;
        } else if (feature_on(player_features(), Feature::KTX2)) {
            if (bytes && upload_ktx2(t, *bytes, twin, error, hint, limitRefusal, data)) return loaded();
        }
        return failed(std::format("texture '{}' could not be loaded: {}", twin, error),
                      hint.empty() ? "Export the project again." : hint, limitRefusal);
    }
    if (!fs::exists(path)) {
        return failed("texture " + missing_hint(path, fs::extension(path)), "");
    }
    // An .exr holds linear light past 1: uploaded as half floats, never through the 8-bit decoder.
    if (fs::extension(path) == ".exr") {
        auto bytes = fs::read_bytes(path);
        if (!bytes) return failed(std::format("texture '{}' could not be loaded: {}", path, bytes.error().message), "");
        ExrReadOptions options;
        options.channels = 4;
        options.maxBytes = std::min(importLimits_.maxDecompressedBytes, kMaxImageFloatBytes);
        auto header = exr_info(bytes->data(), bytes->size(), options);
        if (header)
            if (auto fit = check_image_size(importLimits_, header->width, header->height, path); !fit.ok())
                return failed(std::format("texture '{}' could not be loaded: {}", path, fit.error().message),
                              fit.error().hint, true);
        auto pixels = decode_exr(bytes->data(), bytes->size(), options);
        if (!pixels)
            return failed(std::format("texture '{}' could not be loaded: {}", path, pixels.error().message),
                          pixels.error().hint);
        if (!upload_linear(t, *pixels))
            return failed(std::format("texture '{}': this GPU cannot make a half-float texture (RGBA16F) of {}x{}",
                                      path, pixels->width, pixels->height),
                          "Use a smaller picture, or a PNG on this device.");
        return loaded();
    }
    auto img = load_image(path, importLimits_);
    if (!img)
        return failed(std::format("texture '{}' could not be loaded: {}", path, img.error().message), img.error().hint,
                      is_import_limit_error(img.error()));
    upload_texture(t, *img, true, data);
    return loaded();
}

TextureAsset* Assets::data_texture(const std::string& path) {
    // What is not a file has one form: a capture holds what the scene held.
    if (path.empty() || is_compute_id(path) || is_target_id(path)) return texture(path);
    if (is_runtime_id(path)) {
        TextureAsset* t = texture(path);
        // Its pixels are not kept on the CPU, so there is no second image to make of them.
        if (t->enc == TexEncoding::Srgb && !t->placeholder && warnedDataRuntime_.insert(path).second)
            FA_WARN("render",
                    "'{}' is a run-time texture, made as a colour: a material texture with \"data\": true reads it "
                    "decoded from sRGB in a linear scene. Use an image file for data.",
                    path);
        return t;
    }
    std::string key = fs::normalize(path);
    if (key.empty()) key = path;
    auto it = dataTextures_.find(key);
    if (it != dataTextures_.end()) {
        if (it->second->placeholder && retry_limit_refusal("texture", key))
            return load_texture(key, true);  // the limits changed
        if (!it->second->untraced.empty()) report_first_use(*it->second);
        return it->second.get();
    }
    if (LoadTrace::current_ahead_tag() == 0) return load_texture(key, true);
    std::vector<std::string> files;  // as texture(): reported at its first use
    TextureAsset* t = nullptr;
    {
        const LoadTrace::FileCollector collect(&files);
        t = load_texture(key, true);
    }
    if (t && !t->placeholder && !files.empty()) t->untraced = std::move(files);
    return t;
}

bool Assets::has_data_texture(const std::string& key) const {
    if (dataTextures_.count(key)) return true;
    // Without sRGB textures the colour one is what data_texture borrows.
    return gpu_.texture_format(gpu::PixelFormat::Rgba8) == gpu::PixelFormat::Rgba8 && has_texture(key);
}

void Assets::set_texture_streaming(const TextureStreamingSettings& settings, std::uint64_t uploadPerFrame) {
    streamingSettings_ = settings;
    uploadPerFrame_ = uploadPerFrame;
    if (!settings.enabled) {
        if (streaming_) streaming_->release_all();
        streaming_.reset();
    } else if (!streaming_) {
        streaming_ = std::make_unique<AssetStreaming>(*this);
    }
    apply_streaming_budget();
}

void Assets::set_streaming_budget_cap(int megabytes) {
    streamingBudgetCapMB_ = megabytes;
    apply_streaming_budget();
}

void Assets::apply_streaming_budget() {
    const int mb = std::min(texture_streaming_platform_budget_mb(streamingSettings_), streamingBudgetCapMB_);
    const std::uint64_t budget = std::uint64_t(std::max(mb, 0)) << 20;
    // Virtual textures page with streaming off too (a texture is virtual by its own import setting); their atlases and
    // whole copies come out of the same budget.
    virtual_->configure(true, budget);
    atlasBytes_ = virtual_->budget_bytes();
    if (streaming_) streaming_->set_budget(budget - std::min(budget, atlasBytes_), uploadPerFrame_);
}

void Assets::update_streaming() {
    virtual_->update();
    if (virtual_->budget_bytes() != atlasBytes_) apply_streaming_budget();
    if (streaming_) streaming_->update();
    if (pool_) pool_->collect(gpu_.device().frame_index());
}

void Assets::want_texture(const TextureAsset* t, float uvPerPixel) {
    if (!streaming_ || !t) return;
    const TextureAsset* s = t->atlas ? t->atlas : t;
    if (s->stream) streaming_->want(*s->stream, uvPerPixel);
}

int Assets::complete_streaming() { return virtual_->complete() + (streaming_ ? streaming_->complete() : 0); }

VirtualTextureStats Assets::virtual_stats() const { return virtual_->stats(); }

TextureStreamingStats Assets::streaming_stats() const {
    return streaming_ ? streaming_->stats() : TextureStreamingStats{};
}

const StreamedTexture* Assets::streamed(const TextureAsset& t) const {
    return streaming_ ? streaming_->find(t) : nullptr;
}

TextureAsset* Assets::texture(const std::string& path) { return find_texture(path, false); }

TextureAsset* Assets::streamed_texture(const std::string& path) { return find_texture(path, streaming_ != nullptr); }

TextureAsset* Assets::find_texture(const std::string& path, bool stream) {
    if (path.empty()) return white_.get();
    if (is_runtime_id(path)) {  // before fs::normalize: the id is not a file path
        if (auto r = runtime_.find(path); r != runtime_.end()) return r->second.get();
        auto& slot = textures_[path];
        if (!slot) {
            slot = std::make_unique<TextureAsset>();
            slot->path = path;
            note_failure(
                "texture", path,
                std::format(
                    "'{}' is not a texture file but a run-time texture id, and no such texture exists now (it was "
                    "destroyed with texture.destroy(), or it was made by an earlier run of the game).",
                    path),
                "Make the texture again with render.captureTexture() or render.textureFromPNG() and use its `id`.");
            use_placeholder(*slot);
        }
        return slot.get();
    }
    if (is_compute_id(
            path)) {  // a storage image of a compute material: live, never cached (compute.resize_image remakes it)
        std::string why;
        TextureAsset* t = computeResolver_ ? computeResolver_(path, &why) : nullptr;
        if (t) {
            if (!failures_.empty())  // an older "no such image" record is stale now
                failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                               [&](const Failure& f) { return f.kind == "texture" && f.path == path; }),
                                failures_.end());
            return t;
        }
        if (drawing_)
            note_failure("texture", path,
                         why.empty() ? std::format("'{}' is a compute image id but no such image exists now.", path)
                                     : why,
                         "Make the image with compute.create_image and use its `textureId`; compute.list_images names "
                         "the live ones.");
        return placeholderTex_.get();
    }
    if (is_target_id(
            path)) {  // a render target: live, never cached (its image is remade when the camera's size changes)
        TextureAsset* t = targetResolver_ ? targetResolver_(path.substr(7)) : nullptr;
        if (t) {
            if (!failures_.empty())  // a camera renders into it now: an older "nobody renders into it" record is stale
                failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                               [&](const Failure& f) { return f.kind == "texture" && f.path == path; }),
                                failures_.end());
            return t;
        }
        if (drawing_)
            note_failure(
                "texture", path,
                std::format(
                    "'{}' is a render target id but no active Camera renders into it now (Camera.renderTarget = '{}'). "
                    "Until one does, the missing-texture checker is drawn.",
                    path, path.substr(7)),
                "Add a Camera entity with \"renderTarget\": \"" + path.substr(7) +
                    "\" (and a renderTargetSize), keep it active, "
                    "and check the name against the camera's.");
        return placeholderTex_.get();
    }
    std::string key = fs::normalize(path);
    if (key.empty()) key = path;
    auto it = textures_.find(key);
    if (it != textures_.end()) {
        if (it->second->placeholder && retry_limit_refusal("texture", key))
            return load_texture(key, false, stream);  // the limits changed
        if (!it->second->untraced.empty()) report_first_use(*it->second);
        // Something that does not say how finely it draws the picture: all of it, from now on.
        if (!stream && streaming_) streaming_->pin(*it->second);
        return it->second.get();
    }
    if (LoadTrace::current_ahead_tag() == 0) {
        TextureAsset* t = load_texture(key, false, stream);
        if (stream && streaming_ && t && t != placeholderTex_.get()) streaming_->derive(*t, key);
        return t;
    }
    // Loaded while a background load adopts a model (its texture was not prepared on its own): the files it reads are
    // reported at its first use, like those of a prepared texture.
    std::vector<std::string> files;
    TextureAsset* t = nullptr;
    {
        const LoadTrace::FileCollector collect(&files);
        t = load_texture(key, false, stream);
    }
    if (stream && streaming_ && t && t != placeholderTex_.get()) streaming_->derive(*t, key);
    if (t && t != placeholderTex_.get() && !files.empty()) t->untraced = std::move(files);
    return t;
}

bool Assets::has_loaded(const std::string& path) const { return textures_.count(path) || meshes_.count(path); }

MeshAsset* Assets::load_mesh(const std::string& name) {
    auto& slot = meshes_[name];
    if (!slot) slot = std::make_unique<MeshAsset>();
    MeshAsset& m = *slot;
    destroy_mesh(m);
    ++m.geometryVersion;
    m.key = name;
    m.placeholder = false;
    std::vector<MeshVertex> v;
    std::vector<std::uint32_t> idx;
    if (build_primitive(name, v, idx)) {
        GeometryPool* const pool = upload_pool();
        SubMesh sm = upload_submesh(gpu_.device(), v, idx, name.c_str(), accelInput_, false, pool,
                                    pool ? &gpu_.commands() : nullptr);
        if (texture_streaming()) sm.uvDensity = mesh_uv_density(v, idx);
        m.bmin = sm.bmin;
        m.bmax = sm.bmax;
        m.parts.push_back(sm);
        return &m;
    }
    // A glTF/GLB asset path.
    static const char* kPrimitives = "cube, sphere, plane, cylinder, capsule, cone, quad";
    std::string ext = fs::extension(name);
    if (ext != ".gltf" && ext != ".glb") {
        std::vector<std::string> names = {"cube", "sphere", "plane", "cylinder", "capsule", "cone", "quad"};
        note_failure("mesh", name,
                     std::format("unknown mesh '{}'. {} Or use the path of a .gltf/.glb file (primitives: {}).", name,
                                 did_you_mean(name, names), kPrimitives),
                     "");
        m.placeholder = true;
        m.parts = placeholderMesh_->parts;  // shared GPU handles
        m.bmin = placeholderMesh_->bmin;
        m.bmax = placeholderMesh_->bmax;
        meshSources_.erase(name);
        return &m;
    }
    if (!feature_on(player_features(), Feature::Mesh3D)) {
        // The slim player has no glTF loader (M89): a model is one reported failure, drawn as the placeholder (which nothing draws
        // there: the 3D pipeline is not in that player either).
        const Error e =
            feature_unavailable_error(name, Feature::Mesh3D, "the model (a MeshRenderer or LodGroup that names it)");
        note_failure("mesh", name, e.message, e.hint);
        m.placeholder = true;
        m.parts = placeholderMesh_->parts;
        m.bmin = placeholderMesh_->bmin;
        m.bmax = placeholderMesh_->bmax;
        meshSources_.erase(name);
        return &m;
    }
    meshSources_[name] = name;
    std::string path = fs::normalize(name);
    std::string error;
    bool ok = false, limitRefusal = false;
    if (!fs::exists(path)) {
        error = "mesh " + missing_hint(path, ext);
    } else {
        MeshLoader loader(*this);
        MeshAsset tmp;
        ok = loader.load(path, tmp, error, limitRefusal);
        if (ok) {
            m.parts = std::move(tmp.parts);
            m.embedded = std::move(tmp.embedded);
            m.hasWind = tmp.hasWind;
            m.bmin = tmp.bmin;
            m.bmax = tmp.bmax;
        } else {
            error = "mesh " + error;
        }
    }
    if (!ok) {
        note_failure("mesh", name, error, "", limitRefusal);
        m.placeholder = true;
        m.parts = placeholderMesh_->parts;
        m.bmin = placeholderMesh_->bmin;
        m.bmax = placeholderMesh_->bmax;
    }
    return &m;
}

void prepare_displaced_part(DisplacedPart& part, bool accel) {
    // The wind channel, as MeshLoader::upload makes it.
    part.wind.clear();
    part.wind.reserve(part.color1.size() * 2);
    for (const std::uint32_t c : part.color1) {
        part.wind.push_back(float(c & 0xFFFFu));
        part.wind.push_back(float(c >> 16));
    }
    compute_bounds(part.vertices, part.bmin, part.bmax);
    if (accel)
        part.emitter = std::make_shared<const EmitterGeometry>(make_emitter_geometry(
            part.vertices.data(), sizeof(MeshVertex), part.vertices.size(), part.indices.data(), part.indices.size()));
}

bool Assets::upload_displaced(DisplacedUpload& up, const DisplacedCut& cut, std::size_t& budget) {
    // The copy into a page is a command outside a pass.
    if (gpu_.commands().pass_state() != gpu::PassState::None) return false;
    const MeshAsset& base = *up.base;
    while (up.part < cut.parts.size() && !base.parts.empty()) {
        const DisplacedPart& part = cut.parts[up.part];
        if (up.piece < 0) {
            const SubMesh* from = &base.parts[std::min(up.part, base.parts.size() - 1)];
            for (const SubMesh& p : base.parts)
                if (p.gltfMaterial == part.material) {
                    from = &p;
                    break;
                }
            SubMesh sm;
            // The material is the flat part's; its textures stay the flat mesh's (drop_displaced_of when those go).
            sm.materialName = from->materialName;
            sm.gltfMaterial = from->gltfMaterial;
            sm.baseColor = from->baseColor;
            sm.normalScale = from->normalScale;
            sm.occlusionStrength = from->occlusionStrength;
            sm.hasPbr = from->hasPbr;
            sm.layers = from->layers;
            sm.layersPacked = from->layersPacked;
            sm.metallic = from->metallic;
            sm.roughness = from->roughness;
            sm.emissiveFactor = from->emissiveFactor;
            sm.doubleSided = from->doubleSided;
            sm.blended = from->blended;
            sm.alphaClip = from->alphaClip;
            sm.alphaCutoff = from->alphaCutoff;
            sm.hasUv = from->hasUv;
            if (texture_streaming() && sm.hasUv) sm.uvDensity = part.uvDensity;
            sm.texture = from->texture;
            sm.mrTex = from->mrTex;
            sm.normalTex = from->normalTex;
            sm.occlusionTex = from->occlusionTex;
            sm.emissiveTex = from->emissiveTex;
            sm.vertexCount = int(part.vertices.size());
            sm.indexCount = int(part.indices.size());
            sm.bmin = part.bmin;
            sm.bmax = part.bmax;
            if (accelInput_) {
                sm.emitter = part.emitter;
                if (!sm.emitter)  // ray tracing was switched on while the cut was made
                    sm.emitter = std::make_shared<const EmitterGeometry>(
                        make_emitter_geometry(part.vertices.data(), sizeof(MeshVertex), part.vertices.size(),
                                              part.indices.data(), part.indices.size()));
            }
            if (GeometryPool* const pool = sm.blended ? nullptr : upload_pool()) {
                std::uint8_t mask = 0;
                if (!part.uv1.empty()) mask |= std::uint8_t(1u << std::size_t(PoolStream::Uv1));
                if (!part.color1.empty())
                    mask |=
                        std::uint8_t((1u << std::size_t(PoolStream::Color1)) | (1u << std::size_t(PoolStream::Wind)));
                if (const auto pooled =
                        pool->reserve(part.vertices.size(), part.indices.size(), mask, gpu_.device().frame_index()))
                    use_pooled(sm, *pooled);
            }
            up.mesh.parts.push_back(std::move(sm));
            up.piece = 0;
            up.first = 0;
        }
        SubMesh& sm = up.mesh.parts.back();
        // The buffers of a part, in the order of `piece`.
        struct Piece {
            const void* data;
            std::size_t count, stride, poolData;
            gpu::Buffer* own;
            const char* label;
        };
        const auto stream = [](PoolStream k) { return GeometryPool::kStreamData + std::size_t(k); };
        const std::array<Piece, 5> pieces{{
            {part.vertices.data(), part.vertices.size(), sizeof(MeshVertex), GeometryPool::kVertexData, &sm.vb,
             base.key.c_str()},
            {part.indices.data(), part.indices.size(), sizeof(std::uint32_t), GeometryPool::kIndexData, &sm.ib,
             base.key.c_str()},
            {part.uv1.data(), part.uv1.size() / 2, 2 * sizeof(float), stream(PoolStream::Uv1), &sm.uv1Vb, "uv1"},
            {part.color1.data(), part.color1.size(), sizeof(std::uint32_t), stream(PoolStream::Color1), &sm.color1Vb,
             "color1"},
            {part.wind.data(), part.wind.size() / 2, 2 * sizeof(float), stream(PoolStream::Wind), &sm.windVb, "wind"},
        }};
        const Piece& p = pieces[std::size_t(up.piece)];
        if (p.count > 0) {
            if (budget == 0) return false;
            if (sm.poolMesh) {
                const std::size_t count = std::min(p.count - up.first, std::max<std::size_t>(budget / p.stride, 1));
                gpu_.note_work();
                if (!pool_->write(gpu_.commands(), sm.poolMesh, p.poolData, up.first,
                                  static_cast<const std::byte*>(p.data) + up.first * p.stride, std::uint32_t(count))) {
                    // No memory for the source of the copy: the part gets buffers of its own instead.
                    pool_->release(sm.poolMesh, gpu_.device().frame_index());
                    sm.poolMesh = 0;
                    sm.vb = sm.ib = sm.uv1Vb = sm.color1Vb = sm.windVb = {};
                    sm.baseVertex = sm.ibOffset = sm.uv1At = sm.color1At = sm.windAt = 0;
                    up.piece = 0;
                    up.first = 0;
                    continue;
                }
                up.first += std::uint32_t(count);
                budget -= std::min(budget, count * p.stride);
                if (up.first < p.count) continue;
            } else {
                // A buffer of its own: made with its data when the whole piece fits what is left of this frame's budget,
                // else made empty and filled a budget's worth a frame (nothing draws it until the mesh is whole).
                const std::size_t bytes = p.count * p.stride;
                const bool index = up.piece == 1;
                const bool accel = up.piece <= 2 && accelInput_;
                if (up.first == 0 && bytes <= budget) {
                    *p.own = make_data_buffer(gpu_.device(), p.data, bytes, p.label, index, accel);
                    budget -= bytes;
                } else {
                    if (up.first == 0) *p.own = make_data_buffer(gpu_.device(), nullptr, bytes, p.label, index, accel);
                    const std::size_t count = std::min(p.count - up.first, std::max<std::size_t>(budget / p.stride, 1));
                    gpu_.note_work();
                    if (stage_copy(gpu_.device(), gpu_.commands(), *p.own, up.first * p.stride,
                                   static_cast<const std::byte*>(p.data) + up.first * p.stride, count * p.stride,
                                   index)) {
                        up.first += std::uint32_t(count);
                    } else {
                        // No memory for the source of the copy: the buffer is made with all its data at once.
                        gpu_.device().destroy_buffer(*p.own);
                        *p.own = make_data_buffer(gpu_.device(), p.data, bytes, p.label, index, accel);
                        up.first = std::uint32_t(p.count);
                    }
                    budget -= std::min(budget, count * p.stride);
                    if (up.first < p.count) continue;
                }
            }
        }
        up.first = 0;
        if (++up.piece == int(pieces.size())) {
            up.piece = -1;
            ++up.part;
        }
    }
    return true;
}

void Assets::commit_displaced(MeshAsset& out, DisplacedUpload& up, const DisplacedCut& cut) {
    destroy_mesh(out);
    ++out.geometryVersion;
    out.parts = std::move(up.mesh.parts);
    up.mesh.parts.clear();
    for (std::size_t i = 0; i < out.parts.size(); ++i) {
        const bool wind = !cut.parts[i].color1.empty();
        out.hasWind = out.hasWind || wind;
        if (out.parts[i].alphaClip && clipPartHook_) clipPartHook_(wind);
    }
    out.bmin = cut.bmin;
    out.bmax = cut.bmax;
    out.displacedFile = cut.file;
}

MeshAsset* Assets::sprite_quad(const TextureAsset* tex, const Rect& region, bool flipX, bool flipY, float cutoff) {
    // The uv rectangle of the region (the atlas offset included when the texture is packed). A texture that is not known (a solid
    // quad, a render target before its first frame) or has no size shows the whole of it.
    float u0 = 0, v0 = 0, u1 = 1, v1 = 1;
    if (tex && tex->width > 0 && tex->height > 0 && region.w > 0.0f && region.h > 0.0f) {
        const Vec2 lo = tex->uv(region.x, region.y), hi = tex->uv(region.x + region.w, region.y + region.h);
        u0 = lo.x;
        v0 = lo.y;
        u1 = hi.x;
        v1 = hi.y;
    } else if (tex && tex->atlas) {
        const Vec2 lo = tex->uv(0, 0), hi = tex->uv(float(tex->width), float(tex->height));
        u0 = lo.x;
        v0 = lo.y;
        u1 = hi.x;
        v1 = hi.y;
    }
    if (flipX) std::swap(u0, u1);
    if (flipY) std::swap(v0, v1);
    const std::uint32_t cut =
        std::uint32_t(std::lround(std::clamp(std::isfinite(cutoff) ? cutoff : 0.5f, 0.0f, 1.0f) * 255.0f));
    auto bits = [](float f) {
        if (f == 0.0f) f = 0.0f;  // -0 and +0 are one key
        std::uint32_t b;
        std::memcpy(&b, &f, sizeof b);
        return b;
    };
    std::array<std::uint32_t, 5> key{bits(u0), bits(v0), bits(u1), bits(v1), cut};
    auto it = spriteQuads_.find(key);
    if (it != spriteQuads_.end()) return it->second.get();
    if (spriteQuads_.size() >= kMaxSpriteQuads) {
        if (!spriteQuadsWarned_) {
            spriteQuadsWarned_ = true;
            FA_WARN("render",
                    "Billboard: more than {} different sprite frames are on screen (distinct region, flip and "
                    "alphaCutoff); the extra ones draw the whole texture",
                    kMaxSpriteQuads);
        }
        const std::array<std::uint32_t, 5> whole{bits(0.0f), bits(0.0f), bits(1.0f), bits(1.0f), 128u};
        it = spriteQuads_.find(whole);
        if (it != spriteQuads_.end()) return it->second.get();
        key = whole;
        u0 = v0 = 0.0f;
        u1 = v1 = 1.0f;
    }
    // Corners from the bottom-left, counter-clockwise seen from +Z. The mesh's v runs down the picture (v0 = top row).
    std::vector<MeshVertex> v;
    v.push_back({0, 0, 0, 0, 0, 1, u0, v1});
    v.push_back({1, 0, 0, 0, 0, 1, u1, v1});
    v.push_back({1, 1, 0, 0, 0, 1, u1, v0});
    v.push_back({0, 1, 0, 0, 0, 1, u0, v0});
    std::vector<std::uint32_t> idx{0, 1, 2, 0, 2, 3};
    generate_tangents(v, idx);
    auto mesh = std::make_unique<MeshAsset>();
    mesh->key = "<sprite quad>";
    SubMesh sm = upload_submesh(gpu_.device(), v, idx, "sprite-quad", accelInput_);
    sm.doubleSided = true;
    sm.alphaClip = true;
    sm.alphaCutoff = float(key[4]) / 255.0f;
    mesh->bmin = sm.bmin;
    mesh->bmax = sm.bmax;
    mesh->parts.push_back(sm);
    if (clipPartHook_) clipPartHook_(false);
    return spriteQuads_.emplace(key, std::move(mesh)).first->second.get();
}

std::unique_ptr<MeshAsset> Assets::canvas_mesh(const WorldCanvas& canvas) {
    const Vec2 px = canvas_pixels(canvas);
    const int columns = canvas_curve_radius(canvas) > 0.0f ? 48 : 1;
    std::vector<MeshVertex> v;
    std::vector<std::uint32_t> idx;
    const int faces = canvas.doubleSided ? 2 : 1;
    for (int face = 0; face < faces; ++face) {
        const float side = face == 0 ? 1.0f : -1.0f;
        const auto base = std::uint32_t(v.size());
        for (int i = 0; i <= columns; ++i) {
            const float u = float(i) / float(columns);
            for (int row = 0; row < 2; ++row) {  // 0 = top, 1 = bottom
                const Vec2 at{u * px.x, float(row) * px.y};
                const Vec3 p = canvas_local_point(canvas, at), n = canvas_local_normal(canvas, at) * side;
                v.push_back({p.x, p.y, p.z, n.x, n.y, n.z, face == 0 ? u : 1.0f - u, float(row)});
            }
        }
        for (int i = 0; i < columns; ++i) {
            const std::uint32_t tl = base + std::uint32_t(i) * 2, bl = tl + 1, tr = tl + 2, br = tl + 3;
            if (face == 0)
                idx.insert(idx.end(), {bl, br, tr, bl, tr, tl});
            else
                idx.insert(idx.end(), {bl, tr, br, bl, tl, tr});
        }
    }
    generate_tangents(v, idx);
    auto mesh = std::make_unique<MeshAsset>();
    mesh->key = "<world canvas>";
    SubMesh sm = upload_submesh(gpu_.device(), v, idx, "world-canvas", accelInput_);
    sm.blended = true;
    mesh->bmin = sm.bmin;
    mesh->bmax = sm.bmax;
    mesh->parts.push_back(sm);
    return mesh;
}

MeshAsset* Assets::mesh(const std::string& name) {
    if (MeshStore::is_id(name)) return procedural_mesh(name);
    if (is_voxel_name(name)) return voxel_mesh(name);
    if (displacement::is_name(name)) return displaced_mesh(name);
    std::string key = name.empty() ? std::string("cube") : name;
    auto it = meshes_.find(key);
    if (it != meshes_.end()) {
        if (it->second->placeholder && retry_limit_refusal("mesh", key)) {  // the limits changed
            it->second->parts.clear();  // the checker's handles, owned by the placeholder
            return load_mesh(key);
        }
        if (!it->second->untraced.empty()) report_first_use(*it->second);
        return it->second.get();
    }
    return load_mesh(key);
}

MeshAsset* Assets::mesh_subset(MeshAsset& src, const std::vector<int>& parts) {
    std::vector<MeshSubset>& list = subsets_[&src];
    MeshSubset* found = nullptr;
    for (MeshSubset& s : list)
        if (s.parts == parts) found = &s;
    if (!found) {
        found = &list.emplace_back();
        found->parts = parts;
        found->asset = std::make_unique<MeshAsset>();
        found->asset->origin = &src;
        found->asset->originParts = parts;
    }
    MeshAsset& out = *found->asset;
    bool current = out.parts.size() == parts.size() && out.geometryVersion == src.geometryVersion;
    for (std::size_t i = 0; current && i < parts.size(); ++i)
        current = out.parts[i].vb.id == src.parts[std::size_t(parts[i])].vb.id;
    if (current) return &out;
    if (!out.parts.empty() && meshRelease_) meshRelease_(&out);  // the source was replaced in place
    out.key = src.key;
    out.parts.clear();
    out.hasWind = false;
    for (const int i : parts) {
        out.parts.push_back(src.parts[std::size_t(i)]);
        out.hasWind = out.hasWind || out.parts.back().windVb.id != 0;
    }
    out.bmin = src.bmin;
    out.bmax = src.bmax;
    out.placeholder = src.placeholder;
    out.geometryVersion = src.geometryVersion;
    out.morphNames = src.morphNames;
    return &out;
}

void Assets::drop_subsets(const MeshAsset& src) {
    const auto it = subsets_.find(&src);
    if (it == subsets_.end()) return;
    if (meshRelease_)
        for (const MeshSubset& s : it->second) meshRelease_(s.asset.get());
    subsets_.erase(it);
}

// ---------------------------------------------------------------------------
// Lightmaps (M73.4a)
// ---------------------------------------------------------------------------
namespace {
constexpr std::uint64_t kLightmapMaxGpuBytes = std::uint64_t(1) << 30;  // the pages of one scene, RGBA16F

// The size a Radiance file says it has ("-Y <height> +X <width>", the line after the blank line that ends the header),
// read without decoding a pixel. False when the header does not have that line (decode_hdr then reports what is wrong).
bool hdr_header_size(const std::vector<std::uint8_t>& bytes, std::int64_t& width, std::int64_t& height) {
    const std::size_t limit = std::min<std::size_t>(bytes.size(), 4096);
    std::size_t lineStart = 0;
    bool afterBlank = false;
    for (std::size_t i = 0; i < limit; ++i) {
        if (bytes[i] != '\n') continue;
        const std::string line(reinterpret_cast<const char*>(bytes.data()) + lineStart, i - lineStart);
        lineStart = i + 1;
        if (afterBlank) {
            long long h = 0, w = 0;
            if (std::sscanf(line.c_str(), "-Y %lld +X %lld", &h, &w) != 2 || h <= 0 || w <= 0) return false;
            width = w;
            height = h;
            return true;
        }
        afterBlank = line.empty() || line == "\r";
    }
    return false;
}
}  // namespace

void Assets::destroy_lightmap_set() {
    if (!lightmapSet_) return;
    for (LightmapPageGpu& pg : lightmapSet_->pages) {
        if (pg.view.id) gpu_.device().destroy_view(pg.view);
        if (pg.image.id) gpu_.device().destroy_image(pg.image);
    }
    lightmapSet_.reset();
}

const LightmapSetAsset* Assets::lightmaps(const std::string& manifestPath) {
    if (manifestPath.empty()) {
        if (lightmapSet_ || !lightmapSetPath_.empty()) {
            destroy_lightmap_set();
            lightmapSetPath_.clear();
        }
        return nullptr;
    }
    if (manifestPath == lightmapSetPath_) {
        if (!lightmapSet_ || !lightmapSet_->ok) return nullptr;
        if (lightmapSet_->probesCellular && lightmapSet_->probesStreamed != probeStreaming_) {
            load_lightmap_probes(*lightmapSet_, manifestPath);
            lightmapSet_->serial = ++probeBakeSerial_;
        }
        return lightmapSet_.get();
    }
    destroy_lightmap_set();
    lightmapSetPath_ = manifestPath;
    failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                   [&](const Failure& f) {
                                       return f.kind == "lightmap" || f.kind == "lightmap-page" ||
                                              f.kind == "lightmap-probes" || f.kind == "lightmap-stale";
                                   }),
                    failures_.end());
    lightmapSet_ = std::make_unique<LightmapSetAsset>();
    lightmapSet_->path = manifestPath;
    lightmapSet_->serial = ++probeBakeSerial_;
    lightmapSet_->bakeSerial = lightmapSet_->serial;
    const std::string path = fs::normalize(manifestPath);
    auto manifest = load_lightmap_manifest(path);
    if (!manifest) {
        note_failure("lightmap", manifestPath,
                     "SceneSettings.lightmaps: " + manifest.error().message +
                         " The scene is drawn without its lightmap.",
                     manifest.error().hint);
        return nullptr;
    }
    lightmapSet_->manifest = std::move(*manifest);
    LightmapSetAsset& set = *lightmapSet_;
    std::uint64_t total = 0;
    for (const LightmapPage& pg : set.manifest.pages) total += std::uint64_t(pg.width) * std::uint64_t(pg.height) * 8u;
    if (total > kLightmapMaxGpuBytes) {
        note_failure(
            "lightmap", manifestPath,
            std::format("{}: the pages hold {} MB of lightmap, more than the {} MB a scene may use. The scene is drawn "
                        "without its lightmap.",
                        manifestPath, total >> 20, kLightmapMaxGpuBytes >> 20),
            "Bake again with a lower density (a smaller MeshRenderer.lightmapScale or a lower texelsPerMeter).");
        return nullptr;
    }
    set.ok = true;
    set.pages.resize(set.manifest.pages.size());
    for (std::size_t i = 0; i < set.pages.size(); ++i) {
        LightmapPageGpu& page = set.pages[i];
        const LightmapPage& want = set.manifest.pages[i];
        page.file = want.file;
        page.width = want.width;
        page.height = want.height;
        const std::string ptr = "/pages/" + std::to_string(i) + "/file";
        // The header says the size before any pixel is decoded: a page that is not the size of the manifest (or whose
        // size alone is more than a scene may use) is refused without allocating its pixels.
        auto bytes = fs::read_bytes(fs::normalize(want.file));
        std::int64_t fileW = 0, fileH = 0;
        bool sized = false;
        if (bytes && is_exr(bytes->data(), bytes->size())) {
            if (auto info = float_picture_info(bytes->data(), bytes->size())) {
                fileW = info->width;
                fileH = info->height;
                sized = true;
            }
        } else if (bytes) {
            sized = hdr_header_size(*bytes, fileW, fileH);
        }
        if (sized && (fileW != want.width || fileH != want.height ||
                      std::uint64_t(fileW) * std::uint64_t(fileH) * 8u > kLightmapMaxGpuBytes)) {
            note_failure(
                "lightmap-page", want.file,
                std::format("{}{}: the page '{}' is {}x{} texels but the manifest says {}x{} (a scene may use {} MB "
                            "of lightmap). Entities on this page are drawn without a lightmap.",
                            manifestPath, ptr, want.file, fileW, fileH, want.width, want.height,
                            kLightmapMaxGpuBytes >> 20),
                "The page and the manifest are from different bakes: bake the lightmap again.");
            continue;
        }
        // The size of the manifest is what this page may take (the header was checked against it above, and against what a
        // scene may use): a page up to kLightmapMaxPageSize square is legal, whatever the budget of an environment map is.
        Result<ImageF> img =
            bytes ? decode_float_picture(bytes->data(), bytes->size(), image_float_bytes(want.width, want.height, 3))
                  : Result<ImageF>(bytes.error());
        if (!img) {
            note_failure("lightmap-page", want.file,
                         std::format("{}{}: the lightmap page '{}' could not be read: {} Entities on this page are "
                                     "drawn without a lightmap.",
                                     manifestPath, ptr, want.file, img.error().message),
                         img.error().hint.empty()
                             ? "Bake the lightmap again (lightmap.bake) or fix the path in the manifest."
                             : img.error().hint);
            continue;
        }
        if (img->width != want.width || img->height != want.height) {
            note_failure("lightmap-page", want.file,
                         std::format("{}{}: the page '{}' is {}x{} texels but the manifest says {}x{}. Entities on "
                                     "this page are drawn without a "
                                     "lightmap.",
                                     manifestPath, ptr, want.file, img->width, img->height, want.width, want.height),
                         "The page and the manifest are from different bakes: bake the lightmap again.");
            continue;
        }
        std::vector<std::uint16_t> half(std::size_t(img->width) * std::size_t(img->height) * 4);
        for (std::size_t px = 0; px < half.size() / 4; ++px) {
            const float* src = &img->data[px * std::size_t(img->channels)];
            for (int c = 0; c < 3; ++c) half[px * 4 + std::size_t(c)] = float_to_half_bits(src[c]);
            half[px * 4 + 3] = 0x3C00;  // 1.0
        }
        gpu::ImageDesc d;
        d.width = img->width;
        d.height = img->height;
        d.pixelFormat = gpu::PixelFormat::Rgba16F;
        d.data.mipLevels[0] = gpu::Range{half.data(), half.size() * sizeof(std::uint16_t)};
        d.label = want.file.c_str();
        const gpu::Image pageImage = gpu_.device().make_image(d);
        page.image = pageImage;
        if (gpu_.device().state(pageImage) != gpu::ResourceState::Valid) {
            gpu_.device().destroy_image(pageImage);
            page.image = {};
            note_failure("lightmap-page", want.file,
                         std::format("{}{}: the GPU rejected the lightmap page '{}' ({}x{} RGBA16F). Entities on this "
                                     "page are drawn without a lightmap.",
                                     manifestPath, ptr, want.file, img->width, img->height),
                         "Bake again with smaller pages (the GPU's largest texture is smaller than this page).");
            continue;
        }
        gpu::ViewDesc vd;
        vd.texture.image = pageImage;
        vd.label = want.file.c_str();
        page.view = gpu_.device().make_view(vd);
        page.bytes = half.size() * sizeof(std::uint16_t);
        set.bytes += page.bytes;
        page.ok = true;
    }
    load_lightmap_probes(set, manifestPath);
    return &set;
}

// The light probes (M73.4d) of the bake: a file that cannot be read leaves the moving objects on the sky's ambient light.
void Assets::load_lightmap_probes(LightmapSetAsset& set, const std::string& manifestPath) {
    set.probes = {};
    set.wholeProbes.reset();
    set.probesStreamed = false;
    set.probesCellular = false;
    if (set.manifest.probes.file.empty()) return;
    const std::string& file = set.manifest.probes.file;
    set.probesFile = fs::normalize(file);
    // M126.2b: a streamed world takes the header and the directory of the volumes that follow its cells, not their bricks.
    auto read = [&]() -> Result<ProbeSet> {
        if (!probeStreaming_) return load_probe_set(set.probesFile);
        auto dir = load_probe_directory(set.probesFile);
        if (!dir) return dir;
        const bool cellular = std::any_of(dir->volumes.begin(), dir->volumes.end(),
                                          [](const ProbeVolumeData& v) { return v.cellSize > 0.0; });
        if (!cellular) return load_probe_set(set.probesFile);
        for (ProbeVolumeData& v : dir->volumes) {
            if (v.cellSize > 0.0 || v.chunks.empty()) continue;
            auto whole = load_probe_chunk(set.probesFile, v, 0);
            if (!whole) return whole.error();
            v = std::move(*whole);
        }
        set.probesStreamed = true;
        return dir;
    };
    auto probes = read();
    if (!probes) {
        note_failure("lightmap-probes", file,
                     manifestPath + "/probes/file: " + probes.error().message +
                         " Moving objects are lit by the sky's ambient light.",
                     probes.error().hint);
    } else if (std::int64_t(probes->size()) != std::int64_t(set.manifest.probes.count)) {
        note_failure("lightmap-probes", file,
                     std::format("{}/probes/count: the manifest says {} probes but '{}' holds {}. Moving objects "
                                 "are lit by the sky's ambient light.",
                                 manifestPath, set.manifest.probes.count, file, probes->size()),
                     "The probe file and the manifest are from different bakes: bake the lightmap again.");
    } else {
        set.probes = std::move(*probes);
        set.probesCellular = std::any_of(set.probes.volumes.begin(), set.probes.volumes.end(),
                                         [](const ProbeVolumeData& v) { return v.cellSize > 0.0; });
    }
    if (set.probes.volumes.empty()) set.probesStreamed = false;
}

const ProbeSet& Assets::whole_probes(const LightmapSetAsset& set) {
    if (!set.probesStreamed) return set.probes;
    if (!set.wholeProbes) {
        auto whole = load_probe_set(set.probesFile);
        set.wholeProbes = std::make_unique<ProbeSet>(whole ? std::move(*whole) : set.probes);
    }
    return *set.wholeProbes;
}

bool Assets::lightmap_use(const LightmapSetAsset& set, const std::string& entityId, MeshAsset& mesh,
                          const std::string& meshName, LightmapUse& out) {
    const LightmapEntry* e = set.manifest.find(entityId);
    if (!e || e->page < 0 || std::size_t(e->page) >= set.pages.size()) return false;
    const LightmapPageGpu& page = set.pages[std::size_t(e->page)];
    if (!page.ok || mesh.placeholder || MeshStore::is_id(mesh.key)) return false;
    if (e->mesh != meshName) return false;  // another mesh than the one baked (or a lod level): drawn without
    if (!mesh.lightmap) {
        mesh.lightmap = std::make_unique<MeshLightmap>();
        MeshLightmap& lm = *mesh.lightmap;
        auto built = build_lightmap_mesh(meshName);
        if (!built) {
            note_failure("lightmap-stale", mesh.key,
                         "lightmap of '" + meshName + "': " + built.error().message +
                             " Entities with this mesh are drawn without a lightmap.",
                         built.error().hint);
        } else if (built->geo.uvKind == "gltf") {
            lm.parts = mesh.parts;  // its own buffers: TEXCOORD_1 is the lightmap UV
            lm.ok = !lm.parts.empty() && lm.parts.size() + 1 == built->geo.partFirstIndex.size();
            if (lm.ok)
                for (SubMesh& p : lm.parts)
                    if (!p.uv1Vb.id) lm.ok = false;
        } else {
            lm.parts = mesh.parts;
            lm.ok = !lm.parts.empty() && lm.parts.size() + 1 == built->geo.partFirstIndex.size();
            if (lm.ok) {
                const LightmapBuild& b = *built;
                lm.vb =
                    make_data_buffer(gpu_.device(), b.verts.data(), b.verts.size() * sizeof(MeshVertex), "lightmap-vb");
                lm.ib = make_data_buffer(gpu_.device(), b.geo.indices.data(),
                                         b.geo.indices.size() * sizeof(std::uint32_t), "lightmap-ib", true);
                std::vector<float> uv;
                uv.reserve(b.geo.uv.size() * 2);
                for (const Vec2& t : b.geo.uv) {
                    uv.push_back(t.x);
                    uv.push_back(t.y);
                }
                lm.uv = make_data_buffer(gpu_.device(), uv.data(), uv.size() * sizeof(float), "lightmap-uv");
                if (!b.color1.empty())
                    lm.color1 = make_data_buffer(gpu_.device(), b.color1.data(),
                                                 b.color1.size() * sizeof(std::uint32_t), "lightmap-color1");
                for (std::size_t i = 0; i < lm.parts.size(); ++i) {
                    SubMesh& p = lm.parts[i];
                    p.vb = lm.vb;
                    p.ib = lm.ib;
                    p.baseVertex = 0;  // buffers of its own
                    p.poolMesh = 0;
                    p.uv1Vb = lm.uv;
                    p.color1Vb = lm.color1;
                    p.windVb = {};  // a lightmapped part is drawn still
                    p.uv1At = p.color1At = p.windAt = 0;
                    p.skinVb = {};
                    p.skinWide = false;
                    p.skin = -1;
                    p.morph =
                        nullptr;  // split vertices: the mesh's morph targets do not index them (never drawn morphed)
                    p.morphTex = {};
                    p.morphView = {};
                    p.morphTargets = 0;
                    p.ibOffset = int(b.geo.partFirstIndex[i] * sizeof(std::uint32_t));
                    p.indexCount = int(b.geo.partFirstIndex[i + 1] - b.geo.partFirstIndex[i]);
                    p.vertexCount = int(b.verts.size());
                }
            }
        }
        if (built) {
            lm.uvKind = built->geo.uvKind;
            lm.hashHex = lightmap_hash_hex(built->geo.hash);
            if (!lm.ok)
                note_failure(
                    "lightmap-stale", mesh.key,
                    "lightmap of '" + meshName +
                        "': the mesh has no usable lightmap UVs (its parts do not match the model file). Entities with "
                        "this mesh are drawn without a lightmap.",
                    "Re-import the model, or bake the lightmap again.");
        }
    }
    const MeshLightmap& lm = *mesh.lightmap;
    if (!lm.ok) return false;
    if ((!e->meshHash.empty() && e->meshHash != lm.hashHex) || e->uv != lm.uvKind) {
        note_failure(
            "lightmap-stale", mesh.key,
            std::format("the lightmap of '{}' was baked for a different version of the mesh (the manifest says {} UVs "
                        "and hash {}, the "
                        "mesh now has {} UVs and hash {}). Entities with this mesh are drawn without a lightmap.",
                        meshName, e->uv, e->meshHash, lm.uvKind, lm.hashHex),
            "Bake the lightmap again (lightmap.bake): the model, or the engine's unwrap, changed after the bake.");
        return false;
    }
    out.mesh = &lm;
    out.page = &page;
    for (int i = 0; i < 4; ++i) out.scaleOffset[i] = e->scaleOffset[i];
    return true;
}

gpu::Buffer Assets::zero_uv1(std::size_t vertices) {
    if (vertices <= zeroUv1Vertices_ && zeroUv1_.id) return zeroUv1_;
    std::size_t cap = std::max<std::size_t>(zeroUv1Vertices_ * 2, 4096);
    while (cap < vertices) cap *= 2;
    if (zeroUv1_.id) gpu_.device().destroy_buffer(zeroUv1_);
    std::vector<float> zeros(cap * 2, 0.0f);
    zeroUv1_ = make_data_buffer(gpu_.device(), zeros.data(), zeros.size() * sizeof(float), "zero-uv1");
    zeroUv1Vertices_ = cap;
    return zeroUv1_;
}

// ---------------------------------------------------------------------------
// Procedural meshes
// ---------------------------------------------------------------------------
void Assets::destroy_procedural(ProceduralMesh& pm) {
    if (pm.asset && meshRelease_) meshRelease_(pm.asset.get());
    if (pm.asset) drop_subsets(*pm.asset);
    for (gpu::Buffer* b : {&pm.vb, &pm.ib, &pm.vbStage, &pm.ibStage}) {
        if (b->id) gpu_.device().destroy_buffer(*b);
        *b = {};
    }
    pm.vbCap = pm.ibCap = 0;
    pm.stagedFrame = 0;
    if (pm.asset) pm.asset->parts.clear();
}

void Assets::set_mesh_store(const MeshStore* store) {
    if (!store || store->serial() != meshStoreSerial_) {
        for (auto& [id, pm] : procedural_) destroy_procedural(pm);
        procedural_.clear();
    }
    meshStore_ = store;
    meshStoreSerial_ = store ? store->serial() : 0;
    for (auto it = procedural_.begin(); it != procedural_.end();) {
        if (!store || !store->find(it->first)) {
            destroy_procedural(it->second);
            it = procedural_.erase(it);
        } else {
            ++it;
        }
    }
}

MeshAsset* Assets::procedural_mesh(const std::string& id) {
    const MeshStore::Entry* e = meshStore_ ? meshStore_->find(id) : nullptr;
    if (!e) {
        std::string message = std::format("MeshRenderer.mesh '{}' is not a mesh that exists", id), hint;
        if (meshStore_) {
            const Error err = meshStore_->get(id).error();
            message = "MeshRenderer.mesh: " + err.message;
            hint = err.hint;
        }
        note_failure("mesh", id, message,
                     hint.empty() ? "Make the mesh with mesh.create() in a script of the scene that shows it, and set "
                                    "MeshRenderer.mesh to its `id`."
                                  : hint);
        return placeholderMesh_.get();
    }
    ProceduralMesh& pm = procedural_[id];
    if (!pm.asset) {
        pm.asset = std::make_unique<MeshAsset>();
        pm.asset->key = id;
    }
    if (pm.version != e->version || pm.asset->parts.empty()) {
        upload_procedural(pm, e->data);
        pm.version = e->version;
    }
    // Textures are looked up on every use: a run-time texture can be destroyed and a file can be reloaded under the part.
    for (std::size_t i = 0; i < pm.asset->parts.size() && i < pm.partTextures.size(); ++i) {
        const auto look = [&](MeshMap map) {
            const std::string& path = pm.partTextures[i][std::size_t(map)];
            return path.empty() ? nullptr : streamed_texture(path);
        };
        SubMesh& part = pm.asset->parts[i];
        part.texture = look(MeshMap::BaseColor);
        part.mrTex = look(MeshMap::MetalRough);
        part.normalTex = look(MeshMap::Normal);
        part.occlusionTex = look(MeshMap::Occlusion);
        part.emissiveTex = look(MeshMap::Emissive);
    }
    return pm.asset.get();
}

const EmitterGeometry* Assets::emitter_of(MeshAsset& mesh, std::size_t part) {
    if (part >= mesh.parts.size()) return nullptr;
    SubMesh& sm = mesh.parts[part];
    if (sm.emitter) return sm.emitter.get();  // a file's are made when it is loaded (upload_submesh)
    if (mesh.origin && part < mesh.originParts.size())
        return emitter_of(*mesh.origin, std::size_t(mesh.originParts[part]));
    if (!accelInput_) return nullptr;
    // A mesh made at run time: from the data its parts were uploaded from.
    const MeshData* d = nullptr;
    if (const auto p = procedural_.find(mesh.key); p != procedural_.end() && p->second.asset.get() == &mesh) {
        const MeshStore::Entry* e = meshStore_ ? meshStore_->find(mesh.key) : nullptr;
        if (e && e->version == p->second.version) d = &e->data;
    }
    if (!d || part >= d->submeshes.size()) return nullptr;
    const auto& s = d->submeshes[part];
    if (s.start > d->indices.size() || s.count > d->indices.size() - s.start) return nullptr;
    sm.emitter = std::make_shared<const EmitterGeometry>(make_emitter_geometry(
        d->positions.data(), 3 * sizeof(float), d->vertex_count(), d->indices.data() + s.start, s.count));
    return sm.emitter.get();
}

void Assets::upload_procedural(ProceduralMesh& pm, const MeshData& d) {
    const std::size_t n = d.vertex_count();
    std::vector<MeshVertex> verts(n);
    for (std::size_t i = 0; i < n; ++i) {
        MeshVertex& v = verts[i];
        v.px = d.positions[i * 3];
        v.py = d.positions[i * 3 + 1];
        v.pz = d.positions[i * 3 + 2];
        v.nx = d.normals[i * 3];
        v.ny = d.normals[i * 3 + 1];
        v.nz = d.normals[i * 3 + 2];
        v.u = d.uvs[i * 2];
        v.v = d.uvs[i * 2 + 1];
        v.tx = d.tangents[i * 4];
        v.ty = d.tangents[i * 4 + 1];
        v.tz = d.tangents[i * 4 + 2];
        v.tw = d.tangents[i * 4 + 3];
        if (!d.colors.empty())
            v.color = pack_vertex_color(d.colors[i * 4], d.colors[i * 4 + 1], d.colors[i * 4 + 2], d.colors[i * 4 + 3]);
    }
    const std::size_t vbBytes = n * sizeof(MeshVertex), ibBytes = d.indices.size() * sizeof(std::uint32_t);

    // Outside a pass the buffers are written through staging buffers and kept while the data fits (a mesh deformed every frame
    // costs two copies, no allocation). Inside a pass (a copy cannot run there) or when the staging buffers were already written
    // this frame (a transient write after a copy is not allowed), new buffers are made.
    const bool canCopy = gpu_.commands().pass_state() == gpu::PassState::None;
    const std::uint64_t frameTag = gpu_.frame() + 1;
    if (canCopy) {
        gpu_.begin_transient_writes();  // before the first write of the frame (render_internal.h)
        const bool fits = pm.vbStage.id && vbBytes <= pm.vbCap && ibBytes <= pm.ibCap && pm.stagedFrame != frameTag;
        if (!fits) {
            const bool grow = pm.vb.id && (vbBytes > pm.vbCap || ibBytes > pm.ibCap);
            std::size_t vbCap = std::max(vbBytes, pm.vbCap), ibCap = std::max(ibBytes, pm.ibCap);
            if (grow) {  // headroom for a mesh that keeps growing
                vbCap = std::max(vbCap, vbBytes + vbBytes / 2);
                ibCap = std::max(ibCap, ibBytes + ibBytes / 2);
            }
            vbCap = (vbCap + 3) & ~std::size_t(3);
            ibCap = (ibCap + 3) & ~std::size_t(3);
            destroy_procedural(pm);
            pm.vbCap = vbCap;
            pm.ibCap = ibCap;
            gpu::BufferDesc bd;
            bd.size = vbCap;
            bd.usage.vertexBuffer = true;
            bd.usage.copyDst = true;
            bd.usage.accelBuildInput = accelInput_;
            bd.usage.copySrc = accelInput_;
            bd.label = "procedural-vb";
            pm.vb = gpu_.device().make_buffer(bd);
            bd = {};
            bd.size = ibCap;
            bd.usage.indexBuffer = true;
            bd.usage.copyDst = true;
            bd.usage.accelBuildInput = accelInput_;
            bd.usage.copySrc = accelInput_;
            bd.label = "procedural-ib";
            pm.ib = gpu_.device().make_buffer(bd);
            bd = {};
            bd.size = vbCap;
            bd.usage.stagingBuffer = true;
            bd.usage.writeTransient = true;
            bd.usage.copySrc = true;
            bd.label = "procedural-vb-staging";
            pm.vbStage = gpu_.device().make_buffer(bd);
            const bool separateBufferTypes = gpu_.device().features().separateBufferTypes;
            bd.size = ibCap;
            bd.usage.stagingBuffer = !separateBufferTypes;
            bd.usage.stagingIndexBuffer = separateBufferTypes;
            bd.label = "procedural-ib-staging";
            pm.ibStage = gpu_.device().make_buffer(bd);
        }
        gpu::CommandList& list = gpu_.commands();
        gpu::BufferWrite w;
        w.data = gpu::Range{verts.data(), vbBytes};
        w.buffer = pm.vbStage;
        list.write_buffer(w);
        gpu::BufferCopy c;
        c.src = pm.vbStage;
        c.dst = pm.vb;
        c.size = vbBytes;
        list.copy_buffer_to_buffer(c);
        w = {};
        w.data = gpu::Range{d.indices.data(), ibBytes};
        w.buffer = pm.ibStage;
        list.write_buffer(w);
        c = {};
        c.src = pm.ibStage;
        c.dst = pm.ib;
        c.size = ibBytes;
        list.copy_buffer_to_buffer(c);
        pm.stagedFrame = frameTag;
    } else {
        destroy_procedural(pm);
        pm.vb = make_data_buffer(gpu_.device(), verts.data(), vbBytes, "procedural-vb", false, accelInput_);
        pm.ib = make_data_buffer(gpu_.device(), d.indices.data(), ibBytes, "procedural-ib", true, accelInput_);
        pm.vbCap = vbBytes;
        pm.ibCap = ibBytes;
    }

    MeshAsset& a = *pm.asset;
    ++a.geometryVersion;  // the vertices (or the buffers) changed: the BLAS of the asset is built again (rt_scene.h)
    a.parts.clear();
    a.placeholder = false;
    a.bmin = d.bmin;
    a.bmax = d.bmax;
    pm.partTextures.clear();
    for (const MeshSubmesh& s : d.submeshes) {
        SubMesh sm;
        sm.vb = pm.vb;
        sm.ib = pm.ib;
        sm.ibOffset = int(s.start * sizeof(std::uint32_t));
        sm.vertexCount = int(n);
        sm.indexCount = int(s.count);
        sm.bmin = d.bmin;
        sm.bmax = d.bmax;
        const MeshMaterial& m = s.material;
        sm.materialName = m.name;
        sm.baseColor = m.color;
        const bool hasMetalRough = !m.metalRoughTexture.empty();  // then a factor that is not set is 1, as in the .glb
        sm.hasPbr = m.metallic.has_value() || m.roughness.has_value() || hasMetalRough;
        sm.layers = m.layers;
        sm.metallic = m.metallic.value_or(hasMetalRough ? 1.0f : 0.0f);
        sm.roughness = m.roughness.value_or(hasMetalRough ? 1.0f : 0.6f);
        sm.normalScale = m.normalScale;
        sm.occlusionStrength = m.occlusionStrength;
        sm.emissiveFactor = Color{m.emissive.r, m.emissive.g, m.emissive.b, 1.0f};
        sm.doubleSided = m.doubleSided;
        sm.blended = m.blend;
        sm.alphaClip = m.clip;
        sm.alphaCutoff = m.alphaCutoff;
        if (sm.alphaClip && clipPartHook_) clipPartHook_(false);
        a.parts.push_back(sm);
        auto& maps = pm.partTextures.emplace_back();
        for (MeshMap map : kMeshMaps) maps[std::size_t(map)] = mesh_map_path(m, map);
    }
}

bool Assets::reloaded_any_of(std::uint64_t since, const std::set<std::string>& paths) const {
    if (since >= reloadGeneration_) return false;
    if (since < reloadLogBase_) return true;
    for (std::size_t i = std::size_t(since - reloadLogBase_); i < reloadLog_.size(); ++i)
        for (const std::string& p : reloadLog_[i])
            if (!p.empty() && paths.count(p)) return true;
    return false;
}

void Assets::reload(const std::string& pathIn) {
    ++reloadGeneration_;
    std::string path = fs::normalize(pathIn);
    if (path.empty()) path = pathIn;
    if (geo_ && fs::extension(path) == ".fageo") geo_->reload(path);
    {
        constexpr std::size_t kReloadLogMax = 1024;
        if (reloadLog_.size() >=
            kReloadLogMax) {  // the oldest half goes: a query that reaches back past it answers "yes"
            reloadLog_.erase(reloadLog_.begin(), reloadLog_.begin() + std::ptrdiff_t(kReloadLogMax / 2));
            reloadLogBase_ += kReloadLogMax / 2;
        }
        std::array<std::string, 2> entry{path, {}};
        if (fs::extension(path) == kTextureTwinExtension)
            entry[1] = path.substr(0, path.size() - std::strlen(kTextureTwinExtension));
        reloadLog_.push_back(std::move(entry));
    }
    virtual_->forget_plans();
    stale_displacements(path);
    for (const std::string& set : virtual_->sets_with(path)) reload(set);  // a tile of a set
    auto t = textures_.find(path);
    if (t == textures_.end() && fs::extension(path) == kTextureTwinExtension)  // the twin of a texture changed
        t = textures_.find(path.substr(0, path.size() - std::strlen(kTextureTwinExtension)));
    if (t != textures_.end()) {
        // Placeholder-shared handles must not be destroyed: load_texture() handles that via destroy_texture,
        // so detach them first.
        if (t->second->placeholder) {
            t->second->image = {};
            t->second->view = {};
        }
        TextureAsset& asset = *t->second;
        const bool stream = streaming_ && (asset.stream ? !asset.stream->pinned : streaming_->deriving(asset));
        load_texture(t->first, false, stream);
        if (stream) streaming_->derive(asset, t->first);  // of the new file
    }
    // The data twin after the colour one: it borrows its image again, or reads the new file into its own.
    auto d = dataTextures_.find(path);
    if (d == dataTextures_.end() && fs::extension(path) == kTextureTwinExtension)
        d = dataTextures_.find(path.substr(0, path.size() - std::strlen(kTextureTwinExtension)));
    if (d != dataTextures_.end()) {
        if (d->second->placeholder) {
            d->second->image = {};
            d->second->view = {};
        }
        load_texture(d->first, true);
    }
    // M74: the normal maps generated from this picture are made again from the new one (in place: items hold their pointers); one
    // whose picture could not be read before is forgotten, so the next frame that names it tries again.
    for (auto g = generatedNormals_.begin(); g != generatedNormals_.end();) {
        if (g->second.source != path) {
            ++g;
            continue;
        }
        failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                       [&](const Failure& f) { return f.kind == "normal-from" && f.path == g->first; }),
                        failures_.end());
        if (!g->second.tex) {
            generatedNormalMemo_.clear();
            g = generatedNormals_.erase(g);
            continue;
        }
        make_generated_normal(g->first, g->second);
        ++g;
    }
    // M111.4c: the sprite polygons cut from this picture are cut again from the new one (the next frame that draws the sprite does it).
    spriteCutMemo_.clear();  // its pointers may be the ones erased below
    for (auto c = spriteCuts_.begin(); c != spriteCuts_.end();) {
        if (c->second.source == path || c->second.source + kTextureTwinExtension == path)
            c = spriteCuts_.erase(c);
        else
            ++c;
    }
    if (auto pl = palettes_.find(path); pl != palettes_.end()) {  // a palette file: forgotten like a LUT
        destroy_palette(*pl->second);
        palettes_.erase(pl);
        failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                       [&](const Failure& f) { return f.kind == "palette" && f.path == path; }),
                        failures_.end());
    }
    if (auto l = luts_.find(path); l != luts_.end()) {  // forgotten: the next frame that names it loads the new file
        destroy_lut(*l->second);
        luts_.erase(l);
        failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                       [&](const Failure& f) { return f.kind == "lut" && f.path == path; }),
                        failures_.end());
    }
    if (auto hd = hdris_.find(path);
        hd != hdris_.end()) {  // forgotten like a LUT: the next frame that names it loads the new file
        destroy_hdri(*hd->second);
        hdris_.erase(hd);
        failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                       [&](const Failure& f) { return f.kind == "hdri" && f.path == path; }),
                        failures_.end());
    }
    // A baked probe: the manifest or its page changed (or is being rewritten by probe.bake): forgotten, the next frame reads the pair again.
    for (auto pb = probeBakes_.begin(); pb != probeBakes_.end();) {
        if (path == pb->first || (!pb->second->pagePath.empty() && path == pb->second->pagePath)) {
            failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                           [&](const Failure& f) { return f.kind == "probe" && f.path == pb->first; }),
                            failures_.end());
            pb = probeBakes_.erase(pb);
        } else {
            ++pb;
        }
    }
    if (lightmapSet_ || !lightmapSetPath_.empty()) {
        // The manifest or one of its pages changed (or is rewritten by a bake right now): forget the set, the next
        // frame reads it again.
        bool mine = path == fs::normalize(lightmapSetPath_);
        if (lightmapSet_) {
            for (const LightmapPageGpu& pg : lightmapSet_->pages) mine = mine || path == fs::normalize(pg.file);
            if (!lightmapSet_->manifest.probes.file.empty())
                mine = mine || path == fs::normalize(lightmapSet_->manifest.probes.file);
        }
        if (mine) {
            destroy_lightmap_set();
            lightmapSetPath_.clear();
            failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                           [&](const Failure& f) {
                                               return f.kind == "lightmap" || f.kind == "lightmap-page" ||
                                                      f.kind == "lightmap-probes" || f.kind == "lightmap-stale";
                                           }),
                            failures_.end());
        }
    }
    auto m = meshes_.find(path);
    if (m != meshes_.end()) {
        if (m->second->placeholder) m->second->parts.clear();  // shared handles
        failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                       [&](const Failure& f) { return f.kind == "mesh" && f.path == path; }),
                        failures_.end());
        // A material that lacked a channel of this mesh is told again after the reload (a glTF that now has it draws
        // normally and its "material-mesh" report goes; one that still lacks it is reported again, once).
        const std::string onMesh = " on " + path;
        failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                       [&](const Failure& f) {
                                           return f.kind == "material-mesh" && f.path.size() >= onMesh.size() &&
                                                  f.path.compare(f.path.size() - onMesh.size(), onMesh.size(),
                                                                 onMesh) == 0;
                                       }),
                        failures_.end());
        for (auto& [key, mat] : materials_) mat->missingNoted.clear();
        failures_.erase(std::remove_if(failures_.begin(), failures_.end(),
                                       [&](const Failure& f) { return f.kind == "lightmap-stale" && f.path == path; }),
                        failures_.end());
        load_mesh(path);
    }
    // Meshes referencing a reloaded texture keep pointing at the same TextureAsset (updated in place).
    // A material rebuilds in place when its file, its snippet or its compiled twin changed.
    const std::string dialect = backend_dialect(gpu_.device().info());
    drop_material_cache();
    variantsChangedNoted_ = false;  // a hot reload starts the "params changed during the frame" warning again
    for (auto& [key, mat] : materials_)
        if (path == key || path == mat->snippet || path == key + "." + dialect + ".shader") build_material(*mat);
}

std::size_t Assets::texture_bytes() const {
    std::size_t total = 0;
    for (const auto& [k, t] : textures_)
        if (!t->placeholder && !t->atlas) total += t->bytes;
    for (const auto& [k, t] : dataTextures_)
        if (!t->placeholder && !t->atlas) total += t->bytes;
    for (const auto& [k, v] : videoTextures_) total += v.tex->bytes;
    for (const auto& [k, g] : generatedNormals_)
        if (g.tex) total += g.tex->bytes;
    for (const auto& [k, t] : runtime_) total += t->bytes;
    for (const auto& [k, img] : runtimeImages_) total += img.rgba.size();  // the CPU copies (keepCpuCopy)
    for (const auto& [k, l] : luts_) total += l->bytes;
    for (const auto& [k, p] : palettes_) total += p->bytes;
    for (const auto& [k, d] : dithers_) total += d->bytes;
    for (const auto& [k, h] : hdris_) total += h->bytes;
    total += std::size_t(virtual_->atlas_bytes());  // the pages of virtual textures
    return total;
}

Json Assets::report() const {
    Json j = Json::object();
    Json tex = Json::array();
    for (const auto& [k, t] : textures_) {
        if (t->placeholder) continue;
        Json entry = {{"path", k},
                      {"width", t->width},
                      {"height", t->height},
                      {"format", texture_format_name(t->format)},
                      {"bytes", t->bytes}};
        if (t->atlas) entry["atlas"] = t->atlas->path;          // packed: the bytes are the atlas's
        if (virtual_->is_virtual(*t)) entry["virtual"] = true;  // the bytes are its small whole copy
        tex.push_back(std::move(entry));
    }
    for (const auto& [k, t] : dataTextures_) {
        if (t->placeholder || t->atlas) continue;  // a borrower holds no memory
        tex.push_back(Json::object({{"path", k},
                                    {"width", t->width},
                                    {"height", t->height},
                                    {"format", texture_format_name(t->format)},
                                    {"bytes", t->bytes},
                                    {"data", true}}));
    }
    for (const auto& [k, t] : runtime_) {
        Json entry = {{"path", k},           {"width", t->width},
                      {"height", t->height}, {"format", texture_format_name(t->format)},
                      {"bytes", t->bytes},   {"runtime", true}};
        if (const auto cpu = runtimeImages_.find(k); cpu != runtimeImages_.end())
            entry["cpuCopyBytes"] = cpu->second.rgba.size();  // kept for the decal atlas, counted in texture_bytes
        tex.push_back(std::move(entry));
    }
    Json meshes = Json::array();
    for (const auto& [k, m] : meshes_) {
        if (m->placeholder) continue;
        int tris = 0;
        for (const auto& p : m->parts) tris += p.indexCount / 3;
        meshes.push_back({{"mesh", k}, {"triangles", tris}, {"parts", m->parts.size()}});
    }
    for (const auto& [k, pm] : procedural_) {
        int tris = 0;
        for (const auto& p : pm.asset->parts) tris += p.indexCount / 3;
        meshes.push_back({{"mesh", k},
                          {"triangles", tris},
                          {"parts", pm.asset->parts.size()},
                          {"procedural", true},
                          {"version", pm.version},
                          {"bytes", pm.vbCap + pm.ibCap}});
    }
    Json fails = Json::array();
    for (const auto& f : failures_)
        fails.push_back({{"kind", f.kind}, {"path", f.path}, {"message", f.message}, {"hint", f.hint}});
    Json mats = Json::array();
    for (const auto& [k, m] : materials_) {
        Json entry = {{"material", k}, {"ok", m->ok}, {"generation", m->generation}};
        if (!m->error.empty()) entry["error"] = m->error;
        mats.push_back(std::move(entry));
    }
    j["textures"] = tex;
    if (const std::uint64_t atlases = virtual_->atlas_bytes()) j["virtualAtlasBytes"] = atlases;
    j["materials"] = mats;
    j["meshes"] = meshes;
    j["failures"] = fails;
    if (geo_) {
        const GeoCacheStats g = geo_->stats();
        j["geometryCaches"] = Json::object({{"instances", g.instances},
                                            {"vertices", g.vertices},
                                            {"triangles", g.triangles},
                                            {"gpuBytes", g.gpuBytes},
                                            {"frameBytes", g.frameBytes},
                                            {"peakFrameBytes", g.peakFrameBytes},
                                            {"vertexAnimations", g.vertexAnimations},
                                            {"vertexAnimationBytes", g.vertexAnimationBytes}});
    }
    return j;
}

}  // namespace fa::render
