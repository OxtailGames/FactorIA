// A device on demand (Audio::set_on_demand): opened by the first sound on a thread of its own, closed after a silence,
// kept open while held. The device here is the test's (AudioTestAccess::use_device_backend); render() is its callback.
#include <atomic>
#include <chrono>
#include <thread>

#include "audio_test_helpers.h"
#include "../src/audio_testing.h"

using namespace audio_test;

namespace {

struct Backend {
    std::atomic<int> opens{0}, closes{0};
    std::atomic<bool> hold{false};  // open() waits while true: a slow system
    std::atomic<bool> fail{false};
    std::atomic<int> rate{44100};
    std::thread::id openedOn;

    void attach(Audio& audio) {
        AudioTestAccess::use_device_backend(
            audio,
            [this](int& outRate, int& channels) {
                openedOn = std::this_thread::get_id();
                while (hold.load()) std::this_thread::sleep_for(std::chrono::milliseconds(1));
                ++opens;
                outRate = rate.load();
                channels = 2;
                return !fail.load();
            },
            [this] { ++closes; });
    }
};

// Waits up to 10 s (a safety net far above what a thread needs) for `done`.
template <typename F>
bool eventually(F done) {
    const auto limit = std::chrono::steady_clock::now() + std::chrono::seconds(10);
    while (std::chrono::steady_clock::now() < limit) {
        if (done()) return true;
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    return false;
}

float peak_of_render(Audio& audio) {
    std::vector<float> out(512 * 2, 0.0f);
    AudioTestAccess::render(audio, out.data(), 512, 2);
    float peak = 0.0f;
    for (float s : out) peak = std::max(peak, std::fabs(s));
    return peak;
}

struct OnDemand {
    std::filesystem::path dir = fs::make_temp_dir("fa_audio_demand").value();
    Backend backend;
    Audio audio;
    explicit OnDemand(double idleSeconds) {
        fs::set_project_root(fs::path_to_utf8(dir));
        write_sine_wav(dir / "a.wav", 2.0);
        audio.set_on_demand(idleSeconds);
        std::string err;
        REQUIRE(audio.init(true, &err));
        backend.attach(audio);
        REQUIRE(audio.load("a.wav"));
    }
    ~OnDemand() {
        audio.shutdown();
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
};

}  // namespace

TEST_CASE("audio on demand: nothing opens until a sound, which starts at its beginning however long the device takes") {
    OnDemand d(60.0);
    CHECK_FALSE(d.audio.has_device());
    CHECK(d.backend.opens == 0);

    d.backend.hold = true;
    PlayParams loop;
    loop.loop = true;
    const VoiceId voice = d.audio.play("a.wav", loop);  // returns while the device is still opening
    REQUIRE(voice != 0);
    CHECK(d.audio.has_device());
    CHECK(d.backend.opens == 0);
    CHECK(peak_of_render(d.audio) == 0.0f);  // not armed: silence, and nothing advances

    d.backend.hold = false;
    REQUIRE(eventually([&] { return peak_of_render(d.audio) > 0.05f; }));
    CHECK(d.backend.opens == 1);
    CHECK(d.backend.openedOn != std::this_thread::get_id());
}

TEST_CASE("audio on demand: a silence closes the device and the next sound opens it again") {
    OnDemand d(0.1);
    PlayParams loop;
    loop.loop = true;
    const VoiceId voice = d.audio.play("a.wav", loop);
    REQUIRE(eventually([&] { return d.backend.opens == 1; }));
    d.audio.stop(voice);
    REQUIRE(eventually([&] { return d.backend.closes == 1; }));
    CHECK(eventually([&] { return !d.audio.has_device(); }));

    REQUIRE(d.audio.play("a.wav", loop) != 0);
    REQUIRE(eventually([&] { return d.backend.opens == 2; }));
    CHECK(eventually([&] { return peak_of_render(d.audio) > 0.05f; }));
}

TEST_CASE("audio on demand: held (Play) it opens without a sound and stays open through silences") {
    OnDemand d(0.05);
    d.audio.hold_device(true);
    REQUIRE(eventually([&] { return d.backend.opens == 1; }));
    std::this_thread::sleep_for(std::chrono::milliseconds(500));  // ten times the silence that closes it
    CHECK(d.backend.closes == 0);
    d.audio.hold_device(false);
    CHECK(eventually([&] { return d.backend.closes == 1; }));
}

TEST_CASE("audio on demand: a device that cannot be opened leaves the null device, and shutdown closes an open one") {
    {
        OnDemand d(60.0);
        d.backend.fail = true;
        AudioTestAccess::set_device_retry(d.audio, 0.0);
        REQUIRE(d.audio.play("a.wav") != 0);
        REQUIRE(eventually([&] { return d.backend.opens == 1 && !d.audio.has_device(); }));
        d.backend.fail = false;  // headphones plugged in: the next sound tries again
        PlayParams loop;
        loop.loop = true;
        CHECK(d.audio.play("a.wav", loop) != 0);
        REQUIRE(eventually([&] { return d.backend.opens == 2; }));
        CHECK(eventually([&] { return peak_of_render(d.audio) > 0.05f; }));
        CHECK(d.audio.has_device());
    }
    OnDemand d(60.0);
    REQUIRE(d.audio.play("a.wav") != 0);
    REQUIRE(eventually([&] { return d.backend.opens == 1; }));
    d.audio.shutdown();
    CHECK(d.backend.closes == 1);
}

TEST_CASE("audio on demand: with no device to open, Play keeps its sounds moving and does not ask at every frame") {
    OnDemand d(60.0);
    d.backend.fail = true;
    World world;
    d.audio.hold_device(true);
    REQUIRE(eventually([&] { return d.backend.opens == 1 && !d.audio.has_device(); }));
    const VoiceId voice = d.audio.play("a.wav");  // too soon to try again
    REQUIRE(voice != 0);
    for (int frame = 0; frame < 60; ++frame) {
        d.audio.hold_device(true);
        d.audio.update(world, 1.0f / 60.0f);
    }
    CHECK(d.audio.is_playing(voice));
    AudioTestAccess::set_device_retry(d.audio, 0.0);
    for (int frame = 0; frame < 90; ++frame) {  // holding it is not a new sound
        d.audio.hold_device(true);
        d.audio.update(world, 1.0f / 60.0f);
    }
    CHECK_FALSE(d.audio.is_playing(voice));  // two seconds long: it ended
    CHECK(d.backend.opens == 1);

    // A new sound tries again, and the null device plays it while the system answers.
    d.backend.hold = true;
    PlayParams loop;
    loop.loop = true;
    const VoiceId next = d.audio.play("a.wav", loop);
    const VoiceId once = d.audio.play("a.wav");
    for (int frame = 0; frame < 150; ++frame) d.audio.update(world, 1.0f / 60.0f);
    CHECK_FALSE(d.audio.is_playing(once));
    d.backend.fail = false;
    d.backend.hold = false;
    REQUIRE(eventually([&] { return d.audio.has_device(); }));
    CHECK(d.backend.opens == 2);  // one try for both sounds
    CHECK(d.audio.is_playing(next));
    CHECK(eventually([&] { return peak_of_render(d.audio) > 0.05f; }));
}

TEST_CASE("audio on demand: a recording asked for before the device opens has the device's rate") {
    OnDemand d(60.0);
    d.backend.rate = 22050;  // not the rate the mixer expects
    d.backend.hold = true;
    d.audio.start_recording();
    d.backend.hold = false;
    // (stats() takes the lock the thread holds while it sets the rate)
    REQUIRE(eventually([&] { return d.audio.stats()["sampleRate"] == 22050; }));
    std::vector<std::int16_t> pcm;
    int rate = 0;
    std::string err;
    REQUIRE(d.audio.stop_recording("", &err, &pcm, &rate));
    CHECK(rate == 22050);
}
