// Section BA: things on bones (BoneAttachment). A sword is attached to a socket from the Hierarchy, dragged with the gizmo
// (which writes the attachment's offset and rotation, never its Transform), moved to another bone with the Inspector's picker,
// and every one of those is one undo step.
#include <cmath>
#include <filesystem>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/scene/bone_attachment.h"
#include "sokol_app.h"

namespace fa::editor {

using at_support::write_file;
namespace stdfs = std::filesystem;

void Editor::at_section_BA(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    const std::string dir = "assets/at-attach";
    struct Seen {
        std::size_t undo = 0;
        Vec3 position{}, world{}, offset{}, rotation{};
        Vec2 grab{};
    };
    auto seen = std::make_shared<Seen>();
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    auto sword = [this] { return world().find_by_id("ba_sword"); };
    auto held = [this, sword]() -> const BoneAttachment* {
        const Entity e = sword();
        return e.is_null() ? nullptr : world().get<BoneAttachment>(e);
    };
    // Where the named place of the hero's model is, plus the attachment's offset in its frame.
    auto expected = [this, held]() -> Vec3 {
        const BoneAttachment* a = held();
        const Entity hero = world().find_by_id("ba_hero");
        if (!a || hero.is_null()) return {1e9f, 0, 0};
        const Result<Mat4> place = bone_world_matrix(world(), hero, a->bone);
        return place ? place->transform_point(a->offset) : Vec3{1e9f, 0, 0};
    };
    auto on_the_bone = [this, sword, expected](const std::string& when) {
        const Entity e = sword();
        at_check(!e.is_null() && world().bone_frame(e) != nullptr &&
                     length(world().world_position(e) - expected()) < 1e-3f,
                 "(BA) the sword is on its bone " + when);
    };
    auto remember = [this, seen, sword, held] {
        const Entity e = sword();
        seen->undo = undo_depth();
        seen->position = world().get<Transform>(e)->position;
        seen->world = world().world_position(e);
        if (const BoneAttachment* a = held()) {
            seen->offset = a->offset;
            seen->rotation = a->rotation;
        }
    };

    step(2, [this, dir, project_file] {
        stop();
        std::error_code ec;
        stdfs::remove_all(projectDir_ + "/" + dir, ec);  // a leftover of an earlier run
        stdfs::create_directories(projectDir_ + "/" + dir, ec);
        write_file(projectDir_ + "/" + dir + "/hero.model.json", R"({"format":"factoria.model/1","nodes":[
            {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
            {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso"},
            {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
            {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head"},
            {"op":"box","size":[0.7,0.1,0.1],"position":[0.55,1.5,0],"part":"arm_l"},
            {"op":"box","size":[0.7,0.1,0.1],"position":[-0.55,1.5,0],"part":"arm_r"},
            {"op":"box","size":[0.14,0.9,0.14],"position":[0.11,0.45,0],"part":"leg_l"},
            {"op":"box","size":[0.14,0.9,0.14],"position":[-0.11,0.45,0],"part":"leg_r"}]})");
        auto run = [this](const char* name, const Json& args) {
            const CommandResult r = engine_->commands().call(name, args);
            after_command(name, args, r);
            at_check(r.ok, std::string(name) + " worked: " + (r.ok ? std::string() : command_error_text(r.error)));
        };
        run("rig.create",
            Json::object(
                {{"path", dir + "/hero.rig.json"}, {"model", dir + "/hero.model.json"}, {"template", "humanoid"}}));
        run("rig.add_socket", Json::object({{"path", dir + "/hero.rig.json"},
                                            {"name", "grip"},
                                            {"bone", "hand_r"},
                                            {"bake", true},
                                            {"overwrite", true}}));
        write_file(project_file(scenePath_),
                   R"({"format":"factoria.scene/1","entities":[
          {"id":"ba_camera","components":{"Transform":{"position":[0,1.3,3.5]},
            "Camera":{"projection":"perspective","fov":60,"primary":true}}},
          {"id":"ba_sun","components":{"Transform":{"rotation":[-50,30,0]},"Light":{"intensity":0.8}}},
          {"id":"ba_hero","components":{"Transform":{"scale":[1.25,1.25,1.25]},
            "MeshRenderer":{"mesh":"assets/at-attach/hero.rig.glb"},"Animator":{}}},
          {"id":"ba_sword","components":{"Transform":{"position":[0.8,0.3,0],"scale":[0.1,0.5,0.1]},
            "MeshRenderer":{}}}]})");
        reload_scene_from_disk();
        select_id("ba_sword");
        showViewport_ = showHierarchy_ = showInspector_ = true;
        gizmoMode_ = GizmoMode::Move;
        focus_window("Hierarchy");
    });
    wait_until([this] { return at_visible("tree:ba_sword"); });

    // Hierarchy > Attach to bone...: the only character is offered, with its socket, bones and roles.
    step(2, [this, remember] {
        remember();
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget("tree:ba_sword"));
    });
    step(2, [this] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget("tree:ba_sword"), 1); });
    step(4, [this] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget("tree:ba_sword"), 1); });
    wait_until([this] { return at_visible("tree:ctx:attach"); });
    click("tree:ctx:attach");
    wait_until([this] { return at_visible("tree:attach:bone:grip"); });
    snap("ba_attach_popup");
    click("tree:attach:bone:grip");
    wait_until([held] { return held() != nullptr; });
    step(4, [this, seen, sword, held, on_the_bone] {
        const BoneAttachment* a = held();
        at_check(a && a->bone == "grip" && a->target.is_null(),
                 "(BA) Attach to bone... named the socket and left the target to the parent");
        at_check(world().id_of(world().parent(sword())) == "ba_hero", "(BA) it hangs under the character now");
        // The hero is at scale 1.25: the sword's scale under it is its own divided by that.
        at_check(a && length(a->scale - Vec3{0.08f, 0.4f, 0.08f}) < 1e-6f, "(BA) ...keeping the size the sword had");
        at_check(std::fabs(length(world().world_matrix(sword()).transform_dir({0, 1, 0})) - 0.5f) < 1e-4f,
                 "(BA) ...on screen too, under a scaled character");
        at_check(undo_depth() == seen->undo + 1, "(BA) attaching is one undo step");
        on_the_bone("(a socket, in the rest pose while editing)");
    });

    step(1, [this] { inspScrollTo_ = "Transform"; });
    wait_until([this] { return at_visible("insp:onbone"); });  // the Inspector says the Transform does nothing here

    // The gizmo moves the offset.
    auto drag_handle = [this, &step, &wait_until, seen](const std::string& handle, float dx, float dy) {
        wait_until([this, handle] { return at_visible("gizmo:" + handle); });
        step(2, [this, seen, handle] {
            seen->grab = at_widget("gizmo:" + handle);
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, seen->grab);
        });
        step(2, [this, seen] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, seen->grab); });
        wait_until([this] { return gizmoDrag_.active; });
        step(2, [this, seen, dx, dy] {
            inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{seen->grab.x + dx, seen->grab.y + dy});
        });
        wait_until([this] { return gizmoDrag_.wrote; });
        step(2, [this, seen, dx, dy] {
            inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, Vec2{seen->grab.x + dx, seen->grab.y + dy});
        });
        wait_until([this] { return !gizmoDrag_.active; });
        step(3, [] {});
    };
    step(2, [remember] { remember(); });
    drag_handle("move:y", 0.0f, -40.0f);
    step(2, [this, seen, sword, held, on_the_bone] {
        const BoneAttachment* a = held();
        const Transform* t = world().get<Transform>(sword());
        at_check(a && length(a->offset - seen->offset) > 0.02f, "(BA) a gizmo drag moved the attachment's offset");
        at_check(t && length(t->position - seen->position) < 1e-6f, "(BA) ...and left the Transform alone");
        at_check(world().world_position(sword()).y > seen->world.y + 0.02f, "(BA) the sword went up, with the mouse");
        at_check(undo_depth() == seen->undo + 1, "(BA) one drag, one undo step");
        on_the_bone("after the move");
    });
    step(3, [this] { undo(); });
    step(3, [this, seen, held, on_the_bone] {
        const BoneAttachment* a = held();
        at_check(a && length(a->offset - seen->offset) < 1e-5f, "(BA) Undo puts the offset back");
        on_the_bone("after the undo");
    });

    // And turns it.
    step(2, [this, remember] {
        remember();
        gizmoMode_ = GizmoMode::Rotate;
    });
    drag_handle("rotate:z", 30.0f, 30.0f);
    step(2, [this, seen, sword, held] {
        const BoneAttachment* a = held();
        at_check(a && length(a->rotation - seen->rotation) > 1.0f, "(BA) a ring drag turned the attachment");
        at_check(length(world().get<Transform>(sword())->rotation) < 1e-6f, "(BA) ...not the Transform");
        at_check(undo_depth() == seen->undo + 1, "(BA) one turn, one undo step");
    });
    step(3, [this] {
        undo();
        gizmoMode_ = GizmoMode::Select;
    });

    // The Inspector offers the places of the target.
    step(2, [remember] { remember(); });
    wait_until([this] { return at_visible("insp:BoneAttachment.bone"); });
    click("insp:BoneAttachment.bone");
    wait_until([this] { return at_visible("insp:bone:grip"); });
    step(3, [this] {  // the filter has the focus
        for (const char c : std::string("head")) inject_char(unsigned(c));
    });
    wait_until([this] { return at_visible("insp:bone:head") && !at_visible("insp:bone:grip"); });
    snap("ba_bone_picker");
    click("insp:bone:head");
    wait_until([held] { return held() && held()->bone == "head"; });
    step(4, [this, seen, on_the_bone] {
        at_check(undo_depth() == seen->undo + 1, "(BA) picking a bone is one undo step");
        on_the_bone("(the head)");
    });
    step(3, [this] { undo(); });
    step(3, [this] { undo(); });  // the attach itself
    step(3, [this, sword, held] {
        at_check(!sword().is_null() && !held() && world().parent(sword()).is_null() &&
                     world().bone_frame(sword()) == nullptr,
                 "(BA) Undo of Attach to bone... takes the component and the parent back");
        gizmoMode_ = GizmoMode::Move;
    });

    // A group drag of a character and of what hangs from it by `target` (not its child): moved once, with the character.
    auto charm = [this] { return world().find_by_id("ba_charm"); };
    step(3, [this, charm] {
        const CommandResult r =
            engine_->commands().call("scene.spawn", Json::parse(R"({"id":"ba_charm","components":{"Transform":{},
                "BoneAttachment":{"target":"ba_hero","bone":"head"}}})"));
        at_check(r.ok && !charm().is_null(), "(BA) a charm hung by `target`");
        selection_.set({"ba_charm", "ba_hero"}, "ba_hero");
    });
    step(3, [this, seen, charm] {
        seen->world = world().world_position(charm());
        seen->position = world().world_position(world().find_by_id("ba_hero"));
    });
    drag_handle("move:y", 0.0f, -40.0f);
    step(2, [this, seen, charm] {
        const Vec3 moved = world().world_position(world().find_by_id("ba_hero")) - seen->position;
        const Vec3 carried = world().world_position(charm()) - seen->world;
        at_check(moved.y > 0.02f, "(BA) the group drag moved the character");
        at_check(length(carried - moved) < 1e-3f, "(BA) ...and what hangs from it moved once, with it");
    });
}

}  // namespace fa::editor
