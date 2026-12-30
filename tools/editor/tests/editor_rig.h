// The editor's own frame for tests: a project open, no window.
#pragma once

#include <doctest.h>

#include <atomic>
#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <string>

#include "editor_internal.h"
#include "editor_strings.h"
#include "fa/runtime/engine.h"
#include "shell.h"

namespace fa::editor::testing {

// What a text of the editor says in English: the messages of models and jobs are Text, not strings.
inline std::string en(const toolui::Text& text) {
    static const std::unique_ptr<toolui::Strings> strings = [] {
        auto s = std::make_unique<toolui::Strings>();
        add_editor_strings(*s);
        return s;
    }();
    return strings->resolve_english(text);
}

namespace stdfs = std::filesystem;

// An editor with a project open and no window, running its own frame. Nothing of this computer is looked at: no
// device tool, no toolchain, no program.
struct EditorRig {
    int width = 1600, height = 1000;
    stdfs::path dir;
    std::unique_ptr<Editor> ed;

    EditorRig() {
        dir = stdfs::temp_directory_path() / ("fa_editor_closing_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"C","id":"com.example.c",)"
            << R"("mainScene":"scenes/main.scene.json"})";
        std::ofstream(dir / "scenes" / "main.scene.json", std::ios::binary)
            << R"({"format":"factoria.scene/1","entities":[{"name":"Box","components":{"Transform":{}}}]})";
        ed = std::make_unique<Editor>(EditorOptions{});
        ed->autotest_ = true;  // never the person's own files
        ed->engine_ = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = true;  // as in the editor: its files are watched, so no panel polls them
        c.fileWatcher = true;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(ed->engine_->init(c, nullptr, &err), err);
        REQUIRE(ed->engine_->file_watcher()[0] != '\0');
        ed->projectDir_ = dir.generic_string();
        ed->install_command_overrides();
        REQUIRE(ed->engine_->commands().call("scene.load", Json{{"path", "scenes/main.scene.json"}}).ok);
        ed->sync_scene_path();

        ed->setupTestContext_ = SetupContext{};
        ed->setupTestContext_->env = [](const std::string&) { return std::string(); };
        ed->setupTestContext_->home = (dir / "home").generic_string();
        ed->setupTestContext_->machineConfigPath = (dir / "export.json").generic_string();
        ed->setupTestContext_->executableDir = (dir / "no-exe").generic_string();
        ed->setupTestContext_->applicationsDir = (dir / "no-apps").generic_string();
        ed->setupTestContext_->run = [](const ProcessOptions&) -> Result<ProcessResult> {
            return make_error("no programs in a test");
        };
        ed->devices_.query_status = [] { return Json{{"running", false}}; };
        ed->devices_.query_attached = [](const CancelFlag*) {
            return Json{{"devices", Json::array()}, {"problems", Json::array()}};
        };
        ed->devices_.query_web = [] { return ServeWebStatus{}; };
        ed->export_.look = [](const std::string&, const ExportSettings&, const std::atomic<bool>&) {
            return ExportCheck{};
        };
    }
    ~EditorRig() {
        ed->devices_.shutdown();
        ed->export_.reset();
        ed->setupJob_.wait();
        ed->shell_.reset();
        if (ed->engine_) ed->engine_->shutdown();
        ed.reset();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }

    // The start screen, as the editor is with no project.
    void no_project() {
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed->engine_.reset();
        ed->projectDir_.clear();
        ed->showProjectDialog_ = true;
    }

    toolui::Ui& ui() { return ed->shell_->ui(); }
    void frame() {
        ed->uiFrame_ += 1;
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        ed->sceneInput_.next(1.0f / 60.0f);
        ed->build_ui(width, height);
    }
    void frames(int count) {
        for (int i = 0; i < count; ++i) frame();
    }
    // Nothing asks for a frame within the next second: neither the editor nor the toolkit.
    std::string busy() {
        const auto [at, owner] = ed->wakes_.next();
        if (at >= 0.0 && at < ed->time_ + 1.0) return std::string("the editor, for ") + owner;
        const toolui::FrameNeed need = ui().next_frame(ui().now() + 1.0 / 60.0, {width, height, 1.0f});
        if (need.build) return "the toolkit, for a build";
        if (need.draw) return "the toolkit, for a picture";
        return {};
    }
};

}  // namespace fa::editor::testing
