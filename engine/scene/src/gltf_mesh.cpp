// Reading a glTF file into one MeshData (fa/scene/gltf_mesh.h).
#include "fa/scene/gltf_mesh.h"

#include <cgltf.h>

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <format>
#include <limits>
#include <map>
#include <set>

#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "fa/scene/gltf_file.h"
#include "fa/scene/mesh_geometry.h"

namespace fa {

namespace {

constexpr std::size_t kNoMaterial = std::numeric_limits<std::size_t>::max();

std::string directory_of(const std::string& path) {
    const auto slash = path.find_last_of('/');
    return slash == std::string::npos ? std::string() : path.substr(0, slash + 1);
}

// What a primitive says in its extras: the part it is ({"part": "wheel"}) and whether it is quads ({"quads": true}).
struct PrimitiveExtras {
    std::string part;
    bool quads = false;
};

PrimitiveExtras primitive_extras(const cgltf_data* data, const cgltf_primitive& prim) {
    if (prim.extras.start_offset == prim.extras.end_offset) return {};
    cgltf_size size = 0;
    if (cgltf_copy_extras_json(data, &prim.extras, nullptr, &size) != cgltf_result_success || size == 0) return {};
    std::string text(size, '\0');
    if (cgltf_copy_extras_json(data, &prim.extras, text.data(), &size) != cgltf_result_success) return {};
    auto json = parse_json(text.c_str(), "extras");
    if (!json.ok() || !json->is_object()) return {};
    PrimitiveExtras out;
    if (auto it = json->find("part"); it != json->end() && it->is_string()) out.part = it->get<std::string>();
    if (auto it = json->find("quads"); it != json->end() && it->is_boolean()) out.quads = it->get<bool>();
    return out;
}

struct Group {
    std::size_t material = kNoMaterial;
    std::string part;
    std::vector<std::uint32_t> indices;  // into the merged vertex arrays
    bool quads = true;                   // every primitive merged into it said so
};

}  // namespace

namespace {

// The bytes of `path` as a checked glTF with its buffers loaded and decompressed; the caller frees it (cgltf_free).
Result<cgltf_data*> load_checked(const std::vector<std::uint8_t>& bytes, const std::string& path,
                                 const ImportLimits& limits) {
    if (auto fit = gltf_check_limits(bytes.data(), bytes.size(), path, limits); !fit) return fit.error();
    cgltf_options opts{};
    gltf_use_fs(opts);
    cgltf_data* data = nullptr;
    if (cgltf_parse(&opts, bytes.data(), bytes.size(), &data) != cgltf_result_success)
        return make_error(
            std::format("cgltf could not parse '{}'", path),
            "The file must be a valid glTF 2.0 (.gltf or .glb) file; export it again from the tool that made it.");
    struct Guard {
        cgltf_data* d;
        ~Guard() {
            if (d) cgltf_free(d);
        }
    } guard{data};
    if (auto sizes = gltf_check_buffer_sizes(data, path); !sizes) return sizes.error();
    if (cgltf_load_buffers(&opts, data, path.c_str()) != cgltf_result_success)
        return make_error(std::format("cannot load the buffers of '{}'", path),
                          "External .bin files must sit next to the .gltf and inside the project.");
    if (auto packed = gltf_decode_compressed(data, path, limits); !packed) return packed.error();
    if (auto sound = gltf_check(data, path); !sound) return sound.error();
    guard.d = nullptr;
    return data;
}

}  // namespace

Result<std::vector<GltfNode>> read_gltf_nodes(const std::string& path, const ImportLimits& limits) {
    const std::string lower = to_lower(path);
    if (!ends_with(lower, ".glb") && !ends_with(lower, ".gltf"))
        return make_error(std::format("'{}' is not a .glb or .gltf file", path),
                          "Give a glTF 2.0 file, e.g. \"assets/models/car.glb\".");
    auto bytes = fs::read_bytes(path);
    if (!bytes)
        return make_error(std::format("cannot read '{}': {}", path, bytes.error().message),
                          "Give a project-relative path to a file that exists, e.g. \"assets/models/car.glb\".");
    auto loaded = load_checked(*bytes, path, limits);
    if (!loaded) return loaded.error();
    cgltf_data* data = *loaded;
    struct Guard {
        cgltf_data* d;
        ~Guard() { cgltf_free(d); }
    } guard{data};
    std::vector<GltfNode> out(data->nodes_count);
    std::size_t total = 0;
    for (cgltf_size ni = 0; ni < data->nodes_count; ++ni) {
        const cgltf_node& node = data->nodes[ni];
        out[ni].name = gltf_name(node.name);
        out[ni].parent = node.parent ? static_cast<int>(node.parent - data->nodes) : -1;
        if (!node.mesh) continue;
        float w[16];
        cgltf_node_transform_world(&node, w);
        for (cgltf_size pi = 0; pi < node.mesh->primitives_count; ++pi) {
            const cgltf_primitive& prim = node.mesh->primitives[pi];
            if (prim.type != cgltf_primitive_type_triangles) continue;
            const cgltf_accessor* pos = nullptr;
            for (cgltf_size a = 0; a < prim.attributes_count; ++a)
                if (prim.attributes[a].type == cgltf_attribute_type_position && prim.attributes[a].index == 0)
                    pos = prim.attributes[a].data;
            if (!pos || pos->count == 0) continue;
            if (pos->count > kMaxProceduralVertices - total)
                return make_error(
                    std::format("'{}' has more than the {} vertices a mesh can hold once every node is placed", path,
                                kMaxProceduralVertices),
                    "Decimate it in the tool that made it, or split it into several files.");
            total += pos->count;
            out[ni].points.reserve(out[ni].points.size() + pos->count);
            for (cgltf_size i = 0; i < pos->count; ++i) {
                float p[3] = {0, 0, 0};
                cgltf_accessor_read_float(pos, i, p, 3);
                const Vec3 q{w[0] * p[0] + w[4] * p[1] + w[8] * p[2] + w[12],
                             w[1] * p[0] + w[5] * p[1] + w[9] * p[2] + w[13],
                             w[2] * p[0] + w[6] * p[1] + w[10] * p[2] + w[14]};
                if (!std::isfinite(q.x) || !std::isfinite(q.y) || !std::isfinite(q.z))
                    return make_error(std::format("'{}' places a vertex at a position that is not finite", path),
                                      "Export it again from the tool that made it.");
                out[ni].points.push_back(q);
            }
        }
    }
    return out;
}

Result<GltfMesh> read_gltf_mesh(const std::string& path, const ImportLimits& limits,
                                const std::vector<std::uint8_t>* keep) {
    const std::string lower = to_lower(path);
    if (!ends_with(lower, ".glb") && !ends_with(lower, ".gltf"))
        return make_error(
            std::format("'{}' is not a .glb or .gltf file", path),
            "Give a glTF 2.0 file, e.g. \"assets/models/robot.glb\". An OBJ or FBX goes through assets.import first.");
    auto bytes = fs::read_bytes(path);
    if (!bytes)
        return make_error(std::format("cannot read '{}': {}", path, bytes.error().message),
                          "Give a project-relative path to a file that exists, e.g. \"assets/models/robot.glb\".");
    return read_gltf_mesh_bytes(*bytes, path, limits, keep);
}

Result<GltfBounds> read_gltf_bounds(const std::string& path, const ImportLimits& limits) {
    const std::string lower = to_lower(path);
    if (!ends_with(lower, ".glb") && !ends_with(lower, ".gltf"))
        return make_error(std::format("'{}' is not a .glb or .gltf file", path),
                          "Give a glTF 2.0 file, e.g. \"assets/models/robot.glb\".");
    auto bytes = fs::read_bytes(path);
    if (!bytes)
        return make_error(std::format("cannot read '{}': {}", path, bytes.error().message),
                          "Give a project-relative path to a file that exists, e.g. \"assets/models/robot.glb\".");
    if (auto fit = gltf_check_limits(bytes->data(), bytes->size(), path, limits); !fit) return fit.error();
    cgltf_options opts{};
    gltf_use_fs(opts);
    cgltf_data* data = nullptr;
    if (cgltf_parse(&opts, bytes->data(), bytes->size(), &data) != cgltf_result_success)
        return make_error(
            std::format("cgltf could not parse '{}'", path),
            "The file must be a valid glTF 2.0 (.gltf or .glb) file; export it again from the tool that made it.");
    struct Guard {
        cgltf_data* d;
        ~Guard() { cgltf_free(d); }
    } guard{data};
    Vec3 lo{std::numeric_limits<float>::max(), std::numeric_limits<float>::max(), std::numeric_limits<float>::max()};
    Vec3 hi{-lo.x, -lo.y, -lo.z};
    bool any = false;
    for (cgltf_size ni = 0; ni < data->nodes_count; ++ni) {
        const cgltf_node& node = data->nodes[ni];
        if (!node.mesh) continue;
        float w[16];
        cgltf_node_transform_world(&node, w);
        for (cgltf_size pi = 0; pi < node.mesh->primitives_count; ++pi) {
            const cgltf_primitive& prim = node.mesh->primitives[pi];
            if (prim.type != cgltf_primitive_type_triangles) continue;
            const cgltf_accessor* pos = nullptr;
            for (cgltf_size ai = 0; ai < prim.attributes_count; ++ai)
                if (prim.attributes[ai].type == cgltf_attribute_type_position) pos = prim.attributes[ai].data;
            if (!pos || pos->count == 0) continue;
            if (!pos->has_min || !pos->has_max || pos->type != cgltf_type_vec3)
                return make_error(std::format("'{}' has a POSITION accessor without min/max", path),
                                  "Read the whole mesh with read_gltf_mesh instead.");
            // KHR_mesh_quantization: min/max are then the stored integers (or a normalised range), not metres.
            if (pos->component_type != cgltf_component_type_r_32f || pos->normalized)
                return make_error(std::format("'{}' has a POSITION accessor that is not float32 (quantized)", path),
                                  "Read the whole mesh with read_gltf_mesh instead: it decodes the accessor.");
            for (int corner = 0; corner < 8; ++corner) {
                const float x = (corner & 1) ? pos->max[0] : pos->min[0];
                const float y = (corner & 2) ? pos->max[1] : pos->min[1];
                const float z = (corner & 4) ? pos->max[2] : pos->min[2];
                const Vec3 p{w[0] * x + w[4] * y + w[8] * z + w[12], w[1] * x + w[5] * y + w[9] * z + w[13],
                             w[2] * x + w[6] * y + w[10] * z + w[14]};
                lo = {std::min(lo.x, p.x), std::min(lo.y, p.y), std::min(lo.z, p.z)};
                hi = {std::max(hi.x, p.x), std::max(hi.y, p.y), std::max(hi.z, p.z)};
                any = true;
            }
        }
    }
    if (!any)
        return make_error(std::format("'{}' has no triangle mesh", path),
                          "Give a glTF with at least one mesh of triangles.");
    return GltfBounds{lo, hi};
}

Result<GltfMesh> read_gltf_mesh_bytes(const std::vector<std::uint8_t>& bytes, const std::string& path,
                                      const ImportLimits& limits, const std::vector<std::uint8_t>* keep) {
    auto loaded = load_checked(bytes, path, limits);
    if (!loaded) return loaded.error();
    cgltf_data* data = *loaded;
    struct Guard {
        cgltf_data* d;
        ~Guard() { cgltf_free(d); }
    } guard{data};
    GltfMesh out;
    const std::string dir = directory_of(fs::normalize(path));

    // distinct materials in the order they are first used
    std::map<const cgltf_material*, std::size_t> materialIndex;
    std::set<std::string> usedNames;
    auto material_of = [&](const cgltf_material* m) -> std::size_t {
        if (!m) return kNoMaterial;
        if (auto it = materialIndex.find(m); it != materialIndex.end()) return it->second;
        MeshMaterial mm;
        std::string base = gltf_name(m->name);
        if (base.empty()) base = "material_" + std::to_string(out.materials.size() + 1);
        std::string name = base;
        for (int n = 2; !usedNames.insert(name).second; ++n) name = base + "_" + std::to_string(n);
        mm.name = name;
        const cgltf_pbr_metallic_roughness& pbr = m->pbr_metallic_roughness;
        // The pictures of the material: a file beside the model is named by its project path, one inside the model is returned as
        // bytes (one GltfEmbeddedImage per picture, however many maps use it). True when the map got one of the two.
        std::vector<std::pair<const cgltf_image*, std::size_t>> taken;  // picture, index into out.embedded
        auto take = [&](const cgltf_texture_view& view, MeshMap map) {
            const cgltf_image* image = view.texture ? view.texture->image : nullptr;
            if (!image) return false;
            const bool base = map == MeshMap::BaseColor;
            const std::string what = base ? "texture" : mesh_map_key(map);
            if (!base && view.texcoord != 0) {
                out.warnings.push_back(std::format("{}: material '{}': its {} uses the uv set {}, and an editable mesh "
                                                   "draws its textures with the first one, so it is left out",
                                                   path, name, what, view.texcoord));
                return false;
            }
            for (const auto& [seen, index] : taken)
                if (seen == image) {
                    out.embedded[index].maps.push_back(map);
                    return true;
                }
            if (image->uri && std::strncmp(image->uri, "data:", 5) != 0) {
                std::string uri = image->uri;
                std::vector<char> decoded(uri.begin(), uri.end());
                decoded.push_back('\0');
                cgltf_decode_uri(decoded.data());
                // an absolute path would leave the project when the .glb is in its root (`dir` empty)
                const std::string joined =
                    fs::is_absolute(decoded.data()) ? std::string() : fs::normalize(dir + decoded.data());
                if (joined.empty()) {
                    out.warnings.push_back(std::format("material '{}': its {} '{}' is outside the project, so {}", name,
                                                       what, uri,
                                                       base ? "the material keeps its colour only" : "it is left out"));
                    return false;
                }
                mesh_map_path(mm, map) = joined;
                return true;
            }
            if (!image->buffer_view && !image->uri) return false;
            GltfEmbeddedImage emb;
            emb.material = out.materials.size();
            emb.maps = {map};
            const std::string mime = image->mime_type ? image->mime_type : "";
            emb.extension =
                mime.find("jpeg") != std::string::npos || mime.find("jpg") != std::string::npos ? "jpg" : "png";
            if (image->buffer_view) {
                // cgltf_buffer_view_data: the decoded bytes of a compressed view, or NULL when its buffer has no data
                // (the fallback buffer of a compressed file) - never a read through a null buffer.
                const auto* src = static_cast<const std::uint8_t*>(cgltf_buffer_view_data(image->buffer_view));
                if (src)
                    emb.bytes.assign(src, src + image->buffer_view->size);
                else
                    out.warnings.push_back(std::format(
                        "{}: material '{}': its {} is stored in a buffer view that has no data, so {} (a view "
                        "compressed with EXT_meshopt_compression holds picture bytes that are not a vertex or index "
                        "stream; store pictures in an uncompressed view)",
                        path, name, what, base ? "the material keeps its colour only" : "it is left out"));
            } else {
                const char* comma = std::strchr(image->uri, ',');
                if (comma) {
                    const std::string b64 = comma + 1;
                    void* decodedData = nullptr;
                    cgltf_options o{};
                    // base64: size = 3/4 of the text minus padding. A text that is all padding ("==") holds nothing:
                    // never subtract more than there is, or the size wraps to nearly SIZE_MAX.
                    const cgltf_size padding =
                        b64.size() >= 2 ? (b64[b64.size() - 1] == '=') + (b64[b64.size() - 2] == '=') : 0;
                    const cgltf_size whole = (b64.size() * 3) / 4;
                    const cgltf_size size = whole > padding ? whole - padding : 0;
                    if (size > 0 &&
                        cgltf_load_buffer_base64(&o, size, b64.c_str(), &decodedData) == cgltf_result_success &&
                        decodedData) {
                        emb.bytes.assign(static_cast<std::uint8_t*>(decodedData),
                                         static_cast<std::uint8_t*>(decodedData) + size);
                        std::free(decodedData);
                    }
                }
            }
            if (emb.bytes.empty()) return false;
            taken.emplace_back(image, out.embedded.size());
            out.embedded.push_back(std::move(emb));
            return true;
        };
        if (m->has_pbr_metallic_roughness) {
            mm.color = Color{pbr.base_color_factor[0], pbr.base_color_factor[1], pbr.base_color_factor[2],
                             pbr.base_color_factor[3]};
            mm.metallic = pbr.metallic_factor;
            mm.roughness = pbr.roughness_factor;
            take(pbr.base_color_texture, MeshMap::BaseColor);
            take(pbr.metallic_roughness_texture, MeshMap::MetalRough);
        }
        if (take(m->normal_texture, MeshMap::Normal) && std::isfinite(m->normal_texture.scale))
            mm.normalScale = m->normal_texture.scale;
        if (take(m->occlusion_texture, MeshMap::Occlusion) && std::isfinite(m->occlusion_texture.scale))
            mm.occlusionStrength = std::clamp(m->occlusion_texture.scale, 0.0f, 1.0f);
        take(m->emissive_texture, MeshMap::Emissive);
        // KHR_materials_emissive_strength goes into the factor, which a mesh material keeps above 1.
        float glow = m->has_emissive_strength ? m->emissive_strength.emissive_strength : 1.0f;
        if (!std::isfinite(glow) || glow < 0.0f) glow = 1.0f;
        mm.emissive =
            Color{m->emissive_factor[0] * glow, m->emissive_factor[1] * glow, m->emissive_factor[2] * glow, 1};
        mm.doubleSided = m->double_sided;
        mm.blend = m->alpha_mode == cgltf_alpha_mode_blend;
        mm.clip = m->alpha_mode == cgltf_alpha_mode_mask;
        if (mm.clip) mm.alphaCutoff = std::isfinite(m->alpha_cutoff) ? std::clamp(m->alpha_cutoff, 0.0f, 1.0f) : 0.5f;
        // The layer extensions (M73.6): the factors are kept. A MeshMaterial has no maps for the layers, so their textures are not
        // carried: the factors alone are used, and the report names each texture.
        const std::string what = std::format("{}: material '{}'", path, name);
        read_material_layers(*m, what, mm.layers, out.warnings, data);
        auto lost = [&](const cgltf_texture_view& v, const char* texture) {
            if (v.texture && v.texture->image)
                out.warnings.push_back(std::format(
                    "{}: {} is not carried into an editable mesh, so the material's factor is used for the whole "
                    "surface (the model file used as MeshRenderer.mesh keeps its layer textures).",
                    what, texture));
        };
        if (m->has_clearcoat) {
            lost(m->clearcoat.clearcoat_texture, "clearcoatTexture");
            lost(m->clearcoat.clearcoat_roughness_texture, "clearcoatRoughnessTexture");
            lost(m->clearcoat.clearcoat_normal_texture, "clearcoatNormalTexture");
        }
        if (m->has_sheen) {
            lost(m->sheen.sheen_color_texture, "sheenColorTexture");
            lost(m->sheen.sheen_roughness_texture, "sheenRoughnessTexture");
        }
        if (m->has_anisotropy) lost(m->anisotropy.anisotropy_texture, "anisotropyTexture");
        if (m->has_specular) {
            lost(m->specular.specular_texture, "specularTexture");
            lost(m->specular.specular_color_texture, "specularColorTexture");
        }
        if (m->has_transmission) lost(m->transmission.transmission_texture, "transmissionTexture");
        if (m->has_volume) lost(m->volume.thickness_texture, "thicknessTexture");
        out.materials.push_back(mm);
        return materialIndex[m] = out.materials.size() - 1;
    };

    std::vector<float> positions, normals, uvs, colors, windData;
    bool allNormals = true, anyUvs = false, allUvs = true, anyColors = false, allColors = true, anyWind = false;
    std::vector<Group> groups;
    std::vector<std::string> plusParts;  // part names with a "+" already warned about
    std::size_t skipped = 0, skinned = 0, morphed = 0, indexTotal = 0;
    bool morphNormals = false,
         morphTangents = false;                // some target of the file moves normals / tangents (the delta budget)
    std::vector<const cgltf_mesh*> morphSeen;  // the glTF meshes with targets already summarised (nodes may share one)
    for (cgltf_size ni = 0; ni < data->nodes_count; ++ni) {
        const cgltf_node& node = data->nodes[ni];
        if (!node.mesh || (keep && (ni >= keep->size() || !(*keep)[ni]))) continue;
        ++out.meshNodes;
        if (node.skin) ++skinned;
        if (node.mesh->primitives_count > 0 && node.mesh->primitives[0].targets_count > 0) {
            ++morphed;
            if (std::find(morphSeen.begin(), morphSeen.end(), node.mesh) == morphSeen.end()) {
                morphSeen.push_back(node.mesh);
                MorphMeshInfo info;
                info.name = node.mesh->name ? gltf_name(node.mesh->name)
                                            : std::format("mesh {}", static_cast<long long>(node.mesh - data->meshes));
                info.source = path;
                info.targets = int(std::min<cgltf_size>(node.mesh->primitives[0].targets_count, 1u << 20));
                for (cgltf_size pi = 0; pi < node.mesh->primitives_count; ++pi) {
                    const cgltf_primitive& mp = node.mesh->primitives[pi];
                    if (mp.targets_count == 0) continue;
                    // The renderer takes the first primitive's count as the mesh's and drops the targets of a primitive with
                    // another count (render/src/assets.cpp), so the summary leaves that primitive out too. cgltf_validate
                    // already rejects such a file; this only keeps the two in step if that check ever goes.
                    if (mp.targets_count != node.mesh->primitives[0].targets_count) continue;
                    for (cgltf_size ai = 0; ai < mp.attributes_count; ++ai)
                        if (mp.attributes[ai].type == cgltf_attribute_type_position && mp.attributes[ai].data)
                            info.vertices += mp.attributes[ai].data->count;
                    for (cgltf_size ti = 0; ti < mp.targets_count; ++ti)
                        for (cgltf_size ai = 0; ai < mp.targets[ti].attributes_count; ++ai) {
                            if (mp.targets[ti].attributes[ai].type == cgltf_attribute_type_normal)
                                info.hasNormals = true;
                            if (mp.targets[ti].attributes[ai].type == cgltf_attribute_type_tangent)
                                info.hasTangents = true;
                        }
                }
                out.morphs.meshes.push_back(std::move(info));
            }
        }
        float world[16];
        cgltf_node_transform_world(&node, world);
        // normal matrix: the inverse transpose of the upper 3x3; uniform scale and rotation are the common case, a general matrix is handled
        float m3[9] = {world[0], world[4], world[8], world[1], world[5],
                       world[9], world[2], world[6], world[10]};  // rows = columns of the column-major matrix
        const float det = m3[0] * (m3[4] * m3[8] - m3[5] * m3[7]) - m3[1] * (m3[3] * m3[8] - m3[5] * m3[6]) +
                          m3[2] * (m3[3] * m3[7] - m3[4] * m3[6]);
        const bool mirrored = det < 0;
        float inv[9] = {};
        if (std::fabs(det) > 1e-20f) {
            inv[0] = (m3[4] * m3[8] - m3[5] * m3[7]) / det;
            inv[1] = (m3[2] * m3[7] - m3[1] * m3[8]) / det;
            inv[2] = (m3[1] * m3[5] - m3[2] * m3[4]) / det;
            inv[3] = (m3[5] * m3[6] - m3[3] * m3[8]) / det;
            inv[4] = (m3[0] * m3[8] - m3[2] * m3[6]) / det;
            inv[5] = (m3[2] * m3[3] - m3[0] * m3[5]) / det;
            inv[6] = (m3[3] * m3[7] - m3[4] * m3[6]) / det;
            inv[7] = (m3[1] * m3[6] - m3[0] * m3[7]) / det;
            inv[8] = (m3[0] * m3[4] - m3[1] * m3[3]) / det;
        }
        for (cgltf_size pi = 0; pi < node.mesh->primitives_count; ++pi) {
            const cgltf_primitive& prim = node.mesh->primitives[pi];
            if (prim.type != cgltf_primitive_type_triangles) {
                ++skipped;
                continue;
            }
            const cgltf_accessor *pos = nullptr, *nrm = nullptr, *uv = nullptr, *col = nullptr, *wind = nullptr;
            for (cgltf_size a = 0; a < prim.attributes_count; ++a) {
                const cgltf_attribute& at = prim.attributes[a];
                if (at.type == cgltf_attribute_type_color && at.index == 1)
                    wind = at.data;  // COLOR_1: the wind weights
                if (at.index != 0) continue;
                if (at.type == cgltf_attribute_type_position)
                    pos = at.data;
                else if (at.type == cgltf_attribute_type_normal)
                    nrm = at.data;
                else if (at.type == cgltf_attribute_type_texcoord)
                    uv = at.data;
                else if (at.type == cgltf_attribute_type_color)
                    col = at.data;
            }
            if (!pos || pos->count == 0) continue;
            // Nodes may share one mesh, so a few thousand bytes of file can place millions of vertices: stop before the arrays grow.
            if (positions.size() / 3 + pos->count > kMaxProceduralVertices)
                return make_error(
                    std::format("'{}' has more than the {} vertices a mesh can hold once every node is placed", path,
                                kMaxProceduralVertices),
                    "Decimate it in the tool that made it, or split it into several files.");
            const auto base = std::uint32_t(positions.size() / 3);
            for (cgltf_size i = 0; i < pos->count; ++i) {
                float p[3] = {0, 0, 0};
                cgltf_accessor_read_float(pos, i, p, 3);
                positions.push_back(world[0] * p[0] + world[4] * p[1] + world[8] * p[2] + world[12]);
                positions.push_back(world[1] * p[0] + world[5] * p[1] + world[9] * p[2] + world[13]);
                positions.push_back(world[2] * p[0] + world[6] * p[1] + world[10] * p[2] + world[14]);
                if (nrm) {
                    float n[3] = {0, 0, 1};
                    gltf_read_vec3(nrm, i, n);
                    float x = inv[0] * n[0] + inv[3] * n[1] + inv[6] * n[2];
                    float y = inv[1] * n[0] + inv[4] * n[1] + inv[7] * n[2];
                    float z = inv[2] * n[0] + inv[5] * n[1] + inv[8] * n[2];
                    const float l = std::sqrt(x * x + y * y + z * z);
                    if (l > 1e-12f) {
                        x /= l;
                        y /= l;
                        z /= l;
                    }
                    normals.insert(normals.end(), {x, y, z});
                }
                if (uv) {
                    float t[2] = {0, 0};
                    cgltf_accessor_read_float(uv, i, t, 2);
                    uvs.insert(uvs.end(), {t[0], t[1]});
                } else {
                    uvs.insert(uvs.end(), {0, 0});
                }
                if (col) {
                    float c[4] = {1, 1, 1, 1};
                    cgltf_accessor_read_float(col, i, c, cgltf_num_components(col->type) >= 4 ? 4 : 3);
                    colors.insert(colors.end(), {c[0], c[1], c[2], cgltf_num_components(col->type) >= 4 ? c[3] : 1.0f});
                } else {
                    colors.insert(colors.end(), {1, 1, 1, 1});
                }
                if (wind) {
                    float c[4] = {0, 0, 0, 0};
                    cgltf_accessor_read_float(wind, i, c, cgltf_num_components(wind->type) >= 4 ? 4 : 3);
                    windData.insert(windData.end(),
                                    {c[0], c[1], c[2], cgltf_num_components(wind->type) >= 4 ? c[3] : 0.0f});
                } else {
                    windData.insert(windData.end(), {0, 0, 0, 0});
                }
            }
            // The morph deltas of this primitive, placed like its vertices (positions and tangents by the node's 3x3, normals by
            // its normal matrix). The first primitive with targets fixes the set; later ones must have as many.
            const std::size_t nt = std::min<std::size_t>(prim.targets_count, std::size_t(kMorphMaxTargets));
            if (nt > 0 && (out.targets.empty() || out.targets.targets.size() == nt)) {
                // The deltas are 12 bytes a vertex and attribute, per target, and a sparse accessor makes a big mesh out of a few
                // bytes of file: charge them to the decompressed-bytes limit before any array grows (64-bit).
                for (std::size_t t = 0; t < nt; ++t)
                    for (cgltf_size a = 0; a < prim.targets[t].attributes_count; ++a) {
                        if (prim.targets[t].attributes[a].type == cgltf_attribute_type_normal) morphNormals = true;
                        if (prim.targets[t].attributes[a].type == cgltf_attribute_type_tangent) morphTangents = true;
                    }
                const std::uint64_t morphBytes = std::uint64_t(base + pos->count) * std::uint64_t(nt) * 12u *
                                                 (1u + (morphNormals ? 1u : 0u) + (morphTangents ? 1u : 0u));
                if (auto fit =
                        check_import_limit(limits, ImportLimit::DecompressedBytes, morphBytes, path,
                                           std::format("{} bytes of morph target deltas ({} targets of {} vertices); "
                                                       "reduce the targets or the vertices of the file",
                                                       morphBytes, nt, base + pos->count));
                    !fit)
                    return fit.error();
                if (out.targets.empty()) {
                    const cgltf_mesh& gm = *node.mesh;
                    for (std::size_t t = 0; t < nt; ++t) {
                        MeshMorphTarget mt;
                        mt.name = (t < gm.target_names_count && gm.target_names[t] && gm.target_names[t][0])
                                      ? gltf_name(gm.target_names[t])
                                      : "target" + std::to_string(t);
                        // names must stay unique for validate_morphs
                        for (bool again = true; again;) {
                            again = false;
                            for (std::size_t o = 0; o < t; ++o)
                                if (out.targets.targets[o].name == mt.name) {
                                    mt.name += "_" + std::to_string(t);
                                    again = true;
                                    break;
                                }
                        }
                        if (t < gm.weights_count) mt.defaultWeight = gm.weights[t];
                        if (t < node.weights_count) mt.defaultWeight = node.weights[t];
                        out.targets.targets.push_back(std::move(mt));
                    }
                }
                if (out.targets.targets.size() == nt) {
                    const std::size_t pre = base;  // vertices before this primitive
                    for (std::size_t t = 0; t < nt; ++t) {
                        MeshMorphTarget& mt = out.targets.targets[t];
                        mt.positions.resize(pre * 3, 0.0f);
                        if (!mt.normals.empty()) mt.normals.resize(pre * 3, 0.0f);
                        if (!mt.tangents.empty()) mt.tangents.resize(pre * 3, 0.0f);
                        const cgltf_accessor *dp = nullptr, *dn = nullptr, *dt = nullptr;
                        for (cgltf_size a = 0; a < prim.targets[t].attributes_count; ++a) {
                            const cgltf_attribute& at = prim.targets[t].attributes[a];
                            if (at.index != 0 || !at.data || at.data->type != cgltf_type_vec3 ||
                                at.data->count != pos->count)
                                continue;
                            if (at.type == cgltf_attribute_type_position) dp = at.data;
                            if (at.type == cgltf_attribute_type_normal) dn = at.data;
                            if (at.type == cgltf_attribute_type_tangent) dt = at.data;
                        }
                        std::vector<float> tmp(pos->count * 3);
                        auto place = [&](const cgltf_accessor* acc, std::vector<float>& dst, bool isNormal) {
                            std::fill(tmp.begin(), tmp.end(), 0.0f);
                            if (acc) cgltf_accessor_unpack_floats(acc, tmp.data(), tmp.size());
                            for (cgltf_size i = 0; i < pos->count; ++i) {
                                const float* d = &tmp[i * 3];
                                if (isNormal)
                                    dst.insert(dst.end(), {inv[0] * d[0] + inv[3] * d[1] + inv[6] * d[2],
                                                           inv[1] * d[0] + inv[4] * d[1] + inv[7] * d[2],
                                                           inv[2] * d[0] + inv[5] * d[1] + inv[8] * d[2]});
                                else
                                    dst.insert(dst.end(), {world[0] * d[0] + world[4] * d[1] + world[8] * d[2],
                                                           world[1] * d[0] + world[5] * d[1] + world[9] * d[2],
                                                           world[2] * d[0] + world[6] * d[1] + world[10] * d[2]});
                            }
                        };
                        place(dp, mt.positions, false);
                        if (dn && mt.normals.empty()) mt.normals.assign(pre * 3, 0.0f);
                        if (dn || !mt.normals.empty()) place(dn, mt.normals, true);
                        if (dt && mt.tangents.empty()) mt.tangents.assign(pre * 3, 0.0f);
                        if (dt || !mt.tangents.empty()) place(dt, mt.tangents, false);
                    }
                }
            }
            if (!nrm) allNormals = false;
            if (uv)
                anyUvs = true;
            else
                allUvs = false;
            if (wind) anyWind = true;
            if (col)
                anyColors = true;
            else
                allColors = false;
            if (!nrm)
                normals.insert(normals.end(), pos->count * 3,
                               0.0f);  // keeps the arrays the same length; dropped below when any primitive had none

            const std::size_t material = material_of(prim.material);
            const PrimitiveExtras extras = primitive_extras(data, prim);
            const std::string& part = extras.part;
            if (part.find('+') != std::string::npos &&
                std::find(plusParts.begin(), plusParts.end(), part) == plusParts.end()) {
                plusParts.push_back(part);
                out.warnings.push_back(
                    std::format("the part name \"{}\" contains \"+\", which joins the names of merged parts (rig.bake "
                                "mergeParts), so model.game_ready's collider.part cannot pick it on its own; "
                                "rename it in the file's primitive extras (e.g. \"{}\")",
                                part, replace_all(part, "+", "_")));
            }
            auto it = std::find_if(groups.begin(), groups.end(),
                                   [&](const Group& g) { return g.material == material && g.part == part; });
            if (it == groups.end()) {
                groups.push_back({material, part, {}});
                it = groups.end() - 1;
            }
            it->quads = it->quads && extras.quads;
            const cgltf_size count = prim.indices ? prim.indices->count : pos->count;
            indexTotal += count - count % 3;
            if (indexTotal > kMaxProceduralIndices)
                return make_error(
                    std::format("'{}' has more than the {} triangles a mesh can hold once every node is placed", path,
                                kMaxProceduralIndices / 3),
                    "Decimate it in the tool that made it, or split it into several files.");
            for (cgltf_size i = 0; i + 2 < count; i += 3) {
                std::uint32_t t[3];
                for (int k = 0; k < 3; ++k) {
                    const cgltf_size idx = prim.indices ? cgltf_accessor_read_index(prim.indices, i + k) : i + k;
                    t[k] = base + std::uint32_t(idx);
                }
                if (mirrored) std::swap(t[1], t[2]);
                it->indices.insert(it->indices.end(), {t[0], t[1], t[2]});
            }
        }
    }
    if (skipped > 0)
        out.warnings.push_back(
            std::format("{} primitive(s) are not triangles (points or lines) and were skipped", skipped));
    if (morphed > 0)
        out.warnings.push_back("the file has morph targets: this editable mesh is read in its base shape; the deltas "
                               "are in GltfMesh::targets "
                               "and the renderer imports and blends them when the model is drawn");
    if (skinned > 0)
        out.warnings.push_back(
            "the file is skinned: the mesh is read in its bind pose and the skeleton and animations are not kept");
    if (positions.empty() || groups.empty())
        return make_error(std::format("'{}' contains no triangle meshes", path),
                          "Export the model with at least one mesh made of triangles.");
    if (positions.size() / 3 > kMaxProceduralVertices)
        return make_error(std::format("'{}' has {} vertices, more than the {} a mesh can hold", path,
                                      positions.size() / 3, kMaxProceduralVertices),
                          "Decimate it in the tool that made it, or split it into several files.");

    MeshInput in;
    in.positions = std::move(positions);
    if (allNormals) in.normals = std::move(normals);
    if (anyUvs) {
        in.uvs = std::move(uvs);
        if (!allUvs) out.warnings.push_back("some primitives have no texture coordinates (their uvs are 0, 0)");
    }
    if (anyColors) {
        in.colors = std::move(colors);
        if (!allColors) out.warnings.push_back("some primitives have no vertex colours (white is used for them)");
    }
    if (anyWind) in.windData = std::move(windData);
    in.hasIndices = true;
    // groups in order of first use; the material list follows the same order
    for (const Group& g : groups) {
        MeshSubmesh sm;
        sm.start = std::uint32_t(in.indices.size());
        sm.count = std::uint32_t(g.indices.size());
        sm.part = g.part;
        sm.quads = g.quads && triangles_are_quad_pairs(in.positions, g.indices, 0, std::uint32_t(g.indices.size()));
        if (g.material != kNoMaterial) sm.material = out.materials[g.material];
        in.indices.insert(in.indices.end(), g.indices.begin(), g.indices.end());
        in.submeshes.push_back(sm);
        out.submeshMaterial.push_back(g.material);
    }
    if (in.indices.size() > kMaxProceduralIndices)
        return make_error(std::format("'{}' has {} triangles, more than the {} a mesh can hold", path,
                                      in.indices.size() / 3, kMaxProceduralIndices / 3),
                          "Decimate it in the tool that made it, or split it into several files.");
    auto built = build_mesh_data(in);
    if (!built) return make_error(std::format("'{}': {}", path, built.error().message), built.error().hint);
    out.data = std::move(*built);
    // Vertices after the last morphed primitive have zero deltas: every array is one entry per vertex of the mesh.
    for (MeshMorphTarget& mt : out.targets.targets) {
        const std::size_t n3 = out.data.vertex_count() * 3;
        mt.positions.resize(n3, 0.0f);
        if (!mt.normals.empty()) mt.normals.resize(n3, 0.0f);
        if (!mt.tangents.empty()) mt.tangents.resize(n3, 0.0f);
    }
    return out;
}

bool GltfEmbeddedImage::is(MeshMap map) const { return std::find(maps.begin(), maps.end(), map) != maps.end(); }

void set_gltf_image_path(GltfMesh& mesh, const GltfEmbeddedImage& image, const std::string& path) {
    if (image.material >= mesh.materials.size()) return;
    for (MeshMap map : image.maps) {
        mesh_map_path(mesh.materials[image.material], map) = path;
        for (std::size_t s = 0; s < mesh.data.submeshes.size() && s < mesh.submeshMaterial.size(); ++s)
            if (mesh.submeshMaterial[s] == image.material) mesh_map_path(mesh.data.submeshes[s].material, map) = path;
    }
}

}  // namespace fa
