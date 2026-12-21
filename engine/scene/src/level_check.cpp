// level_check.h: leaks, slivers and reach of a greybox level. The header says what each group measures.
#include "fa/scene/level_check.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <format>
#include <limits>
#include <map>
#include <optional>
#include <string>
#include <tuple>
#include <utility>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/level_roles.h"

namespace fa {

const char* level_check_kind_name(LevelCheckKind kind) {
    switch (kind) {
        case LevelCheckKind::Leak: return "leak";
        case LevelCheckKind::DegenerateFace: return "degenerateFace";
        case LevelCheckKind::ThinWall: return "thinWall";
        case LevelCheckKind::ThinGap: return "thinGap";
        case LevelCheckKind::Unreachable: return "unreachable";
        case LevelCheckKind::TooTight: return "tooTight";
        case LevelCheckKind::StartNotOnFloor: return "startNotOnFloor";
        case LevelCheckKind::Skipped: return "skipped";
    }
    return "leak";
}

std::vector<std::string> level_check_kind_names() {
    std::vector<std::string> out;
    for (int k = 0; k <= int(LevelCheckKind::Skipped); ++k) out.push_back(level_check_kind_name(LevelCheckKind(k)));
    return out;
}

std::vector<std::string> level_check_group_names() { return {"leaks", "slivers", "reach"}; }

namespace {

constexpr double kInf = 1.0e6;
constexpr double kDegenerateArea = 1.0e-6;  // m2
constexpr double kOffsetX = 1.3e-5,
                 kOffsetZ = 2.9e-5;  // sample offset so no column centre lies on a vertex or an edge of a brush
constexpr int kMaxPassCells = 120;   // the wide-cell distance the clearance field can hold (uint8)

using D3 = std::array<double, 3>;

double sq(double v) { return v * v; }
double r2(double v) { return std::round(v * 100.0) / 100.0; }
std::string m2s(double v) { return std::format("{:.2f}", v); }
std::string pos_s(Vec3 p) { return std::format("({:.2f}, {:.2f}, {:.2f})", p.x, p.y, p.z); }

struct Span {  // a stretch of solid along one column
    float y0 = 0, y1 = 0, ny0 = 0, ny1 = 0;
    std::uint32_t tri0 = 0, tri1 = 0;
};
struct Hit {
    float y, ny;
    std::uint32_t tri;
};

struct Grid {
    double ox = 0, oy = 0, oz = 0, vs = 0;
    std::size_t nx = 0, ny = 0, nz = 0;
    std::size_t cols() const { return nx * nz; }
    std::size_t voxels() const { return nx * ny * nz; }
    double x_of(std::size_t i) const { return ox + (double(i) + 0.5) * vs; }
    double y_of(std::size_t j) const { return oy + (double(j) + 0.5) * vs; }
    double z_of(std::size_t k) const { return oz + (double(k) + 0.5) * vs; }
};

struct Ctx {
    const LevelDoc& doc;
    const LevelCheckOptions& o;
    LevelRoleMesh fold;
    std::vector<D3> pos;                  // positions of the folded mesh
    std::vector<std::uint32_t> triBrush;  // brush index of each triangle
    std::vector<LevelBounds> brushBounds;
    D3 bmin{}, bmax{};
    Grid g;
    std::vector<std::uint32_t> spanStart;  // per column, size cols + 1
    std::vector<Span> spans;
    std::size_t openColumns = 0;  // columns crossed an odd number of times
    LevelCheckReport rep;

    std::size_t triangles() const { return fold.mesh.indices.size() / 3; }
    D3 vtx(std::size_t t, int k) const { return pos[fold.mesh.indices[t * 3 + std::size_t(k)]]; }

    void add(LevelCheckKind kind, const char* severity, std::string message, std::string hint, Vec3 p, Vec3 lo, Vec3 hi,
             double measure = 0, std::size_t count = 0, std::vector<std::string> brushes = {}) {
        LevelFinding f;
        f.kind = kind;
        f.severity = severity;
        f.message = std::move(message);
        f.hint = std::move(hint);
        f.position = p;
        f.bmin = lo;
        f.bmax = hi;
        f.measure = measure;
        f.count = count;
        f.brushes = std::move(brushes);
        rep.findings.push_back(std::move(f));
    }
    void skipped(std::string message, std::string hint) {
        add(LevelCheckKind::Skipped, "info", std::move(message), std::move(hint), {}, {}, {});
    }

    // The ids of the (at most three) brushes whose bounds are nearest to `p`, nearest first, within 1.5 m (else the nearest one).
    std::vector<std::string> nearest_brushes(Vec3 p) const {
        std::vector<std::pair<double, std::size_t>> d;
        for (std::size_t b = 0; b < brushBounds.size(); ++b) {
            const LevelBounds& bb = brushBounds[b];
            const double dx = std::max({double(bb.min.x) - p.x, 0.0, double(p.x) - bb.max.x});
            const double dy = std::max({double(bb.min.y) - p.y, 0.0, double(p.y) - bb.max.y});
            const double dz = std::max({double(bb.min.z) - p.z, 0.0, double(p.z) - bb.max.z});
            d.emplace_back(std::sqrt(dx * dx + dy * dy + dz * dz), b);
        }
        std::sort(d.begin(), d.end());
        std::vector<std::string> out;
        for (const auto& [dist, b] : d) {
            if (out.size() >= 3 || (!out.empty() && dist > 1.5)) break;
            out.push_back(doc.brushes[b].id);
        }
        return out;
    }
    std::string brush_list(const std::vector<std::string>& ids) const {
        if (ids.empty()) return "no brush";
        std::string s;
        for (std::size_t i = 0; i < ids.size(); ++i) s += (i ? ", '" : "'") + ids[i] + "'";
        return s;
    }
    Vec3 vec(double x, double y, double z) const { return Vec3{float(x), float(y), float(z)}; }
    // The foot of the first brush tagged spawn or start (the middle of its bottom), and the radius to look for a floor around it.
    std::optional<Vec3> tagged_start(double* searchRadius = nullptr) const {
        for (std::size_t b = 0; b < doc.brushes.size(); ++b)
            for (const std::string& tag : doc.brushes[b].tags)
                if (tag == kLevelSpawnTag || tag == kLevelStartTag) {
                    const LevelBounds& bb = brushBounds[b];
                    if (searchRadius)
                        *searchRadius =
                            std::max(1.0, 0.5 * std::max(double(bb.max.x - bb.min.x), double(bb.max.z - bb.min.z)));
                    return Vec3{(bb.min.x + bb.max.x) * 0.5f, bb.min.y, (bb.min.z + bb.max.z) * 0.5f};
                }
        return std::nullopt;
    }
};

// ---- the grid and the columns of solid ----

// The grid for `vs` with `margin` cells of air around the level. False when it is over a limit; `cols` and `vox` are the counts.
bool plan_grid(const Ctx& x, double vs, std::size_t margin, bool needVoxels, Grid& g, double& cols, double& vox) {
    g.vs = vs;
    const double ex = x.bmax[0] - x.bmin[0], ey = x.bmax[1] - x.bmin[1], ez = x.bmax[2] - x.bmin[2];
    const double nxd = std::ceil(ex / vs) + 2.0 * double(margin) + 1.0;
    const double nyd = std::ceil(ey / vs) + 2.0 * double(margin) + 1.0;
    const double nzd = std::ceil(ez / vs) + 2.0 * double(margin) + 1.0;
    cols = nxd * nzd;
    vox = cols * nyd;
    if (cols > double(kLevelCheckMaxColumns) || (needVoxels && vox > double(kLevelCheckMaxVoxels))) return false;
    g.nx = std::size_t(nxd);
    g.ny = std::size_t(nyd);
    g.nz = std::size_t(nzd);
    g.ox = x.bmin[0] - double(margin) * vs;
    g.oy = x.bmin[1] - double(margin) * vs;
    g.oz = x.bmin[2] - double(margin) * vs;
    return true;
}

Result<void> make_grid(Ctx& x, bool needVoxels) {
    const LevelCheckOptions& o = x.o;
    const bool explicitSize = o.voxelSize > 0;
    double vs = explicitSize ? double(o.voxelSize) : std::clamp(double(o.radius) * 0.5, 0.02, 1.0);
    // the clearance field is a byte: the wide-cell distance (radius / voxelSize) must fit
    const double minVs = double(o.radius) / double(kMaxPassCells - 4);
    if (vs < minVs) {
        if (explicitSize)
            return Error{
                std::format("voxelSize {} is too small for radius {}: the clearance field holds at most {} voxels "
                            "across a radius",
                            o.voxelSize, o.radius, kMaxPassCells - 4),
                std::format("Use a voxelSize of at least {:.3f} (radius / {}) or a smaller radius.", minVs + 5e-4,
                            kMaxPassCells - 4)};
        vs = minVs;
    }
    for (int attempt = 0; attempt < 12; ++attempt) {
        const std::size_t margin = needVoxels ? std::size_t(std::ceil(double(o.radius) / vs + 0.5)) + 3 : 3;
        double cols = 0, vox = 0;
        Grid g;
        if (plan_grid(x, vs, margin, needVoxels, g, cols, vox)) {
            x.g = g;
            x.rep.voxelSize = float(vs);
            x.rep.columns = g.cols();
            x.rep.voxels = needVoxels ? g.voxels() : 0;
            if (!explicitSize && vs > std::clamp(double(o.radius) * 0.5, 0.02, 1.0) * 1.0001)
                x.skipped(std::format(
                              "The voxel size was raised to {:.3f} m (radius / 2 = {:.3f}) so that the level fits the "
                              "grid limits: gaps narrower than that are not seen.",
                              vs, double(o.radius) * 0.5),
                          "Check a part of the level at a time, or pass a voxelSize you choose.");
            return {};
        }
        const double f = std::max(std::sqrt(cols / double(kLevelCheckMaxColumns)),
                                  needVoxels ? det::f64::cbrt(vox / double(kLevelCheckMaxVoxels)) : 0.0);
        const double needed = std::ceil(vs * std::max(f, 1.0) * 1.03 * 1000.0) / 1000.0;
        if (explicitSize || vs >= 4.0)
            return Error{
                std::format("The level needs {:.0f} columns and {:.0f} voxels at voxelSize {:.3f}; the limits are {} "
                            "and {}",
                            cols, needVoxels ? vox : 0.0, vs, kLevelCheckMaxColumns, kLevelCheckMaxVoxels),
                std::format("Raise voxelSize to at least {:.3f}, or leave it out to let the check choose.", needed)};
        vs = std::min(4.0, needed);
    }
    return Error{"The level is too large to check.",
                 "Check a part of the level: copy it into a smaller level document."};
}

// Crossings of every column with the folded surface, paired into spans of solid.
Result<void> build_spans(Ctx& x) {
    const Grid& g = x.g;
    std::vector<std::vector<Hit>> hits(g.cols());
    std::size_t total = 0;
    for (std::size_t t = 0; t < x.triangles(); ++t) {
        const D3 a = x.vtx(t, 0), b = x.vtx(t, 1), c = x.vtx(t, 2);
        const double ux = b[0] - a[0], uy = b[1] - a[1], uz = b[2] - a[2];
        const double vx = c[0] - a[0], vy = c[1] - a[1], vz = c[2] - a[2];
        const double nxv = uy * vz - uz * vy, nyv = uz * vx - ux * vz, nzv = ux * vy - uy * vx;
        const double len = std::sqrt(nxv * nxv + nyv * nyv + nzv * nzv);
        if (len < 1.0e-12 || std::fabs(nyv) < 1.0e-6 * len)
            continue;  // no area, or a vertical face: no column crosses it
        const double ny = nyv / len;
        auto lo = [&](int k, double origin, double off, std::size_t n) {
            const double mn = std::min({a[std::size_t(k)], b[std::size_t(k)], c[std::size_t(k)]});
            return std::size_t(std::clamp(std::ceil((mn - origin - off) / g.vs - 0.5), 0.0, double(n) - 1.0));
        };
        auto hi = [&](int k, double origin, double off, std::size_t n) {
            const double mx = std::max({a[std::size_t(k)], b[std::size_t(k)], c[std::size_t(k)]});
            return std::size_t(std::clamp(std::floor((mx - origin - off) / g.vs - 0.5), 0.0, double(n) - 1.0));
        };
        const std::size_t i0 = lo(0, g.ox, kOffsetX, g.nx), i1 = hi(0, g.ox, kOffsetX, g.nx);
        const std::size_t k0 = lo(2, g.oz, kOffsetZ, g.nz), k1 = hi(2, g.oz, kOffsetZ, g.nz);
        for (std::size_t k = k0; k <= k1; ++k) {
            const double pz = g.z_of(k) + kOffsetZ;
            for (std::size_t i = i0; i <= i1; ++i) {
                const double px = g.x_of(i) + kOffsetX;
                const double w0 = (b[0] - a[0]) * (pz - a[2]) - (b[2] - a[2]) * (px - a[0]);
                const double w1 = (c[0] - b[0]) * (pz - b[2]) - (c[2] - b[2]) * (px - b[0]);
                const double w2 = (a[0] - c[0]) * (pz - c[2]) - (a[2] - c[2]) * (px - c[0]);
                if (!((w0 > 0 && w1 > 0 && w2 > 0) || (w0 < 0 && w1 < 0 && w2 < 0))) continue;
                if (++total > kLevelCheckMaxHits)
                    return Error{
                        std::format("The level crosses its grid columns more than {} times at voxelSize {:.3f}",
                                    kLevelCheckMaxHits, g.vs),
                        "Raise voxelSize, or check a smaller part of the level."};
                const double y = a[1] - (nxv * (px - a[0]) + nzv * (pz - a[2])) / nyv;
                hits[k * g.nx + i].push_back(Hit{float(y), float(ny), std::uint32_t(t)});
            }
        }
    }
    x.spanStart.assign(g.cols() + 1, 0);
    for (std::size_t c = 0; c < g.cols(); ++c) {
        auto& h = hits[c];
        std::sort(h.begin(), h.end(),
                  [](const Hit& p, const Hit& q) { return p.y != q.y ? p.y < q.y : p.tri < q.tri; });
        if (h.size() % 2 != 0) {
            ++x.openColumns;
            h.pop_back();
        }
        for (std::size_t s = 0; s + 1 < h.size(); s += 2) {
            if (h[s + 1].y - h[s].y < 1.0e-5f) continue;
            x.spans.push_back(Span{h[s].y, h[s + 1].y, h[s].ny, h[s + 1].ny, h[s].tri, h[s + 1].tri});
        }
        x.spanStart[c + 1] = std::uint32_t(x.spans.size());
        std::vector<Hit>().swap(h);
    }
    return {};
}

// ---- leaks ----

struct Vox {
    std::size_t nx, ny, nz;
    std::size_t plane() const { return nx * nz; }
    std::size_t total() const { return nx * ny * nz; }
    std::size_t at(std::size_t i, std::size_t j, std::size_t k) const { return (j * nz + k) * nx + i; }
    void decode(std::size_t c, std::size_t& i, std::size_t& j, std::size_t& k) const {
        i = c % nx;
        const std::size_t r = c / nx;
        k = r % nz;
        j = r / nz;
    }
    // The 6-neighbours of cell `c` in a fixed order (-x, +x, -z, +z, -y, +y); returns how many.
    int neighbours(std::size_t c, std::size_t out[6]) const {
        std::size_t i, j, k;
        decode(c, i, j, k);
        int n = 0;
        if (i > 0) out[n++] = c - 1;
        if (i + 1 < nx) out[n++] = c + 1;
        if (k > 0) out[n++] = c - nx;
        if (k + 1 < nz) out[n++] = c + nx;
        if (j > 0) out[n++] = c - plane();
        if (j + 1 < ny) out[n++] = c + plane();
        return n;
    }
    bool border(std::size_t c) const {
        std::size_t i, j, k;
        decode(c, i, j, k);
        return i == 0 || j == 0 || k == 0 || i + 1 == nx || j + 1 == ny || k + 1 == nz;
    }
};

void check_leaks(Ctx& x) {
    const Grid& g = x.g;
    const Vox vx{g.nx, g.ny, g.nz};
    const std::size_t N = vx.total();
    constexpr std::size_t kNone = std::numeric_limits<std::size_t>::max();

    // occupancy from the spans, and the lowest and highest solid voxel of each column
    std::vector<std::uint8_t> occ(N, 0);
    std::vector<std::int32_t> top(g.cols(), -1), bot(g.cols(), std::numeric_limits<std::int32_t>::max());
    for (std::size_t k = 0; k < g.nz; ++k)
        for (std::size_t i = 0; i < g.nx; ++i) {
            const std::size_t col = k * g.nx + i;
            for (std::uint32_t s = x.spanStart[col]; s < x.spanStart[col + 1]; ++s) {
                const double j0 = std::ceil((double(x.spans[s].y0) - g.oy) / g.vs - 0.5);
                const double j1 = std::floor((double(x.spans[s].y1) - g.oy) / g.vs - 0.5);
                if (j1 < 0 || j0 > double(g.ny) - 1.0 || j1 < j0) continue;
                const std::size_t a = std::size_t(std::clamp(j0, 0.0, double(g.ny) - 1.0));
                const std::size_t b = std::size_t(std::clamp(j1, 0.0, double(g.ny) - 1.0));
                for (std::size_t j = a; j <= b; ++j) occ[vx.at(i, j, k)] = 1;
                top[col] = std::max(top[col], std::int32_t(b));
                bot[col] = std::min(bot[col], std::int32_t(a));
            }
        }

    // clearance: the squared distance, in voxels, from each voxel to the nearest solid voxel (exact, separable: Felzenszwalb)
    const double tPass = double(x.o.radius) / g.vs + 0.5;  // a voxel this far from solid fits a body of `radius`
    const int cap2 = int(std::ceil(tPass * tPass)) + 1;
    std::vector<float> d2f(N);
    for (std::size_t c = 0; c < N; ++c) d2f[c] = occ[c] ? 0.0f : 1.0e9f;
    {
        const std::size_t longest = std::max({vx.nx, vx.ny, vx.nz});
        std::vector<float> line(longest), outl(longest);
        std::vector<int> v(longest);
        std::vector<double> z(longest + 1);
        auto dt1 = [&](std::size_t n) {
            int k = 0;
            v[0] = 0;
            z[0] = -1.0e30;
            z[1] = 1.0e30;
            for (std::size_t q = 1; q < n; ++q) {
                double s;
                for (;;) {
                    const double fq = double(line[q]) + double(q) * double(q);
                    const double fv = double(line[std::size_t(v[std::size_t(k)])]) +
                                      double(v[std::size_t(k)]) * double(v[std::size_t(k)]);
                    s = (fq - fv) / (2.0 * double(q) - 2.0 * double(v[std::size_t(k)]));
                    if (s <= z[std::size_t(k)] && k > 0)
                        --k;
                    else
                        break;
                }
                if (s <= z[std::size_t(k)]) {  // k == 0 and the new parabola covers the first
                    v[0] = int(q);
                    z[0] = -1.0e30;
                    z[1] = 1.0e30;
                    continue;
                }
                ++k;
                v[std::size_t(k)] = int(q);
                z[std::size_t(k)] = s;
                z[std::size_t(k) + 1] = 1.0e30;
            }
            k = 0;
            for (std::size_t q = 0; q < n; ++q) {
                while (z[std::size_t(k) + 1] < double(q)) ++k;
                const double dq = double(q) - double(v[std::size_t(k)]);
                outl[q] = float(std::min(1.0e9, dq * dq + double(line[std::size_t(v[std::size_t(k)])])));
            }
        };
        for (std::size_t j = 0; j < vx.ny; ++j)
            for (std::size_t k = 0; k < vx.nz; ++k) {
                for (std::size_t i = 0; i < vx.nx; ++i) line[i] = d2f[vx.at(i, j, k)];
                dt1(vx.nx);
                for (std::size_t i = 0; i < vx.nx; ++i) d2f[vx.at(i, j, k)] = outl[i];
            }
        for (std::size_t j = 0; j < vx.ny; ++j)
            for (std::size_t i = 0; i < vx.nx; ++i) {
                for (std::size_t k = 0; k < vx.nz; ++k) line[k] = d2f[vx.at(i, j, k)];
                dt1(vx.nz);
                for (std::size_t k = 0; k < vx.nz; ++k) d2f[vx.at(i, j, k)] = outl[k];
            }
        for (std::size_t k = 0; k < vx.nz; ++k)
            for (std::size_t i = 0; i < vx.nx; ++i) {
                for (std::size_t j = 0; j < vx.ny; ++j) line[j] = d2f[vx.at(i, j, k)];
                dt1(vx.ny);
                for (std::size_t j = 0; j < vx.ny; ++j) d2f[vx.at(i, j, k)] = std::min(outl[j], float(cap2));
            }
    }
    // wide voxels: a body of `radius` can stand with its centre there. A gap the body passes joins the wide voxels on both sides.
    auto wide = [&](std::size_t c) { return !occ[c] && double(d2f[c]) >= tPass * tPass - 1e-9; };
    std::vector<std::size_t> queue;
    queue.reserve(1024);
    std::size_t nb[6];

    // the pieces of wide air, in the order of their first voxel
    std::vector<std::int32_t> comp(N, -1);
    std::vector<std::uint8_t> compOutside, compRoofed;
    std::vector<std::size_t> compFirst, compRoofCell;
    for (std::size_t c0 = 0; c0 < N; ++c0) {
        if (!wide(c0) || comp[c0] >= 0) continue;
        const std::int32_t id = std::int32_t(compOutside.size());
        compOutside.push_back(0);
        compRoofed.push_back(0);
        compFirst.push_back(c0);
        compRoofCell.push_back(kNone);
        queue.clear();
        queue.push_back(c0);
        comp[c0] = id;
        for (std::size_t q = 0; q < queue.size(); ++q) {
            const std::size_t c = queue[q];
            if (vx.border(c)) compOutside[std::size_t(id)] = 1;
            if (!compRoofed[std::size_t(id)]) {
                std::size_t i, j, k;
                vx.decode(c, i, j, k);
                const std::size_t col = k * g.nx + i;
                if (std::int32_t(j) > bot[col] && std::int32_t(j) < top[col]) {
                    compRoofed[std::size_t(id)] = 1;
                    compRoofCell[std::size_t(id)] = c;
                }
            }
            const int n = vx.neighbours(c, nb);
            for (int m = 0; m < n; ++m)
                if (wide(nb[m]) && comp[nb[m]] < 0) {
                    comp[nb[m]] = id;
                    queue.push_back(nb[m]);
                }
        }
    }

    // the start's piece: the wide air nearest to it through air (a few voxels): the open air is a warning; a closed piece is checked
    // like a room
    std::int32_t startComp = -1;
    const std::optional<Vec3> startPoint = x.o.start ? x.o.start : x.tagged_start();
    if (startPoint) {
        const Vec3 s = *startPoint;
        const double fi = std::floor((double(s.x) - g.ox) / g.vs), fk = std::floor((double(s.z) - g.oz) / g.vs);
        double fj = std::floor((double(s.y) - g.oy) / g.vs) + 1.0;
        if (fi >= 0 && fk >= 0 && fi < double(g.nx) && fk < double(g.nz)) {
            const std::size_t i = std::size_t(fi), k = std::size_t(fk);
            for (int up = 0; up < 40 && fj >= 0 && fj < double(g.ny); ++up, fj += 1.0) {
                const std::size_t c0 = vx.at(i, std::size_t(fj), k);
                if (occ[c0]) continue;
                // breadth first through air for the nearest wide voxel
                std::vector<std::size_t> seen{c0};
                std::vector<int> depth{0};
                std::vector<std::uint8_t> visited(N, 0);
                visited[c0] = 1;
                const int maxDepth = int(std::ceil(tPass)) + 2;
                for (std::size_t q = 0; q < seen.size() && startComp < 0; ++q) {
                    if (comp[seen[q]] >= 0) {
                        startComp = comp[seen[q]];
                        break;
                    }
                    if (depth[q] >= maxDepth) continue;
                    const int n = vx.neighbours(seen[q], nb);
                    for (int m = 0; m < n; ++m)
                        if (!occ[nb[m]] && !visited[nb[m]]) {
                            visited[nb[m]] = 1;
                            seen.push_back(nb[m]);
                            depth.push_back(depth[q] + 1);
                        }
                }
                break;
            }
        }
        if (startComp >= 0 && compOutside[std::size_t(startComp)])
            x.add(LevelCheckKind::Leak, "warning",
                  "The start " + pos_s(s) +
                      " reaches the outside of the level: it is in the open, or in a room that has an "
                      "opening the character fits through (a doorway, a window the size of one) to the outside.",
                  "Start inside a closed room, or accept it when the opening is meant (a doorway to a courtyard).", s,
                  s, s, 0, 1, x.nearest_brushes(s));
    }

    // rooms: pieces that are not the outside and have a roofed wide voxel (or hold the start)
    std::vector<std::int32_t> roomOfComp(compOutside.size(), -1);
    std::vector<std::size_t> roomComp;
    for (std::size_t id = 0; id < compOutside.size(); ++id)
        if (!compOutside[id] && (compRoofed[id] || std::int32_t(id) == startComp)) {
            roomOfComp[id] = std::int32_t(roomComp.size());
            roomComp.push_back(id);
        }
    if (roomComp.empty()) return;

    // From every room at once along the widest way through the air to the outside (a priority queue in buckets of clearance, widest
    // first): the clearance of the way is its narrowest voxel, the gap. A body-wide opening joined the pieces above, so a way that
    // is left is narrower than the body.
    std::vector<std::int32_t> lab(N, -1), bestb(N, -1);
    std::vector<std::uint32_t> par(N, std::numeric_limits<std::uint32_t>::max());
    std::vector<std::uint8_t> done(N, 0);
    std::vector<std::size_t> leakFrom(roomComp.size(), kNone);
    std::vector<std::vector<std::uint32_t>> buckets(std::size_t(cap2) + 1);
    std::vector<std::size_t> head(buckets.size(), 0);
    for (std::size_t c = 0; c < N; ++c)
        if (comp[c] >= 0 && roomOfComp[std::size_t(comp[c])] >= 0) {
            lab[c] = roomOfComp[std::size_t(comp[c])];
            bestb[c] = cap2;
            buckets[std::size_t(cap2)].push_back(std::uint32_t(c));
        }
    for (int cur = cap2; cur >= 0; --cur) {
        auto& bk = buckets[std::size_t(cur)];
        while (head[std::size_t(cur)] < bk.size()) {
            const std::size_t c = bk[head[std::size_t(cur)]++];
            if (done[c]) continue;
            done[c] = 1;
            if (lab[c] < 0) lab[c] = lab[par[c]];
            const std::int32_t L = lab[c];
            const int n = vx.neighbours(c, nb);
            for (int m = 0; m < n; ++m) {
                const std::size_t e = nb[m];
                if (occ[e] || done[e]) continue;
                if (comp[e] >= 0) {
                    if (compOutside[std::size_t(comp[e])]) {
                        if (leakFrom[std::size_t(L)] == kNone) leakFrom[std::size_t(L)] = c;
                        continue;
                    }
                    if (roomOfComp[std::size_t(comp[e])] >= 0) continue;
                }
                const std::int32_t b = std::min<std::int32_t>(cur, std::int32_t(d2f[e]));
                if (b > bestb[e]) {
                    bestb[e] = b;
                    par[e] = std::uint32_t(c);
                    buckets[std::size_t(b)].push_back(std::uint32_t(e));
                }
            }
        }
    }

    for (std::size_t r = 0; r < roomComp.size(); ++r) {
        if (leakFrom[r] == kNone) continue;
        std::vector<std::size_t> path;
        for (std::size_t c = leakFrom[r]; c != kNone;) {
            path.push_back(c);
            c = par[c] == std::numeric_limits<std::uint32_t>::max() ? kNone : std::size_t(par[c]);
        }
        std::size_t best = kNone;
        std::size_t narrow = 0;
        double lo[3] = {kInf, kInf, kInf}, hi[3] = {-kInf, -kInf, -kInf};
        for (std::size_t c : path) {
            if (comp[c] >= 0) continue;  // wide voxels of the room at the end of the path
            ++narrow;
            std::size_t i, j, k;
            vx.decode(c, i, j, k);
            const double p[3] = {g.x_of(i), g.y_of(j), g.z_of(k)};
            for (int a = 0; a < 3; ++a) {
                lo[a] = std::min(lo[a], p[a] - g.vs * 0.5);
                hi[a] = std::max(hi[a], p[a] + g.vs * 0.5);
            }
            if (best == kNone || d2f[c] < d2f[best]) best = c;  // the narrowest voxel: the gap
        }
        if (best == kNone) best = leakFrom[r];
        std::size_t bi, bj, bk;
        vx.decode(best, bi, bj, bk);
        const Vec3 at = x.vec(g.x_of(bi), g.y_of(bj), g.z_of(bk));
        // d2f is the squared distance (in voxels) to the nearest solid voxel: the gap is known to a voxel, and the message says so
        const double width = (2.0 * double(det::f64::sqrt(double(d2f[best]))) - 1.0) * g.vs;
        std::size_t ri = 0, rj = 0, rk = 0;
        const std::size_t roomCell =
            compRoofCell[roomComp[r]] != kNone ? compRoofCell[roomComp[r]] : compFirst[roomComp[r]];
        vx.decode(roomCell, ri, rj, rk);
        const Vec3 room = x.vec(g.x_of(ri), g.y_of(rj), g.z_of(rk));
        const std::vector<std::string> near = x.nearest_brushes(at);
        x.add(LevelCheckKind::Leak, "error",
              std::format(
                  "Leak: the room around {} is open to the outside through a gap about {} cm wide at {} (between {}); "
                  "the gap is {} voxels long. The width is measured on the grid, to the nearest {} cm voxel.",
                  pos_s(room), m2s(width * 100.0), pos_s(at), x.brush_list(near), narrow, m2s(g.vs * 100.0)),
              std::format(
                  "Close it: overlap the brushes at that place (extend one by a grid step into the other, "
                  "gridSize {}) or add a brush over the gap. If it is meant as a doorway make it at least {} m "
                  "wide and as tall as the character (the clearance of a body of radius {} m plus one voxel) so it "
                  "counts as an opening.",
                  x.doc.gridSize, m2s(2.0 * double(x.o.radius) + g.vs), x.o.radius),
              at, x.vec(lo[0], lo[1], lo[2]), x.vec(hi[0], hi[1], hi[2]), r2(width), narrow, near);
    }
}

// ---- slivers ----

void check_slivers(Ctx& x) {
    const std::size_t T = x.triangles();
    const double thr = double(x.o.minThickness);
    std::vector<D3> nrm(T);
    std::vector<double> area(T, 0.0);
    // faces of no area, per brush
    struct Agg {
        std::size_t count = 0;
        double best = kInf;
        D3 lo{kInf, kInf, kInf}, hi{-kInf, -kInf, -kInf}, at{};
    };
    std::map<std::size_t, Agg> degenerate;
    for (std::size_t t = 0; t < T; ++t) {
        const D3 a = x.vtx(t, 0), b = x.vtx(t, 1), c = x.vtx(t, 2);
        const double ux = b[0] - a[0], uy = b[1] - a[1], uz = b[2] - a[2];
        const double vx = c[0] - a[0], vy = c[1] - a[1], vz = c[2] - a[2];
        const double nxv = uy * vz - uz * vy, nyv = uz * vx - ux * vz, nzv = ux * vy - uy * vx;
        const double len = std::sqrt(nxv * nxv + nyv * nyv + nzv * nzv);
        area[t] = len * 0.5;
        if (len > 1.0e-12) nrm[t] = {nxv / len, nyv / len, nzv / len};
        if (area[t] < kDegenerateArea) {
            Agg& g = degenerate[x.triBrush[t]];
            ++g.count;
            if (area[t] < g.best) {
                g.best = area[t];
                g.at = {(a[0] + b[0] + c[0]) / 3, (a[1] + b[1] + c[1]) / 3, (a[2] + b[2] + c[2]) / 3};
            }
            for (const D3& p : {a, b, c})
                for (std::size_t k = 0; k < 3; ++k) {
                    g.lo[k] = std::min(g.lo[k], p[k]);
                    g.hi[k] = std::max(g.hi[k], p[k]);
                }
        }
    }
    for (const auto& [brush, g] : degenerate) {
        const Vec3 at = x.vec(g.at[0], g.at[1], g.at[2]);
        x.add(
            LevelCheckKind::DegenerateFace, "warning",
            std::format("{} face(s) of brush '{}' have no area (the smallest {} mm2) near {}: two edges or corners of "
                        "brushes nearly coincide.",
                        g.count, x.doc.brushes[brush].id, m2s(g.best * 1.0e6), pos_s(at)),
            "Snap the brushes to the grid or move one edge by at least a millimetre so the faces do not almost touch.",
            at, x.vec(g.lo[0], g.lo[1], g.lo[2]), x.vec(g.hi[0], g.hi[1], g.hi[2]), g.best * 1.0e6, g.count,
            {x.doc.brushes[brush].id});
    }

    // thin solid and thin air: a ray from the middle of each face, along and against its normal, to the opposite face
    double ext = 0;
    for (int k = 0; k < 3; ++k) ext = std::max(ext, x.bmax[std::size_t(k)] - x.bmin[std::size_t(k)]);
    const double cell = std::max(0.5, ext / 128.0);
    std::size_t dim[3];
    for (int k = 0; k < 3; ++k)
        dim[k] = std::size_t(std::floor((x.bmax[std::size_t(k)] - x.bmin[std::size_t(k)]) / cell)) + 1;
    auto cell_range = [&](const double lo[3], const double hi[3], std::size_t a[3], std::size_t b[3]) {
        for (int k = 0; k < 3; ++k) {
            const double o = x.bmin[std::size_t(k)];
            a[k] = std::size_t(std::clamp(std::floor((lo[k] - o) / cell), 0.0, double(dim[k] - 1)));
            b[k] = std::size_t(std::clamp(std::floor((hi[k] - o) / cell), 0.0, double(dim[k] - 1)));
        }
    };
    auto tri_box = [&](std::size_t t, double lo[3], double hi[3]) {
        const D3 v[3] = {x.vtx(t, 0), x.vtx(t, 1), x.vtx(t, 2)};
        for (int k = 0; k < 3; ++k) {
            lo[k] = std::min({v[0][std::size_t(k)], v[1][std::size_t(k)], v[2][std::size_t(k)]});
            hi[k] = std::max({v[0][std::size_t(k)], v[1][std::size_t(k)], v[2][std::size_t(k)]});
        }
    };
    const std::size_t cells = dim[0] * dim[1] * dim[2];
    std::vector<std::uint32_t> start(cells + 1, 0);
    std::size_t refs = 0;
    for (std::size_t t = 0; t < T; ++t) {
        if (area[t] < kDegenerateArea) continue;
        double lo[3], hi[3];
        std::size_t a[3], b[3];
        tri_box(t, lo, hi);
        cell_range(lo, hi, a, b);
        refs += (b[0] - a[0] + 1) * (b[1] - a[1] + 1) * (b[2] - a[2] + 1);
        if (refs > kLevelCheckMaxTriangleRefs) {
            x.skipped(
                std::format("The thin-solid and thin-air test was skipped: the level has too many large faces for its "
                            "search grid ({} references, the limit is {}).",
                            refs, kLevelCheckMaxTriangleRefs),
                "Check a smaller part of the level, or run only the leaks and reach groups.");
            return;
        }
        for (std::size_t kz = a[2]; kz <= b[2]; ++kz)
            for (std::size_t ky = a[1]; ky <= b[1]; ++ky)
                for (std::size_t kx = a[0]; kx <= b[0]; ++kx) ++start[(kz * dim[1] + ky) * dim[0] + kx + 1];
    }
    for (std::size_t c = 0; c < cells; ++c) start[c + 1] += start[c];
    std::vector<std::uint32_t> items(refs), fill(start.begin(), start.end() - 1);
    for (std::size_t t = 0; t < T; ++t) {
        if (area[t] < kDegenerateArea) continue;
        double lo[3], hi[3];
        std::size_t a[3], b[3];
        tri_box(t, lo, hi);
        cell_range(lo, hi, a, b);
        for (std::size_t kz = a[2]; kz <= b[2]; ++kz)
            for (std::size_t ky = a[1]; ky <= b[1]; ++ky)
                for (std::size_t kx = a[0]; kx <= b[0]; ++kx)
                    items[fill[(kz * dim[1] + ky) * dim[0] + kx]++] = std::uint32_t(t);
    }

    struct Pair {
        std::size_t count = 0;
        double best = kInf;
        D3 lo{kInf, kInf, kInf}, hi{-kInf, -kInf, -kInf}, at{};
    };
    std::map<std::tuple<int, std::size_t, std::size_t>, Pair> found;  // (0 solid | 1 air, brush a, brush b)
    for (std::size_t t = 0; t < T; ++t) {
        if (area[t] < kDegenerateArea) continue;
        const D3 va = x.vtx(t, 0), vb = x.vtx(t, 1), vc = x.vtx(t, 2);
        const D3 p = {(va[0] + vb[0] + vc[0]) / 3, (va[1] + vb[1] + vc[1]) / 3, (va[2] + vb[2] + vc[2]) / 3};
        for (int air = 0; air < 2; ++air) {
            const double s = air ? 1.0 : -1.0;
            const D3 dir = {nrm[t][0] * s, nrm[t][1] * s, nrm[t][2] * s};
            double lo[3], hi[3];
            for (int k = 0; k < 3; ++k) {
                const double e = p[std::size_t(k)] + dir[std::size_t(k)] * thr;
                lo[k] = std::min(p[std::size_t(k)], e) - 1e-6;
                hi[k] = std::max(p[std::size_t(k)], e) + 1e-6;
            }
            std::size_t a[3], b[3];
            cell_range(lo, hi, a, b);
            double bestT = kInf;
            std::size_t bestTri = std::size_t(-1);
            for (std::size_t kz = a[2]; kz <= b[2]; ++kz)
                for (std::size_t ky = a[1]; ky <= b[1]; ++ky)
                    for (std::size_t kx = a[0]; kx <= b[0]; ++kx) {
                        const std::size_t cc = (kz * dim[1] + ky) * dim[0] + kx;
                        for (std::uint32_t it = start[cc]; it < start[cc + 1]; ++it) {
                            const std::size_t u = items[it];
                            if (u == t) continue;
                            const D3& nu = nrm[u];
                            const double facing = nu[0] * dir[0] + nu[1] * dir[1] + nu[2] * dir[2];
                            if (air ? !(facing < -0.9) : !(facing > 0.9)) continue;
                            const D3 ua = x.vtx(u, 0), ub = x.vtx(u, 1), uc = x.vtx(u, 2);
                            const double tp =
                                ((ua[0] - p[0]) * nu[0] + (ua[1] - p[1]) * nu[1] + (ua[2] - p[2]) * nu[2]) / facing;
                            if (!(tp > 1.0e-4 && tp < thr) || tp >= bestT) continue;
                            const D3 q = {p[0] + dir[0] * tp, p[1] + dir[1] * tp, p[2] + dir[2] * tp};
                            // q inside triangle u: all three edge cross products point along its normal
                            auto side = [&](const D3& e0, const D3& e1) {
                                const double ex = e1[0] - e0[0], ey = e1[1] - e0[1], ez = e1[2] - e0[2];
                                const double wx = q[0] - e0[0], wy = q[1] - e0[1], wz = q[2] - e0[2];
                                return (ey * wz - ez * wy) * nu[0] + (ez * wx - ex * wz) * nu[1] +
                                       (ex * wy - ey * wx) * nu[2];
                            };
                            if (side(ua, ub) >= 0 && side(ub, uc) >= 0 && side(uc, ua) >= 0) {
                                bestT = tp;
                                bestTri = u;
                            }
                        }
                    }
            if (bestTri == std::size_t(-1)) continue;
            const std::size_t b0 = x.triBrush[t], b1 = x.triBrush[bestTri];
            Pair& pr = found[{air, std::min(b0, b1), std::max(b0, b1)}];
            ++pr.count;
            if (bestT < pr.best) {
                pr.best = bestT;
                pr.at = {p[0] + dir[0] * bestT * 0.5, p[1] + dir[1] * bestT * 0.5, p[2] + dir[2] * bestT * 0.5};
            }
            for (const D3& v : {va, vb, vc})
                for (std::size_t k = 0; k < 3; ++k) {
                    pr.lo[k] = std::min(pr.lo[k], v[k]);
                    pr.hi[k] = std::max(pr.hi[k], v[k]);
                }
        }
    }
    for (const auto& [key, pr] : found) {
        const auto& [air, b0, b1] = key;
        const std::string& ia = x.doc.brushes[b0].id;
        const std::string& ib = x.doc.brushes[b1].id;
        const Vec3 at = x.vec(pr.at[0], pr.at[1], pr.at[2]);
        const double cm = pr.best * 100.0;
        std::vector<std::string> ids = {ia};
        if (ib != ia) ids.push_back(ib);
        if (!air)
            x.add(LevelCheckKind::ThinWall, "warning",
                  std::format(
                      "Solid only {} cm thick near {} ({}, {} face(s)): thinner than {} cm, it can show light through "
                      "and let a physics body slip through.",
                      m2s(cm), pos_s(at), x.brush_list(ids), pr.count, m2s(thr * 100.0)),
                  std::format("Make the wall at least {} cm thick (resize the brush) or remove it.", m2s(thr * 100.0)),
                  at, x.vec(pr.lo[0], pr.lo[1], pr.lo[2]), x.vec(pr.hi[0], pr.hi[1], pr.hi[2]), r2(cm), pr.count, ids);
        else
            x.add(
                LevelCheckKind::ThinGap, "warning",
                std::format("A gap of only {} cm between two faces near {} ({}, {} face(s)): a crack where two brushes "
                            "almost touch.",
                            m2s(cm), pos_s(at), x.brush_list(ids), pr.count),
                "Make the brushes overlap (extend one by a grid step) to close it, or move them apart by more than "
                "the character needs if it is meant to be a slot.",
                at, x.vec(pr.lo[0], pr.lo[1], pr.lo[2]), x.vec(pr.hi[0], pr.hi[1], pr.hi[2]), r2(cm), pr.count, ids);
    }
}

// ---- reach ----

struct Cell {
    std::uint32_t col = 0, span = 0;
    float y = 0, headroom = 0;
    float failReal = 0,
          failRel = 0;  // distance to the nearest column that blocks / does not support the body (kInf: none)
    bool fitReal = false, fitRel = false;
};

struct Reach {
    Ctx& x;
    const Grid& g;
    std::vector<Cell> cells;
    std::vector<std::uint32_t> cellStart;  // per column, size cols + 1
    std::vector<std::int32_t> cellOfSpan;
    double cosLimit = 0, tanLimit = 0;
    double hRel = 0, rRel = 0;
    std::size_t ops = 0;
    bool cut = false;

    explicit Reach(Ctx& ctx) : x(ctx), g(ctx.g) {}

    void build() {
        const LevelCheckOptions& o = x.o;
        cosLimit = det::f64::cos(double(o.slopeLimit) * 3.14159265358979323846 / 180.0);
        tanLimit = det::f64::tan(double(o.slopeLimit) * 3.14159265358979323846 / 180.0);
        hRel = double(o.height) * 0.6;
        rRel = double(o.radius) * 0.5;
        // the offsets of the columns within the radius, nearest first
        struct Off {
            int dx, dz;
            double dist;
        };
        std::vector<Off> disc;
        const int reachCells = int(std::floor(double(o.radius) / g.vs));
        for (int dz = -reachCells; dz <= reachCells; ++dz)
            for (int dx = -reachCells; dx <= reachCells; ++dx) {
                const double dist = std::sqrt(double(dx * dx + dz * dz)) * g.vs;
                if ((dx || dz) && dist <= double(o.radius) + 1e-9) disc.push_back({dx, dz, dist});
            }
        std::sort(disc.begin(), disc.end(), [](const Off& a, const Off& b) {
            return a.dist != b.dist ? a.dist < b.dist : (a.dz != b.dz ? a.dz < b.dz : a.dx < b.dx);
        });
        cellOfSpan.assign(x.spans.size(), -1);
        cellStart.assign(g.cols() + 1, 0);
        for (std::size_t k = 0; k < g.nz; ++k)
            for (std::size_t i = 0; i < g.nx; ++i) {
                const std::size_t col = k * g.nx + i;
                for (std::uint32_t s = x.spanStart[col]; s < x.spanStart[col + 1]; ++s) {
                    const Span& sp = x.spans[s];
                    if (double(sp.ny1) < cosLimit - 1e-6) continue;
                    Cell c;
                    c.col = std::uint32_t(col);
                    c.span = s;
                    c.y = sp.y1;
                    c.headroom = s + 1 < x.spanStart[col + 1] ? x.spans[s + 1].y0 - sp.y1 : float(kInf);
                    c.failReal = c.failRel = float(kInf);
                    const double y = double(sp.y1);
                    for (const Off& off : disc) {
                        const long ni = long(i) + off.dx, nk = long(k) + off.dz;
                        bool supported = false, blockReal = false, blockRel = false;
                        if (ni >= 0 && nk >= 0 && ni < long(g.nx) && nk < long(g.nz)) {
                            const std::size_t nc = std::size_t(nk) * g.nx + std::size_t(ni);
                            const double tol = double(o.stepHeight) + tanLimit * off.dist;
                            for (std::uint32_t t = x.spanStart[nc]; t < x.spanStart[nc + 1]; ++t) {
                                const Span& q = x.spans[t];
                                if (std::fabs(double(q.y1) - y) <= tol) supported = true;
                                if (double(q.y1) > y + tol) {
                                    if (double(q.y0) < y + double(o.height)) blockReal = true;
                                    if (double(q.y0) < y + hRel) blockRel = true;
                                }
                            }
                        }
                        if ((!supported || blockReal) && c.failReal >= float(kInf)) c.failReal = float(off.dist);
                        if ((!supported || blockRel) && c.failRel >= float(kInf)) c.failRel = float(off.dist);
                        if (c.failReal < float(kInf) && c.failRel < float(kInf)) break;
                    }
                    c.fitReal = double(c.headroom) >= double(o.height) && double(c.failReal) >= double(o.radius);
                    c.fitRel = double(c.headroom) >= hRel && double(c.failRel) >= rRel;
                    cellOfSpan[s] = std::int32_t(cells.size());
                    cells.push_back(c);
                }
                cellStart[col + 1] = std::uint32_t(cells.size());
            }
    }

    Vec3 where(const Cell& c) const {
        const std::size_t i = c.col % g.nx, k = c.col / g.nx;
        return x.vec(g.x_of(i), double(c.y), g.z_of(k));
    }

    // Calls f(cell index) for the cell a character on `a` walks onto in each of the four neighbouring columns: the highest floor
    // not more than a step above it.
    template <class F>
    void walk(const Cell& a, F&& f) const {
        const long i = long(a.col % g.nx), k = long(a.col / g.nx);
        static const int dx[4] = {-1, 1, 0, 0}, dz[4] = {0, 0, -1, 1};
        for (int m = 0; m < 4; ++m) {
            const long ni = i + dx[m], nk = k + dz[m];
            if (ni < 0 || nk < 0 || ni >= long(g.nx) || nk >= long(g.nz)) continue;
            const std::size_t nc = std::size_t(nk) * g.nx + std::size_t(ni);
            std::int32_t pick = -1;
            for (std::uint32_t t = x.spanStart[nc]; t < x.spanStart[nc + 1]; ++t) {
                if (double(x.spans[t].y1) <= double(a.y) + double(x.o.stepHeight) + 1e-4)
                    pick = cellOfSpan[t];
                else
                    break;
            }
            if (pick >= 0) f(std::uint32_t(pick));
        }
    }

    std::vector<std::uint8_t> flood(std::uint32_t from, bool relaxed) {
        auto fits = [&](const Cell& c) { return relaxed ? c.fitRel : c.fitReal; };
        std::vector<std::uint8_t> seen(cells.size(), 0);
        std::vector<std::uint32_t> queue{from};
        seen[from] = 1;
        // jump offsets: every column within reach + two radii, nearest first
        struct Off {
            int dx, dz;
            double dist;
        };
        std::vector<Off> jumps;
        const double maxJump = double(x.o.reach) + 2.0 * double(x.o.radius);
        const int rc = int(std::floor(maxJump / g.vs));
        for (int dz = -rc; dz <= rc; ++dz)
            for (int dx = -rc; dx <= rc; ++dx) {
                const double dist = std::sqrt(double(dx * dx + dz * dz)) * g.vs;
                if ((dx || dz) && dist <= maxJump + 1e-9) jumps.push_back({dx, dz, dist});
            }
        std::sort(jumps.begin(), jumps.end(), [](const Off& a, const Off& b) {
            return a.dist != b.dist ? a.dist < b.dist : (a.dz != b.dz ? a.dz < b.dz : a.dx < b.dx);
        });
        std::size_t localOps = 0;
        for (std::size_t q = 0; q < queue.size(); ++q) {
            const Cell a = cells[queue[q]];
            bool edge = false;
            {
                const long i = long(a.col % g.nx), k = long(a.col / g.nx);
                static const int dx[4] = {-1, 1, 0, 0}, dz[4] = {0, 0, -1, 1};
                for (int m = 0; m < 4; ++m) {
                    const long ni = i + dx[m], nk = k + dz[m];
                    bool linked = false;
                    if (ni >= 0 && nk >= 0 && ni < long(g.nx) && nk < long(g.nz)) {
                        const std::size_t nc = std::size_t(nk) * g.nx + std::size_t(ni);
                        std::int32_t pick = -1;
                        for (std::uint32_t t = x.spanStart[nc]; t < x.spanStart[nc + 1]; ++t) {
                            if (double(x.spans[t].y1) <= double(a.y) + double(x.o.stepHeight) + 1e-4)
                                pick = cellOfSpan[t];
                            else
                                break;
                        }
                        linked = pick >= 0 && fits(cells[std::size_t(pick)]);
                    }
                    if (!linked) edge = true;
                }
            }
            walk(a, [&](std::uint32_t b) {
                if (!seen[b] && fits(cells[b])) {
                    seen[b] = 1;
                    queue.push_back(b);
                }
            });
            if (!edge || cut) continue;
            const long i = long(a.col % g.nx), k = long(a.col / g.nx);
            for (const Off& off : jumps) {
                if (++localOps > kLevelCheckMaxSearchOps) {
                    cut = true;
                    break;
                }
                const long ni = i + off.dx, nk = k + off.dz;
                if (ni < 0 || nk < 0 || ni >= long(g.nx) || nk >= long(g.nz)) continue;
                const std::size_t nc = std::size_t(nk) * g.nx + std::size_t(ni);
                for (std::uint32_t cb = cellStart[nc]; cb < cellStart[nc + 1]; ++cb) {
                    const Cell& b = cells[cb];
                    if (seen[cb] || !fits(b)) continue;
                    if (double(b.y) - double(a.y) > double(x.o.jumpHeight) + 1e-4) continue;
                    if (off.dist - 2.0 * double(x.o.radius) > double(x.o.reach) + 1e-6) continue;
                    // the way across: the body keeps a's level for the first half and b's for the second (and may rise by the jump
                    // height); a column between that has solid above that level and still inside the body's height over the higher
                    // end blocks it. So a roof that b lies under blocks the way down through it.
                    const double yHigh = std::max(double(a.y), double(b.y));
                    const int steps = int(std::ceil(off.dist / g.vs));
                    bool clear = true;
                    // the other floors of the two end columns too: a roof over b stands in the way down to it
                    for (int e = 0; e < 2 && clear; ++e) {
                        const std::size_t ec = e ? nc : a.col;
                        const std::uint32_t own = e ? b.span : a.span;
                        const double level = e ? double(b.y) : double(a.y);
                        for (std::uint32_t t = x.spanStart[ec]; t < x.spanStart[ec + 1]; ++t)
                            if (t != own && double(x.spans[t].y1) > level + double(x.o.jumpHeight) + 1e-3 &&
                                double(x.spans[t].y0) < yHigh + double(x.o.height)) {
                                clear = false;
                                break;
                            }
                    }
                    for (int s = 1; s < steps && clear; ++s) {
                        const long mi = i + std::lround(double(off.dx) * s / steps),
                                   mk = k + std::lround(double(off.dz) * s / steps);
                        const std::size_t mc = std::size_t(mk) * g.nx + std::size_t(mi);
                        const double pathY =
                            2 * s < steps ? double(a.y) : double(b.y);  // leaves a's level, lands on b's
                        for (std::uint32_t t = x.spanStart[mc]; t < x.spanStart[mc + 1]; ++t)
                            if (double(x.spans[t].y1) > pathY + double(x.o.jumpHeight) + 1e-3 &&
                                double(x.spans[t].y0) < yHigh + double(x.o.height)) {
                                clear = false;
                                break;
                            }
                    }
                    if (!clear) continue;
                    seen[cb] = 1;
                    queue.push_back(cb);
                }
            }
        }
        return seen;
    }
};

void check_reach(Ctx& x) {
    Reach r(x);
    const LevelCheckOptions& o = x.o;
    // work estimate before the scan: columns x the disc of columns within the radius
    const double discCells = 3.14159265 * (double(o.radius) / x.g.vs + 1.0) * (double(o.radius) / x.g.vs + 1.0);
    if (double(x.g.cols()) * discCells > 4.0e8) {
        x.skipped(std::format("The reach test was skipped: {:.0f} columns with {:.0f} columns to measure around each "
                              "is too much work "
                              "at voxelSize {:.3f}.",
                              double(x.g.cols()), discCells, x.g.vs),
                  "Raise voxelSize (radius / 2 is the default), or check a smaller part of the level.");
        return;
    }
    r.build();
    std::size_t standing = 0;
    for (const Cell& c : r.cells) standing += c.fitReal ? 1 : 0;
    x.rep.standingPlaces = standing;
    if (r.cells.empty() || standing == 0) {
        x.add(LevelCheckKind::StartNotOnFloor, "error",
              std::format(
                  "No place of the level fits a character of radius {} m and height {} m (no floor within the slope "
                  "limit of {} degrees, or every floor is too tight).",
                  o.radius, o.height, o.slopeLimit),
              "Add a floor brush that is wider than twice the radius, or lower guides.height / guides.radius if the "
              "level is for "
              "a smaller character.",
              {}, {}, {});
        return;
    }

    // the start: the argument, a tagged brush, or the first floor of the document that fits
    double searchRadius = 1.0;
    std::optional<Vec3> startPoint = o.start;
    if (!startPoint) startPoint = x.tagged_start(&searchRadius);
    std::int32_t startCell = -1;
    if (startPoint) {
        double bestD = kInf;
        std::int32_t nearestAny = -1;
        double nearestAnyD = kInf;
        const long ci = long(std::floor((double(startPoint->x) - x.g.ox) / x.g.vs));
        const long ck = long(std::floor((double(startPoint->z) - x.g.oz) / x.g.vs));
        const long rc = long(std::ceil(searchRadius / x.g.vs)) + 1;
        for (long dk = -rc; dk <= rc; ++dk)
            for (long di = -rc; di <= rc; ++di) {
                const long ni = ci + di, nk = ck + dk;
                if (ni < 0 || nk < 0 || ni >= long(x.g.nx) || nk >= long(x.g.nz)) continue;
                const std::size_t nc = std::size_t(nk) * x.g.nx + std::size_t(ni);
                for (std::uint32_t cb = r.cellStart[nc]; cb < r.cellStart[nc + 1]; ++cb) {
                    const Cell& c = r.cells[cb];
                    const double dx = x.g.x_of(std::size_t(ni)) - double(startPoint->x);
                    const double dz = x.g.z_of(std::size_t(nk)) - double(startPoint->z);
                    const double dy = double(c.y) - double(startPoint->y);
                    const double dist = std::sqrt(dx * dx + dy * dy + dz * dz);
                    if (dist < nearestAnyD) {
                        nearestAnyD = dist;
                        nearestAny = std::int32_t(cb);
                    }
                    if (c.fitReal && std::sqrt(dx * dx + dz * dz) <= searchRadius && dy >= -1.0 && dy <= 1.0 &&
                        dist < bestD) {
                        bestD = dist;
                        startCell = std::int32_t(cb);
                    }
                }
            }
        if (startCell < 0) {
            std::string near;
            if (nearestAny >= 0)
                near = std::format(" The nearest floor is at {}, {:.2f} m away{}.",
                                   pos_s(r.where(r.cells[std::size_t(nearestAny)])), nearestAnyD,
                                   r.cells[std::size_t(nearestAny)].fitReal ? "" : " and too tight for the character");
            x.add(LevelCheckKind::StartNotOnFloor, "error",
                  "The start " + pos_s(*startPoint) + " is not on a floor a character fits on (none within " +
                      m2s(searchRadius) + " m sideways and 1 m up or down)." + near,
                  "Pass a start point on the floor (the point under a spawn brush), or put a floor under it.",
                  *startPoint, *startPoint, *startPoint, 0, 0, x.nearest_brushes(*startPoint));
            return;
        }
    } else {
        // no start given: the largest floor (pieces of fitting floor joined by walking) at the lowest height, so a roof is never
        // taken for the start of a room under it; ties go to the piece holding the earliest triangle
        std::vector<std::int32_t> piece(r.cells.size(), -1);
        struct Piece {
            std::size_t count = 0;
            double low = kInf;
            std::uint32_t tri = std::numeric_limits<std::uint32_t>::max();
            std::uint32_t cell = 0;
        };
        std::vector<Piece> pieces;
        std::vector<std::uint32_t> q;
        for (std::size_t i0 = 0; i0 < r.cells.size(); ++i0) {
            if (!r.cells[i0].fitReal || piece[i0] >= 0) continue;
            Piece pc;
            const std::int32_t id = std::int32_t(pieces.size());
            q.assign(1, std::uint32_t(i0));
            piece[i0] = id;
            for (std::size_t h = 0; h < q.size(); ++h) {
                const Cell& c = r.cells[q[h]];
                ++pc.count;
                pc.low = std::min(pc.low, double(c.y));
                const std::uint32_t tri = x.spans[c.span].tri1;
                if (tri < pc.tri) {
                    pc.tri = tri;
                    pc.cell = q[h];
                }
                r.walk(c, [&](std::uint32_t b) {
                    if (r.cells[b].fitReal && piece[b] < 0) {
                        piece[b] = id;
                        q.push_back(b);
                    }
                });
            }
            pieces.push_back(pc);
        }
        const double minArea = kLevelCheckMinRegionArea;
        const double cellArea0 = x.g.vs * x.g.vs;
        bool anyBig = false;
        for (const Piece& pc : pieces) anyBig = anyBig || double(pc.count) * cellArea0 >= minArea;
        const Piece* best = nullptr;
        for (const Piece& pc : pieces) {
            if (anyBig && double(pc.count) * cellArea0 < minArea) continue;
            if (!best) {
                best = &pc;
                continue;
            }
            const double dl = std::round(pc.low * 100.0) - std::round(best->low * 100.0);
            if (dl < 0 || (dl == 0 && (pc.count > best->count || (pc.count == best->count && pc.tri < best->tri))))
                best = &pc;
        }
        startCell = std::int32_t(best->cell);
    }
    x.rep.start = r.where(r.cells[std::size_t(startCell)]);

    const std::vector<std::uint8_t> real = r.flood(std::uint32_t(startCell), false);
    // the relaxed flood needs a relaxed start cell: the same column's cell always fits when the real one does
    const std::vector<std::uint8_t> rel = r.flood(std::uint32_t(startCell), true);
    if (r.cut)
        x.skipped(std::format("The jump search stopped after {} neighbour tests: some jumps may not have been tried.",
                              kLevelCheckMaxSearchOps),
                  "Lower reach or raise voxelSize.");
    std::size_t reached = 0;
    for (std::size_t i = 0; i < r.cells.size(); ++i) reached += real[i] ? 1 : 0;
    x.rep.reachablePlaces = reached;

    // unreachable regions: pieces of fitting floor the flood did not reach
    const double cellArea = x.g.vs * x.g.vs;
    std::vector<std::uint8_t> done(r.cells.size(), 0);
    struct Region {
        std::size_t count = 0;
        double lo[3] = {kInf, kInf, kInf}, hi[3] = {-kInf, -kInf, -kInf}, sx = 0, sy = 0, sz = 0;
        std::vector<std::uint32_t> cells;
        bool relaxedReach = false;
        bool top = false;  // a roof, wall top or pillar top: nothing near around it, floor underneath
    };
    std::vector<Region> regions;
    std::vector<std::int32_t> regionOf(r.cells.size(), -1);
    std::int32_t regionCount = 0;
    for (std::size_t s = 0; s < r.cells.size(); ++s) {
        if (!r.cells[s].fitReal || real[s] || done[s]) continue;
        Region reg;
        const std::int32_t regionId = regionCount++;
        std::vector<std::uint32_t> queue{std::uint32_t(s)};
        done[s] = 1;
        regionOf[s] = regionId;
        for (std::size_t q = 0; q < queue.size(); ++q) {
            const Cell& c = r.cells[queue[q]];
            const Vec3 p = r.where(c);
            ++reg.count;
            reg.sx += p.x;
            reg.sy += p.y;
            reg.sz += p.z;
            const double pp[3] = {p.x, p.y, p.z};
            for (int a = 0; a < 3; ++a) {
                reg.lo[a] = std::min(reg.lo[a], pp[a]);
                reg.hi[a] = std::max(reg.hi[a], pp[a]);
            }
            reg.relaxedReach = reg.relaxedReach || rel[queue[q]];
            reg.cells.push_back(queue[q]);
            r.walk(c, [&](std::uint32_t b) {
                if (!done[b] && r.cells[b].fitReal && !real[b]) {
                    done[b] = 1;
                    regionOf[b] = regionId;
                    queue.push_back(b);
                }
            });
        }
        if (double(reg.count) * cellArea < kLevelCheckMinRegionArea) continue;
        // A roof, a wall top or a pillar top fits the body and nothing reaches it, but nobody means to walk there: the
        // sky is open above it, the ground around it lies more than a step and a jump below it (and there is some, so
        // a floor that ends at the edge of the level is not one), and nothing lies in between to jump from. It is
        // still listed, as `info`; a mezzanine inside a room has a ceiling and stays a warning.
        const long ring = long(std::ceil(double(o.radius) / x.g.vs)) + 2;
        const double within = double(o.stepHeight) + double(o.jumpHeight) + 1e-3;
        const double stepTol = double(o.stepHeight) + 1e-3;
        std::size_t skyCells = 0;
        bool nearAny = false, dropAny = false;
        auto in_region = [&](std::size_t nc) {
            for (std::uint32_t t = x.spanStart[nc]; t < x.spanStart[nc + 1]; ++t) {
                const std::int32_t other = r.cellOfSpan[t];
                if (other >= 0 && regionOf[std::size_t(other)] == regionId) return true;
            }
            return false;
        };
        for (std::uint32_t ci : reg.cells) {
            const Cell& c = r.cells[ci];
            if (c.headroom >= float(kInf)) ++skyCells;
            if (nearAny) continue;
            const long i0 = long(c.col % x.g.nx), k0 = long(c.col / x.g.nx);
            const long dxs[4] = {1, -1, 0, 0}, dzs[4] = {0, 0, 1, -1};
            bool edge = false;
            for (int m = 0; m < 4 && !edge; ++m) {
                const long ni = i0 + dxs[m], nk = k0 + dzs[m];
                edge = ni < 0 || nk < 0 || ni >= long(x.g.nx) || nk >= long(x.g.nz) ||
                       !in_region(std::size_t(nk) * x.g.nx + std::size_t(ni));
            }
            if (!edge) continue;
            for (long dz = -ring; dz <= ring && !nearAny; ++dz)
                for (long dx = -ring; dx <= ring && !nearAny; ++dx) {
                    const long ni = i0 + dx, nk = k0 + dz;
                    if (dx * dx + dz * dz > ring * ring || ni < 0 || nk < 0 || ni >= long(x.g.nx) || nk >= long(x.g.nz))
                        continue;
                    const std::size_t nc = std::size_t(nk) * x.g.nx + std::size_t(ni);
                    for (std::uint32_t t = x.spanStart[nc]; t < x.spanStart[nc + 1]; ++t) {
                        const double dy = double(c.y) - double(x.spans[t].y1);
                        if (dy > stepTol && dy <= within)
                            nearAny = true;
                        else if (dy > within)
                            dropAny = true;
                    }
                }
        }
        reg.top = !nearAny && dropAny && skyCells * 10 >= reg.count * 9;
        regions.push_back(std::move(reg));
    }
    std::stable_sort(regions.begin(), regions.end(),
                     [](const Region& a, const Region& b) { return a.count > b.count; });
    for (const Region& reg : regions) {
        const double area = double(reg.count) * cellArea;
        const Vec3 centre = x.vec(reg.sx / double(reg.count), reg.sy / double(reg.count), reg.sz / double(reg.count));
        // the cell nearest the centre is the spot to look at; the brushes under the region's floor name it
        std::uint32_t at = reg.cells.front();
        double bestD = kInf;
        std::map<std::size_t, std::size_t> owners;
        for (std::uint32_t ci : reg.cells) {
            const Vec3 p = r.where(r.cells[ci]);
            const double dd = sq(p.x - centre.x) + sq(p.y - centre.y) + sq(p.z - centre.z);
            if (dd < bestD) {
                bestD = dd;
                at = ci;
            }
            ++owners[x.triBrush[x.spans[r.cells[ci].span].tri1]];
        }
        std::vector<std::pair<std::size_t, std::size_t>> ranked;  // (count, brush)
        for (const auto& [brush, n] : owners) ranked.emplace_back(n, brush);
        std::stable_sort(ranked.begin(), ranked.end(), [](const auto& a, const auto& b) { return a.first > b.first; });
        std::vector<std::string> ids;
        for (const auto& [n, brush] : ranked) {
            if (ids.size() >= 3) break;
            ids.push_back(x.doc.brushes[brush].id);
        }
        const Vec3 p = r.where(r.cells[at]);
        std::string text =
            std::format("About {} m2 of floor around {} ({}) cannot be reached from the start {}: no walk of steps up "
                        "to {} m, ramps up to {} degrees or jump of {} m high across {} m joins it.",
                        m2s(area), pos_s(p), x.brush_list(ids), pos_s(*x.rep.start), o.stepHeight, o.slopeLimit,
                        o.jumpHeight, o.reach);
        if (reg.relaxedReach) text += " A smaller character could walk in: see the tooTight finding.";
        if (reg.top)
            text += " It looks like the top of a roof or a wall: open to the sky and more than a step and a jump above "
                    "everything around it.";
        x.add(
            LevelCheckKind::Unreachable, reg.top ? "info" : "warning", std::move(text),
            std::format(
                "Join it to the floor the character walks on with stairs (steps of at most {} m) or a ramp, or move it "
                "within a jump; the top of a roof or a wall is reported as info: ignore it when nobody is meant to "
                "walk "
                "there.",
                o.stepHeight),
            p, x.vec(reg.lo[0], reg.lo[1], reg.lo[2]), x.vec(reg.hi[0], reg.hi[1], reg.hi[2]), r2(area), reg.count,
            ids);
    }

    // too tight: places only the small body walks through, next to what the real body reached
    std::vector<std::uint8_t> member(r.cells.size(), 0), entrance(r.cells.size(), 0);
    for (std::size_t i = 0; i < r.cells.size(); ++i)
        member[i] = rel[i] && !real[i] && !r.cells[i].fitReal && r.cells[i].fitRel;
    for (std::size_t i = 0; i < r.cells.size(); ++i)
        if (real[i])
            r.walk(r.cells[i], [&](std::uint32_t b) {
                if (member[b]) entrance[b] = 1;
            });
    std::vector<std::uint8_t> seenTight(r.cells.size(), 0);
    for (std::size_t s = 0; s < r.cells.size(); ++s) {
        if (!member[s] || seenTight[s]) continue;
        std::vector<std::uint32_t> queue{std::uint32_t(s)};
        seenTight[s] = 1;
        bool enter = false, leadsOn = false;
        double minHead = kInf, maxFail = 0;
        std::uint32_t headCell = std::uint32_t(s), failCell = std::uint32_t(s);
        double lo[3] = {kInf, kInf, kInf}, hi[3] = {-kInf, -kInf, -kInf};
        for (std::size_t q = 0; q < queue.size(); ++q) {
            const Cell& c = r.cells[queue[q]];
            enter = enter || entrance[queue[q]];
            r.walk(c, [&](std::uint32_t b) { leadsOn = leadsOn || (r.cells[b].fitReal && !real[b]); });
            if (double(c.headroom) < minHead) {
                minHead = c.headroom;
                headCell = queue[q];
            }
            if (double(c.failReal) < kInf && double(c.failReal) > maxFail) {
                maxFail = c.failReal;
                failCell = queue[q];
            }
            const Vec3 p = r.where(c);
            const double pp[3] = {p.x, p.y, p.z};
            for (int a = 0; a < 3; ++a) {
                lo[a] = std::min(lo[a], pp[a]);
                hi[a] = std::max(hi[a], pp[a]);
            }
            r.walk(c, [&](std::uint32_t b) {
                if (member[b] && !seenTight[b]) {
                    seenTight[b] = 1;
                    queue.push_back(b);
                }
            });
        }
        if (!enter || !leadsOn)
            continue;  // a strip along a wall is not a passage: it has to lead to floor the character cannot reach
        const bool low = minHead < double(o.height) - 1e-3;
        const Cell& cc = r.cells[low ? headCell : failCell];
        const Vec3 p = r.where(cc);
        const std::vector<std::string> near = x.nearest_brushes(x.vec(p.x, p.y + (low ? minHead : 0.9), p.z));
        if (low)
            x.add(
                LevelCheckKind::TooTight, "warning",
                std::format("Passage too low at {} ({}): {} m of headroom, the character is {} m tall.", pos_s(p),
                            x.brush_list(near), m2s(minHead), o.height),
                std::format(
                    "Raise the ceiling or the lintel by at least {} m (a doorway needs {} m), or set guides.height to "
                    "the character's real height.",
                    m2s(double(o.height) - minHead), o.height),
                p, x.vec(lo[0], lo[1], lo[2]), x.vec(hi[0], hi[1], hi[2]), r2(minHead), queue.size(), near);
        else {
            const double width = std::max(0.0, 2.0 * (maxFail - 0.5 * x.g.vs));
            x.add(LevelCheckKind::TooTight, "warning",
                  std::format("Passage too narrow at {} ({}): about {} m wide, a character of radius {} m needs {} m.",
                              pos_s(p), x.brush_list(near), m2s(width), o.radius, m2s(2.0 * double(o.radius))),
                  std::format("Widen it by at least {} m, or set guides.radius to the character's real radius.",
                              m2s(2.0 * double(o.radius) - width)),
                  p, x.vec(lo[0], lo[1], lo[2]), x.vec(hi[0], hi[1], hi[2]), r2(width), queue.size(), near);
        }
    }
}

Result<void> validate(const LevelCheckOptions& o) {
    // the options are floats: 0.01f is a hair under 0.01, so the bounds get a tolerance of a float's rounding
    auto in = [](double v, double lo, double hi) {
        const double tol = 1.0e-6 * std::max(1.0, std::fabs(hi));
        return v >= lo - tol && v <= hi + tol;
    };
    auto bad = [](const char* name, double v, double lo, double hi) -> Result<void> {
        return Error{std::format("{} is {}, outside {} to {}", name, v, lo, hi),
                     std::format("Pass a {} from {} to {}.", name, lo, hi)};
    };
    if (!in(o.height, 0.01, 100)) return bad("height", o.height, 0.01, 100);
    if (!in(o.radius, 0.01, 50)) return bad("radius", o.radius, 0.01, 50);
    if (!in(o.stepHeight, 0.01, 50)) return bad("stepHeight", o.stepHeight, 0.01, 50);
    if (!in(o.slopeLimit, 0.1, 89)) return bad("slopeLimit", o.slopeLimit, 0.1, 89);
    if (!in(o.jumpHeight, 0, 20)) return bad("jumpHeight", o.jumpHeight, 0, 20);
    if (!in(o.reach, 0, 100)) return bad("reach", o.reach, 0, 100);
    if (!(o.voxelSize == 0 || in(o.voxelSize, 0.01, 4))) return bad("voxelSize", o.voxelSize, 0.01, 4);
    if (!in(o.minThickness, 0.001, 0.5)) return bad("minThickness", o.minThickness, 0.001, 0.5);
    return {};
}

}  // namespace

Result<LevelCheckReport> level_check(const LevelDoc& doc, const LevelCheckOptions& options) {
    if (auto v = validate(options); !v) return v.error();
    auto folded = level_role_fold(doc);
    if (!folded) return folded.error();
    Ctx x{doc, options, std::move(*folded), {}, {}, {}, {}, {}, {}, {}, {}, 0, {}};
    const ModelMesh& m = x.fold.mesh;
    x.rep.triangles = x.triangles();
    if (m.empty()) {
        x.skipped("The level has no solid: nothing to check.", "Add an additive brush (level.add_brush).");
        x.rep.infos = 1;
        return std::move(x.rep);
    }
    x.pos.reserve(m.positions.size());
    for (const Vec3& p : m.positions) x.pos.push_back({p.x, p.y, p.z});
    x.bmin = {kInf, kInf, kInf};
    x.bmax = {-kInf, -kInf, -kInf};
    for (const D3& p : x.pos)
        for (std::size_t k = 0; k < 3; ++k) {
            x.bmin[k] = std::min(x.bmin[k], p[k]);
            x.bmax[k] = std::max(x.bmax[k], p[k]);
        }
    x.triBrush.resize(x.triangles());
    for (std::size_t t = 0; t < x.triangles(); ++t) {
        const std::size_t part = m.triParts[t];
        x.triBrush[t] = part < x.fold.faces.size() ? std::uint32_t(x.fold.faces[part].brushIndex) : 0u;
    }
    for (const LevelBrush& b : doc.brushes) x.brushBounds.push_back(level_brush_bounds(b));

    if (options.leaks || options.reach_) {
        if (auto r = make_grid(x, options.leaks); !r) return r.error();
        if (auto r = build_spans(x); !r) return r.error();
        if (x.openColumns > 0)
            x.skipped(
                std::format(
                    "{} columns of the grid cross the surface an odd number of times: the folded surface is not closed "
                    "there, so floors and leaks near it may be wrong.",
                    x.openColumns),
                "Overlap brushes instead of leaving a gap or a shared edge, and run level.check again.");
        if (options.leaks) check_leaks(x);
        if (options.reach_) check_reach(x);
    }
    if (options.slivers) check_slivers(x);

    auto rank = [](const LevelFinding& f) { return f.severity == "error" ? 0 : (f.severity == "warning" ? 1 : 2); };
    std::stable_sort(x.rep.findings.begin(), x.rep.findings.end(), [&](const LevelFinding& a, const LevelFinding& b) {
        return rank(a) != rank(b) ? rank(a) < rank(b) : int(a.kind) < int(b.kind);
    });
    // the counts are of everything found; the list keeps the first findings (errors first) and says what it dropped
    for (const LevelFinding& f : x.rep.findings) {
        x.rep.errors += f.severity == "error";
        x.rep.warnings += f.severity == "warning";
        x.rep.infos += f.severity == "info";
    }
    if (x.rep.findings.size() > kLevelCheckMaxFindings) {
        const std::size_t dropped = x.rep.findings.size() - (kLevelCheckMaxFindings - 1);
        x.rep.findings.resize(kLevelCheckMaxFindings - 1);
        x.skipped(
            std::format("{} more findings are not listed (the list keeps {}, errors first); the counts include them.",
                        dropped, kLevelCheckMaxFindings - 1),
            "Fix the first errors and run the check again.");
        ++x.rep.infos;
    }
    return std::move(x.rep);
}

}  // namespace fa
