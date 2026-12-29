// The Music panel built headless: what a still one costs, the notes a pointer draws and removes, what a huge pattern
// costs, what moves while the song plays, the drum grid and the mixer.
#include <doctest.h>

#include <array>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <memory>
#include <string>
#include <vector>

#include "fa/audio/audio.h"
#include "fa/audio/song_helpers.h"
#include "fa/core/command.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/asset_import.h"
#include "imgui.h"
#include "music_model.h"
#include "music_panel.h"
#include "music_preview.h"
#include "music_ui.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::SongRollNote;
using fa::editor::MusicHost;
using fa::editor::MusicModel;
using fa::editor::MusicPanel;
using fa::editor::MusicPreview;
using toolui::InputEvent;
using toolui::UiKey;

namespace {

constexpr const char* kSong = "assets/music/t.song.json";

struct Window {
    stdfs::path dir;
    fa::CommandRegistry registry;
    fa::Audio audio;
    std::unique_ptr<MusicModel> model;
    std::unique_ptr<MusicPreview> preview;
    std::unique_ptr<fa::editor::Shell> shell;
    MusicPanel panel;
    MusicHost host;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    std::vector<std::string> files;
    int saved = 0, edits = 0;
    double time = 0.0;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;

    Window() {
        dir = fa::fs::make_temp_dir("fa_music_window").value();
        fa::register_asset_commands(registry, dir.string());
        std::string err;
        REQUIRE_MESSAGE(audio.init(false, &err), err);
        model = std::make_unique<MusicModel>(
            dir.string(), [this](const std::string& name, const Json& args) { return registry.call(name, args); });
        model->set_async(false);
        model->set_debounce_ticks(0);
        preview = std::make_unique<MusicPreview>(&audio, [] { return false; });
        shell = std::make_unique<fa::editor::Shell>(dir / "layout.json", dir / "missing.ini", nullptr);
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        host.model = model.get();
        host.preview = preview.get();
        host.files = &files;
        host.filesRevision = 1;
        host.open = [this](const std::string& rel) { open(rel); };
        host.notify = [](const std::string&, int) {};
        host.save = [this] { ++saved; };
        host.edited = [this](const fa::editor::MusicEditOutcome& out) {
            if (out.ok && out.step > 0) ++edits;
        };
    }
    ~Window() {
        preview.reset();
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
        settle();
    }
    void create() {
        command("music.create", Json::object({{"path", kSong}, {"picture", false}}));
        files = {kSong};
        open(kSong);
        model->settle();
        settle();
    }

    void frame() {
        panel.idle(host, time);
        shell->sync(flags);
        shell->begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = shell->ui();
        toolui::NodeDesc area;
        area.layout.height = 600.0f;
        area.layout.shrink = 0.0f;
        ui.open("music-area", area);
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
    const toolui::Node* node(const std::string& name) {
        for (const auto& [at, id] : panel.nodes())
            if (at == name) return shell->ui().find(id);
        return nullptr;
    }
    void press_at(fa::Vec2 at, toolui::PointerButton button = toolui::PointerButton::Primary) {
        time += 1.0;
        send(InputEvent::move(at.x, at.y, time));
        send(InputEvent::down(at.x, at.y, time, button));
    }
    void release_at(fa::Vec2 at, toolui::PointerButton button = toolui::PointerButton::Primary) {
        send(InputEvent::up(at.x, at.y, time, button));
    }
    void drag(fa::Vec2 from, fa::Vec2 to) {
        press_at(from);
        send(InputEvent::move(to.x, to.y, time));
        release_at(to);
    }
    void click_on(const std::string& name) {
        const toolui::Node* found = node(name);
        REQUIRE_MESSAGE(found, name);
        const fa::Vec2 centre{found->rect.x + found->rect.w * 0.5f, found->rect.y + found->rect.h * 0.5f};
        press_at(centre);
        release_at(centre);
    }
    fa::Vec2 note_at(double tick, int pitch) {
        const auto at = panel.note_px(shell->ui(), tick, pitch);
        REQUIRE(at);
        return *at;
    }
    std::size_t notes() const { return model->notes(panel.track(), panel.pattern()).size(); }
    bool still() {
        toolui::Ui& ui = shell->ui();
        const toolui::FrameNeed need = ui.next_frame(ui.now() + 100.0, {int(kWidth), int(kHeight), 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }
    // The pointer is left where nothing lights up under it: a tooltip that is due would be a frame.
    void rest() {
        time += 1.0;
        send(InputEvent::move(1.0f, kHeight - 1.0f, time));
        settle();
    }
};

}  // namespace

TEST_CASE("the Music panel: still, it asks for no frame and draws its roll once") {
    Window w;
    w.settle();
    CHECK(w.still());  // nothing open
    w.create();
    REQUIRE(w.node("mus:roll"));
    CHECK(w.node("mus:velocity_lane"));
    w.rest();
    const int drawn = w.panel.rolls_drawn();
    CHECK(drawn > 0);
    w.settle();
    CHECK(w.panel.rolls_drawn() == drawn);
    CHECK(w.panel.idle(w.host, w.time) < 0.0);
    CHECK(w.still());
}

TEST_CASE("the Music panel: a drag draws a note, Escape leaves the pattern as it was, a right click removes it") {
    Window w;
    w.create();
    const std::size_t before = w.notes();
    const int pitch = w.panel.pitch_top() - 3;
    REQUIRE_FALSE(w.panel.track().empty());

    w.drag(w.note_at(1200, pitch), w.note_at(1700, pitch));
    CHECK(w.notes() == before + 1);
    CHECK(w.edits == 1);

    // Escape while a second note is being drawn.
    w.press_at(w.note_at(2900, pitch));
    w.send(InputEvent::move(w.note_at(3500, pitch).x, w.note_at(3500, pitch).y, w.time));
    w.send(InputEvent::key_down(UiKey::Escape, 0, w.time));
    w.send(InputEvent::key_up(UiKey::Escape, 0));
    w.release_at(w.note_at(3500, pitch));
    CHECK(w.notes() == before + 1);
    CHECK(w.edits == 1);

    const fa::Vec2 on = w.note_at(1100, pitch);
    w.press_at(on, toolui::PointerButton::Secondary);
    w.release_at(on, toolui::PointerButton::Secondary);
    CHECK(w.notes() == before);
    CHECK(w.edits == 2);

    // The Delete key removes what is selected, also after a button of the toolbar was used.
    w.drag(w.note_at(1200, pitch), w.note_at(1700, pitch));
    REQUIRE(w.notes() == before + 1);
    w.click_on("mus:zoom_out");
    w.send(InputEvent::key_down(UiKey::Delete, 0, w.time));
    w.send(InputEvent::key_up(UiKey::Delete, 0));
    CHECK(w.notes() == before);
    CHECK(w.edits == 4);

    // Space plays after a click in the panel.
    const toolui::Node* roll = w.node("mus:roll");
    REQUIRE(roll);  // a click on its ruler moves the cursor only
    const fa::Vec2 ruler{roll->rect.x + 200.0f, roll->rect.y + 6.0f};
    w.press_at(ruler);
    w.release_at(ruler);
    w.send(InputEvent::key_down(UiKey::Space, 0, w.time));
    w.send(InputEvent::key_up(UiKey::Space, 0));
    CHECK(w.preview->playing());
    CHECK(w.notes() == before);
}

TEST_CASE("the Music panel: a pattern of 50000 notes costs what the notes in sight cost") {
    const auto measure = [](int count) {
        Window w;
        w.create();
        w.model->set_debounce_ticks(1000000);  // no render of a song this long
        std::vector<SongRollNote> notes;
        for (int i = 0; i < count; ++i) {
            SongRollNote n;
            n.tick = std::int64_t{i / 3} * 40;  // three at once: a pattern is at most 256 bars
            n.duration = 40;
            n.pitch = 55 + (i % 3) * 4;
            n.velocity = 90;
            notes.push_back(n);
        }
        const std::string track = w.panel.track(), pattern = w.panel.pattern();
        const auto out = w.model->set_notes(track, pattern, notes, (count / 3 * 40) / 3840 + 1);
        REQUIRE_MESSAGE(out.ok, out.error);
        w.settle();
        REQUIRE(w.panel.roll().notes().size() == static_cast<std::size_t>(count));
        const fa::Vec2 at = w.note_at(1000, w.panel.pitch_top() - 1);
        w.press_at(at);
        w.release_at(at);
        w.settle();
        struct Cost {
            int drawn;
            std::size_t read, pointer, nodes;
        };
        return Cost{w.panel.notes_drawn(), w.panel.notes_read(), w.panel.pointer_read(), w.shell->ui().nodes().size()};
    };
    const auto few = measure(3000);
    const auto huge = measure(50000);
    CHECK(huge.drawn > 0);
    CHECK(huge.drawn < 3000);
    CHECK(huge.read < 3500);
    CHECK(huge.pointer < 3500);
    CHECK(huge.drawn == few.drawn);
    CHECK(huge.nodes == few.nodes);
}

TEST_CASE("the Music panel: Play asks for frames while the song is heard and draws no roll again; Stop ends it") {
    Window w;
    w.create();
    w.click_on("mus:play");
    CHECK(w.preview->playing());
    CHECK(w.panel.idle(w.host, w.time) == 0.0);
    w.settle();
    const int drawn = w.panel.rolls_drawn();
    for (int i = 0; i < 4; ++i) {
        w.time += 0.02;
        w.frame();
    }
    CHECK(w.panel.rolls_drawn() == drawn);
    w.click_on("mus:tab_mixer");
    for (int i = 0; i < 40; ++i) {
        w.time += 0.02;
        w.frame();
    }
    REQUIRE_FALSE(w.panel.levels().empty());
    CHECK(w.panel.levels().back() > 0.01f);  // the mix is heard on its meter
    w.click_on("mus:play");
    CHECK_FALSE(w.preview->playing());
    w.rest();
    CHECK(w.still());
}

TEST_CASE("the Music panel: a click on the drum grid is one step, and the Mixer mutes a track") {
    Window w;
    w.create();
    w.click_on("mus:tab_drums");
    REQUIRE(w.node("mus:drumgrid"));
    const auto cell = w.panel.drum_px(w.shell->ui(), "snare", 1);
    REQUIRE(cell);
    w.press_at(*cell);
    w.release_at(*cell);
    CHECK(w.edits == 1);
    const auto grid = fa::editor::music_drum_grid(*w.model->pattern(w.panel.drum_track(), w.panel.drum_pattern()));
    REQUIRE(grid);
    CHECK(grid->at("snare", 1, w.model->doc()->meter) == 'x');
    w.rest();
    CHECK(w.still());

    w.click_on("mus:tab_mixer");
    REQUIRE(w.node("mus:mute:arp"));
    w.click_on("mus:mute:arp");
    CHECK(w.edits == 2);
    REQUIRE(w.model->track("arp"));
    CHECK(w.model->track("arp")->mute);
    w.rest();
    w.model->settle();
    w.settle();
    CHECK(w.still());

    w.click_on("mus:tab_arrangement");
    CHECK(w.node("mus:timeline"));
    w.rest();
    CHECK(w.still());
}

TEST_CASE("the Music panel: what a track plays is edited when the text is kept, and Escape takes it back") {
    Window w;
    w.create();
    w.click_on("mus:tab_arrangement");
    REQUIRE(w.model->doc()->sections.size() >= 2);
    const std::string section = w.model->doc()->sections[0].name, track = w.model->doc()->tracks[0].name;
    const std::string name = "mus:entries:" + section + ":" + track;
    const auto field = [&] {
        for (const auto& [at, id] : w.panel.nodes())
            if (at == name) return std::string(id);
        return std::string();
    };
    const auto type = [&](const char* text) {
        REQUIRE_FALSE(field().empty());
        w.shell->ui().set_focus(field());
        w.frame();
        w.time += 1.0;
        w.send(InputEvent::typed(text, w.time));
    };
    const auto press = [&](UiKey key) {
        w.send(InputEvent::key_down(key, 0, w.time));
        w.send(InputEvent::key_up(key, 0));
    };
    const std::string before = w.model->json().dump();

    type("rest");
    CHECK(w.edits == 0);
    CHECK(w.model->json().dump() == before);
    press(UiKey::Escape);
    w.shell->ui().set_focus("");
    w.settle();
    CHECK(w.edits == 0);
    CHECK(w.model->json().dump() == before);

    type("rest");
    press(UiKey::Enter);
    CHECK(w.edits == 1);
    CHECK(w.model->json().dump() != before);

    // Another section is picked while the text is typed: it is kept for the one it was typed for.
    w.shell->ui().set_focus("");
    w.settle();
    const std::string one = w.model->json().dump();
    type("rest*2");
    CHECK(w.model->json().dump() == one);
    w.panel.select_section(1);
    w.shell->ui().set_focus("");
    w.settle();
    CHECK(w.edits == 2);
    CHECK(w.model->json()["sections"][0]["play"][track] == "rest*2");

    // Another tab while the text is typed: the field is gone, and its text is kept too.
    w.panel.select_section(0);
    w.settle();
    type("rest*3");
    CHECK(w.edits == 2);
    w.panel.show_tab(MusicPanel::Tab::Mixer);
    w.shell->ui().invalidate();
    w.settle();
    CHECK(w.edits == 3);
    CHECK(w.model->json()["sections"][0]["play"][track] == "rest*3");

    // A quick tap on a button (down and up before a frame) takes the focus from the field: both edits are made.
    w.panel.show_tab(MusicPanel::Tab::Arrangement);
    w.shell->ui().invalidate();
    w.settle();
    const auto tap = [&](const std::string& button) {
        const toolui::Node* found = w.node(button);
        REQUIRE_MESSAGE(found, button);
        const fa::Vec2 at{found->rect.x + found->rect.w * 0.5f, found->rect.y + found->rect.h * 0.5f};
        w.time += 1.0;
        (void)w.shell->ui().feed(InputEvent::move(at.x, at.y, w.time));
        (void)w.shell->ui().feed(InputEvent::down(at.x, at.y, w.time));
        (void)w.shell->ui().feed(InputEvent::up(at.x, at.y, w.time));
        w.settle();
    };
    type("rest*4");
    tap("mus:sec_down:" + section);
    CHECK(w.edits == 5);
    CHECK(w.model->doc()->sections[1].name == section);
    CHECK(w.model->json()["sections"][1]["play"][track] == "rest*4");
}

TEST_CASE("the Music panel: Shift and a click take a note out of the selection, and drag nothing") {
    Window w;
    w.create();
    const int pitch = w.panel.pitch_top() - 3;
    w.drag(w.note_at(1200, pitch), w.note_at(1700, pitch));
    w.drag(w.note_at(2900, pitch - 2), w.note_at(3400, pitch - 2));
    const std::string before = w.model->json().dump();
    const int edits = w.edits;
    const auto shift_drag = [&](fa::Vec2 from, fa::Vec2 to) {
        w.time += 1.0;
        w.send(InputEvent::move(from.x, from.y, w.time));
        w.send(InputEvent::down(from.x, from.y, w.time, toolui::PointerButton::Primary, toolui::mods::kShift));
        w.send(InputEvent::move(to.x, to.y, w.time, toolui::mods::kShift));
        w.send(InputEvent::up(to.x, to.y, w.time, toolui::PointerButton::Primary, toolui::mods::kShift));
    };
    const fa::Vec2 first = w.note_at(1100, pitch), second = w.note_at(2900, pitch - 2);
    w.press_at(first);
    w.release_at(first);
    shift_drag(second, second);
    REQUIRE(w.panel.selected_count() == 2);
    shift_drag(second, w.note_at(2900, pitch - 5));
    CHECK(w.panel.selected_count() == 1);
    CHECK(w.edits == edits);
    CHECK(w.model->json().dump() == before);
}

TEST_CASE("the Music panel: Ctrl+S while a text is typed in a field saves what was typed") {
    namespace fe = fa::editor;
    const stdfs::path dir(fa::fs::make_temp_dir("fa_music_save").value());
    stdfs::create_directories(dir / "scenes");
    std::ofstream(dir / "factoria.json", std::ios::binary)
        << R"({"format":"factoria.project/1","name":"M","id":"com.example.m",)"
        << R"("mainScene":"scenes/main.scene.json"})";
    std::ofstream(dir / "scenes" / "main.scene.json", std::ios::binary)
        << R"({"format":"factoria.scene/1","entities":[]})";
    auto ed = std::make_unique<fe::Editor>(fa::EditorOptions{});
    ed->engine_ = std::make_unique<fa::Engine>();
    fa::EngineConfig config;
    config.projectDir = dir.generic_string();
    config.headless = true;
    config.graphics = false;
    config.hotReload = false;
    config.editorMode = true;
    std::string err;
    REQUIRE_MESSAGE(ed->engine_->init(config, nullptr, &err), err);
    ed->projectDir_ = dir.generic_string();
    ImGuiContext* imgui = ImGui::CreateContext();
    ed->shell_ = std::make_unique<fe::Shell>(dir / ".factoria" / "layout.json", dir / ".factoria" / "imgui.ini",
                                             [](std::size_t) {});
    ed->shell_->set_panel_body("music", [&] { ed->declare_music_panel(); });
    const auto frame = [&] {
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        auto flags = ed->panel_flags();
        ed->shell_->sync(flags);
        ed->update_music_panel();
        ed->shell_->begin(1400, 900, 1.0f, 0.0f);
        ed->shell_->declare_dock();
        ed->shell_->end(flags);
    };
    const auto settle = [&] {
        for (int i = 0; i < 8; ++i) frame();
    };
    fa::register_asset_commands(ed->engine_->commands(), dir.string());
    REQUIRE(ed->engine_->commands().call("music.create", Json::object({{"path", kSong}, {"picture", false}})).ok);
    REQUIRE(ed->open_music_document(kSong));
    ed->shell_->layout().maximize("music");
    settle();
    toolui::Ui& ui = ed->shell_->ui();
    const auto node = [&](const std::string& name) {
        for (const auto& [at, id] : ed->music_.panel->nodes())
            if (at == name) return std::string(id);
        return std::string();
    };
    const auto tab = node("mus:tab_arrangement");
    REQUIRE_FALSE(tab.empty());
    ed->music_.panel->show_tab(MusicPanel::Tab::Arrangement);
    ui.invalidate();
    settle();
    const std::string section = ed->music_.model->doc()->sections[0].name;
    const std::string track = ed->music_.model->doc()->tracks[0].name;
    const std::string field = node("mus:entries:" + section + ":" + track);
    REQUIRE_FALSE(field.empty());
    const auto on_disk = [&] {
        std::ifstream in(dir / kSong, std::ios::binary);
        return Json::parse(in)["sections"][0]["play"][track];
    };
    double at = 1.0;
    const auto type = [&](const char* text) {
        ui.set_focus(field);
        frame();
        (void)ui.feed(InputEvent::typed(text, at += 1.0));
        settle();
    };

    // The toolkit's key, as on Windows and Linux.
    type("rest");
    CHECK_FALSE(on_disk() == "rest");
    const std::uint8_t primary = ui.input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl;
    CHECK(ui.feed(InputEvent::key_down(UiKey::S, primary, at += 1.0)).used);
    (void)ui.feed(InputEvent::key_up(UiKey::S, primary));
    settle();
    CHECK(on_disk() == "rest");
    CHECK(ui.focus() == field);

    // File > Save, which is also what the system menu's Cmd+S runs.
    ui.set_focus("");
    settle();
    type("rest*2");
    CHECK_FALSE(on_disk() == "rest*2");
    ed->save_focused_document();
    settle();
    CHECK(on_disk() == "rest*2");

    ed->music_release();
    ed->shell_.reset();
    ed->engine_->shutdown();
    ed.reset();
    ImGui::DestroyContext(imgui);
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}
