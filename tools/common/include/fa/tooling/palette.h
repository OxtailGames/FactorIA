// Palette lock: reduce an image to a fixed set of colours (assets.json style.palette, assets.generate_image).
#pragma once

#include <array>
#include <cstdint>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/core/palette.h"
#include "fa/core/types.h"

namespace fa {

using RgbPalette = std::vector<std::array<std::uint8_t, 3>>;  // RGB
inline constexpr std::size_t kMaxPaletteColours = 256;

// The palette a `style.palette` value names: a list of "#rrggbb" strings, the name of a built-in palette (fa/core/palette.h:
// "1bit", "pc16", ...), the project-relative path of a palette file (.pal JASC or RIFF, .gpl, .hex, .txt: read through fa::fs
// and fa/core/palette.h) or of an image whose distinct opaque colours are the palette. The Errors name the bad colour or
// file, and say that an image with more than kMaxPaletteColours colours is not a palette.
Result<RgbPalette> load_palette(const Json& spec, const ImportLimits& limits = {});

// Any palette a command can be given as a string, with its alpha and its name: a built-in name (case-insensitive) or a
// project-relative file of any format fa::load_palette reads (.pal, .gpl, .hex, .txt, a PNG/JPEG/BMP/TGA picture). The errors
// name the file and, for an unknown name, suggest the closest built-in one.
Result<Palette> read_palette(std::string_view nameOrPath);

// The RGB colours of a palette (alpha dropped).
RgbPalette to_rgb_palette(const Palette& palette);

// Every pixel takes the nearest palette colour (smallest squared distance in RGB, not OKLab: the palette lock of the asset
// generators is pinned by it); alpha is kept as it is.
Image quantize_to_palette(const Image& src, const RgbPalette& palette);

}  // namespace fa
