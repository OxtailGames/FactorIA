// The Level tool (Level panel > Viewport tool; docs/editor/EDITOR_MODELING.md, "Level tool"): select, draw, drag, move, rotate, clip and
// hollow the brushes of the open level document with the mouse in the 3D viewport. The maths (the pick, the work planes, the snap, the
// drags, the clip plane, the hollow) is level_model.h and has no ImGui; this file takes the mouse and the keys, keeps the gesture and
// draws the overlay.
//
// A GESTURE is ONE edit and ONE undo step. While it runs nothing is written: a drag is a pure function of the document it started from
// and the mouse (LevelGesture::start, ::preview), so the preview is always what the release would write. The release sends ONE command
// through Editor::level_run (which pushes the {"$level"} undo entry and reads the file again): level.set_brush when one brush changed
// (the rest of the file is kept as it is), level.add_brush for a drawn brush, level.clip and level.hollow for those two, and
// level.restore with the whole document for an edit of several brushes (Move, Rotate). A whole-document write first reads the file
// and compares it with what the gesture started from: when something else changed it meanwhile (the Console, an AI) the edit is
// refused with a message and nothing is written. Esc, closing the panel, switching the mode and starting the game drop a gesture.
//
// The overlay is ImDrawList lines: the engine's renderer draws the scene's entities and the LevelGeometry shows the built level, so the
// outlines of the brushes, the handles, the grid of the work plane and the previews are drawn on top. A brush in a hidden group is
// neither drawn nor picked here; the built level (the LevelGeometry, the game, its collision) still has it, because the live level is
// built from the whole document and cannot leave a group out cheaply.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <unordered_map>
#include <unordered_set>

#include "brush_view.h"
#include "editor_internal.h"
#include "imgui_internal.h"

namespace fa::editor {

namespace {

constexpr float kDegrees = 57.29577951f;
constexpr std::size_t kMaxOutlinesPerFrame =
    48;  // outlines built per frame (the rest of the brushes show their bounds meanwhile)
constexpr std::size_t kMaxPreviewBrushes = 32;  // brushes whose outline a preview draws (more: their bounds)
constexpr std::size_t kMaxHandleBrushes = 16;   // selected brushes whose handles are drawn
constexpr std::size_t kMaxSegments = 30000;     // line segments of the overlay in one frame
constexpr float kHandlePixels = 10.0f;          // a corner is picked within this many pixels
constexpr float kEdgePixels = 6.0f;             // an edge within this many

Vec3 unit(Vec3 v, Vec3 fallback) {
    const float l = length(v);
    return l > 1.0e-12f ? v * (1.0f / l) : fallback;
}

Vec3 axis_vec(int axis) { return axis == 0 ? Vec3{1, 0, 0} : axis == 2 ? Vec3{0, 0, 1} : Vec3{0, 1, 0}; }

ImU32 with_alpha(ImU32 c, int a) { return (c & 0x00FFFFFFu) | (ImU32(std::clamp(a, 0, 255)) << 24); }

// The grid the tool snaps to now: the document's grid size, or 0 (off) when the snap switch and Ctrl cancel each other out.
float grid_of(const LevelUi& u, const LevelDoc& doc) { return (u.snap != u.modCtrl) ? doc.gridSize : 0.0f; }

Vec2 snap2(Vec2 v, float grid) { return Vec2{level_snap(v.x, grid), level_snap(v.y, grid)}; }

// The indices (ascending) of the selected brushes: one pass over the document, however many are selected.
std::vector<std::size_t> selected_indices(const LevelUi& u, const LevelDoc& doc) {
    std::vector<std::size_t> out;
    if (u.selected.empty()) return out;
    const std::unordered_set<std::string_view> ids(u.selected.begin(), u.selected.end());
    for (std::size_t i = 0; i < doc.brushes.size(); ++i)
        if (ids.count(doc.brushes[i].id)) out.push_back(i);
    return out;
}

bool is_selected(const LevelUi& u, const std::string& id) {
    return std::find(u.selected.begin(), u.selected.end(), id) != u.selected.end();
}

void add_selected(LevelUi& u, const LevelDoc& doc, std::span<const std::size_t> indices) {
    for (std::size_t i : indices)
        if (i < doc.brushes.size() && !is_selected(u, doc.brushes[i].id)) u.selected.push_back(doc.brushes[i].id);
}

void remove_selected(LevelUi& u, const LevelDoc& doc, std::span<const std::size_t> indices) {
    for (std::size_t i : indices) {
        if (i >= doc.brushes.size()) continue;
        const std::string& id = doc.brushes[i].id;
        u.selected.erase(std::remove(u.selected.begin(), u.selected.end(), id), u.selected.end());
    }
}

void set_preview(LevelGesture& g, Result<LevelDoc> r) {
    if (r.ok()) {
        g.preview = std::make_shared<const LevelDoc>(std::move(r.value()));
        g.error.clear();
    } else {
        g.preview.reset();
        g.error = r.error().to_string();
    }
}

// The angle (degrees) of the ray's point on the plane through `pivot` that is square to `axis`, measured round the axis.
std::optional<float> rotation_angle(Vec3 o, Vec3 d, Vec3 pivot, int axis) {
    LevelPlane plane;
    plane.origin = pivot;
    plane.n = axis_vec(axis);
    const auto hit = level_ray_plane(o, d, plane);
    if (!hit) return std::nullopt;
    const Vec3 helper = axis == 1 ? Vec3{1, 0, 0} : Vec3{0, 1, 0};
    const Vec3 ub = normalize(cross(helper, plane.n));
    const Vec3 vb = cross(plane.n, ub);
    const Vec3 r = *hit - pivot;
    if (!(length(r) > 1.0e-4f)) return std::nullopt;
    return std::atan2(dot(r, vb), dot(r, ub)) * kDegrees;
}

// A point of the level under the ray: a pickable brush's surface, else the ground (y = 0).
std::optional<Vec3> surface_or_ground(const LevelDoc& doc, Vec3 o, Vec3 d, float grid) {
    if (const auto pick = level_pick(doc, o, d, LevelPickOptions{0.0f, 0.0f}))
        return level_snap_point(pick->point, grid);
    if (const auto hit = level_ray_plane(o, d, level_ground_plane())) return level_snap_point(*hit, grid);
    return std::nullopt;
}

LevelGesture& begin_gesture(LevelUi& u, LevelToolMode mode) {
    u.gesture = LevelGesture{};
    LevelGesture& g = u.gesture;
    g.active = true;
    g.mode = mode;
    g.start = u.doc;
    g.path = u.openPath;
    return g;
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------ state --
// The tool may work: the Level window was drawn visible this frame or the one before (a panel in a background tab or collapsed shows
// no mode to turn off, so the viewport must go back to selecting), a document is open, a LevelGeometry entity of the scene shows it
// and the game is not running.
bool Editor::level_tool_available() {
    const LevelUi& u = level_;
    if (!engine_ || !showLevel_ || !u.doc || play_ != PlayState::Edit) return false;
    if (u.drawnFrame == ~std::uint64_t{0} || uiFrame_ - u.drawnFrame > 1) return false;
    // a document no LevelGeometry entity shows is not in the scene: drawing and clicking at it would work on thin air
    return !level_geometry_entity().is_null();
}

bool Editor::level_tool_active() { return level_.toolMode != LevelToolMode::Off && level_tool_available(); }

// 1 to 9 and 0 pick the mode while the mouse is over the viewport (that turns the tool on from the keyboard); W, E, R and Q, the
// gizmo keys, switch it off so the gizmo comes back. Not while a gesture is open, a text field has the keyboard or the voxel tool
// owns the number keys.
void Editor::level_tool_keys() {
    LevelUi& u = level_;
    {  // Tab flips the clip while its gesture is open: ImGui's keyboard navigation must not move its focus with the same key
        const ImGuiID tabOwner = ImHashStr("fa_level_tool_tab");
        const bool wantTab = level_tool_available() && u.gesture.active && u.gesture.mode == LevelToolMode::Clip &&
                             (vpHovered_ || vpFocused_);
        if (wantTab)
            ImGui::SetKeyOwner(ImGuiKey_Tab, tabOwner);
        else if (ImGui::GetKeyOwner(ImGuiKey_Tab) == tabOwner)
            ImGui::SetKeyOwner(ImGuiKey_Tab, ImGuiKeyOwner_NoOwner);
    }
    if (!level_tool_available() || u.gesture.active) return;
    ImGuiIO& io = ImGui::GetIO();
    if (!(vpHovered_ || vpFocused_) || io.WantTextInput || io.KeyCtrl || io.KeyAlt || io.KeySuper) return;
    if (u.toolMode != LevelToolMode::Off &&
        (ImGui::IsKeyPressed(ImGuiKey_W, false) || ImGui::IsKeyPressed(ImGuiKey_E, false) ||
         ImGui::IsKeyPressed(ImGuiKey_R, false) || ImGui::IsKeyPressed(ImGuiKey_Q, false))) {
        u.toolMode = LevelToolMode::Off;
        u.toolStatus.clear();
        return;
    }
    if (voxel_tool_available()) return;
    static const ImGuiKey numberKeys[] = {ImGuiKey_1, ImGuiKey_2, ImGuiKey_3, ImGuiKey_4, ImGuiKey_5,
                                          ImGuiKey_6, ImGuiKey_7, ImGuiKey_8, ImGuiKey_9, ImGuiKey_0};
    for (int i = 0; i < 10; ++i)
        if (ImGui::IsKeyPressed(numberKeys[i], false)) {
            u.toolMode = level_tool_mode_for_key(i + 1);
            u.toolStatus.clear();
        }
}

// The world matrix of the LevelGeometry entity that shows the open document: level space to world space.
Mat4 Editor::level_space_matrix() {
    const Entity e = level_geometry_entity();
    return e.is_null() ? Mat4{} : world().world_matrix(e);
}

// ------------------------------------------------------------------------------------------------------------- pick --
// The pick of `mode` at the ray. A corner or an edge (Vertex and Edge modes) is grabbed within a few PIXELS of the ray, also beside
// the brush (level_pick_feature); the other modes pick the face under the ray. The sizes of a pixel come from the frame (the autotest
// uses metres). The face meshes are kept per document version.
std::optional<LevelPick> Editor::level_tool_pick(Vec3 o, Vec3 d, LevelToolMode mode) {
    LevelUi& u = level_;
    if (!u.doc) return std::nullopt;
    if (u.pickCacheVersion != u.docVersion) {
        u.pickCache.clear();
        u.pickCacheVersion = u.docVersion;
    }
    const bool wantVertex = mode == LevelToolMode::Vertex, wantEdge = mode == LevelToolMode::Edge;
    if (wantVertex || wantEdge) {
        LevelFeatureOptions opt;
        if (u.pixelWorld > 0.0f || u.pixelAngle > 0.0f) {
            opt.pixels = wantVertex ? kHandlePixels : kEdgePixels;
            opt.pixelWorld = u.pixelWorld;
            opt.pixelAngle = u.pixelAngle;
            opt.minMetres = wantVertex ? 0.02f : 0.015f;
        } else {
            opt.pixels = wantVertex ? 0.12f : 0.08f;  // no camera numbers: metres
        }
        return level_pick_feature(*u.doc, o, d, wantVertex, opt, &u.pickCache);
    }
    return level_pick(*u.doc, o, d, LevelPickOptions{0.0f, 0.0f}, &u.pickCache);
}

// ------------------------------------------------------------------------------------------------------------ press --
bool Editor::level_tool_press(Vec3 o, Vec3 d) {
    LevelUi& u = level_;
    if (!level_tool_active()) return false;
    const std::shared_ptr<const LevelDoc> held = u.doc;  // a command below replaces u.doc
    const LevelDoc& doc = *held;
    LevelGesture& g = u.gesture;
    const float grid = grid_of(u, doc);
    const LevelToolMode mode = g.active ? g.mode : u.toolMode;
    u.toolStatus.clear();
    if (g.active && g.holdsButton) return false;  // a drag is under way

    // ---- the stages that wait for a click
    if (g.active) {
        if (mode == LevelToolMode::Box) {  // stage 2: the click commits the height
            if (!g.brush) {
                u.toolStatus = g.error.empty() ? "Move the mouse up or down to set the height, then click." : g.error;
                return false;
            }
            LevelBrush b = *g.brush;
            const std::string path = g.path;
            g = LevelGesture{};
            if (!level_run("level.add_brush", level_brush_args(path, b))) return false;
            const std::string id = u.lastResult.is_object() ? u.lastResult.value("id", std::string()) : std::string();
            if (!id.empty()) u.selected = {id};
            return true;
        }
        if (mode == LevelToolMode::Polygon) {
            if (g.stage == 2) {
                if (!g.brush) {
                    u.toolStatus =
                        g.error.empty() ? "Move the mouse up or down to set the height, then click." : g.error;
                    return false;
                }
                LevelBrush b = *g.brush;
                const std::string path = g.path;
                g = LevelGesture{};
                if (!level_run("level.add_brush", level_brush_args(path, b))) return false;
                const std::string id =
                    u.lastResult.is_object() ? u.lastResult.value("id", std::string()) : std::string();
                if (!id.empty()) u.selected = {id};
                return true;
            }
            const auto hit = level_ray_plane(o, d, g.plane);
            if (!hit) {
                u.toolStatus = "The mouse does not point at the plane the outline is drawn on.";
                return false;
            }
            const Vec2 c = snap2(level_plane_coords(g.plane, *hit), grid);
            if (!g.points.empty() && distance(g.points.back(), c) < 1.0e-4f) {
                u.toolStatus = "That corner is where the last one is: click somewhere else.";
                return false;
            }
            if (int(g.points.size()) >= kLevelMaxPolygonPoints) {
                u.toolStatus = "A polygon has at most " + std::to_string(kLevelMaxPolygonPoints) +
                               " corners: press Enter to close it.";
                return false;
            }
            g.points.push_back(c);
            return true;
        }
        if (mode == LevelToolMode::Clip) {
            const auto p = surface_or_ground(*g.start, o, d, grid);
            if (!p) {
                u.toolStatus = "The mouse points at nothing: aim at a brush or at the ground.";
                return false;
            }
            if (g.stage == 2) {  // a click after the plane: start over from this point
                g.p0 = *p;
                g.stage = 1;
                g.preview.reset();
                g.error.clear();
                return true;
            }
            if (distance(*p, g.p0) < 1.0e-3f) {
                u.toolStatus = "The second point is where the first one is: click somewhere else.";
                return false;
            }
            g.p1 = *p;
            g.stage = 2;
            level_tool_move(o, d);
            return true;
        }
        return false;
    }

    // ---- a click with nothing under way
    switch (mode) {
        case LevelToolMode::Off: return false;
        case LevelToolMode::Select:
        case LevelToolMode::Hollow: {
            const auto pick = level_tool_pick(o, d, mode);
            if (!u.modShift) u.selected.clear();
            if (pick) {
                const std::vector<std::size_t> hit = level_select_for_click(doc, pick->brush, u.modAlt);
                // Shift adds what is not selected yet, and takes away what is already all selected
                const bool allSelected =
                    u.modShift && !hit.empty() && std::all_of(hit.begin(), hit.end(), [&](std::size_t i) {
                        return i < doc.brushes.size() && is_selected(u, doc.brushes[i].id);
                    });
                if (allSelected)
                    remove_selected(u, doc, hit);
                else
                    add_selected(u, doc, hit);
            }
            return true;
        }
        case LevelToolMode::Box:
        case LevelToolMode::Polygon: {
            const bool polygon = mode == LevelToolMode::Polygon;
            LevelPlane plane = level_ground_plane();
            if (const auto pick = level_tool_pick(o, d, mode)) {
                auto fp = level_face_plane(*pick, grid);
                if (!fp.ok()) {
                    u.toolStatus = fp.error().to_string();
                    return false;
                }
                plane = fp.value();
            }
            if (polygon && plane.vertical) {
                u.toolStatus = "A polygon is drawn on a horizontal plane: click the ground or a floor.";
                return false;
            }
            const auto hit = level_ray_plane(o, d, plane);
            if (!hit) {
                u.toolStatus = "The mouse points at no plane to draw on: aim at the ground or at a face.";
                return false;
            }
            const Vec2 c = snap2(level_plane_coords(plane, *hit), grid);
            LevelGesture& n = begin_gesture(u, mode);
            n.plane = plane;
            n.stage = 1;
            if (polygon) {
                n.points.push_back(c);
                n.b = c;
            } else {
                n.a = n.b = c;
                n.holdsButton = true;
            }
            return true;
        }
        case LevelToolMode::Clip: {
            const std::vector<std::size_t> sel = selected_indices(u, doc);
            std::optional<std::size_t> target;
            const auto pick = level_pick(doc, o, d, LevelPickOptions{0.0f, 0.0f});
            if (sel.size() == 1)
                target = sel.front();
            else if (pick)
                target = pick->brush;
            if (!target) {
                u.toolStatus = "Select the brush to cut (or click it) and then click the first point of the plane.";
                return false;
            }
            const auto p = surface_or_ground(doc, o, d, grid);
            if (!p) {
                u.toolStatus = "The mouse points at nothing: aim at a brush or at the ground.";
                return false;
            }
            if (sel.size() != 1) {
                u.selected.clear();
                u.selected.push_back(doc.brushes[*target].id);
            }
            LevelGesture& n = begin_gesture(u, mode);
            n.index = *target;
            n.p0 = n.p1 = *p;
            n.stage = 1;
            n.viewDir = length(u.camForward) > 0.5f ? u.camForward : unit(d, Vec3{0, 0, -1});
            return true;
        }
        case LevelToolMode::Face:
        case LevelToolMode::Edge:
        case LevelToolMode::Vertex:
        case LevelToolMode::Move:
        case LevelToolMode::Rotate: {
            const auto pick = level_tool_pick(o, d, mode);
            if (!pick) {
                const bool onBrush = (mode == LevelToolMode::Edge || mode == LevelToolMode::Vertex) &&
                                     level_tool_pick(o, d, LevelToolMode::Face).has_value();
                if (onBrush && mode == LevelToolMode::Edge)
                    u.toolStatus =
                        "Aim at an edge of a box, wedge or polygon brush: the edge lights up when it can be dragged.";
                else if (onBrush)
                    u.toolStatus = "Aim at a corner of a box, wedge or polygon brush: the corner lights up when it can "
                                   "be dragged.";
                else
                    u.toolStatus =
                        "The mouse points at no brush (a locked brush, or one in a hidden group, is not picked).";
                return false;
            }
            if (!is_selected(u, pick->brushId)) {
                u.selected.clear();
                add_selected(u, doc, level_select_for_click(doc, pick->brush, u.modAlt));
            }
            LevelGesture& n = begin_gesture(u, mode);
            n.pick = *pick;
            n.index = pick->brush;
            n.startPoint = pick->point;
            n.pressDir = unit(d, Vec3{0, 0, -1});
            n.holdsButton = true;
            if (mode == LevelToolMode::Move || mode == LevelToolMode::Rotate) {
                n.indices = selected_indices(u, doc);
                if (n.indices.empty()) {
                    n = LevelGesture{};
                    return false;
                }
                n.pivot = level_selection_center(doc, n.indices);
            }
            if (mode == LevelToolMode::Rotate) {
                n.axis = u.modAxis >= 0 ? u.modAxis : 1;
                const auto a = rotation_angle(o, d, n.pivot, n.axis);
                if (!a) {
                    u.toolStatus = "The mouse points at no place round the pivot: turn the view.";
                    n = LevelGesture{};
                    return false;
                }
                n.startAngle = *a;
            }
            return true;
        }
    }
    return false;
}

// ------------------------------------------------------------------------------------------------------------- move --
void Editor::level_tool_move(Vec3 o, Vec3 d) {
    LevelUi& u = level_;
    LevelGesture& g = u.gesture;
    if (!g.active || !g.start || !level_tool_active()) return;
    const LevelDoc& start = *g.start;
    const float grid = grid_of(u, start);
    // The height of a Box or Polygon: where the ray comes closest to the line up from the middle of what was drawn.
    auto set_height = [&](Vec2 centre) {
        const Vec3 at = level_plane_point(g.plane, centre.x, centre.y);
        if (const auto k = level_ray_line_param(o, d, at, g.plane.n)) g.height = level_snap(*k, grid);
    };
    // Where a drag is: the move of the grabbed point from the press, along the axis key held or on the plane facing the camera.
    auto drag_delta = [&](bool horizontalPlane) -> std::optional<Vec3> {
        if (u.modAxis >= 0) {
            const Vec3 axis = axis_vec(u.modAxis);
            const auto k = level_ray_line_param(o, d, g.startPoint, axis);
            if (!k) return std::nullopt;
            return axis * *k;
        }
        LevelPlane plane;
        plane.origin = g.startPoint;
        plane.n = horizontalPlane ? Vec3{0, 1, 0} : unit(g.pressDir, Vec3{0, 0, -1}) * -1.0f;
        const auto hit = level_ray_plane(o, d, plane);
        if (!hit) return std::nullopt;
        Vec3 delta = *hit - g.startPoint;
        if (horizontalPlane) delta.y = 0.0f;
        return delta;
    };
    switch (g.mode) {
        case LevelToolMode::Box: {
            if (g.stage == 1) {
                if (const auto hit = level_ray_plane(o, d, g.plane))
                    g.b = snap2(level_plane_coords(g.plane, *hit), grid);
            } else if (g.stage == 2) {
                set_height(Vec2{(g.a.x + g.b.x) * 0.5f, (g.a.y + g.b.y) * 0.5f});
                auto b = level_box_from_rect(g.plane, g.a.x, g.a.y, g.b.x, g.b.y, g.height,
                                             LevelBrushMode(std::clamp(u.addMode, 0, 1)), grid);
                if (b.ok()) {
                    g.brush = std::move(b.value());
                    g.error.clear();
                } else {
                    g.brush.reset();
                    g.error = b.error().to_string();
                }
            }
            break;
        }
        case LevelToolMode::Polygon: {
            if (g.stage == 1) {
                if (const auto hit = level_ray_plane(o, d, g.plane))
                    g.b = snap2(level_plane_coords(g.plane, *hit), grid);
            } else if (g.stage == 2) {
                Vec2 centre{0, 0};
                for (Vec2 p : g.points) centre = centre + p;
                centre = centre * (1.0f / float(std::max<std::size_t>(1, g.points.size())));
                set_height(centre);
                auto b = level_polygon_from_points(g.plane, g.points, g.height,
                                                   LevelBrushMode(std::clamp(u.addMode, 0, 1)), grid);
                if (b.ok()) {
                    g.brush = std::move(b.value());
                    g.error.clear();
                } else {
                    g.brush.reset();
                    g.error = b.error().to_string();
                }
            }
            break;
        }
        case LevelToolMode::Face: {
            const auto k = level_ray_line_param(o, d, g.startPoint, g.pick.normal);
            if (!k) return;
            set_preview(g, level_drag_face(start, g.index, g.pick.face, *k, grid));
            break;
        }
        case LevelToolMode::Edge:
        case LevelToolMode::Vertex: {
            const auto delta = drag_delta(false);
            if (!delta) return;
            if (g.mode == LevelToolMode::Edge)
                set_preview(g, level_drag_edge(start, g.index, g.pick.edgeA, g.pick.edgeB, *delta, grid));
            else
                set_preview(g, level_drag_vertex(start, g.index, g.pick.vertex, *delta, grid));
            break;
        }
        case LevelToolMode::Move: {
            // On the horizontal plane through the grabbed point, unless the view is nearly level with it: then the plane facing
            // the camera (and the up axis key moves along y).
            const bool horizontal = std::fabs(g.pressDir.y) > 0.15f;
            const auto delta = drag_delta(horizontal);
            if (!delta) return;
            set_preview(g, level_move_selection(start, g.indices, *delta, grid));
            break;
        }
        case LevelToolMode::Rotate: {
            const auto angle = rotation_angle(o, d, g.pivot, g.axis);
            if (!angle) return;
            float deg = *angle - g.startAngle;
            while (deg > 180.0f) deg -= 360.0f;
            while (deg < -180.0f) deg += 360.0f;
            set_preview(g, level_rotate_selection(start, g.indices, g.axis, deg, grid > 0.0f ? 15.0f : 0.0f, g.pivot));
            break;
        }
        case LevelToolMode::Clip: {
            if (g.stage == 1) {
                if (const auto p = surface_or_ground(start, o, d, grid)) g.p1 = *p;
            }
            if (distance(g.p0, g.p1) < 1.0e-3f) {
                g.preview.reset();
                g.error.clear();
                break;
            }
            set_preview(g, level_clip_with_points(start, g.index, g.p0, g.p1, g.viewDir, g.keep));
            break;
        }
        case LevelToolMode::Off:
        case LevelToolMode::Select:
        case LevelToolMode::Hollow: break;
    }
}

// ----------------------------------------------------------------------------------------------------------- release --
// Writes what an edit of the document `before` into `after` is, as ONE command: level.set_brush when one brush differs,
// level.restore with the whole document otherwise (either one after checking that the file still holds `before`).
bool Editor::level_tool_commit(const LevelDoc& before, const LevelDoc& after, const std::string& path) {
    LevelUi& u = level_;
    if (before == after) return false;
    if (path != u.openPath) {
        u.toolStatus = "The open level document changed while you were editing: the edit was not written.";
        notify(u.toolStatus, 1);
        return false;
    }
    // both writes put numbers of `before` back: the file must still hold it (level_run_from)
    if (const auto one = level_single_changed_brush(before, after))
        return level_run_from("level.set_brush", level_set_brush_args(path, after.brushes[*one]), before);
    return level_run_from("level.restore", level_replace_args(path, after), before);
}

bool Editor::level_tool_release() {
    LevelUi& u = level_;
    LevelGesture& g = u.gesture;
    if (!g.active) return false;
    if (g.mode == LevelToolMode::Box && g.stage == 1) {  // the rectangle is set: the height comes next
        if (auto probe = level_box_from_rect(g.plane, g.a.x, g.a.y, g.b.x, g.b.y, 1.0f, LevelBrushMode::Add, 0.0f);
            !probe.ok()) {
            u.toolStatus = "Drag a rectangle with sides of at least the minimum size: " + probe.error().to_string();
            g = LevelGesture{};
            return false;
        }
        g.stage = 2;
        g.holdsButton = false;
        g.height = 0.0f;
        return true;
    }
    if (!g.holdsButton) return false;
    const std::shared_ptr<const LevelDoc> start = g.start;
    const std::shared_ptr<const LevelDoc> preview = g.preview;
    const std::string path = g.path, error = g.error;
    g = LevelGesture{};
    if (!preview) {
        u.toolStatus = error;  // the model's teaching error, or nothing when the mouse never moved
        return false;
    }
    return level_tool_commit(*start, *preview, path);
}

// ------------------------------------------------------------------------------------------------------------- keys --
bool Editor::level_tool_confirm() {
    LevelUi& u = level_;
    if (!level_tool_active()) return false;
    LevelGesture& g = u.gesture;
    const std::shared_ptr<const LevelDoc> held = u.doc;
    if (g.active && g.mode == LevelToolMode::Polygon && g.stage == 1) {
        if (g.points.size() < 3) {
            u.toolStatus = "A polygon needs at least three corners: click the rest of them.";
            return false;
        }
        auto probe = level_polygon_from_points(g.plane, g.points, 1.0f, LevelBrushMode::Add, 0.0f);
        if (!probe.ok()) {
            u.toolStatus = probe.error().to_string();  // Backspace takes the last corner back
            return false;
        }
        g.stage = 2;
        g.height = 0.0f;
        g.brush.reset();
        return true;
    }
    if (g.active && g.mode == LevelToolMode::Clip && g.stage == 2) {
        if (!g.preview) {
            u.toolStatus = g.error.empty() ? "The plane cuts nothing: click two other points." : g.error;
            return false;
        }
        auto plane = level_clip_plane_from_points(g.p0, g.p1, g.viewDir);
        if (!plane.ok()) {
            u.toolStatus = plane.error().to_string();
            return false;
        }
        static const char* const keeps[] = {"below", "above", "both"};
        const std::string id = g.start->brushes[g.index].id, path = g.path;
        const LevelClipPlane p = plane.value();
        const char* keep = keeps[std::clamp(int(g.keep), 0, 2)];
        g = LevelGesture{};
        return level_run(
            "level.clip",
            Json::object({{"path", path},
                          {"id", id},
                          {"normal", Json::array({double(p.normal.x), double(p.normal.y), double(p.normal.z)})},
                          {"offset", double(p.offset)},
                          {"keep", keep}}));
    }
    if (!g.active && u.toolMode == LevelToolMode::Hollow) {
        const std::vector<std::size_t> sel = selected_indices(u, *held);
        if (sel.size() != 1) {
            u.toolStatus = "Hollow needs exactly one selected brush: click a box or a cylinder.";
            return false;
        }
        std::vector<std::string> open;
        if (u.hollowOpenTop) open.push_back("+y");
        auto room = level_hollow_request(*held, sel.front(), u.hollowThickness, open);
        if (!room.ok()) {
            u.toolStatus = room.error().to_string();
            return false;
        }
        Json args = Json::object(
            {{"path", u.openPath}, {"id", held->brushes[sel.front()].id}, {"thickness", double(u.hollowThickness)}});
        if (u.hollowOpenTop) args["open"] = Json::array({"+y"});
        return level_run("level.hollow", args);
    }
    return false;
}

void Editor::level_tool_flip() {
    LevelGesture& g = level_.gesture;
    if (!g.active || g.mode != LevelToolMode::Clip) return;
    g.keep = g.keep == LevelClipKeep::Below ? LevelClipKeep::Above : LevelClipKeep::Below;
    if (g.stage == 2 && g.start)
        set_preview(g, level_clip_with_points(*g.start, g.index, g.p0, g.p1, g.viewDir, g.keep));
}

void Editor::level_tool_back() {
    LevelGesture& g = level_.gesture;
    if (!g.active || g.mode != LevelToolMode::Polygon) return;
    if (g.stage == 2) {
        g.stage = 1;
        g.brush.reset();
        g.error.clear();
    } else if (!g.points.empty()) {
        g.points.pop_back();
        if (g.points.empty()) g = LevelGesture{};
    }
}

void Editor::level_tool_cancel() { level_.gesture = LevelGesture{}; }

// ------------------------------------------------------------------------------------------------------------ frame --
bool Editor::level_tool_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered) {
    LevelUi& u = level_;
    if (!engine_ || r.target_width() <= 0 || !u.doc) {
        u.hover.reset();
        return false;
    }
    ImGuiIO& io = ImGui::GetIO();
    const ViewMap map{&r, imgMin, size};
    const Mat4 inv = level_space_matrix().inverse();
    auto ray = [&](ImVec2 m, Vec3& o, Vec3& d) {
        Vec3 wo, wd;
        r.screen_ray(map.design(m), wo, wd);
        o = inv.transform_point(wo);
        d = inv.transform_dir(wd);
    };
    Vec3 o, d;
    ray(io.MousePos, o, d);
    {  // how big a pixel is, for the pick tolerances, and where the camera looks
        Vec3 o2, d2;
        ray(ImVec2(io.MousePos.x + 1.0f, io.MousePos.y), o2, d2);
        u.pixelWorld = length(o2 - o);
        u.pixelAngle = std::acos(std::clamp(dot(unit(d, Vec3{0, 0, -1}), unit(d2, Vec3{0, 0, -1})), -1.0f, 1.0f));
        Vec3 co, cd;
        ray(ImVec2(imgMin.x + size.x * 0.5f, imgMin.y + size.y * 0.5f), co, cd);
        u.camForward = unit(cd, Vec3{0, 0, -1});
    }
    const bool keys = (vpHovered_ || vpFocused_) && !io.WantTextInput;
    u.modShift = io.KeyShift;
    u.modAlt = io.KeyAlt;
    u.modCtrl = io.KeyCtrl;
    u.modAxis = !keys                          ? -1
                : ImGui::IsKeyDown(ImGuiKey_X) ? 0
                : ImGui::IsKeyDown(ImGuiKey_Y) ? 1
                : ImGui::IsKeyDown(ImGuiKey_Z) ? 2
                                               : -1;
    LevelGesture& g = u.gesture;
    if (g.active && g.path != u.openPath) level_tool_cancel();
    if (keys) {
        if (ImGui::IsKeyPressed(ImGuiKey_Escape, false) && g.active) {
            level_tool_cancel();
            return true;
        }
        if (ImGui::IsKeyPressed(ImGuiKey_Enter, false) || ImGui::IsKeyPressed(ImGuiKey_KeypadEnter, false))
            level_tool_confirm();
        if (ImGui::IsKeyPressed(ImGuiKey_Tab, false)) level_tool_flip();
        if (ImGui::IsKeyPressed(ImGuiKey_Backspace, false)) level_tool_back();
    }

    if (u.gesture.active) {
        if (u.gesture.holdsButton) {
            if (!io.MouseDown[0]) {
                level_tool_release();
                return true;
            }
            level_tool_move(o, d);
        } else {
            if (hovered) level_tool_move(o, d);
            if (hovered && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) level_tool_press(o, d);
        }
        return true;
    }

    // ---- nothing under way: what the mouse points at (handles light up), and the plane a draw would start on
    const LevelDoc& doc = *u.doc;
    u.hover.reset();
    u.hasWork = false;
    if (hovered) {
        const LevelToolMode mode = u.toolMode;
        if (mode != LevelToolMode::Off && mode != LevelToolMode::Box && mode != LevelToolMode::Polygon)
            u.hover = level_tool_pick(o, d, mode);
        if (mode == LevelToolMode::Box || mode == LevelToolMode::Polygon) {
            LevelPlane plane = level_ground_plane();
            if (const auto pick = level_tool_pick(o, d, mode)) {
                auto fp = level_face_plane(*pick, grid_of(u, doc));
                if (fp.ok()) plane = fp.value();
            }
            if (!(mode == LevelToolMode::Polygon && plane.vertical))
                if (const auto hit = level_ray_plane(o, d, plane)) {
                    u.workPlane = plane;
                    u.workPoint = *hit;
                    u.hasWork = true;
                }
        }
        if (ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
            level_tool_press(o, d);
            return true;
        }
    }
    return false;
}

// ------------------------------------------------------------------------------------------------------------- draw --
void Editor::level_tool_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size) {
    LevelUi& u = level_;
    if (!level_tool_active() || r.target_width() <= 0) return;
    const std::shared_ptr<const LevelDoc> held = u.doc;
    const LevelDoc& doc = *held;
    const Mat4 wm = level_space_matrix();
    const ViewMap map{&r, imgMin, size};
    dl->PushClipRect(imgMin, ImVec2(imgMin.x + size.x, imgMin.y + size.y), true);
    std::size_t drawn = 0;
    auto project = [&](Vec3 p, ImVec2& out) {
        const Vec3 w = wm.transform_point(p);
        if (!r.in_front_of_camera(w)) return false;
        out = map.to_screen(w);
        return true;
    };
    auto line = [&](Vec3 a, Vec3 b, ImU32 col, float thickness) {
        if (drawn >= kMaxSegments) return;
        ImVec2 pa, pb;
        if (!project(a, pa) || !project(b, pb)) return;
        dl->AddLine(pa, pb, col, thickness);
        ++drawn;
    };
    auto outline = [&](const std::vector<LevelSegment>& segs, ImU32 col, float thickness) {
        for (const LevelSegment& s : segs) line(s.a, s.b, col, thickness);
    };
    auto dot_at = [&](Vec3 p, float radius, ImU32 col, bool filled) {
        ImVec2 pp;
        if (!project(p, pp)) return;
        if (filled)
            dl->AddCircleFilled(pp, radius, col);
        else
            dl->AddCircle(pp, radius, col, 12, 1.5f);
    };
    const ImU32 cSelected = IM_COL32(255, 200, 60, 255), cLocked = IM_COL32(140, 140, 155, 170),
                cSubtract = IM_COL32(255, 105, 95, 200), cGrouped = IM_COL32(110, 190, 255, 190),
                cPlain = IM_COL32(205, 215, 225, 170), cHover = IM_COL32(255, 255, 255, 255),
                cPreview = IM_COL32(90, 255, 190, 255), cBad = IM_COL32(255, 90, 80, 255);

    // ---- the grid of the work plane (Box and Polygon): lines round the point the mouse points at
    const LevelGesture& g = u.gesture;
    const bool drawing = u.toolMode == LevelToolMode::Box || u.toolMode == LevelToolMode::Polygon;
    if (drawing && (g.active || u.hasWork) && doc.gridSize > 0.0f) {
        const LevelPlane& plane = g.active ? g.plane : u.workPlane;
        const Vec3 around = g.active ? level_plane_point(plane, g.b.x, g.b.y) : u.workPoint;
        const Vec2 c = level_plane_coords(plane, around);
        float step = doc.gridSize;
        for (int i = 0; i < 12; ++i) {  // a grid finer than a few pixels is drawn every 2nd, 4th... line
            ImVec2 p0, p1;
            if (!project(level_plane_point(plane, c.x, c.y), p0) ||
                !project(level_plane_point(plane, c.x + step, c.y), p1))
                break;
            if (std::hypot(p1.x - p0.x, p1.y - p0.y) >= 8.0f) break;
            step *= 2.0f;
        }
        const float s0 = std::floor(c.x / step) * step, t0 = std::floor(c.y / step) * step;
        constexpr int kHalf = 6;
        for (int i = -kHalf; i <= kHalf + 1; ++i) {
            const float fade = 1.0f - std::fabs(float(i) - 0.5f) / float(kHalf + 1);
            const ImU32 col = IM_COL32(150, 200, 255, int(110.0f * std::clamp(fade, 0.0f, 1.0f)));
            line(level_plane_point(plane, s0 + float(i) * step, t0 - float(kHalf) * step),
                 level_plane_point(plane, s0 + float(i) * step, t0 + float(kHalf + 1) * step), col, 1.0f);
            line(level_plane_point(plane, s0 - float(kHalf) * step, t0 + float(i) * step),
                 level_plane_point(plane, s0 + float(kHalf + 1) * step, t0 + float(i) * step), col, 1.0f);
        }
    }

    // ---- the outlines of the brushes (a hidden group's are not drawn)
    if (u.outlineVersion != u.docVersion || u.outlines.size() != doc.brushes.size()) {
        // an edit changes a few brushes: the others keep their outline (found by id), the changed ones are built again
        std::vector<std::vector<LevelSegment>> kept(doc.brushes.size());
        std::vector<char> keptBuilt(doc.brushes.size(), 0);
        if (u.outlineDoc && u.outlineDoc->brushes.size() == u.outlines.size()) {
            std::unordered_map<std::string_view, std::size_t> before;
            before.reserve(u.outlineDoc->brushes.size());
            for (std::size_t i = 0; i < u.outlineDoc->brushes.size(); ++i) before[u.outlineDoc->brushes[i].id] = i;
            for (std::size_t j = 0; j < doc.brushes.size(); ++j) {
                const auto it = before.find(doc.brushes[j].id);
                if (it == before.end() || !u.outlineBuilt[it->second] ||
                    !(u.outlineDoc->brushes[it->second] == doc.brushes[j]))
                    continue;
                kept[j] = std::move(u.outlines[it->second]);
                keptBuilt[j] = 1;
            }
        }
        u.outlines = std::move(kept);
        u.outlineBuilt = std::move(keptBuilt);
        u.outlineDoc = held;
        u.outlineVersion = u.docVersion;
    }
    std::unordered_set<std::string_view> selectedIds(u.selected.begin(), u.selected.end());
    std::size_t built = 0;
    for (std::size_t i = 0; i < doc.brushes.size() && drawn < kMaxSegments; ++i) {
        const LevelBrush& b = doc.brushes[i];
        if (level_brush_hidden(doc, b)) continue;
        if (!u.outlineBuilt[i] && built < kMaxOutlinesPerFrame) {
            u.outlines[i] = level_brush_outline(b);
            u.outlineBuilt[i] = 1;
            ++built;
        }
        const bool sel = selectedIds.count(b.id) != 0;
        const ImU32 col = sel                                  ? cSelected
                          : level_brush_locked(doc, b)         ? cLocked
                          : b.mode == LevelBrushMode::Subtract ? cSubtract
                          : !b.group.empty()                   ? cGrouped
                                                               : cPlain;
        if (u.outlineBuilt[i])
            outline(u.outlines[i], col, sel ? 2.0f : 1.0f);
        else
            outline(level_bounds_outline(b), with_alpha(col, 90), 1.0f);
    }

    // ---- handles
    const std::vector<std::size_t> sel = selected_indices(u, doc);
    if (u.toolMode == LevelToolMode::Vertex || u.toolMode == LevelToolMode::Edge) {
        for (std::size_t k = 0; k < sel.size() && k < kMaxHandleBrushes; ++k) {
            const LevelBrush& b = doc.brushes[sel[k]];
            if (u.toolMode == LevelToolMode::Vertex) {
                for (int v = 0; v < level_vertex_count(b); ++v)
                    dot_at(level_vertex_position(b, v), 4.0f, cSelected, true);
            } else {
                for (const auto& e : level_edges(b))
                    line(level_vertex_position(b, e.first), level_vertex_position(b, e.second),
                         with_alpha(cSelected, 150), 3.0f);
            }
        }
    }
    if (u.hover && !g.active && u.hover->brush < doc.brushes.size()) {
        const LevelPick& h = *u.hover;
        const LevelBrush& b = doc.brushes[h.brush];
        if (h.brush < u.outlineBuilt.size() && u.outlineBuilt[h.brush])
            outline(u.outlines[h.brush], cHover, 2.0f);
        else
            outline(level_brush_outline(b), cHover, 2.0f);
        if (h.feature == LevelFeature::Vertex) dot_at(level_vertex_position(b, h.vertex), 6.0f, cHover, true);
        if (h.feature == LevelFeature::Edge)
            line(level_vertex_position(b, h.edgeA), level_vertex_position(b, h.edgeB), cHover, 4.0f);
        if (h.feature == LevelFeature::Face && u.toolMode == LevelToolMode::Face) {
            dot_at(h.point, 4.0f, cHover, true);
            line(h.point, h.point + h.normal * 0.5f, cHover, 2.0f);
        }
    }

    // ---- the gesture's preview
    auto preview_doc = [&](const LevelDoc& start, const LevelDoc& after, ImU32 col) {
        const std::vector<std::size_t> changed = level_changed_brushes(start, after);
        std::size_t shown = 0;
        for (std::size_t i : changed) {
            if (i >= after.brushes.size()) continue;
            if (shown++ < kMaxPreviewBrushes)
                outline(level_brush_outline(after.brushes[i]), col, 2.0f);
            else
                outline(level_bounds_outline(after.brushes[i]), col, 1.0f);
        }
    };
    std::string error = u.toolStatus;
    if (g.active && g.start) {
        if (g.preview) preview_doc(*g.start, *g.preview, cPreview);
        if (!g.error.empty()) error = g.error;
        switch (g.mode) {
            case LevelToolMode::Box: {
                const Vec3 c[4] = {level_plane_point(g.plane, g.a.x, g.a.y), level_plane_point(g.plane, g.b.x, g.a.y),
                                   level_plane_point(g.plane, g.b.x, g.b.y), level_plane_point(g.plane, g.a.x, g.b.y)};
                for (int i = 0; i < 4; ++i) line(c[i], c[(i + 1) % 4], cPreview, 2.0f);
                if (g.brush) outline(level_brush_outline(*g.brush), cPreview, 2.0f);
                break;
            }
            case LevelToolMode::Polygon: {
                if (g.brush) {
                    outline(level_brush_outline(*g.brush), cPreview, 2.0f);
                } else {
                    for (std::size_t i = 0; i < g.points.size(); ++i) {
                        dot_at(level_plane_point(g.plane, g.points[i].x, g.points[i].y), 4.0f, cPreview, true);
                        if (i + 1 < g.points.size())
                            line(level_plane_point(g.plane, g.points[i].x, g.points[i].y),
                                 level_plane_point(g.plane, g.points[i + 1].x, g.points[i + 1].y), cPreview, 2.0f);
                    }
                    if (g.stage == 1 && !g.points.empty())
                        line(level_plane_point(g.plane, g.points.back().x, g.points.back().y),
                             level_plane_point(g.plane, g.b.x, g.b.y), with_alpha(cPreview, 150), 1.0f);
                }
                break;
            }
            case LevelToolMode::Clip: {
                dot_at(g.p0, 5.0f, cPreview, true);
                dot_at(g.p1, 5.0f, cPreview, true);
                const Vec3 mid = (g.p0 + g.p1) * 0.5f, half = (g.p1 - g.p0) * 2.0f;
                line(mid - half, mid + half, g.preview ? cPreview : cBad, 1.5f);
                break;
            }
            default: break;
        }
    } else if (u.toolMode == LevelToolMode::Hollow && sel.size() == 1) {
        // the room the Enter key would make: tried again only when what it depends on changes
        const std::string key = std::to_string(u.docVersion) + "|" + doc.brushes[sel.front()].id + "|" +
                                std::to_string(u.hollowThickness) + (u.hollowOpenTop ? "|open" : "|closed");
        if (key != u.hollowKey) {
            u.hollowKey = key;
            std::vector<std::string> open;
            if (u.hollowOpenTop) open.push_back("+y");
            auto room = level_hollow_request(doc, sel.front(), u.hollowThickness, open);
            u.hollowPreview = room.ok() ? std::make_shared<const LevelDoc>(std::move(room.value())) : nullptr;
            u.hollowError = room.ok() ? std::string() : room.error().to_string();
        }
        if (error.empty()) error = u.hollowError;  // shown every frame, not only when the key changes
        if (u.hollowPreview) preview_doc(doc, *u.hollowPreview, cPreview);
    }

    // ---- the words: the mode and what it does, and the teaching error of the last refused edit
    if (u.toolMode != LevelToolMode::Off) {
        char head[640];
        std::snprintf(head, sizeof head, "Level tool - %s (grid %s): %s", level_tool_mode_name(u.toolMode),
                      grid_of(u, doc) > 0.0f ? "snap" : "free", level_tool_mode_hint(u.toolMode));
        const float wrap = std::max(120.0f, size.x - 16.0f);
        ImFont* font = ImGui::GetFont();
        const float fs = ImGui::GetFontSize();
        const ImVec2 at(imgMin.x + 8.0f, imgMin.y + 8.0f);
        const ImVec2 hs = ImGui::CalcTextSize(head, nullptr, false, wrap);
        dl->AddRectFilled(ImVec2(at.x - 4, at.y - 3), ImVec2(at.x + hs.x + 4, at.y + hs.y + 3), IM_COL32(0, 0, 0, 140),
                          3.0f);
        dl->AddText(font, fs, at, IM_COL32(255, 235, 170, 255), head, nullptr, wrap);
        if (!error.empty()) {
            const ImVec2 at2(at.x, at.y + hs.y + 8.0f);
            const ImVec2 es = ImGui::CalcTextSize(error.c_str(), nullptr, false, wrap);
            dl->AddRectFilled(ImVec2(at2.x - 4, at2.y - 3), ImVec2(at2.x + es.x + 4, at2.y + es.y + 3),
                              IM_COL32(0, 0, 0, 160), 3.0f);
            dl->AddText(font, fs, at2, IM_COL32(255, 140, 120, 255), error.c_str(), nullptr, wrap);
        }
    }
    dl->PopClipRect();
}

}  // namespace fa::editor
