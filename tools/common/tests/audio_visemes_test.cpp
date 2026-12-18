// audio.visemes (tools/common/src/audio_visemes_commands.cpp) and the project's knowledge of *.visemes.json and *.moods.json.
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <filesystem>
#include <string>
#include <vector>

#include "../../../engine/audio/tests/visemes_test_voice.h"
#include "fa/core/command.h"
#include "fa/core/hash.h"
#include "fa/core/json.h"
#include "fa/scene/viseme.h"
#include "fa/tooling/tooling.h"
#include "fa/tooling/validate.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// A 16-bit mono WAV of a synthetic voice: `vowels` one after the other, 0.3 s apart, `shift` Hz of pitch added (another clip).
std::string voice_wav(int vowels, double shift = 0.0) {
    using namespace viseme_test;
    const int rate = 16000;
    std::vector<float> samples(std::size_t(rate * (0.4 + 0.5 * vowels + 0.4)), 0.0f);
    const Vowel list[] = {kA, kI, kU, kO};
    for (int i = 0; i < vowels; ++i)
        add_vowel(samples, std::size_t((0.4 + 0.5 * i) * rate), 0.3, 130.0 + shift, list[i % 4], 0.1, rate, 0.05);
    std::string b;
    auto u32 = [&](std::uint32_t v) {
        for (int i = 0; i < 4; ++i) b.push_back(char(v >> (8 * i)));
    };
    auto u16 = [&](std::uint16_t v) {
        b.push_back(char(v));
        b.push_back(char(v >> 8));
    };
    b += "RIFF";
    u32(std::uint32_t(36 + samples.size() * 2));
    b += "WAVEfmt ";
    u32(16);
    u16(1);
    u16(1);
    u32(std::uint32_t(rate));
    u32(std::uint32_t(rate * 2));
    u16(2);
    u16(16);
    b += "data";
    u32(std::uint32_t(samples.size() * 2));
    for (const float s : samples) u16(std::uint16_t(std::int16_t(std::lround(std::clamp(s, -1.0f, 1.0f) * 32767.0f))));
    return b;
}

struct Project {
    testing::TempDir tmp;
    CommandRegistry registry;
    Project() { register_tooling_commands(registry, tmp.str()); }
    void write(const std::string& rel, const std::string& data) { testing::write_all(tmp.path / rel, data); }
    Json manifest() { return *parse_json(testing::read_all(tmp.path / "assets.json")); }
    CommandResult call(const Json& args) { return registry.call("audio.visemes", args); }
    VisemeTrack read_track(const std::string& rel) {
        auto json = parse_json(testing::read_all(tmp.path / rel));
        REQUIRE(json.ok());
        auto track = parse_visemes(*json, rel);
        REQUIRE_MESSAGE(track.ok(), track.error().message);
        return *track;
    }
};

bool has_issue(const std::vector<ValidationIssue>& list, const std::string& file, const std::string& text) {
    for (const ValidationIssue& i : list)
        if (i.file == file && (i.message.find(text) != std::string::npos || i.hint.find(text) != std::string::npos))
            return true;
    return false;
}

}  // namespace

TEST_CASE("audio.visemes: a voice clip becomes a track that parses, next to the clip, with its recipe") {
    Project p;
    p.write("assets/voice/line.wav", voice_wav(3));
    const CommandResult r = p.call({{"path", "assets/voice/line.wav"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["path"] == "assets/voice/line.visemes.json");
    CHECK(r.result["cues"].get<int>() >= 4);
    CHECK(r.result["seconds"].get<double>() == doctest::Approx(2.3).epsilon(0.01));
    CHECK(r.result["warnings"].is_array());
    CHECK(r.result["nextSteps"][0].get<std::string>().find("LipSync") != std::string::npos);
    bool aa = false;
    for (const Json& v : r.result["visemesUsed"]) aa = aa || v == "aa";
    CHECK(aa);

    const VisemeTrack track = p.read_track("assets/voice/line.visemes.json");
    CHECK(track.audio == "assets/voice/line.wav");
    CHECK(track.cues.size() == r.result["cues"].get<std::size_t>());
    for (std::size_t i = 1; i < track.cues.size(); ++i) CHECK(track.cues[i].t > track.cues[i - 1].t);
    CHECK(track.cues.back().viseme == Viseme::sil);

    const Json recipe = p.manifest()["assets"]["assets/voice/line.visemes.json"]["provenance"]["recipe"];
    CHECK(recipe["command"] == "audio.visemes");
    CHECK(recipe["args"]["path"] == "assets/voice/line.wav");
    CHECK(recipe["inputs"][0]["path"] == "assets/voice/line.wav");
    auto sha = sha256_file_hex(p.tmp.path / "assets/voice/line.wav");
    REQUIRE(sha.ok());
    CHECK(recipe["inputs"][0]["sha256"] == *sha);

    // The write goes through the command's `out`, marked as a written project path (the editor's Undo restores it).
    const CommandInfo* info = p.registry.info("audio.visemes");
    REQUIRE(info);
    CHECK(info->inputSchema["properties"]["out"]["x-fa-path"] == "write");
    CHECK(info->inputSchema["properties"]["path"]["x-fa-path"] == "read");
}

TEST_CASE("audio.visemes: an existing track is kept without overwrite, dryRun writes nothing, out chooses the file") {
    Project p;
    p.write("assets/voice/line.wav", voice_wav(2));
    const CommandResult dry = p.call({{"path", "assets/voice/line.wav"}, {"dryRun", true}});
    REQUIRE_MESSAGE(dry.ok, dry.error.dump());
    CHECK(dry.result["written"] == false);
    CHECK(!stdfs::exists(p.tmp.path / "assets/voice/line.visemes.json"));

    REQUIRE(p.call({{"path", "assets/voice/line.wav"}}).ok);
    const CommandResult again = p.call({{"path", "assets/voice/line.wav"}});
    CHECK(!again.ok);
    CHECK(again.error.dump().find("overwrite") != std::string::npos);
    CHECK(p.call({{"path", "assets/voice/line.wav"}, {"overwrite", true}}).ok);

    const CommandResult other = p.call({{"path", "assets/voice/line.wav"}, {"out", "assets/tracks/x.visemes.json"}});
    REQUIRE_MESSAGE(other.ok, other.error.dump());
    CHECK(other.result["path"] == "assets/tracks/x.visemes.json");
    CHECK(stdfs::exists(p.tmp.path / "assets/tracks/x.visemes.json"));
    CHECK(!p.call({{"path", "assets/voice/line.wav"}, {"out", "assets/tracks/x.json"}}).ok);
}

TEST_CASE("audio.visemes: dryRun with an existing out warns instead of failing, and a language over 32 characters is "
          "refused") {
    Project p;
    p.write("assets/voice/line.wav", voice_wav(2));
    REQUIRE(p.call({{"path", "assets/voice/line.wav"}}).ok);
    const std::string before = testing::read_all(p.tmp.path / "assets/voice/line.visemes.json");
    const CommandResult dry = p.call({{"path", "assets/voice/line.wav"}, {"dryRun", true}});
    REQUIRE_MESSAGE(dry.ok, dry.error.dump());
    CHECK(dry.result["written"] == false);
    bool warned = false;
    for (const Json& w : dry.result["warnings"])
        warned = warned || w.get<std::string>().find("overwrite") != std::string::npos;
    CHECK(warned);
    CHECK(testing::read_all(p.tmp.path / "assets/voice/line.visemes.json") == before);
    // with overwrite there is nothing to warn about
    const CommandResult over = p.call({{"path", "assets/voice/line.wav"}, {"dryRun", true}, {"overwrite", true}});
    REQUIRE(over.ok);
    for (const Json& w : over.result["warnings"])
        CHECK(w.get<std::string>().find("already exists") == std::string::npos);

    const CommandResult longLang =
        p.call({{"path", "assets/voice/line.wav"}, {"language", std::string(40, 'x')}, {"overwrite", true}});
    REQUIRE_FALSE(longLang.ok);
    CHECK(longLang.error.dump().find("/language") != std::string::npos);
    CHECK(testing::read_all(p.tmp.path / "assets/voice/line.visemes.json") == before);
}

TEST_CASE("audio.visemes: a transcript and a language are used and stored; an unknown language warns") {
    Project p;
    p.write("assets/voice/line.wav", voice_wav(3));
    const CommandResult r = p.call({{"path", "assets/voice/line.wav"},
                                    {"transcript", "ma pa ma"},
                                    {"language", "es"},
                                    {"out", "assets/a.visemes.json"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["language"] == "es");
    CHECK(p.read_track("assets/a.visemes.json").language == "es");
    bool pp = false;
    for (const Json& v : r.result["visemesUsed"]) pp = pp || v == "PP";
    CHECK(pp);  // the text asked for lips closed
    const Json recipe = p.manifest()["assets"]["assets/a.visemes.json"]["provenance"]["recipe"];
    CHECK(recipe["args"]["transcript"] == "ma pa ma");
    CHECK(recipe["args"]["language"] == "es");

    const CommandResult odd = p.call({{"path", "assets/voice/line.wav"},
                                      {"transcript", "ma pa ma"},
                                      {"language", "xx"},
                                      {"out", "assets/b.visemes.json"}});
    REQUIRE(odd.ok);
    CHECK(odd.result["warnings"].size() >= 1);
}

TEST_CASE("audio.visemes: the track is stale when the clip changes, and assets.regenerate makes it again") {
    Project p;
    p.write("assets/voice/line.wav", voice_wav(2));
    REQUIRE(p.call({{"path", "assets/voice/line.wav"}, {"transcript", "ma pa"}, {"language", "es"}}).ok);
    const Json fresh = p.registry.call("assets.regenerate", {{"stale", true}}).result;
    CHECK(fresh["count"] == 0);

    p.write("assets/voice/line.wav", voice_wav(3, 20.0));
    const CommandResult plan = p.registry.call("assets.regenerate", {{"stale", true}, {"dryRun", true}});
    REQUIRE_MESSAGE(plan.ok, plan.error.dump());
    REQUIRE(plan.result["wouldRun"].size() == 1);
    CHECK(plan.result["wouldRun"][0]["command"] == "audio.visemes");
    const CommandResult done = p.registry.call("assets.regenerate", {{"stale", true}});
    REQUIRE_MESSAGE(done.ok, done.error.dump());
    CHECK(done.result["count"] == 1);
    CHECK(p.read_track("assets/voice/line.visemes.json").seconds == doctest::Approx(2.3).epsilon(0.01));
}

TEST_CASE("audio.visemes: errors say what is wrong and how to fix it") {
    Project p;
    p.write("assets/voice/line.wav", voice_wav(1));
    p.write("assets/notes.txt", "x");
    CommandResult r = p.call({{"path", "assets/notes.txt"}});
    CHECK(!r.ok);
    CHECK(r.error.dump().find("not a sound") != std::string::npos);
    r = p.call({{"path", "assets/voice/lien.wav"}});
    CHECK(!r.ok);
    CHECK(r.error.dump().find("assets/voice/line.wav") != std::string::npos);  // did you mean
    r = p.call({{"path", "assets/voice/line.wav"}, {"transcript", std::string(100001, 'a')}});
    CHECK(!r.ok);
    r = p.call({{"path", "assets/voice/line.wav"}, {"nope", 1}});
    CHECK(!r.ok);
}

TEST_CASE("project.validate: broken visemes and moods documents are errors with their JSON pointer") {
    Project p;
    p.write("assets/ok.moods.json", R"({"format":"factoria.moods/1","moods":{"smug":{"channels":{"smile":0.5}}}})");
    p.write("assets/bad.visemes.json",
            R"({"format":"factoria.visemes/1","seconds":1,"cues":[{"t":0,"viseme":"sil"},{"t":0.2,"viseme":"aaa"}]})");
    p.write("assets/bad.moods.json", R"({"format":"factoria.moods/1","moods":{"x":{"channels":{"smile":3}}}})");
    p.write("assets/gone.visemes.json",
            R"({"format":"factoria.visemes/1","audio":"assets/gone.wav","seconds":1,"cues":[{"t":0,"viseme":"sil"}]})");
    const ValidationReport report = validate_project(p.tmp.str());
    bool pointer = false;
    for (const ValidationIssue& e : report.errors)
        if (e.file == "assets/bad.visemes.json" && e.pointer.find("/cues/1") == 0) pointer = true;
    CHECK(pointer);
    CHECK(has_issue(report.errors, "assets/bad.visemes.json", "aa"));  // did you mean
    CHECK(has_issue(report.errors, "assets/bad.moods.json", ""));
    CHECK(!has_issue(report.errors, "assets/ok.moods.json", ""));
    CHECK(!has_issue(report.errors, "assets/gone.visemes.json", ""));
    CHECK(has_issue(report.warnings, "assets/gone.visemes.json", "assets/gone.wav"));
}

TEST_CASE(
    "project.validate: a LipSync or Face field that names a file of the wrong kind or a missing one is an error") {
    Project p;
    p.write("assets/line.visemes.json",
            R"({"format":"factoria.visemes/1","seconds":1,"cues":[{"t":0,"viseme":"sil"}]})");
    p.write("assets/other.json", "{}");
    p.write("factoria.json",
            R"({"format":"factoria.project/1","name":"T","id":"com.example.t","mainScene":"scenes/main.scene.json"})");
    const Json scene = Json::object(
        {{"format", "factoria.scene/1"},
         {"entities",
          Json::array(
              {Json::object(
                   {{"id", "a"},
                    {"components", Json::object({{"LipSync", Json::object({{"visemes", "assets/other.json"}})}})}}),
               Json::object({{"id", "b"},
                             {"components",
                              Json::object({{"LipSync", Json::object({{"visemes", "assets/lin.visemes.json"}})}})}}),
               Json::object(
                   {{"id", "c"},
                    {"components", Json::object({{"Face", Json::object({{"moods", "assets/line.visemes.json"}})}})}}),
               Json::object(
                   {{"id", "d"},
                    {"components",
                     Json::object({{"LipSync", Json::object({{"visemes", "assets/line.visemes.json"}})}})}})})}});
    p.write("scenes/main.scene.json", scene.dump());
    const ValidationReport report = validate_project(p.tmp.str());
    CHECK(has_issue(report.errors, "scenes/main.scene.json", "is not a visemes document"));
    CHECK(has_issue(report.errors, "scenes/main.scene.json", "assets/line.visemes.json"));  // did you mean for the typo
    CHECK(has_issue(report.errors, "scenes/main.scene.json", "is not a moods document"));
    int onD = 0;
    for (const ValidationIssue& e : report.errors)
        if (e.pointer.find("/entities/3/") == 0) ++onD;
    CHECK(onD == 0);  // the right kind of file is fine
}
