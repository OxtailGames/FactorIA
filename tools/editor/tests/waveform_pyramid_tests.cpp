// The levels of a waveform: exact against the samples at any stretch, and at a price that does not grow with the sound.
#include "doctest.h"

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <vector>

#include "waveform_pyramid.h"

using fa::editor::WaveformPyramid;
using fa::editor::WaveRange;

namespace {

std::vector<float> noise(std::size_t frames, int channels) {
    std::vector<float> out(frames * std::size_t(channels));
    std::uint32_t state = 12345;
    for (float& v : out) {
        state = state * 1103515245u + 12345u;
        v = float(int((state >> 16) % 2001u) - 1000) / 1000.0f;
    }
    return out;
}

// What the pyramid must answer, read one sample at a time.
WaveRange by_hand(const std::vector<float>& s, int channels, std::size_t from, std::size_t to) {
    WaveRange r;
    r.min = 1e30f;
    r.max = -1e30f;
    double sum = 0.0;
    for (std::size_t i = from; i < to; ++i) {
        const float v = channels < 2 ? s[i] : (s[i * 2] + s[i * 2 + 1]) * 0.5f;
        r.min = std::min(r.min, v);
        r.max = std::max(r.max, v);
        sum += double(v) * double(v);
    }
    r.frames = to - from;
    r.power = float(sum / double(r.frames));
    return r;
}

}  // namespace

TEST_CASE("waveform pyramid: any stretch is what the samples say") {
    for (int channels : {1, 2}) {
        const std::size_t frames = 100003;
        const std::vector<float> samples = noise(frames, channels);
        WaveformPyramid p;
        p.build(samples.data(), frames, channels);
        CHECK(p.frames() == frames);
        CHECK(p.levels() >= 4);
        const std::size_t cuts[][2] = {{0, frames},       {0, 1},          {255, 257},       {256, 512},
                                       {1000, 90000},     {99990, frames}, {4096, 4096 * 8}, {frames - 1, frames},
                                       {777, 777 + 5000}, {0, 256 * 64}};
        for (const auto& c : cuts) {
            const WaveRange got = p.range(samples.data(), c[0], c[1]);
            const WaveRange want = by_hand(samples, channels, c[0], c[1]);
            CHECK(got.frames == want.frames);
            CHECK(got.min == want.min);
            CHECK(got.max == want.max);
            CHECK(got.power == doctest::Approx(want.power).epsilon(0.001));
        }
    }
}

TEST_CASE("waveform pyramid: empty stretches and sounds shorter than a block") {
    const std::vector<float> samples = noise(100, 1);
    WaveformPyramid p;
    p.build(samples.data(), 100, 1);
    CHECK(p.levels() == 0);
    CHECK(p.range(samples.data(), 50, 50).frames == 0);
    CHECK(p.range(samples.data(), 200, 300).frames == 0);
    CHECK(p.range(samples.data(), 0, 1000).frames == 100);
    WaveformPyramid none;
    none.build(nullptr, 0, 1);
    CHECK(none.range(nullptr, 0, 10).frames == 0);
}

TEST_CASE("waveform pyramid: an hour costs what its pixels cost") {
    const std::size_t frames = 44100u * 3600u / 20u;  // a twentieth of an hour: the cost per column is what matters
    const std::vector<float> samples(frames, 0.25f);
    WaveformPyramid p;
    p.build(samples.data(), frames, 1);
    CHECK(p.bytes() < frames / 16);  // a fraction of the samples (4 bytes a frame)
    const std::size_t columns = 2000;
    const std::size_t before = p.reads();
    for (std::size_t c = 0; c < columns; ++c) {
        const WaveRange r = p.range(samples.data(), c * frames / columns, (c + 1) * frames / columns);
        CHECK(r.max == 0.25f);
    }
    // At most two partial blocks and a few entries of each level per column.
    CHECK(p.reads() - before < columns * (2 * WaveformPyramid::kBlock + 4 * WaveformPyramid::kFan * 8));
}
