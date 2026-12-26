// The viewport's own camera (docs/editor/EDITOR_CAMERA.md): while the scene is edited the viewport can look from another place than the
// game's camera. The scene is never changed to do it: the renderer is given the view (Renderer::set_view), and everything the
// editor asks of the picture goes through the renderer's view_* queries. The one thing here that edits the scene is "Put game
// camera here".
#include <cmath>
#include <functional>

#include "editor_internal.h"
#include "fa/scene/camera_query.h"
#include "fa/scene/follow_camera.h"
#include "imgui_internal.h"  // ClearActiveID

namespace fa::editor {

namespace {

constexpr float kDragPixels = 4.0f;  // a right click that moves less is a click: it opens the menu

std::string input_settings_file() {
    const std::string dir = user_config_dir();
    return dir.empty() ? std::string() : fs::path_to_utf8(fs::path_from_utf8(dir) / "editor_view.json");
}

}  // namespace

Entity Editor::game_camera() {
    if (!engine_) return kNullEntity;
    const std::vector<Entity> found = rendering_cameras(world());
    return found.empty() ? kNullEntity : found.front();
}

// "Is this a 2D scene?" is a question about the game's camera, whatever the viewport looks through (view_is_perspective).
bool Editor::scene_is_2d() {
    if (!engine_) return true;
    const Entity game = game_camera();
    if (const Camera* c = game.is_null() ? nullptr : world().get<Camera>(game))
        return c->projection == Projection::Orthographic;
    bool meshes = false;
    world().each<MeshRenderer>([&](Entity, MeshRenderer&) { meshes = true; });
    return !meshes;
}

bool Editor::view_is_flat() {
    Renderer* r = engine_ ? engine_->renderer() : nullptr;
    if (!r || !r->initialized()) return scene_is_2d();
    const CameraGeometry g = r->view_geometry();
    return !g.perspective && g.forward.z < -0.999f;
}

bool Editor::view_is_perspective() {
    Renderer* r = engine_ ? engine_->renderer() : nullptr;
    return r && r->initialized() && r->view_geometry().perspective;
}

// The place the game's camera looks from, as a camera of the editor.
EditorCamera Editor::view_camera_of_game(Renderer& r) {
    const float tw = float(r.target_width()), th = float(r.target_height());
    const Entity game = game_camera();
    const Camera* c = game.is_null() ? nullptr : world().get<Camera>(game);
    EditorCamera out;
    if (!c) {
        out = scene_is_2d() ? EditorCamera::from_orthographic({}, {0, 0, -1}, double(th) * 0.5)
                            : EditorCamera::from_perspective({0, 5, 10}, {0, -0.45f, -1}, 60.0f, 11.0);
    } else {
        const Mat4 m = world().world_matrix(game);
        const Vec3 local = m.transform_point(Vec3{0, 0, 0});
        const Vec3 forward = normalize(m.transform_dir(Vec3{0, 0, -1}));
        // How far the camera looks: to the middle of what the scene holds, when that is in front of it.
        double range = 10.0;
        DVec3 lo, hi;
        if (view_bounds(world().entities(), false, lo, hi)) {
            const DVec3 eye = world().to_absolute(local);
            const DVec3 to{(lo.x + hi.x) * 0.5 - eye.x, (lo.y + hi.y) * 0.5 - eye.y, (lo.z + hi.z) * 0.5 - eye.z};
            const double ahead = to.x * double(forward.x) + to.y * double(forward.y) + to.z * double(forward.z);
            if (ahead > 1.0) range = ahead;
        }
        if (c->projection == Projection::Orthographic) {
            // What the game shows (design scaling included), from the game's own rays: not the view's.
            Vec3 midAt, midDir, topAt, topDir;
            r.screen_ray(Vec2{tw * 0.5f, th * 0.5f}, midAt, midDir, game);
            r.screen_ray(Vec2{tw * 0.5f, 0.0f}, topAt, topDir, game);
            const Vec3 d = topAt - midAt;
            const double half = double(length(d - midDir * dot(d, midDir)));
            DVec3 pivot = world().to_absolute(midAt);
            if (std::fabs(forward.z + 1.0f) < 1e-3f)
                pivot.z = 0.0;  // a 2D camera: turn about the plane of the sprites
            else
                pivot = world().to_absolute(local + forward * float(range));
            out = EditorCamera::from_orthographic(pivot, forward, half > 0.0 ? half : double(th) * 0.5);
        } else {
            out = EditorCamera::from_perspective(world().to_absolute(local), forward, c->fov, range);
        }
    }
    out.speed = viewCam_.placed ? viewCam_.camera.speed
                                : std::clamp(float(out.distance) * 0.6f, EditorCamera::kMinSpeed, 200.0f);
    return out;
}

void Editor::view_camera_touched() {
    viewCam_.unsaved = true;
    viewCam_.changedAt = time_;
}

// A movement while the game's camera is on: the free camera starts from what is on screen.
void Editor::view_camera_begin_gesture(Renderer& r) {
    if (viewCam_.free) return;
    viewCam_.camera = view_camera_of_game(r);
    viewCam_.placed = true;
    viewCam_.free = true;
    ++viewCam_.cut;
}

void Editor::view_camera_set_free(bool on) {
    if (!engine_ || !engine_->renderer() || viewCam_.free == on) return;
    if (on && !viewCam_.placed) {
        viewCam_.camera = view_camera_of_game(*engine_->renderer());
        viewCam_.placed = true;
        view_camera_touched();
    }
    viewCam_.free = on;
    ++viewCam_.cut;
}

void Editor::view_camera_preset(CameraPreset preset) {
    if (!engine_ || !engine_->renderer()) return;
    view_camera_begin_gesture(*engine_->renderer());
    viewCam_.camera.set_preset(preset);
    ++viewCam_.cut;
    view_camera_touched();
}

// The box, in absolute coordinates, of what `entities` draw. `points` also counts where an entity that draws nothing is.
bool Editor::view_bounds(const std::vector<Entity>& entities, bool points, DVec3& lo, DVec3& hi) {
    World& w = world();
    bool any = false;
    auto add = [&](Vec3 p) {
        if (!std::isfinite(p.x) || !std::isfinite(p.y) || !std::isfinite(p.z)) return;
        const DVec3 a = w.to_absolute(p);
        if (!any) lo = hi = a;
        lo = {std::min(lo.x, a.x), std::min(lo.y, a.y), std::min(lo.z, a.z)};
        hi = {std::max(hi.x, a.x), std::max(hi.y, a.y), std::max(hi.z, a.z)};
        any = true;
    };
    Vec2 design{1280, 720};
    if (Renderer* r = engine_->renderer(); r && r->target_width() > 0)
        design = {float(r->target_width()), float(r->target_height())};
    for (Entity e : entities) {
        if (!w.alive(e) || !w.active_in_hierarchy(e) || w.info(e).streamedProxy) continue;
        if (w.has<MeshRenderer>(e) || w.has<GeometryCache>(e)) {
            Vec3 a, b;
            mesh_local_box(e, a, b);
            const Mat4 m = w.world_matrix(e);
            for (int i = 0; i < 8; ++i)
                add(m.transform_point(Vec3{(i & 1) ? b.x : a.x, (i & 2) ? b.y : a.y, (i & 4) ? b.z : a.z}));
            continue;
        }
        const PickBounds pb = bounds_of(e);
        if (pb.valid && pb.screenSpace) continue;  // a HUD item is not a place in the world
        const float z = w.world_position(e).z;
        if (pb.valid)
            for (const PickOutline& o : pick_outlines(w, e, pb, design))
                for (const Vec2 p : o.box) add(Vec3{p.x, p.y, z});
        else if (points && w.has<Transform>(e))
            add(w.world_position(e));
    }
    return any;
}

void Editor::view_camera_frame(bool selectionOnly) {
    Renderer* r = engine_ ? engine_->renderer() : nullptr;
    if (!r || r->target_height() <= 0 || play_ != PlayState::Edit) return;
    World& w = world();
    std::vector<Entity> chosen;
    std::function<void(Entity)> collect = [&](Entity e) {
        chosen.push_back(e);
        for (Entity child : w.children(e)) collect(child);
    };
    if (selectionOnly)
        for (const std::string& id : selection_peek().ids())
            if (const Entity e = w.find_by_id(id); !e.is_null()) collect(e);
    const bool whole = chosen.empty();
    if (whole) chosen = w.entities();
    DVec3 lo, hi;
    if (!view_bounds(chosen, !whole, lo, hi) && !view_bounds(chosen, true, lo, hi)) return;
    view_camera_begin_gesture(*r);
    // A thing with no size (an empty entity) is framed at a readable distance, not from on top of it.
    const double least = scene_is_2d() ? std::max(8.0, double(view_camera_of_game(*r).halfHeight) * 0.15) : 0.5;
    viewCam_.camera.frame(lo, hi, float(r->target_width()) / float(r->target_height()), least);
    ++viewCam_.cut;
    view_camera_touched();
}

// The game's camera takes the place and the angle the viewport looks from: one Undo step.
bool Editor::view_camera_place_game() {
    Renderer* r = engine_ ? engine_->renderer() : nullptr;
    if (!r || play_ != PlayState::Edit || !viewCam_.free) return false;
    World& w = world();
    Entity game = game_camera();
    if (game.is_null())
        w.each<Camera>([&](Entity e, Camera& c) {
            if (game.is_null() && c.renderTarget.empty()) game = e;
        });
    if (game.is_null()) {
        notify("The scene has no camera to move. Add one (Hierarchy: create an empty entity, then Add Component > "
               "Camera) and try again.",
               1);
        return false;
    }
    const Camera camera = *w.get<Camera>(game);
    const EditorCamera& view = viewCam_.camera;
    const bool ortho = camera.projection == Projection::Orthographic;
    DVec3 eye = view.eye();
    if (ortho) {
        if (!view.orthographic) {
            notify("The game's camera is orthographic: choose Front, Side or Top before putting it here.", 1);
            return false;
        }
        // An orthographic camera shows the same from anywhere along its axis: keep how far it stood from the pivot's plane, so
        // that nothing falls outside its depth range.
        const Vec3 forward = view.forward();
        const DVec3 was = w.absolute_position(game);
        const double back = (view.pivot.x - was.x) * double(forward.x) + (view.pivot.y - was.y) * double(forward.y) +
                            (view.pivot.z - was.z) * double(forward.z);
        const double keep = std::clamp(back, -900.0, 900.0);
        eye = {view.pivot.x - double(forward.x) * keep, view.pivot.y - double(forward.y) * keep,
               view.pivot.z - double(forward.z) * keep};
    } else if (view.orthographic) {
        notify("The game's camera is a perspective one: choose Perspective before putting it here.", 1);
        return false;
    }
    Vec3 position = w.to_local(eye);
    Quat turn = view.rotation();
    if (const Entity parent = w.parent(game); !parent.is_null()) {
        Quat above{};
        for (Entity p = parent; !p.is_null(); p = w.parent(p))
            if (const Transform* t = w.get<Transform>(p)) above = Quat::from_euler_deg(t->rotation) * above;
        position = w.world_matrix(parent).inverse().transform_point(position);
        turn = above.conjugate() * turn;
    }
    const Vec3 angles = turn.to_euler_deg();
    auto round4 = [](float v) { return std::round(double(v) * 10000.0) / 10000.0; };
    const std::string id = w.id_of(game);
    const std::string key = "view-camera-place:" + std::to_string(++viewCam_.placeEdits);
    const Json transform = Json::object(
        {{"id", id},
         {"component", "Transform"},
         {"fields",
          Json::object({{"position", Json::array({round4(position.x), round4(position.y), round4(position.z)})},
                        {"rotation", Json::array({round4(angles.x), round4(angles.y), round4(angles.z)})}})}});
    // Only an orthographic size is ever written, and only when the view shows another one (orthoSize 0, the design
    // resolution, stays 0 otherwise). The perspective fov is the game camera's already (view_camera_sync).
    Json lens = Json::object();
    if (ortho) {
        const double shown = view_camera_of_game(*r).halfHeight;
        if (std::fabs(view.halfHeight - shown) > shown * 0.001)
            lens["orthoSize"] = std::round(view.halfHeight * 1000.0) / 1000.0;
    }
    std::string error;
    CommandResult moved = edit_command(key, "scene.set_component", transform, &error);
    if (moved.ok && !lens.empty())
        moved = edit_command(key, "scene.set_component",
                             Json::object({{"id", id}, {"component", "Camera"}, {"fields", lens}}), &error);
    if (!moved.ok) {
        notify("The game's camera could not be moved: " + error, 2);
        return false;
    }
    if (w.has<FollowCamera>(game))
        notify("The camera follows a target (FollowCamera): when you Play it moves back to it.", 1);
    else
        notify("The game's camera is where you are looking. Undo takes it back.");
    return true;
}

void Editor::view_camera_save() {
    ViewportCameraUi& v = viewCam_;
    if (!v.unsaved) return;
    v.unsaved = false;
    if (!v.placed || v.project != projectDir_) return;
    const std::string file = camera_file_name(v.scene);
    if (file.empty()) return;
    if (const Result<void> wrote = fs::write_text(file, v.camera.to_json().dump(2) + "\n"); !wrote.ok())
        FA_WARN("editor", "the viewport camera's place could not be saved to {}: {}", file, wrote.error().message);
}

// The open scene changed: the place of the one before is written, and this one's is read.
void Editor::view_camera_follow_scene() {
    ViewportCameraUi& v = viewCam_;
    if (v.project == projectDir_ && v.scene == scenePath_) return;
    view_camera_save();
    const float speed = v.camera.speed;
    v.project = projectDir_;
    v.scene = scenePath_;
    v.camera = EditorCamera{};
    v.camera.speed = speed;
    v.free = v.placed = v.unsaved = false;
    v.drag = ViewportCameraUi::Drag::None;
    const std::string file = camera_file_name(v.scene);
    if (file.empty() || !fs::exists(file)) return;
    const Result<std::string> text = fs::read_text(file);
    const Json json = text.ok() ? parse_json_lenient(*text) : Json(Json::value_t::discarded);
    std::string why = "it is not valid JSON";
    if (!json.is_discarded() && EditorCamera::from_json(json, v.camera, &why))
        v.placed = true;
    else
        FA_WARN("editor", "ignored the saved viewport camera {}: {}", file, why);
}

// Before the engine draws the viewport's frame: the view it draws with, or none (the game's camera: always while playing).
void Editor::view_camera_sync() {
    Renderer* r = engine_ ? engine_->renderer() : nullptr;
    if (!r) return;
    ViewportCameraUi& v = viewCam_;
    if (!v.settingsRead) {
        v.settingsRead = true;
        if (const std::string file = input_settings_file(); !autotest_ && !file.empty() && fs::exists(file))
            if (const Result<std::string> text = fs::read_text(file); text.ok()) {
                const Json json = parse_json_lenient(*text);
                if (json.is_object() && json.contains("trackpad") && json["trackpad"].is_boolean())
                    v.trackpad = json["trackpad"].get<bool>();
            }
    }
    if (play_ == PlayState::Edit) view_camera_follow_scene();
    if (play_ != PlayState::Edit || !v.free) {
        r->set_view(std::nullopt);
        return;
    }
    // The free camera has no control of its own for the field of view or the far plane: a perspective fov follows the game
    // camera's (the saved one is for a scene without such a camera), and the view reaches at least as far as it does.
    const Entity game = game_camera();
    const Camera* c = game.is_null() ? nullptr : world().get<Camera>(game);
    if (c && c->projection == Projection::Perspective) v.camera.fov = c->fov;
    ViewCamera view = v.camera.view();
    if (c) view.farPlane = std::max(view.farPlane, c->farPlane);
    view.hud = v.hud;
    view.cut = v.cut;
    r->set_view(view);
}

void Editor::view_camera_set_trackpad(bool on) {
    viewCam_.trackpad = on;
    const std::string file = input_settings_file();
    if (autotest_ || file.empty()) return;  // the autotest never touches the user's files
    std::error_code ec;
    std::filesystem::create_directories(fs::path_from_utf8(file).parent_path(), ec);
    if (const Result<void> wrote = fs::write_text(file, Json::object({{"trackpad", on}}).dump(2) + "\n"); !wrote.ok())
        notify("Cannot save this setting: " + wrote.error().message, 1);
}

// The mouse and the keys of the viewport that move the camera. True while the camera owns the mouse: no tool, gizmo or
// selection gets the click then.
bool Editor::view_camera_input(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered, bool over) {
    ViewportCameraUi& v = viewCam_;
    using Drag = ViewportCameraUi::Drag;
    if (play_ != PlayState::Edit) {
        v.drag = Drag::None;
        return false;
    }
    const ImGuiIO& io = ImGui::GetIO();
    const bool typing = io.WantTextInput;
    const bool popup = ImGui::IsPopupOpen(nullptr, ImGuiPopupFlags_AnyPopupId | ImGuiPopupFlags_AnyPopupLevel);
    const bool toolDrag =
        gizmoDrag_.active || level_.gesture.active || terrain_.stroke.active() || foliage_.stroke.active() ||
        tilemap_.stroke.active || voxel_.tool.active() || worldMap_.stroke.active() || spline_.drag.active ||
        softTool_.drag.active || marquee_.pending || jointDrag_.active || bone_.painting || bone_.ikDragging >= 0 ||
        modeler_.paintArmed || (modeler_.paint && modeler_.paint->stroking());  // Scene Paint and the Modeler's brush
    const bool flat = scene_is_2d();

    // Every right click starts over, wherever it was: the menu of the viewport asks whether this one moved the camera.
    if (ImGui::IsMouseClicked(ImGuiMouseButton_Right)) v.usedRight = false;

    // `over`: the mouse is on the picture, a text field with the focus or not (`hovered` is false while one has it).
    if (v.drag == Drag::None && over && !popup && !toolDrag) {
        // These tools give Alt+click a meaning of their own.
        const bool toolUsesAlt = voxel_tool_active() || tilemap_tool_active() || terrain_tool_active() ||
                                 spline_tool_active() || level_tool_active();
        Drag start = Drag::None;
        int button = 0;
        if (ImGui::IsMouseClicked(ImGuiMouseButton_Right)) {
            start = Drag::Look;
            button = ImGuiMouseButton_Right;
        } else if (ImGui::IsMouseClicked(ImGuiMouseButton_Middle)) {
            start = Drag::Pan;
            button = ImGuiMouseButton_Middle;
        } else if (ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
            if (ImGui::IsKeyDown(ImGuiKey_Space) && !typing)  // a space typed into a field is text
                start = Drag::Pan;
            else if (io.KeyAlt && !toolUsesAlt)
                start = flat ? Drag::Pan : Drag::Orbit;
            button = ImGuiMouseButton_Left;
        }
        if (start != Drag::None) {
            v.drag = start;
            v.button = button;
            v.pressX = io.MousePos.x;
            v.pressY = io.MousePos.y;
            v.moved = false;
            // The keys are the camera's from here on: a text field lets go of them.
            ImGui::ClearActiveID();
            ImGui::SetWindowFocus();
        }
    }

    const bool owns = v.drag != Drag::None;
    if (owns) {
        if (!ImGui::IsMouseDown(v.button)) {
            v.drag = Drag::None;
            view_camera_save();
            view_camera_rest();
        } else {
            const float fromPress = std::hypot(io.MousePos.x - v.pressX, io.MousePos.y - v.pressY);
            ImVec2 delta = io.MouseDelta;
            if (!v.moved && fromPress >= kDragPixels) {
                v.moved = true;
                delta = ImVec2(io.MousePos.x - v.pressX, io.MousePos.y - v.pressY);
            }
            if (v.drag == Drag::Look && !typing && !popup) {
                auto key = [](ImGuiKey k) { return ImGui::IsKeyDown(k) ? 1.0f : 0.0f; };
                const float ahead = key(ImGuiKey_W) - key(ImGuiKey_S);
                const float side = key(ImGuiKey_D) - key(ImGuiKey_A);
                const float rise = key(ImGuiKey_E) - key(ImGuiKey_Q);
                if (ahead != 0.0f || side != 0.0f || rise != 0.0f) {
                    view_camera_begin_gesture(r);
                    v.usedRight = true;
                    if (flat && v.camera.orthographic) {
                        // A 2D view flies flat: the keys move across the picture, at a picture and a half a second.
                        const float px = 1.5f * size.y * std::min(io.DeltaTime, 0.25f) * (io.KeyShift ? 4.0f : 1.0f);
                        v.camera.pan(-side * px, std::clamp(ahead + rise, -1.0f, 1.0f) * px, size.y);
                    } else {
                        v.camera.fly(ahead, side, rise, io.DeltaTime, io.KeyShift);
                    }
                    view_camera_touched();
                }
            }
            if (v.moved && (delta.x != 0.0f || delta.y != 0.0f)) {
                view_camera_begin_gesture(r);
                if (v.drag == Drag::Look) v.usedRight = true;
                if (v.drag == Drag::Pan || flat) {
                    v.camera.pan(delta.x, delta.y, size.y);
                } else if (v.drag == Drag::Look) {
                    v.camera.look(delta.x, delta.y);
                } else {
                    DVec3 lo, hi, center = v.camera.pivot;
                    std::vector<Entity> chosen;
                    for (const std::string& id : selection_peek().ids())
                        if (const Entity e = world().find_by_id(id); !e.is_null()) chosen.push_back(e);
                    if (view_bounds(chosen, true, lo, hi))
                        center = {(lo.x + hi.x) * 0.5, (lo.y + hi.y) * 0.5, (lo.z + hi.z) * 0.5};
                    v.camera.orbit(delta.x, delta.y, center);
                }
                view_camera_touched();
            }
        }
    }

    // The wheel and the trackpad's two fingers.
    if (hovered && !popup && !toolDrag && (io.MouseWheel != 0.0f || io.MouseWheelH != 0.0f) && size.x >= 1.0f &&
        size.y >= 1.0f) {
        if (v.drag == Drag::Look) {
            v.camera.change_speed(io.MouseWheel);
            v.usedRight = true;
            view_camera_touched();
        } else if (v.trackpad && !io.KeyCtrl && !io.KeySuper) {
            view_camera_begin_gesture(r);
            v.camera.pan(io.MouseWheelH * 30.0f, io.MouseWheel * 30.0f, size.y);
            view_camera_touched();
        } else if (io.MouseWheel != 0.0f) {
            view_camera_begin_gesture(r);
            v.camera.zoom_at(io.MouseWheel, (io.MousePos.x - imgMin.x) / size.x * 2.0f - 1.0f,
                             1.0f - (io.MousePos.y - imgMin.y) / size.y * 2.0f, size.x / size.y);
            view_camera_touched();
        }
    }

    if ((hovered || vpFocused_) && !typing && !popup && !toolDrag && !io.KeyCtrl && !io.KeyAlt && !io.KeySuper &&
        !io.KeyShift && v.drag == Drag::None && ImGui::IsKeyPressed(ImGuiKey_F, false)) {
        view_camera_frame(true);
        view_camera_save();
        view_camera_rest();
    }
    // A scroll ends when nothing more came for half a second.
    if (v.unsaved && v.drag == Drag::None) {
        if (time_ - v.changedAt > 0.5) {
            view_camera_save();
            view_camera_rest();
        } else {
            wake_in(0.51 - (time_ - v.changedAt), "camera save");
        }
    }
    return owns;
}

// A movement ended: with "Follow the view" on (World Cells panel), the cells around it are loaded.
void Editor::view_camera_rest() {
    if (!viewCam_.free || !cellsUi_.follow || !cells_.has_index()) return;
    std::string message;
    cells_load_around_view(&message);
}

// The row over the picture: which camera is on, and the camera's actions.
void Editor::view_camera_bar() {
    ViewportCameraUi& v = viewCam_;
    const bool editing = play_ == PlayState::Edit;
    ImGui::SetCursorPos(ImVec2(ImGui::GetCursorPosX() + 4.0f, ImGui::GetCursorPosY() + 2.0f));
    const bool on = editing && v.free;
    ImGui::BeginDisabled(!editing);
    if (on) ImGui::PushStyleColor(ImGuiCol_Button, ImVec4(0.62f, 0.45f, 0.10f, 1.0f));
    if (ImGui::SmallButton(on ? "Free camera###view_camera" : "Game camera###view_camera"))
        view_camera_set_free(!v.free);
    if (on) ImGui::PopStyleColor();
    at_track("viewport:camera");
    ImGui::EndDisabled();
    ImGui::SetItemTooltip(
        "%s",
        !editing ? "Play, paused too, always shows the game's camera. Stop gives the free camera back."
        : v.free
            ? "You are looking through the editor's own camera. Click to go back to the game's."
            : "You are looking through the game's camera. Click for the editor's own, or just move:\n"
              "right drag looks (WASD and Q/E fly, Shift faster, wheel sets the speed), middle drag or Space+drag\n"
              "pans, Alt+drag orbits, the wheel zooms at the pointer, F frames the selection.");
    if (on) {
        fit_same_line("Put game camera here");
        if (ImGui::SmallButton("Put game camera here")) view_camera_place_game();
        at_track("viewport:camera-place");
        const Entity game = game_camera();
        ImGui::SetItemTooltip("Move the game's camera to where you are looking (one Undo step)%s",
                              !game.is_null() && world().has<FollowCamera>(game)
                                  ? ".\nIt has a FollowCamera: when you Play it moves back to its target."
                                  : "");
    }
    if (!editing) return;
    fit_same_line("View");
    if (ImGui::SmallButton("View###view_camera_menu_button")) ImGui::OpenPopup("##view_camera_menu");
    at_track("viewport:camera-menu");
    ImGui::SetItemTooltip("Front, side, top, perspective, framing and what the free camera draws");
    if (!ImGui::BeginPopup("##view_camera_menu")) return;
    if (!scene_is_2d()) {
        for (CameraPreset p : {CameraPreset::Perspective, CameraPreset::Front, CameraPreset::Side, CameraPreset::Top}) {
            if (ImGui::MenuItem(preset_name(p), nullptr, v.free && v.camera.preset() == p)) view_camera_preset(p);
            at_track((std::string("viewport:camera-") + preset_name(p)).c_str());
        }
        ImGui::Separator();
    }
    if (ImGui::MenuItem("Frame selection", "F", false, !selection_peek().ids().empty())) view_camera_frame(true);
    if (ImGui::MenuItem("Frame scene")) view_camera_frame(false);
    at_track("viewport:camera-frame-scene");
    ImGui::Separator();
    if (ImGui::MenuItem("Game HUD over the free camera", nullptr, v.hud)) v.hud = !v.hud;
    ImGui::SetItemTooltip("The HUD is drawn flat over the free view, or left out");
    if (ImGui::MenuItem("Two-finger scroll pans (trackpad)", nullptr, v.trackpad))
        view_camera_set_trackpad(!v.trackpad);
    ImGui::SetItemTooltip("Scroll pans the view and Ctrl+scroll zooms. Off: the scroll wheel zooms.");
    ImGui::EndPopup();
}

}  // namespace fa::editor
