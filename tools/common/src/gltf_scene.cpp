#include "fa/tooling/gltf_scene.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <format>
#include <map>
#include <set>
#include <string_view>
#include <utility>

#include "fa/core/strings.h"

namespace fa {

namespace {

constexpr int kFloat = 5126, kUByte = 5121, kUShort = 5123, kUInt = 5125;
constexpr int kArrayBuffer = 34962, kElementBuffer = 34963;

#define FA_GLTF_TRY(expr)                                                                                              \
    do {                                                                                                               \
        if (auto r_ = (expr); !r_) return r_.error();                                                                  \
    } while (false)

std::string label(const char* kind, std::size_t index, const std::string& name) {
    if (name.empty() || !is_valid_utf8(name)) return std::format("{} {}", kind, index);
    return std::format("{} {} '{}'", kind, index, name);
}

Error fail(std::string message, std::string hint) { return make_error(std::move(message), std::move(hint)); }

bool finite(float v) { return std::isfinite(v); }
bool finite(Vec3 v) { return finite(v.x) && finite(v.y) && finite(v.z); }
bool finite(const std::vector<float>& v) {
    return std::all_of(v.begin(), v.end(), [](float x) { return std::isfinite(x); });
}
bool within(float v, float lo, float hi) { return finite(v) && v >= lo && v <= hi; }
bool in_range(int index, std::size_t count) { return index >= -1 && (index < 0 || std::size_t(index) < count); }
float round4(double v) { return static_cast<float>(std::round(v * 10000.0) / 10000.0); }

Result<void> check_text(const std::string& what, const std::string& name, const Json& extras) {
    bool bad = !is_valid_utf8(name);
    if (!bad && !extras.is_null()) {
        try {
            (void)extras.dump();
        } catch (const Json::exception&) {
            bad = true;
        }
    }
    if (bad)
        return fail(std::format("{}: its name or extras hold bytes that are not UTF-8", what),
                    "Convert the source's text to UTF-8 before filling the GltfScene.");
    return {};
}

Result<void> check_count(const ImportLimits& limits, ImportLimit which, std::uint64_t asked, const char* what) {
    return check_import_limit(limits, which, asked, "the .glb to write", what);
}

// "textures/a b.png" -> nothing wrong; absolute paths, drive letters, URL schemes and backslashes are refused.
bool relative_path(const std::string& uri) {
    return !uri.empty() && uri.front() != '/' && uri.find('\\') == std::string::npos &&
           uri.find(':') == std::string::npos && uri.find('\0') == std::string::npos;
}

const char* image_mime(const std::vector<std::uint8_t>& b) {
    static constexpr std::uint8_t png[] = {0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A};
    if (b.size() >= 8 && std::equal(png, png + 8, b.begin())) return "image/png";
    if (b.size() >= 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) return "image/jpeg";
    return nullptr;
}

struct TextureSlot {
    GltfSceneTexture GltfSceneMaterial::* field;
    const char* extension;  // nullptr = core glTF
    const char* key;
};
constexpr std::array<TextureSlot, 13> kSlots = {{
    {&GltfSceneMaterial::baseColorTexture, nullptr, "baseColorTexture"},
    {&GltfSceneMaterial::metallicRoughnessTexture, nullptr, "metallicRoughnessTexture"},
    {&GltfSceneMaterial::normalTexture, nullptr, "normalTexture"},
    {&GltfSceneMaterial::occlusionTexture, nullptr, "occlusionTexture"},
    {&GltfSceneMaterial::emissiveTexture, nullptr, "emissiveTexture"},
    {&GltfSceneMaterial::clearcoatTexture, "KHR_materials_clearcoat", "clearcoatTexture"},
    {&GltfSceneMaterial::clearcoatRoughnessTexture, "KHR_materials_clearcoat", "clearcoatRoughnessTexture"},
    {&GltfSceneMaterial::clearcoatNormalTexture, "KHR_materials_clearcoat", "clearcoatNormalTexture"},
    {&GltfSceneMaterial::sheenColorTexture, "KHR_materials_sheen", "sheenColorTexture"},
    {&GltfSceneMaterial::sheenRoughnessTexture, "KHR_materials_sheen", "sheenRoughnessTexture"},
    {&GltfSceneMaterial::anisotropyTexture, "KHR_materials_anisotropy", "anisotropyTexture"},
    {&GltfSceneMaterial::specularTexture, "KHR_materials_specular", "specularTexture"},
    {&GltfSceneMaterial::specularColorTexture, "KHR_materials_specular", "specularColorTexture"},
}};

// ------------------------------------------------------------------------------------------------------- checks

Result<void> check_nodes(const GltfScene& s) {
    const std::size_t n = s.nodes.size();
    if (n == 0) return fail("the scene has no nodes", "Add at least one GltfSceneNode (parent -1 is a root).");
    for (std::size_t i = 0; i < n; ++i) {
        const GltfSceneNode& node = s.nodes[i];
        const std::string at = label("node", i, node.name);
        FA_GLTF_TRY(check_text(at, node.name, node.extras));
        if (!in_range(node.parent, n) || node.parent == int(i))
            return fail(std::format("{}: parent {} is not another node", at, node.parent),
                        std::format("Use -1 for a root or an index below {}.", n));
        const Quat& q = node.rotation;
        if (!finite(node.translation) || !finite(node.scale) || !finite(q.x) || !finite(q.y) || !finite(q.z) ||
            !finite(q.w))
            return fail(std::format("{}: its translation, rotation or scale holds NaN or infinity", at),
                        "Check the source transform; a matrix that cannot be decomposed gives these.");
        const float len = q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w;
        if (!(len > 1e-12f) || !finite(len))
            return fail(std::format("{}: its rotation quaternion has no usable length", at),
                        "Use (0, 0, 0, 1) for no rotation.");
        const std::pair<int, std::pair<std::size_t, const char*>> refs[] = {{node.mesh, {s.meshes.size(), "mesh"}},
                                                                            {node.skin, {s.skins.size(), "skin"}},
                                                                            {node.camera, {s.cameras.size(), "camera"}},
                                                                            {node.light, {s.lights.size(), "light"}}};
        for (const auto& [index, of] : refs)
            if (!in_range(index, of.first))
                return fail(std::format("{}: {} {} is out of range ({} in the scene)", at, of.second, index, of.first),
                            "Use -1 for none or the index of one the scene has.");
        if (node.skin >= 0 && (node.mesh < 0 || s.meshes[std::size_t(node.mesh)].joints.empty()))
            return fail(std::format("{}: it has a skin but no mesh with joints and weights", at),
                        "Give the mesh joints and weights, or set the node's skin to -1.");
    }
    // Parent cycles: walk up from every node once.
    std::vector<std::uint8_t> state(n, 0);  // 1 = on the current walk, 2 = known to reach a root
    std::vector<std::size_t> walk;
    for (std::size_t i = 0; i < n; ++i) {
        walk.clear();
        int at = int(i);
        while (at >= 0 && state[std::size_t(at)] == 0) {
            state[std::size_t(at)] = 1;
            walk.push_back(std::size_t(at));
            at = s.nodes[std::size_t(at)].parent;
        }
        if (at >= 0 && state[std::size_t(at)] == 1)
            return fail(std::format("{}: it is its own ancestor (a parent cycle)",
                                    label("node", std::size_t(at), s.nodes[std::size_t(at)].name)),
                        "Set the parent of one node of the cycle to -1 or to a node outside it.");
        for (std::size_t w : walk) state[w] = 2;
    }
    return {};
}

std::size_t index_count(const MeshData& d) { return d.indices.empty() ? d.vertex_count() : d.indices.size(); }

Result<void> check_mesh(const GltfScene& s, std::size_t mi, const ImportLimits& limits) {
    const GltfSceneMesh& m = s.meshes[mi];
    const MeshData& d = m.data;
    const std::string at = label("mesh", mi, m.name);
    FA_GLTF_TRY(check_text(at, m.name, m.extras));
    const std::size_t n = d.vertex_count();
    if (n == 0 || d.positions.size() % 3 != 0)
        return fail(std::format("{}: positions has {} numbers", at, d.positions.size()),
                    "Give three per vertex, and at least one triangle.");
    FA_GLTF_TRY(check_count(limits, ImportLimit::Vertices, n, at.c_str()));
    FA_GLTF_TRY(check_count(limits, ImportLimit::Vertices, index_count(d), at.c_str()));
    const std::pair<const std::vector<float>*, std::pair<std::size_t, const char*>> arrays[] = {
        {&d.positions, {3, "positions"}}, {&d.normals, {3, "normals"}},   {&d.uvs, {2, "uvs"}},
        {&d.uvs1, {2, "uvs1"}},           {&d.tangents, {4, "tangents"}}, {&d.colors, {4, "colors"}},
        {&d.windData, {4, "windData"}}};
    for (const auto& [array, of] : arrays) {
        if (array->empty()) continue;
        if (array->size() != n * of.first)
            return fail(std::format("{}: {} has {} numbers for {} vertices", at, of.second, array->size(), n),
                        std::format("Give {} per vertex, or leave it empty.", of.first));
        if (!finite(*array))
            return fail(std::format("{}: {} holds NaN or infinity", at, of.second), "Fix the source vertex data.");
    }
    for (std::size_t i = 3; i < d.tangents.size(); i += 4)
        if (d.tangents[i] != 1.0f && d.tangents[i] != -1.0f)
            return fail(std::format("{}: the tangent of vertex {} has w = {}", at, i / 4, d.tangents[i]),
                        "A tangent's w is its handedness, +1 or -1.");
    if (index_count(d) % 3 != 0)
        return fail(std::format("{}: {} {} is not a whole number of triangles", at, index_count(d),
                                d.indices.empty() ? "vertices" : "indices"),
                    "Give three per triangle.");
    for (std::size_t i = 0; i < d.indices.size(); ++i)
        if (d.indices[i] >= n)
            return fail(std::format("{}: index {} is {}, the mesh has {} vertices", at, i, d.indices[i], n),
                        "Every index must be a vertex of the same mesh.");
    for (std::size_t i = 0; i < d.submeshes.size(); ++i) {
        const MeshSubmesh& sm = d.submeshes[i];
        const std::uint64_t total = index_count(d);
        const std::uint64_t count =
            sm.count == kSubmeshToEnd ? (sm.start < total ? total - sm.start : 0) : std::uint64_t(sm.count);
        if (sm.start % 3 != 0 || count % 3 != 0 || count == 0 || std::uint64_t(sm.start) + count > total)
            return fail(
                std::format("{}: submesh {} (start {}, count {}) is not a run of triangles inside {} indices", at, i,
                            sm.start, sm.count, total),
                "start and count are multiples of 3 and count is not 0; leave out a submesh with no triangles.");
    }
    std::uint64_t drawn = 0;  // submeshes may overlap: what they hold together is bounded too
    for (const MeshSubmesh& sm : d.submeshes) drawn += sm.count == kSubmeshToEnd ? index_count(d) - sm.start : sm.count;
    FA_GLTF_TRY(check_count(limits, ImportLimit::Vertices, drawn, at.c_str()));
    const std::size_t prims = std::max<std::size_t>(1, d.submeshes.size());
    if (!m.materials.empty() && m.materials.size() != prims)
        return fail(std::format("{}: materials has {} entries for {} submeshes", at, m.materials.size(), prims),
                    "Give one material index per submesh (-1 = none), or leave materials empty.");
    for (int material : m.materials)
        if (!in_range(material, s.materials.size()))
            return fail(
                std::format("{}: material {} is out of range ({} in the scene)", at, material, s.materials.size()),
                "Use -1 for none or the index of one the scene has.");
    std::set<std::string_view> names;
    for (std::size_t t = 0; t < m.morphs.targets.size(); ++t) {
        const MeshMorphTarget& target = m.morphs.targets[t];
        const std::string where = std::format("{}: morph target {}", at, t);
        FA_GLTF_TRY(check_text(where, target.name, Json()));
        if (target.name.empty() || !names.insert(target.name).second)
            return fail(std::format("{} has an empty or repeated name '{}'", where, target.name),
                        "Name each target of a mesh differently (add a number).");
        if (target.positions.size() != n * 3 || (!target.normals.empty() && target.normals.size() != n * 3) ||
            (!target.tangents.empty() && target.tangents.size() != n * 3))
            return fail(std::format("{} '{}' does not have three deltas per vertex", where, target.name),
                        std::format("positions, and normals and tangents when given, hold {} numbers.", n * 3));
        if ((!target.normals.empty() && d.normals.empty()) || (!target.tangents.empty() && d.tangents.empty()))
            return fail(std::format("{} '{}' moves normals or tangents the mesh does not have", where, target.name),
                        "Give the mesh the base normals (tangents), or leave the target's empty.");
        if (!finite(target.positions) || !finite(target.normals) || !finite(target.tangents) ||
            !finite(target.defaultWeight))
            return fail(std::format("{} '{}' holds NaN or infinity", where, target.name), "Fix the source deltas.");
    }
    if (!m.morphs.empty() && !m.extras.is_null() && !m.extras.is_object())
        return fail(std::format("{}: extras is not an object", at),
                    "A mesh with morph targets keeps their names in its extras: make extras an object or null.");
    if (m.joints.empty() && m.weights.empty()) return {};
    if (m.influences < 1 || m.influences > 256)
        return fail(std::format("{}: influences is {}", at, m.influences), "Give 1 to 256 joints per vertex.");
    const std::uint64_t slots = std::uint64_t(n) * std::uint64_t(m.influences);
    if (m.joints.size() != slots || m.weights.size() != slots)
        return fail(std::format("{}: {} joints and {} weights for {} vertices with {} influences", at, m.joints.size(),
                                m.weights.size(), n, m.influences),
                    std::format("Both hold {} numbers.", slots));
    for (std::size_t i = 0; i < m.weights.size(); ++i) {
        if (!finite(m.weights[i]) || m.weights[i] < 0.0f)
            return fail(std::format("{}: weight {} of vertex {} is negative, NaN or infinite", at,
                                    i % std::size_t(m.influences), i / std::size_t(m.influences)),
                        "Weights are 0 or more; they are renormalised when written.");
        if (m.weights[i] > 0.0f && m.joints[i] > 0xFFFFu)
            return fail(std::format("{}: vertex {} names joint {}", at, i / std::size_t(m.influences), m.joints[i]),
                        "glTF holds joint indices up to 65535: split the skin and the mesh.");
    }
    return {};
}

Result<void> check_skins(const GltfScene& s) {
    // The root of every node's tree (the parents are already known to have no cycle).
    std::vector<int> root(s.nodes.size(), -1);
    std::vector<std::size_t> walk;
    for (std::size_t i = 0; i < s.nodes.size(); ++i) {
        walk.clear();
        int at = int(i);
        while (root[std::size_t(at)] < 0 && s.nodes[std::size_t(at)].parent >= 0) {
            walk.push_back(std::size_t(at));
            at = s.nodes[std::size_t(at)].parent;
        }
        const int r = root[std::size_t(at)] >= 0 ? root[std::size_t(at)] : at;
        root[std::size_t(at)] = r;
        for (std::size_t w : walk) root[w] = r;
    }
    std::uint64_t checked = 0;
    for (std::size_t si = 0; si < s.skins.size(); ++si) {
        const GltfSceneSkin& skin = s.skins[si];
        const std::string at = label("skin", si, skin.name);
        FA_GLTF_TRY(check_text(at, skin.name, skin.extras));
        if (skin.joints.empty()) return fail(at + ": it has no joints", "List the node indices of its bones.");
        if (skin.joints.size() > 0x10000u)
            return fail(std::format("{}: it has {} joints", at, skin.joints.size()),
                        "glTF holds joint indices up to 65535: a skin has at most 65536 joints. Split it.");
        std::set<int> seen;
        for (std::size_t j = 0; j < skin.joints.size(); ++j) {
            const int node = skin.joints[j];
            if (node < 0 || std::size_t(node) >= s.nodes.size() || !seen.insert(node).second)
                return fail(std::format("{}: joint {} is node {}, out of range or listed twice", at, j, node),
                            "Each joint is a different node of the scene.");
            if (root[std::size_t(node)] != root[std::size_t(skin.joints[0])])
                return fail(std::format("{}: joints {} and 0 are in different trees", at, j),
                            "glTF needs a common root: give the skeleton's roots one parent node.");
        }
        if (!skin.inverseBind.empty() && skin.inverseBind.size() != skin.joints.size())
            return fail(std::format("{}: {} inverse bind matrices for {} joints", at, skin.inverseBind.size(),
                                    skin.joints.size()),
                        "Give one per joint, or none.");
        for (std::size_t j = 0; j < skin.inverseBind.size(); ++j) {
            const Mat4& b = skin.inverseBind[j];
            for (float v : b.m)
                if (!finite(v))
                    return fail(std::format("{}: inverse bind matrix {} holds NaN or infinity", at, j),
                                "A bone with a zero scale has no inverse: use the identity for it.");
            if (std::fabs(b.m[3]) > 1e-5f || std::fabs(b.m[7]) > 1e-5f || std::fabs(b.m[11]) > 1e-5f ||
                std::fabs(b.m[15] - 1.0f) > 1e-5f)
                return fail(std::format("{}: the last row of inverse bind matrix {} is not 0 0 0 1", at, j),
                            "Mat4 is column-major: the translation is in m[12], m[13], m[14].");
        }
        if (skin.skeleton < 0) {
            if (skin.skeleton != -1) return fail(at + ": skeleton is not a node", "Use -1 for none.");
            continue;
        }
        if (std::size_t(skin.skeleton) >= s.nodes.size())
            return fail(std::format("{}: skeleton {} is out of range", at, skin.skeleton), "Use -1 for none.");
        // Every joint must be under it. Nodes already found under it are not walked again.
        std::set<int> under{skin.skeleton};
        for (int joint : skin.joints) {
            std::vector<int> path;
            int node = joint;
            while (node >= 0 && !under.count(node)) {
                path.push_back(node);
                node = s.nodes[std::size_t(node)].parent;
                if (++checked > 50'000'000)
                    return fail(at + ": checking its skeleton root takes too long", "Set skeleton to -1.");
            }
            if (node < 0)
                return fail(
                    std::format("{}: joint node {} is not under the skeleton node {}", at, joint, skin.skeleton),
                    "Use a common ancestor of every joint, or -1.");
            under.insert(path.begin(), path.end());
        }
    }
    // The joints a mesh names exist in every skin it is drawn with.
    std::set<std::pair<int, int>> pairs;
    for (const GltfSceneNode& node : s.nodes)
        if (node.skin >= 0) pairs.insert({node.mesh, node.skin});
    std::map<int, std::size_t> highest;  // per mesh: the vertex slot with its largest joint index, looked for once
    for (const auto& [mi, si] : pairs) {
        const GltfSceneMesh& m = s.meshes[std::size_t(mi)];
        const std::size_t joints = s.skins[std::size_t(si)].joints.size();
        auto [found, added] = highest.try_emplace(mi, m.joints.size());
        if (added)
            for (std::size_t i = 0; i < m.joints.size(); ++i)
                if (m.weights[i] > 0.0f && (found->second == m.joints.size() || m.joints[i] > m.joints[found->second]))
                    found->second = i;
        const std::size_t i = found->second;
        if (i < m.joints.size() && m.joints[i] >= joints)
            return fail(std::format("{}: vertex {} names joint {}, skin {} has {}",
                                    label("mesh", std::size_t(mi), m.name), i / std::size_t(m.influences), m.joints[i],
                                    si, joints),
                        "A mesh's joints are positions in the joint list of the skin of its node.");
    }
    return {};
}

Result<void> check_materials(const GltfScene& s) {
    for (std::size_t i = 0; i < s.images.size(); ++i) {
        const GltfSceneImage& image = s.images[i];
        const std::string at = label("image", i, image.name);
        FA_GLTF_TRY(check_text(at, image.name, Json()));
        if (image.bytes.empty() == image.uri.empty())
            return fail(at + ": it needs bytes or a uri, one of the two", "Embed the file's bytes or name the file.");
        if (!image.bytes.empty() && !image_mime(image.bytes))
            return fail(at + ": its bytes are not a PNG or a JPEG file",
                        "Convert the picture to PNG before adding it.");
        if (!image.uri.empty() && (!relative_path(image.uri) || !is_valid_utf8(image.uri)))
            return fail(std::format("{}: the uri is not a relative path", at),
                        "Use a UTF-8 path relative to the .glb's folder, with '/', such as \"textures/wood.png\".");
    }
    for (std::size_t i = 0; i < s.materials.size(); ++i) {
        const GltfSceneMaterial& m = s.materials[i];
        const std::string at = label("material", i, m.name);
        FA_GLTF_TRY(check_text(at, m.name, m.extras));
        auto bad = [&](const char* field, const char* range) {
            return fail(std::format("{}: {} is outside {}", at, field, range), "Clamp the source value.");
        };
        for (float v : {m.baseColor.r, m.baseColor.g, m.baseColor.b, m.baseColor.a})
            if (!within(v, 0, 1)) return bad("baseColor", "0..1");
        for (float v : {m.emissive.r, m.emissive.g, m.emissive.b, m.emissiveStrength})
            if (!within(v, 0, 1e9f)) return bad("emissive", "0..1e9");
        if (!within(m.metallic, 0, 1)) return bad("metallic", "0..1");
        if (!within(m.roughness, 0, 1)) return bad("roughness", "0..1");
        if (!within(m.alphaCutoff, 0, 1e9f)) return bad("alphaCutoff", "0 or more");
        if (!within(m.occlusionStrength, 0, 1)) return bad("occlusionStrength", "0..1");
        if (!finite(m.normalScale)) return bad("normalScale", "the finite numbers");
        const MaterialLayers& l = m.layers;
        if (!within(l.clearcoat, 0, 1) || !within(l.clearcoatRoughness, 0, 1)) return bad("clearcoat", "0..1");
        for (float v : l.sheenColor)
            if (!within(v, 0, 1)) return bad("sheenColor", "0..1");
        if (!within(l.sheenRoughness, 0, 1)) return bad("sheenRoughness", "0..1");
        if (!within(l.anisotropy, 0, 1) || !finite(l.anisotropyRotation))
            return bad("anisotropy", "0..1 (turn anisotropyRotation by 90 degrees for a negative one)");
        if (!within(l.specular, 0, 1)) return bad("specular", "0..1");
        for (float v : l.specularColor)
            if (!within(v, 0, 1e9f)) return bad("specularColor", "0 or more");
        if (!within(l.ior, 1, 1e9f)) return bad("ior", "1 or more");
        if (!within(l.transmission, 0, 1)) return bad("transmission", "0..1");
        if (!within(l.thickness, 0, 1e9f) || !within(l.attenuationDistance, 0, 1e9f))
            return bad("thickness or attenuationDistance", "0..1e9");
        for (float v : l.attenuationColor)
            if (!within(v, 0, 1)) return bad("attenuationColor", "0..1");
        for (float v : {l.hair, l.hairShift, l.hairSecondaryShift, l.hairWrap, l.hairSecondaryColor[0],
                        l.hairSecondaryColor[1], l.hairSecondaryColor[2], l.leafTransmission, l.leafBacklightFalloff,
                        l.leafTransmissionColor[0], l.leafTransmissionColor[1], l.leafTransmissionColor[2]})
            if (!finite(v)) return bad("a hair or leaf factor", "the finite numbers");
        if ((l.hair > 0.0f || l.leafTransmission > 0.0f) && !m.extras.is_null() && !m.extras.is_object())
            return fail(at + ": extras is not an object", "Hair and leaf factors are written in the extras too.");
        for (const TextureSlot& slot : kSlots) {
            const GltfSceneTexture& t = m.*(slot.field);
            if (!in_range(t.image, s.images.size()) || (t.image >= 0 && t.texCoord != 0 && t.texCoord != 1))
                return fail(std::format("{}: {} names image {} with uv set {}", at, slot.key, t.image, t.texCoord),
                            std::format("image is -1 or below {}; texCoord is 0 or 1.", s.images.size()));
        }
    }
    return {};
}

Result<void> check_cameras_and_lights(const GltfScene& s) {
    for (std::size_t i = 0; i < s.cameras.size(); ++i) {
        const GltfSceneCamera& c = s.cameras[i];
        const std::string at = label("camera", i, c.name);
        FA_GLTF_TRY(check_text(at, c.name, c.extras));
        const bool ok = c.orthographic ? finite(c.xmag) && finite(c.ymag) && c.xmag != 0.0f && c.ymag != 0.0f &&
                                             finite(c.znear) && c.znear >= 0.0f && finite(c.zfar) && c.zfar > c.znear
                                       : finite(c.yfov) && c.yfov > 0.0f && c.yfov < kPi && finite(c.aspectRatio) &&
                                             c.aspectRatio >= 0.0f && finite(c.znear) && c.znear > 0.0f &&
                                             finite(c.zfar) && (c.zfar == 0.0f || c.zfar > c.znear);
        if (!ok)
            return fail(
                at + ": its sizes do not make a view",
                "Perspective: 0 < yfov < pi, znear > 0, zfar 0 or beyond znear. Orthographic: xmag and ymag not "
                "0, znear >= 0, zfar beyond znear.");
    }
    for (std::size_t i = 0; i < s.lights.size(); ++i) {
        const GltfSceneLight& l = s.lights[i];
        const std::string at = label("light", i, l.name);
        FA_GLTF_TRY(check_text(at, l.name, l.extras));
        const bool cone =
            l.type != GltfLightType::Spot || (within(l.innerCone, 0, l.outerCone) && l.innerCone < l.outerCone &&
                                              within(l.outerCone, 0, kPi * 0.5f + 1e-6f));
        if (!within(l.color.r, 0, 1) || !within(l.color.g, 0, 1) || !within(l.color.b, 0, 1) ||
            !within(l.intensity, 0, 1e30f) || !within(l.range, 0, 1e30f) || !cone)
            return fail(at + ": a value is out of range",
                        "color 0..1, intensity and range 0 or more; a spot has 0 <= innerCone < outerCone <= pi/2.");
    }
    return {};
}

std::size_t path_width(const GltfScene& s, const AnimChannel& c) {
    if (c.path == AnimPath::Rotation) return 4;
    if (c.path != AnimPath::Weights) return 3;
    const int mesh = s.nodes[std::size_t(c.node)].mesh;
    return mesh < 0 ? 0 : s.meshes[std::size_t(mesh)].morphs.targets.size();
}

Result<void> check_clips(const GltfScene& s, const ImportLimits& limits) {
    for (std::size_t ci = 0; ci < s.clips.size(); ++ci) {
        const AnimClip& clip = s.clips[ci];
        const std::string at = label("clip", ci, clip.name);
        FA_GLTF_TRY(check_text(at, clip.name, Json()));
        if (clip.channels.empty()) return fail(at + ": it has no channels", "Leave out a clip that animates nothing.");
        std::set<std::pair<int, AnimPath>> targets;
        for (std::size_t i = 0; i < clip.channels.size(); ++i) {
            const AnimChannel& c = clip.channels[i];
            if (c.node < 0 || std::size_t(c.node) >= s.nodes.size())
                return fail(std::format("{}: channel {} names node {}", at, i, c.node),
                            std::format("The scene has {} nodes.", s.nodes.size()));
            const std::string where = std::format(
                "{}: channel {} ({})", at, i, label("node", std::size_t(c.node), s.nodes[std::size_t(c.node)].name));
            if (!targets.insert({c.node, c.path}).second)
                return fail(where + " animates what an earlier channel of the clip already does",
                            "Merge the two channels' keys into one.");
            const std::size_t width = path_width(s, c);
            if (width == 0)
                return fail(where + " animates weights of a node without morph targets",
                            "A Weights channel goes on a node whose mesh has morphs.");
            const bool cubic = c.interp == AnimInterp::CubicSpline;
            const std::size_t keys = c.times.size();
            if (keys == 0 || (cubic && keys < 2))
                return fail(std::format("{} has {} keys", where, keys), "Give at least one key, two for CubicSpline.");
            FA_GLTF_TRY(check_count(limits, ImportLimit::Vertices, keys, where.c_str()));
            for (std::size_t k = 0; k < keys; ++k)
                if (!finite(c.times[k]) || c.times[k] < 0.0f || (k > 0 && !(c.times[k] > c.times[k - 1])))
                    return fail(std::format("{}: time {} is {}", where, k, c.times[k]),
                                "Times are seconds from 0 or later, each larger than the one before.");
            const std::uint64_t want = std::uint64_t(keys) * (cubic ? 3 : 1) * width;
            if (c.values.size() != want)
                return fail(std::format("{} has {} values for {} keys", where, c.values.size(), keys),
                            std::format("It needs {}.", want));
            FA_GLTF_TRY(check_count(limits, ImportLimit::Vertices, want, where.c_str()));
            if (!finite(c.values)) return fail(where + " holds NaN or infinity", "Fix the source keys.");
            if (c.path != AnimPath::Rotation) continue;
            for (std::size_t k = 0; k < keys; ++k) {
                const float* q = &c.values[(cubic ? k * 3 + 1 : k) * 4];
                const float len = q[0] * q[0] + q[1] * q[1] + q[2] * q[2] + q[3] * q[3];
                if (!(len > 1e-12f) || !finite(len))
                    return fail(std::format("{}: key {} is not a rotation", where, k),
                                "A quaternion of length 0 has no meaning; use (0, 0, 0, 1).");
            }
        }
    }
    return {};
}

Result<void> check_scene(const GltfScene& s, const ImportLimits& limits) {
    const std::pair<std::size_t, const char*> counts[] = {
        {s.nodes.size(), "nodes"},         {s.meshes.size(), "meshes"}, {s.skins.size(), "skins"},
        {s.materials.size(), "materials"}, {s.images.size(), "images"}, {s.cameras.size(), "cameras"},
        {s.lights.size(), "lights"},       {s.clips.size(), "clips"}};
    for (const auto& [count, what] : counts) FA_GLTF_TRY(check_count(limits, ImportLimit::Nodes, count, what));
    FA_GLTF_TRY(check_nodes(s));
    for (std::size_t i = 0; i < s.meshes.size(); ++i) FA_GLTF_TRY(check_mesh(s, i, limits));
    FA_GLTF_TRY(check_skins(s));
    FA_GLTF_TRY(check_materials(s));
    FA_GLTF_TRY(check_cameras_and_lights(s));
    FA_GLTF_TRY(check_clips(s, limits));
    // What gltf_check_limits counts: the vertices of every primitive of every node that draws a mesh.
    std::vector<std::uint64_t> drawn(s.meshes.size(), 0);
    for (std::size_t i = 0; i < s.meshes.size(); ++i) {
        const MeshData& d = s.meshes[i].data;
        std::vector<std::uint32_t> mark(d.vertex_count(), 0);
        for (std::size_t p = 0; p < std::max<std::size_t>(1, d.submeshes.size()); ++p) {
            std::size_t start = 0, count = index_count(d);
            if (!d.submeshes.empty()) {
                start = d.submeshes[p].start;
                count = d.submeshes[p].count == kSubmeshToEnd ? count - start : d.submeshes[p].count;
            }
            for (std::size_t k = start; k < start + count; ++k) {
                std::uint32_t& seen = mark[d.indices.empty() ? k : d.indices[k]];
                if (seen != p + 1) {
                    seen = std::uint32_t(p + 1);
                    ++drawn[i];
                }
            }
            if (drawn[i] > limits.maxVertices) break;
        }
    }
    std::uint64_t total = 0;
    for (std::size_t i = 0; i < s.nodes.size(); ++i) {
        if (s.nodes[i].mesh < 0) continue;
        total += drawn[std::size_t(s.nodes[i].mesh)];  // each term is below 2^33 and there are at most maxNodes
        FA_GLTF_TRY(check_count(limits, ImportLimit::Vertices, total,
                                (label("node", i, s.nodes[i].name) + " and the meshes before it").c_str()));
    }
    return {};
}

// ------------------------------------------------------------------------------------------------------ writing

class Writer {
public:
    Writer(const GltfScene& scene, const ImportLimits& limits)
        : s_(scene), limits_(limits),
          // a .glb's lengths are 32-bit
          cap_(std::min({limits.maxFileBytes, limits.maxDecompressedBytes, std::uint64_t(0xFFFFFFF0u)})) {}

    Result<GltfSceneFile> write();

private:
    // Appends to the binary chunk (4-byte aligned) and returns its view. After the size cap is passed nothing more is
    // stored, and write() reports it: `what` names the part that did not fit.
    int view(const void* data, std::size_t bytes, int target) {
        if (over_.empty() && std::uint64_t(bin_.size()) + bytes + 3 > cap_) over_ = current_;
        std::size_t at = bin_.size();
        if (over_.empty() && bytes > 0) {
            bin_.resize(at + bytes);
            std::memcpy(bin_.data() + at, data, bytes);
            while (bin_.size() % 4 != 0) bin_.push_back(0);
        }
        Json v = {{"buffer", 0}, {"byteOffset", at}, {"byteLength", bytes}};
        if (target != 0) v["target"] = target;
        views_.push_back(std::move(v));
        return int(views_.size() - 1);
    }
    int push_accessor(Json a) {
        accessors_.push_back(std::move(a));
        return int(accessors_.size() - 1);
    }
    int accessor(const void* data, std::size_t bytes, int target, int componentType, std::size_t count,
                 const char* type) {
        const int v = view(data, bytes, target);
        return push_accessor({{"bufferView", v}, {"componentType", componentType}, {"count", count}, {"type", type}});
    }
    int floats(const std::vector<float>& v, std::size_t width, const char* type, int target, bool bounds) {
        const int a = accessor(v.data(), v.size() * 4, target, kFloat, v.size() / width, type);
        if (bounds) add_bounds(accessors_[std::size_t(a)], v, width);
        return a;
    }
    static void add_bounds(Json& acc, const std::vector<float>& v, std::size_t width) {
        Json lo = Json::array(), hi = Json::array();
        for (std::size_t k = 0; k < width; ++k) {
            float a = v[k], b = v[k];
            for (std::size_t i = k + width; i < v.size(); i += width) {
                a = std::min(a, v[i]);
                b = std::max(b, v[i]);
            }
            lo.push_back(a);
            hi.push_back(b);
        }
        acc["min"] = std::move(lo);
        acc["max"] = std::move(hi);
    }
    bool full() const {
        return !over_.empty() || accessors_.size() > limits_.maxNodes || views_.size() > limits_.maxNodes;
    }
    Result<void> room() const {
        if (!over_.empty())
            return fail(std::format("{}: the .glb would be larger than {} bytes", over_, cap_),
                        "Split the scene into several files, or raise importLimits.maxFileBytes and "
                        "maxDecompressedBytes in factoria.json (a .glb cannot pass 4 GiB).");
        FA_GLTF_TRY(check_count(limits_, ImportLimit::Nodes, accessors_.size(), "accessors"));
        return check_count(limits_, ImportLimit::Nodes, views_.size(), "buffer views");
    }

    void prepare_skinning(const GltfSceneMesh& m, const std::string& at);
    Result<Json> mesh_json(std::size_t mi);
    Json primitive_vertices(const GltfSceneMesh& m, const std::vector<std::uint32_t>& used, Json& targets);
    int delta_accessor(const std::vector<float>& deltas, const std::vector<std::uint32_t>& used, bool bounds);
    Json material_json(const GltfSceneMaterial& m, const std::vector<int>& textureOf);
    Json clip_json(const AnimClip& clip);
    void warn(std::string text) { out_.warnings.push_back(std::move(text)); }

    const GltfScene& s_;
    const ImportLimits& limits_;
    const std::uint64_t cap_;
    std::vector<std::uint8_t> bin_;
    Json views_ = Json::array(), accessors_ = Json::array();
    std::set<std::string> extensions_;
    std::map<std::string, int> times_;  // the bytes of a time list -> its accessor
    std::string current_, over_;
    // Per mesh: kSkinMaxInfluences (8) joints and weights per vertex of the source mesh, the strongest first.
    std::vector<std::uint16_t> joints_;
    std::vector<float> weights_;
    double lostSum_ = 0.0, lostMax_ = 0.0;
    GltfSceneFile out_;
};

void Writer::prepare_skinning(const GltfSceneMesh& m, const std::string& at) {
    joints_.clear();
    weights_.clear();
    if (m.joints.empty()) return;
    const std::size_t n = m.data.vertex_count(), width = std::size_t(m.influences);
    constexpr std::size_t most = std::size_t(kSkinMaxInfluences);
    joints_.assign(n * most, 0);
    weights_.assign(n * most, 0.0f);
    std::vector<std::pair<std::uint32_t, double>> list;
    std::size_t reduced = 0, unweighted = 0;
    for (std::size_t v = 0; v < n; ++v) {
        list.clear();
        for (std::size_t k = 0; k < width; ++k)
            if (m.weights[v * width + k] > 0.0f) list.push_back({m.joints[v * width + k], m.weights[v * width + k]});
        std::sort(list.begin(), list.end());
        std::size_t count = 0;  // one entry per joint
        for (std::size_t k = 0; k < list.size(); ++k) {
            if (count > 0 && list[count - 1].first == list[k].first)
                list[count - 1].second += list[k].second;
            else
                list[count++] = list[k];
        }
        list.resize(count);
        if (list.empty()) {
            ++unweighted;
            weights_[v * most] = 1.0f;
            continue;
        }
        std::sort(list.begin(), list.end(), [](const auto& a, const auto& b) {
            return a.second != b.second ? a.second > b.second : a.first < b.first;
        });
        const std::size_t kept = std::min(most, list.size());
        double keptSum = 0.0, lost = 0.0;
        for (std::size_t k = 0; k < list.size(); ++k) (k < kept ? keptSum : lost) += list[k].second;
        if (kept < list.size()) {
            ++reduced;
            const double share = lost / (keptSum + lost);
            lostSum_ += share;
            lostMax_ = std::max(lostMax_, share);
        }
        float rest = 0.0f;
        for (std::size_t k = 0; k < kept; ++k) {
            joints_[v * most + k] = std::uint16_t(list[k].first);
            if (k == 0) continue;
            weights_[v * most + k] = static_cast<float>(list[k].second / keptSum);
            rest += weights_[v * most + k];
            if (weights_[v * most + k] == 0.0f) joints_[v * most + k] = 0;
        }
        weights_[v * most] = 1.0f - rest;
    }
    out_.reducedVertices += reduced;
    out_.unweightedVertices += unweighted;
    if (reduced > 0)
        warn(std::format("{}: {} vertices had more than {} joints; the {} strongest were kept and renormalised", at,
                         reduced, most, most));
    if (unweighted > 0) warn(std::format("{}: {} vertices had no weight and follow the first joint", at, unweighted));
}

int Writer::delta_accessor(const std::vector<float>& deltas, const std::vector<std::uint32_t>& used, bool bounds) {
    const std::size_t n = used.size();
    std::vector<float> v(n * 3);
    std::vector<std::uint32_t> moved;
    for (std::size_t i = 0; i < n; ++i) {
        std::copy_n(deltas.data() + std::size_t(used[i]) * 3, 3, v.data() + i * 3);
        if (v[i * 3] != 0.0f || v[i * 3 + 1] != 0.0f || v[i * 3 + 2] != 0.0f) moved.push_back(std::uint32_t(i));
    }
    Json acc;
    // Sparse when fewer than a third of the vertices move, as mesh.save writes it.
    if (!moved.empty() && moved.size() * 3 < n) {
        const bool small = n <= 65535;
        std::vector<std::uint16_t> idx16;
        std::vector<float> values;
        values.reserve(moved.size() * 3);
        for (std::uint32_t i : moved) {
            idx16.push_back(std::uint16_t(i));
            values.insert(values.end(), v.begin() + std::ptrdiff_t(i) * 3, v.begin() + std::ptrdiff_t(i) * 3 + 3);
        }
        const int iv = view(small ? static_cast<const void*>(idx16.data()) : static_cast<const void*>(moved.data()),
                            moved.size() * (small ? 2 : 4), 0);
        const int vv = view(values.data(), values.size() * 4, 0);
        acc = {{"componentType", kFloat},
               {"count", n},
               {"type", "VEC3"},
               {"sparse",
                {{"count", moved.size()},
                 {"indices", {{"bufferView", iv}, {"componentType", small ? kUShort : kUInt}}},
                 {"values", {{"bufferView", vv}}}}}};
    } else {
        const int dv = view(v.data(), v.size() * 4, kArrayBuffer);
        acc = {{"bufferView", dv}, {"componentType", kFloat}, {"count", n}, {"type", "VEC3"}};
    }
    if (bounds) add_bounds(acc, v, 3);
    return push_accessor(std::move(acc));
}

// The attributes (and morph targets) of the vertices `used`, in that order.
Json Writer::primitive_vertices(const GltfSceneMesh& m, const std::vector<std::uint32_t>& used, Json& targets) {
    const MeshData& d = m.data;
    const std::size_t n = used.size();
    std::vector<float> part;
    auto gather = [&](const std::vector<float>& from, std::size_t width) -> const std::vector<float>& {
        part.resize(n * width);
        for (std::size_t i = 0; i < n; ++i)
            std::copy_n(from.data() + std::size_t(used[i]) * width, width, part.data() + i * width);
        return part;
    };
    Json a = Json::object();
    a["POSITION"] = floats(gather(d.positions, 3), 3, "VEC3", kArrayBuffer, true);
    if (!d.normals.empty()) a["NORMAL"] = floats(gather(d.normals, 3), 3, "VEC3", kArrayBuffer, false);
    if (!d.uvs.empty()) a["TEXCOORD_0"] = floats(gather(d.uvs, 2), 2, "VEC2", kArrayBuffer, false);
    if (!d.uvs1.empty()) a["TEXCOORD_1"] = floats(gather(d.uvs1, 2), 2, "VEC2", kArrayBuffer, false);
    if (!d.tangents.empty()) a["TANGENT"] = floats(gather(d.tangents, 4), 4, "VEC4", kArrayBuffer, false);
    if (!d.colors.empty()) a["COLOR_0"] = floats(gather(d.colors, 4), 4, "VEC4", kArrayBuffer, false);
    if (!d.windData.empty()) a["COLOR_1"] = floats(gather(d.windData, 4), 4, "VEC4", kArrayBuffer, false);
    if (!joints_.empty()) {
        // One set of four (JOINTS_n, WEIGHTS_n), and the second only when a vertex written here follows more than four joints.
        constexpr std::size_t most = std::size_t(kSkinMaxInfluences);
        bool second = false;
        for (std::size_t i = 0; i < n && !second; ++i)
            for (std::size_t k = 4; k < most; ++k) second = second || weights_[std::size_t(used[i]) * most + k] > 0.0f;
        for (std::size_t set = 0; set < (second ? 2u : 1u); ++set) {
            std::vector<std::uint16_t> j16(n * 4);
            part.resize(n * 4);
            for (std::size_t i = 0; i < n; ++i) {
                const std::size_t from = std::size_t(used[i]) * most + set * 4;
                std::copy_n(joints_.data() + from, 4, j16.data() + i * 4);
                std::copy_n(weights_.data() + from, 4, part.data() + i * 4);
            }
            const std::string index = std::to_string(set);
            if (std::all_of(j16.begin(), j16.end(), [](std::uint16_t j) { return j < 256; })) {
                std::vector<std::uint8_t> j8(j16.size());
                std::transform(j16.begin(), j16.end(), j8.begin(), [](std::uint16_t j) { return std::uint8_t(j); });
                a["JOINTS_" + index] = accessor(j8.data(), j8.size(), kArrayBuffer, kUByte, n, "VEC4");
            } else {
                a["JOINTS_" + index] = accessor(j16.data(), j16.size() * 2, kArrayBuffer, kUShort, n, "VEC4");
            }
            a["WEIGHTS_" + index] = floats(part, 4, "VEC4", kArrayBuffer, false);
        }
    }
    targets = Json::array();
    for (const MeshMorphTarget& t : m.morphs.targets) {
        if (full()) break;
        Json tj = Json::object();
        tj["POSITION"] = delta_accessor(t.positions, used, true);
        if (!t.normals.empty()) tj["NORMAL"] = delta_accessor(t.normals, used, false);
        if (!t.tangents.empty()) tj["TANGENT"] = delta_accessor(t.tangents, used, false);
        targets.push_back(std::move(tj));
    }
    return a;
}

// Copies the mesh with unit normals and tangents; returns how many had no direction (they get +Y and +X).
std::size_t unit_directions(std::vector<float>& v, std::size_t stride, int fallbackAxis) {
    std::size_t none = 0;
    for (std::size_t i = 0; i + 2 < v.size(); i += stride) {
        const double x = v[i], y = v[i + 1], z = v[i + 2];
        const double len = x * x + y * y + z * z;
        if (len > 0.999 && len < 1.001) continue;
        if (!(len > 1e-20)) {
            ++none;
            for (int k = 0; k < 3; ++k) v[i + std::size_t(k)] = k == fallbackAxis ? 1.0f : 0.0f;
            continue;
        }
        const double l = std::sqrt(len);
        v[i] = static_cast<float>(x / l);
        v[i + 1] = static_cast<float>(y / l);
        v[i + 2] = static_cast<float>(z / l);
    }
    return none;
}

Result<Json> Writer::mesh_json(std::size_t mi) {
    const GltfSceneMesh& source = s_.meshes[mi];
    current_ = label("mesh", mi, source.name);
    // Only the two arrays that may need a repair are copied.
    GltfSceneMesh m;
    m.data.positions = source.data.positions;
    m.data.normals = source.data.normals;
    m.data.tangents = source.data.tangents;
    m.data.uvs = source.data.uvs;
    m.data.uvs1 = source.data.uvs1;
    m.data.colors = source.data.colors;
    m.data.windData = source.data.windData;
    m.morphs = source.morphs;
    const std::size_t noNormal = unit_directions(m.data.normals, 3, 1);
    const std::size_t noTangent = unit_directions(m.data.tangents, 4, 0);
    if (noNormal > 0 || noTangent > 0)
        warn(std::format("{}: {} normals and {} tangents had no direction and were set to +Y and +X", current_,
                         noNormal, noTangent));
    prepare_skinning(source, current_);
    if (m.morphs.targets.size() > std::size_t(kMorphMaxTargets))
        warn(std::format("{}: {} morph targets; the renderer draws the first {}", current_, m.morphs.targets.size(),
                         kMorphMaxTargets));

    const MeshData& d = source.data;
    const std::size_t n = d.vertex_count();
    // glTF's numbered sets start at 0 with no gap, and a texture needs the set it names: what is missing is filled, uv
    // with zeros and COLOR_0 (under the wind data in COLOR_1) with white.
    bool need0 = !d.uvs.empty() || !d.uvs1.empty(), need1 = !d.uvs1.empty();
    for (int material : source.materials) {
        if (material < 0) continue;
        for (const TextureSlot& slot : kSlots) {
            const GltfSceneTexture& t = s_.materials[std::size_t(material)].*(slot.field);
            if (t.image < 0) continue;
            need0 = true;
            need1 = need1 || t.texCoord == 1;
        }
    }
    if (need0 && d.uvs.empty()) m.data.uvs.assign(n * 2, 0.0f);
    if (need1 && d.uvs1.empty()) m.data.uvs1.assign(n * 2, 0.0f);
    if (!d.windData.empty() && d.colors.empty()) m.data.colors.assign(n * 4, 1.0f);
    std::vector<std::uint32_t> local(n, 0);  // source vertex -> 1 + its place in the primitive, 0 = not in it
    std::vector<std::uint32_t> used, indices;
    std::vector<std::uint16_t> indices16;
    Json wholeAttributes, wholeTargets, primitives = Json::array();
    for (std::size_t p = 0; p < std::max<std::size_t>(1, d.submeshes.size()); ++p) {
        std::size_t start = 0, count = index_count(d);
        if (!d.submeshes.empty()) {
            start = d.submeshes[p].start;
            count = d.submeshes[p].count == kSubmeshToEnd ? count - start : d.submeshes[p].count;
        }
        used.clear();
        indices.resize(count);
        for (std::size_t k = 0; k < count; ++k) {
            const std::uint32_t v = d.indices.empty() ? std::uint32_t(start + k) : d.indices[start + k];
            indices[k] = v;
            if (local[v] == 0) {
                local[v] = 1;
                used.push_back(v);
            }
        }
        // Asked while `indices` still counts the source's vertices.
        const bool flagged = !d.submeshes.empty() && d.submeshes[p].quads;
        const bool quads = flagged && triangles_are_quad_pairs(d.positions, indices, 0, std::uint32_t(count));
        std::sort(used.begin(), used.end());
        for (std::size_t i = 0; i < used.size(); ++i) local[used[i]] = std::uint32_t(i + 1);
        for (std::uint32_t& v : indices) v = local[v] - 1;
        for (std::uint32_t v : used) local[v] = 0;

        Json attributes, targets;
        if (used.size() == n &&
            !wholeAttributes.is_null()) {  // a second primitive over every vertex shares the first's
            attributes = wholeAttributes;
            targets = wholeTargets;
        } else {
            attributes = primitive_vertices(m, used, targets);
            if (used.size() == n) {
                wholeAttributes = attributes;
                wholeTargets = targets;
            }
        }
        int indexAccessor = -1;
        const bool inOrder = d.indices.empty() && d.submeshes.empty();
        if (!inOrder) {
            if (used.size() <= 65535) {  // 65535 itself may not be an index
                indices16.resize(indices.size());
                std::transform(indices.begin(), indices.end(), indices16.begin(),
                               [](std::uint32_t v) { return std::uint16_t(v); });
                indexAccessor =
                    accessor(indices16.data(), indices16.size() * 2, kElementBuffer, kUShort, indices.size(), "SCALAR");
            } else {
                indexAccessor =
                    accessor(indices.data(), indices.size() * 4, kElementBuffer, kUInt, indices.size(), "SCALAR");
            }
        }
        Json prim = {{"attributes", std::move(attributes)}};
        if (indexAccessor >= 0) prim["indices"] = indexAccessor;
        const int material = source.materials.empty() ? -1 : source.materials[p];
        if (material >= 0) {
            prim["material"] = material;
            const GltfSceneMaterial& mat = s_.materials[std::size_t(material)];
            bool no0 = false, no1 = false;
            for (const TextureSlot& slot : kSlots) {
                const GltfSceneTexture& t = mat.*(slot.field);
                if (t.image < 0) continue;
                if (t.texCoord == 0 && d.uvs.empty()) no0 = true;
                if (t.texCoord == 1 && d.uvs1.empty()) no1 = true;
            }
            if (no0 || no1)
                warn(std::format("{}: primitive {} has a textured material and no uv set {}; zeros were written",
                                 current_, p, no0 && no1 ? "0 nor 1" : (no0 ? "0" : "1")));
        }
        prim["mode"] = 4;
        if (!d.submeshes.empty() && !d.submeshes[p].part.empty()) {
            FA_GLTF_TRY(check_text(current_, d.submeshes[p].part, Json()));
            prim["extras"] = {{"part", d.submeshes[p].part}};
        }
        if (quads)
            prim["extras"]["quads"] = true;
        else if (flagged)
            warn(
                std::format("{}: primitive {} is marked as quads and its triangles are not quads split in two; written "
                            "as triangles",
                            current_, p));
        if (!targets.empty()) prim["targets"] = std::move(targets);
        primitives.push_back(std::move(prim));
        FA_GLTF_TRY(room());
    }
    Json mesh = Json::object();
    if (!source.name.empty()) mesh["name"] = source.name;
    mesh["primitives"] = std::move(primitives);
    Json extras = source.extras;
    if (!source.morphs.empty()) {
        Json names = Json::array(), weights = Json::array();
        for (const MeshMorphTarget& t : source.morphs.targets) {
            names.push_back(t.name);
            weights.push_back(t.defaultWeight);
        }
        mesh["weights"] = std::move(weights);
        extras["targetNames"] = std::move(names);
    }
    if (!extras.is_null()) mesh["extras"] = std::move(extras);
    return mesh;
}

Json Writer::material_json(const GltfSceneMaterial& m, const std::vector<int>& textureOf) {
    Json jm = Json::object();
    if (!m.name.empty()) jm["name"] = m.name;
    jm["pbrMetallicRoughness"] = {
        {"baseColorFactor", Json::array({m.baseColor.r, m.baseColor.g, m.baseColor.b, m.baseColor.a})},
        {"metallicFactor", m.metallic},
        {"roughnessFactor", m.roughness}};
    float r = m.emissive.r, g = m.emissive.g, b = m.emissive.b, strength = m.emissiveStrength;
    if (const float top = std::max({r, g, b}); top > 1.0f) {
        r /= top;
        g /= top;
        b /= top;
        strength *= top;
    }
    if (r != 0.0f || g != 0.0f || b != 0.0f) jm["emissiveFactor"] = Json::array({r, g, b});
    if (m.alphaMode == GltfAlphaMode::Blend) jm["alphaMode"] = "BLEND";
    if (m.alphaMode == GltfAlphaMode::Mask) {
        jm["alphaMode"] = "MASK";
        jm["alphaCutoff"] = m.alphaCutoff;
    }
    if (m.doubleSided) jm["doubleSided"] = true;
    write_gltf_material_layers(m.layers, jm, extensions_);
    if (strength != 1.0f && jm.contains("emissiveFactor")) {
        jm["extensions"]["KHR_materials_emissive_strength"] = {{"emissiveStrength", strength}};
        extensions_.insert("KHR_materials_emissive_strength");
    }
    for (const TextureSlot& slot : kSlots) {
        const GltfSceneTexture& t = m.*(slot.field);
        if (t.image < 0) continue;
        Json info = {{"index", textureOf[std::size_t(t.image)]}};
        if (t.texCoord != 0) info["texCoord"] = t.texCoord;
        if (slot.field == &GltfSceneMaterial::normalTexture && m.normalScale != 1.0f) info["scale"] = m.normalScale;
        if (slot.field == &GltfSceneMaterial::occlusionTexture && m.occlusionStrength != 1.0f)
            info["strength"] = m.occlusionStrength;
        if (slot.extension) {
            jm["extensions"][slot.extension][slot.key] = std::move(info);
            extensions_.insert(slot.extension);
        } else if (slot.field == &GltfSceneMaterial::baseColorTexture ||
                   slot.field == &GltfSceneMaterial::metallicRoughnessTexture) {
            jm["pbrMetallicRoughness"][slot.key] = std::move(info);
        } else {
            jm[slot.key] = std::move(info);
        }
    }
    if (!m.extras.is_null()) {
        if (!jm.contains("extras"))
            jm["extras"] = m.extras;
        else
            for (const auto& [key, value] : m.extras.items())
                if (!jm["extras"].contains(key)) jm["extras"][key] = value;
    }
    return jm;
}

Json Writer::clip_json(const AnimClip& clip) {
    Json samplers = Json::array(), channels = Json::array();
    for (const AnimChannel& c : clip.channels) {
        if (full()) break;
        std::string key(c.times.size() * 4, '\0');
        std::memcpy(key.data(), c.times.data(), key.size());
        auto found = times_.find(key);
        if (found == times_.end()) found = times_.emplace(std::move(key), floats(c.times, 1, "SCALAR", 0, true)).first;
        const bool cubic = c.interp == AnimInterp::CubicSpline;
        const std::size_t width = path_width(s_, c);
        int output = -1;
        if (c.path == AnimPath::Rotation) {
            std::vector<float> values = c.values;
            const std::size_t stride = cubic ? 12 : 4;
            const float* previous = nullptr;
            for (std::size_t at = cubic ? 4 : 0; at + 4 <= values.size(); at += stride) {
                float* q = &values[at];
                const double len =
                    double(q[0]) * q[0] + double(q[1]) * q[1] + double(q[2]) * q[2] + double(q[3]) * q[3];
                double scale = std::fabs(len - 1.0) > 1e-6 ? 1.0 / std::sqrt(len) : 1.0;
                // LINEAR takes the short way round: each key in the same hemisphere as the one before.
                if (c.interp == AnimInterp::Linear && previous &&
                    previous[0] * q[0] + previous[1] * q[1] + previous[2] * q[2] + previous[3] * q[3] < 0.0f)
                    scale = -scale;
                for (int k = 0; k < 4; ++k) q[k] = static_cast<float>(q[k] * scale);
                previous = q;
            }
            output = floats(values, 4, "VEC4", 0, false);
        } else if (c.path == AnimPath::Weights) {
            output = floats(c.values, 1, "SCALAR", 0, false);
        } else {
            output = floats(c.values, width, "VEC3", 0, false);
        }
        static constexpr const char* kInterp[] = {"LINEAR", "STEP", "CUBICSPLINE"};
        static constexpr const char* kPath[] = {"translation", "rotation", "scale", "weights"};
        samplers.push_back(
            {{"input", found->second}, {"output", output}, {"interpolation", kInterp[std::size_t(c.interp)]}});
        channels.push_back({{"sampler", int(samplers.size() - 1)},
                            {"target", {{"node", c.node}, {"path", kPath[std::size_t(c.path)]}}}});
    }
    Json a = Json::object();
    if (!clip.name.empty()) a["name"] = clip.name;
    a["channels"] = std::move(channels);
    a["samplers"] = std::move(samplers);
    return a;
}

Result<GltfSceneFile> Writer::write() {
    // Images and the textures over them: one per different picture.
    Json images = Json::array(), textures = Json::array();
    std::map<std::string_view, int> byBytes, byUri;
    std::vector<int> textureOf;
    for (std::size_t i = 0; i < s_.images.size(); ++i) {
        const GltfSceneImage& image = s_.images[i];
        current_ = label("image", i, image.name);
        const bool embedded = !image.bytes.empty();
        const std::string_view key =
            embedded ? std::string_view(reinterpret_cast<const char*>(image.bytes.data()), image.bytes.size())
                     : std::string_view(image.uri);
        auto& seen = embedded ? byBytes : byUri;
        if (auto it = seen.find(key); it != seen.end()) {
            textureOf.push_back(it->second);
            continue;
        }
        Json j = Json::object();
        if (!image.name.empty()) j["name"] = image.name;
        if (embedded) {
            j["bufferView"] = view(image.bytes.data(), image.bytes.size(), 0);
            j["mimeType"] = image_mime(image.bytes);
        } else {
            j["uri"] = gltf_uri(image.uri);
        }
        images.push_back(std::move(j));
        textures.push_back({{"source", int(images.size() - 1)}});
        seen.emplace(key, int(textures.size() - 1));
        textureOf.push_back(int(textures.size() - 1));
        FA_GLTF_TRY(room());
    }
    Json materials = Json::array();
    for (const GltfSceneMaterial& m : s_.materials) materials.push_back(material_json(m, textureOf));

    Json meshes = Json::array();
    for (std::size_t i = 0; i < s_.meshes.size(); ++i) {
        auto mesh = mesh_json(i);
        if (!mesh) return mesh.error();
        meshes.push_back(std::move(mesh).value());
    }

    Json skins = Json::array();
    for (std::size_t i = 0; i < s_.skins.size(); ++i) {
        const GltfSceneSkin& skin = s_.skins[i];
        current_ = label("skin", i, skin.name);
        Json j = Json::object();
        if (!skin.name.empty()) j["name"] = skin.name;
        if (!skin.inverseBind.empty()) {
            std::vector<float> m;
            m.reserve(skin.inverseBind.size() * 16);
            for (const Mat4& b : skin.inverseBind) {
                m.insert(m.end(), std::begin(b.m), std::end(b.m));
                float* row = m.data() + m.size() - 16;
                row[3] = row[7] = row[11] = 0.0f;
                row[15] = 1.0f;
            }
            j["inverseBindMatrices"] = floats(m, 16, "MAT4", 0, false);
        }
        if (skin.skeleton >= 0) j["skeleton"] = skin.skeleton;
        j["joints"] = skin.joints;
        if (!skin.extras.is_null()) j["extras"] = skin.extras;
        if (skin.joints.size() > std::size_t(kSkinMaxJoints))
            warn(std::format("{}: {} joints; the renderer draws a skin of more than {} in its bind pose", current_,
                             skin.joints.size(), kSkinMaxJoints));
        skins.push_back(std::move(j));
        FA_GLTF_TRY(room());
    }

    Json cameras = Json::array();
    for (const GltfSceneCamera& c : s_.cameras) {
        Json j = Json::object();
        if (!c.name.empty()) j["name"] = c.name;
        if (c.orthographic) {
            j["type"] = "orthographic";
            j["orthographic"] = {{"xmag", c.xmag}, {"ymag", c.ymag}, {"zfar", c.zfar}, {"znear", c.znear}};
        } else {
            j["type"] = "perspective";
            Json p = {{"yfov", c.yfov}, {"znear", c.znear}};
            if (c.zfar > 0.0f) p["zfar"] = c.zfar;
            if (c.aspectRatio > 0.0f) p["aspectRatio"] = c.aspectRatio;
            j["perspective"] = std::move(p);
        }
        if (!c.extras.is_null()) j["extras"] = c.extras;
        cameras.push_back(std::move(j));
    }
    Json lights = Json::array();
    for (const GltfSceneLight& l : s_.lights) {
        static constexpr const char* kType[] = {"directional", "point", "spot"};
        Json j = Json::object();
        if (!l.name.empty()) j["name"] = l.name;
        j["type"] = kType[std::size_t(l.type)];
        j["color"] = Json::array({l.color.r, l.color.g, l.color.b});
        j["intensity"] = l.intensity;
        if (l.type != GltfLightType::Directional && l.range > 0.0f) j["range"] = l.range;
        if (l.type == GltfLightType::Spot)
            j["spot"] = {{"innerConeAngle", l.innerCone}, {"outerConeAngle", l.outerCone}};
        if (!l.extras.is_null()) j["extras"] = l.extras;
        lights.push_back(std::move(j));
    }

    std::vector<Json> children(s_.nodes.size(), Json::array());
    Json nodes = Json::array(), roots = Json::array();
    for (std::size_t i = 0; i < s_.nodes.size(); ++i) {
        const int parent = s_.nodes[i].parent;
        (parent < 0 ? roots : children[std::size_t(parent)]).push_back(int(i));
    }
    for (std::size_t i = 0; i < s_.nodes.size(); ++i) {
        const GltfSceneNode& node = s_.nodes[i];
        Json j = Json::object();
        if (!node.name.empty()) j["name"] = node.name;
        if (!children[i].empty()) j["children"] = std::move(children[i]);
        const Vec3 t = node.translation, sc = node.scale;
        if (t != Vec3{0, 0, 0}) j["translation"] = Json::array({t.x, t.y, t.z});
        Quat q = node.rotation;
        const double len = double(q.x) * q.x + double(q.y) * q.y + double(q.z) * q.z + double(q.w) * q.w;
        if (std::fabs(len - 1.0) > 1e-6) {
            const double l = std::sqrt(len);
            q = {static_cast<float>(q.x / l), static_cast<float>(q.y / l), static_cast<float>(q.z / l),
                 static_cast<float>(q.w / l)};
        }
        if (q.x != 0.0f || q.y != 0.0f || q.z != 0.0f || q.w != 1.0f) j["rotation"] = Json::array({q.x, q.y, q.z, q.w});
        if (sc != Vec3{1, 1, 1}) j["scale"] = Json::array({sc.x, sc.y, sc.z});
        if (node.mesh >= 0) j["mesh"] = node.mesh;
        if (node.skin >= 0) j["skin"] = node.skin;
        if (node.camera >= 0) j["camera"] = node.camera;
        if (node.light >= 0) j["extensions"] = {{"KHR_lights_punctual", {{"light", node.light}}}};
        if (!node.extras.is_null()) j["extras"] = node.extras;
        nodes.push_back(std::move(j));
    }

    Json animations = Json::array();
    std::set<std::string_view> clipNames;
    for (std::size_t i = 0; i < s_.clips.size(); ++i) {
        const AnimClip& clip = s_.clips[i];
        current_ = label("clip", i, clip.name);
        if (!clip.name.empty() && !clipNames.insert(clip.name).second)
            warn(current_ + ": another clip has the same name, so only one of them can be played by name");
        if (!clip.events.empty()) warn(current_ + ": its events are not written (glTF animations have none)");
        animations.push_back(clip_json(clip));
        FA_GLTF_TRY(room());
    }
    FA_GLTF_TRY(room());

    if (!lights.empty()) extensions_.insert("KHR_lights_punctual");
    Json root = {{"asset", {{"version", "2.0"}, {"generator", "FactorIA"}}}};
    if (!extensions_.empty()) root["extensionsUsed"] = std::vector<std::string>(extensions_.begin(), extensions_.end());
    if (!lights.empty()) root["extensions"]["KHR_lights_punctual"]["lights"] = std::move(lights);
    root["scene"] = 0;
    root["scenes"] = Json::array({Json{{"nodes", std::move(roots)}}});
    auto put = [&root](const char* key, Json& list) {
        if (!list.empty()) root[key] = std::move(list);
    };
    put("nodes", nodes);
    put("meshes", meshes);
    put("skins", skins);
    put("cameras", cameras);
    put("animations", animations);
    put("materials", materials);
    put("textures", textures);
    put("images", images);
    if (!bin_.empty()) root["buffers"] = Json::array({Json{{"byteLength", bin_.size()}}});
    put("bufferViews", views_);
    put("accessors", accessors_);
    std::string json = root.dump();
    while (json.size() % 4 != 0) json += ' ';

    const std::uint64_t total =
        12 + 8 + std::uint64_t(json.size()) + (bin_.empty() ? 0 : 8 + std::uint64_t(bin_.size()));
    FA_GLTF_TRY(check_count(limits_, ImportLimit::FileBytes, total, "the whole file"));
    if (total > cap_) {
        over_ = "the whole file";
        return room().error();
    }
    std::vector<std::uint8_t>& out = out_.bytes;
    out.reserve(std::size_t(total));
    auto put32 = [&](std::uint64_t v) {
        for (int i = 0; i < 4; ++i) out.push_back(std::uint8_t(v >> (8 * i)));
    };
    put32(0x46546C67);  // "glTF"
    put32(2);
    put32(total);
    put32(json.size());
    put32(0x4E4F534A);  // "JSON"
    out.insert(out.end(), json.begin(), json.end());
    if (!bin_.empty()) {
        put32(bin_.size());
        put32(0x004E4942);  // "BIN\0"
        out.insert(out.end(), bin_.begin(), bin_.end());
    }
    if (out_.reducedVertices > 0) {
        out_.maxLostWeight = round4(lostMax_);
        out_.meanLostWeight = round4(lostSum_ / double(out_.reducedVertices));
    }
    return std::move(out_);
}

// ------------------------------------------------------------------------------------------------- axes and units

// A signed permutation of the axes: (M v)[i] = sign[i] * v[from[i]].
struct AxisMap {
    std::array<int, 3> from{0, 1, 2};
    std::array<float, 3> sign{1, 1, 1};
    float det = 1.0f;

    Vec3 apply(Vec3 v) const { return {sign[0] * v[from[0]], sign[1] * v[from[1]], sign[2] * v[from[2]]}; }
    Vec3 permute(Vec3 v) const { return {v[from[0]], v[from[1]], v[from[2]]}; }
    void points(std::vector<float>& v, std::size_t stride, float scale) const {
        for (std::size_t i = 0; i + 2 < v.size(); i += stride) {
            const Vec3 p = apply({v[i], v[i + 1], v[i + 2]}) * scale;
            v[i] = p.x;
            v[i + 1] = p.y;
            v[i + 2] = p.z;
        }
    }
    // A rotation turned into the new axes: M R M^T has the axis det * M v and the same angle.
    Quat rotation(Quat q) const {
        const Vec3 v = apply({q.x, q.y, q.z}) * det;
        return {v.x, v.y, v.z, q.w};
    }
};

Vec3 axis_vector(GltfAxis a) {
    const int i = static_cast<int>(a);
    Vec3 v;
    v[i / 2] = i % 2 == 0 ? 1.0f : -1.0f;
    return v;
}

// The rotation that takes glTF's view axes (-Z forward, +Y up) to `forward` and `up`, two perpendicular axes.
Quat view_rotation(Vec3 forward, Vec3 up) {
    const Vec3 x = cross(forward, up), y = up, z = -forward;
    const float m00 = x.x, m11 = y.y, m22 = z.z;
    Quat q;
    if (const float trace = m00 + m11 + m22; trace > 0.0f) {
        const float k = std::sqrt(trace + 1.0f) * 2.0f;
        q = {(y.z - z.y) / k, (z.x - x.z) / k, (x.y - y.x) / k, 0.25f * k};
    } else if (m00 >= m11 && m00 >= m22) {
        const float k = std::sqrt(1.0f + m00 - m11 - m22) * 2.0f;
        q = {0.25f * k, (y.x + x.y) / k, (z.x + x.z) / k, (y.z - z.y) / k};
    } else if (m11 >= m22) {
        const float k = std::sqrt(1.0f + m11 - m00 - m22) * 2.0f;
        q = {(y.x + x.y) / k, 0.25f * k, (z.y + y.z) / k, (z.x - x.z) / k};
    } else {
        const float k = std::sqrt(1.0f + m22 - m00 - m11) * 2.0f;
        q = {(z.x + x.z) / k, (z.y + y.z) / k, 0.25f * k, (x.y - y.x) / k};
    }
    return q;
}

// Turns every triangle round. A quad (a, b, c)(a, c, d) becomes (a, c, b)(a, d, c), so its two triangles also change
// places to stay the (x, y, z)(x, z, w) a submesh marked as quads holds.
void reverse_triangles(MeshData& d) {
    std::set<std::size_t> quads;  // where each quad's six indices start
    for (const MeshSubmesh& sm : d.submeshes) {
        if (!sm.quads || sm.start > d.indices.size()) continue;
        const std::size_t count = sm.count == kSubmeshToEnd ? d.indices.size() - sm.start : std::size_t(sm.count);
        if (count > d.indices.size() - sm.start ||
            !triangles_are_quad_pairs(d.positions, d.indices, sm.start, std::uint32_t(count)))
            continue;
        for (std::size_t k = sm.start; k < sm.start + count; k += 6) quads.insert(k);
    }
    // A quad that another submesh holds only half of stays where it is: moving it would change what that one draws.
    for (const MeshSubmesh& sm : d.submeshes) {
        const std::size_t end = sm.count == kSubmeshToEnd ? d.indices.size() : std::size_t(sm.start) + sm.count;
        for (std::size_t edge : {std::size_t(sm.start), end})
            if (edge >= 3) quads.erase(edge - 3);
    }
    for (std::size_t i = 0; i + 2 < d.indices.size(); i += 3) std::swap(d.indices[i + 1], d.indices[i + 2]);
    for (std::size_t k : quads) {
        const auto first = d.indices.begin() + std::ptrdiff_t(k);
        std::swap_ranges(first, first + 3, first + 3);
    }
}

}  // namespace

Result<GltfSceneFile> write_gltf_scene(const GltfScene& scene, const GltfSceneOptions& options) {
    if (auto ok = check_scene(scene, options.limits); !ok) return ok.error();
    return Writer(scene, options.limits).write();
}

Result<void> convert_gltf_scene(GltfScene& scene, const GltfSceneAxes& source) {
    for (GltfAxis a : {source.up, source.forward, source.cameraForward, source.cameraUp, source.lightForward})
        if (a > GltfAxis::NegZ) return fail("an axis is not one of the six", "Use a GltfAxis value.");
    const Vec3 up = axis_vector(source.up), forward = axis_vector(source.forward);
    const Vec3 cameraForward = axis_vector(source.cameraForward), cameraUp = axis_vector(source.cameraUp);
    if (dot(up, forward) != 0.0f)
        return fail("the up and forward axes are on the same line", "Pick two perpendicular axes.");
    if (dot(cameraForward, cameraUp) != 0.0f)
        return fail("the camera's forward and up axes are on the same line", "Pick two perpendicular axes.");
    const float unit = source.metresPerUnit;
    if (!finite(unit) || !(unit > 0.0f))
        return fail("metresPerUnit is not a positive number", "1 for metres, 0.01 for centimetres.");

    // The model's right hand side: cross(forward, up) in a right-handed system, the opposite in a left-handed one.
    const Vec3 right = cross(forward, up) * (source.leftHanded ? -1.0f : 1.0f);
    // glTF: up +Y, front +Z, the model's right -X. Row i of M is the source direction that becomes axis i.
    const std::array<Vec3, 3> rows = {-right, up, forward};
    AxisMap m;
    for (int i = 0; i < 3; ++i)
        for (int k = 0; k < 3; ++k)
            if (rows[std::size_t(i)][k] != 0.0f) {
                m.from[std::size_t(i)] = k;
                m.sign[std::size_t(i)] = rows[std::size_t(i)][k] > 0.0f ? 1.0f : -1.0f;
            }
    m.det = dot(cross(rows[0], rows[1]), rows[2]) > 0.0f ? 1.0f : -1.0f;
    const bool reverse = (m.det < 0.0f) != source.reversedWinding;

    for (GltfSceneNode& node : scene.nodes) {
        node.translation = m.apply(node.translation) * unit;
        node.rotation = m.rotation(node.rotation);
        node.scale = m.permute(node.scale);
    }
    for (GltfSceneMesh& mesh : scene.meshes) {
        MeshData& d = mesh.data;
        m.points(d.positions, 3, unit);
        m.points(d.normals, 3, 1.0f);
        m.points(d.tangents, 4, 1.0f);
        for (std::size_t i = 3; i < d.tangents.size(); i += 4) d.tangents[i] *= m.det;
        for (MeshMorphTarget& t : mesh.morphs.targets) {
            m.points(t.positions, 3, unit);
            m.points(t.normals, 3, 1.0f);
            m.points(t.tangents, 3, 1.0f);
        }
        if (!reverse) continue;
        if (d.indices.empty())
            for (std::size_t i = 0; i < d.vertex_count(); ++i) d.indices.push_back(std::uint32_t(i));
        reverse_triangles(d);
    }
    for (GltfSceneSkin& skin : scene.skins)
        for (Mat4& b : skin.inverseBind) {
            const Mat4 in = b;
            for (int c = 0; c < 3; ++c)
                for (int r = 0; r < 3; ++r)
                    b.m[c * 4 + r] = m.sign[std::size_t(r)] * m.sign[std::size_t(c)] *
                                     in.m[m.from[std::size_t(c)] * 4 + m.from[std::size_t(r)]];
            const Vec3 t = m.apply({in.m[12], in.m[13], in.m[14]}) * unit;
            b.m[12] = t.x;
            b.m[13] = t.y;
            b.m[14] = t.z;
        }
    for (AnimClip& clip : scene.clips)
        for (AnimChannel& c : clip.channels) {
            if (c.path == AnimPath::Translation) {
                m.points(c.values, 3, unit);
            } else if (c.path == AnimPath::Rotation) {
                for (std::size_t i = 0; i + 3 < c.values.size(); i += 4) {
                    const Quat q = m.rotation({c.values[i], c.values[i + 1], c.values[i + 2], c.values[i + 3]});
                    c.values[i] = q.x;
                    c.values[i + 1] = q.y;
                    c.values[i + 2] = q.z;
                }
            } else if (c.path == AnimPath::Scale) {
                for (std::size_t i = 0; i + 2 < c.values.size(); i += 3) {
                    const Vec3 v = m.permute({c.values[i], c.values[i + 1], c.values[i + 2]});
                    c.values[i] = v.x;
                    c.values[i + 1] = v.y;
                    c.values[i + 2] = v.z;
                }
            }
        }
    for (GltfSceneCamera& c : scene.cameras) {
        c.xmag *= unit;
        c.ymag *= unit;
        c.znear *= unit;
        c.zfar *= unit;
    }
    for (GltfSceneLight& l : scene.lights) l.range *= unit;
    for (GltfSceneMaterial& material : scene.materials) {
        material.layers.thickness *= unit;
        material.layers.attenuationDistance *= unit;
    }

    // Cameras and lights point along -Z in glTF: where the source's do not, a child node turns them.
    const Quat cameraTurn = view_rotation(m.apply(cameraForward), m.apply(cameraUp));
    const Vec3 shine = m.apply(axis_vector(source.lightForward));
    const Quat lightTurn = view_rotation(shine, std::fabs(shine.y) < 0.5f ? Vec3{0, 1, 0} : Vec3{0, 0, 1});
    auto identity = [](Quat q) { return q.x == 0.0f && q.y == 0.0f && q.z == 0.0f; };
    const std::size_t count = scene.nodes.size();
    for (std::size_t i = 0; i < count; ++i) {
        auto move = [&](int GltfSceneNode::* what, Quat turn, const char* kind) {
            if (scene.nodes[i].*what < 0 || identity(turn)) return;
            GltfSceneNode child;
            child.name = scene.nodes[i].name.empty() ? std::string(kind) : scene.nodes[i].name + " " + kind;
            child.parent = int(i);
            child.rotation = turn;
            child.*what = scene.nodes[i].*what;
            scene.nodes[i].*what = -1;
            scene.nodes.push_back(std::move(child));
        };
        move(&GltfSceneNode::camera, cameraTurn, "camera");
        move(&GltfSceneNode::light, lightTurn, "light");
    }
    return {};
}

}  // namespace fa
