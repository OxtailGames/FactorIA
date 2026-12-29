// The Animation panel's 3D view built headless: what a still one costs and when it asks for a frame, the keys a pointer
// drags and Delete removes (one undo step each), Escape, playback, the picture of the posed model, the ids of what an
// agent may not press, and what a clip of 100,000 keys costs. The model and its commands are tested in anim3d_tests.cpp.
#include <chrono>
#include <cmath>
#include <cstdio>
#include <filesystem>
#include <format>
#include <fstream>
#include <memory>
#include <random>
#include <string>
#include <thread>

#include "fa/editor/agent_ui.h"
#include "anim3d_view.h"
#include "doctest.h"
#include "editor_internal.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/asset_import.h"
#include "imgui.h"

using namespace fa;
using namespace fa::editor;

namespace {

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using toolui::InputEvent;
using toolui::UiKey;

constexpr const char* kRig = "assets/models/hero.rig.glb";
constexpr const char* kClip = "anim/test.anim.json";

std::string person() {
    return R"({"format":"factoria.model/1","nodes":[
        {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
        {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso"},
        {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
        {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head"},
        {"op":"box","size":[0.7,0.1,0.1],"position":[0.55,1.5,0],"part":"arm_l"},
        {"op":"box","size":[0.7,0.1,0.1],"position":[-0.55,1.5,0],"part":"arm_r"},
        {"op":"box","size":[0.14,0.9,0.14],"position":[0.11,0.45,0],"part":"leg_l"},
        {"op":"box","size":[0.14,0.9,0.14],"position":[-0.11,0.45,0],"part":"leg_r"}]})";
}

// A project with one clip of `bones` rotation tracks of `keys` keys each. With `rigged`, the tracks are of the bones of
// a humanoid rig and the clip opens posed; without, of bones b0, b1... and no picture.
struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    ImGuiContext* imgui = nullptr;
    std::array<bool, kShellPanels> on{};
    std::array<bool*, kShellPanels> flags{};
    std::vector<std::string> names;  // the bone of each track
    double time = 0.0;
    static constexpr float kWidth = 1280.0f, kHeight = 800.0f;

    Rig(int bones, int keys, bool rigged) {
        dir = stdfs::temp_directory_path() / ("fa_anim3d_view_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        stdfs::create_directories(dir / "anim");
        stdfs::create_directories(dir / "assets/models");
        write("factoria.json", R"({"format":"factoria.project/1","name":"Anim","id":"com.example.anim",)"
                               R"("mainScene":"scenes/main.scene.json"})");
        write("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[]})");
        write("assets/models/hero.model.json", person());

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
        register_asset_commands(ed->engine_->commands(), c.projectDir);
        if (rigged) {
            call("rig.create", Json{{"path", "assets/models/hero.rig.json"},
                                    {"model", "assets/models/hero.model.json"},
                                    {"template", "humanoid"}});
            call("anim3d.generate", Json{{"rig", kRig}, {"kind", "walk"}, {"out", "anim/walk.anim.json"}});
            const Json walk = Json::parse(read("anim/walk.anim.json"));
            for (const Json& track : walk.at("tracks")) {
                const std::string bone = track.value("bone", std::string());
                if (static_cast<int>(names.size()) >= bones) break;
                if (!bone.empty() && std::find(names.begin(), names.end(), bone) == names.end()) names.push_back(bone);
            }
        } else {
            for (int b = 0; b < bones; ++b) names.push_back("b" + std::to_string(b));
        }
        REQUIRE(static_cast<int>(names.size()) == bones);
        Json tracks = Json::array();
        for (const std::string& bone : names) {
            Json list = Json::array();
            for (int i = 0; i < keys; ++i)
                list.push_back(Json::object({{"t", i * 0.25}, {"value", Json::array({(i % 7) * 3.0, 0.0, 0.0})}}));
            tracks.push_back(Json::object({{"bone", bone}, {"channel", "rotation"}, {"keys", list}}));
        }
        write(kClip, Json::object({{"format", "factoria.anim3d/1"},
                                   {"duration", std::max(1.0, keys * 0.25)},
                                   {"loop", true},
                                   {"tracks", tracks}})
                         .dump());

        imgui = ImGui::CreateContext();
        ed->shell_ = std::make_unique<Shell>(dir / ".factoria" / "layout.json", dir / ".factoria" / "imgui.ini",
                                             [](std::size_t) {});
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        REQUIRE(ed->open_anim3d_clip(kClip, rigged ? kRig : ""));
        settle();
    }
    ~Rig() {
        ed->anim3dView_.reset();
        ed->anim3d_.model.reset();
        ed->animClips_.reset();
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        ImGui::DestroyContext(imgui);
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }
    void write(const char* rel, const std::string& text) const { std::ofstream(dir / rel, std::ios::binary) << text; }
    std::string read(const char* rel) const {
        std::ifstream in(dir / rel, std::ios::binary);
        return {std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
    }
    std::string clip_text() const { return read(kClip); }
    std::size_t keys_of(std::size_t track) const {
        const Json doc = Json::parse(clip_text());
        return doc.at("tracks").at(track).at("keys").size();
    }
    void call(const char* name, const Json& args) const {
        const CommandResult r = ed->engine_->commands().call(name, args);
        REQUIRE_MESSAGE(r.ok, name << ": " << r.error.dump());
    }

    void frame() {
        ed->time_ = time;
        ed->uiFrame_ += 1;
        ed->animating_ = false;
        ed->wakes_.begin_frame(time);
        if (ed->anim3dView_) ed->anim3dView_->update(time);
        ed->shell_->sync(flags);
        ed->shell_->begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = ed->shell_->ui();
        toolui::NodeDesc area;
        area.layout.height = 760.0f;
        area.layout.shrink = 0.0f;
        area.input.keepsKeyboard = true;  // as its room in the dock
        ui.open("anim-area", area);
        ed->declare_animation_panel();
        ui.close();
        ed->shell_->end(flags);
    }
    void settle() {
        for (int i = 0; i < 8; ++i) frame();
    }
    // The threads of the view (the lists, the picture) end on their own: frames run until none is left.
    void finish_jobs() {
        // The frames that settle the panel may start one more picture: again until they start none.
        for (int again = 0; again < 20; ++again) {
            for (int i = 0; i < 2000 && view().rendering(); ++i) {
                std::this_thread::sleep_for(std::chrono::milliseconds(5));
                frame();
            }
            settle();
            if (!view().rendering()) break;
        }
        REQUIRE_FALSE(view().rendering());
    }
    void send(const InputEvent& event) {
        (void)ed->shell_->ui().feed(event);
        frame();
        frame();
    }
    Anim3DView& view() { return ed->anim_view3d(); }
    Vec2 at(const std::string& name) {
        const auto rect = view().sheet().rect_of(name, false);
        REQUIRE_MESSAGE(rect, name);
        return {rect->x + rect->w * 0.5f, rect->y + rect->h * 0.5f};
    }
    std::string key_name(std::size_t track, int ms) const {
        return "a3:key:" + names[track] + ":0:" + std::to_string(ms);
    }
    const toolui::Node* node(const std::string& name) {
        for (const auto& [n, id] : view().nodes())
            if (n == name) return ed->shell_->ui().find(id);
        return nullptr;
    }
    // The id the node has in the editor: here the panel is declared outside its dock.
    static std::string docked(std::string id) {
        constexpr std::string_view kHere = "editor/anim-area/";
        REQUIRE_MESSAGE(id.starts_with(kHere), id);
        return "editor/dock/panel/animation/area/" + id.substr(kHere.size());
    }
    std::string id_of(const std::string& name) {
        for (const auto& [n, id] : view().nodes())
            if (n == name) return id;
        return {};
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
        const char* owner = ed->wakes_.next().second;
        // Without a watcher of the project's files, the view asks to look at them again (files_due).
        const bool woken = owner != nullptr && std::string(owner) != "files";
        return !need.build && !need.draw && need.wakeIn < 0.0 && !ed->animating_ && !woken;
    }
    void rest() {
        time += 1.0;
        send(InputEvent::move(1.0f, kHeight - 1.0f, time));
        settle();
    }
};

}  // namespace

TEST_CASE("the Animation panel, 3D: still, it asks for no frame, builds its rows once and draws its picture once") {
    Rig r(3, 5, true);
    r.finish_jobs();
    REQUIRE(r.view().sheet_shown());
    for (const char* name : {"a3:play", "a3:tool:rotate", "a3:tool:ik", "a3:interp", "a3:delete"}) {
        CAPTURE(name);
        const toolui::Node* found = r.node(name);
        REQUIRE(found);
        CHECK(found->role != toolui::Role::None);
        CHECK_FALSE(found->name.empty());
    }
    CHECK(r.ed->anim3d_.renderCount > 0);
    r.rest();
    r.finish_jobs();
    const std::uint64_t builds = r.view().builds();
    const std::uint64_t pictures = r.view().sheet().pictures();
    const auto rendered = r.ed->anim3d_.renderCount;
    CHECK(builds > 0);
    r.settle();
    CHECK(r.view().builds() == builds);
    CHECK(r.view().sheet().pictures() == pictures);
    CHECK(r.ed->anim3d_.renderCount == rendered);
    CHECK(r.still());
}

TEST_CASE("the Animation panel, 3D: playing asks for frames and moves the playhead without new rows; paused, none") {
    Rig r(3, 5, true);
    r.finish_jobs();
    const std::uint64_t builds = r.view().builds();
    r.click("a3:play");
    REQUIRE(r.ed->anim3d_.playing);
    const double from = r.ed->anim3d_.playhead;
    for (int i = 0; i < 5; ++i) {
        r.time += 0.05;
        r.frame();
    }
    CHECK(r.ed->anim3d_.playhead > from);
    CHECK_FALSE(r.still());
    CHECK(r.view().builds() == builds);
    r.click("a3:play");
    REQUIRE_FALSE(r.ed->anim3d_.playing);
    r.rest();
    r.finish_jobs();
    CHECK(r.still());
    // Covered or closed: the panel is not the shell's front one here, so the editor's own update stops it.
    r.click("a3:play");
    REQUIRE(r.ed->anim3d_.playing);
    r.ed->update_animation_panel();
    CHECK_FALSE(r.ed->anim3d_.playing);
}

TEST_CASE("the Animation panel, 3D: a drag moves a key in one undo step, Escape writes nothing, Delete removes it") {
    Rig r(2, 5, true);
    r.finish_jobs();
    REQUIRE(r.view().sheet_shown());
    const std::string before = r.clip_text();
    const std::size_t depth = r.ed->undo_depth();

    // Escape in the middle of a drag.
    Vec2 key = r.at(r.key_name(0, 250));
    const Vec2 to{r.at(r.key_name(0, 500)).x, key.y};
    r.press_at(key);
    r.send(InputEvent::move(to.x, to.y, r.time));
    r.send(InputEvent::key_down(UiKey::Escape, 0, r.time));
    r.send(InputEvent::key_up(UiKey::Escape, 0));
    r.release_at(to);
    CHECK(r.clip_text() == before);
    CHECK(r.ed->undo_depth() == depth);

    // Half way between two keys: the key moves there in one step.
    key = r.at(r.key_name(0, 250));
    const Vec2 half{(key.x + r.at(r.key_name(0, 500)).x) * 0.5f, key.y};
    r.press_at(key);
    r.send(InputEvent::move(half.x, half.y, r.time));
    r.release_at(half);
    CHECK(r.clip_text() != before);
    CHECK(r.ed->undo_depth() == depth + 1);
    REQUIRE(r.ed->anim3d_.selection.size() == 1);

    const std::size_t keys = r.keys_of(0);
    r.click("a3:delete");
    CHECK(r.keys_of(0) == keys - 1);
    CHECK(r.ed->undo_depth() == depth + 2);
    r.ed->undo();
    r.ed->undo();
    r.settle();
    CHECK(Json::parse(r.clip_text()).at("tracks") == Json::parse(before).at("tracks"));
}

TEST_CASE("the Animation panel, 3D: the keys answer after a press") {
    Rig r(1, 3, false);
    REQUIRE(r.view().sheet_shown());
    const std::size_t keys = r.keys_of(0);
    const Vec2 key = r.at(r.key_name(0, 250));
    r.press_at(key);
    r.release_at(key);
    r.key(UiKey::Delete);
    CHECK(r.keys_of(0) == keys - 1);
    // From the buttons too: Space plays.
    r.click("a3:fit");
    r.key(UiKey::Space);
    CHECK(r.ed->anim3d_.playing);
    r.key(UiKey::Space);
    CHECK_FALSE(r.ed->anim3d_.playing);
    // A clip that got shorter does not leave the playhead past its end.
    r.ed->anim3d_.playhead = 1000.0;
    r.ed->shell_->ui().invalidate();
    r.frame();
    CHECK(r.ed->anim3d_.playhead < 100.0);
}

TEST_CASE("the Animation panel, 3D: what replaces a file is the person's, under the id of its own node") {
    Rig r(2, 3, true);
    r.finish_jobs();
    for (const char* section : {"a3:section:generate", "a3:section:retarget"}) {
        const toolui::Node* header = r.node(section);
        REQUIRE_MESSAGE(header, section);
        r.ed->shell_->ui().scroll_into_view(header->id);
        r.settle();
        r.click(section);
    }
    const std::string replace = r.id_of("a3:genreplace");
    REQUIRE_FALSE(replace.empty());
    CHECK(agent_node_access(Rig::docked(replace), {}, true, false).person);
    for (const char* name : {"a3:generate", "a3:retarget"}) {
        const std::string id = r.id_of(name);
        REQUIRE_MESSAGE(!id.empty(), name);
        CAPTURE(id);
        CHECK_FALSE(agent_node_access(Rig::docked(id), {}, true, false).person);
    }
    // Ticked, the two buttons become the ones that replace.
    r.ed->shell_->ui().scroll_into_view(r.node("a3:genreplace")->id);
    r.settle();
    r.click("a3:genreplace");
    REQUIRE(r.ed->anim3d_.replaceOutput);
    for (const char* name : {"a3:generate", "a3:retarget"}) {
        const std::string id = r.id_of(name);
        REQUIRE_MESSAGE(!id.empty(), name);
        CAPTURE(id);
        CHECK(agent_node_access(Rig::docked(id), {}, true, false).person);
    }
}

TEST_CASE("the Animation panel, 3D: a clip of 100,000 keys opens, plays and scrolls without its keys being all drawn") {
    Rig r(200, 500, false);
    REQUIRE(r.view().sheet_shown());
    const std::uint64_t builds = r.view().builds();
    // Keys of one pixel are one mark, and only the rows in sight are drawn: far fewer marks than keys.
    CHECK(r.view().sheet().keys_drawn() < 20000);
    r.click("a3:play");
    for (int i = 0; i < 10; ++i) {
        r.time += 0.03;
        r.frame();
    }
    CHECK(r.view().builds() == builds);  // the playhead moves alone
    r.click("a3:play");
    r.rest();
    CHECK(r.view().builds() == builds);
    CHECK(r.still());
}
