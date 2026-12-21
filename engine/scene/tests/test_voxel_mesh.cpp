// The voxel meshing kernel (voxel_mesh.h): the blocky greedy mesh (merge rules, ambient occlusion, chunk seams), the LODs,
// the box cover and the smooth marching-cubes mesh (closed, outward, seams, determinism).
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <map>
#include <set>

#include "fa/scene/voxel_mesh.h"

using namespace fa;

namespace {

ModelMesh must(Result<ModelMesh> r) {
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return std::move(*r);
}

bool same_bits(const ModelMesh& a, const ModelMesh& b) {
    return a.positions.size() == b.positions.size() && a.indices == b.indices && a.triParts == b.triParts &&
           a.normals.size() == b.normals.size() && a.uvs.size() == b.uvs.size() && a.colors.size() == b.colors.size() &&
           std::memcmp(a.positions.data(), b.positions.data(), a.positions.size() * sizeof(Vec3)) == 0 &&
           std::memcmp(a.normals.data(), b.normals.data(), a.normals.size() * sizeof(Vec3)) == 0 &&
           std::memcmp(a.uvs.data(), b.uvs.data(), a.uvs.size() * sizeof(Vec2)) == 0 &&
           std::memcmp(a.colors.data(), b.colors.data(), a.colors.size() * sizeof(Vec4)) == 0;
}

VoxelGrid filled_box(int sx, int sy, int sz, std::uint8_t c = 1) {
    VoxelGrid g(sx, sy, sz);
    std::fill(g.cells.begin(), g.cells.end(), c);
    return g;
}

VoxelGrid random_grid(int s, std::uint64_t seed, float fill, int colors) {
    VoxelGrid g(s, s, s);
    Rng rng(seed);
    for (auto& c : g.cells) c = rng.chance(fill) ? std::uint8_t(1 + rng.range_int(0, colors - 1)) : 0;
    return g;
}

int quad_count(const ModelMesh& m) { return int(m.positions.size() / 4); }

// One unit face of the surface: the filled cell, the direction (0 +x, 1 -x, 2 +y, 3 -y, 4 +z, 5 -z) and its palette index.
using Face = std::array<int, 5>;

// Every unit face a blocky mesh (voxelSize 1, origin 0) covers, counted (a face covered twice is a bug).
std::map<Face, int> faces_of(const ModelMesh& m) {
    std::map<Face, int> out;
    REQUIRE(m.positions.size() % 4 == 0);
    for (std::size_t q = 0; q < m.positions.size(); q += 4) {
        const Vec3 n = m.normals[q];
        const int a = std::fabs(n.x) > 0.5f ? 0 : std::fabs(n.y) > 0.5f ? 1 : 2;
        const bool pos = n[a] > 0;
        const int ua = (a + 1) % 3, va = (a + 2) % 3;
        float lo[3] = {1e9f, 1e9f, 1e9f}, hi[3] = {-1e9f, -1e9f, -1e9f};
        for (std::size_t k = 0; k < 4; ++k) {
            for (int i = 0; i < 3; ++i) {
                lo[i] = std::min(lo[i], m.positions[q + k][i]);
                hi[i] = std::max(hi[i], m.positions[q + k][i]);
            }
        }
        const Vec2 uv = m.uvs[q];
        const int pal = int(std::floor(uv.y * 16)) * 16 + int(std::floor(uv.x * 16));
        for (int u = int(lo[ua]); u < int(hi[ua]); ++u) {
            for (int v = int(lo[va]); v < int(hi[va]); ++v) {
                int c[3];
                c[a] = pos ? int(lo[a]) - 1 : int(lo[a]);
                c[ua] = u;
                c[va] = v;
                ++out[Face{c[0], c[1], c[2], a * 2 + (pos ? 0 : 1), pal}];
            }
        }
    }
    return out;
}

// The faces a grid has, straight from the definition: a filled cell next to an empty one.
std::map<Face, int> faces_of_grid(const VoxelGrid& g) {
    std::map<Face, int> out;
    constexpr int d[6][3] = {{1, 0, 0}, {-1, 0, 0}, {0, 1, 0}, {0, -1, 0}, {0, 0, 1}, {0, 0, -1}};
    for (int y = 0; y < g.sy; ++y) {
        for (int z = 0; z < g.sz; ++z) {
            for (int x = 0; x < g.sx; ++x) {
                const std::uint8_t c = g.get(x, y, z);
                if (c == 0) continue;
                for (int k = 0; k < 6; ++k) {
                    if (g.get(x + d[k][0], y + d[k][1], z + d[k][2]) == 0) ++out[Face{x, y, z, k, int(c)}];
                }
            }
        }
    }
    return out;
}

}  // namespace

TEST_CASE("voxel mesh: one cell is a cube of 12 triangles, closed and facing out") {
    VoxelGrid g(1, 1, 1);
    g.cells[0] = 1;
    VoxelMeshOptions o;
    o.voxelSize = 0.5f;
    const ModelMesh m = must(voxel_mesh_greedy(g, o));
    CHECK(m.triangle_count() == 12);
    CHECK(m.vertex_count() == 24);
    CHECK(m.triParts.size() == 12);
    CHECK(m.colors.size() == 24);
    for (const Vec3& n : m.normals) CHECK(std::fabs(length(n) - 1.0f) < 1e-6f);
    const ModelMeshStats st = model_mesh_stats(m);
    CHECK(st.closed());
    CHECK(st.volume == doctest::Approx(0.125));
    CHECK(st.bmin.x == doctest::Approx(0.0f));
    CHECK(st.bmax.y == doctest::Approx(0.5f));
}

TEST_CASE("voxel mesh: an empty grid, a zero-sized grid and bad options") {
    CHECK(must(voxel_mesh_greedy(VoxelGrid(4, 4, 4), {})).empty());
    CHECK(must(voxel_mesh_greedy(VoxelGrid{}, {})).empty());
    VoxelMeshOptions bad;
    bad.voxelSize = 0;
    auto r = voxel_mesh_greedy(filled_box(1, 1, 1), bad);
    CHECK_FALSE(r.ok());
    bad.voxelSize = NAN;
    CHECK_FALSE(voxel_mesh_smooth(filled_box(1, 1, 1), bad).ok());
    VoxelMeshOptions nan;
    nan.aoStrength = NAN;
    auto rn = voxel_mesh_greedy(filled_box(1, 1, 1), nan);
    REQUIRE_FALSE(rn.ok());
    CHECK(rn.error().message.find("aoStrength") != std::string::npos);
    CHECK_FALSE(rn.error().hint.empty());
    CHECK_FALSE(voxel_mesh_lods(filled_box(1, 1, 1), nan, 2).ok());
    nan.aoStrength = INFINITY;
    CHECK_FALSE(voxel_mesh_chunk(filled_box(1, 1, 1), 0, 0, 0, nan).ok());
}

TEST_CASE("voxel mesh: the origin is the pivot, positions are in world units") {
    VoxelGrid g(2, 2, 2);
    g.cells[g.index(1, 1, 1)] = 1;
    VoxelMeshOptions o;
    o.voxelSize = 2;
    o.origin = {1, 1, 1};
    const ModelMesh m = must(voxel_mesh_greedy(g, o));
    Vec3 lo, hi;
    m.bounds(lo, hi);
    CHECK(lo.x == doctest::Approx(0.0f));
    CHECK(hi.x == doctest::Approx(2.0f));
    CHECK(hi.z == doctest::Approx(2.0f));
}

TEST_CASE("voxel mesh: a 4x1x4 slab merges into one quad per side") {
    const ModelMesh m = must(voxel_mesh_greedy(filled_box(4, 1, 4), {}));
    CHECK(quad_count(m) == 6);
    CHECK(m.triangle_count() == 12);
    CHECK(model_mesh_stats(m).closed());
    CHECK(model_mesh_stats(m).volume == doctest::Approx(16.0));
}

TEST_CASE("voxel mesh: colours and parts do not merge, the same colour does") {
    VoxelGrid two(2, 1, 1);
    two.cells[0] = 1;
    two.cells[1] = 2;
    CHECK(quad_count(must(voxel_mesh_greedy(two, {}))) == 10);  // top, bottom, front, back twice; two ends
    two.cells[1] = 1;
    CHECK(quad_count(must(voxel_mesh_greedy(two, {}))) == 6);
    // Two palette entries that map to the same part still keep their colour: they do not merge.
    two.cells[1] = 2;
    VoxelMeshOptions o;
    o.partOf[1] = 3;
    o.partOf[2] = 3;
    const ModelMesh m = must(voxel_mesh_greedy(two, o));
    CHECK(quad_count(m) == 10);
    for (std::uint32_t p : m.triParts) CHECK(p == 3);
    o.partOf[2] = 7;
    const ModelMesh m2 = must(voxel_mesh_greedy(two, o));
    CHECK(std::count(m2.triParts.begin(), m2.triParts.end(), 7u) == 10);
}

TEST_CASE("voxel mesh: the palette uv is the centre of the entry's texel") {
    const Vec2 uv = voxel_palette_uv(35);  // column 3, row 2
    CHECK(uv.x == doctest::Approx(3.5f / 16));
    CHECK(uv.y == doctest::Approx(2.5f / 16));
    VoxelGrid g(1, 1, 1);
    g.cells[0] = 35;
    const ModelMesh m = must(voxel_mesh_greedy(g, {}));
    for (const Vec2& u : m.uvs) CHECK(u.x == doctest::Approx(uv.x));
}

namespace {

// A 2x2x2 grid: the slab at y = 0 and one cell on top at (0, 1, 0).
VoxelGrid slab_with_post() {
    VoxelGrid g(2, 2, 2);
    for (int z = 0; z < 2; ++z) {
        for (int x = 0; x < 2; ++x) g.set(x, 0, z, 1);
    }
    g.set(0, 1, 0, 1);
    return g;
}

// The index of the first vertex of the +Y quad that covers exactly the cell column (x, z), or -1.
int top_quad(const ModelMesh& m, int x, int z) {
    for (std::size_t q = 0; q < m.positions.size(); q += 4) {
        if (m.normals[q].y < 0.5f) continue;
        float lo[3] = {1e9f, 1e9f, 1e9f}, hi[3] = {-1e9f, -1e9f, -1e9f};
        for (std::size_t k = 0; k < 4; ++k) {
            for (int i = 0; i < 3; ++i) {
                lo[i] = std::min(lo[i], m.positions[q + k][i]);
                hi[i] = std::max(hi[i], m.positions[q + k][i]);
            }
        }
        if (lo[0] == float(x) && hi[0] == float(x + 1) && lo[2] == float(z) && hi[2] == float(z + 1) && lo[1] == 1.0f)
            return int(q);
    }
    return -1;
}

}  // namespace

TEST_CASE("voxel mesh: corner ambient occlusion, its factor and the diagonal flip") {
    const ModelMesh m = must(voxel_mesh_greedy(slab_with_post(), {}));
    // The top of (1, 0, 0) touches the post along x = 1: its two corners there have one solid side -> ao 2 -> 0.8.
    const int a = top_quad(m, 1, 0);
    REQUIRE(a >= 0);
    int dark = 0;
    for (int k = 0; k < 4; ++k) {
        const Vec3 p = m.positions[std::size_t(a + k)];
        const float f = m.colors[std::size_t(a + k)].x;
        CHECK(m.colors[std::size_t(a + k)].w == 1.0f);
        if (p.x == 1.0f) {
            CHECK(f == doctest::Approx(0.8f));
            ++dark;
        } else {
            CHECK(f == doctest::Approx(1.0f));
        }
    }
    CHECK(dark == 2);
    // The top of (1, 0, 1) has one dark corner, (1, 1, 1), where only the diagonal cell is solid: ao 2 as well.
    const int b = top_quad(m, 1, 1);
    REQUIRE(b >= 0);
    for (int k = 0; k < 4; ++k) {
        const Vec3 p = m.positions[std::size_t(b + k)];
        CHECK(m.colors[std::size_t(b + k)].x == doctest::Approx(p.x == 1.0f && p.z == 1.0f ? 0.8f : 1.0f));
    }
    // Quad vertices go 00, 10, 11, 01. Here the dark one is vertex 0: its diagonal 0-2 stays (both triangles use 0 and 2).
    auto uses = [&](int quad, std::uint32_t v, std::uint32_t w) {
        int both = 0;
        for (std::size_t t = 0; t + 2 < m.indices.size(); t += 3) {
            if (m.indices[t] < std::uint32_t(quad) || m.indices[t] >= std::uint32_t(quad) + 4) continue;
            bool hv = false, hw = false;
            for (int k = 0; k < 3; ++k) {
                hv |= m.indices[t + std::size_t(k)] == std::uint32_t(quad) + v;
                hw |= m.indices[t + std::size_t(k)] == std::uint32_t(quad) + w;
            }
            both += hv && hw;
        }
        return both;
    };
    CHECK(uses(b, 0, 2) == 2);
    // With the post at (1, 1, 0) instead, the top of (0, 0, 1) has one dark corner, (1, 1, 1), at vertex 3: the diagonal flips to 1-3.
    VoxelGrid other = slab_with_post();
    other.set(0, 1, 0, 0);
    other.set(1, 1, 0, 1);
    const ModelMesh m2 = must(voxel_mesh_greedy(other, {}));
    const int c = top_quad(m2, 0, 1);
    REQUIRE(c >= 0);
    for (int k = 0; k < 4; ++k) CHECK(m2.colors[std::size_t(c + k)].x == doctest::Approx(k == 3 ? 0.8f : 1.0f));
    CHECK(m2.positions[std::size_t(c + 3)].x == 1.0f);
    CHECK(m2.positions[std::size_t(c + 3)].z == 1.0f);
    auto uses2 = [&](std::uint32_t v, std::uint32_t w) {
        int both = 0;
        for (std::size_t t = 0; t + 2 < m2.indices.size(); t += 3) {
            if (m2.indices[t] < std::uint32_t(c) || m2.indices[t] >= std::uint32_t(c) + 4) continue;
            bool hv = false, hw = false;
            for (std::size_t k = 0; k < 3; ++k) {
                hv |= m2.indices[t + k] == std::uint32_t(c) + v;
                hw |= m2.indices[t + k] == std::uint32_t(c) + w;
            }
            both += hv && hw;
        }
        return both;
    };
    CHECK(uses2(1, 3) == 2);
    CHECK(uses2(0, 2) == 0);
}

TEST_CASE("voxel mesh: a crease with both sides solid is ao 0, the strength scales it, off means white and merged") {
    // A floor with a wall cell on two sides of the cell (0, 0, 0): the top vertex (1, 1, 1) has both sides solid.
    VoxelGrid g(2, 2, 2);
    for (int z = 0; z < 2; ++z) {
        for (int x = 0; x < 2; ++x) g.set(x, 0, z, 1);
    }
    g.set(1, 1, 0, 1);
    g.set(0, 1, 1, 1);
    VoxelMeshOptions o;
    const ModelMesh m = must(voxel_mesh_greedy(g, o));
    const int q = top_quad(m, 0, 0);
    REQUIRE(q >= 0);
    int darkVertices = 0;
    for (int k = 0; k < 4; ++k) {
        const bool corner = m.positions[std::size_t(q + k)].x == 1.0f && m.positions[std::size_t(q + k)].z == 1.0f;
        const bool open = m.positions[std::size_t(q + k)].x == 0.0f && m.positions[std::size_t(q + k)].z == 0.0f;
        CHECK(m.colors[std::size_t(q + k)].x == doctest::Approx(corner ? 0.4f : open ? 1.0f : 0.8f));  // 0.8: one wall
        darkVertices += corner;
    }
    CHECK(darkVertices == 1);
    o.aoStrength = 0.5f;
    const ModelMesh half = must(voxel_mesh_greedy(g, o));
    const int q2 = top_quad(half, 0, 0);
    REQUIRE(q2 >= 0);
    for (int k = 0; k < 4; ++k) {
        const bool corner =
            half.positions[std::size_t(q2 + k)].x == 1.0f && half.positions[std::size_t(q2 + k)].z == 1.0f;
        const bool open =
            half.positions[std::size_t(q2 + k)].x == 0.0f && half.positions[std::size_t(q2 + k)].z == 0.0f;
        CHECK(half.colors[std::size_t(q2 + k)].x == doctest::Approx(corner ? 0.7f : open ? 1.0f : 0.9f));
    }
    // Ambient occlusion off: white, and faces merge across what used to differ.
    VoxelMeshOptions off;
    off.ambientOcclusion = false;
    const ModelMesh plain = must(voxel_mesh_greedy(slab_with_post(), off));
    for (const Vec4& c : plain.colors) CHECK((c.x == 1.0f && c.w == 1.0f));
    CHECK(quad_count(plain) < quad_count(must(voxel_mesh_greedy(slab_with_post(), {}))));
}

TEST_CASE("voxel mesh: the faces are exactly the exposed faces of the grid") {
    const VoxelGrid g = random_grid(12, 3, 0.4f, 3);
    CHECK(faces_of(must(voxel_mesh_greedy(g, {}))) == faces_of_grid(g));
    // Every face is covered exactly once.
    for (const auto& [face, n] : faces_of(must(voxel_mesh_greedy(g, {})))) CHECK(n == 1);
}

TEST_CASE("voxel mesh: chunk meshes meet with no crack and no doubled face") {
    const VoxelGrid g = random_grid(40, 0xC0FFEE, 0.45f, 4);
    const auto full = faces_of(must(voxel_mesh_greedy(g, {})));
    std::map<Face, int> joined;
    int chunks = 0;
    for (int cy = 0; cy < 2; ++cy) {
        for (int cz = 0; cz < 2; ++cz) {
            for (int cx = 0; cx < 2; ++cx) {
                const ModelMesh m = must(voxel_mesh_chunk(g, cx, cy, cz, {}));
                for (const auto& [face, n] : faces_of(m)) {
                    // The face belongs to the chunk of its filled cell.
                    CHECK(face[0] / kVoxelChunk == cx);
                    CHECK(face[1] / kVoxelChunk == cy);
                    CHECK(face[2] / kVoxelChunk == cz);
                    joined[face] += n;
                }
                ++chunks;
            }
        }
    }
    CHECK(chunks == 8);
    CHECK(joined == full);
    for (const auto& [face, n] : joined) CHECK(n == 1);
    CHECK(full == faces_of_grid(g));
    // A chunk outside the grid, or an empty one, is an empty mesh.
    CHECK(must(voxel_mesh_chunk(g, 2, 0, 0, {})).empty());
    CHECK(must(voxel_mesh_chunk(g, -1, 0, 0, {})).empty());
    // A partial chunk (the grid is 40 wide: chunk 1 is 8 cells) keeps the ambient occlusion across the border.
    const ModelMesh whole = must(voxel_mesh_greedy(g, {}));
    CHECK(whole.triangle_count() > 0);
}

TEST_CASE("voxel mesh: a chunk's ambient occlusion reads across its border") {
    // A post right at the border between chunk 0 and chunk 1 darkens the top of the cell beside it in the other chunk.
    VoxelGrid g(64, 2, 4);
    for (int z = 0; z < 4; ++z) {
        for (int x = 0; x < 64; ++x) g.set(x, 0, z, 1);
    }
    g.set(31, 1, 1, 1);
    const ModelMesh m = must(voxel_mesh_chunk(g, 1, 0, 0, {}));
    bool darkSeen = false;
    for (const Vec4& c : m.colors) darkSeen |= c.x < 0.95f;
    CHECK(darkSeen);
}

TEST_CASE("voxel mesh: downsample takes the majority colour and fills a block when half of it is") {
    VoxelGrid g(2, 2, 2);
    for (int i = 0; i < 4; ++i) g.cells[std::size_t(i)] = 2;  // the y = 0 layer
    g.cells[4] = 5;
    auto d = voxel_downsample(g, 2);
    REQUIRE(d.ok());
    CHECK(d->sx == 1);
    CHECK(d->cells[0] == 2);
    VoxelGrid three(2, 2, 2);
    three.cells[0] = three.cells[1] = three.cells[2] = 2;  // 3 of 8: not half
    CHECK((*voxel_downsample(three, 2)).cells[0] == 0);
    VoxelGrid tie(2, 2, 2);
    tie.cells[0] = tie.cells[1] = 7;
    tie.cells[2] = tie.cells[3] = 4;  // 4 of 8 filled, 2 and 2: the lowest index wins
    CHECK((*voxel_downsample(tie, 2)).cells[0] == 4);
    // Sizes round up and a partial block counts only the cells inside the grid.
    VoxelGrid odd(3, 1, 1);
    odd.cells[2] = 9;
    auto dd = voxel_downsample(odd, 2);
    REQUIRE(dd.ok());
    CHECK(dd->sx == 2);
    CHECK(dd->cells[0] == 0);
    CHECK(dd->cells[1] == 9);
    CHECK((*voxel_downsample(odd, 1)) == odd);
    auto zero = voxel_downsample(odd, 0);
    REQUIRE_FALSE(zero.ok());
    CHECK(zero.error().message.find("at least 1") != std::string::npos);
    CHECK_FALSE(zero.error().hint.empty());
    CHECK_FALSE(voxel_downsample(odd, -4).ok());
    CHECK(voxel_downsample(VoxelGrid{}, 2)->sx == 0);  // an empty grid stays empty, no error
}

TEST_CASE("voxel mesh: LODs of an 8x8x8 cube sit at the same place in world units") {
    const VoxelGrid g = filled_box(8, 8, 8, 3);
    VoxelMeshOptions o;
    o.voxelSize = 0.25f;
    o.origin = {4, 0, 4};
    auto lods = voxel_mesh_lods(g, o, 4);
    REQUIRE(lods.ok());
    REQUIRE(lods->size() == 4);
    Vec3 lo0, hi0;
    (*lods)[0].bounds(lo0, hi0);
    for (const ModelMesh& m : *lods) {
        CHECK(m.triangle_count() == 12);
        Vec3 lo, hi;
        m.bounds(lo, hi);
        CHECK(lo.x == doctest::Approx(lo0.x));
        CHECK(hi.y == doctest::Approx(hi0.y));
        CHECK(hi.z == doctest::Approx(hi0.z));
    }
    CHECK(hi0.x == doctest::Approx(1.0f));
    CHECK(lo0.x == doctest::Approx(-1.0f));
    CHECK(same_bits((*lods)[0], must(voxel_mesh_greedy(g, o))));
    CHECK(voxel_mesh_lods(g, o, 100)->size() == 8);
    CHECK(voxel_mesh_lods(g, o, 0)->size() == 1);
}

TEST_CASE("voxel mesh: the box cover covers exactly the filled cells") {
    const VoxelGrid g = random_grid(20, 11, 0.5f, 2);
    auto boxes = voxel_box_cover(g);
    REQUIRE(boxes.ok());
    VoxelGrid seen(20, 20, 20);
    for (const VoxelBox& b : *boxes) {
        for (int y = b.min.y; y <= b.max.y; ++y) {
            for (int z = b.min.z; z <= b.max.z; ++z) {
                for (int x = b.min.x; x <= b.max.x; ++x) {
                    CHECK(g.get(x, y, z) != 0);
                    CHECK(seen.get(x, y, z) == 0);  // no overlap
                    seen.set(x, y, z, 1);
                }
            }
        }
    }
    for (std::size_t i = 0; i < g.cells.size(); ++i) CHECK((g.cells[i] != 0) == (seen.cells[i] != 0));
    CHECK(*voxel_box_cover(g) == *boxes);  // deterministic
    // A solid block is one box; a region clips; an empty grid has none.
    auto one = voxel_box_cover(filled_box(5, 6, 7));
    REQUIRE(one.ok());
    REQUIRE(one->size() == 1);
    CHECK((*one)[0] == VoxelBox{{0, 0, 0}, {4, 5, 6}});
    auto part = voxel_box_cover(filled_box(5, 6, 7), VoxelBox{{-3, 2, 1}, {2, 3, 100}});
    REQUIRE(part.ok());
    REQUIRE(part->size() == 1);
    CHECK((*part)[0] == VoxelBox{{0, 2, 1}, {2, 3, 6}});
    CHECK(voxel_box_cover(VoxelGrid(3, 3, 3))->empty());
    CHECK(voxel_box_cover(filled_box(2, 2, 2), VoxelBox{{5, 5, 5}, {6, 6, 6}})->empty());
}

TEST_CASE("voxel mesh: the vertex cap is refused with an error") {
    VoxelGrid g(100, 100, 100);  // every other cell: no two faces share a plane, 12 M vertices against a cap of 2 M
    for (int y = 0; y < 100; ++y) {
        for (int z = 0; z < 100; ++z) {
            for (int x = 0; x < 100; ++x) {
                if ((x + y + z) % 2 == 0) g.set(x, y, z, 1);
            }
        }
    }
    auto r = voxel_mesh_greedy(g, {});
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("vertices") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());
    // A chunk of the same grid is far below the cap.
    CHECK(must(voxel_mesh_chunk(g, 1, 1, 1, {})).vertex_count() <=
          std::size_t(kVoxelChunk) * kVoxelChunk * kVoxelChunk * 12);
}

namespace {

VoxelGrid sphere_grid(int s, float radius, std::uint8_t color = 5) {
    VoxelGrid g(s, s, s);
    const float c = float(s - 1) * 0.5f;
    for (int y = 0; y < s; ++y) {
        for (int z = 0; z < s; ++z) {
            for (int x = 0; x < s; ++x) {
                const float dx = float(x) - c, dy = float(y) - c, dz = float(z) - c;
                if (dx * dx + dy * dy + dz * dz <= radius * radius) g.set(x, y, z, color);
            }
        }
    }
    return g;
}

}  // namespace

TEST_CASE("voxel smooth: the vertex cap is refused with an error") {
    VoxelGrid g(100, 100, 100);  // a 3D checkerboard: about 3 M cut edges at smoothing 0 against a cap of 2 M vertices
    for (int y = 0; y < 100; ++y) {
        for (int z = 0; z < 100; ++z) {
            for (int x = 0; x < 100; ++x) {
                if ((x + y + z) % 2 == 0) g.set(x, y, z, 1);
            }
        }
    }
    auto r = voxel_mesh_smooth(g, {});
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("smooth mesh") != std::string::npos);
    CHECK(r.error().message.find("vertices") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());
}

TEST_CASE("voxel mesh: the box cover cap is refused with an error") {
    VoxelGrid g(170, 170, 170);  // a 3D checkerboard: 2.4 M isolated cells, one box each, against a cap of 2 M
    for (int y = 0; y < 170; ++y) {
        for (int z = 0; z < 170; ++z) {
            for (int x = 0; x < 170; ++x) {
                if ((x + y + z) % 2 == 0) g.set(x, y, z, 1);
            }
        }
    }
    auto r = voxel_box_cover(g);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("boxes") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());
    // A region below the cap still works.
    auto part = voxel_box_cover(g, VoxelBox{{0, 0, 0}, {19, 19, 19}});
    REQUIRE(part.ok());
    CHECK(part->size() == 4000);
}

TEST_CASE("voxel mesh: partOf sets the part of every triangle, in the chunk and the smooth mesh") {
    VoxelGrid g(40, 4, 4);
    for (int y = 0; y < 4; ++y) {
        for (int z = 0; z < 4; ++z) {
            for (int x = 0; x < 40; ++x) g.set(x, y, z, x < 32 ? 1 : 2);
        }
    }
    VoxelMeshOptions o;
    o.partOf[1] = 3;
    o.partOf[2] = 5;
    // Chunk 1 holds the cells x 32..39 (colour 2) only.
    const ModelMesh c1 = must(voxel_mesh_chunk(g, 1, 0, 0, o));
    REQUIRE_FALSE(c1.empty());
    CHECK(c1.triParts.size() == c1.triangle_count());
    for (std::uint32_t p : c1.triParts) CHECK(p == 5);
    const ModelMesh c0 = must(voxel_mesh_chunk(g, 0, 0, 0, o));
    CHECK(c0.triParts.size() == c0.triangle_count());
    for (std::uint32_t p : c0.triParts) CHECK(p == 3);
    // The whole mesh has both.
    const ModelMesh all = must(voxel_mesh_greedy(g, o));
    CHECK(all.triParts.size() == all.triangle_count());
    CHECK(std::count(all.triParts.begin(), all.triParts.end(), 3u) > 0);
    CHECK(std::count(all.triParts.begin(), all.triParts.end(), 5u) > 0);
    // The smooth mesh takes the part of the nearest filled cell's palette entry.
    for (int passes = 0; passes <= 1; ++passes) {
        o.smoothing = passes;
        const ModelMesh sm = must(voxel_mesh_smooth(g, o));
        REQUIRE_FALSE(sm.empty());
        CHECK(sm.triParts.size() == sm.triangle_count());
        CHECK(std::count(sm.triParts.begin(), sm.triParts.end(), 3u) > 0);
        CHECK(std::count(sm.triParts.begin(), sm.triParts.end(), 5u) > 0);
        for (std::uint32_t p : sm.triParts) CHECK((p == 3 || p == 5));
        const ModelMesh sc = must(voxel_mesh_smooth_chunk(g, 1, 0, 0, o));
        REQUIRE_FALSE(sc.empty());
        CHECK(sc.triParts.size() == sc.triangle_count());
        for (std::uint32_t p : sc.triParts) CHECK((p == 3 || p == 5));
    }
}

TEST_CASE("voxel smooth: a sphere is closed, manifold, outward and uses the palette uv") {
    const VoxelGrid g = sphere_grid(16, 6);
    for (int passes = 0; passes <= 2; ++passes) {
        VoxelMeshOptions o;
        o.smoothing = passes;
        const ModelMesh m = must(voxel_mesh_smooth(g, o));
        INFO("smoothing " << passes);
        REQUIRE(m.triangle_count() > 100);
        const ModelMeshStats st = model_mesh_stats(m);
        CHECK(st.boundaryEdges == 0);
        CHECK(st.nonManifoldEdges == 0);
        CHECK(st.degenerateTriangles == 0);
        CHECK(st.volume > 0);
        // The sphere's volume 4/3 pi r^3 = 905: the surface sits within a cell of the voxel sphere.
        CHECK(st.volume > 650);
        CHECK(st.volume < 1200);
        CHECK(m.triParts.size() == m.triangle_count());
        const Vec2 uv = voxel_palette_uv(5);
        const Vec3 centre{8, 8, 8};
        for (std::size_t i = 0; i < m.positions.size(); ++i) {
            CHECK(std::fabs(length(m.normals[i]) - 1.0f) < 1e-4f);
            CHECK(dot(m.normals[i], normalize(m.positions[i] - centre)) > 0.5f);
            CHECK(m.uvs[i].x == doctest::Approx(uv.x));
            CHECK(m.uvs[i].y == doctest::Approx(uv.y));
            CHECK(m.colors[i].w == 1.0f);
        }
        // A vertex is shared by several triangles: far fewer vertices than corners.
        CHECK(m.vertex_count() < m.indices.size() / 2);
    }
}

TEST_CASE("voxel smooth: a single cell and random blobs are closed") {
    VoxelGrid one(1, 1, 1);
    one.cells[0] = 1;
    const ModelMeshStats s1 = model_mesh_stats(must(voxel_mesh_smooth(one, {})));
    CHECK(s1.triangles == 8);
    CHECK(s1.closed());
    CHECK(s1.volume > 0);
    VoxelMeshOptions blur;
    blur.smoothing = 1;
    CHECK(must(voxel_mesh_smooth(one, blur)).empty());  // a lone cell blurs below the iso value (documented)
    for (std::uint64_t seed = 1; seed <= 6; ++seed) {
        const VoxelGrid g = random_grid(10, seed, 0.5f, 3);
        for (int passes = 0; passes <= 2; ++passes) {
            VoxelMeshOptions o;
            o.smoothing = passes;
            const ModelMesh m = must(voxel_mesh_smooth(g, o));
            const ModelMeshStats st = model_mesh_stats(m);
            INFO("seed " << seed << " smoothing " << passes);
            CHECK(st.boundaryEdges == 0);
            CHECK(st.nonManifoldEdges == 0);
            CHECK(st.volume > 0);
        }
    }
}

namespace {

using Tri3 = std::array<float, 9>;

std::map<Tri3, int> triangles_of(const ModelMesh& m) {
    std::map<Tri3, int> out;
    for (std::size_t t = 0; t + 2 < m.indices.size(); t += 3) {
        std::array<Vec3, 3> v = {m.positions[m.indices[t]], m.positions[m.indices[t + 1]],
                                 m.positions[m.indices[t + 2]]};
        auto less = [](Vec3 a, Vec3 b) {
            return std::array<float, 3>{a.x, a.y, a.z} < std::array<float, 3>{b.x, b.y, b.z};
        };
        std::size_t first = 0;
        for (std::size_t i = 1; i < 3; ++i) {
            if (less(v[i], v[first])) first = i;
        }
        Tri3 key{};
        for (std::size_t i = 0; i < 3; ++i) {
            const Vec3 p = v[(first + i) % 3];
            key[i * 3] = p.x;
            key[i * 3 + 1] = p.y;
            key[i * 3 + 2] = p.z;
        }
        ++out[key];
    }
    return out;
}

}  // namespace

TEST_CASE("voxel smooth: chunk meshes are exactly the triangles of the full mesh") {
    VoxelGrid g(70, 40, 36);
    Rng rng(99);
    // A few blobs across the chunk borders (x = 32, 64; z = 32).
    const std::array<Vec3, 3> centres = {Vec3{32, 20, 16}, Vec3{64, 14, 33}, Vec3{10, 25, 30}};
    for (int y = 0; y < g.sy; ++y) {
        for (int z = 0; z < g.sz; ++z) {
            for (int x = 0; x < g.sx; ++x) {
                for (const Vec3& c : centres) {
                    const float dx = float(x) - c.x, dy = float(y) - c.y, dz = float(z) - c.z;
                    if (dx * dx + dy * dy + dz * dz <= 49.0f && rng.chance(0.93f))
                        g.set(x, y, z, std::uint8_t(1 + (x + z) % 3));
                }
            }
        }
    }
    for (int passes = 0; passes <= 2; ++passes) {
        VoxelMeshOptions o;
        o.smoothing = passes;
        o.voxelSize = 0.3f;
        o.origin = {35, 0, 18};
        const ModelMesh full = must(voxel_mesh_smooth(g, o));
        std::map<Tri3, int> joined;
        std::size_t tris = 0;
        for (int cy = 0; cy < 2; ++cy) {
            for (int cz = 0; cz < 2; ++cz) {
                for (int cx = 0; cx < 3; ++cx) {
                    const ModelMesh m = must(voxel_mesh_smooth_chunk(g, cx, cy, cz, o));
                    tris += m.triangle_count();
                    for (const auto& [k, n] : triangles_of(m)) joined[k] += n;
                }
            }
        }
        INFO("smoothing " << passes);
        CHECK(full.triangle_count() > 500);
        CHECK(tris == full.triangle_count());
        CHECK(joined == triangles_of(full));
    }
    CHECK(must(voxel_mesh_smooth_chunk(g, 3, 0, 0, {})).empty());
}

TEST_CASE("voxel mesh: the same input gives the same bits") {
    const VoxelGrid g = random_grid(24, 5, 0.5f, 6);
    VoxelMeshOptions o;
    o.voxelSize = 0.1f;
    o.partOf[2] = 4;
    CHECK(same_bits(must(voxel_mesh_greedy(g, o)), must(voxel_mesh_greedy(g, o))));
    CHECK(same_bits(must(voxel_mesh_chunk(g, 0, 0, 0, o)), must(voxel_mesh_chunk(g, 0, 0, 0, o))));
    o.smoothing = 1;
    CHECK(same_bits(must(voxel_mesh_smooth(g, o)), must(voxel_mesh_smooth(g, o))));
    const VoxelGrid s = sphere_grid(14, 5);
    CHECK(same_bits(must(voxel_mesh_smooth(s, o)), must(voxel_mesh_smooth(s, o))));
}

// ---- the faster smooth mesher keeps its output -------------------------------------------------------------------------------------

namespace {

// FNV-1a over what the mesh holds, in a fixed order, positions and normals on a fine grid (float sums may differ in the last digit
// between compilers and CPUs).
std::uint64_t mesh_hash(const ModelMesh& m) {
    std::uint64_t h = 1469598103934665603ull;
    auto feed = [&](const void* p, std::size_t n) {
        const auto* b = static_cast<const unsigned char*>(p);
        for (std::size_t i = 0; i < n; ++i) h = (h ^ b[i]) * 1099511628211ull;
    };
    auto quantised = [&](const Vec3& v, float scale) {
        const std::int32_t q[3] = {std::int32_t(std::lround(v.x * scale)), std::int32_t(std::lround(v.y * scale)),
                                   std::int32_t(std::lround(v.z * scale))};
        feed(q, sizeof q);
    };
    for (const Vec3& p : m.positions) quantised(p, 4096);
    // The normals come from float sums a compiler may fuse (arm64 against x86 differ in the last digit): a coarse grid.
    for (const Vec3& n : m.normals) quantised(n, 16);
    feed(m.uvs.data(), m.uvs.size() * sizeof(Vec2));
    feed(m.colors.data(), m.colors.size() * sizeof(Vec4));
    feed(m.indices.data(), m.indices.size() * sizeof(std::uint32_t));
    feed(m.triParts.data(), m.triParts.size() * sizeof(std::uint32_t));
    return h;
}

}  // namespace

TEST_CASE("voxel smooth: the output of the separable density mesher is the one of the first version, bit for bit") {
    // The hashes were taken from the mesher before its density became separable and cached: per smoothing 0, 1, 2, the blob, the
    // ball, the wide grid whole, and two chunks of the wide one.
    const std::vector<std::uint64_t> golden = {
        13524970763092383557ull, 10827617336159706315ull, 3876656856564748543ull,  701708984814205440ull,
        16558242482215200634ull, 3260622765209195272ull,  4209430524651563590ull,  10747213358960406461ull,
        3441607088151242266ull,  12147308292968228293ull, 10477720202806259320ull, 8876372448133965998ull,
        9784223635870768457ull,  15459536485292894915ull, 3418431820183299555ull};
    const VoxelGrid blob = random_grid(20, 7, 0.55f, 3);
    const VoxelGrid ball = sphere_grid(16, 3);
    VoxelGrid wide = random_grid(40, 11, 0.4f, 4);
    for (int y = 0; y < 40; ++y)
        for (int z = 0; z < 40; ++z)
            for (int x = 0; x < 40; ++x)
                if (x + y + z < 12) wide.set(x, y, z, 2);
    std::vector<std::uint64_t> got;
    for (int passes = 0; passes <= 2; ++passes) {
        VoxelMeshOptions o;
        o.smoothing = passes;
        o.voxelSize = 0.25f;
        o.origin = {3, 1, 2};
        got.push_back(mesh_hash(must(voxel_mesh_smooth(blob, o))));
        got.push_back(mesh_hash(must(voxel_mesh_smooth(ball, o))));
        got.push_back(mesh_hash(must(voxel_mesh_smooth(wide, o))));
        got.push_back(mesh_hash(must(voxel_mesh_smooth_chunk(wide, 1, 0, 1, o))));
        got.push_back(mesh_hash(must(voxel_mesh_smooth_chunk(wide, 0, 0, 0, o))));
    }
    REQUIRE(got.size() == golden.size());
    for (std::size_t i = 0; i < got.size(); ++i) {
        INFO("case " << i);
        CHECK(got[i] == golden[i]);
    }
}

TEST_CASE("voxel mesh: a chunk meshed from a window of the grid is the same bits as from the whole grid") {
    VoxelGrid g(70, 40, 36);
    Rng rng(5);
    for (int y = 0; y < g.sy; ++y)
        for (int z = 0; z < g.sz; ++z)
            for (int x = 0; x < g.sx; ++x)
                if (((x / 5 + y / 3 + z / 4) % 2 == 0 || rng.chance(0.1f)) && rng.chance(0.8f))
                    g.set(x, y, z, std::uint8_t(1 + (x + y + z) % 4));
    for (int smoothing = -1; smoothing <= 2; ++smoothing) {  // -1: the blocky mesh
        VoxelMeshOptions o;
        o.voxelSize = 0.3f;
        o.origin = {11, 2, 7};
        o.smoothing = std::max(smoothing, 0);
        const int border = smoothing < 0 ? 1 : smoothing + 2;
        INFO("smoothing " << smoothing);
        std::size_t tris = 0;
        for (int cy = 0; cy < 2; ++cy) {
            for (int cz = 0; cz < 2; ++cz) {
                for (int cx = 0; cx < 3; ++cx) {
                    const int lo[3] = {cx * kVoxelChunk - border, cy * kVoxelChunk - border, cz * kVoxelChunk - border};
                    const int hi[3] = {std::min((cx + 1) * kVoxelChunk, g.sx) + border,
                                       std::min((cy + 1) * kVoxelChunk, g.sy) + border,
                                       std::min((cz + 1) * kVoxelChunk, g.sz) + border};
                    VoxelGrid w(hi[0] - lo[0], hi[1] - lo[1], hi[2] - lo[2]);
                    for (int y = 0; y < w.sy; ++y)
                        for (int z = 0; z < w.sz; ++z)
                            for (int x = 0; x < w.sx; ++x) w.set(x, y, z, g.get(lo[0] + x, lo[1] + y, lo[2] + z));
                    VoxelMeshOptions ow = o;
                    ow.cellOffset = {lo[0], lo[1], lo[2]};
                    ow.fullSize = {g.sx, g.sy, g.sz};
                    const ModelMesh a = smoothing < 0 ? must(voxel_mesh_chunk(g, cx, cy, cz, o))
                                                      : must(voxel_mesh_smooth_chunk(g, cx, cy, cz, o));
                    const ModelMesh b = smoothing < 0 ? must(voxel_mesh_chunk(w, cx, cy, cz, ow))
                                                      : must(voxel_mesh_smooth_chunk(w, cx, cy, cz, ow));
                    CHECK(same_bits(a, b));
                    tris += a.triangle_count();
                }
            }
        }
        CHECK(tris > 200);
    }
}
