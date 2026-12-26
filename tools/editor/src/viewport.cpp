// Viewport panel: shows the engine's game target, the selection outline, picking (a click = point at something for the AI) and the
// transform gizmos (viewport_gizmo.cpp).
#include <algorithm>
#include <cmath>

#include "editor_internal.h"
#include "soft_body_tool_model.h"
#include "fa/scene/bones2d.h"
#include "fa/scene/camera_mask.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/tilemap.h"
#include "ui_backend.h"
#include "xr_gizmo.h"

namespace fa::editor {

// An ImGui texture for a project image (cached; nullptr when the file cannot be loaded). Used for image thumbnails.
const TextureEntry* Editor::texture_for(const std::string& path) {
    // The file's time is looked at twice a second: a tileset the AI or an image tool regenerates shows its new size and pixels,
    // and a picture assigned before its file existed (a `failed` entry) is read once the file appears.
    const double now = ImGui::GetTime();
    TextureEntry& slot =
        textures_[path];  // the node stays where it is: pointers handed out earlier in the frame stay valid
    const bool fresh = slot.checkedAt == 0 && slot.mtime == 0 && !slot.failed && slot.view == 0;
    if (!fresh) {
        if (now - slot.checkedAt < 0.5 && now >= slot.checkedAt) return slot.failed ? nullptr : &slot;
        slot.checkedAt = now;
        if (fs::modified_time(path) == slot.mtime) return slot.failed ? nullptr : &slot;
        // The old picture may already be in this frame's draw list: it is freed two frames later.
        if (slot.view || slot.image) retiredTextures_.push_back({uiFrame_, slot.image, slot.view});
    }
    slot = TextureEntry{};
    slot.mtime = fs::modified_time(path);
    slot.checkedAt = now;
    auto img = load_image(path, import_limits());
    if (!img || img->empty() || img->width > 8192 || img->height > 8192 ||
        !ui::make_texture(img->width, img->height, img->rgba.data(), slot.image, slot.view)) {
        slot.failed = true;
        slot.image = slot.view = 0;
    } else {
        slot.w = img->width;
        slot.h = img->height;
    }
    return slot.failed ? nullptr : &slot;
}

void Editor::free_retired_textures(bool all) {
    std::erase_if(retiredTextures_, [&](const RetiredTexture& r) {
        if (!all && r.frame + 2 > uiFrame_) return false;
        ui::destroy_texture(r.image, r.view);
        return true;
    });
}

Vec2 Editor::image_size_of(const std::string& path) {
    // 32 x 32 is what the renderer shows for a missing or unreadable texture. Re-read when the file changes on disk.
    const std::int64_t mtime = fs::modified_time(path);
    auto it = imageSizes_.find(path);
    if (it != imageSizes_.end() && it->second.mtime == mtime) return it->second.size;
    ImageSizeEntry entry;
    entry.mtime = mtime;
    auto img = load_image(path, import_limits());
    if (img && !img->empty()) entry.size = Vec2{float(img->width), float(img->height)};
    imageSizes_[path] = entry;
    return entry.size;
}

DebugView Editor::viewport_view_shown() {
    const DebugView mine = viewport_view_effective(viewportView_, play_ == PlayState::Edit);
    if (mine != DebugView::None || !engine_ || !engine_->renderer()) return mine;
    return engine_->renderer()->debug_view();  // one an AI set with render.debug_view shows in the viewport too
}

bool Editor::primary_is_ortho() {
    bool ortho = true;
    if (!engine_) return true;
    world().each<Camera>([&](Entity, Camera& c) {
        if (c.primary && c.renderTarget.empty()) ortho = c.projection == Projection::Orthographic;
    });
    return ortho;
}

// What the engine's bounds code cannot know by itself: texture files and the renderer's text layout. With these the
// editor measures exactly what `entity.bounds()` measures in a script.
VisualMeasure Editor::visual_measure() {
    VisualMeasure m;
    m.textureSize = [this](const std::string& path) { return image_size_of(path); };
    m.textSize = [this](const Text& t) {
        Renderer* r = engine_ ? engine_->renderer() : nullptr;
        if (r && r->initialized()) return r->measure_text(t);
        return approx_text_size(t, 1.0f);
    };
    return m;
}

PickBounds Editor::bounds_of(Entity e) { return pick_bounds(world(), e, visual_measure()); }

namespace {
bool ray_box(Vec3 o, Vec3 d, Vec3 lo, Vec3 hi, float& tOut) {
    float t0 = 0, t1 = 1e30f;
    for (int i = 0; i < 3; ++i) {
        const float oi = axis_value(o, i), di = axis_value(d, i), l = axis_value(lo, i), h = axis_value(hi, i);
        if (std::fabs(di) < 1e-8f) {
            if (oi < l || oi > h) return false;
        } else {
            float a = (l - oi) / di, b = (h - oi) / di;
            if (a > b) std::swap(a, b);
            t0 = std::max(t0, a);
            t1 = std::min(t1, b);
            if (t0 > t1) return false;
        }
    }
    tOut = t0;
    return true;
}

// A collider of a SpringBones as wires: three circles around each end and, for a capsule, four lines along it. Segments that
// reach behind the camera are left out.
template <class Project>
void draw_wire_collider(ImDrawList* dl, const SpringColliderShape& c, Vec3 eye, Vec3 forward, ImU32 col,
                        const Project& project) {
    auto line = [&](Vec3 a, Vec3 b) {
        if (dot(a - eye, forward) <= 0.01f || dot(b - eye, forward) <= 0.01f) return;
        dl->AddLine(project(a), project(b), col, 1.0f);
    };
    Vec3 axis{0, 1, 0};
    if (c.tail) {
        const Vec3 n = normalize(*c.tail - c.centre);
        if (length_sq(n) > 0.5f) axis = n;
    }
    const Vec3 u = normalize(cross(axis, std::fabs(axis.y) < 0.9f ? Vec3{0, 1, 0} : Vec3{1, 0, 0}));
    const Vec3 v = cross(axis, u);
    const Vec3 planes[3][2] = {{u, v}, {u, axis}, {v, axis}};
    constexpr int segments = 24;
    auto circles = [&](Vec3 centre) {
        for (const auto& plane : planes) {
            Vec3 previous = centre + plane[0] * c.radius;
            for (int i = 1; i <= segments; ++i) {
                const float angle = 6.2831853f * float(i) / float(segments);
                const Vec3 next = centre + (plane[0] * std::cos(angle) + plane[1] * std::sin(angle)) * c.radius;
                line(previous, next);
                previous = next;
            }
        }
    };
    circles(c.centre);
    if (!c.tail) return;
    circles(*c.tail);
    for (const Vec3 side : {u, v, u * -1.0f, v * -1.0f}) line(c.centre + side * c.radius, *c.tail + side * c.radius);
}

}  // namespace

// The box of a MeshRenderer's mesh in its own space, for the selection outline: the real bounds of a procedural mesh, the
// unit cube (+-0.5) for the built-in shapes and models, which the editor treats as one unit box.
void Editor::mesh_local_box(Entity e, Vec3& lo, Vec3& hi) {
    lo = Vec3{-0.5f, -0.5f, -0.5f};
    hi = Vec3{0.5f, 0.5f, 0.5f};
    if (Vec3 a, b; engine_ && world().has<GeometryCache>(e) && engine_->geometry_cache_box(e, a, b)) {
        lo = a;
        hi = b;
        return;
    }
    const MeshRenderer* mr = world().get<MeshRenderer>(e);
    if (!mr || !MeshStore::is_id(mr->mesh)) return;
    if (const MeshStore::Entry* m = world().meshes().find(mr->mesh)) {
        lo = m->data.bmin;
        hi = m->data.bmax;
    }
}

Entity Editor::pick_at(Vec2 design) {
    if (!engine_ || !engine_->renderer()) return kNullEntity;
    Renderer* r = engine_->renderer();
    World& w = world();
    auto all = w.entities();
    // The viewport shows the game's camera, so a click selects what that camera draws (Camera.showTags / hideTags): an entity it
    // hides is still in the Hierarchy. Screen-space items belong to the screen and are always pickable. The transient HLOD proxies of a
    // streamed world (EntityInfo::streamedProxy) are neither listed nor picked: they are the streamer's and are never saved.
    const CameraMask mask = CameraMask::of(w, r->camera_at(design));
    if (!primary_is_ortho()) {
        Vec3 o, d;
        r->screen_ray(design, o, d);
        const VisualMeasure measure = visual_measure();
        const BillboardView view = billboard_view_of(w, r->camera_at(design));
        Entity best = kNullEntity;
        float bestT = 1e30f;
        for (Entity e : all) {
            if (!w.active_in_hierarchy(e) || !mask.draws(w, e) || w.info(e).streamedProxy) continue;
            // A Sprite with a Billboard is the quad the renderer draws for this camera (an entity with a MeshRenderer too is both).
            if (w.has<Billboard>(e)) {
                std::array<Vec3, 4> quad;
                float tq;
                if (billboard_quad(w, e, measure, view, quad) && ray_hits_quad(o, d, quad, tq) && tq < bestT) {
                    bestT = tq;
                    best = e;
                }
            }
            // A GeometryCache is picked by the box of the frame it shows.
            if (Vec3 gmin, gmax; w.has<GeometryCache>(e) && engine_->geometry_cache_box(e, gmin, gmax)) {
                const Mat4 toLocal = w.world_matrix(e).inverse();
                const Vec3 pad{1e-4f, 1e-4f, 1e-4f};
                float tg;
                if (ray_box(toLocal.transform_point(o), toLocal.transform_dir(d), gmin - pad, gmax + pad, tg) &&
                    tg < bestT) {
                    bestT = tg;
                    best = e;
                }
            }
            if (!w.has<MeshRenderer>(e)) continue;
            Mat4 inv = w.world_matrix(e).inverse();
            Vec3 lo_ = inv.transform_point(o), ld = inv.transform_dir(d);
            float t;
            const MeshRenderer* mr = w.get<MeshRenderer>(e);
            if (MeshStore::is_id(mr->mesh) && w.meshes().find(mr->mesh)) {
                // A procedural mesh: its real triangles (the box first, as a quick reject), not a unit cube.
                const MeshStore::Entry* m = w.meshes().find(mr->mesh);
                const Vec3 pad{1e-4f, 1e-4f, 1e-4f};
                if (!ray_box(lo_, ld, m->data.bmin - pad, m->data.bmax + pad, t)) continue;
                const auto g = w.meshes().geometry(mr->mesh);
                if (g && ray_hits_mesh(*g, lo_, ld, t) && t < bestT) {
                    bestT = t;
                    best = e;
                }
                continue;
            }
            if (ray_box(lo_, ld, Vec3{-0.55f, -0.55f, -0.55f}, Vec3{0.55f, 0.55f, 0.55f}, t) && t < bestT) {
                bestT = t;
                best = e;
            }
        }
        // A Spline has no mesh: a click within a few pixels of its curve picks it, unless a mesh is nearer along the ray.
        float splineDepth = 0.0f;
        const Entity sp = spline_pick(*r, design, true, &splineDepth);
        if (!sp.is_null() && (best.is_null() || splineDepth < bestT)) best = sp;
        return best;
    }
    const Vec3 wp = r->screen_to_world(design, 0.0f);
    const Vec2 designSize{float(r->target_width()), float(r->target_height())};
    const VisualMeasure measure = visual_measure();
    Entity best = kNullEntity;
    std::int64_t bestKey = -(std::int64_t(1) << 40);  // int64: `long` is 32-bit on Windows
    std::int64_t order = 0;
    for (Entity e : all) {
        ++order;
        if (!w.active_in_hierarchy(e) || w.info(e).streamedProxy) continue;
        const PickBounds b = pick_bounds(w, e, measure);
        if (!b.valid || (!b.screenSpace && !mask.draws(w, e))) continue;
        int layer = 0;
        // World-space entities are tested at the world point under the cursor, screen-space ones at the design pixel.
        if (!pick_hit(w, e, b, b.screenSpace ? design : Vec2{wp.x, wp.y}, designSize, &layer)) continue;
        // Higher layer wins, then later in the scene; screen-space items (HUD) are drawn over the world, so they win over it.
        const std::int64_t key =
            std::int64_t(layer) * 1000000 + order + (b.screenSpace ? std::int64_t(100000000000) : 0);
        if (key > bestKey) {
            bestKey = key;
            best = e;
        }
    }
    // A Spline's curve (a few pixels wide) wins over the sprites under it.
    if (const Entity sp = spline_pick(*r, design, false, nullptr); !sp.is_null()) best = sp;
    return best;
}

// The entities a marquee from `a` to `b` (design pixels) selects: those whose whole picked outline lies inside it (the same boxes
// the selection outline draws), among what the game's camera draws, in scene order.
std::vector<std::string> Editor::marquee_hits(Vec2 a, Vec2 b) {
    std::vector<std::string> out;
    if (!engine_ || !engine_->renderer()) return out;
    Renderer* r = engine_->renderer();
    World& w = world();
    // With split-screen cameras the marquee belongs to the camera under its centre: it filters, projects and decides what
    // is behind the camera, so the same entity goes to all three.
    const Entity cam = r->camera_at(Vec2{(a.x + b.x) * 0.5f, (a.y + b.y) * 0.5f});
    const CameraMask mask = CameraMask::of(w, cam);
    // The projection and the way it looks are the camera's own (split screen can mix an orthographic and a perspective one).
    const Camera* cam_data = cam.is_null() ? nullptr : w.get<Camera>(cam);
    const bool ortho = cam_data ? cam_data->projection == Projection::Orthographic : primary_is_ortho();
    const Vec2 designSize{float(r->target_width()), float(r->target_height())};
    const VisualMeasure measure = visual_measure();
    // The camera's position and the way it looks, from its matrix (a viewport counted in design pixels, or the Expand
    // scale mode, would tilt a ray through a screen point). Without a camera entity: the ray through the screen centre.
    Vec3 eye, forward;
    if (cam_data) {
        const Mat4 cm = w.world_matrix(cam);
        eye = cm.transform_point(Vec3{0, 0, 0});
        forward = normalize(cm.transform_dir(Vec3{0, 0, -1}));
    } else {
        // Practically unreachable: no camera draws here, yet primary_is_ortho() found a primary perspective camera (an
        // inactive one, say). The eye and direction then come from the ray through the screen centre.
        r->screen_ray(Vec2{designSize.x * 0.5f, designSize.y * 0.5f}, eye, forward, cam);
    }
    for (Entity e : w.entities()) {
        if (!w.active_in_hierarchy(e) || w.info(e).streamedProxy)
            continue;  // an HLOD proxy is the streamer's, never picked
        std::vector<Vec2> pts;
        std::array<Vec3, 4> bbQuad;
        // Both what a click tests: the billboard quad and the mesh box (an entity with both is covered by both).
        const bool quad =
            !ortho && w.has<Billboard>(e) && billboard_quad(w, e, measure, billboard_view_of(w, cam), bbQuad);
        const bool box = !ortho && (w.has<MeshRenderer>(e) || w.has<GeometryCache>(e));
        if (quad || box) {
            if (!mask.draws(w, e)) continue;
            bool behind = false;
            if (quad) {
                if (!quad_in_front(bbQuad, eye, forward)) behind = true;
                for (const Vec3& corner : bbQuad)
                    if (!behind) pts.push_back(r->world_to_screen(corner, cam));
            }
            if (box && !behind) {
                Vec3 lo, hi;
                mesh_local_box(e, lo, hi);
                const Mat4 m = w.world_matrix(e);
                for (int i = 0; i < 8 && !behind; ++i) {
                    const Vec3 corner =
                        m.transform_point(Vec3{(i & 1) ? hi.x : lo.x, (i & 2) ? hi.y : lo.y, (i & 4) ? hi.z : lo.z});
                    // A corner at or behind the camera has no screen point (the projection divides by w <= 0): the box is not
                    // wholly inside any rectangle, so the entity is not picked.
                    if (dot(corner - eye, forward) <= 1e-3f)
                        behind = true;
                    else
                        pts.push_back(r->world_to_screen(corner, cam));
                }
            }
            if (behind) continue;
        } else {
            const PickBounds pb = pick_bounds(w, e, measure);
            if (!pb.valid || (!pb.screenSpace && !mask.draws(w, e))) continue;
            const float z = w.world_position(e).z;
            for (const PickOutline& o : pick_outlines(w, e, pb, designSize))
                for (const Vec2 p : o.box)
                    pts.push_back(o.screenSpace ? p : r->world_to_screen(Vec3{p.x, p.y, z}, cam));
        }
        if (!pts.empty() && marquee_covers(a, b, pts)) out.push_back(w.id_of(e));
    }
    return out;
}

void Editor::draw_viewport() {
    ImGui::PushStyleVar(ImGuiStyleVar_WindowPadding, ImVec2(0, 0));
    // Status goes in the title (the ### id keeps docking/layout stable); an overlay would hide the game's HUD.
    static float lastScale =
        1.0f;  // one viewport window; the scale is only known after Begin, so the title is a frame behind
    char title[96] = "Viewport###Viewport";
    if (Renderer* tr = engine_->renderer(); tr && tr->target_width() > 0)
        std::snprintf(title, sizeof title, "Viewport  -  %s  %dx%d  %.0f%%###Viewport",
                      play_ == PlayState::Edit      ? "EDIT"
                      : play_ == PlayState::Playing ? "PLAYING"
                                                    : "PAUSED",
                      int(tr->target_width()), int(tr->target_height()), lastScale * 100.0f);
    if (vpFocusNext_) ImGui::SetNextWindowFocus();
    vpFocusNext_ = false;
    const bool open = ImGui::Begin(title, nullptr, ImGuiWindowFlags_NoScrollbar | ImGuiWindowFlags_NoScrollWithMouse);
    ImGui::PopStyleVar();
    if (!open) {
        vpHovered_ = vpFocused_ = false;
        ImGui::End();
        return;
    }
    vpFocused_ = ImGui::IsWindowFocused(ImGuiFocusedFlags_RootAndChildWindows);
    Renderer* r = engine_->renderer();
    if (!r || !r->game_target_texture().valid() || r->target_width() <= 0) {
        ImGui::TextDisabled("No render target (graphics disabled).");
        vpHovered_ = false;
        ImGui::End();
        return;
    }
    const float tw = float(r->target_width()), th = float(r->target_height());
    const ImVec2 avail = ImGui::GetContentRegionAvail();
    const float scale = std::max(0.01f, std::min(avail.x / tw, avail.y / th));
    lastScale = scale;
    const ImVec2 sz(std::floor(tw * scale), std::floor(th * scale));
    const ImVec2 start = ImGui::GetCursorScreenPos();
    const ImVec2 imgMin(std::floor(start.x + (avail.x - sz.x) * 0.5f), std::floor(start.y + (avail.y - sz.y) * 0.5f));
    ImGui::SetCursorScreenPos(imgMin);
    // The renderer's offscreen target is stored bottom-up on GL backends; flip so the image is upright.
#if defined(SOKOL_GLCORE) || defined(SOKOL_GLES3)
    ImGui::Image(ImTextureRef(ImTextureID(ui::texture_from_view(r->game_target_texture().view, true))), sz,
                 ImVec2(0, 1), ImVec2(1, 0));
#else
    ImGui::Image(ImTextureRef(ImTextureID(ui::texture_from_view(r->game_target_texture().view, true))), sz);
#endif
    ImGui::SetCursorScreenPos(imgMin);
    ImGui::InvisibleButton("##viewport_hit", sz,
                           ImGuiButtonFlags_MouseButtonLeft | ImGuiButtonFlags_MouseButtonRight |
                               ImGuiButtonFlags_MouseButtonMiddle);
    vpImageMin_ = imgMin;
    vpImageSize_ = sz;
    const bool hovered = ImGui::IsItemHovered();
    vpHovered_ = hovered;
    viewport_context_menu(*r, imgMin, sz, hovered);
    {
        const ImVec2 m = ImGui::GetIO().MousePos;
        viewport_accept_drop(*r, Vec2{(m.x - imgMin.x) / sz.x * tw, (m.y - imgMin.y) / sz.y * th});
    }
    ImDrawList* dl = ImGui::GetWindowDrawList();
    const ImGuiIO& io = ImGui::GetIO();

    auto design_of = [&](ImVec2 m) { return Vec2{(m.x - imgMin.x) / sz.x * tw, (m.y - imgMin.y) / sz.y * th}; };
    auto to_vp = [&](Vec2 d) { return ImVec2(imgMin.x + d.x / tw * sz.x, imgMin.y + d.y / th * sz.y); };
    World& w = world();
    auto project = [&](Entity e, Vec3 local, bool screenSpace) {
        (void)screenSpace;  // only used for colliders, which are world-space
        Vec3 wp = w.world_matrix(e).transform_point(local);
        return to_vp(r->world_to_screen(wp));
    };
    // A point from pick_outlines(): world xy (at the entity's depth) or a design pixel.
    auto outline_pt = [&](Vec2 p, bool screenSpace, float z) {
        return screenSpace ? to_vp(p) : to_vp(r->world_to_screen(Vec3{p.x, p.y, z}));
    };

    // ---- interaction (edit / paused only; while playing, events go to the game). A click on a gizmo handle starts a drag (see
    // viewport_gizmo.cpp); a click anywhere else selects what is under the cursor: the selection is how the user points at
    // something for the AI.
    if (terrain_.stroke.active() && !terrain_tool_active())
        terrain_stroke_end();  // the tool went away mid-stroke: as the release
    if (worldMap_.stroke.active() && worldMap_.strokeFrom3d && !worldmap_tool_active()) worldmap_stroke_end();
    if (foliage_.stroke.active() && !foliage_tool_active()) foliage_stroke_end();
    if (tilemap_.stroke.active && !tilemap_tool_active()) tilemap_stroke_end();
    if (voxel_.tool.active() && !voxel_tool_active())
        voxel_tool_cancel();  // the tool went away mid-stroke: nothing is sent
    if (level_.gesture.active && (!level_tool_active() || level_.gesture.mode != level_.toolMode))
        level_tool_cancel();  // the tool went away or changed mode mid-gesture: nothing is written
    if (spline_.drag.active && !spline_tool_active())
        spline_end_drag(false);  // the tool went away mid-drag: as the release
    spline_tool_keys();
    if (softTool_.drag.active && !soft_tool_active()) soft_tool_end_drag(false);
    soft_tool_keys();
    voxel_tool_keys();
    level_tool_keys();
    jointHover_.clear();
    if (play_ != PlayState::Playing) {
        bool onHandle = false;
        if (bone_tools_active()) {  // a bone tool owns the clicks: no gizmo handles meanwhile
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = bone_tools_frame(*r, imgMin, sz, hovered);
        } else if (
            voxel_tool_active()) {  // the voxel tool: the click adds, removes or paints cells of the open document
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = voxel_tool_frame(*r, imgMin, sz, hovered);
        } else if (
            level_tool_active()) {  // the Level tool: the click picks, draws or drags the brushes of the open document
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = level_tool_frame(*r, imgMin, sz, hovered);
        } else if (worldmap_tool_active()) {  // the World Map brush paints the painted map, and the terrain with it
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = worldmap_tool_frame(*r, imgMin, sz, hovered);
        } else if (
            terrain_tool_active()) {  // so does a terrain brush: the click paints, it does not drag a handle or select
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = terrain_tool_frame(*r, imgMin, sz, hovered);
        } else if (scene_paint_active()) {  // the model brush takes the clicks on its model
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = scene_paint_frame(*r, imgMin, sz, hovered);
        } else if (foliage_tool_active()) {  // and the foliage brush: the click paints instances
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = foliage_tool_frame(*r, imgMin, sz, hovered);
        } else if (tilemap_tool_active()) {  // and the tilemap tool: the click paints cells
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = tilemap_tool_frame(*r, imgMin, sz, hovered);
        } else if (
            spline_tool_active()) {  // and the spline tool: the click drags a point or a handle, Ctrl+click inserts
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = spline_tool_frame(*r, imgMin, sz, hovered);
        } else if (soft_tool_active()) {  // and the soft body tool: the click drags a point, Ctrl+click adds one
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = soft_tool_frame(*r, imgMin, sz, hovered);
        } else {
            // A joint's handle wins over the gizmo's, but an anchor on the gizmo's centre square leaves it the click.
            const bool onCanvas = canvas_frame(*r, imgMin, sz, hovered);  // a canvas' size handle wins over both
            const bool onJoint = joints_frame(*r, imgMin, sz, hovered && !onCanvas);
            onHandle = gizmo_frame(*r, imgMin, sz, hovered && !onJoint && !onCanvas) || onJoint || onCanvas;
        }
        // A click on an entity selects it (Ctrl/Cmd toggles it, Shift adds it); a press on empty space starts a marquee, which a
        // release without a drag turns into the old "click on nothing" (clears the selection unless Ctrl or Shift is held).
        const SelectMods mods{io.KeyCtrl, io.KeyShift};
        if (hovered && !onHandle && !gizmoDrag_.active && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
            const Entity hit = pick_at(design_of(io.MousePos));
            if (!hit.is_null()) {
                click_in_space(selection_, w.id_of(hit), mods);
            } else if (terrain_tool_active() || foliage_tool_active() || tilemap_tool_active() ||
                       worldmap_tool_active() || scene_paint_active()) {
                // A press that misses the terrain (the sky, off the edge) and every other entity keeps the terrain selected and its
                // tool on: the empty-space click would clear the selection, and the tool with it.
            } else {
                marquee_.pending = true;
                marquee_.active = false;
                marquee_.start = marquee_.now = io.MousePos;
                marquee_.mods = mods;
            }
        }
        if (marquee_.pending) {
            marquee_.now = io.MousePos;
            const float dx = marquee_.now.x - marquee_.start.x, dy = marquee_.now.y - marquee_.start.y;
            if (!marquee_.active && dx * dx + dy * dy > 16.0f)
                marquee_.active = true;  // 4 px: a click is not a marquee
            if (ImGui::IsKeyPressed(ImGuiKey_Escape, false) || gizmoDrag_.active) {
                marquee_ = Marquee{};
            } else if (ImGui::IsMouseReleased(ImGuiMouseButton_Left)) {
                std::vector<std::string> hits;
                if (marquee_.active) hits = marquee_hits(design_of(marquee_.start), design_of(marquee_.now));
                apply_marquee(selection_, hits, marquee_.mods);
                marquee_ = Marquee{};
            }
        }
        if (hovered && gizmoHover_)
            ImGui::SetItemTooltip("Drag to %s (hold Ctrl to snap, Esc cancels)", gizmo_mode_name(gizmoMode_));
        else if (hovered && !marquee_.active && jointHover_.empty() && !canvasHover_ &&
                 !(onHandle && scene_paint_active()))  // (never over the brush)
            ImGui::SetItemTooltip(
                "Click: select (point at something for the AI)\nCtrl+click: add or remove one, Shift+click: "
                "add one\nDrag on empty space: select what the rectangle covers\nQ / W / E / R: select "
                "only, move, rotate, scale the selection");
    } else {
        marquee_ = Marquee{};
        gizmo_end_drag(false);
        joint_end_drag(false);
        canvas_end_drag(false);
        gizmoShapes_.clear();
        if (vpFocused_)
            dl->AddRect(imgMin, ImVec2(imgMin.x + sz.x, imgMin.y + sz.y), IM_COL32(80, 220, 255, 255), 0, 0, 2.0f);
    }

    // ---- overlays
    dl->PushClipRect(imgMin, ImVec2(imgMin.x + sz.x, imgMin.y + sz.y), true);
    anim_update_onion(*r);
    anim_draw_onion(dl, *r);
    if (showColliders_) {
        w.each<Collider2D>([&](Entity e, Collider2D& c) {
            if (!w.active_in_hierarchy(e)) return;
            const ImU32 col = c.isTrigger ? IM_COL32(255, 200, 60, 150) : IM_COL32(80, 255, 120, 150);
            if (c.shape == ColliderShape::Circle) {
                ImVec2 a = project(e, Vec3{c.offset.x, c.offset.y, 0}, false);
                ImVec2 b = project(e, Vec3{c.offset.x + c.radius, c.offset.y, 0}, false);
                dl->AddCircle(a, std::max(2.0f, std::hypot(b.x - a.x, b.y - a.y)), col, 28, 1.0f);
            } else {
                const Vec2 h = c.size * 0.5f;
                ImVec2 p[4] = {project(e, Vec3{c.offset.x - h.x, c.offset.y - h.y, 0}, false),
                               project(e, Vec3{c.offset.x + h.x, c.offset.y - h.y, 0}, false),
                               project(e, Vec3{c.offset.x + h.x, c.offset.y + h.y, 0}, false),
                               project(e, Vec3{c.offset.x - h.x, c.offset.y + h.y, 0}, false)};
                dl->AddPolyline(p, 4, col, ImDrawFlags_Closed, 1.0f);
            }
        });
        // Soft bodies: the outline, as physics reports it while the game runs (DebugShape::Polyline) and from the
        // component's fields in edit mode.
        const ImU32 softCol = IM_COL32(80, 255, 120, 150);
        std::vector<ImVec2> line;
        auto polyline = [&](auto&& points, float z) {
            line.clear();
            for (const auto& p : points) line.push_back(outline_pt(Vec2{p.x, p.y}, false, z));
            dl->AddPolyline(line.data(), int(line.size()), softCol, ImDrawFlags_Closed, 1.0f);
        };
        if (play_ != PlayState::Edit) {
            for (const Physics::DebugShape& s : engine_->physics().debug_shapes(w))
                if (s.kind == Physics::DebugShape::Polyline) polyline(s.points, s.center.z);
        } else {
            w.each<SoftBody2D>([&](Entity e, SoftBody2D&) {
                if (w.active_in_hierarchy(e)) polyline(soft_body_world_outline(w, e), w.world_position(e).z);
            });
        }
    }
    if (showNav_ && !primary_is_ortho()) {
        // Walkable cells of the NavMesh3D (docs/NAVIGATION.md). While the user drags something the previous cells are kept:
        // the mesh rebakes by itself when the colliders move and that is not wanted on every mouse move.
        if (!(io.MouseDown[0] && play_ != PlayState::Playing)) {
            if (play_ != PlayState::Playing) engine_->physics().sync(w);
            navCells_ = engine_->physics().nav_cells(w, 20000);
            navLinks_ = engine_->physics().nav_links(w);
        }
        for (const NavCell& c : navCells_) {
            const float h = c.size * 0.5f;
            const ImVec2 q[4] = {to_vp(r->world_to_screen(Vec3{c.center.x - h, c.center.y, c.center.z - h})),
                                 to_vp(r->world_to_screen(Vec3{c.center.x + h, c.center.y, c.center.z - h})),
                                 to_vp(r->world_to_screen(Vec3{c.center.x + h, c.center.y, c.center.z + h})),
                                 to_vp(r->world_to_screen(Vec3{c.center.x - h, c.center.y, c.center.z + h}))};
            dl->AddConvexPolyFilled(q, 4,
                                    c.blocked  ? IM_COL32(255, 70, 60, 90)
                                    : c.moving ? IM_COL32(70, 170, 255, 110)
                                               : IM_COL32(60, 220, 120, 70));
        }
        // Off-mesh links (NavLink3D): a line from the start to the end, with an arrowhead at the end of a one-way one;
        // grey when an end is not on walkable ground.
        {
            for (const NavLinkDraw& l : navLinks_) {
                const ImVec2 a = to_vp(r->world_to_screen(l.from)), b = to_vp(r->world_to_screen(l.to));
                const ImU32 col = l.connected ? IM_COL32(255, 220, 70, 230) : IM_COL32(150, 150, 150, 200);
                dl->AddLine(a, b, col, 2.0f);
                dl->AddCircleFilled(a, 4.0f, col);
                dl->AddCircleFilled(b, 4.0f, col);
                if (!l.bidirectional) {
                    const float dx = b.x - a.x, dy = b.y - a.y, len = std::max(std::hypot(dx, dy), 1.0f);
                    const float ux = dx / len, uy = dy / len;
                    dl->AddTriangleFilled(b, ImVec2(b.x - 10 * ux + 5 * uy, b.y - 10 * uy - 5 * ux),
                                          ImVec2(b.x - 10 * ux - 5 * uy, b.y - 10 * uy + 5 * ux), col);
                }
            }
        }
    }
    if (!primary_is_ortho() && showProbes_) {
        Vec3 eye,
            forward;  // the camera's position and forward axis: a probe behind it projects mirrored, so it is not drawn
        r->screen_ray(Vec2{tw * 0.5f, th * 0.5f}, eye, forward);
        draw_probe_gizmos(dl, *r, eye, forward, [&](Vec3 p) { return to_vp(r->world_to_screen(p)); });
    }
    if (!primary_is_ortho()) {
        Vec3 eye, forward;
        r->screen_ray(Vec2{tw * 0.5f, th * 0.5f}, eye, forward);
        draw_motion_debug_overlay(dl, eye, forward, [&](Vec3 p) { return to_vp(r->world_to_screen(p)); });
    }
    if (showColliders_ && !primary_is_ortho()) draw_vehicle_debug(dl, *r, imgMin, sz);
    draw_cells_overlay(dl, *r, [&](Vec3 p) { return to_vp(r->world_to_screen(p)); });
    // Every selected entity is outlined: the primary (what the Inspector and the gizmo follow) in yellow, the others in orange.
    // selection_peek(): the set is read every frame, so it is not pruned here; an id that is gone is skipped.
    // The camera that draws the viewport centre: the one a billboard is turned toward and projected by.
    const Entity bbCam = r->camera_at(Vec2{tw * 0.5f, th * 0.5f});
    Vec3 bbEye{0, 0, 0}, bbForward{0, 0, -1};
    if (!bbCam.is_null()) {
        const Mat4 cm = w.world_matrix(bbCam);
        bbEye = cm.transform_point(Vec3{0, 0, 0});
        bbForward = normalize(cm.transform_dir(Vec3{0, 0, -1}));
    }
    auto draw_outline = [&](Entity sel, bool isPrimary) {
        const ImU32 col = isPrimary ? IM_COL32(255, 205, 60, 255) : IM_COL32(255, 135, 40, 235);
        if (const ReflectionProbe* rp = w.get<ReflectionProbe>(sel); rp && !primary_is_ortho()) {
            // The region a reflection probe lights (boxOffset +- boxSize / 2 in the entity's axes, scale included, as the renderer
            // reads it): a thin cyan box, so the user sees which meshes the probe reaches.
            const Vec3 half{rp->boxSize.x * 0.5f, rp->boxSize.y * 0.5f, rp->boxSize.z * 0.5f};
            ImVec2 c8[8];
            for (int i = 0; i < 8; ++i)
                c8[i] = project(sel,
                                Vec3{rp->boxOffset.x + ((i & 1) ? half.x : -half.x),
                                     rp->boxOffset.y + ((i & 2) ? half.y : -half.y),
                                     rp->boxOffset.z + ((i & 4) ? half.z : -half.z)},
                                false);
            static const int boxEdges[12][2] = {{0, 1}, {2, 3}, {4, 5}, {6, 7}, {0, 2}, {1, 3},
                                                {4, 6}, {5, 7}, {0, 4}, {1, 5}, {2, 6}, {3, 7}};
            for (auto& ed : boxEdges) dl->AddLine(c8[ed[0]], c8[ed[1]], IM_COL32(80, 200, 255, 220), 1.5f);
        }
        if (!primary_is_ortho()) {
            Vec3 eye, forward;
            r->screen_ray(Vec2{tw * 0.5f, th * 0.5f}, eye, forward);
            draw_xr_gizmo(dl, w, sel, eye, forward, [&](Vec3 p) { return to_vp(r->world_to_screen(p)); });
        }
        if (w.has<RealtimeGI>(sel) && !primary_is_ortho()) {
            Vec3 eye, forward;
            r->screen_ray(Vec2{tw * 0.5f, th * 0.5f}, eye, forward);
            draw_gi_gizmo(dl, *r, sel, eye, forward, [&](Vec3 p) { return to_vp(r->world_to_screen(p)); });
        }
        if (showColliders_ && !primary_is_ortho() && w.has<SpringBones>(sel)) {
            Vec3 eye, forward;
            r->screen_ray(Vec2{tw * 0.5f, th * 0.5f}, eye, forward);
            for (const SpringColliderShape& c : spring_bones_world_colliders(w, sel))
                draw_wire_collider(dl, c, eye, forward, IM_COL32(190, 120, 255, 230),
                                   [&](Vec3 p) { return to_vp(r->world_to_screen(p)); });
        }
        // What a click tests, outlined the same way: the mesh's box and the billboard quad (an entity with both gets both). The
        // camera is the one that draws the viewport centre, and a quad with a corner at or behind it has no outline (as in the marquee).
        bool outlined = false;
        if ((w.has<MeshRenderer>(sel) || w.has<GeometryCache>(sel)) && !primary_is_ortho()) {
            outlined = true;
            ImVec2 c8[8];
            Vec3 lo, hi;
            mesh_local_box(sel, lo, hi);
            for (int i = 0; i < 8; ++i)
                c8[i] = project(sel, Vec3{(i & 1) ? hi.x : lo.x, (i & 2) ? hi.y : lo.y, (i & 4) ? hi.z : lo.z}, false);
            static const int edges[12][2] = {{0, 1}, {2, 3}, {4, 5}, {6, 7}, {0, 2}, {1, 3},
                                             {4, 6}, {5, 7}, {0, 4}, {1, 5}, {2, 6}, {3, 7}};
            for (auto& ed : edges) dl->AddLine(c8[ed[0]], c8[ed[1]], col, 2.0f);
        }
        if (std::array<Vec3, 4> bbQuad; !primary_is_ortho() && w.has<Billboard>(sel) &&
                                        billboard_quad(w, sel, visual_measure(), billboard_view_of(w, bbCam), bbQuad)) {
            outlined = true;
            // A billboard sprite is outlined by the quad the renderer draws for the camera, and its origin by a dot.
            if (quad_in_front(bbQuad, bbEye, bbForward)) {
                ImVec2 p[4];
                for (size_t i = 0; i < 4; ++i) p[i] = to_vp(r->world_to_screen(bbQuad[i], bbCam));
                dl->AddPolyline(p, 4, col, ImDrawFlags_Closed, 2.0f);
                for (auto& q : p) dl->AddRectFilled(ImVec2(q.x - 3, q.y - 3), ImVec2(q.x + 3, q.y + 3), col);
                const ImVec2 o = to_vp(r->world_to_screen(w.world_position(sel), bbCam));
                dl->AddCircleFilled(o, 4.0f, IM_COL32(255, 80, 60, 255));
                dl->AddCircle(o, 4.5f, IM_COL32(0, 0, 0, 200));
            }
        }
        if (!outlined) {
            // The engine's own footprint of the entity's visuals: one oriented box per visual (rotation and scale included),
            // and for a diamond also its tips. Screen-space (HUD) entities are outlined in design pixels.
            const PickBounds b = bounds_of(sel);
            const Vec2 designSize{tw, th};
            const float z = w.world_position(sel).z;
            for (const PickOutline& o : pick_outlines(w, sel, b, designSize)) {
                ImVec2 p[4], h[4];
                for (int i = 0; i < 4; ++i) {
                    p[i] = outline_pt(o.box[size_t(i)], o.screenSpace, z);
                    h[i] = outline_pt(o.hull[size_t(i)], o.screenSpace, z);
                }
                dl->AddPolyline(p, 4, col, ImDrawFlags_Closed, 2.0f);
                if (o.hasHull) dl->AddPolyline(h, 4, (col & 0x00FFFFFFu) | 0x96000000u, ImDrawFlags_Closed, 1.0f);
                for (auto& q : p) dl->AddRectFilled(ImVec2(q.x - 3, q.y - 3), ImVec2(q.x + 3, q.y + 3), col);
            }
            const Vec2 org = pick_origin(w, sel, b, designSize);
            ImVec2 o = outline_pt(org, b.screenSpace, z);
            dl->AddCircleFilled(o, 4.0f, IM_COL32(255, 80, 60, 255));
            dl->AddCircle(o, 4.5f, IM_COL32(0, 0, 0, 200));
        }
    };
    Entity sel = selected();  // the primary (bones below are the primary's)
    if (showOverlay_) {
        const Selection& shown = selection_peek();
        for (const std::string& id : shown.ids()) {
            if (id == shown.primary()) continue;
            const Entity other = w.find_by_id(id);
            if (!other.is_null()) draw_outline(other, false);
        }
        if (!sel.is_null()) draw_outline(sel, true);  // last: on top of the others
    }
    // Bones (Bone2D) of the selection: the selected entity's own bone and the ones below it, and the bones of its SpriteSkin. A thin
    // kite from each bone's origin to its tip, the selected bone in yellow (View > Bone tools draws and edits them).
    bone_.bonesDrawn = 0;
    if (showOverlay_ && !sel.is_null() && primary_is_ortho()) {  // the 2D view; a 3D camera does not show bones
        std::vector<Entity> bones;
        std::function<void(Entity)> collect = [&](Entity e) {
            if (w.has<Bone2D>(e) && std::find(bones.begin(), bones.end(), e) == bones.end()) bones.push_back(e);
            for (Entity c : w.children(e)) collect(c);
        };
        collect(sel);
        if (const SpriteSkin* skin = w.get<SpriteSkin>(sel))
            for (Entity b : skin_resolve_bones(w, sel, *skin).entities)
                if (!b.is_null() && std::find(bones.begin(), bones.end(), b) == bones.end()) bones.push_back(b);
        const float z = w.world_position(sel).z;
        for (Entity b : bones) {
            const ImU32 col = b == sel ? IM_COL32(255, 205, 60, 255) : IM_COL32(60, 220, 255, 220);
            const std::array<Vec2, 4> kite = bone_kite(bone_world_segment(w, b));
            ImVec2 p[4];
            for (int i = 0; i < 4; ++i) p[i] = outline_pt(kite[size_t(i)], false, z);
            dl->AddPolyline(p, 4, col, ImDrawFlags_Closed, 1.5f);
            dl->AddCircleFilled(p[0], 3.5f, col);
            ++bone_.bonesDrawn;
        }
    }
    bone_tools_draw(dl, *r, imgMin, sz);
    terrain_tool_draw(dl, *r, imgMin, sz);
    scene_paint_draw(dl, *r, imgMin, sz);
    worldmap_tool_draw(dl, *r, imgMin, sz);
    foliage_tool_draw(dl, *r, imgMin, sz);
    voxel_tool_draw(dl, *r, imgMin, sz);
    level_tool_draw(dl, *r, imgMin, sz);
    level_guides_draw(dl, *r, imgMin, sz, hovered);
    tilemap_tool_draw(dl, *r, imgMin, sz);
    spline_tool_draw(dl, *r, imgMin, sz);
    soft_tool_draw(dl, *r, imgMin, sz);
    gizmo_draw(dl);
    canvas_draw(dl, *r, imgMin, sz);
    joints_draw(dl, *r, imgMin, sz);  // over the gizmo: where the two overlap, the joint's handle is the one that takes
    if (marquee_.active) {
        dl->AddRectFilled(marquee_.start, marquee_.now, IM_COL32(80, 160, 255, 40));
        dl->AddRect(marquee_.start, marquee_.now, IM_COL32(120, 190, 255, 230), 0.0f, 0, 1.0f);
    }
    anim_draw_record_frame(dl, imgMin, sz);
    timeline_draw_overlay(dl, imgMin, sz);
    // The viewport's debug view (View > Viewport view): its name in the bottom left corner (the counting views paint their own legend in
    // the top left one), with the note of the RGBA8 fallback.
    if (const DebugView shownView = viewport_view_shown(); shownView != DebugView::None) {
        const std::string label = viewport_view_label(shownView, r->debug_view_precision());
        const ImVec2 ts = ImGui::CalcTextSize(label.c_str());
        const ImVec2 p0(imgMin.x + 6, imgMin.y + sz.y - ts.y - 12);
        dl->AddRectFilled(p0, ImVec2(p0.x + ts.x + 10, p0.y + ts.y + 6), IM_COL32(0, 0, 0, 170), 3.0f);
        dl->AddText(ImVec2(p0.x + 5, p0.y + 3), IM_COL32(255, 255, 255, 235), label.c_str());
    }
    dl->PopClipRect();

    ImGui::End();
}

}  // namespace fa::editor
