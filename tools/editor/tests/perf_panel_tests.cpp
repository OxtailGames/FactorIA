// The Performance panel built headless: the ring of frames, holding the graph still, choosing and comparing frames, how
// often it takes the numbers, the network part that a session brings, and what a still one costs.
#include <doctest.h>

#include <array>
#include <filesystem>
#include <memory>
#include <string>
#include <vector>

#include "alloc_count.h"
#include "fa/core/profiler.h"
#include "fa/tooling/live_host.h"
#include "perf_panel.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::ProfFrame;
using fa::ProfSystem;
using fa::editor::PerfHost;
using fa::editor::PerfPanel;
using fa::editor::ProfilerView;
using toolui::InputEvent;
using toolui::UiKey;

namespace {

ProfFrame frame_of(double total, int scripts = 2, double scriptMs = 1.0) {
    ProfFrame f;
    f.totalMs = total;
    f.systemMs[std::size_t(ProfSystem::ScriptsUpdate)] = scriptMs * scripts;
    for (int i = 0; i < scripts; ++i)
        f.classes.push_back({"Class" + std::to_string(i), "scripts/c" + std::to_string(i) + ".js", scriptMs, 1});
    fa::ProfLane lane;
    lane.name = "main";
    lane.jobMs = 0.5;
    lane.jobs = 2;
    lane.samples = {{"cull", 0.3, 1}, {"sort", 0.2, 1}};
    f.lanes = {lane};
    return f;
}

struct Window {
    stdfs::path dir;
    fa::editor::Shell shell;
    PerfPanel panel;
    ProfilerView view;
    PerfHost host;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    std::vector<fa::editor::PerfDevice> devices;
    std::string role = "off";
    std::vector<std::string> asked, selected;
    double time = 1.0, sent = 0.0;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;
    float width = 0.0f;  // of the panel; 0: the window's

    explicit Window(const char* name)
        : dir(stdfs::temp_directory_path() / name),
          shell((stdfs::remove_all(dir), stdfs::create_directories(dir), dir / "layout.json"), dir / "missing.ini",
                {}) {
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        host.view = &view;
        host.devices = [this] { return devices; };
        host.workers = [] { return 3; };
        host.ask = [this](int device, const std::string& command) {
            asked.push_back(std::to_string(device) + " " + command);
            auto call = std::make_shared<fa::DeviceCall>();
            call->started = call->done = call->ok = true;
            call->result = command == "net.info" ? info() : stats();
            return call;
        };
        host.hasEntity = [](const std::string& id) { return id == "boss"; };
        host.selectEntity = [this](const std::string& id) {
            selected.push_back(id);
            host.selectedEntity = id;
        };
        frame();
        frame();
    }
    ~Window() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }

    Json info() {
        if (role == "off") return Json{{"role", "off"}};
        sent += 4096.0;
        Json fields = Json::array({Json{{"field", "Transform.position"}, {"bytes", sent}}});
        Json boss{{"netId", 2}, {"id", "boss"}, {"owner", 0}, {"bytes", sent}, {"fields", fields}};
        Json ghost{{"netId", 3}, {"id", "ghost"}, {"owner", 0}, {"bytes", 10}, {"fields", Json::array()}};
        Json peer{{"id", 1}, {"stateBytes", sent}, {"ackMs", 40}, {"transport", "net"}, {"connection", 7}};
        return Json{
            {"role", role}, {"tick", sent}, {"peers", Json::array({peer})}, {"entities", Json::array({boss, ghost})}};
    }
    Json stats() const {
        if (role == "off") return Json{{"transports", Json::array()}};
        Json peer{{"id", 7},           {"rttMs", 30.0},         {"lossPercent", 1.0},
                  {"bytesSent", sent}, {"bytesReceived", sent}, {"path", "udp"}};
        return Json{{"transports", Json::array({Json{{"name", "net"}, {"peers", Json::array({peer})}}})}};
    }

    void frame() {
        host.now = time;
        shell.sync(flags);
        shell.begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = shell.ui();
        toolui::NodeDesc area;
        area.layout.height = 600.0f;
        if (width > 0.0f) area.layout.width = width;
        area.layout.shrink = 0.0f;
        ui.open("profiler", area);
        panel.declare(ui, host);
        ui.close();
        shell.end(flags);
    }
    void settle() {
        for (int i = 0; i < 6; ++i) frame();
    }
    void frames(int count, double total = 8.0) {
        for (int i = 0; i < count; ++i) view.add_frame(frame_of(total));
    }
    void send(const InputEvent& event) {
        (void)shell.ui().feed(event);
        settle();
    }
    void press(UiKey key, std::uint8_t modifiers = 0) {
        send(InputEvent::key_down(key, modifiers, time));
        send(InputEvent::key_up(key, modifiers));
    }
    void click_at(float x, float y) {
        time += 1.0;
        send(InputEvent::move(x, y, time));
        send(InputEvent::down(x, y, time, toolui::PointerButton::Primary));
        send(InputEvent::up(x, y, time, toolui::PointerButton::Primary));
    }
    const toolui::Node* node(const std::string& name) {
        for (const auto& [at, id] : panel.nodes())
            if (at == name) return shell.ui().find(id);
        return nullptr;
    }
    void click(const std::string& name) {
        const toolui::Node* n = node(name);
        REQUIRE_MESSAGE(n, name);
        const std::string id(n->id);
        shell.reveal(id);
        settle();
        n = shell.ui().find(id);
        REQUIRE(n);
        click_at(n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f);
    }
    std::string all_text() const {
        std::string out;
        for (const toolui::Node& n : const_cast<fa::editor::Shell&>(shell).ui().nodes())
            out.append(n.name).append("\n");
        return out;
    }
    bool says(const std::string& text) const {
        for (const toolui::Node& n : const_cast<fa::editor::Shell&>(shell).ui().nodes())
            if (std::string_view(n.name).find(text) != std::string_view::npos) return true;
        return false;
    }
};

}  // namespace

TEST_CASE("performance history: a ring of a fixed size, the slowest frame, and what a range averages") {
    ProfilerView v;
    for (int i = 0; i < int(fa::editor::kPerfHistory) + 25; ++i) v.add_frame(frame_of(i == 620 ? 40.0 : 4.0));
    CHECK(v.history.size() == fa::editor::kPerfHistory);
    CHECK(v.history.at(0).number == 26);
    CHECK(v.history.at(v.history.size() - 1).number == fa::editor::kPerfHistory + 25);
    CHECK(v.history.at(v.history.worst()).number == 621);

    const fa::editor::PerfCut cut =
        fa::editor::perf_cut(v.history, v.scripts, v.history.worst() - 1, v.history.worst());
    CHECK(cut.frames == 2);
    CHECK(cut.first == 620);
    CHECK(cut.last == 621);
    CHECK(cut.totalMs == doctest::Approx(22.0));
    CHECK(cut.worstMs == doctest::Approx(40.0));
    CHECK(cut.systemMs[std::size_t(ProfSystem::ScriptsUpdate)] == doctest::Approx(2.0));
    REQUIRE(cut.scripts.size() == 2);
    CHECK(cut.scripts[0].ms == doctest::Approx(1.0));
}

TEST_CASE("performance history: a frame like the ones before it asks the heap for nothing") {
    if (!fa::editor::testing::kCountsAllocations) return;
    ProfilerView v;
    const ProfFrame f = frame_of(8.0, 6);
    for (int i = 0; i < 20; ++i) v.add_frame(f);
    const std::size_t before = fa::editor::testing::allocations();
    for (int i = 0; i < 2000; ++i) v.add_frame(f);
    CHECK(fa::editor::testing::allocations() == before);
}

TEST_CASE("the Performance panel: with no frame it says what to do; no network part without a session") {
    Window window("fa_perf_panel_empty");
    window.panel.tick(window.host);
    window.settle();
    CHECK(window.node("perf:empty"));
    CHECK_FALSE(window.node("perf:graph"));
    CHECK(window.node("perf:tab:systems"));
    CHECK(window.node("perf:tab:threads"));
    CHECK(window.node("perf:tab:post"));
    CHECK_FALSE(window.node("perf:tab:network"));
    CHECK_FALSE(window.panel.network_offered());
    CHECK(window.says("No script ran yet."));
}

TEST_CASE("the Performance panel: still, it asks for no frame and nothing wakes it") {
    Window window("fa_perf_panel_still");
    window.frames(60);
    window.time += 1.0;
    window.settle();
    CHECK(window.panel.tick(window.host) < 0.0);
    window.settle();
    toolui::Ui& ui = window.shell.ui();
    const toolui::FrameNeed need = ui.next_frame(ui.now() + 100.0, {int(Window::kWidth), int(Window::kHeight), 1.0f});
    CHECK_FALSE(need.build);
    CHECK_FALSE(need.draw);
    CHECK(need.wakeIn < 0.0);
}

TEST_CASE("the Performance panel: while the game runs the numbers are taken ten times a second at most") {
    Window window("fa_perf_panel_rate");
    window.host.playing = true;
    window.frames(5);
    window.settle();
    CHECK(window.panel.shown().size() == 5);
    window.frames(1);
    window.time += 0.05;
    window.settle();
    CHECK(window.panel.shown().size() == 5);
    window.time += 0.06;
    window.settle();
    CHECK(window.panel.shown().size() == 6);
    // Stopped, what the run left is taken at once.
    window.host.playing = false;
    window.frames(2);
    window.settle();
    CHECK(window.panel.shown().size() == 8);
}

TEST_CASE("the Performance panel: every figure follows the same clock as the graph, and stands still while held") {
    Window window("fa_perf_panel_figures");
    window.host.playing = true;
    window.frames(5);
    window.settle();
    const std::string first = window.all_text();
    window.frames(20, 45.0);
    window.time += 0.05;
    window.settle();
    CHECK(window.all_text() == first);
    window.time += 0.06;
    window.settle();
    CHECK(window.all_text() != first);

    window.click("perf:freeze");
    const std::string held = window.all_text();
    CHECK(held != first);
    window.frames(20, 3.0);
    window.time += 1.0;
    window.settle();
    CHECK(window.all_text() == held);
    window.click("perf:freeze");
    window.time += 1.0;
    window.settle();
    CHECK(window.all_text() != held);
}

TEST_CASE("the Performance panel: a spike is held, looked at and compared") {
    Window window("fa_perf_panel_spike");
    window.host.playing = true;
    window.frames(40);
    window.view.add_frame(frame_of(50.0, 3, 9.0));
    window.frames(40);
    window.time += 1.0;
    window.settle();
    window.click("perf:worst");
    CHECK(window.panel.frozen());
    REQUIRE(window.panel.cut().frames == 1);
    CHECK(window.panel.cut().first == 41);
    CHECK(window.panel.cut().totalMs == doctest::Approx(50.0));
    CHECK(window.node("perf:compare"));
    CHECK(window.says("Frame 41: 50.00 ms"));
    CHECK(window.says("Class2"));

    // Held still, the frames that go on arriving do not move what is shown.
    window.frames(30);
    window.time += 1.0;
    window.settle();
    CHECK(window.panel.shown().size() == 81);

    CHECK_FALSE(window.node("perf:unpin"));
    window.click("perf:pin");
    CHECK(window.panel.pinned().frames == 1);
    CHECK(window.node("perf:unpin"));
    window.panel.choose(0, 9);
    window.settle();
    CHECK(window.panel.cut().frames == 10);
    CHECK(window.says("Beside it, kept: frames 41 to 41"));
    window.click("perf:unpin");
    CHECK(window.panel.pinned().frames == 0);
    CHECK(window.says("Beside it: the average of the graph"));

    window.click("perf:freeze");
    CHECK_FALSE(window.panel.frozen());
    CHECK(window.panel.cut().frames == 0);
    window.time += 1.0;
    window.settle();
    CHECK(window.panel.shown().size() == 111);
}

TEST_CASE("the Performance panel: a click in the graph chooses a frame, and the keyboard goes on from it") {
    Window window("fa_perf_panel_graph");
    window.frames(100);
    window.time += 1.0;
    window.settle();
    const toolui::Node* graph = window.node("perf:graph");
    REQUIRE(graph);
    window.click_at(graph->rect.x + graph->rect.w * 0.5f, graph->rect.y + graph->rect.h * 0.5f);
    CHECK(window.panel.frozen());
    REQUIRE(window.panel.cut().frames == 1);
    const std::uint64_t at = window.panel.cut().first;
    CHECK(at > 1);
    CHECK(at < 100);
    window.press(UiKey::Right);
    window.press(UiKey::Right, toolui::mods::kShift);
    CHECK(window.panel.cut().frames >= 1);
    CHECK(window.panel.cut().last > at);
}

TEST_CASE("the Performance panel: the pointer resting on the graph holds it under the pointer") {
    Window window("fa_perf_panel_hover");
    window.host.playing = true;
    window.frames(20);
    window.time += 1.0;
    window.settle();
    const toolui::Node* graph = window.node("perf:graph");
    REQUIRE(graph);
    const float x = graph->rect.x + graph->rect.w * 0.5f, y = graph->rect.y + graph->rect.h * 0.5f;
    window.send(InputEvent::move(x, y, window.time));
    window.frames(5);
    window.time += 1.0;
    window.settle();
    CHECK(window.panel.shown().size() == 20);
    window.send(InputEvent::move(Window::kWidth - 2.0f, Window::kHeight - 2.0f, window.time));
    window.time += 1.0;
    window.settle();
    CHECK(window.panel.shown().size() == 25);
}

TEST_CASE("the Performance panel: a hundred times the scripts is no more of a tree") {
    auto nodes = [](const char* name, int scripts) {
        Window window(name);
        for (int i = 0; i < 3; ++i) window.view.add_frame(frame_of(8.0, scripts, 0.01));
        window.time += 1.0;
        window.settle();
        return window.shell.ui().nodes().size();
    };
    CHECK(nodes("fa_perf_panel_few", 40) == nodes("fa_perf_panel_many", 4000));
}

TEST_CASE("the Performance panel: the tabs, in a column of 300 pixels too") {
    Window window("fa_perf_panel_tabs");
    window.width = 300.0f;
    window.view.post = {{"bloom", 0.25, 0.5}, {"post", 0.1, -1.0}};
    window.view.postCpuMs = 0.35;
    window.view.postGpuReason = "no timer";
    window.view.framesOverScriptBudget = 2;
    window.frames(10);
    window.time += 1.0;
    window.settle();
    CHECK(window.node("perf:systems"));
    CHECK(window.node("perf:scripts"));
    CHECK(window.node("perf:overBudget"));
    window.click("perf:tab:threads");
    CHECK(window.panel.tab() == "threads");
    CHECK(window.node("perf:threads"));
    CHECK(window.says("3 worker threads"));
    window.click("perf:tab:post");
    CHECK(window.node("perf:passes"));
    CHECK(window.says("GPU unavailable (no timer)"));
    window.view.post.clear();
    window.settle();
    CHECK(window.node("perf:postNone"));
}

TEST_CASE("the Performance panel: a session brings the network part; a row selects its entity") {
    Window window("fa_perf_panel_net");
    window.role = "server";
    window.host.playing = true;
    window.frames(10);
    for (int i = 0; i < 4; ++i) {
        CHECK(window.panel.tick(window.host) >= 0.0);
        window.time += 0.6;
    }
    window.settle();
    CHECK(window.panel.network_offered());
    // With another tab open only net.info is asked: whether there is a session to offer the Network tab for.
    const auto times = [&window](const char* command) {
        return std::count(window.asked.begin(), window.asked.end(), std::string(command));
    };
    CHECK(times("-1 net.info") > 0);
    CHECK(times("-1 net.stats") == 0);
    window.click("perf:tab:network");
    CHECK(window.panel.tab() == "network");
    window.panel.tick(window.host);  // net.stats at once, not at the next half second
    CHECK(times("-1 net.stats") == 1);
    for (int i = 0; i < 4; ++i) {
        window.time += 0.6;
        window.panel.tick(window.host);
    }
    window.settle();
    CHECK(window.node("perf:totals"));
    CHECK(window.node("perf:peers"));
    CHECK(window.node("perf:fields"));
    CHECK_FALSE(window.node("perf:source"));
    REQUIRE(window.node("perf:traffic"));
    const toolui::Node* boss = nullptr;
    for (const toolui::Node& n : window.shell.ui().nodes())
        if (n.role == toolui::Role::Row && std::string_view(n.name).find("boss") != std::string_view::npos) boss = &n;
    REQUIRE(boss);
    window.click_at(boss->rect.x + 20.0f, boss->rect.y + boss->rect.h * 0.5f);
    REQUIRE_FALSE(window.selected.empty());
    CHECK(window.selected.back() == "boss");
    window.click("perf:fields");
    CHECK(window.says("Transform.position"));

    // A device linked while the panel is open can be measured; when it goes, this game is measured again.
    window.devices = {{4, "Phone"}};
    window.panel.tick(window.host);
    window.settle();
    CHECK(window.node("perf:source"));
}

TEST_CASE("the Performance panel: another project forgets the frames, the choice and the session") {
    Window window("fa_perf_panel_forget");
    window.role = "client";
    window.frames(10);
    window.panel.tick(window.host);
    window.time += 1.0;
    window.settle();
    window.panel.freeze_worst();
    window.panel.pin();
    window.panel.forget_project();
    CHECK_FALSE(window.panel.frozen());
    CHECK(window.panel.cut().frames == 0);
    CHECK(window.panel.pinned().frames == 0);
    CHECK(window.panel.shown().size() == 0);
    CHECK(window.panel.network().role().empty());
}
