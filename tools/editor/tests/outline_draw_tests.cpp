// Drawing and editing an outline in the Modeler (outline_draw.h), without a window: the gestures, the grid, the crossing
// check model.edit runs, the node's plane, holes, and the one model.edit each finished gesture asks for.
#include <algorithm>
#include <cmath>
#include <limits>

#include "doctest.h"
#include "fa/core/json.h"
#include "fa/scene/model_doc.h"
#include "fa/tooling/model_view.h"
#include "outline_draw.h"

using namespace fa;
using namespace fa::editor;

namespace {

ModelViewCamera camera_of(OutlineView view, double radius = 2) {
    ModelViewOptions o;
    o.width = o.height = 400;
    o.yawDeg = static_cast<double>(outline_view_info(view).yaw);
    o.pitchDeg = static_cast<double>(outline_view_info(view).pitch);
    o.orthographic = true;
    return model_view_camera(o, {0, 0, 0}, radius);
}

// A tool looking at a 4 m wide front view with a 25 cm grid, and the mouse in plane coordinates.
struct Drawing {
    OutlineDraw tool;
    Drawing(OutlineView view = OutlineView::Front, double step = 0.25) { tool.set_view(camera_of(view), view, step); }
    std::pair<double, double> px(OutlinePoint p) const {
        double x = 0, y = 0;
        REQUIRE(tool.screen(p, x, y));
        return {x, y};
    }
    std::optional<OutlineWrite> click(OutlinePoint p) {
        const auto [x, y] = px(p);
        tool.press(x, y);
        return tool.release(x, y);
    }
    // Press on `from`, move to `to` in small steps, let go.
    std::optional<OutlineWrite> drag(OutlinePoint from, OutlinePoint to) {
        const auto [x0, y0] = px(from);
        const auto [x1, y1] = px(to);
        tool.press(x0, y0);
        for (int i = 1; i <= 20; ++i) tool.drag(x0 + (x1 - x0) * i / 20, y0 + (y1 - y0) * i / 20);
        return tool.release(x1, y1);
    }
};

ModelDoc parse(const char* text) {
    Result<ModelDoc> doc = parse_model_doc(Json::parse(text), "t.model.json");
    REQUIRE_MESSAGE(doc.ok(), doc.error().message);
    return *doc;
}

// A square of 2 m, the node turned and moved inside a group that is turned too.
constexpr const char* kNested =
    R"({"format":"factoria.model/1","nodes":[{"op":"group","position":[0,1,0],"rotation":[0,90,0],"children":[
    {"op":"outline","id":"shape","position":[0.5,0,0],"align":"bottom","points":[[-1,-1],[1,-1],[1,1],[-1,1]]}]}]})";

// Puts the loops of `w` into the node's params, as model.edit would.
void apply(Json& params, const OutlineWrite& w) {
    for (const auto& [key, value] : w.values.items())
        if (value.is_null())
            params.erase(key);
        else
            params[key] = value;
}

struct Editing : Drawing {
    ModelDoc doc;
    OutlineTarget target;
    std::uint64_t revision = 1;
    explicit Editing(const char* text, const std::string& pointer = "/nodes/0") : doc(parse(text)) {
        target = *outline_target(doc, pointer, nullptr);
        tool.set_target(target, revision);
    }
    void written(const std::optional<OutlineWrite>& w) {
        REQUIRE_MESSAGE(w.has_value(), tool.message());
        CHECK_FALSE(w->add);
        CHECK(w->pointer == target.pointer);
        apply(target.params, *w);
        tool.set_target(target, ++revision);
    }
};

constexpr const char* kSquare =
    R"({"format":"factoria.model/1","nodes":[{"op":"outline","id":"a","points":[[-1,-1],[1,-1],[1,1],[-1,1]]}]})";

}  // namespace

TEST_CASE("outline draw: clicks and the first point close a drawing into one add, centred on itself") {
    Drawing d;
    for (const OutlinePoint p : {OutlinePoint{0.5, 0.5}, {1.5, 0.5}, {1.5, 1.5}, {0.5, 1.5}}) CHECK_FALSE(d.click(p));
    REQUIRE(d.tool.draft().size() == 4);
    const std::optional<OutlineWrite> w = d.click({0.5, 0.5});
    REQUIRE_MESSAGE(w.has_value(), d.tool.message());
    CHECK(w->add);
    CHECK(w->node["op"] == "outline");
    CHECK(w->node["points"] == Json::parse("[[-0.5,-0.5],[0.5,-0.5],[0.5,0.5],[-0.5,0.5]]"));
    CHECK(w->node["position"] == Json::parse("[1.0,1.0,0.0]"));
    CHECK_FALSE(w->node.contains("rotation"));
    // The drawing stays until the command says it was written.
    CHECK(d.tool.draft().size() == 4);
    d.tool.committed();
    CHECK(d.tool.draft().empty());
    // What it wrote loads and builds where it was drawn.
    Json doc = Json::parse(R"({"format":"factoria.model/1","nodes":[]})");
    doc["nodes"].push_back(w->node);
    Result<ModelDoc> parsed = parse_model_doc(doc, "t.model.json");
    REQUIRE_MESSAGE(parsed.ok(), parsed.error().message);
    Result<ModelBuild> built = evaluate_model(*parsed);
    REQUIRE_MESSAGE(built.ok(), built.error().message);
    CHECK(built->stats.bmin.x == doctest::Approx(0.5).epsilon(0.01));
    CHECK(built->stats.bmax.y == doctest::Approx(1.5).epsilon(0.01));
}

TEST_CASE("outline draw: the side and top views turn the node to face them") {
    for (const OutlineView view : {OutlineView::Side, OutlineView::Top}) {
        Drawing d(view);
        for (const OutlinePoint p : {OutlinePoint{0, 0}, {1, 0}, {1, 1}}) d.click(p);
        const std::optional<OutlineWrite> w = d.tool.close();
        REQUIRE_MESSAGE(w.has_value(), d.tool.message());
        Json doc = Json::parse(R"({"format":"factoria.model/1","nodes":[]})");
        doc["nodes"].push_back(w->node);
        const ModelDoc parsed = parse(doc.dump().c_str());
        const OutlinePlane node = *outline_node_plane(parsed, "/nodes/0");
        CHECK(outline_facing_view(node) == view);
        // The first point, relative to the middle the node is placed at, is where it was clicked.
        const Json& first = w->node["points"][0];
        const Vec3 at = node.at({first[0].get<double>(), first[1].get<double>()});
        const Vec3 clicked = outline_view_plane(view).at({0, 0});
        CHECK(at.x == doctest::Approx(clicked.x).epsilon(0.001));
        CHECK(at.y == doctest::Approx(clicked.y).epsilon(0.001));
        CHECK(at.z == doctest::Approx(clicked.z).epsilon(0.001));
    }
    // A view that sees a plane edge-on takes no points.
    OutlinePlane floor = outline_view_plane(OutlineView::Top);
    OutlinePoint out;
    Vec3 origin, direction;
    camera_of(OutlineView::Front).ray(200, 200, origin, direction);
    CHECK_FALSE(floor.hit(origin, direction, out));
}

TEST_CASE("outline draw: dragging draws, a straight drag keeps its two ends and the grid holds") {
    Drawing d;
    d.drag({-1, -1}, {1, -1});
    REQUIRE(d.tool.draft().size() == 2);
    CHECK(d.tool.draft()[0] == OutlinePoint{-1, -1});
    CHECK(d.tool.draft()[1] == OutlinePoint{1, -1});
    d.drag({1, 0}, {1, 1});
    d.click({-1.1, 0.9});  // lands on the grid
    CHECK(d.tool.draft().back() == OutlinePoint{-1, 1});
    CHECK(outline_snap(0.13, 0.25) == 0.25);
    CHECK(outline_snap(0.30000000000000004, 0.1) == 0.3);
    CHECK(outline_snap(0.123456, 0) == 0.1235);
}

TEST_CASE("outline draw: double clicks, too few points, Backspace and Escape") {
    Drawing d;
    d.click({0, 0});
    d.click({0, 0});
    CHECK(d.tool.draft().size() == 1);
    d.click({1, 0});
    CHECK_FALSE(d.tool.close());
    CHECK(d.tool.message().find("at least 3") != std::string::npos);
    d.click({1, 1});
    d.click({1, 0});  // a point already there: the outline would touch itself
    CHECK(d.tool.draft().size() == 3);
    CHECK_FALSE(d.tool.erase());
    CHECK(d.tool.draft().size() == 2);
    CHECK(d.tool.cancel());
    CHECK(d.tool.draft().empty());
    CHECK_FALSE(d.tool.cancel());
    CHECK_FALSE(d.tool.close());
    CHECK_FALSE(d.tool.erase());
    // A click without moving adds one point, not two.
    d.click({0, 0});
    CHECK(d.tool.draft().size() == 1);
}

TEST_CASE("outline draw: a crossing outline is marked and cannot be closed, with the command's own words") {
    Drawing d;
    for (const OutlinePoint p : {OutlinePoint{0, 0}, {1, 1}, {1, 0}}) d.click(p);
    CHECK(d.tool.crosses({1, 0}, {0, 1}));
    CHECK_FALSE(d.tool.crosses({1, 0}, {2, 1}));
    d.click({0, 1});
    REQUIRE(d.tool.draft_crossings().size() == 3);
    CHECK(d.tool.draft_crossings()[0]);
    CHECK(d.tool.draft_crossings()[2]);
    CHECK_FALSE(d.tool.draft_crossings()[1]);
    CHECK_FALSE(d.tool.close());
    CHECK(d.tool.message().find("crosses") != std::string::npos);
    CHECK(d.tool.draft().size() == 4);  // still there to be corrected
    // The same check as the command: what it refuses is what model_outline_problems refuses.
    CHECK(outline_problem(Json::object(), {d.tool.draft()}) == d.tool.message());
    d.tool.erase();
    CHECK(d.tool.close());
}

TEST_CASE("outline draw: a node's plane follows its groups, its transform and its align") {
    const ModelDoc doc = parse(kNested);
    const std::string pointer = "/nodes/0/children/0";
    const OutlinePlane plane = *outline_node_plane(doc, pointer);
    Result<ModelBuild> built = evaluate_model(doc);
    REQUIRE_MESSAGE(built.ok(), built.error().message);
    // The square's left and right edges and its lowest and highest ones, in the model.
    const Vec3 a = plane.at({-1, -1}), b = plane.at({1, 1});
    CHECK(std::min(a.z, b.z) == doctest::Approx(built->stats.bmin.z).epsilon(0.01));
    CHECK(std::max(a.z, b.z) == doctest::Approx(built->stats.bmax.z).epsilon(0.01));
    CHECK(a.y == doctest::Approx(built->stats.bmin.y).epsilon(0.01));
    CHECK(b.y == doctest::Approx(built->stats.bmax.y).epsilon(0.01));
    CHECK(outline_facing_view(plane) == OutlineView::Side);
    CHECK_FALSE(outline_node_plane(doc, "/nodes/3"));
    CHECK_FALSE(outline_target(doc, "/nodes/0", nullptr));  // a group
    CHECK(outline_target(doc, pointer, nullptr)->key == "#shape");
}

TEST_CASE("outline draw: moving, adding and removing points of a node, one write each") {
    Editing e(kSquare);
    CHECK_FALSE(e.click({1, 1}));  // a click that does not move writes nothing
    REQUIRE(e.tool.picked());
    CHECK(e.tool.picked()->index == 2);

    const std::optional<OutlineWrite> moved = e.drag({1, 1}, {1.5, 1.25});
    REQUIRE(moved.has_value());
    CHECK(moved->values == Json::parse(R"({"points":[[-1,-1],[1,-1],[1.5,1.25],[-1,1]]})"));
    e.written(moved);

    e.written(e.click({0, -1}));  // on the bottom edge: a new point there
    CHECK(e.tool.loops()[0].size() == 5);
    CHECK(e.tool.loops()[0][1] == OutlinePoint{0, -1});
    e.written(e.drag({0, -1}, {0, -1.5}));

    e.written(e.tool.erase());  // the picked point
    CHECK(e.tool.loops()[0].size() == 4);
    e.click({-1, 1});
    e.written(e.tool.erase());
    REQUIRE(e.tool.loops()[0].size() == 3);
    e.click({-1, -1});
    CHECK_FALSE(e.tool.erase());
    CHECK(e.tool.message().find("at least 3") != std::string::npos);

    // A move that would cross is refused and the node is left as it was.
    Editing bow(kSquare);
    CHECK_FALSE(bow.drag({1, 1}, {0, -1.5}));
    CHECK(bow.tool.message().find("crosses") != std::string::npos);
    CHECK(bow.tool.loops()[0][2] == OutlinePoint{1, 1});
    // Escape drops a drag.
    const auto [x, y] = bow.px({1, 1});
    bow.tool.press(x, y);
    bow.tool.drag(x + 60, y);
    CHECK(bow.tool.cancel());
    CHECK_FALSE(bow.tool.release(x + 60, y));
    CHECK(bow.tool.loops()[0][2] == OutlinePoint{1, 1});
}

TEST_CASE("outline draw: holes are drawn, kept, edited and removed") {
    Editing e(kSquare);
    e.tool.start_hole();
    CHECK(e.tool.drawing_hole());
    for (const OutlinePoint p : {OutlinePoint{-0.5, -0.5}, {0.5, -0.5}, {0, 0.5}}) CHECK_FALSE(e.click(p));
    const std::optional<OutlineWrite> hole = e.click({-0.5, -0.5});
    REQUIRE_MESSAGE(hole.has_value(), e.tool.message());
    CHECK_FALSE(hole->values.contains("points"));
    CHECK(hole->values["holes"] == Json::parse("[[[-0.5,-0.5],[0.5,-0.5],[0,0.5]]]"));
    e.tool.committed();
    e.written(hole);

    // Moving a point of the outline keeps the hole; moving one of the hole writes the holes.
    const std::optional<OutlineWrite> outer = e.drag({1, 1}, {1.25, 1});
    REQUIRE(outer.has_value());
    CHECK_FALSE(outer->values.contains("holes"));
    e.written(outer);
    e.written(e.drag({0, 0.5}, {0, 0.75}));
    CHECK(e.tool.loops().size() == 2);

    // A hole outside the outline is refused.
    e.tool.start_hole();
    for (const OutlinePoint p : {OutlinePoint{1.5, 1.5}, {1.75, 1.5}, {1.75, 1.75}}) e.click(p);
    CHECK_FALSE(e.tool.close());
    CHECK(e.tool.message().find("outside") != std::string::npos);
    CHECK(e.tool.cancel());
    CHECK_FALSE(e.tool.drawing_hole());

    CHECK_FALSE(e.tool.remove_hole());  // no point of a hole picked
    e.click({0, 0.75});
    const std::optional<OutlineWrite> gone = e.tool.remove_hole();
    REQUIRE(gone.has_value());
    CHECK(gone->values["holes"].is_null());
    e.written(gone);
    CHECK(e.tool.loops().size() == 1);
}

TEST_CASE("outline draw: a change under a gesture drops it, and knob points are not edited") {
    Editing e(kSquare);
    const auto [x, y] = e.px({1, 1});
    e.tool.press(x, y);
    e.tool.drag(x + 40, y);
    e.tool.set_target(e.target, ++e.revision);  // an undo, or the file changed on disk
    CHECK_FALSE(e.tool.release(x + 40, y));
    CHECK(e.tool.loops()[0][2] == OutlinePoint{1, 1});

    e.tool.start_hole();
    e.click({0, 0});
    e.tool.set_target(std::nullopt, ++e.revision);  // the node was removed
    CHECK_FALSE(e.tool.drawing());
    CHECK(e.tool.loops().empty());

    // A new drawing does not belong to a node: picking one meanwhile keeps the drawing and its plane.
    Drawing d;
    d.click({0, 0});
    d.tool.set_target(e.target, e.revision);
    CHECK_FALSE(d.tool.editing());
    CHECK(d.tool.draft().size() == 1);

    OutlineTarget knobbed = e.target;
    knobbed.knobPoints = true;
    Editing k(kSquare);
    k.tool.set_target(knobbed, k.revision);
    CHECK_FALSE(k.drag({1, 1}, {1.5, 1.5}));
    CHECK(k.tool.message().find("knob") != std::string::npos);
    CHECK(k.tool.loops()[0][2] == OutlinePoint{1, 1});
    const Json written = Json::parse(R"({"op":"outline","points":[[{"$knob":"w"},0]]})");
    CHECK(outline_target(k.doc, "/nodes/0", &written)->knobPoints);
}

TEST_CASE("outline draw: on a coarse grid a click the grid puts on the first point closes, however far on screen") {
    Drawing d(OutlineView::Front, 1);
    for (const OutlinePoint p : {OutlinePoint{0, 0}, {1, 0}, {1, 1}}) d.click(p);
    const auto [x, y] = d.px({0, 0});
    d.tool.press(x + 13, y);  // 13 px from the first point, about 0.14 m: the grid puts it there
    const std::optional<OutlineWrite> w = d.tool.release(x + 13, y);
    REQUIRE_MESSAGE(w.has_value(), d.tool.message());
    CHECK(w->add);
    CHECK(w->node["points"].size() == 3);
}

TEST_CASE("outline draw: a pointer that is nowhere adds and moves nothing") {
    const double none = -static_cast<double>(std::numeric_limits<float>::max());
    const double nan = std::numeric_limits<double>::quiet_NaN(), inf = std::numeric_limits<double>::infinity();
    Drawing d;
    for (const double bad : {none, nan, inf, 1e9}) {
        d.tool.press(bad, 100);
        d.tool.press(100, bad);
        CHECK_FALSE(d.tool.pressed());
        CHECK(d.tool.draft().empty());
    }
    // A dragged line whose release comes from nowhere (the window lost the focus) keeps what was drawn, and no more.
    const auto [x, y] = d.px({0, 0});
    d.tool.press(x, y);
    d.tool.drag(x + 50, y);
    const std::size_t drawn = d.tool.draft().size();
    d.tool.drag(none, none);
    CHECK_FALSE(d.tool.release(none, none));
    CHECK_FALSE(d.tool.pressed());
    CHECK(d.tool.draft().size() == drawn);

    Editing e(kSquare);
    const auto [px, py] = e.px({1, 1});
    e.tool.press(px, py);
    e.tool.drag(px + 40, py);
    CHECK_FALSE(e.tool.release(nan, py));
    CHECK(e.tool.loops()[0][2] == OutlinePoint{1, 1});
    // Play starting under a drag abandons it too.
    e.tool.press(px, py);
    e.tool.drag(px + 40, py);
    e.tool.abandon();
    CHECK_FALSE(e.tool.release(px + 40, py));
    CHECK(e.tool.loops()[0][2] == OutlinePoint{1, 1});
}

TEST_CASE("outline draw: a node without an id keeps its picked point and its hole drawing across writes") {
    Editing e(R"({"format":"factoria.model/1","nodes":[{"op":"outline","points":[[-1,-1],[1,-1],[1,1],[-1,1]]}]})");
    CHECK(e.target.key == "/nodes/0");
    e.written(e.drag({1, 1}, {1.25, 1}));
    REQUIRE(e.tool.picked());
    CHECK(e.tool.picked()->index == 2);
    e.written(e.click({0, -1}));  // a new point: the loop grows, and the pick is the new one
    REQUIRE(e.tool.picked());
    CHECK(e.tool.picked()->index == 1);
    e.written(e.tool.erase());
    CHECK(e.tool.loops()[0].size() == 4);

    // Somebody else's change keeps the pick while the loops keep their sizes...
    e.click({-1, 1});
    Json moved = e.target.params;
    moved["points"][0] = Json::array({-1.5, -1});
    e.target.params = moved;
    e.tool.set_target(e.target, ++e.revision);
    REQUIRE(e.tool.picked());
    CHECK(e.tool.picked()->index == 3);
    // ...and drops it when they do not.
    e.target.params["points"].push_back(Json::array({-2, 0}));
    e.tool.set_target(e.target, ++e.revision);
    CHECK_FALSE(e.tool.picked());

    // A hole half drawn stays through a change of the node (an Undo), and its red edges follow the outline.
    e.tool.start_hole();
    for (const OutlinePoint p : {OutlinePoint{-0.5, 0}, {0.75, 0}}) e.click(p);
    CHECK_FALSE(e.tool.draft_crossings()[0]);
    Json narrow = e.target.params;
    narrow["points"] = Json::parse("[[-1,-1],[0.5,-1],[0.5,1],[-1,1]]");
    e.target.params = narrow;
    e.tool.set_target(e.target, ++e.revision);
    CHECK(e.tool.drawing_hole());
    CHECK(e.tool.draft().size() == 2);
    CHECK(e.tool.draft_crossings()[0]);
    // The node gone, the hole goes with it.
    e.tool.set_target(std::nullopt, ++e.revision);
    CHECK_FALSE(e.tool.drawing());
}

TEST_CASE("outline draw: a new outline is drawn in front of the eye however far the model is") {
    ModelViewOptions o;
    o.width = o.height = 400;
    o.yawDeg = o.pitchDeg = 0;
    o.orthographic = true;
    const Vec3 far{0, 1, 100};  // the middle of a model far in depth
    OutlineDraw tool;
    tool.set_view(model_view_camera(o, outline_view_center(far, OutlineView::Front), 2), OutlineView::Front, 0.25);
    double x = 0, y = 0;
    CHECK(tool.screen({0, 1}, x, y));
    CHECK(x == doctest::Approx(200));
    CHECK(y == doctest::Approx(200));
    CHECK(outline_view_center(far, OutlineView::Side) == Vec3{0, 1, 100});
    CHECK(outline_view_center({3, 4, 5}, OutlineView::Top) == Vec3{3, 0, 5});
}
