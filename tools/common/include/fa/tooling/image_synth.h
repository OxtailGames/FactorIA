// Making textures from an example picture: one that tiles, or a larger one that does not repeat visibly (image.make_seamless,
// image.synthesize). CPU only, integer arithmetic and a seeded generator: the same input and seed give the same bytes everywhere.
// The result says where every pixel came from (ImageRemap), so the other maps of a material are cut exactly like the first one.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/types.h"

namespace fa {

inline constexpr int kImageSynthMaxSize = 4096;  // the longest side of an example or a result

// Where every pixel of a result came from. Apply it to any picture the size of the one it was made from.
struct ImageRemap {
    int width = 0, height = 0;              // of the result
    int sourceWidth = 0, sourceHeight = 0;  // of the picture it was cut from
    std::vector<std::uint32_t> from;        // width * height: y * sourceWidth + x of the source pixel
    // Both empty when every pixel is a plain copy. Else pixel i is from[i] mixed with other[i] by mix[i] / 255.
    std::vector<std::uint32_t> other;
    std::vector<std::uint8_t> mix;
};
// The picture `remap` makes of `source`; fails when `source` is not sourceWidth x sourceHeight.
Result<Image> apply_image_remap(const ImageRemap& remap, const Image& source);

struct ImageSeamlessOptions {
    int overlap = 0;  // pixels the cuts may move in; 0 = chosen from the size
    std::uint64_t seed = 0;
    bool exact = false;  // exact colours (pixel art): edge pixels are copied, never mixed
};

struct ImageSynthesizeOptions {
    int width = 0, height = 0;
    int patch = 0;      // side of the pieces copied from the example; 0 = chosen from its size
    int overlap = 0;    // 0 = chosen from the patch
    bool tile = false;  // the result also tiles
    std::uint64_t seed = 0;
    bool exact = false;  // exact colours (pixel art): edge pixels are copied, never mixed
};

struct ImageSynthResult {
    Image image;
    ImageRemap remap;  // apply_image_remap(remap, the source) == image
    // Pixels of the right column and the bottom row mixed with (or, with exact colours, copied from) the facing pixel so that the
    // seam check passes. 0 when the cuts alone were enough. Always 0 without a seam (synthesize without `tile`).
    int edgeAdjusted = 0;
    std::vector<std::string> warnings;
};

// Both functions report progress and stop when cancelled (fa/core/command.h). Errors start with the JSON pointer of the option at fault
// when there is one ("/overlap: ..."). A side is 8 to kImageSynthMaxSize pixels.
// A picture the size of `source` whose opposite edges join: check_tile_opposites (tolerance automatic, `exact`) passes on it.
Result<ImageSynthResult> make_seamless(const Image& source, const ImageSeamlessOptions& options = {});
// The piece size synthesize_image uses with an example of this size: `options.patch`, or the one it chooses.
int synthesize_patch(int exampleWidth, int exampleHeight, const ImageSynthesizeOptions& options);
// A width x height picture that looks like `example`.
Result<ImageSynthResult> synthesize_image(const Image& example, const ImageSynthesizeOptions& options);

}  // namespace fa
