// Engine: owns every subsystem and runs the game loop.
//
// One frame (Engine::frame):
//   (events were fed by the platform/injection since the last frame; input.begin_frame at the END of a simulated frame)
//   N x fixed step @ fixedHz:  scripts.fixed_update -> physics.step -> scripts.dispatch_events -> input.end_fixed_step
//     (each step reads the input in an Input::FixedScope: a press or release reaches exactly one step, see "TWO VIEWS"
//      in fa/platform/input.h; everything after the steps reads the frame's own view)
//   ui.update (layout, focus, widget events) -> scripts.dispatch_events
//   scripts.update(dt) -> animators/particles -> audio.update -> scripts.late_update
//   physics.step and animators/particles are scaled by scripts.time_scale() (game.paused: frozen)
//   localization: Text/widget `key`s are rewritten after every scene load, after scripts.late_update and before drawing
//   renderer: ui.layout -> begin_frame -> render_world -> end_frame
//   world.flush() (deferred destroys), pending scene change, hot-reload poll
//
// Headless + deterministic (Engine::step): every frame advances exactly
// 1/fixedHz seconds with one fixed step, so a run with the same seed and the
// same injected input always produces the same state and pixels.
//
// Built-in commands (registered in init, exposed to MCP/AI/CLI):
//   engine.info, project.info, scene.list_entities, scene.get_entity,
//   scene.spawn, scene.destroy, scene.set_component, scene.remove_component,
//   scene.load, scene.save, scene.reload, game.step, game.input, game.screenshot,
//   game.state, game.logs, game.pause, game.resume, audio.log, ui.state, i18n.state, i18n.set_language, script.eval, script.errors,
//   physics.raycast, api.components, api.commands, api.scripting, assets.list
#pragma once

#include <atomic>
#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/audio/audio.h"
#include "fa/core/command.h"
#include "fa/core/crypto.h"
#include "fa/core/load_trace.h"
#include "fa/core/profiler.h"
#include "fa/core/startup.h"
#include "fa/physics/physics.h"
#include "fa/platform/app.h"
#include "fa/platform/http.h"
#include "fa/platform/input.h"
#include "fa/render/renderer.h"
#include "fa/runtime/project.h"
#include "fa/runtime/snapshot.h"
#include "fa/scene/world.h"
#include "fa/script/script.h"
#include "fa/services/platform.h"

namespace fa {

namespace render {
enum class XrApi : std::uint8_t;  // fa/render/xr_graphics.h
}

struct ImageF;
namespace net {
class NetHub;
}
class XrOwnership;

// When Engine::step/frame draws the world.
//   Always:   every frame is drawn (windowed play, the editor).
//   OnDemand: every frame is SIMULATED (scripts, physics, audio, sprite animators and particles in the fixed step) but the
//             world is only drawn when a picture is requested: Engine::screenshot() (and game.screenshot) draws the
//             current state first, Engine::render_now() draws explicitly, and a headless `factoria run` draws its
//             last frame. A screenshot at frame N is pixel-identical in both modes. Headless tests and
//             `factoria call/session` use OnDemand (software rendering costs ~40 ms/frame); camera helpers
//             (Renderer::world_to_screen) need a drawn frame, so Engine::renderer() (what scripts reach them through)
//             draws the current state first when frames were simulated since the last draw.
enum class RenderMode { Always, OnDemand };

// The `comments` attribute of an .exr screenshot (Engine::capture_linear): what the file holds.
inline constexpr const char* kExrScreenshotHolds =
    "FactorIA screenshot: scene-linear light (Rec.709) before exposure, tone mapping, colour grading and the interface";

struct EngineConfig {
    std::string projectDir = ".";  // folder containing factoria.json
    std::string scene;             // start scene override ("" = project mainScene)
    // Start with an empty world: no scene is loaded (neither `scene` nor mainScene), so no script of a scene runs. For tools that only
    // need the commands (`factoria session --no-scene`, the lightmap bake helper).
    bool noStartScene = false;
    // Props of the start scene (a JSON object; null = none): what its scripts read with game.sceneProps() from their first
    // start(). `factoria run --props` sets it. Like scene.load(path, {props}), a reload keeps them.
    Json sceneProps;
    bool headless = false;  // no window; offscreen GPU (HeadlessGpu)
    bool graphics = true;   // false = no GPU at all (pure logic tests); renderer() == nullptr
    // The graphics context was opened before init by Renderer::open_context (run_windowed does, so the window shows a first
    // frame before the game's files are read): the renderer uses it instead of opening one. Ignored without a window.
    bool adoptGraphicsContext = false;
    bool audioDevice = true;  // false = null audio device (always false when headless)
    // Above 0, for a tool that is mostly silent: the device is opened by the first sound and closed after this many
    // seconds without one (Audio::set_on_demand). 0: opened at start and kept, as a game does.
    double audioIdleCloseSeconds = 0.0;
    int width = 0, height = 0;  // override design resolution (0 = project)
    std::uint64_t seed = 1;     // world RNG seed
    // Worker threads of the job system (fa/core/jobs.h): "auto", "inline" or a number 0..32; "" = the FA_JOB_THREADS
    // environment variable, else factoria.json runtime.jobThreads, else "auto". The first engine of a process starts the
    // pool with it; an engine started while another runs shares that pool (jobs.info says what runs). A bad value makes
    // init fail. Threads never change what the game computes.
    std::string jobThreads;
    // The GPU backend to draw with (M77-P9a): "auto", "gl", "gles3", "webgl2", "d3d11", "metal", "d3d12" or "vulkan"
    // (render:: gpu_backend_name); "" = the FA_GPU_BACKEND environment variable, else the choice graphics.backend
    // stored in the game's user settings (graphics_backend.json in fs::user_dir(); not read with memoryStorage), else
    // factoria.json render.backend, else "auto" (gpuBackendAuto where this binary has it, else the sokol backend it was
    // built with). An unknown name makes init fail with the valid names; one this platform or build does not have is a
    // warning and "auto". D3D12 and Vulkan draw into the window with a swapchain of their own (the engine claims the
    // native window from the platform) or headless offscreen; when the one asked for cannot start (no driver, no such
    // GPU, a window that cannot take its swapchain: a Linux EGL build's window, the editor's view) the engine first
    // calls gpuBackendFailed (windowed runs only), and when that does not take the process over it warns once with the
    // first error and draws with the sokol backend of this build in the same process. Engine::startup_report names the
    // one that runs, the one asked for and why it fell back (gpu.backend, gpu.requestedBackend, gpu.backendFallback).
    std::string gpuBackend;
    // What "auto" draws with in this binary when it has it (M77-P9e2): the Vulkan player of Linux and Android sets
    // Vulkan; Default = the sokol backend. Not used when FA_GPU_FALLBACK_FROM names it (that backend already failed).
    GpuBackend gpuBackendAuto = GpuBackend::Default;
    // Called once, in a window, when the backend asked for (Vulkan, D3D12) cannot start, BEFORE the in-process fallback
    // to the sokol backend (backend name, why). The Vulkan player of Linux and Android starts the OpenGL player here
    // (it does not return when that works, fa/runtime/gpu_launch.h): the in-process fallback runs only when this is
    // empty or returns, so a Vulkan failure is never hidden by it. `why` starts with kGpuWindowPathReason when the
    // window cannot take the swapchain at all (fa/runtime/gpu_backend_choice.h).
    std::function<void(const std::string& backend, const std::string& why)> gpuBackendFailed;
    // Tests: called before each start of the renderer on a backend (in a window, after D3D12 or Vulkan claimed it); a
    // non-empty answer makes that start fail with it (before any device is made; a claimed window is released), so the
    // fallback can be checked on a machine where every backend works. Empty = none.
    std::function<std::string(GpuBackend backend)> gpuStartFault;
    // The calendar date `game.today()` answers, "YYYY-MM-DD" ("" = the fixed default, kDefaultDate 2026-01-01: a
    // simulation never reads the clock). A host with a window puts the player's real date here (run_windowed does, with
    // local_calendar_date()); `factoria test`, headless runs, `factoria call/session` and the MCP server leave it empty
    // unless --date says otherwise; a replay file carries the date it was recorded on. An impossible date makes init
    // fail.
    std::string date;
    // Show the touch interface on a desktop: touch-only controls (TouchStick, TouchButton) are drawn and
    // Input::last_device() says touch (`factoria run --touch`). Same setting as the ui.force_touch command and
    // game.screenshot {forceTouch}.
    bool forceTouch = false;
    int dateUtcOffsetMinutes =
        0;  // the player's offset from UTC in minutes (utcOffsetMinutes of game.today()); 0 for a fixed date
    // The date above came from the player's real clock (a window: run_windowed, the editor's Play), so game.today({ source: "guarded" })
    // reads the device's wall and boot clocks and keeps its anchor in the save folder, and { source: "validator" } asks the project's
    // validator (platform.validator.url) for a signed time. Off (the default: tests, headless runs, `factoria call`, the MCP server,
    // replays): every source answers `date` and nothing reads a clock.
    bool liveClock = false;
    // Windowed runs only (run_windowed / make_app_desc): draw this many frames, then close the window; the exit code is
    // 1 when a script recorded an error by then. For smoke-testing an exported game (factoria_player --frames N). 0 =
    // run until closed.
    int maxFrames = 0;
    // Windowed runs only: an input replay (the JSON `input.record` writes, the one `factoria run --input` plays) the
    // window plays while it runs: the entry of frame N is applied before the Nth frame is simulated, as in a headless
    // run. The frame times are the real ones (a replay's "timing" is not used), so a replay made of presses and
    // releases plays the same but a game that reads dt may differ from the recording. The player logs "player:
    // replaying <file>" and "player: replay done after N frames" (the window stays open). The iOS player takes the file
    // from the FA_INPUT_REPLAY environment variable (`xcrun simctl launch` with SIMCTL_CHILD_FA_INPUT_REPLAY; the
    // `player.run_ios_sim` command does it). "" = none.
    std::string inputReplayPath;
    // The engine runs inside an exported player (player/main.cpp sets it, on every platform): the scripts get no read
    // checks on `Entity`, the namespaces of "factoria" and the `expect` matchers (they cost nothing there), and their
    // errors may say the player is older than the game's engine (ScriptSystem::set_exported_player). `factoria test` /
    // `run` / `mcp` and the editor leave it false: engine and player are one binary there.
    bool exportedPlayer = false;
    // An invitation to a lobby that came on the command line (the player: Steam's "+connect_lobby <id>", or
    // "+net_invite <text>"): the game gets it as netInvite at its first frame and net.lobby.info keeps it. "" = none.
    std::string invite;
    // Windowed runs: called with a sentence for the player when a native plugin ended the game before it started (plugin API
    // 6, api->request_quit with a message: "Start the game from Steam."). The exported player shows it where its platform has
    // a way to (a message box on Windows when nobody reads the console) and always writes it to standard error and the log.
    // Not set = only the log.
    std::function<void(const std::string& message)> startupMessage;
    bool hotReload = true;  // watch scripts/scenes/assets (desktop, not headless)
    // Watch only the files that are replaced in place (materials, shader snippets, textures, fonts, models, audio clips
    // and songs: a song reloads in the MusicPlayers that play it) and leave scripts, scenes and locales alone. For
    // hosts that manage those themselves (the editor). Ignored when hotReload is on, which already watches everything.
    bool hotReloadAssets = false;
    // How hot reload learns of changes: a FileWatcher on a thread (FSEvents, inotify, ReadDirectoryChangesW; the files
    // are looked at only when it says so) or a look at all of them every 0.25 s inside a frame. Unset: the watcher for a
    // windowed engine on a desktop, the look for a headless one (a test or a command steps frames and expects the reload
    // in them). A game without hot reload opens none.
    std::optional<bool> fileWatcher;
    bool editorMode = false;  // editor drives the loop; game starts paused
    RenderMode renderMode = RenderMode::Always;
    // Isolate script storage (the `storage` module) in memory: nothing is read from or written to disk. Headless
    // runs and tests set this so runs do not leak state into each other (needs ScriptSystem::set_storage_mode).
    bool memoryStorage = false;
    // Where the native plugins' libraries are (fa/runtime/plugins.h): an exported game keeps them next to its executable.
    // "" = in each plugin's folder (factoria.json "plugins"), as `factoria run`, the editor and tests use them.
    std::string pluginDir;
    // Called with a plugin library's file (UTF-8, the file about to be opened) right before the engine opens it, after
    // projectTrusted answered true: false (and `why`) refuses to open it. A host that trusts a project by the hashes of its
    // files (apply_project_trust) says here whether the library is still the file those hashes were made of, so a file
    // swapped after the trust check never runs. Empty: no check (the exported player, tests).
    std::function<bool(const std::string& file, std::string& why)> pluginLibraryUnchanged;
    // Which backend answers the game's `platform` calls (docs/PLATFORM.md, "Which backend runs"): "" = automatic (the store
    // plugin the game declares, else platformFallback), "fake" (deterministic, in memory: headless runs, tests, `factoria
    // call/session` and the MCP server always use it), "none", or the name of a plugin that registered a backend.
    std::string platformBackend;
    // What automatic falls back to when no plugin offers a backend: "fake" (development: purchases are not real) or "none"
    // (exported games: a shipped game must never get free purchases from the fake).
    std::string platformFallback = "fake";
    // The public key that checks the answers of the purchase validator (platform.purchases.validate, docs/platform/
    // PLATFORM_VALIDATOR.md): the project's signing key. An exported player carries it in its player slot and uses that when this is
    // empty; the editor, the CLI and tests set it (tooling's apply_project_validator_key reads it from the project's key store).
    // Without any key every purchase stays pending, with the reason.
    std::optional<crypto::Ed25519PublicKey> validatorPublicKey;
    // The HTTP client that talks to the validator; null = the system's client. Tests pass their own (no network).
    std::shared_ptr<HttpClient> validatorHttp;
    // The run is a replay that proves a score (the validator's child, `factoria run --headless`, docs/platform/PLATFORM_VALIDATOR.md,
    // "Scores"): platform.leaderboards.submit with a proof is accepted at once, unverified, and kept for Engine::captured_scores()
    // (report["scores"]), and the run does not record its own input. run_headless turns it on for every headless run.
    bool captureScores = false;
    // The language to start in (a tag of factoria.json localization.languages, "" = automatic): overrides the choice below and
    // the FA_LANGUAGE environment variable. Automatic: headless runs (tests, the MCP server, `factoria call`) and the editor
    // always start in localization.defaultLanguage so that what they print and save does not depend on the machine; a game in
    // its own window and an exported game start in the best match of the system's languages. docs/LOCALIZATION.md.
    std::string language;
    // Compiles custom materials (MeshRenderer.material) for the renderer, host dialect only (Renderer::set_shader_compiler).
    // `factoria` and the editor pass the tooling's compile_material (fa_runtime cannot depend on fa_tooling); empty = an
    // exported game, which reads the compiled twins shipped next to each material.
    ShaderCompiler shaderCompiler;
    // The script debugger (fa/script/debugger.h): when set, the engine runs the game's scripts in debug mode (instrumented,
    // breakpoints and stepping, the stopped game inspected through the debugger's DebugClient). Null = a normal run, with
    // no cost. `factoria dap` and `script.trace` create it; the Engine hands it to its ScriptSystem before the scripts start.
    std::shared_ptr<ScriptDebugger> scriptDebugger;
    // Put before every script error this engine logs ("client 1: "): for engines that share a process, as the clients of
    // net.testSession do with the server. "" = nothing.
    std::string scriptErrorLabel;
    // Loading trace (fa/core/load_trace.h): from init on, the engine notes which project files each scene reads first, how
    // long each scene takes to its first frame and which assets decode slowest (Engine::loading_report). Tooling sets it
    // (the editor's Play, `factoria run`, play.auto); an exported game never does, so a shipped player records nothing.
    // The trace is this engine's (its owner is the Engine): only reads made inside the engine's entry points (init, frame,
    // step, load_scene*, reload_scene, render_now), or on threads that carry its owner, are recorded; an editor panel or a
    // tool reading files meanwhile is not.
    bool traceLoads = false;
    // Called with the first-use order of the trace when it ends (shutdown, or end_load_trace): the editor and `factoria`
    // merge it into the project's .factoria/cache/load-order.json (fa/tooling/load_order.h), which a release export packs
    // game.pak by. On the thread that ends the trace; it must not wait on disk there when that is a UI thread. Empty = kept nowhere.
    std::function<void(const LoadOrder&)> loadOrderSink;
    // Background loading (docs/PERFORMANCE.md, "Background loading") takes the TIMED budget of factoria.json
    // (runtime.loadBudgetMs / uploadBudgetMB: only the files that are ready, a frame never waits) also without a window.
    // Off (the default): tests, headless runs and the editor take a fixed number of files per frame, waiting for each, so
    // the frames do not depend on the machine. A game with a window always uses the timed budget; a replay uses the units
    // its recording kept.
    bool timedLoads = false;
    // Whether the project's own code may run: its native plugins, and its tests and tools beyond {read, state}. The host
    // sets it from fa::project_trusted (tools/common/include/fa/tooling/project_trust.h); the exported player sets it to return true (its
    // plugins come from the export: only the game next to the player's own executable). Empty: the project is not trusted.
    std::function<bool()> projectTrusted;
    // Tests: factoria.json "xr": {"start"} also starts a headset session in a game without a window.
    bool xrWithoutWindow = false;
    // Tests: the headset gets the renderer's images through the structures of this API, also in a game without a window
    // (the simulated runtime takes the images of any backend).
    std::optional<render::XrApi> xrImagesApi;
    // Engine::set_replay_headset from the start of init, so that no script of the game runs before it holds.
    std::optional<bool> replayHeadset;
    // This engine is a dedicated server: nobody plays at it (scripts read it as net.dedicated). run_server sets it.
    bool dedicatedServer = false;
};

// Why Engine::init returned false without an error: a native plugin asked the game to end before it started (plugin API 6,
// api->request_quit; only an exported game obeys). The host shows `message` to the player when it is not empty and exits
// with `exitCode`.
struct StartupQuit {
    std::string plugin;
    int exitCode = 0;
    std::string message;
};

class Engine final : public ScriptHost {
public:
    Engine();
    ~Engine() override;

    // Loads the project, creates subsystems and loads the start scene. In
    // windowed mode call this from the AppDesc.init callback (GPU ready).
    bool init(const EngineConfig& config, const GfxEnvironment* gfx, std::string* error);
    void shutdown();
    // The app ends and the process with it, without shutdown() (Android: the system destroyed the activity, whose surface
    // is gone, so nothing may touch the GPU). Raises the scripts' "quit" (ScriptSystem::app_ending), writes the storage
    // still waiting, stops the pads' rumble (the window layer sends it to the hardware) and closes the audio device (only the
    // device: the music and the clips are not released, nothing is waited for). Runs
    // once, on the engine's thread; does nothing before init() or after shutdown().
    void end_app();

    // Variable-dt frame (windowed). Uses a fixed-step accumulator.
    void frame(double dt);
    // Deterministic frames of exactly 1/fixedHz (headless, tests, AI agents).
    void step(int frames = 1);
    // One fixed step of the simulation and nothing else: no frame, no onUpdate or onLateUpdate, no UI, nothing drawn and no
    // sound mixed. The step reads the input as it stands, and entities it destroyed are gone when it returns. For code that
    // runs the simulation itself after restore() (a rollback). A game that only advances calls step(). No-op before init().
    void simulate_step();

    // Takes the whole state of the running game into `into` (fa/runtime/snapshot.h, docs/REWIND.md), between two frames or
    // two fixed steps. An error says why it cannot be taken now and leaves `into` empty.
    Result<void> capture(EngineSnapshot& into);
    // Puts the game back as `from` found it, between two frames or two fixed steps: whole, or an error and nothing
    // changed (another scene, scripts reloaded, a step running...). The snapshot can be restored again and again.
    Result<void> restore(const EngineSnapshot& from, const RestoreOptions& options = {});
    friend class PlayRewind;  // play.snapshot, play.restore and runtime.rewind (internal/rewind.h)

    bool load_scene(std::string_view path, std::string* error);  // immediate; the scene has no props
    // Immediate, and the scene starts with `props` (a JSON object, see EngineConfig::sceneProps): game.sceneProps().
    bool load_scene(std::string_view path, const Json& props, std::string* error);
    // Replaces the world with a scene given as JSON (immediate; `sourceName` is only used in messages). Unlike
    // load_scene it does NOT change the current scene path (engine.info / game.state / scene.save / scene.reload keep
    // pointing at the file being edited), so editors can restore snapshots without temp files.
    bool load_scene_json(const Json& scene, std::string_view sourceName, std::string* error);
    // Names the current scene without loading anything (what engine.info / scene.save / scene.reload mean). An editor puts its
    // own back after a play session in which the game changed scene.
    void set_scene_path(std::string_view path);
    void reload_scene();  // keeps the scene's props

    // A scene change a script asked for (scene.load, scene.reload, an async load whose files are ready) waits for the end of a
    // frame. A host whose frames do not always run the game (the editor) reads it, drops it or makes it now.
    std::optional<std::string> pending_scene_change() const;
    void cancel_scene_change();
    void apply_scene_change_now();
    // `allow` is asked with the path before a waiting change is made (false drops it); `done` is told after one that loaded.
    // Either may be empty.
    void set_scene_change_guard(std::function<bool(const std::string&)> allow, std::function<void()> done);

    // Input recording (docs/DEBUGGING.md, the `input.record` command): from now on every key, mouse, touch, gamepad and Back
    // event the game receives, the frame times, the clipboard reads and the answers of http.fetch are written in the input
    // replay format. Starting again drops what was recorded. Start and stop BETWEEN frames: the frame that is running is not
    // replayed whole. stop_input_recording() returns the replay (what `factoria run --headless --input` plays), also when
    // nothing was recorded; frames are numbered from the start. What is held at the start (keys, buttons, pads) is part of
    // the replay. A request still waiting for its answer at the stop is not in it, nor are the ones made after it.
    void start_input_recording();
    Json stop_input_recording();
    bool input_recording() const;
    std::size_t input_recording_frames() const;  // frames recorded so far
    // The replay recorded so far, without stopping the recording (stop_input_recording does, and also adds the answers of http.fetch).
    // What a score proof sends (fa/runtime/score_gate.h).
    Json recorded_input() const;
    // The proof submits of a run with EngineConfig::captureScores: [{boardId, score, proof, frame, level?, timeMs?, playerId?}] in
    // submit order (an array, empty without any).
    Json captured_scores() const;

    // True when Engine::init left out a native plugin of this platform because EngineConfig::projectTrusted said no (or was
    // empty): the plugin loader only, never a tool or a test that asked the same function. A host that finds the project
    // trusted later starts the engine again so those plugins load.
    bool plugins_held_back_for_trust() const;

    // True while the world is a Play session's copy of the scene (the editor sets it from Play to Stop, also while paused): what a
    // command writes into it is thrown away at Stop. A command that edits the scene's own data (SceneSettings.lightmaps after a bake)
    // refuses or skips its write then, and says so.
    bool play_world() const;
    void set_play_world(bool on);

    // State
    bool paused() const;
    void set_paused(bool paused);

    // ---- Turning the game back, for a host (the editor's time bar, docs/REWIND.md) -------------------------------------
    // The past a host keeps when the project's runtime.rewind keeps none. It belongs to this running engine only: nothing
    // is written anywhere, and the game does not see it (game.rewind and a play.snapshots asked from inside a frame answer
    // as in an exported game). nullopt, or 0 seconds: none. Ignored before init() and while the project keeps its own.
    void set_host_rewind(std::optional<ProjectSettings::RewindSettings> settings);
    // What play.snapshots answers, without going through the command registry.
    Json rewind_status() const;
    // Grows each time files of the project changed on disk (every file while a FileWatcher runs, the folders of hot
    // reload otherwise). A panel that shows a file looks at it again when this differs from what it saw.
    std::uint64_t files_revision() const;
    // What tells the engine of changes: "fsevents", "inotify", "windows", "poll", or "" without a FileWatcher (the engine
    // looks itself, every 0.25 s of its frames).
    const char* file_watcher() const;
    // Reads again project files that a tool has just written (project-relative paths) without waiting for the hot reload
    // poll, and also when two writes fell in one step of the file system's clock (the poll compares file times): pictures,
    // models and materials of the renderer, and the CPU mesh surfaces of .glb/.gltf files. For editor tools; a running
    // game is not told anything else.
    void reload_assets(const std::vector<std::string>& paths);
    // The host renamed files of the project (assets.move). `movedTo` answers where a project-relative path went, "" when
    // it stayed; `rewritten` holds the files (by their new paths) whose content changed. The watch of the files follows,
    // so hot reload sees no file gone and no new one; the current scene keeps its world and takes its new path; the
    // rewritten assets and factoria.json are read again. The host rewrites the world's own references itself, before the next
    // frame or over several.
    void files_moved(const std::function<std::string(const std::string&)>& movedTo,
                     const std::vector<std::string>& rewritten);
    std::uint64_t frame_index() const;
    std::uint64_t fixed_step_index() const;  // fixed simulation steps run so far (frame(dt) runs 0..5 of them)
    bool quit_requested() const;
    // Set when init() returned false because a plugin asked the game to end (the error text then says only that). The
    // windowed run (start_game) and the player read it: exit code, message box. Empty otherwise.
    const std::optional<StartupQuit>& startup_quit() const;

    // Applies one input-replay entry ({"press":[..],"release":[..],"keys":{..},"mouse":{..}}, format in
    // HeadlessRunOptions below) to the input state; problems (unknown names...) are appended to `problems`.
    void apply_input_entry(const Json& entry, std::vector<std::string>& problems, int frame = 0);
    // The input of the next frames comes from a replay, until a call with nullopt: the headset is the recording's, so
    // xr.start, xr.stop, xr.recenter and xr.simulate touch none. `xrEntries`: the file has "xr" entries
    // (replay_has_xr, fa/runtime/input_recorder.h).
    void set_replay_headset(std::optional<bool> xrEntries);
    // Asked before a hand takes a thing (fa/runtime/xr_interaction.h); null = every thing may be taken. Not owned.
    void set_xr_ownership(XrOwnership* ownership);

    // Draws the current state now when it has not been drawn yet (RenderMode::OnDemand); no-op otherwise.
    void render_now();
    // Draws the current state again `frames` times, whether or not it was drawn already (a no-op without a renderer). Time does
    // not move and nothing the game's scripts can read changes, but a draw consumes the debug-draw queue: the redrawn
    // picture has none of its lines, and lines queued since the last draw are gone. For measuring (the GPU timers answer a few
    // frames late, render.frame_graph's profileFrames).
    void redraw(int frames = 1);
    // True when the world was not drawn since a frame could have changed it (RenderMode::OnDemand, or keep_picture).
    bool render_pending() const;
    // For an editor that shows the game's target as a picture (EngineConfig::editorMode): while on, frame() of a paused
    // engine does not draw, so the target keeps the last picture and render_pending() is true; render_now() and a
    // screenshot draw the current state. It draws all the same with an XR session, before the first picture, and while a
    // LevelGeometry still has columns to build. No effect on a running game.
    void keep_picture(bool keep);
    // Times the world was drawn: by frame(), render_now(), redraw() and captures.
    std::uint64_t draw_count() const;

    // Screenshot of the game target (PNG). Works headless and windowed.
    bool screenshot(std::string_view path, std::string* error) override { return screenshot_scaled(path, 1.0, error); }
    // Render scale (0.25 .. 4, output at most 8192 px per side): draws the same design-size frame into an image `scale`
    // times larger, like a fullscreen window does (layout, camera and visible area unchanged, text and shapes sharp).
    bool screenshot_scaled(std::string_view path, double scale, std::string* error) override;
    // Same, with the colour-vision simulation `simulate` ("", "none", "greyscale", "protanopia", "deuteranopia",
    // "tritanopia") applied to the saved pixels on the CPU. What the game draws is not changed.
    bool screenshot_simulated(std::string_view path, double scale, std::string_view simulate,
                              std::string* error) override;
    // The picture now at the held render scale as pixels (ScriptHost::capture_frame: render.captureTexture).
    bool capture_frame(Image& out, std::string* error) override;
    // The same picture as screenshot_scaled, as pixels (row 0 = top). A scale other than the held one draws the frame again natively at
    // that scale (sharp, never upscaled). A scale equal to the held one is the picture as the player sees it: with the player's render
    // scale below 1 that is the design-size image the upscale stage made (capture_frame is this call), not a smaller native image.
    bool capture_scaled(Image& out, double scale, std::string* error);
    // The frame now in scene-linear light (Renderer::capture_linear): drawn again natively at `scale` without the screen-space
    // items, before exposure, tone mapping and grading, so values go above 1. What an .exr screenshot holds. False + message in
    // gamma colour space, on a GPU without float render targets, and from inside a frame.
    bool capture_linear(ImageF& out, double scale, std::string* error);
    // The two eyes of a headset in the frame capture_scaled draws at `scale` (their own size times it). Either pointer may
    // be null. False + message when that frame was not drawn in two eyes.
    bool capture_eyes(Image* left, Image* right, double scale, std::string* error);
    // The picture now, or the part of it inside `region` ({x, y, w, h} in design pixels; w or h <= 0 = the whole view),
    // magnified `zoom` times (0.25 .. 32, the result at most 8192 px per side). Up to 4x the frame is drawn again at that
    // render scale and cropped, so lines, text and shapes stay sharp (HUD and visible area as in a normal screenshot).
    // Above 4x the 4x picture is enlarged with nearest-neighbour sampling (hard pixel blocks). The region is clamped to the
    // view; the result is round(w * zoom) x round(h * zoom) of the clamped region.
    bool capture_region(Image& out, const Rect& region, double zoom, std::string* error);
    // The checks of capture_region on their own, for the arguments of a command: `region` clamped to a view of
    // `viewSize` design pixels, and the size in pixels of the result. `error` is empty when the request is valid.
    struct RegionPlan {
        std::string error;                      // what is wrong and how to fix it; empty = valid
        double x0 = 0, y0 = 0, x1 = 0, y1 = 0;  // the clamped region in design pixels
        int width = 0, height = 0;              // the size of the result
    };
    static RegionPlan plan_region(Vec2 viewSize, const Rect& region, double zoom);
    // Keeps the render scale at `scale` between captures (a video draws every frame at one scale; without it each
    // capture would recreate the targets). Same limits as screenshot_scaled; false + message when out of range.
    // A held scale is a size: it replaces the player's option (window.renderScale, Engine::set_render_scale) and the upscaler's quality,
    // and has no upscale stage (except the sharpening at scale 1), until set_render_scale sets the player's option again.
    bool hold_render_scale(double scale, std::string* error);
    // JSON dump of the world for AIs: entities, components, physics, logs, errors.
    Json state(const Json& query = Json::object());
    // Runs the rule layers (Tilemap.rules, M102) of the world once, as each fixed step does before the physics step: every Tilemap
    // with `auto` rules whose logic layer changed since the last pass is dressed again around the changes. A caller that edits a
    // world without playing (the editor after a command) calls it; returns the number of evaluations it ran.
    int update_tile_rules();

    const ProjectSettings& project() const;
    const EngineConfig& config() const;
    HeadlessGpu* headless_gpu();

    // ScriptHost
    void reset_simulated_headset() override;
    World& world() override;
    Input& input() override;
    Audio& audio() override;
    Physics& physics() override;
    Renderer* renderer() override;
    const TextMeasurer* text_measurer() const override;
    const CameraSet* camera_set() const override;
    UiSystem* ui() override;
    CommandRegistry& commands() override;
    Json project_settings() const override;
    void storage_key_material(std::string& secret, std::string& gameId) const override;
    std::string storage_secret_store_app() const override;
    Vec2 design_size() const override;
    double fixed_dt() const override;
    Clipboard* clipboard() override;  // the system's in a game window, an in-memory one everywhere else
    // What clipboard reads returned since the last call (oldest first), once log on is set: the editor's play session
    // records them as the "clipboard" of the frame they happened in. Off by default; set false to stop logging.
    void log_clipboard_reads(bool on);
    std::vector<std::string> take_clipboard_reads();
    WindowControl* window() override;  // nullptr unless the game owns a real window (not headless, not the editor)
    PlatformServices* platform_services() override;
    WebSocketClient*
    websocket_client() override;  // the platform's; a scripted in-memory one when the platform backend is "fake"
    const I18n* i18n() override;
    const RichTextStyle* rich_text_style() override;
    std::string set_language(std::string_view language) override;
    double preload_time_budget_ms() const override;
    void drop_script_jobs(const std::vector<int>& jobs) override;
    void drop_script_assemble_jobs(const std::vector<int>& jobs) override;
    // Drops the level.assemble_start jobs with these ids (the script API's own jobs; wfc generations have separate ids).
    void drop_assemble_jobs(const std::vector<int>& jobs);
    void drop_script_background_loads() override;
    Result<int> background_load_start(int kind, const std::vector<std::string>& paths, const Json* props) override;
    bool background_load_cancel(int id) override;
    ScriptNetRole net_role() const override;
    bool routes_input() const override;
    Input& input_for(Entity e) override;
    Input* input_after_await() override;
    bool net_predicts(Entity e) const override;
    void script_spawned(Entity e, Entity by) override;
    void query_begin(Entity by) override;
    void query_end() override;
    bool net_replaces(Entity e, std::string_view component, std::string_view field) const override;
    bool net_owns(Entity e) const override;
    Json net_status() const override;
    Result<Json> net_request(std::string_view op, const Json& args, Entity e) override;
    void background_loads_reset() override;
    void request_scene_change(std::string_view scenePath) override;
    void request_scene_change_with_props(std::string_view scenePath, const Json& props) override;
    void request_scene_reload(std::string_view scenePath) override;
    const Json& scene_props() const override;
    void request_quit() override;
    void step_frames(int n) override;
    // Forces the touch interface on or off (Input::set_force_touch) and shows the touch-only controls at once, without a step.
    void set_force_touch(bool on);
    // The point of view the next captures (capture_scaled, capture_linear, capture_region, capture_eyes) are taken from instead
    // of the game's camera (fa/render/view_camera.h); nullopt: the game's camera again. game.screenshot's `view`.
    void set_capture_view(const std::optional<ViewCamera>& view);
    void set_text_scale(float scale) override;    // also the renderer's
    void set_ui_scale(float scale) override;      // also the renderer's (text measuring)
    bool default_ui_mirror_rtl() const override;  // the ui.mirrorRtl of factoria.json
    float default_ui_scale() const override;      // the ui.scale of factoria.json
    double render_scale() const override;         // window.renderScale: the held render scale
    std::string set_render_scale(double scale) override;
    std::string set_upscaler(const Json& value, const std::string& where = "window.upscaler")
        override;  // window.upscaler / render.upscaler: also the renderer's
    // window.lowRes / the project's render.lowRes (M80.1): also the renderer's; the render scale and the stage follow (apply_render_scale).
    std::string set_low_res(const Json& value, const std::string& where = "window.lowRes") override;
    // window.screen / the project's render.screen (M80.3): also the renderer's (apply_render_scale).
    std::string set_screen(const Json& value, const std::string& where = "window.screen") override;
    // render.latency (M78, docs/LATENCY.md): the low-latency setting {mode, boost}. A change is applied to the renderer at once; an error is
    // returned and nothing changes. Without a renderer (graphics=false, headless) the value is only remembered.
    std::string set_latency(const Json& value, const std::string& where = "render.latency");
    const render::LatencySettings& latency() const;
    // The setting, the driver that runs it and why not the one asked for, as render.latency returns it (Renderer::latency_status).
    Json latency_status();
    // The measured input-to-present time of the last frames and the vendor's own report ({} without a renderer).
    Json latency_report();
    // render.frame_generation (M78, docs/FRAME_GENERATION.md): the frame generation setting {mode, minBaseFps}. A change is applied to the renderer
    // at once (a provider needs it from the start of the run: the swapchain is made then); an error is returned and nothing changes. Without a
    // renderer (graphics=false, headless) the value is only remembered.
    std::string set_frame_generation(const Json& value, const std::string& where = "render.frame_generation");
    const render::FrameGenSettings& frame_generation() const;
    // The setting, the provider that runs it, the state of the controller and why not the one asked for, as render.frame_generation returns it
    // (Renderer::frame_generation_status).
    Json frame_generation_status();
    // The base and presented frame rates and the generated frames of the last frames ({} without a renderer).
    Json frame_generation_report();
    // render.ray_tracing (M79, docs/RAY_TRACING.md): the ray tracing setting {enabled, shadows, ao, reflections, translucency, gi, raysPerPixel,
    // maxInstances}. An error is returned and nothing changes. The setting is only stored: no effect reads it yet.
    std::string set_ray_tracing(const Json& value, const std::string& where = "render.ray_tracing");
    const render::RayTracingSettings& ray_tracing() const;
    // The setting, whether this device could trace (renderer.supports("raytracing") and its reason) and whether anything is traced
    // ("active": always false in this version), as render.ray_tracing returns it.
    Json ray_tracing_status();
    // render.path_tracer (M79-P5a, docs/design/ARCHITECTURE_RT_PATHTRACER.md): the path-traced reference picture {enabled, maxBounces, samplesPerFrame,
    // maxSamples, fireflyClamp, lights, seed}. An error is returned and nothing changes.
    std::string set_path_tracer(const Json& value, const std::string& where = "render.path_tracer");
    const render::PathTracerSettings& path_tracer() const;
    // The setting, whether this device could trace, and what the last drawn frame did (the samples accumulated, why the accumulation restarted),
    // as render.path_tracer returns it.
    Json path_tracer_status();
    // window.dynamicResolution / render.dynamic_resolution (M76-P6c): the settings (ScriptHost's) and the controller that follows them. A change
    // starts the controller again at the largest scale when the range moved; an error is returned and nothing changes.
    std::string set_dynamic_resolution(const Json& value,
                                       const std::string& where = "window.dynamicResolution") override;
    render::DynamicResolutionState dynamic_resolution_state() const override;
    // Test hook: while set, every frame of the engine (a step, headless or not) feeds the dynamic resolution controller this frame time in ms
    // instead of a measurement (the state's source is "injected"). std::nullopt goes back to measuring. Nothing else reads it.
    void set_dynamic_resolution_frame_ms(std::optional<double> ms);
    // Test hook: while set, the tick measures as a windowed run on a GPU with timer queries does (source "gpu", and
    // the frame time of the interval after kGpuMissFrames frames without an answer): after each frame the renderer
    // drew, the timer answers `ms`; a negative `ms` is a timer that never answers. std::nullopt goes back to the real
    // timer.
    void set_dynamic_resolution_gpu_ms(std::optional<double> ms);
    // Test hook: while set, the engine takes this as what the platform says the display's refresh rate is (refreshSource "platform"),
    // also without a window, in place of app_display_refresh_hz(); it is read at the next poll (the first, then every 2 s of
    // frames; the first one comes at the first frame). std::nullopt asks the platform again. Nothing else reads it.
    void set_display_refresh_hz(std::optional<double> hz);
    // game.graphics / graphics.preset / graphics.detect (M76, engine_graphics.cpp). graphics_preset({}) reads the preset,
    // graphics_preset({"name": "high"}) applies it; an error is put in *error and nothing changes.
    Json graphics_preset(const Json& args, std::string* error) override;
    Json graphics_detect(std::string* error) override;
    render::UpscalerMode effective_upscaler_mode()
        const override;  // the renderer's: what draws, pixel art is stretch; with no renderer, what a GPU would draw
    render::UpscalerCaps upscaler_caps() const override;  // no renderer: pixelArt from the project's scale mode
    void device_overridden(
        const Json& device) override;   // game.setDevice: a MusicPlayer in "auto" follows the pretended device
    Json device_info() const override;  // a game window reports the real device; headless runs the fixed values
    Json render_stats_now() override;
    std::string load_scene_now(std::string_view scenePath) override;
    std::string load_scene_now_with_props(std::string_view scenePath, const Json& props) override;
    std::string load_scene_json_now_with_props(const Json& scene, std::string_view sourceName,
                                               const Json& props) override;
    std::string load_scene_json_now(const Json& scene, std::string_view sourceName) override;

    ScriptSystem& scripts();

    // The real-time connections by name (fa/platform/net/hub.h): whoever opens one adds it, so that net.stats shows it
    // and net.simulate reaches it. Emptied by shutdown().
    net::NetHub& net_hub();

    // How a design-pixel point becomes a window (framebuffer) pixel, for the rectangle a TextField hands to a plugin's text
    // input handler (fa_plugin.h, FaTextInput) and for the IME caret rectangle (fa/platform/ime.h). A game window sets it
    // (the letterbox mapping of the renderer); without it, design pixels.
    void set_design_to_window(std::function<Vec2(Vec2)> mapper);

    // The box, in the entity's space, of what its GeometryCache shows at its time (the editor picks and outlines with
    // it). False when it has none or shows nothing.
    bool geometry_cache_box(Entity e, Vec3& lo, Vec3& hi);

    // Profiler (switch it with Profiler::get().set_enabled; fa/core/profiler.h, docs/PERFORMANCE.md). Measurement only:
    // nothing it records reaches the simulation, game.state or replays.
    ProfMemory profile_memory();  // memory now: process, JS heap, textures, decoded audio, entities
    // Appends the GPU milliseconds that came back since the last call; `supported` / `reason` say whether this backend times
    // the GPU and, when not, why. Results arrive a few frames late.
    void profile_gpu(std::vector<double>& msOut, bool* supported, std::string* reason);
    // The driver that measures the input-to-present time (ProfFrame::latencyMs: "none", "pacing", "reflex", "antilag2", "xell") and why no
    // frame carries one while the driver is none (the setting is off, a headless run, ...). The times come with the profiler's frames.
    void profile_latency(std::string* driver, std::string* reason);
    // The frame generation readout of the profile (ProfileSummary::set_frame_generation): the renderer's report, or a "off" block that says why
    // nothing was generated (the setting is off, a headless run, no provider).
    Json profile_frame_generation();
    // What one frame has with a headset on, in ms (its display's period: xr.info timing); 0 without one or before the
    // first frame it showed. The editor's Performance panel draws its frame graph's budget line there.
    double profile_headset_budget_ms() const;

    // Loading trace (EngineConfig::traceLoads, fa/core/load_trace.h). begin_load_trace starts a new one (a play session of the
    // editor starts here; a trace already running is ended first, its order handed to loadOrderSink); loading_report is the
    // `loading` section of play.report (time to the first frame, each scene's load time, the slowest assets, the reads),
    // null when no trace runs; end_load_trace hands the order to EngineConfig::loadOrderSink and stops. Measurement only:
    // nothing reaches the simulation.
    // The dialogue lines and choices shown since the last call that cleared: {"<project path>": [sorted unique ids]} (a play session
    // records it as `dialogueSeen`, what `dialogue.cover` reads). With `clear` the record starts again.
    Json dialogue_seen(bool clear = false);

    void begin_load_trace();
    Json loading_report() const;
    void end_load_trace();

    // Start-up (docs/PERFORMANCE.md, "Startup"). The timeline records InitBegin/InitEnd (Engine::init), WarmEnd and
    // FirstGameFrame (the first frame run); a window host adds WindowReady and FirstPresent. Measurement only.
    StartupTimeline& startup_timeline();
    // A windowed player calls this once per frame after init, with the swapchain it presents to, until it returns 0: it
    // makes the next few GPU pipelines the first scene draws with (Renderer::warm_step) and records WarmEnd when done.
    // Returns how many steps are left; 0 at once without a renderer or without a window. Never changes what is drawn.
    int warm_step(const GfxSwapchain& swapchain);
    // {firstPresentMs, firstGameFrameMs, ... (StartupTimeline::to_json), gpu: Renderer::startup_report() or null}. gpu
    // also has requestedBackend (the backend asked for, when another one draws) and backendFallback (why the asked one
    // could not start: its first error) after an in-process fallback.
    Json startup_report() const;
    // This engine's reader token (fa/core/load_trace.h): a host that drives the engine through calls outside its entry
    // points (play.auto's bot hook) opens a LoadTrace::ReadingFor with it, so those reads are the game's too.
    LoadTrace::Owner load_trace_owner() const;

    // The names of the commands an exported game's player has: the engine's built-in commands, as registered by init, before
    // the project's plugins and before the command extensions of the process (fa/runtime/command_extension.h: tools/authoring's
    // commands in the factoria CLI, the editor and the MCP server). Sorted; empty before init. A command that is in
    // commands() and not here is a developer-tool command, or one that a plugin, a JS tool or the project added.
    std::vector<std::string> runtime_command_names() const;

    struct Impl;
    // A table file (*.table.json) was written by something other than hot reload (a command that edits tables, an import): the next
    // data.get / data.query / data.list looks at every table file again instead of waiting for the next frame or 200 ms.
    void invalidate_data_tables();
    Impl& runtime_impl() { return *impl_; }  // internal (runners, commands)

private:
    // hold_render_scale (player false) and set_render_scale (player true): validate, set the held scale and the player flag, and apply once;
    // nothing happens when both are as they were.
    bool hold(double scale, bool player, std::string* error);
    bool capture_picture(double scale, Image* display, ImageF* linear, std::string* error, Image* left = nullptr,
                         Image* right = nullptr);
    std::unique_ptr<Impl> impl_;
};

// Builds the AppDesc that runs `config`'s project in a window: title/size/fullscreen/vsync come from factoria.json,
// the callbacks own a heap Engine (init on AppDesc.init with app_gfx_environment(), frame, resize/focus events,
// shutdown on cleanup). Also used by the mobile player: fa::to_sapp_desc(make_app_desc(cfg)). `config.projectDir`
// may be "" when the platform layer already configured the VFS root (iOS/Android bundles).
AppDesc make_app_desc(const EngineConfig& config);

// Opens a window and runs the project until closed (= run_app(make_app_desc(config))). Returns process exit code.
int run_windowed(const EngineConfig& config);

// Runs headless for `frames` frames, optionally injecting input from a replay
// JSON and capturing screenshots. Returns exit code (non-zero if script errors).
//
// Input replay format (frame numbers are 0-based; an entry is applied BEFORE that frame is simulated, and a
// screenshot listed for frame N is taken AFTER frame N was simulated):
//   { "frames": {
//       "0":  { "press": ["jump"],            // action names (held until released) or key names
//               "release": [],
//               "keys":  { "Space": true },    // raw key down/up
//               "mouse": { "position": [640, 360], "left": true, "right": false, "middle": false } },
//       "30": { "release": ["jump"] } },
//     "timing": [[0.0167, 1], [0.05, 3]] }     // optional: frame N runs with that dt and that many fixed steps
//                                              // (editor play sessions record it); frames past its end step(1)
//       "40": { "clipboard": "ABC123" }   // optional per frame: the text clipboard.read() / Ctrl+V give from that frame on
//     "date": "2026-03-14", "utcOffsetMinutes": 60  // optional: what game.today() returns (editor play sessions
//                                              // record it); --date wins; without it the fixed default date is used
// "press"/"release" accept action names (virtual action override) and key names ("Space", "A", "MouseLeft"...).
//
// Report JSON: {frames, scriptErrors: [string], sceneErrors: [string], logErrors: n, screenshots: [absolute paths],
// statePath?, audioPath?, videoPath?, videoFrames?, videoAudio?, scores? ([{boardId, score, proof, frame, level?, timeMs?, playerId?}]: the
// platform.leaderboards.submit calls with a proof, present when there were any), error?, exitCode,
// perf: {frames, cpuMsAvg, cpuMsMedian, cpuMsP95, cpuMsMax (CPU time per frame), slowestFrames ([{frame, ms}], the 5 slowest, slowest first), cpuClock ("process" or "wall"), peakMemoryMB,
// drawCalls, entities, triangles, lights and textureMB (max over the run), graphics (the GPU in use or "none")}}.
struct HeadlessRunOptions {
    int frames = 60;
    std::string inputReplayPath;        // optional
    std::vector<int> screenshotFrames;  // frame indices to capture
    std::string screenshotPattern = ".factoria/screenshots/frame_{frame}.png";
    std::string
        screenshotSimulate;  // "" / none, greyscale, protanopia, deuteranopia, tritanopia: screenshots (not the video) are converted to what a colour-blind viewer sees
    double renderScale =
        1.0;  // screenshots are design size * this (0.25 .. 4), drawn natively: 1.5 on 1280x720 = 1920x1080
    std::string stateOutPath;  // optional JSON state dump at the end
    std::string audioOutPath;  // optional WAV recording
    // Video of the run: every frame is drawn (at renderScale) and written to a .avi (Motion-JPEG, plus the PCM audio of
    // the run when it is not silent) at the project's fixedHz frames per second. A .mp4 (H.264 + AAC) is made by
    // ffmpeg from that, so it needs `ffmpegPath` (the CLI looks it up); without it a .mp4 request fails before the run.
    std::string videoOutPath;
    std::string ffmpegPath;
    // Called after each frame is written to the video, with the frames written so far and the frames the run was asked
    // for (a run that quits early ends below the total). The CLI prints it as progress lines.
    std::function<void(int written, int total)> videoProgress;
    // A timeline document (*.timeline.json) to play: it starts at frame 0 of the run (timeline.play), so a recording (videoOutPath)
    // shows the trailer or cut-scene as a player sees it. With `framesFromTimeline` the run ends when the timeline does,
    // whatever `frames` says; the entities it names are checked first and a wrong one is an error with
    // "did you mean". The report has "timeline": {path, duration, ended}.
    std::string timeline;
    bool framesFromTimeline = false;
    bool failOnScriptError = true;
    // The script watchdog stopped a callback (ScriptSystem::watchdog_cuts): the run is not valid (its result depends on the
    // machine's speed), so the exit code is 1 and the report has "watchdogCuts" and "replayValid": false. Only a tool that
    // wants the partial result anyway (script.trace) turns this off; the report still lists the cuts.
    bool failOnWatchdogCut = true;
    // Profile the run (fa/core/profiler.h): report["profile"] summarises the frames after `profileWarmup` (the first frames
    // load assets and warm caches): per system and per behaviour class ms, GPU ms or null + reason, memory. Wall-clock
    // numbers, never part of the state or replay. perf.profile uses it.
    bool profile = false;
    int profileWarmup = 0;
};
int run_headless(const EngineConfig& config, const HeadlessRunOptions& options, Json* report = nullptr);

// A file with this name next to an exported player makes it run as a dedicated server (project.export {server: true}).
inline constexpr const char* kServerMarkerFile = "fa_server.txt";

// What run_server runs (docs/EXPORTING.md, "A server of its own").
struct ServerRunOptions {
    Json host;       // net.host's options, laid over the project's "net": {"server"} (an object, or null)
    int frames = 0;  // stop after this many fixed steps (tests); 0: run until `stop` is set or the game quits
    const std::atomic<bool>* stop = nullptr;  // set by another thread or a signal handler: the server ends cleanly
};

// A dedicated server: the engine without window, GPU or audio device, hosting a multiplayer session at the project's
// fixed rate, asleep between steps. The scene is config.scene, else "net": {"server": {"scene"}}, else the mainScene.
// Listens on every address unless told otherwise. Returns the process exit code: 0 after a clean stop, 2 when it could
// not start (the reason is logged).
int run_server(const EngineConfig& config, const ServerRunOptions& options);

}  // namespace fa
