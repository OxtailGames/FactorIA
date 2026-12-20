// The chunks of VoxelVolume components in the 3D scene (M107.3e): what RenderScene keeps between frames for each volume, so a frame
// that changed nothing builds no mesh renderer and uploads nothing. The meshes themselves live in Assets (voxel_put, voxel_mesh); here is
// the MeshRenderer each chunk is drawn with. docs/rendering "Voxel volumes".
#pragma once

#include <cstdint>
#include <memory>
#include <vector>

#include "fa/scene/components.h"

namespace fa::render {

// The pieces one chunk is drawn with: the opaque triangles and, when the palette has transparent entries, the blended ones (a blended
// mesh is sorted and drawn as a whole, so it is a mesh of its own). A null piece = nothing of that kind in the chunk.
struct VoxelChunkPieces {
    std::uint32_t version = 0;  // VoxelChunkMesh::version these were made from
    std::unique_ptr<MeshRenderer> opaque, blended;
};

// A whole-world build frees what it did not find only for the world it builds (two worlds one Renderer draws alternately, the editor's edit
// world and a preview, do not free each other's chunks); what a world that is no longer drawn left behind is freed once this many
// whole-world builds (of any world) went by without finding it. Counts builds, not time.
inline constexpr std::uint64_t kVoxelForeignGraceBuilds = 600;

// One entity's volume as the scene last saw it.
struct VoxelEntityCache {
    std::uint64_t volumeId = 0;  // VoxelVolumeInfo::id
    std::uint32_t epoch = 0;     // VoxelVolumeInfo::epoch: another one starts every chunk again
    std::uint64_t sig = 0;       // what the renderers were made with (lodDistances, castShadows)
    std::uint64_t seen = 0;      // the whole-world build that last found the entity
    std::vector<VoxelChunkPieces> chunks;
};

}  // namespace fa::render
