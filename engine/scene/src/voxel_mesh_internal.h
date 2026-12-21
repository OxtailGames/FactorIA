// What voxel_mesh.cpp and voxel_smooth.cpp share (voxel_mesh.h is the public side).
#pragma once

#include <cmath>
#include <optional>
#include <string>

#include "fa/scene/voxel_mesh.h"

namespace fa::voxel_mesh_detail {

// Nothing when the options are usable, else the error.
inline std::optional<Error> check_options(const VoxelMeshOptions& o) {
    if (!(o.voxelSize > 0) || !std::isfinite(o.voxelSize)) {
        return make_error("voxelSize is " + std::to_string(o.voxelSize) + ", it must be a finite number above 0",
                          "Pass the size of one cell in world units, for example 0.1.");
    }
    if (!std::isfinite(o.origin.x) || !std::isfinite(o.origin.y) || !std::isfinite(o.origin.z)) {
        return make_error("the origin is not finite", "The origin is a cell coordinate such as (8, 0, 8).");
    }
    if (!std::isfinite(o.aoStrength)) {
        return make_error("aoStrength is " + std::to_string(o.aoStrength) + ", it must be a finite number",
                          "Pass 0 (no ambient occlusion shading) to 1 (the full table); other values are clamped.");
    }
    return std::nullopt;
}

inline Error over_cap_error(const char* what) {
    return make_error(std::string("the ") + what + " would pass " + std::to_string(kVoxelMeshMaxVertices) +
                          " vertices, more than a voxel mesh may hold",
                      "Mesh a smaller part with voxel_mesh_chunk, use a coarser level of detail (voxel_mesh_lods), or "
                      "make the model out of fewer, larger shapes.");
}

// World position of the grid point (x, y, z) given in cells (a corner of a cell, or a cell centre + 0.5).
inline Vec3 world_pos(const VoxelMeshOptions& o, float x, float y, float z) {
    return {(x - o.origin.x) * o.voxelSize, (y - o.origin.y) * o.voxelSize, (z - o.origin.z) * o.voxelSize};
}

}  // namespace fa::voxel_mesh_detail
