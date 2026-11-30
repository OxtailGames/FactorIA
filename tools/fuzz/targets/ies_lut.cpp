// The two text formats of the lights and the grading: an .ies photometric profile (parse_ies) and a .cube 3D colour lookup
// table (parse_cube_lut), the parsers that assets.import and the renderer share. The first byte picks the format
// (0 .ies, 1 .cube); a table must never claim more entries than its text holds.
#include <cstddef>
#include <cstdint>

#include "fa/render/cube_lut.h"
#include "fa/render/ies.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size == 0) return 0;
    const std::string_view text = fa::fuzz::as_text(data + 1, size - 1);
    if (data[0] == 0)
        (void)fa::parse_ies(text, "fuzz.ies");
    else
        (void)fa::parse_cube_lut(text, "fuzz.cube");
    return 0;
}
