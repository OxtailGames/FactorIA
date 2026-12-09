// compare_images: the game picture against a reference, dimension by dimension (fa/tooling/image_compare.h).
#include "fa/tooling/image_compare.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <format>

#include "fa/tooling/art_check.h"

namespace fa {

namespace {

constexpr double kClusterRadius = 0.07;   // dominant colours: colours closer than this (OKLab) are one colour
constexpr double kMissingDistance = 0.08;  // a reference colour with no game colour this close is "lacking"
constexpr double kMissingShare = 0.03;     // ... when it covers at least this much of the reference
constexpr double kEdgeStep = 0.08;         // the lightness step between neighbours that counts as an edge
constexpr double kForegroundDistance = 0.08;

// The distance of two palette colours: OKLab with the lightness weighted 0.3, because how light a picture is has its own dimension
// (value); the palette is about which colours, hues and chroma.
double palette_distance(const OkLab& x, const OkLab& y) {
    const double dl = 0.3 * (x.L - y.L), da = x.a - y.a, db = x.b - y.b;
    return std::sqrt(dl * dl + da * da + db * db);
}

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }
double clamp01(double v) { return std::clamp(v, 0.0, 1.0); }

double srgb_to_linear(std::uint8_t v) {
    static const std::array<double, 256> lut = [] {
        std::array<double, 256> t{};
        for (std::size_t i = 0; i < 256; ++i) {
            const double c = double(i) / 255.0;
            t[i] = c <= 0.04045 ? c / 12.92 : std::pow((c + 0.055) / 1.055, 2.4);
        }
        return t;
    }();
    return lut[v];
}

std::string hex_of(double r, double g, double b) {
    auto byte = [](double v) { return int(std::clamp(std::lround(v), 0L, 255L)); };
    return std::format("#{:02x}{:02x}{:02x}", byte(r), byte(g), byte(b));
}

struct Cluster {
    double r = 0, g = 0, b = 0;  // mean colour, sRGB bytes
    double share = 0;            // of the picture
    OkLab lab;
    std::string hex;
};

struct Stats {
    std::size_t pixels = 0;
    double medL = 0, lowL = 0, highL = 0, medC = 0, spreadC = 0, edge = 0, coverage = 0;
    std::vector<Cluster> palette;
};

// Lays the picture over black and resamples it so its longer side is `size`.
Image prepare(const Image& src, int size) {
    Image flat;
    flat.width = src.width;
    flat.height = src.height;
    flat.rgba.resize(src.rgba.size());
    for (std::size_t i = 0; i + 3 < src.rgba.size(); i += 4) {
        const unsigned a = src.rgba[i + 3];
        for (std::size_t k = 0; k < 3; ++k) flat.rgba[i + k] = std::uint8_t((src.rgba[i + k] * a + 127) / 255);
        flat.rgba[i + 3] = 255;
    }
    const int longest = std::max(src.width, src.height);
    if (longest == size) return flat;
    const double scale = double(size) / double(longest);
    return resize_image(flat, std::max(1, int(std::lround(src.width * scale))),
                        std::max(1, int(std::lround(src.height * scale))));
}

double percentile(const std::vector<double>& sorted, double p) {
    if (sorted.empty()) return 0;
    return sorted[std::size_t(std::lround(p * double(sorted.size() - 1)))];
}

Stats measure(const Image& img, int paletteColours) {
    Stats s;
    const int w = img.width, h = img.height;
    s.pixels = std::size_t(w) * std::size_t(h);
    std::vector<double> L(s.pixels), A(s.pixels), B(s.pixels), C(s.pixels);
    for (std::size_t i = 0; i < s.pixels; ++i) {
        const OkLab lab = srgb_to_oklab(img.rgba[i * 4], img.rgba[i * 4 + 1], img.rgba[i * 4 + 2]);
        L[i] = lab.L;
        A[i] = lab.a;
        B[i] = lab.b;
        C[i] = std::sqrt(lab.a * lab.a + lab.b * lab.b);
    }
    {
        std::vector<double> sortedL = L, sortedC = C;
        std::sort(sortedL.begin(), sortedL.end());
        std::sort(sortedC.begin(), sortedC.end());
        s.lowL = percentile(sortedL, 0.05);
        s.medL = percentile(sortedL, 0.5);
        s.highL = percentile(sortedL, 0.95);
        s.medC = percentile(sortedC, 0.5);
        s.spreadC = percentile(sortedC, 0.9) - percentile(sortedC, 0.1);
    }
    // Edge density: Sobel on the lightness, divided by 4 so a step of d in L reads d.
    if (w >= 3 && h >= 3) {
        std::size_t edges = 0;
        auto at = [&](int x, int y) { return L[std::size_t(y) * std::size_t(w) + std::size_t(x)]; };
        for (int y = 1; y + 1 < h; ++y)
            for (int x = 1; x + 1 < w; ++x) {
                const double gx = (at(x + 1, y - 1) + 2 * at(x + 1, y) + at(x + 1, y + 1)) -
                                  (at(x - 1, y - 1) + 2 * at(x - 1, y) + at(x - 1, y + 1));
                const double gy = (at(x - 1, y + 1) + 2 * at(x, y + 1) + at(x + 1, y + 1)) -
                                  (at(x - 1, y - 1) + 2 * at(x, y - 1) + at(x + 1, y - 1));
                if (std::sqrt(gx * gx + gy * gy) / 4.0 >= kEdgeStep) ++edges;
            }
        s.edge = double(edges) / (double(w - 2) * double(h - 2));
    }
    // Dominant colours: the picture's colours (measure_art: every colour, or 5-bit bins past 512) merged within kClusterRadius.
    const ArtMeasure art = measure_art(img);
    struct Seed {
        OkLab lab;
        double r = 0, g = 0, b = 0, count = 0;
    };
    std::vector<Seed> seeds;
    for (const ArtColour& c : art.colours) {
        const OkLab lab = srgb_to_oklab(c.r, c.g, c.b);
        Seed* into = nullptr;
        for (Seed& sd : seeds)
            if (oklab_distance(sd.lab, lab) <= kClusterRadius) {
                into = &sd;
                break;
            }
        if (!into) {
            seeds.push_back({lab, 0, 0, 0, 0});
            into = &seeds.back();
        }
        into->r += double(c.r) * c.count;
        into->g += double(c.g) * c.count;
        into->b += double(c.b) * c.count;
        into->count += c.count;
    }
    std::stable_sort(seeds.begin(), seeds.end(), [](const Seed& x, const Seed& y) { return x.count > y.count; });
    const double total = double(std::max<std::uint64_t>(1, art.visible));
    for (std::size_t i = 0; i < seeds.size() && i < std::size_t(paletteColours); ++i) {
        Cluster c;
        c.r = seeds[i].r / seeds[i].count;
        c.g = seeds[i].g / seeds[i].count;
        c.b = seeds[i].b / seeds[i].count;
        c.share = seeds[i].count / total;
        c.lab = srgb_to_oklab(std::uint8_t(std::lround(c.r)), std::uint8_t(std::lround(c.g)), std::uint8_t(std::lround(c.b)));
        c.hex = hex_of(c.r, c.g, c.b);
        s.palette.push_back(std::move(c));
    }
    // Foreground coverage: pixels away from the commonest colour (the background, most of the time).
    if (!s.palette.empty()) {
        std::size_t fg = 0;
        const OkLab bg = s.palette.front().lab;
        for (std::size_t i = 0; i < s.pixels; ++i)
            if (oklab_distance({L[i], A[i], B[i]}, bg) > kForegroundDistance) ++fg;
        s.coverage = double(fg) / double(s.pixels);
    }
    return s;
}

std::string n2(double v) { return std::format("{:.2f}", v); }
std::string pct(double v) { return std::format("{:.0f}%", v * 100.0); }

Json colours_json(const std::vector<Cluster>& list) {
    Json out = Json::array();
    for (const Cluster& c : list) out.push_back(Json::object({{"hex", c.hex}, {"share", round3(c.share)}}));
    return out;
}

Json game_ref(double game, double reference) { return Json::object({{"game", round3(game)}, {"reference", round3(reference)}}); }

ImageDifference value_difference(const Stats& g, const Stats& r) {
    ImageDifference d;
    d.dimension = "value";
    d.measured = true;
    d.game = round3(g.medL);
    d.reference = round3(r.medL);
    const double gc = g.highL - g.lowL, rc = r.highL - r.lowL;
    d.severity = round3(clamp01(std::max({std::abs(g.medL - r.medL) / 0.25, std::abs(g.lowL - r.lowL) / 0.30,
                                          std::abs(g.highL - r.highL) / 0.30})));
    d.details = Json::object({{"low", game_ref(g.lowL, r.lowL)}, {"high", game_ref(g.highL, r.highL)}, {"contrast", game_ref(gc, rc)}});
    d.summary = std::format("Value: the median lightness is {} in the game and {} in the reference; the 5th to 95th percentile "
                            "range is {}..{} against {}..{}.",
                            n2(g.medL), n2(r.medL), n2(g.lowL), n2(g.highL), n2(r.lowL), n2(r.highL));
    std::vector<std::string> fixes;
    const double dm = g.medL - r.medL;
    if (std::abs(dm) >= 0.03)
        fixes.push_back(std::format("The game is {}: {} the mid tones (median lightness {} -> {}; lights, ambient colour, exposure "
                                    "or the base colours of the big surfaces).",
                                    dm < 0 ? "darker" : "brighter", dm < 0 ? "raise" : "lower", n2(g.medL), n2(r.medL)));
    if (gc < rc - 0.05)
        fixes.push_back(std::format("The game has less contrast ({} against {}): deepen the darks and lift the highlights.",
                                    n2(gc), n2(rc)));
    else if (gc > rc + 0.05)
        fixes.push_back(std::format("The game has more contrast ({} against {}): lift the darks and soften the highlights.",
                                    n2(gc), n2(rc)));
    d.fix = fixes.empty() ? "Lightness already matches the reference; nothing to change here." : "";
    for (std::size_t i = 0; i < fixes.size(); ++i) d.fix += (i ? " " : "") + fixes[i];
    return d;
}

ImageDifference saturation_difference(const Stats& g, const Stats& r) {
    ImageDifference d;
    d.dimension = "saturation";
    d.measured = true;
    d.game = round3(g.medC);
    d.reference = round3(r.medC);
    d.severity = round3(
        clamp01(std::max(std::abs(g.medC - r.medC) / 0.10, std::abs(g.spreadC - r.spreadC) / 0.15)));
    d.details = Json::object({{"spread", game_ref(g.spreadC, r.spreadC)}});
    d.summary = std::format("Saturation: the median chroma is {} in the game and {} in the reference; the spread is {} against {}.",
                            n2(g.medC), n2(r.medC), n2(g.spreadC), n2(r.spreadC));
    std::vector<std::string> fixes;
    const double dm = g.medC - r.medC;
    if (std::abs(dm) >= 0.02)
        fixes.push_back(std::format("The game is {} saturated ({} against {}): {} the chroma of the main colours.",
                                    dm < 0 ? "less" : "more", n2(g.medC), n2(r.medC), dm < 0 ? "raise" : "lower"));
    const double ds = g.spreadC - r.spreadC;
    if (std::abs(ds) >= 0.04)
        fixes.push_back(std::format("The game's colours are {} (spread {} against {}): {}.",
                                    ds < 0 ? "more uniform" : "more varied", n2(g.spreadC), n2(r.spreadC),
                                    ds < 0 ? "keep some areas muted and let the accents stand out"
                                           : "bring the muted areas and the accents closer"));
    d.fix = fixes.empty() ? "Saturation already matches the reference; nothing to change here." : "";
    for (std::size_t i = 0; i < fixes.size(); ++i) d.fix += (i ? " " : "") + fixes[i];
    return d;
}

ImageDifference silhouette_difference(const Stats& g, const Stats& r) {
    ImageDifference d;
    d.dimension = "silhouette";
    d.measured = true;
    d.game = round3(g.edge);
    d.reference = round3(r.edge);
    d.severity = round3(clamp01(std::max(std::abs(g.edge - r.edge) / 0.15, std::abs(g.coverage - r.coverage) / 0.5)));
    d.details = Json::object({{"coverage", game_ref(g.coverage, r.coverage)}});
    d.summary = std::format("Silhouette: {} of the game's pixels are edges against {} of the reference's; the foreground covers {} "
                            "against {}.",
                            pct(g.edge), pct(r.edge), pct(g.coverage), pct(r.coverage));
    std::vector<std::string> fixes;
    const double de = g.edge - r.edge;
    if (std::abs(de) >= 0.01)
        fixes.push_back(std::format("The game is {} ({} edges against {}): {}.", de > 0 ? "busier" : "flatter", pct(g.edge),
                                    pct(r.edge),
                                    de > 0 ? "merge small shapes, drop outlines and texture noise that the reference does not have"
                                           : "add edge definition: outlines, rim light or contrast between the shapes and the "
                                             "background"));
    const double dc = g.coverage - r.coverage;
    if (std::abs(dc) >= 0.1)
        fixes.push_back(std::format("The foreground fills {} of the game against {}: {}.", pct(g.coverage), pct(r.coverage),
                                    dc > 0 ? "leave more empty background around the subject"
                                           : "make the subject bigger or fill more of the frame"));
    d.fix = fixes.empty() ? "Edge density and foreground coverage already match the reference; nothing to change here." : "";
    for (std::size_t i = 0; i < fixes.size(); ++i) d.fix += (i ? " " : "") + fixes[i];
    return d;
}

// The mean distance from each colour of `from` to the nearest colour of `to`, weighted by share.
double mean_nearest(const std::vector<Cluster>& from, const std::vector<Cluster>& to) {
    double sum = 0, weight = 0;
    for (const Cluster& c : from) {
        double best = 1e9;
        for (const Cluster& t : to) best = std::min(best, palette_distance(c.lab, t.lab));
        sum += best * c.share;
        weight += c.share;
    }
    return weight > 0 && !to.empty() ? sum / weight : 0.0;
}

// The largest distance of a colour that covers kMissingShare or more of `from` to the nearest colour of `to`.
double worst_nearest(const std::vector<Cluster>& from, const std::vector<Cluster>& to) {
    double worst = 0;
    for (const Cluster& c : from) {
        if (c.share < kMissingShare) continue;
        double best = 1e9;
        for (const Cluster& t : to) best = std::min(best, palette_distance(c.lab, t.lab));
        if (!to.empty()) worst = std::max(worst, best);
    }
    return worst;
}

ImageDifference palette_difference(const Stats& g, const Stats& r) {
    ImageDifference d;
    d.dimension = "palette";
    d.measured = true;
    const double toRef = mean_nearest(g.palette, r.palette), toGame = mean_nearest(r.palette, g.palette);
    d.game = round3(toRef);
    d.reference = round3(toGame);
    d.severity = round3(clamp01(
        std::max(std::max(toRef, toGame) / 0.15, std::max(worst_nearest(g.palette, r.palette), worst_nearest(r.palette, g.palette)) / 0.2)));
    Json missing = Json::array();
    std::string lacking;
    for (const Cluster& c : r.palette) {
        const Cluster* nearest = nullptr;
        double best = 1e9;
        for (const Cluster& t : g.palette) {
            const double dist = palette_distance(c.lab, t.lab);
            if (dist < best) {
                best = dist;
                nearest = &t;
            }
        }
        if (c.share < kMissingShare || (nearest && best <= kMissingDistance)) continue;
        missing.push_back(Json::object({{"hex", c.hex},
                                        {"share", round3(c.share)},
                                        {"nearestGame", nearest ? nearest->hex : std::string()},
                                        {"distance", round3(nearest ? best : 0.0)}}));
        lacking += (lacking.empty() ? "" : ", ") + c.hex + " (" + pct(c.share) + ")";
    }
    d.details = Json::object({{"gameColours", colours_json(g.palette)},
                              {"referenceColours", colours_json(r.palette)},
                              {"missing", missing}});
    d.summary = std::format("Palette: the game's colours are {} from the reference's on average (OKLab) and the reference's are {} "
                            "from the game's{}.",
                            n2(toRef), n2(toGame),
                            lacking.empty() ? std::string(", with no reference colour missing")
                                            : "; the game lacks " + lacking);
    if (!lacking.empty())
        d.fix = "The game has no colour near " + lacking +
                ": add them to the palette (tint the lighting, the background or the main materials towards them), or use "
                "the palette they belong to.";
    else if (d.severity >= 0.2)
        d.fix = "The dominant colours are about right but their shares differ: change how much of the picture each one covers.";
    else
        d.fix = "The palette already matches the reference; nothing to change here.";
    return d;
}

ImageDifference ui_scale_difference(const Image& game, const ImageCompareOptions& o) {
    ImageDifference d;
    d.dimension = "uiScale";
    d.measured = false;
    std::string reason;
    if (!o.hasWidgets || o.widgets.empty()) {
        reason = "the game's widget rects were not given (or the scene has no widgets), so there is no UI to measure.";
    } else {
        std::vector<double> heights;
        for (const auto& w : o.widgets) heights.push_back(w[3]);
        std::sort(heights.begin(), heights.end());
        d.game = round3(percentile(heights, 0.5) / double(std::max(1, game.height)));
        reason = "a reference picture has no widget rects: telling its UI from the scene by pixels would be a guess, so only "
                 "the game's own number is given.";
    }
    d.details = Json::object({{"reason", reason}});
    d.summary = d.game > 0 ? "UI scale: the game's median widget is " + pct(d.game) + " of the picture height; the reference's "
                             "cannot be measured (" + reason + ")"
                           : "UI scale: not compared (" + reason + ")";
    return d;
}

}  // namespace

OkLab srgb_to_oklab(std::uint8_t r, std::uint8_t g, std::uint8_t b) {
    const double lr = srgb_to_linear(r), lg = srgb_to_linear(g), lb = srgb_to_linear(b);
    const double l = std::cbrt(0.4122214708 * lr + 0.5363325363 * lg + 0.0514459929 * lb);
    const double m = std::cbrt(0.2119034982 * lr + 0.6806995451 * lg + 0.1073969566 * lb);
    const double s = std::cbrt(0.0883024619 * lr + 0.2817188376 * lg + 0.6299787005 * lb);
    return {0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s, 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
            0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s};
}

double oklab_distance(const OkLab& x, const OkLab& y) {
    const double dl = x.L - y.L, da = x.a - y.a, db = x.b - y.b;
    return std::sqrt(dl * dl + da * da + db * db);
}

Result<ImageComparison> compare_images(const Image& game, const Image& reference, const ImageCompareOptions& options) {
    if (options.size < 32 || options.size > 1024)
        return Error{"compare size " + std::to_string(options.size) + " is out of range", "Use a size from 32 to 1024."};
    if (options.paletteColours < 2 || options.paletteColours > 12)
        return Error{"paletteColours " + std::to_string(options.paletteColours) + " is out of range",
                     "Use a number of colours from 2 to 12."};
    if (game.width < 1 || game.height < 1 || game.rgba.size() < std::size_t(game.width) * std::size_t(game.height) * 4)
        return Error{"the game picture is empty", "Capture the game again; a scene that draws nothing still gives a picture."};
    if (reference.width < 1 || reference.height < 1 ||
        reference.rgba.size() < std::size_t(reference.width) * std::size_t(reference.height) * 4)
        return Error{"the reference picture is empty", "Check that the reference file is a picture or a video that decodes."};
    const Stats g = measure(prepare(game, options.size), options.paletteColours);
    const Stats r = measure(prepare(reference, options.size), options.paletteColours);
    ImageComparison out;
    out.differences.push_back(palette_difference(g, r));
    out.differences.push_back(value_difference(g, r));
    out.differences.push_back(saturation_difference(g, r));
    out.differences.push_back(silhouette_difference(g, r));
    out.differences.push_back(ui_scale_difference(game, options));
    std::stable_sort(out.differences.begin(), out.differences.end(),
                     [](const ImageDifference& x, const ImageDifference& y) { return x.severity > y.severity; });
    return out;
}

}  // namespace fa
