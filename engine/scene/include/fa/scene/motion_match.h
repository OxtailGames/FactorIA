// Motion matching (M115.5, docs/animation/ANIMATION_3D_MOTION.md, "Motion matching"): the search that picks, in a motion database
// (anim3d_motion_db.h), the row whose features are closest to a query, and the system that runs it for every MotionMatcher
// component. The search is a pure function (no clock, no random numbers) so a test and the system give the same answer: ties go
// to the lower index (the row now playing keeps a tie).
//
// THE COST. Every dimension of a row is divided by the database's `scale` (its standard deviation), so metres, speeds and angles
// count alike. A part (trajectory 12 dimensions, feet 12, hips 3) costs its weight times the MEAN of the squared normalised
// differences of its dimensions, so a part with few dimensions is not drowned by one with many; the cost of a row is the sum of the
// three. A row whose clip cannot play on is not a candidate, and neither are the rows right next to the one now playing.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <string_view>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/anim3d_motion_db.h"
#include "fa/scene/world.h"

namespace fa {

// How much each part of the feature counts (MotionMatcher.weights; 1 for a part the JSON does not name).
struct MotionWeights {
    float trajectory = 1.0f;
    float feet = 1.0f;
    float hips = 1.0f;
};

struct MotionMatch {
    int index = -1;  // the row of MotionDb::entries, -1 = nothing found (an empty database, or no row can be played)
    float trajectory = 0.0f;  // the weighted cost of each part for that row
    float feet = 0.0f;
    float hips = 0.0f;
    float total = 0.0f;  // their sum
    float currentTotal =
        -1.0f;             // the weighted cost of the row `current` (-1 when there was none): what staying would cost
    std::size_t rows = 0;  // how many rows were weighed (the cost of the search): the rows that could be chosen
};

// What the search may skip or prefer.
struct MotionSearchOptions {
    std::optional<int> current;  // the row now playing (the search may keep it when it ties)
    // The row now playing counts as its cost times this (0..1): below 1 a row must be that much better to win, so the choice does
    // not flicker between two near-equal rows. The costs reported are the real ones.
    float stayFactor = 1.0f;
    // A row of a clip that does not loop is skipped when less than this many seconds of its clip remain (it could not play that long).
    float playableSeconds = 0.0f;
    bool allowMirrored = true;  // false skips the rows flagged `mirrored`
    // The rows of the same clip and side within this many frames of `current` (other than `current` itself) are skipped: they are the
    // place the character already is.
    int neighbourFrames = 3;
};

// The row of `db` with the lowest weighted cost against `query`: a brute force over the rows that stops weighing a row as soon as it
// cannot beat the best so far. A weight that is not a number counts 1 (the default), a negative one counts 0 (the part is ignored)
// and one above 1,000,000 counts 1,000,000; a dimension of `query` that is not finite counts 0, a `scale` that is not positive as 1. The same inputs give the same row on every machine.
MotionMatch motion_match_search(const MotionDb& db, const MotionFeature& query, const MotionWeights& weights,
                                const MotionSearchOptions& options);
MotionMatch motion_match_search(const MotionDb& db, const MotionFeature& query, const MotionWeights& weights,
                                std::optional<int> current = std::nullopt);

// Reads a *.motiondb.json through fa::fs, cached per path (the same file gives the same pointer). `generation` (may be null) receives a
// number that is new whenever the file's CONTENT changed, so a matcher can tell its rows no longer index it. A file whose size and time
// are the ones of the cached copy is not read again, except while its time is still within the coarsest time step of a file system
// (2 s on FAT, 15.6 ms on NTFS) of the moment it was read: a rewrite of the same size inside that step is seen by its content hash. A
// write that leaves the content as it was keeps the generation. `engineTime` (simulated seconds, World::time(); negative = not given)
// limits the check to one per second per path: a call less than a second after the last check of the path answers from the cache with no
// file access at all. A time that went back (another world) checks.
Result<std::shared_ptr<const MotionDb>> load_motion_db(std::string_view path, std::uint64_t* generation = nullptr,
                                                       double engineTime = -1.0);
void clear_motion_db_cache();
// How many times load_motion_db looked at a file's size and time (`checks`) and read it (`reads`) since the program began, for tests and
// for a game that wants to know what its matchers cost.
struct MotionDbCacheStats {
    std::uint64_t checks = 0;
    std::uint64_t reads = 0;
};
MotionDbCacheStats motion_db_cache_stats();
// The matchers whose database and model are the same share one MotionMatcherCache (the clips bound to the bones, the row order); it
// lives while a matcher uses it. How many are alive now.
std::size_t motion_matcher_shared_caches();
// Whether a foot pinned in world space can stay pinned when the leg, in the model's units, misses its place by `modelError` metres of the
// model: the error in world units (the entity's matrix scales it, by its largest axis) must stay within 4 cm, and a matrix or an error that is not finite
// never holds.
bool motion_foot_lock_holds(float modelError, const Mat4& entityMatrix);

// The name of the bone on the other side of the body, which a mirrored row swaps with this one, "" when the name marks no side. A side
// is `l`, `r`, `left` or `right` in any case: at the end after `_`, `.` or `-` (arm_l, Arm.R, Hand_Left), or at the start as a word
// (LeftArm, left_arm, mixamorig:RightLeg). The answer keeps the case style of the name (ARM_L gives ARM_R, LeftArm gives RightArm).
std::string motion_other_side_name(const std::string& name);

// What the matcher of `e` is doing, for the command anim3d.motion_debug and the editor's Animation panel (the numbers are rounded to
// 4 decimals). An object with: entity, position (world), database, footLock, ready (a row is playing), steps, searches, jumps, rowsVisited, cost
// {trajectory, feet, hips, total} of the last search, and, once the database loads, rows, playing {row, clip, clipIndex, frame, time,
// duration, mirrored, tags}, desired {velocity, facing, trajectory: [{t, local: [x, z], world: [x, y, z], facing}]} (the path the
// matcher asked the database for), matched {trajectory} (the path of the playing row: where its clip goes from here, in the heading
// of the entity), recentJumps [{step, from, fromClip, to, toClip, cost, stayCost}] (the last 8, oldest first) and feet [{foot, contact,
// pinned, weight, target}] (the foot lock). `error` (the database does not load) or `hint` say why `ready` is false. An Error when `e`
// has no MotionMatcher.
Result<Json> motion_match_debug(World& world, Entity e);

// The system: every fixed step, right after the Animators (update_animators) and before the root motion is applied
// (apply_root_motion) and the IK3D solvers, for every MotionMatcher on an entity with an Animator that has a skinned model. It
// searches the database every `searchInterval` seconds (at once when the wanted path is far from the one the playing frame has),
// plays the row it chose on from its frame, blends every jump as an inertial offset, writes the pose into the Animator (rt.pose and
// the palettes) and, with Animator.rootMotion on, the movement of the playing clip into Animator.rootDelta / rootYawDelta. With MotionMatcher.footLock a foot the playing clip
// rests on the ground (its `contacts`) is pinned in world space with the IK3D two-bone solver until the contact ends, then released over 0.15 s (at once, and pinned again where the foot is, when the leg cannot reach its place any longer).
void update_motion_matchers(World& world, float dt);

}  // namespace fa
