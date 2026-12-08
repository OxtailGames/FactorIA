// Directions from one illustration (M81.5, assets.directions_from_image): the directions a character is drawn in, the clean-up of a
// sheet the image provider made for one of them, and the drift of that sheet from the illustration. Free functions on RGBA8 pictures
// (`fa::Image`); the command in asset_commands.cpp is a thin wrapper, so tests and the editor call these. Deterministic: no random
// numbers and no clock.
#pragma once

#include <optional>
#include <span>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa::ai {

// ---- directions ---------------------------------------------------------------------------------------------------

// The names a direction can have, in the order "8" lists them: down, down-left, left, up-left, up, up-right, right, down-right.
const std::vector<std::string>& all_direction_names();

// The directions a call asks for: null/missing = {"down","left","right","up"}; 4 or "4" the same; 8 or "8" all eight; or a list
// of names ("down-left", "Down Left" and "down_left" are the same). `pointer` (default "/directions") starts every error. Errors:
// an unknown name (with did-you-mean), a name twice, an empty list, a value that is neither a list nor 4 or 8.
Result<std::vector<std::string>> parse_directions(const Json& value, const std::string& pointer = "/directions");

// The direction that is this one seen in a mirror ("left" for "right", "down-left" for "down-right"); "" for down and up.
std::string mirrored_direction(const std::string& direction);

// How a direction is asked for in a prompt: "side view, facing the left of the picture".
std::string direction_prompt_text(const std::string& direction);

// ---- pictures -----------------------------------------------------------------------------------------------------

Image mirror_horizontal(const Image& image);

// The frames side by side in one row; every frame must have the size of the first (an empty list or other sizes give an empty picture).
Image pack_row(std::span<const Image> frames);

// The frames in a grid of `columns` columns, read left to right and then top to bottom; cells after the last frame are transparent.
// The same rule as pack_row for the sizes.
Image pack_grid(std::span<const Image> frames, int columns);

// ---- the clean-up of one sheet -----------------------------------------------------------------------------------

struct CleanDirectionOptions {
    bool transparent = true;   // key a flat background out when the sheet came back opaque
    bool snapPixelArt = true;  // when the illustration is pixel art, snap the frames to its pixel size and palette
    bool mirrorAuto = true;    // fix_sheet flips frames that face the other way than their neighbours
    bool keepPalette =
        false;  // true: a palette lock (style) is already applied, so the illustration's palette is not forced
};

struct CleanedDirection {
    std::vector<Image> frames;       // the frames to write (snapped to the pixel grid when pixelArt)
    std::vector<Image> drawn;        // the same frames before the pixel snap (what the drift is measured on)
    bool pixelArt = false;           // the illustration is pixel art and the frames were snapped to its grid
    double artPixel = 0;             // pixelArt: the size of one art pixel in `drawn` pixels
    std::vector<std::string> notes;  // what was done and what was left alone, each one sentence
};

// Cuts `sheet` (a grid of `columns` x `rows` cells, the first `frameCount` of them hold frames) apart and cleans it: a flat background keyed out with one colour for all the frames
// (remove_background / key_clip_background), the fringe taken out of the edges (clean_edges), the frames put on one pivot in one
// uniform cell with their facing checked (fix_sheet), and, when `illustration` is pixel art (detect_pixel_grid, confidence at least
// 0.55), every frame snapped to the same art-pixel size and to the illustration's palette. The errors say what is wrong with the sheet
// (not divisible into frames, empty after the clean-up).
Result<CleanedDirection> clean_direction_sheet(const Image& sheet, int columns, int rows, int frameCount,
                                               const Image& illustration, const CleanDirectionOptions& options = {});

// ---- drift from the illustration ----------------------------------------------------------------------------------

struct DriftLimits {
    double maxPaletteDrift = 0.10;  // OKLab distance (0 = the same colours, about 0.4 = red against blue)
    double maxProportionDrift =
        0.5;  // relative: 0.5 = a frame 50% wider (or narrower) for its height than the illustration
};

struct DirectionDrift {
    double paletteDrift =
        0;  // mean over both ways of the OKLab distance of each colour to the nearest colour of the other palette
    double farShare = 0;      // share of the sheet's ink pixels whose nearest illustration colour is farther than 0.15
    double aspectDrift = 0;   // |frame width / frame height (median) / (illustration's) - 1|
    double heightSpread = 0;  // (tallest - shortest ink height) / median ink height inside the sheet
    double proportionDrift = 0;  // the larger of aspectDrift and heightSpread
    bool ok = true;
    std::vector<std::string> reasons;  // when not ok: each one sentence, with the numbers and what they mean
    // {paletteDrift, farShare, aspectDrift, heightSpread, proportionDrift, ok}, floats rounded to 3 digits (and the reasons when not ok).
    Json to_json() const;
};

// The picture of the character without its background: a picture whose border is opaque and flat is keyed (remove_background); one
// that cannot be is returned as it is.
Image illustration_subject(const Image& illustration);

// The drift of `frames` (the cleaned frames of one direction, transparent around the character) from `illustration`. Errors: no ink
// in the illustration or in the frames (nothing to compare).
Result<DirectionDrift> measure_drift(const Image& illustration, std::span<const Image> frames,
                                     const DriftLimits& limits = {});

// True when two sheets (of two opposite directions, say "left" and "right") show the character turned the same way: the average
// silhouette of `a` is closer to `b` than to its mirror image. Sheets whose silhouettes are symmetric answer false.
bool faces_same_way(std::span<const Image> a, std::span<const Image> b);

}  // namespace fa::ai
