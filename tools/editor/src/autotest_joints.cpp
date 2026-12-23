// Autotest section J3: the 3D joints of the viewport (viewport_joints.cpp). The mouse is injected over the handles of a
// selected joint: a drag of a hinge's upper limit writes upperLimit and nothing else in ONE undo step, snaps with Ctrl,
// Esc leaves no step; the anchor, a ball's cone and a slider's stop drag too; View > Show joints draws every joint, a
// broken one is drawn as such, and while the game runs the joints are drawn without handles.
#include <cmath>
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

namespace {

const char* kHingeScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "j3_camera", "components": { "Transform": { "position": [0, 0, 6] },
        "Camera": { "projection": "perspective", "fov": 60, "primary": true } } },
    { "id": "j3_sun", "components": { "Transform": { "position": [0, 5, 0], "rotation": [-50, 30, 0] },
        "Light": { "intensity": 0.8 } } },
    { "id": "j3_door", "components": { "Transform": {}, "MeshRenderer": { "mesh": "cube" },
        "Collider3D": {}, "RigidBody3D": {},
        "Joint3D": { "type": "hinge", "axis": [0, 0, 1], "anchor": [-0.5, 0, 0.5], "useLimits": true,
                     "lowerLimit": -45, "upperLimit": 45 } } },
    { "id": "j3_broken", "components": { "Transform": { "position": [2, 1.5, 0] },
        "Joint3D": { "type": "ball" } } }
  ]
})";

const char* kBallScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "j3_camera", "components": { "Transform": { "position": [0, 0, 6] },
        "Camera": { "projection": "perspective", "fov": 60, "primary": true } } },
    { "id": "j3_ball", "components": { "Transform": {}, "Collider3D": {}, "RigidBody3D": {},
        "Joint3D": { "type": "ball", "axis": [0, 0, 1], "swingLimit": 30 } } }
  ]
})";

const char* kSliderScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "j3_camera", "components": { "Transform": { "position": [0, 0, 6] },
        "Camera": { "projection": "perspective", "fov": 60, "primary": true } } },
    { "id": "j3_slider", "components": { "Transform": {}, "Collider3D": {}, "RigidBody3D": {},
        "Joint3D": { "type": "slider", "axis": [1, 0, 0], "anchor": [0, 0, 0.6], "useLimits": true,
                     "lowerLimit": -0.5, "upperLimit": 0.5 } } }
  ]
})";

struct J3State {
    Vec2 grab{}, cur{}, pivot{};
    Joint3D before{};
    std::size_t undo0 = 0;
};

}  // namespace

void Editor::at_section_J3(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto m = std::make_shared<J3State>();
    auto joint_of = [this](const std::string& id) {
        const Entity e = world().find_by_id(id);
        const Joint3D* j = e.is_null() ? nullptr : world().get<Joint3D>(e);
        return j ? *j : Joint3D{};
    };
    auto wait_until = [this, &step](std::function<bool()> cond, const char* what) {
        step(1, [this, cond, what] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
            atWaitWhat_ = what;
        });
    };
    auto hold_ctrl = [this, &step](bool down) {
        step(2, [this, down] {
#if defined(__APPLE__)
            atMods_ = down ? SAPP_MODIFIER_SUPER : 0;  // Dear ImGui swaps Cmd and Ctrl on macOS: io.KeyCtrl is Cmd
            inject_key(down ? SAPP_EVENTTYPE_KEY_DOWN : SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_SUPER);
#else
            atMods_ = down ? SAPP_MODIFIER_CTRL : 0;
            inject_key(down ? SAPP_EVENTTYPE_KEY_DOWN : SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_CONTROL);
#endif
        });
    };
    auto open = [this, &step, project_file](const char* json, const char* id) {
        step(2, [this, project_file, json, id] {
            stop();
            write_file(project_file(scenePath_), json);
            reload_scene_from_disk();
            select_id(id);
            showJoints_ = false;
            gizmoMode_ = GizmoMode::Move;
            focus_window("###Viewport");
            dirty_ = false;
        });
        step(6, [this] {
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE,
                         Vec2{vpImageMin_.x + vpImageSize_.x * 0.5f, vpImageMin_.y + vpImageSize_.y * 0.2f});
        });
    };
    // Grab the handle and move the mouse in two steps to where `target` says, from the handle's and the pivot's places.
    auto drag_to = [this, &step, &wait_until, m](const std::string& handle, const std::string& pivot,
                                                 std::function<Vec2(Vec2, Vec2)> target) {
        step(2, [this, m, handle, pivot] {
            m->grab = m->cur = at_widget(handle);
            m->pivot = at_widget(pivot);
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->grab);
        });
        step(2, [this] { at_check(!jointHover_.empty(), "the joint handle is under the mouse"); });
        step(2, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, m->grab); });
        wait_until([this] { return jointDrag_.active; }, "the joint drag to start");
        for (const float t : {0.5f, 1.0f})
            step(3, [this, m, target, t] {
                const Vec2 to = target(m->grab, m->pivot);
                m->cur = Vec2{m->grab.x + (to.x - m->grab.x) * t, m->grab.y + (to.y - m->grab.y) * t};
                inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->cur);
            });
        wait_until([this] { return jointDrag_.wrote; }, "the joint drag to write");
    };
    auto release = [this, &step, &wait_until, m] {
        step(2, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, m->cur); });
        wait_until([this] { return !jointDrag_.active; }, "the joint drag to end");
        step(3, [] {});
    };
    auto remember = [this, &step, joint_of, m](const std::string& id) {
        step(3, [this, m, joint_of, id] {
            m->before = joint_of(id);
            m->undo0 = undo_depth();
        });
    };
    // Turn the handle about the pivot by `deg`, counterclockwise on screen: the positive way of an axis toward the camera.
    auto turned = [](float deg) {
        return [deg](Vec2 grab, Vec2 pivot) {
            const float cs = std::cos(radians(deg)), sn = std::sin(radians(deg));
            const float x = grab.x - pivot.x, y = grab.y - pivot.y;
            return Vec2{pivot.x + x * cs + y * sn, pivot.y - x * sn + y * cs};
        };
    };

    // ---- a hinge: the handles show, a drag of the upper limit is one undo step
    open(kHingeScene, "j3_door");
    step(3, [this] {
        at_check(at_visible("joint:j3_door:anchor") && at_visible("joint:j3_door:lower") &&
                     at_visible("joint:j3_door:upper"),
                 "a selected hinge shows its anchor and limit handles");
        at_check(!at_visible("joint:j3_door:connectedAnchor"), "no handle for the end that follows the anchor");
        at_check(!at_visible("jointdraw:j3_broken:problem"), "an unselected joint is not drawn");
    });
    remember("j3_door");
    drag_to("joint:j3_door:upper", "joint:j3_door:anchor", turned(30.0f));
    release();
    snap("editor_joint_hinge");
    step(3, [this, m, joint_of] {
        const Joint3D j = joint_of("j3_door");
        at_check(std::fabs(j.upperLimit - 75.0f) < 2.0f,
                 "dragging the upper limit 30 degrees round writes it (" + std::to_string(j.upperLimit) + ")");
        at_check(j.lowerLimit == m->before.lowerLimit && j.anchor == m->before.anchor &&
                     j.reference == m->before.reference,
                 "...and leaves the other limit, the anchor and the reference pose alone");
        at_check(undo_depth() == m->undo0 + 1, "...as one undo step");
        undo();
    });
    step(3, [this, joint_of] { at_check(joint_of("j3_door").upperLimit == 45.0f, "undo puts the limit back"); });

    // ---- Ctrl snaps to 15 degrees; Esc leaves neither a change nor a step
    remember("j3_door");
    hold_ctrl(true);
    drag_to("joint:j3_door:upper", "joint:j3_door:anchor", turned(20.0f));
    release();
    hold_ctrl(false);
    step(3, [this, joint_of] {
        const float v = joint_of("j3_door").upperLimit;
        at_check(v == 60.0f, "with Ctrl the limit snaps to 15 degrees (" + std::to_string(v) + ")");
        undo();
    });
    remember("j3_door");
    drag_to("joint:j3_door:lower", "joint:j3_door:anchor", turned(-30.0f));
    step(3, [this] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_ESCAPE); });
    step(3, [this] { inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_ESCAPE); });
    release();
    step(3, [this, m, joint_of] {
        at_check(joint_of("j3_door").lowerLimit == -45.0f && undo_depth() == m->undo0,
                 "Esc puts the limit back and leaves no undo step");
    });

    // ---- the anchor moves on the camera plane
    remember("j3_door");
    drag_to("joint:j3_door:anchor", "joint:j3_door:anchor",
            [](Vec2 grab, Vec2) { return Vec2{grab.x + 30.0f, grab.y - 20.0f}; });
    release();
    step(3, [this, m, joint_of] {
        const Vec3 a = joint_of("j3_door").anchor;
        at_check(a.x > m->before.anchor.x + 0.05f && a.y > m->before.anchor.y + 0.03f &&
                     std::fabs(a.z - m->before.anchor.z) < 1e-3f,
                 "dragging the anchor moves it right and up, at the same depth");
        at_check(undo_depth() == m->undo0 + 1, "...as one undo step");
        undo();
    });

    // ---- View > Show joints, a broken joint, and the running game
    step(3, [this] {
        showJoints_ = true;
        select_id("");
    });
    step(4, [this] {
        at_check(at_visible("jointdraw:j3_door") && at_visible("jointdraw:j3_broken:problem"),
                 "Show joints draws every joint, the one without a RigidBody3D as broken");
        at_check(!at_visible("joint:j3_door:upper"), "...with handles on the selection only");
        select_id("j3_door");
        play();
    });
    step(10, [this] {
        at_check(at_visible("jointdraw:j3_door") && !at_visible("joint:j3_door:upper"),
                 "while the game runs the joints are drawn, without handles");
        stop();
    });

    // ---- a ball's cone: dragging its handle outwards opens it
    open(kBallScene, "j3_ball");
    remember("j3_ball");
    drag_to("joint:j3_ball:swing", "joint:j3_ball:anchor", [](Vec2 grab, Vec2 pivot) {
        return Vec2{pivot.x + (grab.x - pivot.x) * 1.5f, pivot.y + (grab.y - pivot.y) * 1.5f};
    });
    release();
    snap("editor_joint_ball");
    step(3, [this, m, joint_of] {
        const Joint3D j = joint_of("j3_ball");
        at_check(j.swingLimit > 38.0f && j.swingLimit < 62.0f && j.swingLimit2 == 0.0f,
                 "the cone opens with its handle (" + std::to_string(j.swingLimit) + ")");
        at_check(undo_depth() == m->undo0 + 1, "...as one undo step");
        undo();
    });

    // ---- a slider's stop goes along its rail, as many meters as the mouse moved
    open(kSliderScene, "j3_slider");
    remember("j3_slider");
    drag_to("joint:j3_slider:upper", "joint:j3_slider:anchor",
            [](Vec2 grab, Vec2 pivot) { return Vec2{grab.x + (grab.x - pivot.x), grab.y}; });
    release();
    snap("editor_joint_slider");
    step(3, [this, m, joint_of] {
        const Joint3D j = joint_of("j3_slider");
        at_check(std::fabs(j.upperLimit - 1.0f) < 0.05f && j.lowerLimit == -0.5f,
                 "the stop goes where it is dragged (" + std::to_string(j.upperLimit) + ")");
        at_check(undo_depth() == m->undo0 + 1, "...as one undo step");
        undo();
    });
    step(3, [this] {
        showJoints_ = false;
        jointDrag_ = JointDrag{};
        select_id("");
    });
}

}  // namespace fa::editor
