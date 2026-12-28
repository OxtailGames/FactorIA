// What closing the project would lose, and every place that asks about it: the quit dialog, the question before another project (or
// the welcome screen) and the refusal of scene.load / scene.reload over unsaved changes.
#include "editor_internal.h"
#include "graph_model.h"
#include "settings_dock.h"

#include "sokol_app.h"

#include <format>

namespace fa::editor {

std::vector<UnsavedThing> Editor::unsaved_things() {
    std::vector<UnsavedThing> out;
    for (const auto& [scene, edits] : vehiclePanel_.edits)  // before the scene: applying them changes it
        out.push_back({std::format("Vehicle section: {} values changed during Play are not in '{}' yet.", edits.count(),
                                   scene.empty() ? std::string("the scene") : scene),
                       [this, scene] {
                           if (scene != scenePath_) {
                               notify("Open " + scene + " to apply the vehicle values changed during Play.", 2);
                               return false;
                           }
                           if (play_ != PlayState::Edit) stop(false);
                           return apply_vehicle_edits() && save_scene_now();
                       },
                       [this, scene] { vehiclePanel_.edits.erase(scene); }});
    if (has_unsaved_scene()) {
        out.push_back({"Scene '" + scenePath_ + "' has unsaved changes" +
                           (dirty() ? "." : " (terrain edits that are not written yet)."),
                       [this] {
                           if (play_ != PlayState::Edit)
                               stop();  // the edited scene is what gets written, not the game's copy
                           return save_scene_now();
                       },
                       [this] {
                           dirty_ = false;
                           cells_.reset();  // the loaded cells' changes are given up too
                           forget_unsaved_terrain();
                       }});
    }
    if (has_unsaved_dialogue())
        out.push_back({"Dialogue '" + dialogue_.model.path() + "' has unsaved changes.",
                       [this] { return dialogue_save(dialogue_.writeIds); }, [this] { dialogue_ = DialogueUi{}; }});
    if (has_unsaved_world_map())
        out.push_back({"World map '" + worldMap_.openPath + "' has unsaved strokes.",
                       [this] { return worldmap_save(); }, [this] { worldMap_ = WorldMapUi{}; }});
    if (graph_ && graph_->dirty())
        out.push_back({"Graph material '" + graph_->path() + "' has unsaved changes.",
                       [this] { return save_unsaved_graph(); }, [this] { graph_close_document(); }});
    if (platformSettings_.loaded() && platformSettings_.dirty())
        out.push_back({"Platform settings have unsaved changes.", [this] { return save_unsaved_platform_settings(); },
                       [this] { platformSettings_.clear(); }});
    if (settings_ && tool_servers_pending(settings_->tools))
        out.push_back({"Tool servers have unsaved changes.", [this] { return save_unsaved_tool_servers(); },
                       [this] { settings_->tools = {}; }, true});
    if (!projectDir_.empty() && graphicsDir_ == projectDir_ && !(graphicsWork_ == graphicsSaved_))
        out.push_back({"Graphics settings have unsaved changes.", [this] { return save_unsaved_graphics_settings(); },
                       [this] { graphics_settings_reload(); }});
    return out;
}

bool Editor::has_unsaved_work() { return !unsaved_things().empty(); }

// The Graph panel asks before it replaces a file that changed on disk or a snippet edited by hand. A save from a dialog over the
// whole editor cannot ask that too: it fails, and says where to answer.
bool Editor::save_unsaved_graph() {
    GraphModel& m = *graph_;
    const std::string path = m.path();
    const GraphSaveOutcome out = m.save(false, false);
    if (out.ok) {
        project_files_changed();
        notify("Saved " + path);
        return true;
    }
    const std::string why = out.externalChange ? "the file changed on disk"
                            : out.needsForce   ? "its shader snippet was edited by hand"
                                               : out.error;
    notify("Cannot save the graph " + path + ": " + why + ". Cancel, then save it in the Graph panel.", 2);
    return false;
}

bool Editor::save_unsaved_graphics_settings() {
    // A factoria.json the window could not read gave the working copy its defaults: writing them would drop what it says.
    std::string why = graphicsLoadError_;
    if (why.empty() && graphics_settings_save(&why)) return true;
    notify("Cannot save the graphics settings: " + why, 2);
    return false;
}

const char* switch_save_mark(const std::vector<UnsavedThing>& things) {
    for (const UnsavedThing& t : things)
        if (t.person) return "switch:save-setup";
    return "switch:save";
}

bool Editor::save_all_unsaved(std::string* failed) {
    const std::vector<UnsavedThing> things = unsaved_things();
    if (pressed_by_agent())  // asked before anything is written: never half of it
        for (const UnsavedThing& t : things)
            if (t.person) {
                if (failed) *failed = t.what;
                notify("Nothing was saved: only you can save this, an agent cannot. " + t.what, 2);
                return false;
            }
    for (const UnsavedThing& t : things)
        if (!t.save()) {
            if (failed) *failed = t.what;
            return false;
        }
    const std::vector<UnsavedThing> left = unsaved_things();  // a save that reports success must leave nothing behind
    if (left.empty()) return true;
    if (failed) *failed = left.front().what;
    return false;
}

void Editor::forget_all_unsaved() {
    for (const UnsavedThing& t : unsaved_things()) t.forget();
}

void Editor::draw_quit_ask() {
    if (showQuitDialog_) ImGui::OpenPopup("Unsaved changes##quit");
    if (!ImGui::BeginPopupModal("Unsaved changes##quit", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) return;
    for (const UnsavedThing& t : unsaved_things()) ImGui::TextUnformatted(t.what.c_str());
    auto quit = [this] {
        pendingOpen_.clear();  // a project switch that was waiting must not run before the window closes
        pendingWelcome_ = false;
        sapp_request_quit();
    };
    if (ImGui::Button("Save and quit")) {
        // a failed save (a toast says why) keeps the editor open: nothing is lost
        const bool saved = save_all_unsaved(nullptr);
        showQuitDialog_ = false;
        ImGui::CloseCurrentPopup();
        if (saved) quit();
    }
    ImGui::SameLine();
    if (ImGui::Button("Discard and quit")) {
        forget_all_unsaved();
        showQuitDialog_ = false;
        ImGui::CloseCurrentPopup();
        quit();
    }
    ImGui::SameLine();
    if (ImGui::Button("Cancel")) {
        showQuitDialog_ = false;
        restartAfterQuit_ =
            false;  // the update stays installed; the next start uses it (the disk notice offers Restart again)
        ImGui::CloseCurrentPopup();
    }
    ImGui::EndPopup();
}

// Another project (or the welcome screen) builds a new engine and drops everything in memory: with unsaved work the switch waits
// here for one answer about all of it (begin_frame boots once nothing is unsaved).
void Editor::draw_project_switch_ask() {
    const char* const title = "Unsaved changes##project";
    const std::vector<UnsavedThing> things =
        (!pendingOpen_.empty() || pendingWelcome_) && !showQuitDialog_ ? unsaved_things() : std::vector<UnsavedThing>();
    if (!things.empty()) {
        // the other questions open themselves every frame: they would take turns with this one
        platformCloseAsk_ = false;
        toolsCloseAsk_ = false;
        showReloadConfirm_ = false;
        pendingScene_.clear();
        if (!ImGui::IsPopupOpen(title)) {
            switchSaveFailed_.clear();
            ImGui::OpenPopup(title);
        }
    }
    ImGui::SetNextWindowPos(ImGui::GetMainViewport()->GetCenter(), ImGuiCond_Appearing, ImVec2(0.5f, 0.5f));
    if (!ImGui::BeginPopupModal(title, nullptr, ImGuiWindowFlags_AlwaysAutoResize)) return;
    if (things.empty()) {  // answered some other way (everything was saved or the switch dropped)
        ImGui::CloseCurrentPopup();
        ImGui::EndPopup();
        return;
    }
    ImGui::PushTextWrapPos(ImGui::GetFontSize() * 32.0f);
    ImGui::TextUnformatted(pendingWelcome_ ? "Closing the project would drop:" : "Opening a project would drop:");
    for (const UnsavedThing& t : things) {
        ImGui::Bullet();
        ImGui::TextUnformatted(t.what.c_str());
    }
    if (!switchSaveFailed_.empty()) {
        const std::string text = "Not saved (the Console says why): " + switchSaveFailed_;
        ImGui::TextUnformatted(text.c_str());
    }
    ImGui::PopTextWrapPos();
    if (ImGui::Button("Save and open")) {
        switchSaveFailed_.clear();
        if (save_all_unsaved(&switchSaveFailed_)) ImGui::CloseCurrentPopup();  // the next frame switches
    }
    at_track(switch_save_mark(things));
    fit_same_line("Discard and open");
    if (ImGui::Button("Discard and open")) {
        forget_all_unsaved();
        ImGui::CloseCurrentPopup();
    }
    at_track("switch:discard");
    fit_same_line("Cancel");
    if (ImGui::Button("Cancel")) {
        pendingOpen_.clear();
        pendingWelcome_ = false;
        playAfterOpen_.clear();  // "Play" on a tile of the wall was part of the same request
        ImGui::CloseCurrentPopup();
    }
    at_track("switch:cancel");
    ImGui::EndPopup();
}

// scene.load and scene.reload replace the world. An AI, MCP and the Console come through here; the editor's own buttons ask first
// and call open_scene / reload_scene_from_disk, never the command. Returns whether something unsaved is being dropped.
bool Editor::check_scene_replace(const char* command, const Json& args) {
    const bool unsaved = scene_drop_loses_work();
    if (play_ != PlayState::Edit || !unsaved || (args.is_object() && args.value("discardUnsaved", false)))
        return unsaved;
    std::string hint =
        std::string("Run scene.save first, or pass {\"discardUnsaved\": true} to ") + command + " to drop them.";
    if (cells_.any_dirty()) hint += " Changed cells are written by the editor's Save, not by scene.save.";
    throw CommandError("unsaved_changes",
                       "The scene '" + scenePath_ + "' has unsaved changes: " + command + " would drop them.", hint);
}

}  // namespace fa::editor
