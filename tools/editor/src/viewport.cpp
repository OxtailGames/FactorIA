// Viewport panel: shows the engine's game target, the selection outline, picking (a click = point at something for the AI) and the
// transform gizmos (viewport_gizmo.cpp).
#include <algorithm>
#include <cmath>

#include "editor_internal.h"
#include "project_scene.h"
#include "soft_body_tool_model.h"
#include "fa/scene/bones2d.h"
#include "fa/scene/camera_mask.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/tilemap.h"
#include "ui_backend.h"
#include "xr_gizmo.h"

namespace fa::editor {

// A texture for a project image (cached; nullptr when the file cannot be loaded). Used for image thumbnails.
const TextureEntry* Editor::texture_for(const std::string& path) {
    // The file's time is looked at twice a second: a tileset the AI or an image tool regenerates shows its new size and pixels,
    // and a picture assigned before its file existed (a `failed` entry) is read once the file appears.
    const double now = time_;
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
// How a billboard faces the picture: the same numbers the renderer gives it.
BillboardView billboard_view(const CameraGeometry& g) { return {g.position, g.right, g.up}; }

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
void draw_wire_collider(SceneOverlay& dl, const SpringColliderShape& c, Vec3 eye, Vec3 forward, Color col,
                        const Project& project) {
    auto line = [&](Vec3 a, Vec3 b) {
        if (dot(a - eye, forward) <= 0.01f || dot(b - eye, forward) <= 0.01f) return;
        dl.line(project(a), project(b), col);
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
    // The viewport draws with the game camera's showTags / hideTags (the free camera takes them too), so an entity they
    // hide is not picked (it is still in the Hierarchy). Screen-space items belong to the screen and are pickable while the
    // picture shows them. The transient HLOD proxies of a
    // streamed world (EntityInfo::streamedProxy) are neither listed nor picked: they are the streamer's and are never saved.
    const CameraMask mask = CameraMask::of(w, r->view_camera_at(design));
    const VisualMeasure measure = visual_measure();
    // The 3D things (meshes, geometry caches, billboards) are under the view's ray, whatever its projection.
    Entity best3d = kNullEntity;
    float bestT = 1e30f;
    Vec3 o, d;
    r->view_screen_ray(design, o, d);
    {
        const BillboardView view = billboard_view(r->view_geometry(&design));
        for (Entity e : all) {
            if (!w.active_in_hierarchy(e) || !mask.draws(w, e) || w.info(e).streamedProxy) continue;
            // A Sprite with a Billboard is the quad the renderer draws for this camera (an entity with a MeshRenderer too is both).
            if (w.has<Billboard>(e)) {
                std::array<Vec3, 4> quad;
                float tq;
                if (billboard_quad(w, e, measure, view, quad) && ray_hits_quad(o, d, quad, tq) && tq < bestT) {
                    bestT = tq;
                    best3d = e;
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
                    best3d = e;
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
                    best3d = e;
                }
                continue;
            }
            if (ray_box(lo_, ld, Vec3{-0.55f, -0.55f, -0.55f}, Vec3{0.55f, 0.55f, 0.55f}, t) && t < bestT) {
                bestT = t;
                best3d = e;
            }
        }
    }
    // A Spline has no mesh: a click within a few pixels of its curve picks it.
    const bool flat = view_is_flat();
    if (!flat) {
        // In a 3D view it wins unless a mesh is nearer along the ray.
        float splineDepth = 0.0f;
        const Entity sp = spline_pick(*r, design, true, &splineDepth);
        if (!sp.is_null() && (best3d.is_null() || splineDepth < bestT)) return sp;
        if (view_is_perspective()) return best3d;
        // An orthographic camera that looks at an angle (an isometric game) goes on: its sprites and HUD are picked too.
    }
    const Vec3 wp = flat ? r->view_screen_to_world(design, 0.0f) : Vec3{};
    const Vec2 designSize{float(r->target_width()), float(r->target_height())};
    const bool scene2d = scene_is_2d();
    Entity best = kNullEntity, drawn = kNullEntity;   // the topmost of all, and the topmost that is not just a handle
    std::int64_t bestKey = -(std::int64_t(1) << 40);  // int64: `long` is 32-bit on Windows
    std::int64_t drawnKey = bestKey;
    std::int64_t order = 0;
    for (Entity e : all) {
        ++order;
        if (!w.active_in_hierarchy(e) || w.info(e).streamedProxy) continue;
        bool handle = false;
        const PickBounds b = flat_pick_bounds(w, e, measure, handle);
        if (!b.valid || (b.screenSpace ? !hud_shown() : !mask.draws(w, e))) continue;
        // The square handle of an empty, light or camera is 24 units wide, sized for pixels: in a 3D scene it would be metres
        // wide, so there it is not picked, as in the other views.
        if (handle && !scene2d) continue;
        Vec2 under{wp.x, wp.y};
        if (!flat && !b.screenSpace) {
            // Seen at an angle, the point under the cursor depends on the plane the thing is in; edge on there is none.
            if (std::abs(d.z) < 1e-3f * length(d)) continue;
            const Vec3 q = o + d * ((w.world_position(e).z - o.z) / d.z);
            under = Vec2{q.x, q.y};
        }
        int layer = 0;
        // World-space entities are tested at the world point under the cursor, screen-space ones at the design pixel.
        if (!pick_hit(w, e, b, b.screenSpace ? design : under, designSize, &layer)) continue;
        // Higher layer wins, then later in the scene; screen-space items (HUD) are drawn over the world, so they win over it.
        const std::int64_t key =
            std::int64_t(layer) * 1000000 + order + (b.screenSpace ? std::int64_t(100000000000) : 0);
        if (key > bestKey) {
            bestKey = key;
            best = e;
        }
        if (!handle && key > drawnKey) {
            drawnKey = key;
            drawn = e;
        }
    }
    // A Spline's curve (a few pixels wide) wins over the sprites under it.
    if (flat)
        if (const Entity sp = spline_pick(*r, design, false, nullptr); !sp.is_null()) return sp;
    // Where 2D and 3D things overlap, what is on top is decided here: what is drawn flat (the HUD, then the world's sprites,
    // tiles, shapes and text, which the renderer paints over the meshes), then the nearest 3D thing, then the handles.
    if (best3d.is_null()) return best;
    return drawn.is_null() ? best3d : drawn;
}

// The entities a marquee from `a` to `b` (design pixels) selects: those whose whole picked outline lies inside it (the same boxes
// the selection outline draws), among what the viewport draws, in scene order.
std::vector<std::string> Editor::marquee_hits(Vec2 a, Vec2 b) {
    std::vector<std::string> out;
    if (!engine_ || !engine_->renderer()) return out;
    Renderer* r = engine_->renderer();
    World& w = world();
    // With split-screen cameras the marquee belongs to the camera under its centre: it filters, projects and decides what
    // is behind the camera, so the same entity goes to all three.
    const Entity cam = r->view_camera_at(Vec2{(a.x + b.x) * 0.5f, (a.y + b.y) * 0.5f});
    const CameraMask mask = CameraMask::of(w, cam);
    // The projection and the way it looks are those of the picture at that point (split screen can mix an orthographic and a
    // perspective camera, and the viewport's own camera is another one altogether).
    const Vec2 designSize{float(r->target_width()), float(r->target_height())};
    const VisualMeasure measure = visual_measure();
    const Vec2 mid{(a.x + b.x) * 0.5f, (a.y + b.y) * 0.5f};
    const CameraGeometry shown = r->view_geometry(&mid, cam);
    // An orthographic view draws to both sides of its camera: nothing is behind it.
    const bool perspective = shown.perspective;
    const Vec3 eye = shown.position, forward = shown.forward;
    for (Entity e : w.entities()) {
        if (!w.active_in_hierarchy(e) || w.info(e).streamedProxy)
            continue;  // an HLOD proxy is the streamer's, never picked
        std::vector<Vec2> pts;
        std::array<Vec3, 4> bbQuad;
        // Both what a click tests: the billboard quad and the mesh box (an entity with both is covered by both).
        const bool quad = w.has<Billboard>(e) && billboard_quad(w, e, measure, billboard_view(shown), bbQuad);
        const bool box = w.has<MeshRenderer>(e) || w.has<GeometryCache>(e);
        if (quad || box) {
            if (!mask.draws(w, e)) continue;
            bool behind = false;
            if (quad) {
                if (perspective && !quad_in_front(bbQuad, eye, forward)) behind = true;
                for (const Vec3& corner : bbQuad)
                    if (!behind) pts.push_back(r->view_world_to_screen(corner, cam));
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
                    if (perspective && dot(corner - eye, forward) <= 1e-3f)
                        behind = true;
                    else
                        pts.push_back(r->view_world_to_screen(corner, cam));
                }
            }
            if (behind) continue;
        } else {
            const PickBounds pb = pick_bounds(w, e, measure);
            if (!pb.valid || (pb.screenSpace ? !hud_shown() : !mask.draws(w, e))) continue;
            const float z = w.world_position(e).z;
            for (const PickOutline& o : pick_outlines(w, e, pb, designSize))
                for (const Vec2 p : o.box)
                    pts.push_back(o.screenSpace ? p : r->view_world_to_screen(Vec3{p.x, p.y, z}, cam));
        }
        if (!pts.empty() && marquee_covers(a, b, pts)) out.push_back(w.id_of(e));
    }
    return out;
}

void Editor::give_up_scene_drags() {
    gizmo_end_drag(true);
    joint_end_drag(true);
    canvas_end_drag(true);
    spline_end_drag(true);
    soft_tool_end_drag(true);
    if (bone_.gesture.active) bone_end_gesture(true);
    // The strokes of the terrain, foliage, tilemap and world map brushes are not here: Play ends them and keeps what
    // they painted, as one undo step (their tools see play_ change).
    voxel_tool_cancel();
    if (level_.gesture.holdsButton) level_tool_cancel();
    model_paint_tool().cancel();
    modeler_.paintArmed = false;
    marquee_ = {};
}

// The room of the view in the dock (Shell::set_scene_build): it takes a file dragged from the Project panel.
void Editor::declare_scene_room(toolui::Ui& ui, const std::string& area) {
    const toolui::DropHover over = ui.drop_target(area);
    if (over.data) viewport_drop(ui, over);
}

void Editor::draw_viewport() {
    sceneTipSays_.clear();
    const std::optional<AppCursor> cursorWas = sceneCursor_;
    sceneCursor_.reset();
    if (!shell_) return;
    toolui::Ui& ui = shell_->ui();
    // Play in the whole window: the game on black, with nothing of the editor's on it.
    const bool stage = shell_->stage();
    // The picture and what is drawn over it go to the scene's node of the toolkit: what the dock shows of the view.
    const toolui::Node* node = shell_->scene_node();
    const Rect room = node ? node->rect : Rect{};
    const float dpi = dpi_ > 0 ? dpi_ : 1.0f;
    overlay_.begin(*sceneCanvas_, node ? &ui : nullptr, Vec2{room.x / dpi, room.y / dpi}, Vec2{room.w, room.h}, dpi);
    if (stage)
        overlay_.rect_filled({room.x / dpi, room.y / dpi}, {(room.x + room.w) / dpi, (room.y + room.h) / dpi},
                             Color::rgba8(0, 0, 0));
    if (!node || !node->shown) {  // behind another tab
        vpHovered_ = vpFocused_ = false;
        aiCompareDrag_ = -1;
        return;
    }
    const std::string scene(node->id);
    const bool pointed = ui.response(scene).hovered;
    vpFocused_ = ui.keyboard_owner() == scene;
    const Vec2 origin{room.x / dpi, room.y / dpi}, avail{room.w / dpi, room.h / dpi};
    Renderer* r = engine_->renderer();
    if (!r || !r->game_target_texture().valid() || r->target_width() <= 0) {
        overlay_.text(origin + Vec2{8.0f, 8.0f}, Color::rgba8(150, 150, 150), "No render target (graphics disabled).");
        vpHovered_ = false;
        return;
    }
    const float tw = float(r->target_width()), th = float(r->target_height());
    const float scale = std::max(0.01f, std::min(avail.x / tw, avail.y / th));
    vpScale_ = scale;  // the status line says it
    const Vec2 sz{std::floor(tw * scale), std::floor(th * scale)};
    const Vec2 imgMin{std::floor(origin.x + (avail.x - sz.x) * 0.5f), std::floor(origin.y + (avail.y - sz.y) * 0.5f)};
    const Vec2 vpMin = imgMin, vpSize = sz;
    // The renderer's offscreen target is stored bottom-up on GL backends; flip so the image is upright.
#if defined(SOKOL_GLCORE) || defined(SOKOL_GLES3)
    const float uvTop = 1.0f, uvBottom = 0.0f;
#else
    const float uvTop = 0.0f, uvBottom = 1.0f;
#endif
    overlay_.image_quad(r->game_target_texture().view,
                        {vpMin, Vec2{vpMin.x + vpSize.x, vpMin.y}, vpMin + vpSize, Vec2{vpMin.x, vpMin.y + vpSize.y}},
                        {Vec2{0, uvTop}, Vec2{1, uvTop}, Vec2{1, uvBottom}, Vec2{0, uvBottom}}, Color::white());
    if (!stage) overlay_.clip(vpMin, vpMin + vpSize);
    vpImageMin_ = vpMin;
    vpImageSize_ = vpSize;
    const Vec2 pointer = sceneInput_.mouse;
    const bool hovered = pointed && pointer.x >= vpMin.x && pointer.y >= vpMin.y && pointer.x < vpMin.x + vpSize.x &&
                         pointer.y < vpMin.y + vpSize.y;
    if (!stage) vpDrawnFrame_ = uiFrame_;
    if (!stage && !aiCompare_.shown().empty()) {
        draw_ai_compare(imgMin, sz, hovered, vpFocused_);
        // The pointer's shape is applied as a frame starts: one more when it changes.
        if (sceneCursor_ != cursorWas) wake_in(0.0, "ai compare");
        vpHovered_ = false;  // the pointer and the tool keys are the comparison's
        vpFocused_ = false;
        return;
    }
    aiCompareDrag_ = -1;
    vpImageFrame_ = uiFrame_;
    vpHovered_ = hovered;
    if (stage) return;
    // The free camera first: while it has the mouse, the menu, the tools and the selection do not.
    const bool cameraOwns = view_camera_input(*r, imgMin, sz, hovered);
    const bool toolHover = hovered && !cameraOwns;
    viewport_context_menu(*r, vpMin, vpSize, hovered && !viewCam_.usedRight);
    // While the right button looks around, W A S D Q E fly: they are not the tools' keys.
    if (viewCam_.drag == ViewportCameraUi::Drag::Look) vpHovered_ = vpFocused_ = false;
    SceneOverlay& dl = overlay_;

    auto design_of = [&](Vec2 m) { return Vec2{(m.x - imgMin.x) / sz.x * tw, (m.y - imgMin.y) / sz.y * th}; };
    auto to_vp = [&](Vec2 d) { return Vec2{imgMin.x + d.x / tw * sz.x, imgMin.y + d.y / th * sz.y}; };
    World& w = world();
    // The camera of the picture, as what puts a world point on the editor's screen: read once for all that is drawn.
    // Clip space lands on the editor's screen by a scale and an offset (a low resolution picture sits inside the design
    // image), taken here from where the renderer puts two points of the world.
    SceneProjector camera;
    Entity eyeEntity = kNullEntity;
    {
        const CameraGeometry shown = r->view_geometry();
        eyeEntity = shown.entity;
        struct Landing {
            Vec2 clip, at;
        };
        auto landing = [&](Vec2 design) {
            Vec3 eye, ahead;
            r->view_screen_ray(design, eye, ahead, shown.entity);
            const Vec3 p = eye + ahead * 10.0f;
            const Vec4 c = shown.queryViewProj * Vec4{p, 1.0f};
            return Landing{{c.x / c.w, c.y / c.w}, to_vp(r->view_world_to_screen(p, shown.entity))};
        };
        const Landing a = landing({0, 0}), b = landing({tw, th});
        camera.viewProj = shown.queryViewProj;
        camera.half = {(b.at.x - a.at.x) / (b.clip.x - a.clip.x), (a.at.y - b.at.y) / (b.clip.y - a.clip.y)};
        camera.center = {a.at.x - a.clip.x * camera.half.x, a.at.y + a.clip.y * camera.half.y};
    }
    auto on_screen = [&](Vec3 p) { return camera.at(p); };
    auto project = [&](Entity e, Vec3 local) { return on_screen(w.world_matrix(e).transform_point(local)); };
    // A point from pick_outlines(): world xy (at the entity's depth) or a design pixel.
    auto outline_pt = [&](Vec2 p, bool screenSpace, float z) {
        return screenSpace ? to_vp(p) : on_screen(Vec3{p.x, p.y, z});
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
    // The project's scene files (tools/scene): their handles and brushes take the pointer, their shapes go over the
    // picture.
    ProjectScene* extras = projectWindows_ && projectWindows_->scene().any() ? &projectWindows_->scene() : nullptr;
    const SceneExtensionView extraView{camera, r, eyeEntity, vpMin, vpSize, {tw, th}, view_is_flat(), dpi};
    if (play_ != PlayState::Playing) {
        bool onHandle = false;
        if (extras && (extras->armed() || extras->holding())) {  // a brush of the project, or a held handle of one
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = extras->armed() ? extras->brush(extraView, toolHover) : extras->handles(extraView, false);
        } else if (bone_tools_active()) {  // a bone tool owns the clicks: no gizmo handles meanwhile
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = bone_tools_frame(*r, vpMin, vpSize, toolHover);
        } else if (
            voxel_tool_active()) {  // the voxel tool: the click adds, removes or paints cells of the open document
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = voxel_tool_frame(*r, vpMin, vpSize, toolHover);
        } else if (
            level_tool_active()) {  // the Level tool: the click picks, draws or drags the brushes of the open document
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = level_tool_frame(*r, vpMin, vpSize, toolHover);
        } else if (worldmap_tool_active()) {  // the World Map brush paints the painted map, and the terrain with it
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = worldmap_tool_frame(*r, vpMin, vpSize, toolHover);
        } else if (
            terrain_tool_active()) {  // so does a terrain brush: the click paints, it does not drag a handle or select
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = terrain_tool_frame(*r, vpMin, vpSize, toolHover);
        } else if (scene_paint_active()) {  // the model brush takes the clicks on its model
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = scene_paint_frame(*r, vpMin, vpSize, toolHover);
        } else if (foliage_tool_active()) {  // and the foliage brush: the click paints instances
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = foliage_tool_frame(*r, vpMin, vpSize, toolHover);
        } else if (tilemap_tool_active()) {  // and the tilemap tool: the click paints cells
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = tilemap_tool_frame(*r, vpMin, vpSize, toolHover);
        } else if (
            spline_tool_active()) {  // and the spline tool: the click drags a point or a handle, Ctrl+click inserts
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = spline_tool_frame(*r, vpMin, vpSize, toolHover);
        } else if (soft_tool_active()) {  // and the soft body tool: the click drags a point, Ctrl+click adds one
            gizmo_end_drag(false);
            joint_end_drag(false);
            canvas_end_drag(false);
            gizmoShapes_.clear();
            gizmoHover_ = {};
            onHandle = soft_tool_frame(*r, vpMin, vpSize, toolHover);
        } else {
            // A joint's handle wins over the gizmo's, but an anchor on the gizmo's centre square leaves it the click.
            const bool onCanvas = canvas_frame(*r, vpMin, vpSize, toolHover);  // a canvas' size handle wins over both
            const bool onJoint = joints_frame(*r, vpMin, vpSize, toolHover && !onCanvas);
            onHandle = gizmo_frame(*r, vpMin, vpSize, toolHover && !onJoint && !onCanvas) || onJoint || onCanvas;
            // The editor's own handles win over a project's, and those over picking.
            if (extras) onHandle = extras->handles(extraView, toolHover && !onHandle) || onHandle;
        }
        // A click on an entity selects it (Ctrl/Cmd toggles it, Shift adds it); a press on empty space starts a marquee, which a
        // release without a drag turns into the old "click on nothing" (clears the selection unless Ctrl or Shift is held).
        const SelectMods mods{sceneInput_.ctrl, sceneInput_.shift};
        if (toolHover && !onHandle && !gizmoDrag_.active && sceneInput_.clicked[0]) {
            const Entity hit = pick_at(design_of(sceneInput_.mouse));
            if (!hit.is_null()) {
                click_in_space(selection_, w.id_of(hit), mods);
            } else if (terrain_tool_active() || foliage_tool_active() || tilemap_tool_active() ||
                       worldmap_tool_active() || scene_paint_active()) {
                // A press that misses the terrain (the sky, off the edge) and every other entity keeps the terrain selected and its
                // tool on: the empty-space click would clear the selection, and the tool with it.
            } else {
                marquee_.pending = true;
                marquee_.active = false;
                marquee_.start = marquee_.now = sceneInput_.mouse;
                marquee_.mods = mods;
            }
        }
        if (marquee_.pending) {
            marquee_.now = sceneInput_.mouse;
            const float dx = marquee_.now.x - marquee_.start.x, dy = marquee_.now.y - marquee_.start.y;
            if (!marquee_.active && dx * dx + dy * dy > 16.0f)
                marquee_.active = true;  // 4 px: a click is not a marquee
            if (sceneInput_.cancelled() || gizmoDrag_.active) {
                marquee_ = Marquee{};
            } else if (sceneInput_.released[0]) {
                std::vector<std::string> hits;
                if (marquee_.active) hits = marquee_hits(design_of(marquee_.start), design_of(marquee_.now));
                apply_marquee(selection_, hits, marquee_.mods);
                marquee_ = Marquee{};
            }
        }
        if (toolHover && gizmoHover_)
            sceneTipSays_ = std::string("Drag to ") + gizmo_mode_name(gizmoMode_) + " (hold Ctrl to snap, Esc cancels)";
        else if (toolHover && extras && extras->hovering())
            sceneTipSays_ = "Drag the handle (hold Ctrl to snap, Esc cancels)";
        else if (toolHover && !(extras && extras->armed()) && !marquee_.active && jointHover_.empty() && !canvasHover_ &&
                 !(onHandle && scene_paint_active()))  // (never over the brush)
            sceneTipSays_ =
                "Click: select (point at something for the AI)\nCtrl+click: add or remove one, Shift+click: "
                "add one\nDrag on empty space: select what the rectangle covers\nQ / W / E / R: select "
                "only, move, rotate, scale the selection\n"
                "Right drag: look (WASD flies), middle drag: pan, Alt+drag: orbit, wheel: zoom, F: frame";
    } else {
        marquee_ = Marquee{};
        gizmo_end_drag(false);
        joint_end_drag(false);
        canvas_end_drag(false);
        gizmoShapes_.clear();
        if (vpFocused_) dl.rect(vpMin, vpMin + vpSize, Color::rgba8(80, 220, 255), 2.0f);
    }

    // ---- overlays
    anim_update_onion(*r);
    anim_draw_onion(dl, *r);
    if (showColliders_) {
        // What a gizmo drag moves is read again alone, so that a drag costs no more in a large world.
        dragScratch_.clear();
        if (gizmoDrag_.active) {
            dragScratch_.push_back(w.find_by_id(gizmoDrag_.id));
            for (const GizmoDrag::Member& m : gizmoDrag_.members) dragScratch_.push_back(w.find_by_id(m.id));
        }
        const bool running = play_ != PlayState::Edit;
        worldLayer_.update(w, running ? &engine_->physics() : nullptr, dragScratch_);
        const Vec2 drawnMin = stage ? dl.origin() : vpMin;
        const Vec2 drawnMax = stage ? dl.origin() + dl.size() : vpMin + vpSize;
        dl.kept(worldLayer_.picture(camera, dl.origin(), dl.scale(), drawnMin, drawnMax));
        if (worldLayer_.left_out()) {
            const Vec2 at{vpMin.x + 8.0f, vpMin.y + vpSize.y - 8.0f - dl.text_height()};
            constexpr const char* kNote = "Colliders: too many in view to draw them all. Zoom in to see the rest.";
            dl.rect_filled(at - Vec2{4, 2}, at + dl.text_size(kNote) + Vec2{4, 2}, Color::rgba8(20, 20, 22, 220), 3.0f);
            dl.text(at, Color::rgba8(255, 200, 60), kNote);
        }
    } else {
        worldLayer_.clear();
    }
    if (showNav_) {
        // Walkable cells of the NavMesh3D (docs/NAVIGATION.md). While the user drags something the previous cells are kept:
        // the mesh rebakes by itself when the colliders move and that is not wanted on every mouse move.
        if (!(sceneInput_.down[0] && play_ != PlayState::Playing)) {
            if (play_ != PlayState::Playing) engine_->physics().sync(w);
            navCells_ = engine_->physics().nav_cells(w, 20000);
            navLinks_ = engine_->physics().nav_links(w);
        }
        for (const NavCell& c : navCells_) {
            const float h = c.size * 0.5f;
            dl.quad_filled(on_screen(Vec3{c.center.x - h, c.center.y, c.center.z - h}),
                           on_screen(Vec3{c.center.x + h, c.center.y, c.center.z - h}),
                           on_screen(Vec3{c.center.x + h, c.center.y, c.center.z + h}),
                           on_screen(Vec3{c.center.x - h, c.center.y, c.center.z + h}),
                           c.blocked  ? Color::rgba8(255, 70, 60, 90)
                           : c.moving ? Color::rgba8(70, 170, 255, 110)
                                      : Color::rgba8(60, 220, 120, 70));
        }
        // Off-mesh links (NavLink3D): a line from the start to the end, with an arrowhead at the end of a one-way one;
        // grey when an end is not on walkable ground.
        {
            for (const NavLinkDraw& l : navLinks_) {
                const Vec2 a = on_screen(l.from), b = on_screen(l.to);
                const Color col = l.connected ? Color::rgba8(255, 220, 70, 230) : Color::rgba8(150, 150, 150, 200);
                dl.line(a, b, col, 2.0f);
                dl.circle_filled(a, 4.0f, col);
                dl.circle_filled(b, 4.0f, col);
                if (!l.bidirectional) {
                    const float dx = b.x - a.x, dy = b.y - a.y, len = std::max(std::hypot(dx, dy), 1.0f);
                    const float ux = dx / len, uy = dy / len;
                    dl.triangle_filled(b, Vec2{b.x - 10 * ux + 5 * uy, b.y - 10 * uy - 5 * ux},
                                       Vec2{b.x - 10 * ux - 5 * uy, b.y - 10 * uy + 5 * ux}, col);
                }
            }
        }
    }
    if (showProbes_) {
        Vec3 eye,
            forward;  // the camera's position and forward axis: a probe behind it projects mirrored, so it is not drawn
        r->view_screen_ray(Vec2{tw * 0.5f, th * 0.5f}, eye, forward);
        draw_probe_gizmos(dl, *r, eye, forward, on_screen);
    }
    {
        Vec3 eye, forward;
        r->view_screen_ray(Vec2{tw * 0.5f, th * 0.5f}, eye, forward);
        draw_motion_debug_overlay(dl, eye, forward, on_screen);
    }
    if (showColliders_) draw_vehicle_debug(dl, *r, vpMin, vpSize);
    draw_cells_overlay(dl, *r, on_screen);
    // Every selected entity is outlined: the primary (what the Inspector and the gizmo follow) in yellow, the others in orange.
    // selection_peek(): the set is read every frame, so it is not pruned here; an id that is gone is skipped.
    // The camera that draws the viewport centre: the one a billboard is turned toward and projected by.
    const Entity bbCam = r->view_camera_at(Vec2{tw * 0.5f, th * 0.5f});
    const CameraGeometry bbShown = r->view_geometry(nullptr, bbCam);
    const Vec3 bbEye = bbShown.position, bbForward = bbShown.forward;
    viewCam_.boxesOutlined = 0;
    auto draw_outline = [&](Entity sel, bool isPrimary) {
        const Color col = isPrimary ? Color::rgba8(255, 205, 60) : Color::rgba8(255, 135, 40, 235);
        if (const ReflectionProbe* rp = w.get<ReflectionProbe>(sel); rp) {
            // The region a reflection probe lights (boxOffset +- boxSize / 2 in the entity's axes, scale included, as the renderer
            // reads it): a thin cyan box, so the user sees which meshes the probe reaches.
            const Vec3 half{rp->boxSize.x * 0.5f, rp->boxSize.y * 0.5f, rp->boxSize.z * 0.5f};
            Vec2 c8[8];
            for (int i = 0; i < 8; ++i)
                c8[i] = project(sel, Vec3{rp->boxOffset.x + ((i & 1) ? half.x : -half.x),
                                          rp->boxOffset.y + ((i & 2) ? half.y : -half.y),
                                          rp->boxOffset.z + ((i & 4) ? half.z : -half.z)});
            static const int boxEdges[12][2] = {{0, 1}, {2, 3}, {4, 5}, {6, 7}, {0, 2}, {1, 3},
                                                {4, 6}, {5, 7}, {0, 4}, {1, 5}, {2, 6}, {3, 7}};
            for (auto& ed : boxEdges) dl.line(c8[ed[0]], c8[ed[1]], Color::rgba8(80, 200, 255, 220), 1.5f);
        }
        if (view_is_perspective()) {
            Vec3 eye, forward;
            r->view_screen_ray(Vec2{tw * 0.5f, th * 0.5f}, eye, forward);
            draw_xr_gizmo(dl, w, sel, eye, forward, on_screen);
        }
        if (w.has<RealtimeGI>(sel)) {
            Vec3 eye, forward;
            r->view_screen_ray(Vec2{tw * 0.5f, th * 0.5f}, eye, forward);
            draw_gi_gizmo(dl, *r, sel, eye, forward, on_screen);
        }
        if (showColliders_ && w.has<SpringBones>(sel)) {
            Vec3 eye, forward;
            r->view_screen_ray(Vec2{tw * 0.5f, th * 0.5f}, eye, forward);
            for (const SpringColliderShape& c : spring_bones_world_colliders(w, sel))
                draw_wire_collider(dl, c, eye, forward, Color::rgba8(190, 120, 255, 230), on_screen);
        }
        // What a click tests, outlined the same way: the mesh's box and the billboard quad (an entity with both gets both). The
        // camera is the one that draws the viewport centre, and a quad with a corner at or behind it has no outline (as in the marquee).
        bool outlined = false;
        if (w.has<MeshRenderer>(sel) || w.has<GeometryCache>(sel)) {
            outlined = true;
            ++viewCam_.boxesOutlined;
            Vec2 c8[8];
            Vec3 lo, hi;
            mesh_local_box(sel, lo, hi);
            for (int i = 0; i < 8; ++i)
                c8[i] = project(sel, Vec3{(i & 1) ? hi.x : lo.x, (i & 2) ? hi.y : lo.y, (i & 4) ? hi.z : lo.z});
            static const int edges[12][2] = {{0, 1}, {2, 3}, {4, 5}, {6, 7}, {0, 2}, {1, 3},
                                             {4, 6}, {5, 7}, {0, 4}, {1, 5}, {2, 6}, {3, 7}};
            for (auto& ed : edges) dl.line(c8[ed[0]], c8[ed[1]], col, 2.0f);
        }
        if (std::array<Vec3, 4> bbQuad;
            w.has<Billboard>(sel) && billboard_quad(w, sel, visual_measure(), billboard_view(bbShown), bbQuad)) {
            outlined = true;
            ++viewCam_.boxesOutlined;
            // A billboard sprite is outlined by the quad the renderer draws for the camera, and its origin by a dot.
            if (!bbShown.perspective || quad_in_front(bbQuad, bbEye, bbForward)) {
                Vec2 p[4];
                for (size_t i = 0; i < 4; ++i) p[i] = to_vp(r->view_world_to_screen(bbQuad[i], bbCam));
                dl.polyline(p, col, 2.0f, true);
                for (auto& q : p) dl.rect_filled(q - Vec2{3, 3}, q + Vec2{3, 3}, col);
                const Vec2 o = to_vp(r->view_world_to_screen(w.world_position(sel), bbCam));
                dl.circle_filled(o, 4.0f, Color::rgba8(255, 80, 60));
                dl.circle(o, 4.5f, Color::rgba8(0, 0, 0, 200));
            }
        }
        // A view head on to the XY plane also draws what is flat in an entity with a 3D side.
        const bool flat = view_is_flat();
        if (!outlined || flat) {
            // The engine's own footprint of the entity's visuals: one oriented box per visual (rotation and scale included),
            // and for a diamond also its tips. Screen-space (HUD) entities are outlined in design pixels.
            bool handle = false;
            const PickBounds b = flat ? flat_pick_bounds(w, sel, visual_measure(), handle) : bounds_of(sel);
            if (!b.valid) return;
            const Vec2 designSize{tw, th};
            const float z = w.world_position(sel).z;
            for (const PickOutline& o : pick_outlines(w, sel, b, designSize)) {
                Vec2 p[4], h[4];
                for (int i = 0; i < 4; ++i) {
                    p[i] = outline_pt(o.box[size_t(i)], o.screenSpace, z);
                    h[i] = outline_pt(o.hull[size_t(i)], o.screenSpace, z);
                }
                dl.polyline(p, col, 2.0f, true);
                if (o.hasHull) dl.polyline(h, Color{col.r, col.g, col.b, 150.0f / 255.0f}, 1.0f, true);
                for (auto& q : p) dl.rect_filled(q - Vec2{3, 3}, q + Vec2{3, 3}, col);
            }
            const Vec2 org = pick_origin(w, sel, b, designSize);
            const Vec2 o = outline_pt(org, b.screenSpace, z);
            dl.circle_filled(o, 4.0f, Color::rgba8(255, 80, 60));
            dl.circle(o, 4.5f, Color::rgba8(0, 0, 0, 200));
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
    // kite from each bone's origin to its tip, the selected bone in yellow (Panels > Bone tools draws and edits them).
    bone_.bonesDrawn = 0;
    if (showOverlay_ && !sel.is_null() && view_is_flat()) {  // the 2D view; a 3D camera does not show bones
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
            const Color col = b == sel ? Color::rgba8(255, 205, 60) : Color::rgba8(60, 220, 255, 220);
            const std::array<Vec2, 4> kite = bone_kite(bone_world_segment(w, b));
            Vec2 p[4];
            for (int i = 0; i < 4; ++i) p[i] = outline_pt(kite[size_t(i)], false, z);
            dl.polyline(p, col, 1.5f, true);
            dl.circle_filled(p[0], 3.5f, col);
            ++bone_.bonesDrawn;
        }
    }
    bone_tools_draw(dl, *r, vpMin, vpSize);
    terrain_tool_draw(dl, *r, vpMin, vpSize);
    scene_paint_draw(dl, *r, vpMin, vpSize);
    worldmap_tool_draw(dl, *r, vpMin, vpSize);
    foliage_tool_draw(dl, *r, vpMin, vpSize);
    voxel_tool_draw(dl, *r, vpMin, vpSize);
    level_tool_draw(dl, *r, vpMin, vpSize);
    level_guides_draw(dl, *r, vpMin, vpSize, hovered);
    tilemap_tool_draw(dl, *r, vpMin, vpSize);
    spline_tool_draw(dl, *r, vpMin, vpSize);
    soft_tool_draw(dl, *r, vpMin, vpSize);
    if (extras) extras->paint(dl, extraView, scene);  // under the gizmo, which wins where the two overlap
    gizmo_draw(dl);
    canvas_draw(dl, *r, vpMin, vpSize);
    joints_draw(dl, *r, vpMin,
                vpSize);  // over the gizmo: where the two overlap, the joint's handle is the one that takes
    if (marquee_.active) {
        const Vec2 a{marquee_.start.x, marquee_.start.y}, b{marquee_.now.x, marquee_.now.y};
        dl.rect_filled(a, b, Color::rgba8(80, 160, 255, 40));
        dl.rect(a, b, Color::rgba8(120, 190, 255, 230));
    }
    anim_draw_record_frame(dl, vpMin, vpSize);
    timeline_draw_overlay(dl, vpMin, vpSize);
    // The viewport's debug view (View button > Viewport view): its name in the bottom left corner (the counting views paint their own legend in
    // the top left one), with the note of the RGBA8 fallback.
    if (const DebugView shownView = viewport_view_shown(); shownView != DebugView::None) {
        const std::string label = viewport_view_label(shownView, r->debug_view_precision());
        const Vec2 ts = dl.text_size(label);
        const Vec2 p0{imgMin.x + 6, imgMin.y + sz.y - ts.y - 12};
        dl.rect_filled(p0, p0 + Vec2{ts.x + 10, ts.y + 6}, Color::rgba8(0, 0, 0, 170), 3.0f);
        dl.text(p0 + Vec2{5, 3}, Color::rgba8(255, 255, 255, 235), label);
    }
    // What the project's scene files have to say, in the top right corner.
    if (const std::string says = extras ? extras->hint() : std::string(); !says.empty()) {
        const float wrap = std::max(120.0f, vpSize.x * 0.6f);
        const Vec2 ts = dl.text_size(says, wrap);
        const Vec2 at{vpMin.x + vpSize.x - ts.x - 12.0f, vpMin.y + 9.0f};
        const toolui::Theme& theme = ui.theme();
        dl.rect_filled(at - Vec2{6, 4}, at + ts + Vec2{6, 4}, theme.color(toolui::ColorRole::Raised), 5.0f);
        dl.text(at, theme.color(toolui::ColorRole::Text), says, wrap);
    }

    update_scene_tooltip();
}

}  // namespace fa::editor
