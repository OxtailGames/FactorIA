// Directions from one illustration: direction names, the clean-up of a provider's sheet and the drift measures (fa/ai/directions.h).
#include "fa/ai/directions.h"

#include <algorithm>
#include <array>
#include <cctype>
#include <cmath>
#include <cstdint>
#include <format>
#include <unordered_map>

#include "fa/core/det_math.h"
#include "fa/core/palette.h"
#include "fa/core/strings.h"
#include "fa/tooling/image_clean.h"
#include "fa/tooling/palette.h"
#include "fa/tooling/sheet_tools.h"

namespace fa::ai {

namespace {

constexpr int kInkAlpha = 8;  // the alpha above which a pixel is ink (as fix_sheet)
constexpr float kPixelArtConfidence = 0.55f;
constexpr double kFarColour = 0.15;  // OKLab distance beyond which an ink pixel is "far" from every illustration colour

struct Box {
    int x0 = 0, y0 = 0, x1 = -1, y1 = -1;  // inclusive; x1 < x0 = no ink
    bool empty() const { return x1 < x0 || y1 < y0; }
    int width() const { return empty() ? 0 : x1 - x0 + 1; }
    int height() const { return empty() ? 0 : y1 - y0 + 1; }
};

Box ink_box(const Image& img) {
    Box b;
    b.x0 = img.width;
    b.y0 = img.height;
    for (int y = 0; y < img.height; ++y) {
        for (int x = 0; x < img.width; ++x) {
            if (img.rgba[(static_cast<std::size_t>(y) * img.width + x) * 4 + 3] <= kInkAlpha) continue;
            b.x0 = std::min(b.x0, x);
            b.y0 = std::min(b.y0, y);
            b.x1 = std::max(b.x1, x);
            b.y1 = std::max(b.y1, y);
        }
    }
    if (b.x1 < b.x0) return Box{};
    return b;
}

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

double median(std::vector<double> v) {
    if (v.empty()) return 0;
    std::sort(v.begin(), v.end());
    const std::size_t n = v.size();
    return n % 2 ? v[n / 2] : (v[n / 2 - 1] + v[n / 2]) / 2;
}

// Share of the border pixels of `img` that are transparent (alpha below 128).
double transparent_border_share(const Image& img) {
    std::size_t total = 0, clear = 0;
    const auto look = [&](int x, int y) {
        ++total;
        if (img.rgba[(static_cast<std::size_t>(y) * img.width + x) * 4 + 3] < 128) ++clear;
    };
    for (int x = 0; x < img.width; ++x) {
        look(x, 0);
        look(x, img.height - 1);
    }
    for (int y = 1; y + 1 < img.height; ++y) {
        look(0, y);
        look(img.width - 1, y);
    }
    return total ? static_cast<double>(clear) / static_cast<double>(total) : 0;
}

// OKLab of an sRGB byte colour, in double with fa::det pow and cbrt: the drift thresholds below (and so `ok` and `farShare`)
// must not flip because one platform's libm rounds the last digit of powf or cbrtf differently.
std::array<double, 3> lab_of(std::uint8_t r8, std::uint8_t g8, std::uint8_t b8) {
    auto lin = [](double c) { return c <= 0.04045 ? c / 12.92 : det::f64::pow((c + 0.055) / 1.055, 2.4); };
    const double r = lin(r8 / 255.0), g = lin(g8 / 255.0), b = lin(b8 / 255.0);
    const double l = det::f64::cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    const double m = det::f64::cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    const double s = det::f64::cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    return {0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
            1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
            0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s};
}

double lab_distance(const std::array<double, 3>& a, const std::array<double, 3>& b) {
    return std::sqrt((a[0] - b[0]) * (a[0] - b[0]) + (a[1] - b[1]) * (a[1] - b[1]) + (a[2] - b[2]) * (a[2] - b[2]));
}

std::vector<std::array<double, 3>> labs_of(const Palette& palette) {
    std::vector<std::array<double, 3>> out;
    for (const PaletteColor& c : palette.colors) out.push_back(lab_of(c.r, c.g, c.b));
    return out;
}

double nearest_distance(const std::array<double, 3>& lab, const std::vector<std::array<double, 3>>& palette) {
    double best = 1e9;
    for (const auto& p : palette) best = std::min(best, lab_distance(lab, p));
    return best;
}

std::string lower_key(const std::string& name) {
    std::string out;
    for (const char c : name) {
        const unsigned char u = static_cast<unsigned char>(c);
        if (c == ' ' || c == '_' || c == '-')
            out.push_back('-');
        else
            out.push_back(static_cast<char>(std::tolower(u)));
    }
    while (!out.empty() && out.front() == '-') out.erase(out.begin());
    while (!out.empty() && out.back() == '-') out.pop_back();
    return out;
}

// The average silhouette of a sheet, on a 32 x 32 grid over the union ink box of its frames.
std::vector<double> mean_silhouette(std::span<const Image> frames) {
    constexpr int kSide = 32;
    std::vector<double> out(static_cast<std::size_t>(kSide) * kSide, 0.0);
    Box all;
    all.x0 = 1 << 30;
    all.y0 = 1 << 30;
    for (const Image& f : frames) {
        const Box b = ink_box(f);
        if (b.empty()) continue;
        all.x0 = std::min(all.x0, b.x0);
        all.y0 = std::min(all.y0, b.y0);
        all.x1 = std::max(all.x1, b.x1);
        all.y1 = std::max(all.y1, b.y1);
    }
    if (all.empty() || all.x0 > all.x1) return out;
    Image mask;
    mask.width = all.width();
    mask.height = all.height();
    for (const Image& f : frames) {
        if (f.width <= all.x1 || f.height <= all.y1) continue;
        mask.rgba.assign(static_cast<std::size_t>(mask.width) * mask.height * 4, 255);
        for (int y = 0; y < mask.height; ++y)
            for (int x = 0; x < mask.width; ++x) {
                const std::uint8_t a = f.rgba[(static_cast<std::size_t>(all.y0 + y) * f.width + all.x0 + x) * 4 + 3];
                const std::size_t i = (static_cast<std::size_t>(y) * mask.width + x) * 4;
                mask.rgba[i] = mask.rgba[i + 1] = mask.rgba[i + 2] = a > kInkAlpha ? 255 : 0;
            }
        const Image small = resize_image(mask, kSide, kSide);
        for (std::size_t i = 0; i < out.size(); ++i) out[i] += small.rgba[i * 4] / 255.0;
    }
    for (double& v : out) v /= static_cast<double>(std::max<std::size_t>(1, frames.size()));
    return out;
}

double overlap(const std::vector<double>& a, const std::vector<double>& b) {
    double lo = 0, hi = 0;
    for (std::size_t i = 0; i < a.size() && i < b.size(); ++i) {
        lo += std::min(a[i], b[i]);
        hi += std::max(a[i], b[i]);
    }
    return hi > 0 ? lo / hi : 0;
}

std::vector<double> mirrored_silhouette(const std::vector<double>& s) {
    constexpr int kSide = 32;
    std::vector<double> out(s.size(), 0.0);
    for (int y = 0; y < kSide; ++y)
        for (int x = 0; x < kSide; ++x)
            out[static_cast<std::size_t>(y) * kSide + x] = s[static_cast<std::size_t>(y) * kSide + (kSide - 1 - x)];
    return out;
}

}  // namespace

// ---- directions -------------------------------------------------------------------------------------------------

const std::vector<std::string>& all_direction_names() {
    static const std::vector<std::string> names = {"down", "down-left", "left",  "up-left",
                                                   "up",   "up-right",  "right", "down-right"};
    return names;
}

Result<std::vector<std::string>> parse_directions(const Json& value, const std::string& pointer) {
    const std::vector<std::string> four = {"down", "left", "right", "up"};
    if (value.is_null()) return four;
    const auto shorthand = [&](int n) -> std::vector<std::string> { return n == 4 ? four : all_direction_names(); };
    if (value.is_number_integer()) {
        const i64 n = value.get<i64>();
        if (n == 4 || n == 8) return shorthand(static_cast<int>(n));
    } else if (value.is_string()) {
        const std::string text = lower_key(value.get<std::string>());
        if (text == "4" || text == "8") return shorthand(text == "4" ? 4 : 8);
    }
    if (!value.is_array()) {
        return make_error(
            std::format("{}: must be a list of direction names, or 4 or 8", pointer),
            "For example [\"down\",\"left\",\"right\",\"up\"], or 8 for all eight (down, down-left, left, up-left, up, "
            "up-right, right, down-right).");
    }
    if (value.empty()) {
        return make_error(
            std::format("{}: the list is empty", pointer),
            "Name at least one direction, for example [\"left\"], or leave `directions` out for the four.");
    }
    std::vector<std::string> out;
    for (std::size_t i = 0; i < value.size(); ++i) {
        const std::string at = std::format("{}/{}", pointer, i);
        if (!value[i].is_string())
            return make_error(at + ": a direction is a name such as \"left\"",
                              "The directions are " + join(all_direction_names(), ", ") + ".");
        const std::string name = lower_key(value[i].get<std::string>());
        const auto& known = all_direction_names();
        if (std::find(known.begin(), known.end(), name) == known.end()) {
            return make_error(std::format("{}: unknown direction '{}'", at, value[i].get<std::string>()),
                              did_you_mean(name, known) + " The directions are " + join(known, ", ") + ".");
        }
        if (std::find(out.begin(), out.end(), name) != out.end())
            return make_error(std::format("{}: '{}' is listed twice", at, name), "Name each direction once.");
        out.push_back(name);
    }
    return out;
}

std::string mirrored_direction(const std::string& direction) {
    if (direction == "left") return "right";
    if (direction == "right") return "left";
    if (direction == "down-left") return "down-right";
    if (direction == "down-right") return "down-left";
    if (direction == "up-left") return "up-right";
    if (direction == "up-right") return "up-left";
    return {};
}

std::string direction_prompt_text(const std::string& d) {
    if (d == "down") return "front view, facing the camera (the character walks towards the bottom of the picture)";
    if (d == "up") return "back view, facing away from the camera (the character walks towards the top of the picture)";
    if (d == "left") return "side view, facing the LEFT of the picture (the character walks towards the left)";
    if (d == "right") return "side view, facing the RIGHT of the picture (the character walks towards the right)";
    if (d == "down-left") return "three-quarter front view, facing the camera and the LEFT of the picture";
    if (d == "down-right") return "three-quarter front view, facing the camera and the RIGHT of the picture";
    if (d == "up-left") return "three-quarter back view, facing away from the camera towards the LEFT of the picture";
    if (d == "up-right") return "three-quarter back view, facing away from the camera towards the RIGHT of the picture";
    return d;
}

// ---- pictures ---------------------------------------------------------------------------------------------------

Image mirror_horizontal(const Image& image) {
    Image out = image;
    for (int y = 0; y < image.height; ++y)
        for (int x = 0; x < image.width; ++x) {
            const std::uint8_t* from = &image.rgba[(static_cast<std::size_t>(y) * image.width + x) * 4];
            std::uint8_t* to = &out.rgba[(static_cast<std::size_t>(y) * image.width + (image.width - 1 - x)) * 4];
            std::copy(from, from + 4, to);
        }
    return out;
}

Image pack_row(std::span<const Image> frames) {
    Image out;
    if (frames.empty() || frames[0].empty()) return out;
    const int w = frames[0].width, h = frames[0].height;
    for (const Image& f : frames)
        if (f.width != w || f.height != h) return out;
    const std::uint64_t total = static_cast<std::uint64_t>(w) * frames.size();
    if (total > static_cast<std::uint64_t>(kMaxImageSide)) return out;
    out.width = static_cast<int>(total);
    out.height = h;
    out.rgba.assign(static_cast<std::size_t>(out.width) * h * 4, 0);
    for (std::size_t i = 0; i < frames.size(); ++i)
        for (int y = 0; y < h; ++y)
            std::copy_n(&frames[i].rgba[static_cast<std::size_t>(y) * w * 4], static_cast<std::size_t>(w) * 4,
                        &out.rgba[(static_cast<std::size_t>(y) * out.width + static_cast<std::size_t>(i) * w) * 4]);
    return out;
}

Image pack_grid(std::span<const Image> frames, int columns) {
    Image out;
    if (frames.empty() || frames[0].empty() || columns < 1) return out;
    const int w = frames[0].width, h = frames[0].height;
    for (const Image& f : frames)
        if (f.width != w || f.height != h) return out;
    const int cols = std::min<int>(columns, static_cast<int>(frames.size()));
    const std::uint64_t rows = (frames.size() + static_cast<std::size_t>(cols) - 1) / static_cast<std::size_t>(cols);
    const std::uint64_t pw = static_cast<std::uint64_t>(w) * static_cast<std::uint64_t>(cols),
                        ph = static_cast<std::uint64_t>(h) * rows;
    if (pw > static_cast<std::uint64_t>(kMaxImageSide) || ph > static_cast<std::uint64_t>(kMaxImageSide)) return out;
    out.width = static_cast<int>(pw);
    out.height = static_cast<int>(ph);
    out.rgba.assign(static_cast<std::size_t>(pw) * static_cast<std::size_t>(ph) * 4, 0);
    for (std::size_t i = 0; i < frames.size(); ++i) {
        const std::size_t cx = (i % static_cast<std::size_t>(cols)) * static_cast<std::size_t>(w);
        const std::size_t cy = (i / static_cast<std::size_t>(cols)) * static_cast<std::size_t>(h);
        for (int y = 0; y < h; ++y)
            std::copy_n(&frames[i].rgba[static_cast<std::size_t>(y) * w * 4], static_cast<std::size_t>(w) * 4,
                        &out.rgba[((cy + static_cast<std::size_t>(y)) * pw + cx) * 4]);
    }
    return out;
}

// ---- clean-up ---------------------------------------------------------------------------------------------------

Image illustration_subject(const Image& illustration) {
    if (illustration.empty() || transparent_border_share(illustration) >= 0.5) return illustration;
    auto keyed = remove_background(illustration);
    return keyed ? std::move(keyed->image) : illustration;
}

Result<CleanedDirection> clean_direction_sheet(const Image& sheet, int columns, int rows, int frameCount,
                                               const Image& illustration, const CleanDirectionOptions& options) {
    if (columns < 1 || rows < 1 || frameCount < 1 || frameCount > columns * rows || sheet.empty() ||
        sheet.width % columns != 0 || sheet.height % rows != 0) {
        return make_error(
            std::format("the sheet is {}x{} px, which does not cut into {} frames in {} columns by {} rows",
                        sheet.width, sheet.height, frameCount, columns, rows),
            "The provider's picture is resized to the sheet size before this; this is a bug if you see it.");
    }
    CleanedDirection out;
    const int fw = sheet.width / columns, fh = sheet.height / rows;
    std::vector<Image> frames;
    for (int i = 0; i < frameCount; ++i) {
        const int cx = (i % columns) * fw, cy = (i / columns) * fh;
        Image f;
        f.width = fw;
        f.height = fh;
        f.rgba.resize(static_cast<std::size_t>(fw) * fh * 4);
        for (int y = 0; y < fh; ++y)
            std::copy_n(
                &sheet.rgba[(static_cast<std::size_t>(cy + y) * sheet.width + static_cast<std::size_t>(cx)) * 4],
                static_cast<std::size_t>(fw) * 4, &f.rgba[static_cast<std::size_t>(y) * fw * 4]);
        frames.push_back(std::move(f));
    }

    // 1. the background: one colour keyed out of every frame, unless the provider already made it transparent
    double clear = 0;
    for (const Image& f : frames) clear += transparent_border_share(f);
    clear /= frameCount;
    if (clear >= 0.5) {
        out.notes.push_back("The provider returned a transparent background; it was kept.");
    } else if (options.transparent) {
        auto keyed = key_clip_background(frames);
        if (keyed) {
            out.notes.push_back(
                std::format("The flat background (#{:02x}{:02x}{:02x}) was made transparent in every frame.",
                            keyed->colour.r, keyed->colour.g, keyed->colour.b));
        } else {
            out.notes.push_back("The background was left as it is: " + keyed.error().message + " " +
                                keyed.error().hint);
        }
    }

    // 2. the fringe of the edges
    int fringe = 0;
    for (Image& f : frames) {
        auto cleaned = clean_edges_detailed(f);
        if (!cleaned) {
            out.notes.push_back("Edges were left as they are: " + cleaned.error().message);
            break;
        }
        fringe += cleaned->changedPixels;
        f = std::move(cleaned->image);
    }
    if (fringe > 0) out.notes.push_back(std::format("{} edge pixels lost their background fringe.", fringe));

    // 3. one pivot, one cell, one facing
    SheetFixOptions fix;
    fix.mirrorAuto = options.mirrorAuto;
    fix.clips = {{0, frameCount - 1}};
    auto fixed = fix_sheet(frames, fix);
    if (!fixed) return fixed.error();
    out.drawn = std::move(fixed->frames);
    for (const std::string& n : fixed->report.notes) out.notes.push_back(n);
    if (!fixed->report.mirrored.empty())
        out.notes.push_back(std::format("{} frame(s) faced the other way than their neighbours and were flipped.",
                                        fixed->report.mirrored.size()));
    out.notes.push_back(std::format("The frames stand on one baseline in a {}x{} cell.", fixed->report.cellWidth,
                                    fixed->report.cellHeight));
    out.frames = out.drawn;

    // 4. pixel art: the same art-pixel size in every frame and the illustration's colours
    if (options.snapPixelArt && !illustration.empty()) {
        auto grid = detect_pixel_grid(illustration);
        if (grid && grid->confidence >= kPixelArtConfidence) {
            const Box subject = ink_box(illustration_subject(illustration));
            int tallest = 0;
            for (const Image& f : out.drawn) tallest = std::max(tallest, ink_box(f).height());
            const double artHeight = subject.empty() ? 0 : subject.height() / std::max(1.0, grid->cellHeight);
            const double cell = artHeight >= 1 ? tallest / artHeight : 0;
            if (cell >= 1.5) {
                PixelGrid frameGrid;
                frameGrid.cellWidth = frameGrid.cellHeight = cell;
                frameGrid.columns = std::max(1, static_cast<int>(std::floor(out.drawn[0].width / cell)));
                frameGrid.rows = std::max(1, static_cast<int>(std::floor(out.drawn[0].height / cell)));
                frameGrid.confidence = 1;
                frameGrid.method = "illustration";
                std::vector<Image> snapped;
                bool all = true;
                for (const Image& f : out.drawn) {
                    auto s = snap_to_pixel_grid(f, frameGrid);
                    if (!s) {
                        out.notes.push_back("The frames were not snapped to the pixel grid: " + s.error().message);
                        all = false;
                        break;
                    }
                    snapped.push_back(std::move(*s));
                }
                if (all) {
                    out.frames = std::move(snapped);
                    out.pixelArt = true;
                    out.artPixel = cell;
                    out.notes.push_back(
                        std::format("The illustration is pixel art ({} px per art pixel, confidence {:.2f}): "
                                    "every frame was snapped to one art pixel of {:.1f} px.",
                                    round3(grid->cellHeight), grid->confidence, cell));
                    if (!options.keepPalette) {
                        auto palette = palette_from_image(illustration);
                        const Palette colours = palette ? std::move(*palette) : quantize_colours(illustration, 32);
                        if (!colours.empty()) {
                            const RgbPalette rgb = to_rgb_palette(colours);
                            for (Image& f : out.frames) f = quantize_to_palette(f, rgb);
                            out.notes.push_back(
                                std::format("The frames use the {} colours of the illustration.", colours.size()));
                        }
                    }
                }
            }
        }
    }
    return out;
}

// ---- drift ------------------------------------------------------------------------------------------------------

Json DirectionDrift::to_json() const {
    Json j = Json::object({{"paletteDrift", round3(paletteDrift)},
                           {"farShare", round3(farShare)},
                           {"aspectDrift", round3(aspectDrift)},
                           {"heightSpread", round3(heightSpread)},
                           {"proportionDrift", round3(proportionDrift)},
                           {"ok", ok}});
    if (!reasons.empty()) j["reasons"] = reasons;
    return j;
}

Result<DirectionDrift> measure_drift(const Image& illustration, std::span<const Image> frames,
                                     const DriftLimits& limits) {
    const Image subject = illustration_subject(illustration);
    const Box ref = ink_box(subject);
    if (ref.empty())
        return make_error("the illustration has no visible pixels to compare with",
                          "Use a picture of the character on a flat or transparent background.");
    std::vector<double> heights, aspects;
    for (const Image& f : frames) {
        const Box b = ink_box(f);
        if (b.empty()) continue;
        heights.push_back(b.height());
        aspects.push_back(static_cast<double>(b.width()) / b.height());
    }
    if (heights.empty())
        return make_error("the sheet has no visible pixels to measure", "The frames came back empty: make them again.");
    DirectionDrift d;

    // palette: the 16 main colours of each, nearest distance both ways
    const Image strip = pack_row(frames);
    const Palette refPalette = quantize_colours(subject, 16);
    const Palette sheetPalette = quantize_colours(strip.empty() ? subject : strip, 16);
    const auto refLab = labs_of(refPalette), sheetLab = labs_of(sheetPalette);
    if (!refLab.empty() && !sheetLab.empty()) {
        double a = 0, b = 0;
        for (const auto& l : refLab) a += nearest_distance(l, sheetLab);
        for (const auto& l : sheetLab) b += nearest_distance(l, refLab);
        d.paletteDrift = (a / static_cast<double>(refLab.size()) + b / static_cast<double>(sheetLab.size())) / 2;
        std::unordered_map<std::uint32_t, double> cache;
        std::size_t ink = 0, far = 0;
        for (std::size_t i = 0; i + 3 < strip.rgba.size(); i += 4) {
            if (strip.rgba[i + 3] < 128) continue;
            ++ink;
            const std::uint32_t key =
                (std::uint32_t(strip.rgba[i]) << 16) | (std::uint32_t(strip.rgba[i + 1]) << 8) | strip.rgba[i + 2];
            auto it = cache.find(key);
            if (it == cache.end())
                it = cache
                         .emplace(key,
                                  nearest_distance(lab_of(strip.rgba[i], strip.rgba[i + 1], strip.rgba[i + 2]), refLab))
                         .first;
            if (it->second > kFarColour) ++far;
        }
        d.farShare = ink ? static_cast<double>(far) / static_cast<double>(ink) : 0;
    }

    // proportions
    const double refAspect = static_cast<double>(ref.width()) / ref.height();
    d.aspectDrift = std::abs(median(aspects) / refAspect - 1.0);
    const double medH = median(heights);
    const auto [lo, hi] = std::minmax_element(heights.begin(), heights.end());
    d.heightSpread = medH > 0 ? (*hi - *lo) / medH : 0;
    d.proportionDrift = std::max(d.aspectDrift, d.heightSpread);

    // judged on the numbers as they are reported (3 digits), so an edge case does not flip with the last digit of a float
    const double palette = round3(d.paletteDrift), proportion = round3(d.proportionDrift);
    if (palette > limits.maxPaletteDrift) {
        d.reasons.push_back(
            std::format("the colours drifted: palette drift {:.3f} is over {:.3f}, and {:.0f}% of its pixels are far "
                        "from every colour of the illustration",
                        palette, limits.maxPaletteDrift, d.farShare * 100));
    }
    if (proportion > limits.maxProportionDrift) {
        if (round3(d.aspectDrift) >= round3(d.heightSpread))
            d.reasons.push_back(
                std::format("the proportions drifted: the frames are {:.0f}% {} for their height than the illustration "
                            "(limit {:.0f}%)",
                            d.aspectDrift * 100, median(aspects) > refAspect ? "wider" : "narrower",
                            limits.maxProportionDrift * 100));
        else
            d.reasons.push_back(
                std::format("the frames change height inside the sheet by {:.0f}% of their height (limit {:.0f}%)",
                            d.heightSpread * 100, limits.maxProportionDrift * 100));
    }
    d.ok = d.reasons.empty();
    return d;
}

bool faces_same_way(std::span<const Image> a, std::span<const Image> b) {
    const std::vector<double> sa = mean_silhouette(a), sb = mean_silhouette(b);
    return overlap(sa, sb) > overlap(sa, mirrored_silhouette(sb)) + 0.05;
}

}  // namespace fa::ai
