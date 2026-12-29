// The Devices panel inside a real Editor with no window: a row per device, a device that goes away leaves no button, the
// code and address of "Play on phone" stay out of what agents read, a still panel costs nothing and the start screen has
// it too. No tool of a device and no web server runs: the model's hooks are put in here.
#include <doctest.h>

#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <mutex>
#include <random>
#include <string>
#include <string_view>
#include <thread>

#include "editor_internal.h"
#include "fa/editor/agent_ui.h"
#include "imgui.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::Vec2;
using toolui::InputEvent;

namespace fa::editor {
namespace {

constexpr const char* kCode = "ACCESSCODE1234";  // stands for the access code in the server's address

// What the model's threads are answered; the test changes it while they run.
struct Machine {
    std::mutex mutex;
    Json attached = Json::array({{{"id", "emulator-5554"},
                                  {"name", "Pixel"},
                                  {"platform", "android"},
                                  {"kind", "emulator"},
                                  {"state", "ready"}}});
    ServeWebStatus web;
};

struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    std::shared_ptr<Machine> machine = std::make_shared<Machine>();
    ImGuiContext* imgui = nullptr;
    double clock = 10.0;
    int width = 1500;
    static constexpr int kHeight = 2400;  // tall: every part is in sight

    explicit Rig(bool project = true) {
        dir = stdfs::temp_directory_path() / ("fa_devices_panel_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"Dev","id":"com.example.dev",)"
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
        ed->devices_.query_status = [] { return Json{{"running", false}}; };
        ed->devices_.query_attached = [m = machine](const CancelFlag*) {
            const std::lock_guard<std::mutex> lock(m->mutex);
            return Json{{"devices", m->attached}, {"problems", Json::array()}};
        };
        ed->devices_.query_web = [m = machine] {
            const std::lock_guard<std::mutex> lock(m->mutex);
            return m->web;
        };
        ed->devices_.run_deploy = [](const DeployOptions&) -> Result<Json> {
            return make_error("deploy: the test's failure", "the test's hint");
        };
        imgui = ImGui::CreateContext();
        ed->shell_ = std::make_unique<Shell>(dir / ".factoria" / "layout.json", dir / ".factoria" / "imgui.ini",
                                             [](std::size_t) {});
        ed->shell_->set_panel_body("devices", [this] { ed->declare_devices_panel(); });
        ed->showDevices_ = true;
        ed->open_panel("devices");
        for (int i = 0; i < 8; ++i) frame();
        ed->shell_->layout().maximize("devices");
        for (int i = 0; i < 8; ++i) frame();
    }
    ~Rig() {
        ed->devices_.shutdown();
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
        ed->poll_devices();
        ed->poll_phone();
        ed->update_devices_panel();
        ed->shell_->begin(width, kHeight, 1.0f, 0.0f);
        ed->shell_->declare_dock();
        ed->shell_->end(flags);
        if (ed->pendingFocus_) {  // as the editor's frame does: once the panel is in the layout
            ed->shell_->show_window(ed->pendingFocus_);
            ed->pendingFocus_ = nullptr;
        }
    }
    // Frames until `done`, as long as the model's threads take (the devices are listed every 3 s).
    template <class Done>
    bool wait(Done&& done) {
        for (int i = 0; i < 4000 && !done(); ++i) {
            std::this_thread::sleep_for(std::chrono::milliseconds(5));
            frame();
        }
        for (int i = 0; i < 4; ++i) frame();
        return done();
    }
    bool still() {
        const toolui::FrameNeed need = ui().next_frame(ui().now() + 100.0, {width, kHeight, 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }
    // No node of the panel reaches past the sides of the window.
    void check_fits() {
        int seen = 0;
        for (const toolui::Node& n : ui().nodes()) {
            if (std::string_view(n.id).find("/panel/devices/") == std::string_view::npos) continue;
            if (!n.shown || n.rect.w <= 0.0f) continue;
            ++seen;
            INFO(std::string(n.id));
            CHECK(n.rect.x >= -0.5f);
            CHECK(n.rect.x + n.rect.w <= float(width) + 0.5f);
        }
        CHECK(seen > 10);
    }
    const toolui::Node* node(const std::string& name) {
        for (const auto& [at, id] : ed->devicesPanel_.nodes())
            if (at == name) return ui().find(id);
        return nullptr;
    }
    void click(const std::string& name) {
        INFO(name);
        const toolui::Node* n = node(name);
        REQUIRE(n);
        const Vec2 at{n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f};
        clock += 2.0;
        for (const InputEvent& event : {InputEvent::move(at.x, at.y, clock), InputEvent::down(at.x, at.y, clock),
                                        InputEvent::up(at.x, at.y, clock + 0.05)}) {
            (void)ui().feed(event);
            frame();
            frame();
        }
    }
};

// Whether only a person may press the widget the panel records under `name`.
bool persons(const std::string& name) {
    return agent_node_access("editor/dock/panel/devices/area/x", name, true, false).person;
}

}  // namespace

TEST_CASE("the Devices panel: what installs on a device or starts a server is the person's") {
    for (const char* name : {"dev:start", "dev:lan", "dev:run:emulator-5554", "dev:shot:1", "dev:desktop-command",
                             "dev:error:1:0", "dev:phone:start", "dev:phone:open"}) {
        INFO(std::string(name));
        CHECK(persons(name));
    }
    // Calling something off is anybody's (dev:cancel), and so is what only stops or opens a page of the editor.
    for (const char* name :
         {"dev:cancel", "dev:phone:stop", "dev:phone:save-scene", "dev:phone:setup", "dev:phone:address"}) {
        INFO(std::string(name));
        CHECK_FALSE(persons(name));
    }
}

TEST_CASE("the Devices panel: a row per attached device, and one that goes away leaves no button") {
    Rig r;
    REQUIRE(r.wait([&] { return r.node("dev:run:emulator-5554") != nullptr; }));
    CHECK(r.node("dev:start"));
    CHECK(r.node("dev:lan"));
    CHECK(r.node("dev:log"));
    CHECK(r.node("dev:phone:start"));
    CHECK(r.node("dev:phone:help"));
    CHECK_FALSE(r.node("dev:cancel"));  // nothing runs
    // Nothing runs and nothing changed: no frame, whatever the model's threads go on reading.
    CHECK(r.still());

    r.click("dev:run:emulator-5554");
    REQUIRE(r.wait([&] { return r.ed->devicesLast_.has_value(); }));
    CHECK(r.ed->devicesLast_->hint == "the test's hint");
    CHECK(r.node("dev:copy-error"));

    {
        const std::lock_guard<std::mutex> lock(r.machine->mutex);
        r.machine->attached = Json::array();
    }
    CHECK(r.wait([&] { return r.node("dev:run:emulator-5554") == nullptr; }));
}

TEST_CASE("the Devices panel: the code and the address of Play on phone are kept from agents") {
    Rig r;
    {
        const std::lock_guard<std::mutex> lock(r.machine->mutex);
        r.machine->web.running = r.machine->web.lan = true;
        r.machine->web.state = "ready";
        r.machine->web.localUrl = std::string("http://127.0.0.1:8787/") + kCode;
        r.machine->web.lanUrls = {std::string("http://192.168.1.5:8787/") + kCode,
                                  std::string("http://10.0.0.5:8787/") + kCode};
    }
    REQUIRE(r.wait([&] { return r.node("dev:phone:qr") != nullptr; }));
    REQUIRE(r.ed->devicesPanel_.qr());
    CHECK(r.ed->devicesPanel_.qr_url().find(kCode) != std::string::npos);
    CHECK(r.node("dev:phone:stop"));
    CHECK(r.node("dev:phone:copy"));
    CHECK_FALSE(r.node("dev:phone:start"));
    for (const char* name : {"dev:phone:qr", "dev:phone:url"}) {
        INFO(name);
        const toolui::Node* n = r.node(name);
        REQUIRE(n);
        CHECK(n->secret);
        CHECK(n->name.find(kCode) == std::string::npos);
    }
    // The list of addresses shows where, never the code that is in them.
    const toolui::Node* list = r.node("dev:phone:address");
    REQUIRE(list);
    CHECK(list->value.dump().find(kCode) == std::string::npos);
}

TEST_CASE("the Devices panel: on the start screen it says there is no project and asks no device") {
    Rig r(false);
    CHECK_FALSE(r.node("dev:start"));
    CHECK_FALSE(r.node("dev:phone:start"));
    CHECK_FALSE(r.ed->devices_.attached().contains("devices"));
    CHECK(r.still());
}

TEST_CASE("the Devices panel: it fits a window 300 px wide, with the game served to the phone") {
    Rig r;
    {
        const std::lock_guard<std::mutex> lock(r.machine->mutex);
        r.machine->web.running = r.machine->web.lan = true;
        r.machine->web.state = "ready";
        r.machine->web.lanUrls = {std::string("http://192.168.100.100:8787/t/0123456789abcdef0123456789abcdef/") +
                                  kCode};
    }
    r.width = 300;
    REQUIRE(r.wait([&] { return r.node("dev:phone:qr") != nullptr && r.node("dev:run:emulator-5554") != nullptr; }));
    r.check_fits();
}

}  // namespace fa::editor
