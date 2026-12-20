// The blocky voxel mesher, the downsampler, the LODs and the box cover (voxel_mesh.h). The smooth mesher is voxel_smooth.cpp.
#include <algorithm>
#include <cstdint>

#include "voxel_mesh_internal.h"

namespace fa {

using namespace voxel_mesh_detail;

Vec2 voxel_palette_uv(std::uint8_t index) {
    constexpr float kStep = 1.0f / float(kVoxelPaletteTexels);
    return {(float(index % kVoxelPaletteTexels) + 0.5f) * kStep, (float(index / kVoxelPaletteTexels) + 0.5f) * kStep};
}

namespace {

// The ambient occlusion of one corner of a face from the 3 air-layer cells that touch it.
int corner_ao(bool side1, bool side2, bool corner) {
    if (side1 && side2) return 0;
    return 3 - (int(side1) + int(side2) + int(corner));
}

float ao_factor(int ao, float strength) {
    constexpr float kTable[4] = {0.4f, 0.6f, 0.8f, 1.0f};
    return 1.0f - strength * (1.0f - kTable[ao]);
}

// Meshes the faces of the filled cells in [lo, hi) (cell coordinates, hi exclusive; inside the grid).
// `off` is added to the cell coordinates of the positions (the window of a larger grid, VoxelMeshOptions::cellOffset).
Result<ModelMesh> mesh_box(const VoxelGrid& g, const std::array<int, 3>& lo, const std::array<int, 3>& hi,
                           const VoxelMeshOptions& o, const std::array<int, 3>& off = {0, 0, 0}) {
    ModelMesh mesh;
    const float strength = std::clamp(o.aoStrength, 0.0f, 1.0f);
    std::vector<std::uint32_t> mask;
    for (int dir = 0; dir < 6; ++dir) {
        const int a = dir / 2;
        const int sgn = (dir % 2 == 0) ? 1 : -1;
        const int ua = (a + 1) % 3, va = (a + 2) % 3;  // u x v = +a
        const int W = hi[ua] - lo[ua], H = hi[va] - lo[va];
        if (W <= 0 || H <= 0 || hi[a] <= lo[a]) continue;
        mask.assign(std::size_t(W) * std::size_t(H), 0);
        for (int s = lo[a]; s < hi[a]; ++s) {
            // The mask of this slice: 0 = no face, else palette << 8 | the 4 corner ao values (2 bits each).
            bool any = false;
            for (int iv = 0; iv < H; ++iv) {
                for (int iu = 0; iu < W; ++iu) {
                    std::array<int, 3> c{};
                    c[a] = s;
                    c[ua] = lo[ua] + iu;
                    c[va] = lo[va] + iv;
                    const std::uint8_t pal = g.get(c[0], c[1], c[2]);
                    if (pal == 0) continue;
                    std::array<int, 3> air = c;
                    air[a] += sgn;
                    if (g.get(air[0], air[1], air[2]) != 0) continue;
                    std::uint32_t aoBits = 0;
                    if (o.ambientOcclusion) {
                        for (int k = 0; k < 4; ++k) {
                            const int du = (k & 1) ? 1 : -1, dv = (k & 2) ? 1 : -1;
                            auto solid = [&](int du2, int dv2) {
                                std::array<int, 3> p = air;
                                p[ua] += du2;
                                p[va] += dv2;
                                return g.get(p[0], p[1], p[2]) != 0;
                            };
                            aoBits |= std::uint32_t(corner_ao(solid(du, 0), solid(0, dv), solid(du, dv))) << (2 * k);
                        }
                    } else {
                        aoBits = 0xFF;  // all four corners open
                    }
                    mask[std::size_t(iv) * std::size_t(W) + std::size_t(iu)] = (std::uint32_t(pal) << 8) | aoBits;
                    any = true;
                }
            }
            if (!any) continue;
            // Greedy rectangles: grow along u, then along v.
            for (int iv = 0; iv < H; ++iv) {
                for (int iu = 0; iu < W; ++iu) {
                    const std::uint32_t key = mask[std::size_t(iv) * std::size_t(W) + std::size_t(iu)];
                    if (key == 0) continue;
                    int w = 1;
                    while (iu + w < W && mask[std::size_t(iv) * std::size_t(W) + std::size_t(iu + w)] == key) ++w;
                    int h = 1;
                    for (; iv + h < H; ++h) {
                        bool row = true;
                        for (int k = 0; k < w; ++k) {
                            if (mask[std::size_t(iv + h) * std::size_t(W) + std::size_t(iu + k)] != key) {
                                row = false;
                                break;
                            }
                        }
                        if (!row) break;
                    }
                    for (int j = 0; j < h; ++j) {
                        for (int k = 0; k < w; ++k)
                            mask[std::size_t(iv + j) * std::size_t(W) + std::size_t(iu + k)] = 0;
                    }
                    if (mesh.positions.size() + 4 > kVoxelMeshMaxVertices) return over_cap_error("mesh");
                    // The quad: corners 00, 10, 11, 01 (u, v), on the plane of the face.
                    const int plane = s + (sgn > 0 ? 1 : 0);
                    const int u0 = lo[ua] + iu, v0 = lo[va] + iv;
                    const int cu[4] = {u0, u0 + w, u0 + w, u0};
                    const int cv[4] = {v0, v0, v0 + h, v0 + h};
                    const int cornerOfVertex[4] = {0, 1, 3, 2};  // bit k of the ao bits: iu_c + 2 * iv_c
                    const std::uint8_t pal = std::uint8_t(key >> 8);
                    const Vec2 uv = voxel_palette_uv(pal);
                    Vec3 normal{};
                    normal[a] = float(sgn);
                    int aoV[4];
                    const std::uint32_t base = std::uint32_t(mesh.positions.size());
                    for (int k = 0; k < 4; ++k) {
                        std::array<float, 3> p{};
                        p[a] = float(plane + off[a]);
                        p[ua] = float(cu[k] + off[ua]);
                        p[va] = float(cv[k] + off[va]);
                        mesh.positions.push_back(world_pos(o, p[0], p[1], p[2]));
                        mesh.normals.push_back(normal);
                        mesh.uvs.push_back(uv);
                        aoV[k] = int((key >> (2 * cornerOfVertex[k])) & 3u);
                        const float f = o.ambientOcclusion ? ao_factor(aoV[k], strength) : 1.0f;
                        mesh.colors.push_back({f, f, f, 1.0f});
                    }
                    // Diagonal 0-2 unless the other pair has the smaller ao sum.
                    const bool flip = aoV[0] + aoV[2] > aoV[1] + aoV[3];
                    std::uint32_t t[6];
                    if (!flip) {
                        const std::uint32_t q[6] = {0, 1, 2, 0, 2, 3};
                        std::copy(q, q + 6, t);
                    } else {
                        const std::uint32_t q[6] = {1, 2, 3, 1, 3, 0};
                        std::copy(q, q + 6, t);
                    }
                    if (sgn < 0) {  // seen from -a the 00 -> 10 -> 11 order is clockwise: reverse each triangle
                        std::swap(t[1], t[2]);
                        std::swap(t[4], t[5]);
                    }
                    for (int k = 0; k < 6; ++k) mesh.indices.push_back(base + t[k]);
                    const std::uint32_t part = o.partOf[pal];
                    mesh.triParts.push_back(part);
                    mesh.triParts.push_back(part);
                    iu += w - 1;
                }
            }
        }
    }
    return mesh;
}

}  // namespace

Result<ModelMesh> voxel_mesh_greedy(const VoxelGrid& grid, const VoxelMeshOptions& options) {
    if (auto bad = check_options(options)) return *bad;
    if (grid.sx <= 0 || grid.sy <= 0 || grid.sz <= 0) return ModelMesh{};
    return mesh_box(grid, {0, 0, 0}, {grid.sx, grid.sy, grid.sz}, options);
}

Result<ModelMesh> voxel_mesh_chunk(const VoxelGrid& grid, int cx, int cy, int cz, const VoxelMeshOptions& options) {
    if (auto bad = check_options(options)) return *bad;
    if (grid.sx <= 0 || grid.sy <= 0 || grid.sz <= 0 || cx < 0 || cy < 0 || cz < 0) return ModelMesh{};
    const std::int64_t cc = options.chunkCells > 0 ? options.chunkCells : kVoxelChunk;
    const std::int64_t lo[3] = {std::int64_t(cx) * cc, std::int64_t(cy) * cc, std::int64_t(cz) * cc};
    const int off[3] = {options.cellOffset.x, options.cellOffset.y, options.cellOffset.z};
    const int full[3] = {options.fullSize.x > 0 ? options.fullSize.x : grid.sx,
                         options.fullSize.y > 0 ? options.fullSize.y : grid.sy,
                         options.fullSize.z > 0 ? options.fullSize.z : grid.sz};
    std::array<int, 3> l{}, h{}, o3{};
    for (int i = 0; i < 3; ++i) {
        if (lo[i] >= full[i]) return ModelMesh{};
        l[i] = int(lo[i] - off[i]);  // window coordinates
        h[i] = int(std::min<std::int64_t>(lo[i] + cc, full[i]) - off[i]);
        o3[i] = off[i];
    }
    return mesh_box(grid, l, h, options, o3);
}

Result<VoxelGrid> voxel_downsample(const VoxelGrid& grid, int factor) {
    if (factor < 1) {
        return make_error("the downsample factor is " + std::to_string(factor) + ", it must be at least 1",
                          "Use 2 to halve every side, 4 to quarter it.");
    }
    if (grid.sx <= 0 || grid.sy <= 0 || grid.sz <= 0) return VoxelGrid{};
    const std::int64_t f = factor;
    const int nx = int((grid.sx + f - 1) / f), ny = int((grid.sy + f - 1) / f), nz = int((grid.sz + f - 1) / f);
    if (!voxel_grid_size_ok(nx, ny, nz)) {
        return make_error("the downsampled grid " + std::to_string(nx) + " x " + std::to_string(ny) + " x " +
                          std::to_string(nz) + " is not a valid voxel grid");
    }
    VoxelGrid out(nx, ny, nz);
    std::array<std::uint32_t, 256> counts{};
    for (int y = 0; y < ny; ++y) {
        for (int z = 0; z < nz; ++z) {
            for (int x = 0; x < nx; ++x) {
                const int x0 = int(x * f), y0 = int(y * f), z0 = int(z * f);
                const int x1 = int(std::min<std::int64_t>(x0 + f, grid.sx));
                const int y1 = int(std::min<std::int64_t>(y0 + f, grid.sy));
                const int z1 = int(std::min<std::int64_t>(z0 + f, grid.sz));
                counts.fill(0);
                std::uint32_t filled = 0;
                for (int yy = y0; yy < y1; ++yy) {
                    for (int zz = z0; zz < z1; ++zz) {
                        for (int xx = x0; xx < x1; ++xx) {
                            const std::uint8_t c = grid.cells[grid.index(xx, yy, zz)];
                            if (c == 0) continue;
                            ++counts[c];
                            ++filled;
                        }
                    }
                }
                const std::uint32_t total = std::uint32_t((x1 - x0) * (y1 - y0) * (z1 - z0));
                if (filled == 0 || filled * 2 < total) continue;
                int best = 1;
                for (int i = 2; i < 256; ++i) {
                    if (counts[i] > counts[best]) best = i;
                }
                out.cells[out.index(x, y, z)] = std::uint8_t(best);
            }
        }
    }
    return out;
}

Result<std::vector<ModelMesh>> voxel_mesh_lods(const VoxelGrid& grid, const VoxelMeshOptions& options, int levels) {
    if (auto bad = check_options(options)) return *bad;
    levels = std::clamp(levels, 1, 8);
    std::vector<ModelMesh> out;
    out.reserve(std::size_t(levels));
    VoxelGrid current = grid;
    VoxelMeshOptions o = options;
    for (int n = 0; n < levels; ++n) {
        if (n > 0) {
            auto smaller = voxel_downsample(current, 2);
            if (!smaller.ok()) return smaller.error();
            current = std::move(*smaller);
            o.voxelSize *= 2;
            o.origin = o.origin * 0.5f;
        }
        auto mesh = voxel_mesh_greedy(current, o);
        if (!mesh.ok()) return mesh.error();
        out.push_back(std::move(*mesh));
    }
    return out;
}

Result<std::vector<VoxelBox>> voxel_box_cover(const VoxelGrid& grid, const std::optional<VoxelBox>& region) {
    std::vector<VoxelBox> boxes;
    if (grid.sx <= 0 || grid.sy <= 0 || grid.sz <= 0) return boxes;
    VoxelCoord lo{0, 0, 0}, hi{grid.sx - 1, grid.sy - 1, grid.sz - 1};
    if (region) {
        lo = {std::max(lo.x, region->min.x), std::max(lo.y, region->min.y), std::max(lo.z, region->min.z)};
        hi = {std::min(hi.x, region->max.x), std::min(hi.y, region->max.y), std::min(hi.z, region->max.z)};
    }
    if (lo.x > hi.x || lo.y > hi.y || lo.z > hi.z) return boxes;
    const int W = hi.x - lo.x + 1, D = hi.z - lo.z + 1, H = hi.y - lo.y + 1;
    std::vector<std::uint8_t> done(std::size_t(W) * std::size_t(D) * std::size_t(H), 0);
    auto at = [&](int x, int y, int z) {
        return std::size_t(x - lo.x) +
               std::size_t(W) * (std::size_t(z - lo.z) + std::size_t(D) * std::size_t(y - lo.y));
    };
    auto free_cell = [&](int x, int y, int z) {
        return grid.cells[grid.index(x, y, z)] != 0 && done[at(x, y, z)] == 0;
    };
    for (int y = lo.y; y <= hi.y; ++y) {
        for (int z = lo.z; z <= hi.z; ++z) {
            for (int x = lo.x; x <= hi.x; ++x) {
                if (!free_cell(x, y, z)) continue;
                int x1 = x;
                while (x1 + 1 <= hi.x && free_cell(x1 + 1, y, z)) ++x1;
                int z1 = z;
                auto row_free = [&](int yy, int zz) {
                    for (int xx = x; xx <= x1; ++xx) {
                        if (!free_cell(xx, yy, zz)) return false;
                    }
                    return true;
                };
                while (z1 + 1 <= hi.z && row_free(y, z1 + 1)) ++z1;
                int y1 = y;
                auto slab_free = [&](int yy) {
                    for (int zz = z; zz <= z1; ++zz) {
                        if (!row_free(yy, zz)) return false;
                    }
                    return true;
                };
                while (y1 + 1 <= hi.y && slab_free(y1 + 1)) ++y1;
                if (boxes.size() >= kVoxelBoxCoverMaxBoxes) {
                    return make_error("the box cover would pass " + std::to_string(kVoxelBoxCoverMaxBoxes) + " boxes",
                                      "Cover a smaller region, or collide with a coarser grid (voxel_downsample).");
                }
                for (int yy = y; yy <= y1; ++yy) {
                    for (int zz = z; zz <= z1; ++zz) {
                        for (int xx = x; xx <= x1; ++xx) done[at(xx, yy, zz)] = 1;
                    }
                }
                boxes.push_back({{x, y, z}, {x1, y1, z1}});
            }
        }
    }
    return boxes;
}

}  // namespace fa
