// fa::decode_gif on any bytes (LZW, colour tables, disposal methods, interlacing, extensions), with the default import limits
// and a tight set: a canvas or a frame total over the limits must be an error before the pixels are allocated. What decodes is
// written again with encode_gif (both palette modes) and must decode to the same number of frames and the same size.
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
    auto gif = fa::decode_gif(data, size, fa::ImportLimits{}, "fuzz.gif");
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
