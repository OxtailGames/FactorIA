// A node graph, a timeline and a curve editor as they look at work: selected, grouped, with a minimap, a playhead over
// clips, and tangent handles on selected keys.
#include "gallery_canvas.h"

#include <algorithm>

#include "fa/toolui/widgets/curves.h"
#include "fa/toolui/widgets/node_graph.h"
#include "fa/toolui/widgets/timeline.h"

namespace toolui_gallery {

using namespace fa::toolui;

namespace {

VectorGraphModel graph_model() {
    VectorGraphModel model;
    const auto node = [&](const char* key, const char* title, double x, double y) -> GraphNode& {
        GraphNode n;
        n.key = key;
        n.title = title;
        n.at = {x, y};
        model.nodes.push_back(n);
        return model.nodes.back();
    };
    node("idle", "Idle", 40, 60).outputs = {{"out", "Next", "flow", true}};
    {
        GraphNode& walk = node("walk", "Walk", 300, 40);
        walk.inputs = {{"in", "From", "flow", true}, {"speed", "Speed", "number"}};
        walk.outputs = {{"out", "Next", "flow", true}};
    }
    node("speed", "Speed", 40, 180).outputs = {{"value", "Value", "number", true}};
    node("jump", "Jump", 560, 130).inputs = {{"in", "From", "flow", true}};
    model.links = {{"idle", "out", "walk", "in"}, {"speed", "value", "walk", "speed"}, {"walk", "out", "jump", "in"}};
    model.groups = {{"ground", "On the ground", {20, 0, 480, 270}}};
    return model;
}

VectorTimelineModel timeline_model() {
    VectorTimelineModel model;
    model.seconds = 8.0;
    model.tracks = {{"body", "Body", {{"walk", "Walk", 0.5, 2.5}, {"jump", "Jump", 3.5, 1.5}}},
                    {"sound", "Sound", {{"step", "Step", 1.0, 0.0}, {"land", "Land", 5.0, 0.0}}},
                    {"face", "Face", {{"smile", "Smile", 4.0, 3.0}}}};
    model.markers = {{"Hit", 5.0}};
    return model;
}

// Two curves of cubic segments.
struct GalleryCurves : CurveModel {
    std::vector<std::vector<CurveKeyPoint>> curves;

    GalleryCurves() {
        const auto add = [&](std::initializer_list<CurveKeyPoint> keys) { curves.emplace_back(keys); };
        const auto key = [](std::uint32_t id, double t, double value, double slope) {
            return CurveKeyPoint{id, t, value, slope, slope, CurveSegment::Bezier, CurveHandles::Free};
        };
        add({key(1, 0.0, 0.0, 0.0), key(2, 2.0, 1.8, 0.4), key(3, 5.0, 0.6, -0.5), key(4, 8.0, 1.4, 0.0)});
        add({key(1, 0.0, 1.0, -0.6), key(2, 3.0, -0.2, 0.0), key(3, 6.0, 1.0, 0.8), key(4, 8.0, 0.4, 0.0)});
    }
    std::size_t curve_count() const override { return curves.size(); }
    CurveInfo curve(std::size_t i) const override { return {i == 0 ? "x" : "y", i == 0 ? "X" : "Y", int(i), true}; }
    std::uint64_t revision() const override { return 1; }
    std::uint64_t curve_revision(std::size_t) const override { return 1; }
    std::size_t key_count(std::size_t i) const override { return curves[i].size(); }
    CurveKeyPoint key(std::size_t i, std::size_t k) const override { return curves[i][k]; }
    void sample(std::size_t i, std::span<const double> times, std::span<double> values) const override {
        const std::vector<CurveKeyPoint>& keys = curves[i];
        for (std::size_t n = 0; n < times.size(); ++n) {
            std::size_t k = 0;
            while (k + 2 < keys.size() && times[n] >= keys[k + 1].t) ++k;
            const CurveKeyPoint &a = keys[k], &b = keys[k + 1];
            const double d = b.t - a.t, u = std::clamp((times[n] - a.t) / d, 0.0, 1.0), u2 = u * u, u3 = u2 * u;
            values[n] = a.value * (2 * u3 - 3 * u2 + 1) + a.out * d * (u3 - 2 * u2 + u) + b.value * (3 * u2 - 2 * u3) +
                        b.in * d * (u3 - u2);
        }
    }
};

}  // namespace

void canvas_page(Ui& ui) {
    static const VectorGraphModel graph = graph_model();
    static const VectorTimelineModel timeline = timeline_model();
    static CanvasView graphView{0.0, -20.0};
    static Selection nodes, clips;
    nodes.select("walk");
    clips.select("jump");

    GraphViewProps states;
    states.name = literal_text("States");
    states.model = &graph;
    states.view = &graphView;
    states.selection = &nodes;
    states.minimap = true;
    states.layout.height = 420;
    node_graph(ui, "graph", states);

    TimelineViewProps tracks;
    tracks.name = literal_text("Tracks");
    tracks.model = &timeline;
    tracks.selection = &clips;
    tracks.playhead = 4.2;
    tracks.fps = 30.0;
    tracks.layout.height = 200;
    timeline_view(ui, "timeline", tracks);

    static const GalleryCurves curves;
    static Selection keys;
    keys.keys = {curve_key_name("x", 2), curve_key_name("x", 3)};
    CurveEditorProps edited;
    edited.name = literal_text("Curves");
    edited.model = &curves;
    edited.selection = &keys;
    edited.playhead = 4.2;
    edited.layout.height = 320;
    curve_editor(ui, "curves", edited);
}

}  // namespace toolui_gallery
