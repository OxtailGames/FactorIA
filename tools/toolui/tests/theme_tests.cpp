#include "fa/toolui/theme.h"

#include <doctest.h>

#include <algorithm>
#include <string>

using namespace fa;
using namespace fa::toolui;

namespace {

// The hue of a colour in degrees, when it is a saturated, bright one; else -1.
float amber_hue(const Color& c) {
    const float hi = std::max({c.r, c.g, c.b});
    const float lo = std::min({c.r, c.g, c.b});
    if (hi < 0.35f || (hi - lo) / std::max(hi, 1e-6f) < 0.45f || c.r != hi) return -1;
    const float hue = 60.0f * (c.g - c.b) / (hi - lo);
    return hue >= 22 && hue <= 52 ? hue : -1;
}

Error load_error(const char* text) {
    ThemeState state;
    const Result<void> r = state.load_json(text, "t.json");
    REQUIRE_FALSE(r.ok());
    return r.error();
}

bool has(const std::string& s, const char* part) { return s.find(part) != std::string::npos; }

}  // namespace

TEST_CASE("theme: contrast is the usual ratio of luminances") {
    CHECK(contrast_ratio(Color::hex(0xffffff), Color::hex(0x000000)) == doctest::Approx(21).epsilon(0.001));
    CHECK(contrast_ratio(Color::hex(0x777777), Color::hex(0xffffff)) == doctest::Approx(4.48).epsilon(0.01));
    CHECK(contrast_ratio(Color::hex(0x123456), Color::hex(0x123456)) == doctest::Approx(1));
}

TEST_CASE("theme: both built-in themes are readable") {
    for (const Theme& theme : {Theme::graphite(), Theme::light()}) {
        CAPTURE(theme.name);
        for (const std::string& problem : theme_problems(theme)) FAIL_CHECK(problem);
        // The same rules, spelled out, so a change to theme_problems cannot loosen them unnoticed.
        using enum ColorRole;
        for (const ColorRole ground : {Surface, Sunken, Raised, Hover, Pressed}) {
            CHECK(contrast_ratio(theme.color(Text), theme.color(ground)) >= 4.5f);
            CHECK(contrast_ratio(theme.color(TextDim), theme.color(ground)) >= 3.0f);
        }
        for (const ColorRole ground : {Surface, Sunken, Raised})
            CHECK(contrast_ratio(theme.color(Focus), theme.color(ground)) >= 3.0f);
        CHECK(contrast_ratio(theme.color(OnSelected), theme.color(Selected)) >= 4.5f);
        CHECK(contrast_ratio(theme.color(OnPlay), theme.color(Play)) >= 4.5f);
    }
    Theme bad = Theme::graphite();
    bad.colors[std::size_t(ColorRole::Text)] = bad.color(ColorRole::Surface);
    const std::vector<std::string> problems = theme_problems(bad);
    REQUIRE_FALSE(problems.empty());
    CHECK(has(problems[0], "text on surface has contrast 1.0:1 and needs 4.5:1"));
}

TEST_CASE("theme: amber means selected and nothing else") {
    for (const Theme& theme : {Theme::graphite(), Theme::light()}) {
        CAPTURE(theme.name);
        for (std::size_t i = 0; i < kColorRoles; ++i) {
            const ColorRole role = ColorRole(i);
            CAPTURE(role_name(role));
            const bool selection = role == ColorRole::Selected || role == ColorRole::SelectedLine;
            CHECK((amber_hue(theme.colors[i]) >= 0) == selection);
        }
    }
}

TEST_CASE("theme: the scales") {
    const Theme t = Theme::graphite();
    CHECK(t.font(FontStep::Small) == 11);
    CHECK(t.font(FontStep::Body) == 12);
    CHECK(t.font(FontStep::Strong) == 13);
    CHECK(t.font(FontStep::Title) == 16);
    CHECK(t.font(FontStep::Display) == 22);
    CHECK(t.space(Space::X2) == 2);
    CHECK(t.space(Space::X12) == 12);
    CHECK(t.space(Space::X24) == 24);
    CHECK(t.radius(Radius::None) == 0);
    CHECK(px(4, 1.25f) == 5);
    CHECK(px(1, 1.5f) == 2);
    CHECK(px(0.2f, 1) == 1);
    CHECK(px(0, 2) == 0);
    CHECK(px(-3, 2) == 0);
}

TEST_CASE("theme: role names round trip") {
    for (std::size_t i = 0; i < kColorRoles; ++i) {
        const auto role = role_from_name(role_name(ColorRole(i)));
        REQUIRE(role.has_value());
        CHECK(std::size_t(*role) == i);
    }
    CHECK(role_name(ColorRole::CheckerB) == "checkerB");
    CHECK(role_name(ColorRole::Focus) == "focus");
    CHECK_FALSE(role_from_name("accent").has_value());
}

TEST_CASE("theme: JSON round trips and overrides only what it says") {
    for (const Theme& theme : {Theme::graphite(), Theme::light()}) {
        const Result<Theme> back = theme_from_json(theme_to_json(theme));
        REQUIRE(back.ok());
        CHECK(theme_to_json(back.value()) == theme_to_json(theme));
    }
    ThemeState state;
    REQUIRE(state
                .load_json(R"({"base":"dark","name":"mine","colors":{"surface":"#102030","shadow":"#00000080"},
                                "fonts":{"body":14},"spaces":{"x8":9},"radii":{"large":10},"iconSize":20})")
                .ok());
    const Theme& t = state.current();
    CHECK(t.name == "mine");
    CHECK(t.color(ColorRole::Surface) == Color::hex(0x102030));
    CHECK(t.color(ColorRole::Shadow).a == doctest::Approx(128.0 / 255.0));
    CHECK(t.color(ColorRole::Text) == Theme::graphite().color(ColorRole::Text));
    CHECK(t.font(FontStep::Body) == 14);
    CHECK(t.space(Space::X8) == 9);
    CHECK(t.radius(Radius::Large) == 10);
    CHECK(t.iconSize == 20);
}

TEST_CASE("theme: a wrong file teaches and the last good theme stays") {
    Error e = load_error(R"({"colour": {}})");
    CHECK(has(e.message, "t.json: /colour: unknown key"));
    CHECK(has(e.hint, "Did you mean 'colors'?"));
    e = load_error(R"({"colors": {"textdim": "#ffffff"}})");
    CHECK(has(e.message, "/colors/textdim"));
    CHECK(has(e.hint, "Did you mean 'textDim'?"));
    e = load_error(R"({"colors": {"text": "white"}})");
    CHECK(has(e.message, "/colors/text: not a colour"));
    CHECK(has(e.hint, "#rrggbb"));
    CHECK(has(load_error(R"({"colors": {"text": "#12345g"}})").message, "/colors/text"));
    CHECK(has(load_error(R"({"fonts": {"body": 900}})").message, "/fonts/body: out of range"));
    CHECK(has(load_error(R"({"fonts": {"bdy": 9}})").hint, "body"));
    CHECK(has(load_error(R"({"spaces": []})").message, "/spaces: expected an object"));
    CHECK(has(load_error(R"({"lineWidth": "1"})").message, "/lineWidth: expected a number"));
    CHECK(has(load_error(R"({"base": "sepia"})").message, "/base"));
    CHECK(has(load_error("[1]").message, "not an object"));
    CHECK(has(load_error("{").message, "t.json"));
    CHECK(has(load_error(std::string(70000, ' ').c_str()).message, "64 KB"));
    CHECK(has(load_error(R"({"a/b~c": 1})").message, "/a~1b~0c"));

    ThemeState state;
    REQUIRE(state.load_json(R"({"name": "good"})").ok());
    const std::uint64_t generation = state.generation();
    // The second key is wrong: the first, good one is not applied either.
    CHECK_FALSE(state.load_json(R"({"name": "half", "iconSize": -1})").ok());
    CHECK(state.current().name == "good");
    CHECK(state.generation() == generation);
    state.reset();
    CHECK(state.current().name == "graphite");
}

TEST_CASE("theme: follows the system when asked") {
    ThemeState state;
    CHECK(state.dark());
    const std::uint64_t start = state.generation();
    state.set_system_dark(false);  // not following: nothing changes
    CHECK(state.dark());
    CHECK(state.generation() == start);
    state.set_follow_system(true);
    CHECK_FALSE(state.dark());
    CHECK(state.current().name == "light");
    CHECK(state.generation() == start + 1);
    state.set_system_dark(true);
    CHECK(state.current().name == "graphite");
    CHECK(state.generation() == start + 2);
    state.set_follow_system(false);
    state.set_dark(false);
    CHECK(state.current().name == "light");
    CHECK(state.generation() == start + 3);
    // A file for the theme that is not shown changes nothing on screen.
    REQUIRE(state.load_json(R"({"base": "dark", "name": "night"})").ok());
    CHECK(state.generation() == start + 3);
    state.set_dark(true);
    CHECK(state.current().name == "night");
}
