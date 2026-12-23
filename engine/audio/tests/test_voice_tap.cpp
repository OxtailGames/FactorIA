// The voice tap (Audio::set_voice_tap / read_voice_tap, docs/sound/SOUND_MIXER.md, "The audio callback"): the mixer copies the
// samples of a tapped voice into a ring that the game thread reads (the live lip sync). The ring itself is tested on its own,
// with a writer and a reader thread too, and through the mixer driven as a device would (AudioTestAccess::render).
#include <doctest.h>

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <thread>
#include <vector>

#include "../src/audio_rings.h"
#include "../src/audio_testing.h"
#include "alloc_counter.h"
#include "audio_test_helpers.h"
#include "fa/audio/audio.h"

using namespace fa;
using namespace audio_test;
using audio_detail::kVoiceTapFrames;
using audio_detail::VoiceTap;

namespace {

constexpr int kBlock = 512;

// `frames` samples of a counter, as the mixer writes one block: begin, put each, end.
void write_counted(VoiceTap& tap, std::uint32_t& next, std::size_t frames) {
    tap.begin(frames);
    for (std::size_t i = 0; i < frames; ++i) tap.put(i, float(next++ & 0xFFFFFu));
    tap.end(frames);
}

bool consecutive(const std::vector<float>& v, std::size_t n) {
    for (std::size_t i = 1; i < n; ++i)
        if (std::uint32_t(v[i]) != ((std::uint32_t(v[i - 1]) + 1) & 0xFFFFFu)) return false;
    return true;
}

PlayParams looped(float volume) {
    PlayParams p;
    p.loop = true;
    p.volume = volume;
    return p;
}

float peak_of(const std::vector<float>& v, std::size_t n) {
    float p = 0.0f;
    for (std::size_t i = 0; i < n; ++i) p = std::max(p, std::fabs(v[i]));
    return p;
}

void render(Audio& audio, int blocks) {
    std::vector<float> buf(std::size_t(kBlock) * 2);
    for (int i = 0; i < blocks; ++i) AudioTestAccess::render(audio, buf.data(), kBlock, 2);
}

}  // namespace

TEST_CASE("voice tap ring: the reader gets the newest samples, oldest first, across the wrap of the ring") {
    auto tap = std::make_unique<VoiceTap>();
    std::vector<float> out(kVoiceTapFrames);
    CHECK(tap->read(1, out.data(), 64) == 0);  // nobody owns it yet
    tap->attach(1);
    CHECK(tap->read(1, out.data(), 64) == 0);  // owned, nothing written

    std::uint32_t next = 0;
    write_counted(*tap, next, 300);
    REQUIRE(tap->read(1, out.data(), 2048) == 300);  // fewer written than asked: what there is
    CHECK(out[0] == 0.0f);
    CHECK(out[299] == 299.0f);

    // The writer laps the ring a few times between two reads (a reader slower than the writer): the newest samples only.
    while (next < 3 * kVoiceTapFrames + 123) write_counted(*tap, next, 700);
    REQUIRE(tap->read(1, out.data(), 2048) == 2048);
    CHECK(out[2047] == float(next - 1));
    CHECK(consecutive(out, 2048));
    REQUIRE(tap->read(1, out.data(), kVoiceTapFrames + 10) == kVoiceTapFrames);  // never more than the ring keeps
    CHECK(out[0] == float(next - kVoiceTapFrames));
    CHECK(consecutive(out, kVoiceTapFrames));

    // A reader faster than the writer reads the same newest samples again until a block arrives.
    REQUIRE(tap->read(1, out.data(), 16) == 16);
    CHECK(out[15] == float(next - 1));
    REQUIRE(tap->read(1, out.data(), 16) == 16);
    CHECK(out[15] == float(next - 1));
    write_counted(*tap, next, 5);
    REQUIRE(tap->read(1, out.data(), 16) == 16);
    CHECK(out[15] == float(next - 1));

    // A block the voice leaves silent (begin and end with no put) reads as zeros.
    tap->begin(4);
    tap->end(4);
    REQUIRE(tap->read(1, out.data(), 6) == 6);
    CHECK(out[0] == float(next - 2));
    CHECK(out[1] == float(next - 1));
    for (int i = 2; i < 6; ++i) CHECK(out[std::size_t(i)] == 0.0f);
}

TEST_CASE(
    "voice tap ring: a new owner hides every sample of the one before, and a copy the writer overwrote is refused") {
    auto tap = std::make_unique<VoiceTap>();
    std::vector<float> out(kVoiceTapFrames);
    std::uint32_t next = 0;
    tap->attach(7);
    write_counted(*tap, next, 4000);
    CHECK(tap->read(8, out.data(), 64) == 0);  // another generation asks: nothing
    REQUIRE(tap->read(7, out.data(), 64) == 64);

    tap->attach(8);                            // the slot goes to another voice
    CHECK(tap->read(7, out.data(), 64) == 0);  // the old owner reads nothing any more
    CHECK(tap->read(8, out.data(), 64) == 0);  // the new one nothing until its first block
    next = 100000;
    write_counted(*tap, next, 32);
    REQUIRE(tap->read(8, out.data(), 2048) == 32);  // only its own samples, none of the voice before
    CHECK(out[0] == 100000.0f);
    CHECK(out[31] == 100031.0f);

    // A block in progress (begin without end) is about to overwrite the oldest samples kept: a reader that copies them gets
    // nothing rather than a mix of two blocks, and one that copies only newer samples is not disturbed.
    while (next < 100000 + 2 * kVoiceTapFrames) write_counted(*tap, next, 512);
    tap->begin(100);
    CHECK(tap->read(8, out.data(), kVoiceTapFrames) == 0);
    REQUIRE(tap->read(8, out.data(), 2048) == 2048);
    CHECK(out[2047] == float(next - 1));
    tap->end(100);
}

TEST_CASE("voice tap ring: a writer and a reader thread; every copy the reader accepts is whole and in order") {
    auto tap = std::make_unique<VoiceTap>();
    tap->attach(3);
    constexpr int kBlocks = 6000;  // about 1.5 million samples: the ring wraps ~190 times
    std::atomic<bool> readerUp{false}, done{false};
    std::atomic<int> accepted{0}, torn{0};
    std::thread reader([&] {
        std::vector<float> out(2048);
        readerUp.store(true, std::memory_order_release);
        while (!done.load(std::memory_order_acquire)) {
            const std::size_t k = tap->read(3, out.data(), out.size());
            if (k == 0) continue;
            if (consecutive(out, k))
                accepted.fetch_add(1, std::memory_order_relaxed);
            else
                torn.fetch_add(1, std::memory_order_relaxed);
        }
    });
    while (!readerUp.load(std::memory_order_acquire)) std::this_thread::yield();
    std::uint32_t next = 0;
    for (int b = 0; b < kBlocks; ++b) write_counted(*tap, next, 256);
    // The blocks above take a few milliseconds: on a loaded machine the reader may not have run at all meanwhile. Keep
    // writing, leaving it the core, until it has a copy.
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(30);
    while (accepted.load() == 0 && std::chrono::steady_clock::now() < deadline) {
        write_counted(*tap, next, 256);
        std::this_thread::yield();
    }
    done.store(true, std::memory_order_release);
    reader.join();

    CHECK(torn.load() == 0);
    CHECK(accepted.load() > 0);  // a reader that never got a copy would prove nothing
    std::vector<float> out(2048);
    REQUIRE(tap->read(3, out.data(), out.size()) == 2048);  // with the writer stopped a read always succeeds
    CHECK(consecutive(out, 2048));
    CHECK(out[2047] == float((next - 1) & 0xFFFFFu));
    MESSAGE("copies accepted while writing: " << accepted.load());
}

TEST_CASE(
    "voice tap: a tapped voice hands the game its samples after its volume and before its bus, about one block late") {
    Fixture fx;
    AudioTestAccess::use_manual_device(fx.audio, 48000);
    const VoiceId v = fx.audio.play("sounds/sine.wav", looped(0.5f));  // a 440 Hz sine at 0.5
    REQUIRE(v != 0);
    std::vector<float> out(Audio::kMaxVoiceTapRead + 100);
    int rate = 0;
    CHECK(fx.audio.read_voice_tap(v, out.data(), 2048, rate) == 0);  // not tapped
    REQUIRE(fx.audio.set_voice_tap(v, true));
    CHECK(fx.audio.set_voice_tap(v, true));                          // already tapped
    CHECK(fx.audio.read_voice_tap(v, out.data(), 2048, rate) == 0);  // nothing mixed since
    CHECK(rate == 48000);

    render(fx.audio, 1);
    CHECK(fx.audio.read_voice_tap(v, out.data(), 2048, rate) == std::size_t(kBlock));
    render(fx.audio, 6);
    REQUIRE(fx.audio.read_voice_tap(v, out.data(), out.size(), rate) == Audio::kMaxVoiceTapRead);  // capped
    CHECK(peak_of(out, 2048) == doctest::Approx(0.25).epsilon(0.08));
    int crossings = 0;
    for (std::size_t i = 1; i < 2048; ++i)
        if ((out[i] > 0.0f) != (out[i - 1] > 0.0f)) ++crossings;
    CHECK(crossings >= 34);  // 440 Hz over 2048 samples at 48 kHz: ~37.5 zero crossings
    CHECK(crossings <= 41);

    // The bus and the master do not reach the tap: a quiet mix still hears the voice.
    fx.audio.set_bus_volume("sfx", 0.1f);
    fx.audio.set_master_volume(0.2f);
    render(fx.audio, 8);
    REQUIRE(fx.audio.read_voice_tap(v, out.data(), 2048, rate) == 2048);
    CHECK(peak_of(out, 2048) == doctest::Approx(0.25).epsilon(0.08));

    // The voice's own volume does.
    fx.audio.set_voice_volume(v, 0.1f);
    render(fx.audio, 8);
    REQUIRE(fx.audio.read_voice_tap(v, out.data(), 2048, rate) == 2048);
    CHECK(peak_of(out, 2048) == doctest::Approx(0.05).epsilon(0.1));

    // Untapped: nothing more, and false from the call (it never reports a tap that is on).
    CHECK_FALSE(fx.audio.set_voice_tap(v, false));
    CHECK(fx.audio.read_voice_tap(v, out.data(), 2048, rate) == 0);
    CHECK(fx.audio.read_voice_tap(v + 1000, out.data(), 2048, rate) == 0);  // no such voice
    CHECK(fx.audio.read_voice_tap(0, out.data(), 2048, rate) == 0);
}

TEST_CASE("voice tap: the count of mixed samples moves only when the mixer runs, so a reader can tell old samples") {
    Fixture fx;
    AudioTestAccess::use_manual_device(fx.audio, 48000);
    const VoiceId v = fx.audio.play("sounds/sine.wav", looped(0.5f));
    REQUIRE(v != 0);
    REQUIRE(fx.audio.set_voice_tap(v, true));
    std::vector<float> out(512);
    int rate = 0;
    std::uint64_t mixed = 99;
    CHECK(fx.audio.read_voice_tap(v, out.data(), out.size(), rate, &mixed) == 0);  // nothing mixed yet
    CHECK(mixed == 99);                                                            // untouched when nothing is returned
    render(fx.audio, 1);
    REQUIRE(fx.audio.read_voice_tap(v, out.data(), out.size(), rate, &mixed) == out.size());
    CHECK(mixed == std::uint64_t(kBlock));
    render(fx.audio, 2);
    REQUIRE(fx.audio.read_voice_tap(v, out.data(), out.size(), rate, &mixed) == out.size());
    CHECK(mixed == std::uint64_t(3 * kBlock));
    // The mixer stops (a paused audio, a stuck callback): the same samples come back and the count stands still.
    fx.audio.set_paused(true);
    render(fx.audio, 4);
    std::uint64_t again = 0;
    REQUIRE(fx.audio.read_voice_tap(v, out.data(), out.size(), rate, &again) == out.size());
    CHECK(again == mixed);
}

TEST_CASE(
    "voice tap: the mixer allocates nothing for its taps, and a voice that ends or is stopped gives its tap back") {
    Fixture fx;
    write_sine_wav(fx.dir / "sounds/short.wav", 0.05);
    REQUIRE(fx.audio.load("sounds/short.wav"));
    AudioTestAccess::use_manual_device(fx.audio, 48000);

    // Every slot taken: the next voice is refused until one comes free.
    std::vector<VoiceId> voices;
    for (std::size_t i = 0; i < Audio::kMaxVoiceTaps; ++i) {
        voices.push_back(fx.audio.play("sounds/sine.wav", looped(0.1f)));
        REQUIRE(fx.audio.set_voice_tap(voices.back(), true));
    }
    const VoiceId extra = fx.audio.play("sounds/sine.wav", looped(0.1f));
    REQUIRE(extra != 0);
    CHECK_FALSE(fx.audio.set_voice_tap(extra, true));

    std::vector<float> buf(std::size_t(kBlock) * 2);
    AudioTestAccess::render(fx.audio, buf.data(), kBlock, 2);  // the first block takes every tap
    std::size_t allocs = 0;
    {
        AllocCounter::Scope scope;
        for (int i = 0; i < 8; ++i) AudioTestAccess::render(fx.audio, buf.data(), kBlock, 2);
        allocs = scope.count();
    }
    if (AllocCounter::available) CHECK_MESSAGE(allocs == 0, "the device callback allocated " << allocs << " times");

    std::vector<float> out(2048);
    int rate = 0;
    for (VoiceId v : voices) CHECK(fx.audio.read_voice_tap(v, out.data(), 2048, rate) == 2048);

    // stop() gives the tap back at once; the slot goes to the voice that waited, which starts with nothing of the old one.
    fx.audio.stop(voices[3]);
    CHECK(fx.audio.read_voice_tap(voices[3], out.data(), 2048, rate) == 0);
    CHECK_FALSE(fx.audio.set_voice_tap(voices[3], true));  // a stopped voice cannot be tapped
    REQUIRE(fx.audio.set_voice_tap(extra, true));
    CHECK(fx.audio.read_voice_tap(extra, out.data(), 2048, rate) == 0);
    render(fx.audio, 1);
    CHECK(fx.audio.read_voice_tap(extra, out.data(), 2048, rate) == std::size_t(kBlock));

    // A voice whose clip ends gives its tap back when the game hears of the end.
    fx.audio.stop(voices[0]);
    PlayParams once;
    once.volume = 0.5f;
    const VoiceId shortVoice = fx.audio.play("sounds/short.wav", once);
    REQUIRE(fx.audio.set_voice_tap(shortVoice, true));
    render(fx.audio, 2);
    CHECK(fx.audio.read_voice_tap(shortVoice, out.data(), 512, rate) == 512);
    render(fx.audio, 10);  // 0.05 s is under 5 blocks
    AudioTestAccess::pump(fx.audio);
    CHECK_FALSE(fx.audio.is_playing(shortVoice));
    CHECK(fx.audio.read_voice_tap(shortVoice, out.data(), 512, rate) == 0);
    const VoiceId again = fx.audio.play("sounds/sine.wav", looped(0.1f));
    CHECK(fx.audio.set_voice_tap(again, true));  // its slot is free again
}

TEST_CASE("voice tap: the null device fills the tap as it advances, and an audio that is off answers 0 at once") {
    {
        Fixture fx;  // init(false): the null device, mixed by advance_null_device
        const VoiceId v = fx.audio.play("sounds/sine.wav", looped(1.0f));
        REQUIRE(fx.audio.set_voice_tap(v, true));
        fx.run(0.1);
        std::vector<float> out(1024);
        int rate = 0;
        CHECK(fx.audio.read_voice_tap(v, out.data(), out.size(), rate) == out.size());
        CHECK(rate > 0);
        CHECK(peak_of(out, out.size()) > 0.4f);
    }
    Audio off;  // never initialised
    std::vector<float> out(64);
    int rate = -1;
    CHECK_FALSE(off.set_voice_tap(1, true));
    CHECK(off.read_voice_tap(1, out.data(), out.size(), rate) == 0);
    CHECK_FALSE(off.set_voice_tap(1, false));
}
