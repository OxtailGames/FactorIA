// Low-resolution rendering (M80.1, docs/UPSCALING.md, "Low-resolution rendering"): the game is drawn at a fixed console-like size (320x240,
// 256x224, 160x144...) whatever the window or the design size is, and scaled to the window by whole pixels (or not).
//
// It is an ABSOLUTE internal resolution built inside the upscale path of M76 (renderer_upscale.cpp), not a second path: design coordinates, layouts,
// cameras and the pointer mapping are the same as without it (like render scale), only the size of the images the picture is drawn into changes.
//
// This header is the pure part (settings, validation, the placement maths); both the renderer and the tests use it. Off (the default) is the
// renderer of every earlier version: nothing is allocated and nothing changes.
#pragma once

#include <array>
#include <cstdint>
#include <string>
#include <string_view>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa::render {

// How the low-resolution picture fits the output:
//  integer: the largest whole multiple that fits (in height; the width follows the pixel aspect), the rest letterboxed. A window smaller than the picture
//           falls back to fit.
//  fit:     as large as fits with the right aspect (width * pixelAspect : height), any ratio, letterboxed.
//  stretch: fills the output whatever its aspect.
enum class LowResScaling : std::int32_t { Integer, Fit, Stretch };
inline constexpr int kLowResScalingCount = 3;
inline constexpr std::array<std::string_view, kLowResScalingCount> kLowResScalingNames = {"integer", "fit", "stretch"};

// How a texel of the low-resolution picture is sampled when it is scaled up:
//  nearest:       hard pixel edges.
//  sharpBilinear: whole-number prescale with nearest, then bilinear only across the fractional remainder: hard pixels with smooth 1-pixel edges at any
//                 scale (one pass, plain texture reads: every backend).
//  linear:        bilinear over the whole picture (soft).
enum class LowResFilter : std::int32_t { Nearest, SharpBilinear, Linear };
inline constexpr int kLowResFilterCount = 3;
inline constexpr std::array<std::string_view, kLowResFilterCount> kLowResFilterNames = {"nearest", "sharpBilinear",
                                                                                        "linear"};

// Where the HUD and the UI (the screen-space items) are drawn:
//  low:    into the low-resolution picture, so they are as pixelated as the world (the console look). The picture goes to the window as it is.
//  native: at the design size over the scaled-up picture (the upscale stage's hud-over-upscale pass), so text stays sharp. Needs one image of the
//          design size; the picture is placed in it by the scaling rule, so it is crisp when the design size is the window's size.
enum class LowResHud : std::int32_t { Low, Native };
inline constexpr int kLowResHudCount = 2;
inline constexpr std::array<std::string_view, kLowResHudCount> kLowResHudNames = {"low", "native"};

// The sizes that are accepted (pixels): below 8 nothing is drawn legibly, above 4096 it is no longer a low resolution (use renderScale).
inline constexpr int kLowResMinSize = 8;
inline constexpr int kLowResMaxSize = 4096;
// pixelAspect: 0 (square pixels) or a width/height ratio of one pixel in this range.
inline constexpr float kLowResMinPixelAspect = 0.25f;
inline constexpr float kLowResMaxPixelAspect = 4.0f;

struct LowResSettings {
    bool enabled = false;
    int width = 320;
    int height = 240;
    LowResScaling scaling = LowResScaling::Integer;
    LowResFilter filter = LowResFilter::Nearest;
    // The shape of one pixel on the screen, width over height: 0 (default) or 1 is square; 8/7 (1.1428) shows 256x224 as the nearly 4:3 picture a TV
    // made of it.
    float pixelAspect = 0.0f;
    LowResHud hud = LowResHud::Low;
    bool operator==(const LowResSettings&) const = default;
};

constexpr std::string_view low_res_scaling_name(LowResScaling v) {
    const int i = int(v);
    return (i >= 0 && i < kLowResScalingCount) ? kLowResScalingNames[std::size_t(i)] : std::string_view("integer");
}
constexpr std::string_view low_res_filter_name(LowResFilter v) {
    const int i = int(v);
    return (i >= 0 && i < kLowResFilterCount) ? kLowResFilterNames[std::size_t(i)] : std::string_view("nearest");
}
constexpr std::string_view low_res_hud_name(LowResHud v) {
    const int i = int(v);
    return (i >= 0 && i < kLowResHudCount) ? kLowResHudNames[std::size_t(i)] : std::string_view("low");
}

// {"enabled", "width", "height", "scaling", "filter", "pixelAspect", "hud"} (all seven always present).
Json low_res_to_json(const LowResSettings& s);

// Reads the keys of `j` that are present over `base` (a partial object changes only those). An error names the place (`where` + "/key", e.g.
// "factoria.json#/render/lowRes/width"), what is wrong, the valid values or range and a "did you mean" for a misspelt name or key. Nothing is
// stored.
Result<LowResSettings> parse_low_res_settings(const Json& j, std::string_view where, const LowResSettings& base);

// One pixel's width over its height, as the maths uses it: pixelAspect when it is set, else 1.
constexpr float low_res_pixel_aspect(const LowResSettings& s) { return s.pixelAspect > 0.0f ? s.pixelAspect : 1.0f; }

// The size the low-resolution picture is drawn at, for a design (target) of `targetW` x `targetH`. It is width x height, except with
// display.scaleMode "expand" (`expand`), where the visible area grows on the long axis to the window's aspect: the height is kept and the width
// follows that aspect (target aspect / pixel aspect), so the picture is never stretched.
struct LowResSize {
    int w = 0, h = 0;
};
LowResSize low_res_size(const LowResSettings& s, int targetW, int targetH, bool expand);

// Where the picture of `srcW` x `srcH` lands in an output of `outW` x `outH` pixels: a rectangle of whole pixels, centred, and how many output
// pixels one picture pixel covers on each axis (scaleX is not scaleY with a pixel aspect). Integer scaling picks the largest whole multiple of the
// height that fits (never below 1: where the output is smaller than the picture it is fit), the rest is letterbox; fit the largest size of the right
// aspect; stretch the whole output.
struct LowResPlacement {
    int x = 0, y = 0, w = 0, h = 0;
    float scaleX = 1.0f, scaleY = 1.0f;
};
LowResPlacement low_res_placement(LowResScaling scaling, int srcW, int srcH, float pixelAspect, int outW, int outH);

// The sharp-bilinear prescale of an axis: the whole number of output pixels one picture pixel covers there (floor of the scale, at least 1). The
// shader reads it to keep the interior of each picture pixel hard and blend only across a one-output-pixel edge.
float low_res_prescale(float scale);

}  // namespace fa::render
