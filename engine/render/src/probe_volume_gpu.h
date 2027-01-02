#pragma once
// M126.2b: probe volumes on the GPU, the part that needs no GPU (renderer_probe_volumes.cpp has the rest, mesh_common.glsl reads it).
//
// A probe in use has one BLOCK of gi.h (10 x 11 texels) in the band of the probe atlas, after the blocks of the RealtimeGI grids:
// rows 0..9 the depth map with its border, row 10 the nine SH coefficients and, in the meta texel, how far the probe was moved from
// its lattice point. What the bake left open (the sets of light of the hours, the sky each probe sees) stays in a SOURCE image
// with the same block layout, and a draw puts `hour blend + sky transfer * visibility` in the atlas' SH row: a change of the hour or
// of the sky costs no upload.
//
// The pixel finds its brick in a TABLE in the light data texture: a grid of root cells, under each an octree down to the brick (its
// header and the atlas blocks of its 64 probes), and where no brick is but one is within a cell, the list of those bricks.
//
// A streamed or oversized volume is kept by CELL, the box of a brick of the coarse level: the finest whose lattice points take a
// quarter of the pool at most (a brick coarser than that is a cell of its own). A cell holds either all its bricks, or the one
// coarse brick that covers it, whose probes are among theirs. In a streamed world the cells are made chunk by chunk, as the
// chunks of the file come in and go with their world cells.
#include <array>
#include <cstdint>
#include <memory>
#include <utility>
#include <vector>

#include "fa/core/types.h"
#include "fa/render/gi.h"
#include "fa/scene/probe_volume.h"

namespace fa::render {

inline constexpr int kPvFirstBlock = kGiMaxProbes;  // the atlas block of slot 0
inline constexpr int kPvPoolDesktop = 8192;         // the blocks of the pool, at most (a graphics preset may lower it)
inline constexpr int kPvPoolMobile = 2048;          // Android, iOS and the web
inline constexpr int kPvPoolStep = 1024;            // the pool grows by whole steps of this
inline constexpr int kPvUploadsPerFrame = 32;       // blocks uploaded a frame once filled (28 KB, twice with hours)
inline constexpr int kPvMaxViewVolumes = 8;         // volumes a view's shader knows of
inline constexpr int kPvMaxNearList = 8;            // bricks a leaf outside every brick lists
inline constexpr int kPvMaxRootCells = 4096;        // of the table's root grid
inline constexpr int kPvBlockFloats = kGiBlockW * kGiBlockH * 4;
inline constexpr int kPvShTexels = 7;                             // of an atlas block's SH row (probe_volume_pack_sh)
inline constexpr int kPvBrickTexels = 1 + kProbeBrickProbes / 4;  // header, then the blocks of the 64 probes
inline constexpr int kPvVolumeTexels = 5;                         // of a volume's header in a view's light data
inline constexpr int kPvSourceWidth = kGiBlocksPerRow * kGiBlockW;

// The limit of this build's platform, `asked` (a graphics preset) lowering it.
int probe_volume_pool_limit(int asked);
// The pool for `probes` probes under `limit`: the next step, at least one.
int probe_volume_pool_size(std::uint64_t probes, int limit);
// The rows of blocks below the atlas' square for a pool of so many blocks (the RealtimeGI's blocks included).
int probe_volume_block_rows(int pool);
int probe_volume_atlas_height(int pool);
// The height of the source image: one region of blocks, two when a volume has more than one set of light.
int probe_volume_source_height(int pool, bool hours);
// Where slot `slot`'s block is in the source image; `hours` gives the block of the sets after the first.
GiTexel probe_volume_source_origin(int slot, int pool, bool hours);

// ---- blocks -----------------------------------------------------------------------------------------------------------------------

// The block of probe `probe`: the depth map with its border (mean, mean^2 in r, g), the first set of light in the SH row with the
// sky visibility in alpha, and in the meta texel the probe's offset from its lattice point. kPvBlockFloats floats. This is the
// block of the SOURCE image; the atlas' block, which the pixel reads, differs in its SH row (probe_volume_pack_sh).
void probe_volume_block(const ProbeVolumeData& v, std::size_t probe, float* out);
// The sets of light after the first: set 1 + r in row r (nine texels). kPvBlockFloats floats, zeros where there is no set.
void probe_volume_hour_block(const ProbeVolumeData& v, std::size_t probe, float* out);
// What the GPU's resolve writes in the SH row: the blend of the two sets plus the sky the probe sees. `sky` null: no sky part.
ShL2 probe_volume_resolve(const ProbeVolumeData& v, std::size_t probe, const ProbeHourBlend& hours,
                          const ProbeSkyTransfer* sky);
// The SH row of an atlas block as fs_pv_resolve writes it: the 27 values of the nine coefficients one after another in
// kPvShTexels texels, so the pixel reads the light with seven fetches. `row` is the start of the SH row.
void probe_volume_pack_sh(const ShL2& sh, float* row);

// ---- the table --------------------------------------------------------------------------------------------------------------------

// What the reader may leave out for a brick (PvBrick::flags; in its record they sit above the level: level + flags).
inline constexpr int kPvBrickOpen = 16;   // no probe of it hides anything from a point of its cells: no depth moments
inline constexpr int kPvBrickStill = 32;  // no probe of it was moved by the bake: no meta texel

struct PvBrick {
    ProbeCell at{};  // lattice coordinate of its first probe
    int level = 0;
    int flags = 0;                                         // kPvBrickOpen, kPvBrickStill
    std::array<std::int32_t, kProbeBrickProbes> blocks{};  // atlas block of each probe, -1 = none
};

struct PvTable {
    int rootLevel = 0;          // a root cell is the box of a brick of this level
    ProbeCell origin{};         // lattice coordinate of root cell [0, 0, 0]
    std::array<int, 3> dims{};  // root cells per axis, zeros when there is no brick
    std::vector<float> texels;  // four floats a texel: the root grid, then nodes, bricks and lists
    ProbeCell lo{}, hi{};       // lattice box of the bricks, grown by the reach of the coarsest one
    int bricks = 0, lists = 0;  // records written
    bool empty() const { return dims[0] == 0; }
};

// Pure function of the bricks (which do not overlap) and `maxLevel`, the level of the volume's coarsest brick.
PvTable build_probe_table(const std::vector<PvBrick>& bricks, int maxLevel);
// The texel of the record of the leaf that holds lattice point (x, y, z), 0 when there is nothing there. As the shader walks it.
int probe_table_find(const PvTable& table, double x, double y, double z);

// ---- reading, as the shader does it ---------------------------------------------------------------------------------------------

// The texels of an atlas block, for the twin of the shader.
class PvBlocks {
public:
    virtual ~PvBlocks() = default;
    // Texel (x, y) of block `block`, four floats.
    virtual const float* texel(int block, int x, int y) const = 0;
};

struct PvSample {
    ShL2 sh;
    float coverage = 0.0f;
    float spacing = 0.0f;
    int probes = 0;  // probes read
};

// The light of one volume at `p`, read through the table and the blocks exactly as fa_pv_volume of mesh_common.glsl reads it.
// `normal` null: no bias and no backface weight, which is sample_probe_volume.
PvSample probe_table_sample(const PvTable& table, const PvBlocks& blocks, float minSpacing, float maxDistance, Vec3 p,
                            const Vec3* normal = nullptr, const Vec3* view = nullptr);

struct PvVolumeView {
    const PvTable* table = nullptr;
    float minSpacing = 1.0f, maxDistance = 30.0f, intensity = 1.0f;
};

// Several volumes, as fa_pv of mesh_common.glsl reads them and probe_light_at combines them: the finest brick at the point first (of
// two as fine, the first volume), each taking its coverage of what the ones before left. `sh` is normalized by `coverage`.
PvSample probe_tables_sample(const std::vector<PvVolumeView>& volumes, const PvBlocks& blocks, Vec3 p,
                             const Vec3* normal = nullptr, const Vec3* view = nullptr);

// ---- residency ------------------------------------------------------------------------------------------------------------------

enum class PvDetail : std::uint8_t { None, Coarse, Fine };

// A cell of the residency: the box of a brick of the coarse level, with the bricks of one part of a volume that lie in it.
struct PvCell {
    ProbeCell at{};
    std::vector<std::uint32_t> bricks;                     // of the part
    std::vector<std::uint32_t> fine;                       // their probes, unique and valid
    std::vector<std::uint32_t> coarse;                     // the probes of the coarse brick (valid)
    std::array<std::int32_t, kProbeBrickProbes> corner{};  // the coarse brick: probe of each point, -1 = none
    int level = 0;        // of the coarse brick: the cell is one brick of that level across
    bool single = false;  // the cell is one brick of its own level, so coarse and fine are the same
    Vec3 lo, hi;
    PvDetail target = PvDetail::None, held = PvDetail::None, shown = PvDetail::None;
};

// What one chunk of a streamed volume's file brought, made ready for the residency by the job that read it.
struct PvPart {
    ProbeVolumeData data;
    std::vector<PvCell> cells;
    std::vector<float> sight;  // probe_sight of the data
};
// Per probe: how far it sees in every direction, the smallest mean of its depth moments (of maxDistance, 1 = nothing near).
std::vector<float> probe_sight(const ProbeVolumeData& data);
std::shared_ptr<PvPart> prepare_probe_part(ProbeVolumeData data, int coarseLevel);

// The coarse level of volumes of which only the header and the directory are read (and of whole ones beside them): the finest
// whose probes are a quarter of the pool at most, a level holding an eighth of the one below. It depends on the file and the
// pool alone, never on which chunks happen to be in.
int probe_coarse_level(const std::vector<ProbeVolumeData>& volumes, int pool);
int probe_coarse_level(const std::vector<const ProbeVolumeData*>& volumes, int pool);

// One pointer per volume, in order.
std::vector<const ProbeVolumeData*> probe_volume_refs(const std::vector<ProbeVolumeData>& volumes);

// Which cells of the loaded volumes hold blocks, and which block each probe has. A volume is one TABLE and one or more PARTS:
// the whole volume, or one for each chunk of its file that is in.
class PvResidency {
public:
    // Every volume of a set as one whole part each (part i is volume i), nothing resident. The volumes must outlive this.
    // `live` (one per volume, or empty): the volumes whose blocks are captured while the game runs, not uploaded.
    void reset(const std::vector<ProbeVolumeData>& volumes, int pool, const std::vector<std::uint8_t>& live = {});
    void reset(const std::vector<const ProbeVolumeData*>& volumes, int pool,
               const std::vector<std::uint8_t>& live = {});
    // `tables` volumes and no part yet (add_part).
    void reset_streamed(int tables, int pool);
    // A part of volume `table`: `data`, `cells` and `sight` (prepare_probe_part), which `owner` keeps alive. Returns the part's
    // number.
    int add_part(int table, const ProbeVolumeData* data, std::vector<PvCell> cells, std::vector<float> sight,
                 std::shared_ptr<const void> owner, bool live = false);
    // A whole volume as a part of table `table`, without a copy of it: `data` must outlive the part. `coarse`: the coarse
    // level of the set (probe_coarse_level).
    int add_whole(int table, const ProbeVolumeData& data, int coarse, bool live = false);
    // Gives a part's blocks back and forgets it.
    void remove_part(int part);
    void clear();

    // What every cell should be, by the distance of its box to the nearest of `eyes` (a cell that is fine now counts as nearer,
    // so it does not flip): the coarse brick of every cell first, then whole cells, nearest first, while they fit.
    void plan(const std::vector<Vec3>& eyes);
    // Releases what the plan drops, then gives blocks to what it adds, `budget` uploads at most. A cell shows its new detail once
    // all its probes are up. `uploads` gets (volume, probe of the part, slot, part). `coarse`: uploads the first pass, the
    // coarse level of the cells that show nothing, may take besides `budget` (what was just loaded or streamed in).
    struct Upload {
        int volume = 0;
        std::uint32_t probe = 0;
        int slot = 0;
        int part = 0;  // whose data the probe is in (data(part)); the volume's own number after reset()
    };
    // A probe of a live part that gets a block is listed once, so the capture of that block starts anew; it takes
    // nothing of the budget, and a cell shows it only once captured() has been told.
    void step(int budget, std::vector<Upload>& uploads, int coarse = 0);

    // The block of this probe of a live part holds a capture. False when the probe has no block.
    bool captured(int part, std::uint32_t probe);
    // The blocks a cell that shows nothing waits for before it can show its coarse level.
    void urgent(std::vector<int>& slots) const;
    bool live(int part) const { return parts_[std::size_t(part)].live; }

    std::uint64_t version() const { return version_; }                               // changes with what is shown
    std::uint64_t version(int table) const { return shownAt_[std::size_t(table)]; }  // with what that table shows
    bool settled() const;  // every cell shows what the plan asks
    // The bricks volume `table` shows. Cells of two parts with one box (a coarse cell across a world cell's border) show the
    // fine bricks of both, or one coarse brick with the corners of both: the bricks never overlap.
    std::vector<PvBrick> shown(int table) const;
    // The box of the bricks of the parts of a table that are in; false when there is none.
    bool bounds(int table, Vec3& lo, Vec3& hi) const;

    int pool() const { return pool_; }
    int used() const { return used_; }
    int tables() const { return tables_; }
    int table_of(int part) const { return parts_[std::size_t(part)].table; }
    const ProbeVolumeData& data(int part) const { return *parts_[std::size_t(part)].data; }
    std::size_t cells() const;
    std::size_t cells_at(PvDetail d) const;
    // The slots in use of one volume, ascending.
    std::vector<int> slots(int table) const;
    int slot_of(int part, std::uint32_t probe) const;

private:
    struct Part {
        int table = -1;  // -1: a free entry
        const ProbeVolumeData* data = nullptr;
        std::shared_ptr<const void> owner;
        std::vector<PvCell> cells;
        std::vector<float> sight;         // probe_sight
        std::vector<std::uint16_t> refs;  // cells that hold each probe
        std::vector<std::int32_t> slot;   // -1 = none
        std::vector<std::uint8_t> up;     // 1: its block has been given out (uploaded); 2: a live one is captured
        bool live = false;
    };
    const std::vector<std::uint32_t>& probes_of(const PvCell& c, PvDetail d) const;
    void release(Part& v, const std::vector<std::uint32_t>& probes);
    int acquire();

    std::vector<Part> parts_;
    std::vector<int> freeParts_;
    int tables_ = 0;
    std::vector<std::pair<int, int>> order_;  // (part, cell), nearest first
    std::vector<int> free_;                   // free slots, the next one last
    int pool_ = 0, used_ = 0;
    std::uint64_t version_ = 1;
    std::vector<std::uint64_t> shownAt_;  // per table: version_ at its last change
    std::vector<Vec3> plannedFor_;
    bool planned_ = false;
};

}  // namespace fa::render
