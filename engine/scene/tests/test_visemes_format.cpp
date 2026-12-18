// Visemes, face channels and moods (M108): the names, the alias resolution of imported faces, the sprite fallback chain, the
// `*.visemes.json` and `*.moods.json` documents (round trip, errors with pointers) and the blend of `sample_visemes`; the
// LipSync and Face components by reflection. docs/animation/ANIMATION_FACES.md.
#include <doctest.h>

#include <cmath>
#include <initializer_list>
#include <limits>
#include <set>
#include <string>
#include <utility>

#include "fa/core/reflect.h"
#include "fa/scene/components.h"
#include "fa/scene/moods.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/viseme.h"

using namespace fa;

namespace {
VisemeTrack track_of(std::initializer_list<std::pair<double, Viseme>> cues, double seconds) {
    VisemeTrack t;
    t.seconds = seconds;
    for (auto& [time, v] : cues) t.cues.push_back({time, v, 1.0f});
    return t;
}
int non_zero(const VisemeWeights& w) {
    int n = 0;
    for (float f : w)
        if (f > 0.0f) ++n;
    return n;
}
float sum_of(const VisemeWeights& w) {
    float s = 0.0f;
    for (float f : w) s += f;
    return s;
}
std::string error_text(const Result<VisemeTrack>& r) { return r.ok() ? std::string() : r.error().to_string(); }
Result<VisemeTrack> parse(const char* text) {
    auto j = parse_json(text, "t.visemes.json");
    REQUIRE(j.ok());
    return parse_visemes(*j, "t.visemes.json");
}
}  // namespace

TEST_CASE("viseme: the 15 names, parsed case-insensitively, with their morph names") {
    CHECK(kVisemeCount == 15);
    CHECK(viseme_names().size() == 15);
    CHECK(viseme_name(Viseme::PP) == "PP");
    CHECK(viseme_name(Viseme::kk) == "kk");
    CHECK(viseme_name(Viseme::Count).empty());
    for (int i = 0; i < kVisemeCount; ++i) {
        const Viseme v = Viseme(i);
        CHECK(parse_viseme(viseme_name(v)) == v);
        std::string lower(viseme_name(v));
        for (char& c : lower) c = char(std::tolower(c));
        CHECK(parse_viseme(lower) == v);
        CHECK(viseme_morph_name(v) == "viseme_" + lower);
    }
    CHECK(parse_viseme("Pp") == Viseme::PP);
    CHECK_FALSE(parse_viseme("ih").has_value());
    CHECK_FALSE(parse_viseme("").has_value());
}

TEST_CASE("face channel: names, parsing, which are mouth channels") {
    CHECK(kFaceChannelCount == 17);
    for (int i = 0; i < kFaceChannelCount; ++i) {
        const FaceChannel c = FaceChannel(i);
        CHECK(parse_face_channel(face_channel_name(c)) == c);
    }
    CHECK(parse_face_channel("JAWOPEN") == FaceChannel::jawOpen);
    CHECK_FALSE(parse_face_channel("jaw").has_value());
    std::set<std::string> mouth;
    for (int i = 0; i < kFaceChannelCount; ++i)
        if (face_channel_is_mouth(FaceChannel(i))) mouth.insert(std::string(face_channel_name(FaceChannel(i))));
    CHECK(mouth == std::set<std::string>{"jawOpen", "smile", "frown", "mouthRound", "mouthWide", "cheekPuff"});
}

TEST_CASE("viseme tables: only mouth channels are driven, sil does nothing, vowels open the jaw") {
    for (int v = 0; v < kVisemeCount; ++v) {
        const FaceWeights& w = viseme_channel_weights(Viseme(v));
        for (int c = 0; c < kFaceChannelCount; ++c) {
            CHECK(w[std::size_t(c)] >= 0.0f);
            CHECK(w[std::size_t(c)] <= 1.0f);
            if (!face_channel_is_mouth(FaceChannel(c))) CHECK(w[std::size_t(c)] == 0.0f);
        }
        const VisemePuppet p = viseme_puppet_params(Viseme(v));
        CHECK(p.mouthOpen >= 0.0f);
        CHECK(p.mouthOpen <= 1.0f);
        CHECK(p.mouthSmile <= 1.0f);
        CHECK(p.mouthRound <= 1.0f);
    }
    for (std::size_t c = 0; c < std::size_t(kFaceChannelCount); ++c)
        CHECK(viseme_channel_weights(Viseme::sil)[c] == 0.0f);
    CHECK(viseme_channel_weights(Viseme::aa)[std::size_t(FaceChannel::jawOpen)] > 0.5f);
    CHECK(viseme_channel_weights(Viseme::U)[std::size_t(FaceChannel::mouthRound)] > 0.9f);
    CHECK(viseme_puppet_params(Viseme::aa).mouthOpen > 0.5f);
    CHECK(viseme_puppet_params(Viseme::O).mouthRound > 0.5f);
}

TEST_CASE("resolve_face_morphs: an Oculus-named face") {
    std::vector<std::string> names = {"viseme_sil",   "viseme_PP",     "viseme_FF", "viseme_TH", "viseme_DD",
                                      "viseme_kk",    "viseme_CH",     "viseme_SS", "viseme_nn", "viseme_RR",
                                      "viseme_aa",    "viseme_E",      "viseme_I",  "viseme_O",  "viseme_U",
                                      "eyeBlinkLeft", "eyeBlinkRight", "jawOpen"};
    const FaceMorphMap m = resolve_face_morphs(names);
    for (int v = 0; v < kVisemeCount; ++v) {
        REQUIRE(m.viseme[std::size_t(v)].size() == 1);
        CHECK(m.viseme[std::size_t(v)][0] == v);
    }
    CHECK(m.channel[std::size_t(FaceChannel::blinkL)] == std::vector<int>{15});
    CHECK(m.channel[std::size_t(FaceChannel::blinkR)] == std::vector<int>{16});
    CHECK(m.channel[std::size_t(FaceChannel::jawOpen)] == std::vector<int>{17});
    CHECK(m.has_visemes());
    CHECK(m.has_channels());
}

TEST_CASE("resolve_face_morphs: a VRM-named face") {
    const FaceMorphMap m =
        resolve_face_morphs({"Blink", "aa", "ih", "ou", "ee", "oh", "lookLeft", "lookRight", "lookUp", "lookDown"});
    CHECK(m.viseme[std::size_t(Viseme::aa)] == std::vector<int>{1});
    CHECK(m.viseme[std::size_t(Viseme::I)] == std::vector<int>{2});
    CHECK(m.viseme[std::size_t(Viseme::U)] == std::vector<int>{3});
    CHECK(m.viseme[std::size_t(Viseme::E)] == std::vector<int>{4});
    CHECK(m.viseme[std::size_t(Viseme::O)] == std::vector<int>{5});
    // "blink" closes both lids
    CHECK(m.channel[std::size_t(FaceChannel::blinkL)] == std::vector<int>{0});
    CHECK(m.channel[std::size_t(FaceChannel::blinkR)] == std::vector<int>{0});
    CHECK(m.channel[std::size_t(FaceChannel::lookX)] == std::vector<int>{7});
    CHECK(m.channelNegative[std::size_t(FaceChannel::lookX)] == std::vector<int>{6});
    CHECK(m.channel[std::size_t(FaceChannel::lookY)] == std::vector<int>{8});
    CHECK(m.channelNegative[std::size_t(FaceChannel::lookY)] == std::vector<int>{9});
}

TEST_CASE("resolve_face_morphs: an ARKit-named face") {
    const FaceMorphMap m =
        resolve_face_morphs({"eyeBlinkLeft", "eyeBlinkRight", "jawOpen", "mouthFunnel", "mouthSmileLeft",
                             "mouthSmileRight", "browInnerUp", "browDownLeft", "browDownRight", "browOuterUpLeft",
                             "browOuterUpRight", "cheekPuff", "noseSneerLeft", "tongueOut"});
    CHECK(m.channel[std::size_t(FaceChannel::blinkL)] == std::vector<int>{0});
    CHECK(m.channel[std::size_t(FaceChannel::blinkR)] == std::vector<int>{1});
    CHECK(m.channel[std::size_t(FaceChannel::jawOpen)] == std::vector<int>{2});
    CHECK(m.channel[std::size_t(FaceChannel::mouthRound)] == std::vector<int>{3});
    CHECK(m.channel[std::size_t(FaceChannel::smile)] == std::vector<int>{4, 5});  // both sides drive smile, ascending
    CHECK(m.channel[std::size_t(FaceChannel::browInnerUp)] == std::vector<int>{6});
    CHECK(m.channel[std::size_t(FaceChannel::browDown)] == std::vector<int>{7, 8});
    CHECK(m.channel[std::size_t(FaceChannel::browUpL)] == std::vector<int>{9});
    CHECK(m.channel[std::size_t(FaceChannel::browUpR)] == std::vector<int>{10});
    CHECK(m.channel[std::size_t(FaceChannel::cheekPuff)] == std::vector<int>{11});
    CHECK(m.channel[std::size_t(FaceChannel::sneer)] == std::vector<int>{12});
    CHECK_FALSE(m.has_visemes());  // an ARKit face speaks through its channels
    // The same names give the same map.
    const FaceMorphMap again = resolve_face_morphs({"eyeBlinkLeft", "eyeBlinkRight"});
    CHECK(again.channel[std::size_t(FaceChannel::blinkL)] == std::vector<int>{0});
}

TEST_CASE("resolve_face_morphs: unknown names and an empty list drive nothing") {
    const FaceMorphMap m = resolve_face_morphs({"Body", "Shirt_wrinkles", ""});
    CHECK_FALSE(m.has_visemes());
    CHECK_FALSE(m.has_channels());
    CHECK_FALSE(resolve_face_morphs({}).has_channels());
}

TEST_CASE("viseme_fallback: the nearest present viseme along a fixed chain, sil last") {
    auto mask = [](std::initializer_list<Viseme> vs) {
        std::uint32_t m = 0;
        for (Viseme v : vs) m |= 1u << int(v);
        return m;
    };
    CHECK(viseme_fallback(Viseme::aa, mask({Viseme::aa, Viseme::sil})) == Viseme::aa);
    CHECK(viseme_fallback(Viseme::CH, mask({Viseme::sil, Viseme::SS, Viseme::DD})) == Viseme::SS);
    CHECK(viseme_fallback(Viseme::CH, mask({Viseme::sil, Viseme::DD})) == Viseme::DD);
    CHECK(viseme_fallback(Viseme::O, mask({Viseme::sil, Viseme::U, Viseme::aa})) == Viseme::U);
    CHECK(viseme_fallback(Viseme::O, mask({Viseme::sil, Viseme::aa})) == Viseme::aa);
    CHECK(viseme_fallback(Viseme::E, mask({Viseme::sil, Viseme::I, Viseme::aa})) == Viseme::I);
    CHECK(viseme_fallback(Viseme::E, mask({Viseme::sil, Viseme::aa})) == Viseme::aa);
    CHECK(viseme_fallback(Viseme::PP, mask({Viseme::sil, Viseme::aa})) == Viseme::sil);
    // nothing on the chain: the mouth rests closed, even when sil is not there either
    CHECK(viseme_fallback(Viseme::U, 0) == Viseme::sil);
    CHECK(viseme_fallback(Viseme::U, mask({Viseme::FF})) == Viseme::sil);
    // every viseme finds something when a sprite has just aa and sil
    for (int v = 0; v < kVisemeCount; ++v) {
        const Viseme r = viseme_fallback(Viseme(v), mask({Viseme::sil, Viseme::aa}));
        CHECK((r == Viseme::sil || r == Viseme::aa));
    }
}

TEST_CASE("visemes document: write and parse round trip, rounded to the millisecond") {
    VisemeTrack t;
    t.audio = "assets/audio/hello.wav";
    t.seconds = 1.23456;
    t.language = "en";
    t.cues = {{0.0, Viseme::sil, 1.0f}, {0.12349, Viseme::aa, 0.75f}, {0.5, Viseme::PP, 1.0f}};
    const Json j = write_visemes(t);
    CHECK(j["format"] == "factoria.visemes/1");
    CHECK(j["seconds"] == doctest::Approx(1.235));
    CHECK(j["cues"][1]["t"] == doctest::Approx(0.123));
    CHECK(j["cues"][1]["weight"] == doctest::Approx(0.75));
    CHECK_FALSE(j["cues"][0].contains("weight"));  // 1 is the default
    CHECK(j["cues"][2]["viseme"] == "PP");
    const auto back = parse_visemes(j, "x.visemes.json");
    REQUIRE(back.ok());
    CHECK(back->audio == t.audio);
    CHECK(back->language == "en");
    REQUIRE(back->cues.size() == 3);
    CHECK(back->cues[1].viseme == Viseme::aa);
    CHECK(back->cues[1].weight == doctest::Approx(0.75f));
    CHECK(write_visemes(*back) == j);  // stable
    CHECK(is_visemes_json(j));
    CHECK_FALSE(is_visemes_json(Json::object()));
}

TEST_CASE("visemes document: write drops a cue in the same millisecond as the one before and non-finite ones") {
    VisemeTrack t = track_of({{0.1000, Viseme::aa}, {0.1004, Viseme::E}, {0.2, Viseme::O}}, 1.0);
    t.cues.push_back({std::nan(""), Viseme::U, 1.0f});
    const Json j = write_visemes(t);
    REQUIRE(j["cues"].size() == 2);
    CHECK(j["cues"][0]["viseme"] == "aa");
    CHECK(j["cues"][1]["viseme"] == "O");
    CHECK(parse_visemes(j, "x").ok());
}

TEST_CASE("visemes document: write never writes what parse refuses") {
    // Cues past `seconds` raise it; out-of-order cues and cues past 24 h are dropped.
    VisemeTrack t = track_of(
        {{0.0, Viseme::sil}, {2.5, Viseme::aa}, {1.0, Viseme::E}, {3.0, Viseme::O}, {100000.0, Viseme::U}}, 1.0);
    Json j = write_visemes(t);
    REQUIRE(j["cues"].size() == 3);
    CHECK(j["cues"][1]["viseme"] == "aa");
    CHECK(j["cues"][2]["viseme"] == "O");
    CHECK(j["seconds"] == doctest::Approx(3.0));
    CHECK(parse_visemes(j, "x").ok());
    // Non-finite or absurd `seconds`, and an over-long language, still give a readable file.
    t.seconds = std::numeric_limits<double>::infinity();
    t.language = std::string(40, 'x');
    j = write_visemes(t);
    CHECK(parse_visemes(j, "x").ok());
    CHECK_FALSE(j.contains("language"));
    // More than kMaxVisemeCues cues: the first kMaxVisemeCues are kept.
    VisemeTrack many;
    many.seconds = 200.0;
    for (std::size_t i = 0; i < kMaxVisemeCues + 5; ++i) many.cues.push_back({double(i) * 0.001, Viseme::aa, 1.0f});
    many.seconds = 1.0e9;
    j = write_visemes(many);
    CHECK(j["cues"].size() == kMaxVisemeCues);
    CHECK(j["seconds"] == doctest::Approx(86400.0));
    CHECK(parse_visemes(j, "x").ok());
}

TEST_CASE("visemes document: a first cue at t = 0 is half in at 0 and complete 40 ms later") {
    const VisemeTrack t = track_of({{0.0, Viseme::aa}, {1.0, Viseme::sil}}, 2.0);
    VisemeWeights w{};
    sample_visemes(t, 0.0, w);
    CHECK(w[std::size_t(Viseme::aa)] == doctest::Approx(0.5f).epsilon(0.01));
    sample_visemes(t, kVisemeBlendSeconds * 0.5 + 0.001, w);
    CHECK(w[std::size_t(Viseme::aa)] == doctest::Approx(1.0f).epsilon(0.001));
}

TEST_CASE(
    "visemes document: an unknown key with ~ or / in it gets an escaped pointer, and the whole viseme list shows") {
    auto e = error_text(parse(R"({"format":"factoria.visemes/1","seconds":1,"cues":[],"a/b~c":1})"));
    CHECK(e.find("/a~1b~0c") != std::string::npos);
    e = error_text(parse(R"({"format":"factoria.visemes/1","seconds":1,"cues":[{"t":0,"x/y":1,"viseme":"sil"}]})"));
    CHECK(e.find("/cues/0/x~1y") != std::string::npos);
    e = error_text(parse(R"({"format":"factoria.visemes/1","seconds":1,"cues":[{"t":0}]})"));
    CHECK(e.find("sil, PP, FF, TH, DD, kk, CH, SS, nn, RR, aa, E, I, O, U") != std::string::npos);
    CHECK(e.find("Did you mean") == std::string::npos);  // nothing to compare an empty name with
    e = error_text(parse(R"({"format":"factoria.visemes/1","seconds":1,"cues":[{"t":0,"viseme":"zzz"}]})"));
    CHECK(e.find("U") != std::string::npos);
    CHECK(e.find("sil, PP, FF, TH, DD, kk, CH, SS, nn, RR, aa, E, I, O, U") != std::string::npos);
}

TEST_CASE("visemes document: a minimal file reads, and lower-case viseme names are accepted") {
    const auto r =
        parse(R"({"format":"factoria.visemes/1","seconds":1,"cues":[{"t":0,"viseme":"sil"},{"t":0.2,"viseme":"pp"}]})");
    REQUIRE(r.ok());
    CHECK(r->cues[1].viseme == Viseme::PP);
    CHECK(r->cues[1].weight == 1.0f);
    CHECK(parse(R"({"format":"factoria.visemes/1","seconds":0,"cues":[]})").ok());
}

TEST_CASE("visemes document: errors name the file, the pointer, the problem and the fix") {
    auto bad = [](const char* text) { return error_text(parse(text)); };
    auto has = [](const std::string& s, const char* part) { return s.find(part) != std::string::npos; };

    std::string e = bad(R"({"format":"factoria.visemes/1","seconds":1,"cues":[{"t":0,"viseme":"aaa"}]})");
    CHECK(has(e, "t.visemes.json"));
    CHECK(has(e, "/cues/0/viseme"));
    CHECK(has(e, "Did you mean 'aa'"));

    e = bad(R"({"format":"factoria.visemes/1","seconds":1,"cues":[{"t":0.5,"viseme":"aa"},{"t":0.2,"viseme":"E"}]})");
    CHECK(has(e, "/cues/1/t"));
    CHECK(has(e, "ascending"));

    e = bad(R"({"format":"factoria.visemes/1","seconds":1,"cues":[{"t":0.5,"viseme":"aa"},{"t":0.5,"viseme":"E"}]})");
    CHECK(has(e, "/cues/1/t"));

    e = bad(R"({"format":"factoria.visemes/1","seconds":1,"cues":[{"t":-0.1,"viseme":"aa"}]})");
    CHECK(has(e, "/cues/0/t"));
    e = bad(R"({"format":"factoria.visemes/1","seconds":1,"cues":[{"t":2,"viseme":"aa"}]})");
    CHECK(has(e, "/cues/0/t"));
    CHECK(has(e, "seconds"));
    e = bad(R"({"format":"factoria.visemes/1","seconds":1,"cues":[{"t":0,"viseme":"aa","weight":1.5}]})");
    CHECK(has(e, "/cues/0/weight"));
    e = bad(R"({"format":"factoria.visemes/1","seconds":1,"cues":[{"t":0,"visem":"aa"}]})");
    CHECK(has(e, "/cues/0/visem"));
    CHECK(has(e, "viseme"));
    e = bad(R"({"format":"factoria.visemes/1","seconds":1,"cues":[{"viseme":"aa"}]})");
    CHECK(has(e, "/cues/0/t"));
    e = bad(R"({"format":"factoria.visemes/1","seconds":1,"cue":[]})");
    CHECK(has(e, "/cue"));
    CHECK(has(e, "cues"));
    e = bad(R"({"format":"factoria.visemes/1","cues":[]})");
    CHECK(has(e, "/seconds"));
    e = bad(R"({"format":"factoria.visemes/1","seconds":"1","cues":[]})");
    CHECK(has(e, "/seconds"));
    e = bad(R"({"format":"factoria.visemes/2","seconds":1,"cues":[]})");
    CHECK(has(e, "/format"));
    e = bad(R"({"seconds":1,"cues":[]})");
    CHECK(has(e, "/format"));
    e = bad(R"({"format":"factoria.visemes/1","seconds":1,"cues":{}})");
    CHECK(has(e, "/cues"));

    // NaN and infinity cannot be written in JSON text but can be put in a document by code
    Json j = *parse_json(R"({"format":"factoria.visemes/1","seconds":1,"cues":[{"t":0,"viseme":"aa"}]})");
    j["cues"][0]["t"] = std::nan("");
    CHECK(error_text(parse_visemes(j, "n.visemes.json")).find("/cues/0/t") != std::string::npos);
    j["cues"][0]["t"] = 0.0;
    j["seconds"] = std::numeric_limits<double>::infinity();
    CHECK(error_text(parse_visemes(j, "n.visemes.json")).find("/seconds") != std::string::npos);
    CHECK_FALSE(parse_visemes(Json::array(), "n.visemes.json").ok());
}

TEST_CASE("visemes document: more than kMaxVisemeCues cues is refused before they are read") {
    Json j = Json::object();
    j["format"] = "factoria.visemes/1";
    j["seconds"] = 1000.0;
    Json cues = Json::array();
    for (std::size_t i = 0; i <= kMaxVisemeCues; ++i)
        cues.push_back(Json::object());  // not even valid cues: the count comes first
    j["cues"] = cues;
    const auto r = parse_visemes(j, "big.visemes.json");
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/cues") != std::string::npos);
    CHECK(r.error().message.find("100000") != std::string::npos);
}

TEST_CASE("sample_visemes: silence before, between and after; a cue holds its shape") {
    const VisemeTrack t = track_of({{0.5, Viseme::aa}, {1.0, Viseme::sil}}, 2.0);
    VisemeWeights w;
    sample_visemes(t, 0.0, w);
    CHECK(w[std::size_t(Viseme::sil)] == doctest::Approx(1.0f));
    CHECK(non_zero(w) == 1);
    sample_visemes(t, 0.75, w);  // well inside the cue
    CHECK(w[std::size_t(Viseme::aa)] == doctest::Approx(1.0f));
    CHECK(non_zero(w) == 1);
    sample_visemes(t, 1.5, w);
    CHECK(w[std::size_t(Viseme::sil)] == doctest::Approx(1.0f));
    sample_visemes(t, 99.0, w);  // after the end
    CHECK(w[std::size_t(Viseme::sil)] == doctest::Approx(1.0f));
    sample_visemes(t, std::nan(""), w);  // NaN counts as 0
    CHECK(w[std::size_t(Viseme::sil)] == doctest::Approx(1.0f));
    sample_visemes(VisemeTrack{}, 0.3, w);  // an empty track
    CHECK(w[std::size_t(Viseme::sil)] == doctest::Approx(1.0f));
}

TEST_CASE("sample_visemes: neighbouring cues cross-fade over kVisemeBlendSeconds, half before and half after") {
    const VisemeTrack t = track_of({{0.0, Viseme::sil}, {1.0, Viseme::aa}, {2.0, Viseme::O}}, 3.0);
    VisemeWeights w;
    const double half = kVisemeBlendSeconds / 2;
    sample_visemes(t, 1.0 - half - 0.001, w);  // not started
    CHECK(w[std::size_t(Viseme::aa)] == 0.0f);
    sample_visemes(t, 1.0, w);  // the middle of the change: half and half
    CHECK(w[std::size_t(Viseme::sil)] == doctest::Approx(0.5f));
    CHECK(w[std::size_t(Viseme::aa)] == doctest::Approx(0.5f));
    float last = 0.0f;
    for (int i = 0; i <= 20; ++i) {  // the new shape only grows across the change and the old only fades
        sample_visemes(t, 1.0 - half + kVisemeBlendSeconds * i / 20.0, w);
        CHECK(w[std::size_t(Viseme::aa)] >= last - 1e-6f);
        last = w[std::size_t(Viseme::aa)];
    }
    sample_visemes(t, 1.0 + half + 0.001, w);  // done
    CHECK(w[std::size_t(Viseme::aa)] == doctest::Approx(1.0f));
    CHECK(w[std::size_t(Viseme::sil)] == 0.0f);
    sample_visemes(t, 2.0, w);
    CHECK(w[std::size_t(Viseme::aa)] == doctest::Approx(0.5f));
    CHECK(w[std::size_t(Viseme::O)] == doctest::Approx(0.5f));
}

TEST_CASE("sample_visemes: at most three visemes, weights never negative, sum at most 1, however dense the cues") {
    // cues 10 ms apart, all different: five of them are inside one blend window
    VisemeTrack t;
    t.seconds = 5.0;
    const Viseme cycle[] = {Viseme::PP, Viseme::FF, Viseme::TH, Viseme::DD,
                            Viseme::kk, Viseme::CH, Viseme::SS, Viseme::nn};
    for (int i = 0; i < 400; ++i) t.cues.push_back({0.01 * i, cycle[i % 8], i % 3 == 0 ? 0.6f : 1.0f});
    VisemeWeights w;
    for (int i = 0; i < 4000; ++i) {
        sample_visemes(t, 0.0013 * i, w);
        CHECK(non_zero(w) <= 3);
        CHECK(sum_of(w) <= 1.0f + 1e-6f);
        for (float f : w) CHECK(f >= 0.0f);
    }
}

TEST_CASE("sample_visemes: a cue weight under 1 relaxes the mouth, the sum stays under 1") {
    VisemeTrack t = track_of({{0.5, Viseme::aa}}, 2.0);
    t.cues[0].weight = 0.5f;
    VisemeWeights w;
    sample_visemes(t, 1.0, w);
    CHECK(w[std::size_t(Viseme::aa)] == doctest::Approx(0.5f));
    CHECK(sum_of(w) <= 1.0f);
    CHECK(viseme_dominant(w) == Viseme::aa);
    CHECK(viseme_activity(w) == doctest::Approx(0.5f));
    sample_visemes(t, 0.0, w);
    CHECK(viseme_dominant(w) == Viseme::sil);
    CHECK(viseme_activity(w) == 0.0f);
}

TEST_CASE("sample_visemes: the same track and time give the same numbers") {
    const VisemeTrack t = track_of({{0.1, Viseme::aa}, {0.15, Viseme::E}, {0.2, Viseme::I}, {0.4, Viseme::sil}}, 1.0);
    VisemeWeights a, b;
    sample_visemes(t, 0.17, a);
    sample_visemes(t, 0.17, b);
    CHECK(a == b);
}

TEST_CASE("moods: the eight built-in presets") {
    const MoodsDoc& d = builtin_moods();
    std::vector<std::string> names;
    for (const Mood& m : d.moods) names.push_back(m.name);
    CHECK(names ==
          std::vector<std::string>{"neutral", "happy", "sad", "angry", "surprised", "afraid", "disgusted", "thinking"});
    for (const Mood& m : d.moods)
        for (float w : m.channels) {
            CHECK(w >= -1.0f);
            CHECK(w <= 1.0f);
        }
    for (float w : d.moods[0].channels) CHECK(w == 0.0f);
    CHECK(d.moods[1].channels[std::size_t(FaceChannel::smile)] > 0.5f);
    CHECK(d.moods[2].channels[std::size_t(FaceChannel::frown)] > 0.5f);
    CHECK(d.moods[3].channels[std::size_t(FaceChannel::browDown)] > 0.5f);
    CHECK(d.moods[4].channels[std::size_t(FaceChannel::jawOpen)] > 0.3f);
}

TEST_CASE("moods: parse, write round trip, lookup order and did-you-mean") {
    auto j = parse_json(R"({"format":"factoria.moods/1","moods":{
        "smug":{"channels":{"smile":0.4,"browUpL":0.5}},
        "Happy":{"channels":{"smile":0.2}},
        "plain":{}}})",
                        "m.moods.json");
    REQUIRE(j.ok());
    const auto doc = parse_moods(*j, "m.moods.json");
    REQUIRE(doc.ok());
    REQUIRE(doc->moods.size() == 3);
    CHECK(doc->moods[0].channels[std::size_t(FaceChannel::browUpL)] == doctest::Approx(0.5f));
    CHECK(is_moods_json(*j));
    const Json out = write_moods(*doc);
    CHECK(out["moods"]["smug"]["channels"]["smile"] == doctest::Approx(0.4));
    CHECK_FALSE(out["moods"]["plain"]["channels"].contains("smile"));
    const auto back = parse_moods(out, "m.moods.json");
    REQUIRE(back.ok());
    CHECK(write_moods(*back) == out);

    auto smug = mood_lookup(&*doc, "SMUG");
    REQUIRE(smug.ok());
    CHECK((*smug)->name == "smug");
    auto happy = mood_lookup(&*doc, "happy");  // the document wins over the built-in
    REQUIRE(happy.ok());
    CHECK((*happy)->channels[std::size_t(FaceChannel::smile)] == doctest::Approx(0.2f));
    auto sad = mood_lookup(&*doc, "sad");  // a built-in the document does not redefine
    REQUIRE(sad.ok());
    auto builtin = mood_lookup(nullptr, "Angry");
    REQUIRE(builtin.ok());
    CHECK((*builtin)->name == "angry");
    const auto none = mood_lookup(&*doc, "smugg");
    REQUIRE_FALSE(none.ok());
    CHECK(none.error().message.find("Did you mean 'smug'") != std::string::npos);
    CHECK_FALSE(mood_lookup(nullptr, "smug").ok());
}

TEST_CASE("moods: errors name the pointer and teach") {
    auto bad = [](const char* text) {
        auto j = parse_json(text, "m.moods.json");
        REQUIRE(j.ok());
        const auto r = parse_moods(*j, "m.moods.json");
        return r.ok() ? std::string() : r.error().to_string();
    };
    auto has = [](const std::string& s, const char* part) { return s.find(part) != std::string::npos; };
    std::string e = bad(R"({"format":"factoria.moods/1","moods":{"x":{"channels":{"smil":0.4}}}})");
    CHECK(has(e, "/moods/x/channels/smil"));
    CHECK(has(e, "Did you mean 'smile'"));
    e = bad(R"({"format":"factoria.moods/1","moods":{"x":{"channels":{"smile":2}}}})");
    CHECK(has(e, "/moods/x/channels/smile"));
    CHECK(has(e, "-1 to 1"));
    e = bad(R"({"format":"factoria.moods/1","moods":{"x":{"channels":{"smile":"a"}}}})");
    CHECK(has(e, "/moods/x/channels/smile"));
    e = bad(R"({"format":"factoria.moods/1","moods":{"x":{"channel":{}}}})");
    CHECK(has(e, "/moods/x/channel"));
    CHECK(has(e, "channels"));
    e = bad(R"({"format":"factoria.moods/1","moods":{"x":{},"X":{}}})");
    CHECK(has(e, "/moods/X"));
    e = bad(R"({"format":"factoria.moods/1","moods":{"":{}}})");
    CHECK(has(e, "/moods/"));
    e = bad(R"({"format":"factoria.moods/1","moods":[]})");
    CHECK(has(e, "/moods"));
    e = bad(R"({"format":"factoria.moods/2","moods":{}})");
    CHECK(has(e, "/format"));
    e = bad(R"({"format":"factoria.moods/1","mood":{}})");
    CHECK(has(e, "/mood"));
    e = bad(R"({"format":"factoria.moods/1","moods":{"a/b":{"channels":{"x":1}}}})");
    CHECK(has(e, "/moods/a~1b/channels/x"));  // a pointer escapes the slash
}

TEST_CASE("moods document: write never writes what parse refuses, and every channel is listed in an error") {
    MoodsDoc doc;
    Mood a;
    a.name = "smug";
    a.channels[std::size_t(FaceChannel::smile)] = 0.4f;
    Mood noName;
    Mood longName;
    longName.name = std::string(65, 'x');
    Mood dup = a;
    dup.name = "SMUG";
    Mood neg = a;
    neg.name = "wry";
    neg.channels[std::size_t(FaceChannel::smile)] = -0.3f;
    doc.moods = {a, noName, longName, dup, neg};
    const Json j = write_moods(doc);
    CHECK(j["moods"].size() == 2);
    CHECK(j["moods"].contains("smug"));
    const auto back = parse_moods(j, "m.moods.json");
    REQUIRE(back.ok());
    CHECK(back->moods[1].channels[std::size_t(FaceChannel::smile)] == doctest::Approx(-0.3f));  // -1..1 on any channel
    // More than kMaxMoods names: the first kMaxMoods are written.
    MoodsDoc many;
    for (std::size_t i = 0; i < kMaxMoods + 3; ++i) {
        Mood m;
        m.name = "m" + std::to_string(i);
        many.moods.push_back(m);
    }
    const Json mj = write_moods(many);
    CHECK(mj["moods"].size() == kMaxMoods);
    CHECK(parse_moods(mj, "m").ok());
    // An unknown channel lists all 17.
    const auto bad =
        parse_moods(*parse_json(R"({"format":"factoria.moods/1","moods":{"a":{"channels":{"zzz":1}}}})", "m"), "m");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().to_string().find("blinkL, blinkR") != std::string::npos);
    CHECK(bad.error().to_string().find("cheekPuff") != std::string::npos);
}

TEST_CASE("Face: face_blink_range puts a bad blinkInterval right") {
    Face f;
    CHECK(face_blink_range(f).x == doctest::Approx(2.0f));
    CHECK(face_blink_range(f).y == doctest::Approx(6.0f));
    f.blinkInterval = Vec2{5.0f, 1.0f};  // swapped
    CHECK(face_blink_range(f).x == doctest::Approx(1.0f));
    CHECK(face_blink_range(f).y == doctest::Approx(5.0f));
    f.blinkInterval = Vec2{-3.0f, 4.0f};  // negative
    CHECK(face_blink_range(f).x == doctest::Approx(0.0f));
    f.blinkInterval = Vec2{std::nanf(""), 1.0e9f};  // NaN and huge
    CHECK(face_blink_range(f).x == doctest::Approx(2.0f));
    CHECK(face_blink_range(f).y == doctest::Approx(3600.0f));
    // The reflection bounds each end to 0..3600.
    ensure_builtin_components();
    const TypeInfo* face = TypeRegistry::global().find("Face");
    REQUIRE(face != nullptr);
    for (const FieldInfo& fi : face->fields)
        if (fi.name == "blinkInterval") {
            CHECK(fi.minValue == doctest::Approx(0.0f));
            CHECK(fi.maxValue == doctest::Approx(3600.0f));
        }
}

TEST_CASE("LipSync and Face: registered with their defaults and docs") {
    ensure_builtin_components();
    TypeRegistry& reg = TypeRegistry::global();
    const TypeInfo* lip = reg.find("LipSync");
    const TypeInfo* face = reg.find("Face");
    REQUIRE(lip != nullptr);
    REQUIRE(face != nullptr);
    for (const TypeInfo* t : {lip, face}) {
        CHECK_FALSE(t->doc.empty());
        for (const FieldInfo& f : t->fields) CHECK_MESSAGE(!f.doc.empty(), t->name, ".", f.name, " has no doc");
    }
    std::set<std::string> lipFields, faceFields;
    for (const FieldInfo& f : lip->fields) lipFields.insert(f.name);
    for (const FieldInfo& f : face->fields) faceFields.insert(f.name);
    CHECK(lipFields == std::set<std::string>{"visemes", "source", "mode", "target", "weight", "smoothing", "frames",
                                             "playing", "time", "viseme", "activity"});
    CHECK(faceFields == std::set<std::string>{"lookAt", "lookOrigin", "lookPoint", "lookAtPoint", "lookWeight",
                                              "lookYawLimit", "lookPitchLimit", "blink", "blinkInterval",
                                              "blinkDuration", "mood", "moodWeight", "moodBlend", "moods"});

    const LipSync l;
    const Json lj = object_to_json(*lip, &l, true, true);
    CHECK(lj["visemes"] == "");
    CHECK(lj["mode"] == "track");
    CHECK(lj["target"] == "auto");
    CHECK(lj["weight"] == doctest::Approx(1.0));
    CHECK(lj["smoothing"] == doctest::Approx(0.04));
    CHECK(lj["frames"].is_object());
    CHECK(lj["playing"] == false);
    CHECK(lj["viseme"] == "");
    CHECK(lj["activity"] == doctest::Approx(0.0));
    for (const FieldInfo& f : lip->fields)
        if (f.name == "viseme" || f.name == "activity") {
            CHECK(f.readOnly);
            CHECK_FALSE(f.serialized);
        } else if (f.name == "time") {
            CHECK_FALSE(f.serialized);
        }

    const Face fc;
    const Json fj = object_to_json(*face, &fc, true, true);
    CHECK(fj["lookAtPoint"] == false);  // an explicit switch: the origin is a point that can be looked at
    CHECK(fj["blink"] == true);
    CHECK(fj["blinkInterval"][0] == doctest::Approx(2.0));
    CHECK(fj["blinkInterval"][1] == doctest::Approx(6.0));
    CHECK(fj["blinkDuration"] == doctest::Approx(0.15));
    CHECK(fj["mood"] == "neutral");
    CHECK(fj["moodWeight"] == doctest::Approx(1.0));
    CHECK(fj["lookWeight"] == doctest::Approx(1.0));
    CHECK(fj["lookYawLimit"] == doctest::Approx(40.0));
    CHECK(fj["lookPitchLimit"] == doctest::Approx(25.0));
    CHECK(fj["moods"] == "");
}

TEST_CASE("LipSync and Face: a patch sets the enums and the frames map, a bad enum teaches") {
    ensure_builtin_components();
    const TypeInfo* lip = TypeRegistry::global().find("LipSync");
    REQUIRE(lip != nullptr);
    LipSync l;
    const auto ok = object_patch_from_json(
        *lip, &l, *parse_json(R"({"mode":"live","target":"sprite","frames":{"aa":1,"O":2},"smoothing":0.1})"));
    REQUIRE(ok.ok());
    CHECK(l.mode == LipSyncMode::Live);
    CHECK(l.target == LipSyncTarget::Sprite);
    CHECK(l.frames["O"] == 2);
    CHECK(l.smoothing == doctest::Approx(0.1f));
    const auto bad = object_patch_from_json(*lip, &l, *parse_json(R"({"target":"puppet"})"));
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().to_string().find("puppet2d") != std::string::npos);
    const auto readOnly = object_patch_from_json(*lip, &l, *parse_json(R"({"viseme":"aa"})"));
    CHECK_FALSE(readOnly.ok());
}

TEST_CASE("Puppet2D: mouthRound, lookX and lookY are parameters, default 0, copied with the component") {
    const std::vector<std::string>& names = puppet2d_param_names();
    REQUIRE(names.size() == 11);
    CHECK(names[8] == "mouthRound");
    CHECK(names[9] == "lookX");
    CHECK(names[10] == "lookY");
    Puppet2D p;
    CHECK(p.mouthRound == 0.0f);
    CHECK(p.lookX == 0.0f);
    CHECK(p.lookY == 0.0f);
    p.mouthRound = 0.5f;
    p.lookX = -1.0f;
    p.lookY = 0.25f;
    CHECK(puppet2d_param(p, 8) == 0.5f);
    CHECK(puppet2d_param(p, 9) == -1.0f);
    CHECK(puppet2d_param(p, 10) == 0.25f);
    Puppet2D copy = p;
    CHECK(copy.mouthRound == 0.5f);
    CHECK(copy.lookX == -1.0f);
    Puppet2D assigned;
    assigned = p;
    CHECK(assigned.lookY == 0.25f);
    ensure_builtin_components();
    const TypeInfo* t = TypeRegistry::global().find("Puppet2D");
    REQUIRE(t != nullptr);
    std::set<std::string> fields;
    for (const FieldInfo& f : t->fields) fields.insert(f.name);
    CHECK(fields.count("mouthRound") == 1);
    CHECK(fields.count("lookX") == 1);
    CHECK(fields.count("lookY") == 1);
}
