// Comparing a model with a reference picture by silhouette (model.compare_reference, docs/modeling/MODELING_GAME.md, "Compare with a reference
// picture"). The model is drawn by the software rasterizer of fa/tooling/model_view.h, the reference is read as a shape (its alpha
// channel, or the colour of its border), both are scaled to the same height and centred, and several numbers say where they differ.
// Deterministic: the same inputs give the same numbers on every machine. There is no camera estimation: the caller says from where the
// model is seen.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/tooling/model_view.h"

namespace fa {

// A picture of a shape: row 0 is the top, `inside` holds 1 where the shape is.
struct SilhouetteMask {
    int width = 0, height = 0;
    std::vector<std::uint8_t> inside;
    std::size_t count() const;  // pixels inside
};

// The silhouette of `items` seen with `options` (width, height, yaw, pitch, orthographic, zoom, center and radius as render_model_view
// reads them; the other options are overridden: flat, unshaded-by-colour, no ground, no wireframe): every pixel a triangle covers.
// Every material is drawn solid: an alpha-cut one (hair cards, leaves) fills its whole card, holes included.
SilhouetteMask model_silhouette(const std::vector<ModelViewItem>& items, const ModelViewOptions& options);

// How far (levels of 0..255, per channel) a pixel may be from the border colour and still be background.
inline constexpr int kReferenceBackgroundTolerance = 32;
// The longest side a reference silhouette is analysed at: a larger picture is reduced by a whole factor (a block is shape when at least
// half of its pixels are), so the work and the memory do not depend on the picture's size.
inline constexpr int kReferenceMaxSide = 2048;
// A shape that covers this share of the picture or more has no background around it: not measured.
inline constexpr double kReferenceMaxCoverage = 0.99;

struct ReferenceSilhouette {
    bool measured = false;
    std::string reason;               // why not, when !measured
    SilhouetteMask mask;              // the largest shape, at the picture's size divided by `reducedBy`
    std::string source;               // "alpha" or "background"
    std::array<int, 3> background{};  // the border colour, when source is "background"
    int reducedBy = 1;
    int otherShapes = 0;  // separate shapes left out (only the largest is kept)
    double coverage = 0;  // the kept shape's share of the picture
};
// The shape in `picture`: where a real share of it is transparent (at least 1% of the picture or of its border at alpha under 128),
// the pixels at alpha 128 or more; otherwise (an opaque picture, or one with a few soft edge pixels) everything
// that is not the background, the background being the per-channel median of the border pixels with kReferenceBackgroundTolerance. Only
// the largest connected shape (8 neighbours) is kept. Not measured, with the reason, for a picture with no shape (blank), for one
// whose border is not a flat colour (more than a quarter of it differs from the median: a patterned background, or a shape cropped so
// tight it touches the border) and for one whose shape covers kReferenceMaxCoverage or more of the picture.
ReferenceSilhouette reference_silhouette(const Image& picture);

// A horizontal band of the silhouette's height: from 0 (top) to 1 (bottom).
struct ModelCompareBand {
    std::string name;
    double from = 0, to = 1;
};
// head, upper, lower, feet: the top 20%, 20-55%, 55-85% and 85-100%.
std::vector<ModelCompareBand> default_model_compare_bands();

struct ModelCompareRegion {
    std::string name;
    double from = 0, to = 1;
    bool measured = false;  // false when neither silhouette has a pixel in the band
    double overlap = 0;     // intersection over union of the two silhouettes inside the band
    double contourAngleDeg =
        0;  // mean angle between the two outlines' directions in the band (0 = parallel, 90 = across)
    bool angleMeasured =
        false;  // false when the band has shape pixels but no outline direction could be told (contourAngleDeg is 0)
};

struct ModelCompareBox {
    int x = 0, y = 0, width = 0, height = 0;  // the silhouette's bounding box in its own picture, in pixels
};

struct ModelCompareResult {
    bool complete = false;
    std::string reason;  // why not complete: one of the silhouettes is empty
    // Shares of the union of the two silhouettes: overlap + modelOnly + referenceOnly = 1.
    double overlap = 0, modelOnly = 0, referenceOnly = 0;
    // Distance between the two outlines, a fraction of the silhouette height: the mean over both directions (each outline pixel to the
    // nearest pixel of the other outline) and the largest.
    double meanDistance = 0, maxDistance = 0;
    std::vector<ModelCompareRegion> regions;
    // The alignment: both bounding boxes are scaled to `commonHeight` pixels (aspect kept) and centred in one frame.
    int commonHeight = 0;
    double modelScale = 0, referenceScale = 0;  // pixels of the frame per pixel of each source picture
    ModelCompareBox modelBox, referenceBox;
    // The frame: width x height cells, 0 neither, 1 both, 2 model only, 3 reference only. Empty when both silhouettes are.
    int frameWidth = 0, frameHeight = 0, frameMargin = 0;
    std::vector<std::uint8_t> cells;
};
// Measures how `model` matches `reference` (both silhouettes of the same view). A band's from/to are clamped to 0..1. With an empty
// silhouette the result is not complete (and has no numbers) but the frame still shows the other one.
ModelCompareResult compare_silhouettes(const SilhouetteMask& model, const SilhouetteMask& reference,
                                       const std::vector<ModelCompareBand>& bands);

}  // namespace fa
