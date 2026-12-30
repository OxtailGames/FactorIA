// M109 W4a: the CPU side of the ocean (ocean_lod.h): which nodes draw it for a camera, that two neighbours of different levels share their edge
// (the morph moves the displaced point), that the vertex stage's twin gives the height water_waves_at_rest() gives (so a boat floats on the
// wave that is drawn), the foam plan and the numbers the GLSL shares with the C++. No GPU: the pictures are in water3d_tests.cpp.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <fstream>
#include <functional>
#include <map>
#include <sstream>
#include <string>
#include <tuple>
#include <vector>

#include "fa/scene/water.h"
#include "fa_test_paths.h"
#include "ocean_lod.h"
#include "renderer_water.h"

using namespace fa;
using namespace fa::render;

namespace {

// A deterministic generator for the cameras (the tests never use rand()).
struct Lcg {
    std::uint64_t s = 0x2545F4914F6CDD1Dull;
    float next() {
        s = s * 6364136223846793005ull + 1442695040888963407ull;
        return float((s >> 40) & 0xFFFFFF) / float(0x1000000);
    }
    float range(float a, float b) { return a + (b - a) * next(); }
};

struct Box {
    double x0, z0, x1, z1;
};
Box box_of(const OceanNode& n) {
    const double s = double(n.size());
    return {double(n.ix) * s, double(n.iz) * s, double(n.ix + 1) * s, double(n.iz + 1) * s};
}

OceanSelection select(Vec3 cam, float level, float farDist, const std::function<bool(Vec3, Vec3)>& vis = {}) {
    OceanSelection sel;
    select_ocean_nodes(cam, level, farDist, 1.0f, vis, sel);
    return sel;
}

struct Camera3 {
    Vec3 pos;
    float level, farDist;
};
std::vector<Camera3> cameras() {
    std::vector<Camera3> out;
    Lcg rng;
    for (float height : {0.4f, 3.0f, 40.0f, 600.0f})
        for (float farDist : {300.0f, 1500.0f, 20000.0f})
            for (int i = 0; i < 3; ++i)
                out.push_back({{rng.range(-300.0f, 300.0f), 2.0f + height, rng.range(-300.0f, 300.0f)}, 2.0f, farDist});
    return out;
}

}  // namespace

TEST_CASE("ocean lod: the ranges and the patch follow the formulas the shader has") {
    CHECK(ocean_node_size(0) == 8.0f);
    CHECK(ocean_node_size(3) == 64.0f);
    CHECK(ocean_range(-1) == 0.0f);
    CHECK(ocean_range(0) == 24.0f);
    CHECK(ocean_range(1) == 72.0f);
    CHECK(ocean_morph_start(0) == 12.0f);
    CHECK(ocean_morph_start(2) == doctest::Approx(4.5f * 32.0f - 24.0f));
    CHECK(ocean_morph(1, ocean_morph_start(1)) == 0.0f);
    CHECK(ocean_morph(1, ocean_range(1)) == 1.0f);
    CHECK(ocean_morph(1, 0.5f * (ocean_morph_start(1) + ocean_range(1))) == doctest::Approx(0.5f));
    // each range is a whole node and a half away from the one before it: the morph of a fine node ends where the coarse one has not begun
    for (int l = 1; l <= kOceanMaxLevel; ++l) CHECK(ocean_range(l) - ocean_range(l - 1) >= 2.83f * ocean_node_size(l));
    // Water.nearDetail: the same rule from a finer finest node, and nothing changes without it
    CHECK(ocean_node_size(-1) == 4.0f);
    CHECK(ocean_node_size(-2) == 2.0f);
    CHECK(ocean_range(-3, 2) == 0.0f);
    CHECK(ocean_range(-2, 2) == 6.0f);
    CHECK(ocean_range(-1, 2) == 18.0f);
    CHECK(ocean_range(0, 2) == 42.0f);
    CHECK(ocean_morph_start(-2, 2) == 3.0f);
    CHECK(ocean_morph_start(0, 2) == 30.0f);
    for (int l = -1; l <= kOceanMaxLevel; ++l)
        CHECK(ocean_range(l, 2) - ocean_range(l - 1, 2) >= 2.83f * ocean_node_size(l));
    CHECK(ocean_patch_cells(1.0f) == 16);
    CHECK(ocean_patch_cells(0.75f) == 12);
    CHECK(ocean_patch_cells(0.5f) == 8);
    CHECK(ocean_patch_cells(0.0f) == 8);
    CHECK(ocean_patch_cells(std::nanf("")) == 16);
}

TEST_CASE("ocean lod: the nodes are cells of the world's grid, they tile the water with no gap or overlap, and the "
          "count stays small") {
    for (const Camera3& c : cameras()) {
        const OceanSelection sel = select(c.pos, c.level, c.farDist);
        INFO("camera " << c.pos.x << " " << c.pos.y << " " << c.pos.z << " far " << c.farDist);
        if (sel.nodes.empty()) {  // higher than the far plane: no water within reach
            CHECK(c.pos.y - c.level >= c.farDist);
            continue;
        }
        CHECK(sel.nodes.size() < 1500);
        CHECK(ocean_range(sel.topLevel) >= std::min(c.farDist, kOceanMaxDistance));
        CHECK(sel.visited >= sel.nodes.size());
        // the same camera gives the same nodes in the same order
        const OceanSelection again = select(c.pos, c.level, c.farDist);
        REQUIRE(again.nodes.size() == sel.nodes.size());
        for (std::size_t i = 0; i < sel.nodes.size(); ++i) {
            CHECK(again.nodes[i].level == sel.nodes[i].level);
            CHECK(again.nodes[i].ix == sel.nodes[i].ix);
            CHECK(again.nodes[i].iz == sel.nodes[i].iz);
        }
        // no overlap
        for (std::size_t i = 0; i < sel.nodes.size(); ++i)
            for (std::size_t j = i + 1; j < sel.nodes.size(); ++j) {
                const Box a = box_of(sel.nodes[i]), b = box_of(sel.nodes[j]);
                const bool overlap = a.x0 < b.x1 && b.x0 < a.x1 && a.z0 < b.z1 && b.z0 < a.z1;
                if (overlap) {
                    FAIL_CHECK("nodes " << i << " and " << j << " overlap");
                    return;
                }
            }
        // no gap: every point within half the range is in exactly one node
        Lcg rng;
        for (int n = 0; n < 300; ++n) {
            const float r = 0.5f * std::min(c.farDist, kOceanMaxDistance), h = c.pos.y - c.level;
            if (r <= h) break;  // the camera is higher than that: nothing of the water is within the range
            const float rho = std::sqrt(r * r - h * h) * std::sqrt(rng.next()), a = rng.range(0.0f, 6.2831853f);
            const double px = double(c.pos.x) + double(rho) * std::cos(double(a)),
                         pz = double(c.pos.z) + double(rho) * std::sin(double(a));
            int inside = 0;
            for (const OceanNode& node : sel.nodes) {
                const Box b = box_of(node);
                if (px >= b.x0 && px < b.x1 && pz >= b.z0 && pz < b.z1) ++inside;
            }
            if (inside != 1) {
                FAIL_CHECK("the point " << px << ", " << pz << " is in " << inside << " nodes");
                return;
            }
        }
    }
}

TEST_CASE("ocean lod: a node covers more of the water as the camera is farther from it, and a frustum test drops the "
          "nodes it rejects") {
    const OceanSelection all = select({0, 5, 0}, 0.0f, 2000.0f);
    // the node under the camera is the finest and the farthest ones the widest
    int minLevel = 99, maxLevel = -1;
    for (const OceanNode& n : all.nodes) {
        minLevel = std::min(minLevel, n.level);
        maxLevel = std::max(maxLevel, n.level);
    }
    CHECK(minLevel == 0);
    CHECK(maxLevel >= 4);
    // seen from 300 m up there is no node of the finest levels
    const OceanSelection high = select({0, 300, 0}, 0.0f, 2000.0f);
    int highMin = 99;
    for (const OceanNode& n : high.nodes) highMin = std::min(highMin, n.level);
    CHECK(highMin >= 3);
    CHECK(high.nodes.size() < all.nodes.size());
    // a half space in front of the camera
    const OceanSelection front = select({0, 5, 0}, 0.0f, 2000.0f, [](Vec3, Vec3 hi) { return hi.x > 0.0f; });
    CHECK(front.nodes.size() < all.nodes.size());
    CHECK(front.nodes.size() > 0);
    for (const OceanNode& n : front.nodes) CHECK(n.x0() + n.size() > 0.0f);
    // a camera nowhere (not finite, or far from the origin) selects nothing
    CHECK(select({std::nanf(""), 5, 0}, 0.0f, 100.0f).nodes.empty());
    CHECK(select({3.0e7f, 5, 0}, 0.0f, 100.0f).nodes.empty());
    CHECK(select({2.0e6f, 5, 0}, 0.0f, 100.0f).nodes.empty());  // past 1000 km (kLimit)
    CHECK_FALSE(select({5.0e5f, 5, 0}, 0.0f, 100.0f).nodes.empty());
}

TEST_CASE(
    "ocean lod: neighbours differ by one level at most, and the edge they share is the same line in the waves too") {
    Water water;
    water.shape = WaterShape::Ocean;
    water.windSpeed = 14.0f;
    water.choppiness = 0.6f;
    water.oceanWaveCount = 24;
    const WaterWaveSet set = ocean_gpu_set(water_wave_set(water, WindField{}));
    std::array<float, kWaterPackMaxFloats> pack{};
    int pairs = 0, fineVertices = 0, finestNodes = 0;
    std::vector<std::pair<Camera3, int>> runs;  // every camera without finer levels, the low ones with both as well
    for (const Camera3& c : cameras()) {
        runs.push_back({c, 0});
        if (c.pos.y - c.level < 10.0f && c.farDist < 1000.0f) runs.push_back({c, 2});
    }
    for (const auto& [c, fine] : runs) {
        OceanSelection sel;
        select_ocean_nodes(c.pos, c.level, c.farDist, 1.0f, {}, sel, fine);
        for (const OceanNode& node : sel.nodes) finestNodes += node.level == -2 ? 1 : 0;
        const double ax = std::round(double(c.pos.x)), az = std::round(double(c.pos.z));
        pack_water_waves_anchored(set, ax, az, pack.data());
        OceanVertexParams p;
        p.pack = pack.data();
        p.time = 17.25f;
        p.anchorX = float(ax);
        p.anchorZ = float(az);
        p.camera = c.pos;
        p.level = c.level;
        p.patchCells = 16;
        p.fineLevels = fine;
        const int P = p.patchCells;
        INFO("camera " << c.pos.x << " " << c.pos.y << " " << c.pos.z << " far " << c.farDist);
        // The nodes by (level, ix, iz): the neighbours and the coarse nodes a vertex lies on are looked up, never searched for (a selection of
        // some thousand nodes would make the pair loops quadratic).
        std::map<std::tuple<int, std::int64_t, std::int64_t>, std::size_t> byCell;
        for (std::size_t i = 0; i < sel.nodes.size(); ++i)
            byCell[{sel.nodes[i].level, std::int64_t(sel.nodes[i].ix), std::int64_t(sel.nodes[i].iz)}] = i;
        // The levels of the neighbours: every node looks at the nodes of its own level and the coarser ones (a few cells each, a coarse cell is
        // as big as the node or bigger), so a pair of any two levels is met once, by its finer node; a pair of one level, by its first.
        for (std::size_t i = 0; i < sel.nodes.size(); ++i) {
            const Box a = box_of(sel.nodes[i]);
            for (int level = sel.nodes[i].level; level <= kOceanMaxLevel; ++level) {
                const double s = double(ocean_node_size(level));
                const std::int64_t xLo = std::int64_t(std::floor(a.x0 / s)) - 1,
                                   xHi = std::int64_t(std::floor(a.x1 / s)) + 1;
                const std::int64_t zLo = std::int64_t(std::floor(a.z0 / s)) - 1,
                                   zHi = std::int64_t(std::floor(a.z1 / s)) + 1;
                for (std::int64_t ix = xLo; ix <= xHi; ++ix)
                    for (std::int64_t iz = zLo; iz <= zHi; ++iz) {
                        const auto it = byCell.find({level, ix, iz});
                        if (it == byCell.end() || (level == sel.nodes[i].level && it->second <= i))
                            continue;  // each pair once
                        const std::size_t j = it->second;
                        const Box b = box_of(sel.nodes[j]);
                        const bool sideX = (a.x1 == b.x0 || b.x1 == a.x0) && a.z0 < b.z1 && b.z0 < a.z1;
                        const bool sideZ = (a.z1 == b.z0 || b.z1 == a.z0) && a.x0 < b.x1 && b.x0 < a.x1;
                        if (!sideX && !sideZ) continue;
                        ++pairs;
                        if (std::abs(sel.nodes[i].level - sel.nodes[j].level) > 1) {
                            FAIL_CHECK("nodes " << i << " and " << j << " touch with levels " << sel.nodes[i].level
                                                << " and " << sel.nodes[j].level);
                            return;
                        }
                    }
            }
        }
        // the vertices on the edges of a node that has a coarser neighbour
        for (const OceanNode& a : sel.nodes) {
            for (int e = 0; e < 4; ++e) {
                for (int t = 1; t < P; t += 2) {  // the vertices of the edge that are odd along it
                    const int gx = e == 0 ? 0 : e == 1 ? P : t, gz = e == 2 ? 0 : e == 3 ? P : t;
                    float morph = -1.0f;
                    const Vec3 pa = ocean_vertex_position(p, a, gx, gz, &morph);
                    const Vec2 lat = ocean_vertex_lattice(p, a, gx, gz);
                    (void)lat;
                    const double wx = double(a.x0()) + double(a.size()) * double(gx) / double(P),
                                 wz = double(a.z0()) + double(a.size()) * double(gz) / double(P);
                    // the nodes one level coarser that hold the point (two or four when it is on a shared edge)
                    const double sb = double(ocean_node_size(a.level + 1));
                    std::vector<const OceanNode*> holders;
                    for (std::int64_t ix = std::int64_t(std::floor(wx / sb)) - 1;
                         ix <= std::int64_t(std::floor(wx / sb)) + 1; ++ix)
                        for (std::int64_t iz = std::int64_t(std::floor(wz / sb)) - 1;
                             iz <= std::int64_t(std::floor(wz / sb)) + 1; ++iz) {
                            const auto it = byCell.find({a.level + 1, ix, iz});
                            if (it != byCell.end()) holders.push_back(&sel.nodes[it->second]);
                        }
                    for (const OceanNode* bp : holders) {
                        const OceanNode& b = *bp;
                        const Box bb = box_of(b);
                        const double eps = 1e-6;
                        if (wx < bb.x0 - eps || wx > bb.x1 + eps || wz < bb.z0 - eps || wz > bb.z1 + eps) continue;
                        // the point is on the edge of a coarser node: it must have moved onto that node's own line
                        ++fineVertices;
                        CHECK(morph == doctest::Approx(1.0f).epsilon(1e-3));
                        const double cell = double(b.size()) / double(P);
                        // the two coarse vertices around it (along the edge)
                        const bool alongX = e >= 2;
                        const double w0 = (alongX ? wx : wz) - double(a.size()) / double(P),
                                     w1 = (alongX ? wx : wz) + double(a.size()) / double(P);
                        auto coarse = [&](double w) {
                            const double gxb = ((alongX ? w : wx) - bb.x0) / cell,
                                         gzb = ((alongX ? wz : w) - bb.z0) / cell;
                            float m = -1.0f;
                            const Vec3 q =
                                ocean_vertex_position(p, b, int(std::lround(gxb)), int(std::lround(gzb)), &m);
                            CHECK(m < 1e-3f);  // the coarse node's own vertex there does not move
                            return q;
                        };
                        const Vec3 q0 = coarse(w0), q1 = coarse(w1);
                        CHECK(std::fabs(pa.x - 0.5f * (q0.x + q1.x)) < 2e-3f);
                        CHECK(std::fabs(pa.y - 0.5f * (q0.y + q1.y)) < 2e-3f);
                        CHECK(std::fabs(pa.z - 0.5f * (q0.z + q1.z)) < 2e-3f);
                    }
                }
            }
        }
    }
    CHECK(pairs > 100);
    CHECK(fineVertices > 50);  // the test looked at something
    CHECK(finestNodes > 20);   // and at the finer levels
}

TEST_CASE("ocean lod: the vertex stage's twin puts the vertex where water_waves_at_rest says the wave is (a boat "
          "floats on what is drawn)") {
    Water water;
    water.shape = WaterShape::Ocean;
    water.windSpeed = 12.0f;
    water.swellHeight = 2.0f;
    water.choppiness = 0.2f;
    water.oceanWaveCount = 20;
    const WaterWaveSet set = water_wave_set(water, WindField{});
    const WaterWaveSet sorted = ocean_gpu_set(set);
    const double time = 12.5;
    // near the origin and 5 km from it: the anchor keeps the phases exact
    for (double base : {0.0, 5000.0, -23000.0}) {
        const Vec3 cam{float(base + 0.37), 6.0f, float(base * 0.5 - 0.61)};
        const double ax = std::round(double(cam.x)), az = std::round(double(cam.z));
        std::array<float, kWaterPackMaxFloats> pack{};
        pack_water_waves_anchored(sorted, ax, az, pack.data());
        OceanVertexParams p;
        p.pack = pack.data();
        p.time = float(water_wrap_time(time));
        p.anchorX = float(ax);
        p.anchorZ = float(az);
        p.camera = cam;
        p.level = 2.5f;
        p.patchCells = 16;
        const OceanSelection sel = select(cam, p.level, 500.0f);
        int checked = 0;
        for (const OceanNode& n : sel.nodes) {
            if (n.level != 0) continue;
            for (int gz = 0; gz <= 16; gz += 2)
                for (int gx = 0; gx <= 16; gx += 2) {
                    const Vec2 rest = ocean_vertex_lattice(p, n, gx, gz);
                    const Vec3 pos = ocean_vertex_position(p, n, gx, gz);
                    const WaterSample s = water_waves_at_rest(set, rest.x, rest.y, time);
                    INFO("base " << base << " node " << n.ix << "," << n.iz << " vertex " << gx << "," << gz);
                    // the fade has not started within 8 wavelengths of the camera: the shortest wave is 1 m, and 24 m is the range of the node
                    const float dist = length(Vec3{rest.x, p.level, rest.y} - cam);
                    if (dist > 7.5f) continue;
                    CHECK(std::fabs(pos.x - (rest.x + s.displacement.x)) < 3e-3f);
                    CHECK(std::fabs(pos.z - (rest.y + s.displacement.y)) < 3e-3f);
                    CHECK(std::fabs(pos.y - (p.level + s.height)) < 3e-3f);
                    // water_sample_waves (what a boat asks) finds the same height at the displaced point, to the error of its inversion
                    const WaterSample at = water_sample_waves(set, pos.x, pos.z, time);
                    CHECK(std::fabs(pos.y - (p.level + at.height)) < 0.06f);
                    ++checked;
                }
        }
        CHECK(checked > 20);
    }
}

TEST_CASE("ocean lod: the short waves fade with the distance and the long ones stay; the sorted set is the same sea") {
    // two waves by hand: 2 m long and 200 m long
    std::array<float, kWaterPackMaxFloats> pack{};
    pack[0] = 2.0f;
    auto wave = [&](int i, float len, float amp) {
        pack[std::size_t(4 * (1 + 2 * i))] = 1.0f;  // direction (1, 0)
        pack[std::size_t(4 * (1 + 2 * i) + 2)] = len;
        pack[std::size_t(4 * (1 + 2 * i) + 3)] = amp;
        pack[std::size_t(4 * (2 + 2 * i))] = 0.0f;  // no steepness
    };
    wave(0, 2.0f, 0.5f);
    wave(1, 200.0f, 2.0f);
    OceanVertexParams p;
    p.pack = pack.data();
    p.patchCells = 16;
    const Vec2 rest{3.0f, 1.0f};
    const float big = 2.0f * std::sin(6.2831853f * 3.0f / 200.0f), small = 0.5f * std::sin(6.2831853f * 3.0f / 2.0f);
    CHECK(ocean_displacement(p, rest, 1.0f).y == doctest::Approx(big + small).epsilon(1e-3));
    CHECK(ocean_displacement(p, rest, 300.0f).y ==
          doctest::Approx(big).epsilon(1e-3));  // the 2 m wave is gone from 48 m
    CHECK(ocean_displacement(p, rest, 1000.0f).y ==
          doctest::Approx(big).epsilon(1e-3));  // the 200 m one fades from 1600 m
    CHECK(ocean_displacement(p, rest, 1.0e6f).y == doctest::Approx(0.0f).scale(1.0));
    // the wave in the middle of its fade is half there
    CHECK(ocean_displacement(p, rest, 28.0f).y == doctest::Approx(big + 0.5f * small).epsilon(1e-3));

    // the order the GPU is given is another one with the same sum
    Water water;
    water.shape = WaterShape::Ocean;
    water.windSpeed = 9.0f;
    water.swellHeight = 3.0f;
    water.oceanWaveCount = 24;
    const WaterWaveSet set = water_wave_set(water, WindField{}), sorted = ocean_gpu_set(set);
    REQUIRE(sorted.count == set.count);
    for (int i = 1; i < sorted.count; ++i) {
        const WaterWave &a = sorted.waves[std::size_t(i - 1)], &b = sorted.waves[std::size_t(i)];
        CHECK(std::fabs(a.amplitude) / a.wavelength >= std::fabs(b.amplitude) / b.wavelength);
    }
    for (float x : {0.0f, 13.7f, -250.2f}) {
        const WaterSample a = water_waves_at_rest(set, x, 3.3f, 40.0), b = water_waves_at_rest(sorted, x, 3.3f, 40.0);
        CHECK(a.height == doctest::Approx(b.height).epsilon(1e-4).scale(1.0));
        CHECK(a.displacement.x == doctest::Approx(b.displacement.x).epsilon(1e-4).scale(1.0));
    }
}

TEST_CASE(
    "ocean lod: the whitecaps follow the wind, and the foam plan puts that share of the surface under its threshold") {
    Water water;
    water.shape = WaterShape::Ocean;
    water.whitecaps = 1.0f;
    auto coverage = [&](float wind, float whitecaps) {
        water.windSpeed = wind;
        water.whitecaps = whitecaps;
        return water_whitecap_coverage(water, WindField{});
    };
    CHECK(coverage(0.0f, 1.0f) == 0.0f);
    CHECK(coverage(3.0f, 1.0f) == 0.0f);  // a calm sea has no foam
    CHECK(coverage(8.0f, 1.0f) > 0.0f);
    float last = 0.0f;
    for (float wind : {5.0f, 8.0f, 12.0f, 16.0f, 20.0f, 22.0f}) {
        CHECK(coverage(wind, 1.0f) > last);
        last = coverage(wind, 1.0f);
    }
    CHECK(coverage(22.0f, 1.0f) == doctest::Approx(0.6f));
    CHECK(coverage(60.0f, 1.0f) == doctest::Approx(0.6f));  // no more than a storm
    CHECK(coverage(15.0f, 0.0f) == 0.0f);                   // whitecaps 0: none at any wind
    CHECK(coverage(15.0f, 0.5f) == doctest::Approx(0.5f * coverage(15.0f, 1.0f)));
    CHECK(coverage(15.0f, 1.0f) == coverage(15.0f, 1.0f));  // deterministic
    Water lake;
    lake.windSpeed = 30.0f;
    CHECK(water_whitecap_coverage(lake, WindField{}) == 0.0f);  // a lake has no whitecaps

    water.windSpeed = 14.0f;
    water.choppiness = 0.6f;
    water.oceanWaveCount = 24;
    const WaterWaveSet set = ocean_gpu_set(water_wave_set(water, WindField{}));
    CHECK(ocean_foam_plan(set, 0.0f).threshold <= -5.0f);  // no foam: the threshold is out of reach
    CHECK(ocean_foam_plan(set, std::nanf("")).threshold <= -5.0f);
    float lastThreshold = -100.0f;
    for (float c : {0.02f, 0.1f, 0.25f, 0.5f, 0.75f, 0.95f}) {
        const OceanFoamPlan plan = ocean_foam_plan(set, c);
        CHECK(plan.threshold > lastThreshold);
        CHECK(plan.width > 0.0f);
        CHECK(plan.variance > 0.0f);
        lastThreshold = plan.threshold;
    }
    CHECK(ocean_foam_plan(set, 0.5f).threshold == doctest::Approx(1.0f).epsilon(0.02));
    // the share of the sea whose jacobian is under the threshold is about the coverage asked for
    Lcg rng;
    std::vector<float> jac;
    for (int i = 0; i < 6000; ++i)
        jac.push_back(
            water_waves_at_rest(set, rng.range(-3000.0f, 3000.0f), rng.range(-3000.0f, 3000.0f), 20.0).jacobian);
    auto share = [&](float c) {
        const float thr = ocean_foam_plan(set, c).threshold;
        return float(std::count_if(jac.begin(), jac.end(), [&](float j) { return j < thr; })) / float(jac.size());
    };
    CHECK(share(0.1f) < share(0.3f));
    CHECK(share(0.3f) < share(0.6f));
    CHECK(share(0.3f) > 0.12f);
    CHECK(share(0.3f) < 0.5f);
}

TEST_CASE("ocean lod: the numbers the shaders share with the C++ are equal") {
    auto read = [](const char* relative) {
        std::ifstream in(std::string(FA_REPO_ROOT) + "/" + relative, std::ios::binary);
        std::stringstream ss;
        ss << in.rdbuf();
        return ss.str();
    };
    const std::string waves = read("engine/render/shaders/water_waves.glsl"),
                      water = read("engine/render/shaders/water3d.glsl");
    REQUIRE_FALSE(waves.empty());
    REQUIRE_FALSE(water.empty());
    auto constant = [&](const char* name) {
        const std::string key = std::string("const float ") + name + " = ";
        const std::size_t at = waves.find(key);
        REQUIRE_MESSAGE(at != std::string::npos, name << " is not declared in water_waves.glsl");
        return std::stof(waves.substr(at + key.size()));
    };
    CHECK(constant("FA_OCEAN_NODE0") == kOceanNodeSize);
    CHECK(constant("FA_OCEAN_VERTEX_FADE_START") == kOceanVertexFadeStart);
    CHECK(constant("FA_OCEAN_VERTEX_FADE_END") == kOceanVertexFadeEnd);
    CHECK(constant("FA_OCEAN_FRAGMENT_FADE_START") == kOceanFragmentFadeStart);
    CHECK(constant("FA_OCEAN_FRAGMENT_FADE_END") == kOceanFragmentFadeEnd);
    CHECK(constant("FA_OCEAN_HAZE_START") == kOceanHazeStart);
    // the morph range of the vertex stage: from 4.5 s - 3 s0 over 1.5 s (ocean_morph_start .. ocean_range of the node of width s)
    CHECK(water.find("(dist - (4.5 * ps - 3.0 * finest)) / (1.5 * ps)") != std::string::npos);
    CHECK(water.find("finest = FA_OCEAN_NODE0 * (fa_w0.y < 2.5 ? 1.0 : (fa_w0.y < 3.5 ? 0.5 : 0.25))") !=
          std::string::npos);
    CHECK(ocean_morph_start(2) == doctest::Approx(4.5f * ocean_node_size(2) - 3.0f * kOceanNodeSize));
    CHECK(ocean_range(2) - ocean_morph_start(2) == doctest::Approx(1.5f * ocean_node_size(2)));
    CHECK(waves.find("FA_OCEAN_VERTEX_FADE_START * cells * len, FA_OCEAN_VERTEX_FADE_END * cells * len") !=
          std::string::npos);
}
