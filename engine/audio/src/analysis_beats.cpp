// Beats and bars of a piece of music (analysis.h): exact from a `.song.json`, estimated from any decoded audio.
//
// Detection, in four steps, all deterministic (no clock, no random numbers, one thread):
//   1. Onset strength: a short-time Fourier transform (Hann window, 10 ms hop) folded into log-spaced bands, log-compressed;
//      the onset strength of a frame is the sum over the bands of how much the log magnitude rose since the frame before
//      (spectral flux). A second curve keeps only the bands below 200 Hz (kicks), which the downbeat step uses.
//   2. Tempo: autocorrelation of the onset strength (what is left above its local mean), scored at every lag of the allowed
//      BPM range, with the score of the double lag added at half weight (a real beat has a bar-long echo).
//   3. Beats: dynamic programming over frames (Ellis 2007): every frame scores its onset strength plus the best earlier frame
//      about one period back, minus a penalty on the log of how far that gap is from the period, so a steady grid is
//      followed through a weak onset and a drifting one is not. Each beat is then moved to the sharpest rise of a 1 ms
//      energy envelope near it, which is where a listener hears the attack (the STFT window smears it over ~40 ms).
//   4. Bars: for each possible bar phase the accent (onset strength plus low-band onset strength) of the beats on that phase
//      is averaged; the phase that stands out most is the downbeat. The meter is the option, or (0) the one of 2, 3, 4 whose
//      best phase stands out most.
#include <algorithm>
#include <array>
#include <cmath>
#include <format>
#include <numbers>
#include <optional>

#include "fa/audio/analysis.h"
#include "fa/audio/song.h"

namespace fa {

namespace {

constexpr double kPi = std::numbers::pi;
constexpr double kFramesPerSecond = 100.0;  // onset strength frames per second (the hop is rate / 100 samples)
constexpr double kBandLowHz = 40.0, kBandHighHz = 12000.0, kLowBandMaxHz = 200.0;
constexpr double kSilentPeak = 1e-4;  // -80 dBFS: below this the music is treated as silence
constexpr int kMaxRate = 384000;  // the highest sample rate of any real audio file; the analysis sizes its work by it
// Below this confidence the tempo is not trusted: white noise (every frame an onset) measured 0.27 to 0.32 whatever the rate
// and the seed, steady clicks 0.8 to 1.0.
constexpr double kMinConfidence = 0.35;
constexpr double kTightness = 100.0;  // DP penalty per squared log-ratio of a beat gap to the tempo's period

// A power-of-two complex FFT (in place, doubles).
class Fft {
public:
    explicit Fft(int n) : n_(n), cos_(std::size_t(n / 2)), sin_(std::size_t(n / 2)), rev_(std::size_t(n)) {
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
    void forward(std::vector<double>& re, std::vector<double>& im) const {
        for (int i = 0; i < n_; ++i) {
            const int j = rev_[std::size_t(i)];
            if (j > i) {
                std::swap(re[std::size_t(i)], re[std::size_t(j)]);
                std::swap(im[std::size_t(i)], im[std::size_t(j)]);
            }
        }
        for (int len = 2; len <= n_; len <<= 1) {
            const int half = len / 2, step = n_ / len;
            for (int base = 0; base < n_; base += len)
                for (int k = 0; k < half; ++k) {
                    const double c = cos_[std::size_t(k * step)], s = sin_[std::size_t(k * step)];
                    const std::size_t a = std::size_t(base + k), b = a + std::size_t(half);
                    const double tr = re[b] * c - im[b] * s, ti = re[b] * s + im[b] * c;
                    re[b] = re[a] - tr;
                    im[b] = im[a] - ti;
                    re[a] += tr;
                    im[a] += ti;
                }
        }
    }

private:
    int n_;
    std::vector<double> cos_, sin_;
    std::vector<int> rev_;
};

// The mean of the channels, read in place (a track is never copied). A NaN or infinite sample reads as silence: one bad value
// would otherwise turn the whole transform into NaN.
struct Mono {
    std::span<const float> samples;
    int channels = 1;
    std::size_t frames = 0;
    static double finite(float v) { return std::isfinite(v) ? double(v) : 0.0; }
    double operator()(std::size_t i) const {
        if (channels == 1) return finite(samples[i]);
        double sum = 0.0;
        for (int c = 0; c < channels; ++c) sum += finite(samples[i * std::size_t(channels) + std::size_t(c)]);
        return sum / channels;
    }
};

struct Onsets {
    std::vector<double> full, low;  // one value per frame, 100 per second
    double fps = kFramesPerSecond;
    int hop = 441, window = 2048;
};

Onsets compute_onsets(const Mono& x, int rate) {
    Onsets out;
    out.hop = std::max(1, int(std::lround(rate / kFramesPerSecond)));
    out.fps = double(rate) / out.hop;
    int n = 256;
    while (n < rate * 0.04) n <<= 1;
    out.window = n;
    const std::size_t frames = x.frames / std::size_t(out.hop) + 1;
    out.full.assign(frames, 0.0);
    out.low.assign(frames, 0.0);

    // Log-spaced bands, each at least one bin wide.
    const double binHz = double(rate) / n;
    const int firstBin = std::max(1, int(std::ceil(kBandLowHz / binHz)));
    const int lastBin = std::min(n / 2 - 1, int(std::floor(std::min(kBandHighHz, 0.45 * rate) / binHz)));
    std::vector<int> edges{firstBin};
    const double ratio = std::pow(double(std::max(lastBin, firstBin + 1)) / firstBin, 1.0 / 32.0);
    for (int i = 1; i <= 32; ++i) {
        const int e =
            std::min(lastBin + 1, std::max(edges.back() + 1, int(std::lround(firstBin * std::pow(ratio, i)))));
        if (e > edges.back()) edges.push_back(e);
    }
    if (edges.back() <= lastBin) edges.push_back(lastBin + 1);
    const std::size_t bands = edges.size() - 1;
    std::size_t lowBands = 0;  // the bands whose upper edge is below 200 Hz
    while (lowBands < bands && edges[lowBands + 1] * binHz <= kLowBandMaxHz) ++lowBands;

    std::vector<double> window(static_cast<std::size_t>(n), 0.0);
    double windowSum = 0.0;
    for (int i = 0; i < n; ++i) {
        window[std::size_t(i)] = 0.5 - 0.5 * std::cos(2.0 * kPi * i / n);
        windowSum += window[std::size_t(i)];
    }
    const double norm = 1.0 / (windowSum * windowSum);
    const Fft fft(n);
    std::vector<double> re(static_cast<std::size_t>(n), 0.0), im(static_cast<std::size_t>(n), 0.0);
    std::vector<double> prev(bands, 0.0);
    std::array<std::vector<double>, 2> cur{std::vector<double>(bands), std::vector<double>(bands)};
    // Two frames per transform: one in the real part, one in the imaginary part, told apart by symmetry afterwards.
    for (std::size_t f = 0; f < frames; f += 2) {
        const bool second = f + 1 < frames;
        for (int j = 0; j < n; ++j) {
            const std::int64_t a = std::int64_t(f) * out.hop - n / 2 + j, b = a + out.hop;
            re[std::size_t(j)] = a >= 0 && std::size_t(a) < x.frames ? x(std::size_t(a)) * window[std::size_t(j)] : 0.0;
            im[std::size_t(j)] =
                second && b >= 0 && std::size_t(b) < x.frames ? x(std::size_t(b)) * window[std::size_t(j)] : 0.0;
        }
        fft.forward(re, im);
        for (std::size_t b = 0; b < bands; ++b) {
            double p0 = 0.0, p1 = 0.0;
            for (int k = edges[b]; k < edges[b + 1]; ++k) {
                const std::size_t i = std::size_t(k), m = std::size_t(n - k);
                const double ar = 0.5 * (re[i] + re[m]), ai = 0.5 * (im[i] - im[m]);
                const double br = 0.5 * (im[i] + im[m]), bi = 0.5 * (re[m] - re[i]);
                p0 += ar * ar + ai * ai;
                p1 += br * br + bi * bi;
            }
            cur[0][b] = std::log1p(1e6 * p0 * norm);
            cur[1][b] = std::log1p(1e6 * p1 * norm);
        }
        for (int s = 0; s < (second ? 2 : 1); ++s) {
            double flux = 0.0, lowFlux = 0.0;
            for (std::size_t b = 0; b < bands; ++b) {
                const double rise = std::max(0.0, cur[s][b] - prev[b]);
                flux += rise;
                if (b < lowBands) lowFlux += rise;
            }
            out.full[f + std::size_t(s)] = flux;
            out.low[f + std::size_t(s)] = lowFlux;
            prev = cur[s];
        }
    }
    out.full[0] = 0.0;  // the first frame has nothing before it: its "rise" is the whole spectrum
    out.low[0] = 0.0;
    return out;
}

// What is left of a curve above its mean over +-0.5 s, divided by the standard deviation of the result.
std::vector<double> peaks_above_local_mean(const std::vector<double>& v, double fps) {
    const std::size_t n = v.size();
    std::vector<double> prefix(n + 1, 0.0);
    for (std::size_t i = 0; i < n; ++i) prefix[i + 1] = prefix[i] + v[i];
    const std::int64_t radius = std::max<std::int64_t>(1, std::int64_t(0.5 * fps));
    std::vector<double> out(n);
    double sumSquares = 0.0;
    for (std::size_t i = 0; i < n; ++i) {
        const std::size_t lo = std::size_t(std::max<std::int64_t>(0, std::int64_t(i) - radius)),
                          hi = std::size_t(std::min<std::int64_t>(std::int64_t(n), std::int64_t(i) + radius + 1));
        out[i] = std::max(0.0, v[i] - (prefix[hi] - prefix[lo]) / double(hi - lo));
        sumSquares += out[i] * out[i];
    }
    const double sd = std::sqrt(sumSquares / double(std::max<std::size_t>(1, n)));
    if (sd > 0.0)
        for (double& o : out) o /= sd;
    return out;
}

// Linear interpolation of the autocorrelation at a fractional lag.
double at_lag(const std::vector<double>& r, double lag) {
    if (lag <= 0.0) return r.front();
    const std::size_t i = std::size_t(lag);
    if (i + 1 >= r.size()) return r.back();
    const double t = lag - double(i);
    return r[i] * (1.0 - t) + r[i + 1] * t;
}

// Why the tempo prior is a plateau at 90..160 BPM with log-Gaussian skirts (sigma 0.7 octave): a beat tracker is asked a
// question with an octave ambiguity (the same music is "70" and "140"), and most music a person taps along to lies in that
// range; the skirts are wide so a genuinely slow or fast piece still wins when its autocorrelation is clearly better.
double tempo_prior(double bpm) {
    const double d = bpm < 90.0 ? std::log2(90.0 / bpm) : bpm > 160.0 ? std::log2(bpm / 160.0) : 0.0;
    return std::exp(-0.5 * (d / 0.7) * (d / 0.7));
}

// How much a bar phase stands out: its mean accent against the mean of the other phases, relative to the mean accent.
struct Phase {
    int best = 0;
    double contrast = 0.0;
};
Phase pick_phase(const std::vector<double>& accent, int meter) {
    std::vector<double> sum(std::size_t(meter), 0.0), count(std::size_t(meter), 0.0);
    double all = 0.0;
    for (std::size_t i = 0; i < accent.size(); ++i) {
        sum[i % std::size_t(meter)] += accent[i];
        count[i % std::size_t(meter)] += 1.0;
        all += accent[i];
    }
    Phase out;
    double bestMean = -1.0;
    std::vector<double> mean(std::size_t(meter), 0.0);
    for (int p = 0; p < meter; ++p) {
        mean[std::size_t(p)] = count[std::size_t(p)] > 0 ? sum[std::size_t(p)] / count[std::size_t(p)] : 0.0;
        if (mean[std::size_t(p)] > bestMean) {
            bestMean = mean[std::size_t(p)];
            out.best = p;
        }
    }
    double others = 0.0;
    for (int p = 0; p < meter; ++p)
        if (p != out.best) others += mean[std::size_t(p)];
    others /= std::max(1, meter - 1);
    const double overall = all / double(std::max<std::size_t>(1, accent.size()));
    out.contrast = overall > 0.0 ? (bestMean - others) / overall : 0.0;
    return out;
}

}  // namespace

Result<BeatGrid> song_beat_times(const SongDoc& song) {
    auto timeline = expand_song(song);
    if (!timeline) return timeline.error();
    BeatGrid grid;
    grid.source = "song";
    grid.meter = song.meter.beats;
    grid.confidence = 1.0;
    const std::int64_t pulse = song.meter.strongTicks(), bar = song.meter.barTicks();
    grid.beatsPerBar = int(bar / pulse);
    grid.bpm = 60.0 / song.ticks_to_seconds(pulse);
    grid.seconds = song.ticks_to_seconds(timeline->totalTicks);
    for (std::int64_t t = 0; t < timeline->totalTicks; t += pulse) grid.beats.push_back(song.ticks_to_seconds(t));
    for (std::int64_t t = 0; t < timeline->totalTicks; t += bar) grid.downbeats.push_back(song.ticks_to_seconds(t));
    return grid;
}

Result<BeatGrid> detect_beats(std::span<const float> samples, int channels, int rate, const BeatOptions& options) {
    if (channels < 1 || rate < 8000 || rate > kMaxRate)
        return make_error(
            std::format("Cannot find beats in audio with {} channel(s) at {} Hz.", channels, rate),
            std::format("Give interleaved samples with at least one channel at {} to {} Hz.", 8000, kMaxRate));
    if (samples.size() % std::size_t(channels) != 0)
        return make_error("The sample count is not a whole number of frames.",
                          "Pass interleaved frames: samples.size() must be a multiple of the channel count.");
    if (!(options.minBpm >= 20.0) || !(options.maxBpm <= 400.0) || !(options.maxBpm >= options.minBpm * 1.2))
        return make_error(
            std::format("The tempo range {}..{} BPM is not usable.", options.minBpm, options.maxBpm),
            "Use minBpm >= 20 and maxBpm <= 400, with maxBpm at least 1.2 times minBpm (default 60..200).");
    if (options.meter != 0 && (options.meter < 2 || options.meter > 12))
        return make_error(std::format("The meter {} is not usable.", options.meter),
                          "Use a number of beats per bar from 2 to 12, or 0 to let the analysis guess 2, 3 or 4.");

    BeatGrid grid;
    grid.source = "audio";
    grid.meter = options.meter == 0 ? 4 : options.meter;
    grid.beatsPerBar = grid.meter;  // also when no beat is found: the grid keeps the bar length that was asked
    Mono mono{samples, channels, samples.size() / std::size_t(channels)};
    const double totalSeconds = double(mono.frames) / rate;
    if (options.maxSeconds > 0.0 && totalSeconds > options.maxSeconds) {
        mono.frames = std::size_t(options.maxSeconds * rate);
        grid.truncated = true;
        grid.message = std::format(
            "Only the first {:.0f} s of more than {:.0f} s were analysed (the cap that keeps the work bounded).",
            options.maxSeconds, options.maxSeconds);
    }
    grid.seconds = double(mono.frames) / rate;
    auto finish = [&](const std::string& why) {
        grid.bpm = 0.0;
        grid.confidence = 0.0;
        grid.beats.clear();
        grid.downbeats.clear();
        grid.message = grid.message.empty() ? why : why + " " + grid.message;
        return grid;
    };

    double peak = 0.0;
    for (std::size_t i = 0; i < mono.frames; ++i) peak = std::max(peak, std::abs(mono(i)));
    if (peak < kSilentPeak) return finish("The music is silent (nothing above -80 dBFS), so there are no beats.");

    const Onsets onsets = compute_onsets(mono, rate);
    const double fps = onsets.fps;
    const std::size_t frames = onsets.full.size();
    const std::vector<double> strength = peaks_above_local_mean(onsets.full, fps);
    const std::vector<double> lowStrength = peaks_above_local_mean(onsets.low, fps);
    const double lagMin = 60.0 * fps / options.maxBpm, lagMax = 60.0 * fps / options.minBpm;
    if (double(frames) < 4.0 * lagMax)
        return finish(std::format("The music is too short to find a beat: at least {:.0f} s are needed for {:.0f} BPM.",
                                  4.0 * lagMax / fps, options.minBpm));
    if (*std::max_element(strength.begin(), strength.end()) <= 0.0)
        return finish("The music has no onsets (a steady tone or noise), so there are no beats.");

    // ---- tempo ----
    const std::size_t maxLag = std::size_t(std::ceil(2.0 * lagMax)) + 2;
    std::vector<double> r(maxLag + 1, 0.0);
    for (std::size_t lag = 0; lag <= maxLag; ++lag) {
        double s = 0.0;
        for (std::size_t t = 0; t + lag < frames; ++t) s += strength[t] * strength[t + lag];
        r[lag] = s / double(frames - lag);
    }
    auto score = [&](double lag) {
        return tempo_prior(60.0 * fps / lag) * (at_lag(r, lag) + 0.5 * at_lag(r, 2.0 * lag));
    };
    double bestLag = lagMin, bestScore = -1.0;
    for (double lag = lagMin; lag <= lagMax; lag += 0.1)
        if (const double s = score(lag); s > bestScore) {
            bestScore = s;
            bestLag = lag;
        }
    // A tempo and its double: when the double has about as much evidence, it is the beat (a pulse that is its own half is
    // an off-beat of the faster one, never the other way round). The prior is inside `score`, so 200 BPM does not win it.
    if (bestLag / 2.0 >= lagMin) {
        double dLag = bestLag / 2.0, dScore = -1.0;
        for (double lag = bestLag * 0.485; lag <= bestLag * 0.515 && lag >= lagMin; lag += 0.05)
            if (const double s = score(lag); s > dScore) {
                dScore = s;
                dLag = lag;
            }
        if (dScore >= 0.85 * bestScore) bestLag = dLag;
    }
    const double period = bestLag;
    grid.confidence = r[0] > 0.0 ? std::clamp(at_lag(r, period) / r[0], 0.0, 1.0) : 0.0;
    if (grid.confidence < kMinConfidence)
        return finish("No steady beat was found: the onsets repeat at no tempo in the range " +
                      std::format("{:.0f}..{:.0f} BPM.", options.minBpm, options.maxBpm));

    // ---- beats ----
    std::vector<double> score_c(frames, 0.0);
    std::vector<std::int64_t> from(frames, -1);
    const std::int64_t gapMin = std::max<std::int64_t>(1, std::int64_t(std::lround(period / 2.0))),
                       gapMax = std::int64_t(std::lround(2.0 * period));
    std::vector<double> penalty(std::size_t(gapMax) + 1, 0.0);
    for (std::int64_t d = gapMin; d <= gapMax; ++d) {
        const double l = std::log(double(d) / period);
        penalty[std::size_t(d)] = kTightness * l * l;
    }
    for (std::size_t t = 0; t < frames; ++t) {
        double best = 0.0;  // a chain starts here unless an earlier beat is worth more than nothing
        std::int64_t arg = -1;
        for (std::int64_t d = gapMin; d <= gapMax && std::int64_t(t) - d >= 0; ++d) {
            const std::size_t tau = t - std::size_t(d);
            const double v = score_c[tau] - penalty[std::size_t(d)];
            if (v > best) {
                best = v;
                arg = std::int64_t(tau);
            }
        }
        score_c[t] = strength[t] + best;
        from[t] = arg;
    }
    std::size_t end = frames - 1;
    {
        const std::size_t tailStart = frames > std::size_t(gapMax) ? frames - std::size_t(gapMax) : 0;
        double bestEnd = -1.0;
        for (std::size_t t = tailStart; t < frames; ++t)
            if (score_c[t] > bestEnd) {
                bestEnd = score_c[t];
                end = t;
            }
    }
    std::vector<std::size_t> beatFrames;
    for (std::int64_t t = std::int64_t(end); t >= 0; t = from[std::size_t(t)]) beatFrames.push_back(std::size_t(t));
    std::reverse(beatFrames.begin(), beatFrames.end());
    if (beatFrames.size() < 2) return finish("No steady beat was found: fewer than two beats fit the music.");

    // ---- put each beat on its attack ----
    // A 1 ms envelope of the first difference of the signal (it follows attacks, not the low drone), in dB.
    const std::size_t bin = std::max<std::size_t>(1, std::size_t(rate / 1000));
    const std::size_t bins = mono.frames / bin;
    std::vector<double> envelope(bins, -100.0);
    {
        double last = mono(0);
        for (std::size_t k = 0; k < bins; ++k) {
            double e = 0.0;
            for (std::size_t i = k * bin; i < (k + 1) * bin; ++i) {
                const double v = mono(i), d = v - last;
                e += d * d;
                last = v;
            }
            envelope[k] = 10.0 * std::log10(e / double(bin) + 1e-10);
        }
    }
    const double binSeconds = double(bin) / rate, windowSeconds = double(onsets.window) / rate;
    // The sharpest rise of the envelope in [t0, t1] seconds (before the start of the file it is silence), if it rises by
    // at least `minRise` dB: the time of the attack.
    auto attack_in = [&](double t0, double t1, double minRise) -> std::optional<double> {
        const std::int64_t lo = std::max<std::int64_t>(0, std::int64_t(t0 / binSeconds)),
                           hi = std::min<std::int64_t>(std::int64_t(bins) - 1, std::int64_t(t1 / binSeconds));
        double bestRise = minRise;
        std::optional<double> at;
        for (std::int64_t k = lo; k <= hi; ++k) {
            const double before = k >= 2 ? envelope[std::size_t(k - 2)] : -100.0;
            if (const double rise = envelope[std::size_t(k)] - before; rise > bestRise) {
                bestRise = rise;
                at = (double(k) - 0.5) * binSeconds;
            }
        }
        return at;
    };
    std::vector<double> beats, accent;  // accent: how hard each beat hits (the bar step reads it)
    auto accent_at = [&](std::size_t f) {
        double a = 0.0, b = 0.0;
        for (std::size_t g = f >= 2 ? f - 2 : 0; g <= std::min(frames - 1, f + 2); ++g) {
            a = std::max(a, strength[g]);
            b = std::max(b, lowStrength[g]);
        }
        return a + b;
    };
    for (std::size_t f : beatFrames) {
        const double t = double(f) * onsets.hop / rate;  // centre of the frame
        // The flux of a frame peaks when the window has just taken in the attack: it lies up to half a window after t.
        // No clear attack: the middle of where it can be.
        const double at =
            std::max(0.0, attack_in(t - 0.02, t + 0.5 * windowSeconds + 0.01, 3.0).value_or(t + 0.25 * windowSeconds));
        if (!beats.empty() && at <= beats.back() + 0.05) continue;
        beats.push_back(at);
        accent.push_back(accent_at(f));
    }
    if (beats.size() < 2) return finish("No steady beat was found: fewer than two beats fit the music.");
    // The first frame has no frame before it, so a hit at the very start (or within one window of it) shows no flux: the
    // grid is carried back over it while the envelope shows an attack where the period says it should be.
    {
        const double step = (beats.back() - beats.front()) / double(beats.size() - 1);
        for (double c = beats.front() - step; c >= -0.03 && step > 0.0; c = beats.front() - step) {
            const auto at = attack_in(std::max(0.0, c - 0.02), c + 0.02, 6.0);
            if (!at) break;
            beats.insert(beats.begin(), *at);
            accent.insert(accent.begin(), accent.front());
        }
    }

    // The tempo of the grid that was found: the median of the time of 8 beats over 8, robust to a missed or a late beat.
    {
        const std::size_t k = std::min<std::size_t>(8, beats.size() - 1);
        std::vector<double> spans;
        for (std::size_t i = 0; i + k < beats.size(); ++i) spans.push_back((beats[i + k] - beats[i]) / double(k));
        std::sort(spans.begin(), spans.end());
        const double mid = spans[spans.size() / 2];
        grid.bpm = mid > 0.0 ? 60.0 / mid : 60.0 * fps / period;
    }
    grid.offset = beats.front();

    // ---- bars ----
    grid.meterGuess = 4;
    {
        double bestContrast = pick_phase(accent, 4).contrast;
        const double c3 = pick_phase(accent, 3).contrast, c2 = pick_phase(accent, 2).contrast;
        if (c3 > bestContrast * 1.15) {
            grid.meterGuess = 3;
            bestContrast = c3;
        }
        if (c2 > bestContrast * 1.5) grid.meterGuess = 2;
    }
    if (options.meter == 0) grid.meter = grid.meterGuess;
    grid.beatsPerBar = grid.meter;
    const int phase = beats.size() >= std::size_t(2 * grid.meter) ? pick_phase(accent, grid.meter).best : 0;
    for (std::size_t i = std::size_t(phase); i < beats.size(); i += std::size_t(grid.meter))
        grid.downbeats.push_back(beats[i]);
    grid.beats = std::move(beats);
    return grid;
}

}  // namespace fa
