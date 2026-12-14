#include "image_extend.h"

#include <algorithm>
#include <cmath>
#include <cstdint>

#include "fa/core/det_math.h"

namespace fa::assets_detail {
namespace {

struct Seg {
    double ax = 0, ay = 0, bx = 0, by = 0;
};

double dist2_to_segment(const Seg& s, double px, double py) {
    const double dx = s.bx - s.ax, dy = s.by - s.ay;
    const double len2 = dx * dx + dy * dy;
    double t = 0;
    if (len2 > 1e-12) t = std::clamp(((px - s.ax) * dx + (py - s.ay) * dy) / len2, 0.0, 1.0);
    const double qx = s.ax + dx * t - px, qy = s.ay + dy * t - py;
    return qx * qx + qy * qy;
}

bool opaque_at(const Image& img, int x, int y) {
    return img.rgba[(std::size_t(y) * img.width + x) * 4 + 3] > kSplitAlphaThreshold;
}

struct ExtPixel {
    std::size_t index;  // y * width + x of the source
    std::uint8_t r, g, b, a;
};

}  // namespace

int default_extend(const Image& source) {
    int top = -1, bottom = -1;
    for (int y = 0; y < source.height && top < 0; ++y)
        for (int x = 0; x < source.width; ++x)
            if (opaque_at(source, x, y)) {
                top = y;
                break;
            }
    if (top < 0) return 2;
    for (int y = source.height - 1; y >= top && bottom < 0; --y)
        for (int x = 0; x < source.width; ++x)
            if (opaque_at(source, x, y)) {
                bottom = y;
                break;
            }
    return std::clamp(static_cast<int>(std::lround((bottom - top + 1) * 0.04)), 2, 64);
}

SplitResult split_image(const Image& source, const std::vector<SplitBone>& bones, int extend) {
    SplitResult out;
    const int W = source.width, H = source.height, n = static_cast<int>(bones.size());
    out.extend = extend < 0 ? default_extend(source) : std::min(extend, 64);
    out.parts.resize(bones.size());
    out.owner.assign(std::size_t(std::max(W, 0)) * std::max(H, 0), -1);
    for (int i = 0; i < n; ++i) {
        out.parts[i].name = bones[i].name;
        out.parts[i].jointX = bones[i].x;
        out.parts[i].jointY = bones[i].y;
    }
    if (W <= 0 || H <= 0 || n == 0) return out;

    // The segment of each bone: its joint to the mean of its children's joints; a leaf goes on in its parent's direction.
    std::vector<Seg> segs(n);
    std::vector<int> childCount(n, 0);
    std::vector<double> sumX(n, 0), sumY(n, 0);
    for (int i = 0; i < n; ++i) {
        const int p = bones[i].parent;
        if (p >= 0 && p < n && p != i) {
            ++childCount[p];
            sumX[p] += bones[i].x;
            sumY[p] += bones[i].y;
        }
    }
    for (int i = 0; i < n; ++i) {
        segs[i].ax = bones[i].x;
        segs[i].ay = bones[i].y;
        if (childCount[i] > 0) {
            segs[i].bx = sumX[i] / childCount[i];
            segs[i].by = sumY[i] / childCount[i];
        } else {
            segs[i].bx = bones[i].x;
            segs[i].by = bones[i].y;
        }
    }
    for (int i = 0; i < n; ++i) {
        const int p = bones[i].parent;
        if (childCount[i] == 0 && p >= 0 && p < n && p != i) {
            segs[i].bx = bones[i].x + (bones[i].x - bones[p].x);
            segs[i].by = bones[i].y + (bones[i].y - bones[p].y);
        }
    }

    // Each opaque pixel to its nearest segment, the lower index on a tie.
    std::vector<std::vector<std::size_t>> pixelsOf(n);
    for (int y = 0; y < H; ++y)
        for (int x = 0; x < W; ++x) {
            if (!opaque_at(source, x, y)) continue;
            ++out.opaque;
            int best = 0;
            double bestD = dist2_to_segment(segs[0], x + 0.5, y + 0.5);
            for (int i = 1; i < n; ++i) {
                const double d = dist2_to_segment(segs[i], x + 0.5, y + 0.5);
                if (d < bestD - 1e-9) {
                    bestD = d;
                    best = i;
                }
            }
            const std::size_t idx = std::size_t(y) * W + x;
            out.owner[idx] = best;
            pixelsOf[best].push_back(idx);
        }
    for (int i = 0; i < n; ++i) out.parts[i].pixels = static_cast<long>(pixelsOf[i].size());

    // Joints outside the figure.
    for (const SplitBone& b : bones) {
        const int jx = static_cast<int>(std::floor(b.x)), jy = static_cast<int>(std::floor(b.y));
        if (jx < 0 || jy < 0 || jx >= W || jy >= H || !opaque_at(source, jx, jy)) out.jointsOutside.push_back(b.name);
    }

    // Connected pieces of each part's own region (4-neighbours).
    {
        std::vector<char> seen(out.owner.size(), 0);
        std::vector<std::size_t> stack;
        for (std::size_t start = 0; start < out.owner.size(); ++start) {
            if (out.owner[start] < 0 || seen[start]) continue;
            const int o = out.owner[start];
            ++out.parts[o].pieces;
            seen[start] = 1;
            stack.push_back(start);
            while (!stack.empty()) {
                const std::size_t cur = stack.back();
                stack.pop_back();
                const int cx = static_cast<int>(cur % W), cy = static_cast<int>(cur / W);
                const int nx[4] = {cx - 1, cx + 1, cx, cx}, ny[4] = {cy, cy, cy - 1, cy + 1};
                for (int k = 0; k < 4; ++k) {
                    if (nx[k] < 0 || ny[k] < 0 || nx[k] >= W || ny[k] >= H) continue;
                    const std::size_t ni = std::size_t(ny[k]) * W + nx[k];
                    if (seen[ni] || out.owner[ni] != o) continue;
                    seen[ni] = 1;
                    stack.push_back(ni);
                }
            }
        }
    }

    // Extending under: at the joint of every bone with a parent, the PARENT carries its own edge colours across the whole cut,
    // `depth` pixels into the pixels of the child and everything below it. The caller draws the parent behind the child, so the
    // rest pose is the picture again and, when the child turns about the joint, the wedge it leaves open shows the parent's
    // colours and not a hole. (The child needs nothing: where it turns into the parent it overlaps it.) The cut is the parent's
    // pixels that touch the child's subtree, near the joint. A pixel of the subtree that is not fully opaque gets no extension:
    // under a translucent pixel the extension would show at rest.
    std::vector<std::vector<char>> inSubtree(n, std::vector<char>(n, 0));  // [c][o]: bone o is c or below it
    auto valid_parent = [&](int i) { return bones[i].parent >= 0 && bones[i].parent < n && bones[i].parent != i; };
    for (int o = 0; o < n; ++o) {
        int v = o;
        for (int step = 0; step <= n; ++step) {
            inSubtree[v][o] = 1;
            if (!valid_parent(v)) break;
            v = bones[v].parent;
        }
    }
    auto seg_length = [&](int i) { return det::f64::hypot(segs[i].bx - segs[i].ax, segs[i].by - segs[i].ay); };
    std::vector<std::vector<ExtPixel>> ext(n);
    const int base = out.extend;
    for (int c = 0; c < n; ++c) {
        if (!valid_parent(c)) continue;
        const int p = bones[c].parent;
        const double jx = bones[c].x, jy = bones[c].y;
        if (extend == 0) continue;
        // The cut is searched within `cap` of the joint. A wide piece on a short bone (a broad hip over a short thigh) has a
        // cut wider than that: while a cut pixel lies at the edge of the search, the search grows by half (at most 8 times,
        // and never beyond the longer of the two segments plus the margin), so the cut covers the piece's real width.
        double cap = 0.5 * std::min(seg_length(p), seg_length(c)) + 2.0 * base;
        const double capMax = std::max(cap, std::max(seg_length(p), seg_length(c)) + 2.0 * base);
        std::vector<std::pair<int, int>> cut;  // the parent's pixels that touch the child's subtree, scan order
        for (int attempt = 0; attempt < 8; ++attempt) {
            cut.clear();
            double reach = 0;  // the farthest cut pixel from the joint
            const int x0 = std::max(0, static_cast<int>(std::floor(jx - cap)) - 1);
            const int x1 = std::min(W - 1, static_cast<int>(std::ceil(jx + cap)) + 1);
            const int y0 = std::max(0, static_cast<int>(std::floor(jy - cap)) - 1);
            const int y1 = std::min(H - 1, static_cast<int>(std::ceil(jy + cap)) + 1);
            for (int y = y0; y <= y1; ++y)
                for (int x = x0; x <= x1; ++x) {
                    if (out.owner[std::size_t(y) * W + x] != p) continue;
                    const double dx = x + 0.5 - jx, dy = y + 0.5 - jy;
                    if (dx * dx + dy * dy > cap * cap) continue;
                    const int nx[4] = {x - 1, x + 1, x, x}, ny[4] = {y, y, y - 1, y + 1};
                    for (int k = 0; k < 4; ++k) {
                        if (nx[k] < 0 || ny[k] < 0 || nx[k] >= W || ny[k] >= H) continue;
                        const int o = out.owner[std::size_t(ny[k]) * W + nx[k]];
                        if (o >= 0 && inSubtree[c][o]) {
                            cut.emplace_back(x, y);
                            reach = std::max(reach, std::sqrt(dx * dx + dy * dy));
                            break;
                        }
                    }
                }
            if (reach < cap - 1.5 || cap >= capMax) break;
            cap = std::min(capMax, cap * 1.5);
        }
        if (cut.empty()) continue;
        // `extend` asked: that depth. Automatic: at least half the cut's width (a cut of w pixels needs w / 2 to cover its outer
        // corners when the child turns), at least the default.
        const int depth =
            extend >= 0 ? base : std::clamp(std::max(base, static_cast<int>(cut.size() + 1) / 2 + 1), 1, 128);
        out.parts[p].depth = std::max(out.parts[p].depth, depth);
        int bx0 = W, by0 = H, bx1 = -1, by1 = -1;
        for (const auto& e : cut) {
            bx0 = std::min(bx0, e.first - depth);
            bx1 = std::max(bx1, e.first + depth);
            by0 = std::min(by0, e.second - depth);
            by1 = std::max(by1, e.second + depth);
        }
        bx0 = std::max(bx0, 0);
        by0 = std::max(by0, 0);
        bx1 = std::min(bx1, W - 1);
        by1 = std::min(by1, H - 1);
        const int bw = bx1 - bx0 + 1;
        std::vector<long> bestD(std::size_t(bw) * (by1 - by0 + 1), -1);
        std::vector<int> bestE(bestD.size(), 0);
        for (std::size_t ei = 0; ei < cut.size(); ++ei)
            for (int dy = -depth; dy <= depth; ++dy)
                for (int dx = -depth; dx <= depth; ++dx) {
                    const long d2 = long(dx) * dx + long(dy) * dy;
                    if (d2 > long(depth) * depth) continue;
                    const int x = cut[ei].first + dx, y = cut[ei].second + dy;
                    if (x < bx0 || x > bx1 || y < by0 || y > by1) continue;
                    const std::size_t idx = std::size_t(y) * W + x;
                    const int o = out.owner[idx];
                    if (o < 0 || !inSubtree[c][o] || source.rgba[idx * 4 + 3] != 255) continue;
                    const std::size_t local = std::size_t(y - by0) * bw + (x - bx0);
                    if (bestD[local] < 0 || d2 < bestD[local]) {
                        bestD[local] = d2;
                        bestE[local] = static_cast<int>(ei);
                    }
                }
        for (int y = by0; y <= by1; ++y)
            for (int x = bx0; x <= bx1; ++x) {
                const std::size_t local = std::size_t(y - by0) * bw + (x - bx0);
                if (bestD[local] < 0) continue;
                const auto& e = cut[bestE[local]];
                const std::uint8_t* col = &source.rgba[(std::size_t(e.second) * W + e.first) * 4];
                ext[p].push_back({std::size_t(y) * W + x, col[0], col[1], col[2], col[3]});
            }
    }

    // Each part's image: bounding box of its pixels and extension, 1 px margin, clamped to the picture.
    for (int i = 0; i < n; ++i) {
        std::stable_sort(ext[i].begin(), ext[i].end(),
                         [](const ExtPixel& l, const ExtPixel& r) { return l.index < r.index; });
        ext[i].erase(std::unique(ext[i].begin(), ext[i].end(),
                                 [](const ExtPixel& l, const ExtPixel& r) { return l.index == r.index; }),
                     ext[i].end());
        out.parts[i].extended = static_cast<long>(ext[i].size());
        int minX = W, minY = H, maxX = -1, maxY = -1;
        auto grow = [&](std::size_t idx) {
            const int x = static_cast<int>(idx % W), y = static_cast<int>(idx / W);
            minX = std::min(minX, x);
            maxX = std::max(maxX, x);
            minY = std::min(minY, y);
            maxY = std::max(maxY, y);
        };
        for (std::size_t idx : pixelsOf[i]) grow(idx);
        for (const ExtPixel& e : ext[i]) grow(e.index);
        SplitPart& part = out.parts[i];
        if (maxX < 0) continue;  // a bone that got no pixels: an empty image, the caller reports it
        minX = std::max(0, minX - 1);
        minY = std::max(0, minY - 1);
        maxX = std::min(W - 1, maxX + 1);
        maxY = std::min(H - 1, maxY + 1);
        part.x = minX;
        part.y = minY;
        part.image.width = maxX - minX + 1;
        part.image.height = maxY - minY + 1;
        part.image.rgba.assign(std::size_t(part.image.width) * part.image.height * 4, 0);
        auto put = [&](std::size_t idx, const std::uint8_t* c) {
            const int x = static_cast<int>(idx % W) - minX, y = static_cast<int>(idx / W) - minY;
            std::uint8_t* d = &part.image.rgba[(std::size_t(y) * part.image.width + x) * 4];
            d[0] = c[0];
            d[1] = c[1];
            d[2] = c[2];
            d[3] = c[3];
        };
        for (const ExtPixel& e : ext[i]) {
            const std::uint8_t c[4] = {e.r, e.g, e.b, e.a};
            put(e.index, c);
        }
        for (std::size_t idx : pixelsOf[i]) put(idx, &source.rgba[idx * 4]);
    }
    return out;
}

}  // namespace fa::assets_detail
