// The voxel grid (M107): one dense block of palette indices, the data every voxel feature shares. The `*.voxel.json`
// document (voxel_doc.h) stores its layers and frames as grids, the edit kernel (voxel_ops.h) changes them, the mesher
// (voxel_mesh.h) turns them into triangles, the `VoxelVolume` component keeps one for the game to dig into, and
// `assets.bake_stack` cuts one into the slices of a `SpriteStack`.
//
// CELLS. A cell holds a palette index: 0 = empty, 1..255 = the colour `palette[index]` of the document (VoxelPalette).
//
// AXES. +X right, +Y up, +Z towards the viewer (glTF, right-handed). Cell (x, y, z) fills the box [x, x+1] x [y, y+1] x
// [z, z+1] in grid units; a document or component scales it by its voxel size.
//
// ORDER. index = x + sx * (z + sz * y): one Y slice (a horizontal layer) is one contiguous run of sx * sz cells, so a
// slice view, a heightmap and the slices of a sprite stack read memory in order. Every loop that must be deterministic
// walks cells in this order.
//
// LIMITS. A side is at most kVoxelMaxSide cells and a grid at most kVoxelMaxCells cells (the cap of a typed array field,
// so a `VoxelVolume` can hold any grid a document holds). Check with voxel_grid_size_ok() BEFORE allocating.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <vector>

namespace fa {

// Largest side of a grid, in cells.
constexpr int kVoxelMaxSide = 1024;
// Most cells one grid may hold (16 Mi, the cap of an ArrayU8 field).
constexpr std::size_t kVoxelMaxCells = std::size_t{1} << 24;
// Side of the cubic chunks a document stores and a VoxelVolume meshes again when it changes.
constexpr int kVoxelChunk = 32;

// One palette colour, 8 bits per channel, not premultiplied. Index 0 of a palette is never drawn (empty cells).
struct VoxelColor {
    std::uint8_t r = 0;
    std::uint8_t g = 0;
    std::uint8_t b = 0;
    std::uint8_t a = 255;
    friend bool operator==(const VoxelColor&, const VoxelColor&) = default;
};

using VoxelPalette = std::array<VoxelColor, 256>;

struct VoxelCoord {
    int x = 0;
    int y = 0;
    int z = 0;
    friend bool operator==(const VoxelCoord&, const VoxelCoord&) = default;
};

// One changed cell: what an edit returns so a command can build its undo (`before`) and a volume can mark the chunk dirty.
struct VoxelChange {
    VoxelCoord at;
    std::uint8_t before = 0;
    std::uint8_t after = 0;
};

// True when a grid of sx x sy x sz cells is allowed (every side 1..kVoxelMaxSide, product <= kVoxelMaxCells).
inline bool voxel_grid_size_ok(int sx, int sy, int sz) {
    if (sx < 1 || sy < 1 || sz < 1 || sx > kVoxelMaxSide || sy > kVoxelMaxSide || sz > kVoxelMaxSide) return false;
    return std::size_t(sx) * std::size_t(sy) * std::size_t(sz) <= kVoxelMaxCells;
}

struct VoxelGrid {
    int sx = 0;
    int sy = 0;
    int sz = 0;
    std::vector<std::uint8_t> cells;  // sx * sy * sz palette indices in ORDER (header), 0 = empty

    VoxelGrid() = default;
    // An empty grid of the given size. The caller checks voxel_grid_size_ok() first.
    VoxelGrid(int x, int y, int z) : sx(x), sy(y), sz(z), cells(std::size_t(x) * std::size_t(y) * std::size_t(z), 0) {}

    bool in_bounds(int x, int y, int z) const { return x >= 0 && y >= 0 && z >= 0 && x < sx && y < sy && z < sz; }
    std::size_t index(int x, int y, int z) const {
        return std::size_t(x) + std::size_t(sx) * (std::size_t(z) + std::size_t(sz) * std::size_t(y));
    }
    // The cell, or 0 (empty) outside the grid: meshers and rays read one cell past the border without checks.
    std::uint8_t get(int x, int y, int z) const { return in_bounds(x, y, z) ? cells[index(x, y, z)] : 0; }
    // Writes a cell; a cell outside the grid is ignored. Returns true when the value changed.
    bool set(int x, int y, int z, std::uint8_t v) {
        if (!in_bounds(x, y, z)) return false;
        std::uint8_t& c = cells[index(x, y, z)];
        if (c == v) return false;
        c = v;
        return true;
    }
    std::size_t filled() const {
        std::size_t n = 0;
        for (std::uint8_t c : cells) n += c != 0;
        return n;
    }
    friend bool operator==(const VoxelGrid&, const VoxelGrid&) = default;
};

}  // namespace fa
