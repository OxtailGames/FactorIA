#include "fa/scene/voxel_from_model.h"

#include <algorithm>
#include <cmath>
#include <limits>

#include "fa/scene/voxel_ops.h"

namespace fa {

namespace {

struct V3 {
    double x = 0, y = 0, z = 0;
};
V3 operator-(V3 a, V3 b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
V3 operator+(V3 a, V3 b) { return {a.x + b.x, a.y + b.y, a.z + b.z}; }
V3 operator*(V3 a, double s) { return {a.x * s, a.y * s, a.z * s}; }
double dot(V3 a, V3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
V3 cross(V3 a, V3 b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
V3 to_v3(Vec3 v) { return {double(v.x), double(v.y), double(v.z)}; }

// Does the triangle (v0, v1, v2, relative to the box centre) meet the box of half side h? Separating axes: the 3 box axes, the
// triangle plane and the 9 edge x axis products. Touching counts as meeting (the tolerance eps).
bool tri_box(V3 v0, V3 v1, V3 v2, double h, double eps) {
    const V3 v[3] = {v0, v1, v2};
    const double r = h + eps;
    if (std::min({v0.x, v1.x, v2.x}) > r || std::max({v0.x, v1.x, v2.x}) < -r) return false;
    if (std::min({v0.y, v1.y, v2.y}) > r || std::max({v0.y, v1.y, v2.y}) < -r) return false;
    if (std::min({v0.z, v1.z, v2.z}) > r || std::max({v0.z, v1.z, v2.z}) < -r) return false;
    const V3 e[3] = {v1 - v0, v2 - v1, v0 - v2};
    const V3 n = cross(e[0], e[1]);
    const double rn = r * (std::abs(n.x) + std::abs(n.y) + std::abs(n.z));
    if (std::abs(dot(n, v0)) > rn) return false;
    const V3 u[3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};
    for (const V3& ei : e)
        for (const V3& uj : u) {
            const V3 a = cross(ei, uj);
            if (dot(a, a) < 1e-24) continue;
            const double p0 = dot(a, v[0]), p1 = dot(a, v[1]), p2 = dot(a, v[2]);
            const double ra = r * (std::abs(a.x) + std::abs(a.y) + std::abs(a.z));
            if (std::min({p0, p1, p2}) > ra || std::max({p0, p1, p2}) < -ra) return false;
        }
    return true;
}

// The point of triangle (a, b, c) nearest to p (Ericson, Real-Time Collision Detection): squared distance and barycentric
// weights of a, b, c.
double closest_on_triangle(V3 p, V3 a, V3 b, V3 c, double w[3]) {
    const V3 ab = b - a, ac = c - a, ap = p - a;
    const double d1 = dot(ab, ap), d2 = dot(ac, ap);
    V3 q;
    auto done = [&](double wa, double wb, double wc) {
        w[0] = wa;
        w[1] = wb;
        w[2] = wc;
        q = a * wa + b * wb + c * wc;
        const V3 d = p - q;
        return dot(d, d);
    };
    if (d1 <= 0 && d2 <= 0) return done(1, 0, 0);
    const V3 bp = p - b;
    const double d3 = dot(ab, bp), d4 = dot(ac, bp);
    if (d3 >= 0 && d4 <= d3) return done(0, 1, 0);
    const double vc = d1 * d4 - d3 * d2;
    if (vc <= 0 && d1 >= 0 && d3 <= 0) {
        const double t = d1 / (d1 - d3);
        return done(1 - t, t, 0);
    }
    const V3 cp = p - c;
    const double d5 = dot(ab, cp), d6 = dot(ac, cp);
    if (d6 >= 0 && d5 <= d6) return done(0, 0, 1);
    const double vb = d5 * d2 - d1 * d6;
    if (vb <= 0 && d2 >= 0 && d6 <= 0) {
        const double t = d2 / (d2 - d6);
        return done(1 - t, 0, t);
    }
    const double va = d3 * d6 - d5 * d4;
    if (va <= 0 && (d4 - d3) >= 0 && (d5 - d6) >= 0) {
        const double t = (d4 - d3) / ((d4 - d3) + (d5 - d6));
        return done(0, 1 - t, t);
    }
    const double den = 1.0 / (va + vb + vc);
    return done(1 - (vb + vc) * den, vb * den, vc * den);
}

std::array<float, 3> sample_color(const VoxelizeTriangle& t, const VoxelizeMaterial& m, const double w[3]) {
    float c[3];
    for (int k = 0; k < 3; ++k)
        c[k] = float(w[0] * t.color[0][k] + w[1] * t.color[1][k] + w[2] * t.color[2][k]) * (k == 0   ? m.color.r
                                                                                            : k == 1 ? m.color.g
                                                                                                     : m.color.b);
    if (m.texture && !m.texture->empty()) {
        const Image& img = *m.texture;
        double u = w[0] * t.uv[0].x + w[1] * t.uv[1].x + w[2] * t.uv[2].x;
        double v = w[0] * t.uv[0].y + w[1] * t.uv[1].y + w[2] * t.uv[2].y;
        if (!std::isfinite(u)) u = 0;
        if (!std::isfinite(v)) v = 0;
        u -= std::floor(u);
        v -= std::floor(v);
        const int x = std::clamp(int(u * img.width), 0, img.width - 1);
        const int y = std::clamp(int(v * img.height), 0, img.height - 1);
        const std::uint8_t* px = &img.rgba[(std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4];
        for (int k = 0; k < 3; ++k) c[k] *= float(px[k]) / 255.0f;
    }
    for (float& f : c)
        if (!std::isfinite(f)) f = 0;
    return {c[0], c[1], c[2]};
}

std::uint32_t pack(const std::array<float, 3>& c) {
    auto q = [](float f) {
        return std::uint32_t(std::clamp(int(std::lround(std::clamp(double(f), 0.0, 1.0) * 255.0)), 0, 255));
    };
    return (q(c[0]) << 16) | (q(c[1]) << 8) | q(c[2]);
}

struct Range {
    int x0, x1, y0, y1, z0, z1;  // inclusive, clipped to the grid
    std::size_t count() const {
        if (x1 < x0 || y1 < y0 || z1 < z0) return 0;
        return std::size_t(x1 - x0 + 1) * std::size_t(y1 - y0 + 1) * std::size_t(z1 - z0 + 1);
    }
};

struct Key {
    std::uint32_t rgb;
    std::uint64_t count;
};

std::uint32_t channel(std::uint32_t rgb, int ch) { return (rgb >> (16 - 8 * ch)) & 255u; }

}  // namespace

std::vector<std::string> voxelize_texture_paths(const MeshData& mesh) {
    std::vector<std::string> out;
    for (const MeshSubmesh& s : mesh.submeshes)
        if (!s.material.texture.empty() && std::find(out.begin(), out.end(), s.material.texture) == out.end())
            out.push_back(s.material.texture);
    return out;
}

Result<VoxelizeInput> voxelize_input_from_mesh(const MeshData& mesh,
                                               const std::map<std::string, std::shared_ptr<const Image>>& textures) {
    VoxelizeInput in;
    const std::size_t nv = mesh.vertex_count();
    const bool hasColors = mesh.colors.size() >= nv * 4 && nv > 0;
    const bool hasUvs = mesh.uvs.size() >= nv * 2;
    std::vector<MeshSubmesh> subs = mesh.submeshes;
    if (subs.empty()) {
        MeshSubmesh s;
        s.count = kSubmeshToEnd;
        subs.push_back(s);
    }
    for (std::size_t si = 0; si < subs.size(); ++si) {
        const MeshSubmesh& s = subs[si];
        VoxelizeMaterial m;
        m.color = s.material.color;
        auto it = textures.find(s.material.texture);
        if (!s.material.texture.empty() && it != textures.end()) m.texture = it->second;
        in.materials.push_back(m);
        const std::size_t total = mesh.indices.size();
        const std::size_t begin = std::min<std::size_t>(s.start, total);
        const std::size_t end = s.count == kSubmeshToEnd ? total : std::min<std::size_t>(begin + s.count, total);
        for (std::size_t i = begin; i + 3 <= end; i += 3) {
            VoxelizeTriangle t;
            t.material = std::uint32_t(si);
            for (int k = 0; k < 3; ++k) {
                const std::uint32_t vi = mesh.indices[i + std::size_t(k)];
                if (vi >= nv)
                    return make_error("/indices/" + std::to_string(i + std::size_t(k)) + ": vertex index " +
                                          std::to_string(vi) + " is beyond the " + std::to_string(nv) +
                                          " vertices of the mesh",
                                      "fix the mesh so every index is below its vertex count");
                t.p[std::size_t(k)] = {mesh.positions[vi * 3], mesh.positions[vi * 3 + 1], mesh.positions[vi * 3 + 2]};
                if (hasUvs) t.uv[std::size_t(k)] = {mesh.uvs[vi * 2], mesh.uvs[vi * 2 + 1]};
                if (hasColors)
                    t.color[std::size_t(k)] = {mesh.colors[vi * 4], mesh.colors[vi * 4 + 1], mesh.colors[vi * 4 + 2]};
            }
            in.triangles.push_back(t);
        }
    }
    return in;
}

Result<VoxelizeResult> voxelize(const VoxelizeInput& input, const VoxelizeOptions& opt) {
    // ---- arguments, before any work
    if (opt.resolution && opt.voxelSize)
        return make_error(
            "/resolution and /voxelSize are both given: they contradict each other",
            "give only one: `resolution` (cells along the longest side) or `voxelSize` (size of one cell)");
    if (!opt.resolution && !opt.voxelSize)
        return make_error("neither /resolution nor /voxelSize is given",
                          "give `resolution` (cells along the longest side, 1.." + std::to_string(kVoxelMaxSide) +
                              ") or `voxelSize` (size of one cell, above 0)");
    if (opt.resolution && (*opt.resolution < 1 || *opt.resolution > kVoxelMaxSide))
        return make_error("/resolution is " + std::to_string(*opt.resolution) + ", outside 1.." +
                              std::to_string(kVoxelMaxSide),
                          "use a resolution from 1 to " + std::to_string(kVoxelMaxSide));
    if (opt.voxelSize && !(*opt.voxelSize > 0.0f && std::isfinite(*opt.voxelSize)))
        return make_error("/voxelSize is " + std::to_string(*opt.voxelSize) + ", not a positive number",
                          "use the size of one cell in the model's units, above 0");
    if (opt.maxColors < 1 || opt.maxColors > 255)
        return make_error("/maxColors is " + std::to_string(opt.maxColors) + ", outside 1..255",
                          "use 1 to 255 palette entries");
    if (opt.palette && voxel_palette_nearest(*opt.palette, VoxelColor{}) == 0)
        return make_error("/palette has no usable entry (every entry has alpha 0)",
                          "give a palette with at least one entry of alpha above 0, or leave it out to build one");
    if (input.triangles.empty())
        return make_error("the model has no triangles", "give a mesh with at least one triangle");
    if (input.triangles.size() > kVoxelizeMaxTriangles)
        return make_error("the model has " + std::to_string(input.triangles.size()) + " triangles, over the limit of " +
                              std::to_string(kVoxelizeMaxTriangles),
                          "decimate the model first (model.decimate) or voxelise a simpler one");
    if (input.materials.empty())
        return make_error("the input has triangles but no material", "add at least one material");
    for (std::size_t mi = 0; mi < input.materials.size(); ++mi) {
        const Image* img = input.materials[mi].texture.get();
        if (img && !img->empty() && img->rgba.size() < std::size_t(img->width) * std::size_t(img->height) * 4)
            return make_error("/materials/" + std::to_string(mi) + "/texture: the image is " +
                                  std::to_string(img->width) + " x " + std::to_string(img->height) +
                                  " but holds only " + std::to_string(img->rgba.size()) + " bytes of pixels",
                              "decode the texture again (width * height * 4 bytes of RGBA are needed)");
    }

    // ---- bounds
    V3 lo = to_v3(input.triangles[0].p[0]), hi = lo;
    for (std::size_t ti = 0; ti < input.triangles.size(); ++ti) {
        const VoxelizeTriangle& t = input.triangles[ti];
        if (t.material >= input.materials.size())
            return make_error("/triangles/" + std::to_string(ti) + "/material is " + std::to_string(t.material) +
                                  " but there are " + std::to_string(input.materials.size()) + " materials",
                              "use a material index below the material count");
        for (const Vec3& p : t.p) {
            if (!std::isfinite(p.x) || !std::isfinite(p.y) || !std::isfinite(p.z))
                return make_error("/triangles/" + std::to_string(ti) + ": a position is not a finite number",
                                  "remove the NaN or infinite vertex from the mesh");
            lo = {std::min(lo.x, double(p.x)), std::min(lo.y, double(p.y)), std::min(lo.z, double(p.z))};
            hi = {std::max(hi.x, double(p.x)), std::max(hi.y, double(p.y)), std::max(hi.z, double(p.z))};
        }
    }
    {
        bool anyArea = false;
        for (const VoxelizeTriangle& t : input.triangles) {
            const V3 a = to_v3(t.p[0]), n = cross(to_v3(t.p[1]) - a, to_v3(t.p[2]) - a);
            if (dot(n, n) > 0) {
                anyArea = true;
                break;
            }
        }
        if (!anyArea)
            return make_error("every triangle has zero area (" + std::to_string(input.triangles.size()) +
                                  " triangles read)",
                              "the mesh is points or lines: use a mesh with surfaces");
    }
    const V3 ext = hi - lo;
    const double longest = std::max({ext.x, ext.y, ext.z});
    double vs;
    if (opt.resolution) {
        if (!(longest > 0))
            return make_error("the model has no size (every vertex is at one point)",
                              "use a model with volume or area");
        vs = longest / double(*opt.resolution);
    } else {
        vs = double(*opt.voxelSize);
    }
    auto dim = [&](double e) { return std::max(1.0, std::ceil(e / vs - 1e-4)); };
    const double dx = dim(ext.x), dy = dim(ext.y), dz = dim(ext.z);
    if (dx > kVoxelMaxSide || dy > kVoxelMaxSide || dz > kVoxelMaxSide || dx * dy * dz > double(kVoxelMaxCells))
        return make_error("the grid would be " + std::to_string(std::size_t(std::min(dx, 1e9))) + " x " +
                              std::to_string(std::size_t(std::min(dy, 1e9))) + " x " +
                              std::to_string(std::size_t(std::min(dz, 1e9))) + " cells, over the limit of " +
                              std::to_string(kVoxelMaxSide) + " per side and " + std::to_string(kVoxelMaxCells) +
                              " cells",
                          opt.resolution ? "lower /resolution" : "raise /voxelSize");
    const int sx = int(dx), sy = int(dy), sz = int(dz);
    if (!voxel_grid_size_ok(sx, sy, sz))
        return make_error("the grid size is not allowed", "lower /resolution or raise /voxelSize");

    // ---- work count, before allocating
    auto range_of = [&](const VoxelizeTriangle& t) {
        V3 a = to_v3(t.p[0]), mn = a, mx = a;
        for (int k = 1; k < 3; ++k) {
            const V3 p = to_v3(t.p[std::size_t(k)]);
            mn = {std::min(mn.x, p.x), std::min(mn.y, p.y), std::min(mn.z, p.z)};
            mx = {std::max(mx.x, p.x), std::max(mx.y, p.y), std::max(mx.z, p.z)};
        }
        auto lo_i = [&](double v, double l, int s) { return std::clamp(int(std::floor((v - l) / vs)) - 1, 0, s - 1); };
        auto hi_i = [&](double v, double l, int s) { return std::clamp(int(std::floor((v - l) / vs)) + 1, 0, s - 1); };
        return Range{lo_i(mn.x, lo.x, sx), hi_i(mx.x, lo.x, sx), lo_i(mn.y, lo.y, sy),
                     hi_i(mx.y, lo.y, sy), lo_i(mn.z, lo.z, sz), hi_i(mx.z, lo.z, sz)};
    };
    std::size_t work = 0;
    for (const VoxelizeTriangle& t : input.triangles) {
        work += range_of(t).count();
        if (work > kVoxelizeMaxWork)
            return make_error("the model needs more than " + std::to_string(kVoxelizeMaxWork) +
                                  " triangle-cell tests (large triangles over a fine grid)",
                              opt.resolution ? "lower /resolution" : "raise /voxelSize");
    }

    // ---- surface
    VoxelizeResult res;
    res.grid = VoxelGrid(sx, sy, sz);
    res.voxelSize = float(vs);
    res.origin = {float(lo.x), float(lo.y), float(lo.z)};
    res.stats.triangles = input.triangles.size();
    const std::size_t ncell = res.grid.cells.size();
    constexpr float kNone = std::numeric_limits<float>::infinity();
    std::vector<float> best(ncell, kNone);
    std::vector<std::uint32_t> rgb(ncell, 0);
    const double h = vs * 0.5,
                 eps =
                     vs *
                     1e-3;  // larger than the 1e-4 slack of dim(): a face that sticks out of the last cell is still met
    for (const VoxelizeTriangle& t : input.triangles) {
        const V3 a = to_v3(t.p[0]), b = to_v3(t.p[1]), c = to_v3(t.p[2]);
        const V3 n = cross(b - a, c - a);
        if (!(dot(n, n) > 0)) continue;
        const Range r = range_of(t);
        const VoxelizeMaterial& m = input.materials[t.material];
        for (int z = r.z0; z <= r.z1; ++z)
            for (int y = r.y0; y <= r.y1; ++y)
                for (int x = r.x0; x <= r.x1; ++x) {
                    const V3 ctr{lo.x + (x + 0.5) * vs, lo.y + (y + 0.5) * vs, lo.z + (z + 0.5) * vs};
                    if (!tri_box(a - ctr, b - ctr, c - ctr, h, eps)) continue;
                    double w[3];
                    const float d = float(closest_on_triangle(ctr, a, b, c, w));
                    const std::size_t i = res.grid.index(x, y, z);
                    if (d < best[i]) {
                        best[i] = d;
                        rgb[i] = pack(sample_color(t, m, w));
                    }
                }
    }
    std::vector<std::uint8_t> filled(ncell, 0);
    for (std::size_t i = 0; i < ncell; ++i) filled[i] = best[i] != kNone;
    std::vector<float>().swap(best);

    // ---- inside
    if (opt.solid) {
        std::vector<std::uint8_t> outside(ncell, 0);
        std::vector<std::uint32_t> queue;
        auto seed = [&](int x, int y, int z) {
            const std::size_t i = res.grid.index(x, y, z);
            if (!filled[i] && !outside[i]) {
                outside[i] = 1;
                queue.push_back(std::uint32_t(i));
            }
        };
        for (int y = 0; y < sy; ++y)
            for (int z = 0; z < sz; ++z)
                for (int x = 0; x < sx; ++x)
                    if (x == 0 || y == 0 || z == 0 || x == sx - 1 || y == sy - 1 || z == sz - 1) seed(x, y, z);
        const int step[6][3] = {{-1, 0, 0}, {1, 0, 0}, {0, -1, 0}, {0, 1, 0}, {0, 0, -1}, {0, 0, 1}};
        auto unpack = [&](std::size_t i, int& x, int& y, int& z) {
            x = int(i % std::size_t(sx));
            z = int((i / std::size_t(sx)) % std::size_t(sz));
            y = int(i / (std::size_t(sx) * std::size_t(sz)));
        };
        for (std::size_t qi = 0; qi < queue.size(); ++qi) {
            int x, y, z;
            unpack(queue[qi], x, y, z);
            for (const auto& s : step) {
                const int nx = x + s[0], ny = y + s[1], nz = z + s[2];
                if (!res.grid.in_bounds(nx, ny, nz)) continue;
                const std::size_t j = res.grid.index(nx, ny, nz);
                if (!filled[j] && !outside[j]) {
                    outside[j] = 1;
                    queue.push_back(std::uint32_t(j));
                }
            }
        }
        // colour the inside from the nearest surface cell
        std::vector<std::uint8_t> seen = filled;
        queue.clear();
        for (std::size_t i = 0; i < ncell; ++i)
            if (filled[i]) queue.push_back(std::uint32_t(i));
        for (std::size_t qi = 0; qi < queue.size(); ++qi) {
            int x, y, z;
            const std::size_t i = queue[qi];
            unpack(i, x, y, z);
            for (const auto& s : step) {
                const int nx = x + s[0], ny = y + s[1], nz = z + s[2];
                if (!res.grid.in_bounds(nx, ny, nz)) continue;
                const std::size_t j = res.grid.index(nx, ny, nz);
                if (seen[j] || outside[j]) continue;
                seen[j] = 1;
                rgb[j] = rgb[i];
                queue.push_back(std::uint32_t(j));
            }
        }
        for (std::size_t i = 0; i < ncell; ++i) filled[i] = seen[i];
    }

    // ---- palette
    std::vector<Key> distinct;
    {
        std::vector<std::uint32_t> all;
        for (std::size_t i = 0; i < ncell; ++i)
            if (filled[i]) all.push_back(rgb[i]);
        std::sort(all.begin(), all.end());
        for (std::uint32_t v : all) {
            if (!distinct.empty() && distinct.back().rgb == v)
                ++distinct.back().count;
            else
                distinct.push_back({v, 1});
        }
        std::vector<std::uint32_t>().swap(all);
    }
    std::vector<std::uint32_t> keys;
    keys.reserve(distinct.size());
    for (const Key& k : distinct) keys.push_back(k.rgb);
    std::vector<std::uint8_t> indexOf(distinct.size(), 0);
    if (opt.palette) {
        res.palette = *opt.palette;
        for (std::size_t i = 0; i < keys.size(); ++i)
            indexOf[i] = voxel_palette_nearest(res.palette, VoxelColor{std::uint8_t(channel(keys[i], 0)),
                                                                       std::uint8_t(channel(keys[i], 1)),
                                                                       std::uint8_t(channel(keys[i], 2)), 255});
    } else {
        for (VoxelColor& c : res.palette) c = VoxelColor{0, 0, 0, 0};
        std::vector<std::pair<std::size_t, std::size_t>> boxes;
        if (!distinct.empty()) boxes.push_back({0, distinct.size()});
        std::vector<Key> work2 = distinct;
        std::vector<std::uint32_t> boxRange;  // widest channel range of each box and its channel, kept from the split
        std::vector<int> boxCh;
        auto range_of_box = [&](std::pair<std::size_t, std::size_t> bx, int& chBest) {
            std::uint32_t best2 = 0;
            chBest = 0;
            for (int ch = 0; ch < 3; ++ch) {
                std::uint32_t mn = 255, mx = 0;
                for (std::size_t i = bx.first; i < bx.second; ++i) {
                    mn = std::min(mn, channel(work2[i].rgb, ch));
                    mx = std::max(mx, channel(work2[i].rgb, ch));
                }
                if (mx - mn > best2) {
                    best2 = mx - mn;
                    chBest = ch;
                }
            }
            return best2;
        };
        auto measure = [&](std::size_t b) {
            int ch = 0;
            const std::uint32_t rg = boxes[b].second - boxes[b].first < 2 ? 0 : range_of_box(boxes[b], ch);
            boxRange[b] = rg;
            boxCh[b] = ch;
        };
        boxRange.assign(boxes.size(), 0);
        boxCh.assign(boxes.size(), 0);
        for (std::size_t b = 0; b < boxes.size(); ++b) measure(b);
        while (int(boxes.size()) < opt.maxColors) {
            std::size_t pick = boxes.size();
            std::uint32_t pickRange = 0;
            int pickCh = 0;
            for (std::size_t b = 0; b < boxes.size(); ++b) {
                if (boxRange[b] > pickRange) {
                    pickRange = boxRange[b];
                    pick = b;
                    pickCh = boxCh[b];
                }
            }
            if (pick == boxes.size()) break;
            const auto bx = boxes[pick];
            std::sort(work2.begin() + std::ptrdiff_t(bx.first), work2.begin() + std::ptrdiff_t(bx.second),
                      [&](const Key& p, const Key& q) {
                          const std::uint32_t cp = channel(p.rgb, pickCh), cq = channel(q.rgb, pickCh);
                          return cp != cq ? cp < cq : p.rgb < q.rgb;
                      });
            std::uint64_t total = 0;
            for (std::size_t i = bx.first; i < bx.second; ++i) total += work2[i].count;
            std::uint64_t acc = 0;
            std::size_t split = bx.first + 1;
            for (std::size_t i = bx.first; i + 1 < bx.second; ++i) {
                acc += work2[i].count;
                split = i + 1;
                if (acc * 2 >= total) break;
            }
            boxes[pick] = {bx.first, split};
            boxes.push_back({split, bx.second});
            boxRange.push_back(0);
            boxCh.push_back(0);
            measure(pick);
            measure(boxes.size() - 1);
        }
        for (std::size_t b = 0; b < boxes.size(); ++b) {
            std::uint64_t total = 0, sum[3] = {0, 0, 0};
            for (std::size_t i = boxes[b].first; i < boxes[b].second; ++i) {
                total += work2[i].count;
                for (int ch = 0; ch < 3; ++ch) sum[ch] += std::uint64_t(channel(work2[i].rgb, ch)) * work2[i].count;
            }
            auto avg = [&](int ch) { return std::uint8_t((sum[ch] * 2 + total) / (total * 2)); };
            res.palette[b + 1] = VoxelColor{avg(0), avg(1), avg(2), 255};
        }
        for (std::size_t i = 0; i < keys.size(); ++i)
            indexOf[i] = voxel_palette_nearest(res.palette, VoxelColor{std::uint8_t(channel(keys[i], 0)),
                                                                       std::uint8_t(channel(keys[i], 1)),
                                                                       std::uint8_t(channel(keys[i], 2)), 255});
    }
    std::array<bool, 256> used{};
    for (std::size_t i = 0; i < ncell; ++i) {
        if (!filled[i]) continue;
        const std::size_t k = std::size_t(std::lower_bound(keys.begin(), keys.end(), rgb[i]) - keys.begin());
        res.grid.cells[i] = indexOf[k];
        ++res.stats.filledCells;
        used[indexOf[k]] = true;
    }
    for (int i = 1; i < 256; ++i) res.stats.colorsUsed += used[std::size_t(i)];
    return res;
}

}  // namespace fa
