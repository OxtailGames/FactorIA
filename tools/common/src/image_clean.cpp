// Edge cleaning and background removal (fa/tooling/image_clean.h, "edges and background"): the functions on RGBA8 pictures and the
// image.clean_edges / image.remove_background commands that wrap them (docs/images/IMAGES_EFFECTS_COMMANDS.md).
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdlib>
#include <cstdint>
#include <format>
#include <map>
#include <string>
#include <vector>

#include "assets_internal.h"
#include "assets_shots.h"
#include "fa/core/strings.h"
#include "fa/tooling/image_clean.h"
#include "fa/tooling/project_fs.h"
#include "image_edit.h"
#include "util.h"

namespace fa {

namespace {

// The luminance step beyond the solid neighbours that makes a partly transparent pixel a fringe: the value of assets.check_art's
// fringe measure (kFringeStep), so a picture this file cleaned passes that rule.
constexpr double kFringeStep = 0.2;
constexpr double kFringeShareToClean =
    0.05;                         // fewer off edge pixels than this share of the edge: no fringe, nothing to un-mix
constexpr int kSolidAlpha = 250;  // alpha from which a pixel counts as solid
// What assets.check_art's fringe.partial counts: an edge pixel has alpha 8..247 and the neighbours it is compared with have
// alpha 200 or more. The same numbers here, so a very soft edge that check_art reports is one this file cleans.
constexpr int kEdgeAlphaMin = 8, kEdgeAlphaMax = 247, kNeighbourAlpha = 200;
constexpr float kBorderTolerance =
    0.08f;  // key distance (key_lab_of) within which border pixels count as the same colour
constexpr float kBorderShareMin = 0.5f;  // the border colour must cover this share of the border
constexpr float kRimResidual = 0.12f;    // how far (RGB 0..1) a rim pixel may be from the line shape-background

using Lab = std::array<float, 3>;

Lab lab_of(const std::uint8_t* p) {
    const float c[3] = {p[0] / 255.0f, p[1] / 255.0f, p[2] / 255.0f};
    return oklab_from_srgb(c);
}
Lab lab_of(const Rgba8& c) {
    const std::uint8_t bytes[3] = {c.r, c.g, c.b};
    return lab_of(bytes);
}
// The colour for keying and border detection: OKLab of the colour lifted 5% towards mid grey in sRGB. Plain OKLab distances
// explode near black (a noisy black 8 levels away is 0.13 from black, while 8 levels away from white is 0.02); the lift
// keeps them in proportion everywhere, and the 0.9 scale is the same for every pair.
Lab key_lab_of(const std::uint8_t* p) {
    const float c[3] = {0.9f * p[0] / 255.0f + 0.05f, 0.9f * p[1] / 255.0f + 0.05f, 0.9f * p[2] / 255.0f + 0.05f};
    return oklab_from_srgb(c);
}
Lab key_lab_of(const Rgba8& c) {
    const std::uint8_t bytes[3] = {c.r, c.g, c.b};
    return key_lab_of(bytes);
}
float lab_dist(const Lab& a, const Lab& b) {
    const float dl = a[0] - b[0], da = a[1] - b[1], db = a[2] - b[2];
    return std::sqrt(dl * dl + da * da + db * db);
}
double luma01(const float* c) { return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]; }
float clamp01(float v) { return std::clamp(v, 0.0f, 1.0f); }
std::uint8_t to_byte(float v) { return std::uint8_t(std::lround(clamp01(v) * 255.0f)); }

std::uint8_t* px(Image& im, int x, int y) { return &im.rgba[(std::size_t(y) * im.width + x) * 4]; }
const std::uint8_t* px(const Image& im, int x, int y) { return &im.rgba[(std::size_t(y) * im.width + x) * 4]; }

Result<bool> check_picture(const Image& im, const char* what) {
    if (im.empty() || im.rgba.size() != std::size_t(im.width) * std::size_t(im.height) * 4)
        return make_error(std::string(what) + ": the picture is empty or its pixel data does not match its size.",
                          "Pass a decoded RGBA8 picture with width * height * 4 bytes.");
    return true;
}

// ---- the solid pixels beside an edge pixel ---------------------------------------------------------------------------

struct Around {
    int n = 0;                              // solid pixels among the 8 neighbours
    float lo = 2, hi = -1;                  // the luminance range of those
    float mean[3] = {0, 0, 0};              // their mean colour (0..1)
    const std::uint8_t* nearest = nullptr;  // the nearest solid pixel within `radius` (scan order breaks ties)
};

Around around(const Image& im, int x, int y, int radius) {
    Around o;
    int best = 1 << 30;
    for (int dy = -radius; dy <= radius; ++dy)
        for (int dx = -radius; dx <= radius; ++dx) {
            const int nx = x + dx, ny = y + dy;
            if ((dx == 0 && dy == 0) || nx < 0 || ny < 0 || nx >= im.width || ny >= im.height) continue;
            const std::uint8_t* q = px(im, nx, ny);
            if (q[3] < kNeighbourAlpha) continue;
            const int d2 = dx * dx + dy * dy;
            if (d2 < best) {
                best = d2;
                o.nearest = q;
            }
            if (std::abs(dx) <= 1 && std::abs(dy) <= 1) {
                const float c[3] = {q[0] / 255.0f, q[1] / 255.0f, q[2] / 255.0f};
                const float l = float(luma01(c));
                o.lo = std::min(o.lo, l);
                o.hi = std::max(o.hi, l);
                for (int k = 0; k < 3; ++k) o.mean[k] += c[k];
                ++o.n;
            }
        }
    if (o.n > 0)
        for (float& m : o.mean) m /= float(o.n);
    return o;
}

bool is_off(const float* c, const Around& o, double step) {
    const double l = luma01(c);
    return l < o.lo - step || l > o.hi + step;
}

// The cleaning itself. `marks` (one byte per pixel, or null) are the pixels to treat as edge pixels (else every partly
// transparent pixel); `matte` is the matte (else it is estimated, and nothing is un-mixed when the edge has no fringe).
struct EdgeWork {
    const std::vector<std::uint8_t>* marks = nullptr;
    std::optional<Rgba8> matte;
    float strength = 1;
    int radius = 1;
    bool trimRim = false;
    bool forceClean = false;  // clean even when the fringe measure finds none (a matte was given)
};

void clean_pass(Image& img, const EdgeWork& w, CleanEdgesResult& out) {
    const Image src = img;
    const int W = src.width, H = src.height;
    auto is_edge = [&](int x, int y) {
        const std::uint8_t* p = px(src, x, y);
        if (w.marks) return (*w.marks)[std::size_t(y) * W + x] != 0 && p[3] > 0;
        return p[3] >= kEdgeAlphaMin && p[3] <= kEdgeAlphaMax;
    };

    // 1. is there a fringe, and which matte made it
    int partial = 0, off = 0;
    double sum[3] = {0, 0, 0}, wsum = 0;
    for (int y = 0; y < H; ++y)
        for (int x = 0; x < W; ++x) {
            if (!is_edge(x, y)) continue;
            const Around o = around(src, x, y, 1);
            if (o.n == 0) continue;
            const std::uint8_t* p = px(src, x, y);
            const float c[3] = {p[0] / 255.0f, p[1] / 255.0f, p[2] / 255.0f};
            ++partial;
            if (!is_off(c, o, kFringeStep)) continue;
            ++off;
            const float a = p[3] / 255.0f;
            if (a > 0.85f) continue;
            const double wt = double(1 - a) * double(1 - a);
            for (int k = 0; k < 3; ++k) sum[k] += wt * clamp01((c[k] - a * o.mean[k]) / (1 - a));
            wsum += wt;
        }
    out.partialPixels = partial;
    out.fringePixels = off;
    std::optional<Rgba8> matte = w.matte;
    if (!matte && wsum > 0) {
        Rgba8 c;
        c.r = to_byte(float(sum[0] / wsum));
        c.g = to_byte(float(sum[1] / wsum));
        c.b = to_byte(float(sum[2] / wsum));
        // the usual mattes are black and white: a colour this close to one of them is that one
        const std::uint8_t black[3] = {0, 0, 0}, white[3] = {255, 255, 255};
        const Lab me = lab_of(c);
        if (lab_dist(me, lab_of(black)) < 0.1f)
            c.r = c.g = c.b = 0;
        else if (lab_dist(me, lab_of(white)) < 0.1f)
            c.r = c.g = c.b = 255;
        matte = c;
    }
    const bool fringe = partial > 0 && double(off) >= kFringeShareToClean * double(partial);
    const bool treat = w.forceClean || fringe;
    if (treat) out.matte = matte;
    if (treat) {
        // 2. the opaque rim of the matte colour against another colour inside
        if (matte && w.trimRim && w.strength > 0) {
            const Lab matteLab = lab_of(*matte);
            for (int y = 0; y < H; ++y)
                for (int x = 0; x < W; ++x) {
                    const std::uint8_t* p = px(src, x, y);
                    if (p[3] < kSolidAlpha || (w.marks && !(*w.marks)[std::size_t(y) * W + x])) continue;
                    if (lab_dist(lab_of(p), matteLab) > 0.15f) continue;
                    bool nextToEdge = false;
                    float inside[3] = {0, 0, 0};
                    int insideN = 0;
                    for (int dy = -1; dy <= 1; ++dy)
                        for (int dx = -1; dx <= 1; ++dx) {
                            const int nx = x + dx, ny = y + dy;
                            if ((dx == 0 && dy == 0) || nx < 0 || ny < 0 || nx >= W || ny >= H) continue;
                            const std::uint8_t* q = px(src, nx, ny);
                            if (q[3] < kSolidAlpha) {
                                nextToEdge = true;
                            } else if (lab_dist(lab_of(q), matteLab) > 0.15f) {
                                for (int k = 0; k < 3; ++k) inside[k] += q[k] / 255.0f;
                                ++insideN;
                            }
                        }
                    if (!nextToEdge || insideN == 0) continue;
                    std::uint8_t* d = px(img, x, y);
                    for (int k = 0; k < 3; ++k) {
                        const float own = p[k] / 255.0f, target = inside[k] / float(insideN);
                        d[k] = to_byte(own + w.strength * (target - own));
                    }
                    d[3] = to_byte(float(p[3]) / 255.0f * (1.0f - w.strength));
                    if (d[3] != p[3]) ++out.trimmedPixels;
                }
        }

        // 3. un-mix the edge pixels and settle the ones that stay off on the colour of the solid pixel nearest to them
        const float m[3] = {matte ? matte->r / 255.0f : 0.0f, matte ? matte->g / 255.0f : 0.0f,
                            matte ? matte->b / 255.0f : 0.0f};
        for (int y = 0; y < H; ++y)
            for (int x = 0; x < W; ++x) {
                if (!is_edge(x, y)) continue;
                const std::uint8_t* p = px(src, x, y);
                const Around o = around(src, x, y, w.radius);
                const float a = p[3] / 255.0f;
                const float own[3] = {p[0] / 255.0f, p[1] / 255.0f, p[2] / 255.0f};
                float c[3] = {own[0], own[1], own[2]};
                bool settle = a < 0.25f;
                if (!settle) {
                    if (matte)
                        for (int k = 0; k < 3; ++k)
                            c[k] += w.strength * (clamp01((own[k] - (1 - a) * m[k]) / a) - own[k]);
                    Around ref = o;
                    if (ref.n == 0 && ref.nearest) {
                        const float nc[3] = {ref.nearest[0] / 255.0f, ref.nearest[1] / 255.0f, ref.nearest[2] / 255.0f};
                        ref.lo = ref.hi = float(luma01(nc));
                    }
                    settle = (ref.n > 0 || ref.nearest) && is_off(c, ref, 0.1);
                }
                if (settle && o.nearest)
                    for (int k = 0; k < 3; ++k) c[k] = own[k] + w.strength * (o.nearest[k] / 255.0f - own[k]);
                std::uint8_t* d = px(img, x, y);
                for (int k = 0; k < 3; ++k) d[k] = to_byte(c[k]);
            }
    }

    // 4. transparent pixels next to the shape take its colour (a smooth filter blends them into the edge otherwise)
    for (int y = 0; y < H; ++y)
        for (int x = 0; x < W; ++x) {
            std::uint8_t* p = px(img, x, y);
            if (p[3] != 0) continue;
            const int dxs[4] = {-1, 1, 0, 0}, dys[4] = {0, 0, -1, 1};
            const std::uint8_t* nb = nullptr;
            for (int k = 0; k < 4 && !nb; ++k) {
                const int nx = x + dxs[k], ny = y + dys[k];
                if (nx < 0 || ny < 0 || nx >= W || ny >= H) continue;
                if (px(img, nx, ny)[3] >= 128) nb = px(img, nx, ny);
            }
            if (!nb) continue;
            const double dr = double(p[0]) - nb[0], dg = double(p[1]) - nb[1], db = double(p[2]) - nb[2];
            if (std::sqrt(dr * dr + dg * dg + db * db) <= 96) continue;
            p[0] = nb[0];
            p[1] = nb[1];
            p[2] = nb[2];
            ++out.bledPixels;
        }

    for (std::size_t i = 0; i < std::size_t(W) * std::size_t(H); ++i)
        if (src.rgba[i * 4 + 3] > 0 && !std::equal(&src.rgba[i * 4], &src.rgba[i * 4] + 4, &img.rgba[i * 4]))
            ++out.changedPixels;
}

}  // namespace

Result<CleanEdgesResult> clean_edges_detailed(const Image& image, const CleanEdgesOptions& options) {
    if (auto ok = check_picture(image, "clean_edges"); !ok.ok()) return ok.error();
    if (!(options.strength >= 0 && options.strength <= 1))
        return make_error(std::format("/strength: must be a number from 0 to 1, got {}.", options.strength),
                          "1 takes the whole matte out of the edge, 0.5 half of it, 0 nothing.");
    if (options.radius < 1 || options.radius > 8)
        return make_error(std::format("/radius: must be a whole number from 1 to 8, got {}.", options.radius),
                          "1 looks at the solid pixels touching the edge pixel; a wider soft edge needs 2 or 3.");
    CleanEdgesResult r;
    r.image = image;
    EdgeWork w;
    w.matte = options.matte;
    w.strength = options.strength;
    w.radius = options.radius;
    w.trimRim = options.trimRim;
    w.forceClean = options.matte.has_value();
    clean_pass(r.image, w, r);
    return r;
}

Result<Image> clean_edges(const Image& image, const CleanEdgesOptions& options) {
    auto r = clean_edges_detailed(image, options);
    if (!r.ok()) return r.error();
    return std::move(r->image);
}

namespace {

struct BorderColour {
    Rgba8 colour;
    float share = 0;
};

std::uint32_t bucket_of(const std::uint8_t* p) {
    return (std::uint32_t(p[0] >> 3) << 10) | (std::uint32_t(p[1] >> 3) << 5) | std::uint32_t(p[2] >> 3);
}

// The most common colour of the outer ring of pixels, and the share of the ring it covers.
Result<BorderColour> border_colour(const Image& im) {
    const int W = im.width, H = im.height;
    std::vector<const std::uint8_t*> ring;
    for (int x = 0; x < W; ++x) {
        ring.push_back(px(im, x, 0));
        if (H > 1) ring.push_back(px(im, x, H - 1));
    }
    for (int y = 1; y + 1 < H; ++y) {
        ring.push_back(px(im, 0, y));
        if (W > 1) ring.push_back(px(im, W - 1, y));
    }
    std::map<std::uint32_t, int> hist;
    std::size_t opaque = 0;
    for (const std::uint8_t* p : ring) {
        if (p[3] < 128) continue;
        ++opaque;
        ++hist[bucket_of(p)];
    }
    if (opaque == 0)
        return make_error(
            "/colour: the border of the picture is already transparent, so there is no background colour to "
            "find.",
            "Nothing to remove at the border; to key a colour inside the picture pass `colour` and "
            "\"contiguous\":false.");
    std::uint32_t bestKey = 0;
    int best = 0;
    for (const auto& [key, n] : hist)
        if (n > best) best = n, bestKey = key;
    double seed[3] = {0, 0, 0};
    for (const std::uint8_t* p : ring) {
        if (p[3] < 128 || bucket_of(p) != bestKey) continue;
        for (int k = 0; k < 3; ++k) seed[k] += p[k];
    }
    std::uint8_t sc[3];
    for (int k = 0; k < 3; ++k) sc[k] = std::uint8_t(std::lround(seed[k] / best));
    const Lab seedLab = key_lab_of(sc);
    double mean[3] = {0, 0, 0};
    std::size_t within = 0;
    for (const std::uint8_t* p : ring) {
        if (p[3] < 128 || lab_dist(key_lab_of(p), seedLab) > kBorderTolerance) continue;
        for (int k = 0; k < 3; ++k) mean[k] += p[k];
        ++within;
    }
    BorderColour b;
    b.share = float(double(within) / double(ring.size()));
    b.colour.r = std::uint8_t(std::lround(mean[0] / double(within)));
    b.colour.g = std::uint8_t(std::lround(mean[1] / double(within)));
    b.colour.b = std::uint8_t(std::lround(mean[2] / double(within)));
    if (b.share < kBorderShareMin)
        return make_error(
            std::format(
                "/colour: the border of the picture is not one flat colour: the most common colour "
                "(#{:02x}{:02x}{:02x}) covers {}% of the {} border pixels, and at least {}% are needed to trust it.",
                b.colour.r, b.colour.g, b.colour.b, std::lround(b.share * 100.0f), ring.size(),
                std::lround(kBorderShareMin * 100.0f)),
            "Pass the colour yourself: \"colour\":\"#rrggbb\". A photo or a gradient behind the subject cannot be "
            "keyed out "
            "with one colour.");
    return b;
}

}  // namespace

Result<BackgroundKeyResult> remove_background(const Image& image, const BackgroundKeyOptions& options) {
    if (auto ok = check_picture(image, "remove_background"); !ok.ok()) return ok.error();
    if (!(options.tolerance >= 0 && options.tolerance <= 1))
        return make_error(std::format("/tolerance: must be a number from 0 to 1, got {}.", options.tolerance),
                          "0.1 keys out a flat colour with some noise; 0.03 is strict, 0.2 takes in nearby shades.");
    if (!(options.softness >= 0 && options.softness <= 1))
        return make_error(std::format("/softness: must be a number from 0 to 1, got {}.", options.softness),
                          "0 cuts hard at the tolerance; 0.05 gives a soft one-pixel edge.");
    BackgroundKeyResult res;
    if (options.colour) {
        res.colour = *options.colour;
    } else {
        auto b = border_colour(image);
        if (!b.ok()) return b.error();
        res.colour = b->colour;
        res.borderShare = b->share;
    }
    res.colour.a = 255;
    const int W = image.width, H = image.height;
    const std::size_t total = std::size_t(W) * std::size_t(H);
    const float tol = options.tolerance, soft = options.softness;
    const Lab bgLab = key_lab_of(res.colour);
    const float bg[3] = {res.colour.r / 255.0f, res.colour.g / 255.0f, res.colour.b / 255.0f};

    // 1. the keying alpha of every pixel: 0 = background, 1 = shape, between = the soft band
    std::vector<float> dist(total);
    for (std::size_t i = 0; i < total; ++i)
        dist[i] = image.rgba[i * 4 + 3] == 0 ? 0.0f : lab_dist(key_lab_of(&image.rgba[i * 4]), bgLab);
    auto ramp = [&](float d) {
        if (d <= tol) return 0.0f;
        if (soft <= 0 || d >= tol + soft) return 1.0f;
        return (d - tol) / soft;
    };
    std::vector<float> key(total, 1.0f);
    if (options.contiguous) {
        std::vector<std::uint8_t> seen(total, 0);
        std::vector<std::size_t> stack;
        auto push = [&](int x, int y) {
            const std::size_t i = std::size_t(y) * W + x;
            if (seen[i] || ramp(dist[i]) >= 1.0f) return;
            seen[i] = 1;
            stack.push_back(i);
        };
        for (int x = 0; x < W; ++x) {
            push(x, 0);
            push(x, H - 1);
        }
        for (int y = 0; y < H; ++y) {
            push(0, y);
            push(W - 1, y);
        }
        while (!stack.empty()) {
            const std::size_t i = stack.back();
            stack.pop_back();
            key[i] = ramp(dist[i]);
            const int x = int(i % std::size_t(W)), y = int(i / std::size_t(W));
            if (x > 0) push(x - 1, y);
            if (x + 1 < W) push(x + 1, y);
            if (y > 0) push(x, y - 1);
            if (y + 1 < H) push(x, y + 1);
        }
    } else {
        for (std::size_t i = 0; i < total; ++i) key[i] = ramp(dist[i]);
    }

    res.image = image;
    Image& out = res.image;
    std::size_t gone = 0;
    std::vector<std::uint8_t> marks(total, 0);
    for (std::size_t i = 0; i < total; ++i) {
        std::uint8_t* p = &out.rgba[i * 4];
        const std::uint8_t before = p[3];
        if (key[i] >= 1.0f) continue;
        p[3] = std::uint8_t(std::lround(float(before) * key[i]));
        if (p[3] == 0 && before > 0) ++gone;
        if (p[3] > 0 && p[3] < before) marks[i] = 1;
    }

    // 2. the rim: opaque pixels beside the keyed-out region that are a mix of the shape and the background get the alpha of
    // their mix, found by projecting their colour on the line from the background to the nearest shape pixel inside
    std::vector<std::uint8_t> rim(total, 0);
    for (int y = 0; y < H; ++y)
        for (int x = 0; x < W; ++x) {
            const std::size_t i = std::size_t(y) * W + x;
            if (key[i] < 1.0f || out.rgba[i * 4 + 3] == 0) continue;
            for (int dy = -1; dy <= 1 && !rim[i]; ++dy)
                for (int dx = -1; dx <= 1; ++dx) {
                    const int nx = x + dx, ny = y + dy;
                    if ((dx == 0 && dy == 0) || nx < 0 || ny < 0 || nx >= W || ny >= H) continue;
                    if (out.rgba[(std::size_t(ny) * W + nx) * 4 + 3] == 0) {
                        rim[i] = 1;
                        break;
                    }
                }
        }
    std::vector<std::pair<std::size_t, std::uint8_t>> rimAlpha;
    for (int y = 0; y < H; ++y)
        for (int x = 0; x < W; ++x) {
            const std::size_t i = std::size_t(y) * W + x;
            if (!rim[i]) continue;
            const std::uint8_t* p = &image.rgba[i * 4];
            const std::uint8_t* inner = nullptr;
            int best = 1 << 30;
            for (int dy = -2; dy <= 2; ++dy)
                for (int dx = -2; dx <= 2; ++dx) {
                    const int nx = x + dx, ny = y + dy;
                    if ((dx == 0 && dy == 0) || nx < 0 || ny < 0 || nx >= W || ny >= H) continue;
                    const std::size_t j = std::size_t(ny) * W + nx;
                    if (key[j] < 1.0f || rim[j] || image.rgba[j * 4 + 3] < kSolidAlpha) continue;
                    if (dx * dx + dy * dy < best) {
                        best = dx * dx + dy * dy;
                        inner = &image.rgba[j * 4];
                    }
                }
            if (!inner) continue;
            float v[3], c[3];
            double vv = 0, cv = 0;
            for (int k = 0; k < 3; ++k) {
                v[k] = inner[k] / 255.0f - bg[k];
                c[k] = p[k] / 255.0f - bg[k];
                vv += double(v[k]) * v[k];
                cv += double(c[k]) * v[k];
            }
            if (vv < 1e-2) continue;  // the shape colour next to it is the background colour: nothing to separate
            const float a = clamp01(float(cv / vv));
            double resid = 0;
            for (int k = 0; k < 3; ++k) resid += double(c[k] - a * v[k]) * (c[k] - a * v[k]);
            if (a >= 0.96f || std::sqrt(resid) > kRimResidual) continue;  // a solid pixel, or a colour of its own
            rimAlpha.push_back({i, std::uint8_t(std::lround(float(p[3]) * a))});
        }
    for (const auto& [i, a] : rimAlpha) {
        std::uint8_t& dst = out.rgba[i * 4 + 3];
        if (a < dst) {
            dst = a;
            if (a == 0) ++gone;
            marks[i] = 1;
        }
    }
    for (std::size_t i = 0; i < total; ++i)
        if (out.rgba[i * 4 + 3] == 0) std::fill_n(&out.rgba[i * 4], 4, std::uint8_t(0));

    // 3. take the background colour out of the new edge
    EdgeWork w;
    w.marks = &marks;
    w.matte = res.colour;
    w.strength = 1;
    w.radius = 2;
    w.trimRim = false;
    w.forceClean = true;
    CleanEdgesResult scratch;
    clean_pass(out, w, scratch);
    res.coverage = total ? float(double(gone) / double(total)) : 0.0f;
    return res;
}

}  // namespace fa

// ---- the commands ------------------------------------------------------------------------------------------------------------

namespace fa::imgedit {

namespace {

using assets_detail::arg_error;
using assets_detail::check_arg_keys;
using tooling_detail::arg_bool;
using tooling_detail::arg_string;

std::string hex_of(const Rgba8& c) { return std::format("#{:02x}{:02x}{:02x}", c.r, c.g, c.b); }

double number_arg(const char* cmd, const Json& a, const char* key, double fallback, double lo, double hi,
                  const std::string& what) {
    auto it = a.find(key);
    if (it == a.end() || it->is_null()) return fallback;
    if (!it->is_number() || it->get<double>() < lo || it->get<double>() > hi)
        arg_error(cmd, std::string("/") + key,
                  std::format("`{}` must be a number from {} to {}, got {}.", key, lo, hi, describe_json_value(*it)),
                  what);
    return it->get<double>();
}

std::optional<Rgba8> colour_arg(const char* cmd, const Json& a, const char* key) {
    auto it = a.find(key);
    if (it == a.end() || it->is_null()) return std::nullopt;
    Color c;
    if (!it->is_string() || !parse_color(it->get<std::string>(), c))
        arg_error(cmd, std::string("/") + key,
                  std::string("`") + key + "` is a colour like \"#ffffff\", got " + describe_json_value(*it) + ".",
                  "Examples: \"#ffffff\", \"#00ff00\", \"black\".");
    Rgba8 r;
    r.r = std::uint8_t(std::lround(std::clamp(c.r, 0.0f, 1.0f) * 255.0f));
    r.g = std::uint8_t(std::lround(std::clamp(c.g, 0.0f, 1.0f) * 255.0f));
    r.b = std::uint8_t(std::lround(std::clamp(c.b, 0.0f, 1.0f) * 255.0f));
    return r;
}

// The picture to work on and where the result goes: `png` (a picture of the project) or `source` (a layer of the document `path`).
struct Job {
    Image image;
    std::string description;
    std::string out;  // normalized project-relative .png; empty on a dry run without a name
    bool dryRun = false;
    std::vector<std::string> warnings;
};

Job open_job(const std::string& projectDir, const Json& a, const char* cmd) {
    Job job;
    const auto given = [&](const char* key) { return a.contains(key) && !a[key].is_null(); };
    job.dryRun = arg_bool(a, "dryRun", false);
    if (given("png") == given("source"))
        arg_error(
            cmd, given("png") ? "/source" : "/png",
            "give `png` (a picture of the project) or `source` with `path` (a layer of an image document), not both "
            "and not neither.",
            "Examples: {\"png\":\"assets/art/hero.png\"} or {\"path\":\"art/hero.image.json\",\"source\":\"hero\","
            "\"out\":\"assets/art/hero.png\"}.");
    if (given("png") && given("path"))
        arg_error(cmd, "/path", "`path` goes with `source`; with `png` there is no document.", "Drop `path`.");
    // `out` is judged before any picture is read: a path that may not be written fails without any work
    std::string pngNorm;
    if (given("png")) {
        if (!a["png"].is_string())
            arg_error(cmd, "/png", "`png` is a project path, got " + describe_json_value(a["png"]) + ".",
                      "Example: \"assets/art/hero.png\".");
        auto n = fs::normalize_checked(a["png"].get<std::string>());
        if (!n.ok() || n->empty())
            arg_error(cmd, "/png", "'" + a["png"].get<std::string>() + "' is not a project-relative path.",
                      "Example: \"assets/art/hero.png\".");
        pngNorm = *n;
    }
    std::string outArg;
    if (given("out")) {
        if (!a["out"].is_string())
            arg_error(cmd, "/out", "`out` is a project-relative .png path, got " + describe_json_value(a["out"]) + ".",
                      "Example: \"assets/art/hero-clean.png\".");
        outArg = a["out"].get<std::string>();
    } else if (!pngNorm.empty()) {
        const std::size_t dot = pngNorm.rfind('.');
        const std::size_t slash = pngNorm.rfind('/');
        const bool hasExt = dot != std::string::npos && (slash == std::string::npos || dot > slash);
        outArg = (hasExt ? pngNorm.substr(0, dot) : pngNorm) + ".clean.png";
    } else if (!job.dryRun) {
        arg_error(cmd, "/out", "`out` is required with `source`: the project-relative .png the result is written to.",
                  "Example: \"out\":\"assets/art/hero-clean.png\", or \"dryRun\":true to only look at the result.");
    }
    if (!outArg.empty()) {
        auto n = fs::normalize_checked(outArg);
        if (!n.ok() || n->empty() || !ends_with(to_lower(*n), ".png"))
            arg_error(cmd, "/out", "'" + outArg + "' is not a project-relative .png path.",
                      "Example: \"assets/art/hero-clean.png\".");
        job.out = *n;
        if (!job.dryRun) {
            check_write_target(projectDir, job.out, cmd, "out");
            auto outPath = resolve_project_path(projectDir, job.out);
            if (!outPath.ok()) fail("invalid_argument", outPath.error().message, outPath.error().hint);
            std::error_code ec;
            if (job.out != pngNorm && !arg_bool(a, "overwrite", false) && stdfs::exists(*outPath, ec))
                fail("exists", "'" + job.out + "' already exists.",
                     "Pass \"overwrite\":true to replace it, choose another `out`, or leave `out` out to write next to "
                     "the "
                     "source.");
        }
    }
    const ImportLimits limits = assets_detail::project_import_limits_or_default(projectDir);
    if (!pngNorm.empty()) {
        auto img = read_project_picture(projectDir, pngNorm, limits);
        if (!img.ok())
            arg_error(cmd, "/png", "'" + pngNorm + "' is not a readable picture: " + img.error().message,
                      img.error().hint);
        job.image = std::move(*img);
        job.description = pngNorm;
    } else {
        DocFile d = open_doc(projectDir, arg_string(a, "path", true), cmd, false);
        LayerRef ref = find_layer(d.json, a["source"], cmd, "source");
        const int W = d.json.value("width", 0), H = d.json.value("height", 0);
        job.image = render_layer_alone(projectDir, *ref.layer, W, H, ref.parentX, ref.parentY, &job.warnings, &d.json);
        job.description = d.rel + " layer " + a["source"].dump();
    }
    return job;
}

// Writes the result (unless dry run) and adds the common members to the answer.
Json finish_job(const std::string& projectDir, const Job& job, const Image& result, Json extra) {
    extra["width"] = result.width;
    extra["height"] = result.height;
    extra["dryRun"] = job.dryRun;
    extra["written"] = false;
    if (!job.dryRun) {
        write_png_file(projectDir, job.out, result);
        extra["written"] = true;
        extra["out"] = job.out;
        auto path = resolve_project_path(projectDir, job.out);
        if (path.ok()) extra["$image"] = assets_detail::image_member(*path, false);
    } else {
        extra["$image"] =
            assets_detail::image_member(assets_detail::write_temporary_picture(projectDir, result, "clean"), true);
        if (!job.out.empty()) extra["wouldWrite"] = job.out;
    }
    extra["source"] = job.description;
    if (!job.warnings.empty()) extra["warnings"] = job.warnings;
    return extra;
}

std::string write_hint(const Job& job) {
    return "Run it again without dryRun to write " + (job.out.empty() ? std::string("`out`") : "'" + job.out + "'") +
           ".";
}

Json image_clean_edges(const std::string& projectDir, const Json& a) {
    const char* cmd = "image.clean_edges";
    check_arg_keys(cmd, a, "",
                   {"png", "path", "source", "matte", "strength", "radius", "trimRim", "out", "overwrite", "dryRun"});
    CleanEdgesOptions o;
    o.matte = colour_arg(cmd, a, "matte");
    o.strength =
        float(number_arg(cmd, a, "strength", 1.0, 0.0, 1.0, "1 takes the whole matte out of the edge, 0 nothing."));
    const double radius = number_arg(cmd, a, "radius", 1.0, 1.0, 8.0,
                                     "How far (in pixels) to look for the solid colour next to an edge pixel.");
    if (radius != std::floor(radius))
        arg_error(cmd, "/radius", "`radius` must be a whole number from 1 to 8.", "Example: \"radius\":2.");
    o.radius = int(radius);
    o.trimRim = arg_bool(a, "trimRim", true);
    Job job = open_job(projectDir, a, cmd);
    auto r = clean_edges_detailed(job.image, o);
    if (!r.ok()) fail("invalid_argument", r.error().message, r.error().hint);
    Json extra = Json::object();
    extra["matte"] = r->matte ? Json(hex_of(*r->matte)) : Json();
    extra["matteGiven"] = o.matte.has_value();
    extra["edgePixels"] = r->partialPixels;
    extra["fringePixels"] = r->fringePixels;
    extra["changedPixels"] = r->changedPixels;
    extra["trimmedPixels"] = r->trimmedPixels;
    extra["bledPixels"] = r->bledPixels;
    Json steps = Json::array();
    if (r->changedPixels == 0 && r->bledPixels == 0) {
        extra["note"] = o.matte ? "The matte colour you gave found nothing to change."
                                : "No fringe found: fewer than 5% of the partly transparent edge pixels are darker or "
                                  "lighter than the solid pixels they touch, so the visible pixels are unchanged.";
        steps.push_back("If the edge still looks wrong, pass `matte` (the colour the picture was cut against, like "
                        "\"#ffffff\") and a larger `radius`.");
    } else {
        steps.push_back("Check the result with assets.check_art: fringe.partial should be ok now.");
    }
    if (job.dryRun) steps.push_back(write_hint(job));
    Json out = finish_job(projectDir, job, r->image, std::move(extra));
    out["nextSteps"] = steps;
    return out;
}

Json image_remove_background(const std::string& projectDir, const Json& a) {
    const char* cmd = "image.remove_background";
    check_arg_keys(
        cmd, a, "",
        {"png", "path", "source", "colour", "tolerance", "softness", "contiguous", "out", "overwrite", "dryRun"});
    BackgroundKeyOptions o;
    o.colour = colour_arg(cmd, a, "colour");
    o.tolerance = float(number_arg(cmd, a, "tolerance", 0.1, 0.0, 1.0,
                                   "How far from the colour (distance 0..1, OKLab of the colours lifted a little "
                                   "towards grey so dark noise counts like light noise) a pixel still is background."));
    o.softness =
        float(number_arg(cmd, a, "softness", 0.05, 0.0, 1.0, "The width of the alpha ramp beyond the tolerance."));
    o.contiguous = arg_bool(a, "contiguous", true);
    Job job = open_job(projectDir, a, cmd);
    auto r = remove_background(job.image, o);
    if (!r.ok()) fail("invalid_argument", r.error().message, r.error().hint);
    Json extra = Json::object();
    extra["colour"] = hex_of(r->colour);
    extra["colourGiven"] = o.colour.has_value();
    if (!o.colour) extra["borderShare"] = std::round(double(r->borderShare) * 1000.0) / 1000.0;
    extra["coverage"] = std::round(double(r->coverage) * 1000.0) / 1000.0;
    if (r->coverage <= 0.0f)
        job.warnings.push_back("Nothing became transparent: raise `tolerance`, or check `colour` against the picture.");
    else if (r->coverage > 0.95f)
        job.warnings.push_back("More than 95% of the picture became transparent: the tolerance may be too high, or the "
                               "shape is close to the background colour.");
    Json steps = Json::array();
    steps.push_back("Look at $image; if a shade of the background is left, raise `tolerance`, if the shape lost pixels "
                    "lower it.");
    steps.push_back("Check the edge with assets.check_art, and fix leftovers with image.clean_edges.");
    if (job.dryRun) steps.push_back(write_hint(job));
    Json out = finish_job(projectDir, job, r->image, std::move(extra));
    out["nextSteps"] = steps;
    return out;
}

}  // namespace

void register_clean_commands(CommandRegistry& registry, const std::string& projectDir) {
    const Json pngProp = Json::parse(
        R"({"type":"string","description":"A picture of the project to clean (PNG, JPG, BMP, TGA), project-relative. Give this or `source`."})");
    const Json pathProp = Json::parse(
        R"({"type":"string","description":"The image document (ending in .image.json) that holds the layer `source`. Only read: the result goes to `out`."})");
    const Json sourceProp = Json::parse(
        R"({"description":"A layer of the document `path`, by name or index path like \"1/0\": the layer is drawn alone and cleaned. Give this or `png`."})");
    const Json outProp = Json::parse(
        R"({"type":"string","description":"The project-relative .png to write. Default with `png`: the same name with .clean.png (the source is not touched; pass the source's own path to replace it). Required with `source` unless `dryRun`."})");
    const Json overProp = Json::parse(
        R"({"type":"boolean","default":false,"description":"Replace `out` when it exists and is not the source picture itself."})");
    const Json dryProp = Json::parse(
        R"({"type":"boolean","default":false,"description":"Work out the result and return it as $image (a temporary file) without writing anything."})");

    auto add = [&](const char* name, const char* summary, const std::string& description, Json props,
                   Json (*fn)(const std::string&, const Json&)) {
        CommandInfo info;
        info.name = name;
        info.category = "assets";
        info.readOnly = false;
        info.summary = summary;
        info.description = description;
        props["png"] = pngProp;
        props["path"] = pathProp;
        props["source"] = sourceProp;
        props["out"] = outProp;
        props["overwrite"] = overProp;
        props["dryRun"] = dryProp;
        info.inputSchema = Json::object({{"type", "object"}, {"properties", props}});
        add_image_command(registry, info, [projectDir, fn](const Json& args) { return fn(projectDir, args); }, false);
    };

    add("image.clean_edges", "Remove the light or dark fringe along the edge of a cut-out sprite.",
        "Takes the matte colour out of the partly transparent pixels along the edge of a picture (the white halo of a "
        "sprite cut from a white background, the dark line of one cut from black) and gives the pixels that stay off "
        "the "
        "colour of the nearest solid pixel; transparent pixels next to the shape take the shape's colour so a smooth "
        "filter does not blend a dark line in. The alpha is kept. The matte is found from the edge itself unless you "
        "give "
        "`matte`; a picture whose edge has no fringe comes back unchanged (the colour of transparent pixels next to "
        "the shape that hold a far colour is still filled outward). Works on a PNG of the project or on a layer "
        "of "
        "an image document and writes a PNG (`out`), never the document. Result: the matte colour used, the edge and "
        "fringe pixel counts, the pixels changed, `$image` and nextSteps. assets.check_art offers it as the fix of "
        "fringe.partial and fringe.bleed.",
        Json::parse(R"({
            "matte":{"type":"string","description":"The colour the picture was cut out against, like \"#ffffff\". Default: estimated from the partly transparent edge pixels."},
            "strength":{"type":"number","minimum":0,"maximum":1,"default":1,"description":"How much of the matte is taken out of the edge colours, and how far the rim moves: 1 all, 0 nothing."},
            "radius":{"type":"integer","minimum":1,"maximum":8,"default":1,"description":"How many pixels away to look for the solid colour next to an edge pixel; a wide soft edge needs 2 or 3."},
            "trimRim":{"type":"boolean","default":true,"description":"Also thin the 1 px opaque rim of the matte colour that sits against another colour (only when a matte is known). A deliberate outline in the matte colour is such a rim: pass false to keep it."}
        })"),
        image_clean_edges);

    add("image.remove_background", "Make the flat background of a picture transparent.",
        "Keys out the background colour: pixels within `tolerance` (a perceptual distance, 0 the same colour, about "
        "0.9 black against white) of it become transparent, with an "
        "alpha "
        "ramp over `softness` beyond it, and the one-pixel rim that is a mix of the shape and the background gets the "
        "alpha "
        "of its mix and the shape's colour. Without `colour` it is the most common colour of the border, and the "
        "border "
        "must be near-flat (the error says so otherwise). With `contiguous` (default) only background that touches the "
        "border goes, so an eye of the same colour stays. A noisy or JPEG-blurred flat colour keys cleanly. Works on a "
        "PNG "
        "of the project or a layer of an image document and writes a PNG (`out`). Result: the colour used, the share "
        "of "
        "the border it covers, the share of the picture made transparent, `$image` and nextSteps.",
        Json::parse(R"({
            "colour":{"type":"string","description":"The background colour, like \"#00ff00\". Default: the most common colour of the picture's border."},
            "tolerance":{"type":"number","minimum":0,"maximum":1,"default":0.1,"description":"How far from the colour (a perceptual distance: 0 the same, about 0.9 black against white; OKLab of the colours lifted a little towards grey, so noise in the darks counts like noise in the lights) a pixel may be and still be background."},
            "softness":{"type":"number","minimum":0,"maximum":1,"default":0.05,"description":"The width of the band beyond `tolerance` (same distance) where alpha goes from 0 to 1 instead of cutting."},
            "contiguous":{"type":"boolean","default":true,"description":"Only the background that touches the border is removed. False removes the colour everywhere (also holes inside the shape)."}
        })"),
        image_remove_background);
}

}  // namespace fa::imgedit
