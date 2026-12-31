// The Sound panel built headless: what a still one costs, the cursor, the selection and its Escape, the zoomed
// spectrogram computed beside the frame, and the loop points.
#include <doctest.h>

#include <array>
#include <chrono>
#include <cmath>
#include <filesystem>
#include <memory>
#include <string>
#include <thread>
#include <vector>

#include "fa/audio/audio.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/tooling/asset_import.h"
#include "shell.h"
#include "sound_model.h"
#include "sound_panel.h"
#include "sound_player.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::editor::SoundHost;
using fa::editor::SoundModel;
using fa::editor::SoundPanel;
using fa::editor::SoundPlayer;
using toolui::InputEvent;
using toolui::UiKey;

namespace {

constexpr const char* kPatch = "assets/audio/coin.sfx.json";
constexpr const char* kDoc = "assets/audio/coin.audio.json";

struct Window {
    stdfs::path dir;
    fa::CommandRegistry registry;
    fa::Audio audio;
    std::unique_ptr<SoundModel> model;
    std::unique_ptr<SoundPlayer> player;
    std::unique_ptr<fa::editor::Shell> shell;
    SoundPanel panel;
    SoundHost host;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    std::vector<std::string> files;
    std::vector<std::uint32_t> pictures, dropped;
    int saved = 0, edits = 0;
    double time = 0.0;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;

    Window() {
        dir = fa::fs::make_temp_dir("fa_sound_window").value();
        fa::register_asset_commands(registry, dir.string());
        std::string err;
        REQUIRE_MESSAGE(audio.init(false, &err), err);
        model = std::make_unique<SoundModel>(
            dir.string(), [this](const std::string& name, const Json& args) { return registry.call(name, args); });
        model->set_async(false);
        model->set_debounce_ticks(0);
        player = std::make_unique<SoundPlayer>(&audio, [] { return false; });
        shell = std::make_unique<fa::editor::Shell>(dir / "layout.json", dir / "missing.ini", nullptr);
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        host.model = model.get();
        host.player = player.get();
        host.files = &files;
        host.filesRevision = 1;
        host.open = [this](const std::string& rel) { open(rel); };
        host.notify = [](const toolui::Text&, int) {};
        host.save = [this] { ++saved; };
        host.edited = [this](const fa::editor::SoundEditOutcome&) { ++edits; };
        host.picture = [this](int, int, const std::uint8_t*) {
            pictures.push_back(static_cast<std::uint32_t>(pictures.size() + 1));
            return pictures.back();
        };
        host.dropPicture = [this](std::uint32_t id) { dropped.push_back(id); };
    }
    ~Window() {
        panel.release(host.dropPicture);
        player.reset();
        model.reset();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }

    void command(const std::string& name, const Json& args) {
        const fa::CommandResult r = registry.call(name, args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
    }
    void open(const std::string& rel) {
        const bool ok = model->open(rel);
        panel.opened(ok ? std::string() : model->error());
        model->settle();
        settle();
    }
    void open_patch(double seconds = 0.0) {
        command("sfx.preset", Json::object({{"name", "coin"}, {"path", kPatch}}));
        if (seconds > 0.0)
            command("sfx.edit",
                    Json::object({{"path", kPatch}, {"op", "set"}, {"pointer", "/length"}, {"value", seconds}}));
        files = {kPatch};
        open(kPatch);
    }
    void open_document() {
        command("sfx.preset", Json::object({{"name", "coin"}, {"path", kPatch}}));
        command("sfx.render", Json::object({{"path", kPatch}, {"picture", false}}));
        command(
            "audio.create",
            Json::object({{"path", kDoc},
                          {"source", "assets/audio/coin.wav"},
                          {"bake", false},
                          {"steps", Json::array({Json::object({{"type", "loop"}, {"start", 0.05}, {"end", 0.15}})})}}));
        files = {kPatch, kDoc};
        open(kDoc);
    }

    void frame() {
        panel.idle(host, time);
        shell->sync(flags);
        shell->begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = shell->ui();
        toolui::NodeDesc area;
        area.layout.height = 600.0f;
        area.layout.shrink = 0.0f;
        ui.open("sound-area", area);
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
    void press(UiKey key, std::uint8_t modifiers = 0) {
        send(InputEvent::key_down(key, modifiers, time));
        send(InputEvent::key_up(key, modifiers));
    }
    const toolui::Node* node(const std::string& name) {
        for (const auto& [at, id] : panel.nodes())
            if (at == name) return shell->ui().find(id);
        return nullptr;
    }
    void click(float x, float y) {
        time += 1.0;
        send(InputEvent::move(x, y, time));
        send(InputEvent::down(x, y, time));
        send(InputEvent::up(x, y, time));
    }
    void click_on(const std::string& name) {
        const toolui::Node* found = node(name);
        REQUIRE_MESSAGE(found, name);
        click(found->rect.x + found->rect.w * 0.5f, found->rect.y + found->rect.h * 0.5f);
    }
    fa::Vec2 wave_at(double seconds) {
        const auto at = panel.wave_px(shell->ui(), seconds, 0.6);
        REQUIRE(at);
        return *at;
    }
    bool still() {
        toolui::Ui& ui = shell->ui();
        const toolui::FrameNeed need = ui.next_frame(ui.now() + 100.0, {int(kWidth), int(kHeight), 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }
};

}  // namespace

TEST_CASE("the Sound panel: still, it asks for no frame and draws its waveform once") {
    Window w;
    w.settle();
    CHECK(w.still());  // nothing open
    w.open_patch();
    REQUIRE(w.node("snd:wave"));
    CHECK(w.node("snd:spec"));
    CHECK(w.panel.spectrogram_picture() != 0);
    const int drawn = w.panel.waveforms_drawn();
    const std::size_t pictures = w.pictures.size();
    w.settle();
    CHECK(w.panel.waveforms_drawn() == drawn);
    CHECK(w.pictures.size() == pictures);
    CHECK(w.panel.idle(w.host, w.time) < 0.0);
    CHECK(w.still());
    CHECK(w.panel.waveform_columns_read() <= int(Window::kWidth));
}

TEST_CASE("the Sound panel: a click places the cursor without drawing the waveform again; a drag selects") {
    Window w;
    w.open_patch();
    const double length = w.panel.shown_seconds();
    const int drawn = w.panel.waveforms_drawn();
    const fa::Vec2 a = w.wave_at(length * 0.25);
    w.click(a.x, a.y);
    CHECK(w.panel.cursor() == doctest::Approx(length * 0.25).epsilon(0.03));
    CHECK_FALSE(w.panel.has_selection());
    // The keyboard is the waveform's after a press on it, and after one on a button of the panel.
    const std::string keys(w.shell->ui().focus());
    CHECK(keys.ends_with("/wave"));
    w.click_on("snd:fit");
    CHECK(w.shell->ui().focus() == keys);
    CHECK(w.panel.waveforms_drawn() == drawn);

    const fa::Vec2 b = w.wave_at(length * 0.7);
    w.time += 1.0;
    w.send(InputEvent::down(a.x, a.y, w.time));
    w.send(InputEvent::move(b.x, b.y, w.time));
    w.send(InputEvent::up(b.x, b.y, w.time));
    REQUIRE(w.panel.has_selection());
    CHECK(w.panel.selection().first == doctest::Approx(length * 0.25).epsilon(0.03));
    CHECK(w.panel.selection().second == doctest::Approx(length * 0.7).epsilon(0.03));

    // Escape during a drag leaves the selection as it was.
    const auto before = w.panel.selection();
    const fa::Vec2 c = w.wave_at(length * 0.5);
    w.time += 1.0;
    w.send(InputEvent::down(c.x, c.y, w.time));
    w.send(InputEvent::move(b.x, b.y, w.time));
    w.press(UiKey::Escape);
    w.send(InputEvent::up(b.x, b.y, w.time));
    CHECK(w.panel.selection().first == doctest::Approx(before.first));
    CHECK(w.panel.selection().second == doctest::Approx(before.second));
}

TEST_CASE("the Sound panel: Play starts the sound, asks for frames while it is heard and Stop ends it") {
    Window w;
    w.open_patch();
    w.click_on("snd:play");
    CHECK(w.player->playing());
    CHECK(w.panel.heard() == 3);
    CHECK(w.panel.idle(w.host, w.time) == 0.0);
    const int drawn = w.panel.waveforms_drawn();
    for (int i = 0; i < 4; ++i) {
        w.time += 0.02;
        w.frame();
    }
    CHECK(w.panel.waveforms_drawn() == drawn);  // the playhead moves, the waveform stays
    w.click_on("snd:play");
    CHECK_FALSE(w.player->playing());
    w.settle();
    CHECK(w.still());
}

TEST_CASE("the Sound panel: zoomed in, the spectrogram of what is in sight is computed beside the frame") {
    Window w;
    w.open_patch(4.0);
    CHECK_FALSE(w.panel.spectrogram_is_window());
    for (int i = 0; i < 6; ++i) w.click_on("snd:zoom_in");
    CHECK(w.panel.view_length() < w.panel.shown_seconds() * 0.2);
    // More than one may have been started while the zoom changed: until none is left.
    const auto finish = [&w] {
        for (int i = 0; i < 1000 && (!w.panel.spectrogram_is_window() || w.panel.idle(w.host, w.time) >= 0.0); ++i) {
            std::this_thread::sleep_for(std::chrono::milliseconds(10));
            w.time += 0.05;
            w.frame();
        }
    };
    finish();
    CHECK(w.panel.spectrogram_is_window());
    CHECK(w.panel.windows_computed() >= 1);
    w.send(InputEvent::move(1.0f, Window::kHeight - 1.0f, w.time));  // off the button and its tooltip
    w.settle();
    finish();  // the last step of the zoom may have asked for one more
    const int computed = w.panel.windows_computed();
    w.settle();
    CHECK(w.panel.windows_computed() == computed);
    CHECK(w.panel.idle(w.host, w.time) < 0.0);
    CHECK(w.still());
    w.click_on("snd:fit");
    w.settle();
    CHECK_FALSE(w.panel.spectrogram_is_window());
}

TEST_CASE("the Sound panel: a sound forty times longer makes the same nodes and reads no more columns") {
    std::array<std::size_t, 2> nodes{};
    const std::array<double, 2> seconds{0.25, 10.0};
    for (std::size_t n = 0; n < seconds.size(); ++n) {
        Window w;
        w.open_patch(seconds[n]);
        nodes[n] = w.shell->ui().nodes().size();
        CHECK(w.panel.waveform_columns_read() <= int(Window::kWidth));
    }
    CHECK(nodes[1] == nodes[0]);
}

TEST_CASE("the Sound panel: a loop point dragged on the waveform is one edit") {
    Window w;
    w.open_document();
    REQUIRE(w.node("snd:loop_end"));
    const auto before = w.model->loop_seconds();
    REQUIRE(before);
    const toolui::Node* handle = w.node("snd:loop_end");
    const float x = handle->rect.x + handle->rect.w * 0.5f, y = handle->rect.y + handle->rect.h * 0.5f;
    const fa::Vec2 to = w.wave_at(before->second * 0.6);
    w.time += 1.0;
    w.send(InputEvent::move(x, y, w.time));
    w.send(InputEvent::down(x, y, w.time));
    w.send(InputEvent::move(to.x, y, w.time));
    CHECK(w.model->loop_previewing());
    CHECK(w.edits == 0);
    w.send(InputEvent::up(to.x, y, w.time));
    CHECK(w.edits == 1);
    w.model->settle();
    w.settle();
    REQUIRE(w.model->loop_seconds());
    CHECK(w.model->loop_seconds()->second == doctest::Approx(before->second * 0.6).epsilon(0.05));
}

TEST_CASE("the Sound panel: a part of the spectrogram computed while it goes out of sight is collected, and it rests") {
    Window w;
    w.open_patch(4.0);
    for (int i = 0; i < 4; ++i) w.click_on("snd:zoom_in");
    for (int i = 0; i < 1000 && w.panel.window_pending(); ++i) {
        std::this_thread::sleep_for(std::chrono::milliseconds(10));
        w.frame();
    }
    REQUIRE_FALSE(w.panel.window_pending());
    // Another zoom, and one build only: the part it starts is not collected by a build.
    const toolui::Node* button = w.node("snd:zoom_in");
    REQUIRE(button);
    const float x = button->rect.x + button->rect.w * 0.5f, y = button->rect.y + button->rect.h * 0.5f;
    w.time += 1.0;
    w.send(InputEvent::move(x, y, w.time));
    w.send(InputEvent::down(x, y, w.time));
    (void)w.shell->ui().feed(InputEvent::up(x, y, w.time));
    w.frame();
    REQUIRE(w.panel.window_pending());
    w.panel.show_spectrogram(false);
    for (int i = 0; i < 1000 && w.panel.window_pending(); ++i) {
        std::this_thread::sleep_for(std::chrono::milliseconds(10));
        w.panel.idle(w.host, w.time);
    }
    CHECK_FALSE(w.panel.window_pending());
    CHECK(w.panel.idle(w.host, w.time) < 0.0);
}

TEST_CASE("the Sound panel: a number dragged and given up with Escape shows the file's value again") {
    Window w;
    w.open_patch();
    w.panel.show_spectrogram(false);  // room for the fields in the test's window
    w.shell->ui().invalidate();
    w.settle();
    const toolui::Node* field = w.node("snd:field:/length");
    REQUIRE(field);
    REQUIRE(field->visible());
    const Json before = field->value;
    const float x = field->rect.x + field->rect.w * 0.5f, y = field->rect.y + field->rect.h * 0.5f;
    w.time += 1.0;
    w.send(InputEvent::move(x, y, w.time));
    w.send(InputEvent::down(x, y, w.time));
    w.send(InputEvent::move(x + 60.0f, y, w.time));
    REQUIRE(w.model->field_previewing());
    REQUIRE(w.node("snd:field:/length"));
    CHECK(w.node("snd:field:/length")->value != before);
    w.press(UiKey::Escape);
    w.send(InputEvent::up(x + 60.0f, y, w.time));
    CHECK_FALSE(w.model->field_previewing());
    CHECK(w.edits == 0);
    w.settle();
    REQUIRE(w.node("snd:field:/length"));
    CHECK(w.node("snd:field:/length")->value == before);
}
