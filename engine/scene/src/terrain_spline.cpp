// A Spline that flattens or carves a Terrain (fa/scene/terrain_spline.h): the band, the raster of the heights and of the splat layer,
// the pristine tiles and the re-apply. Deterministic: the same curve and the same terrain give the same samples, whatever the order the
// modifiers were added in (they apply in ascending priority, then by the spline's id).
#include "fa/scene/terrain_spline.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <limits>

#include "fa/core/log.h"
#include "fa/scene/world.h"

namespace fa {

namespace {

constexpr int kBlock = 8;  // cells per side of the blocks one nearest query can rule out

// ------------------------------------------------------------------------------------------------ the terrain's grids

struct Lattice {
    int n = 0;
    double off = 0.0;
    double denom = 1.0;
};

struct Geometry {
    Mat4 m, inv;
    double sizeX = 1, sizeZ = 1;
    double groundY = 0;
    double heightScale = 1, heightOffset = 0;
    Lattice heights;
};

Lattice splat_lattice(int size) { return {size, 0.5, double(size)}; }

double lat_coord(const Lattice& l, double size, double i) { return -size * 0.5 + (i + l.off) * (size / l.denom); }

Result<Geometry> make_geometry(const World& world, Entity terrain, const Terrain3D& t, const TerrainHeights& h) {
    Geometry g;
    if (!(t.size.x > 0.0f) || !(t.size.y > 0.0f) || !std::isfinite(t.size.x) || !std::isfinite(t.size.y))
        return make_error("Terrain.size must be above 0 on both sides.",
                          "Set Terrain.size to metres such as [512, 512].");
    if (!(t.heightScale > 0.0f) || !std::isfinite(t.heightScale))
        return make_error("Terrain.heightScale must be above 0.",
                          "Set Terrain.heightScale to the metres of a white sample.");
    g.m = world.world_matrix(terrain);
    const float* m = g.m.m;
    const float det =
        m[0] * (m[5] * m[10] - m[6] * m[9]) - m[1] * (m[4] * m[10] - m[6] * m[8]) + m[2] * (m[4] * m[9] - m[5] * m[8]);
    bool finite = true;
    for (int i = 0; i < 16; ++i) finite = finite && std::isfinite(m[i]);
    if (!finite || !(std::fabs(det) > 1e-12f))
        return make_error("The transform of the terrain cannot be inverted (a scale of 0 on an axis, or a value that "
                          "is not a number).",
                          "Give the terrain entity's Transform a scale above 0 on every axis.");
    g.inv = g.m.inverse();
    g.sizeX = double(t.size.x);
    g.sizeZ = double(t.size.y);
    g.groundY = double(g.m.translation().y);
    g.heightScale = double(t.heightScale);
    g.heightOffset = double(t.heightOffset);
    g.heights = {h.samples, 0.0, double(h.cells())};
    return g;
}

// The lattice indices whose world position can lie in the ground rectangle: its bounding box in the terrain's local space.
TerrainRect grid_rect(const Geometry& g, const Lattice& l, double minX, double minZ, double maxX, double maxZ) {
    double lo[2] = {std::numeric_limits<double>::infinity(), std::numeric_limits<double>::infinity()};
    double hi[2] = {-lo[0], -lo[1]};
    for (int ix = 0; ix < 2; ++ix)
        for (int iz = 0; iz < 2; ++iz) {
            const Vec3 p = g.inv.transform_point({float(ix ? maxX : minX), float(g.groundY), float(iz ? maxZ : minZ)});
            if (!std::isfinite(p.x) || !std::isfinite(p.z)) return {};
            lo[0] = std::min(lo[0], double(p.x));
            hi[0] = std::max(hi[0], double(p.x));
            lo[1] = std::min(lo[1], double(p.z));
            hi[1] = std::max(hi[1], double(p.z));
        }
    auto range = [&](double a, double b, double size, int& i0, int& i1) {
        const double step = size / l.denom;
        const double lim = double(l.n) + 2.0;
        const double f0 = std::clamp(std::ceil((a + size * 0.5) / step - l.off), -lim, lim);
        const double f1 = std::clamp(std::floor((b + size * 0.5) / step - l.off), -lim, lim);
        i0 = std::max(int(f0), 0);
        i1 = std::min(int(f1), l.n - 1);
    };
    TerrainRect r;
    range(lo[0], hi[0], g.sizeX, r.c0, r.c1);
    range(lo[1], hi[1], g.sizeZ, r.r0, r.r1);
    return r;
}

TerrainRect intersect(const TerrainRect& a, const TerrainRect& b) {
    TerrainRect r{std::max(a.c0, b.c0), std::max(a.r0, b.r0), std::min(a.c1, b.c1), std::min(a.r1, b.r1)};
    if (a.empty() || b.empty() || r.empty()) return {};
    return r;
}

// ------------------------------------------------------------------------------------------------ visiting a band

// Calls fn(c, r, worldX, worldZ) for every lattice point of `rect` that can lie within reach of the curve: blocks of kBlock x kBlock
// are ruled out with one nearest query at their middle (their points are farther than reach() from the curve for certain).
template <class F>
void visit_band(const Geometry& g, const Lattice& l, const TerrainSplineBand& band, const TerrainRect& rect, F&& fn) {
    if (rect.empty()) return;
    const double reach = band.reach();
    for (int br = rect.r0; br <= rect.r1; br += kBlock)
        for (int bc = rect.c0; bc <= rect.c1; bc += kBlock) {
            const int c1 = std::min(bc + kBlock - 1, rect.c1), r1 = std::min(br + kBlock - 1, rect.r1);
            auto world_at = [&](double c, double r) {
                const Vec3 p =
                    g.m.transform_point({float(lat_coord(l, g.sizeX, c)), 0.0f, float(lat_coord(l, g.sizeZ, r))});
                return std::pair<double, double>(double(p.x), double(p.z));
            };
            const auto mid = world_at(0.5 * (bc + c1), 0.5 * (br + r1));
            double radius = 0.0;
            for (int ic = 0; ic < 2; ++ic)
                for (int ir = 0; ir < 2; ++ir) {
                    const auto p = world_at(ic ? c1 : bc, ir ? r1 : br);
                    radius = std::max(radius, std::sqrt((p.first - mid.first) * (p.first - mid.first) +
                                                        (p.second - mid.second) * (p.second - mid.second)));
                }
            radius += 1e-3;  // float rounding of the corners
            if (band.query(mid.first, mid.second).distance - radius >= reach) continue;
            for (int r = br; r <= r1; ++r) {
                const float lz = float(lat_coord(l, g.sizeZ, r));
                for (int c = bc; c <= c1; ++c) {
                    const Vec3 p = g.m.transform_point({float(lat_coord(l, g.sizeX, c)), 0.0f, lz});
                    fn(c, r, double(p.x), double(p.z));
                }
            }
        }
}

// ------------------------------------------------------------------------------------------------ the planes

std::size_t elem_of(TerrainPlane plane) { return plane == TerrainPlane::Heights ? 2 : 4; }

// The samples of one plane: base pointer and side, or null when the plane does not exist.
std::uint8_t* plane_data(TerrainHeights& h, TerrainPlane plane, int& side) {
    if (plane == TerrainPlane::Heights) {
        side = h.samples;
        return h.valid() ? reinterpret_cast<std::uint8_t*>(h.data.data()) : nullptr;
    }
    TerrainSplat& m = h.splat[plane == TerrainPlane::Splat0 ? 0 : 1];
    side = m.size;
    return m.valid() ? m.rgba.data() : nullptr;
}

std::vector<std::uint8_t> read_block(TerrainHeights& h, TerrainPlane plane, const TerrainRect& r) {
    int side = 0;
    const std::uint8_t* base = plane_data(h, plane, side);
    const std::size_t e = elem_of(plane), w = std::size_t(r.c1 - r.c0 + 1);
    std::vector<std::uint8_t> out(w * std::size_t(r.r1 - r.r0 + 1) * e);
    if (!base) return out;
    for (int row = r.r0; row <= r.r1; ++row)
        std::memcpy(out.data() + std::size_t(row - r.r0) * w * e,
                    base + (std::size_t(row) * std::size_t(side) + std::size_t(r.c0)) * e, w * e);
    return out;
}

void write_block(TerrainHeights& h, TerrainPlane plane, const TerrainRect& r, std::vector<std::uint8_t> data) {
    TerrainPatch p;
    p.plane = plane;
    p.x0 = r.c0;
    p.y0 = r.r0;
    p.w = r.c1 - r.c0 + 1;
    p.h = r.r1 - r.r0 + 1;
    p.after = data;
    p.before = std::move(data);
    h.write_patch(p, true);
}

// Pristine tiles. key = plane, tile row, tile column.
std::uint64_t tile_key(TerrainPlane plane, int tx, int ty) {
    return (std::uint64_t(plane) << 56) | (std::uint64_t(std::uint32_t(ty)) << 28) | std::uint64_t(std::uint32_t(tx));
}

// Calls fn(tx, ty, tileRect) for every tile of `plane` that meets `rect`.
template <class F>
void each_tile(int side, const TerrainRect& rect, F&& fn) {
    const TerrainRect r = intersect(rect, {0, 0, side - 1, side - 1});
    if (r.empty()) return;
    for (int ty = r.r0 / kTerrainSplineTile; ty <= r.r1 / kTerrainSplineTile; ++ty)
        for (int tx = r.c0 / kTerrainSplineTile; tx <= r.c1 / kTerrainSplineTile; ++tx)
            fn(tx, ty,
               TerrainRect{tx * kTerrainSplineTile, ty * kTerrainSplineTile,
                           std::min((tx + 1) * kTerrainSplineTile, side) - 1,
                           std::min((ty + 1) * kTerrainSplineTile, side) - 1});
}

// The bytes of the tiles `rect` needs that are not kept yet.
std::uint64_t missing_bytes(TerrainHeights& h, const TerrainSplineState& st, TerrainPlane plane,
                            const TerrainRect& rect) {
    int side = 0;
    if (!plane_data(h, plane, side)) return 0;
    std::uint64_t n = 0;
    each_tile(side, rect, [&](int tx, int ty, const TerrainRect& t) {
        if (st.pristine.count(tile_key(plane, tx, ty)) == 0)
            n += std::uint64_t(t.c1 - t.c0 + 1) * std::uint64_t(t.r1 - t.r0 + 1) * elem_of(plane);
    });
    return n;
}

// Copies the tiles of `rect` that are not kept yet (their samples are the pristine ones: no modifier touched them).
void capture(TerrainHeights& h, TerrainSplineState& st, TerrainPlane plane, const TerrainRect& rect) {
    int side = 0;
    if (!plane_data(h, plane, side)) return;
    each_tile(side, rect, [&](int tx, int ty, const TerrainRect& t) {
        const std::uint64_t key = tile_key(plane, tx, ty);
        if (st.pristine.count(key)) return;
        TerrainPatch p;
        p.plane = plane;
        p.x0 = t.c0;
        p.y0 = t.r0;
        p.w = t.c1 - t.c0 + 1;
        p.h = t.r1 - t.r0 + 1;
        p.before = read_block(h, plane, t);
        st.pristineBytes += p.before.size();
        st.pristine.emplace(key, std::move(p));
    });
}

// One bit per sample of a plane (side x side), row-major.
using Bits = std::vector<std::uint64_t>;

bool bit_test(const Bits& b, int side, int c, int r) {
    const std::size_t i = std::size_t(r) * std::size_t(side) + std::size_t(c);
    return (b[i >> 6] >> (i & 63)) & 1u;
}
void bit_set(Bits& b, int side, int c, int r) {
    const std::size_t i = std::size_t(r) * std::size_t(side) + std::size_t(c);
    b[i >> 6] |= std::uint64_t(1) << (i & 63);
}
void bits_clear_rect(Bits& b, int side, const TerrainRect& rect) {
    const TerrainRect r = intersect(rect, {0, 0, side - 1, side - 1});
    for (int row = r.r0; row <= r.r1 && !r.empty(); ++row)
        for (int c = r.c0; c <= r.c1; ++c) {
            const std::size_t i = std::size_t(row) * std::size_t(side) + std::size_t(c);
            b[i >> 6] &= ~(std::uint64_t(1) << (i & 63));
        }
}

// The masks follow the size of their planes (a plane of another size has no history of ours: nothing was touched there).
// A splat plane of another size also has its kept originals dropped: they are tiles of the old lattice (another shape at the edges, other
// texels), and the next capture takes the ones the re-apply needs from the plane as it is now.
void ensure_masks(const TerrainHeights& h, TerrainSplineState& st) {
    auto fit = [](Bits& b, int& side, int want) {
        if (side == want) return false;
        side = want;
        b.assign((std::size_t(want) * std::size_t(want) + 63) / 64, 0);
        return true;
    };
    fit(st.touchedH, st.touchedHSide, h.samples);
    const int splatSide = h.splat[0].valid() ? h.splat[0].size : (h.splat[1].valid() ? h.splat[1].size : 0);
    if (!fit(st.touchedS, st.touchedSSide, splatSide)) return;
    std::size_t dropped = 0;
    for (auto it = st.pristine.begin(); it != st.pristine.end();) {
        if (it->second.plane == TerrainPlane::Heights) {
            ++it;
            continue;
        }
        st.pristineBytes -= std::min<std::uint64_t>(st.pristineBytes, it->second.before.size());
        it = st.pristine.erase(it);
        ++dropped;
    }
    if (dropped > 0)
        FA_WARN("terrain",
                "the splat map of a terrain with spline modifiers changed size (now {0} x {0}): the {1} kept original "
                "tiles of the old "
                "size were dropped; the painted layer is applied again where a modifier changes, and "
                "terrain.apply_spline restores it "
                "everywhere",
                splatSide, dropped);
}

// The pristine value of one sample becomes the current one (a sample that no modifier had written yet, about to be written).
void refresh_pristine(TerrainSplineState& st, TerrainPlane plane, int c, int r, const std::uint8_t* value) {
    auto it = st.pristine.find(tile_key(plane, c / kTerrainSplineTile, r / kTerrainSplineTile));
    if (it == st.pristine.end()) return;
    TerrainPatch& p = it->second;
    const std::size_t e = elem_of(plane);
    std::memcpy(p.before.data() + (std::size_t(r - p.y0) * std::size_t(p.w) + std::size_t(c - p.x0)) * e, value, e);
}

// Puts the pristine samples back inside `rect`, only where `mask` has a bit (the ones a modifier wrote). Returns how many.
std::uint64_t restore(TerrainHeights& h, const TerrainSplineState& st, TerrainPlane plane, const TerrainRect& rect,
                      const Bits& mask, int maskSide) {
    int side = 0;
    if (!plane_data(h, plane, side) || side != maskSide) return 0;
    std::uint64_t restored = 0;
    each_tile(side, rect, [&](int tx, int ty, const TerrainRect& t) {
        auto it = st.pristine.find(tile_key(plane, tx, ty));
        if (it == st.pristine.end()) return;
        const TerrainPatch& p = it->second;
        const TerrainRect part = intersect(t, rect);
        const std::size_t e = elem_of(plane), rowBytes = std::size_t(part.c1 - part.c0 + 1) * e;
        std::vector<std::uint8_t> data = read_block(h, plane, part);
        bool changed = false;
        for (int row = part.r0; row <= part.r1; ++row)
            for (int c = part.c0; c <= part.c1; ++c) {
                if (!bit_test(mask, maskSide, c, row)) continue;
                std::memcpy(data.data() + std::size_t(row - part.r0) * rowBytes + std::size_t(c - part.c0) * e,
                            p.before.data() + (std::size_t(row - p.y0) * std::size_t(p.w) + std::size_t(c - p.x0)) * e,
                            e);
                changed = true;
                if (plane != TerrainPlane::Splat1) ++restored;
            }
        if (changed) write_block(h, plane, part, std::move(data));
    });
    return restored;
}

// Forgets the tiles no modifier covers any more (their samples are the current ones).
void trim_pristine(TerrainHeights& h, TerrainSplineState& st) {
    for (auto it = st.pristine.begin(); it != st.pristine.end();) {
        const TerrainPatch& p = it->second;
        const TerrainRect tile{p.x0, p.y0, p.x0 + p.w - 1, p.y0 + p.h - 1};
        bool used = false;
        for (const TerrainSplineEntry& e : st.entries) {
            const TerrainRect& r = p.plane == TerrainPlane::Heights ? e.heights : e.splat;
            if (!intersect(tile, r).empty()) {
                used = true;
                break;
            }
        }
        (void)h;
        if (used) {
            ++it;
        } else {
            st.pristineBytes -= std::min<std::uint64_t>(st.pristineBytes, p.before.size());
            it = st.pristine.erase(it);
        }
    }
}

// ------------------------------------------------------------------------------------------------ the raster

// Whole bytes (sum 255) from `n` non-negative weights that add up to 1: floor, then the remainder to the largest fractions (the lower
// channel on a tie). The same as terrain.paint.
void quantize_weights(const float* w, int n, std::uint8_t* out) {
    int sum = 0;
    float frac[8];
    for (int i = 0; i < n; ++i) {
        const float x = std::clamp(w[i], 0.0f, 1.0f) * 255.0f;
        const float f = std::floor(x);
        out[i] = std::uint8_t(f);
        frac[i] = x - f;
        sum += int(out[i]);
    }
    for (int rem = 255 - sum; rem > 0; --rem) {
        int best = 0;
        for (int i = 1; i < n; ++i)
            if (frac[i] > frac[best]) best = i;
        if (out[best] < 255) ++out[best];
        frac[best] = -1.0f;
    }
}

// What a write records: the samples a modifier writes enter `st.touched*`, and the pristine value of a sample no modifier had written
// before (not in `oldH` / `oldS`, the masks as they were before this re-apply) is taken from the terrain as it is.
struct Touch {
    TerrainSplineState* st = nullptr;
    const Bits* oldH = nullptr;
    const Bits* oldS = nullptr;
};

// Applies one modifier over `clip` (heights) and `clipSplat` (texels): its own rectangles cut by them. Counts the samples it changes.
// With `write` false nothing is written (a dry run). `touch` (writes only) keeps the masks.
void apply_entry(const Geometry& g, TerrainHeights& h, const TerrainSplineBand& band, const TerrainRect& rectH,
                 const TerrainRect& rectS, const TerrainRect& clipH, const TerrainRect& clipS, int splatSize,
                 bool write, std::uint64_t* heightSamples, std::uint64_t* splatTexels,
                 std::uint64_t* clampedSamples = nullptr, const Touch* touch = nullptr) {
    const TerrainSplineParams& p = band.params();
    const TerrainRect rh = intersect(intersect(rectH, clipH), {0, 0, h.samples - 1, h.samples - 1});
    if (!rh.empty()) {
        const int w = rh.c1 - rh.c0 + 1;
        std::vector<std::uint16_t> buf;
        if (write) {
            const std::vector<std::uint8_t> bytes = read_block(h, TerrainPlane::Heights, rh);
            buf.resize(bytes.size() / 2);
            std::memcpy(buf.data(), bytes.data(), bytes.size());
        }
        const bool carve = p.mode == TerrainSplineMode::Carve;
        const double rawPerMetre = double(kTerrainRawMax) / g.heightScale;
        std::uint64_t count = 0, clamped = 0;
        visit_band(g, g.heights, band, rh, [&](int c, int r, double x, double z) {
            const TerrainSplineBand::Hit hit = band.query(x, z);
            const double wgt = band.weight(hit.distance, hit.halfWidth);
            if (!(wgt > 0.0)) return;
            ++count;
            const double worldY = hit.y - (carve ? double(p.depth) : 0.0);
            const double localY = double(g.inv.transform_point({float(x), float(worldY), float(z)}).y);
            const double target = (localY - g.heightOffset) * rawPerMetre;
            // Carving never raises, so a bed above the range changes nothing and is not a cut.
            if (target < -0.5 || (!carve && target > double(kTerrainRawMax) + 0.5)) ++clamped;
            if (!write) return;
            std::uint16_t& cell = buf[std::size_t(r - rh.r0) * std::size_t(w) + std::size_t(c - rh.c0)];
            if (touch && !bit_test(touch->st->touchedH, touch->st->touchedHSide, c, r)) {
                bit_set(touch->st->touchedH, touch->st->touchedHSide, c, r);
                if (!bit_test(*touch->oldH, touch->st->touchedHSide, c, r))
                    refresh_pristine(*touch->st, TerrainPlane::Heights, c, r,
                                     reinterpret_cast<const std::uint8_t*>(&cell));
            }
            const double cur = double(cell);
            const double goal = carve ? std::min(cur, target) : target;
            const double v = wgt >= 1.0 ? goal : cur + (goal - cur) * wgt;
            cell = std::uint16_t(std::clamp(std::floor(v + 0.5), 0.0, double(kTerrainRawMax)));
        });
        if (heightSamples) *heightSamples += count;
        if (clampedSamples) *clampedSamples += clamped;
        if (write && count > 0) {
            std::vector<std::uint8_t> bytes(buf.size() * 2);
            std::memcpy(bytes.data(), buf.data(), bytes.size());
            write_block(h, TerrainPlane::Heights, rh, std::move(bytes));
        }
    }
    const TerrainRect rs = intersect(intersect(rectS, clipS), {0, 0, splatSize - 1, splatSize - 1});
    if (p.paintLayer >= 0 && !rs.empty() && splatSize > 0 && (!write || h.splat[0].valid())) {
        const int layer = p.paintLayer;
        const int maps = (layer >= 4 || h.splat[1].valid()) ? 2 : 1;
        if (write && maps == 2 && !h.splat[1].valid()) return;
        const Lattice l = splat_lattice(splatSize);
        const int w = rs.c1 - rs.c0 + 1;
        std::vector<std::uint8_t> buf[2];
        buf[0] = read_block(h, TerrainPlane::Splat0, rs);
        if (maps == 2) buf[1] = read_block(h, TerrainPlane::Splat1, rs);
        std::uint64_t count = 0;
        visit_band(g, l, band, rs, [&](int c, int r, double x, double z) {
            const TerrainSplineBand::Hit hit = band.query(x, z);
            const double wgt = band.weight(hit.distance, hit.halfWidth) * double(p.paintStrength);
            if (!(wgt > 0.0)) return;
            ++count;
            if (!write) return;
            const std::size_t at = (std::size_t(r - rs.r0) * std::size_t(w) + std::size_t(c - rs.c0)) * 4;
            if (touch && !bit_test(touch->st->touchedS, touch->st->touchedSSide, c, r)) {
                bit_set(touch->st->touchedS, touch->st->touchedSSide, c, r);
                if (!bit_test(*touch->oldS, touch->st->touchedSSide, c, r)) {
                    refresh_pristine(*touch->st, TerrainPlane::Splat0, c, r, buf[0].data() + at);
                    if (maps == 2) refresh_pristine(*touch->st, TerrainPlane::Splat1, c, r, buf[1].data() + at);
                }
            }
            float wt[8] = {};
            float sum = 0.0f;
            for (int k = 0; k < maps; ++k)
                for (int ch = 0; ch < 4; ++ch) {
                    wt[k * 4 + ch] = float(buf[k][at + std::size_t(ch)]);
                    sum += wt[k * 4 + ch];
                }
            if (sum <= 0.0f) {
                wt[0] = 1.0f;
            } else {
                for (int ch = 0; ch < 4 * maps; ++ch) wt[ch] /= sum;
            }
            const float amount = float(wgt);
            for (int ch = 0; ch < 4 * maps; ++ch)
                wt[ch] = (ch == layer) ? wt[ch] + (1.0f - wt[ch]) * amount : wt[ch] * (1.0f - amount);
            std::uint8_t bytes[8];
            quantize_weights(wt, 4 * maps, bytes);
            for (int k = 0; k < maps; ++k)
                for (int ch = 0; ch < 4; ++ch) buf[k][at + std::size_t(ch)] = bytes[k * 4 + ch];
        });
        if (splatTexels) *splatTexels += count;
        if (write && count > 0) {
            write_block(h, TerrainPlane::Splat0, rs, std::move(buf[0]));
            if (maps == 2) write_block(h, TerrainPlane::Splat1, rs, std::move(buf[1]));
        }
    }
}

// The rectangles a modifier covers on this terrain.
// The side of the splat lattice a modifier paints on: the maps' own, or (a dry run before the maps exist) the size terrain.paint would make.
int splat_size_for(const TerrainHeights& h, const TerrainSplineParams& p) {
    if (p.paintLayer < 0) return 0;
    if (h.splat[0].valid()) return h.splat[0].size;
    if (h.splat[1].valid()) return h.splat[1].size;
    return std::min(h.cells(), 1024);
}

void entry_rects(const Geometry& g, const TerrainHeights& h, const TerrainSplineBand& band, TerrainRect& rectH,
                 TerrainRect& rectS) {
    double minX, minZ, maxX, maxZ;
    band.ground_bounds(minX, minZ, maxX, maxZ);
    rectH = grid_rect(g, g.heights, minX, minZ, maxX, maxZ);
    rectS = {};
    const int size = splat_size_for(h, band.params());
    if (size > 0) rectS = grid_rect(g, splat_lattice(size), minX, minZ, maxX, maxZ);
}

void join_rect(TerrainRect& a, const TerrainRect& b) { a.join(b); }

bool same_matrix(const Mat4& a, const Mat4& b) { return std::memcmp(a.m, b.m, sizeof(a.m)) == 0; }

// ------------------------------------------------------------------------------------------------ re-applying a region

// Whether the tiles the regions need fit in the pristine budget. Checked before anything changes, so a refusal leaves the state as it was.
Result<void> check_budget(TerrainHeights& h, const TerrainSplineState& st, const TerrainRect& regionH,
                          const TerrainRect& regionS) {
    std::uint64_t need = 0;
    need += missing_bytes(h, st, TerrainPlane::Heights, regionH);
    need += missing_bytes(h, st, TerrainPlane::Splat0, regionS);
    need += missing_bytes(h, st, TerrainPlane::Splat1, regionS);
    if (st.pristineBytes + need > kTerrainSplineMaxPristineBytes)
        return make_error(
            std::format("The terrain would keep {} MB of original samples under its spline modifiers, more than the {} "
                        "MB allowed.",
                        (st.pristineBytes + need) >> 20, kTerrainSplineMaxPristineBytes >> 20),
            "Use a narrower width or falloff, fewer splines, or remove a modifier (terrain.remove_spline).");
    return {};
}

// Puts the pristine samples back where a modifier had written them inside the regions (and nowhere else) and applies every modifier that
// meets them again, in order. With `captureFirst` the tiles the regions need are kept first (check_budget said they fit). Returns the
// number of height samples it put back.
std::uint64_t rebuild(const World& world, const Geometry& g, TerrainHeights& h, TerrainSplineState& st,
                      const TerrainRect& regionH, const TerrainRect& regionS, bool captureFirst) {
    ensure_masks(h, st);
    if (captureFirst) {
        capture(h, st, TerrainPlane::Heights, regionH);
        capture(h, st, TerrainPlane::Splat0, regionS);
        capture(h, st, TerrainPlane::Splat1, regionS);
    }
    const Bits oldH = st.touchedH, oldS = st.touchedS;  // the masks before this re-apply
    bits_clear_rect(st.touchedH, st.touchedHSide, regionH);
    bits_clear_rect(st.touchedS, st.touchedSSide, regionS);
    const std::uint64_t restored = restore(h, st, TerrainPlane::Heights, regionH, oldH, st.touchedHSide);
    restore(h, st, TerrainPlane::Splat0, regionS, oldS, st.touchedSSide);
    restore(h, st, TerrainPlane::Splat1, regionS, oldS, st.touchedSSide);
    const Touch touch{&st, &oldH, &oldS};
    for (const TerrainSplineEntry& e : st.entries) {
        if (intersect(e.heights, regionH).empty() && intersect(e.splat, regionS).empty()) continue;
        auto band = TerrainSplineBand::make(world, e.spline, e.params);
        if (!band.ok()) continue;  // its spline changed to something unusable since: it has nothing to apply
        apply_entry(g, h, band.value(), e.heights, e.splat, regionH, regionS, splat_size_for(h, e.params), true,
                    nullptr, nullptr, nullptr, &touch);
    }
    return restored;
}

void sort_entries(TerrainSplineState& st) {
    std::stable_sort(st.entries.begin(), st.entries.end(),
                     [](const TerrainSplineEntry& a, const TerrainSplineEntry& b) {
                         if (a.params.priority != b.params.priority) return a.params.priority < b.params.priority;
                         if (a.splineId != b.splineId)
                             return a.splineId < b.splineId;  // the id survives a reload, an entity handle does not
                         return a.spline.bits() < b.spline.bits();
                     });
}

// A modifier (or a foliage record) whose entity is gone but whose id exists again is linked to that entity: the scene was loaded again
// (Play, Stop, an undo of the editor) and the entities have new handles.
void relink(const World& world, TerrainSplineState& st) {
    auto again = [&](Entity& e, const std::string& id, bool needsSpline) {
        if (id.empty() || (world.alive(e) && (!needsSpline || world.get<Spline>(e)))) return;
        const Entity f = world.find_by_id(id);
        if (world.alive(f) && f != e && (!needsSpline || world.get<Spline>(f))) e = f;
    };
    for (TerrainSplineEntry& e : st.entries) {
        again(e.spline, e.splineId, true);
        for (TerrainSplineFoliage& f : e.foliage) again(f.foliage, f.id, false);
    }
}

struct Target {
    Entity terrain = kNullEntity;
    const Terrain3D* t = nullptr;
    std::shared_ptr<TerrainHeights> heights;
    Geometry g;
};

Result<Target> open_target(const World& world, Entity terrain) {
    Target tg;
    tg.terrain = terrain;
    tg.t = world.get<Terrain3D>(terrain);
    if (!tg.t) return make_error("The entity has no Terrain component.", "Pass the entity that has the Terrain.");
    std::string problem;
    tg.heights = world.terrain().heights(world, terrain, &problem);
    if (!tg.heights)
        return make_error(problem.empty() ? "The heightmap of the terrain cannot be used." : problem,
                          "Fix Terrain.heightmap (a square 16-bit PNG or .r16, 33 to 4097 samples per side).");
    auto g = make_geometry(world, terrain, *tg.t, *tg.heights);
    if (!g.ok()) return g.error();
    tg.g = g.value();
    return tg;
}

Result<void> check_params(const TerrainSplineParams& p, const Terrain3D& t) {
    auto finite = [](float v) { return std::isfinite(v); };
    if (!finite(p.width) || p.width < 0.0f || p.width > kSplineMaxWidth)
        return make_error(std::format("width {} is outside 0 .. {}", p.width, kSplineMaxWidth),
                          "Use metres, or 0 for the width of the spline's points.");
    if (!finite(p.falloff) || p.falloff < 0.0f || p.falloff > kTerrainSplineMaxFalloff)
        return make_error(std::format("falloff {} is outside 0 .. {}", p.falloff, kTerrainSplineMaxFalloff),
                          "Use metres of blend on each side, such as 6.");
    if (!finite(p.depth) || p.depth < 0.0f || p.depth > kTerrainSplineMaxDepth)
        return make_error(std::format("depth {} is outside 0 .. {}", p.depth, kTerrainSplineMaxDepth),
                          "Use metres below the curve, such as 1.5.");
    if (!finite(p.paintStrength) || p.paintStrength < 0.0f || p.paintStrength > 1.0f)
        return make_error(std::format("paintStrength {} is outside 0 .. 1", p.paintStrength),
                          "Use 1 for a full layer on the curve.");
    if (p.paintLayer < -1 || p.paintLayer >= kTerrainSplatMaps * 4)
        return make_error(std::format("paintLayer {} is not a layer", p.paintLayer),
                          "Use -1 (none) or a layer index 0 .. 7.");
    const int layerCount = t.layers.is_array() ? int(t.layers.size()) : 0;
    if (p.paintLayer >= 0 && layerCount > 0 && p.paintLayer >= layerCount)
        return make_error(
            std::format("Layer {} does not exist: Terrain.layers has {} layer(s)", p.paintLayer, layerCount),
            "Add the layer to Terrain.layers first, or paint a layer below " + std::to_string(layerCount) + ".");
    return {};
}

TerrainSplineEntry* find_entry(TerrainSplineState& st, Entity spline) {
    for (TerrainSplineEntry& e : st.entries)
        if (e.spline == spline) return &e;
    return nullptr;
}

}  // namespace

// ------------------------------------------------------------------------------------------------ the band

Result<TerrainSplineBand> TerrainSplineBand::make(const World& world, Entity spline,
                                                  const TerrainSplineParams& params) {
    const Spline* sp = world.get<Spline>(spline);
    if (!sp)
        return make_error("The entity has no Spline component.",
                          "Pass the entity that has the Spline (the points of the road or river).");
    if (sp->space == SplineSpace::Space2D)
        return make_error("A 2D spline lies in the XY plane and cannot shape a terrain.",
                          "Set Spline.space to \"3d\" (the points' x, y and z are metres east, up and south).");
    const Mat4 m = world.world_matrix(spline);
    std::vector<SplinePoint> pts = spline_points_from_json(sp->points, sp->width);
    if (pts.size() < 2)
        return make_error("The spline has fewer than 2 points, so it has no length.",
                          "Give Spline.points at least two points.");
    auto len = [&](int col) {
        return std::sqrt(m.at(col, 0) * m.at(col, 0) + m.at(col, 1) * m.at(col, 1) + m.at(col, 2) * m.at(col, 2));
    };
    const float scale = 0.5f * (len(0) + len(2));
    if (!(scale > 1e-6f) || !std::isfinite(scale))
        return make_error("The transform of the Spline's entity has a scale of 0.", "Give it a scale above 0.");
    TerrainSplineBand b;
    b.params_ = params;
    double widest = 0.0;
    for (SplinePoint& p : pts) {
        p.position = m.transform_point(p.position);
        p.tangentIn = m.transform_dir(p.tangentIn);
        p.tangentOut = m.transform_dir(p.tangentOut);
        p.width *= scale;
        widest = std::max(widest, double(p.width));
        if (!std::isfinite(p.position.x) || !std::isfinite(p.position.y) || !std::isfinite(p.position.z))
            return make_error("A point of the spline is not a finite number in world space.",
                              "Fix Spline.points or the entity's Transform.");
    }
    b.maxHalf_ = 0.5 * (params.width > 0.0f ? double(params.width) : widest);
    if (!(b.maxHalf_ > 0.0))
        return make_error("The band has no width: every point has width 0 and the modifier gives none.",
                          "Pass width (metres), or give the spline's points a width.");
    b.world_ = build_spline_curve(pts, sp->closed, SplineSpace::Space3D, Vec3{0.0f, 1.0f, 0.0f});
    b.ground_ = b.world_;
    for (SplineSpan& s : b.ground_.spans) s.p0[1] = s.c1[1] = s.c2[1] = s.p3[1] = 0.0;
    for (SplineTableEntry& e : b.ground_.table) e.pos[1] = 0.0;
    for (SplineBox& x : b.ground_.boxes) x.min[1] = x.max[1] = 0.0;
    for (SplinePoint& p : b.ground_.points) p.position.y = 0.0f;
    const SplineBounds bb = spline_bounds(b.world_);
    b.boundsMin_[0] = double(bb.min.x);
    b.boundsMin_[1] = double(bb.min.z);
    b.boundsMax_[0] = double(bb.max.x);
    b.boundsMax_[1] = double(bb.max.z);
    return b;
}

TerrainSplineBand::Hit TerrainSplineBand::query(double x, double z) const {
    Hit h;
    const SplineNearest n = spline_nearest(ground_, Vec3{float(x), 0.0f, float(z)});
    h.distance = std::sqrt(std::max(n.squaredDistance, 0.0));
    const SplineSample s = spline_sample(world_, n.distance);
    h.y = double(s.position.y);
    h.halfWidth = params_.width > 0.0f ? 0.5 * double(params_.width) : 0.5 * double(s.width);
    return h;
}

double TerrainSplineBand::weight(double distance, double halfWidth) const {
    if (distance <= halfWidth) return 1.0;
    const double f = double(params_.falloff);
    if (!(f > 0.0)) return 0.0;
    const double t = (distance - halfWidth) / f;
    if (t >= 1.0) return 0.0;
    return params_.shape == TerrainSplineShape::Linear ? 1.0 - t : 1.0 - t * t * (3.0 - 2.0 * t);
}

void TerrainSplineBand::ground_bounds(double& minX, double& minZ, double& maxX, double& maxZ) const {
    const double r = reach();
    minX = boundsMin_[0] - r;
    minZ = boundsMin_[1] - r;
    maxX = boundsMax_[0] + r;
    maxZ = boundsMax_[1] + r;
}

// ------------------------------------------------------------------------------------------------ the public functions

const TerrainSplineState* terrain_spline_state(const World& world, Entity terrain) {
    auto h = world.terrain().find(terrain);
    if (!h || !h->splines) return nullptr;
    relink(world, *h->splines);
    return h->splines.get();
}

Result<TerrainSplineReport> terrain_spline_plan(const World& world, Entity terrain, Entity spline,
                                                const TerrainSplineParams& params) {
    auto tg = open_target(world, terrain);
    if (!tg.ok()) return tg.error();
    auto ok = check_params(params, *tg->t);
    if (!ok.ok()) return ok.error();
    auto band = TerrainSplineBand::make(world, spline, params);
    if (!band.ok()) return band.error();
    TerrainSplineReport rep;
    entry_rects(tg->g, *tg->heights, band.value(), rep.heights, rep.splat);
    apply_entry(tg->g, *tg->heights, band.value(), rep.heights, rep.splat, rep.heights, rep.splat,
                splat_size_for(*tg->heights, params), false, &rep.heightSamples, &rep.splatTexels, &rep.clamped);
    const TerrainSplineState* st = terrain_spline_state(world, terrain);
    rep.pristineBytes = st ? st->pristineBytes : 0;
    rep.modifiers = st ? int(st->entries.size()) : 0;
    return rep;
}

Result<TerrainSplineReport> terrain_spline_apply(World& world, Entity terrain, Entity spline,
                                                 const TerrainSplineParams& params) {
    auto tg = open_target(world, terrain);
    if (!tg.ok()) return tg.error();
    TerrainHeights& h = *tg->heights;
    auto ok = check_params(params, *tg->t);
    if (!ok.ok()) return ok.error();
    if (params.paintLayer >= 0 && !h.splat[0].valid())
        return make_error("The terrain has no splat map to paint a layer on.",
                          "terrain.apply_spline makes the maps; or run terrain.paint once, or leave paintLayer out.");
    if (params.paintLayer >= 4 && !h.splat[1].valid())
        return make_error("Layer " + std::to_string(params.paintLayer) +
                              " lives in splat map 1, which the terrain does not have.",
                          "Paint that layer once with terrain.paint (it makes the map), or use a layer below 4.");
    auto band = TerrainSplineBand::make(world, spline, params);
    if (!band.ok()) return band.error();
    TerrainSplineState none;
    if (h.splines) relink(world, *h.splines);
    const TerrainSplineState& cur = h.splines ? *h.splines : none;
    const TerrainSplineEntry* oldEntry = h.splines ? find_entry(*h.splines, spline) : nullptr;
    if (!oldEntry && int(cur.entries.size()) >= kTerrainSplineMaxModifiers)
        return make_error(
            std::format("The terrain already has {} spline modifiers, the most it takes.", kTerrainSplineMaxModifiers),
            "Remove one with terrain.remove_spline.");
    TerrainSplineEntry fresh;
    fresh.spline = spline;
    fresh.splineId = world.id_of(spline);
    fresh.params = params;
    fresh.revision = world.entity_revision(spline);
    fresh.splineMatrix = world.world_matrix(spline);
    fresh.terrainMatrix = tg->g.m;
    entry_rects(tg->g, h, band.value(), fresh.heights, fresh.splat);
    TerrainRect regionH = fresh.heights, regionS = fresh.splat;
    if (oldEntry) {
        join_rect(regionH, oldEntry->heights);
        join_rect(regionS, oldEntry->splat);
    }
    // Everything that can be refused is checked before the first change: a refusal leaves the modifiers and the samples as they were.
    auto budget = check_budget(h, cur, regionH, regionS);
    if (!budget.ok()) return budget.error();
    if (!h.splines) h.splines = std::make_shared<TerrainSplineState>();
    TerrainSplineState& st = *h.splines;
    TerrainSplineEntry* old = find_entry(st, spline);
    if (old) {
        fresh.foliage = std::move(old->foliage);
        *old = std::move(fresh);
    } else {
        st.entries.push_back(std::move(fresh));
    }
    st.problem.clear();
    sort_entries(st);
    rebuild(world, tg->g, h, st, regionH, regionS, true);
    trim_pristine(h, st);
    world.bump_revision(terrain);
    TerrainSplineReport rep;
    TerrainSplineEntry* e = find_entry(st, spline);
    rep.heights = e->heights;
    rep.splat = e->splat;
    apply_entry(tg->g, h, band.value(), e->heights, e->splat, e->heights, e->splat, splat_size_for(h, params), false,
                &rep.heightSamples, &rep.splatTexels, &rep.clamped);
    rep.pristineBytes = st.pristineBytes;
    rep.modifiers = int(st.entries.size());
    return rep;
}

Result<TerrainSplineReport> terrain_spline_remove(World& world, Entity terrain, Entity spline) {
    auto tg = open_target(world, terrain);
    if (!tg.ok()) return tg.error();
    TerrainHeights& h = *tg->heights;
    if (h.splines) relink(world, *h.splines);
    TerrainSplineEntry* old = h.splines ? find_entry(*h.splines, spline) : nullptr;
    if (!old)
        return make_error("The spline has no modifier on this terrain.",
                          "terrain.apply_spline adds one. Modifiers live in memory and follow their spline by "
                          "id when the scene is loaded again; only reading the terrain's heightmap from disk again "
                          "drops them, and the ground saved there is then the new original.");
    TerrainSplineState& st = *h.splines;
    TerrainSplineReport rep;
    rep.heights = old->heights;
    rep.splat = old->splat;
    const TerrainRect regionH = old->heights, regionS = old->splat;
    st.entries.erase(std::remove_if(st.entries.begin(), st.entries.end(),
                                    [&](const TerrainSplineEntry& e) { return e.spline == spline; }),
                     st.entries.end());
    rep.heightSamples = rebuild(world, tg->g, h, st, regionH, regionS, false);
    trim_pristine(h, st);
    rep.pristineBytes = st.pristineBytes;
    rep.modifiers = int(st.entries.size());
    if (st.entries.empty()) h.splines.reset();
    world.bump_revision(terrain);
    return rep;
}

namespace {

// A digest of what a refresh is about to apply: the modifiers, the bytes kept, the terrain's matrix, size and revision, and for every changed
// spline its id, revision and matrix (and which modifiers are gone). The same digest means the same plan, so the same refusal.
std::uint64_t refusal_key(const World& world, Entity terrain, const TerrainSplineState& st, const Mat4& terrainMatrix,
                          const TerrainHeights& h, const std::vector<Entity>& gone, const std::vector<Entity>& stale) {
    std::uint64_t k = 1469598103934665603ull;  // FNV-1a
    auto mix = [&k](const void* data, std::size_t n) {
        const auto* b = static_cast<const std::uint8_t*>(data);
        for (std::size_t i = 0; i < n; ++i) k = (k ^ b[i]) * 1099511628211ull;
    };
    auto mix_u64 = [&mix](std::uint64_t v) { mix(&v, sizeof(v)); };
    mix_u64(st.entries.size());
    mix_u64(st.pristineBytes);
    mix_u64(std::uint64_t(h.samples));
    mix(terrainMatrix.m, sizeof(terrainMatrix.m));
    mix_u64(world.entity_revision(terrain));  // its size, height scale or splat changed
    for (const TerrainSplineEntry& e : st.entries) mix_u64(e.spline.bits());
    mix_u64(gone.size());
    for (Entity s : gone) mix_u64(s.bits());
    mix_u64(stale.size());
    for (Entity s : stale) {
        mix_u64(s.bits());
        mix_u64(world.entity_revision(s));
        const Mat4 m = world.world_matrix(s);
        mix(m.m, sizeof(m.m));
    }
    return k;
}

}  // namespace

int terrain_splines_refresh(World& world) {
    int written = 0;
    for (Entity terrain : world.terrain().entities()) {
        auto h = world.terrain().find(terrain);
        if (!h || !h->splines || h->splines->entries.empty() || !world.alive(terrain) || !world.get<Terrain3D>(terrain))
            continue;
        TerrainSplineState& st = *h->splines;
        relink(world, st);
        const Mat4 terrainMatrix = world.world_matrix(terrain);
        std::vector<Entity> gone;
        std::vector<Entity> stale;
        for (const TerrainSplineEntry& e : st.entries) {
            if (!world.alive(e.spline) || !world.get<Spline>(e.spline)) {
                gone.push_back(e.spline);
            } else if (world.entity_revision(e.spline) != e.revision ||
                       !same_matrix(world.world_matrix(e.spline), e.splineMatrix) ||
                       !same_matrix(terrainMatrix, e.terrainMatrix)) {
                stale.push_back(e.spline);
            }
        }
        if (gone.empty() && stale.empty()) continue;
        // The budget refused this very change before: nothing it looked at moved, so planning again would only refuse again.
        const std::uint64_t key = refusal_key(world, terrain, st, terrainMatrix, *h, gone, stale);
        if (st.refused && st.refusedKey == key) continue;
        auto g = make_geometry(world, terrain, *world.get<Terrain3D>(terrain), *h);
        if (!g.ok()) continue;
        // Plan first, change after: the new rectangles of the stale modifiers and the area they and the vanished ones cover.
        TerrainRect regionH, regionS;
        std::vector<std::pair<TerrainRect, TerrainRect>> fresh;  // per stale modifier: heights, splat
        for (Entity s : gone) {
            const TerrainSplineEntry* e = find_entry(st, s);
            join_rect(regionH, e->heights);
            join_rect(regionS, e->splat);
        }
        for (Entity s : stale) {
            const TerrainSplineEntry* e = find_entry(st, s);
            join_rect(regionH, e->heights);
            join_rect(regionS, e->splat);
            TerrainRect nh,
                ns;  // unusable for now (no points, a zero scale): it applies nothing until the spline is fixed
            auto band = TerrainSplineBand::make(world, s, e->params);
            if (band.ok()) entry_rects(g.value(), *h, band.value(), nh, ns);
            join_rect(regionH, nh);
            join_rect(regionS, ns);
            fresh.emplace_back(nh, ns);
        }
        // A refusal (the 256 MB budget) changes nothing, so the modifiers stay stale; it is said once, and tried again only when the
        // splines, the matrices, the modifiers or the bytes kept are not what the refusal saw.
        auto budget = check_budget(*h, st, regionH, regionS);
        if (!budget.ok()) {
            if (st.problem != budget.error().message)
                FA_WARN("terrain", "spline modifiers of '{}' not applied: {}", world.id_of(terrain),
                        budget.error().message);
            st.problem = budget.error().message;
            st.refused = true;
            st.refusedKey = key;
            ++st.refusals;
            continue;
        }
        st.problem.clear();
        st.refused = false;
        for (Entity s : gone)
            st.entries.erase(std::remove_if(st.entries.begin(), st.entries.end(),
                                            [&](const TerrainSplineEntry& x) { return x.spline == s; }),
                             st.entries.end());
        for (std::size_t i = 0; i < stale.size(); ++i) {
            TerrainSplineEntry* e = find_entry(st, stale[i]);
            e->revision = world.entity_revision(stale[i]);
            e->splineMatrix = world.world_matrix(stale[i]);
            e->terrainMatrix = terrainMatrix;
            e->heights = fresh[i].first;
            e->splat = fresh[i].second;
        }
        rebuild(world, g.value(), *h, st, regionH, regionS, true);
        trim_pristine(*h, st);
        world.bump_revision(terrain);
        ++written;
        if (st.entries.empty()) h->splines.reset();
    }
    return written;
}

// ------------------------------------------------------------------------------------------------ foliage

std::vector<std::uint32_t> terrain_spline_foliage_inside(const TerrainSplineBand& band, const Mat4& foliageWorld,
                                                         const std::vector<FoliageInstance>& instances) {
    std::vector<std::uint32_t> out;
    double minX, minZ, maxX, maxZ;
    band.ground_bounds(minX, minZ, maxX, maxZ);
    for (std::size_t i = 0; i < instances.size(); ++i) {
        const Vec3 p = foliageWorld.transform_point(instances[i].position);
        if (!(double(p.x) >= minX && double(p.x) <= maxX && double(p.z) >= minZ && double(p.z) <= maxZ)) continue;
        const TerrainSplineBand::Hit hit = band.query(double(p.x), double(p.z));
        if (hit.distance <= hit.halfWidth) out.push_back(std::uint32_t(i));
    }
    return out;
}

std::vector<FoliageInstance> terrain_spline_foliage_restore(const std::vector<FoliageInstance>& current,
                                                            const TerrainSplineFoliage& removed) {
    std::vector<FoliageInstance> out;
    out.reserve(current.size() + removed.instances.size());
    if (removed.indices.size() == removed.instances.size() &&
        current.size() + removed.indices.size() == removed.originalCount) {
        std::size_t ci = 0, ri = 0;
        for (std::uint32_t o = 0; o < removed.originalCount; ++o) {
            if (ri < removed.indices.size() && removed.indices[ri] == o)
                out.push_back(removed.instances[ri++]);
            else
                out.push_back(current[ci++]);
        }
        return out;
    }
    out = current;
    out.insert(out.end(), removed.instances.begin(), removed.instances.end());
    return out;
}

}  // namespace fa
