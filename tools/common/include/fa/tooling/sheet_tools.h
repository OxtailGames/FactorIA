// Tools on the frames of an animation that the sheet commands and the sheet checks share (M81). Free functions on RGBA8
// pictures (`fa::Image`); deterministic, no random numbers and no clock.
#pragma once

#include <span>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/types.h"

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

// ---- fix_sheet: one pivot, one grid, one timing, one facing (M81.2, image.sheet_fix) ----

// What fix_sheet does to a run of frames. Every field has a default that fixes the usual problems of a rough sheet.
struct SheetFixOptions {
    // The point every frame is lined up on: "feet" (the bottom of the ink on one baseline, the centre of the ink near the
    // feet on one column), "center" (the middle of each ink box on one point) or "keep" (nothing moves; only the cell grows).
    std::string pivot = "feet";
    // false: the horizontal anchor is the median of the clip, so a character that wobbles stands still (use it for an
    // animation that plays in place). true: the anchor follows a 3-frame median of the real positions, so a character
    // that really walks across the cell keeps walking and only the one-frame jitter is removed.
    bool keepMotion = false;
    // Transparent pixels added on every side of the ink of the widest, tallest frame to make the cell.
    int padding = 0;
    // Look for frames that face the other way and flip them ("auto"), or leave them ("off").
    bool mirrorAuto = true;
    // The clips of the sheet as input frame ranges {first, last} (inclusive). The one-frame jitter smoothing of keepMotion and
    // the facing check look at neighbours inside one clip only, never across a clip border (a frame in two clips belongs
    // to the first; frames in none form one clip of their own). Empty: the whole sheet is one clip. The alignment itself
    // puts every frame of every clip on the same baseline and column, so the cell is shared.
    std::vector<std::pair<int, int>> clips;
    // The speed the sheet plays at after the fix, in frames per second; 0 keeps `baseFps`. Needed by `durations`.
    double fps = 0;
    // The speed the clips had (what `durations` are measured against when `fps` is 0).
    double baseFps = 10;
    // How long each frame shows, in milliseconds (one per frame): a frame that shows longer than one tick is repeated
    // round(ms * fps / 1000) times, at least once. Empty: every frame once.
    std::vector<double> durations;
    // How many times each frame is repeated (one per frame, each 1..64). Empty: every frame once. Not with `durations`.
    std::vector<int> holdFrames;
};

// What fix_sheet changed on one input frame.
struct SheetFixFrame {
    int index = 0;       // the frame in the input
    bool empty = false;  // no visible pixel: left empty, not measured
    int inkWidth = 0;    // its ink box before the fix
    int inkHeight = 0;
    int offsetX = 0;        // pixels the picture moved sideways to stand on the common anchor (+ right)
    int offsetY = 0;        // pixels it moved down to stand on the common baseline (+ down)
    bool mirrored = false;  // it faced the other way and was flipped
    double mirrorGain =
        0;         // difference to its neighbours before / after the flip, rounded to 3 digits (0 when not tested)
    int hold = 1;  // times it plays in a row
};

struct SheetFixReport {
    bool changed = false;  // false: the frames were already clean and are returned as they were
    std::string pivot;     // the pivot used
    int cellWidth = 0;     // the new uniform cell
    int cellHeight = 0;
    int anchorX = 0;          // where the anchor sits in the new cell (the column the feet stand on)
    int baselineY = 0;        // the row of the baseline ("feet": the last row of the feet; "center": the middle)
    int sourceCellWidth = 0;  // the largest input frame
    int sourceCellHeight = 0;
    double fps = 0;                     // the speed after the fix
    std::vector<SheetFixFrame> frames;  // one per input frame
    std::vector<int> mirrored;          // the input frames that were flipped
    std::vector<int> firstOutput;       // the index of the first copy of input frame i in the result
    std::vector<std::string> notes;     // what was found and left alone, each one sentence
};

struct SheetFixResult {
    SheetFixReport report;
    std::vector<Image> frames;  // the new frames, all cellWidth x cellHeight, repeated as the timing says
};

// Lines up, grids, retimes and un-mirrors `frames` (any sizes, RGBA8 straight alpha; transparent where nothing is drawn).
// The ink of a frame is every pixel with alpha above 8. Errors (with a JSON pointer into the options and a fix): no frames,
// every frame empty, an unknown pivot, durations / holdFrames of another length than the frames, a value outside its range,
// both timings given, or a result over 16384 px a side or 4096 frames.
Result<SheetFixResult> fix_sheet(std::span<const Image> frames, const SheetFixOptions& options);

}  // namespace fa
