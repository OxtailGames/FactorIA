// fa::decode_gif on any bytes (LZW, colour tables, disposal methods, interlacing, extensions) with two sets of narrow import
// limits: a canvas or a frame total over the limits must be an error before the pixels are allocated. What decodes within
// 65536 pixels (all the frames together) is written again with encode_gif (both palette modes) and must decode to the same
// number of frames and the same size.
#include <cstddef>
#include <cstdint>

#include "fa/core/gif.h"
#include "fa/core/import_limits.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    fa::ImportLimits tight;
    tight.maxImagePixels = 4096;
    tight.maxImageSide = 256;
    (void)fa::decode_gif(data, size, tight, "fuzz.gif");
    // Narrow limits again for what is written back: a few bytes can declare a canvas of 11000 x 11000 pixels, and decoding and
    // re-encoding that (a gigabyte, then k-means over it) is not what this target looks for.
    fa::ImportLimits small;
    small.maxImagePixels = std::uint64_t(1) << 16;
    small.maxImageSide = 4096;
    auto gif = fa::decode_gif(data, size, small, "fuzz.gif");
    if (!gif) return 0;
    if (gif->frames.empty() || gif->frames.size() != gif->delaysMs.size())
        fa::fuzz::fail("decode_gif: frames and delays differ in number");
    for (const fa::GifPalette palette : {fa::GifPalette::Global, fa::GifPalette::PerFrame}) {
        fa::GifEncodeOptions options;
        options.palette = palette;
        auto bytes = fa::encode_gif(*gif, options);
        if (!bytes) continue;  // a canvas too big to write is an error, not a crash
        auto again = fa::decode_gif(*bytes);
        if (!again) fa::fuzz::fail("encode_gif wrote a file decode_gif refuses");
        if (again->frames.size() != gif->frames.size() || again->width != gif->width || again->height != gif->height)
            fa::fuzz::fail("encode_gif then decode_gif changed the frame count or the size");
    }
    return 0;
}
