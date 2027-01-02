// CPU-side RGBA8 images: texture loading, screenshots, golden-image tests.
#pragma once

#include <cstdint>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/import_limits.h"
#include "fa/core/types.h"

namespace fa {

struct Palette;  // fa/core/palette.h

struct Image {
    int width = 0;
    int height = 0;
    std::vector<std::uint8_t> rgba;  // width * height * 4, row 0 = TOP row

    bool empty() const { return width <= 0 || height <= 0; }
    Color pixel(int x, int y) const;
    void set_pixel(int x, int y, Color c);
    void flip_vertical();
};

// The default size limits of the decoders: kMaxImagePixels in all (a 16384 x 8192 panorama passes; the RGBA8 copy of the
// limit is 512 MB). A file whose header claims more is refused with an error before any pixel memory is allocated, so a
// corrupt or hostile header cannot ask for gigabytes. A project raises or lowers them (ImportLimits, fa/core/import_limits.h);
// kMaxImageSide is the longest side of a GPU texture, what the float images (image_float.h) still read.
inline constexpr int kMaxImageSide = 16384;
inline constexpr std::uint64_t kMaxImagePixels = std::uint64_t(1) << 27;

// png/jpg/tga/bmp via fs; `limits` as for decode_image.
Result<Image> load_image(std::string_view path, const ImportLimits& limits = {});
// Decodes a PNG, JPG, TGA or BMP held in memory to RGBA8. An empty or over-limit file (`limits`: maxImageSide and
// maxImagePixels, checked from the header before any pixel is allocated; fa/core/import_limits.h) and a damaged one are errors
// that say so; never a crash. `file` names the file in the error (empty: "the file").
Result<Image> decode_image(const std::uint8_t* data, std::size_t size, const ImportLimits& limits = {},
                           std::string_view file = {});

// A greyscale picture with 16-bit samples: heightmaps. `sixteenBit` is false when the file only had 8 bits per sample (each value
// was widened to 16 bits as v * 257, so only 256 distinct heights exist: terraces when drawn as a landscape).
struct GrayImage16 {
    int width = 0;
    int height = 0;
    bool sixteenBit = false;
    std::vector<std::uint16_t> samples;  // width * height, row 0 = TOP row

    bool empty() const { return width <= 0 || height <= 0; }
};
// Decodes a PNG (or any format of decode_image) held in memory to one 16-bit channel: a 16-bit greyscale PNG keeps every bit, a
// colour picture is reduced to its luminance. The same limits and error style as decode_image (kMaxImagePixels, checked from the
// header before the samples are allocated).
Result<GrayImage16> decode_gray16(const std::uint8_t* data, std::size_t size, const ImportLimits& limits = {},
                                  std::string_view file = {});

// One channel (0 = r, 1 = g, 2 = b, 3 = a) of a picture with 16-bit samples: displacement maps. A 16-bit PNG keeps every bit; an
// 8-bit file is widened as v * 257; a greyscale picture has the same value in r, g and b, and a picture without alpha has 65535
// in a. The same limits and error style as decode_image.
Result<GrayImage16> decode_channel16(const std::uint8_t* data, std::size_t size, int channel,
                                     const ImportLimits& limits = {}, std::string_view file = {});

// A 16-bit greyscale PNG of `img` (every sample kept; an empty picture gives no bytes). The way a heightmap is saved and what the
// tests of the heightmap loaders feed to decode_gray16.
std::vector<std::uint8_t> encode_png_gray16(const GrayImage16& img);
// An 8-bit greyscale PNG of `width` x `height` bytes (row 0 = top; no bytes for a size below 1 or a null `data`): the way the
// holes mask of a terrain is saved.
std::vector<std::uint8_t> encode_png_gray8(int width, int height, const std::uint8_t* data);

// The mip chain of a texture: level 0 is `base`, each next level averages 2x2 pixels (edge pixels repeated) and halves
// the size (never below 1), down to 1x1 or 16 levels. The renderer uploads these and the export compresses them, so a
// compressed texture has the same mips as an uncompressed one. `srgb`: the colour channels are sRGB-encoded and are averaged in linear
// light (a texture the GPU decodes as sRGB in a linear scene: small sprites keep their brightness in the mips); alpha always
// averages as it is. false (default): the plain average of the bytes.
std::vector<Image> mip_chain(Image base, bool srgb = false);
// One row of the next level of mip_chain, from two rows of a level `width` pixels wide (`second` is `first` again on a level
// one row high): `halfWidth` RGBA8 pixels into `out`.
void downsample_rows(const std::uint8_t* first, const std::uint8_t* second, int width, int halfWidth, bool srgb,
                     std::uint8_t* out);

// GPU-compressed twin of a texture: an export replaces assets/hero.png by assets/hero.png.ktx2 (KTX2, Basis Universal),
// and the engine loads the twin when it exists, so nothing that names the texture changes.
inline constexpr const char* kTextureTwinExtension = ".ktx2";

struct ImageSize {
    int width = 0, height = 0;
};
// Width and height of an encoded PNG, JPG, TGA, BMP... in memory, read from its header without decoding the pixels (a
// caller checks a size budget before decode_image allocates width * height * 4 bytes).
Result<ImageSize> image_size(const std::uint8_t* data, std::size_t size);
// Width and height of the first level of a KTX2 file, from its header.
Result<ImageSize> ktx2_size(const std::uint8_t* data, std::size_t size);
// Pixel size of the texture a project path names, without decoding it: the file itself (PNG, JPG... or .ktx2), else the
// size recorded for a texture an export packed into an atlas (assets.json `packed`), else the header of its `.ktx2`
// twin. Scene bounds, scripts and tileset checks all ask this, so an export does not change what they measure.
Result<ImageSize> texture_size(std::string_view path);
Result<void> save_png(const Image& img, std::string_view path);  // via fs (creates dirs)
std::vector<std::uint8_t> encode_png(const Image& img);
// PNG without an alpha channel (colour type 2, RGB): the alpha of `img` is dropped, so compose it over a background
// first (fit_image). For images that must not carry transparency, such as the App Store icon of an iOS app.
std::vector<std::uint8_t> encode_png_rgb(const Image& img);
// An indexed PNG (colour type 3): `indices` is width * height palette entries (row 0 = top), `palette` is written as PLTE in its own
// order (the file's index n is palette.colors[n]) and, when any colour has alpha below 255, as tRNS. The bit depth follows the
// palette size: 1 (up to 2 colours), 2 (4), 4 (16) or 8, rows packed most significant bit first. Deterministic. No bytes for a size
// below 1, an `indices` of the wrong length, an index outside the palette or a palette of 0 or more than 256 colours.
std::vector<std::uint8_t> encode_png_indexed(int width, int height, std::span<const std::uint8_t> indices,
                                             const Palette& palette);

// Text in a PNG file, as the PNG spec's text chunks. The brief key "factoria.recipe" holds the recipe of a baked picture
// (the same JSON as its assets.json `provenance.recipe`), so the picture says how it was made even when copied alone.
//
// png_text_set puts `value` (UTF-8) under `key` in an iTXt chunk (uncompressed, no language) right after IHDR, with its
// CRC, and removes every tEXt, zTXt or iTXt chunk of the same key first, so a key appears once. The pixels are not touched.
// `key` is 1..79 printable ASCII characters (no leading or trailing space); `value` must be valid UTF-8 without NUL and
// small enough for one chunk (under 1 GiB). An error, and `png` unchanged, for bytes that are not a whole PNG (signature,
// IHDR first, every chunk inside the bytes, IEND last), a bad key or a bad value.
Result<void> png_text_set(std::vector<std::uint8_t>& png, std::string_view key, std::string_view value);
// The text stored under `key` by a tEXt or zTXt chunk (Latin-1, returned as UTF-8) or an iTXt chunk (UTF-8, compressed or
// not), the first one with a valid CRC: a value with no text (nullopt) when there is no such chunk, the bytes are not a PNG or
// a chunk is cut short; an error that says why when a chunk of that key is there but cannot be read (a compressed stream
// that does not unpack, or past the import limits; an unknown compression method). Nothing is read outside `png`.
Result<std::optional<std::string>> png_text_find(std::span<const std::uint8_t> png, std::string_view key);
// png_text_find without the errors: a chunk that cannot be read is no text (nullopt).
std::optional<std::string> png_text_get(std::span<const std::uint8_t> png, std::string_view key);

// Baseline JPEG (quality 1..100) of the RGB of `img`; alpha is ignored. Empty for an empty image. Deterministic: the
// same pixels give the same bytes (the AVI video of a replay uses it, avi.h).
std::vector<std::uint8_t> encode_jpeg(const Image& img, int quality = 90);

// Resamples `src` to width x height (both > 0; an empty result for an empty `src` or a size below 1). Colours are
// weighted by alpha (premultiplied), so the transparent pixels around a shape do not darken or tint its edge. Shrinking
// averages every source pixel under a destination pixel by the area it covers (no aliasing); enlarging is bilinear.
// The two axes are resampled independently. The same size returns a copy.
Image resize_image(const Image& src, int width, int height);

// `src` filled into width x height without distortion: the middle part of `src` with the aspect ratio of the result is
// cut out (the long side loses its edges equally) and resampled with resize_image. An empty result for an empty `src` or
// a size below 1. A save slot's picture of a 16:9 frame in a 4:3 box.
Image cover_image(const Image& src, int width, int height);

// A size x size canvas filled with `background`, with `src` drawn over it (alpha compositing) and centered. `src` keeps
// its aspect ratio and is scaled so that its LONGER side is size * scale pixels: scale 1 fills the canvas, 0.61 leaves
// the margin an Android adaptive icon asks for, and a non-square `src` is centered on the canvas (the background shows
// on its short sides). A scale above 1 crops. A `background` with alpha 0 gives a transparent canvas; with alpha 1 the
// result is opaque. An empty `src` returns just the background; size < 1 returns an empty image.
Image fit_image(const Image& src, int size, float scale, Color background);

// What a colour-blind (or colourless) viewer sees, for checking that a hazard reads without its colour. The pixels are
// treated as sRGB (what a screenshot holds), decoded to linear light, multiplied by the Machado, Oliveira and Fernandes
// 2009 matrix of severity 1.0 (complete loss of the cone; the paper works in linear RGB) and encoded to sRGB again.
// Greyscale is the Rec. 709 luminance in linear light. Alpha is kept.
enum class ColorSimulation { None, Greyscale, Protanopia, Deuteranopia, Tritanopia };
// "none", "greyscale", "protanopia", "deuteranopia" or "tritanopia"; an error with a hint otherwise.
Result<ColorSimulation> parse_color_simulation(std::string_view name);
// One colour (r, g, b in 0..1, sRGB encoded) as the viewer sees it.
Color simulate_color_vision(Color c, ColorSimulation mode);
// Every pixel of `img` (in place).
void simulate_color_vision(Image& img, ColorSimulation mode);

struct ImageDiff {
    bool sameSize = false;
    double meanError = 0.0;  // average absolute channel difference, 0..1
    double maxError = 0.0;   // worst channel difference, 0..1 (the difference itself, not its excess over `tolerance`)
    std::size_t differingPixels = 0;  // pixels with any channel diff > tolerance
};
// Compare two images; `tolerance` is per-channel (0..1) and only decides `differingPixels` (a channel that differs by more than it):
// meanError and maxError are the plain differences, so `maxError <= tolerance` is a valid "no pixel differs" check. Used by
// golden tests.
ImageDiff diff_images(const Image& a, const Image& b, float tolerance = 2.0f / 255.0f);

}  // namespace fa
