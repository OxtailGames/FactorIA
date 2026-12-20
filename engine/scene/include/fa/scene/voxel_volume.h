// The runtime of the VoxelVolume component (M107.3d): what a volume shows, how it is edited in world coordinates, which chunks
// changed and the jobs that mesh them. It draws nothing and makes no collider (the renderer takes the chunk meshes from here, the
// physics the boxes), and it adds no command (the voxel.* runtime commands and the script wrapper call these functions).
//
// WHERE THE CELLS ARE. A VoxelVolume holds its cells in `voxels` once the game has edited it; before that `voxels` is empty and the
// cells are the document's frame (`document`, `frame`), flattened (voxel_doc_flatten) and kept in the volume's runtime state.
// The first edit (voxel_volume_materialize, which every edit calls) copies them into `voxels` and `sizeX/Y/Z`, which a scene then
// saves. From that moment `frame` and the document's cells no longer matter (the document still gives the palette, the
// voxelSize and the pivot); the volume does not reload them.
//
// WHERE THE VOLUME IS. Cell (x, y, z) is the box [x, x+1] x [y, y+1] x [z, z+1] in cell units. The point `pivot` (the document's
// pivot in cells, (0, 0, 0) without a document) sits at the entity's origin: the volume's own (local) position of a cell point p
// is (p - pivot) * voxelSize, and the entity's matrix moves, turns and scales that. VoxelSpace holds the matrices.
//
// WHO CALLS voxel_volume_update (M107.3e). One owner moves a volume's meshes on: the simulation, which calls voxel_volume_update every
// fixed step (so what the volume shows and collides with is a function of the steps, never of the frame rate). A volume that
// nobody drives (a scene opened in the editor, a world a test draws without running the engine) is built by its passive users, the
// renderer and the physics, which call voxel_volume_ensure_built from their hooks. While the owner calls voxel_volume_update it does
// nothing (whatever the result of those calls); once it has been called kVoxelDrivenGraceReads times with no update between (the
// fixed step stopped: a paused game, the editor's edit mode where a command edits a volume and nothing steps) the volume is built
// like one nobody drives, so an edit still shows: ensure_built meshes up to kVoxelVolumeChunksPerUpdate dirty chunks and adopts them
// at once (a bigger volume appears over the next frames, the same chunks every time). One exception: a driven volume none of whose
// chunks was adopted yet (the first update after a load only starts the jobs, the next adopts them) is built by ensure_built too,
// so the first frame after a load shows it. A caller of voxel_volume_update that wants a volume to stay its own for good just keeps
// calling it. Passive users only READ voxel_volume_chunks().
// THE ADOPT HITCH. voxel_volume_update adopts the results of the jobs of the update before with jobs::wait_all, on the calling
// thread. After an edit that dirties many chunks at once (a flood fill, voxel.from_model, a whole new grid) the next update waits
// for those meshing jobs: that frame stalls for the time of the slowest job. Keep big edits to a few chunks per frame
// (VoxelUpdateOptions::maxChunks limits the jobs started per call; the rest stay dirty) or make them while a loading screen shows.
// MESHES. voxel_volume_update() keeps one mesh per 32 x 32 x 32 chunk (kVoxelChunk): a chunk that changed is meshed again by a job
// ("scene.voxel_mesh", jobs::submit) from a copy of its cells and a margin of the neighbours (made on the main thread), so the
// result never depends on what the game does next. A chunk edited once is meshed again once, however many cells of it changed, and
// its neighbours too when the edit was within the margin the mesh reads (1 cell for blocks, 3 for the smooth mesh).
// DETERMINISM. Jobs finish in any order and the update adopts their results in chunk order, always at the NEXT update call (or at
// once with VoxelUpdateOptions::wait), whatever the number of job threads: 0 (inline), 1 or 8 threads give the same chunk
// meshes at the same update. A chunk's mesh is `positions` in the volume's local space (above), uv by palette index
// (voxel_palette_uv), normals and tangents ready. The renderer owns what it draws; it compares VoxelChunkMesh::version.
// RUNTIME STATE. VoxelVolume::runtime (VoxelRuntimeSlot, components.h) is not reflected, not saved and not hashed; a copy of the
// component starts empty and a move keeps it, the pattern of Tilemap::edits. Everything here is one thread (the main thread).
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <span>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/voxel_doc.h"
#include "fa/scene/voxel_grid.h"
#include "fa/scene/voxel_mesh.h"
#include "fa/scene/voxel_ops.h"

namespace fa {

// Passes of the smooth mesh a VoxelVolume uses (VoxelMeshOptions::smoothing).
inline constexpr int kVoxelVolumeSmoothing = 1;
// The widest sphere radius of voxel_volume_sphere, in cells: the box (2 r + 1)^3 stays within kVoxelMaxCells, as in voxel_sphere.
inline constexpr int kVoxelVolumeMaxRadius = 127;
// How many calls of voxel_volume_ensure_built a driven volume tolerates between two voxel_volume_update calls before the passive users
// build it again. Each frame's render and each physics sync is one call; a 144 Hz picture over a 60 Hz fixed step is 3 to 4.
inline constexpr std::uint32_t kVoxelDrivenGraceReads = 6;
// Chunks a voxel_volume_update submits at most when VoxelUpdateOptions::maxChunks is not given: a cap in chunks, never in time.
inline constexpr int kVoxelVolumeChunksPerUpdate = 64;
// Most lodDistances of a VoxelVolume.
inline constexpr std::size_t kVoxelVolumeMaxLods = 4;

// What the volume draws and collides with in one chunk.
struct VoxelChunkMesh {
    VoxelCoord chunk;  // chunk numbers (cell / kVoxelChunk) of this entry
    std::uint32_t version =
        0;  // 0 = not built yet; +1 each time the mesh or the boxes were replaced (also by an empty result)
    // The triangles of the chunk, in the volume's local space; null when the chunk has nothing to draw. One submesh, white
    // material: the colour is the palette texture (voxel_palette_uv) the renderer makes from voxel_volume_palette().
    std::shared_ptr<const MeshData> mesh;
    // VoxelVolume::collision only: boxes (cell coordinates of the volume, both corners inclusive, voxel_box_cover) that cover
    // the chunk's solid cells exactly; null when the volume has no collision or the chunk holds no cell.
    std::shared_ptr<const std::vector<VoxelBox>> boxes;
    // The triangles drawn with a palette entry that is not opaque (voxel_volume_transparent: the material's transparency above 0 or
    // a colour alpha below 255), taken OUT of `mesh`, so the renderer can blend them as a mesh of their own. Null when the palette has
    // no such entry or the chunk holds none of them.
    std::shared_ptr<const MeshData> transparent;
    // The chunk at coarser levels (VoxelVolume::lodDistances): lods[n-1] is level n, made from the cells with every 2^n side
    // downsampled (voxel_downsample), at voxelSize * 2^n, in the same local space. One entry per distance (at most
    // kVoxelVolumeMaxLods); empty when the volume has no lodDistances. A level that has no triangles has null meshes.
    struct Lod {
        std::shared_ptr<const MeshData> mesh;
        std::shared_ptr<const MeshData> transparent;
    };
    std::vector<Lod> lods;
};

struct VoxelUpdateOptions {
    // true: mesh the dirty chunks and adopt their results before returning (a screenshot, a test, a bake). false (default): the
    // results of the jobs started by this call are adopted by the next one.
    bool wait = false;
    // The most dirty chunks this call starts (in chunk order, y then z then x; the others stay dirty for the next call). 0 = all.
    int maxChunks = kVoxelVolumeChunksPerUpdate;
};

struct VoxelUpdateResult {
    int adopted = 0;       // chunk results taken over by this call (VoxelChunkMesh::version went up)
    int submitted = 0;     // chunk jobs started by this call
    int pending = 0;       // chunk jobs started and not adopted yet (adopted by the next call)
    int dirty = 0;         // chunks that still need a job (above maxChunks, or edited since)
    bool changed = false;  // adopted > 0 or the chunk grid itself changed (VoxelVolumeInfo::epoch)
    // The first problem (document that cannot be loaded, `voxels` of the wrong length, a chunk over the vertex cap): "" = none.
    std::string error;
};

// What the volume is now (after the last update or edit).
struct VoxelVolumeInfo {
    bool valid = false;         // there are cells to show (a document, or `voxels` with a valid size)
    bool fromDocument = false;  // the cells are the document's frame (`voxels` is empty)
    VoxelCoord size;            // cells
    VoxelCoord
        chunks;  // chunks per axis (ceil(size / kVoxelChunk)); chunk (cx, cy, cz) is at cx + chunks.x * (cz + chunks.z * cy)
    float voxelSize = kVoxelDefaultSize;  // world units per cell side: the component's, else the document's, else 0.1
    Vec3 pivot{0, 0, 0};                  // cells: the document's, (0, 0, 0) without one
    std::uint64_t id =
        0;  // which runtime state this is (it changes when the component is copied or the state is dropped)
    std::uint32_t epoch =
        0;              // changes when the chunk grid or the meshing settings change: every chunk entry starts again
    std::string error;  // as VoxelUpdateResult::error
};

// Reads the volume and starts and adopts mesh jobs (see the header comment). Safe to call every frame: with nothing changed it
// compares a few numbers. Creates the runtime state on the first call, and a call makes the volume simulation-driven
// (voxel_volume_ensure_built then leaves it alone while the calls go on, see "WHO CALLS voxel_volume_update").
VoxelUpdateResult voxel_volume_update(VoxelVolume& volume, const VoxelUpdateOptions& options = {});

// For the passive users (the renderer, the physics; see "WHO CALLS voxel_volume_update"): builds what a volume nobody drives needs,
// and does nothing to a volume that was ever passed to voxel_volume_update. Returns true when it ran an update.
bool voxel_volume_ensure_built(VoxelVolume& volume);

// Whether palette entry `index` of the volume's palette is drawn blended (its material's transparency above 0 or its colour's alpha
// below 255), the entries whose triangles go to VoxelChunkMesh::transparent. Valid until the next update or edit.
bool voxel_volume_transparent(const VoxelVolume& volume, std::uint8_t index);

// Meshes every dirty chunk and adopts the results now (voxel_volume_update in a loop with wait = true and no cap).
VoxelUpdateResult voxel_volume_build_all(VoxelVolume& volume);

// The chunk entries as of the last update, indexed cx + chunks.x * (cz + chunks.z * cy); empty before the first update or for a
// volume without cells. The span is valid until the next update or edit.
std::span<const VoxelChunkMesh> voxel_volume_chunks(const VoxelVolume& volume);
VoxelVolumeInfo voxel_volume_info(const VoxelVolume& volume);

// The cells the chunk entries were last made for (read-only, no update is started): a reader that needs the cell NEXT to a chunk's
// boxes (the physics, to leave out the faces between two solid boxes). Empty (no cells) before the first update, for a volume whose
// cell array does not match its size, or for a volume without cells. Valid until the next update or edit.
struct VoxelCellView {
    const std::uint8_t* cells = nullptr;
    VoxelCoord size;
    bool solid(int x, int y, int z) const {  // a cell outside the volume is empty
        if (!cells || x < 0 || y < 0 || z < 0 || x >= size.x || y >= size.y || z >= size.z) return false;
        return cells[std::size_t(x) + std::size_t(size.x) * (std::size_t(z) + std::size_t(size.z) * std::size_t(y))] !=
               0;
    }
};
VoxelCellView voxel_volume_cells(const VoxelVolume& volume);

// The palette and the materials the cells are drawn with: the document's, or the engine's default one (voxel_default_palette) when
// the volume has no document. Valid until the next update or edit.
const VoxelPalette& voxel_volume_palette(const VoxelVolume& volume);
const std::array<VoxelMaterial, 256>& voxel_volume_materials(const VoxelVolume& volume);
// The palette of a volume without a document: index 0 black, 1..15 greys from dark to white, then 24 hues x 10 shades (value
// falling, then saturation), all computed with integers so every machine gets the same one.
const VoxelPalette& voxel_default_palette();

// Drops the loaded document and the shown cells and reads the document again from the file (a changed file: the volume never
// polls for it). Does nothing to `voxels`.
void voxel_volume_reload(VoxelVolume& volume);

// ---- world <-> cell ------------------------------------------------------------------------------------------------------------

// The matrices between the world and the cells of a volume. Build it with the entity's world matrix whenever it moved.
struct VoxelSpace {
    Mat4 toWorld;  // cell units -> world units
    Mat4 toCell;   // world units -> cell units
    // World length of one cell side along the volume's axes, averaged (voxelSize x mean scale): what a world radius is divided
    // by to get a radius in cells.
    float cellWorldSize = kVoxelDefaultSize;
    bool valid = false;  // false when the matrix cannot be inverted (a scale of 0) or holds a number that is not finite
};
// `entityWorld` is the entity's world matrix (the volume's local space to the world). The cell size and the pivot are the ones the
// last voxel_volume_update (or an edit) found: call it once before the first use, or the defaults (0.1, no pivot) are used.
VoxelSpace voxel_volume_space(const VoxelVolume& volume, const Mat4& entityWorld);
// A point in cell units (cell centres at +0.5) and in the world.
Vec3 voxel_cell_to_world(const VoxelSpace& space, Vec3 cell);
Vec3 voxel_world_to_cell(const VoxelSpace& space, Vec3 world);
// The cell containing a world point (floor of voxel_world_to_cell); it may lie outside the volume.
VoxelCoord voxel_world_to_voxel(const VoxelSpace& space, Vec3 world);

// ---- reading and editing ------------------------------------------------------------------------------------------------------
// Every edit materializes the cells first (see the header comment), applies the changes in the order of the call on the main
// thread, and marks the chunks (and the neighbours that read them) to mesh again. A cell outside the volume is ignored. `changes`,
// when given, receives one VoxelChange per cell that really changed, in the order they were written, for an undo
// (voxel_apply_changes works on a VoxelGrid; a script keeps the list). Every edit returns the number of cells that changed.

// Gives a volume with no cells an empty array of `size` cells (and sets sizeX/Y/Z). The volume keeps its document, so the palette,
// voxelSize and pivot stay. An error: a size voxel_grid_size_ok refuses, or a volume that already holds cells.
Result<void> voxel_volume_create(VoxelVolume& volume, VoxelCoord size);
// Copies the document's frame into `voxels` and sizeX/Y/Z (nothing when `voxels` already holds cells). An error: no document and no
// cells, a document that cannot be loaded.
Result<void> voxel_volume_materialize(VoxelVolume& volume);

// The palette index of a cell (0 = empty); 0 outside the volume, or for a volume without cells.
std::uint8_t voxel_volume_get(VoxelVolume& volume, VoxelCoord cell);
Result<int> voxel_volume_set(VoxelVolume& volume, VoxelCoord cell, std::uint8_t value,
                             std::vector<VoxelChange>* changes = nullptr);
// Both corners inclusive, in any order. The box is clipped to the volume.
Result<int> voxel_volume_box(VoxelVolume& volume, VoxelCoord a, VoxelCoord b, std::uint8_t value,
                             std::vector<VoxelChange>* changes = nullptr);
// The cells within `radius` cells of `centre`: the rule of voxel_sphere (dx^2 + dy^2 + dz^2 <= radius^2). value 0 digs, 1..255 fills.
// An error: a radius above kVoxelVolumeMaxRadius or below 0.
Result<int> voxel_volume_sphere(VoxelVolume& volume, VoxelCoord centre, int radius, std::uint8_t value,
                                std::vector<VoxelChange>* changes = nullptr);
// The same in the world: the sphere is centred on the cell containing `worldCentre` and its radius is round(worldRadius /
// space.cellWorldSize) cells (a sphere smaller than half a cell is that one cell). An error: the space is not valid, or the radius
// is not a finite number in 0..kVoxelVolumeMaxRadius cells.
Result<int> voxel_volume_sphere_world(VoxelVolume& volume, const VoxelSpace& space, Vec3 worldCentre, float worldRadius,
                                      std::uint8_t value, std::vector<VoxelChange>* changes = nullptr);

// What a ray found in a volume.
struct VoxelVolumeHit {
    bool hit = false;
    VoxelCoord cell;         // the filled cell
    VoxelCoord before;       // the cell the ray was in before it: where a block would be added
    std::uint8_t value = 0;  // its palette index
    float distance = 0;      // world distance from the ray's origin to the face
    Vec3 point{0, 0, 0};     // world position of the hit point
    Vec3 normal{
        0, 0,
        0};  // world direction of the face hit (unit; zero when the ray started inside the cell). Exact for a uniform scale
};
// A ray in the world (`direction` need not be unit length) against the volume's cells, up to `maxDistance` world units. A volume
// without cells, a space that is not valid or a direction that is zero is a miss.
VoxelVolumeHit voxel_volume_raycast(VoxelVolume& volume, const VoxelSpace& space, Vec3 worldOrigin, Vec3 worldDirection,
                                    float maxDistance);

// ---- checking -----------------------------------------------------------------------------------------------------------------

// The contradictions inside a VoxelVolume's fields (pointers relative to the component: "/voxels", "/lodDistances", "/sizeX"): the
// length of `voxels` against sizeX * sizeY * sizeZ, the size against kVoxelMaxCells, lodDistances (at most kVoxelVolumeMaxLods,
// finite, above 0, ascending). The scene loader reports them as errors.
std::vector<WorldProblem> voxel_volume_problems(const VoxelVolume& volume);

}  // namespace fa
