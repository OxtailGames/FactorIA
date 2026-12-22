#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/video.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

// engine/core/tests/data/colors.mpg: 64x64, 25 fps, 1.2 s of MPEG-1 video (red 0 - 0.4 s, green 0.4 - 0.8 s, blue
// 0.8 - 1.2 s; the top 8 rows are noise, which makes the stream big enough to be cut into several packets, as a real
// video is, so seeking has something to find) and 1.2 s of a 440 Hz mono MP2 tone at 44100 Hz (amplitude 0.125). Made with
//   ffmpeg -f lavfi -i color=c=red:s=64x64:r=25:d=0.4 (green, blue the same) -f lavfi -i sine=frequency=440:sample_rate=44100:duration=1.2
//          -filter_complex "[0:v][1:v][2:v]concat=n=3:v=1:a=0,format=yuv420p,split[a][b];[b]crop=64:8:0:0,noise=alls=90:allf=t+u:all_seed=7[n];[a][n]overlay=0:0[v]"
//          -map "[v]" -map 3:a -c:v mpeg1video -q:v 2 -g 5 -bf 0 -c:a mp2 -b:a 64k -ac 1 -f mpeg colors.mpg
std::shared_ptr<const std::vector<std::uint8_t>> fixture_bytes() {
    std::ifstream in(FA_VIDEO_FIXTURE, std::ios::binary);
    REQUIRE_MESSAGE(in.good(), "missing fixture " FA_VIDEO_FIXTURE);
    return std::make_shared<const std::vector<std::uint8_t>>((std::istreambuf_iterator<char>(in)),
                                                             std::istreambuf_iterator<char>());
}

std::unique_ptr<VideoDecoder> open_fixture() {
    auto r = VideoDecoder::open(fixture_bytes(), "colors.mpg");
    if (!r.ok()) FAIL(r.error().to_string());
    return std::move(r.value());
}

// The middle pixel as 0xRRGGBB, each channel rounded to the nearest 32 (MPEG-1 is lossy, a solid colour is off by a few).
struct Rgb {
    int r, g, b;
};
Rgb centre(const VideoDecoder& v) {
    const std::uint8_t* p = v.picture() + (std::size_t(v.info().height / 2) * v.info().width + v.info().width / 2) * 4;
    CHECK(p[3] == 255);
    return {p[0], p[1], p[2]};
}
bool is_red(Rgb c) { return c.r > 200 && c.g < 60 && c.b < 60; }
bool is_green(Rgb c) { return c.g > 100 && c.r < 60 && c.b < 60; }
bool is_blue(Rgb c) { return c.b > 200 && c.r < 60 && c.g < 60; }

// The last PTS (90 kHz ticks) a video packet (stream 0xE0) of `f` carries, 0 when there is none.
std::uint64_t last_video_pts(const std::vector<std::uint8_t>& f) {
    std::uint64_t ticks = 0;
    for (std::size_t i = 0; i + 16 < f.size(); ++i) {
        if (f[i] != 0 || f[i + 1] != 0 || f[i + 2] != 1 || f[i + 3] != 0xE0) continue;
        std::size_t j = i + 6;
        while (j < f.size() && f[j] == 0xFF) ++j;          // stuffing
        if (j + 7 < f.size() && (f[j] >> 6) == 1) j += 2;  // P-STD
        if (j + 5 < f.size() && ((f[j] >> 4) == 2 || (f[j] >> 4) == 3))
            ticks = (std::uint64_t((f[j] >> 1) & 7) << 30) | (std::uint64_t(((f[j + 1] << 8) | f[j + 2]) >> 1) << 15) |
                    std::uint64_t(((f[j + 3] << 8) | f[j + 4]) >> 1);
    }
    return ticks;
}

// A PES packet of stream 0xE0 with a PTS and `payload` zero bytes (the length field covers the 5 bytes of the PTS and them).
void append_packet(std::vector<std::uint8_t>& f, std::uint64_t ticks, std::size_t payload) {
    const std::size_t length = 5 + payload;
    const std::uint8_t pts[] = {std::uint8_t(0x21 | ((ticks >> 30) & 7) << 1), std::uint8_t((ticks >> 22) & 0xff),
                                std::uint8_t(((ticks >> 15) & 0x7f) << 1 | 1), std::uint8_t((ticks >> 7) & 0xff),
                                std::uint8_t((ticks & 0x7f) << 1 | 1)};
    const std::uint8_t head[] = {0x00, 0x00, 0x01, 0xE0, std::uint8_t(length >> 8), std::uint8_t(length & 0xff)};
    f.insert(f.end(), std::begin(head), std::end(head));
    f.insert(f.end(), std::begin(pts), std::end(pts));
    f.insert(f.end(), payload, std::uint8_t(0));
}

// The fixture followed by two video packets: the first has an empty payload (its length field only covers the 5 bytes of its
// PTS), the PTS of the last real packet; the second is later by half a second, has 10 zero bytes and is followed by 24 more
// (so the first is found by the scan, which needs 16 bytes after a start code, and the seek can reach its time). CVE-2026-130833:
// pl_mpeg's seek looked for an intra picture in `length - 6` bytes, which wraps for a payload shorter than 6, and read from
// the first packet to the end of the file and past it (the tail has no 00 00 01 00 to stop it).
std::shared_ptr<const std::vector<std::uint8_t>> hostile_bytes() {
    std::vector<std::uint8_t> f = *fixture_bytes();
    const std::uint64_t last = last_video_pts(f);
    REQUIRE(last > 0);
    append_packet(f, last, 0);
    append_packet(f, last + 45000, 10);
    f.insert(f.end(), 24, std::uint8_t(0));
    return std::make_shared<const std::vector<std::uint8_t>>(std::move(f));
}

}  // namespace

TEST_CASE("video: the file header gives the size, rate, length and audio") {
    auto v = open_fixture();
    const VideoInfo& i = v->info();
    CHECK(i.width == 64);
    CHECK(i.height == 64);
    CHECK(i.fps == doctest::Approx(25.0));
    CHECK(i.duration == doctest::Approx(1.2).epsilon(0.05));
    CHECK(i.hasAudio);
    CHECK(i.sampleRate == 44100);
    CHECK(v->time() == 0);
    CHECK_FALSE(v->ended());
    CHECK(is_red(centre(*v)));  // the first picture is there before any advance
}

TEST_CASE("video: advancing by the clock shows the colour that covers the time") {
    auto v = open_fixture();
    v->advance(0.2);
    CHECK(v->time() == doctest::Approx(0.2));
    CHECK(is_red(centre(*v)));
    v->advance(0.4);  // 0.6 s
    CHECK(is_green(centre(*v)));
    v->advance(0.4);  // 1.0 s
    CHECK(is_blue(centre(*v)));
    CHECK_FALSE(v->ended());
    v->advance(0.5);  // past the end
    CHECK(v->ended());
    CHECK(v->time() == doctest::Approx(v->info().duration));
    CHECK(is_blue(centre(*v)));  // the last picture stays
}

TEST_CASE("video: the same step sequence gives the same pictures and samples") {
    auto a = open_fixture();
    auto b = open_fixture();
    std::vector<float> sa, sb;
    for (int i = 0; i < 30; ++i) {
        a->advance(1.0 / 60.0);
        b->advance(1.0 / 60.0);
        a->take_audio(0.05, sa);
        b->take_audio(0.05, sb);
        REQUIRE(std::memcmp(a->picture(), b->picture(), 64 * 64 * 4) == 0);
    }
    CHECK(sa == sb);
    CHECK(sa.size() > 0);
}

TEST_CASE("video: seek shows the picture that covers the time and restarts the audio") {
    auto v = open_fixture();
    const auto epoch = v->audio_epoch();
    CHECK(v->seek(0.9));
    CHECK(v->time() == doctest::Approx(0.9));
    CHECK(is_blue(centre(*v)));
    CHECK(v->audio_epoch() != epoch);
    CHECK(v->seek(0.5));
    CHECK(is_green(centre(*v)));
    CHECK(v->seek(0.0));
    CHECK(is_red(centre(*v)));
    CHECK(v->seek(99.0));  // clamped to the end
    CHECK(v->ended());
    CHECK(v->seek(0.1));  // seeking back un-ends it
    CHECK_FALSE(v->ended());
    v->advance(0.5);
    CHECK(is_green(centre(*v)));
}

TEST_CASE("video: a seek to the last pictures lands there, wherever the decoder was") {
    // engine/core/tests/data/long_gop.mpg: 64x64, 25 fps, 2 s of red (the top 16 rows noise, so it has many packets)
    // with one intra picture only, and a 440 Hz MP2 tone. Made with
    //   ffmpeg -f lavfi -i "color=c=red:s=64x64:r=25:d=2,format=yuv420p" -f lavfi -i sine=frequency=440:sample_rate=44100:duration=2
    //          -filter_complex "[0:v]split[a][b];[b]crop=64:16:0:0,noise=alls=90:allf=t+u:all_seed=7[n];[a][n]overlay=0:0[v]"
    //          -map "[v]" -map 1:a -c:v mpeg1video -q:v 2 -g 1000 -bf 0 -c:a mp2 -b:a 64k -ac 1 -f mpeg long_gop.mpg
    // With no intra picture near the end, the seek widens its scan and reaches the end of the file twice at the same
    // time stamp, a byte rate over no time: it must still land on the last pictures (it scans again from the start of
    // the file, as pl_mpeg's does). Before that fix every seek here failed.
    std::ifstream in(FA_VIDEO_LONG_GOP_FIXTURE, std::ios::binary);
    REQUIRE_MESSAGE(in.good(), "missing fixture " FA_VIDEO_LONG_GOP_FIXTURE);
    auto bytes = std::make_shared<const std::vector<std::uint8_t>>((std::istreambuf_iterator<char>(in)),
                                                                   std::istreambuf_iterator<char>());
    auto open_long = [&] {
        auto r = VideoDecoder::open(bytes, "long_gop.mpg");
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
        return std::move(r.value());
    };
    const double dur = open_long()->info().duration;
    CHECK(dur == doctest::Approx(2.0).epsilon(0.05));
    for (double from : {0.0, 0.3, 0.6, 1.0, 1.5}) {
        for (double back : {0.01, 0.05, 0.1, 0.2, 0.5}) {
            CAPTURE(from);
            CAPTURE(back);
            auto v = open_long();
            if (from > 0) v->advance(from);
            CHECK(v->seek(dur - back));
            CHECK(v->time() == doctest::Approx(dur - back));
            CHECK(is_red(centre(*v)));
        }
    }
}

TEST_CASE("video: the audio follows the video position, one second of it is one second of samples") {
    auto v = open_fixture();
    std::vector<float> out;
    v->take_audio(0.0, out);
    CHECK(out.empty());                                    // nothing is released before the position
    for (int i = 0; i < 60; ++i) v->advance(1.0 / 120.0);  // 0.5 s
    const std::size_t frames = v->take_audio(0.0, out);
    CHECK(out.size() == 2 * frames);  // interleaved stereo
    CHECK(frames == doctest::Approx(0.5 * 44100).epsilon(0.02));
    // The tone is a 440 Hz sine: it swings between about -1 and 1 and both channels carry it (mono is duplicated).
    float peak = 0;
    for (std::size_t i = 0; i < frames; ++i) {
        CHECK(out[2 * i] == doctest::Approx(out[2 * i + 1]));
        peak = std::max(peak, std::fabs(out[2 * i]));
    }
    CHECK(peak > 0.1f);
    // Asking again with a lead releases that much more.
    const std::size_t more = v->take_audio(0.1, out);
    CHECK(more == doctest::Approx(0.1 * 44100).epsilon(0.02));
}

TEST_CASE("video: the audio of a whole play is as long as the video") {
    auto v = open_fixture();
    std::vector<float> out;
    std::size_t frames = 0;
    for (int i = 0; i < 240 && !v->ended(); ++i) {
        v->advance(1.0 / 120.0);
        frames += v->take_audio(0.05, out);
    }
    CHECK(v->ended());
    frames += v->take_audio(1.0, out);
    CHECK(double(frames) / 44100.0 == doctest::Approx(v->info().duration).epsilon(0.1));
}

TEST_CASE("video: a loop wraps to the first picture and keeps the audio in step") {
    auto v = open_fixture();
    v->set_loop(true);
    const double dur = v->info().duration;
    v->advance(dur + 0.2);  // once round and 0.2 s into the second pass
    CHECK_FALSE(v->ended());
    CHECK(v->loops() == 1);
    CHECK(v->time() == doctest::Approx(0.2));
    CHECK(is_red(centre(*v)));
    v->advance(dur * 3 + 0.01);  // several wraps in one step
    CHECK(v->loops() == 4);
    CHECK_FALSE(v->ended());
    // The audio timeline is exactly as long as the time played, however often the file was wrapped.
    auto w = open_fixture();
    w->set_loop(true);
    std::vector<float> out;
    std::size_t frames = 0;
    const int steps = 600;  // 5 s at 120 Hz
    for (int i = 0; i < steps; ++i) {
        w->advance(1.0 / 120.0);
        frames += w->take_audio(0.0, out);
    }
    CHECK(w->loops() >= 3);
    CHECK(double(frames) / 44100.0 == doctest::Approx(5.0).epsilon(0.01));
}

TEST_CASE("video: not-a-video bytes are refused with a teaching error") {
    auto junk = std::make_shared<const std::vector<std::uint8_t>>(std::vector<std::uint8_t>(4096, 0x41));
    auto r = VideoDecoder::open(junk, "intro.mp4");
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("intro.mp4") != std::string::npos);
    CHECK(r.error().hint.find("factoria setup ffmpeg") != std::string::npos);

    auto empty = VideoDecoder::open(std::make_shared<const std::vector<std::uint8_t>>(), "none.mpg");
    CHECK_FALSE(empty.ok());

    // A cut-off file is either refused or plays what is there; it must not crash.
    auto bytes = fixture_bytes();
    auto cut = std::make_shared<const std::vector<std::uint8_t>>(bytes->begin(), bytes->begin() + bytes->size() / 3);
    auto c = VideoDecoder::open(cut, "cut.mpg");
    if (c.ok()) {
        c.value()->advance(2.0);
        c.value()->picture();
    }
}

TEST_CASE("video: a packet with a payload shorter than 6 bytes does not make a seek read outside the file") {
    auto clean = open_fixture();
    auto r = VideoDecoder::open(hostile_bytes(), "hostile.mpg");
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    auto& hostile = *r.value();
    CHECK(hostile.info().duration == doctest::Approx(clean->info().duration));
    const std::size_t bytes = std::size_t(clean->info().width) * clean->info().height * 4;
    // Every position, the end included (a seek is aimed under the time it is given, so the packet is in range for several).
    // pl_mpeg's search starts from where the last one ended, which the extra packets change: a seek aimed at the last
    // 0.09 s of the file (where the added packets are) ends in another intra picture or in none, so it fails where the
    // fixture's does not. The count is what the fixed seek gives (deterministic: the same bytes, the same arithmetic): 112
    // seeks (0.00 .. 1.11 s) show the same picture as the fixture and the other 9 (1.12 .. 1.20 s) report no picture.
    // A regression of the fix that fails an earlier seek, or hides a wrong picture, changes this.
    constexpr int kFirstFailing = 112;
    int shown = 0;
    for (int i = 0; i <= 120; ++i) {
        const double t = i * 0.01;
        CAPTURE(t);
        const bool a = clean->seek(t), b = hostile.seek(t);
        CHECK(a);
        CHECK(b == (i < kFirstFailing));
        if (!b) continue;
        ++shown;
        CHECK(std::memcmp(hostile.picture(), clean->picture(), bytes) == 0);
    }
    CHECK(shown == kFirstFailing);
    hostile.advance(2.0);
    CHECK(hostile.ended());
}

TEST_CASE("video: seeking in a very short file stays inside it") {
    // The first bytes of a video: whatever opens, seeking and playing it must not leave them (pl_mpeg jumped to
    // `size - 256`, which is before the start for a file shorter than that). The fixture's first picture ends after about
    // 4 KB, so up to 4000 bytes the file is refused; from 5000 it opens, with the length of what is there.
    auto bytes = fixture_bytes();
    for (std::size_t n : {16u, 100u, 200u, 255u, 256u, 300u, 1200u, 3000u, 4000u, 5000u, 6000u, 8000u, 30000u}) {
        CAPTURE(n);
        auto cut =
            std::make_shared<const std::vector<std::uint8_t>>(bytes->begin(), bytes->begin() + std::ptrdiff_t(n));
        auto c = VideoDecoder::open(cut, "cut.mpg");
        if (n <= 4000) {
            CHECK_FALSE(c.ok());
            continue;
        }
        REQUIRE_MESSAGE(c.ok(), (c.ok() ? "" : c.error().to_string()));
        VideoDecoder& v = *c.value();
        const double dur = v.info().duration;
        CHECK(dur > 0);
        CHECK(dur <= 1.2 + 1e-9);
        CHECK(v.seek(0.3));  // clamped to the file: a short one has no 0.3 s
        CHECK(v.time() <= dur + 1e-9);
        REQUIRE(v.picture() != nullptr);
        v.advance(1.0);
        CHECK(v.ended());
        CHECK(v.time() <= dur + 1e-9);
        CHECK(v.picture() != nullptr);
        CHECK(v.seek(0.0));
        CHECK(v.time() == 0);
        CHECK_FALSE(v.ended());
        CHECK(v.picture() != nullptr);
    }
}

TEST_CASE("video: an MP2 header with bitrate field 0 is skipped, not looked up outside the bitrate table") {
    // The weekly fuzz run's finding: colors.mpg with the bitrate field of its first MP2 header set to 0 ("free format"),
    // which pl_mpeg looked up at index -1.
    std::ifstream in(std::filesystem::path(FA_REPO_ROOT) / "tools/fuzz/corpus/video/mp2_bitrate_zero.mpg",
                     std::ios::binary);
    REQUIRE(in.good());
    auto r = VideoDecoder::open(std::make_shared<const std::vector<std::uint8_t>>(std::istreambuf_iterator<char>(in),
                                                                                  std::istreambuf_iterator<char>()),
                                "mp2_bitrate_zero.mpg");
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().message));
    auto& video = *r.value();
    CHECK(video.info().hasAudio);  // the next header is a good one
    for (int i = 0; i < 80 && !video.ended(); ++i) video.advance(1.0 / 60.0);
    CHECK(video.picture() != nullptr);
}

TEST_CASE("video: a picture size over the project's import limits is refused before the picture buffer exists") {
    ImportLimits limits;
    limits.maxImageSide = 32;  // the fixture is 64 x 64
    auto r = VideoDecoder::open(fixture_bytes(), "colors.mpg", limits);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("colors.mpg") != std::string::npos);
    CHECK(r.error().message.find("64 x 64 pixels") != std::string::npos);
    CHECK(r.error().message.find("maxImageSide = 32") != std::string::npos);
    CHECK(r.error().hint.find("importLimits.maxImageSide") != std::string::npos);
    limits.maxImageSide = 64;
    limits.maxImagePixels = 4095;  // 64 x 64 = 4096
    r = VideoDecoder::open(fixture_bytes(), "colors.mpg", limits);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("maxImagePixels = 4095") != std::string::npos);
    limits.maxImagePixels = 4096;
    CHECK(VideoDecoder::open(fixture_bytes(), "colors.mpg", limits).ok());
}

#ifndef FA_FEATURES_FIXED
TEST_CASE("video: the playable profile has no decoder and says so") {
    REQUIRE(set_player_features(FeatureSet::playable()));
    auto r = VideoDecoder::open(fixture_bytes(), "colors.mpg");
    REQUIRE(set_player_features(FeatureSet::full()));
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("not in this player") != std::string::npos);
    CHECK(VideoDecoder::open(fixture_bytes(), "colors.mpg").ok());
}
#endif
