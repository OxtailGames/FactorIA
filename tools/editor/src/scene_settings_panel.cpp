// The Scene settings panel (Panels > Scene settings): the SceneSettings of the open scene (the scene file's "settings":
// sky, fog, ambient light, gravity, music, colour space) drawn from the reflection, the way the Inspector draws a
// component, but for the scene itself. A sky material (skyMaterial) shows its params typed by material.info, through
// the Inspector's own draw_material_params. Nothing here writes the world directly: every edit is a scene.set_component
// call with component "SceneSettings" and no id, through Editor::edit_command, so it is one undo step, marks the scene
// dirty and reaches the scene file like any other edit. The rules (the groups, the arguments of an edit, what is said
// about the sky material) are in scene_settings_model.h and tested without a window.
#include <algorithm>
#include <cmath>
#include <cstdio>

#include "editor_internal.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "imgui_internal.h"
#include "scene_settings_model.h"

namespace fa::editor {

namespace {

// The tooltip of the widget just drawn.
void settings_tip(const std::string& text) {
    if (text.empty() || !ImGui::BeginItemTooltip()) return;
    ImGui::PushTextWrapPos(ImGui::GetFontSize() * 28.0f);
    ImGui::TextUnformatted(text.c_str());
    ImGui::PopTextWrapPos();
    ImGui::EndTooltip();
}

std::string settings_field_tip(const FieldInfo& f) {
    std::string tip = f.doc;
    if (field_has_range(f)) {
        char buf[96];
        std::snprintf(buf, sizeof buf, "\nRange: %g to %g", double(f.minValue), double(f.maxValue));
        tip += buf;
    }
    return tip;
}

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

void Editor::draw_time_of_day_section() {
    // Open, Revert or another scene replaced the world while previewing: the preview belongs to the old one and ends, it is never
    // posed again on the new scene at the old hour.
    if (todUi_.active && todUi_.generation != world().scene_generation()) tod_close();
    const bool has = !TimeOfDayPreview::driver(world()).is_null();
    if (!has) {
        if (todUi_.active || todPreview_.posed()) tod_close();
        return;
    }
    ImGui::PushID("timeofday");
    const bool open = ImGui::CollapsingHeader("Time of day", ImGuiTreeNodeFlags_DefaultOpen);
    settings_tip(
        "Preview the day without changing the scene: the sun, the moon, the sky, the ambient light, the fog and the 2D "
        "tint of the viewport follow the hour. Nothing is saved or put on the undo stack until you press Set as start "
        "time. Hour events are not sent. The authored values are put back before a save; Play, Stop or closing the "
        "section ends the "
        "preview.");
    if (!open) {
        if (todUi_.active || todPreview_.posed()) tod_close();
        ImGui::PopID();
        return;
    }
    if (play_ != PlayState::Edit) {
        ImGui::TextDisabled("Stop the game to preview the day: the game runs its own clock.");
        ImGui::PopID();
        return;
    }
    // "Play the day": the hour moves by the real time of the frame times the speed.
    if (todUi_.active && todUi_.play) {
        keep_previewing();
        double h = todUi_.hour + double(ImGui::GetIO().DeltaTime) * double(todUi_.speed);
        h -= 24.0 * std::floor(h / 24.0);
        todUi_.hour = h;
        todUi_.dirtyPose = true;
    }
    const TimeOfDay* authored = world().get<TimeOfDay>(TimeOfDayPreview::driver(world()));
    float hour = float(todUi_.active ? todUi_.hour : (authored ? double(authored->time) : 12.0));
    ImGui::AlignTextToFramePadding();
    ImGui::TextUnformatted("Hour");
    ImGui::SameLine();
    ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x - ImGui::CalcTextSize("00:00").x - 16.0f);
    if (ImGui::SliderFloat("##hour", &hour, 0.0f, 24.0f, "%.2f h")) tod_preview(double(hour));
    at_track("tod:hour");
    settings_tip("The hour of the day, 0 to 24 (6.5 = half past six in the morning). Moving it starts the preview.");
    ImGui::SameLine();
    const int totalMinutes = int(std::floor(double(hour) * 60.0 + 0.5)) % (24 * 60);
    ImGui::Text("%02d:%02d", totalMinutes / 60, totalMinutes % 60);

    bool playDay = todUi_.play;
    if (ImGui::Checkbox("Play the day", &playDay)) {
        todUi_.play = playDay;
        if (playDay && !todUi_.active) tod_preview(double(hour));
    }
    at_track("tod:play");
    settings_tip(
        "Advances the previewed hour every frame at the speed below. The scene and its clock are not changed.");
    ImGui::SameLine();
    ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x);
    ImGui::SliderFloat("##speed", &todUi_.speed, 0.05f, 24.0f, "%.2f game h/s", ImGuiSliderFlags_Logarithmic);
    at_track("tod:speed");
    settings_tip("Game hours that pass in one real second while the day plays (1 = a day in 24 seconds).");

    const bool previewing = todUi_.active;
    ImGui::BeginDisabled(!previewing);
    if (ImGui::Button("Set as start time")) {
        std::string err;
        if (!tod_set_start_time(&err)) notify(err, 1);
    }
    at_track("tod:setstart");
    ImGui::EndDisabled();
    settings_tip("Writes the previewed hour into TimeOfDay.time (the hour the game starts at): one undo step, the same "
                 "as editing the field in the Inspector.");
    ImGui::SameLine();
    ImGui::BeginDisabled(!previewing);
    if (ImGui::Button("Stop preview")) tod_close();
    at_track("tod:stop");
    ImGui::EndDisabled();
    settings_tip("Puts the scene's own values back (what is in the scene file).");
    if (previewing) ImGui::TextDisabled("Previewing: the scene itself is not changed.");
    // Pose (again) after a scrub, a step of the day or an edit that took the pose away.
    if (todUi_.active && (todUi_.dirtyPose || !todPreview_.posed())) {
        std::string err;
        if (!tod_preview(todUi_.hour, &err)) notify(err, 1);
    }
    ImGui::PopID();
}

void Editor::draw_scene_settings_panel() {
    first_floating_window(ImVec2(180, 60), ImVec2(430, 540));
    if (!begin_panel("sceneSettings", "Scene settings")) {
        ImGui::End();
        return;
    }
    const TypeInfo* type = TypeRegistry::global().find("SceneSettings");
    if (!engine_ || !type) {
        ImGui::TextDisabled("Open a project to edit the settings of its scene.");
        ImGui::End();
        return;
    }
    ImGui::TextDisabled("The settings of the whole scene. Every change is one undo step.");
    draw_play_banner(*this);
    draw_time_of_day_section();
    static const Json defaults = settings_defaults(*type);
    const Json cur = settings_values(*type, &world().settings());

    for (const SettingsGroup& g : settings_groups(*type)) {
        ImGui::PushID(g.title.c_str());
        const bool open = ImGui::CollapsingHeader(g.title.c_str(), ImGuiTreeNodeFlags_DefaultOpen);
        settings_tip(g.hint);
        if (open && ImGui::BeginTable("##fields", 2, ImGuiTableFlags_SizingStretchProp)) {
            ImGui::TableSetupColumn("name", ImGuiTableColumnFlags_WidthStretch, 0.34f);
            ImGui::TableSetupColumn("value", ImGuiTableColumnFlags_WidthStretch, 0.66f);
            for (const FieldInfo* fp : g.fields) {
                const FieldInfo& f = *fp;
                const std::string key = "SceneSettings." + f.name;
                const Json value = cur.contains(f.name) ? cur[f.name] : Json(nullptr);
                const bool changed = cur.contains(f.name) && defaults.contains(f.name) && value != defaults[f.name];
                ImGui::TableNextRow();
                ImGui::TableSetColumnIndex(0);
                ImGui::AlignTextToFramePadding();
                ImGui::PushID(f.name.c_str());
                ImGui::TextUnformatted((f.name + (changed ? " *" : "")).c_str());
                at_track("sset:label:" + f.name);
                settings_tip(settings_field_tip(f) + (changed ? "\nChanged from the default." : "\nThe default."));
                ImGui::PopID();
                ImGui::TableSetColumnIndex(1);
                if (!material_field_of_params(f.name).empty()) {
                    draw_material_params(kNullEntity, cur, "SceneSettings", f.name);
                } else {
                    Json out;
                    if (draw_field_widget(key, f, value, f.readOnly, out)) scene_settings_edit(f.name, out);
                }
                if (f.name == "skyMaterial" && value.is_string() && !value.get<std::string>().empty()) {
                    const std::string path = value.get<std::string>();
                    if (assetReportAt_ + 0.5 < time_ || assetReport_.is_null()) {
                        assetReportAt_ = time_;
                        assetReport_ =
                            engine_ && engine_->renderer() ? engine_->renderer()->asset_report() : Json::object();
                    }
                    const MaterialInfoEntry& info = material_info_for(path);
                    const SkyMaterialNote note =
                        sky_material_note(path, info.info, info.error, material_build_error(assetReport_, path));
                    if (note.level != SkyMaterialNote::Level::None) {
                        const ImVec4 colour = note.level == SkyMaterialNote::Level::Error     ? kStatusFailed
                                              : note.level == SkyMaterialNote::Level::Warning ? kStatusWarn
                                                                                              : kStatusReady;
                        ImGui::PushStyleColor(ImGuiCol_Text, colour);
                        ImGui::TextWrapped("%s", note.text.c_str());
                        ImGui::PopStyleColor();
                        at_track("sset:note");
                    }
                }
                if (auto it = inspErrors_.find(key); it != inspErrors_.end()) {
                    ImGui::PushStyleColor(ImGuiCol_Text, kStatusFailed);
                    ImGui::TextWrapped("%s", it->second.c_str());
                    ImGui::PopStyleColor();
                }
                if (changed) {
                    ImGui::PushID(f.name.c_str());
                    if (ImGui::SmallButton("Reset")) scene_settings_reset(f.name);
                    at_track("sset:reset:" + f.name);
                    settings_tip("Back to the default (an undo step: Undo brings the value back).");
                    ImGui::PopID();
                }
            }
            ImGui::EndTable();
        }
        ImGui::PopID();
    }
    ImGui::End();
}

}  // namespace fa::editor
