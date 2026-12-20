// MagicaVoxel files: assets.import of a .vox (import_vox_bytes). Chunk sizes, model sizes, voxel counts, the scene graph (nodes
// that refer to each other, loops, deep nests, huge translations), rotations, palettes and materials come from any bytes; the
// importer must refuse what is too large before it allocates it and never place a voxel outside its grid.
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
    fa::assets_detail::ImportRequest request;
    request.source = "fuzz.vox";
    request.dest = "assets/fuzz.voxel.json";
    try {
        (void)fa::assets_detail::import_vox_bytes(bytes, request);
    } catch (const fa::CommandError&) {  // the one exception a command handler may throw
    }
    return 0;
}
