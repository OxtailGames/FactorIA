#include "fa/scene/mesh_geometry.h"

#include <cgltf.h>

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <format>
#include <map>
#include <mutex>

#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "fa/scene/gltf_file.h"

namespace fa {

namespace {

const char* const kPrimitiveNames[] = {"cube", "sphere", "plane", "cylinder", "capsule", "cone", "quad"};
constexpr const char* kPrimitiveHint = "cube, sphere, plane, cylinder, capsule, cone, quad";

// Surface of revolution about Y through the profile (radius, y) points, `seg` segments around.
void revolve(MeshGeometry& g, int seg, const std::vector<Vec2>& profile) {
    const auto base = std::uint32_t(g.positions.size());
    const auto rows = std::uint32_t(profile.size());
    for (const Vec2& p : profile)
        for (int s = 0; s < seg; ++s) {
            const float a = float(s) / float(seg) * 2.0f * kPi;
            g.positions.push_back({p.x * det::cos(a), p.y, p.x * det::sin(a)});
        }
    for (std::uint32_t r = 0; r + 1 < rows; ++r)
        for (std::uint32_t s = 0; s < std::uint32_t(seg); ++s) {
            const std::uint32_t s1 = (s + 1) % std::uint32_t(seg);
            const std::uint32_t a = base + r * seg + s, b = base + r * seg + s1, c = base + (r + 1) * seg + s,
                                d = base + (r + 1) * seg + s1;
            g.indices.insert(g.indices.end(), {a, c, b, b, c, d});
        }
}

// A flat disc at height y (fan around a centre vertex).
void disc(MeshGeometry& g, int seg, float radius, float y) {
    const auto centre = std::uint32_t(g.positions.size());
    g.positions.push_back({0, y, 0});
    for (int s = 0; s < seg; ++s) {
        const float a = float(s) / float(seg) * 2.0f * kPi;
        g.positions.push_back({radius * det::cos(a), y, radius * det::sin(a)});
    }
    for (int s = 0; s < seg; ++s)
        g.indices.insert(g.indices.end(),
                         {centre, centre + 1 + std::uint32_t(s), centre + 1 + std::uint32_t((s + 1) % seg)});
}

bool build_primitive_geometry(const std::string& name, MeshGeometry& g) {
    const float h = 0.5f;
    if (name == "cube") {
        for (int i = 0; i < 8; ++i) g.positions.push_back({(i & 1) ? h : -h, (i & 2) ? h : -h, (i & 4) ? h : -h});
        const std::uint32_t quads[6][4] = {{0, 1, 3, 2}, {4, 6, 7, 5}, {0, 2, 6, 4},
                                           {1, 5, 7, 3}, {0, 4, 5, 1}, {2, 3, 7, 6}};
        for (auto& q : quads) g.indices.insert(g.indices.end(), {q[0], q[1], q[2], q[0], q[2], q[3]});
    } else if (name == "plane") {
        g.positions = {{-h, 0, -h}, {h, 0, -h}, {h, 0, h}, {-h, 0, h}};
        g.indices = {0, 2, 1, 0, 3, 2};
    } else if (name == "quad") {
        g.positions = {{-h, -h, 0}, {h, -h, 0}, {h, h, 0}, {-h, h, 0}};
        g.indices = {0, 1, 2, 0, 2, 3};
    } else if (name == "sphere") {
        std::vector<Vec2> profile;
        for (int i = 0; i <= 16; ++i) {
            const float t = float(i) / 16.0f * kPi;
            profile.push_back({det::sin(t) * h, det::cos(t) * h});
        }
        revolve(g, 32, profile);
    } else if (name == "cylinder") {
        revolve(g, 32, {{h, h}, {h, -h}});
        disc(g, 32, h, h);
        disc(g, 32, h, -h);
    } else if (name == "capsule") {
        std::vector<Vec2> profile;
        for (int i = 0; i <= 8; ++i) {
            const float t = float(i) / 8.0f * (kPi * 0.5f);
            profile.push_back({det::sin(t) * h, det::cos(t) * h + 0.5f});
        }
        for (int i = 0; i <= 8; ++i) {
            const float t = kPi * 0.5f + float(i) / 8.0f * (kPi * 0.5f);
            profile.push_back({det::sin(t) * h, det::cos(t) * h - 0.5f});
        }
        revolve(g, 32, profile);
    } else if (name == "cone") {
        revolve(g, 32, {{0.0f, h}, {h, -h}});
        disc(g, 32, h, -h);
    } else {
        return false;
    }
    return true;
}

void finish_bounds(MeshGeometry& g) {
    if (g.positions.empty()) return;
    g.bmin = g.bmax = g.positions[0];
    for (const Vec3& p : g.positions) {
        g.bmin = min(g.bmin, p);
        g.bmax = max(g.bmax, p);
    }
}

Result<std::shared_ptr<const MeshGeometry>> load_gltf_geometry(const std::string& path, const ImportLimits& limits) {
    auto bytes = fs::read_bytes(path);
    if (!bytes)
        return make_error(std::format("mesh '{}' is not a built-in primitive and cannot be read as a model: {}", path,
                                      bytes.error().message),
                          std::string("Use a primitive name (") + kPrimitiveHint +
                              ") or a "
                              "project-relative path to a .gltf/.glb file, e.g. \"assets/models/ramp.glb\".");
    if (auto fit = gltf_check_limits(bytes->data(), bytes->size(), path, limits); !fit) return fit.error();
    cgltf_options opts{};
    gltf_use_fs(opts);
    cgltf_data* data = nullptr;
    cgltf_result r = cgltf_parse(&opts, bytes->data(), bytes->size(), &data);
    if (r != cgltf_result_success)
        return make_error(std::format("cgltf could not parse '{}' (error code {})", path, int(r)),
                          "The file must be a valid glTF 2.0 (.gltf or .glb) file.");
    struct Guard {
        cgltf_data* d;
        ~Guard() { cgltf_free(d); }
    } guard{data};
    if (auto sizes = gltf_check_buffer_sizes(data, path); !sizes) return sizes.error();
    r = cgltf_load_buffers(&opts, data, path.c_str());
    if (r != cgltf_result_success)
        return make_error(std::format("cannot load the buffers referenced by '{}' (cgltf error {})", path, int(r)),
                          "External .bin files must sit next to the .gltf and be inside the project.");
    if (auto packed = gltf_decode_compressed(data, path, limits); !packed) return packed.error();
    if (auto sound = gltf_check(data, path); !sound) return sound.error();
    auto g = std::make_shared<MeshGeometry>();
    for (cgltf_size ni = 0; ni < data->nodes_count; ++ni) {
        const cgltf_node& node = data->nodes[ni];
        if (!node.mesh) continue;
        Mat4 world;
        cgltf_node_transform_world(&node, world.m);
        const auto firstIndex = std::uint32_t(g->indices.size());
        for (cgltf_size pi = 0; pi < node.mesh->primitives_count; ++pi) {
            const cgltf_primitive& prim = node.mesh->primitives[pi];
            if (prim.type != cgltf_primitive_type_triangles) continue;
            const cgltf_accessor* pos = nullptr;
            for (cgltf_size a = 0; a < prim.attributes_count; ++a)
                if (prim.attributes[a].type == cgltf_attribute_type_position && prim.attributes[a].index == 0)
                    pos = prim.attributes[a].data;
            if (!pos) continue;
            const auto base = std::uint32_t(g->positions.size());
            for (cgltf_size i = 0; i < pos->count; ++i) {
                float p[3] = {0, 0, 0};
                cgltf_accessor_read_float(pos, i, p, 3);
                g->positions.push_back(world.transform_point({p[0], p[1], p[2]}));
            }
            if (prim.indices) {
                for (cgltf_size i = 0; i + 2 < prim.indices->count; i += 3)
                    for (int k = 0; k < 3; ++k)
                        g->indices.push_back(base + std::uint32_t(cgltf_accessor_read_index(prim.indices, i + k)));
            } else {
                for (cgltf_size i = 0; i + 2 < pos->count; i += 3)
                    for (int k = 0; k < 3; ++k) g->indices.push_back(base + std::uint32_t(i + k));
            }
        }
        if (mirrors_winding(world) && g->indices.size() > firstIndex)
            g->mirrored.emplace_back(firstIndex, std::uint32_t(g->indices.size()));
    }
    if (g->indices.empty())
        return make_error(std::format("'{}' contains no triangle meshes, so it has no collision geometry", path),
                          "Export the model with at least one mesh made of triangles.");
    finish_bounds(*g);
    return std::shared_ptr<const MeshGeometry>(std::move(g));
}

}  // namespace

namespace {
bool is_primitive_mesh(const std::string& name) {
    const std::string lower = to_lower(name);
    for (const char* p : kPrimitiveNames)
        if (lower == p) return true;
    return false;
}
}  // namespace

std::string mesh_key(const std::string& mesh) { return is_primitive_mesh(mesh) ? to_lower(mesh) : mesh; }

std::string gltf_name(const char* raw) {
    if (!raw) return {};
    std::string name = raw;
    if (name.find('\\') == std::string::npos) return name;
    // nlohmann joins surrogate pairs, which cgltf_decode_string does not.
    const Json decoded = Json::parse("\"" + name + "\"", nullptr, false);
    return decoded.is_string() ? decoded.get<std::string>() : name;
}

Result<std::vector<std::string>> gltf_material_names(const std::string& path, const ImportLimits& limits) {
    auto bytes = fs::read_bytes(path);
    if (!bytes)
        return make_error(std::format("cannot read model '{}': {}", path, bytes.error().message),
                          "Use a project-relative .gltf/.glb path.");
    if (auto fit = gltf_check_limits(bytes->data(), bytes->size(), path, limits); !fit) return fit.error();
    cgltf_options opts{};
    gltf_use_fs(opts);
    cgltf_data* data = nullptr;
    if (cgltf_parse(&opts, bytes->data(), bytes->size(), &data) != cgltf_result_success)
        return make_error(std::format("cgltf could not parse '{}'", path),
                          "The file must be a valid glTF 2.0 (.gltf or .glb) file.");
    struct Guard {
        cgltf_data* d;
        ~Guard() { cgltf_free(d); }
    } guard{data};
    std::vector<std::string> names;
    for (cgltf_size ni = 0; ni < data->nodes_count; ++ni) {
        if (!data->nodes[ni].mesh) continue;
        const cgltf_mesh& mesh = *data->nodes[ni].mesh;
        for (cgltf_size pi = 0; pi < mesh.primitives_count; ++pi) {
            const cgltf_material* m = mesh.primitives[pi].material;
            std::string name = m ? gltf_name(m->name) : std::string();
            if (!name.empty() && std::find(names.begin(), names.end(), name) == names.end())
                names.push_back(std::move(name));
        }
    }
    return names;
}

Result<std::shared_ptr<const MeshGeometry>> load_mesh_geometry(const std::string& mesh, const ImportLimits& limits) {
    // The limits a model was read under are kept with it: under other limits the entry is not served (the model is read again, and is refused
    // when it is over the new ones). A primitive does not depend on them.
    struct Entry {
        std::shared_ptr<const MeshGeometry> geometry;
        ImportLimits limits;
        bool primitive = false;
        // A glTF is served from the cache only while the file keeps its size and modification time: a model imported or
        // saved again in a long-lived process (the editor, the MCP server) is read again. A file cached while its time was
        // still within a file system's coarse step of the clock (a rewrite in the same step would keep it) is never served
        // from the cache.
        std::int64_t mtime = -1;
        std::int64_t size = -1;
        bool racy = false;
    };
    // Shared by every thread (a bake, the editor's workers, a script's physics setup): the cache is only touched under the lock; the
    // file is read outside it, so two threads that miss together both read it and the last one stays.
    static std::mutex cacheMutex;
    static std::map<std::string, Entry> cache;
    if (mesh.empty())
        return make_error("a convex or mesh collider has no `mesh`",
                          std::string("Set Collider3D.mesh to a primitive name (") + kPrimitiveHint +
                              ") or a .gltf/.glb path, usually the same value as the entity's MeshRenderer.mesh.");
    const std::string key = mesh_key(mesh);
    {
        const std::lock_guard<std::mutex> lock(cacheMutex);
        if (auto it = cache.find(key); it != cache.end()) {
            if (it->second.primitive) return it->second.geometry;
            if (it->second.limits == limits && !it->second.racy && it->second.mtime == fs::modified_time(mesh) &&
                it->second.size == fs::file_size(mesh))
                return it->second.geometry;
            cache.erase(it);  // read under other limits or changed on disk: never served, also when the new read fails
        }
    }
    Result<std::shared_ptr<const MeshGeometry>> out = std::shared_ptr<const MeshGeometry>();
    const bool primitive = is_primitive_mesh(mesh);
    if (primitive) {
        auto g = std::make_shared<MeshGeometry>();
        build_primitive_geometry(key, *g);
        finish_bounds(*g);
        out = std::shared_ptr<const MeshGeometry>(std::move(g));
    } else {
        const std::string lower = to_lower(mesh);
        if (!lower.ends_with(".gltf") && !lower.ends_with(".glb")) {
            std::vector<std::string> names(std::begin(kPrimitiveNames), std::end(kPrimitiveNames));
            return make_error(std::format("unknown mesh '{}' (collider or occluder geometry)", mesh),
                              std::string("Use a primitive name (") + kPrimitiveHint +
                                  ") or a "
                                  "project-relative .gltf/.glb path. " +
                                  did_you_mean(mesh, names));
        }
        out = load_gltf_geometry(mesh, limits);
    }
    if (out) {
        Entry entry{out.value(), limits, primitive};
        if (!primitive) {
            entry.mtime = fs::modified_time(mesh);
            entry.size = fs::file_size(mesh);
            constexpr std::int64_t kRacyWindowNs = 2'000'000'000;  // as in load_skeleton (skeleton.cpp)
            entry.racy = entry.mtime < 0 ||
                         fs::file_time_ns(std::filesystem::file_time_type::clock::now()) - entry.mtime < kRacyWindowNs;
        }
        const std::lock_guard<std::mutex> lock(cacheMutex);
        cache[key] = std::move(entry);
    }
    return out;
}

}  // namespace fa
