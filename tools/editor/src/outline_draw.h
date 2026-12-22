#pragma once
// Drawing and editing an `outline` node in the Modeler's view (docs/editor/EDITOR_MODELING.md, "Drawing an outline"),
// without ImGui: what a press, a drag, a release, Enter, Backspace and Escape do, and the one model.edit each finished
// gesture asks for. The panel is modeler_outline_panel.cpp; tests: tools/editor/tests/outline_draw_tests.cpp.
#include <cstddef>
#include <cstdint>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/model_outline.h"
#include "fa/tooling/model_view.h"

namespace fa::editor {

using OutlinePoint = std::array<double, 2>;  // metres, in the outline node's own XY plane

// Loop 0 is the outline (`points`), loop i the hole i - 1 (`holes`).
using OutlineLoops = std::vector<ModelOutlineLoop>;
OutlineLoops outline_loops(const Json& params);  // of a node's params; one empty loop when it has no points

// The views an outline is drawn in. A new outline is turned to face the one it was drawn in.
enum class OutlineView { Front, Side, Top };
struct OutlineViewInfo {
    const char* name;
    float yaw,
        pitch;      // of the camera (model_view.h clamps the pitch to 89: the top view is a degree off straight down)
    Vec3 rotation;  // of a node whose XY plane faces the view
};
const OutlineViewInfo& outline_view_info(OutlineView view);

// Where an outline's plane lies in the model: the point (x, y) is origin + x * u + y * v.
struct OutlinePlane {
    Vec3 origin{}, u{1, 0, 0}, v{0, 1, 0};
    Vec3 at(OutlinePoint p) const;
    // Where the ray meets the plane. False when the ray sees the plane edge-on (under 3 degrees) or it has no area.
    bool hit(Vec3 rayOrigin, Vec3 rayDirection, OutlinePoint& out) const;
};
OutlinePlane outline_view_plane(OutlineView view);  // of a new outline: through the model's origin, facing the view
// `center` brought onto that plane (its depth along the view dropped): where the camera of a new outline looks, so what
// is drawn is in front of it however far the model is.
Vec3 outline_view_center(Vec3 center, OutlineView view);
// Of the node at `pointer`: its transform, those of the nodes around it and its `align`. What a modifier above it does to
// the mesh (mirror, array, bend...) is not applied. nullopt when the document has no node there.
std::optional<OutlinePlane> outline_node_plane(const ModelDoc& doc, const std::string& pointer);
OutlineView outline_facing_view(const OutlinePlane& plane);  // the view that looks at the plane most squarely

double outline_snap(double value, double step);  // to the grid; step 0: to 0.1 mm

// What model.edit would say about an outline node with these params and loops: the first problem of
// model_outline_problems (the check the command runs), "" when it accepts them.
std::string outline_problem(const Json& params, const OutlineLoops& loops);

// The model.edit a finished gesture asks for.
struct OutlineWrite {
    bool add = false;  // add `node` at the top level, else set `values` on the node at `pointer`
    Json node, values;
    std::string pointer;
    std::string label;  // of the undo step
};

// The outline node whose points are being edited.
struct OutlineTarget {
    std::string key;  // tells one node from another: "#" and its id, or its pointer
    std::string pointer;
    Json params;              // with the knobs' values
    bool knobPoints = false;  // its points or holes are written with a knob: shown, not edited
    OutlinePlane plane;
};

// The node at `pointer` as a target; nullopt when it is not an outline node. `written` is the node as the file has it (its
// knobs not replaced by their values).
std::optional<OutlineTarget> outline_target(const ModelDoc& doc, const std::string& pointer, const Json* written);

struct OutlinePick {
    std::size_t loop = 0, index = 0;
};

class OutlineDraw {
public:
    // Every frame, before any input: the camera of the picture (pixels from its top left), the view and the grid step.
    void set_view(const ModelViewCamera& camera, OutlineView view, double step);
    // The picked outline node, or none, and the document's revision. A drag is dropped when either changed, a hole
    // drawing when the node did. The picked point stays on the same node while its loops keep their sizes (or have the
    // ones this tool's write gives them).
    void set_target(std::optional<OutlineTarget> target, std::uint64_t revision);

    // Pixel positions that are not finite or are absurdly far (a window that lost the focus) add and move nothing.
    // The left button. A press adds a point to the drawing (or closes it on its first point), or picks a point of the
    // edited node, or puts a new one on the edge under it.
    void press(double x, double y);
    void drag(double x, double y);
    std::optional<OutlineWrite> release(double x, double y);
    void abandon();  // ends a press writing nothing: a drag is put back, the points already drawn stay

    std::optional<OutlineWrite> close();        // Enter
    std::optional<OutlineWrite> erase();        // Backspace: the last point drawn, or the picked point of the node
    bool cancel();                              // Escape, one thing at a time; false: there was nothing to cancel
    void start_hole();                          // the next points draw a hole in the edited node
    std::optional<OutlineWrite> remove_hole();  // the hole of the picked point
    void committed();                           // the write of close() succeeded: the drawing is done
    void reset();

    // ---- what the panel draws
    const std::optional<OutlineTarget>& target() const { return target_; }
    const OutlinePlane& plane() const;
    bool editing() const;  // the points of a node are shown (a drawing of a new outline hides them)
    bool drawing() const { return !draft_.empty() || hole_; }
    bool drawing_hole() const { return hole_; }
    bool pressed() const { return press_ != Press::None; }
    bool knob_points() const { return target_ && target_->knobPoints; }
    const ModelOutlineLoop& draft() const { return draft_; }
    OutlineView draft_view() const { return draftView_; }  // a started drawing keeps its view
    const OutlineLoops& loops() const;  // of the edited node, with what is being dragged; none when not editing
    // One flag per edge of the drawing, from point i to i + 1: it passes through another edge.
    const std::vector<bool>& draft_crossings() const;
    std::optional<OutlinePick> picked() const { return picked_; }
    // The point of the plane under the pixel, on the grid; false when the plane is seen edge-on.
    bool point_at(double x, double y, OutlinePoint& out) const;
    bool screen(OutlinePoint p, double& x, double& y) const;
    // Whether the edge from `a` to `b` passes through an edge of the drawing or of the edited loops (the test of
    // model_outline_problems; an edge that only shares an end does not count).
    bool crosses(OutlinePoint a, OutlinePoint b) const;
    const std::string& message() const { return message_; }

private:
    enum class Press { None, Draft, Point, Insert };
    void say(std::string message) { message_ = std::move(message); }
    bool near_screen(OutlinePoint p, double x, double y, double pixels) const;
    bool add_point(OutlinePoint p);
    std::optional<OutlinePick> pick_point(double x, double y) const;
    std::optional<OutlinePick> pick_edge(double x, double y) const;
    std::optional<OutlineWrite> write_loops(const OutlineLoops& loops, const std::string& label);

    ModelViewCamera camera_;
    OutlineView view_ = OutlineView::Front, draftView_ = OutlineView::Front;
    double step_ = 0.1;
    std::optional<OutlineTarget> target_;
    OutlineLoops targetLoops_;
    double thickness_ = 0.2;  // of the target
    mutable std::vector<bool> draftCross_;
    mutable bool draftDirty_ = true;
    std::uint64_t revision_ = 0;

    ModelOutlineLoop draft_;
    bool hole_ = false;
    std::string holeKey_;

    Press press_ = Press::None;
    double pressX_ = 0, pressY_ = 0;
    bool moved_ = false, closing_ = false;
    bool lastDragged_ = false;  // the last point of the drawing came from dragging: a straight drag extends it
    std::uint64_t pressRevision_ = 0;
    std::optional<OutlineLoops> working_;  // the loops while a point is dragged
    std::optional<OutlinePick> picked_;
    std::optional<std::vector<std::size_t>> expected_;  // the loop sizes the tool's last write gives the node
    std::string message_;
};

}  // namespace fa::editor
