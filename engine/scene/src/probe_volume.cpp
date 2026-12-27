// M126.2: probe volumes, the placement of the bricks (fa/scene/probe_volume.h).
#include "fa/scene/probe_volume.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <set>
#include <utility>

#include "fa/core/command.h"
#include "fa/core/jobs.h"
#include "fa/scene/bvh.h"

namespace fa {

namespace {

constexpr double kShift = double(kProbeLatticeShift);
constexpr double kMaxLatticeCoord = double(1 << 24);  // lattice coordinates stay far inside int32

std::string number(float v) {
    char buf[32];
    std::snprintf(buf, sizeof buf, "%g", double(v));
    return buf;
}

std::int32_t floor_div(std::int32_t a, std::int32_t b) { return a / b - ((a % b) != 0 && (a < 0) != (b < 0) ? 1 : 0); }

std::int32_t brick_span(int level) { return std::int32_t(kProbeBrickCells) << level; }

// The brick of this origin and level among the bricks as a layout sorts them, or -1.
std::int32_t find_brick(const std::vector<ProbeBrick>& bricks, const ProbeCell& at, int level) {
    const auto it = std::lower_bound(bricks.begin(), bricks.end(), std::pair<ProbeCell, int>{at, level},
                                     [](const ProbeBrick& b, const std::pair<ProbeCell, int>& k) {
                                         return b.at != k.first ? probe_cell_less(b.at, k.first) : int(b.level) < k.second;
                                     });
    return it != bricks.end() && it->at == at && int(it->level) == level ? std::int32_t(it - bricks.begin()) : -1;
}

struct CellLess {
    bool operator()(const ProbeCell& a, const ProbeCell& b) const { return probe_cell_less(a, b); }
};

// The bricks of one attempt: the leaves of the tree, per level.
struct Tree {
    std::set<ProbeCell, CellLess> leaves[kMaxProbeLevel + 1];
    std::size_t count = 0;
};

struct Region {
    double lo[3] = {}, hi[3] = {};
};

struct Builder {
    const ProbePlacement& in;
    const TriBvh& bvh;
    Region region;
    int maxLevel = 0;

    bool in_region(const ProbeCell& at, int level) const {
        const double span = double(brick_span(level));
        for (int a = 0; a < 3; ++a) {
            const double lo = (double(at[std::size_t(a)]) + kShift) * double(in.minSpacing);
            const double hi = (double(at[std::size_t(a)]) + span + kShift) * double(in.minSpacing);
            if (!(lo < region.hi[a] && hi > region.lo[a])) return false;
        }
        return true;
    }

    // Does a triangle lie within `density` of the brick's own cells?
    bool near_geometry(const ProbeCell& at, int level) const {
        const double reach = double(in.density) * double(in.minSpacing) * double(1 << level);
        Vec3 lo, hi;
        float* l = &lo.x;
        float* h = &hi.x;
        for (int a = 0; a < 3; ++a) {
            l[a] = float((double(at[std::size_t(a)]) + kShift) * double(in.minSpacing) - reach);
            h[a] = float((double(at[std::size_t(a)]) + double(brick_span(level)) + kShift) * double(in.minSpacing) +
                         reach);
        }
        return bvh.overlaps_box(lo, hi);
    }

    void split(Tree& t, const ProbeCell& at, int level) const {
        t.leaves[level].erase(at);
        --t.count;
        const std::int32_t half = brick_span(level - 1);
        for (int k = 0; k < 8; ++k) {
            const ProbeCell c{at[0] + (k & 1) * half, at[1] + ((k >> 1) & 1) * half, at[2] + ((k >> 2) & 1) * half};
            if (!in_region(c, level - 1)) continue;
            t.leaves[level - 1].insert(c);
            ++t.count;
        }
    }

    // The bricks refined down to `finest` and balanced; false when they are more than a volume may have.
    Result<bool> build(int finest, const std::vector<ProbeCell>& roots, Tree& t) const {
        for (const ProbeCell& r : roots) {
            t.leaves[maxLevel].insert(r);
            ++t.count;
        }
        for (int level = maxLevel; level > finest; --level) {
            const std::vector<ProbeCell> at(t.leaves[level].begin(), t.leaves[level].end());
            std::vector<std::uint8_t> near(at.size(), 0);
            if (auto r = jobs::parallel_for("probe placement", at.size(), 16,
                                            [&](const jobs::Chunk& c) {
                                                for (std::size_t i = c.begin; i < c.end; ++i)
                                                    near[i] = near_geometry(at[i], level) ? 1 : 0;
                                            });
                !r)
                return r.error();
            for (std::size_t i = 0; i < at.size(); ++i) {
                if (!near[i]) continue;
                split(t, at[i], level);
                if (t.count > kMaxVolumeBricks) return false;
            }
        }
        // Balance: a brick beside one two or more levels coarser splits the coarse one, finest first, so what a split creates
        // is looked at when its level comes.
        for (int level = finest; level + 2 <= maxLevel; ++level) {
            const std::vector<ProbeCell> at(t.leaves[level].begin(), t.leaves[level].end());
            const std::int32_t span = brick_span(level);
            for (const ProbeCell& b : at) {
                for (int k = 0; k < 27; ++k) {
                    if (k == 13) continue;  // the brick itself
                    const ProbeCell n{b[0] + (k % 3 - 1) * span, b[1] + (k / 3 % 3 - 1) * span,
                                      b[2] + (k / 9 - 1) * span};
                    for (int m = maxLevel; m >= level + 2; --m) {
                        const std::int32_t s = brick_span(m);
                        const ProbeCell o{floor_div(n[0], s) * s, floor_div(n[1], s) * s, floor_div(n[2], s) * s};
                        // splitting puts the part that holds n one level down, where the next turn of this loop looks
                        if (t.leaves[m].count(o) != 0) split(t, o, m);
                    }
                    if (t.count > kMaxVolumeBricks) return false;
                }
            }
        }
        return true;
    }
};

// The bricks of the tree with their probes, shared ones once; false when the probes are more than a volume may have.
bool number_probes(const Tree& t, int maxLevel, ProbeBrickLayout& out) {
    for (int level = 0; level <= maxLevel; ++level) {
        for (const ProbeCell& at : t.leaves[level]) {
            ProbeBrick b;
            b.at = at;
            b.level = std::uint8_t(level);
            out.bricks.push_back(b);
        }
    }
    std::sort(out.bricks.begin(), out.bricks.end(), [](const ProbeBrick& a, const ProbeBrick& b) {
        return a.at != b.at ? probe_cell_less(a.at, b.at) : a.level < b.level;
    });
    struct Use {
        ProbeCell cell;
        std::uint32_t slot;  // brick * 64 + probe
    };
    std::vector<Use> uses;
    uses.reserve(out.bricks.size() * kProbeBrickProbes);
    for (std::size_t i = 0; i < out.bricks.size(); ++i) {
        const ProbeBrick& b = out.bricks[i];
        const std::int32_t step = std::int32_t(1) << b.level;
        for (int k = 0; k < kProbeBrickProbes; ++k)
            uses.push_back({{b.at[0] + (k % 4) * step, b.at[1] + (k / 4 % 4) * step, b.at[2] + (k / 16) * step},
                            std::uint32_t(i * kProbeBrickProbes + std::size_t(k))});
    }
    std::sort(uses.begin(), uses.end(), [](const Use& a, const Use& b) {
        return a.cell != b.cell ? probe_cell_less(a.cell, b.cell) : a.slot < b.slot;
    });
    for (std::size_t u = 0; u < uses.size(); ++u) {
        if (u == 0 || uses[u].cell != uses[u - 1].cell) {
            if (out.probes.size() == kMaxVolumeProbes) return false;
            out.probes.push_back(uses[u].cell);
            out.levels.push_back(std::uint8_t(maxLevel));
        }
        ProbeBrick& b = out.bricks[uses[u].slot / kProbeBrickProbes];
        b.probes[uses[u].slot % kProbeBrickProbes] = std::uint32_t(out.probes.size() - 1);
        out.levels.back() = std::min(out.levels.back(), b.level);
    }
    return true;
}

}  // namespace

Result<int> probe_volume_levels(float minSpacing, float maxSpacing) {
    if (!std::isfinite(minSpacing) || minSpacing < 0.25f || minSpacing > 100.0f)
        return make_error("ProbeVolume.minSpacing " + number(minSpacing) + " is not between 0.25 and 100 metres",
                          "set minSpacing to the distance between probes near walls, for example 1");
    int below = -1;
    for (int k = 0; k <= kMaxProbeLevel; ++k) {
        const float s = minSpacing * float(1 << k);
        if (std::isfinite(maxSpacing) && std::fabs(maxSpacing - s) <= 1e-4f * s) return k;
        if (maxSpacing > s) below = k;
    }
    std::string use;
    if (below < 0)
        use = "use " + number(minSpacing) + " (one level) or " + number(minSpacing * 2.0f);
    else if (below == kMaxProbeLevel)
        use = "use at most " + number(minSpacing * float(1 << kMaxProbeLevel)) + " (64 times minSpacing)";
    else
        use = "use " + number(minSpacing * float(1 << below)) + " or " + number(minSpacing * float(2 << below));
    return make_error("ProbeVolume.maxSpacing " + number(maxSpacing) + " is not minSpacing " + number(minSpacing) +
                          " times a power of two (1, 2, 4 ... 64)",
                      use);
}

Vec3 ProbeBrickLayout::position(const ProbeCell& c) const {
    return {float((double(c[0]) + kShift) * double(minSpacing)), float((double(c[1]) + kShift) * double(minSpacing)),
            float((double(c[2]) + kShift) * double(minSpacing))};
}

Result<ProbeBrickLayout> place_probe_bricks(const ProbePlacement& in) {
    auto levels = probe_volume_levels(in.minSpacing, in.maxSpacing);
    if (!levels) return levels.error();
    if (!std::isfinite(in.density) || in.density < 0.0f || in.density > 8.0f)
        return make_error("ProbeVolume.density " + number(in.density) + " is not between 0 and 8 cells",
                          "1 is usual: a brick splits while geometry lies within one of its cells");
    if (in.triangles.size() % 3 != 0)
        return make_error("the triangles of a probe volume are not three corners each", "pass whole triangles");
    const int maxLevel = levels.value();
    ProbeBrickLayout out;
    out.minSpacing = in.minSpacing;
    out.maxLevel = maxLevel;

    std::vector<Vec3> tris;
    tris.reserve(in.triangles.size());
    std::size_t skipped = 0;
    Region receivers;
    for (std::size_t i = 0; i + 3 <= in.triangles.size(); i += 3) {
        bool finite = true;
        for (std::size_t k = 0; k < 3; ++k) {
            const Vec3& v = in.triangles[i + k];
            finite = finite && std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z);
        }
        if (!finite) {
            ++skipped;
            continue;
        }
        for (std::size_t k = 0; k < 3; ++k) {
            const Vec3& v = in.triangles[i + k];
            const double p[3] = {double(v.x), double(v.y), double(v.z)};
            for (int a = 0; a < 3; ++a) {
                receivers.lo[a] = tris.empty() ? p[a] : std::min(receivers.lo[a], p[a]);
                receivers.hi[a] = tris.empty() ? p[a] : std::max(receivers.hi[a], p[a]);
            }
            tris.push_back(v);
        }
    }
    if (skipped > 0)
        out.warnings.push_back(std::to_string(skipped) +
                               " triangles with a corner that is not a number are not counted");
    if (tris.empty()) {
        out.warnings.push_back("no static geometry receives light, so the volume places no probes: a static "
                               "MeshRenderer with receiveGI and contributeGI on places them");
        return out;
    }

    // Where bricks may be: within one coarse cell of the geometry, and inside the volume's box.
    const double coarse = double(in.minSpacing) * double(1 << maxLevel);
    Region region;
    for (int a = 0; a < 3; ++a) {
        region.lo[a] = receivers.lo[a] - coarse;
        region.hi[a] = receivers.hi[a] + coarse;
    }
    if (!in.fitReceivers) {
        const float lo[3] = {in.boxMin.x, in.boxMin.y, in.boxMin.z}, hi[3] = {in.boxMax.x, in.boxMax.y, in.boxMax.z};
        for (int a = 0; a < 3; ++a) {
            if (!std::isfinite(lo[a]) || !std::isfinite(hi[a]) || hi[a] < lo[a])
                return make_error("the box of the probe volume is not a box",
                                  "set ProbeVolume.size to numbers of 0 or more, or turn fitScene on");
            region.lo[a] = std::max(region.lo[a], double(lo[a]));
            region.hi[a] = std::min(region.hi[a], double(std::max(hi[a], lo[a] + 0.001f * in.minSpacing)));
            if (!(region.hi[a] > region.lo[a])) {
                out.warnings.push_back("the box of the volume has no static geometry that receives light within one "
                                       "coarse cell (maxSpacing), so it places no probes: move or grow the box, or "
                                       "turn fitScene on");
                return out;
            }
        }
    }

    // The coarsest bricks that cover the region.
    std::int64_t first[3], count[3];
    std::uint64_t total = 1;
    const std::int32_t span = brick_span(maxLevel);
    for (int a = 0; a < 3; ++a) {
        const double lo = region.lo[a] / double(in.minSpacing) - kShift,
                     hi = region.hi[a] / double(in.minSpacing) - kShift;
        if (!(lo > -kMaxLatticeCoord && hi < kMaxLatticeCoord))
            return make_error("the probe volume reaches more than 16 million probe spacings from the world's origin",
                              "raise ProbeVolume.minSpacing, or keep the level near the origin");
        first[a] = std::int64_t(std::floor(lo / double(span)));
        count[a] = std::max<std::int64_t>(1, std::int64_t(std::ceil(hi / double(span))) - first[a]);
        const std::uint64_t n = std::uint64_t(count[a]);
        total = total > kMaxVolumeBricks || n > kMaxVolumeBricks ? std::uint64_t(kMaxVolumeBricks) + 1 : total * n;
    }
    const std::string tooMany = "the probe volume needs more than 4096 bricks or 65536 probes even with every probe " +
                                number(in.maxSpacing) + " m apart";
    const std::string tooManyHint = "raise maxSpacing (and minSpacing), or make the volume smaller (fitScene false "
                                    "with a size)";
    if (total > kMaxVolumeBricks) return make_error(tooMany, tooManyHint);

    TriBvh bvh;
    if (!bvh.build(std::move(tris), command_cancel_flag()))
        return make_error("cancelled", "the probe placement was cancelled");
    Builder builder{in, bvh, region, maxLevel};
    std::vector<ProbeCell> roots;
    for (std::int64_t z = 0; z < count[2]; ++z)
        for (std::int64_t y = 0; y < count[1]; ++y)
            for (std::int64_t x = 0; x < count[0]; ++x) {
                const ProbeCell at{std::int32_t((first[0] + x) * span), std::int32_t((first[1] + y) * span),
                                   std::int32_t((first[2] + z) * span)};
                if (builder.in_region(at, maxLevel)) roots.push_back(at);
            }

    for (int finest = 0; finest <= maxLevel; ++finest) {
        Tree tree;
        auto fits = builder.build(finest, roots, tree);
        if (!fits) return fits.error();
        if (!fits.value()) continue;
        ProbeBrickLayout attempt = out;
        if (!number_probes(tree, maxLevel, attempt)) continue;
        attempt.finestLevel = finest;
        if (finest > 0)
            attempt.warnings.push_back(
                "minSpacing " + number(in.minSpacing) +
                " does not fit in the limits of a volume (4096 bricks, 65536 probes): the finest probes are " +
                number(attempt.spacing(finest)) + " m apart. Set minSpacing to " + number(attempt.spacing(finest)) +
                ", or make the volume smaller.");
        return attempt;
    }
    return make_error(tooMany, tooManyHint);
}

// ---- the baked volume ----------------------------------------------------------------------------------------------------------------

Vec3 ProbeVolumeData::position(std::size_t probe) const {
    ProbeBrickLayout l;
    l.minSpacing = minSpacing;
    const Vec3 p = l.position(cells[probe]);
    return probe < offsets.size() ? p + offsets[probe] : p;
}

std::size_t ProbeVolumeData::invalid_count() const {
    return std::size_t(std::count(valid.begin(), valid.end(), std::uint8_t(0)));
}

std::size_t ProbeVolumeData::moved_count() const {
    std::size_t n = 0;
    for (const Vec3& o : offsets)
        if (o.x != 0.0f || o.y != 0.0f || o.z != 0.0f) ++n;
    return n;
}

bool ProbeVolumeData::consistent() const {
    const std::size_t n = cells.size();
    if (levels.size() != n || offsets.size() != n || valid.size() != n || sh.size() != n * sets() ||
        sky.size() != (skySeparate ? n : 0) || depth.size() != n * std::size_t(kProbeDepthFloats))
        return false;
    for (const ProbeBrick& b : bricks) {
        if (int(b.level) > maxLevel) return false;
        for (std::uint32_t p : b.probes)
            if (p >= n) return false;
    }
    return true;
}

void ProbeVolumeData::find_bounds() {
    boundsLo = {1.0f, 1.0f, 1.0f};
    boundsHi = {};
    for (std::size_t i = 0; i < bricks.size(); ++i) {
        const ProbeBrick& b = bricks[i];
        float lo[3], hi[3];
        for (std::size_t a = 0; a < 3; ++a) {
            lo[a] = float((double(b.at[a]) + kShift) * double(minSpacing));
            hi[a] = float((double(b.at[a]) + double(brick_span(b.level)) + kShift) * double(minSpacing));
        }
        if (i == 0) {
            boundsLo = {lo[0], lo[1], lo[2]};
            boundsHi = {hi[0], hi[1], hi[2]};
        } else {
            boundsLo = {std::min(boundsLo.x, lo[0]), std::min(boundsLo.y, lo[1]), std::min(boundsLo.z, lo[2])};
            boundsHi = {std::max(boundsHi.x, hi[0]), std::max(boundsHi.y, hi[1]), std::max(boundsHi.z, hi[2])};
        }
    }
}

std::int32_t ProbeVolumeData::brick_at(Vec3 p) const {
    if (!(minSpacing > 0.0f)) return -1;
    ProbeCell n{};
    const float v[3] = {p.x, p.y, p.z};
    for (int a = 0; a < 3; ++a) {
        const double g = double(v[a]) / double(minSpacing) - kShift;
        if (!(g > -kMaxLatticeCoord && g < kMaxLatticeCoord)) return -1;
        n[std::size_t(a)] = std::int32_t(std::floor(g));
    }
    for (int level = 0; level <= std::min(maxLevel, kMaxProbeLevel); ++level) {
        const std::int32_t s = brick_span(level);
        const ProbeCell at{floor_div(n[0], s) * s, floor_div(n[1], s) * s, floor_div(n[2], s) * s};
        if (const std::int32_t found = find_brick(bricks, at, level); found >= 0) return found;
    }
    return -1;
}

std::size_t ProbeVolumeData::bricks_near(Vec3 p, std::array<ProbeNearBrick, kMaxNearBricks>& out) const {
    if (!(minSpacing > 0.0f)) return 0;
    if (boundsLo.x <= boundsHi.x) {  // farther than the largest cell from every brick
        const float reach = spacing(std::min(maxLevel, kMaxProbeLevel));
        if (p.x < boundsLo.x - reach || p.y < boundsLo.y - reach || p.z < boundsLo.z - reach ||
            p.x > boundsHi.x + reach || p.y > boundsHi.y + reach || p.z > boundsHi.z + reach)
            return 0;
    }
    double g[3];  // lattice units
    const float v[3] = {p.x, p.y, p.z};
    for (int a = 0; a < 3; ++a) {
        g[a] = double(v[a]) / double(minSpacing) - kShift;
        if (!(g[a] > -kMaxLatticeCoord && g[a] < kMaxLatticeCoord)) return 0;
    }
    std::size_t count = 0;
    for (int level = 0; level <= std::min(maxLevel, kMaxProbeLevel); ++level) {
        const std::int32_t s = brick_span(level);
        const double cell = double(1 << level);
        std::int32_t origin[3][2];
        int n[3];
        for (int a = 0; a < 3; ++a) {  // a brick spans three cells: one cell each way is two bricks at most
            origin[a][0] = floor_div(std::int32_t(std::floor(g[a] - cell)), s) * s;
            origin[a][1] = floor_div(std::int32_t(std::floor(g[a] + cell)), s) * s;
            n[a] = origin[a][0] == origin[a][1] ? 1 : 2;
        }
        for (int k = 0; k < n[0] * n[1] * n[2]; ++k) {
            const ProbeCell at{origin[0][k % n[0]], origin[1][(k / n[0]) % n[1]], origin[2][k / (n[0] * n[1])]};
            const std::int32_t found = find_brick(bricks, at, level);
            if (found < 0) continue;
            double d2 = 0;
            float nearest[3];
            for (int a = 0; a < 3; ++a) {
                const double lo = double(at[std::size_t(a)]);
                const double q = std::clamp(g[a], lo, lo + double(s));
                d2 += (g[a] - q) * (g[a] - q);
                nearest[a] = float((q + kShift) * double(minSpacing));
            }
            const double weight = 1.0 - std::sqrt(d2) / cell;
            if (weight > 0.0) out[count++] = {found, {nearest[0], nearest[1], nearest[2]}, float(weight)};
        }
    }
    return count;
}

Vec3 probe_oct_decode(Vec2 e) {
    const float x = e.x, z = e.y;
    const float y = 1.0f - std::fabs(x) - std::fabs(z);
    float px = x, pz = z;
    if (y < 0.0f) {
        px = (1.0f - std::fabs(z)) * (x >= 0.0f ? 1.0f : -1.0f);
        pz = (1.0f - std::fabs(x)) * (z >= 0.0f ? 1.0f : -1.0f);
    }
    const float len = std::sqrt(px * px + y * y + pz * pz);
    return len > 0.0f ? Vec3{px / len, y / len, pz / len} : Vec3{0.0f, 1.0f, 0.0f};
}

Vec2 probe_oct_encode(Vec3 d) {
    const float sum = std::fabs(d.x) + std::fabs(d.y) + std::fabs(d.z);
    if (!(sum > 0.0f)) return Vec2{0.0f, 0.0f};
    float x = d.x / sum, z = d.z / sum;
    if (d.y < 0.0f) {
        const float nx = (1.0f - std::fabs(z)) * (x >= 0.0f ? 1.0f : -1.0f);
        const float nz = (1.0f - std::fabs(x)) * (z >= 0.0f ? 1.0f : -1.0f);
        x = nx;
        z = nz;
    }
    return Vec2{x, z};
}

}  // namespace fa
