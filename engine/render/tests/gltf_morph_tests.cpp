// glTF morph targets in the render asset data (M108.1 P2): names, default weights, deltas put through the node transform,
// sparse accessors, the 64 target cap and the primitives that disagree. The fixtures are tiny .glb files built here. No GPU.
#include "test_util.h"

#include <cmath>
#include <cstring>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "morph.h"
#include "render_internal.h"

using namespace fa;
using namespace fa::test;

namespace {

struct Glb {
    std::vector<std::uint8_t> bin;
    Json accessors = Json::array(), views = Json::array();

    int add(const void* data, std::size_t bytes, int componentType, std::size_t count, const char* type, bool target = true) {
        while (bin.size() % 4) bin.push_back(0);
        Json view = {{"buffer", 0}, {"byteOffset", bin.size()}, {"byteLength", bytes}};
        if (target) view["target"] = 34962;
        views.push_back(view);
        bin.insert(bin.end(), static_cast<const std::uint8_t*>(data), static_cast<const std::uint8_t*>(data) + bytes);
        accessors.push_back(
            {{"bufferView", views.size() - 1}, {"componentType", componentType}, {"count", count}, {"type", type}});
        return int(accessors.size()) - 1;
    }
    int floats(const std::vector<float>& v, const char* type = "VEC3", std::size_t comps = 3) {
        return add(v.data(), v.size() * 4, 5126, v.size() / comps, type);
    }
    std::vector<std::uint8_t> build(Json doc) const {
        doc["asset"] = {{"version", "2.0"}};
        doc["accessors"] = accessors;
        doc["bufferViews"] = views;
        doc["buffers"] = Json::array({Json{{"byteLength", (bin.size() + 3) & ~std::size_t(3)}}});
        std::string js = doc.dump();
        while (js.size() % 4) js += ' ';
        std::vector<std::uint8_t> b = bin;
        while (b.size() % 4) b.push_back(0);
        auto u32 = [](std::vector<std::uint8_t>& o, std::uint32_t v) {
            for (int i = 0; i < 4; ++i) o.push_back(std::uint8_t(v >> (8 * i)));
        };
        std::vector<std::uint8_t> out;
        u32(out, 0x46546C67);
        u32(out, 2);
        u32(out, std::uint32_t(12 + 8 + js.size() + 8 + b.size()));
        u32(out, std::uint32_t(js.size()));
        u32(out, 0x4E4F534A);
        out.insert(out.end(), js.begin(), js.end());
        u32(out, std::uint32_t(b.size()));
        u32(out, 0x004E4942);
        out.insert(out.end(), b.begin(), b.end());
        return out;
    }
};

const std::vector<float> kTri = {1, 0, 0, 0, 1, 0, 0, 0, 0};
const std::vector<float> kBaseNormals = {0, 0, 1, 0, 0, 1, 0, 0, 1};  // normals of the base triangle

bool decode(const std::vector<std::uint8_t>& b, fa::render::PreparedMesh& m, std::string& error) {
    return fa::render::decode_gltf("assets/m.glb", b.data(), b.size(), m, error);
}

bool has_warning(const fa::render::PreparedMesh& m, const char* text) {
    for (const auto& w : m.warnings)
        if (w.find(text) != std::string::npos) return true;
    return false;
}

Json targets_json(const std::vector<Json>& ts) { return Json(ts); }

}  // namespace

TEST_CASE("morph import: names, default weights (the node overrides the mesh) and the model's name union") {
    Glb g;
    const int pos = g.floats(kTri), nrm = g.floats(kBaseNormals);
    const int d0 = g.floats({0, 1, 0, 0, 1, 0, 0, 1, 0}), d1 = g.floats({1, 0, 0, 1, 0, 0, 1, 0, 0});
    Json prim = {{"attributes", {{"POSITION", pos}, {"NORMAL", nrm}}},
                 {"targets", targets_json({Json{{"POSITION", d0}}, Json{{"POSITION", d1}}})}};
    Json mesh = {{"primitives", Json::array({prim})},
                 {"weights", Json::array({0.25, 0.5})},
                 {"extras", {{"targetNames", Json::array({"smile", "blink"})}}}};
    Json doc = {{"scene", 0},
                {"scenes", Json::array({Json{{"nodes", Json::array({0})}}})},
                {"nodes", Json::array({Json{{"mesh", 0}, {"weights", Json::array({0.75, 0.0})}}})},
                {"meshes", Json::array({mesh})}};
    fa::render::PreparedMesh m;
    std::string error;
    REQUIRE_MESSAGE(decode(g.build(doc), m, error), error);
    REQUIRE(m.parts.size() == 1);
    REQUIRE(m.parts[0].morph);
    const auto& md = *m.parts[0].morph;
    CHECK(md.targets == 2);
    CHECK(md.vertices == 3);
    CHECK(md.names == std::vector<std::string>{"smile", "blink"});
    CHECK(md.defaultWeights == std::vector<float>{0.75f, 0.0f});
    CHECK_FALSE(md.hasNormals);
    CHECK_FALSE(md.hasTangents);
    CHECK(md.normals.empty());
    REQUIRE(md.positions.size() == 18);
    CHECK(md.positions[1] == doctest::Approx(1.0f));
    CHECK(md.positions[9] == doctest::Approx(1.0f));  // target 1, vertex 0, x
    CHECK(m.morphNames == std::vector<std::string>{"smile", "blink"});
}

TEST_CASE("morph import: deltas follow the node transform (positions and tangents by its 3x3, normals by the normal matrix)") {
    Glb g;
    const int pos = g.floats(kTri), nrm = g.floats(kBaseNormals);
    const int dp = g.floats({1, 0, 0, 1, 0, 0, 1, 0, 0}), dn = g.floats({0, 0, 1, 0, 0, 1, 0, 0, 1});
    const int dt = g.floats({1, 0, 0, 1, 0, 0, 1, 0, 0});
    Json prim = {{"attributes", {{"POSITION", pos}, {"NORMAL", nrm}}},
                 {"targets", targets_json({Json{{"POSITION", dp}, {"NORMAL", dn}, {"TANGENT", dt}}})}};
    // Scale (2, 1, 1), rotated 90 degrees about Y (quaternion 0, sin45, 0, cos45), translated: x maps to -z, z to x.
    const double h = std::sqrt(0.5);
    Json doc = {{"scene", 0},
                {"scenes", Json::array({Json{{"nodes", Json::array({0})}}})},
                {"nodes", Json::array({Json{{"mesh", 0},
                                            {"scale", Json::array({2, 1, 1})},
                                            {"rotation", Json::array({0, h, 0, h})},
                                            {"translation", Json::array({10, 20, 30})}}})},
                {"meshes", Json::array({Json{{"primitives", Json::array({prim})}}})}};
    fa::render::PreparedMesh m;
    std::string error;
    REQUIRE_MESSAGE(decode(g.build(doc), m, error), error);
    const auto& md = *m.parts[0].morph;
    CHECK(md.hasNormals);
    CHECK(md.hasTangents);
    CHECK(md.names == std::vector<std::string>{"target0"});
    // Position delta (1,0,0): scaled to (2,0,0) then rotated: x -> -z, so (0,0,-2); no translation.
    CHECK(md.positions[0] == doctest::Approx(0.0f).epsilon(1e-4).scale(1.0));
    CHECK(md.positions[2] == doctest::Approx(-2.0f).epsilon(1e-4));
    // Normal delta (0,0,1) through the inverse transpose of S then R: z is not scaled, rotated z -> x: (1,0,0).
    CHECK(md.normals[0] == doctest::Approx(1.0f).epsilon(1e-4));
    CHECK(std::fabs(md.normals[2]) < 1e-4f);
    CHECK(md.tangents[2] == doctest::Approx(-2.0f).epsilon(1e-4));
}

TEST_CASE("morph import: a sparse target is unpacked onto its zero base") {
    Glb g;
    const int pos = g.floats(kTri);
    const std::uint16_t indices[1] = {1};
    const float values[3] = {0.0f, 3.0f, 0.0f};
    const int idxView = g.add(indices, sizeof indices, 5123, 1, "SCALAR", false);
    const int valView = g.add(values, sizeof values, 5126, 1, "VEC3", false);
    // The sparse accessor has no buffer view of its own: its base is zeros.
    Json sparse = {{"componentType", 5126},
                   {"count", 3},
                   {"type", "VEC3"},
                   {"sparse", {{"count", 1},
                               {"indices", {{"bufferView", g.accessors[idxView]["bufferView"]}, {"componentType", 5123}}},
                               {"values", {{"bufferView", g.accessors[valView]["bufferView"]}}}}}};
    g.accessors.push_back(sparse);
    const int sp = int(g.accessors.size()) - 1;
    Json prim = {{"attributes", {{"POSITION", pos}}}, {"targets", targets_json({Json{{"POSITION", sp}}})}};
    Json doc = {{"scene", 0},
                {"scenes", Json::array({Json{{"nodes", Json::array({0})}}})},
                {"nodes", Json::array({Json{{"mesh", 0}}})},
                {"meshes", Json::array({Json{{"primitives", Json::array({prim})}}})}};
    fa::render::PreparedMesh m;
    std::string error;
    REQUIRE_MESSAGE(decode(g.build(doc), m, error), error);
    REQUIRE(m.parts[0].morph);
    const auto& p = m.parts[0].morph->positions;
    REQUIRE(p.size() == 9);
    CHECK(p[0] == 0.0f);
    CHECK(p[4] == doctest::Approx(3.0f));
    CHECK(p[7] == 0.0f);
}

TEST_CASE("morph import: a skinned mesh's deltas use the identity (the vertices do)") {
    Glb g;
    const int pos = g.floats(kTri);
    const int d = g.floats({1, 0, 0, 1, 0, 0, 1, 0, 0});
    const std::vector<std::uint16_t> jn = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0};
    const int j = g.add(jn.data(), jn.size() * 2, 5123, 3, "VEC4");
    const int w = g.floats({1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0}, "VEC4", 4);
    const std::vector<float> ibm = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
    const int ib = g.floats(ibm, "MAT4", 16);
    Json prim = {{"attributes", {{"POSITION", pos}, {"JOINTS_0", j}, {"WEIGHTS_0", w}}},
                 {"targets", targets_json({Json{{"POSITION", d}}})}};
    Json doc = {{"scene", 0},
                {"scenes", Json::array({Json{{"nodes", Json::array({0, 1})}}})},
                {"nodes", Json::array({Json{{"mesh", 0}, {"skin", 0}, {"scale", Json::array({5, 5, 5})}},
                                       Json{{"name", "bone"}}})},
                {"skins", Json::array({Json{{"joints", Json::array({1})}, {"inverseBindMatrices", ib}}})},
                {"meshes", Json::array({Json{{"primitives", Json::array({prim})}}})}};
    fa::render::PreparedMesh m;
    std::string error;
    REQUIRE_MESSAGE(decode(g.build(doc), m, error), error);
    REQUIRE(m.parts[0].morph);
    CHECK(m.parts[0].morph->positions[0] == doctest::Approx(1.0f));
    CHECK(m.parts[0].verts[0].px == doctest::Approx(1.0f));
}

TEST_CASE("morph import: more than 64 targets keep the first 64 and warn with the mesh name") {
    Glb g;
    const int pos = g.floats(kTri);
    const int d = g.floats({1, 0, 0, 1, 0, 0, 1, 0, 0});
    std::vector<Json> ts;
    for (int i = 0; i < 70; ++i) ts.push_back(Json{{"POSITION", d}});
    Json prim = {{"attributes", {{"POSITION", pos}}}, {"targets", targets_json(ts)}};
    Json doc = {{"scene", 0},
                {"scenes", Json::array({Json{{"nodes", Json::array({0})}}})},
                {"nodes", Json::array({Json{{"mesh", 0}}})},
                {"meshes", Json::array({Json{{"name", "Face"}, {"primitives", Json::array({prim})}}})}};
    fa::render::PreparedMesh m;
    std::string error;
    REQUIRE_MESSAGE(decode(g.build(doc), m, error), error);
    REQUIRE(m.parts[0].morph);
    CHECK(m.parts[0].morph->targets == kMorphMaxTargetsHard);
    CHECK(m.parts[0].morph->positions.size() == std::size_t(64 * 9));
    CHECK(m.parts[0].morph->names.size() == 64);
    CHECK(m.parts[0].morph->names[63] == "target63");
    CHECK(has_warning(m, "mesh 'Face'"));
    CHECK(has_warning(m, "70 morph targets"));
}

TEST_CASE("morph import: primitives that disagree on their target count are refused as an inconsistent file") {
    // The glTF rules (and gltf_check) demand one target list per mesh, so the file never reaches the per-primitive
    // fallback of decode_gltf (which drops the morphs of a primitive that differs, with a warning).
    Glb g;
    const int pos = g.floats(kTri);
    const int d = g.floats({1, 0, 0, 1, 0, 0, 1, 0, 0});
    Json a = {{"attributes", {{"POSITION", pos}}}, {"targets", targets_json({Json{{"POSITION", d}}, Json{{"POSITION", d}}})}};
    Json b = {{"attributes", {{"POSITION", pos}}}, {"targets", targets_json({Json{{"POSITION", d}}})}};
    Json doc = {{"scene", 0},
                {"scenes", Json::array({Json{{"nodes", Json::array({0})}}})},
                {"nodes", Json::array({Json{{"mesh", 0}}})},
                {"meshes", Json::array({Json{{"name", "Two"}, {"primitives", Json::array({a, b})}}})}};
    fa::render::PreparedMesh m;
    std::string error;
    CHECK_FALSE(decode(g.build(doc), m, error));
    CHECK(error.find("assets/m.glb") != std::string::npos);
}
