// M126.2b: probe volumes on the GPU, the pure part (probe_volume_gpu.h).
#include "fa/core/features.h"
#include "probe_volume_gpu.h"

#include <algorithm>
#include <cmath>
#include <limits>
#include <map>
#include <tuple>

#include "render_jobs.h"

#ifdef __APPLE__
#include <TargetConditionals.h>
#endif

namespace fa::render {

namespace {

std::int32_t floor_to(std::int32_t v, std::int32_t s) { return (v >= 0 ? v / s : -((-v + s - 1) / s)) * s; }

std::int32_t span_of(int level) { return std::int32_t(kProbeBrickCells) << level; }

float ramp(float edge, float v) {
    const float t = saturate(v / edge);
    return t * t * (3.0f - 2.0f * t);
}

}  // namespace

int probe_volume_pool_limit(int asked) {
#if defined(__ANDROID__) || defined(__EMSCRIPTEN__) || (defined(TARGET_OS_IPHONE) && TARGET_OS_IPHONE)
    const int platform = kPvPoolMobile;
#else
    const int platform = kPvPoolDesktop;
#endif
    return asked <= 0 ? platform : std::min(asked, platform);
}

int probe_volume_pool_size(std::uint64_t probes, int limit) {
    const std::uint64_t steps = std::max<std::uint64_t>(1, (probes + kPvPoolStep - 1) / kPvPoolStep);
    return int(std::min<std::uint64_t>(steps * kPvPoolStep, std::uint64_t(std::max(limit, 1))));
}

int probe_volume_block_rows(int pool) { return (kPvFirstBlock + pool + kGiBlocksPerRow - 1) / kGiBlocksPerRow; }

int probe_volume_atlas_height(int pool) { return kProbeAtlasSize + probe_volume_block_rows(pool) * kGiBlockH; }

int probe_volume_source_height(int pool, bool hours) {
    return (pool + kGiBlocksPerRow - 1) / kGiBlocksPerRow * kGiBlockH * (hours ? 2 : 1);
}

GiTexel probe_volume_source_origin(int slot, int pool, bool hours) {
    GiTexel t{slot % kGiBlocksPerRow * kGiBlockW, slot / kGiBlocksPerRow * kGiBlockH};
    if (hours) t.y += probe_volume_source_height(pool, false);
    return t;
}

// ---- blocks -----------------------------------------------------------------------------------------------------------------------

void probe_volume_block(const ProbeVolumeData& v, std::size_t probe, float* out) {
    std::fill(out, out + kPvBlockFloats, 0.0f);
    const float* depth = v.depth.data() + probe * std::size_t(kProbeDepthFloats);
    constexpr int last = kProbeDepthTexels - 1;
    for (int y = 0; y < kProbeDepthTexels + 2; ++y) {
        for (int x = 0; x < kProbeDepthTexels + 2; ++x) {
            int i = x - 1, j = y - 1;
            if (i < 0 ||
                i > last) {  // past a side edge: the same edge, mirrored along it (as the CPU reading folds it)
                i = i < 0 ? 0 : last;
                j = last - j;
            }
            if (j < 0 || j > last) {
                j = j < 0 ? 0 : last;
                i = last - i;
            }
            float* t = out + 4 * (y * kGiBlockW + x);
            t[0] = depth[2 * (j * kProbeDepthTexels + i)];
            t[1] = depth[2 * (j * kProbeDepthTexels + i) + 1];
        }
    }
    float* row = out + 4 * ((kGiBlockH - 1) * kGiBlockW);
    const ShL2& sh = v.sh[probe * v.sets()];
    for (std::size_t k = 0; k < 9; ++k) {
        row[4 * k + 0] = sh.c[k].x;
        row[4 * k + 1] = sh.c[k].y;
        row[4 * k + 2] = sh.c[k].z;
        row[4 * k + 3] = v.skySeparate ? v.sky[probe][k] : 0.0f;
    }
    const Vec3 offset = probe < v.offsets.size() ? v.offsets[probe] : Vec3{};
    row[36] = offset.x;
    row[37] = offset.y;
    row[38] = offset.z;
    row[39] = 1.0f;
}

void probe_volume_hour_block(const ProbeVolumeData& v, std::size_t probe, float* out) {
    std::fill(out, out + kPvBlockFloats, 0.0f);
    const std::size_t sets = v.sets();
    for (std::size_t s = 1; s < sets && s <= std::size_t(kGiBlockH); ++s) {
        const ShL2& sh = v.sh[probe * sets + s];
        float* row = out + 4 * ((s - 1) * std::size_t(kGiBlockW));
        for (std::size_t k = 0; k < 9; ++k) {
            row[4 * k + 0] = sh.c[k].x;
            row[4 * k + 1] = sh.c[k].y;
            row[4 * k + 2] = sh.c[k].z;
        }
    }
}

ShL2 probe_volume_resolve(const ProbeVolumeData& v, std::size_t probe, const ProbeHourBlend& hours,
                          const ProbeSkyTransfer* sky) {
    const std::size_t sets = v.sets();
    const ShL2& a = v.sh[probe * sets + std::min(hours.first, sets - 1)];
    const ShL2& b = v.sh[probe * sets + std::min(hours.second, sets - 1)];
    ShL2 out;
    for (int n = 0; n < 9; ++n) out.c[n] = a.c[n] + (b.c[n] - a.c[n]) * hours.t;
    if (v.skySeparate && sky != nullptr) {
        const ShL2 open = sky->apply(v.sky[probe]);
        for (int n = 0; n < 9; ++n) out.c[n] += open.c[n];
    }
    return out;
}

void probe_volume_pack_sh(const ShL2& sh, float* row) {
    for (int i = 0; i < 4 * kPvShTexels; ++i) row[i] = i < 27 ? sh.c[i / 3][i % 3] : 0.0f;
}

// ---- the table --------------------------------------------------------------------------------------------------------------------

namespace {

struct TableBuilder {
    const std::vector<PvBrick>& bricks;
    PvTable& out;
    std::vector<int> record;                // texel of each brick's record
    std::map<std::vector<int>, int> lists;  // the lists written
    std::vector<std::vector<int>> scratch;  // candidates, one buffer per depth

    // The builder measures in HALF lattice units: an empty node may split once below level 0, to cells of one and a half.
    // True when the brick, grown by a cell of its own, reaches the node.
    bool reaches(int brick, const ProbeCell& org, std::int32_t size) const {
        const PvBrick& b = bricks[std::size_t(brick)];
        const std::int32_t reach = std::int32_t(2) << b.level;
        for (std::size_t a = 0; a < 3; ++a) {
            if (!(2 * b.at[a] - reach < org[a] + size && 2 * (b.at[a] + span_of(b.level)) + reach > org[a]))
                return false;
        }
        return true;
    }

    int texel_count() const { return int(out.texels.size() / 4); }

    void push(float x, float y, float z, float w) {
        out.texels.push_back(x);
        out.texels.push_back(y);
        out.texels.push_back(z);
        out.texels.push_back(w);
    }

    int list(const std::vector<int>& cands) {
        if (const auto found = lists.find(cands); found != lists.end()) return found->second;
        const int at = texel_count();
        push(-1.0f, float(cands.size()), 0.0f, 0.0f);
        // Finest first, as sample_probe_volume reads them: of two that pull the same, the first gives the spacing.
        std::vector<int> order = cands;
        std::stable_sort(order.begin(), order.end(),
                         [this](int a, int b) { return bricks[std::size_t(a)].level < bricks[std::size_t(b)].level; });
        float r[kPvMaxNearList] = {};
        for (std::size_t i = 0; i < order.size(); ++i) r[i] = float(record[std::size_t(order[i])]);
        static_assert(kPvMaxNearList == 8);
        push(r[0], r[1], r[2], r[3]);
        push(r[4], r[5], r[6], r[7]);
        lists.emplace(cands, at);
        ++out.lists;
        return at;
    }

    // The entry of the node of level `level` (-1 and up) at `org` (half units): 0 nothing, +n a node at texel n, -n a record at texel n.
    int build(int level, const ProbeCell& org, std::size_t depth) {
        if (scratch[depth].empty()) return 0;
        const std::int32_t size = std::int32_t(kProbeBrickCells) << (level + 1);
        bool inside = false;
        for (int c : scratch[depth]) {
            const PvBrick& b = bricks[std::size_t(c)];
            bool contains = 2 * span_of(b.level) >= size, contained = 2 * span_of(b.level) < size;
            for (std::size_t a = 0; a < 3; ++a) {
                contains = contains && org[a] >= 2 * b.at[a] && org[a] + size <= 2 * (b.at[a] + span_of(b.level));
                contained = contained && 2 * b.at[a] >= org[a] && 2 * b.at[a] < org[a] + size;
            }
            if (contains) return -record[std::size_t(c)];
            inside = inside || contained;
        }
        if (!inside) {
            std::vector<int>& cands = scratch[depth];
            if (cands.size() > std::size_t(kPvMaxNearList) && level < 0) {  // the nearest to the node's centre
                auto away = [&](int c) {
                    const PvBrick& b = bricks[std::size_t(c)];
                    double d2 = 0;
                    for (std::size_t a = 0; a < 3; ++a) {
                        const double p = double(org[a]) + 0.5 * double(size);
                        const double q = std::clamp(p, 2.0 * double(b.at[a]), 2.0 * double(b.at[a] + span_of(b.level)));
                        d2 += (p - q) * (p - q);
                    }
                    return d2;
                };
                std::stable_sort(cands.begin(), cands.end(), [&](int a, int b) { return away(a) < away(b); });
                cands.resize(std::size_t(kPvMaxNearList));
                std::sort(cands.begin(), cands.end());
            }
            if (cands.size() <= std::size_t(kPvMaxNearList)) return -list(cands);
        }
        if (level < 0) return 0;  // a brick inside the smallest node: bricks that overlap, which there are none of
        const std::int32_t half = size / 2;
        int child[8];
        for (int i = 0; i < 8; ++i) {
            const ProbeCell at{org[0] + (i & 1) * half, org[1] + ((i >> 1) & 1) * half, org[2] + ((i >> 2) & 1) * half};
            std::vector<int>& sub = scratch[depth + 1];
            sub.clear();
            for (int c : scratch[depth])
                if (reaches(c, at, half)) sub.push_back(c);
            child[i] = build(level - 1, at, depth + 1);
        }
        if (std::all_of(child, child + 8, [&](int e) { return e == child[0]; })) {
            // Nothing, or one list for the whole node: the eight say the same.
            if (child[0] == 0 || (child[0] < 0 && out.texels[std::size_t(-child[0]) * 4] < 0.0f)) return child[0];
        }
        const int at = texel_count();
        for (int i = 0; i < 8; ++i) out.texels.push_back(float(child[i]));
        return at;
    }
};

}  // namespace

PvTable build_probe_table(const std::vector<PvBrick>& bricks, int maxLevel) {
    PvTable out;
    if (bricks.empty()) return out;
    maxLevel = std::clamp(maxLevel, 0, kMaxProbeLevel);
    ProbeCell lo = bricks[0].at, hi = bricks[0].at;
    for (const PvBrick& b : bricks) {
        for (std::size_t a = 0; a < 3; ++a) {
            lo[a] = std::min(lo[a], b.at[a]);
            hi[a] = std::max(hi[a], b.at[a] + span_of(b.level));
        }
    }
    const std::int32_t reach = std::int32_t(1) << maxLevel;
    for (std::size_t a = 0; a < 3; ++a) {
        out.lo[a] = lo[a] - reach;
        out.hi[a] = hi[a] + reach;
    }
    std::int64_t cells = 0;
    for (out.rootLevel = maxLevel;; ++out.rootLevel) {
        const std::int32_t e = span_of(out.rootLevel);
        cells = 1;
        for (std::size_t a = 0; a < 3; ++a) {
            out.origin[a] = floor_to(out.lo[a], e);
            out.dims[a] = int((std::int64_t(out.hi[a]) - out.origin[a] + e - 1) / e);
            cells = std::min<std::int64_t>(cells * out.dims[a], std::int64_t(1) << 40);
        }
        if (cells <= kPvMaxRootCells || out.rootLevel >= 24) break;
    }
    const std::int32_t e = span_of(out.rootLevel);
    const std::size_t root = std::size_t((cells + 3) / 4);
    out.texels.assign(root * 4, 0.0f);

    TableBuilder b{bricks, out, {}, {}, {}};
    b.scratch.resize(std::size_t(out.rootLevel) + 3);
    b.record.reserve(bricks.size());
    for (const PvBrick& brick : bricks) {
        b.record.push_back(b.texel_count());
        b.push(float(brick.level + brick.flags), float(brick.at[0] - out.origin[0]), float(brick.at[1] - out.origin[1]),
               float(brick.at[2] - out.origin[2]));
        for (int k = 0; k < kProbeBrickProbes; ++k) out.texels.push_back(float(brick.blocks[std::size_t(k)]));
    }
    out.bricks = int(bricks.size());
    // The root cells each brick reaches.
    std::vector<std::vector<int>> per(static_cast<std::size_t>(cells));
    for (std::size_t i = 0; i < bricks.size(); ++i) {
        const PvBrick& brick = bricks[i];
        const std::int32_t r = std::int32_t(1) << brick.level;
        int from[3], to[3];
        for (std::size_t a = 0; a < 3; ++a) {
            from[a] = std::max(0, int((floor_to(brick.at[a] - r, e) - out.origin[a]) / e));
            to[a] = std::min(out.dims[a] - 1,
                             int((floor_to(brick.at[a] + span_of(brick.level) + r - 1, e) - out.origin[a]) / e));
        }
        for (int z = from[2]; z <= to[2]; ++z)
            for (int y = from[1]; y <= to[1]; ++y)
                for (int x = from[0]; x <= to[0]; ++x)
                    per[std::size_t(x) +
                        std::size_t(out.dims[0]) * (std::size_t(y) + std::size_t(out.dims[1]) * std::size_t(z))]
                        .push_back(int(i));
    }
    for (std::size_t c = 0; c < per.size(); ++c) {
        if (per[c].empty()) continue;
        const std::size_t dx = std::size_t(out.dims[0]), dy = std::size_t(out.dims[1]);
        const ProbeCell at{2 * (out.origin[0] + std::int32_t(c % dx) * e),
                           2 * (out.origin[1] + std::int32_t(c / dx % dy) * e),
                           2 * (out.origin[2] + std::int32_t(c / (dx * dy)) * e)};
        b.scratch[0] = per[c];
        const int entry = b.build(out.rootLevel, at, 0);
        out.texels[c] = float(entry);
    }
    return out;
}

int probe_table_find(const PvTable& table, double x, double y, double z) {
    if (table.empty()) return 0;
    const double e = double(span_of(table.rootLevel));
    const double rel[3] = {x - table.origin[0], y - table.origin[1], z - table.origin[2]};
    int cell[3];
    for (int a = 0; a < 3; ++a) {
        const double c = std::floor(rel[a] / e);
        if (!(c >= 0.0 && c < double(table.dims[std::size_t(a)]))) return 0;
        cell[a] = int(c);
    }
    int code = int(table.texels[std::size_t(cell[0] + table.dims[0] * (cell[1] + table.dims[1] * cell[2]))]);
    double org[3] = {cell[0] * e, cell[1] * e, cell[2] * e};
    double half = e;
    for (int depth = 0; code > 0 && depth < 32; ++depth) {
        half *= 0.5;
        int child = 0;
        for (int a = 0; a < 3; ++a) {
            if (rel[a] >= org[a] + half) {
                org[a] += half;
                child |= 1 << a;
            }
        }
        code = int(table.texels[std::size_t(code) * 4 + std::size_t(child)]);
    }
    return code < 0 ? -code : 0;
}

// ---- reading, as the shader does it ---------------------------------------------------------------------------------------------

PvSample probe_table_sample(const PvTable& table, const PvBlocks& blocks, float minSpacing, float maxDistance, Vec3 p,
                            const Vec3* normal, const Vec3* view) {
    PvSample out;
    if (table.empty() || !(minSpacing > 0.0f)) return out;
    const float world[3] = {p.x, p.y, p.z};
    double g[3];  // lattice units, from the table's origin
    for (int a = 0; a < 3; ++a)
        g[a] =
            double(world[a]) / double(minSpacing) - double(kProbeLatticeShift) - double(table.origin[std::size_t(a)]);
    double at[3];  // the same from the lattice's start, which is what the walk takes
    for (int a = 0; a < 3; ++a) at[a] = double(world[a]) / double(minSpacing) - double(kProbeLatticeShift);
    const int rec = probe_table_find(table, at[0], at[1], at[2]);
    if (rec == 0) return out;
    // The point the probes see: pushed off the surface, in lattice units.
    float seen[3] = {float(g[0]), float(g[1]), float(g[2])};
    if (normal != nullptr) {
        const Vec3 v = view != nullptr ? *view : *normal;
        const Vec3 push = (*normal * 0.8f + v * 0.2f) * 0.2f;
        seen[0] += push.x;
        seen[1] += push.y;
        seen[2] += push.z;
    }
    const float* head = table.texels.data() + std::size_t(rec) * 4;
    const bool list = head[0] < 0.0f;
    const int count = list ? std::min(int(head[1]), kPvMaxNearList) : 1;
    ShL2 sum;
    float weights = 0, pulls = 0, reach = 0, strongest = 0;
    for (int i = 0; i < count; ++i) {
        const int brickRec = list ? int(head[4 + i]) : rec;
        const float* brick = table.texels.data() + std::size_t(brickRec) * 4;
        const int code = int(brick[0]);
        const int level = code & 15;
        const float cell = float(1 << level);
        const bool open = !list && (code & kPvBrickOpen) != 0;  // a listed brick is read from up to a cell outside
        const bool still = (code & kPvBrickStill) != 0;
        float spot[3] = {float(g[0]), float(g[1]), float(g[2])};
        float within = 1.0f, pull = 1.0f;
        if (list) {
            float d2 = 0;
            for (int a = 0; a < 3; ++a) {
                const float q = std::clamp(spot[a], brick[1 + a], brick[1 + a] + float(kProbeBrickCells) * cell);
                d2 += (spot[a] - q) * (spot[a] - q);
                spot[a] = q;
            }
            within = 1.0f - std::sqrt(d2) / cell;
            if (!(within > 0.0f)) continue;
            const float away = 1.0f - within;
            pull = within / std::max(away * away, 1e-10f);
        } else {
            out.spacing = minSpacing * cell;
        }
        reach = std::max(reach, within);
        pulls += pull;
        int i0[3];
        float f[3];
        for (int a = 0; a < 3; ++a) {
            const float local = (spot[a] - brick[1 + a]) / cell;
            i0[a] = std::clamp(int(std::floor(local)), 0, kProbeBrickCells - 1);
            f[a] = saturate(local - float(i0[a]));
        }
        ShL2 here;
        float total = 0;
        int used = 0;
        for (int k = 0; k < 8; ++k) {
            const int d[3] = {k & 1, (k >> 1) & 1, (k >> 2) & 1};
            float w = (d[0] ? f[0] : 1.0f - f[0]) * (d[1] ? f[1] : 1.0f - f[1]) * (d[2] ? f[2] : 1.0f - f[2]);
            if (!(w > 0.0f)) continue;
            const int x = i0[0] + d[0], y = i0[1] + d[1], z = i0[2] + d[2];
            const int block = int(brick[4 + x + 4 * y + 16 * z]);
            if (block < 0) continue;
            static constexpr float kUnmoved[3] = {0.0f, 0.0f, 0.0f};
            const float* meta = still ? kUnmoved : blocks.texel(block, kGiBlockW - 1, kGiBlockH - 1);
            const float to[3] = {(seen[0] - (brick[1] + float(x) * cell)) * minSpacing - meta[0],
                                 (seen[1] - (brick[2] + float(y) * cell)) * minSpacing - meta[1],
                                 (seen[2] - (brick[3] + float(z) * cell)) * minSpacing - meta[2]};
            const Vec3 toPoint{to[0], to[1], to[2]};
            const float dist = length(toPoint);
            if (dist > 1e-4f) {
                const Vec3 dir = toPoint / dist;
                if (normal != nullptr) {
                    const float back = std::max(0.0001f, (1.0f - dot(dir, *normal)) * 0.5f);
                    w *= back * back;
                }
                if (!open) {
                    const Vec2 e = probe_oct_encode(dir);
                    const float tx = 1.0f + (e.x * 0.5f + 0.5f) * float(kProbeDepthTexels) - 0.5f,
                                ty = 1.0f + (e.y * 0.5f + 0.5f) * float(kProbeDepthTexels) - 0.5f;
                    const int x0 = int(std::floor(tx)), y0 = int(std::floor(ty));
                    const float fx = tx - float(x0), fy = ty - float(y0);
                    float m[2] = {};
                    for (int t = 0; t < 4; ++t) {
                        const float* texel = blocks.texel(block, x0 + (t & 1), y0 + (t >> 1));
                        const float wt = ((t & 1) ? fx : 1.0f - fx) * ((t >> 1) ? fy : 1.0f - fy);
                        m[0] += texel[0] * wt;
                        m[1] += texel[1] * wt;
                    }
                    const float dn = std::min(dist / maxDistance, 1.0f);
                    if (dn > m[0]) {
                        const float variance = std::max(m[1] - m[0] * m[0], 0.0f);
                        const float dd = dn - m[0];
                        const float cheb = variance / std::max(variance + dd * dd, 1e-12f);
                        w *= cheb * cheb * cheb;
                    }
                }
            }
            if (!(w > 0.0f)) continue;
            for (int value = 0; value < 27; ++value)
                here.c[value / 3][value % 3] += blocks.texel(block, value / 4, kGiBlockH - 1)[value % 4] * w;
            total += w;
            ++used;
        }
        if (!(total > 1e-5f)) continue;
        const float share = pull * ramp(0.02f, total);
        if (!(share > 0.0f)) continue;
        for (int n = 0; n < 9; ++n) sum.c[n] += here.c[n] * (share / total);
        weights += share;
        out.probes += used;
        if (list && share > strongest) {
            strongest = share;
            out.spacing = minSpacing * cell;
        }
    }
    if (!(weights > 0.0f)) return out;
    for (int n = 0; n < 9; ++n) out.sh.c[n] = sum.c[n] * (1.0f / weights);
    out.coverage = reach * (weights / pulls);
    return out;
}

PvSample probe_tables_sample(const std::vector<PvVolumeView>& volumes, const PvBlocks& blocks, Vec3 p,
                             const Vec3* normal, const Vec3* view) {
    std::vector<std::pair<PvSample, std::size_t>> found;
    for (std::size_t i = 0; i < volumes.size(); ++i) {
        const PvVolumeView& v = volumes[i];
        const PvSample s = probe_table_sample(*v.table, blocks, v.minSpacing, v.maxDistance, p, normal, view);
        if (s.coverage > 0.0f) found.emplace_back(s, i);
    }
    std::stable_sort(found.begin(), found.end(),
                     [](const auto& a, const auto& b) { return a.first.spacing < b.first.spacing; });
    PvSample out;
    float left = 1.0f;
    for (const auto& [s, i] : found) {
        const float w = left * s.coverage;
        if (!(left > 1e-3f) || !(w > 0.0f)) continue;
        for (int n = 0; n < 9; ++n) out.sh.c[n] += s.sh.c[n] * (volumes[i].intensity * w);
        left -= w;
        out.probes += s.probes;
        if (out.spacing == 0.0f) out.spacing = s.spacing;
    }
    out.coverage = 1.0f - left;
    if (out.coverage > 0.0f)
        for (int n = 0; n < 9; ++n) out.sh.c[n] = out.sh.c[n] * (1.0f / out.coverage);
    return out;
}

// ---- residency ------------------------------------------------------------------------------------------------------------------

namespace {

// A cell's probes, coarse brick and box, from its bricks.
void fill_cell(const ProbeVolumeData& data, PvCell& c) {
    const std::int32_t size = span_of(c.level), step = std::int32_t(1) << c.level;
    for (std::uint32_t bi : c.bricks) {
        for (std::uint32_t p : data.bricks[bi].probes)
            if (data.valid[p]) c.fine.push_back(p);
    }
    std::sort(c.fine.begin(), c.fine.end());
    c.fine.erase(std::unique(c.fine.begin(), c.fine.end()), c.fine.end());
    c.single = c.bricks.size() == 1 && int(data.bricks[c.bricks[0]].level) == c.level;
    // The coarse brick's points are among the cell's own probes, so going back to it never needs an upload.
    c.corner.fill(-1);
    for (std::uint32_t p : c.fine) {
        std::size_t k = 0, weight = 1;
        bool on = true;
        for (std::size_t a = 0; a < 3 && on; ++a, weight *= 4) {
            const std::int64_t d = std::int64_t(data.cells[p][a]) - c.at[a];
            on = d >= 0 && d <= std::int64_t(3) * step && d % step == 0;
            if (on) k += std::size_t(d / step) * weight;
        }
        if (on && c.corner[k] < 0) c.corner[k] = std::int32_t(p);
    }
    for (std::int32_t p : c.corner)
        if (p >= 0) c.coarse.push_back(std::uint32_t(p));
    const float m = data.minSpacing;
    c.lo = Vec3{float(c.at[0]) + kProbeLatticeShift, float(c.at[1]) + kProbeLatticeShift,
                float(c.at[2]) + kProbeLatticeShift} *
           m;
    c.hi = c.lo + Vec3{m, m, m} * float(size);
}

// The cells of (a part of) a volume, `coarse` being the coarse level of the set. The cells of a big one are filled on the
// job system's threads, each on its own.
std::vector<PvCell> build_cells(const ProbeVolumeData& data, int coarse) {
    std::vector<PvCell> out;
    if (!data.consistent()) return out;
    const int top = std::min(std::clamp(data.maxLevel, 0, kMaxProbeLevel), coarse);
    std::map<std::pair<ProbeCell, int>, PvCell> cells;  // (first lattice point, level): a coarser brick is its own
    for (std::size_t i = 0; i < data.bricks.size(); ++i) {
        const ProbeBrick& b = data.bricks[i];
        const int level = std::max(top, int(b.level));
        const std::int32_t size = span_of(level);
        const ProbeCell key{floor_to(b.at[0], size), floor_to(b.at[1], size), floor_to(b.at[2], size)};
        PvCell& c = cells[{key, level}];
        c.at = key;
        c.level = level;
        c.bricks.push_back(std::uint32_t(i));
    }
    out.reserve(cells.size());
    for (auto& entry : cells) out.push_back(std::move(entry.second));
    rjobs::run("render.probe_cells", rjobs::split(out.size(), 32, 64), [&](const jobs::Chunk& chunk) {
        for (std::size_t i = chunk.begin; i < chunk.end; ++i) fill_cell(data, out[i]);
    });
    return out;
}

}  // namespace

std::vector<float> probe_sight(const ProbeVolumeData& data) {
    std::vector<float> out(data.probe_count(), 0.0f);
    if (!data.consistent()) return out;
    rjobs::run("render.probe_sight", rjobs::split(out.size(), 2048, 4096), [&](const jobs::Chunk& chunk) {
        for (std::size_t p = chunk.begin; p < chunk.end; ++p) {
            const float* depth = data.depth.data() + p * std::size_t(kProbeDepthFloats);
            float least = 1.0f;
            for (int t = 0; t < kProbeDepthFloats; t += 2) least = std::min(least, depth[t]);
            out[p] = least;
        }
    });
    return out;
}

std::shared_ptr<PvPart> prepare_probe_part(ProbeVolumeData data, int coarseLevel) {
    if (!feature_on(player_features(), Feature::Lighting3D)) return nullptr;
    auto part = std::make_shared<PvPart>();
    part->data = std::move(data);
    if (part->data.boundsLo.x > part->data.boundsHi.x) part->data.find_bounds();
    part->cells = build_cells(part->data, coarseLevel);
    part->sight = probe_sight(part->data);
    return part;
}

std::vector<const ProbeVolumeData*> probe_volume_refs(const std::vector<ProbeVolumeData>& volumes) {
    std::vector<const ProbeVolumeData*> out(volumes.size());
    for (std::size_t i = 0; i < volumes.size(); ++i) out[i] = &volumes[i];
    return out;
}

int probe_coarse_level(const std::vector<ProbeVolumeData>& volumes, int pool) {
    return probe_coarse_level(probe_volume_refs(volumes), pool);
}

int probe_coarse_level(const std::vector<const ProbeVolumeData*>& volumes, int pool) {
    int level = 0;
    for (; level < kMaxProbeLevel; ++level) {
        std::uint64_t n = 0;
        for (const ProbeVolumeData* ref : volumes) {
            const ProbeVolumeData& v = *ref;
            std::uint64_t probes = v.probe_count();
            for (const ProbeChunkInfo& c : v.chunks) probes += v.probe_count() == 0 ? c.probes : 0;
            n += probes >> std::min(3 * std::max(0, level - v.finestLevel), 63);
        }
        if (n <= std::uint64_t(std::max(pool, 0) / 4)) break;
    }
    return level;
}

void PvResidency::clear() {
    parts_.clear();
    freeParts_.clear();
    order_.clear();
    free_.clear();
    plannedFor_.clear();
    planned_ = false;
    shownAt_.clear();
    tables_ = pool_ = used_ = 0;
    ++version_;
}

void PvResidency::reset_streamed(int tables, int pool) {
    clear();
    tables_ = std::max(tables, 0);
    shownAt_.assign(std::size_t(tables_), version_);
    pool_ = std::max(pool, 0);
    free_.resize(std::size_t(pool_));
    for (int i = 0; i < pool_; ++i) free_[std::size_t(i)] = pool_ - 1 - i;
}

void PvResidency::reset(const std::vector<ProbeVolumeData>& volumes, int pool, const std::vector<std::uint8_t>& live) {
    reset(probe_volume_refs(volumes), pool, live);
}

void PvResidency::reset(const std::vector<const ProbeVolumeData*>& volumes, int pool,
                        const std::vector<std::uint8_t>& live) {
    reset_streamed(int(volumes.size()), pool);
    // The coarse level: the finest whose lattice points hold a quarter of the pool at most, so all of it can stay resident
    // with room for the fine one; the volumes' coarsest where none is that small.
    int coarse = 0;
    for (; coarse < kMaxProbeLevel; ++coarse) {
        const std::int32_t mask = (std::int32_t(1) << coarse) - 1;
        std::uint64_t n = 0;
        for (const ProbeVolumeData* ref : volumes) {
            const ProbeVolumeData& data = *ref;
            if (!data.consistent()) continue;
            for (std::size_t i = 0; i < data.probe_count(); ++i)
                n += data.valid[i] && ((data.cells[i][0] | data.cells[i][1] | data.cells[i][2]) & mask) == 0 ? 1 : 0;
        }
        if (n <= std::uint64_t(pool_ / 4)) break;
    }
    for (std::size_t vi = 0; vi < volumes.size(); ++vi)
        add_whole(int(vi), *volumes[vi], coarse, vi < live.size() && live[vi] != 0);
}

int PvResidency::add_whole(int table, const ProbeVolumeData& data, int coarse, bool live) {
    return add_part(table, &data, build_cells(data, coarse), probe_sight(data), nullptr, live);
}

int PvResidency::add_part(int table, const ProbeVolumeData* data, std::vector<PvCell> cells, std::vector<float> sight,
                          std::shared_ptr<const void> owner, bool live) {
    int at = 0;
    if (freeParts_.empty()) {
        at = int(parts_.size());
        parts_.emplace_back();
    } else {
        at = freeParts_.back();
        freeParts_.pop_back();
    }
    Part& v = parts_[std::size_t(at)];
    v.table = table;
    v.data = data;
    v.owner = std::move(owner);
    v.cells = std::move(cells);
    v.sight = std::move(sight);
    v.sight.resize(data->probe_count(), 0.0f);
    v.refs.assign(data->probe_count(), 0);
    v.slot.assign(data->probe_count(), -1);
    v.up.assign(data->probe_count(), 0);
    v.live = live;
    for (std::size_t c = 0; c < v.cells.size(); ++c) order_.emplace_back(at, int(c));
    planned_ = false;
    return at;
}

void PvResidency::remove_part(int part) {
    if (part < 0 || std::size_t(part) >= parts_.size() || parts_[std::size_t(part)].table < 0) return;
    Part& v = parts_[std::size_t(part)];
    bool showed = false;
    const int table = v.table;
    for (const PvCell& c : v.cells) {
        if (c.held != PvDetail::None) release(v, probes_of(c, c.held));
        showed = showed || c.shown != PvDetail::None;
    }
    order_.erase(
        std::remove_if(order_.begin(), order_.end(), [part](const std::pair<int, int>& o) { return o.first == part; }),
        order_.end());
    v = Part{};
    freeParts_.push_back(part);
    planned_ = false;
    if (showed) shownAt_[std::size_t(table)] = ++version_;
}

const std::vector<std::uint32_t>& PvResidency::probes_of(const PvCell& c, PvDetail d) const {
    static const std::vector<std::uint32_t> none;
    if (d == PvDetail::None) return none;
    return d == PvDetail::Fine || c.single ? c.fine : c.coarse;
}

void PvResidency::plan(const std::vector<Vec3>& eyes) {
    // Again only once an eye has moved a metre: the order of the cells hardly changes before that.
    if (planned_ && eyes.size() == plannedFor_.size()) {
        bool moved = false;
        for (std::size_t i = 0; i < eyes.size(); ++i) moved = moved || length(eyes[i] - plannedFor_[i]) > 1.0f;
        if (!moved) return;
    }
    planned_ = true;
    plannedFor_ = eyes;
    std::vector<std::pair<float, std::size_t>> byDistance;  // (distance, index in order_)
    byDistance.reserve(order_.size());
    for (std::size_t i = 0; i < order_.size(); ++i) {
        const PvCell& c = parts_[std::size_t(order_[i].first)].cells[std::size_t(order_[i].second)];
        float best = 1e30f;
        for (const Vec3& e : eyes) {
            const Vec3 q{std::clamp(e.x, c.lo.x, c.hi.x), std::clamp(e.y, c.lo.y, c.hi.y),
                         std::clamp(e.z, c.lo.z, c.hi.z)};
            best = std::min(best, length(e - q));
        }
        byDistance.emplace_back(best, i);
    }
    // The order step() uploads in: nearest first, also when everything fits.
    auto upload_nearest_first = [&] {
        std::vector<std::pair<int, int>> nearest;
        nearest.reserve(order_.size());
        for (const auto& [d, i] : byDistance) nearest.push_back(order_[i]);
        order_ = std::move(nearest);
    };
    std::uint64_t all = 0;
    for (const Part& v : parts_) all += v.data ? v.data->probe_count() : 0;
    if (all <= std::uint64_t(pool_)) {  // everything fits: every cell is fine wherever the eyes are
        for (Part& v : parts_)
            for (PvCell& c : v.cells) c.target = PvDetail::Fine;
        std::sort(byDistance.begin(), byDistance.end());
        upload_nearest_first();
        return;
    }
    // A cell that is fine now counts as a metre nearer, so it does not flip with a camera going to and fro. Never nearer
    // than the eye itself: of two at zero, the one the eye is really in wins.
    std::vector<std::tuple<float, float, std::size_t>> wanted;  // (distance it counts as, distance, index)
    wanted.reserve(byDistance.size());
    for (const auto& [d, i] : byDistance) {
        const PvCell& c = parts_[std::size_t(order_[i].first)].cells[std::size_t(order_[i].second)];
        wanted.emplace_back(c.target == PvDetail::Fine ? std::max(0.0f, d - 1.0f) : d, d, i);
    }
    std::sort(byDistance.begin(), byDistance.end());
    std::sort(wanted.begin(), wanted.end());
    std::vector<std::vector<std::uint8_t>> taken(parts_.size());
    for (std::size_t v = 0; v < parts_.size(); ++v) taken[v].assign(parts_[v].refs.size(), 0);
    int left = pool_;
    auto take = [&](std::size_t i, PvDetail d) {
        const int vi = order_[i].first;
        PvCell& c = parts_[std::size_t(vi)].cells[std::size_t(order_[i].second)];
        std::vector<std::uint8_t>& t = taken[std::size_t(vi)];
        const std::vector<std::uint32_t>& probes = probes_of(c, d);
        int cost = 0;
        for (std::uint32_t p : probes) cost += t[p] ? 0 : 1;
        if (cost > left) return false;
        left -= cost;
        for (std::uint32_t p : probes) t[p] = 1;
        c.target = d;
        return true;
    };
    for (const auto& [vi, ci] : order_) parts_[std::size_t(vi)].cells[std::size_t(ci)].target = PvDetail::None;
    for (const auto& [d, i] : byDistance)
        take(i, PvDetail::Coarse);  // the coarse level first: everything has some light
    for (const auto& w : wanted) take(std::get<2>(w), PvDetail::Fine);
    upload_nearest_first();
}

void PvResidency::release(Part& v, const std::vector<std::uint32_t>& probes) {
    for (std::uint32_t p : probes) {
        if (--v.refs[p] > 0 || v.slot[p] < 0) continue;
        free_.push_back(v.slot[p]);
        v.slot[p] = -1;
        v.up[p] = 0;
        --used_;
    }
}

int PvResidency::acquire() {
    if (free_.empty()) return -1;
    const int s = free_.back();
    free_.pop_back();
    ++used_;
    return s;
}

void PvResidency::step(int budget, std::vector<Upload>& uploads, int coarse) {
    bool changed = false;
    auto touch = [&](const Part& v) {
        changed = true;
        shownAt_[std::size_t(v.table)] = version_ + 1;
    };
    // What goes, first: its blocks are what the rest takes.
    for (auto [vi, ci] : order_) {
        Part& v = parts_[std::size_t(vi)];
        PvCell& c = v.cells[std::size_t(ci)];
        if (!(c.target < c.held)) continue;
        for (std::uint32_t p : probes_of(c, c.target)) ++v.refs[p];  // among the ones held: they keep their blocks
        release(v, probes_of(c, c.held));
        c.held = c.target;
        if (c.held < c.shown) {
            c.shown = c.held;
            touch(v);
        }
    }
    // Takes the blocks of `goal` for a cell and uploads what is missing; it shows the level once all of it is there.
    auto advance = [&](Part& v, PvCell& c, PvDetail goal) {
        if (c.held < goal) {
            for (std::uint32_t p : probes_of(c, goal)) ++v.refs[p];
            release(v, probes_of(c, c.held));
            c.held = goal;
        }
        const int vi = int(&v - parts_.data());
        bool complete = true;
        for (std::uint32_t p : probes_of(c, c.held)) {
            if (v.up[p] >= (v.live ? 2 : 1)) continue;
            if (v.live) {  // given out here, drawn by the captures
                complete = false;
                if (v.slot[p] < 0) v.slot[p] = acquire();
                if (v.slot[p] < 0) break;
                if (v.up[p] == 0) uploads.push_back({v.table, p, v.slot[p], vi});
                v.up[p] = std::max<std::uint8_t>(v.up[p], 1);
                continue;
            }
            if (budget <= 0) {
                complete = false;
                break;
            }
            if (v.slot[p] < 0) v.slot[p] = acquire();
            if (v.slot[p] < 0) {  // the pool is full: the cell keeps what it shows
                complete = false;
                break;
            }
            uploads.push_back({v.table, p, v.slot[p], vi});
            v.up[p] = 1;
            --budget;
        }
        if (complete && c.shown != c.held) {
            c.shown = c.held;
            touch(v);
        } else if (v.live && c.shown == PvDetail::None && c.held != PvDetail::None &&
                   std::all_of(c.coarse.begin(), c.coarse.end(), [&](std::uint32_t p) { return v.up[p] == 2; }) &&
                   !c.coarse.empty()) {
            c.shown = PvDetail::Coarse;  // the fine level is still being captured
            touch(v);
        }
    };
    // The coarse level of every cell that shows nothing comes before the fine level of any.
    for (int pass = 0; pass < 2; ++pass) {
        const int left = budget;
        if (pass == 0)  // what was just loaded or streamed in has its own allowance besides the budget
            budget = int(std::min<std::int64_t>(std::int64_t(left) + coarse, std::numeric_limits<int>::max()));
        for (auto [vi, ci] : order_) {
            Part& v = parts_[std::size_t(vi)];
            PvCell& c = v.cells[std::size_t(ci)];
            if (budget <= 0 && !v.live) continue;
            if (c.shown == c.target || (pass == 0 && c.shown != PvDetail::None)) continue;
            advance(v, c, pass == 0 ? PvDetail::Coarse : c.target);
        }
        if (pass == 0) budget = std::min(left, budget);  // of the budget, only what went past the allowance
    }
    if (changed) ++version_;
}

bool PvResidency::captured(int part, std::uint32_t probe) {
    if (part < 0 || std::size_t(part) >= parts_.size()) return false;
    Part& v = parts_[std::size_t(part)];
    if (!v.live || probe >= v.slot.size() || v.slot[probe] < 0) return false;
    v.up[probe] = 2;
    return true;
}

void PvResidency::urgent(std::vector<int>& slots) const {
    slots.clear();
    for (const Part& v : parts_) {
        if (!v.live) continue;
        for (const PvCell& c : v.cells) {
            if (c.shown != PvDetail::None || c.held == PvDetail::None) continue;
            for (std::uint32_t p : c.coarse)
                if (v.slot[p] >= 0 && v.up[p] < 2) slots.push_back(v.slot[p]);
        }
    }
}

bool PvResidency::settled() const {
    for (const Part& v : parts_)
        for (const PvCell& c : v.cells)
            if (c.shown != c.target) return false;
    return true;
}

std::vector<PvBrick> PvResidency::shown(int table) const {
    std::vector<PvBrick> out;
    auto block = [](const Part& v, std::int32_t probe) {
        if (probe < 0 || v.slot[std::size_t(probe)] < 0) return std::int32_t(-1);
        return std::int32_t(kPvFirstBlock) + v.slot[std::size_t(probe)];
    };
    // Takes away the flags of `b` that probe `p` of `v` does not allow. The farthest a point of one of the brick's cells is
    // from a corner of that cell: the diagonal, the 0.2 spacings the point is pushed off its surface (0.25, for the floats),
    // and what the bake moved the probe. The depth map holds half floats, hence the margin (1 is exact).
    auto judge = [](PvBrick& b, const Part& v, std::size_t p) {
        const Vec3 moved = p < v.data->offsets.size() ? v.data->offsets[p] : Vec3{};
        if (moved.x != 0.0f || moved.y != 0.0f || moved.z != 0.0f) b.flags &= ~kPvBrickStill;
        const float farthest = (1.7320508f * float(1 << b.level) + 0.25f) * v.data->minSpacing + length(moved);
        const float need = farthest / std::max(v.data->maxDistance, 1.0e-4f);
        if (need >= 1.0f ? v.sight[p] < 1.0f : v.sight[p] < need + 1.0f / 512.0f) b.flags &= ~kPvBrickOpen;
    };
    auto fine = [&](const Part& v, const PvCell& c) {
        for (std::uint32_t bi : c.bricks) {
            const ProbeBrick& from = v.data->bricks[bi];
            PvBrick b;
            b.at = from.at;
            b.level = int(from.level);
            b.flags = kPvBrickOpen | kPvBrickStill;
            for (std::size_t k = 0; k < std::size_t(kProbeBrickProbes); ++k) {
                b.blocks[k] = block(v, std::int32_t(from.probes[k]));
                if (b.blocks[k] >= 0) judge(b, v, from.probes[k]);
            }
            out.push_back(b);
        }
    };
    std::vector<std::pair<const Part*, const PvCell*>> cells;
    int parts = 0;
    for (const Part& v : parts_) {
        if (v.table != table) continue;
        ++parts;
        for (const PvCell& c : v.cells)
            if (c.shown != PvDetail::None) cells.emplace_back(&v, &c);
    }
    // With one part every cell has a box of its own. With more, the same box can come from two chunks: they go together.
    if (parts > 1)
        std::stable_sort(cells.begin(), cells.end(), [](const auto& a, const auto& b) {
            return std::make_pair(a.second->at, a.second->level) < std::make_pair(b.second->at, b.second->level);
        });
    for (std::size_t i = 0, next = 0; i < cells.size(); i = next) {
        const PvCell& first = *cells[i].second;
        bool allFine = true;
        for (next = i; next < cells.size(); ++next) {
            const PvCell& c = *cells[next].second;
            if (next > i && (parts == 1 || c.at != first.at || c.level != first.level)) break;
            allFine = allFine && (c.shown == PvDetail::Fine || c.single);
        }
        if (allFine) {
            for (std::size_t k = i; k < next; ++k) fine(*cells[k].first, *cells[k].second);
            continue;
        }
        PvBrick b;
        b.at = first.at;
        b.level = first.level;
        b.blocks.fill(-1);
        b.flags = kPvBrickOpen | kPvBrickStill;
        for (std::size_t k = i; k < next; ++k)
            for (std::size_t n = 0; n < std::size_t(kProbeBrickProbes); ++n) {
                if (b.blocks[n] >= 0) continue;
                const std::int32_t probe = cells[k].second->corner[n];
                b.blocks[n] = block(*cells[k].first, probe);
                if (b.blocks[n] >= 0) judge(b, *cells[k].first, std::size_t(probe));
            }
        out.push_back(b);
    }
    return out;
}

bool PvResidency::bounds(int table, Vec3& lo, Vec3& hi) const {
    bool any = false;
    for (const Part& v : parts_) {
        if (v.table != table || v.data->boundsLo.x > v.data->boundsHi.x) continue;
        const Vec3 a = v.data->boundsLo, b = v.data->boundsHi;
        lo = any ? Vec3{std::min(lo.x, a.x), std::min(lo.y, a.y), std::min(lo.z, a.z)} : a;
        hi = any ? Vec3{std::max(hi.x, b.x), std::max(hi.y, b.y), std::max(hi.z, b.z)} : b;
        any = true;
    }
    return any;
}

std::size_t PvResidency::cells() const { return order_.size(); }

std::size_t PvResidency::cells_at(PvDetail d) const {
    std::size_t n = 0;
    for (const Part& v : parts_)
        for (const PvCell& c : v.cells) n += c.shown == d ? 1 : 0;
    return n;
}

std::vector<int> PvResidency::slots(int table) const {
    std::vector<int> out;
    for (const Part& v : parts_) {
        if (v.table != table) continue;
        for (std::int32_t s : v.slot)
            if (s >= 0) out.push_back(s);
    }
    std::sort(out.begin(), out.end());
    return out;
}

int PvResidency::slot_of(int part, std::uint32_t probe) const {
    if (part < 0 || std::size_t(part) >= parts_.size() || probe >= parts_[std::size_t(part)].slot.size()) return -1;
    return parts_[std::size_t(part)].slot[probe];
}

}  // namespace fa::render
