// Tools on the frames of an animation that the sheet commands and the sheet checks share (M81). Free functions on RGBA8
// pictures (`fa::Image`); deterministic, no random numbers and no clock.
#pragma once

#include <optional>
#include <span>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/types.h"
#include "fa/tooling/image_clean.h"

namespace fa {

// Mean difference between two pictures of the same size, 0 (equal) to 2 (alpha and colour all different). Pictures of another
// size, or empty ones, differ by 0: callers compare frames of one sheet. What loop_seam_warning and best_loop measure with.
double frame_difference(const Image& a, const Image& b);

// The part of a run of frames that loops best: frames start..end (inclusive) play as a cycle.
struct LoopChoice {
    int start = 0;
    int end = 0;
    // How much the picture that follows the loop's last frame in the source (frames[end + 1]) differs from its first frame, as
    // frame_difference: 0 is a perfect seam (the cycle came round again), a large value is a visible jump when it repeats.
    // For a run shorter than `minLength` (nothing after the last frame to compare), frame_difference of the last frame and the first.
    double seamError = 0;
};

// The loop of at least `minLength` frames (1 or more) whose seam is the least visible: start..end where the frame after `end`
// looks like `start` (the source went round once between them), so a clip that repeats its cycle gives one cycle. Among the loops
// whose seam is within max(1e-4, 10% of the lowest seam) of the lowest one (the same cycle, repeated or seen through noise)
// the SHORTEST wins, then the earliest; its own seam is reported. The last frame of the run is never a loop's end (nothing follows it to
// compare), unless the whole run has fewer than `minLength` frames: then it is returned whole. Costs frames^2 frame_difference
// calls, so reduce big pictures first. Fails (with the fix) when the frames are not all one size, or there are none.
Result<LoopChoice> best_loop(std::span<const Image> frames, int minLength);

// How remove_background keys one clip: one colour for every frame.
struct ClipBackgroundOptions {
    std::optional<Rgba8> colour;  // the background colour; measured from the borders of all the frames when empty
    float tolerance = 0.1f;       // as BackgroundKeyOptions::tolerance
    float softness = 0.05f;       // as BackgroundKeyOptions::softness
};

struct ClipBackgroundResult {
    Rgba8 colour;           // the colour keyed out of every frame
    float borderShare = 0;  // with a measured colour: the share of all the border pixels near it; else 0
    float coverage = 0;     // the mean share of a frame that became transparent
};

// Makes the flat background of every frame transparent with ONE colour (given, or the most common colour of the borders of all the
// frames together), so it does not flicker from frame to frame; tolerant of the block noise of MPEG video. The frames are changed in
// place, and left alone on an error (a border that is not flat, frames of different sizes).
Result<ClipBackgroundResult> key_clip_background(std::vector<Image>& frames, const ClipBackgroundOptions& options = {});

// TODO(M81 P5b): SheetFixOptions and SheetFixReport (pivot on a baseline, retiming, facing) are defined by the package that
// builds image_sheet_fix.cpp, not here yet.

}  // namespace fa
