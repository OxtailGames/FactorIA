// Light probes (M73.4d, docs/design/ARCHITECTURE_BAKING.md, "Light probes and mixed lights"): the baked spherical harmonics of the light at points of the scene, that a
// moving object (one with no lightmap of its own) reads as its ambient light. GPU-free: the layout of the probes of a LightProbeGroup, the file
// lightmap.bake writes next to the lightmap pages, and the CPU interpolation the renderer uses per mesh.
//
// The file `<stem>.lightmap.<hash8>.probes` (little endian, whatever the machine): u32 magic "FAPR", u32 version, u32 groups, u32 probes; per
// group u32 kind (0 grid, 1 points), u32 first, u32 count, u32 nx, ny, nz, f32 spacing, f32 origin x, y, z, u32 id length, the id bytes;
// then per probe 3 f32 (position), per probe 27 f32 (nine RGB coefficients of ShL2, radiance), per probe one byte (1 = valid).
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/lightmap_bake.h"
#include "fa/scene/probe_volume.h"

namespace fa {

struct LightProbeGroup;
class World;

inline constexpr int kMaxProbesPerGroup = 16384;  // grid probes of one LightProbeGroup
inline constexpr int kMaxProbePoints = 256;       // single points of one LightProbeGroup
inline constexpr int kMaxProbes = 65536;          // probes of a scene
inline constexpr int kMaxProbeGroups = 4096;
inline constexpr float kProbePointRadius = 5.0f;               // metres a single probe reaches
inline constexpr std::uint32_t kProbeFileMagic = 0x52504146u;  // "FAPR"
inline constexpr std::uint32_t kProbeFileVersion = 1;          // groups only
inline constexpr std::uint32_t kProbeVolumeFileVersion = 2;    // groups and ProbeVolumes

enum class ProbeGroupKind : std::int32_t { Grid = 0, Points = 1 };

// One group of probes of a baked set. The probes of a grid run x fastest: index = first + (iz * ny + iy) * nx + ix, at origin + (ix, iy, iz) * spacing
// (an axis with count 1 sits at origin). The grid is centred on the box of the component, so its span is (count - 1) * spacing on each axis.
struct ProbeGroup {
    std::string id;  // the entity's id
    ProbeGroupKind kind = ProbeGroupKind::Grid;
    std::int32_t first = 0, count = 0;
    std::int32_t nx = 1, ny = 1, nz = 1;
    float spacing = 1;
    Vec3 origin{};
};

// The box a group's probes can light: a point outside it gets nothing from the group.
struct ProbeBounds {
    Vec3 lo{}, hi{};
};

struct ProbeSet {
    std::vector<ProbeGroup> groups;
    std::vector<Vec3> positions;
    std::vector<ShL2> sh;             // empty before the bake; else one per position (zeros for an invalid probe)
    std::vector<std::uint8_t> valid;  // empty before the bake; else 1 = usable, 0 = inside geometry
    // One box per group, made by add_probe_group and decode_probe_set; probe_light_at skips a group whose box does not hold the
    // point. A set built by hand (groups and positions pushed directly) has none and is read without it; call build_bounds()
    // after changing groups or positions.
    std::vector<ProbeBounds> bounds;
    std::vector<ProbeVolumeData> volumes;  // the baked ProbeVolumes (fa/scene/probe_volume.h), sorted by id
    std::size_t size() const { return positions.size(); }     // of the groups' probes; the volumes count their own
    bool any() const { return baked() || !volumes.empty(); }  // something here lights objects
    bool baked() const {
        return !positions.empty() && sh.size() == positions.size() && valid.size() == positions.size();
    }
    std::size_t invalid_count() const;
    void build_bounds();  // rebuilds `bounds` for every group
};

// Appends the groups of a LightProbeGroup component whose entity is at `worldPosition`: the grid (unless `grid` is false) and the points. Errors
// name the field (/size, /points/3) and what to change: a count over kMaxProbesPerGroup, a bad point, more than kMaxProbes in the set.
Result<void> add_probe_group(ProbeSet& set, const std::string& entityId, const LightProbeGroup& component,
                             Vec3 worldPosition);

// The probes the scene asks for now: the LightProbeGroups of the active entities, in id order, each through add_probe_group (what
// lightmap.bake bakes, and what the stale check compares a baked set with).
Result<void> collect_probe_groups(World& world, ProbeSet& set);

// The files. `file` only names it in errors. decode checks every count against the size before it allocates anything.
std::vector<std::uint8_t> encode_probe_set(const ProbeSet& set);
Result<ProbeSet> decode_probe_set(const std::uint8_t* data, std::size_t size, const std::string& file);
Result<ProbeSet> load_probe_set(const std::string& path);  // a project path, through fa::fs

// The same file in parts, as a streamed world reads it: its header and directory first, then one chunk at a time. A
// directory is a ProbeSet with the groups whole and each volume with its header and `chunks`, without bricks or probes.
// probe_header_bytes says how many bytes of a file of `fileBytes` hold it, from its first kProbeFilePrefixBytes (or all of
// a shorter file); decode_probe_directory takes those bytes (more are ignored) and checks that every chunk lies inside the
// file and has the size its counts give, not what is in it: decode_probe_chunk and load_probe_chunk check the checksum.
inline constexpr std::size_t kProbeFilePrefixBytes = 28;
Result<std::uint64_t> probe_header_bytes(const std::uint8_t* data, std::size_t size, std::uint64_t fileBytes,
                                         const std::string& file);
Result<ProbeSet> decode_probe_directory(const std::uint8_t* data, std::size_t size, std::uint64_t fileBytes,
                                        const std::string& file);
Result<ProbeSet> load_probe_directory(const std::string& path);  // a project path; reads the header and directory only
// Chunk `index` of a volume of a directory, read from its own bytes of the file and no others.
Result<ProbeVolumeData> load_probe_chunk(const std::string& path, const ProbeVolumeData& volume, std::size_t index);

// What a point of the world receives: the interpolated radiance SH of the probes around it and how much of it the probes cover.
struct ProbeLight {
    ShL2 sh;  // weighted mean of the covering probes; zeros when coverage is 0
    float coverage =
        0;  // 0 = no probe reaches the point (use the sky's ambient), 1 = fully inside the probes; in between it blends
    int probesUsed = 0;  // probes that contributed (grid corners and points with a non-zero weight)
};
// ProbeVolumes come first (the finer one where two overlap, and LightProbeGroups fill what they do not cover): `reads` is one
// entry per set.volumes with their present intensity, hour and sky (probe_volume_reads, fa/scene/probe_volume_world.h); null
// reads them as baked, which works it out on every call (pass reads when reading many points).
// In the groups: trilinear in each grid (corners that are invalid are skipped and the rest renormalised, the coverage falls where too little is left), a
// fade over one spacing outside a grid's box, single points with weight (1 - d / radius)^2. Deterministic and continuous in `p`.
ProbeLight probe_light_at(const ProbeSet& set, Vec3 p, const std::vector<ProbeVolumeRead>* reads = nullptr);

// The group of `in` that `g` (a group of the set `of`) matches: same id and kind and the same layout (a grid: counts, spacing,
// origin; points: the count and every position within 1 mm). Null when there is none: with `in` the baked set and `of` the scene's
// (collect_probe_groups), the scene's group was edited after the bake or is new; the other way round, the baked group is stale.
const ProbeGroup* find_same_probe_group(const ProbeSet& in, const ProbeSet& of, const ProbeGroup& g);

// 64-bit hash of the SH and coverage a point gets, quantised to 1/1024 (a non-finite value is clamped), so equal light gives an equal key (batching, caches). 0 for coverage 0.
std::uint64_t probe_light_key(const ProbeLight& light);

}  // namespace fa
