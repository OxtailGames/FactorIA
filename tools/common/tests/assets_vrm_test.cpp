// The VRM importer (assets_vrm*.cpp). Every file here is built by the little writer below, VRM 1.0 and 0.x from one
// description: no file made by a real program is part of these tests.
#include <cgltf.h>
#include <doctest.h>

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <format>
#include <functional>
#include <map>
#include <memory>
#include <string>
#include <vector>

#include "asset_test_helpers.h"
#include "assets_internal.h"
#include "fa_test_paths.h"  // FA_REPO_ROOT
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_constraints.h"
#include "fa/scene/components.h"
#include "fa/scene/face.h"
#include "fa/scene/mesh_geometry.h"
#include "fa/scene/rig3d.h"
#include "fa/scene/serialize.h"
#include "fa/scene/skeleton.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/world.h"
#include "fa/tooling/credits.h"

using namespace fa;
using namespace fa::testing;
using fa::assets_detail::import_vrm_bytes;
using fa::assets_detail::ImportOutput;
using fa::assets_detail::ImportRequest;

namespace {

// ---- the writer -------------------------------------------------------------------------------------------------

struct Bone {
    const char* name;  // the humanoid bone, or the node's own name when it is none
    int parent;
    Vec3 at;  // world position of the character facing +Z
    Quat turn{};
};

std::vector<Bone> skeleton() {
    const Quat none{};
    const Quat chest = Quat::axis_angle_deg({0, 0, 1}, 90.0f);
    const Quat arm = Quat::axis_angle_deg({0, 1, 0}, 30.0f);
    return {{"hips", -1, {0, 1.0f, 0}},
            {"spine", 0, {0, 1.15f, 0}},
            {"chest", 1, {0, 1.3f, 0}, chest},
            {"neck", 2, {0, 1.45f, 0}},
            {"head", 3, {0, 1.55f, 0}},
            {"leftUpperArm", 2, {0.15f, 1.4f, 0}, arm},
            {"leftLowerArm", 5, {0.4f, 1.4f, 0}, none},
            {"leftHand", 6, {0.65f, 1.4f, 0}},
            {"rightUpperArm", 2, {-0.15f, 1.4f, 0}},
            {"rightLowerArm", 8, {-0.4f, 1.4f, 0}},
            {"rightHand", 9, {-0.65f, 1.4f, 0}},
            {"leftUpperLeg", 0, {0.1f, 0.95f, 0}},
            {"leftLowerLeg", 11, {0.1f, 0.5f, 0}},
            {"leftFoot", 12, {0.1f, 0.05f, 0}},
            {"rightUpperLeg", 0, {-0.1f, 0.95f, 0}},
            {"rightLowerLeg", 14, {-0.1f, 0.5f, 0}},
            {"rightFoot", 15, {-0.1f, 0.05f, 0}},
            {"leftEye", 4, {0.03f, 1.6f, 0.07f}},
            {"rightEye", 4, {-0.03f, 1.6f, 0.07f}},
            {"hair1", 4, {0, 1.65f, -0.1f}},
            {"hair2", 19, {0, 1.55f, -0.1f}}};
}

constexpr int kHair1 = 19, kFaceNode = 21, kBodyNode = 22;

struct Writer {
    std::string bin;
    Json views = Json::array(), accessors = Json::array();

    int view(const std::string& data) {
        while (bin.size() % 4) bin += '\0';
        views.push_back(Json::object({{"buffer", 0}, {"byteOffset", bin.size()}, {"byteLength", data.size()}}));
        bin += data;
        return int(views.size()) - 1;
    }
    static void put(std::string& out, std::uint32_t v, int bytes) {
        for (int i = 0; i < bytes; ++i) out += char((v >> (8 * i)) & 0xFF);
    }
    int floats(const std::vector<float>& v, const char* type, int comps) {
        std::string data;
        for (const float x : v) put(data, std::bit_cast<std::uint32_t>(x), 4);
        accessors.push_back(Json::object({{"bufferView", view(data)},
                                          {"componentType", 5126},
                                          {"count", v.size() / std::size_t(comps)},
                                          {"type", type}}));
        if (comps == 3) {  // POSITION needs its bounds
            Json lo = Json::array({-10, -10, -10}), hi = Json::array({10, 10, 10});
            accessors.back()["min"] = lo;
            accessors.back()["max"] = hi;
        }
        return int(accessors.size()) - 1;
    }
    int shorts(const std::vector<int>& v, const char* type, int comps) {
        std::string data;
        for (const int x : v) put(data, std::uint32_t(x), 2);
        accessors.push_back(Json::object({{"bufferView", view(data)},
                                          {"componentType", 5123},
                                          {"count", v.size() / std::size_t(comps)},
                                          {"type", type}}));
        return int(accessors.size()) - 1;
    }
    static std::string glb(const Json& json, std::string bin) {
        std::string text = json.dump();
        while (text.size() % 4) text += ' ';
        while (bin.size() % 4) bin += '\0';
        std::string out = "glTF";
        put(out, 2, 4);
        put(out, std::uint32_t(12 + 8 + text.size() + 8 + bin.size()), 4);
        put(out, std::uint32_t(text.size()), 4);
        out += "JSON" + text;
        put(out, std::uint32_t(bin.size()), 4);
        out += std::string("BIN\0", 4) + bin;
        return out;
    }
};

Json list3(Vec3 v) { return Json::array({v.x, v.y, v.z}); }
Json xyz(Vec3 v) { return Json::object({{"x", v.x}, {"y", v.y}, {"z", v.z}}); }

using Edit = std::function<void(Json&)>;

// The character. VRM 0.x is the same model turned half around (it faces -Z), with its own extension.
std::string character(bool v1, const Edit& edit = {}, bool eight = false) {
    auto turn = [v1](Vec3 v) { return v1 ? v : Vec3{-v.x, v.y, -v.z}; };
    auto turned = [v1](Quat q) { return v1 ? q : Quat{-q.x, q.y, -q.z, q.w}; };
    const std::vector<Bone> bones = skeleton();
    Writer w;

    Json nodes = Json::array();
    std::vector<float> inverse;
    Json joints = Json::array();
    for (std::size_t i = 0; i < bones.size(); ++i) {
        const Bone& b = bones[i];
        const Vec3 at = turn(b.at);
        const Quat rot = turned(b.turn);
        Vec3 parentAt{};
        Quat parentTurn{};
        if (b.parent >= 0) {
            parentAt = turn(bones[std::size_t(b.parent)].at);
            parentTurn = turned(bones[std::size_t(b.parent)].turn);
        }
        const Vec3 local = parentTurn.conjugate().rotate(at - parentAt);
        const Quat q = parentTurn.conjugate() * rot;
        nodes.push_back(Json::object({{"name", std::string("n_") + b.name},
                                      {"translation", list3(local)},
                                      {"rotation", Json::array({q.x, q.y, q.z, q.w})}}));
        // The left forearm's bind matrix is 10 cm off its node: the rest pose shows its vertices 10 cm lower.
        const Vec3 bind = std::string(b.name) == "leftLowerArm" ? at + Vec3{0, 0.1f, 0} : at;
        const Mat4 m = (Mat4::translate(bind) * Mat4::from_quat(rot)).inverse();
        inverse.insert(inverse.end(), std::begin(m.m), std::end(m.m));
        joints.push_back(int(i));
    }
    for (std::size_t i = 0; i < bones.size(); ++i)
        if (bones[i].parent >= 0) nodes[std::size_t(bones[i].parent)]["children"].push_back(int(i));
    nodes.push_back(Json::object({{"name", "Face"}, {"mesh", 0}, {"skin", 0}}));
    nodes.push_back(Json::object({{"name", "Body"}, {"mesh", 1}, {"skin", 0}}));

    auto vertices = [&](const std::vector<Vec3>& points) {
        std::vector<float> out;
        for (const Vec3& p : points) {
            const Vec3 t = turn(p);
            out.insert(out.end(), {t.x, t.y, t.z});
        }
        return out;
    };
    auto primitive = [&](const std::vector<Vec3>& points, const std::vector<int>& follow,
                         const std::vector<float>& weights, int material) {
        const Vec3 front{0, 0, 1};
        return Json::object(
            {{"attributes", Json::object({{"POSITION", w.floats(vertices(points), "VEC3", 3)},
                                          {"NORMAL", w.floats(vertices({front, front, front}), "VEC3", 3)},
                                          {"TEXCOORD_0", w.floats({0, 0, 1, 0, 0.5f, 1}, "VEC2", 2)},
                                          {"JOINTS_0", w.shorts(follow, "VEC4", 4)},
                                          {"WEIGHTS_0", w.floats(weights, "VEC4", 4)}})},
             {"material", material}});
    };
    Json face = primitive({{-0.05f, 1.55f, 0.1f}, {0.05f, 1.55f, 0.1f}, {0, 1.65f, 0.1f}},
                          {4, 0, 0, 0, 4, 0, 0, 0, 4, 0, 0, 0}, {1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0}, 1);
    face["targets"] = Json::array();
    const Vec3 zero{};
    // The file's targets move the first vertex: down, sideways, forward, and one no expression uses.
    for (const Vec3 d : {Vec3{0, -0.02f, 0}, Vec3{0.01f, 0, 0}, Vec3{0, 0, 0.03f}, Vec3{0, 0.04f, 0}})
        face["targets"].push_back(Json::object({{"POSITION", w.floats(vertices({d, zero, zero}), "VEC3", 3)}}));
    Json body = primitive({{0.5f, 1.4f, 0}, {0.2f, 1.4f, 0}, {0, 1.0f, 0}}, {6, 0, 0, 0, 5, 0, 0, 0, 0, 1, 0, 0},
                          {1, 0, 0, 0, 1, 0, 0, 0, 0.5f, 0.5f, 0, 0}, 0);
    if (eight) {  // the first vertex follows eight joints: a second JOINTS / WEIGHTS set
        body["attributes"]["JOINTS_0"] = w.shorts({1, 2, 3, 4, 5, 0, 0, 0, 0, 1, 0, 0}, "VEC4", 4);
        body["attributes"]["WEIGHTS_0"] = w.floats({0.25f, 0.2f, 0.15f, 0.1f, 1, 0, 0, 0, 0.5f, 0.5f, 0, 0}, "VEC4", 4);
        body["attributes"]["JOINTS_1"] = w.shorts({5, 6, 7, 8, 0, 0, 0, 0, 0, 0, 0, 0}, "VEC4", 4);
        body["attributes"]["WEIGHTS_1"] = w.floats({0.1f, 0.08f, 0.07f, 0.05f, 0, 0, 0, 0, 0, 0, 0, 0}, "VEC4", 4);
    }

    const int picture = w.view(png_string(make_image(4, 4, {200, 100, 50, 255})));
    const int matrices = [&] {
        std::string data;
        for (const float x : inverse) Writer::put(data, std::bit_cast<std::uint32_t>(x), 4);
        w.accessors.push_back(Json::object(
            {{"bufferView", w.view(data)}, {"componentType", 5126}, {"count", bones.size()}, {"type", "MAT4"}}));
        return int(w.accessors.size()) - 1;
    }();

    Json gltf =
        Json::object({{"asset", Json::object({{"version", "2.0"}})},
                      {"scene", 0},
                      {"scenes", Json::array({Json::object({{"nodes", Json::array({0, kFaceNode, kBodyNode})}})})},
                      {"nodes", nodes},
                      {"skins", Json::array({Json::object({{"joints", joints}, {"inverseBindMatrices", matrices}})})}});
    gltf["meshes"] = Json::array(
        {Json::object(
             {{"name", "face"},
              {"primitives", Json::array({face})},
              {"extras", Json::object({{"targetNames", Json::array({"Fcl_A", "Fcl_Joy", "Fcl_Close", "blink"})}})}}),
         Json::object({{"name", "body"}, {"primitives", Json::array({body})}})});
    gltf["images"] = Json::array({Json::object({{"bufferView", picture}, {"mimeType", "image/png"}})});
    gltf["textures"] = Json::array({Json::object({{"source", 0}})});
    Json skin =
        Json::object({{"name", "Skin Cloth"},
                      {"pbrMetallicRoughness",
                       Json::object({{"baseColorTexture", Json::object({{"index", 0}})}, {"metallicFactor", 0}})}});
    Json eyes = Json::object({{"name", "Eyes"}});

    auto node_of = [&](const char* bone) {
        for (std::size_t i = 0; i < bones.size(); ++i)
            if (std::string(bones[i].name) == bone) return int(i);
        return -1;
    };
    const Json used = Json::array({"VRMC_vrm", "VRMC_springBone", "VRMC_materials_mtoon"});
    if (v1) {
        skin["extensions"]["VRMC_materials_mtoon"] = Json::object({{"specVersion", "1.0"},
                                                                   {"shadeColorFactor", list3({0.5f, 0.2f, 0.2f})},
                                                                   {"shadingToonyFactor", 0.95},
                                                                   {"outlineWidthMode", "worldCoordinates"},
                                                                   {"outlineWidthFactor", 0.002},
                                                                   {"outlineColorFactor", list3({0, 0, 0})}});
        Json humanoid = Json::object();
        for (std::size_t i = 0; i < bones.size(); ++i)
            if (std::strncmp(bones[i].name, "hair", 4) != 0) humanoid[bones[i].name] = Json::object({{"node", int(i)}});
        auto bind = [](int target, double weight) {
            return Json::object({{"node", kFaceNode}, {"index", target}, {"weight", weight}});
        };
        auto expression = [](Json binds) { return Json::object({{"morphTargetBinds", std::move(binds)}}); };
        Json happy = expression(Json::array({bind(1, 0.5), bind(0, 0.25)}));
        happy["materialColorBinds"] = Json::array({Json::object({{"material", 0}})});
        Json wink = expression(Json::array({bind(2, 0.5)}));
        wink["isBinary"] = true;
        auto range = [](double out) { return Json::object({{"inputMaxValue", 90}, {"outputScale", out}}); };
        Json vrm = Json::object(
            {{"specVersion", "1.0"},
             {"humanoid", Json::object({{"humanBones", humanoid}})},
             {"meta", Json::object({{"name", "Testy"},
                                    {"version", "1"},
                                    {"authors", Json::array({"Ada"})},
                                    {"licenseUrl", "https://vrm.dev/licenses/1.0/"},
                                    {"commercialUsage", "personalNonProfit"},
                                    {"allowRedistribution", false},
                                    {"modification", "prohibited"},
                                    {"creditNotation", "required"},
                                    {"thumbnailImage", 0}})},
             {"expressions",
              Json::object({{"preset", Json::object({{"aa", expression(Json::array({bind(0, 1.0)}))},
                                                     {"happy", happy},
                                                     {"blink", expression(Json::array({bind(2, 1.0)}))}})},
                            {"custom", Json::object({{"wink", wink}})}})},
             {"lookAt", Json::object({{"type", "bone"},
                                      {"rangeMapHorizontalInner", range(10)},
                                      {"rangeMapHorizontalOuter", range(8)},
                                      {"rangeMapVerticalUp", range(6)}})},
             {"firstPerson",
              Json::object({{"meshAnnotations",
                             Json::array({Json::object({{"node", kFaceNode}, {"type", "thirdPersonOnly"}})})}})}});
        Json springs = Json::object(
            {{"specVersion", "1.0"},
             {"colliders",
              Json::array(
                  {Json::object({{"node", node_of("head")},
                                 {"shape", Json::object({{"sphere", Json::object({{"offset", list3({0, 0.1f, 0})},
                                                                                  {"radius", 0.1}})}})}}),
                   Json::object(
                       {{"node", node_of("chest")},
                        {"shape", Json::object({{"capsule", Json::object({{"offset", list3({0, 0, 0})},
                                                                          {"radius", 0.08},
                                                                          {"tail", list3({0, 0.2f, 0})}})}})}})})},
             {"colliderGroups", Json::array({Json::object({{"colliders", Json::array({0, 1})}})})},
             {"springs",
              Json::array({Json::object({{"name", "hair"},
                                         {"joints", Json::array({Json::object({{"node", kHair1},
                                                                               {"hitRadius", 0.02},
                                                                               {"stiffness", 1.0},
                                                                               {"dragForce", 0.4},
                                                                               {"gravityPower", 0.5},
                                                                               {"gravityDir", list3({0, -1, 0})}}),
                                                                 Json::object({{"node", kHair1 + 1}})})},
                                         {"colliderGroups", Json::array({0})}})})}});
        gltf["extensions"] = Json::object({{"VRMC_vrm", vrm}, {"VRMC_springBone", springs}});
        gltf["extensionsUsed"] = used;
    } else {
        Json humanoid = Json::array();
        for (std::size_t i = 0; i < bones.size(); ++i)
            if (std::strncmp(bones[i].name, "hair", 4) != 0)
                humanoid.push_back(Json::object({{"bone", bones[i].name}, {"node", int(i)}}));
        auto bind = [](int target, int weight) {
            return Json::object({{"mesh", 0}, {"index", target}, {"weight", weight}});
        };
        auto group = [](const char* name, const char* preset, Json binds) {
            return Json::object({{"name", name}, {"presetName", preset}, {"binds", std::move(binds)}});
        };
        Json joy = group("Joy", "joy", Json::array({bind(1, 50), bind(0, 25)}));
        joy["materialValues"] = Json::array({Json::object({{"materialName", "Skin Cloth"}})});
        auto range = [](double out) { return Json::object({{"xRange", 90}, {"yRange", out}}); };
        Json vrm = Json::object(
            {{"humanoid", Json::object({{"humanBones", humanoid}})},
             {"meta", Json::object({{"title", "Testy"},
                                    {"author", "Ada"},
                                    {"licenseName", "CC_BY"},
                                    {"commercialUssageName", "Allow"},
                                    {"texture", 0}})},
             {"blendShapeMaster",
              Json::object(
                  {{"blendShapeGroups", Json::array({group("A", "a", Json::array({bind(0, 100)})), joy,
                                                     group("Blink", "blink", Json::array({bind(2, 100)}))})}})},
             {"firstPerson",
              Json::object({{"lookAtTypeName", "Bone"},
                            {"lookAtHorizontalInner", range(10)},
                            {"lookAtHorizontalOuter", range(8)},
                            {"lookAtVerticalUp", range(6)},
                            {"meshAnnotations",
                             Json::array({Json::object({{"mesh", 0}, {"firstPersonFlag", "ThirdPersonOnly"}})})}})},
             {"secondaryAnimation",
              Json::object(
                  {{"boneGroups", Json::array({Json::object({{"comment", "hair"},
                                                             {"stiffiness", 1.0},
                                                             {"dragForce", 0.4},
                                                             {"gravityPower", 0.5},
                                                             {"gravityDir", xyz({0, -1, 0})},
                                                             {"hitRadius", 0.02},
                                                             {"bones", Json::array({kHair1})},
                                                             {"colliderGroups", Json::array({0})}})})},
                   {"colliderGroups", Json::array({Json::object(
                                          {{"node", node_of("head")},
                                           {"colliders", Json::array({Json::object({{"offset", xyz({0, 0.1f, 0.05f})},
                                                                                    {"radius", 0.1}})})}})})}})},
             {"materialProperties",
              Json::array(
                  {Json::object({{"name", "Skin Cloth"},
                                 {"shader", "VRM/MToon"},
                                 {"floatProperties", Json::object({{"_OutlineWidthMode", 1}, {"_OutlineWidth", 0.2}})},
                                 {"vectorProperties", Json::object({{"_ShadeColor", Json::array({0.5, 0.2, 0.2, 1})}})},
                                 {"textureProperties", Json::object({{"_MainTex", 0}})}}),
                   Json::object({{"name", "Eyes"}, {"shader", "VRM_USE_GLTFSHADER"}})})}});
        gltf["extensions"] = Json::object({{"VRM", vrm}});
        gltf["extensionsUsed"] = Json::array({"VRM"});
    }
    gltf["materials"] = Json::array({skin, eyes});
    gltf["buffers"] = Json::array({Json::object({{"byteLength", (w.bin.size() + 3) / 4 * 4}})});
    gltf["bufferViews"] = w.views;
    gltf["accessors"] = w.accessors;
    if (edit) edit(gltf);
    return Writer::glb(gltf, w.bin);
}

// ---- reading what came out --------------------------------------------------------------------------------------

struct Model {
    std::shared_ptr<cgltf_data> data;
    Json json;
    std::string bytes;

    const cgltf_node& node(const std::string& name) const {
        for (std::size_t i = 0; i < data->nodes_count; ++i)
            if (data->nodes[i].name && name == data->nodes[i].name) return data->nodes[i];
        FAIL("no node " << name);
        return data->nodes[0];
    }
    Vec3 world(const std::string& name) const {
        const cgltf_node* n = &node(name);
        float m[16];
        cgltf_node_transform_world(n, m);
        return {m[12], m[13], m[14]};
    }
    std::vector<float> values(const cgltf_accessor* a) const {
        std::vector<float> out(a->count * cgltf_num_components(a->type));
        cgltf_accessor_unpack_floats(a, out.data(), out.size());
        return out;
    }
    const cgltf_primitive& primitive(const std::string& name) const { return node(name).mesh->primitives[0]; }
    std::vector<float> attribute(const std::string& mesh, cgltf_attribute_type type) const {
        const cgltf_primitive& p = primitive(mesh);
        for (std::size_t i = 0; i < p.attributes_count; ++i)
            if (p.attributes[i].type == type) return values(p.attributes[i].data);
        return {};
    }
    std::vector<float> delta(const std::string& mesh, std::size_t target) const {
        const cgltf_primitive& p = primitive(mesh);
        REQUIRE(target < p.targets_count);
        for (std::size_t i = 0; i < p.targets[target].attributes_count; ++i)
            if (p.targets[target].attributes[i].type == cgltf_attribute_type_position)
                return values(p.targets[target].attributes[i].data);
        return {};
    }
};

Model read_model(const std::string& bytes) {
    Model m;
    m.bytes = bytes;
    cgltf_options options{};
    cgltf_data* data = nullptr;
    REQUIRE(cgltf_parse(&options, m.bytes.data(), m.bytes.size(), &data) == cgltf_result_success);
    m.data = std::shared_ptr<cgltf_data>(data, cgltf_free);
    REQUIRE(cgltf_load_buffers(&options, data, nullptr) == cgltf_result_success);
    REQUIRE(cgltf_validate(data) == cgltf_result_success);
    m.json = parse_json(std::string_view(data->json, data->json_size), "out.glb").value();
    return m;
}

void check3(const std::vector<float>& v, std::size_t i, Vec3 want) {
    REQUIRE(v.size() >= (i + 1) * 3);
    CAPTURE(i);
    CHECK(v[i * 3] == doctest::Approx(want.x).epsilon(1e-4).scale(1.0));
    CHECK(v[i * 3 + 1] == doctest::Approx(want.y).epsilon(1e-4).scale(1.0));
    CHECK(v[i * 3 + 2] == doctest::Approx(want.z).epsilon(1e-4).scale(1.0));
}

void check3(const Json& j, Vec3 want) {
    REQUIRE(j.is_array());
    std::vector<float> v;
    for (const Json& x : j) v.push_back(x.get<float>());
    check3(v, 0, want);
}

bool said(const Json& warnings, const std::string& part) {
    return std::any_of(warnings.begin(), warnings.end(),
                       [&](const Json& w) { return w.get<std::string>().find(part) != std::string::npos; });
}
bool said(const std::vector<std::string>& warnings, const std::string& part) {
    return std::any_of(warnings.begin(), warnings.end(),
                       [&](const std::string& w) { return w.find(part) != std::string::npos; });
}

Json import_character(AssetsProject& p, bool v1, const char* file = "hero.vrm") {
    const std::filesystem::path source = std::filesystem::path(p.tmp.path) / file;
    write_all(source, character(v1));
    return p.ok("assets.import", Json::object({{"source", fs::path_to_utf8(source)}}));
}

Result<ImportOutput> convert(const std::string& bytes, const ImportLimits& limits = {}) {
    ImportRequest request;
    request.source = std::filesystem::path("hero.vrm");
    request.dest = "assets/models/hero.glb";
    request.limits = limits;
    return import_vrm_bytes(std::vector<std::uint8_t>(bytes.begin(), bytes.end()), request);
}

}  // namespace

// ---- the model ----------------------------------------------------------------------------------------------------

TEST_CASE("vrm: both versions face +Z with a rest pose of no turns, and show the same vertices") {
    for (const bool v1 : {true, false}) {
        CAPTURE(v1);
        AssetsProject p;
        const Json r = import_character(p, v1);
        CHECK(r["details"]["format"] == (v1 ? "vrm 1.0" : "vrm 0.x"));
        REQUIRE(p.exists("assets/models/hero.glb"));
        const Model m = read_model(read_all(p.file("assets/models/hero.glb")));

        for (std::size_t i = 0; i < m.data->nodes_count; ++i) {
            CHECK_FALSE(m.data->nodes[i].has_rotation);
            CHECK_FALSE(m.data->nodes[i].has_scale);
            CHECK_FALSE(m.data->nodes[i].has_matrix);
        }
        // The character's left is +X when it faces +Z.
        for (const Bone& b : skeleton()) {
            const Vec3 at = m.world(std::string("n_") + b.name);
            check3({at.x, at.y, at.z}, 0, b.at);
        }
        CHECK(m.world("n_leftHand").x > 0.6f);
        CHECK(m.world("n_leftEye").z > 0.0f);

        // Skinned at rest, every vertex is where the file's bind pose showed it: the forearm's is 10 cm below its
        // position in the file.
        const std::vector<float> body = m.attribute("Body", cgltf_attribute_type_position);
        check3(body, 0, {0.5f, 1.3f, 0});
        check3(body, 1, {0.2f, 1.4f, 0});
        check3(body, 2, {0, 1.0f, 0});
        check3(m.attribute("Body", cgltf_attribute_type_normal), 0, {0, 0, 1});
        const std::vector<float> weights = m.attribute("Body", cgltf_attribute_type_weights);
        CHECK(weights[0] == doctest::Approx(1.0f));
        CHECK(weights[8] == doctest::Approx(0.5f));
        CHECK(weights[9] == doctest::Approx(0.5f));

        // One skin, whose inverse bind matrices step back to their joints: the rest palette is the identity.
        REQUIRE(m.data->skins_count == 1);
        const cgltf_skin& skin = m.data->skins[0];
        CHECK(skin.joints_count == skeleton().size());
        const std::vector<float> inverse = m.values(skin.inverse_bind_matrices);
        for (std::size_t k = 0; k < skin.joints_count; ++k) {
            const Vec3 at = m.world(skin.joints[k]->name);
            check3({inverse[k * 16 + 12], inverse[k * 16 + 13], inverse[k * 16 + 14]}, 0, at * -1.0f);
            CHECK(inverse[k * 16] == doctest::Approx(1.0f));
            CHECK(inverse[k * 16 + 5] == doctest::Approx(1.0f));
        }
    }
}

TEST_CASE("vrm: a second JOINTS / WEIGHTS set reaches the .glb with its eight joints") {
    AssetsProject p;
    const std::filesystem::path source = std::filesystem::path(p.tmp.path) / "hero.vrm";
    write_all(source, character(true, {}, true));
    p.ok("assets.import", Json::object({{"source", fs::path_to_utf8(source)}}));
    const std::string bytes = read_all(p.file("assets/models/hero.glb"));
    auto sk = parse_skeleton(std::vector<std::uint8_t>(bytes.begin(), bytes.end()), "hero.glb");
    REQUIRE(sk.ok());
    const std::vector<Bone> bones = skeleton();
    const SkinVertices* body = nullptr;
    for (const SkinVertices& v : sk->skinVertices)
        if (sk->nodes[std::size_t(v.node)].name == "Body") body = &v;
    REQUIRE(body);
    REQUIRE(body->wide());
    std::map<std::string, float> got;
    for (int k = 0; k < body->influence_count(); ++k)
        if (body->weight(0, k) > 0)
            got[sk->nodes[std::size_t(sk->skins[std::size_t(body->skin)].joints[body->joint(0, k)])].name] +=
                body->weight(0, k);
    const float want[8] = {0.25f, 0.2f, 0.15f, 0.1f, 0.1f, 0.08f, 0.07f, 0.05f};
    REQUIRE(got.size() == 8);
    for (int i = 0; i < 8; ++i)
        CHECK(got["n_" + std::string(bones[std::size_t(i + 1)].name)] == doctest::Approx(want[i]));
}

TEST_CASE("vrm: the humanoid bones carry the roles of the retarget, and a clip of another humanoid plays") {
    AssetsProject p;
    const Json r = import_character(p, true);
    CHECK(r["details"]["humanoidBones"]["leftHand"] == "n_leftHand");
    const std::string bytes = read_all(p.file("assets/models/hero.glb"));
    auto sk = parse_skeleton(std::vector<std::uint8_t>(bytes.begin(), bytes.end()), "hero.glb");
    REQUIRE(sk.ok());
    auto node = [&](const std::string& name) {
        for (const SkelNode& n : sk->nodes)
            if (n.name == name) return n;
        FAIL("no node " << name);
        return SkelNode{};
    };
    CHECK(node("n_hips").role == "root");
    CHECK(node("n_spine").role == "spine");
    CHECK(node("n_spine").roleIndex == 1);
    CHECK(node("n_chest").roleIndex == 2);
    CHECK(node("n_head").role == "head");
    CHECK(node("n_leftUpperArm").role == "arm_upper");
    CHECK(node("n_leftUpperArm").side == "l");
    CHECK(node("n_rightLowerLeg").role == "shin");
    CHECK(node("n_rightLowerLeg").side == "r");
    CHECK(node("n_leftEye").role == "eye");
    CHECK(node("n_hair1").chain == "hair");
    CHECK(node("n_hair1").length == doctest::Approx(0.1f));

    write_all(p.file("assets/models/walker.model.json"),
              R"({"format":"factoria.model/1","nodes":[
                {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
                {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso"},
                {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
                {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head"},
                {"op":"box","size":[0.7,0.1,0.1],"position":[0.55,1.5,0],"part":"arm_l"},
                {"op":"box","size":[0.7,0.1,0.1],"position":[-0.55,1.5,0],"part":"arm_r"},
                {"op":"box","size":[0.14,0.9,0.14],"position":[0.11,0.45,0],"part":"leg_l"},
                {"op":"box","size":[0.14,0.9,0.14],"position":[-0.11,0.45,0],"part":"leg_r"}]})");
    p.ok("rig.create", {{"path", "assets/models/walker.rig.json"},
                        {"model", "assets/models/walker.model.json"},
                        {"template", "humanoid"}});
    p.ok("anim3d.generate",
         {{"rig", "assets/models/walker.rig.glb"}, {"kind", "walk"}, {"out", "anim/walk.anim.json"}});
    const Json moved =
        p.ok("anim3d.retarget",
             {{"path", "anim/walk.anim.json"}, {"to", "assets/models/hero.glb"}, {"out", "anim/hero_walk.anim.json"}});
    CHECK(moved["planted"].size() >= 2);
    CHECK(p.ok("anim3d.info",
               {{"path", "anim/hero_walk.anim.json"}, {"rig", "assets/models/hero.glb"}})["rigCheck"]["ok"] == true);
}

TEST_CASE("vrm: each expression is one morph target, its binds added up, and what no expression uses stays") {
    for (const bool v1 : {true, false}) {
        CAPTURE(v1);
        AssetsProject p;
        const Json r = import_character(p, v1);
        const Json want = v1 ? Json::array({"happy", "aa", "blink", "wink", "raw_blink"})
                             : Json::array({"aa", "happy", "blink", "raw_blink"});
        CHECK(r["details"]["morphTargets"] == want);
        const Model m = read_model(read_all(p.file("assets/models/hero.glb")));
        Json names;
        for (const Json& mesh : m.json["meshes"])
            if (mesh.value("name", "") == "face") names = mesh["extras"]["targetNames"];
        CHECK(names == want);
        const std::size_t happy = v1 ? 0 : 1, aa = v1 ? 1 : 0;
        check3(m.delta("Face", aa), 0, {0, -0.02f, 0});
        check3(m.delta("Face", happy), 0, {0.005f, -0.005f, 0});
        check3(m.delta("Face", happy), 1, {0, 0, 0});
        check3(m.delta("Face", 2), 0, {0, 0, 0.03f});
        check3(m.delta("Face", want.size() - 1), 0, {0, 0.04f, 0});
        CHECK(said(r["warnings"], "material colours"));
        if (v1) CHECK(said(r["warnings"], "Binary"));
    }
}

TEST_CASE("vrm: spring bones and colliders become SpringBones, and the prefab loads") {
    for (const bool v1 : {true, false}) {
        CAPTURE(v1);
        AssetsProject p;
        const Json r = import_character(p, v1);
        CHECK(r["details"]["prefab"] == "assets/models/hero.prefab.json");
        CHECK(r["details"]["springChains"] == 1);
        CHECK(r["details"]["colliders"] == (v1 ? 2 : 1));
        const Json prefab = parse_json(read_all(p.file("assets/models/hero.prefab.json")), "p").value();
        const Json& c = prefab["entity"]["components"];
        CHECK(prefab["entity"]["name"] == "Testy");
        CHECK(c["MeshRenderer"]["mesh"] == "assets/models/hero.glb");
        CHECK(c["Animator"].is_object());
        CHECK(c["Face"]["lookYawLimit"] == 10);
        CHECK(c["Face"]["lookPitchLimit"] == 6);
        const Json& chain = c["SpringBones"]["chains"][0];
        CHECK(chain["root"] == "hair");
        CHECK(chain["damping"].get<double>() == doctest::Approx(0.4));
        CHECK(chain["radius"].get<double>() == doctest::Approx(0.02));
        check3(chain["gravity"], {0, -30, 0});
        // 1.0 has one bone of 0.1; 0.x gives the last bone a 7 cm tip, so two bones of 0.085 on average.
        CHECK(chain["stiffness"].get<double>() == doctest::Approx(v1 ? 0.5338 : 0.5635).epsilon(0.001));
        const Json& colliders = c["SpringBones"]["colliders"];
        CHECK(colliders[0]["bone"] == "n_head");
        CHECK(colliders[0]["radius"].get<double>() == doctest::Approx(0.1));
        check3(colliders[0]["offset"], v1 ? Vec3{0, 0.1f, 0} : Vec3{0, 0.1f, 0.05f});
        if (v1) {  // the chest is turned 90 degrees about Z, and its collider with it
            CHECK(colliders[1]["bone"] == "n_chest");
            check3(colliders[1]["tail"], {-0.2f, 0, 0});
        }
        CHECK(r["details"]["firstPerson"] ==
              Json::array({Json::object({{"node", "Face"}, {"type", v1 ? "thirdPersonOnly" : "ThirdPersonOnly"}})}));

        const std::filesystem::path before = fs::project_root();
        fs::set_project_root(p.tmp.path / "game");
        World w;
        LoadReport report;
        const Entity root = instantiate_prefab(w, "assets/models/hero.prefab.json", kNullEntity, report);
        fs::set_project_root(before);
        REQUIRE_MESSAGE(report.ok(), report.summary());
        REQUIRE(!root.is_null());
        CHECK(w.get<SpringBones>(root) != nullptr);
        CHECK(w.get<Face>(root) != nullptr);
        CHECK(w.get<MorphWeights>(root) != nullptr);
    }
}

TEST_CASE("vrm: MToon becomes the stock toon material, with its pictures") {
    for (const bool v1 : {true, false}) {
        CAPTURE(v1);
        AssetsProject p;
        const Json r = import_character(p, v1);
        CHECK(r["details"]["toonMaterials"] == 1);
        const Json prefab = parse_json(read_all(p.file("assets/models/hero.prefab.json")), "p").value();
        const Json& assigned = prefab["entity"]["components"]["MeshRenderer"]["materials"];
        REQUIRE(assigned.size() == 1);
        const std::string path = assigned["Skin Cloth"].get<std::string>();
        REQUIRE(p.exists(path));
        CHECK(p.exists("shaders/stock_toon.surface.glsl"));
        const Json doc = parse_json(read_all(p.file(path)), path).value();
        CHECK(doc["lighting"] == "custom");
        CHECK(doc["outline"] == "world");
        CHECK(doc["params"]["outlineWidth"]["default"].get<double>() == doctest::Approx(0.002));
        const Json& shade = doc["params"]["shadeColor"]["default"];
        // 1.0 writes its colours linear, 0.x as the screen shows them.
        CHECK(shade[0].get<double>() == doctest::Approx(v1 ? 0.7354 : 0.5).epsilon(0.001));
        if (v1) CHECK(doc["params"]["shadingToony"]["default"].get<double>() == doctest::Approx(0.95));
        const Model m = read_model(read_all(p.file("assets/models/hero.glb")));
        REQUIRE(m.data->images_count == 1);
        CHECK(std::string(m.data->images[0].uri) == "hero_0.png");
        CHECK(p.exists("assets/models/hero_0.png"));
        CHECK(p.exists("assets/models/hero.thumbnail.png"));
        // A second import keeps the project's edited shader.
        write_all(p.file("shaders/stock_toon.surface.glsl"), "// mine\n");
        const std::filesystem::path source = std::filesystem::path(p.tmp.path) / "hero.vrm";
        const Json again =
            p.ok("assets.import", Json::object({{"source", fs::path_to_utf8(source)}, {"overwrite", true}}));
        CHECK(read_all(p.file("shaders/stock_toon.surface.glsl")) == "// mine\n");
        CHECK(said(again["warnings"], "was kept"));
    }
}

TEST_CASE("vrm: the licence goes into assets.json, and the export check reads it") {
    AssetsProject p;
    const Json r = import_character(p, true);
    CHECK(r["details"]["license"]["redistributionAllowed"] == false);
    CHECK(r["details"]["license"]["modificationAllowed"] == false);
    CHECK(said(r["warnings"], "redistributing"));
    CHECK(said(r["warnings"], "modifying"));
    const Json manifest = p.manifest();
    const Json& record = manifest["assets"]["assets/models/hero.glb"]["provenance"];
    CHECK(record["author"] == "Ada");
    CHECK(record["licenseId"] == "LicenseRef-VRM-1.0");
    CHECK(record["attribution"] == "Testy by Ada");
    CHECK(record["license"].get<std::string>().find("redistribution prohibited") != std::string::npos);
    CHECK_FALSE(manifest["assets"].contains("shaders/stock_toon.surface.glsl"));

    const std::vector<LicenseFinding> findings = check_asset_licenses(manifest, {"assets/models/hero.glb"}, true);
    auto found = [&](const char* kind) {
        return std::any_of(findings.begin(), findings.end(), [&](const LicenseFinding& f) { return f.kind == kind; });
    };
    CHECK(found("noRedistribution"));
    CHECK(found("noDerivatives"));
    CHECK(found("forbidsUse"));

    AssetsProject open;
    import_character(open, false);
    const Json other = open.manifest();
    CHECK(other["assets"]["assets/models/hero.glb"]["provenance"]["licenseId"] == "CC-BY-4.0");
    CHECK(check_asset_licenses(other, {"assets/models/hero.glb"}, true).empty());

    // A licence the caller gives replaces the file's.
    const std::filesystem::path source = std::filesystem::path(p.tmp.path) / "hero.vrm";
    p.ok("assets.import",
         Json::object({{"source", fs::path_to_utf8(source)}, {"overwrite", true}, {"license", "CC0-1.0"}}));
    const Json mine = p.manifest()["assets"]["assets/models/hero.glb"]["provenance"];
    CHECK(mine["license"] == "CC0-1.0");
    CHECK_FALSE(mine.contains("attribution"));
}

TEST_CASE("vrm: a .glb with the extension imports as a character, and the same file gives the same bytes") {
    AssetsProject a, b;
    const Json r = import_character(a, true, "hero.glb");
    CHECK(r["details"]["format"] == "vrm 1.0");
    import_character(b, true, "hero.glb");
    for (const Json& f : r.at("written")) {
        const std::string path = f.at("path").get<std::string>();
        CAPTURE(path);
        CHECK(without_source(read_all(a.file(path)), path) == without_source(read_all(b.file(path)), path));
    }
}

// ---- hostile files ------------------------------------------------------------------------------------------------

TEST_CASE("vrm: what is no VRM is refused with what to do") {
    const std::string plain = character(true, [](Json& j) { j.erase("extensions"); });
    const auto none = convert(plain);
    REQUIRE_FALSE(none.ok());
    CHECK(none.error().message.find("no VRM extension") != std::string::npos);
    CHECK(none.error().hint.find(".glb") != std::string::npos);
    CHECK_FALSE(convert("not a file").ok());
    const auto outside = convert(character(true, [](Json& j) { j["buffers"][0]["uri"] = "../secret.bin"; }));
    REQUIRE_FALSE(outside.ok());
    CHECK(outside.error().message.find("separate file") != std::string::npos);
}

TEST_CASE("vrm: extension values of any type are read past, never crashed on") {
    const std::vector<Json> junk{1,
                                 -1,
                                 1e300,
                                 "x",
                                 true,
                                 nullptr,
                                 Json::array(),
                                 Json::object(),
                                 Json::array({Json::array({1, 2}), "a", nullptr}),
                                 Json::object({{"node", 1e18}, {"index", -5}, {"a", Json::array()}})};
    for (const bool v1 : {true, false}) {
        const std::string root = v1 ? "/extensions/VRMC_vrm" : "/extensions/VRM";
        std::vector<std::string> places;
        if (v1)
            places = {"/extensions/VRMC_vrm/humanoid",
                      "/extensions/VRMC_vrm/humanoid/humanBones/hips",
                      "/extensions/VRMC_vrm/meta",
                      "/extensions/VRMC_vrm/meta/authors",
                      "/extensions/VRMC_vrm/meta/thumbnailImage",
                      "/extensions/VRMC_vrm/expressions",
                      "/extensions/VRMC_vrm/expressions/preset/aa/morphTargetBinds",
                      "/extensions/VRMC_vrm/expressions/preset/aa/morphTargetBinds/0",
                      "/extensions/VRMC_vrm/lookAt",
                      "/extensions/VRMC_vrm/firstPerson/meshAnnotations",
                      "/extensions/VRMC_springBone",
                      "/extensions/VRMC_springBone/colliders",
                      "/extensions/VRMC_springBone/colliders/0/shape",
                      "/extensions/VRMC_springBone/colliderGroups/0",
                      "/extensions/VRMC_springBone/springs/0",
                      "/extensions/VRMC_springBone/springs/0/joints",
                      "/extensions/VRMC_springBone/springs/0/joints/0/node",
                      "/extensions/VRMC_springBone/springs/0/colliderGroups",
                      "/nodes/6/extensions",
                      "/nodes/6/extensions/VRMC_node_constraint",
                      "/nodes/6/extensions/VRMC_node_constraint/constraint",
                      "/nodes/6/extensions/VRMC_node_constraint/constraint/roll",
                      "/nodes/6/extensions/VRMC_node_constraint/constraint/roll/source",
                      "/nodes/6/extensions/VRMC_node_constraint/constraint/roll/rollAxis",
                      "/nodes/6/extensions/VRMC_node_constraint/constraint/roll/weight",
                      "/nodes/6/extensions/VRMC_node_constraint/constraint/aim/aimAxis",
                      "/materials/0/extensions/VRMC_materials_mtoon",
                      "/materials/0/extensions/VRMC_materials_mtoon/shadeMultiplyTexture",
                      "/meshes/0/extras"};
        else
            places = {"/extensions/VRM/humanoid",
                      "/extensions/VRM/humanoid/humanBones/0",
                      "/extensions/VRM/meta",
                      "/extensions/VRM/meta/texture",
                      "/extensions/VRM/blendShapeMaster",
                      "/extensions/VRM/blendShapeMaster/blendShapeGroups/0/binds",
                      "/extensions/VRM/firstPerson",
                      "/extensions/VRM/secondaryAnimation",
                      "/extensions/VRM/secondaryAnimation/boneGroups/0",
                      "/extensions/VRM/secondaryAnimation/boneGroups/0/bones",
                      "/extensions/VRM/secondaryAnimation/colliderGroups/0",
                      "/extensions/VRM/materialProperties",
                      "/extensions/VRM/materialProperties/0/textureProperties"};
        for (const std::string& place : places) {
            CAPTURE(place);
            for (const Json& value : junk) {
                CAPTURE(value.dump());
                const auto r = convert(character(v1, [&](Json& j) { j[Json::json_pointer(place)] = value; }));
                if (!r.ok()) CHECK_FALSE(r.error().message.empty());
            }
        }
    }
}

TEST_CASE("vrm: indices out of range, loops, floods and limits") {
    const auto lost = convert(character(true, [](Json& j) {
        j["extensions"]["VRMC_vrm"]["humanoid"]["humanBones"]["hips"]["node"] = 500;
        j["extensions"]["VRMC_vrm"]["expressions"]["preset"]["aa"]["morphTargetBinds"][0]["index"] = 99;
        j["extensions"]["VRMC_springBone"]["springs"][0]["joints"][1]["node"] = 0;  // not below the first joint
    }));
    REQUIRE(lost.ok());
    CHECK(said(lost->warnings, "'hips'"));
    CHECK(said(lost->warnings, "lacks hips"));
    CHECK(said(lost->warnings, "does not have"));
    CHECK(said(lost->warnings, "not below"));

    const auto loop = convert(character(true, [](Json& j) { j["nodes"][20]["children"] = Json::array({19}); }));
    REQUIRE_FALSE(loop.ok());

    const auto joint = convert(character(true, [](Json& j) { j["skins"][0]["joints"] = Json::array({0, 1}); }));
    REQUIRE_FALSE(joint.ok());

    const auto flood = convert(character(true, [](Json& j) {
        Json& s = j["extensions"]["VRMC_springBone"];
        const Json one = s["colliders"][0];
        Json used = Json::array();
        for (int i = 0; i < 5000; ++i) {
            s["colliders"].push_back(one);
            used.push_back(i);
        }
        s["colliderGroups"][0]["colliders"] = used;
    }));
    REQUIRE(flood.ok());
    CHECK(flood->details["colliders"] == 128);
    CHECK(said(flood->warnings, "128 colliders"));

    ImportLimits small;
    small.maxVertices = 2;
    const auto big = convert(character(true), small);
    REQUIRE_FALSE(big.ok());
    CHECK(big.error().message.find("vert") != std::string::npos);
}

TEST_CASE("vrm: the whole seeds of the fuzz target import") {
    for (const char* name : {"vrm0.vrm", "vrm1.vrm"}) {
        CAPTURE(name);
        const std::filesystem::path seed = std::filesystem::path(FA_REPO_ROOT) / "tools/fuzz/corpus/vrm" / name;
        const auto r = convert(read_all(seed));
        REQUIRE_MESSAGE(r.ok(), r.error().message);
        CHECK(r->details["toonMaterials"] == 1);
        CHECK(r->details["colliders"] == 1);
        CHECK(r->details["springChains"] == 1);
    }
}

// ---- what files of the field spell differently ------------------------------------------------------------------------

namespace {

// `glb` with every `from` of its JSON text written as `to`: spellings (escapes) that the writer above never produces.
std::string respell(const std::string& glb, const std::string& from, const std::string& to) {
    std::uint32_t length = 0;
    for (int i = 0; i < 4; ++i) length |= std::uint32_t(std::uint8_t(glb[std::size_t(12 + i)])) << (8 * i);
    std::string text = glb.substr(20, length);
    for (std::size_t at = text.find(from); at != std::string::npos; at = text.find(from, at + to.size()))
        text.replace(at, from.size(), to);
    while (text.size() % 4) text += ' ';
    const std::string rest = glb.substr(20 + length);
    std::string out = "glTF";
    Writer::put(out, 2, 4);
    Writer::put(out, std::uint32_t(20 + text.size() + rest.size()), 4);
    Writer::put(out, std::uint32_t(text.size()), 4);
    return out + "JSON" + text + rest;
}

Json import_bytes(AssetsProject& p, const std::string& bytes) {
    const std::filesystem::path source = std::filesystem::path(p.tmp.path) / "hero.vrm";
    write_all(source, bytes);
    return p.ok("assets.import", Json::object({{"source", fs::path_to_utf8(source)}}));
}

Json toon_of(AssetsProject& p) {
    const Json prefab = parse_json(read_all(p.file("assets/models/hero.prefab.json")), "p").value();
    const std::string path = prefab.at("entity").at("components").at("MeshRenderer").at("materials").at("Skin Cloth");
    return parse_json(read_all(p.file(path)), path).value();
}

}  // namespace

TEST_CASE("vrm: a material name written with escapes keys the prefab as the engine reads it from the model") {
    AssetsProject p;
    // A \u escape, an escaped slash, escaped quotes and Japanese written as it is.
    import_bytes(p, respell(character(true), "\"Skin Cloth\"", "\"\\u9854 a\\/b \\\"c\\\" \xE8\x82\x8C\""));
    const std::string name = "\xE9\xA1\x94 a/b _c_ \xE8\x82\x8C";
    const Json prefab = parse_json(read_all(p.file("assets/models/hero.prefab.json")), "p").value();
    const Json& assigned = prefab.at("entity").at("components").at("MeshRenderer").at("materials");
    REQUIRE(assigned.size() == 1);
    CHECK(assigned.begin().key() == name);
    const std::filesystem::path before = fs::project_root();
    fs::set_project_root(p.tmp.path / "game");
    const auto seen = gltf_material_names("assets/models/hero.glb");
    fs::set_project_root(before);
    REQUIRE(seen.ok());
    CHECK(std::find(seen->begin(), seen->end(), name) != seen->end());
}

TEST_CASE("vrm: emission past 1, front culling, a missing shade picture and the settings that are not carried over") {
    AssetsProject p;
    const Json r = import_bytes(
        p, character(false, [](Json& j) {
            Json& m = j["extensions"]["VRM"]["materialProperties"][0];
            m["floatProperties"].update(Json::object({{"_CullMode", 1}, {"_OutlineColorMode", 1}, {"_BlendMode", 3}}));
            m["renderQueue"] = 2999;
            m["vectorProperties"].update(Json::object({{"_EmissionColor", Json::array({4, 2, 0, 1})},
                                                       {"_OutlineColor", Json::array({1, 0, 0, 1})},
                                                       {"_MainTex", Json::array({0.5, 0, 1, 1})}}));
            j["extensions"]["VRM"]["secondaryAnimation"]["boneGroups"][0]["center"] = 0;
            j["extensions"]["VRM"]["meta"]["licenseName"] = "Other";
            j["extensions"]["VRM"]["meta"].erase("commercialUssageName");
            j["extensions"]["VRM"]["firstPerson"]["meshAnnotations"] =
                Json::array({Json::object({{"mesh", 0}, {"type", "FirstPersonOnly"}})});
        }));
    const Json& w = r.at("warnings");
    CHECK(said(w, "keeps its own colour"));
    CHECK(said(w, "offset or scale"));
    CHECK(said(w, "transparentWithZWrite"));
    CHECK(said(w, "renderQueue"));
    CHECK(said(w, "\"center\" node"));
    CHECK(said(w, "does not say"));
    const Json& licence = r.at("details").at("license");
    CHECK(licence.at("redistributionAllowed") == "undetermined");
    CHECK(licence.at("modificationAllowed") == "undetermined");
    CHECK(licence.at("commercialUseAllowed") == "undetermined");
    CHECK(r.at("details").at("firstPerson").at(0).at("type") == "FirstPersonOnly");
    const Model m = read_model(read_all(p.file("assets/models/hero.glb")));
    const Json& skin = m.json.at("materials").at(0);
    CHECK(skin.at("doubleSided") == true);
    CHECK(skin.at("emissiveFactor") == Json::array({1.0, 0.5, 0.0}));
    CHECK(skin.at("extensions").at("KHR_materials_emissive_strength").at("emissiveStrength") == 4.0);
    CHECK(toon_of(p).at("textures").contains("shadeTex"));
}

TEST_CASE("vrm: 0.x thumbs take the names of 1.0, and a group of no preset is the preset it is named like") {
    AssetsProject p;
    const Json r =
        import_bytes(p, character(false, [](Json& j) {
                         Json& bones = j["extensions"]["VRM"]["humanoid"]["humanBones"];
                         bones.push_back(Json::object({{"bone", "leftThumbProximal"}, {"node", kHair1}}));
                         bones.push_back(Json::object({{"bone", "leftThumbIntermediate"}, {"node", kHair1 + 1}}));
                         j["extensions"]["VRM"]["blendShapeMaster"]["blendShapeGroups"].push_back(Json::object(
                             {{"name", "Surprised"},
                              {"presetName", "unknown"},
                              {"binds", Json::array({Json::object({{"mesh", 0}, {"index", 3}, {"weight", 100}})})}}));
                     }));
    CHECK(r.at("details").at("humanoidBones").at("leftThumbMetacarpal") == "n_hair1");
    CHECK(r.at("details").at("humanoidBones").at("leftThumbProximal") == "n_hair2");
    const Json& targets = r.at("details").at("morphTargets");
    CHECK(std::find(targets.begin(), targets.end(), Json("surprised")) != targets.end());
}

TEST_CASE("vrm: 1.0 overrides, a coloured outline, a moved draw order and the references of the licence") {
    AssetsProject p;
    const Json r = import_bytes(p, character(true, [](Json& j) {
                                    j["materials"][0]["alphaMode"] = "BLEND";
                                    Json& mtoon = j["materials"][0]["extensions"]["VRMC_materials_mtoon"];
                                    mtoon["outlineColorFactor"] = Json::array({1, 0, 0});
                                    mtoon["renderQueueOffsetNumber"] = 2;
                                    Json& vrm = j["extensions"]["VRMC_vrm"];
                                    vrm["expressions"]["preset"]["happy"]["overrideBlink"] = "block";
                                    vrm["meta"]["references"] = Json::array({"https://example.invalid/base"});
                                }));
    const Json& w = r.at("warnings");
    CHECK(said(w, "keeps its own colour"));
    CHECK(said(w, "renderQueue"));
    CHECK(said(w, "overrideBlink"));
    CHECK(r.at("details").at("license").at("references") == Json::array({"https://example.invalid/base"}));
}

TEST_CASE("vrm: joints in separate trees get a common root, and the weights the file rests targets at") {
    const auto made = convert(character(true, [](Json& j) {
        j["nodes"][4]["children"] = Json::array({17, 18});  // hair1 is no longer under the head
        j["scenes"][0]["nodes"].push_back(kHair1);
        j["meshes"][0]["weights"] = Json::array({0.5, 0, 0, 0.25});
    }));
    REQUIRE_MESSAGE(made.ok(), made.error().message);
    CHECK(said(made->warnings, "had a weight of their own"));
    AssetsProject p;
    import_bytes(p, character(true, [](Json& j) {
                     j["nodes"][4]["children"] = Json::array({17, 18});
                     j["scenes"][0]["nodes"].push_back(kHair1);
                     j["meshes"][0]["weights"] = Json::array({0.5, 0, 0, 0.25});
                 }));
    const Model m = read_model(read_all(p.file("assets/models/hero.glb")));
    REQUIRE(m.node("n_hips").parent != nullptr);
    CHECK(std::string(m.node("n_hips").parent->name) == "Root");
    CHECK(m.node("n_hair1").parent == m.node("n_hips").parent);
    const cgltf_mesh* face = m.node("Face").mesh;
    REQUIRE(face->weights_count == 5);
    CHECK(face->weights[0] == 0.0f);                    // `happy`: an expression's target rests at 0
    CHECK(face->weights[4] == doctest::Approx(0.25f));  // raw_blink, which no expression uses
}

TEST_CASE("vrm: the bind matrices of all skins count against one limit") {
    const auto many = [](int count, bool joints) {
        return character(true, [=](Json& j) {
            Json skin = j["skins"][0];
            if (!joints) skin["joints"] = Json::array();
            for (int i = 0; i < count; ++i) j["skins"].push_back(skin);
        });
    };
    ImportLimits small;
    small.maxDecompressedBytes = 100000;  // a skin's 21 matrices are 1344 bytes
    CHECK(convert(many(10, true), small).ok());
    const auto refused = convert(many(100, true), small);
    REQUIRE_FALSE(refused.ok());
    CHECK(refused.error().message.find("bind matrices") != std::string::npos);
    const auto unread = convert(many(100, false), small);  // nothing to read: nothing to count
    if (!unread.ok()) CHECK(unread.error().message.find("bind matrices") == std::string::npos);
}

// ---- node constraints ---------------------------------------------------------------------------------------------

namespace {

// The `extensions` of a node that carries one constraint of the format.
Json constrained(const char* type, int source, double weight, const char* axisKey = nullptr,
                 const char* axis = nullptr) {
    Json c = Json::object({{"source", source}, {"weight", weight}});
    if (axisKey) c[axisKey] = axis;
    Json constraint = Json::object();
    constraint[type] = std::move(c);
    Json extension = Json::object({{"specVersion", "1.0"}, {"constraint", std::move(constraint)}});
    return Json::object({{"VRMC_node_constraint", std::move(extension)}});
}

// The nodes as the file has them, posed by hand with the formulas of the format (the specification's own, on the local
// rotations L = rest * delta): what the imported model must show.
struct Original {
    std::vector<int> parent;
    std::vector<Quat> turn, rest, local;  // turn = the node's rest rotation in model space
    std::vector<Vec3> place, offset;      // its rest position in model space, and from its parent

    explicit Original(bool v1) {
        const std::vector<Bone> bones = skeleton();
        for (const Bone& b : bones) {
            parent.push_back(b.parent);
            turn.push_back(v1 ? b.turn : Quat{-b.turn.x, b.turn.y, -b.turn.z, b.turn.w});
            place.push_back(v1 ? b.at : Vec3{-b.at.x, b.at.y, -b.at.z});
        }
        for (std::size_t n = 0; n < bones.size(); ++n) {
            const int p = parent[n];
            const Quat up = p < 0 ? Quat{} : turn[std::size_t(p)];
            rest.push_back(up.conjugate() * turn[n]);
            offset.push_back(up.conjugate().rotate(place[n] - (p < 0 ? Vec3{} : place[std::size_t(p)])));
        }
        local = rest;
    }
    Quat global(int n) const { return n < 0 ? Quat{} : global(parent[std::size_t(n)]) * local[std::size_t(n)]; }
    Vec3 position(int n) const {
        const int p = parent[std::size_t(n)];
        return p < 0 ? offset[std::size_t(n)] : position(p) + global(p).rotate(offset[std::size_t(n)]);
    }
    Quat delta(int n) const { return rest[std::size_t(n)].conjugate() * local[std::size_t(n)]; }
    void blend(int d, Quat target, float weight) {
        local[std::size_t(d)] = slerp(rest[std::size_t(d)], target, weight);
    }
    void rotation(int d, int s, float weight) { blend(d, rest[std::size_t(d)] * delta(s), weight); }
    void roll(int d, int s, Vec3 axis, float weight) {
        const Quat rs = rest[std::size_t(s)], rd = rest[std::size_t(d)];
        const Quat inParent = rs * delta(s) * rs.conjugate();
        const Quat inDst = rd.conjugate() * inParent * rd;
        const Quat swing = rotation_between(axis, inDst.rotate(axis));
        blend(d, rd * swing.conjugate() * inDst, weight);
    }
    void aim(int d, int s, Vec3 axis, float weight) {
        const Quat up = global(parent[std::size_t(d)]), rd = rest[std::size_t(d)];
        const Quat turned = rotation_between((up * rd).rotate(axis), position(s) - position(d));
        blend(d, up.conjugate() * turned * up * rd, weight);
    }
};

// Model-space rotation and position of `node` of the imported skeleton under `pose`.
void posed(const SkeletonAsset& sk, const Pose& pose, int node, Quat& rot, Vec3& pos) {
    std::vector<int> path;
    for (int n = node; n >= 0; n = sk.nodes[std::size_t(n)].parent) path.push_back(n);
    rot = {};
    pos = {};
    for (std::size_t k = path.size(); k-- > 0;) {
        pos = pos + rot.rotate(pose.translation[std::size_t(path[k])]);
        rot = rot * pose.rotation[std::size_t(path[k])];
    }
}

}  // namespace

TEST_CASE("vrm: node constraints become BoneConstraints that move the bones as the format says on the file's nodes") {
    // Nodes: 3 neck, 5 leftUpperArm, 6 leftLowerArm, 7 leftHand, 9 rightLowerArm, 11 leftUpperLeg, 14 rightUpperLeg.
    // The chest is turned 90 degrees about Z and the left upper arm 30 about Y, so the rest rotations are no identity.
    const Edit edit = [](Json& j) {
        j["nodes"][3]["extensions"] = constrained("rotation", 14, 1.0);
        j["nodes"][5]["extensions"] = constrained("aim", 4, 0.5, "aimAxis", "PositiveY");
        j["nodes"][6]["extensions"] = constrained("roll", 7, 0.75, "rollAxis", "Z");
        j["nodes"][9]["extensions"] = constrained("roll", 3, 1.0, "rollAxis", "X");
        j["nodes"][11]["extensions"] = constrained("rotation", 5, 0.25);
    };
    for (const bool v1 : {true, false}) {
        CAPTURE(v1);
        AssetsProject p;
        const std::filesystem::path source = std::filesystem::path(p.tmp.path) / "hero.vrm";
        write_all(source, character(v1, edit));
        const Json r = p.ok("assets.import", Json::object({{"source", fs::path_to_utf8(source)}}));
        CHECK(r["details"]["constraints"] == 5);
        CHECK_FALSE(said(r["warnings"], "constraint"));
        const Json prefab = parse_json(read_all(p.file("assets/models/hero.prefab.json")), "p").value();
        const Json& list = prefab["entity"]["components"]["BoneConstraints"]["constraints"];
        REQUIRE(list.size() == 5);

        const std::string glb = read_all(p.file("assets/models/hero.glb"));
        const auto sk = parse_skeleton(std::vector<std::uint8_t>(glb.begin(), glb.end()), "hero.glb");
        REQUIRE_MESSAGE(sk.ok(), sk.error().message);
        std::vector<BoneConstraint> layout;
        CHECK(bone_constraints_check(list, &*sk, &layout).empty());
        REQUIRE(layout.size() == 5);

        // Turn a few nodes: the same motion on the file's nodes and on the imported ones (whose rest has no turns).
        Original file(v1);
        const Quat front = v1 ? Quat{} : Quat{0, 1, 0, 0};
        Pose pose = rest_pose(*sk);
        const std::vector<std::string> names = {"n_spine", "n_leftHand", "n_rightUpperLeg"};
        const std::vector<int> driven = {1, 7, 14};
        const std::vector<Vec3> angles = {{8, -12, 6}, {50, -25, 35}, {30, 40, -20}};
        for (std::size_t i = 0; i < driven.size(); ++i) {
            const std::size_t n = std::size_t(driven[i]);
            const Quat d = Quat::from_euler_deg(angles[i]);
            file.local[n] = file.rest[n] * d;
            const int node = sk->find_node(names[i]);
            REQUIRE(node >= 0);
            const Quat g = front * file.turn[n];
            pose.rotation[std::size_t(node)] = g * d * g.conjugate();
        }
        apply_bone_constraints(*sk, layout, pose);
        const Original unconstrained = file;
        file.rotation(3, 14, 1.0f);
        file.aim(5, 4, {0, 1, 0}, 0.5f);
        file.roll(6, 7, {0, 0, 1}, 0.75f);
        file.roll(9, 3, {1, 0, 0}, 1.0f);
        file.rotation(11, 5, 0.25f);

        const std::vector<Bone> bones = skeleton();
        for (const int n : {3, 4, 5, 6, 7, 9, 10, 11, 12}) {
            CAPTURE(n);
            const int node = sk->find_node(std::string("n_") + bones[std::size_t(n)].name);
            REQUIRE(node >= 0);
            Quat rot;
            Vec3 pos;
            posed(*sk, pose, node, rot, pos);
            const Quat want = front * (file.global(n) * file.turn[std::size_t(n)].conjugate()) * front.conjugate();
            CHECK(std::fabs(dot(rot, want)) > 0.99999f);
            const Vec3 at = front.rotate(file.position(n));
            CHECK(pos.x == doctest::Approx(at.x).epsilon(1e-4).scale(1.0));
            CHECK(pos.y == doctest::Approx(at.y).epsilon(1e-4).scale(1.0));
            CHECK(pos.z == doctest::Approx(at.z).epsilon(1e-4).scale(1.0));
        }
        for (const int n : {3, 5, 6, 9, 11}) {  // and each of them did move
            CAPTURE(n);
            CHECK(std::fabs(dot(file.local[std::size_t(n)], unconstrained.local[std::size_t(n)])) < 0.9999f);
        }
    }
}

TEST_CASE("vrm: a node constraint that cannot be used is warned about and left out") {
    AssetsProject p;
    const std::filesystem::path source = std::filesystem::path(p.tmp.path) / "hero.vrm";
    write_all(source, character(true, [](Json& j) {
                  Json both = constrained("roll", 7, 1.0, "rollAxis", "X");
                  both["VRMC_node_constraint"]["constraint"]["rotation"] = Json::object({{"source", 7}});
                  j["nodes"][1]["extensions"] = both;
                  j["nodes"][2]["extensions"] = constrained("rotation", 500, 1.0);
                  j["nodes"][3]["extensions"] = constrained("rotation", 5, 1.0);  // a circle with node 5
                  j["nodes"][5]["extensions"] = constrained("rotation", 3, 1.0);
                  j["nodes"][6]["extensions"] = constrained("aim", 7, 1.0, "aimAxis", "PositiveX");  // its own child
                  j["nodes"][8]["extensions"] = constrained("rotation", 8, 1.0);
                  j["nodes"][9]["extensions"] = constrained("rotation", 7, 2.0);
                  j["nodes"][11]["extensions"] = constrained("roll", 7, 1.0, "rollAxis", "W");
                  j["nodes"][12]["extensions"] = constrained("aim", 4, 1.0, "aimAxis", "X");
                  j["nodes"][14]["extensions"] = constrained("rotation", 7, 0.5);
              }));
    const Json r = p.ok("assets.import", Json::object({{"source", fs::path_to_utf8(source)}}));
    const Json& warnings = r["warnings"];
    for (const char* part : {"(/nodes/1) was left out: `constraint` must hold one object",
                             "(/nodes/2) was left out: `rotation.source` is not a node",
                             "closes a circle",
                             "hangs from 'n_leftLowerArm'",
                             "(/nodes/8) was left out: `rotation.source` is the node itself",
                             "(/nodes/9) was left out: `rotation.weight`",
                             "(/nodes/11) was left out: `roll.rollAxis`",
                             "(/nodes/12) was left out: `aim.aimAxis`"}) {
        CAPTURE(part);
        CHECK(said(warnings, part));
    }
    CHECK_FALSE(said(warnings, "constraints/"));
    CHECK(r["details"]["constraints"] == 2);  // the first of the circle, and node 14
    const Json prefab = parse_json(read_all(p.file("assets/models/hero.prefab.json")), "p").value();
    const Json& list = prefab["entity"]["components"]["BoneConstraints"]["constraints"];
    REQUIRE(list.size() == 2);
    CHECK(list[0]["bone"] == "n_neck");
    CHECK(list[1]["bone"] == "n_rightUpperLeg");
    CHECK(list[1]["weight"].get<double>() == doctest::Approx(0.5));

    // A file without constraints gets no component.
    AssetsProject plain;
    CHECK(import_character(plain, true)["details"]["constraints"] == 0);
    CHECK_FALSE(parse_json(read_all(plain.file("assets/models/hero.prefab.json")), "p")
                    .value()["entity"]["components"]
                    .contains("BoneConstraints"));
}
