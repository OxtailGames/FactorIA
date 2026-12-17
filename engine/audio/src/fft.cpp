#include "fft.h"

#include <cmath>
#include <numbers>
#include <utility>

namespace fa::audio_detail {

Fft::Fft(int n) : n_(n), cos_(std::size_t(n / 2)), sin_(std::size_t(n / 2)), rev_(std::size_t(n)) {
    constexpr double kPi = std::numbers::pi;
    int bits = 0;
    while ((1 << bits) < n) ++bits;
    for (int i = 0; i < n; ++i) {
        int r = 0;
        for (int b = 0; b < bits; ++b)
            if (i & (1 << b)) r |= 1 << (bits - 1 - b);
        rev_[std::size_t(i)] = r;
    }
    for (int i = 0; i < n / 2; ++i) {
        cos_[std::size_t(i)] = std::cos(2.0 * kPi * i / n);
        sin_[std::size_t(i)] = -std::sin(2.0 * kPi * i / n);
    }
}

void Fft::forward(double* re, double* im) const {
    for (int i = 0; i < n_; ++i) {
        const int j = rev_[std::size_t(i)];
        if (j > i) {
            std::swap(re[i], re[j]);
            std::swap(im[i], im[j]);
        }
    }
    for (int len = 2; len <= n_; len <<= 1) {
        const int half = len / 2, step = n_ / len;
        for (int base = 0; base < n_; base += len)
            for (int k = 0; k < half; ++k) {
                const double c = cos_[std::size_t(k * step)], s = sin_[std::size_t(k * step)];
                const int a = base + k, b = a + half;
                const double tr = re[b] * c - im[b] * s, ti = re[b] * s + im[b] * c;
                re[b] = re[a] - tr;
                im[b] = im[a] - ti;
                re[a] += tr;
                im[a] += ti;
            }
    }
}

}  // namespace fa::audio_detail
