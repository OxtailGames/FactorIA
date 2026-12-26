// The ImGui half of a cancelled press (fa/editor/agent_ui.h, agent_cancel_imgui_press), in a context without a window:
// a press that is stopped between its Down and its Up clicks nothing, and drags nothing.
#include <doctest.h>
#include <imgui.h>

#include "fa/editor/agent_ui.h"

using namespace fa;
using namespace fa::editor;

namespace {

struct Headless {
    ImGuiContext* before = ImGui::GetCurrentContext();
    ImGuiContext* own = ImGui::CreateContext();
    int button = 0, item = 0;
    float value = 0.25f;
    ImVec2 onButton{}, onItem{}, onSlider{}, sliderEnd{};

    Headless() {
        ImGui::SetCurrentContext(own);
        ImGuiIO& io = ImGui::GetIO();
        io.IniFilename = nullptr;
        io.LogFilename = nullptr;
        io.DisplaySize = ImVec2(400, 300);
        io.DeltaTime = 1.0f / 60.0f;
        io.BackendFlags |= ImGuiBackendFlags_RendererHasTextures;
        frame();
        frame();
    }
    ~Headless() {
        ImGui::DestroyContext(own);
        ImGui::SetCurrentContext(before);
    }
    Headless(const Headless&) = delete;
    Headless& operator=(const Headless&) = delete;

    void frame() {
        ImGui::NewFrame();
        ImGui::SetNextWindowPos(ImVec2(0, 0));
        ImGui::SetNextWindowSize(ImVec2(400, 300));
        ImGui::Begin("w", nullptr, ImGuiWindowFlags_NoTitleBar);
        auto middle = [] {
            const ImVec2 a = ImGui::GetItemRectMin(), b = ImGui::GetItemRectMax();
            return ImVec2((a.x + b.x) * 0.5f, (a.y + b.y) * 0.5f);
        };
        if (ImGui::Button("Delete")) ++button;
        onButton = middle();
        ImGui::SliderFloat("Size", &value, 0.0f, 1.0f);
        onSlider = middle();
        if (ImGui::Button("Menu")) ImGui::OpenPopup("menu");
        const ImVec2 menuAt = middle();
        sliderEnd = menuAt;
        if (ImGui::BeginPopup("menu")) {
            if (ImGui::MenuItem("Remove")) ++item;
            onItem = middle();
            ImGui::EndPopup();
        }
        ImGui::End();
        ImGui::Render();
    }
    void frames(int n) {
        for (int i = 0; i < n; ++i) frame();
    }
    void down(ImVec2 at) {
        ImGui::GetIO().AddMousePosEvent(at.x, at.y);
        frames(2);
        ImGui::GetIO().AddMouseButtonEvent(0, true);
    }
    void up() {
        ImGui::GetIO().AddMouseButtonEvent(0, false);
        frames(3);
    }
    void open_menu() {
        down(sliderEnd);  // the "Menu" button
        frame();
        up();
    }
};

}  // namespace

TEST_CASE("editor.ui: a press cancelled in ImGui clicks nothing") {
    Headless h;
    // The same steps with a release click: what the cancel is compared with.
    h.down(h.onButton);
    h.frame();
    h.up();
    REQUIRE(h.button == 1);
    h.open_menu();
    h.down(h.onItem);
    h.frame();
    h.up();
    REQUIRE(h.item == 1);

    // Cancelled after the Down was taken in, and before: the call can be given up either side of a frame.
    for (const int taken : {1, 0}) {
        CAPTURE(taken);
        h.down(h.onButton);
        h.frames(taken);
        agent_cancel_imgui_press(false);
        h.frames(4);
        CHECK(h.button == 1);
        CHECK_FALSE(ImGui::IsMouseDown(0));

        h.open_menu();
        h.down(h.onItem);
        h.frames(taken);
        agent_cancel_imgui_press(false);
        h.frames(4);
        CHECK(h.item == 1);
        ImGui::GetIO().AddMousePosEvent(399, 299);  // close the menu with a press beside it
        h.down(ImVec2(399, 299));
        h.frame();
        h.up();

        const float before = h.value;
        h.down(h.onSlider);
        h.frames(2);
        const float pressed = h.value;  // a slider takes the value at the Down
        agent_cancel_imgui_press(false);
        h.frames(4);
        CHECK(h.value == pressed);
        CHECK(pressed != before);
        h.value = 0.25f;
    }
}
