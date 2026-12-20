// The automatic collider of a VoxelVolume with `collision` on (M107.3e): the box cover of each chunk (voxel_volume_chunks, the boxes
// voxel_box_cover found) becomes the triangles of a static mesh collider of the entity, in the volume's local space.
//
// ONE BODY, ONE SHAPE PER CHUNK. The entity has one Body (the body model is one per entity: the index, the joints, the character
// controller and every query find a body by its entity). Its ShapeData is a list of parts, one per chunk, each with its own triangles and
// BVH (shape3d.h, ShapeData::parts). An edit makes the parts of the chunks whose VoxelChunkMesh::version changed again and nothing else:
// the cost of a dig is the boxes of the chunks it touched (a chunk is at most 32 x 32 x 32 cells), not of the volume. The list of parts
// is made again too, which is one pointer per chunk. The ShapeData of the body is one object for the life of the entry, so the body's
// signature does not change on a dig and the bodies at rest elsewhere are not woken: only the ones near the chunks that changed are.
//
// FACES. Only the faces of a box that are not fully covered by solid cells of the grid get triangles: a face between two boxes of the
// cover (inside the ground) is left out, so a solid block costs the triangles of its surface. The cell next to a face is read from the
// grid at the time the shape is made; an edit marks every chunk that reads a changed cell (the chunk next to it too), so a face that an
// edit uncovers is made again with its chunk.
//
// WHAT IS NOT BOUNDED. kVoxelBoxCoverMaxBoxes caps the boxes of ONE chunk; there is no cap on the number of chunks, so a volume of N
// chunks holds N shapes (a volume of many million cells is a few thousand chunks). A first build costs the whole volume, once.
#include <algorithm>
#include <format>

#include "fa/scene/voxel_volume.h"
#include "physics_internal.h"

namespace fa::detail {

namespace {

// A face of a box: 0 -x, 1 +x, 2 -y, 3 +y, 4 -z, 5 +z. Its two triangles are kTris[2 * face] and kTris[2 * face + 1] over the 8 corners
// (bit 0 = x, bit 1 = y, bit 2 = z), outward winding.
constexpr std::uint32_t kTris[12][3] = {
    {0, 4, 6}, {0, 6, 2},  // -x
    {1, 3, 7}, {1, 7, 5},  // +x
    {0, 1, 5}, {0, 5, 4},  // -y
    {2, 6, 7}, {2, 7, 3},  // +y
    {0, 2, 3}, {0, 3, 1},  // -z
    {4, 5, 7}, {4, 7, 6},  // +z
};

// True when every cell next to `face` of the box (cells, both corners inclusive) is solid: the face is inside the ground.
bool face_covered(const VoxelCellView& cells, const VoxelBox& b, int face) {
    const int axis = face / 2;
    const int lo[3] = {b.min.x, b.min.y, b.min.z}, hi[3] = {b.max.x, b.max.y, b.max.z};
    int at[3];
    int from[3], to[3];
    for (int i = 0; i < 3; ++i) {
        from[i] = lo[i];
        to[i] = hi[i];
    }
    from[axis] = to[axis] = (face & 1) ? hi[axis] + 1 : lo[axis] - 1;
    for (at[1] = from[1]; at[1] <= to[1]; ++at[1])
        for (at[2] = from[2]; at[2] <= to[2]; ++at[2])
            for (at[0] = from[0]; at[0] <= to[0]; ++at[0])
                if (!cells.solid(at[0], at[1], at[2])) return false;
    return true;
}

// The triangles of the chunk's boxes (volume local space) and the shape (BVH) made from them; null for a chunk with no exposed face.
std::shared_ptr<const ShapeData> chunk_part(const VoxelChunkMesh& chunk, const VoxelVolumeInfo& info,
                                            const VoxelCellView& cells) {
    if (!chunk.boxes) return nullptr;
    auto geometry = std::make_shared<MeshGeometry>();
    for (const VoxelBox& b : *chunk.boxes) {
        std::uint32_t faces = 0;
        for (int f = 0; f < 6; ++f)
            if (!face_covered(cells, b, f)) faces |= 1u << f;
        if (faces == 0) continue;
        const Vec3 lo{(float(b.min.x) - info.pivot.x) * info.voxelSize,
                      (float(b.min.y) - info.pivot.y) * info.voxelSize,
                      (float(b.min.z) - info.pivot.z) * info.voxelSize};
        const Vec3 hi{(float(b.max.x + 1) - info.pivot.x) * info.voxelSize,
                      (float(b.max.y + 1) - info.pivot.y) * info.voxelSize,
                      (float(b.max.z + 1) - info.pivot.z) * info.voxelSize};
        const std::uint32_t base = std::uint32_t(geometry->positions.size());
        for (int i = 0; i < 8; ++i)
            geometry->positions.push_back({(i & 1) ? hi.x : lo.x, (i & 2) ? hi.y : lo.y, (i & 4) ? hi.z : lo.z});
        for (int f = 0; f < 6; ++f) {
            if (!(faces & (1u << f))) continue;
            for (int t = 0; t < 2; ++t)
                for (std::uint32_t k : kTris[2 * f + t]) geometry->indices.push_back(base + k);
        }
    }
    if (geometry->indices.empty()) return nullptr;
    geometry->bmin = geometry->bmax = geometry->positions.front();
    for (const Vec3& p : geometry->positions) {
        geometry->bmin = min(geometry->bmin, p);
        geometry->bmax = max(geometry->bmax, p);
    }
    return make_shape_data(std::move(geometry), false, true);
}

}  // namespace

std::shared_ptr<const ShapeData> Physics3D::voxel_shape(Entity e, VoxelVolume& volume, std::uint64_t stamp,
                                                        std::string& problem, VoxelEdit& edit) {
    edit = VoxelEdit{};
    // The renderer may not run (a server, a test): the physics builds what it needs itself, unless the simulation drives the volume.
    voxel_volume_ensure_built(volume);
    VoxelShape& entry = voxelShapes_[e.bits()];
    entry.seen = stamp;
    const VoxelVolumeInfo info = voxel_volume_info(volume);
    const std::span<const VoxelChunkMesh> chunks = voxel_volume_chunks(volume);
    if (!info.valid || chunks.empty()) {
        entry.data = nullptr;
        entry.whole = nullptr;
        entry.chunks.clear();
        entry.volumeId = 0;
        problem = info.error;  // "" for a volume that is merely empty
        return nullptr;
    }
    bool changed = false, fresh = false;
    if (entry.volumeId != info.id || entry.epoch != info.epoch || entry.chunks.size() != chunks.size() ||
        !entry.whole) {
        entry.volumeId = info.id;
        entry.epoch = info.epoch;
        entry.chunks.assign(chunks.size(), VoxelChunkTris{});
        // The bounds of the body are those of the whole volume, so a dig never changes them (and never wakes what rests on the rest).
        auto bounds = std::make_shared<MeshGeometry>();
        bounds->bmin = (Vec3{0, 0, 0} - info.pivot) * info.voxelSize;
        bounds->bmax = (Vec3{float(info.size.x), float(info.size.y), float(info.size.z)} - info.pivot) * info.voxelSize;
        entry.whole = std::make_shared<ShapeData>();
        entry.whole->geometry = std::move(bounds);
        entry.whole->revision = ++voxelRevision_;
        edit.lo = entry.whole->geometry->bmin;
        edit.hi = entry.whole->geometry->bmax;
        edit.changed = true;
        changed = fresh = true;
    }
    const VoxelCellView cells = voxel_volume_cells(volume);
    for (std::size_t i = 0; i < chunks.size(); ++i) {
        VoxelChunkTris& t = entry.chunks[i];
        if (!fresh && t.version == chunks[i].version) continue;
        t.version = chunks[i].version;
        t.part = chunk_part(chunks[i], info, cells);
        changed = true;
        ++entry.rebuilds;
        if (t.part) ++entry.bvhBuilds;
        if (!fresh) {  // the cells of the chunk, in the local space
            const VoxelCoord c = chunks[i].chunk;
            const Vec3 lo{float(c.x * kVoxelChunk), float(c.y * kVoxelChunk), float(c.z * kVoxelChunk)};
            const Vec3 hi{float(std::min((c.x + 1) * kVoxelChunk, info.size.x)),
                          float(std::min((c.y + 1) * kVoxelChunk, info.size.y)),
                          float(std::min((c.z + 1) * kVoxelChunk, info.size.z))};
            const Vec3 wl = (lo - info.pivot) * info.voxelSize, wh = (hi - info.pivot) * info.voxelSize;
            edit.lo = edit.changed ? min(edit.lo, wl) : wl;
            edit.hi = edit.changed ? max(edit.hi, wh) : wh;
            edit.changed = true;
        }
    }
    if (changed) {
        entry.whole->parts.clear();
        entry.whole->revision = ++voxelRevision_;  // the pointer stays: the navigation grid reads this to see the dig
        for (const VoxelChunkTris& t : entry.chunks)
            if (t.part) entry.whole->parts.push_back(t.part);
        entry.data = entry.whole->parts.empty() ? nullptr : entry.whole;
    }
    problem.clear();
    return entry.data;
}

}  // namespace fa::detail
