// Autotest section UW: unsaved work is never dropped without asking.
// Editor::at_section_UW(AtScript&) adds its steps to the script, called by at_build_tools_script in the order of the full run
// (autotest_sections.h).
//
// The switch question is the modal "Unsaved changes##project" with the buttons "Save and open", "Discard and open" and
// "Cancel": the script presses them by their labels, so they are items of the modal window itself (no PushID, no child window).
// The quit dialog's buttons are not pressed here: "Save and quit" and "Discard and quit" would end the whole run.
#include <filesystem>
#include <memory>
#include <optional>
#include <string>
#include <system_error>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/tooling/scaffold.h"
#include "imgui_internal.h"
#include "sokol_app.h"

namespace fa::editor {

namespace stdfs = std::filesystem;
using at_support::json_at;
using at_support::kFixtureScene;
using at_support::read_file;
using at_support::write_file;

namespace {

struct UwWorld {
    std::string a, b;          // the autotest's own project and a second one
    std::string scene;         // the open scene of A, project-relative
    std::string factoriaJson;  // A's factoria.json as the section found it
};

constexpr const char* kSwitchModal = "Unsaved changes##project";
constexpr const char* kOtherScene = "scenes/unsaved-other.scene.json";
constexpr const char* kMaterial = "assets/at-unsaved/plain.material.json";
constexpr const char* kDialogue = "dialogue/at-unsaved.dialogue";
constexpr const char* kMark = "Unsaved Mark";

constexpr const char* kOtherSceneJson = R"({
  "format": "factoria.scene/1",
  "entities": [ { "id": "other_marker", "name": "Other Marker", "components": { "Transform": { "position": [0, 0, 0] } } } ]
})";

constexpr const char* kMaterialJson = R"({
  "format": "factoria.material/1",
  "doc": "A plain colour.",
  "shader": "assets/at-unsaved/plain.surface.glsl",
  "graph": {
    "nodes": [ { "id": "out", "type": "output", "pos": [440, 60], "inputs": { "albedo": [0.6, 0.6, 0.65], "roughness": 0.7 } } ],
    "links": []
  }
})";

constexpr const char* kDialogueText = "== greeting\nelder: Hello there. #id:a1a1a1\n-> end\n";
constexpr const char* kDialogueEdited = "== greeting\nelder: Hello again, traveller. #id:a1a1a1\n-> end\n";

// The window of the popup `name` when it is open, else null.
ImGuiWindow* open_popup(const char* name) {
    ImGuiWindow* w = ImGui::FindWindowByName(name);
    if (!w) return nullptr;
    for (const ImGuiPopupData& p : GImGui->OpenPopupStack)
        if (p.Window == w) return (w->Active || w->WasActive) ? w : nullptr;
    return nullptr;
}

}  // namespace

void Editor::at_section_UW(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto w = std::make_shared<UwWorld>();

    auto in_project = [this](const std::string& dir) {
        std::error_code ec;
        return engine_ && stdfs::equivalent(projectDir_, dir, ec);
    };
    auto has_entity = [this](const char* name) { return engine_ && bool(world().find(name)); };
    // Presses the button `label` of the open popup `popup` (the next frame acts on it).
    auto press = [this](const char* popup, const char* label) {
        ImGuiWindow* win = open_popup(popup);
        at_check(win != nullptr, std::string("the popup ") + popup + " is open to press \"" + label + "\"");
        if (win) ImGui::ActivateItemByID(win->GetID(label));
    };
    // An edit of the open scene, as a user makes one: one more entity that is not in the file.
    auto mark = [this, has_entity] {
        if (!engine_) return at_check(false, "a project is open to edit its scene");
        run_console_line(std::string(R"(scene.spawn {"name":")") + kMark +
                         R"(","components":{"Shape2D":{"size":[64,64]}}})");
        at_check(has_entity(kMark) && dirty() && has_unsaved_work(), "precondition: the scene has an unsaved entity");
    };
    auto asks = [this, w, in_project](const std::string& when) {
        at_check(open_popup(kSwitchModal) != nullptr, when + ": the question \"Unsaved changes\" is shown");
        at_check(in_project(w->a), when + ": the first project is still the open one");
    };
    auto wait_for_project = [this, &step, w, in_project](bool first) {
        step(1, [this, w, in_project, first] {
            atWaitCount_ = 0;
            atWaitUntil_ = [this, w, in_project, first] {
                return pendingOpen_.empty() && !pendingWelcome_ && in_project(first ? w->a : w->b) &&
                       !trust_check_pending();
            };
            atWaitWhat_ = first ? "the first project to be open again" : "the second project to be open";
        });
    };
    // Back to the first project, on the clean fixture, whatever the check before left open: every check starts the same way.
    auto back_to_first = [this, &step, w, in_project, wait_for_project] {
        step(3, [this, w, in_project] {
            if (GImGui->OpenPopupStack.Size > 0) ImGui::ClosePopupToLevel(0, false);
            showReloadConfirm_ = false;
            pendingScene_.clear();
            pendingOpen_.clear();
            pendingWelcome_ = false;
            atReopenIn_ = 0;
            dialogue_ = DialogueUi{};
            showDialogue_ = false;
            graph_close_document();
            graph_release_textures();
            graph_ = GraphUi{};
            showGraph_ = false;
            platformSettings_.clear();
            showPlatformSettings_ = platformCloseAsk_ = false;
            dirty_ = false;
            if (!in_project(w->a)) pendingOpen_ = w->a;
        });
        wait_for_project(true);
        step(3, [this, w, in_project] {
            if (!in_project(w->a)) return at_check(false, "the first project could be opened again");
            write_file(w->a + "/factoria.json", w->factoriaJson);
            write_file(w->a + "/" + w->scene, kFixtureScene);
            reload_scene_from_disk();
            at_check(!has_unsaved_work(), "precondition: nothing is unsaved");
        });
    };

    // ---- the two projects
    step(3, [this, w] {
        w->a = projectDir_;
        w->scene = scenePath_;
        w->factoriaJson = read_file(w->a + "/factoria.json");
        w->b = atOutDir_ + "/unsaved-other";
        std::error_code ec;
        stdfs::remove_all(w->b, ec);
        ScaffoldOptions so;
        so.name = "Unsaved Other";
        auto made = create_project(w->b, "2d-empty", so);
        at_check(made.ok(), "the second project was made");
        write_file(w->a + "/" + kOtherScene, kOtherSceneJson);
    });

    // ---- a switch with a dirty scene asks; Cancel keeps everything
    back_to_first();
    step(4, [this, w, mark] {
        mark();
        open_project(w->b);
    });
    step(3, [this, asks, has_entity] {
        asks("switching project with a dirty scene");
        at_check(has_entity(kMark) && dirty(), "...and the unsaved entity is still there");
        at_check(!pendingOpen_.empty(), "...and the switch waits for the answer");
    });
    step(4, [press] { press(kSwitchModal, "Cancel"); });
    step(3, [this, w, in_project, has_entity] {
        at_check(in_project(w->a) && pendingOpen_.empty() && !pendingWelcome_, "Cancel drops the pending switch");
        at_check(has_entity(kMark) && dirty(), "...and keeps the unsaved entity");
        at_check(open_popup(kSwitchModal) == nullptr, "...and closes the question");
    });

    // ---- Discard and open
    back_to_first();
    step(4, [this, w, mark] {
        mark();
        open_project(w->b);
    });
    step(4, [asks, press] {
        asks("before Discard and open");
        press(kSwitchModal, "Discard and open");
    });
    step(6, [this, w, in_project] {
        at_check(in_project(w->b) && pendingOpen_.empty(), "Discard and open opens the second project");
        at_check(!has_unsaved_work(), "...with nothing unsaved");
        at_check(read_file(w->a + "/" + w->scene) == kFixtureScene,
                 "...and the first project's scene file is untouched");
    });

    // ---- Save and open
    back_to_first();
    step(4, [this, w, mark] {
        mark();
        open_project(w->b);
    });
    step(4, [asks, press] {
        asks("before Save and open");
        press(kSwitchModal, "Save and open");
    });
    step(6, [this, w, in_project] {
        at_check(in_project(w->b) && pendingOpen_.empty(), "Save and open opens the second project");
        at_check(read_file(w->a + "/" + w->scene).find(kMark) != std::string::npos,
                 "...after writing the entity into the first project's scene file");
    });

    // ---- a save that fails keeps the project open
    back_to_first();
    step(4, [this, w, mark] {
        mark();
        // A folder where the scene file was: the scene cannot be written.
        std::error_code ec;
        stdfs::remove(w->a + "/" + w->scene, ec);
        stdfs::create_directories(w->a + "/" + w->scene, ec);
        write_file(w->a + "/" + w->scene + "/keep.txt", "x");
        at_check(!save_scene_now() && dirty(), "precondition: saving the scene fails");
        open_project(w->b);
    });
    step(4, [asks, press] {
        asks("before a Save and open that fails");
        press(kSwitchModal, "Save and open");
    });
    step(6, [this, w, in_project, has_entity] {
        at_check(in_project(w->a), "a failed save keeps the first project open");
        at_check(has_entity(kMark) && dirty(), "...with the unsaved entity, still unsaved");
        std::error_code ec;
        stdfs::remove_all(w->a + "/" + w->scene, ec);
        write_file(w->a + "/" + w->scene, kFixtureScene);
    });

    // ---- back to the welcome screen
    // The script does not run without a project, so a welcome screen that is reached opens the first project again after ten
    // frames (atReopenIn_, which counts only there): the checks then find the entity gone instead of the run hanging.
    back_to_first();
    step(6, [this, w, mark] {
        mark();
        atReopenDir_ = w->a;
        atReopenIn_ = 10;
        close_project();
    });
    step(4, [this, asks, has_entity, press] {
        at_check(atReopenIn_ == 10, "closing the project with a dirty scene does not reach the welcome screen");
        asks("closing the project with a dirty scene");
        at_check(has_entity(kMark), "...and the unsaved entity is still there");
        press(kSwitchModal, "Cancel");
    });
    step(4, [this, w, in_project] {
        at_check(in_project(w->a) && !pendingWelcome_, "Cancel stays in the project");
        atReopenIn_ = 0;
    });

    // ---- a Graph material with edits is unsaved work
    back_to_first();
    step(6, [this, w] {
        std::error_code ec;
        stdfs::create_directories(w->a + "/assets/at-unsaved", ec);
        write_file(w->a + "/" + kMaterial, kMaterialJson);
        project_files_changed();
        showGraph_ = true;
        at_check(open_graph_document(kMaterial, false, true), "the material opens in the Graph panel");
        focus_window("Graph");
    });
    step(4, [this, w] {
        if (!graph_.model || !graph_.model->is_open()) return at_check(false, "the Graph panel has the material");
        graph_edited(graph_.model->set_input("out", "roughness", Json(0.2)));
        at_check(graph_.model->dirty() && !has_unsaved_scene(), "precondition: only the material has edits");
        at_check(has_unsaved_work(), "an edited Graph material counts as unsaved work (quit asks about it)");
        open_project(w->b);
    });
    step(4, [asks, press] {
        asks("switching with an edited material");
        press(kSwitchModal, "Save and open");
    });
    step(6, [this, w, in_project] {
        at_check(in_project(w->b), "Save and open opens the second project");
        auto material = parse_json(read_file(w->a + "/" + kMaterial));
        const Json roughness = material ? json_at(*material, "/graph/nodes/0/inputs/roughness") : Json();
        at_check(roughness.is_number() && roughness.get<double>() < 0.3,
                 "...after saving the material (roughness in its file: " + roughness.dump() + ")");
    });

    // ---- unsaved platform settings are unsaved work
    back_to_first();
    step(4, [this, w] {
        platformSettings_.load(w->a);
        platformSettings_.project.android.versionCode = 12;
        at_check(platformSettings_.dirty() && !has_unsaved_scene(),
                 "precondition: only the platform settings have edits");
        at_check(has_unsaved_work(), "unsaved platform settings count as unsaved work (quit asks about them)");
        open_project(w->b);
    });
    step(4, [asks, press] {
        asks("switching with unsaved platform settings");
        press(kSwitchModal, "Save and open");
    });
    step(6, [this, w, in_project] {
        at_check(in_project(w->b), "Save and open opens the second project");
        auto project = parse_json(read_file(w->a + "/factoria.json"));
        const Json code = project ? json_at(*project, "/export/android/versionCode") : Json();
        at_check(code.is_number_integer() && code.get<int>() == 12,
                 "...after saving the settings (versionCode in factoria.json: " + code.dump() + ")");
    });

    // ---- several unsaved things: one question, not one after another
    back_to_first();
    step(6, [this, w, mark] {
        std::error_code ec;
        stdfs::create_directories(w->a + "/dialogue", ec);
        write_file(w->a + "/" + kDialogue, kDialogueText);
        project_files_changed();
        showDialogue_ = true;
        at_check(open_dialogue_document(kDialogue), "the dialogue opens");
        mark();
    });
    step(4, [this, w] {
        dialogue_.model.set_text(kDialogueEdited);
        at_check(has_unsaved_dialogue() && has_unsaved_scene(), "precondition: the scene and a dialogue have edits");
        open_project(w->b);
    });
    step(4, [this, asks, press] {
        asks("switching with a dirty scene and a dirty dialogue");
        at_check(GImGui->OpenPopupStack.Size == 1,
                 "...and it is the only question open (" + std::to_string(GImGui->OpenPopupStack.Size) + " popups)");
        press(kSwitchModal, "Save and open");
    });
    step(6, [this, w, in_project] {
        at_check(in_project(w->b), "one Save and open is enough to open the second project");
        at_check(read_file(w->a + "/" + w->scene).find(kMark) != std::string::npos, "...with the scene saved");
        at_check(read_file(w->a + "/" + kDialogue).find("traveller") != std::string::npos, "...and the dialogue saved");
    });

    // ---- scene.load and scene.reload over unsaved changes, from an AI or the command box
    back_to_first();
    step(4, [this, mark, has_entity] {
        if (!engine_) return;
        for (const char* command : {"scene.load", "scene.reload"}) {
            const CommandInfo* info = engine_->commands().info(command);
            at_check(info && json_at(info->inputSchema, "/properties/discardUnsaved").is_object(),
                     std::string("the schema of ") + command + " has discardUnsaved");
        }
        const std::string sceneName = stdfs::path(scenePath_).filename().string();
        auto refused = [this, has_entity, sceneName](const std::string& name, const Json& args) {
            const std::string before = scenePath_;
            const std::optional<CommandResult> r = run_queued(name, args);
            at_check(r && !r->ok, name + " over unsaved changes is refused");
            if (r && !r->ok) {
                const std::string error = r->error.dump();
                at_check(error.find(sceneName) != std::string::npos, "...naming the scene: " + error);
                at_check(error.find("scene.save") != std::string::npos &&
                             error.find("discardUnsaved") != std::string::npos,
                         "...saying to run scene.save first or to pass discardUnsaved");
            }
            at_check(has_entity(kMark) && dirty() && scenePath_ == before,
                     "...and after " + name + " the unsaved entity is still there");
        };
        mark();
        refused("scene.reload", Json::object());
    });
    back_to_first();
    step(4, [this, mark, has_entity] {
        mark();
        const std::optional<CommandResult> r = run_queued("scene.load", Json::object({{"path", kOtherScene}}));
        at_check(r && !r->ok, "scene.load over unsaved changes is refused");
        if (r && !r->ok) {
            const std::string error = r->error.dump();
            at_check(error.find(stdfs::path(scenePath_).filename().string()) != std::string::npos &&
                         error.find("scene.save") != std::string::npos &&
                         error.find("discardUnsaved") != std::string::npos,
                     "...naming the scene and the two ways out: " + error);
        }
        at_check(has_entity(kMark) && !has_entity("Other Marker"), "...and the open scene is not replaced");
    });
    back_to_first();
    step(4, [this, mark, has_entity] {
        mark();
        run_console_line("scene.reload {}");
        at_check(has_entity(kMark), "scene.reload typed in the command box keeps the unsaved entity");
    });
    back_to_first();
    step(4, [this, mark, has_entity] {
        mark();
        const std::optional<CommandResult> r = run_queued("scene.reload", Json::object({{"discardUnsaved", true}}));
        at_check(r && r->ok, "scene.reload with discardUnsaved runs" + (r && !r->ok ? ": " + r->error.dump() : ""));
        at_check(!has_entity(kMark) && !dirty(), "...and drops the unsaved entity");
    });
    back_to_first();
    step(4, [this, mark, has_entity] {
        mark();
        const std::optional<CommandResult> r =
            run_queued("scene.load", Json::object({{"path", kOtherScene}, {"discardUnsaved", true}}));
        at_check(r && r->ok, "scene.load with discardUnsaved runs" + (r && !r->ok ? ": " + r->error.dump() : ""));
        at_check(has_entity("Other Marker") && !has_entity(kMark), "...and opens the other scene");
    });
    // With nothing unsaved both work as before, without the field.
    back_to_first();
    step(4, [this] {
        const std::optional<CommandResult> r = run_queued("scene.reload", Json::object());
        at_check(r && r->ok, "scene.reload of a clean scene runs without discardUnsaved");
    });
    back_to_first();
    step(4, [this, has_entity] {
        const std::optional<CommandResult> r = run_queued("scene.load", Json::object({{"path", kOtherScene}}));
        at_check(r && r->ok && has_entity("Other Marker"), "scene.load over a clean scene runs without discardUnsaved");
    });

    // ---- the editor's own buttons that already asked do not ask twice
    back_to_first();
    step(4, [this, mark] {
        mark();
        showReloadConfirm_ = true;
    });
    step(4, [press] { press("Reload scene##confirm", "Reload"); });
    step(4, [this, has_entity] {
        at_check(!has_entity(kMark) && !dirty() && GImGui->OpenPopupStack.Size == 0,
                 "Reload in the editor's own question reloads at once");
    });
    back_to_first();
    step(4, [this, mark] {
        mark();
        pendingScene_ = kOtherScene;
    });
    step(4, [press] { press("Unsaved changes##open", "Discard changes"); });
    step(4, [this, has_entity] {
        at_check(has_entity("Other Marker") && !has_entity(kMark) && GImGui->OpenPopupStack.Size == 0,
                 "Discard changes in the editor's own question opens the other scene at once");
    });

    // ---- the first project again, as the section found it
    back_to_first();
    step(2, [this, w] {
        std::error_code ec;
        stdfs::remove(w->a + "/" + kOtherScene, ec);
        stdfs::remove(w->a + "/" + kDialogue, ec);
        stdfs::remove_all(w->a + "/assets/at-unsaved", ec);
        project_files_changed();
    });
}

}  // namespace fa::editor
