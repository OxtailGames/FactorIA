// The Console's Audio and Validation views built headless: what a still one costs, what they list and filter, and where
// an issue of the report takes one.
#include <doctest.h>

#include <array>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#include "fa/editor/agent_ui.h"
#include "log_views.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::editor::AudioHost;
using fa::editor::AudioLogState;
using fa::editor::AudioPlay;
using fa::editor::AudioView;
using fa::editor::ConsoleView;
using fa::editor::ValidationHost;
using fa::editor::ValidationView;
using toolui::InputEvent;

namespace {

struct Window {
    stdfs::path dir;
    fa::editor::Shell shell;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    ConsoleView view = ConsoleView::Audio;
    AudioView audio;
    AudioLogState plays;
    AudioHost audioHost;
    ValidationView report;
    ValidationHost reportHost;
    int polls = 0, runs = 0, cancels = 0;
    std::vector<std::string> opened, selected;
    std::string tabs;
    double time = 0.0;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;

    explicit Window(const char* name)
        : dir(stdfs::temp_directory_path() / name),
          shell((stdfs::remove_all(dir), stdfs::create_directories(dir), dir / "layout.json"), dir / "missing.ini",
                {}) {
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        audioHost.poll = [this] { ++polls; };
        reportHost.run = [this] { ++runs; };
        reportHost.cancel = [this] { ++cancels; };
        reportHost.root = dir;
        reportHost.canOpen = [](const stdfs::path&) { return true; };
        reportHost.open = [this](const stdfs::path& file) { opened.push_back(file.filename().string()); };
        reportHost.hasEntity = [](const std::string& entity) { return entity == "Player"; };
        reportHost.selectEntity = [this](const std::string& entity) { selected.push_back(entity); };
        frame();
        frame();
    }
    ~Window() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }

    void frame() {
        shell.sync(flags);
        shell.begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = shell.ui();
        toolui::NodeDesc area;
        area.layout.height = 500.0f;
        area.layout.shrink = 0.0f;
        ui.open("console", area);
        tabs = ui.child_id("views");
        view = fa::editor::console_tabs(ui, view);
        if (view == ConsoleView::Audio) audio.declare(ui, plays, audioHost);
        if (view == ConsoleView::Validation) report.declare(ui, reportHost);
        ui.close();
        shell.end(flags);
    }
    void settle() {
        for (int i = 0; i < 6; ++i) frame();
    }
    void send(const InputEvent& event) {
        (void)shell.ui().feed(event);
        settle();
    }
    void click(const toolui::Node& node, int times = 1) {
        time += 1.0;
        const float x = node.rect.x + node.rect.w * 0.5f, y = node.rect.y + node.rect.h * 0.5f;
        send(InputEvent::move(x, y, time));
        for (int i = 0; i < times; ++i) {
            send(InputEvent::down(x, y, time + 0.05 * i, toolui::PointerButton::Primary));
            send(InputEvent::up(x, y, time + 0.05 * i, toolui::PointerButton::Primary));
        }
    }
    const toolui::Node* node(const std::string& name) {
        const auto& nodes = view == ConsoleView::Audio ? audio.nodes() : report.nodes();
        for (const auto& [at, id] : nodes)
            if (at == name) return shell.ui().find(id);
        return nullptr;
    }
    const toolui::Node* row(const std::string& name) {
        const auto found = shell.ui().find(toolui::Role::ListItem, name);
        return found.empty() ? nullptr : found.front();
    }
    void click_on(const std::string& name) {
        const toolui::Node* found = node(name);
        REQUIRE_MESSAGE(found, name);
        click(*found);
    }
    void add(const std::string& path, bool ok = true, bool music = false) {
        AudioPlay p;
        p.seq = plays.plays.empty() ? 1 : plays.plays.back().seq + 1;
        p.path = path;
        p.bus = "sfx";
        p.ok = ok;
        p.music = music;
        plays.plays.push_back(p);
    }
    bool still() {
        toolui::Ui& ui = shell.ui();
        const toolui::FrameNeed need = ui.next_frame(ui.now() + 100.0, {int(kWidth), int(kHeight), 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }
};

}  // namespace

TEST_CASE("the Audio view: still it asks for no frame, with a game it looks ten times a second") {
    Window window("fa_audio_view_still");
    window.add("assets/blip.wav");
    window.settle();
    CHECK(window.row("assets/blip.wav"));
    // A build within a tenth of a second of the last look asks for one more, to take what came since.
    toolui::Ui& shown = window.shell.ui();
    (void)shown.next_frame(shown.now() + 1.0, {int(Window::kWidth), int(Window::kHeight), 1.0f});
    window.frame();
    CHECK(window.still());
    window.audioHost.live = true;
    for (int i = 0; i < 20; ++i) window.frame();  // the first poll of the game's plays
    toolui::Ui& ui = window.shell.ui();
    const toolui::FrameNeed need = ui.next_frame(ui.now() + 0.01, {int(Window::kWidth), int(Window::kHeight), 1.0f});
    CHECK(need.wakeIn >= 0.0);
    CHECK(need.wakeIn <= 0.1);
}

TEST_CASE("the Audio view: 2,000 plays make the nodes of 100") {
    std::array<std::size_t, 2> nodes{};
    const std::array<int, 2> counts{100, 2000};
    for (std::size_t n = 0; n < counts.size(); ++n) {
        Window window("fa_audio_view_size");
        for (int i = 0; i < counts[n]; ++i) window.add("assets/s" + std::to_string(i) + ".wav");
        window.settle();
        CHECK(window.row("assets/s" + std::to_string(counts[n] - 1) + ".wav"));  // follows the newest
        nodes[n] = window.shell.ui().nodes().size();
    }
    CHECK(nodes[1] == nodes[0]);
}

TEST_CASE("the Audio view: the path filter, Failed only and Clear") {
    Window window("fa_audio_view_filter");
    window.add("assets/Blip.wav");
    window.add("assets/missing.wav", false);
    window.add("assets/theme.ogg", true, true);
    window.settle();
    CHECK(window.audio.rows().count() == 3);
    CHECK(window.node("audio:failures"));
    CHECK_FALSE(window.node("audio:live"));
    window.click_on("audio:search");
    window.send(InputEvent::typed("blip", window.time));
    CHECK(window.plays.filter == "blip");
    CHECK(window.audio.rows().count() == 1);
    window.click_on("audio:failed");  // the keyboard leaves the field
    CHECK(window.plays.onlyFailed);
    CHECK(window.audio.rows().count() == 0);
    window.plays.filter.clear();
    window.settle();
    REQUIRE(window.audio.rows().count() == 1);
    CHECK(window.audio.rows().text(0) == "assets/missing.wav");
    CHECK(window.audio.rows().tip(0).find("could not be loaded") != std::string::npos);
    CHECK(window.audio.rows().tip(0).find("pitch 1.00") != std::string::npos);
    window.click_on("audio:clear");
    CHECK(window.plays.plays.empty());
    CHECK(window.audio.rows().count() == 0);
}

TEST_CASE("the Console's tabs choose the view, and a hidden view reads nothing") {
    Window window("fa_console_tabs");
    window.settle();
    const toolui::Node* tab = window.shell.ui().find(window.tabs + "/strip/tab:validation");
    REQUIRE(tab);
    window.click(*tab);
    CHECK(window.view == ConsoleView::Validation);
    const int polls = window.polls;
    window.time += 5.0;
    window.settle();
    CHECK(window.polls == polls);
}

TEST_CASE("validation_place: the line of a message counts only for its own file") {
    const fa::editor::LogLocation script =
        fa::editor::validation_place("scripts/a.js", "", "12:5: the player cannot call this");
    CHECK(script.file == "scripts/a.js");
    CHECK(script.line == 12);
    CHECK(script.column == 5);
    const fa::editor::LogLocation named =
        fa::editor::validation_place("scripts/a.js", "", "The module fails to load: scripts/a.js:3:1: oops");
    CHECK(named.line == 3);
    const fa::editor::LogLocation scene =
        fa::editor::validation_place("scenes/m.scene.json", "/entities/0", "see scripts/b.js:9: entity 'Player'");
    CHECK(scene.file == "scenes/m.scene.json");
    CHECK(scene.pointer == "/entities/0");
    CHECK(scene.line == 0);
    CHECK(scene.entity == "Player");
}

TEST_CASE("the Validation view: run it, the report by file and kind, and the way to the place") {
    Window window("fa_validation_view");
    stdfs::create_directories(window.dir / "scenes");
    std::ofstream(window.dir / "scenes" / "main.scene.json", std::ios::binary)
        << "{\n  \"entities\": [\n    {\"name\": \"Player\"}\n  ]\n}\n";
    window.view = ConsoleView::Validation;
    window.settle();
    CHECK(window.still());
    CHECK_FALSE(window.report.has_report());
    window.click_on("validation:run");
    CHECK(window.runs == 1);
    CHECK(window.node("validation:cancel") == nullptr);
    window.reportHost.running = true;
    window.settle();
    window.click_on("validation:run");
    CHECK(window.runs == 1);  // disabled while it runs
    window.click_on("validation:cancel");
    CHECK(window.cancels == 1);
    window.reportHost.running = false;

    window.report.set_report(Json::parse(R"({"ok": false, "scenesChecked": 1, "scriptsChecked": 2,
        "errors": [{"file": "scripts/z.js", "message": "bad"},
                   {"file": "scenes/main.scene.json", "pointer": "/entities/0/name", "message": "entity 'Player' bad",
                    "hint": "rename it"}],
        "warnings": [{"file": "scenes/main.scene.json", "message": "careful"}],
        "notes": [{"message": "something about the whole project"}]})"));
    window.settle();
    CHECK(window.report.errors() == 2);
    CHECK(window.report.warnings() == 1);
    REQUIRE(window.report.issues().size() == 4);
    CHECK(window.report.issues()[0].file.empty());
    CHECK(window.report.issues()[1].message == "entity 'Player' bad");
    CHECK(window.report.issues()[2].message == "careful");
    CHECK(window.report.issues()[3].file == "scripts/z.js");
    CHECK(window.report.rows().count() == 7);  // three headings and four issues
    CHECK(window.still());

    const toolui::Node* issue = window.row("#/entities/0/name  entity 'Player' bad");
    REQUIRE(issue);
    window.click(*issue);
    CHECK(window.node("validation:message"));
    CHECK(window.node("validation:code"));  // the scene's text, at the pointer's line
    window.click_on("validation:entity");
    CHECK(window.selected == std::vector<std::string>{"Player"});
    window.click_on("validation:open");
    CHECK(window.opened == std::vector<std::string>{"main.scene.json"});
    window.click_on("validation:close");
    CHECK_FALSE(window.node("validation:message"));

    window.report.set_report(Json::parse(R"({"ok": true, "errors": [], "warnings": [], "notes": []})"));
    window.settle();
    CHECK(window.report.rows().count() == 0);
    window.report.set_failure("The factoria command line tool was not found", "Reinstall FactorIA");
    window.settle();
    CHECK_FALSE(window.report.has_report());
    CHECK(window.node("validation:error"));
}
