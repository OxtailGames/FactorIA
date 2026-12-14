// Floating text (fa/scene/feel.h, feel_floating_text): the pooled labels are plain Text entities, so labels of one font share a draw batch.
#include "test_util.h"

#include "fa/scene/feel.h"

using namespace fa;
using namespace fa::test;

TEST_CASE("floating text: eight labels of one font draw in the same draw calls as one") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto draw_calls = [&](int labels, RenderSpace space) {
        World w;
        ensure_builtin_components();
        w.add<Camera>(make(w, "cam")).clearColor = Color::black();
        for (int i = 0; i < labels; ++i) {
            FloatingTextOptions o;
            o.text = std::to_string(100 + i);
            o.at = {float(i * 20 - 70), 0, 0};
            if (space == RenderSpace::Screen) o.at = {float(20 + i * 24), 40, 0};
            o.space = space == RenderSpace::Screen ? "screen" : "world";
            o.preset = i % 2 ? "arc" : "rise";
            REQUIRE(feel_floating_text(w, o).ok());
        }
        feel_update(w, 0.0, 0.0);
        feel_update(w, 0.2, 0.2);
        const Image img = g.render(w);
        (void)img;
        return g.renderer.stats().drawCalls;
    };
    for (RenderSpace space : {RenderSpace::World, RenderSpace::Screen}) {
        const int one = draw_calls(1, space);
        const int eight = draw_calls(8, space);
        CAPTURE(int(space));
        CHECK(one > 0);
        CHECK(eight == one);
    }
}
