// Autotest section MD: the Animation panel's "Motion matching" section and the viewport paths (motion_debug.cpp). A project with a
// generated idle and walk, a motion database made from them and a hero that has a MotionMatcher; the hero is selected, the panel
// shows the section while editing, Play fills it with what the matcher chose, and Stop gives the editing text back.
#include <filesystem>
#include <memory>

#include "ai_project_edit.h"
#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/scene/motion_match.h"
#include "motion_debug_model.h"

namespace fa::editor {

using namespace at_support;
namespace stdfs = std::filesystem;

void Editor::at_section_MD(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    const std::string dir = "assets/at-motion";
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    auto debug_now = [this]() -> Json {
        const Entity hero = world().find_by_id("md_hero");
        if (hero.is_null()) return Json::object();
        const Result<Json> r = motion_match_debug(world(), hero);
        return r.ok() ? r.value() : Json::object({{"error", r.error().message}});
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
        const std::string rig = dir + "/hero.rig.glb";
        run("rig.create",
            Json::object(
                {{"path", dir + "/hero.rig.json"}, {"model", dir + "/hero.model.json"}, {"template", "humanoid"}}));
        for (const char* kind : {"idle", "walk"})
            run("anim3d.generate",
                Json::object({{"rig", rig}, {"kind", kind}, {"out", dir + "/" + kind + ".anim.json"}}));
        run("anim3d.motion_db",
            Json::object({{"clips", Json::array({dir + "/idle.anim.json", dir + "/walk.anim.json"})},
                          {"rig", rig},
                          {"out", dir + "/hero.motiondb.json"},
                          {"overwrite", true}}));
        write_file(project_file(scenePath_),
                   R"({"format":"factoria.scene/1","settings":{"gravity3D":[0,0,0]},"entities":[
          {"id":"md_camera","components":{"Transform":{"position":[0,1.5,6]},
            "Camera":{"projection":"perspective","fov":60,"primary":true}}},
          {"id":"md_sun","components":{"Transform":{"rotation":[-50,30,0]},"Light":{"intensity":0.8}}},
          {"id":"md_hero","components":{"Transform":{},"Animator":{"model":"assets/at-motion/hero.rig.glb","rootMotion":"planar"},
            "MotionMatcher":{"database":"assets/at-motion/hero.motiondb.json","followController":false}}}]})");
        reload_scene_from_disk();
        select_id("md_hero");
        showViewport_ = true;
        showAnimation_ = true;
        showMotionDebug_ = true;
        anim3d_.mode3d = true;  // the 3D bone clips need the room: the section starts closed while the game is stopped
    });
    // While editing (the 3D mode is on): the section is there but closed, and its rows say why the matcher has nothing.
    wait_until([this] { return at_visible("md:header"); });
    step(3, [this, debug_now] {
        at_check(play_ == PlayState::Edit, "(MD) the game is not running");
        const Json d = debug_now();
        at_check(!motion_debug_lines(d).empty(), "(MD) the debug rows exist for the hero while editing");
        const auto ready = d.find("ready");
        at_check(ready != d.end() && ready->is_boolean() && !ready->get<bool>(),
                 "(MD) the matcher has not run while editing, so the section tells why: " + d.dump());
        at_check(!motionDebugOpen_ && !at_visible("md:show"),
                 "(MD) the section starts closed while the game is stopped");
    });
    // Playing: the matcher chooses a row and the panel shows it.
    step(2, [this] { play(); });
    wait_until([this] { return play_ == PlayState::Playing && motionDebugOpen_ && at_visible("md:show"); });
    step(2, [this] {
        at_check(at_visible("md:title"),
                 "(MD) Play opens the section that was born closed: it shows the entity and its database");
    });
    step(2, [this] {  // the script's job in a game: tell the matcher where the hero wants to go
        if (MotionMatcher* m = world().get<MotionMatcher>(world().find_by_id("md_hero")))
            m->desiredVelocity = {0, 0, 1.4f};
    });
    wait_until([this, debug_now] {
        const Json d = debug_now();
        const auto ready = d.find("ready");
        return play_ == PlayState::Playing && ready != d.end() && ready->is_boolean() && ready->get<bool>();
    });
    step(4, [this, debug_now] {
        const Json d = debug_now();
        const std::vector<std::string> lines = motion_debug_lines(d);
        bool playing = false, cost = false;
        for (const std::string& l : lines) {
            if (l.find("Playing ") == 0) playing = true;
            if (l.find("Cost ") == 0) cost = true;
        }
        at_check(playing && cost, "(MD) while playing the rows say which clip plays and what it cost: " + d.dump());
        const MotionDebugPath want = motion_debug_path(d, "desired");
        const MotionDebugPath got = motion_debug_path(d, "matched");
        at_check(want.points.size() == 4 && got.points.size() == 4,
                 "(MD) the viewport has the entity and three samples of each path");
        at_check(showMotionDebug_ && at_visible("md:show"), "(MD) the paths are on and the checkbox is there");
        at_check(refresh_motion_debug(world().find_by_id("md_hero")),
                 "(MD) the hero is the entity the section follows");
    });
    step(2, [this] { stop(); });
    wait_until([this] { return play_ == PlayState::Edit && !motionDebugOpen_; });
    step(4, [this, debug_now] {
        anim3d_.mode3d = false;
        const Json d = debug_now();
        const auto ready = d.find("ready");
        at_check(ready != d.end() && ready->is_boolean() && !ready->get<bool>(),
                 "(MD) Stop gives the editing text back (the matcher is not ready): " + d.dump());
        select_id("");
    });
}

}  // namespace fa::editor
