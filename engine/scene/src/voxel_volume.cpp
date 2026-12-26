// The runtime of the VoxelVolume component (fa/scene/voxel_volume.h).
#include "fa/scene/voxel_volume.h"

#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstring>
#include <exception>
#include <limits>

#include "fa/core/jobs.h"
#include "snapshot_structs.h"

namespace fa {

namespace {

static_assert(kVoxelChunk == 32, "chunk numbers are found with a shift by 5");
constexpr int kChunkShift = 5;

std::atomic<std::uint64_t> g_next_runtime_id{1};
// The highest chunk version and epoch any volume of the process was given (voxel_runtime_skip_undone).
std::atomic<std::uint32_t> g_highest_version{0}, g_highest_epoch{1};

std::uint32_t raise(std::atomic<std::uint32_t>& highest, std::uint32_t v) {
    std::uint32_t seen = highest.load(std::memory_order_relaxed);
    while (seen < v && !highest.compare_exchange_weak(seen, v, std::memory_order_relaxed)) {
    }
    return std::max(seen, v);
}

// What a chunk's mesh is made with: when it changes every chunk is meshed again.
struct MeshKey {
    bool smooth = false;
    bool collision = false;
    float voxelSize = kVoxelDefaultSize;
    Vec3 pivot{0, 0, 0};
    int lodLevels = 0;  // coarser levels made per chunk (VoxelVolume::lodDistances, at most kVoxelVolumeMaxLods)
    std::array<std::uint8_t, 256> part{};  // 1 = a palette entry that is drawn blended (VoxelChunkMesh::transparent)
    bool same(const MeshKey& o) const {
        return smooth == o.smooth && collision == o.collision && voxelSize == o.voxelSize && pivot.x == o.pivot.x &&
               pivot.y == o.pivot.y && pivot.z == o.pivot.z && lodLevels == o.lodLevels && part == o.part;
    }
};

// One chunk job: its input is a copy made on the main thread, its output is read after the job is waited for.
struct ChunkSlot {
    int index = 0;  // chunk index in the volume
    VoxelCoord chunk;
    VoxelGrid window;  // the chunk's cells and the margin of its neighbours that the mesh reads
    VoxelMeshOptions options;
    VoxelCoord lo;  // cell of the volume at window cell (0, 0, 0)
    VoxelCoord size;
    bool smooth = false;
    bool collision = false;
    int lodLevels = 0;
    // output
    bool finished = false;
    std::string error;
    std::shared_ptr<const MeshData> mesh;
    std::shared_ptr<const MeshData> transparent;
    std::vector<VoxelChunkMesh::Lod> lods;
    std::shared_ptr<const std::vector<VoxelBox>> boxes;
};

struct Batch {
    std::uint32_t epoch = 0;
    std::vector<std::shared_ptr<ChunkSlot>> slots;  // in chunk order
    std::vector<jobs::Handle> handles;
};

// The triangles of `m` whose part is `wantPart`, with the vertices they use (in order of first use); empty when none.
ModelMesh pick_part(const ModelMesh& m, std::uint32_t wantPart) {
    ModelMesh out;
    std::vector<std::uint32_t> remap(m.positions.size(), 0xFFFFFFFFu);
    const bool colors = !m.colors.empty();
    for (std::size_t t = 0; t < m.triangle_count(); ++t) {
        const std::uint32_t part = t < m.triParts.size() ? m.triParts[t] : 0;
        if (part != wantPart) continue;
        for (int k = 0; k < 3; ++k) {
            const std::uint32_t v = m.indices[t * 3 + std::size_t(k)];
            if (remap[v] == 0xFFFFFFFFu) {
                remap[v] = std::uint32_t(out.positions.size());
                out.positions.push_back(m.positions[v]);
                out.normals.push_back(m.normals[v]);
                out.uvs.push_back(m.uvs[v]);
                if (colors) out.colors.push_back(m.colors[v]);
            }
            out.indices.push_back(remap[v]);
        }
        out.triParts.push_back(0);
    }
    return out;
}

// A ModelMesh as the shared MeshData a chunk entry holds; null for an empty mesh. Returns false and sets `error` on a failure.
bool to_mesh_data(const ModelMesh& m, std::shared_ptr<const MeshData>& out, std::string& error) {
    out.reset();
    if (m.empty()) return true;
    MeshInput in;
    in.positions.reserve(m.positions.size() * 3);
    in.normals.reserve(m.normals.size() * 3);
    in.uvs.reserve(m.uvs.size() * 2);
    in.colors.reserve(m.colors.size() * 4);
    for (const Vec3& p : m.positions) in.positions.insert(in.positions.end(), {p.x, p.y, p.z});
    for (const Vec3& n : m.normals) in.normals.insert(in.normals.end(), {n.x, n.y, n.z});
    for (const Vec2& t : m.uvs) in.uvs.insert(in.uvs.end(), {t.x, t.y});
    for (const Vec4& c : m.colors) in.colors.insert(in.colors.end(), {c.x, c.y, c.z, c.w});
    in.indices = m.indices;
    in.hasIndices = true;
    Result<MeshData> md = build_mesh_data(in);
    if (!md.ok()) {
        error = md.error().to_string();
        return false;
    }
    out = std::make_shared<const MeshData>(std::move(md.value()));
    return true;
}

// Splits `m` into the opaque and the blended triangles (part 0 and 1 of VoxelMeshOptions::partOf) and makes both meshes.
bool make_pair(const ModelMesh& m, std::shared_ptr<const MeshData>& opaque, std::shared_ptr<const MeshData>& blended,
               std::string& error) {
    const bool anyBlended = std::find(m.triParts.begin(), m.triParts.end(), 1u) != m.triParts.end();
    if (!anyBlended) {
        blended.reset();
        return to_mesh_data(m, opaque, error);
    }
    return to_mesh_data(pick_part(m, 0), opaque, error) && to_mesh_data(pick_part(m, 1), blended, error);
}

void run_chunk(ChunkSlot& s) {
    try {
        Result<ModelMesh> r = s.smooth ? voxel_mesh_smooth_chunk(s.window, s.chunk.x, s.chunk.y, s.chunk.z, s.options)
                                       : voxel_mesh_chunk(s.window, s.chunk.x, s.chunk.y, s.chunk.z, s.options);
        if (!r.ok()) {
            s.error = r.error().to_string();
            s.finished = true;
            return;
        }
        if (!make_pair(r.value(), s.mesh, s.transparent, s.error)) {
            s.finished = true;
            return;
        }
        // The coarser levels: the window downsampled by 2^n, meshed with chunks 32 / 2^n cells wide (the same space as the chunk).
        for (int level = 1; level <= s.lodLevels; ++level) {
            const int f = 1 << level;
            Result<VoxelGrid> down = voxel_downsample(s.window, f);
            if (!down.ok()) {
                s.error = down.error().to_string();
                s.finished = true;
                return;
            }
            VoxelMeshOptions o = s.options;
            o.voxelSize = s.options.voxelSize * float(f);
            o.origin = s.options.origin * (1.0f / float(f));
            o.cellOffset = {s.lo.x / f, s.lo.y / f, s.lo.z / f};
            o.fullSize = {(s.size.x + f - 1) / f, (s.size.y + f - 1) / f, (s.size.z + f - 1) / f};
            o.chunkCells = kVoxelChunk / f;
            Result<ModelMesh> lr = s.smooth ? voxel_mesh_smooth_chunk(down.value(), s.chunk.x, s.chunk.y, s.chunk.z, o)
                                            : voxel_mesh_chunk(down.value(), s.chunk.x, s.chunk.y, s.chunk.z, o);
            if (!lr.ok()) {
                s.error = lr.error().to_string();
                s.finished = true;
                return;
            }
            VoxelChunkMesh::Lod lod;
            if (!make_pair(lr.value(), lod.mesh, lod.transparent, s.error)) {
                s.finished = true;
                return;
            }
            s.lods.push_back(std::move(lod));
        }
        if (s.collision) {
            const VoxelBox region{
                {s.chunk.x * kVoxelChunk - s.lo.x, s.chunk.y * kVoxelChunk - s.lo.y, s.chunk.z * kVoxelChunk - s.lo.z},
                {std::min((s.chunk.x + 1) * kVoxelChunk, s.size.x) - 1 - s.lo.x,
                 std::min((s.chunk.y + 1) * kVoxelChunk, s.size.y) - 1 - s.lo.y,
                 std::min((s.chunk.z + 1) * kVoxelChunk, s.size.z) - 1 - s.lo.z}};
            Result<std::vector<VoxelBox>> boxes = voxel_box_cover(s.window, region);
            if (!boxes.ok()) {
                s.error = boxes.error().to_string();
                s.finished = true;
                return;
            }
            if (!boxes.value().empty()) {
                for (VoxelBox& b : boxes.value()) {
                    b.min = {b.min.x + s.lo.x, b.min.y + s.lo.y, b.min.z + s.lo.z};
                    b.max = {b.max.x + s.lo.x, b.max.y + s.lo.y, b.max.z + s.lo.z};
                }
                s.boxes = std::make_shared<const std::vector<VoxelBox>>(std::move(boxes.value()));
            }
        }
    } catch (const std::exception& e) {
        s.error = std::string("the meshing job failed: ") + e.what();
        s.mesh.reset();
        s.transparent.reset();
        s.lods.clear();
        s.boxes.reset();
    }
    s.finished = true;
}

}  // namespace

// The runtime state of one volume (VoxelRuntimeSlot, components.h).
struct VoxelRuntime {
    std::uint64_t id = g_next_runtime_id.fetch_add(1, std::memory_order_relaxed);
    // The document.
    bool docChecked = false;
    std::string docPath;
    std::shared_ptr<const VoxelDoc> doc;
    std::string docError;
    // The cells of the document while `voxels` is empty.
    VoxelGrid shown;
    int shownFrame = -1;
    const VoxelDoc* shownDoc = nullptr;
    bool fromDocument = false;
    // `voxels` as last seen.
    bool seen = false;
    std::uint64_t seenId = 0;
    std::uint64_t seenVersion = 0;
    // The chunks.
    VoxelCoord size;    // cells; 0 = no cells
    VoxelCoord chunks;  // chunks per axis
    std::vector<std::uint8_t> dirty;
    std::vector<VoxelChunkMesh> meshes;
    std::vector<std::string> chunkErrors;
    MeshKey key;
    bool haveKey = false;
    std::uint32_t epoch = 1;
    // A World snapshot that goes back leaves these at the highest numbers handed out, so none is used twice.
    std::uint32_t epochFloor = 0, versionFloor = 0;
    std::shared_ptr<Batch> batch;
    std::string sourceError;
    // voxel_volume_update was called: the Engine owns this volume's updates for good (every fixed step, and every frame it does not
    // step) and voxel_volume_ensure_built stays out, so what the volume shows and collides with never depends on the frame rate.
    bool driven = false;
    // The epoch whose first chunk results were adopted (0 = none yet). The first update after a load only STARTS the jobs and the
    // next one adopts them, so until this equals `epoch` the passive users build the volume even when it is driven: the first
    // frame after a load (or a single capture frame) shows it.
    std::uint32_t builtEpoch = 0;

    void next_epoch() {
        epoch = std::max(epoch, epochFloor) + 1;
        raise(g_highest_epoch, epoch);
    }
    std::size_t chunk_count() const { return meshes.size(); }
    // The cells a chunk's meshes read around it. The coarser levels read one of their own cells (2^level of ours) around the chunk
    // for blocks, 3 for the smooth mesh, so the margin grows with the number of levels (a multiple of 2^levels: the downsampled
    // windows stay aligned).
    int lod_margin() const { return key.lodLevels > 0 ? (key.smooth ? 3 : 1) * (1 << key.lodLevels) : 0; }
    int border_above() const { return std::max(key.smooth ? kVoxelVolumeSmoothing + 2 : 1, lod_margin()); }
    int border_below() const { return std::max(key.smooth ? kVoxelVolumeSmoothing + 1 : 1, lod_margin()); }
};

VoxelRuntimeSlot::VoxelRuntimeSlot() = default;
VoxelRuntimeSlot::~VoxelRuntimeSlot() = default;
VoxelRuntimeSlot::VoxelRuntimeSlot(const VoxelRuntimeSlot&) {}
VoxelRuntimeSlot& VoxelRuntimeSlot::operator=(const VoxelRuntimeSlot&) {
    state.reset();
    return *this;
}
VoxelRuntimeSlot::VoxelRuntimeSlot(VoxelRuntimeSlot&&) noexcept = default;
VoxelRuntimeSlot& VoxelRuntimeSlot::operator=(VoxelRuntimeSlot&&) noexcept = default;

namespace {

VoxelRuntime& runtime_of(VoxelVolume& v) {
    if (!v.runtime.state) v.runtime.state = std::make_unique<VoxelRuntime>();
    return *v.runtime.state;
}

const VoxelRuntime* runtime_of(const VoxelVolume& v) { return v.runtime.state.get(); }

std::size_t cell_count(VoxelCoord s) { return std::size_t(s.x) * std::size_t(s.y) * std::size_t(s.z); }

bool has_cells(const VoxelRuntime& rt) { return rt.size.x > 0 && rt.size.y > 0 && rt.size.z > 0; }

int chunk_index(const VoxelRuntime& rt, int cx, int cy, int cz) { return cx + rt.chunks.x * (cz + rt.chunks.z * cy); }

float effective_voxel_size(const VoxelVolume& v, const VoxelRuntime& rt) {
    if (v.voxelSize > 0.0f && std::isfinite(v.voxelSize)) return v.voxelSize;
    if (rt.doc && rt.doc->voxelSize > 0.0f && std::isfinite(rt.doc->voxelSize)) return rt.doc->voxelSize;
    return kVoxelDefaultSize;
}

// The cells of the volume: its own array, or the document's frame.
const std::uint8_t* cells_of(const VoxelVolume& v, const VoxelRuntime& rt) {
    return !v.voxels.empty() ? v.voxels.cdata() : rt.shown.cells.data();
}

// Marks the chunks that read the cells of the box [lo, hi] (inclusive, in cells).
void mark_box(VoxelRuntime& rt, VoxelCoord lo, VoxelCoord hi) {
    if (!has_cells(rt)) return;
    const int above = rt.border_above(), below = rt.border_below();
    const int l[3] = {lo.x, lo.y, lo.z}, h[3] = {hi.x, hi.y, hi.z};
    const int n[3] = {rt.chunks.x, rt.chunks.y, rt.chunks.z};
    int c0[3], c1[3];
    for (int i = 0; i < 3; ++i) {
        c0[i] = std::max(0, (l[i] - above) >> kChunkShift);
        c1[i] = std::min(n[i] - 1, (h[i] + below) >> kChunkShift);
        if (c0[i] > c1[i]) return;
    }
    for (int cy = c0[1]; cy <= c1[1]; ++cy)
        for (int cz = c0[2]; cz <= c1[2]; ++cz)
            for (int cx = c0[0]; cx <= c1[0]; ++cx) rt.dirty[std::size_t(chunk_index(rt, cx, cy, cz))] = 1;
}

void mark_all(VoxelRuntime& rt) { std::fill(rt.dirty.begin(), rt.dirty.end(), std::uint8_t(1)); }

// Marks the chunks that read the cells at indices [b, e) of the array.
void mark_index_range(VoxelRuntime& rt, std::size_t b, std::size_t e) {
    if (e <= b || !has_cells(rt)) return;
    const std::size_t slice = std::size_t(rt.size.x) * std::size_t(rt.size.z);
    const std::size_t last = e - 1;
    const int y0 = int(b / slice), y1 = int(last / slice);
    const int z0 = int((b / std::size_t(rt.size.x)) % std::size_t(rt.size.z));
    const int z1 = int((last / std::size_t(rt.size.x)) % std::size_t(rt.size.z));
    const int x0 = int(b % std::size_t(rt.size.x)), x1 = int(last % std::size_t(rt.size.x));
    if (y0 == y1 && z0 == z1)
        mark_box(rt, {x0, y0, z0}, {x1, y0, z0});
    else if (y0 == y1)
        mark_box(rt, {0, y0, z0}, {rt.size.x - 1, y0, z1});
    else
        mark_box(rt, {0, y0, 0}, {rt.size.x - 1, y1, rt.size.z - 1});
}

void mark_cell(VoxelRuntime& rt, int x, int y, int z) { mark_box(rt, {x, y, z}, {x, y, z}); }

// Brings the runtime state in line with the component: the document, the cells that are shown, the chunk grid, the meshing settings
// and the writes made to `voxels` by anyone but this file's edits.
void sync(VoxelVolume& vol, VoxelRuntime& rt) {
    // The document.
    if (!rt.docChecked || vol.document != rt.docPath) {
        rt.docChecked = true;
        rt.docPath = vol.document;
        rt.doc.reset();
        rt.docError.clear();
        rt.shownFrame = -1;
        rt.shownDoc = nullptr;
        if (!vol.document.empty()) {
            Result<std::shared_ptr<const VoxelDoc>> d = load_voxel_doc(vol.document);
            if (d.ok())
                rt.doc = d.value();
            else
                rt.docError = d.error().to_string();
        }
    }
    // The cells.
    VoxelCoord size;
    bool all = false;
    const bool own = !vol.voxels.empty();
    rt.fromDocument = !own;
    rt.sourceError.clear();
    if (own) {
        const VoxelCoord want{vol.sizeX, vol.sizeY, vol.sizeZ};
        if (!voxel_grid_size_ok(want.x, want.y, want.z)) {
            rt.sourceError = "VoxelVolume.voxels holds " + std::to_string(vol.voxels.size()) +
                             " cells but sizeX, sizeY, sizeZ are " + std::to_string(want.x) + ", " +
                             std::to_string(want.y) + ", " + std::to_string(want.z) + ", not a size of 1.." +
                             std::to_string(kVoxelMaxSide) + " cells per side";
        } else if (cell_count(want) != vol.voxels.size()) {
            rt.sourceError = "VoxelVolume.voxels holds " + std::to_string(vol.voxels.size()) +
                             " cells but sizeX * sizeY * sizeZ = " + std::to_string(want.x) + " * " +
                             std::to_string(want.y) + " * " + std::to_string(want.z) + " = " +
                             std::to_string(cell_count(want));
        } else {
            size = want;
        }
        if (!rt.shown.cells.empty() || rt.shownFrame >= 0) {
            rt.shown = VoxelGrid{};
            rt.shownFrame = -1;
            rt.shownDoc = nullptr;
        }
        if (!rt.docError.empty() && rt.sourceError.empty()) rt.sourceError = rt.docError;
    } else if (rt.doc) {
        const int frame = voxel_doc_clamp_frame(*rt.doc, vol.frame);
        if (frame != rt.shownFrame || rt.shownDoc != rt.doc.get()) {
            rt.shown = voxel_doc_flatten(*rt.doc, frame);
            rt.shownFrame = frame;
            rt.shownDoc = rt.doc.get();
            all = true;
        }
        if (!rt.shown.cells.empty()) size = {rt.shown.sx, rt.shown.sy, rt.shown.sz};
    } else if (!rt.docError.empty()) {
        rt.sourceError = rt.docError;
    }
    // The chunk grid.
    if (!(size == rt.size)) {
        rt.size = size;
        rt.chunks = has_cells(rt)
                        ? VoxelCoord{(size.x + kVoxelChunk - 1) / kVoxelChunk, (size.y + kVoxelChunk - 1) / kVoxelChunk,
                                     (size.z + kVoxelChunk - 1) / kVoxelChunk}
                        : VoxelCoord{};
        const std::size_t n =
            has_cells(rt) ? std::size_t(rt.chunks.x) * std::size_t(rt.chunks.y) * std::size_t(rt.chunks.z) : 0;
        rt.meshes.assign(n, VoxelChunkMesh{});
        for (std::size_t i = 0; i < n; ++i) {
            const int cx = int(i % std::size_t(rt.chunks.x));
            const std::size_t t = i / std::size_t(rt.chunks.x);
            rt.meshes[i].chunk = {cx, int(t / std::size_t(rt.chunks.z)), int(t % std::size_t(rt.chunks.z))};
        }
        rt.dirty.assign(n, 1);
        rt.chunkErrors.assign(n, std::string());
        rt.batch.reset();
        rt.next_epoch();
        all = false;  // the whole grid is new
    }
    // The meshing settings.
    MeshKey key;
    key.smooth = vol.smooth;
    key.collision = vol.collision;
    key.voxelSize = effective_voxel_size(vol, rt);
    key.pivot = rt.doc ? rt.doc->pivot : Vec3{0, 0, 0};
    key.lodLevels = int(std::min(vol.lodDistances.size(), kVoxelVolumeMaxLods));
    {
        const VoxelPalette& palette = rt.doc ? rt.doc->palette : voxel_default_palette();
        for (std::size_t i = 0; i < 256; ++i) {
            const bool blended = palette[i].a < 255 || (rt.doc && rt.doc->materials[i].transparency > 0.0f);
            key.part[i] = blended ? 1 : 0;
        }
    }
    if (!rt.haveKey || !key.same(rt.key)) {
        const bool first = !rt.haveKey;
        rt.key = key;
        rt.haveKey = true;
        if (!first) all = true;
    }
    // Writes made to `voxels` by someone else.
    if (own && has_cells(rt)) {
        if (!rt.seen || rt.seenId != vol.voxels.id()) {
            all = true;
        } else if (rt.seenVersion != vol.voxels.version()) {
            std::size_t b = 0, e = 0;
            if (vol.voxels.dirty_since(rt.seenVersion, b, e))
                mark_index_range(rt, b, std::min(e, vol.voxels.size()));
            else
                all = true;
        }
        rt.seen = true;
        rt.seenId = vol.voxels.id();
        rt.seenVersion = vol.voxels.version();
    } else {
        rt.seen = false;
    }
    if (all) {
        mark_all(rt);
        rt.batch.reset();  // what is in flight was made from the old cells or settings
        rt.next_epoch();
    }
}

// Takes over the results of the jobs started by the last call, in chunk order.
int adopt(VoxelRuntime& rt) {
    if (!rt.batch) return 0;
    std::shared_ptr<Batch> b = std::move(rt.batch);
    rt.batch.reset();
    const Result<void> waited = jobs::wait_all(b->handles);
    if (b->epoch != rt.epoch) return 0;
    int adopted = 0;
    for (const std::shared_ptr<ChunkSlot>& s : b->slots) {
        VoxelChunkMesh& m = rt.meshes[std::size_t(s->index)];
        std::string error = s->error;
        if (!s->finished && error.empty())
            error =
                waited.ok() ? "the meshing job did not run" : "the meshing job failed: " + waited.error().to_string();
        rt.chunkErrors[std::size_t(s->index)] = error;
        m.mesh = error.empty() ? s->mesh : nullptr;
        m.transparent = error.empty() ? s->transparent : nullptr;
        // Copied, not moved: a World snapshot may hold the same batch and adopt it again.
        m.lods = error.empty() ? s->lods : std::vector<VoxelChunkMesh::Lod>{};
        m.boxes = error.empty() ? s->boxes : nullptr;
        m.version = std::max(m.version, rt.versionFloor) + 1;
        raise(g_highest_version, m.version);
        ++adopted;
    }
    if (adopted > 0) rt.builtEpoch = rt.epoch;
    return adopted;
}

int submit(VoxelVolume& vol, VoxelRuntime& rt, int maxChunks) {
    if (!has_cells(rt)) return 0;
    const std::uint8_t* cells = cells_of(vol, rt);
    const int margin = std::max(rt.border_above(), rt.border_below());
    const int smoothing = rt.key.smooth ? kVoxelVolumeSmoothing : 0;
    int budget = maxChunks <= 0 ? std::numeric_limits<int>::max() : maxChunks;
    auto batch = std::make_shared<Batch>();
    batch->epoch = rt.epoch;
    for (std::size_t ci = 0; ci < rt.dirty.size() && budget > 0; ++ci) {
        if (!rt.dirty[ci]) continue;
        --budget;
        rt.dirty[ci] = 0;
        auto slot = std::make_shared<ChunkSlot>();
        slot->index = int(ci);
        slot->chunk = rt.meshes[ci].chunk;
        slot->size = rt.size;
        slot->smooth = rt.key.smooth;
        slot->collision = rt.key.collision;
        slot->lodLevels = rt.key.lodLevels;
        const int c[3] = {slot->chunk.x, slot->chunk.y, slot->chunk.z};
        const int full[3] = {rt.size.x, rt.size.y, rt.size.z};
        int lo[3], hi[3];
        for (int i = 0; i < 3; ++i) {
            lo[i] = std::max(0, c[i] * kVoxelChunk - margin);
            hi[i] = std::min(full[i], (c[i] + 1) * kVoxelChunk + margin);
        }
        slot->lo = {lo[0], lo[1], lo[2]};
        slot->window = VoxelGrid(hi[0] - lo[0], hi[1] - lo[1], hi[2] - lo[2]);
        for (int y = lo[1]; y < hi[1]; ++y) {
            for (int z = lo[2]; z < hi[2]; ++z) {
                const std::size_t from =
                    std::size_t(lo[0]) +
                    std::size_t(rt.size.x) * (std::size_t(z) + std::size_t(rt.size.z) * std::size_t(y));
                std::memcpy(slot->window.cells.data() + slot->window.index(0, y - lo[1], z - lo[2]), cells + from,
                            std::size_t(hi[0] - lo[0]));
            }
        }
        slot->options.voxelSize = rt.key.voxelSize;
        slot->options.origin = rt.key.pivot;
        slot->options.smoothing = smoothing;
        slot->options.cellOffset = slot->lo;
        slot->options.fullSize = rt.size;
        slot->options.partOf = rt.key.part;
        batch->handles.push_back(jobs::submit("scene.voxel_mesh", [slot]() { run_chunk(*slot); }));
        batch->slots.push_back(std::move(slot));
    }
    const int submitted = int(batch->slots.size());
    if (submitted > 0) rt.batch = std::move(batch);
    return submitted;
}

int count_dirty(const VoxelRuntime& rt) { return int(std::count(rt.dirty.begin(), rt.dirty.end(), std::uint8_t(1))); }

std::string first_error(const VoxelRuntime& rt) {
    if (!rt.sourceError.empty()) return rt.sourceError;
    for (const std::string& e : rt.chunkErrors)
        if (!e.empty()) return e;
    return {};
}

VoxelColor hsv_color(int hue, int sat, int val) {
    const int sector = hue / 4, frac = (hue % 4) * 255 / 4;
    const int p = val * (255 - sat) / 255, q = val * (255 - sat * frac / 255) / 255,
              t = val * (255 - sat * (255 - frac) / 255) / 255;
    int r = 0, g = 0, b = 0;
    switch (sector) {
        case 0: r = val, g = t, b = p; break;
        case 1: r = q, g = val, b = p; break;
        case 2: r = p, g = val, b = t; break;
        case 3: r = p, g = q, b = val; break;
        case 4: r = t, g = p, b = val; break;
        default: r = val, g = p, b = q; break;
    }
    return VoxelColor{std::uint8_t(r), std::uint8_t(g), std::uint8_t(b), 255};
}

}  // namespace

const VoxelPalette& voxel_default_palette() {
    static const VoxelPalette palette = [] {
        VoxelPalette p{};
        p[0] = VoxelColor{0, 0, 0, 255};
        for (int i = 1; i <= 15; ++i) {
            const int v = (i - 1) * 255 / 14;
            p[std::size_t(i)] = VoxelColor{std::uint8_t(v), std::uint8_t(v), std::uint8_t(v), 255};
        }
        for (int i = 16; i < 256; ++i) {
            const int j = i - 16, hue = j % 24, row = j / 24;  // 240 entries: 10 rows of 24 hues
            const int sat = row < 5 ? 255 : 255 - (row - 4) * 45;
            const int val = row < 5 ? 255 - row * 45 : 255;
            p[std::size_t(i)] = hsv_color(hue, std::max(sat, 0), std::max(val, 0));
        }
        return p;
    }();
    return palette;
}

namespace {

VoxelUpdateResult update_volume(VoxelVolume& volume, const VoxelUpdateOptions& options) {
    VoxelRuntime& rt = runtime_of(volume);
    VoxelUpdateResult out;
    const std::uint32_t epochBefore = rt.epoch;
    const std::size_t chunksBefore = rt.chunk_count();
    sync(volume, rt);
    out.adopted = adopt(rt);
    out.submitted = submit(volume, rt, options.maxChunks);
    if (options.wait) out.adopted += adopt(rt);
    out.pending = rt.batch ? int(rt.batch->slots.size()) : 0;
    out.dirty = count_dirty(rt);
    out.changed = out.adopted > 0 || rt.epoch != epochBefore || rt.chunk_count() != chunksBefore;
    out.error = first_error(rt);
    return out;
}

}  // namespace

VoxelUpdateResult voxel_volume_update(VoxelVolume& volume, const VoxelUpdateOptions& options) {
    VoxelRuntime& rt = runtime_of(volume);
    rt.driven = true;
    return update_volume(volume, options);
}

bool voxel_volume_ensure_built(VoxelVolume& volume) {
    VoxelRuntime& rt = runtime_of(volume);
    if (rt.driven && rt.builtEpoch == rt.epoch) return false;
    VoxelUpdateOptions o;
    o.wait = true;
    update_volume(volume, o);
    return true;
}

bool voxel_volume_transparent(const VoxelVolume& volume, std::uint8_t index) {
    const VoxelRuntime* rt = runtime_of(volume);
    return rt && rt->haveKey && rt->key.part[index] != 0;
}

VoxelUpdateResult voxel_volume_build_all(VoxelVolume& volume) {
    VoxelUpdateOptions o;
    o.wait = true;
    o.maxChunks = 0;
    VoxelUpdateResult total;
    // Edits cannot happen inside the loop; a second pass only picks up what the first one found stale.
    for (int pass = 0; pass < 3; ++pass) {
        VoxelUpdateResult r = voxel_volume_update(volume, o);
        total.adopted += r.adopted;
        total.submitted += r.submitted;
        total.changed = total.changed || r.changed;
        total.pending = r.pending;
        total.dirty = r.dirty;
        total.error = r.error;
        if (r.dirty == 0 && r.pending == 0) break;
    }
    return total;
}

std::span<const VoxelChunkMesh> voxel_volume_chunks(const VoxelVolume& volume) {
    const VoxelRuntime* rt = runtime_of(volume);
    if (!rt) return {};
    return {rt->meshes.data(), rt->meshes.size()};
}

VoxelVolumeInfo voxel_volume_info(const VoxelVolume& volume) {
    VoxelVolumeInfo info;
    const VoxelRuntime* rt = runtime_of(volume);
    if (!rt) return info;
    info.valid = has_cells(*rt);
    info.fromDocument = rt->fromDocument;
    info.size = rt->size;
    info.chunks = rt->chunks;
    info.voxelSize = rt->haveKey ? rt->key.voxelSize : effective_voxel_size(volume, *rt);
    info.pivot = rt->haveKey ? rt->key.pivot : (rt->doc ? rt->doc->pivot : Vec3{0, 0, 0});
    info.id = rt->id;
    info.epoch = rt->epoch;
    info.error = first_error(*rt);
    return info;
}

VoxelCellView voxel_volume_cells(const VoxelVolume& volume) {
    VoxelCellView view;
    const VoxelRuntime* rt = runtime_of(volume);
    if (!rt || !has_cells(*rt)) return view;
    const std::size_t want = cell_count(rt->size);
    const std::size_t have = !volume.voxels.empty() ? volume.voxels.size() : rt->shown.cells.size();
    if (have != want) return view;
    view.cells = cells_of(volume, *rt);
    view.size = rt->size;
    return view;
}

const VoxelPalette& voxel_volume_palette(const VoxelVolume& volume) {
    const VoxelRuntime* rt = runtime_of(volume);
    return rt && rt->doc ? rt->doc->palette : voxel_default_palette();
}

const std::array<VoxelMaterial, 256>& voxel_volume_materials(const VoxelVolume& volume) {
    static const std::array<VoxelMaterial, 256> defaults{};
    const VoxelRuntime* rt = runtime_of(volume);
    return rt && rt->doc ? rt->doc->materials : defaults;
}

void voxel_volume_reload(VoxelVolume& volume) {
    VoxelRuntime& rt = runtime_of(volume);
    rt.docChecked = false;  // the next sync loads the file again; a changed frame grid is flattened again
}

// ---- world <-> cell ---------------------------------------------------------------------------------------------------------

VoxelSpace voxel_volume_space(const VoxelVolume& volume, const Mat4& entityWorld) {
    VoxelSpace s;
    const VoxelRuntime* rt = runtime_of(volume);
    const float vs =
        rt ? effective_voxel_size(volume, *rt) : (volume.voxelSize > 0 ? volume.voxelSize : kVoxelDefaultSize);
    const Vec3 pivot = rt && rt->doc ? rt->doc->pivot : Vec3{0, 0, 0};
    float sum = 0;
    bool ok = true;
    for (int i = 0; i < 16; ++i) ok = ok && std::isfinite(entityWorld.m[i]);
    const Vec3 axes[3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};
    for (const Vec3& a : axes) {
        const float len = length(entityWorld.transform_dir(a));
        ok = ok && std::isfinite(len) && len > 1.0e-6f;
        sum += len;
    }
    s.toWorld = entityWorld * Mat4::scale({vs, vs, vs}) * Mat4::translate({-pivot.x, -pivot.y, -pivot.z});
    s.toCell = ok ? s.toWorld.inverse() : Mat4{};
    s.cellWorldSize = ok ? vs * sum / 3.0f : vs;
    s.valid = ok;
    return s;
}

Vec3 voxel_cell_to_world(const VoxelSpace& space, Vec3 cell) { return space.toWorld.transform_point(cell); }

Vec3 voxel_world_to_cell(const VoxelSpace& space, Vec3 world) { return space.toCell.transform_point(world); }

VoxelCoord voxel_world_to_voxel(const VoxelSpace& space, Vec3 world) {
    const Vec3 c = voxel_world_to_cell(space, world);
    auto f = [](float v) {
        if (!std::isfinite(v)) return 0;
        return int(std::clamp(std::floor(double(v)), -1.0e9, 1.0e9));
    };
    return {f(c.x), f(c.y), f(c.z)};
}

// ---- reading and editing ----------------------------------------------------------------------------------------------------

Result<void> voxel_volume_create(VoxelVolume& volume, VoxelCoord size) {
    if (!voxel_grid_size_ok(size.x, size.y, size.z)) {
        return Error{"a voxel volume of " + std::to_string(size.x) + " x " + std::to_string(size.y) + " x " +
                         std::to_string(size.z) + " cells is not allowed",
                     "Every side is 1.." + std::to_string(kVoxelMaxSide) + " cells and the whole volume at most " +
                         std::to_string(kVoxelMaxCells) + " cells."};
    }
    if (!volume.voxels.empty()) {
        return Error{"the volume already holds " + std::to_string(volume.voxels.size()) + " cells of its own",
                     "Clear them first (set voxels to []), or edit the cells that are there."};
    }
    volume.sizeX = size.x;
    volume.sizeY = size.y;
    volume.sizeZ = size.z;
    volume.voxels.resize(cell_count(size), 0);
    return {};
}

Result<void> voxel_volume_materialize(VoxelVolume& volume) {
    VoxelRuntime& rt = runtime_of(volume);
    sync(volume, rt);
    if (!volume.voxels.empty()) {
        if (!rt.sourceError.empty() && !has_cells(rt))
            return Error{rt.sourceError, "Set sizeX, sizeY, sizeZ to the shape of voxels, or empty voxels."};
        return {};
    }
    if (!has_cells(rt)) {
        if (!rt.docError.empty())
            return Error{rt.docError,
                         "Fix the document path of the VoxelVolume, or give it cells with voxel_volume_create."};
        return Error{"this VoxelVolume has no cells to edit: it has no document and no voxels",
                     "Set `document` to a *.voxel.json, or create an empty volume of a given size first."};
    }
    volume.sizeX = rt.shown.sx;
    volume.sizeY = rt.shown.sy;
    volume.sizeZ = rt.shown.sz;
    volume.voxels.assign(rt.shown.cells.data(), rt.shown.cells.size());
    // The cells are the ones the meshes were made from: keep them, only follow the array.
    rt.seen = true;
    rt.seenId = volume.voxels.id();
    rt.seenVersion = volume.voxels.version();
    rt.shown = VoxelGrid{};
    rt.shownFrame = -1;
    rt.shownDoc = nullptr;
    rt.fromDocument = false;
    return {};
}

std::uint8_t voxel_volume_get(VoxelVolume& volume, VoxelCoord cell) {
    VoxelRuntime& rt = runtime_of(volume);
    sync(volume, rt);
    if (!has_cells(rt) || cell.x < 0 || cell.y < 0 || cell.z < 0 || cell.x >= rt.size.x || cell.y >= rt.size.y ||
        cell.z >= rt.size.z)
        return 0;
    return cells_of(volume,
                    rt)[std::size_t(cell.x) +
                        std::size_t(rt.size.x) * (std::size_t(cell.z) + std::size_t(rt.size.z) * std::size_t(cell.y))];
}

namespace {

// The state edits work on: the cells materialized, the runtime in step with the component.
Result<VoxelRuntime*> begin_edit(VoxelVolume& volume) {
    Result<void> m = voxel_volume_materialize(volume);
    if (!m.ok()) return m.error();
    VoxelRuntime& rt = runtime_of(volume);
    if (!has_cells(rt)) {
        return Error{rt.sourceError.empty() ? std::string("this VoxelVolume has no cells to edit") : rt.sourceError,
                     "Set sizeX, sizeY, sizeZ to the shape of voxels, or empty voxels and set a document."};
    }
    return &rt;
}

// What an edit writes: the cell, its chunks, the list of changes.
struct Writer {
    VoxelVolume& vol;
    VoxelRuntime& rt;
    std::vector<VoxelChange>* changes;
    int count = 0;

    void write(int x, int y, int z, std::uint8_t value) {
        if (x < 0 || y < 0 || z < 0 || x >= rt.size.x || y >= rt.size.y || z >= rt.size.z) return;
        const std::size_t i =
            std::size_t(x) + std::size_t(rt.size.x) * (std::size_t(z) + std::size_t(rt.size.z) * std::size_t(y));
        const std::uint8_t before = vol.voxels.cdata()[i];
        if (before == value) return;
        vol.voxels.set(i, value);
        mark_cell(rt, x, y, z);
        if (changes) changes->push_back(VoxelChange{{x, y, z}, before, value});
        ++count;
    }
    void finish() {
        rt.seenId = vol.voxels.id();
        rt.seenVersion = vol.voxels.version();
    }
};

}  // namespace

Result<int> voxel_volume_set(VoxelVolume& volume, VoxelCoord cell, std::uint8_t value,
                             std::vector<VoxelChange>* changes) {
    Result<VoxelRuntime*> r = begin_edit(volume);
    if (!r.ok()) return r.error();
    Writer w{volume, *r.value(), changes};
    w.write(cell.x, cell.y, cell.z, value);
    w.finish();
    return w.count;
}

Result<int> voxel_volume_box(VoxelVolume& volume, VoxelCoord a, VoxelCoord b, std::uint8_t value,
                             std::vector<VoxelChange>* changes) {
    Result<VoxelRuntime*> r = begin_edit(volume);
    if (!r.ok()) return r.error();
    VoxelRuntime& rt = *r.value();
    Writer w{volume, rt, changes};
    const int lo[3] = {std::max(0, std::min(a.x, b.x)), std::max(0, std::min(a.y, b.y)),
                       std::max(0, std::min(a.z, b.z))};
    const int hi[3] = {std::min(rt.size.x - 1, std::max(a.x, b.x)), std::min(rt.size.y - 1, std::max(a.y, b.y)),
                       std::min(rt.size.z - 1, std::max(a.z, b.z))};
    for (int y = lo[1]; y <= hi[1]; ++y)
        for (int z = lo[2]; z <= hi[2]; ++z)
            for (int x = lo[0]; x <= hi[0]; ++x) w.write(x, y, z, value);
    w.finish();
    return w.count;
}

Result<int> voxel_volume_sphere(VoxelVolume& volume, VoxelCoord centre, int radius, std::uint8_t value,
                                std::vector<VoxelChange>* changes) {
    if (radius < 0 || radius > kVoxelVolumeMaxRadius) {
        return Error{"the sphere radius is " + std::to_string(radius) + " cells, it must be 0.." +
                         std::to_string(kVoxelVolumeMaxRadius),
                     "Use several smaller spheres, or voxel_volume_box for a large cuboid."};
    }
    Result<VoxelRuntime*> r = begin_edit(volume);
    if (!r.ok()) return r.error();
    VoxelRuntime& rt = *r.value();
    Writer w{volume, rt, changes};
    const std::int64_t r2 = std::int64_t(radius) * radius;
    // int64 so a centre near INT_MAX / INT_MIN (a script can pass any number) cannot overflow; the box is clipped to the grid.
    const std::int64_t c3[3] = {centre.x, centre.y, centre.z};
    const int sz3[3] = {rt.size.x, rt.size.y, rt.size.z};
    int lo[3], hi[3];
    for (int i = 0; i < 3; ++i) {
        lo[i] = int(std::max<std::int64_t>(0, c3[i] - radius));
        hi[i] = int(std::min<std::int64_t>(sz3[i] - 1, c3[i] + radius));
    }
    for (int y = lo[1]; y <= hi[1]; ++y) {
        for (int z = lo[2]; z <= hi[2]; ++z) {
            for (int x = lo[0]; x <= hi[0]; ++x) {
                const std::int64_t dx = std::int64_t(x) - centre.x, dy = std::int64_t(y) - centre.y,
                                   dz = std::int64_t(z) - centre.z;
                if (dx * dx + dy * dy + dz * dz <= r2) w.write(x, y, z, value);
            }
        }
    }
    w.finish();
    return w.count;
}

Result<int> voxel_volume_sphere_world(VoxelVolume& volume, const VoxelSpace& space, Vec3 worldCentre, float worldRadius,
                                      std::uint8_t value, std::vector<VoxelChange>* changes) {
    if (!space.valid) {
        return Error{"the volume's transform cannot be inverted (a scale of 0, or a number that is not finite)",
                     "Give the entity a non-zero scale."};
    }
    const double cells = double(worldRadius) / double(space.cellWorldSize);
    if (!std::isfinite(cells) || cells < 0.0 || cells > double(kVoxelVolumeMaxRadius)) {
        return Error{"the sphere radius " + std::to_string(worldRadius) + " is " + std::to_string(cells) +
                         " cells of this volume, it must be 0.." + std::to_string(kVoxelVolumeMaxRadius),
                     "One cell is " + std::to_string(space.cellWorldSize) +
                         " world units wide here; use a smaller radius."};
    }
    return voxel_volume_sphere(volume, voxel_world_to_voxel(space, worldCentre), int(std::lround(cells)), value,
                               changes);
}

VoxelVolumeHit voxel_volume_raycast(VoxelVolume& volume, const VoxelSpace& space, Vec3 worldOrigin, Vec3 worldDirection,
                                    float maxDistance) {
    VoxelVolumeHit out;
    VoxelRuntime& rt = runtime_of(volume);
    sync(volume, rt);
    if (!space.valid || !has_cells(rt) || !(maxDistance > 0.0f)) return out;
    const float dirLen = length(worldDirection);
    if (!std::isfinite(dirLen) || !(dirLen > 0.0f)) return out;
    const Vec3 dirUnit = worldDirection * (1.0f / dirLen);
    const Vec3 originCell = voxel_world_to_cell(space, worldOrigin);
    const Vec3 dirCell = space.toCell.transform_dir(dirUnit);  // cells per world unit along the ray
    const float cellsPerUnit = length(dirCell);
    if (!std::isfinite(cellsPerUnit) || !(cellsPerUnit > 0.0f)) return out;
    const VoxelRayHit hit =
        voxel_raycast_cells(cells_of(volume, rt), rt.size, originCell, dirCell, maxDistance * cellsPerUnit);
    if (!hit.hit) return out;
    out.hit = true;
    out.cell = hit.cell;
    out.before = hit.before;
    out.value = cells_of(
        volume,
        rt)[std::size_t(hit.cell.x) +
            std::size_t(rt.size.x) * (std::size_t(hit.cell.z) + std::size_t(rt.size.z) * std::size_t(hit.cell.y))];
    out.distance = hit.distance / cellsPerUnit;
    out.point = worldOrigin + dirUnit * out.distance;
    const Vec3 nc{float(hit.normal.x), float(hit.normal.y), float(hit.normal.z)};
    if (hit.normal.x != 0 || hit.normal.y != 0 || hit.normal.z != 0) {
        const Vec3 nw = space.toWorld.transform_dir(nc);
        const float l = length(nw);
        out.normal = l > 0.0f ? nw * (1.0f / l) : Vec3{0, 0, 0};
    }
    return out;
}

// ---- checking ---------------------------------------------------------------------------------------------------------------

std::vector<WorldProblem> voxel_volume_problems(const VoxelVolume& v) {
    std::vector<WorldProblem> out;
    auto problem = [&](std::string pointer, std::string message, std::string hint) {
        out.push_back(WorldProblem{true, std::move(pointer), std::move(message), std::move(hint)});
    };
    const double sx = std::max(0, v.sizeX), sy = std::max(0, v.sizeY), sz = std::max(0, v.sizeZ);
    const std::int32_t sides[3] = {v.sizeX, v.sizeY, v.sizeZ};
    const char* const sideNames[3] = {"sizeX", "sizeY", "sizeZ"};
    bool sideBad = false;
    for (int i = 0; i < 3; ++i) {
        if (sides[i] >= 0 && sides[i] <= kVoxelMaxSide) continue;
        sideBad = true;
        problem(std::string("/") + sideNames[i],
                std::string("VoxelVolume.") + sideNames[i] + " is " + std::to_string(sides[i]) + ", not a size of 0.." +
                    std::to_string(kVoxelMaxSide) + " cells",
                "A side is at most 1024 cells; split a larger volume into several VoxelVolume entities.");
    }
    const double product = sx * sy * sz;
    if (sideBad) {
        // the sides are reported above; the product and the length of `voxels` say nothing more
    } else if (product > double(kVoxelMaxCells)) {
        problem(
            "/sizeX",
            "VoxelVolume.sizeX * sizeY * sizeZ = " + std::to_string(v.sizeX) + " * " + std::to_string(v.sizeY) + " * " +
                std::to_string(v.sizeZ) + " is more than the " + std::to_string(kVoxelMaxCells) +
                " cells a volume may hold",
            "Make the volume smaller (at most 1024 cells per side and 16777216 cells in all), or split it into several "
            "VoxelVolume entities.");
    } else if (!v.voxels.empty() && std::size_t(product) != v.voxels.size()) {
        problem("/voxels",
                "VoxelVolume.voxels holds " + std::to_string(v.voxels.size()) +
                    " cells but sizeX * sizeY * sizeZ = " + std::to_string(v.sizeX) + " * " + std::to_string(v.sizeY) +
                    " * " + std::to_string(v.sizeZ) + " = " + std::to_string(std::size_t(product)),
                product == 0 ? "sizeX, sizeY and sizeZ are 0: set them to the shape of the array, or make voxels [] to "
                               "show the document."
                             : "Set sizeX, sizeY and sizeZ so their product is the length of voxels (the cell (x, y, "
                               "z) is at x + sizeX * "
                               "(z + sizeZ * y)), or make voxels [] to show the document.");
    }
    if (v.lodDistances.size() > kVoxelVolumeMaxLods) {
        problem("/lodDistances",
                "VoxelVolume.lodDistances has " + std::to_string(v.lodDistances.size()) +
                    " distances, but the most is " + std::to_string(kVoxelVolumeMaxLods),
                "Keep the four that matter, for example [40, 120, 300, 700].");
    }
    float previous = 0.0f;
    for (std::size_t i = 0; i < v.lodDistances.size() && i < kVoxelVolumeMaxLods + 4; ++i) {
        const float d = v.lodDistances.cdata()[i];
        if (!std::isfinite(d) || !(d > 0.0f)) {
            problem("/lodDistances/" + std::to_string(i),
                    "VoxelVolume.lodDistances[" + std::to_string(i) + "] is " + std::to_string(d) +
                        ", not a distance in metres above 0",
                    "Write the camera distances in metres, ascending, for example [40, 120].");
            break;
        }
        if (i > 0 && !(d > previous)) {
            problem("/lodDistances/" + std::to_string(i),
                    "VoxelVolume.lodDistances[" + std::to_string(i) + "] is " + std::to_string(d) +
                        ", not above the one before it (" + std::to_string(previous) + ")",
                    "List the distances from the nearest to the farthest, for example [40, 120].");
            break;
        }
        previous = d;
    }
    return out;
}

// -------------------------------------------------------------------------------------------------- World snapshots

namespace snap {

void Custom<VoxelRuntimeSlot>::assign(VoxelRuntimeSlot& d, const VoxelRuntimeSlot& s) {
    if (!s.state)
        d.state.reset();
    else if (!d.state)
        d.state = std::make_unique<VoxelRuntime>(*s.state);
    else
        *d.state = *s.state;  // the meshes, the document and the batch in flight are shared
}

// Not the runtime id, the epochs and chunk versions nor what names a TypedArray (seenId, seenVersion): they are counters of
// this process.
void Custom<VoxelRuntimeSlot>::describe(StateWriter& w, const VoxelRuntimeSlot& v) {
    const auto value = [&w](const char* name, const auto& x) {
        const auto scope = w.field(name);
        snap::describe(w, x);
    };
    value("present", v.state != nullptr);
    if (!v.state) return;
    const VoxelRuntime& rt = *v.state;
    value("docChecked", rt.docChecked);
    value("docPath", rt.docPath);
    value("docError", rt.docError);
    value("sourceError", rt.sourceError);
    value("fromDocument", rt.fromDocument);
    value("shownFrame", rt.shownFrame);
    value("shownSize", std::array<int, 3>{rt.shown.sx, rt.shown.sy, rt.shown.sz});
    value("shownCells", rt.shown.cells);
    value("seen", rt.seen);
    value("size", std::array<int, 3>{rt.size.x, rt.size.y, rt.size.z});
    value("chunks", std::array<int, 3>{rt.chunks.x, rt.chunks.y, rt.chunks.z});
    value("dirty", rt.dirty);
    for (std::size_t i = 0; i < rt.meshes.size(); ++i) {
        const auto scope = w.field("meshes");
        const auto item = w.index(i);
        value("built", rt.meshes[i].version != 0);
        value("mesh", rt.meshes[i].mesh != nullptr);
        value("boxes", rt.meshes[i].boxes != nullptr);
    }
    value("chunkErrors", rt.chunkErrors);
    value("haveKey", rt.haveKey);
    value("smooth", rt.key.smooth);
    value("collision", rt.key.collision);
    value("voxelSize", rt.key.voxelSize);
    value("pivot", rt.key.pivot);
    value("lodLevels", rt.key.lodLevels);
    value("shown", rt.builtEpoch == rt.epoch);
    value("driven", rt.driven);
    value("batch", rt.batch != nullptr);
    if (rt.batch) {
        value("batchCurrent", rt.batch->epoch == rt.epoch);
        for (std::size_t i = 0; i < rt.batch->slots.size(); ++i) {
            const auto scope = w.field("batchChunks");
            const auto item = w.index(i);
            value("index", rt.batch->slots[i]->index);
        }
    }
}

void voxel_runtime_follow(const VoxelVolume& from, VoxelVolume& to) {
    const VoxelRuntime* src = from.runtime.state.get();
    VoxelRuntime* dst = to.runtime.state.get();
    if (!src || !dst || !src->seen) return;
    // Writes `from` had not looked at yet become marked chunks of `to`, as sync() would have done.
    if (src->seenId != from.voxels.id() || src->seenVersion != from.voxels.version()) {
        std::size_t b = 0, e = 0;
        if (src->seenId == from.voxels.id() && from.voxels.dirty_since(src->seenVersion, b, e)) {
            mark_index_range(*dst, b, std::min(e, to.voxels.size()));
        } else {
            mark_all(*dst);
            dst->batch.reset();
            dst->epochFloor = raise(g_highest_epoch, dst->epoch);
            dst->next_epoch();
        }
    }
    dst->seenId = to.voxels.id();
    dst->seenVersion = to.voxels.version();
}

void voxel_runtime_skip_undone(VoxelVolume& v) {
    if (!v.runtime.state) return;
    v.runtime.state->versionFloor = raise(g_highest_version, 0);
    v.runtime.state->epochFloor = raise(g_highest_epoch, v.runtime.state->epoch);
}

}  // namespace snap

}  // namespace fa
