// fa::AviReader on any bytes (RIFF chunks, hdrl stream headers, the idx1 index, OpenDML extension RIFFs, the movi scan, JPEG
// frames, PCM audio) with narrow import limits: sizes and counts a file declares must be checked against the file and the
// limits before anything is allocated, a damaged file is an error or the frames it really holds, and what open() accepted
// reads (frames and audio) without leaving the file's bytes.
#include <cstddef>
#include <cstdint>
#include <vector>

#include "fa/core/avi.h"
#include "fa/core/import_limits.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    // Small pictures and little audio: a few header bytes can declare a 32768-pixel side or minutes of sound, and decoding
    // that is not what this target looks for.
    fa::ImportLimits tight;
    tight.maxImagePixels = std::uint64_t(1) << 16;
    tight.maxImageSide = 1024;
    tight.maxDecompressedBytes = std::uint64_t(1) << 20;
    tight.maxFileBytes = std::uint64_t(1) << 20;
    auto avi = fa::AviReader::open_bytes(std::vector<std::uint8_t>(data, data + size), tight, "fuzz.avi");
    if (!avi) return 0;
    const fa::AviInfo& info = avi->info();
    if (info.width < 1 || info.height < 1 || !(info.fps > 0) || info.frameCount < 1)
        fa::fuzz::fail("AviReader: opened a file with no usable size, rate or frames");
    if (info.frameCount > fa::AviReader::kMaxChunks) fa::fuzz::fail("AviReader: more frames than the cap");
    // The first, the last and a middle frame; each is a picture or an error.
    for (const std::uint64_t i : {std::uint64_t(0), info.frameCount / 2, info.frameCount - 1}) {
        auto frame = avi->read_frame(i);
        if (frame &&
            (frame->width < 1 || frame->rgba.size() != std::size_t(frame->width) * std::size_t(frame->height) * 4))
            fa::fuzz::fail("AviReader: a frame whose pixels do not match its size");
    }
    if (info.hasAudio) {
        auto audio = avi->read_audio();
        if (audio && (audio->channels < 1 || audio->samples.size() % std::size_t(audio->channels) != 0))
            fa::fuzz::fail("AviReader: the audio is not whole sample frames");
    }
    return 0;
}
