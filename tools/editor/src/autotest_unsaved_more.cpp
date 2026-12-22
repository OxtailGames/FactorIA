// Autotest section UX: more of the unsaved work questions than section UW presses: all five kinds of unsaved work in one question
// (and what that list says), the quit dialog's two halves without quitting, a switch while the game runs, the New project and Open
// buttons of the start window, and a call that arrives through the MCP proxy or from a script.
// Editor::at_section_UX(AtScript&) adds its steps to the script (autotest_sections.h).
#include <filesystem>
#include <memory>
#include <optional>
#include <string>
#include <system_error>
#include <thread>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/tooling/scaffold.h"
#include "graph_model.h"
#include "imgui_internal.h"

namespace fa::editor {

namespace stdfs = std::filesystem;
using at_support::json_at;
using at_support::kFixtureScene;
using at_support::read_file;
using at_support::write_file;

namespace {

struct UxWorld {
    std::string a, b;  // the autotest's own project and a second one
    std::string scene, sceneJson, factoriaJson;
};

constexpr const char* kSwitchModal = "Unsaved changes##project";
constexpr const char* kQuitModal = "Unsaved changes##quit";
constexpr const char* kMaterial = "assets/at-ux/plain.material.json";
constexpr const char* kDialogue = "dialogue/at-ux.dialogue";
constexpr const char* kWorldMap = "assets/maps/at-ux.worldmap.json";
constexpr const char* kMark = "Ux Mark";
constexpr const char* kScene = "scenes/main.scene.json";  // the one both projects boot (section UW leaves another open)

constexpr const char* kMaterialJson = R"({
  "format": "factoria.material/1",
  "doc": "A plain colour.",
  "shader": "assets/at-ux/plain.surface.glsl",
  "graph": {
    "nodes": [ { "id": "out", "type": "output", "pos": [440, 60], "inputs": { "albedo": [0.6, 0.6, 0.65], "roughness": 0.7 } } ],
    "links": []
  }
})";

ImGuiWindow* open_modal(const char* name) {
    ImGuiWindow* w = ImGui::FindWindowByName(name);
    if (!w) return nullptr;
    for (const ImGuiPopupData& p : GImGui->OpenPopupStack)
        if (p.Window == w) return (w->Active || w->WasActive) ? w : nullptr;
    return nullptr;
}

}  // namespace

void Editor::at_section_UX(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto w = std::make_shared<UxWorld>();

    auto in_project = [this](const std::string& dir) {
        std::error_code ec;
        return engine_ && stdfs::equivalent(projectDir_, dir, ec);
    };
    auto has_entity = [this](const char* name) { return engine_ && bool(world().find(name)); };
    auto press = [this](const char* popup, const char* label) {
        ImGuiWindow* win = open_modal(popup);
        at_check(win != nullptr, std::string("the popup ") + popup + " is open to press \"" + label + "\"");
        if (win) ImGui::ActivateItemByID(win->GetID(label));
    };
    auto mark = [this, has_entity] {
        run_console_line(std::string(R"(scene.spawn {"name":")") + kMark +
                         R"(","components":{"Shape2D":{"size":[64,64]}}})");
        at_check(has_entity(kMark) && has_unsaved_work(), "precondition: the scene has an unsaved entity");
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
    auto back_to_first = [this, &step, w, in_project, wait_for_project] {
        step(3, [this, w, in_project] {
            if (GImGui->OpenPopupStack.Size > 0) ImGui::ClosePopupToLevel(0, false);
            showQuitDialog_ = showReloadConfirm_ = showProjectDialog_ = false;
            pendingScene_.clear();
            pendingOpen_.clear();
            pendingWelcome_ = false;
            forget_all_unsaved();
            if (!in_project(w->a)) pendingOpen_ = w->a;
        });
        wait_for_project(true);
        step(3, [this, w] {
            write_file(w->a + "/factoria.json", w->factoriaJson);
            write_file(w->a + "/" + w->scene, w->sceneJson);
            reload_scene_from_disk();
            showProjectDialog_ = false;
            at_check(!has_unsaved_work(), "precondition: nothing is unsaved");
        });
    };

    step(3, [this, w] {
        w->a = projectDir_;
        w->scene = kScene;
        w->sceneJson = kFixtureScene;
        w->factoriaJson = read_file(w->a + "/factoria.json");
        w->b = atOutDir_ + "/unsaved-ux";
        std::error_code ec;
        stdfs::remove_all(w->b, ec);
        stdfs::remove_all(atOutDir_ + "/Ux New", ec);
        ScaffoldOptions so;
        so.name = "Unsaved Ux";
        auto made = create_project(w->b, "2d-empty", so);
        at_check(made.ok(), "the second project was made");
        write_file(w->a + "/" + w->scene, w->sceneJson);
        const std::optional<CommandResult> loaded =
            run_queued("scene.load", Json::object({{"path", w->scene}, {"discardUnsaved", true}}));
        at_check(loaded && loaded->ok, "the fixture scene opens");
        write_file(w->a + "/" + kMaterial, kMaterialJson);
        write_file(w->a + "/" + kDialogue, "== greeting\nelder: Hello there. #id:a1a1a1\n-> end\n");
        const CommandResult map = engine_->commands().call(
            "worldmap.create",
            Json::object(
                {{"path", kWorldMap}, {"size", 1024}, {"resolution", 129}, {"heightScale", 400}, {"overwrite", true}}));
        at_check(map.ok, "worldmap.create makes the map: " + map.error.dump());
        project_files_changed();
    });

    // ---- all five kinds at once: one question, one list
    back_to_first();
    step(6, [this, mark] {
        showDialogue_ = true;
        at_check(open_dialogue_document(kDialogue), "the dialogue opens");
        at_check(open_graph_document(kMaterial, false, true), "the material opens in the Graph panel");
        mark();
    });
    step(4, [this, w] {
        dialogue_.model.set_text("== greeting\nelder: Hello again, traveller. #id:a1a1a1\n-> end\n");
        graph_edited(graph_.model->set_input("out", "roughness", Json(0.2)));
        platformSettings_.load(w->a);
        platformSettings_.project.android.versionCode = 12;
        at_check(worldmap_open(kWorldMap), "the world map opens: " + worldMap_.error);
        if (!worldMap_.model) return;
        WorldMapDoc doc = worldMap_.model->doc();
        doc.heightScale = 410.0f;
        at_check(worldMap_.model->set_doc(doc).ok(), "the world map takes an edit");
    });
    step(3, [this, w] {
        const std::vector<UnsavedThing> things = unsaved_things();
        std::string all;
        for (const UnsavedThing& t : things) all += t.what + "\n";
        at_check(things.size() == 5, "five things are unsaved:\n" + all);
        for (const char* name :
             {"main.scene.json", "at-ux.dialogue", "at-ux.worldmap.json", "plain.material.json", "Platform settings"})
            at_check(all.find(name) != std::string::npos, std::string("the list names ") + name + ":\n" + all);
        open_project(w->b);
    });
    step(4, [this, press] {
        ImGuiWindow* win = open_modal(kSwitchModal);
        at_check(win != nullptr && GImGui->OpenPopupStack.Size == 1, "five unsaved things are one question");
        const ImVec2 display = ImGui::GetIO().DisplaySize;
        at_check(win && win->Pos.x >= 0 && win->Pos.y >= 0 && win->Pos.x + win->Size.x <= display.x &&
                     win->Pos.y + win->Size.y <= display.y,
                 "the question with five things fits the window");
        press(kSwitchModal, "Cancel");
    });
    step(3, [this] {
        at_check(unsaved_things().size() == 5, "Cancel keeps all five");
        showQuitDialog_ = true;
    });
    step(4, [this, press] {
        at_check(open_modal(kQuitModal) != nullptr, "the quit dialog is shown");
        press(kQuitModal, "Cancel");  // never "Save and quit" or "Discard and quit": they end the run
    });
    step(3, [this, w] {
        at_check(!showQuitDialog_ && unsaved_things().size() == 5, "Cancel of the quit dialog keeps all five");
        open_project(w->b);
    });
    step(4, [press] { press(kSwitchModal, "Save and open"); });
    step(8, [this, w, in_project] {
        at_check(in_project(w->b) && !has_unsaved_work(), "one Save and open saves five things and opens the project");
        at_check(read_file(w->a + "/" + w->scene).find(kMark) != std::string::npos, "...the scene is written");
        at_check(read_file(w->a + "/" + kDialogue).find("traveller") != std::string::npos, "...and the dialogue");
        const Json map = Json::parse(read_file(w->a + "/" + kWorldMap), nullptr, false);
        at_check(json_at(map, "/heightScale") == 410.0, "...and the world map");
        const Json material = Json::parse(read_file(w->a + "/" + kMaterial), nullptr, false);
        const Json roughness = json_at(material, "/graph/nodes/0/inputs/roughness");
        at_check(roughness.is_number() && roughness.get<double>() < 0.3, "...and the graph material");
        const Json project = Json::parse(read_file(w->a + "/factoria.json"), nullptr, false);
        at_check(json_at(project, "/export/android/versionCode") == 12, "...and the platform settings");
    });

    // ---- what "Save and quit" and "Discard and quit" do, without quitting
    back_to_first();
    step(4, [mark] { mark(); });
    step(3, [this, w] {
        std::string failed;
        at_check(save_all_unsaved(&failed) && failed.empty() && !has_unsaved_work(),
                 "saving everything leaves nothing unsaved: " + failed);
        at_check(read_file(w->a + "/" + w->scene).find(kMark) != std::string::npos, "...and writes the scene");
    });
    back_to_first();
    step(4, [mark] { mark(); });
    step(3, [this, w] {
        forget_all_unsaved();
        at_check(!has_unsaved_work(), "discarding everything leaves nothing to ask about");
        at_check(read_file(w->a + "/" + w->scene) == w->sceneJson, "...and writes nothing");
    });
    back_to_first();
    step(4, [w, mark] {
        mark();
        std::error_code ec;
        stdfs::remove(w->a + "/" + w->scene, ec);
        write_file(w->a + "/" + w->scene + "/keep.txt", "x");  // a folder where the scene file was: the save fails
    });
    step(3, [this, w] {
        std::string failed;
        at_check(!save_all_unsaved(&failed) && failed.find("main.scene.json") != std::string::npos,
                 "a save that fails is reported with what it was: " + failed);
        at_check(has_unsaved_work(), "...and the work is still there");
        std::error_code ec;
        stdfs::remove_all(w->a + "/" + w->scene, ec);
        write_file(w->a + "/" + w->scene, w->sceneJson);
    });

    // ---- scene.reload while the game runs reloads the game's copy: the edits Stop brings back keep their mark
    back_to_first();
    step(4, [mark] { mark(); });
    step(3, [this] { play(); });
    step(6, [this] { run_console_line(R"(> fa.call("scene.reload"))"); });
    step(3, [this] { stop(); });
    step(6, [this, has_entity] {
        at_check(play_ == PlayState::Edit && has_entity(kMark) && has_unsaved_scene(),
                 "after Play, a scene.reload and Stop the edit is there and still counts as unsaved");
    });

    // ---- a switch while the game runs: the edited scene is what gets saved
    back_to_first();
    step(4, [mark] { mark(); });
    step(3, [this] { play(); });
    step(6, [this, w] {
        at_check(play_ != PlayState::Edit, "the game runs");
        open_project(w->b);
    });
    step(4, [press] { press(kSwitchModal, "Save and open"); });
    step(8, [this, w, in_project] {
        at_check(in_project(w->b), "Save and open works while the game runs");
        at_check(read_file(w->a + "/" + w->scene).find(kMark) != std::string::npos, "...with the edited scene saved");
    });

    // ---- the Open and Create project buttons of the start window
    back_to_first();
    step(4, [this, w, mark] {
        mark();
        showProjectDialog_ = true;
    });
    click("project:tab-projects");  // the first tab is My games
    step(3, [this, w] { dlgOpenPath_ = w->b; });
    click("project:open");
    step(4, [this, w, in_project, press] {
        at_check(open_modal(kSwitchModal) != nullptr && in_project(w->a), "Open in the start window asks first");
        press(kSwitchModal, "Cancel");
    });
    step(3, [this] {
        dlgNewName_ = "Ux New";
        dlgNewParent_ = atOutDir_;
    });
    click("project:create");
    step(4, [this, w, in_project, press] {
        at_check(open_modal(kSwitchModal) != nullptr && in_project(w->a),
                 "Create project asks before it opens the new one");
        press(kSwitchModal, "Cancel");
    });
    step(3, [this, w, in_project, has_entity] {
        at_check(in_project(w->a) && pendingOpen_.empty() && has_entity(kMark), "...and Cancel keeps the work");
        showProjectDialog_ = false;
    });

    // ---- a call that arrives through MCP, and one from a script of the command box
    back_to_first();
    step(4, [mark] { mark(); });
    auto reply = std::make_shared<CommandResult>();
    auto call_mcp = [this, &step, reply](bool discard) {
        step(1, [this, reply, discard] {
            atMarshalDone_ = false;
            atMarshalRun_ = std::make_unique<AiRun>("autotest");
            auto proxy = make_proxy_registry(*atMarshalRun_);
            atThread_ = std::thread([this, proxy, reply, discard] {
                *reply =
                    proxy->call("scene.reload", discard ? Json::object({{"discardUnsaved", true}}) : Json::object());
                atMarshalDone_ = true;
            });
            atWaitCount_ = 0;
            atWaitUntil_ = [this] { return atMarshalDone_.load(); };
            atWaitWhat_ = "the MCP call to come back";
        });
        step(2, [this] {
            if (atMarshalDone_ && atThread_.joinable()) atThread_.join();
            atMarshalRun_.reset();
        });
    };
    call_mcp(false);
    step(1, [this, reply, has_entity] {
        at_check(!reply->ok && json_at(reply->error, "/code") == "unsaved_changes",
                 "scene.reload through MCP is refused over unsaved changes: " + reply->error.dump());
        at_check(has_entity(kMark) && dirty(), "...and the work is still there");
    });
    call_mcp(true);
    step(3, [this, reply, has_entity] {
        at_check(reply->ok && !has_entity(kMark) && !has_unsaved_work(),
                 "with discardUnsaved it reloads: " + reply->error.dump());
    });

    // A script that reloads a clean scene is not stopped by the mark the editor sets before it runs a script.
    step(3, [this, w] {
        std::string json = w->sceneJson;
        const std::size_t list = json.find('[', json.find("\"entities\""));
        at_check(list != std::string::npos, "the fixture scene has an entity list");
        if (list == std::string::npos) return;
        json.insert(list + 1, R"({"id":"ux_from_disk","name":"Ux From Disk","components":{}},)");
        write_file(w->a + "/" + w->scene, json);
        run_console_line(R"(> fa.call("scene.reload"))");
    });
    step(3, [this, has_entity] {
        at_check(has_entity("Ux From Disk") && !has_unsaved_work(),
                 "a script of the command box reloads a clean scene and leaves it clean");
    });
    step(3, [mark] { mark(); });
    step(3, [this] { run_console_line(R"(> fa.call("scene.reload"))"); });
    step(3, [this, has_entity] { at_check(has_entity(kMark) && dirty(), "...and is refused over unsaved changes"); });
    step(3, [this, w] {
        forget_all_unsaved();
        run_console_line("scene.load " + Json::object({{"path", w->scene}}).dump());
    });
    step(4, [this] { at_check(!has_unsaved_work(), "a scene.load of the clean open scene leaves it clean"); });
    back_to_first();
}

}  // namespace fa::editor
