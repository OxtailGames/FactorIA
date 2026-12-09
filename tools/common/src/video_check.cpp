#include "video_check.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <limits>
#include <map>

#include "audio_mix.h"
#include "fa/audio/analysis.h"
#include "fa/core/fs.h"
#include "fa/core/image_tools.h"
#include "fa/core/strings.h"

namespace fa::video_check {

namespace {

// ---- The stores -----------------------------------------------------------------------------------------------------
//
// One table. Margins are fractions of the frame (left, top, right, bottom). The two rows marked `published` follow a published
// standard: the broadcast safe areas (action 93 % of the picture, titles 90 %: 3.5 % and 5 % on every side, as the broadcast
// recommendations that have defined "safe area" for decades give them) and the broadcast loudness target of -23 LUFS with a
// true peak of at most -1 dBTP (EBU R128). Every other number is a CONVENTION: a careful general value for what that kind of
// player draws over the picture (a control bar along the bottom, a title along the top, the buttons down the side of a phone
// player), chosen so that text inside it is clear of those overlays. Stores publish listing rules (sizes, durations, length)
// and not safe margins for a video, so check the store's own page before relying on a number marked as a convention.
//   viewHeight  the height in pixels the video is usually seen at (a page's embedded player is small, a phone is tall): text
//               that is readable at the video's own size is not always readable there.
//   targetLufs  where the soundtrack should sit. -14 is where web video platforms that normalise loudness settle; they turn a
//               louder video down and leave a quieter one alone. -16 is the usual level for stores that play a video
//               without normalising it. Both are conventions.
constexpr StoreTarget kStores[] = {
    {"youtube",
     "YouTube",
     {0.05, 0.05, 0.05, 0.08},
     {0.035, 0.035, 0.035, 0.035},
     720,
     -14.0,
     false,
     false,
     "title and action margins of the broadcast safe areas, with a taller bottom margin for the player's control bar; "
     "-14 LUFS is the level the platform normalises to (a convention for a trailer)"},
    {"steam",
     "Steam store page",
     {0.05, 0.05, 0.05, 0.10},
     {0.035, 0.035, 0.035, 0.05},
     360,
     -16.0,
     false,
     false,
     "convention: the store page plays the trailer in a small player with a control bar, so the margins are the "
     "broadcast ones with a taller bottom"},
    {"app_store",
     "App Store preview",
     {0.06, 0.06, 0.06, 0.06},
     {0.04, 0.04, 0.04, 0.04},
     720,
     -16.0,
     false,
     false,
     "convention: previews play full screen on a phone or tablet with rounded corners, so every side keeps a margin"},
    {"google_play",
     "Google Play listing",
     {0.05, 0.05, 0.05, 0.12},
     {0.035, 0.035, 0.035, 0.06},
     360,
     -14.0,
     false,
     false,
     "convention: the promo video plays in an embedded player whose control bar covers the bottom edge"},
    {"tiktok",
     "TikTok and Reels (vertical)",
     {0.06, 0.10, 0.17, 0.20},
     {0.035, 0.06, 0.12, 0.14},
     1280,
     -14.0,
     true,
     false,
     "convention: vertical short-video players draw a caption block along the bottom and a column of buttons along the "
     "right edge; the numbers are the common ones, and the apps move them from version to version"},
    {"vertical",
     "vertical short video",
     {0.06, 0.10, 0.17, 0.20},
     {0.035, 0.06, 0.12, 0.14},
     1280,
     -14.0,
     true,
     false,
     "the same margins as tiktok, for any vertical short-video service"},
    {"broadcast",
     "broadcast television",
     {0.05, 0.05, 0.05, 0.05},
     {0.035, 0.035, 0.035, 0.035},
     1080,
     -23.0,
     false,
     true,
     "the broadcast safe areas (action 93 %, titles 90 %) and the loudness target of EBU R128 (-23 LUFS)"},
};

double round_to(double v, int digits) {
    const double k = std::pow(10.0, digits);
    return std::round(v * k) / k;
}
std::string num(double v, int digits = 1) {
    char buf[64];
    std::snprintf(buf, sizeof buf, "%.*f", digits, v);
    return buf;
}
std::string seconds_text(double s) { return num(s, 1) + " s"; }
std::string percent(double fraction) { return num(fraction * 100.0, 1) + " %"; }
std::string rgb_text(const std::uint8_t* c) {
    return "rgb(" + std::to_string(int(c[0])) + ", " + std::to_string(int(c[1])) + ", " + std::to_string(int(c[2])) +
           ")";
}

// ---- Time ranges ----------------------------------------------------------------------------------------------------

std::vector<TimeRange> subtract(TimeRange r, std::vector<TimeRange> cuts) {
    std::sort(cuts.begin(), cuts.end(), [](const TimeRange& a, const TimeRange& b) { return a.t0 < b.t0; });
    std::vector<TimeRange> out;
    double at = r.t0;
    for (const TimeRange& c : cuts) {
        if (c.t1 <= at || c.t0 >= r.t1) continue;
        if (c.t0 > at) out.push_back({at, c.t0});
        at = std::max(at, c.t1);
    }
    if (at < r.t1) out.push_back({at, r.t1});
    return out;
}

// ---- Pictures ------------------------------------------------------------------------------------------------------

bool picture_ok(const Image& im) {
    return im.width > 0 && im.height > 0 && im.rgba.size() >= std::size_t(im.width) * std::size_t(im.height) * 4;
}

constexpr int kGridW = 64, kGridH = 36;
struct Signature {
    std::array<float, kGridW * kGridH> cells{};
    double mean = 0, max = 0;
};

// The luminance of a 64 x 36 grid: nine samples inside each cell, so it costs the same for any picture size.
Signature signature_of(const Image& im) {
    Signature s;
    double sum = 0;
    for (int gy = 0; gy < kGridH; ++gy) {
        const int y0 = int(std::int64_t(gy) * im.height / kGridH),
                  y1 = std::max(y0 + 1, int(std::int64_t(gy + 1) * im.height / kGridH));
        for (int gx = 0; gx < kGridW; ++gx) {
            const int x0 = int(std::int64_t(gx) * im.width / kGridW),
                      x1 = std::max(x0 + 1, int(std::int64_t(gx + 1) * im.width / kGridW));
            double acc = 0;
            for (int ky = 0; ky < 3; ++ky)
                for (int kx = 0; kx < 3; ++kx) {
                    const int x = std::min(im.width - 1, x0 + (x1 - x0) * (2 * kx + 1) / 6);
                    const int y = std::min(im.height - 1, y0 + (y1 - y0) * (2 * ky + 1) / 6);
                    acc += luminance01(&im.rgba[(std::size_t(y) * std::size_t(im.width) + std::size_t(x)) * 4]);
                }
            const float v = float(acc / 9.0);
            s.cells[std::size_t(gy * kGridW + gx)] = v;
            sum += v;
            s.max = std::max<double>(s.max, v);
        }
    }
    s.mean = sum / double(kGridW * kGridH);
    return s;
}

double signature_diff(const Signature& a, const Signature& b) {
    double d = 0;
    for (std::size_t i = 0; i < a.cells.size(); ++i) d += std::fabs(double(a.cells[i]) - double(b.cells[i]));
    return d / double(a.cells.size());
}

double rect_area(const PixelRect& r) { return double(std::max(0, r.w)) * double(std::max(0, r.h)); }
double iou(const PixelRect& a, const PixelRect& b) {
    const int x0 = std::max(a.x, b.x), y0 = std::max(a.y, b.y), x1 = std::min(a.x + a.w, b.x + b.w),
              y1 = std::min(a.y + a.h, b.y + b.h);
    if (x1 <= x0 || y1 <= y0) return 0;
    const double inter = double(x1 - x0) * double(y1 - y0);
    return inter / (rect_area(a) + rect_area(b) - inter);
}

}  // namespace

// ---- Text -------------------------------------------------------------------------------------------------------------

std::vector<PixelRect> detect_text_regions(const Image& im) {
    std::vector<PixelRect> out;
    if (!picture_ok(im)) return out;
    const int f = std::max(1, (std::max(im.width, im.height) + 1279) / 1280);
    const int w = im.width / f, h = im.height / f;
    if (w < 32 || h < 32) return out;

    // Luminance of f x f blocks (weights 54, 183, 19 of 256), 0..255.
    std::vector<float> L(std::size_t(w) * std::size_t(h));
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            std::uint32_t sum = 0;
            for (int ky = 0; ky < f; ++ky)
                for (int kx = 0; kx < f; ++kx) {
                    const std::uint8_t* p =
                        &im.rgba[(std::size_t(y * f + ky) * std::size_t(im.width) + std::size_t(x * f + kx)) * 4];
                    sum += 54u * p[0] + 183u * p[1] + 19u * p[2];
                }
            L[std::size_t(y) * std::size_t(w) + std::size_t(x)] = float(sum) / float(256 * f * f);
        }

    // Edges: a luminance step of at least 8 within two pixels, horizontally or vertically.
    constexpr float kEdge = 8.0f;
    std::vector<std::uint8_t> edge(L.size(), 0);
    for (int y = 1; y < h - 1; ++y)
        for (int x = 1; x < w - 1; ++x) {
            const std::size_t i = std::size_t(y) * std::size_t(w) + std::size_t(x);
            const float gx = std::fabs(L[i + 1] - L[i - 1]),
                        gy = std::fabs(L[i + std::size_t(w)] - L[i - std::size_t(w)]);
            edge[i] = std::max(gx, gy) >= kEdge ? 1 : 0;
        }
    // Summed-area table of the edges: the edge count of any rectangle in four reads.
    const std::size_t sw = std::size_t(w) + 1;
    std::vector<std::int32_t> sat(sw * (std::size_t(h) + 1), 0);
    for (int y = 0; y < h; ++y) {
        std::int32_t row = 0;
        for (int x = 0; x < w; ++x) {
            row += edge[std::size_t(y) * std::size_t(w) + std::size_t(x)];
            sat[std::size_t(y + 1) * sw + std::size_t(x + 1)] = sat[std::size_t(y) * sw + std::size_t(x + 1)] + row;
        }
    }
    auto edges_in = [&](int x0, int y0, int x1, int y1) {  // [x0, x1) x [y0, y1), clipped to the picture
        x0 = std::clamp(x0, 0, w);
        x1 = std::clamp(x1, 0, w);
        y0 = std::clamp(y0, 0, h);
        y1 = std::clamp(y1, 0, h);
        if (x1 <= x0 || y1 <= y0) return 0;
        return int(sat[std::size_t(y1) * sw + std::size_t(x1)] - sat[std::size_t(y0) * sw + std::size_t(x1)] -
                   sat[std::size_t(y1) * sw + std::size_t(x0)] + sat[std::size_t(y0) * sw + std::size_t(x0)]);
    };

    // Join the edges of one line of text: within a row, edge pixels closer than 3 % of the picture's height (letter and word
    // spacing of text a few percent high) are joined.
    const int gapMax = std::max(3, int(std::lround(0.03 * h)));
    std::vector<std::uint8_t> joined(L.size(), 0);
    for (int y = 0; y < h; ++y) {
        int last = -1;
        for (int x = 0; x < w; ++x) {
            const std::size_t i = std::size_t(y) * std::size_t(w) + std::size_t(x);
            if (!edge[i]) continue;
            if (last >= 0 && x - last - 1 <= gapMax)
                for (int k = last; k < x; ++k) joined[std::size_t(y) * std::size_t(w) + std::size_t(k)] = 1;
            joined[i] = 1;
            last = x;
        }
    }
    // Connected components (4-neighbours) of the joined mask.
    std::vector<int> label(L.size(), 0), parent(1, 0);
    auto root = [&](int a) {
        while (parent[std::size_t(a)] != a) {
            parent[std::size_t(a)] = parent[std::size_t(parent[std::size_t(a)])];
            a = parent[std::size_t(a)];
        }
        return a;
    };
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            const std::size_t i = std::size_t(y) * std::size_t(w) + std::size_t(x);
            if (!joined[i]) continue;
            const int up = y > 0 ? label[i - std::size_t(w)] : 0, left = x > 0 ? label[i - 1] : 0;
            if (!up && !left) {
                parent.push_back(int(parent.size()));
                label[i] = int(parent.size()) - 1;
            } else if (up && left) {
                const int a = root(up), b = root(left);
                parent[std::size_t(std::max(a, b))] = std::min(a, b);
                label[i] = std::min(a, b);
            } else {
                label[i] = up ? up : left;
            }
        }
    struct Box {
        int x0 = std::numeric_limits<int>::max(), y0 = std::numeric_limits<int>::max(), x1 = -1, y1 = -1;
    };
    std::vector<Box> boxes(parent.size());
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            const int l = label[std::size_t(y) * std::size_t(w) + std::size_t(x)];
            if (!l) continue;
            Box& b = boxes[std::size_t(root(l))];
            b.x0 = std::min(b.x0, x);
            b.y0 = std::min(b.y0, y);
            b.x1 = std::max(b.x1, x);
            b.y1 = std::max(b.y1, y);
        }

    // The words of one line are separate components: boxes that overlap in height and are closer than 0.9 of a line apart are
    // one line. Only boxes tall enough to be letters take part, at most 200 of them (in the order of the picture), so the
    // work is a fixed count.
    const int minH = std::max(5, int(std::lround(0.007 * h))), maxH = int(0.15 * h);
    std::vector<Box> lines;
    for (const Box& b : boxes) {
        if (b.x1 < 0 || b.y1 - b.y0 + 1 < minH || b.y1 - b.y0 + 1 > maxH) continue;
        if (lines.size() >= 200) break;
        lines.push_back(b);
    }
    for (bool merged = true; merged;) {
        merged = false;
        for (std::size_t a = 0; a < lines.size() && !merged; ++a)
            for (std::size_t c = a + 1; c < lines.size() && !merged; ++c) {
                Box& p = lines[a];
                const Box& q = lines[c];
                const int hp = p.y1 - p.y0 + 1, hq = q.y1 - q.y0 + 1;
                const int overlap = std::min(p.y1, q.y1) - std::max(p.y0, q.y0) + 1;
                const int gap = std::max(p.x0, q.x0) - std::min(p.x1, q.x1) - 1;
                if (overlap < std::min(hp, hq) / 2 || gap > int(0.9 * std::max(hp, hq))) continue;
                p.x0 = std::min(p.x0, q.x0);
                p.y0 = std::min(p.y0, q.y0);
                p.x1 = std::max(p.x1, q.x1);
                p.y1 = std::max(p.y1, q.y1);
                lines.erase(lines.begin() + std::ptrdiff_t(c));
                merged = true;
            }
    }
    // What counts as a line of text: 0.7 % to 15 % of the picture high, at least 1.3 times as wide as high, 6 to 60 % of its
    // box covered by edges, edges in most of its rows, about as many strokes across a row as a line of letters has, and a
    // calmer surrounding (a texture has edges on every side, a line of text sits on a plain or soft background).
    for (const Box& b : lines) {
        const int bw = b.x1 - b.x0 + 1, bh = b.y1 - b.y0 + 1;
        if (bh < minH || bh > maxH || double(bw) < 1.3 * bh) continue;
        const int count = edges_in(b.x0, b.y0, b.x1 + 1, b.y1 + 1);
        const double density = double(count) / (double(bw) * double(bh));
        if (density < 0.06 || density > 0.6) continue;
        int rowsWithEdges = 0;
        std::int64_t runs = 0;
        for (int y = b.y0; y <= b.y1; ++y) {
            bool in = false, any = false;
            for (int x = b.x0; x <= b.x1; ++x) {
                const bool e = edge[std::size_t(y) * std::size_t(w) + std::size_t(x)] != 0;
                if (e && !in) ++runs;
                in = e;
                any = any || e;
            }
            rowsWithEdges += any ? 1 : 0;
        }
        if (double(rowsWithEdges) < 0.7 * bh) continue;
        if (double(runs) / double(bh) < 0.35 * double(bw) / double(bh)) continue;
        const int ring = std::max(2, bh / 2);
        const int outer = edges_in(b.x0 - ring, b.y0 - ring, b.x1 + 1 + ring, b.y1 + 1 + ring) - count;
        const int outerX0 = std::clamp(b.x0 - ring, 0, w), outerY0 = std::clamp(b.y0 - ring, 0, h);
        const int outerX1 = std::clamp(b.x1 + 1 + ring, 0, w), outerY1 = std::clamp(b.y1 + 1 + ring, 0, h);
        const double ringArea = double(outerX1 - outerX0) * double(outerY1 - outerY0) - double(bw) * double(bh);
        if (ringArea > 0 && double(outer) / ringArea > 0.5 * density) continue;
        PixelRect r;
        r.x = std::max(0, b.x0 * f - 1);
        r.y = std::max(0, b.y0 * f - 1);
        r.w = std::min(im.width - r.x, bw * f + 2);
        r.h = std::min(im.height - r.y, bh * f + 2);
        out.push_back(r);
    }
    std::sort(out.begin(), out.end(),
              [](const PixelRect& a, const PixelRect& b) { return a.y != b.y ? a.y < b.y : a.x < b.x; });
    if (out.size() > 64) out.resize(64);
    return out;
}

ContrastEstimate estimate_text_contrast(const Image& im, const PixelRect& rect) {
    ContrastEstimate est;
    std::memset(est.text, 255, sizeof est.text);
    std::memset(est.background, 255, sizeof est.background);
    if (!picture_ok(im)) return est;
    const int x0 = std::clamp(rect.x, 0, im.width), y0 = std::clamp(rect.y, 0, im.height);
    const int x1 = std::clamp(rect.x + rect.w, 0, im.width), y1 = std::clamp(rect.y + rect.h, 0, im.height);
    if (x1 <= x0 || y1 <= y0) return est;
    // At most about 60000 pixels are looked at (a regular stride), so a full-screen rectangle costs what a line does.
    const std::int64_t area = std::int64_t(x1 - x0) * (y1 - y0);
    const int stride = std::max<int>(1, int(std::ceil(std::sqrt(double(area) / 60000.0))));
    auto at = [&](int x, int y) { return &im.rgba[(std::size_t(y) * std::size_t(im.width) + std::size_t(x)) * 4]; };
    auto luma = [&](const std::uint8_t* p) { return int((54 * int(p[0]) + 183 * int(p[1]) + 19 * int(p[2])) >> 8); };
    std::array<std::int64_t, 256> hist{};
    std::int64_t total = 0;
    int lo = 255, hi = 0;
    for (int y = y0; y < y1; y += stride)
        for (int x = x0; x < x1; x += stride) {
            const int l = luma(at(x, y));
            ++hist[std::size_t(l)];
            ++total;
            lo = std::min(lo, l);
            hi = std::max(hi, l);
        }
    // Otsu: the threshold that best separates two groups of luminance.
    double sumAll = 0;
    for (int i = 0; i < 256; ++i) sumAll += double(i) * double(hist[std::size_t(i)]);
    double best = -1, sumB = 0;
    std::int64_t wB = 0;
    int threshold = (lo + hi) / 2;
    for (int t = 0; t < 255; ++t) {
        wB += hist[std::size_t(t)];
        if (wB == 0) continue;
        const std::int64_t wF = total - wB;
        if (wF == 0) break;
        sumB += double(t) * double(hist[std::size_t(t)]);
        const double mB = sumB / double(wB), mF = (sumAll - sumB) / double(wF);
        const double between = double(wB) * double(wF) * (mB - mF) * (mB - mF);
        if (between > best) {
            best = between;
            threshold = t;
        }
    }
    if (hi - lo < 4) {  // one colour: no text can be told apart
        const std::uint8_t* p = at(x0, y0);
        std::memcpy(est.text, p, 4);
        std::memcpy(est.background, p, 4);
        est.ratio = 1.0;
        return est;
    }
    std::int64_t nLow = 0, nHigh = 0;
    double distLow = 0, distHigh = 0;
    for (int i = 0; i < 256; ++i) {
        if (i <= threshold) {
            nLow += hist[std::size_t(i)];
            distLow += double(hist[std::size_t(i)]) * double(threshold - i);
        } else {
            nHigh += hist[std::size_t(i)];
            distHigh += double(hist[std::size_t(i)]) * double(i - threshold);
        }
    }
    const bool textIsLow = nLow <= nHigh;  // the smaller group is the ink
    const double meanDistLow = nLow ? distLow / double(nLow) : 0, meanDistHigh = nHigh ? distHigh / double(nHigh) : 0;
    // The colour of each group is the mean of its pixels that are farther from the threshold than the group's average:
    // the middle of a stroke and of the backing, not the blended edge between them.
    double acc[2][3] = {};
    std::int64_t n[2] = {0, 0};
    for (int y = y0; y < y1; y += stride)
        for (int x = x0; x < x1; x += stride) {
            const std::uint8_t* p = at(x, y);
            const int l = luma(p);
            const bool low = l <= threshold;
            const double dist = low ? double(threshold - l) : double(l - threshold);
            if (dist < (low ? meanDistLow : meanDistHigh)) continue;
            const int g = low == textIsLow ? 0 : 1;  // 0 text, 1 background
            for (int c = 0; c < 3; ++c) acc[g][c] += double(p[c]);
            ++n[g];
        }
    for (int g = 0; g < 2; ++g) {
        std::uint8_t* dst = g == 0 ? est.text : est.background;
        for (int c = 0; c < 3; ++c)
            dst[c] = n[g] ? std::uint8_t(std::lround(acc[g][c] / double(n[g]))) : std::uint8_t(threshold);
        dst[3] = 255;
    }
    est.ratio = contrast_ratio(est.text, est.background);
    return est;
}

// ---- Stores ---------------------------------------------------------------------------------------------------------

std::span<const StoreTarget> store_targets() { return kStores; }

const StoreTarget* find_store_target(std::string_view id) {
    for (const StoreTarget& s : kStores)
        if (s.id == id) return &s;
    return nullptr;
}

// ---- Findings -------------------------------------------------------------------------------------------------------

Json Finding::to_json() const {
    Json j = Json::object();
    j["kind"] = kind;
    j["t0"] = t0;
    j["t1"] = t1;
    j["frame"] = frame >= 0 ? Json(frame) : Json(nullptr);
    if (rect) j["rect"] = Json{{"x", rect->x}, {"y", rect->y}, {"w", rect->w}, {"h", rect->h}};
    j["value"] = value;
    j["limit"] = limit;
    j["message"] = message;
    j["fix"] = fix;
    return j;
}

Json Report::to_json() const {
    Json j = Json::object();
    j["store"] = store;
    j["duration"] = duration;
    j["frames"] = frames;
    j["framesAnalysed"] = framesAnalysed;
    j["sampleStep"] = sampleStep;
    if (integratedLufs) j["integratedLufs"] = *integratedLufs;
    if (truePeakDb) j["truePeakDb"] = *truePeakDb;
    Json list = Json::array();
    for (const Finding& f : findings) list.push_back(f.to_json());
    j["findings"] = std::move(list);
    j["notes"] = notes;
    return j;
}

namespace {

void finish(Finding& f) {
    f.t0 = round_to(f.t0, 3);
    f.t1 = round_to(f.t1, 3);
    if (f.frame >= 0) f.frame = round_to(f.frame, 3);
    f.value = round_to(f.value, 4);
    f.limit = round_to(f.limit, 4);
}

// ---- Sound -------------------------------------------------------------------------------------------------------------

// The samples as a 16-bit PCM WAV in memory, so that the loudness and the decoding are the ones of the audio module. Only the
// first two channels are written: the audio module hears no more (a copy of six channels would cost three times the memory). The
// data is at most 2 channels x 2 bytes x what the reader allowed (the import limits' 1 GiB), so its size fits the header's 32 bits.
std::vector<std::uint8_t> wav_of(const AviAudio& a, std::uint64_t frames) {
    std::vector<std::uint8_t> b;
    const std::uint64_t channels = std::uint64_t(std::min(a.channels, 2));
    const std::uint64_t dataBytes = frames * channels * 2;
    b.reserve(std::size_t(dataBytes) + 44);
    auto u32 = [&](std::uint32_t v) {
        for (int i = 0; i < 4; ++i) b.push_back(std::uint8_t(v >> (8 * i)));
    };
    auto u16 = [&](std::uint32_t v) {
        b.push_back(std::uint8_t(v));
        b.push_back(std::uint8_t(v >> 8));
    };
    for (char c : {'R', 'I', 'F', 'F'}) b.push_back(std::uint8_t(c));
    u32(std::uint32_t(36 + dataBytes));
    for (char c : {'W', 'A', 'V', 'E', 'f', 'm', 't', ' '}) b.push_back(std::uint8_t(c));
    u32(16);
    u16(1);
    u16(std::uint32_t(channels));
    u32(std::uint32_t(a.rate));
    u32(std::uint32_t(a.rate) * std::uint32_t(channels) * 2);
    u16(std::uint32_t(channels) * 2);
    u16(16);
    for (char c : {'d', 'a', 't', 'a'}) b.push_back(std::uint8_t(c));
    u32(std::uint32_t(dataBytes));
    for (std::uint64_t f = 0; f < frames; ++f)
        for (std::uint64_t c = 0; c < channels; ++c)
            u16(std::uint16_t(a.samples[std::size_t(f * std::uint64_t(a.channels) + c)]));
    return b;
}

void check_sound(const AviAudio& pcm, const Options& o, const StoreTarget& store, Report& report) {
    if (pcm.channels < 1 || pcm.rate < 1 || pcm.frames() == 0) {
        report.notes.push_back("The recording has no sound to check.");
        return;
    }
    std::uint64_t frames = pcm.frames();
    if (o.maxAudioSeconds > 0) {  // 0 = all of it
        const std::uint64_t cap = std::uint64_t(std::min(o.maxAudioSeconds, 1e7) * double(pcm.rate));
        if (frames > cap) {
            report.notes.push_back("The sound was checked for its first " + num(o.maxAudioSeconds, 0) + " s of " +
                                   num(double(frames) / pcm.rate, 0) + " s (Options::maxAudioSeconds).");
            frames = std::max<std::uint64_t>(cap, 1);
        }
    }
    const double seconds = double(frames) / double(pcm.rate);
    Result<Loudness> loud = make_error("not measured");
    Result<DecodedAudio> decoded = make_error("not decoded");
    {
        const auto wav = wav_of(pcm, frames);  // freed before the findings are made
        loud = measure_loudness(wav, ".wav");
        decoded = decode_audio(wav, ".wav");
    }
    if (!loud || !decoded) {
        report.notes.push_back("The sound could not be analysed: " +
                               (!loud ? loud.error().message : decoded.error().message));
        return;
    }
    const std::string target = num(store.targetLufs, 0) + " LUFS";
    auto add = [&](Finding f) {
        finish(f);
        report.findings.push_back(std::move(f));
    };

    // Silent soundtrack, or its loudness against the store's target.
    const bool silent = loud->integratedLufs <= kSilentLufs + 0.05;
    if (silent) {
        Finding f;
        f.kind = "silence";
        f.t0 = 0;
        f.t1 = seconds;
        f.value = seconds;
        f.limit = o.silenceMinSeconds;
        f.message = "The sound is silent for the whole " + seconds_text(seconds) + " (nothing above -70 LUFS).";
        f.fix = "Check that the recording captured the game's sound (audio on, the buses not muted), or add music and "
                "effects before publishing.";
        add(std::move(f));
    } else {
        report.integratedLufs = round_to(loud->integratedLufs, 1);
        const double delta = loud->integratedLufs - store.targetLufs;
        if (delta > o.loudnessAbove) {
            Finding f;
            f.kind = "loudness_high";
            f.t0 = 0;
            f.t1 = seconds;
            f.value = loud->integratedLufs;
            f.limit = store.targetLufs + o.loudnessAbove;
            f.message = "The sound averages " + num(loud->integratedLufs) + " LUFS, " + num(delta) + " LU above the " +
                        target + " of " + std::string(store.label) + " (reported over " + num(o.loudnessAbove) +
                        " LU above).";
            f.fix = "Lower the master (the music and sound buses, audio.bus) by about " +
                    num(std::round(delta * 2.0) / 2.0) +
                    " dB and record again; a louder video is turned down or sounds harsh next to the others.";
            add(std::move(f));
        } else if (delta < -o.loudnessBelow) {
            Finding f;
            f.kind = "loudness_low";
            f.t0 = 0;
            f.t1 = seconds;
            f.value = loud->integratedLufs;
            f.limit = store.targetLufs - o.loudnessBelow;
            f.message = "The sound averages " + num(loud->integratedLufs) + " LUFS, " + num(-delta) + " LU under the " +
                        target + " of " + std::string(store.label) + " (reported over " + num(o.loudnessBelow) +
                        " LU under).";
            f.fix = "Raise the master (the music and sound buses, audio.bus) by about " +
                    num(std::round(-delta * 2.0) / 2.0) + " dB, keeping the peaks under " + num(o.truePeakLimitDb) +
                    " dBTP, and record again.";
            add(std::move(f));
        }
    }

    // Clipping: runs of two or more full-scale samples on one side of one channel, grouped into stretches.
    const DecodedAudio& audio = *decoded;
    std::vector<std::pair<std::uint64_t, std::uint64_t>> stretches;  // first and last sample frame of a group
    std::vector<std::uint64_t> counts;
    {
        const std::uint64_t gap = std::uint64_t(0.5 * double(audio.rate));
        std::vector<int> run(std::size_t(audio.channels), 0), side(std::size_t(audio.channels), 0);
        const std::uint64_t n = std::min<std::uint64_t>(audio.frames(), frames);
        for (std::uint64_t i = 0; i < n; ++i)
            for (int c = 0; c < audio.channels; ++c) {
                const float v = audio.samples[std::size_t(i) * std::size_t(audio.channels) + std::size_t(c)];
                const int s = v >= audio_mix::kFullScale ? 1 : v <= -audio_mix::kFullScale ? -1 : 0;
                auto& r = run[std::size_t(c)];
                if (s != 0 && s == side[std::size_t(c)])
                    ++r;
                else
                    r = s != 0 ? 1 : 0;
                side[std::size_t(c)] = s;
                if (r < 2) continue;
                // the second sample of a run, and each after it, is a clipped one (the first is counted with it)
                const std::uint64_t add_count = r == 2 ? 2 : 1;
                if (stretches.empty() || i > stretches.back().second + gap) {
                    stretches.push_back({i, i});
                    counts.push_back(0);
                }
                stretches.back().second = i;
                counts.back() += add_count;
            }
    }
    for (std::size_t k = 0; k < stretches.size(); ++k) {
        Finding f;
        f.kind = "clipping";
        f.t0 = double(stretches[k].first) / audio.rate;
        f.t1 = double(stretches[k].second + 1) / audio.rate;
        f.value = double(counts[k]);
        f.limit = 0;
        f.message = "The sound clips between " + seconds_text(f.t0) + " and " + seconds_text(f.t1) + ": " +
                    std::to_string(counts[k]) + " samples sit flat at full scale (a crackle in the speakers).";
        f.fix = "Lower the loudest sound or the master here, or put a limiter on the master bus at -1 dBTP.";
        add(std::move(f));
    }
    if (!silent) {
        const audio_mix::Metrics m = audio_mix::measure(audio);
        report.truePeakDb = round_to(m.truePeakDb, 1);
        if (stretches.empty() && m.truePeakDb > o.truePeakLimitDb) {
            Finding f;
            f.kind = "true_peak";
            f.t0 = 0;
            f.t1 = seconds;
            f.value = m.truePeakDb;
            f.limit = o.truePeakLimitDb;
            f.message = "The loudest peak is " + num(m.truePeakDb) + " dBTP, over the " + num(o.truePeakLimitDb) +
                        " dBTP that players and encoders leave room for.";
            f.fix = "Lower the master by " + num(std::ceil((m.truePeakDb - o.truePeakLimitDb) * 2.0) / 2.0) +
                    " dB or put a limiter on it.";
            add(std::move(f));
        }
    }

    // Silent stretches inside a track that is not silent altogether: the momentary loudness (400 ms) under the limit.
    if (!silent) {
        const LoudnessCurve curve = loudness_curve(audio);
        const double hop = curve.hopSeconds;
        std::size_t i = 0;
        while (i < curve.momentary.size()) {
            if (double(curve.momentary[i]) >= o.silenceLufs) {
                ++i;
                continue;
            }
            std::size_t j = i;
            while (j + 1 < curve.momentary.size() && double(curve.momentary[j + 1]) < o.silenceLufs) ++j;
            const double t0 = std::max(0.0, double(i + 1) * hop - 0.4), t1 = std::min(seconds, double(j + 1) * hop);
            for (const TimeRange& piece : subtract({t0, t1}, o.intended)) {
                if (piece.t1 - piece.t0 < o.silenceMinSeconds) continue;
                Finding f;
                f.kind = "silence";
                f.t0 = piece.t0;
                f.t1 = piece.t1;
                f.value = piece.t1 - piece.t0;
                f.limit = o.silenceMinSeconds;
                f.message = "The sound is silent from " + seconds_text(piece.t0) + " to " + seconds_text(piece.t1) +
                            " (" + seconds_text(f.value) + ", under " + num(o.silenceLufs, 0) + " LUFS).";
                f.fix = "A dead gap in the sound reads as a broken video: fill it with ambience or music, or cut it. "
                        "If it is "
                        "meant (a pause before a title), list the stretch in the intended ranges.";
                add(std::move(f));
            }
            i = j + 1;
        }
    }
}

// ---- Text and safe zones -------------------------------------------------------------------------------------------

struct Raw {
    Finding f;
    PixelRect rect;
    int seen = 1;
};

// The overshoot of `r` outside the margin rectangle of `m`, as a fraction of the frame side, and the edge it is on.
struct Overshoot {
    double amount = 0, limit = 0;
    const char* edge = "";
};
Overshoot overshoot_of(const PixelRect& r, int W, int H, const Margins& m) {
    Overshoot best;
    auto consider = [&](double amount, double limit, const char* edge) {
        if (amount > best.amount) best = {amount, limit, edge};
    };
    consider(m.left - double(r.x) / W, m.left, "left");
    consider(m.top - double(r.y) / H, m.top, "top");
    consider(m.right - double(W - (r.x + r.w)) / W, m.right, "right");
    consider(m.bottom - double(H - (r.y + r.h)) / H, m.bottom, "bottom");
    return best;
}

}  // namespace

// ---- The check -------------------------------------------------------------------------------------------------------

Result<FrameSource> source_from_avi(AviReader& avi, double maxAudioSeconds) {
    FrameSource s;
    s.count = avi.info().frameCount;
    s.fps = avi.info().fps;
    AviReader* reader = &avi;
    s.frame = [reader](std::uint64_t i) { return reader->read_frame(i); };
    if (avi.info().hasAudio && maxAudioSeconds >= 0) {
        auto audio = avi.read_audio(maxAudioSeconds);
        if (audio)
            s.audio = std::move(*audio);
        else
            s.notes.push_back("The sound was not checked: " + audio.error().message +
                              (audio.error().hint.empty() ? std::string() : " " + audio.error().hint));
    }
    return s;
}

Result<Report> check(const FrameSource& source, const Options& o) {
    const StoreTarget* store = find_store_target(o.store);
    if (!store) {
        std::vector<std::string> ids;
        for (const StoreTarget& s : kStores) ids.emplace_back(s.id);
        return make_error("Unknown store '" + o.store + "'.", did_you_mean(o.store, ids));
    }
    if (o.maxFrames < 1 || o.maxFrames > kMaxFramesLimit)
        return make_error(
            "maxFrames must be from 1 to " + std::to_string(kMaxFramesLimit) + " (it was " +
                std::to_string(o.maxFrames) + ").",
            "Use 3000 for a long recording: the check samples the pictures, it does not need every frame.");
    if (o.textFrames > kMaxTextFrames)
        return make_error("textFrames must be at most " + std::to_string(kMaxTextFrames) + " (it was " +
                              std::to_string(o.textFrames) + ").",
                          "Searching 24 pictures for text finds the text of a trailer; 0 turns the search off.");
    if (!(o.maxAudioSeconds >= 0) || !std::isfinite(o.maxAudioSeconds))
        return make_error("maxAudioSeconds must be 0 (all of the sound) or a number of seconds above 0.");
    if (o.known.size() > kMaxKnownRects)
        return make_error("There are " + std::to_string(o.known.size()) + " known rectangles; at most " +
                              std::to_string(kMaxKnownRects) + " are checked.",
                          "Pass the rectangles of the text that matters (cards, captions, the title).");
    if (o.sampleStep < 0)
        return make_error("sampleStep must be 0 (automatic) or more (it was " + std::to_string(o.sampleStep) + ").");
    if (!(source.fps > 0)) return make_error("The frame source has no frame rate.", "Set FrameSource::fps above 0.");
    if (source.count == 0 || !source.frame)
        return make_error("There are no frames to check.", "Record some frames first, or check another file.");
    if (!source.times.empty() && source.times.size() != source.count)
        return make_error("FrameSource::times has " + std::to_string(source.times.size()) + " entries for " +
                          std::to_string(source.count) + " frames.");

    Report report;
    report.notes = source.notes;
    report.store = std::string(store->id);
    report.frames = source.count;
    report.duration = source.times.empty() ? double(source.count) / source.fps : source.times.back() + 1.0 / source.fps;

    // Which pictures: every `step`-th, never more than maxFrames.
    std::uint64_t step =
        o.sampleStep > 0 ? std::uint64_t(o.sampleStep) : std::uint64_t(std::max(1.0, std::round(source.fps / 10.0)));
    if ((source.count + step - 1) / step > std::uint64_t(o.maxFrames)) {
        const std::uint64_t wanted = (source.count + std::uint64_t(o.maxFrames) - 1) / std::uint64_t(o.maxFrames);
        report.notes.push_back(
            "Only every " + std::to_string(wanted) + "th picture was analysed: " + std::to_string(source.count) +
            " frames are more than the " + std::to_string(o.maxFrames) + " that Options::maxFrames allows.");
        step = wanted;
    }
    report.sampleStep = int(std::min<std::uint64_t>(step, 1u << 30));
    std::vector<std::uint64_t> analysed;
    for (std::uint64_t i = 0; i < source.count; i += step) analysed.push_back(i);

    auto index_at = [&](double t) -> std::uint64_t {
        if (source.times.empty())
            return std::uint64_t(std::clamp(std::llround(t * source.fps), 0ll, (long long)(source.count - 1)));
        const auto it = std::lower_bound(source.times.begin(), source.times.end(), t);
        std::uint64_t i = std::uint64_t(it - source.times.begin());
        if (i >= source.count) i = source.count - 1;
        if (i > 0 && std::fabs(source.times[i - 1] - t) < std::fabs(source.times[i] - t)) --i;
        return i;
    };

    // Which pictures are searched for text: textFrames spread over the analysed ones, and the middle of each known rect.
    std::map<std::uint64_t, std::vector<std::size_t>> textAt;  // picture -> known rects checked there
    std::vector<std::uint64_t> detectAt;                       // pictures searched for text
    const bool detect = o.checkText && o.textFrames > 0;
    if (detect) {
        // spread over the analysed pictures, never more of them than there are (so no picture is listed twice)
        const std::uint64_t n = std::min<std::uint64_t>(std::uint64_t(o.textFrames), analysed.size());
        for (std::uint64_t k = 0; k < n; ++k)
            detectAt.push_back(analysed[std::size_t(n == 1 ? 0 : k * (analysed.size() - 1) / (n - 1))]);  // ascending
    }
    const bool knownChecked = o.checkText || o.checkSafeZones;
    if (knownChecked)
        for (std::size_t k = 0; k < o.known.size(); ++k) {
            const KnownRect& kr = o.known[k];
            const std::string at = "/known/" + std::to_string(k);
            auto fraction_ok = [](double v) { return std::isfinite(v) && std::fabs(v) <= 100.0; };
            if (!fraction_ok(kr.x) || !fraction_ok(kr.y) || !fraction_ok(kr.w) || !fraction_ok(kr.h))
                return make_error(
                    at +
                        ": x, y, w and h must be finite fractions of the frame, at most 100 away from "
                        "it (they were " +
                        num(kr.x, 3) + ", " + num(kr.y, 3) + ", " + num(kr.w, 3) + ", " + num(kr.h, 3) + ").",
                    "Give them as fractions of the frame, 0 to 1 for a rectangle inside it: x 0.1, y 0.8, w "
                    "0.8, h 0.1 is a caption along the bottom.");
            if (!std::isfinite(kr.t0) || !std::isfinite(kr.t1) || std::fabs(kr.t0) > kMaxKnownTime ||
                std::fabs(kr.t1) > kMaxKnownTime)
                return make_error(at + ": t0 and t1 must be finite seconds (at most " + num(kMaxKnownTime, 0) +
                                      " in size).",
                                  "Give the time the text is on screen, in seconds from the start of the video.");
            if (!(kr.w > 0 && kr.h > 0) || kr.t1 < kr.t0 || (kr.kind != "text" && kr.kind != "ui"))
                return make_error(at + " is not a rectangle with a time range and a kind of \"text\" or \"ui\".",
                                  "Give x, y, w, h as fractions of the frame (w and h above 0), t0 <= t1, and kind "
                                  "\"text\" or \"ui\".");
            textAt[index_at((kr.t0 + kr.t1) / 2.0)].push_back(k);
        }

    std::vector<std::uint64_t> visit = analysed;
    for (const auto& [i, _] : textAt) visit.push_back(i);
    for (const std::uint64_t i : detectAt) visit.push_back(i);
    std::sort(visit.begin(), visit.end());
    visit.erase(std::unique(visit.begin(), visit.end()), visit.end());

    struct Seen {
        std::uint64_t index;
        double time;
        bool black = false, same = false, valid = false;
    };
    std::vector<Seen> seen;
    Signature prev;
    bool havePrev = false;
    int unreadable = 0;
    std::vector<Raw> raws;
    std::vector<Finding> directs;  // findings that need no merging (known rects)
    bool portraitNoted = false;
    const double blackLevel = o.blackLevel;

    for (const std::uint64_t index : visit) {
        const bool isAnalysed = index % step == 0;
        auto got = source.frame(index);
        if (!got || !picture_ok(*got)) {
            if (isAnalysed) {
                seen.push_back({index, source.time_of(index), false, false, false});
                havePrev = false;
            }
            if (++unreadable <= 3)
                report.notes.push_back("Frame " + std::to_string(index) + " could not be read: " +
                                       (got ? std::string("an empty picture") : got.error().message));
            continue;
        }
        const Image& im = *got;
        const double time = source.time_of(index);
        if (!portraitNoted) {
            portraitNoted = true;
            if (store->portrait != (im.height > im.width))
                report.notes.push_back(
                    std::string(store->label) + " expects a " +
                    (store->portrait ? "vertical (taller than wide)" : "horizontal (wider than tall)") +
                    " video; this one is " + std::to_string(im.width) + " x " + std::to_string(im.height) +
                    ", so its safe margins may not fit.");
        }
        bool black = false;
        if (isAnalysed) {
            const Signature sig = signature_of(im);
            black = sig.mean < blackLevel && sig.max < 0.2;
            Seen s{index, time, black, false, true};
            if (havePrev) s.same = signature_diff(prev, sig) < o.frozenDiff;
            seen.push_back(s);
            prev = sig;
            havePrev = true;
        }
        const auto known = textAt.find(index);
        const bool doDetect = detect && !black && std::binary_search(detectAt.begin(), detectAt.end(), index);
        if (known == textAt.end() && !doDetect) continue;

        const int W = im.width, H = im.height;
        auto note_raw = [&](Raw r) {
            for (Raw& have : raws)
                if (have.f.kind == r.f.kind && iou(have.rect, r.rect) >= 0.5) {
                    have.f.t0 = std::min(have.f.t0, r.f.t0);
                    have.f.t1 = std::max(have.f.t1, r.f.t1);
                    ++have.seen;
                    // keep the worst picture: lowest value (contrast, size, gap) or the biggest overshoot
                    const bool higherIsWorse =
                        have.f.kind == "outside_title_safe" || have.f.kind == "outside_action_safe";
                    if (higherIsWorse ? r.f.value > have.f.value : r.f.value < have.f.value) {
                        const double t0 = have.f.t0, t1 = have.f.t1;
                        const int seenCount = have.seen;
                        have = std::move(r);
                        have.f.t0 = t0;
                        have.f.t1 = t1;
                        have.seen = seenCount;
                    }
                    return;
                }
            raws.push_back(std::move(r));
        };
        // Judges one text rectangle of this picture. `label` names a known rect, empty for a detected one.
        auto judge = [&](const PixelRect& rect, const std::string& label, const std::string& kind, double t0, double t1,
                         bool isKnown) {
            const std::string what = label.empty() ? "Text" : "\"" + label + "\"";
            const std::string where = " at " + std::to_string(rect.x) + ", " + std::to_string(rect.y) + " (" +
                                      std::to_string(rect.w) + " x " + std::to_string(rect.h) + " px)";
            auto make = [&](const char* k) {
                Raw r;
                r.f.kind = k;
                r.f.t0 = isKnown ? t0 : time;
                r.f.t1 = isKnown ? t1 : time;
                r.f.frame = time;
                r.f.frameIndex = index;
                r.f.rect = rect;
                r.rect = rect;
                return r;
            };
            auto emit = [&](Raw r) {
                if (isKnown) {
                    finish(r.f);
                    directs.push_back(std::move(r.f));
                } else {
                    note_raw(std::move(r));
                }
            };
            const int tol = std::max(2, W / 640);
            const int gap = std::min({rect.x, rect.y, W - (rect.x + rect.w), H - (rect.y + rect.h)});
            const bool cut = gap <= tol && kind == "text";
            if (o.checkText && kind == "text") {
                const ContrastEstimate c = estimate_text_contrast(im, rect);
                const bool large = double(rect.h) >= o.largeTextFraction * H;
                const double need = large ? o.minContrastLarge : o.minContrast;
                if (c.ratio < need) {
                    Raw r = make("low_contrast");
                    r.f.value = c.ratio;
                    r.f.limit = need;
                    r.f.message = what + where + " is hard to read: contrast " + num(c.ratio) + ":1 (" +
                                  rgb_text(c.text) + " on " + rgb_text(c.background) + "), under the " + num(need) +
                                  ":1 asked for " + (large ? "large" : "normal") + " text.";
                    r.f.fix = "Make the text lighter or darker than what is behind it until the contrast is at least " +
                              num(need) +
                              ":1, or put a solid or dark translucent plate, an outline or a shadow behind it.";
                    emit(std::move(r));
                }
                const double shown = double(rect.h) * double(store->viewHeight) / double(H);
                if (shown < o.minTextHeightPx) {
                    Raw r = make("text_too_small");
                    r.f.value = shown;
                    r.f.limit = o.minTextHeightPx;
                    r.f.message = what + where + " is " + num(shown) + " px high at the " +
                                  std::to_string(store->viewHeight) + " px high view of " + std::string(store->label) +
                                  ", under " + num(o.minTextHeightPx, 0) + " px: it will not be readable there.";
                    r.f.fix = "Make the text at least " + percent(o.minTextHeightPx / double(store->viewHeight)) +
                              " of the frame height (" +
                              std::to_string(int(std::ceil(o.minTextHeightPx / double(store->viewHeight) * H))) +
                              " px in this " + std::to_string(H) + " px high video), or leave it out.";
                    emit(std::move(r));
                }
                if (cut) {
                    Raw r = make("text_cut_off");
                    r.f.value = std::max(0, gap);
                    r.f.limit = tol + 1;
                    r.f.message = what + where + " touches the edge of the frame (" + std::to_string(std::max(0, gap)) +
                                  " px away): it looks cut off.";
                    r.f.fix = "Move the text in so that it ends inside the title-safe area, or shorten or wrap it.";
                    emit(std::move(r));
                }
            }
            if (o.checkSafeZones && !cut) {
                const bool title = kind == "text";
                const Overshoot os = overshoot_of(rect, W, H, title ? store->titleSafe : store->actionSafe);
                if (os.amount > 0.0005) {
                    Raw r = make(title ? "outside_title_safe" : "outside_action_safe");
                    r.f.value = os.amount;
                    r.f.limit = os.limit;
                    const char* area = title ? "title-safe" : "action-safe";
                    r.f.message = what + where + " goes " + percent(os.amount) + " of the frame past the " + area +
                                  " area of " + std::string(store->label) + " on the " + os.edge + " (its margin is " +
                                  percent(os.limit) + ").";
                    r.f.fix = std::string("Keep ") + (title ? "text" : "the interface and what matters") +
                              " at least " + percent(os.limit) + " away from the " + os.edge +
                              " edge: players and screens cover or crop the border.";
                    emit(std::move(r));
                }
            }
        };

        if (known != textAt.end())
            for (const std::size_t k : known->second) {
                const KnownRect& kr = o.known[k];
                PixelRect rect;
                rect.x = int(std::lround(kr.x * W));
                rect.y = int(std::lround(kr.y * H));
                rect.w = std::max(1, int(std::lround(kr.w * W)));
                rect.h = std::max(1, int(std::lround(kr.h * H)));
                // the part outside the picture is cut off by definition
                if (kr.kind == "text" && o.checkText &&
                    (rect.x < 0 || rect.y < 0 || rect.x + rect.w > W || rect.y + rect.h > H)) {
                    Finding f;
                    f.kind = "text_cut_off";
                    f.t0 = kr.t0;
                    f.t1 = kr.t1;
                    f.frame = time;
                    f.frameIndex = index;
                    f.rect = PixelRect{std::clamp(rect.x, 0, W - 1), std::clamp(rect.y, 0, H - 1), 1, 1};
                    f.rect->w = std::max(1, std::min(rect.x + rect.w, W) - f.rect->x);
                    f.rect->h = std::max(1, std::min(rect.y + rect.h, H) - f.rect->y);
                    const int beyond = std::max({-rect.x, -rect.y, rect.x + rect.w - W, rect.y + rect.h - H});
                    f.value = -double(beyond);
                    f.limit = 0;
                    f.message = (kr.label.empty() ? std::string("Text") : "\"" + kr.label + "\"") + " reaches " +
                                std::to_string(beyond) + " px outside the frame: part of it is cut off.";
                    f.fix = "Move or shrink the text so that all of it is inside the frame, and inside the title-safe "
                            "area.";
                    finish(f);
                    directs.push_back(std::move(f));
                    continue;
                }
                judge(rect, kr.label.empty() ? std::string(kr.kind == "ui" ? "UI element" : "") : kr.label, kr.kind,
                      kr.t0, kr.t1, true);
            }
        if (doDetect)
            for (const PixelRect& rect : detect_text_regions(im)) judge(rect, "", "text", time, time, false);
    }
    report.framesAnalysed = 0;
    for (const Seen& s : seen) report.framesAnalysed += s.valid ? 1 : 0;
    if (unreadable > 3) report.notes.push_back(std::to_string(unreadable - 3) + " more frames could not be read.");

    // Black and frozen stretches from the analysed pictures. A picture stands for the time up to the next analysed one.
    auto end_of = [&](std::size_t k) { return k + 1 < seen.size() ? seen[k + 1].time : report.duration; };
    auto add_stretch = [&](const char* kind, double t0, double t1, double minSeconds, std::uint64_t index) {
        for (const TimeRange& piece : subtract({t0, t1}, o.intended)) {
            if (piece.t1 - piece.t0 < minSeconds) continue;
            Finding f;
            f.kind = kind;
            f.t0 = piece.t0;
            f.t1 = piece.t1;
            f.frame = piece.t0 <= t0 + 1e-9 ? source.time_of(index) : source.time_of(index_at(piece.t0));
            f.frameIndex = piece.t0 <= t0 + 1e-9 ? index : index_at(piece.t0);
            f.value = piece.t1 - piece.t0;
            f.limit = minSeconds;
            if (std::string(kind) == "black") {
                f.message = "The picture is black from " + seconds_text(piece.t0) + " to " + seconds_text(piece.t1) +
                            " (" + seconds_text(f.value) + ", at least " + num(minSeconds) + " s is reported).";
                f.fix = "Cut the black stretch, or find out why nothing was drawn (a scene that did not load, a camera "
                        "inside a wall). "
                        "If it is a fade or a cut to black on purpose, list its time range in the intended ranges.";
            } else {
                f.message = "The picture does not change from " + seconds_text(piece.t0) + " to " +
                            seconds_text(piece.t1) + " (" + seconds_text(f.value) + ", at least " + num(minSeconds) +
                            " s is reported).";
                f.fix = "A frozen picture reads as a crashed game: cut it, shorten the wait (a loading screen, a menu "
                        "left open), or "
                        "add motion. If it is a hold on purpose, list its time range in the intended ranges.";
            }
            finish(f);
            report.findings.push_back(std::move(f));
        }
    };
    for (std::size_t k = 0; k < seen.size();) {
        if (seen[k].valid && seen[k].black) {
            std::size_t j = k;
            while (j + 1 < seen.size() && seen[j + 1].valid && seen[j + 1].black) ++j;
            add_stretch("black", seen[k].time, end_of(j), o.blackMinSeconds, seen[k].index);
            k = j + 1;
        } else if (seen[k].valid && seen[k].same && !seen[k].black && k > 0) {
            std::size_t j = k;
            while (j + 1 < seen.size() && seen[j + 1].valid && seen[j + 1].same && !seen[j + 1].black) ++j;
            add_stretch("frozen", seen[k - 1].time, end_of(j), o.frozenMinSeconds, seen[k - 1].index);
            k = j + 1;
        } else {
            ++k;
        }
    }

    for (Raw& r : raws) {
        if (r.seen > 1)
            r.f.message += " Seen in " + std::to_string(r.seen) + " of the pictures searched, from " +
                           seconds_text(r.f.t0) + " to " + seconds_text(r.f.t1) + ".";
        finish(r.f);
        report.findings.push_back(std::move(r.f));
    }
    for (Finding& f : directs) report.findings.push_back(std::move(f));

    if (source.audio && o.checkAudio) check_sound(*source.audio, o, *store, report);

    // By time, then kind; at most maxPerKind of each kind.
    std::stable_sort(report.findings.begin(), report.findings.end(), [](const Finding& a, const Finding& b) {
        if (a.t0 != b.t0) return a.t0 < b.t0;
        return a.kind < b.kind;
    });
    std::map<std::string, int> perKind, dropped;
    std::vector<Finding> kept;
    for (Finding& f : report.findings) {
        if (++perKind[f.kind] > o.maxPerKind)
            ++dropped[f.kind];
        else
            kept.push_back(std::move(f));
    }
    report.findings = std::move(kept);
    for (const auto& [kind, n] : dropped)
        report.notes.push_back(std::to_string(n) + " more '" + kind + "' findings are not listed (the limit is " +
                               std::to_string(o.maxPerKind) + " of a kind).");
    return report;
}

Result<Report> check_avi(std::string_view path, const Options& options) {
    auto avi = AviReader::open(path);
    if (!avi) return avi.error();
    auto source = source_from_avi(*avi, options.checkAudio ? options.maxAudioSeconds : -1.0);
    if (!source) return source.error();
    auto report = check(*source, options);
    if (!report) return report;
    for (const std::string& w : avi->warnings()) report->notes.push_back(w);
    return report;
}

Result<std::string> write_finding_frame(const FrameSource& source, const Finding& finding, int number,
                                        const std::filesystem::path& folder) {
    if (finding.frame < 0 || finding.frameIndex >= source.count || !source.frame)
        return make_error("The finding '" + finding.kind + "' has no picture.",
                          "Findings of the sound have no frame; the others do.");
    auto got = source.frame(finding.frameIndex);
    if (!got) return got.error();
    Image im = std::move(*got);
    if (!picture_ok(im)) return make_error("Frame " + std::to_string(finding.frameIndex) + " is empty.");
    if (finding.rect) {
        auto paint = [&](int x, int y, const std::uint8_t* c) {
            if (x < 0 || y < 0 || x >= im.width || y >= im.height) return;
            std::uint8_t* p = &im.rgba[(std::size_t(y) * std::size_t(im.width) + std::size_t(x)) * 4];
            p[0] = c[0];
            p[1] = c[1];
            p[2] = c[2];
            p[3] = 255;
        };
        const std::uint8_t red[3] = {255, 40, 40}, white[3] = {255, 255, 255};
        const PixelRect r = *finding.rect;
        for (int k = 0; k < 3; ++k) {  // the red frame: 3 px just outside the rectangle
            const int x0 = r.x - 1 - k, y0 = r.y - 1 - k, x1 = r.x + r.w + k, y1 = r.y + r.h + k;
            for (int x = x0; x <= x1; ++x) {
                paint(x, y0, red);
                paint(x, y1, red);
            }
            for (int y = y0; y <= y1; ++y) {
                paint(x0, y, red);
                paint(x1, y, red);
            }
        }
        for (int x = r.x - 4; x <= r.x + r.w + 3; ++x) {  // a white line outside the red one, to show on a red picture
            paint(x, r.y - 5, white);
            paint(x, r.y + r.h + 4, white);
        }
        for (int y = r.y - 4; y <= r.y + r.h + 3; ++y) {
            paint(r.x - 5, y, white);
            paint(r.x + r.w + 4, y, white);
        }
    }
    char name[96];
    std::snprintf(name, sizeof name, "%02d_%s_%.3fs.png", number, finding.kind.c_str(), finding.frame);
    const std::string path = fs::path_to_utf8(folder / fs::path_from_utf8(name));
    const std::vector<std::uint8_t> png = encode_png(im);
    if (auto wrote = fs::write_bytes(path, png.data(), png.size()); !wrote) return wrote.error();
    return path;
}

}  // namespace fa::video_check
