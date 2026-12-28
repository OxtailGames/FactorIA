// The number field, the slider and the vector field: dragging as one step, typing with arithmetic, keys, limits, mixed
// values, the link, data and the registry, and what a still one costs.
#include <doctest.h>

#include <cmath>
#include <string>

#include "fa/toolui/number_text.h"
#include "widgets_test_support.h"

using namespace fa::toolui;
using fa::Json;
using fa::Vec2;
using toolui_test::check_same_as_data;
using toolui_test::edits;
using toolui_test::middle;
using toolui_test::Stage;

namespace {

struct Number {
    double value = 0.0;
    NumberFieldProps props;
    NumberFieldResult result;
    int commits = 0, cancels = 0;

    Number() { props.name = literal_text("Width"); }
    void declare(Ui& ui, const char* key) {
        props.value = value;
        result = number_field(ui, key, props);
        value = result.value;
        if (result.changed && !result.cancelled) props.mixed = false;
        commits += result.committed ? 1 : 0;
        cancels += result.cancelled ? 1 : 0;
    }
};

struct Slide {
    double value = 0.0;
    SliderProps props;
    NumberFieldResult result;
    int commits = 0, cancels = 0;

    Slide() {
        props.name = literal_text("Volume");
        props.max = 100.0;
    }
    void declare(Ui& ui, const char* key) {
        props.value = value;
        result = slider(ui, key, props);
        value = result.value;
        if (result.changed && !result.cancelled) props.mixed = false;
        commits += result.committed ? 1 : 0;
        cancels += result.cancelled ? 1 : 0;
    }
};

struct Triple {
    VectorFieldProps props;
    VectorFieldResult result;
    int commits = 0;

    Triple() {
        props.name = literal_text("Scale");
        props.values = {1.0, 2.0, 4.0, 0.0};
        props.layout.width = 300.0f;
    }
    void declare(Ui& ui, const char* key) {
        result = vector_field(ui, key, props);
        props.values = result.values;
        props.linked = result.linked;
        if (result.changed && !result.cancelled) props.mixed = std::uint8_t(props.mixed & ~result.edited);
        commits += result.committed ? 1 : 0;
    }
};

// A press on the middle of "test/<id>" and a movement of `by` pixels sideways, in two halves, then the release.
void drag_by(Stage& s, const std::string& id, float by, std::uint8_t modifiers = 0, bool release = true) {
    const Vec2 from = middle(s, id);
    s.ui.feed(InputEvent::move(from.x, from.y));
    s.ui.feed(InputEvent::down(from.x, from.y));
    s.frame();
    s.ui.feed(InputEvent::move(from.x + by * 0.5f, from.y, 0.0, modifiers));
    s.frame();
    s.ui.feed(InputEvent::move(from.x + by, from.y, 0.0, modifiers));
    s.frame();
    if (release) {
        s.ui.feed(InputEvent::up(from.x + by, from.y));
        s.frame();
    }
}

// The pixel of the track of "test/<id>" where `fraction` of the way is.
Vec2 along(Stage& s, const std::string& id, double fraction) {
    const fa::Rect r = s.at(id + "/track").rect;
    const float knob = s.theme.size(Size::Box) * s.scale;
    return {r.x + knob * 0.5f + float(fraction) * (r.w - knob), r.y + r.h * 0.5f};
}

void click_at(Stage& s, Vec2 at, double time = 0.0) {
    s.ui.feed(InputEvent::move(at.x, at.y, time));
    s.ui.feed(InputEvent::down(at.x, at.y, time));
    s.ui.feed(InputEvent::up(at.x, at.y, time));
    s.frame();
}

}  // namespace

TEST_CASE("toolui numbers: how a number is written and read") {
    CHECK(format_number(3.0, 3) == "3");
    CHECK(format_number(12.3456, 2) == "12.35");
    CHECK(format_number(-0.0001, 2) == "0");
    CHECK(format_number(0.1 + 0.2, 9) == "0.3");
    CHECK(format_number(std::nan(""), 3).empty());
    CHECK(format_number(0.00005, 9) == "0.00005");
    CHECK(format_number(-0.000000125, 9) == "-0.000000125");
    CHECK(format_number(1.5e22, 3) == "15000000000000000000000");
    CHECK(format_number(1.0e16, 3) == "10000000000000000");
    CHECK(evaluate_number("12*3") == 36.0);
    CHECK(evaluate_number(" 1 + 2 * (3 - 1) / 4 ") == 2.0);
    CHECK(evaluate_number("-.5") == -0.5);
    CHECK(evaluate_number("007.50") == 7.5);
    CHECK(evaluate_number("2e3") == 2000.0);
    CHECK(evaluate_number("--2") == 2.0);
    for (const char* bad : {"", "1/0", "1,5", "2x", "(1", "1)", "1e999", "+", ".", "1e", "nan", "inf", "1 2"}) {
        CAPTURE(bad);
        CHECK_FALSE(evaluate_number(bad).has_value());
    }
    CHECK_FALSE(evaluate_number(std::string(100, '(') + "1" + std::string(100, ')')).has_value());
    CHECK_FALSE(evaluate_number(std::string(kMaxNumberText + 1, '1')).has_value());
}

TEST_CASE("toolui numbers: a drag of a number is one step, Shift makes it fine and Escape gives it up") {
    Number n;
    n.value = 10.0;
    n.props.step = 1.0;
    Stage s([&](Ui& ui) { n.declare(ui, "n"); });
    CHECK(s.at("n").role == Role::TextField);
    CHECK(s.at("n").value == 10.0);

    drag_by(s, "n", 40.0f);  // a quarter of a step for each unit moved
    CHECK(n.value == 20.0);
    CHECK(n.commits == 1);
    CHECK(edits(s.ui) == "begin 10.0\nchange 20.0\ncommit 20.0\n");

    drag_by(s, "n", 40.0f, mods::kShift);
    CHECK(n.value == 21.0);
    (void)edits(s.ui);

    drag_by(s, "n", 80.0f, 0, false);
    CHECK(n.value == 41.0);
    s.press(UiKey::Escape);
    CHECK(n.value == 21.0);
    CHECK(n.cancels == 1);
    CHECK(edits(s.ui) == "begin 21.0\nchange 41.0\ncancel 21.0\n");
    s.ui.feed(InputEvent::up(0, 0));
    s.frame();

    n.props.min = 0.0;
    n.props.max = 25.0;
    drag_by(s, "n", 400.0f);
    CHECK(n.value == 25.0);
    drag_by(s, "n", 40.0f);  // already at the limit: nothing to undo
    CHECK(edits(s.ui) == "begin 21.0\nchange 25.0\ncommit 25.0\n");
}

TEST_CASE("toolui numbers: a click types in it, with arithmetic and units") {
    Number n;
    n.value = 5.0;
    n.props.unit = "px";
    n.props.max = 100.0;
    Stage s([&](Ui& ui) {
        n.declare(ui, "n");
        ui.leaf("after", toolui_test::button());
    });
    s.click_on("n");
    s.frame();
    REQUIRE(s.has("n/edit"));
    CHECK(n.result.typing);
    CHECK(s.ui.focus() == "test/n/edit");
    s.type("12*3 px");      // all of it was selected
    CHECK(n.value == 5.0);  // nothing until it is kept
    s.press(UiKey::Enter);
    s.frame();
    CHECK(n.value == 36.0);
    CHECK_FALSE(s.has("n/edit"));
    CHECK(s.ui.focus() == "test/n");
    CHECK(edits(s.ui) == "begin 5.0\ncommit 36.0\n");

    s.press(UiKey::Enter);  // the keyboard types too
    s.frame();
    REQUIRE(s.has("n/edit"));
    s.type("7");
    s.press(UiKey::Escape);
    s.frame();
    CHECK(n.value == 36.0);
    CHECK_FALSE(s.has("n/edit"));
    CHECK(s.ui.focus() == "test/n");
    CHECK(edits(s.ui).empty());

    s.press(UiKey::Space);
    s.frame();
    s.type("2+");
    s.press(UiKey::Enter);
    s.frame();
    CHECK(s.has("n/edit"));  // not a number: it stays, and says so
    CHECK(s.has("n/edit/error"));
    CHECK(n.value == 36.0);
    s.type("500");
    s.frame();
    CHECK_FALSE(s.has("n/edit/error"));
    s.press(UiKey::Tab);  // leaving keeps what was typed, within the limits
    s.frame();
    CHECK(n.value == 100.0);  // "2+500"
    CHECK_FALSE(s.has("n/edit"));
    CHECK(s.ui.focus() == "test/after");

    s.focus("n");
    s.press(UiKey::Enter);
    s.frame();
    s.press(UiKey::Enter);  // unchanged: no step
    s.frame();
    CHECK(n.commits == 2);
}

TEST_CASE("toolui numbers: the keys of a number, its limits and what a mixed one does") {
    Number n;
    n.value = 1.0;
    n.props.step = 0.5;
    n.props.min = -10.0;
    n.props.max = 10.0;
    Stage s([&](Ui& ui) { n.declare(ui, "n"); });
    s.focus("n");
    s.press(UiKey::Up);
    CHECK(n.value == 1.5);
    s.press(UiKey::Left);
    s.press(UiKey::Left);
    CHECK(n.value == 0.5);
    s.press(UiKey::PageUp);
    CHECK(n.value == 5.5);
    s.press(UiKey::Down, mods::kShift);  // a tenth of the step, rounded to its digits
    CHECK(n.value == 5.45);
    s.press(UiKey::End);
    CHECK(n.value == 10.0);
    s.press(UiKey::Up);
    CHECK(n.value == 10.0);
    s.press(UiKey::Home);
    CHECK(n.value == -10.0);
    (void)edits(s.ui);

    n.props.mixed = true;
    s.frame();
    CHECK(s.at("n").value.is_null());
    CHECK(s.at("n/text").text == "\xE2\x80\x94");
    s.press(UiKey::Up);
    drag_by(s, "n", 100.0f);
    CHECK(edits(s.ui).empty());
    CHECK(n.props.mixed);
    s.focus("n");
    s.press(UiKey::Enter);
    s.frame();
    s.type("3");
    s.press(UiKey::Enter);
    s.frame();
    CHECK(n.value == 3.0);
    CHECK_FALSE(n.props.mixed);
    CHECK(edits(s.ui) == "begin null\ncommit 3.0\n");

    n.props.enabled = false;
    n.props.reason = literal_text("Nothing is selected");
    s.frame();
    s.click_on("n");
    s.frame();
    CHECK_FALSE(s.has("n/edit"));
    CHECK(toolui_test::told(s, "n").find("Nothing is selected") != std::string::npos);
}

TEST_CASE("toolui numbers: the registry gives a number to each of the three") {
    Number n;
    Slide v;
    Triple t;
    Stage s([&](Ui& ui) {
        n.declare(ui, "n");
        v.declare(ui, "v");
        t.declare(ui, "t");
    });
    REQUIRE(registry_set(s.ui, "test/n", 4.5).ok());
    s.frame();
    CHECK(n.value == 4.5);
    REQUIRE(registry_set(s.ui, "test/n", "(2+3)*4").ok());
    s.frame();
    CHECK(n.value == 20.0);
    REQUIRE(registry_set(s.ui, "test/v", 250).ok());
    s.frame();
    CHECK(v.value == 100.0);
    REQUIRE(registry_set(s.ui, "test/t", Json::array({7, nullptr, 9})).ok());
    s.frame();
    CHECK(t.props.values[0] == 7.0);
    CHECK(t.props.values[1] == 2.0);
    CHECK(t.props.values[2] == 9.0);
    CHECK(edits(s.ui) == "begin 0.0\ncommit 4.5\nbegin 4.5\ncommit 20.0\nbegin 0.0\ncommit 100.0\n"
                         "begin [1.0,2.0,4.0]\ncommit [7.0,2.0,9.0]\n");
}

TEST_CASE("toolui numbers: a slider goes where it is pressed, follows a drag and resets on a double click") {
    Slide v;
    v.value = 20.0;
    v.props.step = 1.0;
    v.props.reset = 50.0;
    v.props.layout.width = 220.0f;
    Stage s([&](Ui& ui) { v.declare(ui, "v"); });
    CHECK(s.at("v").role == Role::Slider);
    CHECK(s.at("v").value == 20.0);

    click_at(s, along(s, "v", 0.75), 1.0);
    CHECK(v.value == 75.0);
    CHECK(s.ui.focus() == "test/v");
    CHECK(edits(s.ui) == "begin 20.0\ncommit 75.0\n");

    s.ui.feed(InputEvent::move(0, 0, 5.0));            // later: the next press is no double click
    s.drag(along(s, "v", 0.75), along(s, "v", 0.25));  // from the knob: it moves with the pointer
    CHECK(v.value == 25.0);
    CHECK(edits(s.ui) == "begin 75.0\nchange 25.0\ncommit 25.0\n");

    s.drag(along(s, "v", 0.6), along(s, "v", 0.9));  // from elsewhere: it goes there and follows
    CHECK(v.value == 90.0);
    CHECK(edits(s.ui) == "begin 25.0\nchange 90.0\ncommit 90.0\n");

    drag_by(s, "v/track", -20.0f, mods::kShift, false);
    CHECK(v.value < 90.0);
    CHECK(v.value >= 48.0);
    s.press(UiKey::Escape);
    CHECK(v.value == 90.0);
    CHECK(v.cancels == 1);
    s.frame();
    s.ui.feed(InputEvent::up(0, 0));
    s.frame();
    (void)edits(s.ui);

    const Vec2 at = along(s, "v", 0.1);
    click_at(s, at, 10.0);
    CHECK(v.value == 10.0);
    click_at(s, at, 10.1);
    CHECK(v.value == 50.0);
    CHECK(edits(s.ui) == "begin 90.0\ncommit 10.0\nbegin 10.0\ncommit 50.0\n");
}

TEST_CASE("toolui numbers: the number of a slider has room for the longest one its range writes") {
    Slide v;
    v.value = 35.432;
    v.props.unit = "%";
    Stage s([&](Ui& ui) { v.declare(ui, "v"); });
    const auto cut = [&] {
        const Node& text = s.at("v/number/text");
        REQUIRE(text.textLayout);
        return text.textLayout->elided();
    };
    CHECK_FALSE(cut());
    const float narrow = s.at("v/number").rect.w;
    v.props.max = 100000.0;
    v.value = 99999.875;
    s.frame();
    s.frame();
    CHECK_FALSE(cut());
    CHECK(s.at("v/number").rect.w > narrow);
    const float wide = s.at("v/number").rect.w;
    v.value = 1.0;
    s.frame();
    CHECK(s.at("v/number").rect.w == wide);  // by the range, not the value: the track stays put
}

TEST_CASE("toolui numbers: a slider with the keyboard, its number and a mixed value") {
    Slide v;
    v.value = 40.0;
    Stage s([&](Ui& ui) {
        v.declare(ui, "v");
        ui.leaf("after", toolui_test::button());
    });
    s.focus("v");
    s.press(UiKey::Right);
    CHECK(v.value == 41.0);  // a hundredth of the range without a step
    s.press(UiKey::PageDown);
    CHECK(v.value == 31.0);
    s.press(UiKey::End);
    CHECK(v.value == 100.0);
    s.press(UiKey::Home);
    CHECK(v.value == 0.0);
    s.press(UiKey::Enter);
    s.frame();
    REQUIRE(s.has("v/number/edit"));
    s.type("10*5");
    s.press(UiKey::Enter);
    s.frame();
    CHECK(v.value == 50.0);
    CHECK(s.ui.focus() == "test/v");
    s.press(UiKey::Tab);  // one stop for the keyboard
    CHECK(s.ui.focus() == "test/after");

    drag_by(s, "v/number", 20.0f);  // the number drags as a number field does
    CHECK(v.value > 50.0);
    (void)edits(s.ui);
    s.click_on("v/number");
    s.frame();
    CHECK(s.has("v/number/edit"));
    s.press(UiKey::Escape);
    s.frame();

    v.props.mixed = true;
    s.frame();
    CHECK(s.at("v").value.is_null());
    CHECK(s.at("v/track").decor.fraction < 0.0f);
    s.focus("v");
    s.press(UiKey::Up);
    CHECK(v.props.mixed);
    click_at(s, along(s, "v", 0.3), 20.0);
    CHECK(v.value == doctest::Approx(30.0).epsilon(0.02));
    CHECK_FALSE(v.props.mixed);
    CHECK(edits(s.ui).find("begin null\ncommit ") == 0);
}

TEST_CASE("toolui numbers: a vector is one value, linked or not") {
    Triple t;
    t.props.linkable = true;
    t.props.step = 1.0;
    Stage s([&](Ui& ui) { t.declare(ui, "t"); });
    CHECK(s.at("t").role == Role::Group);
    CHECK(s.at("t").value == Json::array({1.0, 2.0, 4.0}));
    CHECK(s.at("t/x").name == "X");

    drag_by(s, "t/y", 40.0f);
    CHECK(t.props.values[1] == 12.0);
    CHECK(t.props.values[0] == 1.0);
    CHECK(edits(s.ui) == "begin [1.0,2.0,4.0]\nchange [1.0,12.0,4.0]\ncommit [1.0,12.0,4.0]\n");

    s.click_on("t/link");
    CHECK(t.props.linked);
    CHECK(t.result.linkChanged);
    s.frame();
    drag_by(s, "t/y", -24.0f);  // 12 to 6: the others are halved
    CHECK(t.props.values[0] == 0.5);
    CHECK(t.props.values[1] == 6.0);
    CHECK(t.props.values[2] == 2.0);
    CHECK(edits(s.ui) == "begin [1.0,12.0,4.0]\nchange [0.5,6.0,2.0]\ncommit [0.5,6.0,2.0]\n");

    drag_by(s, "t/x", 40.0f, 0, false);
    s.press(UiKey::Escape);
    CHECK(t.props.values[0] == 0.5);
    CHECK(t.props.values[1] == 6.0);
    CHECK(t.props.values[2] == 2.0);
    s.ui.feed(InputEvent::up(0, 0));
    s.frame();
    (void)edits(s.ui);

    s.focus("t/z");
    s.press(UiKey::Up);
    CHECK(t.props.values[2] == 3.0);
    CHECK(t.props.values[0] == 0.75);
    CHECK(t.props.values[1] == 9.0);
    CHECK(edits(s.ui) == "begin [0.5,6.0,2.0]\ncommit [0.75,9.0,3.0]\n");

    t.props.linked = false;
    t.props.mixed = 0b010;
    s.frame();
    CHECK(s.at("t").value == Json::array({0.75, nullptr, 3.0}));
    s.click_on("t/y");
    s.frame();
    s.type("5");
    s.press(UiKey::Enter);
    s.frame();
    CHECK(t.props.values[1] == 5.0);
    CHECK(t.props.mixed == 0);
    CHECK(edits(s.ui) == "begin [0.75,null,3.0]\ncommit [0.75,5.0,3.0]\n");
}

TEST_CASE("toolui numbers: from data they are what they are in code") {
    NumberFieldProps n;
    n.name = literal_text("Width");
    n.value = 3.0;
    n.unit = "px";
    check_same_as_data([&](Ui& ui) { number_field(ui, "n", n); },
                       R"({"id": "n", "kind": "numberField", "name": "Width", "props": {"value": 3, "unit": "px"}})");
    SliderProps v;
    v.name = literal_text("Volume");
    v.value = 2.0;
    v.max = 10.0;
    v.step = 1.0;
    check_same_as_data(
        [&](Ui& ui) { slider(ui, "v", v); },
        R"({"id": "v", "kind": "slider", "name": "Volume", "props": {"value": 2, "max": 10, "step": 1}})");
    VectorFieldProps t;
    t.name = literal_text("Scale");
    t.values = {1.0, 0.0, 0.0, 0.0};
    t.count = 2;
    t.mixed = 0b10;
    t.linkable = true;
    check_same_as_data([&](Ui& ui) { vector_field(ui, "t", t); },
                       R"({"id": "t", "kind": "vectorField", "name": "Scale",
                           "props": {"value": [1, null], "linkable": true}})");

    // What is done to one from data stays.
    const Json tree = Json::parse(R"({"id": "n", "kind": "numberField", "name": "Width", "props": {"value": 1}})");
    Stage s([&](Ui& ui) { build_from_data(ui, tree); });
    s.focus("n");
    s.press(UiKey::Up);
    s.frame();
    CHECK(s.at("n").value == 1.1);

    for (const char* bad : {R"({"id": "t", "kind": "vectorField", "name": "N", "props": {"value": [1]}})",
                            R"({"id": "t", "kind": "vectorField", "name": "N", "props": {"value": [1, "2"]}})",
                            R"({"id": "t", "kind": "slider", "name": "N", "props": {"decimals": 12}})"}) {
        CAPTURE(bad);
        toolui_test::Window w;
        w.build([&](Ui& ui) { build_from_data(ui, Json::parse(bad)); });
        CHECK_FALSE(w.ui.errors().empty());
    }
}

TEST_CASE("toolui numbers: still ones ask for no frame") {
    Number n;
    Slide v;
    Triple t;
    Stage s([&](Ui& ui) {
        n.declare(ui, "n");
        v.declare(ui, "v");
        t.declare(ui, "t");
    });
    const auto still = [&] {
        int builds = 0;
        double now = s.ui.now();
        for (int i = 0; i < 50; ++i) {
            const FrameNeed need = s.ui.next_frame(now, {s.width, s.height, s.scale});
            if (need.build) {
                s.frame();
                ++builds;
                now += 1.0 / 60.0;
            } else if (need.wakeIn >= 0.0) {
                now += need.wakeIn + 1e-6;
            } else {
                break;
            }
        }
        const FrameNeed later = s.ui.next_frame(now + 3600.0, {s.width, s.height, s.scale});
        CHECK_FALSE(later.build);
        CHECK_FALSE(later.draw);
        CHECK(later.wakeIn < 0.0);
        return builds;
    };
    CHECK(still() <= 2);
    drag_by(s, "n", 20.0f);
    CHECK(still() <= 2);
    click_at(s, along(s, "v", 0.5));
    CHECK(still() <= 2);
}

TEST_CASE("toolui numbers: a slider with one end only has a track all the same") {
    Slide k;
    k.value = -5.5;
    k.props.min = -std::numeric_limits<double>::infinity();
    k.props.max = -5.0;
    Stage s([&](Ui& ui) { k.declare(ui, "s"); });
    s.frame();
    CHECK_MESSAGE(s.ui.errors().empty(), s.first_error());
    CHECK(s.at("s").value == -5.5);
    CHECK(s.at("s/track").decor.fraction == doctest::Approx(0.5f));  // from -6 to -5
    s.focus("s");
    s.press(UiKey::End);
    CHECK(k.value == -5.0);
    s.press(UiKey::Home);
    CHECK(k.value == -6.0);
}

TEST_CASE("toolui numbers: a value out of the limits moves from the nearest one as soon as it is dragged") {
    Number n;
    n.value = 200.0;
    n.props.max = 100.0;
    n.props.step = 1.0;
    Slide k;
    k.value = 200.0;
    Stage s([&](Ui& ui) {
        n.declare(ui, "n");
        k.declare(ui, "s");
    });
    s.frame();
    drag_by(s, "n", -20.0f);
    CHECK(n.value < 100.0);
    CHECK(n.commits == 1);

    // The knob is at the end of the track.
    const Vec2 knob = along(s, "s", 1.0);
    s.ui.feed(InputEvent::move(knob.x, knob.y));
    s.ui.feed(InputEvent::down(knob.x, knob.y));
    s.frame();
    s.ui.feed(InputEvent::move(knob.x, knob.y + 20.0f));  // no movement sideways: nothing changes
    s.frame();
    CHECK(k.value == 200.0);
    s.ui.feed(InputEvent::move(knob.x - 20.0f, knob.y));
    s.frame();
    CHECK(k.value < 100.0);
    s.ui.feed(InputEvent::up(knob.x - 20.0f, knob.y));
    s.frame();
    CHECK(k.commits == 1);
}

TEST_CASE("toolui numbers: a linked vector keeps what a proportion cannot give a number for") {
    Triple t;
    t.props.values = {1e-300, 1e10, 2.0, 0.0};
    t.props.linkable = t.props.linked = true;
    Stage s([&](Ui& ui) { t.declare(ui, "v"); });
    s.focus("v/x");
    s.press(UiKey::Up);
    CHECK(t.props.values[0] == 0.1);
    CHECK(t.props.values[1] == 1e10);  // 1e10 times 1e299 is no number
    CHECK(t.props.values[2] == doctest::Approx(2e299));
}

TEST_CASE("toolui numbers: a host that refuses values out of range itself gets what was typed") {
    Number n;
    n.props.min = 0.0;
    n.props.max = 10.0;
    n.props.limitsTyped = false;
    Stage s([&](Ui& ui) { n.declare(ui, "n"); });
    s.focus("n");
    s.press(UiKey::Enter);
    s.frame();
    s.type("-5");
    s.press(UiKey::Enter);
    s.frame();
    CHECK(n.value == -5.0);
    CHECK(n.commits == 1);
    // A drag still keeps to the limits.
    drag_by(s, "n", 4000.0f);
    CHECK(n.value == 10.0);
}

TEST_CASE("toolui numbers: a slider that takes what is typed past its track") {
    Slide k;
    k.props.max = 1.0;
    k.props.limitsTyped = false;
    Stage s([&](Ui& ui) { k.declare(ui, "v"); });
    s.focus("v");
    s.press(UiKey::Enter);
    s.frame();
    s.type("-0.5");
    s.press(UiKey::Enter);
    s.frame();
    CHECK(k.value == -0.5);
    CHECK(k.commits == 1);
    s.press(UiKey::End);  // a key still keeps to the track
    CHECK(k.value == 1.0);
}

TEST_CASE("toolui numbers: a vector that grows fits a column narrower than its natural width") {
    for (const float room : {120.0f, 400.0f}) {
        INFO(room);
        VectorFieldProps props;
        props.name = literal_text("Scale");
        props.layout.grow = 1.0f;
        props.layout.minWidth = 0.0f;
        Stage s([&](Ui& ui) {
            Layout column;
            column.width = room;
            ui.column("c", column);
            vector_field(ui, "v", props);
            ui.close();
        });
        const Node& x = s.at("c/v/x");
        const Node& z = s.at("c/v/z");
        CHECK(z.rect.x + z.rect.w <= s.at("c").rect.x + room * s.scale + 0.5f);
        CHECK(std::abs(x.rect.w - z.rect.w) <= 1.0f);
        if (room > 300.0f) CHECK(z.rect.x + z.rect.w >= s.at("c").rect.x + room * s.scale - 1.5f);
    }
}
