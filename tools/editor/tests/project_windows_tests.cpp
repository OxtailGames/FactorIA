// The windows a project makes in the editor (project_windows.h): panels of the dock, their events, their commands and
// Undo, trust, the files that come and go. No window: the editor's frames are run by hand. The JavaScript itself is
// tools/common/tests/window_runtime_test.cpp.
#include <doctest.h>

#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <string>
#include <thread>
#include <vector>

#include "ai_runs.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/tooling.h"
#include "fa/tooling/window_test.h"
#include "fa_test_paths.h"
#include "settings_dock.h"

using namespace fa;
using namespace fa::editor;
using fa::toolui::InputEvent;

namespace {

namespace stdfs = std::filesystem;

void put(const stdfs::path& file, const std::string& text) {
    stdfs::create_directories(file.parent_path());
    std::ofstream(file, std::ios::binary) << text;
}

std::string content(const stdfs::path& file) {
    std::ifstream in(file, std::ios::binary);
    return std::string(std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>());
}

constexpr int kWidth = 1200;
constexpr int kHeight = 800;

struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    double clock = 1.0;
    bool pump = true;  // false: what a window asks for stays queued
    std::shared_ptr<std::vector<std::string>> textOpened = std::make_shared<std::vector<std::string>>();

    explicit Rig(const std::vector<std::pair<std::string, std::string>>& windows, bool trusted = true) {
        dir = stdfs::temp_directory_path() / ("fa_windows_" + std::to_string(std::random_device{}()));
        stdfs::remove_all(dir);
        put(dir / "factoria.json",
            R"({"format":"factoria.project/1","name":"Windows","id":"com.example.windows","mainScene":"scenes/main.scene.json"})");
        put(dir / "scenes/main.scene.json",
            R"({"format":"factoria.scene/1","entities":[{"id":"a","components":{"Transform":{"position":[1,0,0]}}}]})");
        for (const auto& [id, text] : windows) file_of(id, text);
        ed = std::make_unique<Editor>(EditorOptions{});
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
        register_scaffold_commands(ed->engine_->commands(), dir.generic_string());
        ed->openText_ = [seen = textOpened](const std::string& path) {  // never a program of this machine
            seen->push_back(path);
            return std::string();
        };
        ed->projectDir_ = dir.generic_string();
        ed->sync_scene_path();  // the open scene is the one the editor started with: no command switched it
        if (trusted) {
            REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
            ed->trustVerifiedDir_ = ed->projectDir_;
        }
        start();
    }
    ~Rig() {
        ed->aiRuns_.clear();
        ed->projectWindows_.reset();
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }

    // The frame of a project: what Editor::build_shell makes of it.
    void start() {
        ed->shell_ = std::make_unique<Shell>(dir / ".factoria" / "layout.json", dir / ".factoria" / "imgui.ini",
                                             [](std::size_t) {});
        ed->projectWindows_ = std::make_unique<ProjectWindows>(*ed);
        settle();
    }

    void file_of(const std::string& id, const std::string& text) const {
        put(dir / "tools" / "windows" / (id + ".js"), text);
    }

    toolui::Ui& ui() { return ed->shell_->ui(); }
    ProjectWindows& windows() { return *ed->projectWindows_; }

    void frame() {
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        if (ed->filesMove_) ed->poll_files_move();
        auto flags = ed->panel_flags();
        ed->shell_->sync(flags);
        ed->projectWindows_->frame();
        ed->shell_->begin(kWidth, kHeight, 1.0f, 0.0f);
        ed->shell_->declare_dock();
        ed->projectWindows_->declare_dialogs();
        ed->shell_->end(flags);
        ed->projectWindows_->events();
        if (pump) run_commands();
    }
    void run_commands() {
        ed->queue_.pump([this](const std::string& name, const Json& args) { return ed->run_queued(name, args); }, 10.0);
    }
    // Until a window's command waits to be run. The bound is far above what the window's thread takes.
    bool queued() {
        const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (ed->queue_.size() == 0 && std::chrono::steady_clock::now() < end)
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
        return ed->queue_.size() != 0;
    }
    // A chat of the assistant whose run goes on.
    void agent(const std::string& chat) {
        ed->aiRuns_.push_back(std::make_unique<AiRun>(chat));
        ed->aiRuns_.back()->running = true;
        ed->aiTouch_.begin(chat);
    }
    // A press by that chat's agent; what it starts is run after it, as in the editor.
    void agent_press(const std::string& chat, const std::string& end) {
        pump = false;
        ed->agent_held(capability_sets::agent(), chat, [&] { press(end); });
        pump = true;
    }
    // What the node holds, as text.
    std::string value_of(const std::string& end) {
        const toolui::Node* n = node(end);
        return n && n->value.is_string() ? n->value.get<std::string>() : std::string("(none)");
    }
    // Whether the window may now do what needs `capability`, asked as one of its own commands would.
    bool may(const std::string& id, Capability capability) {
        const WindowRuntime* runtime = windows().runtime(id);
        const std::string load = std::to_string(runtime ? runtime->loaded() : 0);
        const ProjectWindows::Admitted admitted = windows().admit("window:1000000:0:0:" + load + ":" + id);
        return !admitted.refused && admitted.caps.has(capability);
    }
    // Frames until no file is being looked at and no window has anything left to run. The wait for the threads is bounded
    // far above what they take.
    void settle() {
        for (int i = 0; i < 3; ++i) frame();
        const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (!windows().idle() && std::chrono::steady_clock::now() < end) {
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
            frame();
        }
        CHECK(windows().idle());
        for (int i = 0; i < 4; ++i) frame();
    }
    void reread() {
        windows().look_again();
        settle();
    }

    // Frames until `done`, also while a window is at work (settle() waits for it to end). Bounded far above what it
    // takes.
    template <class Done>
    bool until(Done done) {
        const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        do {
            frame();
            if (done()) return true;
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
        } while (std::chrono::steady_clock::now() < end);
        return false;
    }
    // How often `test.publish`, a command that needs `publish`, has run.
    std::shared_ptr<int> publisher() {
        auto runs = std::make_shared<int>(0);
        CommandInfo info;
        info.name = "test.publish";
        info.summary = "Count a publication.";
        info.description = "Counts its runs.";
        info.capabilities = {Capability::Publish};
        ed->engine_->commands().add(std::move(info), [runs](const Json&) {
            ++*runs;
            return Json::object();
        });
        return runs;
    }

    void open(const std::string& id) {
        ed->open_panel("window." + id);
        settle();
    }
    const toolui::PanelDef* panel(const std::string& id) { return ed->shell_->panels().find("window." + id); }

    // The node whose id ends so.
    const toolui::Node* node(const std::string& end) {
        for (const toolui::Node& n : ui().nodes())
            if (std::string_view(n.id).ends_with(end)) return &n;
        return nullptr;
    }
    std::string said(const std::string& end) {
        const toolui::Node* n = node(end);
        if (!n) return "(no node " + end + ")";
        if (!n->name.empty()) return n->name;
        return n->value.is_string() ? n->value.get<std::string>() : n->value.dump();
    }
    std::string title(const std::string& id) {
        const toolui::PanelDef* def = panel(id);
        return def ? std::string(ed->shell_->strings().resolve(def->name)) : std::string();
    }
    void send(const InputEvent& event) {
        (void)ui().feed(event);
        frame();
    }
    void press(const std::string& end) {
        INFO(end);
        const toolui::Node* n = node(end);
        REQUIRE(n);
        const Vec2 at{n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f};
        clock += 2.0;
        send(InputEvent::move(at.x, at.y, clock));
        send(InputEvent::down(at.x, at.y, clock));
        send(InputEvent::up(at.x, at.y, clock + 0.05));
    }
    void click(const std::string& end) {
        press(end);
        settle();
    }
    float x_of_a() { return ed->world().get<Transform>(ed->world().find("a"))->position.x; }
};

constexpr const char* kMaker = R"js(
export default {
  title: { en: "Maker", es: "Taller" },
  state: { said: "nothing yet" },
  view(ctx) {
    return { kind: "column", id: "root", children: [
      { kind: "button", id: "make", name: "Make" },
      { kind: "textField", id: "note", name: "Note", props: { value: "" } },
      { kind: "text", id: "said", props: { text: ctx.state.said } },
    ] };
  },
  on: {
    make(ev, ctx) {
      ctx.call("fs.write", { path: "made/a.txt", content: "one" });
      ctx.call("scene.set_components", { component: "Transform",
        entities: [{ id: "a", fields: { position: [5, 0, 0] } }] });
      ctx.call("fs.write", { path: "made/a.txt", content: "two" });
      ctx.call("fs.write", { path: "made/b.txt", content: "new" });
      ctx.call("scene.set_components", { component: "Transform",
        entities: [{ id: "a", fields: { position: [7, 0, 0] } }] });
      ctx.state.said = "made";
    },
  },
};
)js";

}  // namespace

TEST_CASE("project windows in the editor: a file is a panel of the project, and one event is one step of Undo") {
    Rig r({{"maker", kMaker}});
    REQUIRE(r.panel("maker"));
    CHECK(r.panel("maker")->group == toolui::PanelGroup::Own);
    CHECK(r.title("maker") == "Maker");
    CHECK(r.windows().runtime("maker") == nullptr);  // no thread until it is opened

    r.open("maker");
    REQUIRE(r.windows().runtime("maker"));
    CHECK(r.said("/win/root/said") == "nothing yet");
    put(r.dir / "made" / "a.txt", "before");

    r.click("/win/root/make");
    CHECK(r.said("/win/root/said") == "made");
    CHECK(content(r.dir / "made" / "a.txt") == "two");
    CHECK(content(r.dir / "made" / "b.txt") == "new");
    CHECK(r.x_of_a() == 7.0f);
    CHECK_FALSE(r.ed->wakes_.asked("project windows"));  // at rest it asks for no frame

    r.ed->undo();  // the two files and the two changes of the scene
    CHECK(content(r.dir / "made" / "a.txt") == "before");
    CHECK_FALSE(stdfs::exists(r.dir / "made" / "b.txt"));
    CHECK(r.x_of_a() == 1.0f);
    CHECK(r.ed->undo_depth() == 0);

    r.ed->redo();
    CHECK(content(r.dir / "made" / "a.txt") == "two");
    CHECK(content(r.dir / "made" / "b.txt") == "new");
    CHECK(r.x_of_a() == 7.0f);

    // A file that was changed since is left as it is.
    put(r.dir / "made" / "a.txt", "by hand");
    r.ed->undo();
    CHECK(content(r.dir / "made" / "a.txt") == "by hand");
    CHECK_FALSE(stdfs::exists(r.dir / "made" / "b.txt"));
    CHECK(r.x_of_a() == 1.0f);

    // Closing the panel ends the window's thread.
    r.ed->shell_->layout().close(r.ed->shell_->panels(), "window.maker");
    r.settle();
    CHECK(r.windows().runtime("maker") == nullptr);
}

TEST_CASE("project windows in the editor: an untrusted project's window gets {read, state} and no more") {
    const std::string wide = R"js(
export default {
  capabilities: ["read", "state", "writeProject"],
  view() { return { kind: "text", id: "root", props: { text: "wide" } }; },
};
)js";
    const std::string narrow = R"js(
export default {
  capabilities: ["read", "state"],
  state: { said: "-" },
  view(ctx) {
    return { kind: "column", id: "root", children: [
      { kind: "button", id: "try", name: "Try" },
      { kind: "text", id: "said", props: { text: ctx.state.said } },
    ] };
  },
  on: {
    try(ev, ctx) {
      try { ctx.call("fs.write", { path: "made/a.txt", content: "no" }); ctx.state.said = "wrote"; }
      catch (e) { ctx.state.said = "refused"; }
    },
  },
};
)js";
    Rig r({{"wide", wide}, {"narrow", narrow}}, false);
    r.open("wide");
    REQUIRE(r.windows().runtime("wide"));
    CHECK(r.windows().runtime("wide")->state().fault);
    CHECK(r.node("/win/fault"));
    CHECK_FALSE(r.node("/win/root"));

    r.open("narrow");
    r.click("/win/root/try");
    CHECK(r.said("/win/root/said") == "refused");
    CHECK_FALSE(stdfs::exists(r.dir / "made" / "a.txt"));
    CHECK(r.ed->undo_depth() == 0);
}

TEST_CASE("project windows in the editor: saving reloads and keeps what was typed; a missing file says so") {
    const auto text = [](const std::string& title) {
        return R"js(
export default {
  title: ")js" +
               title +
               R"js(",
  view() {
    return { kind: "column", id: "root", children: [
      { kind: "textField", id: "note", name: "Note", props: { value: "" } },
      { kind: "text", id: "t", props: { text: ")js" +
               title + R"js(" } },
    ] };
  },
  on: { "*"() {} },
};
)js";
    };
    Rig r({{"notes", text("First")}});
    r.open("notes");
    r.click("/win/root/note");
    r.send(InputEvent::typed("kept", r.clock));
    r.send(InputEvent::key_down(toolui::UiKey::Enter, 0, r.clock));
    r.settle();

    r.file_of("notes", text("Second"));
    r.reread();
    CHECK(r.title("notes") == "Second");
    CHECK(r.said("/win/root/t") == "Second");
    REQUIRE(r.node("/win/root/note"));
    CHECK(r.node("/win/root/note")->value == "kept");

    stdfs::remove(r.dir / "tools" / "windows" / "notes.js");
    r.reread();
    REQUIRE(r.panel("notes"));  // it keeps its place in the layout
    CHECK(r.ed->shell_->layout().contains("window.notes"));
    CHECK(r.node("/win/missing"));
    CHECK(r.windows().runtime("notes") == nullptr);

    r.file_of("notes", text("Third"));
    r.reread();
    CHECK(r.said("/win/root/t") == "Third");
    CHECK(r.node("/win/root/note")->value == "kept");

    // The layout remembers it: a new frame of the project puts the panel back, also when the file is gone by then.
    r.ed->save_shell();
    REQUIRE(r.ed->shell_->store().flush().ok());
    r.ed->projectWindows_.reset();
    r.ed->shell_.reset();
    stdfs::remove(r.dir / "tools" / "windows" / "notes.js");
    r.start();
    REQUIRE(r.panel("notes"));
    CHECK(r.ed->shell_->layout().contains("window.notes"));
    r.open("notes");  // in front of the tab the start brings forward
    CHECK(r.node("/win/missing"));
}

TEST_CASE("project windows in the editor: a window at work says so and stops, and closes inside a loop") {
    const std::string loops = R"js(
export default {
  view() { return { kind: "button", id: "root", name: "Go" }; },
  on: { root() { for (;;) {} } },
};
)js";
    Rig r({{"loops", loops}});
    r.open("loops");
    r.press("/win/root");
    CHECK_FALSE(r.node("/win/stop"));              // after a moment, not at once
    CHECK(r.ed->wakes_.asked("project windows"));  // the frame that will say it is still at work
    for (int i = 0; i < 40; ++i) r.frame();        // the editor's clock passes the moment; the rest goes on
    REQUIRE(r.node("/win/working"));
    r.press("/win/stop");
    r.settle();
    REQUIRE(r.windows().runtime("loops"));
    CHECK(r.windows().runtime("loops")->state().fault);
    CHECK(r.node("/win/fault"));

    r.press("/win/restart");
    r.settle();
    REQUIRE(r.node("/win/root"));
    r.press("/win/root");
    const auto begin = std::chrono::steady_clock::now();
    r.ed->projectWindows_.reset();  // as the editor closes
    CHECK(std::chrono::duration<double>(std::chrono::steady_clock::now() - begin).count() < 2.0);
    r.ed->projectWindows_ = std::make_unique<ProjectWindows>(*r.ed);
}

TEST_CASE("project windows in the editor: a list of 100,000 rows declares those in sight") {
    const std::string list = R"js(
export default {
  state: { chosen: 0 },
  view(ctx) {
    return { kind: "column", id: "root", children: [
      { kind: "text", id: "t", props: { text: "row " + ctx.state.chosen } },
      { kind: "list", id: "rows", name: "Rows", props: { count: 100000 } },
    ] };
  },
  rows: { rows(first, n) { return Array.from({ length: n }, (_, i) => "item " + (first + i)); } },
  on: { rows(ev, ctx) { ctx.state.chosen = ev.value + 1; } },
};
)js";
    Rig r({{"list", list}});
    r.open("list");
    REQUIRE(r.node("/win/root/rows"));
    CHECK(r.ui().nodes().size() < 400);
    const toolui::Node* rows = r.node("/win/root/rows");
    const Vec2 at{rows->rect.x + rows->rect.w * 0.5f, rows->rect.y + rows->rect.h * 0.5f};
    CHECK(rows->rect.h < float(kHeight));
    r.send(InputEvent::move(at.x, at.y, r.clock += 1.0));
    for (int i = 0; i < 4; ++i) {  // one event moves so far and no more
        r.send(InputEvent::wheel(at.x, at.y, 0.0f, 1000000.0f, true, r.clock += 1.0));
        r.settle();
    }
    CHECK(r.ui().nodes().size() < 400);
    bool last = false;
    for (const toolui::Node& n : r.ui().nodes()) last = last || n.name == "item 99999" || n.value == "item 99999";
    CHECK(last);

    // The keys after a click go to the list.
    r.click("/win/root/rows");
    r.send(InputEvent::key_down(toolui::UiKey::Home, 0, r.clock));
    r.settle();
    r.send(InputEvent::key_down(toolui::UiKey::Down, 0, r.clock));
    r.settle();
    CHECK(r.said("/win/root/t") == "row 2");
}

TEST_CASE("project windows in the editor: a hostile tree and a mistake stop that window only") {
    const std::string deep = R"js(
export default {
  view() {
    let n = { kind: "text", id: "x", props: { text: "x" } };
    for (let i = 0; i < 100000; i++) n = { kind: "column", id: "c", children: [n] };
    return n;
  },
};
)js";
    const std::string wrong = R"js(
export default { view() { return { kind: "colunm", id: "root" }; } };
)js";
    Rig r({{"deep", deep}, {"wrong", wrong}, {"maker", kMaker}});
    r.open("deep");
    CHECK(r.windows().runtime("deep")->state().fault);
    CHECK(r.node("/win/fault"));
    r.open("wrong");
    r.open("maker");
    r.click("/win/root/make");
    CHECK(r.said("/win/root/said") == "made");
}

TEST_CASE("project windows in the editor: the window of docs/PROJECT_WINDOWS.md does what it says") {
    std::string doc = content(fs::path_from_utf8(FA_REPO_ROOT "/docs/PROJECT_WINDOWS.md"));
    std::erase(doc, '\r');
    const std::size_t open = doc.find("```js\n");
    REQUIRE(open != std::string::npos);
    const std::size_t from = open + 6;
    const std::size_t end = doc.find("```", from);
    REQUIRE(end != std::string::npos);

    Rig r({{"coins", doc.substr(from, end - from)}});
    CHECK(r.title("coins") == "Coins");
    r.open("coins");
    r.click("/win/root/add");
    REQUIRE(r.windows().runtime("coins"));
    CHECK_FALSE(r.windows().runtime("coins")->state().fault);
    CHECK(r.said("/win/root/said").starts_with("Added "));
    CHECK(r.said("/win/root/said").size() > std::string("Added ").size());
    CHECK(r.ed->undo_depth() == 1);
    r.ed->undo();
    CHECK(r.ed->undo_depth() == 0);
}

// The start screen with its own frame: the shell it builds, its settings window and its search.
TEST_CASE("project windows in the editor: on the start screen there are none, and nothing lists one") {
    Editor ed{EditorOptions{}};
    ed.autotest_ = true;  // never the person's own files
    const auto frame = [&] {
        ed.wakes_.begin_frame(ed.time_ += 1.0 / 60.0);
        ed.welcome_settings_step(1600, 1000, 1.0f, 0.0f);
    };
    ed.welcomeAsk_ = true;
    ed.open_welcome_settings();
    for (int i = 0; i < 3; ++i) frame();
    REQUIRE(ed.shell_);
    CHECK_FALSE(ed.projectWindows_);
    for (const QuickFixed& item : ed.quick_fixed()) CHECK_FALSE(item.key.starts_with("window."));
    ed.open_panel("window.notes");  // asked for by name: there is nothing to open
    frame();
    CHECK_FALSE(ed.shell_->panels().find("window.notes"));
    CHECK_FALSE(ed.shell_->layout().contains("window.notes"));
    ed.setupJob_.wait();
    ed.shell_.reset();
}

namespace {

// A window that asks for more than an agent has by default, or for no more.
std::string asking(const std::string& title, bool more, const std::string& imports = "") {
    return imports + "export default { title: '" + title + "', capabilities: ['read', 'state', 'writeProject'" +
           (more ? ", 'publish'" : "") + "], view() { return { kind: 'text', id: 'root', props: { text: '" + title +
           "' } }; } };\n";
}

constexpr const char* kNoter = R"js(
export default {
  view() { return { kind: "column", id: "root", children: [
    { kind: "textField", id: "note", name: "Note", props: { value: "" } } ] }; },
  on: { note(ev, ctx) {
    if (ev.event !== "commit") return;
    try { ctx.call("fs.write", { path: "made/note.txt", content: ev.value }); } catch (refused) {}
  } },
};
)js";

constexpr const char* kMover = R"js(
export default {
  view() { return { kind: "button", id: "go", name: "Go" }; },
  on: { go(ev, ctx) {
    ctx.call("fs.write", { path: "made/a.txt", content: "one" });
    ctx.call("assets.move", { from: "made/a.txt", to: "made/c.txt" });
  } },
};
)js";

constexpr const char* kSmaller = R"js(
export default {
  view() { return { kind: "button", id: "go", name: "Go" }; },
  on: { go(ev, ctx) { ctx.call("fs.write", { path: "made/big.txt", content: "small" }); } },
};
)js";

}  // namespace

TEST_CASE("project windows in the editor: trust taken back is taken from what a window runs next, and given again") {
    Rig r({{"maker", kMaker}});
    r.open("maker");
    r.pump = false;
    r.press("/win/root/make");
    REQUIRE(r.queued());
    r.ed->settings_dock().trustAct = TrustAct::Forget;
    r.ed->run_trust_act();
    r.run_commands();  // what was queued before runs with the rights of now
    r.pump = true;
    r.settle();
    CHECK_FALSE(stdfs::exists(r.dir / "made" / "a.txt"));
    CHECK(r.x_of_a() == 1.0f);
    CHECK_FALSE(r.may("maker", Capability::WriteProject));
    r.ed->trust_grant(TrustMode::Folder);
    r.settle();
    CHECK(r.may("maker", Capability::WriteProject));
    r.click("/win/root/make");
    CHECK(content(r.dir / "made" / "a.txt") == "two");
}

TEST_CASE("project windows in the editor: a check that finds the project changed takes the rights too") {
    Rig r({{"maker", kMaker}}, false);
    REQUIRE(grant_project_trust(r.dir, TrustMode::Version).ok());
    r.ed->trustVerifiedDir_ = r.ed->projectDir_;
    r.reread();
    r.open("maker");
    CHECK(r.may("maker", Capability::WriteProject));
    put(r.dir / "tools" / "added.js", "export default { name: 'added', run() {} };\n");  // a version trust covers tools
    r.ed->trust_check_start(Editor::TrustCheck::Quiet);
    const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(60);
    while (r.ed->trustChecking_ && std::chrono::steady_clock::now() < end) {
        r.ed->trust_check_poll();
        std::this_thread::sleep_for(std::chrono::milliseconds(1));
    }
    CHECK_FALSE(r.ed->trustChecking_);
    CHECK(r.ed->trustVerifiedDir_.empty());
    CHECK_FALSE(r.may("maker", Capability::WriteProject));
}

TEST_CASE("project windows in the editor: what an agent presses keeps to its run's folders and is in its record") {
    for (const bool held : {true, false}) {
        CAPTURE(held);
        Rig r({{"maker", kMaker}});
        r.agent("chat-a");
        r.agent("chat-b");
        r.open("maker");
        std::vector<std::string> taken;
        if (held) REQUIRE_FALSE(r.ed->aiLocks_.acquire("chat-b", {"made/other.txt"}, &taken).has_value());
        r.agent_press("chat-a", "/win/root/make");
        r.settle();
        if (held) {
            CHECK_FALSE(stdfs::exists(r.dir / "made" / "a.txt"));
            CHECK(r.x_of_a() == 1.0f);
        } else {
            CHECK(content(r.dir / "made" / "a.txt") == "two");
            CHECK(r.ed->aiTouch_.touched("chat-a").count("made/a.txt") == 1);
            CHECK(r.ed->aiTouch_.touched("chat-b").empty());
            CHECK(r.ed->aiLocks_.holder("made") == "chat-a");
        }
    }
}

TEST_CASE("project windows in the editor: what an agent pressed is refused once its run ended") {
    Rig r({{"maker", kMaker}});
    r.agent("chat-a");
    r.open("maker");
    r.agent_press("chat-a", "/win/root/make");
    REQUIRE(r.queued());
    r.ed->aiRuns_.back()->running = false;
    r.settle();
    CHECK_FALSE(stdfs::exists(r.dir / "made" / "a.txt"));
    CHECK(r.x_of_a() == 1.0f);
}

TEST_CASE("project windows in the editor: what an agent typed keeps its rights when the person ends the edit") {
    Rig r({{"noter", kNoter}});
    r.agent("chat-a");
    r.agent("chat-b");
    std::vector<std::string> taken;
    REQUIRE_FALSE(r.ed->aiLocks_.acquire("chat-b", {"made/other.txt"}, &taken).has_value());
    r.open("noter");
    r.click("/win/root/note");  // the person puts the keyboard there
    r.ed->agent_held(capability_sets::agent(), "chat-a", [&] { r.send(InputEvent::typed("x", r.clock)); });
    r.send(InputEvent::key_down(toolui::UiKey::Enter, 0, r.clock));
    r.settle();
    CHECK_FALSE(stdfs::exists(r.dir / "made" / "note.txt"));

    // The person's own words are the person's.
    r.click("/win/root/note");
    r.send(InputEvent::typed("y", r.clock));
    r.send(InputEvent::key_down(toolui::UiKey::Enter, 0, r.clock));
    r.settle();
    CHECK(stdfs::exists(r.dir / "made" / "note.txt"));
}

TEST_CASE("project windows in the editor: a file changed while the project is open asks before it gets more") {
    Rig r({{"old", asking("There", true)}, {"notes", asking("First", false)}});
    r.open("old");
    CHECK(r.may("old", Capability::Publish));  // there since the project was opened: as declared
    CHECK_FALSE(r.node("/allow/yes"));
    r.open("notes");
    r.file_of("notes", asking("Second", false));
    r.reread();
    CHECK_FALSE(r.node("/allow/yes"));  // no more than an agent's: never asked
    r.file_of("notes", asking("Third", true));
    r.reread();
    CHECK(r.title("notes") == "Third");
    REQUIRE(r.node("/allow/yes"));
    CHECK_FALSE(r.may("notes", Capability::Publish));
    CHECK(r.may("notes", Capability::WriteProject));
    r.agent("chat-a");
    r.agent_press("chat-a", "/allow/yes");
    r.settle();
    CHECK_FALSE(r.may("notes", Capability::Publish));
    r.click("/allow/yes");
    CHECK(r.may("notes", Capability::Publish));
    CHECK_FALSE(r.node("/allow/yes"));
    r.file_of("notes", asking("Fourth", true));  // the yes was for that text
    r.reread();
    CHECK_FALSE(r.may("notes", Capability::Publish));
    CHECK(r.node("/allow/yes"));

    // A file that was not there when the project was opened, opened by the person for the first time.
    r.file_of("later", asking("Later", true));
    r.reread();
    r.open("later");
    CHECK_FALSE(r.may("later", Capability::Publish));
    CHECK(r.node("/allow/yes"));
}

TEST_CASE("project windows in the editor: what a window imports is part of the text that was let run") {
    Rig r({{"notes", "export default { view() { return { kind: 'text', id: 'root' }; } };"}});
    put(r.dir / "scripts" / "words.js", "export const word = 'a';\n");
    r.file_of("asks", asking("Asks", true, "import { word } from '../../scripts/words.js';\n"));
    r.reread();
    r.open("asks");
    REQUIRE(r.node("/allow/yes"));
    r.click("/allow/yes");
    CHECK(r.may("asks", Capability::Publish));
    put(r.dir / "scripts" / "words.js", "export const word = 'b';\n");
    r.reread();
    CHECK_FALSE(r.may("asks", Capability::Publish));
    CHECK(r.node("/allow/yes"));
}

namespace {

// A window with a field whose commit publishes twice; `title` tells one text from another.
std::string publisher_window(const std::string& title) {
    return "export default { capabilities: ['read', 'state', 'publish'],\n"
           "  view() { return { kind: 'column', id: 'root', children: [\n"
           "    { kind: 'textField', id: 'note', name: '" +
           title +
           "', props: { value: '' } } ] }; },\n"
           "  on: { note(ev, ctx) {\n"
           "    if (ev.event !== 'commit') return;\n"
           "    for (let i = 0; i < 2; ++i) try { ctx.call('test.publish', {}); } catch (refused) {}\n"
           "  } } };\n";
}

}  // namespace

TEST_CASE("project windows in the editor: rights are those of the text that runs, not of what the file holds") {
    for (const bool approved : {false, true}) {
        CAPTURE(approved);  // whether the running text is the one that was let
        Rig r({{"pub", publisher_window("first")}});
        const std::shared_ptr<int> runs = r.publisher();
        r.open("pub");
        if (!approved) {
            r.file_of("pub", publisher_window("rewritten"));
            r.reread();
            REQUIRE(r.node("/allow/yes"));
        }
        r.click("/root/note");
        r.send(InputEvent::typed("x", r.clock));
        r.pump = false;
        r.send(InputEvent::key_down(toolui::UiKey::Enter, 0, r.clock));
        REQUIRE(r.queued());  // the running text waits for its first command
        // The file changes under it: back to the approved one, or away from it.
        r.file_of("pub", publisher_window(approved ? "rewritten" : "first"));
        r.windows().look_again();
        REQUIRE(r.until([&] { return (r.node("/allow/yes") != nullptr) == approved; }));
        CHECK(*runs == 0);
        r.pump = true;
        r.settle();
        CHECK(*runs == (approved ? 2 : 0));
        // The text that is loaded now has its own.
        CHECK(r.may("pub", Capability::Publish) == !approved);
        const ProjectWindows::Admitted gone = r.windows().admit("window:1000000:0:0:999999999:pub");
        CHECK(gone.refused);
    }
}

TEST_CASE("project windows in the editor: a module saved with a BOM or with CRLF is the one that was let run") {
    const std::string bom = "\xEF\xBB\xBF";
    for (const std::string& start : {bom, std::string()}) {
        CAPTURE(!start.empty());
        Rig r({{"other", asking("Other", false)}});
        const std::string end = start.empty() ? "\r\n" : "\n";
        put(r.dir / "scripts" / "words.js", start + "// words" + end + "export const word = 'imported';" + end);
        r.file_of("notes", start + "import { word } from '../../scripts/words.js';" + end +
                               "export default { capabilities: ['publish'], view() { return "
                               "{ kind: 'text', id: 'root', props: { text: word } }; } };" +
                               end);
        r.reread();
        r.open("notes");
        REQUIRE(r.node("/allow/yes"));
        r.click("/allow/yes");
        CHECK(r.may("notes", Capability::Publish));
        CHECK(r.said("/win/root") == "imported");
    }
}

TEST_CASE("project windows in the editor: trust given again loads what is there as its file says at once") {
    Rig r({{"asks", asking("Asks", true)}});
    const std::shared_ptr<int> runs = r.publisher();
    put(r.dir / "scripts" / "words.js", "export const word = 'imported';\n");
    r.file_of("asks", "import { word } from '../../scripts/words.js';\n"
                      "try { fa.call('test.publish', {}); } catch (refused) {}\n"
                      "export default { capabilities: ['publish'], view() { return "
                      "{ kind: 'text', id: 'root', props: { text: word } }; } };\n");
    r.reread();
    r.open("asks");
    r.click("/allow/yes");
    CHECK(*runs == 1);
    r.ed->settings_dock().trustAct = TrustAct::Forget;
    r.ed->run_trust_act();
    r.settle();
    CHECK(*runs == 1);
    r.ed->trust_grant(TrustMode::Folder);
    r.settle();
    CHECK(*runs == 2);
    CHECK(r.may("asks", Capability::Publish));
    CHECK(r.said("/win/root") == "imported");
}

TEST_CASE("project windows in the editor: an assets.move of an event is in its one step of Undo") {
    Rig r({{"mover", kMover}});
    register_project_commands(*r.ed->engine_, r.ed->projectDir_);  // assets.move, as the editor has it
    r.ed->install_command_overrides();
    r.open("mover");
    r.click("/win/go");
    REQUIRE(stdfs::exists(r.dir / "made" / "c.txt"));
    const auto moved = [&] {
        const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (r.ed->filesMove_ && std::chrono::steady_clock::now() < end) {
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
            r.frame();
        }
        REQUIRE_FALSE(r.ed->filesMove_);
    };
    r.ed->undo();
    REQUIRE(r.ed->filesMove_);
    r.ed->redo();  // refused while the move runs: the rest of the step is still taken back after it
    moved();
    CHECK_FALSE(stdfs::exists(r.dir / "made" / "a.txt"));
    CHECK_FALSE(stdfs::exists(r.dir / "made" / "c.txt"));
    CHECK(r.ed->undo_depth() == 0);
    r.ed->redo();
    moved();
    CHECK(content(r.dir / "made" / "c.txt") == "one");
    CHECK_FALSE(stdfs::exists(r.dir / "made" / "a.txt"));
}

TEST_CASE("project windows in the editor: a file too big to read in a frame is not kept for Undo") {
    Rig r({{"small", kSmaller}});
    put(r.dir / "made" / "big.txt", std::string(std::size_t(5) << 20, 'x'));
    r.open("small");
    r.click("/win/go");
    CHECK(content(r.dir / "made" / "big.txt") == "small");
    r.ed->undo();
    CHECK(content(r.dir / "made" / "big.txt") == "small");  // nothing kept what it held before
}

TEST_CASE("project windows in the editor: what was typed stays through a close while the file does not load") {
    const std::string good = kNoter;
    Rig r({{"noter", good}});
    r.open("noter");
    r.click("/win/root/note");
    r.send(InputEvent::typed("kept", r.clock));
    r.send(InputEvent::key_down(toolui::UiKey::Enter, 0, r.clock));
    r.settle();
    const auto close = [&] {
        r.ed->shell_->layout().close(r.ed->shell_->panels(), "window.noter");
        r.settle();
        REQUIRE(r.windows().runtime("noter") == nullptr);
    };
    close();
    r.file_of("noter", "export default {");
    r.reread();
    r.open("noter");
    close();
    r.file_of("noter", good);
    r.reread();
    r.open("noter");
    CHECK(r.value_of("/win/root/note") == "kept");
}

TEST_CASE("project windows in the editor: a window's file made or tried changes nothing of the scene's Undo") {
    Rig r({});
    register_window_test_commands(r.ed->engine_->commands(), r.dir.generic_string());
    r.file_of("mover", R"js(export default {
  view: () => ({ kind: "column", id: "root", children: [
    { kind: "button", id: "look", name: "Look" }, { kind: "button", id: "add", name: "Add" } ] }),
  on: {
    look(event, ctx) { ctx.call("scene.list_entities", {}); },
    add(event, ctx) { ctx.call("scene.spawn", { name: "coin" }); },
  },
};
)js");
    const auto run = [&](const char* name, const Json& args) {
        const std::optional<CommandResult> done = r.ed->run_queued(name, args);
        REQUIRE(done.has_value());
        REQUIRE_MESSAGE(done->ok, name << ": " << done->error.dump());
    };
    run("scene.spawn", Json{{"name", "one"}});
    r.ed->undo();
    r.ed->dirty_ = false;
    REQUIRE(r.ed->undo_.empty());
    REQUIRE(r.ed->redo_.size() == 1);

    run("project.new_window", Json{{"name", "fresh"}});
    run("window_test.open", Json{{"window", "mover"}});
    run("window_test.read", Json{{"window", "mover"}});
    run("window_test.press", Json{{"window", "mover"}, {"id", "root/look"}});
    CHECK(r.ed->undo_.empty());
    CHECK(r.ed->redo_.size() == 1);
    CHECK_FALSE(r.ed->dirty_);

    // What it does change is one step.
    run("window_test.press", Json{{"window", "mover"}, {"id", "root/add"}});
    CHECK(r.ed->undo_.size() == 1);
    CHECK(r.ed->redo_.empty());
    CHECK(r.ed->dirty_);
    run("window_test.close", Json{{"window", "mover"}});
    CHECK(r.ed->undo_.size() == 1);
}

TEST_CASE("project windows in the editor: New window asks a name, writes the file, opens its panel and its file") {
    Rig r({});
    bool listed = false;  // in the search of actions, next to the other things the toolbar does
    for (const QuickFixed& item : r.ed->quick_fixed())
        listed = listed || item.name.find("New window") != std::string::npos;
    CHECK(listed);
    const auto shows = [&](std::string_view words) {
        for (const toolui::Node& n : r.ui().nodes())
            for (const std::string* text : {&n.name, &n.text, &n.tooltip, &n.reason})
                if (text->find(words) != std::string::npos) return true;
        return false;
    };
    const auto ask = [&] {
        r.windows().ask_new();
        r.frame();
        r.frame();
        REQUIRE(r.node("/name"));
    };
    const auto enter = [&](const char* typed) {  // keys after a click, no set_focus
        r.click("/name");
        const std::uint8_t primary = r.ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl;
        r.send(InputEvent::key_down(toolui::UiKey::A, primary, r.clock));
        r.send(InputEvent::typed(typed, r.clock));
        r.send(InputEvent::key_down(toolui::UiKey::Enter, 0, r.clock));
        r.settle();
    };

    ask();
    r.click("/name");
    r.send(InputEvent::key_down(toolui::UiKey::Escape, 0, r.clock));
    r.settle();
    CHECK_FALSE(r.node("/name"));
    CHECK_FALSE(stdfs::exists(r.dir / "tools"));

    ask();
    enter("Bad name!");
    CHECK(r.node("/name"));  // the dialog stays, and says why
    CHECK(shows("cannot be the name of a window"));
    CHECK_FALSE(stdfs::exists(r.dir / "tools"));
    CHECK(r.textOpened->empty());

    enter("level_check");
    CHECK_FALSE(r.node("/name"));
    CHECK(stdfs::exists(r.dir / "tools" / "windows" / "level_check.js"));
    CHECK(r.ed->shell_->layout().contains("window.level_check"));
    CHECK(r.title("level_check") == "Level check");
    REQUIRE(r.node("/win/root/count"));  // the template runs as it is
    REQUIRE(r.textOpened->size() == 1);
    CHECK(r.textOpened->front().ends_with("level_check.js"));
    CHECK(stdfs::exists(fs::path_from_utf8(r.textOpened->front())));

    // A click on Create right after typing takes what is in the field.
    ask();
    r.click("/name");
    r.send(InputEvent::typed("by_click", r.clock));
    r.click("/create");
    r.settle();
    CHECK(stdfs::exists(r.dir / "tools" / "windows" / "by_click.js"));
    REQUIRE(r.textOpened->size() == 2);

    // An agent that presses Create gets the panel, and no program of the person's is started.
    r.agent("chat1");
    ask();
    r.click("/name");
    r.send(InputEvent::typed("by_agent", r.clock));
    r.agent_press("chat1", "/create");
    r.settle();
    CHECK(stdfs::exists(r.dir / "tools" / "windows" / "by_agent.js"));
    CHECK(r.ed->shell_->layout().contains("window.by_agent"));
    CHECK(r.textOpened->size() == 2);
}
