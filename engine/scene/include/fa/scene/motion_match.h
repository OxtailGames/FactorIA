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
#include <string_view>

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
// cannot beat the best so far. A weight that is negative or not a number counts as 0 (the part is ignored), a dimension of `query`
// that is not finite as 0, a `scale` that is not positive as 1. The same inputs give the same row on every machine.
MotionMatch motion_match_search(const MotionDb& db, const MotionFeature& query, const MotionWeights& weights,
                                const MotionSearchOptions& options);
MotionMatch motion_match_search(const MotionDb& db, const MotionFeature& query, const MotionWeights& weights,
                                std::optional<int> current = std::nullopt);

// Reads a *.motiondb.json through fa::fs, cached per path and modification time (the same file gives the same pointer). `generation`
// (may be null) receives a number that is new whenever the file was read again, so a matcher can tell its rows no longer index it.
Result<std::shared_ptr<const MotionDb>> load_motion_db(std::string_view path, std::uint64_t* generation = nullptr);
void clear_motion_db_cache();

// The system: every fixed step, right after the Animators (update_animators) and before the root motion is applied
// (apply_root_motion) and the IK3D solvers, for every MotionMatcher on an entity with an Animator that has a skinned model. It
// searches the database every `searchInterval` seconds (at once when the wanted path is far from the one the playing frame has),
// plays the row it chose on from its frame, blends every jump as an inertial offset, writes the pose into the Animator (rt.pose and
// the palettes) and, with Animator.rootMotion on, the movement of the playing clip into Animator.rootDelta / rootYawDelta.
void update_motion_matchers(World& world, float dt);

}  // namespace fa
