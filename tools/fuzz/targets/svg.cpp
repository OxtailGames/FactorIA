// SVG text: the editable document of the vector.* commands (SvgDoc::parse and write: it must write back what it read) and
// the rasterizer of assets.rasterize_svg (rasterize_svg_text, through nanosvg). Both throw CommandError for text that is
// not a drawable SVG; anything else is a bug.
#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "assets_internal.h"
#include "fa/core/command.h"
#include "fuzz_support.h"
#include "vector_svg.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    const std::string text(fa::fuzz::as_text(data, size));
    try {
        const fa::vec::SvgDoc doc = fa::vec::SvgDoc::parse(text, "fuzz.svg");
        (void)doc.write();
        (void)doc.canvas();
        (void)doc.declared_size();
        (void)doc.ids();
    } catch (const fa::CommandError&) {
    }
    try {
        std::vector<std::string> warnings;
        (void)fa::assets_detail::rasterize_svg_text(text, 48, 48, "none", 0, 1, warnings);
    } catch (const fa::CommandError&) {
    }
    return 0;
}
