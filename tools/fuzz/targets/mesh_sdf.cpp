// A mesh distance field file (.fsdf): a damaged file is an error, a header that claims a huge grid allocates nothing, and a
// file that reads back answers samples and traces without leaving its own bytes.
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <string_view>

#include "fa/scene/mesh_sdf.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    const auto read = fa::sdf::deserialize(std::string_view(reinterpret_cast<const char*>(data), size));
    if (!read) return 0;
    if (read->bytes() > size) fa::fuzz::fail("deserialize: more in memory than in the file");
    const fa::Vec3 ext = read->size();
    for (int k = 0; k < 27; ++k) {
        const fa::Vec3 p = read->origin + fa::Vec3{ext.x * float(k % 3) * 0.5f, ext.y * float(k / 3 % 3) * 0.5f,
                                                   ext.z * float(k / 9) * 0.5f};
        (void)read->sample(p);
        (void)read->gradient(p);
    }
    fa::sdf::TraceHit hit;
    (void)read->trace(read->origin, fa::Vec3{0.577f, 0.577f, 0.577f}, 100.0f, hit, 32);
    return 0;
}
