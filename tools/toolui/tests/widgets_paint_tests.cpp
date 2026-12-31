// What paint() draws of the widgets, read in the vertices: no GPU.
#include <doctest.h>

#include <algorithm>

#include "fa/toolui/paint.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/lists.h"
#include "widgets_test_support.h"

using namespace fa::toolui;
using toolui_test::Stage;

namespace {

struct Drawn {
    IconAtlas icons;
    fa::render::UiGlyphAtlas glyphs;
    std::vector<fa::render::UiGlyphQuad> scratch;
    DrawList list;

    Drawn() { icons.attach(5); }

    void of(Stage& s) {
        glyphs.begin_frame();
        icons.begin_frame();
        list.begin({s.width, s.height, s.scale}, icons.white());
        paint(s.ui, list, icons, glyphs, scratch);
    }
    // Vertices of this colour, among those of a layer.
    int of_color(fa::Color color, Layer layer = Layer::Content) const {
        const std::uint32_t wanted = color.to_rgba8();
        const auto all = list.vertices(layer);
        return int(std::count_if(all.begin(), all.end(), [&](const auto& v) { return v.color == wanted; }));
    }
};

// Every widget in a column, all of them selected, on or filled.
void everything(Ui& ui, bool enabled) {
    const Text why = literal_text("Not now");
    button(ui, "b",
           {.name = literal_text("Snap"), .style = ButtonStyle::Toggle, .on = true, .enabled = enabled, .reason = why});
    checkbox(ui, "k", {.name = literal_text("Visible"), .value = CheckState::On, .enabled = enabled, .reason = why});
    checkbox(ui, "m", {.name = literal_text("Some"), .value = CheckState::Mixed, .enabled = enabled, .reason = why});
    toggle_switch(ui, "w", {.name = literal_text("Shadows"), .value = true, .enabled = enabled, .reason = why});
    const std::vector<Choice> two = {{"a", literal_text("A"), {}, true, {}}, {"b", literal_text("B"), {}, true, {}}};
    radio_group(ui, "r", {.name = literal_text("R"), .choices = two, .value = "a", .enabled = enabled, .reason = why});
    segmented(ui, "g", {.name = literal_text("G"), .choices = two, .value = "a", .enabled = enabled, .reason = why});
    text_field(ui, "f",
               {.name = literal_text("F"), .value = "text", .search = true, .enabled = enabled, .reason = why});
}

}  // namespace

TEST_CASE("toolui paint: amber is what is selected, and nothing that is off has it") {
    bool enabled = true;
    Stage s([&](Ui& ui) { everything(ui, enabled); });
    Drawn drawn;
    drawn.of(s);
    CHECK(drawn.list.dropped() == 0);
    CHECK(drawn.of_color(s.theme.color(ColorRole::Selected)) > 0);
    enabled = false;
    s.frame();
    drawn.of(s);
    CHECK(drawn.of_color(s.theme.color(ColorRole::Selected)) == 0);
    CHECK(drawn.of_color(s.theme.color(ColorRole::Text)) == 0);
    CHECK(drawn.of_color(s.theme.color(ColorRole::TextOff)) > 0);
}

TEST_CASE("toolui paint: a badge on a selected tile keeps the ink of its own ground") {
    struct Marked : VectorModel {
        std::string word;
        std::string mark(std::size_t) const override { return word; }
    } model;
    model.items = {{"k", "Name", std::nullopt}};
    Selection selection;
    selection.keys.insert("k");
    Stage s([&](Ui& ui) {
        GridProps props;
        props.name = literal_text("Assets");
        props.model = &model;
        props.selection = &selection;
        props.layout = toolui_test::sized(200, 200);
        grid(ui, "g", props);
    });
    Drawn drawn;
    drawn.of(s);
    const int without = drawn.of_color(s.theme.color(ColorRole::OnSelected));
    const int plain = drawn.of_color(s.theme.color(ColorRole::Text));
    CHECK(without > 0);
    model.word = "unsaved";
    model.changed();
    s.frame();
    s.frame();
    drawn.of(s);
    CHECK(drawn.of_color(s.theme.color(ColorRole::OnSelected)) == without);
    CHECK(drawn.of_color(s.theme.color(ColorRole::Text)) > plain);
}

TEST_CASE("toolui paint: the focus ring is drawn for the keyboard, and Play is the one button of its colour") {
    Stage s([&](Ui& ui) {
        button(ui, "a", {.name = literal_text("Save")});
        button(ui, "p", {.name = literal_text("Play"), .icon = Icon::Play, .style = ButtonStyle::Primary});
    });
    Drawn drawn;
    drawn.of(s);
    CHECK(drawn.of_color(s.theme.color(ColorRole::Focus)) == 0);
    CHECK(drawn.of_color(s.theme.color(ColorRole::Play)) > 0);
    CHECK(drawn.of_color(s.theme.color(ColorRole::Selected)) == 0);
    s.press(UiKey::Tab);
    drawn.of(s);
    CHECK(drawn.of_color(s.theme.color(ColorRole::Focus)) > 0);
    s.click_on("a");
    drawn.of(s);
    CHECK(drawn.of_color(s.theme.color(ColorRole::Focus)) == 0);
}

TEST_CASE("toolui paint: a field draws its selection and its caret, a scroll area its thumb") {
    Stage s([&](Ui& ui) {
        text_field(ui, "f", {.name = literal_text("F"), .value = "some words"});
        const Layout size = toolui_test::sized(200, 60);
        scroll_area(ui, "s", {.name = literal_text("S"), .layout = size}, [&] {
            for (int i = 0; i < 20; ++i) label(ui, std::to_string(i), {.text = literal_text("line")});
        });
    });
    Drawn drawn;
    drawn.of(s);
    CHECK(drawn.of_color(s.theme.color(ColorRole::Selected)) == 0);
    CHECK(drawn.of_color(s.theme.color(ColorRole::LineStrong)) > 0);  // the thumb
    s.focus("f");
    drawn.of(s);
    CHECK(drawn.of_color(s.theme.color(ColorRole::Selected)) > 0);
    CHECK(drawn.of_color(s.theme.color(ColorRole::OnSelected)) > 0);  // the selected letters
}
