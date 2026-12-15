// The CPU twin of shaders/ocean_fft.glsl (see ocean_fft.h).
#include "ocean_fft.h"

#include <algorithm>
#include <cmath>
#include <numbers>

namespace fa::render {

namespace {

constexpr double kPi = std::numbers::pi;
constexpr double kTwoPi = 2.0 * std::numbers::pi;

// The integer hash of the shader (Chris Wellons' lowbias32): the same bits on every machine.
std::uint32_t hash32(std::uint32_t x) {
    x ^= x >> 16;
    x *= 0x7feb352du;
    x ^= x >> 15;
    x *= 0x846ca68bu;
    x ^= x >> 16;
    return x;
}

double smooth01(double e0, double e1, double x) {
    const double t = std::clamp((x - e0) / (e1 - e0), 0.0, 1.0);
    return t * t * (3.0 - 2.0 * t);
}

double density(const OceanFftSpectrum& s, double w) {
    WaterSpectrum ws;
    ws.alpha = s.alpha;
    ws.peak = s.peak;
    ws.gamma = s.gamma;
    ws.ocean = s.valid;
    return water_spectrum_density(ws, w);
}

// The integral over the band of band(lambda)^2 S(omega) weight(k) d omega, with k = omega^2 / g.
template <typename Weight>
double band_integral(const OceanFftSpectrum& s, Weight weight) {
    if (!s.valid) return 0.0;
    const double w1 = std::sqrt(kWaterGravity * kTwoPi / kOceanFftLongEnd);
    const double w2 = std::sqrt(kWaterGravity * kTwoPi / kOceanFftShortEnd);
    constexpr int kSteps = 256;
    const double dw = (w2 - w1) / double(kSteps);
    double sum = 0.0;
    for (int i = 0; i < kSteps; ++i) {
        const double w = w1 + (double(i) + 0.5) * dw;
        const double k = w * w / kWaterGravity;
        const double b = ocean_fft_band_weight(kTwoPi / k);
        sum += b * b * density(s, w) * weight(k) * dw;
    }
    return sum;
}

}  // namespace

int ocean_fft_size(float waterDetail) {
    if (!(waterDetail >= 0.55f)) return 0;  // also a NaN
    if (waterDetail >= 1.0f) return kOceanFftSizeHigh;
    if (waterDetail >= 0.7f) return kOceanFftSizeMid;
    return kOceanFftSizeLow;
}

double ocean_fft_tile_metres(int n) { return double(n) * kOceanFftTexelMetres; }

double ocean_fft_band_weight(double wavelength) {
    return smooth01(kOceanFftLongEnd, kOceanFftLongFull, wavelength) *
           smooth01(kOceanFftShortEnd, kOceanFftShortFull, wavelength);
}

double ocean_fft_omega(double k) {
    const double w = std::sqrt(kWaterGravity * std::max(k, 0.0));
    const double turns = std::max(1.0, std::floor(w * kWaterTimePeriod / kTwoPi + 0.5));
    return turns * kTwoPi / kWaterTimePeriod;
}

OceanFftSpectrum ocean_fft_spectrum(const WaterSpectrum& s) {
    OceanFftSpectrum out;
    if (!s.ocean) return out;
    out.alpha = s.alpha;
    out.peak = s.peak;
    out.gamma = s.gamma;
    out.windRad = s.windDirection * kPi / 180.0;
    out.valid = true;
    return out;
}

double ocean_fft_height_sigma(const OceanFftSpectrum& s) {
    return std::sqrt(std::max(band_integral(s, [](double) { return 1.0; }), 0.0));
}

double ocean_fft_slope_variance(const OceanFftSpectrum& s) {
    return std::max(band_integral(s, [](double k) { return k * k; }), 0.0);
}

float ocean_fft_amp_scale(double heightSigma) {
    const double limit = 0.25 * double(kOceanFftMaxHeight);
    if (!(heightSigma > limit)) return 1.0f;
    return float(limit / heightSigma);
}

std::complex<double> ocean_fft_gauss(int i, int j) {
    const std::uint32_t key = std::uint32_t(i) | (std::uint32_t(j) << 12);
    const std::uint32_t a = hash32(key ^ hash32(kOceanFftSeed));
    const std::uint32_t b = hash32(a ^ 0x68bc21ebu);
    const double u1 = (double(a >> 8) + 0.5) / 16777216.0;  // (0, 1): the log is finite
    const double u2 = double(b >> 8) / 16777216.0;
    const double r = std::sqrt(-2.0 * std::log(u1));
    return {r * std::cos(kTwoPi * u2), r * std::sin(kTwoPi * u2)};
}

std::complex<double> ocean_fft_h0(const OceanFftSpectrum& s, int n, int i, int j) {
    if (!s.valid) return 0.0;
    const int m = i < n / 2 ? i : i - n;
    const int q = j < n / 2 ? j : j - n;
    const double dk = kTwoPi / ocean_fft_tile_metres(n);
    const double kx = dk * double(m), kz = dk * double(q);
    const double kl = std::sqrt(kx * kx + kz * kz);
    if (kl <= 0.0) return 0.0;
    const double band = ocean_fft_band_weight(kTwoPi / kl);
    if (band <= 0.0) return 0.0;
    const double cosT = (kx * std::cos(s.windRad) + kz * std::sin(s.windRad)) / kl;
    if (cosT <= 0.0) return 0.0;  // the waves travel with the wind: the half plane behind it has none
    const double omega = std::sqrt(kWaterGravity * kl);
    const double s2 = density(s, omega) * (2.0 / kPi) * cosT * cosT * (kWaterGravity / (2.0 * omega)) / kl;
    return 0.5 * std::sqrt(std::max(s2, 0.0)) * dk * band * ocean_fft_gauss(i, j);
}

std::complex<double> ocean_fft_h_at(const OceanFftSpectrum& s, int n, int i, int j, double seconds) {
    const int m = i < n / 2 ? i : i - n;
    const int q = j < n / 2 ? j : j - n;
    const double dk = kTwoPi / ocean_fft_tile_metres(n);
    const double kl = dk * std::sqrt(double(m * m + q * q));
    if (kl <= 0.0) return 0.0;
    const double omega = ocean_fft_omega(kl);
    const double turnsCount = std::floor(omega * kWaterTimePeriod / kTwoPi + 0.5);
    const double t = water_wrap_time(seconds) / kWaterTimePeriod;
    const double turns = turnsCount * t;
    const double phase = kTwoPi * (turns - std::floor(turns));
    const std::complex<double> e = std::polar(1.0, phase);
    const std::complex<double> a = ocean_fft_h0(s, n, i, j);
    const std::complex<double> b = ocean_fft_h0(s, n, (n - i) % n, (n - j) % n);
    return a * std::conj(e) + std::conj(b) * e;
}

void ocean_fft_packed(const OceanFftSpectrum& s, int n, int i, int j, double seconds, std::complex<double> out[4]) {
    const int m = i < n / 2 ? i : i - n;
    const int q = j < n / 2 ? j : j - n;
    const double dk = kTwoPi / ocean_fft_tile_metres(n);
    const double kx = dk * double(m), kz = dk * double(q);
    const double kl = std::sqrt(kx * kx + kz * kz);
    const std::complex<double> img(0.0, 1.0);
    if (kl <= 0.0) {
        for (int c = 0; c < 4; ++c) out[c] = 0.0;
        return;
    }
    const std::complex<double> h = ocean_fft_h_at(s, n, i, j, seconds);
    const std::complex<double> dx = img * (kx / kl) * h, dz = img * (kz / kl) * h;
    const std::complex<double> sx = img * kx * h, sz = img * kz * h;
    const std::complex<double> jxx = (kx * kx / kl) * h, jzz = (kz * kz / kl) * h, jxz = (kx * kz / kl) * h;
    out[0] = h + img * dx;
    out[1] = dz + img * jxz;
    out[2] = sx + img * sz;
    out[3] = jxx + img * jzz;
}

void ocean_fft_1d(std::vector<std::complex<double>>& a, bool inverse) {
    const std::size_t n = a.size();
    if (n < 2) return;
    for (std::size_t i = 1, j = 0; i < n; ++i) {  // the bit reversal
        std::size_t bit = n >> 1;
        for (; j & bit; bit >>= 1) j ^= bit;
        j ^= bit;
        if (i < j) std::swap(a[i], a[j]);
    }
    for (std::size_t len = 2; len <= n; len <<= 1) {
        const double ang = (inverse ? kTwoPi : -kTwoPi) / double(len);
        for (std::size_t i = 0; i < n; i += len)
            for (std::size_t k = 0; k < len / 2; ++k) {
                const std::complex<double> w = std::polar(1.0, ang * double(k));
                const std::complex<double> u = a[i + k], v = a[i + k + len / 2] * w;
                a[i + k] = u + v;
                a[i + k + len / 2] = u - v;
            }
    }
}

std::vector<float> ocean_fft_tile(const OceanFftSpectrum& s, int n, double seconds, float scale, bool direct) {
    const std::size_t nn = std::size_t(n);
    std::vector<std::complex<double>> spec[4];
    for (auto& v : spec) v.assign(nn * nn, 0.0);  // [j * n + i]
    for (int j = 0; j < n; ++j)
        for (int i = 0; i < n; ++i) {
            std::complex<double> c[4];
            ocean_fft_packed(s, n, i, j, seconds, c);
            for (int f = 0; f < 4; ++f) spec[f][std::size_t(j) * nn + std::size_t(i)] = c[f];
        }
    std::vector<std::complex<double>> space[4];
    for (int f = 0; f < 4; ++f) {
        if (direct) {
            space[f].assign(nn * nn, 0.0);
            for (int y = 0; y < n; ++y)
                for (int x = 0; x < n; ++x) {
                    std::complex<double> sum = 0.0;
                    for (int j = 0; j < n; ++j)
                        for (int i = 0; i < n; ++i)
                            sum += spec[f][std::size_t(j) * nn + std::size_t(i)] *
                                   std::polar(1.0, kTwoPi * double((i * x + j * y) % n) / double(n));
                    space[f][std::size_t(y) * nn + std::size_t(x)] = sum;
                }
        } else {
            space[f] = spec[f];
            std::vector<std::complex<double>> line(nn);
            for (int j = 0; j < n; ++j) {  // along i
                for (int i = 0; i < n; ++i) line[std::size_t(i)] = space[f][std::size_t(j) * nn + std::size_t(i)];
                ocean_fft_1d(line, true);
                for (int i = 0; i < n; ++i) space[f][std::size_t(j) * nn + std::size_t(i)] = line[std::size_t(i)];
            }
            for (int i = 0; i < n; ++i) {  // along j
                for (int j = 0; j < n; ++j) line[std::size_t(j)] = space[f][std::size_t(j) * nn + std::size_t(i)];
                ocean_fft_1d(line, true);
                for (int j = 0; j < n; ++j) space[f][std::size_t(j) * nn + std::size_t(i)] = line[std::size_t(j)];
            }
        }
    }
    std::vector<float> out(nn * nn * 2 * 4, 0.0f);
    for (int y = 0; y < n; ++y)
        for (int x = 0; x < n; ++x) {
            const std::size_t at = std::size_t(y) * nn + std::size_t(x);
            float* top = &out[at * 4];
            float* bottom = &out[(nn * nn + at) * 4];
            top[0] = scale * float(space[0][at].real());
            top[1] = scale * float(space[0][at].imag());
            top[2] = scale * float(space[1][at].real());
            top[3] = scale * float(space[1][at].imag());
            bottom[0] = scale * float(space[2][at].real());
            bottom[1] = scale * float(space[2][at].imag());
            bottom[2] = scale * float(space[3][at].real());
            bottom[3] = scale * float(space[3][at].imag());
        }
    return out;
}

}  // namespace fa::render
