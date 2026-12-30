// The Log panel built headless: what a still one costs, following the newest line, copy, the detail of a line, the
// command line and the menu.
#include <doctest.h>

#include <array>
#include <filesystem>
#include <fstream>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/editor/agent_ui.h"
#include "fa/platform/clipboard.h"
#include "log_panel.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::LogEntry;
using fa::LogHistory;
using fa::LogLevel;
using fa::LogSpan;
using fa::editor::LogHost;
using fa::editor::LogPanel;
using toolui::InputEvent;
using toolui::UiKey;

namespace {

struct Board : fa::Clipboard {
    std::string text;
    bool supported() const override { return true; }
    std::string get() override { return text; }
    void set(const std::string& value) override { text = value; }
};

struct Window {
    stdfs::path dir;
    fa::editor::Shell shell;
    LogPanel panel;
    LogHost host;
    Board board;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    // The history: one line a span, as the panel reads it.
    std::vector<std::shared_ptr<LogEntry>> lines;
    std::uint64_t next = 1, clears = 0;
    std::vector<std::string> run, asked, selected;
    double time = 0.0;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;

    explicit Window(const char* name)
        : dir(stdfs::temp_directory_path() / name),
          shell((stdfs::remove_all(dir), stdfs::create_directories(dir), dir / "layout.json"), dir / "missing.ini",
                {}) {
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        host.history = [this](std::uint64_t after, std::vector<LogSpan>& spans) {
            LogHistory h;
            h.clears = clears;
            if (lines.empty()) return h;
            h.first = lines.front()->seq;
            h.last = lines.back()->seq;
            for (const auto& line : lines)
                if (line->seq > after) spans.push_back({line, line.get(), 1});
            return h;
        };
        host.clear = [this] {
            lines.clear();
            ++clears;
        };
        host.run = [this](const std::string& line) { run.push_back(line); };
        host.commands = [] {
            std::vector<fa::editor::LogCommand> out;
            out.push_back({"scene.list_entities", "Lists the entities.", {{"limit", "integer", "How many.", false}}});
            out.push_back({"scene.load", "Loads a scene.", {{"path", "string", "The file.", true}}});
            return out;
        };
        host.root = dir;
        host.hasEntity = [](const std::string& entity) { return entity == "Player"; };
        host.selectEntity = [this](const std::string& entity) { selected.push_back(entity); };
        host.askAi = [this](const std::string& text) { asked.push_back(text); };
        shell.ui().set_clipboard(&board);
        frame();
        frame();
    }
    ~Window() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }

    void add(const std::string& message, LogLevel level = LogLevel::Info, const std::string& category = "game") {
        auto e = std::make_shared<LogEntry>();
        e->seq = next++;
        e->level = level;
        e->category = category;
        e->message = message;
        lines.push_back(std::move(e));
    }
    void frame() {
        shell.sync(flags);
        shell.begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = shell.ui();
        toolui::NodeDesc area;
        area.layout.height = 500.0f;
        area.layout.shrink = 0.0f;
        ui.open("log", area);
        panel.declare(ui, host);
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
    void type(const char* text) { send(InputEvent::typed(text, time)); }
    void press(UiKey key, std::uint8_t modifiers = 0) {
        send(InputEvent::key_down(key, modifiers, time));
        send(InputEvent::key_up(key, modifiers));
    }
    void click(const toolui::Node& node, toolui::PointerButton button = toolui::PointerButton::Primary) {
        time += 1.0;
        const float x = node.rect.x + node.rect.w * 0.5f, y = node.rect.y + node.rect.h * 0.5f;
        send(InputEvent::move(x, y, time));
        send(InputEvent::down(x, y, time, button));
        send(InputEvent::up(x, y, time, button));
    }
    // The node the panel calls `name` in its last build.
    const toolui::Node* node(const std::string& name) {
        for (const auto& [at, id] : panel.nodes())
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
    void click_row(const std::string& name) {
        const toolui::Node* found = row(name);
        REQUIRE_MESSAGE(found, name);
        click(*found);
    }
    void wheel_on_list(float dy) {
        const toolui::Node* list = node("log:list");
        REQUIRE(list);
        send(InputEvent::wheel(list->rect.x + 20.0f, list->rect.y + 20.0f, 0.0f, dy, false, time));
    }
    void focus_command() {
        const toolui::Node* field = node("log:command");
        REQUIRE(field);
        click(*field);
    }
};

}  // namespace

TEST_CASE("the Log panel: still, it asks for no frame") {
    Window window("fa_log_panel_still");
    for (int i = 0; i < 40; ++i) window.add("line " + std::to_string(i));
    window.settle();
    CHECK(window.row("line 39"));  // the newest is in sight
    toolui::Ui& ui = window.shell.ui();
    const toolui::FrameNeed need = ui.next_frame(ui.now() + 100.0, {int(Window::kWidth), int(Window::kHeight), 1.0f});
    CHECK_FALSE(need.build);
    CHECK_FALSE(need.draw);
    CHECK(need.wakeIn < 0.0);
}

TEST_CASE("the Log panel: lines cleared before it read them do not ask for more frames") {
    Window window("fa_log_panel_cleared");
    window.host.history = nullptr;  // the process's own log
    window.host.clear = nullptr;
    FA_INFO("game", "read by the panel");
    CHECK(window.panel.behind(fa::log_last_seq()));
    window.settle();
    CHECK_FALSE(window.panel.behind(fa::log_last_seq()));
    FA_INFO("game", "cleared before the panel saw it");
    fa::clear_recent_logs();
    CHECK(window.panel.behind(fa::log_last_seq()));  // one more look...
    window.settle();
    CHECK_FALSE(window.panel.behind(fa::log_last_seq()));  // ...and no more
}

TEST_CASE("the Log panel: 50,000 lines make the nodes and the work of 100") {
    std::array<std::size_t, 2> nodes{};
    const std::array<int, 2> counts{100, 50'000};
    for (std::size_t n = 0; n < counts.size(); ++n) {
        Window window("fa_log_panel_size");
        for (int i = 0; i < counts[n]; ++i) window.add("line " + std::to_string(i));
        for (int i = 0; i < 200 && !window.row("line " + std::to_string(counts[n] - 1)); ++i) window.frame();
        window.settle();
        CHECK(window.row("line " + std::to_string(counts[n] - 1)));
        nodes[n] = window.shell.ui().nodes().size();
    }
    CHECK(nodes[1] == nodes[0]);
}

TEST_CASE("the Log panel: scrolled up it stays there, says how many lines are new, and takes one back to the end") {
    Window window("fa_log_panel_follow");
    for (int i = 0; i < 100; ++i) window.add("line " + std::to_string(i));
    window.settle();
    CHECK_FALSE(window.node("log:new"));
    window.wheel_on_list(2000.0f);  // up or down, whichever takes it off the end
    if (window.row("line 99")) window.wheel_on_list(-2000.0f);
    REQUIRE_FALSE(window.row("line 99"));
    CHECK_FALSE(window.node("log:new"));  // nothing new yet
    for (int i = 100; i < 105; ++i) window.add("line " + std::to_string(i));
    window.settle();
    CHECK_FALSE(window.row("line 104"));
    const toolui::Node* more = window.node("log:new");
    REQUIRE(more);
    CHECK(std::string(more->name) == "5 new lines");
    window.click(*more);
    CHECK(window.row("line 104"));
    CHECK_FALSE(window.node("log:new"));
}

TEST_CASE("the Log panel: the filter's text and level list what matches, and the selection is copied") {
    Window window("fa_log_panel_filter");
    window.add("alpha loaded");
    window.add("beta failed", LogLevel::Error, "assets");
    window.add("gamma loaded");
    window.add("delta", LogLevel::Debug);
    window.settle();
    CHECK_FALSE(window.row("delta"));  // Info and above
    window.click_on("log:search");
    window.type("loaded");
    CHECK(window.row("alpha loaded"));
    CHECK(window.row("gamma loaded"));
    CHECK_FALSE(window.row("beta failed"));

    window.click_row("alpha loaded");
    CHECK(window.panel.selection().size() == 1);
#if defined(__APPLE__)
    window.press(UiKey::C, toolui::mods::kSuper);
#else
    window.press(UiKey::C, toolui::mods::kCtrl);
#endif
    CHECK(window.board.text.find("alpha loaded") != std::string::npos);
    CHECK(window.board.text.find("gamma loaded") == std::string::npos);
    window.board.text.clear();
    window.click_on("log:copy");
    CHECK(window.board.text.find("alpha loaded") != std::string::npos);
}

TEST_CASE("the Log panel: the detail of a line has its message, its code at its line, and what can be done with it") {
    Window window("fa_log_panel_detail");
    stdfs::create_directories(window.dir / "scripts");
    std::ofstream(window.dir / "scripts" / "a.js") << "// one\n// two\nlet three = x.spwan();\n// four\n";
    const std::string message = "scripts/a.js:3:5: TypeError: not a function (did you mean \"spawn\"?)\n  stack";
    window.add(message, LogLevel::Error, "script");
    window.add("entity 'Player' fell through the floor", LogLevel::Info);
    window.settle();
    CHECK_FALSE(window.node("log:message"));  // nothing selected: no detail

    window.click_row("scripts/a.js:3:5: TypeError: not a function (did you mean \"spawn\"?)");
    REQUIRE(window.node("log:message"));
    CHECK(window.node("log:code"));
    CHECK(window.node("log:suggestion"));
    CHECK_FALSE(window.node("log:open"));  // nothing of the editor opens a script
    CHECK_FALSE(window.node("log:entity"));
    window.click_on("log:fix");
    REQUIRE(window.asked.size() == 1);
    CHECK(window.asked[0].starts_with("Fix this error (script):\n" + message));
    window.click_on("log:close");
    CHECK_FALSE(window.node("log:message"));

    window.click_row("entity 'Player' fell through the floor");
    CHECK_FALSE(window.node("log:fix"));  // not an error
    CHECK_FALSE(window.node("log:code"));
    window.click_on("log:entity");
    CHECK(window.selected == std::vector<std::string>{"Player"});
}

TEST_CASE("the Log panel: the command line completes, runs, and brings back what was run") {
    Window window("fa_log_panel_command");
    window.focus_command();
    window.type("sce");
    REQUIRE(window.panel.offers().size() == 2);
    CHECK(window.node("log:offer:0"));
    window.press(UiKey::Tab);
    CHECK(window.panel.input() == "scene.l");  // as far as both go
    window.press(UiKey::Tab);
    CHECK(window.panel.input() == "scene.list_entities ");
    window.press(UiKey::Tab);
    CHECK(window.panel.input() == "scene.load ");
    window.type("{");
    window.press(UiKey::Tab);
    CHECK(window.panel.input() == "scene.load {\"path\": ");
    window.type("\"a\"}");
    window.press(UiKey::Enter);
    REQUIRE(window.run.size() == 1);
    CHECK(window.run[0] == "scene.load {\"path\": \"a\"}");
    CHECK(window.panel.input().empty());

    window.type("help");  // the field kept the keyboard
    window.press(UiKey::Enter);
    REQUIRE(window.run.size() == 2);
    window.press(UiKey::Up);
    CHECK(window.panel.input() == "help");
    window.press(UiKey::Up);
    CHECK(window.panel.input() == "scene.load {\"path\": \"a\"}");
    window.press(UiKey::Down);
    window.press(UiKey::Down);
    CHECK(window.panel.input().empty());
    window.press(UiKey::Enter);  // empty: nothing is run
    CHECK(window.run.size() == 2);
}

TEST_CASE("the Log panel: the menu of a row copies and clears") {
    Window window("fa_log_panel_menu");
    window.add("alpha");
    window.add("beta", LogLevel::Warn);
    window.settle();
    const toolui::Node* row = window.row("beta");
    REQUIRE(row);
    window.click(*row, toolui::PointerButton::Secondary);
    REQUIRE_FALSE(window.panel.menu().empty());
    std::vector<std::string> keys;
    for (const auto& item : window.panel.menu()) keys.push_back(item.key);
    CHECK(keys == std::vector<std::string>{"log:copy", "log:fix", "", "log:clearMenu"});
    window.panel.menu().back().action();
    window.settle();
    CHECK(window.clears == 1);
    CHECK_FALSE(window.row("alpha"));
}

TEST_CASE("the Log panel in the dock: its command line is a person's, the rest of it anybody's") {
    Window window("fa_log_panel_dock");
    const std::size_t console = fa::editor::shell_panel_index("console");
    REQUIRE(console < fa::editor::kShellPanels);
    window.add("here");
    window.on[console] = true;
    window.shell.set_panel_body("console", [&window] { window.panel.declare(window.shell.ui(), window.host); });
    for (int i = 0; i < 6; ++i) {
        window.shell.sync(window.flags);
        window.shell.begin(int(Window::kWidth), int(Window::kHeight), 1.0f, 0.0f);
        window.shell.declare_dock();
        window.shell.end(window.flags);
    }
    const toolui::Node* field = window.node("log:command");
    REQUIRE(field);
    const std::string id(field->id);
    CHECK(id == "editor/dock/panel/console/area/bottom/command");
    CHECK(fa::editor::agent_node_access(id, {}, false, false).person != nullptr);
    CHECK(fa::editor::agent_node_access(id, "log:command", false, false).person != nullptr);
    CHECK(fa::editor::agent_access("log:offer:0").person != nullptr);
    CHECK(fa::editor::agent_access("log:show").person != nullptr);
    const toolui::Node* list = window.node("log:list");
    REQUIRE(list);
    CHECK(fa::editor::agent_node_access(list->id, "log:list", false, false).person == nullptr);
}
