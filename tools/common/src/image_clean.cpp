// Edge cleaning and background removal (fa/tooling/image_clean.h, "edges and background"). M81 P2 builds this file; until then
// the functions say so.
#include "fa/tooling/image_clean.h"
#include "image_edit.h"

namespace fa {

Result<Image> clean_edges(const Image&, const CleanEdgesOptions&) {
    return make_error("clean_edges is not built yet (M81 in progress).",
                      "Edge cleaning lands with M81.3; until then, erase the fringe with the image.* edit commands.");
}

Result<BackgroundKeyResult> remove_background(const Image&, const BackgroundKeyOptions&) {
    return make_error(
        "remove_background is not built yet (M81 in progress).",
        "Background removal lands with M81.3; until then use assets.slice_sheet with a background option or "
        "erase the colour with the image.* edit commands.");
}

}  // namespace fa

namespace fa::imgedit {

void register_clean_commands(CommandRegistry&, const std::string&) {}

}  // namespace fa::imgedit
