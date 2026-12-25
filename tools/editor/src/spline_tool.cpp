// The spline tool (View > Spline tool): draw and edit the curve of a Spline component in the viewport, 2D and 3D. While the panel is open
// and an entity with a Spline is selected the tool owns the viewport's clicks (P hands them back to the transform gizmos, W / E / R / Q
// too): drag a point (on the plane through it that faces the camera, or along an axis while X / Y / Z is held, Ctrl snaps), drag a
// tangent handle (the point becomes a bezier point; the opposite handle follows on the same line, Alt breaks it), Ctrl+click on the curve
// inserts a point that keeps the shape, Ctrl+click elsewhere adds a point at the end, Delete removes the picked point, M changes its mode.
// Nothing here edits the world directly: every change is a `scene.set_component` on Spline.points (or closed / space) through
// Editor::edit_command, the path the Inspector, the Console and the AI use, so a drag is ONE undo step (a merge key), an insert, a
// delete and a mode change one step each, the scene file and the "lost on Stop" rule come with it, and World::entity_revision moves.
// The curve of every Spline entity is drawn as an editor overlay in Edit and Paused (a dim line; the selected ones bright, with the width
// as two side lines, the direction and the start); Editor::pick_at also selects a spline entity by a click on its curve.
// The maths (hit tests, drag, the edits of the list) is in spline_tool_model.h.
#include <algorithm>
#include <cmath>
#include <format>
#include <functional>
#include <optional>
#include <unordered_set>

#include "editor_internal.h"
#include "fa/scene/camera_mask.h"
#include "imgui_internal.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {

constexpr float kHitPx = 7.0f;  // how close to a point, a handle or the curve the mouse has to be
constexpr int kMaxDrawn = 128;  // splines drawn per frame (the selected ones first)

// The viewport's mapping between the world, the design pixels and the panel.
struct View {
    Renderer* r = nullptr;
    ImVec2 imgMin{0, 0}, size{1, 1};
    float tw = 1, th = 1;
    bool threeD = false;  // 3D spline seen by a perspective camera: drag on the plane facing the camera
    bool perspective =
        false;  // the camera is perspective: a point behind it has no place on the screen (2D splines too)

    Vec2 to_panel(Vec2 d) const { return {imgMin.x + d.x / tw * size.x, imgMin.y + d.y / th * size.y}; }
    Vec2 design_of(Vec2 m) const { return {(m.x - imgMin.x) / size.x * tw, (m.y - imgMin.y) / size.y * th}; }
    Vec2 project(Vec3 world) const { return to_panel(r->view_world_to_screen(world)); }
    bool visible(Vec3 world) const { return !perspective || r->view_in_front(world); }
    // The mouse on the plane through `pivot` that faces the camera (3D) or z = pivot.z (2D).
    std::optional<Vec3> on_plane(Vec2 mouse, Vec3 pivot) const {
        const Vec2 d = design_of(mouse);
        if (!threeD) {
            Vec3 p = r->view_screen_to_world(d, pivot.z);
            p.z = pivot.z;
            return p;
        }
        Vec3 o, dir, o2, forward;
        r->view_screen_ray(d, o, dir);
        r->view_screen_ray(Vec2{tw * 0.5f, th * 0.5f}, o2, forward);
        Vec3 hit;
        if (!ray_plane(o, dir, pivot, forward, hit)) return std::nullopt;
        return hit;
    }
};

View make_view(Renderer& r, ImVec2 imgMin, ImVec2 size, bool threeD, bool perspective) {
    View v;
    v.r = &r;
    v.imgMin = imgMin;
    v.size = size;
    v.tw = float(r.target_width());
    v.th = float(r.target_height());
    v.threeD = threeD;
    v.perspective = perspective;
    return v;
}

ImVec2 im(Vec2 p) { return ImVec2(p.x, p.y); }

// A point's marker: a circle for smooth, a diamond for bezier, a square for corner.
void marker(ImDrawList* dl, SplineMode mode, Vec2 c, float half, ImU32 fill, ImU32 outline) {
    switch (mode) {
        case SplineMode::Corner:
            dl->AddRectFilled(ImVec2(c.x - half, c.y - half), ImVec2(c.x + half, c.y + half), fill);
            dl->AddRect(ImVec2(c.x - half, c.y - half), ImVec2(c.x + half, c.y + half), outline, 0, 0, 1.5f);
            break;
        case SplineMode::Bezier: {
            const ImVec2 q[4] = {ImVec2(c.x, c.y - half - 1), ImVec2(c.x + half + 1, c.y), ImVec2(c.x, c.y + half + 1),
                                 ImVec2(c.x - half - 1, c.y)};
            dl->AddConvexPolyFilled(q, 4, fill);
            dl->AddPolyline(q, 4, outline, ImDrawFlags_Closed, 1.5f);
            break;
        }
        default:
            dl->AddCircleFilled(im(c), half, fill);
            dl->AddCircle(im(c), half, outline, 0, 1.5f);
            break;
    }
}

const char* mode_label(SplineMode m) {
    return m == SplineMode::Bezier ? "bezier" : m == SplineMode::Corner ? "corner" : "smooth";
}

}  // namespace

// ------------------------------------------------------------------------------------------------------- the curves --
SplineUi::Cached* Editor::spline_cached(Entity e) {
    World& w = world();
    const Spline* sp = e.is_null() ? nullptr : w.get<Spline>(e);
    if (!sp) return nullptr;
    SplineUi& u = spline_;
    if (u.cache.size() > 256) {  // entities that went away: drop what was not drawn for a while
        for (auto it = u.cache.begin(); it != u.cache.end();)
            it = (uiFrame_ > 120 && it->second.usedFrame + 120 < uiFrame_) ? u.cache.erase(it) : std::next(it);
    }
    SplineUi::Cached& c = u.cache[w.id_of(e)];
    const bool same = c.usedFrame != 0 && c.closed == sp->closed && c.space == sp->space && c.width == sp->width &&
                      c.up.x == sp->up.x && c.up.y == sp->up.y && c.up.z == sp->up.z && c.points == sp->points;
    if (!same) {
        c.points = sp->points;
        c.closed = sp->closed;
        c.space = sp->space;
        c.width = sp->width;
        c.up = sp->up;
        c.curve = build_spline_curve(*sp);
        c.poly = spline_polyline(c.curve);
    }
    c.usedFrame = uiFrame_ == 0 ? 1 : uiFrame_;
    return &c;
}

bool Editor::spline_tool_active() {
    if (!showSplineTool_ || !spline_.editing || !engine_ || play_ != PlayState::Edit) return false;
    const Entity e = selected();
    return !e.is_null() && world().has<Spline>(e);
}

bool Editor::spline_write(const std::string& id, const std::string& key, const Json& points, std::string* err) {
    const CommandResult res =
        edit_command(key, "scene.set_component", field_edit_args(id, "Spline", "points", points), err);
    if (!res.ok)
        notify("Could not change the spline: " + (err && !err->empty() ? *err : std::string("the command failed")), 2);
    return res.ok;
}

// A key for an edit of one step: never the key of an earlier edit, so it does not merge into one.
std::string Editor::spline_edit_key(const std::string& id, const char* what) {
    return "spline:" + id + ":" + what + ":" + std::to_string(++spline_.serial);
}

void Editor::spline_end_drag(bool cancel) {
    SplineUi::Drag& d = spline_.drag;
    if (!d.active) return;
    d.active = false;
    if (d.wrote && !cancel) ++spline_.drags;
    if (!cancel || !d.wrote || !engine_) return;
    // Esc: put the start list back and leave nothing behind, neither an undo step nor a dirty scene.
    if (lastEditKey_ == d.key) lastEditTime_ = time_;
    std::string err;
    spline_write(d.id, d.key, d.start, &err);
    if (play_ == PlayState::Edit && !undo_.empty()) {
        undo_.pop_back();
        redo_ = std::move(d.redoBefore);
        dirty_ = d.dirtyBefore;
        lastEditKey_.clear();
    }
}

// P hands the viewport back to the transform gizmos and takes it again; W / E / R / Q do the first (the gizmo's own key handling then
// switches its mode in the same frame).
void Editor::spline_tool_keys() {
    if (!showSplineTool_ || !engine_ || play_ != PlayState::Edit) return;
    const Entity e = selected();
    if (e.is_null() || !world().has<Spline>(e)) return;
    ImGuiIO& io = ImGui::GetIO();
    if (!(vpHovered_ || vpFocused_) || io.WantTextInput || io.KeyCtrl || io.KeyAlt || io.KeySuper) return;
    if (ImGui::IsKeyPressed(ImGuiKey_P, false)) {
        spline_end_drag(true);
        spline_.editing = !spline_.editing;
        return;
    }
    if (spline_.editing && (ImGui::IsKeyPressed(ImGuiKey_W, false) || ImGui::IsKeyPressed(ImGuiKey_E, false) ||
                            ImGui::IsKeyPressed(ImGuiKey_R, false) || ImGui::IsKeyPressed(ImGuiKey_Q, false))) {
        spline_end_drag(true);
        spline_.editing = false;
    }
}

// ----------------------------------------------------------------------------------------------------------- viewport --
bool Editor::spline_tool_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered) {
    SplineUi& u = spline_;
    SplineUi::Drag& d = u.drag;
    u.hover = SplineHit{};
    u.note.clear();
    if (!engine_ || r.target_width() <= 0) return false;
    World& w = world();
    ImGuiIO& io = ImGui::GetIO();
    const Entity e = selected();
    Spline* sp = e.is_null() ? nullptr : w.get<Spline>(e);
    if (!sp) {
        spline_end_drag(false);
        return false;
    }
    const std::string id = w.id_of(e);
    u.select_owner(id);
    if (d.active && d.id != id) spline_end_drag(false);
    if (!spline_points_editable(sp->points, sp->width)) {
        spline_end_drag(false);
        u.note = spline_not_editable_text();
        return false;
    }
    const bool twoD = sp->space == SplineSpace::Space2D;
    const View view = make_view(r, imgMin, size, !twoD && !view_is_flat(), view_is_perspective());
    SplineUi::Cached* cached = spline_cached(e);
    const SplineCurve& curve = cached->curve;
    const std::size_t n = curve.pointCount;
    if (u.selected >= int(n)) u.selected = int(n) - 1;
    const Mat4 wm = w.world_matrix(e);
    const Mat4 inv = wm.inverse();
    const ProjectFn project = [&view](Vec3 p) { return view.project(p); };
    const std::function<Vec3(Vec3)> toWorld = [&wm](Vec3 p) { return wm.transform_point(p); };
    const std::function<bool(Vec3)> visible = [&view](Vec3 p) { return view.visible(p); };
    const Vec2 mouse{io.MousePos.x, io.MousePos.y};

    const SplineScreen scr = spline_screen_layout(curve, cached->poly, u.selected, toWorld, project, visible);
    for (std::size_t i = 0; i < scr.points.size() && i < 400; ++i)
        at_track_at("spline:point:" + std::to_string(i), scr.points[i], scr.pointOk[i] != 0);
    for (const SplineScreen::Tangent& t : scr.tangents)
        at_track_at(std::string("spline:tangent:") + (t.out ? "out:" : "in:") + std::to_string(t.point), t.at, t.ok);

    const bool keys = (vpHovered_ || vpFocused_) && !io.WantTextInput && !io.KeyCtrl && !io.KeyAlt && !io.KeySuper;
    if (!d.active && hovered) u.hover = spline_hit(scr, mouse, kHitPx);
    if (d.active && !d.wrote && !io.MouseDown[0]) spline_end_drag(false);

    // ---- keys: Delete removes the picked point, M changes its mode, Esc lets go of the point
    if (keys && !d.active && u.selected >= 0 && u.selected < int(n)) {
        if (ImGui::IsKeyPressed(ImGuiKey_Delete, false) || ImGui::IsKeyPressed(ImGuiKey_Backspace, false)) {
            if (n <= kSplineToolMinPoints) {
                notify("A spline keeps at least two points: delete the entity to remove the whole spline.", 1);
            } else {
                const Json np = spline_remove_point(sp->points, std::size_t(u.selected));
                std::string err;
                if (spline_write(id, spline_edit_key(id, "delete"), np, &err)) {
                    ++u.edits;
                    u.selected = std::min(u.selected, int(np.size()) - 1);
                }
            }
            return true;
        }
        if (ImGui::IsKeyPressed(ImGuiKey_M, false)) {
            const SplineMode next = spline_next_mode(curve.points[std::size_t(u.selected)].mode);
            std::string err;
            if (spline_write(id, spline_edit_key(id, "mode"),
                             spline_set_mode(sp->points, curve, std::size_t(u.selected), next, twoD), &err))
                ++u.edits;
            return true;
        }
    }
    if (keys && !d.active && ImGui::IsKeyPressed(ImGuiKey_Escape, false) && u.selected >= 0) u.selected = -1;

    // ---- a press
    bool tookClick = false;
    if (!d.active && hovered && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
        const SplineHit h = u.hover;
        if (h.kind == SplineHitKind::Point || h.kind == SplineHitKind::TangentIn ||
            h.kind == SplineHitKind::TangentOut) {
            tookClick = true;
            const std::size_t pi = std::size_t(h.index);
            u.selected = h.index;
            d = SplineUi::Drag{};
            d.active = true;
            d.kind = h.kind;
            d.point = h.index;
            d.id = id;
            d.key = "spline:" + id + ":" + std::to_string(h.index) + ":" +
                    (h.kind == SplineHitKind::Point ? "point" : "tangent") + ":" + std::to_string(uiFrame_);
            d.start = sp->points;
            d.last = sp->points;
            d.twoD = twoD;
            d.mouseStart = mouse;
            d.startHandles = spline_effective_handles(curve, pi);
            d.redoBefore = redo_;
            d.dirtyBefore = dirty_;
            Vec3 local = curve.points[pi].position;
            if (twoD) local.z = 0.0f;
            if (h.kind == SplineHitKind::TangentIn)
                local += twoD ? Vec3{d.startHandles.in.x, d.startHandles.in.y, 0} : d.startHandles.in;
            if (h.kind == SplineHitKind::TangentOut)
                local += twoD ? Vec3{d.startHandles.out.x, d.startHandles.out.y, 0} : d.startHandles.out;
            d.startWorld = wm.transform_point(local);
            d.planeStart = view.on_plane(mouse, d.startWorld).value_or(d.startWorld);
        } else if (h.kind == SplineHitKind::Curve && io.KeyCtrl) {
            tookClick = true;  // Ctrl+click on the curve: a point there, which keeps the shape
            int idx = -1;
            const Json np = spline_insert_at(sp->points, curve, h.distance, twoD, &idx);
            if (idx < 0) {
                notify("The spline has the most points it can have (1024).", 1);
            } else {
                std::string err;
                if (spline_write(id, spline_edit_key(id, "insert"), np, &err)) {
                    ++u.edits;
                    u.selected = idx;
                }
            }
        } else if (!h && io.KeyCtrl) {
            tookClick =
                true;  // Ctrl+click elsewhere: a point after the last one, on the plane through it that faces the camera
            Vec3 pivot = w.world_position(e);
            if (n > 0) {
                Vec3 last = curve.points[n - 1].position;
                if (twoD) last.z = 0.0f;
                pivot = wm.transform_point(last);
            }
            const std::optional<Vec3> at = view.on_plane(mouse, pivot);
            if (!at) {
                notify(
                    "The click does not reach the plane the new point lies in: look at the spline from another angle.",
                    1);
            } else if (n >= std::size_t(kSplineMaxPoints)) {
                notify("The spline has the most points it can have (1024).", 1);
            } else {
                const Json np = spline_append_point(sp->points, inv.transform_point(*at), twoD);
                std::string err;
                if (spline_write(id, spline_edit_key(id, "extend"), np, &err)) {
                    ++u.edits;
                    u.selected = int(np.size()) - 1;
                }
            }
        }
    }

    // ---- a drag in progress
    if (d.active && !tookClick) {
        if (lastEditKey_ == d.key) lastEditTime_ = time_;  // one drag, one undo step, however long the mouse rests
        if (!io.MouseDown[0]) {
            spline_end_drag(false);
        } else if (ImGui::IsKeyPressed(ImGuiKey_Escape, false)) {
            spline_end_drag(true);
        } else {
            Vec3 axisDir{};
            for (int a = 0; a < (twoD ? 2 : 3); ++a) {
                const ImGuiKey k = a == 0 ? ImGuiKey_X : a == 1 ? ImGuiKey_Y : ImGuiKey_Z;
                if (!ImGui::IsKeyDown(k)) continue;
                const Vec3 dir = wm.transform_dir(unit_axis(a));
                if (length(dir) > 1e-6f) axisDir = normalize(dir);
            }
            const Vec3 hitNow = view.on_plane(mouse, d.startWorld).value_or(d.planeStart);
            const Vec3 world =
                spline_drag_world(project, d.startWorld, d.planeStart, hitNow, axisDir, d.mouseStart, mouse, twoD);
            Vec3 local = inv.transform_point(world);
            if (twoD) local.z = 0.0f;
            if (io.KeyCtrl) {
                const Vec3 start = inv.transform_point(d.startWorld);
                local = snap_move(twoD ? Vec3{start.x, start.y, 0.0f} : start, local, twoD ? 1.0f : 0.25f);
            }
            const std::size_t pi = std::size_t(d.point);
            Json np;
            if (d.kind == SplineHitKind::Point) {
                np = spline_set_position(d.start, pi, local, twoD);
            } else {
                const SplinePoint& p = curve.points[pi];
                Vec3 base = p.position;
                if (twoD) base.z = 0.0f;
                np = spline_set_tangent(d.start, d.startHandles, pi, d.kind == SplineHitKind::TangentOut, local - base,
                                        io.KeyAlt, twoD);
            }
            if (np != d.last) {
                std::string err;
                if (spline_write(d.id, d.key, np, &err)) {
                    d.last = np;
                    d.wrote = true;
                } else {
                    d.active = false;
                }
            }
        }
    }
    return tookClick;
}

void Editor::spline_tool_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size) {
    SplineUi& u = spline_;
    u.drawn = 0;
    if (!engine_ || r.target_width() <= 0 || !showOverlay_ || play_ == PlayState::Playing) return;
    World& w = world();
    const Entity primary = selected();
    std::unordered_set<std::string> chosen;
    for (const std::string& id : selection_peek().ids()) chosen.insert(id);
    const bool tool = spline_tool_active();
    ImGuiIO& io = ImGui::GetIO();

    std::vector<Entity> order;  // the selected ones last: on top
    std::vector<Entity> rest;
    w.each<Spline>([&](Entity e, Spline&) {
        if (!w.active_in_hierarchy(e) || w.info(e).streamedProxy) return;
        (chosen.count(w.id_of(e)) ? order : rest).push_back(e);
    });
    if (rest.size() + order.size() > std::size_t(kMaxDrawn))
        rest.resize(std::size_t(std::max(0, kMaxDrawn - int(order.size()))));
    order.insert(order.begin(), rest.begin(), rest.end());

    for (Entity e : order) {
        const Spline* sp = w.get<Spline>(e);
        if (!sp) continue;
        const bool isPrimary = e == primary;
        const bool isChosen = isPrimary || chosen.count(w.id_of(e)) != 0;
        const bool twoD = sp->space == SplineSpace::Space2D;
        const View view = make_view(r, imgMin, size, !twoD && !view_is_flat(), view_is_perspective());
        SplineUi::Cached* c = spline_cached(e);
        const Mat4 wm = w.world_matrix(e);
        const ProjectFn project = [&view](Vec3 p) { return view.project(p); };
        const std::function<Vec3(Vec3)> toWorld = [&wm](Vec3 p) { return wm.transform_point(p); };
        const std::function<bool(Vec3)> visible = [&view](Vec3 p) { return view.visible(p); };
        const bool handles = tool && isPrimary;
        if (handles) u.select_owner(w.id_of(e));
        const SplineScreen scr =
            spline_screen_layout(c->curve, c->poly, handles ? u.selected : -1, toWorld, project, visible);
        ++u.drawn;
        const std::size_t vn = scr.curve.size();
        if (vn == 0) continue;
        const ImU32 col = isPrimary  ? IM_COL32(255, 205, 60, 255)
                          : isChosen ? IM_COL32(255, 135, 40, 235)
                                     : IM_COL32(120, 190, 235, 150);
        const float thick = isChosen ? 2.0f : 1.5f;
        const std::size_t pieces = (scr.closed && vn > 1) ? vn : vn - 1;

        // the curve, in runs of visible vertices (one polyline each)
        auto draw_runs = [&](const std::vector<Vec2>& pts, const std::vector<char>& ok, ImU32 colour, float th) {
            std::vector<ImVec2> run;
            auto flush = [&] {
                if (run.size() >= 2) dl->AddPolyline(run.data(), int(run.size()), colour, 0, th);
                run.clear();
            };
            for (std::size_t i = 0; i <= pieces; ++i) {
                const std::size_t k = i % vn;
                if (!ok[k]) {
                    flush();
                    continue;
                }
                run.push_back(im(pts[k]));
            }
            flush();
        };
        if (isChosen) draw_runs(scr.curve, scr.curveOk, IM_COL32(0, 0, 0, 120), thick + 2.0f);
        draw_runs(scr.curve, scr.curveOk, col, thick);

        if (isChosen) {
            // the width: two side lines (the curve's right and left by half the width, the frame's right in 3D, the clockwise normal in 2D)
            const SplinePolyline& poly = c->poly;
            std::vector<Vec2> sideA(vn), sideB(vn);
            std::vector<char> okA(vn), okB(vn);
            for (std::size_t i = 0; i < vn; ++i) {
                const Vec3 half = poly.right[i] * (poly.width[i] * 0.5f);
                const Vec3 wa = wm.transform_point(poly.pos[i] + half), wb = wm.transform_point(poly.pos[i] - half);
                sideA[i] = view.project(wa);
                sideB[i] = view.project(wb);
                okA[i] = view.visible(wa) ? 1 : 0;
                okB[i] = view.visible(wb) ? 1 : 0;
            }
            const ImU32 side = (col & 0x00FFFFFFu) | 0x78000000u;
            draw_runs(sideA, okA, side, 1.0f);
            draw_runs(sideB, okB, side, 1.0f);
            // the direction: a small arrowhead in the middle of each span (at most 24)
            const std::size_t spans = std::max<std::size_t>(c->curve.spans.size(), 1);
            const std::size_t count = std::min<std::size_t>(spans, 24);
            for (std::size_t k = 0; k < count; ++k) {
                const std::size_t a =
                    std::min(pieces ? std::size_t((double(k) + 0.5) / double(count) * double(pieces)) : 0,
                             pieces ? pieces - 1 : 0);
                const std::size_t b = (a + 1) % vn;
                if (a == b || !scr.curveOk[a] || !scr.curveOk[b]) continue;
                const Vec2 dir = scr.curve[b] - scr.curve[a];
                if (length(dir) < 1e-3f) continue;
                const Vec2 f = normalize(dir), nrm{-f.y, f.x};
                const Vec2 mid = (scr.curve[a] + scr.curve[b]) * 0.5f;
                dl->AddTriangleFilled(im(mid + f * 6.0f), im(mid - f * 4.0f + nrm * 4.5f),
                                      im(mid - f * 4.0f - nrm * 4.5f), col);
            }
            // the start (green); the end (red) of an open curve; the seam of a closed one (a magenta tick across the curve)
            if (scr.curveOk[0]) {
                if (scr.closed && vn > 1 && scr.curveOk[1]) {
                    const Vec2 f = normalize(scr.curve[1] - scr.curve[0]);
                    const Vec2 nrm{-f.y, f.x};
                    dl->AddLine(im(scr.curve[0] - nrm * 8.0f), im(scr.curve[0] + nrm * 8.0f),
                                IM_COL32(255, 90, 210, 255), 2.5f);
                } else {
                    dl->AddCircleFilled(im(scr.curve[0]), 3.5f, IM_COL32(90, 230, 120, 255));
                }
            }
            if (!scr.closed && vn > 1 && scr.curveOk[vn - 1])
                dl->AddCircleFilled(im(scr.curve[vn - 1]), 3.5f, IM_COL32(255, 90, 80, 255));
        }

        if (!handles) continue;
        // the tangent handles, then the points (selected last)
        const SplineHit hot = u.drag.active ? SplineHit{u.drag.kind, u.drag.point, 0, 0, 0} : u.hover;
        for (const SplineScreen::Tangent& t : scr.tangents) {
            if (!t.ok || !scr.pointOk[std::size_t(t.point)]) continue;
            const bool lit =
                hot.index == t.point && hot.kind == (t.out ? SplineHitKind::TangentOut : SplineHitKind::TangentIn);
            dl->AddLine(im(scr.points[std::size_t(t.point)]), im(t.at), IM_COL32(200, 200, 200, 170), 1.0f);
            const ImU32 fill = lit     ? IM_COL32(255, 255, 255, 255)
                               : t.out ? IM_COL32(255, 160, 90, 255)
                                       : IM_COL32(110, 190, 255, 255);
            dl->AddCircleFilled(im(t.at), lit ? 5.5f : 4.5f, fill);
            dl->AddCircle(im(t.at), lit ? 5.5f : 4.5f, IM_COL32(0, 0, 0, 220), 0, 1.5f);
        }
        for (int pass = 0; pass < 2; ++pass) {
            for (std::size_t i = 0; i < scr.points.size(); ++i) {
                const bool sel = int(i) == u.selected;
                if (sel != (pass == 1) || !scr.pointOk[i]) continue;
                const bool lit = hot.index == int(i) && hot.kind == SplineHitKind::Point;
                const ImU32 fill = sel   ? IM_COL32(255, 205, 60, 255)
                                   : lit ? IM_COL32(255, 255, 255, 255)
                                         : IM_COL32(225, 232, 240, 255);
                marker(dl, c->curve.points[i].mode, scr.points[i],
                       sel   ? 6.5f
                       : lit ? 6.0f
                             : 5.0f,
                       fill, IM_COL32(0, 0, 0, 230));
            }
        }
        // Ctrl over the curve: a plus where the new point would go
        if (io.KeyCtrl && !u.drag.active && u.hover.kind == SplineHitKind::Curve) {
            const std::size_t a = std::size_t(u.hover.index), b = (a + 1) % vn;
            const Vec2 at = scr.curve[a] + (scr.curve[b] - scr.curve[a]) * u.hover.t;
            dl->AddLine(ImVec2(at.x - 7, at.y), ImVec2(at.x + 7, at.y), IM_COL32(90, 230, 120, 255), 2.5f);
            dl->AddLine(ImVec2(at.x, at.y - 7), ImVec2(at.x, at.y + 7), IM_COL32(90, 230, 120, 255), 2.5f);
        }
    }
}

// The spline entity whose curve passes within a few pixels of `design` (design pixels), nearest first; `depth` gets the distance along
// the ray (3D) of the hit, so a mesh in front of the curve keeps the click.
Entity Editor::spline_pick(Renderer& r, Vec2 design, bool threeD, float* depth) {
    World& w = world();
    const float tol = kHitPx * float(r.target_width()) / std::max(vpImageSize_.x, 1.0f);
    const CameraMask mask = CameraMask::of(w, r.view_camera_at(design));
    Vec3 o{}, dir{0, 0, -1};
    if (threeD) r.view_screen_ray(design, o, dir);
    Entity best = kNullEntity;
    float bestPx = tol + 1.0f;
    int budget = 256;
    w.each<Spline>([&](Entity e, Spline& sp) {
        if (budget <= 0 || !w.active_in_hierarchy(e) || !mask.draws(w, e) || w.info(e).streamedProxy) return;
        --budget;
        const SplineUi::Cached* c = spline_cached(e);
        if (!c || c->poly.pos.empty()) return;
        const Mat4 wm = w.world_matrix(e);
        std::vector<Vec2> pts(c->poly.pos.size());
        std::vector<char> ok(pts.size());
        std::vector<Vec3> world(pts.size());
        for (std::size_t i = 0; i < pts.size(); ++i) {
            world[i] = wm.transform_point(c->poly.pos[i]);
            ok[i] = (!threeD || r.view_in_front(world[i])) ? 1 : 0;
            pts[i] = r.view_world_to_screen(world[i]);
        }
        const SplineHit h = spline_curve_hit(pts, ok, c->poly.distance, c->poly.closed, c->poly.length, design, tol);
        if (!h || h.distancePx >= bestPx) return;
        bestPx = h.distancePx;
        best = e;
        if (depth) {
            const std::size_t a = std::size_t(h.index), b = (a + 1) % pts.size();
            const Vec3 p = world[a] + (world[b] - world[a]) * h.t;
            *depth = threeD ? dot(p - o, dir) / std::max(dot(dir, dir), 1e-12f) : 0.0f;
        }
    });
    return best;
}

// ------------------------------------------------------------------------------------------------------------- panel --
void Editor::draw_spline_tool_panel() {
    if (ImGuiWindow* insp = ImGui::FindWindowByName("Inspector"); insp && insp->DockId != 0)
        ImGui::SetNextWindowDockID(insp->DockId, ImGuiCond_FirstUseEver);
    ImGui::SetNextWindowSize(ImVec2(340, 520), ImGuiCond_FirstUseEver);
    if (!ImGui::Begin("Spline tool", &showSplineTool_)) {
        ImGui::End();
        return;
    }
    if (play_ != PlayState::Edit) {
        ImGui::TextDisabled("Stop the game to edit the spline: the tool changes the scene.");
        ImGui::End();
        return;
    }
    World& w = world();
    SplineUi& u = spline_;
    const Entity e = selected();
    const Spline* sp = e.is_null() ? nullptr : w.get<Spline>(e);
    if (!sp) {
        ImGui::TextWrapped("Select an entity with a Spline component (add one with scene.add_component, or in the "
                           "Inspector). The tool edits "
                           "its points in the viewport; the curve of every spline is drawn there in Edit mode.");
        ImGui::End();
        return;
    }
    const std::string id = w.id_of(e);
    u.select_owner(id);
    const bool twoD = sp->space == SplineSpace::Space2D;
    const SplineUi::Cached* c = spline_cached(e);
    ImGui::Text("Spline: %s", w.info(e).name.c_str());
    ImGui::Checkbox("Edit points in the viewport (P)", &u.editing);
    at_track("spline:editing");
    ImGui::SetItemTooltip(
        "On: the viewport's clicks drag the points and handles of this spline and the transform gizmos are off. "
        "Off (or W / E / R / Q): the gizmos move the whole entity.");
    if (!spline_points_editable(sp->points, sp->width)) {
        ImGui::TextWrapped("%s", spline_not_editable_text().c_str());
        ImGui::End();
        return;
    }
    const std::size_t n = c->curve.pointCount;
    if (u.selected >= int(n)) u.selected = int(n) - 1;
    ImGui::Text("%d points, %.2f m, %s", int(n), c->curve.length, sp->closed ? "closed" : "open");

    bool closed = sp->closed;
    if (ImGui::Checkbox("Closed", &closed)) {
        std::string err;
        if (edit_command(spline_edit_key(id, "closed"), "scene.set_component",
                         field_edit_args(id, "Spline", "closed", Json(closed)), &err)
                .ok)
            ++u.edits;
        else
            notify("Could not change closed: " + err, 2);
    }
    at_track("spline:closed");
    ImGui::SetItemTooltip("The last point joins the first (a loop). Needs at least 3 points to be a loop.");
    ImGui::SameLine();
    int space = twoD ? 1 : 0;
    ImGui::SetNextItemWidth(80);
    if (ImGui::Combo("##splinespace", &space,
                     "3D\0"
                     "2D\0")) {
        std::string err;
        if (edit_command(spline_edit_key(id, "space"), "scene.set_component",
                         field_edit_args(id, "Spline", "space", Json(space == 1 ? "2d" : "3d")), &err)
                .ok)
            ++u.edits;
        else
            notify("Could not change space: " + err, 2);
    }
    at_track("spline:space");
    ImGui::SetItemTooltip(
        "2D: the points live in the XY plane (z ignored), the viewport drags them in x and y. 3D: points drag on the "
        "plane that faces the camera.");

    ImGui::Separator();
    ImGui::TextUnformatted("Points");
    const float rowH = ImGui::GetTextLineHeightWithSpacing();
    if (ImGui::BeginChild("##splinepoints", ImVec2(0, std::min(rowH * 6.5f, rowH * float(n) + 6.0f)),
                          ImGuiChildFlags_Borders)) {
        ImGuiListClipper clip;
        clip.Begin(int(n));
        while (clip.Step())
            for (int i = clip.DisplayStart; i < clip.DisplayEnd; ++i) {
                const SplinePoint& p = c->curve.points[std::size_t(i)];
                const std::string label =
                    std::to_string(i) + "   " +
                    (twoD ? std::format("{:.2f}, {:.2f}", p.position.x, p.position.y)
                          : std::format("{:.2f}, {:.2f}, {:.2f}", p.position.x, p.position.y, p.position.z)) +
                    "   " + mode_label(p.mode);
                if (ImGui::Selectable((label + "##p" + std::to_string(i)).c_str(), u.selected == i)) u.selected = i;
                if (i < 12) at_track("spline:row:" + std::to_string(i));
            }
    }
    ImGui::EndChild();

    if (u.selected < 0 || u.selected >= int(n)) {
        ImGui::TextDisabled("Click a point (here or in the viewport) to edit it.");
    } else {
        const std::size_t pi = std::size_t(u.selected);
        const SplinePoint& p = c->curve.points[pi];
        auto keyed = [&](const char* field) { return "splinepanel:" + id + ":" + field + ":" + std::to_string(pi); };
        // One edit of the selected entry's JSON: the same key within the merge window is one undo step (a dragged field is one).
        auto edit_entry = [&](const char* field, const std::function<void(Json&)>& change) {
            Json np = sp->points;
            if (pi >= np.size() || !np[pi].is_object()) return;
            change(np[pi]);
            std::string err;
            if (spline_write(id, keyed(field), np, &err)) ++u.edits;
        };
        ImGui::Text("Point %d", u.selected);
        float pos[3] = {p.position.x, p.position.y, p.position.z};
        const bool movedPos = twoD ? ImGui::DragFloat2("Position", pos, 0.05f, 0, 0, "%.3f")
                                   : ImGui::DragFloat3("Position", pos, 0.05f, 0, 0, "%.3f");
        at_track("spline:position");
        if (movedPos) {
            const Json np = spline_set_position(sp->points, pi, Vec3{pos[0], pos[1], pos[2]}, twoD);
            std::string err;
            if (spline_write(id, keyed("position"), np, &err)) ++u.edits;
        }
        int mode = int(p.mode);
        if (ImGui::Combo("Mode", &mode, "smooth\0bezier\0corner\0")) {
            std::string err;
            if (spline_write(id, spline_edit_key(id, "mode"),
                             spline_set_mode(sp->points, c->curve, pi, SplineMode(mode), twoD), &err))
                ++u.edits;
        }
        at_track("spline:mode");
        ImGui::SetItemTooltip(
            "smooth: the curve flows through the point by itself. bezier: you set the two handles (drag them in the "
            "viewport). corner: a sharp turn, straight spans between corners. M cycles it.");
        if (p.mode == SplineMode::Bezier) {
            float tin[3] = {p.tangentIn.x, p.tangentIn.y, p.tangentIn.z},
                  tout[3] = {p.tangentOut.x, p.tangentOut.y, p.tangentOut.z};
            const bool a = twoD ? ImGui::DragFloat2("Handle in", tin, 0.05f, 0, 0, "%.3f")
                                : ImGui::DragFloat3("Handle in", tin, 0.05f, 0, 0, "%.3f");
            if (a)
                edit_entry("tangentIn", [&](Json& j) {
                    j["tangentIn"] = twoD ? Json::array({tin[0], tin[1]}) : Json::array({tin[0], tin[1], tin[2]});
                });
            const bool b = twoD ? ImGui::DragFloat2("Handle out", tout, 0.05f, 0, 0, "%.3f")
                                : ImGui::DragFloat3("Handle out", tout, 0.05f, 0, 0, "%.3f");
            if (b)
                edit_entry("tangentOut", [&](Json& j) {
                    j["tangentOut"] = twoD ? Json::array({tout[0], tout[1]}) : Json::array({tout[0], tout[1], tout[2]});
                });
            ImGui::SetItemTooltip(
                "Offsets from the point, in the entity's space: where the curve leaves (out) and arrives (in).");
        }
        if (!twoD) {
            float roll = p.roll;
            if (ImGui::DragFloat("Roll", &roll, 0.5f, -kSplineMaxRoll, kSplineMaxRoll, "%.1f deg"))
                edit_entry("roll", [&](Json& j) {
                    if (std::fabs(roll) < 1e-4f)
                        j.erase("roll");
                    else
                        j["roll"] = std::round(double(roll) * 100.0) / 100.0;
                });
            ImGui::SetItemTooltip(
                "Degrees the frame turns about the curve here (the bank of a road, the lean of a rail).");
        }
        float width = p.width;
        if (ImGui::DragFloat("Width", &width, 0.05f, 0.0f, kSplineMaxWidth, "%.2f m"))
            edit_entry("width", [&](Json& j) { j["width"] = std::round(double(width) * 100.0) / 100.0; });
        at_track("spline:width");
        ImGui::SetItemTooltip(
            "Metres across the curve at this point; a point with no width of its own takes the spline's.");
        const bool canDelete = n > kSplineToolMinPoints;
        if (!canDelete) ImGui::BeginDisabled();
        if (ImGui::Button("Delete point")) {
            std::string err;
            if (spline_write(id, spline_edit_key(id, "delete"), spline_remove_point(sp->points, pi), &err)) {
                ++u.edits;
                u.selected = std::min(u.selected, int(n) - 2);
            }
        }
        at_track("spline:delete", canDelete);
        if (!canDelete) ImGui::EndDisabled();
        ImGui::SetItemTooltip(
            "Remove this point (Delete in the viewport). Undo brings it back. A spline keeps at least two points.");
    }
    if (!u.note.empty()) ImGui::TextWrapped("%s", u.note.c_str());
    ImGui::Separator();
    ImGui::TextWrapped("In the viewport: drag a point or a handle (hold X, Y or Z to move along that axis, Ctrl to "
                       "snap). Dragging a handle makes the "
                       "point bezier: the other handle follows on the same line, Alt moves it alone. Ctrl+click on the "
                       "curve inserts a point, "
                       "Ctrl+click elsewhere adds one at the end. Delete removes the point, M changes its mode, Esc "
                       "lets go, P gives the transform "
                       "gizmos back.");
    ImGui::End();
}

}  // namespace fa::editor
