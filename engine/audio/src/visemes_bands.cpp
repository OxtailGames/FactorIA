// Frame features and the per-frame mouth shape of the viseme analysis (visemes.h).
//
// One window (~32 ms) of mono samples is brought to about 16 kHz (averaging whole samples), windowed (Hann) and transformed by a
// 1024-point FFT. From the power spectrum: 24 mel-spaced band energies, the share of energy above 4 kHz and below 700 Hz, the
// centroid, and the periodicity (the autocorrelation, which is the FFT of the power spectrum, divided by the window's own).
// From the time signal: loudness and zero crossings, and an order-14 linear-prediction envelope (autocorrelation method, pre-emphasis
// 0.97, 60 Hz lag window) whose first two peaks are the formants F1 and F2.
#include <algorithm>
#include <array>
#include <cmath>
#include <numbers>

#include "fa/audio/visemes.h"
#include "fft.h"

namespace fa {

namespace {

constexpr int kFft = 1024;
constexpr int kMaxFrame = 512;  // decimated samples of a window
constexpr int kLpcOrder = 14;
constexpr double kLoHz = 100.0, kHighSplitHz = 4000.0, kLowSplitHz = 700.0, kMidHz = 1500.0;
constexpr int kEnvLo = 175, kEnvStep = 25, kEnvCount = 146;  // the envelope grid: 175 Hz .. 3800 Hz
constexpr int kMaxLag = 256;

double mel(double hz) { return 2595.0 * std::log10(1.0 + hz / 700.0); }
double mel_inverse(double m) { return 700.0 * (std::pow(10.0, m / 2595.0) - 1.0); }
float clamp01(double v) { return float(std::clamp(v, 0.0, 1.0)); }

}  // namespace

struct VisemeBandAnalyzer::Impl {
    audio_detail::Fft fft{kFft};
    std::array<double, kFft> re{}, im{}, re2{}, im2{};
    std::array<double, kMaxFrame> x{}, y{}, win{};
    std::array<double, kMaxFrame / 2 + 1> wnorm{};  // the window's autocorrelation over its energy, per lag
    std::array<double, kFft / 2 + 1> pw{};
    std::array<int, kVisemeBandCount + 1> edges{};
    int winM = 0, edgeRate = 0;
    double winSum = 1.0;

    void prepare_window(int m) {
        winM = m;
        winSum = 0.0;
        for (int i = 0; i < m; ++i) {
            win[std::size_t(i)] = 0.5 - 0.5 * std::cos(2.0 * std::numbers::pi * (i + 0.5) / m);
            winSum += win[std::size_t(i)];
        }
        double w0 = 0.0;
        for (int i = 0; i < m; ++i) w0 += win[std::size_t(i)] * win[std::size_t(i)];
        for (int lag = 0; lag <= kMaxFrame / 2; ++lag) {
            double s = 0.0;
            for (int i = 0; i + lag < m; ++i) s += win[std::size_t(i)] * win[std::size_t(i + lag)];
            wnorm[std::size_t(lag)] = w0 > 0.0 ? s / w0 : 0.0;
        }
    }

    void prepare_edges(int rate, double fs) {
        edgeRate = rate;
        const double bin = fs / kFft;
        const double hi = std::min(7600.0, 0.475 * fs);
        const double m0 = mel(kLoHz), m1 = mel(hi);
        edges[0] = std::max(1, int(std::ceil(kLoHz / bin)));
        for (int b = 1; b <= kVisemeBandCount; ++b) {
            const int e = int(std::lround(mel_inverse(m0 + (m1 - m0) * b / kVisemeBandCount) / bin));
            edges[std::size_t(b)] = std::max(edges[std::size_t(b - 1)] + 1, e);
        }
    }

    void compute(const float* mono, std::size_t n, int rate, VisemeBands& out) {
        out = VisemeBands{};
        out.bandDb.fill(-120.0f);
        if (mono == nullptr || rate < 8000 || rate > 384000 || n < 32) return;
        const std::size_t d = std::size_t(std::max(1, (rate + 15999) / 16000));
        const double fs = double(rate) / double(d);
        const std::size_t m = std::min<std::size_t>(n / d, kMaxFrame);
        if (m < 32) return;
        const std::size_t first = n - m * d;

        // Decimate by averaging (NaN and infinity read as silence), remove the mean.
        double mean = 0.0;
        for (std::size_t i = 0; i < m; ++i) {
            double s = 0.0;
            for (std::size_t k = 0; k < d; ++k) {
                const float v = mono[first + i * d + k];
                s += std::isfinite(v) ? double(v) : 0.0;
            }
            x[i] = s / double(d);
            mean += x[i];
        }
        mean /= double(m);
        double energy = 0.0;
        int crossings = 0;
        for (std::size_t i = 0; i < m; ++i) {
            x[i] -= mean;
            energy += x[i] * x[i];
            if (i > 0 && ((x[i] > 0.0) != (x[i - 1] > 0.0))) ++crossings;
        }
        out.rms = float(std::sqrt(energy / double(m)));
        out.zcr = clamp01(double(crossings) / double(m - 1));
        if (!(out.rms > 1e-7f)) {
            out.rms = 0.0f;
            return;
        }

        if (winM != int(m)) prepare_window(int(m));
        if (edgeRate != rate) prepare_edges(rate, fs);
        for (int i = 0; i < kFft; ++i) {
            re[std::size_t(i)] = i < int(m) ? x[std::size_t(i)] * win[std::size_t(i)] : 0.0;
            im[std::size_t(i)] = 0.0;
        }
        fft.forward(re.data(), im.data());
        for (int k = 0; k <= kFft / 2; ++k)
            pw[std::size_t(k)] = re[std::size_t(k)] * re[std::size_t(k)] + im[std::size_t(k)] * im[std::size_t(k)];

        // Bands and shares. A sine of amplitude A reads A^2 in `norm` units.
        const double norm = 4.0 / (winSum * winSum), bin = fs / kFft;
        for (int b = 0; b < kVisemeBandCount; ++b) {
            double sum = 0.0;
            for (int k = edges[std::size_t(b)]; k < edges[std::size_t(b + 1)] && k <= kFft / 2; ++k)
                sum += pw[std::size_t(k)];
            out.bandDb[std::size_t(b)] = float(std::max(-120.0, 10.0 * std::log10(sum * norm + 1e-12)));
        }
        double total = 0.0, high = 0.0, low = 0.0, mid = 0.0, weighted = 0.0;
        const int kHi = std::min(kFft / 2, edges[kVisemeBandCount] - 1);
        for (int k = edges[0]; k <= kHi; ++k) {
            const double p = pw[std::size_t(k)] * norm, f = k * bin;
            total += p;
            weighted += p * f;
            if (f >= kHighSplitHz) high += p;
            if (f < kLowSplitHz) low += p;
            if (f < kMidHz) mid += p;
        }
        out.lowDb = float(std::max(-120.0, 10.0 * std::log10(mid + 1e-12)));
        if (total > 1e-12) {
            out.highRatio = clamp01(high / total);
            out.lowRatio = clamp01(low / total);
            out.centroid = float(weighted / total);
        }

        // Periodicity: the autocorrelation of the windowed frame is the FFT of its power spectrum.
        for (int k = 0; k <= kFft / 2; ++k) {
            re2[std::size_t(k)] = pw[std::size_t(k)];
            im2[std::size_t(k)] = 0.0;
            if (k > 0 && k < kFft / 2) {
                re2[std::size_t(kFft - k)] = pw[std::size_t(k)];
                im2[std::size_t(kFft - k)] = 0.0;
            }
        }
        fft.forward(re2.data(), im2.data());
        const double r0 = re2[0];
        if (r0 > 0.0) {
            const int lagLo = std::max(2, int(fs / 400.0)), lagHi = std::min({int(fs / 70.0) + 1, int(m) / 2, kMaxLag});
            double best = 0.0;
            for (int lag = lagLo; lag <= lagHi; ++lag) {
                const double wn = wnorm[std::size_t(lag)];
                if (wn < 0.25) continue;
                best = std::max(best, re2[std::size_t(lag)] / (r0 * wn));
            }
            out.voicing = clamp01(best);
        }

        formants(m, fs, out);
    }

    // The first two peaks of the linear-prediction envelope.
    void formants(std::size_t m, double fs, VisemeBands& out) {
        std::array<double, kLpcOrder + 1> r{}, a{}, tmp{};
        for (std::size_t i = 0; i < m; ++i) y[i] = win[i] * (x[i] - (i > 0 ? 0.97 * x[i - 1] : 0.0));
        for (int lag = 0; lag <= kLpcOrder; ++lag) {
            double s = 0.0;
            for (std::size_t i = std::size_t(lag); i < m; ++i) s += y[i] * y[i - std::size_t(lag)];
            const double lw = std::exp(-0.5 * std::pow(2.0 * std::numbers::pi * lag * 60.0 / fs, 2.0));
            r[std::size_t(lag)] = s * lw;
        }
        r[0] = r[0] * 1.0001 + 1e-12;
        if (!(r[0] > 1e-10)) return;
        double err = r[0];
        a[0] = 1.0;
        for (int i = 1; i <= kLpcOrder; ++i) {
            double acc = r[std::size_t(i)];
            for (int j = 1; j < i; ++j) acc += a[std::size_t(j)] * r[std::size_t(i - j)];
            const double k = -acc / err;
            tmp = a;
            for (int j = 1; j < i; ++j) a[std::size_t(j)] = tmp[std::size_t(j)] + k * tmp[std::size_t(i - j)];
            a[std::size_t(i)] = k;
            err *= 1.0 - k * k;
            if (!(err > 1e-14)) return;
        }
        std::array<double, kEnvCount> env{};
        for (int g = 0; g < kEnvCount; ++g) {
            const double w = 2.0 * std::numbers::pi * (kEnvLo + g * kEnvStep) / fs;
            const double c1 = std::cos(w), s1 = std::sin(w);
            double cPrev = 1.0, cCur = c1, sPrev = 0.0, sCur = s1;  // cos(k w), sin(k w) by recurrence
            double sr = 1.0, si = 0.0;
            for (int k = 1; k <= kLpcOrder; ++k) {
                sr += a[std::size_t(k)] * cCur;
                si -= a[std::size_t(k)] * sCur;
                const double cNext = 2.0 * c1 * cCur - cPrev, sNext = 2.0 * c1 * sCur - sPrev;
                cPrev = cCur;
                cCur = cNext;
                sPrev = sCur;
                sCur = sNext;
            }
            env[std::size_t(g)] = -10.0 * std::log10(sr * sr + si * si + 1e-12);
        }
        double f1 = 0.0, f2 = 0.0;
        for (int g = 1; g + 1 < kEnvCount; ++g) {
            const double c = env[std::size_t(g)];
            if (!(c > env[std::size_t(g - 1)] && c >= env[std::size_t(g + 1)])) continue;
            double lmin = c, rmin = c;
            for (int k = std::max(0, g - 8); k < g; ++k) lmin = std::min(lmin, env[std::size_t(k)]);
            for (int k = g + 1; k <= std::min(kEnvCount - 1, g + 8); ++k) rmin = std::min(rmin, env[std::size_t(k)]);
            if (c - std::max(lmin, rmin) < 0.8) continue;
            const double lo = env[std::size_t(g - 1)], hi = env[std::size_t(g + 1)], den = lo - 2.0 * c + hi;
            const double f = kEnvLo + (g + (den < -1e-9 ? 0.5 * (lo - hi) / den : 0.0)) * kEnvStep;
            if (f1 == 0.0) {
                if (f >= 200.0 && f <= 1100.0) f1 = f;
            } else if (f > f1 + 120.0) {
                f2 = f;
                break;
            }
        }
        out.f1 = float(f1);
        out.f2 = float(f2);
    }
};

VisemeBandAnalyzer::VisemeBandAnalyzer() : impl_(std::make_unique<Impl>()) {}
VisemeBandAnalyzer::~VisemeBandAnalyzer() = default;
void VisemeBandAnalyzer::compute(const float* mono, std::size_t n, int sampleRate, VisemeBands& out) {
    impl_->compute(mono, n, sampleRate, out);
}

void compute_viseme_bands(const float* mono, std::size_t n, int sampleRate, VisemeBands& out) {
    thread_local VisemeBandAnalyzer analyzer;
    analyzer.compute(mono, n, sampleRate, out);
}

void viseme_bands_set_rise(VisemeBands& cur, const VisemeBands& previous) {
    cur.rise = float(20.0 * std::log10((double(cur.rms) + 1e-6) / (double(previous.rms) + 1e-6)));
}

// ------------------------------------------------------------------------------------------------------ classification --

namespace {

struct VowelProto {
    Viseme viseme;
    double f1, f2;  // Hz of an average adult voice
};
constexpr std::array<VowelProto, 5> kVowels = {{
    {Viseme::aa, 730.0, 1090.0},
    {Viseme::E, 530.0, 1840.0},
    {Viseme::I, 270.0, 2290.0},
    {Viseme::O, 570.0, 840.0},
    {Viseme::U, 300.0, 870.0},
}};

void normalize(VisemeWeights& w) {
    float sum = 0.0f;
    for (float& v : w) {
        v = std::isfinite(v) ? std::clamp(v, 0.0f, 1.0f) : 0.0f;
        sum += v;
    }
    if (sum > 1.0f)
        for (float& v : w) v /= sum;
}

}  // namespace

void classify_viseme_bands(const VisemeBands& bands, VisemeWeights& out) {
    classify_viseme_bands(bands, VisemeClassifier{}, out);
}

void classify_viseme_bands(const VisemeBands& b, const VisemeClassifier& c, VisemeWeights& out) {
    out.fill(0.0f);
    if (!std::isfinite(b.rms) || b.rms < c.silenceRms) {
        out[std::size_t(Viseme::sil)] = 1.0f;
        return;
    }
    const float scale = std::clamp(c.formantScale, 0.5f, 2.0f);
    const float level = c.refRms > 0.0f ? std::clamp(0.55f + 0.5f * b.rms / c.refRms, 0.55f, 1.0f) : 1.0f;
    const bool voiced =
        b.voicing >= 0.45f && (b.lowRatio >= 0.3f || b.voicing >= 0.75f) && b.zcr < 0.3f;  // /a/ puts F1 over 700 Hz
    const bool weak = c.refRms > 0.0f && b.rms < 0.15f * c.refRms;

    if (voiced && b.highRatio <= 0.5f) {
        if (c.refRms > 0.0f && b.rms < 0.3f * c.refRms &&
            b.lowRatio > 0.85f) {  // a murmur with the lips shut or the tongue up
            out[std::size_t(Viseme::nn)] = 0.7f;
            return;
        }
        if (!(b.f1 > 0.0f)) {
            out[std::size_t(Viseme::aa)] = 0.6f * level;
            return;
        }
        const double f1 = double(b.f1) / scale, f2 = b.f2 > 0.0f ? double(b.f2) / scale : f1 * 1.35;
        std::array<double, 5> score{};
        double total = 0.0;
        for (std::size_t i = 0; i < kVowels.size(); ++i) {
            const double d1 = std::log(f1 / kVowels[i].f1) / 0.28,
                         d2 = std::log(std::max(f2, 1.0) / kVowels[i].f2) / 0.25;
            score[i] = std::exp(-(d1 * d1 + d2 * d2));
            total += score[i];
        }
        std::size_t best = 0, second = 1;
        for (std::size_t i = 1; i < score.size(); ++i)
            if (score[i] > score[best]) best = i;
        second = best == 0 ? 1 : 0;
        for (std::size_t i = 0; i < score.size(); ++i)
            if (i != best && score[i] > score[second]) second = i;
        if (!(total > 1e-12)) {  // far from every vowel: the nearest in F1 alone
            out[std::size_t(Viseme::aa)] = 0.5f * level;
            return;
        }
        const double share2 = score[second] / total;
        if (share2 >= 0.25) {
            const double s = score[best] + score[second];
            out[std::size_t(kVowels[best].viseme)] = float(score[best] / s) * level;
            out[std::size_t(kVowels[second].viseme)] = float(score[second] / s) * level;
        } else {
            out[std::size_t(kVowels[best].viseme)] = level;
        }
        normalize(out);
        return;
    }

    if (!voiced && b.rise >= 9.0f) {  // a burst: the place of articulation shows in where its energy is
        const Viseme v = b.centroid < 1800.0f ? Viseme::PP : b.centroid < 3600.0f ? Viseme::kk : Viseme::DD;
        out[std::size_t(v)] = 0.9f;
        return;
    }
    // A hiss (voiced or not).
    if (weak) {
        out[std::size_t(b.highRatio >= 0.45f ? Viseme::FF : Viseme::TH)] = 0.8f;
    } else if (b.centroid >= 4800.0f) {
        out[std::size_t(Viseme::SS)] = 0.85f;
    } else if (b.centroid >= 2600.0f) {
        out[std::size_t(Viseme::CH)] = 0.9f;
    } else if (voiced) {
        out[std::size_t(Viseme::aa)] = 0.5f * level;  // a voiced sound the vowel rules cannot place
    } else {
        out[std::size_t(Viseme::sil)] = 1.0f;  // low rumble or breath: no mouth shape
    }
    normalize(out);
}

}  // namespace fa
