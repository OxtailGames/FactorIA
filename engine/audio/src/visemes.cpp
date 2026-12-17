// analyze_visemes (visemes.h): a decoded clip to a visemes track. The per-frame features and the classifier are in
// visemes_bands.cpp, the text rules in visemes_g2p.cpp, the alignment of a text to the voice in visemes_align.cpp.
//
//   1. Mono mix, then a 32 ms window every 10 ms: VisemeBands per frame.
//   2. The clip's own levels: the loud end (the 95th percentile of the loudness) and the floor (the 10th) set the thresholds of
//      voice activity (on at 4% of the loud end and 3x the floor, off at 60% of that), and the median formants of the voiced
//      frames scale the vowel space (a small voice has higher formants).
//   3. No transcript: every frame is classified, short hisses next to a vowel become stops (PP, kk, DD by where their energy is),
//      a short silence between sounds becomes the closure of the stop that follows, a mode filter over 5 frames removes flicker, runs
//      shorter than the minimum hold (50 ms; 20 ms for stops) merge into their longer neighbour, and each run becomes a cue at the
//      middle of the transition into it.
//   4. Transcript: the voice-activity stretches (gaps under 120 ms bridged) and the peaks of the low-band energy in them are the
//      syllables of the voice; the text's phonemes are laid on them (visemes_align.cpp).
#include "fa/audio/visemes.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <format>
#include <new>

#include "visemes_align.h"
#include "visemes_g2p.h"

namespace fa {

namespace {

using namespace audio_detail;

constexpr double kFrameSeconds = 0.032, kHopSeconds = 0.01;
constexpr int kMinRate = 8000, kMaxRate = 384000;
// What the analysis may hold at its peak, counted per 10 ms frame (see frame_bytes): the features, the label and level arrays, the
// run lists and a share of the alignment table. 512 MiB at 256 bytes a frame is about 5.8 hours of speech.
constexpr std::size_t kDefaultMemoryBudget = std::size_t(512) << 20;
constexpr int kBridgeFrames = 12;  // silences shorter than this inside speech are not pauses

bool is_vowel_viseme(Viseme v) {
    return v == Viseme::aa || v == Viseme::E || v == Viseme::I || v == Viseme::O || v == Viseme::U;
}
bool is_hiss(Viseme v) { return v == Viseme::SS || v == Viseme::CH || v == Viseme::FF || v == Viseme::TH; }
bool is_stop(Viseme v) { return v == Viseme::PP || v == Viseme::DD || v == Viseme::kk; }

struct FrameLabel {
    Viseme v = Viseme::sil;
    float w = 1.0f;
};

float percentile(std::vector<float> values, double p) {
    if (values.empty()) return 0.0f;
    const std::size_t k = std::min(values.size() - 1, std::size_t(p * double(values.size() - 1)));
    std::nth_element(values.begin(), values.begin() + std::ptrdiff_t(k), values.end());
    return values[k];
}

// One track with only `sil` (an empty, silent or unusable clip).
VisemeTrack silent_track(const DecodedAudio& audio, const VisemeAnalysisOptions& options, double seconds) {
    VisemeTrack t;
    t.audio = options.audio;
    t.language = options.language;
    t.seconds = std::round(seconds * 1000.0) / 1000.0;
    t.cues.push_back({0.0, Viseme::sil, 1.0f});
    (void)audio;
    return t;
}

// The runs of equal label; each merges into a neighbour while it is shorter than its minimum hold.
struct Run {
    std::size_t first = 0, count = 0;
    FrameLabel label;
};

std::vector<Run> make_runs(const std::vector<FrameLabel>& labels) {
    std::vector<Run> runs;
    for (std::size_t f = 0; f < labels.size(); ++f) {
        if (!runs.empty() && runs.back().label.v == labels[f].v) {
            ++runs.back().count;
            runs.back().label.w += labels[f].w;  // a sum for now: the mean when the run is closed
        } else {
            runs.push_back({f, 1, labels[f]});
        }
    }
    return runs;
}

void merge_short_runs(std::vector<Run>& runs, std::size_t holdFrames, std::size_t stopHoldFrames) {
    auto need = [&](const Run& r) { return is_stop(r.label.v) ? stopHoldFrames : holdFrames; };
    for (int pass = 0; pass < 4; ++pass) {
        bool changed = false;
        std::vector<Run> out;
        for (std::size_t i = 0; i < runs.size(); ++i) {
            Run r = runs[i];
            if (r.count < need(r) && (!out.empty() || i + 1 < runs.size())) {
                const bool intoPrev = !out.empty() && (i + 1 >= runs.size() || out.back().count >= runs[i + 1].count);
                if (intoPrev) {
                    out.back().label.w += r.label.w;
                    out.back().count += r.count;
                } else {
                    runs[i + 1].first = r.first;
                    runs[i + 1].count += r.count;
                    runs[i + 1].label.w += r.label.w;
                }
                changed = true;
                continue;
            }
            if (!out.empty() && out.back().label.v == r.label.v) {
                out.back().label.w += r.label.w;
                out.back().count += r.count;
                changed = true;
            } else {
                out.push_back(r);
            }
        }
        runs = std::move(out);
        if (!changed) break;
    }
}

}  // namespace

namespace {

Error too_many_cues(std::size_t cues, std::size_t maxCues, double seconds) {
    return Error{std::format("The clip ({:.0f} s) would make {} cues; a visemes track holds at most {}.", seconds, cues,
                             maxCues),
                 "Split the clip into shorter pieces (one per line of dialogue is best) and make a track for each."};
}

// Worst-case bytes the analysis holds for each 10 ms frame (bands, rms, active, env, labels twice, runs, events, the alignment table).
constexpr std::size_t kFrameBytesOther = 120;

Result<VisemeTrack> analyze_impl(const DecodedAudio& audio, const VisemeAnalysisOptions& options,
                                 std::vector<std::string>* warnings) {
    auto warn = [&](std::string text) {
        if (warnings) warnings->push_back(std::move(text));
    };
    if (audio.channels < 1 || audio.channels > 2)
        return make_error(std::format("The clip has {} channels; the analysis reads one or two.", audio.channels),
                          "Decode it with decode_audio (it keeps the first one or two channels).");
    if (audio.samples.size() % std::size_t(audio.channels) != 0)
        return make_error(std::format("The clip has {} samples, not a whole number of {}-channel frames.",
                                      audio.samples.size(), audio.channels),
                          "Pass the interleaved samples exactly as decode_audio returned them.");
    const std::size_t frames = audio.frames();
    const std::size_t maxCues = options.maxCues > 0 ? std::min(options.maxCues, kMaxVisemeCues) : kMaxVisemeCues;
    if (frames > 0 && (audio.rate < kMinRate || audio.rate > kMaxRate))
        return make_error(std::format("The sample rate {} Hz is outside what the analysis reads ({} to {} Hz).",
                                      audio.rate, kMinRate, kMaxRate),
                          "Convert the clip to 44100 or 48000 Hz first (assets.import_audio does).");
    const double seconds = frames > 0 ? double(frames) / double(audio.rate) : 0.0;
    if (seconds > kMaxVisemeSeconds)
        return make_error(
            std::format("The clip is {:.0f} s long; a visemes track holds at most {:.0f} s (24 hours).", seconds,
                        kMaxVisemeSeconds),
            "Cut the clip into shorter pieces (one per line of dialogue is best) and make a track for each.");
    if (options.transcript.size() > kMaxVisemeTranscript)
        return make_error(
            std::format("The transcript is {} bytes; the analysis reads at most {}.", options.transcript.size(),
                        kMaxVisemeTranscript),
            "Split the voice and the text into shorter pieces (one per line of dialogue) and analyse each.");
    if (frames == 0) return silent_track(audio, options, 0.0);

    const int rate = audio.rate;
    const std::size_t hop = std::max<std::size_t>(1, std::size_t(std::lround(kHopSeconds * rate)));
    const std::size_t win = std::max<std::size_t>(64, std::size_t(std::lround(kFrameSeconds * rate)));
    const double hopSeconds = double(hop) / rate;
    const std::size_t nFrames = frames / hop + 1;
    // 64-bit with saturation: every array that grows with the clip is counted before the first one is allocated.
    const std::size_t budget = options.memoryBudget > 0 ? options.memoryBudget : kDefaultMemoryBudget;
    const std::size_t perFrame = sizeof(VisemeBands) + kFrameBytesOther + (audio.channels == 2 ? 4 * hop : 0);
    if (nFrames > budget / perFrame)
        return make_error(
            std::format("The clip is {:.0f} s long: analysing it would need more than {} MiB of memory.", seconds,
                        budget >> 20),
            "Cut the clip into shorter pieces (one per line of dialogue is best) and make a track for each.");

    // 1. Mono mix and per-frame features.
    std::vector<float> mixed;
    const float* mono = audio.samples.data();
    if (audio.channels == 2) {
        mixed.resize(frames);
        for (std::size_t i = 0; i < frames; ++i) {
            const float l = audio.samples[2 * i], r = audio.samples[2 * i + 1];
            mixed[i] = 0.5f * ((std::isfinite(l) ? l : 0.0f) + (std::isfinite(r) ? r : 0.0f));
        }
        mono = mixed.data();
    }
    std::vector<VisemeBands> bands(nFrames);
    {
        VisemeBandAnalyzer analyzer;
        std::vector<float> buf(win);
        for (std::size_t f = 0; f < nFrames; ++f) {
            const std::int64_t start = std::int64_t(f * hop) - std::int64_t(win / 2);
            for (std::size_t i = 0; i < win; ++i) {
                const std::int64_t at = start + std::int64_t(i);
                buf[i] = at >= 0 && std::size_t(at) < frames ? mono[std::size_t(at)] : 0.0f;
            }
            analyzer.compute(buf.data(), win, rate, bands[f]);
            if (f > 1) viseme_bands_set_rise(bands[f], bands[f - 2]);
        }
    }

    // 2. The clip's own levels.
    std::vector<float> rms(nFrames);
    for (std::size_t f = 0; f < nFrames; ++f) rms[f] = bands[f].rms;
    const float loud = percentile(rms, 0.95), floorRms = percentile(rms, 0.10);
    if (!(loud > 1e-4f)) return silent_track(audio, options, seconds);
    const float on = std::min(std::max({2e-4f, loud * 0.04f, floorRms * 3.0f}), loud * 0.25f), off = on * 0.6f;
    std::vector<std::uint8_t> active(nFrames, 0);
    {
        bool state = false;
        for (std::size_t f = 0; f < nFrames; ++f) {
            state = state ? rms[f] >= off : rms[f] >= on;
            active[f] = state ? 1 : 0;
        }
    }
    std::vector<float> voicedRms, f1s, f2s;
    for (std::size_t f = 0; f < nFrames; ++f)
        if (active[f] && bands[f].voicing >= 0.5f && (bands[f].lowRatio >= 0.3f || bands[f].voicing >= 0.75f) &&
            bands[f].zcr < 0.3f) {
            voicedRms.push_back(rms[f]);
            if (bands[f].f1 > 0.0f && bands[f].f2 > 0.0f) {
                f1s.push_back(bands[f].f1);
                f2s.push_back(bands[f].f2);
            }
        }
    VisemeClassifier classifier;
    classifier.silenceRms = off;
    classifier.refRms = voicedRms.empty() ? loud : percentile(voicedRms, 0.9);
    // The scale is a median over every voiced frame, so it depends on the vowel mix of the clip as much as on the voice: it is
    // kept narrow (0.9..1.12) on purpose, and a voice whose formants sit far from the adult ones (a child) may confuse
    // neighbouring vowels. A transcript fixes that (it says which vowel comes).
    if (double(f1s.size()) * hopSeconds >= 0.5)  // enough voice to know the speaker's vowel space
        classifier.formantScale = std::clamp((percentile(f1s, 0.5) + percentile(f2s, 0.5)) / 2000.0f, 0.9f, 1.12f);

    // The voice-activity stretches (needed by the transcript path, and to know if anything is said at all).
    VoiceMap map;
    {
        std::size_t f = 0;
        while (f < nFrames) {
            if (!active[f]) {
                ++f;
                continue;
            }
            std::size_t last = f, g = f + 1;
            while (g < nFrames && g - last <= std::size_t(kBridgeFrames)) {
                if (active[g]) last = g;
                ++g;
            }
            if (last - f + 1 >= 3) {
                VoiceSegment s;
                s.start = std::max(0.0, (double(f) - 0.5) * hopSeconds);
                s.end = std::min(seconds, (double(last) + 0.5) * hopSeconds);
                map.segments.push_back(s);
            }
            f = last + 1;
        }
        map.build();
    }
    if (map.segments.empty()) return silent_track(audio, options, seconds);

    VisemeTrack track;
    track.audio = options.audio;
    track.language = options.language;
    track.seconds = std::round(seconds * 1000.0) / 1000.0;

    // 4. A transcript: lay its phonemes on the syllables of the voice.
    bool usedText = false;
    if (!options.transcript.empty()) {
        G2pLanguage lang = G2pLanguage::generic;
        const bool known = g2p_language_from(options.language, lang);
        if (!known)
            warn(
                options.language.empty()
                    ? "The transcript has no `language`: it is read with Spanish-like letter rules. Set `language` to "
                      "\"en\" or "
                      "\"es\" for the rules of those languages."
                    : std::format(
                          "The language '{}' has no rules of its own: the transcript is read with Spanish-like letter "
                          "rules, which are close for most Latin-script languages. The rules that exist are \"en\" and "
                          "\"es\".",
                          options.language));
        const TextPlan plan = plan_text(options.transcript, lang);
        if (plan.skipped > 0)
            warn(std::format(
                "{} character(s) of the transcript are not letters of a language this analysis reads (digits, symbols "
                "or other scripts) and were left out: write numbers as words.",
                plan.skipped));
        if (plan.syllables.empty()) {
            warn("The transcript has no words to read; the voice is analysed without it.");
        } else {
            std::vector<float> env(nFrames, -120.0f);
            for (std::size_t f = 0; f < nFrames; ++f)
                if (active[f]) env[f] = bands[f].lowDb - (bands[f].voicing < 0.4f ? 15.0f : 0.0f);
            const std::vector<Nucleus> nuclei = find_nuclei(env, hopSeconds, map);
            AlignResult aligned = lay_text_on_voice(plan, map, nuclei);
            for (std::string& w : aligned.warnings) warn(std::move(w));
            finalize_cues(aligned.events, track);
            usedText = true;
            if (track.cues.size() > maxCues) return too_many_cues(track.cues.size(), maxCues, seconds);
        }
    }
    if (usedText) return track;

    // 3. No transcript: classify every frame.
    std::vector<FrameLabel> labels(nFrames);
    for (std::size_t f = 0; f < nFrames; ++f) {
        if (!active[f]) continue;  // sil
        VisemeWeights w;
        classify_viseme_bands(bands[f], classifier, w);
        const Viseme v = viseme_dominant(w);
        labels[f] = {v, v == Viseme::sil ? 1.0f : std::max(0.3f, w[std::size_t(v)])};
    }
    {  // a mode filter over 5 frames takes out one-frame flicker
        std::vector<FrameLabel> smooth = labels;
        for (std::size_t f = 0; f < nFrames; ++f) {
            std::array<int, kVisemeCount> count{};
            std::array<float, kVisemeCount> weight{};
            const std::size_t lo = f >= 2 ? f - 2 : 0, hi = std::min(nFrames - 1, f + 2);
            for (std::size_t g = lo; g <= hi; ++g) {
                ++count[std::size_t(labels[g].v)];
                weight[std::size_t(labels[g].v)] += labels[g].w;
            }
            std::size_t best = std::size_t(labels[f].v);
            for (std::size_t v = 0; v < count.size(); ++v)
                if (count[v] > count[best]) best = v;
            smooth[f] = {Viseme(best), weight[best] / float(count[best])};
        }
        labels = std::move(smooth);
    }
    {  // stops: a short hiss before a vowel is a burst; a short silence before a burst is its closure
        std::vector<Run> runs = make_runs(labels);
        for (std::size_t i = 0; i < runs.size(); ++i) {
            Run& r = runs[i];
            if (is_hiss(r.label.v) && r.count <= 3 && i + 1 < runs.size() && is_vowel_viseme(runs[i + 1].label.v)) {
                double c = 0.0;
                for (std::size_t f = r.first; f < r.first + r.count; ++f) c += bands[f].centroid;
                c /= double(r.count);
                const Viseme stop = c < 1800.0 ? Viseme::PP : c < 3600.0 ? Viseme::kk : Viseme::DD;
                for (std::size_t f = r.first; f < r.first + r.count; ++f) labels[f] = {stop, 0.8f};
            }
        }
        runs = make_runs(labels);
        for (std::size_t i = 1; i + 1 < runs.size(); ++i) {
            Run& r = runs[i];
            if (r.label.v == Viseme::sil && r.count >= 2 && r.count <= 10) {
                const Viseme next = runs[i + 1].label.v;
                const Viseme closure = is_stop(next) ? next : Viseme::PP;
                for (std::size_t f = r.first; f < r.first + r.count; ++f) labels[f] = {closure, 0.9f};
            }
        }
    }
    std::vector<Run> runs = make_runs(labels);
    merge_short_runs(runs, 5, 2);

    std::vector<CueEvent> events;
    for (const Run& r : runs) {
        CueEvent e;
        e.t = r.first == 0 ? 0.0 : (double(r.first) - 0.5) * hopSeconds;
        e.viseme = r.label.v;
        e.weight = r.label.v == Viseme::sil ? 1.0f : std::clamp(r.label.w / float(r.count), 0.4f, 1.0f);
        events.push_back(e);
    }
    finalize_cues(events, track);
    if (track.cues.size() > maxCues) return too_many_cues(track.cues.size(), maxCues, seconds);
    return track;
}

}  // namespace

Result<VisemeTrack> analyze_visemes(const DecodedAudio& audio, const VisemeAnalysisOptions& options,
                                    std::vector<std::string>* warnings) {
    // No exception crosses the module: a clip that still does not fit in memory is the same error as one over the budget.
    try {
        return analyze_impl(audio, options, warnings);
    } catch (const std::bad_alloc&) {
        return make_error(
            "There is not enough memory to analyse this clip.",
            "Cut the clip into shorter pieces (one per line of dialogue is best) and make a track for each.");
    }
}

}  // namespace fa
