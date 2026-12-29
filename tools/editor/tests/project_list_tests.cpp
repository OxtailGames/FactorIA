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

#include "alloc_count.h"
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
    // The id of the node that ends in `end`, "": there is none.
    std::string node(const std::string& end) {
        const Json all = toolui::registry_json(ed->shell_->ui());
        for (const Json& each : all) {
            const std::string id = each.value("id", std::string());
            if (id.ends_with(end)) return id;
        }
        return {};
    }
    // What the control of the Settings page marked `mark` says.
    std::string said(const std::string& mark) {
        for (const auto& [name, id] : ed->settings_dock().window.nodes())
            if (name == mark) return toolui::registry_find(ed->shell_->ui(), id).value("name", std::string());
        return "no such mark";
    }
    std::string told() const { return ed->toasts_.empty() ? std::string() : ed->english(ed->toasts_.back().text); }
    // editor.ui.<name> as an agent's thread asks for it: queued, and answered over the frames that follow.
    CommandResult ask(const std::string& name, const Json& args, const CapabilitySet& caps) {
        std::atomic<bool> done{false}, giveUp{false};
        CommandResult out;
        std::thread caller([&] {
            const CommandContextScope scope({CommandCaller::Agent, caps, nullptr});
            out = ed->queue_.call(name, args, &giveUp);
            done = true;
        });
        const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (!done && std::chrono::steady_clock::now() < end) {
            frame();
            ed->agent_after_frame();
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
        }
        giveUp = true;
        caller.join();
        return out;
    }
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

TEST_CASE("project extensions: Step from Edit starts the game with the scripts and data on disk, as Play does") {
    const auto probe = [](const std::string& word) {
        return "import { Behaviour, world } from 'factoria';\n"
               "import data from '../data/probe.json';\n"
               "export default class Probe extends Behaviour { onStart() { world.spawn({ name: '" +
               word + "-' + data.v }); } }\n";
    };
    Rig rig({{"scripts/probe.js", probe("old")},
             {"data/probe.json", R"({"v":1})"},
             {"scenes/main.scene.json",
              R"({"format":"factoria.scene/1","entities":[{"id":"cam","components":{"Transform":{},"Camera":{}}},)"
              R"({"id":"lamp","components":{"Transform":{},"Script":{"path":"scripts/probe.js"}}}]})"}});
    const auto started = [&rig] {
        rig.ed->engine_->step(2);
        const World& world = rig.ed->engine_->world();
        std::string names;
        for (const Entity e : world.entities())
            if (const std::string& name = world.info(e).name; name.find('-') != std::string::npos) names += name;
        rig.ed->stop();
        return names;
    };
    rig.ed->play();
    CHECK(started() == "old-1");
    put(rig.dir / "data/probe.json", R"({"v":2})");
    rig.ed->step_once();
    CHECK(started() == "old-2");
    put(rig.dir / "scripts/probe.js", probe("new"));
    rig.ed->step_once();
    CHECK(started() == "new-2");
}

TEST_CASE("project extensions: two actions conflict only in a place that offers both") {
    Rig rig({{"tools/actions/a_shine.js", action("Shine", "hierarchy")},
             {"tools/actions/b_shine.js", action("Shine", "hierarchy")},
             {"tools/actions/c_shine.js", action("Shine", "files")}});
    Json all = rig.listed();
    REQUIRE(all.at("conflicts").size() == 1);
    CHECK(all.at("conflicts")[0].at("files") == Json{"a_shine", "b_shine"});
    CHECK(rig.state("actions/a_shine") == "on");
    CHECK(rig.state("actions/b_shine") == "replaced");
    CHECK(rig.state("actions/c_shine") == "on");  // the only one of that title under the files

    // Two places, two sets: each says who is used where the two meet.
    put(rig.dir / "tools/actions/d_shine.js", action("Shine", "files"));
    rig.host().look_again();
    rig.settle();
    all = rig.listed();
    REQUIRE(all.at("conflicts").size() == 2);
    CHECK(all.at("conflicts")[0].at("used") == "a_shine");
    CHECK(all.at("conflicts")[1].at("files") == Json{"c_shine", "d_shine"});
    CHECK(all.at("conflicts")[1].at("used") == "c_shine");
    CHECK(rig.state("actions/c_shine") == "on");
    CHECK(rig.state("actions/d_shine") == "replaced");
}

TEST_CASE("project extensions: asking at every frame which drawing and editor are used allocates nothing") {
    Rig rig({{"tools/scene/reach.js", drawing("Reach", "only")},
             {"tools/scene/a_path.js", drawing("Path", "first")},
             {"tools/scene/b_path.js", drawing("Path", "second")},
             {"tools/editors/quest.js", quests("Quest")}});
    ProjectScene& scene = rig.host().scene();
    const std::string one = "scene/reach", other = "scene/b_path";
    CHECK(scene.enabled(one));
    CHECK_FALSE(scene.enabled(other));
    CHECK(rig.host().contested_endings().empty());
    // Also with something turned off, whose ids are compared.
    CHECK(rig.host().set_off("editors/quest", true).empty());
    CHECK(scene.enabled(one));
    CHECK(rig.host().contested_endings().empty());
    const std::size_t before = fa::editor::testing::allocations();
    for (int i = 0; i < 100; ++i) {
        CHECK(scene.enabled(one));
        CHECK_FALSE(scene.enabled(other));
        CHECK(rig.host().contested_endings().empty());
    }
    if constexpr (fa::editor::testing::kCountsAllocations) {
        CHECK(fa::editor::testing::allocations() == before);
    }
}

TEST_CASE("project extensions: what the person turned off, an agent turns on only with writeAnywhere, by any door") {
    Rig rig({{"tools/windows/w.js",
              "export default { title: 'W', view() { return { kind: 'text', id: 't', props: { text: 'hi' } }; } };\n"},
             {"tools/editors/first.js", quests("First")},
             {"a.quest.json", "{}\n"},
             {"tools/scene/reach.js", drawing("Reach", "here")},
             {"tools/scene/a_path.js", drawing("Path", "one")},
             {"tools/scene/b_path.js", drawing("Path", "two")}});
    const CapabilitySet narrow = capability_sets::agent();
    const CapabilitySet wide = narrow.with(Capability::WriteAnywhere);
    const auto by = [&rig](const CapabilitySet& caps, const std::function<void()>& press) {
        rig.ed->agent_held(caps, "chat", press);
        rig.settle();
    };
    // `press` turns `id` on again. With the agent's own rights: still off, and the message says why.
    const auto door = [&](const std::string& id, const std::function<void()>& press) {
        INFO(id);
        if (!rig.host().off(id)) CHECK(rig.host().set_off(id, true).empty());  // turning off again closes its tabs
        rig.settle();
        rig.ed->toasts_.clear();
        by(narrow, press);
        CHECK(rig.host().off(id));
        CHECK(rig.told().find("writeAnywhere") != std::string::npos);
        by(wide, press);
        CHECK_FALSE(rig.host().off(id));
    };

    // The window's own button, which editor.ui.list marks and editor.ui.press refuses.
    rig.ed->agent_install();
    CHECK(rig.host().set_off("windows/w", true).empty());
    rig.ed->open_panel("window.w");
    rig.settle();
    const std::string windowOn = rig.node("window.w/area/win/turnOn");
    REQUIRE_FALSE(windowOn.empty());
    const CommandResult list = rig.ask("editor.ui.list", {{"panel", "window.w"}}, narrow);
    REQUIRE_MESSAGE(list.ok, list.error.dump());
    Json entry;
    for (const Json& item : list.result.at("items"))
        if (item.value("id", std::string()) == windowOn) entry = item;
    REQUIRE(entry.is_object());
    CHECK(entry.value("needsCapability", std::string()) == "writeAnywhere");
    const CommandResult refused = rig.ask("editor.ui.press", {{"id", windowOn}}, narrow);
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.dump().find("writeAnywhere") != std::string::npos);
    CHECK(rig.host().off("windows/w"));
    door("windows/w", [&] { rig.click(windowOn); });

    // The tab of a file whose editor is off.
    CHECK(rig.host().set_off("editors/first", true).empty());
    rig.settle();
    rig.ed->shell_->open_file_panel("edit.first", "a.quest.json");
    rig.settle();
    const std::string tabOn = rig.node("/turnOn");
    REQUIRE_FALSE(tabOn.empty());
    CHECK(agent_access("turnOn:editors/first").need == Capability::WriteAnywhere);
    door("editors/first", [&] { rig.click(tabOn); });

    // Settings > Editor extensions.
    rig.ed->open_settings("editorfiles");
    rig.settle();
    door("scene/reach", [&] { rig.press("xfiles:on:scene.reach"); });

    // View > Project drawings: a drawing, and all of them.
    const auto entry_of = [&rig](const std::string& atName) {
        for (const toolui::menus::Item& item : rig.ed->view_items())
            for (const toolui::menus::Item& child : item.children)
                if (child.atName == atName) return child.action;
        FAIL("not in the menu: " << atName);
        return std::function<void()>();
    };
    CHECK(rig.host().set_off("scene/reach", true).empty());
    const std::function<void()> one = entry_of("menu:project-drawings:scene/reach");
    door("scene/reach", one);
    rig.host().scene().show_all(false);
    const std::function<void()> all = entry_of("menu:project-drawings:all");
    rig.ed->toasts_.clear();
    by(narrow, all);
    CHECK_FALSE(rig.host().scene().all_shown());
    CHECK(rig.told().find("writeAnywhere") != std::string::npos);
    by(wide, all);
    CHECK(rig.host().scene().all_shown());

    // The component's menu in the Inspector: "Show the project's control".
    rig.host().show_plain("Light", true);
    rig.ed->toasts_.clear();
    by(narrow, [&] { rig.host().show_plain("Light", false); });
    CHECK(rig.told().find("writeAnywhere") != std::string::npos);
    CHECK(agent_access("insp:hdrctx:project").need == Capability::WriteAnywhere);
    CHECK(rig.ed->shell_->store().settings().at("inspectorPlain") == Json::array({"Light"}));
    by(wide, [&] { rig.host().show_plain("Light", false); });
    CHECK(rig.ed->shell_->store().settings().at("inspectorPlain") == Json::array());

    // Turning off is not this rule's, and nor is what nobody turned off; the person is never asked.
    CHECK(rig.host().set_off("scene/reach", false).empty());

    // Choosing between two writes factoria.json and nothing of the person's: writeProject.
    CHECK(agent_access("menu:project-drawings:use:scene/b_path").need == Capability::WriteProject);
    CHECK(agent_access("menu:project-drawings:scene/b_path").need == Capability::WriteAnywhere);
    const std::function<void()> use = entry_of("menu:project-drawings:use:scene/b_path");
    by(narrow, use);
    CHECK(rig.settings_file()["editor"]["chosenExtensions"]["scene"]["Path"] == "b_path");
}

TEST_CASE("project extensions: the Settings page is made again only when it has something else to say") {
    Rig rig({{"tools/actions/a_shine.js", action("Shine", "hierarchy")},
             {"tools/actions/b_shine.js", action("Shine", "hierarchy")},
             {"tools/scene/boom.js",
              "export default { title: 'Boom', for: 'Light', draw(ctx) { throw new Error('boom'); } };\n"}},
            false);
    rig.ed->open_settings("editorfiles");
    rig.settle();
    const auto state = [&rig](const char* file) { return rig.said(std::string("xfiles:state:") + file); };
    std::uint64_t revision = 0;
    const auto moved = [&] {
        const std::uint64_t now = rig.host().list_revision();
        return std::exchange(revision, now) != now;
    };
    CHECK(moved());
    const auto* kept = rig.host().overview().files.data();
    for (int i = 0; i < 5; ++i) rig.frame();
    CHECK_FALSE(moved());
    CHECK(rig.host().overview().files.data() == kept);

    // The trust.
    CHECK(state("actions.a_shine").starts_with("Waiting for trust"));
    REQUIRE(grant_project_trust(rig.dir, TrustMode::Folder).ok());
    rig.ed->trustVerifiedDir_ = rig.ed->projectDir_;
    rig.host().look_again();
    rig.settle();
    CHECK(moved());
    CHECK(state("actions.a_shine") == "On.");

    // On and off.
    CHECK(rig.host().set_off("actions/a_shine", true).empty());
    rig.settle();
    CHECK(moved());
    CHECK(state("actions.a_shine").starts_with("Turned off"));
    CHECK(rig.host().set_off("actions/a_shine", false).empty());
    rig.settle();

    // A choice.
    CHECK(state("actions.a_shine") == "On.");
    CHECK(moved());
    CHECK(rig.host().choose("actions", "Shine", "b_shine"));
    rig.settle();
    CHECK(moved());
    CHECK(state("actions.a_shine").starts_with("Replaced"));

    // Files, and what asks for more than an agent gets.
    put(rig.dir / "tools/scene/pub.js",
        "export default { title: 'Pub', capabilities: ['publish'], for: 'Light', draw() { return []; } };\n");
    rig.host().look_again();
    rig.settle();
    CHECK(moved());
    CHECK(state("scene.pub").starts_with("Waiting for Allow"));

    // A failure while it runs: the drawing is run once a light is selected and the view is in sight.
    CHECK(state("scene.boom") == "On.");
    rig.select_lamp();
    rig.ed->shell_->layout().activate("viewport");
    rig.settle();
    CHECK(moved());
    rig.ed->shell_->layout().activate("settings");
    rig.settle();
    CHECK(state("scene.boom").starts_with("Failed: "));

    // Allow: the person's press on the drawing's.
    rig.ed->shell_->layout().activate("viewport");
    rig.settle();
    rig.host().scene().allow("scene/pub");
    rig.settle();
    CHECK(moved());
    rig.ed->shell_->layout().activate("settings");
    rig.settle();
    CHECK(state("scene.pub") == "On.");
}
