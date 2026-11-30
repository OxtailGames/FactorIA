// fa::VideoDecoder on any bytes (an MPEG-1 video with MP2 audio in an .mpg program stream, through pl_mpeg): opening, seeking
// (its own copy of pl_mpeg's seek, CVE-2026-130833), playing, the picture and the audio must stay inside the file's bytes.
#include <cstddef>
#include <cstdint>
#include <memory>
#include <vector>

#include "fa/core/video.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    auto bytes = std::make_shared<const std::vector<std::uint8_t>>(data, data + size);
    auto opened = fa::VideoDecoder::open(bytes, "fuzz.mpg");
    if (!opened) return 0;
    fa::VideoDecoder& video = *opened.value();
    const fa::VideoInfo& info = video.info();
    if (info.width < 1 || info.height < 1 || !(info.duration >= 0))
        fa::fuzz::fail("VideoDecoder: an unusable size or duration");
    // A picture of a huge size is converted only now and then: the fuzzer's time goes to the demuxer and the decoder.
    const bool cheap_picture = std::size_t(info.width) * std::size_t(info.height) <= (1u << 20);
    std::vector<float> audio;
    for (double t : {0.0, info.duration * 0.5, info.duration, info.duration * 0.25, 0.0}) {
        video.seek(t);
        video.advance(0.25);
        if (cheap_picture) (void)video.picture();
        audio.clear();
        video.take_audio(0.25, audio);
    }
    return 0;
}
