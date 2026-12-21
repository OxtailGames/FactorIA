// Voxel meshing (M107): turns a VoxelGrid (voxel_grid.h) into triangles, and into the boxes a collider is made of. Pure and
// GPU-free: the output depends only on the inputs (every loop walks cells in the grid's ORDER, no clock, no random numbers,
// no hash-map iteration), so a baked model and a runtime volume mesh the same grid to the same bits WITH THE SAME BINARY ON THE SAME PLATFORM (the
// float arithmetic of positions and normals can differ in the last bit between compilers and CPUs, e.g. fused multiply-add on arm64; the
// topology, the indices and the integer density never do).
//
// CONVENTIONS are model_kernel.h's: positions in world units = (cell - options.origin) * options.voxelSize, +Y up, triangles
// counter-clockwise seen from outside, unit normals, one `triParts` entry per triangle.
//
// THE PALETTE TEXTURE. Every mesh made here is drawn with a 16 x 16 texel palette texture: entry i (the cell value, 1..255) is
// the texel (i % 16, i / 16), column i % 16 and row i / 16 counted from the top-left of the image (glTF uv (0, 0) is the
// top-left, v grows downwards). Every vertex of a face carries the uv of the CENTRE of its entry's texel,
// ((i % 16 + 0.5) / 16, (i / 16 + 0.5) / 16), so a texture sampled with nearest or linear filtering gives exactly the palette
// colour. The bake writes the texture (voxel_palette_uv() is the one place the scheme lives).
//
// THE BLOCKY MESH (voxel_mesh_greedy, voxel_mesh_chunk). A face of a filled cell is drawn when the cell on its other side is
// empty (or outside the grid: the mesh is closed). Faces of the same direction merge into one quad per rectangle when their
// palette index, their part and the ambient-occlusion value of each of their 4 corners are equal. Vertices are not shared
// (flat normals): 4 per quad, 2 triangles.
//
// Ambient occlusion is baked per corner with the classic rule: at each corner of a face look at the 3 cells of the air layer
// that touch it (side 1, side 2, corner): ao = 0 when both sides are solid, else 3 - (side1 + side2 + corner), so 3 = open and
// 0 = a deep crease. The vertex colour is (f, f, f, 1) with f = 1 - aoStrength * (1 - {0.4, 0.6, 0.8, 1.0}[ao]), and the quad's
// diagonal runs through the corner pair whose ao sum is smaller (the first diagonal on a tie), so the interpolation does not
// show a stripe along the wrong diagonal. With ambientOcclusion off every colour is white and only palette and part decide the merge.
//
// THE SMOOTH MESH (voxel_mesh_smooth, voxel_mesh_smooth_chunk, voxel_smooth.cpp). Marching cubes over a density made from
// the occupancy: one sample per cell (at the cell centre), 1 for a filled cell and 0 for an empty one, then `smoothing` (0..2)
// passes of a 3 x 3 x 3 box average (an integer convolution, so no float is ever compared); the surface is where the density
// crosses 1/2. The grid is padded with empty cells, so the surface is closed. A feature thinner than two cells shrinks or
// disappears when smoothing > 0 (the blur spreads it below 1/2). Vertices are shared between triangles, the normal comes from
// the density gradient, the uv is the texel centre of the nearest filled cell's palette entry (by integer distance from the
// sample inside the edge, ties by the walk order) and the vertex colour is white (a smooth mesh bakes no ambient occlusion).
// A triangle's part is partOf[] of its first vertex. The 256-case triangulation table is generated once from the cube's face
// rule (corners inside a face are never joined across its diagonal), so two cubes always agree on their shared face.
//
// CHUNKS. voxel_mesh_chunk and voxel_mesh_smooth_chunk mesh the part of the grid that chunk (cx, cy, cz) owns (cells
// [cx * kVoxelChunk, (cx + 1) * kVoxelChunk) per axis) but read the grid across its border: the faces of two neighbouring chunk
// meshes are exactly the faces of the full mesh, none missing and none twice, and the smooth chunks' border vertices are the same
// points (their normals too). A full-grid mesh and the union of its chunks cover the same faces (the quads may be cut
// differently: a merge never crosses a chunk border).
//
// CAPS. A mesh with more than kVoxelMeshMaxVertices vertices is refused (an error with a hint) before the vertex that would pass
// the cap is stored, so a refused call allocates at most the cap. A chunk of kVoxelChunk^3 cells never reaches it.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <optional>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/model_kernel.h"
#include "fa/scene/voxel_grid.h"

namespace fa {

// Most vertices one voxel mesh may hold (about 100 MB of vertex data).
constexpr std::size_t kVoxelMeshMaxVertices = 2'000'000;
// Most boxes voxel_box_cover returns.
constexpr std::size_t kVoxelBoxCoverMaxBoxes = 2'000'000;
// Side of the palette texture in texels (16 x 16 = 256 entries).
constexpr int kVoxelPaletteTexels = 16;

// The uv of the centre of palette entry `index`'s texel (see "THE PALETTE TEXTURE").
Vec2 voxel_palette_uv(std::uint8_t index);

struct VoxelMeshOptions {
    // World units per cell side (> 0).
    float voxelSize = 1;
    // Cell coordinates subtracted from every position before scaling: the document's pivot. Cell (x, y, z)'s minimum corner
    // is at (x - origin.x) * voxelSize.
    Vec3 origin{0, 0, 0};
    // Bake ambient occlusion into the vertex colours of the blocky mesh (default on).
    bool ambientOcclusion = true;
    // How dark the deepest crease is, 0 (none) .. 1 (the full table); clamped.
    float aoStrength = 1;
    // Palette index -> `triParts` value of the triangles drawn with it. The bake maps materials to parts here.
    std::array<std::uint8_t, 256> partOf{};
    // Smooth mesh only: passes of the 3 x 3 x 3 box average over the occupancy, 0..2 (clamped).
    int smoothing = 0;
    // A window of a larger grid. voxel_mesh_chunk and voxel_mesh_smooth_chunk take `grid` as the cells [cellOffset, cellOffset +
    // grid size) of a grid `fullSize` cells wide (a zero or negative fullSize component means the passed grid's own size), and
    // cx, cy, cz stay the chunk numbers of the full grid. The result is bit for bit the one meshing the full grid gives, as long
    // as the window holds every cell the chunk reads: the chunk's cells plus 1 on every side for the blocky mesh, plus
    // smoothing + 2 on every side for the smooth one (cells outside the full grid are air and need not be in the window).
    // Both fields are ignored by the functions meshing a whole grid.
    VoxelCoord cellOffset{0, 0, 0};
    VoxelCoord fullSize{0, 0, 0};
    // Cells per chunk side for voxel_mesh_chunk and voxel_mesh_smooth_chunk: 0 = kVoxelChunk (32). The chunks of a grid made by
    // voxel_downsample(grid, f) that cover the same space as the 32-cell chunks of the original are 32 / f cells wide.
    int chunkCells = 0;
};

// The whole grid as a blocky mesh. An empty or all-air grid gives an empty mesh. Errors: voxelSize not above 0 (finite), aoStrength or the origin not finite, or
// more than kVoxelMeshMaxVertices vertices.
Result<ModelMesh> voxel_mesh_greedy(const VoxelGrid& grid, const VoxelMeshOptions& options);

// The blocky mesh of the cells of one chunk (see "CHUNKS"). A chunk outside the grid gives an empty mesh.
Result<ModelMesh> voxel_mesh_chunk(const VoxelGrid& grid, int cx, int cy, int cz, const VoxelMeshOptions& options);

// The grid with every `factor` x `factor` x `factor` block of cells made one cell (sizes round up). A block is filled when at
// least half of its cells that lie inside the grid are filled; its colour is the most frequent palette index among its filled
// cells, a tie going to the lowest index. factor 1 copies the grid. Errors: factor below 1, or a result that is not a valid grid.
Result<VoxelGrid> voxel_downsample(const VoxelGrid& grid, int factor);

// `levels` blocky meshes (clamped to 1..8): LOD n is the grid downsampled n times by 2 (each LOD from the previous one, so
// a block's "half filled" rule applies at every step, not once over a 2^n block) and meshed with voxelSize * 2^n and the origin
// divided by 2^n, so every LOD sits at the same place in world units. LOD 0 is voxel_mesh_greedy(grid, options).
Result<std::vector<ModelMesh>> voxel_mesh_lods(const VoxelGrid& grid, const VoxelMeshOptions& options, int levels);

// The smooth mesh of the whole grid (see "THE SMOOTH MESH"). Same errors as voxel_mesh_greedy.
Result<ModelMesh> voxel_mesh_smooth(const VoxelGrid& grid, const VoxelMeshOptions& options);

// The smooth mesh of the triangles one chunk owns: the cubes whose lowest sample lies in the chunk, the first chunk of an axis also
// owning the padding below the grid and the last one the padding above it. A chunk outside the grid gives an empty mesh.
Result<ModelMesh> voxel_mesh_smooth_chunk(const VoxelGrid& grid, int cx, int cy, int cz,
                                          const VoxelMeshOptions& options);

// An axis-aligned block of cells, both corners inclusive.
struct VoxelBox {
    VoxelCoord min;
    VoxelCoord max;
    friend bool operator==(const VoxelBox&, const VoxelBox&) = default;
};

// Boxes that cover exactly the filled cells of the grid (or of `region`, clipped to the grid): no overlaps, no empty cell. Greedy
// and deterministic: the first uncovered filled cell in the grid's ORDER starts a box that grows along X, then Z, then Y while
// the whole new row or slab is filled and uncovered. What a collider is made of. Errors: more than kVoxelBoxCoverMaxBoxes boxes.
Result<std::vector<VoxelBox>> voxel_box_cover(const VoxelGrid& grid,
                                              const std::optional<VoxelBox>& region = std::nullopt);

}  // namespace fa
