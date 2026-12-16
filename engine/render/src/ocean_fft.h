// The ocean's FFT detail (M109 W4b, docs/rendering/RENDERING_3D_WATER.md, "FFT detail"): the CPU twin of the compute shader
// shaders/ocean_fft.glsl and the numbers the renderer and the water shader share.
//
// The Gerstner sum of fa/scene/water.h carries the waves from 1 m to 1 km. Below 1 m the surface would be flat, so a Tessendorf tile
// carries the band from 1 m down to 0.25 m: a periodic square of T = N * 0.125 m a side (N = 64, 128 or 256 texels), made on the GPU once a
// frame from the SAME JONSWAP spectrum and wind (water_spectrum), animated by the water clock with the dispersion omega = sqrt(g k) rounded
// to a whole number of turns per kWaterTimePeriod (so the wrap of the clock is seamless, like the Gerstner waves'). The random numbers are
// an integer hash of the mode's index and a fixed seed: no rand(), the same tile on every machine and every run.
//
// For a mode k = (2 pi m / T, 2 pi n / T), with S2(k) = S(omega) D(theta) (g / 2 omega) / |k| (D = 2/pi cos^2 of the angle to the wind, 0
// behind it), band(lambda) the weight below, (xr, xi) the two Gaussian numbers of the hash and dk = 2 pi / T:
//
//     h0(k) = 0.5 (xr + i xi) sqrt(S2(k)) dk band(lambda)          h(k, t) = h0(k) e^(-i w t) + conj(h0(-k)) e^(+i w t)
//
// the fields of the tile are the inverse DFT of h (the height), of i k/|k| h (the horizontal displacement of the choppiness: its
// shader scales it by the Water's steepness), of i k h (the slope) and of k k /|k| h (the sums of the jacobian, with the sign of
// water_waves.glsl's jac). The image is N wide and 2 N tall, four channels of 16-bit floats:
//     rows 0 .. N-1:   (height, displacement x, displacement z, jacobian xz)
//     rows N .. 2N-1:  (slope x, slope z, jacobian xx, jacobian zz)
// The tile is scaled so that four standard deviations of its height are at most kOceanFftMaxHeight (never scaled up), and the shader clamps
// the height and the displacement to that: the drawn surface is never more than kOceanFftMaxHeight from the Gerstner sum water.sample
// returns (in height; horizontally the displacement is scaled by the Water's steepness limited to 1, so it is never more either).
#pragma once

#include <complex>
#include <cstdint>
#include <vector>

#include "fa/scene/water.h"

namespace fa::render {

inline constexpr int kOceanFftSizeLow = 64, kOceanFftSizeMid = 128, kOceanFftSizeHigh = 256;
// One texel of the tile in metres (the tile is N * this a side: the texel density is the same at every size, a bigger tile repeats less).
inline constexpr double kOceanFftTexelMetres = 0.125;
// The most the tile's height and displacement reach, in metres (the shader clamps them to it; see the header comment).
inline constexpr float kOceanFftMaxHeight = 0.05f;
// The band, in wavelengths (m): nothing above kOceanFftLongEnd (the Gerstner sum carries it), full from kOceanFftLongFull down to
// kOceanFftShortFull, nothing under kOceanFftShortEnd (two texels: the Nyquist wave of the 0.125 m texel).
inline constexpr double kOceanFftLongEnd = 1.0, kOceanFftLongFull = 0.6, kOceanFftShortFull = 0.4,
                        kOceanFftShortEnd = 0.25;
inline constexpr std::uint32_t kOceanFftSeed = 0x0F7A5EEDu;
// The second scale the fragment stage samples (it breaks the repetition): the tile's uv times this.
inline constexpr float kOceanFftScale2 =
    2.8125f;  // 45 / 16: the two tiles repeat together every 16 tiles, and the anchor times it is exact in a float
// Where the fragment stage fades the tile with the distance to the camera (metres), and the fade of the vertex stage of a patch of 16 cells.
inline constexpr float kOceanFftFadeStart = 15.0f, kOceanFftFadeEnd = 60.0f;
inline constexpr float kOceanFftVertexFadeStart = 4.0f, kOceanFftVertexFadeEnd = 12.0f;

// The size of the tile for a quality tier (QualityLimits.waterDetail): 256 from 1, 128 from 0.7, 64 from 0.55, 0 (no FFT: the ocean is the
// Gerstner sum alone) under it.
int ocean_fft_size(float waterDetail);
// T, the side of a tile of `n` texels, in metres.
double ocean_fft_tile_metres(int n);
// The weight (0..1) of a wave of `wavelength` metres in the band.
double ocean_fft_band_weight(double wavelength);
// omega = sqrt(g k) rounded to a whole number of turns of the clock's period.
double ocean_fft_omega(double k);

// What the tile is made from: the spectrum of water_spectrum and the wind's direction in radians (x = cos, z = sin).
struct OceanFftSpectrum {
    double alpha = 0.0, peak = 1.0, gamma = 1.0, windRad = 0.0;
    bool valid = false;
};
OceanFftSpectrum ocean_fft_spectrum(const WaterSpectrum& s);
// The standard deviation (m) of the tile's height before its scale, and the variance of its slope (sum over x and z), from the spectrum
// (an integral over the band: the same for every size of tile). 0 for an invalid spectrum.
double ocean_fft_height_sigma(const OceanFftSpectrum& s);
double ocean_fft_slope_variance(const OceanFftSpectrum& s);
// The scale that keeps four standard deviations of the height within kOceanFftMaxHeight (1 when they already are).
float ocean_fft_amp_scale(double heightSigma);

// The two Gaussian numbers of the mode with the index (i, j) of a tile (the hash the shader has too).
std::complex<double> ocean_fft_gauss(int i, int j);
// h0 of the mode (i, j) (indices 0 .. n-1, the frequency of i is i or i - n) and h(k, t) at `seconds`.
std::complex<double> ocean_fft_h0(const OceanFftSpectrum& s, int n, int i, int j);
std::complex<double> ocean_fft_h_at(const OceanFftSpectrum& s, int n, int i, int j, double seconds);
// The four packed spectra of the mode at `seconds` (C0 = h + i Dx, C1 = Dz + i jxz, C2 = sx + i sz, C3 = jxx + i jzz).
void ocean_fft_packed(const OceanFftSpectrum& s, int n, int i, int j, double seconds, std::complex<double> out[4]);

// A radix-2 transform of a power of two number of values (the inverse when `inverse`: e^(+i), no 1/n factor).
void ocean_fft_1d(std::vector<std::complex<double>>& a, bool inverse);

// The tile at `seconds` (wrapped to the clock's period inside), with the layout of the image: n * 2n texels of four floats, row by row
// (row 0 first), multiplied by `scale`. `direct` computes it with a plain O(n^4) sum instead of the transform (for the test that checks
// one against the other).
std::vector<float> ocean_fft_tile(const OceanFftSpectrum& s, int n, double seconds, float scale, bool direct = false);

}  // namespace fa::render
