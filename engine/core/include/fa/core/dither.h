// Dithering (M80): the ordered threshold matrices (Bayer 2-16, a clustered-dot halftone, a blue-noise texture), the error-diffusion
// kernels and a CPU quantizer that maps a picture to a palette with any of them. The image tools use `quantize`; the runtime
// palette pass reads the same matrices and blue-noise texture, so a picture dithered offline and a frame dithered at run time look
// alike.
//
// Determinism. Everything here is a pure function of its arguments: the matrices and the blue-noise texture are made with integer
// maths only (the blue noise is void-and-cluster with a fixed-point Gaussian and an integer random generator), so every platform
// and compiler gives the same bytes. `quantize` uses the float maths of the image tools (OKLab in fa/core/palette.h): its nearest
// colour goes through powf/cbrtf, so two libms or FMA settings may pick different entries for a colour that is almost exactly
// between two palette colours.
#pragma once

#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/palette.h"
#include "fa/core/types.h"

namespace fa {

struct Image;

enum class DitherMethod {
    None,    // nearest colour only
    Bayer2,  // ordered, 2x2 ... 16x16 Bayer matrices
    Bayer4,
    Bayer8,
    Bayer16,
    ClusteredDot,    // ordered, 8x8 halftone dots at 45 degrees (growing dots, like print)
    BlueNoise,       // ordered, a 64x64 blue-noise texture: no visible pattern
    FloydSteinberg,  // error diffusion (sequential: image tools only), left to right, every row
    Atkinson,        // diffuses only 3/4 of the error: crisp, loses some tone at the extremes
    Sierra,
    SierraLite,
    Burkes,
    Jarvis,
    Stucki,
};

// camelCase names: none, bayer2, bayer4, bayer8, bayer16, clusteredDot, blueNoise, floydSteinberg, atkinson, sierra, sierraLite,
// burkes, jarvis, stucki.
const char* dither_method_name(DitherMethod method);
const std::vector<std::string>& dither_method_names();
// The method of that name; an error with "did you mean" and the valid names otherwise.
Result<DitherMethod> parse_dither_method(std::string_view name);
// Ordered: the pixel position alone decides (a threshold from a matrix), so a shader can do it.
bool is_ordered(DitherMethod method);
// Error diffusion: each pixel's error goes to pixels not yet visited, so it runs in order on the CPU.
bool is_error_diffusion(DitherMethod method);

// ---- ordered thresholds ----------------------------------------------------------------------------------------------
// A square tile of `size` x `size` thresholds. `values` holds each rank 0 .. size*size-1 exactly once (row 0 first); the
// normalised threshold of a cell is (rank + 0.5) / (size * size), strictly between 0 and 1.
struct OrderedMatrix {
    int size = 0;
    std::vector<std::uint16_t> values;

    // The tile repeats: any integer position, negative too.
    float threshold(int x, int y) const;
};
// The matrix of an ordered method (Bayer2..16, ClusteredDot, BlueNoise = the default 64x64 texture); an empty matrix (size 0) for a
// method that is not ordered. Built once and kept for the whole run.
const OrderedMatrix& ordered_matrix(DitherMethod method);

inline constexpr int kDefaultBlueNoiseSize = 64;
inline constexpr std::uint32_t kDefaultBlueNoiseSeed = 0x46414E31u;
inline constexpr int kMinBlueNoiseSize = 16;
inline constexpr int kMaxBlueNoiseSize = 128;
// A blue-noise threshold texture made by void-and-cluster (Ulichney 1993) on a torus (it tiles without seams): its ranks are a
// permutation of 0 .. size*size-1 whose low frequencies are as quiet as the method allows. `size` is kMinBlueNoiseSize..
// kMaxBlueNoiseSize (the work grows with the fourth power of the size), `seed` picks the starting pattern. The same
// arguments give the same bytes on every platform.
Result<OrderedMatrix> blue_noise(int size = kDefaultBlueNoiseSize, std::uint32_t seed = kDefaultBlueNoiseSeed);

// ---- error diffusion -------------------------------------------------------------------------------------------------
// Where the error of a pixel goes: tap (dx, dy) gets weight / divisor of it (dy >= 0, and dx > 0 when dy == 0). The weights of
// every kernel sum to the divisor except Atkinson's, which keeps 6/8 on purpose.
struct DiffusionTap {
    int dx, dy, weight;
};
struct DiffusionKernel {
    std::span<const DiffusionTap> taps;  // empty for a method that is not error diffusion
    int divisor = 1;
};
const DiffusionKernel& diffusion_kernel(DitherMethod method);

// ---- quantize ---------------------------------------------------------------------------------------------------------
struct QuantizeParams {
    DitherMethod method = DitherMethod::None;
    float strength = 1.0f;  // 0 = no dither, 1 = full; scales the ordered offset and the diffused error
    // How far an ordered threshold moves a colour (in 0..1 colour units at strength 1); 0 = dither_spread(palette size).
    float spread = 0.0f;
    // Where the plane sits in the picture, so the ordered pattern of a crop lines up with the whole picture's.
    int originX = 0, originY = 0;
};
// The ordered-dither offset that suits a palette of `colors` entries: min(1, 1.26 / cbrt(colors)).
float dither_spread(std::size_t colors);

// Maps every pixel with alpha > 0 of a float RGBA plane (width * height * 4, 0..1 per channel, row 0 first) to the palette, in place
// (alpha is kept). `indices`, when not empty, gets width * height entries: the palette entry of each mapped pixel, -1 for a pixel with
// alpha <= 0 (left as it was). Error diffusion walks left to right and never changes a pixel with alpha <= 0 or sends error into it.
// An empty palette or a size below 1 changes nothing.
void quantize_plane(std::span<float> rgba, int width, int height, const Palette& palette, const QuantizeParams& params,
                    std::span<std::int16_t> indices = {});
// The most pixels `quantize` and `quantize_indices` work on (2^25, 8192 x 4096: they hold a float plane of 16 bytes per pixel; an
// error-diffusion method also copies the plane (16 bytes) and the index list takes 2 more, about 36 bytes per pixel, 1.2 GB, at the cap).
// A deterministic count checked before anything is allocated.
inline constexpr std::uint64_t kMaxQuantizePixels = std::uint64_t(1) << 25;
// The same on an RGBA8 picture. Pixels with alpha 0 are left as they are. An empty palette or a picture above kMaxQuantizePixels is
// an error and the picture is not changed.
Result<void> quantize(Image& image, const Palette& palette, DitherMethod method, float strength = 1.0f);
// The palette entry of each pixel of `image` (width * height; -1 where alpha is 0), for an indexed export. Same errors as quantize.
Result<std::vector<std::int16_t>> quantize_indices(const Image& image, const Palette& palette, DitherMethod method,
                                                   float strength = 1.0f);

}  // namespace fa
