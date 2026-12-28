// The object an edit is of (Ui::edit_target): a widget declared with another one gives up what was being done in it,
// and the cancel is the old object's.
#include <map>
#include <string>
#include <vector>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/canvas.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/pickers.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

// "target phase value" of each step of the edits made since the last call, one per line.
std::string steps(Ui& ui) {
    std::string out;
    for (const Edit& edit : ui.take_edits())
        out += edit.target + " " + std::string(edit_phase_name(edit.phase)) + " " + edit.value.dump() + "\n";
    return out;
}

// An inspector of two things, "a" and "b": one number and one text of whichever is selected.
struct Inspector {
    std::string selected = "a";
    std::map<std::string, double> speed{{"a", 1.0}, {"b", 100.0}};
    std::map<std::string, std::string> name{{"a", "Door"}, {"b", "Lamp"}};
    Stage stage;

    Inspector()
        : stage([this](Ui& ui) {
              ui.edit_target(selected);
              NumberFieldProps number;
              number.name = literal_text("Speed");
              number.value = speed.at(selected);
              number.layout.width = 120;
              const auto moved = number_field(ui, "speed", number);
              if (moved.changed) speed[selected] = moved.value;
              TextFieldProps text;
              text.name = literal_text("Name");
              text.value = name.at(selected);
              text.layout.width = 160;
              const TextFieldResult typed = text_field(ui, "name", text);
              if (typed.changed) name[selected] = typed.value;
          }) {}
};

}  // namespace

TEST_CASE("edit targets: a selection that changes in the middle of a drag cancels the edit of the first one") {
    Inspector in;
    Ui& ui = in.stage.ui;
    const Vec2 at = middle(in.stage, "speed");
    ui.feed(InputEvent::move(at.x, at.y));
    ui.feed(InputEvent::down(at.x, at.y));
    in.stage.frame();
    ui.feed(InputEvent::move(at.x + 40.0f, at.y));
    in.stage.frame();
    REQUIRE(in.speed["a"] != 1.0);
    CHECK(steps(ui).starts_with("a begin 1.0\na change "));

    in.selected = "b";
    ui.feed(InputEvent::move(at.x + 80.0f, at.y));  // moved on, before the build that shows the other
    in.stage.frame();
    CHECK(steps(ui) == "a cancel 1.0\n");
    ui.feed(InputEvent::move(at.x + 120.0f, at.y));
    in.stage.frame();
    ui.feed(InputEvent::up(at.x + 120.0f, at.y));
    in.stage.frame();
    in.stage.frame();
    CHECK(steps(ui) == "");
    CHECK(in.speed["b"] == 100.0);

    // The next drag is the second one's.
    in.stage.drag(at, {at.x + 40.0f, at.y});
    const std::string after = steps(ui);
    CHECK(after.starts_with("b begin 100.0\n"));
    CHECK(after.find("b commit ") != std::string::npos);
    CHECK(in.speed["b"] != 100.0);
}

TEST_CASE("edit targets: a typed value and the keys that came with the change of selection are the first one's") {
    Inspector in;
    Ui& ui = in.stage.ui;
    in.stage.focus("name");
    in.stage.press(UiKey::A, in.stage.mod());
    in.stage.type("Gate");
    CHECK(steps(ui) == "a begin \"Door\"\na change \"Gate\"\n");
    CHECK(in.name["a"] == "Gate");

    in.selected = "b";
    in.stage.type("x");  // typed while "a" was still on screen
    CHECK(steps(ui) == "a cancel \"Door\"\n");
    CHECK(in.name["b"] == "Lamp");
    in.stage.frame();
    in.stage.press(UiKey::Z, in.stage.mod());  // nothing of "a" is left to undo
    CHECK(in.name["b"] == "Lamp");
    CHECK(steps(ui) == "");
}

TEST_CASE("edit targets: a rename of a list is given up, and a picker closes") {
    std::string shown = "a";
    VectorModel model({{.key = "k0", .text = "Row 0"}, {.key = "k1", .text = "Row 1"}});
    Selection selection;
    int renames = 0;
    Color tint{1.0f, 0.5f, 0.0f, 1.0f};
    Stage s([&](Ui& ui) {
        ui.edit_target(shown);
        ListProps props;
        props.name = literal_text("Things");
        props.model = &model;
        props.selection = &selection;
        props.renamable = true;
        props.layout = sized(200, 120);
        if (list(ui, "l", props).renamed) ++renames;
        ColorFieldProps color;
        color.name = literal_text("Tint");
        color.value = tint;
        const ColorFieldResult picked = color_field(ui, "tint", color);
        if (picked.changed) tint = picked.value;
    });
    s.frame();
    s.click_on("l/view/rows/k1");
    s.press(UiKey::F2);
    s.frame();
    s.type("Gate");
    s.ui.take_edits();
    shown = "b";
    s.press(UiKey::Enter);
    s.frame();
    CHECK(steps(s.ui) == "a cancel \"Row 1\"\n");
    CHECK(renames == 0);
    CHECK_FALSE(s.has("l/view/rows/k1/rename"));

    s.click_on("tint");
    s.frame();
    REQUIRE(s.has("tint-picker/square"));
    s.focus("tint-picker/square");
    s.press(UiKey::Left);
    CHECK(steps(s.ui).starts_with("b begin "));
    shown = "c";
    s.frame();
    s.frame();
    const std::string given = steps(s.ui);
    CHECK(given.starts_with("b cancel "));
    CHECK(given.find('\n') == given.size() - 1);
    CHECK_FALSE(s.has("tint-picker/square"));
}

TEST_CASE("edit targets: a move on a canvas is cancelled, and a node of a tree from data says its target") {
    std::string shown = "a";
    VectorCanvasModel canvas({{.key = "box", .rect = {0.0, 0.0, 40.0, 40.0}}});
    std::vector<CanvasMove> moves;
    CanvasView view;
    Stage s([&](Ui& ui) {
        ui.edit_target(shown);
        CanvasViewProps props;
        props.name = literal_text("Board");
        props.model = &canvas;
        props.view = &view;
        props.layout = sized(300, 200);
        const CanvasViewResult on = canvas_view(ui, "c", props);
        if (on.move) moves.push_back(*on.move);
    });
    s.frame();
    const Rect r = s.at("c").rect;
    const Vec2 p = canvas_transform(view, {r.w, r.h}, s.scale, false).to_px(CanvasPoint{20.0, 20.0});
    s.ui.feed(InputEvent::move(r.x + p.x, r.y + p.y));
    s.ui.feed(InputEvent::down(r.x + p.x, r.y + p.y));
    s.frame();
    s.ui.feed(InputEvent::move(r.x + p.x + 30.0f, r.y + p.y));
    s.frame();
    REQUIRE(moves.size() == 1);
    CHECK(moves[0].target == "a");
    shown = "b";
    s.ui.feed(InputEvent::move(r.x + p.x + 60.0f, r.y + p.y));
    s.frame();
    REQUIRE(moves.size() == 2);
    CHECK(moves[1].cancelled);
    CHECK(moves[1].target == "a");
    CHECK(moves[1].keys == std::vector<std::string>{"box"});
    s.ui.feed(InputEvent::up(r.x + p.x + 60.0f, r.y + p.y));
    s.frame();
    CHECK(moves.size() == 2);

    Window w;
    const Json tree = Json::parse(R"({"kind": "column", "id": "col", "children": [
        {"kind": "checkbox", "id": "on", "name": "On", "props": {"target": "e7"}},
        {"kind": "checkbox", "id": "off", "name": "Off"}]})");
    const auto build = [&] { w.build([&](Ui& ui) { build_from_data(ui, tree); }); };
    build();
    build();
    for (const char* id : {"col/on", "col/off"}) {
        click(w, id);
        build();
    }
    const std::vector<UiEvent> events = w.ui.take_events();
    int of_e7 = 0, of_none = 0;
    for (const UiEvent& e : events) {
        if (e.event != "commit") continue;
        (e.target.empty() ? of_none : of_e7) += 1;
        CHECK((e.target.empty() || (e.target == "e7" && e.id == "test/col/on")));
    }
    CHECK(of_e7 == 1);
    CHECK(of_none == 1);
}

TEST_CASE("a click that takes the keyboard from a text field, both in one frame: the field tells its text first") {
    std::string selected = "a", written, order;
    int clicks = 0;
    // The button is declared before the field and selects another object, whose field is another one.
    Stage stage([&](Ui& ui) {
        ui.edit_target(selected);
        ButtonProps other;
        other.name = literal_text("Other");
        if (button(ui, "other", other).clicked) {
            ++clicks;
            order += "click ";
            selected = "b";
            ui.invalidate();
        }
        TextFieldProps text;
        text.name = literal_text("Name");
        text.value = "Door";
        text.layout.width = 120;
        const auto typed = text_field(ui, "name-" + selected, text);
        if (typed.committed) {
            order += "text ";
            written = selected + ":" + typed.value;
        }
    });
    stage.focus("name-a");
    stage.type("Gate");
    click(stage, "other", 1.0);  // move, press and release before one build
    stage.ui.feed(InputEvent::move(1.0f, 1.0f, 1.0));
    for (int i = 0; i < 3; ++i) stage.frame();
    CHECK(clicks == 1);
    CHECK(order == "text click ");
    CHECK(written.starts_with("a:"));
    CHECK(written.find("Gate") != std::string::npos);
    CHECK(selected == "b");
    CHECK(stage.ui.pressed().empty());
    // With no text field left behind, a click is told by the next build as ever.
    click(stage, "other", 3.0);
    stage.frame();
    CHECK(clicks == 2);
    // A second press does not wait for the release that is held: the two of one build are one press, as ever.
    selected = "a";
    stage.frame();
    stage.focus("name-a");
    click(stage, "other", 6.0);
    click(stage, "other", 9.0);
    for (int i = 0; i < 3; ++i) stage.frame();
    CHECK(clicks == 3);
    CHECK(stage.ui.pressed().empty());
}
