// The editor's interface is one, on its own toolkit: the panels are the approved ones, none of its sources draws
// with Dear ImGui, and each panel opens in the editor's own frame, costs nothing once still and closes.
#include <doctest.h>

#include <atomic>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <map>
#include <memory>
#include <random>
#include <set>
#include <string>
#include <string_view>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa_test_paths.h"
#include "shell.h"

using namespace fa;
using namespace fa::editor;
namespace stdfs = std::filesystem;

namespace {

// The approved panels, each with the id the dock keeps it by.
const std::map<std::string, std::string> kApproved = {
    {"Viewport", "viewport"},  {"Hierarchy", "hierarchy"},  {"Inspector", "inspector"},
    {"Files", "project"},      {"Log", "console"},          {"AI", "ai"},
    {"Image", "image"},        {"Vector", "vector"},        {"Sound", "sound"},
    {"Music", "music"},        {"Particles", "particle"},   {"Material Graph", "graph"},
    {"Table", "table"},        {"Dialogue", "dialogue"},    {"Model", "modeler"},
    {"Voxel", "voxel"},        {"Blockout", "level"},       {"Animation", "animation"},
    {"Cutscenes", "timeline"}, {"Performance", "profiler"}, {"Devices", "devices"},
    {"Reports", "reports"},    {"Export", "export"},        {"Settings", "settings"},
    {"Help", "feedback"},
};

// An editor with a project open and no window, running its own frame. Nothing of this computer is looked at: no
// device tool, no toolchain, no program.
struct EditorRig {
    static constexpr int kWidth = 1600, kHeight = 1000;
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
        ed->engine_->shutdown();
        ed.reset();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }

    toolui::Ui& ui() { return ed->shell_->ui(); }
    void frame() {
        ed->uiFrame_ += 1;
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        ed->sceneInput_.next(1.0f / 60.0f);
        ed->build_ui(kWidth, kHeight);
    }
    void frames(int count) {
        for (int i = 0; i < count; ++i) frame();
    }
    // Nothing asks for a frame within the next second: neither the editor nor the toolkit.
    std::string busy() {
        const auto [at, owner] = ed->wakes_.next();
        if (at >= 0.0 && at < ed->time_ + 1.0) return std::string("the editor, for ") + owner;
        const toolui::FrameNeed need = ui().next_frame(ui().now() + 1.0 / 60.0, {kWidth, kHeight, 1.0f});
        if (need.build) return "the toolkit, for a build";
        if (need.draw) return "the toolkit, for a picture";
        return {};
    }
};

}  // namespace

TEST_CASE("editor closing test: the panels are exactly the approved ones") {
    std::set<std::string> approved, registered;
    for (const auto& [name, id] : kApproved) approved.insert(id);
    for (const ShellPanel& panel : shell_panels()) registered.insert(panel.id);
    CHECK(approved.size() == 25);
    CHECK(registered == approved);
}

TEST_CASE("editor closing test: no source of the editor draws with Dear ImGui") {
    // What goes away with the library (M165.8), by name. (The words are split so that this file does not say them.)
    const std::set<std::string> leaving = {"src/imgui_backend.cpp", "tests/scene_overlay_tests.cpp"};
    const std::string_view words[] = {"Im"
                                      "Gui::",
                                      "Im"
                                      "DrawList",
                                      "Im"
                                      "Vec2",
                                      "Im"
                                      "Vec4",
                                      "Im"
                                      "GuiIO",
                                      "Im"
                                      "U32",
                                      "#include \"im"
                                      "gui",
                                      "#include <im"
                                      "gui"};
    const stdfs::path editor = fa::fs::path_from_utf8(FA_REPO_ROOT) / "tools/editor";
    std::set<std::string> found;
    int read = 0;
    for (const char* folder : {"src", "include", "tests"}) {
        for (const auto& entry : stdfs::recursive_directory_iterator(editor / folder)) {
            if (!entry.is_regular_file()) continue;
            std::ifstream in(entry.path(), std::ios::binary);
            const std::string text{std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
            ++read;
            for (std::size_t from = 0; from < text.size();) {
                std::size_t to = text.find('\n', from);
                if (to == std::string::npos) to = text.size();
                std::string_view line(text.data() + from, to - from);
                line = line.substr(0, line.find("//"));  // a comment may tell how it was
                for (const std::string_view word : words)
                    if (line.find(word) != std::string_view::npos)
                        found.insert(fa::fs::path_to_utf8(entry.path().lexically_relative(editor)));
                from = to + 1;
            }
        }
    }
    CHECK(read > 300);
    CHECK(found == leaving);
}

TEST_CASE("editor closing test: every panel opens, costs no frame once still, and closes") {
    EditorRig rig;
    rig.frames(8);
    REQUIRE(rig.ed->shell_);
    for (std::size_t i = 0; i < kShellPanels; ++i) {
        const ShellPanel& panel = shell_panels()[i];
        const std::string id = panel.id;
        CAPTURE(id);
        rig.ed->open_panel(id);
        rig.frames(8);
        CHECK(rig.ed->shell_->layout().contains(id));
        CHECK(rig.ed->shell_->shown(id));
        // Its body has something in it: a panel that draws nothing would be still too.
        const std::string body = "editor/dock/panel/" + id;
        bool drawn = false;
        for (const toolui::Node& n : rig.ui().nodes())
            drawn =
                drawn || (n.shown && n.rect.w > 0 && n.rect.h > 0 && std::string_view(n.id).starts_with(body + "/"));
        CHECK(drawn);
        // Whatever it loads when it opens may take a while; then it is still.
        std::string busy = rig.busy();
        for (int tries = 0; tries < 600 && !busy.empty(); ++tries) {
            rig.frame();
            busy = rig.busy();
        }
        CHECK(busy == "");
        if (i == 0) continue;  // the scene's view does not close
        *rig.ed->panel_flags()[i] = false;
        rig.frames(4);
        CHECK_FALSE(rig.ed->shell_->layout().contains(id));
        CHECK_FALSE(rig.ed->shell_->shown(id));
    }
}
