#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <exception>
#include <filesystem>
#include <set>
#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

#include "engine_impl.h"
#include "fa/runtime/xr_interaction.h"
#include "xr_hand_look.h"
#include "xr_canvas.h"
#include "xr_play.h"
#include "net_lobby.h"
#include "xr_anchor_entities.h"
#include "xr_room_entities.h"
#include "fa/audio/snapshots.h"
#include "fa/core/image_exr.h"
#include "fa/core/image_float.h"
#include "fa/core/fs.h"
#include "fa/core/player_slot.h"
#include "fa/core/image_tools.h"
#include "fa/core/log.h"
#include "fa/core/perf.h"
#include "fa/core/fs_overlay.h"
#include "fa/core/jobs.h"
#include "fa/core/profiler.h"
#include "fa/core/screenshot_files.h"
#include "fa/core/strings.h"
#include "fa/platform/app.h"
#include "fa/platform/boot_clock.h"
#include "fa/render/text_reveal.h"
#include "fa/runtime/audio_occlusion.h"
#include "fa/runtime/command_extension.h"
#include "fa/runtime/ownership_gate.h"
#include "fa/runtime/platform_backend.h"
#include "fa/runtime/score_gate.h"
#include "fa/runtime/wallet_gate.h"
#include "fa/runtime/validator_client.h"
#include "fa/runtime/validator_clock.h"
#include "fa/runtime/plugins.h"
#include "fa/runtime/ragdoll.h"
#include "fa/scene/bone_constraints.h"
#include "fa/scene/camera_mask.h"
#include "fa/scene/camera_query.h"
#include "fa/scene/feel.h"
#include "fa/scene/interpolation.h"
#include "fa/scene/mesh_relief.h"
#include "fa/scene/mesh_surface.h"
#include "fa/scene/real_world.h"
#include "fa/scene/terrain_spline.h"
#include "fa/script/script_budget.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_attachment.h"
#include "fa/scene/bones2d.h"
#include "fa/scene/ik3d.h"
#include "fa/scene/motion_match.h"
#include "fa/scene/particle_store.h"
#include "fa/scene/serialize.h"
#include "fa/runtime/character_appearance.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/time_of_day.h"
#include "fa/runtime/follow_camera_system.h"
#include "fa/runtime/footprints.h"
#include "fa/runtime/weather_audio.h"
#include "fa/runtime/weather_cover.h"
#include "fa/scene/weather.h"
#include "fa/scene/sprite_animator.h"
#include "fa/scene/vfx.h"
#include "fa/scene/video.h"
#include "fa/scene/voxel_volume.h"
#include "fa/scene/xr_origin.h"
#include "fa/runtime/net_play.h"

namespace fa {

namespace stdfs = std::filesystem;

namespace {

// Starts and adopts the chunk meshing jobs of every VoxelVolume (voxel_volume_update, default options: the results of the jobs
// started now are adopted by the next step). Entities in the world's own order; a volume with no cells costs a few comparisons.
void update_voxel_volumes(World& world) {
    for (Entity e : world.entities_with(&World::type_of<VoxelVolume>())) {
        if (!world.alive(e) || world.pending_destroy(e)) continue;
        if (VoxelVolume* v = world.get<VoxelVolume>(e)) voxel_volume_update(*v);
    }
}

Json script_error_json(const ScriptError& e) {
    Json j = Json::object();
    j["file"] = e.file;
    j["line"] = e.line;
    j["column"] = e.column;
    j["message"] = e.message;
    if (!e.stack.empty()) j["stack"] = e.stack;
    if (!e.entityId.empty()) j["entityId"] = e.entityId;
    return j;
}

bool has_ext(const std::string& path, std::initializer_list<const char*> exts) {
    std::string e = fs::extension(path);
    for (const char* x : exts)
        if (e == x) return true;
    return false;
}

}  // namespace

namespace {
void start_recording(Engine::Impl& I, bool withHttp);
}  // namespace

// ------------------------------------------------------------------ Impl --
bool Engine::Impl::inject_named(const std::string& name, bool down, std::string* error) {
    if (input.has_action(name)) {
        input.set_action_override(name, down);
        return true;
    }
    Key k = key_from_name(name);
    if (k == Key::Unknown) k = modifier_key(modifier_from_name(name));  // "Ctrl", "Shift", "Alt", "Super": the left key
    if (k != Key::Unknown) {
        input.on_key(k, down);
        return true;
    }
    std::string lower = to_lower(name);
    if (lower == "mouseleft") {
        input.on_mouse_button(MouseButton::Left, down);
        return true;
    }
    if (lower == "mouseright") {
        input.on_mouse_button(MouseButton::Right, down);
        return true;
    }
    if (lower == "mousemiddle") {
        input.on_mouse_button(MouseButton::Middle, down);
        return true;
    }
    if (error) {
        std::vector<std::string> candidates = input.action_names();
        for (int i = 1; i < int(Key::Count); ++i) candidates.emplace_back(key_name(Key(i)));
        for (const char* m : {"MouseLeft", "MouseRight", "MouseMiddle", "Ctrl", "Shift", "Alt", "Super"})
            candidates.emplace_back(m);
        *error = "Unknown input '" + name + "' (not an action, key or mouse button). " + did_you_mean(name, candidates);
        if (starts_with(to_lower(name), "gamepad") || starts_with(to_lower(name), "touch"))
            *error += " Gamepads and fingers have their own fields: {\"gamepad\": {\"buttons\": {\"A\": true}}}, "
                      "{\"touch\": {\"position\": [x, y]}}.";
    }
    return false;
}

// The one place that decides the render scale and the upscale stage (docs/UPSCALING.md, "The render scale"): the scale the renderer draws at
// is window.renderScale (heldScale) times the scale of the upscaler's quality, never below the engine's 0.25 floor; the stage is on when
// that is below 1 or the mode that really draws is not stretch (at scale 1 the renderer decides each frame, from the mode it draws then: the spatial
// sharpen is the only thing to draw there; render::plan_upscale_scale). A scale that is held as a size (--render-scale,
// the video recorder: hold_render_scale without the player's option) is that size and no stage. The scale mode is told too: pixel art
// keeps the plain nearest scaling (the effective mode is stretch there). The dynamic resolution's factor multiplies
// in here and nowhere else (dynamic_factor is 1 while it is off, so nothing changes); the renderer is also told the
// scale without it, which its temporal history follows.
void Engine::Impl::apply_render_scale() {
    if (!renderer) return;
    renderer->set_scale_mode(project.scaleMode);
    // The low resolution and the render scale are one change of the picture's size: the targets are made once, at the end (turning the low
    // resolution off and setting the scale would make them twice).
    renderer->begin_resolution_update();
    // Low-resolution rendering (M80.1) is an absolute size: it wins over the render scale and the upscalers while it is on, and the renderer
    // ignores both. A scale held as a size (--render-scale, the video recorder, a screenshot at a scale) is a picture of that many pixels, so the
    // low resolution is off for it. With the HUD "native" the stage draws the HUD over the placed picture at the design size.
    // The editor's game view draws this look too (what the author sees is what the player sees); only the dynamic factor is left out there.
    render::LowResSettings lowRes = self->low_res();
    const bool lowOn = lowRes.enabled && (playerScale || heldScale == 1.0);
    lowRes.enabled = lowOn;
    renderer->set_low_res(lowRes);
    // A display screen is a picture of the design size (times a whole number): like the low resolution, it is off for a scale held as a size.
    render::ScreenSettings screenSet = self->screen();
    if (!(playerScale || heldScale == 1.0)) screenSet.mode = render::ScreenMode::None;
    renderer->set_screen(screenSet);
    float scale = float(heldScale);
    float base = 0.0f;  // 0: no dynamic factor in `scale`
    bool stage = false;
    if (lowOn) {
        stage = lowRes.hud == render::LowResHud::Native;
    } else if (playerScale || heldScale == 1.0) {
        const render::UpscalerMode mode = renderer->effective_upscaler_mode();
        const render::UpscalerQuality quality = renderer->upscaler().quality;
        const float dyn = dynamic_factor();
        const render::UpscaleScalePlan plan =
            render::plan_upscale_scale(scale, quality, mode, Renderer::kMinRenderScale, dyn);
        if (dyn != 1.0f) base = render::plan_upscale_scale(scale, quality, mode, Renderer::kMinRenderScale).scale;
        scale = plan.scale;
        stage = plan.stage;
    }
    renderer->set_render_scale(scale, base);
    renderer->end_resolution_update();
    renderer->set_upscale_stage(stage);
    renderStale = true;
}

float Engine::Impl::dynamic_factor() const {
    if (!renderer || cfg.editorMode || !dynRes.settings().enabled) return 1.0f;
    return dynRes.scale();
}

// The settings (ScriptHost's) reach the controller and the renderer's GPU timing here, and the factor reaches the
// render scale.
void Engine::Impl::sync_dynamic_resolution() {
    const render::DynamicResolutionSettings settings = self->dynamic_resolution();
    dynRes.configure(settings);
    if (renderer) renderer->set_gpu_frame_timing(settings.enabled && windowed && !cfg.editorMode && !injectedFrameMs);
    dynSource = "none";
    dynSettle = 0;
    gpuMissFrames = 0;
    apply_render_scale();
}

// One frame of the controller. The sample is a GPU time where the backend has timer queries (the Renderer times the
// frames and answers a few frames late), else the time between frames the platform measured (`dt`; a frame of a
// loading hitch is no sample). A test injects it. Nothing here reads a clock, and nothing of the simulation reads the
// result: it changes the size the next picture is drawn at. Samples that say nothing about the scale are kept out of
// the controller: the frames right after a step (the new images are made at the step, and a GPU result arrives a few
// frames late), the seconds after a scene load (shaders compile, assets arrive) and, where the GPU timer never
// answers (a driver that reports every query as disjoint), the GPU time is given up for the time between frames.
void Engine::Impl::dynamic_resolution_tick(double dt) {
    if (!renderer || cfg.editorMode) return;
    // A headset's frames are timed for xr.info and for the foveation even with the dynamic resolution off.
    const bool headset = xrPlay && renderer->stereo();
    if (!headset) xrTargetMs = 0.0;
    if (!headset && std::exchange(xrGpuTimed, false))
        renderer->set_gpu_frame_timing(dynRes.settings().enabled && windowed && !injectedFrameMs);
    if (!headset && !dynRes.settings().enabled) return;
    if (headset && !dynRes.settings().enabled) {
        gpuFrameScratch.clear();
        if (injectedGpuMs) {
            if (*injectedGpuMs >= 0.0) gpuFrameScratch.push_back(*injectedGpuMs);
        } else if (!xrPlay->simulated() && renderer->gpu_timing_supported()) {
            renderer->set_gpu_frame_timing(true);
            xrGpuTimed = true;
            renderer->take_gpu_frame_ms(gpuFrameScratch);
        }
        for (double v : gpuFrameScratch) xrPlay->timing().gpu(v);
        return;
    }
    if (headset && !injectedGpuMs && !injectedFrameMs && windowed) {
        renderer->set_gpu_frame_timing(true);
        xrGpuTimed = true;
    }
    double sample = -1.0;
    bool exact = false;
    const char* source = "none";
    if (injectedFrameMs) {
        sample = *injectedFrameMs;
        source = "injected";
    } else if ((windowed || injectedGpuMs) && cfg.renderMode != RenderMode::OnDemand) {
        bool fromGpu = false;
        // A frame the renderer did not draw since the last tick cannot have a GPU time: it is no miss of the timer.
        const bool drew = drawCount != tickDrawCount;
        tickDrawCount = drawCount;
        if (injectedGpuMs || renderer->gpu_timing_supported()) {
            gpuFrameScratch.clear();
            if (injectedGpuMs) {
                if (*injectedGpuMs >= 0.0 && drew) gpuFrameScratch.push_back(*injectedGpuMs);
            } else {
                renderer->take_gpu_frame_ms(gpuFrameScratch);
            }
            if (headset)
                for (double v : gpuFrameScratch) xrPlay->timing().gpu(v);
            if (!gpuFrameScratch.empty()) {
                double sum = 0.0;
                for (double v : gpuFrameScratch) sum += v;
                sample = sum / double(gpuFrameScratch.size());
                gpuMissFrames = 0;
            } else if (drew && gpuMissFrames < kGpuMissFrames) {
                ++gpuMissFrames;
            }
            fromGpu = gpuMissFrames < kGpuMissFrames;
        }
        if (fromGpu) {
            exact = true;
            source = "gpu";
        } else {
            if (frame > 2 && dt > 0.0 && dt < 0.25) sample = dt * 1000.0;
            source = "interval";
        }
    }
    dynSource = source;
    if (std::string_view(source) == "none") return;
    if (dynFreezeS > 0.0) {               // a scene was just loaded: nothing is learnt from these frames
        dynFreezeS -= std::min(dt, 0.1);  // a long load frame is one frame of it, not all of it
        return;
    }
    if (dynSettle > 0) {
        --dynSettle;
        sample = -1.0;
    }
    double target = render::dynamic_target_ms(dynRes.settings(), refreshHz);  // 0: the default rate
    // In a headset the budget is its display's: a GPU time leaves room for the runtime's own work, and the time between
    // frames (which the headset pins at its period) is held at it.
    const double budget = headset ? xrPlay->timing().budget_ms() : 0.0;
    xrTargetMs = budget > 0.0 ? (exact ? 0.85 * budget : budget) : 0.0;
    if (xrTargetMs > 0.0) target = xrTargetMs;
    if (sample > 3.0 * target)
        sample = 3.0 * target;  // a hitch (a load, a window drag) moves the average, not the whole way
    if (dynRes.update(sample, dt * 1000.0, target, exact)) {
        dynSettle = kDynSettleFrames;
        apply_render_scale();
    }
}

// The display's refresh rate (M76-P6d). The platform is asked at the first frame and again every kRefreshPollS
// seconds of frames, so a window moved to another monitor follows that one's rate. Where it does not say (the web, a
// driver that does not), the estimate measures the time between presented frames, but only while the display paces
// them: vsync on, no window.frameCap and a continuous render mode; otherwise the rate stays the default. A change of
// the display's size (another monitor) or of the pacing starts the estimate again. Time here is the frames' dt, never
// a clock read, and the result only moves the frame time the dynamic resolution holds.
void Engine::Impl::track_display_refresh(double dt) {
    if ((!windowed && !injectedRefreshHz) || cfg.editorMode) return;
    const bool paced =
        app_vsync() && (!appWindow || appWindow->frame_cap() == 0) && cfg.renderMode != RenderMode::OnDemand;
    refreshPollS += dt;
    if (!refreshPolled || refreshPollS >= kRefreshPollS || paced != refreshPaced) {
        refreshPolled = true;
        refreshPollS = 0.0;
        const double hz = injectedRefreshHz ? *injectedRefreshHz : app_display_refresh_hz();
        if (hz >= 20.0) {  // the rates dynamic_target_ms follows; a slower answer is taken as no answer
            refreshHz = hz;
            refreshSource = "platform";
            refreshEstimator.reset();
            refreshPaced = paced;
            return;
        }
        int w = 0, h = 0;
        if (windowed) app_display_size(w, h);  // a headless run (a test's injected rate) has no display to ask
        const bool restart = std::string_view(refreshSource) == "platform" || paced != refreshPaced ||
                             w != refreshDisplayW || h != refreshDisplayH;
        refreshPaced = paced;
        // An estimate that found no steady rate (a game that never held a rate while it measured) starts over now and
        // then, so one bad second at the start does not leave the target at 60 Hz for the whole run.
        const bool retry =
            refreshEstimator.done() && refreshEstimator.hz() <= 0.0 && ++refreshGaveUpPolls >= kRefreshRetryPolls;
        if (retry) {
            refreshGaveUpPolls = 0;
            refreshEstimator.reset();
        }
        if (restart) {
            refreshEstimator.reset();
            refreshHz = 0.0;
            refreshSource = "default";
            refreshDisplayW = w;
            refreshDisplayH = h;
        }
    }
    if (!paced || refreshEstimator.done()) return;
    if (refreshEstimator.add(dt * 1000.0) && refreshEstimator.hz() > 0.0) {
        refreshHz = refreshEstimator.hz();
        refreshSource = "estimated";
    }
}

// The refresh rate the engine's own latency pacing aligns to (docs/LATENCY.md, "The engine's own pacing"): the display's, while the display paces a
// windowed game (vsync on, no window.frameCap, a continuous render mode) and the rate is known; else 0 and no sleep is added.
double Engine::Impl::latency_pacing_hz() const {
    if (!windowed || cfg.editorMode || !renderer) return 0.0;
    const bool paced =
        app_vsync() && (!appWindow || appWindow->frame_cap() == 0) && cfg.renderMode != RenderMode::OnDemand;
    return paced ? refreshHz : 0.0;
}

void Engine::Impl::apply_project_settings() {
    fixedDt = 1.0 / std::max(1.0, project.fixedHz);
    world.interp().enabled = project.renderInterpolation;  // fa/scene/interpolation.h
    world.interp().snapDistance = project.renderInterpolationSnapDistance;
    if (world.import_limits() != project.importLimits)
        invalidate_sprite_outlines();               // outlines traced under other limits
    world.set_import_limits(project.importLimits);  // the terrain readers refuse a picture over the project's limits
    world.set_exported_game(cfg.exportedPlayer);
    world.set_displacement_triangles(std::uint64_t(project.renderDisplacementTriangles));
    world.set_terrain_relief_triangles(std::uint64_t(project.renderTerrainDisplacementTriangles));
    if (renderer) renderer->set_import_limits(project.importLimits);
    if (renderer) renderer->set_texture_streaming(project.textureStreaming, project.uploadBudgetMB);
    if (renderer) {
        renderer->set_gpu_driven(project.renderGpuDriven);
        renderer->set_mesh_clusters(project.renderMeshClusters, project.renderMeshClusterError,
                                    project.renderMeshClusterRayDetail);
        renderer->set_mesh_cluster_budget(project.renderMeshClusterBudget);
        renderer->set_displacement_limits(std::uint64_t(project.renderDisplacementTriangles),
                                          std::uint64_t(project.renderDisplacementFallbackTriangles));
        renderer->set_cluster_visibility(project.renderClusterVisibility);
    }
    world.feel().pixelsPerMeter = project.pixelsPerMeter;  // the 2D default speed of entity.knockback (fa/scene/feel.h)
    input.set_gamepad_deadzone(float(project.inputDeadzone));
    if (cfg.forceTouch) input.set_force_touch(true);
    // The interface scale of factoria.json: applied when it changes (the first time included), so reloading the project for
    // another setting does not undo what the player chose in the Options menu. The start-up change sends no ui.scale event.
    if (project.uiScale != appliedProjectUiScale) {
        const bool atStart = appliedProjectUiScale < 0.0f;
        appliedProjectUiScale = project.uiScale;
        self->set_ui_scale(project.uiScale);
        if (atStart) std::erase_if(world.events().game, [](const GameEvent& e) { return e.name == "ui.scale"; });
    }
    // The upscaler of factoria.json ("render.upscaler"), applied when it changes, like the interface scale (a script's window.upscaler
    // survives an unrelated reload). Always valid: load_project checked it.
    if (!appliedProjectUpscaler || *appliedProjectUpscaler != project.upscaler) {
        appliedProjectUpscaler = project.upscaler;
        if (graphicsPreset == render::GraphicsPreset::Custom)
            self->set_upscaler(render::upscaler_to_json(project.upscaler));
        else {
            upscalerBeforePreset =
                project.upscaler;  // a preset is on: it keeps its own upscaler, `custom` gets this one back
            if (!render::graphics_preset_table(graphicsPreset)
                     .upscaler) {  // ultra: no upscaler of its own, the game's is on
                applyingPreset = true;
                self->set_upscaler(render::upscaler_to_json(project.upscaler), "factoria.json");
                applyingPreset = false;
            }
        }
    }
    // The low-latency setting of factoria.json ("render.latency"), applied when it changes, like the upscaler. Always valid.
    if (!appliedProjectLatency || *appliedProjectLatency != project.latency) {
        appliedProjectLatency = project.latency;
        self->set_latency(render::latency_to_json(project.latency), "factoria.json");
    }
    // The frame generation setting of factoria.json ("render.frameGeneration"), applied when it changes. Always valid.
    if (!appliedProjectFrameGen || *appliedProjectFrameGen != project.frameGeneration) {
        appliedProjectFrameGen = project.frameGeneration;
        self->set_frame_generation(render::frame_gen_to_json(project.frameGeneration), "factoria.json");
    }
    // The ray tracing setting of factoria.json ("render.rayTracing"), applied when it changes. Always valid.
    if (!appliedProjectRayTracing || *appliedProjectRayTracing != project.rayTracing) {
        appliedProjectRayTracing = project.rayTracing;
        self->set_ray_tracing(render::ray_tracing_to_json(project.rayTracing), "factoria.json");
    }
    // The path tracer setting of factoria.json ("render.pathTracer"), applied when it changes. Always valid.
    if (!appliedProjectPathTracer || *appliedProjectPathTracer != project.pathTracer) {
        appliedProjectPathTracer = project.pathTracer;
        self->set_path_tracer(render::path_tracer_to_json(project.pathTracer), "factoria.json");
    }
    // The dynamic resolution of factoria.json ("render.dynamicResolution"), applied when it changes. Always valid:
    // load_project checked it.
    if (!appliedProjectDynRes || *appliedProjectDynRes != project.dynamicResolution) {
        appliedProjectDynRes = project.dynamicResolution;
        self->set_dynamic_resolution(render::dynamic_resolution_to_json(project.dynamicResolution), "factoria.json");
    }
    // The low-resolution setting of factoria.json ("render.lowRes"), applied when it changes (a script's window.lowRes survives an unrelated
    // reload). Always valid: load_project checked it.
    if (!appliedProjectLowRes || *appliedProjectLowRes != project.lowRes) {
        appliedProjectLowRes = project.lowRes;
        self->set_low_res(render::low_res_to_json(project.lowRes), "factoria.json");
    }
    // The display screen of factoria.json ("render.screen"), applied when it changes (a script's window.screen survives an unrelated reload).
    // Always valid: load_project checked it.
    if (!appliedProjectScreen || *appliedProjectScreen != project.screen) {
        appliedProjectScreen = project.screen;
        self->set_screen(render::screen_to_json(project.screen), "factoria.json");
    }
    // The graphics preset of factoria.json ("render.graphicsPreset"), applied when it changes (a player's choice survives an unrelated
    // reload). After the upscaler: a preset writes it. Always valid: load_project checked it.
    if (!appliedProjectPreset || *appliedProjectPreset != project.graphicsPreset) {
        appliedProjectPreset = project.graphicsPreset;
        std::string ignored;
        Json args = Json::object({{"name", std::string(render::graphics_preset_name(project.graphicsPreset))}});
        if (project.graphicsPreset != graphicsPreset) self->graphics_preset(args, &ignored);
    }
    apply_render_scale();  // the display's scale mode may have changed too (pixel art keeps the plain scaling); no renderer yet at the start
    // The mirror option of factoria.json, applied when it changes (a script's ui.mirrorRtl survives an unrelated reload).
    if (!appliedProjectMirrorRtl || *appliedProjectMirrorRtl != project.uiMirrorRtl) {
        appliedProjectMirrorRtl = project.uiMirrorRtl;
        world.set_ui_mirror_rtl(project.uiMirrorRtl);
    }
    // The tooltip settings, when the project file changes them (a script's ui.tooltipDelay survives an unrelated reload).
    if (!appliedProjectTooltip || *appliedProjectTooltip != project.uiTooltip) {
        appliedProjectTooltip = project.uiTooltip;
        world.set_ui_tooltip_settings(project.uiTooltip);
    }
    for (const std::string& problem : input.set_actions(ui_with_default_actions(project.inputActions))) {
        FA_WARN("input", "{}", problem);
        startupProblems.push_back(problem);
    }
    for (const std::string& problem :
         input.set_key_schemes(project.inputSchemes)) {  // after the actions: a scheme names some
        FA_WARN("input", "{}", problem);
        startupProblems.push_back(problem);
    }
    // The platform catalog. A section with errors counts as empty (every platform call then says the id is not declared):
    // the first error is logged here, `factoria validate` lists them all.
    platform.set_translator([this](const std::string& key) { return i18n.translate(key); });
    platform.set_date_source(
        [this] { return scripts.today(); });  // the simulation's date: leaderboard periods never read the clock
    auto catalog = load_platform_catalog(
        project.raw.is_object() && project.raw.contains(kPlatformKey) ? project.raw[kPlatformKey] : Json());
    if (catalog.ok()) {
        platform.set_catalog(std::move(catalog.value()));
    } else {
        const std::string problem = "platform: the catalog is ignored: " + catalog.error().to_string() +
                                    " (`factoria validate` lists every problem)";
        FA_WARN("platform", "{}", problem);
        startupProblems.push_back(problem);
        platform.set_catalog(PlatformCatalog{});
    }
    // The audio snapshots. A section with errors counts as empty (audio.snapshot then says there is none); the problems are
    // logged here and `factoria validate` lists them all.
    AudioSettingsParse audioSettings =
        parse_audio_settings(project.raw.is_object() && project.raw.contains("audio") ? project.raw["audio"] : Json());
    if (audioSettings.ok()) {
        audio.set_buses(audioSettings.buses);
        audio.set_snapshots(std::move(audioSettings.snapshots));
    } else {
        const AudioIssue& first = audioSettings.issues.front();
        const std::string problem =
            "audio: the buses and the snapshot catalog are ignored: factoria.json#" + first.pointer + ": " +
            first.message + " (hint: " + first.hint + ")" +
            (audioSettings.issues.size() > 1 ? " and " + std::to_string(audioSettings.issues.size() - 1) +
                                                   " more (`factoria validate` lists them all)"
                                             : std::string());
        FA_WARN("audio", "{}", problem.substr(7));
        startupProblems.push_back(problem);
        audio.set_buses({});
        audio.set_snapshots(AudioSnapshots{});
    }
    // The rich text style (markup colours, icons, bold faces). A section with errors counts as empty (a [c:name] then shows as
    // written); the first error is logged here, `factoria validate` lists them all.
    TextSettingsParse textSettings =
        parse_text_settings(project.raw.is_object() && project.raw.contains("text") ? project.raw["text"] : Json());
    for (const TextSettingsIssue& w : textSettings.warnings)
        FA_WARN("text", "factoria.json#{}: {} {}", w.pointer, w.message, w.hint);
    if (textSettings.ok()) {
        richStyle = std::move(textSettings.style);
    } else {
        const TextSettingsIssue& first = textSettings.issues.front();
        const std::string problem =
            "text: the markup colours, icons and bold faces are ignored: factoria.json#" + first.pointer + ": " +
            first.message + " (hint: " + first.hint + ")" +
            (textSettings.issues.size() > 1 ? " and " + std::to_string(textSettings.issues.size() - 1) +
                                                  " more (`factoria validate` lists them all)"
                                            : std::string());
        FA_WARN("text", "{}", problem.substr(6));
        startupProblems.push_back(problem);
        richStyle = RichTextStyle{};
    }
    if (renderer)
        renderer->set_rich_text_style(richStyle);
    else
        cpuText.set_rich_text_style(richStyle);  // the CPU measurer only works when there is no renderer
    // The hosts http.fetch may call. A section with errors counts as empty (every http.fetch then says no host is declared).
    auto network =
        load_network(project.raw.is_object() && project.raw.contains(kNetworkKey) ? project.raw[kNetworkKey] : Json());
    if (network.ok()) {
        platform.set_network(std::move(network.value()));
    } else {
        const std::string problem = "network: the declaration is ignored: " + network.error().to_string() +
                                    " (`factoria validate` lists every problem)";
        FA_WARN("platform", "{}", problem);
        startupProblems.push_back(problem);
        platform.set_network(NetworkPolicy{});
    }
}

CrowdLimits Engine::Impl::crowd_limits() const {
    CrowdLimits limits = CrowdLimits::from(graphicsLimits);
    if (matchRunning) limits.maxAgents = CrowdLimits{}.maxAgents;
    return limits;
}

Vec2 Engine::Impl::design_size() const {
    if (matchViewDepth > 0) return {static_cast<float>(project.width), static_cast<float>(project.height)};
    if (renderer && renderer->initialized()) return {float(renderer->target_width()), float(renderer->target_height())};
    return {float(cfg.width > 0 ? cfg.width : project.width), float(cfg.height > 0 ? cfg.height : project.height)};
}

CameraTarget Engine::Impl::camera_target() const {
    const Vec2 size = design_size();
    CameraTarget t;
    t.width = int(size.x);
    t.height = int(size.y);
    t.designWidth = matchViewDepth == 0 && cfg.width > 0 ? cfg.width : project.width;
    t.designHeight = matchViewDepth == 0 && cfg.height > 0 ? cfg.height : project.height;
    t.expand = project.scaleMode == ScaleMode::Expand;
    return t;
}

VisualMeasure Engine::Impl::measure() const {
    VisualMeasure m;
    m.textScale = self->text_scale();
    if (matchViewDepth > 0) {
        m.textSize = [measurer = matchText.get()](const Text& t) { return measurer->measure_text(t); };
    } else if (renderer && renderer->initialized()) {
        const Renderer* r = renderer.get();
        m.textSize = [r](const Text& t) { return r->measure_text(t); };
    } else {
        // No renderer: the CPU measurer, which shapes with the very fonts and code the renderer lays text out with, so a run with
        // no graphics measures every Text (autoSize widgets, fit panels, ui.textScale, autoShrink) to the same size as one with.
        m.textSize = [measurer = &cpuText](const Text& t) { return measurer->measure_text(t); };
    }
    return m;
}

// Every scene load (scene.load, scene.reload, hot reload, project.test) starts from what is on disk now. ponytail: only
// fixedHz, the input actions, the deadzone, importLimits (world and renderer) and (when the file changed it) ui.scale are re-applied from factoria.json; size, scale mode, the renderer and the
// "localization" section (languages, default language: setup_localization) need a restart. locales/*.json reload by themselves.
void Engine::Impl::refresh_from_disk() {
    const std::int64_t t = fs::modified_time(kProjectFileName);
    if (t != projectMtime) {
        projectMtime = t;
        auto proj = load_project(fs::project_root().generic_string());  // the same folder init() read it from
        if (proj.ok()) {
            project = proj.value();
            apply_project_settings();
        } else {
            FA_WARN("project", "{} changed but could not be reloaded; keeping the previous settings: {}",
                    kProjectFileName, proj.error().to_string());
        }
    }
    scripts.refresh_modules();
}

// The props the scene being loaded starts with: the ones asked for, else the current ones on a reload, else none.
void Engine::Impl::take_scene_props(bool keepProps) {
    if (nextProps) {
        sceneProps = std::move(*nextProps);
        nextProps.reset();
    } else if (!keepProps) {
        sceneProps = Json::object();
    }
}

bool Engine::Impl::load_scene_impl(const std::string& pathIn, std::string* error, bool keepProps,
                                   std::uint64_t traceTag, bool hotReload) {
    const jobs::OwnerScope jobScope(&jobOwner);  // the jobs a scene load queues (asset loads) are this engine's
    const LoadTrace::ReadingFor reading(
        traceOwner);  // a scene's reads are this engine's, whoever asked (fa/core/load_trace.h)
    std::string path = pathIn;
    if (!fs::is_absolute(path)) {
        auto n = fs::normalize_checked(path);
        if (!n.ok()) {
            if (error) *error = n.error().to_string();
            sceneIssues = {n.error().to_string()};
            sceneErrorCount = 1;
            FA_ERROR("scene", "{}", n.error().to_string());
            return false;
        }
        path = n.value();
    }
    refresh_from_disk();
    // A load the game asked for now replaces the async scene loads asked for before it (the last request wins).
    if (traceTag == 0 && !hotReload) cancel_background_scene_loads();
    // Before the scene file is read: it is the first file of its scene. An async load's entry opened when it was asked for.
    if (loadTrace) loadTrace->scene_started(path, traceTag);
    hasPendingScene = false;
    take_scene_props(keepProps);
    implicitStartScene = false;  // from now on the scene was chosen (scene.load, a script, --scene, reload)
    audio.on_scene_load();
    weatherAudio.reset();
    physics.reset();
    if (player_features().has(Feature::Terrain) && streamer)
        streamer
            ->reset();  // the cells of the old scene go with it; their loads stop and nothing is applied to the new one
    LoadReport report = load_scene_file(world, path);
    world.set_scene_path(path);
    currentScene = path;
    sceneFromJson = false;
    finish_scene_load(report, path, error);
    return report.ok();
}

void Engine::Impl::finish_scene_load(const LoadReport& report, const std::string& label, std::string* error) {
    ++sceneSerial;
    world.reset_clock();
    tileRules.clear();  // the new world's entities may reuse the ids (and revisions) of the old one's
    buoyancy.clear();   // the water sets and model bounds of the old scene
    vehicles.clear();   // what it cached of the old scene's vehicles (their state is in the components)
    if (feature_on(player_features(), Feature::Physics3D)) vehiclePresentation.clear(&audio);  // their sounds
    crowds.clear();            // the grids and flow fields of the old scene's crowds (the agents are in the components)
    splines.clear();           // the same for the spline curves, and a loaded follower starts from its startDistance
    splineMeshes.clear();      // the live meshes of the old world's SplineMesh components
    levelGeometry.clear();     // and the columns of its LevelGeometry components
    dynFreezeS = kDynFreezeS;  // the dynamic resolution waits for the new scene to settle (dynamic_resolution_tick)
    input.stop_all_rumble();   // a pad never keeps shaking into the next scene; its own onStart may rumble again
    sceneIssues.clear();
    sceneErrorCount = report.error_count();
    for (const LoadMessage& m : report.messages) {
        sceneIssues.push_back(m.to_string());
        if (m.severity == LoadMessage::Severity::Error)
            FA_ERROR("scene", "{}", m.to_string());
        else
            FA_WARN("scene", "{}", m.to_string());
    }
    for (const XrOriginProblem& p : xr_origin_problems(world)) {
        sceneIssues.push_back("Entity '" + p.entity + "': " + p.message + " (" + p.hint + ")");
        FA_WARN("xr", "{}", sceneIssues.back());
    }
    physics.sync(world);        // bodies exist (and can be queried) right after the load, before the first step
    bind_pending_skins(world);  // a SpriteSkin records the pose the scene was authored in, before any clip moves a bone
    ui.reset();
    apply_localization();  // the first frame (and the first onStart) already read the current language
    world.particles()
        .clear();  // emitters are kept by entity: the new scene's start from nothing, as on every Play (before the scripts, which may emit a burst)
    // The cameras the first queries of the scripts (camera.worldToScreen in onStart, before any frame ends) answer with are the new
    // scene's, not the previous scene's or none at all. A renderer has its own, refreshed where the frame is drawn.
    if (!renderer) cpuCameras.refresh(world, camera_target());
    netRoster = collect_net_roster(world);  // before the scripts add to the scene
    if (netSession) netSession->scene_loaded();
    scripts.on_scene_loaded();
    mark_world_saved();
    if (sceneFromJson) savedRevision = ~std::uint64_t{0};  // no file holds it
    if (loader) loader->scene_loaded();                    // files read ahead for this load are dropped at the next one
    if (renderer) renderer->debug().clear();
    // The picture of the previous scene is outdated: the next screenshot / render_now must draw the new one, also when
    // no frame is stepped in between (game.load(...) then game.screenshot(...) in a test).
    if (renderer) renderStale = true;
    if (!report.ok()) {
        if (error) *error = report.summary();
        return;
    }
    FA_INFO("scene", "Loaded {} ({} entities)", label, report.created.size());
}

bool Engine::Impl::load_scene_json_impl(const Json& scene, std::string_view sourceName, std::string* error) {
    const jobs::OwnerScope jobScope(&jobOwner);  // the jobs a scene load queues (asset loads) are this engine's
    const LoadTrace::ReadingFor reading(traceOwner);
    cancel_background_scene_loads();
    hasPendingScene = false;
    take_scene_props(false);
    audio.on_scene_load();
    weatherAudio.reset();
    physics.reset();
    if (player_features().has(Feature::Terrain) && streamer) streamer->reset();
    const std::string keptPath = world.scene_path();
    if (loadTrace) loadTrace->scene_started(keptPath.empty() ? std::string(sourceName) : keptPath);
    LoadReport report = fa::load_scene(world, scene, sourceName);
    world.set_scene_path(keptPath);
    // The scene path (world + currentScene) is deliberately left alone.
    sceneFromJson = true;
    finish_scene_load(report, std::string(sourceName), error);
    return report.ok();
}

void Engine::Impl::apply_scene_change() {
    // Not in the middle of a correction's replay: its history is of this scene. The next frame changes it. A match
    // changes it once every input of the step that asked is here.
    if (!hasPendingScene || (netSession && (netSession->replaying() || netSession->holds_scene_change()))) return;
    if (sceneChangeAllow && !sceneChangeAllow(pendingScene)) {
        drop_pending_async_switch();
        return;
    }
    std::string path = pendingScene;
    hasPendingScene = false;
    const bool keep = std::exchange(pendingKeepProps, false);
    const std::uint64_t tag = std::exchange(pendingTraceTag, 0);  // an async scene load's switch
    pendingLoadId = 0;
    std::string err;
    if (load_scene_impl(path, &err, keep, tag) && sceneChangeDone) sceneChangeDone();
}

BackgroundLoader::Budget Engine::Impl::load_budget() {
    BackgroundLoader::Budget b;  // exact, BackgroundLoader::kFixedUnitsPerFrame
    if (replayLoadUnits) {       // what the recorded frame took
        b.units = *replayLoadUnits;
        replayLoadUnits.reset();
        return b;
    }
    if (exact_loading()) return b;
    b.exact = false;
    b.ms = project.loadBudgetMs;
    b.uploadMB = project.uploadBudgetMB;
    return b;
}

void Engine::Impl::tick_background_loads() {
    BackgroundLoader::Frame f;
    const bool loaderBusy = loader && loader->active();
    if (loaderBusy) {
        const bool loading = loader->loading();
        displacement::Options relief;
        relief.limits = world.import_limits();
        relief.maxTriangles = world.displacement_triangles();
        loader->set_reliefs(relief, world.exported_game());
        f = loader->tick(renderer.get(), &audio, load_budget());
        if (loading && recorder.recording())
            recorder.load_units(frame, f.units);  // a replay takes the same units per frame
    } else {
        replayLoadUnits.reset();
    }
    // The cells of a streamed world: the loader's finished cell jobs are added to the world now (within the streamer's budget).
    // Every frame, also when idle: it resets the per-frame counters of world.stream_status.
    if (player_features().has(Feature::Terrain) && streamer) streamer->apply(f.cells, f.units);
    if (!loaderBusy) return;
    for (const BackgroundLoader::SceneReady& ready :
         f.scenes) {  // its files are ready: the switch happens at the end of this frame
        if (pendingTraceTag != 0 && loadTrace) loadTrace->load_cancelled(pendingTraceTag);
        pendingScene = ready.path;
        hasPendingScene = true;
        nextProps = ready.props;
        pendingKeepProps = false;
        pendingTraceTag = ready.traceTag;
        pendingLoadId = ready.id;  // a cancel() later in this frame still stops the switch
        pendingLoadOrigin = ready.origin;
    }
    Json list = Json::array();
    for (const BackgroundLoader::Update& u : f.updates)
        if (u.origin == BackgroundLoader::Origin::Script) list.push_back(u.to_json());
    if (!list.empty()) scripts.deliver_background_loads(list);
}

void Engine::Impl::cancel_background_scene_loads() {
    if (loader) loader->cancel_scene_loads(loadTrace.get());
    if (pendingTraceTag != 0) {  // an async load was about to switch: the newer request wins
        if (loadTrace) loadTrace->load_cancelled(pendingTraceTag);
        pendingTraceTag = 0;
    }
    pendingLoadId = 0;
}

void Engine::Impl::drop_pending_async_switch() {
    if (pendingTraceTag != 0 && loadTrace) loadTrace->load_cancelled(pendingTraceTag);
    hasPendingScene = false;
    pendingScene.clear();
    nextProps.reset();
    pendingKeepProps = false;
    pendingTraceTag = 0;
    pendingLoadId = 0;
}

bool Engine::Impl::cancel_background_load(int id) {
    bool found = false;
    if (id != 0 &&
        pendingLoadId == id) {  // its files were ready this frame: the switch at the end of it does not happen
        drop_pending_async_switch();
        found = true;
    }
    if (loader && loader->cancel(id, loadTrace.get())) found = true;  // running: stops; finished: its files are dropped
    return found;
}

void Engine::Impl::cancel_script_background_loads() {
    if (pendingLoadId != 0 && pendingLoadOrigin == BackgroundLoader::Origin::Script) drop_pending_async_switch();
    if (loader) loader->cancel_origin(BackgroundLoader::Origin::Script, loadTrace.get());
}

namespace {
// Renderer::update(World&) refreshes the cameras (queries) and the parallax offsets without drawing.
template <class R>
void update_visuals(R& r, World& w) {
    if constexpr (requires { r.update(w); }) r.update(w);
}
}  // namespace

void Engine::Impl::settle_visuals(bool stepped) {
    // A clip a script changed, a burst it asked for, an emitter it spawned: shown from the next draw on, whatever the next fixed step
    // does. Time does not move (dt 0), so this fires no frame event and ages no particle; it is the same with and without a renderer.
    update_sprite_animators(world, 0.0f);
    // The layers of a CharacterAppearance take the frame the animators just settled; once per frame the kit and the recoloured
    // pictures are looked at again.
    update_character_appearance(world, &characterAppearance, true);
    // The meshes along splines follow an edit at once. A SplineMesh and a SplineJunction are Mesh3D components: the small player
    // never reaches the model evaluator behind them.
    if (player_features().has(Feature::Mesh3D)) {
        update_spline_meshes(world, splineMeshes, cfg.editorMode && paused);
        // A LevelGeometry follows an edit of its document at once; only the edit view (nothing steps there) builds a backlog here.
        update_level_geometry(world, levelGeometry, cfg.editorMode && paused);
    }
    world.particles().update(world, 0.0f);
    // Things on bones (BoneAttachment) follow an edit of the component, the model's sockets or the pose at once.
    update_bone_attachments(world);
    // A revealing Text a load or a script just made is hidden from its first draw (a Text no step has touched is drawn whole), and
    // adopts the revealElapsed it was saved with. Not in the editor's edit view (paused, never stepped): nothing runs there, the text
    // is shown whole; a stepped frame settles it first, so no picture of a step shows the whole line.
    if (stepped || !(cfg.editorMode && paused)) {
        update_text_reveal(world, 0.0f, RenderSpace::World);
        update_text_reveal(world, 0.0f, RenderSpace::Screen);
    }
}

void Engine::set_force_touch(bool on) {
    Impl& I = *impl_;
    I.input.set_force_touch(on);
    I.ui.sync_touch_controls(I.world, I.input, I.design_size());
    I.renderStale = true;
}

int Engine::Impl::xr_foveation_level() const {
    const std::string& s = project.xr.foveation;
    if (s == "low") return 1;
    if (s == "medium") return 2;
    if (s == "high") return 3;
    if (s == "dynamic") return xrPlay ? xrPlay->timing().dynamic_level() : 1;
    return 0;
}

void Engine::Impl::sync_stereo() {
    // A replay touches no headset, and the editor's view of a scene that is not playing is the camera's.
    const xr::FrameData* data = xrPlay && !xrReplay && (!cfg.editorMode || playWorld) ? &xrPlay->frame() : nullptr;
    // The camera and the hands are drawn where this frame says they are; the steps read them from the input.
    xr_draw_late(world, data ? xrPlay->tracking() : xr::Tracking{}, data);
    const bool tracked = !flatPicture && data && data->eyeCount == 2 && data->head.orientationValid;
    const Entity origin = tracked ? xr_active_origin(world) : kNullEntity;
    const Entity head = origin != kNullEntity ? xr_head_camera(world, origin) : kNullEntity;
    const XROrigin* settings = origin != kNullEntity ? world.get<XROrigin>(origin) : nullptr;
    const Camera* camera = head != kNullEntity ? world.get<Camera>(head) : nullptr;
    const bool flat = camera && camera->projection != Projection::Perspective;
    if (flat && !warnedFlatHead)
        FA_WARN("render",
                "A headset is on and the head camera \"{}\" is orthographic: the frame is drawn flat. Hint: give it "
                "projection \"perspective\", or name another Camera in XROrigin.camera.",
                world.id_of(head));
    if (camera) warnedFlatHead = flat;
    if (!camera || !settings || flat) {
        if (xrPlay) xrPlay->set_see_through(false);
        renderer->set_stereo(nullptr);
        return;
    }
    const Mat4 place = world.drawn_matrix(origin);                   // as the rest of the scene is drawn this frame
    const float scale = length(place.transform_dir(Vec3{1, 0, 0}));  // the player's size
    render::StereoView view;
    view.head = head;
    // The head of THIS frame's headset frame, not the camera's Transform (a fixed step's, and interpolated): the runtime
    // gets the picture back with this pose and corrects from it.
    if (const std::optional<xr::Tracking> now = xrPlay->frame_tracking()) {
        const xr::Pose pose = xr_origin_pose(*settings, *now);
        view.hasHeadPlace = true;
        view.headPlace = place * Mat4::translate(pose.position) * Mat4::from_quat(pose.orientation);
    }
    const std::array<int, 2> size = xrPlay->eye_size();
    view.width = size[0];
    view.height = size[1];
    // The eyes as the head sees them: a recentred origin moves both alike, so it needs no part here.
    const Quat toHead = data->head.orientation.conjugate();
    for (std::size_t i = 0; i < view.eyes.size(); ++i) {
        const xr::Eye& from = data->eyes[i];
        render::StereoEye& eye = view.eyes[i];
        eye.offset = toHead.rotate(from.pose.position - data->head.position) * scale;
        eye.turn = toHead * from.pose.orientation;
        eye.left = from.fov.left;
        eye.right = from.fov.right;
        eye.up = from.fov.up;
        eye.down = from.fov.down;
    }
    view.nearClip = settings->nearClip * scale;
    view.farClip = settings->farClip * scale;
    view.screenEffects = settings->screenEffects;
    view.unitsPerMetre = scale;
    // An operating system's compositor wants the depth too, to move the picture to where the head went; one that puts
    // the room behind the picture by that depth cannot do with the frames that happen to draw one.
    const bool keepsDepth =
        xrPlay->takes_eye_images() || (xrGraphics && !xrPlay->simulated() && xrGraphics->depth_block().empty());
    if (keepsDepth && project.xr.depthLayer != "off")
        view.depth = project.xr.depthLayer == "prepass" || xrPlay->blends_by_depth() ? render::EyeDepth::Prepass
                                                                                     : render::EyeDepth::IfThere;
    // Seeing through: where the origin asks for the real world behind the scene, or something is a RealSurface.
    render::SeeThrough& see = view.seeThrough;
    see.background = settings->background == XrBackground::Passthrough;
    // The surfaces of a RealRoom (onlyInPassthrough) do not ask for it by themselves.
    bool surfaces = false;
    for (Entity e : world.entities_with<RealSurface>())
        surfaces = surfaces || !std::as_const(world).get<RealSurface>(e)->onlyInPassthrough;
    see.on = (see.background || surfaces) && xrPlay->can_see_through();
    see.background = see.background && see.on;
    xrPlay->set_see_through(see.on);
    if (const std::string real = see.on ? xrPlay->simulated_real_world() : std::string(); !real.empty()) {
        Color colour;
        if (real == "pattern") {
            see.realWorld = render::RealWorld::Pattern;
        } else if (parse_color(real, colour)) {
            see.realWorld = render::RealWorld::Color;
            see.color = {colour.r, colour.g, colour.b, 1.0f};
        } else {
            see.realWorld = render::RealWorld::Picture;
            see.picture = real;
        }
    }
    if (see.background && data->depth.picture) {
        see.depth = data->depth;
        for (real_depth::View& measured : see.depth.views) {
            measured.pose.position = toHead.rotate(measured.pose.position - data->head.position) * scale;
            measured.pose.orientation = toHead * measured.pose.orientation;
        }
        see.depthScale = scale;
    }
    if (const RealLightShown& shown = xrPlay->real_light(); see.background && shown.weight > 0.0f) {
        see.light = shown.light;
        see.lightWeight = shown.weight;
        if (see.light.hasMain) see.light.toMain = normalize(place.transform_dir(see.light.toMain));
    }
    view.passes = project.xr.stereo == "twoPass"   ? render::StereoPasses::Two
                  : project.xr.stereo == "onePass" ? render::StereoPasses::One
                                                   : render::StereoPasses::Auto;
    view.samples = project.xr.msaa;
    view.foveation = xr_foveation_level();
    // Where the player looks, for a headset that says and a game that asked for it; else the lenses' middle.
    if (project.xr.eyeGaze && data->gaze.orientationValid)
        view.gaze = toHead.rotate(data->gaze.orientation.rotate(Vec3{0, 0, -1}));
    if (settings->uiDistance > 0.0f) {
        const float height = settings->space == XrSpace::Local ? 0.0f : settings->heightWithoutFloor;
        view.hasPanel = true;
        view.panel = place * Mat4::translate(Vec3{0, height, -settings->uiDistance}) *
                     Mat4::scale(Vec3{0.6f * settings->uiDistance, 0.6f * settings->uiDistance, 1});
        view.panelLayer = ui_layer_block(*settings).empty();
        view.tracking = place * xrPlay->tracking_to_origin(*settings);
    }
    renderer->set_stereo(&view);
}

std::string Engine::Impl::ui_layer_block(const XROrigin& origin) const {
    if (origin.uiLayer == XrUiLayer::Off) return "XROrigin.uiLayer is off";
    if (!xrPlay || xrPlay->simulated()) return "a simulated headset has no compositor to give a layer to";
    if (xrPlay->takes_eye_images()) return "the system's compositor takes the two eyes and no layer of its own";
    if (!xrGraphics) return "the session takes no images from the engine (xr.info \"images\"), so no layer either";
    return xrGraphics->panel_block();
}

void Engine::Impl::draw(double dt, bool settled) {
    if (!renderer) return;
    if (!settled)
        settle_visuals();  // a picture drawn outside a frame (a screenshot right after a load) shows what the world holds now
    // Textures, fonts and meshes load when they are first drawn: a capture or a runner that draws directly reads for
    // this engine too (fa/core/load_trace.h).
    const LoadTrace::ReadingFor reading(traceOwner);
    apply_localization();  // entities created or keyed since the frame ended (a paused game, the editor) are drawn translated
    // A match: the lists stay where its steps scrolled them, and the fingers on this screen find the touch controls.
    std::vector<std::pair<Entity, float>> scrolls;
    if (matchRunning) world.each<ScrollList>([&](Entity e, ScrollList& s) { scrolls.emplace_back(e, s.scroll); });
    ui.layout(world, design_size(), measure());  // what scripts changed this frame is drawn in place
    for (const auto& [e, scroll] : scrolls)
        if (ScrollList* s = world.get<ScrollList>(e)) s->scroll = scroll;
    if (input.force_touch() || matchRunning)
        ui.sync_touch_controls(world, input, design_size());      // a scene loaded since the last step
    if (xrPlay && !xrReplay && !cfg.editorMode) xrPlay->latch();  // the newest poses a compositor has
    sync_stereo();
    renderer->begin_frame();
    ++drawCount;
    renderer->render_world(world, float(dt));
    renderer->end_frame();
    // Virtual shadow maps after a load or a cut: the pages a picture asks for are known once it has been drawn, so this one
    // is drawn again, three times at most, before it is shown.
    if (!xrPlay && renderer->shadow_pages_cut()) {
        for (int round = 0; round < 3 && renderer->complete_shadow_pages() > 0; ++round) {
            renderer->begin_frame();
            renderer->render_world(world, 0.0f);
            renderer->end_frame();
        }
    }
    if (xrPlay)  // a browser's headset is drawn into its page layer; a native one gets the images from the renderer
        if (const xr::PageLayer* layer = xrPlay->page_layer()) renderer->present_layer(*layer);
    // HDR output (docs/RENDERING.md, "HDR output"): the window's swapchain follows SceneSettings.hdrOutput and the display the
    // window is on, before the swapchain of this frame is taken. The editor's window shows its own UI: it never switches.
    const bool toCompositor = xrPlay && xrPlay->takes_eye_images();  // no window: the eyes are all there is
    if (windowed && !gpu && !toCompositor) {
        static const std::string kEditorBlocked = "the editor shows the game in its own view, in the standard range";
        static const std::string kNotBlocked;  // no string is built or copied per frame
        renderer->update_output(world.settings(), cfg.editorMode ? kEditorBlocked : kNotBlocked);
    }
    if (gpu) gpu->end_frame();
    if (toCompositor) {
        xr::EyeImages eyes;
        (void)renderer->eye_images(eyes);  // without two eyes the frame still ends, and nothing is shown
        xrPlay->submit_eyes(eyes);
    } else if (!gpu && windowed && !cfg.editorMode && !renderer->capturing_view()) {
        // a window never shows a capture's own view
        renderer->present(app_gfx_swapchain(), app_framebuffer_width(), app_framebuffer_height(), project.scaleMode);
    }
    renderStale = false;
    lastRenderDt = dt;
    renderedFrame = inFrame || frame == 0 ? frame : frame - 1;  // index of the frame this picture shows
}

void Engine::Impl::render(double dt) {
    settle_visuals();  // with or without a renderer: the world a frame ends with does not depend on drawing
    if (!renderer) {
        // What Renderer::update does without drawing: the cameras the next frame's queries answer with, and the parallax layers.
        cpuCameras.refresh(world, camera_target());
        update_parallax(world, cpuCameras.all().front().position.xy());
        return;
    }
    ProfSystemScope prof(ProfSystem::Render);
    dt *= scripts.time_scale();
    update_visuals(*renderer, world);
    renderer->set_streamed_cells(world, probe_cells(), exact_loading());
    // A game in a window never waits for the software rays' fields; a headless run or a replay does.
    renderer->set_software_rays_exact(exact_views());
    // A frame played again is never drawn; neither is one of a run that draws only when a picture is asked for, or one
    // whose caller keeps the picture it has (Engine::keep_picture).
    if (resimulating || skipDraw || (cfg.renderMode == RenderMode::OnDemand && !windowed)) {
        renderStale = true;
        lastRenderDt = dt;
        return;
    }
    draw(dt, true);  // render() settled the visuals above
}

namespace {
// The folders whose files hot reload follows.
const char* const kWatchedFolders[] = {"scripts", "tools", "scenes", "assets", "locales", "materials", "shaders"};

bool in_watched_folder(const std::string& path) {
    const std::string top = path.substr(0, path.find('/'));
    return top.size() < path.size() &&
           std::any_of(std::begin(kWatchedFolders), std::end(kWatchedFolders), [&](const char* d) { return top == d; });
}
}  // namespace

void Engine::Impl::start_file_watcher() {
    watcher.reset();
    if (!cfg.hotReload && !cfg.hotReloadAssets) return;
    if (!cfg.fileWatcher.value_or(windowed)) return;
#if !defined(__ANDROID__) && !defined(__EMSCRIPTEN__) && !(defined(__APPLE__) && TARGET_OS_IPHONE)
    if (fs::pack_mounted() || fs::project_root().empty()) return;
    WatchOptions o;
    o.root = fs::project_root();
    // Folders of a project that nothing in the engine reads: build output and packages of other tools.
    for (const char* d : {"build", "exports", "node_modules"}) o.skipTop.emplace_back(d);
    o.baseline = watched;
    for (const char* d : kWatchedFolders) o.baselineFolders.emplace_back(d);
    o.wake = [] { app_wake("watcher"); };
    watcher = FileWatcher::start(std::move(o));
#endif
}

void Engine::Impl::apply_watched_changes() {
    const std::vector<FileChange> changes = watcher->take();
    if (changes.empty()) return;
    ++filesRevision;
    std::vector<std::string> changed, removedTables;
    for (const FileChange& c : changes) {  // sorted by path
        if (!in_watched_folder(c.path)) continue;
        const auto it = watched.find(c.path);
        if (c.time < 0) {
            if (it == watched.end()) continue;
            if (ends_with(c.path, ".table.json")) removedTables.push_back(c.path);
            watched.erase(it);
        } else if (it == watched.end() || it->second != c.time) {
            watched[c.path] = c.time;
            changed.push_back(c.path);
        }
    }
    apply_hot_reload(changed, std::move(removedTables));
}

void Engine::Impl::poll_hot_reload() {
    const bool assetsOnly = !cfg.hotReload;
    if (assetsOnly && !cfg.hotReloadAssets) return;
    std::map<std::string, std::int64_t> now;
    for (const char* d : kWatchedFolders) {
        if (!fs::is_directory(d)) continue;
        for (const std::string& f : fs::list(d, true)) now[f] = fs::modified_time(f);
    }
    if (!watchSeeded) {
        watched = std::move(now);
        watchSeeded = true;
        return;
    }
    std::vector<std::string> changed;
    for (const auto& [path, t] : now) {
        auto it = watched.find(path);
        if (it == watched.end() || it->second != t) changed.push_back(path);
    }
    std::vector<std::string>
        tableFiles;  // *.table.json files that changed or went away: one read for all of them, after the loop
    for (const auto& [path, t] : watched)
        if (now.find(path) == now.end() && ends_with(path, ".table.json")) tableFiles.push_back(path);
    watched = std::move(now);
    if (!changed.empty() || !tableFiles.empty()) ++filesRevision;
    apply_hot_reload(changed, std::move(tableFiles));
}

void Engine::Impl::apply_hot_reload(const std::vector<std::string>& changed, std::vector<std::string> tableFiles) {
    const bool assetsOnly = !cfg.hotReload;
    for (const std::string& p : changed) {
        if (ends_with(
                p,
                ".table.json")) {  // data tables are read through the commands, so the editor's assets-only mode keeps them too
            tableFiles.push_back(p);
            continue;
        }
        if (reload_asset_file(p)) continue;
        if (assetsOnly) continue;  // scripts, scenes and locales belong to the host
        if (starts_with(p, "locales/") && has_ext(p, {".json"})) {
            if (i18n.enabled()) {
                FA_INFO("hotreload", "String table {} changed on disk, reloading the tables", p);
                reload_localization();
            }
        } else if (has_ext(p, {".js", ".mjs"})) {
            FA_INFO("hotreload", "Reloading script {}", p);
            if (starts_with(p, "tools/"))
                scripts.reload_tools();
            else
                scripts.reload_module(p);
        } else if (p.size() > 11 && ends_with(p, ".scene.json")) {
            if (p == currentScene) {
                FA_INFO("hotreload", "Scene {} changed on disk, reloading", p);
                std::string err;
                load_scene_impl(p, &err, true, 0, true);  // the scene file changed: same scene, same props
            }
        }
    }
    if (!tableFiles.empty() && dataFilesChanged) dataFilesChanged(tableFiles);
}

bool Engine::Impl::reload_asset_file(const std::string& p) {
    if (ends_with(p, ".visemes.json")) {  // a track of a LipSync: read again the next step that asks for it
        visemeTracks.clear();
        return true;
    }
    if (ends_with(p, ".moods.json")) {  // the moods of a Face: read again the next step that asks for them
        moodDocs.clear();
        lastMoodsEntry = nullptr;
        return true;
    }
    if (has_ext(p, {".glb", ".gltf"})) forget_mesh_surface(p);  // the triangles rays are cast against
    if (has_ext(p, {".fageo"})) geoCaches.forget(p);
    if (has_ext(p, {".glb", ".gltf", ".png", ".jpg", ".jpeg", ".tga", ".bmp", ".hdr", ".exr"}))
        physics.forget_reliefs(p);
    if (ends_with(p, ".song.json")) {
        FA_INFO("hotreload", "Song {} changed, the players that play it crossfade to the new version", p);
        audio.reload_song(p);
        return true;
    }
    if (ends_with(p, ".material.json") || ends_with(p, ".lightmap.json") ||
        has_ext(p, {".glsl", ".shader", ".png", ".jpg", ".jpeg", ".tga", ".bmp", ".ktx2", ".ttf", ".otf", ".obj",
                    ".gltf", ".glb", ".cube", ".hdr", ".exr", ".ies", ".fageo"})) {
        // A material, a snippet or a compiled twin (the renderer rebuilds every material using it), a texture, font or model.
        if (renderer) renderer->reload_asset(p);
        return true;
    }
    if (has_ext(p, {".wav", ".ogg", ".mp3", ".qoa"})) {
        audio.reload_clip(p);
        return true;
    }
    return false;
}

// The engine clock of pad rumble: the frame's own duration (real time, not scaled by time.scale: a slow-motion hit-stop does not
// stretch a rumble) runs every pad's request down, at the START of the frame, so a request of one frame is still seen once by
// the hardware layer. The game pausing itself (game.paused = true, time.scale 0) stops every pad at that moment; a request made
// while it stays paused (a menu click) plays on, ending with its seconds.
void Engine::Impl::advance_pad_rumble(double dt) {
    input.advance_rumble(dt);
    cut_pad_rumble_on_pause();
}

// The edge of the game pausing itself: true when the game paused since the last check (then every pad is stopped). Checked at
// the start of a frame (a pause a command or the editor made between frames), after the scripts' onUpdate and after onLateUpdate;
// run_frame stops the pads once more at its end when the frame had the edge, so a script that pauses and rumbles in the same
// frame, in either order and in either callback, does not buzz for one frame: the hardware layer runs after the frame and never
// sees that request.
bool Engine::Impl::cut_pad_rumble_on_pause() {
    const bool userPaused = scripts.user_time_scale() <= 0.0;
    const bool edge = userPaused && !wasUserPaused;
    if (edge) input.stop_all_rumble();
    wasUserPaused = userPaused;
    return edge;
}

EntityInputs Engine::Impl::entity_inputs() {
    if (!netSession || !netSession->routes_input()) return EntityInputs(input);
    return EntityInputs(
        input,
        [](void* session, Entity e, const Input& local) -> const Input& {
            // input_for answers with the local devices themselves, or with another player's; nothing writes through it.
            return static_cast<net::SessionHooks*>(session)->input_for(e, const_cast<Input&>(local));
        },
        netSession.get());
}

void Engine::Impl::run_frame(double dt, int fixedSteps) {
    const jobs::OwnerScope jobScope(&jobOwner);  // the jobs a system or script of this frame queues are this engine's
    const LoadTrace::ReadingFor reading(traceOwner);  // play.auto and the headless runner call this directly
    // A nested frame (a script stepping the game) belongs to the outer one, and so does a frame played again.
    const bool profiled = !inFrame && !resimulating;
    // A client that predicts runs a step more or less now and then, and takes back what the server disagreed with.
    if (profiled && netSession) {
        fixedSteps = netSession->adjust_steps(fixedSteps);
        netSession->frame_starts(dt, fixedSteps);
    }
    if (profiled && rewind) rewind->frame_starts();
    frame_begin(dt, profiled, fixedSteps);
    // A match that runs on every machine decides which steps this frame runs, and each takes with it what a frame
    // otherwise does once (match_step): what is left is to draw.
    if (profiled && netSession && netSession->match_steps(dt, fixedSteps)) {
        frame_present(dt, fixedSteps, profiled);
    } else {
        for (int i = 0; i < fixedSteps; ++i) simulate_step();
        frame_end(dt, fixedSteps, profiled);
    }
    if (profiled && rewind) rewind->frame_ran();
}

// What a frame does before its fixed steps.
void Engine::Impl::frame_begin(double dt, bool profiled, int fixedSteps) {
    if (profiled) Profiler::get().begin_frame();  // no-op unless the profiler is on (fa/core/profiler.h); measures only
    if (profiled)
        scripts.begin_frame();  // so a scene load applied at the end of this frame is told apart (script budget)
    inFrame = true;
    set_log_frame(frame);
    displacement::next_relief_frame();  // what this frame asks for is not dropped while the next one is made
    if (profiled) {
        track_display_refresh(dt);    // the rate a targetMs of 0 follows
        dynamic_resolution_tick(dt);  // before anything draws: a new scale is drawn by this frame
    }
    advance_pad_rumble(dt);
    // OnDemand: debug-draw primitives of undrawn frames are dropped (immediate mode: one frame each), but the last
    // frame's survive until the next frame starts so a screenshot still shows them.
    if (renderStale && renderer) renderer->debug().clear();
    // Store answers and events reach scripts here, before anything else of the frame runs (never in the middle of a call).
    {
        ProfSystemScope prof(ProfSystem::Platform);
        if (profiled) {  // results jobs posted for the main thread (fa/core/jobs.h): this engine's, then the shared ones
            jobOwner.run_main_thread_tasks();
            jobs::run_main_thread_tasks();
        }
    }
    // The engine's own pacing sleeps here (before the input is sampled), or the vendor's Sleep call does; nothing runs while the setting is
    // off. The frame id of the markers below is the count of presents so far plus one. The sleep is waiting, not work: the profiler shows it
    // as its own zone "Latency", outside the Platform system's time.
    if (profiled && renderer) {
        // A zone only while a driver runs: with the setting off nothing sleeps and the profile has no "Latency" line.
        const bool zoned = Profiler::on() && renderer->effective_latency() != render::LatencyDriver::None;
        const double t0 = zoned ? Profiler::now_ms() : 0.0;
        renderer->latency_frame_begin(latency_pacing_hz());
        if (zoned) Profiler::get().add_zone("Latency", Profiler::now_ms() - t0);
    }
    {
        ProfSystemScope prof(ProfSystem::Platform);
        if (!resimulating) {  // a frame played again has its recorded input, and loads are not rewound
            platform.frame();
            if (profiled && renderer) renderer->latency_mark(render::LatencyMarker::InputSample);
            // scene.preload / assets.preload / async scene.load: this frame's share, then their handles hear it
            tick_background_loads();
        }
        // The headset: its frame begins here (a real one waits for the display) and its pose joins the input. A replay
        // and a step played again have theirs already.
        // A headset is asked for the room, and the player for the permission, only by a game that uses it: an enabled
        // RealRoom, game.xr.room() or a listener of the room's events.
        const auto want_room = [&] {
            if (!xrPlay) return;
            bool roomWanted = input.room_wanted();
            for (Entity e : world.entities_with<RealRoom>())
                roomWanted = roomWanted || std::as_const(world).get<RealRoom>(e)->enabled;
            xrPlay->set_room_wanted(roomWanted);
            const Entity origin = xr_active_origin(world);
            const XROrigin* o = origin != kNullEntity ? std::as_const(world).get<XROrigin>(origin) : nullptr;
            // Mixed reality only: in a world of its own a real thing cutting through it would be a fault.
            const bool mixed = o && o->background == XrBackground::Passthrough;
            xrPlay->set_real_wanted(mixed && o->realOcclusion, !o || o->realOcclusionHands,
                                    mixed && o->lightEstimation);
        };
        want_room();  // before the headset's frame, so a simulated room comes with it
        if (!resimulating && !replaying && !xrReplay && (xrPlay || xrStartPending || xrOffPending))
            xr_frame_begin(dt, fixedSteps);
        // A headset shows 72 to 120 frames a second of a simulation at another rate: with one on, what moves is drawn
        // between the last two steps whatever render.interpolation says (only drawing reads it). Head and hands are
        // drawn from the frame's own pose (xr_draw_late).
        world.interp().enabled = project.renderInterpolation || input.xr_tracking().state != xr::SessionState::Off;
        want_room();  // a headset whose session has just started
        xr_update_hold();
        if (profiled && rewind) rewind->frame_input(dt, fixedSteps, false);
        // In a match, a handler that runs here runs on one machine: what it does to the world the others do not do.
        std::uint64_t revision = 0;
        std::size_t entities = 0;
        bool changed = false;
        const auto local_handlers = [&](auto&& dispatch) {
            revision = world.revision();
            entities = world.entity_count();
            dispatch();
            changed = changed || world.revision() != revision || world.entity_count() != entities;
        };
        local_handlers([&] { scripts.dispatch_platform(); });
        if (netSession) netSession->receive();
        // A platform with lobbies may bring an invitation before the game asked it for anything.
        if (!netLobby && (!cfg.invite.empty() || platform.has_service("lobbies"))) (void)net::LobbyClient::of(*self);
        if (netLobby) netLobby->receive();
        // The Back button of this frame: input.onBack handlers, else quit.
        local_handlers([&] { scripts.dispatch_back(); });
        // Pads plugged in or out since the last frame: game.on("gamepadConnected" ...)
        local_handlers([&] { scripts.dispatch_gamepads(); });
        // The headset changed state or was recentred: game.on("xrState" ...)
        local_handlers([&] { scripts.dispatch_xr(); });
        if (changed && netSession && netSession->match_running() && !warnedOutsideStep) {
            warnedOutsideStep = true;
            FA_WARN(
                "net",
                "a handler that runs outside the steps (suspend, focus, back, a gamepad, the answer of a store or a "
                "promise) changed the world during a match: only this machine did, and the match will part. Keep "
                "what it does to entities tagged \"local\", or send it with net.command "
                "(docs/multiplayer/MULTIPLAYER_MATCH.md)");
        }
    }
    if (netSession && netSession->match_running()) return;  // the two below are of each of its steps (match_step)
    // A Spline that shapes a Terrain moved or changed: its modifier applies again (M110). No Terrain without Feature::Terrain.
    if (player_features().has(Feature::Terrain)) terrain_splines_refresh(world);
    // Hit-stop timers run in real time (they are what slows scripts.time_scale() below) and the effects learn the system's
    // "reduce motion" for the actions that start this frame (fa/scene/feel.h).
    feel_begin_frame(world, dt, scripts.system_reduce_motion());
}

// One fixed step of the simulation: the only code that advances the game's state on the fixed clock, so a step played
// again (engine/runtime/src/snapshot.cpp) does what it did the first time.
void Engine::Impl::simulate_step() {
    const float fdt = float(fixedDt);
    {
        // Everything this step reads of the input (scripts' onFixedUpdate and the events they get) answers for the fixed-step
        // view: a press or release reaches exactly one step, however many (0 to 5) a frame runs, and one that arrives in a
        // frame with no step waits for the next (fa/platform/input.h, "TWO VIEWS").
        Input::FixedScope fixedInput(input);
        interp_begin_step(world);  // the pose now is the "before" pose of this step (render interpolation)
        if (netSession) netSession->before_step();
        // The head camera takes the headset's pose first, so everything below (and the scripts) reads it there.
        const bool headsetOn = input.xr_tracking().state != xr::SessionState::Off;
        if (headsetOn) xr_update_hold();
        if (!cfg.editorMode || playWorld) {
            if (headsetOn) xr_apply_head(world, input.xr_tracking());
            xr_apply_tracked(world, input.xr_tracking());  // also once after a session ended: what it lost is lost
            // The player's room as entities, before the physics sync gives them bodies.
            if (player_features().has(Feature::XR)) {
                update_room_entities(world, input.xr_room(), input.xr_tracking(), roomMeshes);
                update_anchor_entities(world, input.xr_anchors(), input.xr_tracking());
            }
        }
        // BoneAttachment: what was attached, let go or spawned since the last step takes its place before anything below reads
        // the world, so a step sees the same whether a frame was drawn before it or not.
        prepare_bone_attachments(world);
        // A SplineMesh edited since the last step: its mesh and colliders now.
        if (player_features().has(Feature::Mesh3D)) {
            update_spline_meshes(world, splineMeshes, false);
            update_level_geometry(world, levelGeometry, true);
        }
        {
            ProfSystemScope prof(ProfSystem::Physics);
            physics.sync(world);  // entities spawned since the last step get bodies before scripts query physics
        }
        bind_pending_skins(
            world);  // skins added since the last step bind at the pose they have now, before the animators move bones
        scripts.dispatch_room();  // pieces of the room that came, changed or went: game.on("roomAdded" ...)
        scripts.dispatch_anchors();
        {
            ProfSystemScope prof(ProfSystem::ScriptsFixedUpdate);
            scripts.fixed_update(fdt);
        }
        // Rule layers (Tilemap.rules): the logic cells the scripts just wrote are dressed now, so this step's physics (which reads the
        // tiles when it starts) collides with the new tiles. A Tilemap without rules costs one test.
        tileRules.update(world);
        // The meshes of every VoxelVolume (the cells the scripts just edited, a document that just loaded): one owner per step, in
        // entity order, so a result never depends on who asked first. The jobs finish in any order; their results are adopted by the
        // next step, in chunk order (fa/scene/voxel_volume.h). The renderer and the physics only build what is still missing.
        if (feature_on(player_features(), Feature::Mesh3D)) update_voxel_volumes(world);
        // time.scale (game.paused = 0) slows or freezes the simulation, not only the scripts.
        const double scale = scripts.time_scale();
        if (scale > 0.0) {
            // BoneAttachment again, for what the scripts just attached or let go: before the bodies move (the bone as the last
            // step posed it), with the Animators it hangs from told to pose this step whatever their rateByDistance says.
            prepare_bone_attachments(world);
            // Entities that follow a Spline (SplineFollower): their next place is set before the bodies move.
            update_spline_followers(world, splines, fixedDt * scale);
            {
                // What floats (Buoyancy): its forces are applied now so that the step below integrates them.
                ProfSystemScope prof(ProfSystem::Physics);
                // A Buoyancy is a Physics3D component: the small player has none, and not the code that floats it.
                if (feature_on(player_features(), Feature::Physics3D)) buoyancy.update(world, physics, fixedDt * scale);
            }
            {
                // The agents of the Crowds walk (fa/runtime/crowd.h); the graphics preset decides which are drawn how.
                ProfSystemScope prof(ProfSystem::Physics);
                if (feature_on(player_features(), Feature::Mesh3D))
                    crowds.update(world, fixedDt * scale, crowd_limits());
            }
            {
                ProfSystemScope prof(ProfSystem::Physics);
                const std::size_t vehicleEvents = world.events().game.size();  // gear changes and landings from here
                // Hands on things (XRGrabber, XRSocket, XRMechanism, XRLocomotion), before the bodies move.
                {
                    XrInteractionContext hands{world, input, physics, float(fixedDt * scale), xrOwnership, {}, {}};
                    hands.mouseRay = [this](Vec3& origin, Vec3& dir) {
                        const Vec2 at = input.mouse_position();
                        if (renderer && renderer->initialized())
                            renderer->screen_ray(at, origin, dir);
                        else if (!cpuCameras.all().empty())
                            cpuCameras.screen_ray(at, origin, dir);
                        else
                            return false;
                        return true;
                    };
                    hands.replaceTracked = [this] {
                        if (input.xr_tracking().state != xr::SessionState::Off)
                            xr_apply_head(world, input.xr_tracking());
                        xr_apply_tracked(world, input.xr_tracking());
                    };
                    hands.stickTaken = {ui.canvas_scrolls("left"), ui.canvas_scrolls("right")};
                    xr_interaction_step(hands);
                }
                // A Ragdoll told to go limp (or back) lets its bodies go before they are stepped.
                if (feature_on(player_features(), Feature::Physics3D)) {
                    ragdoll_apply(world, physics, float(fixedDt * scale));
                    // The Vehicles hand the solver their wheels, and read back what it did with them.
                    vehicles.before_step(world, physics, entity_inputs(), project.surfaces, buoyancy.cache(world),
                                         fixedDt * scale);
                }
                physics.step(world, float(fixedDt * scale));
                if (feature_on(player_features(), Feature::Physics3D)) {
                    vehicles.after_step(world, physics, entity_inputs(), buoyancy.cache(world), fixedDt * scale,
                                        renderer != nullptr);
                    vehiclePresentation.step(world, physics, input, &audio, vehicles.surfaces(), vehicleEvents,
                                             float(fixedDt * scale));
                }
            }
            ProfSystemScope prof(ProfSystem::Animation);
            // Far or off-screen animators rebuild their pose less often (Animator.rateByDistance); the hint is presentation state.
            const render::QualityLimits rates = matchRunning ? render::QualityLimits{} : graphicsLimits;
            update_animation_rates(world, AnimationRateLimits{rates.animationFullRateDistance,
                                                              rates.animationBakedDistance, design_size()});
            update_animators(world,
                             float(fixedDt * scale));  // skeletal animation + its events, before they are dispatched
            if (feature_on(player_features(), Feature::Mesh3D))
                update_geometry_caches(world, geoCaches, float(fixedDt * scale));
            // The motion matchers pick the frame of their database and pose their Animators (and hand their movement to Animator.rootDelta)
            // on top of what update_animators wrote; the root motion below then moves the entities by it.
            if (feature_on(player_features(), Feature::Mesh3D)) update_motion_matchers(world, float(fixedDt * scale));
            // The movement the Animators took from their root bones (Animator.rootMotion) goes to the entities now, in the same step
            // (a character controller stops at walls), before IK and the rest read where the bodies are. A 3D clip needs the 3D player.
            if (feature_on(player_features(), Feature::Mesh3D))
                apply_root_motion(world, physics, float(fixedDt * scale));
            // ---- After the Animator, before drawing ------------------------------------------------------------------
            // The Animator has just written the 2D pose (the fields keyframed clips drive: Transform, Sprite...) and the
            // 3D palettes. Systems that build on the animated pose run HERE, in this order, and nothing else writes the
            // pose after them: IK2D turns its chains so the tip reaches the target, and what it moves is what gets drawn.
            // The renderer (which deforms skinned sprites from the bones), bounds and the next physics step read the
            // result. The order "clips, then IK, then drawing" is the contract in docs/ANIMATION.md, "Bones and IK".
            // Puppet2D adds the offsets of its parameters to the bones the clips just posed, so IK2D and the skin see them.
            // LipSync turns the visemes of a voice into the mouth (morph weights, Puppet2D parameters, sprite frame) on the clip's pose;
            // update_face (moods, blinks, the look) goes right after it, then Puppet2D adds the parameters to the bones. Face writes on
            // top of what the clips and LipSync left: face_begin_step gives those values back first (docs/animation/ANIMATION_FACES.md).
            face_begin_step(world);
            update_lip_sync(world, float(fixedDt * scale), lipSyncHooks);
            sweep_lip_sync_live(*this);  // the taps of live LipSyncs that did not listen in this step go back
            update_face(world, float(fixedDt * scale), faceHooks);
            update_puppets2d(world, float(fixedDt * scale));
            update_ik2d(world, [this](Vec2 from, Vec2 to, std::int32_t mask, Entity ignore) -> std::optional<Vec2> {
                RaycastOptions ro;
                ro.mask = mask;
                ro.ignore = ignore;
                auto hit = physics.raycast2d(world, from, to, ro);
                if (!hit) return std::nullopt;
                return Vec2{hit->point.x, hit->point.y};
            });
            // SpringBones2D swing the Bone2D chains on top of what the clips and IK2D posed (docs/animation/ANIMATION_2D.md,
            // "Spring bones"); the editor's bone tools call update_ik2d alone and never run it.
            update_spring_bones2d(world, float(fixedDt * scale));
            // IK3D rewrites the palettes of the skinned models after their clips (docs/ANIMATION.md, "3D IK"); its foot rays
            // ask the physics world, which has just stepped.
            if (player_features().has(Feature::Mesh3D))
                update_ik3d(world, float(fixedDt * scale),
                            [this](Vec3 origin, Vec3 dir, float maxDistance, std::int32_t mask,
                                   Entity ignore) -> std::optional<GroundHit> {
                                RaycastOptions ro;
                                ro.mask = mask;
                                ro.ignore = ignore;
                                auto hit = physics.raycast3d(world, origin, dir, maxDistance, ro);
                                if (!hit) return std::nullopt;
                                return GroundHit{hit->point, hit->normal};
                            });
            // Ragdolls pose their models from their bodies, and get up (docs/animation/ANIMATION_RAGDOLL.md).
            if (feature_on(player_features(), Feature::Physics3D))
                ragdoll_update(world, physics, float(fixedDt * scale));
            // The eye bones of a Face turn towards its look target on top of the clip and IK3D (docs/animation/ANIMATION_FACES.md).
            if (player_features().has(Feature::Mesh3D)) update_face_eyes(world, float(fixedDt * scale));
            // Twist bones, eyes and helpers follow their source bones once the arm is solved and before anything hangs from
            // them swings (docs/animation/ANIMATION_3D_CONSTRAINTS.md).
            // The hands of a headset's player (XRHand) take the tracked joints over their clips, and their twist bones follow.
            if (player_features().has(Feature::Mesh3D)) xr_pose_hands(world, input.xr_tracking());
            if (player_features().has(Feature::Mesh3D)) update_bone_constraints(world);
            // SpringBones swing the chains of the model on top of what the clip and IK3D posed (docs/animation/ANIMATION_3D.md,
            // "Spring bones"): the last writer of the 3D palettes.
            if (player_features().has(Feature::Mesh3D)) update_spring_bones(world, float(fixedDt * scale));
            // The poses are final: what hangs from a bone moves there (docs/animation/ANIMATION_3D_ATTACH.md).
            update_bone_attachments(world);
        } else {
            physics.skip_step();  // what scripts move meanwhile is not a velocity of the bodies on bones
            // The player's hands move in a paused game too.
            if (player_features().has(Feature::Mesh3D)) xr_pose_hands(world, input.xr_tracking());
        }
        {
            // Videos follow the game clock: they stop with time.scale 0, and a play / pause / seek a script made still applies.
            ProfSystemScope prof(ProfSystem::Animation);
            if (player_features().has(Feature::Video)) update_videos(world, float(fixedDt * scale));
        }
        feel_fixed_update(
            world, fixedDt * scale);  // knockback of entities without a physics body (the game clock WITH hit-stop)
        {
            // Effect documents (vfx.play, Vfx components) follow the game clock like videos: they wait at time.scale 0. The sounds and
            // commands a part fires go through the audio mixer and the command registry like any other call.
            ProfSystemScope prof(ProfSystem::Animation);
            update_vfx(world, float(fixedDt * scale), vfxHost);
        }
        {
            // The SpriteAnimators (clip time, frame, frame events, clipEnded, Sprite.region) and the particles (emission, motion,
            // deaths, autoDestroy) follow the game clock too. They live in fa_scene, not in the renderer: a game with no graphics
            // (--no-graphics, no EGL) steps them exactly like one with a window. Before the events below are dispatched, so what
            // a frame event or clipEnded sends reaches the scripts in this same step.
            ProfSystemScope prof(ProfSystem::Animation);
            update_sprite_animators(world, float(fixedDt * scale));
            // The layers of a CharacterAppearance (docs/animation/ANIMATION_KITS.md, "At runtime") take the clip frame the animators
            // chose just now, so what is drawn after this step never mixes frames.
            update_character_appearance(world, &characterAppearance, false);
            world.particles().update(world, float(fixedDt * scale));
            // The timed reveal of world-space Text (Text.revealSpeed) runs on the game clock; its events reach the scripts below.
            update_text_reveal(world, float(fixedDt * scale), RenderSpace::World);
        }
        {
            // Timelines (Timeline components, timeline.play) follow the game clock too. They run after every system that animates a
            // field (the animators, the effects, the sprite animators and the particles), so a track wins over a clip that animates
            // the same field, and before the events are dispatched, so the "timeline.ended" and the events a timeline sends reach the
            // scripts in this same step. Their cards and fades are entities the renderer draws like any other.
            ProfSystemScope prof(ProfSystem::Animation);
            update_timeline(world, float(fixedDt * scale), timelineHost);
        }
        {
            // The time of day (a TimeOfDay component, docs/OUTDOORS.md): the clock follows the game clock, then the sun and moon
            // entities and the sky settings take the hour. Before the events are dispatched, so timeOfDay.hour, .sunrise and
            // .sunset reach the scripts in this same step.
            update_time_of_day(world, float(fixedDt * scale));
            // The weather (a Weather component) blends its states over what the time of day wrote.
            const std::size_t eventsBefore = world.events().game.size();
            update_weather(world, float(fixedDt * scale));
            // What falls (a particle emitter that follows the camera) and the rays of its cover map, see fa/scene/precipitation.h.
            update_precipitation(world, design_size());
            update_weather_cover(world, physics);
            // The prints of the entities with Footprints in snow, mud and wet ground (docs/outdoors/OUTDOORS_WEATHER.md, "Footprints").
            update_footprints(world, physics, footprints, float(fixedDt * scale));
            // Its sound (the looping beds and the thunder of this step's flashes), see fa/runtime/weather_audio.h.
            // The real step time: the mixer fades in real time, so a bed fades out and stops also at time.scale 0.
            weatherAudio.update(world, audio, float(fixedDt));
            weatherAudio.play_thunder(world, audio, eventsBefore);
        }
        // Dialogues (DialogueRunner components, dialogue.start) move only when the game calls them; this starts the autostart ones and
        // shows again the line a loaded scene was saved on, before the events are dispatched.
        update_dialogue(world, dialogueHost);
        // The FollowCamera entities, once their targets have moved (docs/VEHICLES_CAMERA.md).
        if (feature_on(player_features(), Feature::Mesh3D))
            update_follow_cameras(world, physics, entity_inputs(), float(fixedDt * scale));
        // Floating origin: the end of the fixed step is where the origin may move, after everything that moves things ran and
        // before the events are dispatched, so a script hears `originShifted` in the step that rebased.
        if (player_features().has(Feature::Terrain)) auto_rebase_origin();
        if (player_features().has(Feature::Terrain) && streamer)
            streamer
                ->update();  // the cells to load and unload around the StreamingAnchors, from where they are after the rebase
        {
            ProfSystemScope prof(ProfSystem::ScriptsEvents);
            scripts.dispatch_events();
        }
        world.advance_clock(fixedDt);
        if (netSession) netSession->after_step();
        input.end_fixed_step();  // what this step saw is taken: the next one gets only what arrives from now on
        ++fixedStep;
    }
}

// What a frame does after its fixed steps: the UI, onUpdate, audio, onLateUpdate, drawing and the end of the frame.
void Engine::Impl::frame_end(double dt, int fixedSteps, bool profiled) {
    // Render interpolation: the poses the steps left are the "after" poses; this frame is drawn interpAlpha of the way there.
    interp_update(world, interpAlpha, fixedSteps > 0);
    frame_game(dt);
    frame_present(dt, fixedSteps, profiled);
}

// A step of a match that runs on every machine: a fixed step and, with its time, what a frame does besides drawing, so
// that nothing of the game depends on how many frames a machine draws or how long they take.
void Engine::Impl::match_step() {
    if (player_features().has(Feature::Terrain)) terrain_splines_refresh(world);
    // What the step asks of a camera (the pointer in the world) is answered by the cameras as they are now, at the design
    // size: not by the last picture this machine drew, at the size of its window.
    CameraTarget view = camera_target();
    view.width = view.designWidth;
    view.height = view.designHeight;
    view.expand = false;
    cpuCameras.refresh(world, view);
    // The reduce motion of one player's system would shorten a hit-stop on that machine only.
    feel_begin_frame(world, fixedDt, false);
    simulate_step();
    interp_update(world, 1.0f, true);
    frame_game(fixedDt);
    world.flush();
}

// The part of a frame that changes the game.
void Engine::Impl::frame_game(double dt) {
    // The UI reads this frame's input and sends its events, which scripts get right away. Real time: it works at time.scale 0.
    {
        ProfSystemScope prof(ProfSystem::Ui);
        // Text a plugin's platform keyboard returned (api->submit_text), for the field that took it.
        for (const std::string& typed : plugin_take_submitted_text()) ui.submit_text(world, typed);
        ui.set_canvas_pointers(xr_canvas_pointers(world, input, physics, ui, float(dt)));
        UiKeyboardContext keys;
        keys.mode = project.uiVirtualKeyboard == "always"    ? UiKeyboardMode::Always
                    : project.uiVirtualKeyboard == "gamepad" ? UiKeyboardMode::Gamepad
                    : project.uiVirtualKeyboard == "off"     ? UiKeyboardMode::Off
                                                             : UiKeyboardMode::Headset;
        if (const xr::Tracking& t = input.xr_tracking(); t.state != xr::SessionState::Off && t.head.orientationValid)
            keys.head = xr_world_from_tracking(world, t) * Mat4::translate(t.head.position) *
                        Mat4::from_quat(t.head.orientation);
        keys.layout = [](std::string_view name) -> std::optional<std::string> {
            const std::string path = "keyboards/" + std::string(name) + ".json";
            if (!fs::exists(path)) return std::nullopt;
            if (fs::file_size(path) > 65536) return std::string();  // no layout is that big: said as a broken one
            Result<std::string> text = fs::read_text(path);
            if (!text.ok()) return std::nullopt;
            return std::move(text.value());
        };
        keys.layouts = [] {
            std::vector<std::string> names;
            for (const std::string& path : fs::list("keyboards", false, ".json"))
                names.push_back(path.substr(10, path.size() - 15));  // keyboards/<name>.json
            return names;
        };
        ui.set_keyboard_context(std::move(keys));
        ui.update(world, input, design_size(), float(dt), measure());
        // The timed reveal of screen-space Text (Text.revealSpeed) runs on the frame time like the UI: a dialogue box keeps
        // typing at time.scale 0. Its events are dispatched with the UI's just below.
        update_text_reveal(world, float(dt), RenderSpace::Screen);
    }
    {
        ProfSystemScope prof(ProfSystem::ScriptsEvents);
        scripts.dispatch_events();
    }
    {
        ProfSystemScope prof(ProfSystem::ScriptsUpdate);
        scripts.update(float(dt));
    }
    const bool pausedInUpdate =
        cut_pad_rumble_on_pause();  // a script that paused this frame: its rumble of the frame is cut too
    {
        ProfSystemScope prof(ProfSystem::Audio);
        if (feature_on(player_features(), Feature::Physics3D))
            vehiclePresentation.frame(&audio, scripts.user_time_scale() <= 0.0);
        audio.update(world, float(dt));
        if (!windowed || !cfg.audioDevice) audio.advance_null_device(dt);
    }
    {
        ProfSystemScope prof(ProfSystem::ScriptsLateUpdate);
        scripts.late_update(float(dt));
        scripts
            .settle_activation();  // panels shown or hidden this frame: onStart / onEnable / onDisable before drawing
    }
    // Paused in onLateUpdate (after a rumble of onUpdate), or paused in onUpdate and rumbled in onLateUpdate (a behaviour that
    // runs while paused): the pads stop again, so the hardware layer never sees a request of the frame that paused the game.
    if (cut_pad_rumble_on_pause() || pausedInUpdate) input.stop_all_rumble();
    {
        ProfSystemScope prof(ProfSystem::Localization);
        apply_localization();  // keys of entities scripts spawned or edited this frame
    }
    // Shake, flash and squash follow real time times the player's time.scale: they keep moving through a hit-stop. Before
    // drawing, so the poses the renderer reads belong to this frame. The lifetimes of spawned effects run on the game clock
    // (`time_scale()`: a hit-stop or a pause holds them).
    feel_update(world, dt * scripts.user_time_scale(), dt * scripts.time_scale());
}

// The end of a frame: drawn, and its bookkeeping.
void Engine::Impl::frame_present(double dt, int fixedSteps, bool profiled) {
    interp_update(world, interpAlpha, false);  // what scripts moved since the steps is drawn where it is, not blended
    if (netSession && !resimulating) netSession->frame_ran(dt);  // what a correction moved is drawn fading to its place
    if (profiled && renderer) renderer->latency_mark(render::LatencyMarker::SimulationEnd);
    render(dt);
    {
        ProfSystemScope prof(ProfSystem::EndOfFrame);
        end_of_frame(dt);
    }
    if (profiled) scripts.end_frame(frame, dt);  // the script time of this frame against runtime.scriptFrameBudgetMs
    ++frame;
    if (recorder.recording() && !resimulating) {
        recorder.timing(frame, dt, fixedSteps, fixedDt);  // [dt, steps] of the frame that just ran
        if (scoreRecording && recorder.frame_count() > kScoreMaxFrames) {
            recorder
                .stop();  // too long to prove by replay (the proof submit says so); the memory of a long session is bounded
            scoreRecordingOverflow = true;
        }
    }
    inFrame = false;
    // The headset's controllers follow what the game asked for this frame; a replayed past frame vibrates nothing.
    const std::vector<HapticRequest> haptics = input.take_haptics();
    const std::vector<anchors::Request> anchorRequests = input.take_anchor_requests();
    if (xrPlay && !resimulating) {
        xrPlay->anchor_requests(anchorRequests);
        xrPlay->frame_end(haptics);
        xr_after_runtime();
    }
    if (profiled && renderer && Profiler::on())
        Profiler::get().set_latency_ms(
            renderer->take_latency_ms());  // this frame's input-to-present (M78), -1 when none
    if (profiled) {
        jobs::end_frame(&jobOwner);  // with 0 workers the jobs nobody waited for run here; closes the job statistics
        Profiler::get().end_frame();
    }
    if (profiled && loadTrace) loadTrace->frame_ended();
    if (profiled && !firstGameFrameMarked) {  // the first frame the game ran, whoever drives it
        firstGameFrameMarked = true;
        startup.mark(StartupTimeline::Mark::FirstGameFrame);
    }
}

void Engine::Impl::end_of_frame(double dt, bool simulated) {
    ++endedFrames;
    world.flush();
    apply_scene_change();
    if (!resimulating) watchTimer += dt;
    const bool mayReload = !resimulating && !(netSession && netSession->match_running());
    if (watcher && !fs::overlay_active()) {
        if (mayReload && watcher->pending()) apply_watched_changes();
    } else if (watchTimer >= 0.25 && mayReload) {
        watchTimer = 0.0;
        poll_hot_reload();
    }
    // Edges belong to the next SIMULATED frame: a paused redraw must not eat a press injected since the last one.
    if (simulated && netSession) netSession->input_frame_ended();
    if (simulated)
        input.begin_frame();
    else
        input.discard_idle_motion();
}

// ---------------------------------------------------------------- Engine --
Engine::Engine() : impl_(std::make_unique<Impl>()) { impl_->self = this; }
Engine::~Engine() { shutdown(); }

bool Engine::init(const EngineConfig& config, const GfxEnvironment* gfx, std::string* error) {
    const LoadTrace::ReadingFor reading(
        impl_->traceOwner);  // what this engine reads is its load trace's (fa/core/load_trace.h)
    impl_->logSeqAtInit = log_last_seq();
    Impl& I = *impl_;
    I.startup.mark(StartupTimeline::Mark::InitBegin);
    // Only what THIS call started is undone: a second init of a running engine fails and leaves the pool running.
    bool startedHere = false;
    std::optional<jobs::OwnerScope> jobScope;
    auto fail = [&](const std::string& msg, bool log = true) {
        if (log) FA_ERROR("engine", "{}", msg);
        if (error) *error = msg;
        plugin_game_ended();  // plugins may be installed already: read_project_json must stop answering for this game
        if (startedHere) {    // init failed after the pool started: its jobs end, then its reference goes back
            if (I.loader) I.loader->stop(nullptr);
            if (auto w = I.jobOwner.wait(); !w) FA_ERROR("engine", "{}", w.error().to_string());
            I.streamer.reset();
            I.loader.reset();
            I.jobOwner.close();
            jobScope.reset();
            startedHere = false;
            I.jobsStarted = false;
            jobs::stop();
        }
        return false;
    };
    if (I.initialized) return fail("Engine::init called twice");
    I.cfg = config;
    ensure_builtin_components();

    // Project root + project file.
    std::string dir = config.projectDir;
    if (!dir.empty()) {
        std::error_code ec;
        stdfs::path abs =
            stdfs::absolute(fs::path_from_utf8(dir), ec).lexically_normal();  // UTF-8 (ANSI text still works)
        if (abs.has_filename() == false && abs.has_parent_path()) abs = abs.parent_path();
        dir = fs::path_to_utf8(abs);  // UTF-8 from here on: the plugin loader and the trust check read it so
        fs::set_project_root(abs);
    }
    if (config.traceLoads)
        I.loadTrace = std::make_unique<LoadTrace>(I.traceOwner);  // reads are recorded relative to the root set above
    clear_vfx_cache();  // the effect documents are cached by project-relative path: another project (or root) has other files by that name
    auto proj = load_project(dir);
    if (!proj.ok()) return fail(proj.error().to_string());
    I.project = proj.value();
    {
        // The GPU backend: EngineConfig, then FA_GPU_BACKEND, then the stored choice of graphics.backend, then
        // factoria.json render.backend, then auto (M77-P9a, P9e2).
        std::string storedWarning;
        GpuBackendInputs gin = make_gpu_backend_inputs(config.gpuBackend, !config.memoryStorage, config.gpuBackendAuto,
                                                       I.project.renderBackend, &storedWarning);
        if (!storedWarning.empty()) I.startupProblems.push_back("graphics: " + storedWarning);
        I.gpuStoreInMemory = config.memoryStorage;
        I.gpuStoredBackend = gin.user;
        I.gpuBackendAuto = config.gpuBackendAuto;
        auto chosen = choose_gpu_backend(gin);
        if (!chosen) return fail(chosen.error().to_string());
        I.gpuChoice = chosen.value();
        for (const std::string& w : I.gpuChoice.warnings) {
            FA_WARN("engine", "{}", w);
            I.startupProblems.push_back("graphics: " + w);
        }
    }
    {
        // The job pool (fa/core/jobs.h): EngineConfig, then FA_JOB_THREADS, then factoria.json runtime.jobThreads, then auto.
        jobs::Settings threads = jobs::Settings::automatic();
        I.jobThreadsSource = "default";
        if (!config.jobThreads.empty()) {
            auto r = jobs::parse_settings_text(config.jobThreads, "EngineConfig.jobThreads");
            if (!r) return fail(r.error().to_string());
            threads = r.value();
            I.jobThreadsSource = "EngineConfig";
        } else if (const char* env = std::getenv("FA_JOB_THREADS"); env && *env) {
            auto r = jobs::parse_settings_text(env, "the FA_JOB_THREADS environment variable");
            if (r) {
                threads = r.value();
                I.jobThreadsSource = "FA_JOB_THREADS";
            } else {
                FA_WARN("engine", "{}; using the project setting", r.error().to_string());
                I.startupProblems.push_back("jobs: " + r.error().to_string());
            }
        }
        if (I.jobThreadsSource == "default" && I.project.jobThreadsSet) {
            threads = I.project.jobThreads;
            I.jobThreadsSource = std::string(kProjectFileName);
        }
        if (auto r = jobs::start(threads); !r) return fail(r.error().to_string());
        startedHere = true;
        I.jobsStarted = true;
        jobScope.emplace(&I.jobOwner);  // what init queues (a first scene's loads) belongs to this engine
        I.commands.set_job_owner(&I.jobOwner);
        // Background loading: its IO thread runs only when the pool has worker threads (fa/core/background_io.h).
        I.loader = std::make_unique<BackgroundLoader>(&I.jobOwner, I.traceOwner);
        if (player_features().has(Feature::Terrain))
            I.streamer =
                std::make_unique<WorldStreamer>(I.world, *I.loader);  // the cells of a StreamedWorld (world_streamer.h)
        else if (I.project.floatingOrigin.enabled) {
            // The rebase belongs to the Terrain feature (run_frame skips it): say so, instead of a setting that does nothing.
            const std::string problem =
                "world.floatingOrigin: floating origin is not in this player (this player's profile has no " +
                std::string(FeatureSet::doc(Feature::Terrain)) +
                "), so factoria.json \"enabled\": true does nothing here. Export with the full web player (platform "
                "web) "
                "or set it to false.";
            FA_WARN("engine", "{}", problem);
            I.startupProblems.push_back(problem);
        }
    }
    // Screenshots the engine named itself (game.screenshot without a path) pile up over a long session: drop the old ones.
    if (!dir.empty()) prune_screenshots(fs::path_from_utf8(dir));
    I.projectMtime = fs::modified_time(kProjectFileName);
    I.paused = config.editorMode;
    {
        auto date = parse_calendar_date(
            config.date.empty() ? std::string_view(kDefaultDate) : std::string_view(config.date), "the date");
        if (!date.ok()) return fail(date.error().to_string());
        date->utcOffsetMinutes = config.dateUtcOffsetMinutes;
        I.scripts.set_start_date(date.value());
    }
    I.windowed = gfx != nullptr && !config.headless;
    if (I.windowed && !config.editorMode) {
        I.appWindow = std::make_unique<AppWindowControl>();
        I.clipboard.use_system(true);
        speech().set_backend_factory(make_system_speech_backend);  // headless runs, tests and the editor only record
    }
    I.ui.set_clipboard(&I.clipboard);  // a TextField's Ctrl+V / Ctrl+C
    I.ui.set_i18n(&I.i18n);            // a tooltip's locale keys
    // Where a world-space Interactable is on the screen: the renderer's camera for the pointer (perspective and viewports included),
    // the scene's orthographic cameras when there is no renderer.
    I.ui.set_world_projection([&I](Vec3 p, const Vec2* pointer) {
        Renderer* r = I.matchViewDepth > 0 ? nullptr : I.renderer.get();
        if (r && r->initialized() && !r->cameras().empty()) {
            const Entity cam = pointer ? r->camera_at(*pointer) : kNullEntity;
            return r->world_to_screen(p, cam != kNullEntity && I.world.alive(cam) ? cam : kNullEntity);
        }
        if (!r && !I.cpuCameras.cameras()
                       .empty()) {  // no renderer: the very maths of its camera (fa/scene/camera_geometry.h)
            const Entity cam = pointer ? I.cpuCameras.camera_at(*pointer) : kNullEntity;
            return I.cpuCameras.world_to_screen(p, cam != kNullEntity && I.world.alive(cam) ? cam : kNullEntity);
        }
        return ortho_view(I.world, I.design_size(), kNullEntity, pointer).to_screen(p);
    });

    // The culling mask (Camera.showTags / hideTags) of the camera that draws at the pointer: a world-space Interactable it does not draw
    // takes no pointer through it.
    I.ui.set_world_mask([&I](const Vec2* pointer) {
        Renderer* r = I.matchViewDepth > 0 ? nullptr : I.renderer.get();
        Entity cam;
        if (r && r->initialized() && !r->cameras().empty()) {
            cam = pointer ? r->camera_at(*pointer) : r->cameras().front();
        } else if (!r && !I.cpuCameras.cameras().empty()) {
            cam = pointer ? I.cpuCameras.camera_at(*pointer) : I.cpuCameras.cameras().front();
        } else if (pointer) {
            cam = camera_containing(I.world, I.design_size(), *pointer);
        } else {
            const std::vector<Entity> cams = rendering_cameras(I.world);
            if (!cams.empty()) cam = cams.front();
        }
        return CameraMask::of(I.world, cam);
    });

    // Over a bar of the low-resolution picture (hud "native") nothing of the world is under the pointer (the projection itself stays the
    // plain extrapolated one: a drag that began on the picture keeps following the pointer).
    I.ui.set_world_blocked([&I](const Vec2* pointer) {
        Renderer* r = I.matchViewDepth > 0 ? nullptr : I.renderer.get();
        return pointer && r && r->initialized() && !r->cameras().empty() && !r->design_to_view(*pointer);
    });
    // The mouse on a panel in the world (WorldCanvas): the ray of the camera that draws under it, and how far along it
    // something solid stands.
    I.ui.set_canvas_ray([&I](Vec2 screen) -> std::optional<UiCanvasRay> {
        Renderer* r = I.renderer.get();
        UiCanvasRay ray;
        if (r && r->initialized() && !r->cameras().empty()) {
            if (!r->design_to_view(screen)) return std::nullopt;  // a bar of the low-resolution picture
            r->screen_ray(screen, ray.origin, ray.direction, r->camera_at(screen));
        } else if (!r && !I.cpuCameras.all().empty()) {
            I.cpuCameras.screen_ray(screen, ray.origin, ray.direction, I.cpuCameras.camera_at(screen));
        } else {
            return std::nullopt;
        }
        if (const auto hit = I.physics.raycast3d(I.world, ray.origin, ray.direction, 1000.0f))
            ray.blockedAt = hit->distance;
        return ray;
    });
    I.ui.set_surface_pointer(make_ui_surface_pointer(I));  // the pointer through a render target shown on a mesh
    I.ui.set_page_aim(make_ui_page_aim(I));  // ...and the way back: where to click a widget only such a mesh shows

    // World + input.
    I.world.rng().reseed(config.seed);
    I.world.feel()
        .reduceMotionSetting
        .reset();  // the player's feel choices belong to a run: an engine starts following the system
    I.world.feel().reducedEffectsSetting.reset();
    I.apply_project_settings();
    I.setup_localization();
    // The fonts of the start language, for the CPU measurer of a run with no renderer (the renderer gets them below).
    I.apply_fallback_fonts();

    // "xr": {"start"}: a game with a window (never the editor's) looks for a headset at its first frame. Known before
    // the graphics, whose device goes on the headset's GPU. So is a replay, which asks no headset for anything.
    I.xrReplay = config.replayHeadset;
    I.xrStartPending = I.project.xr.start != "off" && player_features().has(Feature::XR) && !config.editorMode &&
                       (I.windowed || config.xrWithoutWindow);

    // Graphics.
    if (config.graphics) {
        RendererDesc rd;
        rd.designWidth = config.width > 0 ? config.width : I.project.width;
        rd.designHeight = config.height > 0 ? config.height : I.project.height;
        rd.headless = !I.windowed;
        rd.adoptContext = I.windowed && config.adoptGraphicsContext;
        rd.backend = I.gpuChoice.backend;
        rd.asyncCompute = I.project.renderAsyncCompute;
        rd.multiThreadRecording = I.project.renderMultiThreadRecording;
        // Frame generation owns the swapchain (a provider hooks its creation), so the renderer is told at its start; only a game window has one.
        rd.frameGeneration = I.windowed && !config.editorMode && I.frameGeneration.mode != render::FrameGenMode::Off;
        rd.frameGenerationMode = I.frameGeneration.mode;
        // Ray Reconstruction's plugin is loaded only for a game that can draw with DLSS (mode "dlss", or "auto" where it picks DLSS).
        // A project that asked for it under another mode is told which setting to change (rayReconstructionNeedsMode).
        rd.rayReconstruction = player_features().has(Feature::Upscalers) && I.project.upscaler.rayReconstruction &&
                               render::upscaler_mode_may_use_dlss(I.project.upscaler.mode);
        rd.rayReconstructionNeedsMode =
            player_features().has(Feature::Upscalers) && I.project.upscaler.rayReconstruction && !rd.rayReconstruction;
        std::string gerr;
        bool ok = false;
        // One start of the renderer on `backend` ("" = it started). D3D12 and Vulkan in a window claim the native
        // window first (the platform's swapchain goes: one per window) and give it back when they fail, so the fallback
        // below makes the platform's again (ARCHITECTURE_RENDERING_GPU.md, "Who presents into the window").
        const bool appWindow = I.windowed && !config.editorMode && app_native_window().window != nullptr;
        // The claimed window goes back to the platform. When sokol_app's OpenGL surface cannot come back on it (the
        // driver refused), `why` says so too: the fallback reason shows it, and the OpenGL frames that follow show
        // nothing.
        auto release_window = [&](std::string& why) {
            if (!I.windowClaimed) return;
            std::string back;
            if (!app_release_native_window(&back))
                why += " (and the window's OpenGL surface could not come back on it: " + back + ")";
            I.windowClaimed = false;
        };
        bool headsetDeviceFailed = false;  // the last start: a device of its own, made for a headset, was not made
        auto start_once = [&](GpuBackend backend) -> std::string {
            headsetDeviceFailed = false;
            RendererDesc d = rd;
            d.backend = backend;
            I.xr_prepare(backend, d);  // before any device is made, the window's D3D11 included
            GfxEnvironment env = I.windowed ? *gfx : I.gpu->environment();
            if (I.windowed && !gpu_backend_on_context(backend)) {
                if (config.editorMode)
                    return std::string("the editor draws the game into its own view with the ") +
                           Renderer::backend_name() + " backend; " + gpu_backend_name(backend) +
                           " draws into a game window (factoria run) or headless";
                const bool windowCannot = !app_native_window().busy.empty();
                auto claim = app_claim_native_window(gpu_backend_name(backend));
                // A window that cannot take the swapchain at all (busy: a Linux EGL build) is said so: the player that
                // hands over passes the reason on, and its warning must not promise a driver brings Vulkan back.
                if (!claim)
                    return windowCannot ? gpu_window_path_reason(gpu_backend_name(backend), claim.error().to_string())
                                        : claim.error().to_string();
                d.nativeWindow.window = claim->window;
                d.nativeWindow.display = claim->display;
                d.nativeWindow.width = app_framebuffer_width();
                d.nativeWindow.height = app_framebuffer_height();
                d.vsync = app_vsync();
                d.adoptContext = false;   // a device of its own: no sokol context to adopt
                env = app_gfx_formats();  // the window's formats, no device: D3D12 and Vulkan make their own
                I.windowClaimed = true;
            } else if (appWindow && !gfx_device_active()) {
                // The sokol backend in a game window whose context the runner left closed (it asked for D3D12 or
                // Vulkan): the platform's swapchain is made now (Windows: the D3D11 presenter).
                env = app_gfx_environment();
            }
            // Tests: a forced failure after the claim, so the fallback goes through its release too.
            if (config.gpuStartFault)
                if (std::string fault = config.gpuStartFault(backend); !fault.empty()) {
                    release_window(fault);
                    return fault;
                }
            I.renderer = std::make_unique<Renderer>();
            std::string why;
            if (I.renderer->init(d, env, &why)) {
                // Android: the window goes when the app is in the background and a new one comes back; the renderer
                // destroys its swapchain and makes it again on the new one (app.h, app_set_native_window_listener).
                // Cleared before the renderer goes (shutdown, app_release_native_window).
                if (I.windowClaimed) {
                    Renderer* renderer = I.renderer.get();
                    app_set_native_window_listener([renderer](const void* w) { renderer->set_native_window(w); });
                }
                if (I.xrGraphics) I.xrGraphics->attach(I.renderer.get());
                return "";
            }
            I.renderer->shutdown();
            I.renderer.reset();
            I.xr_release_images();
            headsetDeviceFailed = d.gpuAdapter && !gpu_backend_on_context(backend);
            if (why.empty()) why = "Renderer::init failed";
            release_window(why);  // the renderer destroyed its swapchain: the window is free again
            return why;
        };
        // What the headset's runtime asks of a D3D12 or Vulkan device may be more than it can give: the same backend
        // starts once more without the headset, unless the game needs one.
        auto start = [&](GpuBackend backend) -> std::string {
            const std::string why = start_once(backend);
            if (why.empty() || !headsetDeviceFailed || I.project.xr.start == "required") return why;
            I.xrStartPending = false;
            if (!start_once(backend).empty()) {
                I.xrStartPending = true;  // it is not the headset: the fallback backend may still draw into it
                return why;
            }
            const std::string left = std::string("the headset is left out, and the game runs without it: the ") +
                                     gpu_backend_name(backend) + " device could not be made for it (" + why + ")";
            FA_WARN("xr", "{}", left);
            I.startupProblems.push_back("xr: " + left);
            return "";
        };
        if (const char* why = Renderer::context_refusal()) {
            // Before making a headless context: it would take the thread from the one the other engine draws with.
            gerr = why;
        } else if (!I.windowed) {
            I.gpu = std::make_unique<HeadlessGpu>();
            ok = I.gpu->init(&gerr);
        } else {
            ok = true;
        }
        if (ok) {
            // A window, a backend of its own that failed: the host may start another player first (the Vulkan player of
            // Linux and Android, P9e2; it returns when it did not), then the in-process fallback runs.
            GpuBackendFailed failed;
            if (I.windowed && config.gpuBackendFailed)
                failed = [&](const std::string& why) { config.gpuBackendFailed(gpu_backend_name(rd.backend), why); };
            const GpuBackendStartResult started =
                start_gpu_backend(rd.backend, start, Renderer::backend_name(), I.windowed, failed);
            ok = started.ok;
            gerr = started.error;
            I.gpuFallbackReason = started.fallbackReason;
            if (!started.warning.empty()) {
                FA_WARN("engine", "{}", started.warning);
                I.startupProblems.push_back("graphics: " + started.warning);
            }
        }
        if (!ok) {
            std::string msg =
                "Graphics unavailable (" + gerr + "); running with graphics=false: no rendering or screenshots.";
            FA_WARN("engine", "{}", msg);
            I.startupProblems.push_back(msg);
            I.xr_release_images();
            if (I.renderer) I.renderer->shutdown();
            I.renderer.reset();
            if (I.gpu) I.gpu->shutdown();
            I.gpu.reset();
            // The CPU measurer takes over; it was not kept in step while a renderer was.
            I.cpuText.set_text_scale(I.self->text_scale());
            I.cpuText.set_ui_scale(I.world.ui_scale());
        } else {
            if (config.shaderCompiler)
                I.renderer->set_shader_compiler(config.shaderCompiler);  // before any scene loads
            I.renderer->set_import_limits(I.project.importLimits);       // before any texture or model loads
            I.renderer->set_texture_streaming(I.project.textureStreaming, I.project.uploadBudgetMB);  // the same
            I.renderer->set_ui_scale(I.world.ui_scale());  // the project's, applied before the renderer existed
            I.renderer->set_upscaler(I.self->upscaler());  // the same: apply_project_settings ran before the renderer
            I.renderer->set_ray_tracing(I.rayTracing);     // the same
            I.renderer->set_path_tracer(I.pathTracer);     // the same
            I.renderer->set_gpu_driven(I.project.renderGpuDriven);  // needs the assets: set after init
            I.renderer->set_mesh_clusters(I.project.renderMeshClusters, I.project.renderMeshClusterError,
                                          I.project.renderMeshClusterRayDetail);
            I.renderer->set_mesh_cluster_budget(I.project.renderMeshClusterBudget);
            I.renderer->set_displacement_limits(std::uint64_t(I.project.renderDisplacementTriangles),
                                                std::uint64_t(I.project.renderDisplacementFallbackTriangles));
            I.renderer->set_cluster_visibility(I.project.renderClusterVisibility);
            // A game in a window never waits for a geometry cache's frame; everything else gets the exact one.
            I.renderer->set_geometry_cache_wait(!I.windowed || I.cfg.editorMode);
            I.renderer->set_shader_compile_wait(
                !I.windowed);  // no frame of a window, the editor's neither, waits for one
            // The low-latency setting: a window the game draws into only (the editor's own loop and a headless run have no display to pace).
            if (I.windowed && !config.editorMode) I.renderer->set_latency(I.latency);
            if (I.windowed && !config.editorMode) I.renderer->set_frame_generation(I.frameGeneration);
            // The project's dynamic resolution: the renderer's GPU timing and the render scale (the project's quality
            // draws below the window's size from the first frame).
            I.sync_dynamic_resolution();
            I.apply_graphics_quality();  // and so did the project's graphics preset
            I.apply_fallback_fonts();    // the renderer did not exist when the start language was chosen
            I.renderer->set_rich_text_style(I.richStyle);  // nor when the project settings were read
            FA_INFO("engine", "Graphics: {}",
                    I.gpu ? I.gpu->description()
                          : std::format("window {}x{} px (dpi scale {})", app_framebuffer_width(),
                                        app_framebuffer_height(), app_dpi_scale()));
        }
    }

    // Physics, audio, scripts.
    PhysicsSettings ps;
    ps.pixelsPerMeter = I.project.pixelsPerMeter;
    I.physics.init(ps);
    std::string aerr;
    I.audio.set_on_demand(config.audioIdleCloseSeconds);
    if (!I.audio.init(I.windowed && config.audioDevice, &aerr)) {
        FA_WARN("audio", "Audio init failed: {}", aerr);
        I.startupProblems.push_back("audio: " + aerr);
    }
    I.audio.set_clock(&I.world);  // play log entries carry the frame/time scripts see
    I.audio.set_occlusion_probe(
        [&I](World& w, const AudioOcclusionRay& ray) {  // docs/sound/SOUND_SPATIAL.md, "Occlusion"
            return audio_occlusion_blocked(I.physics, w, ray);
        });
    device_overridden(
        device_info());  // MusicPlayer.mode "auto" chooses between live synthesis and stems for this device (docs/MUSIC.md)
    register_builtin_commands(*this, I);  // before scripts.init: JS tools (tools/*.js) are added on top
    I.runtimeCommandNames.clear();        // what an exported player has: before plugins and the tools' extensions
    for (const CommandInfo* info : I.commands.list()) I.runtimeCommandNames.push_back(info->name);
    // Native plugins: their commands, and their functions for the scripts (plugins.<name>), before scripts.init.
    // exportedGame: the player running the game of its own export (it sets projectTrusted only then): what a plugin may
    // restrict (api->is_exported_game, api->request_quit). Asked only for a player: the editor's trust check reads files.
    const bool exportedGame = config.exportedPlayer && config.projectTrusted && config.projectTrusted();
    PluginInstall installed;  // the playable player has no native plugins (DevCommands): nothing is loaded
    if (player_features().has(Feature::DevCommands))
        installed = install_plugins(I.project, dir, config.pluginDir, I.commands, I.scripts,
                                    PluginGate{config.projectTrusted, config.pluginLibraryUnchanged, exportedGame});
    if (installed.quit) {
        // A plugin ended the game (a store that wants its own launcher): nothing of it starts, and it is not an error.
        FA_INFO("engine", "{} ended the game before it started (exit code {}){}", installed.quit->plugin,
                installed.quit->exitCode, installed.quit->message.empty() ? "" : ": " + installed.quit->message);
        I.startupQuit = StartupQuit{installed.quit->plugin, installed.quit->exitCode, installed.quit->message};
        const std::string message = installed.quit->message;
        I.initialized =
            true;  // so that shutdown() undoes what this init started: the renderer, audio, physics and the pool
        shutdown();
        jobScope.reset();
        startedHere = false;  // shutdown() stopped the pool
        return fail(message.empty() ? "a plugin ended the game before it started" : message, false);
    }
    for (std::string& problem : installed.problems) I.startupProblems.push_back(std::move(problem));
    I.pluginSteamDeck = installed.steamDeck;
    I.pluginsHeldBackForTrust = installed.heldBackForTrust;
    run_command_extensions(*this);  // the commands of developer tools (tools/authoring): none in a player
    plugin_take_submitted_text();   // text meant for an earlier engine of this process
    if (!installed.textInputs.empty()) {
        // The platform's own keyboard: the first plugin that answers 1 takes the field and is told when it loses the focus.
        auto taker = std::make_shared<int>(-1);
        I.ui.set_text_input_handler([&I, inputs = installed.textInputs, taker](const TextInputRequest& r) {
            const Vec2 a = I.designToWindow ? I.designToWindow({r.rect.x, r.rect.y}) : Vec2{r.rect.x, r.rect.y};
            const Vec2 b = I.designToWindow ? I.designToWindow({r.rect.x + r.rect.w, r.rect.y + r.rect.h})
                                            : Vec2{r.rect.x + r.rect.w, r.rect.y + r.rect.h};
            FaTextInput in{};
            in.focused = r.focused ? 1 : 0;
            in.x = a.x;
            in.y = a.y;
            in.width = b.x - a.x;
            in.height = b.y - a.y;
            in.text = r.text.c_str();
            in.multiline = r.multiline ? 1 : 0;
            in.max_length = r.maxLength;
            in.password = r.password ? 1 : 0;
            if (!r.focused) {
                if (*taker >= 0 && *taker < int(inputs.size()))
                    inputs[std::size_t(*taker)].handler(&in, inputs[std::size_t(*taker)].user);
                *taker = -1;
                return false;
            }
            for (std::size_t i = 0; i < inputs.size(); ++i)
                if (inputs[i].handler(&in, inputs[i].user) != 0) {
                    *taker = int(i);
                    return true;
                }
            *taker = -1;
            return false;
        });
    }
    BackendChoice choice = choose_platform_backend(config.platformBackend, config.platformFallback,
                                                   I.platform.catalog(), installed, runtime_platform());
    for (const std::string& warning : choice.warnings) {
        FA_WARN("platform", "{}", warning);
        I.startupProblems.push_back("platform: " + warning);
    }
    if (!choice.reason.empty())
        FA_INFO("platform", "{}", choice.reason);
    else
        FA_DEBUG("platform", "backend '{}'", choice.backend->name());
    // A shipped game (the player sets platformFallback "none") is a release; development runs, tests and the MCP server are not.
    I.platform.set_release(config.platformFallback == "none" && config.platformBackend != "fake" &&
                           choice.backend->name() != "fake");
    I.platform.set_backend(std::move(choice.backend), choice.why);
    if (choice.adsBackend) {
        FA_INFO("platform", "ads backend '{}': {}", choice.adsBackend->name(), choice.adsWhy);
        I.platform.set_ads_backend(std::move(choice.adsBackend), choice.adsWhy);
    } else if (!choice.adsWhy.empty()) {
        FA_DEBUG("platform", "{}", choice.adsWhy);
        I.platform.set_ads_backend(nullptr, choice.adsWhy);  // platform.state's adsWhy says why no ads plugin is in use
    }
    // http.fetch: the system's HTTP client, except in headless runs, tests, `factoria call` and the MCP server (they ask for the fake
    // backend, which answers what game.platform.respond scripted and never touches the network).
    if (config.platformBackend != "fake") {
        auto client = make_system_http_client();
        std::string why = "the system's HTTP client (" + client->name() + ")";
        if (!client->available()) {
            why = client->unavailable_reason();  // the sentence http.fetch's "unavailable" answer carries
            FA_INFO("platform", "http.fetch is not available on this computer: {}", why);
        }
        I.platform.set_http_backend(make_http_backend(std::move(client)), why);
    }
    // platform.purchases.validate: the gate that checks every store purchase with the developer's validator before the game gets it.
    // It does not depend on the http.fetch backend: the validator is the engine's own call, also in front of the fake backend.
    I.platform.set_purchase_gate(nullptr);
    I.platform.set_wallet_gate(nullptr);
    I.platform.set_ownership_gate(nullptr);
    I.validatorTime.reset();
    // platform.wallet.*: the validator's currency kept on the server, whenever the game has a validator (not in the validator's own
    // replay child, which has no business spending).
    const bool walletGate = !config.captureScores && !I.platform.catalog().validatorUrl.empty();
    if (player_features().has(Feature::PlatformServices) &&
        (I.platform.catalog().validatePurchases || (config.liveClock && !I.platform.catalog().validatorUrl.empty()) ||
         walletGate)) {
        ValidatorClientConfig vc;
        vc.url = I.platform.catalog().validatorUrl;
        vc.gameId = I.project.id;
        vc.timeoutMs = I.platform.catalog().validatorTimeoutMs;
        vc.network = I.platform.network();
        if (config.validatorPublicKey) {
            vc.hasPublicKey = true;
            vc.publicKey = *config.validatorPublicKey;
        } else if (auto slotKey = player_slot_public_key()) {
            vc.hasPublicKey = true;
            vc.publicKey = *slotKey;
        }
        std::shared_ptr<HttpClient> http = config.validatorHttp;
        if (!http) http = std::shared_ptr<HttpClient>(make_system_http_client().release());
        auto client = std::make_shared<ValidatorClient>(http, std::move(vc));
        if (I.platform.catalog().validatePurchases) I.platform.set_purchase_gate(make_validator_purchase_gate(client));
        if (walletGate) I.platform.set_wallet_gate(make_validator_wallet_gate(client));
        // platform.ownership(): the validator judges the store's proof (same condition: a game with a validator, not the replay child).
        if (walletGate) I.platform.set_ownership_gate(make_validator_ownership_gate(client));
        // game.today({ source: "validator" }): the signed time of the same validator, asked for only when a script reads it.
        if (config.liveClock) I.validatorTime = std::make_shared<ValidatorTimeSource>(client);
    }
    // platform.leaderboards.submit with a proof (fa/runtime/score_gate.h): the validator's POST /v1/score, or, in a run that IS the
    // validator's replay, a gate that accepts and keeps what was submitted. A board with "proof": "replay" makes the run record its
    // input from the first frame (the recording stops at kScoreMaxFrames).
    I.platform.set_score_gate(nullptr);
    I.scoreCapture.reset();
    I.scoreRecording = false;
    I.scoreRecordingOverflow = false;
    if (!player_features().has(Feature::PlatformServices)) {
        // no leaderboards in this player: no score gate
    } else if (config.captureScores) {
        I.scoreCapture = std::make_shared<ScoreCaptureGate>();
        I.platform.set_score_gate(I.scoreCapture);
    } else if (!I.platform.catalog().validatorUrl.empty() &&
               std::any_of(I.platform.catalog().leaderboards.begin(), I.platform.catalog().leaderboards.end(),
                           [](const PlatformLeaderboard& l) { return l.proof != "none"; })) {
        ValidatorClientConfig vc;
        vc.url = I.platform.catalog().validatorUrl;
        vc.gameId = I.project.id;
        vc.timeoutMs = I.platform.catalog().validatorTimeoutMs;
        vc.network = I.platform.network();
        if (config.validatorPublicKey) {
            vc.hasPublicKey = true;
            vc.publicKey = *config.validatorPublicKey;
        } else if (auto slotKey = player_slot_public_key()) {
            vc.hasPublicKey = true;
            vc.publicKey = *slotKey;
        }
        std::shared_ptr<HttpClient> http = config.validatorHttp;
        if (!http) http = std::shared_ptr<HttpClient>(make_system_http_client().release());
        Engine::Impl* impl = &I;
        I.platform.set_score_gate(make_validator_score_gate(
            std::make_shared<ValidatorClient>(http, std::move(vc)), [impl](const ScoreGateRequest& r) {
                ScoreEvidence ev;
                ev.version = impl->project.version;
                ev.seed = impl->cfg.seed;
                if (r.proof != "replay") {
                    ev.ok = true;  // limits: the build and the numbers are enough
                    return ev;
                }
                if (impl->scoreRecordingOverflow) {
                    ev.error = "the run is longer than " + std::to_string(kScoreMaxFrames) +
                               " frames, which a replay proof covers at most; submit with { proof: \"limits\" } for a "
                               "run that long";
                    return ev;
                }
                if (!impl->scoreRecording || !impl->recorder.recording() || impl->recorder.start_frame() != 0) {
                    ev.error =
                        "the run's input recording is not the whole run (the engine records it from the first frame; "
                        "input.record or a restart replaced it)";
                    return ev;
                }
                ev.recording = impl->recorder.input();
                if (ev.recording.contains("frames") && replay_has_real_world(ev.recording["frames"])) {
                    ev.recording = Json::object();
                    ev.error =
                        "the run's recording holds what was found of the player's real room (its shape or the game's "
                        "anchors), which is not sent anywhere; submit with { proof: \"limits\" }";
                    return ev;
                }
                ev.frames = impl->recorder.frame_count();
                ev.ok = true;
                return ev;
            }));
        for (const PlatformLeaderboard& l : I.platform.catalog().leaderboards)
            if (l.proof == "replay") I.scoreRecording = true;  // started at the end of init, once the start scene is in
    }
    I.scripts.set_validator_time(
        I.validatorTime ? std::function<ValidatorTimeReading()>([source = I.validatorTime] { return source->read(); })
                        : std::function<ValidatorTimeReading()>());
    I.scripts.set_live_clock(config.liveClock ? std::function<ClockReading()>(device_clock_reading)
                                              : std::function<ClockReading()>());
    // websocket.connect: the platform's WebSocket client, except where the fake backend is asked for (headless runs, tests, `factoria
    // call`, the MCP server): there a scripted in-memory server answers (game.websocket) and nothing touches the network.
    if (config.platformBackend == "fake") {
        I.websocketClient = std::make_unique<MemoryWebSocketClient>();
    } else {
        I.websocketClient = make_system_websocket_client();
        if (!I.websocketClient->available())
            FA_INFO("platform", "websocket.connect is not available on this computer: {}",
                    I.websocketClient->unavailable_reason());
    }
    std::string serr;
    I.rewind = std::make_unique<PlayRewind>(I);
    // The web and phones copy the script heap only when asked before the scripts start.
    I.scripts.set_snapshots(I.project.rewind.present || I.platform.network().prediction.value_or(false));
    I.scripts.set_clock_fixed(I.project.scriptClockFixed);
    if (config.scriptDebugger) I.scripts.set_debugger(config.scriptDebugger);
    I.scripts.set_error_label(config.scriptErrorLabel);
    I.scripts.set_exported_player(config.exportedPlayer);
    // Tests and tools that ask for more than {read, state} run only when the host says the project is trusted (empty: not).
    I.scripts.set_project_trusted(config.projectTrusted);
    // The game's scripts call commands with {read, state} (capability_sets::game_player; in the editor, where the engine is the
    // Play window's, editor_play). Tests and tools get their own sets from the script system (ScriptSystem::set_game_role).
    I.scripts.set_game_role(config.editorMode ? ScriptSystem::GameRole::EditorPlay : ScriptSystem::GameRole::Player);
    if (!I.scripts.init(*this, &serr)) {
        FA_ERROR("script", "Script system init failed: {}", serr);
        I.startupProblems.push_back("script: " + serr);
    }
    if (config.memoryStorage) I.scripts.set_storage_mode(StorageMode::Memory);
    // The web: the save key and counters are prepared now, before the first save is read. The browser's IndexedDB (where the
    // store keeps them) is already restored here: the page's startup restores the user folder and the store, then starts the game
    // (engine init is the last step of that chain), so nothing prepared here reads a store that is still empty.
    I.scripts.prepare_secret_store();

    I.initialized = true;
    set_log_frame(0);
    I.recorder.set_frame_source(&I.frame);  // the input recorder hears every event of the game (start_input_recording)
    I.input.set_observer(&I.recorder);
    I.clipboard.set_recorder(&I.recorder);
    I.platform.set_frame_clock(&I.frame);  // the frame of each http.fetch request, for the recorder

    // Start scene (errors are kept for game.state / script.errors; they do not abort init).
    std::string scenePath = config.scene.empty() ? I.project.mainScene : config.scene;
    if (config.sceneProps.is_object()) I.nextProps = config.sceneProps;
    if (!scenePath.empty() && !config.noStartScene) {
        std::string serrText;
        if (!fs::exists(scenePath) && !fs::is_absolute(scenePath)) {
            std::string msg = "Start scene '" + scenePath + "' not found";
            std::vector<std::string> scenes = fs::list("scenes", true, ".json");
            std::string hint =
                scenes.empty() ? "Create it, or set mainScene in factoria.json." : did_you_mean(scenePath, scenes);
            I.sceneIssues = {msg + " (hint: " + hint + ")"};
            I.sceneErrorCount = 1;
            I.currentScene = scenePath;
            I.world.set_scene_path(scenePath);
            FA_ERROR("scene", "{} (hint: {})", msg, hint);
        } else {
            I.load_scene_impl(scenePath, &serrText);
        }
        I.implicitStartScene =
            config.scene.empty();  // load_scene_impl cleared it; the default scene was not chosen by anyone
    }
    I.nextProps.reset();                                          // a start scene that could not load takes none
    if (I.windowed && I.project.scaleMode == ScaleMode::Expand) { /* resize handler adapts the target */
    }
    // The tracks of LipSync: read through the project's files, once per path until the file changes (poll_hot_reload). Mode live
    // hears the voice of its source through a tap of the mixer (lip_sync_live.cpp).
    install_lip_sync_live(I);
    // A LipSync or a Face taken off an entity that stays gives back what it took (the mouth values, the sprite animator, the blink).
    for (const int id : I.removalObservers) I.world.remove_observer(id);
    I.removalObservers.clear();
    if (const TypeInfo* t = World::type_of_or_null<LipSync>())
        I.removalObservers.push_back(
            I.world.on_component_removed(*t, [&I](Entity e) { release_lip_sync(I.world, e); }));
    if (const TypeInfo* t = World::type_of_or_null<Face>())
        I.removalObservers.push_back(I.world.on_component_removed(*t, [&I](Entity e) { release_face(I.world, e); }));
    // A character destroyed or without its Ragdoll lets go first: a joint it lent to another body would stay.
    if (const TypeInfo* t = World::type_of_or_null<Ragdoll>()) {
        I.removalObservers.push_back(I.world.on_component_removed(*t, [&I](Entity e) {
            ragdoll_let_go(I.world, e);
            if (Animator* a = I.world.get<Animator>(e)) {
                a->rt.ragdollPose = a->rt.ragdollPartial = false;
                a->rt.palettePending = true;
            }
        }));
        I.removalObservers.push_back(I.world.on_destroy([&I](Entity e) { ragdoll_let_go(I.world, e); }));
    }
    // The capsule hand of an XRHand is the engine's: its mesh goes with the entity.
    if (const TypeInfo* t = World::type_of_or_null<XRHand>()) {
        I.removalObservers.push_back(I.world.on_destroy([&I](Entity e) {
            if (std::as_const(I.world).get<XRHand>(e)) xr_release_hand(I.world, e);
        }));
        I.removalObservers.push_back(I.world.on_component_removed(*t, [&I](Entity e) {
            xr_give_back(I.world, e);
            xr_release_hand(I.world, e);
        }));
    }
    if (const TypeInfo* t = World::type_of_or_null<XRTracked>())
        I.removalObservers.push_back(I.world.on_component_removed(*t, [&I](Entity e) { xr_give_back(I.world, e); }));
    I.lipSyncHooks.track = [&I](const std::string& path, std::string& error) -> std::shared_ptr<const VisemeTrack> {
        auto it = I.visemeTracks.find(path);
        if (it == I.visemeTracks.end()) {
            Engine::Impl::VisemeTrackEntry entry;
            auto text = fs::read_text(path);
            if (!text.ok()) {
                entry.error = text.error().to_string();
            } else if (auto json = parse_json(text.value(), path); !json.ok()) {
                entry.error = json.error().to_string();
            } else if (auto parsed = parse_visemes(json.value(), path); !parsed.ok()) {
                entry.error = parsed.error().to_string();
            } else {
                entry.track = std::make_shared<const VisemeTrack>(std::move(parsed.value()));
            }
            // A track that could not be read is not kept: a file made later in the session is read the next time the voice starts
            // (only a track that parsed stays cached, until the file changes).
            if (!entry.track) {
                error = std::move(entry.error);
                return nullptr;
            }
            it = I.visemeTracks.emplace(path, std::move(entry)).first;
        }
        error = it->second.error;
        return it->second.track;
    };
    // The moods documents of Face: read through the project's files, once per path until the file changes (poll_hot_reload).
    I.faceHooks.moods = [&I](const std::string& path, std::string* error) -> std::shared_ptr<const MoodsDoc> {
        if (!I.lastMoodsEntry || I.lastMoodsPath != path) {
            auto it = I.moodDocs.find(path);
            if (it == I.moodDocs.end()) {
                Engine::Impl::MoodsEntry entry;
                auto text = fs::read_text(path);
                if (!text.ok()) {
                    entry.error = text.error().to_string();
                } else if (auto json = parse_json(text.value(), path); !json.ok()) {
                    entry.error = json.error().to_string();
                } else if (auto parsed = parse_moods(json.value(), path); !parsed.ok()) {
                    entry.error = parsed.error().to_string();
                } else {
                    entry.doc = std::make_shared<const MoodsDoc>(std::move(parsed.value()));
                }
                it = I.moodDocs.emplace(path, std::move(entry)).first;
            }
            I.lastMoodsPath = path;
            I.lastMoodsEntry = &it->second;
        }
        if (error) *error = I.lastMoodsEntry->error;
        return I.lastMoodsEntry->doc;
    };
    I.poll_hot_reload();  // seeds the watch snapshot when hot reload is active
    I.start_file_watcher();
    if (I.scoreRecording) start_recording(I, false);
    I.startup.mark(StartupTimeline::Mark::InitEnd);
    return true;
}

void Engine::shutdown() {
    Impl& I = *impl_;
    end_load_trace();  // also after a failed init
    if (!I.initialized) return;
    I.initialized = false;
    plugin_game_ended();
    for (auto& hook : I.shutdownHooks) hook();  // a long job of a command is told to stop before the wait below
    I.shutdownHooks.clear();
    I.input.stop_all_rumble();  // quit: the window layer sends the stop to the hardware (apply_gamepad_rumble)
    I.xrPlay.reset();           // the headset's session ends while the window and the renderer are still there
    I.xr_release_images();
    I.netLobby.reset();
    I.testPlay.reset();  // its clients speak to this engine's session
    I.netSession.reset();
    I.netHub.clear();  // each connection tells its peer it is closing
    // This engine's jobs run to the end before the systems they may touch go away; its main-thread tasks still queued
    // are dropped. Other engines' jobs keep running: the pool joins its threads when the last engine stops it.
    {
        const jobs::OwnerScope jobScope(&I.jobOwner);
        // Background loads stop first: the IO thread lets go of this engine's files, and the decodes still running are
        // this engine's jobs, which the wait below sees through. Their results are thrown away.
        if (I.loader) I.loader->stop(nullptr);
        displacement::cancel_reliefs(I.world);  // a displaced mesh being made stops instead of being waited for
        if (auto w = I.jobOwner.wait(); !w) FA_ERROR("engine", "{}", w.error().to_string());
        I.streamer.reset();
        I.loader.reset();
        I.jobOwner.close();
    }
    if (I.jobsStarted) {
        I.jobsStarted = false;
        jobs::stop();
    }
    clear_vfx_cache();
    I.rewind.reset();
    I.scripts.shutdown();
    I.watcher.reset();
    I.appWindow.reset();
    I.audio.shutdown();
    I.physics.shutdown();
    I.world.clear();
    if (I.windowClaimed) app_set_native_window_listener({});  // nothing to tell a renderer that is going
    if (I.renderer) I.renderer->shutdown();
    I.renderer.reset();
    // The device's swapchain is gone with the renderer (a failure to restore the GL surface is logged).
    if (I.windowClaimed) (void)app_release_native_window();
    I.windowClaimed = false;
    if (I.gpu) I.gpu->shutdown();
    I.gpu.reset();
}

void Engine::end_app() {
    Impl& I = *impl_;
    if (!I.initialized || I.appEnded) return;
    I.appEnded = true;
    I.scripts.app_ending();
    I.input.stop_all_rumble();
    I.audio.close_device();  // the device stops before the process ends under it (no wait for the music's decodes)
}

void Engine::begin_load_trace() {
    end_load_trace();
    impl_->loadTrace = std::make_unique<LoadTrace>(impl_->traceOwner);
}

LoadTrace::Owner Engine::load_trace_owner() const { return impl_->traceOwner; }

void Engine::invalidate_data_tables() { ++impl_->dataGeneration; }

std::vector<std::string> Engine::runtime_command_names() const { return impl_->runtimeCommandNames; }

Json Engine::dialogue_seen(bool clear) {
    Json out = Json::object();
    for (const auto& [file, ids] : impl_->dialogueSeen) {  // std::map and std::set: sorted and unique
        Json list = Json::array();
        for (const std::string& id : ids) list.push_back(id);
        out[file] = std::move(list);
    }
    if (clear) impl_->dialogueSeen.clear();
    return out;
}

Json Engine::loading_report() const {
    if (!impl_->loadTrace) return Json();
    Json report = impl_->loadTrace->report();
    // An editor engine started once, with the editor: its init numbers say nothing about a Play session, so there is no
    // "startup" there (docs/PERFORMANCE.md, "Startup"). A player, `factoria run` and `play.auto` start with their session.
    if (!impl_->cfg.editorMode) report["startup"] = startup_report();
    return report;
}

StartupTimeline& Engine::startup_timeline() { return impl_->startup; }

int Engine::warm_step(const GfxSwapchain& swapchain) {
    Impl& I = *impl_;
    if (!I.initialized) return 0;
    const int left = I.windowed && I.renderer ? I.renderer->warm_step(swapchain, I.world) : 0;
    if (left == 0) I.startup.mark(StartupTimeline::Mark::WarmEnd);
    return left;
}

Json Engine::startup_report() const {
    Json j = impl_->startup.to_json();
    j["gpu"] = impl_->renderer && impl_->renderer->initialized() ? impl_->renderer->startup_report() : Json();
    // "backend" is the device's; the asked one is named when it is another (M77-P9a).
    if (j["gpu"].is_object()) {
        // The one asked for, or what "auto" means in this binary (the Vulkan player: Vulkan), so an in-process fallback
        // of the Vulkan player names it too.
        const GpuBackend asked =
            impl_->gpuChoice.requested != GpuBackend::Default ? impl_->gpuChoice.requested : impl_->gpuChoice.backend;
        if (asked != GpuBackend::Default && asked != impl_->renderer->device_backend())
            j["gpu"]["requestedBackend"] = gpu_backend_name(asked);
        // This player was started in place of another one (another process) that could not start its backend
        // (M77-P9e2): the Vulkan player of Linux and Android handing the game to the OpenGL player. Not the in-process
        // fallback below.
        if (!impl_->gpuChoice.fallbackFrom.empty()) {
            j["gpu"]["fallbackFrom"] = impl_->gpuChoice.fallbackFrom;
            j["gpu"]["fallbackReason"] = impl_->gpuChoice.fallbackReason;
        }
        // Why it fell back to this build's backend in process (M77-P9e1): the first attempt's error.
        if (!impl_->gpuFallbackReason.empty()) j["gpu"]["backendFallback"] = impl_->gpuFallbackReason;
    }
    return j;
}

void Engine::end_load_trace() {
    Impl& I = *impl_;
    if (!I.loadTrace) return;
    std::unique_ptr<LoadTrace> trace = std::move(I.loadTrace);
    if (I.cfg.loadOrderSink) {
        LoadOrder order = trace->order();
        trace.reset();  // stop recording before the sink runs: what it reads is not the game's
        // It also runs from ~Engine (shutdown), where an exception would end the process: a sink that throws loses
        // this session's order, nothing else.
        if (!order.empty()) {
            try {
                I.cfg.loadOrderSink(order);
            } catch (const std::exception& e) {
                FA_ERROR("engine", "The load order of this session was not recorded: {}", e.what());
            }
        }
    }
}

void Engine::frame(double dt) {
    const LoadTrace::ReadingFor reading(impl_->traceOwner);
    Impl& I = *impl_;
    if (!I.initialized) return;
    dt = std::clamp(dt, 0.0, kMaxFrameDt);
    if (I.paused) {
        const jobs::OwnerScope jobScope(&I.jobOwner);
        I.inFrame = true;
        I.input.advance_rumble(dt);  // a request made while the engine is paused (the console) still ends by itself
        I.wasUserPaused =
            I.scripts.user_time_scale() <= 0.0;  // a pause the game made meanwhile is not an edge on resume
        I.jobOwner.run_main_thread_tasks();  // a paused game still takes the results of its jobs (a load that finished)
        jobs::run_main_thread_tasks();
        I.audio.service();  // the sounds a paused game (or the editor) still plays keep their streams decoded
        I.world.interp().clear_poses();  // a paused game (and the editor's pause / step) shows the real pose
        // The editor's edit mode runs no fixed step, so nothing else meshes a VoxelVolume its commands just edited: once per frame.
        // Only there: a game paused with game.pause keeps its volumes to the steps, so the frames drawn while it is paused cannot
        // change which step a dig's collider shows in (fa/scene/voxel_volume.h, "WHO CALLS").
        if (I.cfg.editorMode && feature_on(player_features(), Feature::Mesh3D)) update_voxel_volumes(I.world);
        // The editor edits splines and terrains while paused: the ground follows them.
        if (player_features().has(Feature::Terrain)) terrain_splines_refresh(I.world);
        if (I.xrPlay) {
            I.xrPlay->idle(I.input.take_haptics());  // the headset keeps getting frames
            I.xr_after_runtime();
        }
        I.skipDraw = I.keepPicture && I.drawCount > 0 && !I.xrPlay && !I.levelGeometry.building();
        I.render(0.0);
        I.skipDraw = false;
        if (I.xrPlay) {
            I.xrPlay->frame_end({});  // idle() took what the game asked the controllers for
            I.xr_after_runtime();
        }
        I.end_of_frame(dt, false);
        I.inFrame = false;
        jobs::end_frame(&I.jobOwner);
        return;
    }
    I.accumulator += dt;
    int steps = 0;
    while (I.accumulator >= I.fixedDt && steps < 5) {
        I.accumulator -= I.fixedDt;
        ++steps;
    }
    if (steps == 5 && I.accumulator > I.fixedDt) I.accumulator = 0.0;  // spiral of death: drop the backlog
    I.interpAlpha = interp_alpha(I.accumulator, I.fixedDt);
    I.run_frame(dt, steps);
}

void Engine::step(int frames) {
    const LoadTrace::ReadingFor reading(impl_->traceOwner);
    Impl& I = *impl_;
    if (!I.initialized) return;
    I.interpAlpha = 1.0;  // a stepped game is drawn at the pose the step left (deterministic frames)
    if (frames > 0 && I.cfg.editorMode && I.paused)
        I.settle_visuals(true);  // the edit view's texts leave "whole" with the first step
    for (int i = 0; i < frames && !I.quit; ++i) I.run_frame(I.fixedDt, 1);
}

void Engine::simulate_step() {
    const LoadTrace::ReadingFor reading(impl_->traceOwner);
    Impl& I = *impl_;
    if (!I.initialized || I.quit) return;
    const jobs::OwnerScope jobScope(&I.jobOwner);
    const bool nested = I.inFrame;
    if (!nested && I.rewind) {
        I.rewind->frame_starts();
        I.rewind->frame_input(I.fixedDt, 1, true);
    }
    I.inFrame = true;  // what a script asks for in the step is deferred, as inside a frame
    I.simulate_step();
    I.world.flush();
    I.inFrame = nested;
    if (!nested && I.rewind) I.rewind->frame_ran();
}

bool Engine::load_scene(std::string_view path, std::string* error) {
    const LoadTrace::ReadingFor reading(impl_->traceOwner);
    return impl_->load_scene_impl(std::string(path), error);
}
bool Engine::load_scene(std::string_view path, const Json& props, std::string* error) {
    const LoadTrace::ReadingFor reading(impl_->traceOwner);
    if (props.is_object()) impl_->nextProps = props;
    return impl_->load_scene_impl(std::string(path), error);
}

bool Engine::load_scene_json(const Json& scene, std::string_view sourceName, std::string* error) {
    const LoadTrace::ReadingFor reading(impl_->traceOwner);
    return impl_->load_scene_json_impl(scene, sourceName, error);
}

void Engine::render_now() {
    const LoadTrace::ReadingFor reading(impl_->traceOwner);
    Impl& I = *impl_;
    if (!I.renderer) return;
    if (I.renderStale) I.draw(I.lastRenderDt);
}
void Engine::redraw(int frames) {
    const LoadTrace::ReadingFor reading(impl_->traceOwner);
    Impl& I = *impl_;
    if (!I.renderer) return;
    for (int i = 0; i < frames; ++i) I.draw(I.lastRenderDt);
}
bool Engine::render_pending() const { return impl_->renderStale; }
void Engine::keep_picture(bool keep) { impl_->keepPicture = keep; }
std::uint64_t Engine::draw_count() const { return impl_->drawCount; }

void Engine::set_scene_path(std::string_view path) {
    impl_->currentScene = std::string(path);
    impl_->sceneFromJson = false;
    impl_->world.set_scene_path(impl_->currentScene);
}

void Engine::reload_scene() {
    const LoadTrace::ReadingFor reading(impl_->traceOwner);
    Impl& I = *impl_;
    if (I.currentScene.empty()) return;
    std::string err;
    I.load_scene_impl(I.currentScene, &err, true);
}

bool Engine::plugins_held_back_for_trust() const { return impl_->pluginsHeldBackForTrust; }
bool Engine::play_world() const { return impl_->playWorld; }
void Engine::set_play_world(bool on) {
    impl_->playWorld = on;
    // The editor's Stop: the headset stops with the game.
    if (!on && impl_->cfg.editorMode && impl_->xrPlay) impl_->xr_drop();
}
void Engine::set_capture_view(const std::optional<ViewCamera>& view) { impl_->captureView = view; }
void Engine::reset_simulated_headset() {
    if (impl_->xrPlay && impl_->xrPlay->simulated()) impl_->xr_drop();
}
void Engine::set_replay_headset(std::optional<bool> xrEntries) { impl_->xrReplay = xrEntries; }
void Engine::set_host_rewind(std::optional<ProjectSettings::RewindSettings> settings) {
    if (impl_->rewind) impl_->rewind->set_host(settings);
}
Json Engine::rewind_status() const { return impl_->rewind ? impl_->rewind->list() : Json::object(); }
bool Engine::paused() const { return impl_->paused; }
std::uint64_t Engine::files_revision() const { return impl_->filesRevision; }
const char* Engine::file_watcher() const { return impl_->watcher ? impl_->watcher->backend() : ""; }

void Engine::reload_assets(const std::vector<std::string>& paths) {
    Impl& I = *impl_;
    for (const std::string& path : paths) {
        const std::string p = fs::normalize(path);
        if (p.empty()) continue;
        if (has_ext(p, {".glb", ".gltf"})) forget_mesh_surface(p);
        if (has_ext(p, {".fageo"})) I.geoCaches.forget(p);
        I.physics.forget_reliefs(p);
        if (I.renderer) I.renderer->reload_asset(p);
        // (read now: the poll must not read it a second time)
        if (I.watchSeeded && fs::exists(p)) I.watched[p] = fs::modified_time(p);
    }
}

void Engine::files_moved(const std::function<std::string(const std::string&)>& movedTo,
                         const std::vector<std::string>& rewritten) {
    Impl& I = *impl_;
    const std::set<std::string> changed(rewritten.begin(), rewritten.end());
    if (I.watchSeeded) {
        std::vector<std::pair<std::string, std::int64_t>> arrived;
        for (auto it = I.watched.begin(); it != I.watched.end();) {
            std::string to = movedTo(it->first);
            if (to.empty()) {
                ++it;
                continue;
            }
            // A rewritten file keeps the old time, so the next look reads it as changed.
            arrived.emplace_back(std::move(to), it->second);
            it = I.watched.erase(it);
        }
        for (auto& [path, time] : arrived) {
            const std::int64_t now = changed.count(path) ? time : fs::modified_time(path);
            I.watched[path] = now;
        }
    }
    if (const std::string to = I.currentScene.empty() ? std::string() : movedTo(I.currentScene); !to.empty())
        set_scene_path(to);
    std::vector<std::string> assets;
    for (const std::string& p : rewritten) {
        if (p == I.currentScene) {  // the world already holds the new paths: the file must not be loaded over it
            if (I.watchSeeded && fs::exists(p)) I.watched[p] = fs::modified_time(p);
        } else if (p == kProjectFileName) {
            if (auto project = load_project(fs::path_to_utf8(fs::project_root())); project.ok())
                I.project = project.value();
        } else if (!has_ext(p, {".json", ".js", ".mjs"}) || ends_with(p, ".material.json")) {
            assets.push_back(p);
        }
    }
    reload_assets(assets);
}

void Engine::set_paused(bool p) {
    if (p && !impl_->paused) impl_->input.stop_all_rumble();  // a paused game does not keep a pad shaking
    impl_->paused = p;
}
std::uint64_t Engine::frame_index() const { return impl_->frame; }
std::uint64_t Engine::fixed_step_index() const { return impl_->fixedStep; }
bool Engine::quit_requested() const { return impl_->quit; }
const std::optional<StartupQuit>& Engine::startup_quit() const { return impl_->startupQuit; }
const ProjectSettings& Engine::project() const { return impl_->project; }
const EngineConfig& Engine::config() const { return impl_->cfg; }
HeadlessGpu* Engine::headless_gpu() { return impl_->gpu.get(); }
PlatformServices* Engine::platform_services() { return &impl_->platform; }
WebSocketClient* Engine::websocket_client() { return impl_->websocketClient.get(); }
const I18n* Engine::i18n() { return &impl_->i18n; }
const RichTextStyle* Engine::rich_text_style() { return &impl_->richStyle; }
std::string Engine::set_language(std::string_view language) {
    auto switched = impl_->switch_language(language);
    return switched.ok() ? std::string() : switched.error().to_string();
}

ScriptSystem& Engine::scripts() { return impl_->scripts; }
net::NetHub& Engine::net_hub() { return impl_->netHub; }

bool Engine::capture_scaled(Image& img, double scale, std::string* error) {
    return capture_picture(scale, &img, nullptr, error);
}

bool Engine::capture_linear(ImageF& out, double scale, std::string* error) {
    return capture_picture(scale, nullptr, &out, error);
}

bool Engine::capture_eyes(Image* left, Image* right, double scale, std::string* error) {
    Image window;  // drawn and read first: the eyes are what that frame made
    return capture_picture(scale, &window, nullptr, error, left, right);
}

// One of `display` (the picture as shown) and `linear` (the scene's light) is filled.
bool Engine::capture_picture(double scale, Image* display, ImageF* linear, std::string* error, Image* left,
                             Image* right) {
    Impl& I = *impl_;
    auto fail = [&](const std::string& m) {
        if (error) *error = m;
        return false;
    };
    if (!I.renderer)
        return fail("No renderer: the engine runs with graphics=false" +
                    std::string(I.startupProblems.empty() ? "" : " (" + I.startupProblems.front() + ")") +
                    ". Run with a GPU (headless EGL needs Mesa) to take screenshots.");
    constexpr double kMaxSide = 8192;
    if (!(scale >= Renderer::kMinRenderScale && scale <= Renderer::kMaxRenderScale))
        return fail(
            "Screenshot scale " + (std::isfinite(scale) ? std::to_string(scale) : std::string("(not a number)")) +
            " is out of range. scale draws the same design-size frame into an image scale times larger (sharp, not "
            "upscaled); it must be between 0.25 and 4. Example: scale 1.5 on a 1280x720 game writes a 1920x1080 PNG.");
    if (scale * std::max(I.renderer->target_width(), I.renderer->target_height()) > kMaxSide)
        return fail("Screenshot scale " + std::to_string(scale) +
                    " would make an image wider than 8192 px (the game is " +
                    std::to_string(I.renderer->target_width()) + "x" + std::to_string(I.renderer->target_height()) +
                    "). Use a smaller scale.");
    struct
        ScaleGuard {  // back to the held scale and the upscale stage (apply_render_scale) afterwards; the next picture is drawn again
        Impl& I;
        bool on;
        ~ScaleGuard() {
            if (on) {
                I.apply_render_scale();
                I.renderStale = true;
            }
        }
    } guard{I, scale != I.heldScale || linear};  // linear: the scene target itself, so never an upscaled one
    if (guard
            .on) {  // new images: the picture must be drawn again. A screenshot at another scale is that many pixels, not upscaled
        I.renderer->begin_resolution_update();  // low resolution off and the new scale: the targets are made once
        I.renderer->set_low_res(
            {});  // a screenshot at a scale is that many pixels of the design: the low resolution is off for it (ScaleGuard)
        I.renderer->set_screen({});  // likewise the display screen (ScaleGuard)
        I.renderer->set_upscale_stage(false);
        I.renderer->set_render_scale(float(scale));
        I.renderer->end_resolution_update();
    }
    if (linear && I.inFrame)
        return fail("A scene-linear picture cannot be drawn from inside a frame: ask from a tool.");
    struct ItemsGuard {  // the interface is left out of a linear picture, for this capture only
        Renderer* r;
        ~ItemsGuard() {
            if (r) r->set_screen_items(true);
        }
    } items{linear ? I.renderer.get() : nullptr};
    struct FlatGuard {  // the two eyes have no common picture in scene light: an .exr is the head camera's own view
        bool& flat;
        ~FlatGuard() { flat = false; }
    } flatView{I.flatPicture};
    flatView.flat = linear != nullptr || I.captureView.has_value();
    // A capture is taken from the game's camera (or from set_capture_view's), never from the view the editor's viewport has
    // (Renderer::set_view): that one is left as it was, and the next frame draws it again.
    const bool otherView = I.captureView.has_value() || I.renderer->has_view();
    if (I.captureView && I.inFrame)
        return fail("A picture from another point of view cannot be drawn from inside a frame: ask from a tool.");
    struct ViewGuard {
        Impl& I;
        bool on;
        ~ViewGuard() {
            if (on) {
                I.renderer->end_capture_view();
                I.renderStale = true;
            }
        }
    } viewGuard{I, otherView && !I.inFrame};
    if (viewGuard.on) {
        I.renderer->begin_capture_view(I.captureView);
        I.renderStale = true;  // what is on screen is another point of view
    }
    if (linear) {
        I.renderer->set_screen_items(false);
        I.renderStale = true;
    }
    // A picture from another point of view is drawn here in any case: a game window's own frames never show it.
    const bool canDraw =
        !I.inFrame && (guard.on || I.captureView.has_value() || !I.windowed || I.cfg.editorMode || I.frame == 0);
    // A game window does not wait for GeometryCache frames while it plays, a picture that is asked for does: it shows the
    // cache frame of `time`, drawn again when what is on screen is older (never from inside a frame).
    struct CacheWaitGuard {
        Renderer& r;
        bool before;
        ~CacheWaitGuard() { r.set_geometry_cache_wait(before); }
    } caches{*I.renderer, I.renderer->geometry_cache_wait()};
    // The same for the shaders a frame makes on demand: a picture drawn here waits for them.
    struct ShaderWaitGuard {
        Renderer& r;
        bool before;
        ~ShaderWaitGuard() { r.set_shader_compile_wait(before); }
    } shaders{*I.renderer, I.renderer->shader_compile_wait()};
    if (!I.inFrame) I.renderer->set_shader_compile_wait(true);
    const bool cachesBehind = !I.inFrame && I.renderer->geometry_caches_behind();
    I.renderer->set_geometry_cache_wait(true);
    I.renderer->set_streamed_cells(I.world, I.probe_cells(),
                                   I.exact_loading());  // a load that no frame has followed yet
    if (I.renderStale) I.draw(I.lastRenderDt);          // OnDemand: draw the state of the current frame
    // Also show changes made since the last draw without stepping (a test or script_eval opening a panel right after an
    // earlier screenshot). A game window presents its own frames: there only the initial state is drawn here.
    else if (canDraw || cachesBehind)
        I.draw(0.0);
    // The terrain's layer pictures and the foliage's meshes are built by jobs and adopted by the next draw: a capture right after
    // a load waits for them and draws again, so the picture is the finished one (not the neutral layers). Three rounds at most:
    // a reload that keeps arriving does not hold a screenshot.
    // The same rule as the draw above: a game window presents its own frames (the next one adopts the jobs), and a capture asked from
    // inside a frame never draws in the middle of it.
    for (int round = 0; canDraw && round < 3 && (I.renderer->terrain_loading() || I.renderer->foliage_loading());
         ++round) {
        I.renderer->wait_terrain_loaded();
        I.renderer->wait_foliage_loaded();
        I.draw(0.0);
    }
    // Displaced meshes: the picture asked for has their final geometry (M129.5a). Their clusters are read after it.
    if (canDraw && I.renderer->displacements_loading()) {
        I.renderer->wait_displacements();
        I.draw(0.0);
    }
    // Mesh clusters: read by jobs, then on the GPU a piece a frame. The rounds cover their whole budget at that pace.
    for (int round = 0; canDraw && round < 200 && I.renderer->clusters_loading(); ++round) {
        I.renderer->wait_clusters_loaded();
        I.draw(0.0);
    }
    // Their finer pages: the picture asked for has every page its views use, or as many as the budget holds (the same
    // ones whatever was resident). A level of the hierarchy a round at most.
    if (canDraw) {
        struct Capture {
            Renderer& r;
            explicit Capture(Renderer& renderer) : r(renderer) { r.begin_cluster_capture(); }
            ~Capture() { r.end_cluster_capture(); }
        } clusters{*I.renderer};
        for (int round = 0; round < 64 && I.renderer->complete_mesh_clusters() > 0; ++round) I.draw(0.0);
    }
    // Probe volumes: the picture asked for has every chunk of the loaded cells and every block its view reads.
    if (canDraw && I.renderer->complete_probe_volumes() > 0) I.draw(0.0);
    // Texture streaming: the picture asked for has every level of what it shows, the same whatever was resident.
    if (canDraw && I.renderer->complete_texture_streaming() > 0) I.draw(0.0);
    // Software rays: the picture asked for has every mesh's distance field in the traced world (they go up to the GPU
    // over several frames).
    for (int round = 0; canDraw && round < 16 && I.renderer->software_rays_loading(); ++round) {
        I.renderer->finish_software_rays();
        I.draw(0.0);
    }
    // Virtual shadow maps: the picture asked for has every page its pixels ask for.
    for (int round = 0; canDraw && round < 4 && I.renderer->complete_shadow_pages() > 0; ++round) I.draw(0.0);
    std::string cerr;
    if (!(linear ? I.renderer->capture_linear(*linear, &cerr) : I.renderer->capture(*display, &cerr)))
        return fail("Screenshot capture failed: " + cerr);
    // Here, before the scale goes back: that makes the eyes' images again.
    if ((left && !I.renderer->capture_eye(0, *left, &cerr)) || (right && !I.renderer->capture_eye(1, *right, &cerr)))
        return fail(cerr);
    if (linear) I.renderStale = true;  // the next picture has the interface again
    return true;
}

Engine::RegionPlan Engine::plan_region(Vec2 view, const Rect& r, double zoom) {
    RegionPlan p;
    constexpr double kMaxSide = 8192;
    if (!(zoom >= 0.25 && zoom <= 32.0)) {
        p.error = "zoom " + (std::isfinite(zoom) ? std::to_string(zoom) : std::string("(not a number)")) +
                  " is out of range. zoom must be between 0.25 and 32. Example: region [600,0,80,720] with zoom 8 "
                  "gives 640x5760.";
        return p;
    }
    p.x1 = view.x;
    p.y1 = view.y;
    if (r.w > 0 && r.h > 0) {
        p.x0 = std::max(0.0, double(r.x));
        p.y0 = std::max(0.0, double(r.y));
        p.x1 = std::min(double(view.x), double(r.x) + r.w);
        p.y1 = std::min(double(view.y), double(r.y) + r.h);
        if (!(p.x1 > p.x0 && p.y1 > p.y0)) {
            p.error = "region [" + std::to_string(int(r.x)) + ", " + std::to_string(int(r.y)) + ", " +
                      std::to_string(int(r.w)) + ", " + std::to_string(int(r.h)) + "] is outside the game view (" +
                      std::to_string(int(view.x)) + "x" + std::to_string(int(view.y)) +
                      " design pixels, origin top-left). Use [x, y, width, height] inside it.";
            return p;
        }
    }
    p.width = std::max(1, int(std::lround((p.x1 - p.x0) * zoom)));
    p.height = std::max(1, int(std::lround((p.y1 - p.y0) * zoom)));
    if (p.width > kMaxSide || p.height > kMaxSide)
        p.error = "The picture would be " + std::to_string(p.width) + "x" + std::to_string(p.height) +
                  " px, over the 8192 px limit per side. Use a smaller region or zoom.";
    return p;
}

bool Engine::capture_region(Image& out, const Rect& region, double zoom, std::string* error) {
    Impl& I = *impl_;
    if (!I.renderer) {
        Image probe;
        return capture_scaled(probe, 1.0, error);  // the same message as a screenshot
    }
    const double vw = I.renderer->target_width(), vh = I.renderer->target_height();
    const RegionPlan plan = plan_region({float(vw), float(vh)}, region, zoom);
    if (!plan.error.empty()) {
        if (error) *error = plan.error;
        return false;
    }
    // Native re-render at the largest render scale that is allowed (and fits 8192 px for the whole frame); beyond it the
    // rest of the magnification is nearest-neighbour.
    constexpr double kMaxSide = 8192;
    double native = std::min({zoom, double(Renderer::kMaxRenderScale), kMaxSide / std::max(vw, vh)});
    native = std::max(native, double(Renderer::kMinRenderScale));
    Image full;
    if (!capture_scaled(full, native, error)) return false;
    const double sx = double(full.width) / vw,
                 sy = double(full.height) / vh;  // pixels per design pixel actually rendered
    const int cx = int(std::lround(plan.x0 * sx)), cy = int(std::lround(plan.y0 * sy));
    const int cw = std::max(1, int(std::lround((plan.x1 - plan.x0) * sx))),
              ch = std::max(1, int(std::lround((plan.y1 - plan.y0) * sy)));
    Image part = crop_image(full, cx, cy, cw, ch);
    out = (part.width == plan.width && part.height == plan.height) ? std::move(part)
                                                                   : resize_nearest(part, plan.width, plan.height);
    return true;
}

bool Engine::capture_frame(Image& out, std::string* error) { return capture_scaled(out, impl_->heldScale, error); }

bool Engine::hold_render_scale(double scale, std::string* error) { return hold(scale, false, error); }

// A scale held from outside (--render-scale, the video recorder: player false) is a size, not the player's option: it takes over from one the
// player set before, so the quality does not multiply into a size. The player's option (window.renderScale: player true) is a scale the
// upscaler's quality multiplies. One apply per call, and none when the value and the flag are as they were.
bool Engine::hold(double scale, bool player, std::string* error) {
    Impl& I = *impl_;
    Image probe;
    if (!I.renderer) return capture_scaled(probe, scale, error);  // the same message as a screenshot
    if (scale != I.heldScale) {
        // Validate with the screenshot rules (range, 8192 px), without drawing.
        constexpr double kMaxSide = 8192;
        if (!(scale >= Renderer::kMinRenderScale && scale <= Renderer::kMaxRenderScale) ||
            scale * std::max(I.renderer->target_width(), I.renderer->target_height()) > kMaxSide) {
            return capture_scaled(probe, scale, error);  // fails with the explanation
        }
    }
    if (scale == I.heldScale && player == I.playerScale) return true;
    I.heldScale = scale;
    I.playerScale = player;
    I.apply_render_scale();
    I.renderStale = true;
    return true;
}

bool Engine::screenshot_scaled(std::string_view path, double scale, std::string* error) {
    return screenshot_simulated(path, scale, {}, error);
}

bool Engine::screenshot_simulated(std::string_view path, double scale, std::string_view simulate, std::string* error) {
    ColorSimulation mode = ColorSimulation::None;
    if (!simulate.empty()) {
        auto parsed = parse_color_simulation(simulate);
        if (!parsed.ok()) {
            if (error) *error = parsed.error().to_string();
            return false;
        }
        mode = *parsed;
    }
    if (fs::extension(path) == ".exr") {  // the name asks for float: never 8 bits under it
        if (mode != ColorSimulation::None) {
            if (error)
                *error =
                    "simulate converts the display picture, and an .exr holds scene light: save a .png to simulate";
            return false;
        }
        ImageF linear;
        if (!capture_linear(linear, scale, error)) return false;
        ExrWriteOptions write;
        write.comments = kExrScreenshotHolds;
        if (auto w = save_exr(linear, path, write); !w.ok()) {
            if (error) *error = w.error().to_string();
            return false;
        }
        return true;
    }
    Image img;
    if (!capture_scaled(img, scale, error)) return false;
    simulate_color_vision(img, mode);
    auto r = save_png(img, path);
    if (!r.ok()) {
        if (error) *error = r.error().to_string();
        return false;
    }
    return true;
}

Json Engine::state(const Json& query) {
    Impl& I = *impl_;
    World& w = I.world;
    bool includeDefaults = query.value("includeDefaults", false);
    std::size_t maxEntities = std::size_t(std::max(0, query.value("maxEntities", 200)));
    std::vector<std::string> comps;
    if (query.contains("components") && query["components"].is_array())
        for (const Json& c : query["components"])
            if (c.is_string()) comps.push_back(to_lower(c.get<std::string>()));
    std::vector<Entity> list;
    Json missing = Json::array();
    if (query.contains("entities") && query["entities"].is_array()) {
        std::size_t at = 0;
        for (const Json& id : query["entities"]) {
            if (!id.is_string())
                throw CommandError("invalid_argument",
                                   "/entities/" + std::to_string(at) + " is " + id.dump() + ", not an entity id.",
                                   "Give a list of entity id strings, e.g. {\"entities\":[\"hero\",\"door\"]}.");
            ++at;
            Entity e = w.find(id.get<std::string>());
            if (e)
                list.push_back(e);
            else
                missing.push_back(id);
        }
    } else {
        list = w.entities();
    }
    Json ents = Json::array();
    EntityJsonOptions eo;
    eo.includeChildren = false;
    eo.includeDefaults = includeDefaults;
    eo.includeRuntime = true;
    for (Entity e : list) {
        if (ents.size() >= maxEntities) break;
        Json j = entity_to_json(w, e, eo);
        if (Entity p = w.parent(e)) j["parent"] = w.id_of(p);
        if (!comps.empty() && j.contains("components")) {
            Json filtered = Json::object();
            for (auto it = j["components"].begin(); it != j["components"].end(); ++it)
                if (std::find(comps.begin(), comps.end(), to_lower(it.key())) != comps.end()) filtered[it.key()] = *it;
            j["components"] = filtered;
        }
        ents.push_back(std::move(j));
    }

    Json out = Json::object();
    out["frame"] = I.frame;
    out["time"] = w.time();
    out["scene"] = I.currentScene;
    out["paused"] = I.paused;
    out["entityCount"] = w.entity_count();
    out["entities"] = ents;
    if (ents.size() < list.size()) out["truncated"] = true;
    if (!missing.empty()) out["missingEntities"] = missing;
    // false when the list of entities is cut by maxEntities or names an entity that does not exist (what the recent
    // logs and script errors show is a window by design, not part of this).
    out["complete"] = ents.size() >= list.size() && missing.empty();
    out["physics"] = I.physics.debug_state(w);
    Json errs = Json::array();
    for (const ScriptError& e : I.scripts.errors()) errs.push_back(script_error_json(e));
    out["scriptErrors"] = errs;
    Json issues = Json::array();
    for (const std::string& s : I.sceneIssues) issues.push_back(s);
    out["sceneIssues"] = issues;
    Json logs = Json::array();
    // The script budget's warning carries measured milliseconds (a loaded machine logs it, a fast one does not): it stays
    // out of the dump (game.logs, play.report and the console show it). Taken before the cut to 50, so it never pushes a real
    // warning out.
    std::vector<LogEntry> kept;
    for (const LogEntry& l : recent_logs(200, LogLevel::Warn, I.logSeqAtInit))
        if (l.category != kScriptBudgetLogCategory) kept.push_back(l);
    if (kept.size() > 50) kept.erase(kept.begin(), kept.end() - 50);
    for (const LogEntry& l : kept) {
        // Only this engine's logs, and no wall-clock time / global seq: state dumps must be reproducible.
        logs.push_back(Json::object({{"frame", l.frame},
                                     {"level", log_level_name(l.level)},
                                     {"category", l.category},
                                     {"message", l.message}}));
    }
    out["recentLogs"] = logs;
    if (I.renderer) {
        Json rs = I.renderer->stats(false).to_json();
        if (rs.is_object()) rs.erase("cpuMs");
        out["renderStats"] = rs;
    } else {
        out["renderStats"] = nullptr;
    }
    if (I.cfg.renderMode == RenderMode::OnDemand) out["renderedFrame"] = I.renderedFrame;
    out["audio"] = I.audio.stats();
    out["input"] = I.input.snapshot();
    return out;
}

// ScriptHost
std::string Engine::load_scene_json_now(const Json& scene, std::string_view sourceName) {
    std::string err;
    return impl_->load_scene_json_impl(scene, sourceName, &err) ? std::string()
                                                                : (err.empty() ? "scene load failed" : err);
}
World& Engine::world() { return impl_->world; }
int Engine::update_tile_rules() { return impl_->tileRules.update(impl_->world); }
Input& Engine::input() { return impl_->input; }
Audio& Engine::audio() { return impl_->audio; }
Physics& Engine::physics() { return impl_->physics; }
// Scripts reach the renderer for camera helpers (screen<->world conversion, screen size). In OnDemand mode those need
// the camera of a drawn frame, so the first access after simulated-but-undrawn frames draws the current state.
Renderer* Engine::renderer() {
    // No draw needed here: camera queries (world_to_screen, screen_to_world...) are refreshed by
    // Renderer::update, which runs every simulated frame even when drawing is skipped (OnDemand).
    return impl_->renderer.get();
}
UiSystem* Engine::ui() { return &impl_->ui; }
CommandRegistry& Engine::commands() { return impl_->commands; }
void Engine::set_design_to_window(std::function<Vec2(Vec2)> mapper) {
    impl_->ui.set_design_to_window(mapper);  // the IME caret rectangle (fa/platform/ime.h)
    impl_->designToWindow = std::move(mapper);
}

Vec2 Engine::design_size() const { return impl_->design_size(); }
void Engine::storage_key_material(std::string& secret, std::string& gameId) const {
    gameId = impl_->project.id;
    const Json& raw = impl_->project.raw;
    if (auto st = raw.find("storage"); st != raw.end() && st->is_object())
        if (auto sec = st->find("encryptionSecret"); sec != st->end() && sec->is_string())
            secret = sec->get<std::string>();
    // A release export put the secret into the player slot and took it out of the packed factoria.json
    // (docs/scripting/SCRIPTING_UI_SCENES.md, "Encrypted saves"): the slot wins, factoria.json is the dev run and the unpatched player.
    if (auto fromSlot = player_slot_storage_secret()) {
        secret = std::move(*fromSlot);
    }
}
std::string Engine::storage_secret_store_app() const { return impl_->project.id; }
Json Engine::project_settings() const {
    Json j = impl_->project.to_json_redacted();
    j["seed"] = impl_->cfg.seed;  // the effective run seed (scripts reseed test files with it)
    return j;
}
double Engine::fixed_dt() const { return impl_->fixedDt; }
WindowControl* Engine::window() { return impl_->appWindow.get(); }
Clipboard* Engine::clipboard() { return &impl_->clipboard; }
// Starts the recorder at the current frame with what is held now. `withHttp`: the answers of http.fetch go into the replay too
// (input.record); a score proof's recording is not a session log and keeps none (the validator's replay has no network).
namespace {
void start_recording(Engine::Impl& I, bool withHttp) {
    const std::uint64_t f = I.frame;
    I.recorder.start(f);
    I.platform.log_http(false);
    if (withHttp) I.platform.log_http(true);
    const CalendarDate today = I.scripts.today();
    I.recorder.set_date(today.iso(), today.utcOffsetMinutes, today.iso_time());
    // What is held now is part of the session: the replay starts from nothing.
    const Input& in = I.input;
    for (int k = 1; k < int(Key::Count); ++k)
        if (in.key_down(Key(k))) I.recorder.key(f, Key(k), true);
    I.recorder.mouse_position(f, in.mouse_position());
    for (MouseButton b : {MouseButton::Left, MouseButton::Right, MouseButton::Middle})
        if (in.mouse_down(b)) I.recorder.mouse_button(f, b, true);
    for (int p = 0; p < kMaxGamepads; ++p) {
        if (!in.gamepad_connected(p)) continue;
        I.recorder.gamepad_connected(f, p, true);
        for (int b = 0; b < int(GamepadButton::Count); ++b)
            if (in.gamepad_down(p, GamepadButton(b))) I.recorder.gamepad_button(f, p, GamepadButton(b), true);
        for (int a = 0; a < int(GamepadAxis::Count); ++a)
            if (const float v = in.gamepad_raw_axis(p, GamepadAxis(a)); v != 0.0f)
                I.recorder.gamepad_axis(f, p, GamepadAxis(a), v);
    }
    for (const Touch& t : in.touches()) I.recorder.touch_begin(f, t.id, t.position);
    for (const std::string& name : in.action_overrides())
        I.recorder.action(f, name, true);  // game.input actions held now
    if (in.xr_tracking().state != xr::SessionState::Off) I.recorder.xr_tracking(f, in.xr_tracking());
    if (in.xr_room()) I.recorder.xr_room(f, nullptr, in.xr_room());
    if (in.xr_anchors()) I.recorder.xr_anchors(f, in.xr_anchors());
}
}  // namespace

void Engine::start_input_recording() {
    Impl& I = *impl_;
    I.scoreRecording =
        false;  // a recording of the user's: it replaces the proof's, which then says it is not the whole run
    start_recording(I, true);
}
Json Engine::stop_input_recording() {
    Impl& I = *impl_;
    if (I.recorder.recording())
        for (const HttpLogEntry& e : I.platform.take_http_log())
            I.recorder.http(e.frame, e.answer);  // the answered requests
    I.platform.log_http(false);
    I.recorder.stop();
    return I.recorder.input();
}
bool Engine::input_recording() const { return impl_->recorder.recording(); }
std::size_t Engine::input_recording_frames() const { return impl_->recorder.frame_count(); }
Json Engine::recorded_input() const { return impl_->recorder.input(); }
Json Engine::captured_scores() const { return impl_->scoreCapture ? impl_->scoreCapture->list() : Json::array(); }
void Engine::log_clipboard_reads(bool on) { impl_->clipboard.log_reads(on); }
std::vector<std::string> Engine::take_clipboard_reads() { return impl_->clipboard.take_reads(); }

double Engine::render_scale() const { return impl_->renderer ? impl_->heldScale : ScriptHost::render_scale(); }

std::string Engine::set_render_scale(double scale) {
    Impl& I = *impl_;
    if (!I.renderer) return ScriptHost::set_render_scale(scale);  // no graphics: remembered, nothing to resize
    std::string err;
    // The player's option, not a size: with the upscaler's quality it gives the render scale, below 1 the game is drawn smaller and brought
    // back to the design size, the HUD and UI drawn over it at that size (apply_render_scale), so a screenshot of it is the design size.
    if (!hold(scale, true, &err)) return err;
    return std::string();
}

std::string Engine::set_upscaler(const Json& value, const std::string& where) {
    // While a preset is on, a change of the game is a change of the game's own setting: what `custom` goes back to is the setting from before
    // the preset with the keys of `value` over it (a partial change keeps the project's mode and quality), not the preset's value.
    std::optional<render::UpscalerSettings> own;
    if (!impl_->applyingPreset && impl_->upscalerBeforePreset) {
        auto r = render::parse_upscaler_settings(value, where, *impl_->upscalerBeforePreset);
        if (r.ok()) own = r.value();
    }
    std::string err = ScriptHost::set_upscaler(value, where);
    if (err.empty() && own) impl_->upscalerBeforePreset = *own;
    if (err.empty() && impl_->renderer) {
        impl_->renderer->set_upscaler(upscaler());
        impl_->apply_render_scale();  // the quality and the mode decide the render scale and the stage
        impl_->renderStale = true;
    }
    return err;
}

std::string Engine::set_low_res(const Json& value, const std::string& where) {
    std::string err = ScriptHost::set_low_res(value, where);
    if (err.empty() && impl_->renderer) {
        impl_->apply_render_scale();  // hands the setting to the renderer and decides the stage
        impl_->renderStale = true;
    }
    return err;
}

std::string Engine::set_screen(const Json& value, const std::string& where) {
    std::string err = ScriptHost::set_screen(value, where);
    if (err.empty() && impl_->renderer) {
        impl_->apply_render_scale();  // hands the setting to the renderer
        impl_->renderStale = true;
    }
    return err;
}

std::string Engine::set_latency(const Json& value, const std::string& where) {
    auto parsed = render::parse_latency_settings(value, where, impl_->latency);
    if (!parsed.ok()) return parsed.error().to_string();
    impl_->latency = parsed.value();
    if (impl_->renderer && impl_->windowed && !impl_->cfg.editorMode) impl_->renderer->set_latency(impl_->latency);
    return std::string();
}

const render::LatencySettings& Engine::latency() const { return impl_->latency; }

Json Engine::latency_status() {
    Json j;
    if (impl_->renderer) {
        j = impl_->renderer->latency_status();
        if (!(impl_->windowed && !impl_->cfg.editorMode) && impl_->latency.mode != render::LatencyMode::Off) {
            j["mode"] = std::string(render::latency_mode_name(impl_->latency.mode));
            j["boost"] = impl_->latency.boost;
            j["driver"] = "none";
            j["reason"] = "The latency setting acts in a game window only: this run is headless or the editor's own "
                          "loop, so nothing is paced.";
        }
        return j;
    }
    j = render::latency_to_json(impl_->latency);
    j["driver"] = "none";
    j["reason"] =
        impl_->latency.mode == render::LatencyMode::Off
            ? std::string()
            : std::string("No renderer: the engine runs with graphics=false, so the setting is only remembered.");
    j["modes"] = Json::object();
    return j;
}

Json Engine::latency_report() { return impl_->renderer ? impl_->renderer->latency_report() : Json::object(); }

std::string Engine::set_frame_generation(const Json& value, const std::string& where) {
    auto parsed = render::parse_frame_gen_settings(value, where, impl_->frameGeneration);
    if (!parsed.ok()) return parsed.error().to_string();
    impl_->frameGeneration = parsed.value();
    if (impl_->renderer && impl_->windowed && !impl_->cfg.editorMode)
        impl_->renderer->set_frame_generation(impl_->frameGeneration);
    return std::string();
}

const render::FrameGenSettings& Engine::frame_generation() const { return impl_->frameGeneration; }

Json Engine::frame_generation_status() {
    Json j;
    if (impl_->renderer) {
        j = impl_->renderer->frame_generation_status();
        if (!(impl_->windowed && !impl_->cfg.editorMode) && impl_->frameGeneration.mode != render::FrameGenMode::Off) {
            j["mode"] = std::string(render::frame_gen_mode_name(impl_->frameGeneration.mode));
            j["minBaseFps"] = impl_->frameGeneration.minBaseFps;
            j["provider"] = "none";
            j["state"] = "refused";
            j["reason"] =
                "Frame generation acts in a game window only: this run is headless or the editor's own loop, so "
                "nothing is generated.";
        }
        return j;
    }
    j = render::frame_gen_to_json(impl_->frameGeneration);
    j["provider"] = "none";
    j["state"] = impl_->frameGeneration.mode == render::FrameGenMode::Off ? "off" : "refused";
    j["reason"] =
        impl_->frameGeneration.mode == render::FrameGenMode::Off
            ? std::string()
            : std::string("No renderer: the engine runs with graphics=false, so the setting is only remembered.");
    j["modes"] = Json::object();
    return j;
}

Json Engine::frame_generation_report() {
    return impl_->renderer ? impl_->renderer->frame_generation_report() : Json::object();
}

std::string Engine::set_ray_tracing(const Json& value, const std::string& where) {
    auto parsed = render::parse_ray_tracing_settings(value, where, impl_->rayTracing);
    if (!parsed.ok()) return parsed.error().to_string();
    impl_->rayTracing = parsed.value();
    if (impl_->renderer) impl_->renderer->set_ray_tracing(impl_->rayTracing);  // takes effect at the next frame
    return std::string();
}

const render::RayTracingSettings& Engine::ray_tracing() const { return impl_->rayTracing; }

std::string Engine::set_path_tracer(const Json& value, const std::string& where) {
    auto parsed = render::parse_path_tracer_settings(value, where, impl_->pathTracer);
    if (!parsed.ok()) return parsed.error().to_string();
    impl_->pathTracer = parsed.value();
    if (impl_->renderer) impl_->renderer->set_path_tracer(impl_->pathTracer);  // takes effect at the next frame
    impl_->renderStale = true;
    return std::string();
}

const render::PathTracerSettings& Engine::path_tracer() const { return impl_->pathTracer; }

Json Engine::path_tracer_status() {
    Json j = render::path_tracer_to_json(impl_->pathTracer);
    // Whether the device could trace: the same row as render.ray_tracing.
    bool supported = false;
    std::string why = "No renderer: the engine runs with graphics=false, so nothing is known about a GPU.";
    if (impl_->renderer) {
        why.clear();
        const Json report = impl_->renderer->supports_report();
        auto features = report.find("features");
        if (features != report.end() && features->is_array()) {
            for (const Json& f : *features) {
                if (!f.is_object() || !f.contains("name") || !f["name"].is_string() ||
                    f["name"].get<std::string>() != "raytracing")
                    continue;
                supported = f.contains("supported") && f["supported"].is_boolean() && f["supported"].get<bool>();
                if (f.contains("status") && f["status"].is_string()) why = f["status"].get<std::string>();
                break;
            }
        }
    }
    j["supported"] = supported;
    render::PathTracerStatus st;
    if (impl_->renderer) st = impl_->renderer->path_tracer_status();
    const bool active = impl_->pathTracer.enabled && supported && st.active && st.failure.empty();
    j["active"] = active;
    j["samples"] = st.samples;
    j["width"] = st.width;
    j["height"] = st.height;
    j["resets"] = st.resets;
    j["lastReset"] = st.lastReset;
    if (!impl_->pathTracer.enabled)
        j["reason"] = std::string();
    else if (!supported)
        j["reason"] =
            (why.empty() ? std::string("This device cannot trace rays (render.supports raytracing says why).") : why) +
            " The picture stays the raster one; choose a backend that traces with graphics.backend "
            "(d3d12, vulkan or metal).";
    else if (!st.failure.empty())
        j["reason"] =
            "This device can trace rays, but the path tracer could not run and the raster picture shows: " + st.failure;
    else if (active)
        j["reason"] = "Traced: " + std::to_string(st.samples) + " samples per pixel so far" +
                      (st.lastReset.empty() ? std::string() : " (restarted: " + st.lastReset + ")") + ".";
    else
        j["reason"] = "On, but no frame drew the path tracer yet: it replaces the lit colour of the main camera, and "
                      "needs a scene with a camera and meshes.";
    return j;
}

Json Engine::ray_tracing_status() {
    Json j = render::ray_tracing_to_json(impl_->rayTracing);
    // Whether the device could trace, from the same rows as render.supports. Without a renderer nothing is known.
    bool supported = false;
    std::string why = "No renderer: the engine runs with graphics=false, so nothing is known about a GPU.";
    if (impl_->renderer) {
        why.clear();
        const Json report = impl_->renderer->supports_report();
        auto features = report.find("features");
        if (features != report.end() && features->is_array()) {
            for (const Json& f : *features) {
                if (!f.is_object() || !f.contains("name") || !f["name"].is_string() ||
                    f["name"].get<std::string>() != "raytracing")
                    continue;
                supported = f.contains("supported") && f["supported"].is_boolean() && f["supported"].get<bool>();
                if (f.contains("status") && f["status"].is_string()) why = f["status"].get<std::string>();
                break;
            }
        }
    }
    j["supported"] = supported;
    // The shadows (the sun's and up to three local lights'), the ambient occlusion, the reflections (sharp and glossy), the translucency and the global illumination draw with rays (M79): an effect that is on,
    // on a device that traces, is active. Whether this frame has a sun that casts a shadow is the scene's business, and the reason says so.
    // An effect whose kernel the driver rejected (or whose prepass does not match the output) draws its raster version: it is not active.
    // M79-P6a: the graphics preset only caps what the project asked for (graphics.preset; QualityLimits::rt*): `rt` is what is drawn.
    // The preset's table, not impl_->graphicsLimits: the rt knobs are not capped by the GPU, and a headless run (no renderer to resolve
    // the preset) answers the same.
    const render::RayTracingSettings rt = render::apply_quality_to_ray_tracing(
        impl_->rayTracing, render::graphics_preset_table(impl_->graphicsPreset).limits);
    const std::string failure = impl_->renderer ? impl_->renderer->ray_tracing_failure() : std::string();
    const bool shadowsOn = rt.shadows != render::RtShadows::Off;
    const bool aoOn = rt.ao;
    const bool reflectionsOn = rt.reflections;
    int localCandidates = 0, localTraced = 0;
    if (impl_->renderer) impl_->renderer->ray_tracing_local_shadows(localCandidates, localTraced);
    const bool translucencyOn = rt.translucency;
    const bool giProbesOn = rt.gi == render::RtGi::Probes;
    const bool giPixelOn = rt.gi == render::RtGi::PerPixel;
    render::RtGiStatus giStatus;
    render::RtGiPixelStatus giPixelStatus;
    if (impl_->renderer) {
        giStatus = impl_->renderer->ray_tracing_gi_status();
        giPixelStatus = impl_->renderer->ray_tracing_gi_pixel_status();
    }
    const bool active = rt.enabled && supported &&
                        (shadowsOn || aoOn || reflectionsOn || translucencyOn || giProbesOn || giPixelOn) &&
                        failure.empty();
    j["active"] = active;
    // M79-P6a: what the graphics preset allows. `effective` is the setting after the caps (the same keys as the setting itself); it is
    // the setting when `capped` is false (custom, ultra, or a project that asks for less than the preset allows).
    const bool presetCapped = rt != impl_->rayTracing;
    j["presetCap"] = Json::object({{"preset", std::string(render::graphics_preset_name(impl_->graphicsPreset))},
                                   {"capped", presetCapped},
                                   {"effective", render::ray_tracing_to_json(rt)}});
    j["pathTracer"] = path_tracer_status();
    // M79-P2a-3: the shadows of point, spot and area lights (render::kRtLocalShadowMaxLights per camera); the counts are those of the last whole frame.
    // M125: in mode "many" the object says what the reservoirs did; `mode` is the setting under the preset's caps.
    render::RtManyStatus many;
    if (impl_->renderer) many = impl_->renderer->ray_tracing_many_status();
    const bool manyOn = render::rt_many_lights_wanted(rt);
    const bool manyActive = manyOn && supported && many.active;
    std::string manyReason;
    if (manyOn && !manyActive)
        manyReason = !supported            ? std::string("this device cannot trace rays")
                     : many.reason.empty() ? std::string("no frame has been drawn yet")
                                           : many.reason;
    else if (!manyOn && render::rt_many_lights_wanted(impl_->rayTracing))
        manyReason = "the graphics preset \"" + std::string(render::graphics_preset_name(impl_->graphicsPreset)) +
                     "\" does not allow localShadows \"many\" (presetCap.effective)";
    j["localShadows"] = Json::object({{"mode", std::string(render::rt_local_shadows_name(rt.localShadows))},
                                      {"cap", render::kRtLocalShadowMaxLights},
                                      {"candidates", shadowsOn && active ? localCandidates : 0},
                                      {"traced", shadowsOn && active ? localTraced : 0},
                                      {"active", manyActive},
                                      {"reason", manyReason},
                                      {"lights", manyActive ? many.lights : 0},
                                      {"emitters", manyActive ? many.emitters : 0},
                                      {"raysPerPixel", manyActive ? many.raysPerPixel : 0},
                                      {"denoiser", manyActive ? many.denoiser : std::string()}});
    // M79-P4a: the realtime GI probes updated by rays (gi "probes"), as of the last whole frame. `active` is true when that frame updated probes.
    {
        const bool giActive = rt.enabled && supported && giProbesOn && giStatus.active;
        std::string giReason;
        if (giProbesOn && rt.enabled && !giActive)
            giReason = !supported ? std::string("this device cannot trace rays")
                       : giStatus.reason.empty()
                           ? std::string("no frame has been drawn yet with a RealtimeGI component in the scene")
                           : giStatus.reason;
        else if (rt.enabled && impl_->rayTracing.gi == render::RtGi::Probes)
            giReason = "the graphics preset \"" + std::string(render::graphics_preset_name(impl_->graphicsPreset)) +
                       "\" does not allow gi \"probes\" (presetCap.effective.gi); the raster captures update the grids";
        // `wanted`: gi "probes" is on after the preset's caps (a preset that caps gi leaves it false, presetCap says so).
        j["giProbes"] = Json::object({{"active", giActive},
                                      {"wanted", rt.enabled && giProbesOn},
                                      {"reason", giReason},
                                      {"grids", giActive ? giStatus.grids : 0},
                                      {"probesPerFrame", giActive ? giStatus.probesPerFrame : 0},
                                      {"budget", giActive ? giStatus.budget : 0}});
    }
    // M79-P4b-1: the bounce traced for every pixel (gi "perPixel"), as of the last whole frame. `active` is true when that frame's
    // lit meshes read the denoised bounce (or the noisy one while the denoiser refused).
    {
        const bool pixelActive = rt.enabled && supported && giPixelOn && giPixelStatus.active;
        std::string pixelReason;
        if (giPixelOn && rt.enabled && !pixelActive)
            pixelReason = !supported                     ? std::string("this device cannot trace rays")
                          : giPixelStatus.reason.empty() ? std::string("no frame has been drawn yet")
                                                         : giPixelStatus.reason;
        else if (rt.enabled && impl_->rayTracing.gi == render::RtGi::PerPixel)
            pixelReason = "the graphics preset \"" + std::string(render::graphics_preset_name(impl_->graphicsPreset)) +
                          "\" does not allow gi \"perPixel\" (presetCap.effective.gi); the probes and the ambient "
                          "light the meshes";
        // `wanted`: gi "perPixel" is on after the preset's caps (a preset that caps gi leaves it false, presetCap says so).
        j["giPixel"] =
            Json::object({{"active", pixelActive}, {"wanted", rt.enabled && giPixelOn}, {"reason", pixelReason}});
    }
    // M79-P4b-2: who denoises the signals of the effects that have a noisy one, as of the last whole frame: "rayReconstruction" (DLSS Ray
    // Reconstruction took the signal: the lit picture shows the noisy image and the upscaler cleans it), "engine" (the engine's own denoiser) or
    // "off" (the effect is off, or the last frame traced no such signal on any camera). The AO's and the shadows' signals always stay with the engine's
    // denoiser. `reason` is empty unless render.upscaler rayReconstruction is on and an effect that makes a signal is on without Ray Reconstruction taking
    // all of them (or, with it taking the reflections, its hit distance guide is left out).
    {
        render::RtDenoiserStatus ds;
        if (impl_->renderer) ds = impl_->renderer->ray_tracing_denoiser_status();
        const bool tracing = rt.enabled && supported;
        // "off" for a signal the last frame did not record: the effect is off, or no camera traced it (a camera with no prepass, a refused kernel).
        const auto who = [&](bool on, bool traced, bool rr) {
            return std::string(!tracing || !on || (ds.settled && !traced && !rr) ? "off"
                               : rr                                              ? "rayReconstruction"
                                                                                 : "engine");
        };
        const bool asked =
            impl_->renderer && impl_->renderer->upscaler().rayReconstruction && tracing && (reflectionsOn || giPixelOn);
        std::string denoiserReason;
        if (asked) {
            denoiserReason = ds.reason;
            if (denoiserReason.empty() && !ds.reflectionsRr && !ds.giRr) {
                // Ray Reconstruction took nothing and no frame said why: either no frame has been drawn yet, or the last one traced none of the signals.
                denoiserReason =
                    !ds.settled ? std::string("no frame has been drawn yet with Ray Reconstruction")
                    : ds.reflectionsTraced || ds.giTraced
                        ? std::string("the last frame left the signals to the engine's denoiser without a reason (no "
                                      "camera was the one DLSS resolves, or DLSS did not draw it)")
                        : std::string("the last frame traced no reflections or per-pixel GI that Ray Reconstruction "
                                      "could take (no camera could trace them: see giPixel.reason "
                                      "and reason)");
            }
        }
        j["denoiser"] = Json::object({{"reflections", who(reflectionsOn, ds.reflectionsTraced, ds.reflectionsRr)},
                                      {"gi", who(giPixelOn, ds.giTraced, ds.giRr)},
                                      {"reason", denoiserReason}});
    }
    if (!impl_->rayTracing.enabled)
        j["reason"] = std::string();
    else if (!supported)
        j["reason"] =
            why.empty() ? std::string("This device cannot trace rays (render.supports raytracing says why).") : why;
    else if (!failure.empty())
        j["reason"] =
            "This device can trace rays, but an effect could not run and draws its raster version: " + failure;
    else if (active) {
        std::string what;
        const auto add = [&what](const std::string& part) { what += (what.empty() ? "" : " and ") + part; };
        if (shadowsOn)
            add(std::string("the shadow of the directional light that has castShadows, on the main camera (the one "
                            "whose meshes are the traced scene's; ") +
                (rt.shadows == render::RtShadows::Soft
                     ? "shadows \"soft\" casts raysPerPixel rays over the sun's angular size and denoises them"
                     : "shadows \"hard\" casts one ray per pixel") +
                (manyOn ? std::string("; every point, spot and area light is lit and shadowed by rays that choose "
                                      "among them (localShadows \"many\"): ") +
                              (manyActive ? "the last frame drew it)" : "not drawn: " + manyReason + ")")
                        : "; the point, spot and area lights that cast shadows are traced too, the " +
                              std::to_string(render::kRtLocalShadowMaxLights) +
                              " most important ones of each camera (by brightness, range and distance), the others "
                              "keep their shadow maps; the last frame traced " +
                              std::to_string(localTraced) + " of " + std::to_string(localCandidates) + " that asked)"));
        if (aoOn)
            add("the ambient occlusion of the main camera (the one whose meshes are the traced scene's; rays around "
                "the surface's normal, denoised; the radius and intensity are the screen-space occlusion's)");
        if (reflectionsOn)
            add("the reflections of the surfaces smoother than roughness 0.65 (one mirror ray per pixel under 0.25, "
                "raysPerPixel denoised glossy rays up to 0.65; the rougher ones, and the pixels whose rays leave the "
                "scene, keep the screen-space reflections and the probes)");
        if (translucencyOn)
            add("the refraction through glass and liquids (a ray bent at every interface, up to six, tinted by the "
                "volume; where it cannot trace a pixel the screen-space refraction stays)");
        if (giProbesOn)
            add(std::string("the realtime GI probes of the RealtimeGI components (rays update ") +
                (giStatus.active
                     ? std::to_string(giStatus.probesPerFrame) + " probes in the last frame"
                     : std::string(
                           "no probe updated by rays in the last frame (the raster captures keep the grids): ") +
                           giStatus.reason) +
                "; the lit meshes read the grids as they always did)");
        if (giPixelOn)
            add(std::string("the indirect diffuse light of every pixel of the main camera (raysPerPixel cosine "
                            "rays bounce once, a hit adds the probe grids' or the ambient light, the result is "
                            "denoised and replaces the probes' and the ambient term of the lit meshes; ") +
                (giPixelStatus.active ? std::string("the last frame drew it")
                                      : "the last frame kept the probes and the ambient: " + giPixelStatus.reason) +
                ")");
        j["reason"] = "Traced: " + what + ".";
    } else
        j["reason"] = "This device can trace rays, but no effect that draws with rays is on (shadows, ao, "
                      "reflections, translucency and gi \"probes\" or \"perPixel\" are made so far).";
    if (presetCapped && impl_->rayTracing.enabled && supported)
        j["reason"] = j["reason"].get<std::string>() + " The graphics preset \"" +
                      std::string(render::graphics_preset_name(impl_->graphicsPreset)) +
                      "\" caps what the project asks for (presetCap.effective is what is drawn); `graphics.preset "
                      "{\"name\":\"custom\"}` or a higher preset lifts the cap.";
    return j;
}

std::string Engine::set_dynamic_resolution(const Json& value, const std::string& where) {
    std::string err = ScriptHost::set_dynamic_resolution(value, where);
    if (err.empty()) {
        impl_->sync_dynamic_resolution();
        impl_->renderStale = true;
    }
    return err;
}

render::DynamicResolutionState Engine::dynamic_resolution_state() const {
    const Impl& I = *impl_;
    render::DynamicResolutionState st;
    if (I.refreshHz > 0.0) {
        st.refreshHz = I.refreshHz;
        st.refreshSource = I.refreshSource;
    }
    const render::DynamicResolutionSettings& s = I.dynRes.settings();
    if (!s.enabled) return st;
    st.scale = I.dynamic_factor();
    st.frameMs = I.dynRes.smoothedMs();
    st.targetMs = I.xrTargetMs > 0.0 ? I.xrTargetMs : render::dynamic_target_ms(s, I.refreshHz);
    st.source = I.dynSource;
    return st;
}

void Engine::set_display_refresh_hz(std::optional<double> hz) { impl_->injectedRefreshHz = hz; }

void Engine::set_dynamic_resolution_gpu_ms(std::optional<double> ms) { impl_->injectedGpuMs = ms; }

void Engine::set_dynamic_resolution_frame_ms(std::optional<double> ms) {
    impl_->injectedFrameMs = ms;
    impl_->sync_dynamic_resolution();
}

render::UpscalerMode Engine::effective_upscaler_mode() const {
    return impl_->renderer ? impl_->renderer->effective_upscaler_mode() : ScriptHost::effective_upscaler_mode();
}

render::UpscalerCaps Engine::upscaler_caps() const {
    // No renderer: what a GPU would draw for a game with one full-window camera and a history that fits (the milestone rule: a
    // headless run and a test report what a player would see). MetalFX is what the default Metal GPU of this machine offers (asked once;
    // false on every build that does not draw with Metal): on an Apple build where it is available, auto and metalfx report "metalfx".
    static const render::MetalFxHere mfx = render::metalfx_available_here();
    render::UpscalerCaps caps;
    caps.spatial = true;
    caps.temporal = true;
    caps.multiCamera = false;
    caps.metalfx = mfx.available;
    caps.metalfxTemporal = mfx.temporal;
    // The vendor SDK upscalers (DLSS, XeSS, FSR) stay false here: they need a renderer to probe the GPU and load the SDK library, so a
    // headless run reports spatial or temporal for them (M78).
    caps.pixelArt = impl_->project.scaleMode == ScaleMode::PixelPerfect;
    // Low-resolution rendering draws no upscaler: stretch. A scale held as a size (--render-scale, the recorder) turns it off in apply_render_scale, but
    // a size can only be held with a renderer (hold_render_scale refuses without one), so here the scale that will be used is always the player's.
    caps.lowRes = low_res().enabled;
    return caps;
}

void Engine::device_overridden(const Json& device) {
    MusicDeviceProfile music;
    music.formFactor = device.value("formFactor", std::string("desktop"));
    music.tier = device.value("tier", std::string("high"));
#if defined(__EMSCRIPTEN__)
    music.web = true;
#endif
    impl_->audio.set_music_device(music);
}

Json Engine::device_info() const {
    const Impl& I = *impl_;
    if (!I.appWindow) return ScriptHost::device_info();  // headless runs, tests, the editor: fixed values
    std::string form = "desktop";
    if (app_is_mobile()) {
        int w = 0, h = 0;
        app_window_size(w, h);  // logical pixels: a tablet is 600 or more on its short side
        form = std::min(w, h) >= 600 ? "tablet" : "phone";
    }
    const double memoryGB = std::round(double(total_memory_bytes()) / (1024.0 * 1024.0 * 1024.0) * 10.0) / 10.0;
    const std::string backend = Renderer::backend_name();
    std::string tier = "medium";  // unknown memory (web) stays here
    if (backend == "dummy")
        tier = "low";
    else if (memoryGB > 0)
        tier = memoryGB < 3.5 ? "low" : (memoryGB < 7.5 || (form != "desktop" && memoryGB < 5.5)) ? "medium" : "high";
    // The Steam plugin knows for sure when Steam is up; without it the SteamDeck=1 environment variable that Steam sets for the
    // games it starts on a Deck (and "SteamDeck=0" in a launch option turns off) is the answer.
    bool steamDeck = I.pluginSteamDeck == 1;
    if (I.pluginSteamDeck < 0) {
        const char* env = std::getenv("SteamDeck");
        steamDeck = env && std::string_view(env) == "1";
    }
    return Json::object({{"formFactor", form},
                         {"gpuBackend", backend},
                         {"memoryGB", memoryGB},
                         {"tier", tier},
                         {"steamDeck", steamDeck},
                         {"handheld", steamDeck || form != "desktop"}});
}

bool Engine::geometry_cache_box(Entity e, Vec3& lo, Vec3& hi) {
    Impl& I = *impl_;
    if (!feature_on(player_features(), Feature::Mesh3D)) return false;
    const GeometryCache* gc = I.world.get<GeometryCache>(e);
    if (!gc) return false;
    const std::shared_ptr<const GeoCache> cache = I.geoCaches.get(gc->cache);
    return cache && geometry_cache_bounds(*gc, *cache, lo, hi);
}

Json Engine::render_stats_now() {
    Impl& I = *impl_;
    if (!I.renderer) return Json();
    render_now();  // a headless test may not have drawn a frame yet (OnDemand, or before the first step)
    Json j = I.renderer->stats(false).to_json();
    j.erase("cpuMs");  // wall-clock: not for scripts that must stay reproducible
    j["textureMB"] = std::round(double(I.renderer->texture_bytes()) / (1024.0 * 1024.0) * 100.0) / 100.0;
    if (const render::TextureStreamingStats ts = I.renderer->texture_streaming_stats(); ts.enabled) {
        const auto mb = [](std::uint64_t bytes) {
            return std::round(double(bytes) / (1024.0 * 1024.0) * 100.0) / 100.0;
        };
        j["textureStreaming"] = Json::object({{"textures", ts.textures},
                                              {"residentMB", mb(ts.residentBytes)},
                                              {"wantedMB", mb(ts.wantedBytes)},
                                              {"budgetMB", mb(ts.budgetBytes)},
                                              {"swaps", ts.swaps},
                                              {"pending", ts.pending},
                                              {"failed", ts.failed}});
    }
    if (const render::VirtualTextureStats vt = I.renderer->virtual_texture_stats(); vt.textures > 0) {
        const auto mb = [](std::uint64_t bytes) {
            return std::round(double(bytes) / (1024.0 * 1024.0) * 100.0) / 100.0;
        };
        j["virtualTextures"] = Json::object({{"paging", vt.paging},
                                             {"textures", vt.textures},
                                             {"building", vt.building},
                                             {"resident", vt.residentPages},
                                             {"wanted", vt.wantedPages},
                                             {"missing", vt.missingPages},
                                             {"loading", vt.loadingPages},
                                             {"capacity", vt.capacityPages},
                                             {"uploads", vt.uploads},
                                             {"evictions", vt.evictions},
                                             {"atlasMB", mb(vt.atlasBytes)},
                                             {"coarseMB", mb(vt.coarseBytes)},
                                             {"failed", vt.failed},
                                             {"feedbackReads", vt.feedbackReads}});
    }
    if (const render::SoftwareRaysStats sr = I.renderer->software_rays_stats(); sr.on) {
        const auto mb = [](std::uint64_t bytes) {
            return std::round(double(bytes) / (1024.0 * 1024.0) * 100.0) / 100.0;
        };
        j["softwareRays"] = Json::object({{"instances", sr.instances},
                                          {"pages", sr.pages},
                                          {"updated", sr.updated},
                                          {"pending", sr.pending},
                                          {"dropped", sr.dropped},
                                          {"instancesLost", sr.instancesLost},
                                          {"lightPages", sr.lightPages},
                                          {"unsettled", sr.unsettled},
                                          {"fields", sr.fields},
                                          {"fieldsBuilding", sr.fieldsBuilding},
                                          {"fieldsLeft", sr.fieldsLeft},
                                          {"gpuMB", mb(sr.gpuBytes)},
                                          {"cpuMB", mb(sr.cpuBytes)},
                                          {"fieldMB", mb(sr.fieldBytes)}});
    }
    const double drawnScale =
        I.renderer
            ->render_scale();  // window.renderScale x the upscaler's quality (apply_render_scale); low-resolution rendering: what its size amounts to
    j["width"] = std::max(1, I.renderer->render_width());  // the size of the picture drawn
    j["height"] = std::max(1, I.renderer->render_height());
    j["renderScale"] = std::round(drawnScale * 1000.0) / 1000.0;
    const render::DynamicResolutionState dyn = dynamic_resolution_state();
    j["dynamicScale"] =
        std::round(double(dyn.scale) * 1000.0) / 1000.0;   // the dynamic resolution's factor (1 while off)
    j["frameMs"] = std::round(dyn.frameMs * 10.0) / 10.0;  // the frame time it measures, ms (0 while off)
    return j;
}

double Engine::preload_time_budget_ms() const {
    // A game with a window reads ahead until a few ms of the frame are gone (at least one file); everything else reads one
    // file per frame, so tests, replays and headless runs give the same result on any machine.
    return impl_->windowed && !impl_->cfg.editorMode ? 4.0 : 0.0;
}

void Engine::drop_script_jobs(const std::vector<int>& jobs) {
    for (int id : jobs) impl_->wfcJobs.erase(id);
}

void Engine::drop_script_assemble_jobs(const std::vector<int>& jobs) { drop_assemble_jobs(jobs); }

void Engine::drop_script_background_loads() { impl_->cancel_script_background_loads(); }

Result<int> Engine::Impl::start_background_load(BackgroundLoader::Kind kind, const std::vector<std::string>& paths,
                                                std::optional<Json> props, BackgroundLoader::Origin origin) {
    if (!loader) return make_error("background loading needs a running engine (Engine::init)", "");
    const LoadTrace::ReadingFor reading(traceOwner);
    const jobs::OwnerScope jobScope(&jobOwner);
    auto r = loader->start(kind, paths, std::move(props), origin, loadTrace.get());
    if (r && kind == BackgroundLoader::Kind::SceneLoad) {
        // The last request wins: a scene change asked for earlier in this frame does not happen.
        if (pendingTraceTag != 0 && loadTrace) loadTrace->load_cancelled(pendingTraceTag);
        pendingTraceTag = 0;
        pendingLoadId = 0;
        hasPendingScene = false;
        nextProps.reset();
        pendingKeepProps = false;
    }
    return r;
}

Result<int> Engine::background_load_start(int kind, const std::vector<std::string>& paths, const Json* props) {
    const BackgroundLoader::Kind k = kind == 0   ? BackgroundLoader::Kind::ScenePreload
                                     : kind == 1 ? BackgroundLoader::Kind::Assets
                                                 : BackgroundLoader::Kind::SceneLoad;
    std::optional<Json> p;
    if (props && props->is_object()) p = *props;
    return impl_->start_background_load(k, paths, std::move(p), BackgroundLoader::Origin::Script);
}

bool Engine::background_load_cancel(int id) { return impl_->cancel_background_load(id); }

void Engine::background_loads_reset() {
    if (impl_->pendingLoadId != 0)
        impl_->drop_pending_async_switch();  // an async load ready this frame does not switch
    if (impl_->loader) impl_->loader->reset(impl_->loadTrace.get());
}

void Engine::request_scene_change(std::string_view scenePath) {
    impl_->cancel_background_scene_loads();  // the last request wins
    impl_->pendingScene = std::string(scenePath);
    impl_->hasPendingScene = true;
    impl_->nextProps.reset();  // the last request wins, props included
    impl_->pendingKeepProps = false;
}
void Engine::request_scene_change_with_props(std::string_view scenePath, const Json& props) {
    request_scene_change(scenePath);
    impl_->nextProps = props;
}
void Engine::request_scene_reload(std::string_view scenePath) {
    request_scene_change(scenePath);
    impl_->pendingKeepProps = true;
}
std::optional<std::string> Engine::pending_scene_change() const {
    if (!impl_->hasPendingScene) return std::nullopt;
    return impl_->pendingScene;
}
void Engine::cancel_scene_change() { impl_->drop_pending_async_switch(); }
void Engine::apply_scene_change_now() {
    const LoadTrace::ReadingFor reading(impl_->traceOwner);
    impl_->apply_scene_change();
}
void Engine::set_scene_change_guard(std::function<bool(const std::string&)> allow, std::function<void()> done) {
    impl_->sceneChangeAllow = std::move(allow);
    impl_->sceneChangeDone = std::move(done);
}
const Json& Engine::scene_props() const { return impl_->sceneProps; }
void Engine::request_quit() { impl_->quit = true; }
ProfMemory Engine::profile_memory() {
    Impl& I = *impl_;
    ProfMemory m;
    m.processBytes = current_memory_bytes();
    m.peakProcessBytes = peak_memory_bytes();
    m.entities = int(I.world.entity_count());
    m.jsHeapBytes = std::uint64_t(I.scripts.stats().value("memoryBytes", 0LL));
    if (I.renderer) {
        m.textureBytes = I.renderer->texture_bytes();
        m.geometryCacheBytes = I.renderer->stats(false).geometryCacheBytes;
    }
    const Json audio = I.audio.stats();
    m.audioDecodedBytes = std::uint64_t(audio.value("decodedBytes", 0LL));
    m.musicBytes = std::uint64_t(audio.value("musicBytes", 0LL));
    return m;
}

void Engine::profile_gpu(std::vector<double>& msOut, bool* supported, std::string* reason) {
    Renderer* r = impl_->renderer.get();
    if (!r) {
        if (supported) *supported = false;
        if (reason) *reason = "no graphics in this run (a logic-only engine draws nothing)";
        return;
    }
    r->take_gpu_ms(msOut);
    if (supported) *supported = r->gpu_timing_supported(reason);
}

void Engine::profile_latency(std::string* driver, std::string* reason) {
    // The status is a JSON object with every provider's answer: rebuilt when what it depends on changed, not on every frame of a session.
    // The keys are the mode, the boost, the driver that runs and the frame's 64-frame bucket, so a provider that became usable (a library
    // installed, a device lost) with none of the others changed is seen up to 64 frames late (about a second at 60 fps), which the profiler's panel does not mind.
    Impl::LatencyProfileCache& cache = impl_->latencyProfileCache;
    const render::LatencyDriver running =
        impl_->renderer ? impl_->renderer->effective_latency() : render::LatencyDriver::None;
    const std::uint64_t bucket = impl_->frame / 64;
    if (!cache.valid || cache.mode != impl_->latency.mode || cache.boost != impl_->latency.boost ||
        cache.driver != running || cache.bucket != bucket) {
        const Json st = latency_status();
        cache.valid = true;
        cache.mode = impl_->latency.mode;
        cache.boost = impl_->latency.boost;
        cache.driver = running;
        cache.bucket = bucket;
        cache.name = st.value("driver", std::string("none"));
        cache.reason = st.value("reason", std::string());
    }
    const std::string& name = cache.name;
    std::string why = cache.reason;
    if (name == "none" && why.empty())
        why = "render.latency is off (set mode auto, or the one of the GPU's maker: docs/LATENCY.md)";
    else if (name != "none")
        why = "no frame was presented while this was measured";
    if (driver) *driver = name;
    if (reason) *reason = why;
}

double Engine::profile_headset_budget_ms() const {
    const Impl& I = *impl_;
    return I.xrPlay && I.renderer && I.renderer->stereo() ? I.xrPlay->timing().budget_ms() : 0.0;
}

Json Engine::profile_frame_generation() {
    Json j = frame_generation_report();
    if (j.is_object() && !j.empty() &&
        !(j.value("state", std::string()) == "off" && j.value("reason", std::string()).empty()))
        return j;
    // The profiler asks for this every frame: with the setting off nothing is asked of the providers (frame_generation_status probes each SDK,
    // which loads its libraries), so a game that never turns frame generation on never loads one because a profiler is open. With it on and no
    // report yet (the SDK is not running: a reason is the answer), the status is read again after a second of the simulation clock, or after 60
    // rendered frames when the simulation is paused or stepped and its clock does not move (like profile_latency, which also keys on frames).
    // A clock or frame counter that went backwards (a scene reload) reads it again.
    Impl::FrameGenProfileCache& cache = impl_->frameGenProfileCache;
    const double now = impl_->world.time();
    if (impl_->frameGeneration.mode == render::FrameGenMode::Off) {
        cache.valid = false;
    } else if (!cache.valid || cache.mode != impl_->frameGeneration.mode || now < cache.atS || now >= cache.atS + 1.0 ||
               impl_->frame < cache.atFrame || impl_->frame >= cache.atFrame + 60) {
        const Json read = frame_generation_status();
        cache.valid = true;
        cache.mode = impl_->frameGeneration.mode;
        cache.atS = now;
        cache.atFrame = impl_->frame;
        cache.state = read.value("state", std::string("off"));
        cache.reason = read.value("reason", std::string());
    }
    Json st = Json::object();
    if (cache.valid) {
        st["state"] = cache.state;
        st["reason"] = cache.reason;
    }
    j = Json::object();
    j["provider"] = "none";
    j["state"] = st.value("state", std::string("off"));
    j["generating"] = false;
    j["baseFps"] = 0.0;
    j["presentedFps"] = 0.0;
    j["renderedFrames"] = 0;
    j["generatedFrames"] = 0;
    std::string why = st.value("reason", std::string());
    if (why.empty())
        why = "render.frameGeneration is off (set mode auto, or the one of the GPU's maker: docs/FRAME_GENERATION.md)";
    j["reason"] = why;
    return j;
}

void Engine::step_frames(int n) { step(n); }
const TextMeasurer* Engine::text_measurer() const {
    return impl_->matchViewDepth > 0 ? impl_->matchText.get() : &impl_->cpuText;
}
const CameraSet* Engine::camera_set() const { return &impl_->cpuCameras; }
void Engine::set_xr_ownership(XrOwnership* ownership) { impl_->xrOwnership = ownership; }
void Engine::set_text_scale(float scale) {  // the callers (ui.textScale, ui.set_text_scale) check the range
    if (impl_->matchViewDepth > 0) impl_->localScreen.textSet = true;
    ScriptHost::set_text_scale(scale);
    if (impl_->renderer)
        impl_->renderer->set_text_scale(scale);
    else
        impl_->cpuText.set_text_scale(scale);  // the CPU measurer only works when there is no renderer
}
void Engine::set_ui_scale(float scale) {  // the callers (ui.scale, ui.set_scale, the project default) check the range
    if (impl_->matchViewDepth > 0) impl_->localScreen.uiSet = true;
    ScriptHost::set_ui_scale(scale);
    if (impl_->renderer) {
        impl_->renderer->set_ui_scale(scale);
        impl_->renderStale = true;
    } else {
        impl_->cpuText.set_ui_scale(scale);  // the CPU measurer only works when there is no renderer
    }
}
bool Engine::default_ui_mirror_rtl() const { return impl_->project.uiMirrorRtl; }
float Engine::default_ui_scale() const { return impl_->project.uiScale; }
std::string Engine::load_scene_now_with_props(std::string_view scenePath, const Json& props) {
    impl_->nextProps = props;
    return load_scene_now(scenePath);
}
std::string Engine::load_scene_json_now_with_props(const Json& scene, std::string_view sourceName, const Json& props) {
    impl_->nextProps = props;
    return load_scene_json_now(scene, sourceName);
}
std::string Engine::load_scene_now(std::string_view scenePath) {
    std::string err;
    return impl_->load_scene_impl(std::string(scenePath), &err) ? std::string()
                                                                : (err.empty() ? "scene load failed" : err);
}

}  // namespace fa
