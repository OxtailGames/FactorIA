// A car as a glTF file made in the test, for the tests of vehicle.create (also the credits test of tools/common).
#pragma once

#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"

namespace fa::vehicle_test {

inline std::string base64(const std::vector<std::uint8_t>& d) {
    static const char* t = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    std::string out;
    for (std::size_t i = 0; i < d.size(); i += 3) {
        const std::uint32_t v = (std::uint32_t(d[i]) << 16) | (i + 1 < d.size() ? std::uint32_t(d[i + 1]) << 8 : 0) |
                                (i + 2 < d.size() ? d[i + 2] : 0);
        out += t[(v >> 18) & 63];
        out += t[(v >> 12) & 63];
        out += i + 1 < d.size() ? t[(v >> 6) & 63] : '=';
        out += i + 2 < d.size() ? t[v & 63] : '=';
    }
    return out;
}

// One node of a test model: a box of `size` or a wheel (a 16-sided cylinder along x) of the same, at `at`.
struct Node {
    std::string name;
    bool round = false;
    Vec3 at{}, size{1, 1, 1};
    int parent = -1;
};

inline std::string gltf(const std::vector<Node>& nodes, Vec3 unit = {1, 1, 1}) {
    constexpr float kTurn = 6.28318530718f;
    std::vector<std::uint8_t> buf;
    auto put = [&](const void* data, std::size_t n) {
        const auto* b = static_cast<const std::uint8_t*>(data);
        buf.insert(buf.end(), b, b + n);
    };
    std::vector<float> pos;
    std::vector<std::uint16_t> idx;
    // the box: 8 corners
    for (int i = 0; i < 8; ++i)
        pos.insert(pos.end(), {(i & 1) ? 0.5f : -0.5f, (i & 2) ? 0.5f : -0.5f, (i & 4) ? 0.5f : -0.5f});
    idx = {0, 2, 3, 0, 3, 1, 4, 5, 7, 4, 7, 6, 0, 1, 5, 0, 5, 4, 2, 6, 7, 2, 7, 3, 0, 4, 6, 0, 6, 2, 1, 3, 7, 1, 7, 5};
    const std::size_t boxVerts = 8, boxIdx = idx.size();
    for (int side = 0; side < 2; ++side)
        for (int k = 0; k < 16; ++k)
            pos.insert(pos.end(), {side ? 0.5f : -0.5f, 0.5f * std::cos(kTurn * float(k) / 16.0f),
                                   0.5f * std::sin(kTurn * float(k) / 16.0f)});
    for (std::uint16_t k = 0; k < 16; ++k) {
        const std::uint16_t n = std::uint16_t((k + 1) % 16), a = k, b = n, c = std::uint16_t(16 + n),
                            d = std::uint16_t(16 + k);
        idx.insert(idx.end(), {a, b, c, a, c, d});
    }
    for (std::uint16_t k = 1; k < 15; ++k) {
        idx.insert(idx.end(), {0, std::uint16_t(k + 1), k});
        idx.insert(idx.end(), {16, std::uint16_t(16 + k), std::uint16_t(17 + k)});
    }
    const std::size_t wheelVerts = 32, wheelIdx = idx.size() - boxIdx;
    put(pos.data(), pos.size() * sizeof(float));
    const std::size_t indexStart = buf.size();
    put(idx.data(), idx.size() * sizeof(std::uint16_t));

    Json list = Json::array(), roots = Json::array();
    for (std::size_t i = 0; i < nodes.size(); ++i) {
        const Node& n = nodes[i];
        Json j = {{"name", n.name}, {"translation", {n.at.x * unit.x, n.at.y * unit.y, n.at.z * unit.z}}};
        if (n.size.x > 0.0f) {
            j["mesh"] = n.round ? 1 : 0;
            j["scale"] = {n.size.x * unit.x, n.size.y * unit.y, n.size.z * unit.z};
        }
        list.push_back(j);
        if (n.parent < 0) roots.push_back(i);
    }
    for (std::size_t i = 0; i < nodes.size(); ++i)
        if (nodes[i].parent >= 0) list[std::size_t(nodes[i].parent)]["children"].push_back(i);
    auto mesh = [](int position, int indices, int material) {
        const Json primitive = {{"attributes", {{"POSITION", position}}}, {"indices", indices}, {"material", material}};
        return Json::object({{"primitives", Json::array({primitive})}});
    };
    const Json doc = {
        {"asset", {{"version", "2.0"}}},
        {"scene", 0},
        {"scenes", {{{"nodes", roots}}}},
        {"nodes", list},
        {"meshes", Json::array({mesh(0, 1, 0), mesh(2, 3, 1)})},
        {"materials",
         {{{"name", "paint"}, {"pbrMetallicRoughness", {{"baseColorFactor", {1, 0, 0, 1}}}}},
          {{"name", "rubber"}, {"pbrMetallicRoughness", {{"baseColorFactor", {0, 0, 0, 1}}}}}}},
        {"accessors",
         {{{"bufferView", 0},
           {"componentType", 5126},
           {"count", boxVerts},
           {"type", "VEC3"},
           {"min", {-0.5, -0.5, -0.5}},
           {"max", {0.5, 0.5, 0.5}}},
          {{"bufferView", 1}, {"componentType", 5123}, {"count", boxIdx}, {"type", "SCALAR"}},
          {{"bufferView", 0},
           {"byteOffset", boxVerts * 12},
           {"componentType", 5126},
           {"count", wheelVerts},
           {"type", "VEC3"},
           {"min", {-0.5, -0.5, -0.5}},
           {"max", {0.5, 0.5, 0.5}}},
          {{"bufferView", 1},
           {"byteOffset", boxIdx * 2},
           {"componentType", 5123},
           {"count", wheelIdx},
           {"type", "SCALAR"}}}},
        {"bufferViews",
         {{{"buffer", 0}, {"byteOffset", 0}, {"byteLength", indexStart}, {"byteStride", 12}},
          {{"buffer", 0}, {"byteOffset", indexStart}, {"byteLength", buf.size() - indexStart}}}},
        {"buffers", {{{"byteLength", buf.size()}, {"uri", "data:application/octet-stream;base64," + base64(buf)}}}}};
    return doc.dump();
}

// A car in the glTF convention (front +z, so its left is +x): a body and four wheels of radius 0.3.
inline std::vector<Node> car(const std::array<const char*, 4>& names = {"wheel_FL", "wheel_FR", "wheel_RL",
                                                                        "wheel_RR"}) {
    return {{"body", false, {0, 0.75f, 0}, {1.7f, 0.9f, 4.0f}},
            {names[0], true, {0.75f, 0.3f, 1.3f}, {0.2f, 0.6f, 0.6f}},
            {names[1], true, {-0.75f, 0.3f, 1.3f}, {0.2f, 0.6f, 0.6f}},
            {names[2], true, {0.75f, 0.3f, -1.3f}, {0.2f, 0.6f, 0.6f}},
            {names[3], true, {-0.75f, 0.3f, -1.3f}, {0.2f, 0.6f, 0.6f}}};
}

}  // namespace fa::vehicle_test
