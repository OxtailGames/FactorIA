#include <cmath>
#include <optional>
#include <string>
#include <vector>

#include "fa/toolui/widgets/pickers.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

// A colour field whose value the host keeps.
struct Tint {
    Color value{1.0f, 0.5f, 0.0f, 1.0f};
    ColorFieldProps props;
    ColorFieldResult last;
    int commits = 0, cancels = 0;
    Stage stage;

    explicit Tint(ColorFieldProps with = {})
        : props(std::move(with)), stage([this](Ui& ui) {
              ColorFieldProps p = props;
              p.name = literal_text("Tint");
              p.value = value;
              last = color_field(ui, "tint", p);
              value = last.value;
              commits += last.committed ? 1 : 0;
              cancels += last.cancelled ? 1 : 0;
          }) {}
    // The picker, open and laid out.
    void open() {
        stage.click_on("tint");
        stage.frame();
        stage.frame();
    }
    std::string inside(const std::string& id) const { return "tint-picker/" + id; }
    // Presses at (x, y) of a node, 0 to 1 of its size.
    void press_at(const std::string& id, float x, float y) {
        const Rect r = stage.at(inside(id)).rect;
        const Vec2 p{r.x + r.w * x, r.y + r.h * y};
        stage.ui.feed(InputEvent::move(p.x, p.y));
        stage.ui.feed(InputEvent::down(p.x, p.y));
        stage.frame();
        stage.ui.feed(InputEvent::up(p.x, p.y));
        stage.frame();
    }
    void escape() {
        stage.press(UiKey::Escape);
        stage.frame();
    }
    void outside() {
        stage.ui.feed(InputEvent::move(799.0f, 599.0f));
        stage.ui.feed(InputEvent::down(799.0f, 599.0f));
        stage.frame();
        stage.ui.feed(InputEvent::up(799.0f, 599.0f));
        stage.frame();
    }
};

}  // namespace

TEST_CASE("toolui: colours go to hsv and to hex and back within half a step of 8 bits") {
    const float half = 0.5f / 255.0f;
    for (int r = 0; r <= 255; r += 15)
        for (int g = 0; g <= 255; g += 15)
            for (int b = 0; b <= 255; b += 15) {
                const Color c{float(r) / 255.0f, float(g) / 255.0f, float(b) / 255.0f, 1.0f};
                const Color back = hsv_to_rgb(rgb_to_hsv(c));
                REQUIRE(std::abs(back.r - c.r) < half);
                REQUIRE(std::abs(back.g - c.g) < half);
                REQUIRE(std::abs(back.b - c.b) < half);
                const std::optional<HexColor> hex = color_from_hex(color_to_hex(c, false));
                REQUIRE(hex.has_value());
                REQUIRE(std::abs(hex->color.r - c.r) < half);
                REQUIRE(std::abs(hex->color.g - c.g) < half);
                REQUIRE(std::abs(hex->color.b - c.b) < half);
            }
    for (const bool linear : {false, true})
        for (const float top : {1.5f, 3.0f, 17.0f}) {
            const Color bright{top, top * 0.25f, 0.0f, 0.5f};
            const HdrColor split = split_hdr(bright, linear);
            CHECK(split.stops > 0.0f);
            CHECK(split.base.r <= 1.0f);
            const Color back = join_hdr(split.base, split.stops, linear);
            CHECK(std::abs(back.r - bright.r) < half * top);
            CHECK(std::abs(back.g - bright.g) < half * top);
            CHECK(back.a == 0.5f);
        }
}

TEST_CASE("toolui: hex of 3, 4, 6 and 8 digits is read and the rest is not") {
    const auto read = [](const char* text) {
        const std::optional<HexColor> c = color_from_hex(text);
        return c ? color_to_hex(c->color, true) + (c->alpha ? " a" : "") : std::string("no");
    };
    CHECK(read("#f80") == "#ff8800ff");
    CHECK(read("f808") == "#ff880088 a");
    CHECK(read(" #FF8800 ") == "#ff8800ff");
    CHECK(read("#ff880044") == "#ff880044 a");
    for (const char* wrong : {"", "#", "#f", "#ff", "#fffff", "#fffffff", "#fffffffff", "#ggg", "red", "#ff 800"})
        CHECK(read(wrong) == "no");
}

TEST_CASE("toolui: what is done while the colour picker is open is one edit, and Escape gives the old colour back") {
    Tint t;
    CHECK_MESSAGE(t.stage.ui.errors().empty(), t.stage.first_error());
    CHECK(t.stage.at("tint").value == "#ff8000");
    t.open();
    CHECK_MESSAGE(t.stage.ui.errors().empty(), t.stage.first_error());
    REQUIRE(t.stage.has(t.inside("square")));
    edits(t.stage.ui);
    t.press_at("square", 0.5f, 0.0f);  // half saturated, full value
    t.press_at("hue", 0.5f, 0.5f);     // cyan
    CHECK(color_to_hex(t.value, false) != "#ff8000");
    CHECK(t.commits == 0);
    t.outside();
    CHECK_FALSE(t.stage.has(t.inside("square")));
    CHECK(t.commits == 1);
    const std::string told = edits(t.stage.ui);
    CHECK(told.find("begin \"#ff8000\"") == 0);
    CHECK(told.find("begin", 1) == std::string::npos);
    CHECK(told.find("commit \"" + color_to_hex(t.value, false) + "\"") != std::string::npos);
    CHECK(recent_colors(t.stage.ui).size() == 1);

    const Color kept = t.value;
    t.open();
    t.press_at("square", 0.999f, 0.999f);  // black
    CHECK(color_to_hex(t.value, false) == "#000000");
    t.escape();
    CHECK_FALSE(t.stage.has(t.inside("square")));
    CHECK(t.cancels == 1);
    CHECK(color_to_hex(t.value, false) == color_to_hex(kept, false));
    const std::string gave = edits(t.stage.ui);
    CHECK(gave.find("cancel") != std::string::npos);
    CHECK(gave.find("commit") == std::string::npos);
}

TEST_CASE("toolui: the colour picker works from the keyboard and keeps its hue through grey") {
    Tint t;
    t.open();
    edits(t.stage.ui);
    t.stage.focus(t.inside("square"));
    for (int i = 0; i < 100; ++i) t.stage.press(UiKey::Left);  // no saturation: white
    CHECK(color_to_hex(t.value, false) == "#ffffff");
    for (int i = 0; i < 100; ++i) t.stage.press(UiKey::Right);
    CHECK(color_to_hex(t.value, false) == "#ff8000");  // the hue it had
    t.stage.press(UiKey::Down, mods::kShift);
    CHECK(t.value.r < 1.0f);
    t.stage.press(UiKey::Up, mods::kShift);
    CHECK(color_to_hex(t.value, false) == "#ff8000");
    t.stage.focus(t.inside("a/ramp"));
    t.stage.press(UiKey::Home);
    CHECK(t.value.a == 0.0f);
    t.outside();
    CHECK(t.commits == 1);
}

TEST_CASE("toolui: hex typed in the picker, the registry and the palette set the colour") {
    ColorFieldProps with;
    with.palette = {{Color{0.0f, 0.0f, 1.0f, 1.0f}, literal_text("Sea")}};
    Tint t(with);
    t.value.a = 0.5f;
    t.stage.frame();
    t.open();
    t.stage.focus(t.inside("hex"));
    t.stage.press(UiKey::A, t.stage.mod());
    t.stage.type("#0f0");
    t.stage.press(UiKey::Enter);
    CHECK(color_to_hex(t.value, true) == "#00ff0080");  // three digits keep the alpha
    t.stage.press(UiKey::A, t.stage.mod());
    t.stage.type("nope");
    t.stage.press(UiKey::Enter);
    CHECK(color_to_hex(t.value, true) == "#00ff0080");
    t.stage.click_on(t.inside("palette/row0/c0"));
    t.stage.frame();
    CHECK(color_to_hex(t.value, true) == "#0000ffff");
    t.outside();
    CHECK(t.commits == 1);
    CHECK_MESSAGE(t.stage.ui.errors().empty(), t.stage.first_error());

    edits(t.stage.ui);
    InputEvent set;
    set.type = EventType::SetValue;
    const Vec2 at = middle(t.stage, "tint");
    set.x = at.x;
    set.y = at.y;
    set.value = "#102030";
    t.stage.ui.feed(set);
    t.stage.frame();
    CHECK(color_to_hex(t.value, false) == "#102030");
    CHECK(edits(t.stage.ui) == "begin \"#0000ff\"\ncommit \"#102030\"\n");
}

TEST_CASE("toolui: the dropper asks the host and takes an answer that comes later") {
    ColorPicked answer;
    Vec2 asked{-1.0f, -1.0f};
    ColorFieldProps with;
    with.dropper = [&](Vec2 pixel, ColorPicked picked) {
        asked = pixel;
        answer = std::move(picked);
    };
    Tint t(with);
    t.open();
    t.stage.click_on(t.inside("tools/dropper"));
    t.stage.frame();
    REQUIRE(t.stage.has(t.inside("catcher")));
    CHECK(t.last.picking);
    t.stage.ui.feed(InputEvent::move(700.0f, 500.0f));
    t.stage.ui.feed(InputEvent::down(700.0f, 500.0f));
    t.stage.frame();
    t.stage.ui.feed(InputEvent::up(700.0f, 500.0f));
    t.stage.frame();
    CHECK(asked.x == doctest::Approx(700.0f));
    CHECK(asked.y == doctest::Approx(500.0f));
    CHECK(t.last.open);
    CHECK_FALSE(t.stage.has(t.inside("catcher")));
    REQUIRE(answer);
    answer(Color{0.0f, 1.0f, 1.0f, 1.0f});
    t.stage.frame();
    t.stage.frame();
    CHECK(color_to_hex(t.value, false) == "#00ffff");

    // From the keyboard, and Escape leaves the dropper, not the picker.
    t.stage.click_on(t.inside("tools/dropper"));
    t.stage.frame();
    const Vec2 before = asked;
    t.stage.press(UiKey::Escape);
    t.stage.frame();
    CHECK_FALSE(t.stage.has(t.inside("catcher")));
    CHECK(t.last.open);
    CHECK(asked.x == before.x);
    t.stage.click_on(t.inside("tools/dropper"));
    t.stage.frame();
    t.stage.press(UiKey::Right, mods::kShift);
    t.stage.press(UiKey::Enter);
    CHECK(asked.x == doctest::Approx(410.0f));
    CHECK(asked.y == doctest::Approx(300.0f));
    // An answer after the picker is gone does nothing.
    ColorPicked late = answer;
    t.escape();
    t.escape();
    const Color now = t.value;
    late(Color{1.0f, 0.0f, 0.0f, 1.0f});
    t.stage.frame();
    CHECK(color_to_hex(t.value, true) == color_to_hex(now, true));
}

TEST_CASE("toolui: a still picker asks for no frame") {
    Tint t;
    t.open();
    bool still = false;
    double now = t.stage.ui.now();
    for (int i = 0; i < 50 && !still; ++i) {
        const FrameNeed need = t.stage.ui.next_frame(now, {t.stage.width, t.stage.height, t.stage.scale});
        if (need.build) t.stage.frame();
        still = !need.build && need.wakeIn < 0.0;
        now += 1.0 / 60.0;
    }
    CHECK(still);
}

TEST_CASE("toolui: an open colour picker that is still asks for no frame and allocates no new picture") {
    Tint t;
    t.open();
    t.stage.frame();
    const Canvas* square = t.stage.at(t.inside("square")).canvas.get();
    REQUIRE(square != nullptr);
    CHECK(square->width == t.stage.at(t.inside("square")).rect.w);
    t.stage.frame();
    CHECK(t.stage.at(t.inside("square")).canvas.get() == square);
}

namespace {

struct Ramp {
    Gradient value;
    GradientEditorResult last;
    Stage stage;

    Ramp()
        : value{{{0.0f, Color{1.0f, 0.0f, 0.0f, 1.0f}}, {1.0f, Color{0.0f, 0.0f, 1.0f, 0.0f}}}}, stage([this](Ui& ui) {
              GradientEditorProps p;
              p.name = literal_text("Fire");
              p.value = value;
              p.layout.width = 320.0f;
              last = gradient_editor(ui, "ramp", p);
              value = last.value;
          }) {
        stage.frame();
    }
    void press(UiKey k, std::uint8_t mods = 0) {
        stage.press(k, mods);
        stage.frame();
    }
};

}  // namespace

TEST_CASE("toolui: the stops of a gradient are added, moved, spaced and removed, each one edit") {
    Ramp r;
    CHECK_MESSAGE(r.stage.ui.errors().empty(), r.stage.first_error());
    edits(r.stage.ui);
    r.stage.focus("ramp/colors");
    r.press(UiKey::Enter);  // halfway to the next
    REQUIRE(r.value.keys.size() == 3);
    CHECK(r.value.keys[1].t == 0.5f);
    CHECK(r.value.keys[1].color.r == doctest::Approx(0.5f));
    CHECK(r.value.keys[1].color.a == doctest::Approx(0.5f));
    std::string told = edits(r.stage.ui);
    CHECK(told.find("begin") == 0);
    CHECK(told.find("commit") != std::string::npos);

    r.press(UiKey::Right);
    CHECK(r.value.keys[1].t == doctest::Approx(0.51f));
    r.press(UiKey::Left, mods::kShift);
    CHECK(r.value.keys[1].t == doctest::Approx(0.509f));
    r.stage.click_on("ramp/actions/space");
    r.stage.frame();
    CHECK(r.value.keys[1].t == 0.5f);
    r.stage.focus("ramp/colors");
    r.press(UiKey::Delete);
    CHECK(r.value.keys.size() == 2);
    r.press(UiKey::Delete);  // blue goes (the chosen one)
    r.press(UiKey::Delete);  // the last colour stop stays
    CHECK(r.value.eval(0.0f).r == 1.0f);
    CHECK(r.value.eval(1.0f).r == 1.0f);
    CHECK(r.value.eval(1.0f).b == 0.0f);
    CHECK(r.value.eval(0.0f).a == 1.0f);  // the alpha stops did not move
    CHECK(r.value.eval(1.0f).a == 0.0f);
}

TEST_CASE("toolui: a drag of a stop is one edit, Escape puts it back, and alpha and colour stops are apart") {
    Ramp r;
    edits(r.stage.ui);
    const Rect track = r.stage.at("ramp/alphas").rect;
    const float y = track.y + track.h * 0.5f, mid = track.x + track.w * 0.5f;
    r.stage.drag({mid, y}, {track.x + track.w * 0.75f, y});  // a press on nothing adds one and drags it
    r.stage.frame();
    CHECK_MESSAGE(r.stage.ui.errors().empty(), r.stage.first_error());
    REQUIRE(r.value.keys.size() == 3);
    CHECK(r.value.keys[1].t > 0.7f);
    CHECK(r.value.keys[1].color.a == doctest::Approx(0.5f).epsilon(0.02));
    const std::string told = edits(r.stage.ui);
    CHECK(told.find("begin") == 0);
    CHECK(told.find("begin", 1) == std::string::npos);
    CHECK(told.find("commit") != std::string::npos);

    const Gradient kept = r.value;
    r.stage.ui.feed(InputEvent::move(track.x + track.w * 0.75f, y));
    r.stage.ui.feed(InputEvent::down(track.x + track.w * 0.75f, y));
    r.stage.frame();
    r.stage.ui.feed(InputEvent::move(track.x + track.w * 0.25f, y));
    r.stage.frame();
    CHECK(r.value.keys[1].t < 0.4f);
    r.stage.press(UiKey::Escape);
    r.stage.frame();
    r.stage.ui.feed(InputEvent::up(track.x + track.w * 0.25f, y));
    r.stage.frame();
    CHECK(r.value == kept);
    CHECK(edits(r.stage.ui).find("cancel") != std::string::npos);
}

TEST_CASE("toolui: a gradient never holds more keys than the engine takes and keeps its hard edges") {
    Ramp r;
    r.value = Gradient{{{0.0f, Color::white()},
                        {0.5f, Color::white()},
                        {0.5f, Color{0.0f, 0.0f, 0.0f, 1.0f}},
                        {1.0f, Color{0.0f, 0.0f, 0.0f, 1.0f}}}};
    const Gradient edged = r.value;
    r.stage.frame();
    r.stage.frame();
    CHECK(r.value == edged);
    r.stage.focus("ramp/colors");
    for (int i = 0; i < 30; ++i) r.press(UiKey::Enter);
    CHECK(r.value.keys.size() == std::size_t(kMaxCurveKeys));
    CHECK_FALSE(r.stage.at("ramp/actions/add").enabled);
    CHECK(Gradient::parse(r.value.to_json(), "g").ok());
}

TEST_CASE("toolui: the colour of a stop and a drag of its position are each one edit of the gradient") {
    Ramp r;
    const Gradient first = r.value;
    edits(r.stage.ui);
    r.stage.click_on("ramp/stop/color");
    r.stage.frame();
    r.stage.focus("ramp/stop/color-picker/square");
    r.press(UiKey::Left);
    r.press(UiKey::Left);
    r.press(UiKey::Escape);
    CHECK(r.value == first);
    CHECK(edits(r.stage.ui).find("cancel") != std::string::npos);

    r.stage.click_on("ramp/stop/color");
    r.stage.frame();
    r.stage.focus("ramp/stop/color-picker/square");
    r.press(UiKey::Left);
    r.press(UiKey::Down);
    r.stage.ui.feed(InputEvent::move(799.0f, 599.0f));
    r.stage.ui.feed(InputEvent::down(799.0f, 599.0f));
    r.stage.frame();
    r.stage.ui.feed(InputEvent::up(799.0f, 599.0f));
    r.stage.frame();
    r.stage.frame();
    CHECK_FALSE(r.value == first);
    std::string told = edits(r.stage.ui);
    CHECK(told.find("begin") == 0);
    CHECK(told.find("begin", 1) == std::string::npos);
    CHECK(told.find("commit") != std::string::npos);

    const Rect field = r.stage.at("ramp/stop/position").rect;
    const float y = field.y + field.h * 0.5f;
    r.stage.ui.feed(InputEvent::move(field.x + 20.0f, y));
    r.stage.ui.feed(InputEvent::down(field.x + 20.0f, y));
    r.stage.frame();
    r.stage.ui.feed(InputEvent::move(field.x + 60.0f, y));
    r.stage.frame();
    r.stage.ui.invalidate();
    r.stage.frame();  // a build with the pointer still: the drag goes on
    r.stage.ui.feed(InputEvent::move(field.x + 90.0f, y));
    r.stage.frame();
    r.stage.ui.feed(InputEvent::up(field.x + 90.0f, y));
    r.stage.frame();
    REQUIRE(r.value.keys.size() == 3);  // the colour stop left the alpha one at 0
    CHECK(r.value.keys[1].t > 0.0f);
    told = edits(r.stage.ui);
    CHECK(told.find("begin") == 0);
    CHECK(told.find("begin", 1) == std::string::npos);
    CHECK_MESSAGE(r.stage.ui.errors().empty(), r.stage.first_error());
}
