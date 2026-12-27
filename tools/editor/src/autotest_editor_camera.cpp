// Autotest section CM: the viewport's own camera (editor_camera_ui.cpp, docs/editor/EDITOR_CAMERA.md). Turned on with the
// button over the picture, orbited with Alt+drag, looked from the top; an object the game's camera cannot see is clicked and
// framed; Play shows the game's camera and Stop gives the view back; "Put game camera here" is one Undo step. Nothing but that
// button changes the scene or marks it unsaved.
#include <cmath>
#include <memory>
#include <string>

#include "autotest_common.h"
#include "editor_camera_model.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "shell.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

namespace {

// A 3D scene: the game's camera looks down -Z at the front cube. The other cube is behind the camera, so only another view shows it.
const char* const kCameraScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cm_camera", "components": { "Transform": { "position": [0, 1, 8] },
        "Camera": { "projection": "perspective", "fov": 60, "primary": true } } },
    { "id": "cm_sun", "components": { "Transform": { "rotation": [-50, 30, 0] }, "Light": { "intensity": 0.8 } } },
    { "id": "cm_front", "components": { "Transform": { "position": [0, 0.5, 0] },
        "MeshRenderer": { "mesh": "cube", "color": [0.3, 0.6, 0.9, 1] } } },
    { "id": "cm_behind", "components": { "Transform": { "position": [3, 0.5, 14] },
        "MeshRenderer": { "mesh": "cube", "color": [0.9, 0.5, 0.2, 1] } } }
  ]
})";

// An isometric 2D game: its orthographic camera looks at an angle, so the picture is not head on to the sprites' plane.
const char* const kIsometricScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cm_camera", "components": { "Transform": { "position": [0, 10, 10], "rotation": [-45, 0, 0] },
        "Camera": { "projection": "orthographic", "orthoSize": 5, "primary": true } } },
    { "id": "cm_tile", "components": { "Transform": { "position": [1, 0, 2] },
        "Sprite": { "size": [1.5, 1.5], "color": [0.9, 0.4, 0.3, 1] } } },
    { "id": "cm_box", "components": { "Transform": { "position": [-2, 0, 0] },
        "MeshRenderer": { "mesh": "cube", "color": [0.3, 0.6, 0.9, 1] } } }
  ]
})";

struct CmState {
    Vec2 from{};
    EditorCamera kept;
    Json camera;
    std::size_t undo0 = 0;
};

}  // namespace

void Editor::at_section_CM(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto m = std::make_shared<CmState>();
    auto wait_until = [this, &step](std::function<bool()> cond, const char* what) {
        step(1, [this, cond, what] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
            atWaitWhat_ = what;
        });
    };
    auto press = [this, &step](int keyCode) {
        step(3, [this, keyCode] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, keyCode); });
        step(3, [this, keyCode] { inject_key(SAPP_EVENTTYPE_KEY_UP, keyCode); });
    };
    // Where a scene point is in the window, through whatever camera the viewport looks through.
    auto panel_of = [this](Vec3 point) {
        Renderer* r = engine_->renderer();
        const Vec2 d = r->view_world_to_screen(point);
        return Vec2{vpImageMin_.x + d.x / float(r->target_width()) * vpImageSize_.x,
                    vpImageMin_.y + d.y / float(r->target_height()) * vpImageSize_.y};
    };
    // The game camera's Transform and Camera as the scene holds them.
    auto game_json = [this]() {
        Json out = Json::object();
        const Entity e = world().find_by_id("cm_camera");
        if (e.is_null()) return out;
        if (const Transform* t = world().get<Transform>(e))
            out["transform"] = Json::array({t->position.x, t->position.y, t->position.z, t->rotation.x, t->rotation.y});
        if (const Camera* c = world().get<Camera>(e)) out["fov"] = c->fov;
        return out;
    };

    step(3, [this, project_file] {
        stop();
        write_file(project_file(scenePath_), kCameraScene);
        reload_scene_from_disk();
        select_id("");
        showViewport_ = true;
        viewCam_ = ViewportCameraUi{};
        viewCam_.settingsRead = true;  // the user's own setting stays out of the test
        dirty_ = false;
    });
    step(4, [this, m, game_json] {
        m->camera = game_json();
        m->undo0 = undo_depth();
        at_check(!viewCam_.free && engine_->renderer() && !engine_->renderer()->has_view(),
                 "the viewport starts on the game's camera");
        at_check(at_visible("viewport:camera") && at_visible("viewport:camera-menu"),
                 "the row over the picture says which camera is on");
    });

    // ---- the free camera, from where the game's camera is
    click("viewport:camera");
    step(4, [this] {
        at_check(viewCam_.free && engine_->renderer()->has_view(), "the button turns the free camera on");
        const DVec3 eye = viewCam_.camera.eye();
        at_check(std::fabs(eye.x) < 0.01 && std::fabs(eye.y - 1.0) < 0.01 && std::fabs(eye.z - 8.0) < 0.01,
                 "...starting where the game's camera stands");
        at_check(at_visible("viewport:camera-place"), "...and offers to put the game's camera where you look");
    });

    // ---- Alt+drag orbits
    step(2, [this, m] {
        m->kept = viewCam_.camera;
        m->from = Vec2{vpImageMin_.x + vpImageSize_.x * 0.3f, vpImageMin_.y + vpImageSize_.y * 0.3f};
        atMods_ = SAPP_MODIFIER_ALT;
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_LEFT_ALT);
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->from);
    });
    step(3, [this] { at_check(vpHovered_, "the mouse is over the viewport (no panel covers it)"); });
    step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, m->from); });
    step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{m->from.x + 40, m->from.y + 10}); });
    step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{m->from.x + 80, m->from.y + 20}); });
    step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, Vec2{m->from.x + 80, m->from.y + 20}); });
    step(3, [this] {
        atMods_ = 0;
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_ALT);
    });
    step(3, [this, m, game_json] {
        at_check(std::fabs(viewCam_.camera.yaw - m->kept.yaw) > 5.0f, "Alt+drag turns around the scene");
        at_check(game_json() == m->camera && !dirty() && undo_depth() == m->undo0,
                 "...without touching the game's camera, the undo history or the saved state");
        at_check(selection_peek().ids().empty(), "...and without selecting anything");
        at_check(fs::exists(camera_file_name(scenePath_)), "the place of the camera is kept under .factoria/");
    });

    // ---- a camera drag takes the keyboard from a text field
    click("tree:filter");
    step(4, [this, m] {
        const toolui::TextInputState typing = shell_->ui().text_input();  // the field is the toolkit's
        at_check(typing.wanted && typing.id.ends_with("/filter"), "the Hierarchy's search field has the keyboard");
        m->kept = viewCam_.camera;
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->from);
    });
    step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, m->from, 1); });
    step(3, [this] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_W); });
    step(12, [this] { inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_W); });
    step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, m->from, 1); });
    step(3, [this, m] {
        const DVec3 moved = viewCam_.camera.eye() - m->kept.eye();
        at_check(std::hypot(moved.x, std::hypot(moved.y, moved.z)) > 0.05 && !ImGui::GetIO().WantTextInput &&
                     !shell_->ui().text_input().wanted,
                 "a right drag started while a field is being typed in flies with W");
    });

    // ---- from the top, an object the game's camera cannot see is clicked and framed
    click("viewport:camera-menu");
    step(3, [] {});
    click("viewport:camera-Top");
    step(4, [this] {
        at_check(viewCam_.camera.preset() == CameraPreset::Top && !view_is_perspective(),
                 "View button > Top looks down");
    });
    click("viewport:camera-menu");
    step(3, [] {});
    click("viewport:camera-frame-scene");
    step(4, [this, m, panel_of] {
        at_check(!engine_->renderer()->in_front_of_camera(Vec3{3, 0.5f, 14}),
                 "the game's camera does not see the cube behind it");
        m->from = panel_of(Vec3{3, 1.0f, 14});
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->from);
    });
    step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, m->from); });
    step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, m->from); });
    step(3, [this] {
        at_check(selection_peek().ids() == std::vector<std::string>{"cm_behind"},
                 "a click in the free view picks what that view shows");
    });
    press(SAPP_KEYCODE_F);
    step(3, [this, m] {
        const DVec3 at_ = viewCam_.camera.pivot;
        at_check(std::fabs(at_.x - 3.0) < 0.05 && std::fabs(at_.z - 14.0) < 0.05, "F frames the selection");
        m->kept = viewCam_.camera;
    });
    snap("editor_free_camera.png");

    // ---- Play shows the game's camera; Stop gives the view back
    step(2, [this] { play(); });
    wait_until([this] { return play_ == PlayState::Playing; }, "Play");
    step(6, [this] {
        at_check(!engine_->renderer()->has_view(), "Play looks through the game's camera");
        pause();
    });
    step(6, [this] {
        at_check(!engine_->renderer()->has_view(), "...paused too");
        stop();
    });
    step(8, [this, m, game_json] {
        const DVec3 a = viewCam_.camera.pivot, b = m->kept.pivot;
        at_check(viewCam_.free && engine_->renderer()->has_view() && a.x == b.x && a.y == b.y && a.z == b.z &&
                     viewCam_.camera.halfHeight == m->kept.halfHeight,
                 "Stop gives the free camera back where it was");
        at_check(game_json() == m->camera, "...and the game's camera is where it was");
        select_id("");
        // The lens changes after the free camera was made: the button must not bring the old one back.
        if (Camera* c = world().get<Camera>(world().find_by_id("cm_camera"))) c->fov = 40.0f;
        m->camera = game_json();
        dirty_ = false;
        m->undo0 = undo_depth();
    });

    // ---- Put game camera here: one Undo step
    click("viewport:camera-menu");
    step(3, [] {});
    click("viewport:camera-Perspective");
    step(4, [this] { at_check(view_is_perspective(), "View button > Perspective"); });
    click("viewport:camera-place");
    step(4, [this, m, game_json] {
        at_check(undo_depth() == m->undo0 + 1, "Put game camera here is ONE undo step");
        at_check(dirty(), "...that changes the scene");
        at_check(game_json() != m->camera, "...moving the game's camera");
        const DVec3 eye = viewCam_.camera.eye();
        const Vec3 at_ = world().world_position(world().find_by_id("cm_camera"));
        at_check(std::fabs(double(at_.x) - eye.x) < 0.01 && std::fabs(double(at_.y) - eye.y) < 0.01 &&
                     std::fabs(double(at_.z) - eye.z) < 0.01,
                 "...to where the view looks from");
        const Camera* c = world().get<Camera>(world().find_by_id("cm_camera"));
        at_check(c && c->fov == 40.0f && viewCam_.camera.fov == 40.0f, "...and leaves its field of view alone");
        undo();
    });
    step(4, [this, m, game_json] {
        at_check(game_json() == m->camera && undo_depth() == m->undo0, "one Undo takes it back");
    });

    // ---- a 3D scene from the front and from the top: the meshes are clicked, marqueed and outlined
    for (const char* view : {"viewport:camera-Front", "viewport:camera-Top"}) {
        const bool top = std::string(view) == "viewport:camera-Top";
        click("viewport:camera-menu");
        step(3, [] {});
        click(view);
        step(3, [] {});
        click("viewport:camera-menu");
        step(3, [] {});
        click("viewport:camera-frame-scene");
        step(4, [this, m, panel_of] {
            select_id("");
            m->from = panel_of(Vec3{0, 0.5f, 0});
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->from);
        });
        step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, m->from); });
        step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, m->from); });
        step(3, [this, top] {
            at_check(selection_peek().ids() == std::vector<std::string>{"cm_front"},
                     std::string("a click on a mesh picks it, seen from the ") + (top ? "top" : "front"));
            at_check(viewCam_.boxesOutlined == 1, "...and its box is outlined");
            select_id("");
        });
        // A rectangle around the front cube, started on empty space.
        auto corner = [panel_of, top](float side) {
            return panel_of(top ? Vec3{side, 0.5f, side} : Vec3{side, 0.5f + side, 0});
        };
        step(3, [this, m, corner] {
            m->from = corner(-0.9f);
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->from);
        });
        step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, m->from); });
        step(3, [this, corner] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, corner(0.9f)); });
        step(3, [this, corner] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, corner(0.9f)); });
        step(3, [this, top] {
            at_check(selection_peek().ids() == std::vector<std::string>{"cm_front"},
                     std::string("a marquee around a mesh selects it, seen from the ") + (top ? "top" : "front"));
            select_id("");
        });
    }

    // ---- back to the game's camera, and to the fixture the other sections expect
    click("viewport:camera");
    step(4, [this] {
        at_check(!viewCam_.free && !engine_->renderer()->has_view(), "the button goes back to the game's camera");
    });

    // ---- an orthographic game camera at an angle: sprites are clicked in their own plane, meshes along the ray
    step(3, [this, project_file] {
        write_file(project_file(scenePath_), kIsometricScene);
        reload_scene_from_disk();
        select_id("");
    });
    struct Tilted {
        const char* id;
        Vec3 at;
    };
    for (const Tilted& want : {Tilted{"cm_tile", {1, 0, 2}}, Tilted{"cm_box", {-2, 0, 0}}}) {
        step(4, [this, m, panel_of, want] {
            m->from = panel_of(want.at);
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->from);
        });
        step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, m->from); });
        step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, m->from); });
        step(3, [this, want] {
            at_check(!view_is_flat() && !view_is_perspective() &&
                         selection_peek().ids() == std::vector<std::string>{want.id},
                     std::string("an isometric camera: a click picks ") + want.id);
            select_id("");
        });
    }
    step(3, [this, project_file] {
        stop();
        write_file(project_file(scenePath_), kFixtureScene);
        reload_scene_from_disk();
        select_id("");
        viewCam_ = ViewportCameraUi{};
        viewCam_.settingsRead = true;
    });
}

}  // namespace fa::editor
