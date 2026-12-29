// Autotest section EY: a project's own drawings, handles and brushes in the scene view (tools/scene/<name>.js) are
// seen, dragged and painted with, by hand and by an agent through editor.ui.*, in a 3D scene and in a 2D one.
#include <atomic>
#include <filesystem>
#include <memory>
#include <string>
#include <system_error>
#include <thread>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/core/capability.h"
#include "fa/platform/app.h"
#include "fa/toolui/registry.h"
#include "fa/tooling/project_trust.h"
#include "project_scene.h"
#include "project_windows.h"
#include "shell.h"
#include "sokol_app.h"

namespace fa::editor {

namespace {

constexpr const char* kReach = R"JS(export default {
  title: "EY reach",
  for: "Light",
  draw(ctx) {
    const r = ctx.values.range;
    return [
      { kind: "circle", at: [0, 0, 0], radius: r, normal: [0, 1, 0], color: "ok" },
      { kind: "sphere", at: [0, 0, 0], radius: 0.4, color: "selectedLine" },
      { kind: "box", at: [0, 0, 0], size: [1.2, 1.2, 1.2], color: "textDim" },
      { kind: "cone", at: [0, 2.5, 0], direction: [0, -1, 0], angle: 25, length: 1.5, color: "#ffffff80" },
      { kind: "line", from: [0, 0, 0], to: [r, 0, 0], color: "ok" },
      { kind: "icon", at: [0, 1.4, 0], icon: "info", size: 16 },
      { kind: "text", at: [0, 2.8, 0], text: "EY range " + r },
      { kind: "handle", id: "range", at: [r, 0, 0], axis: "x", shape: "arrow", on: "move" },
    ];
  },
  on: {
    move(drag, ctx) {
      ctx.set("range", Math.round(Math.abs(drag.local[0]) * 100) / 100, { id: drag.of });
    },
  },
};
)JS";

constexpr const char* kFrame = R"JS(export default {
  title: "EY frame",
  for: "Shape2D",
  draw(ctx) {
    return [
      { kind: "rect", at: [0, 0], size: [90, 90], color: "selectedLine" },
      { kind: "arc", at: [0, 0], radius: 70, from: 0, to: 220, color: "ok" },
      { kind: "polyline", points: [[-60, -60], [0, -80], [60, -60]], color: "text" },
      { kind: "disc", at: [70, 0], radius: 8, color: "#ffffff60" },
      { kind: "text", at: [0, 70], text: "EY frame" },
      { kind: "handle", id: "corner", at: [45, 45], plane: "xy", shape: "square", on: "corner" },
    ];
  },
  on: { corner(drag, ctx) {} },
};
)JS";

constexpr const char* kPaint = R"JS(export default {
  title: "EY paint",
  brush: { radius: 0.6, spacing: 1.2, on: ["surface", "plane"] },
  on: {
    stroke(ctx, dabs) {
      for (const d of dabs)
        ctx.call("scene.spawn", { entity: { name: "EY dab", components: { Transform: { position: d.point } } } });
    },
  },
};
)JS";

constexpr const char* kLampScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "ey_camera", "components": { "Transform": { "position": [0, 5, 9], "rotation": [-28, 0, 0] },
        "Camera": { "projection": "perspective", "fov": 55, "primary": true } } },
    { "id": "ey_ground", "components": { "Transform": { "position": [0, -1, 0], "scale": [14, 0.2, 10] },
        "MeshRenderer": { "mesh": "cube", "color": [0.3, 0.32, 0.35, 1] } } },
    { "id": "ey_lamp", "components": { "Transform": { "position": [0, 0, 0] },
        "Light": { "type": "point", "range": 3 } } }
  ]
})";

struct EyState {
    CommandResult answer;
    Vec2 grab{};
    std::size_t undo = 0;
    float range = 0.0f;
};

}  // namespace

void Editor::at_section_EY(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto m = std::make_shared<EyState>();
    auto wait_until = [this, &step](std::function<bool()> cond, const char* what) {
        step(1, [this, cond, what] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
            atWaitWhat_ = what;
        });
    };
    // One command from another thread, as an agent's: with the capabilities an MCP client has.
    auto call = [this, &step, m, wait_until](const std::string& name, std::function<Json()> args) {
        step(1, [this, name, args, m] {
            atMarshalDone_ = false;
            atMarshalRun_ = std::make_unique<AiRun>(std::string("autotest"));
            auto proxy = make_proxy_registry(*atMarshalRun_);
            atThread_ = std::thread([this, proxy, name, sent = args(), m] {
                const CommandCapabilityScope held(capability_sets::mcp());
                m->answer = proxy->call(name, sent);
                atMarshalDone_ = true;
                app_wake("autotest");
            });
        });
        wait_until([this] { return atMarshalDone_.load(); }, "the agent's call to answer");
        step(1, [this] {
            if (atThread_.joinable()) atThread_.join();
            atMarshalRun_.reset();
        });
    };
    auto scene_scripts = [this]() -> ProjectScene* { return projectWindows_ ? &projectWindows_->scene() : nullptr; };
    // The item of the scene's list whose id ends so, null: none.
    auto item = [this](const std::string& end) -> Json {
        if (!shell_) return Json();
        std::vector<Json> open{toolui::registry_json(shell_->ui())};
        while (!open.empty()) {
            const Json next = std::move(open.back());
            open.pop_back();
            if (next.is_object() && next.value("id", "").ends_with(end)) return next;
            if (next.is_array() || next.is_object())
                for (const Json& child : next)
                    if (child.is_structured()) open.push_back(child);
        }
        return Json();
    };
    // The middle of an item, where the mouse takes it.
    auto middle = [this, item](const std::string& end) {
        const Json found = item(end);
        if (!found.is_object() || !found.contains("rect")) return Vec2{};
        const Json& r = found.at("rect");
        const float s = dpi_ > 0.0f ? dpi_ : 1.0f;
        return Vec2{(r[0].get<float>() + r[2].get<float>() * 0.5f) / s,
                    (r[1].get<float>() + r[3].get<float>() * 0.5f) / s};
    };
    auto range_of = [this] {
        const Entity e = engine_ ? world().find_by_id("ey_lamp") : kNullEntity;
        const Light* l = e.is_null() ? nullptr : world().get<Light>(e);
        return l ? l->range : -1.0f;
    };
    auto dabs_in_scene = [this] {
        int count = 0;
        if (engine_)
            for (const Entity e : world().entities())
                if (world().info(e).name == "EY dab") ++count;
        return count;
    };
    const auto folder = [this] { return fs::path_from_utf8(projectDir_) / "tools" / "scene"; };
    auto in_view = [this](float x, float y) {
        return Vec2{vpImageMin_.x + vpImageSize_.x * x, vpImageMin_.y + vpImageSize_.y * y};
    };

    step(2, [this, folder, project_file] {
        stop();
        showSettings_ = false;
        at_support::write_file(project_file(scenePath_), kLampScene);
        reload_scene_from_disk();
        viewCam_.free = false;
        gizmoMode_ = GizmoMode::Select;  // no gizmo: in a small window the move arrow covers the handle, and wins
        focus_window("###Viewport");
        at_check(fs::write_text(fs::path_to_utf8(folder() / "ey_reach.js"), kReach).ok() &&
                     fs::write_text(fs::path_to_utf8(folder() / "ey_frame.js"), kFrame).ok() &&
                     fs::write_text(fs::path_to_utf8(folder() / "ey_paint.js"), kPaint).ok(),
                 "the project has three scene files");
        at_check(grant_project_trust(fs::path_from_utf8(projectDir_), TrustMode::Folder).ok(), "...and is trusted");
        trustVerifiedDir_ = projectDir_;
        project_files_changed();
        if (projectWindows_) projectWindows_->look_again();
        select_id("ey_lamp");
        dirty_ = false;
    });
    wait_until([item] { return item("/handle:ey_reach:range@ey_lamp").is_object(); },
               "the drawing of the selected light");
    step(8, [this, scene_scripts] {
        const SceneDrawing* drawn = scene_scripts() ? scene_scripts()->drawing("scene/ey_reach") : nullptr;
        at_check(drawn && drawn->handles.size() == 1, "the project's drawing is in the scene view");
    });
    snap("project_scene_3d.png");

    // By hand: the handle is dragged, one step of Undo.
    step(2, [this, m, middle, range_of] {
        m->grab = middle("/handle:ey_reach:range@ey_lamp");
        m->range = range_of();
        m->undo = undo_depth();
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->grab);
    });
    step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, m->grab); });
    step(3, [this, m, scene_scripts] {
        at_check(scene_scripts() && scene_scripts()->holding(), "the press takes the project's handle");
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->grab + Vec2{30.0f, 0.0f});
    });
    step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->grab + Vec2{60.0f, 0.0f}); });
    wait_until([m, range_of] { return range_of() > m->range; }, "the drag to preview");
    step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, m->grab + Vec2{60.0f, 0.0f}); });
    wait_until([scene_scripts] { return !scene_scripts()->holding() && scene_scripts()->idle(); }, "the drag to end");
    step(8, [this, m, range_of] {
        at_check(range_of() > m->range && undo_depth() == m->undo + 1, "the drag is one Undo step");
        at_check(selected_id() == "ey_lamp", "...and the selection stayed");
        undo();
    });
    step(4, [this, m, range_of] { at_check(range_of() == m->range, "Undo takes it back"); });

    // Esc in the middle of a drag puts it back.
    wait_until([scene_scripts] { return scene_scripts()->idle(); }, "the drawing after Undo");
    step(3, [this, m, middle] {
        m->grab = middle("/handle:ey_reach:range@ey_lamp");
        m->undo = undo_depth();
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->grab);
    });
    step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, m->grab); });
    step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, m->grab + Vec2{50.0f, 0.0f}); });
    wait_until([m, range_of] { return range_of() != m->range; }, "the second drag to preview");
    step(3, [this] {
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_ESCAPE);
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_ESCAPE);
    });
    step(3, [this, m] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, m->grab + Vec2{50.0f, 0.0f}); });
    wait_until([scene_scripts] { return scene_scripts()->idle(); }, "Esc to settle");
    step(4, [this, m, range_of] {
        at_check(range_of() == m->range && undo_depth() == m->undo, "Esc puts the value back with no step");
    });

    // An agent: the handle is listed and moved by its id.
    call("editor.ui.list", [] { return Json{{"panel", "viewport"}, {"limit", 500}}; });
    step(1, [this, m] {
        bool listed = false;
        if (m->answer.ok)
            for (const Json& entry : m->answer.result.value("items", Json::array()))
                if (entry.value("id", "").ends_with("/handle:ey_reach:range@ey_lamp")) listed = true;
        at_check(listed, "editor.ui.list shows the handle");
        m->undo = undo_depth();
    });
    call("editor.ui.set", [item] {
        return Json{{"id", item("/handle:ey_reach:range@ey_lamp").value("id", "")}, {"value", 4.5}};
    });
    step(1, [this, m] { at_check(m->answer.ok, "editor.ui.set moves the handle"); });
    wait_until([range_of] { return range_of() == 4.5f; }, "the agent's move to land");
    step(4, [this, m] {
        at_check(undo_depth() == m->undo + 1, "...as one Undo step");
        undo();
    });

    // The brush: a tool of the scene's toolbar, put down by Esc; a stroke is one step.
    call("editor.ui.press", [item] { return Json{{"id", item("/brush-ey_paint").value("id", "")}}; });
    step(1, [this, m] { at_check(m->answer.ok, "the toolbar arms the project's brush"); });
    wait_until([scene_scripts] { return scene_scripts()->armed() && scene_scripts()->idle(); }, "the brush");
    step(3, [this, m, in_view, dabs_in_scene] {
        m->undo = undo_depth();
        at_check(dabs_in_scene() == 0, "nothing is painted yet");
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, in_view(0.25f, 0.75f));
    });
    step(3, [this, in_view] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, in_view(0.25f, 0.75f)); });
    for (const float x : {0.35f, 0.45f, 0.55f, 0.65f})
        step(3, [this, in_view, x] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, in_view(x, 0.75f)); });
    wait_until([dabs_in_scene] { return dabs_in_scene() >= 2; }, "the stroke to paint while it is drawn");
    step(3, [this, in_view] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, in_view(0.65f, 0.75f)); });
    wait_until([scene_scripts] { return !scene_scripts()->holding() && scene_scripts()->idle(); },
               "the stroke to end");
    step(8, [this, m] { at_check(undo_depth() == m->undo + 1, "a stroke is one Undo step"); });
    step(3, [this, in_view] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, in_view(0.3f, 0.7f)); });
    step(2, [this] {  // not snap(), which takes the pointer away, and the brush's ring with it
        atPendingShots_.push_back(atOutDir_ + "/project_scene_brush.png");
    });
    step(2, [this] { undo(); });
    step(4, [this, dabs_in_scene] {
        at_check(dabs_in_scene() == 0, "Undo takes the whole stroke back");
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_ESCAPE);
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_ESCAPE);
    });
    step(4, [this, scene_scripts] { at_check(!scene_scripts()->armed(), "Esc puts the brush down"); });

    // A 2D scene.
    step(4, [this, project_file] {
        at_support::write_file(project_file(scenePath_), at_support::kFixtureScene);
        reload_scene_from_disk();
        select_id("player");
        dirty_ = false;
    });
    wait_until([item] { return item("/handle:ey_frame:corner@player").is_object(); }, "the drawing in 2D");
    step(8, [] {});
    snap("project_scene_2d.png");
    call("editor.ui.screenshot", [] { return Json{{"panel", "viewport"}}; });
    step(1, [this, m] { at_check(m->answer.ok, "editor.ui.screenshot returns the view with the drawing"); });

    // The files go away and the view is as before.
    step(2, [this, folder] {
        std::error_code ec;
        for (const char* file : {"ey_reach.js", "ey_frame.js", "ey_paint.js"}) std::filesystem::remove(folder() / file, ec);
        std::filesystem::remove(folder(), ec);  // only when empty
        std::filesystem::remove(folder().parent_path(), ec);
        project_files_changed();
        if (projectWindows_) projectWindows_->look_again();
    });
    wait_until([item] { return !item("/handle:ey_frame:corner@player").is_object(); }, "the drawing to go");
    step(2, [this, scene_scripts] {
        at_check(!scene_scripts() || !scene_scripts()->any(), "without its files the view is as before");
    });
}

}  // namespace fa::editor
