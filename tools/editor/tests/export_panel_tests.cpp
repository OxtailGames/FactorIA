// The Export panel inside a real Editor with no window: what each platform's part offers, that a problem leads to its
// field of the Settings window with the panel still open, that a still panel costs nothing and that the start screen has
// it too.
#include <doctest.h>

#include <atomic>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <string>
#include <string_view>
#include <thread>

#include "editor_internal.h"
#include "imgui.h"
#include "settings_dock.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::Vec2;
using toolui::InputEvent;

namespace fa::editor {
namespace {

// Android cannot run for a reason a setting fixes, Linux cannot for one no setting does, the rest are ready.
ExportCheck fake_look(const std::string&, const ExportSettings&, const std::atomic<bool>&) {
    ExportCheck check;
    check.rows.resize(export_targets().size());
    for (std::size_t i = 0; i < check.rows.size(); ++i) {
        ExportStatus& row = check.rows[i];
        const std::string platform = export_targets()[i].platform;
        row.ready = true;
        row.plan.outputDir = "out/" + platform;
        if (platform == "android") {
            row.ready = false;
            row.error = "export: factoria.json#/export/android/signing/alias: a release build needs the key's alias";
        } else if (platform == "linux") {
            row.ready = false;
            row.error = "export: no player for linux";
        }
    }
    check.saved.windows.format = "folder";
    check.saved.android.format = "apk";
    return check;
}

struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    ImGuiContext* imgui = nullptr;
    double clock = 10.0;
    int width = 1500;
    static constexpr int kHeight = 2400;  // tall: every platform is in sight
    std::atomic<int> looks{0};

    explicit Rig(bool project = true) {
        dir = stdfs::temp_directory_path() / ("fa_export_panel_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"Ex","id":"com.example.ex",)"
            << R"("mainScene":"scenes/main.scene.json"})";
        std::ofstream(dir / "scenes" / "main.scene.json", std::ios::binary)
            << R"({"format":"factoria.scene/1","entities":[]})";

        ed = std::make_unique<Editor>(EditorOptions{});
        if (project) {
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
        }
        ed->export_.look = [this](const std::string& d, const ExportSettings& s, const std::atomic<bool>& cancel) {
            ++looks;
            return fake_look(d, s, cancel);
        };
        imgui = ImGui::CreateContext();
        ed->shell_ = std::make_unique<Shell>(dir / ".factoria" / "layout.json", dir / ".factoria" / "imgui.ini",
                                             [](std::size_t) {});
        ed->shell_->set_panel_body("export", [this] { ed->declare_export_panel(); });
        ed->showExport_ = true;
        ed->open_panel("export");
        settle();
        ed->shell_->layout().maximize("export");
        settle();
    }
    ~Rig() {
        ed->export_.reset();
        ed->shell_.reset();
        if (ed->engine_) ed->engine_->shutdown();
        ed.reset();
        ImGui::DestroyContext(imgui);
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }

    toolui::Ui& ui() { return ed->shell_->ui(); }

    void frame() {
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        auto flags = ed->panel_flags();
        ed->shell_->sync(flags);
        ed->update_export_panel();
        ed->shell_->begin(width, kHeight, 1.0f, 0.0f);
        ed->shell_->declare_dock();
        ed->shell_->end(flags);
        if (ed->pendingFocus_) {  // as the editor's frame does: once the panel is in the layout
            ed->shell_->show_window(ed->pendingFocus_);
            ed->pendingFocus_ = nullptr;
        }
    }
    // Frames until the look that runs beside them has been taken and shown.
    void settle() {
        for (int i = 0; i < 8; ++i) frame();
        for (int i = 0; i < 2000 && ed->export_.checking(); ++i) {
            std::this_thread::sleep_for(std::chrono::milliseconds(5));
            frame();
        }
        for (int i = 0; i < 8; ++i) frame();
    }
    bool still() {
        const toolui::FrameNeed need = ui().next_frame(ui().now() + 100.0, {width, kHeight, 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }
    // No node of the panel reaches past the sides of the window.
    void check_fits() {
        int seen = 0;
        for (const toolui::Node& n : ui().nodes()) {
            if (std::string_view(n.id).find("/panel/export/") == std::string_view::npos) continue;
            if (!n.shown || n.rect.w <= 0.0f) continue;
            ++seen;
            INFO(std::string(n.id));
            CHECK(n.rect.x >= -0.5f);
            CHECK(n.rect.x + n.rect.w <= float(width) + 0.5f);
        }
        CHECK(seen > 10);
    }
    const toolui::Node* node(const std::string& name) {
        for (const auto& [at, id] : ed->exportPanel_.nodes())
            if (at == name) return ui().find(id);
        return nullptr;
    }
    void send(const InputEvent& event) {
        (void)ui().feed(event);
        frame();
        frame();
    }
    void click(const std::string& name) {
        INFO(name);
        const toolui::Node* n = node(name);
        REQUIRE(n);
        const Vec2 at{n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f};
        clock += 2.0;
        send(InputEvent::move(at.x, at.y, clock));
        send(InputEvent::down(at.x, at.y, clock));
        send(InputEvent::up(at.x, at.y, clock + 0.05));
        settle();
    }
};

}  // namespace

TEST_CASE("the Export panel: a button per platform, and a problem that leads to its setting") {
    Rig r;
    REQUIRE(r.ed->export_.found.rows.size() == export_targets().size());
    for (const ExportTarget& t : export_targets()) {
        INFO(t.platform);
        CHECK(r.node(std::string("exp:") + t.platform));
    }
    CHECK(r.node("exp:settings"));
    CHECK(r.node("exp:release"));
    CHECK(r.node("exp:android-format"));
    CHECK(r.node("exp:windows-format"));
    CHECK_FALSE(r.node("exp:cancel"));  // nothing runs

    std::string problem;
    for (const auto& [name, id] : r.ed->exportPanel_.nodes()) {
        CHECK_FALSE(name.starts_with("exp:problem:linux:"));  // no setting fixes a missing player
        if (name.starts_with("exp:problem:android:")) problem = name;
    }
    REQUIRE_FALSE(problem.empty());
    r.click(problem);
    CHECK(r.ed->showSettings_);
    CHECK(r.ed->showExport_);  // the Settings window does not close it
}

TEST_CASE("the Export panel: a running export shows its progress and Cancel stops it") {
    Rig r;
    // Stands in for the export: one line of output, then it waits for Cancel (ten seconds at most, so a failure ends).
    r.ed->export_.job.run = [](const ExportOptions& options) {
        options.progress("Packing the assets");
        for (int i = 0; i < 5000 && !options.cancel->load(); ++i)
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
        ExportOutcome out;
        out.platform = options.platform;
        out.cancelled = options.cancel->load();
        out.error = "export: cancelled";
        return out;
    };
    r.click("exp:web");
    REQUIRE(r.ed->export_.job.running());
    for (int i = 0; i < 2000 && r.ed->export_.job.progress_line().empty(); ++i)
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
    r.ui().invalidate();
    r.frame();
    r.frame();
    CHECK(r.node("exp:cancel"));
    bool shown = false;
    for (const toolui::Node& n : r.ui().nodes()) shown = shown || std::string_view(n.name) == "Packing the assets";
    CHECK(shown);
    r.click("exp:cancel");
    for (int i = 0; i < 2000 && r.ed->export_.job.running(); ++i)
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
    REQUIRE_FALSE(r.ed->export_.job.running());
    r.ed->poll_export();  // as the editor's frame does, with the panel open or not
    r.settle();
    CHECK_FALSE(r.node("exp:cancel"));
    REQUIRE(r.ed->export_.last);
    CHECK(r.ed->export_.last->cancelled);
}

TEST_CASE("the Export panel: after a press that takes no keyboard, Tab goes on inside the panel") {
    Rig r;
    const toolui::Node* first = r.node("exp:settings");
    REQUIRE(first);
    // An empty spot under everything the panel shows.
    const Vec2 at{float(r.width) * 0.5f, float(Rig::kHeight) - 20.0f};
    r.clock += 2.0;
    r.send(InputEvent::move(at.x, at.y, r.clock));
    r.send(InputEvent::down(at.x, at.y, r.clock));
    r.send(InputEvent::up(at.x, at.y, r.clock + 0.05));
    REQUIRE(r.ui().focus().empty());
    r.send(InputEvent::key_down(toolui::UiKey::Tab));
    CHECK(r.ui().focus().find("/panel/export/") != std::string::npos);
}

TEST_CASE("the Export panel: nothing to show costs no frame and no look") {
    Rig r;
    REQUIRE_FALSE(r.ed->export_.checking());
    CHECK(r.still());
    const int looks = r.looks.load();
    CHECK(looks >= 1);
    // A save asks for another look; one that finds the same wakes nobody.
    r.ed->export_.invalidate();
    r.frame();
    r.ui().invalidate();
    r.settle();
    CHECK(r.looks.load() > looks);
    CHECK(r.still());
}

TEST_CASE("Export: a look that began before a change does not answer for it") {
    ExportModel model;
    struct Shared {
        std::atomic<bool> go{false};
        std::atomic<int> looks{0};
    };
    const auto shared = std::make_shared<Shared>();  // the dropped look's thread may outlive the test
    model.look = [shared](const std::string& dir, const ExportSettings& settings, const std::atomic<bool>& cancel) {
        const int turn = shared->looks.fetch_add(1);
        while (turn == 0 && !shared->go.load()) std::this_thread::sleep_for(std::chrono::milliseconds(1));
        ExportCheck check = fake_look(dir, settings, cancel);
        check.savedError = turn == 0 ? "before" : "after";
        return check;
    };
    model.refresh("project", 1.0);
    for (int i = 0; i < 5000 && shared->looks.load() == 0; ++i)
        std::this_thread::sleep_for(std::chrono::milliseconds(1));
    REQUIRE(shared->looks.load() == 1);
    model.invalidate();  // a save, while the first look still runs
    CHECK_FALSE(model.checking());
    model.refresh("project", 1.1);
    for (int i = 0; i < 5000 && !model.poll(); ++i) std::this_thread::sleep_for(std::chrono::milliseconds(1));
    CHECK(model.found.savedError == "after");
    shared->go = true;
    std::this_thread::sleep_for(std::chrono::milliseconds(20));
    CHECK_FALSE(model.poll());
    CHECK(model.found.savedError == "after");
}

TEST_CASE("the Export panel: on the start screen it says there is no project and looks at nothing") {
    Rig r(false);
    CHECK(r.looks.load() == 0);
    CHECK_FALSE(r.node("exp:settings"));
    CHECK(r.still());
}

TEST_CASE("the Export panel: what a problem names, and the time an export took") {
    CHECK(export_problem_row("export: bad. factoria.json#/export/android/signing/alias: it is empty") ==
          export_problem_row("set export.android.signing.alias"));
    CHECK_FALSE(export_problem_row("factoria.json#/export/android/signing/alias: empty").empty());
    CHECK(export_problem_row("export: no player for linux").empty());
    CHECK(export_time_text(0.85) == "850 ms");
    CHECK(export_time_text(12.34) == "12.3 s");
    CHECK(export_time_text(245.0) == "4m 05s");
}

TEST_CASE("the Export panel: it fits a window 300 px wide") {
    Rig r;
    r.width = 300;
    r.settle();
    r.check_fits();
}

}  // namespace fa::editor
