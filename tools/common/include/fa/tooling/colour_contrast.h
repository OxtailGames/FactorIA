// WCAG relative luminance and contrast ratio of sRGB colours (channels 0..255): shared by the art checks
// (assets_check_art.cpp) and the palette ramp checks (palette_ramps.h).
#pragma once

#include <algorithm>
#include <cmath>

namespace fa::colour {

// One sRGB channel (0..255) as linear light 0..1.
inline double lin(double c) {
    c /= 255.0;
    return c <= 0.04045 ? c / 12.92 : std::pow((c + 0.055) / 1.055, 2.4);
}
// WCAG relative luminance of an sRGB colour, 0..1.
inline double relative_luminance(double r, double g, double b) {
    return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b);
}
// WCAG contrast ratio of two relative luminances, 1 (equal) to 21 (black on white).
inline double contrast_ratio(double a, double b) {
    const double hi = std::max(a, b), lo = std::min(a, b);
    return (hi + 0.05) / (lo + 0.05);
}

}  // namespace fa::colour
