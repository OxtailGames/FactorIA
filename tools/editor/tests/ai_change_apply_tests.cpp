// Keep, Undo and Put back of what a run changed, through the editor (ai_changes_editor.cpp): a real project, its real
// checkpoint and the scene's commands. No window: the editor's frames are driven by hand.
#include <atomic>
#include <chrono>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <functional>
#include <memory>
#include <random>
#include <sstream>
#include <string>
#include <thread>
#include <vector>

#include "ai_panel_view.h"
#include "doctest.h"
#include "editor_internal.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/checkpoint.h"
#include "settings_dock.h"

using namespace fa;
using namespace fa::editor;

namespace {

namespace stdfs = std::filesystem;

struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    std::size_t item = 0;
    std::string checkpoint;

    Rig() {
        dir = stdfs::temp_directory_path() / ("fa_change_apply_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        stdfs::create_directories(dir / "scripts");
        write("factoria.json", R"({"format":"factoria.project/1","name":"Ai","id":"com.example.ai",)"
                               R"("mainScene":"scenes/main.scene.json"})");
        write("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[)"
                                        R"({"id":"player","name":"Player","components":{"Transform":)"
                                        R"({"position":[1,2,0]}}},{"id":"bin","name":"Bin"}]})");
        write("scripts/a.js", "let a = 1;\n");

        ed = std::make_unique<Editor>(EditorOptions{});
        ed->engine_ = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(ed->engine_->init(c, nullptr, &err), err);
        ed->projectDir_ = dir.generic_string();
        ed->install_command_overrides();
        REQUIRE(ed->engine_->commands().call("scene.load", Json{{"path", "scenes/main.scene.json"}}).ok);
        ed->sync_scene_path();
    }
    ~Rig() {
        ed->aiChanges_.reset();  // its threads read the project
        ed->engine_->shutdown();
        ed.reset();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }

    void write(const char* path, const std::string& text) { std::ofstream(dir / path, std::ios::binary) << text; }
    std::string read(const char* path) const {
        std::ifstream in(dir / path, std::ios::binary);
        std::ostringstream out;
        out << in.rdbuf();
        return out.str();
    }
    bool exists(const char* path) const { return stdfs::exists(dir / path); }

    void call(const char* command, const Json& args) {
        const CommandResult r = ed->engine_->commands().call(command, args);
        INFO(command);
        REQUIRE(r.ok);
    }
    void move(const char* id, double x) {
        call("scene.set_component",
             Json{{"id", id}, {"component", "Transform"}, {"fields", {{"position", {x, 2, 0}}}}});
    }
    double x(const char* id) const {
        const Entity e = ed->world().find_by_id(id);
        return ed->world().get<Transform>(e)->position.x;
    }
    bool has(const char* id) const { return !ed->world().find_by_id(id).is_null(); }

    // One run of the assistant: the player moves, a script changes and another appears.
    void run(i64 startedAt = 100) {
        run_of(startedAt, [this] {
            move("player", 5);
            write("scripts/a.js", "let a = 2;\n// run\n");
            write("scripts/new.js", "let n = 1;\n");
        });
    }
    // A run that does `work`; `late` is what somebody does between the run's close and the reading of its files.
    void run_of(i64 startedAt, const std::function<void()>& work, const std::function<void()>& late = {}) {
        const auto made = checkpoint_create(dir.generic_string(), "before");
        REQUIRE(made.ok());
        checkpoint = made.value().info.id;
        auto before = std::make_shared<const Json>(ed->snapshot_state());
        work();
        auto diff = checkpoint_diff(dir.generic_string(), checkpoint);
        REQUIRE(diff.ok());
        if (late) late();
        ed->ai_build_changes(checkpoint, before, std::make_shared<const Json>(ed->snapshot_state()), diff.value());
        ChatItem it;
        it.kind = ChatItem::Kind::Run;
        it.checkpointId = checkpoint;
        it.modified = diff.value().modified;
        it.added = diff.value().added;
        it.sceneChanged = true;  // as the person's Revert would list it
        it.startedAt = startedAt;
        it.endedAt = startedAt + 10;
        item = ed->chat_.current().items.size();
        ed->chat_.current().items.push_back(std::move(it));
        REQUIRE(until([this] { return view().model != nullptr; }));
    }

    AiChanges view() {
        AiPanelHost host;
        ed->ai_changes_host(host);
        return host.changes(ed->chat_.current().items[item]);
    }
    bool until(const std::function<bool()>& done) {
        for (int i = 0; i < 20000; ++i) {
            ed->ai_changes_poll();
            if (done()) return true;
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
        }
        return false;
    }
    // The job that prepares the files, then what it wrote of the marks.
    void settle() {
        REQUIRE(until([this] { return !ed->ai_changes_busy(); }));
    }

    // The entry of a field of an entity, or of a file.
    std::size_t entry(const std::string& group) {
        const AiChanges c = view();
        for (std::size_t i = 0; i < c.model->changes.size(); ++i) {
            const ChangeGroup& g = c.model->groups[c.model->changes[i].group];
            if ((g.isFile ? g.path : g.entity) == group) return i;
        }
        FAIL("no entry of " << group);
        return 0;
    }
    ChangeMark mark(const std::string& group) { return view().marks->of(entry(group)); }
    std::vector<std::string> kids(const char* id) const {
        std::vector<std::string> out;
        for (const Entity e : ed->world().children(ed->world().find_by_id(id))) out.push_back(ed->world().id_of(e));
        return out;
    }
    void spawn(const char* id, const char* parent) {
        call("scene.spawn", Json{{"id", id}, {"name", id}, {"parent", parent}});
    }
    std::string parent_of(const char* id) const {
        const Entity p = ed->world().parent(ed->world().find_by_id(id));
        return ed->world().alive(p) ? ed->world().id_of(p) : std::string();
    }
    std::size_t checkpoints() const { return checkpoint_list(dir.generic_string()).size(); }

    void act(const std::string& group, const std::string& what) {
        ed->ai_change_act(item, entry(group), 1, what);
        settle();
    }
    // Every entry at once, as "Undo all" of a heading would.
    void act_all(const std::string& what) {
        ed->ai_change_act(item, 0, view().model->changes.size(), what);
        settle();
    }
    std::string said() const { return ed->toasts_.empty() ? std::string() : ed->english(ed->toasts_.back().text); }
};

bool contains(const std::string& text, const char* part) { return text.find(part) != std::string::npos; }

}  // namespace

TEST_CASE("ai change apply: keep marks, undo writes the file and the scene, put back writes them again") {
    Rig r;
    r.run();
    r.act("scripts/new.js", "keep");
    CHECK(r.mark("scripts/new.js") == ChangeMark::Kept);
    CHECK(r.exists("scripts/new.js"));

    r.act_all("undo");
    CHECK(r.view().question.empty());
    CHECK(r.x("player") == doctest::Approx(1.0));
    CHECK(r.read("scripts/a.js") == "let a = 1;\n");
    CHECK_FALSE(r.exists("scripts/new.js"));
    CHECK(r.mark("player") == ChangeMark::Undone);
    CHECK(r.mark("scripts/a.js") == ChangeMark::Undone);
    CHECK(stdfs::is_empty(r.dir / ".factoria" / "checkpoints" / "staging"));

    r.act_all("redo");
    CHECK(r.view().question.empty());
    CHECK(r.x("player") == doctest::Approx(5.0));
    CHECK(r.read("scripts/a.js") == "let a = 2;\n// run\n");
    CHECK(r.read("scripts/new.js") == "let n = 1;\n");
    CHECK(r.mark("player") == ChangeMark::None);
    CHECK(r.mark("scripts/a.js") == ChangeMark::None);
}

TEST_CASE("ai change apply: undoing files is prepared off the editor's thread and asks for frames meanwhile") {
    Rig r;
    r.run();
    r.ed->ai_change_act(r.item, r.entry("scripts/a.js"), 1, "undo");
    CHECK(r.ed->ai_change_pending());
    CHECK(r.ed->ai_changes_busy());                                     // update_ai_panel asks for the next frame
    CHECK(r.read("scripts/a.js") == "let a = 2;\n// run\n");            // nothing is written before that frame
    r.ed->ai_change_act(r.item, r.entry("scripts/new.js"), 1, "undo");  // one at a time
    CHECK(contains(r.said(), "still being prepared"));
    r.settle();
    CHECK(r.read("scripts/a.js") == "let a = 1;\n");
    CHECK(r.exists("scripts/new.js"));
}

TEST_CASE("ai change apply: what changed since the run is asked about, and both answers") {
    Rig r;
    r.run();
    r.move("player", 9);
    r.write("scripts/a.js", "// mine\n");

    r.act_all("undo");
    CHECK(contains(r.view().question, "scripts/a.js"));
    CHECK(contains(r.view().question, "player"));
    CHECK(r.x("player") == doctest::Approx(9.0));
    CHECK(r.read("scripts/a.js") == "// mine\n");
    CHECK(r.exists("scripts/new.js"));

    r.act_all("cancel");
    CHECK(r.view().question.empty());

    SUBCASE("leaving them") {
        r.act_all("undo");
        r.act_all("skip");
        CHECK(r.x("player") == doctest::Approx(9.0));
        CHECK(r.read("scripts/a.js") == "// mine\n");
        CHECK_FALSE(r.exists("scripts/new.js"));  // what did not change goes back
        CHECK(r.mark("player") == ChangeMark::None);
        CHECK(r.mark("scripts/a.js") == ChangeMark::None);
        CHECK(r.mark("scripts/new.js") == ChangeMark::Undone);
    }
    SUBCASE("writing over them") {
        r.act_all("undo");
        r.act_all("overwrite");
        CHECK(r.x("player") == doctest::Approx(1.0));
        CHECK(r.read("scripts/a.js") == "let a = 1;\n");
        CHECK(r.mark("player") == ChangeMark::Undone);
        CHECK(r.mark("scripts/a.js") == ChangeMark::Undone);
    }
}

TEST_CASE("ai change apply: an entity or a file that is gone") {
    Rig r;
    r.run();
    r.call("scene.destroy", Json{{"id", "player"}});
    r.act("player", "undo");
    CHECK_FALSE(r.has("player"));
    CHECK(r.mark("player") == ChangeMark::None);
    CHECK(contains(r.said(), "not there any more"));

    stdfs::remove(r.dir / "scripts" / "a.js");
    r.act("scripts/a.js", "undo");
    CHECK(contains(r.view().question, "scripts/a.js"));  // deleted since: asked, not written
    CHECK_FALSE(r.exists("scripts/a.js"));
    r.act("scripts/a.js", "overwrite");
    CHECK(r.read("scripts/a.js") == "let a = 1;\n");
    CHECK(r.mark("scripts/a.js") == ChangeMark::Undone);
}

TEST_CASE("ai change apply: the scene's entries wait for their scene, the files do not") {
    Rig r;
    r.run();
    r.write("scenes/other.scene.json", R"({"format":"factoria.scene/1","entities":[{"id":"player"}]})");
    r.call("scene.load", Json{{"path", "scenes/other.scene.json"}});
    r.ed->sync_scene_path();
    const double was = r.x("player");
    r.act_all("undo");
    CHECK(r.x("player") == doctest::Approx(was));
    CHECK(r.mark("player") == ChangeMark::None);
    CHECK(r.read("scripts/a.js") == "let a = 1;\n");
    CHECK(r.mark("scripts/a.js") == ChangeMark::Undone);
    bool told = false;
    for (const auto& t : r.ed->toasts_) told = told || contains(r.ed->english(t.text), "Open scenes/main.scene.json");
    CHECK(told);
}

TEST_CASE("ai change apply: a scene somebody else edited during the run is asked about") {
    Rig r;
    r.run();
    const std::string mine = r.ed->chat_.current().id;
    r.ed->chat_.current().items[r.item].scenePath = "scenes/main.scene.json";
    AiChat& other = r.ed->chat_.add(100);
    other.title = "Second";
    ChatItem it;
    it.kind = ChatItem::Kind::Run;
    it.checkpointId = "meanwhile";
    it.sceneChanged = true;
    it.scenePath = "scenes/main.scene.json";
    it.startedAt = 105;
    it.endedAt = 120;
    other.items.push_back(it);
    r.ed->chat_.select(r.ed->chat_.index_of(mine));
    r.act("player", "undo");
    CHECK(contains(r.view().question, "Second"));
    CHECK(r.x("player") == doctest::Approx(5.0));
    r.act("player", "cancel");

    // A run that started once this one was over left its marks in the values: nothing to ask here.
    AiChat* later = r.ed->chat_.find(r.ed->chat_.tabs.back().id);
    REQUIRE(later);
    later->items.back().startedAt = 200;
    later->items.back().endedAt = 210;
    r.ed->chat_.current().items[r.item].sceneOthers = true;
    r.act("player", "undo");
    CHECK(contains(r.view().question, "by hand"));
    CHECK_FALSE(contains(r.view().question, "Second"));
    r.act("player", "overwrite");
    CHECK(r.x("player") == doctest::Approx(1.0));
}

TEST_CASE("ai change apply: a run knows whether the person edited the scene while it was going") {
    for (const bool person : {false, true}) {
        CAPTURE(person);
        Rig r;
        AiRun run(r.ed->chat_.current().id);
        run.startedAt = 100;
        r.ed->ai_run_checkpoint_begin(run, "Move the player");
        const std::uint64_t edits = r.ed->sceneEdits_;
        r.move("player", 5);
        r.ed->note_scene_edit();
        r.ed->aiSceneEdits_ += r.ed->sceneEdits_ - edits;
        if (person) r.ed->begin_edit("person");
        r.ed->ai_run_checkpoint_finish(run, r.ed->chat_.current());
        REQUIRE_FALSE(r.ed->chat_.current().items.empty());
        CHECK(r.ed->chat_.current().items.back().sceneOthers == person);
    }
}

TEST_CASE("ai change apply: what another run is working in is left, what it also changed is asked about") {
    Rig r;
    r.run();
    REQUIRE_FALSE(r.ed->aiLocks_.acquire("other chat", {"scripts/b.js"}).has_value());
    r.act_all("undo");
    CHECK(r.x("player") == doctest::Approx(1.0));  // the scene is not in that folder
    CHECK(r.read("scripts/a.js") == "let a = 2;\n// run\n");
    CHECK(r.exists("scripts/new.js"));
    CHECK(r.mark("scripts/a.js") == ChangeMark::None);
    CHECK(contains(r.said(), "is working in its folder"));
    r.ed->aiLocks_.release_run("other chat");

    // Another chat's run changed one of the files after this one.
    const std::string mine = r.ed->chat_.current().id;
    AiChat& other = r.ed->chat_.add(200);
    other.title = "Second";
    ChatItem it;
    it.kind = ChatItem::Kind::Run;
    it.checkpointId = "later";
    it.modified = {"scripts/a.js"};
    it.startedAt = 200;
    it.endedAt = 210;
    other.items.push_back(std::move(it));
    r.ed->chat_.select(r.ed->chat_.index_of(mine));
    r.act("scripts/a.js", "undo");
    CHECK(contains(r.view().question, "Second"));
    CHECK(r.read("scripts/a.js") == "let a = 2;\n// run\n");
}

TEST_CASE("ai change apply: a row's mark follows Ctrl+Z and Ctrl+Y") {
    Rig r;
    r.run();
    r.act("player", "undo");
    CHECK(r.mark("player") == ChangeMark::Undone);
    r.ed->undo();
    r.settle();
    CHECK(r.x("player") == doctest::Approx(5.0));
    CHECK(r.mark("player") == ChangeMark::None);
    r.ed->redo();
    r.settle();
    CHECK(r.x("player") == doctest::Approx(1.0));
    CHECK(r.mark("player") == ChangeMark::Undone);

    r.act("player", "redo");  // Put back is a step too
    CHECK(r.mark("player") == ChangeMark::None);
    r.ed->undo();
    r.settle();
    CHECK(r.x("player") == doctest::Approx(1.0));
    CHECK(r.mark("player") == ChangeMark::Undone);
}

TEST_CASE("ai change apply: a child the run removed or added comes back under its parent, at its place") {
    Rig r;
    r.spawn("c1", "bin");
    r.spawn("c2", "bin");
    SUBCASE("removed") {
        r.run_of(100, [&] { r.call("scene.destroy", Json{{"id", "c1"}}); });
        r.act("c1", "undo");
        CHECK(r.kids("bin") == std::vector<std::string>{"c1", "c2"});
        r.act("c1", "redo");
        CHECK(r.kids("bin") == std::vector<std::string>{"c2"});
    }
    SUBCASE("added") {
        r.run_of(100, [&] { r.spawn("c3", "bin"); });
        r.act("c3", "undo");
        CHECK(r.kids("bin") == std::vector<std::string>{"c1", "c2"});
        r.act("c3", "redo");
        CHECK(r.kids("bin") == std::vector<std::string>{"c1", "c2", "c3"});
    }
}

TEST_CASE("ai change apply: undoing a group the run made keeps the entity it moved into it") {
    Rig r;
    r.run_of(100, [&] {
        r.call("scene.spawn", Json{{"id", "group"}, {"name", "Group"}});
        r.call("scene.set_parent", Json{{"id", "player"}, {"parent", "group"}});
        r.spawn("leaf", "group");
    });
    r.act("group", "undo");
    CHECK_FALSE(r.has("group"));
    CHECK_FALSE(r.has("leaf"));  // made by the run too
    REQUIRE(r.has("player"));
    CHECK(r.parent_of("player").empty());
    CHECK(r.x("player") == doctest::Approx(1.0));
    r.ed->undo();
    r.settle();
    CHECK(r.parent_of("player") == "group");
    CHECK(r.has("leaf"));
}

TEST_CASE("ai change apply: undoing files one by one does not push out the checkpoints of earlier runs") {
    Rig r;
    const auto first = checkpoint_create(r.dir.generic_string(), "an earlier run");
    REQUIRE(first.ok());
    r.run();
    const std::size_t listed = r.checkpoints();
    for (int i = 0; i < 20; ++i) {
        r.act("scripts/a.js", "undo");
        r.act("scripts/a.js", "redo");
    }
    CHECK(r.read("scripts/a.js") == "let a = 2;\n// run\n");
    CHECK(r.checkpoints() == listed);
    CHECK(checkpoint_diff(r.dir.generic_string(), first.value().info.id).ok());
    CHECK(checkpoint_diff(r.dir.generic_string(), r.checkpoint).ok());
}

TEST_CASE("ai change apply: what changed after the question was shown is asked about again") {
    Rig r;
    r.run();
    r.write("scripts/a.js", "// mine\n");
    r.act_all("undo");
    CHECK_FALSE(contains(r.view().question, "scripts/new.js"));
    r.write("scripts/new.js", "// mine too\n");
    r.act_all("overwrite");
    CHECK(contains(r.view().question, "scripts/new.js"));
    CHECK(r.read("scripts/a.js") == "// mine\n");  // nothing is written until the new one is answered
    CHECK(r.read("scripts/new.js") == "// mine too\n");
    r.act_all("overwrite");
    CHECK(r.view().question.empty());
    CHECK(r.read("scripts/a.js") == "let a = 1;\n");
    CHECK_FALSE(r.exists("scripts/new.js"));
}

TEST_CASE("ai change apply: a file written after the run closed counts as changed since") {
    Rig r;
    r.run_of(
        100, [&] { r.write("scripts/a.js", "let a = 2;\n"); },
        [&] { r.write("scripts/a.js", "// written while the changes were read\n"); });
    r.act("scripts/a.js", "undo");
    CHECK(contains(r.view().question, "scripts/a.js"));
    CHECK(r.read("scripts/a.js") == "// written while the changes were read\n");
}

TEST_CASE("ai change apply: a file that cannot be written is said, and the others are recorded") {
    Rig r;
    r.run();
    stdfs::remove(r.dir / "scripts" / "a.js");
    stdfs::create_directory(r.dir / "scripts" / "a.js");  // a folder where the file has to go
    r.act_all("undo");
    r.act_all("overwrite");
    CHECK(contains(r.said(), "scripts/a.js"));
    CHECK(r.mark("scripts/a.js") == ChangeMark::None);
    CHECK_FALSE(r.exists("scripts/new.js"));
    CHECK(r.mark("scripts/new.js") == ChangeMark::Undone);
    CHECK(r.mark("player") == ChangeMark::Undone);
}

TEST_CASE("ai change apply: unsaved graphics settings hold factoria.json") {
    Rig r;
    CHECK_FALSE(r.ed->ai_has_unsaved_file("factoria.json"));
    r.ed->graphicsDir_ = r.ed->projectDir_;
    r.ed->graphicsWork_ = r.ed->graphicsSaved_;
    r.ed->graphicsWork_.sharpness = 0.9;
    CHECK(r.ed->ai_has_unsaved_file("factoria.json"));
    CHECK_FALSE(r.ed->ai_has_unsaved_file("scripts/a.js"));
}

TEST_CASE("settings graphics: factoria.json written outside is taken, or said when there are edits") {
    Rig r;
    r.ed->graphicsDir_ = r.ed->projectDir_;
    r.ed->graphics_settings_reload();

    GraphicsSettings outside = r.ed->graphicsSaved_;
    outside.sharpness = 0.25;
    REQUIRE(write_graphics_settings(r.ed->projectDir_, outside).ok());
    r.ed->graphics_settings_check_disk();
    CHECK(r.ed->graphicsWork_.sharpness == doctest::Approx(0.25));
    CHECK(r.ed->graphicsMessage_.empty());

    r.ed->graphicsWork_.sharpness = 0.9;  // the person's, not saved yet
    outside.sharpness = 0.75;
    REQUIRE(write_graphics_settings(r.ed->projectDir_, outside).ok());
    r.ed->graphics_settings_check_disk();
    CHECK(r.ed->graphicsWork_.sharpness == doctest::Approx(0.9));
    CHECK(contains(r.ed->graphicsMessage_, "changed on disk"));
}

TEST_CASE("settings window: an editor closing with an icon on screen lets go of it in time") {
    std::vector<std::uint32_t> dropped;  // before the editor: its destructor still adds to it
    Rig r;
    // The panels hand their textures to these as they are destroyed: declared before every panel, so destroyed after.
    const std::less<const void*> before;
    CHECK(before(&r.ed->retiredTextures_, &r.ed->settings_));
    CHECK(before(&r.ed->retiredTextures_, &r.ed->imageDock_));
    CHECK(before(&r.ed->retiredTextures_, &r.ed->graphDock_));
    CHECK(before(&r.ed->uiFrame_, &r.ed->settings_));

    Image picture;
    picture.width = picture.height = 32;
    picture.rgba.assign(32 * 32 * 4, 200);
    REQUIRE(save_png(picture, (r.dir / "icon.png").generic_string()).ok());
    r.ed->settings_dock();
    IconViews& icons = r.ed->settings_->icons;
    Editor* const ed = r.ed.get();  // r.ed is already null while the editor's destructor runs
    icons.set_textures(
        [](const Image&, std::uint32_t& image, std::uint32_t& view) { return image = 7, view = 8, true; },
        [&dropped, ed](std::uint32_t image, std::uint32_t view) {
            dropped.push_back(image);
            ed->retiredTextures_.push_back({ed->uiFrame_, image, view});
        });
    const auto see = [&] {
        for (int i = 0; i < 2000; ++i) {
            if (icons.get(r.ed->projectDir_, "icon.png", 64, 1).view == 8) return true;
            icons.poll();
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
        }
        return false;
    };
    REQUIRE(see());
    r.ed->release_painter_pictures();  // what on_cleanup does before the GPU shuts down
    CHECK(dropped == std::vector<std::uint32_t>{7});
    CHECK(r.ed->retiredTextures_.empty());
    REQUIRE(see());  // and one still held when the editor is destroyed is safe too
}

TEST_CASE("settings window: the rows are made again after an install ends and after factoria.json is read again") {
    Rig r;
    SetupContext fake;  // looks at nothing of this computer, runs and downloads nothing
    fake.env = [](const std::string&) { return std::string(); };
    fake.home = (r.dir / "home").generic_string();
    fake.machineConfigPath = (r.dir / "export.json").generic_string();
    fake.executableDir = (r.dir / "no-exe").generic_string();
    fake.applicationsDir = (r.dir / "no-apps").generic_string();
    fake.run = [](const ProcessOptions&) -> Result<ProcessResult> { return make_error("no programs in a test"); };
    fake.download = [](const DownloadRequest&) {
        DownloadResult refused;
        refused.error = make_error("no downloads in a test");
        return refused;
    };
    fake.toolchainSearch = AndroidToolchainSearch{};
    fake.toolchainSearch->env = fake.env;
    r.ed->setupTestContext_ = fake;
    SettingsDock& d = r.ed->settings_dock();

    d.rowsStale = false;
    SetupInstallOptions nothing;
    nothing.component = "nope";  // an install that ends at once
    REQUIRE(r.ed->setupJob_.start(nothing, r.ed->make_setup_context()));
    r.ed->setupJob_.wait();
    r.ed->poll_setup();
    CHECK(d.rowsStale);

    d.rowsStale = false;
    r.ed->platformSettings_.env = fake.env;
    r.ed->platformSettings_.toolchainSearch = fake.toolchainSearch;
    r.ed->platformSettings_.load(r.ed->projectDir_, fake.machineConfigPath);
    d.act = PlatformAct::Reload;  // the button of "factoria.json changed on disk"
    r.ed->run_platform_acts();
    CHECK(d.rowsStale);
}

TEST_CASE("ai change apply: restoring the scene file keeps the undo history") {
    Rig r;
    r.ed->undo_.push_back(UndoEntry::snapshot(r.ed->snapshot_state()));  // a step of the person's
    r.move("bin", 3);
    r.call("scene.save", Json::object());
    r.run_of(100, [&] {
        std::string text = r.read("scenes/main.scene.json");
        const std::size_t at = text.find("\"Bin\"");
        REQUIRE(at != std::string::npos);
        r.write("scenes/main.scene.json", text.replace(at, 5, "\"Box\""));
    });
    r.act("scenes/main.scene.json", "undo");
    CHECK(r.view().question.empty());
    CHECK(contains(r.read("scenes/main.scene.json"), "\"Bin\""));
    CHECK(r.ed->undo_depth() == 2);
    r.ed->undo();  // what was on screen before the file came back
    r.ed->undo();  // and the person's own step
    r.settle();
    CHECK(r.x("bin") == doctest::Approx(0.0));
}

TEST_CASE("ai compare: the camera of the run while it is open, the person's after it") {
    Rig r;
    r.run();
    AiPanelHost host;
    r.ed->ai_changes_host(host);
    const auto button = [&] { return host.compare(r.item); };
    const auto press = [&] { host.change(r.item, 0, 0, "compare"); };
    const auto seen = [&] { return r.ed->viewCam_.camera.to_json().dump(); };

    CHECK(button().reason.value() == "editor.ai.changes.compareNone");
    press();
    CHECK(r.ed->aiCompare_.shown().empty());  // nothing to compare with

    AiBeforePicture before;
    before.width = before.height = 1;
    before.rgba = {0, 0, 0, 255};
    before.camera.pivot.x = 40.0;
    before.scene = r.ed->scenePath_;
    r.ed->aiCompare_.keep(r.checkpoint, before);
    r.ed->viewCam_.camera.pivot.x = 7.0;
    r.ed->viewCam_.free = false;
    const std::string mine = seen();
    CHECK(button().reason.empty());

    press();
    CHECK(button().open);
    CHECK(r.ed->viewCam_.free);
    CHECK(r.ed->viewCam_.camera.pivot.x == doctest::Approx(40.0));
    press();
    CHECK_FALSE(button().open);
    CHECK_FALSE(r.ed->viewCam_.free);
    CHECK(seen() == mine);

    press();
    r.ed->play_ = PlayState::Playing;
    r.ed->ai_compare_poll();
    CHECK(r.ed->aiCompare_.shown().empty());  // a game runs: closed, the camera back
    CHECK(seen() == mine);
    CHECK(button().reason.value() == "editor.ai.panel.gameRuns");
    r.ed->play_ = PlayState::Edit;

    before.scene = "scenes/other.scene.json";
    r.ed->aiCompare_.keep(r.checkpoint, before);
    CHECK(button().reason.value() == "editor.ai.changes.compareScene");
    press();
    CHECK(r.ed->aiCompare_.shown().empty());
    CHECK(seen() == mine);
}

TEST_CASE("ai compare: a bounded number of pictures, and a line that stays on the picture") {
    AiComparison c;
    for (std::size_t i = 0; i < AiComparison::kKept + 2; ++i) c.keep("cp" + std::to_string(i), AiBeforePicture{});
    CHECK(c.find("cp0") == nullptr);
    CHECK(c.find("cp1") == nullptr);
    CHECK(c.find("cp2") != nullptr);
    c.set_split(-1.0f);
    CHECK(c.split() == 0.0f);
    c.set_split(2.0f);
    CHECK(c.split() == 1.0f);
    c.set_split(std::nanf(""));
    CHECK(c.split() == 0.0f);
    c.show("cp3");
    CHECK(c.split() == 0.5f);
}
