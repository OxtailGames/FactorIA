// A synthetic voice for the viseme tests: harmonics of a pitch shaped by the formants of a vowel, a hiss for 's', silence.
#pragma once

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <numbers>
#include <vector>

namespace viseme_test {

struct Lcg {
    std::uint64_t state = 987654321;
    double next() {  // -1..1
        state = state * 6364136223846793005ULL + 1442695040888963407ULL;
        return double(std::int64_t(state >> 11) - (std::int64_t(1) << 52)) / double(std::int64_t(1) << 52);
    }
};

struct Vowel {
    double f1, f2;
};
inline constexpr Vowel kA{730, 1090}, kI{270, 2290}, kU{300, 870}, kE{530, 1840}, kO{570, 840};

// `seconds` of a voice at `f0` Hz with the formants of `v`, `rms` loud, at `rate`. The envelope fades in and out over `fade`
// seconds; it adds into `out` from sample `start`.
inline void add_vowel(std::vector<float>& out, std::size_t start, double seconds, double f0, Vowel v, double rms,
                      int rate, double fade = 0.03) {
    const double F[4] = {v.f1, v.f2, 2700.0, 3700.0}, B[4] = {70.0, 100.0, 150.0, 200.0};
    const std::size_t count = std::size_t(seconds * rate);
    std::vector<double> sig(count, 0.0);
    for (int h = 1; h * f0 < 0.45 * rate && h * f0 < 5000.0; ++h) {
        const double f = h * f0;
        double gain = 1.0 / h;
        for (int i = 0; i < 4; ++i)
            gain *= F[i] * F[i] / std::sqrt(std::pow(F[i] * F[i] - f * f, 2.0) + std::pow(f * B[i], 2.0));
        for (std::size_t n = 0; n < count; ++n)
            sig[n] += gain * std::sin(2.0 * std::numbers::pi * f * double(n) / rate);
    }
    double e = 0.0;
    for (const double s : sig) e += s * s;
    const double norm = e > 0.0 ? rms / std::sqrt(e / double(count)) : 0.0;
    for (std::size_t n = 0; n < count && start + n < out.size(); ++n) {
        const double t = double(n) / rate, left = std::min(1.0, t / fade), right = std::min(1.0, (seconds - t) / fade);
        out[start + n] += float(sig[n] * norm * std::min(left, right));
    }
}

// A hiss: noise through a second difference (a high-pass: the energy is above 4 kHz), `rms` loud.
inline void add_hiss(std::vector<float>& out, std::size_t start, double seconds, double rms, int rate, Lcg& rng) {
    const std::size_t count = std::size_t(seconds * rate);
    double a = 0.0, b = 0.0;
    std::vector<double> sig(count);
    double e = 0.0;
    for (std::size_t n = 0; n < count; ++n) {
        const double w = rng.next();
        sig[n] = w - 2.0 * a + b;
        b = a;
        a = w;
        e += sig[n] * sig[n];
    }
    const double norm = e > 0.0 ? rms / std::sqrt(e / double(count)) : 0.0;
    for (std::size_t n = 0; n < count && start + n < out.size(); ++n) out[start + n] += float(sig[n] * norm);
}

}  // namespace viseme_test
