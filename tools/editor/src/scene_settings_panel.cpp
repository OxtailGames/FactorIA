// The Scene settings section of the Inspector (the level's row of the Hierarchy): the SceneSettings of the open scene
// (the scene file's "settings": sky, fog, ambient light, gravity, music, colour space) drawn from the reflection with
// the Inspector's own field drawers, but for the scene itself. A sky material (skyMaterial) shows its params typed by
// material.info. Nothing here writes the world directly: every edit is a scene.set_component call with component
// "SceneSettings" and no id, through Editor::edit_command, so it is one undo step, marks the scene dirty and reaches the
// scene file like any other edit. The rules (the groups, the arguments of an edit, what is said about the sky material)
// are in scene_settings_model.h and tested without a window.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <format>
#include <functional>

#include "editor_internal.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "inspector_drawers.h"
#include "level_sections.h"
#include "scene_settings_model.h"
#include "tool_parts.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;

namespace {

std::string settings_field_tip(const FieldInfo& f) {
    std::string tip = f.doc;
    if (field_has_range(f)) {
        char buf[96];
        std::snprintf(buf, sizeof buf, "\nRange: %g to %g", double(f.minValue), double(f.maxValue));
        tip += buf;
    }
    return tip;
}

// What the drawers ask, for the settings of the scene: all of it as the Inspector answers, but the edit.
class SettingsHost final : public InspectorHost {
public:
    SettingsHost(InspectorHost& base, std::function<void(const std::string&, const InspectorChange&)> edit)
        : base_(base), edit_(std::move(edit)) {}
    toolui::ColorAt dropper() override { return base_.dropper(); }
    std::span<const toolui::DropOption> asset_options(const std::string& type, bool looked,
                                                      std::uint64_t& revision) override {
        return base_.asset_options(type, looked, revision);
    }
    std::span<const toolui::DropOption> entities(std::uint64_t& revision) override { return base_.entities(revision); }
    std::string entity_label(const std::string& id) override { return base_.entity_label(id); }
    void show_entity(const std::string& id) override { base_.show_entity(id); }
    void show_asset(const std::string& path) override { base_.show_asset(path); }
    std::string asset_note(const std::string& type, const std::string& path) override {
        return base_.asset_note(type, path);
    }
    Json full_value(const std::string& component, const std::string& field) override {
        return base_.full_value(component, field);
    }
    FieldRange range(const std::string& component, const std::string& field, std::size_t from,
                     std::size_t count) override {
        return base_.range(component, field, from, count);
    }
    Result<Json> material_info(const std::string& path) override { return base_.material_info(path); }
    void edit(const std::string&, const std::string& field, const InspectorChange& change) override {
        edit_(field, change);
    }
    void named(const std::string& name, std::string_view node, bool enabled) override {
        base_.named(name, node, enabled);
    }

private:
    InspectorHost& base_;
    std::function<void(const std::string&, const InspectorChange&)> edit_;
};

}  // namespace

bool Editor::scene_settings_edit(const std::string& field, const Json& value, bool merge, std::string* error) {
    if (!engine_) return false;
    std::string err;
    CommandResult r = edit_command("insp:" + inspEntity_ + ":SceneSettings." + field, "scene.set_component",
                                   settings_edit_args(field, value, merge), &err);
    if (r.ok)
        inspErrors_.erase("SceneSettings." + field);
    else
        inspErrors_["SceneSettings." + field] = err;
    if (error) *error = err;
    return r.ok;
}

bool Editor::scene_settings_reset(const std::string& field, std::string* error) {
    if (!engine_) return false;
    std::string err;
    CommandResult r = edit_command("sset:reset:" + field + ":" + std::to_string(uiFrame_), "scene.set_component",
                                   settings_reset_args(field), &err);
    if (r.ok)
        inspErrors_.erase("SceneSettings." + field);
    else
        inspErrors_["SceneSettings." + field] = err;
    if (error) *error = err;
    return r.ok;
}

bool Editor::tod_preview(double hour, std::string* error) {
    if (!engine_) return false;
    if (play_ != PlayState::Edit) {
        if (error)
            *error = "Stop the game first: the preview poses the scene in edit mode (the game runs its own clock).";
        return false;
    }
    std::string err;
    if (!todPreview_.pose(world(), hour, &err)) {
        todUi_.active = todUi_.play = false;
        if (error) *error = err;
        return false;
    }
    todUi_.active = true;
    todUi_.generation = world().scene_generation();
    todUi_.hour = todPreview_.hour();
    todUi_.dirtyPose = false;
    scenePicture_.touch();  // the previewed hour is written past the scene's revision
    return true;
}

void Editor::tod_unpose() {
    if (!todPreview_.posed()) return;
    if (engine_) todPreview_.unpose(world());
    scenePicture_.touch();
    todUi_.dirtyPose = todUi_.active;  // the section poses again at the next frame
}

void Editor::tod_close() {
    if (todPreview_.posed() && engine_) {
        todPreview_.unpose(world());
        scenePicture_.touch();
    }
    todUi_.active = todUi_.play = todUi_.dirtyPose = false;
}

bool Editor::tod_set_start_time(std::string* error) {
    if (!engine_ || !todUi_.active) {
        if (error) *error = "There is no preview: move the hour first.";
        return false;
    }
    const Entity e = TimeOfDayPreview::driver(world());
    if (e.is_null()) {
        if (error) *error = "The scene has no active TimeOfDay.";
        return false;
    }
    const double hour = todUi_.hour;
    const std::string id = world().id_of(e);
    std::string err;
    CommandResult r = edit_command(
        "tod:start:" + std::to_string(uiFrame_), "scene.set_component",
        Json::object({{"id", id}, {"component", "TimeOfDay"}, {"fields", Json::object({{"time", float(hour)}})}}),
        &err);
    if (!r.ok) {
        if (error) *error = err;
        return false;
    }
    todUi_.dirtyPose = true;  // the edit took the pose away (the authored time is now the hour): pose again
    return true;
}

void Editor::declare_time_of_day(toolui::Ui& ui, InspectorHost& host) {
    const Entity driver = TimeOfDayPreview::driver(world());
    if (driver.is_null()) return;
    LevelSections& s = level_state();
    const ToolNamed named = [&host](std::string_view name, std::string_view node) {
        host.named(std::string(name), node, true);
    };
    toolui::SectionProps head;
    head.name = "editor.sceneRow.todTitle"_k;
    head.tooltip = "editor.sceneRow.todTip"_k;
    head.open = s.timeOfDayOpen;
    tool_mark(ui, named, "tod:section", "tod");
    const toolui::SectionResult section = toolui::section_begin(ui, "tod", head);
    if (section.changed) {
        s.timeOfDayOpen = section.open;
        ui.invalidate();
    }
    if (section.open && play_ != PlayState::Edit) {
        panel_note(ui, "playing", "editor.sceneRow.todPlaying"_k);
    } else if (section.open) {
        const TimeOfDay* authored = world().get<TimeOfDay>(driver);
        float hour = float(todUi_.active ? todUi_.hour : (authored ? double(authored->time) : 12.0));
        tool_row(ui, "hour-row", "editor.sceneRow.hour"_k);
        tool_mark(ui, named, "tod:hour", "hour");
        if (tool_slider(ui, "hour", "editor.sceneRow.hour"_k, hour, 0.0f, 24.0f, 0.01, 2,
                        "editor.sceneRow.hourTip"_k)) {
            std::string err;
            if (!tod_preview(double(hour), &err)) notify(err, 1);
            ui.invalidate();
        }
        const int minutes = int(std::floor(double(hour) * 60.0 + 0.5)) % (24 * 60);
        ui.text("clock", literal_text(std::format("{:02}:{:02}", minutes / 60, minutes % 60)),
                toolui::TextLook{.tabular = true});
        ui.close();

        bool playDay = todUi_.play;
        tool_mark(ui, named, "tod:play", "play");
        if (tool_check(ui, "play", "editor.sceneRow.playDay"_k, playDay, "editor.sceneRow.playDayTip"_k)) {
            todUi_.play = playDay;
            std::string err;
            if (playDay && !todUi_.active && !tod_preview(double(hour), &err)) notify(err, 1);
            ui.invalidate();
        }
        tool_row(ui, "speed-row", "editor.sceneRow.speed"_k);
        tool_mark(ui, named, "tod:speed", "speed");
        toolui::NumberFieldProps speed;
        speed.name = "editor.sceneRow.speed"_k;
        speed.value = double(todUi_.speed);
        speed.min = 0.05;
        speed.max = 24.0;
        speed.decimals = 2;
        speed.unit = "h/s";
        speed.tooltip = "editor.sceneRow.speedTip"_k;
        speed.layout = tool_field_layout();
        if (const toolui::NumberFieldResult r = toolui::number_field(ui, "speed", speed); r.changed)
            todUi_.speed = std::clamp(float(r.value), 0.05f, 24.0f);
        ui.close();

        const bool previewing = todUi_.active;
        ui.row("buttons", panel_wrapping_row());
        toolui::ButtonProps set;
        set.name = "editor.sceneRow.setStart"_k;
        set.tooltip = "editor.sceneRow.setStartTip"_k;
        set.enabled = previewing;
        set.reason = "editor.sceneRow.noPreview"_k;
        tool_mark(ui, named, "tod:setstart", "setstart");
        if (toolui::button(ui, "setstart", set).clicked) {
            std::string err;
            if (!tod_set_start_time(&err)) notify(err, 1);
            ui.invalidate();
        }
        toolui::ButtonProps stop;
        stop.name = "editor.sceneRow.stopPreview"_k;
        stop.tooltip = "editor.sceneRow.stopPreviewTip"_k;
        stop.enabled = previewing;
        stop.reason = "editor.sceneRow.noPreview"_k;
        tool_mark(ui, named, "tod:stop", "stop");
        if (toolui::button(ui, "stop", stop).clicked) {
            tod_close();
            ui.invalidate();
        }
        ui.close();
        if (previewing) {
            tool_mark(ui, named, "tod:previewing", "previewing");
            panel_note(ui, "previewing", "editor.sceneRow.previewing"_k);
        }
    }
    toolui::section_end(ui, section);
}

void Editor::declare_scene_settings_section(toolui::Ui& ui, InspectorHost& host, const InspectorDrawers& drawers) {
    const TypeInfo* type = TypeRegistry::global().find("SceneSettings");
    if (!engine_ || !type) return;
    LevelSections& s = level_state();
    toolui::SectionProps head;
    head.name = "editor.panel.sceneSettings"_k;
    head.open = s.settingsOpen;
    host.named("sset:section", ui.child_id("fold"), true);
    const toolui::SectionResult section = toolui::section_begin(ui, "fold", head);
    if (section.changed) {
        s.settingsOpen = section.open;
        ui.invalidate();
    }
    if (!section.open) {
        toolui::section_end(ui, section);
        return;
    }
    panel_note(ui, "intro", "editor.sceneRow.settingsNote"_k);
    if (play_ != PlayState::Edit) panel_note(ui, "playing", "editor.sceneRow.playNote"_k, false, true, false);
    declare_time_of_day(ui, host);

    static const Json defaults = settings_defaults(*type);
    static const Json kNone;
    Json current = settings_values(*type, &world().settings());
    if (current != s.values) {
        s.values = std::move(current);
        ++s.readAt;
    }
    const Json& values = s.values;
    SettingsHost settings(host, [this](const std::string& field, const InspectorChange& change) {
        if (change.value) {
            Json next = *change.value;
            const bool params = !material_field_of_params(field).empty() && next.is_object();
            if (change.parts != 0 && next.is_array()) {  // the numbers of a vector that were not given stay
                const Json now = settings_values(*TypeRegistry::global().find("SceneSettings"), &world().settings());
                if (now.contains(field) && now.at(field).is_array() && now.at(field).size() == next.size())
                    for (std::size_t i = 0; i < next.size(); ++i)
                        if ((change.parts & (1u << i)) == 0) next[i] = now.at(field)[i];
            }
            scene_settings_edit(field, next, params);
        }
        if (change.done) lastEditKey_.clear();  // what comes next is another undo step
    });
    const auto value_of = [&values](std::string_view name) -> const Json* {
        const auto found = values.find(std::string(name));
        return found == values.end() ? nullptr : &*found;
    };

    for (const SettingsGroup& group : settings_groups(*type)) {
        toolui::SectionProps fold;
        fold.name = literal_text(group.title);
        fold.tooltip = literal_text(group.hint);
        fold.open = !s.closedGroups.contains(group.title);
        const std::string key = "group-" + group.title;
        const toolui::SectionResult open = toolui::section_begin(ui, key, fold);
        if (open.changed) {
            if (open.open)
                s.closedGroups.erase(group.title);
            else
                s.closedGroups.insert(group.title);
            ui.invalidate();
        }
        for (const FieldInfo* info : group.fields) {
            if (!open.open) break;
            const FieldInfo& f = *info;
            const std::string path = "SceneSettings." + f.name;
            const Json* found = value_of(f.name);
            const Json& value = found ? *found : kNone;
            const bool changed = found && defaults.contains(f.name) && value != defaults.at(f.name);
            const std::string rowId = ui.child_id(f.name);
            host.named("sset:label:" + f.name, rowId + "/name", true);
            toolui::FormRowProps props;
            props.name = literal_text(f.name);
            props.changed = changed;
            props.resettable = changed;
            const std::string tip = settings_field_tip(f) + "\n" +
                                    ui.strings().resolve(changed ? "editor.sceneRow.changed"_k
                                                                 : "editor.sceneRow.default"_k);
            props.tooltip = literal_text(tip);
            const auto control = [&] {
                const FieldMix mix{};
                InspectorField field{ui, settings, path, *type, f, value, mix, !f.readOnly, "", tip, s.readAt};
                field.sibling = value_of;
                const InspectorChange change = draw_inspector_field(drawers, field);
                if ((change.value || change.done) && !f.readOnly) settings.edit(type->name, f.name, change);
            };
            if (changed) host.named("sset:reset:" + f.name, rowId + "/reset", true);
            bool reset = false;
            if (material_field_of_params(f.name).empty()) {
                reset = toolui::form_row(ui, f.name, props, control).reset;
            } else {
                // The params of a material are rows of their own: the whole width, under their field's name.
                reset = toolui::form_row(ui, f.name, props, [] {}).reset;
                toolui::Layout column;
                column.gap = toolui::Space::X4;
                ui.column("params-" + f.name, column);
                control();
                ui.close();
            }
            if (reset) {
                scene_settings_reset(f.name);
                ui.invalidate();
            }
            if (f.name == "skyMaterial" && value.is_string() && !value.get_ref<const std::string&>().empty()) {
                const std::string& material = value.get_ref<const std::string&>();
                // The renderer builds a material a frame or two after it is named: one more look, then none.
                std::size_t key2 = std::hash<std::string>{}(material) ^ std::size_t(files_revision());
                if (key2 != s.noteKey) {
                    s.noteKey = key2;
                    ui.wake_in(0.6);
                }
                if (assetReportAt_ + 0.5 < time_ || assetReport_.is_null()) {
                    assetReportAt_ = time_;
                    assetReport_ = engine_->renderer() ? engine_->renderer()->asset_report() : Json::object();
                }
                const MaterialInfoEntry& entry = material_info_for(material);
                const SkyMaterialNote note =
                    sky_material_note(material, entry.info, entry.error, material_build_error(assetReport_, material));
                if (note.level != SkyMaterialNote::Level::None) {
                    host.named("sset:note", ui.child_id("sky-note"), true);
                    panel_note(ui, "sky-note", literal_text(note.text), note.level == SkyMaterialNote::Level::Error,
                               true, false);
                }
            }
            if (const auto error = inspErrors_.find(path); error != inspErrors_.end()) {
                host.named("sset:error:" + f.name, ui.child_id("error-" + f.name), true);
                panel_note(ui, "error-" + f.name, literal_text(error->second), true);
            }
        }
        toolui::section_end(ui, open);
    }
    toolui::section_end(ui, section);
}

}  // namespace fa::editor
