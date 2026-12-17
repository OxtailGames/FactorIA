// Visemes from a voice clip (visemes.h, visemes_g2p.h): frame features and classification on a synthetic voice, the grapheme to
// phoneme rules, and whole clips with and without a transcript.
#include <doctest.h>

#include <cmath>
#include <limits>
#include <string>
#include <vector>

#include "../src/visemes_align.h"
#include "../src/visemes_g2p.h"
#include "alloc_counter.h"
#include "fa/audio/visemes.h"
#include "visemes_test_voice.h"

using namespace fa;
using namespace viseme_test;

namespace {

// The viseme the mouth is in for `n` samples taken from the middle of a clip.
Viseme classify_middle(const std::vector<float>& clip, int rate, VisemeWeights* weights = nullptr) {
    const std::size_t n = std::size_t(0.032 * rate), at = clip.size() / 2 - n / 2;
    VisemeBands bands;
    compute_viseme_bands(clip.data() + at, n, rate, bands);
    VisemeWeights w;
    classify_viseme_bands(bands, w);
    if (weights) *weights = w;
    return viseme_dominant(w);
}

}  // namespace

TEST_CASE("visemes.bands: each vowel of the synthetic voice classifies to its viseme at two pitches and two rates") {
    struct Case {
        Vowel v;
        Viseme expect;
    };
    const Case cases[] = {{kA, Viseme::aa}, {kE, Viseme::E}, {kI, Viseme::I}, {kO, Viseme::O}, {kU, Viseme::U}};
    for (const int rate : {44100, 16000})
        for (const double f0 : {110.0, 220.0})
            for (const Case& c : cases) {
                std::vector<float> clip(std::size_t(0.5 * rate), 0.0f);
                add_vowel(clip, 0, 0.5, f0, c.v, 0.1, rate);
                VisemeWeights w;
                const Viseme got = classify_middle(clip, rate, &w);
                INFO("rate " << rate << " f0 " << f0 << " expected " << viseme_name(c.expect) << " got "
                             << viseme_name(got));
                CHECK(got == c.expect);
                int nonZero = 0;
                float sum = 0.0f;
                for (const float x : w) {
                    if (x > 0.0f) ++nonZero;
                    sum += x;
                }
                CHECK(nonZero <= 3);
                CHECK(sum <= 1.0001f);
            }
}

TEST_CASE("visemes.bands: a hiss is SS and silence is sil") {
    const int rate = 44100;
    Lcg rng;
    std::vector<float> hiss(std::size_t(0.5 * rate), 0.0f);
    add_hiss(hiss, 0, 0.5, 0.1, rate, rng);
    CHECK(classify_middle(hiss, rate) == Viseme::SS);
    const std::vector<float> silence(std::size_t(0.5 * rate), 0.0f);
    CHECK(classify_middle(silence, rate) == Viseme::sil);
    // A very quiet voice is below the silence floor.
    std::vector<float> quiet(std::size_t(0.5 * rate), 0.0f);
    add_vowel(quiet, 0, 0.5, 110.0, kA, 0.0005, rate);
    CHECK(classify_middle(quiet, rate) == Viseme::sil);
}

TEST_CASE("visemes.bands: hostile windows give silence, never garbage") {
    VisemeBands bands;
    VisemeWeights w;
    const float nan = std::numeric_limits<float>::quiet_NaN(), inf = std::numeric_limits<float>::infinity();
    std::vector<float> bad(2000, nan);
    bad[10] = inf;
    compute_viseme_bands(bad.data(), bad.size(), 44100, bands);
    classify_viseme_bands(bands, w);
    CHECK(viseme_dominant(w) == Viseme::sil);
    compute_viseme_bands(bad.data(), 10, 44100, bands);  // too short
    CHECK(bands.rms == 0.0f);
    compute_viseme_bands(bad.data(), bad.size(), 100, bands);  // rate outside 8000..384000
    CHECK(bands.rms == 0.0f);
    compute_viseme_bands(nullptr, 100, 44100, bands);
    CHECK(bands.rms == 0.0f);
    // A noisy but finite window never gives more than 3 weights or a sum over 1.
    Lcg rng;
    for (int i = 0; i < 20; ++i) {
        std::vector<float> noise(1411);
        for (float& s : noise) s = float(rng.next() * 0.3);
        compute_viseme_bands(noise.data(), noise.size(), 44100, bands);
        classify_viseme_bands(bands, w);
        int nonZero = 0;
        float sum = 0.0f;
        for (const float x : w) {
            nonZero += x > 0.0f ? 1 : 0;
            sum += x;
        }
        CHECK(nonZero <= 3);
        CHECK(sum <= 1.0001f);
    }
}

// ------------------------------------------------------------------------------------------------------- the text rules --

namespace {

std::string phonemes_of(const char* word, audio_detail::G2pLanguage lang) {
    return audio_detail::phonemes_text(audio_detail::word_phonemes(word, lang));
}

// A clip of vowels, one per syllable, `step` seconds apart, each `len` long (a gap of `extra` seconds after the syllables listed in
// `pauses`). Returns the middle time of every vowel.
struct Train {
    DecodedAudio audio;
    std::vector<double> centres;
};
Train make_train(const std::vector<Vowel>& vowels, const std::vector<std::size_t>& pauses, int rate = 16000,
                 double f0 = 130.0, double step = 0.28, double len = 0.2) {
    Train t;
    t.audio.rate = rate;
    t.audio.channels = 1;
    double at = 0.4;
    for (std::size_t i = 0; i < vowels.size(); ++i) {
        t.centres.push_back(at + 0.5 * len);
        at += step;
        if (std::find(pauses.begin(), pauses.end(), i) != pauses.end()) at += 0.35;
    }
    t.audio.samples.assign(std::size_t((at + 0.4) * rate), 0.0f);
    for (std::size_t i = 0; i < vowels.size(); ++i)
        add_vowel(t.audio.samples, std::size_t((t.centres[i] - 0.5 * len) * rate), len,
                  f0 * (1.0 + 0.04 * double(i % 3)), vowels[i], 0.1, rate, 0.05);
    return t;
}

// The times at which the track enters `v`.
std::vector<double> times_of(const VisemeTrack& track, Viseme v) {
    std::vector<double> out;
    for (const VisemeCue& c : track.cues)
        if (c.viseme == v) out.push_back(c.t);
    return out;
}

void check_valid(const VisemeTrack& track, double seconds) {
    REQUIRE(!track.cues.empty());
    CHECK(track.cues.front().t == 0.0);
    CHECK(track.cues.front().viseme == Viseme::sil);
    CHECK(std::abs(track.seconds - seconds) < 0.002);
    for (std::size_t i = 1; i < track.cues.size(); ++i) {
        CHECK(track.cues[i].t - track.cues[i - 1].t >= kVisemeMinGap);
        CHECK(track.cues[i].weight >= 0.0f);
        CHECK(track.cues[i].weight <= 1.0f);
    }
    CHECK(track.cues.back().t <= track.seconds);
}

}  // namespace

TEST_CASE("visemes.g2p: Spanish is read letter by letter with its few rules") {
    using audio_detail::G2pLanguage;
    CHECK(phonemes_of("queso", G2pLanguage::es) == "k eh s ao");
    CHECK(phonemes_of("llave", G2pLanguage::es) == "y aa b eh");
    CHECK(phonemes_of("gente", G2pLanguage::es) == "x eh n t eh");
    CHECK(phonemes_of("hola", G2pLanguage::es) == "ao l aa");
}

TEST_CASE("visemes.g2p: English uses rules and an exception list") {
    using audio_detail::G2pLanguage;
    CHECK(phonemes_of("the", G2pLanguage::en) == "dh ah");
    CHECK(phonemes_of("phone", G2pLanguage::en) == "f ow n");
    CHECK(phonemes_of("knight", G2pLanguage::en) == "n ay t");
    CHECK(phonemes_of("hello", G2pLanguage::en) == "hh ah l ow");
    CHECK(phonemes_of("world", G2pLanguage::en) == "w er l d");
}

TEST_CASE("visemes.g2p: a text becomes syllables with the pauses its punctuation asks for") {
    using audio_detail::G2pLanguage;
    const auto plan = audio_detail::plan_text("Hola, mundo. Adiós", G2pLanguage::es);
    REQUIRE(plan.syllables.size() ==
            6);  // ho-la mun-do a-dios (dios is one syllable with a diphthong or two: at least 5)
    CHECK(plan.words == 3);
    CHECK(plan.syllables[1].pauseAfter == 1);
    CHECK(plan.syllables[3].pauseAfter == 2);
    const auto digits = audio_detail::plan_text("tengo 42 gatos", G2pLanguage::es);
    CHECK(digits.skipped == 2);
    CHECK(audio_detail::plan_text("", G2pLanguage::en).syllables.empty());
    CHECK(audio_detail::plan_text("... ,, !!", G2pLanguage::en).syllables.empty());
}

// ------------------------------------------------------------------------------------------------------ whole clips --

TEST_CASE("visemes.analyze: a clip of vowels gives its vowels in order with no transcript") {
    const Train t = make_train({kA, kI, kU, kO}, {});
    std::vector<std::string> warnings;
    VisemeAnalysisOptions options;
    options.language = "en";
    const auto r = analyze_visemes(t.audio, options, &warnings);
    REQUIRE(r.ok());
    check_valid(*r, double(t.audio.frames()) / t.audio.rate);
    CHECK(r->language == "en");
    std::vector<Viseme> seq;
    for (const VisemeCue& c : r->cues)
        if (c.viseme != Viseme::sil && (seq.empty() || seq.back() != c.viseme)) seq.push_back(c.viseme);
    REQUIRE(seq.size() >= 4);
    // The four vowels appear in order (stops and nasals may sit between them).
    std::size_t next = 0;
    const Viseme want[] = {Viseme::aa, Viseme::I, Viseme::U, Viseme::O};
    for (const Viseme v : seq)
        if (next < 4 && v == want[next]) ++next;
    CHECK(next == 4);
    // Each one is entered near its vowel.
    CHECK(!times_of(*r, Viseme::aa).empty());
    CHECK(std::abs(times_of(*r, Viseme::aa).front() - (t.centres[0] - 0.1)) < 0.1);
    CHECK(r->cues.back().viseme == Viseme::sil);
}

TEST_CASE("visemes.analyze: a transcript lays its phonemes on the syllables of the voice") {
    VisemeAnalysisOptions options;
    options.language = "es";
    SUBCASE("mama papa") {
        const Train t = make_train({kA, kA, kA, kA}, {1});
        options.transcript = "mama papa";
        std::vector<std::string> warnings;
        const auto r = analyze_visemes(t.audio, options, &warnings);
        REQUIRE(r.ok());
        check_valid(*r, double(t.audio.frames()) / t.audio.rate);
        CHECK(warnings.empty());
        const std::vector<double> aa = times_of(*r, Viseme::aa);
        REQUIRE(aa.size() == 4);
        for (std::size_t i = 0; i < 4; ++i) CHECK(std::abs(aa[i] - t.centres[i]) < 0.28);  // within one syllable
        const std::vector<double> pp = times_of(*r, Viseme::PP);
        REQUIRE(pp.size() == 4);  // m and p close the lips before each vowel
        for (std::size_t i = 0; i < 4; ++i) CHECK(pp[i] < aa[i]);
        // A pause between the words: the mouth closes there.
        bool pause = false;
        for (const VisemeCue& c : r->cues)
            if (c.viseme == Viseme::sil && c.t > t.centres[1] && c.t < t.centres[2]) pause = true;
        CHECK(pause);
    }
    SUBCASE("hola") {
        const Train t = make_train({kO, kA}, {});
        options.transcript = "hola";
        const auto r = analyze_visemes(t.audio, options, nullptr);
        REQUIRE(r.ok());
        check_valid(*r, double(t.audio.frames()) / t.audio.rate);
        const std::vector<double> o = times_of(*r, Viseme::O), a = times_of(*r, Viseme::aa);
        REQUIRE(!o.empty());
        REQUIRE(!a.empty());
        CHECK(std::abs(o.front() - t.centres[0]) < 0.28);
        CHECK(std::abs(a.front() - t.centres[1]) < 0.28);
        CHECK(o.front() < a.front());
    }
    SUBCASE("hello world in English") {
        const Train t = make_train({kE, kO, kE}, {1});
        options.language = "en";
        options.transcript = "Hello world";
        std::vector<std::string> warnings;
        const auto r = analyze_visemes(t.audio, options, &warnings);
        REQUIRE(r.ok());
        check_valid(*r, double(t.audio.frames()) / t.audio.rate);
        CHECK(r->language == "en");
        // "hello" ends in the lips of ow (O, U), "world" starts with w (U): both appear after the first vowel.
        const std::vector<double> o = times_of(*r, Viseme::O);
        REQUIRE(!o.empty());
        CHECK(std::abs(o.front() - t.centres[1]) < 0.28);
    }
}

TEST_CASE("visemes.analyze: a language without rules warns and still gives a track") {
    const Train t = make_train({kA, kA}, {});
    VisemeAnalysisOptions options;
    options.language = "fr";
    options.transcript = "mama";
    std::vector<std::string> warnings;
    const auto r = analyze_visemes(t.audio, options, &warnings);
    REQUIRE(r.ok());
    REQUIRE(warnings.size() >= 1);
    CHECK(warnings[0].find("\"en\"") != std::string::npos);
    CHECK(warnings[0].find("\"es\"") != std::string::npos);
    CHECK(r->language == "fr");
    check_valid(*r, double(t.audio.frames()) / t.audio.rate);
}

TEST_CASE("visemes.analyze: the same input gives the same track, with or without a transcript") {
    const Train t = make_train({kA, kI, kU, kO, kE}, {2});
    for (const char* text : {"", "ma mi mu mo me"}) {
        VisemeAnalysisOptions options;
        options.language = "es";
        options.transcript = text;
        const auto a = analyze_visemes(t.audio, options, nullptr), b = analyze_visemes(t.audio, options, nullptr);
        REQUIRE(a.ok());
        REQUIRE(b.ok());
        REQUIRE(a->cues.size() == b->cues.size());
        for (std::size_t i = 0; i < a->cues.size(); ++i) {
            CHECK(a->cues[i].t == b->cues[i].t);
            CHECK(a->cues[i].viseme == b->cues[i].viseme);
            CHECK(a->cues[i].weight == b->cues[i].weight);
        }
    }
}

TEST_CASE("visemes.analyze: hostile input is refused or gives a quiet track, never a crash") {
    VisemeAnalysisOptions options;
    options.audio = "clips/a.wav";
    SUBCASE("empty audio gives one sil cue") {
        DecodedAudio audio;
        audio.rate = 44100;
        audio.channels = 1;
        const auto r = analyze_visemes(audio, options, nullptr);
        REQUIRE(r.ok());
        REQUIRE(r->cues.size() == 1);
        CHECK(r->cues[0].viseme == Viseme::sil);
        CHECK(r->audio == "clips/a.wav");
    }
    SUBCASE("silence, a transcript on silence, NaN and Inf") {
        DecodedAudio audio;
        audio.rate = 16000;
        audio.channels = 1;
        audio.samples.assign(16000, 0.0f);
        auto r = analyze_visemes(audio, options, nullptr);
        REQUIRE(r.ok());
        CHECK(r->cues.size() == 1);
        options.transcript = "hola mundo";
        r = analyze_visemes(audio, options, nullptr);
        REQUIRE(r.ok());
        CHECK(r->cues.size() == 1);
        for (std::size_t i = 0; i < audio.samples.size(); i += 7)
            audio.samples[i] = i % 2 ? std::numeric_limits<float>::quiet_NaN() : std::numeric_limits<float>::infinity();
        r = analyze_visemes(audio, options, nullptr);
        REQUIRE(r.ok());
        check_valid(*r, 1.0);
    }
    SUBCASE("a rate outside 8000..384000, a bad channel count, a ragged sample count") {
        DecodedAudio audio;
        audio.channels = 1;
        audio.samples.assign(1000, 0.1f);
        audio.rate = 4000;
        CHECK_FALSE(analyze_visemes(audio, options, nullptr).ok());
        audio.rate = 400000;
        CHECK_FALSE(analyze_visemes(audio, options, nullptr).ok());
        audio.rate = 16000;
        audio.channels = 3;
        CHECK_FALSE(analyze_visemes(audio, options, nullptr).ok());
        audio.channels = 2;
        audio.samples.assign(1001, 0.1f);
        const auto r = analyze_visemes(audio, options, nullptr);
        REQUIRE_FALSE(r.ok());
        CHECK_FALSE(r.error().hint.empty());
    }
    SUBCASE("a transcript over the cap") {
        const Train t = make_train({kA}, {});
        options.transcript.assign(kMaxVisemeTranscript + 1, 'a');
        const auto r = analyze_visemes(t.audio, options, nullptr);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("transcript") != std::string::npos);
    }
    SUBCASE("a transcript of only punctuation or digits falls back to the voice alone") {
        const Train t = make_train({kA, kU}, {});
        options.transcript = "123 ... !!";
        std::vector<std::string> warnings;
        const auto r = analyze_visemes(t.audio, options, &warnings);
        REQUIRE(r.ok());
        CHECK(!warnings.empty());
        check_valid(*r, double(t.audio.frames()) / t.audio.rate);
    }
    SUBCASE("a long transcript on a short clip") {
        const Train t = make_train({kA, kU}, {});
        for (int i = 0; i < 400; ++i) options.transcript += "hola mundo, ";
        const auto r = analyze_visemes(t.audio, options, nullptr);
        REQUIRE(r.ok());
        check_valid(*r, double(t.audio.frames()) / t.audio.rate);
    }
    SUBCASE("stereo is mixed down") {
        const Train t = make_train({kA, kI}, {});
        DecodedAudio st;
        st.rate = t.audio.rate;
        st.channels = 2;
        for (const float s : t.audio.samples) {
            st.samples.push_back(s);
            st.samples.push_back(s);
        }
        const auto mono = analyze_visemes(t.audio, options, nullptr), both = analyze_visemes(st, options, nullptr);
        REQUIRE(mono.ok());
        REQUIRE(both.ok());
        CHECK(mono->cues.size() == both->cues.size());
    }
}

TEST_CASE("visemes.analyze: a text that does not fit the voice warns and still gives a valid track") {
    const Train t = make_train({kA, kU}, {});
    VisemeAnalysisOptions options;
    options.language = "es";
    options.transcript = "el murcielago comia chocolate con mucha prisa";
    std::vector<std::string> warnings;
    const auto r = analyze_visemes(t.audio, options, &warnings);
    REQUIRE(r.ok());
    CHECK(!warnings.empty());
    check_valid(*r, double(t.audio.frames()) / t.audio.rate);
}

TEST_CASE("visemes.analyze: a voice that is a train of hisses and vowels gives stops, hisses and vowels without a "
          "transcript") {
    Lcg rng;
    const int rate = 16000;
    DecodedAudio audio;
    audio.rate = rate;
    audio.channels = 1;
    audio.samples.assign(std::size_t(2.0 * rate), 0.0f);
    add_hiss(audio.samples, std::size_t(0.3 * rate), 0.15, 0.05, rate, rng);
    add_vowel(audio.samples, std::size_t(0.45 * rate), 0.25, 120.0, kA, 0.1, rate);
    add_vowel(audio.samples, std::size_t(1.0 * rate), 0.3, 120.0, kU, 0.1, rate);
    const auto r = analyze_visemes(audio, VisemeAnalysisOptions{}, nullptr);
    REQUIRE(r.ok());
    check_valid(*r, 2.0);
    const std::vector<double> ss = times_of(*r, Viseme::SS), aa = times_of(*r, Viseme::aa), u = times_of(*r, Viseme::U);
    REQUIRE(!ss.empty());
    REQUIRE(!aa.empty());
    REQUIRE(!u.empty());
    CHECK(std::abs(ss.front() - 0.3) < 0.05);
    CHECK(std::abs(aa.front() - 0.45) < 0.06);
    CHECK(std::abs(u.front() - 1.0) < 0.06);
    CHECK(r->cues.back().viseme == Viseme::sil);
}

TEST_CASE("visemes.analyze: a track with more cues than the limit is an error that says to split the clip") {
    const Train t = make_train({kA, kI, kU, kO}, {});
    VisemeAnalysisOptions options;
    const auto ok = analyze_visemes(t.audio, options, nullptr);
    REQUIRE(ok.ok());
    REQUIRE(ok->cues.size() > 3);
    options.maxCues = 3;
    auto r = analyze_visemes(t.audio, options, nullptr);
    REQUIRE(!r.ok());
    CHECK(r.error().message.find("cues") != std::string::npos);
    CHECK(r.error().hint.find("Split the clip") != std::string::npos);
    options.transcript = "a i u o";
    options.language = "es";
    r = analyze_visemes(t.audio, options, nullptr);
    REQUIRE(!r.ok());
    CHECK(r.error().hint.find("Split the clip") != std::string::npos);
}

TEST_CASE("visemes.analyze: the memory budget is checked before anything is allocated") {
    const Train t = make_train({kA, kI}, {});
    VisemeAnalysisOptions options;
    options.memoryBudget = 10000;  // bytes: a 3 s clip needs about 80 KB
    const auto r = analyze_visemes(t.audio, options, nullptr);
    REQUIRE(!r.ok());
    CHECK(r.error().message.find("memory") != std::string::npos);
    CHECK(r.error().hint.find("Cut the clip") != std::string::npos);
    options.memoryBudget = std::size_t(64) << 20;
    CHECK(analyze_visemes(t.audio, options, nullptr).ok());
}

TEST_CASE("visemes.analyze: the last cue is sil even when the voice stops right after a vowel") {
    // A very short vowel at the end of the text: its closing sil falls within 20 ms of the vowel's own cue.
    for (const double len : {0.03, 0.05, 0.08, 0.2}) {
        const Train t = make_train({kA, kA}, {}, 16000, 130.0, 0.28, len);
        VisemeAnalysisOptions options;
        options.language = "es";
        for (const char* text : {"", "ma", "mama", "a a"}) {
            options.transcript = text;
            const auto r = analyze_visemes(t.audio, options, nullptr);
            REQUIRE(r.ok());
            CHECK(r->cues.back().viseme == Viseme::sil);
            for (std::size_t i = 1; i < r->cues.size(); ++i) CHECK(r->cues[i].t - r->cues[i - 1].t >= kVisemeMinGap);
        }
    }
}

TEST_CASE("visemes.cues: a sil 10 ms after a vowel keeps the vowel and still closes the mouth after it") {
    // The vowel's own sil comes within 20 ms of it: the two crowd each other, and the track must end on a sil that is after the vowel.
    std::vector<fa::audio_detail::CueEvent> events;
    events.push_back({0.100, Viseme::aa, 1.0f, 3});
    events.push_back({0.110, Viseme::sil, 1.0f, 2});
    VisemeTrack track;
    track.seconds = 1.0;
    fa::audio_detail::finalize_cues(events, track);
    REQUIRE(track.cues.size() >= 3);
    CHECK(track.cues.front().viseme == Viseme::sil);
    CHECK(track.cues.back().viseme == Viseme::sil);
    bool vowel = false;
    double vowelAt = 0.0;
    for (const VisemeCue& c : track.cues)
        if (c.viseme == Viseme::aa) {
            vowel = true;
            vowelAt = c.t;
        }
    CHECK(vowel);
    CHECK(track.cues.back().t - vowelAt >= 0.02 - 1e-9);
    for (std::size_t i = 1; i < track.cues.size(); ++i)
        CHECK(track.cues[i].t - track.cues[i - 1].t >= kVisemeMinGap - 1e-9);
}

TEST_CASE(
    "visemes.analyze: a transcript of broken UTF-8 or of absurd length gives a track or an error, never a crash") {
    const Train t = make_train({kA, kI, kU}, {});
    VisemeAnalysisOptions options;
    options.language = "es";
    for (const std::string& text :
         {std::string("h\xff\xfe\xc3 \xc3(\xe2\x82 hola \xf0\x9f"), std::string("\xc0\xaf\xed\xa0\x80 ma\x80"),
          std::string("a\0b ma", 7), std::string(20000, 'a') + " " + std::string(20000, 'm')}) {
        options.transcript = text;
        const auto r = analyze_visemes(t.audio, options, nullptr);
        if (!r.ok()) continue;  // a teaching error is as good as a track
        CHECK(r->cues.back().viseme == Viseme::sil);
        for (std::size_t i = 1; i < r->cues.size(); ++i) CHECK(r->cues[i].t - r->cues[i - 1].t >= kVisemeMinGap - 1e-9);
    }
}

TEST_CASE("visemes.bands: after the first window of a thread the analysis allocates nothing more") {
    if (!audio_test::AllocCounter::available) return;
    const int rate = 16000;
    std::vector<float> clip(std::size_t(0.5 * rate), 0.0f);
    add_vowel(clip, 0, 0.5, 130.0, kA, 0.1, rate);
    const std::size_t n = std::size_t(0.032 * rate);
    VisemeBands bands;
    compute_viseme_bands(clip.data(), n, rate, bands);  // sizes the thread's scratch
    audio_test::AllocCounter::Scope scope;
    for (std::size_t at = 0; at + n <= clip.size(); at += n / 2) compute_viseme_bands(clip.data() + at, n, rate, bands);
    CHECK(audio_test::AllocCounter::count() == 0);
}
