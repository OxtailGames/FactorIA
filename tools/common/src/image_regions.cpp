// find_diff_regions: where two pictures of the same size differ (fa/tooling/image_regions.h).
#include "fa/tooling/image_regions.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <string>

namespace fa {

namespace {

constexpr long long kMaxPixels = 1LL << 25;  // 8192 x 4096: the label map costs 4 bytes a pixel
constexpr std::size_t kMaxComponents = 512;  // the merge below is quadratic: the smallest beyond this are noise

struct Acc {
    int x0 = 0, y0 = 0, x1 = 0, y1 = 0;  // inclusive
    long long area = 0;
    long long sumDiff = 0;
    int maxDiff = 0;
    long long before[3] = {0, 0, 0};
    long long after[3] = {0, 0, 0};
};

// A box dilation of `mask` by `r` pixels (separable, prefix sums: O(pixels) whatever r is).
std::vector<std::uint8_t> dilate(const std::vector<std::uint8_t>& mask, int w, int h, int r) {
    std::vector<std::uint8_t> horiz(mask.size(), 0), out(mask.size(), 0);
    std::vector<int> pref(std::size_t(std::max(w, h)) + 1);
    for (int y = 0; y < h; ++y) {
        pref[0] = 0;
        for (int x = 0; x < w; ++x) pref[x + 1] = pref[x] + (mask[std::size_t(y) * w + x] ? 1 : 0);
        for (int x = 0; x < w; ++x)
            horiz[std::size_t(y) * w + x] = pref[std::min(x + r, w - 1) + 1] - pref[std::max(x - r, 0)] > 0;
    }
    for (int x = 0; x < w; ++x) {
        pref[0] = 0;
        for (int y = 0; y < h; ++y) pref[y + 1] = pref[y] + (horiz[std::size_t(y) * w + x] ? 1 : 0);
        for (int y = 0; y < h; ++y)
            out[std::size_t(y) * w + x] = pref[std::min(y + r, h - 1) + 1] - pref[std::max(y - r, 0)] > 0;
    }
    return out;
}

bool close_boxes(const Acc& a, const Acc& b, int distance) {
    const int gx = std::max(a.x0, b.x0) - std::min(a.x1, b.x1) - 1;  // < 0: they overlap on x; 0: they touch
    const int gy = std::max(a.y0, b.y0) - std::min(a.y1, b.y1) - 1;
    return gx <= distance && gy <= distance;
}

void absorb(Acc& a, const Acc& b) {
    a.x0 = std::min(a.x0, b.x0);
    a.y0 = std::min(a.y0, b.y0);
    a.x1 = std::max(a.x1, b.x1);
    a.y1 = std::max(a.y1, b.y1);
    a.area += b.area;
    a.sumDiff += b.sumDiff;
    a.maxDiff = std::max(a.maxDiff, b.maxDiff);
    for (int c = 0; c < 3; ++c) {
        a.before[c] += b.before[c];
        a.after[c] += b.after[c];
    }
}

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

}  // namespace

Result<ImageRegionResult> find_diff_regions(const Image& a, const Image& b, const ImageRegionOptions& options) {
    if (a.empty() || b.empty())
        return Error{"a picture is empty (a: " + std::to_string(a.width) + "x" + std::to_string(a.height) +
                         ", b: " + std::to_string(b.width) + "x" + std::to_string(b.height) + ")",
                     "Capture both pictures with game.screenshot before comparing them."};
    if (a.width != b.width || a.height != b.height)
        return Error{
            "the pictures have different sizes: a is " + std::to_string(a.width) + "x" + std::to_string(a.height) +
                " and b is " + std::to_string(b.width) + "x" + std::to_string(b.height) + ".",
            "Capture both at the same size (the same game resolution, `scale` and `region` in game.screenshot), "
            "so a pixel of one is the same place in the other."};
    if (options.threshold < 0 || options.threshold > 254)
        return Error{"threshold " + std::to_string(options.threshold) + " is out of range",
                     "Use 0 to 254: a pixel differs when a colour channel differs by more than this (of 255)."};
    if (options.minArea < 1)
        return Error{"minArea " + std::to_string(options.minArea) + " is out of range",
                     "Use 1 or more: the pixels a region needs, so a lone changed pixel is not reported."};
    if (options.maxRegions < 1 || options.maxRegions > 64)
        return Error{"maxRegions " + std::to_string(options.maxRegions) + " is out of range", "Use 1 to 64."};
    const int w = a.width, h = a.height;
    if (static_cast<long long>(w) * h > kMaxPixels)
        return Error{"the pictures are " + std::to_string(w) + "x" + std::to_string(h) + ", too large to compare",
                     "Capture them with a smaller `scale` in game.screenshot (at most about 33 million pixels)."};

    ImageRegionResult result;
    result.width = w;
    result.height = h;
    result.totalPixels = static_cast<long long>(w) * h;
    result.gap = 1 + std::max(w, h) / 320;
    result.mergeDistance = 6 * result.gap;

    const std::size_t count = std::size_t(w) * h;
    std::vector<std::uint8_t> mask(count, 0);
    std::vector<std::uint8_t> level(count, 0);  // the largest channel difference of each pixel
    for (std::size_t i = 0; i < count; ++i) {
        int d = 0;
        for (int c = 0; c < 4; ++c) d = std::max(d, std::abs(int(a.rgba[i * 4 + c]) - int(b.rgba[i * 4 + c])));
        level[i] = static_cast<std::uint8_t>(d);
        if (d > options.threshold) {
            mask[i] = 1;
            ++result.diffPixels;
        }
    }
    result.percent = round3(100.0 * double(result.diffPixels) / double(result.totalPixels));
    if (result.diffPixels == 0) return result;

    // Components of the dilated mask (8 neighbours): changes a few pixels apart are one thing.
    std::vector<std::uint8_t> dil = dilate(mask, w, h, result.gap);
    std::vector<int> label(count, -1);
    int labels = 0;
    std::vector<int> stack;
    for (std::size_t start = 0; start < count; ++start) {
        if (!dil[start] || label[start] >= 0) continue;
        const int id = labels++;
        label[start] = id;
        stack.push_back(int(start));
        while (!stack.empty()) {
            const int cur = stack.back();
            stack.pop_back();
            const int cx = cur % w, cy = cur / w;
            for (int dy = -1; dy <= 1; ++dy)
                for (int dx = -1; dx <= 1; ++dx) {
                    const int nx = cx + dx, ny = cy + dy;
                    if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
                    const std::size_t n = std::size_t(ny) * w + nx;
                    if (!dil[n] || label[n] >= 0) continue;
                    label[n] = id;
                    stack.push_back(int(n));
                }
        }
    }

    dil = std::vector<std::uint8_t>();  // free the big buffers as soon as they are done (8K pictures)
    // What each component holds: only the pixels that really differ count (the dilation just joins them).
    std::vector<Acc> comps(static_cast<std::size_t>(labels));
    for (Acc& c : comps) {
        c.x0 = w;
        c.y0 = h;
        c.x1 = c.y1 = -1;
    }
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            const std::size_t i = std::size_t(y) * w + x;
            if (!mask[i]) continue;
            Acc& c = comps[std::size_t(label[i])];
            c.x0 = std::min(c.x0, x);
            c.y0 = std::min(c.y0, y);
            c.x1 = std::max(c.x1, x);
            c.y1 = std::max(c.y1, y);
            ++c.area;
            c.sumDiff += level[i];
            c.maxDiff = std::max(c.maxDiff, int(level[i]));
            for (int ch = 0; ch < 3; ++ch) {
                c.before[ch] += a.rgba[i * 4 + ch];
                c.after[ch] += b.rgba[i * 4 + ch];
            }
        }

    label = std::vector<int>();
    mask = std::vector<std::uint8_t>();
    level = std::vector<std::uint8_t>();
    // Noise out (before merging, so a speck cannot widen a real region), then the cap on the merge's work.
    std::vector<Acc> kept;
    for (const Acc& c : comps) {
        if (c.area >= options.minArea)
            kept.push_back(c);
        else
            ++result.noiseRegions;
    }
    auto order = [](const Acc& l, const Acc& r) {
        if (l.area != r.area) return l.area > r.area;
        if (l.y0 != r.y0) return l.y0 < r.y0;
        return l.x0 < r.x0;
    };
    std::sort(kept.begin(), kept.end(), order);
    if (kept.size() > kMaxComponents) {
        result.droppedRegions = int(kept.size() - kMaxComponents);
        kept.resize(kMaxComponents);
    }

    // Merge boxes that overlap or lie close, until none does.
    for (bool changed = true; changed;) {
        changed = false;
        for (std::size_t i = 0; i < kept.size(); ++i)
            for (std::size_t j = i + 1; j < kept.size();) {
                if (close_boxes(kept[i], kept[j], result.mergeDistance)) {
                    absorb(kept[i], kept[j]);
                    kept.erase(kept.begin() + static_cast<std::ptrdiff_t>(j));
                    changed = true;
                } else {
                    ++j;
                }
            }
    }
    std::sort(kept.begin(), kept.end(), order);

    result.regionCount = int(kept.size());
    for (const Acc& c : kept) {
        if (int(result.regions.size()) >= options.maxRegions) break;
        DiffRegion r;
        r.x = c.x0;
        r.y = c.y0;
        r.w = c.x1 - c.x0 + 1;
        r.h = c.y1 - c.y0 + 1;
        r.area = c.area;
        r.meanDiff = round3(double(c.sumDiff) / double(c.area) / 255.0);
        r.maxDiff = round3(double(c.maxDiff) / 255.0);
        for (int ch = 0; ch < 3; ++ch) {
            r.before[ch] = int(std::lround(double(c.before[ch]) / double(c.area)));
            r.after[ch] = int(std::lround(double(c.after[ch]) / double(c.area)));
        }
        result.regions.push_back(r);
    }
    return result;
}

}  // namespace fa
