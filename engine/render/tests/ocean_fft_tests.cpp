// M109 W4b: the CPU side of the ocean's FFT detail (ocean_fft.h): the tile the compute shader makes, in double precision. The transform is
// checked against a plain sum, the band and the clock against what the header promises, the amplitude against the bound the docs state, and the
// numbers the shaders share with the C++ against the GLSL text. No GPU: the pictures are in water3d_tests.cpp.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>

#include "fa/scene/water.h"
#include "fa/scene/wind.h"
#include "fa_test_paths.h"
#include "ocean_fft.h"

using namespace fa;
using namespace fa::render;

namespace {

// The spectrum of a sea of this wind (the scene's, with the wind from +x).
OceanFftSpectrum sea(float windSpeed) {
    Water w;
    w.shape = WaterShape::Ocean;
    w.windSpeed = windSpeed;
    w.windDirection = 0.0f;
    return ocean_fft_spectrum(water_spectrum(w, WindField{}));
}

float max_abs(const std::vector<float>& v) {
    float m = 0.0f;
    for (float f : v) m = std::max(m, std::fabs(f));
    return m;
}

}  // namespace

TEST_CASE("ocean fft: the size follows the quality tier and the tile is a multiple of a metre") {
    CHECK(ocean_fft_size(0.5f) == 0);
    CHECK(ocean_fft_size(0.54f) == 0);
    CHECK(ocean_fft_size(0.55f) == 64);
    CHECK(ocean_fft_size(0.69f) == 64);
    CHECK(ocean_fft_size(0.7f) == 128);
    CHECK(ocean_fft_size(0.75f) == 128);
    CHECK(ocean_fft_size(0.99f) == 128);
    CHECK(ocean_fft_size(1.0f) == 256);
    CHECK(ocean_fft_size(4.0f) == 256);
    CHECK(ocean_fft_size(std::nanf("")) == 0);
    for (int n : {kOceanFftSizeLow, kOceanFftSizeMid, kOceanFftSizeHigh})
        CHECK(std::fmod(ocean_fft_tile_metres(n), 1.0) ==
              0.0);  // the shader takes the anchor modulo the side: whole metres
}

TEST_CASE("ocean fft: the transform equals a direct sum, and the tile follows the clock and repeats with it") {
    const OceanFftSpectrum s = sea(12.0f);
    REQUIRE(s.valid);
    const int n = 16;
    const std::vector<float> fast = ocean_fft_tile(s, n, 7.3, 1.0f);
    const std::vector<float> slow = ocean_fft_tile(s, n, 7.3, 1.0f, true);
    REQUIRE(fast.size() == std::size_t(n) * std::size_t(2 * n) * 4);
    REQUIRE(slow.size() == fast.size());
    const float big = max_abs(slow);
    REQUIRE(big > 0.0f);  // the band has modes at this size
    float worst = 0.0f;
    for (std::size_t i = 0; i < fast.size(); ++i) worst = std::max(worst, std::fabs(fast[i] - slow[i]));
    CHECK(worst < 1e-4f * big);
    // a later time moves the waves, one period later is the same tile (the clock is wrapped, every omega a whole number of turns)
    const std::vector<float> later = ocean_fft_tile(s, n, 8.1, 1.0f);
    float moved = 0.0f;
    for (std::size_t i = 0; i < fast.size(); ++i) moved = std::max(moved, std::fabs(fast[i] - later[i]));
    CHECK(moved > 0.05f * big);
    const std::vector<float> wrapped = ocean_fft_tile(s, n, 7.3 + kWaterTimePeriod, 1.0f);
    float seam = 0.0f;
    for (std::size_t i = 0; i < fast.size(); ++i) seam = std::max(seam, std::fabs(fast[i] - wrapped[i]));
    CHECK(seam < 1e-3f * big);
    // deterministic: no random numbers, the same bits every time
    CHECK(ocean_fft_tile(s, n, 7.3, 1.0f) == fast);
}

TEST_CASE("ocean fft: only the band between a quarter and a whole metre has energy, and only toward the wind") {
    const OceanFftSpectrum s = sea(12.0f);
    const int n = 64;
    const double dk = 2.0 * 3.14159265358979323846 / ocean_fft_tile_metres(n);
    int inside = 0, outside = 0, behind = 0;
    for (int j = 0; j < n; ++j)
        for (int i = 0; i < n; ++i) {
            const int m = i < n / 2 ? i : i - n, q = j < n / 2 ? j : j - n;
            const double kx = dk * m, kz = dk * q, k = std::sqrt(kx * kx + kz * kz);
            const std::complex<double> h0 = ocean_fft_h0(s, n, i, j);
            if (k == 0.0) {
                CHECK(h0 == std::complex<double>(0.0, 0.0));
                continue;
            }
            const double wavelength = 2.0 * 3.14159265358979323846 / k;
            const double along = (kx * std::cos(s.windRad) + kz * std::sin(s.windRad)) / k;
            if (wavelength >= kOceanFftLongEnd || wavelength <= kOceanFftShortEnd) {
                ++outside;
                CHECK(h0 == std::complex<double>(0.0, 0.0));
            } else if (along <= 0.0) {
                ++behind;
                CHECK(
                    h0 ==
                    std::complex<double>(
                        0.0,
                        0.0));  // the spectrum's half plane: the wind's side only (the other half comes from conj(h0(-k)))
            } else if (std::abs(h0) > 0.0) {
                ++inside;
            }
        }
    CHECK(inside > 300);
    CHECK(outside > 1000);
    CHECK(behind > 100);
    CHECK(ocean_fft_band_weight(2.0) == 0.0);
    CHECK(ocean_fft_band_weight(0.1) == 0.0);
    CHECK(ocean_fft_band_weight(0.5) == doctest::Approx(1.0));
    CHECK(ocean_fft_band_weight(0.8) > 0.0);
    CHECK(ocean_fft_band_weight(0.8) < 1.0);
}

TEST_CASE("ocean fft: the height stays under the bound the docs give, whatever the wind") {
    for (float wind : {4.0f, 10.0f, 20.0f, 40.0f}) {
        const OceanFftSpectrum s = sea(wind);
        const double sigma = ocean_fft_height_sigma(s);
        const float scale = ocean_fft_amp_scale(sigma);
        CHECK(scale > 0.0f);
        CHECK(scale <= 1.0f);
        CHECK(4.0 * sigma * double(scale) <= double(kOceanFftMaxHeight) * 1.0001);
        // the integral says what the tile is: its height has about that spread (a few hundred modes, so not exactly)
        const int n = 128;
        const std::vector<float> tile = ocean_fft_tile(s, n, 3.0, scale);
        double sum = 0.0, sum2 = 0.0;
        const std::size_t texels = std::size_t(n) * std::size_t(n);
        for (std::size_t i = 0; i < texels; ++i) {
            const double h = double(tile[i * 4]);
            sum += h;
            sum2 += h * h;
        }
        const double mean = sum / double(texels), rms = std::sqrt(std::max(sum2 / double(texels) - mean * mean, 0.0));
        CHECK(rms > 0.5 * sigma * double(scale));
        CHECK(rms < 1.5 * sigma * double(scale));
        CHECK(ocean_fft_slope_variance(s) > 0.0);
    }
    // a sea with no wind has no detail; a spectrum that is not valid has none either
    CHECK(ocean_fft_amp_scale(0.0) == 1.0f);
    CHECK(ocean_fft_height_sigma(OceanFftSpectrum{}) == 0.0);
    CHECK(ocean_fft_slope_variance(OceanFftSpectrum{}) == 0.0);
}

TEST_CASE("ocean fft: the numbers the shaders share with the C++ are equal") {
    auto read = [](const char* relative) {
        std::ifstream in(std::string(FA_REPO_ROOT) + "/" + relative, std::ios::binary);
        std::stringstream ss;
        ss << in.rdbuf();
        return ss.str();
    };
    const std::string water = read("engine/render/shaders/water_fft.glsl"),
                      compute = read("engine/render/shaders/ocean_fft.glsl");
    REQUIRE_FALSE(water.empty());
    REQUIRE_FALSE(compute.empty());
    auto constant = [](const std::string& text, const char* name) {
        const std::string key = std::string("const float ") + name + " = ";
        const std::size_t at = text.find(key);
        REQUIRE_MESSAGE(at != std::string::npos, name << " is not declared");
        return std::stof(text.substr(at + key.size()));
    };
    CHECK(constant(water, "FA_FFT_MAX_HEIGHT") == kOceanFftMaxHeight);
    CHECK(constant(water, "FA_FFT_SCALE2") == kOceanFftScale2);
    CHECK(constant(water, "FA_FFT_FADE_START") == kOceanFftFadeStart);
    CHECK(constant(water, "FA_FFT_FADE_END") == kOceanFftFadeEnd);
    CHECK(constant(water, "FA_FFT_VERTEX_FADE_START") == kOceanFftVertexFadeStart);
    CHECK(constant(water, "FA_FFT_VERTEX_FADE_END") == kOceanFftVertexFadeEnd);
    CHECK(double(constant(compute, "OFFT_LONG_END")) == doctest::Approx(kOceanFftLongEnd));
    CHECK(double(constant(compute, "OFFT_LONG_FULL")) == doctest::Approx(kOceanFftLongFull));
    CHECK(double(constant(compute, "OFFT_SHORT_FULL")) == doctest::Approx(kOceanFftShortFull));
    CHECK(double(constant(compute, "OFFT_SHORT_END")) == doctest::Approx(kOceanFftShortEnd));
    CHECK(double(constant(compute, "OFFT_PERIOD")) == kWaterTimePeriod);
    CHECK(double(constant(compute, "OFFT_G")) == doctest::Approx(kWaterGravity));
    CHECK(compute.find("const uint OFFT_SEED = 0x0F7A5EEDu;") != std::string::npos);
    CHECK(kOceanFftSeed == 0x0F7A5EEDu);
}
