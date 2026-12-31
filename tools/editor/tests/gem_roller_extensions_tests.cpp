// The editor extensions that examples/gem-roller carries in tools/, each one used once on a copy of the example, through
// the editor's frames and without a window. The autotest (section EZ) does the same in the real window, and the example's
// own `factoria test` covers its game window.
#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <filesystem>
#include <memory>
#include <random>
#include <string>
#include <thread>
#include <vector>

#include "editor_internal.h"
#include "fa/authoring/authoring.h"
#include "fa_test_paths.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/toolui/registry.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/tooling.h"
#include "project_file_editors.h"
#include "project_scene.h"
#include "project_windows.h"
#include "selection.h"

using namespace fa;
using namespace fa::editor;

namespace {

namespace stdfs = std::filesystem;

struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;

    Rig() {
        dir = stdfs::temp_directory_path() / ("fa_gems_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir);
        const stdfs::path example = stdfs::path(u8"" FA_REPO_ROOT) / "examples" / "gem-roller";
        for (const stdfs::directory_entry& entry : stdfs::directory_iterator(example))
            if (entry.path().filename() != ".factoria")
                stdfs::copy(entry.path(), dir / entry.path().filename(), stdfs::copy_options::recursive);
        ed = std::make_unique<Editor>(EditorOptions{});
        ed->autotest_ = true;  // the layout file stays inside the project
        ed->engine_ = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = fs::path_to_utf8(dir);
        c.headless = true;
        c.hotReload = false;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(ed->engine_->init(c, nullptr, &err), err);
        register_fs_commands(ed->engine_->commands(), c.projectDir);
        ed->projectDir_ = c.projectDir;
        ed->sync_scene_path();
        REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
        ed->trustVerifiedDir_ = ed->projectDir_;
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
        ed->shell_->begin(1280, 1000, 1.0f, 0.0f);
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
    toolui::Ui& ui() { return ed->shell_->ui(); }
    ProjectWindows& host() { return *ed->projectWindows_; }
    // The id of the node or item that ends with `end`, "" without one.
    std::string id_of(const std::string& end) {
        std::vector<Json> open{toolui::registry_json(ui())};
        while (!open.empty()) {
            const Json next = std::move(open.back());
            open.pop_back();
            if (next.is_object()) {
                const auto id = next.find("id");
                if (id != next.end() && id->is_string() && id->get<std::string>().ends_with(end))
                    return id->get<std::string>();
            }
            if (next.is_array() || next.is_object())
                for (const Json& child : next)
                    if (child.is_structured()) open.push_back(child);
        }
        return {};
    }
    void set(const std::string& end, const Json& value) {
        INFO(end);
        const std::string id = id_of(end);
        REQUIRE_FALSE(id.empty());
        const auto done = toolui::registry_set(ui(), id, value);
        REQUIRE_MESSAGE(done.ok(), done.error().message);
        settle();
    }
    void press(const std::string& end) {
        INFO(end);
        const std::string id = id_of(end);
        REQUIRE_FALSE(id.empty());
        if (ui().scroll_into_view(id)) settle();
        const auto done = toolui::registry_press(ui(), id);
        REQUIRE_MESSAGE(done.ok(), done.error().message);
        settle();
    }
    void select(const std::string& id) {
        ed->select_ids({id}, id);
        settle();
    }
    const Script* script(const char* id) {
        World& world = ed->engine_->world();
        const Entity e = world.find_by_id(id);
        return e.is_null() ? nullptr : world.get<Script>(e);
    }
    float amplitude(const char* id, int axis) {
        const Script* s = script(id);
        REQUIRE(s);
        return s->props.at("amplitude").at(static_cast<std::size_t>(axis)).get<float>();
    }
    int painted() {
        World& world = ed->engine_->world();
        int count = 0;
        for (const Entity e : world.entities()) {
            const std::vector<std::string>& tags = world.info(e).tags;
            if (std::find(tags.begin(), tags.end(), "bonus") != tags.end()) ++count;
        }
        return count;
    }
};

}  // namespace

TEST_CASE("gem-roller: every editor extension of the example does its job") {
    Rig rig;

    // The Inspector's control of scripts/mover.js.
    rig.ed->open_panel("inspector");
    rig.ed->shell_->layout().activate("inspector");
    rig.select("mover_1");
    CHECK(rig.amplitude("mover_1", 0) != 0.0f);
    std::size_t steps = rig.ed->undo_.size();
    rig.press("/axes/axisZ");
    CHECK(rig.amplitude("mover_1", 0) == 0.0f);
    CHECK(rig.amplitude("mover_1", 2) != 0.0f);
    CHECK(rig.ed->undo_.size() == steps + 1);

    // The action, as the menu of the Hierarchy offers it.
    rig.select("plat_a");
    CHECK(rig.script("plat_a") == nullptr);
    steps = rig.ed->undo_.size();
    bool offered = false;
    for (const toolui::menus::Item& item : rig.host().action_items("hierarchy", rig.host().selection_target()))
        if (item.atName == "action:make_mover") {
            offered = true;
            item.action();
            rig.settle();
            break;
        }
    REQUIRE(offered);
    REQUIRE(rig.script("plat_a"));
    CHECK(rig.script("plat_a")->path == "scripts/mover.js");
    CHECK(rig.ed->undo_.size() == steps + 1);

    // The drawing of the path and its handle.
    rig.ed->shell_->layout().activate("viewport");
    rig.select("mover_2");
    const SceneDrawing* path = rig.host().scene().drawing("scene/mover_path");
    REQUIRE(path);
    steps = rig.ed->undo_.size();
    rig.set("/handle:mover_path:travel@mover_2", 6.0);
    CHECK(std::fabs(rig.amplitude("mover_2", 2) + rig.amplitude("mover_2", 0) - 6.0f) < 0.05f);
    CHECK(rig.ed->undo_.size() == steps + 1);

    // The brush: a stroke over the first platform leaves painted gems, in one step of Undo.
    rig.select("plat_start");
    rig.host().scene().arm("scene/gem_brush");
    rig.settle();
    const int before = rig.painted();
    steps = rig.ed->undo_.size();
    rig.set("/brush:gem_brush", Json::parse("[[-2.5,0.5,0],[2.5,0.5,0]]"));
    CHECK(rig.painted() >= before + 2);
    CHECK(rig.ed->undo_.size() == steps + 1);
    rig.host().scene().disarm();
    rig.settle();

    // The file editor of the course: what it saves is what the game's scripts import.
    const std::string course = "data/main.course.json";
    REQUIRE(rig.ed->open_project_file(course, file_type_of(*file_kinds(), course)));
    rig.settle();
    rig.set("/gemCountRow/gemCount", 3);
    CHECK(rig.host().has_unsaved(course));
    rig.press("/doc/bar/save");
    CHECK_FALSE(rig.host().has_unsaved(course));
    const Result<std::string> text = fs::read_text(fs::path_to_utf8(rig.dir / "data" / "main.course.json"));
    REQUIRE(text.ok());
    CHECK(Json::parse(text.value()).at("gems").at("count") == 3);

    // Play: the game scatters what the file now asks for, besides the painted gems.
    rig.ed->play();
    rig.ed->engine_->step(2);
    int scattered = 0;
    World& world = rig.ed->engine_->world();
    for (const Entity e : world.entities()) {
        const std::vector<std::string>& tags = world.info(e).tags;
        if (std::find(tags.begin(), tags.end(), "gem") != tags.end() &&
            std::find(tags.begin(), tags.end(), "bonus") == tags.end())
            ++scattered;
    }
    CHECK(scattered == 3);
    rig.ed->stop();
}
