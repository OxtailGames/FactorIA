// FBX files: assets.import of an .fbx (import_fbx_bytes). The binary and ASCII parsers (record offsets, array sizes, zlib
// streams, deep nests), the object graph (cycles, missing ids), layer elements, skins, blend shapes, curves and materials
// come from any bytes; what is too large is refused before it is allocated. The source has no folder, so no texture is
// looked for on disk and nothing is written.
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
    request.source = "fuzz.fbx";
    request.dest = "assets/fuzz.glb";
    try {
        (void)fa::assets_detail::import_fbx_bytes(bytes, request);
    } catch (const fa::CommandError&) {  // the one exception a command handler may throw
    }
    return 0;
}
