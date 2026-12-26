// The timeline: what it declares, the playhead, moving and trimming clips with their snapping, the keyboard and what a
// changing model does to a drag.
#include <cmath>
#include <cstdint>
#include <limits>
#include <optional>
#include <string>
#include <vector>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/timeline.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using toolui_test::Stage;

namespace {

// Two tracks: a clip from 1 to 3 and a moment at 5 on the first, a clip from 4 to 6 on the second.
VectorTimelineModel small_model() {
    VectorTimelineModel model;
    model.seconds = 10.0;
    model.tracks = {{"body", "Body", {{"walk", "Walk", 1.0, 2.0}, {"step", "Step", 5.0, 0.0}}},
                    {"face", "Face", {{"smile", "Smile", 4.0, 2.0}}}};
    model.markers = {{"Hit", 8.0}};
    return model;
}

VectorTimelineModel big_model(int tracks, int clips) {
    VectorTimelineModel model;
    model.seconds = double(clips) * 2.0;
    for (int t = 0; t < tracks; ++t) {
        VectorTimelineModel::Track track{"t" + std::to_string(t), "Track " + std::to_string(t), {}};
        for (int c = 0; c < clips; ++c)
            track.clips.push_back({"c" + std::to_string(t) + "-" + std::to_string(c), "Clip", c * 2.0, 1.5});
        model.tracks.push_back(std::move(track));
    }
    return model;
}

// Refuses every clip on the face.
struct NoFace : VectorTimelineModel {
    std::optional<Text> refuses(std::string_view, std::string_view track) const override {
        if (track == "face") return literal_text("The face takes no motion");
        return std::nullopt;
    }
};

// A timeline of 640 by 240 at 50 units a second, with the view and the selection held by the test.
struct Board {
    VectorTimelineModel model;
    CanvasView view{-3.0, -24.0, 50.0, 1.0};  // x: 150 units left of the time 0, the column of names and a bit more
    Selection selection;
    TimelineViewProps props;
    TimelineViewResult last;
    std::vector<TimelineMove> moves;
    std::vector<TimelineTrim> trims;
    std::vector<double> seeks;
    std::vector<std::string> removed;
    int plays = 0;
    std::unique_ptr<Stage> stage;

    explicit Board(VectorTimelineModel m = small_model()) : model(std::move(m)) {
        props.name = literal_text("Timeline");
        props.model = &model;
        props.view = &view;
        props.selection = &selection;
        props.fps = 10.0;
        props.layout.width = 640;
        props.layout.height = 240;
    }
    Stage& start() {
        stage = std::make_unique<Stage>([this](Ui& ui) { declare(ui, props.model ? *props.model : model); });
        stage->frame();
        stage->frame();
        return *stage;
    }
    void declare(Ui& ui, const TimelineModel&) {
        last = timeline_view(ui, "timeline", props);
        if (last.move) moves.push_back(*last.move);
        if (last.trim) trims.push_back(*last.trim);
        if (last.seek) {
            seeks.push_back(*last.seek);
            props.playhead = *last.seek;
        }
        if (!last.remove.empty()) removed = last.remove;
        if (last.playPause) ++plays;
    }
    Ui& ui() { return stage->ui; }
    // The pixel of a time, on a row (0 the first; -1 the ruler).
    Vec2 px(double time, int row) {
        const Rect r = stage->at("timeline").rect;
        const double y = row < 0 ? view.y + 12.0 : double(row) * kTimelineRow + kTimelineRow * 0.5;
        const Vec2 p = canvas_transform(view, {r.w, r.h}, stage->scale).to_px(CanvasPoint{time, y});
        return {r.x + p.x, r.y + p.y};
    }
    void feed(const InputEvent& event) { ui().feed(event); }
    // Press, two movements and two builds in which nothing moves: the drag is left going.
    void hold(Vec2 from, Vec2 to, std::uint8_t modifiers = 0) {
        feed(InputEvent::move(from.x, from.y, 0.0, modifiers));
        feed(InputEvent::down(from.x, from.y, 0.0, PointerButton::Primary, modifiers));
        stage->frame();
        feed(InputEvent::move((from.x + to.x) * 0.5f, (from.y + to.y) * 0.5f, 0.0, modifiers));
        stage->frame();
        feed(InputEvent::move(to.x, to.y, 0.0, modifiers));
        stage->frame();
        stage->frame();
        stage->frame();
    }
    void release(Vec2 at, std::uint8_t modifiers = 0) {
        feed(InputEvent::up(at.x, at.y, 0.0, PointerButton::Primary, modifiers));
        stage->frame();
        stage->frame();
    }
    void drag(Vec2 from, Vec2 to, std::uint8_t modifiers = 0) {
        hold(from, to, modifiers);
        release(to, modifiers);
    }
    void click(Vec2 at) {
        feed(InputEvent::move(at.x, at.y));
        feed(InputEvent::down(at.x, at.y));
        stage->frame();
        release(at);
    }
    void press(UiKey key, std::uint8_t modifiers = 0) {
        stage->press(key, modifiers);
        stage->frame();
    }
    void focus() {
        ui().set_focus("test/timeline");
        stage->frame();
    }
};

bool close(double a, double b) { return std::abs(a - b) < 1.0e-6; }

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

TEST_CASE("timeline: what is off screen costs nothing, and a still timeline asks for no frame") {
    Board few(big_model(20, 40));
    Board many(big_model(200, 100));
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
    // Scrolled down and along, the same again.
    few.view.x = many.view.x = 20.0;
    few.view.y = many.view.y = 100.0;
    a.frame();
    b.frame();
    CHECK(build_costs(a) == build_costs(b));
    CHECK(few.last.visible == many.last.visible);
}

TEST_CASE("timeline: a view of its own shows the whole duration, and a host's view stays on the timeline") {
    Board board;
    board.props.view = nullptr;
    Stage& s = board.start();
    CHECK(board.last.visible == 3);
    const auto smile = registry_find(s.ui, "test/timeline/smile");
    REQUIRE(smile.is_object());
    CHECK(smile.value("name", "") == "Smile");
    CHECK(still(s));
    // Nothing before the names, no zoom out of range, no number that is not one.
    Board wild;
    wild.view = {-1.0e30, 1.0e30, std::numeric_limits<double>::quiet_NaN(), 7.0};
    Stage& w = wild.start();
    CHECK(wild.view.zoomY == 1.0);
    CHECK(wild.view.zoomX >= 0.01);
    CHECK(wild.view.y == -24.0);
    CHECK(close(wild.view.x, -148.0 / wild.view.zoomX));
    CHECK(still(w));
}

TEST_CASE("timeline: the names of the rows on screen are widgets, the host's or its own") {
    Board board(big_model(200, 2));
    int headers = 0;
    Stage& s = board.start();
    const auto own = registry_find(s.ui, "test/timeline/track-t0/name");
    REQUIRE(own.is_object());
    CHECK(own.value("name", "") == "Track 0");
    CHECK(!registry_find(s.ui, "test/timeline/track-t150/name").is_object());
    board.props.header = [&](Ui& ui, std::string_view track) {
        ++headers;
        ButtonProps mute;
        mute.name = literal_text("Mute " + std::string(track));
        button(ui, "mute", mute);
    };
    s.frame();
    headers = 0;
    s.frame();
    CHECK(headers == 9);  // 216 units under the ruler, 24 a row
    CHECK(registry_find(s.ui, "test/timeline/track-t3/mute").is_object());
}

TEST_CASE("timeline: its first build asks for the one that knows its size") {
    Board board;
    board.stage = std::make_unique<Stage>([&](Ui& ui) { board.declare(ui, board.model); });
    CHECK(still(*board.stage));
    CHECK(board.last.visible == 3);
}

TEST_CASE("timeline: the ruler moves the playhead, onto the ends of clips and onto frames") {
    Board board;
    board.start();
    board.click(board.px(2.04, -1));
    REQUIRE(!board.seeks.empty());
    CHECK(close(board.seeks.back(), 2.0));  // a frame at 10 a second
    board.click(board.px(3.08, -1));
    CHECK(close(board.seeks.back(), 3.0));  // the end of Walk
    board.click(board.px(7.93, -1));
    CHECK(close(board.seeks.back(), 8.0));  // the marker
    // Held and dragged: it follows, and goes on being held while the pointer rests.
    board.hold(board.px(2.0, -1), board.px(4.52, -1));
    CHECK(board.last.scrubbing);
    CHECK(close(board.seeks.back(), 4.5));
    const std::size_t so_far = board.seeks.size();
    board.stage->frame();
    CHECK(board.seeks.size() == so_far);
    board.release(board.px(4.52, -1));
    CHECK(!board.last.scrubbing);
    CHECK(board.moves.empty());
}

TEST_CASE("timeline: the keys of the playhead") {
    Board board;
    board.start();
    board.focus();
    board.press(UiKey::Period);
    CHECK(close(board.props.playhead, 0.1));
    board.press(UiKey::Period);
    board.press(UiKey::Comma);
    CHECK(close(board.props.playhead, 0.1));
    board.press(UiKey::End);
    CHECK(close(board.props.playhead, 10.0));
    board.press(UiKey::Home);
    CHECK(close(board.props.playhead, 0.0));
    CHECK(close(board.view.x, -148.0 / board.view.zoomX));
    board.feed(InputEvent::key_down(UiKey::Space));
    board.stage->frame();
    board.feed(InputEvent::key_up(UiKey::Space));
    board.stage->frame();
    board.stage->frame();
    CHECK(board.plays == 1);
}

TEST_CASE("timeline: a clip dragged snaps to the others and to frames, and is reported when let go") {
    Board board;
    board.start();
    // Walk from 1 to 3, taken in the middle and put 0.93 later: its end lands on the start of Smile.
    board.hold(board.px(2.0, 0), board.px(2.93, 0));
    CHECK(board.moves.empty());  // on its way
    board.release(board.px(2.93, 0));
    REQUIRE(board.moves.size() == 1);
    CHECK(board.moves[0].keys == std::vector<std::string>{"walk"});
    CHECK(close(board.moves[0].seconds, 1.0));
    CHECK(board.moves[0].tracks == 0);
    // With nothing near, a frame.
    board.drag(board.px(2.0, 0), board.px(2.52, 0));
    REQUIRE(board.moves.size() == 2);
    CHECK(close(board.moves[1].seconds, 0.5));
    // With Alt, where it is put. The last movement says it is held.
    board.drag(board.px(2.0, 0), board.px(2.52, 0), mods::kAlt);
    REQUIRE(board.moves.size() == 3);
    CHECK(std::abs(board.moves[2].seconds - 0.52) < 0.02);
    CHECK(!close(board.moves[2].seconds, 0.5));
    // Never before 0, and never past the last track.
    board.drag(board.px(2.0, 0), {board.px(-2.0, 0).x, board.px(0.0, 6).y});
    REQUIRE(board.moves.size() == 4);
    CHECK(close(board.moves[3].seconds, -1.0));
    CHECK(board.moves[3].tracks == 1);
}

TEST_CASE("timeline: Escape gives a move up") {
    Board board;
    board.start();
    board.hold(board.px(2.0, 0), board.px(2.6, 0));
    board.press(UiKey::Escape);
    board.release(board.px(2.6, 0));
    CHECK(board.moves.empty());
}

TEST_CASE("timeline: the host may refuse a track") {
    NoFace model;
    static_cast<VectorTimelineModel&>(model) = small_model();
    Board board;
    board.props.model = &model;
    board.start();
    board.drag(board.px(2.0, 0), board.px(2.0, 1));
    CHECK(board.moves.empty());
    board.selection.select("walk");
    board.focus();
    board.stage->press(UiKey::Down);
    CHECK(board.last.refused == "The face takes no motion");
    CHECK(board.moves.empty());
}

TEST_CASE("timeline: an end of a clip is trimmed, and a moment only moves") {
    Board board;
    board.start();
    board.hold(board.px(3.0, 0), board.px(3.62, 0));
    CHECK(board.trims.empty());
    board.release(board.px(3.62, 0));
    REQUIRE(board.trims.size() == 1);
    CHECK(board.trims[0].key == "walk");
    CHECK(close(board.trims[0].start, 1.0));
    CHECK(close(board.trims[0].length, 2.6));
    CHECK(board.selection.contains("walk"));
    // The start of one, past its end: a frame is left.
    board.drag(board.px(4.0, 1), board.px(9.0, 1));
    REQUIRE(board.trims.size() == 2);
    CHECK(board.trims[1].key == "smile");
    CHECK(close(board.trims[1].start, 5.9));
    CHECK(close(board.trims[1].length, 0.1));
    // A press on an end without a movement changes nothing.
    board.click(board.px(1.0, 0));
    CHECK(board.trims.size() == 2);
    board.drag(board.px(5.0, 0), board.px(7.0, 0));
    CHECK(board.trims.size() == 2);
    REQUIRE(board.moves.size() == 1);
    CHECK(board.moves[0].keys == std::vector<std::string>{"step"});
    CHECK(close(board.moves[0].seconds, 2.0));
}

TEST_CASE("timeline: the arrows move the selected clips by a frame and by a track") {
    Board board;
    board.start();
    board.selection.select("walk");
    board.focus();
    board.stage->press(UiKey::Right);
    REQUIRE(board.moves.size() == 1);
    CHECK(close(board.moves[0].seconds, 0.1));
    board.stage->press(UiKey::Left, mods::kShift);
    REQUIRE(board.moves.size() == 2);
    CHECK(close(board.moves[1].seconds, -1.0));
    board.stage->press(UiKey::Down);
    REQUIRE(board.moves.size() == 3);
    CHECK(board.moves[2].tracks == 1);
    board.stage->press(UiKey::Up);  // already on the first
    CHECK(board.moves.size() == 3);
    board.stage->press(UiKey::Delete);
    CHECK(board.removed == std::vector<std::string>{"walk"});
}

TEST_CASE("timeline: the model changing in the middle of a drag") {
    Board board;
    board.start();
    board.hold(board.px(2.0, 0), board.px(2.6, 0));
    board.model.tracks[0].clips.erase(board.model.tracks[0].clips.begin());  // the one being dragged
    board.model.changed();
    board.stage->frame();
    board.release(board.px(2.6, 0));
    CHECK(board.moves.empty());
    CHECK(board.last.visible == 2);
    // And while an end is held, and the tracks go.
    board.hold(board.px(4.0, 1), board.px(3.5, 1));
    board.model.tracks.clear();
    board.model.changed();
    board.stage->frame();
    board.release(board.px(3.5, 1));
    CHECK(board.trims.empty());
    CHECK(board.last.visible == 0);
}

TEST_CASE("timeline: a double click on an empty place, and a hostile model") {
    Board board;
    board.model.tracks[0].clips.push_back({"walk", "Twice", 7.0, 1.0});
    board.model.tracks[1].clips.push_back(
        {"odd", "Odd", std::numeric_limits<double>::quiet_NaN(), std::numeric_limits<double>::infinity()});
    board.model.seconds = -5.0;
    Stage& s = board.start();
    CHECK(!s.ui.errors().empty());
    CHECK(board.last.visible <= 4);
    const Vec2 at = board.px(8.5, 1);
    board.feed(InputEvent::move(at.x, at.y));
    board.feed(InputEvent::down(at.x, at.y));
    board.feed(InputEvent::up(at.x, at.y));
    board.feed(InputEvent::down(at.x, at.y));
    board.feed(InputEvent::up(at.x, at.y));
    std::optional<double> twice;
    std::string track;
    for (int i = 0; i < 3; ++i) {
        s.frame();
        if (board.last.doubleClicked) twice = board.last.doubleClicked, track = board.last.doubleClickedTrack;
    }
    REQUIRE(twice);
    CHECK(std::abs(*twice - 8.5) < 0.05);
    CHECK(track == "face");
}

TEST_CASE("timeline: a host's view that nobody touched fits the timeline at first") {
    Board board;
    board.view = {};
    board.start();
    CHECK(board.view.zoomX > 10.0);
    CHECK(board.view.y == -24.0);  // the first track is under the ruler, not behind it
    CHECK(board.view.request == CanvasRequest::None);
}

TEST_CASE("timeline: the host is asked about a track only when the drag comes to another") {
    struct Counting : VectorTimelineModel {
        mutable int asked = 0;
        std::optional<Text> refuses(std::string_view, std::string_view) const override {
            ++asked;
            return std::nullopt;
        }
    };
    Counting model;
    static_cast<VectorTimelineModel&>(model) = small_model();
    Board board;
    board.props.model = &model;
    Stage& s = board.start();
    const auto to = [&](double time, int row) {
        const Vec2 at = board.px(time, row);
        s.ui.feed(InputEvent::move(at.x, at.y));
        s.frame();
    };
    board.hold(board.px(2.0, 0), board.px(2.5, 0));
    const int first = model.asked;
    to(3.0, 0);
    to(3.5, 0);
    CHECK(model.asked == first);
    to(3.5, 1);
    CHECK(model.asked > first);
    const int second = model.asked;
    to(4.0, 1);
    CHECK(model.asked == second);
    model.changed();
    s.frame();
    CHECK(model.asked > second);
    board.release(board.px(4.0, 1));
}

TEST_CASE("timeline: one that was empty is shown whole when its clips arrive, unless its view was moved") {
    for (const bool moved : {false, true}) {
        CAPTURE(moved);
        VectorTimelineModel full = small_model();
        VectorTimelineModel empty;
        empty.seconds = 0.0;
        Board board(empty);
        board.view = CanvasView{};
        Stage& s = board.start();
        s.frame();
        if (moved) board.view.zoomX *= 0.5;
        s.frame();
        const double was = board.view.zoomX;
        board.model = full;
        s.frame();
        s.frame();
        CHECK((board.view.zoomX == was) == moved);
        if (!moved) CHECK(board.view.zoomX * full.duration() <= 640.0);
    }
}
