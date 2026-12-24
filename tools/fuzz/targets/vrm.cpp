// VRM files: assets.import of a .vrm (import_vrm_bytes). The GLB container and its JSON, the extensions of 0.x and 1.0 with
// values of any type and size (bones, expressions, look-at, spring bones, colliders, MToon, meta), indices out of range,
// loops in the node tree and in the spring chains come from any bytes; what is too large is refused before it is
// allocated. A buffer in a separate file is refused, and nothing is written.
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
    request.source = "fuzz.vrm";
    request.dest = "assets/fuzz.glb";
    try {
        // The report names things from the file: serializing it is where a half character shows.
        if (const auto result = fa::assets_detail::import_vrm_bytes(bytes, request); result.ok()) {
            (void)result->details.dump();
            (void)fa::Json(result->warnings).dump();
        }
    } catch (const fa::CommandError&) {  // the one exception a command handler may throw
    }
    return 0;
}
