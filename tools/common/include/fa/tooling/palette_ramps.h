// Colour ramps by parameters (image.palette.generate): the way pixel artists build a palette, a few hues with a run of
// shades each, even in perceived lightness (OKLab L), the hue turning a little between the dark and the light end, every
// colour inside the sRGB gamut. Pure functions of their arguments: no project, no files.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/types.h"

namespace fa {

inline constexpr int kMinRampSteps = 2, kMaxRampSteps = 16, kMaxRamps = 16;  // 16 x 16 = 256 = kMaxPaletteColors

struct RampSpec {
    std::vector<double>
        hues;       // OKLCh hue of each ramp in degrees (0 = pink-red, 90 = yellow, 180 = cyan, 270 = blue); 1..16
    int steps = 5;  // colours per ramp, darkest first
    // Degrees the hue turns from the darkest to the lightest step. Positive: toward the warm side of the light (OKLCh hue
    // 90, yellow, the shorter way round) so shadows go cool and lights go warm; negative: the other way; 0: none.
    double hueShift = 20.0;
    // Chroma as a share (0..1) of the most colourful sRGB colour of that lightness and hue: `satEnds` at the darkest and
    // the lightest step, `satMiddle` at the middle one (the ramp is a smooth curve between them).
    double satEnds = 0.45, satMiddle = 0.85;
    // OKLab lightness of the darkest and the lightest step (0 black .. 1 white); the steps are evenly spaced between them.
    double valueMin = 0.2, valueMax = 0.92;
};

struct RampColour {
    std::uint8_t r = 0, g = 0, b = 0;
    double lightness = 0;  // OKLab L of the colour as made (before rounding to bytes)
    double hue = 0;        // OKLCh hue in degrees, 0..360, of the colour as made
};

struct Ramp {
    double baseHue = 0;  // the hue asked for (the middle step's)
    std::vector<RampColour> colours;
};

// The colours of every ramp. A spec outside its ranges is an error naming the field (a JSON pointer inside `args`).
Result<std::vector<Ramp>> generate_ramps(const RampSpec& spec);

// "#rrggbb" of a colour.
std::string ramp_colour_hex(const RampColour& c);

struct RampWarning {
    std::string kind;    // "low_contrast" (neighbouring steps of a ramp) or "collision" (two colours too alike)
    int ramp = 0;        // 0-based index of the first ramp involved
    int step = 0;        // 0-based step of the first colour
    int otherRamp = -1;  // collisions: the second colour (low_contrast: same ramp as `ramp`)
    int otherStep = -1;
    double value =
        0;  // the measured contrast ratio (low_contrast) or OKLab distance (collision), rounded to 3 decimals
    std::string message;  // names the ramps and steps (1-based) and the numbers
};

inline constexpr double kRampMinContrast =
    1.15;  // WCAG ratio between neighbouring steps below which the ramp reads as flat
inline constexpr double kRampMinDistance =
    0.03;  // OKLab distance below which two colours of the palette are one colour

// Neighbouring steps whose WCAG contrast ratio is under kRampMinContrast, and colours (of one ramp or of two) closer than
// kRampMinDistance in OKLab, in ramp then step order.
std::vector<RampWarning> check_ramps(const std::vector<Ramp>& ramps);

}  // namespace fa
