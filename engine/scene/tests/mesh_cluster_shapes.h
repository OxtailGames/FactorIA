#pragma once
// The test meshes of the cluster tests (M129.2), made with the engine's own sines so that every platform has the same.

#include <cmath>

#include "fa/core/det_math.h"
#include "fa/scene/mesh_clusters.h"

namespace fa::cluster_shapes {

inline constexpr float kTurn = 6.2831853071795864f;

// A number from 0 to 1 that depends only on the two integers.
inline float speckle(int x, int y) {
    std::uint32_t h = std::uint32_t(x) * 0x9E3779B1u ^ std::uint32_t(y) * 0x85EBCA77u;
    h ^= h >> 15;
    h *= 0x2C1B3CCDu;
    h ^= h >> 13;
    return float(h & 0xFFFFu) / 65535.0f;
}

// Wind weights (COLOR_1) that depend only on the position: branch weight that changes from one vertex to the next on a
// grid of 0.1 m, a leaf weight that grows along z.
inline std::uint32_t windy_weights(const Vec3& p) {
    const int x = int(p.x * 10.0f + 0.5f), z = int(p.z * 10.0f + 0.5f);
    const std::uint32_t branch = ((x / 2 + z / 2) % 2) != 0 ? 255u : 0u;
    const std::uint32_t leaf = std::uint32_t(z % 64) * 3u;
    return (branch << 8) | (leaf << 16) | (std::uint32_t((x + z) % 4) * 64u << 24);
}

// The quads of a grid of (w+1) * (h+1) vertices, row by row from `first`.
inline void grid_indices(clusters::Source& s, int w, int h, std::uint32_t first) {
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            const std::uint32_t a = first + std::uint32_t(y * (w + 1) + x), b = a + 1, c = a + std::uint32_t(w + 1),
                                d = c + 1;
            for (const std::uint32_t i : {a, c, b, b, c, d}) s.indices.push_back(i);
        }
}

// A closed sphere of radius 1 with its texture seam down one meridian.
inline clusters::Source sphere(int stacks, int slices) {
    clusters::Source s;
    for (int y = 0; y <= stacks; ++y)
        for (int x = 0; x <= slices; ++x) {
            const float v = float(y) / float(stacks), u = float(x) / float(slices);
            const float polar = v * kTurn * 0.5f, around = float(x % slices) / float(slices) * kTurn;
            const float r = y == 0 || y == stacks ? 0.0f : det::sin(polar);
            const Vec3 p{r * det::cos(around), det::cos(polar), r * det::sin(around)};
            s.positions.push_back(p);
            s.normals.push_back(p);
            s.uv0.push_back({u, v});
            s.tangents.push_back({-det::sin(around), 0, det::cos(around), 1});
        }
    grid_indices(s, slices, stacks, 0);
    return s;
}

// A square of side n / 10 metres with bumps.
inline clusters::Source terrain(int n, float height) {
    clusters::Source s;
    for (int y = 0; y <= n; ++y)
        for (int x = 0; x <= n; ++x) {
            const float h = height * det::sin(float(x) * 0.11f) * det::cos(float(y) * 0.07f) + 0.02f * speckle(x, y);
            s.positions.push_back({float(x) * 0.1f, h, float(y) * 0.1f});
            s.uv0.push_back({float(x) / float(n), float(y) / float(n)});
        }
    grid_indices(s, n, n, 0);
    return s;
}

// A flat sheet with a square hole in the middle, and colours.
inline clusters::Source sheet(int n) {
    clusters::Source s;
    for (int y = 0; y <= n; ++y)
        for (int x = 0; x <= n; ++x) {
            s.positions.push_back({float(x) * 0.1f, 0, float(y) * 0.1f});
            s.normals.push_back({0, 1, 0});
            s.colors.push_back(0xFF000000u | std::uint32_t(x * 255 / n));
        }
    for (int y = 0; y < n; ++y)
        for (int x = 0; x < n; ++x) {
            if (x > n / 3 && x < n / 2 && y > n / 3 && y < n / 2) continue;
            const std::uint32_t a = std::uint32_t(y * (n + 1) + x), b = a + 1, c = a + std::uint32_t(n + 1), d = c + 1;
            for (const std::uint32_t i : {a, c, b, b, c, d}) s.indices.push_back(i);
        }
    return s;
}

// A torus in three materials, with texture seams both ways.
inline clusters::Source torus(int around, int across) {
    clusters::Source s;
    for (int part = 0; part < 3; ++part) {
        const std::uint32_t first = std::uint32_t(s.positions.size());
        const std::size_t indices = s.indices.size();
        const int from = around * part / 3, to = around * (part + 1) / 3;
        for (int y = 0; y <= across; ++y)
            for (int x = from; x <= to; ++x) {
                const float a = float(x % around) / float(around) * kTurn;
                const float b = float(y % across) / float(across) * kTurn;
                const Vec3 n{det::cos(a) * det::cos(b), det::sin(b), det::sin(a) * det::cos(b)};
                s.positions.push_back(Vec3{det::cos(a), 0, det::sin(a)} + n * 0.35f);
                s.normals.push_back(n);
                s.uv0.push_back({float(x) / float(around) * 6.0f, float(y) / float(across)});
                s.uv1.push_back({float(x) / float(around), float(y) / float(across)});
            }
        grid_indices(s, to - from, across, first);
        clusters::SourcePart p;
        p.name = "part" + std::to_string(part);
        p.material = part;
        p.firstIndex = std::uint32_t(indices);
        p.indexCount = std::uint32_t(s.indices.size() - indices);
        s.parts.push_back(p);
    }
    return s;
}

// An arm of two joints: a tube of radius 0.3 from y = 0 to 4, open at the ends, with its texture seam down one side. The
// lower joint is at the origin and the upper one at y = 2; the weights go from one to the other between y = 1.5 and 2.5.
inline clusters::Source arm(int rings, int sides) {
    clusters::Source s;
    for (int y = 0; y <= rings; ++y)
        for (int x = 0; x <= sides; ++x) {
            const float v = float(y) / float(rings), u = float(x) / float(sides);
            const float around = float(x % sides) / float(sides) * kTurn;
            const Vec3 out{det::cos(around), 0, det::sin(around)};
            s.positions.push_back(out * 0.3f + Vec3{0, v * 4.0f, 0});
            s.normals.push_back(out);
            s.uv0.push_back({u, v});
            const float up = std::fmin(std::fmax(v * 4.0f - 1.5f, 0.0f), 1.0f);
            const auto high = std::uint16_t(up * 65535.0f + 0.5f);
            s.joints.push_back({0, 1, 0, 0});
            s.weights.push_back({std::uint16_t(65535 - high), high, 0, 0});
        }
    grid_indices(s, sides, rings, 0);
    s.jointCount = 2;
    s.pivots = {{0, 0, 0}, {0, 2, 0}};
    return s;
}

// A rough closed surface like a scan, with fins on some edges (non-manifold), repeated and empty triangles.
inline clusters::Source scan(int n) {
    clusters::Source s = sphere(n, n);
    s.uv0.clear();
    s.tangents.clear();
    s.normals.clear();
    for (int y = 1; y < n; ++y)
        for (int x = 0; x <= n; ++x) {
            Vec3& p = s.positions[std::size_t(y * (n + 1) + x)];
            p *= 1.0f + 0.03f * speckle(x % n, y);
        }
    const std::size_t count = s.indices.size();
    for (std::size_t i = 0; i < count; i += 3 * 97) {
        const std::uint32_t a = s.indices[i], b = s.indices[i + 1];
        const std::uint32_t tip = std::uint32_t(s.positions.size());
        s.positions.push_back(s.positions[a] * 1.08f);
        for (const std::uint32_t v : {a, b, tip}) s.indices.push_back(v);               // a fin
        for (const std::uint32_t v : {a, b, s.indices[i + 2]}) s.indices.push_back(v);  // twice
        for (const std::uint32_t v : {a, a, b}) s.indices.push_back(v);                 // no area
    }
    return s;
}

}  // namespace fa::cluster_shapes
