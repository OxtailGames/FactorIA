// GIF (87a / 89a) reader and writer: animated pictures as lists of full-canvas RGBA frames. Our own LZW coder, no library.
//
// decode_gif composes the frames the way a browser does (disposal methods, local and global colour tables, a transparent
// index, interlacing), so every frame of the result is the whole canvas as it looks while that frame shows. encode_gif goes
// the other way: it keeps every frame to the rectangle that changed, picks the disposal that makes the next frame possible,
// and cuts the colours to the 256 a GIF can hold (median cut + k-means in OKLab, fa/core/palette.h). Both are deterministic:
// the same input gives the same bytes. Damaged files are errors that name the byte offset and the fix, never crashes.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/import_limits.h"
#include "fa/core/types.h"

namespace fa {

// The most frames decode_gif reads and encode_gif writes (a safety cap on the work, not on time).
inline constexpr std::size_t kMaxGifFrames = 4096;
// The most entries decode_gif puts in GifAnimation::warnings (the rest are dropped, so a damaged file stays small).
inline constexpr std::size_t kMaxGifWarnings = 16;

struct GifAnimation {
    int width = 0;  // the canvas ("logical screen"), 1..65535
    int height = 0;
    std::vector<Image> frames;  // every frame is width x height RGBA8 (straight alpha, row 0 = top): the whole canvas
    std::vector<int> delaysMs;  // how long each frame shows, in milliseconds (a GIF counts hundredths of a second, so a
                                // multiple of 10); one per frame
    // As stored in the NETSCAPE2.0 extension: 0 = loops forever, N = N repeats, -1 = the file has no such extension (a
    // player shows it once).
    int loopCount = 0;
    // What decode_gif forgave the way browsers do: a picture that sticks out of the canvas (only the part inside is drawn) and
    // picture data that ends early (the pixels it did not reach keep what was there). At most kMaxGifWarnings. Only
    // decode_gif fills it; encode_gif ignores it.
    std::vector<std::string> warnings;

    bool empty() const { return frames.empty(); }
};

// Reads a GIF held in memory. The canvas is checked against `limits` (maxImageSide, maxImagePixels, and all the frames
// together against maxImagePixels: they become one sprite sheet) before any pixel is allocated; a picture of a frame that
// declares more than maxImagePixels pixels is refused, and only the part of a picture inside the canvas is decoded. A transparent pixel is
// RGBA (0, 0, 0, 0); every other one is opaque. A file browsers show is read like a browser reads it (see
// GifAnimation::warnings); a file that is damaged beyond that is an error. Errors say what is wrong and at which byte of the file (`file` names the
// file; empty: "the GIF").
Result<GifAnimation> decode_gif(const std::uint8_t* data, std::size_t size, const ImportLimits& limits = {},
                                std::string_view file = {});
inline Result<GifAnimation> decode_gif(const std::vector<std::uint8_t>& bytes, const ImportLimits& limits = {},
                                       std::string_view file = {}) {
    return decode_gif(bytes.data(), bytes.size(), limits, file);
}

enum class GifPalette {
    Global,    // one colour table for every frame: the frames keep their colours from one to the next (no flicker)
    PerFrame,  // a colour table per frame, made from the pixels that frame writes: more colours over a long animation
};

struct GifEncodeOptions {
    GifPalette palette = GifPalette::Global;
    // Written to the NETSCAPE2.0 extension as GifAnimation::loopCount (0 forever, N repeats); -1 writes no extension.
    int loop = 0;
    // true: a pixel with alpha under 50% is transparent. false: alpha is ignored and every pixel is opaque.
    bool transparent = true;
};

// Writes the animation as a GIF89a. Frames are cropped to the rectangle that changed since the one before, unchanged pixels
// cost nothing, and a pixel that turns from opaque to transparent makes the encoder dispose the frame before it. At most 256
// colours per table (one of them the transparent index when a frame needs one); a picture with more colours is quantized
// without dithering. Errors (no frames, frames of another size than the canvas, a side over 65535, more than kMaxGifFrames
// frames, delays that are not one per frame) say what to change.
Result<std::vector<std::uint8_t>> encode_gif(const GifAnimation& animation, const GifEncodeOptions& options = {});

}  // namespace fa
