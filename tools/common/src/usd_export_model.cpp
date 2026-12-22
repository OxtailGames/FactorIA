// A .gltf/.glb or a built-in primitive read for scene.export_usd (usd_export.h). Geometry and materials come from cgltf,
// the node tree, skins and clips from load_skeleton, so what is exported plays as the engine plays it.
#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <format>

#include <cgltf.h>
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/scene/gltf_file.h"
#include "fa/scene/mesh_surface.h"
#include "usd_export.h"

namespace fa::usdx {
namespace {

std::string text(const char* s) {
    return s ? std::string(s) : std::string();
}

void add_note(std::vector<std::string>& notes, const std::string& note) {
    if (std::find(notes.begin(), notes.end(), note) == notes.end()) notes.push_back(note);
}

// Area-weighted vertex normals, for a primitive that has none.
void compute_normals(Geometry& g) {
    g.normals.assign(g.positions.size(), 0.0f);
    auto at = [&g](std::uint32_t v) {
        return Vec3{g.positions[v * 3], g.positions[v * 3 + 1], g.positions[v * 3 + 2]};
    };
    for (std::size_t i = 0; i + 2 < g.indices.size(); i += 3) {
        const Vec3 a = at(g.indices[i]);
        const Vec3 n = cross(at(g.indices[i + 1]) - a, at(g.indices[i + 2]) - a);
        for (int k = 0; k < 3; ++k)
            for (int c = 0; c < 3; ++c) g.normals[g.indices[i + std::size_t(k)] * 3 + std::size_t(c)] += n[c];
    }
    for (std::size_t v = 0; v + 2 < g.normals.size(); v += 3) {
        const Vec3 n{g.normals[v], g.normals[v + 1], g.normals[v + 2]};
        const float l = std::sqrt(dot(n, n));
        const Vec3 u = l > 0 ? n * (1.0f / l) : Vec3{0, 1, 0};
        for (int c = 0; c < 3; ++c) g.normals[v + std::size_t(c)] = u[c];
    }
}

// Floats of an attribute, `width` per vertex; a missing component is `fill`.
std::vector<float> read_floats(const cgltf_accessor& a, std::size_t count, int width, float fill) {
    std::vector<float> out(count * std::size_t(width), fill);
    const cgltf_size own = cgltf_num_components(a.type);
    for (std::size_t v = 0; v < count && v < a.count; ++v) {
        float value[16] = {};
        if (!cgltf_accessor_read_float(&a, v, value, own)) continue;
        for (int c = 0; c < width && cgltf_size(c) < own; ++c)
            out[v * std::size_t(width) + std::size_t(c)] = std::isfinite(value[c]) ? value[c] : fill;
    }
    return out;
}

std::vector<float> read_normals(const cgltf_accessor& a, std::size_t count) {
    std::vector<float> out(count * 3, 0.0f);
    for (std::size_t v = 0; v < count && v < a.count; ++v)
        if (!gltf_read_vec3(&a, v, out.data() + v * 3)) out[v * 3 + 1] = 1.0f;
    return out;
}

struct Reader {
    const cgltf_data& data;
    const std::string& path;
    const ImportLimits& limits;
    Model& out;
    std::map<const cgltf_image*, int> imageAt;

    // The image of a texture slot as a PNG or JPEG, -1 (with a note) when it cannot be had.
    int image(const cgltf_texture_view& view) {
        if (!view.texture || !view.texture->image) {
            if (view.texture)
                add_note(out.notes, std::format("{}: a texture with no plain picture (KTX2 or WebP only) is left out.",
                                                path));
            return -1;
        }
        if (view.texcoord != 0)
            add_note(out.notes, std::format("{}: a texture that uses the second UV set is written over the first.", path));
        if (view.has_transform)
            add_note(out.notes, std::format("{}: texture transforms (KHR_texture_transform) are not written.", path));
        const cgltf_image* img = view.texture->image;
        if (const auto it = imageAt.find(img); it != imageAt.end()) return it->second;
        ModelImage made;
        const std::size_t index = std::size_t(img - data.images);
        made.key = std::format("{}#{}", path, index);
        made.stem = text(img->name);
        const std::string uri = text(img->uri);
        if (img->buffer_view) {
            const auto* src = static_cast<const std::uint8_t*>(cgltf_buffer_view_data(img->buffer_view));
            if (src) made.bytes.assign(src, src + img->buffer_view->size);
        } else if (uri.starts_with("data:")) {
            if (const std::size_t comma = uri.find(','); comma != std::string::npos) {
                const std::string b64 = uri.substr(comma + 1);
                std::size_t padding = 0;
                while (padding < 2 && padding < b64.size() && b64[b64.size() - 1 - padding] == '=') ++padding;
                const std::size_t size = b64.size() * 3 / 4;
                void* decoded = nullptr;
                cgltf_options options{};
                if (size > padding && size - padding <= limits.maxFileBytes &&
                    cgltf_load_buffer_base64(&options, size - padding, b64.c_str(), &decoded) == cgltf_result_success &&
                    decoded) {
                    const auto* from = static_cast<const std::uint8_t*>(decoded);
                    made.bytes.assign(from, from + (size - padding));
                }
                std::free(decoded);
            }
        } else if (!uri.empty()) {
            std::vector<char> decoded(uri.begin(), uri.end());
            decoded.push_back('\0');
            cgltf_decode_uri(decoded.data());
            const std::string dir = fs::parent(path);
            const std::string joined = fs::is_absolute(decoded.data())
                                           ? std::string()
                                           : fs::normalize((dir.empty() ? "" : dir + "/") + decoded.data());
            if (!joined.empty() && !joined.starts_with("..")) {
                made.key = joined;
                if (made.stem.empty()) made.stem = fs::stem(joined);
                if (auto bytes = fs::read_bytes(joined)) made.bytes = std::move(*bytes);
            }
        }
        if (made.stem.empty()) made.stem = std::format("{}_{}", fs::stem(path), index);
        int at = -1;
        if (!made.bytes.empty() && to_png_or_jpeg(made.bytes, limits)) {
            at = int(out.images.size());
            out.images.push_back(std::move(made));
        } else {
            add_note(out.notes, std::format("{}: the picture '{}' cannot be read, so it is left out.", path, made.stem));
        }
        imageAt.emplace(img, at);
        return at;
    }

    void materials() {
        for (cgltf_size i = 0; i < data.materials_count; ++i) {
            const cgltf_material& m = data.materials[i];
            ModelMaterial mm;
            mm.name = text(m.name);
            mm.doubleSided = m.double_sided;
            mm.alphaMode = m.alpha_mode == cgltf_alpha_mode_mask ? 1 : m.alpha_mode == cgltf_alpha_mode_blend ? 2 : 0;
            mm.alphaCutoff = std::isfinite(m.alpha_cutoff) ? std::clamp(m.alpha_cutoff, 0.0f, 1.0f) : 0.5f;
            if (m.has_pbr_metallic_roughness) {
                const auto& pbr = m.pbr_metallic_roughness;
                for (int c = 0; c < 4; ++c) mm.baseColor[std::size_t(c)] = pbr.base_color_factor[c];
                mm.hasPbr = true;
                mm.metallic = pbr.metallic_factor;
                mm.roughness = pbr.roughness_factor;
                mm.base = image(pbr.base_color_texture);
                mm.metalRough = image(pbr.metallic_roughness_texture);
            }
            if (m.normal_texture.texture) {
                mm.normal = image(m.normal_texture);
                mm.normalScale = m.normal_texture.scale;
            }
            if (m.occlusion_texture.texture) {
                mm.occlusion = image(m.occlusion_texture);
                mm.occlusionStrength = m.occlusion_texture.scale;
            }
            if (m.emissive_texture.texture) mm.emissiveMap = image(m.emissive_texture);
            const float strength = m.has_emissive_strength ? m.emissive_strength.emissive_strength : 1.0f;
            for (int c = 0; c < 3; ++c) mm.emissive[std::size_t(c)] = m.emissive_factor[c] * strength;
            if (m.has_ior) mm.ior = m.ior.ior;
            if (m.has_clearcoat) {
                mm.clearcoat = m.clearcoat.clearcoat_factor;
                mm.clearcoatRoughness = m.clearcoat.clearcoat_roughness_factor;
                if (m.clearcoat.clearcoat_texture.texture || m.clearcoat.clearcoat_roughness_texture.texture ||
                    m.clearcoat.clearcoat_normal_texture.texture)
                    mm.unsupported.push_back("clear coat textures");
            }
            if (m.has_sheen) mm.unsupported.push_back("sheen");
            if (m.has_anisotropy) mm.unsupported.push_back("anisotropy");
            if (m.has_specular) mm.unsupported.push_back("specular");
            if (m.has_transmission) mm.unsupported.push_back("transmission");
            if (m.has_volume) mm.unsupported.push_back("volume");
            if (m.has_iridescence) mm.unsupported.push_back("iridescence");
            if (m.unlit) mm.unsupported.push_back("unlit");
            out.materials.push_back(std::move(mm));
        }
    }

    Result<void> primitive(const cgltf_mesh& mesh, const cgltf_primitive& prim, ModelMesh& into) {
        if (prim.type != cgltf_primitive_type_triangles) {
            add_note(out.notes, std::format("{}: points, lines and triangle strips are not written.", path));
            return {};
        }
        const cgltf_accessor *pos = nullptr, *normal = nullptr, *uv = nullptr, *uv1 = nullptr, *color = nullptr;
        for (cgltf_size a = 0; a < prim.attributes_count; ++a) {
            const cgltf_attribute& at = prim.attributes[a];
            if (at.type == cgltf_attribute_type_position && at.index == 0) pos = at.data;
            if (at.type == cgltf_attribute_type_normal && at.index == 0) normal = at.data;
            if (at.type == cgltf_attribute_type_texcoord && at.index == 0) uv = at.data;
            if (at.type == cgltf_attribute_type_texcoord && at.index == 1) uv1 = at.data;
            if (at.type == cgltf_attribute_type_color && at.index == 0) color = at.data;
        }
        if (!pos || pos->count == 0) return {};
        const std::size_t count = pos->count;
        vertices += count * (1 + prim.targets_count);
        if (vertices > kMaxVertices)
            return make_error(std::format("'{}' has more than {} vertices (blend shape offsets count too)", path,
                                          kMaxVertices),
                              "Export less at a time: a prefab, or a scene without this model.");
        Primitive p;
        Geometry& g = p.geometry;
        g.positions = read_floats(*pos, count, 3, 0.0f);
        if (uv) g.uvs = read_floats(*uv, count, 2, 0.0f);
        if (uv1) g.uvs1 = read_floats(*uv1, count, 2, 0.0f);
        if (color) g.colors = read_floats(*color, count, 4, 1.0f);
        const std::size_t indices = prim.indices ? prim.indices->count : count;
        g.indices.reserve(indices / 3 * 3);
        for (std::size_t i = 0; i < indices / 3 * 3; ++i) {
            const std::size_t v = prim.indices ? cgltf_accessor_read_index(prim.indices, i) : i;
            if (v >= count)
                return make_error(std::format("'{}': mesh '{}' has an index past its vertices", path, text(mesh.name)),
                                  "Export the model again: the file is damaged.");
            g.indices.push_back(std::uint32_t(v));
        }
        if (g.indices.empty()) return {};
        if (normal)
            g.normals = read_normals(*normal, count);
        else
            compute_normals(g);
        if (prim.material) p.material = int(prim.material - data.materials);
        for (cgltf_size t = 0; t < prim.targets_count; ++t) {
            BlendShape shape;
            shape.name = t < mesh.target_names_count && mesh.target_names[t] && mesh.target_names[t][0]
                             ? std::string(mesh.target_names[t])
                             : std::format("target{}", t);
            shape.positions.assign(count * 3, 0.0f);
            for (cgltf_size a = 0; a < prim.targets[t].attributes_count; ++a) {
                const cgltf_attribute& at = prim.targets[t].attributes[a];
                if (at.type == cgltf_attribute_type_position) shape.positions = read_floats(*at.data, count, 3, 0.0f);
                if (at.type == cgltf_attribute_type_normal) shape.normals = read_floats(*at.data, count, 3, 0.0f);
            }
            p.shapes.push_back(std::move(shape));
        }
        into.primitives.push_back(std::move(p));
        return {};
    }

    std::size_t vertices = 0;
};

}  // namespace

bool to_png_or_jpeg(std::vector<std::uint8_t>& bytes, const ImportLimits& limits) {
    static constexpr std::uint8_t kPng[4] = {0x89, 0x50, 0x4e, 0x47};
    static constexpr std::uint8_t kJpeg[3] = {0xff, 0xd8, 0xff};
    if (bytes.size() >= 4 && std::memcmp(bytes.data(), kPng, 4) == 0) return true;
    if (bytes.size() >= 3 && std::memcmp(bytes.data(), kJpeg, 3) == 0) return true;
    auto picture = decode_image(bytes.data(), bytes.size(), limits);
    if (!picture) return false;
    bytes = encode_png(*picture);
    return !bytes.empty();
}

Result<Model> read_model(const std::string& path, const ImportLimits& limits) {
    auto bytes = fs::read_bytes(path);
    if (!bytes)
        return make_error(std::format("cannot read the model '{}': {}", path, bytes.error().message),
                          "Fix MeshRenderer.mesh: a primitive name or a project-relative .gltf/.glb file.");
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
    if (auto sizes = gltf_check_buffer_sizes(data, path); !sizes) return sizes.error();
    if (cgltf_load_buffers(&opts, data, path.c_str()) != cgltf_result_success)
        return make_error(std::format("cannot load the buffers referenced by '{}'", path),
                          "External .bin files must sit next to the .gltf and be inside the project.");
    if (auto packed = gltf_decode_compressed(data, path, limits); !packed) return packed.error();
    if (auto sound = gltf_check(data, path); !sound) return sound.error();
    auto skeleton = load_skeleton(path, limits);
    if (!skeleton) return skeleton.error();
    const SkeletonAsset& sk = **skeleton;

    Model out;
    Reader reader{*data, path, limits, out, {}};
    reader.materials();
    const std::size_t realSkins = std::min<std::size_t>(data->skins_count, sk.skins.size());
    for (std::size_t s = 0; s < realSkins; ++s)
        out.skins.push_back({sk.skins[s].name, sk.skins[s].joints, sk.skins[s].inverseBind});
    for (std::size_t n = 0; n < sk.nodes.size(); ++n) {
        ModelNode node;
        node.name = sk.nodes[n].name;
        node.parent = sk.nodes[n].parent;
        node.local = {sk.nodes[n].translation, sk.nodes[n].rotation, sk.nodes[n].scale};
        const cgltf_node* gn = n < data->nodes_count ? &data->nodes[n] : nullptr;
        if (gn && gn->mesh) {
            const cgltf_mesh& mesh = *gn->mesh;
            ModelMesh made;
            made.name = text(mesh.name);
            const int skin = gn->skin ? int(gn->skin - data->skins) : -1;
            for (cgltf_size pi = 0; pi < mesh.primitives_count; ++pi) {
                const std::size_t before = made.primitives.size();
                if (auto r = reader.primitive(mesh, mesh.primitives[pi], made); !r) return r.error();
                if (made.primitives.size() == before || skin < 0 || std::size_t(skin) >= out.skins.size()) continue;
                Primitive& p = made.primitives.back();
                for (const SkinVertices& sv : sk.skinVertices) {
                    if (sv.node != int(n) || sv.primitive != int(pi) || sv.rigid) continue;
                    if (sv.joints.size() * 3 != p.geometry.positions.size()) continue;
                    p.influences = 4;
                    for (std::size_t v = 0; v < sv.joints.size(); ++v)
                        for (int k = 0; k < 4; ++k) {
                            p.joints.push_back(sv.joints[v][std::size_t(k)]);
                            p.weights.push_back(sv.weights[v][std::size_t(k)]);
                        }
                }
                if (p.influences > 0) node.skin = skin;
            }
            const cgltf_size weights = gn->weights_count ? gn->weights_count : mesh.weights_count;
            const float* from = gn->weights_count ? gn->weights : mesh.weights;
            for (cgltf_size w = 0; w < weights; ++w) made.shapeWeights.push_back(std::isfinite(from[w]) ? from[w] : 0);
            if (!made.primitives.empty()) {
                node.mesh = int(out.meshes.size());
                out.meshes.push_back(std::move(made));
            }
        }
        out.nodes.push_back(std::move(node));
    }
    out.clips = sk.clips;
    return out;
}

std::optional<Model> primitive_model(const std::string& name) {
    static const char* const kNames[] = {"cube", "sphere", "plane", "cylinder", "capsule", "cone", "quad"};
    if (std::find(std::begin(kNames), std::end(kNames), name) == std::end(kNames)) return std::nullopt;
    auto surface = load_mesh_surface(name);
    if (!surface) return std::nullopt;
    Model out;
    ModelNode node;
    node.name = name;
    node.mesh = 0;
    out.nodes.push_back(node);
    ModelMesh mesh;
    mesh.name = name;
    Primitive p;
    Geometry& g = p.geometry;
    const MeshSurface& s = **surface;
    for (const Vec3& v : s.positions)
        for (int c = 0; c < 3; ++c) g.positions.push_back(v[c]);
    for (const Vec2& v : s.uvs) {
        g.uvs.push_back(v.x);
        g.uvs.push_back(v.y);
    }
    g.indices = s.indices;
    // The renderer's normals: flat for the boxes, from the shape for the round ones (engine/render, assets.cpp).
    const bool flat = name == "cube" || name == "plane" || name == "quad";
    if (flat) {
        compute_normals(g);
        // Each flat face has its own vertices; only the winding may point the wrong way, which the normal corrects below.
    } else {
        g.normals.assign(g.positions.size(), 0.0f);
        const std::size_t count = s.positions.size();
        for (std::size_t v = 0; v < count; ++v) {
            const Vec3 q = s.positions[v];
            Vec3 n = q;
            if (name == "capsule") n = q - Vec3{0, std::clamp(q.y, -0.5f, 0.5f), 0};
            if (name == "cylinder") n = v < 66 ? Vec3{q.x, 0, q.z} : Vec3{0, q.y >= 0 ? 1.0f : -1.0f, 0};
            if (name == "cone") {
                if (v < 66) {
                    const float r = std::sqrt(q.x * q.x + q.z * q.z);
                    // The tip has no direction of its own: its neighbour on the rim gives it.
                    const Vec3 a = r > 1e-6f ? q : s.positions[v > 0 ? v - 1 : v + 1];
                    const float ar = std::sqrt(a.x * a.x + a.z * a.z);
                    n = ar > 1e-6f ? Vec3{a.x / ar, 0.5f, a.z / ar} : Vec3{0, 1, 0};
                } else {
                    n = {0, -1, 0};
                }
            }
            const float l = std::sqrt(dot(n, n));
            const Vec3 u = l > 0 ? n * (1.0f / l) : Vec3{0, 1, 0};
            for (int c = 0; c < 3; ++c) g.normals[v * 3 + std::size_t(c)] = u[c];
        }
    }
    // Triangles wind counter-clockwise seen from outside, as USD's default orientation says.
    auto at = [](const std::vector<float>& v, std::uint32_t i) { return Vec3{v[i * 3], v[i * 3 + 1], v[i * 3 + 2]}; };
    for (std::size_t i = 0; i + 2 < g.indices.size(); i += 3) {
        const Vec3 a = at(g.positions, g.indices[i]), b = at(g.positions, g.indices[i + 1]),
                   c = at(g.positions, g.indices[i + 2]);
        const Vec3 centre = (a + b + c) * (1.0f / 3.0f);
        const Vec3 out_ = flat ? centre
                               : at(g.normals, g.indices[i]) + at(g.normals, g.indices[i + 1]) +
                                     at(g.normals, g.indices[i + 2]);
        const Vec3 face = cross(b - a, c - a);
        // A plane or a quad faces up or towards +Z.
        const Vec3 want = name == "plane" ? Vec3{0, 1, 0} : name == "quad" ? Vec3{0, 0, 1} : out_;
        if (dot(face, want) < 0) std::swap(g.indices[i + 1], g.indices[i + 2]);
    }
    if (flat) compute_normals(g);
    mesh.primitives.push_back(std::move(p));
    out.meshes.push_back(std::move(mesh));
    return out;
}

}  // namespace fa::usdx
