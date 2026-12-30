// The editor's toasts (Editor::notify and declare_toasts) in the toolkit's tree without a window: three in sight and
// the rest folded into one line that opens the log, a repeated message counted, and no clicks taken without a button.
#include <filesystem>
#include <memory>
#include <string>
#include <vector>

#include "doctest.h"
#include "editor_internal.h"
#include "fa/toolui/widgets/basic.h"

using namespace fa;
using namespace fa::editor;

namespace {

struct Toasts {
    std::unique_ptr<Editor> ed = std::make_unique<Editor>(EditorOptions{});
    bool under = false;  // a button of the window behind the toasts, as large as the window
    int presses = 0;

    Toasts() {
        ed->shell_ = std::make_unique<Shell>(std::filesystem::path(), std::filesystem::path(), [](std::size_t) {});
    }
    ~Toasts() { ed->shell_.reset(); }
    Toasts(const Toasts&) = delete;
    Toasts& operator=(const Toasts&) = delete;

    toolui::Ui& ui() const { return ed->shell_->ui(); }
    void frame() {
        ed->uiFrame_ += 1;
        ed->time_ += 1.0 / 60.0;
        (void)ui().next_frame(ed->time_, toolui::DrawSize{1000, 600, 1.0f});
        ed->shell_->begin(1000, 600, 1.0f, 0.0f);
        if (under) {
            toolui::ButtonProps behind;
            behind.name = toolui::literal_text("Under");
            behind.layout.height = 600.0f;
            behind.layout.shrink = 0.0f;
            if (toolui::button(ui(), "under", behind).clicked) ++presses;
        }
        ed->declare_toasts();
        ed->shell_->end({});
    }
    void frames(int n = 4) {
        for (int i = 0; i < n; ++i) frame();
    }
    std::vector<const toolui::Node*> toasts() const {
        std::vector<const toolui::Node*> out;
        for (const toolui::Node& n : ui().nodes())
            if (n.kind == "toast" && n.shown) out.push_back(&n);
        return out;
    }
    const toolui::Node* older() const {  // the line the folded ones are behind
        for (const toolui::Node& n : ui().nodes())
            if (n.id.ends_with("/older") && n.shown) return &n;
        return nullptr;
    }
    void click(float x, float y) {
        toolui::InputEvent down = toolui::InputEvent::down(x, y);
        toolui::InputEvent up = toolui::InputEvent::up(x, y);
        down.time = up.time = ed->time_;
        ui().feed(down);
        ui().feed(up);
        frames();
    }
    void click(const Rect& r) { click(r.x + r.w * 0.5f, r.y + r.h * 0.5f); }
};

}  // namespace

TEST_CASE("editor: three toasts are in sight and the older ones fold into a line that opens the log") {
    Toasts t;
    for (int i = 0; i < 3; ++i) t.ed->notify(toolui::literal_text("message " + std::to_string(i)));
    t.frames();
    CHECK(t.toasts().size() == 3);
    CHECK_FALSE(t.older());
    for (int i = 3; i < 6; ++i) t.ed->notify(toolui::literal_text("message " + std::to_string(i)));
    t.frames();
    CHECK(t.toasts().size() == 3);
    REQUIRE(t.older());
    CHECK_FALSE(t.ed->showConsole_);
    t.click(t.older()->rect);
    CHECK(t.ed->showConsole_);
    CHECK(t.ed->toasts_.size() == 3);  // the folded ones are in the log
    CHECK(t.ed->english(t.ed->toasts_.front().text) == "message 3");
    CHECK_FALSE(t.older());
}

TEST_CASE("editor: the same message twice in a row is one toast with a count") {
    Toasts t;
    t.ed->notify(toolui::literal_text("Saved"));
    t.ed->notify(toolui::literal_text("Saved"));
    t.ed->notify(toolui::literal_text("Saved"));
    REQUIRE(t.ed->toasts_.size() == 1);
    CHECK(t.ed->toasts_[0].count == 3);
    t.ed->notify(toolui::literal_text("Saved"), 2);  // another level says something else
    t.ed->notify(toolui::literal_text("Saved"));     // not the one just before
    CHECK(t.ed->toasts_.size() == 3);
    CHECK(t.ed->toasts_.back().count == 1);
}

TEST_CASE("editor: a toast without a button lets a click through to what is under it, one with a button does not") {
    Toasts t;
    t.under = true;
    t.ed->notify(toolui::literal_text("Saved"));
    t.frames();
    REQUIRE(t.toasts().size() == 1);
    t.click(t.toasts()[0]->rect);
    CHECK(t.presses == 1);

    t.ed->toasts_.clear();
    int done = 0;
    t.ed->notify_action(
        toolui::literal_text("A screenshot was taken and saved in the project"), toolui::literal_text("Open"),
        [&] { ++done; }, "toast:test");
    t.frames();
    REQUIRE(t.toasts().size() == 1);
    const Rect r = t.toasts()[0]->rect;
    t.click(r.x + 12.0f, r.y + r.h * 0.5f);  // on its text, not on its button
    CHECK(t.presses == 1);
    CHECK(done == 0);
}

TEST_CASE("editor: a folded toast with a button waits for room, one without keeps counting") {
    Toasts t;
    t.ed->notify_action(toolui::literal_text("Done"), toolui::literal_text("Undo"), [] {}, "toast:undo");
    for (int i = 0; i < 3; ++i) t.ed->notify(toolui::literal_text("message " + std::to_string(i)));
    t.frames();
    t.ed->time_ += 100.0;  // past the time of every one of them
    t.frames();
    REQUIRE(t.ed->toasts_.size() == 1);
    CHECK(t.ed->english(t.ed->toasts_[0].actionLabel) == "Undo");
    CHECK(t.toasts().size() == 1);
    CHECK_FALSE(t.older());
}
