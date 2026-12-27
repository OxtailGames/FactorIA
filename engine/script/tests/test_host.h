// Minimal ScriptHost for tests: owns world/input/audio/physics/commands, no renderer, no fa_runtime.
#pragma once

#include <chrono>
#include <ctime>
#include <filesystem>
#include <fstream>
#include <thread>

#include "fa/audio/audio.h"
#include "fa/audio/snapshots.h"
#include "fa/core/fs.h"
#include "fa/core/i18n.h"
#include "fa/physics/physics.h"
#include "fa/platform/clipboard.h"
#include "fa/platform/input.h"
#include "fa/platform/websocket.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_attachment.h"
#include "fa/scene/localize.h"
#include "fa/scene/serialize.h"
#include "fa/scene/video.h"
#include "fa/script/script.h"
#include "fa/services/fake_platform.h"
#include "fa/services/platform_commands.h"

namespace fa::test {

// A platform backend whose name is not "fake": for the trust rule it is a real store (a plugin). Answers at once and counts the requests
// it was given, so a test sees whether a refused call reached it.
class StoreLikeBackend final : public PlatformBackend {
public:
    int requests = 0;
    std::string name() const override { return "teststore"; }
    std::vector<std::string> services() const override { return platform_services_all(); }
    void request(std::uint64_t id, const std::string&, const Json&, const PlatformSink& sink) override {
        ++requests;
        sink.complete(id, Json::object());
    }
};

// The Steam plugin as far as the script sees it: backend "steam" with the integrity service. A ticket is "ticket-<n>", numbered
// from 1 as the plugin makes them, so a test counts how many the script asked for.
class SteamLikeBackend final : public PlatformBackend {
public:
    int tickets = 0;
    std::string name() const override { return "steam"; }
    std::vector<std::string> services() const override {
        std::vector<std::string> all = platform_services_all();
        all.push_back("integrity");
        return all;
    }
    void request(std::uint64_t id, const std::string& method, const Json&, const PlatformSink& sink) override {
        if (method == "integrity.token") {
            sink.complete(id, Json::object({{"token", "ticket-" + std::to_string(++tickets)}}));
            return;
        }
        sink.complete(id, Json::object());
    }
};

inline void write_file(const std::filesystem::path& root, const std::string& rel, const std::string& text) {
    auto p = root / rel;
    std::filesystem::create_directories(p.parent_path());
    std::ofstream(p, std::ios::binary) << text;
}

struct TestHost : ScriptHost {
    std::filesystem::path root;
    World w;
    Input in;
    Audio au;
    Physics ph;
    CommandRegistry cmds;
    PlatformServices platformServices;  // the fake store, with the platform.* commands; the catalog is proj["platform"]
    I18n loc;  // proj["localization"] {defaultLanguage, languages}; the tables are read by start()
    Json proj = Json::object();
    ScriptSystem scripts;
    double fdt = 1.0 / 60.0;
    std::uint64_t framesRun = 0;  // step_frames calls scripts.end_frame with it
    std::string pendingScene;
    bool quitRequested = false;
    std::string initError;
    // What the host answers to ScriptSystem::set_project_trusted: a test project is trusted unless a test says otherwise.
    bool projectIsTrusted = true;
    // The app id the saves' secret store uses (ScriptHost::storage_secret_store_app); empty: no store, the v1 key.
    std::string storeApp;

    explicit TestHost(const std::string& tag, const Json& settings = Json::object()) {
        ensure_builtin_components();
        scripts.set_project_trusted([this] { return projectIsTrusted; });
        root = fs::make_temp_dir("fa_script_test_" + tag).value();
        fs::set_project_root(root);
        fs::set_user_dir(root / "save");
        proj = settings;
        if (!proj.contains("input"))
            proj["input"] = Json::object({{"actions", Json::object({{"jump", Json::array({"Space"})},
                                                                    {"move_left", Json::array({"A"})},
                                                                    {"move_right", Json::array({"D"})}})}});
        in.set_actions(proj["input"]["actions"]);
        if (proj["input"].contains("schemes")) in.set_key_schemes(proj["input"]["schemes"]);
        au.init(false, nullptr);
        au.set_clock(&w);
        if (proj.contains("audio"))
            au.set_snapshots(parse_audio_settings(proj["audio"]).snapshots);  // as the Engine does
        ph.init(PhysicsSettings{});
        if (auto catalog = load_platform_catalog(proj.contains("platform") ? proj["platform"] : Json()); catalog.ok())
            platformServices.set_catalog(std::move(catalog.value()));
        if (auto network = load_network(proj.contains("network") ? proj["network"] : Json()); network.ok())
            platformServices.set_network(std::move(network.value()));  // the hosts http.fetch may call: proj["network"]
        platformServices.set_date_source([this] { return scripts.today(); });  // as the Engine does
        platformServices.set_backend(std::make_unique<FakeBackend>(), "the test host always uses the fake");
        register_platform_commands(cmds, platformServices);
        if (proj.contains("localization")) {
            const Json& l = proj["localization"];
            loc.configure(l.value("defaultLanguage", std::string()), l.value("languages", std::vector<std::string>()));
        }
    }
    ~TestHost() override {
        scripts.shutdown();
        std::error_code ec;
        std::filesystem::remove_all(root, ec);
    }
    bool start() {
        fs::set_project_root(root);
        if (loc.enabled()) loc.load_tables();
        return scripts.init(*this, &initError);
    }
    void file(const std::string& rel, const std::string& text) { write_file(root, rel, text); }

    World& world() override { return w; }
    Input& input() override { return in; }
    Audio& audio() override { return au; }
    Physics& physics() override { return ph; }
    MemoryClipboard clip;                    // clipboard.* in tests: in memory, like a headless run
    Clipboard* clipboardOverride = nullptr;  // a test that wants a clipboard that is not the in-memory stand-in
    Clipboard* clipboard() override { return clipboardOverride ? clipboardOverride : &clip; }
    UiSystem* uiOverride =
        nullptr;  // a test that needs the UI's hooks (tooltips, drop targets) sets one before start()
    UiSystem* ui() override { return uiOverride; }
    Renderer* renderer() override { return nullptr; }
    PlatformServices* platform_services() override { return &platformServices; }
    MemoryWebSocketClient websockets;              // websocket.connect in tests: a scripted server, game.websocket
    WebSocketClient* websocketOverride = nullptr;  // a test that wants another client (an unavailable one)
    WebSocketClient* websocket_client() override { return websocketOverride ? websocketOverride : &websockets; }
    // What a window's host has: a client that is not the in-memory one (named like a system client, never available here).
    std::unique_ptr<WebSocketClient> systemLikeWebSocket;
    void use_system_like_websocket() {
        systemLikeWebSocket = make_unavailable_websocket_client("curl", "the test host pretends to be a system client");
        websocketOverride = systemLikeWebSocket.get();
    }
    // The platform backend of a store plugin instead of the fake one (the host starts with the fake).
    StoreLikeBackend* storeLikeBackend = nullptr;
    void use_store_like_platform_backend() {
        auto backend = std::make_unique<StoreLikeBackend>();
        storeLikeBackend = backend.get();
        platformServices.set_backend(std::move(backend), "the test host pretends to be a store plugin");
    }
    // The backend of the Steam plugin (name "steam", with "integrity") instead of the fake one.
    SteamLikeBackend* steamLikeBackend = nullptr;
    void use_steam_like_platform_backend() {
        auto backend = std::make_unique<SteamLikeBackend>();
        steamLikeBackend = backend.get();
        platformServices.set_backend(std::move(backend), "the test host pretends to be the Steam plugin");
    }
    const I18n* i18n() override { return &loc; }
    std::string set_language(std::string_view language) override {  // what Engine::switch_language does
        const std::string previous = loc.language();
        auto r = loc.set_language(language);
        if (!r.ok()) return r.error().to_string();
        if (r.value() != previous) {
            localize_world(w, loc);
            w.events().game.push_back(
                GameEvent{"i18n.change", Json::object({{"language", r.value()}, {"previous", previous}}), kNullEntity});
        }
        return {};
    }
    CommandRegistry& commands() override { return cmds; }
    std::vector<int> droppedJobs;  // what ScriptSystem asked to forget (tilemap.generate jobs it started)
    void drop_script_jobs(const std::vector<int>& jobs) override {
        droppedJobs.insert(droppedJobs.end(), jobs.begin(), jobs.end());
    }
    std::vector<int> droppedAssembleJobs;  // the same for the level.assemble jobs
    void drop_script_assemble_jobs(const std::vector<int>& jobs) override {
        droppedAssembleJobs.insert(droppedAssembleJobs.end(), jobs.begin(), jobs.end());
    }
    Json project_settings() const override { return proj; }
    std::string storage_secret_store_app() const override { return storeApp; }
    double fixed_dt() const override { return fdt; }
    void request_scene_change(std::string_view p) override { pendingScene = std::string(p); }
    void request_quit() override { quitRequested = true; }
    // CPU seconds screenshot() spins for before it fails, as an engine that draws the frame on the script's thread would.
    double screenshotCpuSeconds = 0;
    // Seconds it only waits, as with a software renderer that draws on threads of its own.
    double screenshotWaitSeconds = 0;
    bool screenshot(std::string_view, std::string* e) override {
        if (screenshotWaitSeconds > 0)
            std::this_thread::sleep_for(std::chrono::duration<double>(screenshotWaitSeconds));
        if (screenshotCpuSeconds > 0) {
            const std::clock_t end = std::clock() + std::clock_t(screenshotCpuSeconds * CLOCKS_PER_SEC);
            volatile unsigned spin = 0;
            while (std::clock() < end) spin = spin + 1;
        }
        if (e) *e = "no renderer";
        return false;
    }
    std::string load_scene_now(std::string_view p) override {
        LoadReport r = load_scene_file(w, p);
        ph.reset();
        w.reset_clock();
        localize_world(w, loc);
        scripts.on_scene_loaded();
        return r.ok() ? "" : r.summary();
    }
    std::string load_scene_json_now(const Json& scene, std::string_view name) override {
        LoadReport r = load_scene(w, scene, name);
        ph.reset();
        w.reset_clock();
        localize_world(w, loc);
        scripts.on_scene_loaded();
        return r.ok() ? "" : r.summary();
    }
    void step_frames(int n) override {
        for (int i = 0; i < n; ++i) {
            scripts.begin_frame();
            float dt = static_cast<float>(fdt);
            platformServices.frame();
            scripts.dispatch_platform();
            scripts.dispatch_back();
            scripts.dispatch_gamepads();
            scripts.fixed_update(dt);
            ph.step(w, dt);
            update_animators(w, dt);
            update_bone_attachments(w);
            update_videos(w, dt);
            scripts.dispatch_events();
            scripts.update(dt);
            au.update(w, dt);
            scripts.late_update(dt);
            localize_world(w, loc);  // like the engine: keys of what scripts changed this frame
            w.advance_clock(fdt);
            w.flush();
            in.begin_frame();
            if (!pendingScene.empty()) {
                std::string s = pendingScene;
                pendingScene.clear();
                load_scene_now(s);
            }
            scripts.end_frame(framesRun++, fdt);  // after the scene change, as the engine's end_of_frame comes first
        }
    }
};

}  // namespace fa::test
