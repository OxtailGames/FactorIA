// The Dialogue panel built headless: what a still one costs, that a long file builds what a short one does, that a burst
// of typing is parsed once, that a box dragged is remembered once and a cancelled drag not at all, and that the preview
// is played with real controls.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <chrono>
#include <filesystem>
#include <map>
#include <memory>
#include <string>
#include <thread>
#include <vector>

#include "dialogue_panel.h"
#include "fa/core/fs.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::editor::DialogueModel;
using fa::editor::DialoguePanel;
using fa::editor::DialoguePanelHost;
using fa::editor::DialoguePreview;
using fa::editor::DialogueView;
using toolui::InputEvent;
using toolui::UiKey;

namespace {

constexpr const char* kPath = "assets/dialogue/elder.dialogue";
constexpr const char* kElder = R"(@speakers elder
@var gold = 3

== start
elder: Hello. #id:a1
* Who are you? #id:c1
    -> who
* Bye #id:c2
    -> end

== who
elder: The keeper. #id:a2
-> start
)";

// `nodes` nodes in a row, each with `lines` lines.
std::string long_dialogue(int nodes, int lines) {
    std::string text = "@speakers elder\n";
    for (int n = 0; n < nodes; ++n) {
        text += "\n== n" + std::to_string(n) + "\n";
        for (int l = 0; l < lines; ++l)
            text += "elder: line " + std::to_string(l) + " #id:x" + std::to_string(n) + "_" + std::to_string(l) + "\n";
        text += n + 1 < nodes ? "-> n" + std::to_string(n + 1) + "\n" : std::string("-> end\n");
    }
    return text;
}

struct Window {
    stdfs::path dir;
    DialogueModel model;
    std::unique_ptr<fa::editor::Shell> shell;
    DialoguePanel panel;
    DialoguePanelHost host;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    std::vector<std::string> files{kPath};
    std::map<std::string, std::string> disk;
    std::vector<std::string> answers, opened;
    int writes = 0, saves = 0;
    double time = 1.0;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;

    Window() {
        dir = fa::fs::make_temp_dir("fa_dialogue_window").value();
        shell = std::make_unique<fa::editor::Shell>(dir / "layout.json", dir / "missing.ini", nullptr);
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        host.model = &model;
        host.hasProject = true;
        host.files = &files;
        host.filesRevision = 1;
        host.open = [this](const std::string& path) { opened.push_back(path); };
        host.create = [](const std::string&, const std::string&) { return true; };
        host.save = [this] { ++saves; };
        host.reload = [] {};
        host.fixIds = [] {};
        host.keepMine = [] {};
        host.takeDisk = [] {};
        host.setWriteIds = [](bool) {};
        host.answer = [this](const std::string& answer) { answers.push_back(answer); };
        host.readFile = [this](const std::string& path) { return disk.count(path) ? disk[path] : std::string(); };
        host.writeFile = [this](const std::string& path, const std::string& text) {
            disk[path] = text;
            ++writes;
            return true;
        };
        host.badPlaces = [](const std::string&, const std::string&) {};
        host.fileExists = [](const std::string&) { return false; };
        host.playVoice = [](const std::string&) {};
    }
    ~Window() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void open(const std::string& text) {
        model.open(kPath, text);
        settle();
    }
    void frame() {
        (void)shell->ui().next_frame(time, {int(kWidth), int(kHeight), 1.0f});
        shell->sync(flags);
        shell->begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = shell->ui();
        toolui::NodeDesc area;
        area.layout.height = 600.0f;
        area.layout.shrink = 0.0f;
        ui.open("dialogue-area", area);
        panel.declare(ui, host);
        ui.close();
        shell->end(flags);
    }
    void settle() {
        for (int i = 0; i < 6; ++i) frame();
    }
    void send(const InputEvent& event) {
        (void)shell->ui().feed(event);
        frame();
        frame();
    }
    const toolui::Node* node(const std::string& name) {
        for (const auto& [at, id] : panel.nodes())
            if (at == name) return shell->ui().find(id);
        return nullptr;
    }
    void click(const std::string& name) {
        const toolui::Node* n = node(name);
        REQUIRE_MESSAGE(n, name);
        const float x = n->rect.x + n->rect.w * 0.5f, y = n->rect.y + n->rect.h * 0.5f;
        time += 1.0;
        send(InputEvent::move(x, y, time));
        send(InputEvent::down(x, y, time));
        send(InputEvent::up(x, y, time));
        settle();
    }
    bool still() {
        toolui::Ui& ui = shell->ui();
        const toolui::FrameNeed need = ui.next_frame(ui.now() + 100.0, {int(kWidth), int(kHeight), 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }
};

}  // namespace

TEST_CASE("the Dialogue panel: still, it asks for no frame, with nothing open and with a file, in every view") {
    Window w;
    w.settle();
    CHECK(w.still());
    CHECK(w.node("dlg:open"));
    CHECK(w.node("dlg:new"));
    w.open(kElder);
    REQUIRE(w.node("dlg:text"));
    CHECK(w.node("dlg:save"));
    CHECK(w.node("dlg:play"));
    CHECK(w.node("dlg:node:start"));
    CHECK(w.still());
    w.click("dlg:view:graph");
    REQUIRE(w.node("dlg:graph"));
    CHECK(w.panel.graph_drawn() == 2);
    CHECK(w.panel.graph().links.size() == 2);
    CHECK(w.still());
    w.click("dlg:view:split");
    CHECK(w.node("dlg:graph"));
    CHECK(w.node("dlg:text"));
    CHECK(w.still());
}

TEST_CASE("the Dialogue panel: 20,000 lines and 2,000 boxes make what a short file makes") {
    std::array<std::size_t, 2> nodes{}, drawn{}, boxes{};
    const std::array<int, 2> counts{200, 2000};
    for (std::size_t n = 0; n < counts.size(); ++n) {
        Window w;
        w.open(long_dialogue(counts[n], 8));
        w.settle();
        nodes[n] = w.shell->ui().nodes().size();
        drawn[n] = w.panel.text_lines_drawn();
        CHECK(w.still());
        w.panel.set_view(DialogueView::Graph);
        w.settle();
        boxes[n] = w.panel.graph_drawn();
        CHECK(w.still());
    }
    CHECK(nodes[1] == nodes[0]);
    CHECK(drawn[1] == drawn[0]);
    CHECK(boxes[0] > 0);
    CHECK(boxes[1] == boxes[0]);
}

TEST_CASE("the Dialogue panel: a burst of typing is parsed once, after a rest") {
    Window w;
    w.open(kElder);
    w.panel.jump(5, 1);
    w.settle();
    CHECK(w.panel.cursor_line() == 5);
    const int parsed = w.model.parse_count();
    for (const char* letter : {"/", "/", " ", "x"}) {
        w.time += 0.02;
        w.send(InputEvent::typed(letter, w.time));
    }
    CHECK(w.model.text().find("// x") != std::string::npos);
    CHECK(w.model.parse_count() == parsed);
    CHECK(w.model.stale());
    w.time += 2.0 * DialoguePanel::kParseDelay;
    w.settle();
    CHECK(w.model.parse_count() == parsed + 1);
    CHECK_FALSE(w.model.stale());
    CHECK(w.still());
}

TEST_CASE("the Dialogue panel: a long file opens before it is parsed, and the parse arrives by itself") {
    Window w;
    w.model.parse_at_once_up_to(DialoguePanel::kParseInFrame);
    std::string text = "@start n0\n";
    for (int i = 0; text.size() <= 2 * DialoguePanel::kParseInFrame; ++i)
        text +=
            "== n" + std::to_string(i) + "\nx: A line of this node. #id:" + std::to_string(100000 + i) + "\n-> end\n";
    w.model.open(kPath, text);
    CHECK(w.model.stale());
    for (int i = 0; i < 2000 && w.model.stale(); ++i) {
        w.time += 0.02;
        w.frame();
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    CHECK_FALSE(w.model.stale());
    CHECK(w.model.parse_count() == 1);
    CHECK(w.model.doc().nodes.size() > 100);
    w.settle();
    CHECK(w.still());
}

TEST_CASE("the Dialogue panel: a box dragged is remembered once, a cancelled drag not at all") {
    Window w;
    w.open(kElder);
    w.panel.set_view(DialogueView::Graph);
    w.settle();
    const std::optional<fa::Vec2> at = w.panel.box_px(w.shell->ui(), "who");
    REQUIRE(at);
    const float x0 = w.panel.layout().position(1).x;

    w.send(InputEvent::move(at->x, at->y, 3.0));
    w.send(InputEvent::down(at->x, at->y, 3.0));
    w.send(InputEvent::move(at->x + 60.0f, at->y + 40.0f, 3.1));
    w.send(InputEvent::key_down(UiKey::Escape, 0, 3.2));
    w.send(InputEvent::up(at->x + 60.0f, at->y + 40.0f, 3.3));
    w.settle();
    CHECK(w.writes == 0);
    CHECK_FALSE(w.panel.layout().has_pins());
    CHECK(w.panel.layout().position(1).x == x0);

    const std::optional<fa::Vec2> again = w.panel.box_px(w.shell->ui(), "who");
    REQUIRE(again);
    w.send(InputEvent::move(again->x, again->y, 5.0));
    w.send(InputEvent::down(again->x, again->y, 5.0));
    w.send(InputEvent::move(again->x + 60.0f, again->y + 40.0f, 5.1));
    CHECK(w.writes == 0);
    w.send(InputEvent::up(again->x + 60.0f, again->y + 40.0f, 5.2));
    w.settle();
    CHECK(w.writes == 1);
    CHECK(w.panel.layout().has_pins());
    CHECK(w.panel.layout().position(1).x > x0);
    // A click on a box puts the cursor on its node.
    CHECK(w.panel.cursor_line() == 11);
    CHECK(w.still());
}

TEST_CASE("the Dialogue panel: Mod+S saves with the keyboard in the text") {
    Window w;
    w.open(kElder);
    w.click("dlg:text");
    REQUIRE(w.shell->ui().focus() == w.panel.text_id());
#if defined(__APPLE__)
    const std::uint8_t mod = fa::toolui::mods::kSuper;
#else
    const std::uint8_t mod = fa::toolui::mods::kCtrl;
#endif
    w.send(InputEvent::key_down(UiKey::S, mod, 10.0));
    w.send(InputEvent::key_up(UiKey::S, mod, 10.1));
    CHECK(w.saves == 1);
}

TEST_CASE("the Dialogue panel: in Split a click on a box leaves the keyboard in the text") {
    Window w;
    w.open(kElder);
    w.click("dlg:view:split");
    w.click("dlg:graph:fit");
    for (const char* name : {"who", "start"}) {
        const std::optional<fa::Vec2> at = w.panel.box_px(w.shell->ui(), name);
        REQUIRE(at);
        w.time += 2.0;
        w.send(InputEvent::move(at->x, at->y, w.time));
        w.send(InputEvent::down(at->x, at->y, w.time));
        w.send(InputEvent::up(at->x, at->y, w.time + 0.05));
        w.settle();
        CHECK_MESSAGE(w.shell->ui().focus() == w.panel.text_id(), name << ": " << w.shell->ui().focus());
    }
    CHECK(w.panel.cursor_line() == w.model.doc().find_node("start")->line);
    CHECK(w.still());
}

TEST_CASE("the Dialogue panel: a selection over several nodes selects their boxes") {
    Window w;
    w.open(kElder);
    w.click("dlg:view:split");
    w.panel.editor().set_caret(std::size_t(w.model.offset_of(w.model.doc().find_node("start")->line, 1)));
    w.panel.editor().set_caret(std::size_t(w.model.offset_of(w.model.doc().find_node("who")->line, 1)), true);
    w.shell->ui().invalidate();
    w.settle();
    CHECK(w.panel.graph_selected() == 2);
    w.panel.editor().set_caret(0);
    w.shell->ui().invalidate();
    w.settle();
    CHECK(w.panel.graph_selected() <= 1);
}

TEST_CASE("the Dialogue panel: Play, a choice, a variable, Stop and Close, by the controls") {
    Window w;
    w.open(kElder);
    w.click("dlg:play");
    REQUIRE(w.panel.preview());
    CHECK(w.panel.preview_open());
    CHECK(w.panel.preview()->state() == DialoguePreview::State::Line);
    w.click("dlg:pv:continue");
    REQUIRE(w.panel.preview()->state() == DialoguePreview::State::Choices);
    w.click("dlg:pv:choice:0");
    CHECK(w.panel.preview()->node() == "who");
    CHECK(w.node("dlg:pv:var:gold"));
    CHECK(w.still());
    w.click("dlg:pv:stop");
    CHECK_FALSE(w.panel.preview()->running());
    w.click("dlg:pv:restart");
    CHECK(w.panel.preview()->running());
    w.click("dlg:pv:close");
    CHECK_FALSE(w.panel.preview_open());
    CHECK(w.still());
}

TEST_CASE("the Dialogue panel: the question about unsaved edits answers once, and Escape cancels") {
    Window w;
    w.open(kElder);
    w.host.question = DialoguePanelHost::Question::Switch;
    w.settle();
    REQUIRE(w.node("dlg:ask:save"));
    REQUIRE(w.node("dlg:ask:discard"));
    REQUIRE(w.node("dlg:ask:cancel"));
    w.time += 1.0;
    w.send(InputEvent::key_down(UiKey::Escape, 0, w.time));
    REQUIRE(w.answers.size() >= 1);
    CHECK(w.answers.front() == "cancel");
}

TEST_CASE("the Dialogue panel: in Graph the keys answer after a press on a box, and after one on a control") {
    Window w;
    w.open(kElder);
    w.click("dlg:view:graph");
    w.click("dlg:graph:fit");
    const std::optional<fa::Vec2> at = w.panel.box_px(w.shell->ui(), "who");
    REQUIRE(at);
    w.time += 2.0;
    w.send(InputEvent::move(at->x, at->y, w.time));
    w.send(InputEvent::down(at->x, at->y, w.time));
    w.send(InputEvent::up(at->x, at->y, w.time + 0.05));
    w.settle();
    REQUIRE(w.panel.graph_selected() == 1);
    const std::string graph = w.shell->ui().focus();
    CHECK_FALSE(graph.empty());
    const auto position = [&] { return w.panel.layout().position(1).x; };
    const float x0 = position();
    w.send(InputEvent::key_down(UiKey::Right, 0, w.time + 1.0));
    w.send(InputEvent::key_up(UiKey::Right, 0, w.time + 1.1));
    w.settle();
    const float x1 = position();
    CHECK(x1 > x0);
    w.click("dlg:tab:issues");
    CHECK(w.shell->ui().focus() == graph);
    w.send(InputEvent::key_down(UiKey::Right, 0, w.time + 1.0));
    w.send(InputEvent::key_up(UiKey::Right, 0, w.time + 1.1));
    w.settle();
    CHECK(position() > x1);
}

TEST_CASE("the Dialogue panel: Mod+S saves after a press on a control") {
    Window w;
    w.open(kElder);
#if defined(__APPLE__)
    const std::uint8_t mod = fa::toolui::mods::kSuper;
#else
    const std::uint8_t mod = fa::toolui::mods::kCtrl;
#endif
    int saves = 0;
    for (const char* view : {"dlg:view:text", "dlg:view:graph"}) {
        w.click(view);
        w.click("dlg:tab:issues");
        w.time += 2.0;
        w.send(InputEvent::key_down(UiKey::S, mod, w.time));
        w.send(InputEvent::key_up(UiKey::S, mod, w.time + 0.1));
        CHECK_MESSAGE(w.saves == ++saves, view);
    }
}

TEST_CASE("the Dialogue panel: a press in the text puts the cursor on its line and column") {
    Window w;
    w.open(kElder);
    toolui::Ui& ui = w.shell->ui();
    fa::render::UiTextStyle style;
    style.font = ui.mono_font();
    style.size = ui.theme().font(toolui::FontStep::Body) * ui.scale();
    const auto digits = ui.shape("0000000000", style);
    REQUIRE(digits);
    const float advance = digits->width() / 10.0f;
    const auto area = ui.last_rect(w.panel.text_id());
    REQUIRE(area.w > 100.0f);
    const auto press = [&](float x, float y) {
        w.time += 2.0;
        w.send(InputEvent::move(x, y, w.time));
        w.send(InputEvent::down(x, y, w.time));
        w.send(InputEvent::up(x, y, w.time + 0.05));
        w.settle();
        return std::pair{w.panel.cursor_line(), w.panel.cursor_column()};
    };
    const float top = area.y + 6.0f;
    CHECK(press(area.x + area.w - 30.0f, top) == std::pair{1, 16});  // past the end of "@speakers elder"
    // Down until the cursor is on line 9, then along it.
    float y = top;
    while (y < area.y + area.h && press(area.x + area.w - 30.0f, y).first < 9) y += 4.0f;
    REQUIRE(w.panel.cursor_line() == 9);
    CHECK(w.panel.cursor_column() == 11);  // the end of "    -> end"
    float x = area.x + area.w * 0.5f;
    while (x > area.x && press(x, y).second > 8) x -= 2.0f;
    CHECK(w.panel.cursor_column() == 8);
    CHECK(press(x + advance, y) == std::pair{9, 9});
    CHECK(press(x - 3.0f * advance, y) == std::pair{9, 5});
}

TEST_CASE("the Dialogue panel: opening another file stops the voice of the line the preview was on") {
    Window w;
    std::vector<std::string> played;
    w.host.fileExists = [](const std::string&) { return true; };
    w.host.playVoice = [&](const std::string& path) { played.push_back(path); };
    w.open("@speakers elder\n\n== start\nelder: Hello. #voice:assets/voice/hello.ogg\n-> end\n");
    w.click("dlg:play");
    REQUIRE(w.node("dlg:pv:voice"));
    played.clear();
    w.model.open("assets/dialogue/other.dialogue", kElder);
    w.settle();
    REQUIRE(played.size() == 1);
    CHECK(played[0].empty());
    w.model.open(kPath, kElder);  // no voice is sounding: nothing to stop
    w.settle();
    CHECK(played.size() == 1);
}
