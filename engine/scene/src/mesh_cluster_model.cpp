// The clusters of a glTF model: eligibility, the builder's input and the cache (mesh_cluster_model.h). The geometry is
// read as the renderer reads it (engine/render/src/assets.cpp, read_primitive).

#include "fa/scene/mesh_cluster_model.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <memory>
#include <utility>

#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "fa/scene/gltf_file.h"
#include "fa/scene/skeleton.h"
#include "mesh_attributes.h"
#include "mesh_cluster_source.h"

namespace fa::clusters {
namespace {

struct FreeGltf {
    void operator()(cgltf_data* data) const { cgltf_free(data); }
};
using Gltf = std::unique_ptr<cgltf_data, FreeGltf>;

constexpr std::string_view kNever = "Set the import setting \"clusters\" of the model to \"off\" to leave it as it is.";

const cgltf_accessor* attribute(const cgltf_primitive& prim, cgltf_attribute_type type, int index) {
    for (cgltf_size a = 0; a < prim.attributes_count; ++a)
        if (prim.attributes[a].type == type && prim.attributes[a].index == index) return prim.attributes[a].data;
    return nullptr;
}

bool drawn(const cgltf_primitive& prim) {
    return prim.type == cgltf_primitive_type_triangles && attribute(prim, cgltf_attribute_type_position, 0) != nullptr;
}

std::uint64_t triangles_of(const cgltf_data& data) {
    std::uint64_t triangles = 0;
    for (cgltf_size n = 0; n < data.nodes_count; ++n) {
        const cgltf_mesh* mesh = data.nodes[n].mesh;
        if (!mesh) continue;
        for (cgltf_size p = 0; p < mesh->primitives_count; ++p) {
            const cgltf_primitive& prim = mesh->primitives[p];
            if (!drawn(prim)) continue;
            const cgltf_accessor* position = attribute(prim, cgltf_attribute_type_position, 0);
            triangles += std::uint64_t(prim.indices ? prim.indices->count : position->count) / 3;
        }
    }
    return triangles;
}

// True when an animation moves the node or one it hangs from.
bool animated(const cgltf_data& data, const cgltf_node* node) {
    std::size_t steps = 0;
    for (; node && steps <= data.nodes_count; node = node->parent, ++steps)
        for (cgltf_size a = 0; a < data.animations_count; ++a)
            for (cgltf_size c = 0; c < data.animations[a].channels_count; ++c)
                if (data.animations[a].channels[c].target_node == node) return true;
    return false;
}

// A model with a skin on any of its meshes.
bool skinned(const cgltf_data& data) {
    for (cgltf_size n = 0; n < data.nodes_count; ++n)
        if (data.nodes[n].mesh && data.nodes[n].skin) return true;
    return false;
}

}  // namespace

namespace detail {

// What keeps a model from being drawn as clusters, from its JSON alone.
Reason reason_of(const cgltf_data& data) {
    const bool skin = skinned(data);
    for (cgltf_size n = 0; n < data.nodes_count; ++n) {
        const cgltf_node& node = data.nodes[n];
        if (!node.mesh) continue;
        const std::string mesh = node.mesh->name ? node.mesh->name : "?";
        if (node.skin && node.skin->joints_count > std::size_t(kSkinMaxJoints))
            return {std::format("its skin has {} joints, more than the {} that are drawn skinned (mesh '{}')",
                                node.skin->joints_count, kSkinMaxJoints, mesh),
                    "Export the model with fewer joints."};
        if (node.has_mesh_gpu_instancing)
            return {std::format("it uses EXT_mesh_gpu_instancing (mesh '{}')", mesh),
                    "Export the model with each copy as a node of its own, or place the copies as entities."};
        for (cgltf_size p = 0; p < node.mesh->primitives_count; ++p) {
            const cgltf_primitive& prim = node.mesh->primitives[p];
            if (!drawn(prim)) continue;
            if (node.skin && attribute(prim, cgltf_attribute_type_joints, 1))
                return {std::format("it is skinned with more than four joints per vertex (mesh '{}')", mesh),
                        "Limit each vertex to four joints in the tool that made it."};
            if (prim.targets_count > 0)
                return {std::format("it has morph targets (mesh '{}')", mesh),
                        "Remove the morph targets in the tool that made it if the mesh does not change shape."};
            if (prim.material && prim.material->alpha_mode == cgltf_alpha_mode_blend)
                return {std::format("it has a blended material ('{}')",
                                    prim.material->name ? prim.material->name : "unnamed"),
                        "Set the material's alphaMode to OPAQUE or MASK, or move the see-through surfaces to a model "
                        "of their own."};
        }
        // In a skinned model, a mesh an animated node carries follows it by a joint of its own, as when drawn whole.
        if (!skin && animated(data, &node))
            return {std::format("an animation moves it (mesh '{}')", mesh),
                    "Export the model without animations if it stands still."};
    }
    return {};
}

// The joints of the model's skins, all together and in the order of SkeletonAsset::skins, as the pose's palettes are laid
// out (a skin without joints takes one place, as its palette does).
struct Joints {
    const SkeletonAsset* skeleton = nullptr;
    std::vector<std::uint32_t> first;  // of each skin

    // The four heaviest weights of a vertex as unorm16 that add up to 65535, all 0 when no joint moves it.
    void of(const SkinVertices& from, std::size_t v, std::array<std::uint16_t, 4>& joints,
            std::array<std::uint16_t, 4>& weights) const {
        joints = {};
        weights = {};
        const std::size_t count = skeleton->skins[std::size_t(from.skin)].joints.size();
        double total = 0;
        for (std::size_t k = 0; k < 4; ++k)
            if (from.weights[v][k] > 0 && from.joints[v][k] < count) total += double(from.weights[v][k]);
        if (!(total > 0)) return;
        std::int64_t sum = 0;
        std::size_t heaviest = 0;
        for (std::size_t k = 0; k < 4; ++k) {
            if (!(from.weights[v][k] > 0) || from.joints[v][k] >= count) continue;
            const long q = std::lround(double(from.weights[v][k]) / total * 65535.0);
            weights[k] = std::uint16_t(std::clamp(q, 0L, 65535L));
            sum += weights[k];
            if (weights[k] > weights[heaviest]) heaviest = k;
        }
        weights[heaviest] = std::uint16_t(std::clamp<std::int64_t>(weights[heaviest] + 65535 - sum, 0, 65535));
        for (std::size_t k = 0; k < 4; ++k)
            if (weights[k] != 0) joints[k] = std::uint16_t(first[std::size_t(from.skin)] + from.joints[v][k]);
    }
};

// Fills the joint count and the joints' places in the bind pose.
Result<Joints> joints_of(const SkeletonAsset& skeleton, Source& s) {
    Joints out;
    out.skeleton = &skeleton;
    std::size_t total = 0;
    for (const SkelSkin& skin : skeleton.skins) {
        out.first.push_back(std::uint32_t(total));
        const std::size_t places = std::max<std::size_t>(1, skin.joints.size());
        if (total + places > kMaxMeshJoints)
            return Error{std::format("its skins have more than {} joints together", kMaxMeshJoints),
                         "Split the model into smaller ones."};
        for (std::size_t j = 0; j < places; ++j) {
            Vec3 pivot{0, 0, 0};
            if (j < skin.inverseBind.size()) {
                const Mat4 bind = skin.inverseBind[j].inverse();
                pivot = {bind.at(0, 3), bind.at(1, 3), bind.at(2, 3)};
                if (!std::isfinite(pivot.x) || !std::isfinite(pivot.y) || !std::isfinite(pivot.z)) pivot = {0, 0, 0};
            }
            s.pivots.push_back(pivot);
        }
        total += places;
    }
    s.jointCount = std::uint32_t(total);
    return out;
}

// The geometry of every node, one part per material. With a skeleton, a skinned model in its bind pose.
Result<Source> source_of(const cgltf_data& data, const SkeletonAsset* skeleton) {
    struct Gathered {
        const cgltf_material* material = nullptr;
        std::vector<std::uint32_t> indices;
    };
    std::vector<Gathered> gathered;
    bool anyUv0 = false, anyUv1 = false, anyColor = false, anyColor1 = false, anyTangent = false;
    for (cgltf_size n = 0; n < data.nodes_count; ++n) {
        const cgltf_mesh* mesh = data.nodes[n].mesh;
        if (!mesh) continue;
        for (cgltf_size p = 0; p < mesh->primitives_count; ++p) {
            const cgltf_primitive& prim = mesh->primitives[p];
            if (!drawn(prim)) continue;
            anyUv0 = anyUv0 || attribute(prim, cgltf_attribute_type_texcoord, 0);
            anyUv1 = anyUv1 || attribute(prim, cgltf_attribute_type_texcoord, 1);
            anyColor = anyColor || attribute(prim, cgltf_attribute_type_color, 0);
            anyColor1 = anyColor1 || attribute(prim, cgltf_attribute_type_color, 1);
            anyTangent = anyTangent || attribute(prim, cgltf_attribute_type_tangent, 0);
        }
    }
    const bool tangents = anyUv0 || anyTangent;

    Source s;
    Joints joints;
    if (skeleton) {
        auto made = joints_of(*skeleton, s);
        if (!made) return made.error();
        joints = std::move(*made);
    }
    for (cgltf_size n = 0; n < data.nodes_count; ++n) {
        const cgltf_node& node = data.nodes[n];
        if (!node.mesh) continue;
        Mat4 world;
        cgltf_node_transform_world(&node, world.m);
        // glTF ignores the transform of a skinned mesh node: the joints place the mesh.
        if (node.skin) world = Mat4::identity();
        const Mat4 normalMat = world.inverse().transposed();
        const bool mirrored = dot(cross(Vec3{world.at(0, 0), world.at(0, 1), world.at(0, 2)},
                                        Vec3{world.at(1, 0), world.at(1, 1), world.at(1, 2)}),
                                  Vec3{world.at(2, 0), world.at(2, 1), world.at(2, 2)}) < 0.0f;
        for (cgltf_size p = 0; p < node.mesh->primitives_count; ++p) {
            const cgltf_primitive& prim = node.mesh->primitives[p];
            if (!drawn(prim)) continue;
            const cgltf_accessor* position = attribute(prim, cgltf_attribute_type_position, 0);
            const cgltf_accessor* normal = attribute(prim, cgltf_attribute_type_normal, 0);
            const cgltf_accessor* uv0 = attribute(prim, cgltf_attribute_type_texcoord, 0);
            const cgltf_accessor* uv1 = attribute(prim, cgltf_attribute_type_texcoord, 1);
            const cgltf_accessor* color = attribute(prim, cgltf_attribute_type_color, 0);
            const cgltf_accessor* color1 = attribute(prim, cgltf_attribute_type_color, 1);
            const cgltf_accessor* tangent = attribute(prim, cgltf_attribute_type_tangent, 0);
            if (color1 && color1->type != cgltf_type_vec3 && color1->type != cgltf_type_vec4) color1 = nullptr;
            if (tangent && tangent->type != cgltf_type_vec4) tangent = nullptr;
            if (color && color->type != cgltf_type_vec3 && color->type != cgltf_type_vec4) color = nullptr;
            const std::size_t count = position->count;
            const SkinVertices* skin = nullptr;
            if (skeleton)
                for (const SkinVertices& sv : skeleton->skinVertices)
                    if (sv.node == int(n) && sv.primitive == int(p) && sv.joints.size() == count &&
                        sv.weights.size() == count && sv.skin >= 0 && std::size_t(sv.skin) < skeleton->skins.size() &&
                        skeleton->skins[std::size_t(sv.skin)].joints.size() <= std::size_t(kSkinMaxJoints))
                        skin = &sv;

            std::vector<std::uint32_t> idx;
            const std::size_t corners = (prim.indices ? prim.indices->count : count) / 3 * 3;
            idx.resize(corners);
            for (std::size_t i = 0; i < corners; ++i)
                idx[i] = std::uint32_t(prim.indices ? cgltf_accessor_read_index(prim.indices, i) : i);
            if (mirrored)
                for (std::size_t i = 0; i + 2 < corners; i += 3) std::swap(idx[i + 1], idx[i + 2]);

            // Primitives often share one big vertex buffer: each takes only the vertices its triangles use.
            constexpr std::uint32_t kUnused = 0xffffffffu;
            std::vector<std::uint32_t> placed(count, kUnused);
            for (const std::uint32_t i : idx) placed[i] = 0;

            std::vector<float> pos(count * 3), nrm, uv(count * 2, 0.0f);
            for (std::size_t i = 0; i < count; ++i) {
                if (placed[i] == kUnused) continue;
                float v[3] = {0, 0, 0};
                cgltf_accessor_read_float(position, i, v, 3);
                const Vec3 w = world.transform_point({v[0], v[1], v[2]});
                pos[i * 3] = w.x;
                pos[i * 3 + 1] = w.y;
                pos[i * 3 + 2] = w.z;
            }
            if (normal) {
                nrm.resize(count * 3);
                for (std::size_t i = 0; i < count; ++i) {
                    if (placed[i] == kUnused) continue;
                    float v[3] = {0, 1, 0};
                    gltf_read_vec3(normal, i, v);
                    const Vec3 w = normalize(normalMat.transform_dir({v[0], v[1], v[2]}));
                    nrm[i * 3] = w.x;
                    nrm[i * 3 + 1] = w.y;
                    nrm[i * 3 + 2] = w.z;
                }
            } else {
                mesh_attributes::compute_normals(pos, idx, nrm);
            }
            if (uv0)
                for (std::size_t i = 0; i < count && i < uv0->count; ++i)
                    if (placed[i] != kUnused) cgltf_accessor_read_float(uv0, i, &uv[i * 2], 2);
            std::vector<float> tan;
            if (tangents && !tangent) mesh_attributes::compute_tangents(pos, nrm, uv, idx, tan);

            for (std::size_t i = 0; i < count; ++i) {
                if (placed[i] == kUnused) continue;
                placed[i] = std::uint32_t(s.positions.size());
                s.positions.push_back({pos[i * 3], pos[i * 3 + 1], pos[i * 3 + 2]});
                s.normals.push_back({nrm[i * 3], nrm[i * 3 + 1], nrm[i * 3 + 2]});
                if (skeleton) {
                    std::array<std::uint16_t, 4> from{}, weight{};
                    if (skin) joints.of(*skin, i, from, weight);
                    s.joints.push_back(from);
                    s.weights.push_back(weight);
                }
                if (anyUv0) s.uv0.push_back({uv[i * 2], uv[i * 2 + 1]});
                if (anyUv1) {
                    float t[2] = {0, 0};
                    if (uv1 && i < uv1->count) cgltf_accessor_read_float(uv1, i, t, 2);
                    s.uv1.push_back({t[0], t[1]});
                }
                // RGBA8 as the plain path packs it; `missing` for a vertex past the end of a short accessor.
                const auto packed_color = [i](const cgltf_accessor* from) {
                    float c[4] = {1, 1, 1, 1};
                    if (from && i < from->count)
                        cgltf_accessor_read_float(from, i, c, from->type == cgltf_type_vec3 ? 3 : 4);
                    std::uint32_t packed = 0;
                    for (int k = 0; k < 4; ++k)
                        packed |= std::uint32_t(std::lround(std::fmin(std::fmax(c[k], 0.0f), 1.0f) * 255.0f))
                                  << (8 * k);
                    return packed;
                };
                if (anyColor) s.colors.push_back(packed_color(color));
                // A primitive without COLOR_1 stands still: weights of 0.
                if (anyColor1) s.colors1.push_back(color1 ? packed_color(color1) : 0u);
                if (!tangents) continue;
                if (tangent) {
                    float t[4] = {1, 0, 0, 1};
                    cgltf_accessor_read_float(tangent, i, t, 4);
                    const Vec3 w = normalize(world.transform_dir({t[0], t[1], t[2]}));
                    s.tangents.push_back({w.x, w.y, w.z, (t[3] < 0.0f) != mirrored ? -1.0f : 1.0f});
                } else {
                    s.tangents.push_back({tan[i * 4], tan[i * 4 + 1], tan[i * 4 + 2], tan[i * 4 + 3]});
                }
            }
            auto at = std::find_if(gathered.begin(), gathered.end(),
                                   [&](const Gathered& g) { return g.material == prim.material; });
            if (at == gathered.end()) {
                gathered.push_back({prim.material, {}});
                at = gathered.end() - 1;
            }
            for (const std::uint32_t i : idx) at->indices.push_back(placed[i]);
        }
    }
    for (const Gathered& g : gathered) {
        SourcePart part;
        if (g.material) {
            part.material = std::int32_t(g.material - data.materials);
            part.name = g.material->name ? g.material->name : std::format("material {}", part.material);
            part.doubleSided = g.material->double_sided != 0;
            part.alphaClip = g.material->alpha_mode == cgltf_alpha_mode_mask;
        } else {
            part.name = "no material";
        }
        part.firstIndex = std::uint32_t(s.indices.size());
        part.indexCount = std::uint32_t(g.indices.size());
        s.indices.insert(s.indices.end(), g.indices.begin(), g.indices.end());
        s.parts.push_back(std::move(part));
    }
    return Result<Source>(std::move(s));
}

// What the file is made from: the builder, the format and every byte of the model.
Key content_key(const std::vector<std::uint8_t>& bytes, const cgltf_data& data) {
    Sha256 hash;
    hash.update(std::format("fclu {} {} {};", kFileVersion, kBuilderVersion, kPageBytes));
    auto add = [&](const void* at, std::size_t size) {
        const std::uint64_t length = size;
        hash.update(&length, sizeof length);
        hash.update(at, size);
    };
    add(bytes.data(), bytes.size());
    for (cgltf_size b = 0; b < data.buffers_count; ++b) {
        const cgltf_buffer& buffer = data.buffers[b];
        // Data URIs and a .glb's own chunk are part of the bytes above.
        if (buffer.uri && std::strncmp(buffer.uri, "data:", 5) != 0 && buffer.data) add(buffer.data, buffer.size);
    }
    return hash.finish();
}

}  // namespace detail

namespace {

void take_numbers(const FileInfo& info, ModelClusters& out) {
    out.clusters = info.clusters.size();
    out.levels = info.levels;
    out.coarsestTriangles = info.coarsestTriangles;
    out.fileBytes = info.fileBytes;
    out.pages = std::uint32_t(info.pages.size());
    out.rootClusters = std::uint32_t(
        std::count_if(info.clusters.begin(), info.clusters.end(), [](const Cluster& c) { return c.parent < 0; }));
}

// The cache holds this model's file, whole and undamaged.
bool cached(const Key& key, ModelClusters& out, const std::string& file) {
    if (!fs::exists(file)) return false;
    const std::uint64_t size = fs::file_size(file);
    const Reader read = [&](std::uint64_t offset, std::uint64_t n) { return fs::read_range(file, offset, n); };
    const auto info = read_cluster_info(read, size, file);
    if (!info || info->key != key) return false;
    for (std::uint32_t p = 0; p < info->pages.size(); ++p)
        if (!read_cluster_page(read, *info, p, file)) return false;
    take_numbers(*info, out);
    return true;
}

}  // namespace

Mode mode_of(const Json& importSettings, std::string* warning) {
    if (!importSettings.is_object() || !importSettings.contains("clusters")) return Mode::Auto;
    const Json& value = importSettings.at("clusters");
    const std::string text = value.is_string() ? value.get<std::string>() : value.dump();
    if (text == "on") return Mode::On;
    if (text == "off") return Mode::Off;
    if (text != "auto" && warning) {
        const std::vector<std::string> known{"auto", "on", "off"};
        *warning = std::format("the import setting \"clusters\" is \"{}\", and \"auto\" is used. {}", text,
                               did_you_mean(text, known));
    }
    return Mode::Auto;
}

std::string cache_path(std::string_view model) {
    return ".factoria/cache/clusters/" + sha256_hex(fs::normalize(model)).substr(0, 32) + ".fclu";
}

Result<ModelClusters> cluster_model(const std::string& model, Mode mode, const ImportLimits& limits,
                                    const BuildOptions& options, Make make) {
    ModelClusters out;
    if (mode == Mode::Off) {
        out.why = "the import setting \"clusters\" is \"off\"";
        out.fix = "Set it to \"auto\" or \"on\" in assets.json.";
        return out;
    }
    const std::string extension = to_lower(fs::extension(model));
    if (extension != ".glb" && extension != ".gltf") {
        out.why = "it is not a glTF model (meshes made at run time are not clustered)";
        out.fix = "Import or export it as .glb.";
        return out;
    }
    auto bytes = fs::read_bytes(model);
    if (!bytes) return bytes.error();
    if (auto fit = gltf_check_limits(bytes->data(), bytes->size(), model, limits); !fit) return fit.error();
    cgltf_options opts{};
    gltf_use_fs(opts);
    cgltf_data* parsed = nullptr;
    if (cgltf_parse(&opts, bytes->data(), bytes->size(), &parsed) != cgltf_result_success)
        return Error{std::format("cannot parse '{}'", model),
                     "The file must be a valid glTF 2.0 (.gltf or .glb) file."};
    const Gltf data(parsed);
    out.triangles = triangles_of(*data);
    detail::Reason reason = detail::reason_of(*data);
    if (reason.why.empty()) {
        if (out.triangles > kMaxSourceTriangles)
            reason = {std::format("it has {} triangles, more than the {} the builder takes", out.triangles,
                                  kMaxSourceTriangles),
                      "Split it into several models."};
        else if (out.triangles <= kMaxClusterTriangles)
            reason = {
                std::format("it has too few triangles ({}): one cluster holds {}", out.triangles, kMaxClusterTriangles),
                std::string(kNever)};
        else if (mode == Mode::Auto && out.triangles < kAutoTriangles)
            reason = {std::format("it has too few triangles ({}) for \"auto\", which starts at {}", out.triangles,
                                  kAutoTriangles),
                      "Set the import setting \"clusters\" of the model to \"on\" to cluster it anyway."};
    }
    if (!reason.why.empty()) {
        out.why = std::move(reason.why);
        out.fix = std::move(reason.fix);
        return out;
    }
    if (make == Make::Reasons) return out;

    if (auto sizes = gltf_check_buffer_sizes(data.get(), model); !sizes) return sizes.error();
    if (cgltf_load_buffers(&opts, data.get(), model.c_str()) != cgltf_result_success)
        return Error{std::format("cannot load the buffers of '{}'", model),
                     "External .bin files must sit next to the .gltf and inside the project."};
    const Key key = detail::content_key(*bytes, *data);
    const std::string file = cache_path(model);
    if (cached(key, out, file)) {
        out.file = file;
        return out;
    }
    if (make == Make::Cached) {
        out.why = "its cluster file is missing, damaged or older than the model";
        out.fix = kImportAgain;
        return out;
    }
    if (auto packed = gltf_decode_compressed(data.get(), model, limits); !packed) return packed.error();
    if (auto sound = gltf_check(data.get(), model); !sound) return sound.error();
    std::shared_ptr<const SkeletonAsset> skeleton;
    if (skinned(*data)) {
        auto loaded = load_skeleton(model, limits);
        if (!loaded) return loaded.error();
        skeleton = std::move(*loaded);
    }
    auto source = detail::source_of(*data, skeleton.get());
    if (!source) return Error{std::format("{}: {}", model, source.error().message), source.error().hint};
    auto built = build(*source, options);
    if (!built) return Error{std::format("{}: {}", model, built.error().message), built.error().hint};
    *source = {};
    auto written = write_cluster_file(*built, key);
    if (!written) return Error{std::format("{}: {}", model, written.error().message), written.error().hint};
    if (make == Make::File) {
        if (auto saved = fs::write_bytes(file, written->data(), written->size()); !saved) return saved.error();
    }
    const auto info = read_cluster_info(ktx2_memory_reader(written->data(), written->size()), written->size(), file);
    if (!info) return info.error();
    take_numbers(*info, out);
    if (make == Make::File) out.file = file;
    out.built = true;
    if (built->droppedTriangles > 0)
        out.warnings.push_back(std::format("{}: {} triangles with two corners in one place were left out", model,
                                           built->droppedTriangles));
    if (built->clampedUvs > 0)
        out.warnings.push_back(
            std::format("{}: {} texture coordinates were out of range and clamped", model, built->clampedUvs));
    return out;
}

}  // namespace fa::clusters
