// vector.trace (M81.6, docs/VECTOR.md "Trace an image"): a picture becomes an SVG with one filled group per colour.
// `trace_image` (fa/tooling/vector_trace.h) holds the whole pipeline; the command at the bottom only reads the arguments and the picture,
// writes the SVG and draws the preview.
#include "fa/tooling/vector_trace.h"

#include <algorithm>
#include <array>
#include <cctype>
#include <cmath>
#include <cstring>
#include <format>
#include <unordered_map>

#include "assets_internal.h"
#include "assets_shots.h"
#include "fa/core/strings.h"
#include "fa/tooling/image_doc.h"
#include "image_edit.h"
#include "util.h"
#include "vector.h"
#include "vector_cmd.h"
#include "vector_ops.h"

namespace fa {

namespace {

using vec::P;

using Labels = std::vector<std::int16_t>;  // per pixel: palette index, or -1 (no colour)

// ---- connected regions --------------------------------------------------------------------------------------------------------

struct Regions {
    std::vector<int> id;     // per pixel
    std::vector<int> area;   // per region
    std::vector<int> first;  // per region: its first pixel in reading order
    std::vector<int> label;  // per region: the value of `Labels` it covers
};

// Pixels of one value that share an edge (4-neighbours). Regions are numbered by their first pixel in reading order.
Regions regions_of(const Labels& lab, int w, int h) {
    Regions r;
    const int n = w * h;
    r.id.assign(std::size_t(n), -1);
    std::vector<int> stack;
    for (int s = 0; s < n; ++s) {
        if (r.id[std::size_t(s)] >= 0) continue;
        const int id = int(r.area.size());
        r.area.push_back(0);
        r.first.push_back(s);
        r.label.push_back(lab[std::size_t(s)]);
        r.id[std::size_t(s)] = id;
        stack.push_back(s);
        const std::int16_t value = lab[std::size_t(s)];
        while (!stack.empty()) {
            const int p = stack.back();
            stack.pop_back();
            ++r.area[std::size_t(id)];
            const int x = p % w, y = p / w;
            const int next[4] = {x > 0 ? p - 1 : -1, x + 1 < w ? p + 1 : -1, y > 0 ? p - w : -1,
                                 y + 1 < h ? p + w : -1};
            for (int q : next)
                if (q >= 0 && r.id[std::size_t(q)] < 0 && lab[std::size_t(q)] == value) {
                    r.id[std::size_t(q)] = id;
                    stack.push_back(q);
                }
        }
    }
    return r;
}

// Regions smaller than `minArea` take the value they share the longest border with (ties: the lowest palette index, "no colour" last).
// Smallest first, so a chain of crumbs melts into the region that holds them. Returns how many regions were merged.
int merge_speckles(Labels& lab, int w, int h, int colours, int minArea) {
    int merged = 0;
    if (minArea <= 1) return 0;
    for (int pass = 0; pass < 32;
         ++pass) {  // a pass merges every region that was small when it started; a fixed count, not a time
        const Regions r = regions_of(lab, w, h);
        std::vector<int> small;
        for (std::size_t i = 0; i < r.area.size(); ++i)
            if (r.area[i] < minArea) small.push_back(int(i));
        if (small.empty()) break;
        std::sort(small.begin(), small.end(), [&](int a, int b) {
            return r.area[std::size_t(a)] != r.area[std::size_t(b)] ? r.area[std::size_t(a)] < r.area[std::size_t(b)]
                                                                    : r.first[std::size_t(a)] < r.first[std::size_t(b)];
        });
        bool any = false;
        std::vector<int> stack, pixels, border(std::size_t(colours) + 1);
        std::vector<char> visited(lab.size(), 0);
        for (int regionId : small) {
            pixels.clear();
            std::fill(border.begin(), border.end(), 0);
            // the region's pixels: the ids of this pass are fixed, so the walk finds exactly them
            stack.assign(1, r.first[std::size_t(regionId)]);
            visited[std::size_t(stack.back())] = 1;
            while (!stack.empty()) {
                const int p = stack.back();
                stack.pop_back();
                pixels.push_back(p);
                const int x = p % w, y = p / w;
                const int next[4] = {x > 0 ? p - 1 : -1, x + 1 < w ? p + 1 : -1, y > 0 ? p - w : -1,
                                     y + 1 < h ? p + w : -1};
                for (int q : next) {
                    if (q < 0) continue;
                    if (r.id[std::size_t(q)] == regionId) {
                        if (!visited[std::size_t(q)]) visited[std::size_t(q)] = 1, stack.push_back(q);
                    } else {
                        const int v = lab[std::size_t(q)];
                        ++border[std::size_t(v < 0 ? colours : v)];
                    }
                }
            }
            int best = -1;
            for (int v = 0; v <= colours; ++v)
                if (border[std::size_t(v)] > 0 && (best < 0 || border[std::size_t(v)] > border[std::size_t(best)]))
                    best = v;
            if (best < 0) continue;  // the region is the whole picture
            const std::int16_t to = best == colours ? std::int16_t(-1) : std::int16_t(best);
            for (int p : pixels) lab[std::size_t(p)] = to;
            ++merged;
            any = true;
        }
        if (!any) break;
    }
    return merged;
}

// ---- the outlines -------------------------------------------------------------------------------------------------------------

struct Loop {
    std::vector<P> corners;  // the vertices where the direction changes, pixel-corner coordinates
    double area = 0;         // shoelace: outer outlines are positive (clockwise on the screen, y down), holes negative
    int region = 0;          // the connected piece of the mask this loop bounds
};

constexpr int kDx[4] = {1, 0, -1, 0}, kDy[4] = {0, 1, 0, -1};  // east, south, west, north

// Walks every boundary of `mask` (1 = inside) into closed loops, the inside always on the right of the walking direction. Where two
// pixels of the mask touch only at a corner the walk turns right (toward the inside), so the two pixels stay apart: the loops are the
// outlines of the 4-connected regions that `regions_of` finds. `regionOf` gives the region of each pixel.
std::vector<Loop> trace_loops(const Labels& mask, const std::vector<int>& regionOf, int w, int h) {
    const int vw = w + 1;
    std::vector<std::uint8_t> out(std::size_t(vw) * std::size_t(h + 1), 0), done(out.size(), 0);
    auto inside = [&](int x, int y) { return x >= 0 && y >= 0 && x < w && y < h && mask[std::size_t(y) * w + x] != 0; };
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            if (!inside(x, y)) continue;
            if (!inside(x, y - 1)) out[std::size_t(y) * vw + x] |= 1u << 0;          // top edge, going east
            if (!inside(x + 1, y)) out[std::size_t(y) * vw + x + 1] |= 1u << 1;      // right edge, going south
            if (!inside(x, y + 1)) out[std::size_t(y + 1) * vw + x + 1] |= 1u << 2;  // bottom edge, going west
            if (!inside(x - 1, y)) out[std::size_t(y + 1) * vw + x] |= 1u << 3;      // left edge, going north
        }
    // the pixel on the right of an edge leaving vertex (x, y) in direction d
    auto inner_pixel = [&](int x, int y, int d) {
        switch (d) {
            case 0: return std::pair{x, y};
            case 1: return std::pair{x - 1, y};
            case 2: return std::pair{x - 1, y - 1};
            default: return std::pair{x, y - 1};
        }
    };
    std::vector<Loop> loops;
    for (int y = 0; y <= h; ++y)
        for (int x = 0; x <= vw - 1; ++x)
            for (int d0 = 0; d0 < 4; ++d0) {
                const std::size_t v0 = std::size_t(y) * vw + x;
                if (!(out[v0] & (1u << d0)) || (done[v0] & (1u << d0))) continue;
                Loop loop;
                const auto [ix, iy] = inner_pixel(x, y, d0);
                loop.region = regionOf[std::size_t(iy) * w + ix];
                int cx = x, cy = y, d = d0;
                std::int64_t twiceArea = 0;
                for (;;) {
                    done[std::size_t(cy) * vw + cx] |= std::uint8_t(1u << d);
                    const int nx = cx + kDx[d], ny = cy + kDy[d];
                    twiceArea += std::int64_t(cx) * ny - std::int64_t(nx) * cy;
                    int nd = -1;
                    for (int turn : {1, 0, 3}) {  // right, straight, left
                        const int c = (d + turn) & 3;
                        if (out[std::size_t(ny) * vw + nx] & (1u << c)) {
                            nd = c;
                            break;
                        }
                    }
                    if (nd < 0) break;  // not reachable: every vertex of a closed boundary has as many ways out as in
                    if (nd != d) loop.corners.push_back({double(nx), double(ny)});
                    cx = nx, cy = ny, d = nd;
                    if (cx == x && cy == y && d == d0) break;
                }
                loop.area = double(twiceArea) * 0.5;
                if (loop.corners.size() >= 4) loops.push_back(std::move(loop));
            }
    return loops;
}

// The stairs of a slanted or curved pixel edge: a run of at least four vertices whose turns alternate (right, left, right...) and whose
// edges are short is a staircase, and its vertices are averaged with their neighbours twice. Vertices that are corners of a shape (two
// turns the same way in a row, or a long edge beside them) stay where they are, so a rectangle keeps its corners and the ends of a thin
// line stay put.
void smooth_stairs(std::vector<P>& p) {
    const std::size_t n = p.size();
    if (n < 6) return;
    constexpr double kShortEdge = 6;
    std::vector<int> turn(n);
    for (std::size_t i = 0; i < n; ++i) {
        const P a = p[i] - p[(i + n - 1) % n], b = p[(i + 1) % n] - p[i];
        turn[i] = vec::cross(a, b) > 0 ? 1 : -1;
    }
    std::vector<char> alternates(n), smoothable(n, 0);  // alternates[i]: the turn at i+1 is the other way
    for (std::size_t i = 0; i < n; ++i) alternates[i] = turn[i] != turn[(i + 1) % n];
    std::size_t start =
        0;  // a run starts after a vertex whose next turn does not alternate; none: the whole ring is one run
    for (std::size_t i = 0; i < n; ++i)
        if (!alternates[(i + n - 1) % n]) {
            start = i;
            break;
        }
    std::vector<std::size_t> run;
    for (std::size_t t = 0; t < n; ++t) {
        const std::size_t v = (start + t) % n;
        run.push_back(v);
        if (!alternates[v] || t + 1 == n) {
            if (run.size() >= 4)
                for (std::size_t r : run) smoothable[r] = 1;
            run.clear();
        }
    }
    auto edge = [&](std::size_t i) { return vec::dist(p[i], p[(i + 1) % n]); };
    for (std::size_t i = 0; i < n; ++i)
        if (smoothable[i] && (edge(i) > kShortEdge || edge((i + n - 1) % n) > kShortEdge)) smoothable[i] = 0;
    for (int iteration = 0; iteration < 2; ++iteration) {
        std::vector<P> q = p;
        for (std::size_t i = 0; i < n; ++i)
            if (smoothable[i]) q[i] = (p[(i + n - 1) % n] + p[i] * 2.0 + p[(i + 1) % n]) * 0.25;
        p = std::move(q);
    }
}

std::string hex_of(const PaletteColor& c) { return std::format("#{:02x}{:02x}{:02x}", c.r, c.g, c.b); }

Error option_error(const std::string& pointer, const std::string& what, const std::string& hint) {
    return make_error(std::format("{}: {}", pointer, what), hint);
}

}  // namespace

Result<TraceResult> trace_image(const Image& image, const TraceOptions& opt) {
    if (image.empty() || image.rgba.size() < std::size_t(image.width) * std::size_t(image.height) * 4)
        return make_error("the picture is empty", "Give a picture with at least one pixel.");
    if (std::int64_t(image.width) * image.height > kMaxTracePixels)
        return make_error(
            std::format("the picture is {} x {} pixels, more than the {} pixels (2048 x 2048) vector.trace works on",
                        image.width, image.height, kMaxTracePixels),
            "Scale it down first (image.resize), or trace the part you need (image.crop): outlines cost time and "
            "memory in proportion "
            "to the pixels.");
    if (!(opt.tolerance >= 0.05 && opt.tolerance <= 20))
        return option_error(
            "/tolerance", std::format("{} is not from 0.05 to 20 pixels", opt.tolerance),
            "The largest distance between the curves and the pixel outline, in pixels: 0.3 is close, 1 is loose.");
    if (!(opt.cornerAngle >= 1 && opt.cornerAngle <= 89))
        return option_error("/cornerAngle", std::format("{} is not from 1 to 89 degrees", opt.cornerAngle),
                            "The direction change above which a vertex stays sharp; the default is 28.");
    if (opt.minArea < 0 || opt.minArea > 100000)
        return option_error("/minArea", std::format("{} is not from 0 to 100000 pixels", opt.minArea),
                            "Regions of fewer pixels are merged into their neighbour; 0 or 1 keeps them all.");
    if (opt.alphaThreshold < 0 || opt.alphaThreshold > 255)
        return option_error("/alphaThreshold", std::format("{} is not from 0 to 255", opt.alphaThreshold),
                            "Pixels with alpha below it are \"no colour\"; the default is 128.");
    if (opt.maxNodes < 1 || opt.maxNodes > kMaxTraceNodes)
        return option_error("/maxNodes", std::format("{} is not from 1 to {}", opt.maxNodes, kMaxTraceNodes),
                            "The most path nodes the drawing may have; leave it out for the limit.");
    if (opt.colours.empty() && (opt.colourCount < 1 || opt.colourCount > 64))
        return option_error("/colours", std::format("a colour count of {} is not from 1 to 64", opt.colourCount),
                            "Give a count such as 8, or a list of \"#rrggbb\" colours.");
    if (opt.colours.size() > 64)
        return option_error(
            "/colours", std::format("{} colours: at most 64 layers", opt.colours.size()),
            "Give fewer colours; a layer is a group of the SVG, and more than 64 is a photograph, not a drawing.");

    TraceResult res;
    res.width = image.width;
    res.height = image.height;
    res.tolerance = opt.tolerance;
    const int w = image.width, h = image.height;
    const std::size_t pixels = std::size_t(w) * std::size_t(h);

    // 1. colours
    Palette palette;
    if (!opt.colours.empty())
        palette.colors = opt.colours;
    else
        palette = quantize_colours(image, opt.colourCount, opt.seed, opt.alphaThreshold);
    if (palette.empty())
        return make_error("the picture has no opaque pixel, so there is nothing to trace",
                          "Pixels with alpha below the threshold (" + std::to_string(opt.alphaThreshold) +
                              ") are \"no colour\". Use a picture with opaque pixels, or lower `alphaThreshold`.");
    const int colours = int(palette.size());
    const PaletteMatcher matcher(palette);
    Labels lab(pixels, -1);
    std::unordered_map<std::uint32_t, std::int16_t> cache;
    for (std::size_t i = 0; i < pixels; ++i) {
        const std::uint8_t* px = &image.rgba[i * 4];
        if (px[3] < opt.alphaThreshold) continue;
        const std::uint32_t key = std::uint32_t(px[0]) << 16 | std::uint32_t(px[1]) << 8 | px[2];
        auto it = cache.find(key);
        if (it == cache.end()) it = cache.emplace(key, std::int16_t(matcher.nearest(px[0], px[1], px[2]))).first;
        lab[i] = it->second;
    }

    // 2. speckles
    res.speckles = merge_speckles(lab, w, h, colours, opt.minArea);

    // 3. painting order: largest area first (ties: the lower palette index)
    std::vector<std::int64_t> areaOf(std::size_t(colours), 0);
    for (std::int16_t v : lab)
        if (v >= 0) ++areaOf[std::size_t(v)];
    std::vector<int> order;
    for (int c = 0; c < colours; ++c)
        if (areaOf[std::size_t(c)] > 0) order.push_back(c);
    std::stable_sort(order.begin(), order.end(),
                     [&](int a, int b) { return areaOf[std::size_t(a)] > areaOf[std::size_t(b)]; });
    std::vector<int> rank(std::size_t(colours), -1);
    for (std::size_t k = 0; k < order.size(); ++k) rank[std::size_t(order[k])] = int(k);
    if (order.empty()) return make_error("every opaque region was smaller than minArea", "Lower `minArea`.");

    // 4. one layer per colour: its pixels and everything painted after it, so neighbours share their edge
    std::string body;
    Labels mask(pixels, 0);
    for (std::size_t k = 0; k < order.size(); ++k) {
        for (std::size_t i = 0; i < pixels; ++i) mask[i] = lab[i] >= 0 && rank[std::size_t(lab[i])] >= int(k) ? 1 : 0;
        const Regions regions = regions_of(mask, w, h);
        const std::vector<Loop> loops = trace_loops(mask, regions.id, w, h);
        // the loops of one region make one path; regions in the order their first loop was found
        std::vector<int> regionOrder;
        std::unordered_map<int, vec::Path> pathOf;
        for (const Loop& loop : loops) {
            vec::Ring ring;
            ring.closed = true;
            ring.pts = loop.corners;
            if (opt.smooth) smooth_stairs(ring.pts);
            vec::FitOptions fit;
            fit.tolerance = opt.tolerance;
            fit.cornerAngle = opt.cornerAngle;
            vec::Path fitted = vec::fit_rings({ring}, fit);
            if (fitted.empty()) continue;
            auto [it, fresh] = pathOf.try_emplace(loop.region);
            if (fresh) regionOrder.push_back(loop.region);
            for (vec::SubPath& s : fitted) it->second.push_back(std::move(s));
        }
        TraceLayer layer;
        layer.id = std::format("colour-{}", k + 1);
        layer.colour = hex_of(palette.colors[std::size_t(order[k])]);
        layer.pixels = areaOf[std::size_t(order[k])];
        std::string group;
        for (int region : regionOrder) {
            const vec::Path& path = pathOf[region];
            ++layer.paths;
            layer.nodes += vec::node_count(path);
            group +=
                std::format("    <path id=\"{}-{}\" d=\"{}\"/>\n", layer.id, layer.paths, vec::path_to_data(path, 2));
        }
        res.paths += layer.paths;
        res.nodes += layer.nodes;
        if (res.nodes > opt.maxNodes)
            return make_error(
                std::format("the outlines need more than {} nodes (the limit), already at colour {} of {}",
                            opt.maxNodes, k + 1, order.size()),
                "Trace with fewer colours, a larger `minArea` (speckles merge), a coarser `tolerance` or a smaller "
                "picture: a "
                "photograph has too many edges to be a drawing.");
        body +=
            std::format("  <g id=\"{}\" fill=\"{}\" fill-rule=\"evenodd\">\n{}  </g>\n", layer.id, layer.colour, group);
        res.layers.push_back(std::move(layer));
    }
    res.svg = std::format(
        "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"{0}\" height=\"{1}\" viewBox=\"0 0 {0} {1}\">\n{2}</svg>\n",
        w, h, body);

    // 5. how much of the picture the drawing reproduces
    if (opt.measureMatch) {
        try {
            std::vector<std::string> notes;
            const assets_detail::SvgRaster raster =
                assets_detail::rasterize_svg_text(res.svg, w, h, "none", 0.0, 0, notes);
            if (raster.image.width == w && raster.image.height == h) {
                std::size_t same = 0;
                for (std::size_t i = 0; i < pixels; ++i) {
                    const std::uint8_t* px = &raster.image.rgba[i * 4];
                    const bool drawn = px[3] >= 128;
                    if (lab[i] < 0 ? !drawn : drawn && matcher.nearest(px[0], px[1], px[2]) == lab[i]) ++same;
                }
                res.colourMatch = std::round(double(same) / double(pixels) * 10000.0) / 10000.0;
            } else {
                res.warnings.push_back("The drawing could not be measured: it was drawn at another size.");
            }
        } catch (const CommandError& e) {
            res.warnings.push_back(std::string("The drawing could not be measured: ") + e.what());
        }
    }
    return res;
}

}  // namespace fa

// ---- the command ------------------------------------------------------------------------------------------------------------------

namespace fa::assets_detail {

namespace {

namespace stdfs = std::filesystem;
using fa::vec::cmd::int_arg;
using fa::vec::cmd::num_arg;

constexpr const char* kCommand = "vector.trace";

// "#rrggbb" (also "#rgb" or a CSS name; "rrggbb" without the "#" is refused with a hint) as a palette colour, with the error of `pointer` when it is none of them.
PaletteColor trace_colour(const Json& v, const std::string& pointer) {
    std::array<std::uint8_t, 3> rgb{};
    double alpha = 1;
    const std::string text = v.is_string() ? v.get<std::string>() : std::string();
    if (v.is_string() && fa::vec::parse_css_colour(text, rgb, alpha)) return {rgb[0], rgb[1], rgb[2], 255};
    std::string hint = "Write each colour as \"#rrggbb\" (or \"#rgb\", or a CSS name such as \"white\"), e.g. "
                       "[\"#102a43\", \"#f0b429\"].";
    const bool hexDigits =
        !text.empty() && (text.size() == 3 || text.size() == 6) &&
        std::all_of(text.begin(), text.end(), [](char c) { return std::isxdigit(static_cast<unsigned char>(c)) != 0; });
    if (hexDigits) hint = "Did you mean \"#" + text + "\"? " + hint;
    arg_error(kCommand, pointer, "'" + (v.is_string() ? text : v.dump()) + "' is not a colour.", hint);
}

Json trace_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kCommand, a, "",
                   {"image", "source", "document", "colours", "tolerance", "minArea", "cornerAngle", "alphaThreshold",
                    "smooth", "out", "overwrite", "dryRun", "preview", "previewSize", "measure"});
    const int given = int(a.contains("image")) + int(a.contains("source")) + int(a.contains("document"));
    if (given != 1)
        arg_error(kCommand, given == 0 ? "/image" : "",
                  given == 0 ? "no picture was given." : "more than one of `image`, `source` and `document` was given.",
                  "Give exactly one: {\"image\": \"assets/art/hero.png\"} or {\"document\": "
                  "\"assets/art/hero.image.json\"}.");
    const char* key = a.contains("image") ? "image" : a.contains("source") ? "source" : "document";
    if (!a[key].is_string() || a[key].get<std::string>().empty())
        arg_error(kCommand, std::string("/") + key,
                  "expected a project-relative path, got " + describe_json_value(a[key]) + ".",
                  "Example: \"assets/art/hero.png\".");
    const bool dryRun = tooling_detail::arg_bool(a, "dryRun", false);
    const bool wantPreview = tooling_detail::arg_bool(a, "preview", true);
    const int previewSize = int_arg(a, kCommand, "previewSize", 32, 2048, 512);

    TraceOptions opt;
    opt.tolerance = num_arg(a, kCommand, "tolerance", 0.05, 20, opt.tolerance,
                            "In pixels of the picture: 0.3 is close, 1 is loose.");
    opt.minArea = int_arg(a, kCommand, "minArea", 0, 100000, opt.minArea);
    opt.cornerAngle = num_arg(a, kCommand, "cornerAngle", 1, 89, opt.cornerAngle);
    opt.alphaThreshold = int_arg(a, kCommand, "alphaThreshold", 0, 255, opt.alphaThreshold);
    opt.smooth = tooling_detail::arg_bool(a, "smooth", true);
    opt.measureMatch = tooling_detail::arg_bool(a, "measure", true);
    if (a.contains("colours") && !a["colours"].is_null()) {
        const Json& c = a["colours"];
        if (c.is_number_integer()) {
            opt.colourCount = int_arg(a, kCommand, "colours", 1, 64, 8);
        } else if (c.is_array()) {
            if (c.empty() || c.size() > 64)
                arg_error(kCommand, "/colours",
                          std::format("a list of {} colours: from 1 to 64 are allowed.", c.size()),
                          "Example: [\"#102a43\", \"#f0b429\", \"#ffffff\"].");
            for (std::size_t i = 0; i < c.size(); ++i)
                opt.colours.push_back(trace_colour(c[i], "/colours/" + std::to_string(i)));
        } else {
            arg_error(kCommand, "/colours",
                      "expected a count (1 to 64) or a list of \"#rrggbb\" colours, got " + describe_json_value(c) +
                          ".",
                      "Example: 6, or [\"#102a43\", \"#f0b429\"]. Leave it out for 8 colours (the picture's own when "
                      "it has fewer).");
        }
    }

    // where the SVG goes: checked before the picture is read
    std::string srcRel = a[key].get<std::string>();
    std::replace(srcRel.begin(), srcRel.end(), '\\', '/');
    std::string outRel;
    if (a.contains("out")) {
        if (!a["out"].is_string())
            arg_error(kCommand, "/out", "expected a string, got " + describe_json_value(a["out"]) + ".",
                      "Example: \"assets/art/hero.svg\".");
        outRel = a["out"].get<std::string>();
    } else {
        std::string stem = srcRel;
        const std::string lower = to_lower(stem);
        for (const char* ext : {".image.json", ".png", ".jpg", ".jpeg", ".bmp", ".tga"})
            if (lower.size() > std::strlen(ext) &&
                lower.compare(lower.size() - std::strlen(ext), std::string::npos, ext) == 0) {
                stem.resize(stem.size() - std::strlen(ext));
                break;
            }
        outRel = stem + ".svg";
    }
    std::replace(outRel.begin(), outRel.end(), '\\', '/');
    if (outRel.size() < 5 || to_lower(outRel.substr(outRel.size() - 4)) != ".svg")
        arg_error(kCommand, "/out", "'" + outRel + "' is not an .svg file.",
                  "Give a project-relative path that ends in .svg, e.g. \"assets/art/hero.svg\".");
    const stdfs::path outAbs = project_write_file(projectDir, outRel);
    std::error_code ec;
    if (!dryRun && !tooling_detail::arg_bool(a, "overwrite", false) && stdfs::exists(outAbs, ec))
        fail("exists", std::format("'{}' already exists.", outRel),
             "Pass overwrite: true to replace it, or choose another `out`.");

    // the picture
    const ImportLimits limits = project_import_limits(projectDir);
    Image picture;
    std::vector<std::string> warnings;
    if (a.contains("document")) {
        imgedit::DocFile doc = imgedit::open_doc(projectDir, srcRel, kCommand, false);
        std::optional<Image> flat = imgedit::render_document_json(projectDir, doc.json);
        if (!flat)
            arg_error(kCommand, "/document", "'" + doc.rel + "' could not be drawn.",
                      "Open it with image.info to see what is wrong.");
        picture = std::move(*flat);
    } else {
        const stdfs::path inAbs = project_file(projectDir, srcRel);
        require_source_size(inAbs, limits);
        auto bytes = tooling_detail::read_file(inAbs);
        if (!bytes)
            arg_error(
                kCommand, std::string("/") + key, "'" + srcRel + "' does not exist or cannot be read.",
                "Give the project-relative path of a picture (PNG, JPG, BMP or TGA), e.g. \"assets/art/hero.png\".");
        auto img = decode_image(reinterpret_cast<const std::uint8_t*>(bytes->data()), bytes->size(), limits, srcRel);
        if (!img.ok())
            arg_error(kCommand, std::string("/") + key,
                      "'" + srcRel + "' is not a readable picture: " + img.error().message, img.error().hint);
        picture = std::move(*img);
    }

    auto traced = trace_image(picture, opt);
    if (!traced.ok()) arg_error(kCommand, "", traced.error().message, traced.error().hint);
    TraceResult& t = *traced;
    warnings = t.warnings;

    Json r = Json::object();
    r["width"] = t.width;
    r["height"] = t.height;
    Json layers = Json::array();
    for (const TraceLayer& l : t.layers)
        layers.push_back(Json::object(
            {{"id", l.id}, {"colour", l.colour}, {"pixels", l.pixels}, {"paths", l.paths}, {"nodes", l.nodes}}));
    r["layers"] = layers;
    r["colours"] = int(t.layers.size());
    r["paths"] = t.paths;
    r["nodes"] = t.nodes;
    r["speckles"] = t.speckles;
    r["tolerance"] = t.tolerance;
    if (t.colourMatch >= 0) r["colourMatch"] = t.colourMatch;
    r["svgBytes"] = int(t.svg.size());
    if (dryRun) {
        r["dryRun"] = true;
        r["svg"] = t.svg;
    } else {
        std::string err;
        if (!tooling_detail::write_file(outAbs, t.svg, &err)) fail("failed", err);
        r["written"] = outRel;
    }
    r["path"] = outRel;
    if (wantPreview) {
        try {
            std::vector<std::string> notes;
            const bool wide = t.width >= t.height;
            const SvgRaster raster = rasterize_svg_text(t.svg, wide ? previewSize : 0, wide ? 0 : previewSize, "none",
                                                        0.0, 0, notes, limits);
            r["$image"] = image_member(write_temporary_picture(projectDir, raster.image, "vector"), true);
        } catch (const CommandError& e) {
            warnings.push_back(std::string("The preview could not be drawn: ") + e.what());
        }
    }
    r["nextSteps"] =
        std::vector<std::string>{"Look at the preview, then compare with the picture: colourMatch is the share of "
                                 "pixels that have their colour.",
                                 "Fewer nodes: raise `tolerance` or `minArea`, or ask for fewer `colours`. Sharper "
                                 "corners on pixel art: smooth: false.",
                                 "Edit the result with vector.info (the ids colour-<n> and colour-<n>-<m>), "
                                 "vector.simplify, vector.smooth, vector.style, vector.boolean."};
    if (!warnings.empty()) r["warnings"] = warnings;
    return r;
}

}  // namespace

void register_vector_trace_command(CommandRegistry& registry, const std::string& projectDir) {
    using vec::cmd::bool_prop;
    using vec::cmd::num_prop;
    using vec::cmd::str_prop;
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Trace a picture into an SVG: one filled group per colour, curves fitted to the outlines.";
    info.description =
        "Turns a raster picture (a rough illustration, a generated image, a sprite) into an SVG you can edit with the "
        "vector.* "
        "commands. The colours are reduced to `colours` (a count picked in OKLab, or your own list of #rrggbb), "
        "regions smaller than "
        "`minArea` pixels are merged into the neighbour they touch most, and every outline (holes included) is fitted "
        "with lines and "
        "cubic Beziers within `tolerance` pixels. The SVG has one <g id=\"colour-<n>\" fill=\"#rrggbb\"> per colour, "
        "largest area first; "
        "one SVG unit is one pixel. Writes `out` (default: the picture's name with .svg; an existing file needs "
        "overwrite: true), or "
        "with dryRun: true only returns `svg`. Result: `layers`, `paths`, `nodes`, `colourMatch`, a preview as "
        "`$image` and "
        "`nextSteps`. Example: {\"image\": \"assets/art/hero.png\", \"colours\": 6, \"tolerance\": 0.6}. "
        "Docs: docs.read VECTOR (Trace an image)." FA_COMMAND_DETAILS
        "A picture with fewer colours than `colours` keeps its own. The stairs of slanted or curved edges are smoothed "
        "(`smooth: false` "
        "keeps every pixel corner, for hard pixel art); corners turning more than `cornerAngle` degrees stay sharp; "
        "pixels with alpha "
        "below `alphaThreshold` stay empty. Each layer also covers the colours painted after it, so touching colours "
        "share one edge and "
        "no hairline gap shows. Each connected piece is a <path id=\"colour-<n>-<m>\"> with its holes (fill-rule "
        "evenodd). The result "
        "also has `speckles` merged, `tolerance`, and `colourMatch` (the share of pixels that have their colour when "
        "the SVG is drawn "
        "back at the picture's size). Pictures up to 2048 x 2048 pixels, at most 64 colours and 500000 nodes: past "
        "that the call fails "
        "and says what to change.";
    Json props = Json::object(
        {{"image", str_prop("The project-relative picture to trace (PNG, JPG, BMP or TGA), e.g. "
                            "\"assets/art/hero.png\". Give exactly "
                            "one of `image`, `source` (the same) and `document`.")},
         {"source", str_prop("The same as `image`.")},
         {"document", str_prop("A project-relative *.image.json document: its flattened picture is traced.")},
         {"colours",
          Json::object(
              {{"description",
                "How many colours to keep (1 to 64), or the list of colours to use: [\"#102a43\", \"#f0b429\"]. "
                "Default 8. With a count, a picture with fewer colours keeps its own; with a list, every opaque "
                "pixel takes the nearest listed colour."},
               {"oneOf", Json::array({Json::object({{"type", "integer"}, {"minimum", 1}, {"maximum", 64}}),
                                      Json::object({{"type", "array"},
                                                    {"minItems", 1},
                                                    {"maxItems", 64},
                                                    {"items", Json::object({{"type", "string"}})}})})}})},
         {"tolerance", num_prop("The largest distance, in pixels of the picture (one SVG unit), between the fitted "
                                "curves and the smoothed "
                                "pixel outline: 0.05 to 20. Default 0.5; a larger one gives fewer nodes.")},
         {"minArea",
          Json::object(
              {{"type", "integer"},
               {"minimum", 0},
               {"maximum", 100000},
               {"description", "Regions of fewer pixels than this are merged into the neighbour they share the longest "
                               "border with (0 or 1 keeps them all). Default 4, which merges details of 1 to 3 pixels; "
                               "pixel art: 1."}})},
         {"cornerAngle",
          num_prop("Degrees of direction change (1 to 89) above which a vertex stays a sharp corner instead of being "
                   "smoothed into a curve. Default 28.")},
         {"alphaThreshold",
          Json::object(
              {{"type", "integer"},
               {"minimum", 0},
               {"maximum", 255},
               {"description", "Pixels with alpha below this are \"no colour\" and stay empty. Default 128."}})},
         {"smooth", bool_prop("Smooth the stairs of slanted and curved pixel edges before fitting. false keeps every "
                              "pixel corner (hard "
                              "pixel art) and gives more nodes.",
                              true)},
         {"measure", bool_prop("Draw the SVG back at the picture's size and report `colourMatch`.", true)},
         {"out",
          str_prop(
              "The .svg file to write, project-relative. Default: the picture's path with .svg. An existing file needs "
              "overwrite: true.")},
         {"overwrite", bool_prop("Replace `out` when it already exists.", false)},
         {"dryRun", bool_prop("Trace and preview without writing anything; the SVG comes back in `svg`.", false)},
         {"preview", bool_prop("false skips the preview picture (`$image`).", true)},
         {"previewSize",
          Json::object({{"type", "integer"},
                        {"minimum", 32},
                        {"maximum", 2048},
                        {"default", 512},
                        {"description", "The longer side of the preview picture returned as `$image`, in pixels."}})}});
    for (const char* k : {"image", "source", "document"}) props[k]["x-fa-path"] = "read";
    props["out"]["x-fa-path"] = "write";
    info.inputSchema = Json::object({{"type", "object"}, {"additionalProperties", false}, {"properties", props}});
    registry.add(info, [projectDir](const Json& args) {
        if (!args.is_object())
            fail("invalid_argument", std::string(kCommand) + ": the arguments must be an object.",
                 "Example: {\"image\": \"assets/art/hero.png\"}.");
        return trace_command(projectDir, args);
    });
    registry.declare_capabilities(kCommand, capability_sets::writes_project());
}

}  // namespace fa::assets_detail
