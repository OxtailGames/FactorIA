// The registry's actions: they go the way of a person's events, so what a person cannot do they cannot either.
#include <string>

#include "input_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

struct Panel {
    bool dialog = false;
    bool cover = false;
    void operator()(Ui& ui) const {
        ui.column("panel");
        ui.leaf("save", button());
        NodeDesc off = button();
        off.enabled = false;
        off.reason = literal_text("Nothing to delete.");
        ui.leaf("delete", off);
        ui.leaf("name", field());
        ui.scroll("list", sized(100, 40));
        for (int i = 0; i < 5; ++i) ui.leaf("row" + std::to_string(i), button());
        ui.close();
        NodeDesc hidden = button();
        hidden.shown = false;
        ui.leaf("hidden", hidden);
        ui.leaf("label", box(100, 20));
        ui.close();
        if (cover) {
            NodeDesc d = box(200, 30);
            d.overlay = Overlay{};
            d.overlay->rect = Rect{0, 0, 200, 0};
            ui.leaf("toast", d);
        }
        if (dialog) {
            NodeDesc d;
            d.role = Role::Dialog;
            d.overlay = Overlay{};
            d.overlay->side = Side::Center;
            d.input.modal = true;
            d.input.dismiss = Dismiss::Escape;
            ui.open("dialog", d);
            ui.leaf("ok", button());
            ui.close();
        }
    }
};

std::string why(const Result<InputResult>& r) { return r ? std::string() : r.error().message; }

}  // namespace

TEST_CASE("toolui actions: press, type and set reach the node as events do") {
    Window w;
    Panel panel;
    w.build(panel);
    REQUIRE(w.ui.errors().empty());
    REQUIRE(registry_press(w.ui, "test/panel/save"));
    CHECK(w.ui.response("test/panel/save").clicks == 1);
    CHECK_FALSE(w.ui.response("test/panel/save").doubleClicked);
    w.build(panel);
    // Two presses of the registry are two gestures, one of two times is a double click.
    REQUIRE(registry_press(w.ui, "test/panel/save"));
    CHECK_FALSE(w.ui.response("test/panel/save").doubleClicked);
    REQUIRE(registry_press(w.ui, "test/panel/save", PointerButton::Primary, 2));
    CHECK(w.ui.response("test/panel/save").doubleClicked);
    w.build(panel);

    REQUIRE(registry_type(w.ui, "test/panel/name", "hi"));
    CHECK(w.ui.focus() == "test/panel/name");
    Response r = w.ui.response("test/panel/name");
    REQUIRE(r.input.size() == 1);
    CHECK(r.input[0].text == "hi");
    w.build(panel);
    REQUIRE(registry_set(w.ui, "test/panel/name", "other"));
    r = w.ui.response("test/panel/name");
    REQUIRE(r.setValue);
    CHECK(*r.setValue == "other");

    const Json node = registry_find(w.ui, "test/panel/name");
    CHECK(node["actions"] == Json({"type", "set"}));
    CHECK(registry_find(w.ui, "test/panel/save")["actions"] == Json({"press"}));
    CHECK_FALSE(registry_find(w.ui, "test/panel/delete").contains("actions"));
}

TEST_CASE("toolui actions: what a person cannot do, they refuse and say why") {
    Window w;
    Panel panel;
    w.build(panel);
    CHECK(why(registry_press(w.ui, "test/panel/sav")).find("no such widget") != std::string::npos);
    CHECK(registry_press(w.ui, "test/panel/sav").error().hint.find("test/panel/save") != std::string::npos);
    CHECK(why(registry_press(w.ui, "test/panel/delete")).find("it is off: Nothing to delete.") != std::string::npos);
    CHECK(why(registry_press(w.ui, "test/panel/hidden")).find("hidden") != std::string::npos);
    CHECK(why(registry_press(w.ui, "test/panel/label")).find("does nothing") != std::string::npos);
    CHECK(why(registry_press(w.ui, "test/panel/save", PointerButton::Secondary)).find("context menu") !=
          std::string::npos);
    CHECK(why(registry_type(w.ui, "test/panel/save", "x")).find("takes no text") != std::string::npos);
    CHECK(why(registry_set(w.ui, "test/panel/save", 1)).find("takes no value") != std::string::npos);
    CHECK(why(registry_press(w.ui, "test/panel/list/row4")).find("cannot be seen") != std::string::npos);
    CHECK(w.ui.response("test/panel/save").clicks == 0);

    REQUIRE(registry_scroll_to(w.ui, "test/panel/list/row4"));
    w.build(panel);
    REQUIRE(registry_press(w.ui, "test/panel/list/row4"));
    CHECK(w.ui.response("test/panel/list/row4").clicks == 1);

    panel.cover = true;
    w.build(panel);
    CHECK(why(registry_press(w.ui, "test/panel/save")).find("covered by 'test/toast'") != std::string::npos);
    CHECK(registry_press(w.ui, "test/panel/name"));  // below what covers the first ones

    panel.cover = false;
    panel.dialog = true;
    w.build(panel);
    CHECK(why(registry_press(w.ui, "test/panel/save")).find("the dialog 'test/dialog' is open") != std::string::npos);
    CHECK(why(registry_type(w.ui, "test/panel/name", "x")).find("the dialog 'test/dialog' is open") !=
          std::string::npos);
    CHECK(why(registry_set(w.ui, "test/panel/name", "x")).find("the dialog 'test/dialog' is open") !=
          std::string::npos);
    CHECK_FALSE(registry_press(w.ui, "test/panel/save"));
    CHECK(w.ui.response("test/panel/save").clicks == 0);
    CHECK(registry_press(w.ui, "test/dialog/ok"));
}

TEST_CASE("toolui actions: a press that would only close a menu is refused") {
    Window w;
    const auto declare = [](Ui& ui) {
        ui.leaf("save", button());
        NodeDesc menu = box(100, 40);
        menu.overlay = Overlay{};
        menu.overlay->rect = Rect{300, 300, 0, 0};
        menu.input.dismiss = Dismiss::Swallow;
        ui.open("menu", menu);
        ui.leaf("item", button());
        ui.close();
    };
    w.build(declare);
    CHECK(why(registry_press(w.ui, "test/save")).find("only closes 'test/menu'") != std::string::npos);
    CHECK_FALSE(w.ui.response("test/menu").dismissed);
    CHECK(registry_press(w.ui, "test/menu/item"));
}

TEST_CASE("toolui actions: a tab is pressed beside what is on it, and not while the pointer is held") {
    Window w;
    const auto declare = [](Ui& ui) {
        NodeDesc tab = button(100, 20);
        tab.layout.direction = Direction::Row;
        tab.layout.justify = Justify::Center;
        ui.open("tab", tab);
        ui.leaf("close", button(20, 20));
        ui.close();
    };
    w.build(declare);
    REQUIRE(registry_press(w.ui, "test/tab"));
    CHECK(w.ui.response("test/tab").clicks == 1);
    CHECK(w.ui.response("test/tab/close").clicks == 0);
    w.build(declare);
    w.ui.feed(InputEvent::down(5, 5));
    CHECK(why(registry_press(w.ui, "test/tab")).find("held down") != std::string::npos);
}

TEST_CASE("toolui actions: scrolling to what would stay out of sight is an error that says what cuts it off") {
    Window w;
    const auto out_of_window = [](Ui& ui) {
        ui.column("panel", sized(100, 900));
        ui.leaf("gap", box(100, 700));
        ui.scroll("list", sized(100, 40));
        ui.leaf("row", button());
        ui.close();
        ui.close();
    };
    w.build(out_of_window);
    Result<void> r = registry_scroll_to(w.ui, "test/panel/list/row");
    REQUIRE_FALSE(r);
    CHECK(r.error().message.find("'test' cuts it off") != std::string::npos);

    const auto clipped_box = [](Ui& ui) {
        ui.scroll("area", sized(100, 100));
        ui.column("frame", sized(100, 20));
        ui.leaf("first", button());
        ui.leaf("second", button());
        ui.close();
        ui.close();
    };
    w.build(clipped_box);
    CHECK(registry_scroll_to(w.ui, "test/area/frame/first"));
    r = registry_scroll_to(w.ui, "test/area/frame/second");
    REQUIRE_FALSE(r);
    CHECK(r.error().message.find("'test/area/frame' cuts it off") != std::string::npos);

    // An overlay declared in a scroll area is not moved by it.
    const auto popup = [](Ui& ui) {
        ui.scroll("area", sized(100, 100));
        NodeDesc d = box(100, 20);
        d.overlay = Overlay{};
        d.overlay->rect = Rect{300, 300, 0, 0};
        ui.open("popup", d);
        ui.leaf("first", button());
        ui.leaf("second", button());
        ui.close();
        ui.close();
    };
    w.build(popup);
    CHECK(registry_scroll_to(w.ui, "test/area/popup/first"));
    r = registry_scroll_to(w.ui, "test/area/popup/second");
    REQUIRE_FALSE(r);
    CHECK(r.error().message.find("'test/area/popup' cuts it off") != std::string::npos);
}
