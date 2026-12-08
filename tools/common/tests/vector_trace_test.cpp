// vector.trace and trace_image (fa/tooling/vector_trace.h, docs/VECTOR.md "Trace an image"): colour regions with holes, pixel art that
// keeps its corners, speckles, an alpha background, the same SVG every run, the shared edges of touching colours and the errors.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <string>

#include "asset_test_helpers.h"
#include "fa/tooling/vector_trace.h"

using namespace fa;
using namespace fa::testing;

namespace {

constexpr Rgba kWhite{255, 255, 255, 255}, kDark{20, 30, 60, 255}, kRed{220, 40, 40, 255}, kBlue{30, 80, 220, 255},
    kYellow{240, 220, 40, 255}, kClear{0, 0, 0, 0};

std::string error_of(const CommandResult& r) {
    return r.error["message"].get<std::string>() + " " + r.error.value("hint", std::string());
}

bool contains(const std::string& text, const std::string& needle) { return text.find(needle) != std::string::npos; }

std::string hex(Rgba c) {
    static const char* d = "0123456789abcdef";
    std::string s = "#";
    for (std::uint8_t v : {c.r, c.g, c.b}) s += std::string(1, d[v >> 4]) + d[v & 15];
    return s;
}

void fill_disc(Image& img, double cx, double cy, double r, Rgba c) {
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x)
            if (std::hypot(x + 0.5 - cx, y + 0.5 - cy) <= r) fill_rect(img, x, y, 1, 1, c);
}

TraceResult traced(const Image& img, const TraceOptions& o = {}) {
    auto r = trace_image(img, o);
    if (!r.ok()) FAIL(r.error().message << " " << r.error().hint);
    return *r;
}

// The preview of a dry run of vector.trace on a PNG written into the project.
Json trace_command(const AssetsProject& p, const Image& img, Json args = Json::object()) {
    write_png(p.file("assets/art/pic.png"), img);
    args["image"] = "assets/art/pic.png";
    args["dryRun"] = true;
    return p.ok("vector.trace", args);
}

}  // namespace

TEST_CASE("vector.trace: a two-colour shape with a hole is one filled outline with a hole in it") {
    Image img = make_image(40, 40, kWhite);
    fill_rect(img, 8, 8, 24, 24, kDark);
    fill_rect(img, 16, 16, 8, 8, kWhite);
    const TraceResult t = traced(img);
    REQUIRE(t.layers.size() == 2);
    // white is the larger colour: it is painted first, as the whole picture
    CHECK(t.layers[0].colour == hex(kWhite));
    CHECK(t.layers[0].nodes == 4);
    CHECK(t.layers[1].colour == hex(kDark));
    CHECK(t.layers[1].paths == 1);
    CHECK(t.layers[1].nodes == 8);  // the outer square and the square hole, corners only
    CHECK(t.nodes == 12);
    CHECK(t.colourMatch >= 0.999);
    CHECK(contains(t.svg, "<g id=\"colour-2\" fill=\"#141e3c\""));
    CHECK(contains(t.svg, "viewBox=\"0 0 40 40\""));
    // the hole really is a hole: the picture drawn back has the background in its middle
    const AssetsProject p;
    const Json r = trace_command(p, img, {{"previewSize", 40}});
    const Image preview = read_png(std::filesystem::path(r["$image"]["path"].get<std::string>()));
    CHECK(get(preview, 20, 20) == kWhite);
    CHECK(get(preview, 10, 10) == kDark);
    CHECK(r["colourMatch"].get<double>() >= 0.999);
}

TEST_CASE("vector.trace: pixel art keeps its corners and the node count stays low") {
    Image img = make_image(32, 32, kClear);
    fill_rect(img, 4, 14, 24, 14, kBlue);  // body
    fill_rect(img, 10, 4, 12, 10, kRed);   // head
    fill_rect(img, 13, 7, 2, 2, kYellow);  // eye
    fill_rect(img, 17, 7, 2, 2, kYellow);
    // a staircase roof on the head: one pixel more per row
    for (int i = 0; i < 4; ++i) fill_rect(img, 10 + i, 3 - i + 3, 1, 1, kClear);
    const TraceResult t = traced(img);
    REQUIRE(t.layers.size() == 3);
    CHECK(t.colourMatch >= 0.97);
    CHECK(t.nodes <= 40);
    // the transparent background is not a layer: the drawing does not fill it
    CHECK(!contains(t.svg, "#000000"));
    const AssetsProject p;
    const Json r = trace_command(p, img, {{"previewSize", 32}});
    const Image preview = read_png(std::filesystem::path(r["$image"]["path"].get<std::string>()));
    CHECK(get(preview, 0, 0).a < 20);
    CHECK(get(preview, 31, 31).a < 20);
    CHECK(get(preview, 6, 20) == kBlue);
    // hard pixel art: smooth false keeps every step, a plain rectangle still has four nodes either way
    Image sprite = make_image(20, 16, kClear);
    fill_rect(sprite, 4, 5, 12, 7, kRed);
    for (bool smooth : {true, false}) {
        TraceOptions o;
        o.smooth = smooth;
        const TraceResult s = traced(sprite, o);
        REQUIRE(s.layers.size() == 1);
        CHECK(s.nodes == 4);
        CHECK((contains(s.svg, "M4 5") || contains(s.svg, "M16 5") || contains(s.svg, "M16 12") ||
               contains(s.svg, "M4 12")));
    }
    // a diagonal edge: smoothed it is a line, unsmoothed it keeps its steps
    Image tri = make_image(24, 24, kClear);
    for (int y = 0; y < 20; ++y) fill_rect(tri, 2, 2 + y, y + 1, 1, kRed);
    TraceOptions soft, hard;
    hard.smooth = false;
    const TraceResult a = traced(tri, soft), b = traced(tri, hard);
    CHECK(a.nodes <= 6);
    CHECK(b.nodes > 30);
    CHECK(a.colourMatch >= 0.97);
    CHECK(b.colourMatch >= 0.99);
}

TEST_CASE("vector.trace: a disc on a transparent background is a few curves") {
    Image img = make_image(64, 64, kClear);
    fill_disc(img, 32, 32, 24, kRed);
    const TraceResult t = traced(img);
    REQUIRE(t.layers.size() == 1);
    CHECK(t.layers[0].paths == 1);
    CHECK(t.layers[0].nodes <= 16);
    CHECK(contains(t.svg, "C"));
    CHECK(t.colourMatch >= 0.97);
    // a looser tolerance gives no more nodes
    TraceOptions loose;
    loose.tolerance = 2;
    CHECK(traced(img, loose).nodes <= t.nodes);
}

TEST_CASE("vector.trace: speckles merge into the colour around them") {
    Image img = make_image(30, 30, kWhite);
    fill_rect(img, 5, 5, 20, 20, kRed);
    // single pixels of noise, one inside the red, two in the white, and a two-pixel one
    fill_rect(img, 10, 10, 1, 1, kWhite);
    fill_rect(img, 1, 1, 1, 1, kRed);
    fill_rect(img, 28, 2, 1, 1, kRed);
    fill_rect(img, 15, 27, 2, 1, kRed);
    const TraceResult clean = traced(img);
    CHECK(clean.speckles == 4);
    REQUIRE(clean.layers.size() == 2);
    CHECK(clean.layers[1].paths == 1);
    CHECK(clean.layers[1].nodes == 4);
    CHECK(clean.colourMatch >= 0.99);
    TraceOptions keep;
    keep.minArea = 0;
    const TraceResult all = traced(img, keep);
    CHECK(all.speckles == 0);
    CHECK(all.layers[1].paths == 4);
    CHECK(all.nodes > clean.nodes);
}

TEST_CASE("vector.trace: touching colours share their edge, with no gap between them") {
    Image img = make_image(20, 20, kRed);
    fill_rect(img, 10, 0, 10, 20, kBlue);
    const AssetsProject p;
    const Json r = trace_command(p, img, {{"previewSize", 40}});
    CHECK(r["colours"] == 2);
    const Image preview = read_png(std::filesystem::path(r["$image"]["path"].get<std::string>()));
    for (int y = 0; y < 40; ++y)
        for (int x = 17; x <= 23; ++x) CHECK(get(preview, x, y).a == 255);
    CHECK(get(preview, 5, 20) == kRed);
    CHECK(get(preview, 35, 20) == kBlue);
    // three colours around one point: still no hole where they meet
    Image three = make_image(30, 30, kRed);
    fill_rect(three, 15, 0, 15, 15, kBlue);
    fill_rect(three, 15, 15, 15, 15, kYellow);
    const TraceResult t = traced(three);
    CHECK(t.layers.size() == 3);
    CHECK(t.colourMatch >= 0.999);
}

TEST_CASE("vector.trace: colours as a count or a list, the picture's own colours kept when there are few") {
    Image img = make_image(30, 10, kWhite);
    fill_rect(img, 10, 0, 10, 10, kRed);
    fill_rect(img, 20, 0, 10, 10, kBlue);
    TraceOptions o;
    o.colourCount = 8;
    const TraceResult own = traced(img, o);
    REQUIRE(own.layers.size() == 3);
    std::vector<std::string> colours;
    for (const TraceLayer& l : own.layers) colours.push_back(l.colour);
    CHECK(std::count(colours.begin(), colours.end(), hex(kRed)) == 1);
    CHECK(std::count(colours.begin(), colours.end(), hex(kBlue)) == 1);
    CHECK(std::count(colours.begin(), colours.end(), hex(kWhite)) == 1);
    // two colours: the blue and the white merge into whichever is nearest
    o.colourCount = 2;
    CHECK(traced(img, o).layers.size() == 2);
    // a list: every pixel takes the nearest listed colour
    const AssetsProject p;
    const Json r = trace_command(p, img, {{"colours", Json::array({"#ffffff", "#ff0000"})}});
    CHECK(r["colours"] == 2);
    CHECK(contains(r["svg"].get<std::string>(), "#ff0000"));
}

TEST_CASE("vector.trace: the same picture gives the same SVG every time") {
    Image img = make_image(48, 48, kWhite);
    fill_disc(img, 20, 24, 14, kRed);
    fill_disc(img, 32, 24, 10, kBlue);
    for (int i = 0; i < 40; ++i) fill_rect(img, 3 + (i * 7) % 40, 2 + (i * 11) % 40, 1, 1, i % 3 ? kYellow : kDark);
    TraceOptions o;
    o.colourCount = 4;
    const std::string first = traced(img, o).svg;
    for (int i = 0; i < 3; ++i) CHECK(traced(img, o).svg == first);
}

TEST_CASE("vector.trace: writes next to the picture, refuses to replace without overwrite, previews and reports") {
    AssetsProject p;
    Image img = make_image(24, 24, kWhite);
    fill_rect(img, 6, 6, 12, 12, kBlue);
    write_png(p.file("assets/art/logo.png"), img);
    const Json r = p.ok("vector.trace", Json{{"image", "assets/art/logo.png"}, {"previewSize", 48}});
    CHECK(r["written"] == "assets/art/logo.svg");
    CHECK(p.exists("assets/art/logo.svg"));
    CHECK(r["colours"] == 2);
    CHECK(r["layers"].size() == 2);
    CHECK(r["layers"][1].contains("nodes"));
    CHECK(r["tolerance"] == 0.5);
    CHECK(r["colourMatch"].get<double>() >= 0.999);
    CHECK(r.contains("$image"));
    CHECK(has_text(r["nextSteps"], "vector.simplify"));
    // the SVG is a drawing the other vector commands read
    const Json info = p.ok("vector.info", Json{{"source", "assets/art/logo.svg"}, {"previewSize", 32}});
    CHECK(info["elements"].size() >= 2);
    // a second run does not replace it
    const CommandResult again = p.call("vector.trace", Json{{"image", "assets/art/logo.png"}});
    REQUIRE(!again.ok);
    CHECK(contains(error_of(again), "already exists"));
    CHECK(contains(error_of(again), "overwrite"));
    CHECK(p.ok("vector.trace", Json{{"image", "assets/art/logo.png"}, {"overwrite", true}, {"preview", false}})
              .contains("written"));
    // out, and a dry run that writes nothing
    const Json dry = p.ok("vector.trace",
                          Json{{"source", "assets/art/logo.png"}, {"out", "assets/art/other.svg"}, {"dryRun", true}});
    CHECK(dry["dryRun"] == true);
    CHECK(contains(dry["svg"].get<std::string>(), "<svg"));
    CHECK(!p.exists("assets/art/other.svg"));
}

TEST_CASE("vector.trace: errors name the argument and say what to do") {
    AssetsProject p;
    Image img = make_image(16, 16, kWhite);
    fill_rect(img, 4, 4, 8, 8, kRed);
    write_png(p.file("assets/art/a.png"), img);

    CommandResult r = p.call("vector.trace", Json{{"image", "assets/art/missing.png"}});
    REQUIRE(!r.ok);
    CHECK(contains(error_of(r), "/image"));
    CHECK(contains(error_of(r), "missing.png"));

    r = p.call("vector.trace", Json::object());
    REQUIRE(!r.ok);
    CHECK(contains(error_of(r), "no picture was given"));

    r = p.call("vector.trace", Json{{"image", "assets/art/a.png"}, {"source", "assets/art/a.png"}});
    REQUIRE(!r.ok);
    CHECK(contains(error_of(r), "more than one"));

    r = p.call("vector.trace",
               Json{{"image", "assets/art/a.png"}, {"colours", Json::array({"#ff0000", "ff00zz"})}, {"dryRun", true}});
    REQUIRE(!r.ok);
    CHECK(contains(error_of(r), "/colours/1"));
    CHECK(contains(error_of(r), "#rrggbb"));

    r = p.call("vector.trace",
               Json{{"image", "assets/art/a.png"}, {"colours", Json::array({"#ff0000", "abcdef"})}, {"dryRun", true}});
    REQUIRE(!r.ok);
    CHECK(contains(error_of(r), "/colours/1"));
    CHECK(contains(error_of(r), "Did you mean \"#abcdef\""));

    r = p.call("vector.trace", Json{{"image", "assets/art/a.png"}, {"colours", 100}});
    REQUIRE(!r.ok);
    CHECK(contains(error_of(r), "/colours"));

    r = p.call("vector.trace", Json{{"image", "assets/art/a.png"}, {"colours", "red"}});
    REQUIRE(!r.ok);
    CHECK(contains(error_of(r), "/colours"));

    r = p.call("vector.trace", Json{{"image", "assets/art/a.png"}, {"tolerence", 1}});
    REQUIRE(!r.ok);
    CHECK(contains(error_of(r), "tolerance"));

    r = p.call("vector.trace", Json{{"image", "assets/art/a.png"}, {"tolerance", 0}});
    REQUIRE(!r.ok);
    CHECK(contains(error_of(r), "/tolerance"));

    r = p.call("vector.trace", Json{{"image", "assets/art/a.png"}, {"out", "assets/art/a.txt"}});
    REQUIRE(!r.ok);
    CHECK(contains(error_of(r), "/out"));

    // nothing opaque: the function says so and how to fix it
    write_png(p.file("assets/art/clear.png"), make_image(8, 8, kClear));
    r = p.call("vector.trace", Json{{"image", "assets/art/clear.png"}});
    REQUIRE(!r.ok);
    CHECK(contains(error_of(r), "no opaque pixel"));
    CHECK(contains(error_of(r), "alphaThreshold"));
}

TEST_CASE("trace_image: limits are counts, and a bad option names its pointer") {
    TraceOptions o;
    CHECK(!trace_image(Image{}, o).ok());
    const Image big = make_image(2049, 2049, kWhite);
    auto tooBig = trace_image(big, o);
    REQUIRE(!tooBig.ok());
    CHECK(contains(tooBig.error().message, "2048"));
    CHECK(contains(tooBig.error().hint, "image.resize"));
    o.minArea = -1;
    auto bad = trace_image(make_image(4, 4, kRed), o);
    REQUIRE(!bad.ok());
    CHECK(contains(bad.error().message, "/minArea"));
    // noise with no structure needs more nodes than the limit: the call fails and says how to get fewer
    Image noise = make_image(48, 48, kWhite);
    std::uint32_t s = 12345;
    for (int y = 0; y < 48; ++y)
        for (int x = 0; x < 48; ++x) {
            s = s * 1664525u + 1013904223u;
            if ((s >> 16) & 1) fill_rect(noise, x, y, 1, 1, kDark);
        }
    TraceOptions raw;
    raw.minArea = 0;
    raw.smooth = false;
    raw.colourCount = 2;
    raw.maxNodes = 100;
    raw.measureMatch = false;
    auto r = trace_image(noise, raw);
    REQUIRE(!r.ok());
    CHECK(contains(r.error().message, "100 nodes"));
    CHECK(contains(r.error().hint, "minArea"));
    raw.maxNodes = 0;
    CHECK(contains(trace_image(noise, raw).error().message, "/maxNodes"));
}
