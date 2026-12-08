// Picture to vector (M81.6, docs/VECTOR.md "Trace an image"): the colours of a picture become filled shapes of an SVG, one group per colour.
// The function behind the command `vector.trace`; the editor, check_art and the generators call it directly.
//
//   1. Colours: a palette you give is used as it is; otherwise `quantize_colours` (fa/core/palette.h) picks `colourCount` colours (a picture
//      with fewer colours keeps its own). Every opaque pixel takes its nearest colour in OKLab; pixels with alpha below `alphaThreshold`
//      are "no colour" and stay empty.
//   2. Regions: pixels of one colour that touch along an edge form a region. A region smaller than `minArea` pixels is a speckle and
//      takes the colour it shares the longest border with (a speckle of "no colour" included).
//   3. Outlines: the pixel edges around the regions are walked into closed loops (outer outlines and holes), the stairs of a slanted or
//      curved edge are smoothed (when `smooth`), and every loop is fitted with lines and cubic Beziers within `tolerance` pixels, keeping
//      the corners (`cornerAngle`).
//   4. Layers: colours are painted largest area first. Each layer covers its own pixels AND the pixels of every colour painted after it, so
//      two colours that touch share one edge (the later layer's outline lies on top of the earlier layer's fill): no hairline gap shows
//      between them, whatever the renderer's anti-aliasing does.
// The SVG is `<svg viewBox="0 0 width height">` (one unit per pixel, y down) with `<g id="colour-<n>" fill="#rrggbb" fill-rule="evenodd">`
// per colour in painting order, and one `<path id="colour-<n>-<m>">` per connected piece of the layer (its outline and its holes).
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/palette.h"
#include "fa/core/types.h"

namespace fa {

struct TraceOptions {
    // The colours to use. Empty: `colourCount` colours are picked from the picture.
    std::vector<PaletteColor> colours;
    // 1..64; ignored when `colours` is given.
    int colourCount = 8;
    // The largest distance, in pixels, between the fitted curves and the smoothed pixel outline. 0.05 to 20.
    double tolerance = 0.5;
    // Regions of fewer pixels than this are merged into their neighbour. 0 or 1 keeps every region. At most 100000.
    int minArea = 4;
    // Degrees of direction change (1 to 89) above which a vertex stays a sharp corner.
    double cornerAngle = 28;
    // Pixels with alpha below this (0..255) are "no colour".
    int alphaThreshold = 128;
    // Smooth the stairs of slanted and curved edges before fitting (default). false keeps every pixel corner (hard pixel art).
    bool smooth = true;
    // Seed of the quantizer's tie breaks (quantize_colours). The same picture and options always give the same SVG.
    std::uint64_t seed = 0;
    // The most path nodes in all, 1 to kMaxTraceNodes (a count, so the result never depends on the machine): past it the call fails.
    int maxNodes = 500000;
    // Draw the SVG back at the picture's size and count the pixels that have their colour (TraceResult::colourMatch).
    bool measureMatch = true;
};

struct TraceLayer {
    std::string id;           // "colour-1": the id of the group
    std::string colour;       // "#rrggbb"
    std::int64_t pixels = 0;  // pixels of this colour after the speckles were merged (not the area the layer covers)
    int paths = 0;            // <path> elements in the group
    int nodes = 0;            // path nodes in the group
};

struct TraceResult {
    std::string svg;
    int width = 0, height = 0;       // the picture's size = the SVG's viewBox
    std::vector<TraceLayer> layers;  // in painting order (largest area first)
    int paths = 0, nodes = 0;        // all layers
    int speckles = 0;                // regions merged into a neighbour
    double tolerance = 0;            // what the fit used, in pixels
    // Share (0..1, rounded to 4 digits) of the picture's pixels whose drawn colour is the colour they were given (or that are empty where
    // they were "no colour"); the edge pixels the renderer anti-aliases count as the colour they are nearest to. -1: not measured.
    double colourMatch = -1;
    std::vector<std::string> warnings;
};

// The most pixels a picture may have (2048 x 2048): the walk of the outlines costs time and memory in proportion, and a result must not
// depend on the machine. Scale a bigger picture down first (image.resize).
inline constexpr std::int64_t kMaxTracePixels = std::int64_t(1) << 22;
// The most nodes the paths may hold in all (TraceOptions::maxNodes goes up to it); past it the call fails and says how to get fewer (a
// coarser tolerance, a larger minArea, fewer colours).
inline constexpr int kMaxTraceNodes = 500000;

// Traces `image`. Errors (with a hint and the JSON pointer of the option): an empty or too large picture, an option out of range, more
// colours than 64, no opaque pixel, more nodes than kMaxTraceNodes.
Result<TraceResult> trace_image(const Image& image, const TraceOptions& options);

}  // namespace fa
