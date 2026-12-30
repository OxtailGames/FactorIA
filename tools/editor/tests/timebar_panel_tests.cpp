// The time bar (timebar.cpp) with a game played in an editor without a window: its row in the toolkit's tree, the drag
// and the keys on the bar, the kept moments with their menu and the list, and what it asks of the heap.
#include <chrono>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <string>

#include "../../../engine/runtime/tests/script_arena_env.h"
#include "alloc_count.h"
#include "doctest.h"
#include "editor_internal.h"

using namespace fa;
using namespace fa::editor;

namespace {

namespace stdfs = std::filesystem;

struct Bar {
    ScriptArenaOn arena;  // the bar keeps the game's past: a sanitizer build leaves the heap that can be copied off
    stdfs::path dir;
    std::unique_ptr<Editor> ed = std::make_unique<Editor>(EditorOptions{});
    float width = 700.0f;  // of the room the bar has

    Bar() {
        dir = stdfs::temp_directory_path() / ("fa_timebar_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        write("factoria.json", R"({"format":"factoria.project/1","name":"Past","id":"com.example.past",)"
                               R"("mainScene":"scenes/main.scene.json"})");
        write("scenes/main.scene.json",
              R"({"format":"factoria.scene/1","entities":[{"id":"box","components":{"Transform":{}}}]})");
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
        ed->install_command_overrides();
        REQUIRE(ed->engine_->commands().call("scene.load", Json{{"path", "scenes/main.scene.json"}}).ok);
        ed->sync_scene_path();
        ed->shell_ = std::make_unique<Shell>(stdfs::path(), stdfs::path(), [](std::size_t) {});
        ed->play();
        REQUIRE(ed->play_ == PlayState::Playing);
        frames(90);  // a second and a half of game to go back along
    }
    ~Bar() {
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }
    Bar(const Bar&) = delete;
    Bar& operator=(const Bar&) = delete;

    void write(const char* rel, const std::string& text) const { std::ofstream(dir / rel, std::ios::binary) << text; }
    toolui::Ui& ui() const { return ed->shell_->ui(); }

    std::size_t frame() {
        ed->uiFrame_ += 1;
        ed->time_ += 1.0 / 60.0;
        // What the editor's frame does with the past, before the UI.
        ed->timebar_host();
        ed->timebar_apply();
        if (ed->play_ == PlayState::Playing) {
            ed->timebar_.resumed();
            ed->engine_->step(1);
        }
        ed->timebar_read();
        ed->timebarDragging_ = false;
        (void)ui().next_frame(ed->time_, toolui::DrawSize{1000, 600, 1.0f});
        ed->shell_->begin(1000, 600, 1.0f, 0.0f);
        toolui::NodeDesc host;
        host.layout.direction = toolui::Direction::Row;
        host.layout.width = width;
        host.layout.height = 40.0f;
        host.layout.shrink = 0.0f;
        ui().open("host", host);
        const std::size_t before = testing::allocations();
        ed->declare_timebar(ui());
        const std::size_t asked = testing::allocations() - before;
        ui().close();
        ed->shell_->end({});
        return asked;
    }
    void frames(int n = 4) {
        for (int i = 0; i < n; ++i) frame();
    }

    const toolui::Node* node(std::string_view tail) const {
        for (const toolui::Node& n : ui().nodes())
            if (n.shown && n.id.ends_with(tail)) return &n;
        return nullptr;
    }
    const toolui::Node* kind(std::string_view what) const {
        for (const toolui::Node& n : ui().nodes())
            if (n.shown && n.kind == what) return &n;
        return nullptr;
    }
    void feed(toolui::InputEvent e) {
        e.time = ed->time_;
        ui().feed(e);
    }
    void click_at(float x, float y, toolui::PointerButton button = toolui::PointerButton::Primary) {
        feed(toolui::InputEvent::move(x, y));
        frames(1);
        feed(toolui::InputEvent::down(x, y, 0.0, button));
        frames(1);
        feed(toolui::InputEvent::up(x, y, 0.0, button));
        frames();
    }
    void click(std::string_view tail, toolui::PointerButton button = toolui::PointerButton::Primary) {
        const toolui::Node* n = node(tail);
        REQUIRE_MESSAGE(n, "no node ends with " << std::string(tail));
        const Rect r = n->rect;
        click_at(r.x + r.w * 0.5f, r.y + r.h * 0.5f, button);
    }
    void key(toolui::UiKey k) {
        feed(toolui::InputEvent::key_down(k));
        frames(1);
        feed(toolui::InputEvent::key_up(k));
        frames();
    }
    // A point of the bar, 0 = its left end.
    Vec2 on_bar(float at) const {
        const toolui::Node* bar = kind("timebar");
        REQUIRE(bar);
        const Rect r = bar->rect;
        return Vec2{r.x + 8.0f + (r.w - 16.0f) * at, r.y + r.h * 0.75f};
    }
};

}  // namespace

TEST_CASE("editor: a press on the time bar takes the game back, its keys follow and the right end comes back") {
    Bar b;
    REQUIRE(b.ed->timebar_.draggable());
    const Vec2 left = b.on_bar(0.25f);
    b.click_at(left.x, left.y);
    CHECK(b.ed->play_ == PlayState::Paused);
    const std::uint64_t latest = b.ed->timebar_.latest();
    CHECK(b.ed->timebar_.looking_back());
    const std::uint64_t back = b.ed->timebar_.now();
    CHECK(back < latest);
    // No set_focus: the press gave the bar the keyboard.
    b.key(toolui::UiKey::Left);
    CHECK(b.ed->timebar_.now() == back - 1);
    b.key(toolui::UiKey::Right);
    b.key(toolui::UiKey::Right);
    CHECK(b.ed->timebar_.now() == back + 1);
    // A drag to the right end and let go: the newest moment again.
    const Vec2 from = b.on_bar(0.25f), to = b.on_bar(1.0f);
    b.feed(toolui::InputEvent::move(from.x, from.y));
    b.frames(1);
    b.feed(toolui::InputEvent::down(from.x, from.y));
    b.frames(1);
    b.feed(toolui::InputEvent::move(to.x + 40.0f, to.y));
    b.frames();
    CHECK(b.ed->timebarDragging_);  // cleared before the UI, set again by the held bar
    b.feed(toolui::InputEvent::up(to.x + 40.0f, to.y));
    b.frames();
    CHECK_FALSE(b.ed->timebar_.looking_back());
    CHECK(b.ed->timebar_.now() == latest);
}

TEST_CASE("editor: a moment is kept, gone to, renamed and forgotten from its mark on the bar and from the list") {
    Bar b;
    b.click("/time/keep");
    REQUIRE(b.ed->timebar_.marks().size() == 1);
    b.ed->pause();
    b.frames();
    const std::uint64_t kept = b.ed->timebar_.marks()[0].step;
    const Vec2 left = b.on_bar(0.1f);
    b.click_at(left.x, left.y);
    CHECK(b.ed->timebar_.now() < kept);
    b.click("/time/bar/mark0");
    CHECK(b.ed->timebar_.now() == kept);

    b.click("/time/bar/mark0", toolui::PointerButton::Secondary);
    CHECK(b.ed->timebarMenu_ == b.ed->timebar_.marks()[0].name);
    b.click("/row0/rename");
    CHECK(b.ed->timebarRename_ == b.ed->timebar_.marks()[0].name);
    b.ed->timebarRenameText_ = "here";
    b.frames();
    b.click("/row0/ok");
    REQUIRE(b.ed->timebar_.marks().size() == 1);
    CHECK(b.ed->timebar_.marks()[0].name == "here");
    CHECK(b.ed->timebarRename_.empty());
    b.key(toolui::UiKey::Escape);
    b.frames();
    CHECK(b.ed->timebarMenu_.empty());

    b.click("/time/moments");
    CHECK(b.ed->timebarPopup_);
    b.click("/row0/forget");
    CHECK(b.ed->timebarForget_ == "here");  // the first press only asks
    REQUIRE(b.ed->timebar_.marks().size() == 1);
    b.click("/row0/forget");
    CHECK(b.ed->timebar_.marks().empty());
    b.click("/keep-past");
    CHECK_FALSE(b.ed->timebarPrefs_.keep);
    b.key(toolui::UiKey::Escape);
    b.frames();
    CHECK_FALSE(b.ed->timebarPopup_);
    CHECK_FALSE(b.ed->timebar_.kept());
}

TEST_CASE("editor: while the game plays, the figures of the list of moments change ten times a second at most") {
    Bar b;
    b.click("/time/keep");
    b.click("/time/moments");
    REQUIRE(b.ed->timebarPopup_);
    REQUIRE(b.ed->play_ == PlayState::Playing);
    // Each step of the game moves all of them: the reach, and how long ago the moment was.
    int reach = 0, when = 0;
    std::string reachWas, whenWas;
    for (int i = 0; i < 60; ++i) {  // one second
        b.frame();
        const toolui::Node* r = b.node("/reach");
        const toolui::Node* w = b.node("/row0/says");
        REQUIRE(r);
        REQUIRE(w);
        if (r->text != reachWas) reachWas = r->text, ++reach;
        if (w->text != whenWas) whenWas = w->text, ++when;
    }
    CHECK(reach >= 5);
    CHECK(reach <= 11);
    CHECK(when >= 5);
    CHECK(when <= 11);
    // Stopped, they say what is on screen at once.
    b.ed->pause();
    b.frames();
    CHECK(b.node("/reach")->text == b.ed->timebar_.reach_text());
}

TEST_CASE("editor: a narrow toolbar has one button for the time bar, and its list holds the bar") {
    Bar b;
    b.width = 320.0f;
    b.frames();
    CHECK_FALSE(b.kind("timebar"));
    b.click("/time/open");
    CHECK(b.ed->timebarPopup_);
    CHECK(b.kind("timebar"));
    CHECK(b.node("/keep"));
    b.click("/time/open");
    CHECK_FALSE(b.ed->timebarPopup_);
}

TEST_CASE("editor: a still time bar asks the heap for little") {
    Bar b;
    b.click("/time/keep");
    b.ed->pause();
    b.frames(30);
    std::size_t asked = 0;
    for (int i = 0; i < 10; ++i) asked = std::max(asked, b.frame());
    MESSAGE("a build of the time bar with one kept moment asks the heap " << asked << " times");
    if (testing::kCountsAllocations) CHECK(asked < 60);
}
