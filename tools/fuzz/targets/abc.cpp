// Alembic files: assets.import of a .abc (import_abc_bytes). The Ogawa groups and data blocks (offsets that point anywhere,
// loops, counts larger than the file), the object and property headers, time samplings, transforms, faces and indices come
// from any bytes; the importer must refuse what is damaged or too large before it allocates it.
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
    request.source = "fuzz.abc";
    request.dest = "assets/fuzz.fageo";
    request.limits.maxNodes = 2000;      // objects and properties
    request.limits.maxVertices = 20000;  // of a mesh, and a hundredth of the points of all frames
    try {
        (void)fa::assets_detail::import_abc_bytes(bytes, request);
    } catch (const fa::CommandError&) {  // the one exception a command handler may throw
    }
    return 0;
}
