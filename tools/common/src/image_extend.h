// Cutting one flat picture of a character into parts at marked joints, and "extending under" (rig2d.split): pure pixel code,
// no project, no commands. Every opaque pixel goes to exactly one bone (the nearest bone segment, ties to the lower index);
// each bone's pixels are cut to their own RGBA image; then at every joint the parent part is
// carried under the child (and everything below it): `extend` pixels deep across the WHOLE cut, or, when none is asked,
// as deep as half the cut's width (at least default_extend), with the colour of its own nearest edge pixel. The parts are drawn parent behind child, so the rest pose is unchanged, and when the child turns at the joint the
// wedge that opens shows the parent's colours and not a hole. Deterministic: the same
// input gives the same bytes (scan order, no hashing, no threads).
#pragma once

#include <string>
#include <vector>

#include "fa/core/image.h"

namespace fa::assets_detail {

struct SplitBone {
    std::string name;
    int parent = -1;      // index in the same list, -1 for a root; a parent that has no joint is skipped by the caller
    double x = 0, y = 0;  // the bone's joint (its start) in image pixels, y down
};

struct SplitPart {
    std::string name;
    Image image;       // the part's pixels (own region plus extension), trimmed to them with a 1 px margin
    int x = 0, y = 0;  // where the image's top-left corner sits in the source picture
    double jointX = 0, jointY = 0;
    long pixels = 0;    // opaque pixels of the part's own region
    int depth = 0;      // how deep the extension went (pixels), 0 when it has none
    long extended = 0;  // pixels added by extending under (own region excluded; only parents have any)
    int pieces = 0;     // connected pieces of the own region (more than 1: the cut left a stray bit)
};

struct SplitResult {
    std::vector<SplitPart> parts;            // same order as the bones
    std::vector<int> owner;                  // per source pixel: the bone index, -1 for a transparent pixel
    long opaque = 0;                         // opaque pixels of the source
    int extend = 0;                          // the extension asked, or the default when none (pixels)
    std::vector<std::string> jointsOutside;  // joints that fall on a transparent pixel or outside the picture
};

// A pixel is part of the figure when its alpha is above this (0..255).
inline constexpr int kSplitAlphaThreshold = 0;

// The extension when the caller gives none: 4% of the figure's height (rows with opaque pixels), at least 2 pixels.
int default_extend(const Image& source);

// Cuts `source` at the bones' joints. A bone's segment runs from its joint to the mean of its children's joints; a leaf
// continues the direction of its parent's segment for the same length (or is a point when it has no parent). `extend` < 0 =
// automatic: default_extend at least, deeper where the cut is wide. A pixel that is not fully opaque gets no extension. Bones with no children and no parent are one point: it gets the pixels nearest to it.
SplitResult split_image(const Image& source, const std::vector<SplitBone>& bones, int extend = -1);

}  // namespace fa::assets_detail
