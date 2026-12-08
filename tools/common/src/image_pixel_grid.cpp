// Pixel grid detection and snapping (fa/tooling/image_clean.h, "the pixel grid"). M81 P1 builds this file; until then the
// functions say so.
#include <cmath>

#include "fa/tooling/image_clean.h"
#include "image_edit.h"

namespace fa {

Json PixelGrid::to_json() const {
    auto round4 = [](double v) { return std::round(v * 10000.0) / 10000.0; };
    return Json::object({{"cellWidth", round4(cellWidth)},
                         {"cellHeight", round4(cellHeight)},
                         {"offsetX", round4(offsetX)},
                         {"offsetY", round4(offsetY)},
                         {"columns", columns},
                         {"rows", rows},
                         {"confidence", round4(confidence)},
                         {"method", method}});
}

Result<PixelGrid> detect_pixel_grid(const Image&, const PixelGridOptions&) {
    return make_error("detect_pixel_grid is not built yet (M81 in progress).",
                      "The pixel grid detection lands with M81.1; until then, give the cell size yourself.");
}

Result<Image> snap_to_pixel_grid(const Image&, const PixelGrid&, const SnapOptions&) {
    return make_error(
        "snap_to_pixel_grid is not built yet (M81 in progress).",
        "The snap to the pixel grid lands with M81.1; until then use image.to_pixel_art with a pixelSize.");
}

}  // namespace fa

namespace fa::imgedit {

void register_pixel_grid_commands(CommandRegistry&, const std::string&) {}

}  // namespace fa::imgedit
