// LipSync through the real engine: a *.visemes.json read from the project drives the mouth of a Puppet2D on the fixed step, and a
// track file that changes on disk is read again; mode live hears the voice of its source through the mixer's tap.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#include "../../audio/tests/visemes_test_voice.h"
#include "doctest.h"
#include "fa/audio/audio.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/puppet2d.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {
std::string track_json(const char* viseme, double seconds) {
    return std::string(R"({"format":"factoria.visemes/1","seconds":)") + std::to_string(seconds) +
           R"(,"cues":[{"t":0,"viseme":"sil"},{"t":0.1,"viseme":")" + viseme + R"("}]})";
}
}  // namespace

TEST_CASE(
    "lip sync: a visemes track moves the mouth of a Puppet2D in the running engine, and a changed file is read again") {
    const stdfs::path dir = fs::make_temp_dir("fa_lipsync").value();
    stdfs::create_directories(dir / "assets");
    REQUIRE(
        fs::write_text((dir / "factoria.json").generic_string(),
                       R"({"format":"factoria.project/1","name":"G","id":"com.example.g","mainScene":"main.scene.json",
                               "display":{"width":64,"height":64},"physics":{"fixedHz":60}})")
            .ok());
    const stdfs::path track = dir / "assets/hello.visemes.json";
    REQUIRE(fs::write_text(track.generic_string(), track_json("aa", 30.0)).ok());
    REQUIRE(fs::write_text((dir / "main.scene.json").generic_string(),
                           R"({"format":"factoria.scene/1","entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"hero","components":{"Transform":{},"Puppet2D":{},
        "LipSync":{"visemes":"assets/hello.visemes.json","playing":true,"smoothing":0}}}]})")
                .ok());
    EngineConfig c;
    c.projectDir = dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    c.hotReloadAssets = true;
    c.memoryStorage = true;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    e.step(30);
    const Entity hero = e.world().find("hero");
    REQUIRE(!hero.is_null());
    const Puppet2D* pd = e.world().get<Puppet2D>(hero);
    REQUIRE(pd != nullptr);
    CHECK(pd->mouthOpen == doctest::Approx(0.8f).epsilon(0.05));
    CHECK(pd->mouthRound < 0.01f);
    CHECK(e.world().get<LipSync>(hero)->viseme == "aa");

    // The file changes on disk: the watcher drops the cached track and the playing mouth carries on in the new one.
    REQUIRE(fs::write_text(track.generic_string(), track_json("O", 30.0)).ok());
    stdfs::last_write_time(track, stdfs::file_time_type::clock::now() + std::chrono::seconds(30));
    e.step(60);
    CHECK(pd->mouthRound == doctest::Approx(0.8f).epsilon(0.05));
    CHECK(pd->mouthOpen == doctest::Approx(0.5f).epsilon(0.05));
    e.shutdown();
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}

namespace {
// A mono 16-bit WAV of `samples` at `rate`.
void write_wav(const stdfs::path& file, const std::vector<float>& samples, int rate) {
    std::string b;
    auto u32 = [&](std::uint32_t v) {
        for (int i = 0; i < 4; ++i) b.push_back(char((v >> (8 * i)) & 0xFF));
    };
    auto u16 = [&](std::uint16_t v) {
        b.push_back(char(v & 0xFF));
        b.push_back(char(v >> 8));
    };
    const auto bytes = std::uint32_t(samples.size() * 2);
    b += "RIFF";
    u32(36 + bytes);
    b += "WAVEfmt ";
    u32(16);
    u16(1);
    u16(1);
    u32(std::uint32_t(rate));
    u32(std::uint32_t(rate) * 2);
    u16(2);
    u16(16);
    b += "data";
    u32(bytes);
    for (const float s : samples) u16(std::uint16_t(std::int16_t(std::lround(std::clamp(s, -1.0f, 1.0f) * 32767.0f))));
    REQUIRE(fs::write_text(file.generic_string(), b).ok());
}
}  // namespace

TEST_CASE("lip sync: mode live hears the voice its source plays (a vowel opens the mouth, silence keeps it shut) and "
          "gives the "
          "voice's tap back when it stops listening") {
    const stdfs::path dir = fs::make_temp_dir("fa_lipsync_live").value();
    stdfs::create_directories(dir / "assets");
    constexpr int kRate = 44100;
    std::vector<float> vowel(std::size_t(2 * kRate), 0.0f), quiet(std::size_t(kRate), 0.0f);
    viseme_test::add_vowel(vowel, 0, 2.0, 120.0, viseme_test::kA, 0.15, kRate, 0.005);
    write_wav(dir / "assets/aa.wav", vowel, kRate);
    write_wav(dir / "assets/quiet.wav", quiet, kRate);
    REQUIRE(
        fs::write_text((dir / "factoria.json").generic_string(),
                       R"({"format":"factoria.project/1","name":"G","id":"com.example.g","mainScene":"main.scene.json",
                               "display":{"width":64,"height":64},"physics":{"fixedHz":60}})")
            .ok());
    REQUIRE(fs::write_text((dir / "main.scene.json").generic_string(),
                           R"({"format":"factoria.scene/1","entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"talker","components":{"Transform":{},"AudioSource":{"clip":"assets/aa.wav","loop":true,"playOnStart":true}}},
      {"id":"mute","components":{"Transform":{},"AudioSource":{"clip":"assets/quiet.wav","loop":true,"playOnStart":true}}},
      {"id":"hero","components":{"Transform":{},"Puppet2D":{},"LipSync":{"mode":"live","source":"talker"}}},
      {"id":"shy","components":{"Transform":{},"Puppet2D":{},"LipSync":{"mode":"live","source":"mute"}}}]})")
                .ok());
    EngineConfig c;
    c.projectDir = dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    c.memoryStorage = true;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    e.step(30);
    World& w = e.world();
    const Entity hero = w.find("hero"), shy = w.find("shy"), talker = w.find("talker");
    REQUIRE(!hero.is_null());
    REQUIRE(!shy.is_null());
    const VoiceId voice = e.audio().source_voice(w, talker);
    REQUIRE(voice != 0);

    CHECK(w.get<LipSync>(hero)->viseme == "aa");
    CHECK(w.get<LipSync>(hero)->activity > 0.3f);
    CHECK(w.get<Puppet2D>(hero)->mouthOpen > 0.4f);
    CHECK(w.get<LipSync>(shy)->viseme == "sil");
    CHECK(w.get<Puppet2D>(shy)->mouthOpen < 0.02f);

    std::vector<float> buf(256);
    int rate = 0;
    CHECK(e.audio().read_voice_tap(voice, buf.data(), buf.size(), rate) == buf.size());  // tapped while hero listens
    w.remove<LipSync>(hero);
    e.step(1);
    CHECK(e.audio().read_voice_tap(voice, buf.data(), buf.size(), rate) == 0);  // nobody listens: the tap went back
    CHECK(e.audio().set_voice_tap(voice, false) == false);

    // Back to mode track: the voice of `mute` is not tapped any more either, and the mouth relaxes.
    w.get<LipSync>(shy)->mode = LipSyncMode::Track;
    e.step(1);
    const VoiceId muteVoice = e.audio().source_voice(w, w.find("mute"));
    REQUIRE(muteVoice != 0);
    CHECK(e.audio().read_voice_tap(muteVoice, buf.data(), buf.size(), rate) == 0);
    e.shutdown();
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}

TEST_CASE(
    "lip sync: two live LipSyncs share the tap of one source, a removed one gives the mouth back at once, and a mixer "
    "that stops sends the mouth to rest") {
    const stdfs::path dir = fs::make_temp_dir("fa_lipsync_shared").value();
    stdfs::create_directories(dir / "assets");
    constexpr int kRate = 44100;
    std::vector<float> vowel(std::size_t(2 * kRate), 0.0f);
    viseme_test::add_vowel(vowel, 0, 2.0, 120.0, viseme_test::kA, 0.15, kRate, 0.005);
    write_wav(dir / "assets/aa.wav", vowel, kRate);
    REQUIRE(
        fs::write_text((dir / "factoria.json").generic_string(),
                       R"({"format":"factoria.project/1","name":"G","id":"com.example.g","mainScene":"main.scene.json",
                               "display":{"width":64,"height":64},"physics":{"fixedHz":60}})")
            .ok());
    REQUIRE(fs::write_text((dir / "main.scene.json").generic_string(),
                           R"({"format":"factoria.scene/1","entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"talker","components":{"Transform":{},"AudioSource":{"clip":"assets/aa.wav","loop":true,"playOnStart":true}}},
      {"id":"a","components":{"Transform":{},"Puppet2D":{"mouthSmile":0.2},"LipSync":{"mode":"live","source":"talker"}}},
      {"id":"b","components":{"Transform":{},"Puppet2D":{},"LipSync":{"mode":"live","source":"talker"}}}]})")
                .ok());
    EngineConfig c;
    c.projectDir = dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    c.memoryStorage = true;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    e.step(30);
    World& w = e.world();
    const Entity a = w.find("a"), b = w.find("b");
    const VoiceId voice = e.audio().source_voice(w, w.find("talker"));
    REQUIRE(voice != 0);
    REQUIRE(w.get<Puppet2D>(a)->mouthOpen > 0.4f);
    REQUIRE(w.get<Puppet2D>(b)->mouthOpen > 0.4f);

    // One of the two stops listening: the other still hears (the tap is not given back under it), and the removed one's mouth
    // goes back to what it was before the step that follows.
    std::vector<float> buf(256);
    int rate = 0;
    w.remove<LipSync>(a);
    CHECK(w.get<Puppet2D>(a)->mouthOpen == 0.0f);
    CHECK(w.get<Puppet2D>(a)->mouthSmile == doctest::Approx(0.2f));
    e.step(5);
    CHECK(e.audio().read_voice_tap(voice, buf.data(), buf.size(), rate) == buf.size());
    CHECK(w.get<Puppet2D>(b)->mouthOpen > 0.4f);

    // The mixer stops (paused audio): no new samples arrive, and the mouth goes to rest instead of holding the vowel.
    e.audio().set_paused(true);
    e.step(30);
    CHECK(w.get<LipSync>(b)->viseme == "sil");
    CHECK(w.get<Puppet2D>(b)->mouthOpen < 0.05f);
    e.audio().set_paused(false);
    e.step(30);
    CHECK(w.get<Puppet2D>(b)->mouthOpen > 0.4f);

    w.remove<LipSync>(b);
    e.step(1);
    CHECK(e.audio().read_voice_tap(voice, buf.data(), buf.size(), rate) == 0);  // the last listener gave the tap back
    e.shutdown();
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}

TEST_CASE("lip sync: a track that was missing is read when it exists, with hot reload off") {
    const stdfs::path dir = fs::make_temp_dir("fa_lipsync_late").value();
    stdfs::create_directories(dir / "assets");
    REQUIRE(
        fs::write_text((dir / "factoria.json").generic_string(),
                       R"({"format":"factoria.project/1","name":"G","id":"com.example.g","mainScene":"main.scene.json",
                               "display":{"width":64,"height":64},"physics":{"fixedHz":60}})")
            .ok());
    const stdfs::path track = dir / "assets/late.visemes.json";
    REQUIRE(fs::write_text((dir / "main.scene.json").generic_string(),
                           R"({"format":"factoria.scene/1","entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"hero","components":{"Transform":{},"Puppet2D":{},
        "LipSync":{"visemes":"assets/late.visemes.json","playing":true,"smoothing":0}}}]})")
                .ok());
    EngineConfig c;
    c.projectDir = dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    c.hotReloadAssets = false;
    c.memoryStorage = true;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    e.step(10);  // the file does not exist: the voice does not start
    const Entity hero = e.world().find("hero");
    REQUIRE(!hero.is_null());
    LipSync* lip = e.world().get<LipSync>(hero);
    REQUIRE(lip != nullptr);
    CHECK_FALSE(lip->playing);
    // The track is made later in the session: the next start reads it (a read error is not remembered).
    REQUIRE(fs::write_text(track.generic_string(), track_json("aa", 30.0)).ok());
    lip->playing = true;
    e.step(30);
    const Puppet2D* pd = e.world().get<Puppet2D>(hero);
    REQUIRE(pd != nullptr);
    CHECK(lip->playing);
    CHECK(pd->mouthOpen == doctest::Approx(0.8f).epsilon(0.05));
    e.shutdown();
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}
