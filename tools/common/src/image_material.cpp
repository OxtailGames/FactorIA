// fa/tooling/image_material.h: albedo, height, normal, roughness and occlusion from one picture.
#include "fa/tooling/image_material.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <format>

#include "fa/core/det_math.h"
#include "fa/core/image_tools.h"
#include "fa/tooling/image_normal.h"
#include "fa/tooling/image_synth.h"
#include "fa/tooling/image_tile.h"
#include "fa/tooling/material_presets.h"

namespace fa {

namespace {

using Plane = std::vector<float>;

constexpr float kLumaFloor = 0.01f;  // added to linear luminance before the logarithm: black is not minus infinity

struct Field {
    int w = 0, h = 0;
    bool wrap = false;  // the picture repeats: windows reach around the edges
    std::size_t count() const { return std::size_t(w) * std::size_t(h); }
    int side() const { return std::max(w, h); }
};

int edge(int i, int n, bool wrap) {
    if (!wrap) return std::clamp(i, 0, n - 1);
    i %= n;
    return i < 0 ? i + n : i;
}

// The mean of a window of 2r+1 pixels along every row, then along every column (running sums: the cost does not depend
// on r).
void box_blur(const Field& f, Plane& p, int r) {
    if (r < 1) return;
    const double scale = 1.0 / double(2 * r + 1);
    Plane line;
    auto run = [&](std::size_t first, std::size_t stride, int n) {
        line.resize(std::size_t(n));
        for (int i = 0; i < n; ++i) line[std::size_t(i)] = p[first + std::size_t(i) * stride];
        double sum = 0;
        for (int k = -r; k <= r; ++k) sum += double(line[std::size_t(edge(k, n, f.wrap))]);
        for (int i = 0; i < n; ++i) {
            p[first + std::size_t(i) * stride] = float(sum * scale);
            sum += double(line[std::size_t(edge(i + r + 1, n, f.wrap))]) -
                   double(line[std::size_t(edge(i - r, n, f.wrap))]);
        }
    };
    for (int y = 0; y < f.h; ++y) run(std::size_t(y) * std::size_t(f.w), 1, f.w);
    for (int x = 0; x < f.w; ++x) run(std::size_t(x), std::size_t(f.w), f.h);
}

// Three box blurs are close to a Gaussian.
Plane blurred(const Field& f, const Plane& p, int r) {
    Plane out = p;
    for (int i = 0; i < 3; ++i) box_blur(f, out, r);
    return out;
}

double mean_of(const Plane& p) {
    double sum = 0;
    for (float v : p) sum += double(v);
    return p.empty() ? 0.0 : sum / double(p.size());
}

// The least-squares plane through a picture, as the change per pixel in x and y (around the centre).
struct Tilt {
    double x = 0, y = 0;
};
Tilt fit_tilt(const Field& f, const Plane& p) {
    const double cx = (f.w - 1) * 0.5, cy = (f.h - 1) * 0.5;
    double sx = 0, sy = 0, xx = 0, yy = 0;
    for (int y = 0; y < f.h; ++y)
        for (int x = 0; x < f.w; ++x) {
            const double v = double(p[std::size_t(y) * std::size_t(f.w) + std::size_t(x)]);
            const double dx = x - cx, dy = y - cy;
            sx += dx * v;
            sy += dy * v;
            xx += dx * dx;
            yy += dy * dy;
        }
    return {xx > 0 ? sx / xx : 0.0, yy > 0 ? sy / yy : 0.0};
}

std::uint8_t byte01(float v) { return std::uint8_t(std::clamp(v * 255.0f + 0.5f, 0.0f, 255.0f)); }

Image blank(int w, int h) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.assign(std::size_t(w) * std::size_t(h) * 4, 0);
    return img;
}

Image grey_image(const Field& f, const Plane& p) {
    Image img = blank(f.w, f.h);
    for (std::size_t i = 0; i < f.count(); ++i) {
        const std::uint8_t g = byte01(p[i]);
        img.rgba[i * 4] = img.rgba[i * 4 + 1] = img.rgba[i * 4 + 2] = g;
        img.rgba[i * 4 + 3] = 255;
    }
    return img;
}

const std::array<float, 256>& linear_table() {
    static const std::array<float, 256> table = [] {
        std::array<float, 256> t{};
        for (int i = 0; i < 256; ++i) t[std::size_t(i)] = preset_srgb_to_linear(float(i) / 255.0f);
        return t;
    }();
    return table;
}

// The picture in linear light, its transparent parts filled with its average colour.
struct Source {
    Plane r, g, b;
    double transparent = 0;  // the share of pixels with alpha under 255
    double clipped = 0;      // the share of pixels burnt out or black
};
Result<Source> read_source(const Image& img) {
    const std::size_t n = std::size_t(img.width) * std::size_t(img.height);
    const auto& lin = linear_table();
    double sum[3] = {0, 0, 0}, weight = 0;
    std::size_t seeThrough = 0, clipped = 0;
    for (std::size_t i = 0; i < n; ++i) {
        const std::uint8_t* p = &img.rgba[i * 4];
        const double a = p[3] / 255.0;
        for (int c = 0; c < 3; ++c) sum[c] += double(lin[p[c]]) * a;
        weight += a;
        if (p[3] != 255) ++seeThrough;
        if (p[3] != 0 && (std::max({p[0], p[1], p[2]}) <= 2 || std::min({p[0], p[1], p[2]}) >= 253)) ++clipped;
    }
    if (weight <= 0)
        return make_error("the picture is fully transparent: there is no surface in it.",
                          "Give a picture of the surface itself, opaque.");
    Source s;
    s.r.resize(n);
    s.g.resize(n);
    s.b.resize(n);
    const float mean[3] = {float(sum[0] / weight), float(sum[1] / weight), float(sum[2] / weight)};
    for (std::size_t i = 0; i < n; ++i) {
        const std::uint8_t* p = &img.rgba[i * 4];
        const float a = float(p[3]) / 255.0f;
        s.r[i] = lin[p[0]] * a + mean[0] * (1.0f - a);
        s.g[i] = lin[p[1]] * a + mean[1] * (1.0f - a);
        s.b[i] = lin[p[2]] * a + mean[2] * (1.0f - a);
    }
    s.transparent = double(seeThrough) / double(n);
    s.clipped = double(clipped) / double(n);
    return s;
}

Plane log_luminance(const Source& s) {
    Plane out(s.r.size());
    for (std::size_t i = 0; i < out.size(); ++i)
        out[i] = det::log(0.2126f * s.r[i] + 0.7152f * s.g[i] + 0.0722f * s.b[i] + kLumaFloor);
    return out;
}

// A large dark area with a sharp outline and the colour of the lit one: a cast shadow (or paint of the same hue, which
// no picture can tell apart).
bool has_hard_shadow(const Field& f, const Source& s, const Plane& luma) {
    if (std::min(f.w, f.h) < 32) return false;
    const Plane soft = blurred(f, luma, 1);
    const auto [lo, hi] = std::minmax_element(soft.begin(), soft.end());
    const float low = *lo, span = *hi - low;
    if (span < 0.9f) return false;
    // Otsu: the threshold that separates the two groups best.
    constexpr int kBins = 64;
    std::array<double, kBins> hist{};
    auto bin = [&](float v) { return std::clamp(int((v - low) / span * kBins), 0, kBins - 1); };
    for (float v : soft) hist[std::size_t(bin(v))] += 1.0;
    double total = 0, all = 0;
    for (int i = 0; i < kBins; ++i) total += hist[std::size_t(i)], all += hist[std::size_t(i)] * i;
    double below = 0, sumBelow = 0, best = -1;
    int cut = 0;
    for (int i = 0; i < kBins - 1; ++i) {
        below += hist[std::size_t(i)];
        sumBelow += hist[std::size_t(i)] * i;
        if (below <= 0 || below >= total) continue;
        const double d = sumBelow / below - (all - sumBelow) / (total - below);
        const double between = below * (total - below) * d * d;
        if (between > best) best = between, cut = i;
    }
    double n[2] = {0, 0}, level[2] = {0, 0}, rgb[2][3] = {{0, 0, 0}, {0, 0, 0}};
    std::size_t outline = 0;
    for (int y = 0; y < f.h; ++y)
        for (int x = 0; x < f.w; ++x) {
            const std::size_t i = std::size_t(y) * std::size_t(f.w) + std::size_t(x);
            const int k = bin(soft[i]) > cut ? 1 : 0;
            n[k] += 1;
            level[k] += double(soft[i]);
            rgb[k][0] += double(s.r[i]);
            rgb[k][1] += double(s.g[i]);
            rgb[k][2] += double(s.b[i]);
            if (x + 1 < f.w && (bin(soft[i + 1]) > cut ? 1 : 0) != k) ++outline;
            if (y + 1 < f.h && (bin(soft[i + std::size_t(f.w)]) > cut ? 1 : 0) != k) ++outline;
        }
    if (n[0] < total * 0.1 || n[1] < total * 0.1) return false;
    if (level[1] / n[1] - level[0] / n[0] < 0.9) return false;  // under 2.5 times the light
    if (double(outline) / total > 0.02) return false;           // many small shapes: the material's own pattern
    double difference = 0;
    const double sum0 = rgb[0][0] + rgb[0][1] + rgb[0][2], sum1 = rgb[1][0] + rgb[1][1] + rgb[1][2];
    if (sum0 <= 0 || sum1 <= 0) return false;
    for (int c = 0; c < 3; ++c) difference = std::max(difference, std::abs(rgb[0][c] / sum0 - rgb[1][c] / sum1));
    return difference < 0.06;
}

float percentile(Plane& scratch, double q) {
    const std::size_t k = std::size_t(q * double(scratch.size() - 1) + 0.5);
    std::nth_element(scratch.begin(), scratch.begin() + static_cast<std::ptrdiff_t>(k), scratch.end());
    return scratch[k];
}

// Several bands of the brightness of the albedo: grain, shapes and the large form. 0..1, 0.5 in the middle; a picture
// with little contrast stays near 0.5 instead of being stretched into relief.
Plane height_of(const Field& f, const Plane& luma, bool invert) {
    const int side = f.side();
    const Plane fine = blurred(f, luma, side >= 256 ? std::max(1, side / 1024) : 0);
    const Plane small = blurred(f, luma, std::max(1, side / 96));
    const Plane middle = blurred(f, luma, std::max(2, side / 24));
    const Plane large = blurred(f, luma, std::max(4, side / 8));
    Plane h(f.count());
    for (std::size_t i = 0; i < h.size(); ++i)
        h[i] = 0.5f * (fine[i] - small[i]) + 1.0f * (small[i] - middle[i]) + 0.7f * (middle[i] - large[i]);
    Plane scratch = h;
    const float low = percentile(scratch, 0.01), high = percentile(scratch, 0.99);
    const float range = std::max(high - low, 0.6f), centre = (low + high) * 0.5f;
    const float sign = invert ? -1.0f : 1.0f;
    for (float& v : h) v = std::clamp(0.5f + sign * (v - centre) / range, 0.0f, 1.0f);
    return h;
}

// How much of the sky the surface around each pixel hides: the highest horizon in eight directions.
Plane occlusion_of(const Field& f, const Image& height) {
    static constexpr int kDirs[8][2] = {{1, 0}, {1, 1}, {0, 1}, {-1, 1}, {-1, 0}, {-1, -1}, {0, -1}, {1, -1}};
    static constexpr int kSteps[] = {1, 2, 3, 5, 8, 12, 18, 27, 40, 60, 90};
    const int reach = std::max(2, f.side() / 24);
    const float depth = float(f.side()) / 40.0f;  // the whole height range, in pixels
    Plane out(f.count());
    for (int y = 0; y < f.h; ++y)
        for (int x = 0; x < f.w; ++x) {
            const std::size_t i = std::size_t(y) * std::size_t(f.w) + std::size_t(x);
            const int here = height.rgba[i * 4];
            float hidden = 0;
            for (const auto& d : kDirs) {
                const float unit = d[0] != 0 && d[1] != 0 ? 1.41421356f : 1.0f;
                float steepest = 0;
                for (int step : kSteps) {
                    if (step > reach) break;
                    const int sx = edge(x + d[0] * step, f.w, f.wrap), sy = edge(y + d[1] * step, f.h, f.wrap);
                    const int there =
                        height.rgba[(std::size_t(sy) * std::size_t(f.w) + std::size_t(sx)) * 4];
                    const float slope = float(there - here) / 255.0f * depth / (float(step) * unit);
                    steepest = std::max(steepest, slope);
                }
                hidden += steepest / std::sqrt(1.0f + steepest * steepest);
            }
            out[i] = std::clamp(1.0f - 0.9f * hidden / 8.0f, 0.25f, 1.0f);
        }
    return out;
}

void copy_pixel(const Image& from, int x, int y, Image& to, int tx, int ty) {
    const std::size_t a = (std::size_t(y) * std::size_t(from.width) + std::size_t(x)) * 4;
    const std::size_t b = (std::size_t(ty) * std::size_t(to.width) + std::size_t(tx)) * 4;
    for (std::size_t c = 0; c < 4; ++c) to.rgba[b + c] = from.rgba[a + c];
}

// The albedo's cut left its facing edge pixels within its own tolerance; a map computed from it magnifies what is left.
// The same join make_seamless ends with, on a finished map: the right column moves towards the left one and the bottom
// row towards the top one, no further than the seam check needs. A normal stays a unit vector.
void join_edges_of(Image& img, bool isNormal) {
    const int w = img.width, h = img.height;
    auto at = [&](int x, int y) { return &img.rgba[(std::size_t(y) * std::size_t(w) + std::size_t(x)) * 4]; };
    auto mix = [](const std::uint8_t* a, const std::uint8_t* b, int t, std::uint8_t* to) {
        for (int c = 0; c < 4; ++c) to[c] = std::uint8_t((a[c] * (255 - t) + b[c] * t + 127) / 255);
    };
    auto renormalise = [](std::uint8_t* p) {
        const float x = p[0] / 127.5f - 1.0f, y = p[1] / 127.5f - 1.0f, z = p[2] / 127.5f - 1.0f;
        const float length = std::sqrt(x * x + y * y + z * z);
        if (length <= 0.0f) return;
        p[0] = byte01(x / length * 0.5f + 0.5f);
        p[1] = byte01(y / length * 0.5f + 0.5f);
        p[2] = byte01(z / length * 0.5f + 0.5f);
    };
    int target = 256;
    // Joining changes the pixels the automatic tolerance is worked out from, so it may take a few rounds; a target of 0
    // makes the facing pixels equal, which always passes.
    for (int round = 0; round < 8; ++round) {
        const TileSeamReport report = check_tile_opposites(img, w, h, -1, false);
        if (report.seamless()) return;
        target = round >= 6 ? 0 : std::max(0, std::min(target - 1, report.tolerance - (isNormal ? 1 : 0)));
        auto move_towards = [&](std::uint8_t* pixel, const std::uint8_t* partner) {
            if (tile_pixel_distance(partner, pixel) <= target) return;
            int low = 0, high = 255;
            std::uint8_t mixed[4];
            while (high - low > 1) {
                const int mid = (low + high) / 2;
                mix(pixel, partner, mid, mixed);
                (tile_pixel_distance(partner, mixed) > target ? low : high) = mid;
            }
            mix(pixel, partner, high, pixel);
            if (isNormal && target > 0) renormalise(pixel);
        };
        // The four corners face each other both ways.
        for (std::uint8_t* corner : {at(w - 1, 0), at(0, h - 1), at(w - 1, h - 1)}) std::copy_n(at(0, 0), 4, corner);
        for (int y = 1; y < h - 1; ++y) move_towards(at(w - 1, y), at(0, y));
        for (int x = 1; x < w - 1; ++x) move_towards(at(x, h - 1), at(x, 0));
    }
}

float round2(double v) { return float(std::floor(std::clamp(v, 0.0, 1.0) * 100.0 + 0.5) / 100.0); }

}  // namespace

const char* material_map_name(MaterialMapKind kind) {
    static constexpr const char* kNames[kMaterialMapCount] = {"albedo", "height", "normal", "roughness", "occlusion"};
    return kNames[static_cast<std::size_t>(kind)];
}

Result<ImageMaterialMaps> make_material_maps(const Image& picture, const ImageMaterialOptions& options) {
    if (picture.width < 1 || picture.height < 1 ||
        picture.rgba.size() < std::size_t(picture.width) * std::size_t(picture.height) * 4)
        return make_error("the picture is empty.", "Give a picture with at least one pixel.");

    ImageMaterialMaps out;
    const int longest = std::max(picture.width, picture.height);
    const int wanted = options.size > 0 ? std::min(options.size, kImageMaterialMaxSize)
                                        : std::min(longest, kImageMaterialMaxSize);
    Image scaled;
    if (wanted != longest) {
        auto side = [&](int v) {
            return std::max(1, int((std::int64_t(v) * wanted + longest / 2) / longest));
        };
        scaled = resize_image(picture, side(picture.width), side(picture.height));
        if (options.size == 0)
            out.warnings.push_back(std::format("The picture is {} x {}: the maps are {} x {}, the largest made.",
                                               picture.width, picture.height, scaled.width, scaled.height));
        else if (wanted > longest)
            out.warnings.push_back("`size` is larger than the picture: enlarging adds no detail.");
    }
    const Image& img = wanted != longest ? scaled : picture;

    auto read = read_source(img);
    if (!read.ok()) return read.error();
    Source& src = *read;

    // The light of a photograph does not wrap around: it is estimated with windows that stop at the edges.
    Field f{img.width, img.height, false};
    const Plane luma = log_luminance(src);

    // The light: the tilt across the whole picture and, over what is left, its large soft patches.
    const Tilt tilt = fit_tilt(f, luma);
    const double cx = (f.w - 1) * 0.5, cy = (f.h - 1) * 0.5;
    Plane flat = luma;
    for (int y = 0; y < f.h; ++y)
        for (int x = 0; x < f.w; ++x)
            flat[std::size_t(y) * std::size_t(f.w) + std::size_t(x)] -= float(tilt.x * (x - cx) + tilt.y * (y - cy));
    const Plane patches = blurred(f, flat, std::max(1, f.side() / 8));
    const double level = mean_of(luma);
    const bool hardShadow = has_hard_shadow(f, src, luma);

    Image albedo = blank(f.w, f.h);
    for (int y = 0; y < f.h; ++y)
        for (int x = 0; x < f.w; ++x) {
            const std::size_t i = std::size_t(y) * std::size_t(f.w) + std::size_t(x);
            const double light = double(patches[i]) + tilt.x * (x - cx) + tilt.y * (y - cy);
            const float gain = std::clamp(det::exp(float(level - light)), 0.25f, 4.0f);
            std::uint8_t* p = &albedo.rgba[i * 4];
            p[0] = byte01(preset_linear_to_srgb(std::min(1.0f, src.r[i] * gain)));
            p[1] = byte01(preset_linear_to_srgb(std::min(1.0f, src.g[i] * gain)));
            p[2] = byte01(preset_linear_to_srgb(std::min(1.0f, src.b[i] * gain)));
            p[3] = 255;
        }

    // The cut comes before the other maps: they are read from the albedo that repeats, with windows that wrap around,
    // so they line up with it pixel for pixel and have no seam of their own.
    if (options.tile) {
        if (f.w < 8 || f.h < 8) {
            out.warnings.push_back("The picture is under 8 pixels a side: too small to cut into a tile, so the maps "
                                   "are written as they are.");
        } else {
            auto seamless = make_seamless(albedo);
            if (!seamless.ok()) return seamless.error();
            albedo = std::move(seamless->image);
            out.cut = true;
            out.edgeAdjusted = seamless->edgeAdjusted;
            f.wrap = true;
        }
    }

    // Height and roughness are read from the albedo, so that light is not taken for shape.
    const auto& lin = linear_table();
    for (std::size_t i = 0; i < f.count(); ++i) {
        src.r[i] = lin[albedo.rgba[i * 4]];
        src.g[i] = lin[albedo.rgba[i * 4 + 1]];
        src.b[i] = lin[albedo.rgba[i * 4 + 2]];
    }
    const Plane detail = log_luminance(src);
    Plane height = height_of(f, detail, options.invertHeight);

    const int window = std::max(1, f.side() / 128);
    Plane square(f.count());
    for (std::size_t i = 0; i < square.size(); ++i) square[i] = detail[i] * detail[i];
    Plane meanV = detail, meanSq = square;
    box_blur(f, meanV, window);
    box_blur(f, meanSq, window);
    const float rMin = std::clamp(std::min(options.roughnessMin, options.roughnessMax), 0.0f, 1.0f);
    const float rMax = std::clamp(std::max(options.roughnessMin, options.roughnessMax), 0.0f, 1.0f);
    Plane roughness(f.count());
    double contrast = 0;
    for (std::size_t i = 0; i < roughness.size(); ++i) {
        const float deviation = std::sqrt(std::max(0.0f, meanSq[i] - meanV[i] * meanV[i]));
        contrast += double(deviation);
        roughness[i] = std::clamp(deviation / 0.45f, 0.0f, 1.0f);
    }
    contrast /= double(f.count());
    // Bytes that stay inside the range after rounding.
    const int low = int(std::ceil(rMin * 255.0f - 0.001f)), high = std::max(low, int(std::floor(rMax * 255.0f + 0.001f)));
    for (float& v : roughness) v = float(low + int(v * float(high - low) + 0.5f)) / 255.0f;

    Image heightImage = grey_image(f, height);
    Image roughImage = grey_image(f, roughness);
    if (out.cut) {
        join_edges_of(heightImage, false);
        join_edges_of(roughImage, false);
    }
    Image normal = make_normal_map(heightImage, "height", 1.5, f.wrap);
    Image occlusion = grey_image(f, occlusion_of(f, heightImage));
    if (out.cut) {
        join_edges_of(normal, true);
        join_edges_of(occlusion, false);
    }

    // ---- how far to trust each map -------------------------------------------------------------------------------
    const Plane around = blurred(f, detail, std::max(1, f.side() / 8));
    double variance = 0;
    for (std::size_t i = 0; i < detail.size(); ++i) {
        const double d = double(detail[i]) - double(around[i]);
        variance += d * d;
    }
    variance /= double(detail.size());
    const bool flatPicture = variance < 0.03 * 0.03 && contrast < 0.03;
    const double across = std::abs(tilt.x) * f.w + std::abs(tilt.y) * f.h;  // in log units
    const bool oneSide = across > 0.35;
    const int smallSide = std::min(picture.width, picture.height);

    auto& maps = out.maps;
    auto map = [&](MaterialMapKind k) -> MaterialMap& { return maps[static_cast<std::size_t>(k)]; };
    map(MaterialMapKind::Albedo).image = std::move(albedo);
    map(MaterialMapKind::Height).image = std::move(heightImage);
    map(MaterialMapKind::Normal).image = std::move(normal);
    map(MaterialMapKind::Roughness).image = std::move(roughImage);
    map(MaterialMapKind::Occlusion).image = std::move(occlusion);

    std::array<double, kMaterialMapCount> trust = {0.9, 0.6, 0.6, 0.4, 0.5};
    map(MaterialMapKind::Height)
        .reasons.push_back(options.invertHeight
                               ? "Read from brightness: lighter is taken as deeper (invertHeight)."
                               : "Read from brightness: darker is taken as deeper. If light joints between dark stones "
                                 "come out raised, pass invertHeight.");
    map(MaterialMapKind::Normal).reasons.push_back("The slope of the height map, and no better than it.");
    map(MaterialMapKind::Roughness)
        .reasons.push_back("Contrast is not roughness: only the range is the surface's, the pattern is a guess.");
    map(MaterialMapKind::Occlusion).reasons.push_back("The hollows of the height map, and no better than it.");
    auto note = [&](MaterialMapKind k, double factor, const std::string& why) {
        trust[static_cast<std::size_t>(k)] *= factor;
        map(k).reasons.push_back(why);
    };
    const MaterialMapKind shaped[] = {MaterialMapKind::Height, MaterialMapKind::Normal, MaterialMapKind::Occlusion};
    if (smallSide < 128) {
        const std::string why =
            std::format("Too small ({} x {}): there is little detail to read.", picture.width, picture.height);
        for (std::size_t k = 0; k < kMaterialMapCount; ++k)
            note(static_cast<MaterialMapKind>(k), smallSide < 16 ? 0.2 : 0.6, why);
    }
    if (flatPicture) {
        const std::string why = "Flat picture: there is no light and dark to read a shape from.";
        for (MaterialMapKind k : shaped) note(k, 0.25, why);
        note(MaterialMapKind::Roughness, 0.5, why);
    }
    if (hardShadow) {
        const std::string why = "Hard shadow (or a large dark area of the same colour): a sharp edge of light cannot be "
                                "told from darker material, so it stays in the maps.";
        note(MaterialMapKind::Albedo, 0.4, why);
        for (MaterialMapKind k : shaped) note(k, 0.5, why);
        note(MaterialMapKind::Roughness, 0.8, why);
    }
    if (oneSide) {
        const std::string why = std::format(
            "Already lit from one side (one edge gets {:.1f} times the light of the other): the slope was removed, "
            "but the shading of each bump is still in the picture.",
            double(det::exp(float(std::min(across, 4.0)))));
        note(MaterialMapKind::Albedo, 0.8, why);
        for (MaterialMapKind k : shaped) note(k, 0.7, why);
    }
    if (src.clipped > 0.05)
        note(MaterialMapKind::Albedo, 0.8,
             std::format("{:.0f}% of the picture is burnt out or black: its colour is lost.", src.clipped * 100.0));
    if (src.transparent > 0.0)
        note(MaterialMapKind::Albedo, 0.7,
             "Part of the picture is transparent: it was filled with the average colour.");
    for (std::size_t k = 0; k < kMaterialMapCount; ++k) maps[k].confidence = round2(trust[k]);
    return out;
}

Image material_light_sheet(const ImageMaterialMaps& maps, bool repeat, int panelSide) {
    const Image& albedo = maps.image(MaterialMapKind::Albedo);
    const Image& normal = maps.image(MaterialMapKind::Normal);
    const Image& occlusion = maps.image(MaterialMapKind::Occlusion);
    Image sheet;
    if (albedo.empty() || normal.width != albedo.width || normal.height != albedo.height ||
        occlusion.width != albedo.width || occlusion.height != albedo.height)
        return sheet;

    Image shaded = albedo;
    for (std::size_t i = 0; i + 3 < shaded.rgba.size(); i += 4)
        for (std::size_t c = 0; c < 3; ++c)
            shaded.rgba[i + c] = std::uint8_t((int(shaded.rgba[i + c]) * int(occlusion.rgba[i]) + 127) / 255);

    const int copies = repeat ? 2 : 1;
    const int longest = std::max(albedo.width, albedo.height);
    const int one = std::clamp(panelSide / copies, 1, 1024);
    // A small picture is magnified by a whole factor, so that it can be looked at.
    const int zoom = std::max(1, one / longest);
    int w = albedo.width * zoom, h = albedo.height * zoom;
    Image base = shaded, bumps = normal;
    if (longest > one) {
        w = std::max(1, albedo.width * one / longest);
        h = std::max(1, albedo.height * one / longest);
        base = resize_image(shaded, w, h);
        bumps = resize_image(normal, w, h);
    } else if (zoom > 1) {
        auto magnify = [&](const Image& from) {
            Image big = blank(w, h);
            for (int y = 0; y < h; ++y)
                for (int x = 0; x < w; ++x) copy_pixel(from, x / zoom, y / zoom, big, x, y);
            return big;
        };
        base = magnify(shaded);
        bumps = magnify(normal);
    }

    static constexpr double kLights[3][2] = {{135.0, 45.0}, {0.0, 25.0}, {270.0, 45.0}};  // azimuth, elevation
    constexpr int kGap = 8;
    const int panelW = w * copies, panelH = h * copies;
    sheet = blank(panelW * 3 + kGap * 2, panelH);
    for (int k = 0; k < 3; ++k) {
        NormalLight light;
        light.point = false;
        light.azimuth = kLights[k][0];
        light.elevation = kLights[k][1];
        light.intensity = 0.8;
        const Image lit = light_with_normal_map(base, bumps, light, 0);
        for (int y = 0; y < panelH; ++y)
            for (int x = 0; x < panelW; ++x)
                copy_pixel(lit, x % w, y % h, sheet, k * (panelW + kGap) + x, y);
    }
    return sheet;
}

}  // namespace fa
