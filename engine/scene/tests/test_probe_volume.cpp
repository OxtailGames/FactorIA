// M126.2: probe volumes, placement, the bake and the CPU reading (fa/scene/probe_volume.h).
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <limits>
#include <map>
#include <set>
#include <string>
#include <vector>

#include "fa/core/jobs.h"
#include "fa/scene/lightmap_bake.h"
#include "fa/scene/probe_volume.h"

using namespace fa;

namespace {

void add_quad(std::vector<Vec3>& out, Vec3 o, Vec3 eu, Vec3 ev) {
    out.push_back(o);
    out.push_back(o + eu);
    out.push_back(o + eu + ev);
    out.push_back(o);
    out.push_back(o + eu + ev);
    out.push_back(o + ev);
}

// The six faces of a box, as receivers of a placement.
void add_box_faces(std::vector<Vec3>& out, Vec3 lo, Vec3 hi) {
    const Vec3 d = hi - lo;
    add_quad(out, lo, {d.x, 0, 0}, {0, d.y, 0});
    add_quad(out, {lo.x, lo.y, hi.z}, {d.x, 0, 0}, {0, d.y, 0});
    add_quad(out, lo, {d.x, 0, 0}, {0, 0, d.z});
    add_quad(out, {lo.x, hi.y, lo.z}, {d.x, 0, 0}, {0, 0, d.z});
    add_quad(out, lo, {0, d.y, 0}, {0, 0, d.z});
    add_quad(out, {hi.x, lo.y, lo.z}, {0, d.y, 0}, {0, 0, d.z});
}

ProbeLayout placed(const ProbePlacement& in) {
    auto r = place_probe_bricks(in);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().message));
    return std::move(r.value());
}

std::string joined(const std::vector<std::string>& lines) {
    std::string out;
    for (const std::string& l : lines) out += l + "\n";
    return out;
}

// Every invariant of a layout: probes unique and shared, bricks in order, no overlap, neighbours at most one level apart.
void check_layout(const ProbeLayout& l) {
    REQUIRE(l.levels.size() == l.probes.size());
    std::set<ProbeCell> seen(l.probes.begin(), l.probes.end());
    CHECK(seen.size() == l.probes.size());
    for (std::size_t i = 1; i < l.probes.size(); ++i) REQUIRE(probe_cell_less(l.probes[i - 1], l.probes[i]));
    for (const ProbeBrick& b : l.bricks) {
        const std::int32_t step = 1 << b.level;
        for (int k = 0; k < kProbeBrickProbes; ++k) {
            const ProbeCell& c = l.probes[b.probes[std::size_t(k)]];
            REQUIRE(c[0] == b.at[0] + step * (k % 4));
            REQUIRE(c[1] == b.at[1] + step * ((k / 4) % 4));
            REQUIRE(c[2] == b.at[2] + step * (k / 16));
        }
    }
    for (const ProbeBrick& a : l.bricks) {
        const std::int32_t sa = kProbeBrickCells << a.level;
        for (const ProbeBrick& b : l.bricks) {
            if (&a == &b) continue;
            const std::int32_t sb = kProbeBrickCells << b.level;
            bool overlap = true, touch = true;
            for (int i = 0; i < 3; ++i) {
                overlap = overlap && a.at[std::size_t(i)] < b.at[std::size_t(i)] + sb &&
                          b.at[std::size_t(i)] < a.at[std::size_t(i)] + sa;
                touch = touch && a.at[std::size_t(i)] <= b.at[std::size_t(i)] + sb &&
                        b.at[std::size_t(i)] <= a.at[std::size_t(i)] + sa;
            }
            if (overlap) REQUIRE_FALSE(overlap);
            if (touch && std::abs(int(a.level) - int(b.level)) > 1) REQUIRE(std::abs(int(a.level) - int(b.level)) <= 1);
        }
    }
}

// `flip` reverses the winding, so the triangles face the other way.
BakeMesh mesh_of(const std::vector<Vec3>& corners, bool flip = false) {
    BakeMesh m;
    m.name = "m";
    m.positions = corners;
    for (std::size_t i = 0; i < corners.size(); ++i)
        m.indices.push_back(std::uint32_t(flip ? i - i % 3 + (i % 3 == 1 ? 2 : (i % 3 == 2 ? 1 : 0)) : i));
    m.atlas = -1;
    return m;
}

// A box for the baker: its triangles face out (a solid thing), or in with `room`.
BakeMesh box_mesh(Vec3 lo, Vec3 hi, bool room = false) {
    const Vec3 d = hi - lo;
    std::vector<Vec3> v;
    add_quad(v, lo, {0, d.y, 0}, {d.x, 0, 0});              // -Z
    add_quad(v, {lo.x, lo.y, hi.z}, {d.x, 0, 0}, {0, d.y, 0});  // +Z
    add_quad(v, lo, {d.x, 0, 0}, {0, 0, d.z});              // -Y
    add_quad(v, {lo.x, hi.y, lo.z}, {0, 0, d.z}, {d.x, 0, 0});  // +Y
    add_quad(v, lo, {0, 0, d.z}, {0, d.y, 0});              // -X
    add_quad(v, {hi.x, lo.y, lo.z}, {0, d.y, 0}, {0, 0, d.z});  // +X
    return mesh_of(v, room);
}

BakeSettings quick() {
    BakeSettings st;
    st.samples = 32;
    st.shadowSamples = 1;
    st.bounces = 1;
    return st;
}

ProbeVolumeData baked(const BakeScene& scene, const ProbeLayout& layout, const BakeSettings& st,
                      const ProbeVolumeBakeSettings& settings = {}, const std::vector<ProbeHourScene>& hours = {}) {
    ProbeVolumeData out;
    auto r = bake_probe_volume(scene, hours, layout, st, settings, {}, out);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().message));
    CHECK(out.consistent());
    return out;
}

// The layout of the receivers of a bake scene.
ProbeLayout layout_of(const BakeScene& scene, float minSpacing, float maxSpacing, float density = 1.0f) {
    ProbePlacement in;
    in.minSpacing = minSpacing;
    in.maxSpacing = maxSpacing;
    in.density = density;
    for (const BakeMesh& m : scene.meshes)
        for (std::uint32_t i : m.indices) in.triangles.push_back(m.positions[i]);
    return placed(in);
}

bool inside_box(Vec3 p, Vec3 lo, Vec3 hi) {
    return p.x > lo.x && p.x < hi.x && p.y > lo.y && p.y < hi.y && p.z > lo.z && p.z < hi.z;
}

}  // namespace

TEST_CASE("probe volume: spacings are a power of two apart and the error names both neighbours") {
    CHECK(probe_levels(1, 8).value() == 3);
    CHECK(probe_levels(0.5f, 0.5f).value() == 0);
    CHECK(probe_levels(1, 64).value() == 6);
    auto bad = probe_levels(1, 6);
    REQUIRE(!bad.ok());
    CHECK(bad.error().hint == "use 4 or 8");
    CHECK(!probe_levels(2, 1).ok());
    CHECK(!probe_levels(1, 128).ok());
    CHECK(!probe_levels(0, 8).ok());
    CHECK(!probe_levels(std::numeric_limits<float>::quiet_NaN(), 8).ok());
}

TEST_CASE("probe volume: one flat floor gets fine probes on it, coarse ones only above, and no probe on the floor") {
    ProbePlacement in;
    in.minSpacing = 0.5f;
    in.maxSpacing = 4;
    add_quad(in.triangles, {-12, 0, -12}, {24, 0, 0}, {0, 0, 24});
    const ProbeLayout l = placed(in);
    check_layout(l);
    REQUIRE(!l.probes.empty());
    CHECK(l.finestLevel == 0);
    int fine = 0;
    for (std::size_t i = 0; i < l.probes.size(); ++i) {
        const Vec3 p = l.position(l.probes[i]);
        CHECK(std::fabs(p.y) > 0.05f);  // the lattice is shifted off round numbers
        if (l.levels[i] == 0) {
            ++fine;
            CHECK(std::fabs(p.y) < 4.0f);  // the children of a split brick, two bricks of 1.5 m at most
        }
    }
    CHECK(fine > 0);
    // Where a point just over the floor is asked for, there is a brick of the finest level.
    ProbeVolumeData v;
    v.minSpacing = l.minSpacing;
    v.maxLevel = l.maxLevel;
    v.bricks = l.bricks;
    const std::int32_t at = v.brick_at({1.2f, 0.1f, -3.3f});
    REQUIRE(at >= 0);
    CHECK(int(v.bricks[std::size_t(at)].level) == 0);
    CHECK(v.brick_at({500, 0, 0}) == -1);
}

TEST_CASE("probe volume: refinement is balanced, and density widens what is fine") {
    ProbePlacement in;
    in.minSpacing = 1;
    in.maxSpacing = 8;
    add_quad(in.triangles, {-8, 0, -8}, {16, 0, 0}, {0, 0, 16});
    add_box_faces(in.triangles, {0, 8, 0}, {1, 9, 1});  // a small thing in the air above
    const ProbeLayout narrow = placed(in);
    check_layout(narrow);
    in.density = 4;
    const ProbeLayout wide = placed(in);
    check_layout(wide);
    CHECK(wide.finestLevel == 0);
    CHECK(wide.probes.size() >= narrow.probes.size());
    in.density = 0;
    CHECK(placed(in).probes.size() <= narrow.probes.size());
}

TEST_CASE("probe volume: a box larger than the geometry is cut to what the geometry reaches") {
    ProbePlacement in;
    in.minSpacing = 1;
    in.maxSpacing = 4;
    add_quad(in.triangles, {0, 0, 0}, {6, 0, 0}, {0, 0, 6});
    const std::size_t fit = placed(in).probes.size();
    in.fitReceivers = false;
    in.boxMin = {-1000, -1000, -1000};
    in.boxMax = {1000, 1000, 1000};
    CHECK(placed(in).probes.size() == fit);
    in.boxMin = {500, 500, 500};
    in.boxMax = {600, 600, 600};
    const ProbeLayout none = placed(in);
    CHECK(none.probes.empty());
    CHECK(!none.warnings.empty());
}

TEST_CASE("probe volume: empty, hostile and non-finite input is answered, never crashed on") {
    ProbePlacement in;
    const ProbeLayout empty = placed(in);
    CHECK(empty.probes.empty());
    CHECK(joined(empty.warnings).find("receiveGI") != std::string::npos);

    const float nan = std::numeric_limits<float>::quiet_NaN(), inf = std::numeric_limits<float>::infinity();
    in.triangles = {{nan, 0, 0}, {1, 0, 0}, {0, 0, 1}, {0, 0, 0}, {inf, 0, 0}, {0, 0, 1}};
    const ProbeLayout bad = placed(in);
    CHECK(bad.probes.empty());
    CHECK(!bad.warnings.empty());

    in.triangles = {{1e20f, 0, 0}, {1e20f, 1, 0}, {1e20f, 0, 1}};
    CHECK(!place_probe_bricks(in).ok());
    in.triangles.clear();
    add_quad(in.triangles, {-1e6f, 0, -1e6f}, {2e6f, 0, 0}, {0, 0, 2e6f});
    in.minSpacing = 0.25f;
    in.maxSpacing = 16;
    auto huge = place_probe_bricks(in);
    REQUIRE(!huge.ok());
    CHECK(huge.error().message.find("4096") != std::string::npos);
    in.density = nan;
    CHECK(!place_probe_bricks(in).ok());
}

TEST_CASE("probe volume: over the limits the coarse levels win and the result says which spacing fits") {
    ProbePlacement in;
    in.minSpacing = 0.25f;
    in.maxSpacing = 8;
    add_quad(in.triangles, {-40, 0, -40}, {80, 0, 0}, {0, 0, 80});
    const ProbeLayout l = placed(in);
    check_layout(l);
    CHECK(l.finestLevel > 0);
    CHECK(l.probes.size() <= std::size_t(kMaxVolumeProbes));
    CHECK(l.bricks.size() <= std::size_t(kMaxVolumeBricks));
    CHECK(joined(l.warnings).find("minSpacing") != std::string::npos);
    CHECK(joined(l.warnings).find("Set minSpacing to") != std::string::npos);
}

TEST_CASE("probe volume: the same layout with one and four threads, in any order of the triangles") {
    ProbePlacement in;
    in.minSpacing = 0.5f;
    in.maxSpacing = 4;
    add_quad(in.triangles, {-10, 0, -10}, {20, 0, 0}, {0, 0, 20});
    for (int i = 0; i < 6; ++i)
        add_box_faces(in.triangles, {float(i * 3 - 9), 0, float(i % 3) * 2}, {float(i * 3 - 8), 2, float(i % 3) * 2 + 1});
    jobs::stop();
    REQUIRE(jobs::start(jobs::Settings::threads(1)).ok());
    const ProbeLayout one = placed(in);
    jobs::stop();
    REQUIRE(jobs::start(jobs::Settings::threads(4)).ok());
    const ProbeLayout four = placed(in);
    std::vector<Vec3> backwards;
    for (std::size_t i = in.triangles.size(); i >= 3; i -= 3)
        backwards.insert(backwards.end(), in.triangles.begin() + std::ptrdiff_t(i - 3),
                         in.triangles.begin() + std::ptrdiff_t(i));
    in.triangles = std::move(backwards);
    const ProbeLayout reversed = placed(in);
    jobs::stop();
    for (const ProbeLayout* other : {&four, &reversed}) {
        CHECK(other->probes == one.probes);
        CHECK(other->levels == one.levels);
        REQUIRE(other->bricks.size() == one.bricks.size());
        for (std::size_t i = 0; i < one.bricks.size(); ++i) {
            CHECK(other->bricks[i].at == one.bricks[i].at);
            CHECK(other->bricks[i].level == one.bricks[i].level);
            CHECK(other->bricks[i].probes == one.bricks[i].probes);
        }
    }
}

TEST_CASE("probe volume: probes inside a closed box are moved out or flagged, never left inside") {
    BakeScene sc;
    sc.sky.zenith = sc.sky.horizon = sc.sky.ground = {1, 1, 1};
    const Vec3 lo{-3, 0, -3}, hi{3, 6, 3};
    sc.meshes.push_back(box_mesh(lo, hi));
    std::vector<Vec3> floor;
    add_quad(floor, {-6, 0, -6}, {0, 0, 12}, {12, 0, 0});
    sc.meshes.push_back(mesh_of(floor));
    const ProbeLayout layout = layout_of(sc, 0.5f, 2);
    const ProbeVolumeData v = baked(sc, layout, quick());
    CHECK(v.invalid_count() > 0);
    CHECK(v.moved_count() > 0);
    for (std::size_t i = 0; i < v.probe_count(); ++i)
        if (v.valid[i]) CHECK_FALSE(inside_box(v.position(i), lo, hi));
    CHECK(v.bricks.size() <= layout.bricks.size());
}

TEST_CASE("probe volume: a brick wholly inside closed geometry is dropped") {
    BakeScene sc;
    sc.sky.zenith = sc.sky.horizon = sc.sky.ground = {1, 1, 1};
    sc.meshes.push_back(box_mesh({-4, -4, -4}, {4, 4, 4}));
    const ProbeLayout layout = layout_of(sc, 0.5f, 0.5f);
    const ProbeVolumeData v = baked(sc, layout, quick());
    CHECK(v.bricks.size() < layout.bricks.size());
    CHECK(v.probe_count() < layout.probes.size());
}

TEST_CASE("probe volume: a one-sided plane seen from behind does not swallow the probes around it") {
    BakeScene sc;
    sc.sky.zenith = sc.sky.horizon = sc.sky.ground = {1, 1, 1};
    std::vector<Vec3> floor;
    add_quad(floor, {-6, 0, -6}, {0, 0, 12}, {12, 0, 0});
    sc.meshes.push_back(mesh_of(floor));  // faces up
    const ProbeVolumeData v = baked(sc, layout_of(sc, 1, 4), quick());
    std::size_t above = 0, aboveValid = 0;
    for (std::size_t i = 0; i < v.probe_count(); ++i) {
        const Vec3 p = v.position(i);
        if (p.y > 0 && std::fabs(p.x) < 5 && std::fabs(p.z) < 5) {
            ++above;
            aboveValid += v.valid[i];
        }
    }
    CHECK(above > 0);
    CHECK(aboveValid == above);
}

TEST_CASE("probe volume: a room inside a room keeps each room's probes, and the thin wall between them hides") {
    // An outer closed room 8 wide and, in it, a closed room whose walls are 0.1 m thick.
    BakeScene sc;
    sc.meshes.push_back(box_mesh({-4, 0, -4}, {4, 4, 4}, true));
    const float t = 0.1f;
    sc.meshes.push_back(box_mesh({-2, 0, -2}, {-2 + t, 3, 2}));
    sc.meshes.push_back(box_mesh({2 - t, 0, -2}, {2, 3, 2}));
    sc.meshes.push_back(box_mesh({-2, 0, -2}, {2, 3, -2 + t}));
    sc.meshes.push_back(box_mesh({-2, 0, 2 - t}, {2, 3, 2}));
    sc.meshes.push_back(box_mesh({-2, 3, -2}, {2, 3 + t, 2}));
    BakeLight lamp;
    lamp.kind = BakeLightKind::Point;
    lamp.position = {3, 3, 0};
    lamp.range = 20;
    lamp.intensity = 8;
    sc.lights = {lamp};
    BakeSettings st = quick();
    st.samples = 64;
    ProbeVolumeData v = baked(sc, layout_of(sc, 0.5f, 2), st);
    const ProbeHourBlend noon;
    // Just inside the inner room, next to the wall that faces the lamp, it is dark; just outside it is lit.
    const ProbeVolumeSample dark = sample_probe_volume(v, {2 - t - 0.15f, 1.5f, 0.3f}, noon, nullptr);
    const ProbeVolumeSample lit = sample_probe_volume(v, {2.15f, 1.5f, 0.3f}, noon, nullptr);
    REQUIRE(dark.coverage > 0);
    REQUIRE(lit.coverage > 0);
    const float darkLum = sh_irradiance(dark.sh, {1, 0, 0}).x, litLum = sh_irradiance(lit.sh, {1, 0, 0}).x;
    CHECK(litLum > 0.1f);
    CHECK(darkLum < 0.1f * litLum);
}
