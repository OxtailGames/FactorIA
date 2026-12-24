// glTF morph targets in the render asset data (M108.1 P2): names, default weights, deltas put through the node transform,
// sparse accessors, the 64 target cap and the primitives that disagree. The fixtures are tiny .glb files built here. No GPU.
#include "test_util.h"

#include <cmath>
#include <cstring>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/mesh_store.h"
#include "morph.h"
#include "render_internal.h"

using namespace fa;
using namespace fa::test;

namespace {

struct Glb {
    std::vector<std::uint8_t> bin;
    Json accessors = Json::array(), views = Json::array();

    int add(const void* data, std::size_t bytes, int componentType, std::size_t count, const char* type,
            bool target = true) {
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

namespace {
// One triangle with base normal (0.6, 0, 0.8) and tangent (0.6, 0, 0.8, 1), a normal delta (0, 0, 1) and a tangent delta (1, 0, 0),
// placed by a node of scale `s` (no rotation). The vertices are normalised after the transform, so the deltas must be divided by
// the same length: the base is unit, and the delta is what the blend adds to the unit base.
void check_scaled_deltas(const float s[3]) {
    Glb g;
    const int pos = g.floats(kTri);
    const std::vector<float> n = {0.6f, 0, 0.8f, 0.6f, 0, 0.8f, 0.6f, 0, 0.8f};
    const std::vector<float> t = {0.6f, 0, 0.8f, 1, 0.6f, 0, 0.8f, 1, 0.6f, 0, 0.8f, 1};
    const int nrm = g.floats(n), tng = g.floats(t, "VEC4", 4);
    const int dp = g.floats({1, 0, 0, 1, 0, 0, 1, 0, 0}), dn = g.floats({0, 0, 1, 0, 0, 1, 0, 0, 1});
    const int dt = g.floats({1, 0, 0, 1, 0, 0, 1, 0, 0});
    Json prim = {{"attributes", {{"POSITION", pos}, {"NORMAL", nrm}, {"TANGENT", tng}}},
                 {"targets", targets_json({Json{{"POSITION", dp}, {"NORMAL", dn}, {"TANGENT", dt}}})}};
    Json doc = {{"scene", 0},
                {"scenes", Json::array({Json{{"nodes", Json::array({0})}}})},
                {"nodes", Json::array({Json{{"mesh", 0},
                                            {"scale", Json::array({s[0], s[1], s[2]})},
                                            {"translation", Json::array({10, 20, 30})}}})},
                {"meshes", Json::array({Json{{"primitives", Json::array({prim})}}})}};
    fa::render::PreparedMesh m;
    std::string error;
    REQUIRE_MESSAGE(decode(g.build(doc), m, error), error);
    const auto& md = *m.parts[0].morph;
    CHECK(md.hasNormals);
    CHECK(md.hasTangents);
    CHECK(md.names == std::vector<std::string>{"target0"});
    // Positions: the 3x3 of the node, no translation.
    CHECK(md.positions[0] == doctest::Approx(s[0]).epsilon(1e-4));
    // Normals: the normal matrix (1/s) then the length of the transformed base normal.
    const float nx = 0.6f / s[0], nz = 0.8f / s[2];
    const float nl = std::sqrt(nx * nx + nz * nz);
    CHECK(md.normals[2] == doctest::Approx((1.0f / s[2]) / nl).epsilon(1e-4));
    CHECK(std::fabs(md.normals[0]) < 1e-5f);
    // The unit base plus the delta stays on the side of the real normal: the transformed base normal is nx/nl, nz/nl.
    CHECK(m.parts[0].verts[0].nx == doctest::Approx(nx / nl).epsilon(1e-4));
    // Tangents: the 3x3 of the node, then the length of the transformed base tangent.
    const float tx = 0.6f * s[0], tz = 0.8f * s[2];
    const float tl = std::sqrt(tx * tx + tz * tz);
    CHECK(md.tangents[0] == doctest::Approx(s[0] / tl).epsilon(1e-4));
    CHECK(m.parts[0].verts[0].tx == doctest::Approx(tx / tl).epsilon(1e-4));
}
}  // namespace

TEST_CASE("morph import: normal and tangent deltas follow the node transform and its normalisation (uniform scale)") {
    const float big[3] = {100, 100, 100}, small[3] = {0.01f, 0.01f, 0.01f};
    check_scaled_deltas(big);
    check_scaled_deltas(small);
}

TEST_CASE(
    "morph import: normal and tangent deltas follow the node transform and its normalisation (non-uniform scale)") {
    const float s[3] = {2, 1, 5};
    check_scaled_deltas(s);
}

TEST_CASE("morph import: the editable-mesh path ignores the targets and says so") {
    Glb g;
    const int pos = g.floats(kTri);
    const int d = g.floats({1, 0, 0, 1, 0, 0, 1, 0, 0});
    Json prim = {{"attributes", {{"POSITION", pos}}}, {"targets", targets_json({Json{{"POSITION", d}}})}};
    Json doc = {{"scene", 0},
                {"scenes", Json::array({Json{{"nodes", Json::array({0})}}})},
                {"nodes", Json::array({Json{{"mesh", 0}}})},
                {"meshes", Json::array({Json{{"primitives", Json::array({prim})}}})}};
    auto r = read_gltf_mesh_bytes(g.build(doc), "assets/m.glb");
    REQUIRE(r.ok());
    bool said = false;
    for (const auto& w : r->warnings) said = said || w.find("morph targets") != std::string::npos;
    CHECK(said);
}

TEST_CASE("morph import: readMorphs false skips the targets (the lightmap geometry reads vertices only)") {
    Glb g;
    const int pos = g.floats(kTri);
    const int d = g.floats({1, 0, 0, 1, 0, 0, 1, 0, 0});
    Json prim = {{"attributes", {{"POSITION", pos}}}, {"targets", targets_json({Json{{"POSITION", d}}})}};
    Json doc = {{"scene", 0},
                {"scenes", Json::array({Json{{"nodes", Json::array({0})}}})},
                {"nodes", Json::array({Json{{"mesh", 0}}})},
                {"meshes", Json::array({Json{{"primitives", Json::array({prim})}}})}};
    const auto bytes = g.build(doc);
    fa::render::PreparedMesh m;
    std::string error;
    REQUIRE_MESSAGE(fa::render::decode_gltf("assets/m.glb", bytes.data(), bytes.size(), m, error, {}, nullptr, false),
                    error);
    REQUIRE(m.parts.size() == 1);
    CHECK_FALSE(m.parts[0].morph);
    CHECK(m.morphNames.empty());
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
                   {"sparse",
                    {{"count", 1},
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

TEST_CASE("morph import: more than 256 targets keep the first 256 and warn with the mesh name") {
    Glb g;
    const int pos = g.floats(kTri);
    const int d = g.floats({1, 0, 0, 1, 0, 0, 1, 0, 0});
    std::vector<Json> ts;
    for (int i = 0; i < 257; ++i) ts.push_back(Json{{"POSITION", d}});
    Json prim = {{"attributes", {{"POSITION", pos}}}, {"targets", targets_json(ts)}};
    Json doc = {{"scene", 0},
                {"scenes", Json::array({Json{{"nodes", Json::array({0})}}})},
                {"nodes", Json::array({Json{{"mesh", 0}}})},
                {"meshes", Json::array({Json{{"name", "Face"}, {"primitives", Json::array({prim})}}})}};
    fa::render::PreparedMesh m;
    std::string error;
    REQUIRE_MESSAGE(decode(g.build(doc), m, error), error);
    REQUIRE(m.parts[0].morph);
    CHECK(m.parts[0].morph->targets == 256);
    CHECK(m.parts[0].morph->positions.size() == std::size_t(256 * 9));
    CHECK(m.parts[0].morph->names.size() == 256);
    CHECK(m.parts[0].morph->names[255] == "target255");
    CHECK(has_warning(m, "mesh 'Face'"));
    CHECK(has_warning(m, "257 morph targets"));
    CHECK(has_warning(m, "keeps at most 256"));
}

TEST_CASE("morph import: primitives that disagree on their target count are refused as an inconsistent file") {
    // The glTF rules (and gltf_check) demand one target list per mesh, so the file never reaches the per-primitive
    // fallback of decode_gltf (which drops the morphs of a primitive that differs, with a warning).
    Glb g;
    const int pos = g.floats(kTri);
    const int d = g.floats({1, 0, 0, 1, 0, 0, 1, 0, 0});
    Json a = {{"attributes", {{"POSITION", pos}}},
              {"targets", targets_json({Json{{"POSITION", d}}, Json{{"POSITION", d}}})}};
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

TEST_CASE("morph import: a .glb written by mesh_to_glb (dense and sparse targets) decodes to the written deltas") {
    fa::MeshInput in;
    for (int i = 0; i < 12; ++i) in.positions.insert(in.positions.end(), {float(i), 0, 0});
    for (std::uint32_t i = 0; i + 2 < 12; i += 3) in.indices.insert(in.indices.end(), {i, i + 1, i + 2});
    in.hasIndices = true;
    auto mesh = fa::build_mesh_data(in);
    REQUIRE(mesh.ok());
    fa::MeshMorphs morphs;
    fa::MeshMorphTarget dense, sparse;
    dense.name = "dense";
    sparse.name = "sparse";
    sparse.defaultWeight = 0.5f;
    dense.positions.assign(36, 0.0f);
    sparse.positions.assign(36, 0.0f);
    for (int v = 0; v < 12; ++v) dense.positions[std::size_t(v) * 3 + 1] = 0.1f * float(v + 1);
    sparse.positions[2 * 3 + 2] = -2.0f;  // one vertex of 12: sparse
    sparse.normals.assign(36, 0.0f);
    sparse.normals[2 * 3] = 0.5f;
    morphs.targets = {dense, sparse};
    auto glb = fa::mesh_to_glb(*mesh, "assets/m.glb", &morphs);
    REQUIRE_MESSAGE(glb.ok(), glb.error().message);
    fa::render::PreparedMesh m;
    std::string error;
    REQUIRE_MESSAGE(decode(*glb, m, error), error);
    REQUIRE(m.parts.size() == 1);
    REQUIRE(m.parts[0].morph);
    const auto& md = *m.parts[0].morph;
    CHECK(md.targets == 2);
    CHECK(md.vertices == 12);
    CHECK(md.names == std::vector<std::string>{"dense", "sparse"});
    CHECK(md.defaultWeights == std::vector<float>{0.0f, 0.5f});
    CHECK(md.hasNormals);
    REQUIRE(md.positions.size() == 72);
    CHECK(md.positions[5 * 3 + 1] == doctest::Approx(0.6f));
    CHECK(md.positions[36 + 2 * 3 + 2] == doctest::Approx(-2.0f));
    CHECK(md.positions[36 + 3 * 3 + 2] == 0.0f);
}
