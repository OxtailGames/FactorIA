// The editor's toasts (Editor::notify and draw_toasts) in an ImGui context without a window: three in sight and the
// rest folded into one line that opens the log, a repeated message counted, and no clicks taken without a button.
#include <imgui.h>
#include <imgui_internal.h>

#include <memory>
#include <string>

#include "doctest.h"
#include "editor_internal.h"

using namespace fa;
using namespace fa::editor;

namespace {

struct Toasts {
    ImGuiContext* before = ImGui::GetCurrentContext();
    ImGuiContext* own = ImGui::CreateContext();
    std::unique_ptr<Editor> ed;
    ImVec2 under{-1, -1};  // where a button of the window behind the toasts stands (negative: none)
    int presses = 0;

    Toasts() {
        ImGui::SetCurrentContext(own);
        ImGuiIO& io = ImGui::GetIO();
        io.IniFilename = nullptr;
        io.LogFilename = nullptr;
        io.DisplaySize = ImVec2(1000, 600);
        io.DeltaTime = 1.0f / 60.0f;
        io.BackendFlags |= ImGuiBackendFlags_RendererHasTextures;
        ed = std::make_unique<Editor>(EditorOptions{});
    }
    ~Toasts() {
        ed.reset();
        ImGui::DestroyContext(own);
        ImGui::SetCurrentContext(before);
    }
    Toasts(const Toasts&) = delete;
    Toasts& operator=(const Toasts&) = delete;

    void frame() {
        ImGui::NewFrame();
        ImGui::SetNextWindowPos(ImVec2(0, 0));
        ImGui::SetNextWindowSize(ImVec2(1000, 600));
        ImGui::Begin("w", nullptr, ImGuiWindowFlags_NoTitleBar);
        if (under.x >= 0) {
            ImGui::SetCursorScreenPos(ImVec2(under.x - 40, under.y - 10));
            if (ImGui::Button("Under", ImVec2(80, 20))) ++presses;
        }
        ImGui::End();
        ed->draw_toasts();
        ImGui::Render();
    }
    void frames(int n = 3) {
        for (int i = 0; i < n; ++i) frame();
    }
    static ImGuiWindow* window(const char* name) {
        ImGuiWindow* w = ImGui::FindWindowByName(name);
        return w && w->Active ? w : nullptr;
    }
    static ImVec2 middle(const char* name) {
        const ImGuiWindow* w = window(name);
        REQUIRE(w);
        return ImVec2(w->Pos.x + w->Size.x * 0.5f, w->Pos.y + w->Size.y * 0.5f);
    }
    void click(ImVec2 at) {
        ImGui::GetIO().AddMousePosEvent(at.x, at.y);
        frames();
        ImGui::GetIO().AddMouseButtonEvent(0, true);
        frames();
        ImGui::GetIO().AddMouseButtonEvent(0, false);
        frames();
    }
};

}  // namespace

TEST_CASE("editor: three toasts are in sight and the older ones fold into a line that opens the log") {
    Toasts t;
    for (int i = 0; i < 3; ++i) t.ed->notify("message " + std::to_string(i));
    t.frames();
    CHECK(t.window("##toast2"));
    CHECK_FALSE(t.window("##toastMore"));
    for (int i = 3; i < 6; ++i) t.ed->notify("message " + std::to_string(i));
    t.frames();
    CHECK(t.window("##toast0"));
    CHECK(t.window("##toast2"));
    CHECK_FALSE(t.window("##toast3"));
    REQUIRE(t.window("##toastMore"));
    CHECK_FALSE(t.ed->showConsole_);
    t.click(t.middle("##toastMore"));
    CHECK(t.ed->showConsole_);
    CHECK(t.ed->toasts_.size() == 3);  // the folded ones are in the log
    CHECK(t.ed->toasts_.front().text == "message 3");
    CHECK_FALSE(t.window("##toastMore"));
}

TEST_CASE("editor: the same message twice in a row is one toast with a count") {
    Toasts t;
    t.ed->notify("Saved");
    t.ed->notify("Saved");
    t.ed->notify("Saved");
    REQUIRE(t.ed->toasts_.size() == 1);
    CHECK(t.ed->toasts_[0].count == 3);
    t.ed->notify("Saved", 2);  // another level says something else
    t.ed->notify("Saved");     // not the one just before
    CHECK(t.ed->toasts_.size() == 3);
    CHECK(t.ed->toasts_.back().count == 1);
}

TEST_CASE("editor: a toast without a button lets a click through to what is under it, one with a button does not") {
    Toasts t;
    t.ed->notify("Saved");
    t.frames();
    t.under = t.middle("##toast0");
    t.frames();
    t.click(t.under);
    CHECK(t.presses == 1);

    t.ed->toasts_.clear();
    int done = 0;
    t.ed->notify_action("A screenshot was taken and saved in the project", "Open", [&] { ++done; }, "toast:test");
    t.frames();
    const ImGuiWindow* w = t.window("##toast0");
    REQUIRE(w);
    t.under = ImVec2(w->Pos.x + 50, w->Pos.y + 8);  // on its text, not on its button
    t.frames();
    t.click(t.under);
    CHECK(t.presses == 1);
    CHECK(done == 0);
}

TEST_CASE("editor: a folded toast with a button waits for room, one without keeps counting") {
    Toasts t;
    t.ed->notify_action("Done", "Undo", [] {}, "toast:undo");
    for (int i = 0; i < 3; ++i) t.ed->notify("message " + std::to_string(i));
    t.frames();
    t.ed->time_ += 100.0;  // past the time of every one of them
    t.frames();
    REQUIRE(t.ed->toasts_.size() == 1);
    CHECK(t.ed->toasts_[0].actionLabel == "Undo");
    CHECK(t.window("##toast0"));
    CHECK_FALSE(t.window("##toastMore"));
}
