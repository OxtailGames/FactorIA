// UiMeter (a bar with a trailing segment) and NumberCounter (a Text that counts), advanced by UiSystem::update (meter.cpp).
#include <doctest.h>

#include <cmath>

#include "fa/core/number_format.h"
#include "fa/scene/serialize.h"
#include "fa/ui/ui.h"

using namespace fa;

#include "ui_fixture.h"

namespace {
using fa_ui_test::Ui;

struct MeterCase {
    Ui t;
    Entity e;
    UiMeter* m;
    MeterCase() {
        e = t.w.create("m", "m");
        m = &t.w.add<UiMeter>(e);
        m->trailDelay = 0.25f;  // 16 frames of 1/64 s
        m->trailSpeed = 1.0f;
        t.frame();  // the first update: the first value shows at once
    }
    UiMeter& meter() { return *t.w.get<UiMeter>(e); }
};
}  // namespace

TEST_CASE("ui meter: the first value shows without animation") {
    MeterCase c;
    CHECK(c.meter().shownFill == 1.0f);
    CHECK(c.meter().shownOther == 1.0f);
}

TEST_CASE("ui meter: a drop snaps the fill and leaves a trail that waits, then shrinks") {
    MeterCase c;
    c.meter().value = 0.4f;
    c.t.frame();
    CHECK(c.meter().shownFill == doctest::Approx(0.4f));
    CHECK(c.meter().shownOther == doctest::Approx(1.0f));
    CHECK_FALSE(c.meter().shownGaining);
    c.t.frame(8);  // still inside the delay
    CHECK(c.meter().shownOther == doctest::Approx(1.0f));
    c.t.frame(16);  // the delay is over, 8 frames of shrinking at 1 / s = 0.125
    CHECK(c.meter().shownOther < 1.0f);
    CHECK(c.meter().shownOther > 0.4f);
    c.t.frame(80);
    CHECK(c.meter().shownOther == doctest::Approx(0.4f));
    CHECK(c.meter().shownFill == doctest::Approx(0.4f));
}

TEST_CASE("ui meter: a rise shows the gain at once and the fill catches up after the delay") {
    MeterCase c;
    c.meter().value = 0.2f;
    c.t.frame(1);
    c.t.frame(100);  // settled at 0.2
    CHECK(c.meter().shownOther == doctest::Approx(0.2f));
    c.meter().value = 0.8f;
    c.t.frame();
    CHECK(c.meter().shownGaining);
    CHECK(c.meter().shownFill == doctest::Approx(0.2f));
    CHECK(c.meter().shownOther == doctest::Approx(0.8f));
    c.t.frame(16 + 12);
    CHECK(c.meter().shownFill > 0.2f);
    CHECK(c.meter().shownFill < 0.8f);
    c.t.frame(100);
    CHECK(c.meter().shownFill == doctest::Approx(0.8f));
    CHECK_FALSE(c.meter().shownGaining);
}

TEST_CASE("ui meter: min and max map the value; a bad range draws an empty bar") {
    MeterCase c;
    c.meter().min = 10;
    c.meter().max = 30;
    c.meter().value = 20;
    c.t.frame();  // a drop from 1: the fill is at 0.5
    CHECK(c.meter().shownFill == doctest::Approx(0.5f));
    c.meter().max = 5;  // not above min
    c.t.frame();
    CHECK(c.meter().shownFill == 0.0f);
}

TEST_CASE("ui meter: trailSpeed 0 ends the segment right after the delay") {
    MeterCase c;
    c.meter().trailSpeed = 0.0f;
    c.meter().value = 0.5f;
    c.t.frame(8);
    CHECK(c.meter().shownOther == doctest::Approx(1.0f));
    c.t.frame(12);
    CHECK(c.meter().shownOther == doctest::Approx(0.5f));
}

TEST_CASE("ui meter: reduce motion shows the change for the delay and then ends it at once") {
    MeterCase c;
    c.t.w.feel().reduceMotionSetting = true;
    c.meter().value = 0.4f;
    c.t.frame(8);
    CHECK(c.meter().shownOther == doctest::Approx(1.0f));  // shown, not sliding
    c.t.frame(10);
    CHECK(c.meter().shownOther == doctest::Approx(0.4f));  // jumped, never in between
    c.t.frame(1);
    CHECK(c.meter().shownOther == doctest::Approx(0.4f));
}

TEST_CASE("ui meter: the same dt sequence gives the same state") {
    float a[2] = {}, b[2] = {};
    for (float* out : {a, b}) {
        MeterCase c;
        c.meter().value = 0.3f;
        c.t.frame(23);
        c.meter().value = 0.9f;
        c.t.frame(7);
        c.meter().value = 0.1f;
        c.t.frame(31);
        out[0] = c.meter().shownFill;
        out[1] = c.meter().shownOther;
    }
    CHECK(a[0] == b[0]);
    CHECK(a[1] == b[1]);
}

TEST_CASE("ui meter: a scene saved in the middle of the animation holds the authored values") {
    MeterCase c;
    c.meter().value = 0.4f;
    c.t.frame(3);
    REQUIRE(c.meter().shownOther > 0.9f);
    const Json j = component_to_json(c.t.w, c.e, World::type_of<UiMeter>(), false, false);
    CHECK(j.contains("value"));
    CHECK_FALSE(j.contains("shownFill"));
    CHECK_FALSE(j.contains("shownOther"));
    CHECK_FALSE(j.contains("shownStarted"));
}

TEST_CASE("ui meter: the layout is not touched and the meter is a widget") {
    MeterCase c;
    c.meter().pivot = {0, 1};
    CHECK(ui_kind(c.t.w, c.e) == UiKind::Meter);
    const Rect before = c.t.rect(c.e);
    c.meter().value = 0.2f;
    c.t.frame(30);
    const Rect after = c.t.rect(c.e);
    CHECK(before.w == after.w);
    CHECK(before.h == after.h);
}

namespace {
struct CounterCase {
    Ui t;
    Entity e;
    CounterCase() {
        e = t.w.create("n", "n");
        t.w.add<Text>(e);
        t.w.add<NumberCounter>(e);
    }
    NumberCounter& nc() { return *t.w.get<NumberCounter>(e); }
    const std::string& text() { return t.w.get<Text>(e)->text; }
};
}  // namespace

TEST_CASE("ui counter: the first value is written at once, a new one counts and ends exactly on the target") {
    CounterCase c;
    c.nc().value = 100;
    c.nc().duration = 1.0f;
    c.nc().easing = "linear";
    c.t.frame();
    CHECK(c.text() == "100");
    c.nc().value = 200;
    c.t.frame(32);  // half a second
    const double mid = std::stod(c.text());
    CHECK(mid > 140.0);
    CHECK(mid < 160.0);
    c.t.frame(40);
    CHECK(c.text() == "200");
    CHECK(c.nc().shown == 200.0);
    CHECK_FALSE(c.nc().counting);
}

TEST_CASE("ui counter: a new target in the middle of a count restarts from the number shown") {
    CounterCase c;
    c.nc().duration = 1.0f;
    c.nc().easing = "linear";
    c.nc().value = 0;
    c.t.frame();
    c.nc().value = 100;
    c.t.frame(32);
    const double mid = c.nc().shown;
    c.nc().value = 0;
    c.t.frame();
    CHECK(c.nc().from == doctest::Approx(mid).epsilon(0.2));
    c.t.frame(70);
    CHECK(c.text() == "0");
}

TEST_CASE("ui counter: decimals, prefix, suffix, separator and negative numbers") {
    CounterCase c;
    c.nc().prefix = "$";
    c.nc().suffix = " pts";
    c.nc().duration = 0.0f;
    c.nc().decimals = 2;
    c.nc().value = 1234567.5f;  // exact in a float
    c.t.frame();
    CHECK(c.text() == "$1234567.50 pts");
    c.nc().thousandsSeparator = true;
    c.t.frame();
    CHECK(c.text() == "$1,234,567.50 pts");
    c.t.w.set_language("es");
    c.t.frame();
    CHECK(c.text() == "$1.234.567,50 pts");
    c.t.w.set_language("");
    c.nc().value = -42.5;
    c.nc().decimals = 1;
    c.t.frame();
    CHECK(c.text() == "$-42.5 pts");
    c.nc().value = -0.001f;  // rounds to zero: no minus sign
    c.nc().decimals = 1;
    c.t.frame();
    CHECK(c.text() == "$0.0 pts");
}

TEST_CASE("ui counter: negative numbers keep their sign in every language and ties round like format_number") {
    CounterCase c;
    c.nc().duration = 0.0f;
    c.nc().thousandsSeparator = true;
    for (const char* lang : {"ar", "fa", "es", "en"}) {
        c.t.w.set_language(lang);
        c.nc().value = -5.0f;
        c.t.frame();
        CAPTURE(lang);
        CHECK(c.text() == format_number(-5.0, 0, lang));
        CHECK(c.text().rfind("-", 0) == 0);  // the minus is there, whichever digits follow
    }
    c.t.w.set_language("");
    for (const bool grouped : {false, true}) {
        c.nc().thousandsSeparator = grouped;
        c.nc().decimals = 2;
        c.nc().value = 0.125f;  // exact in a float: a tie
        c.t.frame();
        CHECK(c.text() == "0.13");
        c.nc().value = -0.125f;
        c.t.frame();
        CHECK(c.text() == "-0.13");
        c.nc().decimals = 0;
        c.nc().value = 2.5f;
        c.t.frame();
        CHECK(c.text() == "3");
    }
}

TEST_CASE("ui meter and counter: an inactive entity does not update") {
    MeterCase c;
    c.meter().value = 0.4f;
    c.t.w.set_active(c.e, false);
    c.t.frame(20);
    CHECK(c.meter().shownFill == doctest::Approx(1.0f));  // untouched
    c.t.w.set_active(c.e, true);
    c.t.frame();
    CHECK(c.meter().shownFill == doctest::Approx(0.4f));
    CounterCase n;
    n.nc().value = 7;
    n.t.frame();
    n.t.w.set_active(n.e, false);
    n.nc().value = 70;
    n.t.frame(20);
    CHECK(n.text() == "7");
}

TEST_CASE("ui meter and counter: settle_motion finishes the trail and the count") {
    MeterCase c;
    Entity n = c.t.w.create("n", "n");
    c.t.w.add<Text>(n);
    NumberCounter& nc = c.t.w.add<NumberCounter>(n);
    nc.duration = 5.0f;
    c.t.frame();  // first update: shows 0
    nc.value = 100;
    c.meter().value = 0.2f;
    c.t.frame();
    CHECK(c.meter().shownOther > 0.2f);
    CHECK(c.t.w.get<Text>(n)->text != "100");
    c.t.ui.settle_motion(c.t.w);
    CHECK(c.meter().shownOther == doctest::Approx(0.2f));
    CHECK(c.meter().shownFill == doctest::Approx(0.2f));
    CHECK(c.t.w.get<Text>(n)->text == "100");
}

TEST_CASE("ui counter: reduce motion and a zero duration jump to the target") {
    CounterCase c;
    c.nc().value = 5;
    c.t.frame();
    c.t.w.feel().reduceMotionSetting = true;
    c.nc().value = 50;
    c.t.frame();
    CHECK(c.text() == "50");
    c.t.w.feel().reduceMotionSetting = false;
    c.nc().duration = 0.0f;
    c.nc().value = 70;
    c.t.frame();
    CHECK(c.text() == "70");
}

TEST_CASE("ui counter: it works on a world-space Text and the same dt gives the same text") {
    std::string a, b;
    for (std::string* out : {&a, &b}) {
        CounterCase c;
        c.t.w.get<Text>(c.e)->space = RenderSpace::World;
        c.nc().duration = 0.5f;
        c.nc().value = 10;
        c.t.frame();
        c.nc().value = 1000;
        c.t.frame(13);
        *out = c.text();
    }
    CHECK(a == b);
    CHECK(a != "10");
    CHECK(a != "1000");
}

TEST_CASE("ui counter: a scene saved in the middle of a count holds the final formatted text") {
    CounterCase c;
    c.nc().prefix = "$";
    c.nc().value = 0;
    c.t.frame();
    c.nc().value = 900;
    c.nc().duration = 2.0f;
    c.t.frame(10);
    REQUIRE(c.nc().counting);
    REQUIRE(c.text() != "$900");
    const Json text = component_to_json(c.t.w, c.e, World::type_of<Text>(), true, false);
    CHECK(text["text"] == "$900");
    const Json nc = component_to_json(c.t.w, c.e, World::type_of<NumberCounter>(), false, false);
    CHECK(nc["value"] == 900.0);
    CHECK_FALSE(nc.contains("shown"));
    CHECK_FALSE(nc.contains("finalText"));
}
