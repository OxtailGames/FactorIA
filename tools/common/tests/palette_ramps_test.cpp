// image.palette.generate and the ramp maths (fa/tooling/palette_ramps.h): even lightness, the hue turning, the contrast and
// collision warnings, the saved file read back with the palette readers, bad arguments that teach.
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <span>
#include <string>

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
    for (const RampWarning& w : check_ramps(*twins)) collision = collision || (w.kind == "collision" && w.ramp != w.otherRamp);
    CHECK(collision);

    // a sane palette is quiet
    RampSpec good;
    good.hues = {25, 140, 260};
    good.steps = 5;
    CHECK(check_ramps(*generate_ramps(good)).empty());
}

TEST_CASE("image.palette.generate: the saved file loads back, as hex and as gpl") {
    AssetsProject p;
    const Json r = p.ok("image.palette.generate", {{"hues", Json::array({25, 140, 260})}, {"steps", 5}, {"name", "forest"}});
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
    CHECK(text({{"format", "hx"}}).find("hex") != std::string::npos);  // did you mean
    CHECK(text({{"hue", Json::array({1})}}).find("hues") != std::string::npos);  // unknown key, did you mean
    CHECK(text({{"out", "assets/a.hex"}, {"format", "gpl"}}).find("/format") != std::string::npos);
    CHECK(text({{"name", "a/b"}}).find("/name") != std::string::npos);
    CHECK_FALSE(p.exists("assets/palettes/ramps.hex"));  // nothing written by a refused call

    p.ok("image.palette.generate", {{"count", 2}});
    CHECK(text({{"count", 2}}).find("overwrite") != std::string::npos);
    p.ok("image.palette.generate", {{"count", 2}, {"overwrite", true}});
}
