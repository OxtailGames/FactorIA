// model_compare.h: the silhouette of a model and of a reference picture, aligned and measured. Everything is integer or fixed-order
// double arithmetic on small frames, so the numbers are the same on every machine.
#include "fa/tooling/model_compare.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <format>
#include <limits>

namespace fa {

std::size_t SilhouetteMask::count() const {
    std::size_t n = 0;
    for (std::uint8_t v : inside) n += v != 0;
    return n;
}

namespace {

constexpr int kCommonHeight = 320;  // pixels both silhouettes are scaled to
constexpr int kMaxFrameWidth = 1536;
constexpr int kMargin = 8;
constexpr double kInf = 1e18;

std::size_t at(int x, int y, int w) { return std::size_t(y) * std::size_t(w) + std::size_t(x); }

struct Box {
    int x0 = 0, y0 = 0, x1 = -1, y1 = -1;  // inclusive
    bool valid = false;
    int width() const { return x1 - x0 + 1; }
    int height() const { return y1 - y0 + 1; }
};

Box bounds_of(const SilhouetteMask& m) {
    Box b;
    if (m.width <= 0 || m.height <= 0 || m.inside.size() < std::size_t(m.width) * std::size_t(m.height)) return b;
    b.x0 = m.width;
    b.y0 = m.height;
    for (int y = 0; y < m.height; ++y)
        for (int x = 0; x < m.width; ++x)
            if (m.inside[at(x, y, m.width)]) {
                b.x0 = std::min(b.x0, x);
                b.x1 = std::max(b.x1, x);
                b.y0 = std::min(b.y0, y);
                b.y1 = std::max(b.y1, y);
                b.valid = true;
            }
    return b;
}

// Floods the shape that holds `seed` (8 neighbours) over `inside`, marking `visited`.
template <class F>
void flood(const std::vector<std::uint8_t>& inside, int w, int h, std::vector<std::uint8_t>& visited, int seed,
           std::vector<std::int32_t>& stack, F&& onPixel) {
    stack.clear();
    visited[std::size_t(seed)] = 1;
    stack.push_back(seed);
    while (!stack.empty()) {
        const int p = stack.back();
        stack.pop_back();
        onPixel(p);
        const int px = p % w, py = p / w;
        for (int dy = -1; dy <= 1; ++dy)
            for (int dx = -1; dx <= 1; ++dx) {
                const int nx = px + dx, ny = py + dy;
                if ((dx == 0 && dy == 0) || nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
                const std::size_t q = at(nx, ny, w);
                if (inside[q] && !visited[q]) {
                    visited[q] = 1;
                    stack.push_back(int(q));
                }
            }
    }
}

// Keeps only the largest shape of `inside` (the first one in scan order on a tie); returns how many other shapes there were.
int keep_largest(std::vector<std::uint8_t>& inside, int w, int h) {
    std::vector<std::uint8_t> seen(inside.size(), 0);
    std::vector<std::int32_t> stack;
    std::size_t bestSize = 0;
    int bestSeed = -1, shapes = 0;
    for (std::size_t i = 0; i < inside.size(); ++i) {
        if (!inside[i] || seen[i]) continue;
        std::size_t size = 0;
        flood(inside, w, h, seen, int(i), stack, [&](int) { ++size; });
        ++shapes;
        if (size > bestSize) {
            bestSize = size;
            bestSeed = int(i);
        }
    }
    if (bestSeed < 0) return 0;
    std::vector<std::uint8_t> kept(inside.size(), 0);
    flood(inside, w, h, kept, bestSeed, stack, [](int) {});
    inside = std::move(kept);
    return shapes - 1;
}

int channel_distance(const std::uint8_t* px, const std::array<int, 3>& bg) {
    return std::max({std::abs(int(px[0]) - bg[0]), std::abs(int(px[1]) - bg[1]), std::abs(int(px[2]) - bg[2])});
}

// ---- aligning --------------------------------------------------------------------------------------------------------------

int scaled_width(const Box& b, int height) {
    const std::int64_t num = std::int64_t(b.width()) * height + b.height() / 2;
    return int(std::max<std::int64_t>(1, num / b.height()));
}

// `m` inside the frame: its bounding box scaled to `height` pixels tall and `scaledW` wide, its top at the margin and its left at
// `offX`. Each frame pixel is nine samples of the source, a majority decides: integer arithmetic only.
std::vector<std::uint8_t> align_mask(const SilhouetteMask& m, const Box& b, int fw, int fh, int height, int offX,
                                     int scaledW) {
    std::vector<std::uint8_t> out(std::size_t(fw) * std::size_t(fh), 0);
    const std::int64_t bw = b.width(), bh = b.height();
    for (int cy = kMargin; cy < kMargin + height; ++cy) {
        for (int cx = offX; cx < offX + scaledW; ++cx) {
            int hits = 0;
            for (int j = 0; j < 3; ++j) {
                const int sy =
                    b.y0 + int(((std::int64_t(cy - kMargin) * 6 + 2 * j + 1) * bh) / (6 * std::int64_t(height)));
                for (int i = 0; i < 3; ++i) {
                    const int sx =
                        b.x0 + int(((std::int64_t(cx - offX) * 6 + 2 * i + 1) * bw) / (6 * std::int64_t(scaledW)));
                    hits += m.inside[at(sx, sy, m.width)] != 0;
                }
            }
            if (hits >= 5) out[at(cx, cy, fw)] = 1;
        }
    }
    return out;
}

// ---- outlines --------------------------------------------------------------------------------------------------------------

// The pixels of a shape that touch the outside (4 neighbours; the edge of the frame is outside).
std::vector<std::uint8_t> outline_of(const std::vector<std::uint8_t>& m, int w, int h) {
    std::vector<std::uint8_t> out(m.size(), 0);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            if (!m[at(x, y, w)]) continue;
            const bool edge = x == 0 || y == 0 || x == w - 1 || y == h - 1 || !m[at(x - 1, y, w)] ||
                              !m[at(x + 1, y, w)] || !m[at(x, y - 1, w)] || !m[at(x, y + 1, w)];
            out[at(x, y, w)] = std::uint8_t(edge ? 1 : 0);
        }
    return out;
}

// For every pixel, the index of the nearest outline pixel (squared Euclidean distance, exact; the lower x wins a tie): a column
// pass, then the lower envelope of parabolas along each row.
std::vector<std::int32_t> nearest_outline(const std::vector<std::uint8_t>& outline, int w, int h) {
    const std::size_t n = std::size_t(w) * std::size_t(h);
    std::vector<std::int32_t> colRow(n, -1);
    std::vector<double> f(n, kInf);
    for (int x = 0; x < w; ++x) {
        int last = -1;
        for (int y = 0; y < h; ++y) {
            if (outline[at(x, y, w)]) last = y;
            if (last >= 0) {
                colRow[at(x, y, w)] = last;
                f[at(x, y, w)] = double(y - last) * double(y - last);
            }
        }
        int next = -1;
        for (int y = h - 1; y >= 0; --y) {
            if (outline[at(x, y, w)]) next = y;
            if (next >= 0) {
                const double d = double(next - y) * double(next - y);
                if (d < f[at(x, y, w)]) {
                    f[at(x, y, w)] = d;
                    colRow[at(x, y, w)] = next;
                }
            }
        }
    }
    std::vector<std::int32_t> nearest(n, -1);
    std::vector<int> v(std::size_t(w) + 1);
    std::vector<double> z(std::size_t(w) + 2);
    for (int y = 0; y < h; ++y) {
        const double* row = &f[at(0, y, w)];
        auto cut = [&](int q, int p) {
            return ((row[q] + double(q) * q) - (row[p] + double(p) * p)) / (2.0 * q - 2.0 * p);
        };
        int k = -1;
        for (int q = 0; q < w; ++q) {
            if (row[q] >= kInf) continue;
            if (k < 0) {
                k = 0;
                v[0] = q;
                z[0] = -kInf;
                z[1] = kInf;
                continue;
            }
            double s = cut(q, v[std::size_t(k)]);
            while (s <= z[std::size_t(k)]) {
                --k;
                s = cut(q, v[std::size_t(k)]);
            }
            ++k;
            v[std::size_t(k)] = q;
            z[std::size_t(k)] = s;
            z[std::size_t(k) + 1] = kInf;
        }
        if (k < 0) continue;
        int j = 0;
        for (int x = 0; x < w; ++x) {
            while (z[std::size_t(j) + 1] < x) ++j;
            const int q = v[std::size_t(j)];
            nearest[at(x, y, w)] = colRow[at(q, y, w)] * w + q;
        }
    }
    return nearest;
}

// Box blur of radius r (edge pixels repeat), along one axis.
std::vector<double> blur_axis(const std::vector<double>& src, int w, int h, int r, bool alongX) {
    std::vector<double> out(src.size(), 0);
    const int len = alongX ? w : h, lines = alongX ? h : w;
    const double norm = 1.0 / double(2 * r + 1);
    for (int line = 0; line < lines; ++line)
        for (int i = 0; i < len; ++i) {
            double sum = 0;
            for (int d = -r; d <= r; ++d) {
                const int j = std::clamp(i + d, 0, len - 1);
                sum += alongX ? src[at(j, line, w)] : src[at(line, j, w)];
            }
            out[alongX ? at(i, line, w) : at(line, i, w)] = sum * norm;
        }
    return out;
}

struct Normals {
    std::vector<double> nx, ny;  // the unit direction pointing out of the shape; (0, 0) where there is none
};

// The outward direction of the outline at every pixel: the negated gradient of the shape blurred twice.
Normals outline_normals(const std::vector<std::uint8_t>& m, int w, int h, int radius) {
    std::vector<double> field(m.size());
    for (std::size_t i = 0; i < m.size(); ++i) field[i] = m[i] ? 1.0 : 0.0;
    for (int pass = 0; pass < 2; ++pass) {
        field = blur_axis(field, w, h, radius, true);
        field = blur_axis(field, w, h, radius, false);
    }
    Normals out;
    out.nx.assign(m.size(), 0);
    out.ny.assign(m.size(), 0);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            const double gx = field[at(std::min(x + 1, w - 1), y, w)] - field[at(std::max(x - 1, 0), y, w)];
            const double gy = field[at(x, std::min(y + 1, h - 1), w)] - field[at(x, std::max(y - 1, 0), w)];
            const double len = std::sqrt(gx * gx + gy * gy);
            if (len < 1e-9) continue;
            out.nx[at(x, y, w)] = -gx / len;
            out.ny[at(x, y, w)] = -gy / len;
        }
    return out;
}

constexpr double kRadiansToDegrees = 57.29577951308232;

}  // namespace

// ---- the model's silhouette ------------------------------------------------------------------------------------------------

SilhouetteMask model_silhouette(const std::vector<ModelViewItem>& items, const ModelViewOptions& options) {
    std::vector<ModelViewItem> flat = items;
    for (ModelViewItem& item : flat) {
        item.flat = true;  // one colour, so any pixel that is not the black background is a triangle's
        item.flatColor = Color{1, 1, 1, 1};
        item.wire = false;
        item.highlightPart.clear();
    }
    ModelViewOptions o = options;
    o.shaded = true;
    o.wireframe = false;
    o.ground = false;
    o.supersample = 1;
    o.background = Color{0, 0, 0, 1};
    const Image img = render_model_view(flat, o);
    SilhouetteMask mask;
    mask.width = img.width;
    mask.height = img.height;
    mask.inside.assign(std::size_t(img.width) * std::size_t(img.height), 0);
    for (std::size_t i = 0; i < mask.inside.size(); ++i)
        mask.inside[i] = std::uint8_t((img.rgba[i * 4] | img.rgba[i * 4 + 1] | img.rgba[i * 4 + 2]) != 0 ? 1 : 0);
    return mask;
}

// ---- the reference's silhouette --------------------------------------------------------------------------------------------

ReferenceSilhouette reference_silhouette(const Image& picture) {
    ReferenceSilhouette r;
    const int w = picture.width, h = picture.height;
    if (w <= 0 || h <= 0 || picture.rgba.size() < std::size_t(w) * std::size_t(h) * 4) {
        r.reason = "the picture is empty.";
        return r;
    }
    const std::uint8_t* px = picture.rgba.data();
    // The alpha channel rules only when a real share of the picture is transparent (alpha under 128, the shape's own threshold):
    // an opaque picture on a flat background with a few soft edge pixels is read by its background colour.
    std::size_t clear = 0, clearBorder = 0, borderCount = 0;
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            const bool onBorder = x == 0 || y == 0 || x == w - 1 || y == h - 1;
            const bool isClear = px[at(x, y, w) * 4 + 3] < 128;
            clear += isClear;
            borderCount += onBorder;
            clearBorder += onBorder && isClear;
        }
    const bool hasAlpha = clear * 100 >= std::size_t(w) * std::size_t(h) || clearBorder * 100 >= borderCount;
    r.source = hasAlpha ? "alpha" : "background";
    if (!hasAlpha) {
        std::vector<int> channel[3];
        std::size_t border = 0;
        auto forBorder = [&](auto&& f) {
            for (int x = 0; x < w; ++x) {
                f(x, 0);
                if (h > 1) f(x, h - 1);
            }
            for (int y = 1; y < h - 1; ++y) {
                f(0, y);
                if (w > 1) f(w - 1, y);
            }
        };
        forBorder([&](int x, int y) {
            const std::uint8_t* p = px + at(x, y, w) * 4;
            for (int c = 0; c < 3; ++c) channel[c].push_back(p[c]);
            ++border;
        });
        for (int c = 0; c < 3; ++c) {
            auto mid = channel[c].begin() + std::ptrdiff_t(channel[c].size() / 2);
            std::nth_element(channel[c].begin(), mid, channel[c].end());
            r.background[std::size_t(c)] = *mid;
        }
        std::size_t differing = 0;
        forBorder([&](int x, int y) {
            differing += channel_distance(px + at(x, y, w) * 4, r.background) > kReferenceBackgroundTolerance;
        });
        if (differing * 4 > border) {
            r.reason = std::format("the picture's border is not a flat colour ({} of {} border pixels differ from the "
                                   "median #{:02x}{:02x}{:02x} by more than {} levels), so the background cannot be "
                                   "told from the shape. Either the background is not flat, or the shape is cropped so "
                                   "tight that it touches more than a quarter of the border. Leave a margin of flat "
                                   "background around the shape, or give a picture with a transparent background "
                                   "(alpha).",
                                   differing, border, r.background[0], r.background[1], r.background[2],
                                   kReferenceBackgroundTolerance);
            return r;
        }
    }
    auto isShape = [&](int x, int y) {
        const std::uint8_t* p = px + at(x, y, w) * 4;
        return hasAlpha ? p[3] >= 128 : channel_distance(p, r.background) > kReferenceBackgroundTolerance;
    };

    // A large picture is analysed reduced by a whole factor, so the cost does not grow with it.
    const int longest = std::max(w, h);
    r.reducedBy = std::max(1, (longest + kReferenceMaxSide - 1) / kReferenceMaxSide);
    const int k = r.reducedBy;
    r.mask.width = (w + k - 1) / k;
    r.mask.height = (h + k - 1) / k;
    r.mask.inside.assign(std::size_t(r.mask.width) * std::size_t(r.mask.height), 0);
    for (int cy = 0; cy < r.mask.height; ++cy)
        for (int cx = 0; cx < r.mask.width; ++cx) {
            const int x1 = std::min(w, (cx + 1) * k), y1 = std::min(h, (cy + 1) * k);
            int shape = 0;
            for (int y = cy * k; y < y1; ++y)
                for (int x = cx * k; x < x1; ++x) shape += isShape(x, y);
            const int area = (x1 - cx * k) * (y1 - cy * k);
            r.mask.inside[at(cx, cy, r.mask.width)] = std::uint8_t(shape * 2 >= area ? 1 : 0);
        }
    if (r.mask.count() == 0) {
        r.reason =
            hasAlpha ? "the picture has no shape: every pixel is transparent (alpha under 128)."
                     : std::format("the picture has no shape: every pixel is the background colour #{:02x}{:02x}{:02x} "
                                   "(taken from its border, within {} levels).",
                                   r.background[0], r.background[1], r.background[2], kReferenceBackgroundTolerance);
        return r;
    }
    r.otherShapes = keep_largest(r.mask.inside, r.mask.width, r.mask.height);
    r.coverage = double(r.mask.count()) / double(r.mask.inside.size());
    if (r.coverage >= kReferenceMaxCoverage) {
        r.reason = std::format("the shape covers {:.1f}% of the picture, so there is no background around it to tell "
                               "the shape from (a tight crop, or a picture that is all shape). Leave a margin of flat "
                               "background or of transparency around the shape.",
                               r.coverage * 100.0);
        r.mask = SilhouetteMask{};
        return r;
    }
    r.measured = true;
    return r;
}

// ---- measuring -------------------------------------------------------------------------------------------------------------

std::vector<ModelCompareBand> default_model_compare_bands() {
    return {{"head", 0.0, 0.20}, {"upper", 0.20, 0.55}, {"lower", 0.55, 0.85}, {"feet", 0.85, 1.0}};
}

ModelCompareResult compare_silhouettes(const SilhouetteMask& model, const SilhouetteMask& reference,
                                       const std::vector<ModelCompareBand>& bands) {
    ModelCompareResult r;
    const Box mb = bounds_of(model), rb = bounds_of(reference);
    if (mb.valid) r.modelBox = {mb.x0, mb.y0, mb.width(), mb.height()};
    if (rb.valid) r.referenceBox = {rb.x0, rb.y0, rb.width(), rb.height()};
    if (!mb.valid && !rb.valid) {
        r.reason = "neither the model nor the reference has a shape.";
        return r;
    }

    // The common height, lowered when a very wide shape would make the frame wider than kMaxFrameWidth.
    int height = kCommonHeight;
    auto widest = [&](int hgt) {
        return std::max(mb.valid ? scaled_width(mb, hgt) : 0, rb.valid ? scaled_width(rb, hgt) : 0);
    };
    if (widest(height) > kMaxFrameWidth)
        height = int(std::max<std::int64_t>(16, std::int64_t(kCommonHeight) * kMaxFrameWidth / widest(height)));
    const int maxWidth = widest(height);
    const int fw = maxWidth + 2 * kMargin, fh = height + 2 * kMargin;
    r.commonHeight = height;
    r.frameWidth = fw;
    r.frameHeight = fh;
    r.frameMargin = kMargin;

    std::vector<std::uint8_t> m(std::size_t(fw) * std::size_t(fh), 0), f(m.size(), 0);
    if (mb.valid) {
        const int sw = scaled_width(mb, height);
        m = align_mask(model, mb, fw, fh, height, kMargin + (maxWidth - sw) / 2, sw);
        r.modelScale = double(height) / double(mb.height());
    }
    if (rb.valid) {
        const int sw = scaled_width(rb, height);
        f = align_mask(reference, rb, fw, fh, height, kMargin + (maxWidth - sw) / 2, sw);
        r.referenceScale = double(height) / double(rb.height());
    }
    r.cells.assign(m.size(), 0);
    for (std::size_t i = 0; i < m.size(); ++i) r.cells[i] = std::uint8_t(m[i] && f[i] ? 1 : m[i] ? 2 : f[i] ? 3 : 0);
    if (!mb.valid || !rb.valid) {
        r.reason = mb.valid
                       ? "the reference picture has no shape, so there is nothing to compare the model with."
                       : "the model renders nothing from this view, so there is nothing to compare the reference with.";
        return r;
    }
    r.complete = true;

    std::size_t both = 0, modelOnly = 0, referenceOnly = 0;
    for (std::uint8_t c : r.cells) {
        both += c == 1;
        modelOnly += c == 2;
        referenceOnly += c == 3;
    }
    const double unionCount = double(both + modelOnly + referenceOnly);
    r.overlap = double(both) / unionCount;
    r.modelOnly = double(modelOnly) / unionCount;
    r.referenceOnly = double(referenceOnly) / unionCount;

    // The outlines: distances and directions in both ways.
    const std::vector<std::uint8_t> mo = outline_of(m, fw, fh), fo = outline_of(f, fw, fh);
    const std::vector<std::int32_t> nearToM = nearest_outline(mo, fw, fh), nearToF = nearest_outline(fo, fw, fh);
    const int blurRadius = std::max(2, height / 64);
    const Normals mn = outline_normals(m, fw, fh, blurRadius), fn = outline_normals(f, fw, fh, blurRadius);

    struct Band {
        int y0 = 0, y1 = 0;
        double angleSum = 0;
        long angleCount = 0;
    };
    std::vector<Band> sums(bands.size());
    for (std::size_t b = 0; b < bands.size(); ++b) {
        const double from = std::clamp(bands[b].from, 0.0, 1.0), to = std::clamp(bands[b].to, 0.0, 1.0);
        sums[b].y0 = kMargin + int(std::lround(from * height));
        sums[b].y1 = kMargin + int(std::lround(to * height));
    }
    double distSum[2] = {0, 0}, distMax = 0;
    long distCount[2] = {0, 0};
    // `own` outline pixels look for the nearest pixel of `other`.
    auto walk = [&](int side, const std::vector<std::uint8_t>& own, const std::vector<std::int32_t>& nearestOther,
                    const Normals& ownN, const Normals& otherN) {
        for (int y = 0; y < fh; ++y)
            for (int x = 0; x < fw; ++x) {
                const std::size_t i = at(x, y, fw);
                if (!own[i]) continue;
                const std::int32_t j = nearestOther[i];
                if (j < 0) continue;
                const double dx = double(j % fw - x), dy = double(j / fw - y);
                const double d = std::sqrt(dx * dx + dy * dy);
                distSum[side] += d;
                ++distCount[side];
                distMax = std::max(distMax, d);
                const std::size_t oj = std::size_t(j);
                if (ownN.nx[i] == 0 && ownN.ny[i] == 0) continue;
                if (otherN.nx[oj] == 0 && otherN.ny[oj] == 0) continue;
                const double dot = ownN.nx[i] * otherN.nx[oj] + ownN.ny[i] * otherN.ny[oj];
                const double angle = std::acos(std::clamp(dot, -1.0, 1.0)) * kRadiansToDegrees;
                for (Band& band : sums)
                    if (y >= band.y0 && y < band.y1) {
                        band.angleSum += angle;
                        ++band.angleCount;
                    }
            }
    };
    walk(0, mo, nearToF, mn, fn);
    walk(1, fo, nearToM, fn, mn);
    const double meanM = distCount[0] > 0 ? distSum[0] / double(distCount[0]) : 0,
                 meanF = distCount[1] > 0 ? distSum[1] / double(distCount[1]) : 0;
    r.meanDistance = (meanM + meanF) * 0.5 / double(height);
    r.maxDistance = distMax / double(height);

    for (std::size_t b = 0; b < bands.size(); ++b) {
        ModelCompareRegion region;
        region.name = bands[b].name;
        region.from = std::clamp(bands[b].from, 0.0, 1.0);
        region.to = std::clamp(bands[b].to, 0.0, 1.0);
        std::size_t bothIn = 0, anyIn = 0;
        for (int y = sums[b].y0; y < sums[b].y1; ++y)
            for (int x = 0; x < fw; ++x) {
                const std::uint8_t c = r.cells[at(x, y, fw)];
                bothIn += c == 1;
                anyIn += c != 0;
            }
        if (anyIn > 0) {
            region.measured = true;
            region.overlap = double(bothIn) / double(anyIn);
            region.angleMeasured = sums[b].angleCount > 0;
            region.contourAngleDeg = region.angleMeasured ? sums[b].angleSum / double(sums[b].angleCount) : 0;
        }
        r.regions.push_back(region);
    }
    return r;
}

}  // namespace fa
