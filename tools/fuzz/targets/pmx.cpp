// MikuMikuDance models: assets.import of a .pmx (import_pmx_bytes). Both text encodings and every index size, counts larger than the file, indices out of range,
// loops between bones and between group morphs, IK with any number of loops and links, rigid bodies and joints with any
// numbers come from any bytes; what is too large is refused before it is allocated.
// Nothing is read next to the file (its name has no folder) and nothing is written.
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
    request.source = "fuzz.pmx";
    request.dest = "assets/fuzz.glb";
    request.limits.maxNodes = 2000;      // bones, morphs and materials
    request.limits.maxVertices = 20000;  // of the model
    try {
        auto out = fa::assets_detail::import_pmx_bytes(bytes, request);
        if (out.ok()) (void)out->details.dump();  // a name cut in half would fail here
    } catch (const fa::CommandError&) {           // the one exception a command handler may throw
    }
    return 0;
}
