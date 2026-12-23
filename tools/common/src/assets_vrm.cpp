// The VRM importer (vrm_import.h; docs/assets/ASSETS_CHARACTERS.md, "VRM"): a character as a .glb whose rest pose has
// no turns and no scales and faces +Z, so that a clip of another humanoid plays on it, with its expressions as named
// morph targets, its materials and a prefab.
//
// The rest pose is normalised by baking: every vertex is moved to where the file's bind pose shows it, every node keeps
// only the offset from its parent, and every inverse bind matrix is the step back to its joint. The picture at rest is
// the file's (turned half around for VRM 0.x, which faces -Z).
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <format>
#include <map>
#include <memory>
#include <set>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/viseme.h"
#include "vrm_import.h"

namespace fa::vrm_detail {

namespace {

constexpr std::size_t kMaxWarnings = 64;
constexpr std::size_t kMaxSourceTargets = 4096;  // morph targets of one mesh in the file
// Vertex deltas the expressions may add up (bind x vertex): far above any character, so that a file that binds the same
// large mesh thousands of times ends in an error and not in minutes of work.
constexpr std::uint64_t kMaxBindWork = std::uint64_t(1) << 30;

}  // namespace

void VrmFile::warn(const std::string& message) {
    if (warnings.size() < kMaxWarnings && std::find(warnings.begin(), warnings.end(), message) == warnings.end())
        warnings.push_back(message);
}

const Json& at(const Json& j, const char* key) {
    static const Json null;
    if (!j.is_object()) return null;
    const auto it = j.find(key);
    return it == j.end() ? null : *it;
}

const Json& at(const Json& j, std::size_t i) {
    static const Json null;
    return j.is_array() && i < j.size() ? j[i] : null;
}

std::size_t size_of(const Json& j) { return j.is_array() ? j.size() : 0; }

int index_of(const Json& j, std::size_t count) {
    if (!j.is_number()) return -1;
    const double v = j.get<double>();
    if (!(v >= 0.0 && v < double(count) && v <= 2e9) || v != std::floor(v)) return -1;
    return int(v);
}

float number(const Json& j, float fallback, float lo, float hi) {
    if (!j.is_number()) return fallback;
    const double v = j.get<double>();
    if (!std::isfinite(v)) return fallback;
    return float(std::clamp(v, double(lo), double(hi)));
}

std::string text_of(const Json& j, std::size_t max) {
    std::string out;
    if (!j.is_string()) return out;
    const std::string& s = j.get_ref<const std::string&>();
    if (!is_valid_utf8(s)) return out;
    for (std::size_t i = 0; i < s.size();) {
        const auto lead = static_cast<unsigned char>(s[i]);
        const std::size_t len = lead < 0x80 ? 1 : lead < 0xe0 ? 2 : lead < 0xf0 ? 3 : 4;
        if (out.size() + len > max) break;
        if (lead >= 0x20 && lead != 0x7f) out.append(s, i, len);
        i += len;
    }
    return out;
}

Vec3 vector3(const Json& j, Vec3 fallback) {
    const bool array = j.is_array();
    auto part = [&](std::size_t i, const char* key, float d) {
        return number(array ? at(j, i) : at(j, key), d, -1e6f, 1e6f);
    };
    return {part(0, "x", fallback.x), part(1, "y", fallback.y), part(2, "z", fallback.z)};
}

double rounded(double v, int decimals) {
    double scale = 1.0;
    for (int i = 0; i < decimals; ++i) scale *= 10.0;
    const double r = std::round(v * scale) / scale;
    return r == 0.0 ? 0.0 : r;
}

std::string unique_name(const std::string& base, std::map<std::string, int>& used) {
    const std::string key = to_lower(base);
    if (used.emplace(key, 1).second) return base;
    for (;;) {
        const int n = ++used[key];
        std::string candidate = base + "_" + std::to_string(n);
        if (used.emplace(to_lower(candidate), 1).second) return candidate;
    }
}

namespace {

Mat4 matrix_of(const float* m) {
    Mat4 out;
    std::memcpy(out.m, m, sizeof(out.m));
    return out;
}

bool usable(const Mat4& m) {
    return std::all_of(std::begin(m.m), std::end(m.m), [](float v) { return std::isfinite(v) && std::fabs(v) < 1e7f; });
}

Result<void> read_nodes(VrmFile& file) {
    const cgltf_data& data = *file.data;
    const std::size_t count = data.nodes_count;
    if (count == 0) return make_error(file.name + ": the file has no nodes.", "Export the character again.");
    file.nodeNames.resize(count);
    file.parents.assign(count, -1);
    file.children.assign(count, {});
    file.world.assign(count, Mat4{});
    const Json& nodes = at(file.gltf, "nodes");
    std::map<std::string, int> used;
    for (std::size_t i = 0; i < count; ++i) {
        std::string name = text_of(at(at(nodes, i), "name"), 100);
        file.nodeNames[i] = unique_name(name.empty() ? "node_" + std::to_string(i) : name, used);
    }
    std::vector<char> seen(count, 0);
    std::vector<int> queue;
    auto visit = [&](int node, int parent) {
        float local[16];
        cgltf_node_transform_local(&data.nodes[node], local);
        seen[std::size_t(node)] = 1;
        file.parents[std::size_t(node)] = parent;
        file.world[std::size_t(node)] =
            parent < 0 ? matrix_of(local) : file.world[std::size_t(parent)] * matrix_of(local);
        queue.push_back(node);
    };
    for (std::size_t i = 0; i < count; ++i)
        if (!data.nodes[i].parent) visit(int(i), -1);
    for (std::size_t head = 0; head < queue.size(); ++head) {
        const int cur = queue[head];
        const cgltf_node& node = data.nodes[cur];
        for (std::size_t c = 0; c < node.children_count; ++c) {
            const int child = int(node.children[c] - data.nodes);
            if (seen[std::size_t(child)])
                return make_error(std::format("{}: /nodes/{}/children/{}: node {} is in two places of the tree.",
                                              file.name, cur, c, child),
                                  "A node has one parent; export the character again.");
            visit(child, cur);
            file.children[std::size_t(cur)].push_back(child);
        }
    }
    for (std::size_t i = 0; i < count; ++i) {
        if (!seen[i])
            return make_error(std::format("{}: /nodes/{}: the node is in a loop of parents.", file.name, i),
                              "Export the character again.");
        if (!usable(file.world[i]))
            return make_error(std::format("{}: /nodes/{}: its transform is not a usable number.", file.name, i),
                              "Export the character again.");
    }
    return {};
}

// ------------------------------------------------------------------------------------------------------ geometry --

const cgltf_accessor* find(const cgltf_attribute* list, std::size_t count, cgltf_attribute_type type, int index) {
    for (std::size_t i = 0; i < count; ++i)
        if (list[i].type == type && list[i].index == index) return list[i].data;
    return nullptr;
}

// Appends `count` elements of `comps` floats to `out`; a missing component is `fill`, a number that is not finite 0.
bool unpack(const cgltf_accessor* a, std::size_t count, std::size_t comps, float fill, std::vector<float>& out) {
    const std::size_t have = cgltf_num_components(a->type);
    if (a->count != count || have == 0 || have > 4) return false;
    std::vector<float> raw(count * have);
    if (cgltf_accessor_unpack_floats(a, raw.data(), raw.size()) != raw.size()) return false;
    const std::size_t base = out.size();
    out.resize(base + count * comps, fill);
    for (std::size_t i = 0; i < count; ++i)
        for (std::size_t c = 0; c < std::min(have, comps); ++c) {
            const float v = raw[i * have + c];
            out[base + i * comps + c] = std::isfinite(v) ? v : 0.0f;
        }
    return true;
}

// The 3x3 part of a vertex's matrix: points and offsets go by it, normals by its cofactors.
struct Linear {
    Vec3 x, y, z;  // columns
    Vec3 nx, ny, nz;
    float sign = 1.0f;  // -1: the matrix mirrors

    explicit Linear(const Mat4& m)
        : x{m.at(0, 0), m.at(0, 1), m.at(0, 2)}, y{m.at(1, 0), m.at(1, 1), m.at(1, 2)},
          z{m.at(2, 0), m.at(2, 1), m.at(2, 2)}, nx{cross(y, z)}, ny{cross(z, x)}, nz{cross(x, y)},
          sign{dot(x, nx) < 0.0f ? -1.0f : 1.0f} {}
    Vec3 apply(Vec3 v) const { return x * v.x + y * v.y + z * v.z; }
    Vec3 normal(Vec3 n) const { return (nx * n.x + ny * n.y + nz * n.z) * sign; }
};

Vec3 read3(const std::vector<float>& v, std::size_t i) { return {v[i * 3], v[i * 3 + 1], v[i * 3 + 2]}; }
void push3(std::vector<float>& v, Vec3 p) { v.insert(v.end(), {p.x, p.y, p.z}); }
void set3(std::vector<float>& v, std::size_t i, Vec3 p) {
    v[i * 3] = p.x;
    v[i * 3 + 1] = p.y;
    v[i * 3 + 2] = p.z;
}

struct SkinSource {
    std::vector<Mat4> matrices;  // joint world x inverse bind
    std::vector<int> joints;     // position of each joint in the one skin of the model
};

struct Block {
    std::uint32_t base = 0, count = 0;
    bool mirrored = false;
};

// One mesh as one node shows it.
struct Part {
    GltfSceneMesh mesh;
    std::vector<std::vector<float>> positions, normals;  // the file's targets, turned: 3 per vertex
    std::vector<char> noNormal;                          // per vertex
    bool tangents = true, colors = false, uv1 = false;
    std::map<std::vector<const cgltf_accessor*>, Block> blocks;
};

struct Totals {
    std::uint64_t vertices = 0, indices = 0, bytes = 0;
};

struct Geometry {
    VrmFile& file;
    Totals totals;

    Result<void> budget(std::uint64_t vertices, std::uint64_t targets) {
        totals.vertices += vertices;
        if (auto ok = check_import_limit(file.limits, ImportLimit::Vertices, totals.vertices, file.name); !ok.ok())
            return ok;
        // What a vertex and its deltas take while the model is built.
        totals.bytes += std::min<std::uint64_t>(vertices, std::uint64_t(1) << 40) * (targets + 2) * 32;
        return check_import_limit(file.limits, ImportLimit::DecompressedBytes, totals.bytes, file.name,
                                  "the model's vertices and morph targets");
    }

    // The vertices of a primitive, moved to where the file's rest pose shows them. `skin` null = the node's own matrix.
    Result<Block> block(Part& part, const cgltf_primitive& p, const SkinSource* skin, std::size_t jointsInSkin,
                        const Mat4& nodeWorld, const std::string& where) {
        auto attribute = [&](cgltf_attribute_type type, int index) {
            return find(p.attributes, p.attributes_count, type, index);
        };
        const cgltf_accessor* position = attribute(cgltf_attribute_type_position, 0);
        const cgltf_accessor* normal = attribute(cgltf_attribute_type_normal, 0);
        const cgltf_accessor* tangent = attribute(cgltf_attribute_type_tangent, 0);
        const cgltf_accessor* uv0 = attribute(cgltf_attribute_type_texcoord, 0);
        const cgltf_accessor* uv1 = attribute(cgltf_attribute_type_texcoord, 1);
        const cgltf_accessor* color = attribute(cgltf_attribute_type_color, 0);
        const int influences = part.mesh.influences;
        std::array<const cgltf_accessor*, 2> joints{}, weights{};
        for (int set = 0; skin && set < influences / 4; ++set) {
            joints[std::size_t(set)] = attribute(cgltf_attribute_type_joints, set);
            weights[std::size_t(set)] = attribute(cgltf_attribute_type_weights, set);
        }
        if (skin && (!joints[0] || !weights[0]))
            return make_error(where + ": a skinned mesh needs JOINTS_0 and WEIGHTS_0.", "Export the character again.");

        std::vector<const cgltf_accessor*> key{position, normal,    tangent,    uv0,       uv1,
                                               color,    joints[0], weights[0], joints[1], weights[1]};
        for (std::size_t t = 0; t < p.targets_count; ++t) {
            key.push_back(
                find(p.targets[t].attributes, p.targets[t].attributes_count, cgltf_attribute_type_position, 0));
            key.push_back(find(p.targets[t].attributes, p.targets[t].attributes_count, cgltf_attribute_type_normal, 0));
        }
        if (const auto it = part.blocks.find(key); it != part.blocks.end()) return it->second;

        const std::size_t count = position->count;
        if (auto ok = budget(count, p.targets_count); !ok.ok()) return ok.error();
        auto wrong = [&](const char* what) {
            return make_error(std::format("{}: {} does not have one value per position.", where, what),
                              "Export the character again.");
        };
        std::vector<float> pos, nrm, tan, uvA, uvB, col;
        if (!unpack(position, count, 3, 0.0f, pos)) return wrong("POSITION");
        if (normal && !unpack(normal, count, 3, 0.0f, nrm)) return wrong("NORMAL");
        if (tangent && !unpack(tangent, count, 4, 1.0f, tan)) return wrong("TANGENT");
        if (uv0 && !unpack(uv0, count, 2, 0.0f, uvA)) return wrong("TEXCOORD_0");
        if (uv1 && !unpack(uv1, count, 2, 0.0f, uvB)) return wrong("TEXCOORD_1");
        if (color && !unpack(color, count, 4, 1.0f, col)) return wrong("COLOR_0");
        std::array<std::vector<float>, 2> jointValues, weightValues;
        for (std::size_t set = 0; set < 2; ++set)
            if (joints[set] && weights[set]) {
                if (!unpack(joints[set], count, 4, 0.0f, jointValues[set])) return wrong("JOINTS");
                if (!unpack(weights[set], count, 4, 0.0f, weightValues[set])) return wrong("WEIGHTS");
            }

        MeshData& data = part.mesh.data;
        const Block out{std::uint32_t(data.positions.size() / 3), std::uint32_t(count), false};
        const Mat4 turn = file.v1 ? Mat4{} : Mat4::scale({-1.0f, 1.0f, -1.0f});
        std::vector<Linear> linear;
        linear.reserve(count);
        for (std::size_t i = 0; i < count; ++i) {
            Mat4 m = nodeWorld;
            if (skin) {
                Mat4 blend;
                std::fill(std::begin(blend.m), std::end(blend.m), 0.0f);
                float total = 0.0f;
                for (std::size_t k = 0; k < std::size_t(influences); ++k) {
                    const std::size_t set = k / 4;
                    float w = weightValues[set].empty() ? 0.0f : weightValues[set][i * 4 + k % 4];
                    const float joint = jointValues[set].empty() ? 0.0f : jointValues[set][i * 4 + k % 4];
                    std::uint32_t index = 0;
                    w = w > 0.0f ? std::min(w, 1e6f) : 0.0f;
                    if (w > 0.0f) {
                        if (!(joint >= 0.0f && joint < float(jointsInSkin)))
                            return make_error(std::format("{}: vertex {} follows joint {} of a skin of {}.", where, i,
                                                          joint, jointsInSkin),
                                              "Export the character again.");
                        const Mat4& matrix = skin->matrices[std::size_t(joint)];
                        for (int e = 0; e < 16; ++e) blend.m[e] += matrix.m[e] * w;
                        index = std::uint32_t(skin->joints[std::size_t(joint)]);
                        total += w;
                    }
                    part.mesh.joints.push_back(index);
                    part.mesh.weights.push_back(w);
                }
                if (total > 0.0f) {
                    for (int e = 0; e < 15; ++e) blend.m[e] /= total;
                    blend.m[15] = 1.0f;
                    m = blend;
                } else {
                    m = Mat4{};
                }
            }
            m = turn * m;
            linear.emplace_back(m);
            const Linear& l = linear.back();
            const Vec3 p3 = read3(pos, i);
            // A skinned vertex is in the model's space; the others stay around their node.
            const Vec3 moved = skin ? m.transform_point(p3) : l.apply(p3);
            push3(data.positions, moved);
            Vec3 n = normal ? l.normal(read3(nrm, i)) : Vec3{};
            const float len = length(n);
            n = len > 1e-12f ? n / len : Vec3{0.0f, 1.0f, 0.0f};
            push3(data.normals, n);
            part.noNormal.push_back(normal ? 0 : 1);
            if (tangent) {
                Vec3 t = l.apply({tan[i * 4], tan[i * 4 + 1], tan[i * 4 + 2]});
                const float tl = length(t);
                t = tl > 1e-12f ? t / tl : Vec3{1.0f, 0.0f, 0.0f};
                data.tangents.insert(data.tangents.end(), {t.x, t.y, t.z, tan[i * 4 + 3] < 0.0f ? -l.sign : l.sign});
            } else {
                data.tangents.insert(data.tangents.end(), {1.0f, 0.0f, 0.0f, 1.0f});
            }
        }
        part.tangents = part.tangents && tangent;
        part.colors = part.colors || color;
        part.uv1 = part.uv1 || uv1;
        auto append = [&](std::vector<float>& to, const std::vector<float>& from, std::size_t comps, float fill) {
            if (from.empty())
                to.resize(to.size() + count * comps, fill);
            else
                to.insert(to.end(), from.begin(), from.end());
        };
        append(data.uvs, uvA, 2, 0.0f);
        append(data.uvs1, uvB, 2, 0.0f);
        append(data.colors, col, 4, 1.0f);

        for (std::size_t t = 0; t < p.targets_count; ++t) {
            const cgltf_accessor* dp = key[10 + t * 2];
            const cgltf_accessor* dn = key[11 + t * 2];
            std::vector<float> moved, turned;
            if (dp && !unpack(dp, count, 3, 0.0f, moved)) return wrong("a morph target's POSITION");
            if (dn && !unpack(dn, count, 3, 0.0f, turned)) return wrong("a morph target's NORMAL");
            moved.resize(count * 3, 0.0f);
            turned.resize(count * 3, 0.0f);
            for (std::size_t i = 0; i < count; ++i) {
                set3(moved, i, linear[i].apply(read3(moved, i)));
                // The same scale as the normal it is added to, so that base + delta still points where it did.
                const float len = normal ? length(linear[i].normal(read3(nrm, i))) : 0.0f;
                set3(turned, i, len > 1e-12f ? linear[i].normal(read3(turned, i)) / len : Vec3{});
            }
            part.positions[t].insert(part.positions[t].end(), moved.begin(), moved.end());
            part.normals[t].insert(part.normals[t].end(), turned.begin(), turned.end());
        }
        Block stored = out;
        stored.mirrored = !linear.empty() && linear.front().sign < 0.0f;
        part.blocks.emplace(std::move(key), stored);
        return stored;
    }

    // The mesh of `node`, without its morph targets (the caller builds them from part.positions).
    Result<Part> build(int node, const SkinSource* skin, std::size_t jointsInSkin) {
        const cgltf_mesh& mesh = *file.data->nodes[node].mesh;
        const std::size_t meshIndex = std::size_t(&mesh - file.data->meshes);
        Part part;
        const std::string meshName = text_of(at(at(at(file.gltf, "meshes"), meshIndex), "name"), 100);
        part.mesh.name = meshName.empty() ? file.nodeNames[std::size_t(node)] : meshName;
        std::size_t targets = 0;
        for (std::size_t i = 0; i < mesh.primitives_count; ++i) {
            const cgltf_primitive& p = mesh.primitives[i];
            if (i == 0) targets = p.targets_count;
            if (p.targets_count != targets || targets > kMaxSourceTargets)
                return make_error(std::format("{}: /meshes/{}/primitives/{}: {} morph targets; every primitive of a "
                                              "mesh has the same, at most {}.",
                                              file.name, meshIndex, i, p.targets_count, kMaxSourceTargets),
                                  "Export the character again.");
            if (skin && find(p.attributes, p.attributes_count, cgltf_attribute_type_joints, 1))
                part.mesh.influences = 8;
        }
        part.positions.resize(targets);
        part.normals.resize(targets);

        for (std::size_t i = 0; i < mesh.primitives_count; ++i) {
            const cgltf_primitive& p = mesh.primitives[i];
            const std::string where = std::format("{}: /meshes/{}/primitives/{}", file.name, meshIndex, i);
            const cgltf_accessor* position = find(p.attributes, p.attributes_count, cgltf_attribute_type_position, 0);
            if (p.type != cgltf_primitive_type_triangles || !position || (p.indices && p.indices->is_sparse)) {
                file.warn("A part that is not a list of triangles was left out (" + part.mesh.name + ").");
                continue;
            }
            const std::uint64_t indices = p.indices ? p.indices->count : position->count;
            totals.indices += std::min<std::uint64_t>(indices, std::uint64_t(1) << 40);
            if (auto ok = check_import_limit(file.limits, ImportLimit::DecompressedBytes, totals.indices * 4, file.name,
                                             "the model's triangle indices");
                !ok.ok())
                return ok.error();
            auto block = this->block(part, p, skin, jointsInSkin, file.world[std::size_t(node)], where);
            if (!block.ok()) return block.error();
            MeshData& data = part.mesh.data;
            const std::size_t start = data.indices.size();
            for (std::size_t k = 0; k + 2 < indices; k += 3) {
                std::array<std::uint32_t, 3> corner{};
                for (std::size_t c = 0; c < 3; ++c) {
                    const std::size_t v = p.indices ? cgltf_accessor_read_index(p.indices, k + c) : k + c;
                    if (v >= block->count)
                        return make_error(
                            std::format("{}: index {} names vertex {} of {}.", where, k + c, v, block->count),
                            "Export the character again.");
                    corner[c] = block->base + std::uint32_t(v);
                }
                if (block->mirrored) std::swap(corner[1], corner[2]);
                data.indices.insert(data.indices.end(), corner.begin(), corner.end());
            }
            if (data.indices.size() == start) continue;
            MeshSubmesh sub;
            sub.start = static_cast<decltype(sub.start)>(start);
            sub.count = static_cast<decltype(sub.count)>(data.indices.size() - start);
            data.submeshes.push_back(sub);
            part.mesh.materials.push_back(p.material ? int(p.material - file.data->materials) : -1);
        }

        // Smooth normals for the vertices the file gave none.
        MeshData& data = part.mesh.data;
        if (std::find(part.noNormal.begin(), part.noNormal.end(), 1) != part.noNormal.end()) {
            std::vector<Vec3> sum(part.noNormal.size(), Vec3{});
            for (std::size_t k = 0; k + 2 < data.indices.size(); k += 3) {
                const Vec3 a = read3(data.positions, data.indices[k]);
                const Vec3 face = cross(read3(data.positions, data.indices[k + 1]) - a,
                                        read3(data.positions, data.indices[k + 2]) - a);
                for (std::size_t c = 0; c < 3; ++c) sum[data.indices[k + c]] = sum[data.indices[k + c]] + face;
            }
            for (std::size_t v = 0; v < sum.size(); ++v)
                if (part.noNormal[v] && length(sum[v]) > 1e-20f) set3(data.normals, v, normalize(sum[v]));
        }
        if (!part.tangents) data.tangents.clear();
        if (!part.colors) data.colors.clear();
        if (!part.uv1) data.uvs1.clear();
        return part;
    }
};

// --------------------------------------------------------------------------------------------------- morph targets --

bool drives_the_same(const std::string& name, const FaceMorphMap& taken) {
    const FaceMorphMap own = resolve_face_morphs({name});
    for (std::size_t i = 0; i < own.viseme.size(); ++i)
        if (!own.viseme[i].empty() && !taken.viseme[i].empty()) return true;
    for (std::size_t i = 0; i < own.channel.size(); ++i) {
        if (!own.channel[i].empty() && !taken.channel[i].empty()) return true;
        if (!own.channelNegative[i].empty() && !taken.channelNegative[i].empty()) return true;
    }
    return false;
}

struct Morpher {
    VrmFile& file;
    const std::vector<Expression>& expressions;
    // Per mesh node (1.0) or mesh (0.x): {expression, target} -> weight, repeated binds added up.
    std::map<int, std::map<std::pair<std::size_t, int>, float>> binds;
    std::vector<std::string> bound;  // the names of the expressions that have binds
    FaceMorphMap taken;
    std::vector<std::size_t> made;  // per expression: meshes that got its target
    std::uint64_t work = 0;

    Morpher(VrmFile& f, const std::vector<Expression>& list) : file(f), expressions(list), made(list.size(), 0) {
        for (std::size_t e = 0; e < list.size(); ++e) {
            if (!list[e].binds.empty()) bound.push_back(list[e].name);
            for (const Expression::Bind& b : list[e].binds) binds[file.v1 ? b.node : b.mesh][{e, b.target}] += b.weight;
        }
        taken = resolve_face_morphs(bound);
    }

    // The targets of one mesh: the expressions bound to it, then the file's targets no expression uses.
    Result<void> apply(Part& part, int node, Geometry& geometry) {
        const cgltf_mesh& mesh = *file.data->nodes[node].mesh;
        const std::size_t meshIndex = std::size_t(&mesh - file.data->meshes);
        const std::size_t vertices = part.mesh.data.positions.size() / 3;
        const std::size_t targets = part.positions.size();
        std::vector<char> used(targets, 0);
        std::vector<MeshMorphTarget>& out = part.mesh.morphs.targets;
        std::map<std::string, int> names;
        std::size_t dropped = 0;
        const auto room = [&] {
            if (out.size() < std::size_t(kMorphMaxTargets)) return true;
            ++dropped;
            return false;
        };

        // The weight the file rests a target at: the node's own, else the mesh's.
        const cgltf_node& owner = file.data->nodes[node];
        const auto rest = [&](std::size_t t) {
            const float w = t < owner.weights_count  ? owner.weights[t]
                            : t < mesh.weights_count ? mesh.weights[t]
                                                     : 0.0f;
            return std::isfinite(w) ? std::clamp(w, 0.0f, 1.0f) : 0.0f;
        };

        if (const auto it = binds.find(file.v1 ? node : int(meshIndex)); it != binds.end()) {
            std::size_t current = expressions.size();
            for (const auto& [key, weight] : it->second) {
                const auto [expression, target] = key;
                if (std::size_t(target) >= targets) {
                    file.warn("expression '" + expressions[expression].name +
                              "' binds a morph target the mesh does not have.");
                    continue;
                }
                work += vertices;
                if (work > kMaxBindWork)
                    return make_error(file.name + ": the expressions bind the same vertices over and over.",
                                      "Export the character again with fewer binds.");
                if (expression != current) {
                    if (!room()) continue;
                    if (auto ok = geometry.budget(0, 0); !ok.ok()) return ok;
                    geometry.totals.bytes += std::uint64_t(vertices) * 24;
                    current = expression;
                    MeshMorphTarget t;
                    t.name = unique_name(expressions[expression].name, names);
                    t.positions.assign(vertices * 3, 0.0f);
                    t.normals.assign(vertices * 3, 0.0f);
                    out.push_back(std::move(t));
                    ++made[expression];
                }
                used[std::size_t(target)] = 1;
                MeshMorphTarget& t = out.back();
                const std::vector<float>& dp = part.positions[std::size_t(target)];
                const std::vector<float>& dn = part.normals[std::size_t(target)];
                for (std::size_t i = 0; i < vertices * 3; ++i) {
                    t.positions[i] += dp[i] * weight;
                    t.normals[i] += dn[i] * weight;
                }
            }
        }

        const Json& j = at(at(file.gltf, "meshes"), meshIndex);
        const Json* given = &at(at(j, "extras"), "targetNames");
        if (!given->is_array()) given = &at(at(at(at(j, "primitives"), std::size_t(0)), "extras"), "targetNames");
        for (std::size_t t = 0; t < targets; ++t) {
            if (used[t]) {
                if (rest(t) != 0.0f)
                    file.warn("Morph targets that expressions use had a weight of their own in the file, which was not "
                              "kept: the model rests without it (mesh '" +
                              part.mesh.name + "').");
                continue;
            }
            if (!room()) continue;
            std::string name = text_of(at(*given, t), 100);
            if (name.empty()) name = "target" + std::to_string(t);
            const bool clash =
                std::any_of(bound.begin(), bound.end(), [&](const std::string& e) { return iequals(e, name); }) ||
                drives_the_same(name, taken);
            if (clash) name = "raw_" + name;
            MeshMorphTarget m;
            m.name = unique_name(name, names);
            m.positions = std::move(part.positions[t]);
            m.normals = std::move(part.normals[t]);
            m.defaultWeight = rest(t);
            out.push_back(std::move(m));
        }
        if (dropped)
            file.warn(std::format("'{}' has more than {} morph targets: {} were left out.", part.mesh.name,
                                  kMorphMaxTargets, dropped));
        return {};
    }
};

Json expression_report(VrmFile& file, const std::vector<Expression>& expressions, const Morpher& morpher) {
    Json out = Json::array();
    std::vector<std::string> empty, materials, overriding;
    bool binary = false;
    for (std::size_t e = 0; e < expressions.size(); ++e) {
        const Expression& x = expressions[e];
        Json entry = Json::object({{"name", x.name}, {"binds", x.binds.size()}});
        if (x.binary) entry["binary"] = true;
        if (x.materialBinds) entry["materialBinds"] = x.materialBinds;
        out.push_back(std::move(entry));
        if (!morpher.made[e]) empty.push_back(x.name);
        if (x.materialBinds) materials.push_back(x.name);
        if (x.overrides) overriding.push_back(x.name);
        binary = binary || x.binary;
    }
    auto names = [](std::vector<std::string> list) {
        if (list.size() > 8) {
            list.resize(8);
            list.emplace_back("...");
        }
        return join(list, ", ");
    };
    if (!empty.empty()) file.warn("Expressions with no morph target have none in the model: " + names(empty) + ".");
    if (!materials.empty())
        file.warn("Expressions that change material colours or UVs keep only their morph targets: " + names(materials) +
                  ".");
    if (!overriding.empty())
        file.warn("Expressions that block or soften blinking, looking or mouth shapes (overrideBlink, overrideLookAt, "
                  "overrideMouth) do not do that here, so they mix: " +
                  names(overriding) + ".");
    if (binary) file.warn("Binary expressions were imported as ordinary morph targets: give them 0 or 1.");
    return out;
}

}  // namespace
}  // namespace fa::vrm_detail

namespace fa::assets_detail {

Result<ImportOutput> import_vrm(const ImportRequest& request) {
    if (auto ok = check_file_size(request.source, request.limits); !ok.ok()) return ok.error();
    auto bytes = read_bytes(request.source);
    if (!bytes.ok()) return bytes.error();
    return import_vrm_bytes(*bytes, request);
}

Result<ImportOutput> import_vrm_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request) {
    using namespace vrm_detail;
    VrmFile file;
    file.name = fs::path_to_utf8(request.source.filename());
    file.limits = request.limits;
    const std::string notVrm =
        "A .vrm file is a binary glTF with the VRM extension; a plain model is imported as .glb.";

    if (auto ok = gltf_check_limits(bytes.data(), bytes.size(), file.name, request.limits); !ok.ok()) return ok.error();
    cgltf_options options{};
    cgltf_data* data = nullptr;
    if (cgltf_parse(&options, bytes.data(), bytes.size(), &data) != cgltf_result_success)
        return make_error(file.name + ": not a glTF file.", notVrm);
    const std::unique_ptr<cgltf_data, decltype(&cgltf_free)> guard(data, &cgltf_free);
    file.data = data;
    auto json = parse_json(std::string_view(data->json, data->json_size), file.name);
    if (!json.ok()) return json.error();
    file.gltf = std::move(*json);
    const Json& extensions = at(file.gltf, "extensions");
    file.v1 = at(extensions, "VRMC_vrm").is_object();
    file.vrm = at(extensions, file.v1 ? "VRMC_vrm" : "VRM");
    if (!file.vrm.is_object()) return make_error(file.name + ": the file has no VRM extension.", notVrm);
    // A VRM is one file: nothing next to it is read.
    for (std::size_t i = 0; i < data->buffers_count; ++i)
        if (data->buffers[i].uri && !starts_with(data->buffers[i].uri, "data:"))
            return make_error(std::format("{}: /buffers/{}/uri: the buffer is a separate file.", file.name, i),
                              "A VRM holds everything in one file; export the character again.");
    if (auto ok = gltf_check_buffer_sizes(data, file.name); !ok.ok()) return ok.error();
    if (cgltf_load_buffers(&options, data, nullptr) != cgltf_result_success)
        return make_error(file.name + ": the file is cut short or its data cannot be read.",
                          "Export the character again.");
    if (auto ok = gltf_decode_compressed(data, file.name, request.limits); !ok.ok()) return ok.error();
    if (auto ok = gltf_check(data, file.name); !ok.ok()) return ok.error();
    if (auto ok = read_nodes(file); !ok.ok()) return ok.error();

    const std::size_t slash = request.dest.find_last_of('/');
    const std::string dir = slash == std::string::npos ? std::string() : request.dest.substr(0, slash + 1);
    std::string stem = request.dest.substr(dir.size());
    if (const std::size_t dot = stem.find_last_of('.'); dot != std::string::npos) stem.resize(dot);

    const std::size_t nodes = data->nodes_count;
    std::vector<Json> extras(nodes);
    const std::map<std::string, int> bones = read_humanoid(file);
    const Look look = read_look(file);
    tag_bones(bones, look.bones, extras);
    Springs springs = read_springs(file, extras);
    const std::vector<Expression> expressions = read_expressions(file);
    const Json firstPerson = read_first_person(file, extras);

    // One skin for the model: the joints of every skin of the file, then the bones only the rig or the springs need.
    std::vector<int> joints;
    std::vector<int> slot(nodes, -1);
    auto joint = [&](int node) {
        if (slot[std::size_t(node)] < 0) {
            slot[std::size_t(node)] = int(joints.size());
            joints.push_back(node);
        }
        return slot[std::size_t(node)];
    };
    std::vector<SkinSource> skins(data->skins_count);
    std::uint64_t skinJoints = 0, matrixBytes = 0;
    for (std::size_t s = 0; s < data->skins_count; ++s) {
        const cgltf_skin& skin = data->skins[s];
        skinJoints += skin.joints_count;
        if (auto ok = check_import_limit(request.limits, ImportLimit::Nodes, skinJoints, file.name,
                                         "the joints of all skins");
            !ok.ok())
            return ok.error();
        std::vector<float> inverse;
        // A skin without joints has nothing to read, and skins may share one huge accessor: all of them count.
        if (const cgltf_accessor* a = skin.inverse_bind_matrices; a && skin.joints_count > 0) {
            if (cgltf_num_components(a->type) != 16 || a->count < skin.joints_count || a->count > 1000000)
                return make_error(
                    std::format("{}: /skins/{}/inverseBindMatrices: not one matrix per joint.", file.name, s),
                    "Export the character again.");
            matrixBytes += std::uint64_t(a->count) * 64;
            if (auto ok = check_import_limit(request.limits, ImportLimit::DecompressedBytes, matrixBytes, file.name,
                                             "the bind matrices of all skins");
                !ok.ok())
                return ok.error();
            inverse.resize(a->count * 16);
            if (cgltf_accessor_unpack_floats(a, inverse.data(), inverse.size()) != inverse.size())
                return make_error(std::format("{}: /skins/{}/inverseBindMatrices cannot be read.", file.name, s),
                                  "Export the character again.");
        }
        for (std::size_t k = 0; k < skin.joints_count; ++k) {
            const int node = int(skin.joints[k] - data->nodes);
            const Mat4 bind = inverse.empty() ? Mat4{} : matrix_of(&inverse[k * 16]);
            const Mat4 matrix = file.world[std::size_t(node)] * bind;
            if (!usable(matrix))
                return make_error(std::format("{}: /skins/{}: joint {} has no usable bind matrix.", file.name, s, k),
                                  "Export the character again.");
            skins[s].matrices.push_back(matrix);
            skins[s].joints.push_back(joint(node));
        }
    }
    for (const auto& [name, node] : bones) joint(node);
    for (const int node : springs.nodes) joint(node);

    GltfScene scene;
    scene.nodes.resize(nodes);
    for (std::size_t i = 0; i < nodes; ++i) {
        GltfSceneNode& n = scene.nodes[i];
        const int parent = file.parents[i];
        n.name = file.nodeNames[i];
        n.parent = parent;
        n.translation = parent < 0 ? file.position(int(i)) : file.position(int(i)) - file.position(parent);
        n.extras = std::move(extras[i]);
    }

    Geometry geometry{file, {}};
    Morpher morpher(file, expressions);
    std::vector<std::string> morphNames;
    std::set<std::string> morphSeen;
    std::vector<std::vector<std::string>> meshNames;
    std::size_t vertices = 0;
    for (std::size_t i = 0; i < nodes; ++i) {
        const cgltf_node& node = data->nodes[i];
        if (!node.mesh) continue;
        const std::size_t s = node.skin ? std::size_t(node.skin - data->skins) : 0;
        auto part =
            geometry.build(int(i), node.skin ? &skins[s] : nullptr, node.skin ? data->skins[s].joints_count : 0);
        if (!part.ok()) return part.error();
        if (part->mesh.data.indices.empty()) continue;
        if (auto ok = morpher.apply(*part, int(i), geometry); !ok.ok()) return ok.error();
        meshNames.emplace_back();
        for (const MeshMorphTarget& t : part->mesh.morphs.targets) meshNames.back().push_back(t.name);
        vertices += part->mesh.data.positions.size() / 3;
        scene.nodes[i].mesh = int(scene.meshes.size());
        if (node.skin) {
            scene.nodes[i].skin = 0;
            // A skinned mesh is where its joints are, whatever its node says.
            if (file.children[i].empty() && slot[i] < 0) {
                scene.nodes[i].parent = -1;
                scene.nodes[i].translation = {};
            }
        }
        scene.meshes.push_back(std::move(part->mesh));
    }
    if (scene.meshes.empty())
        return make_error(file.name + ": the file has no triangles.", "Export the character with its meshes.");

    // The names a MorphWeights lists: the expressions first, in their order.
    for (std::size_t e = 0; e < expressions.size(); ++e)
        if (morpher.made[e] && morphSeen.insert(expressions[e].name).second) morphNames.push_back(expressions[e].name);
    for (const std::vector<std::string>& names : meshNames)
        for (const std::string& name : names)
            if (morphSeen.insert(name).second) morphNames.push_back(name);

    if (!joints.empty()) {
        GltfSceneSkin skin;
        skin.name = "Skin";
        skin.joints = joints;
        for (const int node : joints) skin.inverseBind.push_back(Mat4::translate(file.position(node) * -1.0f));
        if (!bones.empty()) skin.extras = Json::object({{"factoriaRig", Json::object({{"template", "humanoid"}})}});
        // A skin's joints hang from one node: give the separate trees of the file a common one.
        std::vector<int> top(nodes, -1);
        std::set<int> roots;
        for (const int node : joints) {
            std::vector<int> walk;
            int n = node;
            while (top[std::size_t(n)] < 0 && file.parents[std::size_t(n)] >= 0) {
                walk.push_back(n);
                n = file.parents[std::size_t(n)];
            }
            const int root = top[std::size_t(n)] >= 0 ? top[std::size_t(n)] : n;
            top[std::size_t(n)] = root;
            for (const int w : walk) top[std::size_t(w)] = root;
            roots.insert(root);
        }
        if (roots.size() > 1) {
            std::map<std::string, int> taken;
            for (const std::string& name : file.nodeNames) taken.emplace(to_lower(name), 1);
            GltfSceneNode common;
            common.name = unique_name("Root", taken);
            const int index = int(scene.nodes.size());
            scene.nodes.push_back(std::move(common));
            for (const int root : roots) scene.nodes[std::size_t(root)].parent = index;
        }
        scene.skins.push_back(std::move(skin));
    }

    const Json expressionList = expression_report(file, expressions, morpher);
    auto materials = read_materials(file, dir, stem);
    if (!materials.ok()) return materials.error();
    scene.materials = std::move(materials->materials);
    scene.images = std::move(materials->images);
    Meta meta = read_meta(file);

    if (data->animations_count)
        file.warn("The animations in the file were not carried over (a VRM does not use them).");
    if (data->cameras_count || data->lights_count) file.warn("The cameras and lights in the file were left out.");
    std::size_t constraints = 0;
    for (std::size_t i = 0; i < nodes; ++i)
        constraints += at(at(at(at(file.gltf, "nodes"), i), "extensions"), "VRMC_node_constraint").is_object() ? 1 : 0;
    if (constraints)
        file.warn(std::format("{} node constraints (roll, aim, rotation) have no equivalent here: those bones stay at "
                              "rest unless a clip moves them.",
                              constraints));

    GltfSceneOptions writeOptions;
    writeOptions.limits = request.limits;
    auto written = write_gltf_scene(scene, writeOptions);
    if (!written.ok()) return written.error();

    ImportOutput out;
    out.files.push_back({request.dest, std::move(written->bytes)});
    for (OutFile& f : materials->files) out.files.push_back(std::move(f));
    std::string thumbnail;
    if (!meta.thumbnail.empty()) {
        thumbnail = dir + stem + ".thumbnail" + meta.thumbnailExtension;
        out.files.push_back({thumbnail, std::move(meta.thumbnail)});
    }

    Json components =
        Json::object({{"Transform", Json::object()}, {"MeshRenderer", Json::object({{"mesh", request.dest}})}});
    if (!materials->assignment.empty()) components["MeshRenderer"]["materials"] = materials->assignment;
    const bool eyes = look.bones && (bones.count("leftEye") || bones.count("rightEye"));
    if (!morphNames.empty()) components["MorphWeights"] = Json::object({{"names", morphNames}});
    if (!morphNames.empty() || eyes)
        components["Face"] = Json::object(
            {{"lookYawLimit", rounded(look.yawLimit, 3)}, {"lookPitchLimit", rounded(look.pitchLimit, 3)}});
    components["Animator"] = Json::object();
    if (!springs.component.is_null()) components["SpringBones"] = springs.component;
    const std::string shownName = text_of(at(at(file.vrm, "meta"), file.v1 ? "name" : "title"), 80);
    const Json prefab = Json::object(
        {{"format", "factoria.prefab/1"},
         {"entity", Json::object({{"name", shownName.empty() ? stem : shownName}, {"components", components}})}});
    const std::string prefabPath = dir + stem + ".prefab.json";
    const std::string text = prefab.dump(2) + "\n";
    out.files.push_back({prefabPath, std::vector<std::uint8_t>(text.begin(), text.end())});

    Json humanoid = Json::object();
    for (const auto& [name, node] : bones) humanoid[name] = file.nodeNames[std::size_t(node)];
    out.details = Json::object({{"format", file.v1 ? "vrm 1.0" : "vrm 0.x"},
                                {"meshes", scene.meshes.size()},
                                {"vertices", vertices},
                                {"joints", joints.size()},
                                {"humanoidBones", std::move(humanoid)},
                                {"morphTargets", morphNames},
                                {"expressions", expressionList},
                                {"springChains", springs.chains},
                                {"colliders", springs.colliders},
                                {"toonMaterials", materials->assignment.size()},
                                {"license", meta.details},
                                {"prefab", prefabPath}});
    if (!firstPerson.empty()) out.details["firstPerson"] = firstPerson;
    if (!thumbnail.empty()) out.details["thumbnail"] = thumbnail;
    out.provenance = std::move(meta.provenance);
    out.warnings = std::move(file.warnings);
    out.warnings.insert(out.warnings.end(), written->warnings.begin(), written->warnings.end());
    out.nextSteps = default_next_steps(request.dest);
    out.nextSteps.push_back("The character with its face and spring bones: instantiate \"" + prefabPath + "\".");
    if (!bones.empty())
        out.nextSteps.push_back("Give it the clips of another humanoid: anim3d.retarget with \"to\": \"" +
                                request.dest + "\".");
    return out;
}

}  // namespace fa::assets_detail
