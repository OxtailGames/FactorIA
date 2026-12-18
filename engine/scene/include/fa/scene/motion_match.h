// Motion matching (M115.5, docs/animation/ANIMATION_3D.md, "Motion matching"): the search that picks, in a motion database
// (anim3d_motion_db.h), the row whose features are closest to a query, and the system that runs it for every MotionMatcher
// component. The search is a pure function (no clock, no random numbers) so a test and the system give the same answer: ties go
// to the lower index. This file has only the declarations of M115 package P0; the bodies are stubs that M115.5 replaces.
#pragma once

#include <optional>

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
    int index = -1;           // the row of MotionDb::entries, -1 = nothing found (an empty database)
    float trajectory = 0.0f;  // the weighted cost of each part for that row
    float feet = 0.0f;
    float hips = 0.0f;
    float total = 0.0f;  // their sum
};

// The row of `db` with the lowest weighted cost against `query`. `current` is the row now playing (the search may keep it when
// it ties). STUB (M115.5): returns index -1.
MotionMatch motion_match_search(const MotionDb& db, const MotionFeature& query, const MotionWeights& weights,
                                std::optional<int> current = std::nullopt);

// The system: every fixed step, between the Animators and the IK3D solvers, for every MotionMatcher on an entity with an Animator.
// STUB (M115.5): does nothing.
void update_motion_matchers(World& world, float dt);

}  // namespace fa
