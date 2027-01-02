// M126.2: probe volumes (the ProbeVolume component, docs/rendering/RENDERING_PROBE_VOLUMES.md): bricks of 4x4x4 probes that are
// dense near the static geometry and sparse in the air, their placement, their bake, their part of the .probes file and reading
// them on the CPU. No GPU here.
//
// The lattice is aligned with the world and pure integers: a probe sits at (n + kProbeLatticeShift) * minSpacing on every axis,
// for a whole number n (its lattice coordinate). A brick of level L has a probe every 2^L lattice steps and spans 3 * 2^L of them;
// its first probe is at a multiple of 3 * 2^L. So the bricks of a level tile space, the eight bricks of level L - 1 tile one of
// level L, and the probes two bricks share have the same coordinate (they are one probe, stored once).
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/lightmap_bake.h"

namespace fa {

constexpr int kProbeBrickSide = 4;  // probes per axis of a brick
constexpr int kProbeBrickProbes = 64;
constexpr int kProbeBrickCells = 3;                // cells per axis of a brick
constexpr int kMaxProbeLevel = 6;                  // maxSpacing is at most minSpacing * 2^6
constexpr std::uint32_t kMaxVolumeProbes = 65536;  // of one volume
constexpr std::uint32_t kMaxVolumeBricks = 4096;   // of one volume
constexpr std::uint32_t kMaxProbeVolumes = 64;     // of one scene
constexpr std::size_t kMaxProbeHours = 12;         // sets of light of one volume
constexpr float kProbeLatticeShift = 0.375f;       // where the lattice starts, in minSpacing: floors and walls miss it
constexpr float kProbeMoveLimit = 0.45f;           // how far a probe inside geometry may be moved, in its cells
constexpr int kProbeDepthTexels = 8;               // the octahedral depth map of a probe, as gi.h's
constexpr int kProbeDepthFloats = 2 * kProbeDepthTexels * kProbeDepthTexels;  // mean distance, mean squared distance

using ProbeCell = std::array<std::int32_t, 3>;  // a lattice coordinate

// The order of probes and bricks: by z, then y, then x.
inline bool probe_cell_less(const ProbeCell& a, const ProbeCell& b) {
    if (a[2] != b[2]) return a[2] < b[2];
    if (a[1] != b[1]) return a[1] < b[1];
    return a[0] < b[0];
}

// ---- placement ----------------------------------------------------------------------------------------------------------------------

// The number of doublings from minSpacing to maxSpacing (0..6). An error says which spacing is wrong and names the two valid ones
// next to it.
Result<int> probe_volume_levels(float minSpacing, float maxSpacing);

struct ProbeBrick {
    ProbeCell at{};  // lattice coordinate of its first probe
    std::uint8_t level = 0;
    std::array<std::uint32_t, kProbeBrickProbes> probes{};  // x fastest, then y, then z
};

struct ProbeBrickLayout {
    float minSpacing = 1.0f;
    int maxLevel = 0;                   // the level of the coarsest bricks
    int finestLevel = 0;                // the finest level the limits allow: above 0 when minSpacing did not fit
    std::vector<ProbeBrick> bricks;     // sorted by first probe (z, y, x), then level
    std::vector<ProbeCell> probes;      // lattice coordinate of each probe, sorted by (z, y, x)
    std::vector<std::uint8_t> levels;   // the finest level of the bricks that use each probe
    std::vector<std::string> warnings;  // what the caller should be told (never a silent cut)

    float spacing(int level) const { return minSpacing * float(1 << level); }
    // Where a lattice coordinate is in the world.
    Vec3 position(const ProbeCell& c) const;
};

struct ProbePlacement {
    float minSpacing = 1.0f;
    float maxSpacing = 8.0f;
    float density = 1.0f;      // a brick splits while a triangle is within density of its own cells
    bool fitReceivers = true;  // true: the box is the receivers' grown by one coarse cell, boxMin / boxMax are ignored
    Vec3 boxMin{}, boxMax{};   // the volume's box in the world, when fitReceivers is false
    // Three corners per triangle of the static geometry that receives light. Triangles with a corner that is not finite are
    // left out (and counted in a warning).
    std::vector<Vec3> triangles;
};

// Places the bricks of one volume: pure function of the input (the same result with any thread count and any order of the
// triangles). A volume that would pass the limits gets coarser finest bricks, with a warning that names the spacing that fits;
// an error when even the coarsest level does not fit, or the input cannot be used (with a hint).
Result<ProbeBrickLayout> place_probe_bricks(const ProbePlacement& placement);

// ---- the baked volume ----------------------------------------------------------------------------------------------------------------

// Where the sky of the bake came from, so a reader can follow it (the sky part is applied when the light is read).
enum class ProbeSkySource : std::uint8_t { None, Ambient, Gradient, Environment };

// One chunk of a volume in the file: the bricks whose centre lies in one world cell, with the probes they use. Self-contained.
struct ProbeChunkInfo {
    std::int32_t cell[2] = {0, 0};  // the world cell (x, z); 0, 0 when the scene is not streamed
    std::uint32_t bricks = 0, probes = 0;
    std::uint64_t offset = 0, size = 0;  // bytes of the file
    std::uint64_t checksum = 0;          // lightmap_hash_bytes of those bytes
};

// A brick near a point that no brick holds: where its light is taken, and how much of it is left that far away.
struct ProbeNearBrick {
    std::int32_t brick = -1;
    Vec3 nearest;         // the point of the brick's box closest to the asked one
    float weight = 0.0f;  // 1 on the box, 0 one cell of the brick (its spacing) away from it
};
constexpr std::size_t kMaxNearBricks = 8 * std::size_t(kMaxProbeLevel + 1);

struct ProbeVolumeData {
    std::string id;  // the entity
    float minSpacing = 1.0f;
    int maxLevel = 0;
    int finestLevel = 0;
    float intensity = 1.0f;     // of the component at the bake; a reader with the world uses the present one
    float maxDistance = 30.0f;  // what the depth moments are divided by
    double cellSize = 0.0;      // metres of the world cells the chunks follow, 0 = one chunk
    double cellOriginX = 0.0, cellOriginZ = 0.0;  // the corner of cell [0, 0]
    bool skySeparate = true;  // `sky` holds how much sky each probe sees and the light leaves the sky out
    bool linear = true;       // the colour space the scene's colours were converted to
    ProbeSkySource skySource = ProbeSkySource::None;
    ShL2 bakedSky;             // the sky of the bake (its first hour) as radiance SH; Environment: at intensity 1
    std::vector<float> hours;  // the hours of the sets of light; empty = one set
    std::uint64_t hash = 0;    // of everything the bake of this volume used

    std::vector<ProbeBrick> bricks;
    std::vector<ProbeCell> cells;           // lattice coordinate of each probe
    std::vector<std::uint8_t> levels;       // finest level of the bricks that use it
    std::vector<Vec3> offsets;              // metres a probe was moved from its lattice point
    std::vector<std::uint8_t> valid;        // 0 = inside geometry: not used
    std::vector<ShL2> sh;                   // probes * sets()
    std::vector<std::array<float, 9>> sky;  // per probe, when skySeparate
    std::vector<float> depth;               // probes * kProbeDepthFloats, distance / maxDistance
    std::vector<ProbeChunkInfo> chunks;     // filled by the file decoder
    // The box of the bricks in the world, so a point far from the volume is answered without looking for one. The bake and the
    // decoder fill it (find_bounds); lo above hi = not known.
    Vec3 boundsLo{1.0f, 1.0f, 1.0f}, boundsHi{};

    std::size_t probe_count() const { return cells.size(); }
    std::size_t sets() const { return hours.empty() ? 1 : hours.size(); }
    float spacing(int level) const { return minSpacing * float(1 << level); }
    Vec3 position(std::size_t probe) const;  // in the world, with its offset
    std::size_t invalid_count() const;
    std::size_t moved_count() const;
    // True when every array has the length the probes say and every brick points at probes that exist.
    bool consistent() const;
    void find_bounds();
    // The finest brick that holds `p`, or -1. The bricks must be sorted as a layout sorts them.
    std::int32_t brick_at(Vec3 p) const;
    // The bricks within one cell of `p` (at most 8 per level), finest level first. Returns how many.
    std::size_t bricks_near(Vec3 p, std::array<ProbeNearBrick, kMaxNearBricks>& out) const;
};

// The octahedral map of the depth moments (the same one gi.h and the shader use, y up).
Vec3 probe_oct_decode(Vec2 e);
Vec2 probe_oct_encode(Vec3 direction);

// ---- the bake -----------------------------------------------------------------------------------------------------------------------

struct ProbeVolumeBakeSettings {
    float bounce = 1.0f;  // share of the light beyond the first bounce
    float backfaceTolerance = 0.25f;
    float maxDistance = 30.0f;
    bool skySeparate = true;
};

// The scene of one hour: the lights and the sky change with the hour, the geometry does not.
struct ProbeHourScene {
    float hour = 0.0f;  // 0..24
    std::vector<BakeLight> lights;
    BakeSky sky;
};

// Bakes the probes of a layout against the geometry of `scene` (its atlases are not used): tests every probe with rays, moves the
// ones inside geometry out (or flags them invalid), drops the bricks that are wholly inside closed geometry, and traces the light,
// the sky visibility and the depth moments. `hours` empty = one set from scene.lights and scene.sky; else one set per entry.
// A probe's random numbers come from its lattice coordinate and BakeSettings.seed: same input, same bytes, with any thread
// count. Fills the lattice, probes, bricks, hours and light of `out` (the caller sets id, intensity and the sky description).
// Progress and cancel as sample_probes (BakePhase::Probes, done / total in probe steps).
Result<void> bake_probe_volume(const BakeScene& scene, const std::vector<ProbeHourScene>& hours,
                               const ProbeBrickLayout& layout, const BakeSettings& settings,
                               const ProbeVolumeBakeSettings& volume, const BakeProgressFn& progress,
                               ProbeVolumeData& out);

// The lattice of a bake without its light, for a volume that is captured while the game runs: the probes moved out of
// the geometry of `scene` (or flagged invalid) and the bricks wholly inside closed geometry dropped, as bake_probe_volume
// does. The light and the depth moments are zero and no sky is kept apart. Lights, sky and atlases of `scene` are not used.
Result<ProbeVolumeData> settle_probe_volume(const BakeScene& scene, const ProbeBrickLayout& layout,
                                            const ProbeVolumeBakeSettings& volume);

// The rays a bake of this layout may trace at most (BakeSettings.maxRays is checked against it).
std::uint64_t probe_volume_ray_estimate(const ProbeBrickLayout& layout, const BakeSettings& settings,
                                        std::size_t lights, std::size_t sets);
// The bytes a volume of so many bricks and probes takes in the .probes file (chunks share probes, so a streamed scene takes a
// little more).
std::uint64_t probe_volume_file_bytes(std::size_t bricks, std::size_t probes, std::size_t sets, bool skySeparate);

// One chunk of a version 2 .probes file, alone (what a streamed world reads): `header` is the volume without its bricks and
// probes, `data` the `chunk.size` bytes at `chunk.offset`. Checks the checksum and every count before it allocates; the
// result's bricks point at its own probes. load_probe_set reads every chunk and puts them together.
Result<ProbeVolumeData> decode_probe_chunk(const ProbeVolumeData& header, const ProbeChunkInfo& chunk,
                                           const std::uint8_t* data, std::size_t size, const std::string& file);

// ---- the sky, applied when the light is read ----------------------------------------------------------------------------------------

// What a sky (radiance SH) gives through a probe's sky visibility: out[k] = sum over j of visibility[j] * m[k][j]. Built once for
// a sky.
struct ProbeSkyTransfer {
    float m[9][9][3] = {};
    ShL2 apply(const std::array<float, 9>& visibility) const;
};
ProbeSkyTransfer probe_sky_transfer(const ShL2& sky);
// The radiance SH of a gradient sky (zenith, horizon, ground) or of an equirectangular picture, times its intensity.
ShL2 probe_sky_sh(const BakeSky& sky);

// ---- reading ------------------------------------------------------------------------------------------------------------------------

// The two sets of light around an hour of the day and how far it is from the first to the second (circular over 24 hours).
struct ProbeHourBlend {
    std::size_t first = 0, second = 0;
    float t = 0.0f;
};
ProbeHourBlend probe_hour_blend(const std::vector<float>& hours, float hour);

// The present values of what a bake leaves open, for one volume (probe_volume_reads in probe_volume_world.h takes them from a
// world).
struct ProbeVolumeRead {
    ProbeHourBlend hours;
    ProbeSkyTransfer sky;  // zeros when the volume does not keep the sky apart
    float intensity = 1.0f;
    bool enabled = true;  // false: the volume lights nothing (its component is gone or off)
};
// As the volume was baked: its intensity, its first hour, the sky of the bake.
ProbeVolumeRead probe_volume_read_baked(const ProbeVolumeData& volume);

// What a volume says at a point: the light of the probes of the finest brick there, weighted by where the point is between
// them and by whether each probe sees it (the depth moments), with the sky added through `sky` when the volume keeps it
// apart. `coverage` is 0 when no probe of the brick sees the point. Where no brick holds the point, the bricks within one cell
// of it are read at their nearest point, each with a weight that grows without limit toward the brick (so next to one only
// that one counts), and the coverage falls to 0 over that cell: the light has no step at a face.
struct ProbeVolumeSample {
    ShL2 sh;
    float coverage = 0.0f;
    float spacing = 0.0f;  // of the brick; 0 when the volume has no brick there
    int probesUsed = 0;
};
ProbeVolumeSample sample_probe_volume(const ProbeVolumeData& volume, Vec3 p, const ProbeHourBlend& hours,
                                      const ProbeSkyTransfer* sky);

}  // namespace fa
