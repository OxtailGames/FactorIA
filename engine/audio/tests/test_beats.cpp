// Beats and bars (analysis.h: song_beat_times, detect_beats) on synthetic music: click tracks, an offset start, accents,
// noise and jitter, silence, and the exact grid of a song.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <limits>
#include <numbers>
#include <span>
#include <vector>

#include "fa/audio/analysis.h"
#include "fa/audio/song.h"

using namespace fa;

namespace {

constexpr int kRate = 44100;

// A deterministic noise source of the test's own (no engine random numbers involved).
struct Lcg {
    std::uint64_t state = 12345;
    double next() {  // -1..1
        state = state * 6364136223846793005ULL + 1442695040888963407ULL;
        return double(std::int64_t(state >> 11) - (std::int64_t(1) << 52)) / double(std::int64_t(1) << 52);
    }
};

// A drum-like burst: a decaying sine of `hz`, `amp` loud, starting at `start` seconds.
void add_hit(std::vector<float>& out, double start, double hz, double amp, int rate = kRate) {
    const std::size_t first = std::size_t(std::llround(start * rate));
    for (std::size_t i = 0; i < std::size_t(0.12 * rate) && first + i < out.size(); ++i) {
        const double t = double(i) / rate;
        out[first + i] += float(amp * std::exp(-t / 0.015) * std::sin(2.0 * std::numbers::pi * hz * t));
    }
}

struct Track {
    std::vector<float> samples;
    std::vector<double> beats;  // where the hits really are
};

// Hits every 60/bpm seconds from `offset`. With `perBar` > 0 the first hit of each bar is a louder low one.
Track make_track(double bpm, double seconds, double offset = 0.0, int perBar = 0, double jitter = 0.0,
                 double noise = 0.0, int rate = kRate) {
    Track t;
    t.samples.assign(std::size_t(seconds * rate), 0.0f);
    Lcg rng;
    const double period = 60.0 / bpm;
    int n = 0;
    for (double at = offset; at < seconds - 0.2; at += period, ++n) {
        const double actual = std::max(0.0, at + jitter * rng.next());
        const bool accent = perBar > 0 && n % perBar == 0;
        add_hit(t.samples, actual, accent ? 90.0 : 1000.0, accent ? 0.9 : 0.35, rate);
        if (accent) add_hit(t.samples, actual, 1000.0, 0.4, rate);
        t.beats.push_back(actual);
    }
    if (noise > 0.0)
        for (float& s : t.samples) s += float(noise * rng.next());
    return t;
}

// Every true hit has a detected beat within `tolerance` seconds, and the detected beats are about as many.
void check_beats(const BeatGrid& g, const Track& truth, double tolerance = 0.015) {
    REQUIRE_MESSAGE(!g.beats.empty(), g.message);
    for (double t : truth.beats) {
        double best = 1e9;
        for (double b : g.beats) best = std::min(best, std::abs(b - t));
        CHECK_MESSAGE(best <= tolerance, "no beat within ", tolerance, " s of the hit at ", t, " s (nearest ", best,
                      ")");
    }
    CHECK(g.beats.size() <= truth.beats.size() + 2);
}

BeatGrid detect(const Track& t, BeatOptions o = {}, int rate = kRate) {
    auto r = detect_beats(t.samples, 1, rate, o);
    REQUIRE_MESSAGE(bool(r), (r ? "" : r.error().message));
    return *r;
}

}  // namespace

TEST_CASE("detect_beats: click tracks at 90, 120, 128 and 174 BPM") {
    for (double bpm : {90.0, 120.0, 128.0, 174.0}) {
        CAPTURE(bpm);
        const Track t = make_track(bpm, 20.0);
        const BeatGrid g = detect(t);
        CHECK(g.source == "audio");
        CHECK(g.bpm == doctest::Approx(bpm).epsilon(0.01));
        CHECK(g.confidence > 0.5);
        check_beats(g, t);
        CHECK(g.offset <= 0.015);
    }
}

TEST_CASE("detect_beats: a track that starts late reports its offset and no beat before it") {
    const Track t = make_track(120.0, 16.0, 0.37);
    const BeatGrid g = detect(t);
    CHECK(g.bpm == doctest::Approx(120.0).epsilon(0.01));
    check_beats(g, t);
    CHECK(std::abs(g.offset - 0.37) <= 0.015);
    CHECK(g.beats.front() >= 0.37 - 0.015);
}

TEST_CASE("detect_beats: a 3/4 track with accented downbeats, with the meter asked and guessed") {
    const Track t = make_track(120.0, 24.0, 0.25, 3);
    BeatOptions o;
    o.meter = 3;
    const BeatGrid g = detect(t, o);
    CHECK(g.bpm == doctest::Approx(120.0).epsilon(0.01));
    CHECK(g.meter == 3);
    CHECK(g.meterGuess == 3);
    REQUIRE(g.downbeats.size() >= 6);
    // Every bar start is an accented hit (every third one), 1.5 s apart.
    for (std::size_t i = 0; i < g.downbeats.size(); ++i)
        CHECK(std::abs(g.downbeats[i] - (0.25 + 1.5 * double(i))) <= 0.02);
    o.meter = 0;  // guess
    CHECK(detect(t, o).meter == 3);
    // And a 4/4 track guesses 4.
    const Track four = make_track(110.0, 30.0, 0.0, 4);
    o.meter = 0;
    const BeatGrid g4 = detect(four, o);
    CHECK(g4.meter == 4);
    REQUIRE(g4.downbeats.size() >= 4);
    for (double d : g4.downbeats) {
        const double bars = d / (4 * 60.0 / 110.0);
        CHECK(std::abs(bars - std::round(bars)) < 0.03);
    }
}

TEST_CASE("detect_beats: noise and a little jitter keep the tempo and the beats") {
    const Track t = make_track(126.0, 24.0, 0.1, 4, 0.006, 0.03);
    const BeatGrid g = detect(t);
    CHECK(g.bpm == doctest::Approx(126.0).epsilon(0.01));
    check_beats(g, t, 0.02);
    CHECK(g.confidence > 0.3);
}

TEST_CASE("detect_beats: stereo is mixed down and a second channel changes nothing") {
    const Track t = make_track(100.0, 16.0);
    std::vector<float> stereo;
    for (float s : t.samples) {
        stereo.push_back(s);
        stereo.push_back(0.5f * s);
    }
    auto r = detect_beats(stereo, 2, kRate);
    REQUIRE(bool(r));
    CHECK(r->bpm == doctest::Approx(100.0).epsilon(0.01));
    check_beats(*r, t);
}

TEST_CASE("detect_beats: silence, a too short clip and noise are not errors and have no beats") {
    {
        const std::vector<float> silence(std::size_t(10 * kRate), 0.0f);
        auto r = detect_beats(silence, 1, kRate);
        REQUIRE(bool(r));
        CHECK(r->beats.empty());
        CHECK(r->downbeats.empty());
        CHECK(r->bpm == 0.0);
        CHECK(r->message.find("silent") != std::string::npos);
    }
    {
        const Track t = make_track(120.0, 2.0);
        auto r = detect_beats(t.samples, 1, kRate);
        REQUIRE(bool(r));
        CHECK(r->beats.empty());
        CHECK(r->message.find("too short") != std::string::npos);
    }
    {
        std::vector<float> noise(std::size_t(20 * kRate));
        Lcg rng;
        for (float& s : noise) s = float(0.3 * rng.next());
        auto r = detect_beats(noise, 1, kRate);
        REQUIRE(bool(r));
        CHECK(r->confidence < 0.3);  // a steady hiss has no pulse: either nothing is returned or it is not trusted
    }
}

TEST_CASE("detect_beats: unusable options are errors that say what to use") {
    const std::vector<float> s(std::size_t(kRate), 0.1f);
    BeatOptions o;
    o.minBpm = 100.0;
    o.maxBpm = 110.0;
    auto r = detect_beats(s, 1, kRate, o);
    REQUIRE_FALSE(bool(r));
    CHECK_FALSE(r.error().hint.empty());
    o = {};
    o.meter = 1;
    CHECK_FALSE(bool(detect_beats(s, 1, kRate, o)));
    CHECK_FALSE(bool(detect_beats(s, 0, kRate)));
}

TEST_CASE("detect_beats: a long file is cut at maxSeconds with a message") {
    const Track t = make_track(120.0, 30.0);
    BeatOptions o;
    o.maxSeconds = 12.0;
    const BeatGrid g = detect(t, o);
    CHECK(g.truncated);
    CHECK(g.seconds == doctest::Approx(12.0));
    CHECK(g.message.find("first 12 s of more than 12 s") != std::string::npos);
    CHECK(g.beats.back() < 12.0);
    CHECK(g.bpm == doctest::Approx(120.0).epsilon(0.01));
}

TEST_CASE("detect_beats: the same samples give the same grid") {
    const Track t = make_track(133.0, 20.0, 0.2, 4, 0.004, 0.02);
    const BeatGrid a = detect(t), b = detect(t);
    CHECK(a.beats == b.beats);
    CHECK(a.downbeats == b.downbeats);
    CHECK(a.bpm == b.bpm);
}

TEST_CASE("song_beat_times: the grid of a song is exact to the tick") {
    auto grid_of = [](const char* tempo, const char* meter, const char* pattern) {
        Json j =
            Json::parse(std::string(R"({"format": "factoria.song/1", "tempo": )") + tempo + R"(, "meter": ")" + meter +
                        R"(", "key": "C", "mode": "major",
          "tracks": {"lead": {"instrument": "keys", "patterns": {"a": ")" +
                        pattern + R"("}}},
          "sections": [{"name": "main", "bars": 4, "play": {"lead": "a"}}]})");
        std::vector<SongIssue> issues;
        auto song = parse_song(j, "t.song.json", &issues);
        REQUIRE_MESSAGE(bool(song), (song ? "" : song.error().message));
        auto g = song_beat_times(*song);
        REQUIRE(bool(g));
        return std::pair{*song, *g};
    };
    {
        const auto [song, g] = grid_of("100", "4/4", "C4:4 E4 G4 C5");
        CHECK(g.source == "song");
        CHECK(g.confidence == 1.0);
        CHECK(g.bpm == doctest::Approx(100.0));
        CHECK(g.meter == 4);
        REQUIRE(g.beats.size() == 16);
        REQUIRE(g.downbeats.size() == 4);
        for (std::size_t i = 0; i < g.beats.size(); ++i)
            CHECK(g.beats[i] == song.ticks_to_seconds(std::int64_t(i) * kSongPpq));
        for (std::size_t i = 0; i < g.downbeats.size(); ++i)
            CHECK(g.downbeats[i] == song.ticks_to_seconds(std::int64_t(i) * 4 * kSongPpq));
        CHECK(g.beats[1] == doctest::Approx(0.6));
        CHECK(g.offset == 0.0);
        CHECK(g.seconds == doctest::Approx(9.6));
    }
    {
        // 6/8: two strong pulses per bar (every third eighth), each 3 eighths long.
        const auto [song, g] = grid_of("90", "6/8", "C4:8 E4 G4 C5 E5 G5");
        CHECK(g.beatsPerBar == 2);
        REQUIRE(g.beats.size() == 8);
        for (std::size_t i = 0; i < g.beats.size(); ++i)
            CHECK(g.beats[i] == song.ticks_to_seconds(std::int64_t(i) * 3 * (kSongPpq / 2)));
        CHECK(g.bpm == doctest::Approx(60.0 / g.beats[1]));
        REQUIRE(g.downbeats.size() == 4);
        CHECK(g.downbeats[1] == g.beats[2]);
    }
}

// White noise is the hardest input to refuse: every frame has onsets and the tempo search always finds a best lag. Its
// confidence (the autocorrelation at the beat period over the one at lag 0) measured 0.27 to 0.32 over 6 seeds at 8000,
// 22050, 44100 and 48000 Hz; a click track measured 0.8 to 1.0, and one under noise as loud as 0.2 about 0.5.
TEST_CASE("detect_beats: white noise says there is no steady beat, at any rate and any seed") {
    for (int rate : {8000, 22050, 44100, 48000}) {
        for (std::uint64_t seed = 1; seed <= 6; ++seed) {
            CAPTURE(rate);
            CAPTURE(seed);
            Lcg rng;
            rng.state = seed * 7919;
            std::vector<float> noise(std::size_t(30 * rate));
            for (float& s : noise) s = float(0.3 * rng.next());
            auto r = detect_beats(noise, 1, rate);
            REQUIRE(bool(r));
            CHECK(r->beats.empty());
            CHECK(r->bpm == 0.0);
            CHECK(r->message.find("No steady beat") != std::string::npos);
        }
    }
    const Track t = make_track(120.0, 20.0);
    CHECK(detect(t).confidence > 0.7);
    const Track noisy = make_track(120.0, 20.0, 0.0, 0, 0.0, 0.2);  // a beat under a hiss is still found
    const BeatGrid g = detect(noisy);
    CHECK(g.bpm == doctest::Approx(120.0).epsilon(0.01));
    CHECK(g.confidence > 0.4);
}

TEST_CASE("detect_beats: the rates of 8000, 22050 and 48000 Hz find the same tempo") {
    for (int rate : {8000, 22050, 48000}) {
        CAPTURE(rate);
        const Track t = make_track(110.0, 20.0, 0.0, 0, 0.0, 0.0, rate);
        const BeatGrid g = detect(t, {}, rate);
        CHECK(g.bpm == doctest::Approx(110.0).epsilon(0.01));
        REQUIRE_MESSAGE(!g.beats.empty(), g.message);
        for (double b : t.beats) {
            double best = 1e9;
            for (double d : g.beats) best = std::min(best, std::abs(d - b));
            CHECK_MESSAGE(best <= 0.02, "no beat near ", b, " s (nearest ", best, ")");
        }
    }
}

TEST_CASE("detect_beats: a NaN or infinite sample reads as silence and never spoils the grid") {
    Track t = make_track(120.0, 20.0);
    const float nan = std::numeric_limits<float>::quiet_NaN(), inf = std::numeric_limits<float>::infinity();
    for (std::size_t i = 100; i < t.samples.size(); i += 7001) t.samples[i] = (i / 7001) % 2 ? nan : inf;
    t.samples[0] = -inf;
    const BeatGrid g = detect(t);
    CHECK(g.bpm == doctest::Approx(120.0).epsilon(0.01));
    CHECK(std::isfinite(g.confidence));
    for (double b : g.beats) CHECK(std::isfinite(b));
    // nothing but bad values is silence
    const std::vector<float> all(std::size_t(10 * kRate), nan);
    auto r = detect_beats(all, 1, kRate);
    REQUIRE(bool(r));
    CHECK(r->beats.empty());
    CHECK(r->message.find("silent") != std::string::npos);
    // stereo too
    std::vector<float> stereo;
    for (float s : t.samples) {
        stereo.push_back(s);
        stereo.push_back(s);
    }
    auto rs = detect_beats(stereo, 2, kRate);
    REQUIRE(bool(rs));
    CHECK(rs->bpm == doctest::Approx(120.0).epsilon(0.01));
}

TEST_CASE("detect_beats: a sample rate above 384000 Hz is refused with a hint, 384000 Hz is not") {
    const std::vector<float> s(std::size_t(384001), 0.0f);
    auto r = detect_beats(s, 1, 384001);
    REQUIRE_FALSE(bool(r));
    CHECK(r.error().message.find("384001 Hz") != std::string::npos);
    CHECK(r.error().hint.find("384000") != std::string::npos);
    CHECK_FALSE(bool(detect_beats(s, 1, 1000000)));
    CHECK_FALSE(bool(detect_beats(s, 1, 7999)));
    auto ok = detect_beats(std::span<const float>(s.data(), 384000), 1, 384000);
    REQUIRE(bool(ok));
    CHECK(ok->message.find("silent") != std::string::npos);
}

TEST_CASE("detect_beats: the meter that was asked is kept when no beat is found") {
    const std::vector<float> silence(std::size_t(10 * kRate), 0.0f);
    BeatOptions o;
    o.meter = 3;
    auto r = detect_beats(silence, 1, kRate, o);
    REQUIRE(bool(r));
    CHECK(r->beats.empty());
    CHECK(r->meter == 3);
    CHECK(r->beatsPerBar == 3);
    o.meter = 0;  // guess: 4 until there is a pulse to guess from
    auto g = detect_beats(silence, 1, kRate, o);
    REQUIRE(bool(g));
    CHECK(g->beatsPerBar == 4);
    CHECK(g->meterGuess == 0);
    Lcg rng;
    std::vector<float> noise(std::size_t(20 * kRate));
    for (float& v : noise) v = float(0.3 * rng.next());
    o.meter = 6;
    auto n = detect_beats(noise, 1, kRate, o);
    REQUIRE(bool(n));
    CHECK(n->beats.empty());
    CHECK(n->beatsPerBar == 6);
}

TEST_CASE(
    "detect_beats: a soft pulse under a sustained pad and off-beat notes is found, pink and low-passed noise are not") {
    // Soft hits (amplitude 0.06) on a steady pad, with off-beat notes of the same loudness between them.
    {
        Track t = make_track(110.0, 24.0);
        for (float& s : t.samples) s *= 0.17f;
        const double period = 60.0 / 110.0;
        for (double at = period / 2; at < 23.0; at += period) add_hit(t.samples, at, 330.0, 0.02);
        for (std::size_t i = 0; i < t.samples.size(); ++i)
            t.samples[i] += float(0.05 * std::sin(2.0 * std::numbers::pi * 220.0 * double(i) / kRate) +
                                  0.04 * std::sin(2.0 * std::numbers::pi * 277.0 * double(i) / kRate));
        const BeatGrid g = detect(t);
        // measured 0.81 against the threshold 0.35 (kMinConfidence): a margin that a compiler or FMA difference does not cross
        CHECK(g.confidence > 0.6);
        CHECK(g.bpm == doctest::Approx(110.0).epsilon(0.02));
        CHECK_FALSE(g.beats.empty());
    }
    // Pink noise (a running sum of white noise, leaky) and noise through a low-pass: no steady beat, at several seeds.
    for (std::uint64_t seed = 1; seed <= 6; ++seed) {
        CAPTURE(seed);
        Lcg rng;
        rng.state = seed * 104729;
        std::vector<float> pink(std::size_t(30 * kRate)), low(pink.size());
        double a = 0, b = 0, c = 0, lp = 0;
        for (std::size_t i = 0; i < pink.size(); ++i) {
            const double w = rng.next();
            a = 0.99886 * a + w * 0.0555179;
            b = 0.99332 * b + w * 0.0750759;
            c = 0.96900 * c + w * 0.1538520;
            pink[i] = float(0.5 * (a + b + c + w * 0.1848));
            lp += 0.02 * (w - lp);
            low[i] = float(3.0 * lp);
        }
        for (const auto* noise : {&pink, &low}) {
            auto r = detect_beats(*noise, 1, kRate);
            REQUIRE(bool(r));
            CHECK(r->confidence < 0.2);  // measured 0.00 for pink and low-passed noise, at every seed
            CHECK(r->beats.empty());
        }
    }
}
