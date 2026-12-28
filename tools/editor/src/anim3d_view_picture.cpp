// The picture of the posed model (tools/common's software renderer, on a thread of its own) with what is drawn over it:
// the bones, the rotation gizmo, the arrows that slide the root and the IK handles. The overlay and the mouse work in
// pixels of the rendered picture; a gesture only changes the pose on show, and letting go makes one command.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <format>
#include <functional>

#include "anim3d_view_parts.h"
#include "editor_internal.h"
#include "fa/scene/ik3d.h"
#include "fa/scene/rig3d.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/canvas.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;

namespace {

using anim3d::mark;
using anim3d::wrap_row;
using Drag = Anim3DUi::Drag;

constexpr double kPiHere = 3.14159265358979323846;
constexpr int kRingSteps = 48;
constexpr double kBoneHead = 10.0, kBoneLine = 7.0, kArrowReach = 9.0, kRingReach = 7.0, kHandleReach = 13.0;

struct Scr {  // a point of the picture
    double x = 0.0, y = 0.0;
    bool ok = false;
};

struct HandleHit {
    enum Kind : std::uint8_t { None, Ring, Arrow, Target, Pole, Look } kind = None;
    int axis = 0;
};

// The centre and the radius of the sphere that holds the bind mesh (or, with no mesh, the bones): the view does not
// breathe while the model moves.
void frame_of(const Anim3DRigModel& rig, Vec3& center, double& radius) {
    const MeshData& bind = rig.bind;
    Vec3 lo = bind.bmin, hi = bind.bmax;
    if (bind.positions.size() < 3) {
        bool first = true;
        for (const int n : rig.rig.bones) {
            const Vec3 h = rig.rig.rest_head(n);
            lo = first ? h : min(lo, h);
            hi = first ? h : max(hi, h);
            first = false;
        }
    }
    center = (lo + hi) * 0.5f;
    radius = 0.05;
    if (bind.positions.size() < 3) {
        radius = std::max(0.5, static_cast<double>(length(hi - lo)) * 0.6);
        return;
    }
    for (std::size_t v = 0; v + 2 < bind.positions.size(); v += 3) {
        const double dx = static_cast<double>(bind.positions[v] - center.x);
        const double dy = static_cast<double>(bind.positions[v + 1] - center.y);
        const double dz = static_cast<double>(bind.positions[v + 2] - center.z);
        radius = std::max(radius, std::sqrt(dx * dx + dy * dy + dz * dz));
    }
}

// Everything the overlay draws and the mouse hits, for the pose on show.
struct Gizmo {
    const Anim3DRigModel* rig = nullptr;
    int node = -1;
    bool rotate = true, arrows = false;
    std::vector<Scr> heads, tails;  // of each row of the bone list
    Scr head, target, pole, mid, look;
    bool ik = false, aims = false;
    Anim3DLimb limb;
    std::array<std::vector<Scr>, 3> ring;
    std::array<Scr, 3> tip;
};

int pick_bone_at(const Gizmo& g, double mx, double my) {
    int best = -1;
    double distance = kBoneHead;
    for (std::size_t i = 0; i < g.heads.size(); ++i) {
        if (!g.heads[i].ok) continue;
        const double d = std::hypot(g.heads[i].x - mx, g.heads[i].y - my);
        if (d <= distance) distance = d, best = static_cast<int>(i);
    }
    if (best >= 0) return best;
    distance = kBoneLine;
    for (std::size_t i = 0; i < g.heads.size(); ++i) {
        if (!g.heads[i].ok || !g.tails[i].ok) continue;
        const double d = segment_distance(mx, my, g.heads[i].x, g.heads[i].y, g.tails[i].x, g.tails[i].y);
        if (d <= distance) distance = d, best = static_cast<int>(i);
    }
    return best;
}

HandleHit hit_handle(const Gizmo& g, double mx, double my) {
    HandleHit hit;
    if (g.node < 0) return hit;
    if (g.rotate) {
        if (g.arrows) {
            double best = kArrowReach;
            for (int a = 0; a < 3; ++a) {
                const Scr& tip = g.tip[static_cast<std::size_t>(a)];
                if (!tip.ok || !g.head.ok) continue;
                const double d = std::min(std::hypot(tip.x - mx, tip.y - my),
                                          segment_distance(mx, my, g.head.x, g.head.y, tip.x, tip.y));
                if (d < best) best = d, hit = {HandleHit::Arrow, a};
            }
            if (hit.kind != HandleHit::None) return hit;
        }
        double best = kRingReach;
        for (int a = 0; a < 3; ++a) {
            const std::vector<Scr>& points = g.ring[static_cast<std::size_t>(a)];
            for (std::size_t k = 0; k + 1 < points.size(); ++k) {
                if (!points[k].ok || !points[k + 1].ok) continue;
                const double d = segment_distance(mx, my, points[k].x, points[k].y, points[k + 1].x, points[k + 1].y);
                if (d < best) best = d, hit = {HandleHit::Ring, a};
            }
        }
        return hit;
    }
    const auto close = [&](const Scr& s) { return s.ok && std::hypot(s.x - mx, s.y - my) < kHandleReach; };
    if (g.ik && close(g.pole)) return {HandleHit::Pole, 0};
    if (g.ik && close(g.target)) return {HandleHit::Target, 0};
    if (g.aims && close(g.look)) return {HandleHit::Look, 0};
    return hit;
}

// The point of a ring farthest from the other two: a click there picks this ring and no other.
Scr clear_point(const Gizmo& g, int axis) {
    const std::vector<Scr>& points = g.ring[static_cast<std::size_t>(axis)];
    Scr best;
    double farthest = -1.0;
    for (const Scr& p : points) {
        if (!p.ok) continue;
        double d = 1e9;
        for (int b = 0; b < 3; ++b) {
            if (b == axis) continue;
            const std::vector<Scr>& other = g.ring[static_cast<std::size_t>(b)];
            for (std::size_t j = 0; j + 1 < other.size(); ++j)
                if (other[j].ok && other[j + 1].ok)
                    d = std::min(d, segment_distance(p.x, p.y, other[j].x, other[j].y, other[j + 1].x, other[j + 1].y));
        }
        if (d > farthest) farthest = d, best = p;
    }
    return best;
}

std::uint64_t mixed(std::uint64_t key, std::uint64_t value) {
    return (key ^ (value + 0x9e3779b97f4a7c15ULL + (key << 6) + (key >> 2))) * 0x100000001b3ULL;
}

std::uint64_t mixed(std::uint64_t key, double value, double grain) {
    return mixed(key, static_cast<std::uint64_t>(std::llround(std::clamp(value * grain, -1e15, 1e15))));
}

ModelViewOptions view_options(const Anim3DUi& u, int width, int height) {
    ModelViewOptions o;
    o.width = width;
    o.height = height;
    o.yawDeg = static_cast<double>(u.yaw);
    o.pitchDeg = static_cast<double>(u.pitch);
    o.orthographic = u.orthographic;
    o.zoom = static_cast<double>(u.zoom);
    o.center = u.frameCenter;
    o.radius = u.frameRadius;
    return o;
}

}  // namespace

const Pose& Anim3DView::shown_pose() {
    Anim3DModel& m = model();
    Anim3DUi& u = ed_.anim3d_;
    pose_ = u.live ? u.livePose : m.pose_at(u.playhead);
    if (!u.springs) {
        springAt_ = -1.0;
        return pose_;
    }
    const Entity owner = ed_.anim3d_spring_entity();
    const SpringBones* component = owner != kNullEntity ? ed_.world().get<SpringBones>(owner) : nullptr;
    m.set_spring_settings(component ? *component : SpringBones{});
    const double seconds = springAt_ < 0.0 ? 0.0 : std::clamp(ed_.time_ - springAt_, 0.0, 0.1);
    springAt_ = ed_.time_;
    pose_ = m.springs_step(u.playhead, seconds, u.live ? &pose_ : nullptr);
    if (!m.springs_settled()) ed_.wake_in(0.0, "anim springs");
    return pose_;
}

void Anim3DView::take_picture() {
    Anim3DModel& m = model();
    Anim3DUi& u = ed_.anim3d_;
    if (render_.ready()) {
        const Picture done = render_.take();
        if (done.generation == generation_) {
            // Without a graphics device there is no texture, and the render still counts as done.
            anim3d::put_texture(u.picture, u.graveyard, done.image, ed_.uiFrame_);
            u.picture.key = done.key;
            ++u.renderCount;
            ed_.wake_in(0.0, "anim picture");
        }
    }
    const std::shared_ptr<const Anim3DRigModel> rig = m.rig_handle();
    if (u.showSheets || !rig || !m.clip() || viewW_ <= 0 || viewH_ <= 0 || render_.running()) return;
    if (u.frameRig != m.rig_path()) {
        frame_of(*rig, u.frameCenter, u.frameRadius);
        u.frameRig = m.rig_path();
    }
    const Pose& pose = shown_pose();
    ModelViewOptions o = view_options(u, viewW_, viewH_);
    const bool moving = u.playing || u.drag != Drag::None;
    o.supersample = moving ? 1 : 2;
    o.background = background_;
    std::uint64_t key = 1469598103934665603ULL;
    key = mixed(key, m.revision());
    key = mixed(key, static_cast<std::uint64_t>(std::hash<std::string>{}(m.path() + "|" + m.rig_path())));
    key = mixed(key, static_cast<std::uint64_t>(key3d_ms(u.playhead)));
    key = mixed(key, u.live ? static_cast<std::uint64_t>(u.liveSerial) + 1 : 0);
    key = mixed(key, u.springs ? static_cast<std::uint64_t>(m.springs_serial()) + 1 : 0);
    for (const Anim3DShapeRow& shape : m.shapes(u.playhead)) key = mixed(key, static_cast<double>(shape.value), 1000.0);
    key = mixed(key, o.yawDeg, 10.0);
    key = mixed(key, o.pitchDeg, 10.0);
    key = mixed(key, o.zoom, 100.0);
    key = mixed(key, static_cast<std::uint64_t>(o.width) * 4096 + static_cast<std::uint64_t>(o.height));
    key = mixed(key, static_cast<std::uint64_t>(o.background.to_rgba8()));
    key =
        mixed(key, static_cast<std::uint64_t>((u.showMesh ? 1 : 0) | (o.orthographic ? 2 : 0) | (o.supersample << 2)));
    if (u.picture.key == ~std::uint64_t{0}) askedKey_ = ~std::uint64_t{0};  // a fresh picture was asked for
    if (key == askedKey_) return;
    askedKey_ = key;
    u.picture.key = 0;
    render_.start("anim3d picture",
                  [rig, pose = pose, o, key, generation = generation_, mesh = u.showMesh](const std::atomic<bool>&) {
                      Picture out;
                      out.key = key;
                      out.generation = generation;
                      MeshData skinned;
                      std::vector<ModelViewItem> items;
                      if (mesh) {
                          skinned = skin_rig_mesh(*rig, pose);
                          ModelViewItem item;
                          item.mesh = &skinned;
                          items.push_back(item);
                      }
                      out.image = render_model_view(items, o);
                      return out;
                  });
}

void Anim3DView::cancel_gesture() {
    Anim3DUi& u = ed_.anim3d_;
    if (u.drag != Drag::None && u.drag != Drag::Orbit) {
        u.live = false;
        ++u.liveSerial;
    }
    u.drag = Drag::None;
}

void Anim3DView::declare_middle(toolui::Ui& ui, float height) {
    toolui::Layout column;
    column.grow = 1.0f;
    column.minWidth = 0.0f;
    column.height = height;
    column.gap = toolui::Space::X4;
    ui.column("middle", column);
    if (ed_.anim3d_.showSheets) {
        cancel_gesture();
        declare_sheets(ui);
    } else {
        declare_view_tools(ui);
        declare_picture(ui);
    }
    ui.close();
}

void Anim3DView::declare_view_tools(toolui::Ui& ui) {
    Anim3DModel& m = model();
    Anim3DUi& u = ed_.anim3d_;
    ui.row("tools", wrap_row());
    const auto tool = [&](const char* key, const char* name, toolui::Text text, toolui::Text tip, Bone3DTool value) {
        toolui::ButtonProps props;
        props.name = std::move(text);
        props.tooltip = std::move(tip);
        props.style = toolui::ButtonStyle::Toggle;
        props.on = u.tool == value;
        const auto pressed = toolui::button(ui, key, props);
        mark(nodes_, ui, name, pressed.node);
        if (pressed.clicked) {
            cancel_gesture();
            u.tool = value;
            ui.invalidate();
        }
    };
    tool("rotate", "a3:tool:rotate", "editor.anim3d.rotate"_k, "editor.anim3d.rotateTip"_k, Bone3DTool::Rotate);
    tool("ik", "a3:tool:ik", "editor.anim3d.ik"_k, "editor.anim3d.ikTip"_k, Bone3DTool::Ik);
    const auto check = [&](const char* key, const char* name, toolui::Text text, toolui::Text tip, bool& value) {
        toolui::CheckboxProps props;
        props.name = std::move(text);
        props.tooltip = std::move(tip);
        props.value = value ? toolui::CheckState::On : toolui::CheckState::Off;
        const auto result = toolui::checkbox(ui, key, props);
        mark(nodes_, ui, name, result.node);
        if (!result.changed) return false;
        value = result.checked;
        ui.invalidate();
        return true;
    };
    check("bones", "a3:showbones", "editor.anim3d.showBones"_k, {}, u.showBones);
    check("mesh", "a3:showmesh", "editor.anim3d.showMesh"_k, {}, u.showMesh);
    if (check("springs", "a3:springs", "editor.anim3d.springs"_k, "editor.anim3d.springsTip"_k, u.springs)) {
        m.springs_reset();
        springAt_ = -1.0;
    }
    check("ortho", "a3:ortho", "editor.anim3d.ortho"_k, {}, u.orthographic);
    toolui::ButtonProps reset;
    reset.name = "editor.anim3d.resetView"_k;
    const auto pressed = toolui::button(ui, "reset", reset);
    mark(nodes_, ui, "a3:resetview", pressed.node);
    if (pressed.clicked) {
        u.yaw = -25.0f;
        u.pitch = 12.0f;
        u.zoom = 1.0f;
        u.frameRig.clear();
        ui.invalidate();
    }
    ui.close();
}

void Anim3DView::declare_picture(toolui::Ui& ui) {
    Anim3DModel& m = model();
    Anim3DUi& u = ed_.anim3d_;
    const std::shared_ptr<const Anim3DRigModel> rig = m.rig_handle();
    const std::shared_ptr<const Anim3DClip> clip = m.clip();
    if (!rig || !clip) {
        cancel_gesture();
        u.camValid = false;
        const toolui::Text why = m.error().empty() ? toolui::Text("editor.anim3d.seeModel"_k) : literal_text(m.error());
        anim3d::note(ui, "norig", why, toolui::ColorRole::Danger);
        anim3d::note(ui, "needbaked", "editor.anim3d.needBaked"_k, toolui::ColorRole::TextDim);
        return;
    }
    if (u.frameRig != m.rig_path()) {
        frame_of(*rig, u.frameCenter, u.frameRadius);
        u.frameRig = m.rig_path();
    }
    pictureId_ = ui.child_id("view");
    named("a3:view", pictureId_);
    const Rect last = ui.last_rect(pictureId_);
    const float scale = std::max(ui.scale(), 0.01f);
    background_ = ui.theme().color(toolui::ColorRole::Sunken);
    double fit = 1.0, offX = 0.0, offY = 0.0;
    if (last.w > 0.0f && last.h > 0.0f) {
        viewW_ = std::clamp(static_cast<int>(std::lround(last.w / scale)), 64, 1400);
        viewH_ = std::clamp(static_cast<int>(std::lround(last.h / scale)), 64, 1000);
        fit = std::min(static_cast<double>(last.w) / viewW_, static_cast<double>(last.h) / viewH_);
        offX = (static_cast<double>(last.w) - viewW_ * fit) * 0.5;
        offY = (static_cast<double>(last.h) - viewH_ * fit) * 0.5;
    }
    const bool sized = last.w > 0.0f && last.h > 0.0f;
    if (sized) {
        const ModelViewOptions o = view_options(u, viewW_, viewH_);
        u.cam = model_view_camera(o, u.frameCenter, u.frameRadius);
        u.camValid = true;
    }
    const bool canEdit = ed_.play_ == PlayState::Edit;
    const bool rotateTool = u.tool == Bone3DTool::Rotate;
    const Rig3D& r3 = rig->rig;
    const std::vector<Anim3DBoneRow> rows = m.rows();
    std::vector<int> child(static_cast<std::size_t>(r3.node_count()), -1);
    for (const int c : r3.bones) {
        const int parent = r3.node(c).parent;
        if (parent >= 0 && child[static_cast<std::size_t>(parent)] < 0) child[static_cast<std::size_t>(parent)] = c;
    }

    const double ringR = std::max(0.08, 0.16 * u.frameRadius), arrowLen = 0.32 * u.frameRadius;
    Gizmo g;
    const auto project = [&](const Vec3& p) {
        Scr s;
        double depth = 0.0;
        s.ok = u.camValid && u.cam.project(p, s.x, s.y, depth);
        return s;
    };
    // The handles of the pose on show. Built again when the mouse has changed it.
    const auto build = [&] {
        g = Gizmo{};
        g.rig = rig.get();
        g.rotate = rotateTool;
        g.node = canEdit ? m.node_of(u.bone) : -1;
        const Pose& pose = shown_pose();
        const PoseFrame frame = pose_frame(*rig->skeleton, pose);
        g.heads.resize(rows.size());
        g.tails.resize(rows.size());
        for (std::size_t i = 0; i < rows.size(); ++i) {
            const auto n = static_cast<std::size_t>(rows[i].node);
            const Vec3 head = frame.pos[n];
            g.heads[i] = project(head);
            Vec3 tail;
            if (child[n] >= 0) {
                tail = frame.pos[static_cast<std::size_t>(child[n])];
            } else {
                Vec3 axis = r3.axis[n];
                if (length(axis) < 1e-5f) axis = {0.0f, 1.0f, 0.0f};
                tail = head + frame.rot[n].rotate(axis) * (r3.length[n] > 0.0f ? r3.length[n] : 0.1f);
            }
            g.tails[i] = project(tail);
        }
        if (g.node < 0) return;
        const Vec3 head = frame.pos[static_cast<std::size_t>(g.node)];
        g.head = project(head);
        if (rotateTool) {
            for (int a = 0; a < 3; ++a) {
                const Vec3 axis = gizmo_axis_world(*rig, pose, g.node, a);
                std::vector<Scr>& ring = g.ring[static_cast<std::size_t>(a)];
                ring.reserve(kRingSteps + 1);
                for (int k = 0; k <= kRingSteps; ++k)
                    ring.push_back(project(ring_point(head, axis, ringR, 2.0 * kPiHere * k / kRingSteps)));
                g.tip[static_cast<std::size_t>(a)] = project(head + axis * static_cast<float>(arrowLen));
            }
            g.arrows = !r3.is_bone(r3.node(g.node).parent) || m.track_index(u.bone, 1) >= 0;
            return;
        }
        g.limb = limb_of(*rig, g.node);
        if (g.limb.valid()) {
            if (u.ikPoleBone != u.bone || key3d_ms(u.ikPoleTime) != key3d_ms(u.playhead)) {
                u.ikPole = default_pole(*rig, pose, g.limb);
                u.ikPoleBone = u.bone;
                u.ikPoleTime = u.playhead;
            }
            g.ik = true;
            g.target = project(u.drag == Drag::IkTarget ? u.dragPoint : head);
            g.pole = project(u.drag == Drag::IkPole ? u.dragPoint : u.ikPole);
            g.mid = project(frame.pos[static_cast<std::size_t>(g.limb.mid)]);
        } else if (aims_like_a_head(*rig, g.node)) {
            if (u.lookBone != u.bone || key3d_ms(u.lookTime) != key3d_ms(u.playhead)) {
                u.lookPoint = head + Vec3{0.0f, 0.0f, 1.0f} * static_cast<float>(0.5 * u.frameRadius);
                u.lookBone = u.bone;
                u.lookTime = u.playhead;
            }
            g.aims = true;
            g.look = project(u.drag == Drag::LookTarget ? u.dragPoint : u.lookPoint);
        }
    };
    build();

    // ---- the mouse and the keyboard
    const toolui::Response r = ui.response(pictureId_);
    const auto in_picture = [&](Vec2 logical) {
        return Vec2{static_cast<float>((logical.x * scale - offX) / fit),
                    static_cast<float>((logical.y * scale - offY) / fit)};
    };
    const auto wrap_yaw = [&] {
        if (u.yaw > 180.0f) u.yaw -= 360.0f;
        if (u.yaw < -180.0f) u.yaw += 360.0f;
    };
    bool changed = false;
    if (r.wheel.y != 0.0f || r.pinch != 1.0f) {
        const float notches = r.preciseWheel ? r.wheel.y / 20.0f : r.wheel.y;
        u.zoom =
            std::clamp(u.zoom * std::pow(1.1f, -std::clamp(notches, -20.0f, 20.0f)) * std::clamp(r.pinch, 0.25f, 4.0f),
                       0.2f, 8.0f);
        changed = true;
    }
    bool escaped = r.dragCancelled;
    for (const toolui::FieldInput& input : r.input) {
        if (input.kind == toolui::FieldInput::Kind::Key && input.key == toolui::UiKey::Escape) escaped = true;
        if (input.kind != toolui::FieldInput::Kind::Press || !canEdit || !sized || u.drag != Drag::None) continue;
        const Vec2 at = in_picture(input.at);
        const double mx = at.x, my = at.y;
        const HandleHit hit = input.secondary ? HandleHit{} : hit_handle(g, mx, my);
        pointer_ = input.at;
        u.pressX = input.at.x;
        u.pressY = input.at.y;
        u.dragButton = input.secondary ? 1 : 0;
        u.dragMoved = false;
        u.playing = false;
        playedAt_ = -1.0;
        changed = true;
        if (hit.kind == HandleHit::None) {
            u.drag = Drag::Orbit;
            continue;
        }
        u.playhead = ed_.anim3d_snap(u.playhead);  // the result is keyed on the grid: show the pose there
        u.dragTime = u.playhead;
        u.dragBase = m.pose_at(u.playhead);
        const Vec3 head = bone_head(*rig, u.dragBase, g.node);
        u.dragAxis = hit.axis;
        if (hit.kind == HandleHit::Ring) {
            u.drag = Drag::Ring;
            double a = 0.0;
            if (!ring_angle(u.cam, mx, my, head, gizmo_axis_world(*rig, u.dragBase, g.node, hit.axis), a)) a = 0.0;
            u.dragAngle = a;
            u.dragTotal = 0.0;
        } else if (hit.kind == HandleHit::Arrow) {
            u.drag = Drag::Arrow;
            double s = 0.0;
            if (!line_param(u.cam, mx, my, head, gizmo_axis_world(*rig, u.dragBase, g.node, hit.axis), s)) s = 0.0;
            u.dragStartS = s;
            u.dragTotal = 0.0;
        } else {
            if (g.limb.valid() && (u.ikPoleBone != u.bone || key3d_ms(u.ikPoleTime) != key3d_ms(u.playhead))) {
                u.ikPole = default_pole(*rig, u.dragBase, g.limb);
                u.ikPoleBone = u.bone;
                u.ikPoleTime = u.playhead;
            }
            u.dragEnd = head;
            const Vec3 point = hit.kind == HandleHit::Target ? head
                               : hit.kind == HandleHit::Pole ? u.ikPole
                                                             : u.lookPoint;
            u.drag = hit.kind == HandleHit::Target ? Drag::IkTarget
                     : hit.kind == HandleHit::Pole ? Drag::IkPole
                                                   : Drag::LookTarget;
            Vec3 on;
            u.dragOffset = plane_hit(u.cam, mx, my, point, u.cam.forward, on) ? point - on : Vec3{};
            u.dragPoint = point;
            u.liveSolver = Json();
        }
    }
    if (u.drag != Drag::None && (!canEdit || (escaped && u.drag != Drag::Orbit))) {
        cancel_gesture();
        changed = true;
    }
    if (u.drag != Drag::None) {
        const Vec2 now = r.pointer;
        const bool held = r.pressed || r.dragging;
        const bool moved = (held || r.dragEnded) && (now.x != pointer_.x || now.y != pointer_.y);
        if (moved) {
            const Vec2 at = in_picture(now);
            const double mx = at.x, my = at.y;
            const int node = m.node_of(u.bone);
            changed = true;
            if (u.drag == Drag::Orbit) {
                if (std::hypot(now.x - u.pressX, now.y - u.pressY) > 4.0f) u.dragMoved = true;
                u.yaw -= (now.x - pointer_.x) * 0.5f;
                u.pitch = std::clamp(u.pitch + (now.y - pointer_.y) * 0.5f, -89.0f, 89.0f);
                wrap_yaw();
            } else if (node < 0) {
                cancel_gesture();
            } else if (u.drag == Drag::Ring) {
                const Vec3 head = bone_head(*rig, u.dragBase, node);
                double a = 0.0;
                if (ring_angle(u.cam, mx, my, head, gizmo_axis_world(*rig, u.dragBase, node, u.dragAxis), a)) {
                    u.dragTotal += angle_delta(u.dragAngle, a);
                    u.dragAngle = a;
                }
                u.livePose = u.dragBase;
                u.livePose.rotation[static_cast<std::size_t>(node)] =
                    rotated_local(*rig, u.dragBase, node, u.dragAxis, u.dragTotal);
                u.live = true;
                u.dragMoved = std::fabs(u.dragTotal) > 1e-3;
                ++u.liveSerial;
            } else if (u.drag == Drag::Arrow) {
                const Vec3 head = bone_head(*rig, u.dragBase, node);
                const Vec3 axis = gizmo_axis_world(*rig, u.dragBase, node, u.dragAxis);
                double s = 0.0;
                if (line_param(u.cam, mx, my, head, axis, s)) u.dragTotal = s - u.dragStartS;
                const Vec3 delta = axis * static_cast<float>(u.dragTotal);
                const Vec3 local{dot(delta, gizmo_axis_world(*rig, u.dragBase, node, 0)),
                                 dot(delta, gizmo_axis_world(*rig, u.dragBase, node, 1)),
                                 dot(delta, gizmo_axis_world(*rig, u.dragBase, node, 2))};
                u.livePose = u.dragBase;
                u.livePose.translation[static_cast<std::size_t>(node)] =
                    u.dragBase.translation[static_cast<std::size_t>(node)] + local;
                u.live = true;
                u.dragMoved = std::fabs(u.dragTotal) > 1e-4;
                ++u.liveSerial;
            } else {
                Vec3 on;
                if (plane_hit(u.cam, mx, my, u.dragPoint, u.cam.forward, on)) u.dragPoint = on + u.dragOffset;
                const Json solver = u.drag == Drag::IkTarget ? two_bone_solver(*rig, g.limb, u.dragPoint, u.ikPole)
                                    : u.drag == Drag::IkPole ? two_bone_solver(*rig, g.limb, u.dragEnd, u.dragPoint)
                                                             : look_at_solver(*rig, node, u.dragPoint);
                Pose solved = u.dragBase;
                if (ik3d_solve_once(r3, solved, solver, 0.0f).ok()) {
                    u.livePose = solved;
                    u.live = true;
                    u.liveSolver = solver;
                    u.dragMoved = true;
                    ++u.liveSerial;
                }
            }
            pointer_ = now;
        }
    }
    if (u.drag != Drag::None && !r.pressed && !r.dragging) {  // let go
        const Drag kind = u.drag;
        const int node = m.node_of(u.bone);
        u.drag = Drag::None;
        changed = true;
        if (kind == Drag::Orbit) {
            if (!u.dragMoved && u.dragButton == 0) {
                const Vec2 at = in_picture(pointer_);
                const int picked = pick_bone_at(g, at.x, at.y);
                pick_bone(picked >= 0 ? rows[static_cast<std::size_t>(picked)].name : std::string());
                if (picked >= 0) u.status.clear();
            }
        } else if (u.dragMoved && node >= 0) {
            if (kind == Drag::Ring) {
                const Quat delta = pose_delta_rotation(r3, m.keyed(u.livePose), node);
                const Anim3DEdit edit = m.set_key(u.bone, 0, u.dragTime, rotation_key_value(*clip, delta));
                ed_.anim3d_commit(edit);
                if (edit.ok) u.selection = {Key3D{u.bone, 0, key3d_ms(u.dragTime), {}}};
                selection_changed();
            } else if (kind == Drag::Arrow) {
                const auto n = static_cast<std::size_t>(node);
                const Vec3 t = m.keyed(u.livePose).translation[n] - r3.rest.translation[n];
                const Anim3DEdit edit = m.set_key(u.bone, 1, u.dragTime, {t.x, t.y, t.z, 0.0f});
                ed_.anim3d_commit(edit);
                if (edit.ok) u.selection = {Key3D{u.bone, 1, key3d_ms(u.dragTime), {}}};
                selection_changed();
            } else if (u.liveSolver.is_object()) {
                if (kind == Drag::IkPole) u.ikPole = u.dragPoint;
                if (kind == Drag::LookTarget) u.lookPoint = u.dragPoint;
                ed_.anim3d_commit(m.ik_key(u.dragTime, u.liveSolver));
            }
        }
        if (kind != Drag::Orbit) {
            u.live = false;
            ++u.liveSerial;
        }
    }
    if (changed) {
        build();
        ui.invalidate();
    }

    // ---- what is drawn
    int hover = -1;
    if (r.hovered && u.drag == Drag::None && sized) {
        const Vec2 at = in_picture(r.pointer);
        hover = pick_bone_at(g, at.x, at.y);
    }
    HandleHit over;
    if (r.hovered && u.drag == Drag::None && sized) {
        const Vec2 at = in_picture(r.pointer);
        over = hit_handle(g, at.x, at.y);
    }

    toolui::NodeDesc desc;
    desc.kind = "animView";
    desc.role = toolui::Role::Image;
    desc.name = "editor.anim3d.view"_k;
    desc.value = Json{{"yaw", std::lround(u.yaw)}, {"pitch", std::lround(u.pitch)}, {"bone", u.bone}};
    desc.layout.grow = 1.0f;
    desc.layout.minWidth = desc.layout.minHeight = 64.0f;  // never without a size: it would be asked for again for ever
    desc.input.drag = true;
    desc.input.presses = true;
    desc.input.secondary = true;
    desc.input.wheel = true;
    desc.input.motion = true;
    desc.input.hover = true;
    desc.input.focus = true;
    desc.input.escape = u.drag != Drag::None && u.drag != Drag::Orbit;
    desc.input.confirms = desc.input.escape;
    desc.decor.ring = true;
    if (hover >= 0) desc.tooltip = literal_text(rows[static_cast<std::size_t>(hover)].name);

    auto picture = std::make_shared<toolui::Canvas>();
    picture->width = last.w;
    picture->height = last.h;
    u.bonesDrawn = 0;
    u.handlesDrawn = 0;
    if (sized) {
        toolui::CanvasPainter painter(ui, *picture, toolui::CanvasTransform{0.0, 0.0, scale, scale},
                                      Vec2{last.w, last.h}, 1.0f);
        const Rect area{static_cast<float>(offX), static_cast<float>(offY), static_cast<float>(viewW_ * fit),
                        static_cast<float>(viewH_ * fit)};
        if (u.picture.view) {  // rendered over the same background; a box here would be drawn above it
            toolui::CanvasImage image;
            image.rect = area;
            image.view = u.picture.view;
            picture->images.push_back(image);
        } else {
            painter.px_box(area, background_);
        }
        const auto at = [&](const Scr& s) {
            return Vec2{static_cast<float>(offX + s.x * fit), static_cast<float>(offY + s.y * fit)};
        };
        const auto record = [&](std::string name, const Scr& s) {
            const Vec2 p = at(s);
            const float reach = 3.0f * scale;
            marks_.push_back(
                {std::move(name), Rect{last.x + p.x - reach, last.y + p.y - reach, 2 * reach, 2 * reach}, pictureId_});
        };
        const auto color = [&](toolui::ColorRole role, float alpha = 1.0f) { return painter.color(role, alpha); };
        if (u.showBones) {
            const std::vector<std::string> chains = m.chain_names();
            const toolui::Theme& theme = ui.theme();
            for (std::size_t i = 0; i < rows.size(); ++i) {
                if (!g.heads[i].ok) continue;
                const bool picked = rows[i].name == u.bone, hot = static_cast<int>(i) == hover;
                Color ink = picked ? color(toolui::ColorRole::Selected)
                            : hot  ? color(toolui::ColorRole::Text)
                                   : color(toolui::ColorRole::TextDim);
                const std::string chain = m.chain_of(rows[i].node);
                if (!picked && !hot && !chain.empty()) {
                    const auto found = std::find(chains.begin(), chains.end(), chain);
                    ink = theme.syntax[anim3d::kChainInk[static_cast<std::size_t>(found - chains.begin()) % 4]];
                }
                if (g.tails[i].ok) painter.px_line(at(g.heads[i]), at(g.tails[i]), ink, picked ? 3.0f : 2.0f);
                painter.px_dot(at(g.heads[i]), picked ? 5.0f : 3.0f, ink);
                ++u.bonesDrawn;
                record("a3:joint:" + rows[i].name, g.heads[i]);
            }
        }
        const bool dragging = u.drag != Drag::None && u.drag != Drag::Orbit;
        const std::array<toolui::ColorRole, 3> axes{toolui::ColorRole::Danger, toolui::ColorRole::Ok,
                                                    toolui::ColorRole::Focus};
        static constexpr std::array<const char*, 3> kAxis{"x", "y", "z"};
        if (g.node >= 0 && canEdit && rotateTool) {
            for (int a = 0; a < 3; ++a) {
                const auto axis = static_cast<std::size_t>(a);
                const bool hot =
                    (u.drag == Drag::Ring && u.dragAxis == a) || (over.kind == HandleHit::Ring && over.axis == a);
                std::vector<Vec2> line;
                line.reserve(g.ring[axis].size());
                for (const Scr& s : g.ring[axis])
                    if (s.ok) line.push_back(at(s));
                if (line.size() > 1) painter.px_path(line, color(axes[axis]), hot ? 3.0f : 2.0f);
                ++u.handlesDrawn;
                const Scr clear = clear_point(g, a);
                if (clear.ok) record(std::string("a3:ring:") + kAxis[axis], clear);
            }
            if (g.arrows && g.head.ok) {
                for (int a = 0; a < 3; ++a) {
                    const auto axis = static_cast<std::size_t>(a);
                    if (!g.tip[axis].ok) continue;
                    const bool hot =
                        (u.drag == Drag::Arrow && u.dragAxis == a) || (over.kind == HandleHit::Arrow && over.axis == a);
                    painter.px_line(at(g.head), at(g.tip[axis]), color(axes[axis]), hot ? 3.0f : 2.0f);
                    painter.px_dot(at(g.tip[axis]), hot ? 6.0f : 4.5f, color(axes[axis]));
                    ++u.handlesDrawn;
                    record(std::string("a3:arrow:") + kAxis[axis], g.tip[axis]);
                }
            }
        } else if (g.node >= 0 && canEdit) {
            const Color ink = color(toolui::ColorRole::Text), dim = color(toolui::ColorRole::Text, 0.55f);
            if (g.ik) {
                if (g.mid.ok && g.pole.ok) painter.px_line(at(g.mid), at(g.pole), dim, 1.5f);
                if (g.target.ok) {
                    const bool hot = u.drag == Drag::IkTarget || over.kind == HandleHit::Target;
                    const float radius = (hot ? 11.0f : 9.0f) * scale;
                    const Vec2 c = at(g.target);
                    painter.px_border(Rect{c.x - radius, c.y - radius, 2 * radius, 2 * radius}, ink, hot ? 11.0f : 9.0f,
                                      2.5f);
                    painter.px_dot(c, 3.0f, ink);
                    ++u.handlesDrawn;
                    record("a3:ik:target", g.target);
                }
                if (g.pole.ok) {
                    const bool hot = u.drag == Drag::IkPole || over.kind == HandleHit::Pole;
                    const float radius = (hot ? 9.0f : 7.0f) * scale;
                    const Vec2 c = at(g.pole);
                    const std::array<Vec2, 5> diamond{Vec2{c.x, c.y - radius}, Vec2{c.x + radius, c.y},
                                                      Vec2{c.x, c.y + radius}, Vec2{c.x - radius, c.y},
                                                      Vec2{c.x, c.y - radius}};
                    painter.px_path(diamond, ui.theme().syntax[4], 2.5f);
                    painter.px_dot(c, 3.0f, ui.theme().syntax[4]);
                    ++u.handlesDrawn;
                    record("a3:ik:pole", g.pole);
                }
            } else if (g.aims && g.look.ok) {
                const bool hot = u.drag == Drag::LookTarget || over.kind == HandleHit::Look;
                const float radius = (hot ? 12.0f : 10.0f) * scale, past = 3.0f * scale;
                const Vec2 c = at(g.look);
                painter.px_border(Rect{c.x - radius, c.y - radius, 2 * radius, 2 * radius}, ink, hot ? 12.0f : 10.0f,
                                  2.5f);
                painter.px_line(Vec2{c.x - radius - past, c.y}, Vec2{c.x + radius + past, c.y}, ink, 1.5f);
                painter.px_line(Vec2{c.x, c.y - radius - past}, Vec2{c.x, c.y + radius + past}, ink, 1.5f);
                if (g.head.ok) painter.px_line(at(g.head), c, dim, 1.0f);
                ++u.handlesDrawn;
                record("a3:ik:look", g.look);
            }
        }
        toolui::CanvasTextLook words;
        words.maxWidth = std::max(0.0f, last.w / scale - 16.0f);
        const float inset = 8.0f * scale;
        if (dragging) {
            toolui::Text what;
            if (u.drag == Drag::Ring)
                what = {"editor.anim3d.noteRing"_k,
                        Json{{"bone", u.bone},
                             {"value", std::format("{:+.1f}", u.dragTotal * 180.0 / kPiHere)},
                             {"axis", kAxis[static_cast<std::size_t>(std::clamp(u.dragAxis, 0, 2))]}}};
            else if (u.drag == Drag::Arrow)
                what = {"editor.anim3d.noteArrow"_k,
                        Json{{"bone", u.bone},
                             {"value", std::format("{:+.3f}", u.dragTotal)},
                             {"axis", kAxis[static_cast<std::size_t>(std::clamp(u.dragAxis, 0, 2))]}}};
            else
                what = {u.drag == Drag::LookTarget ? "editor.anim3d.noteLook"_k
                        : u.drag == Drag::IkPole   ? "editor.anim3d.notePole"_k
                                                   : "editor.anim3d.noteTarget"_k,
                        Json{{"bone", u.bone}}};
            painter.px_text(Vec2{inset, last.h - inset - 16.0f * scale}, ui.strings().resolve(what), words);
        }
        toolui::Text hint;
        if (canEdit && g.node < 0)
            hint = "editor.anim3d.hintPick"_k;
        else if (canEdit && !rotateTool && !g.ik && !g.aims)
            hint = "editor.anim3d.hintIk"_k;
        if (!hint.empty()) painter.px_text(Vec2{inset, inset}, ui.strings().resolve(hint), words);
    }
    desc.canvas = std::move(picture);
    ui.leaf("view", desc);
    // A picture with no size yet is drawn at the next build.
    if (!sized) ui.invalidate();
}

}  // namespace fa::editor
