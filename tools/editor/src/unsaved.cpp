// What closing the project would lose, and every place that asks about it: the quit dialog, the question before another project (or
// the welcome screen) and the refusal of scene.load / scene.reload over unsaved changes.
#include "app_dialogs.h"
#include "editor_internal.h"
#include "project_windows.h"
#include "graph_model.h"
#include "settings_dock.h"

#include "sokol_app.h"

#include <format>

namespace fa::editor {

using toolui::operator""_k;

std::vector<UnsavedThing> Editor::unsaved_things() {
    std::vector<UnsavedThing> out;
    for (const auto& [scene, edits] : vehiclePanel_.edits)  // before the scene: applying them changes it
        out.push_back({std::format("Vehicle section: {} values changed during Play are not in '{}' yet.", edits.count(),
                                   scene.empty() ? std::string("the scene") : scene),
                       [this, scene] {
                           if (scene != scenePath_) {
                               notify(toolui::Text("editor.unsaved.say.openToApplyTheVehicle"_k, Json{{"scene", scene}}), 2);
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
    for (auto& [page, thing] : ai_unsaved_things()) out.push_back(std::move(thing));
    if (!projectDir_.empty() && graphicsDir_ == projectDir_ && !(graphicsWork_ == graphicsSaved_))
        out.push_back({"Graphics settings have unsaved changes.", [this] { return save_unsaved_graphics_settings(); },
                       [this] { graphics_settings_reload(); }});
    if (projectWindows_)  // the files open in a project's editors
        for (const ProjectWindows::DirtyTab& tab : projectWindows_->dirty_tabs())
            out.push_back({"'" + tab.file + "' has unsaved changes.",
                           [this, id = tab.id] { return projectWindows_ && projectWindows_->save_tab(id); },
                           [this, id = tab.id] {
                               if (projectWindows_) projectWindows_->discard_tab(id);
                           }});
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
        notify(toolui::Text("editor.unsaved.say.saved"_k, Json{{"path", path}}));
        return true;
    }
    const std::string why = out.externalChange ? "the file changed on disk"
                            : out.needsForce   ? "its shader snippet was edited by hand"
                                               : out.error;
    notify(toolui::Text("editor.unsaved.say.cannotSaveTheGraphCancel"_k, Json{{"path", path}, {"why", why}}), 2);
    return false;
}

bool Editor::save_unsaved_graphics_settings() {
    // A factoria.json the window could not read gave the working copy its defaults: writing them would drop what it says.
    std::string why = graphicsLoadError_;
    if (why.empty() && graphics_settings_save(&why)) return true;
    notify(toolui::Text("editor.unsaved.say.cannotSaveTheGraphicsSettings"_k, Json{{"why", why}}), 2);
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
                notify(toolui::Text("editor.unsaved.say.nothingWasSavedOnlyYou"_k, Json{{"t", t.what}}), 2);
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

// The buttons of the questions before something is lost, under one name each for the tests and editor.ui.*.
static toolui::DialogButton cancel_button() { return {.key = "cancel", .name = "editor.app.cancel"_k, .cancel = true}; }

static void thing_lines(toolui::Ui& ui, const std::vector<UnsavedThing>& things) {
    for (std::size_t i = 0; i < things.size(); ++i)
        dialog_line(ui, "thing:" + std::to_string(i),
                    toolui::Text("editor.app.unsaved.thing"_k, Json::object({{"what", things[i].what}})));
}

bool Editor::declare_quit_ask() {
    if (!showQuitDialog_) return false;
    toolui::Ui& ui = shell_->ui();
    toolui::DialogProps ask;
    ask.title = "editor.app.unsaved.title"_k;
    ask.buttons = {cancel_button(),
                   {.key = "discard", .name = "editor.app.unsaved.discardQuit"_k, .danger = true},
                   {.key = "save", .name = "editor.app.unsaved.saveQuit"_k, .primary = true}};
    ask.layout.width = 520.0f;
    toolui::DialogResult answer = toolui::dialog_begin(ui, "editor/quit", ask);
    thing_lines(ui, unsaved_things());
    toolui::dialog_end(ui, ask, answer);
    name_buttons(answer, {{"quit:save", "save"}, {"quit:discard", "discard"}, {"quit:cancel", "cancel"}});
    if (answer.chosen.empty()) return true;
    auto quit = [this] {
        pendingOpen_.clear();  // a project switch that was waiting must not run before the window closes
        pendingWelcome_ = false;
        sapp_request_quit();
    };
    showQuitDialog_ = false;
    if (answer.chosen == "save") {
        // a failed save (a toast says why) keeps the editor open: nothing is lost
        if (save_all_unsaved(nullptr)) quit();
    } else if (answer.chosen == "discard") {
        forget_all_unsaved();
        quit();
    } else {
        restartAfterQuit_ =
            false;  // the update stays installed; the next start uses it (the disk notice offers Restart again)
    }
    ui.invalidate();
    return true;
}

// Another project (or the welcome screen) builds a new engine and drops everything in memory: with unsaved work the switch waits
// here for one answer about all of it (begin_frame boots once nothing is unsaved).
bool Editor::declare_project_switch_ask() {
    const std::vector<UnsavedThing> things =
        (!pendingOpen_.empty() || pendingWelcome_) && !showQuitDialog_ ? unsaved_things() : std::vector<UnsavedThing>();
    if (things.empty()) {  // answered some other way (everything was saved or the switch dropped)
        switchSaveFailed_.clear();
        return false;
    }
    // the other questions open themselves every frame: they would take turns with this one
    platformCloseAsk_ = false;
    aiCloseAsk_ = false;
    showReloadConfirm_ = false;
    pendingScene_.clear();
    toolui::Ui& ui = shell_->ui();
    toolui::DialogProps ask;
    ask.title = "editor.app.unsaved.title"_k;
    ask.message = pendingWelcome_ ? "editor.app.unsaved.closing"_k : "editor.app.unsaved.opening"_k;
    ask.buttons = {cancel_button(),
                   {.key = "discard", .name = "editor.app.unsaved.discardOpen"_k, .danger = true},
                   {.key = "save", .name = "editor.app.unsaved.saveOpen"_k, .primary = true}};
    ask.layout.width = 520.0f;
    toolui::DialogResult answer = toolui::dialog_begin(ui, "editor/switch", ask);
    thing_lines(ui, things);
    if (!switchSaveFailed_.empty())
        dialog_line(ui, "failed",
                    toolui::Text("editor.app.unsaved.notSaved"_k, Json::object({{"what", switchSaveFailed_}})),
                    toolui::ColorRole::Danger);
    toolui::dialog_end(ui, ask, answer);
    name_buttons(answer,
                 {{switch_save_mark(things), "save"}, {"switch:discard", "discard"}, {"switch:cancel", "cancel"}});
    if (answer.chosen == "save") {
        switchSaveFailed_.clear();
        save_all_unsaved(&switchSaveFailed_);  // saved: the next frame switches
    } else if (answer.chosen == "discard") {
        forget_all_unsaved();
    } else if (answer.chosen == "cancel") {
        pendingOpen_.clear();
        pendingWelcome_ = false;
        playAfterOpen_.clear();  // "Play" on a tile of the wall was part of the same request
    }
    if (!answer.chosen.empty()) ui.invalidate();
    return true;
}

bool Editor::declare_scene_ask() {
    if (pendingScene_.empty()) return false;
    toolui::Ui& ui = shell_->ui();
    toolui::DialogProps ask;
    ask.title = "editor.app.unsaved.title"_k;
    ask.message = toolui::Text("editor.app.unsaved.scene"_k, Json::object({{"scene", scenePath_}}));
    ask.buttons = {cancel_button(),
                   {.key = "discard", .name = "editor.app.unsaved.discard"_k, .danger = true},
                   {.key = "save", .name = "editor.app.unsaved.saveThenOpen"_k, .primary = true}};
    ask.layout.width = 460.0f;
    toolui::DialogResult answer = toolui::dialog_begin(ui, "editor/scene", ask);
    toolui::dialog_end(ui, ask, answer);
    name_buttons(answer, {{"scene:save", "save"}, {"scene:discard", "discard"}, {"scene:cancel", "cancel"}});
    if (answer.chosen.empty()) return true;
    const std::string next = pendingScene_;
    if (answer.chosen == "save") {
        if (save_scene_now()) open_scene(next);
    } else if (answer.chosen == "discard") {
        dirty_ = false;
        open_scene(next);
    }
    pendingScene_.clear();
    ui.invalidate();
    return true;
}

bool Editor::declare_reload_ask() {
    if (!showReloadConfirm_) return false;
    toolui::Ui& ui = shell_->ui();
    toolui::DialogProps ask;
    ask.title = "editor.app.unsaved.reloadTitle"_k;
    ask.message = "editor.app.unsaved.reloadAsk"_k;
    ask.buttons = {cancel_button(), {.key = "reload", .name = "editor.app.unsaved.reload"_k, .danger = true}};
    ask.layout.width = 440.0f;
    toolui::DialogResult answer = toolui::dialog_begin(ui, "editor/reload", ask);
    toolui::dialog_end(ui, ask, answer);
    name_buttons(answer, {{"reload:reload", "reload"}, {"reload:cancel", "cancel"}});
    if (answer.chosen.empty()) return true;
    if (answer.chosen == "reload") reload_scene_from_disk();
    showReloadConfirm_ = false;
    ui.invalidate();
    return true;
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
