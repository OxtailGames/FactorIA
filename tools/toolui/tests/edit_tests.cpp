// The steps of an edit (the host's Undo) and the events of trees that came from data.
#include <string>
#include <vector>

#include "input_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

std::string steps(const std::vector<Edit>& edits) {
    std::string out;
    for (const Edit& e : edits) out += e.id + " " + std::string(edit_phase_name(e.phase)) + " " + e.value.dump() + "; ";
    return out;
}

// A slider as a widget would write it: a drag of the handle is one step of Undo.
struct Slider {
    double value = 10.0;
    bool shown = true;

    void operator()(Ui& ui) {
        if (!shown) return;
        const std::string id = ui.child_id("volume");
        const Response r = ui.response(id);
        NodeDesc d = box(100, 20);
        d.role = Role::Slider;
        d.input.click = d.input.focus = d.input.drag = true;
        if (r.dragStarted) ui.edit_begin(id, value);
        if (r.dragging || r.dragEnded) value = 10.0 + r.dragTotal.x;
        if (r.dragging) ui.edit_change(id, value);
        if (r.dragEnded) ui.edit_commit(id, value);
        if (r.dragCancelled) {
            ui.edit_cancel(id);
            value = 10.0;
        }
        d.value = value;
        ui.leaf("volume", d);
    }
};

}  // namespace

TEST_CASE("toolui edits: a drag is one step, a change replaces the one before it") {
    Window w;
    Slider slider;
    const auto declare = [&](Ui& ui) { slider(ui); };
    w.build(declare);
    w.ui.feed(InputEvent::down(10, 10));
    w.ui.feed(InputEvent::move(30, 10));
    w.build(declare);
    w.ui.feed(InputEvent::move(40, 10));
    w.build(declare);
    w.ui.feed(InputEvent::move(50, 10));
    w.build(declare);
    w.ui.feed(InputEvent::up(50, 10));
    w.build(declare);
    CHECK(steps(w.ui.take_edits()) == "test/volume begin 10.0; test/volume change 50.0; test/volume commit 50.0; ");
    CHECK(w.ui.take_edits().empty());
    CHECK(w.ui.take_events().empty());  // not a tree from data

    slider.value = 10.0;
    w.ui.feed(InputEvent::down(10, 10, 5));
    w.ui.feed(InputEvent::move(30, 10, 5));
    w.build(declare);
    CHECK(w.ui.editing("test/volume"));
    key(w, UiKey::Escape);
    w.build(declare);
    CHECK_FALSE(w.ui.editing("test/volume"));
    CHECK(steps(w.ui.take_edits()) == "test/volume begin 10.0; test/volume change 30.0; test/volume cancel 10.0; ");
}

TEST_CASE("toolui edits: one step at once, what makes no sense does nothing, what goes away is committed") {
    Window w;
    Slider slider;
    const auto declare = [&](Ui& ui) { slider(ui); };
    w.build(declare);
    w.ui.edit_change("test/volume", 1);
    w.ui.edit_commit("test/volume", 1);
    w.ui.edit_cancel("test/volume");
    CHECK(w.ui.take_edits().empty());
    w.ui.edit_set("test/volume", false, true);
    CHECK(steps(w.ui.take_edits()) == "test/volume begin false; test/volume commit true; ");
    w.ui.edit_begin("test/volume", 1);
    w.ui.edit_begin("test/volume", 2);
    w.ui.edit_change("test/volume", 1);  // no change
    w.ui.edit_change("test/volume", 3);
    slider.shown = false;
    w.build(declare);
    CHECK(steps(w.ui.take_edits()) == "test/volume begin 1; test/volume change 3; test/volume commit 3; ");
    CHECK_FALSE(w.ui.editing("test/volume"));
}

TEST_CASE("toolui events: what the nodes of a tree from data did") {
    KindTable kinds = KindTable::core();
    KindSpec press;
    press.name = "push";
    press.role = Role::Button;
    press.apply = [](const Props&, NodeDesc& desc) {
        desc.layout.width = 100;
        desc.layout.height = 20;
        desc.input.click = desc.input.focus = desc.input.set = desc.input.context = true;
    };
    kinds.add(press);
    press.name = "pick";
    press.role = Role::ListItem;
    kinds.add(press);
    const Json tree = Json::parse(R"({"kind": "column", "id": "panel", "children": [
        {"kind": "push", "id": "save"}, {"kind": "push", "id": "load"}, {"kind": "pick", "id": "row"}]})");
    Window w;
    const auto declare = [&](Ui& ui) {
        build_from_data(ui, tree, kinds);
        ui.leaf("code", button());
    };
    w.build(declare);
    REQUIRE(w.ui.errors().empty());
    click(w, "code");
    CHECK(w.ui.take_events().empty());
    click(w, "panel/load", 1);
    REQUIRE(registry_set(w.ui, "test/panel/save", 3));
    w.ui.edit_set("test/panel/save", 1, 2);
    CHECK(events_json(w.ui.take_events()).dump() ==
          R"([{"id":"test/panel/load","event":"press"},{"id":"test/panel/save","event":"set","value":3},)"
          R"({"id":"test/panel/save","event":"begin","value":1},{"id":"test/panel/save","event":"commit","value":2}])");
    CHECK(w.ui.take_events().empty());
    // A double click on a button is its two presses; on anything else it is said too.
    click(w, "panel/load", 1.5);
    click(w, "panel/load", 1.6);
    CHECK(events_json(w.ui.take_events()).dump() ==
          R"([{"id":"test/panel/load","event":"press"},{"id":"test/panel/load","event":"press"}])");
    CHECK(w.ui.response("test/panel/load").doubleClicked);
    w.build(declare);
    click(w, "panel/row", 4.0);
    click(w, "panel/row", 4.1);
    CHECK(events_json(w.ui.take_events()).dump().find(R"("event":"doubleClick")") != std::string::npos);
    // A queue nobody empties does not grow without end.
    for (int i = 0; i < 5000; ++i) click(w, "panel/load", 2.0 + i);
    CHECK(w.ui.take_events().size() == 4096);
}
