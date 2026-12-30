// The model of the Blockout panel and of the Level viewport tool (M113): picking a face, edge or corner of a brush, the grid and the
// working plane, the brushes a click or a drag draws, the edits a drag turns into, the clip plane and the undo entry. Everything
// here is plain maths on a LevelDoc: no ImGui, no Engine, so it is unit tested (tests/level_model_tests.cpp) and the viewport tool
// (2b) only feeds it rays and mouse positions.
//
// A drag function returns the NEW LevelDoc or a teaching error: the document it was given is never touched, so a refused drag
// leaves nothing half done. The panel and the tool write the new document through one level.restore command (level_replace_args),
// the other edits through the level.* command of the same name: either way the file, the live LevelGeometry and the Undo stack
// stay one path.
//
// All positions are in LEVEL space (the space of the document, the entity's own frame): the caller turns a world ray into level
// space with the inverse of the LevelGeometry entity's transform.
#pragma once

#include <cstddef>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>
#include "fa/toolui/text.h"

#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/level_doc.h"
#include "fa/scene/level_ops.h"

namespace fa::editor {

// ----------------------------------------------------------------------------------------------------------- commands --
// True when running the command may change the open SCENE (it declares the State capability, like level.assemble), false for a
// command that only reads or writes project files (every level document command, level.texture, level.roles...): the Blockout panel
// keeps its own undo steps for those, so Editor::command_edits_scene must not count them. A command nobody registered (`info` is
// null) counts as a scene edit, the cautious answer.
bool level_command_edits_scene(const CommandInfo* info);

// ------------------------------------------------------------------------------------------------------------ the tool --
// What a click or a drag in the viewport does while the Level tool is on (docs/editor/EDITOR_MODELING.md, "Level tool").
enum class LevelToolMode {
    Off,      // the viewport selects entities as usual
    Select,   // click a brush (Shift adds, Alt picks one brush out of its group)
    Box,      // drag a rectangle on the work plane, then pull the height
    Polygon,  // click the corners, Enter closes, then pull the height
    Face,     // drag a face of the selected brush along its normal
    Edge,     // drag an edge of the selected brush
    Vertex,   // drag a corner of the selected brush
    Move,     // drag the selected brushes
    Rotate,   // turn the selected brushes
    Clip,     // two clicks define a plane through the view, Enter cuts
    Hollow    // make the selected brush a room (Enter)
};
inline constexpr int kLevelToolModeCount = 11;
toolui::Text level_tool_mode_name(LevelToolMode mode);  // "Off", "Select", "Draw box", ...
toolui::Text level_tool_mode_hint(LevelToolMode mode);  // one sentence: what the mouse and the keys do in it
// The mode the number key 1 to 9 (0 = key 10) picks: 1 Select, 2 Draw box, 3 Draw polygon, 4 Face, 5 Edge, 6 Vertex, 7 Move, 8 Rotate,
// 9 Clip, 10 Hollow; Off for any other number.
LevelToolMode level_tool_mode_for_key(int number);

// ------------------------------------------------------------------------------------------------------------ picking --
enum class LevelFeature { Face, Edge, Vertex };

struct LevelPickOptions {
    float vertexTolerance = 0.12f;  // metres: a corner this close to the hit point is picked instead of the face
    float edgeTolerance = 0.08f;    // metres: an edge this close to the hit point (and no corner) is picked
};

struct LevelPick {
    std::size_t brush = 0;  // the index in doc.brushes
    std::string brushId;
    float t = 0.0f;        // the distance along the ray (its direction as given)
    Vec3 point{0, 0, 0};   // where the ray meets the surface
    Vec3 normal{0, 1, 0};  // the unit normal of the face there
    std::string face;      // the face key of the triangle hit ("+y", "side2", "tread3", ...)
    LevelFeature feature = LevelFeature::Face;
    int vertex = -1;  // Vertex: the corner (box, wedge) or the point (polygon) index
    int edgeA = -1,
        edgeB = -1;  // Edge: the two corner (or point) indices, edgeA < edgeB except for a polygon's closing edge
};

// True when the editor lets a click reach the brush: not locked, and not in a group that is hidden (or has a hidden parent).
bool level_brush_pickable(const LevelDoc& doc, const LevelBrush& brush);
bool level_brush_hidden(const LevelDoc& doc,
                        const LevelBrush& brush);  // its group, or a group above it, is not visible
bool level_brush_locked(const LevelDoc& doc,
                        const LevelBrush& brush);  // the brush, its group or a group above it is locked

// The face meshes of the brushes of ONE document, kept between picks (a hover picks every frame). The caller clears it whenever the
// document it is used with changes; level_pick fills it brush by brush, only for the brushes a ray reaches.
struct LevelPickCache {
    std::vector<std::shared_ptr<const void>> meshes;  // by brush index (null = not built yet)
    void clear() { meshes.clear(); }
};

// The nearest brush the ray hits (every kind, rotated and flipped, a subtract brush too), or nullopt. `dir` need not be unit length.
// With a `cache` the meshes of the brushes are built once per document, not once per pick.
std::optional<LevelPick> level_pick(const LevelDoc& doc, Vec3 origin, Vec3 dir, const LevelPickOptions& options = {},
                                    LevelPickCache* cache = nullptr);

// How close a corner or an edge must be to the ray to be grabbed: `pixels` on the screen, where one pixel is worth
// pixelWorld + distance * pixelAngle metres at that distance (the frame's camera), and never under `minMetres`. With no camera
// numbers (both 0) `pixels` is read as metres.
struct LevelFeatureOptions {
    float pixels = 10.0f;
    float pixelWorld = 0.0f;
    float pixelAngle = 0.0f;
    float minMetres = 0.02f;
};
// The corner (wantVertex) or the edge of a pickable brush nearest to the ray inside the tolerance, or nullopt. Unlike level_pick it
// does not need the ray to hit a face: a corner on the outline of a brush is grabbed from beside it. Features behind the first face
// the ray meets (the far side of a box) are not offered. `point` is the point of the feature, `t` its distance along `dir`;
// `normal` and `face` are those of the first face hit (the defaults when there is none).
std::optional<LevelPick> level_pick_feature(const LevelDoc& doc, Vec3 origin, Vec3 dir, bool wantVertex,
                                            const LevelFeatureOptions& options, LevelPickCache* cache = nullptr);

// A level path as the panel and the viewport compare them: backslashes are slashes and a leading "./" is gone ("levels\\a.level.json",
// "./levels/a.level.json" and "levels/a.level.json" are one file).
std::string level_normal_path(std::string path);

// The position of corner `index` of a box or wedge (or of point `index` of a polygon's lower outline) in level space.
Vec3 level_vertex_position(const LevelBrush& brush, int index);
// How many vertices and which edges the kind offers to a click: box 8 corners and 12 edges, wedge 6 and 9, polygon one per point
// (and edge i from point i to i + 1); the other kinds none (a face is all they pick).
int level_vertex_count(const LevelBrush& brush);
std::vector<std::pair<int, int>> level_edges(const LevelBrush& brush);

// --------------------------------------------------------------------------------------------------------------- grid --
float level_snap(float value, float grid);  // the nearest multiple of `grid`; the value itself when grid <= 0
Vec3 level_snap_point(Vec3 p, float grid);
float level_snap_angle(float degrees, float step = 15.0f);  // the nearest multiple of `step` degrees

// A working plane: a point, two in-plane axes and the normal; box and polygon brushes are drawn on it.
struct LevelPlane {
    Vec3 origin{0, 0, 0};
    Vec3 u{1, 0, 0}, v{0, 0, 1}, n{0, 1, 0};  // a horizontal plane: u = +x, v = +z; a vertical one: u = up x n, v = +y
    float yaw = 0.0f;       // the brush rotation about Y that turns its local x onto u (vertical planes)
    bool vertical = false;  // the normal is horizontal
};
LevelPlane level_ground_plane(float y = 0.0f);
// The plane of the face a click picked (a horizontal face or a vertical one, axis-aligned or yawed), with its origin on the grid.
// A sloped face (a wedge's slope, a ramp, a cylinder's side) has no working plane: a teaching error.
Result<LevelPlane> level_face_plane(const LevelPick& pick, float grid);
// Where the ray meets the plane, or nullopt when it is parallel or the plane is behind the ray.
std::optional<Vec3> level_ray_plane(Vec3 origin, Vec3 dir, const LevelPlane& plane);
// A point of the plane as (s, t) along u and v from the origin, and back.
Vec2 level_plane_coords(const LevelPlane& plane, Vec3 point);
Vec3 level_plane_point(const LevelPlane& plane, float s, float t);

// A brush for the panel's Add button: a 2 m shape resting on the ground (the arch 3 x 2.5 x 0.5).
LevelBrush level_default_brush(LevelBrushKind kind, LevelBrushMode mode, float grid);
// A box from two corners (s0, t0) and (s1, t1) of the rectangle on the plane and a height along the plane's normal (a negative
// height goes the other way). The values are snapped to `grid` first. A side that ends up under the minimum size is an error.
Result<LevelBrush> level_box_from_rect(const LevelPlane& plane, float s0, float t0, float s1, float t1, float height,
                                       LevelBrushMode mode, float grid);
// An extruded polygon from the clicked (s, t) points of a horizontal plane. The points are snapped, a clockwise click order is
// reversed so the outline runs counter-clockwise seen from above, and an outline the kernel would refuse (crossing edges, a
// repeated point, no area) is a teaching error.
Result<LevelBrush> level_polygon_from_points(const LevelPlane& plane, std::span<const Vec2> clicks, float height,
                                             LevelBrushMode mode, float grid);

// ------------------------------------------------------------------------------------------------------------- drags --
// Drag the face `faceKey` of brush `index` by `distance` metres along its outward normal, keeping the opposite face where it is.
// Box, wedge ("+x" "-x" "-y" "-z"), cylinder ("+y" "-y" and the sides), stairs, arch and polygon ("+y" "-y") change `size`;
// a polygon side moves the side's two points; "clip<N>" moves the clip plane. A wedge's "slope" and an arch's "inner" cannot be
// dragged. With `grid` > 0 the face's world coordinate lands on the grid when its normal is axis-aligned, else the distance does.
Result<LevelDoc> level_drag_face(const LevelDoc& doc, std::size_t index, std::string_view faceKey, float distance,
                                 float grid);
// Drag a corner (box, wedge) or a point (polygon) by `worldDelta`; the corner's new position lands on the grid when grid > 0.
// Box and wedge keep the move in `corners` (the kernel refuses an offset that turns the solid inside out); the other kinds have
// no corners and the error says which kinds do.
Result<LevelDoc> level_drag_vertex(const LevelDoc& doc, std::size_t index, int vertex, Vec3 worldDelta, float grid);
// Drag an edge: both of its corners (points) move by the same `worldDelta`.
Result<LevelDoc> level_drag_edge(const LevelDoc& doc, std::size_t index, int a, int b, Vec3 worldDelta, float grid);
// Move the brushes by `delta`; with grid > 0 the selection's bounds minimum lands on the grid.
Result<LevelDoc> level_move_selection(const LevelDoc& doc, std::span<const std::size_t> indices, Vec3 delta,
                                      float grid);
// Turn the brushes by `degrees` around the world axis 0 (x), 1 (y) or 2 (z) through `pivot`; the angle snaps to `snapStep`
// degrees when it is > 0.
Result<LevelDoc> level_rotate_selection(const LevelDoc& doc, std::span<const std::size_t> indices, int axis,
                                        float degrees, float snapStep, Vec3 pivot);
// The centre of the bounds of the brushes (the default pivot of a rotation).
Vec3 level_selection_center(const LevelDoc& doc, std::span<const std::size_t> indices);

// ----------------------------------------------------------------------------------------------------- clip, hollow --
struct LevelClipPlane {
    Vec3 normal{0, 1, 0};
    float offset = 0.0f;  // dot(normal, p) = offset
};
// The plane through the two clicked points that contains the view direction (so it looks like a line on screen).
Result<LevelClipPlane> level_clip_plane_from_points(Vec3 p0, Vec3 p1, Vec3 viewDir);
// Cut brush `index` with that plane (level_clip_brush: keep below, above or both parts).
Result<LevelDoc> level_clip_with_points(const LevelDoc& doc, std::size_t index, Vec3 p0, Vec3 p1, Vec3 viewDir,
                                        LevelClipKeep keep);
// Hollow brush `index` to walls of `thickness` metres (level_hollow_brush: box and cylinder only), the sides in `open` left open.
Result<LevelDoc> level_hollow_request(const LevelDoc& doc, std::size_t index, float thickness,
                                      const std::vector<std::string>& open);

// ------------------------------------------------------------------------------------------------------------ select --
// What a click on brush `index` selects: the brush alone with Alt (or when it has no group), else every brush of its group and of
// the groups under it. Indices in document order.
std::vector<std::size_t> level_select_for_click(const LevelDoc& doc, std::size_t index, bool alt);

// ------------------------------------------------------------------------------------------------------------- rays --
// The k of the point (point + k * line) of the line where the ray comes closest to it, or nullopt when the ray and the line are
// (nearly) parallel: how far a mouse dragged a face along its normal, or up from the work plane.
std::optional<float> level_ray_line_param(Vec3 origin, Vec3 dir, Vec3 point, Vec3 line);
// The distance from `point` to the ray (the part in front of its origin): how many metres a pixel is worth at that point.
float level_ray_point_distance(Vec3 origin, Vec3 dir, Vec3 point);

// ---------------------------------------------------------------------------------------------------------- outlines --
struct LevelSegment {
    Vec3 a, b;
};
// The sharp edges of the brush as the kernel builds it (and the boundary of every face), in level space, for the viewport's overlay.
// A brush the kernel refuses gets the 12 edges of its bounds, which is what level_bounds_outline always gives.
std::vector<LevelSegment> level_brush_outline(const LevelBrush& brush);
std::vector<LevelSegment> level_bounds_outline(const LevelBrush& brush);

// ------------------------------------------------------------------------------------------------------ what changed --
// The indices in `after` of the brushes that are new or differ from the brush of the same id in `before`, in document order.
std::vector<std::size_t> level_changed_brushes(const LevelDoc& before, const LevelDoc& after);
// The index of the one brush that differs when it is the ONLY difference between the two documents (same brush ids in the same
// order, everything else equal): such an edit is written with level.set_brush, which keeps the rest of the file as it is.
std::optional<std::size_t> level_single_changed_brush(const LevelDoc& before, const LevelDoc& after);

// ---------------------------------------------------------------------------------------------------- the arguments --
// The arguments of level.restore that write `doc` as the whole document of `path`: what a drag sends at its release (one Undo step).
Json level_replace_args(const std::string& path, const LevelDoc& doc);
// The arguments of level.add_brush for `brush` (its fields beside `path`; an empty id is left out so the command picks one).
Json level_brush_args(const std::string& path, const LevelBrush& brush);
// The arguments of level.set_brush that make the brush `brush.id` equal to `brush`: level_brush_args, and a null for every field the
// brush leaves at its default (set_brush only changes the fields it is given, so a corner moved back to zero must say so).
Json level_set_brush_args(const std::string& path, const LevelBrush& brush);

// ------------------------------------------------------------------------------------------------------------- undo --
// An edit command's result carries `restore` (level.restore with the document as it was). The undo entry is {"$level": restore};
// redo is the same entry, made from the result of running the undo.
std::optional<Json> level_undo_entry(const Json& commandResult);
Json level_undo_args(const Json& entry);            // the restore's arguments, or null
std::string level_undo_command(const Json& entry);  // "level.restore", or "" for an entry that is not one
// The note for an edit that cannot be undone ("restoreSkipped" in the result), or "".
toolui::Text level_no_undo_note(const Json& commandResult);

}  // namespace fa::editor
