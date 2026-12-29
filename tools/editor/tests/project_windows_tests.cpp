// The windows a project makes in the editor (project_windows.h): panels of the dock, their events, their commands and
// Undo, trust, the files that come and go. No window: the editor's frames are run by hand. The JavaScript itself is
// project_windows_runtime_tests.cpp.
#include <doctest.h>
#include <imgui.h>

#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <string>
#include <thread>
#include <vector>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/project_trust.h"
#include "fa_test_paths.h"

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
    ImGuiContext* imgui = nullptr;
    double clock = 1.0;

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
        ed->projectDir_ = dir.generic_string();
        if (trusted) {
            REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
            ed->trustVerifiedDir_ = ed->projectDir_;
        }
        imgui = ImGui::CreateContext();
        start();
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
        auto flags = ed->panel_flags();
        ed->shell_->sync(flags);
        ed->projectWindows_->frame();
        ed->shell_->begin(kWidth, kHeight, 1.0f, 0.0f);
        ed->shell_->declare_dock();
        ed->shell_->end(flags);
        ed->projectWindows_->events();
        ed->queue_.pump([this](const std::string& name, const Json& args) { return ed->run_queued(name, args); }, 10.0);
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

// What the frame's start makes of it (Editor::build_shell) needs a project: the start screen has no windows and the
// list of panels none of them.
TEST_CASE("project windows in the editor: on the start screen there are none") {
    Editor ed{EditorOptions{}};
    CHECK_FALSE(ed.projectWindows_);
}
