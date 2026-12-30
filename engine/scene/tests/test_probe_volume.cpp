// M126.2: probe volumes, placement, the bake and the CPU reading (fa/scene/probe_volume.h).
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <limits>
#include <map>
#include <set>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/light_probes.h"
#include "fa/scene/lightmap_bake.h"
#include "fa/scene/lightmap_manifest.h"
#include "fa/scene/probe_volume.h"
#include "fa/scene/probe_volume_world.h"
#include "fa/scene/world.h"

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

ProbeBrickLayout placed(const ProbePlacement& in) {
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
void check_layout(const ProbeBrickLayout& l) {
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
    add_quad(v, lo, {0, d.y, 0}, {d.x, 0, 0});                  // -Z
    add_quad(v, {lo.x, lo.y, hi.z}, {d.x, 0, 0}, {0, d.y, 0});  // +Z
    add_quad(v, lo, {d.x, 0, 0}, {0, 0, d.z});                  // -Y
    add_quad(v, {lo.x, hi.y, lo.z}, {0, 0, d.z}, {d.x, 0, 0});  // +Y
    add_quad(v, lo, {0, 0, d.z}, {0, d.y, 0});                  // -X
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

ProbeVolumeData baked(const BakeScene& scene, const ProbeBrickLayout& layout, const BakeSettings& st,
                      const ProbeVolumeBakeSettings& settings = {}, const std::vector<ProbeHourScene>& hours = {}) {
    ProbeVolumeData out;
    auto r = bake_probe_volume(scene, hours, layout, st, settings, {}, out);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().message));
    CHECK(out.consistent());
    return out;
}

// The layout of the receivers of a bake scene.
ProbeBrickLayout layout_of(const BakeScene& scene, float minSpacing, float maxSpacing, float density = 1.0f) {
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
    CHECK(probe_volume_levels(1, 8).value() == 3);
    CHECK(probe_volume_levels(0.5f, 0.5f).value() == 0);
    CHECK(probe_volume_levels(1, 64).value() == 6);
    auto bad = probe_volume_levels(1, 6);
    REQUIRE(!bad.ok());
    CHECK(bad.error().hint == "use 4 or 8");
    CHECK(!probe_volume_levels(2, 1).ok());
    CHECK(!probe_volume_levels(1, 128).ok());
    CHECK(!probe_volume_levels(0, 8).ok());
    CHECK(!probe_volume_levels(std::numeric_limits<float>::quiet_NaN(), 8).ok());
}

TEST_CASE("probe volume: one flat floor gets fine probes on it, coarse ones only above, and no probe on the floor") {
    ProbePlacement in;
    in.minSpacing = 0.5f;
    in.maxSpacing = 4;
    add_quad(in.triangles, {-12, 0, -12}, {24, 0, 0}, {0, 0, 24});
    const ProbeBrickLayout l = placed(in);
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
    const ProbeBrickLayout narrow = placed(in);
    check_layout(narrow);
    in.density = 4;
    const ProbeBrickLayout wide = placed(in);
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
    const ProbeBrickLayout none = placed(in);
    CHECK(none.probes.empty());
    CHECK(!none.warnings.empty());
}

TEST_CASE("probe volume: empty, hostile and non-finite input is answered, never crashed on") {
    ProbePlacement in;
    const ProbeBrickLayout empty = placed(in);
    CHECK(empty.probes.empty());
    CHECK(joined(empty.warnings).find("receiveGI") != std::string::npos);

    const float nan = std::numeric_limits<float>::quiet_NaN(), inf = std::numeric_limits<float>::infinity();
    in.triangles = {{nan, 0, 0}, {1, 0, 0}, {0, 0, 1}, {0, 0, 0}, {inf, 0, 0}, {0, 0, 1}};
    const ProbeBrickLayout bad = placed(in);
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
    const ProbeBrickLayout l = placed(in);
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
        add_box_faces(in.triangles, {float(i * 3 - 9), 0, float(i % 3) * 2},
                      {float(i * 3 - 8), 2, float(i % 3) * 2 + 1});
    jobs::stop();
    REQUIRE(jobs::start(jobs::Settings::threads(1)).ok());
    const ProbeBrickLayout one = placed(in);
    jobs::stop();
    REQUIRE(jobs::start(jobs::Settings::threads(4)).ok());
    const ProbeBrickLayout four = placed(in);
    std::vector<Vec3> backwards;
    for (std::size_t i = in.triangles.size(); i >= 3; i -= 3)
        backwards.insert(backwards.end(), in.triangles.begin() + std::ptrdiff_t(i - 3),
                         in.triangles.begin() + std::ptrdiff_t(i));
    in.triangles = std::move(backwards);
    const ProbeBrickLayout reversed = placed(in);
    jobs::stop();
    for (const ProbeBrickLayout* other : {&four, &reversed}) {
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
    const ProbeBrickLayout layout = layout_of(sc, 0.5f, 2);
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
    const ProbeBrickLayout layout = layout_of(sc, 0.5f, 0.5f);
    const ProbeVolumeData v = baked(sc, layout, quick());
    CHECK(v.bricks.size() < layout.bricks.size());
    CHECK(v.probe_count() < layout.probes.size());
}

TEST_CASE("probe volume: settling without light gives the lattice, the offsets and the flags of a bake") {
    BakeScene sc;
    sc.sky.zenith = sc.sky.horizon = sc.sky.ground = {1, 1, 1};
    sc.meshes.push_back(box_mesh({-3, 0, -3}, {3, 6, 3}));
    std::vector<Vec3> floor;
    add_quad(floor, {-6, 0, -6}, {0, 0, 12}, {12, 0, 0});
    sc.meshes.push_back(mesh_of(floor));
    const ProbeBrickLayout layout = layout_of(sc, 0.5f, 2);
    const ProbeVolumeData v = baked(sc, layout, quick());
    const auto settled = settle_probe_volume(sc, layout, ProbeVolumeBakeSettings{});
    REQUIRE(settled);
    const ProbeVolumeData& s = settled.value();
    CHECK(s.consistent());
    CHECK(s.cells == v.cells);
    CHECK(s.levels == v.levels);
    CHECK(s.valid == v.valid);
    REQUIRE(s.bricks.size() == v.bricks.size());
    for (std::size_t i = 0; i < s.bricks.size(); ++i) CHECK(s.bricks[i].probes == v.bricks[i].probes);
    REQUIRE(s.offsets.size() == v.offsets.size());
    for (std::size_t i = 0; i < s.offsets.size(); ++i) CHECK(length(s.offsets[i] - v.offsets[i]) == 0.0f);
    CHECK_FALSE(s.skySeparate);
}

TEST_CASE("probe volume: the geometry gathered for a volume captured at run time keeps the drawn front faces") {
    World world;
    world.add<ProbeVolumeComponent>(world.create("gi", "gi"));
    const Entity floor = world.create("floor", "floor");
    world.add<MeshRenderer>(floor).mesh = "plane";
    world.get<Transform>(floor)->scale = {4, 1, 4};
    const Entity mirrored = world.create("mirrored", "mirrored");
    world.add<MeshRenderer>(mirrored).mesh = "plane";
    world.get<Transform>(mirrored)->position = {0, 2, 0};
    world.get<Transform>(mirrored)->scale = {-1, 1, 1};
    const Entity mover = world.create("mover", "mover");
    world.add<MeshRenderer>(mover).mesh = "cube";
    world.add<RigidBody3D>(mover).type = BodyType::Dynamic;
    const auto specs = collect_probe_volumes(world);
    REQUIRE(specs);
    BakeScene scene;
    std::vector<std::vector<Vec3>> triangles;
    gather_probe_geometry(world, specs.value(), scene, triangles);
    REQUIRE(scene.meshes.size() == 2);  // the mover is left out
    REQUIRE(triangles.size() == 1);
    std::size_t corners = 0;
    for (const BakeMesh& m : scene.meshes) {
        corners += m.indices.size();
        for (std::size_t i = 0; i + 2 < m.indices.size(); i += 3) {
            const Vec3 a = m.positions[m.indices[i]];
            const Vec3 up = cross(m.positions[m.indices[i + 1]] - a, m.positions[m.indices[i + 2]] - a);
            CHECK(up.y > 0.0f);  // both planes are seen from above, the mirrored one too
        }
    }
    CHECK(triangles[0].size() == corners);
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

TEST_CASE("probe volume file: a round trip by world cell, one chunk alone, and the same bytes twice") {
    BakeScene scene;
    scene.meshes.push_back(box_mesh({-6, 0, -3}, {6, 3, 3}, true));
    scene.sky.zenith = scene.sky.horizon = scene.sky.ground = {0.5f, 0.6f, 0.7f};
    const ProbeBrickLayout layout = layout_of(scene, 1, 4);
    ProbeSet set;
    ProbeVolumeData volume = baked(scene, layout, quick());
    volume.id = "volume";
    volume.intensity = 2.0f;
    volume.hash = 0x0123456789abcdefull;
    volume.skySource = ProbeSkySource::Gradient;
    volume.bakedSky = probe_sky_sh(scene.sky);
    volume.cellSize = 4.0;
    set.volumes.push_back(volume);

    const std::vector<std::uint8_t> bytes = encode_probe_set(set);
    CHECK(encode_probe_set(set) == bytes);
    REQUIRE(bytes.size() > 24);
    CHECK(bytes[4] == kProbeVolumeFileVersion);
    auto decoded = decode_probe_set(bytes.data(), bytes.size(), "test.probes");
    REQUIRE_MESSAGE(decoded.ok(), (decoded.ok() ? std::string() : decoded.error().message));
    REQUIRE(decoded->volumes.size() == 1);
    CHECK(decoded->size() == 0);
    CHECK(decoded->any());
    const ProbeVolumeData& back = decoded->volumes[0];
    CHECK(back.consistent());
    CHECK(back.id == "volume");
    CHECK(back.intensity == 2.0f);
    CHECK(back.hash == volume.hash);
    CHECK(back.skySource == ProbeSkySource::Gradient);
    CHECK(back.cellSize == 4.0);
    CHECK(back.cells == volume.cells);
    CHECK(back.levels == volume.levels);
    CHECK(back.valid == volume.valid);
    REQUIRE(back.bricks.size() == volume.bricks.size());
    for (std::size_t b = 0; b < back.bricks.size(); ++b) {
        CHECK(back.bricks[b].at == volume.bricks[b].at);
        CHECK(back.bricks[b].level == volume.bricks[b].level);
        CHECK(back.bricks[b].probes == volume.bricks[b].probes);
    }
    CHECK(back.chunks.size() > 1);  // 12 m of room in 4 m cells
    // Half floats: 11 bits of precision.
    float worstSh = 0, worstDepth = 0;
    for (std::size_t i = 0; i < back.sh.size(); ++i)
        for (int k = 0; k < 9; ++k)
            worstSh = std::max(worstSh, std::fabs(back.sh[i].c[k].y - volume.sh[i].c[k].y) -
                                            std::fabs(volume.sh[i].c[k].y) / 2000.0f);
    for (std::size_t i = 0; i < back.depth.size(); ++i)
        worstDepth = std::max(worstDepth, std::fabs(back.depth[i] - volume.depth[i]));
    CHECK(worstSh < 1e-4f);
    CHECK(worstDepth < 1.0f / 2000.0f);
    // What was read writes the same bytes: nothing drifts.
    CHECK(encode_probe_set(decoded.value()) == bytes);

    // The size the estimate gives: the file holds the chunks (shared probes twice) and a header.
    std::uint64_t chunkBytes = 0, expected = 0;
    for (const ProbeChunkInfo& c : back.chunks) {
        chunkBytes += c.size;
        expected += probe_volume_file_bytes(c.bricks, c.probes, 1, true);
    }
    CHECK(chunkBytes == expected);
    CHECK(probe_volume_file_bytes(0, 1, 1, true) == 348);
    CHECK(probe_volume_file_bytes(0, 1, 6, false) == 600);

    // One chunk alone, as a streamed world reads it.
    const ProbeChunkInfo& chunk = back.chunks.front();
    auto part = decode_probe_chunk(back, chunk, bytes.data() + chunk.offset, std::size_t(chunk.size), "test.probes");
    REQUIRE_MESSAGE(part.ok(), (part.ok() ? std::string() : part.error().message));
    CHECK(part->consistent());
    CHECK(part->bricks.size() == chunk.bricks);
    CHECK(part->probe_count() == chunk.probes);
    std::vector<std::uint8_t> damaged(bytes.begin() + std::ptrdiff_t(chunk.offset),
                                      bytes.begin() + std::ptrdiff_t(chunk.offset + chunk.size));
    damaged[damaged.size() / 2] ^= 1;
    auto refused = decode_probe_chunk(back, chunk, damaged.data(), damaged.size(), "test.probes");
    REQUIRE_FALSE(refused.ok());
    CHECK(refused.error().message.find("checksum") != std::string::npos);

    // A chunk with one probe more than its bricks use: a copy of its last probe, one cell further up.
    ProbeChunkInfo spare = chunk;
    const std::size_t record = std::size_t(probe_volume_file_bytes(0, 1, back.sets(), back.skySeparate));
    const std::size_t probeBytes = record * chunk.probes;
    std::vector<std::uint8_t> extra(bytes.begin() + std::ptrdiff_t(chunk.offset),
                                    bytes.begin() + std::ptrdiff_t(chunk.offset + chunk.size));
    std::vector<std::uint8_t> last(extra.begin() + std::ptrdiff_t(probeBytes - record),
                                   extra.begin() + std::ptrdiff_t(probeBytes));
    last[8] = 0;  // the z cell, a little-endian 32-bit number: 4096, above every other probe
    last[9] = 0x10;
    last[10] = 0;
    last[11] = 0;
    extra.insert(extra.begin() + std::ptrdiff_t(probeBytes), last.begin(), last.end());
    spare.probes += 1;
    spare.size = extra.size();
    spare.checksum = lightmap_hash_bytes(kLightmapHashSeed, extra.data(), extra.size());
    auto unused = decode_probe_chunk(back, spare, extra.data(), extra.size(), "test.probes");
    REQUIRE_FALSE(unused.ok());
    CHECK_MESSAGE(unused.error().message.find("a probe that no brick uses") != std::string::npos,
                  unused.error().message);

    // In parts, from the file: the header and directory alone, then one chunk by its index.
    const std::filesystem::path dir = fs::make_temp_dir("fa_probe_parts").value();
    const std::string path = fs::path_to_utf8(dir / "parts.probes");
    REQUIRE(fs::write_bytes(path, bytes.data(), bytes.size()).ok());
    auto directory = load_probe_directory(path);
    REQUIRE_MESSAGE(directory.ok(), (directory.ok() ? std::string() : directory.error().message));
    REQUIRE(directory->volumes.size() == 1);
    const ProbeVolumeData& listed = directory->volumes[0];
    CHECK(listed.id == "volume");
    CHECK(listed.bricks.empty());
    CHECK(listed.cells.empty());
    REQUIRE(listed.chunks.size() == back.chunks.size());
    auto header = probe_header_bytes(bytes.data(), kProbeFilePrefixBytes, bytes.size(), "test.probes");
    REQUIRE(header.ok());
    CHECK(header.value() == listed.chunks.front().offset);
    // The directory needs no byte of any chunk.
    CHECK(decode_probe_directory(bytes.data(), std::size_t(header.value()), bytes.size(), "test.probes").ok());
    CHECK_FALSE(
        decode_probe_directory(bytes.data(), std::size_t(header.value()) - 1, bytes.size(), "test.probes").ok());
    CHECK_FALSE(
        decode_probe_directory(bytes.data(), std::size_t(header.value()), bytes.size() - 1, "test.probes").ok());
    for (std::size_t i = 0; i < listed.chunks.size(); ++i) {
        auto one = load_probe_chunk(path, listed, i);
        REQUIRE_MESSAGE(one.ok(), (one.ok() ? std::string() : one.error().message));
        CHECK(one->bricks.size() == back.chunks[i].bricks);
        CHECK(one->probe_count() == back.chunks[i].probes);
    }
    CHECK_FALSE(load_probe_chunk(path, listed, listed.chunks.size()).ok());
    std::error_code ec;
    std::filesystem::remove_all(dir, ec);
}

TEST_CASE("probe volume file: a set without volumes is still version 1, and damaged version 2 files are refused") {
    ProbeSet groups;
    LightProbeGroup component;
    REQUIRE(add_probe_group(groups, "g", component, {}).ok());
    groups.sh.resize(groups.size());
    groups.valid.assign(groups.size(), 1);
    const std::vector<std::uint8_t> old = encode_probe_set(groups);
    REQUIRE(old.size() > 8);
    CHECK(old[4] == kProbeFileVersion);

    BakeScene scene;
    scene.meshes.push_back(box_mesh({0, 0, 0}, {3, 3, 3}, true));
    ProbeVolumeData volume = baked(scene, layout_of(scene, 2, 2), quick());
    volume.id = "v";
    ProbeSet both = groups;
    both.volumes.push_back(volume);
    const std::vector<std::uint8_t> bytes = encode_probe_set(both);
    auto read = decode_probe_set(bytes.data(), bytes.size(), "both.probes");
    REQUIRE_MESSAGE(read.ok(), (read.ok() ? std::string() : read.error().message));
    CHECK(read->size() == groups.size());
    REQUIRE(read->volumes.size() == 1);
    CHECK(read->volumes[0].probe_count() == volume.probe_count());

    // Cut at any length: refused. Any byte changed: refused, or still a set whose arrays agree.
    const std::size_t step = bytes.size() / 400 + 1;
    for (std::size_t cut = 0; cut < bytes.size(); cut += step) {
        const std::vector<std::uint8_t> less(bytes.begin(), bytes.begin() + std::ptrdiff_t(cut));
        CHECK_FALSE(decode_probe_set(less.data(), less.size(), "cut.probes").ok());
    }
    for (std::size_t at = 0; at < bytes.size(); at += (at < old.size() + 400 ? 1 : step)) {
        std::vector<std::uint8_t> other = bytes;
        other[at] = std::uint8_t(other[at] ^ 0xffu);
        auto r = decode_probe_set(other.data(), other.size(), "changed.probes");
        if (r.ok())
            for (const ProbeVolumeData& v : r->volumes) CHECK(v.consistent());
    }
    std::vector<std::uint8_t> longer = bytes;
    longer.push_back(0);
    CHECK_FALSE(decode_probe_set(longer.data(), longer.size(), "long.probes").ok());
}

TEST_CASE("probe volume: a thin wall keeps the light on its side, both ways, on every axis") {
    for (int axis = 0; axis < 3; ++axis) {
        for (const float side : {-1.0f, 1.0f}) {
            CAPTURE(axis);
            CAPTURE(side);
            auto along = [axis](float d, float u, float w) {
                float c[3];
                c[axis] = d;
                c[(axis + 1) % 3] = u;
                c[(axis + 2) % 3] = w;
                return Vec3{c[0], c[1], c[2]};
            };
            // A closed room cut in two by a wall 0.1 m thick, with a lamp on one side of it.
            BakeScene sc;
            sc.meshes.push_back(box_mesh({-3, -3, -3}, {3, 3, 3}, true));
            sc.meshes.push_back(box_mesh(along(-0.05f, -3, -3), along(0.05f, 3, 3)));
            BakeLight lamp;
            lamp.kind = BakeLightKind::Point;
            lamp.position = along(side * 1.5f, 0.6f, -0.4f);
            lamp.range = 20;
            lamp.intensity = 8;
            sc.lights = {lamp};
            BakeSettings st = quick();
            st.samples = 48;
            const ProbeVolumeData v = baked(sc, layout_of(sc, 0.5f, 2), st);
            auto brightest = [&](Vec3 p) {
                const ProbeVolumeSample s = sample_probe_volume(v, p, ProbeHourBlend{}, nullptr);
                CHECK(s.coverage > 0);
                float most = 0;
                for (const Vec3 n :
                     {Vec3{1, 0, 0}, Vec3{-1, 0, 0}, Vec3{0, 1, 0}, Vec3{0, -1, 0}, Vec3{0, 0, 1}, Vec3{0, 0, -1}})
                    most = std::max(most, sh_irradiance(s.sh, n).x);
                return most;
            };
            for (const auto& [u, w] : {std::pair<float, float>{0.3f, 0.2f}, std::pair<float, float>{-1.1f, 0.9f}}) {
                // 0.1 m off the faces of the wall: the nearest probes of the other side are inside the same cell.
                const float lit = brightest(along(side * 0.15f, u, w));
                const float dark = brightest(along(-side * 0.15f, u, w));
                CHECK(lit > 0.1f);
                CHECK(dark < 0.1f * lit);
            }
        }
    }
}

TEST_CASE("probe volume: no step in the light where bricks of two levels meet") {
    // A floor and a box on it, lit from well above: the light the probes hold changes smoothly in the air.
    BakeScene sc;
    sc.meshes.push_back(box_mesh({-6, -0.5f, -6}, {6, 0, 6}));
    sc.meshes.push_back(box_mesh({1, 0, 1}, {2, 1, 2}));
    BakeLight lamp;
    lamp.kind = BakeLightKind::Point;
    lamp.position = {-2, 14, -1};
    lamp.range = 80;
    lamp.intensity = 200;
    sc.lights = {lamp};
    sc.sky.zenith = sc.sky.horizon = sc.sky.ground = {0.3f, 0.3f, 0.3f};
    BakeSettings st = quick();
    st.samples = 96;
    ProbeVolumeBakeSettings keep;
    keep.skySeparate = false;
    const ProbeVolumeData v = baked(sc, layout_of(sc, 0.5f, 4), st, keep);
    const ProbeHourBlend hours;
    auto up = [&](const ProbeVolumeSample& s) { return sh_irradiance(s.sh, {0, 1, 0}).x; };
    int seams = 0;
    float worst = 0, most = 0;
    for (const ProbeBrick& b : v.bricks) {
        const float cell = v.spacing(b.level);
        float lo[3];
        for (int a = 0; a < 3; ++a) lo[a] = (float(b.at[std::size_t(a)]) + kProbeLatticeShift) * v.minSpacing;
        for (int axis = 0; axis < 3; ++axis) {
            // Points on the upper face of the brick, and the light just inside and just outside of it.
            for (const float fu : {0.4f, 1.3f, 2.6f}) {
                for (const float fw : {0.2f, 1.7f, 2.9f}) {
                    float c[3];
                    c[axis] = lo[axis] + cell * float(kProbeBrickCells);
                    c[(axis + 1) % 3] = lo[(axis + 1) % 3] + fu * cell;
                    c[(axis + 2) % 3] = lo[(axis + 2) % 3] + fw * cell;
                    float before[3] = {c[0], c[1], c[2]}, after[3] = {c[0], c[1], c[2]};
                    before[axis] -= 0.0005f;
                    after[axis] += 0.0005f;
                    if (before[1] < 0.6f) continue;  // next to the floor a probe's own view of it differs
                    const ProbeVolumeSample in =
                        sample_probe_volume(v, {before[0], before[1], before[2]}, hours, nullptr);
                    const ProbeVolumeSample out =
                        sample_probe_volume(v, {after[0], after[1], after[2]}, hours, nullptr);
                    if (!(in.coverage > 0.99f) || !(out.coverage > 0.99f) || in.spacing == out.spacing) continue;
                    ++seams;
                    most = std::max(most, up(in));
                    worst = std::max(worst, std::abs(up(in) - up(out)));
                }
            }
        }
    }
    CHECK(seams > 20);
    // The tolerance: a step of 0.1 % of the light at the seams (without the stitching of the bake it is about 0.4 %).
    INFO("seam points " << seams << ", worst step " << worst << " of " << most);
    CHECK(most > 0.1f);
    CHECK(worst < 0.001f * most);
}

TEST_CASE("probe volume: probe_light_at prefers a volume, leaves the rest to the groups and follows the present sky") {
    BakeScene sc;
    sc.meshes.push_back(box_mesh({-3, -0.5f, -3}, {3, 0, 3}));
    sc.sky.zenith = sc.sky.horizon = sc.sky.ground = {0.5f, 0.5f, 0.5f};
    ProbeVolumeData v = baked(sc, layout_of(sc, 1, 2), quick());
    v.id = "gi";
    v.skySource = ProbeSkySource::Ambient;
    v.bakedSky = probe_sky_sh(sc.sky);
    ProbeSet set;
    set.volumes = {v};
    CHECK(set.any());
    CHECK_FALSE(set.baked());

    World world;
    world.settings().ambientLight = {0.5f, 0.5f, 0.5f, 1.0f};
    const Entity e = world.create("gi", "gi");
    world.add<ProbeVolumeComponent>(e);
    const Vec3 p{0.2f, 1.0f, 0.3f};
    auto light = [&](float* coverage = nullptr) {
        const std::vector<ProbeVolumeRead> reads = probe_volume_reads(world, set.volumes);
        const ProbeLight l = probe_light_at(set, p, &reads);
        if (coverage) *coverage = l.coverage;
        return sh_irradiance(l.sh, {0, 1, 0}).x;
    };
    float coverage = 0;
    const float day = light(&coverage);
    CHECK(coverage > 0.99f);
    CHECK(day > 0.2f);
    // The sky of the scene now, not of the bake.
    world.settings().ambientLight = {0.0f, 0.0f, 0.0f, 1.0f};
    CHECK(light() < 0.25f * day);
    world.settings().ambientLight = {0.5f, 0.5f, 0.5f, 1.0f};
    world.get<ProbeVolumeComponent>(e)->intensity = 2.0f;
    CHECK(light() == doctest::Approx(2.0f * day));
    // Without reads it is as baked.
    CHECK(sh_irradiance(probe_light_at(set, p).sh, {0, 1, 0}).x > 0.2f);
    CHECK(probe_light_at(set, {40, 1, 0}).coverage == 0.0f);
    // The component gone: the volume lights nothing.
    world.destroy_immediate(e);
    light(&coverage);
    CHECK(coverage == 0.0f);
}

TEST_CASE(
    "probe volume: the box of fitScene off is `size` around position plus `offset`, whatever the rotation and scale") {
    World world;
    const Entity parent = world.create("parent", "parent");
    world.get<Transform>(parent)->position = {10, 0, 0};
    const Entity e = world.create("gi", "gi");
    world.set_parent(e, parent);
    Transform& t = *world.get<Transform>(e);
    t.position = {1, 2, 3};
    t.rotation = {0, 45, 0};
    t.scale = {3, 2, 0.5f};
    ProbeVolumeComponent& v = world.add<ProbeVolumeComponent>(e);
    v.fitScene = false;
    v.size = {8, 4, 6};
    v.offset = {0, 1, -1};
    const auto specs = collect_probe_volumes(world);
    REQUIRE(specs);
    REQUIRE(specs.value().size() == 1);
    const ProbePlacement& box = specs.value()[0].placement;
    CHECK(box.boxMin.x == doctest::Approx(7));
    CHECK(box.boxMin.y == doctest::Approx(1));
    CHECK(box.boxMin.z == doctest::Approx(-1));
    CHECK(box.boxMax.x == doctest::Approx(15));
    CHECK(box.boxMax.y == doctest::Approx(5));
    CHECK(box.boxMax.z == doctest::Approx(5));
}

TEST_CASE("probe volume: the sky tables are kept: a still frame computes none, a changed sky computes its one") {
    BakeScene sc;
    sc.meshes.push_back(box_mesh({-3, -0.5f, -3}, {3, 0, 3}));
    sc.sky.zenith = sc.sky.horizon = sc.sky.ground = {0.5f, 0.5f, 0.5f};
    const ProbeVolumeData v = baked(sc, layout_of(sc, 2, 2), quick());
    REQUIRE(v.skySeparate);
    World world;
    world.settings().ambientLight = {0.5f, 0.5f, 0.5f, 1.0f};
    std::vector<ProbeVolumeData> volumes(3, v);
    for (std::size_t i = 0; i < volumes.size(); ++i) {
        volumes[i].id = "gi" + std::to_string(i);
        world.add<ProbeVolumeComponent>(world.create(volumes[i].id, volumes[i].id));
    }
    volumes[0].skySource = volumes[1].skySource = ProbeSkySource::Ambient;
    volumes[2].skySource = ProbeSkySource::Environment;
    volumes[2].bakedSky = probe_sky_sh(sc.sky);
    ProbeSkyCache cache;
    const std::vector<ProbeVolumeRead> first = probe_volume_reads(world, volumes, &cache);
    CHECK(cache.computed == 2);  // two volumes share the ambient one
    const std::vector<ProbeVolumeRead> still = probe_volume_reads(world, volumes, &cache);
    CHECK(cache.computed == 2);
    for (std::size_t i = 0; i < volumes.size(); ++i)
        CHECK(std::memcmp(first[i].sky.m, still[i].sky.m, sizeof first[i].sky.m) == 0);
    world.settings().ambientLight = {0.1f, 0.2f, 0.3f, 1.0f};
    const std::vector<ProbeVolumeRead> changed = probe_volume_reads(world, volumes, &cache);
    CHECK(cache.computed == 3);
    CHECK(changed[0].sky.m[0][0][2] != first[0].sky.m[0][0][2]);
    // The same as without a cache.
    const std::vector<ProbeVolumeRead> fresh = probe_volume_reads(world, volumes);
    CHECK(std::memcmp(changed[0].sky.m, fresh[0].sky.m, sizeof fresh[0].sky.m) == 0);
    world.settings().environmentIntensity = 0.5f;
    probe_volume_reads(world, volumes, &cache);
    CHECK(cache.computed == 4);
    // Another picture (a new bake) is another table.
    volumes[2].bakedSky.c[0].x += 0.25f;
    probe_volume_reads(world, volumes, &cache);
    CHECK(cache.computed == 5);
    CHECK(cache.entries.size() == 2);  // the old ones are dropped
}

namespace {

// A .gltf file of one triangle whose third corner is `height` up, its buffer inside the file.
std::string triangle_gltf(float height) {
    const float positions[9] = {0, 0, 0, 1, 0, 0, 0, height, 1};
    return std::string(R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],)") +
           R"("meshes":[{"primitives":[{"attributes":{"POSITION":0}}]}],)" +
           R"("accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,0],"max":[1,2,1]}],)" +
           R"("bufferViews":[{"buffer":0,"byteLength":36}],"buffers":[{"byteLength":36,)" +
           R"("uri":"data:application/octet-stream;base64,)" + base64_encode(positions, sizeof positions) + R"("}]})";
}

}  // namespace

TEST_CASE("probe volume: stale sees what a mesh file holds and whether a mesh casts shadows") {
    const std::filesystem::path dir = fs::make_temp_dir("fa_probe_stale").value();
    const std::string path = fs::path_to_utf8(dir / "wedge.gltf");
    REQUIRE(fs::write_text(path, triangle_gltf(1)).ok());
    World world;
    world.add<ProbeVolumeComponent>(world.create("gi", "gi"));
    MeshRenderer& mr = world.add<MeshRenderer>(world.create("wedge", "wedge"));
    mr.mesh = path;
    auto hash = [&] {
        const auto specs = collect_probe_volumes(world);
        REQUIRE(specs);
        return specs.value().at(0).hash;
    };
    const std::uint64_t first = hash();
    CHECK(hash() == first);
    REQUIRE(fs::write_text(path, triangle_gltf(2)).ok());  // the model is imported again: same name, same place
    const std::uint64_t changed = hash();
    CHECK(changed != first);
    mr.castShadows = false;
    CHECK(hash() != changed);
    std::error_code ec;
    std::filesystem::remove_all(dir, ec);
}

TEST_CASE("probe volume: the light fades over one cell past the faces of the volume, with no step") {
    BakeScene sc;
    sc.meshes.push_back(box_mesh({-3, -0.5f, -3}, {3, 0, 3}));
    sc.sky.zenith = sc.sky.horizon = sc.sky.ground = {0.5f, 0.5f, 0.5f};
    ProbeVolumeData v = baked(sc, layout_of(sc, 1, 2), quick());
    ProbeSet set;
    set.volumes = {v};
    for (int axis = 0; axis < 3; ++axis) {
        CAPTURE(axis);
        auto point = [&](float along) {
            Vec3 p{0.2f, 0.8f, 0.3f};
            (axis == 0 ? p.x : axis == 1 ? p.y : p.z) = along;
            return p;
        };
        float face = 0.8f;  // walk out until no brick holds the point, then close in on the face
        while (v.brick_at(point(face)) >= 0 && face < 100) face += 0.5f;
        float low = face - 0.5f;
        for (int i = 0; i < 20; ++i) {
            const float middle = 0.5f * (low + face);
            (v.brick_at(point(middle)) >= 0 ? low : face) = middle;
        }
        const float cell = v.spacing(v.bricks[std::size_t(v.brick_at(point(low - 1e-3f)))].level);
        const ProbeVolumeSample inside = sample_probe_volume(v, point(face - 1e-3f), ProbeHourBlend{}, nullptr);
        REQUIRE(inside.coverage > 0.9f);
        float last = inside.coverage;
        ShL2 before = inside.sh;
        for (int i = 0; i <= 40; ++i) {
            const float along = face + 1e-3f + cell * float(i) / 32.0f;
            const ProbeVolumeSample s = sample_probe_volume(v, point(along), ProbeHourBlend{}, nullptr);
            CHECK(s.coverage <= last + 1e-4f);
            CHECK(last - s.coverage < 0.06f);
            if (s.coverage > 0.05f) CHECK(std::fabs(s.sh.c[0].x - before.c[0].x) < 0.05f);
            last = s.coverage;
            if (s.coverage > 0.0f) before = s.sh;
            CHECK(probe_light_at(set, point(along)).coverage == doctest::Approx(s.coverage));
        }
        CHECK(last == 0.0f);  // past one cell
    }
    // The box of the bricks rejects only what is out of reach: without it the answer is the same.
    ProbeVolumeData unboxed = v;
    unboxed.boundsLo = {1, 1, 1};
    unboxed.boundsHi = {};
    REQUIRE(v.boundsLo.x < v.boundsHi.x);
    for (float x = -12; x < 12; x += 0.37f) {
        const Vec3 p{x, 1.1f, 0.4f * x};
        CHECK(sample_probe_volume(v, p, ProbeHourBlend{}, nullptr).coverage ==
              sample_probe_volume(unboxed, p, ProbeHourBlend{}, nullptr).coverage);
    }
}

TEST_CASE("probe volume: no step between a brick and just outside it, joints, edges and corners included") {
    BakeScene sc;
    sc.meshes.push_back(box_mesh({-3, -0.5f, -3}, {3, 0, 3}));
    sc.sky.zenith = sc.sky.horizon = sc.sky.ground = {0.5f, 0.5f, 0.5f};
    ProbeVolumeData v = baked(sc, layout_of(sc, 1, 4), quick());
    // The light put into the probes changes along every face: linear in the lattice position, so every brick of every
    // level reads the same value at the same point, and every probe sees everything around it.
    for (std::size_t i = 0; i < v.probe_count(); ++i) {
        const ProbeCell& c = v.cells[i];
        const float x = float(c[0]) * v.minSpacing, y = float(c[1]) * v.minSpacing, z = float(c[2]) * v.minSpacing;
        for (std::size_t h = 0; h < v.sets(); ++h) {
            v.sh[i * v.sets() + h] = ShL2{};
            v.sh[i * v.sets() + h].c[0] = {x + 2 * y + 3 * z, 1, 0};
        }
        v.valid[i] = 1;
        v.offsets[i] = {};
    }
    std::fill(v.depth.begin(), v.depth.end(), 1.0f);
    v.skySeparate = false;

    auto walk = [](const ProbeVolumeData& data) {
        const float eps = 2e-5f;        // the step either side of the face, small beside what the joints are probed at
        float light = 0, coverage = 0;  // the largest steps found
        std::size_t compared = 0;
        unsigned levels = 0;
        for (const ProbeBrick& b : data.bricks) {
            const float cell = data.spacing(b.level);
            float lo[3];
            for (int a = 0; a < 3; ++a) lo[a] = (float(b.at[std::size_t(a)]) + kProbeLatticeShift) * data.minSpacing;
            for (int way = 0; way < 27; ++way) {
                const int d[3] = {way % 3 - 1, way / 3 % 3 - 1, way / 9 - 1};  // a face, an edge or a corner
                if (d[0] == 0 && d[1] == 0 && d[2] == 0) continue;
                for (float s : {0.001f, 0.17f, 0.5f, 0.83f, 0.999f}) {
                    for (float t : {0.001f, 0.33f, 0.999f}) {
                        float in[3], out[3];
                        int free = 0;
                        for (int a = 0; a < 3; ++a) {
                            const float along = d[a] > 0 ? 1.0f : d[a] < 0 ? 0.0f : (free++ == 0 ? s : t);
                            const float q = lo[a] + along * cell * float(kProbeBrickCells);
                            in[a] = q - float(d[a]) * eps;
                            out[a] = q + float(d[a]) * eps;
                        }
                        const Vec3 inside{in[0], in[1], in[2]}, outside{out[0], out[1], out[2]};
                        if (data.brick_at(outside) >= 0 || data.brick_at(inside) < 0) continue;
                        // Across a joint: one axis alone leads into another brick, which inside may read otherwise (a
                        // level beside another, probes left out). That step is the other brick's to make.
                        bool joint = false;
                        for (int a = 0; a < 3; ++a) {
                            float one[3] = {in[0], in[1], in[2]};
                            one[a] = out[a];
                            const std::int32_t there = data.brick_at({one[0], one[1], one[2]});
                            joint = joint || (there >= 0 && there != data.brick_at(inside));
                        }
                        if (joint) continue;
                        const ProbeVolumeSample a = sample_probe_volume(data, inside, ProbeHourBlend{}, nullptr);
                        const ProbeVolumeSample z = sample_probe_volume(data, outside, ProbeHourBlend{}, nullptr);
                        coverage = std::max(coverage, std::fabs(a.coverage - z.coverage));
                        if (a.coverage > 0.05f && z.coverage > 0.05f)
                            light = std::max(light, std::fabs(a.sh.c[0].x - z.sh.c[0].x));
                        levels |= 1u << b.level;
                        ++compared;
                    }
                }
            }
        }
        CHECK(compared > 500);
        CHECK((levels & (levels - 1)) != 0);  // faces of more than one level
        CHECK(light < 0.01f);
        CHECK(coverage < 0.01f);
    };

    SUBCASE("every outer face") { walk(v); }
    SUBCASE("a brick missing") {
        v.bricks.erase(v.bricks.begin() + std::ptrdiff_t(v.bricks.size() / 2));
        walk(v);
    }
    SUBCASE("a brick whose probes see nothing") {
        for (std::uint32_t probe : v.bricks.front().probes) v.valid[probe] = 0;
        walk(v);
    }
    SUBCASE("a brick coming into or leaving reach makes no step") {
        float largest = 0;
        for (float away : {0.05f, 0.3f, 0.7f, 1.4f, 2.9f}) {
            ShL2 last{};
            float covered = -1;
            for (float x = -12; x < 12; x += 0.005f) {
                const Vec3 p{x, 0.9f + 0.1f * x, v.boundsHi.z + away};
                const ProbeVolumeSample s = sample_probe_volume(v, p, ProbeHourBlend{}, nullptr);
                if (covered >= 0) CHECK(std::fabs(s.coverage - covered) < 0.03f);
                if (s.coverage > 0.05f && covered > 0.05f)
                    largest = std::max(largest, std::fabs(s.sh.c[0].x - last.c[0].x));
                last = s.sh;
                covered = s.coverage;
            }
        }
        CHECK(largest < 0.2f);
    }
}
