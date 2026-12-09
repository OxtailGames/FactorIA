// What the engine and the tools know about an audio file without playing it: where its bytes come from, how loud it
// is (ITU-R BS.1770-4 / EBU R128), whether it streams, and the `analysis` record that keeps a measurement in assets.json.
//
// The measurement is cached per file in assets.json ("analysis": loudnessLufs, peakDb, seconds, bytes, sha256), written
// by `assets.analyze_audio` and by exports (docs/ASSETS.md). A cached value only counts while `bytes` and `sha256` still
// describe the file, so editing a sound never leaves a stale gain behind.
#pragma once

#include <cstdint>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

// What integrated loudness reads for a clip with nothing above the -70 LUFS gate (silence).
inline constexpr double kSilentLufs = -70.0;

// A clip file read through the VFS: `path` when it exists, else its twin `<path>.qoa` (an export replaces
// assets/x.wav by assets/x.wav.qoa). AudioFile::path is the file that was read. The error is the VFS's, for `path`.
struct AudioFile {
    std::string path;
    std::vector<std::uint8_t> bytes;
};
Result<AudioFile> read_audio_file(std::string_view path);
// The file read_audio_file would read for `path` ("" when there is none): `path` itself, else its `.qoa` twin. Checks only that it exists
// (what a validator needs); the audio system and this share the rule, so a sound the game can play is never reported missing.
std::string resolve_audio_path(std::string_view path);

// How loud a clip plays: the mixer feeds a mono clip to both sides and takes the first two channels of any other, and
// that is what is measured. K-weighting filters derived for the file's own rate, 400 ms blocks every 100 ms, absolute
// gate -70 LUFS, relative gate -10 LU. A clip shorter than one block is measured as a single block padded with silence.
// Decodes a little at a time, so a long track costs time but no memory. `extension` is ".wav", ".ogg", ".mp3" or ".qoa".
struct Loudness {
    double integratedLufs = kSilentLufs;
    double peakDb = -200.0;  // sample peak in dBFS (-200 for digital silence)
    double seconds = 0.0;
};
Result<Loudness> measure_loudness(std::span<const std::uint8_t> encoded, std::string_view extension);

// A whole clip decoded as the mixer hears it before resampling: interleaved float frames at the file's own rate, the
// first one or two channels only (a mono clip feeds both sides, a clip with more channels contributes its first two).
struct DecodedAudio {
    int channels = 0;  // 1 or 2
    int rate = 0;
    std::vector<float> samples;  // frames * channels
    std::size_t frames() const { return channels > 0 ? samples.size() / std::size_t(channels) : 0; }
};
// Decodes the clip into memory (a 3-minute stereo track holds about 60 MB); `maxSeconds` > 0 stops reading there.
// `mono`: keep one channel, the mean of the first two, so an analysis that only needs the mean holds half the memory.
Result<DecodedAudio> decode_audio(std::span<const std::uint8_t> encoded, std::string_view extension,
                                  double maxSeconds = 0.0, bool mono = false);

// Loudness over time, K-weighted like measure_loudness: one value per 100 ms hop. `momentary[i]` is the loudness of the
// 400 ms ending at the end of hop i (a shorter window at the start), `shortTerm[i]` that of the 3 s ending there. LUFS,
// -80 for silence.
struct LoudnessCurve {
    double hopSeconds = 0.1;
    std::vector<float> momentary, shortTerm;
};
LoudnessCurve loudness_curve(const DecodedAudio& audio);

// Gain in dB that plays a clip of this loudness at `targetLufs`: at most 24 dB either way, and cut where the loudest
// sample would pass -1 dBFS (there is no limiter). 0 for a silent clip.
double normalization_gain_db(const Loudness& loudness, double targetLufs);

// Whether a clip of `seconds` streams for the import setting `stream`: "always", or "auto" and longer than 10 seconds.
bool clip_streams(std::string_view stream, double seconds);

// The `analysis` keys that record a measurement of `encoded` (the exact bytes measured), to merge into an asset's entry.
Json loudness_analysis(const Loudness& loudness, std::span<const std::uint8_t> encoded);
// The measurement an entry's `analysis` holds for `encoded`; nothing when it is missing or does not describe these bytes.
std::optional<Loudness> cached_loudness(const Json& analysis, std::span<const std::uint8_t> encoded);

// ---- beats and bars ---------------------------------------------------------------------------------------------------

struct SongDoc;  // song.h

// Where the beats and bars of a piece of music fall, in seconds from its start.
struct BeatGrid {
    std::string source;       // "song" (exact, from the data) or "audio" (estimated)
    double bpm = 0.0;         // beats per minute (for a song: of the pulse in `beats`, see song_beat_times)
    double confidence = 0.0;  // 0..1: 1 for a song; for audio how regularly the onsets repeat at `bpm`: the
    // autocorrelation of the onset strength at the beat period over its value at lag 0. Steady
    // clicks are 0.8 to 1, a beat under a hiss about 0.5, white noise 0.27 to 0.32; below 0.35
    // the analysis answers "No steady beat" (no beats, bpm 0, confidence 0)
    int meter = 4;        // beats per bar used for `downbeats`
    int beatsPerBar = 4;  // the same, as the grid counts it (also when no beat was found: the meter that was asked)
    int meterGuess =
        0;  // audio only: 2, 3 or 4, the bar length whose first beat stands out most (0 for a song, and when
            // no beat was found)
    double offset = 0.0;            // time of the first beat
    double seconds = 0.0;           // length analysed (a song: its whole length)
    bool truncated = false;         // audio only: longer than BeatOptions::maxSeconds, the rest was not analysed
    std::vector<double> beats;      // every beat, bars' first beats included
    std::vector<double> downbeats;  // the first beat of every bar
    std::string message;            // why `beats` is empty, or what was cut
};

// The exact grid of a song: a beat every strong pulse of its meter (every beat; every third eighth in 6/8, 9/8, 12/8) and
// a bar start every bar, at the seconds of the tick they fall on (SongDoc::ticks_to_seconds), up to the song's end.
Result<BeatGrid> song_beat_times(const SongDoc& song);

struct BeatOptions {
    double minBpm = 60.0, maxBpm = 200.0;  // the tempo range searched
    int meter = 4;                         // beats per bar for the downbeats; 0 = guess among 2, 3 and 4
    double maxSeconds = 600.0;             // analyse at most this much (0 = all): the work is bounded for long files
};
// Finds the beats and bars of music from decoded `samples` (interleaved, `channels` of them, at `rate` Hz, 8000 to 384000).
// A NaN or infinite sample reads as silence. Deterministic.
// Silence, music too short for the tempo range and music with no steady beat are not errors: the grid has no beats and
// `message` says why. An error is only for arguments that cannot be used.
Result<BeatGrid> detect_beats(std::span<const float> samples, int channels, int rate, const BeatOptions& options = {});

}  // namespace fa
