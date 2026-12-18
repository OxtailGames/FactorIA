// Visemes from a voice clip (M108): the mouth shapes of a recorded voice, as the `*.visemes.json` track of fa/scene/viseme.h.
//
// Two layers:
//   * Frame features (`VisemeBandAnalyzer`, `compute_viseme_bands`, `classify_viseme_bands`): one short window of samples in, the
//     mouth shape of that instant out. They allocate nothing per call and cost a few microseconds, so the live lip sync of a
//     playing voice can call them on the main thread from an audio tap; `analyze_visemes` uses the same functions per frame.
//   * `analyze_visemes`: a whole decoded clip in, a track out. Without a transcript it classifies every 10 ms frame and merges
//     the frames into cues; with one it reads the text with grapheme-to-phoneme rules (Spanish and English), finds the syllables
//     of the voice and lays the text's phonemes on them. docs/animation/ANIMATION_FACES.md, "Making a visemes track".
//
// Deterministic: pure floating-point math, no clock, no randomness; the same input gives the same track.
#pragma once

#include <array>
#include <cstddef>
#include <memory>
#include <string>
#include <vector>

#include "fa/audio/analysis.h"
#include "fa/core/types.h"
#include "fa/scene/viseme.h"

namespace fa {

// -------------------------------------------------------------------------------------------------------------- features --

inline constexpr int kVisemeBandCount = 24;

// What one window of voice looks like (compute_viseme_bands): enough to pick a mouth shape without keeping the samples.
struct VisemeBands {
    // Energy of 24 bands spaced like the ear hears them (mel scale) between 100 Hz and ~7.6 kHz (less for a low sample rate), in
    // dB where a full-scale sine is 0 dB; -120 for none.
    std::array<float, kVisemeBandCount> bandDb{};
    float rms = 0.0f;        // 0..1, the loudness of the window (mean removed)
    float zcr = 0.0f;        // 0..1, zero crossings per sample
    float highRatio = 0.0f;  // 0..1, the share of the energy above 4 kHz
    float lowRatio = 0.0f;   // 0..1, the share of the energy below 700 Hz
    float centroid = 0.0f;   // Hz, where the energy is centred (150 Hz..)
    float voicing = 0.0f;    // 0..1, how periodic the window is (a voice 0.6 to 1, a hiss under 0.3)
    float lowDb =
        -120.0f;  // dB of the energy between 100 Hz and 1.5 kHz (what a vowel carries; the syllable beat of speech)
    float f1 = 0.0f, f2 = 0.0f;  // Hz, the first two resonances of the vocal tract (0 = none found)
    float rise = 0.0f;  // dB louder than the window before (0 when the caller has none: see viseme_bands_set_rise)
};

// Computes the features of `n` mono samples (any rate from 8000 to 384000 Hz; about 25 to 35 ms is best: it uses the last
// ~32 ms). A NaN or infinite sample reads as silence; fewer than 32 samples or an unusable rate give an all-zero result with
// bandDb at -120. After construction it allocates nothing: keep one per thread (or per voice). Pass the same `n` and rate on every
// call: a different count (or rate) rebuilds the analysis window or the band edges, so a caller that has fewer samples pads them
// with silence in front instead (the live lip sync does: engine/runtime/src/lip_sync_live.cpp).
class VisemeBandAnalyzer {
public:
    VisemeBandAnalyzer();
    ~VisemeBandAnalyzer();
    VisemeBandAnalyzer(const VisemeBandAnalyzer&) = delete;
    VisemeBandAnalyzer& operator=(const VisemeBandAnalyzer&) = delete;
    void compute(const float* mono, std::size_t n, int sampleRate, VisemeBands& out);

private:
    struct Impl;
    std::unique_ptr<Impl> impl_;
};
// The same with an analyzer of the calling thread's own (built on the thread's first call, which allocates; shared by every
// caller on that thread, so callers with different counts rebuild its window in turn: a per-frame caller owns an analyzer).
void compute_viseme_bands(const float* mono, std::size_t n, int sampleRate, VisemeBands& out);
// Sets `cur.rise` from the window before it.
void viseme_bands_set_rise(VisemeBands& cur, const VisemeBands& previous);

// What the classification needs to know about the clip: defaults suit one window on its own.
struct VisemeClassifier {
    float silenceRms = 0.002f;  // below this loudness (about -54 dBFS) the mouth is shut
    float refRms =
        0.0f;  // the loudness of the voice at its loudest vowels (0 = unknown): with it a quiet voiced sound is a
               // nasal (nn), a weak hiss is f or th, and vowels open wider the louder they are
    float formantScale =
        1.0f;  // the voice's formants over the average one's (>1 a small voice): the vowel space is stretched by it
};
// The mouth shape of one window: silence -> sil; voiced -> the vowel (aa E I O U: the nearest to F1 and F2, with a second shape
// when it is close) or nn; a hiss -> SS, CH, FF or TH by where its energy is; a burst (`rise` at least 9 dB) -> PP, kk or DD.
// At most three weights are non-zero, none is negative and their sum is at most 1.
void classify_viseme_bands(const VisemeBands& bands, VisemeWeights& out);
void classify_viseme_bands(const VisemeBands& bands, const VisemeClassifier& classifier, VisemeWeights& out);

// ------------------------------------------------------------------------------------------------------------- the clip --

// The longest transcript read, in bytes.
inline constexpr std::size_t kMaxVisemeTranscript = 100000;

struct VisemeAnalysisOptions {
    // What is said. Empty = classify the sound alone (every vowel and hiss is found, but not r, th/f or the stops' place).
    std::string transcript;
    // "en" or "es" (also "en-US", "es_MX", any case): the rules that read the transcript. Another or empty language with a
    // transcript reads it as Spanish does (near-phonemic) and warns. Stored in the track.
    std::string language;
    // The project path of the clip, stored in the track's `audio` (informative).
    std::string audio;
    // The most cues the track may have (0 or more than kMaxVisemeCues = kMaxVisemeCues, the document's limit): more is an error
    // that says to split the clip, since the track could not be written.
    std::size_t maxCues = 0;
    // The most memory the analysis may need at its peak, in bytes (0 = 512 MiB, 256 bytes per 10 ms, about 5.8 hours of speech); a longer clip is an error
    // before anything is allocated. Lower it to test the limit.
    std::size_t memoryBudget = 0;
};

// Analyses a decoded clip (one or two channels, 8000 to 384000 Hz). `warnings` (may be null) gets one line for anything the
// result is worse for: an unknown language, characters the rules do not read, a text that does not seem to fit the audio.
// The track has `seconds` = the clip's length, starts with `sil` at 0, has cues ascending and at least kVisemeMinGap apart, and
// `sil` at the start and end of each pause. NaN or infinite samples read as silence; an empty or silent clip gives a track with
// one `sil` cue. An error is for a clip or text that cannot be used (too long, a bad rate), and says how to fix it.
Result<VisemeTrack> analyze_visemes(const DecodedAudio& audio, const VisemeAnalysisOptions& options,
                                    std::vector<std::string>* warnings = nullptr);

}  // namespace fa
