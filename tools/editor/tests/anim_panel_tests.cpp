// The Animation panel's clips view built headless: what a still one costs, the keys a pointer drags and Delete removes
// (one undo step each), Escape, playback, and what a clip of 100,000 keys costs.
#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <string>

#include "anim_clips_panel.h"
#include "doctest.h"
#include "editor_internal.h"
#include "fa/runtime/engine.h"
#include "imgui.h"

using namespace fa;
using namespace fa::editor;

namespace {

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using toolui::InputEvent;
using toolui::UiKey;

struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    ImGuiContext* imgui = nullptr;
    std::array<bool, kShellPanels> on{};
    std::array<bool*, kShellPanels> flags{};
    double time = 0.0;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;

    // A hero with an Animator and `bones` children; the clip has one rotation track of `keys` keys for each.
    Rig(int bones, int keys) {
        dir = stdfs::temp_directory_path() / ("fa_anim_panel_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        stdfs::create_directories(dir / "anim");
        Json hero = Json::parse(R"({"id":"hero","components":{"Transform":{},"Animator":)"
                                R"({"clips":{"walk":"anim/walk.anim.json"},"clip":"walk"}}})");
        Json children = Json::array(), tracks = Json::array();
        for (int b = 0; b < bones; ++b) {
            const std::string name = "b" + std::to_string(b);
            children.push_back(Json::object({{"id", name}, {"components", Json{{"Transform", Json::object()}}}}));
            Json list = Json::array();
            for (int i = 0; i < keys; ++i)
                list.push_back(Json::object({{"t", i * 0.1}, {"value", (i % 7) * 3.0}}));
            tracks.push_back(Json::object({{"path", name}, {"field", "rotation.z"}, {"keys", list}}));
        }
        write("factoria.json", R"({"format":"factoria.project/1","name":"Anim","id":"com.example.anim",)"
                               R"("mainScene":"scenes/main.scene.json"})");
        hero["children"] = children;
        write("scenes/main.scene.json",
              Json::object({{"format", "factoria.scene/1"}, {"entities", Json::array({hero})}}).dump());
        write("anim/walk.anim.json", Json::object({{"format", "factoria.anim/1"},
                                                   {"duration", std::max(1.0, keys * 0.1)},
                                                   {"loop", true},
                                                   {"tracks", tracks}})
                                         .dump());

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
        ed->install_command_overrides();
        REQUIRE(ed->engine_->commands().call("scene.load", Json{{"path", "scenes/main.scene.json"}}).ok);
        ed->sync_scene_path();
        imgui = ImGui::CreateContext();
        ed->shell_ = std::make_unique<Shell>(dir / ".factoria" / "layout.json", dir / ".factoria" / "imgui.ini",
                                             [](std::size_t) {});
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        ed->showAnimation_ = true;
        ed->select(ed->world().find("hero"));
        settle();
    }
    ~Rig() {
        ed->animClips_.reset();
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        ImGui::DestroyContext(imgui);
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }
    void write(const char* rel, const std::string& text) const {
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    std::string clip_text() const {
        std::ifstream in(dir / "anim" / "walk.anim.json", std::ios::binary);
        return {std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
    }
    std::size_t keys_of(std::size_t track) const {
        const Json doc = Json::parse(clip_text());
        return doc.at("tracks").at(track).at("keys").size();
    }

    void frame() {
        ed->time_ = time;
        ed->uiFrame_ += 1;
        if (ed->animClips_) ed->animClips_->update(time);
        ed->shell_->sync(flags);
        ed->shell_->begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = ed->shell_->ui();
        toolui::NodeDesc area;
        area.layout.height = 600.0f;
        area.layout.shrink = 0.0f;
        ui.open("anim-area", area);
        ed->declare_animation_panel();
        ui.close();
        ed->shell_->end(flags);
    }
    void settle() {
        for (int i = 0; i < 6; ++i) frame();
    }
    void send(const InputEvent& event) {
        (void)ed->shell_->ui().feed(event);
        frame();
        frame();
    }
    AnimClipsPanel& panel() { return ed->anim_clips(); }
    Vec2 at(const std::string& name) {
        const auto rect = panel().sheet().rect_of(name, false);
        REQUIRE_MESSAGE(rect, name);
        return {rect->x + rect->w * 0.5f, rect->y + rect->h * 0.5f};
    }
    const toolui::Node* node(const std::string& name) {
        for (const auto& [n, id] : panel().nodes())
            if (n == name) return ed->shell_->ui().find(id);
        return nullptr;
    }
    void press_at(Vec2 p) {
        time += 1.0;
        send(InputEvent::move(p.x, p.y, time));
        send(InputEvent::down(p.x, p.y, time, toolui::PointerButton::Primary));
    }
    void release_at(Vec2 p) { send(InputEvent::up(p.x, p.y, time, toolui::PointerButton::Primary)); }
    void click(const std::string& name) {
        const toolui::Node* found = node(name);
        REQUIRE_MESSAGE(found, name);
        const Vec2 centre{found->rect.x + found->rect.w * 0.5f, found->rect.y + found->rect.h * 0.5f};
        press_at(centre);
        release_at(centre);
    }
    void key(UiKey k) {
        time += 1.0;
        send(InputEvent::key_down(k, 0, time));
        send(InputEvent::key_up(k, 0));
    }
    bool still() {
        toolui::Ui& ui = ed->shell_->ui();
        const toolui::FrameNeed need = ui.next_frame(ui.now() + 100.0, {int(kWidth), int(kHeight), 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }
    void rest() {
        time += 1.0;
        send(InputEvent::move(1.0f, kHeight - 1.0f, time));
        settle();
    }
};

}  // namespace

TEST_CASE("the Animation panel: still, it asks for no frame and builds its rows once") {
    Rig r(3, 5);
    REQUIRE(r.panel().sheet_shown());
    CHECK(r.node("anim:play"));
    CHECK(r.node("anim:record"));
    r.rest();
    const std::uint64_t builds = r.panel().builds();
    const std::uint64_t pictures = r.panel().sheet().pictures();
    CHECK(builds > 0);
    r.settle();
    CHECK(r.panel().builds() == builds);
    CHECK(r.panel().sheet().pictures() == pictures);
    CHECK(r.still());
}

TEST_CASE("the Animation panel: a drag moves a key in one undo step, Escape writes nothing, Delete removes it") {
    Rig r(2, 5);
    REQUIRE(r.panel().sheet_shown());
    const std::string before = r.clip_text();
    const std::size_t depth = r.ed->undo_depth();

    // Escape in the middle of a drag.
    Vec2 key = r.at("anim:key:0:200");
    const Vec2 to{r.at("anim:key:0:300").x + 0.0f, key.y};
    r.press_at(key);
    r.send(InputEvent::move(to.x, to.y, r.time));
    r.send(InputEvent::key_down(UiKey::Escape, 0, r.time));
    r.send(InputEvent::key_up(UiKey::Escape, 0));
    r.release_at(to);
    CHECK(r.clip_text() == before);
    CHECK(r.ed->undo_depth() == depth);

    // Half way between two keys: the key moves there in one step.
    key = r.at("anim:key:0:200");
    const Vec2 half{(r.at("anim:key:0:300").x + r.at("anim:key:0:400").x) * 0.5f, key.y};
    r.press_at(key);
    r.send(InputEvent::move(half.x, half.y, r.time));
    r.release_at(half);
    CHECK(r.clip_text() != before);
    CHECK(r.keys_of(0) == 5);
    CHECK(r.ed->undo_depth() == depth + 1);

    r.ed->undo();
    r.settle();
    CHECK(Json::parse(r.clip_text()) == Json::parse(before));

    // Delete removes the key that was clicked.
    const Vec2 again = r.at("anim:key:0:100");
    r.press_at(again);
    r.release_at(again);
    r.panel().focus();
    r.frame();
    r.key(UiKey::Delete);
    CHECK(r.keys_of(0) == 4);
    CHECK(r.ed->undo_depth() == depth + 1);
}

TEST_CASE("the Animation panel: playing asks for frames and moves the playhead without building the rows again") {
    Rig r(3, 20);
    REQUIRE(r.panel().sheet_shown());
    r.rest();
    const std::uint64_t builds = r.panel().builds();
    const std::uint64_t pictures = r.panel().sheet().pictures();
    r.click("anim:play");
    CHECK(r.ed->anim_.playing);
    const double from = r.ed->anim_.playhead;
    for (int i = 0; i < 10; ++i) {
        r.time += 0.02;
        r.frame();
    }
    CHECK(r.ed->anim_.playhead > from);
    CHECK(r.panel().builds() == builds);
    // The playhead is a picture of its own: the keys are not painted again for it.
    CHECK(r.panel().sheet().pictures() <= pictures + 2);
    r.click("anim:play");
    CHECK_FALSE(r.ed->anim_.playing);
}

TEST_CASE("the Animation panel: a clip of 100,000 keys draws what is in sight") {
    Rig r(200, 500);
    REQUIRE(r.panel().sheet_shown());
    AnimSheet& sheet = r.panel().sheet();
    CHECK(sheet.rows_drawn() > 0);
    CHECK(sheet.rows_drawn() < 40);
    // Keys closer than a pixel are one mark: never more marks than the sheet is wide, a row.
    CHECK(sheet.keys_drawn() < sheet.rows_drawn() * std::size_t(Rig::kWidth));
    r.rest();
    CHECK(r.still());
}
