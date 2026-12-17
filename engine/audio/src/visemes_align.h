// Laying a text on a voice (visemes.h, analyze_visemes with a transcript): the voice-activity segments, the syllable peaks of the
// voice, the alignment of the text's syllables to them and the cues that come out. Internal to engine/audio.
#pragma once

#include <cstddef>
#include <string>
#include <vector>

#include "fa/scene/viseme.h"
#include "visemes_g2p.h"

namespace fa::audio_detail {

struct VoiceSegment {
    double start = 0.0, end = 0.0;  // seconds
};

// The stretches of the clip where somebody speaks, and a clock that runs only inside them ("voiced time"): the text is laid out
// in voiced time, so pauses of any length do not shift the syllables after them.
struct VoiceMap {
    std::vector<VoiceSegment> segments;  // ascending, disjoint
    std::vector<double> before;          // voiced seconds before each segment
    double total = 0.0;

    void build();
    double voiced_at(double t) const;
    double time_at(double voiced) const;
    std::size_t segment_at(double t) const;  // the segment holding t, else the nearest one (segments must not be empty)
};

// One syllable of the voice: a peak of its low-band energy.
struct Nucleus {
    double t = 0.0;           // time of the peak
    double a = 0.0, b = 0.0;  // the valleys on either side (or the segment's edge): the syllable's own stretch
    float prominence = 0.0f;  // dB above the higher neighbouring valley
    bool gapAfter = false;    // a pause of 0.2 s or more follows (or the clip ends)
    double voiced = 0.0;      // t in voiced time
    std::size_t segment = 0;
};

// Finds the syllable peaks inside every segment. `env[f]` is the low-band energy in dB of frame f (time f * hop). Every segment
// gets at least one.
std::vector<Nucleus> find_nuclei(const std::vector<float>& env, double hop, const VoiceMap& map);

// One thing the mouth does at an instant, before the cues are tidied.
struct CueEvent {
    double t = 0.0;
    Viseme viseme = Viseme::sil;
    float weight = 1.0f;
    int priority = 1;  // which of two events closer than 20 ms stays: vowels 3, lips and silence 2, the rest 1
};

struct AlignResult {
    std::vector<CueEvent> events;
    std::vector<std::string> warnings;
};
// Aligns the syllables of `plan` to the nuclei (monotonic dynamic programming in a band around where the text puts each syllable)
// and gives each phoneme a time inside its syllable. Includes a `sil` at the end of every segment that holds a syllable.
AlignResult lay_text_on_voice(const TextPlan& plan, const VoiceMap& map, const std::vector<Nucleus>& nuclei);

// Sorts, rounds (to a millisecond), de-duplicates and spaces the events into the cues of `track` (starting with `sil` at 0, cues
// at least 2 ms apart, none after `track.seconds`).
void finalize_cues(std::vector<CueEvent>& events, VisemeTrack& track);

}  // namespace fa::audio_detail
