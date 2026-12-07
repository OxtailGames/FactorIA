// The image tools on the core palette and dither code (M80.2): every dither method on a gradient, the palette formats,
// image.palette.list / image.palette.import, image.export {indexed: true} and the maxColorsPerSprite rule with its fix
// (docs/images/IMAGES_PIXEL_ART.md, "Dither methods, palettes and colour limits").
#include <doctest.h>

#include <cstdint>
#include <set>
#include <string>
#include <vector>

#include "asset_test_helpers.h"
#include "fa/core/dither.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/palette.h"
#include "fa/tooling/art_check.h"
#include "fa/tooling/image_doc.h"
#include "fa/tooling/palette.h"
#include "fa/tooling/style_guide.h"

using namespace fa;
using namespace fa::testing;

namespace {

Json op(const std::string& type, Json extra = Json::object()) {
    Json j = {{"type", type}};
    for (auto& [k, v] : extra.items()) j[k] = v;
    return j;
}

Result<ImageRender> try_draw(const Json& doc) {
    auto parsed = parse_image_document(doc, "test.image.json", "");
    if (!parsed.ok()) return make_error(parsed.error().message, parsed.error().hint);
    return composite_image_document(*parsed, {""});
}

// A black to white gradient, 64 x 16, with these adjustments.
Json gradient_doc(Json ops) {
    Json layer = {{"kind", "gradient"},
                  {"gradient",
                   {{"type", "linear"},
                    {"angle", 90},
                    {"stops", Json::array({{{"at", 0}, {"color", "#000000"}}, {{"at", 1}, {"color", "#ffffff"}}})}}},
                  {"adjustments", std::move(ops)}};
    return {{"format", kImageDocFormat}, {"width", 64}, {"height", 16}, {"layers", Json::array({layer})}};
}

std::uint64_t fnv(const std::vector<std::uint8_t>& bytes) {
    std::uint64_t h = 1469598103934665603ull;
    for (const std::uint8_t b : bytes) h = (h ^ b) * 1099511628211ull;
    return h;
}

struct ProjectRoot {
    std::filesystem::path previous = fs::project_root();
    explicit ProjectRoot(const std::filesystem::path& dir) { fs::set_project_root(dir); }
    ~ProjectRoot() { fs::set_project_root(previous); }
};

// The chunks of a PNG by type.
std::vector<std::uint8_t> chunk(const std::vector<std::uint8_t>& png, const std::string& type) {
    std::size_t at = 8;
    while (at + 12 <= png.size()) {
        const std::size_t len = (std::size_t(png[at]) << 24) | (std::size_t(png[at + 1]) << 16) |
                                (std::size_t(png[at + 2]) << 8) | png[at + 3];
        if (std::string(png.begin() + at + 4, png.begin() + at + 8) == type)
            return {png.begin() + at + 8, png.begin() + at + 8 + len};
        at += 12 + len;
    }
    return {};
}

std::vector<std::uint8_t> read_bytes_of(const std::filesystem::path& p) {
    const std::string text = read_all(p);
    return {text.begin(), text.end()};
}

}  // namespace

TEST_CASE("dither: every method on a gradient gives only palette colours and a pinned result") {
    struct Expected {
        const char* method;
        std::uint64_t hash;
    };
    const std::vector<Expected> methods = {
        {"none", 11689771824539401091ull},       {"bayer2", 9626677778114817923ull},
        {"bayer4", 1850245597643493507ull},      {"bayer8", 7592771953432333091ull},
        {"bayer16", 2365576570421616643ull},     {"clusteredDot", 16462753996876142435ull},
        {"blueNoise", 15254431716817600166ull},  {"floydSteinberg", 17611356760234270251ull},
        {"atkinson", 15848411347948881046ull},   {"sierra", 8658514728668236310ull},
        {"sierraLite", 15911279370776565779ull}, {"burkes", 1535504692070482006ull},
        {"jarvis", 8182772448160106523ull},      {"stucki", 4194306722794049102ull},
    };
    CHECK(methods.size() == dither_method_names().size());
    std::set<std::uint64_t> seen;
    for (const Expected& m : methods) {
        CAPTURE(m.method);
        auto r = try_draw(gradient_doc(Json::array({op("dither", {{"method", m.method}})})));
        REQUIRE(r.ok());
        int whites = 0;
        for (std::size_t i = 0; i < r->image.rgba.size(); i += 4) {
            const std::uint8_t v = r->image.rgba[i];
            CHECK((v == 0 || v == 255));
            whites += v == 255;
        }
        if (std::string(m.method) != "none") CHECK(whites > 64);  // neither all black nor all white
        CHECK(fnv(r->image.rgba) == m.hash);
        // the same picture again is the same bytes
        auto again = try_draw(gradient_doc(Json::array({op("dither", {{"method", m.method}})})));
        CHECK(again->image.rgba == r->image.rgba);
    }
}

TEST_CASE("dither: an unknown method teaches, with the closest name") {
    auto r = try_draw(gradient_doc(Json::array({op("dither", {{"method", "bayr8"}})})));
    REQUIRE_FALSE(r.ok());
    const std::string text = r.error().message + " " + r.error().hint;
    CHECK(text.find("bayer8") != std::string::npos);
    auto q = try_draw(gradient_doc(Json::array({op("quantize", {{"palette", "pc16"}, {"dither", "stuki"}})})));
    REQUIRE_FALSE(q.ok());
    CHECK((q.error().message + " " + q.error().hint).find("stucki") != std::string::npos);
}

TEST_CASE("palette: built-in names work in a quantize adjustment, an unknown one teaches") {
    auto r = try_draw(gradient_doc(Json::array({op("quantize", {{"palette", "grey4"}})})));
    REQUIRE(r.ok());
    std::set<std::uint8_t> greys;
    for (std::size_t i = 0; i < r->image.rgba.size(); i += 4) greys.insert(r->image.rgba[i]);
    CHECK(greys.size() == 4);
    auto bad = try_draw(gradient_doc(Json::array({op("quantize", {{"palette", "pc61"}})})));
    REQUIRE_FALSE(bad.ok());
    CHECK((bad.error().message + " " + bad.error().hint).find("pc16") != std::string::npos);
}

TEST_CASE("palette: .pal (JASC and RIFF), .gpl, .hex, images and built-in names are read") {
    TempDir tmp;
    ProjectRoot root(tmp.path);
    write_all(tmp.path / "a.pal", "JASC-PAL\r\n0100\r\n3\r\n255 0 0\r\n0 255 0\r\n0 0 255\r\n");
    std::string riff = "RIFF";
    auto le32 = [](std::uint32_t v) { return std::string{char(v), char(v >> 8), char(v >> 16), char(v >> 24)}; };
    const std::string data = std::string{0, 3} + std::string{3, 0} + std::string{char(255), 0, 0, 0} +
                             std::string{0, char(255), 0, 0} + std::string{0, 0, char(255), 0};
    riff += le32(4 + 8 + std::uint32_t(data.size())) + "PAL data" + le32(std::uint32_t(data.size())) + data;
    write_all(tmp.path / "b.pal", riff);
    write_all(tmp.path / "c.gpl", "GIMP Palette\nName: Test\n#\n255 0 0 red\n0 255 0 green\n0 0 255 blue\n");
    write_all(tmp.path / "d.hex", "ff0000\n00ff00\n0000ff\n");
    Image img;
    img.width = 3;
    img.height = 1;
    img.rgba = {255, 0, 0, 255, 0, 255, 0, 255, 0, 0, 255, 255};
    REQUIRE(save_png(img, "e.png").ok());
    for (const char* file : {"a.pal", "b.pal", "c.gpl", "d.hex", "e.png"}) {
        CAPTURE(file);
        auto p = read_palette(file);
        REQUIRE(p.ok());
        REQUIRE(p->colors.size() == 3);
        CHECK(p->colors[0].r == 255);
        CHECK(p->colors[1].g == 255);
        CHECK(p->colors[2].b == 255);
        auto rgb = load_palette(Json(file));  // the Json entry point takes them too
        REQUIRE(rgb.ok());
        CHECK(rgb->size() == 3);
    }
    auto builtin = read_palette("pc16");
    REQUIRE(builtin.ok());
    CHECK(builtin->colors.size() == 16);
    auto missing = read_palette("pc61");
    REQUIRE_FALSE(missing.ok());
    CHECK((missing.error().message + missing.error().hint).find("pc16") != std::string::npos);
}

TEST_CASE("image.palette.list and image.palette.import") {
    AssetsProject p;
    const Json list = p.ok("image.palette.list", Json::object());
    CHECK(list["palettes"].size() == builtin_palette_names().size());
    CHECK(list["palettes"][0]["colors"].is_array());
    CHECK_FALSE(p.call("image.palette.list", {{"name", "pc61"}}).ok);
    CHECK(p.ok("image.palette.list", {{"name", "pc16"}})["palettes"].size() == 1);

    write_all(p.file("assets/pico.gpl"), "GIMP Palette\nName: Pico\n#\n255 0 77 a\n0 228 54 b\n");
    const Json imported = p.ok("image.palette.import", {{"path", "assets/pico.gpl"}, {"out", "assets/pico.hex"}});
    CHECK(imported["colors"].size() == 2);
    CHECK(p.exists("assets/pico.hex"));
    CHECK_FALSE(
        p.call("image.palette.import", {{"path", "assets/pico.gpl"}, {"out", "assets/pico.hex"}}).ok);  // exists
    CHECK_FALSE(p.call("image.palette.import", {{"path", "assets/none.gpl"}}).ok);
    // the written file is itself a palette
    const Json again = p.ok("image.palette.import", {{"path", "assets/pico.hex"}});
    CHECK(again["colors"] == imported["colors"]);
}

TEST_CASE("image.export {indexed: true}: palette order, tRNS, a palette argument and the teaching errors") {
    AssetsProject p;
    const std::string doc = "assets/art/t.image.json";
    Json layers = Json::array({{{"kind", "fill"}, {"color", "#00ff00"}, {"width", 2}, {"height", 2}},
                               {{"kind", "fill"}, {"color", "#ff0000"}, {"x", 2}, {"width", 2}, {"height", 2}}});
    p.ok("image.create", {{"path", doc}, {"width", 4}, {"height", 4}, {"layers", layers}});

    // no palette: the picture's colours in reading order, and a transparent entry for the empty pixels (tRNS)
    const Json r = p.ok("image.export", {{"path", doc}, {"out", "assets/art/t-idx.png"}, {"indexed", true}});
    CHECK(r["indexed"]["colors"].get<int>() == 3);
    const auto png = read_bytes_of(p.file("assets/art/t-idx.png"));
    const auto plte = chunk(png, "PLTE");
    REQUIRE(plte.size() >= 9);
    CHECK(plte[1] == 255);  // reading order: the first pixel is the green one
    const auto trns = chunk(png, "tRNS");
    CHECK_FALSE(trns.empty());
    const Image back = read_png(p.file("assets/art/t-idx.png"));
    CHECK(get(back, 0, 0) == Rgba{0, 255, 0, 255});
    CHECK(get(back, 3, 1) == Rgba{255, 0, 0, 255});
    CHECK(get(back, 0, 3).a == 0);

    // a palette argument: the picture takes the nearest colours of the built-in palette, entry order of the palette
    const Json pc = p.ok(
        "image.export",
        {{"path", doc}, {"out", "assets/art/t16.png"}, {"indexed", true}, {"palette", "pc16"}, {"dither", "bayer4"}});
    CHECK(pc["indexed"]["palette"].is_string());
    CHECK(chunk(read_bytes_of(p.file("assets/art/t16.png")), "PLTE").size() >= 3 * 16);

    // a document palette: its order is kept (blue is first and unused), and a colour outside it is an error
    p.ok("image.create", {{"path", "assets/art/pal.image.json"},
                          {"width", 4},
                          {"height", 4},
                          {"layers", layers},
                          {"palette", Json::array({"#0000ff", "#ff0000", "#00ff00"})}});
    const Json withPal = p.ok(
        "image.export", {{"path", "assets/art/pal.image.json"}, {"out", "assets/art/pal-idx.png"}, {"indexed", true}});
    CHECK(withPal["indexed"]["palette"].is_string());
    const auto plte2 = chunk(read_bytes_of(p.file("assets/art/pal-idx.png")), "PLTE");
    REQUIRE(plte2.size() >= 9);
    CHECK(plte2[2] == 255);  // entry 0 is blue
    CHECK(plte2[3] == 255);  // entry 1 is red
    p.ok("image.create", {{"path", "assets/art/off.image.json"},
                          {"width", 4},
                          {"height", 4},
                          {"layers", Json::array({{{"kind", "fill"}, {"color", "#123456"}}})},
                          {"palette", Json::array({"#0000ff", "#ff0000"})}});
    CHECK_FALSE(p.call("image.export",
                       {{"path", "assets/art/off.image.json"}, {"out", "assets/art/off-idx.png"}, {"indexed", true}})
                    .ok);

    // errors
    CHECK_FALSE(p.call("image.export", {{"path", doc}, {"out", "assets/art/x1.png"}, {"palette", "pc16"}}).ok);
    CHECK_FALSE(
        p.call("image.export", {{"path", doc}, {"out", "assets/art/x2.png"}, {"indexed", true}, {"dither", "bayer4"}})
            .ok);
    const CommandResult bad = p.call(
        "image.export",
        {{"path", doc}, {"out", "assets/art/x3.png"}, {"indexed", true}, {"palette", "pc16"}, {"dither", "bayr4"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("bayer4") != std::string::npos);

    // more than 256 colours without a palette teaches the fix
    Json big = {{"kind", "gradient"},
                {"gradient",
                 {{"type", "linear"},
                  {"angle", 90},
                  {"stops", Json::array({{{"at", 0}, {"color", "#ff0000"}},
                                         {{"at", 0.5}, {"color", "#00ff00"}},
                                         {{"at", 1}, {"color", "#0000ff"}}})}}}};
    p.ok("image.create",
         {{"path", "assets/art/big.image.json"}, {"width", 1000}, {"height", 1}, {"layers", Json::array({big})}});
    const CommandResult many = p.call(
        "image.export", {{"path", "assets/art/big.image.json"}, {"out", "assets/art/big-idx.png"}, {"indexed", true}});
    REQUIRE_FALSE(many.ok);
    CHECK(many.error.dump().find("maxColors") != std::string::npos);
    CHECK(p.ok("image.export", {{"path", "assets/art/big.image.json"},
                                {"out", "assets/art/big16.png"},
                                {"indexed", true},
                                {"palette", "pc16"},
                                {"dither", "floydSteinberg"}})["indexed"]["colors"]
              .get<int>() <= 17);
}

TEST_CASE("maxColorsPerSprite: parsed, judged by the art checks and fixed by quantize maxColors") {
    StyleParse ok = parse_style(Json::parse(R"({"maxColorsPerSprite": 4})"));
    CHECK(ok.problems.empty());
    REQUIRE(ok.guide.maxColorsPerSprite);
    CHECK(*ok.guide.maxColorsPerSprite == 4);
    for (const char* bad :
         {R"({"maxColorsPerSprite": 1})", R"({"maxColorsPerSprite": 300})", R"({"maxColorsPerSprite": 4.5})"}) {
        StyleParse b = parse_style(Json::parse(bad));
        REQUIRE_FALSE(b.problems.empty());
        CHECK(b.problems[0].pointer == "/style/maxColorsPerSprite");
    }

    Image img;
    img.width = 6;
    img.height = 1;
    img.rgba = {255, 0, 0, 255, 0, 255, 0, 255, 0, 0, 255, 255, 255, 255, 0, 255, 255, 0, 255, 255, 0, 255, 255, 255};
    const ArtMeasure m = measure_art(img);
    CHECK(m.distinct == 6);
    auto rules = evaluate_style_rules(m, ok.guide, {});
    const ArtRule* rule = nullptr;
    for (const ArtRule& r : rules)
        if (r.rule == "maxColorsPerSprite") rule = &r;
    REQUIRE(rule);
    CHECK(rule->verdict == Verdict::Fail);
    CHECK(rule->message.find("6") != std::string::npos);
    CHECK(rule->hint.find("maxColors") != std::string::npos);
    StyleParse roomy = parse_style(Json::parse(R"({"maxColorsPerSprite": 6})"));
    for (const ArtRule& r : evaluate_style_rules(m, roomy.guide, {}))
        if (r.rule == "maxColorsPerSprite") CHECK(r.verdict == Verdict::Ok);

    // the fix: quantize with maxColors leaves at most that many colours, deterministically
    AssetsProject p;
    write_png(p.file("assets/art/six.png"), img);
    Json layer = {{"kind", "pixels"},
                  {"source", "assets/art/six.png"},
                  {"adjustments", Json::array({op("quantize", {{"maxColors", 4}})})}};
    Json d = {{"format", kImageDocFormat}, {"width", 6}, {"height", 1}, {"layers", Json::array({layer})}};
    auto parsed = parse_image_document(d, "t.image.json", p.dir);
    REQUIRE(parsed.ok());
    auto drawn = composite_image_document(*parsed, {p.dir});
    REQUIRE(drawn.ok());
    CHECK(measure_art(drawn->image).distinct <= 4);
    auto again = composite_image_document(*parsed, {p.dir});
    CHECK(again->image.rgba == drawn->image.rgba);
    // maxColors with a palette is a contradiction
    Json both = {{"kind", "pixels"},
                 {"source", "assets/art/six.png"},
                 {"adjustments", Json::array({op("quantize", {{"maxColors", 4}, {"palette", "pc16"}})})}};
    Json d2 = {{"format", kImageDocFormat}, {"width", 6}, {"height", 1}, {"layers", Json::array({both})}};
    CHECK_FALSE(parse_image_document(d2, "t.image.json", p.dir).ok());
}

TEST_CASE("palette files with CRLF line endings: .gpl and .hex are read from disk and used by image.export") {
    AssetsProject p;
    write_all(p.file("assets/crlf.gpl"),
              "GIMP Palette\r\nName: Win\r\n#\r\n255 0 0 red\r\n0 255 0 green\r\n0 0 255 blue\r\n");
    write_all(p.file("assets/crlf.hex"), "; win\r\nff0000\r\n00ff00\r\n0000ff\r\n");
    {
        ProjectRoot root(p.dir);
        for (const char* file : {"assets/crlf.gpl", "assets/crlf.hex"}) {
            CAPTURE(file);
            auto pal = read_palette(file);
            REQUIRE(pal.ok());
            REQUIRE(pal->colors.size() == 3);
            CHECK(pal->colors[0].r == 255);
            CHECK(pal->colors[2].b == 255);
        }
    }
    // a document without a palette of its own: the `palette` argument is a project file
    const std::string doc = "assets/art/f.image.json";
    Json layers = Json::array({{{"kind", "fill"}, {"color", "#00ff00"}, {"width", 2}, {"height", 2}}});
    p.ok("image.create", {{"path", doc}, {"width", 2}, {"height", 2}, {"layers", layers}});
    for (const char* file : {"assets/crlf.gpl", "assets/crlf.hex"}) {
        CAPTURE(file);
        const std::string out = std::string("assets/art/f-") + (file[12] == 'g' ? "gpl" : "hex") + ".png";
        const Json r = p.ok("image.export", {{"path", doc}, {"out", out}, {"indexed", true}, {"palette", file}});
        CHECK(r["indexed"]["colors"].get<int>() == 3);
        const Image back = read_png(p.file(out));
        CHECK(get(back, 0, 0) == Rgba{0, 255, 0, 255});
    }
}

TEST_CASE("image.export: a null palette with a dither is an error, not ignored") {
    AssetsProject p;
    const std::string doc = "assets/art/n.image.json";
    p.ok("image.create", {{"path", doc},
                          {"width", 2},
                          {"height", 2},
                          {"layers", Json::array({{{"kind", "fill"}, {"color", "#00ff00"}}})}});
    const CommandResult r = p.call(
        "image.export",
        {{"path", doc}, {"out", "assets/art/n.png"}, {"indexed", true}, {"palette", nullptr}, {"dither", "bayer4"}});
    REQUIRE_FALSE(r.ok);
    const std::string text = r.error.dump();
    INFO(text);
    CHECK(text.find("/dither") != std::string::npos);
    CHECK(text.find("null") != std::string::npos);
    CHECK(text.find("palette") != std::string::npos);
}
