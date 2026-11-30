// Terrain heightmaps: decode_terrain_heightmap on a 16-bit greyscale PNG (or 8-bit, JPG...) and on a raw little-endian .r16
// file. The first byte picks the name (0 "fuzz.r16", otherwise "fuzz.png"). The grid budget is checked before any sample
// is allocated.
#include <cstddef>
#include <cstdint>

#include "fa/scene/terrain.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size == 0) return 0;
    (void)fa::decode_terrain_heightmap(data + 1, size - 1, data[0] == 0 ? "fuzz.r16" : "fuzz.png");
    return 0;
}
