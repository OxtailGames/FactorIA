#include "fa/scene/skeleton.h"

#include <cgltf.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <format>
#include <map>
#include <mutex>
#include <optional>
#include <utility>

#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/log.h"
#include "fa/scene/bone_limits.h"
#include "fa/scene/gltf_file.h"
#include "fa/scene/mesh_geometry.h"

namespace fa {

namespace {

constexpr int kRigidSkinJoints = 64;  // joints of one rigid skin
static_assert(kRigidSkinJoints <= kSkinMaxJoints, "the renderer must skin a rigid skin");

cgltf_result file_read(const cgltf_memory_options*, const cgltf_file_options*, const char* path, cgltf_size* size,
                       void** data) {
    auto bytes = fs::read_bytes(path);
    if (!bytes) return cgltf_result_file_not_found;
    void* mem = std::malloc(bytes->size() ? bytes->size() : 1);
    if (!mem) return cgltf_result_out_of_memory;
    std::memcpy(mem, bytes->data(), bytes->size());
    *size = bytes->size();
    *data = mem;
    return cgltf_result_success;
}
void file_release(const cgltf_memory_options*, const cgltf_file_options*, void* data, cgltf_size) { std::free(data); }

// Rotation matrix (columns already divided by the scale) to a unit quaternion.
Quat quat_from_basis(const float c[3][3]) {
    const float m00 = c[0][0], m10 = c[0][1], m20 = c[0][2];  // column 0
    const float m01 = c[1][0], m11 = c[1][1], m21 = c[1][2];
    const float m02 = c[2][0], m12 = c[2][1], m22 = c[2][2];
    Quat q;
    const float tr = m00 + m11 + m22;
    if (tr > 0) {
        const float s = std::sqrt(tr + 1.0f) * 2.0f;
        q = {(m21 - m12) / s, (m02 - m20) / s, (m10 - m01) / s, 0.25f * s};
    } else if (m00 > m11 && m00 > m22) {
        const float s = std::sqrt(1.0f + m00 - m11 - m22) * 2.0f;
        q = {0.25f * s, (m01 + m10) / s, (m02 + m20) / s, (m21 - m12) / s};
    } else if (m11 > m22) {
        const float s = std::sqrt(1.0f + m11 - m00 - m22) * 2.0f;
        q = {(m01 + m10) / s, 0.25f * s, (m12 + m21) / s, (m02 - m20) / s};
    } else {
        const float s = std::sqrt(1.0f + m22 - m00 - m11) * 2.0f;
        q = {(m02 + m20) / s, (m12 + m21) / s, 0.25f * s, (m10 - m01) / s};
    }
    return normalize(q);
}

void read_node_rest(const cgltf_node& n, SkelNode& out) {
    if (n.has_matrix) {  // column-major, may contain scale
        const float* m = n.matrix;
        out.translation = {m[12], m[13], m[14]};
        float c[3][3];
        Vec3 sc;
        for (int i = 0; i < 3; ++i) {
            const float l = std::sqrt(m[i * 4] * m[i * 4] + m[i * 4 + 1] * m[i * 4 + 1] + m[i * 4 + 2] * m[i * 4 + 2]);
            sc[i] = l;
            const float inv = l > 1e-8f ? 1.0f / l : 0.0f;
            for (int j = 0; j < 3; ++j) c[i][j] = m[i * 4 + j] * inv;
        }
        out.scale = sc;
        out.rotation = quat_from_basis(c);
        return;
    }
    if (n.has_translation) out.translation = {n.translation[0], n.translation[1], n.translation[2]};
    if (n.has_rotation) out.rotation = normalize(Quat{n.rotation[0], n.rotation[1], n.rotation[2], n.rotation[3]});
    if (n.has_scale) out.scale = {n.scale[0], n.scale[1], n.scale[2]};
}

// The JSON of an `extras` block, null when there is none or it is not valid.
Json extras_json(const cgltf_data* data, const cgltf_extras& extras) {
    if (extras.start_offset == extras.end_offset) return Json();
    cgltf_size size = 0;
    if (cgltf_copy_extras_json(data, &extras, nullptr, &size) != cgltf_result_success || size == 0) return Json();
    std::string text(size, '\0');
    if (cgltf_copy_extras_json(data, &extras, text.data(), &size) != cgltf_result_success) return Json();
    Json out = parse_json_lenient(text.c_str());
    return out.is_discarded() ? Json() : out;
}

// rig.bake's bone triple and rest direction (rig_glb.cpp): extras {role, index, side, chain, axis, length}, and {socket} on a socket node.
void read_node_extras(const cgltf_data* data, const cgltf_node& n, SkelNode& out) {
    const Json x = extras_json(data, n.extras);
    if (!x.is_object()) return;
    if (auto it = x.find("role"); it != x.end() && it->is_string()) out.role = it->get<std::string>();
    if (auto it = x.find("index"); it != x.end() && it->is_number_integer()) out.roleIndex = it->get<int>();
    if (auto it = x.find("side"); it != x.end() && it->is_string()) out.side = it->get<std::string>();
    if (auto it = x.find("socket"); it != x.end() && it->is_boolean()) out.socket = it->get<bool>();
    if (auto it = x.find("chain"); it != x.end() && it->is_string()) out.chain = it->get<std::string>();
    if (auto it = x.find("chainIndex"); it != x.end() && it->is_number_integer()) out.chainIndex = it->get<int>();
    if (auto it = x.find("length"); it != x.end() && it->is_number()) out.length = it->get<float>();
    if (auto it = x.find("axis"); it != x.end() && it->is_array() && it->size() == 3 && (*it)[0].is_number() &&
                                  (*it)[1].is_number() && (*it)[2].is_number())
        out.axis = {(*it)[0].get<float>(), (*it)[1].get<float>(), (*it)[2].get<float>()};
}

std::string skin_rig_template(const cgltf_data* data, const cgltf_skin& sk) {
    const Json x = extras_json(data, sk.extras);
    if (!x.is_object()) return {};
    auto it = x.find("factoriaRig");
    if (it == x.end() || !it->is_object()) return {};
    auto t = it->find("template");
    return t != it->end() && t->is_string() ? t->get<std::string>() : std::string();
}

}  // namespace

void gltf_use_fs(cgltf_options& opts) {
    opts.file.read = &file_read;
    opts.file.release = &file_release;
}

Result<void> gltf_check_buffer_sizes(const cgltf_data* data, std::string_view path) {
    for (cgltf_size i = 0; i < data->buffers_count; ++i) {
        const cgltf_buffer& b = data->buffers[i];
        if (b.data || !b.uri || std::strncmp(b.uri, "data:", 5) != 0) continue;
        const char* comma = std::strchr(b.uri, ',');
        if (!comma || comma - b.uri < 7 || std::strncmp(comma - 7, ";base64", 7) != 0) continue;
        const std::size_t payload = std::strlen(comma + 1);
        const std::size_t available = payload / 4 * 3 + (payload % 4 ? payload % 4 - 1 : 0);
        if (std::size_t(b.size) <= available) continue;
        return make_error(
            std::format(
                "'{}' is not a consistent glTF file: /buffers/{} declares byteLength {} but its base64 data URI "
                "holds at most {} bytes",
                path, i, std::size_t(b.size), available),
            std::format("Set /buffers/{}/byteLength to the real size of the data (at most {}), or export the model "
                        "again from the tool that made it.",
                        i, available));
    }
    return {};
}

namespace {

cgltf_size component_bytes(cgltf_component_type t) {
    switch (t) {
        case cgltf_component_type_r_16:
        case cgltf_component_type_r_16u: return 2;
        case cgltf_component_type_r_32u:
        case cgltf_component_type_r_32f: return 4;
        default: return 1;
    }
}

// cgltf (cgltf_validate included: it reads every index of an index accessor) loads floats and indices through typed pointers
// at the REAL address (the buffer's data plus the view and accessor offsets), so that address and the stride must be multiples
// of the component size, or the load is misaligned. The glTF 2.0 specification forbids misaligned offsets; the address of the
// buffer itself is not under the file's control alone: a GLB whose JSON chunk is not a multiple of 4 bytes long puts its BIN
// chunk at an odd address, which cgltf accepts. Offsets and strides are numbers cgltf_parse has already resolved and the
// buffers are loaded (cgltf_load_buffers), so nothing is read from a buffer here; a buffer that is not loaded counts as aligned.
Result<void> gltf_check_alignment(const cgltf_data* data, std::string_view path) {
    // `start`: offset in the buffer; `stride` 0 when the block has none. `what` names the block.
    auto misaligned = [&](const cgltf_buffer_view* view, cgltf_size start, cgltf_size stride, cgltf_size comp,
                          const std::string& what) -> Result<void> {
        // A view decoded from a meshopt stream (gltf_decode_compressed) lives in its own memory: its byteOffset names the fallback
        // buffer and says nothing about where the accessor starts.
        if (view->data) start -= view->offset;
        const auto base = view->data     ? reinterpret_cast<std::uintptr_t>(view->data)
                          : view->buffer ? reinterpret_cast<std::uintptr_t>(view->buffer->data)
                                         : std::uintptr_t(0);
        const bool offsetBad = start % comp != 0, strideBad = stride % comp != 0;
        if (!offsetBad && !strideBad && (base + start) % comp == 0) return {};
        std::string why;
        if (offsetBad) why = std::format("starts at byte {} of its buffer", std::size_t(start));
        if (strideBad) why += std::format("{}has a stride of {}", why.empty() ? "" : " and ", std::size_t(stride));
        if (!offsetBad && !strideBad)
            why =
                "starts at an address that is not aligned: its buffer's data begins at an odd place (a GLB whose JSON "
                "chunk is not a multiple of 4 bytes long puts its BIN chunk there)";
        return make_error(
            std::format("'{}' is not a consistent glTF file: {} {}, and its components are {} bytes wide (they must be "
                        "aligned)",
                        path, what, why, std::size_t(comp)),
            offsetBad || strideBad
                ? std::format(
                      "Make the byteOffset of {0} plus the byteOffset of its buffer view, and the buffer view's "
                      "byteStride, multiples of {1}, or export the model again from the tool that made it.",
                      what, std::size_t(comp))
                : std::string(
                      "Pad the JSON chunk of the .glb with spaces to a multiple of 4 bytes, or export the model "
                      "again from the tool that made it."));
    };
    for (cgltf_size i = 0; i < data->accessors_count; ++i) {
        const cgltf_accessor& a = data->accessors[i];
        const std::string name = std::format("/accessors/{}", i);
        if (a.buffer_view)
            if (auto r = misaligned(a.buffer_view, a.buffer_view->offset + a.offset, a.stride,
                                    component_bytes(a.component_type), name);
                !r)
                return r;
        if (!a.is_sparse) continue;
        const cgltf_accessor_sparse& sp = a.sparse;
        if (sp.indices_buffer_view)
            if (auto r = misaligned(sp.indices_buffer_view, sp.indices_buffer_view->offset + sp.indices_byte_offset, 0,
                                    component_bytes(sp.indices_component_type), name + "/sparse/indices");
                !r)
                return r;
        if (sp.values_buffer_view)
            if (auto r = misaligned(sp.values_buffer_view, sp.values_buffer_view->offset + sp.values_byte_offset, 0,
                                    component_bytes(a.component_type), name + "/sparse/values");
                !r)
                return r;
    }
    return {};
}

}  // namespace

Result<void> gltf_check(cgltf_data* data, std::string_view path) {
    if (auto aligned = gltf_check_alignment(data, path); !aligned) return aligned;
    const cgltf_result r = cgltf_validate(data);
    if (r == cgltf_result_success) return {};
    const char* what = "a value is out of range";
    switch (r) {
        case cgltf_result_data_too_short:
            what = "an accessor, buffer view or image reaches past the end of its buffer";
            break;
        case cgltf_result_invalid_json: what = "the JSON does not follow the glTF 2.0 rules"; break;
        case cgltf_result_invalid_gltf: what = "an index, count or reference does not follow the glTF 2.0 rules"; break;
        default: break;
    }
    return make_error(
        std::format("'{}' is not a consistent glTF file: {} (cgltf_validate error {})", path, what, int(r)),
        "Export the model again from the tool that made it, or open and re-save it in a glTF viewer that validates "
        "files "
        "(e.g. the Khronos glTF Validator).");
}

int SkeletonAsset::find_clip(std::string_view name) const {
    for (std::size_t i = 0; i < clips.size(); ++i)
        if (clips[i].name == name) return int(i);
    return -1;
}

int SkeletonAsset::find_node(std::string_view name) const {
    for (std::size_t i = 0; i < nodes.size(); ++i)
        if (nodes[i].name == name) return int(i);
    return -1;
}

std::vector<std::string> SkeletonAsset::clip_names() const {
    std::vector<std::string> out;
    for (const AnimClip& c : clips) out.push_back(c.name);
    return out;
}

namespace {

// The influences of one vertex beyond the file's first set: every positive weight of every JOINTS_n / WEIGHTS_n pair, one
// entry per joint.
struct VertexInfluences {
    std::array<std::pair<std::uint16_t, float>, 4 * kSkinReadSets> at{};
    std::size_t count = 0;
    void add(std::uint16_t joint, float weight) {
        for (std::size_t i = 0; i < count; ++i)
            if (at[i].first == joint) {
                at[i].second += weight;
                return;
            }
        at[count++] = {joint, weight};
    }
};

// Reads set `set` of vertex `v` into `j` / `w`; a bad index or a weight that is not a positive number gives no influence.
void read_influence_set(const cgltf_accessor* jnt, const cgltf_accessor* wgt, cgltf_size v, std::size_t jointCount,
                        cgltf_uint (&j)[4], float (&w)[4]) {
    if (v < jnt->count) cgltf_accessor_read_uint(jnt, v, j, 4);
    if (v < wgt->count) cgltf_accessor_read_float(wgt, v, w, 4);
    for (int k = 0; k < 4; ++k) {
        if (j[k] >= jointCount) {
            j[k] = 0;
            w[k] = 0;
        }  // a bad index must not read outside the palette
        // negative (not valid glTF), not a number, or so large that the sum would overflow: none
        if (!(w[k] > 0.0f && w[k] < 1e30f)) w[k] = 0;
    }
}

// Fills sv.joints / weights (already sized to the vertex count), and joints1 / weights1 when some vertex follows more than
// four joints. A vertex without weight in the sets past the first keeps the file's order. Returns how many vertices followed
// more than kSkinMaxInfluences joints.
std::size_t read_skin_vertices(SkinVertices& sv, const cgltf_accessor* const (&jnt)[kSkinReadSets],
                               const cgltf_accessor* const (&wgt)[kSkinReadSets], std::size_t jointCount) {
    std::size_t reduced = 0;
    for (cgltf_size v = 0; v < sv.weights.size(); ++v) {
        cgltf_uint j[4] = {0, 0, 0, 0};
        float w[4] = {1, 0, 0, 0};
        read_influence_set(jnt[0], wgt[0], v, jointCount, j, w);
        VertexInfluences more;
        bool beyond = false;  // some weight in a set past the first
        for (int set = 1; set < kSkinReadSets; ++set) {
            if (!jnt[set] || !wgt[set]) continue;
            cgltf_uint je[4] = {0, 0, 0, 0};
            float we[4] = {0, 0, 0, 0};
            read_influence_set(jnt[set], wgt[set], v, jointCount, je, we);
            for (int k = 0; k < 4; ++k) {
                if (we[k] <= 0.0f) continue;
                if (!beyond) {
                    beyond = true;
                    for (int f = 0; f < 4; ++f)
                        if (w[f] > 0.0f) more.add(std::uint16_t(j[f]), w[f]);
                }
                more.add(std::uint16_t(je[k]), we[k]);
            }
        }
        if (!beyond) {
            const float sum = w[0] + w[1] + w[2] + w[3];
            for (int k = 0; k < 4; ++k) {
                sv.joints[v][std::size_t(k)] = std::uint16_t(j[k]);
                sv.weights[v][std::size_t(k)] = sum > 1e-8f ? w[k] / sum : (k == 0 ? 1.0f : 0.0f);
            }
            continue;
        }
        std::sort(more.at.begin(), more.at.begin() + std::ptrdiff_t(more.count), [](const auto& a, const auto& b) {
            return a.second != b.second ? a.second > b.second : a.first < b.first;
        });
        if (more.count > std::size_t(kSkinMaxInfluences)) ++reduced;
        const std::size_t kept = std::min(more.count, std::size_t(kSkinMaxInfluences));
        float sum = 0.0f;
        for (std::size_t k = 0; k < kept; ++k) sum += more.at[k].second;
        if (kept > 4 && !sv.wide()) {
            sv.joints1.assign(sv.joints.size(), {0, 0, 0, 0});
            sv.weights1.assign(sv.weights.size(), {0.0f, 0.0f, 0.0f, 0.0f});
        }
        for (std::size_t k = 0; k < std::size_t(kSkinMaxInfluences); ++k) {
            const bool used = k < kept;
            const std::uint16_t joint = used ? more.at[k].first : std::uint16_t(0);
            const float weight = used && sum > 1e-8f ? more.at[k].second / sum : (k == 0 ? 1.0f : 0.0f);
            if (k < 4) {
                sv.joints[v][k] = joint;
                sv.weights[v][k] = weight;
            } else if (sv.wide()) {
                sv.joints1[v][k - 4] = joint;
                sv.weights1[v][k - 4] = weight;
            }
        }
    }
    return reduced;
}

// parse_skeleton, and with `positions` the POSITION of the vertices of every entry of `skinVertices` (bone_limits.h).
Result<SkeletonAsset> parse_file(const std::vector<std::uint8_t>& bytes, std::string_view pathView,
                                 const ImportLimits& limits, std::vector<std::vector<Vec3>>* positions) {
    const std::string path(pathView);
    if (auto fit = gltf_check_limits(bytes.data(), bytes.size(), path, limits); !fit) return fit.error();
    cgltf_options opts{};
    gltf_use_fs(opts);
    cgltf_data* data = nullptr;
    cgltf_result r = cgltf_parse(&opts, bytes.data(), bytes.size(), &data);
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

    SkeletonAsset out;
    out.path = path;
    auto node_index = [&](const cgltf_node* n) { return n ? int(n - data->nodes) : -1; };

    out.nodes.resize(data->nodes_count);
    for (cgltf_size i = 0; i < data->nodes_count; ++i) {
        SkelNode& n = out.nodes[i];
        n.name = gltf_name(data->nodes[i].name);
        n.parent = node_index(data->nodes[i].parent);
        read_node_rest(data->nodes[i], n);
        read_node_extras(data, data->nodes[i], n);
        if (const cgltf_mesh* mesh = data->nodes[i].mesh)
            n.morphTargets = int(std::min<cgltf_size>(
                mesh->primitives_count > 0 ? mesh->primitives[0].targets_count : mesh->weights_count, 1u << 20));
    }
    // Parents before children, whatever the order of the file (stable: file order among siblings).
    std::vector<char> placed(out.nodes.size(), 0);
    while (out.order.size() < out.nodes.size()) {
        const std::size_t before = out.order.size();
        for (std::size_t i = 0; i < out.nodes.size(); ++i) {
            if (placed[i]) continue;
            const int p = out.nodes[i].parent;
            if (p < 0 || placed[std::size_t(p)]) {
                placed[i] = 1;
                out.order.push_back(int(i));
            }
        }
        if (out.order.size() == before)
            return make_error(std::format("'{}': the node hierarchy has a cycle", path),
                              "glTF nodes must form a forest.");
    }

    for (cgltf_size si = 0; si < data->skins_count; ++si) {
        const cgltf_skin& sk = data->skins[si];
        SkelSkin skin;
        skin.name = gltf_name(sk.name);
        for (cgltf_size j = 0; j < sk.joints_count; ++j) skin.joints.push_back(node_index(sk.joints[j]));
        skin.inverseBind.assign(sk.joints_count, Mat4::identity());
        if (sk.inverse_bind_matrices) {
            if (sk.inverse_bind_matrices->count < sk.joints_count)
                return make_error(std::format("'{}': skin {} has {} joints but only {} inverse bind matrices", path, si,
                                              sk.joints_count, sk.inverse_bind_matrices->count),
                                  "Re-export the model: every joint needs an inverse bind matrix.");
            for (cgltf_size j = 0; j < sk.joints_count; ++j)
                cgltf_accessor_read_float(sk.inverse_bind_matrices, j, skin.inverseBind[j].m, 16);
        }
        skin.rigTemplate = skin_rig_template(data, sk);
        out.skins.push_back(std::move(skin));
    }

    for (cgltf_size ai = 0; ai < data->animations_count; ++ai) {
        const cgltf_animation& an = data->animations[ai];
        AnimClip clip;
        clip.name = an.name ? gltf_name(an.name) : std::format("animation{}", ai);
        for (cgltf_size ci = 0; ci < an.channels_count; ++ci) {
            const cgltf_animation_channel& ch = an.channels[ci];
            if (!ch.target_node || !ch.sampler) continue;
            AnimChannel c;
            switch (ch.target_path) {
                case cgltf_animation_path_type_translation: c.path = AnimPath::Translation; break;
                case cgltf_animation_path_type_rotation: c.path = AnimPath::Rotation; break;
                case cgltf_animation_path_type_scale: c.path = AnimPath::Scale; break;
                case cgltf_animation_path_type_weights: c.path = AnimPath::Weights; break;
                default: continue;
            }
            const cgltf_animation_sampler& sm = *ch.sampler;
            c.node = node_index(ch.target_node);
            c.interp = sm.interpolation == cgltf_interpolation_type_step           ? AnimInterp::Step
                       : sm.interpolation == cgltf_interpolation_type_cubic_spline ? AnimInterp::CubicSpline
                                                                                   : AnimInterp::Linear;
            const cgltf_size perKey = c.interp == AnimInterp::CubicSpline ? 3 : 1;
            cgltf_size comps = c.path == AnimPath::Rotation ? 4 : 3;
            if (c.path == AnimPath::Weights) {
                // One float per morph target of the node's mesh per key (three times as many for CUBICSPLINE). A channel whose
                // output does not match the mesh's targets cannot be played: it is dropped, the rest of the clip plays.
                const cgltf_mesh* mesh = ch.target_node->mesh;
                const cgltf_size targets = !mesh                        ? 0
                                           : mesh->primitives_count > 0 ? mesh->primitives[0].targets_count
                                                                        : mesh->weights_count;
                if (targets == 0 || sm.input->count == 0 || sm.output->count != sm.input->count * perKey * targets) {
                    FA_WARN("animation",
                            "'{}': animation '{}' skips the morph weights channel {} of node '{}': {} keys and {} "
                            "values do "
                            "not match the {} morph targets of its mesh",
                            path, clip.name, ci, ch.target_node->name ? ch.target_node->name : "", sm.input->count,
                            sm.output->count, targets);
                    continue;
                }
                comps = 1;
                c.width = int(targets);
                for (cgltf_size t = 0; t < targets; ++t)
                    c.targetNames.push_back(t < mesh->target_names_count && mesh->target_names[t] &&
                                                    mesh->target_names[t][0]
                                                ? gltf_name(mesh->target_names[t])
                                                : std::format("target{}", t));
            }
            if (sm.input->count == 0 || sm.output->count != sm.input->count * perKey * cgltf_size(c.width))
                return make_error(std::format("'{}': animation '{}' channel {} has {} keys but {} values", path,
                                              clip.name, ci, sm.input->count, sm.output->count),
                                  c.interp == AnimInterp::CubicSpline
                                      ? "CUBICSPLINE needs three values per key (in tangent, value, out tangent)."
                                      : "A sampler needs one output value per input time.");
            c.times.resize(sm.input->count);
            cgltf_accessor_unpack_floats(sm.input, c.times.data(), c.times.size());
            c.values.resize(sm.output->count * comps);
            cgltf_accessor_unpack_floats(sm.output, c.values.data(), c.values.size());
            clip.duration = std::max(clip.duration, c.times.back());
            clip.channels.push_back(std::move(c));
        }
        out.clips.push_back(std::move(clip));
    }

    // Rigid parts: a mesh with no skin of its own that sits on an animated node (or under one) follows that node. It gets
    // a "rigid" skin: one joint per animated node that carries meshes, inverse bind = inverse of the node's rest
    // matrix, every vertex 100% on its joint. The Animator then plays it like any skin.
    std::vector<char> animated(out.nodes.size(), 0);
    for (const AnimClip& c : out.clips)
        for (const AnimChannel& ch : c.channels)
            if (ch.node >= 0 && ch.path != AnimPath::Weights) animated[std::size_t(ch.node)] = 1;
    auto driver_of = [&](int n) {  // nearest animated node from n up to the root, or -1
        for (; n >= 0; n = out.nodes[std::size_t(n)].parent)
            if (animated[std::size_t(n)]) return n;
        return -1;
    };
    struct RigidRef {
        int skin, joint;
    };
    std::map<int, RigidRef> rigidJoint;  // driver node -> where it sits in the rigid skins
    const int firstRigidSkin = int(out.skins.size());
    auto rigid_ref = [&](int driver) {
        auto it = rigidJoint.find(driver);
        if (it != rigidJoint.end()) return it->second;
        const int k = int(rigidJoint.size());
        const int skinIndex = firstRigidSkin + k / kRigidSkinJoints;
        if (std::size_t(skinIndex) >= out.skins.size()) {
            out.skins.emplace_back();
            out.skins.back().name = "rigid";
        }
        SkelSkin& sk = out.skins[std::size_t(skinIndex)];
        Mat4 world;
        cgltf_node_transform_world(&data->nodes[driver], world.m);
        sk.joints.push_back(driver);
        sk.inverseBind.push_back(world.inverse());
        return rigidJoint[driver] = RigidRef{skinIndex, int(sk.joints.size()) - 1};
    };

    for (cgltf_size ni = 0; ni < data->nodes_count; ++ni) {
        const cgltf_node& node = data->nodes[ni];
        if (!node.mesh) continue;
        const int driver = node.skin ? -1 : driver_of(int(ni));
        if (!node.skin && driver < 0) continue;
        for (cgltf_size pi = 0; pi < node.mesh->primitives_count; ++pi) {
            const cgltf_primitive& prim = node.mesh->primitives[pi];
            if (prim.type != cgltf_primitive_type_triangles) continue;
            const cgltf_accessor* pos = nullptr;
            const cgltf_accessor* jnt[kSkinReadSets] = {};
            const cgltf_accessor* wgt[kSkinReadSets] = {};
            for (cgltf_size a = 0; a < prim.attributes_count; ++a) {
                const cgltf_attribute& at = prim.attributes[a];
                if (at.type == cgltf_attribute_type_position && at.index == 0)
                    pos = at.data;
                else if (at.type == cgltf_attribute_type_joints && at.index >= 0 && at.index < kSkinReadSets)
                    jnt[at.index] = at.data;
                else if (at.type == cgltf_attribute_type_weights && at.index >= 0 && at.index < kSkinReadSets)
                    wgt[at.index] = at.data;
            }
            if (!pos) continue;
            SkinVertices sv;
            sv.node = int(ni);
            sv.primitive = int(pi);
            sv.joints.resize(pos->count);
            sv.weights.resize(pos->count);
            auto keep_positions = [&] {
                if (!positions) return;
                Mat4 place;  // a rigid part is moved in model space, a skinned one in the mesh's
                if (!node.skin) cgltf_node_transform_world(&node, place.m);
                std::vector<Vec3>& points = positions->emplace_back();
                points.reserve(pos->count);
                for (cgltf_size v = 0; v < pos->count; ++v) {
                    float p[3] = {0, 0, 0};
                    cgltf_accessor_read_float(pos, v, p, 3);
                    points.push_back(node.skin ? Vec3{p[0], p[1], p[2]} : place.transform_point({p[0], p[1], p[2]}));
                }
            };
            if (!node.skin) {
                const RigidRef ref = rigid_ref(driver);
                sv.skin = ref.skin;
                sv.rigid = true;
                for (cgltf_size v = 0; v < pos->count; ++v) {
                    sv.joints[v] = {std::uint16_t(ref.joint), 0, 0, 0};
                    sv.weights[v] = {1.0f, 0.0f, 0.0f, 0.0f};
                }
                out.skinVertices.push_back(std::move(sv));
                keep_positions();
                continue;
            }
            if (!jnt[0] || !wgt[0]) continue;
            sv.skin = int(node.skin - data->skins);
            const std::size_t dropped = read_skin_vertices(sv, jnt, wgt, node.skin->joints_count);
            if (dropped > 0)
                FA_WARN("animation",
                        "'{}': {} vertices of node '{}' follow more than {} joints; the {} heaviest of each are kept",
                        path, dropped, node.name ? node.name : "", kSkinMaxInfluences, kSkinMaxInfluences);
            out.skinVertices.push_back(std::move(sv));
            keep_positions();
        }
    }
    return out;
}

}  // namespace

Result<SkeletonAsset> parse_skeleton(const std::vector<std::uint8_t>& bytes, std::string_view pathView,
                                     const ImportLimits& limits) {
    return parse_file(bytes, pathView, limits, nullptr);
}

Result<std::vector<std::vector<Vec3>>> load_skin_positions(std::string_view path, const ImportLimits& limits) {
    auto bytes = fs::read_bytes(std::string(path));
    if (!bytes) return bytes.error();
    std::vector<std::vector<Vec3>> positions;
    if (auto parsed = parse_file(*bytes, path, limits, &positions); !parsed) return parsed.error();
    return positions;
}

namespace {
std::mutex g_cacheMutex;
// The cache key is the file's path, size and modification time. A file time moves in coarse steps (1/64 s on Windows, 1 s or
// 2 s on some file systems), so a file written again within the same step keeps its time, and a re-baked rig of the same size
// would be taken for the old one. As a version-control index does with "racily clean" entries, a file that was cached while its
// time was still within kRacyWindowNs of the clock is not trusted by its time: its content hash decides until it is old enough.
constexpr std::int64_t kRacyWindowNs = 2'000'000'000;
struct CacheEntry {
    std::int64_t mtime = -1;
    std::int64_t size = -1;
    bool racy = false;        // cached too soon after the file was written: compare the content, not the time
    std::string contentHash;  // sha256 of the bytes, only kept while racy
    ImportLimits
        limits;  // the limits it was read under: under other limits it is read again (and refused when it is over them)
    std::shared_ptr<const SkeletonAsset> asset;  // null: the file did not parse, and `error` says why
    std::optional<Error> error;

    Result<std::shared_ptr<const SkeletonAsset>> answer() const {
        if (error) return *error;
        return asset;
    }
};
std::map<std::string, CacheEntry>& cache() {
    static std::map<std::string, CacheEntry> c;
    return c;
}
// Does the glTF read other files (.bin)? A failure of one that does is not remembered: such a file can arrive or change
// while the .gltf stays as it was.
bool reads_other_files(const std::vector<std::uint8_t>& bytes) {
    const cgltf_options options{};
    cgltf_data* data = nullptr;
    if (cgltf_parse(&options, bytes.data(), bytes.size(), &data) != cgltf_result_success) return false;
    bool other = false;
    for (cgltf_size i = 0; i < data->buffers_count; ++i) {
        const char* uri = data->buffers[i].uri;
        other = other || (uri && std::strncmp(uri, "data:", 5) != 0);
    }
    cgltf_free(data);
    return other;
}
bool within_racy_window(std::int64_t mtime) {
    return mtime >= 0 && fs::file_time_ns(std::filesystem::file_time_type::clock::now()) - mtime < kRacyWindowNs;
}
}  // namespace

Result<std::shared_ptr<const SkeletonAsset>> load_skeleton(std::string_view pathView, const ImportLimits& limits) {
    const std::string path(pathView);
    const std::int64_t mtime = fs::modified_time(path);
    const std::int64_t size = fs::file_size(path);
    std::optional<CacheEntry> kept;  // an entry whose file time cannot be trusted yet
    {
        std::lock_guard lock(g_cacheMutex);
        auto it = cache().find(path);
        if (it != cache().end() && it->second.mtime == mtime && it->second.size == size &&
            it->second.limits == limits) {
            if (!it->second.racy) return it->second.answer();
            kept = it->second;
        }
    }
    auto bytes = fs::read_bytes(path);
    if (!bytes) return bytes.error();
    const bool racy = within_racy_window(mtime);
    std::string hash = kept || racy ? sha256_hex(bytes->data(), bytes->size()) : std::string();
    if (kept &&
        hash == kept->contentHash) {  // the same bytes: the same answer; trusted by time once the file is old enough
        if (!racy) {
            std::lock_guard lock(g_cacheMutex);
            if (auto it = cache().find(path); it != cache().end() && it->second.contentHash == hash) {
                it->second.racy = false;
                it->second.contentHash.clear();
            }
        }
        return kept->answer();
    }
    auto parsed = parse_skeleton(*bytes, path, limits);
    if (!parsed) {
        // Remembered until the file changes: what asks every step (BoneAttachment, an Animator) does not read it again.
        const bool remember = !reads_other_files(*bytes);
        std::lock_guard lock(g_cacheMutex);
        if (remember)
            cache()[path] =
                CacheEntry{mtime, size, racy, racy ? std::move(hash) : std::string(), limits, {}, parsed.error()};
        else if (auto it = cache().find(path); it != cache().end())
            cache().erase(it);  // nor is an older answer served for bytes that are gone
        return parsed.error();
    }
    if (!parsed->clips.empty() && parsed->skinVertices.empty()) {
        std::string names;
        for (const AnimClip& c : parsed->clips) names += (names.empty() ? "" : ", ") + c.name;
        FA_WARN("animation",
                "{}: has animation clips ({}) but no mesh on an animated node or skin, so nothing can play them; "
                "the model stays in its bind pose.",
                path, names);
    }
    auto asset = std::make_shared<const SkeletonAsset>(std::move(*parsed));
    std::lock_guard lock(g_cacheMutex);
    cache()[path] = CacheEntry{mtime, size, racy, racy ? std::move(hash) : std::string(), limits, asset, {}};
    return asset;
}

}  // namespace fa
