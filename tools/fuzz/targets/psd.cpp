// Photoshop files: the layer reader behind assets.import of a .psd (read_psd_layers: raw, RLE and zip channel data, groups,
// masks, 8 and 16 bit) and the flat reader the importer falls back to (decode_image). Both must answer an error for a
// file that lies about its sizes, never allocate what the header claims, and never read past the file.
#include <cstddef>
#include <cstdint>
#include <vector>

#include "fa/core/image.h"
#include "fuzz_support.h"
#include "image_edit.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    const std::vector<std::uint8_t> bytes(data, data + size);
    (void)fa::imgedit::read_psd_layers(bytes, "fuzz.psd");
    (void)fa::decode_image(data, size);
    return 0;
}
