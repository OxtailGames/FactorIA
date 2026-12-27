// M126.2b: the pure side of the probe volumes on the GPU (src/probe_volume_gpu.h): the table and the reading through it agree with
// sample_probe_volume, and the pool holds what it is given. No GPU.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/scene/components.h"
#include "fa/scene/light_probes.h"
#include "fa/scene/probe_volume.h"
#include "fa/scene/world.h"
#include "hdr_encode.h"
#include "probe_volume_gpu.h"
#include "probe_volume_live.h"
#include "render_internal.h"
#include "renderer_pv_live.h"

using namespace fa;
using namespace fa::render;

namespace {

struct Dice {
    std::uint32_t state = 0x9E3779B9u;
    float next() {  // 0 <= v < 1
        state ^= state << 13;
        state ^= state >> 17;
        state ^= state << 5;
        return float(state >> 8) * (1.0f / 16777216.0f);
    }
    float range(float lo, float hi) { return lo + (hi - lo) * next(); }
    std::size_t index(std::size_t n) { return std::min(n - 1, std::size_t(next() * float(n))); }
};

void quad(std::vector<Vec3>& out, Vec3 o, Vec3 u, Vec3 v) {
    for (const Vec3& p : {o, o + u, o + u + v, o, o + u + v, o + v}) out.push_back(p);
}

// A volume of real brick layout (a floor and a wall, so the levels vary) with made-up data in every probe.
// `open`: every probe sees everything, for tests of which probes are there rather than of what they see.
ProbeVolumeData made(Vec3 lo, Vec3 hi, float minSpacing, float maxSpacing, std::uint32_t seed, bool open = false) {
    ProbePlacement in;
    in.minSpacing = minSpacing;
    in.maxSpacing = maxSpacing;
    in.fitReceivers = false;
    in.boxMin = lo;
    in.boxMax = hi;
    quad(in.triangles, {lo.x, lo.y + 0.1f, lo.z}, {hi.x - lo.x, 0, 0}, {0, 0, hi.z - lo.z});
    quad(in.triangles, {(lo.x + hi.x) * 0.5f, lo.y, lo.z}, {0, (hi.y - lo.y) * 0.5f, 0}, {0, 0, (hi.z - lo.z) * 0.5f});
    auto placed = place_probe_bricks(in);
    REQUIRE(placed.ok());
    const ProbeBrickLayout& l = placed.value();

    Dice dice{seed};
    ProbeVolumeData v;
    v.id = "v" + std::to_string(seed);
    v.minSpacing = l.minSpacing;
    v.maxLevel = l.maxLevel;
    v.finestLevel = l.finestLevel;
    v.maxDistance = 20.0f;
    v.hours = {8.0f, 20.0f};
    v.bricks = l.bricks;
    v.cells = l.probes;
    v.levels = l.levels;
    for (std::size_t i = 0; i < 9; ++i)
        v.bakedSky.c[i] = {dice.range(0, 0.5f), dice.range(0, 0.5f), dice.range(0, 0.5f)};
    const std::size_t n = v.cells.size();
    for (std::size_t p = 0; p < n; ++p) {
        const float s = v.minSpacing * 0.1f;
        v.offsets.push_back({dice.range(-s, s), dice.range(-s, s), dice.range(-s, s)});
        v.valid.push_back(dice.next() < 0.93f ? 1 : 0);
        for (std::size_t set = 0; set < v.hours.size(); ++set) {
            ShL2 sh;
            for (int k = 0; k < 9; ++k)
                sh.c[k] = {dice.range(-0.3f, 1.0f), dice.range(-0.3f, 1.0f), dice.range(0, 2.0f)};
            v.sh.push_back(sh);
        }
        std::array<float, 9> sky{};
        for (float& c : sky) c = dice.range(-0.2f, 0.8f);
        v.sky.push_back(sky);
        for (int t = 0; t < kProbeDepthFloats / 2; ++t) {
            const float mean = open ? 1.0f : dice.range(0.03f, 0.25f);
            v.depth.push_back(mean);
            v.depth.push_back(mean * mean + (open ? 0.0f : dice.range(0.0005f, 0.01f)));
        }
    }
    v.find_bounds();
    REQUIRE(v.consistent());
    return v;
}

std::vector<ProbeVolumeData> one_volume(bool open = false) {
    return {made({-6, 0, -6}, {6, 6, 6}, 0.5f, 4.0f, 7, open)};
}

float through_half(float v) {
    const float h = half_to_float(float_to_half_bits(std::fabs(v)));
    return v < 0 ? -h : h;
}

// The atlas blocks as the GPU would hold them.
struct Store : PvBlocks {
    std::vector<float> data;
    const float* texel(int block, int x, int y) const override {
        REQUIRE(block >= kPvFirstBlock);
        return data.data() + std::size_t(block - kPvFirstBlock) * kPvBlockFloats + 4 * std::size_t(y * kGiBlockW + x);
    }
    void put(const std::vector<ProbeVolumeData>& volumes, const std::vector<PvResidency::Upload>& uploads,
             const std::vector<ProbeHourBlend>& hours, const std::vector<ProbeSkyTransfer>& skies, bool half) {
        for (const PvResidency::Upload& u : uploads) {
            const std::size_t need = std::size_t(u.slot + 1) * kPvBlockFloats;
            if (data.size() < need) data.resize(need, 0.0f);
            float* block = data.data() + std::size_t(u.slot) * kPvBlockFloats;
            const ProbeVolumeData& v = volumes[std::size_t(u.volume)];
            probe_volume_block(v, u.probe, block);
            const ShL2 sh =
                probe_volume_resolve(v, u.probe, hours[std::size_t(u.volume)], &skies[std::size_t(u.volume)]);
            probe_volume_pack_sh(sh, block + 4 * std::size_t((kGiBlockH - 1) * kGiBlockW));
            if (half)
                for (int i = 0; i < kPvBlockFloats; ++i) block[i] = through_half(block[i]);
        }
    }
};

struct Rig {
    std::vector<ProbeVolumeData> volumes;
    std::vector<ProbeHourBlend> hours;
    std::vector<ProbeSkyTransfer> skies;
    PvResidency residency;
    Store store;

    explicit Rig(std::vector<ProbeVolumeData> v) : volumes(std::move(v)) {
        for (const ProbeVolumeData& d : volumes) {
            hours.push_back({});
            skies.push_back(probe_sky_transfer(d.bakedSky));
        }
    }
    void start(int pool) { residency.reset(volumes, pool); }
    int settle(const std::vector<Vec3>& eyes, bool half = false, int budget = kPvUploadsPerFrame) {
        residency.plan(eyes);
        int frames = 0, total = 0;
        do {
            std::vector<PvResidency::Upload> uploads;
            residency.step(budget, uploads);
            CHECK(int(uploads.size()) <= budget);
            CHECK(residency.used() <= residency.pool());
            total += int(uploads.size());
            store.put(volumes, uploads, hours, skies, half);
            REQUIRE(++frames < 10000);
        } while (!residency.settled());
        return total;
    }
    PvTable table(int volume) const {
        return build_probe_table(residency.shown(volume), volumes[std::size_t(volume)].maxLevel);
    }
};

// Points of every kind: anywhere (inside and out), and on the faces, edges and corners of the bricks, where levels meet.
std::vector<Vec3> points(const ProbeVolumeData& v, std::size_t count, std::uint32_t seed) {
    Dice dice{seed};
    std::vector<Vec3> out;
    const float reach = v.spacing(v.maxLevel) * 1.2f;
    while (out.size() < count) {
        const std::size_t kind = out.size() % 4;
        if (kind == 0) {  // about the whole volume
            out.push_back({dice.range(v.boundsLo.x - reach, v.boundsHi.x + reach),
                           dice.range(v.boundsLo.y - reach, v.boundsHi.y + reach),
                           dice.range(v.boundsLo.z - reach, v.boundsHi.z + reach)});
            continue;
        }
        const ProbeBrick& b = v.bricks[dice.index(v.bricks.size())];
        const float span = float(kProbeBrickCells << b.level);
        float c[3];
        for (std::size_t a = 0; a < 3; ++a) c[a] = float(b.at[a]) + dice.next() * span;
        const std::size_t flat = kind == 3 ? 2 : 1;  // a face, or an edge
        const std::size_t first = dice.index(3);
        for (std::size_t k = 0; k < flat; ++k) {
            const std::size_t a = (first + k) % 3;
            c[a] = float(b.at[a]) + (dice.next() < 0.5f ? 0.0f : span) + (kind == 2 ? dice.range(-0.02f, 0.02f) : 0.0f);
        }
        out.push_back({(c[0] + kProbeLatticeShift) * v.minSpacing, (c[1] + kProbeLatticeShift) * v.minSpacing,
                       (c[2] + kProbeLatticeShift) * v.minSpacing});
    }
    return out;
}

// The largest difference of a coefficient.
float far_apart(const ShL2& a, const ShL2& b) {
    float worst = 0;
    for (int k = 0; k < 9; ++k)
        worst = std::max(
            {worst, std::fabs(a.c[k].x - b.c[k].x), std::fabs(a.c[k].y - b.c[k].y), std::fabs(a.c[k].z - b.c[k].z)});
    return worst;
}

}  // namespace

TEST_CASE("Probe volume table: reading through it is sample_probe_volume at 1,000 points") {
    for (const bool half : {false, true}) {
        CAPTURE(half);
        Rig w{one_volume()};
        const ProbeVolumeData& v = w.volumes[0];
        REQUIRE(v.maxLevel >= 2);  // more than one level, or the test says nothing about their borders
        w.hours[0] = probe_hour_blend(v.hours, 11.0f);
        w.start(int(v.probe_count()));
        w.settle({{0, 1, 0}}, half);
        const PvTable table = w.table(0);
        CHECK(table.bricks == int(v.bricks.size()));
        int covered = 0, outside = 0, edge = 0;
        float worst = 0, worstCover = 0;
        for (const Vec3& p : points(v, 1000, 11)) {
            CAPTURE(p.x);
            CAPTURE(p.y);
            CAPTURE(p.z);
            const ProbeVolumeSample cpu = sample_probe_volume(v, p, w.hours[0], &w.skies[0]);
            const PvSample gpu = probe_table_sample(table, w.store, v.minSpacing, v.maxDistance, p, nullptr, nullptr);
            // Coverage that fades out under a thousandth may come out as nothing on one side.
            REQUIRE(gpu.coverage == doctest::Approx(cpu.coverage).epsilon(0.001).scale(1.0));
            worstCover = std::max(worstCover, std::fabs(gpu.coverage - cpu.coverage));
            if (cpu.coverage > 0.01f) {
                ++covered;
                if (cpu.coverage < 0.99f) ++edge;
                REQUIRE(far_apart(gpu.sh, cpu.sh) < (half ? 0.02f : 0.002f));
                worst = std::max(worst, far_apart(gpu.sh, cpu.sh));
                REQUIRE(gpu.spacing == cpu.spacing);
            }
            if (cpu.coverage == 0.0f) ++outside;
        }
        CHECK(covered > 600);
        CHECK(edge > 10);
        CHECK(outside > 10);
        MESSAGE("worst sh " << worst << ", worst coverage " << worstCover << ", table texels "
                            << table.texels.size() / 4 << " for " << table.bricks << " bricks and " << table.lists
                            << " lists");
    }
}

TEST_CASE("Probe volume table: a brick is marked open or still only when every probe of it is") {
    std::vector<ProbeVolumeData> volumes = one_volume(true);  // every probe sees to maxDistance
    for (Vec3& o : volumes[0].offsets) o = {};
    // One probe that something hides nearby, another the bake moved. Valid ones: the others are never read, so never judged.
    const auto valid = [&](const ProbeBrick& b) {
        const auto it = std::find_if(b.probes.begin(), b.probes.end(),
                                     [&](std::uint32_t p) { return volumes[0].valid[std::size_t(p)] != 0; });
        REQUIRE(it != b.probes.end());
        return *it;
    };
    const std::uint32_t hiding = valid(volumes[0].bricks.front()), moved = valid(volumes[0].bricks.back());
    float* depth = volumes[0].depth.data() + std::size_t(hiding) * std::size_t(kProbeDepthFloats);
    depth[0] = 0.01f;  // the mean and the mean of the square of one texel of its depth map
    depth[1] = 0.0001f;
    volumes[0].offsets[moved] = {volumes[0].minSpacing * 0.1f, 0.0f, 0.0f};

    Rig w{volumes};
    const ProbeVolumeData& v = w.volumes[0];
    w.hours[0] = probe_hour_blend(v.hours, 11.0f);
    w.start(int(v.probe_count()));
    w.settle({{0, 1, 0}});
    const std::vector<PvBrick> shown = w.residency.shown(0);
    REQUIRE(shown.size() == v.bricks.size());
    int hidden = 0, pushed = 0;
    for (const PvBrick& b : shown) {
        const auto from = std::find_if(v.bricks.begin(), v.bricks.end(),
                                       [&](const ProbeBrick& a) { return a.at == b.at && int(a.level) == b.level; });
        REQUIRE(from != v.bricks.end());
        const bool hides = std::find(from->probes.begin(), from->probes.end(), hiding) != from->probes.end();
        const bool shifts = std::find(from->probes.begin(), from->probes.end(), moved) != from->probes.end();
        CHECK(((b.flags & kPvBrickOpen) == 0) == hides);
        CHECK(((b.flags & kPvBrickStill) == 0) == shifts);
        hidden += hides ? 1 : 0;
        pushed += shifts ? 1 : 0;
    }
    CHECK(hidden > 0);
    CHECK(pushed > 0);
    CHECK(hidden < int(shown.size()));
    CHECK(pushed < int(shown.size()));
    // What the flags leave out changes nothing.
    const PvTable table = w.table(0);
    for (const Vec3& p : points(v, 400, 13)) {
        CAPTURE(p.x);
        CAPTURE(p.y);
        CAPTURE(p.z);
        const ProbeVolumeSample cpu = sample_probe_volume(v, p, w.hours[0], &w.skies[0]);
        const PvSample gpu = probe_table_sample(table, w.store, v.minSpacing, v.maxDistance, p, nullptr, nullptr);
        REQUIRE(gpu.coverage == doctest::Approx(cpu.coverage).epsilon(0.001).scale(1.0));
        if (cpu.coverage > 0.01f) REQUIRE(far_apart(gpu.sh, cpu.sh) < 0.002f);
    }
}

TEST_CASE("Probe volume table: two volumes that overlap combine as probe_light_at does") {
    Rig w{{made({-6, 0, -6}, {6, 6, 6}, 1.0f, 4.0f, 3), made({-2, 0, -2}, {3, 3, 3}, 0.25f, 1.0f, 5)}};
    w.start(int(w.volumes[0].probe_count() + w.volumes[1].probe_count()));
    w.settle({{0, 1, 0}});
    const PvTable a = w.table(0), b = w.table(1);
    const std::vector<PvVolumeView> views = {{&a, w.volumes[0].minSpacing, w.volumes[0].maxDistance, 1.0f},
                                             {&b, w.volumes[1].minSpacing, w.volumes[1].maxDistance, 1.0f}};
    ProbeSet set;
    set.volumes = w.volumes;
    std::vector<Vec3> at = points(w.volumes[1], 600, 21);
    for (const Vec3& p : points(w.volumes[0], 400, 22)) at.push_back(p);
    int both = 0;
    for (const Vec3& p : at) {
        CAPTURE(p.x);
        CAPTURE(p.y);
        CAPTURE(p.z);
        const ProbeLight cpu = probe_light_at(set, p);
        const PvSample gpu = probe_tables_sample(views, w.store, p);
        REQUIRE(gpu.coverage == doctest::Approx(cpu.coverage).epsilon(0.001).scale(1.0));
        if (cpu.coverage > 0.01f) REQUIRE(far_apart(gpu.sh, cpu.sh) < 0.002f);
        both += sample_probe_volume(w.volumes[0], p, {}, nullptr).coverage > 0.5f &&
                        sample_probe_volume(w.volumes[1], p, {}, nullptr).coverage > 0.5f
                    ? 1
                    : 0;
    }
    CHECK(both > 100);
}

TEST_CASE("Probe volume pool: limits, steps and the sizes of the atlas and the source image") {
    CHECK(probe_volume_pool_limit(0) == kPvPoolDesktop);
    CHECK(probe_volume_pool_limit(100) == 100);
    CHECK(probe_volume_pool_limit(1000000) == kPvPoolDesktop);
    CHECK(probe_volume_pool_size(1, 8192) == 1024);
    CHECK(probe_volume_pool_size(1025, 8192) == 2048);
    CHECK(probe_volume_pool_size(1000000, 8192) == 8192);
    CHECK(probe_volume_pool_size(5000, 300) == 300);
    CHECK(probe_volume_atlas_height(kPvPoolDesktop) <= 2048);  // a texture every device holds
    CHECK(probe_volume_source_height(8192, true) == 2 * probe_volume_source_height(8192, false));
    const GiTexel last = probe_volume_source_origin(8191, 8192, true);
    CHECK(last.x + kGiBlockW <= kPvSourceWidth);
    CHECK(last.y + kGiBlockH <= probe_volume_source_height(8192, true));
    // Slot s of the source is block kPvFirstBlock + s of the atlas, the same number of rows lower.
    for (const int slot : {0, 101, 102, 5000}) {
        const GiTexel s = probe_volume_source_origin(slot, 8192, false), a = gi_block_origin(kPvFirstBlock + slot);
        CHECK(a.x == s.x);
        CHECK(a.y == s.y + kProbeAtlasSize + kPvFirstBlock / kGiBlocksPerRow * kGiBlockH);
    }
}

TEST_CASE("Probe volume pool: half the blocks it needs still lights everything, and settles the same from anywhere") {
    Rig w{one_volume(true)};
    const ProbeVolumeData& v = w.volumes[0];
    const int half = int(v.probe_count()) / 2;
    w.start(half);
    w.settle({{-5, 1, -5}});
    CHECK(w.residency.used() <= half);
    CHECK(w.residency.cells_at(PvDetail::None) == 0);
    CHECK(w.residency.cells_at(PvDetail::Coarse) > 0);
    CHECK(w.residency.cells_at(PvDetail::Fine) > 0);
    const std::vector<Vec3> at = points(v, 400, 5);
    auto lit = [&] {
        const PvTable table = w.table(0);
        std::vector<PvSample> out;
        for (const Vec3& p : at) out.push_back(probe_table_sample(table, w.store, v.minSpacing, v.maxDistance, p));
        return out;
    };
    const std::vector<PvSample> first = lit();
    // Every point the whole volume covers well is still covered: the coarse level is always there.
    for (std::size_t i = 0; i < at.size(); ++i) {
        if (v.brick_at(at[i]) >= 0 && sample_probe_volume(v, at[i], {}, nullptr).coverage > 0.99f)
            CHECK(first[i].coverage > 0.2f);
    }
    // The camera moves: the fine cells follow it, never more than the pool, never a cell with nothing.
    w.residency.plan({{5, 1, 5}});
    int frames = 0;
    while (!w.residency.settled()) {
        std::vector<PvResidency::Upload> uploads;
        w.residency.step(16, uploads);
        w.store.put(w.volumes, uploads, w.hours, w.skies, false);
        CHECK(w.residency.cells_at(PvDetail::None) == 0);
        CHECK(w.residency.used() <= half);
        REQUIRE(++frames < 1000);
    }
    CHECK(frames > 1);
    // Back where it started: the same light as the first time, and two runs from nothing agree.
    w.settle({{-5, 1, -5}});
    Rig again{one_volume(true)};
    again.start(half);
    again.settle({{-5, 1, -5}});
    const PvTable other = again.table(0);
    for (std::size_t i = 0; i < at.size(); ++i) {
        const PvSample s = probe_table_sample(other, again.store, v.minSpacing, v.maxDistance, at[i]);
        CHECK(s.coverage == first[i].coverage);
        CHECK(far_apart(s.sh, first[i].sh) == 0.0f);
    }
    // Still: nothing more to upload.
    CHECK(w.settle({{-5, 1, -5}}) == 0);
}

TEST_CASE("Probe volume pool: the coarse level of a part just added goes up at once, besides the budget") {
    const std::vector<ProbeVolumeData> volumes = one_volume();
    const int pool = int(volumes[0].probe_count());
    const std::shared_ptr<PvPart> part = prepare_probe_part(volumes[0], probe_coarse_level(volumes, pool));
    for (const bool own : {false, true}) {
        CAPTURE(own);
        PvResidency r;
        r.reset_streamed(1, pool);
        r.add_part(0, &part->data, part->cells, part->sight, part);
        r.plan({{0, 1, 0}});
        std::vector<PvResidency::Upload> uploads;
        r.step(1, uploads, own ? pool : 0);
        if (own) {
            CHECK(r.cells_at(PvDetail::None) == 0);  // every cell has light
            CHECK(uploads.size() > 1);
        } else {
            CHECK(uploads.size() == 1);
            CHECK(r.cells_at(PvDetail::None) > 0);
        }
    }
}

TEST_CASE("Probe volume pool: the blocks nearest an eye go up first, also when everything fits") {
    Rig w{one_volume()};
    w.start(int(w.volumes[0].probe_count()));
    const Vec3 eye{5, 1, 5};
    w.residency.plan({eye});
    std::vector<PvResidency::Upload> uploads;
    w.residency.step(64, uploads, int(w.volumes[0].probe_count()));  // the coarse level, then 64 of the fine one
    const std::size_t first = uploads.size();
    w.residency.step(64, uploads);
    REQUIRE(uploads.size() == first + 64);
    float picked = 0.0f, average = 0.0f;
    const ProbeVolumeData& v = w.volumes[0];
    for (std::size_t i = 0; i < uploads.size(); ++i) {
        const float d = length(v.position(uploads[i].probe) - eye);
        if (i >= first) picked += d / 64.0f;
    }
    for (std::uint32_t p = 0; p < v.probe_count(); ++p) average += length(v.position(p) - eye) / float(v.probe_count());
    CHECK(picked < average);
}

TEST_CASE("Probe volume pool: cells in and out many times keep the same blocks") {
    Rig w{one_volume()};
    const int half = int(w.volumes[0].probe_count()) / 2;
    w.start(half);
    w.settle({{-5, 1, -5}});
    const int used = w.residency.used();
    const std::size_t stored = w.store.data.size();
    for (int i = 0; i < 100; ++i) {
        w.settle({i % 2 == 0 ? Vec3{5, 1, 5} : Vec3{-5, 1, -5}});
        CHECK(w.residency.used() <= half);
    }
    CHECK(w.residency.used() <= used + 64);
    CHECK(w.store.data.size() <= std::max(stored, std::size_t(half) * kPvBlockFloats));
    // Blocks are never shared by two probes.
    std::vector<int> slots = w.residency.slots(0);
    CHECK(std::adjacent_find(slots.begin(), slots.end()) == slots.end());
    CHECK(int(slots.size()) == w.residency.used());
}

TEST_CASE(
    "Probe volume pool: a live volume shows nothing until captured, the coarse level first, and no upload budget") {
    const std::vector<ProbeVolumeData> volumes = one_volume(true);
    PvResidency r;
    r.reset(volumes, 8192, {1});
    REQUIRE(r.live(0));
    r.plan({Vec3{0, 0, 0}});
    std::vector<PvResidency::Upload> uploads;
    r.step(0, uploads);  // no budget: a live block takes none of it
    const std::size_t given = uploads.size();
    REQUIRE(given > 0);
    CHECK(int(given) == r.used());
    CHECK_FALSE(r.settled());
    CHECK(r.shown(0).empty());
    std::vector<int> urgent;
    r.urgent(urgent);
    REQUIRE(!urgent.empty());
    CHECK(urgent.size() < given);  // only the coarse level
    uploads.clear();
    r.step(0, uploads);
    CHECK(uploads.empty());  // each block is given out once
    // The coarse level captured: every cell shows it, none waits any more.
    std::vector<std::uint32_t> probe_of(std::size_t(r.pool()), 0);
    for (std::uint32_t p = 0; p < std::uint32_t(volumes[0].probe_count()); ++p)
        if (const int s = r.slot_of(0, p); s >= 0) probe_of[std::size_t(s)] = p;
    for (int s : urgent) CHECK(r.captured(0, probe_of[std::size_t(s)]));
    r.step(0, uploads);
    CHECK_FALSE(r.shown(0).empty());
    CHECK(r.cells_at(PvDetail::None) == 0);
    r.urgent(urgent);
    CHECK(urgent.empty());
    for (std::uint32_t p = 0; p < std::uint32_t(volumes[0].probe_count()); ++p) r.captured(0, p);
    r.step(0, uploads);
    CHECK(r.settled());
    CHECK(uploads.empty());
}

TEST_CASE(
    "Probe volume capture queue: never captured, then seen and near, then near a change, then the longest waiting") {
    CHECK(probe_settle_captures(0.9f) == 40);
    CHECK(probe_settle_captures(0.0f) == 1);
    CHECK(probe_settle_captures(0.5f) == 6);
    CHECK(probe_settle_captures(0.99f) == 200);

    PvCaptureQueue q;
    q.reset(8);
    const std::vector<PvEye> eyes{PvEye{Vec3{0, 0, 0}, Vec3{0, 0, -1}}};
    q.put(0, {0, 0, -5}, 2);    // ahead and near
    q.put(1, {0, 0, 15}, 2);    // behind
    q.put(2, {0, 0, -100}, 2);  // far
    q.put(3, {0, 0, -200}, 2);  // farther
    CHECK(q.pending() == 4);
    std::vector<PvPick> picks;
    q.pick(eyes, {3}, 3, picks);
    REQUIRE(picks.size() == 3);
    CHECK(picks[0].slot == 3);  // urgent before all
    CHECK(picks[0].replace);    // never captured
    CHECK(picks[1].slot == 0);
    CHECK(picks[2].slot == 1);  // never captured: by distance
    for (int s : {0, 1, 2, 3}) q.done(s);
    q.changed({-1, -1, -101}, {1, 1, -99});  // by the far one
    q.pick(eyes, {}, 8, picks);
    REQUIRE(picks.size() == 4);
    CHECK(picks[0].slot == 0);  // seen and near
    CHECK(picks[1].slot == 2);  // by the change
    CHECK(picks[2].slot == 1);  // then the one waiting longest
    CHECK(picks[3].slot == 3);
    CHECK_FALSE(picks[0].replace);  // the first of two: blended with what the block holds
    // Each change wants `settle` captures of each, and then there is nothing to do; the last replaces the block.
    for (int s : {0, 1, 2, 3}) q.done(s);
    q.pick(eyes, {}, 8, picks);
    REQUIRE(picks.size() == 4);
    CHECK(picks[0].replace);
    for (int s : {0, 1, 2, 3}) q.done(s);
    CHECK(q.pending() == 0);
    q.pick(eyes, {}, 8, picks);
    CHECK(picks.empty());
    q.changed_everywhere();
    CHECK(q.pending() == 4);
    q.drop(2);
    CHECK(q.pending() == 3);
    q.put(0, {1, 0, 0}, 2);  // the block holds another probe: counted once
    CHECK(q.pending() == 3);
}

TEST_CASE("Probe volume capture queue: a change every frame does not starve the probes out of sight") {
    const std::vector<PvEye> eyes{PvEye{Vec3{0, 0, 0}, Vec3{0, 0, -1}}};
    // A budget of 8 keeps 2 picks for the oldest; a budget of 2 keeps one of every 4th call.
    for (const auto& [budget, bound] : {std::pair<int, int>{8, 50}, std::pair<int, int>{2, 400}}) {
        CAPTURE(budget);
        PvCaptureQueue q;
        q.reset(100);
        for (int i = 0; i < 80; ++i) q.put(i, {0, 0, -5.0f - float(i) * 0.01f}, 40);   // seen and near
        for (int i = 80; i < 100; ++i) q.put(i, {0, 0, 100.0f + float(i)}, 40);        // behind and far
        std::vector<PvPick> picks;
        q.pick(eyes, {}, 100, picks);
        for (const PvPick& p : picks) q.done(p.slot);
        for (int round = 0; round < 3; ++round) {
            std::vector<int> captured(100, 0);
            for (int call = 0; call < bound; ++call) {
                q.changed_everywhere();  // a running clock: every probe is pending again
                q.pick(eyes, {}, budget, picks);
                REQUIRE(int(picks.size()) == budget);
                for (const PvPick& p : picks) {
                    q.done(p.slot);
                    ++captured[std::size_t(p.slot)];
                }
            }
            for (int i = 0; i < 100; ++i) {
                CAPTURE(i);
                CHECK(captured[std::size_t(i)] > 0);
            }
        }
    }
}

TEST_CASE("Probe volume capture queue: one change reaches a far probe while the seen ones still settle") {
    const std::vector<PvEye> eyes{PvEye{Vec3{0, 0, 0}, Vec3{0, 0, -1}}};
    PvCaptureQueue q;
    q.reset(501);
    for (int i = 0; i < 500; ++i) q.put(i, {0, 0, -5.0f - float(i) * 0.01f}, 40);  // seen and near
    q.put(500, {0, 0, 300}, 40);                                                   // behind and far
    std::vector<PvPick> picks;
    q.pick(eyes, {}, 501, picks);
    for (const PvPick& p : picks) q.done(p.slot);
    for (int c = 1; c < 40; ++c)
        for (int i = 0; i < 501; ++i) q.done(i);
    CHECK(q.pending() == 0);
    q.changed_everywhere();
    int calls = 0;
    bool far_probe = false;
    while (!far_probe && calls < 3000) {
        ++calls;
        q.pick(eyes, {}, 8, picks);
        for (const PvPick& p : picks) {
            q.done(p.slot);
            far_probe = far_probe || p.slot == 500;
        }
    }
    CHECK(calls <= 251);  // ceil(501 / 2): the seen ones alone take 2500 calls
}

TEST_CASE("Probe volume changes: a MeshRenderer written through a mutable reference is seen with nothing else moving") {
    World w;
    std::vector<Entity> meshes;
    for (int i = 0; i < 10000; ++i) {
        meshes.push_back(w.create());
        w.add<MeshRenderer>(meshes.back());
    }
    PvLive live;
    auto reports = [&](bool exact) {
        PvChanges out;
        live.changes(w, out, exact);
        return out.any();
    };
    // The calls until a change is reported (0: none in eight): 10000 meshes are three slices.
    auto calls_to_see = [&] {
        for (int c = 1; c <= 8; ++c)
            if (reports(false)) return c;
        return 0;
    };
    reports(true);  // the first walk only remembers
    CHECK(calls_to_see() == 0);
    const std::vector<void (*)(MeshRenderer&)> writes{
        [](MeshRenderer& r) { r.emissive = Color{1, 0, 0, 1}; },
        [](MeshRenderer& r) { r.emissiveStrength = 5.0f; },
        [](MeshRenderer& r) { r.color = Color{0.2f, 1, 1, 1}; },
        [](MeshRenderer& r) { r.color.a = 0.5f; },
        [](MeshRenderer& r) { r.tint = Color{1, 0.2f, 1, 1}; },
        [](MeshRenderer& r) { r.texture = "other.png"; },
        [](MeshRenderer& r) { r.material = "other.material.json"; },
        [](MeshRenderer& r) { r.mesh = "sphere"; },
        [](MeshRenderer& r) { r.castShadows = false; },
    };
    for (std::size_t n = 0; n < writes.size(); ++n) {
        CAPTURE(n);
        writes[n](*w.get<MeshRenderer>(meshes[9000 - n * 7]));
        const int seen = calls_to_see();
        CHECK(seen >= 1);
        CHECK(seen <= 3);
        CHECK(calls_to_see() == 0);  // taken once
    }
    w.get<MeshRenderer>(meshes[9999])->emissiveStrength = 7.0f;
    CHECK(reports(true));  // exact: every mesh, at once
}

TEST_CASE("Probe volume changes: a Transform written under a drawn pose is seen") {
    World w;
    const Entity parent = w.create(), child = w.create();
    w.set_parent(child, parent);
    w.add<MeshRenderer>(child);
    w.set_drawn_pose(parent, {0, 1, 0}, {0, 0, 0});  // drawn_matrix of the child is then worked out, never cached
    PvLive live;
    PvChanges out;
    live.changes(w, out, false);
    live.changes(w, out, false);
    CHECK_FALSE(out.any());
    w.get<Transform>(child)->position = {3, 0, 0};
    live.changes(w, out, false);
    CHECK(out.any());
}

TEST_CASE("Probe volume causes: what is new, gone or different gives its box, a still scene gives none") {
    PvCauses causes;
    const std::pair<std::uint64_t, PvCause> mesh{7, {1, {0, 0, 0}, {1, 1, 1}, false}};
    const std::pair<std::uint64_t, PvCause> sun{3, {2, {}, {}, true}};
    PvChanges out;
    PvCauses::List now{mesh, sun};
    causes.update(now, out);
    CHECK_FALSE(out.any());  // the first call only remembers
    now = {sun, mesh};       // the order it comes in says nothing
    causes.update(now, out);
    CHECK_FALSE(out.any());
    now = {{7, {3, {5, 0, 0}, {6, 1, 1}, false}}, sun};
    causes.update(now, out);
    CHECK(out.boxes.size() == 2);  // where it was and where it is
    CHECK_FALSE(out.everywhere);
    out = {};
    now = {{7, {3, {5, 0, 0}, {6, 1, 1}, false}}};
    causes.update(now, out);
    CHECK(out.everywhere);
    CHECK(out.boxes.empty());
    out = {};
    causes.clear();
    now.clear();
    causes.update(now, out);
    CHECK_FALSE(out.any());
}
