// fa::decode_exr (OpenEXR) on any bytes: a header that claims a huge picture is an error, not an allocation, a decoded
// picture holds exactly width x height x channels finite floats at the size exr_info gave, and what encode_exr writes
// of it decodes again to the same size.
#include <cmath>
#include <cstddef>
#include <cstdint>

#include "fa/core/image_exr.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    fa::ExrReadOptions options;
    options.maxBytes = std::uint64_t(32) << 20;  // a claim above this is refused: the run stays inside its memory limit
    const auto header = fa::exr_info(data, size, options);
    fa::ExrInfo info;
    auto image = fa::decode_exr(data, size, options, &info);
    (void)fa::float_picture_info(data, size, options.maxBytes);
    if (!image) return 0;
    const fa::ImageF& img = image.value();
    if ((img.channels != 3 && img.channels != 4) || img.width < 1 || img.height < 1 ||
        img.data.size() != std::size_t(img.width) * std::size_t(img.height) * std::size_t(img.channels))
        fa::fuzz::fail("decode_exr: the pixel buffer is not width x height x channels");
    if (!header || header->width != img.width || header->height != img.height || header->channels != img.channels)
        fa::fuzz::fail("exr_info does not say the size decode_exr returns");
    for (float v : img.data)
        if (!std::isfinite(v)) fa::fuzz::fail("decode_exr: a pixel is not finite");
    // The round trip of a big picture takes long for one input: only the small ones.
    if (img.data.size() <= (std::size_t(1) << 16)) {
        const auto bytes = fa::encode_exr(img);
        if (!bytes) fa::fuzz::fail("encode_exr refused a picture decode_exr returned");
        auto again = fa::decode_exr(bytes->data(), bytes->size(), options);
        if (!again) fa::fuzz::fail("encode_exr wrote a file that decode_exr refuses");
        if (again->width != img.width || again->height != img.height) fa::fuzz::fail("encode_exr changed the size");
    }
    return 0;
}
