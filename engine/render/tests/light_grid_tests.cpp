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
#include <fstream>
#include <iterator>
#include <limits>
#include <memory>
#include <mutex>
#include <set>
#include <sstream>
#include <string>
#include <vector>

#include "fa/core/log.h"
#include "gpu/device.h"
#include "gpu/recording_device.h"
#include "gpu/sokol_device.h"
#include "light_grid.h"
#include "light_grid_scene.h"
#include "test_util.h"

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
        GridLight l = point_light(std::uint64_t(i) + 10, {r.in(-half, half), r.in(-half, half), r.in(-half, half)},
                                  size, r.in(0.1f, 20.0f));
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

// A scene's uploads on the recording device, one frame per call unless told to stay in the last one.
struct RecordingRig {
    std::unique_ptr<gpu::Device> owned;
    gpu::RecordingDevice* device = nullptr;
    std::uint64_t frame = 0;
    RecordingRig() {
        auto made = gpu::make_device(gpu::Backend::Recording);
        REQUIRE_MESSAGE(made.ok(), (made.ok() ? "" : made.error().message));
        owned = std::move(made.value());
        device = dynamic_cast<gpu::RecordingDevice*>(owned.get());
    }
    bool record(LightGridScene& scene, bool nextFrame = true) {
        if (nextFrame) ++frame;
        device->clear_commands();
        gpu::CommandList& cl = device->begin_commands("light grid test");
        const bool ok = scene.record(*device, cl, frame);
        device->submit(cl);
        device->commit();
        return ok;
    }
    // The commands of the last record() that name one of the grid's buffers.
    int grid_commands() const {
        int n = 0;
        for (const gpu::RecordedCommand& c : device->commands())
            n += c.text.find("light grid ") != std::string::npos ? 1 : 0;
        return n;
    }
};

// The warnings logged while alive.
struct Warnings {
    struct Lines {
        std::mutex mu;
        std::vector<std::string> lines;
    };
    std::shared_ptr<Lines> shared = std::make_shared<Lines>();
    int sink = add_log_sink([l = shared](const LogEntry& e) {
        if (e.level < LogLevel::Warn) return;
        std::lock_guard<std::mutex> lk(l->mu);
        l->lines.push_back(e.message);
    });
    Warnings() = default;
    ~Warnings() { remove_log_sink(sink); }
    Warnings(const Warnings&) = delete;
    Warnings& operator=(const Warnings&) = delete;
    int count(const std::string& needle) const {
        std::lock_guard<std::mutex> lk(shared->mu);
        int n = 0;
        for (const std::string& l : shared->lines) n += l.find(needle) != std::string::npos ? 1 : 0;
        return n;
    }
};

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

std::string read_repo_file(const std::string& relative) {
    std::ifstream in(std::string(FA_REPO_ROOT) + "/" + relative, std::ios::binary);
    return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
}

// The field names between `// BEGIN <name>` and `// END <name>` of a shader include, in order.
std::vector<std::string> shader_fields(const std::string& source, const std::string& name) {
    const std::size_t b = source.find("// BEGIN " + name + "\n");
    const std::size_t e = source.find("// END " + name + "\n");
    std::vector<std::string> out;
    if (b == std::string::npos || e == std::string::npos || e < b) return out;
    std::istringstream lines(source.substr(b, e - b));
    for (std::string line; std::getline(lines, line);) {
        const std::size_t semi = line.find(';');
        if (semi == std::string::npos || line.rfind("    ", 0) != 0) continue;
        out.push_back(line.substr(4, semi - 4));  // "type name"
    }
    return out;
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
    for (int i = 0; i < 200; ++i) points.push_back({grain(r.in(-60, 60)), grain(r.in(-60, 60)), grain(r.in(-60, 60))});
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
    std::vector<GridLight> lights = {
        point_light(1, {nan, 0, 0}, 1),    point_light(2, {0, 0, 0}, 0),      point_light(3, {0, 0, 0}, -1),
        point_light(4, {0, 0, 0}, nan),    point_light(5, {0, 0, 0}, inf),    point_light(6, {0, inf, 0}, 1),
        point_light(7, {0, 0, 0}, 1, nan), point_light(8, {2.0e7f, 0, 0}, 1), point_light(9, {0, 0, 0}, 1)};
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
    // A flat 40 x 40 quad patch: 3200 triangles of 0.03125 each, 100 in all, more than one emitter keeps.
    std::vector<float> pos;
    std::vector<std::uint32_t> idx;
    for (int y = 0; y <= 40; ++y)
        for (int x = 0; x <= 40; ++x) pos.insert(pos.end(), {float(x) * 0.25f, float(y) * 0.25f, 0.0f, 99.0f});
    for (std::uint32_t y = 0; y < 40; ++y)
        for (std::uint32_t x = 0; x < 40; ++x) {
            const std::uint32_t a = y * 41 + x;
            idx.insert(idx.end(), {a, a + 1, a + 42, a, a + 42, a + 41});
        }
    idx.insert(idx.end(), {0, 0, 1, 0, 1, 100000});  // no area, and an index past the end
    const EmitterGeometry big = make_emitter_geometry(pos.data(), 16, pos.size() / 4, idx.data(), idx.size());
    REQUIRE(big.triangles.size() == kLightGridTrianglesPerEmitter);
    double area = 0.0;
    for (const GridTriangle& t : big.triangles) area += 0.5 * double(length(cross(t.b - t.a, t.c - t.a))) * t.factor;
    CHECK(area == doctest::Approx(100.0).epsilon(1e-5));
    const EmitterGeometry small = make_emitter_geometry(pos.data(), 16, pos.size() / 4, idx.data(), 6);
    REQUIRE(small.triangles.size() == 2);
    CHECK(small.triangles[0].factor == 1.0f);
    CHECK(small.whole);
    CHECK_FALSE(big.whole);  // the path tracer does not sample an emitter it cannot reach every point of

    LightGrid g;
    g.begin();
    g.add_emitter(3, {2, 2, 2}, false, big.triangles);
    g.add_emitter(4, {0, 0, 0}, false, big.triangles);                                        // dark: left out
    g.add_emitter(5, {std::numeric_limits<float>::quiet_NaN(), 0, 0}, false, big.triangles);  // refused
    g.add_emitter(6, {1, 1, 1}, false, {});                                                   // nothing to see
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

TEST_CASE("light grid: a small light far from the origin takes few cells") {
    for (const float at : {9.0e6f, -3.0e6f, 1.0e5f}) {
        CAPTURE(at);
        const std::vector<GridLight> lights = {point_light(1, {at, at, at}, 0.05f)};
        LightGrid g;
        build(g, lights);
        CHECK(g.stats().cells >= 1);
        CHECK(g.stats().cells <= 27);
        std::vector<std::uint32_t> list;
        g.lookup(lights[0].position, list);
        CHECK(list.size() == 1);
    }
}

TEST_CASE("light grid: over a cap, a camera step that keeps the same lights builds and uploads nothing") {
    std::vector<GridLight> lights;
    for (std::uint32_t i = 0; i < kLightGridMaxLights + 100; ++i)
        lights.push_back(point_light(i, {float(i) * 3.0f, 0, 0}, 1.0f));

    RecordingRig rig;
    LightGridScene scene;
    const auto frame = [&](const Vec3& camera) {
        scene.grid.begin();
        for (const GridLight& l : lights) scene.grid.add(l);
        scene.update({}, camera);
        return rig.record(scene);
    };
    REQUIRE(frame({0, 0, 0}));
    CHECK(rig.grid_commands() > 0);
    REQUIRE(frame({0.5f, 0.25f, 0}));
    CHECK(rig.grid_commands() == 0);
    CHECK(scene.grid.stats().overCap == 100);
    REQUIRE(frame({float(kLightGridMaxLights + 99) * 3.0f, 0, 0}));  // the other end: another set
    CHECK(rig.grid_commands() > 0);
}

TEST_CASE("light grid: the constants are those of the last complete upload, and a lost buffer is warned once") {
    Warnings warnings;
    RecordingRig rig;
    LightGridScene scene;
    const auto fill = [&scene](std::uint32_t count) {
        scene.grid.begin();
        for (std::uint32_t i = 0; i < count; ++i) scene.grid.add(point_light(i, {float(i) * 3.0f, 0, 0}, 1.0f));
        scene.update({}, {});
    };
    fill(3);
    CHECK(scene.params().lightCount == 0);  // built, not uploaded yet
    REQUIRE(rig.record(scene));
    CHECK(scene.params().lightCount == 3);

    // Built again in the same frame: the buffers still hold the first grid.
    fill(5);
    CHECK_FALSE(rig.record(scene, false));
    CHECK(scene.grid.params().lightCount == 5);
    CHECK(scene.params().lightCount == 3);
    REQUIRE(rig.record(scene));
    CHECK(scene.params().lightCount == 5);

    // A buffer that cannot be made (a bigger one is needed): no grid at all, not the old constants over new buffers.
    fill(2000);
    rig.device->fail_next_make_buffer("light grid cells", 2);
    for (int i = 0; i < 2; ++i) {
        CHECK_FALSE(rig.record(scene));
        CHECK(scene.params().lightCount == 0);
        CHECK(scene.params().levelMask == 0);
        CHECK(scene.params().directionalCount == 0);
    }
    CHECK(warnings.count("Light grid: a GPU buffer could not be made") == 1);
    REQUIRE(rig.record(scene));
    CHECK(scene.params().lightCount == 2000);
}

TEST_CASE("light grid: the table from the lights of one build to those of the next") {
    constexpr std::uint32_t kSun = std::uint32_t(GridLightType::Directional),
                            kPoint = std::uint32_t(GridLightType::Point), kSpot = std::uint32_t(GridLightType::Spot),
                            kGlow = std::uint32_t(GridLightType::Emitter);
    std::vector<std::int32_t> out{7, 7, 7, 7};
    const auto remap = [&out](const std::vector<GridLightKey>& a, const std::vector<GridLightKey>& b) {
        light_grid_remap(a, b, out);
        return out;
    };
    using Table = std::vector<std::int32_t>;
    const std::vector<GridLightKey> old{{9, kSun},    {3, kPoint}, {5, kPoint}, {7, kPoint}, {10, kPoint},
                                        {12, kPoint}, {12, kGlow}, {12, kGlow}, {20, kSpot}};
    CHECK(remap(old, old) == Table{0, 1, 2, 3, 4, 5, 6, 7, 8});
    CHECK(remap(old, {}) == Table(old.size(), -1));
    CHECK(remap({}, old).empty());
    // Five with lower ids gone at once: every later one is found, however far it moved.
    std::vector<GridLightKey> many, rest;
    for (std::uint64_t i = 0; i < 40; ++i) many.push_back({i, kPoint});
    rest.assign(many.begin() + 5, many.end());
    Table t = remap(many, rest);
    for (std::size_t i = 0; i < many.size(); ++i) CHECK(t[i] == (i < 5 ? -1 : std::int32_t(i) - 5));
    t = remap(rest, many);
    for (std::size_t i = 0; i < rest.size(); ++i) CHECK(t[i] == std::int32_t(i) + 5);
    // A new sun, the Light of entity 12 off and one of its glows gone, entity 5 destroyed and its index used again (another
    // generation), one more spot first.
    const std::uint64_t again = (std::uint64_t(1) << 32) | 5;
    const std::vector<GridLightKey> now{{2, kSun},    {9, kSun},   {1, kSpot},  {3, kPoint},    {7, kPoint},
                                        {10, kPoint}, {12, kGlow}, {20, kSpot}, {again, kPoint}};
    CHECK(remap(old, now) == Table{1, 3, -1, 4, 5, -1, 6, -1, 7});
    // A sun and a local light of one id are two lights.
    CHECK(remap({{4, kSun}, {4, kPoint}}, {{4, kPoint}}) == Table{-1, 0});
    // The keys of a grid follow its order, whatever the order of the input.
    LightGrid g;
    REQUIRE(build(g, {point_light(8, {1, 0, 0}, 2.0f), point_light(2, {2, 0, 0}, 2.0f)}));
    REQUIRE(g.light_keys().size() == 2);
    CHECK(g.light_keys()[0] == GridLightKey{2, kPoint});
    CHECK(g.light_keys()[1] == GridLightKey{8, kPoint});
}

TEST_CASE("light grid: the serial of the lights the buffers hold") {
    RecordingRig rig;
    LightGridScene scene;
    const auto fill = [&scene](std::uint32_t first, std::uint32_t count, float y = 0.0f) {
        scene.grid.begin();
        for (std::uint32_t i = first; i < first + count; ++i)
            scene.grid.add(point_light(i, {float(i) * 3.0f, y, 0}, 1.0f));
        scene.update({}, {});
    };
    fill(0, 8);
    REQUIRE(rig.record(scene));
    const std::uint64_t first = scene.serial();
    CHECK(scene.remap_count() == 0);
    // Moved: the same lights in the same places of the list.
    fill(0, 8, 1.0f);
    REQUIRE(rig.record(scene));
    CHECK(scene.serial() == first);
    // Five gone: one step, and a table of the eight there were, past the lists.
    fill(5, 3);
    REQUIRE(rig.record(scene));
    CHECK(scene.serial() == first + 1);
    CHECK(scene.remap_count() == 8);
    CHECK(scene.remap_offset() == scene.grid.entries().size());
    // Built again in the same frame: the upload waits, and until it is made the buffers and their number are the old ones.
    fill(0, 8);
    CHECK_FALSE(rig.record(scene, false));
    CHECK(scene.serial() == first + 1);
    CHECK(scene.remap_count() == 8);
    REQUIRE(rig.record(scene));
    CHECK(scene.serial() == first + 2);
    CHECK(scene.remap_count() == 3);
    // A failed upload and a release leave nothing that was made before matching, not even through the table.
    fill(0, 2000);
    rig.device->fail_next_make_buffer("light grid cells", 1);
    CHECK_FALSE(rig.record(scene));
    REQUIRE(rig.record(scene));
    CHECK(scene.serial() > first + 3);
    const std::uint64_t before = scene.serial();
    scene.release();
    fill(0, 8);
    REQUIRE(rig.record(scene));
    CHECK(scene.serial() > before + 1);
}

TEST_CASE("light grid: a frame whose input did not change fills nothing, and the caps are applied before the work") {
    float positions[9] = {0, 0, 0, 1, 0, 0, 0, 1, 0};
    const std::uint32_t indices[3] = {0, 1, 2};
    const EmitterGeometry one = make_emitter_geometry(positions, 3 * sizeof(float), 3, indices, 3);
    const EmitterGeometry other = make_emitter_geometry(positions, 3 * sizeof(float), 3, indices, 3);
    CHECK(one.serial != other.serial);

    LightGridScene scene;
    Vec3 lamp{0, 1, 0};
    const EmitterGeometry* geometry = &one;
    float x = 2.0f;
    bool reversed = false;
    const auto frame = [&](const Vec3& camera) {
        scene.input.lights.clear();
        scene.input.glows.clear();
        scene.input.lights.push_back(point_light(1, lamp, 4.0f));
        for (std::uint64_t i = 0; i < 3; ++i) {
            const std::uint64_t k = reversed ? 2 - i : i;  // the order of the draw lists follows the camera
            GridGlow g;
            g.entity = 10 + k;
            g.radiance = {1, 1, 1};
            g.geometry = geometry;
            g.model.m[12] = x * float(k);
            g.distance = length(Vec3{g.model.m[12], 0, 0} - camera);
            scene.input.glows.push_back(g);
        }
        scene.submit({}, camera);
    };
    frame({0, 0, 0});
    CHECK(scene.fills() == 1);
    CHECK(scene.grid.stats().emitters == 3);
    reversed = true;
    frame({100, 0, 0});
    CHECK(scene.fills() == 1);
    lamp.x = 1;
    frame({100, 0, 0});
    CHECK(scene.fills() == 2);
    x = 3.0f;  // the glows moved
    frame({100, 0, 0});
    CHECK(scene.fills() == 3);
    geometry = &other;  // a mesh was made again
    frame({100, 0, 0});
    CHECK(scene.fills() == 4);
    scene.release();
    CHECK(scene.input.lights.capacity() == 0);  // given back, not only emptied
    CHECK(scene.input.glows.capacity() == 0);
    frame({100, 0, 0});
    CHECK(scene.fills() == 5);

    // More parts than the grid takes: the farthest are left out, by parts and then by triangles.
    const auto many = [&](std::uint32_t count, const EmitterGeometry& of) {
        scene.input.lights.clear();
        scene.input.glows.clear();
        for (std::uint32_t i = 0; i < count; ++i) {
            GridGlow g;
            g.entity = i;
            g.radiance = {1, 1, 1};
            g.geometry = &of;
            g.model.m[12] = float(i) * 3.0f;
            g.distance = float(count - i);  // the last ones are the nearest
            scene.input.glows.push_back(g);
        }
        scene.submit({}, {});
    };
    many(kLightGridMaxEmitters + 76, one);
    CHECK(scene.left_out() == 76);
    CHECK(scene.input.glows.size() == kLightGridMaxEmitters);
    CHECK(scene.input.glows.front().entity == 76);
    CHECK(scene.grid.stats().emitters == kLightGridMaxEmitters);
    CHECK(scene.grid.stats().overCap == 0);
    EmitterGeometry full = one;
    full.triangles.resize(kLightGridTrianglesPerEmitter, full.triangles[0]);
    many(300, full);
    const std::uint32_t fit = kLightGridMaxTriangles / kLightGridTrianglesPerEmitter;
    CHECK(scene.left_out() == 300 - fit);
    CHECK(scene.grid.stats().emitters == fit);
    CHECK(scene.grid.triangles().size() == kLightGridMaxTriangles);
}

TEST_CASE("light grid: glows of one entity and place, told apart by their triangles, may come in any order") {
    // The pieces of a voxel volume, the translucent ones sorted by their distance from the camera.
    float positions[9] = {0, 0, 0, 1, 0, 0, 0, 1, 0};
    const std::uint32_t indices[3] = {0, 1, 2};
    const EmitterGeometry one = make_emitter_geometry(positions, 3 * sizeof(float), 3, indices, 3);
    positions[0] = -1.0f;
    const EmitterGeometry other = make_emitter_geometry(positions, 3 * sizeof(float), 3, indices, 3);
    RecordingRig rig;
    LightGridScene scene;
    const auto frame = [&](const EmitterGeometry& first, const EmitterGeometry& second) {
        scene.input.glows.clear();
        for (const EmitterGeometry* geometry : {&first, &second}) {
            GridGlow g;
            g.entity = 7;
            g.radiance = {1, 1, 1};
            g.geometry = geometry;
            scene.input.glows.push_back(g);
        }
        scene.submit({}, {});
        CHECK(rig.record(scene));
    };
    frame(one, other);
    CHECK(rig.grid_commands() > 0);
    frame(other, one);
    CHECK(scene.fills() == 1);
    CHECK(rig.grid_commands() == 0);
    scene.release();
}

TEST_CASE("light grid: the structs of the HLSL and the MSL are the ones the C++ writes") {
    const std::string hlsl = read_repo_file("engine/render/shaders/rt/rt_light_grid.hlsli");
    const std::string msl = read_repo_file("engine/render/shaders/rt/rt_light_grid.msli");
    REQUIRE_FALSE(hlsl.empty());
    REQUIRE_FALSE(msl.empty());
    using Fields = std::vector<std::string>;
    const std::pair<const char*, Fields> structs[] = {
        {"RtGridLight",
         {"float4 posRange", "float4 colorType", "float4 dirCos", "float4 axisU", "float4 axisV", "float cosInner",
          "float extent", "float shape", "float power", "uint id", "uint flags", "uint first", "uint count"}},
        {"RtGridTriangle", {"float4 v0Area", "float4 e1Cdf", "float4 e2"}},
        {"RtGridCell",
         {"int x", "int y", "int z", "uint level", "uint first", "uint count", "uint total", "float weight"}},
        {"RtGridEntry", {"uint light", "float cdf"}},
        {"RtGridParams",
         {"float4 anchor", "uint levelMask", "uint tableMask", "uint maxProbe", "uint directionalCount",
          "uint globalFirst", "uint globalCount", "uint globalTotal", "float globalWeight", "uint lightCount",
          "uint triangleCount", "uint globalEmitters", "uint pad1"}}};
    for (const auto& [name, fields] : structs) {
        CAPTURE(name);
        CHECK(shader_fields(hlsl, name) == fields);
        CHECK(shader_fields(msl, name) == fields);
    }
}

TEST_CASE("light grid: the Metal lookup and pick answer what the C++ ones do, from the uploaded buffers") {
    auto& g = fa::test::gfx();
    if (!g.ok) {
        MESSAGE("skipped: no GPU here (" << g.error << ")");
        return;
    }
    if (gpu::built_sokol_backend() != gpu::Backend::Metal) {
        MESSAGE("skipped: this build's sokol backend is not Metal (the HLSL twin is compared by reading it)");
        return;
    }
    auto made = gpu::make_device(gpu::built_sokol_backend());
    REQUIRE_MESSAGE(made, (made ? "" : made.error().message));
    gpu::Device& dev = *made.value();

    // Lights of all sizes, a cell past its list, the suns, and an origin that is not zero.
    std::vector<GridLight> lights = random_lights(11, 700, 40.0f);
    Lcg r{77};
    for (std::uint64_t i = 0; i < 80; ++i)
        lights.push_back(point_light(5000 + i, {r.in(3, 4), r.in(3, 4), r.in(3, 4)}, 1.0f, r.in(0.1f, 30.0f)));
    LightGridScene scene;
    scene.grid.begin();
    for (const GridLight& l : lights) scene.grid.add(l);
    scene.update({5000.0, -3000.0, 123.0}, {0, 0, 0});
    REQUIRE(scene.grid.stats().dropped > 0);

    // The same lamps with bright emitters among them (ids past the lamps', so that a lamp has the same index in both): what
    // is uploaded. A pick among lamps alone must answer what the pick of the grid without emitters does.
    LightGridScene mixed;
    mixed.grid.begin();
    for (const GridLight& l : lights) mixed.grid.add(l);
    for (std::uint64_t i = 0; i < 8; ++i) {
        const float at = i % 2 ? 3.0f : -12.0f + float(i);
        const GridTriangle t{{at, at, at}, {at + 2.0f, at, at}, {at, at + 2.0f, at}, 1.0f};
        REQUIRE(mixed.grid.add_emitter(9000 + i, {500, 500, 500}, true, {&t, 1}) >= 0);
    }
    mixed.update({5000.0, -3000.0, 123.0}, {0, 0, 0});

    constexpr std::uint32_t kPoints = 4096;
    std::vector<float> points(kPoints * 4);
    for (std::uint32_t i = 0; i < kPoints; ++i) {
        const float half = i % 2 ? 45.0f : 1.0f;
        const float shift = i % 2 ? 0.0f : 3.5f;
        for (int k = 0; k < 3; ++k) points[i * 4 + std::size_t(k)] = shift + r.in(-half, half);
        points[i * 4 + 3] = r.next();
    }
    points[0] = std::numeric_limits<float>::quiet_NaN();
    points[4] = 1.0e9f;

    const std::string source = "#include <metal_stdlib>\nusing namespace metal;\n" +
                               read_repo_file("engine/render/shaders/rt/rt_light_grid.msli") + R"(
kernel void grid_test(constant RtGridParams& params [[buffer(0)]], device const RtGridCell* table [[buffer(8)]],
                      device const RtGridEntry* entries [[buffer(9)]], device const float4* points [[buffer(10)]],
                      device uint4* answers [[buffer(11)]], uint i [[thread_position_in_grid]]) {
    const float3 p = points[i].xyz;
    const RtGridPick picked = rt_light_grid_pick(params, table, entries, p, points[i].w);
    RtGridFound found[RT_LIGHT_GRID_FOUND];
    const uint n = rt_light_grid_cells(params, table, p, found);
    uint listed = 0, sum = 0;
    for (uint c = 0; c < n; ++c)
        for (uint k = 0; k < found[c].count; ++k) sum += (entries[found[c].first + k].light + 1) * ++listed;
    // The probability asked for the light picked is the pick's own (a bit of `listed` says when it is not).
    if (picked.light >= 0 && !(abs(rt_light_grid_pdf(entries, found, n, uint(picked.light)) - picked.pdf) <= 1.0e-3f * picked.pdf))
        listed |= 0x80000000u;
    answers[2 * i] = uint4(as_type<uint>(picked.light), as_type<uint>(picked.pdf), listed, sum);
    const RtGridPick lamp = rt_light_grid_pick_found(entries, found, n, points[i].w, true);
    answers[2 * i + 1] = uint4(as_type<uint>(lamp.light), as_type<uint>(lamp.pdf), 0, 0);
}
)";
    gpu::ShaderDesc sd;
    sd.computeFunc.source = source.c_str();
    sd.computeFunc.entry = "grid_test";
    sd.mtlThreadsPerThreadgroup[0] = 64;
    sd.mtlThreadsPerThreadgroup[1] = 1;
    sd.mtlThreadsPerThreadgroup[2] = 1;
    sd.uniformBlocks[0].stage = gpu::ShaderStage::Compute;
    sd.uniformBlocks[0].size = sizeof(RtGridParams);
    sd.uniformBlocks[0].binding.mslIndex = 0;
    for (std::uint8_t v = 0; v < 4; ++v) {
        sd.views[v].storageBuffer.stage = gpu::ShaderStage::Compute;
        sd.views[v].storageBuffer.readonly = v < 3;
        sd.views[v].storageBuffer.binding.mslIndex = std::uint8_t(v + 8);  // sokol: storage buffers are 8..23
    }
    sd.label = "grid test";
    gpu::PipelineDesc pd;
    pd.compute = true;
    pd.shader = dev.make_shader(sd);
    pd.label = "grid test";
    const gpu::Pipeline pipeline = dev.make_pipeline(pd);
    REQUIRE(dev.state(pd.shader) == gpu::ResourceState::Valid);
    REQUIRE(dev.state(pipeline) == gpu::ResourceState::Valid);

    gpu::BufferDesc bd;
    bd.size = points.size() * sizeof(float);
    bd.usage.storageBuffer = true;
    bd.data = gpu::Range{points.data(), bd.size};
    bd.label = "grid test points";
    const gpu::Buffer in = dev.make_buffer(bd);
    bd = {};
    bd.size = kPoints * 8 * sizeof(std::uint32_t);
    bd.usage.storageBuffer = true;
    bd.label = "grid test answers";
    const gpu::Buffer out = dev.make_buffer(bd);

    gpu::CommandList& cl = dev.begin_commands("light grid test");
    REQUIRE(mixed.record(dev, cl, 1));
    const gpu::Buffer buffers[4] = {mixed.cells_buffer(), mixed.entries_buffer(), in, out};
    gpu::Bindings bindings;
    for (int v = 0; v < 4; ++v) {
        gpu::ViewDesc vd;
        vd.storageBuffer.buffer = buffers[v];
        vd.label = "grid test view";
        bindings.views[v] = dev.make_view(vd);
    }
    cl.begin_compute_pass("light grid test");
    cl.set_pipeline(pipeline);
    cl.set_bindings(bindings);
    cl.set_uniforms(0, gpu::Range{&mixed.params(), sizeof(RtGridParams)});
    cl.dispatch(int(kPoints / 64), 1, 1);
    cl.end_pass();
    dev.submit(cl);
    dev.commit();

    std::vector<std::uint8_t> bytes;
    const Result<void> read = dev.read_buffer(out, 0, kPoints * 8 * sizeof(std::uint32_t), bytes);
    REQUIRE_MESSAGE(read.ok(), read.error().message);
    REQUIRE(bytes.size() == std::size_t(kPoints) * 32);
    int differ = 0, lit = 0, lampsDiffer = 0, lampsLit = 0;
    std::vector<std::uint32_t> list;
    for (std::uint32_t i = 0; i < kPoints; ++i) {
        std::uint32_t a[8];
        std::memcpy(a, bytes.data() + std::size_t(i) * 32, sizeof a);
        const Vec3 p{points[i * 4], points[i * 4 + 1], points[i * 4 + 2]};
        const GridPick want = mixed.grid.pick(p, points[i * 4 + 3]);
        mixed.grid.lookup(p, list);
        std::uint32_t listed = 0, sum = 0;
        for (std::size_t k = mixed.params().directionalCount; k < list.size(); ++k) sum += (list[k] + 1) * ++listed;
        float pdf = 0.0f;
        std::memcpy(&pdf, &a[1], sizeof pdf);
        lit += want.light >= 0 ? 1 : 0;
        const bool same = std::int32_t(a[0]) == want.light &&
                          std::fabs(pdf - want.pdf) <= 1.0e-5f * want.pdf + 1.0e-9f && a[2] == listed && a[3] == sum;
        differ += same ? 0 : 1;
        const GridPick lamp = scene.grid.pick(p, points[i * 4 + 3]);
        std::memcpy(&pdf, &a[5], sizeof pdf);
        lampsLit += lamp.light >= 0 ? 1 : 0;
        const bool alike = std::int32_t(a[4]) == lamp.light &&
                           (lamp.light < 0 || std::fabs(pdf - lamp.pdf) <= 1.0e-3f * lamp.pdf + 1.0e-9f);
        lampsDiffer += alike ? 0 : 1;
    }
    CHECK(lit > int(kPoints) / 2);
    CHECK(differ <= 2);  // a `u` within a rounding of the border between two lights may fall on either side
    CHECK(lampsLit > int(kPoints) / 2);
    CHECK(lampsDiffer <= 4);
    for (int v = 0; v < 4; ++v) dev.destroy_view(bindings.views[v]);
    dev.destroy_buffer(in);
    dev.destroy_buffer(out);
    dev.destroy_pipeline(pipeline);
    dev.destroy_shader(pd.shader);
    scene.release();
    mixed.release();
}
