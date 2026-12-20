// The automatic collider of a VoxelVolume with `collision` on (M107.3e): the box cover of each chunk (voxel_volume_chunks, the boxes
// voxel_box_cover found) becomes triangles of one static mesh collider of the entity, in the volume's local space.
//
// What is made again after an edit: only the chunks whose VoxelChunkMesh::version changed get their triangles written again (12 per
// box). The shape the solver queries is ONE triangle BVH per volume, and that is built again from all the chunks' triangles whenever any
// chunk changed (make_shape_data has no partial update): the cost of a dig is the triangles of the whole volume, not of the chunk.
// A bounded cost (kVoxelBoxCoverMaxBoxes per chunk) and not per frame, only per edit; docs/design/ARCHITECTURE_*.md "Physics".
#include <algorithm>
#include <format>

#include "fa/scene/voxel_volume.h"
#include "physics_internal.h"

namespace fa::detail {

namespace {

// The 12 triangles of the box [lo, hi] (outward winding), appended to a chunk's lists.
void add_box(VoxelChunkTris& out, Vec3 lo, Vec3 hi) {
    const std::uint32_t base = std::uint32_t(out.positions.size());
    for (int i = 0; i < 8; ++i)
        out.positions.push_back({(i & 1) ? hi.x : lo.x, (i & 2) ? hi.y : lo.y, (i & 4) ? hi.z : lo.z});
    // corners: bit 0 = x, bit 1 = y, bit 2 = z
    static constexpr std::uint32_t kTris[12][3] = {
        {0, 4, 6}, {0, 6, 2},  // -x
        {1, 3, 7}, {1, 7, 5},  // +x
        {0, 1, 5}, {0, 5, 4},  // -y
        {2, 6, 7}, {2, 7, 3},  // +y
        {0, 2, 3}, {0, 3, 1},  // -z
        {4, 5, 7}, {4, 7, 6},  // +z
    };
    for (const auto& t : kTris)
        for (std::uint32_t k : t) out.indices.push_back(base + k);
}

}  // namespace

std::shared_ptr<const ShapeData> Physics3D::voxel_shape(Entity e, VoxelVolume& volume, std::uint64_t stamp, std::string& problem) {
    // The renderer may not run (a server, a test): the physics builds what it needs itself, unless the simulation drives the volume.
    voxel_volume_ensure_built(volume);
    VoxelShape& entry = voxelShapes_[e.bits()];
    entry.seen = stamp;
    const VoxelVolumeInfo info = voxel_volume_info(volume);
    const std::span<const VoxelChunkMesh> chunks = voxel_volume_chunks(volume);
    if (!info.valid || chunks.empty()) {
        entry.data = nullptr;
        entry.chunks.clear();
        entry.volumeId = 0;
        problem = info.error;  // "" for a volume that is merely empty
        return nullptr;
    }
    bool changed = false, fresh = false;
    if (entry.volumeId != info.id || entry.epoch != info.epoch || entry.chunks.size() != chunks.size()) {
        entry.volumeId = info.id;
        entry.epoch = info.epoch;
        entry.chunks.assign(chunks.size(), VoxelChunkTris{});
        changed = fresh = true;
    }
    for (std::size_t i = 0; i < chunks.size(); ++i) {
        VoxelChunkTris& t = entry.chunks[i];
        if (!fresh && t.version == chunks[i].version) continue;
        t.version = chunks[i].version;
        t.positions.clear();
        t.indices.clear();
        if (chunks[i].boxes)
            for (const VoxelBox& b : *chunks[i].boxes) {
                const Vec3 lo{(float(b.min.x) - info.pivot.x) * info.voxelSize, (float(b.min.y) - info.pivot.y) * info.voxelSize,
                              (float(b.min.z) - info.pivot.z) * info.voxelSize};
                const Vec3 hi{(float(b.max.x + 1) - info.pivot.x) * info.voxelSize,
                              (float(b.max.y + 1) - info.pivot.y) * info.voxelSize,
                              (float(b.max.z + 1) - info.pivot.z) * info.voxelSize};
                add_box(t, lo, hi);
            }
        changed = true;
        ++entry.rebuilds;
    }
    if (changed) {
        auto geometry = std::make_shared<MeshGeometry>();
        std::size_t points = 0, indices = 0;
        for (const VoxelChunkTris& t : entry.chunks) {
            points += t.positions.size();
            indices += t.indices.size();
        }
        if (indices == 0) {
            entry.data = nullptr;
        } else {
            geometry->positions.reserve(points);
            geometry->indices.reserve(indices);
            for (const VoxelChunkTris& t : entry.chunks) {
                const std::uint32_t base = std::uint32_t(geometry->positions.size());
                geometry->positions.insert(geometry->positions.end(), t.positions.begin(), t.positions.end());
                for (std::uint32_t k : t.indices) geometry->indices.push_back(base + k);
            }
            geometry->bmin = geometry->bmax = geometry->positions.front();
            for (const Vec3& p : geometry->positions) {
                geometry->bmin = min(geometry->bmin, p);
                geometry->bmax = max(geometry->bmax, p);
            }
            entry.data = make_shape_data(std::move(geometry), false, true);
            ++entry.bvhBuilds;
        }
    }
    problem.clear();
    return entry.data;
}

}  // namespace fa::detail
