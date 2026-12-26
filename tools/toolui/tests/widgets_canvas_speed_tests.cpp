// What a large canvas, graph and timeline cost (docs/design/TOOLUI_CANVAS.md): the first build and the frames while the
// view moves and while something is dragged, built and painted. The times are written out; the checks on them are safety
// nets far above what they take.
#include <algorithm>
#include <cmath>
#include <functional>
#include <string>
#include <unordered_map>
#include <vector>

#include "fa/core/perf.h"
#include "fa/toolui/paint.h"
#include "fa/toolui/widgets/node_graph.h"
#include "fa/toolui/widgets/timeline.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using toolui_test::Stage;

namespace {

constexpr int kFrames = 200;

// The zoom goes in and out by 7 % a frame, to 3.7 times what it was: every size of text on the way is another one.
double zoomed(double zoom, int frame) { return zoom * std::pow(1.07, std::abs((frame + 20) % 40 - 20) - 10); }

struct Meter {
    Stage& s;
    IconAtlas icons;
    fa::render::UiGlyphAtlas glyphs;
    std::vector<fa::render::UiGlyphQuad> scratch;
    DrawList drawn;

    explicit Meter(Stage& stage) : s(stage) { icons.attach(5); }
    void painted() {
        glyphs.begin_frame();
        icons.begin_frame();
        drawn.begin({s.width, s.height, s.scale}, icons.white());
        paint(s.ui, drawn, icons, glyphs, scratch);
        CHECK(drawn.dropped() == 0);
    }
    // `step` does what the user did before the frame.
    void frames(const std::string& what, const std::function<void(int)>& step) {
        std::vector<double> times;
        for (int i = 1; i <= kFrames; ++i) {
            const double from = fa::thread_cpu_seconds();
            step(i);
            s.frame();
            painted();
            times.push_back((fa::thread_cpu_seconds() - from) * 1000.0);
        }
        std::sort(times.begin(), times.end());
        MESSAGE(what << ": median " << times[kFrames / 2] << " ms, 99th percentile " << times[kFrames * 99 / 100]
                     << " ms, worst " << times.back() << " ms");
        CHECK(times[kFrames / 2] < 250.0);
    }
    // A press at `from` and a movement a frame, `dx` and `dy` pixels each; let go at the end.
    void drag(const std::string& what, Vec2 from, float dx, float dy) {
        s.ui.feed(InputEvent::move(from.x, from.y));
        s.ui.feed(InputEvent::down(from.x, from.y));
        s.frame();
        frames(what, [&](int i) { s.ui.feed(InputEvent::move(from.x + dx * float(i), from.y + dy * float(i))); });
        double worst = 0.0;
        for (int i = 0; i < 2; ++i) {  // the release, and where what the host did at it is seen
            const double released = fa::thread_cpu_seconds();
            if (i == 0) s.ui.feed(InputEvent::up(from.x + dx * kFrames, from.y + dy * kFrames));
            s.frame();
            painted();
            worst = std::max(worst, (fa::thread_cpu_seconds() - released) * 1000.0);
        }
        MESSAGE(what << ": the release, the longer of its two frames " << worst << " ms");
    }
};

void canvas_cost(const std::string& what, int columns, int rows, double zoom) {
    VectorCanvasModel model;
    for (int y = 0; y < rows; ++y)
        for (int x = 0; x < columns; ++x) {
            const std::string key = "i" + std::to_string(x) + "-" + std::to_string(y);
            model.items.push_back({key, {x * 100.0 + 20.0, y * 60.0 + 20.0, 60.0, 30.0}, key});
        }
    CanvasView view;
    view.zoomX = view.zoomY = zoom;
    Selection selection;
    std::size_t visible = 0;
    // A host that puts the items where each report of a move says.
    bool applying = false;
    std::unordered_map<std::string, std::size_t> at;
    for (std::size_t i = 0; i < model.items.size(); ++i) at.emplace(model.items[i].key, i);
    std::vector<std::pair<std::size_t, CanvasRect>> origin;
    const double start = fa::thread_cpu_seconds();
    Stage s([&](Ui& ui) {
        CanvasViewProps props;
        props.name = literal_text("Board");
        props.model = &model;
        props.view = &view;
        props.selection = &selection;
        props.layout.width = 760;
        props.layout.height = 560;
        const CanvasViewResult result = canvas_view(ui, "x", props);
        visible = result.visible;
        if (!applying || !result.move) return;
        if (result.move->started) {
            origin.clear();
            for (const std::string& key : result.move->keys)
                origin.emplace_back(at.at(key), model.items[at.at(key)].rect);
        }
        for (const auto& [i, was] : origin) {
            model.items[i].rect = {was.x + result.move->dx, was.y + result.move->dy, was.w, was.h};
            model.moved(i);
        }
    });
    s.frame();
    Meter meter(s);
    meter.painted();
    MESSAGE(what << ": first builds " << (fa::thread_cpu_seconds() - start) * 1000.0 << " ms, " << visible
                 << " items on screen");
    meter.frames(what + ", panning", [&](int i) { view.x = (i % 50) * 3.0; });
    view.x = view.y = 0.0;
    meter.frames(what + ", zooming", [&](int i) { view.zoomX = view.zoomY = zoomed(zoom, i); });
    view.zoomX = view.zoomY = zoom;
    s.frame();
    const Rect r = s.at("x").rect;
    const Vec2 first = canvas_transform(view, {r.w, r.h}, s.scale).to_px(CanvasPoint{40.0, 30.0});
    meter.drag(what + ", one item dragged", {r.x + first.x, r.y + first.y}, 1.0f, 0.5f);
    s.ui.set_focus("test/x");
    s.press(UiKey::A, s.mod());
    meter.frames(what + ", everything selected and panned", [&](int i) { view.x = (i % 50) * 3.0; });
    view.x = view.y = 0.0;
    s.frame();
    meter.drag(what + ", everything selected and dragged", {r.x + first.x, r.y + first.y}, 1.0f, 0.5f);
    applying = true;
    view = {};
    view.zoomX = view.zoomY = zoom;
    s.frame();
    const Vec2 moved = canvas_transform(view, {r.w, r.h}, s.scale)
                           .to_px(CanvasPoint{model.items[0].rect.x + 20.0, model.items[0].rect.y + 10.0});
    meter.drag(what + ", everything dragged, the host applying", {r.x + moved.x, r.y + moved.y}, 0.5f, 0.3f);
    CHECK(s.ui.errors().empty());
}

void graph_cost(int count, double zoom) {
    VectorGraphModel model;
    const int columns = count > 1000 ? 100 : 40;
    for (int i = 0; i < count; ++i) {
        GraphNode n;
        n.key = "n" + std::to_string(i);
        n.title = "Node " + std::to_string(i);
        n.at = {(i % columns) * 200.0 + 20.0, (i / columns) * 110.0 + 20.0};
        n.inputs = {{"in", "In", ""}, {"speed", "Speed", ""}};
        n.outputs = {{"out", "Out", "", true}};
        model.nodes.push_back(std::move(n));
        if (i) model.links.push_back({"n" + std::to_string(i - 1), "out", "n" + std::to_string(i), "in"});
    }
    CanvasView view;
    view.zoomX = view.zoomY = zoom;
    Selection selection;
    std::size_t visible = 0;
    bool applying = false;
    std::unordered_map<std::string, std::size_t> at;
    for (std::size_t i = 0; i < model.nodes.size(); ++i) at.emplace(model.nodes[i].key, i);
    const std::string what = std::to_string(count) + " nodes, zoom " + (zoom == 1.0 ? "1" : "0.1");
    const double start = fa::thread_cpu_seconds();
    Stage s([&](Ui& ui) {
        GraphViewProps props;
        props.name = literal_text("Graph");
        props.model = &model;
        props.view = &view;
        props.selection = &selection;
        props.layout.width = 760;
        props.layout.height = 560;
        const GraphViewResult result = node_graph(ui, "x", props);
        visible = result.visible;
        if (!applying || !result.move) return;
        for (const auto& [key, to] : result.move->nodes) {
            const std::size_t i = at.at(key);
            model.nodes[i].at = to;
            model.moved_node(i);
        }
    });
    s.frame();
    Meter meter(s);
    meter.painted();
    MESSAGE(what << ": first builds " << (fa::thread_cpu_seconds() - start) * 1000.0 << " ms, " << visible
                 << " nodes on screen");
    meter.frames(what + ", panning", [&](int i) { view.x = (i % 50) * 3.0; });
    view.x = view.y = 0.0;
    meter.frames(what + ", zooming", [&](int i) { view.zoomX = view.zoomY = zoomed(zoom, i); });
    view.zoomX = view.zoomY = zoom;
    s.frame();
    const Rect r = s.at("x").rect;
    const auto title = [&] {
        const Vec2 p = canvas_transform(view, {r.w, r.h}, s.scale)
                           .to_px(CanvasPoint{model.nodes[0].at.x + 40.0, model.nodes[0].at.y + 8.0});
        return Vec2{r.x + p.x, r.y + p.y};
    };
    meter.drag(what + ", one node dragged", title(), 1.0f, 0.5f);
    s.ui.set_focus("test/x");
    s.press(UiKey::A, s.mod());
    view.x = view.y = 0.0;
    view.zoomX = view.zoomY = zoom;
    s.frame();
    meter.drag(what + ", everything selected and dragged", title(), 1.0f, 0.5f);
    applying = true;
    view.x = view.y = 0.0;
    view.zoomX = view.zoomY = zoom;
    s.frame();
    meter.drag(what + ", everything dragged, the host applying", title(), 0.5f, 0.3f);
    CHECK(s.ui.errors().empty());
}

}  // namespace

TEST_CASE("canvas, node graph and timeline: what large ones cost") {
    canvas_cost("5,000 canvas items, zoom 1", 100, 50, 1.0);
    canvas_cost("5,000 canvas items, all on screen", 100, 50, 0.07);
    canvas_cost("5,000 canvas items, zoom 0.45", 100, 50, 0.45);

    for (const int count : {1000, 20000})
        for (const double zoom : {1.0, 0.1}) graph_cost(count, zoom);

    VectorTimelineModel model;
    model.seconds = 200.0;
    for (int t = 0; t < 200; ++t) {
        VectorTimelineModel::Track track{"t" + std::to_string(t), "Track " + std::to_string(t), {}};
        for (int c = 0; c < 100; ++c)
            track.clips.push_back({"c" + std::to_string(t) + "-" + std::to_string(c), "Clip", c * 2.0, 1.5});
        model.tracks.push_back(std::move(track));
    }
    for (const double zoom : {50.0, 3.0}) {
        CanvasView view{-3.0, -24.0, zoom, 1.0};
        Selection selection;
        std::size_t visible = 0;
        bool applying = false;
        const std::string what =
            zoom == 50.0 ? "200 tracks and 20,000 clips, 50 a second" : "200 tracks and 20,000 clips, 3 a second";
        const double start = fa::thread_cpu_seconds();
        Stage s([&](Ui& ui) {
            TimelineViewProps props;
            props.name = literal_text("Timeline");
            props.model = &model;
            props.view = &view;
            props.selection = &selection;
            props.fps = 30.0;
            props.layout.width = 760;
            props.layout.height = 560;
            const TimelineViewResult result = timeline_view(ui, "x", props);
            visible = result.visible;
            if (!applying || !result.move) return;
            // A host that puts the clips where the move says, at its release.
            std::unordered_map<std::string_view, TimelineClip*> clips;
            for (VectorTimelineModel::Track& track : model.tracks)
                for (auto& clip : track.clips) clips.emplace(clip.key, &clip);
            for (const std::string& key : result.move->keys) clips.at(key)->start += result.move->seconds;
            model.changed();
        });
        s.frame();
        Meter meter(s);
        meter.painted();
        MESSAGE(what << ": first builds " << (fa::thread_cpu_seconds() - start) * 1000.0 << " ms, " << visible
                     << " clips on screen");
        meter.frames(what + ", scrolling", [&](int i) { view.y = -24.0 + (i % 50) * 40.0; });
        view.y = -24.0;
        meter.frames(what + ", zooming", [&](int i) { view.zoomX = zoomed(zoom, i); });
        view = {-3.0, -24.0, zoom, 1.0};
        s.frame();
        const Rect r = s.at("x").rect;
        const Vec2 clip = canvas_transform(view, {r.w, r.h}, s.scale).to_px(CanvasPoint{4.7, 12.0});
        meter.drag(what + ", one clip dragged", {r.x + clip.x, r.y + clip.y}, 1.0f, 0.3f);
        s.ui.set_focus("test/x");
        s.press(UiKey::A, s.mod());
        view = {-3.0, -24.0, zoom, 1.0};
        s.frame();
        meter.drag(what + ", everything selected and dragged", {r.x + clip.x, r.y + clip.y}, 1.0f, 0.3f);
        applying = true;
        view = {-3.0, -24.0, zoom, 1.0};
        s.frame();
        meter.drag(what + ", everything dragged, the host applying", {r.x + clip.x, r.y + clip.y}, 0.5f, 0.0f);
        CHECK(s.ui.errors().empty());
    }
}
