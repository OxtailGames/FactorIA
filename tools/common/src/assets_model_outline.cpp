// model.from_outline (docs/modeling/MODELING_SHAPES.md, "Outlines"): a model document with one `outline` node per shape, from points or
// from a picture. The picture is read once: its shape is made a black and white mask, traced (vector_trace.h) and thinned to a few
// points, which are what the document keeps. The mesh comes from fa_scene (model_outline.cpp).
#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <format>
#include <map>
#include <numeric>

#include "assets_internal.h"
#include "fa/core/det_math.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/model_outline.h"
#include "fa/tooling/vector_trace.h"
#include "util.h"
#include "vector.h"

namespace fa::assets_detail {

std::string model_document_path_arg(const std::string& arg, const char* what);  // assets_model.cpp

namespace {

constexpr const char* kCommand = "model.from_outline";
constexpr std::size_t kMaxShapes = 64;
constexpr int kSmallestShape = 4;          // pixels: less is a speck
constexpr int kBackgroundDifference = 40;  // of 255, in any channel: less is the background of an opaque picture

struct Mask {
    int width = 0, height = 0;
    std::vector<char> in;  // row 0 = top
    std::string from;      // "alpha" or "background #rrggbb"
    bool touchesBorder = false;
};

// Pixels that touch only at a corner would give loops that share a vertex: one of the other two pixels of the square is filled.
void fill_corner_touches(Mask& m) {
    std::vector<std::pair<int, int>> todo;  // the top left pixel of a 2 x 2 square to look at
    auto look = [&](int x, int y) {
        if (x < 0 || y < 0 || x + 1 >= m.width || y + 1 >= m.height) return;
        const std::size_t i = std::size_t(y) * std::size_t(m.width) + std::size_t(x), below = i + std::size_t(m.width);
        const bool a = m.in[i], b = m.in[i + 1], c = m.in[below], d = m.in[below + 1];
        std::size_t fill = 0;
        int fx = x, fy = y;
        if (a && d && !b && !c)
            fill = i + 1, fx = x + 1;
        else if (b && c && !a && !d)
            fill = i;
        else
            return;
        m.in[fill] = 1;
        for (int dy = -1; dy <= 0; ++dy)
            for (int dx = -1; dx <= 0; ++dx) todo.emplace_back(fx + dx, fy + dy);
    };
    for (int y = 0; y + 1 < m.height; ++y)
        for (int x = 0; x + 1 < m.width; ++x) {
            look(x, y);
            while (!todo.empty()) {
                const auto [tx, ty] = todo.back();
                todo.pop_back();
                look(tx, ty);
            }
        }
}

// Whether some pixels of the shape, `size` or more, touch along their edges.
bool has_region(const Mask& m, std::size_t size) {
    std::vector<char> seen(m.in.size(), 0);
    std::vector<std::size_t> region;
    const std::size_t width = std::size_t(m.width);
    for (std::size_t start = 0; start < m.in.size(); ++start) {
        if (!m.in[start] || seen[start]) continue;
        seen[start] = 1;
        region.assign(1, start);
        for (std::size_t i = 0; i < region.size(); ++i) {
            if (region.size() >= size) return true;
            const std::size_t at = region[i], x = at % width;
            auto look = [&](std::size_t next) {
                if (m.in[next] && !seen[next]) seen[next] = 1, region.push_back(next);
            };
            if (x > 0) look(at - 1);
            if (x + 1 < width) look(at + 1);
            if (at >= width) look(at - width);
            if (at + width < m.in.size()) look(at + width);
        }
    }
    return false;
}

Mask mask_of(const Image& image, int alphaThreshold) {
    Mask m;
    m.width = image.width;
    m.height = image.height;
    const std::size_t count = std::size_t(image.width) * std::size_t(image.height);
    m.in.assign(count, 0);
    bool transparent = false;
    for (std::size_t i = 0; i < count && !transparent; ++i) transparent = image.rgba[i * 4 + 3] < alphaThreshold;
    if (transparent) {
        m.from = "alpha";
        for (std::size_t i = 0; i < count; ++i) m.in[i] = image.rgba[i * 4 + 3] >= alphaThreshold;
    } else {
        // The background is the colour most of the four corners have (a tie: the earlier corner).
        const std::size_t corners[4] = {0, std::size_t(image.width - 1), count - std::size_t(image.width), count - 1};
        auto alike = [&](std::size_t a, std::size_t b) {
            for (int c = 0; c < 3; ++c)
                if (std::abs(int(image.rgba[a * 4 + std::size_t(c)]) - int(image.rgba[b * 4 + std::size_t(c)])) >
                    kBackgroundDifference)
                    return false;
            return true;
        };
        std::size_t back = corners[0];
        int most = 0;
        for (const std::size_t a : corners) {
            const int n =
                int(std::count_if(std::begin(corners), std::end(corners), [&](std::size_t b) { return alike(a, b); }));
            if (n > most) most = n, back = a;
        }
        m.from = std::format("background #{:02x}{:02x}{:02x}", image.rgba[back * 4], image.rgba[back * 4 + 1],
                             image.rgba[back * 4 + 2]);
        for (std::size_t i = 0; i < count; ++i) m.in[i] = !alike(i, back);
    }
    fill_corner_touches(m);
    for (int y = 0; y < m.height; ++y)
        for (int x = 0; x < m.width; ++x)
            if (m.in[std::size_t(y) * std::size_t(m.width) + std::size_t(x)] &&
                (x == 0 || y == 0 || x == m.width - 1 || y == m.height - 1))
                m.touchesBorder = true;
    return m;
}

double distance_to_segment(vec::P p, vec::P a, vec::P b) {
    const vec::P d = b - a;
    const double l2 = vec::dot(d, d);
    const double t = l2 > 0 ? std::clamp(vec::dot(p - a, d) / l2, 0.0, 1.0) : 0.0;
    return vec::len(p - (a + d * t));
}

// Douglas-Peucker on a closed ring, cut in two at its first point and the point furthest from it.
vec::Poly simplified(const vec::Poly& ring, double tolerance) {
    const std::size_t n = ring.size();
    if (n <= 3) return ring;
    std::size_t far = 1;
    for (std::size_t i = 2; i < n; ++i)
        if (vec::len(ring[i] - ring[0]) > vec::len(ring[far] - ring[0])) far = i;
    std::vector<char> keep(n, 0);
    keep[0] = keep[far] = 1;
    std::vector<std::pair<std::size_t, std::size_t>> todo = {{0, far}, {far, n}};
    while (!todo.empty()) {
        const auto [a, b] = todo.back();
        todo.pop_back();
        double worst = tolerance;
        std::size_t at = 0;
        for (std::size_t i = a + 1; i < b; ++i) {
            const double d = distance_to_segment(ring[i], ring[a], ring[b % n]);
            if (d > worst) worst = d, at = i;
        }
        if (at == 0) continue;
        keep[at] = 1;
        todo.emplace_back(a, at);
        todo.emplace_back(at, b);
    }
    vec::Poly out;
    for (std::size_t i = 0; i < n; ++i)
        if (keep[i]) out.push_back(ring[i]);
    return out;
}

// A curve fitted to the stairs of a picture can step back a pixel or two and go on: those teeth, an edge no longer than
// `reach` that turns more than 120 degrees back, are taken out.
void remove_teeth(vec::Poly& ring, double reach) {
    for (std::size_t i = 0; i < ring.size() && ring.size() > 3;) {
        const std::size_t n = ring.size();
        const vec::P a = ring[(i + n - 1) % n], b = ring[i], c = ring[(i + 1) % n];
        const double ux = b.x - a.x, uy = b.y - a.y, vx = c.x - b.x, vy = c.y - b.y;
        const double u = det::f64::hypot(ux, uy), v = det::f64::hypot(vx, vy);
        if (std::min(u, v) <= reach && ux * vx + uy * vy < -0.5 * u * v) {
            ring.erase(ring.begin() + std::ptrdiff_t(i));
            i = i > 0 ? i - 1 : 0;
        } else {
            ++i;
        }
    }
}

double area_of(const vec::Poly& p) {
    double sum = 0;
    for (std::size_t i = 0; i < p.size(); ++i) sum += vec::cross(p[i], p[(i + 1) % p.size()]);
    return std::abs(sum) / 2;
}

// One connected piece of the picture: its outline first, then its holes, largest first.
struct Shape {
    std::vector<vec::Poly> rings;
    double area = 0;
};

std::vector<Shape> shapes_of(const std::string& svg) {
    std::vector<Shape> shapes;
    for (std::size_t at = svg.find(" d=\""); at != std::string::npos; at = svg.find(" d=\"", at)) {
        at += 4;
        const std::size_t end = svg.find('"', at);
        if (end == std::string::npos) break;
        vec::Path path;
        std::string error;
        if (!vec::parse_path_data(svg.substr(at, end - at), path, error)) continue;
        Shape shape;
        shape.rings = vec::fill_rings(path, 0.25);
        std::erase_if(shape.rings, [](const vec::Poly& r) { return r.size() < 3; });
        if (shape.rings.empty()) continue;
        std::stable_sort(shape.rings.begin(), shape.rings.end(),
                         [](const vec::Poly& a, const vec::Poly& b) { return area_of(a) > area_of(b); });
        shape.area = area_of(shape.rings[0]);
        for (std::size_t i = 1; i < shape.rings.size(); ++i) shape.area -= area_of(shape.rings[i]);
        shapes.push_back(std::move(shape));
    }
    std::stable_sort(shapes.begin(), shapes.end(), [](const Shape& a, const Shape& b) { return a.area > b.area; });
    return shapes;
}

std::size_t point_count(const std::vector<vec::Poly>& rings) {
    return std::accumulate(rings.begin(), rings.end(), std::size_t(0),
                           [](std::size_t n, const vec::Poly& r) { return n + r.size(); });
}

struct Traced {
    Json nodes = Json::array();
    Json report = Json::object();
    Json warnings = Json::array();
};

// The nodes of the document with `fields` (profile, thickness...) from the picture, or the command's error.
Traced trace_picture(const std::string& projectDir, const std::string& rel, const Json& a, const Json& fields) {
    const std::string image = tooling_detail::arg_string(a, "image", true);
    const auto number = [&](const char* key, double def, double lo, double hi) {
        if (!a.contains(key)) return def;
        if (!a[key].is_number() || !(a[key].get<double>() >= lo && a[key].get<double>() <= hi))
            arg_error(kCommand, std::string("/") + key, std::format("expected a number from {:g} to {:g}.", lo, hi),
                      std::format("Leave it out for {:g}.", def));
        return a[key].get<double>();
    };
    const double size = number("size", 1.0, 0.01, 1000);
    const double tolerance = number("tolerance", 1.0, 0.1, 50);
    const int threshold = int(number("alphaThreshold", 128, 1, 255));
    const std::string which = tooling_detail::arg_string(a, "shapes", false, "largest");
    if (which != "largest" && which != "all")
        arg_error(kCommand, "/shapes", "expected \"largest\" or \"all\", got '" + which + "'.",
                  "\"largest\" (the default) makes the biggest shape of the picture, \"all\" one node per shape.");

    auto loaded = load_image(project_file(projectDir, image), project_import_limits(projectDir));
    if (!loaded.ok()) fail("invalid_argument", loaded.error().message, loaded.error().hint);
    if (std::int64_t(loaded->width) * std::int64_t(loaded->height) > kMaxTracePixels)
        arg_error(kCommand, "/image",
                  std::format("'{}' is {} x {} pixels; at most {} can be traced.", image, loaded->width, loaded->height,
                              kMaxTracePixels),
                  "Scale it down first (image.resize): a silhouette needs no more than 2048 x 2048.");
    const Mask mask = mask_of(*loaded, threshold);
    const char* empty_hint =
        "The shape is the pixels with alpha of at least `alphaThreshold` (128); in a picture with no transparency, the "
        "pixels whose colour differs from the corners. Draw the shape on a transparent or plain background.";
    if (std::none_of(mask.in.begin(), mask.in.end(), [](char v) { return v != 0; }))
        arg_error(kCommand, "/image", "'" + image + "' has no shape: every pixel is background.", empty_hint);
    if (!has_region(mask, kSmallestShape))
        arg_error(kCommand, "/image",
                  std::format("'{}' has only specks of fewer than {} pixels.", image, kSmallestShape), empty_hint);

    Image black;
    black.width = mask.width;
    black.height = mask.height;
    black.rgba.assign(mask.in.size() * 4, 0);
    for (std::size_t i = 0; i < mask.in.size(); ++i)
        if (mask.in[i]) black.rgba[i * 4 + 3] = 255;

    // Smoothed and thinned first; features a pixel or two wide can make that cross itself, and then less is taken away.
    struct Attempt {
        bool smooth;
        double fit, thin;
    };
    const Attempt attempts[] = {{true, 0.5, tolerance}, {false, 0.5, std::min(tolerance, 0.75)}, {false, 0.05, 0.05}};
    std::string why;
    for (const Attempt& attempt : attempts) {
        TraceOptions options;
        options.colourCount = 1;
        options.smooth = attempt.smooth;
        options.tolerance = attempt.fit;
        options.alphaThreshold = 128;
        options.minArea = kSmallestShape;
        options.measureMatch = false;
        auto traced = trace_image(black, options);
        if (!traced.ok()) fail("invalid_argument", traced.error().message, traced.error().hint);
        std::vector<Shape> shapes = shapes_of(traced->svg);
        if (shapes.empty()) {
            why = "nothing was left of the shape";
            continue;
        }

        const std::size_t found = shapes.size();
        const std::size_t used = which == "all" ? std::min(found, kMaxShapes) : 1;
        shapes.resize(used);
        double longest = 1;  // of the traced shapes, in pixels
        for (const Shape& s : shapes)
            for (const vec::P& p : s.rings[0])
                longest = std::max(
                    {longest, std::abs(p.x - shapes[0].rings[0][0].x), std::abs(p.y - shapes[0].rings[0][0].y)});

        // The stored points of every shape first: the size and the centre are theirs.
        Traced out;
        std::vector<std::vector<vec::Poly>> kept;
        std::size_t points = 0, holes = 0, holesLeftOut = 0;
        double used_tolerance = attempt.thin;
        for (Shape& shape : shapes) {
            if (shape.rings.size() > kModelOutlineMaxHoles + 1) {
                holesLeftOut += shape.rings.size() - kModelOutlineMaxHoles - 1;
                shape.rings.resize(kModelOutlineMaxHoles + 1);
            }
            std::vector<vec::Poly> rings;
            for (double thin = attempt.thin;; thin *= 2) {
                rings.clear();
                for (std::size_t i = 0; i < shape.rings.size(); ++i) {
                    vec::Poly ring = simplified(shape.rings[i], thin);
                    remove_teeth(ring, 4 * std::max(thin, 1.0));
                    if (ring.size() >= 3 && area_of(ring) > 0)
                        rings.push_back(std::move(ring));
                    else if (i == 0)
                        break;  // the outline itself is thinner than the tolerance
                }
                used_tolerance = std::max(used_tolerance, thin);
                if (point_count(rings) <= kModelOutlineMaxPoints || thin > longest) break;
            }
            if (!rings.empty()) kept.push_back(std::move(rings));
        }
        double minX = 1e300, minY = 1e300, maxX = -1e300, maxY = -1e300;
        auto extent = [](const vec::Poly& ring, double& lx, double& ly, double& hx, double& hy) {
            for (const vec::P& p : ring)
                lx = std::min(lx, p.x), hx = std::max(hx, p.x), ly = std::min(ly, p.y), hy = std::max(hy, p.y);
        };
        auto side = [&](const vec::Poly& ring) {
            double lx = 1e300, ly = 1e300, hx = -1e300, hy = -1e300;
            extent(ring, lx, ly, hx, hy);
            return std::max(hx - lx, hy - ly);
        };
        // A shape that would be too small to be an outline (under 1 mm, plus the rounding of its points, or tiny next to
        // its distance from the middle) is left out; the size and the centre are those of the shapes that stay.
        for (const auto& rings : kept) extent(rings[0], minX, minY, maxX, maxY);
        const double first = size / std::max({maxX - minX, maxY - minY, 1e-9});
        std::erase_if(kept, [&](const std::vector<vec::Poly>& rings) {
            double lx = 1e300, ly = 1e300, hx = -1e300, hy = -1e300;
            extent(rings[0], lx, ly, hx, hy);
            const double away =
                first * std::max({std::abs(lx - (minX + maxX) / 2), std::abs(hx - (minX + maxX) / 2), maxY - ly});
            const double long_side = first * std::max(hx - lx, hy - ly);
            return long_side < 0.001001 || model_outline_too_far(long_side, away);
        });
        minX = minY = 1e300, maxX = maxY = -1e300;
        for (const auto& rings : kept) {
            extent(rings[0], minX, minY, maxX, maxY);
            points += point_count(rings);
            holes += rings.size() - 1;
        }
        const double span = std::max({maxX - minX, maxY - minY, 1e-9});
        const double scale = size / span;
        auto metres = [&](double v) { return std::round(v * scale * 1e6) / 1e6; };
        auto loop = [&](const vec::Poly& ring) {
            Json list = Json::array();
            for (const vec::P& p : ring)
                list.push_back(Json::array({metres(p.x - (minX + maxX) / 2), metres(maxY - p.y)}));
            return list;
        };
        for (const auto& rings : kept) {
            Json node = fields;
            node["op"] = "outline";
            node["points"] = loop(rings[0]);
            if (rings.size() > 1) {
                Json list = Json::array();
                for (std::size_t i = 1; i < rings.size(); ++i) list.push_back(loop(rings[i]));
                node["holes"] = list;
            }
            if (kept.size() > 1) {
                // Cells of one size over the whole picture, so many small shapes cost no more than one big one.
                const int whole = fields.value("resolution", 64);
                node["resolution"] = std::clamp(int(std::lround(whole * side(rings[0]) / span)), 4, std::max(whole, 4));
            }
            out.nodes.push_back(std::move(node));
        }
        if (out.nodes.empty()) {
            why = "the shape is thinner than the tolerance, or too small at this `size`";
            continue;
        }
        Json document = Json::object({{"format", kModelDocFormat}, {"nodes", out.nodes}});
        std::vector<ModelIssue> issues;
        if (!parse_model_doc(document, rel, &issues).ok()) {
            // What is wrong with a setting (thickness, resolution) is the same however the picture is traced.
            if (!issues.empty()) {
                std::string pointer = issues.front().pointer;
                if (pointer.starts_with("/nodes/")) {
                    const std::size_t slash = pointer.find('/', 7);
                    pointer.erase(0, slash == std::string::npos ? pointer.size() : slash);
                }
                if (!pointer.starts_with("/points") && !pointer.starts_with("/holes"))
                    arg_error(kCommand, pointer, issues.front().message, issues.front().hint);
            }
            why = issues.empty() ? "the traced outline is not valid" : issues.front().message;
            continue;
        }
        out.report = Json::object({{"shapes", found},
                                   {"used", out.nodes.size()},
                                   {"leftOut", found - out.nodes.size()},
                                   {"specks", traced->speckles},
                                   {"points", points},
                                   {"holes", holes},
                                   {"pixels", Json::array({mask.width, mask.height})},
                                   {"mask", mask.from},
                                   {"tolerance", used_tolerance}});
        if (found > out.nodes.size()) {
            std::string reason = "the largest was taken; shapes: \"all\" makes one node per shape";
            if (which == "all") {
                reason = found > used ? std::format("at most {} are made", kMaxShapes) : "";
                if (used > out.nodes.size())
                    reason += std::format("{}{} thinner than the tolerance or too small at this `size`",
                                          reason.empty() ? "" : "; ", used - out.nodes.size());
            }
            out.warnings.push_back(std::format("The picture has {} separate shapes; {} {} left out ({}).", found,
                                               found - out.nodes.size(), found - out.nodes.size() == 1 ? "was" : "were",
                                               reason));
        }
        if (holesLeftOut)
            out.warnings.push_back(std::format("{} of the smallest holes were left out: a shape has at most {}.",
                                               holesLeftOut, kModelOutlineMaxHoles));
        if (mask.touchesBorder)
            out.warnings.push_back(
                "The shape touches the border of the picture: it is cut there with a straight edge.");
        return out;
    }
    arg_error(kCommand, "/image", "the outline of '" + image + "' could not be made a shape: " + why,
              "Lower `tolerance`, or clean the picture up: remove details a pixel wide and specks.");
}

Json from_outline_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kCommand, a, "",
                   {"path", "points", "holes", "image", "profile", "back", "thickness", "width", "resolution", "size",
                    "tolerance", "alphaThreshold", "shapes", "overwrite", "bake", "dryRun"});
    const std::string rel = model_document_path_arg(tooling_detail::arg_string(a, "path", true), "path");
    const bool picture = a.contains("image");
    if (picture == a.contains("points"))
        arg_error(kCommand, picture ? "/image" : "/points",
                  picture ? "give `points` or `image`, not both." : "needs the outline: `points` or `image`.",
                  "points: [[x, y], ...] in metres; image: a project picture whose shape is traced.");
    for (const char* key : {"size", "tolerance", "alphaThreshold", "shapes"})
        if (!picture && a.contains(key))
            arg_error(kCommand, std::string("/") + key, "only applies to `image`.",
                      "`points` are metres already; leave it out.");
    if (picture && a.contains("holes"))
        arg_error(kCommand, "/holes", "only applies to `points`.", "The holes of a picture are traced from it.");
    (void)project_write_file(projectDir, rel);  // refuse a path outside the project before anything else
    const bool dryRun = tooling_detail::arg_bool(a, "dryRun", false);
    const bool overwrite = tooling_detail::arg_bool(a, "overwrite", false);
    std::error_code ec;
    if (!dryRun && !overwrite && stdfs::exists(project_file(projectDir, rel), ec))
        fail("exists", "'" + rel + "' already exists.",
             "Pass overwrite: true to replace it, or change its nodes with model.edit.");

    Json fields = Json::object();
    for (const char* key : {"profile", "back", "thickness", "width", "resolution"})
        if (a.contains(key)) fields[key] = a[key];
    // A bad setting is reported at the argument, before the picture is read: tried on a square.
    Json probe = fields;
    probe["op"] = "outline";
    probe["points"] = picture ? Json::parse("[[0,0],[1,0],[1,1],[0,1]]") : a["points"];
    if (a.contains("holes")) probe["holes"] = a["holes"];
    std::vector<ModelIssue> issues;
    if (!parse_model_doc(Json::object({{"format", kModelDocFormat}, {"nodes", Json::array({probe})}}), rel, &issues)
             .ok() &&
        !issues.empty()) {
        std::string pointer = issues.front().pointer;
        if (pointer.starts_with("/nodes/0")) pointer.erase(0, 8);
        arg_error(kCommand, pointer, issues.front().message, issues.front().hint);
    }

    Traced traced;
    if (picture)
        traced = trace_picture(projectDir, rel, a, fields);
    else
        traced.nodes.push_back(probe);

    Json result;
    if (dryRun) {
        result = Json::object({{"dryRun", true}, {"path", rel}, {"nodes", traced.nodes}});
    } else {
        result = model_create_command(projectDir, Json::object({{"path", rel},
                                                                {"nodes", traced.nodes},
                                                                {"overwrite", overwrite},
                                                                {"bake", tooling_detail::arg_bool(a, "bake", true)}}));
    }
    if (picture) result["trace"] = traced.report;
    if (!traced.warnings.empty()) {
        if (!result.contains("warnings")) result["warnings"] = Json::array();
        for (const Json& w : traced.warnings) result["warnings"].push_back(w);
    }
    return result;
}

}  // namespace

void register_model_outline_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Make a solid from a drawn outline (points, or the shape of a picture): write a model document with "
                   "an `outline` node and bake it.";
    info.description =
        "Writes `path` (a *.model.json under assets/) with an `outline` node and bakes it: a closed solid whose front "
        "rises from the border following `profile` (\"round\" turns a disc into an ellipsoid). Give the outline as "
        "`points` ([x, y] metres, with optional `holes`) or as `image`, a project picture whose shape is traced once. "
        "Example: {\"path\":\"assets/models/star.model.json\",\"image\":\"assets/art/star.png\",\"size\":2,"
        "\"thickness\":0.5}" FA_COMMAND_DETAILS
        "`profile`: \"round\" (default), \"cone\", \"smooth\", \"flat\" or a curve [[t, h], ...]. `back`: \"mirror\" "
        "(default), \"flat\" (a plane at z = 0) or a profile. `thickness` (0.2 m), `width` (bevel distance), "
        "`resolution` (4 to 384 cells along the longest side, default 64). The shape of a picture is its opaque "
        "pixels, "
        "or, with no transparency, the pixels that differ from the corner colour. `size` (default 1, at most 1000): "
        "metres of its "
        "longest side; it is centred in x and stands on y = 0. `tolerance` (default 1): pixels the stored points may "
        "lie from the traced edge. `alphaThreshold` (default 128). `shapes`: \"largest\" (default) or \"all\" (one "
        "node "
        "each, at most 64); the result's `trace` says how many were left out. `dryRun` returns the nodes and writes "
        "nothing. `overwrite` replaces the document; `bake`: false only writes it. Change it later with model.edit. "
        "Guide: docs/modeling/MODELING_SHAPES.md, \"Outlines\".";
    auto prop = [](const char* type, const char* what) {
        return Json::object({{"type", type}, {"description", what}});
    };
    auto any = [](const char* what) { return Json::object({{"description", what}}); };
    Json props = Json::object({
        {"path", prop("string", "The model document to write, under assets/, ending in .model.json.")},
        {"points", prop("array", "The outline: [x, y] points in metres. Give this or `image`.")},
        {"holes", prop("array", "Holes, each a list of [x, y] points inside the outline (with `points`).")},
        {"image", prop("string", "A project picture whose shape is traced. Give this or `points`.")},
        {"profile", any("\"round\" (default), \"cone\", \"smooth\", \"flat\" or a curve [[t, h], ...].")},
        {"back", any("\"mirror\" (default), \"flat\", \"round\", \"cone\", \"smooth\" or a curve.")},
        {"thickness", prop("number", "Front to back at the highest point, metres (default 0.2).")},
        {"width", prop("number", "Distance from the border at which the profile ends (a bevel), metres.")},
        {"resolution", prop("integer", "Cells along the longest side, 4 to 384 (default 64).")},
        {"size", prop("number", "With `image`: metres of the shape's longest side, 0.01 to 1000 (default 1).")},
        {"tolerance",
         prop("number", "With `image`: pixels the stored outline may lie from the traced one (default 1).")},
        {"alphaThreshold", prop("integer", "With `image`: alpha from which a pixel is part of the shape (128).")},
        {"shapes", Json::object({{"type", "string"},
                                 {"enum", Json::array({"largest", "all"})},
                                 {"description", "With `image`: the largest shape (default) or one node each."}})},
        {"overwrite", prop("boolean", "Replace the document when it exists (and the .glb when nothing baked it).")},
        {"bake", prop("boolean", "Bake the .glb (default true).")},
        {"dryRun", prop("boolean", "Return the nodes; write nothing.")},
    });
    info.inputSchema = Json::object({{"type", "object"},
                                     {"required", Json::array({"path"})},
                                     {"additionalProperties", false},
                                     {"properties", props}});
    mark_paths(info.inputSchema, "write", {"path"});
    mark_paths(info.inputSchema, "read", {"image"});
    registry.add(info, [projectDir](const Json& args) {
        return from_outline_command(projectDir, args.is_null() ? Json::object() : args);
    });
    using namespace capability_sets;
    declare_command_capabilities(registry, {{kCommand, writes_project()}});
}

}  // namespace fa::assets_detail
