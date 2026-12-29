// All of a project's extensions together: two files for one action title, drawing or ending; the list of Settings >
// Editor extensions and editor.extensions; and turning one off, on and reloading it. Two Inspector controls for one
// component are in inspector_controls_tests.cpp.
#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <string>
#include <thread>
#include <utility>
#include <vector>

#include "editor_internal.h"
#include "fa/authoring/authoring.h"
#include "fa/editor/agent_ui.h"
#include "fa/runtime/engine.h"
#include "fa/toolui/registry.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/tooling.h"
#include "project_file_editors.h"
#include "project_scene.h"
#include "project_windows.h"
#include "selection.h"
#include "settings_dock.h"

using namespace fa;
using namespace fa::editor;
using fa::toolui::InputEvent;

namespace {

namespace stdfs = std::filesystem;

using Files = std::vector<std::pair<std::string, std::string>>;  // path from the project -> text

void put(const stdfs::path& file, const std::string& text) {
    stdfs::create_directories(file.parent_path());
    std::ofstream(file, std::ios::binary | std::ios::trunc) << text;
}

std::string action(const std::string& title, const std::string& where) {
    return "export default { title: \"" + title + "\", where: [\"" + where + "\"], run(ctx) {} };\n";
}

std::string drawing(const std::string& title, const std::string& word) {
    return "export default { title: \"" + title +
           "\", for: \"Light\", draw(ctx) { return [{ kind: \"text\", of: "
           "ctx.ids[0], at: [0, 0, 0], text: \"" +
           word + "\" }]; } };\n";
}

std::string quests(const std::string& word) {
    return "export default { title: \"" + word + "\", kind: { endings: [\".quest.json\"], name: \"" + word +
           "\", badge: \"QST\", icon: \"file\" }, new: { title: \"New\" }, view(ctx) { return { kind: \"column\", "
           "id: \"root\", children: [{ kind: \"text\", id: \"who\", props: { text: \"" +
           word + "\" } }] }; } };\n";
}

struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    double clock = 1.0;

    explicit Rig(const Files& files, bool trusted = true) {
        dir = stdfs::temp_directory_path() / ("fa_list_" + std::to_string(std::random_device{}()));
        stdfs::remove_all(dir);
        put(dir / "factoria.json",
            R"({"format":"factoria.project/1","name":"List","id":"com.example.list","mainScene":"scenes/main.scene.json"})");
        put(dir / "scenes/main.scene.json",
            R"({"format":"factoria.scene/1","entities":[{"id":"cam","components":{"Transform":{"position":[0,0,10]},"Camera":{}}},)"
            R"({"id":"lamp","components":{"Transform":{"position":[2,0,0]},"Light":{"type":"point","range":3}}}]})");
        for (const auto& [path, text] : files) put(dir / path, text);
        ed = std::make_unique<Editor>(EditorOptions{});
        ed->autotest_ = true;  // the layout file stays inside the project
        ed->engine_ = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(ed->engine_->init(c, nullptr, &err), err);
        register_fs_commands(ed->engine_->commands(), dir.generic_string());
        register_editor_extensions_command(ed->engine_->commands(), ed.get());
        ed->projectDir_ = dir.generic_string();
        ed->sync_scene_path();
        if (trusted) {
            REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
            ed->trustVerifiedDir_ = ed->projectDir_;
        }
        ed->build_shell();
        settle();
    }
    ~Rig() {
        ed->projectWindows_.reset();
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }
    // The editor's frame without its window.
    void frame() {
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        ++ed->uiFrame_;
        ed->view_camera_sync();
        ed->engine_->redraw(1);
        auto flags = ed->panel_flags();
        ed->shell_->sync(flags);
        ed->sceneInput_.next(1.0f / 60.0f);
        if (ed->projectWindows_) ed->projectWindows_->frame();
        ed->sync_inspector();
        ed->shell_->begin(1280, 800, 1.0f, 0.0f);
        ed->shell_->declare_dock();
        ed->declare_status_bar();
        ed->shell_->end(flags);
        if (ed->projectWindows_) ed->projectWindows_->events();
        ed->draw_viewport();
        ed->queue_.pump([this](const std::string& name, const Json& args) { return ed->run_queued(name, args); }, 10.0);
    }
    // Frames until nothing of the project's files is left to run.
    void settle() {
        for (int i = 0; i < 4; ++i) frame();
        const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (ed->projectWindows_ && !ed->projectWindows_->idle() && std::chrono::steady_clock::now() < end) {
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
            frame();
        }
        for (int i = 0; i < 4; ++i) frame();
    }
    ProjectWindows& host() { return *ed->projectWindows_; }
    // A press on the node `id`, by hand.
    void click(const std::string& id) {
        INFO(id);
        const toolui::Node* n = ed->shell_->ui().find(id);
        REQUIRE(n);
        const Vec2 at{n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f};
        clock += 2.0;
        for (const InputEvent& e : {InputEvent::move(at.x, at.y, clock), InputEvent::down(at.x, at.y, clock),
                                    InputEvent::up(at.x, at.y, clock + 0.05)}) {
            (void)ed->shell_->ui().feed(e);
            frame();
        }
        settle();
    }
    // A press on the control of the Settings page marked `mark`.
    void press(const std::string& mark) {
        INFO(mark);
        std::string id;
        for (const auto& [name, node] : ed->settings_dock().window.nodes())
            if (name == mark) id = node;
        REQUIRE_FALSE(id.empty());
        if (ed->shell_->ui().scroll_into_view(id)) settle();
        click(id);
    }
    bool marked(const std::string& mark) {
        const auto& nodes = ed->settings_dock().window.nodes();
        return std::any_of(nodes.begin(), nodes.end(), [&](const auto& n) { return n.first == mark; });
    }
    std::vector<toolui::menus::Item> offered() { return host().action_items("hierarchy", host().selection_target()); }
    // The atName of each entry offered in the Hierarchy's menu, in order.
    std::string entries() {
        std::string out;
        for (const toolui::menus::Item& item : offered()) out += item.atName + " ";
        return out;
    }
    void choose_entry(const std::string& name) {
        for (const toolui::menus::Item& item : offered())
            if (item.atName == name) {
                item.action();
                settle();
                return;
            }
        FAIL("not offered: " << name);
    }
    Json listed() {
        const CommandResult r = ed->engine_->commands().call("editor.extensions", Json::object());
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    std::string state(const std::string& id) {
        const Json all = listed();
        for (const Json& each : all.at("extensions"))
            if (each.value("id", std::string()) == id) return each.value("state", std::string());
        return "not listed";
    }
    Json settings_file() {
        std::ifstream in(dir / "factoria.json", std::ios::binary);
        return Json::parse(std::string(std::istreambuf_iterator<char>(in), {}));
    }
    std::string drawn(const char* file) {
        const SceneDrawing* d = host().scene().drawing(file);
        return d && !d->labels.empty() ? d->labels.front().text : std::string();
    }
    void select_lamp() {
        ed->select_ids({"lamp"}, "lamp");
        settle();
    }
};

}  // namespace

TEST_CASE("project extensions: two actions of one title are one, and the menu chooses which") {
    Rig rig({{"tools/actions/a_shine.js", action("Shine", "hierarchy")},
             {"tools/actions/b_shine.js", action("Shine", "hierarchy")},
             {"tools/actions/c_shine.js", action("Sort", "hierarchy")},
             {"tools/actions/d_shine.js", action("Sort", "files")}});
    // The same title where they never meet is no conflict.
    CHECK(rig.entries() == "action:a_shine action-use:b_shine action:c_shine ");
    CHECK(rig.offered()[1].label == "Two called \"Shine\": use b_shine.js");
    Json all = rig.listed();
    REQUIRE(all.at("conflicts").size() == 1);
    CHECK(all.at("conflicts")[0] == Json{{"group", "actions"},
                                         {"key", "Shine"},
                                         {"files", {"a_shine", "b_shine"}},
                                         {"used", "a_shine"},
                                         {"chosen", false}});
    CHECK(rig.state("actions/a_shine") == "on");
    CHECK(rig.state("actions/b_shine") == "replaced");

    // An agent that may not write factoria.json chooses nothing.
    rig.ed->heldCaps_ = CapabilitySet{Capability::Read};
    CHECK_FALSE(rig.host().choose("actions", "Shine", "b_shine"));
    rig.ed->heldCaps_.reset();
    CHECK_FALSE(rig.settings_file().contains("editor"));
    CHECK(agent_access("action-use:b_shine").person == nullptr);
    CHECK(agent_access("xfiles:use:actions.Shine:b_shine").person == nullptr);
    CHECK(agent_access("xfiles:off:actions.a_shine").need == Capability::WriteAnywhere);  // the person's settings
    CHECK(agent_access("xfiles:open:actions.a_shine").person != nullptr);                 // another program

    rig.choose_entry("action-use:b_shine");
    CHECK(rig.entries() == "action:b_shine action:c_shine ");
    CHECK(rig.settings_file()["editor"]["chosenExtensions"]["actions"]["Shine"] == "b_shine");
    CHECK(rig.settings_file()["name"] == "List");
    CHECK(rig.state("actions/a_shine") == "replaced");
    CHECK(rig.listed().at("conflicts")[0].at("chosen") == true);
}

TEST_CASE("project extensions: two drawings of one title are one, and View chooses which") {
    Rig rig({{"tools/scene/a_reach.js", drawing("Reach", "first")},
             {"tools/scene/b_reach.js", drawing("Reach", "second")}});
    rig.select_lamp();
    CHECK(rig.drawn("scene/a_reach") == "first");
    CHECK(rig.host().scene().drawing("scene/b_reach") == nullptr);
    const std::vector<ProjectScene::Entry> entries = rig.host().scene().entries();
    REQUIRE(entries.size() == 2);
    CHECK(entries[0].on);
    CHECK(entries[0].twin);
    CHECK_FALSE(entries[1].on);
    CHECK(entries[1].usedInstead == "a_reach");

    rig.host().scene().use(entries[1].id);
    rig.settle();
    CHECK(rig.drawn("scene/b_reach") == "second");
    CHECK(rig.host().scene().drawing("scene/a_reach") == nullptr);
    CHECK(rig.settings_file()["editor"]["chosenExtensions"]["scene"]["Reach"] == "b_reach");
}

TEST_CASE("project extensions: two editors of one ending say it in the panel, and a button chooses") {
    Rig rig({{"tools/editors/first.js", quests("First")},
             {"tools/editors/second.js", quests("Second")},
             {"a.quest.json", "{\"title\": \"Wolves\"}\n"}});
    REQUIRE(rig.host().new_files().size() == 1);
    CHECK(rig.host().new_files()[0].first == "first");
    REQUIRE(rig.host().open_file("first", "a.quest.json"));
    rig.settle();
    const auto ids = [&rig](const std::string& end) {
        const std::string all = toolui::registry_json(rig.ed->shell_->ui()).dump();
        const std::size_t at = all.find(end);
        if (at == std::string::npos) return std::string();
        const std::size_t from = all.rfind('"', at) + 1;
        return all.substr(from, all.find('"', at) - from);
    };
    const std::string use = ids("/two-editors-.quest.json/choose/second");
    REQUIRE_FALSE(use.empty());
    rig.click(use);
    CHECK(rig.settings_file()["editor"]["chosenExtensions"]["editors"][".quest.json"] == "second");
    REQUIRE(rig.host().new_files().size() == 1);
    CHECK(rig.host().new_files()[0].first == "second");
    CHECK(ids("/two-editors-.quest.json/choose/second").empty());
    CHECK(rig.state("editors/first") == "replaced");
    CHECK(rig.state("editors/second") == "on");
}

TEST_CASE("project extensions: the list, its Settings page, and turning one off, on and reloading it") {
    const std::string bad = "export default { title: \"Bad\" \n";
    Rig rig({{"tools/actions/a_shine.js", action("Shine", "hierarchy")},
             {"tools/actions/b_shine.js", action("Shine", "hierarchy")},
             {"tools/actions/broken.js", bad},
             {"tools/scene/reach.js", drawing("Reach", "here")}});
    rig.select_lamp();
    std::vector<std::string> opened;
    rig.ed->openText_ = [&opened](const std::string& path) {  // never a program of this machine
        opened.push_back(path);
        return std::string();
    };
    const Json all = rig.listed();
    CHECK(all.at("trusted") == true);
    std::string files;
    for (const Json& each : all.at("extensions")) files += each.value("file", std::string()) + " ";
    CHECK(files == "tools/actions/a_shine.js tools/actions/b_shine.js tools/actions/broken.js tools/scene/reach.js ");
    CHECK(rig.state("actions/broken") == "failed");
    CHECK(all.at("extensions")[2].value("problem", std::string()).size() > 10);

    rig.ed->open_settings("editorfiles");
    rig.settle();
    REQUIRE(rig.marked("xfiles:off:actions.a_shine"));
    CHECK(rig.marked("xfiles:state:scene.reach"));
    CHECK(rig.marked("xfiles:use:actions.Shine:b_shine"));
    rig.press("xfiles:open:scene.reach");
    REQUIRE(opened.size() == 1);
    CHECK(opened[0].ends_with("tools/scene/reach.js"));

    // Off: it is not offered, the other of its title is, and it is remembered for this folder only.
    rig.press("xfiles:off:actions.a_shine");
    CHECK(rig.state("actions/a_shine") == "off");
    CHECK(rig.state("actions/b_shine") == "on");
    CHECK(rig.entries() == "action:b_shine ");
    CHECK(rig.ed->shell_->store().settings().at("extensionsOff").at(rig.ed->projectDir_) ==
          Json::array({"actions/a_shine"}));
    rig.press("xfiles:on:actions.a_shine");
    CHECK(rig.state("actions/a_shine") == "on");
    CHECK(rig.entries() == "action:a_shine action-use:b_shine ");

    CHECK(rig.drawn("scene/reach") == "here");
    rig.press("xfiles:off:scene.reach");
    CHECK(rig.host().scene().drawing("scene/reach") == nullptr);
    CHECK(rig.state("scene/reach") == "off");
    rig.press("xfiles:on:scene.reach");
    CHECK(rig.state("scene/reach") == "on");
    const auto look = [&rig](const char* panel) {  // the scene draws only while its view is in sight
        rig.ed->shell_->layout().activate(panel);
        rig.settle();
    };
    look("viewport");
    CHECK(rig.drawn("scene/reach") == "here");

    put(rig.dir / "tools/scene/reach.js", drawing("Reach", "there"));
    look("settings");
    rig.press("xfiles:reload:scene.reach");
    look("viewport");
    CHECK(rig.drawn("scene/reach") == "there");
}

TEST_CASE("project extensions: an untrusted project's files are listed as waiting, and none runs") {
    Rig rig({{"tools/actions/a_shine.js", action("Shine", "hierarchy")}}, false);
    CHECK(rig.listed().at("trusted") == false);
    CHECK(rig.state("actions/a_shine") == "untrusted");
    REQUIRE(rig.offered().size() == 1);
    CHECK_FALSE(rig.offered()[0].enabled);
}

TEST_CASE("project extensions: what project.new_scene and project.new_editor write runs as it is") {
    Rig rig({});
    CommandRegistry& commands = rig.ed->engine_->commands();
    register_scaffold_commands(commands, rig.dir.generic_string());
    const auto make = [&](const char* command, const Json& args) {
        const CommandResult r = commands.call(command, args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
    };
    make("project.new_scene", {{"name", "around"}, {"for", "Light"}});
    make("project.new_scene", {{"name", "balls"}, {"brush", true}});
    make("project.new_editor", {{"name", "loot"}});
    put(rig.dir / "first.loot.json", "{ \"name\": \"New\", \"count\": 1 }\n");
    rig.ed->project_files_changed();
    rig.host().look_again();
    rig.settle();
    rig.ed->shell_->layout().activate("viewport");
    rig.select_lamp();
    CHECK(rig.drawn("scene/around") == "lamp");

    rig.host().scene().arm("scene/balls");
    rig.settle();
    const std::size_t before = rig.ed->engine_->world().entities().size();
    const Json items = toolui::registry_json(rig.ed->shell_->ui());
    std::string id;
    std::vector<Json> open{items};
    while (!open.empty()) {
        const Json next = std::move(open.back());
        open.pop_back();
        if (next.is_object() && next.value("id", std::string()).ends_with("/brush:balls")) id = next["id"];
        for (const Json& child : next)
            if (child.is_structured()) open.push_back(child);
    }
    REQUIRE_FALSE(id.empty());
    REQUIRE(toolui::registry_set(rig.ed->shell_->ui(), id, Json::parse("[[0,0,0],[3,0,0]]")).ok());
    rig.settle();
    CHECK(rig.ed->engine_->world().entities().size() >= before + 2);
    rig.host().scene().disarm();

    REQUIRE(rig.ed->open_project_file("first.loot.json", file_type_of(*file_kinds(), "first.loot.json")));
    rig.settle();
    const toolui::Node* count = nullptr;
    for (const toolui::Node& n : rig.ed->shell_->ui().nodes())
        if (std::string_view(n.id).ends_with("/root/count")) count = &n;
    CHECK(count);
    for (const char* file : {"scene/around", "scene/balls", "editors/loot"}) CHECK(rig.state(file) == "on");
}
