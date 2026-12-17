// Morph targets written into the .glb of an engine-made mesh (mesh_store.h MeshMorphs): write -> read round trips (dense and
// sparse, with and without normals), names and default weights, validation errors, compute_morph_delta, byte determinism and a
// skinned file with targets. No GPU; the render importer reads the same bytes in engine/render/tests/gltf_morph_tests.cpp.
#include <doctest.h>

#include <cmath>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/rig_fit.h"
#include "fa/scene/rig_glb.h"

using namespace fa;

namespace {

// A strip of `quads` quads: 2 * (quads + 1) vertices, 2 * quads triangles.
MeshData strip(int quads) {
    MeshInput in;
    for (int i = 0; i <= quads; ++i) {
        in.positions.insert(in.positions.end(), {float(i), 0, 0, float(i), 1, 0});
    }
    for (int i = 0; i < quads; ++i) {
        const std::uint32_t a = std::uint32_t(i * 2);
        in.indices.insert(in.indices.end(), {a, a + 2, a + 1, a + 1, a + 2, a + 3});
    }
    in.hasIndices = true;
    auto m = build_mesh_data(in);
    REQUIRE(m.ok());
    return *m;
}

// A target moving the vertices in `moved` up by `dy` (and tilting their normals when `normals`).
MeshMorphTarget target(const MeshData& m, const char* name, const std::vector<std::size_t>& moved, float dy,
                       bool normals = false) {
    MeshMorphTarget t;
    t.name = name;
    t.positions.assign(m.vertex_count() * 3, 0.0f);
    if (normals) t.normals.assign(m.vertex_count() * 3, 0.0f);
    for (std::size_t v : moved) {
        t.positions[v * 3 + 1] = dy;
        if (normals) t.normals[v * 3] = 0.25f;
    }
    return t;
}

Json glb_json(const std::vector<std::uint8_t>& b) {
    const std::uint32_t len = b[12] | (b[13] << 8) | (b[14] << 16) | (std::uint32_t(b[15]) << 24);
    return parse_json_lenient(std::string_view(reinterpret_cast<const char*>(b.data()) + 20, len));
}

}  // namespace

TEST_CASE("morph glb: dense and sparse targets read back with their names and default weights") {
    const MeshData m = strip(15);  // 32 vertices
    MeshMorphs morphs;
    morphs.targets.push_back(target(m, "wide", {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18}, 0.5f));
    morphs.targets.push_back(target(m, "blink", {3, 20}, -0.125f, true));  // 2 of 32: sparse
    morphs.targets.back().defaultWeight = 0.5f;
    auto glb = mesh_to_glb(m, "assets/m.glb", &morphs);
    REQUIRE_MESSAGE(glb.ok(), glb.error().message);

    const Json j = glb_json(*glb);
    const Json& mesh = j["meshes"][0];
    CHECK(mesh["extras"]["targetNames"] == Json::array({"wide", "blink"}));
    CHECK(mesh["weights"][0].get<float>() == 0.0f);
    CHECK(mesh["weights"][1].get<float>() == 0.5f);
    const Json& tg = mesh["primitives"][0]["targets"];
    REQUIRE(tg.size() == 2);
    const Json& wide = j["accessors"][tg[0]["POSITION"].get<int>()];
    CHECK_FALSE(wide.contains("sparse"));
    CHECK(wide.contains("min"));
    const Json& blink = j["accessors"][tg[1]["POSITION"].get<int>()];
    REQUIRE(blink.contains("sparse"));
    CHECK(blink["sparse"]["count"] == 2);
    CHECK(blink["min"][1].get<float>() == -0.125f);
    CHECK(blink["max"][1].get<float>() == 0.0f);
    CHECK(tg[1].contains("NORMAL"));
    CHECK_FALSE(tg[0].contains("NORMAL"));

    auto back = read_gltf_mesh_bytes(*glb, "assets/m.glb");
    REQUIRE_MESSAGE(back.ok(), back.error().message);
    REQUIRE(back->targets.targets.size() == 2);
    const MeshMorphTarget& a = back->targets.targets[0];
    const MeshMorphTarget& b = back->targets.targets[1];
    CHECK(a.name == "wide");
    CHECK(b.name == "blink");
    CHECK(b.defaultWeight == 0.5f);
    REQUIRE(a.positions.size() == m.vertex_count() * 3);
    CHECK(a.positions == morphs.targets[0].positions);
    CHECK(b.positions == morphs.targets[1].positions);
    CHECK(a.normals.empty());
    CHECK(b.normals == morphs.targets[1].normals);
    CHECK(back->data.vertex_count() == m.vertex_count());
}

TEST_CASE("morph glb: a model without targets is written exactly as before") {
    const MeshData m = strip(3);
    auto plain = mesh_to_glb(m, "assets/m.glb");
    MeshMorphs none;
    auto withNone = mesh_to_glb(m, "assets/m.glb", &none);
    auto withNull = mesh_to_glb(m, "assets/m.glb", nullptr);
    REQUIRE(plain.ok());
    REQUIRE(withNone.ok());
    CHECK(*plain == *withNone);
    CHECK(*plain == *withNull);
    CHECK_FALSE(glb_json(*plain)["meshes"][0].contains("weights"));
    auto back = read_gltf_mesh_bytes(*plain, "assets/m.glb");
    REQUIRE(back.ok());
    CHECK(back->targets.empty());
}

TEST_CASE("morph glb: the same input gives the same bytes") {
    const MeshData m = strip(15);
    MeshMorphs morphs;
    morphs.targets.push_back(target(m, "a", {1, 2}, 1.0f, true));
    morphs.targets.push_back(target(m, "b", {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14}, 1.0f));
    auto one = mesh_to_glb(m, "assets/m.glb", &morphs);
    auto two = mesh_to_glb(m, "assets/m.glb", &morphs);
    REQUIRE(one.ok());
    CHECK(*one == *two);
}

TEST_CASE("morph glb: a mesh over 65536 vertices uses 32-bit sparse indices") {
    const MeshData m = strip(33000);  // 66002 vertices
    MeshMorphs morphs;
    morphs.targets.push_back(target(m, "far", {5, 66001}, 1.0f));
    auto glb = mesh_to_glb(m, "assets/m.glb", &morphs);
    REQUIRE_MESSAGE(glb.ok(), glb.error().message);
    const Json j = glb_json(*glb);
    const Json& acc = j["accessors"][j["meshes"][0]["primitives"][0]["targets"][0]["POSITION"].get<int>()];
    CHECK(acc["sparse"]["indices"]["componentType"] == 5125);
    auto back = read_gltf_mesh_bytes(*glb, "assets/m.glb");
    REQUIRE(back.ok());
    CHECK(back->targets.targets[0].positions[66001 * 3 + 1] == 1.0f);
    CHECK(back->targets.targets[0].positions[5 * 3 + 1] == 1.0f);
    CHECK(back->targets.targets[0].positions[6 * 3 + 1] == 0.0f);
}

TEST_CASE("morph glb: validation errors name the target and say how to fix it") {
    const MeshData m = strip(3);
    auto fails = [&](MeshMorphs morphs, const char* text) {
        const auto r = validate_morphs(m, morphs);
        REQUIRE_FALSE(r.ok());
        CHECK_MESSAGE(r.error().message.find(text) != std::string::npos, r.error().message);
        CHECK_FALSE(r.error().hint.empty());
        CHECK_FALSE(mesh_to_glb(m, "assets/m.glb", &morphs).ok());  // the writer refuses it too
    };
    MeshMorphs wrongCount;
    wrongCount.targets.push_back(target(m, "a", {0}, 1));
    wrongCount.targets[0].positions.pop_back();
    fails(wrongCount, "/targets/0/positions");
    MeshMorphs noName;
    noName.targets.push_back(target(m, "", {0}, 1));
    fails(noName, "/targets/0/name");
    MeshMorphs twice;
    twice.targets.push_back(target(m, "a", {0}, 1));
    twice.targets.push_back(target(m, "a", {1}, 1));
    fails(twice, "/targets/1/name");
    MeshMorphs nan;
    nan.targets.push_back(target(m, "a", {0}, std::nanf("")));
    fails(nan, "not a finite number");
    MeshMorphs normalsShort;
    normalsShort.targets.push_back(target(m, "a", {0}, 1, true));
    normalsShort.targets[0].normals.resize(5);
    fails(normalsShort, "/targets/0/normals");
    MeshMorphs many;
    for (int i = 0; i < kMorphMaxTargets + 1; ++i) many.targets.push_back(target(m, std::to_string(i).c_str(), {0}, 1));
    fails(many, "at most 64");
    MeshMorphs fine;
    fine.targets.push_back(target(m, "a", {0}, 1));
    CHECK(validate_morphs(m, fine).ok());
}

TEST_CASE("morph glb: compute_morph_delta needs the same topology and drops tiny deltas") {
    const MeshData base = strip(3);
    MeshInput in;
    in.positions = base.positions;
    in.positions[2] += 0.5f;      // vertex 0 moves out of the plane
    in.positions[4] += 1e-7f;     // vertex 1 below epsilon
    in.indices = base.indices;
    in.hasIndices = true;
    auto edited = build_mesh_data(in);
    REQUIRE(edited.ok());
    auto d = compute_morph_delta(base, *edited);
    REQUIRE_MESSAGE(d.ok(), d.error().message);
    CHECK(d->positions[2] == doctest::Approx(0.5f));
    CHECK(d->positions[4] == 0.0f);
    CHECK_FALSE(d->normals.empty());  // moving a corner turns the normals of its triangles

    MeshInput fewer;
    fewer.positions.assign(base.positions.begin(), base.positions.begin() + 12);
    fewer.indices = {0, 1, 2};
    fewer.hasIndices = true;
    auto small = build_mesh_data(fewer);
    REQUIRE(small.ok());
    auto bad = compute_morph_delta(base, *small);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("vertices") != std::string::npos);
    CHECK(bad.error().hint.find("bend") != std::string::npos);

    MeshInput rewired = in;
    std::swap(rewired.indices[0], rewired.indices[1]);
    auto swapped = build_mesh_data(rewired);
    REQUIRE(swapped.ok());
    auto bad2 = compute_morph_delta(base, *swapped);
    REQUIRE_FALSE(bad2.ok());
    CHECK(bad2.error().message.find("index 0") != std::string::npos);
}

TEST_CASE("morph glb: a skinned file carries the skin and the targets") {
    const MeshData m = strip(3);  // 8 vertices
    RigFit fit;
    fit.templateName = "test";
    RigBoneFit root;
    root.name = "root";
    root.role = "root";
    root.head = {0, 0, 0};
    root.tail = {0, 1, 0};
    fit.bones.push_back(root);
    RigWeights w;
    w.joints.assign(m.vertex_count() * 4, 0);
    w.weights.assign(m.vertex_count() * 4, 0.0f);
    for (std::size_t v = 0; v < m.vertex_count(); ++v) w.weights[v * 4] = 1.0f;
    MeshMorphs morphs;
    morphs.targets.push_back(target(m, "smile", {2, 3}, 0.25f));
    auto glb = rig_to_glb(m, fit, "assets/m.glb", &w, &morphs);
    REQUIRE_MESSAGE(glb.ok(), glb.error().message);
    const Json j = glb_json(*glb);
    CHECK(j["skins"].size() == 1);
    CHECK(j["meshes"][0]["primitives"][0]["attributes"].contains("JOINTS_0"));
    CHECK(j["meshes"][0]["primitives"][0]["targets"].size() == 1);
    CHECK(j["meshes"][0]["extras"]["targetNames"][0] == "smile");
    auto back = read_gltf_mesh_bytes(*glb, "assets/m.glb");
    REQUIRE_MESSAGE(back.ok(), back.error().message);
    REQUIRE(back->targets.targets.size() == 1);
    CHECK(back->targets.targets[0].positions == morphs.targets[0].positions);
    auto plain = rig_to_glb(m, fit, "assets/m.glb", &w);
    REQUIRE(plain.ok());
    CHECK(plain->size() < glb->size());
}
