// make_app_desc / run_windowed / run_headless.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <format>
#include <optional>

#include "engine_impl.h"
#include "fa/core/avi.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/log.h"
#include "fa/core/perf.h"
#include "fa/core/process.h"
#include "fa/core/speed_watch.h"
#include "fa/core/strings.h"
#include "fa/platform/accessibility.h"
#include "fa/platform/gamepad.h"
#include "fa/platform/integrity.h"
#include "fa/platform/local_date.h"
#include "fa/services/fake_platform.h"
#include "fa/runtime/play_session.h"
#include "fa/runtime/replication.h"
#include "fa/runtime/startup_sequence.h"
#include "xr_play.h"

namespace fa {

namespace {

struct WindowedState {
    Engine engine;
    EngineConfig cfg;
    ProjectSettings project;  // loaded early for title/size (the engine reloads it in init)
    bool ok = false;
    int exitCode = 0;
    int framesRendered = 0;  // drawn frames, for the run marker in AppDesc.frame
    int framesRun = 0;       // frames run so far, for EngineConfig::maxFrames
    int replayFrame = 0;     // windowed frames run so far, the frame number of EngineConfig::inputReplayPath
    std::map<int, Json> replay;
    int replayLast = -1;         // the last frame the replay has an entry for
    bool replayHasXr = false;    // the replay has "xr" entries
    int framesSinceResume = -1;  // -1: not waiting for the post-resume marker; else drawn frames since Resumed
    // The player's date when it came from the wall clock (no --date): read again when the app comes back, see refresh_clock_date.
    std::optional<CalendarDate> clockDate;
    std::chrono::steady_clock::time_point clockRead = std::chrono::steady_clock::now();  // when the clock was last read
    // What the window shows of Input's requested cursor and on-screen keyboard state (input.mouse.visible/locked,
    // input.showKeyboard): scripts change Input, apply_input_requests() makes the window follow.
    bool mouseVisible = true, mouseLocked = false, keyboardShown = false;
    // The first window frames (fa/runtime/startup_sequence.h): a clear frame first, the game's files after it. Built in d.init.
    std::unique_ptr<StartupSequence> sequence;
    bool contextOpened =
        false;  // d.init opened the graphics context (Renderer::open_context): d.cleanup closes it if still open
    // The run asks for D3D12 or Vulkan on a window that can take their swapchain: d.init opened no sokol context and
    // made no platform swapchain, the engine claims the window (Engine::init). Also Direct3D 11 with "xr": {"start"}:
    // the engine makes the platform's swapchain, on the headset's GPU.
    bool deviceWindow = false;
    bool firstGameFrame = true;
    bool startupLogged = false;
    // The speed-up check (fa/core/speed_watch.h): compares the monotonic clocks while a player with a window runs.
    // Host-side only: headless runs, tests and a window that plays an input replay never feed it.
    SpeedWatch speedWatch;
    std::uint64_t speedWindows = 0;  // windows of speedWatch already told to the scripts
    bool signatureChecked = false;   // the signing-certificate check (signing_report) ran, once, at the first frame
};

void apply_input_requests(WindowedState& st) {
    Input& in = st.engine.input();
    if (in.mouse_visible() != st.mouseVisible) app_show_mouse(st.mouseVisible = in.mouse_visible());
    if (in.mouse_locked() != st.mouseLocked) app_lock_mouse(st.mouseLocked = in.mouse_locked());
    if (in.keyboard_shown() != st.keyboardShown) app_show_keyboard(st.keyboardShown = in.keyboard_shown());
    for (float seconds : in.vibrations()) app_vibrate(seconds);  // headless runs keep the list; a window plays it
    in.clear_vibrations();
    for (const Input::PlayableEvent& e : in.playable_events())
        app_playable_event(e.kind == Input::PlayableEventKind::Install,
                           e.won);  // headless runs keep the list; a web ad page plays it
    in.clear_playable_events();
    apply_gamepad_rumble(in);  // the motors of the pads follow Input's rumble (XInput, the browser's Gamepad API)
    in.clear_rumble_requests();
    in.clear_haptic_requests();
}

// A player whose date came from the clock reads it again about once a minute and when the app comes back (resume, focus), before
// the scripts hear about it: a game left in the background overnight sees the new day in its "resume" handler, and one that stays
// in front past midnight gets "dayChanged". Only a change of the clock moves game.today(), so nothing else is undone.
void refresh_clock_date(WindowedState& st) {
    if (!st.clockDate) return;
    const CalendarDate today = local_calendar_date();
    st.clockRead = std::chrono::steady_clock::now();
    if (today.iso_datetime() == st.clockDate->iso_datetime() &&
        today.utcOffsetMinutes == st.clockDate->utcOffsetMinutes)
        return;
    st.clockDate = today;
    st.engine.scripts().set_clock_date(today);  // game.today() follows; "dayChanged" when the local day changed
}

// The device's safe area (notch, rounded corners, system bars) as insets of the renderer's target, in design pixels: the
// platform reports framebuffer pixels, and with letterboxing the picture covers only part of the framebuffer, so the two
// corners of the safe rectangle go through the same mapping the pointer does and are clamped to the picture.
void apply_safe_insets(WindowedState& st) {
    Renderer* r = st.engine.renderer();
    if (!r || !r->initialized()) return;
    EdgeInsets out;
    const EdgeInsets px = app_safe_insets();
    const int fbW = app_framebuffer_width(), fbH = app_framebuffer_height();
    if (!px.zero() && fbW > 0 && fbH > 0) {
        const ScaleMode mode = st.engine.project().scaleMode;
        const Vec2 topLeft = r->framebuffer_to_design({px.left, px.top}, fbW, fbH, mode);
        const Vec2 bottomRight =
            r->framebuffer_to_design({float(fbW) - px.right, float(fbH) - px.bottom}, fbW, fbH, mode);
        const float tw = float(r->target_width()), th = float(r->target_height());
        out.left = std::clamp(topLeft.x, 0.0f, tw);
        out.top = std::clamp(topLeft.y, 0.0f, th);
        out.right = std::clamp(tw - bottomRight.x, 0.0f, tw);
        out.bottom = std::clamp(th - bottomRight.y, 0.0f, th);
    }
    st.engine.world().set_safe_insets(out);
}

// Expand mode: the visible area grows on the long axis to match the window aspect.
void apply_expand(Engine& engine, int fbW, int fbH) {
    Renderer* r = engine.renderer();
    if (!r || engine.project().scaleMode != ScaleMode::Expand || fbW <= 0 || fbH <= 0) return;
    int dw = engine.config().width > 0 ? engine.config().width : engine.project().width;
    int dh = engine.config().height > 0 ? engine.config().height : engine.project().height;
    double wa = double(fbW) / fbH, da = double(dw) / dh;
    int tw = dw, th = dh;
    if (wa > da)
        tw = int(std::lround(dh * wa));
    else
        th = int(std::lround(dw / wa));
    if (tw != r->target_width() || th != r->target_height()) r->set_target_size(tw, th);
}

// The window icon (AppDesc::icon): the game's icon (`icon` / `export.<this platform>.icon` of factoria.json) as a few square
// images of 16 to 256 px, never larger than the file itself. A missing or unreadable icon is a warning, never a failure:
// the window just keeps the platform's default icon. Desktop only (mobile apps have no window icon).
std::vector<AppIconImage> load_window_icon(const std::string& projectDir, const std::string& rel,
                                           const ImportLimits& limits) {
    std::vector<AppIconImage> out;
    if (rel.empty() || app_is_mobile()) return out;
    auto relative = fs::normalize_checked(rel);
    if (!relative.ok()) {
        FA_WARN("engine", "window icon: {}", relative.error().to_string());
        return out;
    }
    // A mounted game pack holds the icon too (project-relative); otherwise it is a file of the project folder.
    auto bytes = fs::read_bytes(projectDir.empty() || fs::pack_mounted() ? relative.value()
                                                                         : fs::join(projectDir, relative.value()));
    if (!bytes.ok()) {
        FA_WARN("engine",
                "window icon: cannot read '{}': {} (the window keeps the default icon; fix `icon` in factoria.json)",
                rel, bytes.error().message);
        return out;
    }
    auto decoded = decode_image(bytes->data(), bytes->size(), limits, rel);
    if (!decoded.ok()) {
        FA_WARN("engine", "window icon: cannot decode '{}': {}{} (use a PNG or JPG; the window keeps the default icon)",
                rel, decoded.error().message, decoded.error().hint.empty() ? "" : " " + decoded.error().hint);
        return out;
    }
    const int side = std::max(decoded->width, decoded->height);
    const Image square = decoded->width == decoded->height ? *decoded : fit_image(*decoded, side, 1.0f, Color::clear());
    for (int size : {16, 32, 48, 64, 128, 256}) {
        if (size > side) break;
        const Image img = size == side ? square : resize_image(square, size, size);
        out.push_back({img.width, img.height, img.rgba});
    }
    if (out.empty()) out.push_back({square.width, square.height, square.rgba});  // smaller than 16 px: as it is
    return out;
}

// Frame 2 of the window: reads the game (Engine::init) and does what has to happen once it exists. False = it could not start.
bool start_game(WindowedState& st) {
    // A run that asked for D3D12 or Vulkan hands the window's formats only: the engine claims the native window for
    // that device, and makes the platform's swapchain itself when it falls back (Engine::init).
    GfxEnvironment env = st.deviceWindow ? app_gfx_formats() : app_gfx_environment();
    std::string err;
    // The replay is read first: the engine must know before its graphics start that it asks no headset for anything.
    if (!st.cfg.inputReplayPath.empty()) {
        // A relative path is the project's, as it is once the engine has started.
        const std::string& file = st.cfg.inputReplayPath;
        auto r = load_json_file(fs::is_absolute(file) || st.cfg.projectDir.empty() ? file
                                                                                   : fs::join(st.cfg.projectDir, file));
        const Json* frames =
            r.ok() && r.value().is_object() && r.value().contains("frames") ? &r.value()["frames"] : nullptr;
        if (frames && r.value().contains("match"))
            if (auto ok = net::Replication::of(st.engine).play(r.value()["match"]); !ok)
                FA_ERROR("player", "The input replay {}: {}", st.cfg.inputReplayPath, ok.error().to_string());
        if (!r.ok()) {
            FA_ERROR("player", "Cannot read the input replay: {}", r.error().to_string());
        } else if (!frames || !frames->is_object()) {
            FA_ERROR("player",
                     "The input replay {} must look like {{\"frames\": {{\"0\": {{\"press\": [\"jump\"]}}}}}}",
                     st.cfg.inputReplayPath);
        } else {
            for (auto it = frames->begin(); it != frames->end(); ++it) {
                try {
                    const int n = std::stoi(it.key());
                    st.replay[n] = *it;
                    st.replayLast = std::max(st.replayLast, n);
                } catch (...) {
                    FA_WARN("player", "replay: frame key '{}' is not a number", it.key());
                }
            }
            st.replayHasXr = replay_has_xr(*frames);
            st.cfg.replayHeadset = st.replayHasXr;
            FA_INFO("player", "replaying {} ({} frames with input)", st.cfg.inputReplayPath, st.replay.size());
        }
    }
    st.ok = st.engine.init(st.cfg, &env, &err);
    if (!st.ok) {
        if (const auto& quit = st.engine.startup_quit()) {
            // A plugin ended the game before it started (a store that wants its own launcher): not an error of the engine.
            // Where a player cannot show the message (the mobile and web players have no box) this line is where it is read.
            FA_INFO("engine", "a plugin ended the game before it started ({}, exit code {}){}", quit->plugin,
                    quit->exitCode, quit->message.empty() ? "" : ": " + quit->message);
            if (!quit->message.empty() && st.cfg.startupMessage) st.cfg.startupMessage(quit->message);
            st.exitCode = quit->exitCode;
        } else {
            FA_ERROR("engine", "Cannot start: {}", err);
            st.exitCode = 1;
        }
        app_request_quit();
        return false;
    }
    apply_expand(st.engine, app_framebuffer_width(), app_framebuffer_height());
    // The rectangle of a TextField for the platform's keyboard (a plugin's text input handler) is in window pixels.
    // A raw pointer: the engine keeps this function and `st` owns the engine (a shared_ptr would never be freed).
    st.engine.set_design_to_window([s = &st](Vec2 p) {
        Renderer* r = s->engine.renderer();
        if (!r) return p;
        return r->design_to_framebuffer(p, app_framebuffer_width(), app_framebuffer_height(),
                                        s->engine.project().scaleMode);
    });
    // A phone is played by touch from the start: touch-only on-screen controls are drawn before the first finger.
    if (app_is_mobile()) st.engine.input().set_last_device(InputDevice::Touch);
    return true;
}

}  // namespace

namespace {
AppDesc build_app_desc(const EngineConfig& config, std::shared_ptr<WindowedState> st) {
    st->cfg = config;
    st->cfg.headless = false;
    std::string dir = config.projectDir;
    if (!dir.empty()) {
        std::error_code ec;
        dir = std::filesystem::absolute(std::filesystem::path(dir), ec).lexically_normal().generic_string();
    }
    {
        auto p = load_project(dir);
        if (p.ok())
            st->project = p.value();
        else
            FA_ERROR("engine", "{}", p.error().to_string());  // init reports it again and quits
    }

    AppDesc d;
    d.title = st->project.name;
    d.width = config.width > 0 ? config.width : st->project.width;
    d.height = config.height > 0 ? config.height : st->project.height;
    d.fullscreen = st->project.fullscreen;
    d.vsync = st->project.vsync;
    d.icon = load_window_icon(dir, st->project.window_icon(), st->project.importLimits);
    d.input = &st->engine.input();
    d.to_design_coords = [st](Vec2 p) {
        Renderer* r = st->engine.renderer();
        if (!r) return p;
        return r->framebuffer_to_design(p, app_framebuffer_width(), app_framebuffer_height(),
                                        st->engine.project().scaleMode);
    };
    d.init = [st] {
        // The window exists now; its sokol context is opened below, and reading the game happens in frame 2
        // (start_game), after frame 1 presented a clear frame (StartupSequence).
        // A run that asks for D3D12 or Vulkan on a window that can take a device's swapchain (`deviceWindow`) opens no
        // sokol context here and makes no platform swapchain: Engine::init claims the native window for that device, or
        // makes the platform's swapchain itself when the device fails and the engine falls back. Its frame 1 presents
        // nothing (no context to clear), and the warm-up runs on the device. A window that cannot take a device's
        // swapchain (an OpenGL one) opens the context as usual and the engine falls back with the reason.
        if (st->cfg.graphics && !st->cfg.editorMode) {
            // The same question the engine asks (the stored choice, the Vulkan player's auto, the fallback marker).
            auto chosen =
                choose_gpu_backend(make_gpu_backend_inputs(st->cfg.gpuBackend, !st->cfg.memoryStorage,
                                                           st->cfg.gpuBackendAuto, st->project.renderBackend, nullptr));
            st->deviceWindow = chosen && !gpu_backend_on_context(chosen->backend) && app_native_window().busy.empty();
#if defined(_WIN32)
            // A headset is plugged into one GPU: the window's D3D11 device is made once the runtime has said which
            // (Engine::init), so no context is opened here either.
            if (chosen && st->project.xr.start != "off" && render::xr_api_of(chosen->backend) == render::XrApi::D3d11)
                st->deviceWindow = true;
#endif
        }
        std::string err;
        // The wall clock is read here and in refresh_clock_date only: the player's date goes into the config like the
        // seed does (--date overrides, and then it never changes).
        if (st->cfg.date.empty()) {
            const CalendarDate today = local_calendar_date();
            st->cfg.date = today.iso_datetime();
            st->cfg.dateUtcOffsetMinutes = today.utcOffsetMinutes;
            st->clockDate = today;
            st->cfg.liveClock = true;  // game.today({ source: "guarded" | "validator" }) read the clocks too
        }
        if (st->cfg.graphics && !st->cfg.editorMode && !st->deviceWindow) {
            GfxEnvironment env = app_gfx_environment();
            st->contextOpened = Renderer::open_context(env, &err);
            st->cfg.adoptGraphicsContext = st->contextOpened;
            // Not usable: Engine::init tries again, fails the same way and runs without graphics, as it always did.
        }
        StartupSequence::Hooks hooks;
        hooks.present_clear = [st] {
            if (st->contextOpened) Renderer::present_clear(app_gfx_swapchain());
        };
        hooks.init = [st] { return start_game(*st); };
        hooks.warm = [st] {
            return st->contextOpened || st->deviceWindow ? st->engine.warm_step(app_gfx_swapchain()) : 0;
        };
        st->sequence = std::make_unique<StartupSequence>(std::move(hooks), &st->engine.startup_timeline());
    };
    d.frame = [st](double dt) {
        // The first window frames present a clear frame, read the game and warm the GPU (StartupSequence); the game
        // runs after.
        if (st->sequence && !st->sequence->on_frame()) return;
        if (!st->ok) return;
        // The frame that follows the start (a long one) must not look like a long game frame: the first game frame is one 60 Hz tick.
        if (st->firstGameFrame) {
            st->firstGameFrame = false;
            dt = std::min(dt, 1.0 / 60.0);
        }
        // The clock is read again about once a minute (outside the simulation, like the first read) so game.today()
        // moves on.
        if (st->clockDate && std::chrono::steady_clock::now() - st->clockRead >= std::chrono::seconds(60))
            refresh_clock_date(*st);
        // The speed check reads the machine's clocks, so it runs only for a player that is really playing: not while
        // an input replay plays (--input: the run must be the recorded one), not in the editor, and never in a
        // headless run or a test (they do not come through here). Its "tampered" event is therefore not part of a
        // recording (docs/platform/PLATFORM_API.md, "Tampering signals"). No test covers this branch (it needs a
        // window); the SpeedWatch rules are tested in engine/core/tests/test_speed_watch.cpp.
        if (st->replay.empty() && !st->cfg.editorMode) {
            // The one integrity check made at start: an Android app signed with a certificate its export did not record
            // (a repacked APK) raises "tampered" {kind: "signature"} once, before the first game frame. Off Android the
            // report is "unknown" and reads nothing. Like the speed check, not part of a recording.
            if (!st->signatureChecked) {
                st->signatureChecked = true;
                const SigningReport signing = signing_report();
                if (signing.state == SigningMatch::Mismatch)
                    st->engine.scripts().report_tamper("signature", signing.detail);
            }
            st->speedWatch.feed(sample_clocks());
            const SpeedVerdict& v = st->speedWatch.verdict();
            if (v.windows != st->speedWindows) {
                st->speedWindows = v.windows;
                st->engine.scripts().set_speed_verdict(v.suspected, v.ratio, v.voter);
            }
        }
        if (AppWindowControl* window = st->engine.runtime_impl().appWindow.get())
            window->throttle();  // window.frameCap
        apply_safe_insets(*st);  // before the frame: layout and drawing read it
        if (!st->replay.empty()) {
            // While the replay has frames, those without "loadUnits" take the fixed share of background loads, not what is
            // ready (it would differ). Once it is over the game plays on with the timed budget, which never waits for a file.
            st->engine.runtime_impl().replaying = st->replayFrame <= st->replayLast;
            st->engine.set_replay_headset(st->replayFrame <= st->replayLast ? std::optional<bool>(st->replayHasXr)
                                                                            : std::nullopt);
            if (auto it = st->replay.find(st->replayFrame); it != st->replay.end()) {
                std::vector<std::string> problems;
                st->engine.apply_input_entry(it->second, problems, st->replayFrame);
                for (const std::string& p : problems) FA_WARN("player", "{}", p);
            }
            if (st->replayFrame == st->replayLast + 1)
                FA_INFO("player", "replay done after {} frames", st->replayFrame);
        }
        ++st->replayFrame;
        st->engine.frame(dt);
        if (!st->startupLogged) {  // one line per run: what the first frames cost (docs/PERFORMANCE.md, "Startup")
            st->startupLogged = true;
            const Json t = st->engine.startup_report();
            std::string backend = "none";  // the backend of the renderer's device, and the one asked when it is another
            if (t["gpu"].is_object() && t["gpu"].contains("backend")) {
                backend = t["gpu"]["backend"].get<std::string>();
                if (t["gpu"].contains("requestedBackend"))
                    backend += " (asked for " + t["gpu"]["requestedBackend"].get<std::string>() +
                               (t["gpu"].contains("backendFallback") ? ", which could not start: see the warning above)"
                                                                     : ")");
            }
            FA_INFO("player",
                    "startup: first frame presented at {} ms, game ready at {} ms (reading the game {} ms, GPU warm-up "
                    "{} ms; since process start; GPU backend {})",
                    t["firstPresentMs"].dump(), t["firstGameFrameMs"].dump(), t["initMs"].dump(), t["warmupMs"].dump(),
                    backend);
        }
        apply_input_requests(*st);
        // Run marker: ONE info line after the 60th drawn frame. The device smoke tests (scripts/ios-smoke.sh,
        // scripts/android-smoke.sh) grep for it to prove the game started and kept rendering on a simulator/emulator.
        if (st->engine.renderer() && ++st->framesRendered == 60) FA_INFO("player", "60 frames rendered");
        // The same marker after every suspend/resume (app sent to the background and back), so the smoke tests can tell
        // the window kept rendering once the surface and context were rebuilt.
        if (st->engine.renderer() && st->framesSinceResume >= 0 && ++st->framesSinceResume == 60) {
            FA_INFO("player", "60 frames rendered after resume");
            st->framesSinceResume = -1;
        }
        if (const std::string& why = st->engine.runtime_impl().xrRequiredFailure; !why.empty() && st->exitCode == 0) {
            st->exitCode = 1;  // the game needs a headset: said where a start that failed is said
            if (st->cfg.startupMessage) st->cfg.startupMessage(why);
        }
        if (st->engine.quit_requested()) {
            st->engine.runtime_impl().xr_leave_page();  // the window's own frames end the program
            app_request_quit();
        }
        if (st->cfg.maxFrames > 0 && ++st->framesRun >= st->cfg.maxFrames) {
            for (const ScriptError& e : st->engine.scripts().errors()) {
                FA_ERROR("player", "script error: {}", e.to_string());
                st->exitCode = 1;
            }
            if (st->engine.scripts().watchdog_cut_count() > 0) {  // a replay of this run would differ: not a valid run
                const auto& cuts = st->engine.scripts().watchdog_cuts();
                if (st->engine.scripts().watchdog_cut_count() > cuts.size())  // only the latest cuts are kept
                    FA_ERROR("player", "run is NOT valid: {} cuts in all, the oldest ones are not listed",
                             st->engine.scripts().watchdog_cut_count());
                for (const ScriptWatchdogCut& c : cuts) FA_ERROR("player", "run is NOT valid: {}", c.to_string());
                st->exitCode = 1;
            }
            app_request_quit();
        }
    };
    d.event = [st](const AppEvent& e) {
        if (!st->ok) return;
        switch (e.type) {
            case AppEvent::Type::Resized: apply_expand(st->engine, e.width, e.height); break;
            case AppEvent::Type::FocusLost:
                st->engine.input().release_all();
                st->engine.input().stop_all_rumble();
                apply_gamepad_rumble(st->engine.input());  // at once: no pad keeps shaking in a window nobody looks at
                st->engine.scripts().app_event(ScriptSystem::AppLifecycle::Blur);  // game.on("blur")
                break;
            case AppEvent::Type::FocusGained:
                st->mouseLocked =
                    false;  // the window system unlocked the mouse with the focus: lock it again if requested
                refresh_system_accessibility();  // the player may have changed a system setting meanwhile (game.accessibility)
                refresh_clock_date(*st);
                st->engine.scripts().app_event(ScriptSystem::AppLifecycle::Focus);
                break;
            case AppEvent::Type::Suspended:
                FA_INFO("player", "suspended");
                st->engine.input().release_all();  // no key stays held while the app is away
                st->engine.input().stop_all_rumble();
                apply_gamepad_rumble(st->engine.input());
                st->engine.scripts().app_event(
                    ScriptSystem::AppLifecycle::Suspend);  // game.on("suspend"), pauseOnSuspend
                break;
            case AppEvent::Type::Resumed:
                FA_INFO("player", "resumed");
                refresh_system_accessibility();
                st->framesSinceResume = 0;
                st->speedWatch.reset_window();
                refresh_clock_date(*st);
                st->engine.scripts().app_event(ScriptSystem::AppLifecycle::Resume);
                break;
            case AppEvent::Type::QuitRequested:
                // The player's close button, Cmd+Q or Alt+F4: game.on("quit") handlers may cancel it. A quit the app asked for
                // itself (game.quit(), --frames, a failed start) closes without asking, and a handler that called game.quit()
                // closes too even if it also called cancel().
                if (!e.fromApp && !st->engine.quit_requested() && !st->engine.scripts().close_requested() &&
                    !st->engine.quit_requested())
                    app_cancel_quit();
                break;
            case AppEvent::Type::Ending:
                // Android destroyed the activity (Back, game.quit(), a relaunch, the system closing the app): the process ends
                // right after this, and its surface is gone, so the game's last code runs without the GPU teardown.
                st->engine.end_app();
                apply_gamepad_rumble(st->engine.input());
                FA_INFO("player", "ended");  // scripts/android-smoke.sh looks for it
                break;
            default: break;
        }
    };
    d.cleanup = [st] {
        st->engine.shutdown();  // stops Input's rumble
        apply_gamepad_rumble(
            st->engine
                .input());  // send the stop to the hardware too: a pad would keep its last effect after the window closes
        if (st->contextOpened) Renderer::close_context();  // the renderer kept the context open (or never took it)
    };
    d.exit_code = [st] { return st->exitCode; };
    return d;
}
}  // namespace

AppDesc make_app_desc(const EngineConfig& config) { return build_app_desc(config, std::make_shared<WindowedState>()); }

int run_windowed(const EngineConfig& config) {
    auto st = std::make_shared<WindowedState>();
    AppDesc d = build_app_desc(config, st);
    return run_app(d);  // st->exitCode, through d.exit_code
}

// ------------------------------------------------------------- headless --
namespace {

void apply_replay_entry(Engine::Impl& I, const Json& entry, std::vector<std::string>& problems, int frame) {
    auto note = [&](const std::string& m) { problems.push_back("replay frame " + std::to_string(frame) + ": " + m); };
    std::string err;
    if (!entry.is_object()) {
        note("a frame entry must be an object like {\"press\": [\"jump\"]}, got " + describe_json_value(entry));
        return;
    }
    {
        // Misspelled entry fields used to be ignored silently ("pres" => nothing pressed).
        static const std::vector<std::string> known = {"press",     "release", "keys", "mouse",     "gamepad",
                                                       "touch",     "actions", "back", "clipboard", "http",
                                                       "loadUnits", "xr",      "room", "anchors"};
        for (auto it = entry.begin(); it != entry.end(); ++it)
            if (std::find(known.begin(), known.end(), it.key()) == known.end())
                note(
                    "unknown field '" + it.key() + "' (ignored). " + did_you_mean(it.key(), known) +
                    " A frame entry takes press, release, keys, actions, mouse, gamepad, touch, back, clipboard, http, "
                    "loadUnits, xr, room and anchors.");
    }
    for (const char* key : {"press", "release"}) {
        if (!entry.contains(key)) continue;
        if (!entry[key].is_array()) {
            note(std::string("'") + key + "' must be an array of names");
            continue;
        }
        for (const Json& n : entry[key]) {
            if (!n.is_string()) {
                note("input names must be strings");
                continue;
            }
            if (!I.inject_named(n.get<std::string>(), std::string(key) == "press", &err)) note(err);
        }
    }
    if (entry.contains("xr")) {
        // What the game knew of a headset from this frame on: the replay needs none (docs/XR.md).
        xr::Tracking tracking = I.input.xr_tracking();
        std::string why;
        if (xr_tracking_from_json(entry["xr"], tracking, why)) {
            I.xrPlay.reset();  // the recording is the headset from here on: a live or simulated one stops
            I.xr_after_runtime();
            I.xrStartPending = false;
            I.input.on_xr_tracking(tracking);
        } else
            note(why);
    }
    if (entry.contains("room")) {
        // The player's room from this frame on, as what changed of it (docs/design/XR.md, "The room").
        const Result<real_room::RoomPtr> next = real_room::apply_delta(I.input.xr_room(), entry["room"], "/room");
        if (next)
            I.input.on_xr_room(next.value());
        else
            note(next.error().to_string());
    }
    if (entry.contains("anchors")) {
        const Result<anchors::SetPtr> next = anchors::from_json(entry["anchors"], "/anchors");
        if (next)
            I.input.on_xr_anchors(next.value());
        else
            note(next.error().to_string());
    }
    if (entry.contains("clipboard")) {
        // What the player had copied: clipboard.read() and a TextField's Ctrl+V give it from this frame on.
        if (entry["clipboard"].is_string())
            I.clipboard.set(entry["clipboard"].get<std::string>());
        else
            note("'clipboard' must be a string, the text on the clipboard");
    }
    if (entry.contains("http")) {
        // The answers to the http.fetch calls the game makes from this frame on (first in, first out): what the server said when the
        // session was recorded. Each is what game.platform.respond("http.fetch", ...) takes.
        if (!entry["http"].is_array()) {
            note("'http' must be an array of answers like [{\"result\": {\"status\": 200, \"headers\": {}, \"text\": "
                 "\"{}\"}}]");
        } else if (FakeBackend* fake = I.platform.fake()) {
            for (const Json& answer : entry["http"]) {
                auto r = fake->respond("http.fetch", answer, 1);
                if (!r.ok()) note("'http': " + r.error().message);
            }
        } else {
            note("'http' needs the fake platform backend (headless runs have it): the answers were ignored");
        }
    }
    if (entry.contains("loadUnits")) {
        // How many background-load units the recorded frame took (docs/PERFORMANCE.md, "Background loading"): the replay
        // takes the same, so a load started by the game ends on the same frame.
        const Json& u = entry["loadUnits"];
        if (!u.is_number_integer()) {
            note("'loadUnits' must be a whole number of background-load units like 3, got " + describe_json_value(u));
        } else {
            const std::int64_t n =
                std::clamp<std::int64_t>(u.get<std::int64_t>(), 0, BackgroundLoader::kMaxReplayUnits);
            if (n != u.get<std::int64_t>())
                note("'loadUnits' " + u.dump() + " is out of range: it was clamped to " + std::to_string(n) + " (0.." +
                     std::to_string(BackgroundLoader::kMaxReplayUnits) + ")");
            I.replayLoadUnits = int(n);
        }
    }
    if (entry.contains("actions")) {
        // Actions forced down or released by name (what game.input {"press": ["move_left"]} did when it was recorded).
        if (!entry["actions"].is_object()) {
            note("'actions' must be an object like {\"move_left\": true}");
        } else {
            for (auto it = entry["actions"].begin(); it != entry["actions"].end(); ++it) {
                if (!it->is_boolean()) {
                    note("action '" + it.key() + "' must be true or false");
                    continue;
                }
                if (!I.input.has_action(it.key())) {
                    note("unknown action '" + it.key() + "' (ignored). " +
                         did_you_mean(it.key(), I.input.action_names()));
                    continue;
                }
                I.input.set_action_override(it.key(), it->get<bool>());
            }
        }
    }
    if (entry.contains("keys") && !entry["keys"].is_object()) note("'keys' must be an object like {\"A\": true}");
    if (entry.contains("mouse") && !entry["mouse"].is_object())
        note("'mouse' must be an object like {\"position\": [10, 20], \"left\": true}");
    if (entry.contains("keys") && entry["keys"].is_object())
        for (auto it = entry["keys"].begin(); it != entry["keys"].end(); ++it) {
            Key k = key_from_name(it.key());
            if (k == Key::Unknown)
                k = modifier_key(modifier_from_name(it.key()));  // "Ctrl", "Shift", "Alt", "Super": the left key
            if (k == Key::Unknown) {
                std::vector<std::string> names;
                for (int i = 1; i < int(Key::Count); ++i) names.emplace_back(key_name(Key(i)));
                note("unknown key '" + it.key() + "' (ignored). " + did_you_mean(it.key(), names));
                continue;
            }
            I.input.on_key(k, it->is_boolean() ? it->get<bool>() : true);
        }
    if (entry.contains("mouse") && entry["mouse"].is_object()) {
        const Json& m = entry["mouse"];
        static const std::vector<std::string> mouseKnown = {"position", "left", "right", "middle"};
        for (auto it = m.begin(); it != m.end(); ++it)
            if (std::find(mouseKnown.begin(), mouseKnown.end(), it.key()) == mouseKnown.end())
                note("unknown mouse field '" + it.key() + "' (ignored). " + did_you_mean(it.key(), mouseKnown));
        if (m.contains("position")) {
            Vec2 p;
            if (json_to(m["position"], p, &err))
                I.input.on_mouse_move(p);
            else
                note("mouse.position: " + err);
        }
        const std::pair<const char*, MouseButton> buttons[] = {
            {"left", MouseButton::Left}, {"right", MouseButton::Right}, {"middle", MouseButton::Middle}};
        for (const auto& [k, b] : buttons)
            if (m.contains(k) && m[k].is_boolean()) I.input.on_mouse_button(b, m[k].get<bool>());
    }
    std::vector<std::string> pads;  // gamepad / touch problems come back without the frame prefix
    if (entry.contains("gamepad")) apply_gamepad_json(I.input, entry["gamepad"], pads);
    if (entry.contains("touch")) apply_touch_json(I.input, entry["touch"], pads);
    if (entry.contains("back")) {
        if (entry["back"].is_boolean()) {
            if (entry["back"].get<bool>()) I.input.on_back();
        } else {
            note("'back' must be true (press the system Back button)");
        }
    }
    for (const std::string& m : pads) note(m);
}

}  // namespace

void Engine::apply_input_entry(const Json& entry, std::vector<std::string>& problems, int frame) {
    apply_replay_entry(*impl_, entry, problems, frame);
}

int run_headless(const EngineConfig& configIn, const HeadlessRunOptions& options, Json* reportOut) {
    EngineConfig config = configIn;
    config.headless = true;
    config.audioDevice = false;
    config.captureScores =
        true;  // a score proof's replay: leaderboards.submit with a proof is kept for report["scores"]
    Json report = Json::object();
    report["frames"] = 0;
    report["scriptErrors"] = Json::array();
    report["sceneErrors"] = Json::array();
    report["screenshots"] = Json::array();
    report["logErrors"] = 0;
    auto finish = [&](int code) {
        report["exitCode"] = code;
        if (reportOut) *reportOut = report;
        return code;
    };

    EngineConfig effective = config;  // the replay file may add the date it was recorded on
    // Replay file.
    std::map<int, Json> replay;
    std::vector<std::pair<double, int>> timing;
    std::vector<std::string> replayProblems;
    Json match;  // of a rollback or lockstep match that was saved (net.replay_save)
    if (!options.inputReplayPath.empty()) {
        auto r = load_json_file(options.inputReplayPath);
        if (!r.ok()) {
            report["error"] = "Cannot read input replay: " + r.error().to_string();
            return finish(2);
        }
        const Json* frames = r.value().is_object() && r.value().contains("frames") ? &r.value()["frames"] : nullptr;
        if (!frames || !frames->is_object()) {
            report["error"] = "Input replay must look like {\"frames\": {\"0\": {\"press\": [\"jump\"]}}} (file " +
                              options.inputReplayPath + ")";
            return finish(2);
        }
        if (r.value().contains("match")) match = r.value()["match"];
        // Optional "date" ("YYYY-MM-DD"), "time" ("HH:MM:SS") and "utcOffsetMinutes": the local date and time the run was recorded
        // on, which game.today() answers again so a daily seed replays (a run recorded at 23:59 plays back on that day). --date
        // wins; a file without a date plays on the fixed default date, one without a time at 00:00:00.
        if (config.date.empty()) {
            if (const Json& dj = r.value().value("date", Json()); !dj.is_null()) {
                std::string text = dj.is_string() ? dj.get<std::string>() : std::string();
                if (const Json& tj = r.value().value("time", Json()); !tj.is_null() && tj.is_string())
                    text += "T" + tj.get<std::string>();
                auto parsed =
                    dj.is_string()
                        ? parse_calendar_date(text, "date")
                        : Result<CalendarDate>(Error{"date must be a string \"YYYY-MM-DD\"",
                                                     "Example: \"date\": \"2026-10-23\", \"time\": \"23:59:00\"."});
                if (!parsed.ok()) {
                    report["error"] = "Input replay " + options.inputReplayPath + ": " + parsed.error().to_string();
                    return finish(2);
                }
                effective.date = text;
                effective.dateUtcOffsetMinutes = r.value().value("utcOffsetMinutes", 0);
            }
        }
        effective.replayHeadset = replay_has_xr(*frames);
        for (auto it = frames->begin(); it != frames->end(); ++it) {
            try {
                replay[std::stoi(it.key())] = *it;
            } catch (...) {
                replayProblems.push_back("replay: frame key '" + it.key() + "' is not a number");
            }
        }
        // Optional "timing": [[dt, fixedSteps], ...] per frame (the editor records it): replayed frames run exactly the
        // dt and fixed steps of the recorded ones, so onUpdate(dt) and input edges match a slow or fast windowed run.
        if (const Json& t = r.value().value("timing", Json()); !t.is_null()) {
            if (!t.is_array())
                replayProblems.push_back("replay: timing must be an array of [dt, fixedSteps] (one per frame)");
            for (std::size_t i = 0; t.is_array() && i < t.size(); ++i) {
                const Json& e = t[i];
                if (!(e.is_array() && e.size() == 2 && e[0].is_number() && e[1].is_number_integer() &&
                      e[1].get<int>() >= 0)) {
                    replayProblems.push_back(
                        "replay: timing[" + std::to_string(i) + "] must be [dt, fixedSteps] like [0.0167, 1], got " +
                        describe_json_value(e) + "; the rest of the run steps one fixed step per frame");
                    break;
                }
                timing.emplace_back(std::clamp(e[0].get<double>(), 0.0, kMaxFrameDt), e[1].get<int>());
            }
        }
    }
    Engine engine;
    std::size_t errorsBefore = error_count();
    std::string err;
    if (!engine.init(effective, nullptr, &err)) {
        if (const auto& quit = engine.startup_quit()) {
            // A plugin ended the game before it started (a store's own launcher): its exit code is the run's (0 when the
            // plugin restarted the game elsewhere, which is not a failure).
            report["error"] = "a plugin ended the game before it started: " +
                              (quit->message.empty() ? "'" + quit->plugin + "' asked for it (exit code " +
                                                           std::to_string(quit->exitCode) + ")"
                                                     : quit->message);
            FA_INFO("engine", "{}", report["error"].get<std::string>());
            return finish(quit->exitCode);
        }
        report["error"] = err;
        return finish(2);
    }
    Engine::Impl& I = engine.runtime_impl();
    const LoadTrace::ReadingFor reading(
        engine.load_trace_owner());  // what the run reads is the game's (fa/core/load_trace.h)

    // Video: validated before the run, so a wrong request does not cost a whole replay.
    const bool wantVideo = !options.videoOutPath.empty();
    const std::string videoExt = wantVideo ? fs::extension(options.videoOutPath) : std::string();
    AviWriter avi;
    std::string aviPath;  // where the AVI is written: the output itself, or a temporary one that ffmpeg converts
    bool videoFailed = false;
    bool videoStopped =
        false;  // the picture's size changed: no more frames are recorded, the ones before it are kept and finished
    int videoW = 0, videoH = 0;                            // the size of the first frame: the size of the whole video
    const auto video_fail = [&](const std::string& why) {  // the report says why; the video stops, the run goes on
        replayProblems.push_back("video: " + why);
        videoFailed = true;
    };
    if (wantVideo) {
        if (videoExt != ".avi" && videoExt != ".mp4") {
            report["error"] =
                "--record-video writes .avi or .mp4 files, but '" + options.videoOutPath + "' ends in '" + videoExt +
                "'. Use a name like out/trailer.avi (no extra tools needed) or out/trailer.mp4 (needs ffmpeg).";
            return finish(2);
        }
        if (videoExt == ".mp4" && options.ffmpegPath.empty()) {
            report["error"] =
                "Recording an .mp4 needs ffmpeg, and it was not found (looked at: the FACTORIA_FFMPEG environment "
                "variable, \"publish\": {\"ffmpeg\": \"<path>\"} in ~/.factoria/export.json, PATH, and the copy "
                "`factoria setup "
                "ffmpeg` installs). Run `factoria setup ffmpeg`, or install ffmpeg "
                "(https://ffmpeg.org/download.html; Windows: winget install ffmpeg, macOS: brew install ffmpeg, Linux: "
                "apt install ffmpeg) or record an .avi, which needs nothing, and convert it later with: ffmpeg -i "
                "trailer.avi -c:v libx264 -pix_fmt yuv420p -c:a aac trailer.mp4";
            return finish(2);
        }
        if (!I.renderer) {
            report["error"] =
                "--record-video needs a GPU renderer, and this run has none (graphics=false or no GPU found). Headless "
                "EGL works with Mesa (llvmpipe).";
            return finish(2);
        }
        std::string serr;
        if (!engine.hold_render_scale(options.renderScale, &serr)) {
            report["error"] = "--render-scale: " + serr;
            return finish(2);
        }
        aviPath = videoExt == ".mp4" ? options.videoOutPath + ".tmp.avi" : options.videoOutPath;
    }
    if (!options.audioOutPath.empty() || wantVideo) I.audio.start_recording();

    // A timeline to play (--timeline): read and checked before the first frame, started at frame 0.
    Entity timelineEntity;
    int frameLimit = options.frames;
    if (!match.is_null()) {
        if (auto ok = net::Replication::of(engine).play(match); !ok) {
            report["error"] = "Input replay " + options.inputReplayPath + ": " + ok.error().to_string();
            return finish(2);
        }
        // All of it, whatever --frames says: a frame loads the scene and each of the others runs a step.
        const auto steps = match.find("steps");
        if (steps != match.end() && steps->is_number_unsigned())
            frameLimit = std::max(
                frameLimit, static_cast<int>(std::min<std::uint64_t>(steps->get<std::uint64_t>(), 100'000'000)) + 2);
    }
    if (!options.timeline.empty()) {
        auto doc = load_timeline(options.timeline);
        if (!doc.ok()) {
            report["error"] = "--timeline: " + doc.error().to_string();
            return finish(2);
        }
        const Json played = Json::object({{"path", options.timeline}});
        if (CommandResult r = I.commands.call("timeline.play", played); !r.ok) {
            report["error"] = "--timeline: " + (r.error.is_object() ? r.error.value("message", std::string("failed")) +
                                                                          " " + r.error.value("hint", std::string())
                                                                    : std::string("failed"));
            return finish(2);
        }
        for (Entity e : I.world.entities_with(&World::type_of<Timeline>()))
            if (I.world.get<Timeline>(e)->path == options.timeline) timelineEntity = e;
        std::vector<TimelineIssue> problems = timeline_check_entities(I.world, timelineEntity, **doc);
        for (const TimelineIssue& p : problems)
            if (p.error) {
                report["error"] = "--timeline " + options.timeline + ": " + p.pointer + ": " + p.message +
                                  (p.hint.empty() ? std::string() : " " + p.hint);
                return finish(2);
            }
        if (options.framesFromTimeline) {
            // The timeline's length in fixed steps at the speed it really runs (Timeline.speed, clamped like the system does, times the
            // game's time.scale; a scale of 0 counts as 1, the run ends when the timeline does), and two more for the step that reaches
            // the end and the one that shows it. A looping timeline never ends: the run lasts one lap, `--frames` says more.
            const Timeline* tl = I.world.get<Timeline>(timelineEntity);
            double rate = std::clamp(double(tl ? tl->speed : 1.0f), 0.05, 20.0);
            const double scale = I.scripts.time_scale();
            if (scale > 0.0) rate *= scale;
            frameLimit = int(std::min(1.0e8, std::ceil((*doc)->duration / (engine.fixed_dt() * rate)) + 2.0));
        }
    }

    std::vector<int> shots = options.screenshotFrames;
    std::sort(shots.begin(), shots.end());
    Json shotPaths = Json::array();
    int ran = 0;
    std::vector<double> cpuMs;  // CPU time of each frame (process CPU, not wall clock): report["perf"]
    int maxDrawCalls = 0, maxEntities = 0, maxTriangles = 0, maxLights = 0;
    std::uint64_t maxTextureBytes = 0, maxMusicBytes = 0, maxAudioBytes = 0;
    std::int64_t maxTextureWantedBytes = -1;  // -1: no texture streaming
    int samples = 0;
    auto sample_render = [&] {  // the numbers perf.measure / perf.check budget: the max over the run
        maxMusicBytes = std::max<std::uint64_t>(maxMusicBytes, I.audio.music_bytes());
        // stats() builds a report, so all the decoded audio is read every 8th call (music alone: every call) and at the end of the run.
        if (samples++ % 8 == 0) {
            const auto decoded = std::uint64_t(I.audio.stats().value("decodedBytes", 0LL));
            maxAudioBytes = std::max<std::uint64_t>(maxAudioBytes, decoded);
        }
        Renderer* r = engine.renderer();
        if (!r) return;
        const RenderStats rs = r->stats(false);  // OnDemand: the last drawn frame
        maxDrawCalls = std::max(maxDrawCalls, rs.drawCalls);
        maxTriangles = std::max(maxTriangles, rs.triangles);
        maxLights = std::max(maxLights, rs.lights + rs.lights2d);  // 3D and Light2D lights of one frame
        maxTextureBytes = std::max(maxTextureBytes, r->texture_bytes());
        if (const render::TextureStreamingStats ts = r->texture_streaming_stats(); ts.enabled)
            maxTextureWantedBytes = std::max(maxTextureWantedBytes, std::int64_t(ts.wantedBytes));
    };
    // Profiler (options.profile): measure the frames after the warm-up into report["profile"]; the setting is put back at the end.
    struct ProfilerGuard {
        bool was;
        ~ProfilerGuard() { Profiler::get().set_enabled(was); }
    } profilerGuard{Profiler::on()};
    ProfileSummary profile;
    std::vector<double> gpuMs;
    bool gpuSupported = false;
    std::string gpuReason = "the GPU time was not measured";
    if (options.profile) {
        Profiler::get().set_enabled(true);
        profile.add_memory(engine.profile_memory());
    }
    for (int f = 0; f < frameLimit && !engine.quit_requested(); ++f) {
        if (auto it = replay.find(f); it != replay.end()) apply_replay_entry(I, it->second, replayProblems, f);
        const double cpu0 = process_cpu_seconds();
        if (std::size_t(f) < timing.size()) {
            I.interpAlpha = 1.0;  // a recorded run draws the real pose, like Engine::step
            I.run_frame(timing[f].first, timing[f].second);
        } else {
            engine.step(1);
        }
        cpuMs.push_back((process_cpu_seconds() - cpu0) * 1000.0);
        if (options.profile) {
            engine.profile_gpu(gpuMs, &gpuSupported, &gpuReason);
            if (f >= options.profileWarmup) {
                profile.add_frame(Profiler::get().last());
                for (double ms : gpuMs) profile.add_gpu_ms(ms);
                if ((f - options.profileWarmup) % 30 == 0) profile.add_memory(engine.profile_memory());
            }
            gpuMs.clear();
        }
        maxEntities = std::max(maxEntities, int(engine.world().entity_count()));
        sample_render();
        ++ran;
        if (wantVideo && !videoFailed && !videoStopped) {
            Image frameImg;
            std::string verr;
            if (!engine.capture_scaled(frameImg, options.renderScale, &verr)) {
                video_fail("frame " + std::to_string(f) + ": " + verr);
            } else if (avi.frame_count() > 0 && (frameImg.width != videoW || frameImg.height != videoH)) {
                // One AVI has one frame size. At --render-scale 1 the recording shows the game's look (render.lowRes, render.screen), so
                // a script or a menu that changes window.lowRes or window.screen mid-run changes the picture's size: the video stops.
                replayProblems.push_back(
                    std::string("video: frame ") + std::to_string(f) + " is " + std::to_string(frameImg.width) + "x" +
                    std::to_string(frameImg.height) + " but the video started at " + std::to_string(videoW) + "x" +
                    std::to_string(videoH) +
                    ". A video keeps the size of its first frame, so window.lowRes, window.screen "
                    "and the design size must not change the picture's size during a recording (record at "
                    "--render-scale "
                    "other than 1 to draw without the low resolution and the display screen). The video stops here (" +
                    std::to_string(avi.frame_count()) + " frames, which are kept); the run goes on.");
                videoStopped = true;
            } else {
                if (avi.frame_count() == 0) {
                    videoW = frameImg.width;
                    videoH = frameImg.height;
                }
                if (avi.frame_count() == 0)
                    if (auto b = avi.begin(aviPath, frameImg.width, frameImg.height, 1.0 / engine.fixed_dt()); !b.ok())
                        video_fail(b.error().to_string());
                if (!videoFailed)
                    if (auto a = avi.add_frame(encode_jpeg(frameImg, 85)); !a.ok()) {
                        if (avi.hit_size_limit() && avi.frame_count() > 0) {
                            // The size cap of an AVI is not a failure of the recording: the file is closed with the frames it
                            // has, and the report says where it was cut.
                            replayProblems.push_back(
                                "video: " + a.error().to_string() + " The video was cut at frame " + std::to_string(f) +
                                " and keeps its " + std::to_string(avi.frame_count()) + " frames; the run goes on.");
                            report["videoCutAtFrame"] = f;
                            videoStopped = true;
                        } else {
                            video_fail(a.error().to_string() + " The video stops here (" +
                                       std::to_string(avi.frame_count()) + " frames); the run goes on.");
                        }
                    }
                if (!videoFailed && options.videoProgress) options.videoProgress(avi.frame_count(), frameLimit);
            }
        }
        if (std::binary_search(shots.begin(), shots.end(), f)) {
            std::string path = replace_all(options.screenshotPattern, "{frame}", std::to_string(f));
            std::string serr;
            if (engine.screenshot_simulated(path, options.renderScale, options.screenshotSimulate, &serr))
                shotPaths.push_back(fs::is_absolute(path) ? path : fs::resolve(path).generic_string());
            else
                replayProblems.push_back("screenshot at frame " + std::to_string(f) + ": " + serr);
        }
        if (options.framesFromTimeline && !timelineEntity.is_null()) {
            // The frame that reaches the end of the timeline is the last one (it was recorded above).
            const Timeline* tl = I.world.get<Timeline>(timelineEntity);
            if (!tl || (!tl->playing && tl->rt.finished)) break;
        }
    }
    engine.render_now();  // OnDemand: the last frame is drawn so renderStats / the final picture exist
    if (options.profile) {
        engine.profile_gpu(gpuMs, &gpuSupported, &gpuReason);
        for (double ms : gpuMs) profile.add_gpu_ms(ms);  // the answers of the last frames, if they are ready
        profile.set_gpu_status(gpuSupported, gpuReason);
        {
            std::string driver, why;
            engine.profile_latency(&driver, &why);
            profile.set_latency_status(driver, why);
        }
        profile.set_frame_generation(engine.profile_frame_generation());
        profile.add_memory(engine.profile_memory());
        report["profile"] = profile.to_json();
    }
    report["frames"] = ran;
    if (!timelineEntity.is_null())
        if (const Timeline* tl = I.world.get<Timeline>(timelineEntity))
            report["timeline"] = Json::object({{"path", options.timeline},
                                               {"duration", std::round(double(tl->duration) * 1000.0) / 1000.0},
                                               {"ended", !tl->playing && tl->rt.finished}});
    report["screenshots"] = shotPaths;
    // The scores the game submitted with a proof ({boardId, score, proof, frame, ...}): what the validator's replay reads.
    if (Json scores = engine.captured_scores(); scores.is_array() && !scores.empty())
        report["scores"] = std::move(scores);
    sample_render();
    {
        const FrameStats cpu = compute_frame_stats(cpuMs);
        auto r3 = [](double v) { return std::round(v * 1000.0) / 1000.0; };
        Json perf = Json::object();
        perf["frames"] = cpu.count;
        perf["cpuMsAvg"] = r3(cpu.avgMs);
        {  // the median frame (what a time budget gates, with the p95) and the slowest frames (so a spike is named, not hidden)
            std::vector<double> sorted = cpuMs;
            std::sort(sorted.begin(), sorted.end());
            perf["cpuMsMedian"] = r3(sorted.empty() ? 0.0 : sorted[sorted.size() / 2]);
            std::vector<int> order(cpuMs.size());
            for (std::size_t i = 0; i < order.size(); ++i) order[i] = int(i);
            const std::size_t keep = std::min<std::size_t>(5, order.size());
            std::partial_sort(order.begin(), order.begin() + std::ptrdiff_t(keep), order.end(), [&](int x, int y) {
                return cpuMs[std::size_t(x)] != cpuMs[std::size_t(y)] ? cpuMs[std::size_t(x)] > cpuMs[std::size_t(y)]
                                                                      : x < y;
            });
            Json slowest = Json::array();
            for (std::size_t i = 0; i < keep; ++i)
                slowest.push_back(Json::object({{"frame", order[i]}, {"ms", r3(cpuMs[std::size_t(order[i])])}}));
            perf["slowestFrames"] = slowest;
        }
        perf["cpuMsP95"] = r3(cpu.p95Ms);
        perf["cpuMsMax"] = r3(cpu.maxMs);
        perf["cpuClock"] = cpu_time_is_wall_clock() ? "wall" : "process";
        perf["peakMemoryMB"] = std::round(double(peak_memory_bytes()) / (1024.0 * 1024.0) * 10.0) / 10.0;
        perf["drawCalls"] = maxDrawCalls;
        perf["entities"] = maxEntities;
        perf["triangles"] = maxTriangles;
        perf["lights"] = maxLights;
        perf["textureMB"] = std::round(double(maxTextureBytes) / (1024.0 * 1024.0) * 100.0) / 100.0;
        if (maxTextureWantedBytes >= 0)
            perf["textureWantedMB"] = std::round(double(maxTextureWantedBytes) / (1024.0 * 1024.0) * 100.0) / 100.0;
        {  // reported, never gated: the decoded audio (clips and music) and the music alone, max over the run
            const auto decodedNow = std::uint64_t(I.audio.stats().value("decodedBytes", 0LL));
            const std::uint64_t audioBytes = std::max({maxAudioBytes, maxMusicBytes, decodedNow});
            perf["audioDecodedMB"] = std::round(double(audioBytes) / (1024.0 * 1024.0) * 100.0) / 100.0;
            perf["musicMB"] = std::round(double(maxMusicBytes) / (1024.0 * 1024.0) * 100.0) / 100.0;
        }
        perf["graphics"] = I.renderer ? Json(I.gpu ? I.gpu->description() : "window") : Json("none");
        // CPU ms from the start of Engine::init to the end of the first frame (what perf.measure / the startup budget read).
        if (const double startupMs = engine.startup_timeline().startup_cpu_ms(); startupMs >= 0)
            perf["startupMs"] = std::round(startupMs * 10.0) / 10.0;
        report["perf"] = perf;
        report["startup"] = engine.startup_report();
    }
    std::vector<std::int16_t> pcm;
    int pcmRate = 0;
    if (!options.audioOutPath.empty() || wantVideo) {
        std::string aerr;
        if (I.audio.stop_recording(options.audioOutPath, &aerr, wantVideo ? &pcm : nullptr, &pcmRate)) {
            if (!options.audioOutPath.empty())
                report["audioPath"] = fs::is_absolute(options.audioOutPath)
                                          ? options.audioOutPath
                                          : fs::resolve(options.audioOutPath).generic_string();
        } else {
            replayProblems.push_back("audio recording: " + aerr);
        }
    }
    if (wantVideo && !videoFailed) {
        const bool audible =
            std::any_of(pcm.begin(), pcm.end(), [](std::int16_t v) { return v != 0; });  // a silent run has no track
        const int videoFrames = avi.frame_count();
        // A video that stopped early (the size cap, a changed picture size) has less picture than the run had sound: the
        // audio is cut to the frames kept, so it is not longer than the video and fits under the AVI cap with them.
        std::size_t pcmFrames = pcm.size() / 2;
        if (videoStopped && videoFrames > 0 && pcmRate > 0)
            pcmFrames =
                std::min(pcmFrames, std::size_t(std::llround(double(videoFrames) * engine.fixed_dt() * pcmRate)));
        auto w = videoFrames == 0
                     ? Result<void>(make_error("the run drew no frame (--frames 0?)", "Run at least one frame."))
                     : avi.finish(audible ? pcm.data() : nullptr, audible ? pcmFrames : 0, pcmRate);
        if (!w.ok()) {
            video_fail(w.error().to_string());
        } else if (videoExt == ".mp4") {
            ProcessOptions po;
            po.argv = {options.ffmpegPath,
                       "-y",
                       "-loglevel",
                       "error",
                       "-i",
                       aviPath,
                       "-vf",
                       "scale=trunc(iw/2)*2:trunc(ih/2)*2",
                       "-c:v",
                       "libx264",
                       "-preset",
                       "slow",
                       "-crf",
                       "18",
                       "-pix_fmt",
                       "yuv420p",
                       "-c:a",
                       "aac",
                       "-b:a",
                       "192k",
                       "-movflags",
                       "+faststart",
                       options.videoOutPath};
            po.captureStdout = false;
            po.timeoutSeconds = 1800;
            auto pr = run_process(po);
            std::error_code ec;
            std::filesystem::remove(fs::os_path(aviPath), ec);
            if (!pr.ok())
                video_fail("cannot start ffmpeg (" + options.ffmpegPath + "): " + pr.error().to_string());
            else if (pr->exitCode != 0)
                video_fail("ffmpeg failed (exit " + std::to_string(pr->exitCode) +
                           "): " + pr->stderrText.substr(0, 600) + " Record an .avi instead if this keeps failing.");
        }
        if (!videoFailed) {
            report["videoPath"] = fs::is_absolute(options.videoOutPath)
                                      ? options.videoOutPath
                                      : fs::resolve(options.videoOutPath).generic_string();
            report["videoFrames"] = videoFrames;
            report["videoAudio"] = audible;
        }
    }
    if (!options.stateOutPath.empty()) {
        auto w = fs::write_text(options.stateOutPath, dump_json(engine.state()));
        if (w.ok())
            report["statePath"] = fs::is_absolute(options.stateOutPath)
                                      ? options.stateOutPath
                                      : fs::resolve(options.stateOutPath).generic_string();
        else
            replayProblems.push_back("state dump: " + w.error().to_string());
    }

    Json scriptErrs = Json::array();
    for (const ScriptError& e : engine.scripts().errors()) scriptErrs.push_back(e.to_string());
    report["scriptErrors"] = scriptErrs;
    // The watchdog cut a callback: the simulation skipped the rest of it, at a point that depends on the machine's speed. The
    // run (and a replay hash taken from it) is not valid, whatever --allow-script-errors says.
    const bool watchdogCut = engine.scripts().watchdog_cut_count() > 0;
    report["replayValid"] = !watchdogCut;
    if (watchdogCut) {
        Json cutList = Json::array();
        for (const ScriptWatchdogCut& c : engine.scripts().watchdog_cuts()) cutList.push_back(c.to_string());
        report["watchdogCuts"] = cutList;
        replayProblems.push_back(
            std::format("the script watchdog stopped {} callback(s), so this run is NOT valid and cannot be replayed "
                        "to the same result ({}{}; watchdogCuts lists the latest cuts)",
                        engine.scripts().watchdog_cut_count(),
                        engine.scripts().watchdog_cut_count() > cutList.size() ? "the oldest one listed: " : "",
                        cutList.empty() ? std::string() : cutList[0].get<std::string>()));
    }
    Json sceneErrs = Json::array();
    if (I.sceneErrorCount > 0)
        for (const std::string& s : I.sceneIssues) sceneErrs.push_back(s);
    report["sceneErrors"] = sceneErrs;
    if (!match.is_null()) {
        const Json info = net::Replication::of(engine).info();
        if (const auto played = info.find("match"); played != info.end()) {
            report["match"] =
                Json::object({{"step", played->value("step", 0)}, {"steps", played->value("received", 0)}});
            if (const auto it = played->find("desync"); it != played->end()) {
                report["match"]["desync"] = *it;
                replayProblems.push_back("the replay did not give the match that was recorded: " +
                                         it->get<std::string>());
            }
        }
    }
    report["logErrors"] = error_count() - errorsBefore;
    if (!replayProblems.empty()) report["problems"] = replayProblems;
    int code = 0;
    if (options.failOnScriptError && (!scriptErrs.empty() || I.sceneErrorCount > 0)) code = 1;
    if (watchdogCut && options.failOnWatchdogCut) code = 1;
    if (report.contains("match") && report["match"].contains("desync")) code = 1;
    if (videoFailed || videoStopped)
        code = 2;  // a video that stopped early is a problem of the run, though its file is there
    if (!I.xrRequiredFailure.empty()) {
        report["error"] = I.xrRequiredFailure;
        code = std::max(code, 1);
    }
    engine.shutdown();
    return finish(code);
}

}  // namespace fa
