// fa/scene/rich_text.h: the markup parser every text layout, measurement and `factoria validate` reads, and the project's
// "text" section.
#include <doctest.h>

#include <clocale>
#include <string>

#include "fa/core/utf8.h"
#include "fa/scene/rich_text.h"

using namespace fa;

namespace {

MarkupText parse(const std::string& s) { return parse_markup(utf8_decode(s)); }
std::string visible(const MarkupText& m) {
    std::string out;
    for (char32_t c : m.text) utf8_append(out, c);
    return out;
}

}  // namespace

TEST_CASE("markup: tags set the weight, the colour and the icons of the characters, and take no room") {
    const MarkupText m = parse("a[b]b[/b][c:good]c[c:bad]d[/c]e[/c]f[icon:fish]g");
    CHECK(m.problems.empty());
    REQUIRE(m.text.size() == 8);
    CHECK(m.text.substr(0, 6) == U"abcdef");
    CHECK(m.text[6] == kIconChar);
    CHECK(m.text[7] == U'g');
    CHECK(m.colors == std::vector<std::string>{"good", "bad"});
    CHECK(m.icons == std::vector<std::string>{"fish"});
    // weights
    CHECK_FALSE(m.attrs[0].bold);
    CHECK(m.attrs[1].bold);
    CHECK_FALSE(m.attrs[2].bold);
    // colours nest: [/c] restores the outer colour
    CHECK(m.attrs[0].color == 0);
    CHECK(m.attrs[2].color == 1);  // good
    CHECK(m.attrs[3].color == 2);  // bad
    CHECK(m.attrs[4].color == 1);  // good again
    CHECK(m.attrs[5].color == 0);
    CHECK(m.attrs[6].icon == 0);
    CHECK(m.attrs[7].icon == -1);
}

TEST_CASE("markup: a mistake never hides the sentence, and is reported with where it is") {
    // an unknown tag and a lone '[' show as written
    MarkupText unknown = parse("see [x] here");
    CHECK(visible(unknown) == "see [x] here");
    REQUIRE(unknown.problems.size() == 1);
    CHECK(unknown.problems[0].position == 4);
    CHECK(unknown.problems[0].message.find("unknown tag [x]") != std::string::npos);
    CHECK(visible(parse("a [ b")) == "a [ b");
    CHECK(parse("a [ b").problems.size() == 1);
    // '[[' is a literal bracket and no problem
    const MarkupText literal = parse("a [[b]] c");
    CHECK(visible(literal) == "a [b]] c");
    CHECK(literal.problems.empty());
    // a stray closing tag is dropped; unclosed tags are told
    CHECK(visible(parse("a[/b]b")) == "ab");
    CHECK(parse("a[/b]b").problems.size() == 1);
    CHECK(parse("a[/c]b").problems.size() == 1);
    CHECK(parse("[b]a").problems.size() == 1);
    CHECK(parse("[c:red]a").problems.size() == 1);
    CHECK_FALSE(parse("[c:]a").problems.empty());
    CHECK_FALSE(parse("[icon:]a").problems.empty());
    // the icon character is the engine's: a literal one is replaced
    const MarkupText fffc = parse("a\xEF\xBF\xBC"
                                  "b");
    CHECK(fffc.text[1] == kReplacementChar);
    CHECK(fffc.attrs[1].icon == -1);
}

TEST_CASE("markup: markup_problems checks the colours and icons against the project's style, with a suggestion") {
    // without a style only the syntax is checked
    CHECK(markup_problems("[b]x[/b] [c:red]y[/c] [c:#ff8800]z[/c] [icon:fish] [c:nope]w[/c]").empty());
    RichTextStyle style;
    style.colors["good"] = Color{0, 1, 0, 1};
    style.icons["fish"] = {"assets/atlas.png", 0, 0, 16, 16};
    CHECK(markup_problems("[c:good]x[/c] [c:red]y[/c] [icon:fish]", &style).empty());
    const auto bad = markup_problems("[c:gode]x[/c] [icon:fsh]", &style);
    REQUIRE(bad.size() == 2);
    CHECK(bad[0].find("unknown colour 'gode'") != std::string::npos);
    CHECK(bad[0].find("good") != std::string::npos);  // did you mean
    CHECK(bad[1].find("unknown icon 'fsh'") != std::string::npos);
    CHECK(bad[1].find("fish") != std::string::npos);
}

TEST_CASE("markup: markup_plain_text is what a log or a test compares") {
    CHECK(markup_plain_text("[c:good]Sold[/c] [b]3[/b] [icon:fish] [[x]") == "Sold 3 [fish] [x]");
    CHECK(markup_plain_text("plain") == "plain");
}

TEST_CASE("markup effects: every tag with and without parameters, closed, and stripped from the text") {
    const MarkupText m = parse("a[wave]b[/wave][wave:0.5,0.25,3]c[/wave][shake:0.1,5]d[/shake][pulse]e[/pulse]"
                               "[rainbow:2,0.5]f[/rainbow][fade:0.5]g[/fade]h");
    CHECK(m.problems.empty());
    CHECK(visible(m) == "abcdefgh");
    CHECK(m.attrs[0].effects == 0);
    CHECK(m.attrs[7].effects == 0);
    const auto fx = [&](std::size_t i, TextEffectKind k) {
        return m.effects[std::size_t(m.attrs[i].effects - 1)].effect[int(k)];
    };
    CHECK(fx(1, TextEffectKind::Wave).enabled);
    CHECK_FALSE(fx(1, TextEffectKind::Shake).enabled);
    CHECK(fx(1, TextEffectKind::Wave).params[0] == doctest::Approx(0.15f));  // defaults
    CHECK(fx(2, TextEffectKind::Wave).params[0] == doctest::Approx(0.5f));
    CHECK(fx(2, TextEffectKind::Wave).params[1] == doctest::Approx(0.25f));
    CHECK(fx(2, TextEffectKind::Wave).params[2] == doctest::Approx(3.0f));
    CHECK(fx(3, TextEffectKind::Shake).params[1] == doctest::Approx(5.0f));
    CHECK(fx(4, TextEffectKind::Pulse).params[0] == doctest::Approx(1.25f));
    CHECK(fx(5, TextEffectKind::Rainbow).params[1] == doctest::Approx(0.5f));
    CHECK(fx(6, TextEffectKind::Fade).params[0] == doctest::Approx(0.5f));
    CHECK(fx(6, TextEffectKind::Fade).params[1] == doctest::Approx(1.0f));  // not given: default
    CHECK(std::string(text_effect_name(TextEffectKind::Rainbow)) == "rainbow");
    CHECK(m.effect_index(0, TextEffectKind::Wave) == -1);
    CHECK(markup_plain_text("[wave]a[/wave] [shake:1,2]b[/shake] [[wave]") == "a b [wave]");
    CHECK(visible(parse("[[wave]x")) == "[wave]x");
    // the same set of effects is stored once
    const MarkupText same = parse("[wave]a[/wave] [wave]b[/wave]");
    CHECK(same.effects.size() == 2);  // two spans: two distinct sets
    const MarkupText one = parse("[wave]abc[/wave]");
    CHECK(one.effects.size() == 1);
}

TEST_CASE("markup effects: nesting combines different effects, the inner one wins for the same effect, spans index "
          "characters") {
    const MarkupText m = parse("[wave:0.3]ab[shake]cd[/shake]e[wave:0.9]fg[/wave]h[/wave]i");
    CHECK(m.problems.empty());
    REQUIRE(m.text.size() == 9);
    CHECK(m.effect_index(0, TextEffectKind::Wave) == 0);
    CHECK(m.effect_index(4, TextEffectKind::Wave) == 4);
    CHECK(m.effect_index(2, TextEffectKind::Shake) == 0);
    CHECK(m.effect_index(3, TextEffectKind::Shake) == 1);
    CHECK(m.effect_index(4, TextEffectKind::Shake) == -1);
    CHECK(m.effect_index(8, TextEffectKind::Wave) == -1);
    const auto wave = [&](std::size_t i) { return m.effects[std::size_t(m.attrs[i].effects - 1)].effect[0]; };
    CHECK(wave(2).params[0] == doctest::Approx(0.3f));  // combined with shake
    CHECK(m.effects[std::size_t(m.attrs[2].effects - 1)].effect[int(TextEffectKind::Shake)].enabled);
    CHECK(wave(5).params[0] == doctest::Approx(0.9f));  // inner wins
    CHECK(m.effect_index(5, TextEffectKind::Wave) == 0);
    CHECK(m.effect_index(6, TextEffectKind::Wave) == 1);
    CHECK(wave(7).params[0] == doctest::Approx(0.3f));  // the outer one again
    CHECK(m.effect_index(7, TextEffectKind::Wave) == 7);
    CHECK(m.spans[std::size_t(wave(0).span)].length == 8);
    CHECK(m.spans[std::size_t(wave(5).span)].length == 2);
    // an unclosed tag runs to the end and is told
    const MarkupText open = parse("a[pulse]bc");
    CHECK(open.problems.size() == 1);
    CHECK(open.spans[0].length == 2);
}

TEST_CASE("markup effects: mistakes are reported with their position, a suggestion and what the engine does") {
    MarkupText m = parse("ab[/wave]c");
    REQUIRE(m.problems.size() == 1);
    CHECK(m.problems[0].position == 2);
    CHECK_FALSE(m.problems[0].warning);
    CHECK(visible(m) == "abc");
    // a crossed closing is fine for different effects; a closing of an effect not open is a mistake
    CHECK(parse("[wave][shake]a[/wave][/shake]").problems.empty());
    CHECK(parse("[wave]a[/shake][/wave]").problems.size() == 1);
    // a number that is not one, too many numbers: an error at the tag, the defaults apply, the tag still nests
    m = parse("xx[wave:abc]y[/wave]");
    REQUIRE(m.problems.size() == 1);
    CHECK(m.problems[0].position == 2);
    CHECK_FALSE(m.problems[0].warning);
    CHECK(m.effect_index(2, TextEffectKind::Wave) == 0);
    m = parse("[shake:1,2,3]y[/shake]");
    REQUIRE(m.problems.size() == 1);
    CHECK_FALSE(m.problems[0].warning);
    CHECK_FALSE(parse("[wave:]y[/wave]").problems.empty());
    CHECK_FALSE(parse("[wave:1,,2]y[/wave]").problems.empty());
    CHECK_FALSE(parse("[wave:nan]y[/wave]").problems.empty());
    // out of range: a warning, the value clamps
    m = parse("[fade:5,100]y[/fade]");
    REQUIRE(m.problems.size() == 2);
    CHECK(m.problems[0].warning);
    CHECK(m.effects[0].effect[int(TextEffectKind::Fade)].params[0] == doctest::Approx(1.0f));
    CHECK(m.effects[0].effect[int(TextEffectKind::Fade)].params[1] == doctest::Approx(20.0f));
    // an unknown tag keeps its error, now suggesting the effects
    m = parse("a[wav]b");
    REQUIRE(m.problems.size() == 1);
    CHECK_FALSE(m.problems[0].warning);
    CHECK(m.problems[0].message.find("unknown tag [wav]") != std::string::npos);
    CHECK(m.problems[0].message.find("wave") != std::string::npos);
    CHECK(visible(m) == "a[wav]b");
    CHECK(markup_problems("[rainbo]x[/rainbo]").size() == 2);
}

TEST_CASE("text settings: colours, icons and bold fonts of the project, every mistake with its pointer") {
    const auto parse_section = [](const char* json) {
        auto j = parse_json(json, "text");
        REQUIRE(j.ok());
        return parse_text_settings(j.value());
    };
    const TextSettingsParse good = parse_section(R"({
        "colors": {"good": "#80dc80", "bad": [1, 0.48, 0.42, 1], "alias": "orange"},
        "icons": {"fish": {"texture": "assets/atlas.png", "region": [0, 32, 24, 24]}},
        "fonts": {"assets/fonts/Body.ttf": {"bold": "assets/fonts/Body-Bold.ttf"}, "": {"bold": "assets/fonts/Ui-Bold.ttf"}}})");
    CHECK(good.ok());
    CHECK(good.warnings.empty());
    CHECK(good.style.colors.size() == 3);
    CHECK(good.style.colors.at("good").g == doctest::Approx(0xdc / 255.0f));
    CHECK(good.style.icons.at("fish") == RichIcon{"assets/atlas.png", 0, 32, 24, 24});
    CHECK(good.style.boldFonts.at("assets/fonts/Body.ttf") == "assets/fonts/Body-Bold.ttf");
    CHECK(good.style.boldFonts.at("") == "assets/fonts/Ui-Bold.ttf");

    CHECK(parse_text_settings(Json()).ok());  // absent = empty
    CHECK(parse_text_settings(Json()).style.empty());

    const TextSettingsParse bad = parse_section(R"({
        "colors": {"good": 12, "bad name": "#fff"},
        "icons": {"fish": {"texture": "assets/atlas.png"}, "coin": {"texture": "assets/atlas.png", "region": [0, 0, 0, 5]}, "gem": 3},
        "fonts": {"a.ttf": {"bold": 7}, "b.ttf": {}},
        "colours": {}})");
    CHECK_FALSE(bad.ok());
    const auto has_pointer = [&](const std::string& p) {
        for (const TextSettingsIssue& i : bad.issues)
            if (i.pointer == p) return true;
        return false;
    };
    CHECK(has_pointer("/text/colors/good"));
    CHECK(has_pointer("/text/colors/bad name"));
    CHECK(has_pointer("/text/icons/fish"));         // no region
    CHECK(has_pointer("/text/icons/coin/region"));  // zero width
    CHECK(has_pointer("/text/icons/gem"));
    CHECK(has_pointer("/text/fonts/a.ttf/bold"));
    CHECK(has_pointer("/text/fonts/b.ttf"));
    for (const TextSettingsIssue& i : bad.issues) {
        CHECK_FALSE(i.message.empty());
        CHECK_FALSE(i.hint.empty());
    }
    // a typo in a key is a warning with a suggestion
    REQUIRE(bad.warnings.size() == 1);
    CHECK(bad.warnings[0].pointer == "/text/colours");
    CHECK(bad.warnings[0].message.find("colors") != std::string::npos);
    // a path outside the project is refused
    CHECK_FALSE(parse_section(R"({"fonts": {"": {"bold": "/etc/x.ttf"}}})").ok());
    CHECK_FALSE(parse_section(R"([1, 2])").ok());
}

TEST_CASE("text settings: rich_color reads the project's names first, then built-in names and hex") {
    RichTextStyle style;
    style.colors["red"] = Color{0.5f, 0, 0, 1};  // the project may redefine a built-in name
    Color c;
    REQUIRE(rich_color(style, "red", c));
    CHECK(c.r == doctest::Approx(0.5f));
    REQUIRE(rich_color(style, "#00ff00", c));
    CHECK(c.g == doctest::Approx(1.0f));
    CHECK_FALSE(rich_color(style, "no-such-colour", c));
}

TEST_CASE("markup effects: the parameters are read in the C locale's way whatever the process locale is") {
    // A comma-decimal locale makes strtod stop at the point of "0.2"; the parser reads its own numbers.
    const char* current = std::setlocale(LC_NUMERIC, nullptr);
    const std::string old = current ? current : "C";
    bool switched = false;
    for (const char* name : {"de_DE.UTF-8", "de_DE.utf8", "fr_FR.UTF-8", "German_Germany.1252"})
        if (std::setlocale(LC_NUMERIC, name)) {
            switched = true;
            break;
        }
    if (!switched) MESSAGE("locale not installed: the parameters are checked in the C locale only");
    const MarkupText m = parse("[wave:0.2,0.1,1.5]a[/wave][fade:0.5]b[/fade]");
    std::setlocale(LC_NUMERIC, old.c_str());
    CHECK(m.problems.empty());
    const TextEffectParams& w = m.effects[std::size_t(m.attrs[0].effects - 1)].effect[int(TextEffectKind::Wave)];
    CHECK(w.params[0] == doctest::Approx(0.2f));
    CHECK(w.params[1] == doctest::Approx(0.1f));
    CHECK(w.params[2] == doctest::Approx(1.5f));
    const TextEffectParams& f = m.effects[std::size_t(m.attrs[1].effects - 1)].effect[int(TextEffectKind::Fade)];
    CHECK(f.params[0] == doctest::Approx(0.5f));
    CHECK(parse("[wave:1,0.5]a[/wave]").problems.empty());  // a comma separates parameters, in any locale
}
