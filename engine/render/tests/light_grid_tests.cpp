// The grid of lights in world space, the CPU half (src/light_grid.h; docs/design/ARCHITECTURE_LIGHT_GRID.md). No GPU. What a
// point gets from the grid is compared with a brute-force reference over every light, the probabilities of the random choice
// must add up to 1 and match the frequencies of the choice itself, and the edges: no light, a thousand lights in one cell, a
// light bigger than the grid, a moved floating origin, values that are refused, emissive meshes and the caps.
#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <limits>
#include <set>
#include <vector>

#include "light_grid.h"

using namespace fa;
using namespace fa::render;

namespace {

struct Lcg {
    std::uint32_t s;
    float next() {  // [0, 1)
        s = s * 1664525u + 1013904223u;
        return float(s >> 8) / 16777216.0f;
    }
    float in(float lo, float hi) { return lo + (hi - lo) * next(); }
};

GridLight point_light(std::uint64_t id, const Vec3& p, float range, float intensity = 1.0f) {
    GridLight l;
    l.id = id;
    l.position = p;
    l.range = range;
    l.color = {intensity, intensity, intensity};
    return l;
}

// Point, spot and area lights of all sizes (a few bigger than the biggest cell) and two suns.
std::vector<GridLight> random_lights(std::uint32_t seed, int count, float half) {
    Lcg r{seed};
    std::vector<GridLight> out;
    for (int i = 0; i < count; ++i) {
        const float size = std::exp(r.in(std::log(0.05f), std::log(150.0f)));
        GridLight l = point_light(std::uint64_t(i) + 10, {r.in(-half, half), r.in(-half, half), r.in(-half, half)}, size,
                                  r.in(0.1f, 20.0f));
        if (i % 5 == 1) {
            l.type = GridLightType::Spot;
            l.cosOuter = 0.8f;
        } else if (i % 7 == 2) {
            l.type = GridLightType::Area;
            l.halfWidth = r.in(0.1f, 3.0f);
            l.halfHeight = r.in(0.1f, 3.0f);
            l.extent = std::sqrt(l.halfWidth * l.halfWidth + l.halfHeight * l.halfHeight);
        }
        if (i % 97 == 3) l.range = 20000.0f;
        out.push_back(l);
    }
    for (std::uint64_t i = 0; i < 2; ++i) {
        GridLight sun;
        sun.id = 1 + i;
        sun.type = GridLightType::Directional;
        sun.color = {1, 1, 1};
        out.push_back(sun);
    }
    return out;
}

bool build(LightGrid& g, const std::vector<GridLight>& lights, const DVec3& origin = {}, const Vec3& camera = {}) {
    g.begin();
    for (const GridLight& l : lights) g.add(l);
    return g.build(origin, camera);
}

// The reference: every local light (by id) whose sphere holds the point.
std::set<std::uint32_t> brute(const std::vector<GridLight>& lights, const Vec3& p) {
    std::set<std::uint32_t> out;
    for (const GridLight& l : lights) {
        if (l.type == GridLightType::Directional) continue;
        const float r = l.type == GridLightType::Area ? l.range + l.extent : l.range;
        if (length(p - l.position) < r) out.insert(std::uint32_t(l.id));
    }
    return out;
}

// Checks one point against the reference and returns how many lights reach it.
std::size_t check_point(const LightGrid& g, const std::vector<GridLight>& lights, const Vec3& p) {
    std::vector<GridCandidate> cand;
    g.candidates(p, cand);
    std::set<std::uint32_t> all, listed;
    double sum = 0.0;
    for (const GridCandidate& c : cand) {
        const std::uint32_t id = g.lights()[c.light].id;
        CHECK(all.insert(id).second);  // no light twice: it lives at one level only
        if (c.listed) listed.insert(id);
        CHECK(c.pdf > 0.0f);
        sum += double(c.pdf);
    }
    const std::set<std::uint32_t> want = brute(lights, p);
    for (const std::uint32_t id : want) {
        CHECK(all.count(id) == 1);
        if (g.stats().dropped == 0) CHECK(listed.count(id) == 1);  // nothing full: the short list itself is enough
    }
    if (!cand.empty()) CHECK(sum == doctest::Approx(1.0).epsilon(1e-4));
    std::vector<std::uint32_t> short_;
    g.lookup(p, short_);
    CHECK(short_.size() == listed.size() + g.params().directionalCount);
    return want.size();
}

template <class T>
bool same_bytes(std::span<const T> a, std::span<const T> b) {
    return a.size() == b.size() && (a.empty() || std::memcmp(a.data(), b.data(), a.size_bytes()) == 0);
}

}  // namespace

TEST_CASE("light grid: every light that reaches a point is found, on random scenes") {
    for (const std::uint32_t seed : {1u, 2u, 3u}) {
        const float half = seed == 1 ? 40.0f : (seed == 2 ? 300.0f : 8.0f);
        const std::vector<GridLight> lights = random_lights(seed, seed == 3 ? 400 : 150, half);
        LightGrid g;
        build(g, lights);
        CHECK(g.stats().lights == lights.size());
        CHECK(g.stats().directional == 2);
        CHECK(g.stats().global > 0);
        CHECK(g.stats().refused == 0);
        Lcg r{seed + 100};
        std::size_t reached = 0;
        for (int i = 0; i < 300; ++i)
            reached += check_point(g, lights, {r.in(-half, half), r.in(-half, half), r.in(-half, half)});
        // At the very edge of each light's reach, in the six directions.
        for (const GridLight& l : lights) {
            if (l.type == GridLightType::Directional) continue;
            const float edge = (l.type == GridLightType::Area ? l.range + l.extent : l.range) * 0.9999f;
            for (int axis = 0; axis < 3; ++axis)
                for (const float side : {-1.0f, 1.0f}) {
                    Vec3 p = l.position;
                    p[axis] += side * edge;
                    reached += check_point(g, lights, p);
                }
        }
        CHECK(reached > 100);  // the scenes are not empty of overlaps
        // The directional lights lead every list and are never picked.
        std::vector<std::uint32_t> list;
        g.lookup({0, 0, 0}, list);
        REQUIRE(list.size() >= 2);
        CHECK(g.lights()[list[0]].id == 1);
        CHECK(g.lights()[list[1]].id == 2);
    }
}

TEST_CASE("light grid: the random choice has the probability it says") {
    const std::vector<GridLight> lights = random_lights(7, 250, 20.0f);
    LightGrid g;
    build(g, lights);
    Lcg r{9};
    std::vector<GridCandidate> cand;
    for (int i = 0; i < 20; ++i) {
        const Vec3 p{r.in(-20, 20), r.in(-20, 20), r.in(-20, 20)};
        g.candidates(p, cand);
        std::vector<double> pdf(g.lights().size(), 0.0), hits(g.lights().size(), 0.0);
        for (const GridCandidate& c : cand) pdf[c.light] = double(c.pdf);
        constexpr int kSamples = 40000;
        for (int s = 0; s < kSamples; ++s) {
            const GridPick pick = g.pick(p, (float(s) + 0.5f) / float(kSamples));
            if (cand.empty()) {
                CHECK(pick.light < 0);
                break;
            }
            REQUIRE(pick.light >= 0);
            CHECK(pick.pdf == doctest::Approx(pdf[std::size_t(pick.light)]).epsilon(1e-3));
            hits[std::size_t(pick.light)] += 1.0 / kSamples;
        }
        for (std::size_t n = 0; n < pdf.size(); ++n) CHECK(std::fabs(hits[n] - pdf[n]) < 2e-4);
    }
}

TEST_CASE("light grid: no lights") {
    LightGrid g;
    CHECK(build(g, {}));
    CHECK(g.stats().lights == 0);
    CHECK(g.stats().cells == 0);
    std::vector<std::uint32_t> list{5};
    g.lookup({1, 2, 3}, list);
    CHECK(list.empty());
    CHECK(g.pick({1, 2, 3}, 0.5f).light == -1);
    CHECK(g.pick({1, 2, 3}, 0.5f).pdf == 0.0f);
    std::vector<GridCandidate> cand;
    g.candidates({1, 2, 3}, cand);
    CHECK(cand.empty());
    CHECK_FALSE(build(g, {}));  // the same input: nothing to do
    const float nan = std::numeric_limits<float>::quiet_NaN();
    CHECK(g.pick({nan, 0, 0}, 0.5f).light == -1);
}

TEST_CASE("light grid: a thousand lights in one cell") {
    std::vector<GridLight> lights;
    for (int i = 0; i < 1000; ++i)  // the later the id, the stronger
        lights.push_back(point_light(std::uint64_t(i), {0.5f, 0.5f, 0.5f}, 0.4f, 1.0f + float(i) * 0.01f));
    LightGrid g;
    build(g, lights);
    const Vec3 p{0.5f, 0.55f, 0.5f};
    std::vector<std::uint32_t> list;
    g.lookup(p, list);
    REQUIRE(list.size() == kLightGridListCapacity);
    for (std::size_t i = 0; i < list.size(); ++i) CHECK(g.lights()[list[i]].id == 999 - i);  // the strongest, in order
    std::vector<GridCandidate> cand;
    g.candidates(p, cand);
    CHECK(cand.size() == 1000);
    double sum = 0.0;
    for (const GridCandidate& c : cand) {
        CHECK(c.pdf > 0.0f);  // the dropped ones can still be chosen
        sum += double(c.pdf);
    }
    CHECK(sum == doctest::Approx(1.0).epsilon(1e-4));
    CHECK(g.stats().dropped >= 1000 - kLightGridListCapacity);
    CHECK(g.stats().dropped % (1000 - kLightGridListCapacity) == 0);  // in every cell the sphere touches
    CHECK(check_point(g, lights, p) == 1000);

    // Equal contributions: the lowest ids stay.
    for (GridLight& l : lights) l.color = {1, 1, 1};
    std::reverse(lights.begin(), lights.end());
    build(g, lights);
    g.lookup(p, list);
    REQUIRE(list.size() == kLightGridListCapacity);
    for (std::size_t i = 0; i < list.size(); ++i) CHECK(g.lights()[list[i]].id == i);
}

TEST_CASE("light grid: a light bigger than the grid reaches every point") {
    std::vector<GridLight> lights = {point_light(1, {0, 0, 0}, 1.0e6f), point_light(2, {100, 0, 0}, 2.0f)};
    LightGrid g;
    build(g, lights);
    CHECK(g.stats().global == 1);
    for (const Vec3& p : {Vec3{0, 0, 0}, Vec3{500000, 0, 0}, Vec3{-3000, 9000, 7}, Vec3{100, 1, 0}})
        CHECK(check_point(g, lights, p) >= 1);
    // Far outside its reach it is still listed (the whole world is one list for it); the small one is not.
    std::vector<std::uint32_t> list;
    g.lookup({5.0e6f, 0, 0}, list);
    REQUIRE(list.size() == 1);
    CHECK(g.lights()[list[0]].id == 1);
}

TEST_CASE("light grid: a move of the floating origin changes nothing") {
    Lcg r{21};
    const auto grain = [](float v) { return std::round(v * 64.0f) / 64.0f; };  // subtraction of the offsets stays exact
    std::vector<GridLight> lights = random_lights(21, 200, 60.0f);
    for (GridLight& l : lights) l.position = {grain(l.position.x), grain(l.position.y), grain(l.position.z)};
    std::vector<Vec3> points;
    for (int i = 0; i < 200; ++i)
        points.push_back({grain(r.in(-60, 60)), grain(r.in(-60, 60)), grain(r.in(-60, 60))});
    const DVec3 start{1024.0 * 3, 0, -1024.0};
    LightGrid before;
    build(before, lights, start);
    for (const Vec3& offset : {Vec3{1024, 0, 0}, Vec3{-7168, 2048, 1024}, Vec3{16384, -16384, 512}}) {
        std::vector<GridLight> moved = lights;
        for (GridLight& l : moved)
            if (l.type != GridLightType::Directional) l.position = l.position - offset;
        LightGrid after;
        build(after, moved, DVec3{start.x + offset.x, start.y + offset.y, start.z + offset.z});
        CHECK(after.stats().cells == before.stats().cells);
        std::vector<GridCandidate> a, b;
        for (const Vec3& p : points) {
            check_point(after, moved, p - offset);
            before.candidates(p, a);
            after.candidates(p - offset, b);
            REQUIRE(a.size() == b.size());
            for (std::size_t i = 0; i < a.size(); ++i) {
                CHECK(before.lights()[a[i].light].id == after.lights()[b[i].light].id);
                CHECK(a[i].listed == b[i].listed);
                CHECK(a[i].pdf == doctest::Approx(b[i].pdf).epsilon(0.02));
            }
        }
    }
    // A shift that leaves everything far from the origin (not what a rebase does): still every light that reaches a point.
    std::vector<GridLight> far = lights;
    const Vec3 away{-262144, 131072, 0};
    for (GridLight& l : far)
        if (l.type != GridLightType::Directional) l.position = l.position - away;
    LightGrid g;
    build(g, far, DVec3{away.x, away.y, away.z});
    for (const Vec3& p : points) check_point(g, far, p - away);
}

TEST_CASE("light grid: values that are not numbers and empty ranges are refused") {
    const float nan = std::numeric_limits<float>::quiet_NaN(), inf = std::numeric_limits<float>::infinity();
    std::vector<GridLight> lights = {point_light(1, {nan, 0, 0}, 1), point_light(2, {0, 0, 0}, 0),
                                     point_light(3, {0, 0, 0}, -1),  point_light(4, {0, 0, 0}, nan),
                                     point_light(5, {0, 0, 0}, inf), point_light(6, {0, inf, 0}, 1),
                                     point_light(7, {0, 0, 0}, 1, nan), point_light(8, {2.0e7f, 0, 0}, 1),
                                     point_light(9, {0, 0, 0}, 1)};
    lights.push_back(point_light(10, {0, 0, 0}, 1, 0.0f));  // black: left out, nothing wrong with it
    LightGrid g;
    build(g, lights);
    CHECK(g.stats().refused == 8);
    CHECK(g.stats().lights == 1);
    std::vector<std::uint32_t> list;
    g.lookup({0, 0, 0}, list);
    REQUIRE(list.size() == 1);
    CHECK(g.lights()[list[0]].id == 9);
}

TEST_CASE("light grid: the order of the input does not matter and only a change rebuilds") {
    std::vector<GridLight> lights = random_lights(5, 120, 30.0f);
    LightGrid a, b;
    CHECK(build(a, lights));
    std::reverse(lights.begin(), lights.end());
    CHECK(build(b, lights));
    CHECK(same_bytes(a.lights(), b.lights()));
    CHECK(same_bytes(a.table(), b.table()));
    CHECK(same_bytes(a.entries(), b.entries()));
    CHECK_FALSE(build(b, lights));
    CHECK_FALSE(build(b, lights, {}, {100, 0, 0}));  // below the caps the camera decides nothing
    lights[4].position.x += 0.5f;
    CHECK(build(b, lights));
    CHECK(build(b, lights, DVec3{1024, 0, 0}));
}

TEST_CASE("light grid: the triangles that stand for an emissive mesh") {
    // A flat 20 x 20 quad patch: 800 triangles of 0.125 each, 100 in all.
    std::vector<float> pos;
    std::vector<std::uint32_t> idx;
    for (int y = 0; y <= 20; ++y)
        for (int x = 0; x <= 20; ++x) pos.insert(pos.end(), {float(x) * 0.5f, float(y) * 0.5f, 0.0f, 99.0f});
    for (std::uint32_t y = 0; y < 20; ++y)
        for (std::uint32_t x = 0; x < 20; ++x) {
            const std::uint32_t a = y * 21 + x;
            idx.insert(idx.end(), {a, a + 1, a + 22, a, a + 22, a + 21});
        }
    idx.insert(idx.end(), {0, 0, 1, 0, 1, 100000});  // no area, and an index past the end
    const EmitterGeometry big = make_emitter_geometry(pos.data(), 4, pos.size() / 4, idx.data(), idx.size());
    REQUIRE(big.triangles.size() == kLightGridTrianglesPerEmitter);
    double area = 0.0;
    for (const GridTriangle& t : big.triangles) area += 0.5 * double(length(cross(t.b - t.a, t.c - t.a))) * t.factor;
    CHECK(area == doctest::Approx(100.0).epsilon(1e-5));
    const EmitterGeometry small = make_emitter_geometry(pos.data(), 4, pos.size() / 4, idx.data(), 6);
    REQUIRE(small.triangles.size() == 2);
    CHECK(small.triangles[0].factor == 1.0f);

    LightGrid g;
    g.begin();
    g.add_emitter(3, {2, 2, 2}, false, big.triangles);
    g.add_emitter(4, {0, 0, 0}, false, big.triangles);                                             // dark: left out
    g.add_emitter(5, {std::numeric_limits<float>::quiet_NaN(), 0, 0}, false, big.triangles);       // refused
    g.add_emitter(6, {1, 1, 1}, false, {});                                                        // nothing to see
    CHECK(g.build({}, {}));
    CHECK(g.stats().emitters == 1);
    CHECK(g.stats().lights == 1);
    CHECK(g.stats().refused == 1);
    const RtGridLight& l = g.lights()[0];
    CHECK(l.colorType[3] == float(std::uint32_t(GridLightType::Emitter)));
    CHECK(l.count == kLightGridTrianglesPerEmitter);
    REQUIRE(g.triangles().size() == l.count);
    CHECK(l.extent > 6.0f);  // about half the diagonal of the patch (the chosen triangles stop short of the corners)
    CHECK(l.extent < 10.0f);
    CHECK(l.posRange[3] == doctest::Approx(l.extent + emitter_reach(2.0f, 100.0f)).epsilon(1e-3));
    CHECK(l.power == doctest::Approx(2.0f * 100.0f / 3.14159265f).epsilon(1e-3));
    float cdf = 0.0f;
    for (std::uint32_t i = 0; i < l.count; ++i) {
        CHECK(g.triangles()[i].e1Cdf[3] > cdf);
        cdf = g.triangles()[i].e1Cdf[3];
    }
    CHECK(cdf == 1.0f);
    CHECK(g.pick({5, 5, 3}, 0.3f).light == 0);
    CHECK(g.pick({5, 5, 3}, 0.3f).pdf == 1.0f);
    CHECK(g.pick({500, 5, 3}, 0.3f).light == -1);
}

TEST_CASE("light grid: past the caps the lights nearest to the camera stay") {
    std::vector<GridLight> lights;
    for (std::uint32_t i = 0; i < kLightGridMaxLights + 100; ++i)
        lights.push_back(point_light(i, {float(i) * 3.0f, 0, 0}, 1.0f));
    for (std::uint32_t i = 0; i < kLightGridMaxDirectional + 3; ++i) {
        GridLight sun = point_light(100000 + i, {}, 0);
        sun.type = GridLightType::Directional;
        lights.push_back(sun);
    }
    LightGrid g;
    build(g, lights, {}, {0, 0, 0});
    CHECK(g.stats().overCap == 103);
    CHECK(g.stats().directional == kLightGridMaxDirectional);
    CHECK(g.stats().lights == kLightGridMaxLights + kLightGridMaxDirectional);
    CHECK(g.pick({0, 0.5f, 0}, 0.5f).light >= 0);
    CHECK(g.pick({float(kLightGridMaxLights + 50) * 3.0f, 0.5f, 0}, 0.5f).light == -1);
    // Seen from the other end, the other end stays.
    CHECK(build(g, lights, {}, {float(kLightGridMaxLights + 99) * 3.0f, 0, 0}));
    CHECK(g.pick({float(kLightGridMaxLights + 50) * 3.0f, 0.5f, 0}, 0.5f).light >= 0);
    CHECK(g.pick({0, 0.5f, 0}, 0.5f).light == -1);
}
