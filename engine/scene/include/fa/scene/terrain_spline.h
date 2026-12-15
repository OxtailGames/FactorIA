// A Spline that shapes a Terrain (M110, docs/BIG_WORLDS_TERRAIN.md "Terrain under a spline"): a road flattens the ground along its
// curve, a river carves a bed, with a falloff band that blends back into the original terrain, an optional splat layer painted along the
// band and (through the authoring commands) the foliage inside it cleared.
//
// The band. Every point of the curve has a half-width (half of the width of the spline's point there, interpolated in distance, or half of
// the `width` the modifier overrides it with). A terrain sample whose HORIZONTAL distance to the curve is at most that half-width gets the
// curve's height (flatten) or `depth` metres below it (carve); farther than half-width + `falloff` it is not touched at all (bit for bit);
// in between the height blends back to the original with the falloff shape (linear or smooth). Distances are measured on the ground plane
// (the curve's y is dropped), the height is the curve's y at the nearest point. The curve is taken in WORLD space (through the transform
// of the Spline's entity), the terrain's transform is honoured as terrain_sample does (moved, turned about Y, scaled).
//
// Non-destructive. A modifier is state of the terrain's TerrainHeights (TerrainHeights::splines): the list of modifiers, the pristine
// samples of every 64 x 64 tile any modifier ever touched (as TerrainPatch before-data, per plane) and a mask of the samples the modifiers
// wrote. Applying, changing or removing a modifier puts the pristine samples back where the modifiers had written them (inside the region
// it covers, never elsewhere: a sculpt or a paint stroke outside the bands stays) and applies every modifier of the region again in a fixed
// order (priority, then the spline's id), so removing a modifier restores the terrain bit for bit and the result never depends on the
// order the modifiers were added in. Work is proportional to the cells of the curve's bounding box plus the falloff (and skips blocks of
// cells far from the curve with one nearest query each). The state lives in memory for the session: a terrain saved while modified holds
// the modified samples (they become the pristine ones of the next session), and terrain.undo does not know about it. A modifier names its
// spline by id as well as by handle, so it survives the scene being loaded again.
//
// Re-applying follows the spline: terrain_splines_refresh() (the engine calls it every frame) applies a modifier again when the
// World::entity_revision of its spline or the world matrix of the spline or the terrain changed. Foliage is not part of that pass (the
// commands read and write the foliage files): see the helpers at the end.
#pragma once

#include <cstdint>
#include <map>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/foliage.h"
#include "fa/scene/spline.h"
#include "fa/scene/terrain.h"

namespace fa {

class World;

enum class TerrainSplineMode : std::int32_t { Flatten, Carve };
enum class TerrainSplineShape : std::int32_t { Linear, Smooth };

inline constexpr float kTerrainSplineMaxFalloff = 2000.0f;  // metres
inline constexpr float kTerrainSplineMaxDepth = 2000.0f;    // metres
inline constexpr int kTerrainSplineMaxModifiers = 64;       // per terrain
inline constexpr int kTerrainSplineTile = 64;               // samples per side of one pristine tile
// Pristine samples one terrain keeps for its modifiers (heights 2 bytes, splat 4 bytes per sample), checked before a tile is copied.
inline constexpr std::uint64_t kTerrainSplineMaxPristineBytes = std::uint64_t(256) << 20;

struct TerrainSplineParams {
    TerrainSplineMode mode =
        TerrainSplineMode::Flatten;  // flatten: the curve's height; carve: depth below it (never raises)
    float width =
        0.0f;  // metres of the flat band; 0 = the width of the spline's points (Spline.width, points[i].width)
    float falloff = 6.0f;  // metres of the band that blends back to the original terrain, each side
    TerrainSplineShape shape = TerrainSplineShape::Smooth;
    float depth = 1.5f;          // carve: metres below the curve's height
    int paintLayer = -1;         // a Terrain layer (0..7) painted over the flat band and its falloff; -1 = none
    float paintStrength = 1.0f;  // 0..1: how much of the layer a texel on the curve gets
    bool clearFoliage = false;   // the commands clear the foliage inside the flat band (and bring it back on remove)
    std::int32_t priority = 0;   // the modifiers of a terrain apply in ascending priority, then in entity order
};

// What a spline does to the terrain at a world (x, z): built once per modifier, queried per sample.
class TerrainSplineBand {
public:
    struct Hit {
        double distance = 0.0;   // metres on the ground plane to the nearest point of the curve
        double halfWidth = 0.0;  // metres, there
        double y = 0.0;          // world y of the curve at the nearest point
    };
    // The curve of `spline` through its entity's world matrix. Errors (that teach): no Spline, a 2D spline, fewer than 2 points.
    static Result<TerrainSplineBand> make(const World& world, Entity spline, const TerrainSplineParams& params);
    // The nearest point of the curve to the ground point (x, z).
    Hit query(double x, double z) const;
    // How much of the modifier a point at `distance` of the curve with this half-width gets: 1 inside, 0 at half + falloff.
    double weight(double distance, double halfWidth) const;
    // The most any point is away from the curve and still changed: the largest half-width + falloff.
    double reach() const { return maxHalf_ + double(params_.falloff); }
    double max_half_width() const { return maxHalf_; }
    // The ground rectangle the band can touch (curve bounds grown by reach()).
    void ground_bounds(double& minX, double& minZ, double& maxX, double& maxZ) const;
    const TerrainSplineParams& params() const { return params_; }
    const SplineCurve& curve() const { return world_; }

private:
    SplineCurve world_;   // the curve in world space
    SplineCurve ground_;  // the same with y = 0 everywhere (same distances): the nearest query is on the ground plane
    TerrainSplineParams params_;
    double maxHalf_ = 0.0;
    double boundsMin_[2] = {0, 0}, boundsMax_[2] = {0, 0};
};

// Foliage the modifier cleared in one Foliage entity: what to put back, and where.
struct TerrainSplineFoliage {
    Entity foliage = kNullEntity;
    std::string id;                      // the entity's id, for messages
    std::string file;                    // Foliage.instances the instances were taken from
    std::uint32_t originalCount = 0;     // instances in the file before
    std::vector<std::uint32_t> indices;  // ascending: where each removed instance was
    std::vector<FoliageInstance> instances;
};

struct TerrainSplineEntry {
    Entity spline = kNullEntity;
    std::string splineId;
    TerrainSplineParams params;
    std::uint64_t revision = 0;                 // World::entity_revision(spline) when it was applied
    Mat4 splineMatrix, terrainMatrix;           // the world matrices it was applied with
    TerrainRect heights;                        // the samples it covers (inclusive), empty = none
    TerrainRect splat;                          // the splat texels it covers
    std::vector<TerrainSplineFoliage> foliage;  // kept by the commands, not by terrain_splines_refresh
};

// The modifiers of one terrain and the pristine data under them.
struct TerrainSplineState {
    std::vector<TerrainSplineEntry> entries;  // application order: priority, then the spline's id
    std::map<std::uint64_t, TerrainPatch>
        pristine;  // tile key -> the samples as they were before any modifier (before == after)
    std::uint64_t pristineBytes = 0;
    // One bit per sample (row-major, `*Side` a side) of the samples some modifier wrote last: only those are put back from `pristine`, so
    // a sculpt or a paint stroke anywhere else (even inside a modifier's rectangle) is never overwritten. A sample enters the mask when a
    // modifier first writes it, and `pristine` takes its value then.
    std::vector<std::uint64_t> touchedH, touchedS;
    int touchedHSide = 0, touchedSSide = 0;
    std::string problem;  // why the last re-apply was refused (the 256 MB budget), empty when it worked
    // What the refused refresh looked at (the revisions and matrices of the splines and the terrain that had changed, the modifiers that
    // were gone, the modifiers and the bytes kept): while it is the same the refresh does not plan again, so a refusal costs one
    // check, not one per frame. A modifier added or removed, or any of those changing, tries again.
    bool refused = false;
    std::uint64_t refusedKey = 0;
    std::uint32_t refusals =
        0;  // the refreshes the budget refused (they are counted once per change, the skipped frames are not)
};

// What an apply, a remove or a dry run did.
struct TerrainSplineReport {
    TerrainRect heights;              // the samples the modifier covers (its own rectangle)
    TerrainRect splat;                // the splat texels it paints
    std::uint64_t heightSamples = 0;  // samples inside the flat band or its falloff (the ones that change)
    std::uint64_t splatTexels = 0;    // texels painted
    std::uint64_t clamped =
        0;  // samples whose height is outside Terrain.heightOffset .. + heightScale, so it is cut at the range's end
    std::uint64_t pristineBytes = 0;  // pristine data the terrain keeps afterwards
    int modifiers = 0;                // modifiers the terrain has afterwards
};

// The state of a terrain (null: it has none). A modifier whose spline entity is gone but whose id exists again (the scene was reloaded:
// the Play clone, Stop, an undo of the editor) is linked to the new entity first, here and in every function below.
const TerrainSplineState* terrain_spline_state(const World& world, Entity terrain);
// What terrain_spline_apply would do (the rectangle and the number of samples), writing nothing and keeping nothing.
Result<TerrainSplineReport> terrain_spline_plan(const World& world, Entity terrain, Entity spline,
                                                const TerrainSplineParams& params);
// Adds the modifier of `spline` to `terrain`, or replaces the one it has, and applies the modifiers of the region again. The planes it
// writes are marked dirty (the renderer and the collider follow) and the terrain entity's revision is bumped. Errors name the pointer
// of the argument and the fix; nothing changes on an error.
Result<TerrainSplineReport> terrain_spline_apply(World& world, Entity terrain, Entity spline,
                                                 const TerrainSplineParams& params);
// Takes the modifier of `spline` away and puts the pristine samples back (bit for bit) where no other modifier covers them. Only the
// samples (and splat texels) the modifiers wrote are put back (`heightSamples` of the report counts them); edits made elsewhere stay.
Result<TerrainSplineReport> terrain_spline_remove(World& world, Entity terrain, Entity spline);
// Applies again every modifier whose spline or terrain changed since it was applied (entity revision or world matrix); a modifier whose
// spline is gone (no entity has its id any more) is removed. Returns the number of terrains it wrote. Cheap when nothing changed: no curve
// is built. A re-apply the 256 MB budget refuses changes nothing and is tried again only when a spline, a matrix, the modifiers or the bytes kept differ from what the refusal saw (`TerrainSplineState::problem`).
int terrain_splines_refresh(World& world);

// ---- foliage ----

// The indices (ascending) of the instances whose ground position is inside the flat band of `band` (distance to the curve at most the
// half-width there). `foliageWorld` is the world matrix of the Foliage entity.
std::vector<std::uint32_t> terrain_spline_foliage_inside(const TerrainSplineBand& band, const Mat4& foliageWorld,
                                                         const std::vector<FoliageInstance>& instances);
// The instances of a file with `removed` (what terrain_spline_foliage_inside took out) put back where they were when the file still has
// the instances it had (count = originalCount - removed); else after the others.
std::vector<FoliageInstance> terrain_spline_foliage_restore(const std::vector<FoliageInstance>& current,
                                                            const TerrainSplineFoliage& removed);

}  // namespace fa
