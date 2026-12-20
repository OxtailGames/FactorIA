// Voxelise a 3D model with its colours (M107): triangles in, a VoxelGrid and a VoxelPalette (voxel_grid.h) out. Pure CPU code: no
// GPU, no files (the caller loads the mesh and decodes the textures), the same output on every run and every machine.
//
// SURFACE. A cell is filled when a triangle meets its box (exact separating-axis test; a triangle that only touches the box counts).
// The colour of a cell is the colour of the surface point nearest to its centre among the triangles that meet it (a tie goes to the
// lower triangle): barycentric blend of the vertex colours (when the mesh has them) x the material's colour factor x the base texture
// sampled at the blended uv (nearest texel, uv wrap = repeat, v = 0 is the TOP row of the image, as in glTF). The three colour
// sources are multiplied as stored, no colour-space conversion. Alpha is ignored: every palette entry is opaque. A triangle with no
// area is skipped.
//
// SOLID. With `solid` the inside is filled too: the OUTSIDE is flooded (6-connected) from the empty cells of the grid's border, and
// every cell the flood does not reach is inside. A mesh that is not closed (a gap wider than a cell) leaks: the flood enters and
// the inside stays empty there. An inside cell takes the colour of the nearest surface cell (breadth-first from the surface, in
// cell ORDER, neighbours -x +x -y +y -z +z).
//
// PALETTE. Without a fixed palette the cell colours are reduced by median cut (box with the widest channel range split at the
// weighted median, ties by lowest box, channel r g b, colour value) to at most `maxColors` entries numbered from 1; a model with
// fewer distinct colours keeps them exactly. Entries that are not used and entry 0 have alpha 0 (voxel_palette_nearest skips them).
// Every cell then takes the nearest entry. With a fixed palette the cells map straight into it.
//
// PLACEMENT. Cell (x, y, z) covers [origin + (x, y, z) * voxelSize, origin + (x + 1, y + 1, z + 1) * voxelSize] in the model's
// units; `origin` is the minimum corner of the model's bounding box.
//
// CAPS (work counts, never time). At most kVoxelizeMaxTriangles triangles; the grid must pass voxel_grid_size_ok(); the sum over
// the triangles of the cells of their bounding boxes (the cells tested) is at most kVoxelizeMaxWork. All are checked before the
// grid is allocated, with an error that says what to change. The code uses no threads.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/voxel_grid.h"

namespace fa {

constexpr std::size_t kVoxelizeMaxTriangles = std::size_t{1} << 22;
// (One test is about 50-100 ns, so the cap is some 15-30 s of one core in the worst case; a normal model is far below it.)
constexpr std::size_t kVoxelizeMaxWork = std::size_t{1} << 28;

// What a triangle is made of: a colour factor and an optional decoded base colour texture.
struct VoxelizeMaterial {
    Color color{1, 1, 1, 1};
    std::shared_ptr<const Image> texture;  // null = none
};

struct VoxelizeTriangle {
    std::array<Vec3, 3> p;
    std::array<Vec2, 3> uv{};
    std::array<std::array<float, 3>, 3> color{{{1, 1, 1}, {1, 1, 1}, {1, 1, 1}}};  // per-vertex rgb (1 = none)
    std::uint32_t material = 0;  // index into VoxelizeInput::materials
};

struct VoxelizeInput {
    std::vector<VoxelizeTriangle> triangles;
    std::vector<VoxelizeMaterial> materials;  // at least one when there are triangles
};

struct VoxelizeOptions {
    // Exactly one of the two: cells along the model's LONGEST bounding-box side (1..kVoxelMaxSide), or the size of one cell in the
    // model's units (> 0). Both or neither is an error naming "/resolution" and "/voxelSize".
    std::optional<int> resolution;
    std::optional<float> voxelSize;
    bool solid = true;                    // fill the inside; false = the surface shell only
    int maxColors = 255;                  // 1..255 palette entries (ignored with `palette`)
    std::optional<VoxelPalette> palette;  // map into this palette instead of building one
};

struct VoxelizeStats {
    std::size_t triangles = 0;    // triangles read
    std::size_t filledCells = 0;  // cells of the grid that are filled
    int colorsUsed = 0;           // distinct palette entries the cells use
};

struct VoxelizeResult {
    VoxelGrid grid;
    VoxelPalette palette;
    float voxelSize = 0;
    Vec3 origin{};
    VoxelizeStats stats;
};

// The project-relative texture paths the materials of `mesh` name (each once, in order of first use): the caller decodes them and
// passes them to voxelize_input_from_mesh.
std::vector<std::string> voxelize_texture_paths(const MeshData& mesh);

// Triangles of every submesh of `mesh` (indices outside every submesh are not drawn, so they are not read). `textures` maps a
// MeshMaterial::texture path to its decoded image; a path that is missing from the map is a colour-only material. An index
// beyond the vertices is an error.
Result<VoxelizeInput>
voxelize_input_from_mesh(const MeshData& mesh,
                         const std::map<std::string, std::shared_ptr<const Image>>& textures = {});

Result<VoxelizeResult> voxelize(const VoxelizeInput& input, const VoxelizeOptions& options);

}  // namespace fa
