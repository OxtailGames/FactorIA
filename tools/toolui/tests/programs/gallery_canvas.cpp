// A node graph and a timeline as they look at work: selected, grouped, with a minimap, and a playhead over clips.
#include "gallery_canvas.h"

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
}

}  // namespace toolui_gallery
