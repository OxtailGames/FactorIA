// The signed distance field of a mesh (docs/design/ARCHITECTURE_SOFTWARE_RAYS.md, "The field of a mesh"): what a GPU without
// ray-tracing hardware traces instead of the triangles. Made from positions and indices, on any thread, with no wall clock and no
// random numbers: the same mesh and settings give the same field on the same machine.
//
// Layout: a grid of cubic voxels over the mesh's box with a margin, cut in bricks of 7 voxels (8 x 8 x 8 samples, the last one
// shared with the next brick, so one brick answers its own trilinear lookups). Only bricks near the surface keep samples (8 bits
// each over +-8 voxels); everywhere else the coarse level, one 16-bit sample per brick corner, gives a lower bound. Every value is
// rounded down, so a trace never steps further than the true distance allows (mesh_sdf_hit_distance).
#pragma once

#include <atomic>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa {

struct MeshGeometry;

namespace sdf {

inline constexpr int kBrickCells = 7;    // voxels per brick and axis
inline constexpr int kBrickSamples = 8;  // samples per brick and axis
inline constexpr int kBrickSize = kBrickSamples * kBrickSamples * kBrickSamples;
inline constexpr float kRangeVoxels = 8.0f;    // a brick sample holds -8 .. +8 voxels
inline constexpr float kBandVoxels = 2.0f;     // a brick keeps samples when the surface is this near
inline constexpr float kPaddingVoxels = 2.0f;  // the grid extends this far past the mesh's box
// A trace hits where the sampled distance is at most kHitVoxels voxels, and otherwise steps by the sample minus kErrorVoxels
// (at least kMinStepVoxels). Trilinear sampling of a distance overestimates it by at most sqrt(3) / 2 voxels, so with
// kHitVoxels >= kErrorVoxels + kMinStepVoxels no surface is stepped over. The price: surfaces are about one voxel thick.
inline constexpr float kHitVoxels = 1.0f;
inline constexpr float kErrorVoxels = 0.87f;
inline constexpr float kMinStepVoxels = 0.13f;

// The import setting "distanceField" of a model (assets.json): "auto" (static meshes of at least kAutoMinSize metres),
// "on" (whatever its size) or "off" (the mesh is not in the field world).
enum class Mode : std::uint8_t { Auto, On, Off };
inline constexpr float kAutoMinSize = 0.5f;
// Reads it from a model's import settings; an unknown value is Auto, with `warning` saying what was wrong.
Mode mode_of(const Json& importSettings, std::string* warning = nullptr);

struct BuildParams {
    float targetVoxel = 0.05f;  // the voxel asked for, in the mesh's own units
    int minCells = 16;          // voxels along the longest side: at least, and at most (the resolution cap)
    int maxCells = 128;
    int maxBricks = 2048;            // stored bricks; a mesh that needs more gets larger voxels
    float boundaryFraction = 0.05f;  // more open edges than this: the mesh is two-sided (no inside)
};

struct TraceHit {
    float t = 0.0f;
    int steps = 0;
};

struct MeshSdf {
    float voxel = 0.0f;
    Vec3 origin{};         // the position of the grid's first sample, mesh space
    int bricks[3]{};       // bricks per axis
    bool twoSided = false;  // open or thin: the field is unsigned
    // Per brick (x fastest): the brick's slot in `data`, or -1 (no samples, outside) or -2 (no samples, inside).
    std::vector<std::int32_t> index;
    float coarseRange = 0.0f;            // the largest coarse distance
    std::vector<std::uint16_t> coarse;   // (bricks + 1)^3 unsigned distances at the brick corners, 0 .. coarseRange
    std::vector<std::uint8_t> data;      // kBrickSize samples per stored brick (x fastest)

    std::size_t brick_count() const { return data.size() / kBrickSize; }
    std::size_t bytes() const { return index.size() * 4 + coarse.size() * 2 + data.size(); }
    Vec3 size() const;  // of the grid, mesh units
    // The signed distance from p to the surface as stored (negative inside a closed mesh; never negative for a two-sided
    // one). Outside the surface it is at most kErrorVoxels voxels too large, and smaller than the truth far from it; inside,
    // only the sign is to be relied on. Outside the grid: the distance to the grid plus its padding.
    float sample(Vec3 p) const;
    Vec3 gradient(Vec3 p) const;  // the normalised direction away from the surface; zero where the field is flat
    // Sphere-traces from `origin` along the unit vector `dir`: the first point within kHitVoxels of the surface, no further than
    // tmax. A ray that runs out of steps counts as a hit where it stands (it is grazing a surface).
    bool trace(Vec3 from, Vec3 dir, float tmax, TraceHit& hit, int maxSteps = 128) const;
};

// Builds the field of a triangle list (three indices per triangle). `cancel` is looked at between bricks. Fails, saying why,
// when there is no triangle with an area, an index is out of range, a position is not finite or the build was cancelled.
Result<MeshSdf> build(const std::vector<Vec3>& positions, const std::vector<std::uint32_t>& indices,
                      const BuildParams& params = {}, const std::atomic<bool>* cancel = nullptr);
// The same for a loaded mesh: the triangles of mirrored glTF nodes are turned round first.
Result<MeshSdf> build(const MeshGeometry& mesh, const BuildParams& params = {},
                      const std::atomic<bool>* cancel = nullptr);

// ---- the cache file (.factoria/cache/sdf) ----

inline constexpr std::uint32_t kFileVersion = 1;
std::string serialize(const MeshSdf& field);
// Checks every count against the size of `bytes` before anything is allocated; a damaged, foreign or older file is an error.
Result<MeshSdf> deserialize(std::string_view bytes);
// The file of the field of this geometry built with these settings (the name is a hash of both).
std::string cache_path(const MeshGeometry& mesh, const BuildParams& params);
// The cached field, or the built one, written for the next time (a write that fails is logged once and ignored). Null with a
// log line when the mesh cannot have a field.
std::shared_ptr<const MeshSdf> load_or_build(const MeshGeometry& mesh, const BuildParams& params,
                                             const std::atomic<bool>* cancel = nullptr, bool useCache = true);

}  // namespace sdf
}  // namespace fa
