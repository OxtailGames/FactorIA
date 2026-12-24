// USD text: assets.import of a .usda (import_usd_bytes). The parser (nesting, lists, time samples, list edits), composition
// (arcs, cycles, variants) and the stage's geometry, materials, skeletons and clips come from any bytes. The source has no folder, so no file is read from disk and nothing is
// written. The limits are lower than a project's, so that a file that expands stays within the fuzzer's memory.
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
    request.source = "fuzz.usda";
    request.dest = "assets/fuzz.glb";
    request.limits.maxNodes = 4096;
    request.limits.maxDecompressedBytes = 64u << 20;
    try {
        (void)fa::assets_detail::import_usd_bytes(bytes, request);
    } catch (const fa::CommandError&) {  // the one exception a command handler may throw
    }
    return 0;
}
