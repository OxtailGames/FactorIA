// The Particles panel inside a real Editor with no window: what a paused, covered or closed preview costs, that the keys
// go to what was pressed, and that one gesture is one vfx.edit and one undo step.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <iterator>
#include <memory>
#include <random>
#include <string>
#include <string_view>

#include "editor_internal.h"
#include "fa/tooling/asset_import.h"
#include "imgui.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::Vec2;
using toolui::InputEvent;
using toolui::UiKey;

namespace fa::editor {
namespace {

constexpr const char* kPath = "assets/vfx/effect.vfx.json";

struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    ImGuiContext* imgui = nullptr;
    double clock = 10.0;
    static constexpr int kWidth = 1500, kHeight = 2400;  // tall: every field of the emitter is in sight

    Rig() {
        dir = stdfs::temp_directory_path() / ("fa_particle_panel_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        stdfs::create_directories(dir / "assets" / "vfx");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"Fx","id":"com.example.fx",)"
            << R"("mainScene":"scenes/main.scene.json"})";
        std::ofstream(dir / "scenes" / "main.scene.json", std::ios::binary)
            << R"({"format":"factoria.scene/1","entities":[]})";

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
        register_asset_commands(ed->engine_->commands(), c.projectDir);  // vfx.create and vfx.edit
        ed->install_command_overrides();
        imgui = ImGui::CreateContext();
        ed->shell_ = std::make_unique<Shell>(dir / ".factoria" / "layout.json", dir / ".factoria" / "imgui.ini",
                                             [](std::size_t) {});
        ed->shell_->set_panel_body("particle", [this] { ed->declare_particle_panel(); });
        ed->showParticle_ = true;
        ed->open_panel("particle");
        settle();
        ed->shell_->layout().maximize("particle");
        settle();
    }
    ~Rig() {
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        ImGui::DestroyContext(imgui);
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }

    toolui::Ui& ui() { return ed->shell_->ui(); }
    ParticleUi& fx() { return ed->particle_; }
    ParticleModel& model() { return *ed->particle_.model; }

    void frame() {
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        auto flags = ed->panel_flags();
        ed->shell_->sync(flags);
        ed->update_particle_panel();
        ed->shell_->begin(kWidth, kHeight, 1.0f, 0.0f);
        ed->shell_->declare_dock();
        ed->shell_->end(flags);
        if (ed->pendingFocus_) {  // as the editor's frame does: once the panel is in the layout
            ed->shell_->show_window(ed->pendingFocus_);
            ed->pendingFocus_ = nullptr;
        }
    }
    void settle() {
        for (int i = 0; i < 8; ++i) frame();
    }
    bool asks_for_preview() {
        const auto [at, owner] = ed->wakes_.next();
        return owner && std::string_view(owner) == "particle";
    }
    bool still() {
        const toolui::FrameNeed need = ui().next_frame(ui().now() + 100.0, {kWidth, kHeight, 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }

    const toolui::Node* node(const std::string& name) {
        for (const auto& [at, id] : fx().panel->nodes())
            if (at == name) return ui().find(id);
        return nullptr;
    }
    void send(const InputEvent& event) {
        (void)ui().feed(event);
        frame();
        frame();
    }
    void drag(Vec2 from, Vec2 to) {
        clock += 2.0;
        send(InputEvent::move(from.x, from.y, clock));
        send(InputEvent::down(from.x, from.y, clock));
        for (int i = 1; i <= 3; ++i)
            send(InputEvent::move(from.x + (to.x - from.x) * float(i) / 3.0f,
                                  from.y + (to.y - from.y) * float(i) / 3.0f, clock + 0.1 * i));
        send(InputEvent::up(to.x, to.y, clock + 0.5));
        settle();
    }
    Vec2 centre(const std::string& name) {
        INFO(name);
        const toolui::Node* n = node(name);
        REQUIRE(n);
        return {n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f};
    }
    void click_at(Vec2 at) {
        clock += 2.0;
        send(InputEvent::move(at.x, at.y, clock));
        send(InputEvent::down(at.x, at.y, clock));
        send(InputEvent::up(at.x, at.y, clock + 0.05));
        settle();
    }
    void click(const std::string& name) { click_at(centre(name)); }
    // The clip of part `row` on the timeline, at its start.
    void click_clip(int row) {
        const auto parts = model().parts();
        const Rect r = ui().last_rect(fx().panel->timeline_id());
        REQUIRE(r.h > 0.0f);
        const auto y = float(toolui::kTimelineRuler + toolui::kTimelineRow * (float(row) + 0.5f));
        const auto at = fx().panel->time_px(ui(), parts.at(std::size_t(row)).at + 0.01, double(y / r.h));
        REQUIRE(at);
        click_at(*at);
    }
    void press(UiKey key) {
        clock += 0.5;
        send(InputEvent::key_down(key, 0, clock));
        send(InputEvent::key_up(key, 0, clock + 0.05));
        settle();
    }
    Json file() const {
        std::ifstream in(dir / kPath, std::ios::binary);
        return Json::parse(std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>()));
    }
    // The starter effect New writes, open in the panel.
    void make() {
        click("pt:new");
        REQUIRE(fx().model);
        REQUIRE_MESSAGE(model().is_open(), model().status());
        REQUIRE(model().parts().size() == 1);
    }
    void pause() {
        click("pt:play");
        REQUIRE_FALSE(fx().play.playing);
        for (int i = 0; i < 200 && fx().preview->catching_up(); ++i) frame();
        settle();
    }
};

}  // namespace

TEST_CASE("the Particles panel: the preview asks for frames only while it plays in sight") {
    Rig r;
    CHECK_FALSE(r.asks_for_preview());  // nothing open
    CHECK(r.still());
    r.make();
    REQUIRE(r.fx().play.playing);
    r.frame();
    CHECK(r.asks_for_preview());
    const double before = r.fx().preview->time();
    for (int i = 0; i < 5; ++i) r.frame();
    CHECK(r.fx().preview->time() > before);

    r.pause();
    CHECK_FALSE(r.asks_for_preview());
    CHECK(r.still());

    // Behind another tab: playing, but nothing runs.
    r.click("pt:play");
    REQUIRE(r.fx().play.playing);
    r.ed->shell_->layout().restore();
    r.ed->open_panel("image");  // docked where Particles is
    r.settle();
    REQUIRE_FALSE(r.ed->shell_->shown("particle"));
    const double covered = r.fx().preview->time();
    for (int i = 0; i < 5; ++i) r.frame();
    CHECK(r.fx().preview->time() == covered);
    CHECK_FALSE(r.asks_for_preview());

    // Closed: the same.
    r.ed->showParticle_ = false;
    r.settle();
    CHECK(r.fx().preview->time() == covered);
    CHECK_FALSE(r.asks_for_preview());
}

TEST_CASE("the Particles panel: Delete and Space go to the panel after a press on a clip, a row or a button") {
    Rig r;
    r.make();
    r.click("pt:add_light");
    REQUIRE(r.model().parts().size() == 2);
    r.pause();
    CHECK(r.fx().play.selectedPart == 1);

    const std::size_t undos = r.ed->undo_depth();
    r.click_clip(1);  // no focus() call: the press gives the timeline the keyboard
    r.press(UiKey::Delete);
    CHECK(r.model().parts().size() == 1);
    CHECK(r.ed->undo_depth() == undos + 1);

    r.click("pt:add_light");
    REQUIRE(r.model().parts().size() == 2);
    r.click("pt:restart");  // a button of the panel does not take the keyboard
    REQUIRE(r.fx().play.playing);
    r.press(UiKey::Space);
    CHECK_FALSE(r.fx().play.playing);
    r.press(UiKey::Delete);
    CHECK(r.model().parts().size() == 1);

    r.click("pt:add_light");
    REQUIRE(r.model().parts().size() == 2);
    r.click("pt:part:1");  // the list of parts
    r.press(UiKey::Delete);
    CHECK(r.model().parts().size() == 1);
}

TEST_CASE("the Particles panel: a drag on a gradient and a double click on a curve are one undo step each") {
    Rig r;
    r.make();
    r.pause();
    const std::size_t undos = r.ed->undo_depth();

    const Vec2 stops = r.centre("pt:grad:colorGradient");
    r.drag(stops, {stops.x + 40.0f, stops.y});
    Json emitter = r.file()["parts"][0]["emitter"];
    REQUIRE(emitter.contains("colorGradient"));
    CHECK(emitter["colorGradient"].size() == 3);
    CHECK(emitter["colorGradient"][1][0].get<double>() > 0.5);
    CHECK(r.ed->undo_depth() == undos + 1);

    const Vec2 curve = r.centre("pt:curve:sizeCurve");
    r.click_at(curve);
    CHECK(r.ed->undo_depth() == undos + 1);  // one press adds nothing
    r.clock -= 1.9;                          // the second press of a double click
    r.click_at(curve);
    emitter = r.file()["parts"][0]["emitter"];
    REQUIRE(emitter.contains("sizeCurve"));
    CHECK(emitter["sizeCurve"].size() == 1);
    CHECK(r.ed->undo_depth() == undos + 2);

    r.ed->undo();
    r.ed->undo();
    emitter = r.file()["parts"][0]["emitter"];
    CHECK_FALSE(emitter.contains("sizeCurve"));
    CHECK(emitter["colorGradient"].size() == 2);
}

TEST_CASE("the Particles panel: a number typed in a field and its reset button are one vfx.edit each") {
    Rig r;
    r.make();
    r.pause();
    const std::size_t undos = r.ed->undo_depth();
    REQUIRE(r.node("insp:pt:/parts/0/emitter/speed"));
    REQUIRE(r.file()["parts"][0]["emitter"].contains("speed"));
    r.click("pt:reset:pt:/parts/0/emitter/speed");
    CHECK_FALSE(r.file()["parts"][0]["emitter"].contains("speed"));
    CHECK(r.ed->undo_depth() == undos + 1);
    CHECK_FALSE(r.node("pt:reset:pt:/parts/0/emitter/speed"));
    r.ed->undo();
    CHECK(r.file()["parts"][0]["emitter"].contains("speed"));
}

TEST_CASE("the Particles panel: what is being typed is written in its part when another one is picked") {
    Rig r;
    r.make();
    r.pause();
    r.click("pt:add_light");
    r.click("pt:part:1");
    r.click("pt:part:0");
    REQUIRE(r.fx().play.selectedPart == 0);
    const std::size_t parts = r.file()["parts"].size();
    const std::size_t undos = r.ed->undo_depth();
    r.click("insp:pt:/parts/0/emitter/speed");
    r.clock += 0.5;
    r.send(InputEvent::key_down(toolui::UiKey::A,
                                r.ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl, r.clock));
    r.send(InputEvent::typed("7", r.clock + 0.1));

    std::size_t steps = 1;
    int shown = 1;
    SUBCASE("on the timeline") { r.click_clip(1); }
    SUBCASE("in the list of parts") { r.click("pt:part:1"); }
    SUBCASE("a new part") {
        r.click("pt:add_command");
        steps = 2;
        shown = int(parts);
    }
    CHECK(r.fx().play.selectedPart == shown);
    CHECK(r.file()["parts"][0]["emitter"]["speed"] == Json(7));
    CHECK(r.ed->undo_depth() == undos + steps);
}

}  // namespace fa::editor
