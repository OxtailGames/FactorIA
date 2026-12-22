// Autotest section UX: more of the unsaved work questions than section UW presses: five kinds of unsaved work in one question
// (and what that list says), the quit dialog's two halves without quitting, a switch while the game runs, a game that changes
// scene, the New project and Open buttons of the start window, a call that arrives through the MCP proxy or from a script, a
// script that loads a scene and goes on, the graphics settings, and a file import over the open scene.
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
constexpr const char* kSceneB = "scenes/ux-b.scene.json";  // the one the game or a script goes to
constexpr const char* kSceneC = "scenes/ux-c.scene.json";  // where scene B goes to
constexpr const char* kImported = "scenes/ux-import.scene.json";
constexpr const char* kLevel = "levels/ux.json";
constexpr const char* kMarkB = "Ux B Marker";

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
            if (scene_path() == w->scene)
                reload_scene_from_disk();
            else
                open_scene(w->scene);  // a check before this one left another scene open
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

    // ---- the game changes scene while the edited one is unsaved: Stop returns to it, with its path, mark, steps and content
    struct OnDisk {
        std::string a, b;
        std::size_t steps = 0;
    };
    auto disk = std::make_shared<OnDisk>();
    auto write_b = [this, w, disk] {  // scene B: the fixture with one more entity
        std::string json = w->sceneJson;
        const std::size_t list = json.find('[', json.find("\"entities\""));
        if (list == std::string::npos) return at_check(false, "the fixture scene has an entity list");
        json.insert(list + 1, std::string(R"({"id":"ux_b","name":")") + kMarkB + R"(","components":{}},)");
        write_file(w->a + "/" + kSceneB, json);
        disk->a = read_file(w->a + "/" + w->scene);
        disk->b = read_file(w->a + "/" + kSceneB);
    };
    const std::string loadB = "scene.load " + Json::object({{"path", kSceneB}}).dump();
    back_to_first();
    step(4, [this, disk, write_b, mark] {
        write_b();
        mark();
        disk->steps = undo_.size();
    });
    step(3, [this] { play(); });
    step(6, [this, loadB] { run_console_line(loadB); });
    step(6, [this, has_entity] {
        at_check(world().scene_path() == kSceneB && has_entity(kMarkB), "the game is in the other scene");
        at_check(scene_path() == kScene && dirty(),
                 "...while the editor keeps its own scene and mark: " + scene_path());
        stop();
    });
    step(6, [this, w, disk, has_entity] {
        const CommandResult info = engine_->commands().call("project.info", Json::object());
        at_check(scene_path() == kScene && world().scene_path() == kScene &&
                     json_at(info.result, "/currentScene") == kScene,
                 "after Stop the edited scene is the current one again: " + scene_path() + " " + info.result.dump());
        at_check(has_entity(kMark) && !has_entity(kMarkB) && dirty() && undo_.size() == disk->steps,
                 "...with its content, mark and undo steps");
        at_check(read_file(w->a + "/" + w->scene) == disk->a, "...and nothing was written");
        undo();
        at_check(!has_entity(kMark), "Undo after Play takes the edit back");
        redo();
        at_check(save_scene_now(), "the scene saves");
        const std::string a = read_file(w->a + "/" + w->scene);
        at_check(a.find(kMark) != std::string::npos && a.find(kMarkB) == std::string::npos,
                 "the save goes to the edited scene's file");
        at_check(read_file(w->a + "/" + kSceneB) == disk->b, "...and the other scene's file is untouched");
    });

    // ---- scene.reload and scene.save in Play mean the scene the game is in
    back_to_first();
    step(4, [write_b, mark] {
        write_b();
        mark();
    });
    step(3, [this] { play(); });
    step(6, [this, loadB] { run_console_line(loadB); });
    step(3, [this] { run_console_line(R"(> fa.call("scene.reload"))"); });
    step(3, [this, w, disk, has_entity] {
        at_check(world().scene_path() == kSceneB && has_entity(kMarkB), "scene.reload reloads the game's scene");
        const std::optional<CommandResult> over = run_queued("scene.save", Json::object({{"path", kScene}}));
        at_check(over && !over->ok, "scene.save does not write the game's scene over the edited one");
        const std::optional<CommandResult> own = run_queued("scene.save", Json::object());
        at_check(own && own->ok && json_at(own->result, "/path") == kSceneB,
                 "scene.save without a path writes the game's scene" +
                     (own && !own->ok ? ": " + own->error.dump() : ""));
        at_check(read_file(w->a + "/" + w->scene) == disk->a, "...and the edited scene's file is untouched");
        stop();
    });
    step(3, [this, has_entity] {
        at_check(scene_path() == kScene && has_entity(kMark) && dirty(), "Stop brings the edited scene back");
    });

    // ---- a script that loads a scene and goes on in the same call
    back_to_first();
    step(4, [this, w, disk, write_b, has_entity] {
        write_b();
        run_console_line(std::string(R"(> fa.call("scene.load", {path: ")") + kSceneB +
                         R"("}); fa.call("scene.save"))");
        at_check(scene_path() == kSceneB && !has_unsaved_work(), "load and save in one script leave a clean scene B");
        at_check(read_file(w->a + "/" + w->scene) == disk->a, "...without writing the world over scene A");
        at_check(read_file(w->a + "/" + kSceneB).find(kMarkB) != std::string::npos && has_entity(kMarkB),
                 "...which holds scene B");
        run_console_line(std::string(R"(> fa.call("scene.save"); fa.call("scene.spawn", {name: ")") + kMark + R"("}))");
        at_check(has_entity(kMark) && dirty(), "what a script spawns after a save is unsaved");
    });
    back_to_first();
    step(4, [this, write_b, has_entity] {
        write_b();
        const std::optional<CommandResult> r = run_queued(
            "script.eval", Json::object({{"code", std::string(R"(fa.call("scene.load", {path: ")") + kSceneB +
                                                      R"("}); fa.call("scene.spawn", {name: ")" + kMark + R"("}))"}}));
        at_check(r && r->ok, "the script runs" + (r && !r->ok ? ": " + r->error.dump() : ""));
        at_check(scene_path() == kSceneB && has_entity(kMark) && dirty(),
                 "what a script spawns after its load is unsaved at once: " + scene_path());
    });
    step(4, [this, has_entity] {
        at_check(has_entity(kMark) && dirty(), "...and still is a few frames later");
        undo();
        at_check(!has_entity(kMark) && has_entity(kMarkB), "Undo takes it back and leaves the loaded scene");
    });

    // ---- the graphics settings window's working copy
    back_to_first();
    step(4, [this, w] {
        graphics_settings_reload();
        graphicsWork_.preset = "low";
        const std::vector<UnsavedThing> things = unsaved_things();
        at_check(things.size() == 1 && things[0].what.find("Graphics settings") != std::string::npos,
                 "edited graphics settings are unsaved work");
        open_project(w->b);
    });
    step(4, [press] { press(kSwitchModal, "Save and open"); });
    step(8, [this, w, in_project] {
        at_check(in_project(w->b), "Save and open saves the graphics settings and opens the project");
        const Json project = Json::parse(read_file(w->a + "/factoria.json"), nullptr, false);
        at_check(json_at(project, "/render/graphicsPreset") == "low", "...which factoria.json now says");
    });
    back_to_first();
    step(4, [this, w] {
        graphics_settings_reload();
        graphicsWork_.preset = "no-such-preset";  // the check of a save refuses it
        open_project(w->b);
    });
    step(4, [press] { press(kSwitchModal, "Save and open"); });
    step(4, [this, w, in_project, press] {
        at_check(in_project(w->a) && open_modal(kSwitchModal) != nullptr &&
                     switchSaveFailed_.find("Graphics") != std::string::npos,
                 "settings that cannot be saved keep the project open: " + switchSaveFailed_);
        at_check(!graphicsMessage_.empty(), "...with the reason");
        press(kSwitchModal, "Cancel");
    });
    step(3, [this, w] {
        forget_all_unsaved();
        at_check(!has_unsaved_work() && graphicsWork_.preset == "custom", "Discard reads factoria.json again");
        at_check(read_file(w->a + "/factoria.json") == w->factoriaJson, "...and writes nothing");
    });

    // ---- a file import over the open scene is refused before it writes
    back_to_first();
    step(4, [mark] { mark(); });
    step(3, [this, w, has_entity] {
        const std::string before = read_file(w->a + "/" + w->scene);
        const Json import =
            Json::object({{"rows", Json::array({"#"})}, {"legend", Json::object({{"#", 0}})}, {"path", w->scene}});
        auto call = [this](const char* command, const Json& args, bool refused) {
            const std::optional<CommandResult> r = run_queued(command, args);
            const std::string name = std::string(command) + " " + args.dump();
            at_check(r && r->ok != refused && (!refused || json_at(r->error, "/code") == "unsaved_changes"),
                     name + (refused ? " is refused" : " runs") + (r && !r->ok ? ": " + r->error.dump() : ""));
        };
        call("scene.import_ascii", import, true);
        Json spelled = import;
        spelled["path"] = "./" + w->scene;
        call("scene.import_ascii", spelled, true);
        Json dry = import;
        dry["dryRun"] = true;
        call("scene.import_ascii", dry, false);
        Json elsewhere = import;
        elsewhere["path"] = kImported;
        call("scene.import_ascii", elsewhere, false);
        write_file(w->a + "/" + kLevel, import.dump());
        const std::string level = read_file(w->a + "/" + kLevel);
        Json edit = Json::object(
            {{"file", kLevel},
             {"ops",
              Json::array({Json::object({{"op", "fill"}, {"rect", Json::array({0, 0, 1, 1})}, {"glyph", "#"}})})}});
        call("scene.ascii_edit", edit, true);
        at_check(read_file(w->a + "/" + w->scene) == before && read_file(w->a + "/" + kLevel) == level,
                 "a refused import writes neither the scene nor the level file");
        at_check(has_entity(kMark) && dirty(), "...and the work is still there");
        edit["discardUnsaved"] = true;
        call("scene.ascii_edit", edit, false);
        at_check(read_file(w->a + "/" + w->scene) != before && !has_entity(kMark) && !has_unsaved_work(),
                 "with discardUnsaved the scene is rebuilt and reloaded");
    });
    step(3, [mark] { mark(); });
    step(3, [this, w, has_entity] {
        const std::optional<CommandResult> r =
            run_queued("scene.import_ascii", Json::object({{"rows", Json::array({"#"})},
                                                           {"legend", Json::object({{"#", 0}})},
                                                           {"path", w->scene},
                                                           {"discardUnsaved", true}}));
        at_check(r && r->ok && !has_entity(kMark) && !has_unsaved_work(), "and so does scene.import_ascii");
    });
    // ---- a scene a script's load has made current is what the next command without a path means
    back_to_first();
    step(4, [this, w, disk, write_b] {
        write_b();
        run_console_line(std::string(R"(> scene.load(")") + kSceneB + R"("))");
        at_check(scene_path() == kSceneB,
                 "a script's load of a clean scene is made when its call ends: " + scene_path());
        const std::optional<CommandResult> saved = run_queued("scene.save", Json::object());
        at_check(saved && saved->ok && json_at(saved->result, "/path") == kSceneB &&
                     read_file(w->a + "/" + w->scene) == disk->a,
                 "...so scene.save without a path writes it, not the scene before");
    });
    // An async load switches in a later simulated frame (in edit mode: a game.step), and the save after it means the new
    // scene too. `finished` also covers a load that was dropped.
    auto loadId = std::make_shared<int>(0);
    auto step_until_loaded = [this, &step, loadId](const char* what) {
        step(1, [this, loadId, what] {
            atWaitCount_ = 0;
            atWaitUntil_ = [this, loadId] {
                run_queued("game.step", Json::object({{"frames", 1}}));
                const CommandResult r = engine_->commands().call("load.status", Json::object({{"id", *loadId}}));
                return !r.ok || json_at(r.result, "/state") != "loading";
            };
            atWaitWhat_ = what;
        });
    };
    const Json asyncB = Json::object({{"path", kSceneB}, {"async", true}});
    back_to_first();
    step(4, [this, write_b, asyncB, loadId] {
        write_b();
        const std::optional<CommandResult> r = run_queued("scene.load", asyncB);
        at_check(r && r->ok, "the async load starts");
        *loadId = r && r->ok ? r->result.value("loadId", 0) : 0;
    });
    step_until_loaded("the async load of a clean scene");
    step(1, [this, w, disk] {
        const std::optional<CommandResult> saved = run_queued("scene.save", Json::object());
        at_check(saved && saved->ok && json_at(saved->result, "/path") == kSceneB &&
                     read_file(w->a + "/" + w->scene) == disk->a,
                 "after an async load scene.save writes the loaded scene");
    });
    back_to_first();
    step(4, [this, write_b, asyncB, mark, loadId] {
        write_b();
        const std::optional<CommandResult> r = run_queued("scene.load", asyncB);
        at_check(r && r->ok, "the async load starts over a clean scene");
        *loadId = r && r->ok ? r->result.value("loadId", 0) : 0;
        mark();  // before its files are ready
    });
    step_until_loaded("the async load over an edit");
    step(3, [this, has_entity] {
        at_check(world().scene_path() == kScene && scene_path() == kScene && has_entity(kMark) && dirty(),
                 "an async load does not switch over an edit made while it was loading: " + world().scene_path());
    });
    step(3, [this, asyncB, loadId] {
        Json discard = asyncB;
        discard["discardUnsaved"] = true;
        const std::optional<CommandResult> r = run_queued("scene.load", discard);
        at_check(r && r->ok, "the async load with discardUnsaved starts");
        *loadId = r && r->ok ? r->result.value("loadId", 0) : 0;
    });
    step_until_loaded("the async load with discardUnsaved");
    step(3, [this, has_entity] {
        at_check(scene_path() == kSceneB && !has_entity(kMark) && !has_unsaved_work() && undo_.size() == 0,
                 "...and switches, as it was told");
    });

    // ---- a script's own scene.load and scene.reload ask like the command
    const std::string quotedB = std::string("\"") + kSceneB + "\"";
    back_to_first();
    step(4, [this, write_b, mark, has_entity, quotedB] {
        write_b();
        mark();
        for (const std::string& code : {"scene.load(" + quotedB + ")", "scene.load(" + quotedB + ", {level: 2})",
                                        std::string("scene.reload()")}) {
            const std::size_t steps = undo_.size();
            const std::optional<CommandResult> r = run_queued("script.eval", Json::object({{"code", code}}));
            at_check(r && !r->ok && json_at(r->error, "/code") == "unsaved_changes",
                     code + " is refused over unsaved changes" + (r && !r->ok ? ": " + r->error.dump() : ""));
            at_check(undo_.size() == steps, code + " refused leaves no undo step");
            run_console_line("> " + code);
            at_check(scene_path() == kScene && has_entity(kMark) && dirty() && !engine_->pending_scene_change(),
                     code + " in the console leaves the scene and its mark");
        }
    });
    step(4, [this, has_entity] {
        at_check(world().scene_path() == kScene && has_entity(kMark), "...and nothing switches frames later");
        forget_all_unsaved();
    });
    back_to_first();
    step(4, [this, write_b, has_entity, quotedB] {
        write_b();
        const std::string spawnThenLoad =
            std::string(R"(fa.call("scene.spawn", {name: ")") + kMark + R"("}); scene.load()" + quotedB + ")";
        const std::optional<CommandResult> r = run_queued("script.eval", Json::object({{"code", spawnThenLoad}}));
        at_check(r && !r->ok && json_at(r->error, "/code") == "unsaved_changes" && has_entity(kMark) && dirty(),
                 "a load is refused when the same script changed the scene before it");
        undo();
        at_check(!has_entity(kMark), "...and what the script did is one Undo step");
        const std::optional<CommandResult> saved = run_queued(
            "script.eval",
            Json::object(
                {{"code", std::string(R"(fa.call("scene.spawn", {name: "Ux Kept"}); fa.call("scene.save"); )") +
                              "scene.load(" + quotedB + ")"}}));
        at_check(saved && saved->ok && scene_path() == kSceneB && !has_unsaved_work(),
                 "after a save in the same script the load runs: " + scene_path() +
                     (saved && !saved->ok ? " " + saved->error.dump() : ""));
    });

    // ---- project.test leaves the editor as it was
    auto steps = std::make_shared<std::size_t>(0);
    auto entities = std::make_shared<std::size_t>(0);
    back_to_first();
    step(4, [this, w, write_b, mark, steps, entities] {
        write_b();
        write_file(w->a + "/tests/ux.test.js",
                   std::string(
                       "import { test, game } from \"factoria:test\";\ntest(\"goes elsewhere\", () => { game.load(\"") +
                       kSceneB + "\"); game.step(2); });\n");
        write_file(w->a + "/tests/ux-quit.test.js", "import { test, game } from \"factoria:test\";\ntest(\"quits\", () "
                                                    "=> { game.closeWindow(); game.step(1); });\n");
        write_file(w->a + "/tests/ux-bad.test.js", "test(\"broken\", () => {\n");
        mark();
        *steps = undo_.size();
        *entities = world().entity_count();
    });
    auto same_editor = [this, has_entity, steps, entities](const std::string& after) {
        at_check(scene_path() == kScene && world().scene_path() == kScene && has_entity(kMark) && !has_entity(kMarkB) &&
                     world().entity_count() == *entities && dirty() && undo_.size() == *steps,
                 after + ": the scene, its mark and its undo steps are as before (" + world().scene_path() + ", " +
                     std::to_string(world().entity_count()) + " of " + std::to_string(*entities) + ", " +
                     std::to_string(undo_.size()) + " of " + std::to_string(*steps) + " steps)");
    };
    step(3, [this, same_editor] {
        const std::optional<CommandResult> r =
            run_queued("project.test", Json::object({{"files", Json::array({"tests/ux.test.js"})}}));
        at_check(r && r->ok && json_at(r->result, "/passed") == 1, "one test file runs");
        at_check(r && r->ok && json_at(r->result, "/note").is_string(), "...and says it ran on the files on disk");
        same_editor("one test file");
    });
    // Several files run one per frame: the call comes through MCP, as an AI's does.
    step(1, [this, reply] {
        atMarshalDone_ = false;
        atMarshalRun_ = std::make_unique<AiRun>("autotest");
        auto proxy = make_proxy_registry(*atMarshalRun_);
        atThread_ = std::thread([this, proxy, reply] {
            *reply = proxy->call("project.test",
                                 Json::object({{"files", Json::array({"tests/ux.test.js", "tests/ux-quit.test.js",
                                                                      "tests/ux-bad.test.js"})}}));
            atMarshalDone_ = true;
        });
        atWaitCount_ = 0;
        atWaitUntil_ = [this] { return atMarshalDone_.load(); };
        atWaitWhat_ = "the tests to come back";
    });
    step(2, [this, reply, same_editor] {
        if (atMarshalDone_ && atThread_.joinable()) atThread_.join();
        atMarshalRun_.reset();
        at_check(reply->ok && json_at(reply->result, "/loadErrors").size() == 1 &&
                     json_at(reply->result, "/note").is_string(),
                 "three test files run, one of which does not load: " + reply->result.dump() + reply->error.dump());
        same_editor("several test files");
        undo();
        at_check(!world().find(kMark), "Undo after the tests takes back the edit from before them");
        forget_all_unsaved();
    });

    // ---- an import a script makes over the open scene is on screen when the call ends
    back_to_first();
    step(4, [this, w] {
        const std::string before = read_file(w->a + "/" + w->scene);
        const std::optional<CommandResult> r = run_queued(
            "script.eval", Json::object({{"code", std::string(R"(fa.call("scene.import_ascii", {rows: ["#"], )") +
                                                      R"(legend: {"#": 0}, path: ")" + w->scene + R"("}))"}}));
        at_check(r && r->ok, "the script imports" + (r && !r->ok ? ": " + r->error.dump() : ""));
        const std::string imported = read_file(w->a + "/" + w->scene);
        at_check(before.find("Tilemap") == std::string::npos && imported.find("Tilemap") != std::string::npos,
                 "precondition: the import adds a tilemap to the open scene's file");
        at_check(snapshot_state().dump().find("Tilemap") != std::string::npos && !has_unsaved_work(),
                 "the viewport holds the imported scene");
        at_check(save_scene_now() && read_file(w->a + "/" + w->scene).find("Tilemap") != std::string::npos,
                 "...and Ctrl+S does not put the old world over it");
    });
    back_to_first();
    step(4, [this, w] {
        const std::string import =
            std::string(R"(fa.call("scene.import_ascii", {rows: ["#"], legend: {"#": 0}, path: ")") + w->scene +
            R"("}); )";
        const std::optional<CommandResult> r =
            run_queued("script.eval", Json::object({{"code", import + R"(fa.call("scene.save"))"}}));
        at_check(r && !r->ok && r->error.dump().find("rebuilt on disk") != std::string::npos,
                 "a save after the import in the same script is refused: " + (r ? r->error.dump() : std::string()));
        at_check(read_file(w->a + "/" + w->scene).find("Tilemap") != std::string::npos && !has_unsaved_work(),
                 "...the file keeps what the import wrote and the viewport shows it");
        const std::optional<CommandResult> again = run_queued(
            "script.eval",
            Json::object(
                {{"code", import + R"(fa.call("scene.reload", {discardUnsaved: true}); fa.call("scene.save"))"}}));
        at_check(again && again->ok, "...and a reload before it is enough" +
                                         (again && !again->ok ? ": " + again->error.dump() : std::string()));
    });

    // ---- a script that changes nothing leaves no Undo step and no unsaved mark
    back_to_first();
    step(4, [this, mark] {
        run_console_line("> 1 + 1");
        at_check(undo_.size() == 0 && !dirty(), "a console line that only reads leaves nothing to undo");
        mark();
        const std::size_t steps = undo_.size();
        const std::optional<CommandResult> r = run_queued("script.eval", Json::object({{"code", "1 + 1"}}));
        at_check(r && r->ok && undo_.size() == steps && dirty(), "...and keeps the unsaved mark of an earlier edit");
        forget_all_unsaved();
    });

    // ---- what the simulation moves does not stop a scene change of the game
    back_to_first();
    step(4, [this, write_b, quotedB, w] {
        write_b();
        write_file(w->a + "/scripts/ux-mover.js", "import { Behaviour, scene } from \"factoria\";\n"
                                                  "export default class UxMover extends Behaviour {\n"
                                                  "  onStart() { this.frames = 0; }\n"
                                                  "  onUpdate() {\n"
                                                  "    this.entity.position.x += 1;\n"
                                                  "    if (++this.frames === 4) scene.load(" +
                                                      quotedB + ");\n  }\n}\n");
        const std::optional<CommandResult> r = run_queued(
            "scene.spawn",
            Json::object(
                {{"entity",
                  Json::object({{"id", "ux-mover"},
                                {"name", "Ux Mover"},
                                {"components",
                                 Json::object({{"Script", Json::object({{"path", "scripts/ux-mover.js"}})}})}})}}));
        at_check(r && r->ok, "an entity whose script moves it" + (r && !r->ok ? ": " + r->error.dump() : ""));
        run_queued("scene.save", Json::object());
        at_check(!has_unsaved_work(), "precondition: everything is saved");
        // Scene B moves something of its own too, and goes on to scene C in the same call.
        write_file(w->a + "/scripts/ux-mover-b.js", "import { Behaviour, scene } from \"factoria\";\n"
                                                    "export default class UxMoverB extends Behaviour {\n"
                                                    "  onStart() { this.frames = 0; }\n"
                                                    "  onUpdate() {\n"
                                                    "    this.entity.position.x += 1;\n"
                                                    "    if (++this.frames === 3) scene.load(\"" +
                                                        std::string(kSceneC) + "\");\n  }\n}\n");
        std::string json = read_file(w->a + "/" + kSceneB);
        write_file(w->a + "/" + kSceneC, json);
        const std::size_t list = json.find('[', json.find("\"entities\""));
        json.insert(list + 1, R"({"id":"ux_mover_b","components":{"Script":{"path":"scripts/ux-mover-b.js"}}},)");
        write_file(w->a + "/" + kSceneB, json);
        const std::optional<CommandResult> moved = run_queued("game.step", Json::object({{"frames", 20}}));
        at_check(moved && moved->ok && scene_path() == kSceneC,
                 "the loads the game asks for in a short game.step run, one after another: " + scene_path() +
                     (moved && !moved->ok ? " " + moved->error.dump() : std::string()));
    });

    // ---- a command in slices does not outlive its project, and Play waits for the tests
    back_to_first();
    step(1, [this, reply, w] {
        write_file(w->a + "/tests/ux-one.test.js",
                   "import { test, game } from \"factoria:test\";\ntest(\"one\", () => { game.step(1); });\n");
        write_file(w->a + "/tests/ux-two.test.js",
                   "import { test, game } from \"factoria:test\";\ntest(\"two\", () => { game.step(1); });\n");
        atMarshalDone_ = false;
        atMarshalRun_ = std::make_unique<AiRun>("autotest");
        auto proxy = make_proxy_registry(*atMarshalRun_);
        atThread_ = std::thread([this, proxy, reply] {
            *reply =
                proxy->call("project.test",
                            Json::object({{"files", Json::array({"tests/ux-one.test.js", "tests/ux-two.test.js"})}}));
            atMarshalDone_ = true;
        });
        atWaitCount_ = 0;
        atWaitUntil_ = [this] { return bool(slicedJob_) || atMarshalDone_.load(); };
        atWaitWhat_ = "the tests to start";
    });
    step(1, [this] {
        at_check(slicedTests_, "precondition: the tests are half way");
        play();
        at_check(play_ == PlayState::Edit, "Play waits while the project's tests run");
        drop_sliced_job();  // what closing or changing the project does
        at_check(!slicedJob_ && !slicedAbort_ && !slicedTests_, "the tests end with their project");
        atWaitCount_ = 0;
        atWaitUntil_ = [this] { return atMarshalDone_.load(); };
        atWaitWhat_ = "the answer of the tests that were cut short";
    });
    step(2, [this, reply] {
        if (atMarshalDone_ && atThread_.joinable()) atThread_.join();
        atMarshalRun_.reset();
        at_check(!reply->ok && reply->error.dump().find("closed the project") != std::string::npos,
                 "...and their caller is told: " + reply->error.dump());
    });

    back_to_first();
    step(3, [this, w] {
        std::error_code ec;
        for (const char* file :
             {kSceneB, kSceneC, kImported, kLevel, "tests/ux.test.js", "tests/ux-quit.test.js", "tests/ux-bad.test.js",
              "scripts/ux-mover.js", "scripts/ux-mover-b.js", "tests/ux-one.test.js", "tests/ux-two.test.js"})
            stdfs::remove(w->a + "/" + file, ec);
        graphicsDir_.clear();
        project_files_changed();
    });
}

}  // namespace fa::editor
