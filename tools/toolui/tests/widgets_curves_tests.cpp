// The curve editor: the picture against the engine's own evaluation, each mode of a key, one edit as one step, Escape,
// keys that cross, the handles, the fields and hostile values.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <functional>
#include <limits>
#include <map>
#include <memory>
#include <span>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

#include "fa/core/perf.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/curve.h"
#include "fa/toolui/paint.h"
#include "fa/toolui/registry.h"
#include "fa/toolui/widgets/curves.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using toolui_test::Stage;

namespace {

// Curves evaluated by the engine: tracks of an animation clip, or (particle) fa::Curve.
struct EngineCurves : CurveModel {
    struct One {
        CurveInfo info;
        std::vector<CurveKeyPoint> keys;  // rising in t
        std::uint64_t revision = 1;
    };
    std::vector<One> curves;
    std::uint64_t set = 1;
    bool particle = false;  // fa::Curve: one interpolation for the whole curve, the one of its first key
    double gap = 0.01, first = 0.0, last = kCanvasLimit;
    std::uint32_t nextId = 100;

    std::size_t curve_count() const override { return curves.size(); }
    CurveInfo curve(std::size_t i) const override { return curves[i].info; }
    std::uint64_t revision() const override { return set; }
    std::uint64_t curve_revision(std::size_t i) const override { return curves[i].revision; }
    std::size_t key_count(std::size_t i) const override { return curves[i].keys.size(); }
    double min_time(std::size_t) const override { return first; }
    double max_time(std::size_t) const override { return last; }
    double min_gap(std::size_t) const override { return gap; }

    ClipTrack track(std::size_t i) const {
        ClipTrack t;
        for (const CurveKeyPoint& p : curves[i].keys) {
            ClipKey k;
            k.t = float(p.t);
            k.value[0] = float(p.value);
            k.interp = p.segment == CurveSegment::Bezier ? ClipInterp::Bezier
                       : p.segment == CurveSegment::Step ? ClipInterp::Step
                                                         : ClipInterp::Linear;
            t.keys.push_back(k);
        }
        for (std::size_t k = 0; k < t.keys.size(); ++k) {
            const CurveKeyPoint& p = curves[i].keys[k];
            const bool isAuto = p.handles == CurveHandles::Auto;
            const float slope = clip_auto_slope(t.keys, k, 1)[0];
            t.keys[k].inTan[0] = isAuto ? slope : float(p.in);
            t.keys[k].outTan[0] = isAuto ? slope : float(p.out);
        }
        return t;
    }
    CurveKeyPoint key(std::size_t i, std::size_t k) const override {
        CurveKeyPoint p = curves[i].keys[k];
        if (p.handles == CurveHandles::Auto && !particle) {
            const ClipTrack t = track(i);
            p.in = double(t.keys[k].inTan[0]);
            p.out = double(t.keys[k].outTan[0]);
        }
        return p;
    }
    void sample(std::size_t i, std::span<const double> times, std::span<double> values) const override {
        if (particle) {
            fa::Curve c;
            for (const CurveKeyPoint& p : curves[i].keys) c.keys.push_back({float(p.t), float(p.value)});
            if (!curves[i].keys.empty())
                c.interp = curves[i].keys.front().segment == CurveSegment::Smooth ? CurveInterp::Smooth
                           : curves[i].keys.front().segment == CurveSegment::Step ? CurveInterp::Step
                                                                                  : CurveInterp::Linear;
            for (std::size_t k = 0; k < times.size(); ++k) values[k] = double(c.eval(float(times[k])));
            return;
        }
        const ClipTrack t = track(i);
        std::array<float, 4> out{};
        for (std::size_t k = 0; k < times.size(); ++k) {
            if (!t.keys.empty()) sample_clip_track(t, float(times[k]), out, nullptr);
            values[k] = double(out[0]);
        }
    }

    void add_curve(const std::string& name, std::vector<std::pair<double, double>> at,
                   CurveSegment segment = CurveSegment::Linear, int palette = -1) {
        One one;
        one.info = {name, name, palette, true, kAllCurveModes};
        std::uint32_t id = 0;
        for (const auto& [t, v] : at) {
            CurveKeyPoint p;
            p.id = ++id;
            p.t = t;
            p.value = v;
            p.segment = segment;
            one.keys.push_back(p);
        }
        curves.push_back(std::move(one));
        ++set;
    }
    const CurveKeyPoint& find(std::size_t c, std::uint32_t id) const {
        for (const CurveKeyPoint& p : curves[c].keys)
            if (p.id == id) return p;
        static const CurveKeyPoint none;
        return none;
    }
    void sort(std::size_t c) {
        std::stable_sort(curves[c].keys.begin(), curves[c].keys.end(),
                         [](const CurveKeyPoint& a, const CurveKeyPoint& b) { return a.t < b.t; });
        ++curves[c].revision;
    }
    // Each curve an edit touches is looked through once and sorted once, however many of its keys the edit holds.
    void put(std::span<const CurveKeyState> states) {
        std::map<std::size_t, std::unordered_map<std::uint32_t, std::size_t>> touched;  // id to place, by curve
        for (const CurveKeyState& s : states) {
            std::vector<CurveKeyPoint>& keys = curves[s.curve].keys;
            auto [curve, fresh] = touched.try_emplace(s.curve);
            if (fresh)
                for (std::size_t k = 0; k < keys.size(); ++k) curve->second.emplace(keys[k].id, k);
            if (const auto at = curve->second.find(s.key.id); at != curve->second.end()) keys[at->second] = s.key;
        }
        for (const auto& [c, ids] : touched) {
            if (particle) {
                const CurveSegment segment = std::find_if(states.rbegin(), states.rend(), [&](const CurveKeyState& s) {
                                                 return s.curve == c;
                                             })->key.segment;
                for (CurveKeyPoint& p : curves[c].keys) p.segment = segment;
            }
            sort(c);
        }
    }
    void apply(const CurveEditorResult& r) {
        if (r.edit) put(r.edit->keys);
        if (r.add) {
            CurveKeyPoint p = r.add->key;
            p.id = ++nextId;
            curves[r.add->curve].keys.push_back(p);
            sort(r.add->curve);
        }
        for (const CurveRemove& gone : r.remove) {
            std::erase_if(curves[gone.curve].keys, [&](const CurveKeyPoint& p) { return p.id == gone.id; });
            ++curves[gone.curve].revision;
        }
    }
};

// The editor over the model, 700 by 400, applying what it reports as a host does.
struct Bench {
    EngineCurves model;
    CanvasView view;
    Selection selection;
    CurveEditorProps props;
    CurveEditorResult last;
    std::vector<CurveEdit> edits;
    std::vector<std::vector<CurveKeyState>> states;  // of each of `edits`
    std::vector<CurveAdd> adds;
    std::vector<CurveRemove> removed;
    std::unique_ptr<Stage> stage;

    Bench() {
        props.name = literal_text("Curves");
        props.model = &model;
        props.view = &view;
        props.selection = &selection;
        props.layout.width = 700;
        props.layout.height = 400;
    }
    Stage& start() {
        stage = std::make_unique<Stage>([this](Ui& ui) {
            last = curve_editor(ui, "c", props);
            if (last.edit) {
                edits.push_back(*last.edit);
                states.emplace_back(last.edit->keys.begin(), last.edit->keys.end());
            }
            if (last.add) adds.push_back(*last.add);
            removed.insert(removed.end(), last.remove.begin(), last.remove.end());
            model.apply(last);
        });
        stage->frame();
        stage->frame();
        return *stage;
    }
    int count(bool CurveEdit::* flag) const {
        return int(std::count_if(edits.begin(), edits.end(), [&](const CurveEdit& e) { return e.*flag; }));
    }
    void forget() {
        edits.clear();
        states.clear();
        adds.clear();
        removed.clear();
    }
    // A key is not a node: it is in the registry under the canvas.
    bool has(const std::string& key) { return registry_find(stage->ui, "test/c/view/" + key).is_object(); }
    Vec2 at(const std::string& key) {
        const Json found = registry_find(stage->ui, "test/c/view/" + key);
        REQUIRE_MESSAGE(found.is_object(), "no key " << key);
        const Json& r = found.at("rect");
        return {r.at(0).get<float>() + r.at(2).get<float>() * 0.5f, r.at(1).get<float>() + r.at(3).get<float>() * 0.5f};
    }
    // The transform of the picture, and where the canvas is in the window.
    CanvasTransform transform() {
        const Rect r = stage->at("c/view").rect;
        return canvas_transform(view, {r.w, r.h}, stage->scale, true);
    }
    Vec2 px(double t, double v) {
        const Rect r = stage->at("c/view").rect;
        const Vec2 p = transform().to_px(CanvasPoint{t, v});
        return {p.x + r.x, p.y + r.y};
    }
    void click(Vec2 p, std::uint8_t modifiers = 0, double when = -1.0) {
        Ui& ui = stage->ui;
        const double t = when < 0.0 ? ui.now() + 1.0 : when;
        ui.feed(InputEvent::move(p.x, p.y, t, modifiers));
        ui.feed(InputEvent::down(p.x, p.y, t, PointerButton::Primary, modifiers));
        ui.feed(InputEvent::up(p.x, p.y, t, PointerButton::Primary, modifiers));
        stage->frame();
    }
    // Every path of the picture, as points in canvas units.
    std::vector<std::vector<CanvasPoint>> paths(const Color& color) {
        // The curves are in the picture under the one of the pointer and the handles.
        const Canvas& picture = *stage->at("c/view").canvas->below;
        const CanvasTransform t = transform();
        std::vector<std::vector<CanvasPoint>> out;
        for (const CanvasOp& op : picture.ops) {
            if (op.kind != CanvasOp::Kind::Path || !(op.color == color) || op.count <= 5) continue;
            std::vector<CanvasPoint> line;
            for (std::uint32_t k = 0; k < op.count; ++k) line.push_back(t.to_canvas(picture.points[op.run + k]));
            out.push_back(std::move(line));
        }
        return out;
    }
    // The curve of the given palette colour.
    std::vector<CanvasPoint> drawn(int palette) {
        Color color = stage->ui.theme().syntax[std::size_t(palette)];
        color.a = static_cast<decltype(color.a)>(float(color.a) * 0.9f);
        auto all = paths(color);
        return all.size() == 1 ? all.front() : std::vector<CanvasPoint>{};
    }
};

// How far, in pixels, the picture of curve `c` is from what the engine gives at the same times; a time at a jump is
// taken from either side.
double worst_error(Bench& b, std::size_t c, const std::vector<CanvasPoint>& line) {
    const CanvasTransform t = b.transform();
    double worst = 0.0;
    for (const CanvasPoint& p : line) {
        const std::array<double, 3> times{p.x - 2e-3, p.x, p.x + 2e-3};
        std::array<double, 3> values{};
        b.model.sample(c, times, values);
        double best = 1e30;
        for (const double v : values) best = std::min(best, std::abs(v - p.y) * std::abs(t.sy));
        worst = std::max(worst, best);
    }
    return worst;
}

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

// A host that keeps the engine's tracks: what a panel does, so that the measure is of the widget.
struct KeptCurves : EngineCurves {
    mutable std::vector<std::pair<std::uint64_t, ClipTrack>> kept;
    mutable double hostSeconds = 0.0;  // what the host spent: its edits and its own copy of the tracks
    const ClipTrack& of(std::size_t i) const {
        if (kept.size() <= i) kept.resize(curves.size());
        if (kept[i].first != curves[i].revision) {
            const double from = fa::thread_cpu_seconds();
            kept[i] = {curves[i].revision, track(i)};
            hostSeconds += fa::thread_cpu_seconds() - from;
        }
        return kept[i].second;
    }
    CurveKeyPoint key(std::size_t i, std::size_t k) const override {
        CurveKeyPoint p = curves[i].keys[k];
        if (p.handles == CurveHandles::Auto) {
            p.in = double(of(i).keys[k].inTan[0]);
            p.out = double(of(i).keys[k].outTan[0]);
        }
        return p;
    }
    void sample(std::size_t i, std::span<const double> times, std::span<double> values) const override {
        const ClipTrack& t = of(i);
        std::array<float, 4> out{};
        for (std::size_t k = 0; k < times.size(); ++k) {
            if (!t.keys.empty()) sample_clip_track(t, float(times[k]), out, nullptr);
            values[k] = double(out[0]);
        }
    }
};

}  // namespace

TEST_CASE("curves: what is drawn is what the engine computes, for every kind of segment") {
    for (const CurveSegment segment : {CurveSegment::Linear, CurveSegment::Step, CurveSegment::Bezier}) {
        Bench b;
        b.model.add_curve("a", {{0, 0}, {1, 3}, {2, -1}, {4, 2}, {5, 2.5}}, segment, 1);
        Stage& s = b.start();
        CHECK(s.ui.errors().empty());
        const auto line = b.drawn(1);
        REQUIRE(line.size() >= 5);
        CHECK(worst_error(b, 0, line) < 0.6);
        // A curve that bends has points between its keys.
        if (segment == CurveSegment::Bezier) CHECK(line.size() > 50);
        CHECK(b.has("a:3"));
    }
    // fa::Curve, with its smooth interpolation and its flat ends.
    for (const CurveSegment segment : {CurveSegment::Smooth, CurveSegment::Step}) {
        Bench b;
        b.model.particle = true;
        b.model.add_curve("p", {{0.2, 0}, {0.5, 1}, {0.8, 0.25}}, segment, 2);
        b.start();
        b.view = {-0.1, -0.5, 500.0, 150.0};
        b.stage->frame();
        const auto line = b.drawn(2);
        REQUIRE(line.size() >= 4);
        CHECK(worst_error(b, 0, line) < 0.6);
        CHECK(line.front().x < 0.0);  // flat before the first key
        CHECK(line.back().x > 0.8);
    }
}

TEST_CASE("curves: the number keys pick each mode, and a curve takes only the modes it has") {
    Bench b;
    b.model.add_curve("a", {{0, 0}, {1, 3}, {2, -1}});
    Stage& s = b.start();
    b.click(b.at("a:2"));
    REQUIRE(b.selection.contains("a:2"));
    const auto key = [&]() -> const CurveKeyPoint& { return b.model.find(0, 2); };
    const auto pick = [&](UiKey k, CurveSegment segment, CurveHandles handles) {
        b.forget();
        s.press(k);
        REQUIRE(b.edits.size() == 1);
        CHECK(b.edits[0].started);
        CHECK(b.edits[0].ended);
        CHECK(key().segment == segment);
        CHECK(key().handles == handles);
        s.frame();
    };
    pick(UiKey::Num1, CurveSegment::Bezier, CurveHandles::Auto);
    pick(UiKey::Num2, CurveSegment::Bezier, CurveHandles::Free);
    CHECK(key().in == doctest::Approx(key().out));
    pick(UiKey::Num3, CurveSegment::Bezier, CurveHandles::Broken);
    pick(UiKey::Num5, CurveSegment::Step, CurveHandles::Broken);
    pick(UiKey::Num6, CurveSegment::Smooth, CurveHandles::Broken);
    pick(UiKey::Num4, CurveSegment::Linear, CurveHandles::Broken);

    b.model.curves[0].info.modes = curve_mode_bit(CurveMode::Linear) | curve_mode_bit(CurveMode::Step);
    ++b.model.set;
    s.frame();
    b.forget();
    s.press(UiKey::Num2);
    CHECK(b.edits.empty());
    CHECK(s.at("c/fields/mode/free").enabled == false);
    CHECK(s.at("c/fields/mode/step").enabled);
}

TEST_CASE("curves: a drag is one step, Escape puts everything back, and keys cross each other") {
    Bench b;
    b.model.add_curve("a", {{0, 0}, {1, 3}, {2, -1}, {3, 1}});
    Stage& s = b.start();
    b.click(b.at("a:2"));
    b.forget();
    const Vec2 from = b.at("a:2");
    s.drag(from, b.px(2.5, 2.0));
    CHECK(b.count(&CurveEdit::started) == 1);
    CHECK(b.count(&CurveEdit::ended) == 1);
    CHECK(b.count(&CurveEdit::cancelled) == 0);
    CHECK(b.model.find(0, 2).t == doctest::Approx(2.5).epsilon(0.02));
    CHECK(b.model.find(0, 2).value == doctest::Approx(2.0).epsilon(0.05));
    // Past the third key: the order is another, the ids are the same.
    CHECK(b.model.curves[0].keys[1].id == 3);
    CHECK(b.model.curves[0].keys[2].id == 2);
    CHECK(b.selection.contains("a:2"));

    // Right onto another key: they keep the least distance apart.
    s.frame();
    b.forget();
    s.drag(b.at("a:2"), b.at("a:3"));
    CHECK(b.model.find(0, 2).t - b.model.find(0, 3).t == doctest::Approx(0.01));
    const ClipTrack track = b.model.track(0);
    for (std::size_t k = 1; k < track.keys.size(); ++k) CHECK(track.keys[k].t > track.keys[k - 1].t);

    // Escape in the middle of a drag.
    s.frame();
    b.forget();
    b.click(b.at("a:1"));
    s.frame();
    b.forget();
    const CurveKeyPoint was = b.model.find(0, 1);
    const Vec2 start = b.at("a:1"), to = b.px(0.5, -0.5);
    s.ui.feed(InputEvent::move(start.x, start.y, s.ui.now() + 1.0));
    s.ui.feed(InputEvent::down(start.x, start.y, s.ui.now()));
    s.frame();
    s.ui.feed(InputEvent::move(to.x, to.y));
    s.frame();
    CHECK(b.model.find(0, 1).t != doctest::Approx(was.t));
    s.press(UiKey::Escape);
    s.ui.feed(InputEvent::up(to.x, to.y));
    s.frame();
    CHECK(b.count(&CurveEdit::cancelled) == 1);
    CHECK(b.count(&CurveEdit::ended) == 0);
    CHECK(b.model.find(0, 1) == was);
}

TEST_CASE("curves: many keys move and scale together, by the box, its handles and the keyboard") {
    Bench b;
    b.model.add_curve("a", {{1, 1}, {2, 2}, {3, 3}, {6, 0}});
    b.model.add_curve("z", {{1.5, -1}, {2.5, -2}});
    Stage& s = b.start();
    // A box around the first two keys of "a".
    s.drag(b.px(0.9, 2.4), b.px(2.3, 0.6));
    REQUIRE(b.selection.size() == 2);
    b.forget();
    s.press(UiKey::Right);
    REQUIRE(b.edits.size() == 1);
    CHECK(b.model.find(0, 1).t > 1.0);
    CHECK(b.model.find(0, 2).t - b.model.find(0, 1).t == doctest::Approx(1.0));
    CHECK(b.model.find(0, 3).t == 3.0);

    // The handle at the right of the box scales the times about the left.
    s.frame();
    b.forget();
    const double left = b.model.find(0, 1).t, right = b.model.find(0, 2).t;
    const Vec2 a = b.px(left, 1.0), z = b.px(right, 2.0);
    const Vec2 handle{z.x + 10.0f, (a.y + z.y) * 0.5f};
    const Vec2 to{handle.x + (b.px(1.0, 0).x - b.px(0.0, 0).x) * 2.0f, handle.y};
    s.drag(handle, to);
    CHECK(b.count(&CurveEdit::started) == 1);
    CHECK(b.count(&CurveEdit::ended) == 1);
    CHECK(b.model.find(0, 1).t == doctest::Approx(left).epsilon(0.02));
    CHECK(b.model.find(0, 2).t == doctest::Approx(right + 2.0).epsilon(0.02));
    CHECK(b.model.find(0, 2).value == 2.0);

    // Brackets: the times, with Shift the values, about the middle.
    s.frame();
    const double mid = (b.model.find(0, 1).t + b.model.find(0, 2).t) * 0.5;
    const double span = b.model.find(0, 2).t - b.model.find(0, 1).t;
    s.press(UiKey::RightBracket);
    CHECK(b.model.find(0, 2).t - b.model.find(0, 1).t == doctest::Approx(span * 1.1));
    CHECK((b.model.find(0, 2).t + b.model.find(0, 1).t) * 0.5 == doctest::Approx(mid));
    s.press(UiKey::LeftBracket, mods::kShift);
    CHECK(b.model.find(0, 2).value - b.model.find(0, 1).value == doctest::Approx(1.0 / 1.1));

    // All of them, both curves; Delete asks for all.
    s.frame();
    s.press(UiKey::A, s.mod());
    CHECK(b.selection.size() == 6);
    b.forget();
    s.press(UiKey::Delete);
    CHECK(b.removed.size() == 6);
    s.frame();
    CHECK(b.model.curves[0].keys.empty());
    CHECK(s.ui.errors().empty());
}

TEST_CASE("curves: a move lands on frames and on lines, Shift keeps to one axis and Alt to nothing") {
    Bench b;
    b.model.add_curve("a", {{0, 0}, {1, 1}, {4, 4}});
    b.props.fps = 10.0;
    Stage& s = b.start();
    b.click(b.at("a:2"));
    s.drag(b.at("a:2"), b.px(2.234, 2.0));
    CHECK(b.model.find(0, 2).t == doctest::Approx(2.2));
    s.frame();
    const auto drag_with = [&](Vec2 to, std::uint8_t held) {
        const Vec2 from = b.at("a:2");
        const double t = s.ui.now() + 1.0;
        s.ui.feed(InputEvent::move(from.x, from.y, t, held));
        s.ui.feed(InputEvent::down(from.x, from.y, t, PointerButton::Primary, held));
        s.frame();
        s.ui.feed(InputEvent::move(to.x, to.y, t, held));
        s.frame();
        s.ui.feed(InputEvent::up(to.x, to.y, t, PointerButton::Primary, held));
        s.frame();
        s.frame();
    };
    drag_with(b.px(1.2345, 2.1), mods::kAlt);
    CHECK(b.model.find(0, 2).t != doctest::Approx(1.2).epsilon(0.001));
    const double value = b.model.find(0, 2).value;
    // Shift adds to the selection on a press, and a drag along the times keeps the value.
    drag_with(b.px(3.0, value + 0.2), mods::kShift);
    CHECK(b.model.find(0, 2).value == value);
    CHECK(b.model.find(0, 2).t == doctest::Approx(3.0).epsilon(0.02));
    // Past the time of the first there is: held.
    drag_with(b.px(-1.0, value), 0);
    CHECK(b.model.find(0, 2).t >= 0.0);
}

TEST_CASE("curves: a handle sets both slopes of a free key, one with Alt") {
    Bench b;
    b.model.add_curve("a", {{0, 0}, {2, 1}, {4, 0}}, CurveSegment::Bezier);
    Stage& s = b.start();
    b.click(b.at("a:2"));
    s.frame();
    // The slope at the middle key is flat: its handles go straight to the sides.
    const Vec2 key = b.px(2, 1);
    const Vec2 out{key.x + 40.0f * s.scale, key.y};
    b.forget();
    s.drag(out, b.px(3.0, 2.0));
    CHECK(b.count(&CurveEdit::started) == 1);
    CHECK(b.count(&CurveEdit::ended) == 1);
    CHECK(b.model.find(0, 2).handles == CurveHandles::Free);
    CHECK(b.model.find(0, 2).out == doctest::Approx(1.0).epsilon(0.05));
    CHECK(b.model.find(0, 2).in == b.model.find(0, 2).out);
    CHECK(b.model.find(0, 2).t == 2.0);
    s.frame();
    // The arriving handle is now at 1 per second: with Alt it goes alone.
    const Vec2 a = b.px(1.0, 0.0);
    const float dx = key.x - a.x, dy = key.y - a.y, length = std::hypot(dx, dy);
    const Vec2 in{key.x - dx / length * 40.0f * s.scale, key.y - dy / length * 40.0f * s.scale};
    const Vec2 to = b.px(1.0, 2.0);
    const double t = s.ui.now() + 1.0;
    s.ui.feed(InputEvent::move(in.x, in.y, t, mods::kAlt));
    s.ui.feed(InputEvent::down(in.x, in.y, t, PointerButton::Primary, mods::kAlt));
    s.frame();
    s.ui.feed(InputEvent::move(to.x, to.y, t, mods::kAlt));
    s.frame();
    s.ui.feed(InputEvent::up(to.x, to.y, t, PointerButton::Primary, mods::kAlt));
    s.frame();
    CHECK(b.model.find(0, 2).handles == CurveHandles::Broken);
    CHECK(b.model.find(0, 2).in == doctest::Approx(-1.0).epsilon(0.05));
    CHECK(b.model.find(0, 2).out == doctest::Approx(1.0).epsilon(0.05));
}

TEST_CASE("curves: a double click and N add a key on the curve, and the fields set the selected ones") {
    Bench b;
    b.model.add_curve("a", {{0, 0}, {4, 4}});
    b.props.playhead = 1.0;
    Stage& s = b.start();
    const Vec2 on = b.px(3.0, 3.0);
    b.click(on, 0, 100.0);
    b.click(on, 0, 100.05);
    REQUIRE(b.adds.size() == 1);
    CHECK(b.adds[0].key.t == doctest::Approx(3.0).epsilon(0.02));
    CHECK(b.adds[0].key.value == doctest::Approx(b.adds[0].key.t));  // on the line
    s.frame();
    s.focus("c/view");
    s.press(UiKey::N);
    REQUIRE(b.adds.size() == 2);
    CHECK(b.adds[1].key.t == 1.0);
    CHECK(b.adds[1].key.value == doctest::Approx(1.0));
    s.frame();
    s.press(UiKey::N);
    CHECK(b.adds.size() == 2);  // there is one there

    b.click(b.at("a:2"));
    s.frame();
    b.forget();
    s.focus("c/fields/value-box/value");
    s.press(UiKey::Enter);
    s.press(UiKey::A, s.mod());
    s.type("7");
    s.press(UiKey::Enter);
    CHECK(b.model.find(0, 2).value == 7.0);
    CHECK(b.count(&CurveEdit::started) == 1);
    CHECK(b.count(&CurveEdit::ended) == 1);

    // With nothing selected they say why they are off.
    b.selection.clear();
    s.ui.invalidate();
    s.frame();
    CHECK_FALSE(s.at("c/fields/value-box/value").enabled);
    CHECK(s.at("c/fields/value-box/value").reason == "No key selected");
}

TEST_CASE("curves: values that make no sense draw something sensible and report what is wrong") {
    const double nan = std::numeric_limits<double>::quiet_NaN(), inf = std::numeric_limits<double>::infinity();
    Bench b;
    b.model.add_curve("none", {});
    b.model.add_curve("one", {{1, 1}});
    b.model.add_curve("same", {{2, 0}, {2, 5}, {2, -5}});
    b.model.add_curve("wild", {{nan, inf}, {-inf, nan}, {1e300, -1e300}, {3, 1e-300}}, CurveSegment::Bezier);
    Stage& s = b.start();
    CHECK(s.ui.errors().empty());
    CHECK(std::isfinite(b.view.x));
    CHECK(std::isfinite(b.view.y));
    CHECK(b.view.zoomX > 0.0);
    CHECK(b.view.zoomY > 0.0);
    for (const Canvas* layer : {s.at("c/view").canvas.get(), s.at("c/view").canvas->below.get()}) {
        REQUIRE(layer);
        for (const CanvasOp& op : layer->ops)
            for (const Vec2& p : op.p) CHECK(std::isfinite(p.x + p.y));
        for (const Vec2& p : layer->points) CHECK(std::isfinite(p.x + p.y));
    }
    s.focus("c/view");
    s.press(UiKey::A, s.mod());
    s.press(UiKey::Right);
    s.press(UiKey::RightBracket);
    s.press(UiKey::F);
    s.frame();
    CHECK(std::isfinite(b.view.zoomX));

    // Two keys with one id, and two curves with one key.
    Bench twice;
    twice.model.add_curve("a", {{0, 0}, {1, 1}});
    twice.model.curves[0].keys[1].id = 1;
    twice.model.add_curve("a", {{0, 2}});
    Stage& w = twice.start();
    REQUIRE_FALSE(w.ui.errors().empty());
    CHECK(w.ui.errors()[0].path == "test/c/c-keys");

    // No keys at all, then some: they are shown.
    Bench empty;
    empty.props.placeholder = literal_text("No curves");
    Stage& e = empty.start();
    CHECK(e.ui.errors().empty());
    empty.model.add_curve("a", {{100, 50}, {200, 60}});
    e.ui.invalidate();
    e.frame();
    e.frame();
    CHECK(empty.has("a:1"));
    const Rect r = e.at("c/view").rect;
    const Vec2 p = empty.at("a:1");
    CHECK(p.x > r.x);
    CHECK(p.x < r.x + r.w);
}

TEST_CASE("curves: the cost follows what is on screen, and a still editor asks for no frame") {
    const auto many = [](Bench& b, int keys) {
        for (int c = 0; c < 4; ++c) {
            std::vector<std::pair<double, double>> at;
            for (int k = 0; k < keys; ++k) at.emplace_back(double(k), double((k + c) % 7));
            b.model.add_curve("c" + std::to_string(c), at, CurveSegment::Bezier);
        }
        b.view = {0.0, -1.0, 40.0, 40.0};
    };
    Bench few, big;
    many(few, 100);
    many(big, 2000);
    Stage& a = few.start();
    Stage& z = big.start();
    CHECK(few.last.visible > 0);
    CHECK(few.last.visible == big.last.visible);
    const auto cost = [](Stage& s) {
        const std::uint64_t before = s.ui.work();
        s.frame();
        return s.ui.work() - before;
    };
    CHECK(cost(a) == cost(z));
    CHECK(still(a));
    CHECK(still(z));
    CHECK(z.at("c/view").canvas->below->points.size() == a.at("c/view").canvas->below->points.size());
}

// A drag held over several builds, to change the model under it.
struct Held {
    Stage& s;
    Vec2 at;
    double time;
    Held(Stage& stage, Vec2 from) : s(stage), at(from), time(stage.ui.now() + 1.0) {
        s.ui.feed(InputEvent::move(at.x, at.y, time));
        s.ui.feed(InputEvent::down(at.x, at.y, time));
        s.frame();
    }
    void to(Vec2 p) {
        at = p;
        s.ui.feed(InputEvent::move(at.x, at.y, time));
        s.frame();
    }
    void up() {
        s.ui.feed(InputEvent::up(at.x, at.y, time));
        s.frame();
    }
};

// Types `text` in a field and leaves it being typed.
void type_in(Stage& s, const std::string& field, const std::string& text) {
    s.focus(field);
    s.press(UiKey::Enter);
    s.press(UiKey::A, s.mod());
    s.type(text);
}

Vec2 centre(Stage& s, const std::string& id) {
    const Rect r = s.at(id).rect;
    return {r.x + r.w * 0.5f, r.y + r.h * 0.5f};
}

void insert(Bench& b, std::uint32_t id, double t, double value) {
    CurveKeyPoint p = b.model.curves[0].keys.front();
    p.id = id;
    p.t = t;
    p.value = value;
    b.model.curves[0].keys.push_back(p);
    b.model.sort(0);
}

void erase(Bench& b, std::uint32_t id) {
    std::erase_if(b.model.curves[0].keys, [&](const CurveKeyPoint& p) { return p.id == id; });
    ++b.model.curves[0].revision;
}

TEST_CASE("curves: a key of a canvas that is off gets one coat of paint under the pointer") {
    Bench b;
    b.model.add_curve("a", {{0, 0}, {2, 1}, {4, 2}});
    b.props.enabled = false;
    Stage& s = b.start();
    // Everything the two pictures hold: a second coat of half transparent ink would show.
    const auto painted = [&] {
        const Canvas* top = s.at("c/view").canvas.get();
        std::size_t n = 0;
        for (const Canvas* c : {top, top->below.get()})
            if (c) n += c->ops.size() + c->under.size() + c->quads.size() + c->lines.size() + c->over.size();
        return n;
    };
    s.frame();
    const std::size_t at_rest = painted();
    const Vec2 key = b.px(2, 1);
    s.ui.feed(InputEvent::move(key.x, key.y, s.ui.now() + 1.0));
    s.frame();
    s.frame();
    CHECK(painted() == at_rest);
}

TEST_CASE("curves: what is typed in a field goes to the key it was typed for") {
    Bench b;
    b.model.add_curve("a", {{0, 0}, {2, 1}, {4, 2}});
    Stage& s = b.start();
    b.click(b.at("a:2"));
    s.frame();
    type_in(s, "c/fields/value-box/value", "7");
    b.click(b.at("a:3"));
    s.frame();
    CHECK(b.model.find(0, 2).value == 7.0);
    CHECK(b.model.find(0, 3).value == 2.0);
    CHECK(b.selection.contains("a:3"));

    // A click on nothing keeps the text too.
    type_in(s, "c/fields/value-box/value", "5");
    b.click(b.px(1.0, 1.8));
    s.frame();
    CHECK(b.selection.keys.empty());
    CHECK(b.model.find(0, 3).value == 5.0);
}

TEST_CASE("curves: a handle pressed while a value is typed starts from the value typed") {
    Bench b;
    b.model.add_curve("a", {{0, 0}, {2, 1}, {4, 0}}, CurveSegment::Bezier);
    Stage& s = b.start();
    b.click(b.at("a:2"));
    s.frame();
    type_in(s, "c/fields/value-box/value", "7");
    // Where the handle that leaves the key is: the text is committed by the press.
    const Vec2 key = b.px(2, 1);
    s.drag({key.x + 40.0f * s.scale, key.y}, b.px(3.0, 2.0));
    CHECK(b.model.find(0, 2).value == 7.0);
    CHECK(b.model.find(0, 2).handles == CurveHandles::Free);
    CHECK(b.model.find(0, 2).out == doctest::Approx(-5.0).epsilon(0.05));
}

TEST_CASE("curves: a handle pressed and moved in one build while a value is typed keeps the value and the move") {
    for (const bool flick : {false, true}) {  // let go in that build too
        CAPTURE(flick);
        Bench b;
        b.model.add_curve("a", {{0, 0}, {2, 1}, {4, 0}}, CurveSegment::Bezier);
        Stage& s = b.start();
        b.click(b.at("a:2"));
        s.frame();
        type_in(s, "c/fields/value-box/value", "7");
        const Vec2 key = b.px(2, 1);
        const Vec2 to = b.px(3.0, 2.0);
        s.ui.feed(InputEvent::down(key.x + 40.0f * s.scale, key.y));
        s.ui.feed(InputEvent::move(to.x, to.y));
        if (flick) s.ui.feed(InputEvent::up(to.x, to.y));
        for (int i = 0; i < 3; ++i) s.frame();
        if (!flick) s.ui.feed(InputEvent::up(to.x, to.y));
        for (int i = 0; i < 3; ++i) s.frame();
        CHECK(b.model.find(0, 2).value == 7.0);
        CHECK(b.model.find(0, 2).handles == CurveHandles::Free);
        CHECK(b.model.find(0, 2).out == doctest::Approx(-5.0).epsilon(0.05));
    }
}

TEST_CASE("curves: a mode clicked while a value is typed keeps both, each as its own edit") {
    Bench b;
    b.model.add_curve("a", {{0, 0}, {2, 1}, {4, 0}}, CurveSegment::Bezier);
    Stage& s = b.start();
    b.click(b.at("a:2"));
    s.frame();
    type_in(s, "c/fields/value-box/value", "7");
    b.forget();
    b.click(centre(s, "c/fields/mode/linear"));
    s.frame();
    CHECK(b.model.find(0, 2).value == 7.0);
    CHECK(b.model.find(0, 2).segment == CurveSegment::Linear);
    CHECK(b.edits.size() == 2);
    CHECK(b.count(&CurveEdit::ended) == 2);
}

TEST_CASE("curves: what an unchanged frame and a pointer move cost does not follow how many keys are selected") {
    const auto made = [](Bench& b, std::size_t selected) {
        std::vector<std::pair<double, double>> at;
        for (int k = 0; k < 10'000; ++k) at.emplace_back(double(k), double(k % 7));
        b.model.add_curve("a", at, CurveSegment::Linear);
        for (std::size_t k = 0; k < selected; ++k) b.selection.keys.insert("a:" + std::to_string(k + 1));
        b.props.selectionRevision = 1;
        b.view = {0.0, -1.0, 0.06, 40.0};
    };
    Bench few, many;
    made(few, 100);
    made(many, 10'000);
    std::array<std::uint64_t, 2> still_{}, moved{};
    std::size_t n = 0;
    for (Bench* b : {&few, &many}) {
        Stage& s = b->start();
        s.frame();
        const auto cost = [&] {
            const std::uint64_t before = s.ui.work();
            s.frame();
            return s.ui.work() - before;
        };
        still_[n] = cost();
        const Vec2 p = b->px(3000.0, 4.5);
        s.ui.feed(InputEvent::move(p.x, p.y, s.ui.now() + 1.0));
        moved[n] = cost();
        ++n;
    }
    CHECK(still_[0] == still_[1]);
    CHECK(moved[0] == moved[1]);
}

TEST_CASE("curves: a drag and an arrow on a field move by a frame or by the grid, whatever its limits") {
    for (const double fps : {0.0, 24.0}) {
        CAPTURE(fps);
        Bench b;
        b.model.add_curve("a", {{2, 1}, {60, 2}});
        b.model.first = -kCanvasLimit;
        b.props.fps = fps;
        b.view = {0.0, -1.0, 100.0, 100.0};
        Stage& s = b.start();
        b.click(b.at("a:1"));
        s.frame();
        // Without frames: the grid's step at 100 pixels a second.
        const double step = fps > 0.0 ? 1.0 / fps : 0.1;
        const Vec2 time = centre(s, "c/fields/time-box/time");
        s.drag(time, {time.x + 40.0f * s.scale, time.y});
        const double moved = b.model.find(0, 1).t;
        CHECK(moved == doctest::Approx(2.0 + 10.0 * step).epsilon(0.001));
        if (fps > 0.0) CHECK(moved * fps == doctest::Approx(std::round(moved * fps)).epsilon(1e-9));
        s.focus("c/fields/time-box/time");
        s.press(UiKey::Right);
        CHECK(b.model.find(0, 1).t == doctest::Approx(moved + step).epsilon(0.001));
        const Vec2 value = centre(s, "c/fields/value-box/value");
        s.drag(value, {value.x + 40.0f * s.scale, value.y});
        CHECK(b.model.find(0, 1).value == doctest::Approx(2.0));
    }
}

TEST_CASE("curves: keys added under a gesture leave it going, and a removed one cancels it once") {
    const auto two = [](Bench& b) {
        b.model.add_curve("a", {{0, 0}, {2, 1}, {4, 0}});
        return &b.start();
    };
    for (const bool gone : {false, true}) {
        CAPTURE(gone);
        {
            INFO("a move of the canvas");
            Bench b;
            Stage& s = *two(b);
            b.click(b.at("a:2"));
            s.frame();
            b.forget();
            const Vec2 from = b.at("a:2");
            Held held(s, from);
            held.to({from.x, from.y - 30.0f});
            if (gone)
                erase(b, 2);
            else
                insert(b, 50, 1.0, -1.0);
            s.frame();
            held.to({from.x, from.y - 60.0f});
            held.up();
            CHECK(b.count(&CurveEdit::cancelled) == (gone ? 1 : 0));
            CHECK(b.count(&CurveEdit::ended) == (gone ? 0 : 1));
            CHECK(b.count(&CurveEdit::started) == 1);
            if (!gone) CHECK(b.model.find(0, 2).value > 1.2);
            CHECK(b.model.find(0, 3).value == 0.0);
        }
        {
            INFO("a drag of a field");
            Bench b;
            Stage& s = *two(b);
            b.click(b.at("a:2"));
            s.frame();
            b.forget();
            const Vec2 from = centre(s, "c/fields/value-box/value");
            Held held(s, from);
            held.to({from.x + 30.0f, from.y});
            if (gone)
                erase(b, 2);
            else
                insert(b, 50, 1.0, -1.0);
            s.frame();
            held.to({from.x + 60.0f, from.y});
            held.up();
            CHECK(b.count(&CurveEdit::started) == 1);
            CHECK(b.count(&CurveEdit::cancelled) == (gone ? 1 : 0));
            CHECK(b.count(&CurveEdit::ended) == (gone ? 0 : 1));
            if (!gone) CHECK(b.model.find(0, 2).value > 1.0);
            CHECK(b.model.find(0, 50).value == (gone ? 0.0 : -1.0));
        }
        {
            INFO("a field being typed in");
            Bench b;
            Stage& s = *two(b);
            b.click(b.at("a:2"));
            s.frame();
            b.forget();
            type_in(s, "c/fields/value-box/value", "7");
            if (gone)
                erase(b, 2);
            else
                insert(b, 50, 1.0, -1.0);
            s.frame();
            s.press(UiKey::Enter);
            s.frame();
            CHECK(b.count(&CurveEdit::ended) == (gone ? 0 : 1));
            if (!gone) CHECK(b.model.find(0, 2).value == 7.0);
            CHECK(b.model.find(0, 1).value == 0.0);
            CHECK(b.model.find(0, 3).value == 0.0);
        }
    }
}

TEST_CASE("curves: every stretch wider than a column is drawn as it is evaluated, however many keys there are") {
    Bench b;
    std::vector<std::pair<double, double>> at;
    for (int k = 0; k < 400; ++k) at.emplace_back(double(k) / 399.0, (k % 2) ? 0.2 : 0.0);
    at.emplace_back(4.0, 3.0);
    at.emplace_back(10.0, 1.0);
    b.model.add_curve("a", at, CurveSegment::Bezier, 1);
    for (CurveKeyPoint& p : b.model.curves[0].keys) p.segment = CurveSegment::Linear;
    b.model.curves[0].keys[399].segment = CurveSegment::Step;
    b.model.curves[0].keys[400].segment = CurveSegment::Bezier;
    b.view = {-2.0, -1.0, 50.0, 60.0};
    Stage& s = b.start();
    const auto line = b.drawn(1);
    std::vector<CanvasPoint> after;
    int before = 0, past = 0;
    for (const CanvasPoint& p : line) {
        if (p.x > 1.05) after.push_back(p);
        if (p.x < -0.01) {
            ++before;
            CHECK(std::abs(p.y) < 0.02);
        }
        if (p.x > 10.01) {
            ++past;
            CHECK(std::abs(p.y - 1.0) < 0.02);
        }
    }
    CHECK(after.size() > 20);
    CHECK(worst_error(b, 0, after) < 0.6);
    CHECK(before > 0);
    CHECK(past > 0);
    CHECK(s.ui.errors().empty());
}

TEST_CASE("curves: a long line leaves a crowded column from its last key and comes in at its first one") {
    Bench b;
    b.model.add_curve("a", {{0, 2}, {4, 2}, {4.003, 4}, {4.006, 0}, {4.009, 2}, {8, 2}}, CurveSegment::Linear, 1);
    b.view = {-2.0, -1.0, 50.0, 60.0};
    b.start();
    const auto line = b.drawn(1);
    REQUIRE(line.size() > 5);
    int stretches = 0;
    double least = 2.0, most = 2.0;
    for (std::size_t k = 0; k < line.size(); ++k) {
        least = std::min(least, line[k].y), most = std::max(most, line[k].y);
        if (k == 0 || line[k].x - line[k - 1].x < 0.5) continue;
        ++stretches;
        CHECK(std::abs(line[k].y - 2.0) < 0.02);
        CHECK(std::abs(line[k - 1].y - 2.0) < 0.02);
    }
    CHECK(stretches >= 2);
    CHECK(least < 0.1);
    CHECK(most > 3.9);
}

TEST_CASE("curves: turning the handle of one key does not read all the selected ones again") {
    std::array<std::uint64_t, 2> moved{};
    std::size_t n = 0;
    for (const std::size_t selected : {std::size_t(100), std::size_t(2'000)}) {
        Bench b;
        std::vector<std::pair<double, double>> at;
        for (int k = 0; k < 2'000; ++k) at.emplace_back(double(k), 1.0);
        b.model.add_curve("a", at, CurveSegment::Bezier);
        for (std::size_t k = 0; k < selected; ++k) b.selection.keys.insert("a:" + std::to_string(k + 1));
        b.props.selectionRevision = 1;
        b.view = {-1.0, -1.0, 200.0, 100.0};
        Stage& s = b.start();
        s.frame();
        const Vec2 key = b.px(2, 1);
        Held held(s, {key.x + 40.0f * s.scale, key.y});
        held.to({key.x + 40.0f * s.scale, key.y - 20.0f});
        const std::uint64_t before = s.ui.work();
        held.to({key.x + 40.0f * s.scale, key.y - 30.0f});
        moved[n++] = s.ui.work() - before;
        held.up();
        s.frame();
        CHECK(b.model.find(0, 3).out > 0.0);
        CHECK(b.model.find(0, 4).out == 0.0);
    }
    CHECK(moved[0] == moved[1]);
}

TEST_CASE("curves: a press on a handle is the handle's, and a key nearer than its tip takes it") {
    Bench b;
    b.model.add_curve("a", {{0, 1}, {2, 1}, {2.44, 1}}, CurveSegment::Bezier);
    b.view = {-1.0, -1.0, 100.0, 100.0};
    Stage& s = b.start();
    b.click(b.at("a:2"));
    s.frame();
    b.forget();
    const Vec2 key = b.px(2, 1);
    // A double click on the tip of the handle that goes left.
    const Vec2 tip{key.x - 40.0f * s.scale, key.y};
    const double t = s.ui.now() + 1.0;
    b.click(tip, 0, t);
    b.click(tip, 0, t + 0.05);
    s.frame();
    CHECK(b.adds.empty());
    CHECK(b.selection.contains("a:2"));
    CHECK(b.edits.empty());
    // A pixel from the next key and three from the tip of the other handle: the key's.
    b.click({key.x + 43.0f * s.scale, key.y}, 0, t + 2.0);
    s.frame();
    CHECK(b.selection.contains("a:3"));
    CHECK_FALSE(b.selection.contains("a:2"));
}

TEST_CASE("curves: what changes nothing is no step") {
    Bench b;
    b.model.add_curve("a", {{0, 0}, {2, 1}});
    Stage& s = b.start();
    b.click(b.at("a:1"));
    s.frame();
    b.forget();
    s.focus("c/view");
    s.press(UiKey::Num4);  // linear already
    s.press(UiKey::Left);  // at the first time there is
    s.press(UiKey::RightBracket);
    s.press(UiKey::RightBracket, mods::kShift);
    CHECK(b.edits.empty());
    s.focus("c/fields/time-box/time");
    s.press(UiKey::Left);
    CHECK(b.edits.empty());
    const Vec2 at = b.at("a:1");
    Held held(s, at);
    held.to({at.x - 30.0f, at.y});
    held.up();
    // A move of the canvas reports that it began and ended; nothing in it is another value.
    CHECK(b.model.find(0, 1).t == 0.0);
}

TEST_CASE("curves: the slope fields pick only the kinds their curve has") {
    Bench b;
    b.model.add_curve("a", {{0, 0}, {2, 1}, {4, 0}}, CurveSegment::Bezier);
    b.model.curves[0].info.modes = curve_mode_bit(CurveMode::Auto) | curve_mode_bit(CurveMode::Linear);
    Stage& s = b.start();
    b.click(b.at("a:2"));
    s.frame();
    CHECK_FALSE(s.at("c/fields/out-box/out").enabled);
    CHECK(s.at("c/fields/out-box/out").reason == "This curve has no keys of this kind");

    b.model.curves[0].info.modes |= curve_mode_bit(CurveMode::Broken);
    ++b.model.set;
    s.ui.invalidate();
    s.frame();
    s.frame();
    type_in(s, "c/fields/out-box/out", "3");
    s.press(UiKey::Enter);
    CHECK(b.model.find(0, 2).handles == CurveHandles::Broken);
    CHECK(b.model.find(0, 2).out == 3.0);
    CHECK(b.model.find(0, 2).in == doctest::Approx(0.0));
}

TEST_CASE("curves: far into a curve the lines are cut to what is seen, not bent") {
    Bench b;
    b.model.add_curve("a", {{0, 0}, {10, 1}}, CurveSegment::Linear, 1);
    const double zoom = 1.0e6;
    b.view = {5.0 - 200.0 / zoom, 0.5 - 150.0 / zoom, zoom, zoom};
    Stage& s = b.start();
    const Canvas& picture = *s.at("c/view").canvas->below;
    const Rect r = s.at("c/view").rect;
    Color color = s.ui.theme().syntax[1];
    color.a = static_cast<decltype(color.a)>(float(color.a) * 0.9f);
    std::vector<CanvasPoint> line;
    for (const CanvasOp& op : picture.ops) {
        if (op.kind != CanvasOp::Kind::Path || !(op.color == color)) continue;
        for (std::uint32_t k = 0; k < op.count; ++k) {
            const Vec2 p = picture.points[op.run + k];
            CHECK(std::abs(p.x) < r.w * s.scale + 40.0f);
            CHECK(std::abs(p.y) < r.h * s.scale + 40.0f);
            line.push_back(b.transform().to_canvas(p));
        }
    }
    REQUIRE(line.size() >= 2);
    CHECK(worst_error(b, 0, line) < 0.6);
}

TEST_CASE("curves: a selection the host changes is shown, handles and fields") {
    Bench b;
    b.model.add_curve("a", {{0, 0}, {2, 1}, {4, 2}});
    Stage& s = b.start();
    b.click(b.at("a:2"));
    s.frame();
    CHECK(s.at("c/fields/value-box/value").value == 1.0);
    b.selection.select("a:3");  // as many keys as before
    s.ui.invalidate();
    s.frame();
    CHECK(s.at("c/fields/value-box/value").value == 2.0);
}

TEST_CASE("curves: a vertical move leaves the times, of a key past a limit too") {
    Bench b;
    b.model.add_curve("a", {{-2, 0}, {1, 1}});
    Stage& s = b.start();
    s.focus("c/view");
    s.press(UiKey::A, s.mod());
    s.press(UiKey::Up);
    CHECK(b.model.find(0, 1).t == -2.0);
    CHECK(b.model.find(0, 2).t == 1.0);
    CHECK(b.model.find(0, 1).value > 0.0);
    s.frame();
    const double was = b.model.find(0, 2).value;
    const Vec2 at = b.at("a:2");
    s.drag(at, {at.x, at.y - 40.0f});
    CHECK(b.model.find(0, 2).value > was);
    CHECK(b.model.find(0, 1).t == -2.0);
    CHECK(b.model.find(0, 2).t == 1.0);
    s.press(UiKey::RightBracket, mods::kShift);
    CHECK(b.model.find(0, 1).t == -2.0);
}

TEST_CASE("curves: a double click on a curve that cannot be edited adds nothing anywhere") {
    Bench b;
    b.model.add_curve("a", {{0, 0}, {4, 0}});
    b.model.add_curve("fixed", {{0, 4}, {4, 4}});
    b.model.curves[1].info.editable = false;
    Stage& s = b.start();
    const Vec2 on = b.px(2.0, 4.0);
    b.click(on, 0, 100.0);
    b.click(on, 0, 100.05);
    s.frame();
    CHECK(b.adds.empty());
}

// The times are written out; the checks on them are safety nets far above what they take.
TEST_CASE("curves: what 20 curves and 2,000 keys cost") {
    KeptCurves model;
    for (int c = 0; c < 20; ++c) {
        std::vector<std::pair<double, double>> at;
        for (int k = 0; k < 100; ++k) at.emplace_back(double(k) * 0.1, double(c) + std::sin(double(k + c)) * 0.4);
        model.add_curve("c" + std::to_string(c), at, CurveSegment::Bezier, c % 7);
    }
    CanvasView view;
    Selection selection;
    CurveEditorResult last;
    Stage s([&](Ui& ui) {
        CurveEditorProps props;
        props.name = literal_text("Curves");
        props.model = &model;
        props.view = &view;
        props.selection = &selection;
        props.layout.width = 760;
        props.layout.height = 560;
        last = curve_editor(ui, "c", props);
        model.apply(last);
    });
    IconAtlas icons;
    icons.attach(5);
    fa::render::UiGlyphAtlas glyphs;
    std::vector<fa::render::UiGlyphQuad> scratch;
    DrawList list;
    const auto painted = [&] {
        glyphs.begin_frame();
        icons.begin_frame();
        list.begin({s.width, s.height, s.scale}, icons.white());
        paint(s.ui, list, icons, glyphs, scratch);
        CHECK(list.dropped() == 0);
    };
    const auto frames = [&](const std::string& what, const std::function<void(int)>& step) {
        std::vector<double> times;
        for (int i = 1; i <= 200; ++i) {
            const double from = fa::thread_cpu_seconds();
            step(i);
            s.frame();
            painted();
            times.push_back((fa::thread_cpu_seconds() - from) * 1000.0);
        }
        std::sort(times.begin(), times.end());
        MESSAGE(what << ": median " << times[100] << " ms, 99th percentile " << times[198] << " ms, worst "
                     << times.back() << " ms, " << last.visible << " keys on screen");
        CHECK(times[100] < 250.0);
    };
    s.frame();
    s.frame();
    painted();
    CHECK(last.visible == 2000);
    const CanvasView all = view;
    CanvasView near_view = all;
    near_view.zoomX *= 5.0;
    near_view.zoomY *= 4.0;
    for (const CanvasView& base : {all, near_view}) {
        const std::string what = base.zoomX == all.zoomX ? "all on screen" : "zoomed in";
        view = base;
        frames(what + ", panning", [&](int i) { view.x = base.x + (i % 50) * 3.0 / base.zoomX; });
        view = base;
        frames(what + ", zooming", [&](int i) {
            view.zoomX = base.zoomX * std::pow(1.02, i % 40);
            view.zoomY = base.zoomY * std::pow(1.02, i % 40);
        });
        view = base;
        s.frame();
    }
    view = all;
    s.frame();
    const Rect r = s.at("c/view").rect;
    const auto drag = [&](const std::string& what, Vec2 from, float dx, float dy) {
        s.ui.feed(InputEvent::move(from.x, from.y));
        s.ui.feed(InputEvent::down(from.x, from.y));
        s.frame();
        frames(what, [&](int i) { s.ui.feed(InputEvent::move(from.x + dx * float(i), from.y + dy * float(i))); });
        const double released = fa::thread_cpu_seconds();
        s.ui.feed(InputEvent::up(from.x + dx * 200.0f, from.y + dy * 200.0f));
        s.frame();
        painted();
        MESSAGE(what << ": the release " << (fa::thread_cpu_seconds() - released) * 1000.0 << " ms");
    };
    // From the margin the fit leaves around the keys.
    const Vec2 corner = canvas_transform(view, {r.w, r.h}, s.scale, true).to_px(CanvasPoint{0.0, 19.4});
    drag("a box over the keys", {r.x + corner.x - 12.0f, r.y + corner.y - 12.0f}, 3.0f, 2.0f);
    CHECK(selection.keys.size() > 500);
    selection.select("c10:50");
    s.frame();
    const auto key_px = [&](std::size_t c, std::uint32_t id) {
        const CurveKeyPoint& p = model.find(c, id);
        const Vec2 px = canvas_transform(view, {r.w, r.h}, s.scale, true).to_px(CanvasPoint{p.t, p.value});
        return Vec2{r.x + px.x, r.y + px.y};
    };
    const CurveKeyPoint was = model.find(10, 50);
    drag("one key dragged", key_px(10, 50), 0.5f, -0.25f);
    CHECK(model.find(10, 50).value != was.value);
    s.ui.set_focus("test/c/view");
    s.press(UiKey::A, s.mod());
    CHECK(selection.keys.size() == 2000);
    frames("all selected and panned", [&](int i) { view.x = all.x + (i % 50) * 3.0 / all.zoomX; });
    view = all;
    s.frame();
    drag("all selected and dragged", key_px(10, 50), 0.5f, -0.25f);
    CHECK(still(s));
}

// The limit: a motion clip of 100,000 keys, the host's share of each frame apart from the widget's. It takes minutes in
// a Debug build, so it runs only when asked for: fa_test_toolui -tc="curves: what 100,000 keys cost" -ns, on Release.
TEST_CASE("curves: what 100,000 keys cost" * doctest::skip()) {
    constexpr int kCount = 30;
    KeptCurves model;
    for (int c = 0; c < 100; ++c) {
        std::vector<std::pair<double, double>> at;
        for (int k = 0; k < 1000; ++k) at.emplace_back(double(k) * 0.01, double(c) + std::sin(double(k + c)) * 0.4);
        model.add_curve("c" + std::to_string(c), at, CurveSegment::Bezier, c % 7);
    }
    CanvasView view;
    Selection selection;
    CurveEditorResult last;
    std::uint64_t revision = 1;  // of the selection, when this host changes it
    Stage s([&](Ui& ui) {
        CurveEditorProps props;
        props.name = literal_text("Curves");
        props.model = &model;
        props.view = &view;
        props.selection = &selection;
        props.selectionRevision = revision;
        props.layout.width = 760;
        props.layout.height = 560;
        last = curve_editor(ui, "c", props);
        const double from = fa::thread_cpu_seconds();
        model.apply(last);
        model.hostSeconds += fa::thread_cpu_seconds() - from;
    });
    IconAtlas icons;
    icons.attach(5);
    fa::render::UiGlyphAtlas glyphs;
    std::vector<fa::render::UiGlyphQuad> scratch;
    DrawList list;
    const auto painted = [&] {
        glyphs.begin_frame();
        icons.begin_frame();
        list.begin({s.width, s.height, s.scale}, icons.white());
        paint(s.ui, list, icons, glyphs, scratch);
        CHECK(list.dropped() == 0);
    };
    struct Cost {
        double widget = 0.0, host = 0.0;
    };
    const auto frame = [&] {
        const double from = fa::thread_cpu_seconds(), host = model.hostSeconds;
        s.frame();
        painted();
        const double held = model.hostSeconds - host;
        return Cost{(fa::thread_cpu_seconds() - from - held) * 1000.0, held * 1000.0};
    };
    const auto frames = [&](const std::string& what, const std::function<void(int)>& step) {
        std::vector<double> widget, host;
        for (int i = 1; i <= kCount; ++i) {
            step(i);
            const Cost cost = frame();
            widget.push_back(cost.widget);
            host.push_back(cost.host);
        }
        std::sort(widget.begin(), widget.end());
        std::sort(host.begin(), host.end());
        MESSAGE(what << ": widget median " << widget[kCount / 2] << " ms, worst " << widget.back()
                     << " ms; host median " << host[kCount / 2] << " ms, worst " << host.back() << " ms; "
                     << last.visible << " keys on screen");
        CHECK(widget[kCount / 2] < 5000.0);
    };
    frame();
    frame();
    const CanvasView all = view;
    CanvasView near_view = all;
    near_view.zoomX *= 5.0;
    near_view.zoomY *= 4.0;
    const Rect r = s.at("c/view").rect;
    const auto pointer = [&](const std::string& what) {
        frames(what, [&](int i) { s.ui.feed(InputEvent::move(r.x + 100.0f + float(i) * 7.0f, r.y + 30.0f)); });
    };
    const auto pan = [&](const std::string& what, const CanvasView& base) {
        view = base;
        frames(what, [&](int i) { view.x = base.x + i * 3.0 / base.zoomX; });
        view = base;
        frame();
    };
    pointer("nothing selected, pointer moving");
    pan("nothing selected, panning", all);
    pan("zoomed in, panning", near_view);
    frames("nothing selected, zooming", [&](int i) {
        view.zoomX = all.zoomX * std::pow(1.02, i);
        view.zoomY = all.zoomY * std::pow(1.02, i);
    });
    view = all;
    frame();
    selection.select("c50:500");
    ++revision;
    frame();
    pointer("one selected, pointer moving");
    const auto key_px = [&](std::size_t c, std::uint32_t id) {
        const CurveKeyPoint& p = model.find(c, id);
        const Vec2 px = canvas_transform(view, {r.w, r.h}, s.scale, true).to_px(CanvasPoint{p.t, p.value});
        return Vec2{r.x + px.x, r.y + px.y};
    };
    const auto drag = [&](const std::string& what) {
        const Vec2 from = key_px(50, 500);
        s.ui.feed(InputEvent::move(from.x, from.y));
        s.ui.feed(InputEvent::down(from.x, from.y));
        frame();
        frames(what, [&](int i) { s.ui.feed(InputEvent::move(from.x + float(i) * 2.0f, from.y - float(i))); });
        s.ui.feed(InputEvent::up(from.x + kCount * 2.0f, from.y - float(kCount)));
        const Cost released = frame();
        MESSAGE(what << ": the release, widget " << released.widget << " ms, host " << released.host << " ms");
        frame();
    };
    drag("one key dragged");
    s.ui.set_focus("test/c/view");
    s.press(UiKey::A, s.mod());
    CHECK(selection.keys.size() == 100000);
    view = all;
    frame();
    frame();
    pointer("all selected, pointer moving");
    pan("all selected, panning", all);
    drag("all selected and dragged");
}

TEST_CASE("curves: the host draws the strip, Delete asks to remove and a secondary click names the key") {
    Bench b;
    b.model.add_curve("a", {{0.0, 0.0}, {2.0, 2.0}, {4.0, 1.0}});
    Rect area{};
    b.props.strip = [&](CanvasPainter& painter, const Rect& r) {
        area = r;
        painter.px_box({r.x, r.y, r.w * 0.5f, r.h}, painter.color(ColorRole::Line));
    };
    b.props.stripHeight = 24.0f;
    Stage& s = b.start();
    CHECK(area.h == doctest::Approx(24.0f * s.scale));
    CHECK(area.w > 0.0f);
    // A double click on the strip is not one on the curves.
    const Rect r = s.at("c/view").rect;
    const Vec2 on{r.x + area.x + area.w * 0.5f, r.y + area.y + area.h * 0.5f};
    b.click(on, 0, 100.0);
    b.click(on, 0, 100.05);
    CHECK(b.adds.empty());
    const Vec2 key = b.at("a:2");
    s.ui.feed(InputEvent::move(key.x, key.y, 101.0));
    s.ui.feed(InputEvent::down(key.x, key.y, 101.0, PointerButton::Secondary));
    s.ui.feed(InputEvent::up(key.x, key.y, 101.0, PointerButton::Secondary));
    s.frame();
    REQUIRE(b.last.context);
    CHECK(b.last.context->key == "a:2");
    s.frame();
    b.click(b.at("a:2"));
    s.press(UiKey::Delete);
    REQUIRE(b.removed.size() == 1);
    CHECK(b.removed[0].curve == 0);
    CHECK(b.removed[0].id == 2);
    CHECK(b.model.curves[0].keys.size() == 2);
}

TEST_CASE("curves: selected keys closer than their marks share them") {
    Bench b;
    std::vector<std::pair<double, double>> at;
    for (int k = 0; k < 5000; ++k) at.emplace_back(double(k) * 0.01, std::sin(double(k) * 0.002));
    b.model.add_curve("a", at, CurveSegment::Bezier);
    Stage& s = b.start();
    s.ui.set_focus("test/c/view");
    s.press(UiKey::A, s.mod());
    s.frame();
    REQUIRE(b.selection.keys.size() == 5000);
    const Canvas& picture = *s.at("c/view").canvas->below;
    const Color selected = s.ui.theme().color(ColorRole::Selected);
    const auto marks = std::count_if(picture.ops.begin(), picture.ops.end(), [&](const CanvasOp& op) {
        return op.kind == CanvasOp::Kind::Dot && op.color == selected;
    });
    CHECK(marks > 50);  // the curve is still seen as selected along its length
    CHECK(marks < 1000);
}
