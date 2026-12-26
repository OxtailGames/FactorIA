// Autotest section J3: the 3D joints of the viewport (viewport_joints.cpp). The mouse is injected over the handles of a
// selected joint: a drag of a hinge's upper limit writes upperLimit and nothing else in ONE undo step, snaps with Ctrl,
// Esc leaves no step; the anchor, a ball's cone and a slider's stop drag too; View button > Show joints draws every joint, a
// broken one is drawn as such, and while the game runs the joints are drawn without handles. Then: record mode's Esc takes
// the key back out of the clip, an anchor on the gizmo's centre square leaves it the click (Q drags it), Esc gives back the
// exact values (on a prefab instance too), a sheared parent, no handles with another tool on, and the sync of the joints
// runs only after a change and changes nothing.
#include <cmath>
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/physics/physics.h"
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

// An anchor that does not survive rounding, on an entity of its own and on a prefab instance.
const char* kDoorPrefab = R"({
  "format": "factoria.prefab/1",
  "entity": { "id": "door", "name": "Door", "components": { "Transform": {}, "Collider3D": {}, "RigidBody3D": {},
      "Joint3D": { "type": "hinge", "axis": [0, 0, 1], "anchor": [0.333333, 0.333333, 0.5] } } }
})";

const char* kExactScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "j3_camera", "components": { "Transform": { "position": [0, 0, 6] },
        "Camera": { "projection": "perspective", "fov": 60, "primary": true } } },
    { "id": "j3_plain", "components": { "Transform": { "position": [-1.5, 0, 0] }, "Collider3D": {}, "RigidBody3D": {},
        "Joint3D": { "type": "hinge", "axis": [0, 0, 1], "anchor": [0.333333, 0.333333, 0.5] } } },
    { "id": "j3_instance", "prefab": "prefabs/j3_door.prefab.json",
      "components": { "Transform": { "position": [1.5, 0, 0] } } }
  ]
})";

// A rotated child of a parent scaled unevenly: its world matrix is sheared.
const char* kShearScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "j3_camera", "components": { "Transform": { "position": [0, 0, 6] },
        "Camera": { "projection": "perspective", "fov": 60, "primary": true } } },
    { "id": "j3_parent", "components": { "Transform": { "scale": [2, 1, 1] } }, "children": [
      { "id": "j3_child", "components": { "Transform": { "rotation": [0, 0, 30] }, "Collider3D": {}, "RigidBody3D": {},
          "Joint3D": { "type": "ball", "anchor": [0.5, 0.5, 0.6] } } } ] }
  ]
})";

struct J3State {
    Vec2 grab{}, cur{}, pivot{};
    Joint3D before{};
    std::size_t undo0 = 0, redo0 = 0;
    std::uint64_t syncs = 0;
    std::string scene, clip;
    Vec3 position{};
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

    // ---- View button > Show joints, a broken joint, and the running game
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

    auto escape = [this, &step] {
        step(3, [this] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_ESCAPE); });
        step(3, [this] { inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_ESCAPE); });
    };
    auto hover = [this, &step, m](const std::string& handle) {
        step(2, [this, m, handle] {
            m->grab = m->cur = at_widget(handle);
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->grab);
        });
        step(3, [] {});
    };
    auto position_of = [this](const char* id) {
        const Transform* t = world().get<Transform>(world().find_by_id(id));
        return t ? t->position : Vec3{};
    };

    // ---- an anchor at the body's origin: Move and Scale keep the click on their centre square, Select drags the anchor
    open(kBallScene, "j3_ball");
    remember("j3_ball");
    hover("joint:j3_ball:anchor");
    step(2, [this, m, position_of] {
        at_check(jointHover_.empty() && gizmoHover_.kind == GizmoKind::MovePlane,
                 "in Move the gizmo's centre square keeps the click over an anchor at the origin");
        m->position = position_of("j3_ball");
    });
    step(2, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, m->grab); });
    wait_until([this] { return gizmoDrag_.active; }, "the gizmo drag to start");
    step(3, [this, m] {
        m->cur = Vec2{m->grab.x + 40.0f, m->grab.y - 30.0f};
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->cur);
    });
    wait_until([this] { return gizmoDrag_.wrote; }, "the gizmo drag to write");
    step(2, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, m->cur); });
    wait_until([this] { return !gizmoDrag_.active; }, "the gizmo drag to end");
    step(3, [this, m, joint_of, position_of] {
        at_check(position_of("j3_ball").x > m->position.x + 0.1f && joint_of("j3_ball").anchor == m->before.anchor,
                 "...so the drag moves the body and leaves the anchor");
        undo();
        gizmoMode_ = GizmoMode::Scale;
    });
    hover("joint:j3_ball:anchor");
    step(2, [this] {
        at_check(jointHover_.empty() && gizmoHover_.kind == GizmoKind::ScaleAll, "Scale keeps its centre square too");
        gizmoMode_ = GizmoMode::Select;
    });
    remember("j3_ball");
    drag_to("joint:j3_ball:anchor", "joint:j3_ball:anchor",
            [](Vec2 grab, Vec2) { return Vec2{grab.x + 40.0f, grab.y - 30.0f}; });
    release();
    step(3, [this, m, joint_of] {
        const Vec3 a = joint_of("j3_ball").anchor;
        at_check(a.x > 0.1f && a.y > 0.1f && undo_depth() == m->undo0 + 1, "in Select the same anchor is dragged");
        undo();
        gizmoMode_ = GizmoMode::Move;
    });

    // ---- record mode: a limit drag writes a clip key; Esc takes it out of the clip and leaves no step
    step(2, [this, project_file] {
        stop();
        std::string scene = kHingeScene;
        const std::string body = "\"Collider3D\": {}, \"RigidBody3D\": {},";
        scene.insert(scene.find(body), "\"Animator\": {}, ");
        write_file(project_file(scenePath_), scene);
        reload_scene_from_disk();
        select_id("j3_door");
        showAnimation_ = true;
        focus_window("Animation");
    });
    step(6, [this] {
        std::string err;
        at_check(anim_new_clip("j3_record", 1.0, false, &err), "a clip for the door: " + err);
    });
    step(6, [this] {
        anim_.recording = true;
        anim_set_playhead(0.5);
        ImGui::SetWindowCollapsed("Animation", true);  // an earlier section may leave it floating over the view
        focus_window("###Viewport");
    });
    step(3, [this] {  // a step on the redo list, which the recorded write clears and Esc gives back
        std::string err;
        edit_command("at:j3:redo", "scene.set_component", field_edit_args("j3_camera", "Camera", "fov", 50, false),
                     &err);
        undo();
    });
    step(6, [this, m, project_file] {
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE,
                     Vec2{vpImageMin_.x + vpImageSize_.x * 0.5f, vpImageMin_.y + vpImageSize_.y * 0.2f});
        m->clip = read_file(project_file("anim/j3_record.anim.json"));
        m->undo0 = undo_depth();
        m->redo0 = redo_.size();
        dirty_ = false;
        at_check(anim_recording() && m->redo0 == 1 && !m->clip.empty(), "record mode is on, with a step to redo");
    });
    drag_to("joint:j3_door:upper", "joint:j3_door:anchor", turned(30.0f));
    step(3, [this, m, project_file] {
        at_check(jointDrag_.recorded && read_file(project_file("anim/j3_record.anim.json")) != m->clip,
                 "in record mode the drag writes the clip");
    });
    escape();
    release();
    step(4, [this, m, joint_of, project_file] {
        at_check(read_file(project_file("anim/j3_record.anim.json")) == m->clip, "Esc leaves the clip file as it was");
        at_check(undo_depth() == m->undo0 && redo_.size() == m->redo0 && !dirty_,
                 "...with no undo step, the redo list and a clean scene");
        at_check(joint_of("j3_door").upperLimit == 45.0f, "...and the limit on screen is the scene's again");
        anim_.recording = false;
        ImGui::SetWindowCollapsed("Animation", false);
        showAnimation_ = false;
    });

    // ---- Esc gives back the exact values, not rounded ones, also on a prefab instance
    step(2, [project_file] { write_file(project_file("prefabs/j3_door.prefab.json"), kDoorPrefab); });
    open(kExactScene, "j3_plain");
    for (const char* id : {"j3_plain", "j3_instance"}) {
        step(3, [this, id] {
            select_id(id);
            dirty_ = false;
        });
        step(6, [this, m] {
            m->scene = snapshot_state().dump();
            m->undo0 = undo_depth();
        });
        const std::string anchor = std::string("joint:") + id + ":anchor";
        drag_to(anchor, anchor, [](Vec2 grab, Vec2) { return Vec2{grab.x + 30.0f, grab.y - 20.0f}; });
        step(2, [this, m] { at_check(snapshot_state().dump() != m->scene, "the anchor drag changes the scene"); });
        escape();
        release();
        step(3, [this, m, joint_of, id] {
            at_check(joint_of(id).anchor == Vec3{0.333333f, 0.333333f, 0.5f} && snapshot_state().dump() == m->scene &&
                         undo_depth() == m->undo0 && !dirty_,
                     std::string("Esc gives back exactly what was there, no override left behind: ") + id);
        });
    }

    // ---- under a sheared parent the anchor follows the mouse
    open(kShearScene, "j3_child");
    step(2, [this] { gizmoMode_ = GizmoMode::Select; });
    drag_to("joint:j3_child:anchor", "joint:j3_child:anchor",
            [](Vec2 grab, Vec2) { return Vec2{grab.x + 40.0f, grab.y - 30.0f}; });
    release();
    step(3, [this, m] {
        const Vec2 now = at_widget("joint:j3_child:anchor");
        at_check(std::fabs(now.x - m->grab.x - 40.0f) < 2.0f && std::fabs(now.y - m->grab.y + 30.0f) < 2.0f,
                 "a sheared anchor ends where the mouse left it (" + std::to_string(now.x - m->grab.x) + ", " +
                     std::to_string(now.y - m->grab.y) + ")");
        undo();
        gizmoMode_ = GizmoMode::Move;
    });

    // ---- another tool owns the clicks: lines without handles
    open(kHingeScene, "j3_door");
    step(3, [this, m] {
        std::string err;
        const CommandResult r = edit_command("at:j3:spline", "scene.set_component",
                                             Json::object({{"id", "j3_door"}, {"component", "Spline"}}), &err);
        at_check(r.ok, "a Spline on the door: " + err);
        m->grab = at_widget("joint:j3_door:upper");
        showSplineTool_ = true;
        spline_.editing = true;
    });
    step(6, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->grab); });
    step(4, [this] {
        at_check(spline_tool_active() && at_visible("jointdraw:j3_door") && !at_visible("joint:j3_door:upper") &&
                     jointHover_.empty(),
                 "with the spline tool on, the joint is drawn without handles");
        showSplineTool_ = false;
        spline_.editing = false;
    });
    step(4, [this] { at_check(at_visible("joint:j3_door:upper"), "...and they come back with the gizmos"); });

    // ---- the joints' sync: only after a change, and it changes nothing
    open(kHingeScene, "");
    step(3, [this, m] {
        m->scene = snapshot_state().dump();
        m->syncs = jointSyncs_;
        dirty_ = false;
        showJoints_ = true;
    });
    step(6, [this, m] {
        at_check(jointSyncs_ == m->syncs + 1, "showing the joints syncs the physics once");
        at_check(snapshot_state().dump() == m->scene && !dirty_, "...which changes nothing and leaves the scene clean");
        m->syncs = jointSyncs_;
    });
    step(10, [this, m] {
        at_check(jointSyncs_ == m->syncs, "frames with nothing changed run no sync");
        std::string err;
        edit_command("at:j3:sync", "scene.set_component",
                     field_edit_args("j3_door", "Joint3D", "lowerLimit", -30, false), &err);
    });
    step(4, [this, m] {
        at_check(jointSyncs_ == m->syncs + 1, "an edit syncs again");
        play();
    });
    step(10, [this] { pause(); });
    step(4, [this, m] {
        m->scene = snapshot_state().dump();
        engine_->physics().sync(world());
        at_check(snapshot_state().dump() == m->scene, "a sync while paused changes no component");
        m->syncs = jointSyncs_;
    });
    step(6, [this, m] {
        at_check(jointSyncs_ == m->syncs, "paused frames run no sync");
        step_once();
    });
    step(6, [this, m] {
        at_check(jointSyncs_ == m->syncs + 1, "a step while paused syncs once");
        stop();
    });

    step(3, [this] {
        showJoints_ = false;
        jointDrag_ = JointDrag{};
        select_id("");
    });
}

}  // namespace fa::editor
