// Draw on demand: what makes a build and a draw necessary, the wake-up, animations and the blink of the caret.
#include <string>

#include "input_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

// The loop of a host: what a tick asks for is done.
struct Loop {
    Window w;
    std::function<void(Ui&)> declare;
    double time = 0.0;
    int builds = 0, draws = 0;

    FrameNeed tick(double seconds = 1.0 / 60.0) {
        time += seconds;
        const FrameNeed need = w.ui.next_frame(time, {w.width, w.height, w.scale});
        if (need.build) {
            w.build(declare);
            ++builds;
        }
        if (need.draw) ++draws;
        return need;
    }

    void settle() {
        for (int i = 0; i < 10; ++i) tick();
        builds = draws = 0;
    }
};

}  // namespace

TEST_CASE("toolui frame: an idle interface builds and draws nothing") {
    Loop loop;
    loop.declare = [](Ui& ui) {
        ui.column("panel");
        ui.leaf("save", button());
        ui.leaf("name", field());
        ui.close();
    };
    CHECK(loop.tick().build);  // the first one
    loop.settle();
    FrameNeed need;
    for (int i = 0; i < 200; ++i) need = loop.tick();
    CHECK(loop.builds == 0);
    CHECK(loop.draws == 0);
    CHECK_FALSE(need.build);
    CHECK_FALSE(need.draw);
    CHECK_FALSE(need.work);
    CHECK_FALSE(need.animate);
    CHECK(need.wakeIn < 0);

    // The pointer moving over what it was already over is nothing either.
    loop.w.ui.feed(InputEvent::move(10, 10, loop.time));
    CHECK(loop.tick().build);  // a new hover
    loop.settle();
    for (int i = 0; i < 200; ++i) {
        loop.w.ui.feed(InputEvent::move(10.0f + float(i % 5), 10, loop.time));
        loop.tick();
    }
    CHECK(loop.builds == 0);
    CHECK(loop.draws == 0);
}

TEST_CASE("toolui frame: what changes asks for a build") {
    Loop loop;
    loop.declare = [](Ui& ui) { ui.leaf("save", button()); };
    loop.tick();
    loop.settle();

    int woken = 0;
    loop.w.ui.set_wake([&] { ++woken; });
    loop.w.ui.invalidate();
    CHECK(woken == 1);
    const FrameNeed changed = loop.tick();
    CHECK(changed.build);
    CHECK(changed.work);
    CHECK_FALSE(loop.tick().build);

    loop.w.width = 900;
    CHECK(loop.tick().build);
    CHECK_FALSE(loop.tick().build);
    loop.w.scale = 2.0f;
    CHECK(loop.tick().build);
    REQUIRE(loop.w.strings.set_language("es"));
    CHECK(loop.tick().build);
    CHECK_FALSE(loop.tick().build);

    // A click: a build that reads it and one more that shows what it changed.
    loop.settle();
    click(loop.w, "save", loop.time);
    CHECK(loop.tick().build);
    CHECK(loop.tick().build);
    CHECK_FALSE(loop.tick().build);
}

TEST_CASE("toolui frame: the build can ask to be woken later") {
    Loop loop;
    bool waiting = true;
    loop.declare = [&](Ui& ui) {
        ui.leaf("save", button());
        if (waiting) ui.wake_in(0.5);
    };
    loop.tick();
    loop.builds = 0;
    const FrameNeed need = loop.tick(0.1);
    CHECK_FALSE(need.build);
    CHECK(need.wakeIn == doctest::Approx(0.4));
    waiting = false;
    CHECK(loop.tick(0.41).build);
    CHECK_FALSE(loop.tick(5.0).build);
}

TEST_CASE("toolui frame: a tooltip waits for the pointer to rest") {
    Loop loop;
    bool tip = false;
    loop.declare = [&](Ui& ui) {
        const Response r = ui.response(ui.child_id("save"));
        ui.leaf("save", button());
        tip = r.hovered && r.hoveredFor >= 0.5;
        if (r.hovered && !tip) ui.wake_in(0.5 - r.hoveredFor);
    };
    loop.tick();
    loop.w.ui.feed(InputEvent::move(10, 10, loop.time));
    FrameNeed need;
    for (int i = 0; i < 3; ++i) need = loop.tick();
    CHECK_FALSE(tip);
    CHECK(need.wakeIn > 0.4);
    loop.tick(need.wakeIn + 0.001);
    CHECK(tip);
}

TEST_CASE("toolui frame: animations run for a moment and stop; reduced motion has none") {
    Loop loop;
    float target = 0.0f, value = -1.0f;
    loop.declare = [&](Ui& ui) { value = ui.animate("test/panel", target, 0.2); };
    loop.tick();
    CHECK(value == 0.0f);  // nothing moves when it appears
    loop.settle();
    target = 1.0f;
    loop.w.ui.invalidate();
    FrameNeed need = loop.tick();
    CHECK(value == 0.0f);
    CHECK(need.work);
    need = loop.tick(0.1);
    CHECK(need.build);
    CHECK_FALSE(need.work);  // an animation alone keeps the hidden-window limit
    CHECK(need.animate);
    CHECK(need.wakeIn == 0.0);
    CHECK(value > 0.5f);
    CHECK(value < 1.0f);
    for (int i = 0; i < 20; ++i) need = loop.tick(0.05);
    CHECK(value == 1.0f);
    CHECK_FALSE(need.animate);
    CHECK_FALSE(need.build);

    InputSettings settings;
    settings.reduceMotion = true;
    loop.w.ui.set_input_settings(settings);
    target = 0.0f;
    loop.w.ui.invalidate();
    need = loop.tick();
    CHECK(value == 0.0f);
    CHECK_FALSE(loop.tick().animate);
}

TEST_CASE("toolui frame: the caret blinks by the timer, draws only, and rests after a while") {
    Loop loop;
    loop.declare = [](Ui& ui) { ui.leaf("name", field()); };
    loop.tick();
    click(loop.w, "name", loop.time);
    loop.settle();
    CHECK(loop.w.ui.text_input().wanted);
    CHECK(loop.w.ui.caret_visible());
    FrameNeed need = loop.tick();
    CHECK(need.wakeIn > 0.0);
    CHECK(need.wakeIn <= 0.53);
    loop.draws = 0;
    // Five seconds in frames of 10 ms: a draw per change of the caret, no build.
    for (int i = 0; i < 500; ++i) CHECK_FALSE(loop.tick(0.01).work);
    CHECK(loop.builds == 0);
    CHECK(loop.draws >= 8);
    CHECK(loop.draws <= 10);
    // Much later it stays on and nothing is drawn.
    for (int i = 0; i < 100; ++i) loop.tick(0.1);
    loop.draws = 0;
    for (int i = 0; i < 200; ++i) need = loop.tick(0.1);
    CHECK(loop.draws == 0);
    CHECK(need.wakeIn < 0);
    CHECK(loop.w.ui.caret_visible());

    // Without the window's focus there is no caret to blink.
    loop.w.ui.feed(InputEvent::window_focus(false, loop.time));
    loop.settle();
    CHECK_FALSE(loop.w.ui.text_input().wanted);
    CHECK(loop.tick().wakeIn < 0);
}

TEST_CASE("toolui frame: a live view is drawn every frame without a build") {
    Loop loop;
    loop.declare = [](Ui& ui) {
        NodeDesc d = box(100, 100);
        d.input.live = d.input.foreign = true;
        ui.leaf("game", d);
    };
    loop.tick();
    loop.settle();
    for (int i = 0; i < 30; ++i) {
        const FrameNeed need = loop.tick();
        CHECK(need.animate);
        CHECK_FALSE(need.work);
    }
    CHECK(loop.draws == 30);
    CHECK(loop.builds == 0);
}
