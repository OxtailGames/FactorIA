#include "fa/tooling/gltf_scene.h"

#include <cgltf.h>
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <functional>
#include <limits>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/scene/gltf_compress.h"
#include "fa/scene/animation.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/gltf_validate.h"
#include "fa/scene/skeleton.h"

using namespace fa;

namespace {

Mat4 trs(Vec3 t, Quat q, Vec3 s) {
    Mat4 r;
    const float x = q.x, y = q.y, z = q.z, w = q.w;
    const float rot[9] = {1 - 2 * (y * y + z * z), 2 * (x * y + z * w),     2 * (x * z - y * w),
                          2 * (x * y - z * w),     1 - 2 * (x * x + z * z), 2 * (y * z + x * w),
                          2 * (x * z + y * w),     2 * (y * z - x * w),     1 - 2 * (x * x + y * y)};
    for (int c = 0; c < 3; ++c)
        for (int k = 0; k < 3; ++k) r.at(c, k) = rot[c * 3 + k] * s[c];
    r.at(3, 0) = t.x;
    r.at(3, 1) = t.y;
    r.at(3, 2) = t.z;
    return r;
}

Vec3 transform(const Mat4& m, Vec3 p) {
    return {m.m[0] * p.x + m.m[4] * p.y + m.m[8] * p.z + m.m[12], m.m[1] * p.x + m.m[5] * p.y + m.m[9] * p.z + m.m[13],
            m.m[2] * p.x + m.m[6] * p.y + m.m[10] * p.z + m.m[14]};
}

Quat unit(Quat q) {
    const float l = std::sqrt(q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w);
    return {q.x / l, q.y / l, q.z / l, q.w / l};
}

std::vector<Mat4> globals(const GltfScene& s, const std::vector<GltfSceneNode>& nodes) {
    std::vector<Mat4> out(nodes.size());
    for (std::size_t i = 0; i < nodes.size(); ++i) {
        Mat4 m = trs(nodes[i].translation, unit(nodes[i].rotation), nodes[i].scale);
        for (int p = nodes[i].parent; p >= 0; p = s.nodes[std::size_t(p)].parent)
            m = trs(nodes[std::size_t(p)].translation, unit(nodes[std::size_t(p)].rotation),
                    nodes[std::size_t(p)].scale) *
                m;
        out[i] = m;
    }
    return out;
}

// Where every vertex a mesh node draws is at key `key` of clip `clip`, computed from the description itself.
std::vector<Vec3> posed_source(const GltfScene& s, std::size_t clip, std::size_t key) {
    std::vector<GltfSceneNode> nodes = s.nodes;
    std::vector<std::vector<float>> weights(s.nodes.size());
    for (std::size_t i = 0; i < nodes.size(); ++i)
        if (nodes[i].mesh >= 0)
            for (const auto& t : s.meshes[std::size_t(nodes[i].mesh)].morphs.targets)
                weights[i].push_back(t.defaultWeight);
    for (const AnimChannel& c : s.clips[clip].channels) {
        const std::size_t width = c.path == AnimPath::Rotation  ? 4
                                  : c.path == AnimPath::Weights ? weights[std::size_t(c.node)].size()
                                                                : 3;
        const std::size_t stride = c.interp == AnimInterp::CubicSpline ? width * 3 : width;
        const float* v = c.values.data() + key * stride + (c.interp == AnimInterp::CubicSpline ? width : 0);
        GltfSceneNode& n = nodes[std::size_t(c.node)];
        if (c.path == AnimPath::Translation) n.translation = {v[0], v[1], v[2]};
        if (c.path == AnimPath::Scale) n.scale = {v[0], v[1], v[2]};
        if (c.path == AnimPath::Rotation) n.rotation = {v[0], v[1], v[2], v[3]};
        if (c.path == AnimPath::Weights) weights[std::size_t(c.node)].assign(v, v + width);
    }
    const std::vector<Mat4> g = globals(s, nodes);
    std::vector<Vec3> out;
    for (std::size_t i = 0; i < nodes.size(); ++i) {
        if (nodes[i].mesh < 0) continue;
        const GltfSceneMesh& m = s.meshes[std::size_t(nodes[i].mesh)];
        const MeshData& d = m.data;
        for (std::size_t p = 0; p < std::max<std::size_t>(1, d.submeshes.size()); ++p) {
            const std::size_t start = d.submeshes.empty() ? 0 : d.submeshes[p].start;
            const std::size_t count = d.submeshes.empty() ? d.indices.size() : d.submeshes[p].count;
            for (std::size_t k = start; k < start + count; ++k) {  // corner by corner, so vertex order does not matter
                const std::size_t v = d.indices[k];
                Vec3 pos{d.positions[v * 3], d.positions[v * 3 + 1], d.positions[v * 3 + 2]};
                for (std::size_t t = 0; t < m.morphs.targets.size(); ++t) {
                    const auto& delta = m.morphs.targets[t].positions;
                    pos += Vec3{delta[v * 3], delta[v * 3 + 1], delta[v * 3 + 2]} * weights[i][t];
                }
                if (nodes[i].skin < 0) {
                    out.push_back(transform(g[i], pos));
                    continue;
                }
                const GltfSceneSkin& skin = s.skins[std::size_t(nodes[i].skin)];
                Vec3 sum{};
                for (int w = 0; w < m.influences; ++w) {
                    const std::size_t at = v * std::size_t(m.influences) + std::size_t(w);
                    if (m.weights[at] == 0.0f) continue;
                    const std::size_t j = m.joints[at];
                    sum += transform(g[std::size_t(skin.joints[j])] * skin.inverseBind[j], pos) * m.weights[at];
                }
                out.push_back(sum);
            }
        }
    }
    return out;
}

struct CgltfDeleter {
    void operator()(cgltf_data* d) const { cgltf_free(d); }
};
using Cgltf = std::unique_ptr<cgltf_data, CgltfDeleter>;

Cgltf parse(const std::vector<std::uint8_t>& bytes) {
    cgltf_options options{};
    cgltf_data* data = nullptr;
    REQUIRE(cgltf_parse(&options, bytes.data(), bytes.size(), &data) == cgltf_result_success);
    Cgltf out(data);
    REQUIRE(cgltf_load_buffers(&options, data, nullptr) == cgltf_result_success);
    REQUIRE(cgltf_validate(data) == cgltf_result_success);
    return out;
}

std::vector<float> unpack(const cgltf_accessor* a) {
    std::vector<float> v(cgltf_accessor_unpack_floats(a, nullptr, 0));
    cgltf_accessor_unpack_floats(a, v.data(), v.size());
    return v;
}

// The same from the written file: node transforms and morph weights from the engine's skeleton reader and sampler.
std::vector<Vec3> posed_file(const GltfScene& s, const std::vector<std::uint8_t>& bytes, std::size_t clip,
                             std::size_t key) {
    auto skeleton = parse_skeleton(bytes, "test.glb");
    REQUIRE(skeleton.ok());
    const Cgltf file = parse(bytes);
    const AnimClip& read = skeleton->clips[clip];
    const float time = s.clips[clip].channels[0].times[key];
    Pose pose = rest_pose(*skeleton);
    sample_clip(*skeleton, read, time, pose);
    const std::vector<Mat4> g = pose_globals(*skeleton, pose);
    std::vector<Vec3> out;
    for (std::size_t i = 0; i < s.nodes.size(); ++i) {
        const cgltf_node& node = file->nodes[i];
        if (!node.mesh) continue;
        std::vector<Mat4> palette;
        if (node.skin) palette = skin_palette(*skeleton, pose, int(node.skin - file->skins));
        for (std::size_t p = 0; p < node.mesh->primitives_count; ++p) {
            const cgltf_primitive& prim = node.mesh->primitives[p];
            std::vector<float> positions, joints, weights;
            for (std::size_t a = 0; a < prim.attributes_count; ++a) {
                const cgltf_attribute& attr = prim.attributes[a];
                if (attr.type == cgltf_attribute_type_position) positions = unpack(attr.data);
                if (attr.type == cgltf_attribute_type_joints) joints = unpack(attr.data);
                if (attr.type == cgltf_attribute_type_weights) weights = unpack(attr.data);
            }
            std::vector<std::vector<float>> deltas;
            std::vector<float> w;
            for (std::size_t t = 0; t < prim.targets_count; ++t) {
                deltas.push_back(unpack(prim.targets[t].attributes[0].data));
                const std::string name = node.mesh->target_names[t];
                float value = node.mesh->weights[t];
                for (const auto& [driven, amount] : pose.weights)
                    if (driven == name) value = amount;
                w.push_back(value);
            }
            for (std::size_t k = 0; k < prim.indices->count; ++k) {
                const std::size_t v = cgltf_accessor_read_index(prim.indices, k);
                Vec3 pos{positions[v * 3], positions[v * 3 + 1], positions[v * 3 + 2]};
                for (std::size_t t = 0; t < deltas.size(); ++t)
                    pos += Vec3{deltas[t][v * 3], deltas[t][v * 3 + 1], deltas[t][v * 3 + 2]} * w[t];
                if (!node.skin) {
                    out.push_back(transform(g[i], pos));
                    continue;
                }
                Vec3 sum{};
                for (std::size_t j = 0; j < 4; ++j)
                    sum += transform(palette[std::size_t(joints[v * 4 + j])], pos) * weights[v * 4 + j];
                out.push_back(sum);
            }
        }
    }
    return out;
}

const cgltf_accessor* attribute(const cgltf_primitive& prim, const std::string& name) {
    for (std::size_t a = 0; a < prim.attributes_count; ++a)
        if (name == prim.attributes[a].name) return prim.attributes[a].data;
    return nullptr;
}

void check_same(const std::vector<Vec3>& a, const std::vector<Vec3>& b, float tolerance) {
    REQUIRE(a.size() == b.size());
    float worst = 0.0f;
    for (std::size_t i = 0; i < a.size(); ++i) worst = std::max(worst, distance(a[i], b[i]));
    CHECK(worst <= tolerance);
}

MeshData quad_pair() {  // two quads side by side, facing +Z
    MeshData d;
    d.positions = {0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0, 2, 0, 0, 2, 1, 0};
    for (int i = 0; i < 6; ++i) {
        d.normals.insert(d.normals.end(), {0, 0, 1});
        d.tangents.insert(d.tangents.end(), {1, 0, 0, 1});
        d.uvs.insert(d.uvs.end(), {d.positions[std::size_t(i) * 3] / 2, d.positions[std::size_t(i) * 3 + 1]});
    }
    d.indices = {0, 1, 2, 0, 2, 3, 1, 4, 5, 1, 5, 2};
    return d;
}

std::vector<std::uint8_t> png(std::uint8_t shade) {
    Image image;
    image.width = image.height = 2;
    image.rgba.assign(16, shade);
    return encode_png(image);
}

std::vector<float> quat_values(const std::vector<Quat>& q) {
    std::vector<float> v;
    for (const Quat& r : q) v.insert(v.end(), {r.x, r.y, r.z, r.w});
    return v;
}

// A rig with a rotated bind pose under a scaled and mirrored parent, a skinned mesh with two primitives and two morph
// targets, a second mesh drawn by two nodes, a camera, a light and two clips.
GltfScene rig_scene() {
    GltfScene s;
    s.nodes.resize(8);
    auto node = [&](int i, const char* name, int parent, Vec3 t, Quat r = {}, Vec3 scale = {1, 1, 1}) {
        s.nodes[std::size_t(i)] = {name, parent, t, r, scale, -1, -1, -1, -1, Json()};
    };
    node(0, "hips", 5, {0.25f, 1, 0}, Quat::axis_angle_deg({0, 0, 1}, 30));  // listed before its parent
    node(1, "spine", 0, {0, 0.5f, 0.1f}, Quat::axis_angle_deg({1, 0, 0}, -20));
    node(2, "body", -1, {0, 0, 0});
    node(3, "prop", 5, {2, 0, 0}, Quat::axis_angle_deg({0, 1, 0}, 40), {1, 2, 0.5f});
    node(4, "mirrored prop", 1, {0, 1, 0}, {}, {-1, 1, 1});
    node(5, "root", -1, {0, 0, -1}, Quat::axis_angle_deg({0, 1, 0}, 15), {2, 2, 2});
    node(6, "eye", 1, {0, 0.2f, 1}, Quat::axis_angle_deg({0, 1, 0}, 180));
    node(7, "lamp", -1, {0, 3, 0}, Quat::axis_angle_deg({1, 0, 0}, -90));
    s.nodes[2].mesh = 0;
    s.nodes[2].skin = 0;
    s.nodes[3].mesh = s.nodes[4].mesh = 1;
    s.nodes[6].camera = 0;
    s.nodes[7].light = 0;
    s.cameras.push_back({"eye", false, 0.9f, 1.5f, 1, 1, 0.1f, 100.0f, Json()});
    s.lights.push_back({"sun", GltfLightType::Spot, Color(1, 0.5f, 0.25f), 20.0f, 8.0f, 0.2f, 0.6f, Json()});

    GltfSceneMesh body;
    body.name = "body";
    body.data = quad_pair();
    body.data.submeshes = {{{}, 0, 6, "", false}, {{}, 6, 6, "right", false}};
    body.materials = {0, 1};
    body.influences = 2;
    body.joints = {0, 1, 1, 0, 1, 0, 0, 1, 1, 0, 1, 0};
    body.weights = {1, 0, 0.75f, 0.25f, 0.5f, 0.5f, 0.9f, 0.1f, 1, 0, 0.25f, 0.75f};
    MeshMorphTarget smile{"smile", std::vector<float>(18, 0.0f), std::vector<float>(18, 0.0f), {}, 0.25f};
    smile.positions[5 * 3 + 2] = 0.5f;  // one vertex of six: written sparse
    MeshMorphTarget puff{"puff", std::vector<float>(18, 0.0f), {}, {}, 0.0f};
    for (std::size_t v = 0; v < 6; ++v) puff.positions[v * 3 + 2] = 0.1f * float(v);
    body.morphs.targets = {smile, puff};
    s.meshes.push_back(body);

    GltfSceneMesh prop;
    prop.name = "prop";
    prop.data = quad_pair();
    s.meshes.push_back(prop);

    GltfSceneSkin skin;
    skin.name = "rig";
    skin.joints = {1, 0};  // not in tree order
    skin.skeleton = 5;
    const std::vector<Mat4> bind = globals(s, s.nodes);
    skin.inverseBind = {bind[1].inverse(), bind[0].inverse()};
    s.skins.push_back(skin);

    s.images.push_back({"skin", png(200), ""});
    s.images.push_back({"same picture", png(200), ""});
    s.images.push_back({"bump", {}, "textures/a b.png"});
    GltfSceneMaterial m;
    m.name = "cloth";
    m.baseColor = {0.5f, 0.25f, 1, 0.75f};
    m.metallic = 0.2f;
    m.roughness = 0.7f;
    m.alphaMode = GltfAlphaMode::Mask;
    m.alphaCutoff = 0.3f;
    m.doubleSided = true;
    m.emissive = {4, 2, 0, 1};
    m.layers.clearcoat = 0.5f;
    m.layers.thickness = 2.0f;
    m.layers.hair = 0.5f;
    m.baseColorTexture = {0, 0};
    m.occlusionTexture = {1, 0};
    m.normalTexture = {2, 0};
    m.normalScale = 0.5f;
    m.sheenColorTexture = {0, 0};
    m.extras = Json{{"source", "test"}};
    s.materials.push_back(m);
    GltfSceneMaterial other;
    other.name = "glass";
    other.alphaMode = GltfAlphaMode::Blend;
    s.materials.push_back(other);

    const Quat a = Quat::axis_angle_deg({0, 0, 1}, 30), b = Quat::axis_angle_deg({1, 1, 0}, 100);
    AnimClip walk;
    walk.name = "walk";
    walk.channels = {
        {0, AnimPath::Rotation, AnimInterp::Linear, {0, 1}, quat_values({a, {-b.x, -b.y, -b.z, -b.w}}), 1, {}},
        {1, AnimPath::Translation, AnimInterp::Step, {0, 1}, {0, 0.5f, 0.1f, 0.3f, 0.6f, -0.2f}, 1, {}},
        {2, AnimPath::Weights, AnimInterp::Linear, {0, 1}, {0, 0, 1, 0.5f}, 2, {}}};
    AnimClip wave;
    wave.name = "wave";
    wave.channels = {{1,
                      AnimPath::Scale,
                      AnimInterp::CubicSpline,
                      {0, 0.5f},
                      {0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 2, 1, 1, 0, 0, 0},
                      1,
                      {}},
                     {3, AnimPath::Translation, AnimInterp::Linear, {0, 0.5f}, {2, 0, 0, 3, 1, -1}, 1, {}}};
    s.clips = {walk, wave};
    return s;
}

GltfSceneFile write(const GltfScene& s, const GltfSceneOptions& options = {}) {
    auto r = write_gltf_scene(s, options);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return std::move(r).value();
}

void check_valid(const std::vector<std::uint8_t>& bytes) {
    GltfValidateOptions options;
    const std::vector<std::uint8_t> picture = png(10);
    options.readSidecar = [&](const std::string&, std::string&) { return &picture; };
    const GltfValidateReport report = validate_gltf(bytes, "test.glb", options);
    for (const GltfFinding& f : report.findings)
        if (f.severity == "error") FAIL_CHECK(f.code << ": " << f.message);
    CHECK(report.ok());
    parse(bytes);
}

}  // namespace

TEST_CASE("gltf scene: posed vertices of the written file are those of the description") {
    const GltfScene s = rig_scene();
    const GltfSceneFile file = write(s);
    CHECK(file.warnings.empty());
    check_valid(file.bytes);
    for (std::size_t clip = 0; clip < 2; ++clip)
        for (std::size_t key = 0; key < 2; ++key) {
            CAPTURE(clip);
            CAPTURE(key);
            check_same(posed_file(s, file.bytes, clip, key), posed_source(s, clip, key), 1e-4f);
        }
    CHECK(write_gltf_scene(s)->bytes == file.bytes);
    CHECK(write_gltf_scene(rig_scene())->bytes == file.bytes);
}

TEST_CASE("gltf scene: hierarchy, shared meshes, materials, images, cameras and lights read back") {
    const GltfSceneFile file = write(rig_scene());
    const Cgltf data = parse(file.bytes);
    REQUIRE(data->nodes_count == 8);
    REQUIRE(data->scene->nodes_count == 3);  // body, root, lamp: in index order
    CHECK(data->scene->nodes[0] == &data->nodes[2]);
    CHECK(data->scene->nodes[1] == &data->nodes[5]);
    REQUIRE(data->nodes[5].children_count == 2);
    CHECK(data->nodes[5].children[0] == &data->nodes[0]);
    CHECK(data->nodes[5].children[1] == &data->nodes[3]);
    CHECK(data->nodes[3].mesh == data->nodes[4].mesh);
    CHECK(data->meshes_count == 2);
    CHECK(data->images_count == 2);  // the two equal pictures are one
    CHECK(std::string(data->images[1].uri) == "textures/a%20b.png");
    REQUIRE(data->cameras_count == 1);
    CHECK(data->cameras[0].data.perspective.zfar == 100.0f);
    REQUIRE(data->lights_count == 1);
    CHECK(data->nodes[7].light == &data->lights[0]);
    CHECK(data->lights[0].spot_outer_cone_angle == 0.6f);
    CHECK(data->meshes[0].primitives[0].attributes_count == 6);
    CHECK(data->meshes[0].primitives[0].indices->component_type == cgltf_component_type_r_16u);
    CHECK(data->meshes[0].primitives[0].attributes[0].data->count == 4);  // only the vertices it draws
    CHECK(data->meshes[0].primitives[1].targets_count == 2);
    // The two clips: the channels with equal times share one accessor, and LINEAR rotations take the short way.
    REQUIRE(data->animations_count == 2);
    CHECK(data->animations[0].samplers[0].input == data->animations[0].samplers[1].input);
    const std::vector<float> rotation = unpack(data->animations[0].samplers[0].output);
    CHECK(rotation[0] * rotation[4] + rotation[1] * rotation[5] + rotation[2] * rotation[6] +
              rotation[3] * rotation[7] >=
          0.0f);

    auto mesh = read_gltf_mesh_bytes(file.bytes, "test.glb");
    REQUIRE(mesh.ok());
    REQUIRE(mesh->targets.targets.size() == 2);
    CHECK(mesh->targets.targets[0].name == "smile");
    CHECK(mesh->targets.targets[0].defaultWeight == 0.25f);
    const auto cloth = std::find_if(mesh->materials.begin(), mesh->materials.end(),
                                    [](const MeshMaterial& m) { return m.name == "cloth"; });
    REQUIRE(cloth != mesh->materials.end());
    CHECK(cloth->clip);
    CHECK(cloth->alphaCutoff == 0.3f);
    CHECK(cloth->doubleSided);
    CHECK(cloth->roughness == 0.7f);
    CHECK(cloth->normalScale == 0.5f);
    CHECK(cloth->layers.clearcoat == 0.5f);
    CHECK(cloth->layers.hair == 0.5f);
    CHECK(cloth->emissive.r == 4.0f);  // the factor times KHR_materials_emissive_strength
    CHECK(cloth->emissive.g == 2.0f);
    CHECK(data->materials[0].emissive_strength.emissive_strength == 4.0f);
    CHECK(data->materials[0].sheen.sheen_color_texture.texture != nullptr);
    CHECK(std::string(data->materials[0].extras.data).find("factoriaHair") != std::string::npos);
    CHECK(std::string(data->materials[0].extras.data).find("\"source\"") != std::string::npos);
}

TEST_CASE("gltf scene: non-indexed geometry, large indices and more than four joints") {
    GltfScene s;
    s.nodes.resize(1);
    s.nodes[0].mesh = 0;
    GltfSceneMesh m;
    const std::size_t n = 70002;
    for (std::size_t i = 0; i < n; ++i) m.data.positions.insert(m.data.positions.end(), {float(i), float(i % 3), 0});
    s.meshes.push_back(m);
    Cgltf data = parse(write(s).bytes);
    CHECK(data->meshes[0].primitives[0].indices == nullptr);
    s.meshes[0].data.submeshes = {{{}, 0, std::uint32_t(n), "", false}};
    data = parse(write(s).bytes);
    CHECK(data->meshes[0].primitives[0].indices->component_type == cgltf_component_type_r_32u);

    GltfScene rig = rig_scene();
    for (int i = 0; i < 8; ++i) {
        GltfSceneNode bone;
        bone.parent = 1;
        rig.nodes.push_back(bone);
        rig.skins[0].joints.push_back(8 + i);
        rig.skins[0].inverseBind.push_back(Mat4{});
    }
    // Vertex 0 follows `count` joints (the last one first in the file), vertex 1 none, the others one.
    auto bind = [&](std::initializer_list<float> first) {
        GltfSceneMesh& body = rig.meshes[0];
        const std::size_t count = first.size();
        body.influences = int(count);
        body.joints.assign(6 * count, 0);
        body.weights.assign(6 * count, 0.0f);
        for (std::size_t v = 2; v < 6; ++v) body.weights[v * count] = 1.0f;
        std::size_t k = 0;
        for (float w : first) {
            body.joints[k] = std::uint32_t(count - 1 - k);
            body.weights[k] = w;
            ++k;
        }
    };
    auto set_of = [](const cgltf_primitive& prim, cgltf_attribute_type type, int index) {
        for (std::size_t a = 0; a < prim.attributes_count; ++a)
            if (prim.attributes[a].type == type && prim.attributes[a].index == index)
                return unpack(prim.attributes[a].data);
        return std::vector<float>{};
    };

    // Six joints: two sets, nothing is lost.
    bind({0.3f, 0.25f, 0.2f, 0.15f, 0.06f, 0.04f});
    GltfSceneFile file = write(rig);
    CHECK(file.reducedVertices == 0);
    CHECK(file.unweightedVertices == 1);
    CHECK(file.warnings.size() == 1);
    data = parse(file.bytes);
    {
        const cgltf_primitive& prim = data->meshes[0].primitives[0];
        const std::vector<float> j1 = set_of(prim, cgltf_attribute_type_joints, 1),
                                 w1 = set_of(prim, cgltf_attribute_type_weights, 1);
        REQUIRE(j1.size() == 16);  // the first primitive uses four of the six vertices
        REQUIRE(w1.size() == 16);
        CHECK(j1[0] == 1.0f);
        CHECK(j1[1] == 0.0f);
        CHECK(w1[0] == doctest::Approx(0.06f));
        CHECK(w1[1] == doctest::Approx(0.04f));
        CHECK(w1[2] == 0.0f);
        CHECK(w1[4] == 0.0f);  // a vertex of one joint has nothing in the second set
    }
    const auto report = validate_gltf(file.bytes, "assets/models/eight.glb", {});
    for (const GltfFinding& f : report.findings) {
        CHECK(f.code != "weights_not_normalized");
        CHECK(f.code != "too_many_influences");
        CHECK(f.code != "joint_out_of_range");
    }
    auto skeleton = parse_skeleton(file.bytes, "assets/models/eight.glb");
    REQUIRE(skeleton.ok());
    REQUIRE(!skeleton->skinVertices.empty());
    CHECK(skeleton->skinVertices[0].wide());
    CHECK(skeleton->skinVertices[0].joint(0, 4) == 1);
    CHECK(skeleton->skinVertices[0].weight(0, 5) == doctest::Approx(0.04f));

    // Quantized as an export writes it: both sets become bytes that add up to 255, and the reader gets them back.
    GltfCompressOptions quantize;
    quantize.quantize = true;
    quantize.compress = true;
    quantize.path = "assets/models/eight.glb";
    auto small =
        compress_glb(std::string_view(reinterpret_cast<const char*>(file.bytes.data()), file.bytes.size()), quantize);
    REQUIRE(small.ok());
    CHECK(small->quantized);
    auto packed =
        parse_skeleton(std::vector<std::uint8_t>(small->bytes.begin(), small->bytes.end()), "assets/models/eight.glb");
    REQUIRE(packed.ok());
    REQUIRE(!packed->skinVertices.empty());
    CHECK(packed->skinVertices[0].wide());
    float total = 0;
    for (int k = 0; k < 8; ++k) total += packed->skinVertices[0].weight(0, k);
    CHECK(total == doctest::Approx(1.0f));
    CHECK(packed->skinVertices[0].joint(0, 4) == 1);
    CHECK(packed->skinVertices[0].weight(0, 5) == doctest::Approx(0.04f).epsilon(0.15));  // a step is 1/255

    // Ten joints: the eight heaviest are written; the two of 0.03 are dropped.
    bind({0.2f, 0.15f, 0.14f, 0.12f, 0.11f, 0.1f, 0.05f, 0.03f, 0.07f, 0.03f});
    file = write(rig);
    CHECK(file.reducedVertices == 1);
    CHECK(file.maxLostWeight == doctest::Approx(0.06f));
    CHECK(file.meanLostWeight == doctest::Approx(0.06f));
    CHECK(file.warnings.size() == 2);
    data = parse(file.bytes);
    {
        const cgltf_primitive& prim = data->meshes[0].primitives[0];
        const std::vector<float> j0 = set_of(prim, cgltf_attribute_type_joints, 0),
                                 w0 = set_of(prim, cgltf_attribute_type_weights, 0),
                                 j1 = set_of(prim, cgltf_attribute_type_joints, 1),
                                 w1 = set_of(prim, cgltf_attribute_type_weights, 1);
        REQUIRE(j1.size() == 16);
        CHECK(j0[0] == 9);
        CHECK(j0[3] == 6);
        CHECK(j1[0] == 5);
        CHECK(j1[2] == 1);  // 0.07 is heavier than the 0.05 before it in the file
        CHECK(j1[3] == 3);
        CHECK(w0[0] == doctest::Approx(0.2f / 0.94f));
        float sum = 0;
        for (int k = 0; k < 4; ++k) sum += w0[std::size_t(k)] + w1[std::size_t(k)];
        CHECK(sum == doctest::Approx(1.0f));
    }

    // Four joints a vertex: one set, whatever the description declares.
    bind({0.5f, 0.5f, 0.0f, 0.0f, 0.0f, 0.0f});
    data = parse(write(rig).bytes);
    CHECK(set_of(data->meshes[0].primitives[0], cgltf_attribute_type_joints, 1).empty());
}

TEST_CASE("gltf scene: over what the renderer draws is written and warned about") {
    GltfScene s = rig_scene();
    for (int i = 0; i < 520; ++i) {
        GltfSceneNode bone;
        bone.parent = 1;
        s.skins[0].joints.push_back(int(s.nodes.size()));
        s.skins[0].inverseBind.push_back(Mat4{});
        s.nodes.push_back(bone);
    }
    s.meshes[0].joints[0] = 519;
    for (int i = 0; i < 300; ++i)
        s.meshes[0].morphs.targets.push_back({"t" + std::to_string(i), std::vector<float>(18, 0.0f), {}, {}, 0.0f});
    s.clips[0].channels.pop_back();
    const GltfSceneFile file = write(s);
    REQUIRE(file.warnings.size() == 2);
    CHECK(file.warnings[0].find("256") != std::string::npos);
    CHECK(file.warnings[1].find("512") != std::string::npos);
    const Cgltf data = parse(file.bytes);
    CHECK(data->skins[0].joints_count == 522);
    CHECK(data->meshes[0].primitives[0].targets_count == 302);
    const cgltf_accessor* joints = attribute(data->meshes[0].primitives[0], "JOINTS_0");
    REQUIRE(joints != nullptr);
    CHECK(joints->component_type == cgltf_component_type_r_16u);
    CHECK(unpack(joints)[0] == 519);
}

TEST_CASE("gltf scene: each kind of bad input is named") {
    const float nan = std::numeric_limits<float>::quiet_NaN();
    struct Case {
        const char* expect;
        std::function<void(GltfScene&)> break_it;
    };
    const Case cases[] = {
        {"no nodes", [](GltfScene& s) { s = GltfScene{}; }},
        {"parent 99", [](GltfScene& s) { s.nodes[1].parent = 99; }},
        {"parent cycle", [](GltfScene& s) { s.nodes[5].parent = 1; }},
        {"node 1 'spine'", [&](GltfScene& s) { s.nodes[1].translation.x = nan; }},
        {"quaternion", [](GltfScene& s) { s.nodes[0].rotation = {0, 0, 0, 0}; }},
        {"mesh 7", [](GltfScene& s) { s.nodes[3].mesh = 7; }},
        {"skin but no mesh", [](GltfScene& s) { s.nodes[3].skin = 0; }},
        {"not UTF-8", [](GltfScene& s) { s.nodes[0].name = "\xff"; }},
        {"positions has", [](GltfScene& s) { s.meshes[1].data.positions.pop_back(); }},
        {"normals has", [](GltfScene& s) { s.meshes[1].data.normals.pop_back(); }},
        {"uvs holds NaN", [&](GltfScene& s) { s.meshes[1].data.uvs[0] = nan; }},
        {"w = 0", [](GltfScene& s) { s.meshes[1].data.tangents[3] = 0; }},
        {"index 0 is 6", [](GltfScene& s) { s.meshes[1].data.indices[0] = 6; }},
        {"whole number of triangles", [](GltfScene& s) { s.meshes[1].data.indices.pop_back(); }},
        {"submesh 1", [](GltfScene& s) { s.meshes[0].data.submeshes[1].count = 9; }},
        {"1 entries for 2", [](GltfScene& s) { s.meshes[0].materials = {0}; }},
        {"material 9", [](GltfScene& s) { s.meshes[0].materials[0] = 9; }},
        {"repeated name", [](GltfScene& s) { s.meshes[0].morphs.targets[1].name = "smile"; }},
        {"three deltas", [](GltfScene& s) { s.meshes[0].morphs.targets[1].positions.pop_back(); }},
        {"joints and", [](GltfScene& s) { s.meshes[0].joints.pop_back(); }},
        {"negative", [](GltfScene& s) { s.meshes[0].weights[0] = -1; }},
        {"names joint 2", [](GltfScene& s) { s.meshes[0].joints[0] = 2; }},
        {"listed twice", [](GltfScene& s) { s.skins[0].joints = {1, 1}; }},
        {"different trees", [](GltfScene& s) { s.skins[0].joints = {1, 7}; }},
        {"not under the skeleton", [](GltfScene& s) { s.skins[0].skeleton = 1; }},
        {"1 inverse bind", [](GltfScene& s) { s.skins[0].inverseBind.pop_back(); }},
        {"last row", [](GltfScene& s) { s.skins[0].inverseBind[0].m[3] = 1; }},
        {"not a PNG", [](GltfScene& s) { s.images[0].bytes = {1, 2, 3}; }},
        {"relative path", [](GltfScene& s) { s.images[2].uri = "/etc/a.png"; }},
        {"one of the two", [](GltfScene& s) { s.images[2].uri.clear(); }},
        {"roughness", [](GltfScene& s) { s.materials[0].roughness = 2; }},
        {"image 9", [](GltfScene& s) { s.materials[0].normalTexture.image = 9; }},
        {"camera 0", [](GltfScene& s) { s.cameras[0].znear = 0; }},
        {"light 0", [](GltfScene& s) { s.lights[0].innerCone = 1; }},
        {"no channels", [](GltfScene& s) { s.clips[1].channels.clear(); }},
        {"names node 40", [](GltfScene& s) { s.clips[0].channels[0].node = 40; }},
        {"earlier channel", [](GltfScene& s) { s.clips[0].channels.push_back(s.clips[0].channels[0]); }},
        {"without morph targets", [](GltfScene& s) { s.clips[0].channels[2].node = 0; }},
        {"time 1", [](GltfScene& s) { s.clips[0].channels[0].times = {1, 1}; }},
        {"values for 2 keys", [](GltfScene& s) { s.clips[0].channels[0].values.pop_back(); }},
        {"has 1 keys", [](GltfScene& s) { s.clips[1].channels[0].times = {0}; }},
        {"holds NaN", [&](GltfScene& s) { s.clips[1].channels[1].values[0] = nan; }},
        {"not a rotation", [](GltfScene& s) { s.clips[0].channels[0].values.assign(8, 0.0f); }},
    };
    for (const Case& c : cases) {
        CAPTURE(c.expect);
        GltfScene s = rig_scene();
        c.break_it(s);
        const auto r = write_gltf_scene(s);
        REQUIRE(!r.ok());
        CHECK_MESSAGE(r.error().message.find(c.expect) != std::string::npos, r.error().message);
        CHECK(!r.error().hint.empty());
    }
}

TEST_CASE("gltf scene: the project's import limits are applied before the file exists") {
    const GltfScene s = rig_scene();
    auto refused = [&](auto set) {
        GltfSceneOptions options;
        set(options.limits);
        const auto r = write_gltf_scene(s, options);
        REQUIRE(!r.ok());
        CHECK(is_import_limit_error(r.error()) == true);
    };
    refused([](ImportLimits& l) { l.maxNodes = 4; });
    refused([](ImportLimits& l) { l.maxNodes = 20; });  // accessors
    refused([](ImportLimits& l) { l.maxVertices = 5; });
    refused([](ImportLimits& l) { l.maxVertices = 15; });  // all the nodes together
    GltfSceneOptions small;
    small.limits.maxFileBytes = 600;
    const auto r = write_gltf_scene(s, small);
    REQUIRE(!r.ok());
    CHECK(r.error().message.find("600") != std::string::npos);
    const GltfSceneFile file = write(s);
    small.limits.maxFileBytes = file.bytes.size();
    CHECK(write(s, small).bytes == file.bytes);
}

TEST_CASE("gltf scene: a change of axes and units does not mirror the model") {
    struct Source {
        const char* name;
        GltfSceneAxes axes;
        std::function<Vec3(Vec3)> expected;  // where a point of the source ends up
    };
    GltfSceneAxes leftHanded;  // +Y up, +Z front, left-handed, centimetres
    leftHanded.leftHanded = true;
    leftHanded.metresPerUnit = 0.01f;
    leftHanded.cameraForward = leftHanded.lightForward = GltfAxis::PosZ;
    GltfSceneAxes zUp;
    zUp.up = GltfAxis::PosZ;
    zUp.forward = GltfAxis::NegY;
    zUp.cameraForward = GltfAxis::NegZ;
    const Source sources[] = {
        {"left-handed", leftHanded, [](Vec3 p) { return Vec3{-p.x, p.y, p.z} * 0.01f; }},
        {"z up", zUp, [](Vec3 p) { return Vec3{p.x, p.z, -p.y}; }},
    };
    for (const Source& source : sources) {
        CAPTURE(source.name);
        const GltfScene original = rig_scene();
        GltfScene s = original;
        REQUIRE(convert_gltf_scene(s, source.axes).ok());
        const GltfSceneFile file = write(s);
        check_valid(file.bytes);
        for (std::size_t clip = 0; clip < 2; ++clip)
            for (std::size_t key = 0; key < 2; ++key) {
                CAPTURE(clip);
                CAPTURE(key);
                std::vector<Vec3> expected = posed_source(original, clip, key);
                for (Vec3& p : expected) p = source.expected(p);
                // the corners of a turned triangle come in another order
                if (source.axes.leftHanded)
                    for (std::size_t i = 0; i + 2 < expected.size(); i += 3)
                        std::swap(expected[i + 1], expected[i + 2]);
                check_same(posed_file(s, file.bytes, clip, key), expected, 1e-4f);
            }
        // Fronts stay fronts: every triangle's winding still agrees with its normals, and so do the tangent frames.
        for (const GltfSceneMesh& m : s.meshes) {
            const MeshData& d = m.data;
            auto at = [&](std::uint32_t v) {
                return Vec3{d.positions[v * 3], d.positions[v * 3 + 1], d.positions[v * 3 + 2]};
            };
            for (std::size_t i = 0; i < d.indices.size(); i += 3) {
                const Vec3 face =
                    cross(at(d.indices[i + 1]) - at(d.indices[i]), at(d.indices[i + 2]) - at(d.indices[i]));
                const std::size_t v = d.indices[i];
                CHECK(dot(face, {d.normals[v * 3], d.normals[v * 3 + 1], d.normals[v * 3 + 2]}) > 0.0f);
            }
            const Vec3 normal{d.normals[0], d.normals[1], d.normals[2]};
            const Vec3 tangent{d.tangents[0], d.tangents[1], d.tangents[2]};
            const Vec3 bitangent = cross(normal, tangent) * d.tangents[3];
            CHECK(distance(bitangent * (source.axes.leftHanded ? 0.01f : 1.0f), source.expected({0, 1, 0})) < 1e-5f);
        }
        // The camera and the light still point where they pointed.
        const std::vector<Mat4> before = globals(original, original.nodes), after = globals(s, s.nodes);
        auto direction = [](const Mat4& m, Vec3 axis) { return normalize(transform(m, axis) - transform(m, {})); };
        for (std::size_t i = 0; i < s.nodes.size(); ++i) {
            const bool camera = s.nodes[i].camera >= 0;
            if (!camera && s.nodes[i].light < 0) continue;
            const std::size_t owner = camera ? 6 : 7;
            const GltfAxis axis = camera ? source.axes.cameraForward : source.axes.lightForward;
            const Vec3 local = axis == GltfAxis::PosZ ? Vec3{0, 0, 1} : Vec3{0, 0, -1};
            const Vec3 expected = normalize(source.expected(direction(before[owner], local)));
            CHECK(distance(direction(after[i], {0, 0, -1}), expected) < 1e-4f);
        }
    }
    // A left hand stays a left hand: the source's right, up and front are glTF's -X, +Y and +Z.
    GltfScene hand;
    hand.nodes.resize(1);
    hand.nodes[0].mesh = 0;
    hand.meshes.resize(1);
    hand.meshes[0].data.positions = {1, 0, 0, 0, 2, 0, 0, 0, 3};
    hand.lights.resize(1);
    hand.lights[0].range = 100;
    REQUIRE(convert_gltf_scene(hand, leftHanded).ok());
    CHECK(hand.meshes[0].data.indices == std::vector<std::uint32_t>{0, 2, 1});
    CHECK(hand.meshes[0].data.positions == std::vector<float>{-0.01f, 0, 0, 0, 0.02f, 0, 0, 0, 0.03f});
    CHECK(hand.lights[0].range == doctest::Approx(1.0f));

    const GltfScene untouched = rig_scene();
    GltfScene same = untouched;
    REQUIRE(convert_gltf_scene(same, GltfSceneAxes{}).ok());
    CHECK(write(same).bytes == write(untouched).bytes);
    GltfSceneAxes parallel, noUnit;
    parallel.forward = GltfAxis::NegY;
    noUnit.metresPerUnit = 0.0f;
    for (const GltfSceneAxes& bad : {parallel, noUnit}) {
        const auto r = convert_gltf_scene(same, bad);
        REQUIRE(!r.ok());
        CHECK(!r.error().hint.empty());
    }
}

TEST_CASE("gltf scene: 200 000 nodes and a million vertices") {
    GltfScene s;
    s.nodes.resize(200000);
    for (std::size_t i = 1; i < s.nodes.size(); ++i) {
        s.nodes[i].parent = int((i - 1) / 8);
        s.nodes[i].translation = {float(i % 100), 1, 0};
    }
    s.nodes[0].mesh = 0;
    GltfSceneMesh m;
    const std::size_t side = 1000;
    for (std::size_t y = 0; y < side; ++y)
        for (std::size_t x = 0; x < side; ++x) {
            m.data.positions.insert(m.data.positions.end(), {float(x), float(y), 0});
            m.data.normals.insert(m.data.normals.end(), {0, 0, 1});
        }
    for (std::size_t y = 0; y + 1 < side; ++y)
        for (std::size_t x = 0; x + 1 < side; ++x) {
            const auto a = std::uint32_t(y * side + x), w = std::uint32_t(side);
            m.data.indices.insert(m.data.indices.end(), {a, a + 1, a + w + 1, a, a + w + 1, a + w});
        }
    s.meshes.push_back(std::move(m));
    const GltfSceneFile file = write(s);
    CHECK(file.bytes.size() > 40'000'000);
    CHECK(read_gltf_mesh_bytes(file.bytes, "big.glb").ok());
}

TEST_CASE("gltf scene: a second uv or colour set is never written without the first") {
    GltfScene s;
    s.nodes.resize(2);
    s.nodes[0].mesh = 0;
    s.nodes[1].mesh = 1;
    GltfSceneMesh sets;
    sets.data = quad_pair();
    sets.data.uvs.clear();
    for (int i = 0; i < 6; ++i) sets.data.uvs1.insert(sets.data.uvs1.end(), {0.5f, 0.25f});
    for (int i = 0; i < 6; ++i) sets.data.windData.insert(sets.data.windData.end(), {0.5f, 0, 0, 1});
    s.meshes.push_back(sets);
    GltfSceneMesh bare;
    bare.data = quad_pair();
    bare.data.uvs.clear();
    bare.data.submeshes = {{{}, 0, 6, "", false}, {{}, 6, 6, "", false}};
    bare.materials = {0, -1};
    s.meshes.push_back(bare);
    s.images.push_back({"skin", png(200), ""});
    GltfSceneMaterial m;
    m.baseColorTexture = {0, 0};
    m.occlusionTexture = {0, 1};
    s.materials.push_back(m);
    const GltfSceneFile file = write(s);
    check_valid(file.bytes);
    REQUIRE(file.warnings.size() == 1);
    CHECK(file.warnings[0].find("primitive 0") != std::string::npos);
    CHECK(file.warnings[0].find("0 nor 1") != std::string::npos);
    const Cgltf data = parse(file.bytes);
    const cgltf_primitive& a = data->meshes[0].primitives[0];
    REQUIRE(attribute(a, "TEXCOORD_0") != nullptr);
    REQUIRE(attribute(a, "COLOR_0") != nullptr);
    CHECK(unpack(attribute(a, "TEXCOORD_0")) == std::vector<float>(12, 0.0f));
    CHECK(unpack(attribute(a, "TEXCOORD_1"))[0] == 0.5f);
    CHECK(unpack(attribute(a, "COLOR_0")) == std::vector<float>(24, 1.0f));
    CHECK(unpack(attribute(a, "COLOR_1"))[0] == 0.5f);
    const cgltf_primitive& b = data->meshes[1].primitives[0];
    REQUIRE(attribute(b, "TEXCOORD_0") != nullptr);
    REQUIRE(attribute(b, "TEXCOORD_1") != nullptr);
    CHECK(unpack(attribute(b, "TEXCOORD_1")) == std::vector<float>(8, 0.0f));
}

TEST_CASE("gltf scene: joint indices glTF cannot hold are refused") {
    GltfScene s = rig_scene();
    s.nodes[2].skin = -1;  // no skinned node uses the mesh
    s.meshes[0].joints[0] = 65536;
    auto r = write_gltf_scene(s);
    REQUIRE(!r.ok());
    CHECK(r.error().message.find("joint 65536") != std::string::npos);
    s = rig_scene();
    for (std::size_t i = s.skins[0].joints.size(); i < 65537; ++i) {
        GltfSceneNode bone;
        bone.parent = 1;
        s.skins[0].joints.push_back(int(s.nodes.size()));
        s.skins[0].inverseBind.push_back(Mat4{});
        s.nodes.push_back(bone);
    }
    r = write_gltf_scene(s);
    REQUIRE(!r.ok());
    CHECK(r.error().message.find("65537 joints") != std::string::npos);
}

TEST_CASE("gltf scene: quads stay marked, also when the winding is turned round") {
    GltfScene s;
    s.nodes.resize(1);
    s.nodes[0].mesh = 0;
    GltfSceneMesh m;
    m.data = quad_pair();
    m.data.submeshes = {{{}, 0, 6, "left", true}, {{}, 6, 6, "", true}};
    s.meshes.push_back(m);
    auto marked = [](const std::vector<std::uint8_t>& bytes, std::size_t p) {
        const Cgltf data = parse(bytes);
        const cgltf_primitive& prim = data->meshes[0].primitives[p];
        return prim.extras.data && std::string(prim.extras.data).find("\"quads\"") != std::string::npos;
    };
    GltfSceneFile file = write(s);
    CHECK(file.warnings.empty());
    CHECK(marked(file.bytes, 0));
    CHECK(marked(file.bytes, 1));
    GltfSceneAxes turned;
    turned.reversedWinding = true;
    REQUIRE(convert_gltf_scene(s, turned).ok());
    CHECK(s.meshes[0].data.indices == std::vector<std::uint32_t>{0, 3, 2, 0, 2, 1, 1, 2, 5, 1, 5, 4});
    file = write(s);
    CHECK(file.warnings.empty());
    CHECK(marked(file.bytes, 0));
    CHECK(marked(file.bytes, 1));
    s.meshes[0].data.indices = {0, 1, 2, 1, 2, 3, 1, 4, 5, 1, 5, 2};
    file = write(s);
    REQUIRE(file.warnings.size() == 1);
    CHECK(file.warnings[0].find("primitive 0") != std::string::npos);
    CHECK(!marked(file.bytes, 0));
    CHECK(marked(file.bytes, 1));
}

TEST_CASE("gltf scene: morph normals, tangents and distances go through a conversion") {
    GltfScene s;
    s.nodes.resize(3);
    s.nodes[0].mesh = 0;
    s.nodes[1].camera = 0;
    s.nodes[2].light = 0;
    GltfSceneMesh m;
    m.data = quad_pair();
    MeshMorphTarget t{"bend", std::vector<float>(18, 0.0f), std::vector<float>(18, 0.0f), std::vector<float>(18, 0.0f)};
    const std::vector<float> delta = {0.5f, 0.25f, 0.125f};
    std::copy(delta.begin(), delta.end(), t.normals.begin());
    std::copy(delta.begin(), delta.end(), t.tangents.begin());
    m.morphs.targets = {t};
    s.meshes.push_back(m);
    s.cameras.push_back({"c", true, 0.8f, 0.0f, 200, 100, 10, 5000, Json()});
    s.lights.push_back({"l", GltfLightType::Point, Color(1, 1, 1), 1.0f, 800.0f, 0.0f, 0.5f, Json()});
    GltfSceneMaterial mat;
    mat.layers.thickness = 50.0f;
    mat.layers.attenuationDistance = 300.0f;
    s.materials.push_back(mat);
    s.meshes[0].materials = {0};

    GltfSceneAxes source;
    source.leftHanded = true;  // +Y up, front +Z: the source's x is mirrored
    source.metresPerUnit = 0.01f;
    REQUIRE(convert_gltf_scene(s, source).ok());
    const GltfSceneFile file = write(s);
    const Cgltf data = parse(file.bytes);
    const cgltf_morph_target& target = data->meshes[0].primitives[0].targets[0];
    REQUIRE(target.attributes_count == 3);
    for (std::size_t a = 0; a < target.attributes_count; ++a) {
        const cgltf_attribute& attr = target.attributes[a];
        if (attr.type == cgltf_attribute_type_position) continue;
        const std::vector<float> v = unpack(attr.data);
        CHECK(v[0] == -0.5f);  // directions turn, the unit does not scale them
        CHECK(v[1] == 0.25f);
        CHECK(v[2] == 0.125f);
    }
    REQUIRE(data->cameras_count == 1);
    const cgltf_camera_orthographic& camera = data->cameras[0].data.orthographic;
    CHECK(camera.xmag == doctest::Approx(2.0f));
    CHECK(camera.ymag == doctest::Approx(1.0f));
    CHECK(camera.znear == doctest::Approx(0.1f));
    CHECK(camera.zfar == doctest::Approx(50.0f));
    CHECK(data->lights[0].range == doctest::Approx(8.0f));
    CHECK(data->materials[0].volume.thickness_factor == doctest::Approx(0.5f));
    CHECK(data->materials[0].volume.attenuation_distance == doctest::Approx(3.0f));
}
