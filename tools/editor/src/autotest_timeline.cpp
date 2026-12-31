// Autotest section U2: the Timeline panel (docs/EDITOR.md, "Timeline panel"). Editor::at_section_U2(AtScript&) adds its steps to the
// script, called by at_build_tools_script in the order of the full run (autotest_sections.h).
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <memory>
#include <utility>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/scene/components.h"
#include "fa/scene/timeline.h"
#include "shell.h"
#include "sokol_app.h"
#include "timeline_panel.h"

namespace fa::editor {

using namespace at_support;

void Editor::at_section_U2(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    // ------------------------------------------------------------------------------------------ U2. The Timeline panel
    // A new timeline with a camera track (Camera.orthoSize keys on the scene's camera) and a text card: a key is dragged (one undo
    // step, undone and redone), the ruler is scrubbed (the camera shows the sampled value, the scene stays unchanged and no undo step
    // appears; Stop and closing the panel give the rest value back), and Check lists a track whose entity does not exist.
    struct Us {
        std::size_t undo = 0;
        Vec2 grab{}, cur{};
    };
    auto u = std::make_shared<Us>();
    const std::string rel = "assets/timelines/trailer.timeline.json";
    auto click_widget = [this, &step](const std::string& name, int button = 0) {
        step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(name)); });
        step(2, [this, name, button] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(name), button); });
        step(4, [this, name, button] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(name), button); });
    };
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    // Where a time is on the ruler, in the units the mouse is injected in.
    auto ruler_at = [this](double t) -> Vec2 {
        const std::optional<Vec2> p = timeline_.panel->time_px(shell_->ui(), t, -1);
        at_check(p.has_value(), "the ruler of the tracks is on screen");
        return p ? Vec2{std::round(p->x / dpi_), std::round(p->y / dpi_)} : Vec2{-100, -100};
    };
    // A click on the ruler at `t` seconds.
    auto click_ruler = [this, &step, ruler_at](double t) {
        step(2, [this, t, ruler_at] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, ruler_at(t)); });
        step(2, [this, t, ruler_at] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, ruler_at(t)); });
        step(3, [this, t, ruler_at] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, ruler_at(t)); });
    };
    auto ortho = [this]() -> float {
        const Camera* c = world().get<Camera>(world().find_by_id("camera"));
        return c ? c->orthoSize : -1.0f;
    };
    auto key_near = [this](double t) -> const ClipKey* {
        const TimelineDoc* d = timeline_.model.doc();
        if (!d || d->tracks.empty()) return nullptr;
        for (const ClipKey& k : d->tracks[0].property.keys)
            if (std::fabs(double(k.t) - t) < 0.001) return &k;
        return nullptr;
    };

    step(2, [this, u, project_file, rel] {
        stop();
        write_file(project_file(scenePath_), kFixtureScene);
        reload_scene_from_disk();
        std::error_code ec;
        std::filesystem::remove(std::filesystem::path(project_file(rel)), ec);
        std::string err;
        const CommandResult r = edit_command("at:ortho", "scene.set_component",
                                             field_edit_args("camera", "Camera", "orthoSize", Json(100.0)), &err);
        at_check(r.ok, "the scene's camera got an orthoSize of 100: " + err);
        select_id("camera");
        showTimeline_ = true;
        focus_window("Timeline");
        u->undo = undo_depth();
    });
    wait_until([this] { return at_visible("tl:new"); });
    // The panel starts in the row under the scene, which on a small display (the macOS CI window is 1024x642) is too low for the
    // rows and the strip below them: the row grows as a user would drag it, and the scene stays in sight above.
    auto rowWas = std::make_shared<std::pair<std::uint32_t, float>>(0u, 0.0f);
    step(2, [this, rowWas] {
        if (const toolui::DockNode* group = shell_->layout().group_of("timeline")) {
            *rowWas = {group->id, group->size};
            shell_->layout().set_sizes({{group->id, 560.0f}});
        }
    });
    wait_until([this] { return at_visible("tl:new"); });
    step(2, [this] {
        at_check(at_visible("tl:open"), "the Timeline panel has its file list and the New button");
        at_check(timeline_.model.doc() == nullptr, "no timeline is open yet");
    });
    // ---- New creates assets/timelines/trailer.timeline.json (5 s: the mouse position is a whole pixel, so a frame must be wide)
    step(2, [this] { timeline_.panel->new_form().seconds = 5.0; });
    click_widget("tl:new");
    wait_until([this] { return at_visible("tl:new:create"); });
    click_widget("tl:new:create");
    wait_until([this] { return timeline_.model.doc() != nullptr; });
    step(2, [this, u, rel, project_file] {
        at_check(timeline_.model.path == rel, "New opens " + rel + " (it is " + timeline_.model.path + ")");
        at_check(std::filesystem::exists(std::filesystem::path(project_file(rel))), "...and writes the file");
        at_check(timeline_.model.doc() && std::fabs(timeline_.model.doc()->duration - 5.0) < 1e-6,
                 "...with the duration the popup says (5 seconds)");
        at_check(undo_depth() == u->undo + 1, "...as one undo step");
        dirty_ = false;  // from here on the checks ask whether the panel touches the scene
        u->undo = undo_depth();
    });
    // ---- a camera track: Camera.orthoSize of the entity "camera"
    step(2, [this] {
        TimelinePanel::TrackForm& form = timeline_.panel->track_form();
        form.kind = "property";
        form.name = "camera";
        form.entity = "camera";
        form.component = "Camera";
        form.field = "orthoSize";
    });
    click_widget("tl:addtrack");
    wait_until([this] { return at_visible("tl:addtrack:add"); });
    click_widget("tl:addtrack:add");
    step(4, [this, u] {
        at_check(timeline_.model.doc() && timeline_.model.doc()->tracks.size() == 1, "Add track made the camera track");
        const bool keyOk = timeline_.model.doc() && !timeline_.model.doc()->tracks.empty() &&
                           timeline_.model.doc()->tracks[0].property.keys.size() == 1 &&
                           std::fabs(double(timeline_.model.doc()->tracks[0].property.keys[0].value[0]) - 100.0) < 1e-3;
        at_check(keyOk, "...with a first key that holds the value the field has now (100)");
        at_check(undo_depth() == u->undo + 1, "...as one undo step");
        u->undo = undo_depth();
    });
    // a second key at 2 s with the value 300 (Add key at the playhead, then its value)
    click_ruler(2.0);
    step(3, [this] {
        at_check(std::fabs(timeline_.preview.playhead - 2.0) < 1e-6,
                 "a click on the ruler puts the playhead there (it is " + std::to_string(timeline_.preview.playhead) +
                     ")");
    });
    click_widget("tl:add");
    step(4, [this, key_near] {
        at_check(key_near(2.0) != nullptr, "Add key puts a key at the playhead");
        std::string err;
        const bool ok =
            timeline_edit("at:value",
                          {{"timeline.set_keys",
                            Json::object({{"path", timeline_.model.path},
                                          {"track", 0},
                                          {"keys", Json::array({Json::object({{"t", 2.0}, {"value", 300.0}})})}})}},
                          &err);
        at_check(ok, "the key at 2 s took the value 300: " + err);
    });
    // ---- a card track with one card at 1 s
    step(2, [this] {
        timeline_.panel->track_form().kind = "card";
        timeline_.panel->track_form().name = "title";
    });
    click_widget("tl:addtrack");
    wait_until([this] { return at_visible("tl:addtrack:add"); });
    click_widget("tl:addtrack:add");
    step(4, [this] {
        at_check(timeline_.model.doc() && timeline_.model.doc()->tracks.size() == 2 &&
                     timeline_.model.doc()->tracks[1].kind == TimelineTrackKind::Card,
                 "Add track made a card track");
    });
    click_ruler(1.0);
    click_widget("tl:add");
    wait_until([this] { return at_visible("tl:additem:add"); });
    click_widget("tl:additem:add");
    step(4, [this, u] {
        const bool ok = timeline_.model.doc() && timeline_.model.doc()->tracks.size() == 2 &&
                        timeline_.model.doc()->tracks[1].items.size() == 1 &&
                        std::fabs(timeline_.model.doc()->tracks[1].items[0].at - 1.0) < 1e-3 &&
                        std::fabs(timeline_.model.doc()->tracks[1].items[0].duration - 2.0) < 1e-3;
        at_check(ok, "Add item put a 2 second card at the playhead (1 s)");
        at_check(at_visible("tl:item:1:0"), "...and the row shows it");
        u->undo = undo_depth();
    });

    // ---- drag the key at 2 s to 4 s
    step(3, [this, u, ruler_at] {
        at_check(at_visible("tl:key:0:20000"), "the key at 2 s is on the camera row");
        u->grab = at_widget("tl:key:0:20000");
        u->cur = Vec2{ruler_at(4.0).x, u->grab.y};
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, u->grab);
    });
    step(2, [this, u] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, u->grab); });
    step(3, [this, u] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{(u->grab.x + u->cur.x) * 0.5f, u->grab.y}); });
    step(3, [this, u] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, u->cur); });
    step(3, [this, u] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, u->cur); });
    step(5, [this, u, key_near] {
        at_check(key_near(4.0) != nullptr && key_near(2.0) == nullptr, "dragging the key moved it from 2 s to 4 s");
        at_check(undo_depth() == u->undo + 1, "...as ONE undo step");
        at_check(!dirty_, "...and the scene is unchanged");
        undo();
    });
    step(4, [this, key_near] {
        at_check(key_near(2.0) != nullptr && key_near(4.0) == nullptr, "undo puts the key back at 2 s");
        redo();
    });
    step(4, [this, key_near] {
        at_check(key_near(4.0) != nullptr && key_near(2.0) == nullptr, "redo moves it to 4 s again");
    });

    // ---- scrub: 3.5 s is 7/8 of the way from 100 to 300
    click_ruler(3.5);
    wait_until([this] {
        return timeline_.preview.posed && !timeline_.preview.dirty &&
               std::fabs(timeline_.preview.playhead - 3.5) < 1e-6;
    });
    step(3, [this, u, ortho] {
        at_check(std::fabs(ortho() - 275.0f) < 0.5f,
                 "scrubbing to 3.5 s poses the camera (orthoSize " + std::to_string(ortho()) + ")");
        at_check(!dirty_, "...the scene is not marked changed");
        at_check(undo_depth() == u->undo + 1, "...and the scrub adds no undo step");
        at_check(timeline_.preview.overlayCards == 0, "...no card is on screen at 3.5 s");
    });
    click_ruler(1.5);
    wait_until([this] {
        return timeline_.preview.posed && !timeline_.preview.dirty &&
               std::fabs(timeline_.preview.playhead - 1.5) < 1e-6;
    });
    step(3, [this, ortho] {
        at_check(std::fabs(ortho() - 175.0f) < 0.5f,
                 "scrubbing to 1.5 s gives orthoSize 175 (it is " + std::to_string(ortho()) + ")");
        at_check(timeline_.preview.overlayCards == 1, "...and the card shows over the viewport");
        at_check(!dirty_, "...the scene is still unchanged");
    });
    click_widget("tl:stop");
    step(4, [this, ortho] {
        at_check(!timeline_.preview.posed && std::fabs(ortho() - 100.0f) < 1e-3f,
                 "Stop gives the camera its own value back");
        at_check(std::fabs(timeline_.preview.playhead) < 1e-6, "...and the playhead returns to 0");
    });
    click_ruler(3.5);
    wait_until([this] { return timeline_.preview.posed && std::fabs(timeline_.preview.playhead - 3.5) < 1e-6; });
    step(3, [this] { showTimeline_ = false; });
    step(4, [this, ortho] {
        at_check(!timeline_.preview.posed && std::fabs(ortho() - 100.0f) < 1e-3f,
                 "closing the panel gives the camera its own value back");
        showTimeline_ = true;
        focus_window("Timeline");
    });

    // ---- save, undo and Play while posed leave the rest values (the pose is never part of the scene)
    step(3, [this] {
        at_check(!command_edits_scene("timeline.set_keys", Json::object()) &&
                     !command_edits_scene("timeline.restore", Json::object()) &&
                     !command_edits_scene("timeline.check", Json::object()) &&
                     command_edits_scene("timeline.play", Json::object()) &&
                     command_edits_scene("timeline.seek", Json::object()),
                 "the file-only timeline commands do not edit the scene; timeline.play and seek act on the world");
        timeline_set_playhead(3.5);
    });
    wait_until([this] {
        return timeline_.preview.posed && !timeline_.preview.dirty &&
               std::fabs(timeline_.preview.playhead - 3.5) < 1e-6;
    });
    step(3, [this, ortho, project_file] {
        at_check(std::fabs(ortho() - 275.0f) < 0.5f,
                 "posed at 3.5 s again (orthoSize " + std::to_string(ortho()) + ")");
        at_check(save_scene_now(), "the scene saves while the preview is posed");
        at_check(read_file(project_file(scenePath_)).find("275") == std::string::npos,
                 "...and the saved scene holds the rest value, not the pose");
        at_check(!timeline_.preview.posed, "...the pose was lifted for the save");
    });
    wait_until([this] { return timeline_.preview.posed && !timeline_.preview.dirty; });
    step(3, [this, ortho] {
        std::string err;
        const CommandResult r = edit_command("at:ortho2", "scene.set_component",
                                             field_edit_args("camera", "Camera", "orthoSize", Json(120.0)), &err);
        at_check(r.ok, "a scene edit while posed: " + err);
        timeline_unpose();
        at_check(std::fabs(ortho() - 120.0f) < 1e-3f,
                 "...changes the rest value (120), not the pose (it is " + std::to_string(ortho()) + ")");
    });
    wait_until([this] { return timeline_.preview.posed && !timeline_.preview.dirty; });
    step(3, [this] { undo(); });
    step(3, [this, ortho] {
        timeline_unpose();
        at_check(std::fabs(ortho() - 100.0f) < 1e-3f,
                 "undo while posed gives back the value before the edit (100; it is " + std::to_string(ortho()) + ")");
    });
    wait_until([this] { return timeline_.preview.posed && !timeline_.preview.dirty; });
    step(3, [this] { play(); });
    step(5, [this, ortho] {
        at_check(!timeline_.preview.posed, "Play lifts the pose");
        at_check(std::fabs(ortho() - 100.0f) < 1e-3f,
                 "...and the game starts from the rest values (it is " + std::to_string(ortho()) + ")");
        stop();
    });
    wait_until([this] { return timeline_.preview.posed && !timeline_.preview.dirty; });
    step(3, [this, ortho] {
        timeline_unpose();
        at_check(std::fabs(ortho() - 100.0f) < 1e-3f, "Stop brings the scene back with its rest values");
        dirty_ = false;  // the edit above and its undo are the test's own: from here on the checks ask again
    });

    // ---- Check: a track on an entity that does not exist. The panel is narrower than its toolbar: Check and Delete still show.
    step(2, [this] {
        toolui::DockLayout& layout = shell_->layout();
        const toolui::DockNode* side = layout.group_of("inspector");
        at_check(side != nullptr, "the Inspector is open: the Timeline joins its column");
        if (!side) return;
        layout.move(shell_->panels(), "timeline", "", {side->id, toolui::DockZone::Into, -1});
        // The column that holds that group, wherever it is in the tree: its size is its width.
        const std::uint32_t tree = layout.group_of("timeline")->id;
        std::function<std::uint32_t(const toolui::DockNode&)> column_of =
            [&column_of, tree](const toolui::DockNode& n) -> std::uint32_t {
            for (const toolui::DockNode& child : n.children) {
                if (child.id == tree) return n.id;
                if (const std::uint32_t found = column_of(child)) return found;
            }
            return 0;
        };
        if (const std::uint32_t column = column_of(layout.root())) layout.set_sizes({{column, 380.0f}});
        focus_window("Timeline");
    });
    wait_until([this] {
        const std::optional<Rect> w = at_panel_rect("Timeline");
        return w && w->w < 430 && at_visible("tl:check");
    });
    step(3, [this] {
        const std::optional<Rect> w = at_panel_rect("Timeline");
        for (const char* name : {"tl:check", "tl:delete", "tl:add", "tl:addtrack"}) {
            const Vec2 p = at_widget(name);
            at_check(w && p.x > w->x && p.x < w->x + w->w && p.y > w->y && p.y < w->y + w->h,
                     std::string("in a narrow panel the toolbar wraps: ") + name + " is inside the panel");
        }
    });
    step(3, [this] {
        std::string err;
        const bool ok = timeline_edit(
            "at:ghost",
            {{"timeline.add_track",
              Json::object({{"path", timeline_.model.path},
                            {"kind", "property"},
                            {"name", "ghost"},
                            {"entity", "nobody"},
                            {"component", "Transform"},
                            {"field", "position"},
                            {"keys", Json::array({Json::object({{"t", 0.0}, {"value", Json::array({0, 0, 0})}})})}})}},
            &err);
        at_check(ok, "a track on the entity 'nobody' was added: " + err);
    });
    wait_until([this] { return at_visible("tl:check"); });
    click_widget("tl:check");
    wait_until([this] { return timeline_.checked; });
    // The issue list of a 420 px panel may sit below its visible part: widen the panel again before the click on an issue.
    step(3, [this, rowWas] {
        toolui::DockLayout& layout = shell_->layout();
        if (const toolui::DockNode* row = layout.group_of("console")) {
            layout.move(shell_->panels(), "timeline", "", {row->id, toolui::DockZone::Into, -1});
            layout.set_sizes({{rowWas->first, 560.0f}});
        }
        focus_window("Timeline");
    });
    wait_until([this] {
        const std::optional<Rect> w = at_panel_rect("Timeline");
        return w && w->w > 430 && at_visible("tl:issue:0");
    });
    step(3, [this] {
        bool named = false;
        for (const CutsceneIssue& is : timeline_.issues)
            if (is.error && is.track == 2) named = true;
        at_check(named, "Check lists the track whose entity does not resolve, with its track index");
    });
    click_widget("tl:issue:0");
    step(4, [this] {
        at_check(timeline_.model.selectedTrack == 2, "a click on the issue selects its track (it is " +
                                                         std::to_string(timeline_.model.selectedTrack) + ")");
        at_check(!dirty_, "...the scene never changed in this section");
        showTimeline_ = false;
    });
    step(3, [this] {
        timeline_unpose();
        showTimeline_ = true;
        focus_window("Timeline");
    });

    // ---- the sound of the preview: a sound item at 0.2 s starts when Play passes it, and Stop silences the preview
    wait_until([this] { return at_visible("tl:play") && timeline_.model.doc() != nullptr; });
    step(3, [this] {
        std::string err;
        const bool ok = timeline_edit(
            "at:sound",
            {{"timeline.add_track",
              Json::object(
                  {{"path", timeline_.model.path},
                   {"kind", "sound"},
                   {"name", "sfx"},
                   {"items", Json::array({Json::object({{"at", 0.2}, {"sound", "assets/sounds/none.wav"}})})}})}},
            &err);
        at_check(ok, "a sound track with one sound at 0.2 s was added: " + err);
        timeline_set_playhead(0.0);
        timeline_.preview.active = false;
        timeline_.preview.soundFires = 0;
    });
    click_widget("tl:play");
    wait_until([this] { return timeline_.preview.soundFires >= 1; });
    step(3, [this] {
        at_check(timeline_.preview.playing && timeline_.preview.sound.running, "Play runs the preview's sound");
        at_check(timeline_.preview.soundFires == 1,
                 "...the sound item started once (" + std::to_string(timeline_.preview.soundFires) + ")");
    });
    click_widget("tl:stop");
    step(3, [this] {
        at_check(!timeline_.preview.playing && !timeline_.preview.sound.running, "Stop silences the preview");
        at_check(timeline_.preview.soundFires == 1, "...and the sound item did not start again");
        timeline_unpose();
    });

    // ---- music: a jump of the playhead during Play silences it and the music restarts at the new time; a panel that is
    // collapsed (or hidden behind another tab) cannot be stopped by the user, so it stops the preview itself
    step(3, [this] {
        std::string err;
        const bool ok = timeline_edit(
            "at:music",
            {{"timeline.add_track",
              Json::object({{"path", timeline_.model.path},
                            {"kind", "music"},
                            {"name", "theme"},
                            {"items", Json::array({Json::object(
                                          {{"at", 0.0}, {"duration", 4.0}, {"music", "assets/blip.wav"}})})}})}},
            &err);
        at_check(ok, "a music track was added: " + err);
        timeline_set_playhead(0.0);
        timeline_.preview.musicStarts = 0;
    });
    click_widget("tl:play");
    wait_until([this] { return timeline_.preview.musicStarts >= 1 && timeline_.preview.playhead > 0.3; });
    step(3, [this] {
        at_check(timeline_.preview.playing && !timeline_.preview.sound.musicFile.empty(), "Play starts the music item");
        timeline_set_playhead(0.1);
        at_check(!timeline_.preview.sound.running && timeline_.preview.sound.musicFile.empty(),
                 "a jump of the playhead silences the music");
    });
    wait_until([this] {
        return timeline_.preview.sound.running && !timeline_.preview.sound.musicFile.empty() &&
               timeline_.preview.musicStarts >= 2;
    });
    step(3, [this] {
        at_check(timeline_.preview.playing, "...and Play goes on, starting the music again");
        shell_->layout().activate("console");  // another tab of the row comes to the front
    });
    wait_until([this] { return !timeline_.preview.playing && !timeline_.preview.sound.running; });
    step(3, [this] {
        at_check(timeline_.preview.sound.musicFile.empty() && !timeline_.preview.active,
                 "a Timeline panel behind another tab stops the preview and its music");
        shell_->layout().activate("timeline");
        timeline_unpose();
    });
    wait_until([this] { return at_visible("tl:play"); });

    // ---- a project switch with the preview posed: the pose goes back first, the panel starts over in the new project
    step(3, [this] {
        timeline_set_playhead(3.5);
        showTimeline_ = true;
    });
    wait_until(
        [this] { return timeline_.preview.posed && !timeline_.preview.dirty && !timeline_.preview.saved.empty(); });
    step(3, [this, ortho] {
        at_check(std::fabs(ortho() - 275.0f) < 0.5f, "the preview is posed before the project is opened again");
        open_project(projectDir_);
    });
    wait_until([this] { return engine_ && pendingOpen_.empty() && !pendingWelcome_ && atReopenIn_ == 0; });
    step(4, [this, ortho, rowWas] {
        if (rowWas->first) shell_->layout().set_sizes({{rowWas->first, rowWas->second}});
        at_check(!timeline_.preview.posed && timeline_.preview.saved.empty() && timeline_.model.path.empty() &&
                     timeline_.model.doc() == nullptr,
                 "opening a project starts the Timeline panel over (nothing of the old world is kept)");
        at_check(!timeline_.preview.active && !timeline_.preview.playing && !timeline_.preview.sound.running,
                 "...with no preview running");
        at_check(std::fabs(ortho() - 275.0f) > 1.0f,
                 "...and the new world has no pose in it (orthoSize " + std::to_string(ortho()) + ")");
        showTimeline_ = false;
    });
}

}  // namespace fa::editor
