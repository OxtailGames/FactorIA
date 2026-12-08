// Colour palettes (M80): an ordered list of at most 256 RGBA8 colours, the built-in ones, the readers of the palette file formats
// artists already have (JASC .pal, RIFF .pal, GIMP .gpl, .hex, a picture) and the nearest-colour search that maps any colour to an
// entry. Pure functions of their arguments: the runtime palette pass and the image tools build on the same code (fa/core/dither.h has the
// dithering, fa/core/image.h the indexed PNG writer).
//
// Matching. Colours are compared in OKLab (a perceptual space: "nearest" is what the eye calls nearest, not what the byte
// distance says). Two precisions exist because the image tools' results are pinned by tests and must not change: `nearest_index`
// takes bytes and works in double (the pixel-art tools), `PaletteMatcher::nearest` takes floats 0..1 and works in float (the
// quantize/dither operations). Both pick the FIRST entry among equally near ones and ignore alpha. The built-in palettes and the
// readers are bit-identical everywhere; the choice of the nearest entry goes through powf/cbrtf (floats) and pow/cbrt (doubles), so
// two libms or FMA settings may disagree on a near tie. A NaN colour takes entry 0 (a palette that has entries never answers -1).
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"

namespace fa {

struct Image;

// The most colours a palette holds: an 8-bit indexed picture and the runtime lookup both stop here.
inline constexpr std::size_t kMaxPaletteColors = 256;

struct PaletteColor {
    std::uint8_t r = 0, g = 0, b = 0, a = 255;
    friend bool operator==(const PaletteColor&, const PaletteColor&) = default;
};

struct Palette {
    std::string name;  // "1bit", the file's name for it (GIMP "Name:") or its file name without extension; may be empty
    std::vector<PaletteColor> colors;  // in file order, at most kMaxPaletteColors

    std::size_t size() const { return colors.size(); }
    bool empty() const { return colors.empty(); }
};

// ---- built-in palettes (generic names) -----------------------------------------------------------------------------
// `1bit` (black, white), `handheld4` (four greens, dark to light), `grey4`, `grey8`, `pc16` (the 16 text-mode colours),
// `rgb332` (256: 3 bits red, 3 bits green, 2 bits blue, the index is the byte), `websafe216` (6 levels per channel, red slowest).
// The list is in this order and never changes between calls.
const std::vector<std::string>& builtin_palette_names();
// The built-in palette of that name (case-insensitive), or null for an unknown name (use builtin_palette_names() and
// did_you_mean for the message). The pointer stays valid for the whole run.
const Palette* builtin_palette(std::string_view name);

// ---- readers -------------------------------------------------------------------------------------------------------
// Every reader returns an error that names `file` (empty: "the palette") and the line (a byte offset for the RIFF binary), what is
// wrong and the form it accepts. A palette needs at least one colour and holds at most kMaxPaletteColors.
// JASC-PAL text: "JASC-PAL", "0100", the colour count, then one "r g b" line (0..255) per colour. The count must match.
Result<Palette> parse_palette_jasc(std::string_view text, std::string_view file = {});
// RIFF palette (the binary .pal of Windows): "RIFF" size "PAL " "data" size, version 0x0300, count, then r g b flags per colour.
Result<Palette> parse_palette_riff(std::span<const std::uint8_t> bytes, std::string_view file = {});
// GIMP palette (.gpl): "GIMP Palette", optional "Name:" and "Columns:" lines, "#" comments, then "r g b [name]" lines.
Result<Palette> parse_palette_gpl(std::string_view text, std::string_view file = {});
// Hex list: one colour per line, "RRGGBB", "#RRGGBB" (or "RRGGBBAA" / "#RRGGBBAA" with alpha). Blank lines and lines that start
// with ";", "//" or "# " are comments; a comment may also follow a colour after a space.
Result<Palette> parse_palette_hex(std::string_view text, std::string_view file = {});
// The distinct colours of a picture in reading order (left to right, top to bottom). Pixels with alpha below 128 are not colours
// of the palette; two pixels are the same colour when all four channels are equal. More than 256 distinct colours is an error.
Result<Palette> palette_from_image(const Image& image, std::string_view file = {});

// One entry point: reads `bytes` as the format they are (the content decides: "RIFF....PAL ", "JASC-PAL", "GIMP Palette", a PNG or
// JPEG picture; else `pathHint`'s extension: .hex or .txt, .gpl, .pal, .png/.jpg/.jpeg/.bmp/.tga; else a hex list). `pathHint` is
// a file name or path (UTF-8, only used for its extension and the palette's name); it may be empty.
Result<Palette> load_palette(std::span<const std::uint8_t> bytes, std::string_view pathHint = {});

// ---- nearest colour ------------------------------------------------------------------------------------------------
// OKLab of an sRGB colour, 0..1 per channel (float: the maths of the image quantize operations).
std::array<float, 3> oklab_from_srgb(const float* rgb);
// Index of the palette entry nearest to (r, g, b) in OKLab, in double (the maths of the pixel-art tools); -1 for an empty palette.
int nearest_index(const Palette& palette, std::uint8_t r, std::uint8_t g, std::uint8_t b);

// ---- N-colour quantization -----------------------------------------------------------------------------------------
// The `maxColours` (1..256, clamped) colours that best stand for the opaque pixels of a picture: median cut in OKLab weighted by
// how many pixels have each colour, then up to `refineRounds` rounds of k-means in OKLab starting from the median-cut boxes.
// Pixels with alpha below `alphaThreshold` are not colours (0..255, 128 like palette_from_image). A picture with at most
// `maxColours` distinct opaque colours gets exactly those colours; one with none gets an empty palette. Every colour is opaque.
// Cost: one hash entry (about 56 bytes) per distinct colour plus about N*k work per k-means round for N distinct colours. A picture
// with more than 200000 distinct colours (a noisy photo) has its channels cut to 7 bits, and to 6 if that is still more, before the
// histogram (the same for the same picture), so the cost stays bounded; such a picture is never "exactly its colours" anyway.
// The histogram therefore holds up to 262144 colours (64^3, after the 6-bit cut), never more.
// The result is ordered by pixel count (most used first, ties by RGB value) and never lists a colour twice, so it can hold fewer
// than `maxColours` colours.
// Determinism: the colours are first put on an integer OKLab grid (1/65536), and every comparison, sum, split and assignment after
// that is integer maths in a fixed order, so two platforms agree unless a pow/cbrt rounding differs on the very edge between two grid
// cells; the final mean of each cluster is rounded to a byte. No rand: `seed` only picks among equally far candidates when a k-means
// cluster loses all its colours and is placed again, so the same picture and seed always give the same palette.
Palette quantize_colours(const Image& image, int maxColours, std::uint64_t seed = 0, int alphaThreshold = 128,
                         int refineRounds = 8);

// The palette's OKLab values worked out once, for matching many colours.
class PaletteMatcher {
public:
    PaletteMatcher() = default;
    explicit PaletteMatcher(const Palette& palette);
    std::size_t size() const { return rgb_.size(); }
    // Nearest entry to `rgb` (3 floats, clamped to 0..1) in float OKLab; -1 for an empty palette.
    int nearest(const float* rgb) const;
    // The same for a byte colour, in double OKLab like nearest_index.
    int nearest(std::uint8_t r, std::uint8_t g, std::uint8_t b) const;
    // The entry's colour as floats 0..1 (byte / 255).
    const std::array<float, 3>& rgb(std::size_t index) const { return rgb_[index]; }

private:
    std::vector<std::array<float, 3>> rgb_, lab_;
    std::vector<std::array<double, 3>> labD_;
};

}  // namespace fa
