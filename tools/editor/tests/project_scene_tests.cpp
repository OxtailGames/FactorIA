// A project's own drawings, handles and brushes in the scene (project_scene.h), through the editor's frames. No window:
// the frames are run by hand, with the renderer on so the scene view has its picture.
#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <filesystem>
#include <format>
#include <fstream>
#include <memory>
#include <random>
#include <string>
#include <thread>
#include <utility>
#include <vector>

#include "editor_internal.h"
#include "fa/authoring/authoring.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/tooling.h"

using namespace fa;
using namespace fa::editor;
using fa::toolui::InputEvent;

namespace {

namespace stdfs = std::filesystem;

void put_file(const stdfs::path& file, const std::string& text) {
    stdfs::create_directories(file.parent_path());
    std::ofstream(file, std::ios::binary) << text;
}

// A project of `count` entities e0, e1... in a row, and the editor on it with the scene view as large as the window.
struct SceneRig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    double clock = 1.0;

    // `files`: {path in the project, text}, written before the editor looks.
    explicit SceneRig(int count, const std::vector<std::pair<std::string, std::string>>& files = {},
                      bool trusted = true) {
        dir = stdfs::temp_directory_path() / ("fa_scene_" + std::to_string(std::random_device{}()));
        stdfs::remove_all(dir);
        put_file(
            dir / "factoria.json",
            R"({"format":"factoria.project/1","name":"Scene","id":"com.example.scene","mainScene":"scenes/main.scene.json"})");
        std::string scene =
            R"({"format":"factoria.scene/1","entities":[{"id":"cam","components":{"Transform":{"position":[0,0,10]},"Camera":{}}})";
        for (int i = 0; i < count; ++i)
            scene += R"(,{"id":"e)" + std::to_string(i) + R"(","components":{"Transform":{"position":[)" +
                     std::to_string(i % 20) + "," + std::to_string(i / 20) + R"(,0]},"MeshRenderer":{}}})";
        put_file(dir / "scenes/main.scene.json", scene + "]}");
        for (const auto& [path, text] : files) put_file(dir / path, text);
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
        ed->projectDir_ = dir.generic_string();
        ed->sync_scene_path();
        if (trusted) {
            REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
            ed->trustVerifiedDir_ = ed->projectDir_;
        }
        ed->build_shell();
        settle();
        ed->shell_->layout().maximize("viewport");
        settle();
    }
    ~SceneRig() {
        ed->projectWindows_.reset();
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }

    // The editor's frame without its window. Returns how long the editor's part took, in milliseconds (not the
    // engine's picture).
    double frame() {
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        ++ed->uiFrame_;
        ed->view_camera_sync();
        ed->engine_->render_now();
        const auto from = std::chrono::steady_clock::now();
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
        return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - from).count();
    }
    // Frames until nothing of the project's files is left to run.
    void settle() {
        for (int i = 0; i < 3; ++i) frame();
        const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (ed->projectWindows_ && !ed->projectWindows_->idle() && std::chrono::steady_clock::now() < end) {
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
            frame();
        }
        for (int i = 0; i < 4; ++i) frame();
    }
    // The free camera, turned `degrees` around what it looks at.
    void orbit(float degrees) {
        ed->viewCam_.free = ed->viewCam_.placed = true;
        ed->viewCam_.camera.orthographic = false;
        ed->viewCam_.camera.yaw += degrees;
        ed->viewCam_.camera.distance = 30.0;
    }
};

double median_of(std::vector<double> v) {
    std::sort(v.begin(), v.end());
    return v.empty() ? 0.0 : v[v.size() / 2];
}

}  // namespace

TEST_CASE("project scene: the cost of the scene view with no project file") {
    SceneRig rig(200);
    REQUIRE(rig.ed->shell_->shown("viewport"));
    REQUIRE(rig.ed->engine_->renderer()->game_target_texture().valid());
    rig.ed->select_ids({"e0", "e1", "e2"}, "e0");
    rig.settle();
    std::vector<double> turning, still;
    for (int i = 0; i < 120; ++i) {
        rig.orbit(1.0f);
        turning.push_back(rig.frame());
    }
    for (int i = 0; i < 120; ++i) still.push_back(rig.frame());
    MESSAGE("scene view, no tools/scene: a frame while orbiting " << median_of(turning) << " ms, a still one "
                                                                   << median_of(still) << " ms");
    const char* owner = rig.ed->wakes_.next().second;
    MESSAGE("frame asked for at rest by: " << std::string(owner ? owner : "nobody"));
    CHECK(median_of(turning) < 200.0);  // far above what it takes: a safety net, not the budget
}
