// timeline.snap (tools/authoring/src/timeline_commands.cpp) on the grid audio.beats gives: a synthetic .song.json (exact seconds)
// and a click track WAV (detect_beats). An Engine of the project runs it, with audio.beats added (it lives in fa_tooling).
#include <doctest.h>

#include <chrono>

#include <cmath>
#include <fstream>
#include <numbers>

#include "asset_test_helpers.h"
#include "fa/authoring/authoring.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/audio_analysis.h"

using namespace fa;
using namespace fa::testing;

namespace {

constexpr const char* kTl = "assets/t.timeline.json";
constexpr int kRate = 44100;

// 120 BPM in 4/4: a beat every 0.5 s, a bar every 2 s, for far longer than the timelines below.
constexpr const char* kSong =
    R"({"format": "factoria.song/1", "tempo": 120, "meter": "4/4", "key": "C", "mode": "major",
    "tracks": {"lead": {"instrument": "keys", "patterns": {"a": "C4:4 E4 G4 r"}}},
    "sections": [{"name": "main", "play": {"lead": "a*8"}}]})";

std::string wav_of(const std::vector<double>& x) {
    std::string b;
    auto u32 = [&](std::uint32_t v) {
        for (int i = 0; i < 4; ++i) b.push_back(char(v >> (8 * i)));
    };
    auto u16 = [&](std::uint16_t v) {
        b.push_back(char(v));
        b.push_back(char(v >> 8));
    };
    b += "RIFF";
    u32(std::uint32_t(36 + x.size() * 2));
    b += "WAVEfmt ";
    u32(16);
    u16(1);
    u16(1);
    u32(kRate);
    u32(kRate * 2);
    u16(2);
    u16(16);
    b += "data";
    u32(std::uint32_t(x.size() * 2));
    for (double v : x) u16(std::uint16_t(std::int16_t(std::lround(std::clamp(v, -1.0, 1.0) * 32767.0))));
    return b;
}

// Decaying 1 kHz hits every `period` seconds from `offset`, `seconds` long.
std::vector<double> hits(double period, double seconds, double offset) {
    std::vector<double> x(std::size_t(seconds * kRate), 0.0);
    for (double at = offset; at < seconds - 0.2; at += period)
        for (std::size_t i = 0; i < std::size_t(0.1 * kRate); ++i) {
            const std::size_t k = std::size_t(at * kRate) + i;
            if (k < x.size())
                x[k] += 0.5 * std::exp(-double(i) / kRate / 0.015) *
                        std::sin(2.0 * std::numbers::pi * 1000.0 * double(i) / kRate);
        }
    return x;
}

struct Fixture {
    TempDir tmp;
    Engine e;
    explicit Fixture(const std::string& music, double musicAt = 0.0, double duration = 10.0) {
        authoring::install();
        write_all(
            tmp.path / "factoria.json",
            R"({"format":"factoria.project/1","name":"Snap","id":"com.example.snap","mainScene":"scenes/main.scene.json"})");
        write_all(tmp.path / "scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[]})");
        write_all(tmp.path / "assets/music/t.song.json", kSong);
        EngineConfig cfg;
        cfg.projectDir = tmp.str();
        cfg.headless = true;
        cfg.hotReload = false;
        cfg.graphics = false;  // timelines need no graphics device: several Fixtures may be alive in one case
        cfg.audioDevice = false;
        std::string err;
        REQUIRE_MESSAGE(e.init(cfg, nullptr, &err), err);
        register_audio_beats_commands(e.commands(), tmp.str());
        ok("timeline.create", {{"path", kTl}, {"duration", duration}, {"markers", Json::array({marker(4.6, "m")})}});
        ok("timeline.add_track", {{"path", kTl},
                                  {"kind", "card"},
                                  {"name", "titles"},
                                  {"items", Json::array({card(0.7, "A"), card(2.9, "B"), card(5.2, "C")})}});
        ok("timeline.add_track", {{"path", kTl},
                                  {"kind", "property"},
                                  {"name", "cam"},
                                  {"entity", "cam"},
                                  {"component", "Transform"},
                                  {"field", "position"},
                                  {"keys", Json::array({key(0.1), key(3.3)})}});
        ok("timeline.add_track", {{"path", kTl},
                                  {"kind", "music"},
                                  {"name", "music"},
                                  {"items", Json::array({Json::object({{"at", musicAt}, {"music", music}})})}});
    }
    static Json marker(double t, const char* name) { return Json::object({{"t", t}, {"name", name}}); }
    static Json card(double at, const char* text) {
        return Json::object({{"at", at}, {"duration", 1.0}, {"text", text}});
    }
    static Json key(double t) { return Json::object({{"t", t}, {"value", Json::array({t, 0, 10})}}); }
    Json ok(const char* cmd, Json args) {
        CommandResult r = e.commands().call(cmd, args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    Json snap(Json args) {
        args["path"] = kTl;
        return ok("timeline.snap", args);
    }
    CommandResult try_snap(Json args) {
        args["path"] = kTl;
        return e.commands().call("timeline.snap", args);
    }
    std::string text() { return read_text(tmp.path / kTl); }
    Json doc() { return Json::parse(text()); }
    static std::string read_text(const std::filesystem::path& p) {
        std::ifstream in(p, std::ios::binary);
        return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    }
    double card_at(int i) { return doc()["tracks"][0]["items"][i]["at"].get<double>(); }
    double key_t(int i) { return doc()["tracks"][1]["keys"][i]["t"].get<double>(); }
};

}  // namespace

TEST_CASE("timeline.snap: to beat moves items, keys and markers to the nearest beat, keeping durations") {
    Fixture f("assets/music/t.song.json");
    const Json r = f.snap({{"to", "beat"}});
    CHECK(r["moved"] == 6);
    CHECK(r["grid"]["source"] == "song");
    CHECK(r["grid"]["bpm"].get<double>() == doctest::Approx(120.0));
    CHECK(r["grid"]["meter"] == 4);
    CHECK(r["grid"]["beatCount"].get<int>() > 20);
    CHECK(f.card_at(0) == doctest::Approx(0.5).epsilon(1e-9));
    CHECK(f.card_at(1) == doctest::Approx(3.0).epsilon(1e-9));
    CHECK(f.card_at(2) == doctest::Approx(5.0).epsilon(1e-9));
    CHECK(f.doc()["tracks"][0]["items"][0]["duration"] == 1.0);
    CHECK(f.key_t(0) == doctest::Approx(0.0).epsilon(1e-9));
    CHECK(f.key_t(1) == doctest::Approx(3.5).epsilon(1e-9));
    CHECK(f.doc()["markers"][0]["t"].get<double>() == doctest::Approx(4.5).epsilon(1e-9));
    CHECK(f.doc()["tracks"][2]["items"][0]["at"] == 0.0);  // the music track is not snapped by default
    REQUIRE(r["snapped"].size() == 6);
    CHECK(r["snapped"][0]["track"] == "titles");
    CHECK(r["snapped"][0]["from"].get<double>() == doctest::Approx(0.7));
    CHECK(r["snapped"][0]["to"].get<double>() == doctest::Approx(0.5));
}

TEST_CASE("timeline.snap: to bar and to half, and music that starts later on the timeline") {
    {
        Fixture f("assets/music/t.song.json");
        const Json r = f.snap({{"to", "bar"}});
        CHECK(r["grid"]["barCount"].get<int>() > 5);
        CHECK(f.card_at(0) == doctest::Approx(0.0).epsilon(1e-9));
        CHECK(f.card_at(1) == doctest::Approx(2.0).epsilon(1e-9));
        CHECK(f.card_at(2) == doctest::Approx(6.0).epsilon(1e-9));
    }
    {
        Fixture f("assets/music/t.song.json");
        f.snap({{"to", "half"}});
        CHECK(f.card_at(0) == doctest::Approx(0.75).epsilon(1e-9));
        CHECK(f.card_at(2) == doctest::Approx(5.25).epsilon(1e-9));
    }
    {
        // The music item plays from 1 s: its beats are at 1.0, 1.5, ... on the timeline (the file is the music item's).
        Fixture f("assets/music/t.song.json", 1.0);
        const Json r = f.snap({{"to", "beat"}});
        CHECK(r["grid"]["musicAt"] == 1.0);
        CHECK(f.card_at(0) == doctest::Approx(1.0).epsilon(1e-9));  // 0.7 -> the first beat, 1.0
        CHECK(f.card_at(1) == doctest::Approx(3.0).epsilon(1e-9));
    }
}

TEST_CASE("timeline.snap: to marker, what and tracks limit the edit") {
    {  // one Engine at a time: each Fixture owns a graphics device, and sokol keeps its state in globals
        Fixture f("assets/music/t.song.json");
        f.ok("timeline.set",
             {{"path", kTl}, {"markers", Json::array({Fixture::marker(4.0, "a"), Fixture::marker(8.0, "b")})}});
        const Json r = f.snap({{"to", "marker"}, {"what", Json::array({"items"})}});
        CHECK(r["moved"] == 3);
        CHECK(r["grid"]["markers"] == 2);
        CHECK(f.card_at(0) == doctest::Approx(4.0));  // 0.7 -> 4 (nothing nearer)
        CHECK(f.card_at(2) == doctest::Approx(4.0));  // 5.2 -> 4 (1.2 away; 8 is 2.8)
        CHECK(f.key_t(0) == doctest::Approx(0.1));    // keys not asked for
    }

    Fixture g("assets/music/t.song.json");
    const Json only = g.snap({{"to", "beat"}, {"tracks", Json::array({"cam"})}});
    CHECK(only["moved"] == 2);
    CHECK(g.card_at(0) == doctest::Approx(0.7));
    CHECK(g.doc()["markers"][0]["t"].get<double>() == doctest::Approx(4.6));  // markers move only without `tracks`
    auto bad = g.try_snap({{"to", "beat"}, {"tracks", Json::array({"camm"})}});
    CHECK_FALSE(bad.ok);
    CHECK(bad.error.dump().find("cam") != std::string::npos);
}

TEST_CASE("timeline.snap: tolerance leaves what is far alone; dryRun writes nothing; undo restores") {
    Fixture f("assets/music/t.song.json");
    const std::string before = f.text();
    const Json dry = f.snap({{"to", "beat"}, {"tolerance", 0.15}, {"dryRun", true}});
    CHECK(dry["dryRun"] == true);
    CHECK(dry["moved"] == 3);  // 2.9 -> 3.0, key 0.1 -> 0, marker 4.6 -> 4.5
    CHECK(dry["farther"] == 3);
    CHECK(dry["undo"].is_null());
    CHECK(f.text() == before);

    const Json r = f.snap({{"to", "beat"}, {"tolerance", 0.15}});
    CHECK(r["moved"] == 3);
    CHECK(f.card_at(0) == doctest::Approx(0.7));
    CHECK(f.card_at(1) == doctest::Approx(3.0).epsilon(1e-9));
    REQUIRE(r["undo"].is_object());
    CHECK(r["undo"]["command"] == "timeline.restore");
    f.ok(r["undo"]["command"].get<std::string>().c_str(), r["undo"]["args"]);
    CHECK(Json::parse(f.text()) == Json::parse(before));
}

TEST_CASE("timeline.snap: refuses what would end past the duration, and extendDuration allows it") {
    Fixture f("assets/music/t.song.json");
    f.ok("timeline.add_item", {{"path", kTl},
                               {"track", "titles"},
                               {"item", Json::object({{"at", 9.2}, {"duration", 0.7}, {"text", "Late"}})}});
    const std::string before = f.text();
    auto r = f.try_snap({{"to", "bar"}});  // 9.2 -> 10, ending at 10.7
    CHECK_FALSE(r.ok);
    const std::string msg = r.error.dump();
    CHECK(msg.find("past the timeline's duration") != std::string::npos);
    CHECK(msg.find("extendDuration") != std::string::npos);
    CHECK(f.text() == before);
    const Json ok = f.snap({{"to", "bar"}, {"extendDuration", true}});
    CHECK(ok["duration"].get<double>() == doctest::Approx(10.7));
}

TEST_CASE("timeline.snap: refuses two keys on the same time, a missing music and a timeline the parser refuses") {
    Fixture f("assets/music/t.song.json");
    f.ok("timeline.set_keys", {{"path", kTl}, {"track", "cam"}, {"keys", Json::array({Fixture::key(0.2)})}});
    const std::string before = f.text();
    auto r = f.try_snap({{"to", "bar"}, {"tracks", Json::array({"cam"})}});  // 0.1, 0.2 and 3.3 -> 0, 0, 4
    CHECK_FALSE(r.ok);
    CHECK(r.error.dump().find("would land on t=") != std::string::npos);
    CHECK(f.text() == before);

    // Two fades that snap onto the same time overlap, which the parser refuses.
    f.ok("timeline.add_track", {{"path", kTl},
                                {"kind", "fade"},
                                {"name", "fades"},
                                {"items", Json::array({Json::object({{"at", 5.1}, {"duration", 0.1}}),
                                                       Json::object({{"at", 5.3}, {"duration", 0.1}})})}});
    const std::string withFades = f.text();
    auto fades = f.try_snap({{"to", "bar"}, {"tracks", Json::array({"fades"})}});
    CHECK_FALSE(fades.ok);
    CHECK(fades.error.dump().find("refuses") != std::string::npos);
    CHECK(f.text() == withFades);

    // No `music` and no music item.
    f.ok("timeline.remove_track", {{"path", kTl}, {"track", "music"}});
    auto none = f.try_snap({{"to", "beat"}});
    CHECK_FALSE(none.ok);
    CHECK(none.error.dump().find("music") != std::string::npos);
    const Json given =
        f.snap({{"to", "beat"}, {"music", "assets/music/t.song.json"}, {"tracks", Json::array({"titles"})}});
    CHECK(given["moved"] == 3);
}

TEST_CASE("timeline.snap: a sound's beats come from detect_beats") {
    Fixture f("assets/music/clicks.wav", 0.0, 14.0);
    write_all(f.tmp.path / "assets/music/clicks.wav", wav_of(hits(0.5, 14.0, 0.2)));
    const Json r = f.snap({{"to", "beat"}, {"tracks", Json::array({"titles"})}, {"meter", 4}});
    CHECK(r["grid"]["source"] == "audio");
    CHECK(r["grid"]["bpm"].get<double>() == doctest::Approx(120.0).epsilon(0.02));
    // Clicks at 0.2, 0.7, 1.2 ... : 0.7 is already on a beat (within the detector's few milliseconds), 2.9 -> 3.2 or 2.7.
    CHECK(std::fabs(f.card_at(0) - 0.7) < 0.02);
    CHECK(std::fabs(f.card_at(1) - 2.7) < 0.02);
    CHECK(std::fabs(f.card_at(2) - 5.2) < 0.02);
}

TEST_CASE("timeline.snap: a point halfway between two beats goes to the earlier one, keys either side go apart") {
    Fixture f("assets/music/t.song.json");
    f.ok("timeline.add_item", {{"path", kTl}, {"track", "titles"}, {"item", Fixture::card(0.25, "Tie")}});
    f.ok("timeline.add_item", {{"path", kTl}, {"track", "titles"}, {"item", Fixture::card(0.75, "Tie2")}});
    f.ok("timeline.set_keys",
         {{"path", kTl}, {"track", "cam"}, {"keys", Json::array({Fixture::key(0.24), Fixture::key(0.26)})}});
    f.ok("timeline.remove_keys", {{"path", kTl}, {"track", "cam"}, {"times", Json::array({0.1, 3.3})}});
    const Json r = f.snap({{"to", "beat"}, {"tracks", Json::array({"titles", "cam"})}});
    CHECK(r["moved"] == 7);                                     // 5 cards (3 + the 2 added), 2 keys
    CHECK(f.card_at(0) == doctest::Approx(0.0).epsilon(1e-9));  // 0.25: halfway between 0 and 0.5
    CHECK(f.card_at(1) == doctest::Approx(0.5).epsilon(1e-9));  // 0.7
    CHECK(f.card_at(2) == doctest::Approx(0.5).epsilon(1e-9));  // 0.75: halfway between 0.5 and 1
    const Json keys = f.doc()["tracks"][1]["keys"];
    CHECK(keys[0]["t"].get<double>() ==
          doctest::Approx(0.0).epsilon(1e-9));  // 0.24 -> 0 and 0.26 -> 0.5: either side of 0.25
    CHECK(keys[1]["t"].get<double>() == doctest::Approx(0.5).epsilon(1e-9));
}

TEST_CASE("timeline.snap: items that land on one time keep the order they had") {
    Fixture f("assets/music/t.song.json");
    f.ok("timeline.add_item", {{"path", kTl}, {"track", "titles"}, {"item", Fixture::card(0.6, "First")}});
    const Json r = f.snap({{"to", "beat"}, {"tracks", Json::array({"titles"})}});
    CHECK(r["moved"] == 4);
    const Json items = f.doc()["tracks"][0]["items"];
    CHECK(items[0]["text"] == "First");  // 0.6 -> 0.5, before "A" (0.7 -> 0.5)
    CHECK(items[1]["text"] == "A");
    CHECK(items[0]["at"] == items[1]["at"]);
}

TEST_CASE("timeline.snap: to marker with tracks, and null for tracks, dryRun and extendDuration") {
    Fixture f("assets/music/t.song.json");
    f.ok("timeline.set",
         {{"path", kTl}, {"markers", Json::array({Fixture::marker(0.0, "a"), Fixture::marker(4.0, "b")})}});
    const Json r = f.snap({{"to", "marker"}, {"tracks", Json::array({"cam"})}});
    CHECK(r["grid"]["markers"] == 2);
    CHECK(r["grid"]["points"] == 2);
    CHECK(f.key_t(0) == doctest::Approx(0.0));  // 0.1 -> 0
    CHECK(f.key_t(1) == doctest::Approx(4.0));  // 3.3 -> 4

    // `tracks: null` is "not given": the markers move like they do without it, and null flags are false.
    Fixture g("assets/music/t.song.json");
    const Json n = g.snap({{"to", "beat"}, {"tracks", nullptr}, {"dryRun", nullptr}, {"extendDuration", nullptr}});
    CHECK(n["dryRun"] == false);
    CHECK(n["moved"] == 6);  // the same as to beat without `tracks`, markers included
    CHECK(g.doc()["markers"][0]["t"].get<double>() == doctest::Approx(4.5));
    auto bad = g.try_snap({{"to", "beat"}, {"dryRun", "yes"}});
    CHECK_FALSE(bad.ok);
}

namespace {
// Makes a file look like it was written `seconds` ago (a file left alone is trusted by its size and time).
void age_file(const std::filesystem::path& file, int seconds) {
    std::filesystem::last_write_time(file,
                                     std::filesystem::file_time_type::clock::now() - std::chrono::seconds(seconds));
}
}  // namespace

TEST_CASE(
    "timeline.snap: a file written a moment ago is analysed again after a same-size rewrite; an old one is cached") {
    Fixture f("assets/music/t.song.json");
    const auto song = f.tmp.path / "assets/music/t.song.json";
    // Fresh (just written): never served from the cache, even for the same options.
    CHECK(f.snap({{"to", "beat"}, {"dryRun", true}})["grid"]["cached"] == false);
    CHECK(f.snap({{"to", "beat"}, {"dryRun", true}})["grid"]["cached"] == false);
    // The tempo changes in a rewrite of the same size: the answer follows the file.
    std::string faster = kSong;
    const std::size_t at = faster.find("120");
    REQUIRE(at != std::string::npos);
    faster.replace(at, 3, "100");
    REQUIRE(faster.size() == std::string(kSong).size());
    write_all(song, faster);
    CHECK(f.snap({{"to", "beat"}, {"dryRun", true}})["grid"]["bpm"] == 100.0);
    // Left alone for a while, the same file is trusted by its size and time.
    age_file(song, 3600);
    CHECK(f.snap({{"to", "beat"}, {"dryRun", true}})["grid"]["cached"] == false);  // first time as an old file
    CHECK(f.snap({{"to", "beat"}, {"dryRun", true}})["grid"]["cached"] == true);
}

TEST_CASE("timeline.snap: the beats of one file are analysed once for a dryRun and the snap after it") {
    Fixture f("assets/music/t.song.json");
    age_file(f.tmp.path / "assets/music/t.song.json", 3600);
    const Json dry = f.snap({{"to", "beat"}, {"dryRun", true}});
    CHECK(dry["grid"]["cached"] == false);
    const Json real = f.snap({{"to", "beat"}});
    CHECK(real["grid"]["cached"] == true);
    CHECK(real["moved"] == dry["moved"]);
    // Another option, or another file content, is analysed again.
    write_all(f.tmp.path / "assets/music/t.song.json", std::string(kSong) + "\n\n");
    age_file(f.tmp.path / "assets/music/t.song.json", 3600);
    CHECK(f.snap({{"to", "beat"}})["grid"]["cached"] == false);
}
