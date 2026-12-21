// The smooth voxel mesher (voxel_mesh.h, "THE SMOOTH MESH"): marching cubes over an integer density made from the occupancy.
//
// The triangulation table is generated once from one rule instead of being typed in: on every face of the cube the cut edges are
// joined in pairs (a face with 4 cut edges joins them around each corner that is inside, so the two inside corners of a diagonal
// stay apart), each pair oriented so the inside corner lies on its left seen from outside the cube; the directed pairs chain
// into closed loops of edges and every loop is cut into triangles by ear removal. Two cubes sharing a face see the same signs on it, so they
// build the same segments there and the surface is closed and consistently oriented; the winding is checked once on the
// one-corner case and reversed for the whole table when it came out facing in.
#include <algorithm>
#include <array>
#include <cstdint>
#include <limits>

#include "voxel_mesh_internal.h"

namespace fa {

using namespace voxel_mesh_detail;

namespace {

// Cube corner c has the offset (c & 1, (c >> 1) & 1, (c >> 2) & 1). Edge e joins corner kEdgeA[e] to kEdgeA[e] | (1 << kEdgeAxis[e]).
struct CubeEdges {
    std::array<int, 12> a{}, axis{};
    std::array<std::array<int, 3>, 8> id{};
    CubeEdges() {
        int e = 0;
        for (int ax = 0; ax < 3; ++ax) {
            for (int c = 0; c < 8; ++c) {
                if ((c >> ax) & 1) continue;
                a[std::size_t(e)] = c;
                axis[std::size_t(e)] = ax;
                id[std::size_t(c)][std::size_t(ax)] = e;
                ++e;
            }
        }
    }
};
const CubeEdges& cube_edges() {
    static const CubeEdges k;
    return k;
}

using Tri = std::array<std::uint8_t, 3>;

std::array<int, 3> corner_pos(int c) { return {c & 1, (c >> 1) & 1, (c >> 2) & 1}; }

// True when two edges of the cube lie on one common face of it.
bool share_face(int e1, int e2) {
    const CubeEdges& ce = cube_edges();
    for (int f = 0; f < 3; ++f) {
        for (int side = 0; side < 2; ++side) {
            auto on = [&](int e) { return ce.axis[std::size_t(e)] != f && ((ce.a[std::size_t(e)] >> f) & 1) == side; };
            if (on(e1) && on(e2)) return true;
        }
    }
    return false;
}

// Triangulates a loop of cut edges by removing ears, never joining two edges of one face unless the loop already does (a
// diagonal lying on a face would meet the neighbouring cube's own edges there and make an edge of three or four triangles).
bool triangulate(std::vector<int> loop, std::vector<std::array<std::uint8_t, 3>>& out) {
    if (loop.size() < 3) return false;
    if (loop.size() == 3) {
        out.push_back({std::uint8_t(loop[0]), std::uint8_t(loop[1]), std::uint8_t(loop[2])});
        return true;
    }
    const std::size_t n = loop.size();
    for (std::size_t i = 0; i < n; ++i) {
        const int a = loop[(i + n - 1) % n], b = loop[i], c = loop[(i + 1) % n];
        if (share_face(a, c)) continue;
        std::vector<int> rest = loop;
        rest.erase(rest.begin() + std::ptrdiff_t(i));
        const std::size_t mark = out.size();
        out.push_back({std::uint8_t(a), std::uint8_t(b), std::uint8_t(c)});
        if (triangulate(std::move(rest), out)) return true;
        out.resize(mark);
    }
    return false;
}

std::vector<Tri> build_case(int config, bool reverse) {
    const CubeEdges& ce = cube_edges();
    auto inside = [&](int c) { return ((config >> c) & 1) != 0; };
    auto cut = [&](int e) {
        const int a = ce.a[std::size_t(e)], b = a | (1 << ce.axis[std::size_t(e)]);
        return inside(a) != inside(b);
    };
    auto mid2 = [&](int e) {
        const int a = ce.a[std::size_t(e)], b = a | (1 << ce.axis[std::size_t(e)]);
        const auto pa = corner_pos(a), pb = corner_pos(b);
        return std::array<int, 3>{pa[0] + pb[0], pa[1] + pb[1], pa[2] + pb[2]};
    };
    std::array<int, 12> next;
    next.fill(-1);
    for (int f = 0; f < 3; ++f) {
        for (int side = 0; side < 2; ++side) {
            std::array<int, 3> n{};
            n[std::size_t(f)] = side ? 1 : -1;
            std::vector<int> faceCut;
            for (int e = 0; e < 12; ++e) {
                const int ax = ce.axis[std::size_t(e)];
                if (ax == f || ((ce.a[std::size_t(e)] >> f) & 1) != side) continue;
                if (cut(e)) faceCut.push_back(e);
            }
            auto link = [&](int p, int q, int corner) {
                const auto P = mid2(p), Q = mid2(q), Cp = corner_pos(corner);
                const std::array<int, 3> d1{Q[0] - P[0], Q[1] - P[1], Q[2] - P[2]};
                const std::array<int, 3> d2{2 * Cp[0] - P[0], 2 * Cp[1] - P[1], 2 * Cp[2] - P[2]};
                const int cx = d1[1] * d2[2] - d1[2] * d2[1], cy = d1[2] * d2[0] - d1[0] * d2[2],
                          cz = d1[0] * d2[1] - d1[1] * d2[0];
                if (cx * n[0] + cy * n[1] + cz * n[2] > 0) {
                    next[std::size_t(p)] = q;  // the corner is on the left of p -> q
                } else {
                    next[std::size_t(q)] = p;
                }
            };
            if (faceCut.size() == 2) {
                int corner = -1;
                for (int c = 0; c < 8 && corner < 0; ++c) {
                    if (((c >> f) & 1) == side && inside(c)) corner = c;
                }
                link(faceCut[0], faceCut[1], corner);
            } else if (faceCut.size() == 4) {
                for (int c = 0; c < 8; ++c) {
                    if (((c >> f) & 1) != side || !inside(c)) continue;
                    int ends[2] = {-1, -1};
                    int k = 0;
                    for (int e : faceCut) {
                        const int a = ce.a[std::size_t(e)], b = a | (1 << ce.axis[std::size_t(e)]);
                        if ((a == c || b == c) && k < 2) ends[k++] = e;
                    }
                    if (k == 2) link(ends[0], ends[1], c);
                }
            }
        }
    }
    std::vector<Tri> tris;
    std::array<bool, 12> seen{};
    for (int start = 0; start < 12; ++start) {
        if (next[std::size_t(start)] < 0 || seen[std::size_t(start)]) continue;
        std::vector<int> loop;
        int e = start;
        while (e >= 0 && !seen[std::size_t(e)] && loop.size() < 12) {
            seen[std::size_t(e)] = true;
            loop.push_back(e);
            e = next[std::size_t(e)];
        }
        if (reverse) std::reverse(loop.begin(), loop.end());
        const std::size_t before = tris.size();
        if (!triangulate(loop, tris)) {  // cannot happen for the 256 cases; a plain fan keeps the table complete
            tris.resize(before);
            for (std::size_t i = 1; i + 1 < loop.size(); ++i) {
                tris.push_back({std::uint8_t(loop[0]), std::uint8_t(loop[i]), std::uint8_t(loop[i + 1])});
            }
        }
    }
    return tris;
}

struct McTable {
    std::array<std::vector<Tri>, 256> cases;
    McTable() {
        // Corner 0 inside: the one triangle must face away from it, towards (1, 1, 1).
        bool reverse = false;
        const auto probe = build_case(1, false);
        if (probe.size() == 1) {
            const CubeEdges& ce = cube_edges();
            auto mid = [&](int e) {
                const int a = ce.a[std::size_t(e)], b = a | (1 << ce.axis[std::size_t(e)]);
                const auto pa = corner_pos(a), pb = corner_pos(b);
                return std::array<int, 3>{pa[0] + pb[0], pa[1] + pb[1], pa[2] + pb[2]};
            };
            const auto p0 = mid(probe[0][0]), p1 = mid(probe[0][1]), p2 = mid(probe[0][2]);
            const int u[3] = {p1[0] - p0[0], p1[1] - p0[1], p1[2] - p0[2]};
            const int v[3] = {p2[0] - p0[0], p2[1] - p0[1], p2[2] - p0[2]};
            const int nx = u[1] * v[2] - u[2] * v[1], ny = u[2] * v[0] - u[0] * v[2], nz = u[0] * v[1] - u[1] * v[0];
            reverse = nx + ny + nz < 0;
        }
        for (int c = 0; c < 256; ++c) cases[std::size_t(c)] = build_case(c, reverse);
    }
};
const McTable& mc_table() {
    static const McTable t;
    return t;
}

// The weights of the occupancy blurred `p` times by a 3 x 3 x 3 box average: the blur is separable, so a sample's value is the sum
// over the three axes of w[dx] * w[dy] * w[dz] * occupied(cell), an integer numerator over `den`. Integer sums do not depend on the order
// they are added in, so the separable passes give exactly the numerators a direct 27 or 125 cell sum gives.
struct Blur {
    int p;
    std::array<int, 5> w{};
    int den = 1;
    explicit Blur(int passes) : p(passes) {
        if (p == 0) w = {1, 0, 0, 0, 0};
        if (p == 1) w = {1, 1, 1, 0, 0};
        if (p == 2) w = {1, 2, 3, 2, 1};
        int s = 0;
        for (int i = 0; i < 2 * p + 1; ++i) s += w[std::size_t(i)];
        den = s * s * s;
    }
    bool inside(std::int32_t n) const { return 2 * n > den; }
};

constexpr std::uint32_t kNone = 0xFFFFFFFFu;

// Marching cubes over the cubes [c0, c1) (cell coordinates of the lowest sample of a cube, in the coordinates of `g`). `off` is added
// to the coordinates of a vertex to give the cell coordinates of the full grid (VoxelMeshOptions::cellOffset).
Result<ModelMesh> smooth_region(const VoxelGrid& g, const VoxelMeshOptions& o, std::array<int, 3> c0,
                                std::array<int, 3> c1, const std::array<int, 3>& off) {
    ModelMesh mesh;
    if (c1[0] <= c0[0] || c1[1] <= c0[1] || c1[2] <= c0[2]) return mesh;
    const int passes = std::clamp(o.smoothing, 0, 2);
    const Blur D(passes);
    const int size[3] = {g.sx, g.sy, g.sz};
    {
        // The cells this region reads: the samples c0 - 1 .. c1 + 1 (a vertex takes a gradient one sample away), each over
        // `passes` cells around it. All air or all filled there means no surface: nothing to mesh.
        const int r = passes + 1;
        std::array<int, 3> lo{}, hi{};  // inclusive, clipped to the grid
        bool inGrid = true;
        for (int i = 0; i < 3; ++i) {
            lo[std::size_t(i)] = c0[std::size_t(i)] - r;
            hi[std::size_t(i)] = c1[std::size_t(i)] + r;
            if (lo[std::size_t(i)] < 0 || hi[std::size_t(i)] > size[i] - 1) inGrid = false;
            lo[std::size_t(i)] = std::max(lo[std::size_t(i)], 0);
            hi[std::size_t(i)] = std::min(hi[std::size_t(i)], size[i] - 1);
        }
        bool seenAir = !inGrid, seenFilled = false;
        for (int y = lo[1]; y <= hi[1] && !(seenAir && seenFilled); ++y) {
            for (int z = lo[2]; z <= hi[2] && !(seenAir && seenFilled); ++z) {
                const std::uint8_t* row = g.cells.data() + g.index(lo[0], y, z);
                for (int x = 0; x <= hi[0] - lo[0]; ++x) (row[x] != 0 ? seenFilled : seenAir) = true;
            }
        }
        if (!seenFilled || !seenAir) return mesh;
    }
    const CubeEdges& ce = cube_edges();
    const McTable& table = mc_table();
    const int nxs = c1[0] - c0[0] + 1, nzs = c1[2] - c0[2] + 1;  // samples per layer of the edge tables
    const std::size_t layerSize = std::size_t(nxs) * std::size_t(nzs);
    std::array<std::vector<std::uint32_t>, 2> ex, ez;
    std::vector<std::uint32_t> ey(layerSize, kNone);
    for (int l = 0; l < 2; ++l) {
        ex[std::size_t(l)].assign(layerSize, kNone);
        ez[std::size_t(l)].assign(layerSize, kNone);
    }
    // Density layers (the numerators of the blur at every sample of one y, one sample further than the cubes on x and z, for the
    // gradients), built from slices (the occupancy blurred along x and z in one y of cells). Both are rings: a layer is built
    // once when asked for, and the next y finds most of its slices ready.
    const int gx0 = c0[0] - 1, gz0 = c0[2] - 1;
    const int gw = nxs + 2, gd = nzs + 2;
    const std::size_t denseSize = std::size_t(gw) * std::size_t(gd);
    std::array<std::vector<std::int32_t>, 8> slices;
    std::array<std::vector<std::int32_t>, 4> layers;
    std::array<int, 8> sliceTag;
    std::array<int, 4> layerTag;
    sliceTag.fill(std::numeric_limits<int>::min());
    layerTag.fill(std::numeric_limits<int>::min());
    std::vector<std::int32_t> tmp;
    std::vector<std::uint8_t> row;
    const int taps = 2 * passes + 1;
    auto slice_of = [&](int y) -> const std::vector<std::int32_t>& {
        const std::size_t k = std::size_t(((y % 8) + 8) % 8);
        if (sliceTag[k] == y) return slices[k];
        sliceTag[k] = y;
        const int rows = gd + 2 * passes, cols = gw + 2 * passes;
        tmp.assign(std::size_t(rows) * std::size_t(gw), 0);
        for (int r = 0; r < rows; ++r) {
            const int z = gz0 - passes + r;
            row.assign(std::size_t(cols), 0);
            if (y >= 0 && y < g.sy && z >= 0 && z < g.sz) {
                for (int c = 0; c < cols; ++c) {
                    const int x = gx0 - passes + c;
                    if (x >= 0 && x < g.sx) row[std::size_t(c)] = g.cells[g.index(x, y, z)] != 0 ? 1 : 0;
                }
            }
            for (int xi = 0; xi < gw; ++xi) {
                std::int32_t sum = 0;
                for (int d = 0; d < taps; ++d) sum += D.w[std::size_t(d)] * row[std::size_t(xi + d)];
                tmp[std::size_t(r) * std::size_t(gw) + std::size_t(xi)] = sum;
            }
        }
        std::vector<std::int32_t>& out = slices[k];
        out.assign(denseSize, 0);
        for (int zi = 0; zi < gd; ++zi) {
            for (int xi = 0; xi < gw; ++xi) {
                std::int32_t sum = 0;
                for (int d = 0; d < taps; ++d)
                    sum += D.w[std::size_t(d)] * tmp[std::size_t(zi + d) * std::size_t(gw) + std::size_t(xi)];
                out[std::size_t(zi) * std::size_t(gw) + std::size_t(xi)] = sum;
            }
        }
        return out;
    };
    auto layer_of = [&](int y) -> const std::vector<std::int32_t>& {
        const std::size_t k = std::size_t(((y % 4) + 4) % 4);
        if (layerTag[k] == y) return layers[k];
        layerTag[k] = y;
        std::vector<std::int32_t>& out = layers[k];
        out.assign(denseSize, 0);
        for (int d = 0; d < taps; ++d) {
            const std::vector<std::int32_t>& sl = slice_of(y - passes + d);
            const std::int32_t wd = D.w[std::size_t(d)];
            for (std::size_t i = 0; i < denseSize; ++i) out[i] += wd * sl[i];
        }
        return out;
    };
    // The density numerator at a sample of the cubes' range, one sample more on x and z, any y.
    auto dens_at = [&](int x, int y, int z) {
        return layer_of(y)[std::size_t(z - gz0) * std::size_t(gw) + std::size_t(x - gx0)];
    };
    std::vector<std::uint8_t> vpal;
    std::vector<std::uint32_t> degenerate;  // vertices whose gradient gave no normal
    bool overCap = false;

    auto gradient = [&](int x, int y, int z) {
        return Vec3{float(dens_at(x + 1, y, z) - dens_at(x - 1, y, z)),
                    float(dens_at(x, y + 1, z) - dens_at(x, y - 1, z)),
                    float(dens_at(x, y, z + 1) - dens_at(x, y, z - 1))};
    };

    // The vertex on the edge from sample p0 (density n0) along `axis` to the next sample (density n1).
    auto make_vertex = [&](std::array<int, 3> p0, int axis, std::int32_t n0, std::int32_t n1) -> std::uint32_t {
        if (mesh.positions.size() >= kVoxelMeshMaxVertices) {
            overCap = true;
            return 0;
        }
        std::array<int, 3> p1 = p0;
        p1[std::size_t(axis)] += 1;
        const float t = float(D.den - 2 * n0) / float(2 * (n1 - n0));
        std::array<float, 3> pos{};
        for (int i = 0; i < 3; ++i) pos[std::size_t(i)] = float(p0[std::size_t(i)] + off[std::size_t(i)]) + 0.5f;
        pos[std::size_t(axis)] += t;
        mesh.positions.push_back(world_pos(o, pos[0], pos[1], pos[2]));
        const Vec3 g0 = gradient(p0[0], p0[1], p0[2]), g1 = gradient(p1[0], p1[1], p1[2]);
        Vec3 nrm = lerp(g0, g1, t) * -1.0f;
        if (length_sq(nrm) < 1.0e-8f) {
            degenerate.push_back(std::uint32_t(mesh.normals.size()));
            nrm = Vec3{0, 1, 0};
        } else {
            nrm = normalize(nrm);
        }
        mesh.normals.push_back(nrm);
        // The palette entry of the filled cell nearest to the sample inside the edge.
        const std::array<int, 3>& q = D.inside(n0) ? p0 : p1;
        std::uint8_t pal = 1;
        int best = 1 << 30;
        if (const std::uint8_t here = g.get(q[0], q[1], q[2]); here != 0) {
            best = 0;  // nothing is nearer than the cell itself
            pal = here;
        }
        for (int dz = -passes; dz <= passes && best > 0; ++dz) {
            for (int dy = -passes; dy <= passes; ++dy) {
                for (int dx = -passes; dx <= passes; ++dx) {
                    const std::uint8_t c = g.get(q[0] + dx, q[1] + dy, q[2] + dz);
                    const int d2 = dx * dx + dy * dy + dz * dz;
                    if (c != 0 && d2 < best) {
                        best = d2;
                        pal = c;
                    }
                }
            }
        }
        vpal.push_back(pal);
        mesh.uvs.push_back(voxel_palette_uv(pal));
        mesh.colors.push_back({1, 1, 1, 1});
        return std::uint32_t(mesh.positions.size() - 1);
    };

    for (int j = c0[1]; j < c1[1]; ++j) {
        const std::array<const std::vector<std::int32_t>*, 2> dens = {&layer_of(j), &layer_of(j + 1)};
        std::fill(ey.begin(), ey.end(), kNone);
        for (int k = c0[2]; k < c1[2]; ++k) {
            for (int i = c0[0]; i < c1[0]; ++i) {
                std::array<std::int32_t, 8> d{};
                int config = 0;
                for (int c = 0; c < 8; ++c) {
                    const std::size_t at =
                        std::size_t(k - gz0 + ((c >> 2) & 1)) * std::size_t(gw) + std::size_t(i - gx0 + (c & 1));
                    d[std::size_t(c)] = (*dens[std::size_t((c >> 1) & 1)])[at];
                    if (D.inside(d[std::size_t(c)])) config |= 1 << c;
                }
                if (config == 0 || config == 255) continue;
                std::array<std::uint32_t, 12> vert;
                vert.fill(kNone);
                for (const Tri& tri : table.cases[std::size_t(config)]) {
                    std::uint32_t idx[3];
                    for (int v = 0; v < 3; ++v) {
                        const int e = tri[std::size_t(v)];
                        if (vert[std::size_t(e)] == kNone) {
                            const int a = ce.a[std::size_t(e)], ax = ce.axis[std::size_t(e)], b = a | (1 << ax);
                            const std::array<int, 3> ap = corner_pos(a);
                            const std::size_t slot =
                                std::size_t(k - c0[2] + ap[2]) * std::size_t(nxs) + std::size_t(i - c0[0] + ap[0]);
                            std::vector<std::uint32_t>& store = ax == 0   ? ex[std::size_t(ap[1])]
                                                                : ax == 2 ? ez[std::size_t(ap[1])]
                                                                          : ey;
                            if (store[slot] == kNone) {
                                store[slot] = make_vertex({i + ap[0], j + ap[1], k + ap[2]}, ax, d[std::size_t(a)],
                                                          d[std::size_t(b)]);
                            }
                            vert[std::size_t(e)] = store[slot];
                        }
                        idx[v] = vert[std::size_t(e)];
                    }
                    mesh.indices.push_back(idx[0]);
                    mesh.indices.push_back(idx[1]);
                    mesh.indices.push_back(idx[2]);
                    mesh.triParts.push_back(o.partOf[vpal[idx[0]]]);
                }
                if (overCap) return over_cap_error("smooth mesh");
            }
        }
        ex[0].swap(ex[1]);
        ez[0].swap(ez[1]);
        std::fill(ex[1].begin(), ex[1].end(), kNone);
        std::fill(ez[1].begin(), ez[1].end(), kNone);
    }
    if (!degenerate.empty()) {
        std::vector<Vec3> acc(mesh.positions.size());
        for (std::size_t t = 0; t + 2 < mesh.indices.size(); t += 3) {
            const std::uint32_t a = mesh.indices[t], b = mesh.indices[t + 1], c = mesh.indices[t + 2];
            const Vec3 fn = cross(mesh.positions[b] - mesh.positions[a], mesh.positions[c] - mesh.positions[a]);
            acc[a] = acc[a] + fn;
            acc[b] = acc[b] + fn;
            acc[c] = acc[c] + fn;
        }
        for (std::uint32_t v : degenerate) {
            const Vec3 n = normalize(acc[v]);
            mesh.normals[v] = length_sq(n) > 0 ? n : Vec3{0, 1, 0};
        }
    }
    return mesh;
}

}  // namespace

Result<ModelMesh> voxel_mesh_smooth(const VoxelGrid& grid, const VoxelMeshOptions& options) {
    if (auto bad = check_options(options)) return *bad;
    if (grid.sx <= 0 || grid.sy <= 0 || grid.sz <= 0) return ModelMesh{};
    const int pad = std::clamp(options.smoothing, 0, 2) + 1;
    return smooth_region(grid, options, {-pad, -pad, -pad}, {grid.sx + pad - 1, grid.sy + pad - 1, grid.sz + pad - 1},
                         {0, 0, 0});
}

Result<ModelMesh> voxel_mesh_smooth_chunk(const VoxelGrid& grid, int cx, int cy, int cz,
                                          const VoxelMeshOptions& options) {
    if (auto bad = check_options(options)) return *bad;
    if (grid.sx <= 0 || grid.sy <= 0 || grid.sz <= 0) return ModelMesh{};
    const int pad = std::clamp(options.smoothing, 0, 2) + 1;
    const int off[3] = {options.cellOffset.x, options.cellOffset.y, options.cellOffset.z};
    const int full[3] = {options.fullSize.x > 0 ? options.fullSize.x : grid.sx,
                         options.fullSize.y > 0 ? options.fullSize.y : grid.sy,
                         options.fullSize.z > 0 ? options.fullSize.z : grid.sz};
    const int chunk[3] = {cx, cy, cz};
    const int cc = options.chunkCells > 0 ? options.chunkCells : kVoxelChunk;
    std::array<int, 3> lo{}, hi{}, o3{};
    for (int i = 0; i < 3; ++i) {
        const int count = (full[i] + cc - 1) / cc;
        if (chunk[i] < 0 || chunk[i] >= count) return ModelMesh{};
        // In the coordinates of the full grid, then of the window.
        const int l = chunk[i] == 0 ? -pad : chunk[i] * cc;
        const int h = chunk[i] == count - 1 ? full[i] + pad - 1 : (chunk[i] + 1) * cc;
        lo[std::size_t(i)] = l - off[i];
        hi[std::size_t(i)] = h - off[i];
        o3[std::size_t(i)] = off[i];
    }
    return smooth_region(grid, options, lo, hi, o3);
}

}  // namespace fa
