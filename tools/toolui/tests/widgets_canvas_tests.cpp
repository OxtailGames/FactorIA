// The canvas: its maths, what it declares, what the pointer and the keyboard do on it, and what the registry sees.
#include <cmath>
#include <cstdint>
#include <limits>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "../src/widgets/canvas_core.h"
#include "fa/toolui/widgets/basic.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using toolui_test::Stage;

namespace {

VectorCanvasModel grid_model(int columns, int rows, double dx = 100.0, double dy = 60.0) {
    VectorCanvasModel model;
    for (int y = 0; y < rows; ++y)
        for (int x = 0; x < columns; ++x) {
            const std::string key = "i" + std::to_string(x) + "-" + std::to_string(y);
            model.items.push_back({key, {x * dx + 20.0, y * dy + 20.0, 60.0, 30.0}, key});
        }
    return model;
}

// One canvas of 400 by 300, with the view and the selection held by the test.
struct Board {
    VectorCanvasModel model;
    CanvasView view;
    Selection selection;
    CanvasViewProps props;
    CanvasViewResult last;
    std::vector<CanvasMove> moves;
    std::vector<std::string> activated, removed;
    std::optional<CanvasContext> context;
    std::unique_ptr<Stage> stage;

    explicit Board(VectorCanvasModel m) : model(std::move(m)) {
        props.name = literal_text("Board");
        props.model = &model;
        props.view = &view;
        props.selection = &selection;
        props.layout.width = 400;
        props.layout.height = 300;
    }
    Stage& start() {
        stage = std::make_unique<Stage>([this](Ui& ui) {
            last = canvas_view(ui, "board", props);
            if (last.move) moves.push_back(*last.move);
            if (last.activated) activated.push_back(*last.activated);
            if (!last.remove.empty()) removed = last.remove;
            if (last.context) context = last.context;
        });
        stage->frame();
        return *stage;
    }
    Ui& ui() { return stage->ui; }
    // The pixel of a canvas point.
    Vec2 px(double x, double y) {
        const Rect r = stage->at("board").rect;
        const Vec2 p = canvas_transform(view, {r.w, r.h}, stage->scale).to_px(CanvasPoint{x, y});
        return {r.x + p.x, r.y + p.y};
    }
    Vec2 middle_of(const std::string& key) {
        for (const auto& item : model.items)
            if (item.key == key) return px(item.rect.center().x, item.rect.center().y);
        FAIL("no item " << key);
        return {};
    }
    void feed(const InputEvent& event) { ui().feed(event); }
    void click(Vec2 at, std::uint8_t modifiers = 0, PointerButton button = PointerButton::Primary) {
        feed(InputEvent::move(at.x, at.y, 0.0, modifiers));
        feed(InputEvent::down(at.x, at.y, 0.0, button, modifiers));
        stage->frame();
        feed(InputEvent::up(at.x, at.y, 0.0, button, modifiers));
        stage->frame();
    }
    // Press, two movements and two builds in which nothing moves: the drag is left going.
    void hold(Vec2 from, Vec2 to, std::uint8_t modifiers = 0, PointerButton button = PointerButton::Primary) {
        feed(InputEvent::move(from.x, from.y, 0.0, modifiers));
        feed(InputEvent::down(from.x, from.y, 0.0, button, modifiers));
        stage->frame();
        feed(InputEvent::move((from.x + to.x) * 0.5f, (from.y + to.y) * 0.5f, 0.0, modifiers));
        stage->frame();
        feed(InputEvent::move(to.x, to.y, 0.0, modifiers));
        stage->frame();
        stage->frame();
        stage->frame();
    }
    void release(Vec2 at, PointerButton button = PointerButton::Primary) {
        feed(InputEvent::up(at.x, at.y, 0.0, button));
        stage->frame();
    }
    std::string keys() const {
        std::string out;
        for (const std::string& k : selection.keys) out += (out.empty() ? "" : " ") + k;
        return out;
    }
};

bool still(Stage& s) {
    double now = s.ui.now();
    for (int i = 0; i < 100; ++i) {
        const FrameNeed need = s.ui.next_frame(now, {s.width, s.height, s.scale});
        if (need.build) {
            s.frame();
            now += 1.0 / 60.0;
        } else if (need.wakeIn >= 0.0) {
            now += need.wakeIn + 1e-6;
        } else {
            const FrameNeed later = s.ui.next_frame(now + 3600.0, {s.width, s.height, s.scale});
            return !later.build && !later.draw && later.wakeIn < 0.0;
        }
    }
    return false;
}

}  // namespace

TEST_CASE("canvas: screen to canvas and back at every zoom") {
    for (const bool yUp : {false, true})
        for (const float scale : {1.0f, 1.25f, 1.5f, 2.0f})
            for (const double zoom : {0.05, 0.33, 1.0, 2.5, 8.0}) {
                CanvasView view;
                view.x = -37.5;
                view.y = 112.0;
                view.zoomX = view.zoomY = zoom;
                const CanvasTransform t = canvas_transform(view, {640, 480}, scale, yUp);
                const CanvasPoint p = t.to_canvas(Vec2{123, 45});
                CHECK(t.to_px(p).x == doctest::Approx(123).epsilon(0.001));
                CHECK(t.to_px(p).y == doctest::Approx(45).epsilon(0.001));
                // The view's corner is the top left one, or the bottom left one with y upwards.
                const Vec2 corner = t.to_px(CanvasPoint{view.x, view.y});
                CHECK(corner.x == doctest::Approx(0));
                CHECK(corner.y == doctest::Approx(yUp ? 480 : 0));
            }
}

TEST_CASE("canvas: zooming holds the point under the pointer, within its limits") {
    for (const bool yUp : {false, true}) {
        CanvasView view;
        view.x = 10;
        view.y = 20;
        const Vec2 at{300, 90}, size{640, 480};
        const CanvasPoint before = canvas_transform(view, size, 1.5f, yUp).to_canvas(at);
        for (int i = 0; i < 40; ++i) {
            canvas_zoom_at(view, at, 1.3, 1.3, size, 1.5f, yUp, CanvasAxes::Locked, {});
            const CanvasPoint after = canvas_transform(view, size, 1.5f, yUp).to_canvas(at);
            CHECK(after.x == doctest::Approx(before.x).epsilon(0.001));
            CHECK(after.y == doctest::Approx(before.y).epsilon(0.001));
        }
        CHECK(view.zoomX == doctest::Approx(8.0));
        CHECK(view.zoomY == view.zoomX);
    }
    CanvasView time;
    time.y = 70;
    canvas_zoom_at(time, {100, 50}, 2.0, 2.0, {640, 480}, 1.0f, false, CanvasAxes::X, {});
    CHECK(time.zoomX == 2.0);
    CHECK(time.zoomY == 1.0);
    CHECK(time.y == 70.0);
}

TEST_CASE("canvas: fit, grid steps, snapping and tick labels") {
    CanvasView view;
    canvas_fit(view, CanvasRect{0, 0, 2000, 1000}, {448, 448}, 1.0f, false, CanvasAxes::Locked, {});
    CHECK(view.zoomX == doctest::Approx(0.2));
    CHECK(view.x == doctest::Approx(-120));
    CHECK(view.y == doctest::Approx(-620));
    canvas_fit(view, CanvasRect{0, 0, 10, 10}, {448, 448}, 1.0f, false, CanvasAxes::Locked, {});
    CHECK(view.zoomX == 1.0);
    CanvasLimits wide;
    wide.maxZoomX = wide.maxZoomY = 1000;
    canvas_fit(view, CanvasRect{0, 0, 4, 2}, {448, 248}, 1.0f, false, CanvasAxes::Both, wide);
    CHECK(view.zoomX == doctest::Approx(100));
    CHECK(view.zoomY == doctest::Approx(100));
    CHECK(canvas_grid_step(1.0, 16.0) == 20.0);
    CHECK(canvas_grid_step(10.0, 16.0) == doctest::Approx(2.0));
    CHECK(canvas_grid_step(1.0, 16.0, 8.0) == 40.0);
    CHECK(canvas_grid_step(100.0, 16.0, 8.0) == doctest::Approx(0.32));
    CHECK(canvas_grid_step(0.0, 16.0) == 1.0);
    const std::vector<double> targets{0.0, 10.0, 20.0};
    CHECK(canvas_snap(11.0, targets, 2.0) == 10.0);
    CHECK(canvas_snap(15.0, targets, 5.0) == 10.0);
    CHECK_FALSE(canvas_snap(14.0, targets, 2.0).has_value());
    CHECK_FALSE(canvas_snap(14.0, {}, 2.0).has_value());
    CHECK(canvas_tick_label(-0.00000001, 0.5) == "0.0");
    CHECK(canvas_tick_label(1.25, 0.25) == "1.25");
    CHECK(canvas_tick_label(400.0, 100.0) == "400");
}

TEST_CASE("canvas: numbers from a hostile file stay finite") {
    const double nan = std::numeric_limits<double>::quiet_NaN(), inf = std::numeric_limits<double>::infinity();
    CanvasView view;
    view.x = nan;
    view.y = inf;
    view.zoomX = -3;
    view.zoomY = nan;
    canvas_sanitize(view, CanvasAxes::Both, {});
    CHECK(view.x == 0.0);
    CHECK(view.y == 0.0);
    CHECK(view.zoomX == 1.0);
    CHECK(view.zoomY == 1.0);

    Board board(VectorCanvasModel{});
    board.model.items.push_back({"a", {nan, inf, -inf, 1e300}, "a"});
    board.model.items.push_back({"b", {1e308, -1e308, 1e308, 5}, "b"});
    board.view.zoomX = inf;
    Stage& s = board.start();
    board.view.request = CanvasRequest::Fit;
    s.frame();
    s.frame();
    CHECK(std::isfinite(board.view.x));
    CHECK(std::isfinite(board.view.y));
    CHECK(board.view.zoomX > 0.0);
    CHECK(s.ui.errors().empty());
}

TEST_CASE("canvas: the index finds what a full search finds, looking at a part of it") {
    std::vector<CanvasRect> rects;
    std::uint32_t seed = 7;
    const auto next = [&seed](std::uint32_t most) {
        seed = seed * 1103515245u + 12345u;
        return double((seed >> 8) % most);
    };
    for (int i = 0; i < 4000; ++i) rects.push_back({next(10000), next(10000), 1 + next(80), 1 + next(80)});
    canvasui::BoxIndex index;
    index.build(rects);
    for (int k = 0; k < 20; ++k) {
        const CanvasRect area{next(10000), next(10000), next(700), next(700)};
        std::vector<std::uint32_t> found, all;
        index.query(area, found);
        for (std::uint32_t i = 0; i < rects.size(); ++i)
            if (rects[i].overlaps(area)) all.push_back(i);
        CHECK(found == all);
        CHECK(index.looked() < 1000);
    }
    index.build({});
    std::vector<std::uint32_t> none;
    index.query({0, 0, 10, 10}, none);
    CHECK(none.empty());
}

TEST_CASE("canvas: the index is built again when what moved has left its groups large") {
    std::vector<CanvasRect> rects;
    std::uint32_t seed = 11;
    const auto next = [&seed](std::uint32_t most) {
        seed = seed * 1103515245u + 12345u;
        return double((seed >> 8) % most);
    };
    for (int i = 0; i < 4000; ++i) rects.push_back({next(10000), next(10000), 1 + next(80), 1 + next(80)});
    canvasui::BoxIndex index;
    index.build(rects);
    const auto moved_all = [&](std::uint32_t items) {  // each of the first `items` somewhere else
        for (std::uint32_t i = 0; i < items; ++i) {
            rects[i].x = next(10000);
            rects[i].y = next(10000);
            index.set(i, rects[i]);
        }
        index.refit();
    };
    const auto same_as_searched = [&] {
        for (int k = 0; k < 20; ++k) {
            const CanvasRect area{next(10000), next(10000), next(700), next(700)};
            std::vector<std::uint32_t> found, all;
            index.query(area, found);
            for (std::uint32_t i = 0; i < rects.size(); ++i)
                if (rects[i].overlaps(area)) all.push_back(i);
            CHECK(found == all);
            CHECK(index.looked() < 1000);
        }
    };
    for (int round = 0; round < 3; ++round) {
        moved_all(4000);
        same_as_searched();
    }
}

TEST_CASE("canvas: the index is built again when what moved has left its groups large") {
    std::vector<CanvasRect> rects;
    std::uint32_t seed = 11;
    const auto next = [&seed](std::uint32_t most) {
        seed = seed * 1103515245u + 12345u;
        return double((seed >> 8) % most);
    };
    for (int i = 0; i < 4000; ++i) rects.push_back({next(10000), next(10000), 1 + next(80), 1 + next(80)});
    canvasui::BoxIndex index;
    index.build(rects);
    for (int round = 0; round < 3; ++round) {
        for (std::uint32_t i = 0; i < rects.size(); ++i) {  // each somewhere else
            rects[i].x = next(10000);
            rects[i].y = next(10000);
            index.set(i, rects[i]);
        }
        index.refit();
        for (int k = 0; k < 20; ++k) {
            const CanvasRect area{next(10000), next(10000), next(700), next(700)};
            std::vector<std::uint32_t> found, all;
            index.query(area, found);
            for (std::uint32_t i = 0; i < rects.size(); ++i)
                if (rects[i].overlaps(area)) all.push_back(i);
            CHECK(found == all);
            CHECK(index.looked() < 1000);
        }
    }
}

TEST_CASE("canvas: what is off screen costs nothing, and a still canvas asks for no frame") {
    Board few(grid_model(20, 20));
    Board many(grid_model(100, 100));
    Stage& a = few.start();
    Stage& b = many.start();
    CHECK(few.last.visible > 0);
    CHECK(few.last.visible == many.last.visible);
    const auto build_costs = [](Stage& s) {
        const std::uint64_t before = s.ui.work();
        s.frame();
        return s.ui.work() - before;
    };
    CHECK(build_costs(a) == build_costs(b));
    CHECK(build_costs(a) == few.last.visible);
    CHECK(still(a));
    CHECK(still(b));
    // Panning a little declares the same things however large the model.
    few.view.x = many.view.x = 250;
    CHECK(build_costs(a) == build_costs(b));
    CHECK(few.last.visible == many.last.visible);
    CHECK(still(b));
}

TEST_CASE("canvas: presses select, add, toggle, activate and clear") {
    Board board(grid_model(3, 3));
    Stage& s = board.start();
    board.click(board.middle_of("i0-0"));
    CHECK(board.keys() == "i0-0");
    CHECK(board.selection.cursor == "i0-0");
    board.click(board.middle_of("i1-0"), mods::kShift);
    CHECK(board.keys() == "i0-0 i1-0");
    board.click(board.middle_of("i0-0"), s.mod());
    CHECK(board.keys() == "i1-0");
    board.click(board.middle_of("i2-2"));
    CHECK(board.keys() == "i2-2");
    board.click(board.px(5, 5));
    CHECK(board.keys() == "");
    const Vec2 at = board.middle_of("i1-1");
    board.click(at);
    board.click(at);
    CHECK(board.activated == std::vector<std::string>{"i1-1"});
    // One of several selected, pressed and let go: only it stays.
    board.selection.select("i0-0");
    board.selection.keys.insert("i0-1");
    board.click(board.middle_of("i0-1"));
    CHECK(board.keys() == "i0-1");
}

TEST_CASE("canvas: a box selects what it touches, and Escape or a second box change it") {
    Board board(grid_model(3, 3));
    board.start();
    board.hold(board.px(5, 5), board.px(150, 90));
    CHECK(board.keys() == "i0-0 i0-1 i1-0 i1-1");
    board.release(board.px(150, 90));
    CHECK(board.keys() == "i0-0 i0-1 i1-0 i1-1");
    board.hold(board.px(205, 5), board.px(250, 40), mods::kShift);
    board.release(board.px(250, 40));
    CHECK(board.keys() == "i0-0 i0-1 i1-0 i1-1 i2-0");
    board.stage->press(UiKey::Escape);
    CHECK(board.keys() == "");
}

TEST_CASE("canvas: a move reports how far from where it began, snaps to what is around and can be given up") {
    Board board(grid_model(3, 1));
    board.start();
    const Vec2 from = board.middle_of("i0-0");
    board.hold(from, {from.x + 30, from.y + 50});
    REQUIRE(!board.moves.empty());
    CHECK(board.moves.front().started);
    CHECK(board.moves.front().keys == std::vector<std::string>{"i0-0"});
    CHECK(board.moves.back().dx == doctest::Approx(30));
    CHECK(board.moves.back().dy == doctest::Approx(50));
    board.release({from.x + 30, from.y + 50});
    CHECK(board.moves.back().ended);
    CHECK(board.moves.back().dx == doctest::Approx(30));

    // Its right edge comes 3 units short of the next one's left edge: it lands on it.
    board.moves.clear();
    board.hold(from, {from.x + 37, from.y + 2});
    CHECK(board.moves.back().dx == doctest::Approx(40));
    CHECK(board.moves.back().dy == doctest::Approx(0));
    board.release({from.x + 37, from.y + 2});
    CHECK(board.moves.back().dx == doctest::Approx(40));

    board.moves.clear();
    board.props.snapGrid = true;
    board.props.gridUnit = 25;
    board.hold(from, {from.x + 37, from.y + 2});
    CHECK(std::fmod(20 + board.moves.back().dx, 25.0) == doctest::Approx(0));
    board.stage->press(UiKey::Escape);
    CHECK(board.moves.back().cancelled);
    CHECK_FALSE(board.moves.back().ended);
    const std::size_t count = board.moves.size();
    board.release({from.x + 37, from.y + 2});
    CHECK(board.moves.size() == count);
}

TEST_CASE("canvas: the model changes in the middle of a drag") {
    Board board(grid_model(3, 2));
    board.start();
    const Vec2 from = board.middle_of("i1-0");
    board.hold(from, {from.x, from.y + 20});
    REQUIRE(!board.moves.empty());
    board.model.items.erase(board.model.items.begin());  // another one goes: the drag holds
    board.model.changed();
    board.stage->frame();
    CHECK_FALSE(board.moves.back().cancelled);
    board.feed(InputEvent::move(from.x, from.y + 30));
    board.stage->frame();
    CHECK(board.moves.front().keys == std::vector<std::string>{"i1-0"});
    CHECK(board.moves.back().keys.empty());  // named at its start and its end only
    CHECK(board.moves.back().dy == doctest::Approx(30));
    board.model.items.erase(board.model.items.begin());  // the dragged one goes
    board.model.changed();
    board.stage->frame();
    CHECK(board.moves.back().cancelled);
    CHECK(board.moves.back().keys == std::vector<std::string>{"i1-0"});
    const std::size_t count = board.moves.size();
    board.feed(InputEvent::move(from.x, from.y + 40));
    board.stage->frame();
    board.release({from.x, from.y + 40});
    CHECK(board.moves.size() == count);
    CHECK(board.stage->ui.errors().empty());
}

TEST_CASE("canvas: the keyboard walks, nudges, activates, removes and shows") {
    Board board(grid_model(3, 3));
    Stage& s = board.start();
    s.focus("board");
    s.press(UiKey::Right);
    CHECK(board.keys() == "i0-0");
    s.press(UiKey::Right, mods::kAlt);
    CHECK(board.keys() == "i1-0");
    s.press(UiKey::Down, mods::kAlt | mods::kShift);
    CHECK(board.keys() == "i1-0 i1-1");
    CHECK(board.selection.cursor == "i1-1");
    s.press(UiKey::Enter);
    CHECK(board.activated == std::vector<std::string>{"i1-1"});
    s.press(UiKey::Right);
    REQUIRE(!board.moves.empty());
    CHECK(board.moves.back().keys == std::vector<std::string>{"i1-0", "i1-1"});
    CHECK(board.moves.back().dx > 0);
    CHECK(board.moves.back().ended);
    const double step = board.moves.back().dx;
    s.press(UiKey::Up, mods::kShift);
    CHECK(board.moves.back().dy == doctest::Approx(-10 * step));
    s.press(UiKey::Delete);
    CHECK(board.removed == std::vector<std::string>{"i1-0", "i1-1"});
    s.press(UiKey::A, s.mod());
    CHECK(board.selection.size() == 9);
    s.press(UiKey::Escape);
    CHECK(board.selection.size() == 0);
    s.press(UiKey::Equal);
    CHECK(board.view.zoomX == doctest::Approx(1.25));
    s.press(UiKey::Num0, s.mod());
    CHECK(board.view.zoomX == doctest::Approx(1.0));
    s.press(UiKey::Right, s.mod());
    CHECK(board.view.x > 0);
    s.press(UiKey::F);
    CHECK(board.view.x == doctest::Approx(150 - 200));
    CHECK(still(s));
}

TEST_CASE("canvas: wheel, pinch, middle button and Space move what is seen") {
    Board board(grid_model(3, 3));
    Stage& s = board.start();
    const Vec2 at = board.px(100, 80);
    const auto under = [&] {
        const Rect r = s.at("board").rect;
        return canvas_transform(board.view, {r.w, r.h}, s.scale).to_canvas(Vec2{at.x - r.x, at.y - r.y});
    };
    board.feed(InputEvent::move(at.x, at.y));
    board.feed(InputEvent::wheel(at.x, at.y, 0, -1));
    s.frame();
    CHECK(board.view.zoomX == doctest::Approx(1.15));
    CHECK(under().x == doctest::Approx(100));
    CHECK(under().y == doctest::Approx(80));
    board.feed(InputEvent::pinch(at.x, at.y, 0.5f));
    s.frame();
    CHECK(board.view.zoomX == doctest::Approx(1.15 * 1.5));
    CHECK(under().x == doctest::Approx(100));
    CHECK(under().y == doctest::Approx(80));
    // A trackpad pans; with the command key it zooms.
    board.view = {};
    board.feed(InputEvent::wheel(at.x, at.y, 30, 20, true));
    s.frame();
    CHECK(board.view.x == doctest::Approx(30));
    CHECK(board.view.y == doctest::Approx(20));
    CHECK(board.view.zoomX == 1.0);
    board.feed(InputEvent::wheel(at.x, at.y, 0, -40, true, 0.0, s.mod()));
    s.frame();
    CHECK(board.view.zoomX > 1.1);

    for (const bool space : {false, true}) {
        CAPTURE(space);
        board.view = {};
        board.selection.select("i2-2");
        s.frame();
        const Vec2 from = board.middle_of("i0-0");
        const PointerButton button = space ? PointerButton::Primary : PointerButton::Middle;
        if (space) board.feed(InputEvent::key_down(UiKey::Space));
        board.hold(from, {from.x + 40, from.y + 10}, 0, button);
        CHECK(board.view.x == doctest::Approx(-40));
        CHECK(board.view.y == doctest::Approx(-10));
        board.release({from.x + 40, from.y + 10}, button);
        if (space) board.feed(InputEvent::key_up(UiKey::Space));
        s.frame();
        CHECK(board.view.x == doctest::Approx(-40));
        CHECK(board.keys() == "i2-2");
        CHECK(board.moves.empty());
    }
}

TEST_CASE("canvas: the context menu is asked for with what it is over") {
    Board board(grid_model(2, 2));
    Stage& s = board.start();
    board.click(board.middle_of("i1-1"), 0, PointerButton::Secondary);
    REQUIRE(board.context.has_value());
    CHECK(board.context->key == "i1-1");
    CHECK(board.keys() == "i1-1");
    board.context.reset();
    s.focus("board");
    s.press(UiKey::Menu);
    REQUIRE(board.context.has_value());
    CHECK(board.context->key == "i1-1");
    CHECK(board.context->at.x == doctest::Approx(150));
}

TEST_CASE("canvas: the registry has every item by name, presses those in view and brings the others in") {
    Board board(grid_model(10, 10));
    board.model.items.push_back({"a/b%c", {200, 250, 60, 30}, "Odd key"});
    Stage& s = board.start();
    const Json all = registry_json(s.ui);
    CHECK(all.dump().find("test/board/i9-9") != std::string::npos);
    const Json item = registry_find(s.ui, "test/board/i1-1");
    REQUIRE(item.is_object());
    CHECK(item.value("name", "") == "i1-1");
    CHECK(item.value("role", "") == "listItem");
    const Json odd = registry_find(s.ui, "test/board/a%2Fb%25c");
    REQUIRE(odd.is_object());
    CHECK(odd.value("name", "") == "Odd key");

    REQUIRE(registry_press(s.ui, "test/board/i1-1"));
    s.frame();
    CHECK(board.keys() == "i1-1");
    const auto far_ = registry_press(s.ui, "test/board/i9-9");
    CHECK_FALSE(far_);
    REQUIRE(registry_scroll_to(s.ui, "test/board/i9-9"));
    s.frame();
    s.frame();
    REQUIRE(registry_press(s.ui, "test/board/i9-9"));
    s.frame();
    CHECK(board.keys() == "i9-9");
    CHECK_FALSE(registry_scroll_to(s.ui, "test/board/i99-9"));
    board.model.items.clear();
    board.model.changed();
    CHECK(registry_find(s.ui, "test/board/i1-1").is_null());
}

TEST_CASE("canvas: rulers, y upwards and a disabled canvas") {
    Board board(grid_model(3, 3));
    board.props.rulers = true;
    board.props.yUp = true;
    board.props.axes = CanvasAxes::Both;
    Stage& s = board.start();
    CHECK(board.last.size.x == 400);
    CHECK(board.last.size.y == 300);
    CHECK(s.ui.errors().empty());
    CHECK(still(s));
    board.props.enabled = false;
    board.props.reason = literal_text("Nothing is open");
    s.frame();
    board.click({100, 100});
    CHECK(board.keys() == "");
    CHECK(s.ui.tooltip_of(NodeIndex(s.ui.find("test/board") - &s.ui.node(0))) == "Nothing is open");
}

TEST_CASE("canvas: a model that says which rects moved has only those read") {
    Board board(grid_model(100, 50));
    Stage& s = board.start();
    const auto work = [&] {
        const std::uint64_t before = s.ui.work();
        s.frame();
        return s.ui.work() - before;
    };
    const std::uint64_t unchanged = work();
    board.model.items[0].rect = {20, 232, 60, 26};
    board.model.moved(0);
    CHECK(work() == unchanged + 1);
    // It is found where it is now.
    board.click(board.middle_of("i0-0"));
    CHECK(board.keys() == "i0-0");
    // A reader too far behind reads everything, and no more than that.
    for (int k = 0; k < 2; ++k)
        for (std::size_t i = 0; i < board.model.items.size(); ++i) board.model.moved(i);
    // And the key that is selected now, compared in every build by a host that gives no revision.
    CHECK(work() == unchanged + 5000 + 1);
}

TEST_CASE("canvas: a box that shrinks gives up what it no longer touches") {
    Board board(grid_model(3, 3));
    board.start();
    board.hold(board.px(5, 5), board.px(250, 90));
    CHECK(board.keys() == "i0-0 i0-1 i1-0 i1-1 i2-0 i2-1");
    board.feed(InputEvent::move(board.px(50, 40).x, board.px(50, 40).y));
    board.stage->frame();
    CHECK(board.keys() == "i0-0");
    board.release(board.px(50, 40));
    CHECK(board.keys() == "i0-0");
}

TEST_CASE("canvas: items with no key or one key are said") {
    VectorCanvasModel model = grid_model(2, 1);
    model.items[1].key = model.items[0].key;
    Board board(model);
    Stage& s = board.start();
    REQUIRE(s.ui.errors().size() == 1);
    CHECK(s.ui.errors()[0].path == "test/board-keys");
    CHECK_FALSE(s.ui.errors()[0].hint.empty());
    board.model.items[1].key.clear();
    board.model.changed();
    s.frame();
    CHECK(s.ui.errors().size() == 1);
    board.model.items[1].key = "other";
    board.model.changed();
    s.frame();
    CHECK(s.ui.errors().empty());
}

TEST_CASE("canvas: a zoom lays texts out again a few at a time, and then asks for nothing") {
    Board board(grid_model(30, 30, 34.0, 22.0));
    for (auto& item : board.model.items) item.rect.w = 30.0, item.rect.h = 20.0;
    board.model.changed();
    board.props.layout.width = 600;
    board.props.layout.height = 400;
    Stage& s = board.start();
    CHECK(board.last.visible > 200);
    CHECK(still(s));
    board.view.zoomX = board.view.zoomY = 1.1;
    s.frame();
    int more = 0;
    while (s.ui.next_frame(s.ui.now(), {s.width, s.height, s.scale}).build && more < 100) s.frame(), ++more;
    CHECK(more >= 2);
    CHECK(more < 20);
    CHECK(still(s));
}

TEST_CASE("canvas: Space is the control's that has the keyboard, wherever the mouse rests") {
    const VectorCanvasModel model = grid_model(3, 3);
    CanvasView view;
    CanvasViewProps props;
    props.name = literal_text("Board");
    props.model = &model;
    props.view = &view;
    props.layout.width = 400;
    props.layout.height = 300;
    int presses = 0;
    Stage s([&](Ui& ui) {
        ButtonProps go;
        go.name = literal_text("Go");
        if (button(ui, "go", go).clicked) ++presses;
        canvas_view(ui, "board", props);
    });
    const Rect r = s.at("board").rect;
    const Vec2 from{r.x + 200, r.y + 200};
    const auto space_drag = [&] {
        s.ui.feed(InputEvent::move(from.x, from.y));
        s.frame();
        s.ui.feed(InputEvent::key_down(UiKey::Space));
        s.drag(from, {from.x + 40, from.y});
        s.ui.feed(InputEvent::key_up(UiKey::Space));
        s.frame();
    };
    s.press(UiKey::Tab);
    REQUIRE(s.ui.focus() == "test/go");
    REQUIRE(s.ui.focus_visible());
    s.ui.feed(InputEvent::move(from.x, from.y));
    s.frame();
    s.press(UiKey::Space);
    s.frame();
    CHECK(presses == 1);
    CHECK(view.x == 0.0);
    // With the keyboard on the canvas, it pans.
    s.focus("board");
    space_drag();
    CHECK(view.x == doctest::Approx(-40));
    CHECK(presses == 1);
    // A control the mouse gave the keyboard does not show it: over the canvas, Space pans.
    s.click_on("go");
    CHECK(presses == 2);
    space_drag();
    CHECK(view.x == doctest::Approx(-80));
    CHECK(presses == 2);
}

TEST_CASE("canvas: a box over items that change says what it holds once, not at every build") {
    Board board(grid_model(3, 3));
    Stage& s = board.start();
    board.hold(board.px(5, 5), board.px(150, 90));
    CHECK(board.keys() == "i0-0 i0-1 i1-0 i1-1");
    board.model.changed();
    s.frame();
    CHECK(board.keys() == "i0-0 i0-1 i1-0 i1-1");
    CHECK_FALSE(board.last.changed);
    for (auto& item : board.model.items) item.rect.x += 1000.0;
    board.model.changed();
    s.frame();
    CHECK(board.keys().empty());
    CHECK(board.last.changed);
    board.release(board.px(150, 90));
}

TEST_CASE("canvas: a picture and the squares behind it go under every shape") {
    Board board(grid_model(1, 1));
    int frames = 0;
    board.props.underlay = [&](CanvasPainter& paint) {
        ++frames;
        paint.px_box({0.0f, 0.0f, 10.0f, 10.0f}, Color{1, 0, 0, 1});
        paint.px_checker({5.0f, 6.0f, 100.0f, 50.0f}, 12.0f, Color{1, 1, 1, 1}, Color{0, 0, 0, 1});
        paint.px_image({{5.0f, 6.0f, 100.0f, 50.0f}, 7u});
        // nothing to show, nothing kept
        paint.px_checker({0.0f, 0.0f, 0.0f, 10.0f}, 12.0f, {}, {});
        paint.px_image({{0.0f, 0.0f, 10.0f, 10.0f}, 0u});
    };
    Stage& stage = board.start();
    const std::shared_ptr<const Canvas> picture = stage.at("board").canvas;
    REQUIRE(picture);
    CHECK(frames > 0);
    const Canvas* under = picture->below ? picture->below.get() : picture.get();
    REQUIRE(under->checkers.size() == 1);
    CHECK(under->checkers[0].rect.w == doctest::Approx(100.0f));
    CHECK(under->checkers[0].cell == doctest::Approx(12.0f));
    REQUIRE(under->images.size() == 1);
    CHECK(under->images[0].view == 7u);
    CHECK(under->images[0].rect.x == doctest::Approx(5.0f));
}

TEST_CASE("canvas: a tool is told the modifiers held before each movement of its press") {
    struct Recorder final : CanvasTool {
        std::vector<int> held;  // of each drag(): the bits holding() gave, -1 when it gave none
        int last = -1;
        bool press(CanvasPoint, std::uint8_t, int) override { return true; }
        void holding(std::uint8_t modifiers) override { last = modifiers; }
        void drag(CanvasPoint, bool, bool) override { held.push_back(std::exchange(last, -1)); }
    } tool;
    Board board(grid_model(1, 1));
    board.props.tool = &tool;
    board.start();
    board.hold(board.px(200, 200), board.px(260, 220), mods::kShift);
    REQUIRE(!tool.held.empty());
    CHECK(tool.held.back() == int(mods::kShift));
    board.release(board.px(260, 220));
    for (int bits : tool.held) CHECK(bits >= 0);
}

TEST_CASE("canvas: a tool that waits to be confirmed is given Enter from under the pointer") {
    struct Path final : CanvasTool {
        bool open = false;
        int enters = 0;
        bool press(CanvasPoint, std::uint8_t, int) override { return true; }
        void drag(CanvasPoint, bool, bool) override {}
        bool wants_confirm() const override { return open; }
        bool key(const FieldInput& in) override {
            if (in.kind != FieldInput::Kind::Key || in.key != UiKey::Enter) return false;
            ++enters;
            return true;
        }
    } tool;
    Board board(grid_model(1, 1));
    board.props.tool = &tool;
    board.start();
    // as in the editor's window: a press gives the canvas no keyboard
    InputSettings settings = board.stage->ui.input_settings();
    settings.pressTakesKeyboard = false;
    board.stage->ui.set_input_settings(settings);
    board.click(board.px(200, 200));
    board.stage->press(UiKey::Enter);
    CHECK(tool.enters == 0);
    tool.open = true;
    board.stage->ui.invalidate();
    board.stage->frame();
    board.stage->press(UiKey::Enter);
    CHECK(tool.enters == 1);
}

TEST_CASE("canvas: one that lets the wheel pass keeps only the wheel with the command key") {
    Board board(grid_model(3, 3));
    board.props.wheelPasses = true;
    Stage& s = board.start();
    const Vec2 at = board.px(100, 80);
    board.feed(InputEvent::move(at.x, at.y));
    board.feed(InputEvent::wheel(at.x, at.y, 0, -1));
    board.feed(InputEvent::wheel(at.x, at.y, 30, 20, true));
    s.frame();
    CHECK(board.view.zoomX == 1.0);
    CHECK(board.view.x == 0.0);
    CHECK(board.view.y == 0.0);
    board.feed(InputEvent::wheel(at.x, at.y, 0, -1, false, 0.0, s.mod()));
    s.frame();
    CHECK(board.view.zoomX == doctest::Approx(1.15));
}

TEST_CASE("canvas: one that does not take the wheel leaves what is seen to whoever holds it") {
    Board board(grid_model(3, 3));
    board.props.takesWheel = false;
    Stage& s = board.start();
    const Vec2 at = board.px(100, 80);
    board.feed(InputEvent::move(at.x, at.y));
    board.feed(InputEvent::wheel(at.x, at.y, 0, -1));
    board.feed(InputEvent::wheel(at.x, at.y, 30, 20, true));
    s.frame();
    CHECK(board.view.zoomX == 1.0);
    CHECK(board.view.x == 0.0);
    CHECK(board.view.y == 0.0);
}
