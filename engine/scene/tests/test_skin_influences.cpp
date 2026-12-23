// JOINTS_n / WEIGHTS_n past the first set: the eight heaviest influences of a vertex, read from a glTF built here and
// checked by validate_gltf.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <limits>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/gltf_validate.h"
#include "fa/scene/skeleton.h"

using namespace fa;

namespace {

constexpr int kVertices = 3;
constexpr int kJoints = 12;

// One vertex set: 4 joints and 4 weights for each of the 3 vertices.
struct Set {
    std::array<std::uint16_t, 4 * kVertices> joints{};
    std::array<float, 4 * kVertices> weights{};
    bool hasJoints = true, hasWeights = true;
    int weightCount = kVertices;  // the `count` of the WEIGHTS_n accessor

    Set& vertex(int v, std::initializer_list<std::pair<int, float>> at) {
        int k = 0;
        for (const auto& [joint, weight] : at) {
            joints[std::size_t(v * 4 + k)] = std::uint16_t(joint);
            weights[std::size_t(v * 4 + k)] = weight;
            ++k;
        }
        return *this;
    }
};

std::string base64(const std::vector<std::uint8_t>& in) {
    static const char* t = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    std::string out;
    for (std::size_t i = 0; i < in.size(); i += 3) {
        const std::uint32_t v = (std::uint32_t(in[i]) << 16) | (i + 1 < in.size() ? std::uint32_t(in[i + 1]) << 8 : 0) |
                                (i + 2 < in.size() ? in[i + 2] : 0);
        out += t[(v >> 18) & 63];
        out += t[(v >> 12) & 63];
        out += i + 1 < in.size() ? t[(v >> 6) & 63] : '=';
        out += i + 2 < in.size() ? t[v & 63] : '=';
    }
    return out;
}

// A skinned triangle: kJoints joints in a row under a mesh node, and one JOINTS_n / WEIGHTS_n pair per entry of `sets`.
std::vector<std::uint8_t> skinned_triangle(const std::vector<Set>& sets) {
    std::vector<std::uint8_t> bin;
    Json views = Json::array(), accessors = Json::array();
    auto add = [&](const void* data, std::size_t bytes, int componentType, const char* type, int count) {
        while (bin.size() % 4) bin.push_back(0);
        views.push_back(Json::object({{"buffer", 0}, {"byteOffset", bin.size()}, {"byteLength", bytes}}));
        const auto* p = static_cast<const std::uint8_t*>(data);
        bin.insert(bin.end(), p, p + bytes);
        accessors.push_back(Json::object(
            {{"bufferView", views.size() - 1}, {"componentType", componentType}, {"count", count}, {"type", type}}));
        return int(accessors.size() - 1);
    };
    const float pos[9] = {0, 0, 0, 1, 0, 0, 0, 1, 0};
    Json attributes = Json::object({{"POSITION", add(pos, sizeof(pos), 5126, "VEC3", kVertices)}});
    accessors[0]["min"] = Json::array({0, 0, 0});
    accessors[0]["max"] = Json::array({1, 1, 0});
    for (std::size_t i = 0; i < sets.size(); ++i) {
        const Set& s = sets[i];
        if (s.hasJoints)
            attributes["JOINTS_" + std::to_string(i)] = add(s.joints.data(), sizeof(s.joints), 5123, "VEC4", kVertices);
        if (s.hasWeights)
            attributes["WEIGHTS_" + std::to_string(i)] =
                add(s.weights.data(), std::size_t(s.weightCount) * 16, 5126, "VEC4", s.weightCount);
    }
    Json nodes = Json::array({Json::object({{"mesh", 0}, {"skin", 0}, {"name", "body"}})});
    Json joints = Json::array();
    for (int i = 0; i < kJoints; ++i) {
        nodes.push_back(Json::object({{"name", "bone" + std::to_string(i)}}));
        joints.push_back(i + 1);
    }
    Json sceneNodes = Json::array();
    for (int i = 0; i <= kJoints; ++i) sceneNodes.push_back(i);
    Json j = Json::object(
        {{"asset", Json::object({{"version", "2.0"}})},
         {"scene", 0},
         {"scenes", Json::array({Json::object({{"nodes", sceneNodes}})})},
         {"nodes", nodes},
         {"skins", Json::array({Json::object({{"joints", joints}})})},
         {"meshes",
          Json::array({Json::object({{"primitives", Json::array({Json::object({{"attributes", attributes}})})}})})},
         {"bufferViews", views},
         {"accessors", accessors}});
    j["buffers"] = Json::array(
        {Json::object({{"byteLength", bin.size()}, {"uri", "data:application/octet-stream;base64," + base64(bin)}})});
    const std::string text = j.dump();
    return std::vector<std::uint8_t>(text.begin(), text.end());
}

SkinVertices read(const std::vector<Set>& sets) {
    auto r = parse_skeleton(skinned_triangle(sets), "assets/models/t.gltf");
    const std::string err = r.ok() ? std::string() : r.error().to_string();
    INFO(err);
    REQUIRE(r.ok());
    REQUIRE(r->skinVertices.size() == 1);
    REQUIRE(r->skinVertices[0].weights.size() == std::size_t(kVertices));
    return r->skinVertices[0];
}

float weight_sum(const SkinVertices& sv, std::size_t v) {
    float s = 0;
    for (int k = 0; k < sv.influence_count(); ++k) s += sv.weight(v, k);
    return s;
}

const GltfFinding* find(const GltfValidateReport& r, const std::string& code) {
    for (const GltfFinding& f : r.findings)
        if (f.code == code) return &f;
    return nullptr;
}

// Vertex 0 follows 8 joints, vertex 1 two (first set only), vertex 2 three across both sets.
std::vector<Set> two_sets() {
    Set a, b;
    a.vertex(0, {{3, 0.05f}, {1, 0.2f}, {2, 0.1f}, {0, 0.15f}});
    b.vertex(0, {{4, 0.1f}, {5, 0.25f}, {6, 0.05f}, {7, 0.1f}});
    a.vertex(1, {{9, 0.25f}, {2, 0.75f}});
    a.vertex(2, {{8, 0.25f}, {9, 0.25f}});
    b.vertex(2, {{10, 0.5f}});
    return {a, b};
}

}  // namespace

TEST_CASE("skin influences: two sets are joined, heaviest first, and a vertex of one set keeps the file's order") {
    const SkinVertices sv = read(two_sets());
    CHECK(sv.wide());
    CHECK(sv.influence_count() == 8);
    // ties by joint index: 0.1 is joints 2, 4 and 7; 0.05 is joints 3 and 6
    const int joints[8] = {5, 1, 0, 2, 4, 7, 3, 6};
    const float weights[8] = {0.25f, 0.2f, 0.15f, 0.1f, 0.1f, 0.1f, 0.05f, 0.05f};
    for (int k = 0; k < 8; ++k) {
        CAPTURE(k);
        CHECK(sv.joint(0, k) == joints[k]);
        CHECK(sv.weight(0, k) == doctest::Approx(weights[k]));
    }
    CHECK(sv.joint(1, 0) == 9);
    CHECK(sv.joint(1, 1) == 2);
    CHECK(sv.weight(1, 0) == 0.25f);
    CHECK(sv.weight(1, 1) == 0.75f);
    for (int k = 4; k < 8; ++k) CHECK(sv.weight(1, k) == 0.0f);
    CHECK(sv.joint(2, 0) == 10);
    CHECK(sv.joint(2, 1) == 8);
    CHECK(sv.joint(2, 2) == 9);
    CHECK(sv.weight(2, 0) == doctest::Approx(0.5f));
}

TEST_CASE("skin influences: a mesh that needs no more than four is read as before") {
    Set a;
    a.vertex(0, {{3, 0.1f}, {1, 0.7f}, {2, 0.2f}});
    a.vertex(1, {{0, 2.0f}, {5, 2.0f}});
    a.vertex(2, {{4, 1.0f}});
    const SkinVertices one = read({a});
    CHECK_FALSE(one.wide());
    CHECK(one.joints1.empty());
    CHECK(one.joint(0, 0) == 3);  // the file's order, not sorted
    CHECK(one.weight(1, 0) == 0.5f);

    // A second set with nothing in it changes nothing, bit for bit.
    const SkinVertices two = read({a, Set{}});
    CHECK_FALSE(two.wide());
    CHECK(two.joints == one.joints);
    CHECK(two.weights == one.weights);
}

TEST_CASE("skin influences: past eight the heaviest are kept, renormalised, and validate_model says so") {
    Set a, b, c;
    a.vertex(0, {{0, 0.01f}, {1, 0.11f}, {2, 0.12f}, {3, 0.13f}});
    b.vertex(0, {{4, 0.14f}, {5, 0.15f}, {6, 0.16f}, {7, 0.08f}});
    c.vertex(0, {{8, 0.07f}, {9, 0.03f}});
    a.vertex(1, {{0, 1.0f}});
    a.vertex(2, {{0, 1.0f}});
    const std::vector<Set> sets{a, b, c};
    const SkinVertices sv = read(sets);
    CHECK(sv.wide());
    for (int k = 0; k < 8; ++k) {
        CHECK(sv.joint(0, k) != 0);  // the two lightest (joints 0 and 9) are gone
        CHECK(sv.joint(0, k) != 9);
    }
    CHECK(sv.joint(0, 0) == 6);
    CHECK(weight_sum(sv, 0) == doctest::Approx(1.0f));

    const auto r = validate_gltf(skinned_triangle(sets), "assets/models/t.gltf", {});
    const GltfFinding* f = find(r, "too_many_influences");
    REQUIRE(f);
    CHECK(f->count == 1);
    CHECK(f->severity == "warning");
    CHECK_FALSE(find(r, "weights_not_normalized"));  // the sum is over all the sets
    // Over the budget of every platform: desktop takes 8, phones and the web 4.
    const GltfFinding* heavy = find(r, "skin_influences_heavy");
    REQUIRE(heavy);
    CHECK(heavy->count == 1);
    CHECK(heavy->message.find("up to 10 joints") != std::string::npos);
    CHECK(heavy->message.find("on desktop (8), mobile (4) and web (4)") != std::string::npos);
    CHECK(heavy->hint.find("\"maxInfluences\":4") != std::string::npos);
}

TEST_CASE("skin influences: hostile second sets give safe weights and never read past a buffer") {
    Set a;
    for (int v = 0; v < kVertices; ++v) a.vertex(v, {{0, 0.25f}, {1, 0.25f}, {2, 0.25f}, {3, 0.25f}});
    std::vector<Set> sets{a};
    Set b;
    for (int v = 0; v < kVertices; ++v) b.vertex(v, {{4, 0.25f}, {5, 0.25f}, {6, 0.25f}, {7, 0.25f}});

    SUBCASE("WEIGHTS_1 without JOINTS_1") { b.hasJoints = false; }
    SUBCASE("JOINTS_1 without WEIGHTS_1") { b.hasWeights = false; }
    SUBCASE("a WEIGHTS_1 shorter than the positions") { b.weightCount = 1; }
    SUBCASE("NaN, infinite, negative and huge weights") {
        b.vertex(0, {{4, std::numeric_limits<float>::quiet_NaN()},
                     {5, std::numeric_limits<float>::infinity()},
                     {6, -1.0f},
                     {7, 3e38f}});
        a.vertex(1, {{0, std::numeric_limits<float>::quiet_NaN()}, {1, 0.0f}, {2, 0.0f}, {3, 0.0f}});
        sets[0] = a;
    }
    SUBCASE("joints out of range in the second set") {
        for (int v = 0; v < kVertices; ++v) b.vertex(v, {{kJoints, 0.5f}, {65535, 0.5f}, {300, 0.5f}, {12, 0.5f}});
    }
    SUBCASE("every weight zero") {
        sets[0] = Set{};
        b = Set{};
    }
    sets.push_back(b);
    const auto bytes = skinned_triangle(sets);
    (void)validate_gltf(bytes, "assets/models/t.gltf", {});
    auto r = parse_skeleton(bytes, "assets/models/t.gltf");
    if (!r.ok()) {  // a count that differs between attributes is refused with a message
        CHECK_FALSE(r.error().message.empty());
        return;
    }
    REQUIRE(r->skinVertices.size() == 1);
    const SkinVertices& sv = r->skinVertices[0];
    for (std::size_t v = 0; v < sv.weights.size(); ++v) {
        for (int k = 0; k < sv.influence_count(); ++k) {
            CHECK(std::isfinite(sv.weight(v, k)));
            CHECK(sv.weight(v, k) >= 0.0f);
            CHECK(sv.joint(v, k) < kJoints);
        }
        CHECK(weight_sum(sv, v) == doctest::Approx(1.0f));
    }
}
