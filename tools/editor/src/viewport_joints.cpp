// 3D joints in the viewport (docs/EDITOR.md, "3D joints"): the lines of every shown Joint3D and the handles of the
// selected one's. The geometry is joint_gizmo_model.h, the frames are the solver's (Physics::joint_frame3d).
#include <cmath>
#include <cstdio>

#include "editor_internal.h"
#include "fa/physics/physics.h"
#include "fa/render/renderer.h"
#include "gizmo_model.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {
constexpr float kRadiusPx = 60.0f;  // arcs, cones and axes keep this size on screen at any distance
constexpr float kJointHitPx = 7.0f;
constexpr float kNear = 0.05f;  // lines are cut this far in front of the camera

const Color kLine = Color::rgba8(90, 210, 255, 255);
const Color kWarn = Color::rgba8(255, 150, 30, 255);
const Color kNow = Color::rgba8(255, 255, 255, 235);  // the present angle, position or length
const Color kHot = Color::rgba8(255, 235, 120, 255);
const Color kShadow = Color::rgba8(0, 0, 0, 150);

float round4(float v) { return std::round(v * 10000.0f) / 10000.0f; }
Json json_of(Vec3 v) { return Json::array({round4(v.x), round4(v.y), round4(v.z)}); }

// World points on the panel, and lines between them that stop at the camera plane.
struct JointCanvas {
    Renderer* r = nullptr;
    Vec2 imgMin{0, 0}, size{1, 1};
    float tw = 1, th = 1;
    Vec3 eye, forward;

    JointCanvas(Renderer& renderer, Vec2 min, Vec2 sz)
        : r(&renderer), imgMin(min), size(sz), tw(float(renderer.target_width())), th(float(renderer.target_height())) {
        renderer.view_screen_ray(Vec2{tw * 0.5f, th * 0.5f}, eye, forward);
    }
    Vec2 design_of(Vec2 m) const { return {(m.x - imgMin.x) / size.x * tw, (m.y - imgMin.y) / size.y * th}; }
    float depth(Vec3 p) const { return dot(p - eye, forward); }
    Vec2 project(Vec3 p) const {
        const Vec2 d = r->view_world_to_screen(p);
        return {imgMin.x + d.x / tw * size.x, imgMin.y + d.y / th * size.y};
    }
    Vec2 at(Vec3 p) const {
        const Vec2 v = project(p);
        return {v.x, v.y};
    }
    // The world length that shows as `px` panel pixels at `p`; 0 when p is behind the camera.
    float world_size(Vec3 p, float px) const {
        if (depth(p) <= kNear) return 0.0f;
        Vec3 right = cross(forward, Vec3{0, 1, 0});
        right = length(right) > 1e-4f ? normalize(right) : Vec3{1, 0, 0};
        const Vec2 a = project(p), b = project(p + right);
        const float ppu = std::hypot(b.x - a.x, b.y - a.y);
        return ppu > 1e-6f ? px / ppu : 0.0f;
    }
    void line(SceneOverlay& dl, Vec3 a, Vec3 b, Color col, float thick = 1.5f) const {
        const float da = depth(a), db = depth(b);
        if (da <= kNear && db <= kNear) return;
        if (da <= kNear) a = a + (b - a) * ((kNear - da) / (db - da));
        if (db <= kNear) b = b + (a - b) * ((kNear - db) / (da - db));
        dl.line(at(a), at(b), kShadow, thick + 2.0f);
        dl.line(at(a), at(b), col, thick);
    }
    void lines(SceneOverlay& dl, const std::vector<Vec3>& pts, Color col, float thick = 1.5f,
               bool closed = false) const {
        for (std::size_t i = 0; i + 1 < pts.size(); ++i) line(dl, pts[i], pts[i + 1], col, thick);
        if (closed && pts.size() > 2) line(dl, pts.back(), pts.front(), col, thick);
    }
    void sector(SceneOverlay& dl, Vec3 centre, const std::vector<Vec3>& rim, Color col) const {
        const Color fill{col.r, col.g, col.b, 45.0f / 255.0f};
        if (depth(centre) <= kNear) return;
        for (std::size_t i = 0; i + 1 < rim.size(); ++i)
            if (depth(rim[i]) > kNear && depth(rim[i + 1]) > kNear)
                dl.triangle_filled(at(centre), at(rim[i]), at(rim[i + 1]), fill);
    }
};

void draw_joint(SceneOverlay& dl, const JointCanvas& c, const JointFrame& f, float radius) {
    const bool warn = !f.problem.empty();
    const Color col = warn ? kWarn : kLine, now = warn ? kWarn : kNow;
    const Vec3 pivot = f.connectedAnchor;
    c.line(dl, f.anchor, f.connectedAnchor, col);
    // A short stroke across the line at `p`: a stop or a length.
    auto tick = [&](Vec3 p, Vec3 dir, Color colour) {
        Vec3 side = cross(dir, c.forward);
        side = length(side) > 1e-4f ? normalize(side) : Vec3{0, 1, 0};
        c.line(dl, p - side * (radius * 0.18f), p + side * (radius * 0.18f), colour, 2.0f);
    };
    switch (f.type) {
        case JointType3D::Hinge: {
            c.line(dl, pivot - f.referenceAxis * (radius * 1.2f), pivot + f.referenceAxis * (radius * 1.2f), col);
            const auto arc = joint_arc(pivot, f.referenceAxis, f.zero, f.useLimits ? f.lower : 0.0f,
                                       f.useLimits ? f.upper : 360.0f, radius);
            if (f.useLimits) {
                c.sector(dl, pivot, arc, col);
                c.line(dl, pivot, arc.front(), col);
                c.line(dl, pivot, arc.back(), col);
            }
            c.lines(dl, arc, col, f.useLimits ? 2.0f : 1.0f);
            c.line(dl, pivot, joint_arc_point(pivot, f.referenceAxis, f.zero, f.angle, radius), now, 2.0f);
            break;
        }
        case JointType3D::Ball: {
            c.line(dl, f.anchor, f.anchor + f.axis * (radius * 1.3f), now, 2.0f);
            const auto rim = joint_cone_rim(f, radius);
            c.lines(dl, rim, col, 1.5f, true);
            for (std::size_t i = 0; i < rim.size(); i += 8) c.line(dl, pivot, rim[i], col, 1.0f);
            if (f.twistLower > -180.0f || f.twistUpper < 180.0f) {
                const Vec3 zero = joint_twist_zero(f);
                const auto fan = joint_arc(f.anchor, f.axis, zero, f.twistLower, f.twistUpper, radius * 0.6f);
                c.sector(dl, f.anchor, fan, col);
                c.lines(dl, fan, col, 2.0f);
                c.line(dl, f.anchor, fan.front(), col);
                c.line(dl, f.anchor, fan.back(), col);
                c.line(dl, f.anchor, joint_arc_point(f.anchor, f.axis, zero, f.angle, radius * 0.6f), now, 2.0f);
            }
            break;
        }
        case JointType3D::Slider: {
            const auto rail = joint_rail(f, radius * 2.0f);
            c.line(dl, rail[0], rail[1], col, 2.0f);
            if (f.useLimits)
                for (const Vec3& stop : rail) tick(stop, f.referenceAxis, col);
            tick(joint_rail_point(f, f.translation), f.referenceAxis, now);
            break;
        }
        case JointType3D::Distance: {
            const Vec3 dir = joint_distance_point(f, 1.0f) - pivot;
            if (f.useLimits) {
                const Vec3 lo = joint_distance_point(f, f.lower), hi = joint_distance_point(f, f.upper);
                c.line(dl, lo, hi, col, 3.0f);
                tick(lo, dir, col);
                tick(hi, dir, col);
            } else {
                tick(joint_distance_point(f, f.length), dir, col);
            }
            break;
        }
        case JointType3D::SixDof: {
            // Each translation and rotation that is not locked: limited as a stretch or a sector with its ends, free as
            // a thin line or circle; in `now`, where the joint is along it.
            for (int i = 0; i < 6; ++i) {
                const auto line = joint_sixdof_line(f, i, radius);
                if (line.empty()) continue;
                const bool limited = f.motion[static_cast<std::size_t>(i)] == JointMotion3D::Limited;
                const float thick = limited ? 2.0f : 1.0f;
                const int axis = i % 3;
                const Vec3 dir = f.axes[static_cast<std::size_t>(axis)];
                if (i < 3) {
                    c.line(dl, line.front(), line.back(), col, thick);
                    if (limited)
                        for (const Vec3& stop : line) tick(stop, dir, col);
                    tick(f.connectedAnchor + dir * joint_sixdof_position(f, axis), dir, now);
                    continue;
                }
                const Vec3 centre = joint_sixdof_center(f, axis);
                if (limited) {
                    c.sector(dl, centre, line, col);
                    c.line(dl, centre, line.front(), col);
                    c.line(dl, centre, line.back(), col);
                }
                c.lines(dl, line, col, thick);
                if (axis == f.twistAxis)
                    c.line(dl, centre,
                           joint_arc_point(centre, joint_sixdof_about(f, axis), joint_sixdof_zero(f, axis), f.angle,
                                           joint_sixdof_radius(axis, radius)),
                           now, 2.0f);
            }
            // The Z axis as it is now: where it has swung to.
            c.line(dl, f.anchor, f.anchor + f.axis * (radius * 1.3f), now, 2.0f);
            break;
        }
        default: break;  // fixed: the anchors say it all (a new joint type draws its own lines here)
    }
    // This body's anchor is a filled dot, the other end a ring around it.
    if (c.depth(f.connectedAnchor) > kNear) dl.circle(c.at(f.connectedAnchor), 6.0f, col, 2.0f);
    if (c.depth(f.anchor) > kNear) dl.circle_filled(c.at(f.anchor), 3.5f, col);
}
}  // namespace

std::vector<Editor::JointView> Editor::joint_views(Renderer& r, Vec2 imgMin, Vec2 size) {
    std::vector<JointView> out;
    if (!engine_ || r.target_width() <= 0 || r.target_height() <= 0) return out;
    World& w = world();
    const Entity primary = selected();
    std::vector<Entity> shown;
    w.each<Joint3D>([&](Entity e, Joint3D& jt) {
        if (!w.active_in_hierarchy(e)) return;
        const bool picked = selection_peek().contains(w.id_of(e)) ||
                            (w.alive(jt.connected) && selection_peek().contains(w.id_of(jt.connected)));
        if (showJoints_ || picked) shown.push_back(e);
    });
    if (shown.empty()) return out;
    // The problems are as of the last sync: while nothing steps the scene, sync once something changed (an entity, the
    // scene, a step while paused). Not with the mouse down, as the NavMesh overlay (a sync may rebake it).
    const std::array<std::uint64_t, 4> now{w.scene_generation(), w.revision(), w.entity_count(),
                                           engine_->fixed_step_index()};
    if (play_ != PlayState::Playing && !sceneInput_.down[0] && now != jointSynced_) {
        engine_->physics().sync(w);
        jointSynced_ = now;
        ++jointSyncs_;
    }
    const JointCanvas canvas(r, imgMin, size);
    for (Entity e : shown) {
        const auto frame = engine_->physics().joint_frame3d(w, e);
        const Joint3D* jt = w.get<Joint3D>(e);
        if (!frame || !jt) continue;
        JointView v;
        v.id = w.id_of(e);
        v.frame = *frame;
        v.radius = canvas.world_size(frame->connectedAnchor, kRadiusPx);
        if (v.radius <= 0.0f) continue;  // behind the camera
        v.handles = !primary.is_null() && (e == primary || jt->connected == primary);
        v.ownConnected = jt->type == JointType3D::Distance || !jt->autoAnchor;
        v.ownSwing2 = jt->swingLimit2 > 0.0f;
        out.push_back(std::move(v));
    }
    return out;
}

void Editor::joint_end_drag(bool cancel) {
    JointDrag& d = jointDrag_;
    if (!d.active) return;
    d.active = false;
    if (!cancel || !d.wrote || !engine_) return;
    if (d.recorded) {  // record mode: the drag wrote clip keys, not the Joint3D. Take them back out, as the gizmo does
        if (lastEditKey_ == d.key) anim_cancel_step();  // (a write that changed no key pushed no step to take back)
        redo_ = std::move(d.redoBefore);
        return;
    }
    // Esc: put the start values back and leave nothing behind, neither an undo step nor a dirty scene.
    if (lastEditKey_ == d.key) lastEditTime_ = time_;
    std::string err;
    edit_command(d.key, "scene.set_component",
                 Json::object({{"id", d.id}, {"component", "Joint3D"}, {"fields", d.startFields}}), &err);
    if (play_ == PlayState::Edit && !undo_.empty()) {
        undo_.pop_back();
        redo_ = std::move(d.redoBefore);
        dirty_ = d.dirtyBefore;
        lastEditKey_.clear();
    }
}

bool Editor::joints_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered) {
    JointDrag& d = jointDrag_;
    World& w = world();
    const Vec2 mouse{sceneInput_.mouse.x, sceneInput_.mouse.y};
    jointHover_.clear();
    jointViews_ = joint_views(r, imgMin, size);
    jointViewsFrame_ = uiFrame_;
    jointViewsRevision_ = w.revision();
    const std::vector<JointView>& views = jointViews_;
    if (d.active) {
        const Entity e = w.find_by_id(d.id);
        if (e.is_null() || !w.alive(e) || !w.has<Joint3D>(e) || d.primary != selection_.primary() ||
            r.target_width() <= 0) {
            joint_end_drag(false);
            return false;
        }
    }
    if (r.target_width() <= 0) return false;
    const JointCanvas canvas(r, imgMin, size);
    const std::function<Vec2(Vec3)> project = [&canvas](Vec3 p) { return canvas.project(p); };

    bool tookClick = false;
    if (!d.active && hovered && !gizmoDrag_.active) {
        const JointView* view = nullptr;
        JointHandlePoint hit;
        float best = kJointHitPx;
        for (const JointView& v : views) {
            if (!v.handles) continue;
            for (const JointHandlePoint& h : joint_handles(v.frame, v.radius, v.ownConnected, v.ownSwing2)) {
                if (canvas.depth(h.world) <= kNear) continue;
                const Vec2 p = canvas.project(h.world);
                const float dist = std::hypot(p.x - mouse.x, p.y - mouse.y);
                if (dist > best) continue;
                // An anchor often sits at the body's origin, on the centre square of Move and Scale: that click stays the
                // gizmo's, or the body could not be moved from there (Select has no gizmo). gizmoShapes_: last frame's.
                if (h.handle == JointHandle::Anchor || h.handle == JointHandle::ConnectedAnchor) {
                    const GizmoKind under = gizmo_hit(gizmoShapes_, p, 0.0f).kind;
                    if (under == GizmoKind::MovePlane || under == GizmoKind::ScaleAll) continue;
                }
                best = dist;
                view = &v;
                hit = h;
            }
        }
        if (view) {
            jointHover_ = view->id + ":" + joint_handle_name(hit.handle);
            const toolui::Text what =
                hit.handle == JointHandle::Anchor ? toolui::Text("editor.viewport.say.jointAnchor"_k)
                : hit.handle == JointHandle::ConnectedAnchor
                    ? toolui::Text("editor.viewport.say.jointConnectedAnchor"_k)
                : hit.handle == JointHandle::Lower ? toolui::Text("editor.viewport.say.jointLower"_k)
                : hit.handle == JointHandle::Upper ? toolui::Text("editor.viewport.say.jointUpper"_k)
                                                   : toolui::Text("editor.viewport.say.jointCone"_k);
            sceneTipSays_ = menu_words().resolve(
                toolui::Text("editor.viewport.say.dragJoint"_k, Json{{"what", what}, {"id", view->id}}));
            if (!view->frame.problem.empty()) sceneTipSays_ += "\n" + view->frame.problem;
        }
        if (view && sceneInput_.clicked[0]) {
            const Entity e = w.find_by_id(view->id);
            const Joint3D* jt = w.get<Joint3D>(e);
            if (!jt) return false;
            tookClick = true;
            d = JointDrag{};
            d.active = true;
            d.handle = hit.handle;
            d.id = view->id;
            d.primary = selection_.primary();
            d.key = "joint:" + d.id + ":" + joint_handle_name(hit.handle) + ":" + std::to_string(uiFrame_);
            d.mouseStart = mouse;
            d.frame = view->frame;
            d.radius = view->radius;
            d.start = *jt;
            d.redoBefore = redo_;
            d.dirtyBefore = dirty_;
            // What the drag may change, as it was: unrounded, so Esc puts back exactly that (the drag's writes are rounded).
            d.startFields = Json::object();
            auto exact = [](Vec3 value) { return Json::array({value.x, value.y, value.z}); };
            switch (d.handle) {
                case JointHandle::Anchor:
                    d.field = "anchor";
                    d.startFields[d.field] = exact(jt->anchor);
                    break;
                case JointHandle::ConnectedAnchor:
                    d.field = "connectedAnchor";
                    d.startFields[d.field] = exact(jt->connectedAnchor);
                    break;
                case JointHandle::Lower:
                case JointHandle::Upper:
                    d.field = d.handle == JointHandle::Lower ? "lowerLimit" : "upperLimit";
                    d.startFields["lowerLimit"] = jt->lowerLimit;
                    d.startFields["upperLimit"] = jt->upperLimit;
                    break;
                case JointHandle::Swing1:
                    d.field = "swingLimit";
                    d.startFields[d.field] = jt->swingLimit;
                    break;
                case JointHandle::Swing2:
                    d.field = "swingLimit2";
                    d.startFields[d.field] = jt->swingLimit2;
                    break;
            }
            d.lastFields = d.startFields;
            // Where on its circle, or on the camera plane, the handle was picked up.
            const JointFrame& f = d.frame;
            d.world = hit.world;
            if (d.handle == JointHandle::Anchor || d.handle == JointHandle::ConnectedAnchor) {
                Vec3 o, dir;
                r.view_screen_ray(canvas.design_of(mouse), o, dir);
                if (!ray_plane(o, dir, hit.world, canvas.forward, d.planeStart)) d.planeStart = hit.world;
            } else if (f.type == JointType3D::Hinge) {
                const float limit = d.handle == JointHandle::Lower ? f.lower : f.upper;
                d.angleStart = d.angle =
                    joint_nearest_angle(project, f.connectedAnchor, f.referenceAxis, f.zero, d.radius, mouse, limit);
            } else if (f.type == JointType3D::Ball) {
                const bool first = d.handle == JointHandle::Swing1;
                d.angleStart = d.angle =
                    joint_nearest_angle(project, f.connectedAnchor, first ? f.swing1 : f.swing2, f.referenceAxis,
                                        d.radius, mouse, first ? f.swingLimit1 : f.swingLimit2);
            }
        }
    }

    if (d.active) jointHover_ = d.id + ":" + joint_handle_name(d.handle);
    if (d.active && !tookClick) {
        if (lastEditKey_ == d.key) lastEditTime_ = time_;  // one drag, one undo step, however long the mouse rests
        if (sceneInput_.cancelled()) {
            joint_end_drag(true);
        } else if (!sceneInput_.down[0]) {
            joint_end_drag(false);
        } else if (mouse.x != d.mouseStart.x || mouse.y != d.mouseStart.y || d.wrote) {
            const bool snap = sceneInput_.ctrl;
            const JointFrame& f = d.frame;
            Json fields = Json::object();
            if (d.handle == JointHandle::Anchor || d.handle == JointHandle::ConnectedAnchor) {
                const Entity e = w.find_by_id(d.id);
                Vec3 o, dir, now;
                r.view_screen_ray(canvas.design_of(mouse), o, dir);
                if (ray_plane(o, dir, d.world, canvas.forward, now)) {
                    Vec3 to = d.world + (now - d.planeStart);
                    if (snap) to = snap_move(d.world, to, 0.25f);
                    // anchor is in this entity's space; connectedAnchor in the connected one's, or the world's.
                    const bool own = d.handle == JointHandle::Anchor;
                    const Entity of = own ? e : d.start.connected;
                    if (w.alive(of)) to = world_to_local_position(w.world_matrix(of), to);
                    fields[own ? "anchor" : "connectedAnchor"] = json_of(to);
                }
            } else if (d.handle == JointHandle::Swing1 || d.handle == JointHandle::Swing2) {
                const bool first = d.handle == JointHandle::Swing1;
                d.angle = joint_nearest_angle(project, f.connectedAnchor, first ? f.swing1 : f.swing2, f.referenceAxis,
                                              d.radius, mouse, d.angle);
                // swingLimit2 = 0 means "as swingLimit", so a drag keeps it at 1 degree at least.
                fields[first ? "swingLimit" : "swingLimit2"] =
                    round4(joint_dragged_swing(first ? f.swingLimit1 : f.swingLimit2, d.angle - d.angleStart,
                                               snap ? 15.0f : 0.0f, first ? 0.0f : 1.0f));
            } else {
                const bool lower = d.handle == JointHandle::Lower;
                const float start = lower ? f.lower : f.upper;
                float delta = 0.0f;
                if (f.type == JointType3D::Hinge) {
                    d.angle = joint_nearest_angle(project, f.connectedAnchor, f.referenceAxis, f.zero, d.radius, mouse,
                                                  d.angle);
                    delta = d.angle - d.angleStart;
                } else {
                    delta =
                        axis_drag_distance(project, joint_rail_point(f, start), f.referenceAxis, d.mouseStart, mouse);
                }
                const float step = !snap ? 0.0f : f.type == JointType3D::Hinge ? 15.0f : 0.25f;
                const float value =
                    round4(joint_dragged_limit(d.handle, start, delta, lower ? f.upper : f.lower, step));
                fields[lower ? "lowerLimit" : "upperLimit"] = value;
                // Limits given the wrong way round are read swapped: the drag writes them the right way round.
                if (d.start.lowerLimit > d.start.upperLimit)
                    fields[lower ? "upperLimit" : "lowerLimit"] = round4(lower ? f.upper : f.lower);
            }
            bool changes = false;
            for (const auto& [name, value] : fields.items())
                changes = changes || !d.lastFields.contains(name) || d.lastFields[name] != value;
            if (changes) {
                std::string err;
                const CommandResult res =
                    edit_command(d.key, "scene.set_component",
                                 Json::object({{"id", d.id}, {"component", "Joint3D"}, {"fields", fields}}), &err);
                if (!res.ok) {
                    notify(toolui::Text("editor.viewport_joints.say.couldNotChangeTheJoint"_k, Json{{"err", err}}), 2);
                    d.active = false;
                } else {
                    for (const auto& [name, value] : fields.items()) d.lastFields[name] = value;
                    d.wrote = true;
                    d.recorded = lastEditRecorded_;
                }
            }
        }
    }
    return tookClick || d.active || !jointHover_.empty();
}

void Editor::joints_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size) {
    // joints_frame runs only while the viewport's clicks may go to a joint: with a tool on, or the game playing, the lines
    // are drawn without handles. Its views are read again only when something was written since.
    const bool handles = jointViewsFrame_ == uiFrame_;
    if (!handles || jointViewsRevision_ != world().revision()) jointViews_ = joint_views(r, imgMin, size);
    if (jointViews_.empty()) return;
    const JointCanvas canvas(r, imgMin, size);
    for (const JointView& v : jointViews_) {
        draw_joint(dl, canvas, v.frame, v.radius);
        at_track_scene("jointdraw:" + v.id + (v.frame.problem.empty() ? "" : ":problem"),
                       canvas.project(v.frame.anchor), true);
        if (!handles || !v.handles) continue;
        for (const JointHandlePoint& h : joint_handles(v.frame, v.radius, v.ownConnected, v.ownSwing2)) {
            if (canvas.depth(h.world) <= kNear) continue;
            const std::string name = v.id + ":" + joint_handle_name(h.handle);
            const bool hot = name == jointHover_;
            const Vec2 p = canvas.at(h.world);
            if (h.handle != JointHandle::Anchor && h.handle != JointHandle::ConnectedAnchor) {
                dl.circle_filled(p, hot ? 6.5f : 5.0f, hot ? kHot : v.frame.problem.empty() ? kLine : kWarn);
                dl.circle(p, hot ? 6.5f : 5.0f, Color::rgba8(0, 0, 0, 220));
            } else if (hot) {
                dl.circle(p, 8.0f, kHot, 2.0f);
            }
            at_track_scene("joint:" + name, Vec2{p.x, p.y});
        }
    }
    // The value being dragged, beside the mouse.
    const JointDrag& d = jointDrag_;
    if (!d.active || !d.lastFields.contains(d.field)) return;
    const Json& value = d.lastFields[d.field];
    char text[96];
    if (value.is_array() && value.size() == 3)
        std::snprintf(text, sizeof text, "%s (%.2f, %.2f, %.2f)", d.field.c_str(), value[0].get<double>(),
                      value[1].get<double>(), value[2].get<double>());
    else
        std::snprintf(text, sizeof text, "%s %.2f %s", d.field.c_str(), value.get<double>(),
                      d.frame.type == JointType3D::Slider ? "m" : "deg");
    const Vec2 mouse = sceneInput_.mouse, at(mouse.x + 16.0f, mouse.y - 24.0f);
    const Vec2 ts = dl.text_size(text);
    dl.rect_filled(Vec2(at.x - 4, at.y - 2), Vec2(at.x + ts.x + 4, at.y + ts.y + 2), Color::rgba8(0, 0, 0, 190), 3.0f);
    dl.text(at, kNow, text);
}

}  // namespace fa::editor
