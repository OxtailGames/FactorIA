// The spectrogram of part of a sound is the whole one's when the part is the whole.
#include "doctest.h"

#include <cmath>
#include <cstddef>
#include <vector>

#include "fa/tooling/audio_view.h"

TEST_CASE("spectrogram range: the whole sound reads as audio_spectrogram, a part is its own picture") {
    fa::DecodedAudio audio;
    audio.rate = 44100;
    audio.channels = 2;
    for (std::size_t i = 0; i < 44100; ++i) {
        const float v = i < 22050 ? 0.0f : 0.5f * std::sin(float(i) * 0.3f);
        audio.samples.push_back(v);
        audio.samples.push_back(v);
    }
    const fa::AudioSpectrogram whole = fa::audio_spectrogram(audio, 64, 32);
    const fa::AudioSpectrogram same =
        fa::audio_spectrogram_range(audio.samples.data(), 44100, 2, 44100, 0.0, 44100.0, 64, 32);
    REQUIRE(same.db.size() == whole.db.size());
    CHECK(same.db == whole.db);
    const fa::AudioSpectrogram silent =
        fa::audio_spectrogram_range(audio.samples.data(), 44100, 2, 44100, 0.0, 10000.0, 16, 32);
    CHECK(silent.maxDb <= -199.0f);
    const fa::AudioSpectrogram tone =
        fa::audio_spectrogram_range(audio.samples.data(), 44100, 2, 44100, 30000.0, 40000.0, 16, 32);
    CHECK(tone.maxDb > -10.0f);
}
