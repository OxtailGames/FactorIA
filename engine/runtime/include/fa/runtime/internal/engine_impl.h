// Private state of fa::Engine, shared by engine.cpp, commands.cpp and runners.cpp, and by the authoring commands of
// tools/authoring (fa_authoring), which are registered into an Engine through fa/runtime/command_extension.h.
//
// FOR ENGINE TOOLS ONLY: a game, a plugin or any code that ships with a game must not include it. It is public to the
// build (not in engine/runtime/src) only so that tools/authoring can reach Engine::Impl, and nothing in it is a stable API:
// it changes with the engine's insides. A game gets its engine through fa/runtime/engine.h.
#pragma once

#include <atomic>
#include <chrono>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <utility>
#include <string>
#include <vector>

#include "fa/render/dynamic_resolution.h"
#include "fa/runtime/internal/background_loader.h"
#include "fa/runtime/internal/rewind.h"
#include "fa/runtime/internal/world_streamer.h"
#include "fa/audio/visemes.h"
#include "fa/core/file_watch.h"
#include "fa/core/i18n.h"
#include "fa/core/jobs.h"
#include "fa/platform/net/hub.h"
#include "fa/runtime/entity_input.h"
#include "fa/runtime/internal/net_hooks.h"
#include "fa/scene/networked.h"
#include "fa/platform/room.h"
#include "fa/platform/websocket.h"
#include "fa/render/text_measure.h"
#include "fa/render/xr_graphics.h"
#include "fa/runtime/character_appearance.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/footprints.h"
#include "fa/runtime/buoyancy.h"
#include "fa/runtime/vehicle.h"
#include "fa/runtime/vehicle_feel.h"
#include "fa/runtime/crowd.h"
#include "fa/runtime/root_motion.h"
#include "fa/runtime/spline_follower.h"
#include "fa/runtime/level_geometry_system.h"
#include "fa/runtime/spline_mesh_system.h"
#include "fa/runtime/gpu_backend_choice.h"
#include "fa/runtime/input_recorder.h"
#include "fa/runtime/score_gate.h"
#include "fa/runtime/tile_rules_runtime.h"
#include "fa/scene/geo_cache_player.h"
#include "fa/runtime/validator_clock.h"
#include "fa/runtime/weather_audio.h"
#include "fa/scene/camera_geometry.h"
#include "fa/scene/dialogue_runner.h"
#include "fa/scene/face.h"
#include "fa/scene/lip_sync.h"
#include "fa/scene/rich_text.h"
#include "fa/scene/serialize.h"
#include "fa/scene/timeline.h"
#include "fa/scene/vfx.h"
#include "fa/services/platform.h"
#include "fa/ui/ui.h"

namespace fa {

struct InputState;

constexpr double kMaxFrameDt = 0.25;  // Engine::frame clamps dt to this (a replayed frame too)

// The game window as scripts see it (`window.*`): fa/platform/app.h plus the frame cap. Engine::window() hands it out only
// for a game that owns a window (not headless, not the editor's game view); window_control.cpp.
class XrPlay;
class XrOwnership;
struct XROrigin;

class AppWindowControl final : public WindowControl {
public:
    std::string mode() const override;
    bool supports_modes() const override;
    bool supports_monitors() const override;
    std::vector<WindowMonitor> monitors() const override;
    void size(int& width, int& height) const override;
    void display_size(int& width, int& height) const override;
    bool vsync() const override;
    int frame_cap() const override { return cap_; }
    std::string set_mode(const std::string& mode) override;
    std::string set_monitor(int index) override;
    std::string set_size(int width, int height) override;
    std::string set_vsync(bool on) override;
    std::string set_frame_cap(int fps) override;

    // Called at the start of every frame of the window: waits until 1 / frame_cap() seconds passed since the previous
    // frame started (nothing when the cap is 0). Only the real-time pacing changes, never the simulation.
    void throttle();

private:
    int cap_ = 0;
    std::chrono::steady_clock::time_point last_{};
};

// The clipboard of an Engine (Engine::clipboard()): the system one for a game that owns a window, an in-memory one for every
// other run, so tests and replays do not depend on what the machine has copied. Can log what reads returned, which is what an
// editor play session records into its replay ("clipboard" per frame) so the run plays back the same.
class EngineClipboard final : public Clipboard {
public:
    void use_system(bool on) { system_ = on; }
    bool supported() const override { return system_ ? system_clipboard().supported() : true; }
    std::string get() override {
        std::string text = system_ ? system_clipboard().get() : memory_.get();
        if (logging_) reads_.push_back(text);
        if (recorder_) recorder_->clipboard_read(text);
        return text;
    }
    void set_recorder(InputRecorder* recorder) { recorder_ = recorder; }
    void set(const std::string& text) override {
        if (system_)
            system_clipboard().set(text);
        else
            memory_.set(text);
    }
    void log_reads(bool on) {
        logging_ = on;
        reads_.clear();
    }
    std::vector<std::string> take_reads() { return std::exchange(reads_, {}); }

private:
    bool system_ = false;
    bool logging_ = false;
    InputRecorder* recorder_ = nullptr;  // the input recorder: a read is part of the replay
    MemoryClipboard memory_;
    std::vector<std::string> reads_;
};

struct Engine::Impl {
    Engine* self = nullptr;
    EngineConfig cfg;
    StartupTimeline startup;  // Engine::startup_timeline()
    bool firstGameFrameMarked = false;
    std::unique_ptr<LoadTrace> loadTrace;  // EngineConfig::traceLoads / Engine::begin_load_trace; null = not tracing
    // This engine's token as a reader (fa/core/load_trace.h): never reused, so a loader thread that finishes after the
    // engine is gone records into no later engine's trace.
    const LoadTrace::Owner traceOwner = LoadTrace::new_owner();
    std::uint64_t logSeqAtInit = 0;  // state() only reports logs emitted by THIS engine
    ProjectSettings project;
    bool initialized = false;
    bool jobsStarted =
        false;  // this engine holds a reference on the job pool (jobs::start in init, jobs::stop in shutdown)
    std::string
        jobThreadsSource;  // where the job thread setting came from: "EngineConfig", "FA_JOB_THREADS", "factoria.json", "default"
    GpuBackendChoice
        gpuChoice;  // the GPU backend this run asked for (EngineConfig, FA_GPU_BACKEND, factoria.json, auto)
    GpuBackend gpuBackendAuto = GpuBackend::Default;  // EngineConfig::gpuBackendAuto (graphics.backend reports it)
    // graphics.backend {"name"} (P9e2): the choice stored for the next start. With memoryStorage it lives here only.
    bool gpuStoreInMemory = false;
    std::string gpuStoredBackend;  // "" = none stored ("auto")
    // Why the run did not draw with the backend it asked for ("" = it did, or asked for none): the first error.
    std::string gpuFallbackReason;
    // The renderer's D3D12 or Vulkan device has the window's swapchain (app_claim_native_window): shutdown gives it
    // back.
    bool windowClaimed = false;
    jobs::Owner jobOwner{
        "engine"};  // this engine's jobs and main-thread tasks (shutdown waits for them; a frame runs its tasks)
    bool windowed = false;  // GPU comes from the platform window (GfxEnvironment passed to init)

    World world;
    Input input;
    Physics physics;
    Audio audio;
    WeatherAudio weatherAudio;  // the beds and the thunder of the scene's Weather (weather_audio.h)
    TimelineHost
        timelineHost;  // what timelines play sounds, music and animations with and call commands with (filled by register_timeline_commands)
    DialogueHost
        dialogueHost;  // what the dialogue runner loads, translates and listens with (filled by register_dialogue_commands)
    std::map<std::string, std::set<std::string>>
        dialogueSeen;  // file -> ids of the lines and choices shown (Engine::dialogue_seen)
    // The hot reload poll tells register_data_commands which *.table.json files changed on disk (project paths); it reads them again
    // and sends the game event "data.reloaded". Filled by register_data_commands.
    std::function<void(const std::vector<std::string>&)> dataFilesChanged;
    // The data commands look at table files through these (unset: fa::fs). A test sets them to count the calls.
    struct DataFileProbe {
        std::function<std::int64_t(const std::string&)> modified_time, file_size;
        std::function<bool(const std::string&)> exists;
        // A table file with no time is an asset of an APK (true: read once, never asked again). Elsewhere a file whose time
        // cannot be read (a failed stat) is looked at again at the next look. Android only by default; a test may set it.
#if defined(__ANDROID__)
        bool noTimeAssets = true;
#else
        bool noTimeAssets = false;
#endif
    } dataProbe;
    // Engine::invalidate_data_tables bumps it: the next data command looks at every table file again.
    std::uint64_t dataGeneration = 0;
    // end_of_frame calls so far (simulated or not): the data commands look at a file once per frame (or per 200 ms)
    std::uint64_t endedFrames = 0;
    // LipSync (update_lip_sync): the *.visemes.json tracks read so far by project path (a path that failed is kept with its error, so
    // the file is read once); cleared when a visemes file changes on disk (poll_hot_reload).
    struct VisemeTrackEntry {
        std::shared_ptr<const VisemeTrack> track;
        std::string error;
    };
    std::map<std::string, VisemeTrackEntry> visemeTracks;
    LipSyncHooks lipSyncHooks;
    // Face (update_face): the *.moods.json documents read so far by project path, kept like the tracks above.
    struct MoodsEntry {
        std::shared_ptr<const MoodsDoc> doc;
        std::string error;
    };
    std::map<std::string, MoodsEntry> moodDocs;
    // GeometryCache: the .fageo files its clock has opened (update_geometry_caches); a changed one is forgotten.
    GeoCacheLibrary geoCaches;
    std::string lastMoodsPath;  // the path asked last, and its entry (nodes of a std::map keep their address):
    const MoodsEntry* lastMoodsEntry =
        nullptr;  // one string compare per step instead of a lookup; moodDocs.clear() resets it
    FaceHooks faceHooks;
    std::vector<int> removalObservers;  // World::on_component_removed ids (LipSync, Face), made in init
    // LipSync mode live (lip_sync_live.cpp): per LipSync entity, the voice of its `source` that is tapped and the analyzer of
    // its samples (made once, so a step allocates nothing). An entry its LipSync did not ask for in a step (gone, inactive, back
    // to mode track) gives its tap back and goes.
    struct LiveLipSync {
        std::string id;     // the entity's id (a reused slot is another LipSync)
        VoiceId voice = 0;  // the voice tapped for it
        std::unique_ptr<VisemeBandAnalyzer> analyzer;
        VisemeBands prev;  // the window of the step before (for VisemeBands::rise)
        bool havePrev = false, warnedFull = false;
        std::uint64_t seen = 0;  // the liveLipSyncStep that last asked
        std::uint64_t mixed =
            0;               // the tap's count of mixed samples at the last read (it stands still while the mixer does)
        int staleSteps = 0;  // steps in a row that count did not move
        std::uint64_t lastBlock = 0;  // samples the count moved by last time: the device's block
    };
    std::map<std::uint64_t, LiveLipSync> liveLipSync;  // by Entity::bits()
    std::uint64_t liveLipSyncStep = 0;
    std::vector<float> liveLipSyncSamples;  // scratch of one window
    VfxHost vfxHost;  // what the effect system plays sounds and calls commands with (filled by register_vfx_commands)
    ScriptSystem scripts;
    TileRulesRuntime
        tileRules;  // Tilemap.rules at run time (M102): dresses the cells around logic edits before physics steps
    UiSystem ui;
    std::function<Vec2(Vec2)> designToWindow;  // Engine::set_design_to_window; empty = design pixels
    PlatformServices
        platform;  // achievements, purchases, ...: the catalog of factoria.json and the backend (platform_backend.h)
    I18n i18n;     // string tables and the current language (factoria.json "localization"); off without the section
    CommandRegistry commands;
    std::vector<std::string>
        runtimeCommandNames;  // Engine::runtime_command_names(): the built-ins, before plugins and extensions
    std::unique_ptr<HeadlessGpu> gpu;
    std::unique_ptr<Renderer> renderer;
    // The recoloured textures of CharacterAppearance layers (made in the renderer; declared after it so they go first).
    RendererTextureHost characterTextures{renderer};
    CharacterAppearanceCache characterAppearance{&characterTextures};
    FootprintCache footprints{
        &characterTextures};  // the marks of Footprints and their built-in pictures (fa/runtime/footprints.h)
    SplineRuntime splines;    // the curves of the Splines in use and the followers seen (fa/runtime/spline_follower.h)
    BuoyancySystem
        buoyancy;  // floats the Buoyancy bodies and owns the WaterCache of water.sample (fa/runtime/buoyancy.h)
    VehicleSystem vehicles;                   // drives the Vehicle entities around physics.step (fa/runtime/vehicle.h)
    VehiclePresentation vehiclePresentation;  // their skid marks, dust, sounds and rumble (vehicle_feel.h)
    CrowdSystem crowds;                       // moves the agents of every Crowd (fa/runtime/crowd.h)
    LevelGeometryCache levelGeometry;         // the live columns of LevelGeometry (fa/runtime/level_geometry_system.h)
    SplineMeshCache splineMeshes;             // the live meshes of SplineMesh (fa/runtime/spline_mesh_system.h)
    CameraSet
        cpuCameras;  // the cameras when there is no renderer: refreshed where Renderer::update would (render()), answers like it
    TextMeasurer
        cpuText;  // text sizes when there is no renderer: the same fonts and shaping (fa/render/text_measure.h); settings kept in step either way
    std::unique_ptr<AppWindowControl> appWindow;  // windowed game only
    EngineClipboard clipboard;
    std::unique_ptr<WebSocketClient>
        websocketClient;  // websocket.connect: the platform's, or the memory one in headless runs and tests
    std::shared_ptr<ValidatorTimeSource>
        validatorTime;       // game.today({ source: "validator" }); live clock runs with platform.validator.url
    InputRecorder recorder;  // the Input observer; records only between start_input_recording and stop_input_recording
    // A board with "proof": "replay" makes the engine record the run's input from its first frame (score_recording), up to
    // kScoreMaxFrames; a longer run stops the recording and score_recording_overflow says so (the proof submit then rejects).
    bool scoreRecording = false;
    bool scoreRecordingOverflow = false;
    std::shared_ptr<ScoreCaptureGate> scoreCapture;  // EngineConfig::captureScores

    // Scene props (scene.load(path, {props}), `factoria run --props`): the running scene's, and the ones the next load takes.
    // A load takes `nextProps` when there are some; else a reload (keepProps) keeps the current ones; else a load gives {}.
    Json sceneProps = Json::object();
    std::optional<Json> nextProps;
    bool pendingKeepProps = false;  // the scene change scheduled for the end of the frame is a reload
    void take_scene_props(bool keepProps);

    double heldScale = 1.0;  // Engine::hold_render_scale: the render scale between captures
    // window.renderScale was set by the player's option (Engine::set_render_scale) and not as a size by hold_render_scale (--render-scale,
    // the recorder): then it is combined with the upscaler's quality (apply_render_scale).
    bool playerScale = false;
    // The ONE place that decides the render scale the renderer draws at and whether its upscale stage runs: from heldScale, the
    // upscaler's quality and the mode that really draws (docs/UPSCALING.md, "The render scale"). Called by every change of those.
    void apply_render_scale();
    // Dynamic resolution (M76-P6c, docs/UPSCALING.md): the controller, what feeds it and what it last reported. The
    // factor it gives is the `dynamicScale` that apply_render_scale multiplies in (1 while off, in the editor and for
    // a scale held as a size).
    render::DynamicResolutionController dynRes;
    std::optional<double> injectedFrameMs;  // Engine::set_dynamic_resolution_frame_ms
    std::optional<double> injectedGpuMs;    // Engine::set_dynamic_resolution_gpu_ms
    std::uint64_t drawCount = 0;            // frames handed to the renderer (draw())
    std::uint64_t tickDrawCount = 0;        // drawCount at the last tick that measured
    const char* dynSource = "none";         // what the last tick measured (DynamicResolutionState::source)
    std::vector<double> gpuFrameScratch;
    // What keeps a measurement that says nothing about the new scale or the scene out of the controller (all counted
    // in frames or in the frames' own dt, never read from a clock): the frames after a change of the scale whose time
    // is the new images' (kDynSettleFrames), the seconds after a scene load while shaders compile and assets arrive
    // (kDynFreezeS), and the frames in a row in which the GPU timer gave no result (after kGpuMissFrames the tick
    // measures the time between frames instead).
    static constexpr int kDynSettleFrames = 3;
    static constexpr double kDynFreezeS = 3.0;
    static constexpr int kGpuMissFrames = 120;
    int dynSettle = 0;
    double dynFreezeS = 0.0;
    int gpuMissFrames = 0;
    std::optional<render::DynamicResolutionSettings>
        appliedProjectDynRes;                                    // the project's render.dynamicResolution last applied
    std::optional<render::ScreenSettings> appliedProjectScreen;  // the project's render.screen last applied
    std::optional<render::LowResSettings> appliedProjectLowRes;  // the project's render.lowRes last applied
    // The low-latency setting (M78, docs/LATENCY.md): the project's render.latency, or what render.latency / Engine::set_latency last
    // set. The renderer holds the same value once it exists; the engine passes the display's refresh rate to it every frame.
    render::LatencySettings latency;
    std::optional<render::LatencySettings> appliedProjectLatency;  // the project's render.latency last applied
    // Engine::profile_latency is asked every frame the profiler is on; the status it reads is built (JSON, every provider's reason) only when
    // the setting, the driver that runs or the 64-frame bucket changed.
    struct LatencyProfileCache {
        bool valid = false;
        render::LatencyMode mode = render::LatencyMode::Off;
        bool boost = false;
        render::LatencyDriver driver = render::LatencyDriver::None;
        std::uint64_t bucket = 0;
        std::string name, reason;  // the status' "driver" and "reason"
    } latencyProfileCache;
    // Engine::profile_frame_generation, while the report is empty and the setting is not off: the status it reads probes every SDK, so it is asked
    // again after a second of the simulation clock (World::time(), which a scene load puts back to 0), not on every frame.
    struct FrameGenProfileCache {
        bool valid = false;
        render::FrameGenMode mode = render::FrameGenMode::Off;
        double atS = 0.0;           // World::time() when the status was read
        std::uint64_t atFrame = 0;  // Impl::frame (rendered frames) when it was read
        std::string state, reason;
    } frameGenProfileCache;
    // The frame generation setting (M78, docs/FRAME_GENERATION.md): the project's render.frameGeneration, or what render.frame_generation /
    // Engine::set_frame_generation last set. The renderer holds the same value once it exists.
    render::FrameGenSettings frameGeneration;
    std::optional<render::FrameGenSettings>
        appliedProjectFrameGen;  // the project's render.frameGeneration last applied
    // The ray tracing setting (M79, docs/RAY_TRACING.md): the project's render.rayTracing, or what render.ray_tracing /
    // Engine::set_ray_tracing last set. Nothing reads it yet but the command's status: the renderer's passes come with the backends.
    render::RayTracingSettings rayTracing;
    std::optional<render::RayTracingSettings> appliedProjectRayTracing;  // the project's render.rayTracing last applied
    render::PathTracerSettings pathTracer;  // render.pathTracer / render.path_tracer (M79-P5a)
    std::optional<render::PathTracerSettings> appliedProjectPathTracer;  // the project's render.pathTracer last applied
    // The refresh rate the engine's own pacing aligns to: the display's while vsync paces a windowed game, else 0 (no pacing).
    double latency_pacing_hz() const;
    float dynamic_factor() const;
    void sync_dynamic_resolution();  // settings -> controller and the renderer's GPU timing, then apply_render_scale
    void dynamic_resolution_tick(double dt);  // one frame of the controller (the start of run_frame)
    // The display refresh rate a targetMs of 0 follows (M76-P6d, docs/UPSCALING.md, "The display's refresh rate"): the
    // platform's (asked again every kRefreshPollS seconds of frames, so a move to another monitor is seen), else the
    // estimate from the time between presented frames while vsync paces them, else kDynamicDefaultRefreshHz. Only a
    // windowed game outside the editor tracks it; it changes the frame time the controller holds and nothing of the
    // simulation.
    static constexpr double kRefreshPollS = 2.0;
    static constexpr int kRefreshRetryPolls =
        15;                                   // a given-up estimate starts over after this many polls (30 s of frames)
    std::optional<double> injectedRefreshHz;  // Engine::set_display_refresh_hz
    int refreshGaveUpPolls = 0;
    double refreshHz = 0.0;  // 0: the default
    const char* refreshSource = "default";
    render::RefreshRateEstimator refreshEstimator;
    double refreshPollS = 0.0;
    bool refreshPolled = false;  // the platform was asked once
    bool refreshPaced = false;   // the last frame was paced by the display (vsync on, no frame cap, continuous)
    int refreshDisplayW = 0,
        refreshDisplayH = 0;                // the display the estimate measures (a move to another one starts it again)
    void track_display_refresh(double dt);  // once per frame, before dynamic_resolution_tick
    bool renderStale = false;               // OnDemand: simulated since the last draw
    bool keepPicture = false;               // Engine::keep_picture
    bool skipDraw = false;                  // this paused frame keeps the picture (render())
    double lastRenderDt = 0.0;
    std::uint64_t renderedFrame = 0;  // frame index at the last draw
    std::uint64_t frame = 0;
    std::uint64_t sceneSerial = 0;       // counts scene loads: a snapshot of another scene cannot be restored
    std::unique_ptr<PlayRewind> rewind;  // play.snapshot, play.restore and the ring of runtime.rewind
    XrOwnership* xrOwnership = nullptr;  // who may take a networked thing in the hand (Engine::set_xr_ownership)
    // The headset (xr_play.h): null unless the game asked for one, so a flat game has none of it. A device, not state:
    // what the simulation knows of it is Input::xr_tracking, which snapshots and replays keep.
    std::unique_ptr<XrPlay> xrPlay;
    // Which piece of the room each entity's hidden mesh was made from (src/xr_room_entities.h): no snapshot holds them.
    std::map<std::uint32_t, real_room::PiecePtr> roomMeshes;
    bool xrStartPending = false;    // factoria.json "xr": {"start"}: tried at the first frame, with the scene there
    bool xrOffPending = false;      // xr_start ended a session: the next frame tells the game, whatever came after
    std::string xrRequiredFailure;  // "xr": {"start": "required"} found no headset: what the player is told
    bool xrReturnButton = false;    // the next session waits for the page's button: the player left the last one
    // Set while a replay feeds the input: whether the recording has "xr" entries (Engine::set_replay_headset).
    std::optional<bool> xrReplay;
    // The headset's images (fa/render/xr_graphics.h): the binding of the renderer that started, null where no runtime
    // takes its images (Metal, OpenGL ES, a game without a window), and the session then has no pictures.
    std::shared_ptr<render::XrGraphics> xrGraphics;
    std::shared_ptr<xr::PreparedRuntime> xrPrepared;  // opened before the device was made, for the first session
    std::optional<render::XrApi> xrImagesApi;         // the API the renderer can give a headset images through
    std::optional<render::XrApi> xr_images_for(GpuBackend backend) const;
    xr::SessionOptions xr_session_options() const;
    // Before the renderer of `backend` makes its device: asks the runtime which GPU the headset is on (`desc`).
    void xr_prepare(GpuBackend backend, RendererDesc& desc);
    void xr_release_images();  // before the renderer goes
    void xr_after_runtime();   // after a frame's calls of the runtime: the GL state, the window's vsync and waits
    // A real session (xr.start and the project setting); Ok with a simulated headset on. `waitForClick`: a browser's
    // session waits for the page's button even inside a gesture.
    Result<void> xr_start(bool waitForClick = false);
    std::string xr_button_text() const;  // of a browser page's button (export.web.xr), in the game's language
    void xr_frame_begin(double dt, int fixedSteps);  // before the frame's steps: the pose and state into the input
    void xr_update_hold();                           // factoria.json "xr": {"pauseUnfocused"}
    void xr_leave_page();         // the game ends: a browser's session ends first, so the window's frames run again
    void xr_drop();               // the headset is off at once, and nothing is told to the game
    bool flatPicture = false;     // an .exr: the head camera's own view, not the eyes
    bool warnedFlatHead = false;  // the headset is on and the head camera is orthographic: said once
    std::optional<ViewCamera> captureView;  // Engine::set_capture_view: where the next captures look from
    void sync_stereo();                     // before a picture: the two eyes of the headset, or one view
    // Why XROrigin.uiDistance's panel is not a layer of the runtime's own ("" = it can be).
    std::string ui_layer_block(const XROrigin& origin) const;
    int xr_foveation_level() const;  // factoria.json xr.foveation as 0 (off) to 3 (high), now
    bool xrGpuTimed = false;         // the headset turned the renderer's GPU timing on
    double xrTargetMs = 0.0;         // the dynamic resolution's GPU target while a headset sets it; 0: the window's
    bool resimulating = false;       // steps already run are played again: nothing towards the outside happens twice
    std::uint64_t fixedStep = 0;     // fixed simulation steps run so far (several per frame when the frame was slow)
    bool paused = false;
    bool wasUserPaused =
        false;  // scripts.user_time_scale() was 0 at the start of the last frame (pad rumble stops on the edge)
    void advance_pad_rumble(double dt);
    bool cut_pad_rumble_on_pause();  // true on the edge of the game pausing itself (and then stops every pad)
    bool quit = false;
    bool appEnded = false;  // end_app() ran
    bool inFrame = false;   // between the start and the end of run_frame (commands defer risky work)
    double accumulator = 0.0;
    double interpAlpha =
        1.0;  // render interpolation: how far past the latest fixed step this frame is, 0..1 (1 = real pose)
    double fixedDt = 1.0 / 60.0;
    std::string pendingScene;
    bool hasPendingScene = false;
    std::uint64_t pendingTraceTag = 0;  // the pending scene change is an async scene load's (its load-trace tag)
    int pendingLoadId = 0;              // ... and that load's id (0: not an async load's switch)
    BackgroundLoader::Origin pendingLoadOrigin = BackgroundLoader::Origin::Tool;
    // Set by a host (Engine::set_scene_change_guard).
    std::function<bool(const std::string&)> sceneChangeAllow;
    std::function<void()> sceneChangeDone;

    // Background loading (scene.preload, assets.preload, scene.load {async: true}; background_loader.h). Made after the job
    // pool started (whether its IO thread runs depends on the pool), stopped before the engine waits for its jobs.
    std::unique_ptr<BackgroundLoader> loader;
    std::unique_ptr<WorldStreamer>
        streamer;  // made with the loader, destroyed before it (docs/BIG_WORLDS_STREAMING.md, "Streaming")
    std::optional<int> replayLoadUnits;  // a replay entry's "loadUnits": the units of the coming frame
    bool replaying = false;              // a windowed replay runs: frames without "loadUnits" take the fixed budget
    // Starts a background load (scene.preload, assets.preload, an async scene.load) for a script or a command. An async
    // scene load replaces a scene change asked for before it in this frame.
    Result<int> start_background_load(BackgroundLoader::Kind kind, const std::vector<std::string>& paths,
                                      std::optional<Json> props, BackgroundLoader::Origin origin);
    // Work that arrives from jobs is taken by count, waiting for it: a replay, a headless run and the editor, unless timed
    // loads were asked for. A game window takes what is done.
    bool exact_loading() const { return replaying || !((windowed && !cfg.editorMode) || cfg.timedLoads); }
    // What is seen must not depend on when a job ends (the editor's window shows what arrives, as a game's does).
    bool exact_views() const { return replaying || (!windowed && !cfg.timedLoads); }
    BackgroundLoader::Budget load_budget();
    void tick_background_loads();
    void cancel_background_scene_loads();  // a scene change was asked for: the async scene loads before it stop
    // load.cancel / a handle's cancel(): stops a running load, drops a finished one's files, and stops the switch of an
    // async scene load whose files were ready this frame (it would happen at the end of the frame). False: unknown id.
    bool cancel_background_load(int id);
    // The JavaScript context that started them is gone: its loads stop (an async scene load's pending switch too), and
    // no update of theirs is delivered to the next context.
    void cancel_script_background_loads();
    void drop_pending_async_switch();  // forgets the pending scene change of an async load (records it as cancelled)
    // Called first thing in Engine::shutdown, before it waits for this engine's jobs: a command that started a long job (the lightmap
    // bake of tools/authoring) adds one that asks the job to stop, so quitting does not wait for it. Run on the engine's thread, in order.
    std::vector<std::function<void()>> shutdownHooks;
    net::NetHub netHub;  // the real-time connections by name (Engine::net_hub, net.stats, net.simulate)
    std::string currentScene;
    bool sceneFromJson = false;  // the world was last loaded from JSON: currentScene may not be what it holds
    NetRoster netRoster;         // of the scene as it was loaded
    std::unique_ptr<net::SessionHooks> netSession;  // net::Replication, once somebody asked for it
    std::unique_ptr<net::ReceiveHook> netLobby;     // net::LobbyClient, likewise
    std::shared_ptr<net::NetPlaySession> testPlay;  // net.testSession of the running test; closed with it
    std::atomic<bool> playWorld{false};  // Engine::play_world(): the editor's Play session runs in this world
    // The current scene is the project's mainScene, loaded at start because no start scene was given (no EngineConfig::scene),
    // and no scene was loaded since. scene.import_ascii refuses `save` without `path` then: see tools/authoring/src/level_commands.cpp.
    bool implicitStartScene = false;
    // tilemap.generate_start jobs (wfc_commands.cpp): the generations the script API advances a little every frame, by id. The
    // pointers are really std::shared_ptr<GenRun>; the type stays private to wfc_commands.cpp. Dropped when the scene changes.
    std::map<int, std::shared_ptr<void>> wfcJobs;
    int nextWfcJob = 1;
    // level.assemble_start jobs (assemble_commands.cpp), by id: really std::shared_ptr<AssembleJob>. A map of its own (the wfc helpers cast
    // every value of wfcJobs to GenRun), dropped when the scene changes.
    std::map<int, std::shared_ptr<void>> assembleJobs;
    int nextAssembleJob = 1;
    std::vector<std::string> sceneIssues;  // every LoadMessage of the last scene load (errors + warnings)
    std::size_t sceneErrorCount = 0;
    std::vector<std::string> startupProblems;
    RichTextStyle
        richStyle;  // the project's "text" section: markup colours, icons, bold faces (empty when absent or broken)
    bool pluginsHeldBackForTrust = false;    // a plugin of this platform was not opened: the project was not trusted
    std::optional<StartupQuit> startupQuit;  // a plugin ended the game before it started (Engine::startup_quit)
    int pluginSteamDeck = -1;  // what a plugin said about the Steam Deck (plugin API 4): -1 nothing, 0 no, 1 yes

    // Hot reload
    std::map<std::string, std::int64_t> watched;
    bool watchSeeded = false;
    double watchTimer = 0.0;
    std::unique_ptr<FileWatcher> watcher;  // EngineConfig::fileWatcher; null: poll_hot_reload looks itself
    std::uint64_t filesRevision = 0;       // Engine::files_revision
    std::int64_t projectMtime = -1;        // factoria.json mtime when I.project was last read

    // Lifecycle helpers
    void run_frame(double dt, int fixedSteps);
    void frame_begin(double dt, bool profiled, int fixedSteps);  // profiled: not a frame nested in another one
    void simulate_step();                                        // one fixed step
    EntityInputs entity_inputs();                                // what the C++ components of each entity read
    void frame_end(double dt, int fixedSteps, bool profiled);
    void match_step();  // one step of a match on every machine (net_match.h)
    // ---- a match on every machine (match_view.cpp, docs/design/NETWORK_MATCH.md "One screen for every machine")
    bool matchRunning = false;       // one is on: what this machine draws with does not decide what exists in it
    bool warnedOutsideStep = false;  // the warning about a local handler changing the world, once a match
    // What sync_test looks at before it loads scenes of its own: the world as its file holds it (at the last load or save).
    std::uint64_t savedRevision = 0;
    std::size_t savedEntities = 0;
    void mark_world_saved() {
        savedRevision = world.revision();
        savedEntities = world.entity_count();
    }
    // While a step of it runs, and what reads the game for it: one screen (the project's size, no safe area, text size 1,
    // the default language) and no camera of the renderer, whose pictures are this machine's. Nests.
    void enter_match_view();
    void leave_match_view();
    struct MatchView {
        explicit MatchView(Impl& impl) : I(impl) { I.enter_match_view(); }
        ~MatchView() { I.leave_match_view(); }
        MatchView(const MatchView&) = delete;
        MatchView& operator=(const MatchView&) = delete;
        Impl& I;
    };
    int matchViewDepth = 0;
    std::unique_ptr<TextMeasurer> matchText;  // the view's text sizes; made anew by each match
    struct LocalScreen {                      // what the view puts back
        EdgeInsets safe;
        float textScale = 1.0f, uiScale = 1.0f;
        std::string language;                                      // "" = the view did not change it
        bool textSet = false, uiSet = false, languageSet = false;  // a step chose a new one: it stays
    } localScreen;
    // The pointer of this machine's input, moved from the screen it draws to the one the steps see. `grabs`: what each
    // pointer that is held down began on (0 the mouse, 1 + id a finger), kept between calls.
    void to_match_space(InputState& state, std::map<int, Entity>& grabs);
    // The limits of the Crowds: the graphics preset's. In a match a Crowd holds as many agents on every machine, and the
    // preset only draws fewer.
    CrowdLimits crowd_limits() const;
    void frame_game(double dt);  // the part of frame_end that changes the game
    void frame_present(double dt, int fixedSteps, bool profiled);
    // ---- floating origin (engine_origin.cpp, docs/BIG_WORLDS_STREAMING.md "Floating origin")
    // Moves the origin by `offset` (a whole multiple of the project's step per axis): World::rebase (Transforms, particles, queued
    // effects, origin observers = the renderer), then the physics, the audio and the navigation, then one `originShifted` game event.
    // All in one call on the main thread, between fixed steps, so no frame sees the subsystems disagree.
    void rebase_origin(Vec3 offset);
    // After a fixed step: when floatingOrigin is enabled and the anchor is farther than `threshold` from the local origin on any axis,
    // rebase by the anchor's position rounded to `step`. One branch when it is off.
    void auto_rebase_origin();
    // The local world position of the project's anchor ("camera": the first rendering camera; "entity:<id>"). False when there is none.
    bool origin_anchor_position(Vec3& out);
    // The cells the world streaming has, for the probe volumes of a streamed world; null when nothing streams them (an
    // editor that is not playing, a player without the feature).
    const WorldCellSet* probe_cells() {
        if (!player_features().has(Feature::Terrain) || !streamer || (cfg.editorMode && !playWorld)) return nullptr;
        return streamer->cell_set();
    }
    void render(double dt);  // per-frame: draws in Always mode, only simulates visuals in OnDemand
    void draw(double dt,
              bool settled = false);  // draws the world now; settled = settle_visuals() already ran since the last step
    void settle_visuals(
        bool stepped =
            false);  // stepped: the editor's paused view is being stepped, its texts settle too. dt = 0 step of the sprite animators and particles: what scripts and loads changed since the last step (no renderer needed)
    void finish_scene_load(const LoadReport& report, const std::string& label, std::string* error);
    bool load_scene_json_impl(const Json& scene, std::string_view sourceName, std::string* error);
    void end_of_frame(double dt, bool simulated = true);  // simulated false: a paused redraw keeps the input edges
    // `traceTag`: the switch of an async scene load (its load-trace entry); `hotReload`: the file watcher reloads the scene
    // (async scene loads asked for keep going). Any other load cancels the async scene loads asked for before it.
    bool load_scene_impl(const std::string& path, std::string* error, bool keepProps = false,
                         std::uint64_t traceTag = 0, bool hotReload = false);
    void refresh_from_disk();  // factoria.json (input actions, ...) and script modules that changed on disk
    void apply_project_settings();
    std::optional<UiTooltipSettings> appliedProjectTooltip;  // the project's tooltip delay and look last applied
    std::optional<bool> appliedProjectMirrorRtl;             // the project's ui.mirrorRtl last applied
    std::optional<render::UpscalerSettings> appliedProjectUpscaler;  // the project's render.upscaler last applied (M76)
    // The graphics preset (M76-P6a, engine_graphics.cpp): the quality layer the renderer applies. Custom = none.
    render::GraphicsPreset graphicsPreset = render::GraphicsPreset::Custom;
    render::QualityLimits
        graphicsLimits;  // the limits of graphicsPreset after the GPU's caps (the defaults = no limit)
    // The upscaler the game had before the first preset (Custom puts it back); empty while the preset is Custom.
    std::optional<render::UpscalerSettings> upscalerBeforePreset;
    std::optional<render::GraphicsPreset> appliedProjectPreset;  // the project's render.graphicsPreset last applied
    bool applyingPreset = false;  // a preset is writing the upscaler (not a manual change)
    // Resolves graphicsPreset on this GPU and hands the limits to the renderer (called when the renderer is created, after the project's
    // preset was read).
    void apply_graphics_quality();
    float appliedProjectUiScale = -1.0f;  // the project's ui.scale last applied; -1 before the first time
    // Localization (localization.cpp). setup: configure, read locales/*.json, choose the start language. apply: rewrite the
    // text of every component with a `key`. switch_language: i18n.set_language + apply + the "i18n.change" game event.
    void setup_localization();
    void reload_localization();  // read locales/*.json again (hot reload) and rewrite the texts
    void apply_localization();
    Result<std::string> switch_language(std::string_view requested);  // the language now in use, or why not
    void
    apply_fallback_fonts();  // the renderer's fallback fonts for the language in use (localization.fallbackFonts / languageFonts)
    CameraTarget camera_target() const;  // what the cameras are drawn into: the design size (a run without a window)
    Vec2 design_size() const;  // the renderer's target size (UI anchors are fractions of it); without one the project's
    VisualMeasure
    measure() const;  // text sizes from the renderer, else from the CPU measurer (same fonts, same numbers)
    void poll_hot_reload();
    void start_file_watcher();     // after the first poll_hot_reload, whose snapshot it goes on from
    void apply_watched_changes();  // what the watcher found since the last call
    // Reloads what changed: `changed` sorted, `removedTables` the *.table.json files that went away.
    void apply_hot_reload(const std::vector<std::string>& changed, std::vector<std::string> removedTables);
    // The caches that hold the asset at `path` read it again: visemes, moods, the mesh surfaces rays are cast against,
    // songs, the renderer's textures, models, materials, shaders and fonts, and the audio's clips. False when `path` is
    // none of those (a script, a scene, a table...). The file watcher and the live link call it.
    bool reload_asset_file(const std::string& path);
    void apply_scene_change();

    // Input injection by name: action ("jump"), key ("Space") or mouse button ("MouseLeft").
    // Returns false (and a message) for an unknown name.
    bool inject_named(const std::string& name, bool down, std::string* error);
};

// The "gamepad" / "touch" members of an input replay frame (--input) and of game.input: one object or an array of them.
//   gamepad: {"index": 0, "connected": true, "buttons": {"A": true}, "axes": {"LeftX": -1}}
//   touch:   {"id": 1, "position": [x, y], "down": true}  (down on a new id begins, on a known id moves; false lifts)
// Valid parts are applied; every problem (wrong type, unknown field/button/axis with "did you mean") is appended to
// `problems` without a prefix naming the caller.
void apply_gamepad_json(Input& input, const Json& value, std::vector<std::string>& problems);
void apply_touch_json(Input& input, const Json& value, std::vector<std::string>& problems);

UiPageAimFn make_ui_page_aim(
    Engine::Impl&
        impl);  // surface_pointer.cpp: where to click a widget that only a render target shows (game.click {id})
// `determinate` (game.click): a displaced mesh is waited for even in a game being played.
UiSurfaceFn make_ui_surface_pointer(
    Engine::Impl& impl,
    bool determinate = false);  // surface_pointer.cpp: the pointer through a render target shown on a mesh
void register_builtin_commands(Engine& engine, Engine::Impl& impl);
void register_scene_diff_commands(Engine& engine, Engine::Impl& impl);  // scene_diff_commands.cpp: scene.diff
void register_level_commands(Engine& engine, Engine::Impl& impl);  // level_commands.cpp: scene.place_ascii, tilemap.*
void register_terrain_commands(
    Engine& engine,
    Engine::Impl&
        impl);  // terrain_commands.cpp: tilemap.paint_terrain, tilemap.retile, tilemap.terrains, tilemap.set_terrains
void register_spline_commands(Engine& engine,
                              Engine::Impl& impl);  // spline_commands.cpp: spline.info, spline.sample, spline.nearest
void register_tilemap_edit_commands(
    Engine& engine,
    Engine::Impl& impl);  // tilemap_edit_commands.cpp: tilemap.set_tiles, tilemap.fill, tilemap.stamp, tilemap.copy
void register_world_commands(
    Engine& engine,
    Engine::Impl&
        impl);  // world_commands.cpp: world.origin, world.rebase, world.cells, world.stream_status (M75 stubs)
void register_tilemap_rules_commands(
    Engine& engine,
    Engine::Impl& impl);  // tilemap_rules_commands.cpp: tilemap.apply_rules, tilemap.check_rules
void register_wfc_commands(Engine& engine, Engine::Impl& impl);      // wfc_commands.cpp: tilemap.generate
void register_rewrite_commands(Engine& engine, Engine::Impl& impl);  // rewrite_commands.cpp: tilemap.rewrite (M103.2b)
void register_sight_commands(Engine& engine,
                             Engine::Impl& impl);  // sight_commands.cpp: tilemap.fov, tilemap.line_of_sight (M103.4)
void register_progression_commands(
    Engine& engine,
    Engine::Impl& impl);  // progression_commands.cpp: level.generate_progression (M103.3b)
void register_assemble_commands(Engine& engine, Engine::Impl& impl);  // assemble_commands.cpp: level.assemble (M103.5b)
void register_play_session_commands(Engine& engine,
                                    Engine::Impl& impl);  // play_sessions.cpp: play.sessions, play.report
void register_background_load_commands(
    Engine& engine,
    Engine::Impl& impl);  // background_load_commands.cpp: scene.preload, assets.preload, load.status, load.cancel
void register_i18n_commands(Engine& engine, Engine::Impl& impl);      // localization.cpp: i18n.state, i18n.set_language
void register_ui_check_commands(Engine& engine, Engine::Impl& impl);  // ui_check.cpp: ui.check_layout
void register_gpu_backend_commands(Engine& engine, Engine::Impl& impl);  // gpu_backend_commands.cpp: graphics.backend
void register_shot_commands(Engine& engine,
                            Engine::Impl& impl);  // shot_commands.cpp: game.screenshot, render.inspect, render.pick
void register_compute_commands(
    Engine& engine,
    Engine::Impl& impl);  // compute_commands.cpp: compute.create_buffer, .write_buffer, .dispatch
void register_music_commands(Engine& engine, Engine::Impl& impl);  // music_commands.cpp: audio.music_state, audio.music
// lip_sync_live.cpp: sets lipSyncHooks.live (LipSync mode live hears the voice of its source through a tap of the mixer), and,
// after each update_lip_sync, gives back the taps no LipSync asked for in that step.
void install_lip_sync_live(Engine::Impl& impl);
void sweep_lip_sync_live(Engine::Impl& impl);
void register_postprocess_commands(
    Engine& engine,
    Engine::Impl& impl);  // postprocess_commands.cpp: postprocess.get, postprocess.set, postprocess.presets
void register_rewind_commands(Engine& engine, Engine::Impl& I);
void register_vfx_commands(Engine& engine,
                           Engine::Impl& impl);  // vfx_commands.cpp: vfx.play, vfx.stop, vfx.list; fills vfxHost
void register_timeline_commands(
    Engine& engine,
    Engine::Impl& impl);  // timeline_commands.cpp: timeline.play, .stop, .seek, .state; fills timelineHost
void register_voxel_volume_commands(
    Engine& engine,
    Engine::Impl& impl);  // voxel_volume_commands.cpp: voxel.get_at, .set_at, .dig, .fill_sphere, .raycast
void register_timeofday_commands(Engine& engine,
                                 Engine::Impl& impl);                // timeofday_commands.cpp: timeofday.evaluate
void register_weather_commands(Engine& engine, Engine::Impl& impl);  // weather_commands.cpp: weather.covered
void register_net_commands(Engine& engine,
                           Engine::Impl& impl);  // net_commands.cpp: net.host, .join, .leave, .info, .stats, ...
void register_water_commands(Engine& engine, Engine::Impl& impl);  // water_commands.cpp: water.sample
void register_xr_commands(Engine& engine, Engine::Impl& impl);     // xr_commands.cpp: xr.info
void register_crowd_commands(Engine& engine,
                             Engine::Impl& impl);  // crowd_commands.cpp: crowd.spawn, .clear, .set_goal, .info
void register_ragdoll_play_commands(Engine& engine,
                                    Engine::Impl& impl);  // ragdoll_play_commands.cpp: ragdoll.activate, .recover
void register_vehicle_play_commands(Engine& engine,
                                    Engine::Impl& impl);  // vehicle_play_commands.cpp: vehicle.info, .set
void register_vehicle_analysis_commands(
    Engine& engine, Engine::Impl& impl);  // vehicle_analysis_commands.cpp: vehicle.telemetry, .tune_report
void register_motion_debug_commands(Engine& engine,
                                    Engine::Impl& impl);  // motion_debug_command.cpp: anim3d.motion_debug
void register_animator_commands(Engine& engine,
                                Engine::Impl& impl);  // animator_commands.cpp: animator.state, .set, .scrub
void register_spline_connect_command(Engine& engine, Engine::Impl& impl);  // spline_connect_command.cpp: spline.connect
void register_dialogue_commands(
    Engine& engine,
    Engine::Impl& impl);  // dialogue_commands.cpp: dialogue.start, .advance, .choose, ...; fills dialogueHost
// What a look at a data table file decides (data_commands.cpp; public for tests). `last` is what the previous read saw. Gone: the
// file is not there any more. On Android (`noTimeAssets`) a file with no time (`mtime` -1: an asset of an APK, which never changes)
// that was read once is Unchanged, and the data commands do not ask the file system anything about it again (no time, no size,
// no exists); on the other systems a file with no time is a stat that failed, and it is Reread at every look. Otherwise a new time or size is Reread, and so is a file whose time is within two
// seconds of now (either side: a clock that is ahead or behind) until its text was found equal once for that time, because file
// times step ~15 ms on Windows and a second edit of the same size can keep the same time.
struct DataFileStamp {
    bool read = false;  // the file was read (well or not) at least once
    std::int64_t mtime = -1, size = -1;
    bool contentSeen = false;  // its text was compared with the held version for this time and size and was equal
};
enum class DataFileLook { Unchanged, Reread, Gone };
DataFileLook data_file_look(bool present, std::int64_t mtime, std::int64_t size, std::int64_t nowNs,
                            const DataFileStamp& last, bool noTimeAssets);

void register_data_commands(
    Engine& engine,
    Engine::Impl&
        impl);  // data_commands.cpp: data.list, data.get, data.query (the tables of docs/DATA_TABLES.md); fills dataFilesChanged
void register_feel_commands(
    Engine& engine,
    Engine::Impl&
        impl);  // feel_commands.cpp: feel.shake, feel.hitStop, feel.flash, feel.knockback, feel.squash, feel.cancel, feel.settings, feel.state

// The grid of an ASCII level in the format of scene.import_ascii (`rows`, `legend`, `legendFrom`), read for a command that learns
// from it (tilemap.generate). Checks it with the errors of scene.import_ascii (ragged rows, unknown glyphs with suggestions).
// Throws CommandError. The legend need not define '.' and ' ' (empty tiles).
struct AsciiSampleGlyph {
    std::string glyph;       // one character (UTF-8)
    int tile = -1;           // tile value (flags included), -1 = no tile
    bool hasPrefab = false;  // the legend entry also spawns an object
    Json legendEntry;        // the entry as the (merged) legend wrote it; null for a default-empty glyph
    bool placeOnly =
        false;  // defined by the legend but drawn nowhere in the rows (AsciiSample::legendOnly): no cell of `cells` holds it
};
struct AsciiSample {
    int width = 0;
    int height = 0;
    std::vector<int> cells;                // row-major, row 0 = TOP: index into `glyphs`
    std::vector<AsciiSampleGlyph> glyphs;  // in order of first appearance
    std::vector<AsciiSampleGlyph>
        legendOnly;  // the legend's other glyphs (placeOnly), in the order of the legend; not part of `glyphs`
};
AsciiSample read_ascii_sample(const Json& args);

// A `position` argument ([x, y] or [x, y, z], finite, within +-1e9; absent = the origin) of vfx.play and vfx.filmstrip. Throws
// CommandError("invalid_argument"). Defined in vfx_commands.cpp.
Vec3 vfx_position_arg(const Json& args, const char* key);

// Entity named by the string argument `key` (id or name). Throws CommandError("not_found") with a "did you mean".
Entity need_entity(World& world, const Json& args, const char* key = "id");

// scene.set_component on any World: `args` = {id, component, fields?}. Adds the component if missing and patches the given
// fields (all-or-nothing). Throws CommandError (not_found / invalid_argument) with did-you-mean. Returns {id, component, value}.
Json set_component(World& world, const Json& args);

}  // namespace fa
