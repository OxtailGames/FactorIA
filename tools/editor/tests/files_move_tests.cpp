// Renaming and moving files in the editor: what the command does there (the open scene follows, one undo step, unsaved
// documents refuse) and the Files panel's F2, drag and confirmation. No window: the editor's frames are driven by hand.
#include <algorithm>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <functional>
#include <future>
#include <memory>
#include <random>
#include <sstream>
#include <string>
#include <thread>

#include "ai_runs.h"
#include "doctest.h"
#include "editor_internal.h"
#include "fa/runtime/engine.h"
#include "fa/toolui/widgets/lists.h"
#include "files_rows.h"
#include "imgui.h"

using namespace fa;
using namespace fa::editor;

namespace {

namespace stdfs = std::filesystem;
using toolui::InputEvent;
using toolui::UiKey;

struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    ImGuiContext* imgui = nullptr;  // the panel takes the keyboard from ImGui's windows

    Rig() {
        dir = stdfs::temp_directory_path() / ("fa_files_move_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        stdfs::create_directories(dir / "scripts");
        stdfs::create_directories(dir / "assets");
        stdfs::create_directories(dir / "art");
        write("factoria.json", R"({"format":"factoria.project/1","name":"Move","id":"com.example.move",)"
                               R"("mainScene":"scenes/main.scene.json"})");
        write("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[{"id":"radio","components":)"
                                        R"({"AudioSource":{"clip":"assets/a.wav"}}}]})");
        write("scripts/play.js", "const clip = \"assets/a.wav\";\n");
        write("assets/a.wav", "a");
        write("assets/b.wav", "b");
        write("art/keep.txt", "k");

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
        ed->projectDir_ = dir.generic_string();
        register_asset_move_command(ed->engine_->commands(), ed->projectDir_);
        ed->install_command_overrides();
        REQUIRE(ed->engine_->commands().call("scene.load", Json{{"path", "scenes/main.scene.json"}}).ok);
        ed->sync_scene_path();
        imgui = ImGui::CreateContext();
        ed->shell_ = std::make_unique<Shell>(dir / ".factoria" / "layout.json", dir / ".factoria" / "imgui.ini",
                                             [](std::size_t) {});
    }
    ~Rig() {
        ed->filesMove_.reset();
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        ImGui::DestroyContext(imgui);
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }

    void write(const char* path, const std::string& text) { std::ofstream(dir / path, std::ios::binary) << text; }
    std::string read(const char* path) const {
        std::ifstream in(dir / path, std::ios::binary);
        std::ostringstream out;
        out << in.rdbuf();
        return out.str();
    }
    bool exists(const char* path) const { return stdfs::exists(dir / path); }
    std::string clip() const { return ed->world().get<AudioSource>(ed->world().find("radio"))->clip; }

    toolui::Ui& ui() { return ed->shell_->ui(); }
    void frame() {
        ed->projBrowser_.wanted = true;  // as while the panel is in front: it reads the project when something changed
        ed->poll_files();
        ed->projBrowser_.windowFocused = true;  // the dock is not built here: the panel was not "just come back to"
        ed->shell_->begin(1000, 700, 1.0f, 0.0f);
        ui().column("area", toolui::Layout{.minHeight = 0.0f, .grow = 1.0f});
        ed->declare_files_panel();
        ui().close();
        ed->declare_files_dialogs();
        ui().end();
    }
    bool until(const std::function<bool()>& done) {
        for (int i = 0; i < 5000; ++i) {
            frame();
            if (done()) return true;
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
        }
        return false;
    }
    bool settled() {
        return until([this] { return !ed->files_busy() && !ed->projBrowser_.stale && ed->projBrowser_.scanned; });
    }

    // The middle of the node whose id ends with `tail`; fails the test when there is none.
    Vec2 at(const std::string& tail) {
        for (const toolui::Node& n : ui().nodes())
            if (std::string_view(n.id).ends_with(tail) && n.rect.w > 0.0f)
                return Vec2{n.rect.x + n.rect.w * 0.5f, n.rect.y + n.rect.h * 0.5f};
        FAIL("no node ends with " << tail);
        return {};
    }
    bool has(const std::string& tail) {
        for (const toolui::Node& n : ui().nodes())
            if (std::string_view(n.id).ends_with(tail)) return true;
        return false;
    }
    Vec2 file(const std::string& key) { return at(toolui::view_row_id("/grid", key)); }
    Vec2 folder(const std::string& key) { return at(toolui::view_row_id("/folders", key)); }
    void click(Vec2 p) {
        ui().feed(InputEvent::move(p.x, p.y));
        ui().feed(InputEvent::down(p.x, p.y));
        ui().feed(InputEvent::up(p.x, p.y));
        frame();
        frame();
    }
    void press(UiKey key, std::uint8_t modifiers = 0) {
        ui().feed(InputEvent::key_down(key, modifiers));
        frame();
        frame();
    }
    void type(const std::string& text) {
        ui().feed(InputEvent::typed(text));
        frame();
    }
    void drag(Vec2 from, Vec2 to) {
        ui().feed(InputEvent::move(from.x, from.y));
        ui().feed(InputEvent::down(from.x, from.y));
        frame();
        ui().feed(InputEvent::move(to.x, to.y));
        frame();
        ui().feed(InputEvent::up(to.x, to.y));
        frame();
    }
    std::uint8_t mod() { return ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl; }
    // The panel on the folder "assets", read and drawn.
    void open_assets() {
        REQUIRE(until([this] { return ed->projBrowser_.scanned; }));
        ed->projBrowser_.query.folder = "assets";
        frame();
        frame();
    }
};

}  // namespace

TEST_CASE("files move: what the panel refuses as a name, and what a drop asks to move") {
    ProjectBrowser pb;
    for (const char* path : {"assets/a.wav", "assets/b.wav", "assets/hero.anim.json"}) {
        BrowserFile f;
        f.path = path;
        pb.listing.files.push_back(f);
    }
    pb.names = path_names(pb.listing, pb.folders);
    const auto problem = [&](const char* value) { return !rename_problem(pb, "assets/a.wav", false, value).empty(); };
    CHECK_FALSE(problem("a.wav"));  // as it was
    CHECK_FALSE(problem("A.wav"));  // only the case
    CHECK_FALSE(problem("c.wav"));
    CHECK_FALSE(problem("c.WAV"));
    for (const char* bad : {"", "x/y.wav", "x\\y.wav", "a?.wav", ".c.wav", "c.wav.", "c.wav ", "B.wav", "c.ogg", "c"})
        CHECK_MESSAGE(problem(bad), bad);
    CHECK(stem_bytes("hero.anim.json") == 4);
    CHECK(stem_bytes("a.wav") == 1);
    CHECK(stem_bytes("LICENSE") == 0);

    CHECK_FALSE(move_into_args({"assets"}, "assets"));        // onto itself
    CHECK_FALSE(move_into_args({"assets"}, "assets/deep"));   // into its child
    CHECK_FALSE(move_into_args({"assets/a.wav"}, "assets"));  // there already
    CHECK(*move_into_args({"assets/a.wav", "art/c.wav"}, "art") == Json{{"from", "assets/a.wav"}, {"to", "art/a.wav"}});
    CHECK(*move_into_args({"art/c.wav"}, "") == Json{{"from", "art/c.wav"}, {"to", "c.wav"}});
}

TEST_CASE("files move: the open scene follows, one undo step takes it back and redo moves it again") {
    Rig r;
    std::string err;
    const Json args{{"from", "assets/a.wav"}, {"to", "art/hero.wav"}};
    const CommandResult done = r.ed->edit_command("test:move", "assets.move", args, &err);
    REQUIRE_MESSAGE(done.ok, err);
    CHECK(r.exists("art/hero.wav"));
    CHECK_FALSE(r.exists("assets/a.wav"));
    CHECK(r.clip() == "art/hero.wav");
    CHECK(r.read("scenes/main.scene.json").find("art/hero.wav") != std::string::npos);
    CHECK_FALSE(r.ed->dirty());
    CHECK(r.ed->undo_depth() == 1);

    // What a chat's run notes as its own, for its Revert: every file the move wrote or renamed; a dry run, none.
    const auto noted = [&](const Json& a, const Json& result) {
        return command_touched_files("assets.move", a, result, false, false, "", r.ed->projectDir_, nullptr);
    };
    const std::vector<std::string> files = noted(args, done.result);
    for (const char* path : {"assets/a.wav", "art/hero.wav", "scenes/main.scene.json", "scripts/play.js"})
        CHECK_MESSAGE(std::find(files.begin(), files.end(), path) != files.end(), path);
    Json dry = args;
    dry["dryRun"] = true;
    CHECK(noted(dry, Json::object()).empty());

    r.ed->undo();  // on a job, like every move
    REQUIRE(r.until([&] { return !r.ed->filesMove_; }));
    CHECK(r.exists("assets/a.wav"));
    CHECK_FALSE(r.exists("art/hero.wav"));
    CHECK(r.clip() == "assets/a.wav");
    CHECK(r.read("scripts/play.js") == "const clip = \"assets/a.wav\";\n");
    CHECK(r.ed->undo_depth() == 0);
    CHECK(r.ed->redo_depth() == 1);
    CHECK_FALSE(r.ed->dirty());

    r.ed->redo();
    REQUIRE(r.until([&] { return !r.ed->filesMove_; }));
    CHECK(r.exists("art/hero.wav"));
    CHECK(r.clip() == "art/hero.wav");
    CHECK(r.ed->undo_depth() == 1);
    CHECK(r.ed->redo_depth() == 0);

    // The scene itself: the editor's own path goes with it.
    REQUIRE_MESSAGE(r.ed->edit_command("test:move", "assets.move",
                                       Json{{"from", "scenes/main.scene.json"}, {"to", "scenes/first.scene.json"}},
                                       &err)
                        .ok,
                    err);
    CHECK(r.ed->scenePath_ == "scenes/first.scene.json");
    CHECK(r.ed->world().scene_path() == "scenes/first.scene.json");
    r.ed->sync_scene_path();
    CHECK(r.ed->undo_depth() == 2);  // the steps stay: it is the same scene
}

TEST_CASE("files move: unsaved changes in a document it must rewrite refuse it, and a dry run writes nothing") {
    Rig r;
    std::string err;
    const Json args{{"from", "assets/a.wav"}, {"to", "assets/hero.wav"}};
    Json dry = args;
    dry["dryRun"] = true;
    REQUIRE_MESSAGE(r.ed->edit_command("test:move", "assets.move", dry, &err).ok, err);
    CHECK(r.exists("assets/a.wav"));
    CHECK(r.ed->undo_depth() == 0);

    r.ed->dirty_ = true;
    const CommandResult refused = r.ed->engine_->commands().call("assets.move", args);
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.value("code", "") == "unsaved_changes");
    CHECK(r.exists("assets/a.wav"));
    CHECK(r.clip() == "assets/a.wav");
    // A file the scene does not name moves; the scene keeps its mark.
    CHECK(r.ed->engine_->commands().call("assets.move", Json{{"from", "assets/b.wav"}, {"to", "art/b.wav"}}).ok);
    CHECK(r.ed->dirty());
    r.ed->dirty_ = false;
}

TEST_CASE("files move: F2 renames the file, asks when more than one other file changes and keeps it selected") {
    Rig r;
    r.open_assets();
    r.click(r.file("assets/a.wav"));
    CHECK(r.ed->projBrowser_.selected == "assets/a.wav");

    // Escape leaves the name as it was.
    r.press(UiKey::F2);
    r.type("other");
    r.press(UiKey::Escape);
    CHECK_FALSE(r.ed->filesMove_);
    CHECK(r.exists("assets/a.wav"));

    // A name that is taken stays in the field and nothing moves.
    r.press(UiKey::F2);
    r.type("b");  // over the stem: "b.wav"
    r.press(UiKey::Enter);
    CHECK_FALSE(r.ed->filesMove_);
    CHECK(r.exists("assets/a.wav"));
    r.press(UiKey::Escape);

    // The scene and the script name it: the panel asks. Cancel writes nothing.
    r.press(UiKey::F2);
    r.type("hero");
    r.press(UiKey::Enter);
    REQUIRE(r.until([&] { return r.has("/buttons/move"); }));
    CHECK(r.ed->files_move_question() == 2);
    CHECK(r.exists("assets/a.wav"));
    r.click(r.at("/buttons/cancel"));
    CHECK_FALSE(r.ed->filesMove_);
    CHECK(r.exists("assets/a.wav"));
    CHECK_FALSE(r.exists("assets/hero.wav"));

    r.frame();
    r.click(r.file("assets/a.wav"));
    r.ed->rename_menu_item("assets/a.wav", false).action();
    r.frame();
    r.frame();
    r.type("hero");
    r.press(UiKey::Enter);
    REQUIRE(r.until([&] { return r.has("/buttons/move"); }));
    r.click(r.at("/buttons/move"));
    REQUIRE(r.until([&] { return !r.ed->filesMove_; }));
    CHECK(r.exists("assets/hero.wav"));
    CHECK_FALSE(r.exists("assets/a.wav"));
    CHECK(r.clip() == "assets/hero.wav");
    CHECK(r.ed->projBrowser_.selected == "assets/hero.wav");
    CHECK(r.ed->undo_depth() == 1);
    REQUIRE(r.settled());
    CHECK(r.has(toolui::view_row_id("/grid", "assets/hero.wav")));
}

TEST_CASE("files move: files and folders dragged onto a folder move there, and one dropped on itself does nothing") {
    Rig r;
    r.open_assets();
    REQUIRE(r.settled());

    // Two files at once. Only the script and the scene name them: more than one file, so it asks.
    r.click(r.file("assets/a.wav"));
    r.press(UiKey::A, r.mod());
    r.drag(r.file("assets/a.wav"), r.folder("art"));
    REQUIRE(r.until([&] { return r.has("/buttons/move"); }));
    r.click(r.at("/buttons/move"));
    REQUIRE(r.until([&] { return !r.ed->filesMove_; }));
    CHECK(r.exists("art/a.wav"));
    CHECK(r.exists("art/b.wav"));
    CHECK(r.clip() == "art/a.wav");
    CHECK(r.ed->projBrowser_.query.folder == "art");  // the panel shows what it moved
    REQUIRE(r.settled());
    CHECK(r.ed->undo_depth() == 1);
    r.ed->undo();
    REQUIRE(r.until([&] { return !r.ed->filesMove_; }));
    CHECK(r.exists("assets/a.wav"));
    CHECK(r.exists("assets/b.wav"));

    // A folder onto itself, then onto another one.
    r.ed->projBrowser_.stale = true;
    REQUIRE(r.settled());
    r.drag(r.folder("art"), r.folder("art"));
    CHECK_FALSE(r.ed->filesMove_);
    r.drag(r.folder("art"), r.folder("scripts"));
    REQUIRE(r.until([&] { return !r.ed->filesMove_; }));
    CHECK(r.exists("scripts/art/keep.txt"));
    CHECK_FALSE(r.exists("art/keep.txt"));

    // F2 on a folder of the tree: nothing else names what is in it, so it does not ask.
    REQUIRE(r.settled());
    r.click(r.folder("scripts/art"));
    r.press(UiKey::F2);
    r.type("pictures");
    r.press(UiKey::Enter);
    REQUIRE(r.until([&] { return !r.ed->filesMove_; }));
    CHECK(r.exists("scripts/pictures/keep.txt"));
    CHECK(r.ed->projBrowser_.query.folder == "scripts/pictures");
}

TEST_CASE("files move: every frame a scene needs to follow a move is asked for") {
    Rig r;
    for (int i = 0; i < 20000; ++i) r.ed->world().add<AudioSource>(r.ed->world().create()).clip = "assets/b.wav";
    REQUIRE(r.settled());
    r.ed->start_files_move(Json{{"from", "scenes/main.scene.json"}, {"to", "scenes/first.scene.json"}});
    int following = 0;
    const bool ended = r.until([&] {
        // The editor's own path moves when the files are written; from there on no job is left to wake the loop.
        if (r.ed->filesMove_ && r.ed->scenePath_ == "scenes/first.scene.json") {
            ++following;
            const auto [at, owner] = r.ed->wakes_.next();
            CHECK(owner != nullptr);
            CHECK(at <= r.ed->time_);
        }
        const bool done = !r.ed->filesMove_;
        r.ed->wakes_.begin_frame(r.ed->time_ += 0.016);
        return done;
    });
    REQUIRE(ended);
    CHECK(following > 0);
}

TEST_CASE("files move: nothing edits or saves from the first moment of an undo, or its step would lose its place") {
    Rig r;
    std::string err;
    REQUIRE_MESSAGE(
        r.ed->edit_command("test:move", "assets.move", Json{{"from", "assets/a.wav"}, {"to", "art/hero.wav"}}, &err).ok,
        err);
    r.ed->undo();
    REQUIRE(r.ed->filesMove_);
    CHECK(r.ed->files_move_writing());
    const CommandResult saved = r.ed->engine_->commands().call("scene.save", Json::object());
    CHECK_FALSE(saved.ok);
    CHECK(saved.error.value("code", "") == "busy");
    REQUIRE(r.until([&] { return !r.ed->filesMove_; }));
    CHECK(r.ed->redo_depth() == 1);

    // A new move only plans at first, and the scene stays free meanwhile.
    r.ed->start_files_move(Json{{"from", "assets/b.wav"}, {"to", "art/b.wav"}});
    REQUIRE(r.ed->filesMove_);
    CHECK_FALSE(r.ed->files_move_writing());
    REQUIRE(r.until([&] { return !r.ed->filesMove_; }));
}

TEST_CASE("files move: an undo refused for a passing reason stays; one whose files are gone is dropped") {
    Rig r;
    std::string err;
    REQUIRE_MESSAGE(
        r.ed->edit_command("test:move", "assets.move", Json{{"from", "assets/a.wav"}, {"to", "art/hero.wav"}}, &err).ok,
        err);
    const auto undo = [&] {
        r.ed->undo();
        REQUIRE(r.until([&] { return !r.ed->filesMove_; }));
    };
    r.ed->dirty_ = true;  // the scene names the file and has changes of its own
    undo();
    CHECK(r.exists("art/hero.wav"));
    CHECK(r.ed->undo_depth() == 1);
    CHECK(r.ed->redo_depth() == 0);
    r.ed->dirty_ = false;
    undo();
    CHECK(r.exists("assets/a.wav"));
    CHECK(r.ed->redo_depth() == 1);

    stdfs::remove(r.dir / "assets" / "a.wav");  // what redo would move
    r.ed->redo();
    REQUIRE(r.until([&] { return !r.ed->filesMove_; }));
    CHECK(r.ed->undo_depth() == 0);
    CHECK(r.ed->redo_depth() == 0);
}

TEST_CASE("files move: an AI's or an MCP client's call is answered when the job ends, and commands wait for it") {
    Rig r;
    const auto run = [r_ = &r](const std::string& name, const Json& args) { return r_->ed->run_queued(name, args); };
    const auto queued = [&](const Json& args) {
        return std::async(std::launch::async, [&r, args] { return r.ed->queue_.call("assets.move", args, nullptr); });
    };
    const auto answer = [&](std::future<CommandResult>& pending) {
        const bool done = r.until([&] {
            if (!r.ed->files_move_running()) r.ed->queue_.pump(run, 10.0);
            return pending.wait_for(std::chrono::seconds(0)) == std::future_status::ready;
        });
        REQUIRE(done);
        return pending.get();
    };
    auto dry = queued(Json{{"from", "assets/a.wav"}, {"to", "art/hero.wav"}, {"dryRun", true}});
    const CommandResult planned = answer(dry);
    REQUIRE_MESSAGE(planned.ok, planned.error.dump());
    CHECK(planned.result.value("dryRun", false));
    CHECK(r.exists("assets/a.wav"));
    CHECK(r.ed->undo_depth() == 0);

    auto moved = queued(Json{{"from", "assets/a.wav"}, {"to", "art/hero.wav"}});
    const CommandResult done = answer(moved);
    REQUIRE_MESSAGE(done.ok, done.error.dump());
    CHECK(done.result["moved"][0].value("to", "") == "art/hero.wav");
    CHECK(r.clip() == "art/hero.wav");
    CHECK(r.ed->undo_depth() == 1);
    CHECK_FALSE(r.ed->filesMove_);

    auto none = queued(Json{{"from", "assets/nothing.wav"}, {"to", "art/x.wav"}});
    const CommandResult refused = answer(none);
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.value("code", "") == "not_found");
}

TEST_CASE("files move: platform settings already loaded are read again when the move rewrites factoria.json") {
    Rig r;
    r.write("assets/icon.png", "png");
    r.write("factoria.json", R"({"format":"factoria.project/1","name":"Move","id":"com.example.move",)"
                             R"("mainScene":"scenes/main.scene.json","icon":"assets/icon.png"})");
    r.ed->platformSettings_.load(r.ed->projectDir_);
    REQUIRE(r.ed->platformSettings_.project.icon == "assets/icon.png");
    std::string err;
    REQUIRE_MESSAGE(
        r.ed->edit_command("test:move", "assets.move", Json{{"from", "assets/icon.png"}, {"to", "art/icon.png"}}, &err)
            .ok,
        err);
    CHECK(r.ed->platformSettings_.project.icon == "art/icon.png");
    CHECK_FALSE(r.ed->platformSettings_.dirty());  // the next save writes what is on disk
}
