// The entities of a World as the Document of scene.export_usd (usd_export.h): one prim per entity in tree order, the
// model of a MeshRenderer below it, its effective materials, cameras, lights, skeletons and clips.
#include <algorithm>
#include <cmath>
#include <functional>
#include <format>
#include <tuple>
#include <utility>

#include "fa/core/fs.h"
#include "fa/core/image_float.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/scene/animation.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "usd_export.h"

namespace fa::usdx {
namespace {

inline constexpr int kMaxDepth = 512;         // prims inside prims
inline constexpr double kStepGap = 0.001;     // time codes before a key of a step channel, holding the value before
constexpr double kMaxSampledCode = 1e12;      // a cubic curve is sampled per time code this far from 0,
constexpr double kMaxSampledSpan = 100000.0;  // over at most this many time codes

double round_code(double code) { return std::round(code * 1e4) / 1e4; }

Mat4 to_matrix(const Trs& t) {
    const Quat q = normalize(t.r);
    const Vec3 x = q.rotate({1, 0, 0}) * t.s.x, y = q.rotate({0, 1, 0}) * t.s.y, z = q.rotate({0, 0, 1}) * t.s.z;
    Mat4 m;
    for (int i = 0; i < 3; ++i) {
        m.m[i] = x[i];
        m.m[4 + i] = y[i];
        m.m[8 + i] = z[i];
        m.m[12 + i] = t.t[i];
    }
    return m;
}

// Translation, rotation and scale of a matrix without shear (a mirrored one gets a negative x scale).
Trs decompose(const Mat4& m) {
    Trs out;
    out.t = {m.m[12], m.m[13], m.m[14]};
    Vec3 axis[3];
    for (int i = 0; i < 3; ++i) axis[i] = {m.m[i * 4], m.m[i * 4 + 1], m.m[i * 4 + 2]};
    for (int i = 0; i < 3; ++i) {
        const float l = std::sqrt(dot(axis[i], axis[i]));
        out.s[i] = l;
        axis[i] =
            l > 1e-8f ? axis[i] * (1.0f / l) : Vec3{i == 0 ? 1.0f : 0.0f, i == 1 ? 1.0f : 0.0f, i == 2 ? 1.0f : 0.0f};
    }
    if (dot(cross(axis[0], axis[1]), axis[2]) < 0) {
        out.s.x = -out.s.x;
        axis[0] = axis[0] * -1.0f;
    }
    // Rotation matrix (columns = axes) to quaternion, from the largest of the four squares.
    const float m00 = axis[0].x, m10 = axis[0].y, m20 = axis[0].z;
    const float m01 = axis[1].x, m11 = axis[1].y, m21 = axis[1].z;
    const float m02 = axis[2].x, m12 = axis[2].y, m22 = axis[2].z;
    const float trace = m00 + m11 + m22;
    Quat q;
    if (trace > 0) {
        const float s = std::sqrt(trace + 1.0f) * 2.0f;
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
    out.r = normalize(q);
    return out;
}

// Keeps a sampled rotation on the same side as the one before, so that a reader that interpolates takes the short way.
void follow(Quat& next, const Quat& before) {
    if (dot(next, before) < 0) next = {-next.x, -next.y, -next.z, -next.w};
}

void add_times(std::set<double>& codes, const AnimChannel& c) {
    if (c.times.empty()) return;
    double before = 0;
    for (std::size_t i = 0; i < c.times.size(); ++i) {
        const double code = round_code(double(c.times[i]) * kTimeCodesPerSecond);
        if (i > 0 && c.interp == AnimInterp::Step && code - kStepGap > before)
            codes.insert(round_code(code - kStepGap));
        codes.insert(code);
        before = code;
    }
    if (c.interp == AnimInterp::CubicSpline) {  // the curve between two keys, one sample per time code
        // Counted with an integer: near 2^53 `t + 1` is `t` again, and a loop over doubles would never end.
        const double first = std::ceil(double(c.times.front()) * kTimeCodesPerSecond);
        const double last = std::floor(double(c.times.back()) * kTimeCodesPerSecond);
        if (std::fabs(first) <= kMaxSampledCode && std::fabs(last) <= kMaxSampledCode && last >= first)
            for (int i = 0, n = int(std::min(last - first, kMaxSampledSpan)); i <= n; ++i)
                codes.insert(first + double(i));
    }
}

// Target `target` of a Weights channel at `time` seconds.
float weight_at(const AnimChannel& c, int target, float time) {
    const std::size_t keys = c.times.size(), width = std::size_t(c.width);
    const bool cubic = c.interp == AnimInterp::CubicSpline;
    const std::size_t stride = width * (cubic ? 3 : 1);
    if (keys == 0 || target < 0 || std::size_t(target) >= width || c.values.size() < keys * stride) return 0;
    auto value = [&](std::size_t key, std::size_t part) {
        return c.values[key * stride + part * width + std::size_t(target)];
    };
    const std::size_t mid = cubic ? 1 : 0;
    if (time <= c.times.front()) return value(0, mid);
    if (time >= c.times.back()) return value(keys - 1, mid);
    const std::size_t next = std::size_t(std::upper_bound(c.times.begin(), c.times.end(), time) - c.times.begin());
    const std::size_t k = next - 1;
    const float span = c.times[next] - c.times[k];
    if (c.interp == AnimInterp::Step || span <= 0) return value(k, mid);
    const float u = (time - c.times[k]) / span;
    if (!cubic) return value(k, 0) + (value(next, 0) - value(k, 0)) * u;
    const float u2 = u * u, u3 = u2 * u;
    return (2 * u3 - 3 * u2 + 1) * value(k, 1) + (u3 - 2 * u2 + u) * span * value(k, 2) +
           (-2 * u3 + 3 * u2) * value(next, 1) + (u3 - u2) * span * value(next, 0);
}

struct Names {
    std::set<std::string> used;
    std::string take(const std::string& name, const char* fallback) {
        const std::string base = identifier(name, fallback);
        std::string out = base;
        for (int i = 2; !used.insert(out).second; ++i) out = std::format("{}_{}", base, i);
        return out;
    }
};

Prim named(PrimKind kind, Names& names, const std::string& name, const char* fallback) {
    Prim p;
    p.kind = kind;
    p.name = names.take(name, fallback);
    if (p.name != name && !name.empty()) p.displayName = name;
    return p;
}

// The morph targets of the meshes that play from one SkelAnimation, by name.
struct Shapes {
    struct Source {
        int node, target;
        float fallback;
    };
    std::vector<std::string> names;
    std::vector<Source> sources;
};

struct Builder {
    const World& world;
    const BuildOptions& options;
    std::set<std::string>& sources;
    Document doc;
    std::map<std::string, std::shared_ptr<const Model>> models;
    std::map<std::string, int> imageAt, materialAt;
    std::set<std::string> imageNames;
    Names materialNames;
    std::map<std::string, std::size_t> components;
    std::size_t vertices = 0, prims = 0, poses = 0;

    void note(const std::string& text) {
        if (std::find(doc.notExpressed.begin(), doc.notExpressed.end(), text) == doc.notExpressed.end())
            doc.notExpressed.push_back(text);
    }

    Error too_large(const char* what, std::size_t limit) const {
        return make_error(std::format("the export has more than {} {}", limit, what),
                          "Export less at a time: a prefab (`path`), or split the scene.");
    }

    // ---- pictures and materials ------------------------------------------------------------------------------------

    int add_image(const std::string& key, const std::string& stem, const std::vector<std::uint8_t>& bytes) {
        if (const auto it = imageAt.find(key); it != imageAt.end()) return it->second;
        const char* extension = !bytes.empty() && bytes[0] == 0xff ? ".jpg" : ".png";
        const std::string base = identifier(stem, "texture");
        std::string file = base;
        for (int i = 2; !imageNames.insert(to_lower(file)).second; ++i) file = std::format("{}_{}", base, i);
        doc.images.push_back({file + extension, bytes});
        return imageAt[key] = int(doc.images.size()) - 1;
    }

    // A MeshRenderer.texture or normalMap: a project file.
    int project_image(const std::string& path) {
        if (const auto it = imageAt.find(path); it != imageAt.end()) return it->second;
        auto bytes = fs::read_bytes(path);
        if (!bytes || !to_png_or_jpeg(*bytes, options.limits)) {
            note(std::format("The texture '{}' cannot be read as a picture, so it is left out.", path));
            return -1;
        }
        sources.insert(path);
        return add_image(path, fs::stem(path), *bytes);
    }

    int model_image(const Model& model, int index) {
        if (index < 0 || std::size_t(index) >= model.images.size()) return -1;
        const ModelImage& i = model.images[std::size_t(index)];
        if (i.key.find('#') == std::string::npos) sources.insert(i.key);
        return add_image(i.key, i.stem, i.bytes);
    }

    // What the renderer draws this part of this entity with (engine/render: part_base_color and the uniforms).
    int add_material(const Model& model, int index, const MeshRenderer& mr) {
        static const ModelMaterial kNone;
        const bool has = index >= 0 && std::size_t(index) < model.materials.size();
        const ModelMaterial& part = has ? model.materials[std::size_t(index)] : kNone;
        Material m;
        auto linear = [](float v) { return srgb_to_linear(v); };
        std::array<float, 4> base = part.baseColor;
        if (!part.name.empty() && mr.materialColors.is_object()) {
            const auto it = mr.materialColors.find(part.name);
            if (it != mr.materialColors.end() && it->is_array() && it->size() >= 3 && it->size() <= 4 &&
                std::all_of(it->begin(), it->end(), [](const Json& v) { return v.is_number(); })) {
                base = {1, 1, 1, 1};
                for (std::size_t c = 0; c < it->size(); ++c)
                    base[c] = float(std::clamp((*it)[c].get<double>(), 0.0, 1.0));
                for (std::size_t c = 0; c < 3; ++c) base[c] = linear(base[c]);
            }
        }
        const float color[3] = {mr.color.r, mr.color.g, mr.color.b}, tint[3] = {mr.tint.r, mr.tint.g, mr.tint.b};
        for (std::size_t c = 0; c < 3; ++c) m.baseColor[c] = base[c] * linear(color[c]) * linear(tint[c]);
        m.baseColor[3] = std::clamp(base[3] * mr.color.a, 0.0f, 1.0f);
        m.metallic = part.hasPbr ? part.metallic : mr.metallic;
        m.roughness = part.hasPbr ? part.roughness : mr.roughness;
        m.alphaMode = part.alphaMode;
        m.alphaCutoff = part.alphaCutoff;
        if (m.alphaMode == 0 && m.baseColor[3] < 1.0f) m.alphaMode = 2;

        m.base = !mr.texture.empty() ? project_image(mr.texture) : model_image(model, part.base);
        m.metalRough = model_image(model, part.metalRough);
        m.occlusion = model_image(model, part.occlusion);
        if (m.occlusion >= 0 && part.occlusionStrength != 1.0f) note("Occlusion strength is not written.");
        if (!mr.normalMap.empty()) {
            m.normal = project_image(mr.normalMap);
            m.normalScale = mr.normalScale;
        } else {
            m.normal = model_image(model, part.normal);
            m.normalScale = part.normalScale;
        }

        const float strength = std::clamp(mr.emissiveStrength, 0.0f, 1000.0f);
        const float flat[3] = {linear(mr.emissive.r), linear(mr.emissive.g), linear(mr.emissive.b)};
        m.emissiveMap = model_image(model, part.emissiveMap);
        for (std::size_t c = 0; c < 3; ++c) m.emissive[c] = part.emissive[c] * strength;
        if (m.emissiveMap < 0)
            for (std::size_t c = 0; c < 3; ++c) m.emissive[c] += flat[c] * strength;
        else if (flat[0] > 0 || flat[1] > 0 || flat[2] > 0)
            note("MeshRenderer.emissive over an emissive texture of the model is not written.");

        const bool coat = part.clearcoat > 0;
        m.clearcoat = coat ? part.clearcoat : mr.clearcoat;
        m.clearcoatRoughness = coat ? part.clearcoatRoughness : mr.clearcoatRoughness;
        m.ior = part.ior != 1.5f ? part.ior : mr.ior;
        m.uvScale = {mr.uvScale.x, mr.uvScale.y};

        if (mr.unlit) note("MeshRenderer.unlit is not written: the material is lit.");
        if (!mr.material.empty())
            note(std::format("The custom material '{}' (a shader) is not written: the standard values are.",
                             mr.material));
        if (mr.sheenColor.r > 0 || mr.sheenColor.g > 0 || mr.sheenColor.b > 0) note("Sheen is not written.");
        if (mr.anisotropy != 0) note("Anisotropy is not written.");
        if (mr.transmission > 0) note("Transmission is not written.");
        if (mr.subsurface > 0) note("Subsurface scattering is not written.");
        if (mr.hair > 0) note("Hair shading is not written.");
        if (mr.specular != 1.0f) note("MeshRenderer.specular is not written.");
        for (const std::string& u : part.unsupported) note(std::format("The model's {} is not written.", u));

        const std::string key = std::format(
            "{}|{},{},{},{}|{},{},{}|{},{}|{},{}|{},{},{}|{}|{},{},{},{},{}|{},{}", part.name, m.baseColor[0],
            m.baseColor[1], m.baseColor[2], m.baseColor[3], m.emissive[0], m.emissive[1], m.emissive[2], m.metallic,
            m.roughness, m.alphaMode, m.alphaCutoff, m.clearcoat, m.clearcoatRoughness, m.ior, m.normalScale, m.base,
            m.metalRough, m.normal, m.occlusion, m.emissiveMap, m.uvScale[0], m.uvScale[1]);
        if (const auto it = materialAt.find(key); it != materialAt.end()) return it->second;
        m.name = materialNames.take(part.name, "material");
        doc.materials.push_back(std::move(m));
        return materialAt[key] = int(doc.materials.size()) - 1;
    }

    // ---- meshes --------------------------------------------------------------------------------------------------

    // The primitives of `group` as one mesh with a subset per material.
    Result<int> build_mesh(const Model& model, const ModelMesh& from, const std::vector<std::size_t>& group,
                           const MeshRenderer& mr) {
        Mesh out;
        bool uvs = false, uvs1 = false, colors = false;
        std::size_t shapes = 0, total = 0;
        for (const std::size_t i : group) {
            const Primitive& p = from.primitives[i];
            uvs = uvs || !p.geometry.uvs.empty();
            uvs1 = uvs1 || !p.geometry.uvs1.empty();
            colors = colors || !p.geometry.colors.empty();
            shapes = std::max(shapes, p.shapes.size());
            total += p.geometry.positions.size() / 3;
        }
        vertices += total * (1 + shapes);
        if (vertices > kMaxVertices) return too_large("vertices (blend shape offsets count too)", kMaxVertices);
        out.shapes.resize(shapes);
        auto append = [](std::vector<float>& to, const std::vector<float>& part, std::size_t count, float fill) {
            if (part.size() == count)
                to.insert(to.end(), part.begin(), part.end());
            else
                to.insert(to.end(), count, fill);
        };
        for (const std::size_t i : group) {
            const Primitive& p = from.primitives[i];
            const std::size_t count = p.geometry.positions.size() / 3;
            const std::uint32_t base = std::uint32_t(out.geometry.positions.size() / 3);
            append(out.geometry.positions, p.geometry.positions, count * 3, 0);
            append(out.geometry.normals, p.geometry.normals, count * 3, 0);
            if (uvs) append(out.geometry.uvs, p.geometry.uvs, count * 2, 0);
            if (uvs1) append(out.geometry.uvs1, p.geometry.uvs1, count * 2, 0);
            if (colors) append(out.geometry.colors, p.geometry.colors, count * 4, 1);
            const std::uint32_t start = std::uint32_t(out.geometry.indices.size() / 3);
            for (const std::uint32_t v : p.geometry.indices) out.geometry.indices.push_back(v + base);
            const std::uint32_t triangles = std::uint32_t(p.geometry.indices.size() / 3);
            const int used = add_material(model, p.material, mr);
            if (!out.subsets.empty() && out.subsets.back().material == used)
                out.subsets.back().count += triangles;
            else
                out.subsets.push_back({start, triangles, used});
            for (std::size_t s = 0; s < shapes; ++s) {
                BlendShape& to = out.shapes[s];
                if (s < p.shapes.size() && to.name.empty()) to.name = p.shapes[s].name;
                static const std::vector<float> kNone;
                append(to.positions, s < p.shapes.size() ? p.shapes[s].positions : kNone, count * 3, 0);
                append(to.normals, s < p.shapes.size() ? p.shapes[s].normals : kNone, count * 3, 0);
            }
            if (p.material >= 0 && std::size_t(p.material) < model.materials.size())
                out.doubleSided = out.doubleSided || model.materials[std::size_t(p.material)].doubleSided;
            if (p.influences > 0) {
                out.influences = p.influences;
                out.joints.insert(out.joints.end(), p.joints.begin(), p.joints.end());
                out.weights.insert(out.weights.end(), p.weights.begin(), p.weights.end());
            }
        }
        doc.meshes.push_back(std::move(out));
        return int(doc.meshes.size()) - 1;
    }

    // The primitives of a mesh that can be one USD Mesh: the same sidedness, all skinned or none.
    static std::vector<std::vector<std::size_t>> groups(const Model& model, const ModelMesh& mesh) {
        std::map<std::pair<bool, int>, std::size_t> at;
        std::vector<std::vector<std::size_t>> out;
        for (std::size_t i = 0; i < mesh.primitives.size(); ++i) {
            const Primitive& p = mesh.primitives[i];
            const bool two = p.material >= 0 && std::size_t(p.material) < model.materials.size() &&
                             model.materials[std::size_t(p.material)].doubleSided;
            const auto [it, added] = at.try_emplace({two, p.influences}, out.size());
            if (added) out.emplace_back();
            out[it->second].push_back(i);
        }
        return out;
    }

    // The names in `shapes` of the blend shapes of the mesh on `node`, added as needed.
    static std::vector<std::string> add_shapes(Shapes& shapes, const Model& model, int node,
                                               const std::vector<std::string>& targets) {
        const ModelMesh& mesh = model.meshes[std::size_t(model.nodes[std::size_t(node)].mesh)];
        std::vector<std::string> out;
        for (std::size_t t = 0; t < targets.size(); ++t) {
            const float fallback = t < mesh.shapeWeights.size() ? mesh.shapeWeights[t] : 0.0f;
            // Two meshes share a name only when nothing ever tells them apart.
            auto same = [&](const Shapes::Source& s) {
                if (s.node == node) return s.target == int(t);
                if (s.fallback != fallback) return false;
                for (const AnimClip& clip : model.clips) {
                    const AnimChannel *a = nullptr, *b = nullptr;
                    for (const AnimChannel& c : clip.channels) {
                        if (c.path != AnimPath::Weights) continue;
                        if (c.node == s.node) a = &c;
                        if (c.node == node) b = &c;
                    }
                    if (!a != !b) return false;
                    if (a && (a->times != b->times || a->values != b->values || s.target != int(t))) return false;
                }
                return true;
            };
            const std::string base = identifier(targets[t], "shape");
            std::string name = base;
            for (int i = 2;; ++i) {
                const auto it = std::find(shapes.names.begin(), shapes.names.end(), name);
                if (it == shapes.names.end()) {
                    shapes.names.push_back(name);
                    shapes.sources.push_back({node, int(t), fallback});
                    break;
                }
                if (same(shapes.sources[std::size_t(it - shapes.names.begin())]) &&
                    std::find(out.begin(), out.end(), name) == out.end())
                    break;
                name = std::format("{}_{}", base, i);
            }
            out.push_back(name);
        }
        return out;
    }

    // ---- skeletons and clips ---------------------------------------------------------------------------------------

    struct Rig {
        std::vector<int> nodes;   // the joints' nodes, parents first
        std::vector<int> parent;  // index into `nodes`, -1 = none
        std::vector<int> place;   // glTF joint index -> index into `nodes`
    };

    static Rig rig_of(const Model& model, const ModelSkin& skin) {
        std::vector<char> joint(model.nodes.size(), 0);
        for (const int n : skin.joints)
            if (n >= 0 && std::size_t(n) < model.nodes.size()) joint[std::size_t(n)] = 1;
        auto above = [&](int n) {
            std::size_t steps = 0;
            for (n = model.nodes[std::size_t(n)].parent; n >= 0 && steps++ < model.nodes.size();
                 n = model.nodes[std::size_t(n)].parent)
                if (joint[std::size_t(n)]) return n;
            return -1;
        };
        std::vector<std::pair<int, int>> order;  // (depth among joints, glTF joint index)
        for (std::size_t j = 0; j < skin.joints.size(); ++j) {
            int depth = 0;
            const int n = skin.joints[j];
            if (n >= 0 && std::size_t(n) < model.nodes.size())
                for (int a = above(n); a >= 0 && depth <= int(skin.joints.size()); a = above(a)) ++depth;
            order.push_back({depth, int(j)});
        }
        std::sort(order.begin(), order.end());
        Rig rig;
        rig.place.assign(skin.joints.size(), 0);
        std::map<int, int> at;  // node -> index into rig.nodes
        for (const auto& [depth, j] : order) {
            const int n = skin.joints[std::size_t(j)];
            rig.place[std::size_t(j)] = int(rig.nodes.size());
            const bool valid = n >= 0 && std::size_t(n) < model.nodes.size();
            const int a = valid ? above(n) : -1;
            rig.parent.push_back(a >= 0 && at.contains(a) ? at[a] : -1);
            if (valid) at.emplace(n, int(rig.nodes.size()));
            rig.nodes.push_back(valid ? n : -1);
        }
        return rig;
    }

    // Local joint transforms for the local node transforms `locals`.
    static std::vector<Trs> joint_locals(const Model& model, const Rig& rig, const std::vector<Trs>& locals) {
        std::vector<Mat4> worlds(model.nodes.size());
        std::vector<char> done(model.nodes.size(), 0);
        std::vector<int> chain;
        auto world_of = [&](int node) {
            chain.clear();
            for (int n = node; n >= 0 && !done[std::size_t(n)] && chain.size() <= model.nodes.size();
                 n = model.nodes[std::size_t(n)].parent)
                chain.push_back(n);
            for (auto it = chain.rbegin(); it != chain.rend(); ++it) {
                const std::size_t n = std::size_t(*it);
                const int up = model.nodes[n].parent;
                worlds[n] = up >= 0 ? worlds[std::size_t(up)] * to_matrix(locals[n]) : to_matrix(locals[n]);
                done[n] = 1;
            }
            return worlds[std::size_t(node)];
        };
        std::vector<Trs> out;
        out.reserve(rig.nodes.size());
        for (std::size_t j = 0; j < rig.nodes.size(); ++j) {
            const int n = rig.nodes[j];
            if (n < 0) {
                out.push_back({});
                continue;
            }
            const int up = rig.parent[j] >= 0 ? rig.nodes[std::size_t(rig.parent[j])] : -1;
            if (model.nodes[std::size_t(n)].parent == up)
                out.push_back(locals[std::size_t(n)]);
            else
                out.push_back(decompose(up >= 0 ? world_of(up).inverse() * world_of(n) : world_of(n)));
        }
        return out;
    }

    static std::vector<Trs> rest_locals(const Model& model) {
        std::vector<Trs> out;
        for (const ModelNode& n : model.nodes) out.push_back(n.local);
        return out;
    }

    static std::vector<Trs> pose_locals(const SkeletonAsset& asset, const AnimClip& clip, float time) {
        Pose pose = rest_pose(asset);
        sample_clip(asset, clip, time, pose);
        std::vector<Trs> out;
        for (std::size_t n = 0; n < asset.nodes.size(); ++n)
            out.push_back({pose.translation[n], pose.rotation[n], pose.scale[n]});
        return out;
    }

    static SkeletonAsset asset_of(const Model& model) {
        SkeletonAsset asset;
        for (const ModelNode& n : model.nodes) {
            SkelNode node;
            node.name = n.name;
            node.parent = n.parent;
            node.translation = n.local.t;
            node.rotation = n.local.r;
            node.scale = n.local.s;
            asset.nodes.push_back(std::move(node));
        }
        // Parents before children, whatever order the file has them in.
        std::vector<char> placed(model.nodes.size(), 0);
        std::vector<int> chain;
        for (std::size_t n = 0; n < model.nodes.size(); ++n) {
            chain.clear();
            for (int at = int(n); at >= 0 && !placed[std::size_t(at)] && chain.size() <= model.nodes.size();
                 at = model.nodes[std::size_t(at)].parent)
                chain.push_back(at);
            for (auto it = chain.rbegin(); it != chain.rend(); ++it) {
                placed[std::size_t(*it)] = 1;
                asset.order.push_back(*it);
            }
        }
        return asset;
    }

    // The SkelAnimation of one clip for a rig (nullptr: blend shapes only) and its shapes; -1 when the clip moves
    // neither. `clip` = nullptr writes the default weights of the shapes.
    Result<int> add_animation(const Model& model, const SkeletonAsset& asset, const Rig* rig,
                              const std::vector<std::string>& jointPaths, const Shapes& shapes, const AnimClip* clip) {
        Animation out;
        out.shapes = shapes.names;
        std::set<double> codes;
        std::vector<const AnimChannel*> tracks(shapes.names.size(), nullptr);
        bool moves = false;
        if (clip) {
            std::vector<char> matters(model.nodes.size(), 0);
            if (rig)
                for (const int joint : rig->nodes)
                    for (int n = joint; n >= 0 && !matters[std::size_t(n)]; n = model.nodes[std::size_t(n)].parent)
                        matters[std::size_t(n)] = 1;
            for (const AnimChannel& c : clip->channels) {
                if (c.node < 0 || std::size_t(c.node) >= model.nodes.size()) continue;
                if (c.path == AnimPath::Weights) {
                    for (std::size_t s = 0; s < shapes.sources.size(); ++s)
                        if (shapes.sources[s].node == c.node) {
                            tracks[s] = &c;
                            add_times(codes, c);
                        }
                } else if (matters[std::size_t(c.node)]) {
                    moves = true;
                    add_times(codes, c);
                }
            }
            if (codes.empty()) return -1;
            codes.insert(0.0);
            codes.insert(round_code(double(clip->duration) * kTimeCodesPerSecond));
        }
        if (rig && moves) {
            out.joints = jointPaths;
            poses += codes.size() * std::max<std::size_t>(1, model.nodes.size());
        }
        poses += codes.size() * shapes.names.size();
        if (poses > kMaxPoseSamples) return too_large("joint and node samples", kMaxPoseSamples);
        out.times.assign(codes.begin(), codes.end());
        for (const double code : out.times) {
            const float time = float(code / kTimeCodesPerSecond);
            if (!out.joints.empty()) {
                std::vector<Trs> pose = joint_locals(model, *rig, pose_locals(asset, *clip, time));
                if (!out.poses.empty())
                    for (std::size_t j = 0; j < pose.size(); ++j) follow(pose[j].r, out.poses.back()[j].r);
                out.poses.push_back(std::move(pose));
            }
            if (!out.shapes.empty()) {
                std::vector<float> row;
                for (std::size_t s = 0; s < shapes.sources.size(); ++s)
                    row.push_back(tracks[s] ? weight_at(*tracks[s], shapes.sources[s].target, time)
                                            : shapes.sources[s].fallback);
                out.weights.push_back(std::move(row));
            }
        }
        if (!clip && !out.shapes.empty()) {
            std::vector<float> row;
            for (const Shapes::Source& s : shapes.sources) row.push_back(s.fallback);
            out.weights.push_back(std::move(row));
        }
        if (!out.times.empty()) doc.endTime = std::max(doc.endTime, out.times.back());
        doc.animations.push_back(std::move(out));
        return int(doc.animations.size()) - 1;
    }

    // Writes the SkelAnimation prims of every clip below `into`; returns the path of the one that plays ("" = none).
    Result<std::string> add_animations(const Model& model, const SkeletonAsset& asset, const Rig* rig,
                                       const std::vector<std::string>& jointPaths, const Shapes& shapes, int bound,
                                       std::vector<Prim>& into, Names& names, const std::string& path) {
        std::string playing;
        auto add = [&](int index, const std::string& name, bool plays) {
            Prim p = named(PrimKind::SkelAnimation, names, name, "Animation");
            p.index = index;
            if (plays) playing = path + "/" + p.name;
            into.push_back(std::move(p));
        };
        for (std::size_t c = 0; c < model.clips.size(); ++c) {
            auto made = add_animation(model, asset, rig, jointPaths, shapes, &model.clips[c]);
            if (!made.ok()) return made.error();
            if (*made >= 0) add(*made, model.clips[c].name, int(c) == bound);
        }
        const bool defaults = std::any_of(shapes.sources.begin(), shapes.sources.end(),
                                          [](const Shapes::Source& s) { return s.fallback != 0; });
        if (playing.empty() && defaults) {
            auto made = add_animation(model, asset, rig, jointPaths, shapes, nullptr);
            if (!made.ok()) return made.error();
            add(*made, "Defaults", true);
        }
        return playing;
    }

    // ---- models ----------------------------------------------------------------------------------------------------

    // The prims of a model, to go below an entity's prim at `path`.
    Result<std::vector<Prim>> model_prims(const Model& model, const MeshRenderer& mr, const std::string& clipName,
                                          Names& names, const std::string& path) {
        int bound = model.clips.empty() ? -1 : 0;
        for (std::size_t c = 0; c < model.clips.size(); ++c)
            if (model.clips[c].name == clipName) bound = int(c);
        std::vector<int> skinned;  // nodes
        bool morphed = false;
        for (std::size_t n = 0; n < model.nodes.size(); ++n) {
            const ModelNode& candidate = model.nodes[n];
            if (candidate.mesh < 0) continue;
            if (candidate.skin >= 0) skinned.push_back(int(n));
            for (const Primitive& p : model.meshes[std::size_t(candidate.mesh)].primitives)
                morphed = morphed || !p.shapes.empty();
        }
        const bool rigged = !skinned.empty() || morphed;

        Prim root;
        Names own;
        Names* at = &names;
        std::string base = path;
        if (rigged) {
            root = named(PrimKind::SkelRoot, names, "Model", "Model");
            base += "/" + root.name;
            at = &own;
        }
        std::vector<Prim> out;

        // Which nodes are written as prims: with skins, only those that lead to a mesh that is not skinned (the joints
        // live in the Skeleton).
        std::vector<char> written(model.nodes.size(), skinned.empty() ? 1 : 0);
        std::vector<std::vector<int>> children(model.nodes.size());
        std::vector<int> tops;
        for (std::size_t n = 0; n < model.nodes.size(); ++n) {
            const int up = model.nodes[n].parent;
            (up >= 0 ? children[std::size_t(up)] : tops).push_back(int(n));
            if (model.nodes[n].mesh >= 0 && model.nodes[n].skin < 0)
                for (int w = int(n); w >= 0 && !written[std::size_t(w)]; w = model.nodes[std::size_t(w)].parent)
                    written[std::size_t(w)] = 1;
        }

        const SkeletonAsset asset = asset_of(model);
        // Node animation: the transforms of the clip that plays.
        std::vector<std::set<double>> nodeTimes(model.nodes.size());
        if (bound >= 0)
            for (const AnimChannel& c : model.clips[std::size_t(bound)].channels)
                if (c.path != AnimPath::Weights && c.node >= 0 && std::size_t(c.node) < model.nodes.size() &&
                    written[std::size_t(c.node)])
                    add_times(nodeTimes[std::size_t(c.node)], c);
        std::set<double> allTimes;
        for (const auto& t : nodeTimes) allTimes.insert(t.begin(), t.end());
        std::map<double, std::vector<Trs>> nodePoses;
        if (!allTimes.empty()) {
            allTimes.insert(0.0);
            poses += allTimes.size() * model.nodes.size();
            if (poses > kMaxPoseSamples) return too_large("joint and node samples", kMaxPoseSamples);
            for (const double code : allTimes)
                nodePoses[code] =
                    pose_locals(asset, model.clips[std::size_t(bound)], float(code / kTimeCodesPerSecond));
            doc.endTime = std::max(doc.endTime, *allTimes.rbegin());
        }

        Shapes loose;  // blend shapes of meshes without a skin
        std::vector<std::pair<std::size_t, std::vector<std::string>>> looseMeshes;  // (doc mesh, its shape names)
        auto shape_names = [](const Mesh& m) {
            std::vector<std::string> out_;
            for (const BlendShape& s : m.shapes) out_.push_back(s.name);
            return out_;
        };

        // Unskinned nodes, as the glTF tree.
        std::function<Result<void>(int, std::vector<Prim>&, Names&, int)> walk =
            [&](int n, std::vector<Prim>& into, Names& siblings, int depth) -> Result<void> {
            if (!written[std::size_t(n)]) return {};
            if (depth > kMaxDepth) return too_large("levels of nodes inside nodes", kMaxDepth);
            if (++prims > kMaxPrims) return too_large("prims", kMaxPrims);
            const ModelNode& from = model.nodes[std::size_t(n)];
            Prim p = named(PrimKind::Xform, siblings, from.name, "node");
            const Trs& local = from.local;
            const bool identity = local.t == Vec3{0, 0, 0} && local.s == Vec3{1, 1, 1} && local.r.x == 0 &&
                                  local.r.y == 0 && local.r.z == 0 && local.r.w == 1;
            if (!identity) p.local = local;
            if (!nodeTimes[std::size_t(n)].empty()) {
                std::set<double> times = nodeTimes[std::size_t(n)];
                times.insert(0.0);
                for (const double code : times) {
                    Trs sample = nodePoses[code][std::size_t(n)];
                    if (!p.samples.empty()) follow(sample.r, p.samples.back().r);
                    p.times.push_back(code);
                    p.samples.push_back(sample);
                }
                p.local = local;
            }
            Names inside;
            const bool mesh_ = from.mesh >= 0 && from.skin < 0;
            if (mesh_) {
                const ModelMesh& m = model.meshes[std::size_t(from.mesh)];
                const auto parts = groups(model, m);
                const bool alone =
                    parts.size() == 1 && std::none_of(children[std::size_t(n)].begin(), children[std::size_t(n)].end(),
                                                      [&](int c) { return written[std::size_t(c)] != 0; });
                for (const auto& group : parts) {
                    auto made = build_mesh(model, m, group, mr);
                    if (!made.ok()) return made.error();
                    if (!doc.meshes[std::size_t(*made)].shapes.empty()) {
                        const auto names_ = add_shapes(loose, model, n, shape_names(doc.meshes[std::size_t(*made)]));
                        looseMeshes.push_back({std::size_t(*made), names_});
                    }
                    if (alone) {
                        p.kind = PrimKind::Mesh;
                        p.index = *made;
                    } else {
                        Prim child = named(PrimKind::Mesh, inside, m.name, "Mesh");
                        child.index = *made;
                        p.children.push_back(std::move(child));
                    }
                }
            }
            for (const int c : children[std::size_t(n)])
                if (auto r = walk(c, p.children, inside, depth + 1); !r.ok()) return r;
            into.push_back(std::move(p));
            return {};
        };
        for (const int n : tops)
            if (auto r = walk(n, out, *at, 0); !r.ok()) return r.error();

        // Skins: a Skeleton and its clips, and the meshes bound to it.
        for (std::size_t s = 0; s < model.skins.size(); ++s) {
            std::vector<int> users;
            for (const int n : skinned)
                if (model.nodes[std::size_t(n)].skin == int(s)) users.push_back(n);
            if (users.empty()) continue;
            const ModelSkin& skin = model.skins[s];
            const Rig rig = rig_of(model, skin);
            Skeleton skeleton;
            std::vector<Names> below(rig.nodes.size());
            Names tops_;
            for (std::size_t j = 0; j < rig.nodes.size(); ++j) {
                const int up = rig.parent[j];
                const std::string own_ = rig.nodes[j] >= 0 ? model.nodes[std::size_t(rig.nodes[j])].name : "";
                const std::string name = (up >= 0 ? below[std::size_t(up)] : tops_).take(own_, "joint");
                skeleton.joints.push_back(up >= 0 ? skeleton.joints[std::size_t(up)] + "/" + name : name);
            }
            skeleton.bind.resize(rig.nodes.size());
            for (std::size_t j = 0; j < skin.joints.size(); ++j)
                skeleton.bind[std::size_t(rig.place[j])] =
                    j < skin.inverseBind.size() ? skin.inverseBind[j].inverse() : Mat4{};
            skeleton.rest = joint_locals(model, rig, rest_locals(model));

            Shapes shapes;
            std::vector<std::size_t> bound_;  // the doc meshes of this skin
            std::vector<Prim> meshes;
            for (const int n : users) {
                const ModelNode& from = model.nodes[std::size_t(n)];
                const ModelMesh& m = model.meshes[std::size_t(from.mesh)];
                for (const auto& group : groups(model, m)) {
                    if (++prims > kMaxPrims) return too_large("prims", kMaxPrims);
                    auto made = build_mesh(model, m, group, mr);
                    if (!made.ok()) return made.error();
                    Mesh& built = doc.meshes[std::size_t(*made)];
                    for (std::uint32_t& joint : built.joints)
                        joint = joint < rig.place.size() ? std::uint32_t(rig.place[joint]) : 0u;
                    const auto names_ = add_shapes(shapes, model, n, shape_names(built));
                    for (std::size_t i = 0; i < names_.size(); ++i) built.shapes[i].name = names_[i];
                    bound_.push_back(std::size_t(*made));
                    Prim child = named(PrimKind::Mesh, *at, from.name, "Mesh");
                    child.index = *made;
                    meshes.push_back(std::move(child));
                }
            }
            Prim prim = named(PrimKind::Skeleton, *at, skin.name, "Skeleton");
            prim.index = int(doc.skeletons.size());
            const std::string skeletonPath = base + "/" + prim.name;
            out.push_back(std::move(prim));
            auto playing = add_animations(model, asset, &rig, skeleton.joints, shapes, bound, out, *at, base);
            if (!playing.ok()) return playing.error();
            skeleton.animation = *playing;
            for (const std::size_t i : bound_) {
                doc.meshes[i].skeleton = skeletonPath;
                if (!doc.meshes[i].shapes.empty()) doc.meshes[i].animation = *playing;
            }
            doc.skeletons.push_back(std::move(skeleton));
            for (Prim& p : meshes) out.push_back(std::move(p));
        }

        if (!looseMeshes.empty()) {
            for (const auto& [index, names_] : looseMeshes)
                for (std::size_t i = 0; i < names_.size(); ++i) doc.meshes[index].shapes[i].name = names_[i];
            auto playing = add_animations(model, asset, nullptr, {}, loose, bound, out, *at, base);
            if (!playing.ok()) return playing.error();
            for (const auto& [index, names_] : looseMeshes) doc.meshes[index].animation = *playing;
        }

        if (!rigged) return out;
        root.children = std::move(out);
        std::vector<Prim> wrapped;
        wrapped.push_back(std::move(root));
        return wrapped;
    }

    Result<std::shared_ptr<const Model>> load_model(const std::string& name) {
        if (const auto it = models.find(name); it != models.end()) return it->second;
        std::shared_ptr<const Model> out;
        if (auto primitive = primitive_model(name)) {
            out = std::make_shared<const Model>(std::move(*primitive));
        } else {
            const std::string extension = fs::extension(name);
            if (extension != ".gltf" && extension != ".glb") {
                note(std::format(
                    "The mesh '{}' is not a built-in primitive or a .gltf/.glb file, so it is not written.", name));
            } else {
                auto read = read_model(name, options.limits);
                if (!read) return read.error();
                sources.insert(name);
                for (const std::string& n : read->notes) note(n);
                out = std::make_shared<const Model>(std::move(*read));
            }
        }
        models[name] = out;
        return out;
    }

    // ---- entities --------------------------------------------------------------------------------------------------

    Result<void> add_entity(Entity e, std::vector<Prim>& into, Names& siblings, const std::string& parentPath,
                            int depth) {
        if (depth > kMaxDepth) return too_large("levels of entities inside entities", kMaxDepth);
        if (++prims > kMaxPrims) return too_large("prims", kMaxPrims);
        ++doc.entities;
        const EntityInfo& info = world.info(e);
        Prim prim = named(PrimKind::Xform, siblings, info.name.empty() ? info.id : info.name, "entity");
        const std::string path = parentPath + "/" + prim.name;
        prim.visible = info.active;
        if (const Transform* t = world.get<Transform>(e)) {
            auto finite = [](Vec3 v, float fallback) {
                for (int i = 0; i < 3; ++i)
                    if (!std::isfinite(v[i])) v[i] = fallback;
                return v;
            };
            prim.local = Trs{finite(t->position, 0), Quat::from_euler_deg(finite(t->rotation, 0)), finite(t->scale, 1)};
        }
        for (const TypeInfo* type : world.components_of(e)) {
            const std::string& n = type->name;
            if (n != "EntityInfo" && n != "Transform" && n != "MeshRenderer" && n != "Camera" && n != "Light" &&
                n != "Animator")
                ++components[n];
        }

        const fa::Camera* camera = world.get<fa::Camera>(e);
        const fa::Light* light = world.get<fa::Light>(e);
        const MeshRenderer* mr = world.get<MeshRenderer>(e);
        const Animator* animator = world.get<Animator>(e);
        const std::vector<Entity>& kids = world.children(e);

        Names names;
        std::vector<Prim> content;
        if (mr && !mr->mesh.empty()) {
            auto read = load_model(mr->mesh);
            if (!read.ok()) return read.error();
            if (*read) {
                if (!mr->lods.empty()) note("MeshRenderer.lods (levels of detail) are not written.");
                if (mr->instances > 0) note("MeshRenderer.instances (GPU instances) are not written.");
                if (!mr->castShadows || !mr->receiveShadows) note("MeshRenderer shadow switches are not written.");
                if (animator && !animator->model.empty() && animator->model != mr->mesh)
                    note("An Animator.model that is not the MeshRenderer.mesh is not written.");
                auto made = model_prims(**read, *mr, animator ? animator->clip : std::string(), names, path);
                if (!made.ok()) return made.error();
                content = std::move(*made);
            }
        }
        if (animator && !animator->clips.empty()) note("Animator.clips (2D *.anim.json clips) are not written.");
        if (camera) {
            Camera c;
            c.orthographic = camera->projection == Projection::Orthographic;
            c.fov = std::clamp(camera->fov, 1.0f, 179.0f);
            c.size = camera->orthoSize > 0 ? camera->orthoSize : options.designHeight * 0.5f;
            c.nearPlane = camera->nearPlane;
            c.farPlane = camera->farPlane;
            c.aspect = options.aspect;
            Prim child = named(PrimKind::Camera, names, "Camera", "Camera");
            child.index = int(doc.cameras.size());
            doc.cameras.push_back(c);
            content.push_back(std::move(child));
        }
        if (light) {
            Light l;
            l.color = Color{srgb_to_linear(light->color.r), srgb_to_linear(light->color.g),
                            srgb_to_linear(light->color.b), 1};
            l.intensity = light->intensity;
            PrimKind kind = PrimKind::DistantLight;
            if (light->type == LightType::Point || light->type == LightType::Spot) kind = PrimKind::SphereLight;
            if (light->type == LightType::Spot) {
                l.angle = std::clamp(light->spotAngle, 1.0f, 89.0f);
                if (light->innerAngle > 0) l.softness = std::clamp(1.0f - light->innerAngle / l.angle, 0.0f, 1.0f);
            }
            if (light->type == LightType::Area) {
                kind = light->shape == LightShape::Disc   ? PrimKind::DiskLight
                       : light->shape == LightShape::Tube ? PrimKind::CylinderLight
                                                          : PrimKind::RectLight;
                l.width = light->size.x;
                l.height = light->size.y;
            }
            if (!light->cookie.empty()) note("Light cookies are not written.");
            if (!light->ies.empty()) note("IES light profiles are not written.");
            // What USD's lights do not hold, when it is not what a new Light has.
            const fa::Light usual{};
            const std::pair<const char*, bool> dropped[] = {
                {"range", light->type != LightType::Directional && light->range != usual.range},
                {"castShadows", light->castShadows != usual.castShadows},
                {"shadowResolution", light->shadowResolution != usual.shadowResolution},
                {"shadowBias", light->shadowBias != usual.shadowBias},
                {"shadowNormalBias", light->shadowNormalBias != usual.shadowNormalBias},
                {"shadowFilter", light->shadowFilter != usual.shadowFilter},
                {"shadowSoftness", light->shadowSoftness != usual.shadowSoftness},
                {"shadowDistance", light->shadowDistance != usual.shadowDistance},
                {"mode", light->mode != usual.mode},
                {"volumetric", light->volumetric != usual.volumetric},
                {"contactShadowLength", light->contactShadowLength != usual.contactShadowLength},
            };
            for (const auto& [field, changed] : dropped)
                if (changed) note(std::format("Light.{} is not written.", field));
            Prim child = named(kind, names, "Light", "Light");
            child.index = int(doc.lights.size());
            doc.lights.push_back(l);
            content.push_back(std::move(child));
        }

        // One thing and nothing below: the entity's prim is that thing.
        if (content.size() == 1 && kids.empty()) {
            Prim& only = content.front();
            const bool plain = !only.local && only.times.empty() && only.children.empty() &&
                               (only.kind != PrimKind::SkelRoot && only.kind != PrimKind::Skeleton &&
                                only.kind != PrimKind::SkelAnimation);
            if (plain) {
                prim.kind = only.kind;
                prim.index = only.index;
                content.clear();
            }
        }
        prim.children = std::move(content);
        for (const Entity child : kids)
            if (auto r = add_entity(child, prim.children, names, path, depth + 1); !r.ok()) return r;
        into.push_back(std::move(prim));
        return {};
    }
};

}  // namespace

Result<Document> build_document(const World& world, const BuildOptions& options, std::set<std::string>& sources) {
    Builder b{world, options, sources, {}, {}, {}, {}, {}, {}, {}, 0, 0, 0};
    b.doc.root = identifier(options.rootName, "Scene");
    Names top;
    top.used.insert("_Materials");
    for (const Entity e : world.roots())
        if (auto r = b.add_entity(e, b.doc.prims, top, "/" + b.doc.root, 0); !r.ok()) return r.error();
    for (const auto& [name, count] : b.components)
        b.note(std::format("The component {} ({} entit{}) is not written.", name, count, count == 1 ? "y" : "ies"));
    return std::move(b.doc);
}

}  // namespace fa::usdx
