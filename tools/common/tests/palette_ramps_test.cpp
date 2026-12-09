// image.palette.generate and the ramp maths (fa/tooling/palette_ramps.h): even lightness, the hue turning, the contrast and
// collision warnings, the saved file read back with the palette readers, bad arguments that teach.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <span>
#include <string>
#include <vector>

#include "asset_test_helpers.h"
#include "fa/core/palette.h"
#include "fa/tooling/palette_ramps.h"

using namespace fa;
using namespace fa::testing;

namespace {

double oklab_l(const RampColour& c) {
    const float rgb[3] = {c.r / 255.0f, c.g / 255.0f, c.b / 255.0f};
    return oklab_from_srgb(rgb)[0];
}

double hue_of(const RampColour& c) {
    const float rgb[3] = {c.r / 255.0f, c.g / 255.0f, c.b / 255.0f};
    const auto lab = oklab_from_srgb(rgb);
    double h = std::atan2(lab[2], lab[1]) * 180.0 / 3.14159265358979;
    return h < 0 ? h + 360.0 : h;
}

}  // namespace

TEST_CASE("generate_ramps: lightness rises evenly in every ramp") {
    RampSpec spec;
    spec.hues = {25, 140, 260};
    spec.steps = 6;
    auto ramps = generate_ramps(spec);
    REQUIRE(ramps.ok());
    REQUIRE(ramps->size() == 3);
    for (const Ramp& ramp : *ramps) {
        REQUIRE(ramp.colours.size() == 6);
        double previous = -1;
        for (const RampColour& c : ramp.colours) {
            const double l = oklab_l(c);
            CHECK(l > previous + 0.05);  // 0.72 / 5 = 0.144 per step, far above the byte rounding
            previous = l;
        }
        CHECK(oklab_l(ramp.colours.front()) == doctest::Approx(0.2).epsilon(0.05));
        CHECK(oklab_l(ramp.colours.back()) == doctest::Approx(0.92).epsilon(0.03));
    }
}

TEST_CASE("generate_ramps: hueShift turns the hue from the darkest to the lightest step") {
    RampSpec spec;
    spec.hues = {40};  // orange: yellow (90) is the warm side, so the lights turn toward it
    spec.steps = 5;
    spec.hueShift = 30;
    spec.satEnds = spec.satMiddle = 0.9;
    auto shifted = generate_ramps(spec);
    REQUIRE(shifted.ok());
    const double turn = hue_of((*shifted)[0].colours.back()) - hue_of((*shifted)[0].colours.front());
    CHECK(turn == doctest::Approx(30).epsilon(0.2));

    spec.hueShift = -30;
    auto back = generate_ramps(spec);
    REQUIRE(back.ok());
    CHECK(hue_of((*back)[0].colours.back()) < hue_of((*back)[0].colours.front()));

    spec.hueShift = 0;
    auto flat = generate_ramps(spec);
    REQUIRE(flat.ok());
    CHECK(std::abs(hue_of((*flat)[0].colours.back()) - hue_of((*flat)[0].colours.front())) < 8.0);
}

TEST_CASE("generate_ramps: out-of-range specs name the field") {
    RampSpec spec;
    spec.hues = {10};
    spec.steps = 1;
    auto r = generate_ramps(spec);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/steps") == 0);
    spec.steps = 4;
    spec.valueMin = 0.9;
    spec.valueMax = 0.2;
    CHECK(generate_ramps(spec).error().message.find("/value") == 0);
}

TEST_CASE("check_ramps: neighbouring steps too close and colours that collide") {
    RampSpec spec;
    spec.hues = {25};
    spec.steps = 16;
    spec.valueMin = 0.40;
    spec.valueMax = 0.55;  // 16 steps in 0.15 of lightness: they cannot all read apart
    auto ramps = generate_ramps(spec);
    REQUIRE(ramps.ok());
    const auto warnings = check_ramps(*ramps);
    bool low = false;
    for (const RampWarning& w : warnings)
        if (w.kind == "low_contrast") {
            low = true;
            CHECK(w.message.find("ramp 1 steps") == 0);
            CHECK(w.value < kRampMinContrast);
        }
    CHECK(low);

    // the same hue twice: every colour of the second ramp collides with the first
    RampSpec twin;
    twin.hues = {25, 25};
    twin.steps = 4;
    auto twins = generate_ramps(twin);
    REQUIRE(twins.ok());
    bool collision = false;
    for (const RampWarning& w : check_ramps(*twins))
        collision = collision || (w.kind == "collision" && w.ramp != w.otherRamp);
    CHECK(collision);

    // a sane palette is quiet, and not by a hair: every pair of colours is at least 1.1x the collision distance apart (the nearest
    // pair is the darkest shades of two ramps, 0.035 against 0.03; the colours are 8-bit, so no last float digit moves it).
    RampSpec good;
    good.hues = {25, 140, 260};
    good.steps = 5;
    auto goodRamps = generate_ramps(good);
    REQUIRE(goodRamps.ok());
    CHECK(check_ramps(*goodRamps).empty());
    double nearest = 1e9;
    std::vector<std::array<float, 3>> labs;
    for (const Ramp& ramp : *goodRamps)
        for (const RampColour& c : ramp.colours) {
            const float rgb[3] = {c.r / 255.0f, c.g / 255.0f, c.b / 255.0f};
            labs.push_back(oklab_from_srgb(rgb));
        }
    for (std::size_t i = 0; i < labs.size(); ++i)
        for (std::size_t j = i + 1; j < labs.size(); ++j) {
            const double dl = labs[i][0] - labs[j][0], da = labs[i][1] - labs[j][1], db = labs[i][2] - labs[j][2];
            nearest = std::min(nearest, std::sqrt(dl * dl + da * da + db * db));
        }
    CHECK(nearest > 1.1 * kRampMinDistance);
}

TEST_CASE("image.palette.generate: the saved file loads back, as hex and as gpl") {
    AssetsProject p;
    const Json r =
        p.ok("image.palette.generate", {{"hues", Json::array({25, 140, 260})}, {"steps", 5}, {"name", "forest"}});
    CHECK(r["count"].get<int>() == 15);
    CHECK(r["ramps"].size() == 3);
    CHECK(r["path"].get<std::string>() == "assets/palettes/forest.hex");
    CHECK(r["warnings"].empty());
    REQUIRE(p.exists("assets/palettes/forest.hex"));
    const std::string bytes = read_all(p.file("assets/palettes/forest.hex"));
    auto loaded = load_palette(
        std::span<const std::uint8_t>(reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size()), "forest.hex");
    REQUIRE(loaded.ok());
    REQUIRE(loaded->size() == 15);
    CHECK(loaded->colors[0].r == std::stoi(r["colors"][0].get<std::string>().substr(1, 2), nullptr, 16));
    // the project's own reader
    const Json again = p.ok("image.palette.import", {{"path", "assets/palettes/forest.hex"}});
    CHECK(again["colors"] == r["colors"]);

    const Json g = p.ok("image.palette.generate", {{"count", 2}, {"steps", 4}, {"out", "assets/palettes/two.gpl"}});
    CHECK(g["format"].get<std::string>() == "gpl");
    const Json gpl = p.ok("image.palette.import", {{"path", "assets/palettes/two.gpl"}});
    CHECK(gpl["colors"] == g["colors"]);
    CHECK(gpl["colors"].size() == 8);
}

TEST_CASE("image.palette.generate: bad arguments teach") {
    AssetsProject p;
    auto text = [&](const Json& args) {
        const auto r = p.call("image.palette.generate", args);
        CHECK_FALSE(r.ok);
        return r.error.dump();
    };
    CHECK(text({{"hues", Json::array({1, 2})}, {"count", 3}}).find("/count") != std::string::npos);
    CHECK(text({{"steps", 1}}).find("/steps") != std::string::npos);
    CHECK(text({{"steps", 17}}).find("/steps") != std::string::npos);
    CHECK(text({{"value", Json::object({{"min", 0.9}, {"max", 0.1}})}}).find("/value") != std::string::npos);
    CHECK(text({{"format", "hx"}}).find("hex") != std::string::npos);            // did you mean
    CHECK(text({{"hue", Json::array({1})}}).find("hues") != std::string::npos);  // unknown key, did you mean
    CHECK(text({{"out", "assets/a.hex"}, {"format", "gpl"}}).find("/format") != std::string::npos);
    CHECK(text({{"name", "a/b"}}).find("/name") != std::string::npos);
    CHECK(text({{"hues", Json::array({1, 2})}, {"count", 3.5}}).find("/count") !=
          std::string::npos);  // not a whole number
    CHECK(text({{"count", 3.5}}).find("/count") != std::string::npos);
    CHECK(text({{"count", 17}}).find("/count") != std::string::npos);
    CHECK(text({{"count", 0}}).find("/count") != std::string::npos);
    CHECK(text({{"name", "CON"}}).find("device name") != std::string::npos);
    CHECK(text({{"name", "com1"}}).find("/name") != std::string::npos);
    CHECK(text({{"name", "Lpt9"}}).find("/name") != std::string::npos);
    CHECK_FALSE(p.exists("assets/palettes/CON.hex"));
    CHECK(text({{"count", 1}, {"out", "assets/palettes/con.hex"}}).find("device name") != std::string::npos);
    CHECK(text({{"count", 1}, {"out", "assets/palettes/Aux.tail.gpl"}}).find("/out") != std::string::npos);
    CHECK(text({{"count", 1}, {"out", "assets/nul/forest.hex"}}).find("/out") != std::string::npos);
    CHECK(text({{"count", 1}, {"out", "assets/palettes/lpt3 .hex"}}).find("/out") != std::string::npos);
    CHECK_FALSE(p.exists("assets/palettes/con.hex"));
    CHECK_FALSE(p.exists("assets/palettes/ramps.hex"));  // nothing written by a refused call

    p.ok("image.palette.generate", {{"count", 2}});
    CHECK(text({{"count", 2}}).find("overwrite") != std::string::npos);
    p.ok("image.palette.generate", {{"count", 2}, {"overwrite", true}});
}

TEST_CASE("image.palette.generate: saturation as a number or {min, max} in either order, steps = 2, the gpl text, a "
          "device name with out") {
    AssetsProject p;
    // a single number is both ends; {min, max} given the wrong way round is read as min <= max
    const Json flat =
        p.ok("image.palette.generate", {{"count", 1}, {"steps", 3}, {"saturation", 0.6}, {"name", "flat"}});
    const Json swapped = p.ok(
        "image.palette.generate",
        {{"count", 1}, {"steps", 3}, {"saturation", Json::object({{"min", 0.9}, {"max", 0.3}})}, {"name", "swapped"}});
    const Json ordered = p.ok(
        "image.palette.generate",
        {{"count", 1}, {"steps", 3}, {"saturation", Json::object({{"min", 0.3}, {"max", 0.9}})}, {"name", "ordered"}});
    CHECK(swapped["colors"] == ordered["colors"]);
    CHECK(flat["colors"] != ordered["colors"]);

    // two shades per ramp is the least: a dark and a light one
    const Json two =
        p.ok("image.palette.generate", {{"hues", Json::array({25, 200})}, {"steps", 2}, {"name", "pairs"}});
    CHECK(two["count"].get<int>() == 4);
    CHECK(two["ramps"][0]["lightness"][0].get<double>() < two["ramps"][0]["lightness"][1].get<double>());

    // the .gpl text: header, columns = steps, one named line per colour
    p.ok("image.palette.generate", {{"count", 2}, {"steps", 3}, {"name", "My Set"}, {"format", "gpl"}});
    REQUIRE(p.exists("assets/palettes/My_Set.gpl"));
    const std::string gpl = read_all(p.file("assets/palettes/My_Set.gpl"));
    CHECK(gpl.rfind("GIMP Palette\nName: My Set\nColumns: 3\n#\n", 0) == 0);
    CHECK(gpl.find("ramp2_3\n") != std::string::npos);

    // a device name is only a problem as the file name: with `out` it is a title
    const Json titled =
        p.ok("image.palette.generate", {{"count", 1}, {"name", "con"}, {"out", "assets/palettes/titled.hex"}});
    CHECK(titled["path"].get<std::string>() == "assets/palettes/titled.hex");
}

TEST_CASE("image.palette.generate: at most 50 warnings are listed and the rest are counted") {
    AssetsProject p;
    // 16 identical hues: every colour collides with 15 others
    Json hues = Json::array();
    for (int i = 0; i < 16; ++i) hues.push_back(25);
    const Json r = p.ok("image.palette.generate", {{"hues", hues}, {"steps", 4}, {"name", "same"}});
    REQUIRE(r["warnings"].is_array());
    CHECK(r["warnings"].size() == 51);  // 50 listed + the line that counts the rest
    CHECK(r["warningDetails"].size() == 50);
    CHECK(r["warnings"][50].get<std::string>().find("more warnings are not listed") != std::string::npos);
}
