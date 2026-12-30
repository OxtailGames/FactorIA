// Autotest section Q3: the Scene settings panel (Panels > Scene settings, scene_settings_panel.cpp). It opens the panel
// from the menu, picks a sky material (the panel's own scene.set_component path), sees the material's params typed by
// material.info, sets one, takes it back with the param's Reset button and the material back with the field's Reset
// button (real clicks), undoes every step, and checks that a refused value changes nothing and leaves no undo step.
// Every wait counts frames or state; the panel is made to fit a 1024 x 642 window.
#include <memory>

#include <sokol_app.h>

#include "autotest_common.h"
#include "editor_internal.h"
#include "scene_settings_model.h"

namespace fa::editor {

using namespace at_support;

namespace {

const char* const kAtSkyMaterial = R"({
  "format": "factoria.material/1",
  "kind": "sky",
  "doc": "Editor autotest: a flat sky tinted by one color.",
  "shader": "shaders/at_sky.sky.glsl",
  "params": {
    "tint": { "type": "color", "default": [0.2, 0.4, 1.0, 1.0], "doc": "The sky color." },
    "strength": { "type": "float", "default": 1.0, "min": 0.0, "max": 2.0, "doc": "How strongly the tint shows." }
  }
})";
const char* const kAtSkySnippet =
    "void sky(in SkyInput i, inout SkySurface s) {\n    s.color = tint.rgb * strength;\n}\n";

}  // namespace

void Editor::at_section_Q3(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto depth0 = std::make_shared<std::size_t>(0);
    step(2, [this, project_file, depth0] {
        stop();
        write_file(project_file("materials/at_sky.material.json"), kAtSkyMaterial);
        write_file(project_file("shaders/at_sky.sky.glsl"), kAtSkySnippet);
        project_files_changed();
        levelAt_.reset();
        *depth0 = undo_depth();
    });
    open_panel_by_name("Scene settings");
    step(4, [this] {
        at_check(level_selected(), "Panels > Scene settings selects the level and shows its section");
        pendingFocus_ = "Inspector";
    });
    step(4, [this] {
        at_check(at_visible("sset:label:skyColor") && at_visible("sset:label:skyMaterial") &&
                     at_visible("sset:label:skyMaterialParams"),
                 "the section lists the sky fields: skyColor, skyMaterial and skyMaterialParams");
        at_check(!at_visible("sset:reset:skyMaterial"), "...and offers no Reset for a field at its default");
        pendingFocus_ = "Inspector";
    });

    // A sky material picked through the panel's own path: one undo step, and the params appear typed by material.info.
    step(2, [this, depth0] {
        std::string err;
        at_check(scene_settings_edit("skyMaterial", "materials/at_sky.material.json", false, &err),
                 "picking a sky material is accepted: " + err);
        at_check(world().settings().skyMaterial == "materials/at_sky.material.json",
                 "...and writes SceneSettings.skyMaterial");
        at_check(undo_depth() == *depth0 + 1, "...as one undo step");
    });
    step(6, [this] {
        at_check(at_visible("insp:SceneSettings:matparam:tint") && at_visible("insp:SceneSettings:matparam:strength"),
                 "the panel shows one control per param of the sky material, typed by material.info");
        at_check(at_visible("sset:note"), "...and says what the material is (a sky one)");
        at_check(at_visible("sset:reset:skyMaterial"), "...and a Reset appears for the field that changed");
        pendingFocus_ = "Inspector";
    });
    snap("editor_scene_settings.png");

    // A param: written under skyMaterialParams (merged, so the other params keep the material's default).
    step(2, [this, depth0] {
        std::string err;
        at_check(scene_settings_edit("skyMaterialParams", Json::object({{"strength", 1.5}}), true, &err),
                 "setting one param is accepted: " + err);
        const Json& p = world().settings().skyMaterialParams;
        at_check(p.is_object() && p.value("strength", 0.0) == 1.5 && !p.contains("tint"),
                 "...and writes only that param to SceneSettings.skyMaterialParams");
        at_check(undo_depth() == *depth0 + 2, "...as a second undo step");
        lastEditKey_
            .clear();  // what the control does when its gesture ends: the Reset below is another step, however soon
    });
    step(6, [this] {
        at_check(at_enabled("insp:SceneSettings:matreset:strength") && !at_enabled("insp:SceneSettings:matreset:tint"),
                 "the param's Reset is enabled for the overridden param only");
        pendingFocus_ = "Inspector";
    });
    scroll_to("insp:SceneSettings:matreset:strength", "Inspector");
    click("insp:SceneSettings:matreset:strength");
    step(4, [this, depth0] {
        const Json& p = world().settings().skyMaterialParams;
        at_check(!p.contains("strength"), "the param's Reset button removes the override from the scene settings");
        at_check(undo_depth() == *depth0 + 3, "...as one undo step");
        pendingFocus_ = "Inspector";
    });

    // The field's Reset: the material goes back to "" (the gradient), one step.
    scroll_to("sset:reset:skyMaterial", "Inspector");
    click("sset:reset:skyMaterial");
    step(4, [this, depth0] {
        at_check(world().settings().skyMaterial.empty(), "the field's Reset button puts skyMaterial back to \"\"");
        at_check(undo_depth() == *depth0 + 4, "...as one undo step");
    });
    step(4, [this] {
        at_check(!at_visible("insp:SceneSettings:matparam:tint"), "with no sky material the typed params are gone");
        pendingFocus_ = "Inspector";
    });

    // Undo walks the four steps back, redo forward again.
    step(2, [this] {
        undo();
        undo();
    });
    step(3, [this] {
        const SceneSettings& s = world().settings();
        at_check(s.skyMaterial == "materials/at_sky.material.json" && s.skyMaterialParams.is_object() &&
                     s.skyMaterialParams.value("strength", 0.0) == 1.5,
                 "two undos bring the sky material and the overridden param back");
        undo();
    });
    step(3, [this] {
        const SceneSettings& s = world().settings();
        at_check(s.skyMaterial == "materials/at_sky.material.json" && !s.skyMaterialParams.contains("strength"),
                 "a third takes the param's override away again");
        undo();
    });
    step(3, [this, depth0] {
        at_check(world().settings().skyMaterial.empty() && undo_depth() == *depth0,
                 "the fourth gives the scene its gradient again, as it was before the panel");
        redo();
    });
    step(3, [this] {
        at_check(world().settings().skyMaterial == "materials/at_sky.material.json",
                 "a redo picks the sky material again");
        undo();
    });

    // A colour through the same path, and what a refused value does: nothing, with no undo step.
    step(3, [this, depth0] {
        std::string err;
        at_check(scene_settings_edit("skyColor", Json::array({1.0, 0.0, 0.0, 1.0}), false, &err),
                 "a colour edit is accepted: " + err);
        at_check(world().settings().skyColor.r == 1.0f && world().settings().skyColor.g == 0.0f,
                 "...and writes SceneSettings.skyColor");
        at_check(undo_depth() == *depth0 + 1, "...as one undo step");
        const std::size_t depth = undo_depth();
        const bool refused = !scene_settings_edit("fogDensity", "thick", false, &err);
        at_check(refused && err.find("fogDensity") != std::string::npos,
                 "a value of the wrong type is refused, and the message names the field: " + err);
        at_check(!scene_settings_edit("nonsense", 1, false, &err) && err.find("nonsense") != std::string::npos,
                 "an unknown setting is refused and named: " + err);
        at_check(undo_depth() == depth, "...and a refused edit leaves no undo step");
        undo();
        pendingFocus_ = "Inspector";
    });
    step(3, [this, depth0] {
        at_check(world().settings().skyColor.r != 1.0f && undo_depth() == *depth0, "Undo brings the old colour back");
    });

    // The Time of day section: a scene with a TimeOfDay shows it; moving the hour poses the sun without dirtying the scene; closing
    // the section, a save and "Set as start time" put the authored values back or write the hour as one undo step.
    auto sunPitch = std::make_shared<float>(0.0f);
    step(3, [this, depth0] {
        std::string err;
        const char* ids[] = {"at_sun", "at_moon"};
        for (const char* id : ids) {
            CommandResult r = edit_command(
                std::string("at:tod:") + id, "scene.spawn",
                Json::object(
                    {{"id", id},
                     {"name", id},
                     {"components",
                      Json::object({{"Transform", Json::object({{"rotation", Json::array({-40, 0, 0})}})},
                                    {"Light", Json::object({{"type", "directional"}, {"intensity", 2.0}})}})}}),
                &err);
            at_check(r.ok, std::string("a directional light ") + id + " was spawned: " + err);
        }
        CommandResult r = edit_command(
            "at:tod:clock", "scene.spawn",
            Json::object(
                {{"id", "at_clock"},
                 {"name", "Clock"},
                 {"components",
                  Json::object(
                      {{"TimeOfDay",
                        Json::object({{"sun", "at_sun"}, {"moon", "at_moon"}, {"time", 9.0}, {"latitude", 45.0}})}})}}),
            &err);
        at_check(r.ok, "a TimeOfDay was spawned: " + err);
        at_check(undo_depth() == *depth0 + 3, "...three undo steps for the three entities");
        dirty_ = false;
        pendingFocus_ = "Inspector";
    });
    step(4, [this, sunPitch] {
        at_check(at_visible("tod:hour"), "a scene with a TimeOfDay shows the hour slider of the Time of day section");
        at_check(at_visible("tod:setstart"), "...and the Set as start time button");
        at_check(!todUi_.active, "nothing is previewed until the hour moves");
        const Entity sun = world().find_by_id("at_sun");
        *sunPitch = world().get<Transform>(sun)->rotation.x;
        std::string err;
        at_check(tod_preview(0.0, &err), "moving the hour to midnight poses the day: " + err);
    });
    step(3, [this, sunPitch] {
        const Entity sun = world().find_by_id("at_sun");
        at_check(std::abs(world().get<Transform>(sun)->rotation.x - *sunPitch) > 5.0f, "the sun moved with the hour");
        at_check(world().get<Light>(sun)->intensity < 0.01f, "...and is dark at midnight");
        at_check(!dirty_, "previewing the day leaves the scene without unsaved changes");
        at_check(todPreview_.posed() && todUi_.active, "the preview is on");
    });
    step(3, [this, depth0, sunPitch] {
        const std::size_t depth = undo_depth();
        std::string err;
        at_check(tod_set_start_time(&err), "Set as start time is accepted: " + err);
        at_check(undo_depth() == depth + 1, "...as one undo step");
        const Entity clock = world().find_by_id("at_clock");
        at_check(std::abs(world().get<TimeOfDay>(clock)->time) < 0.01f,
                 "...and writes the previewed hour into TimeOfDay.time");
        at_check(dirty_, "...which is a scene change (the hour is saved)");
        undo();
        at_check(std::abs(world().get<TimeOfDay>(clock)->time - 9.0f) < 0.01f, "Undo brings the old start time back");
        (void)depth0;
        (void)sunPitch;
    });
    // The commands an AI calls: editor.timeofday.preview {time} poses, a time out of range is refused with its pointer, and stop puts
    // the authored values back.
    step(3, [this, sunPitch] {
        const Entity sun = world().find_by_id("at_sun");
        dirty_ = false;  // the Undo above left the scene marked as changed
        CommandResult r = engine_->commands().call("editor.timeofday.preview", Json::object({{"time", 1.0}}));
        at_check(r.ok, "editor.timeofday.preview {time: 1} poses the day");
        at_check(todPreview_.posed() && std::abs(todPreview_.hour() - 1.0) < 1e-6, "...at that hour");
        at_check(std::abs(world().get<Transform>(sun)->rotation.x - *sunPitch) > 5.0f,
                 "...and the sun is somewhere else than authored");
        at_check(!dirty_, "...without dirtying the scene");
        r = engine_->commands().call("editor.timeofday.preview", Json::object({{"time", 30.0}}));
        at_check(!r.ok && r.error.dump().find("/time") != std::string::npos,
                 "a time of 30 is refused and the error names /time");
        r = engine_->commands().call("editor.timeofday.stop", Json::object());
        at_check(r.ok && !todPreview_.posed(), "editor.timeofday.stop puts the authored values back");
        at_check(std::abs(world().get<Transform>(sun)->rotation.x - *sunPitch) < 0.001f,
                 "...the sun is where it was authored");
    });
    step(4, [this, sunPitch] {
        const Entity sun = world().find_by_id("at_sun");
        tod_close();
        at_check(!todPreview_.posed() && !todUi_.active, "closing the preview ends it");
        at_check(std::abs(world().get<Transform>(sun)->rotation.x - *sunPitch) < 0.001f &&
                     world().get<Light>(sun)->intensity == 2.0f,
                 "...and gives the authored sun back exactly");
    });
    // Leaving the level ends a preview too: an entity selected is not the level.
    step(3, [this] {
        std::string err;
        at_check(tod_preview(3.0, &err), "a preview is on: " + err);
    });
    step(3, [this] { select_id("at_sun"); });
    step(4, [this] {
        at_check(!level_selected() && !at_visible("sset:label:skyColor"), "selecting an entity leaves the level");
        at_check(!todUi_.active && !todPreview_.posed(), "...and ends the preview");
    });
    // The level's row of the Hierarchy: a press selects it and no entity, Down goes back to the first entity.
    click("tree:level");
    step(4, [this] {
        at_check(level_selected() && selection_.empty(), "the level's row selects the level and no entity");
        at_check(at_visible("sset:label:skyColor"), "...and the Inspector shows its Scene settings");
    });
    step(2, [this] {
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_DOWN);
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_DOWN);
    });
    step(4, [this] {
        at_check(!level_selected() && !selection_.empty(), "Down on the level's row selects the first entity");
    });
    step(2, [this] {
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_HOME);
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_HOME);
    });
    step(4, [this] { at_check(level_selected(), "Home in the Hierarchy goes to the level's row"); });

    // Another scene (Revert here) ends a preview that is on, and never poses the new scene at the old hour.
    step(3, [this] {
        std::string err;
        at_check(tod_preview(3.0, &err), "a preview is on again: " + err);
        reload_scene_from_disk();
    });
    step(4, [this] {
        at_check(!todUi_.active && !todPreview_.posed(), "a scene reload ends the preview");
        at_check(TimeOfDayPreview::driver(world()).is_null(),
                 "...and the reloaded scene has no TimeOfDay, nothing was posed on it");
        at_check(!dirty_, "...and the scene stays unchanged");
    });
    step(3, [this] { levelAt_.reset(); });
    step(3, [this] { at_check(!at_visible("sset:label:skyColor"), "leaving the level removes it"); });
}

}  // namespace fa::editor
