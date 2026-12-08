// Tools on the frames of an animation that the sheet commands and the sheet checks share (M81). Free functions on RGBA8
// pictures (`fa::Image`); deterministic, no random numbers and no clock.
#pragma once

#include <span>

#include "fa/core/image.h"

namespace fa {

// Mean difference between two pictures of the same size, 0 (equal) to 2 (alpha and colour all different). Pictures of another
// size, or empty ones, differ by 0: callers compare frames of one sheet. What loop_seam_warning and best_loop measure with.
double frame_difference(const Image& a, const Image& b);

// The part of a run of frames that loops best: frames start..end (inclusive) play as a cycle.
struct LoopChoice {
    int start = 0;
    int end = 0;
    double seamError = 0;  // frame_difference of the last frame and the one after it (the first), 0 is a perfect seam
};

// The loop of at least `minLength` frames whose seam (last frame to first) is the least visible. With fewer than `minLength`
// frames the whole run is returned.
LoopChoice best_loop(std::span<const Image> frames, int minLength);

// TODO(M81 P5b): SheetFixOptions and SheetFixReport (pivot on a baseline, retiming, facing) are defined by the package that
// builds image_sheet_fix.cpp, not here yet.

}  // namespace fa
