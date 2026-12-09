// Comparing two pictures dimension by dimension: the game against a reference. It only measures and shows (review.compare,
// docs/AI_GUIDE.md, "Compare with a reference"); what acts on the numbers (the art critic) calls compare_images and reads the
// differences, biggest first.
//
// Every dimension is a named measurement made on BOTH pictures, so a difference always says "the game has X, the reference has Y".
// A measurement that cannot be made honestly is reported with measured false and the reason in details.reason, never as a number.
//
// How the pictures are prepared: a picture with transparency is laid over black, then each picture is resampled (fa/core/image.h
// resize_image) so its LONGER side is `size` pixels and its aspect ratio is kept, so two pictures of different sizes are compared at
// the same scale. Colours are measured in OKLab (L lightness 0..1, a and b opponent axes; chroma = sqrt(a^2 + b^2), 0..~0.4), where a
// distance is about what the eye sees. Reported numbers are rounded to 3 decimals, so the same pictures give the same text on every
// machine.
#pragma once

#include <array>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

struct OkLab {
    double L = 0, a = 0, b = 0;
};
// The colour (sRGB bytes) in OKLab.
OkLab srgb_to_oklab(std::uint8_t r, std::uint8_t g, std::uint8_t b);
// The distance between two colours in OKLab (euclidean; 0 = the same, about 0.02 is a just visible step, white to black is 1).
double oklab_distance(const OkLab& x, const OkLab& y);

struct ImageCompareOptions {
    int size = 256;          // the longer side both pictures are compared at, 32..1024
    int paletteColours = 6;  // dominant colours kept per picture, 2..12
    // The game's widgets ([x, y, w, h] in pixels of the GAME picture as given to compare_images, e.g. the rects of ui.state when the
    // picture is the design resolution). Only when `hasWidgets` is true the uiScale dimension has a game value.
    bool hasWidgets = false;
    std::vector<std::array<double, 4>> widgets;
};

// One dimension of the comparison.
struct ImageDifference {
    // palette, value, saturation, silhouette or uiScale.
    std::string dimension;
    // false: this dimension could not be measured on both pictures; details.reason says why, severity is 0 and `game` is the
    // game's own number when it exists (else 0), `reference` 0.
    bool measured = false;
    // The headline number of each picture (rounded to 3 decimals):
    //   palette     game: mean distance (OKLab with the lightness weighted 0.3: how light it is belongs to `value`) from each of the game's dominant colours to the nearest dominant colour of the
    //               reference (weighted by the share of the picture); reference: the same from the reference's colours to the game's
    //               (high when the game lacks a colour of the reference).
    //   value       the median OKLab lightness (L) of the pixels.
    //   saturation  the median chroma of the pixels.
    //   silhouette  edge density: the share of pixels where the lightness changes by 0.08 or more between neighbours (a Sobel filter
    //               on L, divided by 4 so a step of d in L reads d).
    //   uiScale     the median widget height as a share of the picture height (game only).
    double game = 0, reference = 0;
    // 0..1, how much to look at this first; the list is sorted by it (ties in the order palette, value, saturation, silhouette,
    // uiScale). It is the larger of the scaled gaps of the dimension, each divided by the gap that counts as "as different as
    // pictures get" and clipped to 1: palette the larger of max(game, reference) / 0.15 and the biggest distance of a colour that covers 3% or more of
    // either picture to the nearest colour of the other / 0.2; value the larger of |median gap| / 0.25 and the gaps of the
    // 5th and 95th percentile / 0.30; saturation the larger of |median gap| / 0.10 and |spread gap| / 0.15 (spread = 90th minus
    // 10th percentile of chroma); silhouette the larger of |edge density gap| / 0.15 and |foreground coverage gap| / 0.5.
    double severity = 0;
    std::string summary;  // one line: what differs, with both numbers
    std::string fix;      // what to change, from the numbers ("the game is darker: raise the mid tones")
    // The other numbers of the dimension: value {low, high, contrast (high - low)} for both pictures as {game, reference};
    // saturation {spread}; silhouette {coverage}; palette {gameColours, referenceColours [{hex, share}], missing [{hex, share,
    // nearestGame, distance}]}; and `reason` when not measured. A JSON object.
    Json details = Json::object();
};

struct ImageComparison {
    std::vector<ImageDifference> differences;  // biggest severity first; every dimension is present, measured or not
};

// Compares the game picture with the reference. Error: an empty picture or options out of range, with the fix.
Result<ImageComparison> compare_images(const Image& game, const Image& reference, const ImageCompareOptions& options);

}  // namespace fa
