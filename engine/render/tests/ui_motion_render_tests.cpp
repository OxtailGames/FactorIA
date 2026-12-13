// A hold transition that does not play (reduce motion) leaves the instant look of the state (docs/UI.md, "Motion").
#include "test_util.h"

using namespace fa;
using namespace fa::test;

TEST_CASE("ui motion: a disabled button with a scale transition is drawn at half alpha under reduce motion") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const auto render = [&](bool reduce, bool motion) {
        World w;
        w.add<Camera>(make(w, "cam")).clearColor = Color::black();
        w.feel().reduceMotionSetting = reduce;
        const Entity b = make(w, "b", {20, 20, 0});
        Button& btn = w.add<Button>(b);
        btn.size = {100, 40};
        btn.interactable = false;
        if (motion) w.add<UiMotion>(b).disabled = UiMotionPreset::Scale;
        const Image img = g.render(w);
        float sum = 0.0f;  // the whole picture: where the anchor puts the button does not matter
        for (int y = 0; y < img.height; y += 2)
            for (int x = 0; x < img.width; x += 2) sum += img.pixel(x, y).r + img.pixel(x, y).g + img.pixel(x, y).b;
        return sum;
    };
    const float plain = render(false, false);
    CHECK(plain > 0.01f);
    CHECK(render(true, true) == doctest::Approx(plain).epsilon(0.01));  // reduced: the instant look stays
    CHECK(render(false, true) > plain * 1.3f);                          // played: the transition replaces it
}

// A UiMeter draws its trail segment in trailColor, next to the fill (the fractions are the ones fa_ui animates).
TEST_CASE("ui meter: the trail segment is drawn in trailColor") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const auto render = [&](bool trail) {
        World w;
        w.add<Camera>(make(w, "cam")).clearColor = Color::black();
        const Entity m = make(w, "m", {120, 60, 0});  // pivot in the centre: the 200 x 40 bar is inside the picture
        UiMeter& meter = w.add<UiMeter>(m);
        meter.size = {200, 40};
        meter.color = {0, 0, 0, 1};
        meter.fillColor = {0, 1, 0, 1};
        meter.trailColor = {1, 0, 0, 1};
        meter.shownStarted = true;
        meter.shownFill = 0.3f;
        meter.shownOther = trail ? 0.9f : 0.3f;
        const Image img = g.render(w);
        float red = 0.0f, green = 0.0f;
        for (int y = 0; y < img.height; y += 2)
            for (int x = 0; x < img.width; x += 2) {
                red += img.pixel(x, y).r;
                green += img.pixel(x, y).g;
            }
        return std::pair<float, float>{red, green};
    };
    const auto without = render(false), with = render(true);
    CHECK(without.second > 1.0f);               // the fill is drawn
    CHECK(without.first < 1.0f);                // no red without a trail
    CHECK(with.first > without.second * 1.5f);  // the trail is twice the fill (0.6 against 0.3 of the bar)
    CHECK(with.second == doctest::Approx(without.second).epsilon(0.02));  // the fill is the same size
}

namespace {
struct GreenSpread {
    float sum = 0.0f, cx = 0.0f, cy = 0.0f, blue = 0.0f;  // green weight, its centre, blue weight (the ticks)
};
// Renders a 200 x 40 meter whose fill is 0.3 of the bar and reports where the green is.
GreenSpread meter_spread(Gfx& g, UiMeterDirection dir, const char* language, bool mirror, int segments) {
    World w;
    if (language && *language) {
        w.set_language(language);
        w.set_rtl(true);
        w.set_ui_mirror_rtl(true);
    }
    w.add<Camera>(make(w, "cam")).clearColor = Color::black();
    const Entity m = make(w, "m", {120, 90, 0});
    UiMeter& meter = w.add<UiMeter>(m);
    meter.size = {200, 40};
    meter.color = {0, 0, 0, 1};
    meter.fillColor = {0, 1, 0, 1};
    meter.segmentColor = {0, 0, 1, 1};
    meter.direction = dir;
    meter.mirror = mirror;
    meter.segments = segments;
    meter.shownStarted = true;
    meter.shownFill = meter.shownOther = 0.3f;
    const Image img = g.render(w);
    GreenSpread s;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const float gr = img.pixel(x, y).g, bl = img.pixel(x, y).b;
            s.sum += gr;
            s.cx += gr * float(x);
            s.cy += gr * float(y);
            s.blue += bl;
        }
    if (s.sum > 0.0f) {
        s.cx /= s.sum;
        s.cy /= s.sum;
    }
    return s;
}
}  // namespace

TEST_CASE(
    "ui meter: the fill starts from the side `direction` names, and a right-to-left language (Hebrew) mirrors it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const GreenSpread ltr = meter_spread(g, UiMeterDirection::LeftToRight, "", true, 0);
    const GreenSpread rtl = meter_spread(g, UiMeterDirection::RightToLeft, "", true, 0);
    const GreenSpread up = meter_spread(g, UiMeterDirection::BottomToTop, "", true, 0);
    const GreenSpread down = meter_spread(g, UiMeterDirection::TopToBottom, "", true, 0);
    REQUIRE(ltr.sum > 1.0f);
    CHECK(ltr.sum == doctest::Approx(rtl.sum).epsilon(0.02));
    CHECK(ltr.cx < rtl.cx - 40.0f);  // the same fill on the left, then on the right
    CHECK(ltr.cy == doctest::Approx(rtl.cy).epsilon(0.02));
    // A vertical bar fills 0.3 of its height: the fill hugs the bottom (bottomToTop) or the top (topToBottom).
    REQUIRE(up.sum > 1.0f);
    CHECK(up.cy > down.cy + 4.0f);
    // A right-to-left language mirrors the horizontal directions; `mirror: false` keeps them.
    const GreenSpread heMirrored = meter_spread(g, UiMeterDirection::LeftToRight, "he", true, 0);
    const GreenSpread hePlain = meter_spread(g, UiMeterDirection::LeftToRight, "he", false, 0);
    CHECK(heMirrored.cx > ltr.cx + 40.0f);
    CHECK(hePlain.cx == doctest::Approx(ltr.cx).epsilon(0.02));
}

TEST_CASE("ui meter: segments draw tick marks in segmentColor") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const GreenSpread none = meter_spread(g, UiMeterDirection::LeftToRight, "", true, 0);
    const GreenSpread four = meter_spread(g, UiMeterDirection::LeftToRight, "", true, 4);
    CHECK(none.blue < 1.0f);
    CHECK(four.blue > 10.0f);
}
