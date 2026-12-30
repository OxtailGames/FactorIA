// The renderer's side of the ray tracing scene (M79 P1s): the setting, and the start of a frame that turns the scene on or off.
// The scene itself is rt_scene.h; docs/design/ARCHITECTURE_RT_SCENE.md.
#include "gpu/sokol_shaders.h"
#include "renderer_impl.h"
#include "rt_skin.h"
#include "shader_cache.h"
#include "shaders/rt_skin.glsl.h"

namespace fa {

// rt_skin.h names the slots of the kernel; the generated header has the numbers the program really has.
static_assert(render::kRtSkinViewVertices == VIEW_rt_skin_rt_skin_vertices_buf);
static_assert(render::kRtSkinViewInfluences == VIEW_rt_skin_rt_skin_influences_buf);
static_assert(render::kRtSkinViewPalette == VIEW_rt_skin_rt_skin_palette_buf);
static_assert(render::kRtSkinViewOut == VIEW_rt_skin_rt_skin_out_buf);
static_assert(render::kRtSkinViewDeltas == VIEW_rt_skin_rt_skin_deltas_buf);
static_assert(render::kRtSkinUniformParams == UB_rt_skin_rt_skin_params);
static_assert(sizeof(rt_skin_rt_skin_params_t) == sizeof(render::RtSkinParams));
static_assert(render::kRtSkinMaxMorphs / 2 == 32);  // the vec4 morph[32] of rt_skin.glsl

gpu::Pipeline Renderer::Impl::rt_skin_pipeline() {
    if (!gpu.has_device() || !gpu.device().features().compute || rtSkinShaderState < 0) return {};
    if (rtSkinShaderState == 0) {
        rtSkinShader = render::make_shader(
            gpu.device(), gpu::generated_shader_desc(gpu.device(), rt_skin_rt_skin_shader_desc), "rt_skin_rt_skin");
        rtSkinShaderState = rtSkinShader.id && gpu.device().state(rtSkinShader) == gpu::ResourceState::Valid ? 1 : -1;
        if (rtSkinShaderState < 0) {
            if (rtSkinShader.id) gpu.destroy_shader(rtSkinShader);
            rtSkinShader = {};
            return {};
        }
    }
    const gpu::Pipeline pip = gpu.compute_pipeline(rtSkinShader);
    if (gpu.device().state(pip) != gpu::ResourceState::Valid) {
        rtSkinShaderState = -1;
        return {};
    }
    return pip;
}

void Renderer::Impl::rt_release_skin_shader() {
    if (rtSkinShader.id && gpu.has_device()) gpu.destroy_shader(rtSkinShader);
    rtSkinShader = {};
    rtSkinShaderState = 0;
}

void Renderer::set_ray_tracing(const render::RayTracingSettings& settings) {
    if (!impl_) return;
    impl_->rtRequested = settings;
    // The graphics preset only caps what the project asked for (QualityLimits::rt*): never turns an effect on.
    impl_->rtSettings = impl_->qualityOn ? render::apply_quality_to_ray_tracing(settings, impl_->quality) : settings;
}

void Renderer::set_path_tracer(const render::PathTracerSettings& settings) {
    if (impl_) impl_->ptSettings = settings;
}

const render::PathTracerSettings& Renderer::path_tracer() const {
    static const render::PathTracerSettings none;
    return impl_ ? impl_->ptSettings : none;
}

render::PathTracerStatus Renderer::path_tracer_status() const {
    if (!impl_) return {};
    render::PathTracerStatus s = impl_->ptState.status;
    // Only the path tracer's own pass (a shadow kernel that failed is not its business); what the kernel or the image could not be made with
    // (add_pass refused) is in the status already.
    if (!impl_->ptSettings.enabled)
        s.failure.clear();
    else if (std::string f = impl_->rtEffects.failure_of("pathtrace"); !f.empty())
        s.failure = std::move(f);
    return s;
}

render::StillWork Renderer::still_work() const {
    if (!impl_) return {};
    const Impl& I = *impl_;
    render::StillWork w = I.stillWork;
    if (I.temporalFrame) {  // the temporal upscaler (or MetalFX, or a vendor's) resolved a jittered frame
        const int own = I.upscaleTaa.on ? render::still_frames(double(I.upscaleTaa.feedback)) : 0;
        w.antialiasing = std::max({w.antialiasing, own, 4 * I.temporalPhases, render::kStillUpscaleFrames});
    }
    if (I.rtDenoiser.passes() != I.stillDenoiserPasses) {
        const double kept = 1.0 - 1.0 / std::max(2.0, double(render::DenoiseSettings{}.maxHistory));
        w.rayTracing = render::still_frames(kept);
    }
    if (I.customPost.history_passes() != I.stillCustomPasses)
        w.history = std::max(w.history, render::kStillCustomFrames);
    const render::PathTracerStatus& pt = I.ptState.status;
    if (I.ptSettings.enabled && pt.active && pt.failure.empty()) {
        const int end = I.ptSettings.maxSamples > 0 ? std::min(I.ptSettings.maxSamples, render::kPtMaxMaxSamples)
                                                    : render::kStillPathSamples;
        const int asked =
            std::clamp(I.ptSettings.samplesPerFrame, render::kPtMinSamplesPerFrame, render::kPtMaxSamplesPerFrame);
        const int each = int(std::max<std::uint32_t>(
            1u, render::path_trace_samples_cap(std::uint32_t(asked), pt.width, pt.height, I.ptSettings.maxBounces)));
        const int left = end - int(std::min<std::uint32_t>(pt.samples, std::uint32_t(end)));
        w.pathTracer = (left + each - 1) / each;  // all of them: the project asked for that many
    }
    w.loading = cluster_streaming_pending() || displacements_loading();
    if (I.softLastUsed == I.frameSerial) {  // a frame whose cameras traced none leaves their world as it is
        const render::SoftwareRaysStats soft = I.softRays.stats();
        w.loading =
            w.loading || (soft.on && (I.softRays.loading() || soft.fieldsBuilding + soft.pending + soft.unsettled > 0));
    }
    return w;
}

std::string Renderer::ray_tracing_failure() const { return impl_ ? impl_->rtEffects.failure() : std::string(); }

void Renderer::ray_tracing_local_shadows(int& candidates, int& traced) const {
    candidates = impl_ ? impl_->rtLocalCandidatesShown.load() : 0;
    traced = impl_ ? impl_->rtLocalTracedShown.load() : 0;
}

render::RtGiStatus Renderer::ray_tracing_gi_status() const {
    if (!impl_) return {};
    std::lock_guard<std::mutex> lock(impl_->rtGiStatusMutex);
    return impl_->rtGiStatus;
}

render::RtGiPixelStatus Renderer::ray_tracing_gi_pixel_status() const {
    if (!impl_) return {};
    std::lock_guard<std::mutex> lock(impl_->rtGiStatusMutex);
    return impl_->rtGiPixelStatus;
}

render::RtManyStatus Renderer::ray_tracing_many_status() const {
    if (!impl_) return {};
    std::lock_guard<std::mutex> lock(impl_->rtGiStatusMutex);
    return impl_->rtManyStatus;
}

render::RtDenoiserStatus Renderer::ray_tracing_denoiser_status() const {
    if (!impl_) return {};
    std::lock_guard<std::mutex> lock(impl_->rtGiStatusMutex);
    return impl_->rtDenoiserStatus;
}

const render::RayTracingSettings& Renderer::ray_tracing() const {
    static const render::RayTracingSettings none;
    return impl_ ? impl_->rtSettings : none;
}

// Start of Renderer::begin_frame (before sokol's frame begins, next to hiz_submit): the scene follows the setting and the device, and the
// compaction answers of the frames before arrive. With ray tracing off every line below is a compare and a return.
void Renderer::Impl::rt_begin_frame() {
    rtShadowDraws = {};
    giPixelDraws = {};
    rtAccelPass.clear();
    rtGiHitValid = false;
    rtGiPixelFrame = {};
    rrSignalsFrame = {};
    rrSignalsDeclared = false;
    rrDrewFrame = false;
    rrWouldTake = false;
    rtReflectFrameImgs.clear();
    upscaleReflectImg = nullptr;
    upscaleReflectRes = ResourceId{};
    rtLocalCandidatesShown = rtLocalFrame.candidates;
    rtLocalTracedShown = rtLocalFrame.traced;
    rtLocalFrame = {};
    rtManyFrame = {};
    // The path tracer asks for the scene as the effects do (it is its own setting, render.pathTracer): either on is enough.
    const bool wantsScene = render::rt_any_effect(rtSettings) || ptSettings.enabled;
    const bool wanted = wantsScene && gpu.has_device();
    bool on = false;
    if (wanted) {
        std::string why;
        if (gpu.device().ray_tracing_status(&why)) {
            on = true;
        } else if (!rtWarnedUnsupported) {
            rtWarnedUnsupported = true;
            FA_WARN("render",
                    "Ray tracing is on (render.rayTracing or render.pathTracer) but this device cannot trace rays "
                    "({}). Nothing is traced "
                    "and nothing is "
                    "built: the frame is the one it would be with ray tracing off. Hint: `factoria call "
                    "render.ray_tracing` and "
                    "`render.supports raytracing` say what this device lacks; set render.rayTracing.enabled to false "
                    "to silence this.",
                    why.empty() ? std::string("(the device gave no reason)") : why);
        }
    }
    if (!wanted) {
        rtWarnedUnsupported = false;  // turned off: a later turn-on says it again
        rtWarnedEffect = false;
        rtWarnedReflect = rtWarnedReflectGbuffer = rtWarnedWaterReflect = false;
        rtWarnedAo = false;
        rtWarnedLocal = false;
        rtWarnedTint = false;
        rtWarnedMany = false;
        rtWarnedTranslucency = false;
        rtWarnedSurfaces = false;
    }
    if (!wanted || rtSettings.gi != render::RtGi::PerPixel) rtWarnedGiPixel = false;
    if (!wanted || !ptSettings.enabled) {
        rtWarnedPathTrace = false;
        ptState.clear();  // off (or nothing traces here): the accumulation starts over when it is turned on
    }
    rtScene.set_track_changes(ptSettings.enabled);
    ptState.purge(frameSerial + 1);  // the cameras that drew no path traced frame for two frames
    // The effects' own shaders and images exist only while ray tracing is on and traces here (rt_effect.h): free when off.
    if (!on) {
        lightGrid.release();
        rtLocalSlots.clear();
        rtManyHistory.clear();
        if (gpu.has_device() && !rtEffects.empty()) rtEffects.release(gpu);
        if (gpu.has_device() && !rtGi.empty()) rtGi.release(gpu);
        if (softRays.active())
            rtDenoiser.sweep(postSerial + 1);  // the software rays use it too
        else if (gpu.has_device() && (rtDenoiser.shaders_made() || rtDenoiser.history_image_count() > 0))
            rtDenoiser.release();
    } else {
        rtEffects.sweep(gpu, frameSerial + 1);
        render::sweep_rt_local_slots(rtLocalSlots, frameSerial + 1);  // a camera that is gone keeps no slots
        std::erase_if(rtManyHistory, [this](const auto& e) { return e.second.lastUsed + 2 < frameSerial + 1; });
        if (rtSettings.gi != render::RtGi::Probes && gpu.has_device() && !rtGi.empty())
            rtGi.release(gpu);
        else
            rtGi.sweep(gpu,
                       frameSerial + 1);   // the band image and the kernel go when no frame used them for two frames
        rtDenoiser.sweep(postSerial + 1);  // a signal no camera asked for in the frame before frees its history
    }
    // Mesh buffers carry the usage a build reads only while the scene is on (Assets::set_accel_input reloads the meshes made before).
    if (assets) assets->set_accel_input(on);
    if ((!on || rtSettings.maxCustomMaterials <= 0) && gpu.has_device() && !rtCustom.empty()) rtCustom.release(gpu);
    if (!rtScene.configure(on ? &gpu.device() : nullptr, on, std::uint32_t(std::max(1, rtSettings.maxInstances))))
        return;
    // What a hit reads of a surface, for the effects and the path tracer (rayTracing.surfaces): the textures need the
    // texture table and the `_full` kernels code for this backend; else every hit keeps the flat colour.
    bool surfaces = rtSettings.surfaces == render::RtSurfaceDetail::Full;
    if (std::string why; surfaces && !(gpu.device().texture_table_supported(&why) &&
                                       render::rt_surface_kernels_ready(gpu.device().backend(), &why))) {
        surfaces = false;
        if (!rtWarnedSurfaces) {
            rtWarnedSurfaces = true;
            FA_WARN("render",
                    "rayTracing.surfaces is \"full\" but a ray hit has the flat colour of its material here: {}. "
                    "Hint: `render.supports raytracingTextures` says whether this device can; set surfaces to "
                    "\"flat\" to silence this.",
                    why);
        }
    }
    rtScene.set_surfaces(surfaces);
    // Coloured shadows through glass, where their kernel runs; elsewhere glass casts a solid shadow.
    rtScene.set_tint_shadows(!rtTintWithheld &&
                             render::rt_effect_kernel_ready(gpu.device().backend(), "rt_shadow_tint"));
    // Their passes are dispatched with indirect arguments: a device without them (Direct3D 12 today) shows constants.
    if (surfaces && rtSettings.maxCustomMaterials > 0 && assets && gpu.device().features().dispatchIndirect)
        rtScene.planCustom = [this](std::vector<render::RtCustomUse>& uses, std::vector<float>& values) {
            rtCustom.plan(uses, values, rtSettings.maxCustomMaterials, *assets, gpu);
        };
    else
        rtScene.planCustom = nullptr;
    if (!rtScene.skinKernel) rtScene.skinKernel = [this] { return rt_skin_pipeline(); };
    rtScene.set_max_morph_targets(quality.maxActiveMorphTargets);
    rtScene.set_max_skin_influences(quality.maxSkinInfluences);
    rtScene.begin_frame(desc.headless, [this] {
        if (!gpu.committed()) {
            gpu.commit_frame();
            gpu.note_commit();
        }
    });
}

// After the frame graph ran (Renderer::render, next to probes_finish): did the per-pixel GI light the main camera's surfaces this frame? A pass that was
// declared and did not run is counted: a reason it declared (the driver refused the kernel) falls back to the probe and ambient term at once, a pass
// with none (the traced scene had no instance yet) gets kGiRtMissFrames frames; the term then holds for kGiRtRetryFrames frames before the next try.
void Renderer::Impl::rt_gi_pixel_finish() {
    // Tests: a second camera whose kernel did not run, declared after the first (only the main camera traces today, so no scene makes two).
    if (testGiPixelLastNotRun && rtGiPixelFrame.declared) rtGiPixelFrame.imgs.push_back(&testGiPixelNotRunImage);
    render::RtGiPixelStatus st;
    st.wanted = rtSettings.enabled && rtSettings.gi == render::RtGi::PerPixel;
    if (!st.wanted) {  // turned off (and on again later): the next try starts clean
        rtGiPixelMisses = 0;
        rtGiPixelFallbackUntil = 0;
        rtGiPixelFallbackReason.clear();
    } else if (rtGiPixelFrame.declared) {
        bool ran = false;  // any camera that declared the kernel ran it (the same OR as the denoiser status below)
        for (const RtEffectImage* im : rtGiPixelFrame.imgs) ran = ran || (im && im->ran);
        if (ran) {
            rtGiPixelMisses = 0;
            st.active = rtGiPixelFrame.bound;
            if (!st.active)  // traced, but no pass could read the image: the surfaces keep the probe and ambient light
                st.reason = "the traced image was not bound to the lit meshes (the denoiser did not make its image and "
                            "this device cannot "
                            "filter a 32-bit float image): the surfaces use the probe and ambient light";
        } else {
            const std::string why = rtEffects.failure_of("gipixel");
            st.reason = why.empty() ? "the traced scene was not ready this frame (it has no instance yet)" : why;
            if (!why.empty() || ++rtGiPixelMisses >= kGiRtMissFrames) {
                rtGiPixelFallbackUntil = frameSerial + std::uint64_t(kGiRtRetryFrames);
                rtGiPixelFallbackReason = st.reason +
                                          " (the probe and ambient light is used; the rays are tried again in " +
                                          std::to_string(kGiRtRetryFrames) + " frames)";
                rtGiPixelMisses = 0;
            }
        }
    } else {
        st.reason = !rtGiPixelFrame.why.empty()            ? rtGiPixelFrame.why
                    : frameSerial < rtGiPixelFallbackUntil ? rtGiPixelFallbackReason
                                                           : std::string("no camera drew the scene this frame");
    }
    // Who denoised the signals of this frame (M79-P4b-2). A frame whose Ray Reconstruction decision was "take" and that DLSS then drew with Super
    // Resolution (the evaluation was refused) shows the noisy signals once: the status says the engine denoises (it will, from the next frame) and why.
    render::RtDenoiserStatus ds;
    // What the frame traced: the status tells "off" for a signal no camera traced (a camera with no prepass, a device that refused the kernel).
    ds.settled = true;
    for (const RtEffectImage* im : rtReflectFrameImgs) ds.reflectionsTraced = ds.reflectionsTraced || (im && im->ran);
    for (const RtEffectImage* im : rtGiPixelFrame.imgs) ds.giTraced = ds.giTraced || (im && im->ran);
    if (rrSignalsDeclared) {
        const bool drew = rrDrewFrame;
        // Ray Reconstruction only "took" a signal the frame traced: a kernel that did not run (no prepass, a refused pipeline) has nothing to denoise.
        ds.reflectionsRr = rrSignalsFrame.reflections && drew && ds.reflectionsTraced;
        ds.giRr = rrSignalsFrame.gi && drew && ds.giTraced;
        // A refused frame (rrFailed) or a provider that failed the frame for good (vendorFailed) never gives the signals back this run.
        const bool forRun = rrFailed || vendorFailed[0];
        if (!drew && (rrSignalsFrame.reflections || rrSignalsFrame.gi || rrSignalsFrame.many || rrSignalsFrame.gather))
            ds.reason =
                "DLSS Ray Reconstruction did not draw the frame the signals were left to it for (" +
                (rrFailed ? (rrFailedWhy.empty() ? std::string("no reason given") : rrFailedWhy)
                 : vendorFailed[0]
                     ? (vendorFailedWhy[0].empty() ? std::string("DLSS failed the frame") : vendorFailedWhy[0])
                     : std::string("the frame was drawn without it, which the decision did not expect")) +
                "): they were drawn noisy once and the engine's denoiser takes them from the next frame" +
                (forRun ? std::string(", for the rest of this run (Ray Reconstruction stays off until the game is "
                                      "started again)")
                        : "; they go back to Ray Reconstruction after " + std::to_string(render::kRrRecoverFrames) +
                              " frames in a row in which it draws again") +
                ".";
        else
            ds.reason = rrSignalsFrame.why;
        // The hit distance guide is optional: a program that did not compile only leaves it out (the reflections are still denoised by Ray Reconstruction).
        if (ds.reflectionsRr && rrPrep.hit_failed())
            ds.reason +=
                std::string(ds.reason.empty() ? "" : "; ") +
                "the reflections' hit distance guide is left out (its shader did not compile on this device), so "
                "Ray Reconstruction denoises the reflections without it";
    }
    // The G-buffer programs of the terrain and the impostor cards: Ray Reconstruction reads the constants for what a program that did not compile leaves out.
    if (rrSignalsDeclared) {
        for (const std::string* why : {&terrains.gbuffer_failure(), &impostors.gbuffer_failure()})
            if (!why->empty()) ds.reason += std::string(ds.reason.empty() ? "" : "; ") + *why;
    }
    // A frame whose signals were left to Ray Reconstruction and that it did not draw (the decision looked at what it could, the frame had another
    // answer) is not tried again at once: the engine's denoiser keeps the signals, from a reset history, until the decision and DLSS have agreed
    // for kRrRecoverFrames frames in a row (rr_recovery_step). A frame DLSS refused for good (rrFailed) never recovers: rr_refusal keeps refusing.
    if (rrSignalsDeclared &&
        (rrSignalsFrame.reflections || rrSignalsFrame.gi || rrSignalsFrame.many || rrSignalsFrame.gather) &&
        !rrDrewFrame) {
        rrSignalsLost = true;
        rrAgreeFrames = 0;
    } else if (rrSignalsLost && render::rr_recovery_step(rrAgreeFrames, rrWouldTake, rrDrewFrame)) {
        rrSignalsLost = false;
    }
    render::RtManyStatus many;
    many.wanted = render::rt_many_lights_wanted(rtSettings);
    if (many.wanted) {
        for (const RtEffectImage* im : rtManyFrame.imgs) many.active = many.active || (im && im->ran);
        many.active = many.active && rtShadowDraws.many > 0;
        const render::LightGridStats& g = lightGrid.grid.stats();
        many.lights = int(g.lights - g.directional - g.emitters);
        many.emitters = rtSettings.gi == render::RtGi::Off ? int(g.emitters) : 0;
        if (many.active) {
            many.raysPerPixel = rtManyFrame.raysPerPixel;
            many.denoiser = rtManyFrame.denoiser;
        } else {
            many.reason = !rtManyFrame.why.empty()   ? rtManyFrame.why
                          : rtManyFrame.imgs.empty() ? std::string("no camera drew the scene this frame")
                                                     : std::string("nothing drawn read the traced light (no light, "
                                                                   "or only surfaces that keep the raster's lights)");
        }
    }
    std::lock_guard<std::mutex> lock(rtGiStatusMutex);
    rtManyStatus = std::move(many);
    rtGiPixelStatus = std::move(st);
    rtDenoiserStatus = std::move(ds);
}

}  // namespace fa
