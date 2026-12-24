#pragma once

// Blend spaces of the 3D Animator (docs/animation/ANIMATION_GRAPH.md, "Blend states"): a state with `blend` mixes several
// clips by one or two parameters. This header has the definition and its reader, the weights and the shared phase; the
// runtime that samples the clips is animation.cpp. Everything is + - * / sqrt and fa::det: the same bits everywhere.

#include <cstddef>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/components.h"

namespace fa {

inline constexpr std::size_t kMaxBlendPoints = 64;
inline constexpr float kBlendEventWeight = 0.01f;  // an event with "blend": "all" fires from a clip that weighs more

struct AnimBlendPoint {
    std::string clip;
    float x = 0.0f, y = 0.0f;  // `at` (y: 2d only)
    float speed = 1.0f;
};

struct AnimBlendDef {
    bool twoD = false;
    bool directional = false;            // 2d: gradient bands in polar coordinates, not cartesian
    bool grid = false;                   // 2d: the points fill a rectangular grid, blended bilinearly inside its cells
    bool sync = false;                   // the clips share one phase
    std::string x, y;                    // parameter names
    std::vector<AnimBlendPoint> points;  // 1d: ascending in x; 2d: as written
};

// Reads the `blend` of a state into `out` and returns what is wrong with it, with pointers under `pointer`. A point that
// cannot be used is left out, so `out` is the best the machine can play (no points: nothing).
std::vector<AnimGraphIssue> read_anim_blend(const Json& blend, const std::string& pointer, AnimBlendDef& out);

// The weight of every point of `def` at (x, y) into `out` (def.points.size() floats): none negative, sum 1, continuous,
// exactly 1 at a point. A position that is not finite counts as 0.
void anim_blend_weights(const AnimBlendDef& def, float x, float y, float* out);

// -------------------------------------------------------------------------------------------------------- sync markers --

struct AnimPhaseMark {
    std::string name;
    float phase = 0.0f;  // 0..1 of its clip
};

// The track the shared phase is measured on: the names every clip with markers has, in the order of the first one, and
// per clip (`clips[i]`, its markers by phase) where each of them is. A clip without markers, or whose names come in
// another order or number, gets equal parts (normalized time). `at` and `len` hold clips.size() * max(1, names.size()).
void anim_sync_track(const std::vector<std::vector<AnimPhaseMark>>& clips, std::vector<std::string>& names,
                     std::vector<float>& at, std::vector<float>& len);

// ------------------------------------------------------------------------------------------------------- the playback --

// Weights and the dominant point from the parameters in `values`. True when a weight changed.
bool anim_blend_update(AnimBlendLayer& layer, const Json& values);
// Where voice `i` is (0..1 of its clip) at the shared `phase`, and the shared phase at which it is at `clipPhase`.
float anim_blend_clip_phase(const AnimBlendLayer& layer, std::size_t i, double phase, bool loop);
double anim_blend_shared_phase(const AnimBlendLayer& layer, std::size_t i, float clipPhase, bool loop);
// Puts every clip at the shared `phase` (a synced blend) or at that part of its own length, firing nothing.
void anim_blend_place(AnimBlendLayer& layer, double phase, bool loop);
// Animator.time was assigned: the dominant clip goes to `time`, the others follow (unsynced: every clip to `time`).
void anim_blend_seek(AnimBlendLayer& layer, float time, bool loop);
// Moves the blend `step` seconds (negative: in reverse, which only one that loops does). True when one that does not
// loop reached its end. `cycled`: how many cycles that was, with the sign of the direction.
bool anim_blend_advance(AnimBlendLayer& layer, float step, bool loop, double* cycled = nullptr);

}  // namespace fa
