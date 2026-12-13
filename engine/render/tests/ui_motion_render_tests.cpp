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
    CHECK(render(true, true) == doctest::Approx(plain).epsilon(0.01));   // reduced: the instant look stays
    CHECK(render(false, true) > plain * 1.3f);                          // played: the transition replaces it
}
