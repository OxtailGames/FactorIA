// The UI in the world: widgets under a WorldCanvas and the pointers on them (docs/UI_WORLD.md).
#include <doctest.h>

#include <string>
#include <vector>

#include "fa/scene/ui_rect.h"
#include "fa/scene/world_canvas.h"
#include "fa/ui/ui.h"

using namespace fa;

#include "ui_fixture.h"

namespace {
using fa_ui_test::V;

// A canvas of 500 x 300 pixels at the origin, facing +Z, and a mouse ray that comes straight at it: the screen point
// (x, y) reaches the canvas pixel (x, y).
struct CanvasUi : fa_ui_test::Ui {
    Entity canvas;
    float blockedAt = 1.0e9f;
    CanvasUi() {
        canvas = w.create("canvas", "canvas");
        w.add<WorldCanvas>(canvas).size = {0.5f, 0.3f};
        ui.set_canvas_ray([this](Vec2 s) -> std::optional<UiCanvasRay> {
            return UiCanvasRay{{(s.x - 250.0f) / 1000.0f, (150.0f - s.y) / 1000.0f, 1.0f}, {0, 0, -1}, blockedAt};
        });
    }
    Entity on_canvas(const char* id, Vec2 pos, Vec2 size = {100, 40}, Entity parent = kNullEntity) {
        return button(id, pos, size, parent ? parent : canvas);
    }
    // "name:id@pointer=value" of the events since the last call ("" pointer: a screen event).
    std::vector<std::string> pointer_events() {
        std::vector<std::string> out;
        for (const GameEvent& e : w.events().game) {
            std::string s =
                e.name + ":" + (e.data["id"].is_null() ? std::string("null") : e.data["id"].get<std::string>());
            if (e.data.contains("pointer")) s += "@" + e.data["pointer"].get<std::string>();
            if (e.data.contains("value")) s += "=" + e.data["value"].dump();
            out.push_back(s);
        }
        w.events().game.clear();
        return out;
    }
    void point(std::vector<UiCanvasPointer> pointers) {
        ui.set_canvas_pointers(std::move(pointers));
        frame();
    }
    UiCanvasPointer hand(const char* name, Vec2 px, bool down) { return {name, canvas, px, down, 0.0f}; }
};

bool has(const std::vector<std::string>& v, const char* s) {
    for (const std::string& e : v)
        if (e == s) return true;
    return false;
}
}  // namespace

TEST_CASE("canvas ui: the mouse presses a button in the world") {
    CanvasUi t;
    const Entity b = t.on_canvas("b", {20, 20});
    t.ui.layout(t.w, t.design, {});
    CHECK(ui_canvas_widget_at(t.w, t.canvas, {30, 30}) == b);
    CHECK(ui_widget_at(t.w, t.design, {30, 30}) == kNullEntity);  // not a screen widget
    t.in.on_mouse_move({30, 30});
    t.frame();
    CHECK(t.ui.pointer_over_ui());
    CHECK(t.ui.mouse_canvas() == t.canvas);
    CHECK(t.w.get<Button>(b)->hovered);
    t.click({30, 30});
    CHECK(has(t.pointer_events(), "ui.click:b@mouse"));
    CHECK(t.ui.focused() == b);
    // Off the panel: no hover any more.
    t.in.on_mouse_move({600, 30});
    t.frame();
    CHECK_FALSE(t.w.get<Button>(b)->hovered);
    CHECK(t.ui.mouse_canvas() == kNullEntity);
    CHECK_FALSE(t.ui.pointer_over_ui());
}

TEST_CASE("canvas ui: a button held from elsewhere presses nothing, and a release off the button does not click") {
    CanvasUi t;
    t.on_canvas("b", {20, 20});
    t.in.on_mouse_move({600, 30});
    t.in.on_mouse_button(MouseButton::Left, true);
    t.frame();
    t.in.on_mouse_move({30, 30});
    t.frame();
    t.in.on_mouse_button(MouseButton::Left, false);
    t.frame();
    CHECK_FALSE(has(t.pointer_events(), "ui.click:b@mouse"));
    t.in.on_mouse_button(MouseButton::Left, true);
    t.frame();
    t.in.on_mouse_move({400, 200});
    t.frame();
    t.in.on_mouse_button(MouseButton::Left, false);
    t.frame();
    CHECK_FALSE(has(t.pointer_events(), "ui.click:b@mouse"));
}

TEST_CASE("canvas ui: something solid in front and screen widgets take the mouse first") {
    CanvasUi t;
    t.on_canvas("b", {20, 20});
    t.blockedAt = 0.5f;  // a wall half way to the panel, which is 1 m along the ray
    t.click({30, 30});
    CHECK_FALSE(has(t.pointer_events(), "ui.click:b@mouse"));
    t.w.get<WorldCanvas>(t.canvas)->onTop = true;
    t.click({30, 30});
    CHECK(has(t.pointer_events(), "ui.click:b@mouse"));
    t.button("hud", {0, 0}, {60, 60});  // a screen button over the same point
    t.click({30, 30});
    const std::vector<std::string> events = t.pointer_events();
    CHECK(has(events, "ui.click:hud"));
    CHECK_FALSE(has(events, "ui.click:b@mouse"));
}

TEST_CASE("canvas ui: two hands press two buttons at once") {
    CanvasUi t;
    const Entity a = t.on_canvas("a", {20, 20}), b = t.on_canvas("b", {200, 20});
    t.point({t.hand("left", {30, 30}, false), t.hand("right", {210, 30}, false)});
    CHECK(t.w.get<Button>(a)->hovered);
    CHECK(t.w.get<Button>(b)->hovered);
    t.point({t.hand("left", {30, 30}, true), t.hand("right", {210, 30}, false)});
    t.point({t.hand("left", {30, 30}, true), t.hand("right", {210, 30}, true)});
    CHECK(t.w.get<Button>(a)->pressed);
    CHECK(t.w.get<Button>(b)->pressed);
    CHECK(t.ui.canvas_pressed("right") == t.canvas);
    t.point({t.hand("left", {30, 30}, false), t.hand("right", {210, 30}, true)});
    CHECK(has(t.pointer_events(), "ui.click:a@left"));
    CHECK(t.w.get<Button>(b)->pressed);
    t.point({t.hand("left", {30, 30}, false), t.hand("right", {210, 30}, false)});
    CHECK(has(t.pointer_events(), "ui.click:b@right"));
    // A pointer that goes away lets its press go without a click.
    t.point({t.hand("left", {30, 30}, true)});
    t.point({});
    CHECK_FALSE(t.w.get<Button>(a)->pressed);
    CHECK_FALSE(has(t.pointer_events(), "ui.click:a@left"));
}

TEST_CASE("canvas ui: dragging a list scrolls it and does not press") {
    CanvasUi t;
    const Entity list = t.add<ScrollList>("list", {0, 0}, {200, 100}, t.canvas);
    std::vector<Entity> rows;
    for (int i = 0; i < 6; ++i)
        rows.push_back(t.on_canvas(("row" + std::to_string(i)).c_str(), {0, float(i) * 40}, {200, 40}, list));
    t.point({t.hand("right", {50, 90}, false)});
    t.point({t.hand("right", {50, 90}, true)});
    t.point({t.hand("right", {50, 60}, true)});
    t.point({t.hand("right", {50, 30}, true)});
    CHECK(t.w.get<ScrollList>(list)->scroll == doctest::Approx(60.0f));
    t.point({t.hand("right", {50, 30}, false)});
    for (const std::string& e : t.pointer_events()) CHECK(e.rfind("ui.click", 0) != 0);
    // The stick (or a wheel) scrolls too.
    UiCanvasPointer stick = t.hand("right", {50, 30}, false);
    stick.scroll = 1.0f;
    const float before = t.w.get<ScrollList>(list)->scroll;
    t.point({stick});
    CHECK(t.w.get<ScrollList>(list)->scroll < before);
}

TEST_CASE("canvas ui: a slider follows its pointer") {
    CanvasUi t;
    const Entity s = t.add<Slider>("s", {100, 100}, {200, 20}, t.canvas);
    t.point({t.hand("left", {110, 110}, false)});
    t.point({t.hand("left", {200, 110}, true)});
    CHECK(t.w.get<Slider>(s)->value == doctest::Approx(0.5f).epsilon(0.1));
    t.point({t.hand("left", {320, 110}, true)});
    CHECK(t.w.get<Slider>(s)->value == doctest::Approx(1.0f));
    t.point({t.hand("left", {320, 110}, false)});
    CHECK(has(t.pointer_events(), "ui.change:s@left=1.0"));
}

TEST_CASE("canvas ui: focus, navigation and modal panels stay on their surface") {
    CanvasUi t;
    const Entity hud = t.button("hud", {0, 0});
    const Entity a = t.on_canvas("a", {20, 20}), b = t.on_canvas("b", {20, 100});
    t.w.get<Button>(a)->autoFocus = true;
    t.frame();
    CHECK(t.ui.focused() == kNullEntity);  // a panel in the world does not take the arrows by itself
    CHECK(t.ui.set_focus(t.w, a));
    t.tap_key(Key::Down);
    CHECK(t.ui.focused() == b);
    t.tap_key(Key::Up);
    CHECK(t.ui.focused() == a);
    t.tap_key(Key::Up);
    CHECK(t.ui.focused() == a);  // the screen button is not a neighbour
    t.tap_key(Key::Tab);
    CHECK(t.ui.focused() == b);
    t.tap_key(Key::Tab);
    CHECK(t.ui.focused() == a);
    // A modal panel on the canvas scopes the canvas, not the screen.
    const Entity panel = t.add<Panel>("dialog", {0, 200}, {200, 60}, t.canvas);
    t.w.get<Panel>(panel)->modal = true;
    t.frame();
    CHECK(ui_modal_panel(t.w) == kNullEntity);
    CHECK(ui_canvas_widget_at(t.w, t.canvas, {30, 30}) == kNullEntity);
    CHECK(ui_widget_at(t.w, t.design, {10, 10}) == hud);
}

TEST_CASE("canvas ui: a doubleSided canvas is not pressed from behind") {
    CanvasUi t;
    t.w.get<WorldCanvas>(t.canvas)->doubleSided = true;
    t.on_canvas("b", {200, 130});
    t.ui.set_canvas_ray([](Vec2 s) -> std::optional<UiCanvasRay> {
        return UiCanvasRay{{(s.x - 250.0f) / 1000.0f, (150.0f - s.y) / 1000.0f, -1.0f}, {0, 0, 1}, 1.0e9f};
    });
    t.click({250, 150});
    CHECK(t.pointer_events().empty());
    CHECK(t.ui.mouse_canvas() == kNullEntity);
}
