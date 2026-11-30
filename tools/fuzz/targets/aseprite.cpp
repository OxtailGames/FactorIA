// Aseprite files: assets.import of an .aseprite / .ase, both the layered image document and the flat sprite sheet
// (import_aseprite_bytes). Frames, cels (raw, linked, zlib), tags, palettes and layer chunks come from any bytes; the importer
// must refuse a sheet that would be too large before it allocates it.
#include <cstddef>
#include <cstdint>
#include <vector>

#include "assets_internal.h"
#include "fa/core/command.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    const std::vector<std::uint8_t> bytes(data, data + size);
    for (const bool flat : {false, true}) {
        fa::assets_detail::ImportRequest request;
        request.source = "fuzz.aseprite";
        request.dest = "assets/fuzz.png";
        request.flat = flat;
        try {
            (void)fa::assets_detail::import_aseprite_bytes(bytes, request);
        } catch (const fa::CommandError&) {  // the one exception a command handler may throw
        }
    }
    return 0;
}
