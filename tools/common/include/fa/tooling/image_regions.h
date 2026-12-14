// Where two pictures of the same size differ: the regions that changed, as boxes with numbers (game.screenshot_diff). Pure
// integer work on the pixels, so the same two pictures give the same regions on every machine.
//
// How: a pixel differs when its largest channel difference (R, G, B or A, 0..255) is above `threshold`. Differing pixels that
// lie within `gap` pixels of each other (a dilation) form one 8-connected component; components smaller than `minArea` pixels
// are noise and dropped; boxes that overlap or lie within `mergeDistance` pixels of each other are merged until none do; the
// regions are sorted by area (largest first, then top to bottom, left to right) and the first `maxRegions` are kept.
#pragma once

#include <array>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/types.h"

namespace fa {

struct ImageRegionOptions {
    int threshold = 24;   // 0..254: a pixel differs when a channel differs by MORE than this
    int minArea = 16;     // differing pixels a region needs (1..), counted before boxes are merged
    int maxRegions = 12;  // regions returned (1..64); `regionCount` still says how many there were
};

struct DiffRegion {
    int x = 0, y = 0, w = 0, h = 0;  // the box, pixels, top-left origin
    long long area = 0;              // differing pixels inside (not the box area)
    double meanDiff = 0;             // mean of the largest channel difference over those pixels, 0..1
    double maxDiff = 0;              // the largest of them, 0..1
    std::array<int, 3> before{};     // mean RGB of those pixels in the first picture
    std::array<int, 3> after{};      // ... and in the second
};

struct ImageRegionResult {
    int width = 0, height = 0;
    long long totalPixels = 0;
    long long diffPixels = 0;  // all pixels above the threshold, noise included
    double percent = 0;        // diffPixels / totalPixels * 100
    int gap = 0;               // the dilation radius used (grows with the picture)
    int mergeDistance = 0;     // boxes closer than this were merged
    int regionCount = 0;       // regions found, before the maxRegions cap
    int noiseRegions = 0;      // components dropped for being under minArea
    int droppedRegions = 0;    // real components (over minArea) not merged or listed: only the 512 largest are kept
    std::vector<DiffRegion> regions;
    bool identical() const { return diffPixels == 0; }
};

// An error (teaching: both sizes, how to capture at the same size) when the sizes differ or an option is out of range.
Result<ImageRegionResult> find_diff_regions(const Image& a, const Image& b, const ImageRegionOptions& options = {});

}  // namespace fa

namespace fa {
class CommandRegistry;
// game.screenshot_diff: reads two pictures of the project (the ones game.screenshot returns, so no GPU is needed) and returns the
// differing regions and a picture of them. It writes only that picture: a temporary file under .factoria/screenshots/, or the
// caller's `path` (needs writeProject), so it is declared with changes_state(), not readOnly.
void register_screenshot_diff_commands(CommandRegistry& registry, const std::string& projectDir);
}  // namespace fa
