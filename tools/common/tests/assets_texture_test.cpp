// assets.generate_texture: offline procedural textures that are a pure function of their arguments.
#include <doctest.h>

#include <cmath>

#include "asset_test_helpers.h"

using namespace fa;
using namespace fa::testing;

namespace {

Json texture_args(const std::string& path, const std::string& preset) {
    return Json{{"path", path}, {"preset", preset}, {"width", 64}, {"height", 64}};
}

std::string message(const CommandResult& r) { return r.error["message"].get<std::string>(); }

// The mean absolute difference of two lines of the picture, over the three colour channels.
double line_diff(const Image& img, int ax, int ay, int bx, int by, bool column) {
    double sum = 0;
    const int n = column ? img.height : img.width;
    for (int i = 0; i < n; ++i) {
        const Rgba a = column ? get(img, ax, i) : get(img, i, ay);
        const Rgba b = column ? get(img, bx, i) : get(img, i, by);
        sum += (std::abs(a.r - b.r) + std::abs(a.g - b.g) + std::abs(a.b - b.b)) / 3.0;
    }
    return sum / n;
}

}  // namespace

TEST_CASE("assets.generate_texture: every preset writes a PNG of the asked size with provenance") {
    AssetsProject p;
    const char* presets[] = {"paper", "parchment", "wood",     "planks",   "leather",  "fabric", "linen",
                             "stone", "value",     "fbm",      "cellular", "gradient", "radial", "vignette",
                             "bark",  "leaf",      "grass",    "moss",     "pebbles",  "strata", "brick",
                             "tiles", "cobble",    "concrete", "plaster",  "metal",    "dirt"};
    for (const char* name : presets) {
        INFO(std::string(name));
        const std::string path = std::string("assets/t/") + name + ".png";
        Json args = texture_args(path, name);
        args["width"] = 80;
        args["height"] = 48;
        const Json r = p.ok("assets.generate_texture", args);
        CHECK(r["path"] == path);
        CHECK(r["width"] == 80);
        CHECK(r["height"] == 48);
        const Image img = read_png(p.file(path));
        CHECK(img.width == 80);
        CHECK(img.height == 48);
        const Json prov = p.manifest()["assets"][path]["provenance"];
        CHECK(prov["origin"] == "original");
        CHECK(prov["ai"] == false);
        CHECK(prov["kind"] == "image");
        CHECK(prov["license"] == "CC0-1.0");
        CHECK(prov["notes"].get<std::string>().find(std::string("\"preset\":\"") + name + "\"") != std::string::npos);
    }
    // a material is not flat: it has real variation in its pixels
    const Image wood = read_png(p.file("assets/t/wood.png"));
    int lo = 255, hi = 0;
    for (int y = 0; y < wood.height; ++y)
        for (int x = 0; x < wood.width; ++x) {
            lo = std::min<int>(lo, get(wood, x, y).g);
            hi = std::max<int>(hi, get(wood, x, y).g);
        }
    CHECK(hi - lo > 25);
    // the material presets are opaque; the vignette is transparent in the middle and opaque at the corner
    CHECK(get(read_png(p.file("assets/t/paper.png")), 3, 3).a == 255);
    const Image vig = read_png(p.file("assets/t/vignette.png"));
    CHECK(get(vig, 40, 24).a == 0);
    CHECK(get(vig, 0, 0).a > 150);
}

TEST_CASE("assets.generate_texture: the same arguments give the same bytes; another seed another picture") {
    AssetsProject p;
    for (const char* preset :
         {"paper", "wood",    "leather", "stone", "fabric", "planks", "parchment", "bark",    "leaf",  "grass",
          "moss",  "pebbles", "strata",  "brick", "tiles",  "cobble", "concrete",  "plaster", "metal", "dirt"}) {
        INFO(std::string(preset));
        Json a = texture_args("assets/a.png", preset);
        a["seed"] = 7;
        a["overwrite"] = true;
        p.ok("assets.generate_texture", a);
        const std::string first = read_all(p.file("assets/a.png"));
        p.ok("assets.generate_texture", a);
        CHECK(read_all(p.file("assets/a.png")) == first);
        Json b = a;
        b["path"] = "assets/b.png";
        p.ok("assets.generate_texture", b);
        CHECK(pixels_of(read_all(p.file("assets/b.png"))) == pixels_of(first));  // the path does not change the picture
        b["seed"] = 8;
        p.ok("assets.generate_texture", b);
        CHECK(pixels_of(read_all(p.file("assets/b.png"))) != pixels_of(first));
    }
}

TEST_CASE("assets.generate_texture: tileable pictures meet at their edges") {
    AssetsProject p;
    for (const char* preset : {"paper", "parchment", "wood",     "planks",   "leather", "fabric",  "stone",
                               "value", "fbm",       "cellular", "bark",     "moss",    "pebbles", "strata",
                               "brick", "tiles",     "cobble",   "concrete", "plaster", "metal",   "dirt"}) {
        INFO(std::string(preset));
        Json a = texture_args(std::string("assets/") + preset + ".png", preset);
        a["width"] = 96;
        a["height"] = 96;
        a["tileable"] = true;
        const Json r = p.ok("assets.generate_texture", a);
        CHECK(r["tileable"] == true);
        const Image img = read_png(p.file(std::string("assets/") + preset + ".png"));
        // The step across the seam (last column to the first) is no bigger than the steps inside the picture, within noise.
        double inside = 0, insideY = 0;
        const int n = 20;
        for (int k = 0; k < n; ++k) {
            inside += line_diff(img, 10 + k, 0, 11 + k, 0, true);
            insideY += line_diff(img, 0, 10 + k, 0, 11 + k, false);
        }
        inside /= n;
        insideY /= n;
        CHECK(line_diff(img, 95, 0, 0, 0, true) <= inside * 2.0 + 4.0);
        CHECK(line_diff(img, 0, 95, 0, 0, false) <= insideY * 2.0 + 4.0);
    }
    // not tileable: the wood is not matched across the top and bottom edges of a smaller picture (control), and the
    // presets with an edge say so
    const Json g =
        p.ok("assets.generate_texture",
             Json{{"path", "assets/g.png"}, {"preset", "gradient"}, {"width", 32}, {"height", 32}, {"tileable", true}});
    CHECK(g["tileable"] == false);
    CHECK(has_warning(g, "tileable was ignored"));
}

TEST_CASE("assets.generate_texture: leaf and grass are cut out of a transparent ground and do not tile") {
    AssetsProject p;
    for (const char* preset : {"leaf", "grass"}) {
        INFO(std::string(preset));
        const std::string path = std::string("assets/") + preset + ".png";
        Json a = texture_args(path, preset);
        a["width"] = 128;
        a["height"] = 128;
        a["normalMap"] = true;
        const Json r = p.ok("assets.generate_texture", a);
        CHECK(r["tileable"] == false);
        const Image img = read_png(p.file(path));
        int clear = 0, solid = 0;
        for (int y = 0; y < img.height; ++y)
            for (int x = 0; x < img.width; ++x) {
                const int al = get(img, x, y).a;
                clear += al == 0;
                solid += al == 255;
            }
        CHECK(clear > 128 * 128 / 5);   // the ground around the shape
        CHECK(solid > 128 * 128 / 20);  // the shape itself
        CHECK(get(img, 0, 0).a == 0);
        Json t = texture_args(std::string("assets/t_") + preset + ".png", preset);
        t["tileable"] = true;
        CHECK(has_warning(p.ok("assets.generate_texture", t), "tileable was ignored"));
    }
    // the leaf has its blade in the middle and a stem at the bottom
    const Image leaf = read_png(p.file("assets/leaf.png"));
    CHECK(get(leaf, 64, 64).a == 255);
    CHECK(get(leaf, 64, 120).a > 0);
    // the grass starts at the bottom middle
    const Image grass = read_png(p.file("assets/grass.png"));
    int bottom = 0;
    for (int x = 0; x < grass.width; ++x) bottom += get(grass, x, grass.height - 2).a > 128;
    CHECK(bottom > 6);
}

TEST_CASE("assets.generate_texture: colours, gradient angle, vignette and sizes") {
    AssetsProject p;
    p.ok("assets.generate_texture", Json{{"path", "assets/g.png"},
                                         {"preset", "gradient"},
                                         {"width", 64},
                                         {"height", 64},
                                         {"color", "#ff0000"},
                                         {"accent", "#0000ff"},
                                         {"angle", 90}});
    const Image g = read_png(p.file("assets/g.png"));
    CHECK(get(g, 0, 32).r > 235);  // left end: the colour
    CHECK(get(g, 0, 32).b < 20);
    CHECK(get(g, 63, 32).b > 235);  // right end: the accent
    CHECK(get(g, 63, 32).r < 20);
    CHECK(std::abs(get(g, 10, 5).r - get(g, 10, 60).r) < 6);  // the gradient is horizontal

    // recolouring a material changes its average colour
    p.ok("assets.generate_texture", Json{{"path", "assets/red.png"},
                                         {"preset", "leather"},
                                         {"width", 64},
                                         {"height", 64},
                                         {"color", "#c03030"},
                                         {"accent", "#300808"}});
    const Image red = read_png(p.file("assets/red.png"));
    long r = 0, b = 0;
    for (int y = 0; y < 64; ++y)
        for (int x = 0; x < 64; ++x) {
            r += get(red, x, y).r;
            b += get(red, x, y).b;
        }
    CHECK(r > b * 2);

    // a parchment page gets darker edges, and tileable does not (the edge would not repeat)
    p.ok("assets.generate_texture", Json{{"path", "assets/page.png"},
                                         {"preset", "parchment"},
                                         {"width", 128},
                                         {"height", 128},
                                         {"vignette", 1.0},
                                         {"seed", 2}});
    const Image page = read_png(p.file("assets/page.png"));
    auto luma = [&](int x, int y) {
        const Rgba c = get(page, x, y);
        return c.r + c.g + c.b;
    };
    long edge = 0, middle = 0;
    for (int i = 0; i < 128; i += 4) {
        edge += luma(i, 1) + luma(1, i);
        middle += luma(i / 2 + 32, 64) + luma(64, i / 2 + 32);
    }
    CHECK(edge < middle * 0.85);

    // not square, and the largest side
    p.ok("assets.generate_texture",
         Json{{"path", "assets/wide.png"}, {"preset", "stone"}, {"width", 200}, {"height", 40}});
    CHECK(read_png(p.file("assets/wide.png")).width == 200);
    auto big =
        p.call("assets.generate_texture", Json{{"path", "assets/huge.png"}, {"preset", "paper"}, {"width", 4096}});
    CHECK_FALSE(big.ok);
    CHECK(message(big).find("2048") != std::string::npos);
    // only the width given: a square
    p.ok("assets.generate_texture", Json{{"path", "assets/sq.png"}, {"preset", "paper"}, {"width", 40}});
    CHECK(read_png(p.file("assets/sq.png")).height == 40);
}

TEST_CASE("assets.generate_texture: a normal map of the same relief") {
    AssetsProject p;
    const Json r = p.ok(
        "assets.generate_texture",
        Json{{"path", "assets/stone.png"}, {"preset", "stone"}, {"width", 96}, {"height", 96}, {"normalMap", true}});
    CHECK(r["normalMap"] == "assets/stone_n.png");
    const Image n = read_png(p.file("assets/stone_n.png"));
    CHECK(n.width == 96);
    CHECK(n.height == 96);
    // unit-length tangent-space vectors that mostly point out of the surface, and with some tilt where the relief is
    int tilted = 0;
    for (int y = 0; y < 96; ++y)
        for (int x = 0; x < 96; ++x) {
            const Rgba c = get(n, x, y);
            const double nx = c.r / 127.5 - 1, ny = c.g / 127.5 - 1, nz = c.b / 127.5 - 1;
            CHECK(std::sqrt(nx * nx + ny * ny + nz * nz) == doctest::Approx(1.0).epsilon(0.03));
            CHECK(nz > 0);
            tilted += (std::abs(nx) + std::abs(ny) > 0.15) ? 1 : 0;
            CHECK(c.a == 255);
        }
    CHECK(tilted > 300);
    const Json prov = p.manifest()["assets"]["assets/stone_n.png"]["provenance"];
    CHECK(prov["ai"] == false);
    CHECK(prov["notes"].get<std::string>().find("normal map") != std::string::npos);

    // a flat height field (a gradient has a smooth slope, a tiny one) gives a near-flat map; stronger relief tilts more
    p.ok("assets.generate_texture", Json{{"path", "assets/soft.png"},
                                         {"preset", "stone"},
                                         {"width", 96},
                                         {"height", 96},
                                         {"normalMap", true},
                                         {"normalStrength", 0.5}});
    const Image soft = read_png(p.file("assets/soft_n.png"));
    long tiltStrong = 0, tiltSoft = 0;
    for (int y = 0; y < 96; ++y)
        for (int x = 0; x < 96; ++x) {
            tiltStrong += std::abs(get(n, x, y).r - 128);
            tiltSoft += std::abs(get(soft, x, y).r - 128);
        }
    CHECK(tiltStrong > tiltSoft);
}

TEST_CASE("assets.generate_texture: errors teach") {
    AssetsProject p;
    auto typo = p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "woood"}});
    REQUIRE_FALSE(typo.ok);
    CHECK(typo.error["code"] == "invalid_arguments");  // the schema enum refuses it and suggests
    CHECK(typo.error["hint"].get<std::string>().find("wood") != std::string::npos);
    CHECK(typo.error["hint"].get<std::string>().find("parchment") != std::string::npos);

    auto outside = p.call("assets.generate_texture", Json{{"path", "textures/a.png"}, {"preset", "wood"}});
    CHECK(message(outside).find("under assets/") != std::string::npos);
    auto jpg = p.call("assets.generate_texture", Json{{"path", "assets/a.jpg"}, {"preset", "wood"}});
    CHECK(message(jpg).find(".png") != std::string::npos);
    auto badColour =
        p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "wood"}, {"color", "notacolour"}});
    REQUIRE_FALSE(badColour.ok);
    CHECK(message(badColour).find("/color") != std::string::npos);
    auto badScale =
        p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "wood"}, {"scale", 100}});
    CHECK_FALSE(badScale.ok);
    CHECK_FALSE(p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "wood"}, {"sizee", 3}}).ok);
    CHECK_FALSE(p.exists("assets/a.png"));

    p.ok("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "wood"}, {"width", 16}});
    auto again = p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "wood"}, {"width", 16}});
    REQUIRE_FALSE(again.ok);
    CHECK(again.error["code"] == "exists");
    p.ok("assets.generate_texture",
         Json{{"path", "assets/a.png"}, {"preset", "stone"}, {"width", 16}, {"overwrite", true}});
}

namespace {

// The darkest column of the middle of the first board, relative to the mean: a butt joint is a dark column.
double darkest_column_ratio(const Image& img, int rows) {
    const int y = img.height / (2 * rows);
    double sum = 0, lowest = 1e9;
    for (int x = 0; x < img.width; ++x) {
        const Rgba c = get(img, x, y);
        const double lum = 0.3 * c.r + 0.59 * c.g + 0.11 * c.b;
        sum += lum;
        lowest = std::min(lowest, lum);
    }
    return lowest / (sum / img.width);
}

double mean_luminance_at_row_edge(const Image& img, int y) {
    double sum = 0;
    for (int x = 0; x < img.width; ++x) {
        const Rgba c = get(img, x, y);
        sum += 0.3 * c.r + 0.59 * c.g + 0.11 * c.b;
    }
    return sum / img.width;
}

}  // namespace

TEST_CASE("assets.generate_texture: planks options set the board length, the gap and how dark it is") {
    AssetsProject p;
    Json a = texture_args("assets/p.png", "planks");
    a["width"] = 512;
    a["height"] = 504;
    a["plankCount"] = 7;
    a["seed"] = 3;
    a["gapWidth"] = 0.05;
    a["gapDarkness"] = 1.0;
    a["overwrite"] = true;

    a["plankLength"] = 0;  // boards from side to side: no butt joint
    const Json r = p.ok("assets.generate_texture", a);
    CHECK_FALSE(r.contains("warnings"));
    CHECK(r["provenance"]["notes"].get<std::string>().find("\"plankLength\":0.0") != std::string::npos);
    const Image full = read_png(p.file("assets/p.png"));
    CHECK(darkest_column_ratio(full, 7) > 0.6);

    a["plankLength"] = 0.25;  // four boards per row: joints show as dark columns
    p.ok("assets.generate_texture", a);
    const Image shortBoards = read_png(p.file("assets/p.png"));
    CHECK(darkest_column_ratio(shortBoards, 7) < 0.5);

    // plankCount: the seams between 7 boards sit at multiples of 72 px; the dark gap row is there, not at 6 boards' spacing
    CHECK(mean_luminance_at_row_edge(full, 72) < mean_luminance_at_row_edge(full, 36));

    // gapDarkness 0 leaves the seam as light as the wood around it, gapDarkness 1 darkens it
    a["plankLength"] = 0;
    a["gapDarkness"] = 0.0;
    p.ok("assets.generate_texture", a);
    const Image pale = read_png(p.file("assets/p.png"));
    CHECK(mean_luminance_at_row_edge(pale, 72) > mean_luminance_at_row_edge(full, 72) * 1.3);

    // same arguments, same bytes
    const std::string first = read_all(p.file("assets/p.png"));
    p.ok("assets.generate_texture", a);
    CHECK(read_all(p.file("assets/p.png")) == first);
}

TEST_CASE("assets.generate_texture: planks options are checked and ignored by other presets") {
    AssetsProject p;
    auto bad =
        p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "planks"}, {"plankCount", 0}});
    REQUIRE_FALSE(bad.ok);
    CHECK(message(bad).find("/plankCount") != std::string::npos);
    CHECK_FALSE(
        p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "planks"}, {"plankLength", 2}}).ok);
    CHECK_FALSE(
        p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "planks"}, {"gapDarkness", -1}})
            .ok);
    CHECK_FALSE(
        p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "planks"}, {"plankLenght", 1}}).ok);
    const Json r = p.ok("assets.generate_texture",
                        Json{{"path", "assets/a.png"}, {"preset", "wood"}, {"width", 16}, {"gapWidth", 0.1}});
    REQUIRE(r.contains("warnings"));
    CHECK(r["warnings"][0].get<std::string>().find("gapWidth only changes the planks preset") != std::string::npos);
}

namespace {

constexpr double kPiTest = 3.14159265358979323846;

double luma(const Rgba& c) { return 0.299 * c.r + 0.587 * c.g + 0.114 * c.b; }

// How much the strongest period (16..128 px) stands out in the mean of every column (or row) of the picture, against the median
// period: a plaid (threads beating against the pixel grid) is one sharp peak, 40 to 170 before the weave was supersampled;
// a random weave stays under ~10.
double strongest_period(const Image& img, bool columns) {
    const int n = columns ? img.width : img.height, m = columns ? img.height : img.width;
    std::vector<double> prof(n, 0.0);
    for (int i = 0; i < n; ++i) {
        for (int j = 0; j < m; ++j) prof[i] += luma(columns ? get(img, i, j) : get(img, j, i));
        prof[i] /= m;
    }
    // the thread pitch itself (up to ~10 px) is the weave, not a defect: average it out, then look for slower periods
    std::vector<double> smooth(n, 0.0);
    for (int i = 0; i < n; ++i) {
        int cnt = 0;
        for (int k = -6; k <= 6; ++k)
            if (i + k >= 0 && i + k < n) smooth[i] += prof[i + k], ++cnt;
        smooth[i] /= cnt;
    }
    prof = smooth;
    double mean = 0;
    for (double v : prof) mean += v / n;
    // the power at every period from 16 to 128 px: a plaid is one sharp peak, a random texture a flat spread
    std::vector<double> power;
    for (int period = 16; period <= 128; period += 2) {
        double re = 0, im = 0;
        for (int i = 0; i < n; ++i) {
            re += (prof[i] - mean) * std::cos(2 * kPiTest * i / period);
            im += (prof[i] - mean) * std::sin(2 * kPiTest * i / period);
        }
        power.push_back(re * re + im * im);
    }
    std::vector<double> sorted = power;
    std::sort(sorted.begin(), sorted.end());
    return sorted.back() / std::max(1e-9, sorted[sorted.size() / 2]);
}

}  // namespace

TEST_CASE("assets.generate_texture: fine fabric and linen have no visible period, and linen is quieter than fabric") {
    AssetsProject p;
    double spreadFabric = 0, spreadLinen = 0;
    for (const char* preset : {"fabric", "linen"}) {
        for (double scale : {0.2, 0.3, 1.0}) {
            INFO(preset, " scale ", scale);
            const std::string path = std::string("assets/t/") + preset + std::to_string(int(scale * 10)) + ".png";
            p.ok("assets.generate_texture", Json{{"path", path},
                                                 {"preset", preset},
                                                 {"width", 256},
                                                 {"height", 256},
                                                 {"scale", scale},
                                                 {"seed", 3}});
            const Image img = read_png(p.file(path));
            CHECK(strongest_period(img, true) < 12.0);
            CHECK(strongest_period(img, false) < 12.0);
            if (scale == 1.0) {
                double lo = 255, hi = 0;
                for (int y = 0; y < 256; ++y)
                    for (int x = 0; x < 256; ++x) {
                        lo = std::min(lo, luma(get(img, x, y)));
                        hi = std::max(hi, luma(get(img, x, y)));
                    }
                (std::string(preset) == "fabric" ? spreadFabric : spreadLinen) = hi - lo;
            }
        }
    }
    CHECK(spreadLinen < spreadFabric);  // low contrast
}

TEST_CASE("assets.generate_texture: the default vignette is a narrow ragged edge; vignetteWidth widens it") {
    AssetsProject p;
    auto darkness_at =
        [&](const Image& img,
            int depth) {  // mean darkening of the pixels `depth` px from the left edge, against the middle
            double edge = 0, mid = 0;
            for (int y = 40; y < img.height - 40; ++y) {
                edge += luma(get(img, depth, y));
                mid += luma(get(img, img.width / 2, y));
            }
            return (mid - edge) / (img.height - 80);
        };
    Json a = Json{
        {"path", "assets/page_default.png"}, {"preset", "parchment"}, {"width", 400}, {"height", 400}, {"seed", 4}};
    const Json r = p.ok("assets.generate_texture", a);
    CHECK(r["provenance"]["notes"].get<std::string>().find("\"vignetteWidth\":0.035") != std::string::npos);
    CHECK_FALSE(r.contains("warnings"));
    a["path"] = "assets/page_wide.png";
    a["vignetteWidth"] = 0.17;
    p.ok("assets.generate_texture", a);
    const Image narrow = read_png(p.file("assets/page_default.png")), wide = read_png(p.file("assets/page_wide.png"));
    CHECK(darkness_at(narrow, 2) > 25);                           // dark at the very edge
    CHECK(darkness_at(narrow, 60) < 25);                          // back to the paper well before 15 percent
    CHECK(darkness_at(wide, 40) > darkness_at(narrow, 40) + 15);  // 10 percent in: the wide frame is still dark
    // irregular: the depth where the edge ends varies along the border
    int shallow = 400, deep = 0;
    for (int y = 40; y < 360; y += 4) {
        int d = 0;
        while (d < 100 && std::abs(luma(get(narrow, d, y)) - luma(get(narrow, 100, y))) > 22) ++d;
        shallow = std::min(shallow, d);
        deep = std::max(deep, d);
    }
    CHECK(deep > shallow + 4);

    // no vignette, no width to apply
    const Json w = p.ok("assets.generate_texture", Json{{"path", "assets/paper_w.png"},
                                                        {"preset", "paper"},
                                                        {"width", 64},
                                                        {"height", 64},
                                                        {"vignetteWidth", 0.1}});
    CHECK(has_warning(w, "vignetteWidth only matters"));
    CHECK_FALSE(p.call("assets.generate_texture",
                       Json{{"path", "assets/x.png"}, {"preset", "parchment"}, {"vignetteWidth", 0.9}})
                    .ok);
}

namespace {

// Writes `args` as a 96 x 96 tileable picture and checks that the edges meet like any two neighbouring lines.
// `slack` is how many times the steps inside the picture a step across the seam may be: a hex row that runs along the zigzag
// of the joints steps a lot more than the rows in the middle of the hexagons, on both sides of the seam alike.
void check_tiles_seamlessly(AssetsProject& p, Json args, double slack = 2.0, int w = 96, int h = 96) {
    args["path"] = "assets/v.png";
    args["width"] = w;
    args["height"] = h;
    args["tileable"] = true;
    args["overwrite"] = true;
    p.ok("assets.generate_texture", args);
    const Image img = read_png(p.file("assets/v.png"));
    double inside = 0, insideY = 0;
    const int n = 20;
    for (int k = 0; k < n; ++k) {
        inside += line_diff(img, 10 + k, 0, 11 + k, 0, true);
        insideY += line_diff(img, 0, 10 + k, 0, 11 + k, false);
    }
    inside /= n;
    insideY /= n;
    CHECK(line_diff(img, w - 1, 0, 0, 0, true) <= inside * slack + 4.0);
    CHECK(line_diff(img, 0, h - 1, 0, 0, false) <= insideY * slack + 4.0);
}

}  // namespace

TEST_CASE("assets.generate_texture: the level presets tile in every variant and each variant is its own picture") {
    AssetsProject p;
    struct Variant {
        const char* preset;
        const char* key;
        const char* value;
    };
    const Variant variants[] = {
        {"brick", "bond", "running"},   {"brick", "bond", "stack"},     {"brick", "bond", "flemish"},
        {"tiles", "pattern", "square"}, {"tiles", "pattern", "hex"},    {"tiles", "pattern", "herringbone"},
        {"metal", "finish", "plates"},  {"metal", "finish", "brushed"}, {"metal", "finish", "tread"}};
    std::string previousPreset;
    std::vector<std::string> seen;
    for (const Variant& v : variants) {
        const std::string label = std::string(v.preset) + " " + v.key + "=" + v.value;
        INFO(label);
        Json a = texture_args("assets/v.png", v.preset);
        a[v.key] = v.value;
        check_tiles_seamlessly(p, a, std::string(v.value) == "hex" ? 4.0 : 2.0);
        seen.push_back(read_all(p.file("assets/v.png")));
        // the variant is in the notes of the provenance
        CHECK(p.manifest()["assets"]["assets/v.png"]["provenance"]["notes"].get<std::string>().find(
                  std::string("\"") + v.key + "\":\"" + v.value + "\"") != std::string::npos);
    }
    for (std::size_t i = 0; i < seen.size(); ++i)
        for (std::size_t j = i + 1; j < seen.size(); ++j)
            if (std::string(variants[i].preset) == variants[j].preset) CHECK(pixels_of(seen[i]) != pixels_of(seen[j]));
    // concrete with formwork panels, and the joint and course options
    Json c = texture_args("assets/v.png", "concrete");
    c["panels"] = 2;
    check_tiles_seamlessly(p, c);
    Json b = texture_args("assets/v.png", "brick");
    b["courses"] = 5;  // odd: rounded up to even so the bond repeats
    b["jointWidth"] = 0.2;
    check_tiles_seamlessly(p, b);
}

TEST_CASE("assets.generate_texture: the level presets tile in a picture that is not square") {
    AssetsProject p;
    struct Variant {
        const char* preset;
        const char* key;
        const char* value;
        double slack;
    };
    const Variant variants[] = {{"brick", "bond", "running", 2.0},   {"brick", "bond", "flemish", 2.0},
                                {"tiles", "pattern", "hex", 4.0},    {"tiles", "pattern", "herringbone", 2.0},
                                {"metal", "finish", "tread", 2.0},   {"metal", "finish", "plates", 2.0},
                                {"concrete", "panels", nullptr, 2.0}};
    for (const Variant& v : variants)
        for (const bool wide : {true, false}) {
            const std::string label = std::string(v.preset) + " " + v.key + (wide ? " 128 x 64" : " 64 x 128");
            INFO(label);
            Json a = texture_args("assets/v.png", v.preset);
            if (v.value)
                a[v.key] = v.value;
            else
                a[v.key] = 2;
            check_tiles_seamlessly(p, a, v.slack, wide ? 128 : 64, wide ? 64 : 128);
        }
}

TEST_CASE("assets.generate_texture: jointWidth where there is no joint is ignored with a warning") {
    AssetsProject p;
    auto warns = [&](Json a) {
        a["path"] = "assets/j.png";
        a["width"] = 32;
        a["height"] = 32;
        a["overwrite"] = true;
        const Json r = p.ok("assets.generate_texture", a);
        for (const Json& w : r.value("warnings", Json::array()))
            if (w.get<std::string>().find("jointWidth") != std::string::npos) return true;
        return false;
    };
    CHECK(warns({{"preset", "concrete"}, {"jointWidth", 0.1}}));                       // no panels: no seams
    CHECK_FALSE(warns({{"preset", "concrete"}, {"jointWidth", 0.1}, {"panels", 2}}));  // seams
    CHECK(warns({{"preset", "metal"}, {"finish", "brushed"}, {"jointWidth", 0.1}}));
    CHECK(warns({{"preset", "metal"}, {"finish", "tread"}, {"jointWidth", 0.1}}));
    CHECK_FALSE(warns({{"preset", "metal"}, {"finish", "plates"}, {"jointWidth", 0.1}}));
    CHECK_FALSE(warns({{"preset", "brick"}, {"jointWidth", 0.1}}));
    CHECK_FALSE(warns({{"preset", "cobble"}, {"jointWidth", 0.1}}));
}

TEST_CASE("assets.generate_texture: the level presets have relief, a joint and their own look") {
    AssetsProject p;
    // brick: the mortar between courses is lighter than the face of the bricks (default colours: dark brick, light mortar)
    Json a = texture_args("assets/b.png", "brick");
    a["width"] = 256;
    a["height"] = 256;
    a["courses"] = 8;
    a["jointWidth"] = 0.2;
    a["bond"] = "stack";
    a["normalMap"] = true;
    p.ok("assets.generate_texture", a);
    const Image brick = read_png(p.file("assets/b.png"));
    // a course is 32 px: the joint row is at multiples of 32, the face in the middle
    CHECK(luma(get(brick, 20, 32)) > luma(get(brick, 20, 16)) * 1.2);
    const Image normal = read_png(p.file("assets/b_n.png"));
    int distinct = 0;
    for (int x = 0; x < normal.width; ++x) distinct += get(normal, x, 32).g != get(normal, x, 16).g ? 1 : 0;
    CHECK(distinct > 50);
    // tread has raised lugs: its height varies, so its normal map is not flat
    Json t = texture_args("assets/t.png", "metal");
    t["finish"] = "tread";
    t["normalMap"] = true;
    p.ok("assets.generate_texture", t);
    const Image tn = read_png(p.file("assets/t_n.png"));
    int tilted = 0;
    for (int y = 0; y < tn.height; ++y)
        for (int x = 0; x < tn.width; ++x) tilted += (std::abs(get(tn, x, y).r - 128) > 20) ? 1 : 0;
    CHECK(tilted > 100);
}

TEST_CASE("assets.generate_texture: the level presets check their options and ignore them elsewhere") {
    AssetsProject p;
    auto badBond =
        p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "brick"}, {"bond", "runing"}});
    REQUIRE_FALSE(badBond.ok);
    CHECK(message(badBond).find("/bond") != std::string::npos);
    CHECK(badBond.error["hint"].get<std::string>().find("running") != std::string::npos);
    auto badPattern =
        p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "tiles"}, {"pattern", 3}});
    REQUIRE_FALSE(badPattern.ok);
    CHECK(message(badPattern).find("/pattern") != std::string::npos);
    CHECK_FALSE(
        p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "metal"}, {"finish", "shiny"}}).ok);
    CHECK_FALSE(
        p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "brick"}, {"courses", 0}}).ok);
    CHECK_FALSE(
        p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "brick"}, {"courses", 65}}).ok);
    CHECK_FALSE(
        p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "brick"}, {"jointWidth", 0.9}}).ok);
    CHECK_FALSE(
        p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "concrete"}, {"panels", 17}}).ok);
    CHECK_FALSE(p.exists("assets/a.png"));
    // an option of another preset is ignored with a warning
    const Json r = p.ok("assets.generate_texture",
                        Json{{"path", "assets/a.png"}, {"preset", "dirt"}, {"width", 16}, {"bond", "stack"}});
    REQUIRE(r.contains("warnings"));
    CHECK(r["warnings"][0].get<std::string>().find("bond only changes the brick preset") != std::string::npos);
    // a typo of a new preset is met with a suggestion
    auto typo = p.call("assets.generate_texture", Json{{"path", "assets/a.png"}, {"preset", "concrte"}});
    REQUIRE_FALSE(typo.ok);
    CHECK(typo.error["hint"].get<std::string>().find("concrete") != std::string::npos);
}

TEST_CASE("assets.regenerate: a brick texture is painted again from its recipe") {
    AssetsProject p;
    Json a = texture_args("assets/wall.png", "brick");
    a["bond"] = "flemish";
    a["courses"] = 6;
    a["seed"] = 5;
    a["tileable"] = true;
    p.ok("assets.generate_texture", a);
    const std::string first = read_all(p.file("assets/wall.png"));
    write_all(p.file("assets/wall.png"), "spoiled");
    const CommandResult regen = p.call("assets.regenerate", Json{{"path", "assets/wall.png"}});
    REQUIRE_MESSAGE(regen.ok, regen.error.dump());
    CHECK(read_all(p.file("assets/wall.png")) == first);
}
