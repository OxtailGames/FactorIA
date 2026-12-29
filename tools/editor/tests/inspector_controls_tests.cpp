// A project's own controls in the Inspector and its own actions (project_controls.h), through the editor's frames.
// No window: the frames are run by hand. The measures at the top are of the Inspector with no project file.
#include <doctest.h>
#include <imgui.h>

#include <algorithm>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <string>
#include <vector>

#include "editor_internal.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/tooling.h"
#include "settings_dock.h"

using namespace fa;
using namespace fa::editor;

namespace {

namespace stdfs = std::filesystem;

void put(const stdfs::path& file, const std::string& text) {
    stdfs::create_directories(file.parent_path());
    std::ofstream(file, std::ios::binary) << text;
}

// A project of `count` entities e0, e1... with the same components, and the editor on it.
struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    ImGuiContext* imgui = nullptr;

    explicit Rig(int count) {
        dir = stdfs::temp_directory_path() / ("fa_controls_" + std::to_string(std::random_device{}()));
        stdfs::remove_all(dir);
        put(dir / "factoria.json",
            R"({"format":"factoria.project/1","name":"Controls","id":"com.example.controls","mainScene":"scenes/main.scene.json"})");
        std::string scene = R"({"format":"factoria.scene/1","entities":[)";
        for (int i = 0; i < count; ++i)
            scene += std::string(i ? "," : "") + R"({"id":"e)" + std::to_string(i) +
                     R"(","components":{"Transform":{"position":[)" + std::to_string(i) +
                     R"(,0,0]},"MeshRenderer":{}}})";
        put(dir / "scenes/main.scene.json", scene + "]}");
        ed = std::make_unique<Editor>(EditorOptions{});
        ed->autotest_ = true;  // the layout file stays inside the project
        ed->engine_ = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(ed->engine_->init(c, nullptr, &err), err);
        register_fs_commands(ed->engine_->commands(), dir.generic_string());
        ed->projectDir_ = dir.generic_string();
        ed->sync_scene_path();
        imgui = ImGui::CreateContext();
        ed->build_shell();
        ed->showInspector_ = true;
        ed->open_panel("inspector");
        settle();
        ed->shell_->layout().maximize("inspector");
        settle();
    }
    void settle() {
        for (int i = 0; i < 4; ++i) frame();
    }
    ~Rig() {
        ed->projectWindows_.reset();
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        ImGui::DestroyContext(imgui);
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }

    // The toolkit's part of the editor's frame. Returns how long it took, in milliseconds.
    double frame() {
        const auto from = std::chrono::steady_clock::now();
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        ++ed->uiFrame_;
        auto flags = ed->panel_flags();
        ed->shell_->sync(flags);
        if (ed->projectWindows_) ed->projectWindows_->frame();
        ed->sync_inspector();
        ed->shell_->begin(1280, 800, 1.0f, 0.0f);
        ed->shell_->declare_dock();
        ed->shell_->end(flags);
        if (ed->projectWindows_) ed->projectWindows_->events();
        return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - from).count();
    }
};

double median(std::vector<double> v) {
    std::sort(v.begin(), v.end());
    return v.empty() ? 0.0 : v[v.size() / 2];
}

}  // namespace

TEST_CASE("inspector controls: the cost of the plain Inspector with no project file") {
    Rig rig(200);
    REQUIRE(rig.ed->shell_->shown("inspector"));
    std::vector<std::string> first, second;
    for (int i = 0; i < 100; ++i) {
        first.push_back("e" + std::to_string(i));
        second.push_back("e" + std::to_string(i + 100));
    }
    std::vector<double> one, many, still;
    for (int i = 0; i < 40; ++i) {
        rig.ed->select_id(i % 2 ? "e1" : "e0");
        one.push_back(rig.frame());
    }
    for (int i = 0; i < 20; ++i) {
        const std::vector<std::string>& ids = i % 2 ? second : first;
        rig.ed->select_ids(ids, ids.front());
        many.push_back(rig.frame());
    }
    for (int i = 0; i < 40; ++i) still.push_back(rig.frame());
    MESSAGE("frame after selecting one entity: " << median(one) << " ms; after selecting 100: " << median(many)
                                                 << " ms; a frame with 100 selected: " << median(still) << " ms");
    // Far above what it takes (a safety net, not the budget).
    CHECK(median(one) < 200.0);
    CHECK(median(many) < 400.0);
}
